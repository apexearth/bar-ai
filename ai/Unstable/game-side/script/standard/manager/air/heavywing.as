namespace Air {

//------------------------------------------------------------------------------
// apex-patch (local) 199: TYRANNUS AND DRAGONS ARE ONE WING THE SCRIPT FLIES (user 2026-12-20: "why are tyrannus and dragons
// hovering around our base and not attacking?"; "while building up they don't stay behind the front, but at the front with
// our army"; "they are literally hiding from an attacking army that they can steamroll"; spec docs/superpowers/specs/
// 2026-12-20-apex-heavy-wing-design.md). They were pooled into the ground army's ATTACK task, which weighed the squad
// against the enemy ARMY round the target, dropped it within seconds and fell back home (82 times for t15). Now every
// finished legfort / corcrwh leaves its task, is script-free and is flown from here:
//  - waits at the front with our army (the main ground group when it is at the front, else the hold point of 172/191,
//    else the nearest ally's army, else the front itself; at home with no front), fires at what comes in range;
//  - defends: an enemy ground army round our home, our front or an Apex ally's home (together at least apex_gun_guard_m)
//    is attacked by the whole wing, most expensive unit first, with no strength test;
//  - raids: every 5 s the enemy's building clusters are priced with NaEval's race (both sides shoot), alone or, when this
//    bot has the biggest waiting wing, for all the bots' waiting wings together, and the wing goes when it nets above 0;
//  - a raid that has come near its target is committed by the first plane hurt or under a known gun, and then none turns
//    back: each keeps its target until it is dead, then takes the next most valuable building;
//  - below apex_heavy_wing_hp of its own health a plane flies to the repair spot (the nearest nano turret to home, else home)
//    and is back in the wing above apex_heavy_wing_back; the others fight on.
// apex_heavy_wing 0 = exactly as before 199.
// ACCEPTED: the wing stands within reach of enemy anti-air that comes to the front, and can lose planes there.
// ACCEPTED: anti-air nobody has seen is not priced; a plane given away counts as a loss of the run.
//
// apex-patch (local) 206: THE WING TURNS BACK FROM HEAVY ANTI-AIR (user 2026-12-21: "in some situations it and those near it need to
// turn around from the front as there is too much ground aa, and look for a different spot"; spec docs/superpowers/specs/
// 2026-12-21-apex-hvy-turn-design.md). While the wing waits, or fights at our front or at an ally's home (never at our home, never
// on a raid), the health each plane loses is read every 2 s. When the planes within 900 of each other would die within
// apex_hvy_turn_ttd seconds at the rate of the last 6 s, the planes within 1500 of the middle of the losses fly back out of
// reach, take no attack order for 10 s, and the place is marked hot for apex_hvy_hot_s seconds (radius apex_hvy_hot_r, 8 marks at
// most). A stand point in a mark is moved to another front, an ally's army, or our hold point (else pulled back), and enemy
// units inside a mark are no targets at our front or an ally's home. apex_hvy_turn 0 = exactly as 199.
//------------------------------------------------------------------------------

class HvyU {
	int id = 0;
	int ord = -1000000;      // the frame of its last order
	int ordK = -1;           // what that order was: 0 stand, 1 attack (defence), 2 raid flight, 3 retreat, 4 raid attack; -1 none
	AIFloat3 ordP;           // where that order sent it
	int tgt = -1;            // its target (defence or raid), -1 none
	float hp = 1.f;          // health at the last look
	float hpR = 1.f;         // ...and at the last look of the raid
	bool ret = false;        // flying back for repair
	int retAt = 0;           // the frame it last gained health at the repair spot, or arrived there
	int arrAt = 0;           // the frame it arrived at the repair spot, 0 = still flying there
	float retHp = 0.f;       // the best health seen since
	int noRet = 0;           // no retreat before this frame (a repair that did not come)
	bool raid = false;       // flies the raid in force
	bool had = false;        // has had a raid target
	float over = 0.f;        // seconds over its target with no sight of it
	AIFloat3 tpos;           // where its raid target is
	// apex-patch (local) 206: the turn-back's reading of it
	float hvtD = 0.f;        // the health it lost since the last look (HvyHealth)
	float hvtW0 = 0.f;       // its losses at the last 3 looks, newest first
	float hvtW1 = 0.f;
	float hvtW2 = 0.f;
	bool hvtCnt = false;     // it counted at the last look
	AIFloat3 hvtP;           // where it was then
	float hvtFull = 0.f;     // its def's full health
	int hvtNo = 0;           // no attack order before this frame (it has turned back)
}

array<HvyU@> gHvyU;
int gHvyNextAt = 0;
int gHvyDefA = -2;
int gHvyDefB = -2;
int gHvyBadId = -1;          // a target the engine refused
int gHvyBadAt = -1000000;
int gHvyDefSeenAt = -1000000;   // the last frame a zone held an army (a zone is kept until it has been clear for 5 s)
array<bool> gHvyOwn;         // by unit id: on the roster (O(1) for Held, which every air roster asks)
// the zone defended: its enemy units, most expensive first
array<int> gHvyCId, gHvyCDef;
array<float> gHvyCVal;
array<AIFloat3> gHvyCPos;
// the retreat bar of the two defs as the army table had it, put back when the wing is given up
bool gHvyRetSet = false;
float gHvyRetA = 0.f;
float gHvyRetB = 0.f;
int gHvyLogAt = 0;
string gHvyLogState = "";
int gHvyRetN = 0;
int gHvyRetLogAt = 0;
// the raid
bool gHvyRun = false;
bool gHvyCommit = false;
bool gHvyLet = false;
bool gHvyArr = false;
AIFloat3 gHvyS;
int gHvyLaunchAt = 0;
int gHvyProgAt = 0;
int gHvySent = 0;
int gHvyLost = 0;
float gHvyKilled = 0.f;
array<int> gHvyGhost;
int gHvyCoolAt = 0;          // no new raid before this frame
int gHvyDecideAt = 0;
int gHvyPriceLogAt = 0;
// a start the team's lead posted for this bot
int gHvyPlanAt = -1;
AIFloat3 gHvyPlanP;
int gHvyPostSeen = -1;
// the repair spot
AIFloat3 gHvyRep;
int gHvyRepAt = -1000000;

// apex-patch (local) 206: the hot marks (where the wing was shot down fast), and the losses of planes that died
array<float> gHvtX, gHvtZ, gHvtRr;
array<int> gHvtT, gHvtLg;    // until which frame a mark holds; the frame before which a stand point moved off it is not logged again
array<float> gHvtGx, gHvtGz, gHvtGl;   // a plane that died: where, and what it lost over its last looks
array<int> gHvtGt;           // ...until which frame its loss counts
int gHvtTurnAt = -1000000;   // the last turn
AIFloat3 gHvtLastSpot;       // the middle of the losses of the last turn
int gHvtLastAt = -1000000;
int gHvtNhAt = 0;            // the frame before which a near-home refusal is not logged again

bool HvyOn()
{
	return Builder::gHomeSet && (ai.GetTunable("apex_heavy_wing", TUNE_HEAVY_WING) > 0.f) && !Military::StockQuietAir("air");
}

void HvyResolve()
{
	if (gHvyDefA != -2)
		return;
	gHvyDefA = -1;
	gHvyDefB = -1;
	CCircuitDef@ hvA = ai.GetCircuitDef("legfort");
	CCircuitDef@ hvB = ai.GetCircuitDef("corcrwh");
	if (hvA !is null)
		gHvyDefA = int(hvA.id);
	if (hvB !is null)
		gHvyDefB = int(hvB.id);
}

bool HvyWingDef(int d)
{
	HvyResolve();
	return (d > 0) && ((d == gHvyDefA) || (d == gHvyDefB));
}

void HvyMark(int id, bool on)
{
	if (id < 0)
		return;
	if (id >= int(gHvyOwn.length())) {
		if (!on)
			return;
		gHvyOwn.resize(uint(id + 1024));
	}
	gHvyOwn[uint(id)] = on;
}

// state.as Held: a plane of the wing is on no other roster (nnair, teamair, every, flight, cover, share all read Commanded).
// O(1) by unit id, as the roster is asked for every plane of every air roster.
bool HvyOwns(int id)
{
	return (id >= 0) && (id < int(gHvyOwn.length())) && gHvyOwn[uint(id)];
}

// A unit with a PLAYER task is the human's: never taken, never kept (the convention of Held()).
bool HvyPlayer(CCircuitUnit@ hvC)
{
	IUnitTask@ hvT = hvC.task;
	return (hvT !is null) && (hvT.GetType() == Task::Type::PLAYER);
}

// The retreat bar of the wing's defs: the DLL's own retreat (CIdleTask::OnUnitDamaged) would send a script-free plane home
// below it and fight the script's orders, and the wing retreats by its own rule (HvyHealth). The army table skips these defs
// while the wing is on (army.as); the bar is put back when it is off.
void HvyRetBar(bool hvOn)
{
	if (!hvOn && !gHvyRetSet)
		return;
	HvyResolve();
	CCircuitDef@ hvA = null;
	CCircuitDef@ hvB = null;
	if (gHvyDefA >= 0)
		@hvA = ai.GetCircuitDef(Id(gHvyDefA));
	if (gHvyDefB >= 0)
		@hvB = ai.GetCircuitDef(Id(gHvyDefB));
	if (hvOn) {
		if (!gHvyRetSet) {
			gHvyRetSet = true;
			gHvyRetA = (hvA !is null) ? hvA.GetRetreat() : 0.f;
			gHvyRetB = (hvB !is null) ? hvB.GetRetreat() : 0.f;
		}
		if ((hvA !is null) && (hvA.GetRetreat() > 0.f))
			hvA.SetRetreat(0.f);
		if ((hvB !is null) && (hvB.GetRetreat() > 0.f))
			hvB.SetRetreat(0.f);
	} else if (gHvyRetSet) {
		gHvyRetSet = false;
		if (hvA !is null)
			hvA.SetRetreat(gHvyRetA);
		if (hvB !is null)
			hvB.SetRetreat(gHvyRetB);
	}
}

// The unit enters the roster BEFORE it leaves its task (as RfyTake does): leaving the task can re-elect it at once, and
// HoldsUnit must already answer "held". A plane already in an ATTACK task when first seen is taken out of it the same way.
void HvyTake(CCircuitUnit@ hvC)
{
	HvyU@ hvU = HvyU();
	hvU.id = int(hvC.id);
	hvU.hp = hvC.GetHealthPercent();
	gHvyU.insertLast(hvU);
	HvyMark(hvU.id, true);
	IUnitTask@ hvT = hvC.task;
	if ((hvT !is null) && (hvT.GetType() != Task::Type::IDLE) && (hvT.GetType() != Task::Type::NIL))
		hvT.RemoveUnit(hvC);
	hvC.SetScriptFree(true);
}

// update.as HoldsUnit, first: a finished legfort / corcrwh is the wing's.
bool HvyHolds(CCircuitUnit@ unit)
{
	if ((unit is null) || (unit.circuitDef is null) || !HvyOn() || HvyPlayer(unit))
		return false;
	if (HvyOwns(int(unit.id)))
		return true;
	if (!HvyWingDef(int(unit.circuitDef.id)))
		return false;
	HvyTake(unit);
	return true;
}

// Back to the election. hvStop false: no CmdStop (a plane the player took keeps the player's orders).
void HvyRelease(uint hvK, bool hvStop)
{
	if (hvK >= gHvyU.length())
		return;
	const int hvId = gHvyU[hvK].id;
	CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvId));
	gHvyU.removeAt(hvK);
	HvyMark(hvId, false);
	if (hvC !is null) {
		hvC.SetScriptFree(false);
		if (hvStop)
			hvC.CmdStop();
	}
}

