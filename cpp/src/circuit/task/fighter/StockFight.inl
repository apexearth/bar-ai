#include <numeric>
#include <random>
/*
 * StockFight.inl (included by SquadTask.cpp: a new .cpp needs a cmake re-glob)
 *
 * apex_stock_army: the stock BARb fight code these classes ran at the 2026-09-07 revert to the fork base
 * (7a1a9895, BARb 0ef36267), run in place of ours while the switch is on. Kept verbatim but for the
 * travel-action null guards and the join-gated Merge. CBombTask and CAntiAirTask were never reverted: its stock is the fork
 * base itself (engine-patches/0001-barb-apex-cpp.patch reversed).
 */

#include "task/fighter/AntiAirTask.h"
#include "task/fighter/AttackTask.h"
#include "task/fighter/BombTask.h"
#include "task/fighter/DefendTask.h"
#include "task/fighter/RaidTask.h"
#include "task/fighter/SquadTask.h"
#include "map/InfluenceMap.h"
#include "map/ThreatMap.h"
#include "module/MilitaryManager.h"
#include "setup/SetupManager.h"
#include "terrain/TerrainManager.h"
#include "terrain/path/PathFinder.h"
#include "terrain/path/QueryPathSingle.h"
#include "terrain/path/QueryPathMulti.h"
#include "unit/action/TravelAction.h"
#include "unit/enemy/EnemyUnit.h"
#include "unit/CircuitUnit.h"
#include "CircuitAI.h"
#include "util/Utils.h"

#include "unit/CircuitWDef.h"
#include "spring/SpringCallback.h"
#include "spring/SpringMap.h"

#include "AISCommands.h"

#include <cmath>
#include <unordered_map>

namespace circuit {

using namespace springai;
using namespace terrain;

namespace {

// how near a fight a unit of theirs stands to join it
constexpr float JOIN_R = 2200.f;

// how far from a fight ours may stand and still be there when this squad is: no farther than the squad itself, with
// slack so that closing in does not drop the ones it counted on
float ArriveRadius(const AIFloat3& from, const AIFloat3& to)
{
	return std::max(JOIN_R, std::ceil(from.distance2D(to) / 500.f) * 500.f + 1000.f);
}

// their repair that reaches a point: build speed (health per second = speed * target health / target build time)
// and the health standing in the units that give it
struct SRepairGrid {
	struct SRep { AIFloat3 pos; float reach; float speed; float hp; int id; };
	std::unordered_map<int, std::vector<SRep>> cells;
	float cell = 128.f;

	static int Key(int cx, int cz) { return (cx + 1) * 8192 + (cz + 1); }

	void Fill(CCircuitAI* circuit)
	{
		std::vector<SRep> all;
		for (const auto& kv : circuit->GetEnemyInfos()) {
			CEnemyInfo* e = kv.second;
			const CCircuitDef* d = e->GetCircuitDef();
			if ((d == nullptr) || !d->IsAbleToRepair() || !d->IsAbleToAssist() || (d->GetBuildSpeed() <= 0.f)
				|| e->IsHidden() || e->IsBeingBuilt())
			{
				continue;
			}
			const float hp = (e->GetHealth() > 0.f) ? e->GetHealth() : d->GetHealth();
			all.push_back({e->GetPos(), d->GetBuildDistance(), d->GetBuildSpeed(), std::max(hp, 1.f), (int)e->GetId()});
			cell = std::max(cell, d->GetBuildDistance());
		}
		for (const SRep& r : all) {
			cells[Key(int(r.pos.x / cell), int(r.pos.z / cell))].push_back(r);
		}
	}

	void At(const AIFloat3& p, int selfId, float& speed, float& hp) const
	{
		speed = 0.f;
		hp = 0.f;
		if (cells.empty()) {
			return;
		}
		const int cx = int(p.x / cell);
		const int cz = int(p.z / cell);
		for (int x = cx - 1; x <= cx + 1; ++x) {
			for (int z = cz - 1; z <= cz + 1; ++z) {
				const auto it = cells.find(Key(x, z));
				if (it == cells.end()) {
					continue;
				}
				for (const SRep& r : it->second) {
					if ((r.id != selfId) && (p.SqDistance2D(r.pos) <= SQUARE(r.reach))) {
						speed += r.speed;
						hp += r.hp;
					}
				}
			}
		}
	}
};

// our buildings: what an enemy with one in reach burns down, metal a second
struct SBurnGrid {
	struct SHouse { AIFloat3 pos; float metalPerHp; int armor; };
	std::unordered_map<int, std::vector<SHouse>> cells;
	static constexpr float CELL = 512.f;

	void Fill(CCircuitAI* circuit, const int frame)
	{
		for (const auto& kv : circuit->GetTeamUnits()) {
			CCircuitUnit* u = kv.second;
			if ((u == nullptr) || u->IsDead() || u->GetCircuitDef()->IsMobile()) {
				continue;
			}
			const CCircuitDef* d = u->GetCircuitDef();
			const AIFloat3& p = u->GetPos(frame);
			cells[SRepairGrid::Key(int(p.x / CELL), int(p.z / CELL))].push_back(
					{p, d->GetCostM() / std::max(d->GetHealth(), 1.f), d->GetArmorType()});
		}
	}

