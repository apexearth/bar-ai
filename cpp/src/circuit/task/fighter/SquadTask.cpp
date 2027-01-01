/*
 * SquadTask.cpp
 *
 *  Created on: Jan 23, 2016
 *      Author: rlcevg
 */

#include <map>
#include <array>
#include <algorithm>
#include <chrono>
#include <vector>
#include "task/fighter/SquadTask.h"
#include "map/InfluenceMap.h"
#include "map/ThreatMap.h"
#include "module/BuilderManager.h"
#include "module/MilitaryManager.h"
#include "terrain/TerrainManager.h"
#include "terrain/path/PathFinder.h"
#include "terrain/path/QueryLineMap.h"
#include "unit/action/TravelAction.h"
#include "CircuitAI.h"
#include "util/Utils.h"

#include <cmath>

namespace circuit {

using namespace springai;
using namespace terrain;

ISquadTask::ISquadTask(ITaskModule* mgr, FightType type, float powerMod)
		: IFighterTask(mgr, type, powerMod)
		, lowestRange(std::numeric_limits<float>::max())
		, highestRange(.0f)
		, lowestSpeed(std::numeric_limits<float>::max())
		, highestSpeed(.0f)
		, leader(nullptr)
		, groupPos(-RgtVector)
		, prevGroupPos(-RgtVector)
		, pPath(std::make_shared<CPathInfo>())
		, groupFrame(0)
		, attackFrame(-1)
{
}

ISquadTask::~ISquadTask()
{
}

void ISquadTask::AssignTo(CCircuitUnit* unit)
{
	IFighterTask::AssignTo(unit);

	CCircuitDef* cdef = unit->GetCircuitDef();
	const float range = cdef->GetMinRange();
	rangeUnits[range].insert(unit);

	if (leader == nullptr) {
		lowestRange  = cdef->GetMaxRange();
		highestRange = cdef->GetMaxRange();
		lowestSpeed  = cdef->GetSpeed();
		highestSpeed = cdef->GetSpeed();
		leader = unit;
	} else {
		lowestRange  = std::min(lowestRange,  cdef->GetMaxRange());
		highestRange = std::max(highestRange, cdef->GetMaxRange());
		lowestSpeed  = std::min(lowestSpeed,  cdef->GetSpeed());
		highestSpeed = std::max(highestSpeed, cdef->GetSpeed());
		if (cdef->IsRoleSupport()) {
			return;
		}
		// Aircraft have no ground area, so each one that joined took the lead: a Dragon fresh from the plant led the
		// fleet over their base, which then chose its targets and its way from our base.
		const bool bothFly = leader->GetCircuitDef()->IsAbleToFly() && cdef->IsAbleToFly();
		if (((leader->GetArea() == nullptr) && !bothFly) ||
			leader->GetCircuitDef()->IsRoleSupport() ||
			((unit->GetArea() != nullptr) && (unit->GetArea()->percentOfMap < leader->GetArea()->percentOfMap)))
		{
			leader = unit;
		}
	}
}

void ISquadTask::RemoveAssignee(CCircuitUnit* unit)
{
	IFighterTask::RemoveAssignee(unit);
	fireAt.erase(unit->GetId());

	CCircuitDef* cdef = unit->GetCircuitDef();
	const float range = cdef->GetMinRange();
	std::set<CCircuitUnit*>& setUnits = rangeUnits[range];
	setUnits.erase(unit);
	if (setUnits.empty()) {
		rangeUnits.erase(range);
	}

	leader = nullptr;
	lowestRange = lowestSpeed = std::numeric_limits<float>::max();
	highestRange = highestSpeed = .0f;

	if (units.empty()) {
		return;
	}

	FindLeader(units.begin(), units.end());
}

// NEVER SPLIT OURS TO WALK HOME (docs/doctrine.md Retreat; his 10-13: "suicide dive mode where we
// just kept running in close to enemies and dying one by one"): 75 of 79 fighters dead after
// minute 15 of one Comet game held a RETREAT task, picked off on the way to the heal point.
// The squad disengages as one (its own regroup and turn-back); a lone member or a flyer still goes.
bool ISquadTask::AllowRetreat(CCircuitUnit* unit)
{
	if (units.size() <= 1) {
		return true;
	}
	if (unit->GetCircuitDef()->IsAbleToFly()) {
		return IsRetreatWorth(unit, unit->GetHealthPercent());
	}
	CCircuitAI* circuit = manager->GetCircuit();
	static std::map<const CCircuitAI*, std::pair<int, int>> kept;   // count, next log frame
	auto& k = kept[circuit];
	++k.first;
	const int frame = circuit->GetLastFrame();
	if (frame >= k.second) {
		k.second = frame + FRAMES_PER_SEC * 60;
		circuit->LOG("apex: squad-keeps-hurt n=%i fight=%s units=%i", k.first,
				FightTypeName(static_cast<int>(GetFightType())), (int)units.size());
	}
	return false;
}

bool ISquadTask::PurgeStrays()
{
	// a unit given to an ally is dead to us, but could come back into a squad
	// whose removal never ran; RemoveAssignee would re-task it, so erase only
	std::vector<CCircuitUnit*> strays;
	for (CCircuitUnit* unit : units) {
		if (unit->IsDead() || (unit->GetTask() != this)) {
			strays.push_back(unit);
		}
	}
	if (strays.empty()) {
		return false;
	}
	int nDead = 0;
	for (CCircuitUnit* unit : strays) {
		nDead += unit->IsDead() ? 1 : 0;
		units.erase(unit);
		pathQueries.erase(unit);
		cowards.erase(unit);
		shields.erase(unit);
		attackPower -= unit->GetCircuitDef()->GetPower();
		auto it = rangeUnits.find(unit->GetCircuitDef()->GetMinRange());
		if (it != rangeUnits.end()) {
			it->second.erase(unit);
			if (it->second.empty()) {
				rangeUnits.erase(it);
			}
		}
	}
	CCircuitAI* circuit = manager->GetCircuit();
	circuit->LOG("apex: squad-purge fight=%s strays=%i dead=%i left=%i",
			FightTypeName(static_cast<int>(GetFightType())), (int)strays.size(), nDead, (int)units.size());
	leader = nullptr;
	lowestRange = lowestSpeed = std::numeric_limits<float>::max();
	highestRange = highestSpeed = .0f;
	if (units.empty()) {
		return true;
	}
	FindLeader(units.begin(), units.end());
	return false;
}

bool ISquadTask::Merge(ISquadTask* task)
{
	if (IsJoinClosed() || task->IsJoinClosed()
		|| (IsEngaged() && static_cast<CMilitaryManager*>(manager)->IsJoinGate(IsStockTask())))
	{
		manager->NoteJoinRefused(this);
		return false;
	}
	NoteJoinMerged((int)task->GetAssignees().size());
	MergeFrom(task);
	return true;
}

void ISquadTask::MergeFrom(ISquadTask* task)
{
	const std::set<CCircuitUnit*>& rookies = task->GetAssignees();
	// a unit cleared to an idle task has no travel action (null after ClearAct)
	ITravelAction* lTravel = leader->GetTravelAct();
	const IAction::State state = (lTravel != nullptr) ? lTravel->GetState() : IAction::State::WAIT;
	const std::shared_ptr<CPathInfo> lPath = (lTravel != nullptr) ? lTravel->GetPath() : nullptr;
	for (CCircuitUnit* unit : rookies) {
		unit->SetTask(this);
		if (unit->GetCircuitDef()->IsRoleSupport()) {
			continue;
		}
		if (unit->GetTravelAct() != nullptr) {
			unit->GetTravelAct()->SetPath(lPath);
			unit->GetTravelAct()->SetState(state);
		}
	}
	units.insert(rookies.begin(), rookies.end());
	attackPower += task->GetAttackPower();
	const std::set<CCircuitUnit*>& sh = task->GetShields();
	shields.insert(sh.begin(), sh.end());

	const std::map<float, std::set<CCircuitUnit*>>& rangers = task->GetRangeUnits();
	for (const auto& kv : rangers) {
		rangeUnits[kv.first].insert(kv.second.begin(), kv.second.end());
	}

	FindLeader(rookies.begin(), rookies.end());
}

const AIFloat3& ISquadTask::GetLeaderPos(int frame) const
{
	return (leader != nullptr) ? leader->GetPos(frame) : GetPosition();
}

void ISquadTask::FindLeader(decltype(units)::iterator itBegin, decltype(units)::iterator itEnd)
{
	if (leader == nullptr) {
		for (; itBegin != itEnd; ++itBegin) {
			CCircuitUnit* ass = *itBegin;
			lowestRange  = std::min(lowestRange,  ass->GetCircuitDef()->GetMaxRange());
			highestRange = std::max(highestRange, ass->GetCircuitDef()->GetMaxRange());
			lowestSpeed  = std::min(lowestSpeed,  ass->GetCircuitDef()->GetSpeed());
			highestSpeed = std::max(highestSpeed, ass->GetCircuitDef()->GetSpeed());
			if (!ass->GetCircuitDef()->IsRoleSupport()) {
				leader = ass;
				++itBegin;
				break;
			}
		}
	}
	for (; itBegin != itEnd; ++itBegin) {
		CCircuitUnit* ass = *itBegin;
		lowestRange  = std::min(lowestRange,  ass->GetCircuitDef()->GetMaxRange());
		highestRange = std::max(highestRange, ass->GetCircuitDef()->GetMaxRange());
		lowestSpeed  = std::min(lowestSpeed,  ass->GetCircuitDef()->GetSpeed());
		highestSpeed = std::max(highestSpeed, ass->GetCircuitDef()->GetSpeed());
		if (ass->GetCircuitDef()->IsRoleSupport() || (ass->GetArea() == nullptr)) {
			continue;
		}
		if ((leader->GetArea() == nullptr) ||
			leader->GetCircuitDef()->IsRoleSupport() ||
			(ass->GetArea()->percentOfMap < leader->GetArea()->percentOfMap))
		{
			leader = ass;
		}
	}
	if ((leader == nullptr) || !leader->GetCircuitDef()->IsAbleToFly() || (units.size() <= 2)) {
		return;
	}
	// the aircraft with the least flying between it and the rest speaks for them
	const int frame = manager->GetCircuit()->GetLastFrame();
	float best = std::numeric_limits<float>::max();
	for (CCircuitUnit* a : units) {
		if (a->GetCircuitDef()->IsRoleSupport()) {
			continue;
		}
		float sum = 0.f;
		for (CCircuitUnit* b : units) {
			sum += a->GetPos(frame).distance2D(b->GetPos(frame)) * b->GetCircuitDef()->GetPower();
		}
		if (sum < best) {
			best = sum;
			leader = a;
		}
	}
}

bool ISquadTask::IsMergeSafe() const
{
	CCircuitAI* circuit = manager->GetCircuit();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	return (circuit->GetInflMap()->GetInfluenceAt(pos) > -INFL_EPS);
}

ISquadTask* ISquadTask::CheckMergeTask()
{
	const ISquadTask* task = nullptr;
	if (IsJoinClosed()) {
		return nullptr;
	}
	// apex_gather: a squad in a fight is not joined by walking into it
	const bool gate = static_cast<CMilitaryManager*>(manager)->IsJoinGate(IsStockTask());

	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	const AIFloat3& pos = leader->GetPos(frame);
	SArea* area = leader->GetArea();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	const float travelS = (FightType::ATTACK == fightType)
			? MAX_TRAVEL_SEC * std::max(1.f, static_cast<CMilitaryManager*>(manager)->GetSplitMul()) : MAX_TRAVEL_SEC;
	const float sqMaxDistCost = SQUARE(travelS * lowestSpeed);
	float metric = std::numeric_limits<float>::max();

	CPathFinder* pathfinder = circuit->GetPathfinder();
	std::shared_ptr<CQueryLineMap> query = std::static_pointer_cast<CQueryLineMap>(
			pathfinder->CreateLineMapQuery(leader, circuit->GetThreatMap(), pos));

	const std::set<IFighterTask*>& tasks = static_cast<CMilitaryManager*>(manager)->GetTasks(fightType);
	for (const IFighterTask* candidate : tasks) {
		if ((candidate == this)
			|| (candidate->GetAttackPower() < attackPower)
			|| candidate->IsJoinClosed() || (gate && candidate->IsEngaged()) || candidate->OtherSide(leader)
			|| !candidate->CanAssignTo(leader))
		{
			continue;
		}
		const ISquadTask* candy = static_cast<const ISquadTask*>(candidate);

		const AIFloat3& tp = candy->GetLeaderPos(frame);
		const AIFloat3& taskPos = utils::is_valid(tp) ? tp : pos;

		if (!terrainMgr->CanMoveToPos(area, taskPos)) {  // ensure that path always exists
			continue;
		}

		if (!query->IsSafeLine(pos, taskPos)) {  // ensure safe passage
			continue;
		}

		// Check time-distance to target
		float sqDistCost = pos.SqDistance2D(taskPos);
		if ((sqDistCost < metric) && (sqDistCost < sqMaxDistCost)) {
			task = candy;
			metric = sqDistCost;
		}
	}

	return const_cast<ISquadTask*>(task);
}

// All-terrain walkers never share a squad with units that cannot climb: the
// leader is the least mobile member, so a Vanguard beside a tank walked the
// tank's road (apexearth 2026-09-26). The pathfinder's own spider test.
bool ISquadTask::SameClimb(CCircuitAI* circuit, CCircuitDef* a, CCircuitDef* b)
{
	static std::set<CCircuitDef::Id> logged;
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	auto climbs = [&](CCircuitDef* d) {
		const SMobileType* mt = terrainMgr->GetMobileType(d->GetId());
		const bool c = (mt != nullptr) && (mt->maxSlope > 0.99f);
		if (logged.insert(d->GetId()).second) {
			circuit->LOG("apex: climb %s allterrain=%i maxSlope=%.3f", d->GetDef()->GetName(),
					c ? 1 : 0, (mt != nullptr) ? mt->maxSlope : -1.f);
		}
		return c;
	};
	return climbs(a) == climbs(b);
}

ISquadTask* ISquadTask::GetMergeTask()
{
	if (updCount % 32 == 1) {
		return IsMergeSafe() ? CheckMergeTask() : nullptr;
	}
	return nullptr;
}

bool ISquadTask::IsMustRegroup()
{
	if ((State::ENGAGE == state) || (updCount % 16 != 15)) {
		return false;
	}

	if (!IsMergeSafe()) {  // (circuit->GetInflMap()->GetEnemyInflAt(leader->GetPos(frame)) > INFL_EPS) ?
		state = State::ROAM;
		return false;
	}

	static std::vector<CCircuitUnit*> validUnits;  // NOTE: micro-opt
//	validUnits.reserve(units.size());
	CCircuitAI* circuit = manager->GetCircuit();
	CThreatMap* threatMap = circuit->GetThreatMap();
	threatMap->SetThreatType(leader);
	const int frame = circuit->GetLastFrame();
	const AIFloat3& leadPos = leader->GetPos(frame);
	CCircuitUnit* bestPlace = leader;
	float minSqDist = std::numeric_limits<float>::max();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();;
	for (CCircuitUnit* unit : units) {
		if ((unit->GetArea() != nullptr) && !terrainMgr->IsAreaLive(unit->GetArea(), "squad")) {
			const ICoreUnit::Id uid = unit->GetId();
			circuit->LOG("apex: stale-area-unit id=%i dead=%i registered=%i ownTask=%i leader=%i fight=%s units=%i",
					uid, unit->IsDead() ? 1 : 0, (circuit->GetTeamUnit(uid) == unit) ? 1 : 0,
					(unit->GetTask() == this) ? 1 : 0, (unit == leader) ? 1 : 0,
					FightTypeName(static_cast<int>(GetFightType())), (int)units.size());
			continue;
		}
		const AIFloat3& unitPos = unit->GetPos(frame);
		if (!unit->GetCircuitDef()->IsPlane() &&
			terrainMgr->CanMoveToPos(unit->GetArea(), unitPos))
		{
			validUnits.push_back(unit);
			if ((State::REGROUP == state) || (threatMap->GetThreatAt(leadPos) >= THREAT_MIN)) {
				continue;
			}
			const float sqDist = unitPos.SqDistance2D(leadPos);
			if (minSqDist > sqDist) {
				minSqDist = sqDist;
				bestPlace = unit;
			}
		}
	}
	if (validUnits.empty()) {
		state = State::ROAM;
		return false;
	}

	if (State::REGROUP != state) {
		// apex: the squad gathers at its FRONT, the member nearest the target
		// (apexearth 2026-09-30: "have the squad stay up towards the front and
		// wait for the reinforcements to come up").
		CCircuitUnit* front = bestPlace;
		if (utils::is_valid(position) && !IsStockTask()) {
			float frontSq = std::numeric_limits<float>::max();
			for (CCircuitUnit* unit : validUnits) {
				const float sq = unit->GetPos(frame).SqDistance2D(position);
				if (sq < frontSq) {
					frontSq = sq;
					front = unit;
				}
			}
		}
		groupPos = front->GetLastPos();
		groupFrame = frame;
	} else if (frame >= groupFrame + FRAMES_PER_SEC * 60) {
		// eliminate buggy units
		const float sqMaxDist = SQUARE(std::max<float>(SQUARE_SIZE * 8 * validUnits.size(), highestRange));
		for (CCircuitUnit* unit : units) {
			if (unit->GetCircuitDef()->IsPlane()) {
				continue;
			}
			const AIFloat3& pos = unit->GetLastPos();
			const float sqDist = groupPos.SqDistance2D(pos);
			if ((sqDist > sqMaxDist) &&
				((unit->GetTaskFrame() < groupFrame) || !terrainMgr->CanMoveToPos(unit->GetArea(), pos)))
			{
				TRY_UNIT(circuit, unit,
					unit->CmdStop();
					unit->CmdSetMoveState(CCircuitDef::MoveType::ROAM);
				)
				// not dropped as broken: it stood without an order for the rest of the game. CanMoveToPos is no test of it,
				// it refused the ground 66 units had just walked onto
				circuit->LeaveSquad(unit);
//				circuit->GetBuilderManager()->EnqueueTask(TaskB::Reclaim(IBuilderTask::Priority::HIGH, unit));
			}
		}

		validUnits.clear();
		state = State::ROAM;
		return false;
	}

	if (threatMap->GetThreatAt(groupPos) >= THREAT_MIN) {
		validUnits.clear();
		state = State::ROAM;
		return false;
	}

	bool wasRegroup = (State::REGROUP == state);
	state = State::ROAM;

	// apex: wait only while less than half the squad's power stands together at
	// the front; one reinforcement walking up is not worth stopping for
	// (apexearth: "10 units turning into 11 -- are you really going to wait?").
	const float sqMaxDist = SQUARE(std::max<float>(SQUARE_SIZE * 8 * validUnits.size(), highestRange));
	float powNear = 0.f, powAll = 0.f;
	bool anyOut = false;
	for (CCircuitUnit* unit : validUnits) {
		const float p = std::max(unit->GetCircuitDef()->GetPower(), 1.f);
		powAll += p;
		if (groupPos.SqDistance2D(unit->GetLastPos()) > sqMaxDist) {
			anyOut = true;
		} else {
			powNear += p;
		}
	}
	if (anyOut && ((powNear * 2.f < powAll) || IsStockTask())) {
		state = State::REGROUP;
	}
	{
		struct Tally { int hold = 0, go = 0, logAt = 0; };
		static std::map<const CCircuitAI*, Tally> tally;
		Tally& t = tally[circuit];
		if (anyOut) {
			++((State::REGROUP == state) ? t.hold : t.go);
		}
		if (frame >= t.logAt) {
			t.logAt = frame + FRAMES_PER_SEC * 60;
			circuit->LOG("apex: regroup held=%i kept-going=%i", t.hold, t.go);
		}
	}

	if (!wasRegroup && (State::REGROUP == state)) {
		if (utils::is_equal_pos(prevGroupPos, groupPos)) {
			TRY_UNIT(circuit, leader,
				leader->CmdStop();
				leader->CmdSetMoveState(CCircuitDef::MoveType::ROAM);
			)
			circuit->LeaveSquad(leader);
//			circuit->GetBuilderManager()->EnqueueTask(TaskB::Reclaim(IBuilderTask::Priority::HIGH, leader));
		}
		prevGroupPos = groupPos;
	}

	validUnits.clear();
	return State::REGROUP == state;
}

void ISquadTask::ActivePath(float speed)
{
	for (CCircuitUnit* unit : units) {
		if (unit->GetTravelAct() != nullptr) {
			unit->GetTravelAct()->SetPath(pPath, speed);
		}
	}
}

NSMicroPather::HitFunc ISquadTask::GetHitTest() const
{
	CTerrainManager* terrainMgr = manager->GetCircuit()->GetTerrainManager();
	const std::vector<SSector>& sectors = terrainMgr->GetAreaData()->sector;
	const int sectorXSize = terrainMgr->GetSectorXSize();
	const int convert = terrainMgr->GetConvertStoP();
	const float aimLift = leader->GetCircuitDef()->GetHeight() * 0.5f;  // TODO: Use aim-pos of attacker and enemy
	const float maxHeight = leader->GetCircuitDef()->GetMaxRange() * 0.4f;
	return [&sectors, sectorXSize, aimLift, maxHeight, convert](int2 start, int2 end) {  // losTest
		const float startHeight = sectors[start.y * sectorXSize + start.x].maxElevation + aimLift;
		const float diffHeight = sectors[end.y * sectorXSize + end.x].maxElevation + SQUARE_SIZE - startHeight;
		// check vertical angle
		const float absDiffHeight = std::fabs(diffHeight);
		if (absDiffHeight > maxHeight) {
			const float dirX = (end.x - start.x) * convert;
			const float dirY = (end.y - start.y) * convert;
			const float len = std::sqrt(SQUARE(dirX) + SQUARE(dirY) + SQUARE(absDiffHeight));
			if (absDiffHeight > SQRT_3_2 * len) {  // cos(a) > sqrt(3)/2; a < 30 deg
				return false;
			}
		}
		// All octant line draw
		const int dx =  abs(end.x - start.x), sx = start.x < end.x ? 1 : -1;
		const int dy = -abs(end.y - start.y), sy = start.y < end.y ? 1 : -1;
		int err = dx + dy;  // error value e_xy
		for (int x = start.x, y = start.y;;) {
			const int e2 = 2 * err;
			if (e2 >= dy) {  // e_xy + e_x > 0
				if (x == end.x) break;
				err += dy; x += sx;
			}
			if (e2 <= dx) {  // e_xy + e_y < 0
				if (y == end.y) break;
				err += dx; y += sy;
			}

			const float t = std::fabs((dx > -dy) ? float(x - start.x) / dx : float(y - start.y) / dy);
			if (sectors[y * sectorXSize + x].maxElevation > diffHeight * t + startHeight) {
				return false;
			}
		}
		return true;
	};
}

// How far `u` keeps from an enemy of def `t`; 0 when it cannot outrange the
// D-gun or outrun its owner, -1 when it is fodder: the metal of `t` it destroys
// before it dies pays for itself. `hold` is the ring it stands on, midway
// between their reach and ours.
float ISquadTask::DGunKeepOut(const CCircuitAI* circuit, CCircuitDef* u, CCircuitDef* t, float& hold)
{
	const float reach = t->GetDGunReach();
	if ((reach <= 0.f) || u->IsAbleToFly() || (t->GetSpeed() >= u->GetSpeed())) {
		return 0.f;
	}
	const float keep = reach + t->GetSpeed() * DGUN_REACT_S + u->GetRadius();
	const float ours = u->GetAutoRange(CCircuitDef::RangeType::LAND);
	if (ours <= keep) {
		return 0.f;
	}
	const float shot = t->GetDGunShotAt(u->GetArmorType());
	const float alive = (shot >= u->GetHealth())
			? t->GetDGunReload()
			: u->GetHealth() / std::max(circuit->DpsVs(t, false), 1.f);
	const float worth = circuit->DpsVs(u, false) * alive * t->GetCostM() / std::max(t->GetHealth(), 1.f);
	if (worth >= u->GetCostM()) {
		return -1.f;
	}
	hold = 0.5f * (keep + ours);
	return keep;
}

bool ISquadTask::IsInsideDGun(int frame)
{
	CCircuitAI* circuit = manager->GetCircuit();
	const std::vector<SDGunThreat>& dts = circuit->GetDGunThreats();
	for (const SDGunThreat& d : dts) {
		CCircuitDef* tdef = circuit->GetCircuitDefSafe(d.defId);
		if (tdef == nullptr) {
			continue;
		}
		for (CCircuitUnit* unit : units) {
			const AIFloat3& p = unit->GetPos(frame);
			const float sqD = SQUARE(p.x - d.x) + SQUARE(p.z - d.z);
			if (sqD > SQUARE(highestRange)) {
				continue;
			}
			float hold;
			const float keep = DGunKeepOut(circuit, unit->GetCircuitDef(), tdef, hold);
			if ((keep > 0.f) && (sqD < SQUARE(keep))) {
				return true;
			}
		}
	}
	return false;
}

namespace {
struct STgtStat {
	int eng = 0, alloc = 0, tgts = 0, asg = 0, picks = 0, ord = 0, ordSplit = 0;
	float asgM = 0.f, nearM = 0.f, pickM = 0.f, pickNearM = 0.f, doseF = 0.f, overF = 0.f;
	int killN[3] = {0, 0, 0};
	float killM[3] = {0.f, 0.f, 0.f};
	int logAt = -1;
};
std::map<int, STgtStat> tgtStats;  // per team

STgtStat& TgtStat(CCircuitAI* circuit)
{
	STgtStat& s = tgtStats[circuit->GetTeamId()];
	const int frame = circuit->GetLastFrame();
	if ((s.logAt >= 0) && (frame >= s.logAt)) {
		circuit->LOG("apex: target-stat t=%i tv=%.2f eng=%i alloc=%i tgts=%i asg=%i asgM=%.0f nearM=%.0f"
				" ord=%i split=%i picks=%i pickM=%.0f pickNearM=%.0f kills=%i/%i/%i killM=%.0f/%.0f/%.0f overkill=%.2f",
				circuit->GetTeamId(), circuit->GetTunable("apex_target_value", 0.f), s.eng, s.alloc, s.tgts, s.asg,
				s.asgM, s.nearM, s.ord, s.ordSplit, s.picks, s.pickM, s.pickNearM,
				s.killN[0], s.killN[1], s.killN[2], s.killM[0], s.killM[1], s.killM[2],
				(s.doseF > 0.f) ? s.overF / s.doseF : 0.f);
		s = STgtStat();
	}
	if (s.logAt < 0) {
		s.logAt = frame + FRAMES_PER_SEC * 60;
	}
	return s;
}
}  // namespace

void ISquadTask::NoteTargetKill(CCircuitAI* circuit, CCircuitDef* edef)
{
	if (edef == nullptr) {
		return;
	}
	const float m = edef->GetCostM();
	const int k = (m < 100.f) ? 0 : (m < 1000.f) ? 1 : 2;
	STgtStat& s = TgtStat(circuit);
	++s.killN[k];
	s.killM[k] += m;
}

void ISquadTask::NoteTargetPick(CCircuitAI* circuit, float pickM, float nearM)
{
	STgtStat& s = TgtStat(circuit);
	++s.picks;
	s.pickM += pickM;
	s.pickNearM += nearM;
}

ISquadTask::SFire ISquadTask::SquadFire() const
{
	const CCircuitAI* circuit = manager->GetCircuit();
	SFire f;
	float cost = 0.f;
	float hp = 0.f;
	f.armedRange = std::numeric_limits<float>::max();
	for (CCircuitUnit* u : units) {
		CCircuitDef* d = u->GetCircuitDef();
		cost += d->GetCostM();
		hp += d->GetHealth();
		if (d->GetRawDps() <= 0.f) {
			continue;
		}
		if (d->HasSurfToAir() || d->HasSubToAir()) {
			f.dpsAir += circuit->DpsVs(d, true);
		}
		if (d->HasSurfToLand() || d->HasSurfToWater() || d->HasSubToLand() || d->HasSubToWater()) {
			f.dpsSurf += circuit->DpsVs(d, false);
		}
		f.armedRange = std::min(f.armedRange, circuit->RangeVs(d, false));
	}
	if (f.armedRange == std::numeric_limits<float>::max()) {
		f.armedRange = 0.f;
	}
	f.mph = cost / std::max(hp, 1.f);
	if (leader != nullptr) {
		f.ownPow = std::max(leader->GetCircuitDef()->GetPower(), 1.f);
		f.air = leader->GetCircuitDef()->IsAbleToFly();
	}
	return f;
}

float ISquadTask::FireAt(const SFire& f, const CCircuitDef* edef)
{
	return edef->IsAbleToFly() ? f.dpsAir : f.dpsSurf;
}

// Gunships sent to one point stack on it (his 10-15): the ground rule's spacing per unit, widened to
// twice the splash of the enemy's ground AA as the bombers' grid is.
void ISquadTask::AssignFlierSlots(int frame)
{
	std::vector<CCircuitUnit*> fliers;
	for (CCircuitUnit* u : units) {
		if (u->GetCircuitDef()->IsAbleToFly()) {
			fliers.push_back(u);
		}
	}
	const int n = (int)fliers.size();
	if (n < 2 || (manager->GetCircuit()->GetTunable("apex_air_form", 1.f) <= 0.f)) {
		for (CCircuitUnit* u : fliers) {
			u->ClearFormSlot();
		}
		return;
	}
	if (frame >= flierSplashAt) {
		flierSplashAt = frame + FRAMES_PER_SEC * 30;
		flierSplash = 0.f;
		for (const auto& kv : manager->GetCircuit()->GetEnemyInfos()) {
			const CCircuitDef* d = kv.second->GetCircuitDef();
			if ((d != nullptr) && !d->IsAbleToFly() && d->IsRoleAA() && (d->GetAoe() > flierSplash)) {
				flierSplash = d->GetAoe();
			}
		}
	}
	float s = 2.f * flierSplash;
	for (CCircuitUnit* u : fliers) {
		const CCircuitDef* d = u->GetCircuitDef();
		s = std::max(s, std::min(400.f, std::max(16.f * d->GetFootX(), 0.25f * d->GetMaxRange())));
	}
	// A LINE, AS DEEP AS ALL OF IT CAN FIRE: the front row hovers at about two thirds of its range, so a row more than
	// the last third behind it shoots at nothing. A square of 43 Dragons stood seven rows deep.
	float range = std::numeric_limits<float>::max();
	for (CCircuitUnit* u : fliers) {
		range = std::min(range, u->GetCircuitDef()->GetMaxRange());
	}
	int rows = 1 + (int)(range / 3.f / std::max(s, 1.f));
	int cols = (n + rows - 1) / rows;
	// ...and no farther from the leader than IsMustRegroup lets a unit stand: spread for a 212 splash, 43 Dragons made a
	// line 17,850 wide that was held regrouping
	const float together = std::max<float>(SQUARE_SIZE * 8 * n, range);
	float least = std::numeric_limits<float>::max();
	for (int k = cols; (k >= 1) && (least > together); --k) {  // the widest that fits, else the most compact
		const int deep = (n + k - 1) / k;
		const float r = std::hypot(0.5f * k * s, (float)(deep - 1) * s);
		if (r < least) {
			least = r;
			cols = k;
			rows = deep;
		}
	}
	const auto lead = std::find(fliers.begin(), fliers.end(), leader);
	if (lead != fliers.end()) {
		std::iter_swap(lead, fliers.begin() + cols / 2);
	}
	for (int i = 0; i < n; ++i) {
		const float lat = ((float)(i % cols) - 0.5f * (float)(cols - 1)) * s;
		const float depth = (float)(i / cols) * s;
		if ((fliers[i]->GetFormLateral() != lat) || (fliers[i]->GetFormDepth() != depth)) {
			fliers[i]->SetFormSlot(lat, -RgtVector, depth);
		}
	}
	if (frame >= flierLogAt) {
		flierLogAt = frame + FRAMES_PER_SEC * 60;
		manager->GetCircuit()->LOG("apex: squad air-formation n=%d cols=%d rows=%d spacing=%.0f range=%.0f splash=%.0f", n, cols, rows, s, range, flierSplash);
	}
}

// WHAT DIES TAKES THE WING WITH IT: gunships hover at about two thirds of their range, 250 from a commander whose
// explosion reaches 350, and 15 of 16 died in the frame he did. Once his health is down to what the wing deals while
// the orders go round and the rest fly clear, only the finishers stay: each one is lost to the blast, and fewer of
// them leave him shooting for longer. -1: everyone fires.
int ISquadTask::BlastFinishers() const
{
	static constexpr float CLEAR_S = 3.f;  // up to 2 s between orders, 1 s to fly out
	CEnemyInfo* e = GetTarget();
	CCircuitDef* ed = (e != nullptr) ? e->GetCircuitDef() : nullptr;
	if ((ed == nullptr) || (ed->GetBlastRadius() <= 1.f) || (ed->GetBlastDamage() <= 0.f)) {
		return -1;
	}
	const SFire f = SquadFire();
	const float dps = FireAt(f, ed);
	const float hp = EnemyHp(e);
	if ((dps <= 0.f) || (hp > dps * CLEAR_S)) {
		return -1;
	}
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	const float R = ed->GetBlastRadius();
	float cost = 0.f;
	bool lethal = false;
	for (CCircuitUnit* u : units) {
		cost += u->GetCircuitDef()->GetCostM();
		const float x = u->GetPos(frame).distance2D(e->GetPos()) / R;
		if (x < 1.f) {
			const float dmg = ed->GetBlastDamage() * (1.f - x) / std::max(1.f - x * ed->GetBlastEdge(), 0.01f);
			lethal |= dmg >= u->GetCircuitDef()->GetHealth();
		}
	}
	const float n = (float)units.size();
	if (!lethal || (n < 2.f) || (cost <= 0.f)) {
		return -1;
	}
	// k planes lost cost k * cost/n; he fires for hp / (k * dps/n) seconds: the k where the two sum least
	const float fireM = circuit->DpsVs(ed, f.air) * f.mph;
	const float k = std::sqrt(hp * fireM * n * n / (dps * cost));
	return std::min(std::max((int)std::ceil(k), 1), (int)units.size());
}

float ISquadTask::EnemyHp(CEnemyInfo* e)
{
	float h = e->GetHealth();
	if ((h <= 0.f) && (e->GetCircuitDef() != nullptr)) {
		h = e->GetCircuitDef()->GetHealth();
	}
	return std::max(h, 1.f);
}

// A building is worth its metal over the threat faced to take it (FindTarget's pull, so the wall
// is still walked past to the economy); an army unit, its metal plus what it kills of ours while
// it lives -- longer by the walk in when it outranges our shortest gun (docs/doctrine.md: long range first).
float ISquadTask::TargetWorth(const SFire& f, CEnemyInfo* e, float horizonS) const
{
	CCircuitDef* ed = e->GetCircuitDef();
	if (ed == nullptr) {
		return std::max(e->GetCost(), 1.f);
	}
	const float cost = std::max(ed->GetCostM(), 1.f);
	if (!ed->IsMobile()) {
		return cost * f.ownPow / (ed->GetPower() + f.ownPow);
	}
	const bool hitsUs = f.air ? (ed->HasSurfToAir() || ed->HasSubToAir())
			: (ed->HasSurfToLand() || ed->HasSurfToWater() || ed->HasSubToLand() || ed->HasSubToWater());
	if (!hitsUs) {
		return cost;
	}
	const CCircuitAI* circuit = manager->GetCircuit();
	const float approachS = std::max(circuit->RangeVs(ed, f.air) - f.armedRange, 0.f) / std::max(lowestSpeed, 1.f);
	return cost + circuit->DpsVs(ed, f.air) * f.mph * (horizonS + approachS);
}

bool ISquadTask::FireStale() const
{
	CCircuitAI* circuit = manager->GetCircuit();
	for (const auto& kv : fireAt) {
		CEnemyInfo* e = circuit->GetEnemyInfo(kv.second);
		if ((e == nullptr) || !e->IsInLOS()) {
			return true;
		}
	}
	return false;
}

// LETHAL DOSES (docs/doctrine.md Targets): the targets in reach of the engagement, best metal per second
// of our fire first; each takes the members whose fire kills it within one re-issue (3 s), the
// smallest that finishes it, and the rest go on to the next. apply=false only measures the
// squad as it fights today, every member on the squad's one target.
void ISquadTask::AllocateFire(int frame, const AIFloat3& tPos, bool apply)
{
	static constexpr float DOSE_S = 3.f;  // = Attack's repeat cadence
	CCircuitAI* circuit = manager->GetCircuit();
	allocFrame = frame;
	fireAt.clear();
	const SFire f = SquadFire();
	struct SCand { CEnemyInfo* e; AIFloat3 pos; float hp, cost, w, got; bool air; int cat; };
	std::vector<SCand> cands;
	const float sqR = SQUARE(highestRange + DEFAULT_SLACK);
	float clearS = 0.f;
	for (const auto& kv : circuit->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		CCircuitDef* ed = e->GetCircuitDef();
		if ((ed == nullptr) || e->IsHidden() || !e->IsInLOS() || ed->IsIgnore()
			|| (e->GetPos().SqDistance2D(tPos) > sqR))
		{
			continue;
		}
		const float dps = FireAt(f, ed);
		if (dps <= 0.f) {
			continue;
		}
		const float hp = EnemyHp(e);
		clearS += hp / dps;
		cands.push_back({e, e->GetPos(), hp, ed->GetCostM(), dps / hp, 0.f, ed->IsAbleToFly(), ed->GetCategory()});
	}
	if (cands.empty()) {
		return;
	}
	for (SCand& c : cands) {
		c.w *= TargetWorth(f, c.e, clearS);
	}
	std::sort(cands.begin(), cands.end(), [](const SCand& a, const SCand& b) { return a.w > b.w; });

	struct SMem { CCircuitUnit* u; AIFloat3 pos; float dpsS, dpsA, rangeS, rangeA; int cat; bool air, surf; int tgt; };
	std::vector<SMem> mem;
	for (CCircuitUnit* u : units) {
		CCircuitDef* d = u->GetCircuitDef();
		if ((u->Blocker() != nullptr) || (d->GetRawDps() <= 0.f)) {
			continue;
		}
		mem.push_back({u, u->GetPos(frame), circuit->DpsVs(d, false), circuit->DpsVs(d, true),
				circuit->RangeVs(d, false), circuit->RangeVs(d, true),
				d->GetTargetCategory(), d->HasSurfToAir() || d->HasSubToAir(),
				d->HasSurfToLand() || d->HasSurfToWater() || d->HasSubToLand() || d->HasSubToWater(), -1});
	}
	auto canHit = [](const SMem& m, const SCand& c) {
		return (c.air ? m.air : m.surf) && ((c.cat & m.cat) != 0)
				&& (m.pos.SqDistance2D(c.pos) <= SQUARE(c.air ? m.rangeA : m.rangeS));
	};
	auto dpsOn = [](const SMem& m, const SCand& c) { return c.air ? m.dpsA : m.dpsS; };

	STgtStat& st = TgtStat(circuit);
	++st.alloc;
	int mainIdx = -1;
	for (size_t i = 0; i < cands.size(); ++i) {
		if (cands[i].e == GetTarget()) {
			mainIdx = (int)i;
		}
	}
	CCircuitDef* mainDef = GetTarget()->GetCircuitDef();
	const float mainCost = (mainDef != nullptr) ? mainDef->GetCostM() : 0.f;
	for (SMem& m : mem) {
		float best = std::numeric_limits<float>::max();
		float bestM = -1.f;
		for (const SCand& c : cands) {
			const float d = canHit(m, c) ? m.pos.SqDistance2D(c.pos) : best;
			if (d < best) {
				best = d;
				bestM = c.cost;
			}
		}
		if (bestM < 0.f) {
			continue;
		}
		st.nearM += bestM;
		if (!apply) {
			++st.asg;
			st.asgM += mainCost;
			if ((mainIdx >= 0) && canHit(m, cands[mainIdx])) {
				cands[mainIdx].got += dpsOn(m, cands[mainIdx]);
			}
		}
	}

	if (apply) {
		for (size_t i = 0; i < cands.size(); ++i) {
			SCand& c = cands[i];
			float need = c.hp;
			while (need > 0.f) {
				int pick = -1;
				for (size_t k = 0; k < mem.size(); ++k) {
					if ((mem[k].tgt >= 0) || !canHit(mem[k], c)) {
						continue;
					}
					if (pick < 0) {
						pick = (int)k;
						continue;
					}
					const float dk = dpsOn(mem[k], c) * DOSE_S;
					const float dp = dpsOn(mem[pick], c) * DOSE_S;
					const bool kFin = dk >= need;
					const bool pFin = dp >= need;
					if ((kFin && (!pFin || (dk < dp))) || (!kFin && !pFin && (dk > dp))) {
						pick = (int)k;
					}
				}
				if (pick < 0) {
					break;
				}
				mem[pick].tgt = (int)i;
				c.got += dpsOn(mem[pick], c);
				need -= dpsOn(mem[pick], c) * DOSE_S;
			}
		}
		for (SMem& m : mem) {
			for (size_t i = 0; (m.tgt < 0) && (i < cands.size()); ++i) {
				if (canHit(m, cands[i])) {
					m.tgt = (int)i;
					cands[i].got += dpsOn(m, cands[i]);
				}
			}
			if (m.tgt >= 0) {
				fireAt[m.u->GetId()] = cands[m.tgt].e->GetId();
				++st.asg;
				st.asgM += cands[m.tgt].cost;
			}
		}
	}
	for (const SCand& c : cands) {
		if (c.got > 0.f) {
			++st.tgts;
			st.doseF += c.got * DOSE_S;
			st.overF += std::max(c.got * DOSE_S - c.hp, 0.f);
		}
	}
}

namespace {
enum { FC_TOWER = 0, FC_COM, FC_RIOT, FC_OTHER, FC_ECO, FC_N };
const char* const FC_NAME[FC_N] = {"tower", "com", "riot", "other", "eco"};
constexpr float FOCUS_TRAVEL_S = 3.f;  // comfight's reach: one pass plus the turn
constexpr float FOCUS_DOSE_S = 3.f;  // = Attack's repeat cadence
constexpr int FOCUS_TICK = FRAMES_PER_SEC;
constexpr int FOCUS_END = FRAMES_PER_SEC * 5;

struct SFocusStat {
	int ticks = 0, eps = 0, epsOrd = 0, ended = 0, asg = 0, oneShot = 0, idle = 0, setN = 0, pend = 0, held = 0;
	int firing = 0, contactN = 0;
	int killN[FC_N] = {}, killOrd[FC_N] = {}, firstN[FC_N] = {}, topN[FC_N] = {};
	int ttkN = 0, lostInN = 0, lostOutN = 0;
	float ttkS = 0.f, epS = 0.f, lostInM = 0.f, lostOutM = 0.f;
	long long ns = 0;
	int logAt = -1;
};
std::map<int, SFocusStat> focusStats;  // per team

int FocusClass(CCircuitDef* ed)
{
	if ((ed == nullptr) || !ed->IsAttacker()) {
		return FC_ECO;
	}
	if (ed->IsEnemyRoleAny(CCircuitDef::RoleMask::COMM)) {
		return FC_COM;
	}
	if (!ed->IsMobile()) {
		return FC_TOWER;
	}
	return ed->IsEnemyRoleAny(CCircuitDef::RoleMask::RIOT) ? FC_RIOT : FC_OTHER;
}

SFocusStat& FocusStat(CCircuitAI* circuit)
{
	SFocusStat& s = focusStats[circuit->GetTeamId()];
	const int frame = circuit->GetLastFrame();
	if ((s.logAt >= 0) && (frame >= s.logAt)) {
		std::string kills, first, top;
		for (int c = 0; c < FC_N; ++c) {
			kills += utils::string_format(" %s=%i@%.1f", FC_NAME[c], s.killN[c],
					(s.killN[c] > 0) ? float(s.killOrd[c]) / s.killN[c] : 0.f);
			first += utils::string_format("%s%s:%i", (c > 0) ? "," : "", FC_NAME[c], s.firstN[c]);
			top += utils::string_format("%s%s:%i", (c > 0) ? "," : "", FC_NAME[c], s.topN[c]);
		}
		circuit->LOG("apex: focus-stat t=%i on=%i ticks=%i fights=%i ordered=%i ended=%i meanS=%.1f held=%i asg=%i"
				" oneShot=%i idle=%i set=%i pend=%i shotShare=%.2f kills%s first=%s top=%s firstArmedS=%.1f/%i"
				" lostIn=%i/%.0f lostOut=%i/%.0f us=%.0f usTick=%.1f",
				circuit->GetTeamId(), (circuit->GetTunable("apex_focus_fire", 0.f) > 0.f) ? 1 : 0,
				s.ticks, s.eps, s.epsOrd, s.ended, (s.ended > 0) ? s.epS / s.ended : 0.f, s.held, s.asg,
				s.oneShot, s.idle, s.setN, s.pend, (s.contactN > 0) ? float(s.firing) / s.contactN : 0.f,
				kills.c_str(), first.c_str(), top.c_str(),
				(s.ttkN > 0) ? s.ttkS / s.ttkN : 0.f, s.ttkN,
				s.lostInN, s.lostInM, s.lostOutN, s.lostOutM,
				s.ns * 1e-3, (s.ticks > 0) ? s.ns * 1e-3 / s.ticks : 0.0);
		s = SFocusStat();
	}
	if (s.logAt < 0) {
		s.logAt = frame + FRAMES_PER_SEC * 60;
	}
	return s;
}
}  // namespace

bool ISquadTask::FocusLive(int frame) const
{
	return (focusEp >= 0) && (frame - focusSeen <= FOCUS_END);
}

bool ISquadTask::IsFocusFight() const
{
	return focusOn && (focusEp >= 0) && (manager->GetCircuit()->GetLastFrame() - focusSeen <= FOCUS_TICK * 2);
}

void ISquadTask::FocusScript(int frame)
{
	FocusTick(frame, true);
}

// FOCUS FIRE, THEIR DAMAGE FIRST (docs/doctrine.md When to fight, his 10-16). Contact = an armed enemy whose
// reach, plus 3 s of its walk and ours, covers one of us. Each enemy we can hit is ranked by the damage it
// deals us (splash over our clump, overkill capped at our mean hp, one D-gun kill per reload) over the time
// our group takes to kill it (hp + shield over the fire that can reach it, plus the walk into range); what
// deals us none comes after every armed one, by metal per second. Doses among the members in range: the
// nearest until the target dies within one re-issue, the rest to the next. A member the target kills in
// one hit takes the next one it can. Set-target only (his 10-16): nobody is moved.
bool ISquadTask::FocusTick(int frame, bool issue)
{
	if (frame < focusNext) {
		return !focusAt.empty();
	}
	focusNext = frame + FOCUS_TICK;
	CCircuitAI* circuit = manager->GetCircuit();
	const auto t0 = std::chrono::steady_clock::now();
	SFocusStat& st = FocusStat(circuit);
	focusOn = circuit->GetFightTunable("apex_focus_fire", 0.f, IsStockTask()) > 0.f;
	focusAt.clear();
	focusOrder.clear();
	if ((focusEp >= 0) && (frame - focusSeen > FOCUS_END)) {
		++st.ended;
		st.epS += float(focusSeen - focusEp) / FRAMES_PER_SEC;
		focusEp = -1;
	}
	if ((leader == nullptr) || leader->GetCircuitDef()->IsAbleToFly()) {
		return false;
	}

	struct SMem { CCircuitUnit* u; AIFloat3 pos; float dpsS, dpsA, rangeS, rangeA, speed, hp; int cat; bool air, surf; int tgt; };
	std::vector<SMem> mem;
	AIFloat3 mid = ZeroVector;
	float maxRange = 0.f, maxSpeed = 0.f, hpSum = 0.f;
	for (CCircuitUnit* u : units) {
		CCircuitDef* d = u->GetCircuitDef();
		if ((u->Blocker() != nullptr) || (d->GetRawDps() <= 0.f) || d->IsAbleToFly()) {
			continue;
		}
		const AIFloat3& p = u->GetPos(frame);
		mem.push_back({u, p, circuit->DpsVs(d, false), circuit->DpsVs(d, true), circuit->RangeVs(d, false), circuit->RangeVs(d, true), d->GetSpeed(), std::max(d->GetHealth(), 1.f),
				d->GetTargetCategory(), d->HasSurfToAir() || d->HasSubToAir(),
				d->HasSurfToLand() || d->HasSurfToWater() || d->HasSubToLand() || d->HasSubToWater(), -1});
		mid += p;
		maxRange = std::max(maxRange, d->GetMaxRange());
		maxSpeed = std::max(maxSpeed, d->GetSpeed());
		hpSum += mem.back().hp;
	}
	if (mem.empty()) {
		return false;
	}
	++st.ticks;
	const float n = float(mem.size());
	mid /= n;
	float spreadMax = 0.f, spreadSum = 0.f;
	for (const SMem& m : mem) {
		const float d = mid.distance2D(m.pos);
		spreadMax = std::max(spreadMax, d);
		spreadSum += d;
	}
	const float spread = std::max(spreadSum / n, SQUARE_SIZE * 2.f);
	const float meanHp = hpSum / n;
	const int armor = leader->GetCircuitDef()->GetArmorType();

	struct SCand { CEnemyInfo* e; AIFloat3 pos; float hp, threat, alpha, cost, key; int cls, cat; bool air, engaging; };
	std::vector<SCand> cands;
	bool contact = false;
	for (const auto& kv : circuit->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		CCircuitDef* ed = e->GetCircuitDef();
		if ((ed == nullptr) || e->IsHidden() || !e->IsInRadarOrLOS() || ed->IsIgnore()) {
			continue;
		}
		const AIFloat3& ep = e->GetPos();
		const float eRange = circuit->RangeVs(ed, false);
		const float eSpeed = ed->GetSpeed();
		const float reach = spreadMax + std::max(maxRange, eRange) + FOCUS_TRAVEL_S * (maxSpeed + eSpeed);
		if (mid.SqDistance2D(ep) > SQUARE(reach)) {
			continue;
		}
		const bool hitsUs = ed->IsAttacker() && !e->IsBeingBuilt() && !e->IsDisarmed()
				&& (ed->HasSurfToLand() || ed->HasSurfToWater() || ed->HasSubToLand() || ed->HasSubToWater());
		float threat = 0.f;
		float alpha = 0.f;
		bool engaging = false;
		if (hitsUs) {
			alpha = circuit->DmgVs(ed, false);
			float dps = circuit->DpsVs(ed, false);
			if (alpha > meanHp) {
				dps *= meanHp / alpha;
			}
			const float r = ed->GetAoe() / spread;
			dps *= 1.f + (n - 1.f) * std::min(r * r, 1.f) / 3.f;
			if (ed->GetDGunReach() > 0.f) {
				dps += std::min(ed->GetDGunShotAt(armor), meanHp) / std::max(ed->GetDGunReload(), 1.f);
			}
			threat = dps;
			const float sqR = SQUARE(eRange + (eSpeed + maxSpeed) * FOCUS_TRAVEL_S);
			for (const SMem& m : mem) {
				if (m.pos.SqDistance2D(ep) <= sqR) {
					engaging = true;
					break;
				}
			}
			contact |= engaging;
		}
		cands.push_back({e, ep, EnemyHp(e) + std::max(e->GetShieldPower(), 0.f), threat, alpha,
				std::max(ed->GetCostM(), 1.f), 0.f, FocusClass(ed), ed->GetCategory(), ed->IsAbleToFly(), engaging});
	}
	if (!contact) {
		st.ns += std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - t0).count();
		return false;
	}

