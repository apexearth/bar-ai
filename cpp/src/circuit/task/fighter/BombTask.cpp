/*
 * BombTask.cpp
 *
 *  Created on: Jan 6, 2016
 *      Author: rlcevg
 */

#include <algorithm>
#include <cmath>
#include <unordered_map>
#include "task/fighter/BombTask.h"
#include "map/ThreatMap.h"
#include "module/MilitaryManager.h"
#include "setup/SetupManager.h"
#include "terrain/TerrainManager.h"
#include "terrain/path/PathFinder.h"
#include "terrain/path/QueryPathSingle.h"
#include "unit/action/FightAction.h"
#include "unit/action/MoveAction.h"
#include "unit/enemy/EnemyUnit.h"
#include "unit/CircuitUnit.h"
#include "unit/CircuitWDef.h"
#include "CircuitAI.h"
#include "util/Utils.h"

#include "spring/SpringCallback.h"
#include "spring/SpringMap.h"

#include "AISCommands.h"
#include "WeaponDef.h"
#include "Damage.h"
#include "UnitDef.h"
#include "Log.h"

#include <cmath>
#include <string>

namespace circuit {

using namespace springai;

CBombTask::CBombTask(ITaskModule* mgr, float powerMod)
		: ISquadTask(mgr, FightType::BOMB, powerMod)
{
}

CBombTask::~CBombTask()
{
}

bool CBombTask::CanAssignTo(CCircuitUnit* unit) const
{
	if (IsStockTask()) {
		return StockCanAssignTo(unit);
	}
	if (!unit->GetCircuitDef()->IsRoleBomber()) {
		return false;
	}
	// apex: was an exact CircuitDef match, so only the identical unit type could
	// join. Use the speed rule CAttackTask applies to ground instead.
	float speedLeader = leader->GetCircuitDef()->GetSpeed();
	float speedUnit = unit->GetCircuitDef()->GetSpeed();
	if (speedLeader > speedUnit) {
		std::swap(speedLeader, speedUnit);
	}
	if (speedLeader * 1.5f < speedUnit) {
		return false;
	}
	const int frame = manager->GetCircuit()->GetLastFrame();
	// apex: was SQUARE(1000.f); aircraft cross that in seconds.
	if (leader->GetPos(frame).SqDistance2D(unit->GetPos(frame)) > SQUARE(4000.f)) {
		return false;
	}
	return true;
}

void CBombTask::AssignTo(CCircuitUnit* unit)
{
	ISquadTask::AssignTo(unit);

	int squareSize = manager->GetCircuit()->GetPathfinder()->GetSquareSize();
	CCircuitDef* cdef = unit->GetCircuitDef();
	ITravelAction* travelAction;
	if (cdef->IsAttrSiege() && (manager->GetCircuit()->GetTunable("apex_siege_fight", 1.f) > 0.f)) {
		travelAction = new CFightAction(unit, squareSize);
	} else {
		travelAction = new CMoveAction(unit, squareSize);
	}
	unit->PushTravelAct(travelAction);
	travelAction->StateWait();
	unit->SetAllowedToJump(cdef->IsAbleToJump() && cdef->IsAttrJump());
}

// A wave in one ball dies to splash (his 10-11): planes are spaced by twice the
// widest splash radius of the anti-air we have seen, so one burst catches one.
// Under 32 elmos is a direct-hit missile, not splash; none seen, no spacing.
float CBombTask::SplashSpacing(int frame)
{
	if (frame < slotSpacingAt) {
		return slotSpacing;
	}
	slotSpacingAt = frame + FRAMES_PER_SEC * 30;
	float r = 0.f;
	for (const auto& kv : manager->GetCircuit()->GetEnemyInfos()) {
		const CCircuitDef* d = kv.second->GetCircuitDef();
		if ((d != nullptr) && !d->IsAbleToFly() && d->IsRoleAA() && (d->GetAoe() > r)) {
			r = d->GetAoe();
		}
	}
	slotSpacing = (r >= 32.f) ? 2.f * r : 0.f;
	return slotSpacing;
}

// A grid about as deep as it is wide, centred on the path, rows trailing.
void CBombTask::AssignSlots(int frame)
{
	float d = (manager->GetCircuit()->GetTunable("apex_air_form", 1.f) > 0.f) ? SplashSpacing(frame) : 0.f;
	const int n = (int)units.size();
	const int cols = (int)std::ceil(std::sqrt((float)std::max(n, 1)));
	// The grid fits the target cell (his 12-11: with a ton of bombers the formation grew too large). A plane outside
	// the cell drops outside it, and a deep grid arrives in pieces; past that size the splash spacing gives way.
	if ((cols > 1) && (manager->GetCircuit()->GetTunable("apex_air_form_fit", 1.f) > 0.f)) {
		const float fit = 2.f * manager->GetCircuit()->GetTunable("apex_air_cluster_r", 900.f) / (float)(cols - 1);
		if (d > fit) {
			d = fit;
		}
	}
	int i = 0;
	for (CCircuitUnit* u : units) {
		float lat = 0.f, depth = 0.f;
		if ((d > 0.f) && (n > 1)) {
			lat = ((float)(i % cols) - 0.5f * (float)(cols - 1)) * d;
			depth = (float)(i / cols) * d;
		}
		if ((u->GetFormLateral() != lat) || (u->GetFormDepth() != depth)) {
			u->SetFormSlot(lat, -RgtVector, depth);
		}
		++i;
	}
	if ((d > 0.f) && (n > 1) && (frame >= slotLogAt)) {
		slotLogAt = frame + FRAMES_PER_SEC * 30;
		manager->GetCircuit()->LOG("apex: air formation n=%d cols=%d spacing=%.0f", n, cols, d);
	}
}

void CBombTask::RemoveAssignee(CCircuitUnit* unit)
{
	unit->ClearFormSlot();
	ISquadTask::RemoveAssignee(unit);
	issued.erase(unit->GetId());
	aims.erase(unit->GetId());
	dropUntil.erase(unit->GetId());
	dropAt.erase(unit->GetId());
	flyOn.erase(unit->GetId());
	if (units.empty()) {
		manager->AbortTask(this);
	}
}

void CBombTask::Start(CCircuitUnit* unit)
{
	if ((State::REGROUP == state) || (State::ENGAGE == state)) {
		return;
	}
	if (!pPath->posPath.empty()) {
		if (unit->GetTravelAct() != nullptr) {  // null after ClearAct: path unwanted
			unit->GetTravelAct()->SetPath(pPath, lowestSpeed);
		}
	}
}

void CBombTask::Update()
{
	{
		CCircuitAI* ai = manager->GetCircuit();
		const int now = ai->GetLastFrame();
		for (CCircuitUnit* u : units) {
			const int rf = u->GetWeaponReloadFrame();
			if (rf <= now) {
				continue;
			}
			auto seen = dropSeen.find(u->GetId());
			if ((seen != dropSeen.end()) && (seen->second == rf)) {
				continue;
			}
			dropSeen[u->GetId()] = rf;
			auto am = aims.find(u->GetId());
			CEnemyInfo* on = (am != aims.end()) ? ai->GetEnemyInfo(am->second) : GetTarget();
			const ICoreUnit::Id onId = (on != nullptr) ? on->GetId() : -1;
			const int n = ++dropOn[std::make_pair(u->GetId(), onId)];
			const AIFloat3& p = u->GetPos(now);
			ai->LOG("apex: bomb drop t=%i f=%i u=%i def=%s on=%i ondef=%s n=%i at=%.0f,%.0f", ai->GetTeamId(), now, u->GetId(),
					u->GetCircuitDef()->GetDef()->GetName(), onId,
					((on != nullptr) && (on->GetCircuitDef() != nullptr)) ? on->GetCircuitDef()->GetDef()->GetName() : "-", n, p.x, p.z);
		}
	}
	if (IsStockTask()) {
		StockUpdate();
		return;
	}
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

	AssignSlots(frame);

	/*
	 * Regroup if required
	 */
	bool wasRegroup = (State::REGROUP == state);
	bool mustRegroup = !committed && IsMustRegroup();
	if (State::REGROUP == state) {
		if (mustRegroup) {
			issued.clear();
			CCircuitAI* circuit = manager->GetCircuit();
			int frame = circuit->GetLastFrame() + FRAMES_PER_SEC * 60;
			for (CCircuitUnit* unit : units) {
				if (unit->GetTravelAct() != nullptr) {  // null after ClearAct: path unwanted
					unit->GetTravelAct()->StateWait();
				}
				TRY_UNIT(circuit, unit,
					unit->CmdFightTo(groupPos, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame, CCircuitUnit::OrdSrc::REGROUP);
				)
			}
		}
		return;
	}

	bool isExecute = (updCount % 4 == 0);
	if (!isExecute) {
		for (CCircuitUnit* unit : units) {
			isExecute |= unit->IsForceUpdate(frame, CCircuitUnit::Wake::RECONSIDER);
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
	FindTarget();

	const AIFloat3& startPos = leader->GetPos(frame);
	state = State::ROAM;
	if (GetTarget() != nullptr) {
		state = State::ENGAGE;
		commitMoveAt = -1;  // the aims replace the move: the next one is sent at once
		if (spreadable && (units.size() > 1)) {
			AttackSpread(frame);
		} else {
			aims.clear();
			for (CCircuitUnit* u : units) {
				aims[u->GetId()] = GetTarget()->GetId();
			}
			IssueAims(frame);
		}
		return;
	}
	// Any other order replaces the attack, so the next one must be sent.
	issued.clear();

	// A pass on the way is in flight: a new path would turn it off its drop.
	if (EnRouteDrops(frame)) {
		return;
	}

	// A path around the AA from here only turns a committed wave in circles.
	if (committed && utils::is_valid(position)) {
		// by move, not fight: a flier on a fight order turns for and drops on whatever it passes
		if ((commitMoveAt >= 0) && (frame < commitMoveAt + FRAMES_PER_SEC * 5)) {
			return;
		}
		commitMoveAt = frame;
		for (CCircuitUnit* unit : units) {
			if (unit->GetTravelAct() != nullptr) {
				unit->GetTravelAct()->StateWait();
			}
			TRY_UNIT(circuit, unit,
				unit->CmdMoveTo(position, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60, CCircuitUnit::OrdSrc::ENGAGE);
				unit->CmdWantedSpeed(lowestSpeed);
			)
		}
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

// EN-ROUTE DROPS (his 2026-10-12): "drop on the first thing on the way, then keep going, bomb the next
// thing... the ultimate target is the most important." A bomber whose bomb is loaded makes one pass on the
// dearest unarmed structure under the wing's own track to the cell -- no detour -- when the leg from it to
// the cell is long enough to reload: an attack on the GROUND (the engine ends it after one drop because a
// move is queued behind) and the move to the cell. True while a pass is in flight, so the caller leaves
// the path alone.
bool CBombTask::EnRouteDrops(int frame)
{
	CCircuitAI* circuit = manager->GetCircuit();
	// a pass is over once the plane is past its drop point along the heading it was given, or its clock ran out
	bool inFlight = false;
	for (CCircuitUnit* u : units) {
		auto du = dropUntil.find(u->GetId());
		if ((du == dropUntil.end()) || (frame >= du->second)) {
			continue;
		}
		auto da = dropAt.find(u->GetId());
		if (da != dropAt.end()) {
			const AIFloat3 from = u->GetPos(frame) - da->second.first;
			if (from.x * da->second.second.x + from.z * da->second.second.z > 0.f) {
				du->second = frame;
				continue;
			}
		}
		inFlight = true;
	}
	if ((circuit->GetTunable("apex_bomb_enroute", 0.f) <= 0.f) || !utils::is_valid(position)) {
		return inFlight;
	}
	// a path reply landing after the pass is issued would replace it
	if ((frame < nextEnRouteScan) || !IsQueryReady(leader)) {
		return inFlight;
	}
	nextEnRouteScan = frame + FRAMES_PER_SEC;
	CThreatMap* threatMap = circuit->GetThreatMap();
	// the wing's own track: as wide as its formation front, and a bomb's splash either side
	const int cols = (int)std::ceil(std::sqrt((float)std::max((int)units.size(), 1)));
	const float halfW = 0.5f * (float)cols * SplashSpacing(frame) + leader->GetCircuitDef()->GetAoe();
	const AIFloat3 lp = leader->GetPos(frame);
	const float leadThreat = threatMap->GetThreatAt(leader, lp);
	struct Cand { CEnemyInfo* e; AIFloat3 pos; float costM; };
	std::vector<Cand> cands;
	for (auto& kv : circuit->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		CCircuitDef* ed = e->GetCircuitDef();
		if (e->IsHidden() || (ed == nullptr) || ed->IsMobile() || ed->IsAttacker() || (ed->GetCostM() <= 1.f)) {
			continue;
		}
		auto cl = dropClaim.find(e->GetId());
		if ((cl != dropClaim.end()) && (frame < cl->second)) {
			continue;   // a plane of this wing is already on its way to it
		}
		const AIFloat3& ep = e->GetPos();
		if (!utils::is_in_map(ep) || (threatMap->GetThreatAt(leader, ep) > leadThreat)) {
			continue;   // off the AA-routed track's safety
		}
		cands.push_back({e, ep, ed->GetCostM()});
	}
	if (cands.empty()) {
		return inFlight;
	}
	const float speed = std::max(lowestSpeed, 1.f);   // elmos per second
	const int timeout = FRAMES_PER_SEC * 60;
	for (CCircuitUnit* u : units) {
		if (u->Blocker() != nullptr) {
			continue;
		}
		const int rl = u->GetCircuitDef()->GetReloadTime();   // frames
		if ((rl <= 0) || (u->GetWeaponReloadFrame() > frame)) {
			continue;   // the bomb is not loaded
		}
		const AIFloat3 pos = u->GetPos(frame);
		AIFloat3 toT = position - pos;
		toT.y = 0.f;
		const float dist = toT.Length2D();
		const float reloadD = float(rl) / FRAMES_PER_SEC * speed;   // elmos flown while it reloads
		if (dist <= reloadD) {
			continue;   // a drop now would not reload before the cell
		}
		const AIFloat3 dir = toT / dist;
		int bi = -1;
		float bestV = 0.f, bestAlong = 0.f, bestLat = 0.f;
		for (int ci = 0; ci < (int)cands.size(); ++ci) {
			const Cand& c = cands[ci];
			if (c.e == nullptr) {
				continue;
			}
			const AIFloat3 rel = c.pos - pos;
			const float along = rel.x * dir.x + rel.z * dir.z;
			if ((along <= 0.f) || (dist - along < reloadD)) {
				continue;   // behind it, or too near the cell to reload after
			}
			const float lat = std::sqrt(std::max(rel.SqLength2D() - along * along, 0.f));
			if ((lat > halfW) || (lat > along)) {
				continue;   // off the track, or a turn rather than a pass
			}
			if (c.costM > bestV) {
				bestV = c.costM;
				bi = ci;
				bestAlong = along;
				bestLat = lat;
			}
		}
		if (bi < 0) {
			continue;
		}
		CEnemyInfo* best = cands[bi].e;
		cands[bi].e = nullptr;
		const int passF = int(bestAlong / speed * FRAMES_PER_SEC);
		if (u->GetTravelAct() != nullptr) {
			u->GetTravelAct()->StateWait();
		}
		TRY_UNIT(circuit, u,
			u->CmdAttackGround(cands[bi].pos, 0, frame + timeout);
			u->CmdMoveTo(position, UNIT_COMMAND_OPTION_SHIFT_KEY, frame + timeout);
		)
		dropUntil[u->GetId()] = frame + 2 * passF + 2 * FRAMES_PER_SEC;   // past the drop point ends it sooner
		dropAt[u->GetId()] = std::make_pair(cands[bi].pos, dir);
		dropClaim[best->GetId()] = frame + 2 * passF + 2 * FRAMES_PER_SEC;
		inFlight = true;
		++nEnRoute;
		if (frame >= enRouteLogAt) {
			enRouteLogAt = frame + FRAMES_PER_SEC * 10;
			circuit->LOG("apex: bomb enroute t=%i %s -> %s cost=%.0f along=%.0f lat=%.0f halfW=%.0f toCell=%.0f reloadD=%.0f n=%i",
					circuit->GetTeamId(), u->GetCircuitDef()->GetDef()->GetName(),
					best->GetCircuitDef()->GetDef()->GetName(), bestV, bestAlong, bestLat, halfW,
					dist, reloadD, nEnRoute);
		}
	}
	return inFlight;
}

void CBombTask::OnUnitIdle(CCircuitUnit* unit)
{
	ISquadTask::OnUnitIdle(unit);
	issued.erase(unit->GetId());
	if (units.empty()) {
		return;
	}

	CCircuitAI* circuit = manager->GetCircuit();
	const float maxDist = std::max<float>(lowestRange, circuit->GetPathfinder()->GetSquareSize());
	if (position.SqDistance2D(leader->GetPos(circuit->GetLastFrame())) < SQUARE(maxDist)) {
		position = RoamPos(leader);
	}

	if (units.find(unit) != units.end()) {
		Start(unit);  // NOTE: Not sure if it has effect
	}
}

void CBombTask::OnUnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker)
{
	if (committed && !spent) {
		return;
	}
	// Do not retreat if bomber is close to target
	if (GetTarget() == nullptr) {
		ISquadTask::OnUnitDamaged(unit, attacker);
	} else {
		const AIFloat3& pos = unit->GetPos(manager->GetCircuit()->GetLastFrame());
		if (pos.SqDistance2D(GetTarget()->GetPos()) > SQUARE(unit->GetCircuitDef()->GetLosRadius())) {
			ISquadTask::OnUnitDamaged(unit, attacker);
		}
	}
}

// WHAT ONE POINT OF BUILD POWER IS WORTH PER SECOND, measured from the game's
// own unit tree (mean metal cost per unit of build time) rather than assumed,
// so the bomb score can price a nano farm or a constructor in metal like it
// prices a generator. Game-wide and constant, so it is computed once.
static float BuildMetalRate(CCircuitAI* circuit)
{
	static float rate = -1.f;
	if (rate < 0.f) {
		float sum = 0.f;
		int n = 0;
		for (CCircuitDef& cd : circuit->GetCircuitDefs()) {
			const float bt = cd.GetBuildTime();
			if ((bt > 1.f) && (cd.GetCostM() > 1.f)) {
				sum += cd.GetCostM() / bt;
				++n;
			}
		}
		rate = (n > 0) ? (sum / n) : 0.f;
		circuit->LOG("apex: bomb build-power rate %.4f metal per bp-second over %i defs", rate, n);
	}
	return rate;
}

static float SqDistToSegment2D(const AIFloat3& p, const AIFloat3& a, const AIFloat3& b)
{
	const float dx = b.x - a.x, dz = b.z - a.z;
	const float len2 = dx * dx + dz * dz;
	const float t = (len2 > 1.f)
			? utils::clamp(((p.x - a.x) * dx + (p.z - a.z) * dz) / len2, 0.f, 1.f) : 0.f;
	const float ex = a.x + dx * t - p.x, ez = a.z + dz * t - p.z;
	return ex * ex + ez * ez;
}

static float PassDamage(CCircuitDef* bdef, CCircuitDef* edef);

void CBombTask::FindTarget()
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
	// apex: a released wave hunts inside the STRIKE FOCUS only -- the cell of
	// enemy economy the script chose, published on the team blackboard as
	// strike_x/z/r/p (no new binding, so an older DLL simply ignores it) --
	// and the AA it will accept is judged against the whole mass: one plane's
	// power vetoed every target under a single flak, so a wave of ninety found
	// nothing. Home defence (ANTI_STAT off) is not the strike.
	const int myTeam = circuit->GetTeamId();
	float focusR = circuit->ReadTeamValue(myTeam, "strike_r", 0.f);
	AIFloat3 focusPos(circuit->ReadTeamValue(myTeam, "strike_x", -1.f), 0.f,
			circuit->ReadTeamValue(myTeam, "strike_z", -1.f));
	// A committed run keeps its cell after the script calls the strike off.
	if (committed) {
		focusR = commitR;
		focusPos = commitPos;
	}
	// apex_gather: only a task launched with the strike (committed within its admit window) is the wave
	bool inWave = true;
	if (!committed && static_cast<CMilitaryManager*>(manager)->IsJoinGate(IsStockTask())) {
		const float sf = circuit->ReadTeamValue(myTeam, "strike_f", -1.f);
		const int c = GetJoinCommitFrame();
		inWave = (sf < 0.f) || ((c >= (int)sf) && (c <= (int)sf + FRAMES_PER_SEC * 10));
	}
	const bool focused = (focusR > 0.f) && isAntiStatic && !spent && inWave;
	const float focusPower = focused ? circuit->ReadTeamValue(myTeam, "strike_p", 0.f) : 0.f;
	// the script chose a cell of their ground army (nnair.as NaArmyCands, apex_air_army_cells): its units are the target
	const bool armyCell = focused && (circuit->ReadTeamValue(myTeam, "strike_army", 0.f) > 0.5f);
	const float maxPower = focused
			? std::max(attackPower * scale * powerMod, focusPower)
			: attackPower * scale * powerMod;
	if (focused && !committed) {
		CheckCommit(pos, focusPos, focusR);
	}
	const float sqFocusR = SQUARE(focusR);
	static bool focusLogged = false;
	if (focused && !focusLogged) {
		focusLogged = true;
		circuit->LOG("apex: bomb focus at %.0f,%.0f r=%.0f power=%.1f", focusPos.x, focusPos.z, focusR, focusPower);
	}
	// apex: OVER the cell the wave is committed -- the AA is paid on the way
	// out whether it drops or not, so nothing inside the cell is vetoed on
	// threat; the veto still shapes the approach.
	const bool overFocus = focused && (pos.SqDistance2D(focusPos) <= sqFocusR);
	int nHidden = 0, nPower = 0, nMobile = 0, nCat = 0, nSeen = 0;
	int nNoDef = 0, nChase = 0, nAlly = 0, nRoute = 0, nCell = 0;
	float worstPower = 0.f;
//	const float maxAltitude = cdef->GetAltitude();
	const float speed = cdef->GetSpeed() / 1.75f;
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();
//	const float range = std::max(unit->GetUnit()->GetMaxRange() + threatMap->GetSquareSize(),
//								 cdef->GetLosRadius()) * 2;
	const float sqRange = (GetTarget() != nullptr) ? pos.SqDistance2D(GetTarget()->GetPos()) + 1.f : SQUARE(2000.0f);
	float minHealth = std::numeric_limits<float>::max();
	float bestScore = 0.f;
	float bestValue = 0.f;
	bool bestOnRoute = false;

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

	// What a dead building costs them: its metal, the stream it made, the build
	// power it was (see the candidate loop below for each term's reasoning).
	const float ecoH = circuit->GetTunable("apex_bomb_eco_h", 300.f);
	auto valueOf = [&](CEnemyInfo* e, CCircuitDef* ed, float hp) {
		float v = ed->GetCostM();
		v += ed->GetMakeE() * (ecoH / 70.f);
		v += (ed->GetMakeM() + ed->GetConvertCapacity() * ed->GetConvertRatio()) * ecoH;
		v += ed->GetBuildSpeed() * BuildMetalRate(circuit) * ecoH;
		if (e->IsBeingBuilt()) {
			v *= hp / std::max(ed->GetHealth(), 1.f);
		}
		return v;
	};
	// THE BLAST, NOT THE BUILDING (apexearth 2026-10-07: wind, converters, a
	// fusion, an afus -- "look for bigger prizes"). A bomb kills everything
	// packed under it, and farms are packed, so one wind priced alone read as
	// too small to bomb while twenty under one salvo are the best target on
	// the map. Every visible enemy building is filed once, by the share of it
	// one salvo destroys, in cells the size of the blast; a candidate adds the
	// neighbours within the blast of it.
	const float blastR = std::max(trueAoe, float(SQUARE_SIZE * 4));
	struct BlastHit { CEnemyInfo* e; AIFloat3 pos; float val; };
	std::unordered_map<long long, std::vector<BlastHit>> blast;
	auto cellOf = [blastR](const AIFloat3& p, int dx, int dz) {
		return ((long long)(int(p.x / blastR) + dx) << 32) ^ (unsigned int)(int(p.z / blastR) + dz);
	};
	for (auto& kv : circuit->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		CCircuitDef* ed = e->GetCircuitDef();
		if (e->IsHidden() || (ed == nullptr) || ed->IsMobile()) {
			continue;
		}
		const float hp = std::max(e->GetHealth(), 1.f);
		const float kill = std::min(1.f, PassDamage(cdef, ed) / hp);
		const float v = valueOf(e, ed, hp) * kill;
		if (v > 0.f) {
			blast[cellOf(e->GetPos(), 0, 0)].push_back({e, e->GetPos(), v});
		}
	}
	auto blastAround = [&](const AIFloat3& p, CEnemyInfo* self) {
		float sum = 0.f;
		const float sq = blastR * blastR;
		for (int dz = -1; dz <= 1; ++dz) {
			for (int dx = -1; dx <= 1; ++dx) {
				auto it = blast.find(cellOf(p, dx, dz));
				if (it == blast.end()) {
					continue;
				}
				for (const BlastHit& h : it->second) {
					if ((h.e != self) && (h.pos.SqDistance2D(p) <= sq)) {
						sum += h.val;
					}
				}
			}
		}
		return sum;
	};

	CEnemyInfo* curTarget = GetTarget();  // exempt from the revisit discount below
	SetTarget(nullptr);  // make adequate enemy->GetTasks().size()
	CEnemyInfo* bestTarget = nullptr;
	position = -RgtVector;
	struct Cand {
		CEnemyInfo* enemy;
		AIFloat3 pos;
		float raw, score, value, health, sqDist;
	};
	std::vector<Cand> routeCands;
	std::vector<Cand> allCands;
	Cand curCand{nullptr, AIFloat3(), 0.f, 0.f, 0.f, 0.f, 0.f};
	bool hasCur = false;
	spreadCands.clear();
	spreadable = focused;
	float bestCellRaw = 0.f;
	auto consider = [&](const Cand& c, bool onRoute) {
		if (c.score > bestScore) {
			bestScore = c.score;
			bestValue = c.value;
			bestOnRoute = onRoute;
			minHealth = c.health;
			if (c.sqDist < sqRange) {
				bestTarget = c.enemy;
			} else {
				position = c.pos;
				bestTarget = nullptr;
			}
		}
	};
	threatMap->SetThreatType(leader);
	const CCircuitAI::EnemyInfos& enemies = circuit->GetEnemyInfos();
	for (auto& kv : enemies) {
		CEnemyInfo* enemy = kv.second;
		const AIFloat3& ePos = enemy->GetPos();
		// Judged after the loop against the cell's best: a wave flew over a
		// fusion on its way in and never looked at it (apexearth).
		const bool onRoute = focused && (ePos.SqDistance2D(focusPos) > sqFocusR);
		if (enemy->IsHidden()) {
			++nHidden;
			continue;
		}
		float power = threatMap->GetThreatAt(ePos)/*- enemy->GetThreat(ROLE_TYPE(BOMBER))*/;
		if (focused) {
			++nSeen;
			if (power > worstPower) worstPower = power;
		}
		if ((!overFocus && !committed && (maxPower <= power)) ||
			(notAW && (ePos.y < -SQUARE_SIZE * 5)))
		{
			++nPower;
			continue;
		}

		int targetCat;
		float health;
//		float altitude;
		CCircuitDef* edef = enemy->GetCircuitDef();
		if (edef != nullptr) {
			// apex: ANTI_STAT skipped every mobile enemy, which excluded
			// constructors -- the highest-value target for an eco raid. Builders
			// and commanders stay eligible; other mobiles are still skipped --
			// EXCEPT the Behemoth class: a heavy-role mobile above
			// apex_bomb_fat_mobile metal is a walking reactor, and bombers are
			// one of its three direct counters (apexearth). The value-per-HP
			// scoring then ranks it against static eco on its own merits.
			const bool fatMobile = edef->IsRoleHeavy()
					&& (edef->GetCostM() >= circuit->GetTunable("apex_bomb_fat_mobile", 4000.f));
			const bool inArmyCell = armyCell && (ePos.SqDistance2D(focusPos) <= sqFocusR);
			const bool skipMobile = isAntiStatic && edef->IsMobile() && !inArmyCell
					&& !edef->IsRoleBuilder() && !edef->IsRoleComm() && !fatMobile;
			if ((edef->GetSpeed() > speed)
				|| skipMobile
				|| circuit->GetCircuitDef(edef->GetId())->IsIgnore())
			{
				++nMobile;
				continue;
			}
			targetCat = edef->GetCategory();
			if ((targetCat & canTargetCat) == 0) {
				++nCat;
				continue;
			}
			// apex: a building on a shallow seabed is under water above y=-40 too (his 10-22: air on an
			// underwater mex); the engine's own test, as AttackTask and RaidTask use
			if (notAW && edef->IsInWater(circuit->GetMap()->GetElevationAt(ePos.x, ePos.z), ePos.y)) {
				++nPower;
				continue;
			}
			health = enemy->GetHealth();
//			altitude = edef->GetAltitude();
		} else {
//			targetCat = ~noChaseCat;
//			altitude = 0.f;
			++nNoDef;
			continue;
		}

		if ((targetCat & noChaseCat) != 0) {
			++nChase;
		} else if (!noAllies(ePos)) {
			++nAlly;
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
			// VALUE, NOT SOFTNESS. Stock picks the lowest-HEALTH target, which is
			// why bombers cross the map for a metal extractor and then die to AA
			// on the way home. apexearth: "we are not focusing on attacking the
			// enemy home base with the air. We don't wanna attack a lot of the
			// small mex emplacements and because we're air we fly a huge arc
			// after hitting a low-value target and usually die to AA."
			//
			// Score = metal per hitpoint, discounted by distance, so a lab or a
			// reactor beats an extractor and a near target beats a far one of
			// equal worth. The floor stops a bomber committing to anything under
			// apex_bomb_min_value metal while something better exists.
			float value = (edef != nullptr) ? valueOf(enemy, edef, health) : 0.f;
			// apex: KILLING ENERGY IS WORTH MORE THAN THE BUILDING (apexearth
			// 2026-08-29: "Killing energy economy is even better than
			// metal"). A dead generator costs them its metal PLUS the stream
			// it was making, capitalized over apex_bomb_eco_h seconds at the
			// game's ~70:1 conversion -- a fusion's +1000 E/s adds ~4,300 to
			// its price at the 300s default, doubling it against any tower of
			// equal armor. Derived from the def's own make rate; no class
			// list.
			// THE OTHER TWO WAYS A BUILDING FEEDS THEM, in the same
			// currency (apexearth: "find where the enemy converters, build
			// power, energy production is and bomb that"). A T1 converter
			// costs ONE metal, so cost alone priced their whole conversion
			// farm at nothing. Build power is a metal rate too.
			// A NANOFRAME IS NOT THE BUILDING. GetCostM prices the finished
			// def, and a frame's low health then made it the best-looking
			// target on the map -- apexearth, watching a raid: "we bombed the
			// one being built which doesn't explode when killed!" Worth only
			// the invested share: approximate by health fraction of the def's
			// full health, which also kills the low-health score inflation
			// (value and health shrink together). The finished AFUS beside it
			// keeps its full price and its death blast.
			value += blastAround(ePos, enemy);
			const float sqDist = pos.SqDistance2D(ePos);
			const float minValue = circuit->GetTunable("apex_bomb_min_value", 200.f);
			const float distScale = circuit->GetTunable("apex_bomb_dist_scale", 4000.f);
			const float dist = math::sqrt(sqDist);
			float raw = value / std::max(health, 1.f);
			if (value < minValue) {
				raw *= 0.1f;   // still allowed, but only if nothing else offers
			}
			// apex: a sighting fades over the horizon the memory keeps it (apex_ghost_stale_min): we hear of a death
			// only inside our sight, so an old ghost may be a crater (10-27: 60 of 1,513 commits went at a dead one)
			if (enemy->NotInRadarAndLOS() && (enemy->GetSeenFrame() >= 0)) {
				const float staleS = circuit->GetTunable("apex_ghost_stale_min", 15.f) * 60.f;
				const float ageS = float(circuit->GetLastFrame() - enemy->GetSeenFrame()) / float(FRAMES_PER_SEC);
				if (staleS > 1.f) {
					raw *= std::max(0.f, 1.f - ageS / staleS);
				}
			}
			// apex: A MOVING TARGET UNDER THE ORDER LAG (his 10-31): by the time the order lands and the wing
			// arrives it may have walked speed x (lag + flight); weighed by the bomb's splash against that walk
			if (edef->IsMobile() && (circuit->GetTunable("apex_bomb_lag", 1.f) > 0.f)
				&& (circuit->GetOrderLagSec() > CCircuitAI::ORDER_LAG_REAL_S)) {
				const float aoe = std::max(cdef->GetAoe(), 16.f);
				const float walk = edef->GetSpeed() * (circuit->GetOrderLagSec() + dist / std::max(cdef->GetSpeed(), 1.f));
				raw *= aoe / (aoe + walk);
			}
			// TARGET VARIANCE (apexearth: "our air tends to repeatedly try
			// bombing the same thing"). A target another squad committed to
			// within apex_bomb_revisit_s is discounted, fading back to full
			// score linearly -- it is still alive, so the last run failed, and
			// the AA that beat it is still there. The task's OWN target is
			// exempt: a run in progress must never swerve off its own note.
			if (enemy != curTarget) {
				const int lastF = circuit->GetMilitaryManager()->LastBombFrame(kv.first);
				if (lastF >= 0) {
					const float revisitS = circuit->GetTunable("apex_bomb_revisit_s", 90.f);
					const float sinceS = float(circuit->GetLastFrame() - lastF) / float(FRAMES_PER_SEC);
					if ((revisitS > 1.f) && (sinceS < revisitS)) {
						const float disc = circuit->GetTunable("apex_bomb_revisit_disc", 0.2f);
						raw *= disc + (1.f - disc) * (sinceS / revisitS);
					}
				}
			}
			const Cand c{enemy, ePos, raw, raw / (1.f + dist / distScale), value, health, sqDist};
			if (enemy == curTarget) {
				curCand = c;
				hasCur = true;
			}
			if (focused && (value >= minValue)) {
				allCands.push_back(c);
			}
			if (onRoute) {
				++nRoute;
				if (value >= minValue) {
					routeCands.push_back(c);
				}
				continue;
			}
			++nCell;
			bestCellRaw = std::max(bestCellRaw, raw);
			consider(c, false);
		}
	}

	// ON THE WAY: off the cell, a target is taken only if it is worth at least
	// the best the cell offers on its own merits -- the detour is then pure
	// gain -- and it lies within sight of the route the wave actually flies
	// (the threat-routed path, not the straight line).
	if (!routeCands.empty()) {
		const float sqReach = SQUARE(cdef->GetLosRadius());
		const F3Vec& path = pPath->posPath;
		size_t from = 0;
		float sqNear = std::numeric_limits<float>::max();
		for (size_t i = 0; i < path.size(); ++i) {
			const float d = pos.SqDistance2D(path[i]);
			if (d < sqNear) {
				sqNear = d;
				from = i;
			}
		}
		for (const Cand& c : routeCands) {
			if (c.raw < bestCellRaw) {
				continue;
			}
			bool onPath = (c.sqDist <= sqReach);
			for (size_t i = from; !onPath && (i + 1 < path.size()); ++i) {
				onPath = (SqDistToSegment2D(c.pos, path[i], path[i + 1]) <= sqReach);
			}
			if (onPath) {
				consider(c, true);
			}
		}
	}

	// A target on a run is kept while it lives: a new one mid-approach sends
	// the planes round a full arc (apexearth).
	if (hasCur && (bestTarget != curTarget)) {
		bestTarget = curTarget;
		position = curCand.pos;
		bestValue = curCand.value;
		bestOnRoute = false;
	}

	// the script's next cell for this wave (update.as WaveNext): what is left of it flies on to that one
	const AIFloat3 nextPos(circuit->ReadTeamValue(myTeam, "strike_nx", -1.f), 0.f,
			circuit->ReadTeamValue(myTeam, "strike_nz", -1.f));
	if (committed && overFocus && (bestTarget == nullptr) && !utils::is_valid(position)
		&& (nextPos.x >= 0.f) && (nextPos.SqDistance2D(focusPos) > sqFocusR))
	{
		commitPos = nextPos;
		position = nextPos;
		commitMoveAt = -1;
		circuit->LOG("apex: bomb run flies on from %.0f,%.0f to %.0f,%.0f units=%d",
				focusPos.x, focusPos.z, nextPos.x, nextPos.z, (int)units.size());
	} else if (committed && overFocus && (bestTarget == nullptr) && !utils::is_valid(position)) {
		committed = false;
		spent = true;
		circuit->LOG("apex: bomb run spent over %.0f,%.0f units=%d -- nothing left in the cell, home",
				focusPos.x, focusPos.z, (int)units.size());
	} else if (focused && (bestTarget == nullptr) && !utils::is_valid(position)) {
		position = focusPos;   // nothing scored yet: fly to the cell as one and look again there
		static int nextNoTargetLog = 0;
		if (overFocus && (circuit->GetLastFrame() >= nextNoTargetLog)) {
			nextNoTargetLog = circuit->GetLastFrame() + FRAMES_PER_SEC * 5;
			circuit->LOG("apex: bomb no-target over %.0f,%.0f seen=%d hidden=%d power=%d mobile=%d cat=%d nodef=%d chase=%d ally=%d route=%d cell=%d maxPower=%.1f worst=%.1f units=%d",
					focusPos.x, focusPos.z, nSeen, nHidden, nPower, nMobile, nCat, nNoDef, nChase, nAlly, nRoute, nCell,
					maxPower, worstPower, (int)units.size());
		}
	}
	if (bestTarget != nullptr) {
		SetTarget(bestTarget);
		position = bestTarget->GetPos();
		CMilitaryManager* milMgr = circuit->GetMilitaryManager();
		// Fresh commits only: FindTarget re-runs through a sortie, and logging
		// the re-pick of the task's own target would read as fixation.
		if (bestTarget != curTarget) {
			const CCircuitDef* bd = bestTarget->GetCircuitDef();
			// worth= is the priced value, mob= says whether the run went at
			// something that walks: an eco raid reading mob=1 is the doctrine
			// failing, and that cannot be seen from the def name alone.
			circuit->LOG("apex: bomb-commit id=%d def=%s worth=%.0f mob=%d antistat=%d last=%d route=%d",
					bestTarget->GetId(),
					(bd != nullptr) ? bd->GetDef()->GetName() : "?",
					bestValue,
					((bd != nullptr) && bd->IsMobile()) ? 1 : 0,
					isAntiStatic ? 1 : 0,
					milMgr->LastBombFrame(bestTarget->GetId()),
					bestOnRoute ? 1 : 0);
		}
		milMgr->NoteBombTarget(bestTarget->GetId(), circuit->GetLastFrame());
		if (focused) {
			const AIFloat3& bPos = bestTarget->GetPos();
			for (const Cand& c : allCands) {
				if (c.pos.SqDistance2D(bPos) <= sqFocusR) {
					spreadCands.push_back({c.enemy->GetId(), c.pos, c.value, c.health, c.enemy->GetCircuitDef()});
				}
			}
		}
	}
	// Return: target, startPos=leader->pos, endPos=position
}

// One bomber's salvo on one building in one pass. The bombs fall in a line along
// the track, so only the stretch over the footprint plus the splash radius lands.
static float PassDamage(CCircuitDef* bdef, CCircuitDef* edef)
{
	CWeaponDef* cw = bdef->GetWeaponDef();
	if ((cw == nullptr) || (edef == nullptr)) {
		return 0.f;
	}
	WeaponDef* wd = cw->GetDef();
	static std::map<int, std::vector<float>> dmgOf;
	static std::map<int, int> armorOf;
	auto it = dmgOf.find(wd->GetWeaponDefId());
	if (it == dmgOf.end()) {
		Damage* damage = wd->GetDamage();
		it = dmgOf.emplace(wd->GetWeaponDefId(), damage->GetTypes()).first;
		delete damage;
	}
	auto ia = armorOf.find(edef->GetId());
	if (ia == armorOf.end()) {
		ia = armorOf.emplace(edef->GetId(), edef->GetDef()->GetArmorType()).first;
	}
	const std::vector<float>& dm = it->second;
	if (dm.empty()) {
		return 0.f;
	}
	const float perBomb = ((ia->second >= 0) && (ia->second < (int)dm.size())) ? dm[ia->second] : dm[0];
	const int salvo = std::max(1, wd->GetSalvoSize());
	const int shots = salvo * std::max(1, wd->GetProjectilesPerShot());
	const float track = (salvo - 1) * wd->GetSalvoDelay() * bdef->GetSpeed();
	const float width = 0.5f * (edef->GetFootX() + edef->GetFootZ()) * 16.f + cw->GetAoe();
	const float hit = (track > width) ? (width / track) : 1.f;
	return perBomb * shots * hit;
}

// apexearth 2026-09-28: eighty bombers all dropped on one building. Each bomber
// gets its own aim: the primary gets the bombers that kill it after the wave's
// expected losses, the rest go to the neighbours worth the most metal per bomber
// needed, and aims are matched to planes across the approach so the drops land
// on a line instead of in one crater.
void CBombTask::PlanSpread(int frame)
{
	CCircuitAI* circuit = manager->GetCircuit();
	CEnemyInfo* primary = GetTarget();
	CCircuitDef* bdef = leader->GetCircuitDef();
	const int n = (int)units.size();
	const float surv = utils::clamp(circuit->ReadTeamValue(circuit->GetTeamId(), "strike_s", 1.f),
			1.f / n, 1.f);
	struct Aim {
		ICoreUnit::Id id;
		AIFloat3 pos;
		float value, pass, health;
		int need, got;
		CCircuitDef* edef;
	};
	auto sizeAim = [&](Aim& a) {
		a.pass = PassDamage(bdef, a.edef);
		a.need = (a.pass > 0.f) ? std::max(1, (int)std::ceil(a.health / (a.pass * surv))) : n;
	};
	Aim prim{primary->GetId(), primary->GetPos(), 0.f, 0.f, primary->GetHealth(), 0, 0, primary->GetCircuitDef()};
	sizeAim(prim);
	std::vector<Aim> cands;
	for (const SpreadCand& c : spreadCands) {
		if (c.id == prim.id) {
			prim.value = c.value;
			continue;
		}
		Aim a{c.id, c.pos, c.value, 0.f, c.health, 0, 0, c.edef};
		sizeAim(a);
		cands.push_back(a);
	}
	std::sort(cands.begin(), cands.end(), [](const Aim& a, const Aim& b) {
		return a.value / a.need > b.value / b.need;
	});
	std::vector<Aim> plan;
	int left = n;
	prim.got = std::min(prim.need, left);
	left -= prim.got;
	plan.push_back(prim);
	for (Aim& a : cands) {
		if (left <= 0) {
			break;
		}
		if (a.need > left) {
			continue;
		}
		a.got = a.need;
		left -= a.need;
		plan.push_back(a);
	}
	for (size_t i = 0; left > 0; i = (i + 1) % plan.size()) {
		++plan[i].got;
		--left;
	}

	float mx = 0.f, mz = 0.f;
	for (CCircuitUnit* u : units) {
		const AIFloat3& p = u->GetPos(frame);
		mx += p.x;
		mz += p.z;
	}
	float dx = prim.pos.x - mx / n, dz = prim.pos.z - mz / n;
	const float len = std::max(math::sqrt(dx * dx + dz * dz), 1.f);
	dx /= len;
	dz /= len;
	auto lateral = [&](const AIFloat3& p) { return (p.x - prim.pos.x) * -dz + (p.z - prim.pos.z) * dx; };
	std::vector<std::pair<float, size_t>> slots;
	float lo = 0.f, hi = 0.f, deep = 0.f;
	for (size_t i = 0; i < plan.size(); ++i) {
		const float l = lateral(plan[i].pos);
		lo = std::min(lo, l);
		hi = std::max(hi, l);
		deep = std::max(deep, std::fabs((plan[i].pos.x - prim.pos.x) * dx + (plan[i].pos.z - prim.pos.z) * dz));
		for (int k = 0; k < plan[i].got; ++k) {
			slots.push_back({l, i});
		}
	}
	// Planes already flying at a live aim keep it and fill that aim's slots
	// first; only the rest are matched to what the plan still wants.
	std::map<ICoreUnit::Id, ICoreUnit::Id> keep;
	std::map<ICoreUnit::Id, int> kept;
	std::vector<std::pair<float, CCircuitUnit*>> planes;
	for (CCircuitUnit* u : units) {
		auto it = aims.find(u->GetId());
		if ((it != aims.end()) && AimLive(it->second)) {
			keep[u->GetId()] = it->second;
			++kept[it->second];
			continue;
		}
		planes.push_back({lateral(u->GetPos(frame)), u});
	}
	std::sort(slots.begin(), slots.end());
	std::sort(planes.begin(), planes.end());
	std::vector<std::pair<float, size_t>> open;
	for (const auto& s : slots) {
		auto kt = kept.find(plan[s.second].id);
		if ((kt != kept.end()) && (kt->second > 0)) {
			--kt->second;
			continue;
		}
		open.push_back(s);
	}
	aims = keep;
	for (size_t k = 0; k < planes.size(); ++k) {
		aims[planes[k].second->GetId()] = (k < open.size()) ? plan[open[k].second].id : prim.id;
	}

	CMilitaryManager* milMgr = circuit->GetMilitaryManager();
	std::string rest;
	for (size_t i = 0; i < plan.size(); ++i) {
		milMgr->NoteBombTarget(plan[i].id, frame);
		if (i > 0) {
			rest += utils::string_format("%s:%d/%d ",
					(plan[i].edef != nullptr) ? plan[i].edef->GetDef()->GetName() : "?", plan[i].got, plan[i].need);
		}
	}
	circuit->LOG("apex: bomb spread units=%d keep=%d retarget=%d gone=%d aims=%d surv=%.2f bomber=%s primary=%s hp=%.0f pass=%.0f need=%d got=%d width=%.0f depth=%.0f cands=%d rest=%s",
			n, (int)keep.size(), nRetarget, nGone, (int)plan.size(), surv, bdef->GetDef()->GetName(),
			(prim.edef != nullptr) ? prim.edef->GetDef()->GetName() : "?",
			prim.health, prim.pass, prim.need, prim.got, hi - lo, deep, (int)spreadCands.size(), rest.c_str());
}

void CBombTask::AttackSpread(int frame)
{
	// Only a plane without a live aim is planned: a bomber turned off its run
	// flies a full arc to come back round (apexearth). A dead plane does not
	// re-plan either: its loss is already in the allotment.
	bool replan = false;
	for (CCircuitUnit* u : units) {
		auto it = aims.find(u->GetId());
		if ((it == aims.end()) || !AimLive(it->second)) {
			if ((it != aims.end()) && (manager->GetCircuit()->GetEnemyInfo(it->second) != nullptr)) {
				++nGone;
			}
			replan = true;
			break;
		}
	}
	if (replan) {
		PlanSpread(frame);
	}
	IssueAims(frame);
}

// A hidden entry is one whose ground we looked at and found empty, or one that died or is dying: an aim at it is a
// pass over a crater. Null alone (the purge, the ally leader's, 30 s later) kept planes on empty ground that long.
bool CBombTask::AimLive(ICoreUnit::Id id) const
{
	const CEnemyInfo* e = manager->GetCircuit()->GetEnemyInfo(id);
	return (e != nullptr) && !e->IsHidden();
}

void CBombTask::IssueAims(int frame)
{
	CCircuitAI* circuit = manager->GetCircuit();
	const int timeout = FRAMES_PER_SEC * 60;
	for (CCircuitUnit* u : units) {
		if (u->Blocker() != nullptr) {
			continue;
		}
		auto it = aims.find(u->GetId());
		CEnemyInfo* e = ((it != aims.end()) && AimLive(it->second)) ? circuit->GetEnemyInfo(it->second) : nullptr;
		if (e == nullptr) {
			e = GetTarget();
		}
		if ((e == nullptr) || e->IsHidden()) {
			continue;
		}
		// A re-issued attack restarts the run: send one only for a new aim or
		// an order that has run out.
		auto is = issued.find(u->GetId());
		// a new aim nearer than the flight its reload takes cannot be dropped on: turning onto it circles the plane
		// over their guns with an empty bay, so it flies on through for the reload and is aimed when it can drop
		const int rf = u->GetWeaponReloadFrame();
		if ((rf > frame) && ((is == issued.end()) || (is->second.first != e->GetId()))) {
			const AIFloat3& up = u->GetPos(frame);
			const float reloadD = float(rf - frame) / FRAMES_PER_SEC * u->GetCircuitDef()->GetSpeed();
			const float d = up.distance2D(e->GetPos());
			if (d < reloadD) {
				auto fo = flyOn.find(u->GetId());
				if ((fo == flyOn.end()) || (frame >= fo->second)) {
					AIFloat3 to = up;
					if (d > 1.f) {
						to += (e->GetPos() - up) * (reloadD / d);
					}
					to.y = up.y;
					CTerrainManager::CorrectPosition(to);
					if (u->GetTravelAct() != nullptr) {
						u->GetTravelAct()->StateWait();
					}
					TRY_UNIT(circuit, u,
						u->CmdMoveTo(to, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + timeout, CCircuitUnit::OrdSrc::ENGAGE);
					)
					flyOn[u->GetId()] = rf;
					issued.erase(u->GetId());
					++nFlyOn;
					if (frame >= flyOnLogAt) {
						flyOnLogAt = frame + FRAMES_PER_SEC * 10;
						circuit->LOG("apex: bomb fly-on t=%i f=%i u=%i aim=%i d=%.0f reloadD=%.0f reloadS=%.1f n=%i units=%i",
								circuit->GetTeamId(), frame, u->GetId(), e->GetId(), d, reloadD,
								float(rf - frame) / FRAMES_PER_SEC, nFlyOn, (int)units.size());
					}
				}
				continue;
			}
		}
		if (is != issued.end()) {
			if ((is->second.first == e->GetId()) && (frame < is->second.second + timeout)) {
				continue;
			}
			if (is->second.first != e->GetId()) {
				++nRetarget;
			}
		}
		// a building in sight is attacked as a unit, so the engine ends the order when it dies; a ground attack
		// (all a target out of sight allows) runs on over the crater (AirCAI checks targetDied for unit targets only)
		const bool isGround = !e->IsInLOS() && (e->NotInRadarAndLOS() || (e->GetCircuitDef() == nullptr)
				|| !e->GetCircuitDef()->IsMobile() || circuit->IsCheating());
		if (u->GetTravelAct() != nullptr) {
			u->GetTravelAct()->StateWait();
		}
		u->Attack(e, isGround, frame + timeout);
		issued[u->GetId()] = std::make_pair(e->GetId(), frame);
	}
}

// apex: the point of no return -- once the way home crosses more AA than the way
// to the cell, turning back buys nothing, so the wave presses on (docs/doctrine.md).
static float LineThreat(CThreatMap* threatMap, CCircuitUnit* unit, const AIFloat3& a, const AIFloat3& b)
{
	const float w = CTerrainManager::GetTerrainWidth();
	const float h = CTerrainManager::GetTerrainHeight();
	float sum = 0.f;
	for (int i = 1; i <= 6; ++i) {
		AIFloat3 p = a + (b - a) * (float(i) / 6.f);
		p.x = utils::clamp(p.x, 0.f, w - 1.f);
		p.z = utils::clamp(p.z, 0.f, h - 1.f);
		sum += std::max(threatMap->GetThreatAt(unit, p), 0.f);
	}
	return sum;
}

void CBombTask::CheckCommit(const AIFloat3& pos, const AIFloat3& focusPos, float focusR)
{
	if (spent || !utils::is_valid(focusPos)) {
		return;
	}
	CCircuitAI* circuit = manager->GetCircuit();
	CThreatMap* threatMap = circuit->GetThreatMap();
	const AIFloat3& home = circuit->GetSetupManager()->GetBasePos();
	const float back = LineThreat(threatMap, leader, pos, home);
	const float on = LineThreat(threatMap, leader, pos, focusPos);
	if (back > on) {
		committed = true;
		commitPos = focusPos;
		commitR = focusR;
		circuit->LOG("apex: bomb commit -- way home %.1f AA vs way on %.1f, %i planes at %.0f,%.0f pressing on to %.0f,%.0f",
				back, on, (int)units.size(), pos.x, pos.z, focusPos.x, focusPos.z);
	}
}

void CBombTask::ApplyTargetPath(const CQueryPathSingle* query)
{
	pPath = query->GetPathInfo();

	if (!pPath->posPath.empty()) {
		ActivePath(lowestSpeed);
	} else {
		FallbackBasePos();
	}
}

void CBombTask::FallbackBasePos()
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
		this->ApplyBasePos(static_cast<const CQueryPathSingle*>(query));
	});
}

void CBombTask::ApplyBasePos(const CQueryPathSingle* query)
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

void CBombTask::Fallback()
{
	// should never happen
	CCircuitAI* circuit = manager->GetCircuit();
	const int frame = circuit->GetLastFrame();
	for (CCircuitUnit* unit : units) {
		if (unit->GetTravelAct() != nullptr) {  // null after ClearAct: path unwanted
			unit->GetTravelAct()->StateWait();
		}
		TRY_UNIT(circuit, unit,
			unit->CmdFightTo(position, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, frame + FRAMES_PER_SEC * 60, CCircuitUnit::OrdSrc::ENGAGE);
			unit->CmdWantedSpeed(lowestSpeed);
		)
	}
}

} // namespace circuit