// The switch is off or the stock army has the air: every hold is given back.
void HvyQuiet()
{
	HvyRetBar(false);
	if (gHvyU.length() == 0)
		return;
	for (uint hvI = gHvyU.length(); hvI > 0; --hvI)
		HvyRelease(hvI - 1, true);
	gHvyRun = false;
	gHvyCommit = false;
	gHvyPlanAt = -1;
	gHvyLogState = "";
}

// ---- the turn-back (apex-patch (local) 206) ------------------------------------------------------

bool HvtOn()
{
	return ai.GetTunable("apex_hvy_turn", TUNE_HVY_TURN) > 0.f;
}

// the first live mark that holds the point, else -1
int HvtHotIx(const AIFloat3& in hvtP)
{
	for (uint hvtI = 0; hvtI < gHvtT.length(); ++hvtI) {
		if ((ai.frame < gHvtT[hvtI]) && (hvtP.distance2D(AIFloat3(gHvtX[hvtI], 0.f, gHvtZ[hvtI])) <= gHvtRr[hvtI]))
			return int(hvtI);
	}
	return -1;
}

// a mark holds, and the switch is on
bool HvtAny()
{
	if (gHvtT.length() == 0)
		return false;
	if (!HvtOn())
		return false;
	for (uint hvtI = 0; hvtI < gHvtT.length(); ++hvtI) {
		if (ai.frame < gHvtT[hvtI])
			return true;
	}
	return false;
}

void HvtClear(HvyU@ hvtU)
{
	hvtU.hvtW0 = 0.f;
	hvtU.hvtW1 = 0.f;
	hvtU.hvtW2 = 0.f;
	hvtU.hvtCnt = false;
}

// A plane that counted has died: what it lost over its last 3 looks stays in its group's window for 6 s. Under 10% of its full
// health it leaves none (a plane given away, or killed in one look untouched).
void HvtGhost(HvyU@ hvtU)
{
	const float hvtL = hvtU.hvtW0 + hvtU.hvtW1 + hvtU.hvtW2;
	if ((hvtL <= 0.f) || (hvtL < 0.1f * hvtU.hvtFull))
		return;
	gHvtGx.insertLast(hvtU.hvtP.x);
	gHvtGz.insertLast(hvtU.hvtP.z);
	gHvtGl.insertLast(hvtL);
	gHvtGt.insertLast(ai.frame + 6 * SECOND);
}

// The first point out of every mark, back from the spot toward home in steps of 300, at most 3,000 back; else home.
AIFloat3 HvtPull(const AIFloat3& in hvtSp)
{
	const AIFloat3 hvtH = Builder::gHomePos;
	const float hvtDist = hvtSp.distance2D(hvtH);
	if (hvtDist < 1.f)
		return hvtH;
	const float hvtDx = (hvtH.x - hvtSp.x) / hvtDist;
	const float hvtDz = (hvtH.z - hvtSp.z) / hvtDist;
	for (int hvtS = 300; hvtS <= 3000; hvtS += 300) {
		if (float(hvtS) >= hvtDist)
			break;
		const AIFloat3 hvtQ = hvtSp + AIFloat3(hvtDx, 0.f, hvtDz) * float(hvtS);
		if (OnMap(hvtQ) && (HvtHotIx(hvtQ) < 0))
			return hvtQ;
	}
	return hvtH;
}

// The known enemy anti-air (ground units and buildings that can hit a plane) within 2,500 of the spot: count and metal. For the log.
void HvtAaNear(const AIFloat3& in hvtSp, int& out hvtN, float& out hvtM)
{
	hvtN = 0;
	hvtM = 0.f;
	const int hvtTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int hvtE = 0; hvtE < hvtTotal; ++hvtE) {
		const int hvtD = aiEnemyMgr.GetEnemyUnitDefAt(hvtE);
		if (!Catalog::ValidId(hvtD) || Catalog::gFlyer[hvtD] || (Catalog::gAirT[hvtD] <= 0.01f))
			continue;
		const AIFloat3 hvtEp = aiEnemyMgr.GetEnemyUnitPosAt(hvtE);
		if (!OnMap(hvtEp) || (hvtEp.distance2D(hvtSp) > 2500.f))
			continue;
		++hvtN;
		hvtM += Catalog::gCostM[hvtD];
	}
}

// Every tick (after HvyHealth, once the mode is known). hvtOn: the wing waits, or fights at our front or an ally's home, so the
// losses of its planes count; else the windows are cleared. The group of planes within 900 of a plane that lost health turns when
// its time to die (its remaining health over its loss per second of the last 6 s) is under apex_hvy_turn_ttd; one turn per 10 s.
void HvyTurnStep(bool hvtOn)
{
	for (uint hvtI = gHvtT.length(); hvtI > 0; --hvtI) {   // the marks that have run out
		if (ai.frame >= gHvtT[hvtI - 1]) {
			gHvtX.removeAt(hvtI - 1);
			gHvtZ.removeAt(hvtI - 1);
			gHvtRr.removeAt(hvtI - 1);
			gHvtT.removeAt(hvtI - 1);
			gHvtLg.removeAt(hvtI - 1);
		}
	}
	for (uint hvtG = gHvtGt.length(); hvtG > 0; --hvtG) {   // the losses of dead planes that have run out
		if (ai.frame >= gHvtGt[hvtG - 1]) {
			gHvtGx.removeAt(hvtG - 1);
			gHvtGz.removeAt(hvtG - 1);
			gHvtGl.removeAt(hvtG - 1);
			gHvtGt.removeAt(hvtG - 1);
		}
	}
	// who counts: not on repair, not on the raid; its loss goes into its window of 3 looks
	array<uint> hvtIx;
	array<float> hvtPx, hvtPz, hvtRem, hvtWin;
	for (uint hvtK = 0; hvtK < gHvyU.length(); ++hvtK) {
		HvyU@ hvtU = gHvyU[hvtK];
		if (!hvtOn || hvtU.ret || hvtU.raid) {
			if (hvtOn && hvtU.ret && hvtU.hvtCnt && (hvtU.hvtD > 0.f)) {   // it crossed the retreat bar this look: its loss stays, 6 s
				gHvtGx.insertLast(hvtU.hvtP.x);
				gHvtGz.insertLast(hvtU.hvtP.z);
				gHvtGl.insertLast(hvtU.hvtW0 + hvtU.hvtW1 + hvtU.hvtD);
				gHvtGt.insertLast(ai.frame + 6 * SECOND);
			}
			HvtClear(hvtU);
			continue;
		}
		CCircuitUnit@ hvtC = ai.GetTeamUnit(Id(hvtU.id));
		if ((hvtC is null) || (hvtC.circuitDef is null)) {
			HvtClear(hvtU);
			continue;
		}
		const AIFloat3 hvtPos = hvtC.GetPos(ai.frame);
		if (!OnMap(hvtPos)) {
			HvtClear(hvtU);
			continue;
		}
		hvtU.hvtW2 = hvtU.hvtW1;
		hvtU.hvtW1 = hvtU.hvtW0;
		hvtU.hvtW0 = hvtU.hvtD;
		hvtU.hvtCnt = true;
		hvtU.hvtP = hvtPos;
		hvtU.hvtFull = Catalog::gHealth[int(hvtC.circuitDef.id)];
		hvtIx.insertLast(hvtK);
		hvtPx.insertLast(hvtPos.x);
		hvtPz.insertLast(hvtPos.z);
		hvtRem.insertLast(hvtU.hp * hvtU.hvtFull);
		hvtWin.insertLast(hvtU.hvtW0 + hvtU.hvtW1 + hvtU.hvtW2);
	}
	if (!hvtOn || (ai.frame < gHvtTurnAt + 10 * SECOND))
		return;
	// the group with the shortest time to die: round each plane that lost health, and round each dead one
	const float hvtTtd = ai.GetTunable("apex_hvy_turn_ttd", TUNE_HVY_TURN_TTD);
	const uint hvtNl = hvtIx.length();
	const uint hvtNg = gHvtGt.length();
	float hvtBestT = 1.0e9f;
	float hvtBestL = 0.f;
	int hvtBestN = 0;
	bool hvtHave = false;
	AIFloat3 hvtSpot;
	for (uint hvtC0 = 0; hvtC0 < hvtNl + hvtNg; ++hvtC0) {
		float hvtCx = 0.f;
		float hvtCz = 0.f;
		if (hvtC0 < hvtNl) {
			if (hvtWin[hvtC0] <= 0.f)
				continue;
			hvtCx = hvtPx[hvtC0];
			hvtCz = hvtPz[hvtC0];
		} else {
			hvtCx = gHvtGx[hvtC0 - hvtNl];
			hvtCz = gHvtGz[hvtC0 - hvtNl];
		}
		float hvtHp = 0.f;
		float hvtLoss = 0.f;
		float hvtSx = 0.f;
		float hvtSz = 0.f;
		int hvtSc = 0;
		int hvtGn = 0;
		for (uint hvtJ = 0; hvtJ < hvtNl; ++hvtJ) {
			const float hvtDx = hvtPx[hvtJ] - hvtCx;
			const float hvtDz = hvtPz[hvtJ] - hvtCz;
			if ((hvtDx * hvtDx + hvtDz * hvtDz) > 900.f * 900.f)
				continue;
			++hvtGn;
			hvtHp += hvtRem[hvtJ];
			hvtLoss += hvtWin[hvtJ];
			if (hvtWin[hvtJ] > 0.f) {
				hvtSx += hvtPx[hvtJ];
				hvtSz += hvtPz[hvtJ];
				++hvtSc;
			}
		}
		for (uint hvtH = 0; hvtH < hvtNg; ++hvtH) {
			const float hvtGx = gHvtGx[hvtH] - hvtCx;
			const float hvtGz = gHvtGz[hvtH] - hvtCz;
			if ((hvtGx * hvtGx + hvtGz * hvtGz) > 900.f * 900.f)
				continue;
			hvtLoss += gHvtGl[hvtH];
			hvtSx += gHvtGx[hvtH];
			hvtSz += gHvtGz[hvtH];
			++hvtSc;
		}
		if ((hvtLoss <= 0.f) || (hvtSc <= 0))
			continue;
		// ACCEPTED: a group losing health to enemy fighters, not ground guns, turns too.
		const float hvtT = hvtHp / (hvtLoss / 6.f);
		if ((hvtT < hvtTtd) && (hvtT < hvtBestT)) {
			hvtHave = true;
			hvtBestT = hvtT;
			hvtBestL = hvtLoss;
			hvtBestN = hvtGn;
			hvtSpot = AIFloat3(hvtSx / float(hvtSc), 0.f, hvtSz / float(hvtSc));
		}
	}
	if (!hvtHave)
		return;
	// near home the pull-back is home itself, inside the mark: no mark, no turn (199's half-health retreat and home defence hold)
	// ACCEPTED: a wing shot down fast within apex_hvy_hot_r + 300 of home does not turn back; it fights on there.
	if (hvtSpot.distance2D(Builder::gHomePos) <= ai.GetTunable("apex_hvy_hot_r", TUNE_HVY_HOT_R) + 300.f) {
		if (ai.frame >= gHvtNhAt) {
			gHvtNhAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: hvy-turn t=" + ai.teamId + " n=" + hvtBestN + " ttd=" + int(hvtBestT) + " lost=" + int(hvtBestL)
				+ " at=" + int(hvtSpot.x) + "," + int(hvtSpot.z) + " ev=near-home");
		}
		return;
	}
	// the turn: mark the place hot, fly the planes near it back out of every mark, no attack order for 10 s
	// ACCEPTED: a mark is kept 180 s even if the guns there die sooner.
	gHvtTurnAt = ai.frame;
	gHvtLastSpot = hvtSpot;
	gHvtLastAt = ai.frame;
	if (gHvtT.length() >= 8) {   // at most 8 marks: the oldest goes
		gHvtX.removeAt(0);
		gHvtZ.removeAt(0);
		gHvtRr.removeAt(0);
		gHvtT.removeAt(0);
		gHvtLg.removeAt(0);
	}
	gHvtX.insertLast(hvtSpot.x);
	gHvtZ.insertLast(hvtSpot.z);
	gHvtRr.insertLast(ai.GetTunable("apex_hvy_hot_r", TUNE_HVY_HOT_R));
	gHvtT.insertLast(ai.frame + int(ai.GetTunable("apex_hvy_hot_s", TUNE_HVY_HOT_S)) * SECOND);
	gHvtLg.insertLast(0);
	const AIFloat3 hvtBack = HvtPull(hvtSpot);
	int hvtOrdered = 0;
	for (uint hvtL = 0; hvtL < hvtNl; ++hvtL) {
		const float hvtOx = hvtPx[hvtL] - hvtSpot.x;
		const float hvtOz = hvtPz[hvtL] - hvtSpot.z;
		if ((hvtOx * hvtOx + hvtOz * hvtOz) > 1500.f * 1500.f)
			continue;
		HvyU@ hvtV = gHvyU[hvtIx[hvtL]];
		CCircuitUnit@ hvtW = ai.GetTeamUnit(Id(hvtV.id));
		if (hvtW is null)
			continue;
		// ACCEPTED: planes that turned may meet the same guns at the next place if they moved; they turn again there.
		const AIFloat3 hvtPlace = HvyRing(hvtBack, hvtOrdered, 300.f, false, hvtBack);
		++hvtOrdered;
		hvtW.CmdMoveTo(hvtPlace);
		hvtV.tgt = -1;
		hvtV.ord = ai.frame;
		hvtV.ordK = 0;
		hvtV.ordP = hvtPlace;
		hvtV.hvtNo = ai.frame + 10 * SECOND;
	}
	int hvtAaN;
	float hvtAaM;
	HvtAaNear(hvtSpot, hvtAaN, hvtAaM);
	AIFloat3 hvtNew;
	string hvtWhy;
	HvyStandPoint(hvtNew, hvtWhy);
	AiLog(Factory::T() + "apex: hvy-turn t=" + ai.teamId + " n=" + hvtBestN + " ttd=" + int(hvtBestT) + " lost=" + int(hvtBestL) + " at="
		+ int(hvtSpot.x) + "," + int(hvtSpot.z) + " to=" + int(hvtBack.x) + "," + int(hvtBack.z) + " why=" + hvtWhy + " aa=" + hvtAaN
		+ " aaM=" + int(hvtAaM));
}