	auto canHit = [](const SMem& m, const SCand& c) { return (c.air ? m.air : m.surf) && ((c.cat & m.cat) != 0); };
	auto rangeOn = [](const SMem& m, const SCand& c) { return c.air ? m.rangeA : m.rangeS; };
	auto inRange = [&rangeOn](const SMem& m, const SCand& c) { return m.pos.SqDistance2D(c.pos) <= SQUARE(rangeOn(m, c)); };
	auto dpsOn = [](const SMem& m, const SCand& c) { return c.air ? m.dpsA : m.dpsS; };
	// kill time counts the fire already in range and the fire 3 s of walking brings (the task's own movement)
	for (SCand& c : cands) {
		float dps = 0.f, trav = 0.f;
		for (const SMem& m : mem) {
			if (!canHit(m, c)) {
				continue;
			}
			const float d = m.pos.distance2D(c.pos);
			if (d <= rangeOn(m, c) + FOCUS_TRAVEL_S * m.speed) {
				dps += dpsOn(m, c);
				trav += dpsOn(m, c) * std::max(d - rangeOn(m, c), 0.f) / std::max(m.speed, 1.f);
			}
		}
		if (dps <= 0.f) {
			c.key = -1.f;
			continue;
		}
		const float ttk = (c.hp + trav) / dps;
		c.key = ((c.threat > 0.f) ? c.threat : c.cost) / ttk;
	}
	cands.erase(std::remove_if(cands.begin(), cands.end(), [](const SCand& c) { return c.key < 0.f; }), cands.end());
	if (cands.empty()) {
		st.ns += std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - t0).count();
		return false;
	}
	std::sort(cands.begin(), cands.end(), [](const SCand& a, const SCand& b) {
		const bool aa = a.threat > 0.f, ba = b.threat > 0.f;
		return (aa != ba) ? aa : (a.key > b.key);
	});

	// doses only among the members already in range of the target; the rest wait on the first one they can hit
	auto oneShot = [](const SMem& m, const SCand& c) { return (c.threat > 0.f) && (c.alpha >= m.hp); };
	std::vector<std::pair<float, int>> elig;
	for (size_t i = 0; i < cands.size(); ++i) {
		const SCand& c = cands[i];
		elig.clear();
		for (size_t k = 0; k < mem.size(); ++k) {
			if ((mem[k].tgt < 0) && canHit(mem[k], c) && inRange(mem[k], c) && !oneShot(mem[k], c)) {
				elig.push_back({mem[k].pos.SqDistance2D(c.pos), (int)k});
			}
		}
		std::sort(elig.begin(), elig.end());
		float need = c.hp;
		for (const auto& p : elig) {
			if (need <= 0.f) {
				break;
			}
			mem[p.second].tgt = (int)i;
			need -= dpsOn(mem[p.second], c) * FOCUS_DOSE_S;
		}
	}
	for (SMem& m : mem) {
		bool sawOneShot = false;
		bool firing = false;
		int wait = -1;
		for (size_t i = 0; i < cands.size(); ++i) {
			if (!canHit(m, cands[i])) {
				continue;
			}
			const bool in = inRange(m, cands[i]);
			firing |= in;
			if (oneShot(m, cands[i])) {
				sawOneShot = true;
				continue;
			}
			if ((m.tgt < 0) && in) {
				m.tgt = (int)i;
			}
			if (wait < 0) {
				wait = (int)i;
			}
		}
		st.firing += firing ? 1 : 0;
		if (m.tgt < 0) {
			m.tgt = wait;
			st.pend += (wait >= 0) ? 1 : 0;
		}
		if (m.tgt < 0) {
			++st.idle;
			st.oneShot += sawOneShot ? 1 : 0;
			continue;
		}
		focusAt[m.u->GetId()] = cands[m.tgt].e->GetId();
		++st.asg;
	}
	st.contactN += (int)mem.size();
	for (const SCand& c : cands) {
		focusOrder.push_back(c.e->GetId());
	}
	if (focusEp < 0) {
		focusEp = frame;
		focusKillN = 0;
		focusArmedKilled = false;
		focusOrdered = false;
		++st.eps;
		++st.topN[cands.front().cls];
	}
	focusSeen = frame;

	// set-target only: it moves nobody, and a member out of range keeps the engine's pick until it walks in
	if (focusOn && issue) {
		for (const SMem& m : mem) {
			if ((m.tgt < 0) || !inRange(m, cands[m.tgt]) || (m.u->GetTgtHeldId() == cands[m.tgt].e->GetId())) {
				continue;
			}
			TRY_UNIT(circuit, m.u,
				m.u->CmdSetTarget(cands[m.tgt].e);
			)
			++st.setN;
			st.epsOrd += focusOrdered ? 0 : 1;
			focusOrdered = true;
		}
	}
	st.ns += std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - t0).count();
	return !focusAt.empty();
}


