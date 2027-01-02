/*
 * FighterTask.cpp
 *
 *  Created on: Aug 31, 2015
 *      Author: rlcevg
 */

#include "task/fighter/FighterTask.h"
#include "task/fighter/DefendTask.h"
#include "task/RetreatTask.h"
#include "map/InfluenceMap.h"
#include "map/ThreatMap.h"
#include "module/BuilderManager.h"
#include "module/MilitaryManager.h"
#include "setup/SetupManager.h"
#include "terrain/TerrainManager.h"
#include "unit/action/RearmAction.h"
#include "unit/action/DGunAction.h"
#include "unit/action/TravelAction.h"
#include "unit/enemy/EnemyUnit.h"
#include "unit/CircuitUnit.h"
#include "CircuitAI.h"
#include "util/Utils.h"
#include "spring/SpringMap.h"   // RoamPos: GetElevationAt

#include "AISCommands.h"

namespace circuit {

using namespace springai;

F3Vec IFighterTask::urgentPositions;  // NOTE: micro-opt
F3Vec IFighterTask::enemyPositions;  // NOTE: micro-opt

IFighterTask::IFighterTask(ITaskModule* mgr, FightType type, float powerMod, int timeout)
		: IUnitTask(mgr, Priority::NORMAL, Type::FIGHTER, timeout)
		, fightType(type)
		, position(-RgtVector)
		, attackPower(.0f)
		, powerMod(powerMod)
		, attackFrame(-1)
		, target(nullptr)
{
}

IFighterTask::~IFighterTask()
{
	if (target != nullptr) {
		target->UnbindTask(this);
	}
}

bool IFighterTask::JoinAdmitted(const CCircuitUnit* unit) const
{
	return (manager->GetCircuit()->GetLastFrame() < joinAdmitUntil) && (joinAdmit.count(unit->GetId()) != 0);
}

bool IFighterTask::IsStockTask() const
{
	const CCircuitAI* circuit = manager->GetCircuit();
	return circuit->IsStockArmy() && !(circuit->IsOurAir() && (units.empty() ? scriptMade : airSide));
}

bool IFighterTask::OtherSide(const CCircuitUnit* unit) const
{
	return !units.empty() && manager->GetCircuit()->IsOurAir() && (airSide != unit->GetCircuitDef()->IsAbleToFly());
}

bool IFighterTask::IsJoinClosed() const
{
	return joinCommitted && static_cast<CMilitaryManager*>(manager)->IsJoinGate(IsStockTask());
}

bool IFighterTask::JoinOpen(const CCircuitUnit* unit) const
{
	return !IsJoinClosed() || (units.count(const_cast<CCircuitUnit*>(unit)) != 0) || JoinAdmitted(unit);
}

void IFighterTask::JoinCommit(int admitFrames)
{
	if (joinCommitted) {
		return;
	}
	joinCommitted = true;
	joinTicked = true;
	joinCommitFrame = manager->GetCircuit()->GetLastFrame();
	joinAdmitUntil = joinCommitFrame + std::max(0, admitFrames);
	static_cast<CMilitaryManager*>(manager)->NoteJoin(fightType, CMilitaryManager::JW_COMMIT);
}

void IFighterTask::JoinReopen()
{
	if (!joinCommitted) {
		return;
	}
	joinCommitted = false;
	joinAdmit.clear();
	joinAdmitUntil = -1;
	static_cast<CMilitaryManager*>(manager)->NoteJoin(fightType, CMilitaryManager::JW_REOPEN);
}

void IFighterTask::JoinTick()
{
	if (joinTicked) {
		return;
	}
	joinTicked = true;
	if ((FightType::ATTACK == fightType) || (FightType::RAID == fightType) || (FightType::BOMB == fightType)) {
		JoinCommit(0);
	}
}

void IFighterTask::NoteJoinMerged(int n)
{
	if (joinCommitted && (n > 0)) {
		static_cast<CMilitaryManager*>(manager)->NoteJoin(fightType, CMilitaryManager::JW_LATE, n);
	}
}

void IFighterTask::AssignTo(CCircuitUnit* unit)
{
	if (joinCommitted) {
		static_cast<CMilitaryManager*>(manager)->NoteJoin(fightType,
				JoinAdmitted(unit) ? CMilitaryManager::JW_ADMIT : CMilitaryManager::JW_LATE);
	}
	if (units.empty()) {
		airSide = unit->GetCircuitDef()->IsAbleToFly();
	}
	if (scriptMade && manager->GetCircuit()->IsStockCtl(unit)) {
		manager->GetCircuit()->NoteStockLeak("enqueue");
	}
	IUnitTask::AssignTo(unit);

	CCircuitDef* cdef = unit->GetCircuitDef();
	attackPower += cdef->GetPower();
	if (unit->HasShield()) {
		shields.insert(unit);
	}

	if (cdef->IsAttrRearm()) {
		unit->PushBack(new CRearmAction(unit));
	}

	if (unit->HasDGun()) {
		const float range = std::max(unit->GetDGunRange() * 1.1f, cdef->GetLosRadius());
		unit->PushDGunAct(new CDGunAction(unit, range));
	}
}

void IFighterTask::RemoveAssignee(CCircuitUnit* unit)
{
	IUnitTask::RemoveAssignee(unit);

	attackPower -= unit->GetCircuitDef()->GetPower();
	cowards.erase(unit);
	if (unit->HasShield()) {
		shields.erase(unit);
	}
}

void IFighterTask::Update()
{
	CCircuitAI* circuit = manager->GetCircuit();
	const float minShield = circuit->GetSetupManager()->GetEmptyShield();
	decltype(units) tmpUnits = shields;
	for (CCircuitUnit* unit : tmpUnits) {
		if (!unit->IsShieldCharged(minShield)) {
			CRetreatTask* task = manager->EnqueueRetreat();
			manager->AssignTask(unit, task);
		}
	}
}

void IFighterTask::OnUnitIdle(CCircuitUnit* unit)
{
	auto it = cowards.find(unit);
	if (it != cowards.end()) {
		cowards.erase(it);
		CRetreatTask* task = manager->EnqueueRetreat();
		manager->AssignTask(unit, task);
	} else {
		unit->SetTaskFrame(manager->GetCircuit()->GetLastFrame());
	}
}

bool IFighterTask::IsLaneBound() const
{
	if (isLaneFreed || !manager->GetCircuit()->IsLaneStrict() || units.empty() || (*units.begin())->GetCircuitDef()->IsAbleToFly()
		|| (*units.begin())->GetCircuitDef()->IsRoleComm())
	{
		return false;
	}
	if (fightType == FightType::DEFEND) {
		return static_cast<const CDefendTask*>(this)->GetPromote() != FightType::RAID;
	}
	return fightType == FightType::ATTACK;
}

void IFighterTask::SetScriptMove(const AIFloat3& pos, int until, bool fight)
{
	if (IsLaneBound() && (units.empty() || !manager->GetCircuit()->IsLaneOpen(pos, (*units.begin())->GetPos(manager->GetCircuit()->GetLastFrame())))) {
		++manager->GetCircuit()->laneRefused[0];
		scriptUntil = -1;
		return;
	}
	if ((fight != scriptFight) || (pos.SqDistance2D(scriptPos) > SQUARE(64.f))) {
		scriptIssued = -1;
	}
	scriptPos = pos;
	scriptUntil = until;
	scriptFight = fight;
}

bool IFighterTask::ScriptMoveActive() const
{
	return manager->GetCircuit()->GetLastFrame() < scriptUntil;
}

bool IFighterTask::InKeepOut(const AIFloat3& p) const
{
	return (keepR > 0.f) && (manager->GetCircuit()->GetLastFrame() < keepUntil)
		&& (keepPos.SqDistance2D(p) < SQUARE(keepR));
}

bool IFighterTask::ScriptMoveUpdate()
{
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	if (frame >= scriptUntil) {
		return false;
	}
	if (scriptFight) {
		FocusScript(frame);
	}
	if ((scriptIssued >= 0) && (frame < scriptIssued + FRAMES_PER_SEC * 2)) {
		return true;
	}
	scriptIssued = frame;
	SetTarget(nullptr);
	for (CCircuitUnit* unit : units) {
		if (unit->GetTravelAct() != nullptr) {
			unit->GetTravelAct()->StateWait();
		}
		TRY_UNIT(circuit, unit,
			if (scriptFight) {
				unit->CmdFightTo(scriptPos, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60,
						CCircuitUnit::OrdSrc::SCRIPT);
			} else {
				unit->CmdMoveTo(scriptPos, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60,
						CCircuitUnit::OrdSrc::SCRIPT);
			}
		)
	}
	return true;
}

// Going home takes a unit out of the fight for the walk, the repair and the walk back, and saves it only from fire that is
// still there: hurt units left at once when no target was in sight, which is when their defences are dead (12-30 hosted
// game: 551 of one seat's turned back, 110 came to be repaired). Both sides are shares of the unit's own metal.
bool IFighterTask::IsRetreatWorth(CCircuitUnit* unit, float health)
{
	CCircuitAI* circuit = manager->GetCircuit();
	CCircuitDef* cdef = unit->GetCircuitDef();
	// a hovering gunship is weighed like the rest: 26 of 27 Dragons of one game died alone on the way home at half health
	if (cdef->IsPlane() || cdef->IsRoleComm() || (circuit->GetTunable("apex_retreat_worth", 1.f) <= 0.f)) {
		return true;
	}
	const int frame = circuit->GetLastFrame();
	const AIFloat3& pos = unit->GetPos(frame);
	CThreatMap* threatMap = circuit->GetThreatMap();
	float threat = threatMap->GetThreatAt(unit, pos);
	if (target != nullptr) {
		threat = std::max(threat, threatMap->GetThreatAt(unit, position));
	}
	const float ours = attackPower / circuit->GetMilitaryManager()->GetRangeUnitCountCompensatorScale() * std::max(health, 0.05f);
	const float die = threat / std::max(threat + ours, 1e-3f);

	constexpr float MEND_BP = 200.f;  // one resurrection bot
	const float horizon = circuit->GetTunable("apex_stake_horizon_s", 300.f);
	CSetupManager* setupMgr = circuit->GetSetupManager();
	float sqHome = setupMgr->GetBasePos().SqDistance2D(pos);
	if (setupMgr->GetLanePos().x > 0.f) {
		sqHome = std::min(sqHome, setupMgr->GetLanePos().SqDistance2D(pos));
	}
	const float away = 2.f * std::sqrt(sqHome) / std::max(cdef->GetSpeed(), 1.f) + (1.f - health) * cdef->GetBuildTime() / MEND_BP;
	const float idle = away / (away + horizon);
	const float saved = CRetreatTask::SavedShare(circuit);
	const bool go = die * saved > idle;

	struct Tally { int go = 0, stay = 0, logAt = 0; float goM = 0.f, stayM = 0.f; };
	static std::map<const CCircuitAI*, Tally> tally;
	Tally& t = tally[circuit];
	++(go ? t.go : t.stay);
	(go ? t.goM : t.stayM) += cdef->GetCostM();
	if (frame >= t.logAt) {
		t.logAt = frame + FRAMES_PER_SEC * 60;
		circuit->LOG("apex: retreat-worth t=%i f=%i go=%i/%.0f stay=%i/%.0f | last %s hp=%.2f at=%.0f,%.0f threat=%.2f ours=%.2f die=%.2f saved=%.2f away=%.0f idle=%.2f n=%i",
				circuit->GetTeamId(), frame, t.go, t.goM, t.stay, t.stayM, cdef->GetDef()->GetName(), health, pos.x, pos.z,
				threat, ours, die, saved, away, idle, (int)units.size());
	}
	return go;
}

void IFighterTask::OnUnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker)
{
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	CCircuitDef* cdef = unit->GetCircuitDef();
	unit->ForceUpdate(frame + THREAT_UPDATE_RATE);

	// FIXME: comm kamikaze
	if (cdef->IsRoleComm() && (target != nullptr) && target->IsInLOS() && target->GetCircuitDef()->IsRoleComm()) {
		return;
	}

	// Retreat 0 means never: a disarmed unit fell through to the no-target
	// retreat below at full health, and a rolling bomb walked home to blow up.
	const bool stock = IsStockTask();
	if (!stock && ((cdef->GetRetreat() <= 0.f) || cdef->IsKamikazeDef())) {
		return;
	}

	const float healthPerc = unit->GetHealthPercent();
	if (healthPerc <= 0.f) {
		return;  // the blow that killed it
	}

	if (unit->HasShield()) {
		const float minShield = circuit->GetSetupManager()->GetEmptyShield();
		if ((healthPerc > cdef->GetRetreat()) && unit->IsShieldCharged(minShield)) {
			if (cdef->IsRoleHeavy() && (healthPerc < 0.9f) && !unit->IsAttrNoRepair()) {
				circuit->GetBuilderManager()->Enqueue(TaskB::Repair(IBuilderTask::Priority::NOW, unit));
			}
			return;
		}
	} else if ((healthPerc > cdef->GetRetreat()) && !unit->IsDisarmed(frame)) {
		if (cdef->IsRoleHeavy() && (healthPerc < 0.9f) && !unit->IsAttrNoRepair()) {
			circuit->GetBuilderManager()->Enqueue(TaskB::Repair(IBuilderTask::Priority::NOW, unit));
		}
		if (healthPerc < cdef->GetSelfDHP()) {
			unit->CmdSelfD(true);
		}
		return;
	} else if (healthPerc < 0.2f) {  // stuck units workaround: they don't shoot and don't see distant threat
		if (stock ? !IsRetreatWorth(unit, healthPerc) : !AllowRetreat(unit)) {
			return;
		}
		CRetreatTask* task = manager->EnqueueRetreat();
		manager->AssignTask(unit, task);
		return;
	}

	if (stock ? !IsRetreatWorth(unit, healthPerc) : !AllowRetreat(unit)) {
		return;
	}
	CThreatMap* threatMap = circuit->GetThreatMap();
	const float range = cdef->GetMaxRange();
	if ((target == nullptr) || !target->IsInLOS()) {
		CRetreatTask* task = manager->EnqueueRetreat();
		manager->AssignTask(unit, task);
		return;
	}
	const AIFloat3& pos = unit->GetPos(frame);
	if ((target->GetPos().SqDistance2D(pos) > SQUARE(range)) ||
		(threatMap->GetThreatAt(unit, pos) * 2 > threatMap->GetUnitPower(unit)))
	{
		CRetreatTask* task = manager->EnqueueRetreat();
		manager->AssignTask(unit, task);
		return;
	}
	cowards.insert(unit);
}

