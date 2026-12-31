/*
 * RaidTask.cpp
 *
 *  Created on: Jan 6, 2016
 *      Author: rlcevg
 */

#include <chrono>
#include "task/fighter/RaidTask.h"
#include "map/InfluenceMap.h"
#include "map/ThreatMap.h"
#include "module/MilitaryManager.h"
#include "setup/SetupManager.h"
#include "terrain/TerrainManager.h"
#include "terrain/path/PathFinder.h"
#include "terrain/path/QueryPathSingle.h"
#include "terrain/path/QueryPathMulti.h"
#include "unit/action/MoveAction.h"
#include "unit/action/FightAction.h"
#include "unit/enemy/EnemyUnit.h"
#include "unit/enemy/EnemyManager.h"
#include "unit/CircuitUnit.h"
#include "unit/CircuitWDef.h"
#include "CircuitAI.h"
#include "util/Utils.h"

#include "spring/SpringMap.h"

#include "AISCommands.h"

namespace circuit {

using namespace springai;
using namespace terrain;

CRaidTask::CRaidTask(ITaskModule* mgr, float maxPower, float powerMod)
		: ISquadTask(mgr, FightType::RAID, powerMod)
		, maxPower(maxPower)
{
	CCircuitAI* circuit = manager->GetCircuit();
	float x = rand() % circuit->GetTerrainManager()->GetTerrainWidth();
	float z = rand() % circuit->GetTerrainManager()->GetTerrainHeight();
	position = AIFloat3(x, circuit->GetMap()->GetElevationAt(x, z), z);
}

CRaidTask::~CRaidTask()
{
}

bool CRaidTask::CanAssignTo(CCircuitUnit* unit) const
{
	if (!unit->GetCircuitDef()->IsRoleRaider() ||
		(unit->GetCircuitDef() != leader->GetCircuitDef()))
	{
		return false;
	}
	if (attackPower > maxPower) {
		return false;
	}
	const int frame = manager->GetCircuit()->GetLastFrame();
	if (leader->GetPos(frame).SqDistance2D(unit->GetPos(frame)) > SQUARE(1000.f)) {
		return false;
	}
	return true;
}

void CRaidTask::AssignTo(CCircuitUnit* unit)
{
	ISquadTask::AssignTo(unit);
	CCircuitDef* cdef = unit->GetCircuitDef();
	highestRange = std::max(highestRange, cdef->GetLosRadius());
	highestRange = std::max(highestRange, cdef->GetJumpRange());

	int squareSize = manager->GetCircuit()->GetPathfinder()->GetSquareSize();
	ITravelAction* travelAction;
	if (cdef->IsAttrSiege()) {
		travelAction = new CFightAction(unit, squareSize);
	} else {
		travelAction = new CMoveAction(unit, squareSize);
	}
	unit->PushTravelAct(travelAction);
	travelAction->StateWait();
	unit->SetAllowedToJump(cdef->IsAbleToJump() && cdef->IsAttrJump());
}

void CRaidTask::RemoveAssignee(CCircuitUnit* unit)
{
	unit->ClearFormSlot();
	ISquadTask::RemoveAssignee(unit);
	if (leader == nullptr) {
		manager->AbortTask(this);
	} else {
		highestRange = std::max(highestRange, leader->GetCircuitDef()->GetLosRadius());
		highestRange = std::max(highestRange, leader->GetCircuitDef()->GetJumpRange());
	}
}

void CRaidTask::Start(CCircuitUnit* unit)
{
	if ((State::REGROUP == state) || (State::ENGAGE == state)) {
		return;
	}
	if (!pPath->posPath.empty()) {
		if (unit->GetTravelAct() != nullptr) {
			unit->GetTravelAct()->SetPath(pPath);
		}
	}
}

void CRaidTask::Update()
{
	if (IsStockTask()) {
		StockUpdate();
		return;
	}
	++updCount;
	if (ScriptMoveUpdate()) {
		return;
	}

	/*
	 * Merge tasks if possible
	 */
	// apex: a pack sent to a priced target is not folded into another task's roam.
	ISquadTask* task = (goalR > 0.f) ? nullptr : GetMergeTask();
	if ((task != nullptr) && task->Merge(this)) {
		units.clear();
		manager->AbortTask(this);
		return;
	}

	if (updCount % 8 == 1) {
		AssignFlierSlots(manager->GetCircuit()->GetLastFrame());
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

	if (FocusHold(frame)) {
		noTargetSince = -1;
		state = State::ENGAGE;
		Attack(frame);
		return;
	}

	/*
	 * Update target
	 */
	const auto tFt0 = std::chrono::steady_clock::now();
	const bool isTargetsFound = FindTarget();
	manager->PerfAdd(20, std::chrono::duration_cast<std::chrono::nanoseconds>(std::chrono::steady_clock::now() - tFt0).count());
	if (IsCommitted() && (frame >= nextCommitLog)) {
		nextCommitLog = frame + FRAMES_PER_SEC * 20;
		const AIFloat3& lp = leader->GetPos(frame);
		circuit->LOG("apex: raid-commit t=%i %s x%i at=%.0f,%.0f goal=%.0f,%.0f d=%.0f target=%s kept=%i aaSet=%i",
				circuit->GetTeamId(), leader->GetCircuitDef()->GetDef()->GetName(), static_cast<int>(units.size()),
				lp.x, lp.z, goalPos.x, goalPos.z, lp.distance2D(goalPos),
				(GetTarget() != nullptr) && (GetTarget()->GetCircuitDef() != nullptr)
					? GetTarget()->GetCircuitDef()->GetDef()->GetName() : "-",
				keptN, aaSetN);
	}

	state = State::ROAM;
	// SHOOT WHAT SHOOTS YOU, KEEP FLYING (his 10-12): a committed gunship wing on its way to the economy
	// set-targets the nearest AA in reach -- the move order stands, so it fires going past, not stopping.
	if ((GetTarget() == nullptr) && (frame >= nextAaPick) && leader->GetCircuitDef()->IsAbleToFly() && IsCommitted()) {
		nextAaPick = frame + FRAMES_PER_SEC;
		const AIFloat3& lp = leader->GetPos(frame);
		const float reachSq = SQUARE(leader->GetCircuitDef()->GetMaxRange());
		float best = reachSq;
		CEnemyInfo* aa = nullptr;
		// a gun fixed to the hull bears only on what lies ahead of the flight
		CWeaponDef* gun = leader->GetCircuitDef()->GetWeaponDef();
		const bool isFixed = (gun != nullptr) && !gun->IsTurret();
		AIFloat3 ahead = goalPos - lp;
		ahead.y = 0.f;
		ahead = (ahead.SqLength2D() > 1.f) ? ahead.Normalize2D() : AIFloat3(0.f, 0.f, 0.f);
		for (auto& kv : circuit->GetEnemyInfos()) {
			CEnemyInfo* e = kv.second;
			CCircuitDef* ed = e->GetCircuitDef();
			if (e->IsHidden() || !e->IsInRadarOrLOS() || (ed == nullptr) || !ed->HasSurfToAir()) {
				continue;
			}
			const float d2 = lp.SqDistance2D(e->GetPos());
			if (d2 >= reachSq) {
				continue;
			}
			if (isFixed) {
				const AIFloat3 to = e->GetPos() - lp;
				if (to.x * ahead.x + to.z * ahead.z < 0.7f * std::sqrt(d2)) {
					continue;
				}
			}
			if (e->GetId() == aaPickId) {
				aa = e;
				break;
			}
			if (d2 < best) {
				best = d2;
				aa = e;
			}
		}
		aaPickId = (aa != nullptr) ? aa->GetId() : -1;
		if (aa != nullptr) {
			++aaSetN;
			for (CCircuitUnit* unit : units) {
				TRY_UNIT(circuit, unit,
					unit->CmdSetTarget(aa);
				)
			}
		}
	}
	// apex: DON'T HOVER UNDER THEIR AA (apex_gun_refuse; his 10-23: "either fight or don't"). A committed air wing at
	// its goal that takes no target there for 3 s marks the goal refused; the script recalls it and remembers the
	// cell. Fighting there anyway lost 2,170 m of Brawlers for 440 m on gunship_aa_hidden.
	if (leader->GetCircuitDef()->IsAbleToFly() && IsCommitted() && (GetTarget() == nullptr)
		&& (circuit->GetTunable("apex_gun_refuse", 1.f) > 0.f)
		&& (leader->GetPos(frame).SqDistance2D(goalPos) <= SQUARE(goalR)))
	{
		if (refuseSince < 0) {
			refuseSince = frame;
		} else if (!goalRefused && (frame - refuseSince >= FRAMES_PER_SEC * 3)) {
			goalRefused = true;
			circuit->LOG("apex: raid-refused t=%i %s x%i goal=%.0f,%.0f r=%.0f pow=%.0f",
					circuit->GetTeamId(), leader->GetCircuitDef()->GetDef()->GetName(), static_cast<int>(units.size()),
					goalPos.x, goalPos.z, goalR, attackPower);
		}
	} else {
		refuseSince = -1;
	}
	if (GetTarget() != nullptr) {
		noTargetSince = -1;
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
				const int finishers = BlastFinishers();
				const AIFloat3& tPos = GetTarget()->GetPos();
				if ((finishers >= 0) && (blastLogId != GetTarget()->GetId())) {
					blastLogId = GetTarget()->GetId();
					circuit->LOG("apex: raid-blast t=%i x%i stay=%i target=%s hp=%.0f blastR=%.0f", circuit->GetTeamId(),
							static_cast<int>(units.size()), finishers, GetTarget()->GetCircuitDef()->GetDef()->GetName(),
							EnemyHp(GetTarget()), GetTarget()->GetCircuitDef()->GetBlastRadius());
				}
				int idx = 0;
				for (CCircuitUnit* unit : units) {
					const bool leaves = (finishers >= 0) && (idx++ >= finishers);
					if (unit->Blocker() != nullptr) {
						continue;  // Do not interrupt current action
					}
					if (unit->GetTravelAct() != nullptr) {
						unit->GetTravelAct()->StateWait();
					}
					if (leaves) {
						AIFloat3 out = unit->GetPos(frame) - tPos;
						out.y = 0.f;
						out = (out.SqLength2D() > 1.f) ? out.Normalize2D() : AIFloat3(1.f, 0.f, 0.f);
						AIFloat3 clear = tPos + out * (GetTarget()->GetCircuitDef()->GetBlastRadius() + 100.f);
						CTerrainManager::CorrectPosition(clear);
						TRY_UNIT(circuit, unit,
							unit->CmdMoveTo(clear, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60);
						)
						continue;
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
		FallbackRaid();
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
			// apex_com_fight / apex_gather: a committed pack still paths around the guns and army it loses to
			(IsCommitted() && !cdef->IsAbleToFly() && (circuit->GetFightTunable("apex_com_fight", 0.f, IsStockTask()) <= 0.f)
				&& (circuit->GetFightTunable("apex_gather", 0.f, IsStockTask()) <= 0.f))
				? std::numeric_limits<float>::max()
				: attackPower / circuit->GetMilitaryManager()->GetRangeUnitCountCompensatorScale());
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->ApplyTargetPath(static_cast<const CQueryPathMulti*>(query));
	});
}

void CRaidTask::Stop(bool done)
{
	manager->GetCircuit()->GetMilitaryManager()->ClearScoutPosition(this);
	ISquadTask::Stop(done);
}

void CRaidTask::OnUnitIdle(CCircuitUnit* unit)
{
	ISquadTask::OnUnitIdle(unit);
	if (units.empty() || ScriptMoveActive()) {
		return;
	}

	CCircuitAI* circuit = manager->GetCircuit();
	const float maxDist = std::max<float>(lowestRange, circuit->GetPathfinder()->GetSquareSize());
	if ((goalR <= 0.f) && (position.SqDistance2D(leader->GetPos(circuit->GetLastFrame())) < SQUARE(maxDist))) {
		CTerrainManager* terrainMgr = circuit->GetTerrainManager();
		float x = rand() % terrainMgr->GetTerrainWidth();
		float z = rand() % terrainMgr->GetTerrainHeight();
		position = AIFloat3(x, circuit->GetMap()->GetElevationAt(x, z), z);
		position = terrainMgr->GetMovePosition(leader->GetArea(), position);
	}

	if (units.find(unit) != units.end()) {
		Start(unit);  // NOTE: Not sure if it has effect
	}
}

// A raid sent at a target off our home ground commits (his 2026-10-12, docs/doctrine.md Raids): it goes for the
// economy, takes the damage on the way, and nobody walks home to be repaired.
bool CRaidTask::IsCommitted() const
{
	if (goalR <= 0.f) {
		return false;
	}
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	if (commitAt == frame) {
		return commitVal;
	}
	commitAt = frame;
	commitVal = false;
	// 1: every raid -- the RAID posture puts the main army in raid tasks too, and it lost. 2: only raiders.
	const float mode = circuit->GetFightTunable("apex_raid_commit", 2.f, IsStockTask());
	if (mode <= 0.f) {
		return false;
	}
	// A gunship raid commits too (his 10-12: gunships traded with their defences for nothing).
	if ((mode >= 2.f) && ((leader == nullptr) || !leader->GetCircuitDef()->IsAbleToFly())) {
		for (CCircuitUnit* u : units) {
			if (!u->GetCircuitDef()->IsRoleRaider() && !u->GetCircuitDef()->IsCharger()) {
				return false;
			}
		}
	}
	const float baseRange = circuit->GetMilitaryManager()->GetBaseDefRange();
	commitVal = circuit->GetSetupManager()->GetBasePos().SqDistance2D(goalPos) > SQUARE(baseRange);
	return commitVal;
}

// ...but aircraft still go to the pad: a repaired gunship comes back for the price of the trip.
bool CRaidTask::AllowRetreat(CCircuitUnit* unit)
{
	if (IsCommitted() && !unit->GetCircuitDef()->IsAbleToFly()) {
		++keptN;
		return false;
	}
	return ISquadTask::AllowRetreat(unit);
}

float CRaidTask::FightSideAt(const AIFloat3& ePos, const AIFloat3& pos, float reach) const
{
	if (pos.SqDistance2D(ePos) > SQUARE(RAID_SIDE_R)) {
		return 0.f;
	}
	return manager->GetCircuit()->GetMilitaryManager()->GetRaidSidePowerAt(ePos, reach, this);
}

bool CRaidTask::FindTarget()
{
	CCircuitAI* circuit = manager->GetCircuit();
	const bool committed = IsCommitted();
	const bool flies = leader->GetCircuitDef()->IsAbleToFly();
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
	// THE ARMY ALREADY IN THAT FIGHT FIGHTS WITH US (his 11-01: "if they just committed to that attack, they would
	// have taken everything out"): each group weighed a target against its own power alone, so groups in one fight
	// each read "too strong for me" and walked off together while the enemy rebuilt. Counting everyone within 2,200
	// instead (11-01, 12 pairs) held on 2.4x as often and lost 8 to 6: help that is near is not help that comes.
	const bool sideOn = !flies && (circuit->GetFightTunable("apex_raid_side", 0.f, IsStockTask()) > 0.f);
	const float hyst = hadTarget ? 1.f / 0.75f : 1.f;
	const float maxPower = attackPower * powerMod * hyst;
	const float weaponRange = cdef->GetMaxRange() * 0.9f;
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();
	const float range = std::max(leader->GetUnit()->GetMaxRange(), cdef->GetLosRadius()) + 200.f;
	float minSqDist = SQUARE(range);
	float maxThreat = 0.f;
	float minPower = maxPower;
	const SFire fire = flies ? SquadFire() : SFire();
	const float sqReach = minSqDist;
	const float ourSpeed = std::max(lowestSpeed, 1.f);
	float bestRate = 0.f;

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
	const CCircuitAI::EnemyInfos& enemies = circuit->GetEnemyInfos();
	for (auto& kv : enemies) {
		CEnemyInfo* enemy = kv.second;
		if (enemy->IsHidden() || (enemy->GetTasks().size() > 1)) {
			continue;
		}

		const AIFloat3& ePos = enemy->GetPos();
		if (InKeepOut(ePos)) {
			continue;
		}
		const bool isEnemyUrgent = isDefender && (inflMap->GetAllyDefendInflAt(ePos) > INFL_EPS);
		if (!isEnemyUrgent && !urgentPositions.empty()) {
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
		float fightPow = 0.f;
		if (sideOn && (checkPower <= power)) {
			fightPow = FightSideAt(ePos, pos, range) * powerMod * hyst;
		}
		if (!(committed && !flies) && (checkPower + fightPow <= power)) {
			continue;
		}
		const AIFloat3& eVel = enemy->GetVel();
		if ((eVel.SqLength2D() >= checkSpeed) && (eVel.dot2D(pos - ePos) < 0)) {
			continue;
		}

		int targetCat;
		float defThreat;
		bool isBuilder;
		const float elevation = circuit->GetElevationAt(ePos);
		const bool IsInWater = cdef->IsPredictInWater(elevation);
		CCircuitDef* edef = enemy->GetCircuitDef();
		if (edef != nullptr) {
			targetCat = edef->GetCategory();
			if (((targetCat & canTargetCat) == 0)
				|| (isAntiStatic && edef->IsMobile())
				|| circuit->GetCircuitDef(edef->GetId())->IsIgnore()
				|| (edef->IsAbleToFly() && !cdef->IsAirHunter(IsInWater)))  // notAA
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
			// Committed: the economy only. Their army and their guns are walked past (shot in passing).
			// ...but a commander is worth what he costs to an aircraft, which no D-gun reaches; the threat test above
			// still says whether this wing beats him.
			if (committed && ((edef->IsEnemyRoleAny(CCircuitDef::RoleMask::COMM) && !flies)
				|| (!isBuilder && (edef->IsMobile()
					|| (edef->IsAttacker() && !edef->IsAttrStock())))))
			{
				continue;
			}
		} else {
			if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater()) && (ePos.y < -SQUARE_SIZE * 5)) {  // notAW
				continue;
			}
			targetCat = UNKNOWN_CATEGORY;
			defThreat = enemy->GetInfluence();
			isBuilder = false;
			if (committed && (goalPos.SqDistance2D(ePos) > SQUARE(goalR))) {
				continue;
			}
		}
		// apex: the area test last -- every enemy reached it first, before the
		// threat, speed and category tests that reject most of them.
		if (!terrainMgr->CanMobileReachAt(area, ePos, highestRange)) {
			continue;
		}

		float sqDist = pos.SqDistance2D(ePos);
		// AIRCRAFT TAKE THE MOST METAL A SECOND, the flight and the kill counted: by the nearest, or by whichever was
		// listed last of the strongest, the pick changed as they flew, and 16 gunships passed a lone commander by.
		// What is half dead already takes less time, so the pick holds. On a priced raid all of its ground is in reach.
		if (flies && (edef != nullptr)
			&& ((sqDist < sqReach) || (committed && (goalPos.SqDistance2D(ePos) <= SQUARE(goalR)))))
		{
			const float dps = FireAt(fire, edef);
			if ((dps > 0.f) && enemy->IsInRadarOrLOS() && ((targetCat & noChaseCat) == 0) && !enemy->IsBeingBuilt()) {
				const float killS = EnemyHp(enemy) / dps;
				const float rate = TargetWorth(fire, enemy, killS) / (killS + std::sqrt(sqDist) / ourSpeed);
				if (rate > bestRate) {
					bestRate = rate;
					bestTarget = enemy;
				}
				continue;
			}
		}
		if (bestRate > 0.f) {
			continue;
		}
		if (((committed && !flies) || (minPower + fightPow > power)) && (minSqDist > sqDist)) {
			if (enemy->IsInRadarOrLOS()) {
				if (((targetCat & noChaseCat) == 0) && !enemy->IsBeingBuilt()) {
					if (committed) {
						bestTarget = enemy;   // the nearest piece of economy in reach
						minSqDist = sqDist;
					} else if (isBuilder) {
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

		// apex: with a goal, only what stands at the goal is worth walking to;
		// anything in reach on the way is still fought above.
		if ((goalR > 0.f) && (goalPos.SqDistance2D(ePos) > SQUARE(goalR))) {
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

	// apex: a live target let go -- is it the group alone that could not win there, or the side too?
	const int frame = circuit->GetLastFrame();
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

void CRaidTask::ApplyTargetPath(const CQueryPathMulti* query)
{
	pPath = query->GetPathInfo();

	if (!pPath->posPath.empty()) {
		noTargetSince = -1;
		position = pPath->posPath.back();
		ActivePath();
	} else {
		FallbackRaid();
	}
}

// A raid with nothing it can reach for a minute joins the army instead of
// wandering the map edges: on a narrow isthmus land raiders found no way in
// and trickled into the choke (apexearth 2026-09-26). Amphibious raiders keep
// raiding -- the water is their way round.
bool CRaidTask::GiveUpRaid()
{
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	if (noTargetSince < 0) {
		noTargetSince = frame;
		return false;
	}
	if ((leader == nullptr) || leader->GetCircuitDef()->IsAmphibious() || leader->GetCircuitDef()->IsSurfer()
		|| leader->GetCircuitDef()->IsAbleToFly() || (frame < noTargetSince + FRAMES_PER_SEC * 60))
	{
		return false;
	}
	CMilitaryManager* militaryMgr = circuit->GetMilitaryManager();
	IFighterTask* task = militaryMgr->Enqueue(TaskF::Defend(IFighterTask::FightType::ATTACK,
			std::max(1.f, circuit->GetEnemyManager()->GetPreMaxGroupThreat())));
	if (task == nullptr) {
		return false;
	}
	circuit->LOG("apex: raid-giveup %s x%i -> army pool", leader->GetCircuitDef()->GetDef()->GetName(),
			static_cast<int>(units.size()));
	decltype(units) tmpUnits = units;
	for (CCircuitUnit* unit : tmpUnits) {
		manager->AssignTask(unit, task);
	}
	return true;
}

void CRaidTask::FallbackRaid()
{
	CCircuitAI* circuit = manager->GetCircuit();
	const bool hasGoal = (goalR > 0.f) && !InKeepOut(goalPos);
	if (!hasGoal && GiveUpRaid()) {
		return;
	}
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	CThreatMap* threatMap = circuit->GetThreatMap();
	const AIFloat3& pos = leader->GetPos(circuit->GetLastFrame());
	const AIFloat3& threatPos = ((leader->GetTravelAct() != nullptr) && leader->GetTravelAct()->IsActive()) ? position : pos;
	if (hasGoal) {
		position = terrainMgr->GetMovePosition(leader->GetArea(), goalPos);
	} else if ((attackPower + ((!leader->GetCircuitDef()->IsAbleToFly()
			&& (circuit->GetFightTunable("apex_raid_side", 0.f, IsStockTask()) > 0.f))
				? FightSideAt(threatPos, pos,
						std::max(leader->GetUnit()->GetMaxRange(), leader->GetCircuitDef()->GetLosRadius()) + 200.f)
				: 0.f)) * powerMod
			<= threatMap->GetThreatAt(leader, threatPos)) {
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
	const bool bounded = hasGoal && !leader->GetCircuitDef()->IsAbleToFly() && IsCommitted()
			&& (circuit->GetFightTunable("apex_gather", 0.f, IsStockTask()) > 0.f);
	std::shared_ptr<IPathQuery> query = pathfinder->CreatePathSingleQuery(
			leader, threatMap,
			pos, position, pathfinder->GetSquareSize(), nullptr,
			bounded ? attackPower / circuit->GetMilitaryManager()->GetRangeUnitCountCompensatorScale()
				: std::numeric_limits<float>::max());
	pathQueries[leader] = query;

	pathfinder->RunQuery(circuit->GetScheduler().get(), query, [this](const IPathQuery* query) {
		this->ApplyRaidPath(static_cast<const CQueryPathSingle*>(query));
	});
}

void CRaidTask::ApplyRaidPath(const CQueryPathSingle* query)
{
	pPath = query->GetPathInfo();

	if (pPath->path.size() > 2) {
//		position = path.back();
		blockedSince = -1;
		ActivePath();
		return;
	}

	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	// apex_gather: no way to the goal outside the reach of what beats us -- hold, and after 20 s go home
	if (pPath->path.empty() && (goalR > 0.f) && !leader->GetCircuitDef()->IsAbleToFly() && IsCommitted()
		&& (circuit->GetFightTunable("apex_gather", 0.f, IsStockTask()) > 0.f))
	{
		if (blockedSince < 0) {
			blockedSince = frame;
		}
		if (frame - blockedSince > FRAMES_PER_SEC * 20) {
			const AIFloat3& basePos = circuit->GetSetupManager()->GetBasePos();
			circuit->LOG("apex: raid-blocked t=%i %s x%i goal=%.0f,%.0f -> home", circuit->GetTeamId(),
					leader->GetCircuitDef()->GetDef()->GetName(), static_cast<int>(units.size()), goalPos.x, goalPos.z);
			goalPos = basePos;
			goalR = circuit->GetMilitaryManager()->GetBaseDefRange();
			blockedSince = -1;
		}
		for (CCircuitUnit* unit : units) {
			if (unit->GetTravelAct() != nullptr) {
				unit->GetTravelAct()->StateWait();
			}
		}
		return;
	}
	blockedSince = -1;
	for (CCircuitUnit* unit : units) {
		if (unit->GetTravelAct() != nullptr) {
			unit->GetTravelAct()->StateWait();
		}
		// fliers take their formation slot around the target, not the target itself (his 10-15: gunships
		// re-ordered onto a mex clump there and die to flak)
		const bool flier = unit->GetCircuitDef()->IsAbleToFly();
		TRY_UNIT(circuit, unit,
			if (IsCommitted()) {
				unit->CmdMoveTo(position, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60,
						flier ? CCircuitUnit::OrdSrc::TRAVEL : CCircuitUnit::OrdSrc::OTHER);
			} else {
				unit->CmdFightTo(position, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60,
						flier ? CCircuitUnit::OrdSrc::FWALK : CCircuitUnit::OrdSrc::OTHER);
			}
		)
	}
}

} // namespace circuit