	float At(const AIFloat3& p, const CCircuitDef* ed) const
	{
		const float reach = ed->GetMaxRange() + 200.f;  // a building's own size, and its next step
		const int n = int(reach / CELL) + 1;
		const int cx = int(p.x / CELL), cz = int(p.z / CELL);
		float best = 0.f;
		for (int x = cx - n; x <= cx + n; ++x) {
			for (int z = cz - n; z <= cz + n; ++z) {
				const auto it = cells.find(SRepairGrid::Key(x, z));
				if (it == cells.end()) {
					continue;
				}
				for (const SHouse& h : it->second) {
					if (p.SqDistance2D(h.pos) <= SQUARE(reach)) {
						best = std::max(best, ed->GetDpsVs(h.armor) * h.metalPerHp);
					}
				}
			}
		}
		return best;
	}
};

}  // namespace

bool IsLaneStanding(int aiId);  // SquadNet.inc: this seat's lane holds, so its pools do not leave in small parties

void ISquadTask::StockAttack(const int frame, const bool isGround)
{
	const AIFloat3& tPos = GetTarget()->GetPos();
	const bool isRepeatAttack = (frame >= attackFrame + FRAMES_PER_SEC * 3);
	attackFrame = isRepeatAttack ? frame : attackFrame;

	auto it = rangeUnits.begin()->second.begin();
	std::advance(it, rangeUnits.begin()->second.size() / 2);  // TODO: Optimize
	AIFloat3 dir = (*it)->GetPos(frame) - tPos;

	if (leader->GetCircuitDef()->IsPlane() || (std::fabs(dir.y) > leader->GetCircuitDef()->GetMaxRange() * 0.5f)) {
		if (isRepeatAttack) {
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

			if (isRepeatAttack
				|| (unit->GetTarget() != GetTarget())
				|| (unit->GetTargetTile() != targetTile))
			{
				const float angle = alpha + beta;
				const float r = (iterNum == 0) ? range0 : range;
				AIFloat3 newPos(tPos.x + r * cosf(angle), tPos.y, tPos.z + r * sinf(angle));
				CTerrainManager::CorrectPosition(newPos);
				unit->Attack(newPos, GetTarget(), targetTile, isGround, isStatic, frame + FRAMES_PER_SEC * 60);
			}

			beta += delta;
			++iterNum;
		}
	}
}



bool ISquadTask::LaneLeash()
{
	CCircuitAI* circuit = manager->GetCircuit();
	if (leader == nullptr) {
		return false;
	}
	const int frame = circuit->GetLastFrame();
	const AIFloat3& pos = leader->GetPos(frame);
	// A SQUAD THAT REACHED THE END OF ITS LANE could only take what also stood past that line, so it waited there
	// beside enemies a step back in the next lane (8v8 12-29: 44k of one seat at the far end, then home)
	if (isLaneFreed) {
		if (isLaneIdleFreed && !circuit->IsOwnLane(pos, 300.f)) {
			isLaneIdleFreed = false;
		}
		if (!isLaneIdleFreed && !circuit->IsLaneFree(pos) && circuit->IsOwnLane(pos, -100.f)) {
			isLaneFreed = false;
		}
	} else if (IsLaneBound() && circuit->IsLaneFree(pos)) {
		isLaneFreed = true;
		float metal = 0.f;
		for (CCircuitUnit* u : units) {
			metal += u->GetCircuitDef()->GetCostM();
		}
		circuit->LOG("apex: lane-freed t=%i f=%i n=%i metal=%.0f at=%.0f,%.0f", circuit->GetTeamId(), frame, (int)units.size(), metal, pos.x, pos.z);
	}
	if (!IsLaneBound()) {
		return false;
	}
	// our side of the middle is lent ground (apex_lane_home_lend): a squad formed beside a plant that stands a step
	// outside its seat's lane was turned home every 3 s and never left, 32 units growing to 175 over 15 minutes at
	// one spot with a target in its lane the whole time (hosted 8-seat game, 12-30)
	if ((circuit->GetTunable("apex_lane_home_lend", 1.f) > 0.f)
		&& circuit->IsOurGround(pos))
	{
		leashAt = -1;
		return false;
	}
	// out by more than a step before it turns, well in before it is free again
	if (circuit->IsOwnLane(pos, (leashAt >= 0) ? -100.f : 50.f) || circuit->IsLaneFree(pos)) {
		leashAt = -1;
		return false;
	}
	if ((leashAt >= 0) && (frame < leashAt)) {
		return true;
	}
	if (leashAt < 0) {
		++circuit->laneRefused[2];
	}
	leashAt = frame + FRAMES_PER_SEC * 3;
	SetTarget(nullptr);
	scriptUntil = -1;
	state = State::ROAM;
	const AIFloat3 to = circuit->LaneStand(pos);
	for (CCircuitUnit* unit : units) {
		if (unit->GetTravelAct() != nullptr) {
			unit->GetTravelAct()->StateWait();
		}
		TRY_UNIT(circuit, unit,
			unit->CmdFightTo(to, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60);
		)
	}
	return true;
}

void CAttackTask::StockUpdate()
{
	++updCount;
	if ((leader != nullptr) && (manager->GetCircuit()->GetLastFrame() >= atkStateLogAt)) {
		CCircuitAI* ai = manager->GetCircuit();
		atkStateLogAt = ai->GetLastFrame() + FRAMES_PER_SEC * 20;
		float metal = 0.f;
		for (CCircuitUnit* u : units) {
			metal += u->GetCircuitDef()->GetCostM();
		}
		const AIFloat3& lp = leader->GetPos(ai->GetLastFrame());
		float with = 0.f;
		for (IFighterTask* t : static_cast<CMilitaryManager*>(manager)->GetTasks(FightType::ATTACK)) {
			ISquadTask* sq = static_cast<ISquadTask*>(t);
			if ((sq->GetLeader() != nullptr) && (sq->GetLeader()->GetPos(ai->GetLastFrame()).SqDistance2D(lp) < SQUARE(1000.f))) {
				with += t->GetAttackPower();
			}
		}
		ai->LOG("apex: atk-state t=%i f=%i n=%i metal=%.0f pow=%.0f at=%.0f,%.0f state=%i target=%i to=%.0f,%.0f bound=%i freed=%i"
				" press=%s groups=%i plane=%i ppow=%i preach=%i need=%.0f with=%.0f exit=%s",
				ai->GetTeamId(), ai->GetLastFrame(), (int)units.size(), metal, attackPower * powerMod, lp.x, lp.z, (int)state,
				(GetTarget() != nullptr) ? 1 : 0, position.x, position.z, IsLaneBound() ? 1 : 0, isLaneFreed ? 1 : 0,
				(GetTarget() != nullptr) ? "-" : pressWhy, pressReal, pressLane, pressPow, pressReach, pressNeed, with * powerMod, atkExit);
	}

	if ((manager->GetCircuit()->squadHold > 0.f) && (updCount % 32 == 9) && (State::ENGAGE != state) && (leader != nullptr)
		&& !leader->GetCircuitDef()->IsAbleToFly())
	{
		// trial (squad_hold): what is left of a wave goes back to the pool
		CCircuitAI* ai = manager->GetCircuit();
		CMilitaryManager* militaryMgr = static_cast<CMilitaryManager*>(manager);
		float all = 0.f;
		for (IFighterTask* t : militaryMgr->GetTasks(FightType::ATTACK)) {
			all += t->GetAttackPower();
		}
		for (IFighterTask* t : militaryMgr->GetTasks(FightType::DEFEND)) {
			if (static_cast<CDefendTask*>(t)->GetPromote() == FightType::ATTACK) {
				all += t->GetAttackPower();
			}
		}
		if (attackPower < all * ai->squadHold * 0.5f) {
			++ai->holdBacks;
			IFighterTask* pool = militaryMgr->Enqueue(TaskF::Defend(FightType::ATTACK, std::max(all * ai->squadHold, 1.f)));
			decltype(units) tmpUnits = units;
			for (CCircuitUnit* unit : tmpUnits) {
				manager->AssignTask(unit, pool);
			}
			return;
		}
	}

	/*
	 * Merge tasks if possible
	 */
	ISquadTask* task = GetMergeTask();
	if ((task != nullptr) && task->Merge(this)) {
		units.clear();
		// TODO: Deal with cowards?
		manager->AbortTask(this);
		return;
	}

	if (LaneLeash()) {
		atkExit = "leash";
		return;
	}

	/*
	 * Regroup if required
	 */
	bool wasRegroup = (State::REGROUP == state);
	bool mustRegroup = IsMustRegroup();
	if (State::REGROUP == state) {
		atkExit = "regroup";
		if (mustRegroup) {
			CCircuitAI* circuit = manager->GetCircuit();
			int frame = circuit->GetLastFrame() + FRAMES_PER_SEC * 60;
			for (CCircuitUnit* unit : units) {
				if (unit->GetTravelAct() != nullptr) {
					unit->GetTravelAct()->StateWait();
				}
				unit->Gather(groupPos, frame);
			}
		}
		return;
	}

	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	bool isExecute = (updCount % 4 == 2);
	if (!isExecute) {
		for (CCircuitUnit* unit : units) {
			isExecute |= unit->IsForceUpdate(frame);
		}
		if (!isExecute) {
			if (wasRegroup && !pPath->posPath.empty()) {
				ActivePath(lowestSpeed);
			}
			return;
		}
	} else {
		ISquadTask::Update();
		if (leader == nullptr) {  // task aborted
			return;
		}
	}

	const AIFloat3& startPos = leader->GetPos(frame);
//	if (circuit->GetInflMap()->GetInfluenceAt(startPos) < -INFL_EPS) {
//		SetTarget(nullptr);  // FIXME: back-forths group
//	} else {
		StockFindTarget();
//	}

	state = State::ROAM;
	if (GetTarget() != nullptr) {
		const float slack = (circuit->GetInflMap()->GetAllyDefendInflAt(position) > INFL_EPS) ? 300.f : 100.f;
		if (position.SqDistance2D(startPos) < SQUARE(highestRange + slack)) {
			int xs, ys, xe, ye;
			circuit->GetPathfinder()->Pos2PathXY(startPos, &xs, &ys);
			circuit->GetPathfinder()->Pos2PathXY(position, &xe, &ye);
			if (GetHitTest()(int2(xs, ys), int2(xe, ye))) {
				state = State::ENGAGE;
				Attack(frame);
				atkExit = "engage";
				return;
			}
		}
	}

	if (!IsQueryReady(leader)) {
		atkExit = "query";
		return;
	}

	atkExit = (GetTarget() == nullptr) ? "notarget" : "path";
	if (GetTarget() == nullptr) {
		AIFloat3 pressPos;
		const char* why = "";
		const bool isNet = (netGo.x >= 0.f) && (leader->GetCircuitDef()->IsAbleToFly() || (circuit->SquadLaneFactor(netGo) > 0.f));
		if (isNet) {
			pressPos = netGo;
			why = "net";
		}
		if (isNet || ((circuit->GetTunable("apex_army_press", 1.f) > 0.f) && StockPressPos(pressPos, why) && (leader->GetCircuitDef()->IsAbleToFly() || (circuit->SquadLaneFactor(pressPos) > 0.f)))) {
			if (frame >= nextPressLog) {
				nextPressLog = frame + FRAMES_PER_SEC * 30;
				circuit->LOG("apex: atk-press t=%i lead=%s n=%i pow=%.0f to=%.0f,%.0f d=%.0f why=%s",
						circuit->GetTeamId(), leader->GetCircuitDef()->GetDef()->GetName(), (int)units.size(),
						attackPower * powerMod, pressPos.x, pressPos.z, startPos.distance2D(pressPos), why);
			}
			CPathFinder* pf = circuit->GetPathfinder();
			std::shared_ptr<IPathQuery> query = pf->CreatePathSingleQuery(
					leader, circuit->GetThreatMap(), startPos, pressPos, std::max(highestRange * 0.5f, float(pf->GetSquareSize())));
			pathQueries[leader] = query;
			pf->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* q) {
				this->StockApplyPressPos(static_cast<const CQueryPathSingle*>(q));
			});
			return;
		}
		if (pressPow == 0) {
			LaneStandFree("empty");
		}
		StockFallbackFrontPos();
		return;
	}

	const AIFloat3& endPos = position;
	CPathFinder* pathfinder = circuit->GetPathfinder();
	const float eps = pathfinder->GetSquareSize();
	const float pathRange = std::max(highestRange - eps, eps);

	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathSingleQuery(
			leader, circuit->GetThreatMap(),
			startPos, endPos, pathRange, GetHitTest(),
			attackPower / circuit->GetMilitaryManager()->GetRangeUnitCountCompensatorScale());
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->StockApplyTargetPath(static_cast<const CQueryPathSingle*>(query));
	});
}