// ---- places ---------------------------------------------------------------------

// The hvK-th place round hvC, within hvMaxR of it. With hvRear the places lie in the half of the ring that faces hvRearTo (the
// way back from the front), so no plane hovers ahead of the army; without it, all round.
AIFloat3 HvyRing(const AIFloat3& in hvC, int hvK, float hvMaxR, bool hvRear, const AIFloat3& in hvRearTo)
{
	float hvAng = float(hvK) * 2.39996f;
	if (hvRear && (hvRearTo.distance2D(hvC) > 100.f)) {
		float hvF = float(hvK) * 0.618034f;
		hvF -= floor(hvF);
		hvAng = atan2(hvRearTo.z - hvC.z, hvRearTo.x - hvC.x) + (hvF - 0.5f) * 3.14159f;
	}
	float hvRad = 70.f * sqrt(float(hvK) + 1.f);
	if (hvRad > hvMaxR)
		hvRad = hvMaxR;
	AIFloat3 hvQ = hvC + AIFloat3(cos(hvAng), 0.f, sin(hvAng)) * hvRad;
	if (!OnMap(hvQ))
		hvQ = hvC;
	return hvQ;
}

// Where the wing stands while it builds up: with our army at the front. Returns false (the point is home) with no front.
// apex-patch (local) 206: this is the point of 199; HvyStandPoint below moves it off a hot mark.
bool HvyStandBase(AIFloat3& out hvP, string& out hvWhy)
{
	hvP = Builder::gHomePos;
	hvWhy = "home";
	AIFloat3 hvFront;
	const float hvFf = Builder::ArmyFront(hvFront);
	if ((hvFf < 0.f) || !OnMap(hvFront))
		return false;
	hvP = hvFront;
	hvWhy = "front";
	const float hvFrontR = ai.GetTunable("apex_heavy_wing_front_r", TUNE_HEAVY_WING_FRONT_R);
	if (Military::HopOn()) {
		int hvBig = -1;
		float hvBigM = 0.f;
		for (uint hvI = 0; hvI < Military::gHopT.length(); ++hvI) {
			if (Military::gHopTM[hvI] > hvBigM) {
				hvBigM = Military::gHopTM[hvI];
				hvBig = int(hvI);
			}
		}
		if (hvBig >= 0) {
			const AIFloat3 hvG(Military::gHopTX[uint(hvBig)], 0.f, Military::gHopTZ[uint(hvBig)]);
			if (OnMap(hvG) && (hvG.distance2D(hvFront) <= hvFrontR)) {   // the main ground group is at the front: over it
				hvP = hvG;
				hvWhy = "army";
				return true;
			}
		}
		if (Military::gHopAtOk) {   // else the hold point of 172/191, never ahead of the army's front
			hvWhy = "hold";
			hvP = Military::gHopAt;
			if (Military::ForwardFraction(hvP) > hvFf + 0.02f) {
				hvP = hvFront;
				hvWhy = "front";
			}
			return true;
		}
	}
	// else the nearest ally's army that is at its hold (its published middle)
	array<Id>@ hvMates = ai.GetTeamIds();
	float hvBestD = 1.0e9f;
	for (uint hvM = 0; (hvMates !is null) && (hvM < hvMates.length()); ++hvM) {
		const int hvT = int(hvMates[hvM]);
		if ((hvT == ai.teamId) || !Military::HopFresh(hvT, Military::TV_HOPB, 15))
			continue;
		if (ai.ReadTeamValue(hvT, Military::TV_HOPM, 0.f) < Military::HOP_JOIN_M)
			continue;
		const AIFloat3 hvA(ai.ReadTeamValue(hvT, Military::TV_HOPX, -1.f), 0.f, ai.ReadTeamValue(hvT, Military::TV_HOPZ, -1.f));
		if (!OnMap(hvA) || ((hvA.x < 1.f) && (hvA.z < 1.f)))
			continue;
		const float hvD = hvA.distance2D(Builder::gHomePos);
		if (hvD < hvBestD) {
			hvBestD = hvD;
			hvP = hvA;
			hvWhy = "ally";
		}
	}
	if ((hvWhy == "ally") && (Military::ForwardFraction(hvP) > hvFf + 0.02f)) {
		hvP = hvFront;
		hvWhy = "front";
	}
	return true;
}

// apex-patch (local) 206 D4: the stand point of 199 is not used while it lies in a hot mark. The candidates, nearest to it first:
// the places of our other fronts (204), the armies of allies at their hold, our hold point. The first out of every mark is the
// stand point; with none, the point of the last turn pulled back out of the marks. Home (no front) is never moved.
bool HvyStandPoint(AIFloat3& out hvP, string& out hvWhy)
{
	const bool hvRet = HvyStandBase(hvP, hvWhy);
	if (!hvRet || !HvtAny())
		return hvRet;
	const int hvtIn = HvtHotIx(hvP);
	if (hvtIn < 0)
		return hvRet;
	const AIFloat3 hvtWas = hvP;
	array<AIFloat3> hvtCp;
	array<string> hvtCw;
	if (Military::FrOn()) {
		for (uint hvtF = 0; (hvtF < Military::gFrRx.length()) && (hvtF < Military::gFrRz.length()); ++hvtF) {
			if ((Military::gFrRx[hvtF] < 0.f) || (Military::gFrRz[hvtF] < 0.f))   // none
				continue;
			const AIFloat3 hvtFp(Military::gFrRx[hvtF], 0.f, Military::gFrRz[hvtF]);
			if (OnMap(hvtFp)) {
				hvtCp.insertLast(hvtFp);
				hvtCw.insertLast("front");
			}
		}
	}
	array<Id>@ hvtMates = ai.GetTeamIds();
	for (uint hvtM = 0; (hvtMates !is null) && (hvtM < hvtMates.length()); ++hvtM) {
		const int hvtT = int(hvtMates[hvtM]);
		if ((hvtT == ai.teamId) || !Military::HopFresh(hvtT, Military::TV_HOPB, 15))
			continue;
		if (ai.ReadTeamValue(hvtT, Military::TV_HOPM, 0.f) < Military::HOP_JOIN_M)
			continue;
		const AIFloat3 hvtA(ai.ReadTeamValue(hvtT, Military::TV_HOPX, -1.f), 0.f, ai.ReadTeamValue(hvtT, Military::TV_HOPZ, -1.f));
		if (!OnMap(hvtA) || ((hvtA.x < 1.f) && (hvtA.z < 1.f)))
			continue;
		hvtCp.insertLast(hvtA);
		hvtCw.insertLast("ally");
	}
	if (Military::HopOn() && Military::gHopAtOk && OnMap(Military::gHopAt)) {
		hvtCp.insertLast(Military::gHopAt);
		hvtCw.insertLast("hold");
	}
	int hvtBest = -1;
	float hvtBestD = 1.0e9f;
	for (uint hvtI = 0; hvtI < hvtCp.length(); ++hvtI) {
		if (HvtHotIx(hvtCp[hvtI]) >= 0)
			continue;
		const float hvtD = hvtCp[hvtI].distance2D(hvtWas);
		if (hvtD < hvtBestD) {
			hvtBestD = hvtD;
			hvtBest = int(hvtI);
		}
	}
	if (hvtBest >= 0) {
		hvP = hvtCp[uint(hvtBest)];
		hvWhy = "alt-" + hvtCw[uint(hvtBest)];
	} else if (ai.frame - gHvtLastAt < int(ai.GetTunable("apex_hvy_hot_s", TUNE_HVY_HOT_S)) * SECOND) {
		hvP = HvtPull(gHvtLastSpot);
		hvWhy = "back";
	} else {
		return hvRet;
	}
	if (ai.frame >= gHvtLg[uint(hvtIn)]) {
		gHvtLg[uint(hvtIn)] = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: hvy-hot t=" + ai.teamId + " n=" + gHvyU.length() + " at=" + int(hvtWas.x) + "," + int(hvtWas.z)
			+ " to=" + int(hvP.x) + "," + int(hvP.z) + " why=" + hvWhy);
	}
	return true;
}