void IFighterTask::OnUnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker)
{
	RemoveAssignee(unit);
}

void IFighterTask::SetTarget(CEnemyInfo* enemy)
{
	if (target != nullptr) {
		target->UnbindTask(this);
	}
	if (enemy != nullptr) {
		enemy->BindTask(this);
	}
	target = enemy;
}

void IFighterTask::Attack(CCircuitUnit* unit, const int frame)
{
	assert((unit->GetTravelAct() != nullptr) && (GetTarget() != nullptr));

	if (unit->Blocker() != nullptr) {
		return;  // Do not interrupt current action
	}
	if (unit->GetTravelAct() != nullptr) {
		unit->GetTravelAct()->StateWait();
	}

	CCircuitAI* circuit = manager->GetCircuit();
	const AIFloat3& tPos = GetTarget()->GetPos();
	const int targetTile = circuit->GetInflMap()->Pos2Index(tPos);
	const bool isRepeatAttack = (frame >= attackFrame + FRAMES_PER_SEC * 3);
	attackFrame = isRepeatAttack ? frame : attackFrame;

	if (!isRepeatAttack
		&& (unit->GetTarget() == GetTarget())
		&& (unit->GetTargetTile() == targetTile))
	{
		return;
	}

	CCircuitDef* cdef = unit->GetCircuitDef();
	AIFloat3 dir = unit->GetPos(frame) - tPos;
	if (cdef->IsPlane() || (std::fabs(dir.y) > cdef->GetMaxRange() * 0.5f)) {
		unit->Attack(GetTarget(), GetTarget()->GetUnit()->IsCloaked(), frame + FRAMES_PER_SEC * 60);
		return;
	}
	dir.Normalize2D();

	CCircuitDef* edef = GetTarget()->GetCircuitDef();
	const bool isStatic = (edef != nullptr) && !edef->IsMobile();

	const float range = std::min(cdef->GetMinRange(), cdef->GetLosRadius()) * RANGE_MOD;
	AIFloat3 newPos(tPos.x + range * dir.x, tPos.y, tPos.z + range * dir.z);
	CTerrainManager::CorrectPosition(newPos);
	unit->Attack(newPos, GetTarget(), targetTile, GetTarget()->GetUnit()->IsCloaked(), isStatic, frame + FRAMES_PER_SEC * 60);
}