void CAttackTask::StockFindTarget()
{
	CCircuitAI* circuit = manager->GetCircuit();
	CMap* map = circuit->GetMap();
	CInfluenceMap* inflMap = circuit->GetInflMap();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	const AIFloat3& basePos = circuit->GetSetupManager()->GetBasePos();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	SArea* area = leader->GetArea();
	CCircuitDef* cdef = leader->GetCircuitDef();
	const bool isAntiStatic = cdef->IsAttrAntiStat();
	const float maxSpeed = SQUARE(highestSpeed * 1.01f / FRAMES_PER_SEC);
	const float maxPower = attackPower * powerMod;
	const float weaponRange = cdef->GetMaxRange() * 0.9f;
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();

	CEnemyInfo* bestTarget = nullptr;
	const float sqOBDist = pos.SqDistance2D(basePos);  // Own to Base distance
	float minSqDist = std::numeric_limits<float>::max();
	bool hasGoodTarget = false;

	// trial: every enemy this squad could take on, for the network's places
	netGo.x = -1.f;
	float places[3 * 128];
	int seenAt = 0;
	float pGo = 0.f;
	const int nPlaces = circuit->SquadNetWhere(leader->GetId(), places, 128, &seenAt, &pGo);
	std::vector<CEnemyInfo*> takeable;
	const bool isLean = circuit->isSquadLean && (nPlaces > 0);
	std::vector<std::pair<CEnemyInfo*, float>> scored;  // lean: BARb's own measure for each, before the network's say

	SetTarget(nullptr);  // make adequate enemy->GetTasks().size()
	const std::vector<CEnemyManager::SEnemyGroup>& groups = circuit->GetEnemyManager()->GetEnemyGroups();
	// a target costs the walk to it and the fire it takes to die, net of the repair that reaches it; leaving the
	// last pick costs the fire its repair gives back meanwhile. Read on distance alone the pick moved to whatever
	// stood nearest the leader and the building already hurt was left to be repaired
	const bool killTimeOn = circuit->GetTunable("apex_kill_time", 1.f) > 0.f;
	const SFire fire = killTimeOn ? SquadFire() : SFire();
	SRepairGrid repair;
	float sunk = 0.f, sunkRep = 0.f, sunkDps = 0.f;
	CEnemyInfo* const last = (killTimeOn && (killId >= 0)) ? circuit->GetEnemyInfo(killId) : nullptr;
	if (killTimeOn) {
		repair.Fill(circuit);
		if (last != nullptr) {
			const CCircuitDef* ld = last->GetCircuitDef();
			sunk = std::max(killHp0 - EnemyHp(last), 0.f);
			sunkDps = (ld != nullptr) ? FireAt(fire, ld) : fire.dpsSurf;
			float sp = 0.f, hp = 0.f;
			repair.At(last->GetPos(), killId, sp, hp);
			sunkRep = (ld != nullptr) ? sp * ld->GetHealth() / std::max(ld->GetBuildTime(), 1.f) : 0.f;
		}
	}
	float bestKillS = 0.f, bestRep = 0.f;
	// WHAT IS LEFT ALONE GOES ON BURNING: a squad out front weighed only its own walk and fire, and one of 26 that had
	// picked the raiders in our base dropped them when it became an attack group and stood at the front for two
	// minutes while 20 of them took the base (Comet 4v4 12-30). The metal a group burns while this squad gets there,
	// per metal of the squad the walk ties up, brings it nearer: one stray does not turn a front, eight do
	SBurnGrid burnAt;
	float squadM = 0.f;
	burnAt.Fill(circuit, circuit->GetLastFrame());
	for (CCircuitUnit* u : units) {
		squadM += u->GetCircuitDef()->GetCostM();
	}
	float bestBurn = 0.f, mostBurn = 0.f;
	std::unordered_map<int, float> burnOf;
	int pickWeak = 0, pickLane = 0;
	float pickWeakMax = 0.f;
	const bool isWhole = circuit->GetTunable("apex_fight_whole", 0.f) > 0.f;
	for (unsigned i = 0; i < groups.size(); ++i) {
		const CEnemyManager::SEnemyGroup& group = groups[i];
		const bool isOverpowered = maxPower * 0.125f > group.influence;
		float burn = 0.f;
		burnOf.clear();
		for (const ICoreUnit::Id eId : group.units) {
			CEnemyInfo* e = circuit->GetEnemyInfo(eId);
			if ((e == nullptr) || e->IsHidden() || (e->GetCircuitDef() == nullptr) || !e->GetCircuitDef()->IsMobile()) {
				continue;
			}
			const float m = burnAt.At(e->GetPos(), e->GetCircuitDef());
			if (m > 0.f) {
				burnOf[eId] = m;
				burn += m;
			}
		}
		mostBurn = std::max(mostBurn, burn);
		const bool isPassed = hasGoodTarget && isOverpowered && (burn <= 0.f);
		if (isPassed && (nPlaces <= 0)) {
			continue;
		}
		const float distBE = group.pos.distance2D(basePos);  // Base to Enemy distance
		// BARb divides a distance by a squared one, so an enemy group weighs next to nothing and none is ever refused.
		// Counted whole: their group against all of ours that stands nearer to it than this squad.
		const float scale = isWhole ? std::min(SQUARE(distBE) / std::max(sqOBDist, 1.f), 1.f) : std::min(distBE / sqOBDist, 1.f);
		float sidePower = maxPower;
		if (isWhole && (maxPower <= group.influence * scale)) {
			sidePower = std::max(maxPower, static_cast<CMilitaryManager*>(manager)->GetSidePowerAt(group.pos, ArriveRadius(pos, group.pos)));
		}
		// seat-local: stock BARb verbatim, the switch's whole point -- except a counter of theirs offered on the team
		// board (his 12-10), which is fought when the fight pays (UnlockPays) and ranks nearer by what it unlocks
		if (((sidePower <= group.influence * scale) && (inflMap->GetInfluenceAt(group.pos) < INFL_SAFE)
				&& !UnlockPays(group.units, group.cost, maxPower, group.influence * scale))
			|| !terrainMgr->CanMobileReachAt(area, group.pos, highestRange))
		{
			if (sidePower <= group.influence * scale) {
				++pickWeak;
				pickWeakMax = std::max(pickWeakMax, group.influence * scale);
			}
			continue;
		}

		for (const ICoreUnit::Id eId : group.units) {
			CEnemyInfo* enemy = circuit->GetEnemyInfo(eId);
			if ((enemy == nullptr) || enemy->IsHidden()/* || (enemy->GetTasks().size() > 2)*/) {
				continue;
			}
			const AIFloat3& ePos = enemy->GetPos();
			const AIFloat3& eVel = enemy->GetVel();
			// a faster one is not caught, but one with our buildings in reach stops for them
			if ((eVel.SqLength2D() >= maxSpeed) && (burnOf.count(eId) == 0)) {
				continue;
			}

			const float elevation = map->GetElevationAt(ePos.x, ePos.z);
			const bool IsInWater = cdef->IsPredictInWater(elevation);
			CCircuitDef* edef = enemy->GetCircuitDef();
			if (edef != nullptr) {
				if (((edef->GetCategory() & canTargetCat) == 0)
					|| ((edef->GetCategory() & noChaseCat) != 0)
					|| (isAntiStatic && edef->IsMobile())
					|| circuit->GetCircuitDef(edef->GetId())->IsIgnore()  // NOTE: groups are created by leader, ignore flags could be different
					|| (edef->IsAbleToFly() && !(IsInWater ? cdef->HasSubToAir() : cdef->HasSurfToAir())))  // notAA
				{
					continue;
				}
				if (edef->IsInWater(elevation, ePos.y)) {
					if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater())) {  // notAW
						continue;
					}
				} else {
					if (!(IsInWater ? cdef->HasSubToLand() : cdef->HasSurfToLand())) {  // notAL
						continue;
					}
				}
				if ((ePos.y - elevation > weaponRange)
					/*|| enemy->IsBeingBuilt()*/)
				{
					continue;
				}
			} else {
				if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater()) && (ePos.y < -SQUARE_SIZE * 5)) {  // notAW
					continue;
				}
			}

			const float lane = (cdef->IsAbleToFly() || isLaneFreed) ? 1.f : circuit->SquadLaneFactor(ePos, false, &pos);  // aircraft know no lanes
			if (lane < 0.f) {
				++pickLane;
				continue;
			}
			if (nPlaces > 0) {
				takeable.push_back(enemy);
			}
			if (isPassed && !isLean) {
				continue;
			}
			float sqOEDist = pos.SqDistance2D(ePos);
			float killS = 0.f, rep = 0.f;
			if (killTimeOn) {
				const float dps = (edef != nullptr) ? FireAt(fire, edef) : fire.dpsSurf;
				if (dps > 0.f) {
					const float hp = EnemyHp(enemy);
					float repSpeed = 0.f, repHp = 0.f;
					repair.At(ePos, enemy->GetId(), repSpeed, repHp);
					rep = (edef != nullptr) ? repSpeed * edef->GetHealth() / std::max(edef->GetBuildTime(), 1.f) : 0.f;
					// shot through its repair, or after the units that give it: whichever is sooner
					killS = (hp + repHp) / dps;
					if (dps > rep) {
						killS = std::min(killS, hp / (dps - rep));
					}
					const float walk = std::sqrt(sqOEDist);
					float redoS = 0.f;
					if ((enemy != last) && (sunk > 0.f) && (sunkDps > 0.f)) {
						redoS = std::min(sunk, sunkRep * (walk / std::max(lowestSpeed, 1.f) + killS)) / sunkDps;
					}
					const float d = walk + lowestSpeed * (killS + redoS);
					sqOEDist = d * d;
				}
			}
			if ((burn > 0.f) && (burnOf.count(eId) > 0)) {
				const float goS = std::sqrt(sqOEDist) / std::max(lowestSpeed, 1.f);
				sqOEDist /= SQUARE(1.f + burn * goS / std::max(squadM, 1.f));
			}
			sqOEDist *= group.vagueMetric * scale * lane;  // Own to Enemy distance
			const float unlock = UnlockAt(ePos);
			if (unlock > 0.f) {
				sqOEDist /= SQUARE(1.f + unlock / std::max(enemy->GetCost(), 1.f));
			}
			if (isLean) {
				scored.emplace_back(enemy, sqOEDist);
			}
			if (isPassed) {
				continue;
			}
			if (minSqDist > sqOEDist) {
				minSqDist = sqOEDist;
				bestTarget = enemy;
				hasGoodTarget |= !isOverpowered;
				bestKillS = killS;
				bestRep = rep;
				bestBurn = (burnOf.count(eId) > 0) ? burn : 0.f;
			}
		}
	}

	if (circuit->GetLastFrame() >= atkPickLogAt) {
		atkPickLogAt = circuit->GetLastFrame() + FRAMES_PER_SEC * 20;
		circuit->LOG("apex: atk-pick t=%i f=%i n=%i pow=%.0f at=%.0f,%.0f target=%i groups=%i weak=%i weakMax=%.0f lane=%i freed=%i"
				" kill=%i dps=%.0f killS=%.1f rep=%.0f kept=%i sunk=%.0f sunkRep=%.0f sw=%i swAlive=%i swSunk=%.0f"
				" burn=%.1f mostBurn=%.1f squadM=%.0f",
				circuit->GetTeamId(), circuit->GetLastFrame(), (int)units.size(), maxPower, pos.x, pos.z, (bestTarget != nullptr) ? 1 : 0,
				(int)groups.size(), pickWeak, pickWeakMax, pickLane, isLaneFreed ? 1 : 0,
				killTimeOn ? 1 : 0, fire.dpsSurf, bestKillS, bestRep, ((bestTarget != nullptr) && (bestTarget == last)) ? 1 : 0,
				sunk, sunkRep, killSw, killSwAlive, killSwSunk, bestBurn, mostBurn, squadM);
	}

	// trial: the network's places, likeliest first; the first where there is a fight this squad can take, or safe ground, is where it goes.
	// None: BARb's own choice stands
	if (isLean) {
		// how likely the network sends the squad to within its range of each enemy; the likeliest counts 1 + squadLean times nearer
		// than BARb holds it, the others in proportion. BARb's strength check, its distances and its rules all stand
		CEnemyInfo* const own = bestTarget;
		std::vector<float> like(scored.size(), 0.f);
		float most = 0.f;
		for (size_t i = 0; i < scored.size(); ++i) {
			const AIFloat3& e = scored[i].first->GetPos();
			for (int j = 0; j < nPlaces; ++j) {
				if (e.SqDistance2D(AIFloat3(places[3 * j], 0.f, places[3 * j + 1])) < SQUARE(std::max(256.f + highestRange, circuit->isSidePointer ? 1000.f : 0.f))) {
					like[i] += places[3 * j + 2];
				}
			}
			most = std::max(most, like[i]);
		}
		// the one chosen last, or what stands where it stood when it is gone from the list
		const int now = circuit->GetLastFrame();
		if ((leanId >= 0) && (now - leanAt < FRAMES_PER_SEC * 60)) {
			int keep = -1;
			float bestD = SQUARE(600.f);
			for (size_t i = 0; i < scored.size(); ++i) {
				if (scored[i].first->GetId() == leanId) {
					keep = i;
					break;
				}
				const float d = scored[i].first->GetPos().SqDistance2D(leanPos);
				if (d < bestD) {
					bestD = d;
					keep = i;
				}
			}
			if (keep >= 0) {
				most = std::max(most, 1e-6f);
				for (float& l : like) {
					l *= 0.5f;  // a challenger the network likes best still has half its say
				}
				like[keep] = most;
			}
		}
		float least = std::numeric_limits<float>::max();
		float got = 0.f;
		for (size_t i = 0; (i < scored.size()) && (most > 0.f); ++i) {
			const float d = scored[i].second / SQUARE(1.f + circuit->squadLean * like[i] / most);
			if (d < least) {
				least = d;
				got = like[i];
				bestTarget = scored[i].first;
			}
		}
		if (bestTarget != nullptr) {
			if ((leanId < 0) || (now - leanAt >= FRAMES_PER_SEC * 60)
				|| ((bestTarget->GetId() != leanId) && (bestTarget->GetPos().SqDistance2D(leanPos) > SQUARE(600.f))))
			{
				leanAt = now;
			}
			leanId = bestTarget->GetId();
			leanPos = bestTarget->GetPos();
		}
		if ((netLogged != seenAt) && (bestTarget != nullptr) && (own != nullptr)) {
			netLogged = seenAt;
			const AIFloat3& a = own->GetPos();
			const AIFloat3& b = bestTarget->GetPos();
			circuit->LOG("apex: squad-net t=%i f=%i seen=%i lead=%s id=%i n=%i pow=%.0f at=%.0f,%.0f own=%.0f,%.0f net=%.0f,%.0f how=fight rank=0 p=%.3f pgo=%.2f takeable=%i",
					circuit->GetTeamId(), circuit->GetLastFrame(), seenAt, cdef->GetDef()->GetName(), leader->GetId(), (int)units.size(), maxPower,
					pos.x, pos.z, a.x, a.z, b.x, b.z, got, pGo, (int)scored.size());
		}
	} else if (nPlaces > 0) {
		CEnemyInfo* const own = bestTarget;
		const char* how = "none";
		int k = 0;
		// is there a fight this squad can take at p, or safe ground? Sets the target or the place
		auto accept = [&](const AIFloat3& p) {
			CEnemyInfo* closest = nullptr;
			float best = SQUARE(256.f + highestRange);
			for (CEnemyInfo* e : takeable) {
				const float d = p.SqDistance2D(e->GetPos());
				if (d < best) {
					best = d;
					closest = e;
				}
			}
			if (closest != nullptr) {
				bestTarget = closest;
				how = "fight";
				return true;
			}
			if ((inflMap->GetInfluenceAt(p) >= INFL_SAFE) && terrainMgr->CanMobileReachAt(area, p, highestRange)) {
				bestTarget = nullptr;
				netGo = p;
				how = "go";
				return true;
			}
			return false;
		};
		const int now = circuit->GetLastFrame();
		const bool isHeld = (netHold.x >= 0.f) && (now - netHoldAt < FRAMES_PER_SEC * 60) && (pos.SqDistance2D(netHold) > SQUARE(400.f))
				&& accept(netHold);
		if (isHeld) {
			k = -1;
		} else {
			// drawn by its chance, as a player's orders fall; a place refused is taken out and another drawn
			static std::mt19937 rng(std::random_device{}());
			std::vector<float> w(nPlaces);
			for (int i = 0; i < nPlaces; ++i) {
				w[i] = places[3 * i + 2];
			}
			netHold.x = -1.f;
			for (int n = 0; n < nPlaces; ++n) {
				k = std::discrete_distribution<int>(w.begin(), w.end())(rng);
				const AIFloat3 p(places[3 * k], 0.f, places[3 * k + 1]);
				if (accept(p)) {
					netHold = p;
					netHoldAt = now;
					break;
				}
				w[k] = 0.f;
				if (std::accumulate(w.begin(), w.end(), 0.f) <= 0.f) {
					break;
				}
			}
		}
		if (netLogged != seenAt) {
			netLogged = seenAt;
			const AIFloat3 a = (own != nullptr) ? own->GetPos() : AIFloat3(-1.f, 0.f, -1.f);
			const AIFloat3 b = (netGo.x >= 0.f) ? netGo : (bestTarget != nullptr) ? bestTarget->GetPos() : AIFloat3(-1.f, 0.f, -1.f);
			circuit->LOG("apex: squad-net t=%i f=%i seen=%i lead=%s id=%i n=%i pow=%.0f at=%.0f,%.0f own=%.0f,%.0f net=%.0f,%.0f how=%s rank=%i p=%.3f pgo=%.2f takeable=%i",
					circuit->GetTeamId(), circuit->GetLastFrame(), seenAt, cdef->GetDef()->GetName(), leader->GetId(), (int)units.size(), maxPower,
					pos.x, pos.z, a.x, a.z, b.x, b.z, how, k, ((k >= 0) && (k < nPlaces)) ? places[3 * k + 2] : 0.f, pGo, (int)takeable.size());
		}
	}

	if (bestTarget != nullptr) {
		const int pickId = bestTarget->GetId();
		if (pickId != killId) {
			if (killId >= 0) {
				++killSw;
				if (circuit->GetEnemyInfo(killId) != nullptr) {
					++killSwAlive;
					killSwSunk += sunk;
				}
			}
			killId = pickId;
			killHp0 = EnemyHp(bestTarget);
		}
		SetTarget(bestTarget);
		position = GetTarget()->GetPos();
	} else {
		killId = -1;
	}
	// Return: target, startPos=leader->pos, endPos=position
}