// Where a plane under 50% goes: the spot with the most of our standing construction turrets within 340 of it (a turret that
// builds nothing repairs the armed damaged units within 0.9 x its build distance, 360 elmos, most missing health first, one
// at a time: CreateAssistTask, flyers not excluded), among those near home and not ahead of the front; else home.
// Cached 10 s.
// ACCEPTED: with no turret near home nothing repairs it; the planes at the spot are let back after 60 s without a gain.
AIFloat3 HvyRepairSpot()
{
	if (ai.frame - gHvyRepAt < 10 * SECOND)
		return gHvyRep;
	gHvyRepAt = ai.frame;
	gHvyRep = Builder::gHomePos;
	AIFloat3 hvFront;
	const float hvFf = Builder::ArmyFront(hvFront);
	array<AIFloat3> hvT;
	const array<int>@ hvOwn = Market::OwnedDefs();
	for (uint hvI = 0; (hvOwn !is null) && (hvI < hvOwn.length()) && (hvT.length() < 150); ++hvI) {
		const int hvD = hvOwn[hvI];
		if (!Catalog::ValidId(hvD) || Catalog::gMobile[hvD] || (Catalog::gBuildPower[hvD] <= 0.f)
			|| (Catalog::gBuildsList[hvD].length() > 0))
			continue;
		array<CCircuitUnit@>@ hvUs = ai.GetOwnUnitsOfDef(Catalog::Def(hvD), Builder::gHomePos, 0.f);
		for (uint hvK = 0; (hvUs !is null) && (hvK < hvUs.length()) && (hvT.length() < 150); ++hvK) {
			if (hvUs[hvK] is null)
				continue;
			const AIFloat3 hvP = hvUs[hvK].GetPos(ai.frame);
			if (!OnMap(hvP) || (hvP.distance2D(Builder::gHomePos) > 2500.f))
				continue;
			if ((hvFf >= 0.f) && (Military::ForwardFraction(hvP) > hvFf))   // behind the front
				continue;
			hvT.insertLast(hvP);
		}
	}
	int hvBestN = 0;
	float hvBestD = 1.0e9f;
	for (uint hvA = 0; hvA < hvT.length(); ++hvA) {
		int hvN = 0;
		float hvX = 0.f;
		float hvZ = 0.f;
		for (uint hvB = 0; hvB < hvT.length(); ++hvB) {
			if (hvT[hvB].distance2D(hvT[hvA]) <= 340.f) {
				++hvN;
				hvX += hvT[hvB].x;
				hvZ += hvT[hvB].z;
			}
		}
		const AIFloat3 hvMid(hvX / float(hvN), 0.f, hvZ / float(hvN));   // hvN >= 1: it counts itself
		const float hvDist = hvMid.distance2D(Builder::gHomePos);
		if ((hvN > hvBestN) || ((hvN == hvBestN) && (hvDist < hvBestD))) {
			hvBestN = hvN;
			hvBestD = hvDist;
			gHvyRep = hvMid;
		}
	}
	return gHvyRep;
}

// ---- the roster ---------------------------------------------------------------------

void HvyScan()
{
	for (uint hvI = gHvyU.length(); hvI > 0; --hvI) {
		HvyU@ hvU = gHvyU[hvI - 1];
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if (hvC is null) {   // dead or given away
			if (gHvyRun && hvU.raid)
				++gHvyLost;
			if (hvU.hvtCnt)   // apex-patch (local) 206: what it lost stays in its group's window
				HvtGhost(hvU);
			HvyMark(hvU.id, false);
			gHvyU.removeAt(hvI - 1);
		} else if (HvyPlayer(hvC)) {   // the player took it: it is not ours to keep (no CmdStop)
			HvyRelease(hvI - 1, false);
		}
	}
	HvyResolve();
	for (int hvP = 0; hvP < 2; ++hvP) {
		const int hvD = (hvP == 0) ? gHvyDefA : gHvyDefB;
		if (hvD < 0)
			continue;
		// GetOwnUnitsOfDef leaves out a plane still being built
		array<CCircuitUnit@>@ hvUs = ai.GetOwnUnitsOfDef(Catalog::Def(hvD), Builder::gHomePos, 0.f);
		for (uint hvK = 0; (hvUs !is null) && (hvK < hvUs.length()); ++hvK) {
			if ((hvUs[hvK] is null) || HvyOwns(int(hvUs[hvK].id)) || HvyPlayer(hvUs[hvK]))
				continue;
			HvyTake(hvUs[hvK]);
		}
	}
}

// The ready planes (not retreating, not on a raid): their number, health, fire, cost, slowest speed and middle.
void HvyStats(int& out hvN, float& out hvHp, float& out hvDps, float& out hvCost, float& out hvSpd, AIFloat3& out hvCtr)
{
	hvN = 0;
	hvHp = 0.f;
	hvDps = 0.f;
	hvCost = 0.f;
	hvSpd = 0.f;
	float hvX = 0.f;
	float hvZ = 0.f;
	for (uint hvI = 0; hvI < gHvyU.length(); ++hvI) {
		HvyU@ hvU = gHvyU[hvI];
		if (hvU.ret || hvU.raid)
			continue;
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if ((hvC is null) || (hvC.circuitDef is null))
			continue;
		const int hvD = int(hvC.circuitDef.id);
		const AIFloat3 hvP = hvC.GetPos(ai.frame);
		if (!OnMap(hvP))
			continue;
		++hvN;
		hvHp += Catalog::gHealth[hvD];
		hvDps += Catalog::gSurfDps[hvD];
		hvCost += Catalog::gCostM[hvD];
		if ((hvSpd <= 0.f) || (Catalog::gSpeed[hvD] < hvSpd))
			hvSpd = Catalog::gSpeed[hvD];
		hvX += hvP.x;
		hvZ += hvP.z;
	}
	hvCtr = Builder::gHomePos;
	if (hvN > 0)
		hvCtr = AIFloat3(hvX / float(hvN), 0.f, hvZ / float(hvN));
}

// Retreat is per plane, on its own health: under apex_heavy_wing_hp it leaves any raid (not a committed one, where none turns
// back), flies to the repair spot and rejoins the waiting wing above apex_heavy_wing_back. The 60 s clock starts when a plane
// ARRIVES at the spot: only when no plane at the spot has gained health for 60 s (nothing repairs there) are the planes at the
// spot let back, and they do not retreat again for 180 s. A plane still flying there is never let go.
void HvyHealth()
{
	const float hvLo = ai.GetTunable("apex_heavy_wing_hp", TUNE_HEAVY_WING_HP);
	const float hvBack = ai.GetTunable("apex_heavy_wing_back", TUNE_HEAVY_WING_BACK);
	const AIFloat3 hvSpot = HvyRepairSpot();
	int hvAtSpot = 0;
	int hvLastGain = 0;
	for (uint hvI = 0; hvI < gHvyU.length(); ++hvI) {
		HvyU@ hvU = gHvyU[hvI];
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if (hvC is null)
			continue;
		const float hvHp = hvC.GetHealthPercent();
		const float hvtPrev = hvU.hp;
		hvU.hp = hvHp;
		// apex-patch (local) 206 D1: the health it lost since the last look (a rise, a repair, counts 0)
		hvU.hvtD = 0.f;
		if ((hvHp < hvtPrev) && (hvC.circuitDef !is null))
			hvU.hvtD = (hvtPrev - hvHp) * Catalog::gHealth[int(hvC.circuitDef.id)];
		if (!hvU.ret) {
			if ((hvLo > 0.f) && (hvHp < hvLo) && (ai.frame >= hvU.noRet) && !(gHvyRun && gHvyCommit && hvU.raid)) {
				hvU.ret = true;
				hvU.arrAt = 0;
				hvU.retAt = ai.frame;
				hvU.retHp = hvHp;
				hvU.tgt = -1;
				hvU.ordK = -1;
				if (hvU.raid) {   // it leaves the raid (a loss to it) and rejoins the waiting wing, not the raid alone
					hvU.raid = false;
					if (gHvyRun)
						++gHvyLost;
				}
				++gHvyRetN;
				if (ai.frame >= gHvyRetLogAt) {
					gHvyRetLogAt = ai.frame + 10 * SECOND;
					AiLog(Factory::T() + "apex: hvy-retreat t=" + ai.teamId + " hp=" + int(hvHp * 100.f) + " n=" + gHvyRetN);
				}
			}
			continue;
		}
		if (hvHp >= hvBack) {
			hvU.ret = false;
			hvU.arrAt = 0;
			hvU.ordK = -1;
			AiLog(Factory::T() + "apex: hvy-repaired t=" + ai.teamId + " hp=" + int(hvHp * 100.f));
			continue;
		}
		if ((hvU.arrAt > 0) && (hvC.GetPos(ai.frame).distance2D(hvSpot) > 700.f))   // the spot moved (its turrets died): it flies on
			hvU.arrAt = 0;
		if ((hvU.arrAt == 0) && (hvC.GetPos(ai.frame).distance2D(hvSpot) <= 450.f)) {
			hvU.arrAt = ai.frame;
			hvU.retAt = ai.frame;
			hvU.retHp = hvHp;
		} else if ((hvU.arrAt > 0) && (hvHp > hvU.retHp + 0.01f)) {
			hvU.retHp = hvHp;
			hvU.retAt = ai.frame;
		}
		if (hvU.arrAt > 0) {
			++hvAtSpot;
			if (hvU.retAt > hvLastGain)
				hvLastGain = hvU.retAt;
		}
	}
	if ((hvAtSpot > 0) && (ai.frame - hvLastGain >= 60 * SECOND)) {
		for (uint hvJ = 0; hvJ < gHvyU.length(); ++hvJ) {
			HvyU@ hvV = gHvyU[hvJ];
			if (!hvV.ret || (hvV.arrAt == 0))
				continue;
			hvV.ret = false;
			hvV.arrAt = 0;
			hvV.noRet = ai.frame + 180 * SECOND;
			hvV.ordK = -1;
		}
		AiLog(Factory::T() + "apex: hvy-norepair t=" + ai.teamId + " at=" + hvAtSpot);
	}
}