#ifdef DEBUG_VIS
void IFighterTask::Log()
{
	IUnitTask::Log();

	CCircuitAI* circuit = manager->GetCircuit();
	circuit->GetDrawer()->AddPoint(position, "position");
	circuit->LOG("fightType: %i | attackPower: %f | powerMod: %f", fightType, attackPower, powerMod);
	if (target != nullptr) {
		circuit->GetDrawer()->AddPoint(target->GetPos(), "target");
	}
}
#endif

AIFloat3 IFighterTask::RoamPos(CCircuitUnit* unit) const
{
	CCircuitAI* circuit = manager->GetCircuit();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	AIFloat3 pos;
	if ((circuit->GetFightTunable("apex_roam_front", 1.f, IsStockTask()) > 0.f) && circuit->HasFrontPos()) {
		const int r = (int)circuit->GetTunable("apex_roam_r", 1200.f);
		const AIFloat3& fp = circuit->GetFrontPos();
		// drawn from the part of the square on the map: clamping a point drawn off it piled every such
		// draw onto the edge line (the bottom-edge holding area, his 10-12)
		const float W = (float)terrainMgr->GetTerrainWidth() - 1.f;
		const float H = (float)terrainMgr->GetTerrainHeight() - 1.f;
		const float x0 = std::max(fp.x - (float)r, 0.f), x1 = std::min(fp.x + (float)r, W);
		const float z0 = std::max(fp.z - (float)r, 0.f), z1 = std::min(fp.z + (float)r, H);
		const float x = (x1 > x0) ? x0 + (x1 - x0) * (float)(rand() % 10000) / 10000.f : utils::clamp(fp.x, 0.f, W);
		const float z = (z1 > z0) ? z0 + (z1 - z0) * (float)(rand() % 10000) / 10000.f : utils::clamp(fp.z, 0.f, H);
		pos = AIFloat3(x, circuit->GetMap()->GetElevationAt(x, z), z);
	} else {
		float x = rand() % terrainMgr->GetTerrainWidth();
		float z = rand() % terrainMgr->GetTerrainHeight();
		pos = AIFloat3(x, circuit->GetMap()->GetElevationAt(x, z), z);
	}
	return terrainMgr->GetMovePosition(unit->GetArea(), pos);
}

const char* IFighterTask::FightTypeName(int ft)
{
	static const char* NAMES[] = {
		"RALLY", "GUARD", "DEFEND", "SCOUT", "RAID", "ATTACK", "BOMB",
		"MELEE", "ARTY", "AA", "AH", "SUPPORT", "SUPER", "SIEGE"
	};
	// Unlike script/task.as's hand-maintained copy of this enum, this table is
	// checked: add or reorder a FightType and the build stops here.
	static_assert(sizeof(NAMES) / sizeof(NAMES[0]) == size_t(FightType::_SIZE_),
			"FightTypeName table is out of step with FightType");
	if ((ft < 0) || (ft >= int(FightType::_SIZE_))) {
		return "-";
	}
	return NAMES[ft];
}

} // namespace circuit
