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
	BtLog("kill", btB.id, btB.tDef, btB.tPos, btP.distance2D(btB.tPos));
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
	if (btB.fightUntil >= 0) {
		if (ai.frame < btB.fightUntil)
			return false;
		btB.fightUntil = -1;
		btB.ordKind = 0;
		btB.posAt = btP;
		btB.posFrame = ai.frame;
	}
	// its target stays until it is destroyed or turns out to be gone; nothing better elsewhere changes it
	// (asked of the enemy list itself: one that only fell off our capped list is still its target)
	if ((btB.tId >= 0) && BtTargetGone(btB.tId, btB.tPos)) {
		BtKill(btB, btP);
		btB.tId = -1;
		btB.ordKind = 0;
		btB.rangeSince = -1;
	}
	// a target we cannot see, shot at for BT_LOST_S from within range, may be dead unseen: given up, the walk goes on
	if (btB.tId >= 0) {
		if ((btP.distance2D(btB.tPos) <= btRng) && !ai.IsPosInLos(btB.tPos)) {
			if (btB.rangeSince < 0) {
				btB.rangeSince = ai.frame;
			} else if (ai.frame - btB.rangeSince >= BT_LOST_S * SECOND) {
				gBtSkId.insertLast(btB.tId);
				gBtSkTo.insertLast(ai.frame + BT_SKIP_S * SECOND);
				BtLog("skip", btB.id, btB.tDef, btB.tPos, btP.distance2D(btB.tPos));
				btB.tId = -1;
				btB.ordKind = 0;
				btB.rangeSince = -1;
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
			BtLog("target", btB.id, btB.tDef, btB.tPos, btP.distance2D(btB.tPos));
		}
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
			+ (gBtHeadFall ? " (mid)" : ""));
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