void CAttackTask::StockApplyTargetPath(const CQueryPathSingle* query)
{
	pPath = query->GetPathInfo();

	if (!pPath->posPath.empty() && (!IsLaneBound() || manager->GetCircuit()->IsLanePath(pPath->posPath, leader->GetPos(manager->GetCircuit()->GetLastFrame())))) {
		ActivePath(lowestSpeed);
	} else {
		LaneStandFree("way");
		StockFallbackFrontPos();
	}
}

// A lane ends where nothing is left to do in it, not at a depth: the outer lanes run off the map before that line, and
// 128k of one seat stood nine minutes with every known enemy in another lane, 100k of another with its only way refused
// (hosted 6-seat game, 12-31). What stands is worth nothing there, so it goes at whatever it can beat.
void CAttackTask::LaneStandFree(const char* why)
{
	if (!IsLaneBound() || (leader == nullptr)) {
		return;
	}
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	const AIFloat3& pos = leader->GetPos(frame);
	if ((standSeen < 0) || (frame - standSeen > FRAMES_PER_SEC * 15) || (pos.SqDistance2D(standPos) > SQUARE(300.f))) {
		standPos = pos;
		standAt = frame;
	}
	standSeen = frame;
	if (frame - standAt < FRAMES_PER_SEC * 20) {
		return;
	}
	isLaneFreed = isLaneIdleFreed = true;
	standSeen = -1;
	float metal = 0.f;
	for (CCircuitUnit* u : units) {
		metal += u->GetCircuitDef()->GetCostM();
	}
	circuit->LOG("apex: lane-idle-freed t=%i f=%i n=%i metal=%.0f at=%.0f,%.0f why=%s", circuit->GetTeamId(), frame, (int)units.size(), metal, pos.x, pos.z, why);
}

// apex: NOTHING IN SIGHT IS NOT NOTHING THERE (apex_army_press; his 10-23: "the human was completely at risk for dying
// but the AI army retreated or walked away"). Stock targets only enemies in sight and, finding none, walks to OUR
// front -- his 10-22 game held 300-500k of army in attack squads from minute 45 and 54% -> 96% of it was home by
// minute 80. A player walks to where the enemy was last seen, or to where his base must be. So: the nearest
// remembered enemy group this squad can reach and outweighs; knowing none at all, the nearest enemy start box.
// A known group it cannot beat still sends it to the front as before.
bool CAttackTask::StockPressPos(AIFloat3& out, const char*& why)
{
	CCircuitAI* circuit = manager->GetCircuit();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	SArea* area = leader->GetArea();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	const float maxPower = attackPower * powerMod;
	const std::vector<CEnemyManager::SEnemyGroup>& groups = circuit->GetEnemyManager()->GetEnemyGroups();
	float best = std::numeric_limits<float>::max();
	int real = 0;
	pressLane = pressPow = pressReach = 0;
	pressNeed = 0.f;
	pressWhy = "front";
	for (const CEnemyManager::SEnemyGroup& g : groups) {
		if (g.units.empty()) {
			continue;   // the manager's seed group at the map centre
		}
		++real;
		pressReal = real;
		if (IsLaneBound() && !circuit->IsLaneOpen(g.pos, pos)) {
			++pressLane;
			continue;  // another seat's
		}
		if (!terrainMgr->CanMobileReachAt(area, g.pos, highestRange)) {
			++pressReach;
			continue;
		}
		if (maxPower <= g.influence) {
			++pressPow;
			if ((pressNeed <= 0.f) || (g.influence < pressNeed)) {
				pressNeed = g.influence;
			}
			continue;
		}
		const float d = pos.SqDistance2D(g.pos);
		if (d < best) {
			best = d;
			out = g.pos;
		}
	}
	pressReal = real;
	if (best < std::numeric_limits<float>::max()) {
		why = "remembered";
		pressWhy = why;
		return true;
	}
	if (real > 0) {
		return false;
	}
	// Where their base must be: the enemy start box nearest us (every player sees the boxes), searched as a player
	// would -- its centre, then its four quarter points, the next one once this one is in sight -- else our start
	// mirrored through the centre.
	AIFloat3 guess(-1.f, 0.f, -1.f);
	float bl, br, bt, bb;
	if (circuit->GetSetupManager()->GetNearestEnemyBox(pos, bl, br, bt, bb)) {
		const float cx = 0.5f * (bl + br), cz = 0.5f * (bt + bb), qx = 0.25f * (br - bl), qz = 0.25f * (bb - bt);
		const AIFloat3 pts[5] = {AIFloat3(cx, 0.f, cz), AIFloat3(cx - qx, 0.f, cz - qz), AIFloat3(cx + qx, 0.f, cz - qz),
				AIFloat3(cx + qx, 0.f, cz + qz), AIFloat3(cx - qx, 0.f, cz + qz)};
		const float seen = std::max(highestRange, leader->GetCircuitDef()->GetLosRadius());
		for (int k = 0; k < 5; ++k) {
			const AIFloat3& p = pts[pressStep % 5];
			if ((pos.SqDistance2D(p) > SQUARE(seen)) && terrainMgr->CanMobileReachAt(area, p, highestRange)) {
				break;
			}
			++pressStep;
		}
		guess = pts[pressStep % 5];
		why = "box";
	}
	if (guess.x < 0.f) {
		const AIFloat3& home = circuit->GetSetupManager()->GetStartPos();
		guess = AIFloat3(CTerrainManager::GetTerrainWidth() - home.x, 0.f, CTerrainManager::GetTerrainHeight() - home.z);
		why = "mirror";
	}
	if (IsLaneBound() && !circuit->IsLaneOpen(guess, pos)) {
		// as deep as our own base is on our side, down our own lane
		const float u = 2.f * circuit->laneSeats[circuit->laneMe].frontU - circuit->laneSeats[circuit->laneMe].u;
		guess = circuit->laneAcross * circuit->LaneMid(circuit->laneMe, u) + circuit->laneWay * u;
		CTerrainManager::CorrectPosition(guess);
		why = "lane";
	}
	if (!terrainMgr->CanMobileReachAt(area, guess, highestRange)) {
		return false;
	}
	out = guess;
	pressWhy = why;
	return true;
}

void CAttackTask::StockApplyPressPos(const CQueryPathSingle* query)
{
	pPath = query->GetPathInfo();
	if (!pPath->path.empty() && (!IsLaneBound() || manager->GetCircuit()->IsLanePath(pPath->posPath, leader->GetPos(manager->GetCircuit()->GetLastFrame())))) {
		if (pPath->path.size() > 2) {
			ActivePath();
		}
	} else {
		LaneStandFree("way");
		StockFallbackFrontPos();
	}
}