// The planes flying back are sent to the repair spot (a tight ring of 250 round it, inside the turrets' reach), and sent again
// when the engine dropped the order.
void HvyRetOrders()
{
	const AIFloat3 hvSpot = HvyRepairSpot();
	int hvK = 0;
	for (uint hvI = 0; hvI < gHvyU.length(); ++hvI) {
		HvyU@ hvU = gHvyU[hvI];
		if (!hvU.ret)
			continue;
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if (hvC is null)
			continue;
		const AIFloat3 hvPlace = HvyRing(hvSpot, hvK, 250.f, false, hvSpot);
		++hvK;
		if (hvC.GetPos(ai.frame).distance2D(hvPlace) <= 200.f)
			continue;
		if ((hvU.ordK == 3) && ((ai.frame - hvU.ord < 5 * SECOND) || (hvC.CmdQueueSize() > 0)))
			continue;
		hvC.CmdMoveTo(hvPlace);
		hvU.ord = ai.frame;
		hvU.ordK = 3;
		hvU.ordP = hvPlace;
	}
}

// ---- defence ----------------------------------------------------------------------------

// An enemy ground army round our home, our front or an Apex ally's home (the zones of 110, but also ahead of the front):
// the zones in that order, the first whose enemy ground units add up to apex_gun_guard_m. No strength test. Its enemy units
// are left in gHvyC*, the most expensive first, for HvyDefOrders.
bool HvyDefFind(AIFloat3& out hvAt, int& out hvKind)
{
	hvKind = -1;
	hvAt = Builder::gHomePos;
	gHvyCId.resize(0);
	gHvyCDef.resize(0);
	gHvyCVal.resize(0);
	gHvyCPos.resize(0);
	const float hvR = ai.GetTunable("apex_gun_guard_r", TUNE_GUN_GUARD_R);
	const float hvM = ai.GetTunable("apex_gun_guard_m", TUNE_GUN_GUARD_M);
	array<AIFloat3> hvZ;
	array<int> hvK;
	hvZ.insertLast(Builder::gHomePos);
	hvK.insertLast(0);
	AIFloat3 hvFront;
	if ((Builder::ArmyFront(hvFront) >= 0.f) && OnMap(hvFront)) {
		hvZ.insertLast(hvFront);
		hvK.insertLast(1);
	}
	array<Id>@ hvMates = ai.GetTeamIds();
	for (uint hvI = 0; (hvMates !is null) && (hvI < hvMates.length()); ++hvI) {
		const int hvMate = int(hvMates[hvI]);
		if (hvMate == ai.teamId)
			continue;
		const float hvHx = ai.ReadTeamValue(hvMate, "homex", -1.f);
		const float hvHz = ai.ReadTeamValue(hvMate, "homez", -1.f);
		if ((hvHx >= 0.f) && (hvHz >= 0.f)) {
			hvZ.insertLast(AIFloat3(hvHx, 0.f, hvHz));
			hvK.insertLast(2);
		}
	}
	const uint hvNz = hvZ.length();
	array<float> hvCost(hvNz, 0.f);
	const bool hvBadOn = (ai.frame - gHvyBadAt) < 10 * SECOND;
	const bool hvtMarks = HvtAny();   // apex-patch (local) 206 D4b
	const int hvTotal = aiEnemyMgr.GetEnemyUnitTotal();
	// the first look: what stands in each zone
	for (int hvE = 0; hvE < hvTotal; ++hvE) {
		const int hvD = aiEnemyMgr.GetEnemyUnitDefAt(hvE);
		if (!Catalog::ValidId(hvD) || Catalog::gFlyer[hvD] || !Catalog::gMobile[hvD] || Catalog::gSub[hvD]
			|| (Catalog::gPower[hvD] <= 1.f))
			continue;
		const int hvLos = aiEnemyMgr.GetEnemyUnitLosAt(hvE);
		if ((hvLos < 0) || ((hvLos & (4 | 8 | 32 | 64)) != 0) || ((hvLos & 3) == 0))
			continue;
		const AIFloat3 hvP = aiEnemyMgr.GetEnemyUnitPosAt(hvE);
		if (!OnMap(hvP))
			continue;
		const bool hvtHotIn = hvtMarks && (HvtHotIx(hvP) >= 0);   // apex-patch (local) 206 D4b
		for (uint hvJ = 0; hvJ < hvNz; ++hvJ) {
			if (hvtHotIn && (hvK[hvJ] != 0))   // a unit inside a mark counts for no zone but our home
				continue;
			if (hvP.distance2D(hvZ[hvJ]) <= hvR)
				hvCost[hvJ] += Catalog::gCostM[hvD];
		}
	}
	int hvSel = -1;
	for (uint hvJ = 0; (hvJ < hvNz) && (hvSel < 0); ++hvJ) {
		if (hvCost[hvJ] >= hvM)
			hvSel = int(hvJ);
	}
	if (hvSel < 0)
		return false;
	// the second look: the units of the chosen zone, the most expensive first (at most 60)
	const AIFloat3 hvZc = hvZ[uint(hvSel)];
	for (int hvE = 0; hvE < hvTotal; ++hvE) {
		const int hvD = aiEnemyMgr.GetEnemyUnitDefAt(hvE);
		if (!Catalog::ValidId(hvD) || Catalog::gFlyer[hvD] || !Catalog::gMobile[hvD] || Catalog::gSub[hvD]
			|| (Catalog::gPower[hvD] <= 1.f))
			continue;
		const int hvLos = aiEnemyMgr.GetEnemyUnitLosAt(hvE);
		if ((hvLos < 0) || ((hvLos & (4 | 8 | 32 | 64)) != 0) || ((hvLos & 3) == 0))
			continue;
		const AIFloat3 hvP = aiEnemyMgr.GetEnemyUnitPosAt(hvE);
		if (!OnMap(hvP) || (hvP.distance2D(hvZc) > hvR))
			continue;
		// ACCEPTED: an enemy army that stands inside a mark at our front is left to the ground army for up to 180 s.
		if (hvtMarks && (hvK[uint(hvSel)] != 0) && (HvtHotIx(hvP) >= 0))   // apex-patch (local) 206 D4b: not a target
			continue;
		const int hvId = int(aiEnemyMgr.GetEnemyUnitIdAt(hvE));
		if (hvBadOn && (hvId == gHvyBadId))
			continue;
		BsInsertP(gHvyCId, gHvyCDef, gHvyCVal, gHvyCPos, hvId, hvD, Catalog::gCostM[hvD], hvP);
		if (gHvyCId.length() > 60) {
			gHvyCId.removeLast();
			gHvyCDef.removeLast();
			gHvyCVal.removeLast();
			gHvyCPos.removeLast();
		}
	}
	if (gHvyCId.length() == 0)
		return false;
	hvKind = hvK[uint(hvSel)];
	hvAt = gHvyCPos[0];
	return true;
}

// The planes attack the most expensive unit of the zone together, but only as many on each as it takes to kill it within 10 s
// (their fire over 10 s against its health, the accounting of the raids); the rest take the next most expensive NEAR that
// first one, so the wing stays together and does not zigzag through their army. A plane keeps its target while it stands on
// the list; one whose order the engine dropped gets it again after 5 s.
void HvyDefOrders(int hvtZoneKind)
{
	const int hvResend = int(ai.GetTunable("apex_raid_resend_s", TUNE_RAID_RESEND_S)) * SECOND;
	const uint hvN = gHvyCId.length();
	if (hvN == 0)
		return;
	array<float> hvCover(hvN, 0.f);
	array<bool> hvBad(hvN, false);
	array<uint> hvWho;
	for (uint hvI = 0; hvI < gHvyU.length(); ++hvI) {
		HvyU@ hvU = gHvyU[hvI];
		if (hvU.ret || hvU.raid || ((hvtZoneKind != 0) && (hvU.hvtNo > ai.frame)))   // apex-patch (local) 206 D3: a plane that turned back gets no attack order for 10 s (not at our home)
			continue;
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if ((hvC is null) || (hvC.circuitDef is null))
			continue;
		const int hvIx = ((hvU.ordK == 1) && (hvU.tgt >= 0)) ? gHvyCId.find(hvU.tgt) : -1;
		if (hvIx < 0) {
			hvWho.insertLast(hvI);
			continue;
		}
		hvCover[uint(hvIx)] += Catalog::gSurfDps[int(hvC.circuitDef.id)] * 10.f;
		if ((hvC.CmdQueueSize() == 0) && (ai.frame - hvU.ord >= hvResend)) {
			hvU.ord = ai.frame;
			if (!hvC.CmdAttackEnemy(hvU.tgt)) {
				gHvyBadId = hvU.tgt;
				gHvyBadAt = ai.frame;
				hvBad[uint(hvIx)] = true;
				hvU.tgt = -1;
				hvU.ordK = -1;
			}
		}
	}
	for (uint hvW = 0; hvW < hvWho.length(); ++hvW) {
		HvyU@ hvU = gHvyU[hvWho[hvW]];
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if ((hvC is null) || (hvC.circuitDef is null))
			continue;
		int hvPk = -1;
		for (int hvPass = 0; (hvPass < 2) && (hvPk < 0); ++hvPass) {
			float hvBestS = -1.f;
			for (uint hvJ = 0; hvJ < hvN; ++hvJ) {
				if (hvBad[hvJ] || ((hvPass == 0) && !(hvCover[hvJ] < Catalog::gHealth[gHvyCDef[hvJ]])))
					continue;
				const float hvS = gHvyCVal[hvJ] / (1.f + gHvyCPos[hvJ].distance2D(gHvyCPos[0]) / 600.f);
				if (hvS > hvBestS) {
					hvBestS = hvS;
					hvPk = int(hvJ);
				}
			}
		}
		if (hvPk < 0)
			continue;
		const uint hvPc = uint(hvPk);
		if (!hvC.CmdAttackEnemy(gHvyCId[hvPc])) {   // the engine does not know it: the next one
			gHvyBadId = gHvyCId[hvPc];
			gHvyBadAt = ai.frame;
			hvBad[hvPc] = true;
			continue;
		}
		hvCover[hvPc] += Catalog::gSurfDps[int(hvC.circuitDef.id)] * 10.f;
		hvU.tgt = gHvyCId[hvPc];
		hvU.ord = ai.frame;
		hvU.ordK = 1;
	}
}