// COMMIT (docs/doctrine.md: commit with enough to win or stay out of reach): under apex_com_fight the fight
// estimate is the only thing that takes a group out of contact -- its fall-back is a script move, which
// runs before this -- so the task's own re-targeting (threat tests that drop the target) waits while the
// group is in contact and an armed enemy it can hit leads the order.
bool ISquadTask::FocusHold(int frame)
{
	CCircuitAI* circuit = manager->GetCircuit();
	if ((circuit->GetFightTunable("apex_focus_fire", 0.f, IsStockTask()) <= 0.f) || (circuit->GetFightTunable("apex_com_fight", 0.f, IsStockTask()) <= 0.f)) {
		return false;
	}
	if (!FocusTick(frame, false) || focusOrder.empty()) {
		return false;
	}
	CEnemyInfo* top = circuit->GetEnemyInfo(focusOrder.front());
	if ((top == nullptr) || (FocusClass(top->GetCircuitDef()) == FC_ECO)) {
		return false;
	}
	CEnemyInfo* t = GetTarget();
	if ((t == nullptr) || (std::find(focusOrder.begin(), focusOrder.end(), t->GetId()) == focusOrder.end())) {
		SetTarget(top);
		t = top;
	}
	position = t->GetPos();
	++FocusStat(circuit).held;
	return true;
}

