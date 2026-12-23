namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 184: THE T3 HEAVIES WALK INTO THEIR BASE (user 2026-12-20: "when attacking, titans juggs, behemoths and
// sol invictus are breakthrough units, they should keep walking into enemy base and attack most valuable targets like
// fusions, calamities, gantries etc. currently they attack move"; then "the target pick is within each of the units
// proximity, so a unit doesn't change target when they are far from it ... each T3 heavy should pick best targets it
// currently has in reach, while still walking to enemy bases"; spec
// docs/superpowers/specs/2026-12-20-apex-breakthrough-design.md). 172's push fight-moved whole groups: they stopped at every
// enemy on the way, 114 of them died mid-map. Now, while the team pushes (172, phase go), Titan, Juggernaut, Behemoth and
// Sol Invictus that are at the hold point, or already past it, are taken from the stock army the way 171 takes single
// units (SetScriptFree, off the task) and wait for each other: they leave when apex_bt_group are ready on the team, or
// 60 s after the first began to wait. Each bot has one heading, the enemy base area worth most to walk into (the prize
// of the valuable buildings there over the walk); each unit walks it with a plain move, its guns firing at what comes in
// range, and picks for itself the most valuable building within its own reach, which it keeps until it is gone.
// ACCEPTED: bots with different headings walk in apart; turrets on the way are walked through; a Behemoth arrives later;
// a unit a squad owns (apex_squads) is not taken; the units wait where the hold point is, not at a teammate's.
//------------------------------------------------------------------------------
const string TV_BTN = "btn";       // units of this seat waiting for the group
const string TV_BTS = "bts";       // frame its first one began to wait, -1 none
const string TV_BTG = "btg";       // frame it sent its group, for the other seats to follow

const int BT_WAIT = 0;
const int BT_OUT = 1;
const float BT_NEAR = 1500.f;      // within this of the hold point a unit is ready, and is given back when the push ends
const int BT_WAIT_S = 60;          // the first waits this long, then those there go
const int BT_FOLLOW_S = 10;        // a seat that sent its group: the others send theirs within this
const float BT_STAND = 0.8f;       // a unit within this share of its range of its target is at it
const float BT_CLUSTER = 600.f;    // valuable buildings this near one another count together
const float BT_WALK_D = 3000.f;    // added to the walk, in the value over distance of a heading
const float BT_SHIFT = 1.5f;       // another place must be worth this much more ...
const int BT_SHIFT_S = 20;         // ... for this long, to move the heading
const float BT_STUCK_M = 100.f;    // under this moved in BT_STUCK_S and not at its target: stuck
const int BT_STUCK_S = 10;
const int BT_CLEAR_S = 8;          // a stuck unit fight-moves this long
const int BT_STEP_S = 2;
const uint BT_MAXV = 96;           // valuable buildings looked at, at most (the most valuable when more are known)
const int BT_LOST_S = 20;          // in range of a target out of our sight this long: it is given up
const int BT_SKIP_S = 120;         // ... and not picked again for this long
const int BT_IDLE_S = 60;          // out with no target and nowhere to walk this long: given back
// apex-patch (local) 202: THE HEAVIES NEVER STOP WALKING (user 2026-12-20: "they are not walking to attack, they are standing still";
// "walk in a path that is near valuable targets so they keep firing while walking until the valuable things are killed or they are
// killed"; "Never stop walking"; "Add DLL aiming"; spec docs/superpowers/specs/2026-12-20-apex-heavy-walk-design.md). 184's attack
// order walked a unit to the edge of its longest range and stopped it there, firing a tenth of its guns. With apex_bt_walk a heavy
// with a target walks a ring of 8 points round it at apex_bt_ring of its main gun's range, with move orders only, and the DLL's
// CmdAimAt keeps its guns on that building. ACCEPTED: several heavies on one ring may meet (the blocked one skips a point); a
// building repaired as fast as it is shot is walked round until one of them dies; turrets near the target shoot the heavy meanwhile.
const int BT_RING_PTS = 8;         // points on a ring
const float BT_RING_NEAR = 0.6f;   // within this share of the ring's radius of its point, the next point is ordered
const float BT_RING_REACH = 1.2f;  // within this share of the ring's radius of the centre, the unit is on its ring
const int BT_AIM_S = 10;           // the aim order is sent again this often
const float BT_SHUT_REACH = 2.1f;  // with fewer than 3 ring points: on its ring (for the unseen clock) within this share of the radius

class BtUnit {
	int id = 0;
	int def = 0;
	int st = 0;                    // BT_WAIT or BT_OUT
	int taken = 0;                 // frame it began to wait
	int tId = -1;                  // its own target, an enemy unit id, -1 none
	int tDef = -1;
	AIFloat3 tPos;
	AIFloat3 hold;                 // where it waits
	AIFloat3 last;                 // its place at the last look
	int ordKind = 0;               // the order it has: 0 none, 1 walk, 2 attack, 3 fight-move to clear the way
	int ordTid = -1;
	AIFloat3 ordAt;
	AIFloat3 posAt;                // the stuck test's start
	int posFrame = 0;
	int fightUntil = -1;
	int rangeSince = -1;           // since when it stands in range of a target it cannot see
	int idleSince = -1;            // since when it has no target and is at its heading, or has none
	// apex-patch (local) 202: the ring walk; ordKind 4 = a move to a ring point (or to the target itself)
	int ringIdx = -1;              // the ring point it walks to: -1 no ring built yet, -2 built, no point reachable,
	                               // -3 fewer than 3 points reachable: it walks to and fro between shA and shB instead
	AIFloat3 shA;                  // the two places of that walk, the one it goes to now (shGoal 0 = shA, 1 = shB)
	AIFloat3 shB;
	bool shHasB = false;           // false: no second place found, it goes to shA only and the blocked rule takes over
	int shGoal = 0;
	int ringDir = 1;               // +1 or -1 round the ring
	AIFloat3 ringC;                // the ring's centre: its target, or the heading
	int ringAt = -1;               // frame it reached its ring round its target, -1 not yet
	int aimTid = -1;               // the target it was last told to aim at, and when
	int aimAt = 0;
	int blk = 0;                   // 1 after a window with too little moved
}

array<BtUnit@> gBtU;
array<int8> gBtDefSeen;
array<int8> gBtValSeen;
// the valuable buildings of theirs, this look
array<int> gBtVId, gBtVDef;
array<AIFloat3> gBtVPos;
array<float> gBtVVal;
array<float> gBtVPv;               // the prize of the cluster round each, once a look
array<int> gBtSkId, gBtSkTo;       // targets given up, and the frame each may be picked again
AIFloat3 gBtHead;                  // this bot's heading
bool gBtHeadOk = false;
bool gBtHeadFall = false;          // the heading is the middle of their side, no valuable building known
AIFloat3 gBtShiftTo;               // a place worth BT_SHIFT times the heading, since gBtShiftAt
int gBtShiftAt = -1;
int gBtStepAt = 0;
int gBtStatAt = 0;
int gBtCapAt = 0;
int gBtCapN = 0;
array<int> gBtKillSeen;            // targets counted as destroyed lately
int gBtKills = 0;
float gBtKillM = 0.f;
int gBtLostN = 0;
float gBtLostM = 0.f;
int gBtAimN = 0;                   // apex-patch (local) 202: aim orders sent, ring points skipped when blocked, fight-moves when blocked twice
int gBtPtSkip = 0;
int gBtFightN = 0;
bool gBtAimSaid = false;           // the log line that says whether the DLL has the aim order

bool BtOn()
{
	return (ai.GetTunable("apex_breakthrough", TUNE_BREAKTHROUGH) > 0.f) && HopOn();
}

bool BtHolds(int btId)
{
	for (uint btI = 0; btI < gBtU.length(); ++btI)
		if (gBtU[btI].id == btId)
			return true;
	return false;
}

string BtName(int btD)
{
	CCircuitDef@ btC = Catalog::Def(btD);
	return (btC is null) ? "?" : btC.GetName();
}

void BtLog(const string &in btEv, int btId, int btD, const AIFloat3& in btTo, float btDist)
{
	if (ai.frame >= gBtCapAt) {
		gBtCapAt = ai.frame + 60 * SECOND;
		gBtCapN = 0;
	}
	if (++gBtCapN > 40)
		return;
	AiLog(Factory::T() + "apex: breakthrough t=" + ai.teamId + " ev=" + btEv + " n=" + gBtU.length() + " u=" + btId
		+ " def=" + BtName(btD) + " to=" + int(btTo.x) + "," + int(btTo.z) + " d=" + int(btDist));
}

// the four heavies, by name
bool BtDef(const CCircuitDef@ btC)
{
	if (btC is null)
		return false;
	const int btD = int(btC.id);
	if (!Catalog::ValidId(btD))
		return false;
	if (int(gBtDefSeen.length()) <= btD)
		gBtDefSeen.resize(btD + 1);
	if (gBtDefSeen[btD] == 0) {
		const string btN = btC.GetName();
		const bool btIs = ((btN == "armbanth") || (btN == "corkorg") || (btN == "corjugg") || (btN == "legeheatraymech"))
			&& btC.IsMobile() && !btC.IsAbleToFly() && Catalog::gHitsLand[btD] && !Market::IsNavyDef(btD);
		gBtDefSeen[btD] = btIs ? 1 : -1;
	}
	return gBtDefSeen[btD] > 0;
}

// the reach of its main gun on land: the surface weapon's (gLandRange), else the longest
float BtRange(int btD)
{
	float btR = Catalog::gLandRange[btD];
	if (btR <= 0.f)
		btR = Catalog::gMaxRange[btD];
	return (btR > 100.f) ? btR : 400.f;
}

// what is worth walking into their base for: fusions, long-range cannons, silos, anti-nukes, advanced labs and gantries.
// By catalog numbers, not by our own tree: their faction's defs may be none of ours.
bool BtValDef(int btD)
{
	if (!Catalog::ValidId(btD))
		return false;
	if (int(gBtValSeen.length()) <= btD)
		gBtValSeen.resize(btD + 1);
	if (gBtValSeen[btD] == 0) {
		bool btV = false;
		if (!Catalog::gMobile[btD] && !Catalog::gFlyer[btD] && !Catalog::gFloater[btD] && !Catalog::gSub[btD]
			&& !Catalog::gNeedWater[btD])
		{
			const float btCost = Catalog::gCostM[btD];
			if (Catalog::gAntiNuke[btD])
				btV = true;
			else if (Catalog::gStock[btD] && (btCost >= 1000.f))
				btV = true;   // a silo
			else if (Catalog::gMakeE[btD] >= 400.f)
				btV = true;   // a fusion
			else if ((Catalog::gBuildsList[btD].length() > 0) && (btCost >= 1000.f))
				btV = true;   // an advanced lab or a gantry
			else if (Catalog::gHitsLand[btD] && (Catalog::gMaxRange[btD] >= 2000.f) && (Catalog::gDps[btD] > 0.f))
				btV = true;   // a long-range cannon
		}
		gBtValSeen[btD] = btV ? 1 : -1;
	}
	return gBtValSeen[btD] > 0;
}

bool BtTaskOk(CCircuitUnit@ btU)
{
	IUnitTask@ btT = btU.task;
	if (btT is null)
		return true;
	const int btTy = btT.GetType();
	if (btTy == Task::Type::IDLE)
		return true;
	if (btTy != Task::Type::FIGHTER)
		return false;
	const int btFt = btT.GetFightType();
	return (btFt == Task::FightType::DEFEND) || (btFt == Task::FightType::ATTACK) || (btFt == Task::FightType::RAID);
}

// the units waiting: how many, and the frame the first began
void BtWaiting(int &out btN, int &out btFirst)
{
	btN = 0;
	btFirst = -1;
	for (uint btI = 0; btI < gBtU.length(); ++btI) {
		if (gBtU[btI].st != BT_WAIT)
			continue;
		++btN;
		if ((btFirst < 0) || (gBtU[btI].taken < btFirst))
			btFirst = gBtU[btI].taken;
	}
}

void BtPublish()
{
	int btN = 0, btF = -1;
	BtWaiting(btN, btF);
	ai.PublishTeamValue(TV_BTN, float(btN));
	ai.PublishTeamValue(TV_BTS, float(btF));
}

// given back to the stock army: stop first, or a stock-controlled unit's script order is dropped
void BtRelease(uint btI, const string &in btWhy)
{
	BtUnit@ btB = gBtU[btI];
	CCircuitUnit@ btU = ai.GetTeamUnit(Id(btB.id));
	if (btU !is null) {
		btU.CmdStop();
		btU.SetScriptFree(false);
	}
	BtLog("back " + btWhy, btB.id, btB.def, btB.last, gHopAtOk ? btB.last.distance2D(gHopAt) : 0.f);
	gBtU.removeAt(btI);
}

void BtReleaseAll(const string &in btWhy)
{
	while (gBtU.length() > 0)
		BtRelease(gBtU.length() - 1, btWhy);
	gBtHeadOk = false;
	gBtShiftAt = -1;
}

// every tick: forget the dead, and let go of a unit the DLL gave a task
void BtForget()
{
	for (int btI = int(gBtU.length()) - 1; btI >= 0; --btI) {
		BtUnit@ btB = gBtU[uint(btI)];
		CCircuitUnit@ btU = ai.GetTeamUnit(Id(btB.id));
		if ((btU is null) || (btU.circuitDef is null)) {
			++gBtLostN;
			if (Catalog::ValidId(btB.def))
				gBtLostM += Catalog::gCostM[btB.def];
			BtLog("lost", btB.id, btB.def, btB.last, gHopAtOk ? btB.last.distance2D(gHopAt) : 0.f);
			gBtU.removeAt(uint(btI));
			continue;
		}
		btB.last = btU.GetPos(ai.frame);
		IUnitTask@ btT = btU.task;
		if ((btT !is null) && (btT.GetType() != Task::Type::IDLE)) {
			// 202: a unit that was told to aim keeps that set target when handed back; only that is cancelled, as a stop would
			// also drop the orders its new task has given it
			if ((btB.aimTid >= 0) && (ai.GetTunable("apex_bt_walk", TUNE_BT_WALK) > 0.f))
				BtAimAt(btU, -1);
			btU.SetScriptFree(false);
			BtLog("back taken", btB.id, btB.def, btB.last, 0.f);
			gBtU.removeAt(uint(btI));
		}
	}
}

// the push ended: those still waiting, and those out within BT_NEAR of the hold point, go back to the stock army
void BtBack()
{
	for (int btI = int(gBtU.length()) - 1; btI >= 0; --btI) {
		BtUnit@ btB = gBtU[uint(btI)];
		if (btB.st == BT_WAIT)
			BtRelease(uint(btI), "wait");
		else if (gHopAtOk && (btB.last.distance2D(gHopAt) <= BT_NEAR))
			BtRelease(uint(btI), "ended");
	}
}

void BtTake(CCircuitUnit@ btU, const AIFloat3& in btP, bool btHome)
{
	BtUnit@ btB = BtUnit();
	btB.id = int(btU.id);
	btB.def = int(btU.circuitDef.id);
	btB.taken = ai.frame;
	btB.last = btP;
	btB.posAt = btP;
	btB.posFrame = ai.frame;
	btB.hold = btHome ? gHopAt : btP;
	btB.st = btHome ? BT_WAIT : BT_OUT;   // 184 fixup: one already past the hold point walks in at once
	gBtU.insertLast(btB);
	btU.SetScriptFree(true);   // first: the DLL drops RemoveUnit on a stock-controlled unit's fighter task
	IUnitTask@ btT = btU.task;
	if ((btT !is null) && (btT.GetType() != Task::Type::IDLE))
		btT.RemoveUnit(btU);
	if (btHome) {
		AIFloat3 btTo = btB.hold;
		btTo.y = ai.GetElevationAt(btTo);
		btU.CmdMoveTo(btTo);   // replaces the group's fight-move: it waits here
	}
	BtLog(btHome ? "take" : "take out", btB.id, btB.def, btB.hold, btP.distance2D(gHopAt));
}

// during the push: a heavy at the hold point or past it, free of every other layer of ours, waits for the group
bool BtTakeReady()
{
	bool btOut = false;
	const float btAhead = gHopAt.distance2D(gHopTo);
	for (uint btI = 0; btI < gCombatId.length(); ++btI) {
		const int btId = gCombatId[btI];
		if (BtHolds(btId) || (gHopRU.find(btId) >= 0))
			continue;
		CCircuitUnit@ btU = ai.GetTeamUnit(Id(btId));
		if ((btU is null) || !BtDef(btU.circuitDef))
			continue;
		if (GgcOther(btId) || GgcHolds(btU) || btU.IsSquadOwned() || !BtTaskOk(btU))   // a squad's unit refuses script orders
			continue;
		const AIFloat3 btP = btU.GetPos(ai.frame);
		if (!OnMap(btP))
			continue;
		const bool btHome = btP.distance2D(gHopAt) <= BT_NEAR;
		if (!btHome && (btP.distance2D(gHopTo) >= btAhead))
			continue;
		if (!ai.GroundConnected(btP, gHopTo))
			continue;
		BtTake(btU, btP, btHome);
		if (!btHome)
			btOut = true;
	}
	// a unit waiting stands where it was told; one that is back near its place with no order goes to it
	for (uint btI = 0; btI < gBtU.length(); ++btI) {
		BtUnit@ btB = gBtU[btI];
		if ((btB.st != BT_WAIT) || (btB.last.distance2D(btB.hold) <= 300.f))
			continue;
		if (ai.frame - btB.posFrame < 10 * SECOND)   // a crowd at the point stops short: one order in ten seconds
			continue;
		CCircuitUnit@ btU = ai.GetTeamUnit(Id(btB.id));
		if ((btU is null) || (btU.CmdQueueSize() > 0))
			continue;
		btB.posFrame = ai.frame;
		AIFloat3 btTo = btB.hold;
		btTo.y = ai.GetElevationAt(btTo);
		btU.CmdMoveTo(btTo);
	}
	return btOut;
}

// the team's decision, the same numbers on every seat: apex_bt_group ready, or the first has waited BT_WAIT_S, or a seat
// sent its group a moment ago. Returns true when this seat's waiting units left.
bool BtGo()
{
	int btOwn = 0, btOwnF = -1;
	BtWaiting(btOwn, btOwnF);
	if (btOwn == 0)
		return false;
	int btN = btOwn;
	int btFirst = btOwnF;
	bool btFollow = false;
	array<Id>@ btMates = ai.GetTeamIds();
	for (uint btI = 0; (btMates !is null) && (btI < btMates.length()); ++btI) {
		const int btT = int(btMates[btI]);
		if ((btT == ai.teamId) || !HopFresh(btT, TV_HOPB, 15))
			continue;
		btN += int(ai.ReadTeamValue(btT, TV_BTN, 0.f) + 0.5f);
		const float btS = ai.ReadTeamValue(btT, TV_BTS, -1.f);
		if ((btS >= 0.f) && ((btFirst < 0) || (int(btS) < btFirst)))
			btFirst = int(btS);
		if (HopFresh(btT, TV_BTG, BT_FOLLOW_S))
			btFollow = true;
	}
	const int btGroup = int(ai.GetTunable("apex_bt_group", TUNE_BT_GROUP) + 0.5f);
	if (!btFollow && (btN < btGroup) && !((btFirst >= 0) && (ai.frame - btFirst >= BT_WAIT_S * SECOND)))
		return false;
	ai.PublishTeamValue(TV_BTG, float(ai.frame));
	for (uint btI = 0; btI < gBtU.length(); ++btI) {
		BtUnit@ btB = gBtU[btI];
		if (btB.st != BT_WAIT)
			continue;
		btB.st = BT_OUT;
		btB.ordKind = 0;
		btB.posAt = btB.last;
		btB.posFrame = ai.frame;
		BtLog("go", btB.id, btB.def, gHopTo, btB.last.distance2D(gHopTo));
	}
	return true;
}

// a target given up lately, not picked again before its frame
bool BtSkipped(int btId)
{
	for (uint btI = 0; btI < gBtSkId.length(); ++btI)
		if ((gBtSkId[btI] == btId) && (ai.frame < gBtSkTo[btI]))
			return true;
	return false;
}

// their valuable buildings as we know them: seen or remembered, not dead, not a ghost where our sight shows an empty place.
// At most BT_MAXV, the most valuable.
void BtScan()
{
	gBtVId.resize(0);
	gBtVDef.resize(0);
	gBtVPos.resize(0);
	gBtVVal.resize(0);
	for (int btK = int(gBtSkId.length()) - 1; btK >= 0; --btK) {
		if (ai.frame >= gBtSkTo[uint(btK)]) {
			gBtSkId.removeAt(uint(btK));
			gBtSkTo.removeAt(uint(btK));
		}
	}
	const AIFloat3 btFoe = Air::NaFoe();
	const float btInc = Air::NaSpotInc();
	const int btTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int btE = 0; btE < btTotal; ++btE) {
		const int btD = aiEnemyMgr.GetEnemyUnitDefAt(btE);
		if (!BtValDef(btD))
			continue;
		const int btLos = aiEnemyMgr.GetEnemyUnitLosAt(btE);
		if ((btLos < 0) || ((btLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 btEp = aiEnemyMgr.GetEnemyUnitPosAt(btE);
		if (!OnMap(btEp) || (((btLos & 1) == 0) && ai.IsPosInLos(btEp)))
			continue;
		const int btId = int(aiEnemyMgr.GetEnemyUnitIdAt(btE));
		if (BtSkipped(btId))
			continue;
		const float btV = Air::NaPrizeOf(btD, btEp, btFoe, btInc);
		if (gBtVId.length() < BT_MAXV) {
			gBtVId.insertLast(btId);
			gBtVDef.insertLast(btD);
			gBtVPos.insertLast(btEp);
			gBtVVal.insertLast(btV);
			continue;
		}
		uint btLow = 0;
		for (uint btI = 1; btI < gBtVVal.length(); ++btI)
			if (gBtVVal[btI] < gBtVVal[btLow])
				btLow = btI;
		if (btV <= gBtVVal[btLow])
			continue;
		gBtVId[btLow] = btId;
		gBtVDef[btLow] = btD;
		gBtVPos[btLow] = btEp;
		gBtVVal[btLow] = btV;
	}
	gBtVPv.resize(0);
	for (uint btI = 0; btI < gBtVPos.length(); ++btI)
		gBtVPv.insertLast(BtPlaceVal(gBtVPos[btI]));
}

// the prize of the valuable buildings within BT_CLUSTER of a place
float BtPlaceVal(const AIFloat3& in btP)
{
	float btS = 0.f;
	for (uint btI = 0; btI < gBtVPos.length(); ++btI)
		if (gBtVPos[btI].distance2D(btP) <= BT_CLUSTER)
			btS += gBtVVal[btI];
	return btS;
}

void BtSetHead(const AIFloat3& in btP, bool btFall, const string &in btWhy, const AIFloat3& in btMid)
{
	gBtHead = btP;
	gBtHeadOk = true;
	gBtHeadFall = btFall;
	gBtShiftAt = -1;
	BtLog("heading " + btWhy, 0, 0, btP, btP.distance2D(btMid));
}

// the middle of their side, or the push target, when no valuable building is known
bool BtFallback(const AIFloat3& in btMid, AIFloat3& out btP)
{
	AIFloat3 btF;
	if (Front::FoeMid(btF) && ai.GroundConnected(btMid, btF)) {
		btP = btF;
		return true;
	}
	if (gHopToOk && ai.GroundConnected(btMid, gHopTo)) {
		btP = gHopTo;
		return true;
	}
	return false;
}

// This bot's heading: the place whose valuable buildings are worth most over the walk to it. It is kept until nothing
// valuable is left there, or another is worth BT_SHIFT times as much for BT_SHIFT_S.
void BtHeading(const AIFloat3& in btMid)
{
	array<float> btScore;
	for (uint btI = 0; btI < gBtVPos.length(); ++btI)
		btScore.insertLast(gBtVPv[btI] / (gBtVPos[btI].distance2D(btMid) + BT_WALK_D));
	int btBest = -1;
	array<int> btSkip;
	for (int btTry = 0; (btTry < 8) && (btBest < 0); ++btTry) {
		int btB = -1;
		for (uint btI = 0; btI < btScore.length(); ++btI) {
			if (btSkip.find(int(btI)) >= 0)
				continue;
			if ((btB < 0) || (btScore[btI] > btScore[uint(btB)]))
				btB = int(btI);
		}
		if (btB < 0)
			break;
		if (ai.GroundConnected(btMid, gBtVPos[uint(btB)]))
			btBest = btB;
		else
			btSkip.insertLast(btB);
	}
	const bool btHas = gBtHeadOk && !gBtHeadFall && (BtPlaceVal(gBtHead) > 0.f);
	if (btBest >= 0) {
		const AIFloat3 btTo = gBtVPos[uint(btBest)];
		if (!btHas) {
			BtSetHead(btTo, false, "new", btMid);
			return;
		}
		const float btCur = BtPlaceVal(gBtHead) / (gBtHead.distance2D(btMid) + BT_WALK_D);
		if ((btScore[uint(btBest)] >= BT_SHIFT * btCur) && (btTo.distance2D(gBtHead) > BT_CLUSTER)) {
			if ((gBtShiftAt < 0) || (btTo.distance2D(gBtShiftTo) > BT_CLUSTER)) {
				gBtShiftAt = ai.frame;
				gBtShiftTo = btTo;
			} else if (ai.frame - gBtShiftAt >= BT_SHIFT_S * SECOND) {
				BtSetHead(btTo, false, "shift", btMid);
			}
		} else {
			gBtShiftAt = -1;
		}
		return;
	}
	gBtShiftAt = -1;
	if (btHas || (gBtHeadOk && gBtHeadFall))
		return;
	AIFloat3 btF;
	if (BtFallback(btMid, btF))
		BtSetHead(btF, true, "mid", btMid);
}

// is the building gone: dead, or remembered where our sight now shows nothing
bool BtTargetGone(int btTid, const AIFloat3& in btTp)
{
	const int btLos = aiEnemyMgr.GetEnemyUnitLos(btTid);
	if ((btLos < 0) || ((btLos & (8 | 32 | 64)) != 0))
		return true;
	return ((btLos & 1) == 0) && ai.IsPosInLos(btTp);
}

// a target that is gone: counted once, whoever of ours saw it go
void BtKill(BtUnit@ btB, const AIFloat3& in btP)
{
	if (gBtKillSeen.find(btB.tId) < 0) {
		gBtKillSeen.insertLast(btB.tId);
		if (gBtKillSeen.length() > 64)
			gBtKillSeen.removeAt(0);
		++gBtKills;
		if (Catalog::ValidId(btB.tDef))
			gBtKillM += Catalog::gCostM[btB.tDef];
	}
	// apex-patch (local) 202: the seconds since it reached its ring (ringAt is only set with apex_bt_walk)
	string btRs = "";
	if (btB.ringAt >= 0)
		btRs = " rs=" + ((ai.frame - btB.ringAt) / SECOND);
	BtLog("kill" + btRs, btB.id, btB.tDef, btB.tPos, btP.distance2D(btB.tPos));
}

// apex-patch (local) 202: does the DLL have the aim order. The word is defined by the DLL's script builder (aimorder.patch); without it
// the block is left out, the bots load, and the guns choose for themselves.
bool BtAimHas()
{
	bool btHas = false;
#if APEX_AIM_ORDER
	btHas = true;
#endif
	return btHas;
}

// keep the unit's guns on one enemy while it walks; false when the DLL lacks the order or refuses it.
// btTid -1 cancels the unit's set target (the DLL: a negative id; the gadget leaves the move order alone)
bool BtAimAt(CCircuitUnit@ btU, int btTid)
{
	if ((btU is null) || (btTid < -1))
		return false;
	bool btOk = false;
#if APEX_AIM_ORDER
	btOk = btU.CmdAimAt(btTid);
#endif
	return btOk;
}

// the ring's radius for a heavy whose main gun reaches btRng
float BtRingR(float btRng)
{
	float btF = ai.GetTunable("apex_bt_ring", TUNE_BT_RING);
	if (btF < 0.1f)
		btF = 0.1f;
	if (btF > 0.9f)
		btF = 0.9f;
	return btF * btRng;
}

AIFloat3 BtRingPt(const AIFloat3& in btC, float btR, int btK)
{
	const float btA = float(btK) * (6.2831853f / float(BT_RING_PTS));
	return AIFloat3(btC.x + btR * cos(btA), 0.f, btC.z + btR * sin(btA));
}

// the next point from btFrom in direction btDir that is on the map and reachable on the ground from btP; -1 none
// (a full turn ends at btFrom itself, so a lone reachable point is returned again)
int BtRingNext(const AIFloat3& in btC, float btR, const AIFloat3& in btP, int btFrom, int btDir)
{
	for (int btS = 1; btS <= BT_RING_PTS; ++btS) {
		const int btK = (((btFrom + btDir * btS) % BT_RING_PTS) + BT_RING_PTS) % BT_RING_PTS;
		const AIFloat3 btQ = BtRingPt(btC, btR, btK);
		if (OnMap(btQ) && ai.GroundConnected(btP, btQ))
			return btK;
	}
	return -1;
}

// a new ring round btC: it enters at the reachable point nearest to the unit and goes the way that needs the smaller turn
void BtRingBuild(BtUnit@ btB, const AIFloat3& in btP, const AIFloat3& in btC, float btR)
{
	btB.ringC = btC;
	btB.ordKind = 0;
	btB.posAt = btP;
	btB.posFrame = ai.frame;
	btB.blk = 0;
	int btE = -1;
	float btEd = 0.f;
	int btCnt = 0;
	int btR1 = -1;
	int btR2 = -1;
	for (int btK = 0; btK < BT_RING_PTS; ++btK) {
		const AIFloat3 btQ = BtRingPt(btC, btR, btK);
		if (!OnMap(btQ) || !ai.GroundConnected(btP, btQ))
			continue;
		++btCnt;
		if (btR1 < 0)
			btR1 = btK;
		else if (btR2 < 0)
			btR2 = btK;
		const float btD = btQ.distance2D(btP);
		if ((btE < 0) || (btD < btEd)) {
			btE = btK;
			btEd = btD;
		}
	}
	if (btCnt == 0) {
		btB.ringIdx = -2;   // the walk to the target itself; the blocked rule (window never reset there) can still fire
		return;
	}
	if (btCnt < 3) {
		// one or two points: no ring to walk round (one point is a place to stand, two flip every step). Walk to and fro between
		// the nearest point and a second place instead: the same bearing at 1.8 R (0.81 of the range when R is 0.45), else the
		// other point's bearing, else where the unit is now when that is 0.8 R from the first. The two arrival circles
		// (BtShutArr) may not overlap, or the place is not used.
		btB.ringIdx = -3;
		btB.shGoal = 0;
		btB.shHasB = false;
		btB.shA = BtRingPt(btC, btR, btE);
		const float btArr = BtShutArr(btR);
		const int btOth = (btE == btR1) ? btR2 : btR1;
		for (int btTry = 0; (btTry < 3) && !btB.shHasB; ++btTry) {
			AIFloat3 btCand = btP;
			if (btTry == 0) {
				btCand = BtRingPt(btC, 1.8f * btR, btE);
			} else if (btTry == 1) {
				if (btOth < 0)
					continue;
				btCand = BtRingPt(btC, 1.8f * btR, btOth);
			} else if ((btCand.distance2D(btB.shA) < 0.8f * btR) || (btCand.distance2D(btC) > 1.8f * btR)) {
				continue;   // too near the first place, or so far out that it would walk away from the target
			}
			if ((btTry < 2) && (!OnMap(btCand) || !ai.GroundConnected(btP, btCand)))
				continue;
			if (btCand.distance2D(btB.shA) <= 2.f * btArr)
				continue;
			btB.shB = btCand;
			btB.shHasB = true;
		}
		return;
	}
	btB.ringIdx = btE;
	btB.ringDir = 1;
	const AIFloat3 btEp = BtRingPt(btC, btR, btE);
	const float btVx = btEp.x - btP.x;
	const float btVz = btEp.z - btP.z;
	const float btVl = sqrt(btVx * btVx + btVz * btVz);
	if (btVl < 1.f)
		return;
	float btBestCos = -2.f;
	for (int btS = 0; btS < 2; ++btS) {
		const int btDir = (btS == 0) ? 1 : -1;
		const int btN = BtRingNext(btC, btR, btP, btE, btDir);
		if (btN < 0)
			continue;
		const AIFloat3 btNp = BtRingPt(btC, btR, btN);
		const float btWx = btNp.x - btEp.x;
		const float btWz = btNp.z - btEp.z;
		const float btWl = sqrt(btWx * btWx + btWz * btWz);
		if (btWl < 1.f)
			continue;
		const float btCos = (btVx * btWx + btVz * btWz) / (btVl * btWl);
		if (btCos > btBestCos) {
			btBestCos = btCos;
			btB.ringDir = btDir;
		}
	}
}

// the arrival radius of the to-and-fro walk: 0.3 R, at least 100 (a step covers at most 90, so a step lands inside it)
float BtShutArr(float btR)
{
	const float btA = 0.3f * btR;
	return (btA > 100.f) ? btA : 100.f;
}

// the next ring point. true: it is another point, and the window restarts. When there is none other the window is not touched
// (so the blocked rule can fire), whoever asks.
bool BtRingAdvance(BtUnit@ btB, const AIFloat3& in btP, float btR)
{
	const int btN = BtRingNext(btB.ringC, btR, btP, btB.ringIdx, btB.ringDir);
	if ((btN < 0) || (btN == btB.ringIdx))
		return false;
	btB.ringIdx = btN;
	btB.posAt = btP;
	btB.posFrame = ai.frame;
	return true;
}

// a new target, or none: nothing of the old ring, aim or window is kept
void BtWalkReset(BtUnit@ btB, const AIFloat3& in btP)
{
	btB.ringIdx = -1;
	btB.ringAt = -1;
	btB.aimTid = -1;
	btB.blk = 0;
	btB.posAt = btP;
	btB.posFrame = ai.frame;
}

// the idle test, shared by 184's rule and the ring walk: true after BT_IDLE_S of being idle
bool BtIdleFor(BtUnit@ btB, bool btIdle)
{
	if (!btIdle) {
		btB.idleSince = -1;
		return false;
	}
	if (btB.idleSince < 0)
		btB.idleSince = ai.frame;
	return ai.frame - btB.idleSince >= BT_IDLE_S * SECOND;
}

// apex-patch (local) 202: the walk of one unit out. With a target: a ring round it; with none: the heading, and the ring round the
// heading once it is there. Move orders only, the ordered point always changes before the unit gets to the old one.
// true: it was sent to fight-move (blocked twice running), the step ends
bool BtWalkStep(BtUnit@ btB, CCircuitUnit@ btU, const AIFloat3& in btP, float btRng)
{
	const float btR = BtRingR(btRng);
	const bool btRingMode = (btB.tId >= 0) || (gBtHeadOk && (btP.distance2D(gBtHead) <= BT_RING_REACH * btR));
	if (!btRingMode && !gBtHeadOk) {
		btB.ringIdx = -1;      // nothing to walk to: the window is not counted
		btB.posAt = btP;
		btB.posFrame = ai.frame;
		return false;
	}
	AIFloat3 btC = gBtHead;
	if (btB.tId >= 0)
		btC = btB.tPos;
	if (!btRingMode)
		btB.ringIdx = -1;
	else if ((btB.ringIdx == -1) || (btB.ringC.distance2D(btC) > 200.f))
		BtRingBuild(btB, btP, btC, btR);   // a new target or heading: a new ring and window
	const float btDist = btP.distance2D(btC);
	if ((btB.tId >= 0) && (btB.ringAt < 0) && (btDist <= BT_RING_REACH * btR)) {
		btB.ringAt = ai.frame;
		BtLog("ring", btB.id, btB.def, btB.tPos, btDist);
	}
	// the guns on the building, once per target and again every BT_AIM_S in case it was dropped. Only an order the DLL took is
	// remembered (aimTid, aimAt) and counted; a refusal is tried again next step, and the old DLL (BtAimHas false) is not asked.
	if (BtAimHas() && (btB.tId >= 0) && (btDist <= btRng)
		&& ((btB.aimTid != btB.tId) || (ai.frame - btB.aimAt >= BT_AIM_S * SECOND)))
	{
		if (BtAimAt(btU, btB.tId)) {
			btB.aimTid = btB.tId;
			btB.aimAt = ai.frame;
			++gBtAimN;
		}
	}
	// blocked: under BT_STUCK_M moved in a full window. First the next ring point (or the walk again); the second window running,
	// a fight-move for BT_CLEAR_S. Being in range of the target does not matter.
	if (ai.frame - btB.posFrame >= BT_STUCK_S * SECOND) {
		if (btP.distance2D(btB.posAt) >= BT_STUCK_M) {
			btB.blk = 0;
			btB.posAt = btP;
			btB.posFrame = ai.frame;
		} else if (btB.blk == 0) {
			btB.blk = 1;
			if ((btB.ringIdx >= 0) && BtRingAdvance(btB, btP, btR)) {
				++gBtPtSkip;
			} else if ((btB.ringIdx == -3) && btB.shHasB) {
				// the other place, unless the unit stands at it: that would read as an arrival below and restart the window
				AIFloat3 btOp = btB.shA;
				if (btB.shGoal == 0)
					btOp = btB.shB;
				if (btP.distance2D(btOp) > BtShutArr(btR)) {
					btB.shGoal = 1 - btB.shGoal;
					++gBtPtSkip;
				}
			}
			btB.posAt = btP;   // a new window either way; with no other point or place the walk is ordered again
			btB.posFrame = ai.frame;
			btB.ordKind = 0;
			BtLog("blocked", btB.id, btB.def, btC, btDist);
		} else {
			btB.blk = 0;
			btB.posAt = btP;
			btB.posFrame = ai.frame;
			AIFloat3 btFt = btC;
			btFt.y = ai.GetElevationAt(btFt);
			btU.CmdFightTo(btFt);
			btB.fightUntil = ai.frame + BT_CLEAR_S * SECOND;
			btB.ordKind = 3;
			++gBtFightN;
			BtLog("stuck", btB.id, btB.def, btFt, btDist);
			return true;
		}
	}
	const int btQ = btU.CmdQueueSize();
	if (!btRingMode) {
		// the walk to the heading, as in 184
		if ((btB.ordKind != 1) || (btB.ordAt.distance2D(gBtHead) > 200.f)
			|| ((btQ == 0) && (btP.distance2D(gBtHead) > 150.f)))
		{
			if ((btB.ordKind == 1) && (btB.ordAt.distance2D(gBtHead) > 200.f)) {
				btB.posAt = btP;   // a new heading: the window restarts
				btB.posFrame = ai.frame;
				btB.blk = 0;
			}
			AIFloat3 btTo = gBtHead;
			btTo.y = ai.GetElevationAt(btTo);
			btU.CmdMoveTo(btTo);
			btB.ordKind = 1;
			btB.ordAt = gBtHead;
		}
		return false;
	}
	// on the ring: the next point is ordered before the unit gets to this one (0.6 of the radius; the fastest unit covers 90 in a step)
	// (an advance that finds no other point leaves the window alone)
	if ((btB.ringIdx >= 0) && (btP.distance2D(BtRingPt(btB.ringC, btR, btB.ringIdx)) <= BT_RING_NEAR * btR)) {
		if (BtRingAdvance(btB, btP, btR))
			btB.blk = 0;
	}
	AIFloat3 btGo = btC;   // no point reachable: the centre itself
	if (btB.ringIdx >= 0) {
		btGo = BtRingPt(btB.ringC, btR, btB.ringIdx);
	} else if (btB.ringIdx == -3) {
		// to and fro between two places: at the one it was sent to, the other is ordered (arrival circle BtShutArr, a step lands
		// inside it); with no second place nothing changes on arrival and the window is not reset, so the blocked rule fires
		btGo = btB.shA;
		if (btB.shGoal != 0)
			btGo = btB.shB;
		if (btB.shHasB && (btP.distance2D(btGo) <= BtShutArr(btR))) {
			btB.shGoal = 1 - btB.shGoal;
			btB.blk = 0;
			btB.posAt = btP;
			btB.posFrame = ai.frame;
			btGo = btB.shA;
			if (btB.shGoal != 0)
				btGo = btB.shB;
		}
	}
	btGo.y = ai.GetElevationAt(btGo);
	// a unit that attacked before (ordKind 2) has ordKind != 4, so the move below replaces its attack order
	if ((btB.ordKind != 4) || (btB.ordAt.distance2D(btGo) > 1.f) || ((btQ == 0) && (btP.distance2D(btGo) > 100.f))) {
		btU.CmdMoveTo(btGo);
		btB.ordKind = 4;
		btB.ordAt = btGo;
	}
	return false;
}

// one unit out: keep its target or pick the most valuable building in its reach; attack it, else walk the heading
// true: it has had nothing to do for BT_IDLE_S, give it back
bool BtUnitStep(BtUnit@ btB)
{
	CCircuitUnit@ btU = ai.GetTeamUnit(Id(btB.id));
	if (btU is null)
		return false;
	const AIFloat3 btP = btU.GetPos(ai.frame);
	if (!OnMap(btP))
		return false;
	const float btRng = BtRange(btB.def);
	const bool btWalk = ai.GetTunable("apex_bt_walk", TUNE_BT_WALK) > 0.f;   // apex-patch (local) 202: 0 = 184 exactly
	if (btB.fightUntil >= 0) {
		if (ai.frame < btB.fightUntil)
			return false;
		btB.fightUntil = -1;
		btB.ordKind = 0;
		btB.posAt = btP;
		btB.posFrame = ai.frame;
	}
	bool btDrop = false;   // 202: it had a target it was told to aim at, and that target is gone or given up this step
	// its target stays until it is destroyed or turns out to be gone; nothing better elsewhere changes it
	// (asked of the enemy list itself: one that only fell off our capped list is still its target)
	if ((btB.tId >= 0) && BtTargetGone(btB.tId, btB.tPos)) {
		BtKill(btB, btP);
		btB.tId = -1;
		btB.ordKind = 0;
		btB.rangeSince = -1;
		if (btWalk) {
			btDrop = btDrop || (btB.aimTid >= 0);
			BtWalkReset(btB, btP);   // 202: a new target or heading, and the window restarts
		}
	}
	// a target we cannot see, shot at for BT_LOST_S from within range, may be dead unseen: given up, the walk goes on
	// (202: the clock starts when the unit is on its ring round it, within BT_RING_REACH of the ring's radius, not at its gun range)
	float btSee = btRng;
	if (btWalk)
		btSee = ((btB.ringIdx == -3) ? BT_SHUT_REACH : BT_RING_REACH) * BtRingR(btRng);   // to and fro: it is 1.8 R out at times
	if (btB.tId >= 0) {
		if ((btP.distance2D(btB.tPos) <= btSee) && !ai.IsPosInLos(btB.tPos)) {
			if (btB.rangeSince < 0) {
				btB.rangeSince = ai.frame;
			} else if (ai.frame - btB.rangeSince >= BT_LOST_S * SECOND) {
				gBtSkId.insertLast(btB.tId);
				gBtSkTo.insertLast(ai.frame + BT_SKIP_S * SECOND);
				BtLog("skip", btB.id, btB.tDef, btB.tPos, btP.distance2D(btB.tPos));
				btB.tId = -1;
				btB.ordKind = 0;
				btB.rangeSince = -1;
				if (btWalk) {
					btDrop = btDrop || (btB.aimTid >= 0);
					BtWalkReset(btB, btP);
				}
			}
		} else {
			btB.rangeSince = -1;
		}
	}
	if (btB.tId < 0) {
		const float btReach = btRng + ai.GetTunable("apex_bt_reach", TUNE_BT_REACH);
		array<int> btSkip;
		int btPick = -1;
		for (int btTry = 0; (btTry < 6) && (btPick < 0); ++btTry) {
			int btBest = -1;
			float btBd = 0.f;
			for (uint btI = 0; btI < gBtVId.length(); ++btI) {
				if ((btSkip.find(int(btI)) >= 0) || BtSkipped(gBtVId[btI]))
					continue;
				const float btD = gBtVPos[btI].distance2D(btP);
				if (btD > btReach)
					continue;
				if ((btBest < 0) || (gBtVVal[btI] > gBtVVal[uint(btBest)])
					|| ((gBtVVal[btI] == gBtVVal[uint(btBest)]) && (btD < btBd)))
				{
					btBest = int(btI);
					btBd = btD;
				}
			}
			if (btBest < 0)
				break;
			if (ai.GroundConnected(btP, gBtVPos[uint(btBest)]))
				btPick = btBest;
			else
				btSkip.insertLast(btBest);
		}
		if (btPick >= 0) {
			btB.tId = gBtVId[uint(btPick)];
			btB.tDef = gBtVDef[uint(btPick)];
			btB.tPos = gBtVPos[uint(btPick)];
			btB.ordKind = 0;
			btB.rangeSince = -1;
			if (btWalk)
				BtWalkReset(btB, btP);   // 202: a new ring, aim and window for the new target
			BtLog("target", btB.id, btB.tDef, btB.tPos, btP.distance2D(btB.tPos));
		}
	}
	// apex-patch (local) 202: with apex_bt_walk the unit walks a ring and aims; 184's attack order and stuck rule below are skipped
	if (btWalk) {
		// the old target was killed or given up and no new one was picked: its set target is cancelled once (the gadget never
		// expires a building; the DLL's CmdAimAt with -1; the move order stays)
		if (btDrop && (btB.tId < 0))
			BtAimAt(btU, -1);
		if (!gBtAimSaid) {
			gBtAimSaid = true;
			AiLog(Factory::T() + "apex: breakthrough t=" + ai.teamId + " ev=aimorder aim=" + (BtAimHas() ? 1 : 0));
		}
		if (BtWalkStep(btB, btU, btP, btRng))
			return false;
		const float btWr = BtRingR(btRng);
		return BtIdleFor(btB, (btB.tId < 0) && (!gBtHeadOk || (btP.distance2D(gBtHead) <= BT_RING_REACH * btWr)));
	}
	// stuck: little moved, and not at its target or its heading
	if (ai.frame - btB.posFrame >= BT_STUCK_S * SECOND) {
		const bool btFiring = (btB.tId >= 0) && (btP.distance2D(btB.tPos) <= BT_STAND * btRng);
		const bool btThere = (btB.tId < 0) && (!gBtHeadOk || (btP.distance2D(gBtHead) <= 150.f));
		const bool btStuck = (btP.distance2D(btB.posAt) < BT_STUCK_M) && !btFiring && !btThere;
		btB.posAt = btP;
		btB.posFrame = ai.frame;
		if (btStuck) {
			AIFloat3 btTo = gBtHead;
			if (btB.tId >= 0)
				btTo = btB.tPos;
			btTo.y = ai.GetElevationAt(btTo);
			btU.CmdFightTo(btTo);
			btB.fightUntil = ai.frame + BT_CLEAR_S * SECOND;
			btB.ordKind = 3;
			BtLog("stuck", btB.id, btB.def, btTo, btP.distance2D(btTo));
			return false;
		}
	}
	// orders only when they change, or when the unit has none left
	const int btQ = btU.CmdQueueSize();
	if (btB.tId >= 0) {
		if ((btB.ordKind != 2) || (btB.ordTid != btB.tId) || (btQ == 0)) {
			if (!btU.CmdAttackEnemy(btB.tId))
				btU.CmdAttackGround(btB.tPos);
			btB.ordKind = 2;
			btB.ordTid = btB.tId;
		}
	} else if (gBtHeadOk) {
		if ((btB.ordKind != 1) || (btB.ordAt.distance2D(gBtHead) > 200.f)
			|| ((btQ == 0) && (btP.distance2D(gBtHead) > 150.f)))
		{
			AIFloat3 btTo = gBtHead;
			btTo.y = ai.GetElevationAt(btTo);
			btU.CmdMoveTo(btTo);
			btB.ordKind = 1;
			btB.ordAt = gBtHead;
		}
	}
	const bool btIdle = (btB.tId < 0) && (!gBtHeadOk || (btP.distance2D(gBtHead) <= 150.f));
	if (!btIdle) {
		btB.idleSince = -1;
		return false;
	}
	if (btB.idleSince < 0)
		btB.idleSince = ai.frame;
	return ai.frame - btB.idleSince >= BT_IDLE_S * SECOND;
}

// every BT_STEP_S while units are out (at once when a group just left)
void BtStep(bool btForce)
{
	int btOut = 0;
	float btCx = 0.f, btCz = 0.f, btM = 0.f;
	for (uint btI = 0; btI < gBtU.length(); ++btI) {
		if (gBtU[btI].st != BT_OUT)
			continue;
		++btOut;
		btCx += gBtU[btI].last.x;
		btCz += gBtU[btI].last.z;
		if (Catalog::ValidId(gBtU[btI].def))
			btM += Catalog::gCostM[gBtU[btI].def];
	}
	if (btOut == 0) {
		gBtHeadOk = false;
		gBtShiftAt = -1;
		return;
	}
	if (!btForce && (ai.frame < gBtStepAt))
		return;
	gBtStepAt = ai.frame + BT_STEP_S * SECOND;
	BtScan();
	const AIFloat3 btMid(btCx / float(btOut), 0.f, btCz / float(btOut));
	BtHeading(btMid);
	for (int btI = int(gBtU.length()) - 1; btI >= 0; --btI)
		if ((gBtU[uint(btI)].st == BT_OUT) && BtUnitStep(gBtU[uint(btI)]))
			BtRelease(uint(btI), "done");
	if (ai.frame >= gBtStatAt) {
		gBtStatAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: breakthrough t=" + ai.teamId + " ev=stat out=" + btOut + " m=" + int(btM)
			+ " kills=" + gBtKills + " killM=" + int(gBtKillM) + " lost=" + gBtLostN + " lostM=" + int(gBtLostM)
			+ " valuable=" + gBtVId.length() + " head=" + (gBtHeadOk ? (int(gBtHead.x) + "," + int(gBtHead.z)) : "-")
			+ (gBtHeadFall ? " (mid)" : "")
			+ ((ai.GetTunable("apex_bt_walk", TUNE_BT_WALK) > 0.f)   // 202: the aim and ring numbers of this minute's log
				? (" aim=" + (BtAimHas() ? 1 : 0) + " aims=" + gBtAimN + " ptskip=" + gBtPtSkip + " fightmoves=" + gBtFightN) : ""));
	}
}

// every safety net tick, after 172's orders
void BtTick()
{
	if (!BtOn()) {
		BtReleaseAll("off");
		BtPublish();
		return;
	}
	BtForget();
	if (gHopPhase != HOP_GO)
		BtBack();
	bool btNewOut = false;
	if ((gHopPhase == HOP_GO) && gHopAtOk && gHopToOk)
		btNewOut = BtTakeReady();
	BtStep(BtGo() || btNewOut);
	BtPublish();
}

}  // namespace Military