void CAttackTask::StockFallbackFrontPos()
{
	CCircuitAI* circuit = manager->GetCircuit();
	circuit->GetMilitaryManager()->FillFrontPos(leader, urgentPositions);
	if (urgentPositions.empty()) {
		StockFallbackBasePos();
		return;
	}

	const AIFloat3& startPos = leader->GetPos(circuit->GetLastFrame());
	const float pathRange = DEFAULT_SLACK * 4;

	CPathFinder* pathfinder = circuit->GetPathfinder();
	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathMultiQuery(
			leader, circuit->GetThreatMap(),
			startPos, pathRange, urgentPositions);
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->StockApplyFrontPos(static_cast<const CQueryPathMulti*>(query));
	});
}

void CAttackTask::StockApplyFrontPos(const CQueryPathMulti* query)
{
	pPath = query->GetPathInfo();

	if (!pPath->path.empty()) {
		if (pPath->path.size() > 2) {
			ActivePath();
		}
	} else {
		StockFallbackBasePos();
	}
}

void CAttackTask::StockFallbackBasePos()
{
	CCircuitAI* circuit = manager->GetCircuit();
	CSetupManager* setupMgr = circuit->GetSetupManager();

	const AIFloat3& startPos = leader->GetPos(circuit->GetLastFrame());
	const AIFloat3& endPos = setupMgr->GetBasePos();
	const float pathRange = DEFAULT_SLACK * 4;

	CPathFinder* pathfinder = circuit->GetPathfinder();
	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathSingleQuery(
			leader, circuit->GetThreatMap(),
			startPos, endPos, pathRange);
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->StockApplyBasePos(static_cast<const CQueryPathSingle*>(query));
	});
}

void CAttackTask::StockApplyBasePos(const CQueryPathSingle* query)
{
	pPath = query->GetPathInfo();

	if (!pPath->path.empty()) {
		if (pPath->path.size() > 2) {
			ActivePath();
		}
	} else {
		Fallback();
	}
}

void CDefendTask::StockUpdate()
{
	++updCount;

	/*
	 * Promote task if possible
	 */
	CCircuitAI* const holdAI = manager->GetCircuit();
	if ((updCount % 32 == 1) && (holdAI->squadHold > 0.f) && (promote == FightType::ATTACK) && (leader != nullptr)) {
		// trial (squad_hold): the pools near this one leave together, and only as a real share of the line army
		CMilitaryManager* militaryMgr = static_cast<CMilitaryManager*>(manager);
		const int now = holdAI->GetLastFrame();
		const AIFloat3 here = leader->GetPos(now);
		float all = 0.f;
		float group = 0.f;
		std::vector<CDefendTask*> pools;
		for (IFighterTask* t : militaryMgr->GetTasks(FightType::ATTACK)) {
			all += t->GetAttackPower();
		}
		for (IFighterTask* t : militaryMgr->GetTasks(FightType::DEFEND)) {
			CDefendTask* dt = static_cast<CDefendTask*>(t);
			if ((dt->GetPromote() != FightType::ATTACK) || (dt->GetLeader() == nullptr)) {
				continue;
			}
			all += dt->GetAttackPower();
			if ((dt == this) || (dt->GetLeader()->GetPos(now).SqDistance2D(here) < SQUARE(1500.f))) {
				group += dt->GetAttackPower();
				pools.push_back(dt);
			}
		}
		const float fwd = (holdAI->squadHoldFwd > 0.f) ? holdAI->SquadNetForward() : -1.f;
		const bool isGo = (group >= std::min(maxPower, militaryMgr->GetMinAttackers())) && (group >= all * holdAI->squadHold) && ((fwd < 0.f) || (fwd >= holdAI->squadHoldFwd));
		if (now >= holdAI->holdLogAt) {
			holdAI->holdLogAt = now + FRAMES_PER_SEC * 30;
			holdAI->LOG("apex: hold t=%i f=%i group=%.1f of=%.1f bar=%.1f pools=%i fwd=%.2f go=%i waves=%i backs=%i", holdAI->GetTeamId(), now,
					group, all, maxPower, (int)pools.size(), fwd, isGo ? 1 : 0, holdAI->holdWaves, holdAI->holdBacks);
		}
		if (isGo) {
			++holdAI->holdWaves;
			IFighterTask* task = militaryMgr->Enqueue(TaskF::Common(promote));
			std::vector<CCircuitUnit*> leaving;
			for (CDefendTask* dt : pools) {
				leaving.insert(leaving.end(), dt->GetAssignees().begin(), dt->GetAssignees().end());
			}
			for (CCircuitUnit* unit : leaving) {
				manager->AssignTask(unit, task);
			}
			return;
		}
	} else if ((updCount % 32 == 1) && !(IsLaneBound() && IsLaneStanding(holdAI->GetSkirmishAIId()))) {
		CMilitaryManager* militaryMgr = static_cast<CMilitaryManager*>(manager);
		if ((attackPower >= maxPower) || !militaryMgr->GetTasks(check).empty()) {
			IFighterTask* task = militaryMgr->Enqueue(TaskF::Common(promote));
			decltype(units) tmpUnits = units;
			for (CCircuitUnit* unit : tmpUnits) {
				manager->AssignTask(unit, task);
			}
//			manager->DoneTask(this);  // NOTE: RemoveAssignee() will abort task
			return;
		}
	}

	/*
	 * Merge tasks if possible
	 */
	ISquadTask* task = GetMergeTask();
	if ((task != nullptr) && task->Merge(this)) {
		units.clear();
		manager->AbortTask(this);
		return;
	}

	if (LaneLeash()) {
		return;
	}

	/*
	 * No regroup
	 */
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	bool isExecute = (updCount % 16 == 2);
	if (!isExecute) {
		for (CCircuitUnit* unit : units) {
			isExecute |= unit->IsForceUpdate(frame);
		}
		if (!isExecute) {
			return;
		}
	} else {
		ISquadTask::Update();
		if (leader == nullptr) {  // task aborted
			return;
		}
	}

	/*
	 * Update target
	 */
	const bool isTargetsFound = StockFindTarget();

	const AIFloat3& startPos = leader->GetPos(frame);
	state = State::ROAM;
	if (GetTarget() != nullptr) {  // apex: a shell point is a walk, not a target (Attack dereferences it)
		const float slack = (circuit->GetInflMap()->GetAllyDefendInflAt(position) > INFL_EPS) ? 500.f : 300.f;
		if (position.SqDistance2D(startPos) < SQUARE(highestRange + slack)) {
			state = State::ENGAGE;
			Attack(frame);
			return;
		}
	}

	if (!IsQueryReady(leader)) {
		return;
	}

	if (!isTargetsFound) {  // enemyPositions.empty()
		FallbackFrontPos();
		return;
	}

	CThreatMap* threatMap = circuit->GetThreatMap();
	const float eps = threatMap->GetSquareSize() * 2.f;
	const float pathRange = std::max(highestRange - eps, eps);

	CPathFinder* pathfinder = circuit->GetPathfinder();
	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathMultiQuery(
			leader, threatMap,
			startPos, pathRange, enemyPositions);
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->ApplyTargetPath(static_cast<const CQueryPathMulti*>(query));
	});
}