void ISquadTask::OnUnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker)
{
	CCircuitAI* circuit = manager->GetCircuit();
	if (!unit->GetCircuitDef()->IsAbleToFly()) {
		SFocusStat& s = FocusStat(circuit);
		const float m = unit->GetCircuitDef()->GetCostM();
		if (FocusLive(circuit->GetLastFrame())) {
			++s.lostInN;
			s.lostInM += m;
		} else {
			++s.lostOutN;
			s.lostOutM += m;
		}
	}
	focusAt.erase(unit->GetId());
	IFighterTask::OnUnitDestroyed(unit, attacker);
}

void ISquadTask::NoteFocusKill(CCircuitAI* circuit, CCircuitUnit* killer, CEnemyInfo* enemy)
{
	if ((killer == nullptr) || (enemy == nullptr) || (killer->GetTask() == nullptr)) {
		return;
	}
	ISquadTask* sq = dynamic_cast<ISquadTask*>(killer->GetTask());
	const int frame = circuit->GetLastFrame();
	if ((sq == nullptr) || !sq->FocusLive(frame)) {
		return;
	}
	SFocusStat& s = FocusStat(circuit);
	const int c = FocusClass(enemy->GetCircuitDef());
	++sq->focusKillN;
	++s.killN[c];
	s.killOrd[c] += sq->focusKillN;
	s.firstN[c] += (sq->focusKillN == 1) ? 1 : 0;
	if ((c != FC_ECO) && !sq->focusArmedKilled) {
		sq->focusArmedKilled = true;
		++s.ttkN;
		s.ttkS += float(frame - sq->focusEp) / FRAMES_PER_SEC;
	}
}