// ---- standing at the front --------------------------------------------------------------------

// A ready plane stands in its place round the point and is not ordered again while it is within apex_heavy_wing_leash of it:
// it hovers and fires at what comes into its range (no hold-fire, no move order sent so often it cannot shoot).
// A gunship under a move order or idle at its place fires its weapons at whatever is in range alike (the weapons are
// auto-targeted, the move state is left at the def's own); the order is sent again only when it is far, not every look.
// ACCEPTED: it stands within reach of enemy anti-air that comes to the front and can lose planes there.
void HvyStandOrders(const AIFloat3& in hvPt)
{
	const float hvLeash = ai.GetTunable("apex_heavy_wing_leash", TUNE_HEAVY_WING_LEASH);
	const int hvResend = int(ai.GetTunable("apex_raid_resend_s", TUNE_RAID_RESEND_S)) * SECOND;
	int hvK = 0;
	for (uint hvI = 0; hvI < gHvyU.length(); ++hvI) {
		HvyU@ hvU = gHvyU[hvI];
		if (hvU.ret || hvU.raid)
			continue;
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if (hvC is null)
			continue;
		const AIFloat3 hvPlace = HvyRing(hvPt, hvK, 450.f, true, Builder::gHomePos);   // within 450, in the half facing home: none ahead of the army
		++hvK;
		const bool hvFar = hvC.GetPos(ai.frame).distance2D(hvPlace) > hvLeash;
		if (hvU.ordK == 0) {
			if (!hvFar || (ai.frame - hvU.ord < hvResend))
				continue;
			if ((hvC.CmdQueueSize() > 0) && (hvU.ordP.distance2D(hvPlace) < 300.f))   // on its way to about the same place
				continue;
		}
		hvC.CmdMoveTo(hvPlace);
		hvU.tgt = -1;
		hvU.ord = ai.frame;
		hvU.ordK = 0;
		hvU.ordP = hvPlace;
	}
}

// ---- the price of a raid -----------------------------------------------------------------------------

// n planes of health h, fire dps1 and cost cost1, at ctr: the building cluster that nets the most by NaEval's race (both
// sides shoot) against the anti-air at it and on the way, and their fighters. true when that net is above 0.
bool HvyBest(int hvN, float hvH, float hvDps1, float hvCost1, float hvSpd, const AIFloat3& in hvCtr, AIFloat3& out hvAt,
	float& out hvNet)
{
	hvAt = hvCtr;
	hvNet = 0.f;
	if ((hvN <= 0) || (hvSpd <= 0.f) || (hvH <= 0.f) || (hvDps1 <= 0.f))
		return false;
	const float hvSvD = gNaObsDmg;   // the bombers' measured figures are not the wing's
	const float hvSvL = gNaObsLost;
	const float hvSvK = gNaKeyD;   // the cell cache is keyed by it: the wing's prices are not the bombers' (0 = the plain cache)
	gNaObsDmg = -1.f;
	gNaObsLost = -1.f;
	gNaKeyD = 0.f;
	const AIFloat3 hvFoe = NaFoe();
	NaSnapEnemy(OnMap(hvFoe) ? hvFoe : hvCtr);
	const float hvR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	array<NaCand@> hvCs;
	NaCands(hvR, hvCs);
	bool hvHave = false;
	for (uint hvI = 0; hvI < hvCs.length(); ++hvI) {
		const float hvFly = hvCtr.distance2D(hvCs[hvI].at) / hvSpd;
		NaCand@ hvCi = NaGunRoute(hvCtr, hvCs[hvI]);
		const float hvFa = NaFighterAA(hvCs[hvI].at, hvFly);
		NaPrice@ hvP = NaPrice();
		NaEval(hvCi, 0.f, hvFa, hvN, hvH, hvDps1, hvCost1, hvSpd, hvFly, false, -1.f, hvP);
		if ((hvP.killF > 0.f) && (hvP.netM > hvNet)) {
			hvHave = true;
			hvNet = hvP.netM;
			hvAt = hvP.at;
		}
	}
	gNaObsDmg = hvSvD;
	gNaObsLost = hvSvL;
	gNaKeyD = hvSvK;
	return hvHave;
}

bool HvyMateFresh(int hvT)
{
	const float hvA = ai.ReadTeamValue(hvT, "hvyat", -1.f);
	return (hvA >= 0.f) && (float(ai.frame) - hvA <= float(15 * SECOND));
}

void HvyPublish(int hvN, float hvHp, float hvDps, float hvCost, float hvSpd, const AIFloat3& in hvCtr)
{
	ai.PublishTeamValue("hvyat", float(ai.frame));
	ai.PublishTeamValue("hvyn", float(hvN));
	ai.PublishTeamValue("hvyhp", hvHp);
	ai.PublishTeamValue("hvydps", hvDps);
	ai.PublishTeamValue("hvycost", hvCost);
	ai.PublishTeamValue("hvyspd", hvSpd);
	ai.PublishTeamValue("hvyx", hvCtr.x);
	ai.PublishTeamValue("hvyz", hvCtr.z);
}

// ---- the raid -------------------------------------------------------------------------------------

void HvyBegin(const AIFloat3& in hvAt, const string& in hvWhy)
{
	gHvyRun = true;
	gHvyCommit = false;
	gHvyLet = false;
	gHvyArr = false;
	gHvyS = hvAt;
	gHvyLaunchAt = ai.frame;
	gHvyProgAt = ai.frame;
	gHvyLost = 0;
	gHvyKilled = 0.f;
	gHvyGhost.resize(0);
	gHvyPlanAt = -1;
	int hvSent = 0;
	for (uint hvI = 0; hvI < gHvyU.length(); ++hvI) {
		HvyU@ hvU = gHvyU[hvI];
		if (hvU.ret)
			continue;
		hvU.raid = true;
		hvU.had = false;
		hvU.over = 0.f;
		hvU.tgt = -1;
		hvU.ordK = -1;
		hvU.hpR = hvU.hp;
		hvU.tpos = hvAt;
		++hvSent;
	}
	gHvySent = hvSent;
	AiLog(Factory::T() + "apex: hvy-raid t=" + ai.teamId + " n=" + hvSent + " at=" + int(hvAt.x) + "," + int(hvAt.z)
		+ " why=" + hvWhy);
}

void HvyEndRun(const string& in hvWhy)
{
	if (!gHvyRun)
		return;
	int hvAlive = 0;
	for (uint hvI = 0; hvI < gHvyU.length(); ++hvI) {
		HvyU@ hvU = gHvyU[hvI];
		if (!hvU.raid)
			continue;
		++hvAlive;
		hvU.raid = false;
		hvU.tgt = -1;
		hvU.ordK = -1;
	}
	AiLog(Factory::T() + "apex: hvy-end t=" + ai.teamId + " why=" + hvWhy + " sent=" + gHvySent + " lost=" + gHvyLost
		+ " back=" + hvAlive + " killedM=" + int(gHvyKilled));
	gHvyRun = false;
	gHvyCommit = false;
	gHvyLet = false;
	gHvyCoolAt = ai.frame + 30 * SECOND;
	gHvyLogState = "";
}