bool CDefendTask::StockFindTarget()
{
	CCircuitAI* circuit = manager->GetCircuit();
	CMap* map = circuit->GetMap();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	CThreatMap* threatMap = circuit->GetThreatMap();
	CInfluenceMap* inflMap = circuit->GetInflMap();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	SArea* area = leader->GetArea();
	CCircuitDef* cdef = leader->GetCircuitDef();
	const float maxPower = attackPower * powerMod;
	const float weaponRange = cdef->GetMaxRange() * 0.9f;
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();

	const AIFloat3& basePos = circuit->GetSetupManager()->GetBasePos();
	const float baseRange = circuit->GetMilitaryManager()->GetBaseDefRange();
	const float sqBaseRange = SQUARE(baseRange);
	CMilitaryManager* militaryMgr = circuit->GetMilitaryManager();
	const bool shellOn = militaryMgr->ShellAnswerOn();

	// apex: OUR SIDE OF THE LINE IS THIS POOL'S TO ANSWER (his 12-17, 12-28). Stock answers only what stands in our
	// defend influence, so an extractor and a tower they put on our half was nobody's; the script answered it with a
	// second order to the same units every two seconds, a move and a fight in turn (his 12-28 watch). The line is the
	// script's (front pos, the point across, the focus on the line); stock's own strength test below still decides.
	const AIFloat3 linePost = circuit->GetFrontPos();
	const AIFloat3 lineAcross = circuit->GetSetupManager()->GetEnemyBoxCentre();
	const AIFloat3 lineAt = militaryMgr->GetFocusPos();
	AIFloat3 lineDir(lineAcross.x - linePost.x, 0.f, lineAcross.z - linePost.z);
	const float lineLen = std::sqrt(lineDir.x * lineDir.x + lineDir.z * lineDir.z);
	const bool lined = circuit->HasFrontPos() && (lineAcross.x >= 0.f) && (lineAt.x >= 0.f) && (lineLen > 1.f)
			&& (circuit->GetTunable("apex_our_half", 1.f) > 0.f);

	CEnemyInfo* bestTarget = nullptr;
	float minSqDist = std::numeric_limits<float>::max();
	int fixedPassed = 0;
	int wholePassed = 0, wholeJoined = 0;
	// A POOL OF THREE WEIGHED ONE ENEMY, NOT THE GROUP IT STANDS IN, and went alone: two thirds of the sampled picks
	// were three units or fewer. Those of its group near enough to join are weighed against all of ours that can be
	// there by then: the grouping is map-wide, and a lone raider in the base can be filed with their main army.
	struct SWhole { float scale; std::vector<std::pair<AIFloat3, float>> units; };
	std::vector<SWhole> wholes;
	std::unordered_map<int, size_t> groupOf;
	if (circuit->GetTunable("apex_fight_whole", 0.f) > 0.f) {
		for (const CEnemyManager::SEnemyGroup& g : circuit->GetEnemyManager()->GetEnemyGroups()) {
			SWhole w{0.f, {}};
			float sum = 0.f;
			for (const ICoreUnit::Id eId : g.units) {
				groupOf[eId] = wholes.size();
				CEnemyInfo* e = circuit->GetEnemyInfo(eId);
				if (e != nullptr) {
					w.units.emplace_back(e->GetPos(), e->GetInfluence());
					sum += e->GetInfluence();
				}
			}
			w.scale = (sum > 0.f) ? (g.influence / sum) : 0.f;
			wholes.push_back(std::move(w));
		}
	}

	// trial: with the side's map a defence squad leans on it too, among the enemies BARb would let it answer
	float places[3 * 128];
	int seenAt = 0;
	float pGo = 0.f;
	const int nPlaces = circuit->isSidePointer ? circuit->SquadNetWhere(leader->GetId(), places, 128, &seenAt, &pGo, true) : -1;
	std::vector<std::pair<CEnemyInfo*, float>> scored;

	SetTarget(nullptr);  // make adequate enemy->GetTasks().size()
	enemyPositions.clear();
	threatMap->SetThreatType(leader);
	const CCircuitAI::EnemyInfos& enemies = circuit->GetEnemyInfos();
	for (auto& kv : enemies) {
		CEnemyInfo* enemy = kv.second;
		if (enemy->IsHidden() || (enemy->GetTasks().size() > 2)) {
			continue;
		}

		const AIFloat3& ePos = enemy->GetPos();
		const bool sheller = shellOn && militaryMgr->IsSheller(enemy->GetId());
		const bool ourHalf = lined && (((ePos.x - lineAt.x) * lineDir.x + (ePos.z - lineAt.z) * lineDir.z) < 0.f);
		if ((!sheller && !ourHalf && (inflMap->GetAllyDefendInflAt(ePos) < INFL_EPS))
			|| !terrainMgr->CanMoveToPos(area, ePos))
		{
			continue;
		}

		const float sqEBDist = basePos.SqDistance2D(ePos);
		float checkPower = maxPower;
		// apex: THE HOME ODDS ARE FOR WHAT WALKS. Near the base a pool fights at up to four times its strength because
		// a raider left alone goes on to the next building; a tower reaches no further for being left, so it is
		// fought at the pool's own strength (Comet 4v4 12-24: 5,900 metal of single units into towers they built on
		// our half by minute 12).
		const CCircuitDef* tdef = enemy->GetCircuitDef();
		const bool walks = (tdef == nullptr) || tdef->IsMobile();
		if (walks && (sqEBDist < sqBaseRange)) {
			checkPower *= 4.0f - 3.0f / baseRange * sqrtf(sqEBDist);  // 400% near base
		}
		const float eThr = threatMap->GetThreatAt(ePos);
		if (checkPower <= eThr) {
			if (!walks) {
				++fixedPassed;
			}
			continue;
		}

		const auto whole = groupOf.find(enemy->GetId());
		if (whole != groupOf.end()) {
			const SWhole& w = wholes[whole->second];
			float theirs = 0.f;
			for (const auto& u : w.units) {
				if (u.first.SqDistance2D(ePos) < SQUARE(JOIN_R)) {
					theirs += u.second * w.scale;
				}
			}
			if (checkPower <= theirs) {
				// the home odds are the side's too
				const float homeOdds = (maxPower > 0.f) ? (checkPower / maxPower) : 1.f;
				if (militaryMgr->GetSidePowerAt(ePos, ArriveRadius(pos, ePos)) * homeOdds <= theirs) {
					++wholePassed;
					continue;
				}
				++wholeJoined;
			}
		}

		const float elevation = map->GetElevationAt(ePos.x, ePos.z);
		const bool IsInWater = cdef->IsPredictInWater(elevation);
		CCircuitDef* edef = enemy->GetCircuitDef();
		if (edef != nullptr) {
			if (((edef->GetCategory() & canTargetCat) == 0)
				|| ((edef->GetCategory() & noChaseCat) != 0)
				|| circuit->GetCircuitDef(edef->GetId())->IsIgnore()
				|| (edef->IsAbleToFly() && !(IsInWater ? cdef->HasSubToAir() : cdef->HasSurfToAir())))  // notAA
			{
				continue;
			}
			float elevation = map->GetElevationAt(ePos.x, ePos.z);
			if (edef->IsInWater(elevation, ePos.y)) {
				if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater())) {  // notAW
					continue;
				}
			} else {
				if (!(IsInWater ? cdef->HasSubToLand() : cdef->HasSurfToLand())) {  // notAL
					continue;
				}
			}
			if ((ePos.y - elevation > weaponRange)
				/*|| enemy->IsBeingBuilt()*/)
			{
				continue;
			}
		} else {
			if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater()) && (ePos.y < -SQUARE_SIZE * 5)) {  // notAW
				continue;
			}
		}

		// in our own base every seat answers, whoever's lane it is
		const float lane = ((sqEBDist < sqBaseRange) || cdef->IsAbleToFly()) ? 1.f : circuit->SquadLaneFactor(ePos, true);
		if (lane < 0.f) {
			continue;
		}
		// apex: what stands inside our own base reads nearer by how deep it stands (a pool mid-map chose the nearer
		// outpost while its lab, commander and nanos fell, Comet 4v4 12-28)
		const float own = ((sqEBDist < sqBaseRange) && (circuit->GetTunable("apex_own_ground", 1.f) > 0.f))
				? (sqEBDist / sqBaseRange) : 1.f;
		// apex: THE WALK TO A TARGET IS TIME THE OTHERS GO ON SHOOTING, so the answer goes where the most harm is
		// stopped per second of walk: distance over what stands there can do to the ground. On distance alone three
		// seats' pools followed anti-air vehicles (no ground weapon) along our back edge for minutes while the front
		// of the base fell (Comet 4v4 12-28).
		const float harm = (circuit->GetTunable("apex_harm_pick", 1.f) > 0.f) ? (1.f + eThr) : 1.f;
		float sqDist = pos.SqDistance2D(ePos) * lane * own / SQUARE(harm);
		if (minSqDist > sqDist) {
			minSqDist = sqDist;
			bestTarget = enemy;
		}
		if (nPlaces > 0) {
			scored.emplace_back(enemy, sqDist);
		}
		enemyPositions.push_back(ePos);
	}
	if (!scored.empty()) {
		std::vector<float> like(scored.size(), 0.f);
		float most = 0.f;
		for (size_t i = 0; i < scored.size(); ++i) {
			for (int j = 0; j < nPlaces; ++j) {
				if (scored[i].first->GetPos().SqDistance2D(AIFloat3(places[3 * j], 0.f, places[3 * j + 1])) < SQUARE(1000.f)) {
					like[i] += places[3 * j + 2];
				}
			}
			most = std::max(most, like[i]);
		}
		float least = std::numeric_limits<float>::max();
		for (size_t i = 0; (i < scored.size()) && (most > 0.f); ++i) {
			const float d = scored[i].second / SQUARE(1.f + circuit->squadLean * like[i] / most);
			if (d < least) {
				least = d;
				bestTarget = scored[i].first;
			}
		}
	}

	if (circuit->GetLastFrame() >= pickLogAt) {
		pickLogAt = circuit->GetLastFrame() + FRAMES_PER_SEC * 20;
		const CCircuitDef* bd = (bestTarget != nullptr) ? bestTarget->GetCircuitDef() : nullptr;
		const AIFloat3 tp = (bestTarget != nullptr) ? AIFloat3(bestTarget->GetPos()) : AIFloat3(-1.f, 0.f, -1.f);
		circuit->LOG("apex: stock-pick t=%i n=%u pow=%.1f at=%.0f,%.0f target=%s@%.0f,%.0f walks=%i thr=%.1f dBase=%.0f baseR=%.0f towersPassed=%i wholePassed=%i wholeJoined=%i",
				circuit->GetTeamId(), (unsigned)units.size(), maxPower, pos.x, pos.z,
				(bd != nullptr) ? bd->GetDef()->GetName() : "-", tp.x, tp.z,
				((bd == nullptr) || bd->IsMobile()) ? 1 : 0,
				(bestTarget != nullptr) ? threatMap->GetThreatAt(tp) : 0.f,
				(bestTarget != nullptr) ? basePos.distance2D(tp) : -1.f, baseRange, fixedPassed, wholePassed, wholeJoined);
	}
	if (bestTarget != nullptr) {
		SetTarget(bestTarget);
		position = GetTarget()->GetPos();
		if (shellOn && militaryMgr->IsSheller(bestTarget->GetId())) {
			militaryMgr->NoteShellAnswer(true);
		}
		// trial: it walks to the one chosen; stock walks to whichever of them is cheapest to reach, and the choice counted for nothing
		if ((circuit->squadLane > 0.f) || circuit->isSquadGather) {
			enemyPositions.assign(1, position);
		}
	}
	if (enemyPositions.empty()) {
		// nothing to fight: walk to where unseen fire on our structures came from, if we outweigh its threat
		AIFloat3 sp;
		if (shellOn && militaryMgr->ShellPointNear(pos, sp) && terrainMgr->CanMoveToPos(area, sp)
			&& (threatMap->GetThreatAt(sp) < maxPower))
		{
			position = sp;
			enemyPositions.push_back(sp);
			militaryMgr->NoteShellAnswer(false);
			return true;
		}
		return false;
	}

	return true;
	// Return: target, startPos=leader->pos, enemyPositions
}

void CRaidTask::StockUpdate()
{
	++updCount;

	/*
	 * Merge tasks if possible
	 */
	ISquadTask* task = GetMergeTask();
	if ((task != nullptr) && task->Merge(this)) {
		units.clear();
		manager->AbortTask(this);
		return;
	}

	/*
	 * Regroup if required
	 */
	bool wasRegroup = (State::REGROUP == state);
	bool mustRegroup = IsMustRegroup();
	if (State::REGROUP == state) {
		if (mustRegroup) {
			CCircuitAI* circuit = manager->GetCircuit();
			int frame = circuit->GetLastFrame() + FRAMES_PER_SEC * 60;
			for (CCircuitUnit* unit : units) {
				if (unit->GetTravelAct() != nullptr) {
					unit->GetTravelAct()->StateWait();
				}
				unit->Gather(groupPos, frame);
			}
		}
		return;
	}

	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	bool isExecute = (updCount % 2 == 0) && (frame >= lastTouched + FRAMES_PER_SEC);
	if (!isExecute) {
		for (CCircuitUnit* unit : units) {
			isExecute |= unit->IsForceUpdate(frame);
		}
		if (!isExecute) {
			if (wasRegroup && !pPath->posPath.empty()) {
				ActivePath();
			}
			return;
		}
	}
	lastTouched = frame;

	/*
	 * Update target
	 */
	const bool isTargetsFound = StockFindTarget();

	state = State::ROAM;
	if (GetTarget() != nullptr) {
		state = State::ENGAGE;
		position = GetTarget()->GetPos();
		circuit->GetMilitaryManager()->ClearScoutPosition(this);
		if (leader->GetCircuitDef()->IsAbleToFly()) {
			if (GetTarget()->GetUnit()->IsCloaked()) {
				for (CCircuitUnit* unit : units) {
					if (unit->Blocker() != nullptr) {
						continue;  // Do not interrupt current action
					}
					if (unit->GetTravelAct() != nullptr) {
						unit->GetTravelAct()->StateWait();
					}

					const AIFloat3& pos = GetTarget()->GetPos();
					TRY_UNIT(circuit, unit,
						unit->CmdAttackGround(pos, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60);
					)
				}
			} else {
				for (CCircuitUnit* unit : units) {
					if (unit->Blocker() != nullptr) {
						continue;  // Do not interrupt current action
					}
					if (unit->GetTravelAct() != nullptr) {
						unit->GetTravelAct()->StateWait();
					}

					TRY_UNIT(circuit, unit,
						unit->GetUnit()->Attack(GetTarget()->GetUnit(), UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60);
						unit->CmdSetTarget(GetTarget());
					)
				}
			}
		} else {
			// FIXME: check hitTest
			Attack(frame);
		}
		return;
	}

	if (!IsQueryReady(leader)) {
		return;
	}

	if (!isTargetsFound) {  // urgentPositions.empty() && enemyPositions.empty()
		StockFallbackRaid();
		return;
	}

	CCircuitDef* cdef = leader->GetCircuitDef();
	CThreatMap* threatMap = circuit->GetThreatMap();
	const AIFloat3& startPos = leader->GetPos(frame);
	const float pathRange = std::max(std::min(cdef->GetMaxRange(), cdef->GetLosRadius()), (float)threatMap->GetSquareSize());

	CPathFinder* pathfinder = circuit->GetPathfinder();
	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathMultiQuery(
			leader, threatMap,
			startPos, pathRange, !urgentPositions.empty() ? urgentPositions : enemyPositions, GetHitTest(), true,
			attackPower / circuit->GetMilitaryManager()->GetRangeUnitCountCompensatorScale());
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->StockApplyTargetPath(static_cast<const CQueryPathMulti*>(query));
	});
}