void ISquadTask::Attack(const int frame)
{
	Attack(frame, GetTarget()->GetUnit()->IsCloaked());
}

void ISquadTask::Attack(const int frame, const bool isGround)
{
	if (IsStockTask()) {
		StockAttack(frame, isGround);
		return;
	}
	const AIFloat3& tPos = GetTarget()->GetPos();
	const bool isRepeatAttack = (frame >= attackFrame + FRAMES_PER_SEC * 3);
	attackFrame = isRepeatAttack ? frame : attackFrame;

	auto it = rangeUnits.begin()->second.begin();
	std::advance(it, rangeUnits.begin()->second.size() / 2);  // TODO: Optimize
	AIFloat3 dir = (*it)->GetPos(frame) - tPos;

	// Most gunships' guns are fixed forward: a ring point plus a set-target flies them side-on or away from what they
	// are to shoot. The attack order turns the hull, and holds it at range.
	if (leader->GetCircuitDef()->IsAbleToFly() || (std::fabs(dir.y) > leader->GetCircuitDef()->GetMaxRange() * 0.5f)) {
		const bool isNew = GetTarget()->GetId() != engTgt;
		engTgt = GetTarget()->GetId();
		if (isRepeatAttack || isNew) {
			attackFrame = frame;
			for (CCircuitUnit* unit : units) {
				if (unit->Blocker() != nullptr) {
					continue;  // Do not interrupt current action
				}
				if (unit->GetTravelAct() != nullptr) {
					unit->GetTravelAct()->StateWait();
				}

				unit->Attack(GetTarget(), isGround, frame + FRAMES_PER_SEC * 60);
			}
		}
		return;
	}

	const int targetTile = manager->GetCircuit()->GetInflMap()->Pos2Index(tPos);
	const float alpha = std::atan2(dir.z, dir.x);
	CCircuitDef* edef = GetTarget()->GetCircuitDef();
	const bool isStatic = (edef != nullptr) && !edef->IsMobile();
	// incorrect, it should check aoe in vicinity
	const float aoe = (edef != nullptr) ? edef->GetAoe() : SQUARE_SIZE;

	// A LONG GUN STANDS OUTSIDE EVERY TURRET IT KNOWS OF (apexearth 2026-10-08:
	// an Ambassador outranges most T2 turrets; kept at range, with scouts to see
	// for it, it need not die). The ring point slides round the target until no
	// known enemy static reaches it, else backs off along its bearing. Turrets
	// whose reach covers half the map (LRPC) cannot be stood outside of.
	CCircuitAI* circuit = manager->GetCircuit();
	struct SGun { AIFloat3 pos; float reach; float h; float d; };
	std::vector<SGun> guns;
	bool gunsBuilt = false;
	float squadHD = -1.f;
	auto buildGuns = [&]() {
		gunsBuilt = true;
		const float reachSq = SQUARE(highestRange + 2000.f);
		for (const auto& ekv : circuit->GetEnemyInfos()) {
			CEnemyInfo* e = ekv.second;
			CCircuitDef* gd = e->GetCircuitDef();
			if ((gd == nullptr) || gd->IsMobile() || !gd->HasSurfToLand()) {
				continue;
			}
			const float gr = gd->GetMaxRange(CCircuitDef::RangeType::LAND);
			if ((gr <= 0.f) || (gr > 2500.f) || (e->GetPos().SqDistance2D(tPos) > reachSq)) {
				continue;
			}
			const float gh = std::max(gd->GetHealth(), 1.f);
			guns.push_back(SGun{e->GetPos(), gr + 100.f, gh, gd->GetSurfThreat() / std::sqrt(gh)});
		}
	};
	// Guns the squad beats are no reason to stand off (his 10-13: a Tzar hesitating at an LLT's
	// reach; "if two janus went in and just launched at it - it would die immediately"). Every
	// gun reaching the point counts together, Lanchester-style, against the whole squad.
	auto safeAt = [&](const AIFloat3& p, float squadHDNow) {
		float gh = 0.f, gdm = 0.f;
		for (const auto& g : guns) {
			if (p.SqDistance2D(g.pos) < SQUARE(g.reach)) {
				gh += g.h;
				gdm += g.d;
			}
		}
		return gh * gdm < squadHDNow;
	};
	if (!GetTarget()->IsInRadarOrLOS()) {
		for (const auto& kv : rangeUnits) {
			CCircuitDef* d0 = (*kv.second.begin())->GetCircuitDef();
			if (d0->IsAttrSiege() || (d0->GetMaxRange() > d0->GetLosRadius())) {
				circuit->GetMilitaryManager()->NoteSpotWanted(tPos, frame);
				break;
			}
		}
	}
	static std::map<int, std::array<int, 4>> ringN;  // per team: ok, slid, back, none
	static std::map<int, int> ringLogAt;
	std::array<int, 4>& rn = ringN[circuit->GetTeamId()];

	// D-GUN CARRIERS ARE KEPT OUT OF (apexearth 2026-10-10: Titans walked up to
	// Behemoths and died; held at range they kill it). A unit that outranges and
	// outruns one near the target stands outside its reach (DGunKeepOut).
	struct SFear { float x, z; CCircuitDef* tdef; };
	std::vector<SFear> fears;
	for (const SDGunThreat& d : circuit->GetDGunThreats()) {
		CCircuitDef* tdef = circuit->GetCircuitDefSafe(d.defId);
		if (tdef == nullptr) {
			continue;
		}
		const float relR = highestRange + tdef->GetDGunReach() + tdef->GetSpeed() * DGUN_REACT_S + DEFAULT_SLACK;
		if (SQUARE(d.x - tPos.x) + SQUARE(d.z - tPos.z) < SQUARE(relR)) {
			fears.push_back({d.x, d.z, tdef});
		}
	}
	dgunNear = !fears.empty();
	std::vector<std::pair<float, float>> keepHold(fears.size());
	static std::map<int, std::array<int, 3>> fearN;  // per team: hold, backoff, fodder
	static std::map<int, int> fearLogAt;
	std::array<int, 3>& fn = fearN[circuit->GetTeamId()];
	int& fearLog = fearLogAt[circuit->GetTeamId()];
	std::string fearEx;

	const bool tv = circuit->GetFightTunable("apex_target_value", 0.f, IsStockTask()) > 0.f;
	const bool newEng = GetTarget()->GetId() != engTgt;
	STgtStat& tst = TgtStat(circuit);
	if (newEng) {
		engTgt = GetTarget()->GetId();
		++tst.eng;
	}
	if (isRepeatAttack || newEng || (tv && (frame >= allocFrame + FRAMES_PER_SEC) && FireStale())) {
		AllocateFire(frame, tPos, tv && !isGround);
	}
	const bool focus = FocusTick(frame, false) && focusOn && !isGround;

	int row = 0;
	for (const auto& kv : rangeUnits) {
		CCircuitDef* rowDef = (*kv.second.begin())->GetCircuitDef();
		const float range = kv.first * RANGE_MOD;
		// NOTE: 1st unit in 1st row will scout, ignoring GetTarget()->IsInRadarOrLOS()
		//       as unit may wobble back and forth without firing if turret turn is slow.
		float range0 = range;
		if ((row++ == 0) && (isStatic || !GetTarget()->IsInRadarOrLOS())) {
			range0 = std::min(kv.first, rowDef->GetLosRadius()) * RANGE_MOD;
		}
		const float maxDelta = (M_PI * 0.9f) / kv.second.size();
		// NOTE: float delta = asinf(cdef->GetRadius() / range);
		//       but sin of a small angle is similar to that angle, omit asinf() call
		float delta = (3.0f * (rowDef->GetRadius() + aoe)) / (range + DIV0_SLACK);
		if (delta > maxDelta) {
			delta = maxDelta;
		}

		float beta = -delta * (kv.second.size() / 2);
		const float end1 = alpha + beta;
		const float end2 = alpha - beta;
		AIFloat3 newPos1(tPos.x + range * cosf(end1), tPos.y, tPos.z + range * sinf(end1));
		AIFloat3 newPos2(tPos.x + range * cosf(end2), tPos.y, tPos.z + range * sinf(end2));
		const AIFloat3 testPos = (*kv.second.begin())->GetPos(frame);
		if (testPos.SqDistance2D(newPos1) > testPos.SqDistance2D(newPos2)) {
			delta = -delta;
			beta = -beta;
		}

		int iterNum = 0;
		for (CCircuitUnit* unit : kv.second) {
			if (unit->Blocker() != nullptr) {
				continue;  // Do not interrupt current action
			}
			if (unit->GetTravelAct() != nullptr) {
				unit->GetTravelAct()->StateWait();
			}

			bool feared = false;
			bool inside = false;
			bool fodder = false;
			int exI = -1;
			const AIFloat3 uPos = unit->GetPos(frame);
			for (size_t i = 0; i < fears.size(); ++i) {
				float h = 0.f;
				const float keep = DGunKeepOut(circuit, unit->GetCircuitDef(), fears[i].tdef, h);
				keepHold[i] = std::make_pair(keep, h);
				fodder |= (keep < 0.f);
				if (keep > 0.f) {
					feared = true;
					if (SQUARE(uPos.x - fears[i].x) + SQUARE(uPos.z - fears[i].z) < SQUARE(keep)) {
						inside = true;
						exI = (int)i;
					}
				}
			}

			CEnemyInfo* uTgt = GetTarget();
			const auto fa = fireAt.find(unit->GetId());
			if (fa != fireAt.end()) {
				CEnemyInfo* a = circuit->GetEnemyInfo(fa->second);
				uTgt = (a != nullptr) ? a : uTgt;
			}
			// focus: only the set-target changes, and only onto an enemy already in this member's range; the
			// ring move stays the squad's (melee and dark targets would get a walking attack order instead)
			bool own = false;
			bool reTgt = false;
			if (focus && !unit->GetCircuitDef()->IsAttrMelee()) {
				const auto fo = focusAt.find(unit->GetId());
				CEnemyInfo* a = (fo != focusAt.end()) ? circuit->GetEnemyInfo(fo->second) : nullptr;
				if ((a != nullptr) && a->IsInRadarOrLOS()
					&& (uPos.SqDistance2D(a->GetPos()) <= SQUARE(circuit->RangeVs(unit->GetCircuitDef(),
							(a->GetCircuitDef() != nullptr) && a->GetCircuitDef()->IsAbleToFly()))))
				{
					own = (a != GetTarget());
					uTgt = a;
					reTgt = unit->GetTgtHeldId() != a->GetId();
				}
			}
			if (isRepeatAttack
				|| inside
				|| reTgt
				|| (unit->GetTarget() != uTgt)
				|| (unit->GetTargetTile() != targetTile))
			{
				++tst.ord;
				tst.ordSplit += (uTgt != GetTarget()) ? 1 : 0;
				const float angle = alpha + beta;
				const float r = (iterNum == 0) ? range0 : range;
				AIFloat3 newPos(tPos.x + r * cosf(angle), tPos.y, tPos.z + r * sinf(angle));
				CCircuitDef* udef = unit->GetCircuitDef();
				if (focus && (own || reTgt)) {
					SFocusStat& fst = FocusStat(circuit);
					++fst.setN;
					fst.epsOrd += focusOrdered ? 0 : 1;
					focusOrdered = true;
				}
				if ((udef->IsAttrSiege() || (udef->GetMaxRange() > udef->GetLosRadius())) && !udef->IsAttrMelee()) {
					if (squadHD < 0.f) {
						float sh = 0.f, sd = 0.f;
						for (CCircuitUnit* m : units) {
							const float mh = std::max(m->GetCircuitDef()->GetHealth(), 1.f);
							sh += mh;
							sd += m->GetCircuitDef()->GetSurfThreat() / std::sqrt(mh);
						}
						squadHD = sh * sd;   // Lanchester: the squad together, not one unit
					}
					const float unitHD = squadHD;
					if (!gunsBuilt) {
						buildGuns();
					}
					if (safeAt(newPos, unitHD)) {
						++rn[0];
					} else {
						bool found = false;
						for (int k = 1; (k <= 9) && !found; ++k) {
							for (int sgn = -1; (sgn <= 1) && !found; sgn += 2) {
								const float a2 = angle + sgn * k * 0.17f;
								const AIFloat3 p(tPos.x + r * cosf(a2), tPos.y, tPos.z + r * sinf(a2));
								if (safeAt(p, unitHD)) {
									newPos = p;
									found = true;
								}
							}
						}
						if (found) {
							++rn[1];
						} else {
							float rr = r;
							for (int k = 0; (k < 12) && !found; ++k) {
								rr += 100.f;
								const AIFloat3 p(tPos.x + rr * cosf(angle), tPos.y, tPos.z + rr * sinf(angle));
								newPos = p;
								found = safeAt(p, unitHD);
							}
							++rn[found ? 2 : 3];
						}
					}
				}
				bool pushed = false;
				for (size_t i = 0; feared && (i < fears.size()); ++i) {
					const float keep = keepHold[i].first;
					const float h = keepHold[i].second;
					if (keep <= 0.f) {
						continue;
					}
					float ax = newPos.x - fears[i].x;
					float az = newPos.z - fears[i].z;
					float d = std::sqrt(ax * ax + az * az);
					if (d >= h) {
						continue;
					}
					if (d < 1.f) {
						ax = uPos.x - fears[i].x;
						az = uPos.z - fears[i].z;
						d = std::sqrt(ax * ax + az * az);
						if (d < 1.f) {
							ax = cosf(alpha);
							az = sinf(alpha);
							d = 1.f;
						}
					}
					newPos.x = fears[i].x + ax * h / d;
					newPos.z = fears[i].z + az * h / d;
					pushed = true;
					exI = (exI < 0) ? (int)i : exI;
				}
				if ((exI >= 0) && fearEx.empty() && (frame >= fearLog)) {
					fearEx = utils::string_format("unit=%s threat=%s ourR=%.0f theirR=%.0f keep=%.0f hold=%.0f act=%s",
							udef->GetDef()->GetName(), fears[exI].tdef->GetDef()->GetName(),
							udef->GetAutoRange(CCircuitDef::RangeType::LAND), fears[exI].tdef->GetDGunReach(),
							keepHold[exI].first, keepHold[exI].second, inside ? "backoff" : "hold");
				}
				fn[0] += (pushed && !inside) ? 1 : 0;
				fn[1] += inside ? 1 : 0;
				fn[2] += fodder ? 1 : 0;
				// apex: CLIP THE STAND POINT ALONG ITS BEARING FROM THE TARGET, not per axis. A randomizer unit with a
				// range of thousands put its ring point far off the map, and the per-axis clamp slid it into a map
				// corner, so whole squads walked to the top-left (his 11-12 hosted game). Along the bearing it stands at
				// the map's edge, still in its reach of the target.
				{
					AIFloat3 dir = newPos - tPos;
					float len = std::sqrt(dir.x * dir.x + dir.z * dir.z);
					if (len > 1.f) {
						dir.x /= len;
						dir.y = 0.f;
						dir.z /= len;
						const float y = newPos.y;
						newPos = CTerrainManager::CorrectPosition(tPos, dir, len);
						newPos.y = y;
					}
					CTerrainManager::CorrectPosition(newPos);
				}
				const bool uStatic = own ? ((uTgt->GetCircuitDef() != nullptr) && !uTgt->GetCircuitDef()->IsMobile()) : isStatic;
				unit->Attack(newPos, uTgt, targetTile, isGround, uStatic, frame + FRAMES_PER_SEC * 60, feared);
			}

			beta += delta;
			++iterNum;
		}
	}
	int& logAt = ringLogAt[circuit->GetTeamId()];
	if ((frame >= logAt) && (rn[1] + rn[2] + rn[3] > 0)) {
		logAt = frame + FRAMES_PER_SEC * 60;
		circuit->LOG("apex: siege-ring t=%i ok=%i slid=%i back=%i none=%i guns=%i",
				circuit->GetTeamId(), rn[0], rn[1], rn[2], rn[3], (int)guns.size());
	}
	if (!fearEx.empty()) {
		fearLog = frame + FRAMES_PER_SEC * 20;
		circuit->LOG("apex: dgun-fear t=%i %s n_hold=%i n_back=%i n_fodder=%i",
				circuit->GetTeamId(), fearEx.c_str(), fn[0], fn[1], fn[2]);
	}
}