// The raid's look, every 2 s: commit, targets, orders, the end. Mirrors raidfly.as for the wing's planes.
void HvyRaidStep()
{
	const float hvNearR = RfyNearR();
	const float hvClR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	const float hvGhostS = ai.GetTunable("apex_raid_ghost_s", TUNE_RAID_GHOST_S);
	const int hvResend = int(ai.GetTunable("apex_raid_resend_s", TUNE_RAID_RESEND_S)) * SECOND;
	const int hvLateF = int(ai.GetTunable("apex_raid_late_s", TUNE_RAID_LATE_S)) * SECOND;
	const float hvPickR = ai.GetTunable("apex_raid_pick_r", TUNE_RAID_PICK_R);
	// the enemy buildings in reach, richest first (at most 80); the anti-air guns that reach into the area; the remembered
	// buildings whose ground is now seen empty
	array<int> hvCId, hvCDef;
	array<float> hvCVal;
	array<AIFloat3> hvCPos;
	array<float> hvAaX, hvAaZ, hvAaR;
	array<int> hvGone;
	const int hvTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int hvE = 0; hvE < hvTotal; ++hvE) {
		const int hvD = aiEnemyMgr.GetEnemyUnitDefAt(hvE);
		if (!Catalog::ValidId(hvD) || Catalog::gMobile[hvD])
			continue;
		const int hvLos = aiEnemyMgr.GetEnemyUnitLosAt(hvE);
		if ((hvLos < 0) || ((hvLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 hvEp = aiEnemyMgr.GetEnemyUnitPosAt(hvE);
		if (!OnMap(hvEp))
			continue;
		const float hvDd = hvEp.distance2D(gHvyS);
		const int hvEid = int(aiEnemyMgr.GetEnemyUnitIdAt(hvE));
		const bool hvIsAa = (Catalog::gAirRange[hvD] > 1.f) && (NaAirDps(hvD) > 0.f);
		if (!gHvyCommit && (hvAaR.length() < 96) && hvIsAa && (hvDd <= hvNearR + Catalog::gAirRange[hvD])
			&& (((hvLos & 1) != 0) || !ai.IsPosInLos(hvEp))) {
			hvAaX.insertLast(hvEp.x);
			hvAaZ.insertLast(hvEp.z);
			hvAaR.insertLast(Catalog::gAirRange[hvD]);
		}
		if (hvDd > hvNearR)
			continue;
		if (((hvLos & 1) == 0) && ai.IsPosInLos(hvEp)) {
			hvGone.insertLast(hvEid);
			continue;
		}
		if (Catalog::gFlyer[hvD] || Catalog::gSub[hvD] || ((hvEp.y < -16.f) && !Catalog::gFloater[hvD]))
			continue;
		if (gHvyGhost.find(hvEid) >= 0)
			continue;
		float hvVal = Catalog::gCostM[hvD] * BsAntiMul(hvD);
		if (gHvyCommit && hvIsAa)
			hvVal *= 3.f;   // the guns that are firing at the wing are worth the most
		if (hvVal <= 0.f)
			continue;
		BsInsertP(hvCId, hvCDef, hvCVal, hvCPos, hvEid, hvD, hvVal, hvEp);
		if (hvCId.length() > 80) {
			hvCId.removeLast();
			hvCDef.removeLast();
			hvCVal.removeLast();
			hvCPos.removeLast();
		}
	}
	// first look: who is near, who is hurt or under a gun, whose target is dead
	const uint hvLen = gHvyU.length();
	array<bool> hvNear(hvLen, false);
	array<float> hvDist(hvLen, 1.0e6f);
	int hvAlive = 0;
	int hvActive = 0;
	int hvIn = 0;
	bool hvFire = false;
	for (uint hvK = 0; hvK < hvLen; ++hvK) {
		HvyU@ hvU = gHvyU[hvK];
		if (!hvU.raid)
			continue;
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if (hvC is null)
			continue;
		++hvAlive;
		if (hvU.ret)
			continue;
		++hvActive;
		const AIFloat3 hvP = hvC.GetPos(ai.frame);
		hvDist[hvK] = hvP.distance2D(gHvyS);
		hvNear[hvK] = hvDist[hvK] <= hvNearR;
		const bool hvHurt = hvU.hp < hvU.hpR - 0.002f;
		hvU.hpR = hvU.hp;
		if (hvNear[hvK]) {
			++hvIn;
			if (!gHvyArr) {
				gHvyArr = true;
				gHvyProgAt = ai.frame;
			}
			if (!gHvyCommit && !hvFire) {
				hvFire = hvHurt;
				for (uint hvA = 0; (hvA < hvAaR.length()) && !hvFire; ++hvA) {
					const float hvAx = hvP.x - hvAaX[hvA];
					const float hvAz = hvP.z - hvAaZ[hvA];
					hvFire = (hvAx * hvAx + hvAz * hvAz) <= (hvAaR[hvA] * hvAaR[hvA]);
				}
			}
		}
		if (hvU.tgt < 0)
			continue;
		const int hvTid = hvU.tgt;
		const bool hvDown = !BsAlive(hvTid);
		bool hvDead = hvDown || (hvGone.find(hvTid) >= 0) || (gHvyGhost.find(hvTid) >= 0);
		if (!hvDead) {
			if ((aiEnemyMgr.GetEnemyUnitLos(hvTid) & 1) != 0) {
				hvU.over = 0.f;
			} else if (hvP.distance2D(hvU.tpos) <= 700.f) {
				hvU.over += 2.f;
				if (hvU.over >= hvGhostS) {
					hvDead = true;
					gHvyGhost.insertLast(hvTid);
				}
			}
		}
		if (hvDead) {
			if (hvDown) {
				++gBsKills;
				const int hvIx = hvCId.find(hvTid);
				if (hvIx >= 0)
					gHvyKilled += Catalog::gCostM[hvCDef[uint(hvIx)]];
			}
			hvU.tgt = -1;
			hvU.over = 0.f;
			gHvyProgAt = ai.frame;
		}
	}
	// the first under fire commits the whole wing
	if (!gHvyCommit && hvFire) {
		gHvyCommit = true;
		AiLog(Factory::T() + "apex: hvy-commit t=" + ai.teamId + " at=" + int(gHvyS.x) + "," + int(gHvyS.z) + " inside=" + hvIn
			+ " of=" + hvActive + " s=" + ((ai.frame - gHvyLaunchAt) / SECOND));
	}
	if (!gHvyLet && (gHvyCommit || ((hvIn * 2) >= hvActive && (hvIn > 0)) || (ai.frame - gHvyLaunchAt >= hvLateF)))
		gHvyLet = true;
	if (!gHvyLet && (hvIn > 0))
		gHvyProgAt = ai.frame;   // waiting for the rest of the wing is not idleness
	// what is on each target now (the fire of the planes on it over 10 s against its health)
	array<float> hvCover(hvCId.length(), 0.f);
	for (uint hvK = 0; hvK < hvLen; ++hvK) {
		HvyU@ hvU = gHvyU[hvK];
		if (!hvU.raid || (hvU.tgt < 0))
			continue;
		const int hvCi = hvCId.find(hvU.tgt);
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if ((hvCi >= 0) && (hvC !is null) && (hvC.circuitDef !is null))
			hvCover[uint(hvCi)] += Catalog::gSurfDps[int(hvC.circuitDef.id)] * 10.f;
	}
	// second look: send those still flying in, give those near and without a target theirs
	int hvOn = 0;
	int hvPlace = 0;
	for (uint hvK = 0; hvK < hvLen; ++hvK) {
		HvyU@ hvU = gHvyU[hvK];
		if (!hvU.raid || hvU.ret)
			continue;
		CCircuitUnit@ hvC = ai.GetTeamUnit(Id(hvU.id));
		if ((hvC is null) || (hvC.circuitDef is null))
			continue;
		const AIFloat3 hvPlaceAt = HvyRing(gHvyS, hvPlace, 450.f, false, gHvyS);
		++hvPlace;
		if (hvU.tgt >= 0) {
			// its target stands: it is left alone; only the order the engine dropped is given again, to the same target
			if ((hvC.CmdQueueSize() == 0) && (ai.frame - hvU.ord >= hvResend)) {
				hvU.ord = ai.frame;
				if (hvC.CmdAttackEnemy(hvU.tgt)) {
					gHvyProgAt = ai.frame;
				} else {
					++gBsRefused;
					hvU.tgt = -1;   // the engine no longer knows it: it counts as dead
				}
			}
			if (hvU.tgt >= 0) {
				++hvOn;
				continue;
			}
		}
		int hvPk = -1;
		if (gHvyLet && hvNear[hvK] && (hvCId.length() > 0))
			hvPk = HvyPick(hvC.GetPos(ai.frame), hvCDef, hvCVal, hvCPos, hvCover, hvPickR, hvU.had);
		if (hvPk < 0) {
			// still flying in, or waiting for the rest, or nothing in reach: it goes to its place (again when the order dropped)
			if ((hvU.ordK != 2) || ((hvC.CmdQueueSize() == 0) && (ai.frame - hvU.ord >= hvResend))) {
				hvC.CmdMoveTo(hvPlaceAt);
				hvU.ord = ai.frame;
				hvU.ordK = 2;
				hvU.ordP = hvPlaceAt;
			}
			continue;
		}
		const uint hvPc = uint(hvPk);
		if (!hvC.CmdAttackEnemy(hvCId[hvPc])) {
			++gBsRefused;
			continue;
		}
		hvU.tgt = hvCId[hvPc];
		hvCover[hvPc] += Catalog::gSurfDps[int(hvC.circuitDef.id)] * 10.f;
		hvU.tpos = hvCPos[hvPc];
		hvU.over = 0.f;
		hvU.ord = ai.frame;
		hvU.ordK = 4;
		hvU.had = true;
		gHvyProgAt = ai.frame;
		++hvOn;
	}
	// the end
	string hvWhy = "";
	if (hvAlive <= 0)
		hvWhy = "empty";
	else if ((ai.frame - gHvyLaunchAt >= 10 * SECOND) && (hvOn == 0) && gHvyLet
		&& (aiEnemyMgr.GetEnemyStructCostAt(gHvyS, hvClR) <= 1.f))
		hvWhy = "clear";
	else if (ai.frame - gHvyLaunchAt >= int(ai.GetTunable("apex_raid_cap_s", TUNE_RAID_CAP_S)) * SECOND)
		hvWhy = "cap";
	else if (gHvyArr && (ai.frame - gHvyProgAt >= int(ai.GetTunable("apex_bomb_area_idle_s", TUNE_BOMB_AREA_IDLE_S)) * SECOND))
		hvWhy = "idle";
	else if (!gHvyArr && (ai.frame - gHvyLaunchAt >= hvLateF))
		hvWhy = "late";
	else if (gHvyLet && (hvOn == 0) && (hvCId.length() == 0) && (hvIn > 0))
		hvWhy = "none";
	if (hvWhy != "")
		HvyEndRun(hvWhy);
}

// The best candidate for a plane at bp: of those its fellows' fire does not already cover (over its health), else of all,
// the most valuable, shaded by distance, within maxD of it first (after a kill) and then anywhere. -1: none.
int HvyPick(const AIFloat3& in hvBp, const array<int>& in hvDef, const array<float>& in hvVal, const array<AIFloat3>& in hvPos,
	const array<float>& in hvCover, float hvMaxD, bool hvHad)
{
	const uint hvN = hvDef.length();
	for (int hvPass = 0; hvPass < 4; ++hvPass) {
		const bool hvOnlyOpen = (hvPass < 2);
		const bool hvNearOnly = hvHad && ((hvPass == 0) || (hvPass == 2));
		int hvBest = -1;
		float hvBestS = -1.f;
		for (uint hvI = 0; hvI < hvN; ++hvI) {
			const float hvD = hvPos[hvI].distance2D(hvBp);
			if (hvNearOnly && (hvD > hvMaxD))
				continue;
			if (hvOnlyOpen && !(hvCover[hvI] < Catalog::gHealth[hvDef[hvI]]))
				continue;
			const float hvS = hvVal[hvI] / (1.f + hvD / 1500.f);
			if (hvS > hvBestS) {
				hvBestS = hvS;
				hvBest = int(hvI);
			}
		}
		if (hvBest >= 0)
			return hvBest;
	}
	return -1;
}

// ---- the decision (every 5 s, while it waits) -----------------------------------------------------------

// A start the team's lead posted for this bot: its id (the frame it was posted), the start frame and the place.
void HvyReadPost()
{
	array<Id>@ hvMates = ai.GetTeamIds();
	for (uint hvI = 0; (hvMates !is null) && (hvI < hvMates.length()); ++hvI) {
		const int hvT = int(hvMates[hvI]);
		if (hvT == ai.teamId)
			continue;
		const int hvPost = int(ai.ReadTeamValue(hvT, "hvyp" + ai.teamId + "i", -1.f));
		if ((hvPost <= gHvyPostSeen) || (ai.frame - hvPost > 90 * SECOND))
			continue;
		const int hvStart = int(ai.ReadTeamValue(hvT, "hvyp" + ai.teamId + "s", -1.f));
		const AIFloat3 hvAt(ai.ReadTeamValue(hvT, "hvyp" + ai.teamId + "x", -1.f), 0.f,
			ai.ReadTeamValue(hvT, "hvyp" + ai.teamId + "z", -1.f));
		if ((hvStart < 0) || !OnMap(hvAt))
			continue;
		gHvyPostSeen = hvPost;
		gHvyPlanAt = hvStart;
		gHvyPlanP = hvAt;
		AiLog(Factory::T() + "apex: hvy-post t=" + ai.teamId + " from=t" + hvT + " start=" + ((hvStart - ai.frame) / SECOND)
			+ " at=" + int(hvAt.x) + "," + int(hvAt.z));
	}
}

void HvyDecide(int hvN, float hvHp, float hvDps, float hvCost, float hvSpd, const AIFloat3& in hvCtr)
{
	// a start posted for us, or the lead's own, when its time comes
	if (gHvyPlanAt >= 0) {
		if (ai.frame - gHvyPlanAt > 60 * SECOND) {
			gHvyPlanAt = -1;   // missed
		} else if ((ai.frame >= gHvyPlanAt) && (hvN > 0)) {
			HvyBegin(gHvyPlanP, "team");
			return;
		}
		return;
	}
	if ((ai.frame < gHvyDecideAt) || (ai.frame < gHvyCoolAt) || (hvN <= 0))
		return;
	gHvyDecideAt = ai.frame + 5 * SECOND;
	// this wing alone
	AIFloat3 hvAt;
	float hvNet = 0.f;
	const bool hvOwn = HvyBest(hvN, hvHp / float(hvN), hvDps / float(hvN), hvCost / float(hvN), hvSpd, hvCtr, hvAt, hvNet);
	if (hvOwn) {
		if (ai.frame >= gHvyPriceLogAt) {
			gHvyPriceLogAt = ai.frame + 30 * SECOND;
			AiLog(Factory::T() + "apex: hvy-price t=" + ai.teamId + " n=" + hvN + " team=" + hvN + " best=" + int(hvAt.x) + ","
				+ int(hvAt.z) + " net=" + int(hvNet) + " win=1");
		}
		HvyBegin(hvAt, "alone");
		return;
	}
	// the bot with the largest waiting wing prices for the sum of all of them
	array<Id>@ hvMates = ai.GetTeamIds();
	int hvSum = hvN;
	float hvSumHp = hvHp;
	float hvSumDps = hvDps;
	float hvSumCost = hvCost;
	float hvMinSpd = hvSpd;
	array<int> hvRecv;
	array<AIFloat3> hvRecvP;
	array<float> hvRecvSpd;
	bool hvLead = true;
	for (uint hvI = 0; (hvMates !is null) && (hvI < hvMates.length()); ++hvI) {
		const int hvT = int(hvMates[hvI]);
		if ((hvT == ai.teamId) || !HvyMateFresh(hvT))
			continue;
		const int hvTn = int(ai.ReadTeamValue(hvT, "hvyn", 0.f));
		if (hvTn <= 0)
			continue;
		if ((hvTn > hvN) || ((hvTn == hvN) && (hvT < ai.teamId)))
			hvLead = false;
		hvSum += hvTn;
		hvSumHp += ai.ReadTeamValue(hvT, "hvyhp", 0.f);
		hvSumDps += ai.ReadTeamValue(hvT, "hvydps", 0.f);
		hvSumCost += ai.ReadTeamValue(hvT, "hvycost", 0.f);
		const float hvTs = ai.ReadTeamValue(hvT, "hvyspd", 0.f);
		if ((hvTs > 0.f) && ((hvMinSpd <= 0.f) || (hvTs < hvMinSpd)))
			hvMinSpd = hvTs;
		hvRecv.insertLast(hvT);
		hvRecvP.insertLast(AIFloat3(ai.ReadTeamValue(hvT, "hvyx", -1.f), 0.f, ai.ReadTeamValue(hvT, "hvyz", -1.f)));
		hvRecvSpd.insertLast((hvTs > 0.f) ? hvTs : hvMinSpd);
	}
	if (!hvLead || (hvSum <= hvN))
		return;
	AIFloat3 hvTeamAt;
	float hvTeamNet = 0.f;
	const bool hvTeam = HvyBest(hvSum, hvSumHp / float(hvSum), hvSumDps / float(hvSum), hvSumCost / float(hvSum), hvMinSpd, hvCtr,
		hvTeamAt, hvTeamNet);
	if (ai.frame >= gHvyPriceLogAt) {
		gHvyPriceLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: hvy-price t=" + ai.teamId + " n=" + hvN + " team=" + hvSum + " best=" + int(hvTeamAt.x) + ","
			+ int(hvTeamAt.z) + " net=" + int(hvTeamNet) + " win=" + (hvTeam ? 1 : 0));
	}
	if (!hvTeam)
		return;
	// a start for each, so that all arrive within about 5 s of each other
	if (hvMinSpd <= 0.f)
		return;
	float hvMaxEta = hvCtr.distance2D(hvTeamAt) / hvMinSpd;
	for (uint hvI = 0; hvI < hvRecv.length(); ++hvI) {
		const float hvEta = (OnMap(hvRecvP[hvI]) && (hvRecvSpd[hvI] > 0.f)) ? (hvRecvP[hvI].distance2D(hvTeamAt) / hvRecvSpd[hvI]) : 0.f;
		if (hvEta > hvMaxEta)
			hvMaxEta = hvEta;
	}
	const int hvArrive = ai.frame + 10 * SECOND + int(hvMaxEta) * SECOND;
	for (uint hvI = 0; hvI < hvRecv.length(); ++hvI) {
		const float hvEta = (OnMap(hvRecvP[hvI]) && (hvRecvSpd[hvI] > 0.f)) ? (hvRecvP[hvI].distance2D(hvTeamAt) / hvRecvSpd[hvI]) : 0.f;
		const string hvKey = "hvyp" + hvRecv[hvI];
		ai.PublishTeamValue(hvKey + "s", float(hvArrive - int(hvEta) * SECOND));
		ai.PublishTeamValue(hvKey + "x", hvTeamAt.x);
		ai.PublishTeamValue(hvKey + "z", hvTeamAt.z);
		ai.PublishTeamValue(hvKey + "i", float(ai.frame));
	}
	gHvyPlanAt = hvArrive - int(hvCtr.distance2D(hvTeamAt) / hvMinSpd) * SECOND;
	gHvyPlanP = hvTeamAt;
}

// ---- the tick ---------------------------------------------------------------------------------------

void HvyLog(const string& in hvState, const AIFloat3& in hvAt, const string& in hvWhy)
{
	if ((hvState == gHvyLogState) && (ai.frame < gHvyLogAt))
		return;
	gHvyLogState = hvState;
	gHvyLogAt = ai.frame + 60 * SECOND;
	AiLog(Factory::T() + "apex: hvy-wing t=" + ai.teamId + " n=" + gHvyU.length() + " state=" + hvState + " at=" + int(hvAt.x) + ","
		+ int(hvAt.z) + " target=" + hvWhy);
}

void HvyTick()
{
	if (ai.frame < gHvyNextAt)
		return;
	gHvyNextAt = ai.frame + 2 * SECOND;
	if (!HvyOn()) {   // the switch is off or the stock army has the air: every hold is given back
		HvyQuiet();
		return;
	}
	HvyRetBar(true);
	HvyScan();
	if (gHvyU.length() == 0) {
		if (gHvyRun)
			HvyEndRun("empty");
		return;
	}
	HvyHealth();
	AIFloat3 hvDefAt;
	int hvDefKind = -1;
	bool hvDef = HvyDefFind(hvDefAt, hvDefKind);
	// Home under attack: defend, no raid priced. An army at the front or at an ally's home while our side holds it without the
	// wing (the published ratio of 172 at least 1.0): the wing prices a raid every 5 s and goes if one wins (its own, the shared
	// sum's post for it, or a start time it holds); in every other case it defends, so it never stands idle while a zone holds
	// an enemy army. Ratio under 1.0 or unknown: defend, no raid.
	// ACCEPTED: a raid, once started, leaves the front army to its own strength and is not called off by a front or ally zone.
	const bool hvMayRaid = hvDef && (hvDefKind != 0) && Military::HopOn() && (Military::gHopRatio >= 1.f);
	if (hvDef && !hvMayRaid)
		gHvyPlanAt = -1;   // a start posted earlier no longer holds: it cannot leave this defence
	if (hvDef)
		gHvyDefSeenAt = ai.frame;
	if (gHvyRun && hvDef && (hvDefKind == 0) && !gHvyCommit)   // the own base is attacked before the raid committed: it turns home
		HvyEndRun("home");
	// apex-patch (local) 206 D1: the losses count while the wing waits (also the planes left waiting while a raid is out), or fights at
	// our front or an ally's home; not at our home, not while a zone is only being kept
	if (HvtOn()) {
		bool hvtCount = true;
		if (gHvyRun)
			hvtCount = !(hvDef && (hvDefKind == 0));
		else if (hvDef)
			hvtCount = (hvDefKind != 0);
		else if (ai.frame - gHvyDefSeenAt < 5 * SECOND)
			hvtCount = false;
		HvyTurnStep(hvtCount);
	}
	int hvN;
	float hvHp, hvDps, hvCost, hvSpd;
	AIFloat3 hvCtr;
	HvyStats(hvN, hvHp, hvDps, hvCost, hvSpd, hvCtr);
	if (gHvyRun) {
		HvyRaidStep();
		if (gHvyRun) {
			HvyLog(gHvyCommit ? "commit" : "raid", gHvyS, "raid");
			// planes born or repaired while the raid is out wait: they are not on it
			AIFloat3 hvWp;
			string hvWw;
			HvyStandPoint(hvWp, hvWw);
			HvyStandOrders(hvWp);
		}
		ai.PublishTeamValue("hvyat", float(ai.frame));
		ai.PublishTeamValue("hvyn", 0.f);
	} else if (hvDef) {
		// A wing defending its own home, or with ratio under 1.0, is not counted for the shared raid (hvyn 0). One that may
		// raid is published as available (centre, health, fire of the planes not in repair), reads the lead's post, and
		// leaves the defence when a raid is decided or its posted start comes (HvyDecide begins it); else it defends.
		if (hvMayRaid) {
			HvyPublish(hvN, hvHp, hvDps, hvCost, hvSpd, hvCtr);
			HvyReadPost();
			HvyDecide(hvN, hvHp, hvDps, hvCost, hvSpd, hvCtr);
			if (gHvyRun)   // it goes now, not at the next tick
				HvyRaidStep();
		} else {
			ai.PublishTeamValue("hvyat", float(ai.frame));
			ai.PublishTeamValue("hvyn", 0.f);
		}
		if (!gHvyRun) {
			HvyDefOrders(hvDefKind);
			HvyLog("defend", hvDefAt, (hvDefKind == 0) ? "home" : ((hvDefKind == 1) ? "front" : "ally"));
		}
	} else if (ai.frame - gHvyDefSeenAt < 5 * SECOND) {
		// a zone is kept until it has been clear for 5 s: no new order, no raid priced, the planes go on as they are
		ai.PublishTeamValue("hvyat", float(ai.frame));
		ai.PublishTeamValue("hvyn", 0.f);
	} else {
		AIFloat3 hvStand;
		string hvWhy;
		HvyStandPoint(hvStand, hvWhy);
		HvyStandOrders(hvStand);
		HvyLog("wait", hvStand, hvWhy);
		HvyPublish(hvN, hvHp, hvDps, hvCost, hvSpd, hvCtr);
		HvyReadPost();
		HvyDecide(hvN, hvHp, hvDps, hvCost, hvSpd, hvCtr);
	}
	HvyRetOrders();
}

}  // namespace Air
