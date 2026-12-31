/*
 * IdleTask.cpp
 *
 *  Created on: Jan 13, 2015
 *      Author: rlcevg
 */

#include <algorithm>
#include "task/IdleTask.h"
#include "task/RetreatTask.h"
#include "map/InfluenceMap.h"
#include "module/TaskModule.h"
#include "unit/CircuitUnit.h"
#include "CircuitAI.h"
#include "util/Utils.h"

namespace circuit {

CIdleTask::CIdleTask(ITaskModule* mgr)
		: IUnitTask(mgr, Priority::NORMAL, Type::IDLE, -1)
		, updateSlice(0)
{
}

CIdleTask::~CIdleTask()
{
}

void CIdleTask::AssignTo(CCircuitUnit* unit)
{
	unit->SetTask(this);
	units.insert(unit);
}

void CIdleTask::RemoveAssignee(CCircuitUnit* unit)
{
	if (units.erase(unit) > 0) {  // double call of this function is OK
		updateUnits.erase(unit);
	}

	unit->ClearAct();
}

void CIdleTask::Start(CCircuitUnit* unit)
{
	// NOTE: may happen when PathRequest wasn't finished in time,
	//       then manager->AssignTask(ass) won't do anything and this->Start() is invoked.
	//       @see CBuilderManager::DefaultMakeTask => return nullptr;
//	assert(false);
}

void CIdleTask::Update()
{
	if (updateUnits.empty()) {
		updateUnits = units;  // copy units
	}
	// apex: A FREED BUILDER IS ASKED AT ONCE (his 11-02: within 4-5 frames, as a human who queues the next job). A 20-frame
	// settle plus a 15-frame ask cadence left it 30-47 frames on an empty queue -- twice BARb, every job, all game.
	// apex: a pass spans TEAM_SLOWUPDATE_RATE x 8 frames for a large idle set,
	// and a small one is asked at most every IDLE_ASK_FRAMES per unit: the old
	// `+ 1` re-asked five idle builders every five frames, nearly all of them
	// bounced by the script's own 2 s gate.
	if (askFrames <= 0.f) {
		askFrames = std::max(1.f, manager->GetCircuit()->GetTunable("apex_idle_ask_f", 1.f));
		settleFrames = (int)manager->GetCircuit()->GetTunable("apex_idle_settle_f", 2.f);
	}
	// an ask costs host time, and its order lands a lag later: a tenth of that lag between asks
	const float IDLE_ASK_FRAMES = askFrames + 0.1f * manager->GetCircuit()->GetRealOrderLag();
	const float sz = float(units.size());
	sliceCredit += std::min(sz / IDLE_ASK_FRAMES, sz / float(TEAM_SLOWUPDATE_RATE * 8) + 1.f);
	updateSlice = (unsigned int)sliceCredit;
	sliceCredit -= float(updateSlice);
	if (updateSlice == 0) {
		return;
	}

	const int frame = manager->GetCircuit()->GetLastFrame();
	if ((frame >= nextGapLog) && !gapFrames.empty()) {
		nextGapLog = frame + 60 * FRAMES_PER_SEC;
		std::sort(gapFrames.begin(), gapFrames.end());
		long sum = 0;
		for (int g : gapFrames) {
			sum += g;
		}
		const size_t n = gapFrames.size();
		manager->GetCircuit()->LOG("apex: idlegap n=%u meanF=%.1f p50F=%i p90F=%i maxF=%i refused=%i",
			(unsigned)n, float(sum) / n, gapFrames[n / 2], gapFrames[(n * 9) / 10], gapFrames[n - 1], refusedAsks);
		gapFrames.clear();
		refusedAsks = 0;
	}
	auto it = updateUnits.begin();
	unsigned int i = 0;
	while (it != updateUnits.end()) {
		CCircuitUnit* ass = *it;

		// Zombies (deferred-deleted dead units, CCircuitAI::deadUnits) can
		// arrive here through stale task memberships; drain them, never
		// hand them to MakeTask.
		if (ass->IsDead()) {
			units.erase(ass);
			it = updateUnits.erase(it);
			continue;
		}
		if (ass->IsSquadOwned()) {
			it = updateUnits.erase(it);
			continue;
		}

		// get rid of delayed by engine UnitIdle event from previous task
		if (frame < ass->GetTaskFrame() + settleFrames) {
			++it;
			continue;
		}

		it = updateUnits.erase(it);

		// The task comes back from AssignTask itself, with a reference
		// transferred -- never re-read ass->GetTask() here: AssignTask runs
		// script (AiMakeTask, TaskAssigned) which can abort or complete
		// tasks, and the unit's bare task pointer is not refcounted. The
		// previous AddRef bracket around a re-read pointer still crashed
		// (2026-08-15, frame 47331, null vtable call at Start): AddRef on an
		// already-freed object protects nothing.
		const int idleSince = ass->GetTaskFrame();
		const bool hand = ass->GetCircuitDef()->IsMobile() && ass->GetCircuitDef()->IsBuilder();
		IUnitTask* task = manager->AssignTask(ass);  // should RemoveAssignee() on AssignTo()
		if (hand) {
			if ((task != nullptr) && (task != this)) {
				gapFrames.push_back(frame - idleSince);
			} else {
				++refusedAsks;
			}
		}
		if (task != nullptr) {
			if (!task->IsDead()) {
				task->Start(ass);
			}
			task->Release();
		}

		if (++i >= updateSlice) {
			break;
		}
	}
}

void CIdleTask::Stop(bool done)
{
	// NOTE: Should not be ever called, except on AI termination
	assert(false);
	units.clear();
	updateUnits.clear();
}

void CIdleTask::OnUnitIdle(CCircuitUnit* unit)
{
	// Do nothing. Unit is already idling.
}

void CIdleTask::OnUnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker)
{
	if (unit->IsSquadOwned()) {
		return;
	}
	const float healthPerc = unit->GetHealthPercent();
	if (healthPerc < unit->GetCircuitDef()->GetRetreat()) {
		// AT HOME, A FIGHTER STANDS. Units touch IDLE constantly between task
		// assignments, and one hit under the (high, 0.5-0.85) retreat bar sent
		// each on a solo retreat THROUGH its own base -- the audited fwd~0.15
		// retreat deaths that persisted after both squad-level fixes. The
		// militia pool re-tasks an idle unit within a second; running is what
		// killed them. Builders keep the retreat: their job is not fighting.
		CCircuitAI* circuit = manager->GetCircuit();
		// Defend influence (buildings only) -- ally influence includes nearby
		// mobile army and read "home" in the open field. See TrySquadRetreat.
		if (unit->GetCircuitDef()->IsAttacker()
			&& (circuit->GetInflMap()->GetAllyDefendInflAt(
					unit->GetPos(circuit->GetLastFrame())) > INFL_EPS)) {
			return;
		}
		CRetreatTask* task = manager->EnqueueRetreat();
		if (task != nullptr) {
			task->AssignTo(unit);  // joinwin: a retreat, not a squad
			task->Start(unit);
		}
	} else if (healthPerc < unit->GetCircuitDef()->GetSelfDHP()) {
		unit->CmdSelfD(true);
	}
}

void CIdleTask::OnUnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker)
{
}

} // namespace circuit