#ifdef DEBUG_VIS
void ISquadTask::Log()
{
	IFighterTask::Log();

	CCircuitAI* circuit = manager->GetCircuit();
	circuit->LOG("pPath: %i | size: %i | TravelAct: %i", pPath.get(), pPath ? pPath->posPath.size() : 0,
			((leader != nullptr) && (leader->GetTravelAct() != nullptr)) ? int(leader->GetTravelAct()->GetState()) : -1);
	if (leader != nullptr) {
		circuit->GetDrawer()->AddPoint(leader->GetPos(circuit->GetLastFrame()), leader->GetCircuitDef()->GetDef()->GetName());
	}
}
#endif

// Kept across the fight revert for AntiAirTask/AntiHeavyTask, which size their
// odds with it. The apex version also zeroed a retreating unit's power
// (apexearth: "A retreating unit should have 0 power"), but that read the
// coward set, which went back to stock with the rest of the squad behaviour.
// Health-weighted power is the half the surviving callers use.
float ISquadTask::GetHealthScale() const
{
	float total = .0f;
	float alive = .0f;
	for (CCircuitUnit* unit : units) {
		const float power = unit->GetCircuitDef()->GetPower();
		total += power;
		float hp = unit->GetHealthPercent();
		hp = std::max(.0f, std::min(1.f, hp));  // capture progress drives it negative
		alive += power * hp;
	}
	return (total > .0f) ? (alive / total) : 1.f;
}

// Kept across the fight revert: SupportAction reads it to decide how far an
// escort trails its squad, and escorts are staying (apexearth kept the 2 radar
// / 2 jammer cap as a build rule).
float ISquadTask::GetSpreadRadius() const
{
	if (units.empty()) {
		return .0f;
	}
	const float count = float(units.size());
	AIFloat3 centroid = ZeroVector;
	for (CCircuitUnit* unit : units) {
		centroid += unit->GetLastPos();
	}
	centroid /= count;

	float sum = .0f;
	for (CCircuitUnit* unit : units) {
		sum += centroid.distance2D(unit->GetLastPos());
	}
	return sum / count;
}

} // namespace circuit

#include "task/fighter/StockFight.inl"  // apex_stock_army