bool CRaidTask::StockFindTarget()
{
	CCircuitAI* circuit = manager->GetCircuit();
	CMap* map = circuit->GetMap();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	CThreatMap* threatMap = circuit->GetThreatMap();
	CInfluenceMap* inflMap = circuit->GetInflMap();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	SArea* area = leader->GetArea();
	CCircuitDef* cdef = leader->GetCircuitDef();
	const bool isAntiStatic = cdef->IsAttrAntiStat();
	CEnemyInfo* hadE = GetTarget();
	const bool hadTarget = hadE != nullptr;
	const float maxSpeed = SQUARE(highestSpeed * 0.8f / FRAMES_PER_SEC);
	// apex: the army already in that fight fights with us (apex_raid_side; the same rule as FindTarget)
	const bool sideOn = !cdef->IsAbleToFly() && (circuit->GetFightTunable("apex_raid_side", 0.f, IsStockTask()) > 0.f);
	const float hyst = hadTarget ? 1.f / 0.75f : 1.f;
	const float maxPower = attackPower * powerMod * hyst;
	const float weaponRange = cdef->GetMaxRange() * 0.9f;
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();
	const float range = std::max(leader->GetUnit()->GetMaxRange(), cdef->GetLosRadius()) + 200.f;
	float minSqDist = SQUARE(range);
	float maxThreat = 0.f;
	float minPower = maxPower;

	const AIFloat3& basePos = circuit->GetSetupManager()->GetBasePos();
	const float baseRange = circuit->GetMilitaryManager()->GetBaseDefRange();
	const float sqBaseRange = SQUARE(baseRange);
	const bool isDefender = basePos.SqDistance2D(pos) < sqBaseRange;

	SetTarget(nullptr);  // make adequate enemy->GetTasks().size()
	CEnemyInfo* bestTarget = nullptr;
	CEnemyInfo* worstTarget = nullptr;
	urgentPositions.clear();
	enemyPositions.clear();
	threatMap->SetThreatType(leader);
	float minSeenThr = std::numeric_limits<float>::max();
	const CCircuitAI::EnemyInfos& enemies = circuit->GetEnemyInfos();
	for (auto& kv : enemies) {
		CEnemyInfo* enemy = kv.second;
		if (enemy->IsHidden() || (enemy->GetTasks().size() > 1)) {
			continue;
		}

		const AIFloat3& ePos = enemy->GetPos();
		const bool isEnemyUrgent = isDefender && (inflMap->GetAllyDefendInflAt(ePos) > INFL_EPS);
		if ((!isEnemyUrgent && !urgentPositions.empty())
			|| !terrainMgr->CanMobileReachAt(area, ePos, highestRange))
		{
			continue;
		}

		const float sqEBDist = basePos.SqDistance2D(ePos);
		float checkPower = maxPower;
		float checkSpeed = maxSpeed;
		if (sqEBDist < sqBaseRange) {
			checkPower *= 2.0f - 1.0f / baseRange * sqrtf(sqEBDist);  // 200% near base
			checkSpeed *= 2.f;
		}
		const float power = threatMap->GetThreatAt(ePos);
		minSeenThr = std::min(minSeenThr, power);
		float fightPow = 0.f;
		if (sideOn && (checkPower <= power)) {
			fightPow = FightSideAt(ePos, pos, range) * powerMod * hyst;
		}
		if (checkPower + fightPow <= power) {
			continue;
		}
		const AIFloat3& eVel = enemy->GetVel();
		if ((eVel.SqLength2D() >= checkSpeed) && (eVel.dot2D(pos - ePos) < 0)) {
			continue;
		}

		int targetCat;
		float defThreat;
		bool isBuilder;
		const float elevation = map->GetElevationAt(ePos.x, ePos.z);
		const bool IsInWater = cdef->IsPredictInWater(elevation);
		CCircuitDef* edef = enemy->GetCircuitDef();
		if (edef != nullptr) {
			targetCat = edef->GetCategory();
			if (((targetCat & canTargetCat) == 0)
				|| (isAntiStatic && edef->IsMobile())
				|| circuit->GetCircuitDef(edef->GetId())->IsIgnore()
				|| (edef->IsAbleToFly() && !(IsInWater ? cdef->HasSubToAir() : cdef->HasSurfToAir())))  // notAA
			{
				continue;
			}
			if (edef->IsInWater(elevation, ePos.y)) {
				if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater())) {  // notAW
					continue;
				}
			} else {
				if (!(IsInWater ? cdef->HasSubToLand() : cdef->HasSurfToLand())) {  // notAL
					continue;
				}
			}
			if (ePos.y - elevation > weaponRange) {
				continue;
			}
			defThreat = enemy->GetInfluence();
			isBuilder = edef->IsEnemyRoleAny(CCircuitDef::RoleMask::BUILDER | CCircuitDef::RoleMask::COMM);
		} else {
			if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater()) && (ePos.y < -SQUARE_SIZE * 5)) {  // notAW
				continue;
			}
			targetCat = UNKNOWN_CATEGORY;
			defThreat = enemy->GetInfluence();
			isBuilder = false;
		}

		float sqDist = pos.SqDistance2D(ePos);
		if ((minPower + fightPow > power) && (minSqDist > sqDist)) {
			if (enemy->IsInRadarOrLOS()) {
				if (((targetCat & noChaseCat) == 0) && !enemy->IsBeingBuilt()) {
					if (isBuilder) {
						bestTarget = enemy;
						minSqDist = sqDist;
						maxThreat = std::numeric_limits<float>::max();
					} else if (maxThreat <= defThreat) {
						bestTarget = enemy;
//						minSqDist = sqDist;
						maxThreat = defThreat;
					}
//					minPower = power;
				} else if (bestTarget == nullptr) {
					worstTarget = enemy;
				}
			}
			continue;
		}

		if (isEnemyUrgent) {
			urgentPositions.push_back(ePos);
		} else {
			enemyPositions.push_back(ePos);
		}
	}
	if (bestTarget == nullptr) {
		bestTarget = worstTarget;
	}

	const int frame = circuit->GetLastFrame();
	if ((bestTarget == nullptr) && (minSeenThr < std::numeric_limits<float>::max()) && (frame >= lookLogAt)) {
		lookLogAt = frame + FRAMES_PER_SEC * 20;
		circuit->LOG("apex: raid-look t=%i %s x%i pow=%.0f minThreat=%.0f on=%i",
				circuit->GetTeamId(), cdef->GetDef()->GetName(), static_cast<int>(units.size()),
				attackPower * powerMod, minSeenThr, sideOn ? 1 : 0);
	}
	if (hadTarget && (bestTarget == nullptr) && !hadE->IsHidden() && hadE->IsInRadarOrLOS() && (frame >= dropLogAt)) {
		dropLogAt = frame + FRAMES_PER_SEC * 5;
		const float thr = threatMap->GetThreatAt(hadE->GetPos());
		const float sidePow = FightSideAt(hadE->GetPos(), pos, range);
		circuit->LOG("apex: raid-drop t=%i %s x%i pow=%.0f side=%.0f threat=%.0f alone=%s together=%s on=%i d=%.0f",
				circuit->GetTeamId(), cdef->GetDef()->GetName(), static_cast<int>(units.size()),
				attackPower * powerMod, sidePow * powerMod, thr,
				(attackPower * powerMod / 0.75f > thr) ? "win" : "lose",
				((attackPower + sidePow) * powerMod / 0.75f > thr) ? "win" : "lose", sideOn ? 1 : 0,
				pos.distance2D(hadE->GetPos()));
	}

	if (bestTarget != nullptr) {
		SetTarget(bestTarget);
		return true;
	}

	return !urgentPositions.empty() || !enemyPositions.empty();
	// Return: target, startPos=leader->pos, urgentPositions and enemyPositions
}

void CRaidTask::StockApplyTargetPath(const CQueryPathMulti* query)
{
	pPath = query->GetPathInfo();

	if (!pPath->posPath.empty()) {
		position = pPath->posPath.back();
		ActivePath();
	} else {
		StockFallbackRaid();
	}
}

void CRaidTask::StockFallbackRaid()
{
	CCircuitAI* circuit = manager->GetCircuit();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	CThreatMap* threatMap = circuit->GetThreatMap();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	const AIFloat3& threatPos = ((leader->GetTravelAct() != nullptr) && leader->GetTravelAct()->IsActive()) ? position : pos;
	const float side = (!leader->GetCircuitDef()->IsAbleToFly()
			&& (circuit->GetFightTunable("apex_raid_side", 0.f, IsStockTask()) > 0.f))
				? FightSideAt(threatPos, pos, std::max(leader->GetUnit()->GetMaxRange(), leader->GetCircuitDef()->GetLosRadius()) + 200.f)
				: 0.f;
	if ((attackPower + side) * powerMod <= threatMap->GetThreatAt(leader, threatPos)) {
		AIFloat3 nextPos = circuit->GetMilitaryManager()->GetScoutPosition(leader);
		if (utils::is_equal_pos(nextPos, pos)) {
			return;
		} else {
			position = nextPos;
		}
	}

	if (!utils::is_valid(position)) {
		float x = rand() % terrainMgr->GetTerrainWidth();
		float z = rand() % terrainMgr->GetTerrainHeight();
		position = AIFloat3(x, circuit->GetMap()->GetElevationAt(x, z), z);
		position = terrainMgr->GetMovePosition(leader->GetArea(), position);
	}

	CPathFinder* pathfinder = circuit->GetPathfinder();
	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathSingleQuery(
			leader, threatMap,
			pos, position, pathfinder->GetSquareSize());
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->StockApplyRaidPath(static_cast<const CQueryPathSingle*>(query));
	});
}

void CRaidTask::StockApplyRaidPath(const CQueryPathSingle* query)
{
	pPath = query->GetPathInfo();

	if (pPath->path.size() > 2) {
//		position = path.back();
		ActivePath();
		return;
	}

	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	for (CCircuitUnit* unit : units) {
		if (unit->GetTravelAct() != nullptr) {
			unit->GetTravelAct()->StateWait();
		}
		TRY_UNIT(circuit, unit,
			unit->CmdFightTo(position, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60);
		)
	}
}

