namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 172: THE ARMY HOLDS AT THE TURRETS OR PUSHES TOGETHER (user 2026-12-20: "it needs to be slowing enemy
// push, if smaller just in front of our static and if bigger, it should be pushing!", "push at 1x enemies estimated army";
// spec docs/superpowers/specs/2026-12-20-apex-hold-or-push-design.md). The net sent new home groups to posts round the
// hull, and each seat waited alone for an attack group as strong as their largest. Now one seat decides for the team on
// OurArmyM / FoeArmyM: below it every seat's main groups stand before the forward turrets of its lane; from 1x they gather
// there and then go at one target. Orders are SetNetMove, as the net's.
// ACCEPTED: their turrets are not in the ratio; the estimate can be wrong early; stock raid groups take no such order;
// seats with different lanes hold at different places and meet at the target.
//------------------------------------------------------------------------------
const string TV_HOPB = "hopb";     // frame: this seat is alive and runs the patch
const string TV_HOPF = "hopf";     // the leader's frame
const string TV_HOPP = "hopp";     // the leader's phase
const string TV_HOPR = "hopr";     // the leader's ratio, -1 = no estimate
const string TV_HOPTX = "hoptx";   // the leader's push target
const string TV_HOPTZ = "hoptz";
const string TV_HOPCX = "hopcx";   // the leader's middle of the main groups
const string TV_HOPCZ = "hopcz";
const string TV_HOPM = "hopm";     // this seat's main metal
const string TV_HOPN = "hopn";     // ... of it near its hold point
const string TV_HOPX = "hopx";     // ... its middle
const string TV_HOPZ = "hopz";
const string TV_HOPHX = "hophx";   // this seat's hold point
const string TV_HOPHZ = "hophz";
const string TV_HOPGX = "hopgx";   // its forward-most ground turret near its lane
const string TV_HOPGZ = "hopgz";
const string TV_HOPQD = "hopqd";   // distance of its nearest main group to the raid it looks at, -1 = none
const string TV_HOPQM = "hopqm";   // main metal it has sent there
const string TV_HOPK = "hopk";     // its bank, share of storage
const string TV_HOPKR = "hopkr";   // what its bank takes as a gift: up to HOP_GIFT_KEEP of storage (HOP_GIFT_GUN, 178)
const string TV_HOPSU = "hopsu";   // apex-patch (local) 176: metal it can give away now, 0 while it may not

const int HOP_HOLD = 0;
const int HOP_GATHER = 1;
const int HOP_GO = 2;

const float HOP_PUSH_AT = 1.f;
const float HOP_BACK_AT = 0.8f;       // 207's end line; 211: apex_hold_push_back (0.7), no longer read
const float HOP_MIN_M = 2000.f;       // no push under this much army
const int HOP_SURE_S = 10;            // the ratio holds this long first
const int HOP_GATHER_S = 45;
const float HOP_GATHER_SHARE = 0.6f;
const float HOP_NEAR = 800.f;         // at the hold point
const float HOP_FREE = 600.f;         // this near it, with their ground group in HOP_FIGHT, a group fights by itself
const float HOP_FIGHT = 1500.f;
const float HOP_GUN_R = 1200.f;       // a turret this near the lane point is its turret
const float HOP_AHEAD = 150.f;
const float HOP_JOIN_M = 1000.f;      // late groups leave for the push with this much
const float HOP_FOE_M = 500.f;        // a ground group lighter than this is no push target
const float HOP_RAID_M = 1000.f;
const int HOP_RAID_WAIT_S = 10;
const int HOP_RAID_CAP_S = 120;
const float HOP_GIFT_KEEP = 0.3f;
const float HOP_GIFT_TO = 0.2f;
const float HOP_GIFT_GUN = 0.9f;      // 178: a seat building a super cannon takes gifts up to this
const float HOP_LANE_JUMP = 600.f;    // 179
const int HOP_LANE_S = 20;
const float HOP_STAND_R = 2500.f;     // an enemy army this near a turret site is the one our army stands against

int gHopPhase = HOP_HOLD;
float gHopRatio = -1.f;
AIFloat3 gHopTo;                      // push target
bool gHopToOk = false;
AIFloat3 gHopMid;                     // middle of the team's main groups
bool gHopMidOk = false;
AIFloat3 gHopAt;                      // this seat's hold point
bool gHopAtOk = false;
AIFloat3 gHopLaneCur;                 // 179: the lane point in use
bool gHopLaneOk = false;
AIFloat3 gHopLaneNew;                 // ... one more than HOP_LANE_JUMP from it that wants its place
int gHopLaneNewAt = -1;               // ... since this frame, -1 none
string gHopLaneSrc = "own";
int gHopRez0 = 0;                     // rez bots when the push began
bool gHopEco = false;                 // an economy seat; read once a tick, as the budget asks from inside the economy's own sums
bool gHopFirst = false;               // army first

// the leader's own state
int gHopLeadPhase = HOP_HOLD;
int gHopOverAt = -1;
int gHopGatherAt = 0;
int gHopLeadAt = 0;
bool gHopWasLead = false;

int gHopPointAt = 0;
int gHopRestTo = 0;                  // apex-patch (local) 211: no team push before this frame (after one that turned back for being weaker)
int gHopUnderPub = -1;                // ... the seen list's publication the team ratio was first under the end line on, -1 none
bool gHopWinOn = false;               // apex-patch (local) 212: the hold point is apex_hold_ahead_win ahead of the towers
int gHopWinAt = -1;                   // ... the state it should be in has differed since this frame, -1 none
// apex-patch (local) 246: WHERE A WINNING PUSH STOOD (user 2026-12-22: the front lagged the army 5-10 min in won games; "hold
// where the push stood"; spec docs/superpowers/specs/2026-12-22-apex-front-follows-army-design.md). During a push the seat's
// middle, the most forward it got on ground still ours, ground-connected to its lane and within apex_hold_stand_side of
// the line from the lane to them; after the push the hold point stays there while it is ours and the front is winning.
AIFloat3 gHopStand;
bool gHopStandOk = false;
AIFloat3 gHopStandLane;               // the lane it was taken for
int gHopStandLoseAt = -1;             // the front has not been winning since this frame, -1 = it is
int gHopStandLogAt = 0;
int gHopStandUseLogAt = 0;
int gHopLogAt = 0;
int gHopGiftAt = 0;
int gHopGiftLogAt = 0;
int gHopHeldLogAt = 0;
float gHopGiftM = 0.f;

// main groups of this tick
array<IUnitTask@> gHopT;
array<float> gHopTX, gHopTZ, gHopTM;
array<int> gHopTN;
array<int> gHopUId, gHopUT;           // each unit and its group
array<int> gHopGone;                  // unit ids sent on the push
bool gHopLaunch = false;              // the push just left: those gathered go whatever their metal
int gHopLaunchAt = 0;
int gHopPushEnd = -1;                 // when the last push ended
bool gHopBehind = false;
float gHopMul = 1.f;
AIFloat3 gHopRezAt;                   // rez bots' place in a push
bool gHopRezOk = false;
int gHopRFree = 0;                    // no new group at a raid before this

// apex-patch (local) 204: the team's own phase and target, apart from the ones this seat acts on. HopRead puts a front's attack, or
// an alarm this seat answers, in place of the team's phase and target (fronts.as); HopLead gets the team's back before it decides.
int gFrTeamPhase = HOP_HOLD;
AIFloat3 gFrTeamTo;
bool gFrTeamToOk = false;
bool gFrOverTo = false;               // gHopTo and gHopToOk hold this seat's own values, not the team's
int gFrBackAt = -1;                   // the team's ratio without the answering seats has been under HOP_BACK_AT since this frame
bool gFrLeadGo = false;               // HopLead ran this tick: the fronts are decided with it

// the group sent at a raid
array<int> gHopRU;
AIFloat3 gHopRAt;
int gHopRSeen = 0;
int gHopRFrom = 0;

bool HopOn()
{
	return (ai.GetTunable("apex_hold_push", TUNE_HOLD_PUSH) > 0.f)
		&& (ai.GetTunable("apex_safety_net", TUNE_SAFETY_NET) > 0.f) && LaneOwnOn() && StockArmy();
}

bool HopFresh(int hopT, const string &in hopKey, int hopS)
{
	const float hopF = ai.ReadTeamValue(hopT, hopKey, -1.f);
	return (hopF >= 0.f) && (ai.frame - int(hopF) <= hopS * SECOND);
}

// apex-patch (local) 214 (spec docs/superpowers/specs/2026-12-21-apex-float-aggression-design.md D5): THE TEAM FLOATS when the mean metal bank
// share (Market::TV_FLGK) of the fresh seats is at least apex_float_team (it ends 0.1 under, so the line does not flip); then the push
// starts at apex_float_push_at and turns back under apex_float_push_back, and so do a front's attack and its turn-back (fronts.as).
// ACCEPTED: pushes at that ratio will sometimes lose more army; the alternative is metal thrown away.
int gFlgTeamAt = -1;
bool gFlgTeam = false;
bool FlgTeam()
{
	if (ai.GetTunable("apex_float_aggr", TUNE_FLOAT_AGGR) <= 0.f)
		return false;
	if (ai.frame < gFlgTeamAt)
		return gFlgTeam;
	gFlgTeamAt = ai.frame + SECOND;
	float flgSum = 0.f;
	int flgN = 0;
	array<Id>@ flgMates = ai.GetTeamIds();
	for (uint flgI = 0; (flgMates !is null) && (flgI < flgMates.length()); ++flgI) {
		const int flgT = int(flgMates[flgI]);
		if (!HopFresh(flgT, TV_HOPB, 15))
			continue;
		flgSum += ai.ReadTeamValue(flgT, Market::TV_FLGK, 0.f);
		++flgN;
	}
	const float flgMean = (flgN > 0) ? (flgSum / float(flgN)) : 0.f;
	const float flgAt = ai.GetTunable("apex_float_team", TUNE_FLOAT_TEAM);
	const bool flgWas = gFlgTeam;
	gFlgTeam = (flgN > 0) && (flgMean >= (flgWas ? (flgAt - 0.1f) : flgAt));
	if (gFlgTeam != flgWas)
		AiLog(Factory::T() + "apex: float-aggr t=" + ai.teamId + " ev=team-" + (gFlgTeam ? "on" : "off") + " mean=" + formatFloat(flgMean, "", 0, 2)
			+ " seats=" + flgN);
	return gFlgTeam;
}

// the team push's start ratio: apex_float_push_at while the team floats, else 1.0 as before
float HopPushAt()
{
	return FlgPushAtOr(HOP_PUSH_AT);
}

// a front's start (or turn-back) ratio: the float one while the team floats, else the base the caller read
float FlgPushAtOr(float flgBase)
{
	if (!FlgTeam())
		return flgBase;
	const float flgV = ai.GetTunable("apex_float_push_at", TUNE_FLOAT_PUSH_AT);
	return (flgV < flgBase) ? flgV : flgBase;
}
float FlgPushBackOr(float flgBase)
{
	if (!FlgTeam())
		return flgBase;
	const float flgV = ai.GetTunable("apex_float_push_back", TUNE_FLOAT_PUSH_BACK);
	return (flgV < flgBase) ? flgV : flgBase;
}

// the lowest living seat of ours
int HopLeader()
{
	int hopL = ai.teamId;
	array<Id>@ hopMates = ai.GetTeamIds();
	for (uint hopI = 0; (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
		const int hopT = int(hopMates[hopI]);
		if ((hopT < hopL) && HopFresh(hopT, TV_HOPB, 15))
			hopL = hopT;
	}
	return hopL;
}

// apex-patch (local) 204: the team's push, not a front's (the spending follows the team); the same as gHopPhase with apex_local_push 0
bool HopPush() { return HopOn() && (gFrTeamPhase != HOP_HOLD); }

bool HopBehind() { return gHopBehind; }

// army first: behind or pushing, a seat that is no economy seat, with a lab and its base hands
bool HopArmyFirst() { return gHopFirst; }

void HopSeat()
{
	gHopEco = Market::EcoRoleGrowing();
	// from under 1x until over 1.1x, so the spending does not flip at the line
	gHopBehind = (gHopRatio >= 0.f) && (gHopRatio < (gHopBehind ? 1.1f : HopPushAt()));   // apex-patch (local) 214: the float line while the team floats (the spending follows the push)
	gHopMul = (HopPush() && !gHopEco) ? ai.GetTunable("apex_hold_push_army", TUNE_HOLD_PUSH_ARMY) : 1.f;
	gHopFirst = (HopPush() || HopBehind()) && !gHopEco && (Factory::gFactoryCount > 0)
		&& (float(Market::ConsOwnedAny()) >= ai.GetTunable("apex_con_base", TUNE_CON_BASE));
}

// the army row's planned weight
float HopArmyMul()
{
	return gHopMul;
}

// rez bots this seat still wants for the push
bool HopRezShort()
{
	if (!HopPush() || gHopEco)
		return false;
	int hopG = int(ceil(float(gHopRez0) * ai.GetTunable("apex_hold_push_rez", TUNE_HOLD_PUSH_REZ)));
	if (hopG < 2)
		hopG = 2;
	const int hopH = Market::RezFleetHave();
	return (hopH < hopG) && (hopH < Market::RezFleetCap());
}

// where rez bots stand during a push: 600 behind the middle of the main groups
bool HopRezStation(AIFloat3& out hopP)
{
	if (!gHopRezOk)
		return false;
	hopP = gHopRezAt;
	return true;
}

// once a tick; behind this seat's own groups (the team's middle can lie between two fronts), else the team's
void HopRezPlace(bool hopOwn, const AIFloat3& in hopAt)
{
	gHopRezOk = false;
	if ((gHopPhase != HOP_GO) || (!hopOwn && !gHopMidOk) || !Builder::gHomeSet || gHopEco)
		return;
	AIFloat3 hopC = gHopMid;
	if (hopOwn)
		hopC = hopAt;
	AIFloat3 hopD = Builder::gHomePos - hopC;
	const float hopL = sqrt(hopD.SqLength2D());
	if (hopL < 1.f)
		return;
	gHopRezAt = hopC + hopD * (((hopL < 600.f) ? hopL : 600.f) / hopL);
	gHopRezOk = OnMap(gHopRezAt) && ai.GroundConnected(gHopRezAt, Builder::gHomePos);
}

void HopGroups()
{
	gHopT.resize(0);
	gHopTX.resize(0);
	gHopTZ.resize(0);
	gHopTM.resize(0);
	gHopTN.resize(0);
	gHopUId.resize(0);
	gHopUT.resize(0);
	for (uint hopI = 0; hopI < gCombatId.length(); ++hopI) {
		CCircuitUnit@ hopU = ai.GetTeamUnit(Id(gCombatId[hopI]));
		if ((hopU is null) || (hopU.circuitDef is null))
			continue;
		const int hopD = int(hopU.circuitDef.id);
		if (Catalog::gFlyer[hopD] || Market::IsNavyDef(hopD))
			continue;
		IUnitTask@ hopK = hopU.task;
		if ((hopK is null) || (hopK.GetType() != Task::Type::FIGHTER))
			continue;
		const int hopFt = hopK.GetFightType();
		if ((hopFt != Task::FightType::DEFEND) && (hopFt != Task::FightType::ATTACK))
			continue;
		const AIFloat3 hopP = hopU.GetPos(ai.frame);
		if (!OnMap(hopP))
			continue;
		int hopG = -1;
		for (uint hopJ = 0; hopJ < gHopT.length(); ++hopJ) {
			if (gHopT[hopJ] is hopK) {
				hopG = int(hopJ);
				break;
			}
		}
		if (hopG < 0) {
			hopG = int(gHopT.length());
			gHopT.insertLast(hopK);
			gHopTX.insertLast(0.f);
			gHopTZ.insertLast(0.f);
			gHopTM.insertLast(0.f);
			gHopTN.insertLast(0);
		}
		const uint hopGu = uint(hopG);
		gHopTX[hopGu] += hopP.x;
		gHopTZ[hopGu] += hopP.z;
		gHopTM[hopGu] += Catalog::gCostM[hopD];
		++gHopTN[hopGu];
		gHopUId.insertLast(int(hopU.id));
		gHopUT.insertLast(hopG);
	}
	for (uint hopJ = 0; hopJ < gHopT.length(); ++hopJ) {
		gHopTX[hopJ] /= float(gHopTN[hopJ]);
		gHopTZ[hopJ] /= float(gHopTN[hopJ]);
	}
}

// does group hopG hold a unit of this list
bool HopAnyIn(uint hopG, const array<int>& in hopL)
{
	if (hopL.length() == 0)
		return false;
	for (uint hopI = 0; hopI < gHopUId.length(); ++hopI)
		if ((gHopUT[hopI] == int(hopG)) && (hopL.find(gHopUId[hopI]) >= 0))
			return true;
	return false;
}

// A teammate's fresh lane point; false when it has none.
bool HopMateLane(int hopT, AIFloat3& out hopP)
{
	if ((hopT == ai.teamId) || !HopFresh(hopT, TV_LANEF, 30))
		return false;
	hopP = AIFloat3(ai.ReadTeamValue(hopT, TV_LANEX, -1.f), 0.f, ai.ReadTeamValue(hopT, TV_LANEZ, -1.f));
	return OnMap(hopP) && (hopP.SqLength2D() >= 1.f);
}

// apex-patch (local) 179: EVERY BOT HOLDS ITS OWN FRONT (user 2026-12-20: "we have a big army pooling at kek's geo ... it's not
// at the front"). The line was pushed back, most lanes no longer passed as real fronts, and every seat took the one that
// did, on the far west side. This seat's lane when it is a real front; else a teammate's real front nearest our base,
// within apex_hold_lane_r of it; else the one nearest the enemy of our lane and the teammates' within that; else our lane.
bool HopLanePick(AIFloat3& out hopP)
{
	const bool hopOwn = OnMap(gLaneAt) && (gLaneAt.SqLength2D() >= 1.f);
	gHopLaneSrc = "own";
	if (!gSfSea && RsqRealLane(gLaneAt)) {   // apex-patch (local) 265: a seat at sea has no land front of its own
		hopP = gLaneAt;
		return true;
	}
	const float hopMax = ai.GetTunable("apex_hold_lane_r", TUNE_HOLD_LANE_R);
	const AIFloat3 hopFoe = Front::FoeAnchor();
	const bool hopFoeOk = OnMap(hopFoe) && (hopMax > 0.f);
	bool hopOk = false, hopFwdOk = hopOwn && hopFoeOk && !gSfSea;   // apex-patch (local) 265: ...nor races its lane for the forward-most
	float hopBd = 0.f;
	float hopFd = hopFwdOk ? gLaneAt.distance2D(hopFoe) : 0.f;
	AIFloat3 hopFwd = gLaneAt;
	bool hopFwdMate = false;
	array<Id>@ hopMates = ai.GetTeamIds();
	for (uint hopI = 0; Builder::gHomeSet && (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
		AIFloat3 hopL;
		if (!HopMateLane(int(hopMates[hopI]), hopL))
			continue;
		const float hopD = hopL.distance2D(Builder::gHomePos);
		if ((hopMax > 0.f) && (hopD > hopMax))
			continue;
		if (RsqRealLane(hopL) && (!hopOk || (hopD < hopBd))) {
			hopOk = true;
			hopBd = hopD;
			hopP = hopL;
		}
		if (!hopFoeOk)
			continue;
		const float hopE = hopL.distance2D(hopFoe);
		if (!hopFwdOk || (hopE < hopFd)) {
			hopFwdOk = true;
			hopFwdMate = true;
			hopFd = hopE;
			hopFwd = hopL;
		}
	}
	if (hopOk) {
		gHopLaneSrc = "mate";
		return true;
	}
	if (hopFwdOk) {
		if (hopFwdMate)
			gHopLaneSrc = "fwd";
		hopP = hopFwd;
		return true;
	}
	if (!hopOwn)
		return false;
	hopP = gLaneAt;
	return true;
}

// ... and no marching between fronts: one more than HOP_LANE_JUMP away is taken after it has been the pick for HOP_LANE_S.
bool HopLane(AIFloat3& out hopP)
{
	AIFloat3 hopN;
	const string hopSrc = gHopLaneSrc;   // the log names the lane in use, not the one waiting
	if (!HopLanePick(hopN)) {
		gHopLaneNewAt = -1;   // the lane in use is kept, so one failed pick does not skip the wait
		return false;
	}
	const bool hopWait = gHopLaneOk && (ai.GetTunable("apex_hold_lane_r", TUNE_HOLD_LANE_R) > 0.f)
		&& (hopN.distance2D(gHopLaneCur) > HOP_LANE_JUMP);
	if (!hopWait)
		gHopLaneNewAt = -1;
	else {
		if ((gHopLaneNewAt < 0) || (hopN.distance2D(gHopLaneNew) > HOP_LANE_JUMP)) {
			gHopLaneNewAt = ai.frame;
			gHopLaneNew = hopN;
		}
		if (ai.frame - gHopLaneNewAt < HOP_LANE_S * SECOND) {
			gHopLaneSrc = hopSrc;
			hopP = gHopLaneCur;
			return true;
		}
		gHopLaneNewAt = -1;
	}
	gHopLaneOk = true;
	gHopLaneCur = hopN;
	hopP = hopN;
	return true;
}

// apex-patch (local) 246: a point's share of the way from this seat's home to the enemy anchor, for the log
float HopStandFwd(const AIFloat3& in hsfP)
{
	if (!Builder::gHomeSet)
		return 0.f;
	const AIFloat3 hsfE = Front::FoeAnchor();
	const float hsfDx = hsfE.x - Builder::gHomePos.x;
	const float hsfDz = hsfE.z - Builder::gHomePos.z;
	const float hsfSq = hsfDx * hsfDx + hsfDz * hsfDz;
	if (!OnMap(hsfE) || (hsfSq < 1.f))
		return 0.f;
	return ((hsfP.x - Builder::gHomePos.x) * hsfDx + (hsfP.z - Builder::gHomePos.z) * hsfDz) / hsfSq;
}

// apex-patch (local) 246
void HopStandDrop(const string &in hsdWhy)
{
	if (!gHopStandOk)
		return;
	gHopStandOk = false;
	gHopStandLoseAt = -1;
	AiLog(Factory::T() + "apex: hold-stand t=" + ai.teamId + " ev=drop why=" + hsdWhy
		+ " at=" + int(gHopStand.x) + "," + int(gHopStand.z) + " fwd=" + formatFloat(HopStandFwd(gHopStand), "", 0, 2)
		+ " lane=" + int(gHopStandLane.x) + "," + int(gHopStandLane.z));
}

// apex-patch (local) 246: during a push, this seat's middle becomes the stand when it is further toward them than the lane
// and the stand, on ground not theirs, ground-connected to the lane and in its corridor. Never backward (a ratchet), except
// that a stand taken for another lane is replaced.
void HopStandNote(bool hsnOk, float hsnX, float hsnZ)
{
	if (!hsnOk || (gHopPhase != HOP_GO) || gFalToOk || !gHopAtOk || !gHopLaneOk
		|| (ai.GetTunable("apex_hold_stand", TUNE_HOLD_STAND) <= 0.f))
		return;
	const AIFloat3 hsnM(hsnX, 0.f, hsnZ);
	const AIFloat3 hsnL = gHopLaneCur;
	const AIFloat3 hsnE = Front::FoeAnchor();
	if (!OnMap(hsnM) || !OnMap(hsnL) || !OnMap(hsnE))
		return;
	const float hsnMe = hsnM.distance2D(hsnE);
	if (hsnMe >= hsnL.distance2D(hsnE))
		return;
	const float hsnDx = hsnE.x - hsnL.x;
	const float hsnDz = hsnE.z - hsnL.z;
	const float hsnSq = hsnDx * hsnDx + hsnDz * hsnDz;
	if (hsnSq < 1.f)
		return;
	float hsnT = ((hsnM.x - hsnL.x) * hsnDx + (hsnM.z - hsnL.z) * hsnDz) / hsnSq;
	if (hsnT < 0.f)
		hsnT = 0.f;
	if (hsnT > 1.f)
		hsnT = 1.f;
	const AIFloat3 hsnQ(hsnL.x + hsnDx * hsnT, 0.f, hsnL.z + hsnDz * hsnT);
	if (hsnM.distance2D(hsnQ) > ai.GetTunable("apex_hold_stand_side", TUNE_HOLD_STAND_SIDE))
		return;
	const bool hsnOther = gHopStandOk && (gHopStandLane.distance2D(hsnL) > HOP_LANE_JUMP);
	if (gHopStandOk && !hsnOther && (hsnMe >= gHopStand.distance2D(hsnE)))
		return;
	if ((ai.GetNetInflAt(hsnM) < -0.01f) || !ai.GroundConnected(hsnM, hsnL))
		return;
	gHopStand = hsnM;
	gHopStand.y = ai.GetElevationAt(hsnM);
	gHopStandOk = true;
	gHopStandLane = hsnL;
	gHopStandLoseAt = -1;
	if (ai.frame >= gHopStandLogAt) {
		gHopStandLogAt = ai.frame + 15 * SECOND;
		AiLog(Factory::T() + "apex: hold-stand t=" + ai.teamId + " ev=set at=" + int(hsnM.x) + "," + int(hsnM.z)
			+ " fwd=" + formatFloat(HopStandFwd(hsnM), "", 0, 2) + " lane=" + int(hsnL.x) + "," + int(hsnL.z)
			+ " other=" + (hsnOther ? 1 : 0));
	}
}

// The hold point: a step toward them from the forward-most ground turret the team has near the lane point.
void HopPoint()
{
	if (ai.frame < gHopPointAt)
		return;
	gHopPointAt = ai.frame + 5 * SECOND;
	AIFloat3 hopL;
	gHopAtOk = HopLane(hopL);
	if (!gHopAtOk) {
		ai.PublishTeamValue(TV_HOPGX, -1.f);
		ai.PublishTeamValue(TV_HOPHX, -1.f);
		return;
	}
	gHopAt = hopL;
	// apex-patch (local) 212 D3: A FRONT THAT IS WINNING STANDS AHEAD OF ITS TOWERS (audit 2026-12-21: the army stood at its towers, so the front
	// moved only when towers did). While this seat's front is at 1.0 or more by the seen count with no alarm (the deciding seat's flag, gFrWin)
	// the hold point is apex_hold_ahead_win ahead of the forward-most tower, else HOP_AHEAD, after the state has held 10 s.
	const float hopWinA = ai.GetTunable("apex_hold_ahead_win", TUNE_HOLD_AHEAD_WIN);
	const bool hopWinRaw = gFrWin && (hopWinA > HOP_AHEAD);
	if (hopWinRaw == gHopWinOn) {
		gHopWinAt = -1;
	} else if (gHopWinAt < 0) {
		gHopWinAt = ai.frame;
	} else if (ai.frame - gHopWinAt >= 10 * SECOND) {
		gHopWinOn = hopWinRaw;
		gHopWinAt = -1;
		AiLog(Factory::T() + "apex: hold-point t=" + ai.teamId + " ahead=" + (gHopWinOn ? int(hopWinA) : int(HOP_AHEAD))
			+ " front=" + gFrMine);
	}
	const float hopAhead = gHopWinOn ? hopWinA : HOP_AHEAD;
	const AIFloat3 hopFoe = Front::FoeAnchor();
	if (OnMap(hopFoe)) {
		AIFloat3 hopG;
		bool hopOk = false;
		float hopBd = 0.f;
		for (uint hopI = 0; (hopI < gFencePos.length()) && (hopI < gFenceDef.length()); ++hopI) {
			const CCircuitDef@ hopDef = gFenceDef[hopI];
			if ((hopDef is null) || (hopDef.GetSurfThreat() <= 0.f) || (gFencePos[hopI].distance2D(hopL) > HOP_GUN_R))
				continue;
			const float hopD = gFencePos[hopI].distance2D(hopFoe);
			if (!hopOk || (hopD < hopBd)) {
				hopOk = true;
				hopBd = hopD;
				hopG = gFencePos[hopI];
			}
		}
		ai.PublishTeamValue(TV_HOPGX, hopOk ? hopG.x : -1.f);
		ai.PublishTeamValue(TV_HOPGZ, hopOk ? hopG.z : -1.f);
		array<Id>@ hopMates = ai.GetTeamIds();
		for (uint hopI = 0; (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
			const int hopT = int(hopMates[hopI]);
			if ((hopT == ai.teamId) || !HopFresh(hopT, TV_HOPB, 15))
				continue;
			const float hopX = ai.ReadTeamValue(hopT, TV_HOPGX, -1.f);
			if (hopX < 0.f)
				continue;
			const AIFloat3 hopP(hopX, 0.f, ai.ReadTeamValue(hopT, TV_HOPGZ, -1.f));
			if (!OnMap(hopP) || (hopP.distance2D(hopL) > HOP_GUN_R))
				continue;
			const float hopD = hopP.distance2D(hopFoe);
			if (!hopOk || (hopD < hopBd)) {
				hopOk = true;
				hopBd = hopD;
				hopG = hopP;
			}
		}
		if (hopOk) {
			AIFloat3 hopStep = hopFoe - hopG;
			const float hopLen = sqrt(hopStep.SqLength2D());
			AIFloat3 hopP = hopG;
			if (hopLen > hopAhead)
				hopP = hopG + hopStep * (hopAhead / hopLen);
			if (OnMap(hopP) && ai.GroundConnected(hopP, hopL)) {
				gHopAt = hopP;
			} else if ((hopAhead > HOP_AHEAD) && (hopLen > HOP_AHEAD)) {   // 212: no ground way that far ahead: the 207 point
				const AIFloat3 hopQ = hopG + hopStep * (HOP_AHEAD / hopLen);
				if (OnMap(hopQ) && ai.GroundConnected(hopQ, hopL))
					gHopAt = hopQ;
			}
		}
	}
	// apex-patch (local) 246: the stand, while ours, on this lane, reachable and its front winning (or not winning for
	// under apex_hold_stand_drop_s), is the hold point when it is further toward them than the tower's point
	if (gHopStandOk) {
		if (ai.GetTunable("apex_hold_stand", TUNE_HOLD_STAND) <= 0.f)
			HopStandDrop("off");
		else if (ai.GetNetInflAt(gHopStand) < -0.01f)
			HopStandDrop("lost");
		else if (gHopStandLane.distance2D(hopL) > HOP_LANE_JUMP)
			HopStandDrop("lane");
		else if (!ai.GroundConnected(gHopStand, hopL))
			HopStandDrop("path");
	}
	if (gHopStandOk) {
		gHopStandLane = hopL;   // review 246: the lane creeps forward in steps under the jump; the test is against the last one, not the sum
		if (gFrWin)
			gHopStandLoseAt = -1;
		else if (gHopStandLoseAt < 0)
			gHopStandLoseAt = ai.frame;
		else if (float(ai.frame - gHopStandLoseAt)
				>= ai.GetTunable("apex_hold_stand_drop_s", TUNE_HOLD_STAND_DROP_S) * float(SECOND))
			HopStandDrop("lose");
	}
	if (gHopStandOk) {
		const AIFloat3 hsuE = Front::FoeAnchor();
		if (OnMap(hsuE) && (gHopStand.distance2D(hsuE) < gHopAt.distance2D(hsuE))) {
			gHopAt = gHopStand;
			if (ai.frame >= gHopStandUseLogAt) {
				gHopStandUseLogAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: hold-stand t=" + ai.teamId + " ev=use at=" + int(gHopStand.x) + "," + int(gHopStand.z)
					+ " fwd=" + formatFloat(HopStandFwd(gHopStand), "", 0, 2) + " win=" + (gFrWin ? 1 : 0));
			}
		}
	}
	gHopAt.y = ai.GetElevationAt(gHopAt);
	ai.PublishTeamValue(TV_HOPHX, gHopAt.x);
	ai.PublishTeamValue(TV_HOPHZ, gHopAt.z);
}

bool HopInHull(const AIFloat3& in hopP)
{
	return Market::gThOk && (Market::gThR.length() == uint(Market::PF_RAYS))
		&& (hopP.distance2D(Market::gThMid) <= Market::gThR[Market::TeamRayOf(hopP)]);
}

// The push target: a ground group of some weight or a building of theirs, outside our hull, nearest our middle. The one we
// have is kept while something of theirs still stands there.
void HopTarget(const AIFloat3& in hopFrom)
{
	bool hopOk = false;
	float hopBd = 0.f;
	AIFloat3 hopBest;
	bool hopKeep = false;
	const int hopNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int hopG = 0; (hopG < hopNg) && !hopKeep; ++hopG) {
		float hopSl = 0.f;
		const AIFloat3 hopGp = aiEnemyMgr.GetEnemyGroupPos(hopG);
		if (OnMap(hopGp) && !HopInHull(hopGp) && (GroundArmyOf(hopG, hopSl) >= HOP_FOE_M)) {
			if (gHopToOk && (hopGp.distance2D(gHopTo) <= 400.f)) {
				hopKeep = true;
				break;
			}
			const float hopD = hopGp.distance2D(hopFrom);
			if ((!hopOk || (hopD < hopBd)) && ai.GroundConnected(hopFrom, hopGp)) {
				hopOk = true;
				hopBd = hopD;
				hopBest = hopGp;
			}
		}
		const int hopNu = aiEnemyMgr.GetEnemyGroupUnitCount(hopG);
		for (int hopK = 0; hopK < hopNu; ++hopK) {
			const int hopUd = aiEnemyMgr.GetEnemyGroupUnitDef(hopG, hopK);
			if (!Catalog::ValidId(hopUd) || Catalog::gMobile[hopUd])
				continue;
			const AIFloat3 hopP = aiEnemyMgr.GetEnemyGroupUnitPos(hopG, hopK);
			if (!OnMap(hopP) || HopInHull(hopP))
				continue;
			if (gHopToOk && (hopP.distance2D(gHopTo) <= 400.f)) {
				hopKeep = true;
				break;
			}
			const float hopD = hopP.distance2D(hopFrom);
			if ((!hopOk || (hopD < hopBd)) && ai.GroundConnected(hopFrom, hopP)) {
				hopOk = true;
				hopBd = hopD;
				hopBest = hopP;
			}
		}
	}
	if (hopKeep)
		return;
	if (!hopOk)
		hopOk = Front::FoeMid(hopBest) && ai.GroundConnected(hopFrom, hopBest);
	gHopToOk = hopOk;
	if (hopOk)
		gHopTo = hopBest;
}

// the deciding seat, every 5 s
void HopLead()
{
	if (gFrOverTo) {   // apex-patch (local) 204: the team's target comes back first, as HopTarget keeps it and it is published
		gHopTo = gFrTeamTo;
		gHopToOk = gFrTeamToOk;
		gFrOverTo = false;
	}
	if (ai.frame < gHopLeadAt)
		return;
	gHopLeadAt = ai.frame + 5 * SECOND;
	gFrLeadGo = true;   // 204
	if (!gHopWasLead) {   // took over: carry on from what the last leader told us
		gHopWasLead = true;
		gHopLeadPhase = gFrTeamPhase;   // 204: the team's phase, not a front's or an alarm's (the same as gHopPhase with apex_local_push 0)
		gHopGatherAt = ai.frame;
		gHopOverAt = -1;
	}
	const bool hopLoc = FrOn();   // apex-patch (local) 204
	const float hopOurA = FalOurM();   // apex-patch (local) 191: the seats' own finished armies
	// 204: the team's test leaves out the seats that answer an alarm, and an alarm no longer holds the team (every seat that does not
	// answer goes on); published and spent on as before: the whole army's ratio
	float hopOur = hopOurA;
	if (hopLoc) {
		hopOur = hopOurA - FrAnsM();
		if (hopOur < 0.f)
			hopOur = 0.f;
	}
	const bool hopAlarm = !hopLoc && FalAlarm();   // 191: an enemy army stands at a front of ours
	const float hopEst = FoeMemReady() ? FoeArmyM() : 0.f;
	// apex-patch (local) 210: with the seen count the team push is judged against the army seen now (none seen: any army is over it), once
	// the full estimate says they have an army at all; the full estimate is what the hold-push line shows as theirs
	const float hopFoe = (SeenOn() && (hopEst > 1.f)) ? FoeSeenM() : hopEst;
	const float hopDiv = (hopFoe > 1.f) ? hopFoe : 1.f;
	const float hopR = (hopEst > 1.f) ? (hopOur / hopDiv) : -1.f;
	const float hopRA = (hopEst > 1.f) ? (hopOurA / hopDiv) : -1.f;
	// 210: the full estimate "theirs" in the log lines; the ratio is against hopFoe (the army seen now with apex_seen_count)
	// apex-patch (local) 211: the push ends under apex_hold_push_back (HOP_BACK_AT, 0.8, in 207; now 0.7)
	const float hopBackAt = FlgPushBackOr(ai.GetTunable("apex_hold_push_back", TUNE_HOLD_PUSH_BACK));   // apex-patch (local) 214: apex_float_push_back while the team floats
	const float hopPushAt = HopPushAt();   // 214: the start line
	// 204: under hopBackAt without the answering seats alone ends the attack only after HOP_SURE_S (an alarm's coming and going
	// must not flip it, and the alarm's own delays hold first); under it with them as well, at once as before
	if (hopLoc && (hopR >= 0.f) && (hopR < hopBackAt)) {
		if (gFrBackAt < 0)
			gFrBackAt = ai.frame;
	} else {
		gFrBackAt = -1;
	}
	// apex-patch (local) 211: with the seen count the list is renewed once a registry sweep (FoeMemStep runs once per AiUpdate, 30 frames, and
	// takes a fifth of the registry each: about 5 s, more when the slow update is stretched), so the turn-back needs the ratio under the line
	// on two different publications of it, not one stale one (hopStale)
	bool hopStale = false;
	if (SeenOn() && (hopR >= 0.f) && (hopR < hopBackAt)) {
		if (gHopUnderPub < 0)
			gHopUnderPub = gFmPublishedAt;
		hopStale = (gFmPublishedAt == gHopUnderPub);
	} else {
		gHopUnderPub = -1;
	}
	const bool hopBack = (hopR >= 0.f) && (hopR < hopBackAt) && !hopStale
		&& (!hopLoc || (hopRA < hopBackAt) || (ai.frame - gFrBackAt >= HOP_SURE_S * SECOND));
	string hopWhy = "-";
	int hopRestS = 0;

	float hopAll = 0.f, hopNear = 0.f, hopCx = 0.f, hopCz = 0.f;
	array<Id>@ hopMates = ai.GetTeamIds();
	for (uint hopI = 0; (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
		const int hopT = int(hopMates[hopI]);
		if (!HopFresh(hopT, TV_HOPB, 15))
			continue;
		const float hopM = ai.ReadTeamValue(hopT, TV_HOPM, 0.f);
		hopAll += hopM;
		hopNear += ai.ReadTeamValue(hopT, TV_HOPN, 0.f);
		hopCx += hopM * ai.ReadTeamValue(hopT, TV_HOPX, 0.f);
		hopCz += hopM * ai.ReadTeamValue(hopT, TV_HOPZ, 0.f);
	}
	AIFloat3 hopC(-1.f, 0.f, -1.f);
	if (hopAll > 1.f)
		hopC = AIFloat3(hopCx / hopAll, 0.f, hopCz / hopAll);

	const int hopWas = gHopLeadPhase;
	if (hopAlarm || (hopR < 0.f) || (hopR < hopPushAt))
		gHopOverAt = -1;
	else if (gHopOverAt < 0)
		gHopOverAt = ai.frame;
	if (hopAlarm) {
		gHopLeadPhase = HOP_HOLD;
	} else if (gHopLeadPhase == HOP_HOLD) {
		if ((gHopOverAt >= 0) && (ai.frame - gHopOverAt >= HOP_SURE_S * SECOND) && (hopOur >= HOP_MIN_M) && (hopAll > 1.f)
			&& (ai.frame >= gHopRestTo))   // 211: not within apex_hold_push_rest_s of a push that turned back for being weaker
		{
			gHopLeadPhase = HOP_GATHER;
			gHopGatherAt = ai.frame;
			if ((hopPushAt < HOP_PUSH_AT) && (hopR < HOP_PUSH_AT))   // 214: the lower bar of a floating team is what starts it
				AiLog(Factory::T() + "apex: float-push t=" + ai.teamId + " kind=team ratio=" + formatFloat(hopR, "", 0, 2)
					+ " at=" + formatFloat(hopPushAt, "", 0, 2) + " ours=" + int(hopOur) + " theirs=" + int(hopEst));
		}
	} else if (hopBack) {   // 204: hopR under HOP_BACK_AT, as before, unless an alarm alone made it so for less than HOP_SURE_S
		gHopLeadPhase = HOP_HOLD;
		hopWhy = "weak";   // 211: a rest before the next push (0 = none, as in 207)
		hopRestS = int(ai.GetTunable("apex_hold_push_rest_s", TUNE_HOLD_PUSH_REST_S));
		gHopRestTo = ai.frame + hopRestS * SECOND;
	} else if (hopAll <= 1.f) {
		gHopLeadPhase = HOP_HOLD;
	} else if ((gHopLeadPhase == HOP_GATHER)
		&& ((hopNear >= HOP_GATHER_SHARE * hopAll) || (ai.frame - gHopGatherAt >= HOP_GATHER_S * SECOND)))
	{
		gHopLeadPhase = HOP_GO;
	}
	if (gHopLeadPhase == HOP_GO) {
		AIFloat3 hopFrom = hopC;
		// the middle of groups at two fronts can lie on a cliff or in water
		if (!OnMap(hopFrom) || (gHopAtOk && !ai.GroundConnected(hopFrom, gHopAt)))
			hopFrom = gHopAtOk ? gHopAt : Builder::gHomePos;
		if (!FrTeamTarget(hopFrom))   // apex-patch (local) 204: the best front's target, else the nearest enemy as before
			HopTarget(hopFrom);
	} else {
		gHopToOk = false;
	}
	if (gHopLeadPhase != hopWas)
		AiLog(Factory::T() + "apex: hold-push t=" + ai.teamId + " ev=" + hopWas + "->" + gHopLeadPhase
			+ " ratio=" + formatFloat(hopR, "", 0, 2) + " ours=" + int(hopOur) + " theirs=" + int(hopEst) + " foeSeen=" + int(FoeSeenM())   // 210
			+ " mainM=" + int(hopAll) + " nearM=" + int(hopNear) + " alarm=" + (hopAlarm ? 1 : 0)
				+ " why=" + hopWhy + " rest=" + hopRestS);   // 211
	ai.PublishTeamValue(TV_HOPP, float(gHopLeadPhase));
	ai.PublishTeamValue(TV_HOPR, hopRA);   // 204: the whole army's ratio (the same as hopR with apex_local_push 0)
	ai.PublishTeamValue(TV_HOPTX, gHopToOk ? gHopTo.x : -1.f);
	ai.PublishTeamValue(TV_HOPTZ, gHopToOk ? gHopTo.z : -1.f);
	ai.PublishTeamValue(TV_HOPCX, hopC.x);
	ai.PublishTeamValue(TV_HOPCZ, hopC.z);
	ai.PublishTeamValue(TV_HOPF, float(ai.frame));
}

// what the leader says; stale = hold
void HopRead(int hopL)
{
	const int hopWas = gHopPhase;
	const int hopTeamWas = gFrTeamPhase;   // apex-patch (local) 204
	gHopPhase = HOP_HOLD;
	gHopRatio = -1.f;
	gHopMidOk = false;
	bool hopToOk = false;
	if (HopFresh(hopL, TV_HOPF, 15)) {
		gHopPhase = int(ai.ReadTeamValue(hopL, TV_HOPP, 0.f) + 0.5f);
		gHopRatio = ai.ReadTeamValue(hopL, TV_HOPR, -1.f);
		const AIFloat3 hopP(ai.ReadTeamValue(hopL, TV_HOPTX, -1.f), 0.f, ai.ReadTeamValue(hopL, TV_HOPTZ, -1.f));
		if ((hopP.x >= 0.f) && OnMap(hopP)) {
			hopToOk = true;
			if (hopL != ai.teamId)
				gHopTo = hopP;
		}
		const AIFloat3 hopC(ai.ReadTeamValue(hopL, TV_HOPCX, -1.f), 0.f, ai.ReadTeamValue(hopL, TV_HOPCZ, -1.f));
		if ((hopC.x >= 0.f) && OnMap(hopC)) {
			gHopMidOk = true;
			gHopMid = hopC;
		}
	}
	gHopToOk = hopToOk;
	// apex-patch (local) 204: what the team says is kept, then a front's attack, or an alarm this seat answers, takes its place
	gFrTeamPhase = gHopPhase;
	gFrTeamTo = gHopTo;
	gFrTeamToOk = gHopToOk;
	FrApply(hopL);
	// a push soon after the last one keeps its count, or the goal would grow each time (204: the team's pushes, not a front's)
	if ((hopTeamWas == HOP_HOLD) && (gFrTeamPhase != HOP_HOLD)
		&& ((gHopPushEnd < 0) || (ai.frame - gHopPushEnd >= 120 * SECOND)))
		gHopRez0 = Market::RezFleetHave();
	if ((hopTeamWas != HOP_HOLD) && (gFrTeamPhase == HOP_HOLD))
		gHopPushEnd = ai.frame;
	if ((hopWas != HOP_GO) && (gHopPhase == HOP_GO))
	{
		gHopLaunch = true;
		gHopLaunchAt = ai.frame;
	}
	if (gHopPhase != HOP_GO) {
		gHopGone.resize(0);
		gHopLaunch = false;
	}
}

// The group sent at a raid: follows it, and is let go when the raid is gone, has left the hull, or after HOP_RAID_CAP_S.
void HopRaidKeep()
{
	if (gHopRU.length() == 0)
		return;
	bool hopAny = false;
	for (uint hopI = 0; (hopI < gHopUId.length()) && !hopAny; ++hopI)
		hopAny = (gHopRU.find(gHopUId[hopI]) >= 0);
	float hopBd = RSQ_SAME;
	bool hopSeen = false;
	AIFloat3 hopBest = gHopRAt;
	const int hopNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int hopG = 0; hopG < hopNg; ++hopG) {
		const AIFloat3 hopP = aiEnemyMgr.GetEnemyGroupPos(hopG);
		if (!OnMap(hopP) || !HopInHull(hopP))
			continue;
		const float hopD = hopP.distance2D(gHopRAt);
		float hopSl = 0.f;
		if ((hopD > hopBd) || (GroundArmyOf(hopG, hopSl) <= 0.f))
			continue;
		hopSeen = true;
		hopBd = hopD;
		hopBest = hopP;
	}
	if (hopSeen) {
		gHopRSeen = ai.frame;
		gHopRAt = hopBest;
	}
	const bool hopLong = ai.frame - gHopRFrom >= HOP_RAID_CAP_S * SECOND;
	if (hopAny && !hopLong && !FalAlarm() && (ai.frame - gHopRSeen < 6 * SECOND))   // 191: an alarm calls it back
		return;
	AiLog(Factory::T() + "apex: hp-raid t=" + ai.teamId + " ev=release why=" + (!hopAny ? "lost" : (hopLong ? "long" : (FalAlarm() ? "alarm" : "gone")))
		+ " at=" + int(gHopRAt.x) + "," + int(gHopRAt.z));
	gHopRU.resize(0);
	gHopRFree = ai.frame + 30 * SECOND;
}

// main metal the team has sent at this raid (raidsquad.as: fewer new units go)
float HopRaidM(const AIFloat3& in hopP)
{
	if (!HopOn())
		return 0.f;
	float hopS = 0.f;
	if ((gHopRU.length() > 0) && (gHopRAt.distance2D(hopP) <= RSQ_SAME))
		hopS = ai.ReadTeamValue(ai.teamId, TV_HOPQM, 0.f);
	array<Id>@ hopMates = ai.GetTeamIds();
	for (uint hopI = 0; (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
		const int hopT = int(hopMates[hopI]);
		if ((hopT != ai.teamId) && HopFresh(hopT, TV_HOPB, 15) && RsqMateOn(hopT, hopP))
			hopS += ai.ReadTeamValue(hopT, TV_HOPQM, 0.f);
	}
	return hopS;
}

// A raid new units cannot cover draws the one main group nearest to it, on the whole team.
void HopRaidAct()
{
	float hopQd = -1.f;
	float hopQm = 0.f;
	if (gHopRU.length() > 0) {
		for (uint hopJ = 0; hopJ < gHopT.length(); ++hopJ)
			if (HopAnyIn(hopJ, gHopRU))
				hopQm += gHopTM[hopJ];
	} else if (!FalAlarm() && gRsqLive && (ai.frame >= gHopRFree) && (gRsqM >= HOP_RAID_M) && (ai.frame - gRsqSince >= (HOP_RAID_WAIT_S - 4) * SECOND)
		&& (RsqMatesM(gRsqAt) + RsqOwnM() + gRsqGroupM < gRsqM * ANSWER_PARITY))
	{
		int hopB = -1;
		for (uint hopJ = 0; hopJ < gHopT.length(); ++hopJ) {
			const AIFloat3 hopC(gHopTX[hopJ], 0.f, gHopTZ[hopJ]);
			const float hopD = hopC.distance2D(gRsqAt);
			if ((hopD > RSQ_REACH) || HopAnyIn(hopJ, gHopGone))
				continue;   // too far, or on the push
			if (((hopB < 0) || (hopD < hopQd)) && ai.GroundConnected(hopC, gRsqAt)) {
				hopB = int(hopJ);
				hopQd = hopD;
			}
		}
		// a teammate's group went already, or is nearer (ties to the lower team)
		bool hopMine = (hopB >= 0) && (ai.frame - gRsqSince >= HOP_RAID_WAIT_S * SECOND);   // told the team its distance first
		array<Id>@ hopMates = ai.GetTeamIds();
		for (uint hopI = 0; hopMine && (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
			const int hopT = int(hopMates[hopI]);
			if ((hopT == ai.teamId) || !HopFresh(hopT, TV_HOPB, 15))
				continue;
			if (ai.ReadTeamValue(hopT, TV_HOPQM, 0.f) > 0.f) {
				hopMine = false;   // one group a time, on the whole team
				continue;
			}
			const float hopO = RsqMateOn(hopT, gRsqAt) ? ai.ReadTeamValue(hopT, TV_HOPQD, -1.f) : -1.f;
			if ((hopO >= 0.f) && ((hopO < hopQd) || ((hopO <= hopQd) && (hopT < ai.teamId))))
				hopMine = false;
		}
		if (hopMine) {
			const uint hopBu = uint(hopB);
			for (uint hopI = 0; hopI < gHopUId.length(); ++hopI)
				if (gHopUT[hopI] == hopB)
					gHopRU.insertLast(gHopUId[hopI]);
			gHopRAt = gRsqAt;
			gHopRSeen = ai.frame;
			gHopRFrom = ai.frame;
			hopQm = gHopTM[hopBu];
			AiLog(Factory::T() + "apex: hp-raid t=" + ai.teamId + " ev=send m=" + int(hopQm) + " d=" + int(hopQd)
				+ " raidM=" + int(gRsqM) + " at=" + int(gRsqAt.x) + "," + int(gRsqAt.z));
			hopQd = -1.f;
		}
	}
	ai.PublishTeamValue(TV_HOPQD, hopQd);
	ai.PublishTeamValue(TV_HOPQM, hopQm);
}

// their ground group within hopR
bool HopFoeNear(const AIFloat3& in hopP, float hopR)
{
	const int hopNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int hopG = 0; hopG < hopNg; ++hopG) {
		const AIFloat3 hopQ = aiEnemyMgr.GetEnemyGroupPos(hopG);
		float hopSl = 0.f;
		if (OnMap(hopQ) && (hopQ.distance2D(hopP) <= hopR) && (GroundArmyOf(hopG, hopSl) > 0.f))
			return true;
	}
	return false;
}

// main metal of the team standing at this seat's hold point
float HopTeamNearM()
{
	float hopS = 0.f;
	array<Id>@ hopMates = ai.GetTeamIds();
	for (uint hopI = 0; (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
		const int hopT = int(hopMates[hopI]);
		if (!HopFresh(hopT, TV_HOPB, 15))
			continue;
		const AIFloat3 hopP(ai.ReadTeamValue(hopT, TV_HOPHX, -1.f), 0.f, ai.ReadTeamValue(hopT, TV_HOPHZ, -1.f));
		if ((hopP.x >= 0.f) && (hopP.distance2D(gHopAt) <= HOP_FREE))
			hopS += ai.ReadTeamValue(hopT, TV_HOPN, 0.f);
	}
	return hopS;
}

// apex-patch (local) 191: does group hopG hold one of the four heavies (it keeps its own hold point in an alarm)
bool HopHeavyIn(uint hopG)
{
	for (uint hopI = 0; hopI < gHopUId.length(); ++hopI) {
		if (gHopUT[hopI] != int(hopG))
			continue;
		CCircuitUnit@ hopU = ai.GetTeamUnit(Id(gHopUId[hopI]));
		if ((hopU !is null) && BtDef(hopU.circuitDef))
			return true;
	}
	return false;
}

void HopOrders()
{
	gFalGroups = 0;
	const int hopUntil = ai.frame + 6 * SECOND;
	const bool hopGo = (gHopPhase == HOP_GO) && gHopToOk;
	const bool hopJoin = hopGo && gHopAtOk && (HopTeamNearM() >= HOP_JOIN_M);
	// apex-patch (local) 241: the sent groups (this seat's, not rez), their total metal once per call; rallying is bounded to apex_rally_late_s after GO began
	const bool rlOn = hopGo && (ai.GetTunable("apex_rally_late", TUNE_RALLY_LATE) > 0.f)
		&& (ai.frame - gHopLaunchAt < int(ai.GetTunable("apex_rally_late_s", TUNE_RALLY_LATE_S)) * SECOND);
	float rlBodyM = 0.f;
	if (rlOn)
		for (uint rlJ = 0; rlJ < gHopT.length(); ++rlJ)
			if (HopAnyIn(rlJ, gHopGone) && !HopAnyIn(rlJ, gHopRU))
				rlBodyM += gHopTM[rlJ];
	const bool rlBodyOk = rlOn && (rlBodyM >= HOP_JOIN_M);
	AIFloat3 hopTo = gHopTo;
	if (hopGo)
		hopTo.y = ai.GetElevationAt(hopTo);
	// a unit that left its group (hurt, dead) comes back as a new one
	for (int hopI = int(gHopGone.length()) - 1; hopI >= 0; --hopI)
		if (gHopUId.find(gHopGone[uint(hopI)]) < 0)
			gHopGone.removeAt(uint(hopI));
	for (uint hopJ = 0; hopJ < gHopT.length(); ++hopJ) {
		const AIFloat3 hopC(gHopTX[hopJ], 0.f, gHopTZ[hopJ]);
		if (HopAnyIn(hopJ, gHopRU)) {
			AIFloat3 hopRt = gHopRAt;
			hopRt.y = ai.GetElevationAt(hopRt);
			gHopT[hopJ].SetNetMove(hopRt, hopUntil, true);
			continue;
		}
		const float hopD = gHopAtOk ? hopC.distance2D(gHopAt) : 0.f;
		if (hopGo) {
			// at the start: those at the point, and those already nearer to them than it is
			const bool hopSent = HopAnyIn(hopJ, gHopGone) || (gHopLaunch && gHopAtOk
				&& ((hopD <= HOP_NEAR) || (hopC.distance2D(hopTo) < gHopAt.distance2D(hopTo))));
			// apex-patch (local) 241: a late group far from the sent groups walks to the nearest of them (a unit stands on pathable
			// ground, a mass centroid may not); within HOP_NEAR of one it is sent with it. A rallying group is not marked sent:
			// each call re-tests it, and once within HOP_NEAR it is marked and goes on to the target. Past apex_rally_late_s of GO,
			// a body under HOP_JOIN_M (or dead) or no walking path: the old rule below. Alarms answered by this seat and heavies skip it.
			// ACCEPTED: a late group parked at the hold point (under HOP_JOIN_M there) now joins the forward body instead of waiting -> less hold-point defence for up to apex_rally_late_s; alarms and heavies keep today's answer
			// ACCEPTED: the target is stale up to 6 s (hopUntil); orders refresh every call. Air and naval groups are unaffected
			// because HopGroups filters them out of the main groups, not because of GroundConnected.
			bool rlNear = false;
			if (rlBodyOk && !hopSent && !HopHeavyIn(hopJ) && !(gFalToOk && !gFrCallAtk && ai.GroundConnected(hopC, gFalTo))) {
				int rlBest = -1;
				float rlBestD = 0.f;
				for (uint rlK = 0; rlK < gHopT.length(); ++rlK) {
					if (!HopAnyIn(rlK, gHopGone) || HopAnyIn(rlK, gHopRU))
						continue;
					const float rlD = hopC.distance2D(AIFloat3(gHopTX[rlK], 0.f, gHopTZ[rlK]));
					if ((rlBest < 0) || (rlD < rlBestD)) {
						rlBest = int(rlK);
						rlBestD = rlD;
					}
				}
				if (rlBest >= 0) {
					AIFloat3 rlAt(gHopTX[uint(rlBest)], 0.f, gHopTZ[uint(rlBest)]);
					rlAt.y = ai.GetElevationAt(rlAt);
					if (ai.GroundConnected(hopC, rlAt)) {
						if (rlBestD > HOP_NEAR) {
							gHopT[hopJ].SetNetMove(rlAt, hopUntil, true);
							continue;
						}
						rlNear = true;
					}
				}
			}
			if ((hopSent || rlNear || !gHopAtOk || (hopJoin && (hopD <= HOP_NEAR))) && ai.GroundConnected(hopC, hopTo)) {
				for (uint hopI = 0; hopI < gHopUId.length(); ++hopI)
					if ((gHopUT[hopI] == int(hopJ)) && (gHopGone.find(gHopUId[hopI]) < 0))
						gHopGone.insertLast(gHopUId[hopI]);
				gHopT[hopJ].SetNetMove(hopTo, hopUntil, true);
				continue;
			}
		}
		// 191: in an alarm this seat answers, its groups stand at the threatened front
		// 204: not for an attack's call (gFrCallAtk): its late groups wait at the hold point and join as in a push
		if (gFalToOk && !gFrCallAtk && !HopHeavyIn(hopJ) && ai.GroundConnected(hopC, gFalTo)) {
			++gFalGroups;
			if ((hopC.distance2D(gFalTo) > HOP_FREE) || !HopFoeNear(hopC, HOP_FIGHT))
				gHopT[hopJ].SetNetMove(gFalTo, hopUntil, true);
			continue;
		}
		if (!gHopAtOk || !ai.GroundConnected(hopC, gHopAt))
			continue;
		if ((hopD <= HOP_FREE) && HopFoeNear(hopC, HOP_FIGHT))
			continue;
		gHopT[hopJ].SetNetMove(gHopAt, hopUntil, true);
	}
	if (hopGo || (ai.frame - gHopLaunchAt >= 10 * SECOND))
		gHopLaunch = false;
}

// apex-patch (local) 176: why this seat may give no metal now, "" when it may. The team's T2 and first gantry come first.
string HopGiftHold()
{
	if (Market::TeamGantActive() && (ai.ReadTeamValue(Market::gTgSeat, Market::TV_TG_SHORT, 0.f) > 0.f))
		return "short";
	if (Market::TeamTechActive() && (ai.ReadTeamValue(Market::gTtSeat, Market::TV_TT_SHORT, 0.f) > 0.f))
		return "short";
	const bool hopHost = Market::TeamGantIsHost();
	if (ai.GetTunable("apex_metal_share", TUNE_METAL_SHARE) <= 0.f)
		return (!gHopEco || hopHost || Market::TeamTechIsSeat()) ? "off" : "";
	// the host saves for the team's first gantry from the moment it can be paid until it stands
	if (hopHost && ((Market::gTgState == 1)
			|| ((Market::gTgState == 0) && (ai.ReadTeamValue(ai.teamId, Market::TV_TG_READY, 0.f) > 0.5f))))
		return "host";
	if (Market::RgnRiseSeat() == ai.teamId)   // 178: our super cannon rises
		return "gun";
	return "";
}

// A FULL BANK GIVES TO AN EMPTY ONE (172 D9, widened by 176: any seat, not only an economy seat). Metal above HOP_GIFT_KEEP
// of storage is surplus. Every seat decides alone, so the pairs come from what all publish: the sender with the n-th largest
// surplus gives to the n-th emptiest fighting seat under HOP_GIFT_TO. ACCEPTED: values are up to 5 s old, so two senders
// may pick one receiver; it spends the extra or gives it on.
void HopGift()
{
	if (ai.frame < gHopGiftAt)
		return;
	gHopGiftAt = ai.frame + 5 * SECOND;
	Market::FloatOn();   // apex-patch (local) 214: the seat's float state and its published bank share are read at least every 5 s
	const float hopSt = Eco::MStor();
	const float hopCur = Eco::MCur();
	const float hopFill = (hopSt > 1.f) ? (hopCur / hopSt) : 1.f;
	const float hopRoomMe = HOP_GIFT_KEEP * hopSt - hopCur;
	const int hopGun = Market::RgnRiseSeat();   // 178: the seat whose super cannon rises, -1 none
	const float hopRoomPb = (hopGun == ai.teamId) ? (HOP_GIFT_GUN * hopSt - hopCur) : hopRoomMe;
	ai.PublishTeamValue(TV_HOPK, gHopEco ? 1.f : hopFill);
	ai.PublishTeamValue(TV_HOPKR, (hopRoomPb > 0.f) ? hopRoomPb : 0.f);
	const float hopOver = (hopSt > 1.f) ? -hopRoomMe : 0.f;
	string hopWhy = (hopOver >= 10.f) ? HopGiftHold() : "none";
	ai.PublishTeamValue(TV_HOPSU, (hopWhy == "") ? hopOver : 0.f);
	if (hopOver < 10.f)
		return;
	int hopRank = 0;     // senders ahead of us
	int hopSenders = 1;
	array<float> hopAhead;   // 178: their surpluses, largest first
	array<int> hopRId;   // receivers, emptiest first; ties to the lower id
	array<float> hopRK;
	array<Id>@ hopMates = ai.GetTeamIds();
	for (uint hopI = 0; (hopWhy == "") && (hopMates !is null) && (hopI < hopMates.length()); ++hopI) {
		const int hopT = int(hopMates[hopI]);
		if ((hopT == ai.teamId) || !HopFresh(hopT, TV_HOPB, 15))
			continue;
		const float hopSu = ai.ReadTeamValue(hopT, TV_HOPSU, 0.f);
		if (hopSu >= 10.f) {
			++hopSenders;
			if ((hopSu > hopOver) || ((hopSu == hopOver) && (hopT < ai.teamId))) {
				++hopRank;
				uint hopAi = 0;
				while ((hopAi < hopAhead.length()) && (hopAhead[hopAi] >= hopSu))
					++hopAi;
				hopAhead.insertAt(hopAi, hopSu);
			}
		}
		const float hopK = ai.ReadTeamValue(hopT, TV_HOPK, 1.f);
		if ((hopK >= HOP_GIFT_TO) || (hopT == hopGun))
			continue;
		uint hopAt = 0;
		while ((hopAt < hopRId.length()) && ((hopRK[hopAt] < hopK) || ((hopRK[hopAt] == hopK) && (hopRId[hopAt] < hopT))))
			++hopAt;
		hopRId.insertAt(hopAt, hopT);
		hopRK.insertAt(hopAt, hopK);
	}
	// 178: the senders fill the seat with the rising super cannon first, in rank order; the rest pair with the empty seats
	int hopTo = -1;
	float hopRoom = 0.f;
	if ((hopWhy == "") && (hopGun >= 0) && HopFresh(hopGun, TV_HOPB, 15)) {
		hopRoom = ai.ReadTeamValue(hopGun, TV_HOPKR, 0.f);
		uint hopAi = 0;
		while ((hopAi < hopAhead.length()) && (hopRoom >= 10.f)) {
			hopRoom -= hopAhead[hopAi];
			++hopAi;
		}
		if (hopRoom >= 10.f)
			hopTo = hopGun;
		else
			hopRank -= int(hopAi);
	}
	if ((hopWhy == "") && (hopTo < 0) && (hopRank >= int(hopRId.length())))
		hopWhy = "none-empty";
	if (hopWhy != "") {
		if (ai.frame >= gHopHeldLogAt) {
			gHopHeldLogAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: hp-gift t=" + ai.teamId + " held why=" + hopWhy + " over=" + int(hopOver)
				+ " bank%=" + int(hopFill * 100.f) + " rank=" + hopRank + " senders=" + hopSenders
				+ " receivers=" + hopRId.length());
		}
		return;
	}
	if (hopTo < 0) {
		hopTo = hopRId[uint(hopRank)];
		hopRoom = ai.ReadTeamValue(hopTo, TV_HOPKR, 0.f);
	}
	float hopAmt = hopOver;
	if (hopAmt > hopRoom)
		hopAmt = hopRoom;
	if (hopAmt < 10.f)
		return;
	ai.SendResources(hopAmt, 0.f, hopTo);
	gHopGiftM += hopAmt;
	if (ai.frame >= gHopGiftLogAt) {
		gHopGiftLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: hp-gift t=" + ai.teamId + " sum=" + int(gHopGiftM) + " last=" + int(hopAmt)
			+ " to=t" + hopTo + " bank%=" + int(hopFill * 100.f) + " rank=" + hopRank + " senders=" + hopSenders
			+ " receivers=" + hopRId.length());
	}
}

// BUILDERS STAY AT THE TURRET THEY BUILD BEHIND OUR ARMY (user 2026-12-20: "while there is an army between static defenses
// and the enemy army that is at least 0.5x of the enemy, our builders should not retreat from their current defensive
// building task"). RET_FIGHT is what the C++ builder guard and its damage retreat read; escort cover sets it too, but is
// quiet under the stock army. ACCEPTED: under half health the C++ still sends a builder home.
array<int> gHopBs;                    // builders flagged
array<int> gHopBsAt;                  // ... the frame each was last covered
int gHopBsLogAt = 0;

// our army between this place and theirs, against theirs: the circle whose far ends are the two
bool HopArmyBetween(const AIFloat3& in hopP)
{
	float hopFoeM = 0.f, hopCx = 0.f, hopCz = 0.f;
	const int hopNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int hopG = 0; hopG < hopNg; ++hopG) {
		const AIFloat3 hopQ = aiEnemyMgr.GetEnemyGroupPos(hopG);
		if (!OnMap(hopQ) || (hopQ.distance2D(hopP) > HOP_STAND_R))
			continue;
		float hopSl = 0.f;
		const float hopM = GroundArmyOf(hopG, hopSl);
		hopFoeM += hopM;
		hopCx += hopM * hopQ.x;
		hopCz += hopM * hopQ.z;
	}
	if (hopFoeM <= 1.f)
		return false;   // no army there: the old rules
	const AIFloat3 hopMid(0.5f * (hopP.x + hopCx / hopFoeM), 0.f, 0.5f * (hopP.z + hopCz / hopFoeM));
	float hopR = hopMid.distance2D(hopP);
	if (hopR < 300.f)
		hopR = 300.f;
	float hopOur = ai.GetAllyArmyMAt(hopMid, hopR);
	for (uint hopI = 0; hopI < gCombatId.length(); ++hopI) {
		CCircuitUnit@ hopU = ai.GetTeamUnit(Id(gCombatId[hopI]));
		if ((hopU is null) || (hopU.circuitDef is null) || Catalog::gFlyer[int(hopU.circuitDef.id)])
			continue;
		if (hopU.GetPos(ai.frame).distance2D(hopMid) <= hopR)
			hopOur += Catalog::gCostM[int(hopU.circuitDef.id)];
	}
	return hopOur >= ai.GetTunable("apex_build_stand", TUNE_BUILD_STAND) * hopFoeM;
}

// a land builder on an armed static, at its site
bool HopBuildsGun(CCircuitUnit@ hopU)
{
	if ((hopU is null) || (hopU.circuitDef is null) || Catalog::gFlyer[int(hopU.circuitDef.id)]
		|| hopU.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || Builder::IsRezzer(hopU))
		return false;
	IUnitTask@ hopK = hopU.task;
	if ((hopK is null) || (hopK.GetType() != Task::Type::BUILDER))
		return false;
	const AIFloat3 hopP = hopK.GetBuildPos();
	if (hopK.buildDef is null)   // apex-patch (local) 173: a hand helping a big turret stays like its builder
		return (Market::OtHelps(hopU) || Market::BgHelps(hopU)) && OnMap(hopP) && (hopU.GetPos(ai.frame).distance2D(hopP) <= 600.f);
	const int hopD = int(hopK.buildDef.id);
	return !Catalog::gMobile[hopD] && (Catalog::gPower[hopD] > 1.f) && OnMap(hopP)
		&& (hopU.GetPos(ai.frame).distance2D(hopP) <= 600.f);
}

bool HopStands(CCircuitUnit@ hopU)
{
	return (hopU !is null) && (gHopBs.find(int(hopU.id)) >= 0);
}

// the site of the turret such a builder is on is no danger to it
bool HopStandsAt(CCircuitUnit@ hopU, const AIFloat3& in hopP)
{
	if (!HopStands(hopU))
		return false;
	IUnitTask@ hopK = hopU.task;
	return (hopK !is null) && (hopK.GetType() == Task::Type::BUILDER) && (hopK.GetBuildPos().distance2D(hopP) <= 300.f);
}

void HopBuilders()
{
	const bool hopOn = HopOn() && (ai.GetTunable("apex_build_stand", TUNE_BUILD_STAND) > 0.f);
	for (int hopI = int(gHopBs.length()) - 1; hopI >= 0; --hopI) {
		CCircuitUnit@ hopU = ai.GetTeamUnit(Id(gHopBs[uint(hopI)]));
		if (hopOn && HopBuildsGun(hopU)) {
			if (HopArmyBetween(hopU.task.GetBuildPos()))
				gHopBsAt[uint(hopI)] = ai.frame;
			if (ai.frame - gHopBsAt[uint(hopI)] < 4 * SECOND) {
				hopU.AddAttribute(Unit::Attr::RET_FIGHT.type);   // again: the escort sweep takes the same mark off
				continue;
			}
		}
		if (hopU !is null)
			hopU.DelAttribute(Unit::Attr::RET_FIGHT.type);
		gHopBs.removeAt(uint(hopI));
		gHopBsAt.removeAt(uint(hopI));
	}
	if (!hopOn)
		return;
	for (uint hopI = 0; hopI < Market::gWorkers.length(); ++hopI) {
		CCircuitUnit@ hopU = Market::gWorkers[hopI];
		if (!HopBuildsGun(hopU) || HopStands(hopU) || !HopArmyBetween(hopU.task.GetBuildPos()))
			continue;
		hopU.AddAttribute(Unit::Attr::RET_FIGHT.type);
		gHopBs.insertLast(int(hopU.id));
		gHopBsAt.insertLast(ai.frame);
	}
	if ((gHopBs.length() > 0) && (ai.frame >= gHopBsLogAt)) {
		gHopBsLogAt = ai.frame + 15 * SECOND;
		AiLog(Factory::T() + "apex: build-stand t=" + ai.teamId + " builders=" + gHopBs.length());
	}
}

// every safety net tick, before the net's own orders
// apex-patch (local) 265: the sea front for the log, "-" when the seat is on land or its fleet has no place
string HopSeaText()
{
	AIFloat3 hstP;
	if (!gSfSea || !FlFrontPlace(hstP))
		return "-";
	return int(hstP.x) + "," + int(hstP.z);
}

void HopTick()
{
	SfTick();   // apex-patch (local) 265: at sea or on land, before the lane is picked
	HopBuilders();
	if (!HopOn()) {
		if (gHopPhase != HOP_HOLD)
			ai.PublishTeamValue(TV_HOPB, -1.f);
		gHopPhase = HOP_HOLD;
		gFrTeamPhase = HOP_HOLD;   // apex-patch (local) 204
		gHopRatio = -1.f;
		gHopFirst = false;
		gHopBehind = false;
		gHopMul = 1.f;
		gHopRezOk = false;
		gHopRU.resize(0);
		gHopGone.resize(0);
		gHopStandOk = false;   // apex-patch (local) 246
		FalStop();   // apex-patch (local) 191
		FrStop();   // apex-patch (local) 204
		BtTick();   // apex-patch (local) 184: gives the heavies back
		FlTick();   // apex-patch (local) 189: the fleet does not depend on the land push
		return;
	}
	ai.PublishTeamValue(TV_HOPB, float(ai.frame));
	HopPoint();
	const bool hopFal = FalOn();   // apex-patch (local) 191
	if (hopFal)
		FalSense();
	else
		FalStop();
	if (FrOn())   // apex-patch (local) 204: this seat runs the patch
		ai.PublishTeamValue(TV_LPB, float(ai.frame));
	else
		FrStop();
	HopGroups();
	float hopM = 0.f, hopN = 0.f, hopX = 0.f, hopZ = 0.f;
	for (uint hopJ = 0; hopJ < gHopT.length(); ++hopJ) {
		hopM += gHopTM[hopJ];
		hopX += gHopTM[hopJ] * gHopTX[hopJ];
		hopZ += gHopTM[hopJ] * gHopTZ[hopJ];
		if (gHopAtOk && (AIFloat3(gHopTX[hopJ], 0.f, gHopTZ[hopJ]).distance2D(gHopAt) <= HOP_NEAR))
			hopN += gHopTM[hopJ];
	}
	// apex-patch (local) 184: the heavies breakthrough holds are in no group but are army: in the metal, and in the near
	// figure when near the hold point (not twice when a group still has them). Only those waiting and the groups give
	// the middle; with none of those, the heavies out do, so the team's middle is never the origin.
	float hopW = hopM;
	float hopOm = 0.f, hopOx = 0.f, hopOz = 0.f;
	for (uint hopBi = 0; hopBi < gBtU.length(); ++hopBi) {
		if (gHopUId.find(gBtU[hopBi].id) >= 0)
			continue;
		const float hopBc = Catalog::ValidId(gBtU[hopBi].def) ? Catalog::gCostM[gBtU[hopBi].def] : 0.f;
		hopM += hopBc;
		if (gHopAtOk && (gBtU[hopBi].last.distance2D(gHopAt) <= HOP_NEAR))
			hopN += hopBc;
		if (gBtU[hopBi].st == BT_WAIT) {
			hopW += hopBc;
			hopX += hopBc * gBtU[hopBi].last.x;
			hopZ += hopBc * gBtU[hopBi].last.z;
		} else {
			hopOm += hopBc;
			hopOx += hopBc * gBtU[hopBi].last.x;
			hopOz += hopBc * gBtU[hopBi].last.z;
		}
	}
	const float hopPx = (hopW > 1.f) ? (hopX / hopW) : ((hopOm > 1.f) ? (hopOx / hopOm) : 0.f);
	const float hopPz = (hopW > 1.f) ? (hopZ / hopW) : ((hopOm > 1.f) ? (hopOz / hopOm) : 0.f);
	ai.PublishTeamValue(TV_HOPM, hopM);
	ai.PublishTeamValue(TV_HOPN, hopN);
	ai.PublishTeamValue(TV_HOPX, hopPx);
	ai.PublishTeamValue(TV_HOPZ, hopPz);
	const int hopL = HopLeader();
	if (hopL == ai.teamId) {
		if (hopFal)
			FalLead();   // 191: first, so an alarm ends a push in the same tick
		HopLead();
		FrBeat();   // apex-patch (local) 204: this seat leads (the look of the fronts is stepped from main.as's chunks, FrStepTick)
	} else {
		gHopWasLead = false;
		FrNotLead();   // 204
	}
	if (hopFal)
		FalRead(hopL);   // 204: before HopRead, which needs to know whether this seat answers an alarm
	HopRead(hopL);
	HopStandNote(hopW > 1.f, hopPx, hopPz);   // apex-patch (local) 246: the phase of this tick, the middle of this seat
	FrCall();   // 204: a front's attack takes the raid squads' units, after the alarm's say
	FrSense();   // 204: this seat's army at each front, and whether it answers an alarm
	HopSeat();
	HopRezPlace(hopW > 1.f, AIFloat3(hopPx, 0.f, hopPz));
	HopRaidKeep();
	HopRaidAct();
	HopOrders();
	if (hopFal)
		FalAct();   // 191: after the group orders
	BtTick();   // apex-patch (local) 184: after the group orders, which it replaces for the heavies it holds
	FlTick();   // apex-patch (local) 189: the bot's fleet, after the army's push target it reads
	HopGift();
	if (ai.frame >= gHopLogAt) {
		gHopLogAt = ai.frame + 15 * SECOND;
		AiLog(Factory::T() + "apex: hold-push t=" + ai.teamId + " lead=t" + hopL + " phase=" + gHopPhase
			+ " ratio=" + formatFloat(gHopRatio, "", 0, 2) + " ours=" + int(FalOurM()) + " all=" + int(OurArmyM())
			+ " theirs=" + int(FoeArmyM()) + " foeSeen=" + int(FoeSeenM()) + " alarm=" + (FalAlarm() ? ("t" + gFalSeat) : "-")   // 210
			+ " hold=" + (gHopAtOk ? (int(gHopAt.x) + "," + int(gHopAt.z)) : "-")
			+ " lane=" + gHopLaneSrc
			+ " stand=" + (gHopStandOk ? (int(gHopStand.x) + "," + int(gHopStand.z)) : "-")   // 246
			+ " sea=" + HopSeaText()   // apex-patch (local) 265
			+ " to=" + (gHopToOk ? (int(gHopTo.x) + "," + int(gHopTo.z)) : "-")
			+ " groups=" + gHopT.length() + " mainM=" + int(hopM) + " nearM=" + int(hopN)
			+ " armyFirst=" + (HopArmyFirst() ? 1 : 0) + " rezShort=" + (HopRezShort() ? 1 : 0));
	}
}

}  // namespace Military
