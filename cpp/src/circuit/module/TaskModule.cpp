/*
 * TaskModule.cpp
 *
 *  Created on: Jan 20, 2015
 *      Author: rlcevg
 */

#include "module/TaskModule.h"
#include "script/TaskModuleScript.h"
#include "task/NilTask.h"
#include "task/IdleTask.h"
#include "task/PlayerTask.h"
#include "task/RetreatTask.h"
#include "task/builder/BuilderTask.h"
#include "unit/CircuitUnit.h"
#include "CircuitAI.h"
#include "util/Profiler.h"
#include "util/Utils.h"
#include "task/fighter/FighterTask.h"
#include "map/InfluenceMap.h"

#include <chrono>
#include <string>

namespace circuit {

void TeamAttackLeft(CCircuitAI* ai, CCircuitUnit* unit, const IUnitTask* to);  // TeamAttack.inc

ITaskModule::ITaskModule(CCircuitAI* circuit, IScript* script)
		: IModule(circuit, script)
		, nilTask(nullptr)
		, idleTask(nullptr)
		, playerTask(nullptr)
		, updateIterator(0)
		, metalPull(0.f)
{
	Init();
}

ITaskModule::~ITaskModule()
{
	// Release, not delete: units hold counted references to their current
	// task (CCircuitUnit::SetTask), nil/idle/player included -- a plain
	// delete here frees an object somebody may still Release later.
	if (nilTask != nullptr) { nilTask->ClearPermanent(); nilTask->Release(); }
	if (idleTask != nullptr) { idleTask->ClearPermanent(); idleTask->Release(); }
	if (playerTask != nullptr) { playerTask->ClearPermanent(); playerTask->Release(); }

	for (IUnitTask* task : updateTasks) {
		task->ClearRelease();
	}
}

void ITaskModule::Init()
{
	nilTask = new CNilTask(this);
	idleTask = new CIdleTask(this);
	playerTask = new CPlayerTask(this);
	nilTask->SetPermanent();
	idleTask->SetPermanent();
	playerTask->SetPermanent();
}

void ITaskModule::Release()
{
	// NOTE: Release expected to be called on CCircuit::Release.
	//       It doesn't stop scheduled GameTasks for that reason.
	for (IUnitTask* task : updateTasks) {
		AbortTask(task);
		// NOTE: Do not delete task as other AbortTask may ask for it
	}
	for (IUnitTask* task : updateTasks) {
		task->ClearRelease();
	}
	updateTasks.clear();
}

void ITaskModule::AssignTask(CCircuitUnit* unit, IUnitTask* task)
{
	// Same guard as DequeueTask below: task->Start(unit) can run script
	// (Start() dispatches through the task hierarchy, and several task types
	// call into script-visible state from there), and RemoveAssignee/AssignTo
	// give script two more chances to drop a reference before Start() runs.
	// Hold our own across the whole sequence.
	if (task->IsDead()) {
		return;  // assigning a dead task re-animates a zombie; see below
	}
	if (unit->IsSquadOwned() && (task->GetType() != IUnitTask::Type::IDLE) && (task->GetType() != IUnitTask::Type::PLAYER)) {
		circuit->NoteStockLeak("squad.assign");
		return;
	}
	if (!task->JoinOpen(unit)) {
		NoteJoinRefused(task);
		IUnitTask* was = unit->GetTask();
		if ((was != nullptr) && (was->GetType() != IUnitTask::Type::IDLE)) {
			return;
		}
		task = JoinFallback(unit);
		if ((task == nullptr) || task->IsDead() || !task->JoinOpen(unit)) {
			return;
		}
	}
	task->AddRef();
	// Bracket the CURRENT task too: RemoveAssignee moves the unit to idle,
	// and if the unit held the task's last reference, SetTask(idle)'s Release
	// deletes it MID-CALL -- symbolized live (mirror loop, 2026-08-15) as an
	// AV on `this->units` right after the idle AssignTo returned.
	IUnitTask* cur = unit->GetTask();
	if (cur != nullptr) {
		const int op = (cur->GetType() == IUnitTask::Type::FIGHTER) ? static_cast<IFighterTask*>(cur)->teamOp : -1;
		if ((op >= 0) && ((task->GetType() != IUnitTask::Type::FIGHTER) || (static_cast<IFighterTask*>(task)->teamOp != op))) {
			TeamAttackLeft(circuit, unit, task);
		}
		cur->AddRef();
		IBuilderTask::sRmWhy = (task->GetType() == IUnitTask::Type::IDLE) ? "to-idle" : "reassign";
		cur->RemoveAssignee(unit);
		IBuilderTask::sRmWhy = nullptr;
		cur->Release();
	}
	task->AssignTo(unit);
	task->Start(unit);
	task->Release();
}

IUnitTask* ITaskModule::AssignTask(CCircuitUnit* unit)
{
	// MakeTask(unit) runs the script's AiMakeTask top to bottom -- confirmed
	// live as a second instance of the DequeueTask bug (same
	// IRefCounter::Release() -> delete this signature, this call chain
	// instead): whatever script does while computing an answer can drop the
	// last reference to some OTHER tracked task, and if the returned task
	// itself is affected the same way, AssignTo(unit) below dereferences it
	// freed. AddRef the moment we have it, for the same reason DequeueTask
	// does.
	if (unit->IsSquadOwned()) {
		return nullptr;
	}
	IUnitTask* task = MakeTask(unit);
	// A DEAD task must never be assigned: script-side re-election caches can
	// return a task that was aborted since it was remembered, and AssignTo
	// would hand the unit a task no queue owns -- the unit's reference becomes
	// the last one, and the next reassignment frees the task mid-
	// RemoveAssignee (the mirror-loop crash family).
	if ((task != nullptr) && task->IsDead()) {
		return nullptr;
	}
	if ((task != nullptr) && !task->JoinOpen(unit)) {
		NoteJoinRefused(task);
		task = JoinFallback(unit);
		if ((task != nullptr) && (task->IsDead() || !task->JoinOpen(unit))) {
			task = nullptr;
		}
	}
	if (task != nullptr) {
		task->AddRef();
		task->AssignTo(unit);
		// The reference is NOT released here: it transfers to the caller, so
		// the returned pointer is guaranteed alive however much script ran
		// during AssignTo. See the declaration's comment.
	}
	return task;
}

void ITaskModule::DequeueTask(IUnitTask* task, bool done)
{
	// TaskRemoved() runs the script's AiTaskRemoved callback, which can hold
	// the only remaining AngelScript-side reference to this task (e.g. the
	// last element removed from a tracking array). IUnitTask is asOBJ_REF
	// with intrusive refcounting (RefCounter.cpp) -- if that callback drops
	// the last script reference, Release() deletes the object right there,
	// and task->Stop(done) below becomes a use-after-free on this function's
	// own raw pointer. Confirmed live: symbolized crash at exactly this line
	// (IRefCounter::Release() -> delete this, reached through the script
	// callback, native frame resuming into the freed object). Holding our
	// own reference across the callback is the same guarantee AngelScript's
	// own handle assignment already gives every other caller.
	task->AddRef();
	task->Dead();
	TaskRemoved(task, done);
	task->Stop(done);
	task->Release();
}

IUnitTask* ITaskModule::MakeTask(CCircuitUnit* unit)
{
	return static_cast<ITaskModuleScript*>(script)->MakeTask(unit);  // DefaultMakeTask
}

void ITaskModule::TaskAdded(IUnitTask* task)
{
	static_cast<ITaskModuleScript*>(script)->TaskAdded(task);
}

void ITaskModule::TaskRemoved(IUnitTask* task, bool done)
{
	static_cast<ITaskModuleScript*>(script)->TaskRemoved(task, done);
}

void ITaskModule::AssignPlayerTask(CCircuitUnit* unit)
{
	AssignTask(unit, playerTask);
}

void ITaskModule::Resurrected(CCircuitUnit* unit)
{
	CRetreatTask* task = EnqueueRetreat();
	if (task != nullptr) {
		AssignTask(unit, task);
	}
}

void ITaskModule::UpdateIdle()
{
	ZoneScoped;

	idleTask->Update();
}

void ITaskModule::Update()
{
	ZoneScoped;

	if (updateIterator >= updateTasks.size()) {
		updateIterator = 0;
		++lodPass;
	}

	int lastFrame = GetCircuit()->GetLastFrame();
	// stagger the Update's
	// apex: a fractional share per frame, so each task is updated once per
	// updateRate frames; the old `+ 1` updated one task EVERY frame whenever
	// there were fewer tasks than frames, whatever the rate said.
	updateCredit += float(updateTasks.size()) / float(updateRate);
	unsigned int n = (unsigned int)updateCredit;
	updateCredit -= float(n);
	if (stockRate) {
		n = (updateTasks.size() / TEAM_SLOWUPDATE_RATE) + 1;
	}

	while ((updateIterator < updateTasks.size()) && (n != 0)) {
		IUnitTask* task = updateTasks[updateIterator];
		if (task->IsDead()) {
			updateTasks[updateIterator] = updateTasks.back();
			updateTasks.pop_back();
			task->ClearRelease();  // delete task;
		} else {
			// NOTE: IFighterTask.timeout = 0
			int frame = task->GetLastTouched();
			int timeout = task->GetTimeout();
			if ((frame != -1) && (timeout > 0) && (lastFrame - frame >= timeout)) {
				// The generic timeout, named like every other abort route.
				if (task->GetType() == IUnitTask::Type::BUILDER) {
					static_cast<IBuilderTask*>(task)->SetDeathNote("timeout");
				}
				AbortTask(task);
			} else {
				task->JoinTick();
				// apex: LEVEL OF DETAIL. A fighter task with no enemy influence where
				// its first unit stands re-plans on alternate passes; one in or near
				// contact keeps every pass.
				if (lodQuiet && (task->GetType() == IUnitTask::Type::FIGHTER)
					&& (((lodPass + (reinterpret_cast<uintptr_t>(task) >> 5)) & 1) != 0))
				{
					const std::set<CCircuitUnit*>& us = task->GetAssignees();
					if (!us.empty() && (GetCircuit()->GetInflMap()->GetEnemyInflAt(
							(*us.begin())->GetPos(lastFrame)) <= INFL_EPS))
					{
						++updateIterator;
						n--;
						continue;
					}
				}
				const auto tU0 = std::chrono::steady_clock::now();
				int key = int(task->GetType());
				if (task->GetType() == IUnitTask::Type::FIGHTER) {
					key = 8 + int(static_cast<IFighterTask*>(task)->GetFightType());
				}
				if ((task->GetType() == IUnitTask::Type::FIGHTER)
					&& static_cast<IFighterTask*>(task)->PurgeStrays())
				{
					AbortTask(task);
				} else {
					task->Update();
				}
				if ((key >= 0) && (key < 24)) {
					perfTypeNs[key] += std::chrono::duration_cast<std::chrono::nanoseconds>(
							std::chrono::steady_clock::now() - tU0).count();
					++perfTypeN[key];
				}
			}
			++updateIterator;
			n--;
		}
	}
	// apex: what each kind of task costs to update, once a game-minute
	if (lastFrame >= perfTypeNextLog) {
		perfTypeNextLog = lastFrame + 1800;
		std::string ln;
		char buf[48];
		for (int k = 0; k < 24; ++k) {
			if (perfTypeN[k] == 0) {
				continue;
			}
			snprintf(buf, sizeof(buf), " %i=%.1f/%u", k, perfTypeNs[k] / 1000000.f, perfTypeN[k]);
			ln += buf;
			perfTypeNs[k] = 0;
			perfTypeN[k] = 0;
		}
		if (!ln.empty()) {
			GetCircuit()->LOG("apex: perf taskupd rate=%u (type|8+fight=ms/calls)%s", updateRate, ln.c_str());
		}
	}
}

} // namespace circuit