bool CBombTask::StockCanAssignTo(CCircuitUnit* unit) const
{
	if (!unit->GetCircuitDef()->IsRoleBomber() ||
		(unit->GetCircuitDef() != leader->GetCircuitDef()))
	{
		return false;
	}
	const int frame = manager->GetCircuit()->GetLastFrame();
	if (leader->GetPos(frame).SqDistance2D(unit->GetPos(frame)) > SQUARE(1000.f)) {
		return false;
	}
	return true;
}

void CBombTask::StockUpdate()
{
	++updCount;

	/*
	 * Check safety
	 */
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();

	if (State::DISENGAGE == state) {
		if (updCount % 32 == 1) {
			const float maxDist = std::max<float>(lowestRange, circuit->GetPathfinder()->GetSquareSize());
			if (position.SqDistance2D(leader->GetPos(frame)) < SQUARE(maxDist)) {
				state = State::ROAM;
			} else {
				if (IsQueryReady(leader)) {
					FallbackBasePos();
				}
				return;
			}
		} else {
			return;
		}
	}

	/*
	 * Merge tasks if possible
	 */
	ISquadTask* task = GetMergeTask();
	if ((task != nullptr) && task->Merge(this)) {
		units.clear();
		manager->AbortTask(this);
		return;
	}

	/*
	 * Regroup if required
	 */
	bool wasRegroup = (State::REGROUP == state);
	bool mustRegroup = IsMustRegroup();
	if (State::REGROUP == state) {
		if (mustRegroup) {
			CCircuitAI* circuit = manager->GetCircuit();
			int frame = circuit->GetLastFrame() + FRAMES_PER_SEC * 60;
			for (CCircuitUnit* unit : units) {
				if (unit->GetTravelAct() != nullptr) {
					unit->GetTravelAct()->StateWait();
				}
				TRY_UNIT(circuit, unit,
					unit->CmdFightTo(groupPos, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame);
				)
			}
		}
		return;
	}

	bool isExecute = (updCount % 4 == 0);
	if (!isExecute) {
		for (CCircuitUnit* unit : units) {
			isExecute |= unit->IsForceUpdate(frame);
		}
		if (!isExecute) {
			if (wasRegroup && !pPath->posPath.empty()) {
				ActivePath();
			}
			return;
		}
	}

	/*
	 * Update target
	 */
	StockFindTarget();

	const AIFloat3& startPos = leader->GetPos(frame);
	state = State::ROAM;
	if (GetTarget() != nullptr) {
		state = State::ENGAGE;
		Attack(frame, GetTarget()->NotInRadarAndLOS() || (GetTarget()->GetCircuitDef() == nullptr)
			|| !GetTarget()->GetCircuitDef()->IsMobile() || circuit->IsCheating());
		return;
	}

	if (!IsQueryReady(leader)) {
		return;
	}

	if (!utils::is_valid(position)) {
		FallbackBasePos();
		return;
	}

	CPathFinder* pathfinder = circuit->GetPathfinder();
	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathSingleQuery(
			leader, circuit->GetThreatMap(),
			startPos, position, pathfinder->GetSquareSize(), GetHitTest());
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->ApplyTargetPath(static_cast<const CQueryPathSingle*>(query));
	});
}

void CBombTask::StockFindTarget()
{
	// TODO: 1) Bombers should constantly harass undefended targets and not suicide.
	//       2) Fat target getting close to base should gain priority and be attacked by group if high AA threat.
	//       3) Avoid RoleAA targets.
	CCircuitAI* circuit = manager->GetCircuit();
	CThreatMap* threatMap = circuit->GetThreatMap();
	CCircuitDef* cdef = leader->GetCircuitDef();
	const bool isAntiStatic = cdef->IsAttrAntiStat();
	const bool notAW = !cdef->HasSurfToWater();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	const float scale = (cdef->GetMinRange() > 300.0f) ? 4.0f : 1.0f;
	const float maxPower = attackPower * scale * powerMod;
//	const float maxAltitude = cdef->GetAltitude();
	const float speed = cdef->GetSpeed() / 1.75f;
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();
//	const float range = std::max(unit->GetUnit()->GetMaxRange() + threatMap->GetSquareSize(),
//								 cdef->GetLosRadius()) * 2;
	const float sqRange = (GetTarget() != nullptr) ? pos.SqDistance2D(GetTarget()->GetPos()) + 1.f : SQUARE(2000.0f);
	float minHealth = std::numeric_limits<float>::max();

	COOAICallback* callback = circuit->GetCallback();
	const float trueAoe = cdef->GetAoe() + SQUARE_SIZE;
	const float allyAoe = std::min(trueAoe, DEFAULT_SLACK * 2.f);
	std::function<bool (const AIFloat3& pos)> noAllies = [](const AIFloat3& pos) {
		return true;
	};
	if (allyAoe > SQUARE_SIZE * 2) {
		noAllies = [callback, allyAoe](const AIFloat3& pos) {
			return !callback->IsFriendlyUnitsIn(pos, allyAoe);
		};
	}

	SetTarget(nullptr);  // make adequate enemy->GetTasks().size()
	CEnemyInfo* bestTarget = nullptr;
	position = -RgtVector;
	threatMap->SetThreatType(leader);
	const CCircuitAI::EnemyInfos& enemies = circuit->GetEnemyInfos();
	for (auto& kv : enemies) {
		CEnemyInfo* enemy = kv.second;
		if (enemy->IsHidden()) {
			continue;
		}
		const AIFloat3& ePos = enemy->GetPos();
		float power = threatMap->GetThreatAt(ePos)/*- enemy->GetThreat(ROLE_TYPE(BOMBER))*/;
		if ((maxPower <= power) ||
			(notAW && (ePos.y < -SQUARE_SIZE * 5)))
		{
			continue;
		}

		int targetCat;
		float health;
//		float altitude;
		CCircuitDef* edef = enemy->GetCircuitDef();
		if (edef != nullptr) {
			if ((edef->GetSpeed() > speed)
				|| (isAntiStatic && edef->IsMobile())
				|| circuit->GetCircuitDef(edef->GetId())->IsIgnore())
			{
				continue;
			}
			targetCat = edef->GetCategory();
			if ((targetCat & canTargetCat) == 0) {
				continue;
			}
			health = enemy->GetHealth();
//			altitude = edef->GetAltitude();
		} else {
//			targetCat = ~noChaseCat;
//			altitude = 0.f;
			continue;
		}

		if (/*enemy->IsInRadarOrLOS() && */((targetCat & noChaseCat) == 0)
			/*&& (altitude < maxAltitude)*/
			&& noAllies(ePos))
		{
//			float cost = 0.f;
//			auto enemies = circuit->GetCallback()->GetEnemyUnitIdsIn(ePos, trueAoe);
//			for (int enemyId : enemies) {
//				CEnemyInfo* ei = circuit->GetEnemyInfo(enemyId);
//				if (ei == nullptr) {
//					continue;
//				}
//				// FIXME: Finish
//                if (near.getHealth() > damage * (1 - near.distanceTo(e.getPos()) * falloff)) {
//                    metalKilled += 0.33 * near.getMetalCost() * damage * (1 - near.distanceTo(e.getPos()) * falloff) / near.getDef().getHealth();
//                } else {
//                    metalKilled += near.getMetalCost();
//                }
//				cost += ei->GetCost();
//			}
			if (minHealth > health) {
				minHealth = health;
				const float sqDist = pos.SqDistance2D(ePos);
				if (sqDist < sqRange) {
					bestTarget = enemy;
				} else {
					position = ePos;
					bestTarget = nullptr;
				}
			}
		}
	}

	if (bestTarget != nullptr) {
		SetTarget(bestTarget);
		position = bestTarget->GetPos();
	}
	// Return: target, startPos=leader->pos, endPos=position
}

bool CAntiAirTask::StockCanAssignTo(CCircuitUnit* unit) const
{
	if (!unit->GetCircuitDef()->IsRoleAA() ||
		(unit->GetCircuitDef() != leader->GetCircuitDef()))
	{
		return false;
	}
	const int frame = manager->GetCircuit()->GetLastFrame();
	if (leader->GetPos(frame).SqDistance2D(unit->GetPos(frame)) > SQUARE(1000.f)) {
		return false;
	}
	return true;
}

void CAntiAirTask::StockFindTarget()
{
	CCircuitAI* circuit = manager->GetCircuit();
	CMap* map = circuit->GetMap();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	CThreatMap* threatMap = circuit->GetThreatMap();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	SArea* area = leader->GetArea();
	CCircuitDef* cdef = leader->GetCircuitDef();
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();
	const float maxPower = attackPower * powerMod;
//	const CCircuitDef::RoleT role = cdef->GetMainRole();

	CEnemyInfo* bestTarget = nullptr;
	float minSqDist = std::numeric_limits<float>::max();

	threatMap->SetThreatType(leader);
	const CCircuitAI::EnemyInfos& enemies = circuit->GetEnemyInfos();
	for (auto& kv : enemies) {
		CEnemyInfo* enemy = kv.second;
		if (enemy->IsHidden()) {
			continue;
		}

		const AIFloat3& ePos = enemy->GetPos();
		if ((maxPower <= threatMap->GetThreatAt(ePos)/* - enemy->GetThreat(role)*/)
			|| !terrainMgr->CanMoveToPos(area, ePos))
		{
			continue;
		}

		CCircuitDef* edef = enemy->GetCircuitDef();
		if ((edef == nullptr)  // TODO: for edef == nullptr check elevation and speed
			|| ((edef->GetCategory() & canTargetCat) == 0)
			|| ((edef->GetCategory() & noChaseCat) != 0)
			|| circuit->GetCircuitDef(edef->GetId())->IsIgnore())
		{
			continue;
		}
		const float elevation = map->GetElevationAt(ePos.x, ePos.z);
		const bool IsInWater = cdef->IsPredictInWater(elevation);
		if (edef->IsInWater(elevation, ePos.y)) {
			if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater())) {  // notAW
				continue;
			}
		} else if (edef->IsAbleToFly()) {
			if (!(IsInWater ? cdef->HasSubToAir() : cdef->HasSurfToAir())) {  // notAA
				continue;
			}
		} else {
			if (!(IsInWater ? cdef->HasSubToLand() : cdef->HasSurfToLand())) {  // notAL
				continue;
			}
		}

		const float sqDist = pos.SqDistance2D(ePos);
		if (minSqDist > sqDist) {
			minSqDist = sqDist;
			bestTarget = enemy;
		}
	}

	SetTarget(bestTarget);
	if (bestTarget != nullptr) {
		position = GetTarget()->GetPos();
	}
	// Return: target, startPos=leader->pos, endPos=position
}

} // namespace circuit
