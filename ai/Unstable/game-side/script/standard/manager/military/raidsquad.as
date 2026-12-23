namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 171: NEW UNITS ANSWER A RAID, THE FRONT STAYS (user 2026-12-20: "the whole army should not divert
// from the front when a raid comes through. new units built should deal with the raid"; spec
// docs/superpowers/specs/2026-12-20-apex-raid-answer-design.md). Each seat sent whole groups at the same breach, alone:
// 2.6-5.8k of metal at raids of 31-440. Now single units near our own base and not at, ahead of or half way to a front go,
// nearest first, until the team's sum is ANSWER_PARITY of the raid. Seats publish what they sent and how near their next
// free unit is; the nearest sends first. A massive raid (RaidMassive) still draws whole groups (safetynet.as SnAct).
// ACCEPTED: with no fresh unit near, a small raid may kill mexes first; the DLL's own group search may still turn a front
// group; one raid a seat at a time.
//------------------------------------------------------------------------------
const string TV_RSQX = "rsqx";
const string TV_RSQZ = "rsqz";
const string TV_RSQM = "rsqm";   // metal sent at that raid
const string TV_RSQD = "rsqd";   // distance of the nearest free unit, -1 = none
const string TV_RSQF = "rsqf";   // frame, -1 = no raid
const float RSQ_SAME = 1200.f;     // one raid within this
const float RSQ_HOME = 2000.f;     // a unit near its own base
const float RSQ_REACH = 5000.f;    // not sent further than this
const float RSQ_FRONT_F = 0.2f;    // a lane point this far forward is a real front, not a back seat's rally
const float RSQ_FIT = 800.f;       // a unit that covers the rest may be this much further than the nearest
const float RSQ_LEAVE = 600.f;     // past our hull by this the raid has left
const int RSQ_HOLD_S = 120;        // a squad is let go after this, whatever stands there

array<int> gRsqU;                  // unit ids held
array<float> gRsqBX, gRsqBZ, gRsqBM;   // this tick's bare breaches
array<int> gRsqBR;                 // apex-patch (local) 197: ... and the rank of each (1 own home, 2 an ally's home, 3 the rest)
int gRsqRank = 3;                  // 197: the rank of the raid the squad looks at
AIFloat3 gRsqAt;
AIFloat3 gRsqOrd;                  // where the squad was last sent
bool gRsqLive = false;             // a raid is being looked at
float gRsqM = 0.f;
float gRsqGroupM = 0.f;            // whole groups sent at a massive raid, last tick
int gRsqSince = 0;
int gRsqSeenAt = 0;
int gRsqHeldAt = 0;                // the squad's first take
int gRsqLogAt = 0;

//------------------------------------------------------------------------------
// apex-patch (local) 197: A BOT ANSWERS A RAID ON ITS OWN BASE FIRST (user 2026-12-20: "why is neb_ t6 AI no redirecting
// units to defend against a raid?", "bots answer raids on their own base first, as this would apply to all maps"; spec
// docs/superpowers/specs/2026-12-20-apex-raid-home-first-design.md). 171 took the largest bare breach, one at a time, inside
// the team hull, so t6's squad stayed 4-5k away at the front while hovertanks killed its base. A raid on a base is now a
// breach with a rank: 1 on our own home, 2 on an ally's (published by the ally), 3 the rest. The code is at the end of this file.
// ACCEPTED: nothing is sent when no free unit is near; unseen raiders are not answered; two raids at once go one after the other.
//------------------------------------------------------------------------------
const string TV_RHFX = "rhfx";     // this seat's largest bare raid on its own home
const string TV_RHFZ = "rhfz";
const string TV_RHFM = "rhfm";
const string TV_RHFF = "rhff";     // frame, -1 = none
const float RHF_BUILD_R = 800.f;   // a raid this near a finished building of ours that is itself near home is on our base
const float RHF_BASE_R = 3500.f;   // ... near home
const float RHF_OUT = 1000.f;      // the gathering building is this far from the raid, out of its reach
const float RHF_PLAN_R = 3500.f;   // buildings looked at for the gathering point and the shore
const float RHF_ARRIVE = 350.f;    // a unit this near the gathering point is there
const int RHF_GATHER_S = 10;       // all go this long after the first was taken
const int RHF_SEEN_S = 6;          // the raid is cleared this long after it was last seen
const float RHF_TURN_SHARE = 0.5f; // a raid turns a squad only when it is this share of the one the squad is on ...
const float RHF_TURN_MIN = 300.f;  // ... and this much metal: a lone scout turns nothing
const int RHF_FLIP_S = 5;          // the shore/land goal flips at most this often
const int RHF_GRP_REST_S = 20;     // our groups rest this long after RSQ_HOLD_S of being sent
const float RHF_HOLD_R = 1500.f;   // our groups this near a hold point that is not near home are the front's

array<float> gRhfX, gRhfZ, gRhfM;  // raids on a base, last look
array<int> gRhfK;                  // ... and the rank of each
int gRhfScanAt = -100000;
bool gRhfSeen = false;
int gRhfLastAt = 0;
AIFloat3 gRhfTopAt;
float gRhfTopM = 0.f;
float gRhfGroupM = 0.f;            // metal of our own groups sent at it this tick
bool gRhfGone = false;             // the squad has left the gathering point
bool gRhfJust = false;             // ... this tick
bool gRhfShoreOk = false;          // the raiders are where the units cannot walk: they go to the shore
AIFloat3 gRhfShore;
bool gRhfGatherOk = false;         // the gathering building
AIFloat3 gRhfGather;
int gRhfGatherId = -1;
bool gRhfGathLogged = false;
array<int> gRhfDefSeen;            // defs logged once, with their flags
array<IUnitTask@> gRhfGT;          // our groups sent at the raid: they stay candidates until it ends
int gRhfChkAt = 0;                 // next look at whether the raiders are on water or land
int gRhfLandRead = -1;             // the last reading: 1 land, 0 water, -1 none (a flip needs two equal readings in a row)
int gRhfFlipAt = -100000;          // ... and when the goal last flipped
int gRhfGrpFrom = 0;               // our groups were first sent at this raid at this frame
int gRhfGrpRest = 0;               // no groups sent before this frame

bool RsqOn()
{
	return (ai.GetTunable("apex_raid_squad", TUNE_RAID_SQUAD) > 0.f)
		&& (ai.GetTunable("apex_safety_net", TUNE_SAFETY_NET) > 0.f);
}

bool RsqHolds(int rsqId)
{
	return gRsqU.find(rsqId) >= 0;
}

bool RsqDef(const CCircuitDef@ rsqDef)
{
	if (!GgcDef(rsqDef))
		return false;
	const int rsqD = int(rsqDef.id);
	return Catalog::gHitsLand[rsqD] && (Catalog::gSurfDps[rsqD] > 0.f) && Market::LineCombat(rsqD)
		&& !rsqDef.IsRoleAny(Unit::Role::SCOUT.mask | Unit::Role::SUPPORT.mask);
}

bool RsqRealLane(const AIFloat3& in rsqL)
{
	// apex-patch (local) 246: measured from this seat's own home toward the enemy anchor. ForwardFraction's origin is the
	// holdings' centroid, which outposts drag across the map, so a corner seat's base rim read 0.57 and passed (t0 at
	// 1728,896, 1000 from home): its army held in its base instead of at a teammate's front.
	if (!OnMap(rsqL))
		return false;
	if ((ai.GetTunable("apex_lane_real_home", TUNE_LANE_REAL_HOME) > 0.f) && Builder::gHomeSet) {
		const AIFloat3 rrlE = Front::FoeAnchor();
		const float rrlDx = rrlE.x - Builder::gHomePos.x;
		const float rrlDz = rrlE.z - Builder::gHomePos.z;
		const float rrlSq = rrlDx * rrlDx + rrlDz * rrlDz;
		if (OnMap(rrlE) && (rrlSq >= 1.f))
			return ((rsqL.x - Builder::gHomePos.x) * rrlDx + (rsqL.z - Builder::gHomePos.z) * rrlDz) / rrlSq >= RSQ_FRONT_F;
	}
	return ForwardFraction(rsqL) >= RSQ_FRONT_F;
}

// within 600 of any seat's real front
bool RsqAtFront(const AIFloat3& in rsqP)
{
	if (OnMap(gLaneAt) && (rsqP.distance2D(gLaneAt) <= 600.f) && RsqRealLane(gLaneAt))
		return true;
	array<Id>@ rsqMates = ai.GetTeamIds();
	for (uint rsqI = 0; (rsqMates !is null) && (rsqI < rsqMates.length()); ++rsqI) {
		const int rsqT = int(rsqMates[rsqI]);
		if (rsqT == ai.teamId)
			continue;
		const float rsqF = ai.ReadTeamValue(rsqT, TV_LANEF, -1.f);
		if ((rsqF < 0.f) || (ai.frame - int(rsqF) > 30 * SECOND))
			continue;
		const AIFloat3 rsqL(ai.ReadTeamValue(rsqT, TV_LANEX, -1.f), 0.f, ai.ReadTeamValue(rsqT, TV_LANEZ, -1.f));
		if (OnMap(rsqL) && (rsqP.distance2D(rsqL) <= 600.f) && RsqRealLane(rsqL))
			return true;
	}
	return false;
}

// a fresh unit's place: near our own base, and not at, ahead of or past half way to the front
bool RsqPlace(const AIFloat3& in rsqP)
{
	if (!OnMap(rsqP) || !Builder::gHomeSet || (rsqP.distance2D(Builder::gHomePos) > RSQ_HOME) || RsqAtFront(rsqP))
		return false;
	if (!RsqRealLane(gLaneAt))
		return true;
	return (ForwardFraction(rsqP) < ForwardFraction(gLaneAt))
		&& (rsqP.distance2D(gLaneAt) >= 0.5f * gLaneAt.distance2D(Builder::gHomePos));
}

bool RsqFree(CCircuitUnit@ rsqU)
{
	if ((rsqU is null) || !RsqDef(rsqU.circuitDef))
		return false;
	const int rsqId = int(rsqU.id);
	if (RsqHolds(rsqId) || GgcHolds(rsqU) || GgcOther(rsqId) || BtHolds(rsqId))   // 184: a heavy taken for the push
		return false;
	IUnitTask@ rsqT = rsqU.task;
	if (rsqT !is null) {
		const int rsqTy = rsqT.GetType();
		if (rsqTy == Task::Type::FIGHTER) {
			const int rsqFt = rsqT.GetFightType();
			if ((rsqFt != Task::FightType::DEFEND) && (rsqFt != Task::FightType::ATTACK) && (rsqFt != Task::FightType::RAID))
				return false;
		} else if (rsqTy != Task::Type::IDLE) {
			return false;
		}
	}
	return RsqPlace(rsqU.GetPos(ai.frame));
}

float RsqCost(int rsqId)
{
	CCircuitUnit@ rsqU = ai.GetTeamUnit(Id(rsqId));
	return ((rsqU is null) || (rsqU.circuitDef is null)) ? 0.f : Catalog::gCostM[int(rsqU.circuitDef.id)];
}

float RsqOwnM()
{
	float rsqS = 0.f;
	for (uint rsqI = 0; rsqI < gRsqU.length(); ++rsqI)
		rsqS += RsqCost(gRsqU[rsqI]);
	return rsqS;
}

// is this teammate looking at the raid at rsqAt, with a fresh value
bool RsqMateOn(int rsqT, const AIFloat3& in rsqAt)
{
	const float rsqF = ai.ReadTeamValue(rsqT, TV_RSQF, -1.f);
	if ((rsqF < 0.f) || (ai.frame - int(rsqF) > 5 * SECOND))
		return false;
	const AIFloat3 rsqP(ai.ReadTeamValue(rsqT, TV_RSQX, -1.f), 0.f, ai.ReadTeamValue(rsqT, TV_RSQZ, -1.f));
	return OnMap(rsqP) && (rsqP.distance2D(rsqAt) <= RSQ_SAME);
}

// metal the other seats have sent at it
float RsqMatesM(const AIFloat3& in rsqAt)
{
	float rsqS = 0.f;
	array<Id>@ rsqMates = ai.GetTeamIds();
	for (uint rsqI = 0; (rsqMates !is null) && (rsqI < rsqMates.length()); ++rsqI) {
		const int rsqT = int(rsqMates[rsqI]);
		if ((rsqT != ai.teamId) && RsqMateOn(rsqT, rsqAt))
			rsqS += ai.ReadTeamValue(rsqT, TV_RSQM, 0.f);
	}
	return rsqS;
}

// a teammate has a free unit nearer than rsqD (ties to the lower team)
bool RsqMateNearer(const AIFloat3& in rsqAt, float rsqD)
{
	array<Id>@ rsqMates = ai.GetTeamIds();
	for (uint rsqI = 0; (rsqMates !is null) && (rsqI < rsqMates.length()); ++rsqI) {
		const int rsqT = int(rsqMates[rsqI]);
		if ((rsqT == ai.teamId) || !RsqMateOn(rsqT, rsqAt))
			continue;
		const float rsqO = ai.ReadTeamValue(rsqT, TV_RSQD, -1.f);
		if ((rsqO >= 0.f) && ((rsqO < rsqD) || ((rsqO <= rsqD) && (rsqT < ai.teamId))))
			return true;
	}
	return false;
}

void RsqPublish(float rsqSentM, float rsqNear)
{
	ai.PublishTeamValue(TV_RSQX, gRsqAt.x);
	ai.PublishTeamValue(TV_RSQZ, gRsqAt.z);
	ai.PublishTeamValue(TV_RSQM, rsqSentM);
	ai.PublishTeamValue(TV_RSQD, rsqNear);
	ai.PublishTeamValue(TV_RSQF, gRsqLive ? float(ai.frame) : -1.f);
}

void RsqReleaseAll(const string &in rsqWhy)
{
	const int rsqN = int(gRsqU.length());
	for (uint rsqI = 0; rsqI < gRsqU.length(); ++rsqI) {
		CCircuitUnit@ rsqU = ai.GetTeamUnit(Id(gRsqU[rsqI]));
		if (rsqU !is null) {
			rsqU.CmdStop();   // first: a stock-controlled unit's script orders are dropped
			rsqU.SetScriptFree(false);
		}
	}
	gRsqU.resize(0);
	if (rsqN > 0)
		AiLog(Factory::T() + "apex: raid-squad t=" + ai.teamId + " ev=release why=" + rsqWhy + " n=" + rsqN
			+ " at=" + int(gRsqAt.x) + "," + int(gRsqAt.z));
	gRsqLive = false;
	gRsqM = 0.f;
	gRsqGroupM = 0.f;
	RhfReset();   // 197
	RsqPublish(0.f, -1.f);
}

// Every tick, before anything can return: forget the dead, let go of a unit the DLL took (a hurt retreat), follow the
// raid, release when it is gone.
void RsqKeep()
{
	gRsqBX.resize(0);
	gRsqBZ.resize(0);
	gRsqBM.resize(0);
	gRsqBR.resize(0);   // 197
	for (int rsqI = int(gRsqU.length()) - 1; rsqI >= 0; --rsqI) {
		CCircuitUnit@ rsqU = ai.GetTeamUnit(Id(gRsqU[uint(rsqI)]));
		if (rsqU is null) {
			gRsqU.removeAt(uint(rsqI));
			continue;
		}
		IUnitTask@ rsqT = rsqU.task;
		if ((rsqT !is null) && (rsqT.GetType() != Task::Type::IDLE)) {
			rsqU.SetScriptFree(false);
			gRsqU.removeAt(uint(rsqI));
		}
	}
	if (!gRsqLive)
		return;
	if (!RsqOn()) {
		RsqReleaseAll("off");
		return;
	}
	if ((gRsqU.length() > 0) && (ai.frame - gRsqHeldAt >= RSQ_HOLD_S * SECOND)) {
		RsqReleaseAll("long");
		return;
	}
	int rsqG = -1;
	float rsqGM = 0.f;
	float rsqGD = RSQ_SAME;
	const bool rsqHomeR = (gRsqRank <= 2) && RhfOn();   // 197: a home raid is followed whatever the hull, and by its land and hover fighters only
	const int rsqNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int rsqI = 0; rsqI < rsqNg; ++rsqI) {
		const AIFloat3 rsqP = aiEnemyMgr.GetEnemyGroupPos(rsqI);
		if (!OnMap(rsqP))
			continue;
		const float rsqD = rsqP.distance2D(gRsqAt);
		if (rsqD > rsqGD)
			continue;
		if (!rsqHomeR && Market::gThOk && (Market::gThR.length() == uint(Market::PF_RAYS))
			&& (rsqP.distance2D(Market::gThMid) > Market::gThR[Market::TeamRayOf(rsqP)] + RSQ_LEAVE))
			continue;
		if ((gRsqRank == 1) && rsqHomeR && RhfChased(rsqP))
			continue;   // 197: no chase: it has gone far from home, or to the front's side
		if ((gRsqRank == 2) && rsqHomeR && !RhfAllyNames(rsqP))
			continue;   // 197: an ally's raid is followed while an ally still publishes one there
		float rsqMm = 0.f;
		if (rsqHomeR) {
			rsqMm = RhfRaiderM(rsqI);
		} else {
			float rsqSl = 0.f;
			rsqMm = GroundArmyOf(rsqI, rsqSl);
		}
		if (rsqMm <= 0.f)
			continue;
		rsqG = rsqI;
		rsqGD = rsqD;
		rsqGM = rsqMm;
	}
	if (rsqG >= 0) {
		gRsqAt = aiEnemyMgr.GetEnemyGroupPos(rsqG);
		gRsqM = rsqGM;
		gRsqSeenAt = ai.frame;
	} else if (ai.frame - gRsqSeenAt >= 6 * SECOND) {
		RsqReleaseAll("gone");
	}
}

// a bare breach of this tick (SafetyNetStat)
void RsqNote(const AIFloat3& in rsqP, float rsqM)
{
	gRsqBX.insertLast(rsqP.x);
	gRsqBZ.insertLast(rsqP.z);
	gRsqBM.insertLast(rsqM);
	gRsqBR.insertLast(3);   // 197
}

// whole groups were sent at a massive raid (SnAct): told to the team in the same tick, so the next seat counts them
void RsqGroups(float rsqSentM, const AIFloat3& in rsqP)
{
	// 197: the larger of SnAct's groups and those sent at a home raid (the same groups may be in both)
	const float rsqGrp = (rsqSentM > gRhfGroupM) ? rsqSentM : gRhfGroupM;
	gRsqGroupM = rsqGrp;
	if (gRsqLive) {
		ai.PublishTeamValue(TV_RSQM, RsqOwnM() + rsqGrp);
	} else if (rsqSentM > 0.f) {
		ai.PublishTeamValue(TV_RSQX, rsqP.x);
		ai.PublishTeamValue(TV_RSQZ, rsqP.z);
		ai.PublishTeamValue(TV_RSQM, rsqSentM);
		ai.PublishTeamValue(TV_RSQD, -1.f);
		ai.PublishTeamValue(TV_RSQF, float(ai.frame));
	}
}

void RsqTake(CCircuitUnit@ rsqU, float rsqD)
{
	if (gRsqU.length() == 0)
		gRsqHeldAt = ai.frame;
	gRsqU.insertLast(int(rsqU.id));
	rsqU.SetScriptFree(true);   // first: the DLL drops RemoveUnit on a stock-controlled unit's fighter task
	IUnitTask@ rsqT = rsqU.task;
	if ((rsqT !is null) && (rsqT.GetType() != Task::Type::IDLE))
		rsqT.RemoveUnit(rsqU);
	AIFloat3 rsqTo = RhfGoal();   // 197: the shore for raiders on the water
	rsqTo.y = ai.GetElevationAt(rsqTo);
	if (RhfWaiting() && (rsqU.GetPos(ai.frame).distance2D(gRsqAt) > gRhfGather.distance2D(gRsqAt)))   // a unit already nearer the raid does not walk back
		rsqU.CmdMoveTo(RhfGatherPoint());   // 197: a home raid is met together, at our building out of its reach
	else
		rsqU.CmdFightTo(rsqTo);
	AiLog(Factory::T() + "apex: raid-squad t=" + ai.teamId + " ev=take " + rsqU.circuitDef.GetName() + " #" + rsqU.id
		+ " m=" + int(Catalog::gCostM[int(rsqU.circuitDef.id)]) + " d=" + int(rsqD)
		+ " raid=" + int(gRsqAt.x) + "," + int(gRsqAt.z) + " raidM=" + int(gRsqM));
}

void RsqAct()
{
	if (!RsqOn())
		return;
	gRhfGroupM = 0.f;   // 197
	const bool rhfOn = RhfOn();
	if (rhfOn)
		RhfNote();   // 197: raids on a base join the breaches, each with its rank
	// a seat with no squad looks at the largest bare breach the team has not covered
	if (gRsqU.length() == 0) {
		// (the one it was already looking at first, so two raids of like size do not restart its wait)
		int rsqB = -1;
		bool rsqBSame = false;
		for (uint rsqI = 0; rsqI < gRsqBM.length(); ++rsqI) {
			const AIFloat3 rsqP(gRsqBX[rsqI], 0.f, gRsqBZ[rsqI]);
			const bool rsqSame = gRsqLive && (rsqP.distance2D(gRsqAt) <= RSQ_SAME);
			// 197: a better rank first (all 3 with the switch off: as before), then the one already looked at, then the largest
			if ((rsqB >= 0) && ((gRsqBR[rsqI] > gRsqBR[uint(rsqB)]) || ((gRsqBR[rsqI] == gRsqBR[uint(rsqB)])
				&& ((rsqBSame && !rsqSame) || ((rsqBSame == rsqSame) && (gRsqBM[rsqI] <= gRsqBM[uint(rsqB)]))))))
				continue;
			if (RsqMatesM(rsqP) < gRsqBM[rsqI] * ANSWER_PARITY) {
				rsqB = int(rsqI);
				rsqBSame = rsqSame;
			}
		}
		if (rsqB < 0) {
			if (gRsqLive)
				RsqReleaseAll("covered");
			return;
		}
		const AIFloat3 rsqNew(gRsqBX[uint(rsqB)], 0.f, gRsqBZ[uint(rsqB)]);
		const bool rsqFresh = !gRsqLive || (rsqNew.distance2D(gRsqAt) > RSQ_SAME);
		if (rsqFresh)
			gRsqSince = ai.frame;
		gRsqLive = true;
		gRsqAt = rsqNew;
		gRsqM = gRsqBM[uint(rsqB)];
		gRsqSeenAt = ai.frame;
		if (rsqFresh || (gRsqBR[uint(rsqB)] != gRsqRank))
			RhfBegin(gRsqBR[uint(rsqB)], true);   // 197
	} else if (rhfOn && gRsqLive && (gRsqRank > 1)) {
		RhfTurn();   // 197: a raid on our own home takes over a squad out on another
	}
	if (rhfOn && gRsqLive) {
		RhfWave();      // 197: a new wave after the squad was wiped out gathers again
		RhfRecheck();   // 197: raiders that come ashore, or go back to sea
	}
	if (!gRsqLive)
		return;
	const AIFloat3 rsqGoal = RhfGoal();   // 197: the raid, or the shore for raiders on the water
	const float rsqWant = gRsqM * ANSWER_PARITY;
	const float rsqMates = RsqMatesM(gRsqAt) + HopRaidM(gRsqAt);   // 172: the main group sent counts
	float rsqOwn = RsqOwnM();

	// the free units, with their distance
	array<CCircuitUnit@> rsqC;
	array<float> rsqCd;
	array<float> rsqCm;
	for (uint rsqI = 0; rsqI < gCombatId.length(); ++rsqI) {
		CCircuitUnit@ rsqU = ai.GetTeamUnit(Id(gCombatId[rsqI]));
		if (!RsqFree(rsqU))
			continue;
		const AIFloat3 rsqP = rsqU.GetPos(ai.frame);
		const float rsqD = rsqP.distance2D(rsqGoal);
		if ((rsqD > RSQ_REACH) || !ai.GroundConnected(rsqP, rsqGoal))
			continue;
		rsqC.insertLast(rsqU);
		rsqCd.insertLast(rsqD);
		rsqCm.insertLast(Catalog::gCostM[int(rsqU.circuitDef.id)]);
	}
	float rsqNear = -1.f;
	for (uint rsqI = 0; rsqI < rsqCd.length(); ++rsqI)
		if ((rsqNear < 0.f) || (rsqCd[rsqI] < rsqNear))
			rsqNear = rsqCd[rsqI];
	const bool rsqTurn = (rsqNear >= 0.f) && (ai.frame - gRsqSince >= 2 * SECOND) && !RsqMateNearer(gRsqAt, rsqNear);
	while (rsqTurn && (rsqC.length() > 0)) {
		const float rsqLeft = rsqWant - rsqMates - gRsqGroupM - rsqOwn;
		if (rsqLeft <= 0.f)
			break;
		int rsqBest = 0;
		for (uint rsqI = 1; rsqI < rsqCd.length(); ++rsqI)
			if (rsqCd[rsqI] < rsqCd[uint(rsqBest)])
				rsqBest = int(rsqI);
		// the cheapest single unit that covers the rest, when it is hardly further than the nearest
		const float rsqMax = rsqCd[uint(rsqBest)] + RSQ_FIT;
		int rsqFit = -1;
		for (uint rsqI = 0; rsqI < rsqCd.length(); ++rsqI) {
			if ((rsqCm[rsqI] < rsqLeft) || (rsqCd[rsqI] > rsqMax))
				continue;
			if ((rsqFit < 0) || (rsqCm[rsqI] < rsqCm[uint(rsqFit)]))
				rsqFit = int(rsqI);
		}
		if (rsqFit >= 0)
			rsqBest = rsqFit;
		const uint rsqK = uint(rsqBest);
		RsqTake(rsqC[rsqK], rsqCd[rsqK]);
		rsqOwn += rsqCm[rsqK];
		rsqC.removeAt(rsqK);
		rsqCd.removeAt(rsqK);
		rsqCm.removeAt(rsqK);
	}
	// 197: no single unit is left and the raid is on our own home: our own groups near home go for the rest
	if (rhfOn && (gRsqRank == 1) && (rsqC.length() == 0) && (rsqWant - rsqMates - rsqOwn > 0.f))
		RhfGroups(rsqWant - rsqMates - rsqOwn);
	else
		gRhfGT.resize(0);   // the groups sent are let go to their own orders
	rsqNear = -1.f;
	for (uint rsqI = 0; rsqI < rsqCd.length(); ++rsqI)
		if ((rsqNear < 0.f) || (rsqCd[rsqI] < rsqNear))
			rsqNear = rsqCd[rsqI];
	if (rsqWant - rsqMates - gRsqGroupM - rsqOwn <= 0.f)
		rsqNear = -1.f;   // needs no more: not in a teammate's way

	// follow it: all when it has moved, else the ones standing idle away from it
	const bool rsqMoved = gRsqAt.distance2D(gRsqOrd) > 200.f;
	if (rsqMoved)
		gRsqOrd = gRsqAt;
	AIFloat3 rsqTo = rsqGoal;
	rsqTo.y = ai.GetElevationAt(rsqTo);
	const bool rhfWait = rhfOn && RhfGatherStep(rsqWant - rsqMates - gRsqGroupM);   // 197: true while the squad gathers
	const bool rhfJust = gRhfJust;
	gRhfJust = false;
	for (uint rsqI = 0; (rsqI < gRsqU.length()) && !rhfWait; ++rsqI) {
		CCircuitUnit@ rsqU = ai.GetTeamUnit(Id(gRsqU[rsqI]));
		if (rsqU is null)
			continue;
		if (rhfJust || rsqMoved || ((rsqU.CmdQueueSize() == 0) && (rsqU.GetPos(ai.frame).distance2D(rsqGoal) > 300.f)))
			rsqU.CmdFightTo(rsqTo);
	}
	RsqPublish(rsqOwn + gRsqGroupM, rsqNear);
	if (ai.frame >= gRsqLogAt) {
		gRsqLogAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: raid-squad t=" + ai.teamId + " raid=" + int(gRsqAt.x) + "," + int(gRsqAt.z)
			+ " raidM=" + int(gRsqM) + " want=" + int(rsqWant) + " mates=" + int(rsqMates) + " own=" + int(rsqOwn)
			+ " groups=" + int(gRsqGroupM) + " n=" + gRsqU.length() + " free=" + rsqC.length() + " near=" + int(rsqNear));
	}
}

// this seat's fighting metal standing at real fronts (log only)
float RsqFrontM()
{
	float rsqS = 0.f;
	for (uint rsqI = 0; rsqI < gCombatId.length(); ++rsqI) {
		CCircuitUnit@ rsqU = ai.GetTeamUnit(Id(gCombatId[rsqI]));
		if ((rsqU !is null) && (rsqU.circuitDef !is null) && RsqAtFront(rsqU.GetPos(ai.frame)))
			rsqS += Catalog::gCostM[int(rsqU.circuitDef.id)];
	}
	return rsqS;
}

// apex-patch (local) 197 ----------------------------------------------------------------------------------------------

bool RhfOn()
{
	return (ai.GetTunable("apex_raid_home", TUNE_RAID_HOME) > 0.f) && RsqOn() && Builder::gHomeSet;
}

// the squad is let go, or has never been: the next raid starts afresh
void RhfReset()
{
	gRsqRank = 3;
	gRhfGone = false;
	gRhfJust = false;
	gRhfShoreOk = false;
	gRhfGatherOk = false;
	gRhfGatherId = -1;
	gRhfGathLogged = false;
	gRhfGroupM = 0.f;
	gRhfGT.resize(0);
}

// at the gathering building, while the units meet
bool RhfWaiting()
{
	return (gRsqRank == 1) && gRhfGatherOk && !gRhfGone;
}

AIFloat3 RhfGatherPoint()
{
	AIFloat3 rhfP = gRhfGather;
	rhfP.y = ai.GetElevationAt(rhfP);
	return rhfP;
}

// where the squad goes: the raid, or for raiders out of walking reach our building nearest to it
AIFloat3 RhfGoal()
{
	if ((gRsqRank == 1) && gRhfShoreOk)
		return gRhfShore;
	return gRsqAt;
}

void RhfLog(const string &in rhfEv, const AIFloat3& in rhfAt, float rhfM, int rhfRank, const string &in rhfWhy)
{
	AiLog(Factory::T() + "apex: raid-home t=" + ai.teamId + " ev=" + rhfEv + " at=" + int(rhfAt.x) + "," + int(rhfAt.z)
		+ " raidM=" + int(rhfM) + " own=" + int(RsqOwnM()) + " n=" + gRsqU.length() + " rank=" + rhfRank
		+ ((rhfWhy.length() > 0) ? (" why=" + rhfWhy) : ""));
}

// each kind of unit seen in a raid is logged once with how the catalog marks it: hovercraft must count (not a floater,
// not a submarine), ships and submarines must not
void RhfDefNote(int rhfD, bool rhfNavy)
{
	if (gRhfDefSeen.find(rhfD) >= 0)
		return;
	gRhfDefSeen.insertLast(rhfD);
	const CCircuitDef@ rhfC = Catalog::Def(rhfD);
	AiLog(Factory::T() + "apex: raid-home t=" + ai.teamId + " ev=def " + ((rhfC !is null) ? rhfC.GetName() : "?")
		+ " floater=" + (Catalog::gFloater[rhfD] ? 1 : 0) + " sub=" + (Catalog::gSub[rhfD] ? 1 : 0)
		+ " amph=" + (Catalog::gAmphib[rhfD] ? 1 : 0) + " counts=" + (rhfNavy ? 0 : 1));
}

// a group's metal of land, amphibious and hover fighters: ships, submarines, aircraft and constructors are not raiders
float RhfRaiderM(int rhfG)
{
	float rhfM = 0.f;
	const int rhfNu = aiEnemyMgr.GetEnemyGroupUnitCount(rhfG);
	for (int rhfK = 0; rhfK < rhfNu; ++rhfK) {
		const int rhfD = aiEnemyMgr.GetEnemyGroupUnitDef(rhfG, rhfK);
		if ((rhfD <= 0) || (rhfD > Catalog::gDefCount) || !Catalog::gMobile[rhfD] || Catalog::gFlyer[rhfD]
			|| Catalog::gBuilder[rhfD] || (Catalog::gPower[rhfD] <= 1.f) || (Catalog::gSurfDps[rhfD] <= 0.f))
			continue;
		const bool rhfNavy = Market::IsNavyDef(rhfD);
		RhfDefNote(rhfD, rhfNavy);
		if (!rhfNavy)
			rhfM += Catalog::gCostM[rhfD];
	}
	return rhfM;
}

// how far from home a raid is still followed: the radius, or the ring of our buildings, and the reach beyond it
float RhfFarR()
{
	const float rhfR = ai.GetTunable("apex_raid_home_r", TUNE_RAID_HOME_R);
	return ((rhfR > RHF_BASE_R) ? rhfR : RHF_BASE_R) + RHF_BUILD_R;
}

// an ally's fresh (5 s) published raid on its base within RSQ_SAME of the place: what RhfScan reads for rank 2
bool RhfAllyNames(const AIFloat3& in rhfP)
{
	array<Id>@ rhfMates = ai.GetTeamIds();
	for (uint rhfI = 0; (rhfMates !is null) && (rhfI < rhfMates.length()); ++rhfI) {
		const int rhfT = int(rhfMates[rhfI]);
		if (rhfT == ai.teamId)
			continue;
		const float rhfF = ai.ReadTeamValue(rhfT, TV_RHFF, -1.f);
		if ((rhfF < 0.f) || (ai.frame - int(rhfF) > 5 * SECOND) || (ai.ReadTeamValue(rhfT, TV_RHFM, 0.f) <= 0.f))
			continue;
		const AIFloat3 rhfQ(ai.ReadTeamValue(rhfT, TV_RHFX, -1.f), 0.f, ai.ReadTeamValue(rhfT, TV_RHFZ, -1.f));
		if (OnMap(rhfQ) && (rhfQ.distance2D(rhfP) <= RSQ_SAME))
			return true;
	}
	return false;
}

// no chase: a raid of ours far from home, or nearer the real front than home, is no longer one on our base
bool RhfChased(const AIFloat3& in rhfP)
{
	const float rhfDh = rhfP.distance2D(Builder::gHomePos);
	if (rhfDh > RhfFarR())
		return true;
	return RsqRealLane(gLaneAt) && (rhfP.distance2D(gLaneAt) < rhfDh);
}

// Once a second: the bare raids on our own home (rank 1), and those an ally published (rank 2). The hull does not matter.
void RhfScan()
{
	if (ai.frame - gRhfScanAt < SECOND)
		return;
	gRhfScanAt = ai.frame;
	gRhfX.resize(0);
	gRhfZ.resize(0);
	gRhfM.resize(0);
	gRhfK.resize(0);
	SnSample();
	const AIFloat3 rhfHome = Builder::gHomePos;
	const float rhfR = ai.GetTunable("apex_raid_home_r", TUNE_RAID_HOME_R);
	const float rhfFar = RhfFarR();
	const bool rhfLane = RsqRealLane(gLaneAt);
	array<float> rhfBX, rhfBZ;   // our finished buildings within RHF_BASE_R of home, got once and only when a raid needs them
	bool rhfBLoad = false;
	float rhfTopM = 0.f;
	AIFloat3 rhfTop;
	const int rhfNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int rhfG = 0; rhfG < rhfNg; ++rhfG) {
		const AIFloat3 rhfP = aiEnemyMgr.GetEnemyGroupPos(rhfG);
		if (!OnMap(rhfP))
			continue;
		const float rhfDh = rhfP.distance2D(rhfHome);
		if (rhfDh > rhfFar)
			continue;
		const float rhfM = RhfRaiderM(rhfG);
		if (rhfM <= 0.f)
			continue;
		if (rhfDh > rhfR) {
			if (!rhfBLoad) {
				rhfBLoad = true;
				array<CCircuitUnit@>@ rhfS = ai.GetOwnStructsNear(rhfHome, RHF_BASE_R);
				for (uint rhfI = 0; (rhfS !is null) && (rhfI < rhfS.length()); ++rhfI) {
					if (rhfS[rhfI] is null)
						continue;
					const AIFloat3 rhfSp = rhfS[rhfI].GetPos(ai.frame);
					rhfBX.insertLast(rhfSp.x);
					rhfBZ.insertLast(rhfSp.z);
				}
			}
			bool rhfNear = false;
			for (uint rhfJ = 0; (rhfJ < rhfBX.length()) && !rhfNear; ++rhfJ) {
				const AIFloat3 rhfBp(rhfBX[rhfJ], 0.f, rhfBZ[rhfJ]);
				rhfNear = rhfBp.distance2D(rhfP) <= RHF_BUILD_R;
			}
			if (!rhfNear)
				continue;
		}
		if (rhfLane && (rhfP.distance2D(gLaneAt) < rhfDh))
			continue;   // nearer the real front than home: the front's fight
		const float rhfGun = GunsAt(rhfP);
		if (SnArmyNear(rhfP) + ((rhfGun > 0.f) ? rhfGun : 0.f) >= rhfM)
			continue;   // our guns and army there already match it
		gRhfX.insertLast(rhfP.x);
		gRhfZ.insertLast(rhfP.z);
		gRhfM.insertLast(rhfM);
		gRhfK.insertLast(1);
		if (rhfM > rhfTopM) {
			rhfTopM = rhfM;
			rhfTop = rhfP;
		}
	}
	ai.PublishTeamValue(TV_RHFX, rhfTop.x);
	ai.PublishTeamValue(TV_RHFZ, rhfTop.z);
	ai.PublishTeamValue(TV_RHFM, rhfTopM);
	ai.PublishTeamValue(TV_RHFF, (rhfTopM > 0.f) ? float(ai.frame) : -1.f);
	if (rhfTopM > 0.f) {
		gRhfLastAt = ai.frame;
		gRhfTopAt = rhfTop;
		gRhfTopM = rhfTopM;
		if (!gRhfSeen) {
			gRhfSeen = true;
			RhfLog("see", rhfTop, rhfTopM, 1, "");
		}
	} else if (gRhfSeen && (ai.frame - gRhfLastAt >= RHF_SEEN_S * SECOND)) {
		gRhfSeen = false;
		RhfLog("clear", gRhfTopAt, gRhfTopM, 1, "");
	}
	// an ally's, as the ally published it
	array<Id>@ rhfMates = ai.GetTeamIds();
	for (uint rhfI = 0; (rhfMates !is null) && (rhfI < rhfMates.length()); ++rhfI) {
		const int rhfT = int(rhfMates[rhfI]);
		if (rhfT == ai.teamId)
			continue;
		const float rhfF = ai.ReadTeamValue(rhfT, TV_RHFF, -1.f);
		if ((rhfF < 0.f) || (ai.frame - int(rhfF) > 5 * SECOND))
			continue;
		const AIFloat3 rhfQ(ai.ReadTeamValue(rhfT, TV_RHFX, -1.f), 0.f, ai.ReadTeamValue(rhfT, TV_RHFZ, -1.f));
		const float rhfQm = ai.ReadTeamValue(rhfT, TV_RHFM, 0.f);
		if (!OnMap(rhfQ) || (rhfQm <= 0.f))
			continue;
		bool rhfDup = false;
		for (uint rhfJ = 0; rhfJ < gRhfX.length(); ++rhfJ) {
			const AIFloat3 rhfOw(gRhfX[rhfJ], 0.f, gRhfZ[rhfJ]);
			if (rhfOw.distance2D(rhfQ) <= RSQ_SAME)
				rhfDup = true;
		}
		if (rhfDup)
			continue;
		gRhfX.insertLast(rhfQ.x);
		gRhfZ.insertLast(rhfQ.z);
		gRhfM.insertLast(rhfQm);
		gRhfK.insertLast(2);
	}
}

// the raids on a base join this tick's breaches
void RhfNote()
{
	RhfScan();
	for (uint rhfI = 0; rhfI < gRhfX.length(); ++rhfI) {
		gRsqBX.insertLast(gRhfX[rhfI]);
		gRsqBZ.insertLast(gRhfZ[rhfI]);
		gRsqBM.insertLast(gRhfM[rhfI]);
		gRsqBR.insertLast(gRhfK[rhfI]);
	}
}

// the gathering building (out of the raid's reach) for a raid we can walk to, else the shore: our building nearest to the
// raid that the units can walk to
// The gathering building (rhfGather, raid on land): near home, out of the raid's reach and not farther from home than the
// raid is. Or, for raiders out of walking reach, the shore: our building nearest to them that the units can walk to. One
// sweep of our buildings, nearest first, and the walking test only until one passes.
void RhfPlan(bool rhfGather)
{
	const AIFloat3 rhfHome = Builder::gHomePos;
	const bool rhfLand = ai.GroundConnected(rhfHome, gRsqAt);
	if (rhfLand && !rhfGather)
		return;
	array<CCircuitUnit@>@ rhfS;
	if (rhfLand)
		@rhfS = ai.GetOwnStructsNear(rhfHome, RHF_BASE_R);
	else
		@rhfS = ai.GetOwnStructsNear(gRsqAt, RHF_PLAN_R);
	if (rhfS is null)
		return;
	const float rhfRh = gRsqAt.distance2D(rhfHome);
	array<float> rhfD;
	array<int> rhfN;
	for (uint rhfI = 0; rhfI < rhfS.length(); ++rhfI) {
		if (rhfS[rhfI] is null)
			continue;
		const AIFloat3 rhfP = rhfS[rhfI].GetPos(ai.frame);
		const float rhfDr = rhfP.distance2D(gRsqAt);
		if (rhfLand && ((rhfDr < RHF_OUT) || (rhfP.distance2D(rhfHome) > rhfRh)))
			continue;
		rhfD.insertLast(rhfDr);
		rhfN.insertLast(int(rhfI));
	}
	while (rhfD.length() > 0) {
		uint rhfBest = 0;
		for (uint rhfJ = 1; rhfJ < rhfD.length(); ++rhfJ)
			if (rhfD[rhfJ] < rhfD[rhfBest])
				rhfBest = rhfJ;
		CCircuitUnit@ rhfB = rhfS[uint(rhfN[rhfBest])];
		const AIFloat3 rhfBp = rhfB.GetPos(ai.frame);
		if (ai.GroundConnected(rhfHome, rhfBp)) {
			if (rhfLand) {
				gRhfGather = rhfBp;
				gRhfGatherId = int(rhfB.id);
				gRhfGatherOk = true;
			} else {
				gRhfShore = rhfBp;   // D5: no gathering, the units go to the shore and fight what comes in range
				gRhfShoreOk = true;
			}
			return;
		}
		rhfD.removeAt(rhfBest);
		rhfN.removeAt(rhfBest);
	}
}

// a new raid, or a new rank for the one looked at
void RhfBegin(int rhfRank, bool rhfGather)
{
	gRsqRank = rhfRank;
	gRhfGone = false;
	gRhfJust = false;
	gRhfShoreOk = false;
	gRhfGatherOk = false;
	gRhfGatherId = -1;
	gRhfGathLogged = false;
	gRhfChkAt = ai.frame + SECOND;
	gRhfLandRead = -1;
	gRhfFlipAt = ai.frame;
	if (rhfRank == 1)
		RhfPlan(rhfGather);
}

// the squad was wiped out and the raid goes on: the next wave gathers again
void RhfWave()
{
	if ((gRsqRank != 1) || !gRhfGone || !gRhfGatherOk || (gRsqU.length() > 0))
		return;
	gRhfGone = false;
	gRhfGathLogged = false;
	gRhfGatherOk = false;
	RhfPlan(true);
}

// Once a second: raiders that came ashore are fought where they are, and ones that took to the water again are met at the shore
void RhfRecheck()
{
	if ((gRsqRank != 1) || (ai.frame < gRhfChkAt))
		return;
	gRhfChkAt = ai.frame + SECOND;
	const bool rhfLand = ai.GroundConnected(Builder::gHomePos, gRsqAt);
	const int rhfNow = rhfLand ? 1 : 0;
	const bool rhfTwice = (rhfNow == gRhfLandRead);   // hovertanks along the waterline: a flip needs two readings alike, 5 s apart at most once
	gRhfLandRead = rhfNow;
	if (!rhfTwice || (ai.frame - gRhfFlipAt < RHF_FLIP_S * SECOND))
		return;
	if (rhfLand && gRhfShoreOk) {
		gRhfFlipAt = ai.frame;
		gRhfShoreOk = false;
		gRhfJust = true;
	} else if (!rhfLand && !gRhfShoreOk) {
		RhfPlan(false);
		if (gRhfShoreOk) {
			gRhfFlipAt = ai.frame;
			gRhfGatherOk = false;
			gRhfJust = true;
		} else {
			gRhfChkAt = ai.frame + 5 * SECOND;
		}
	}
}

// a squad out on a raid of rank 2 or 3 is turned round for one on our own home, without a release
void RhfTurn()
{
	int rhfB = -1;
	for (uint rhfI = 0; rhfI < gRsqBM.length(); ++rhfI) {
		if (gRsqBR[rhfI] != 1)
			continue;
		const AIFloat3 rhfQ(gRsqBX[rhfI], 0.f, gRsqBZ[rhfI]);
		// the raid the squad is on, seen to be on our base: no size asked. Another one must be worth turning for: a lone scout is not
		if ((rhfQ.distance2D(gRsqAt) > RSQ_SAME) && ((gRsqBM[rhfI] < RHF_TURN_MIN) || (gRsqBM[rhfI] < RHF_TURN_SHARE * gRsqM)))
			continue;
		if (RsqMatesM(rhfQ) >= gRsqBM[rhfI] * ANSWER_PARITY)
			continue;
		if ((rhfB < 0) || (gRsqBM[rhfI] > gRsqBM[uint(rhfB)]))
			rhfB = int(rhfI);
	}
	if (rhfB < 0)
		return;
	const AIFloat3 rhfNew(gRsqBX[uint(rhfB)], 0.f, gRsqBZ[uint(rhfB)]);
	const bool rhfFar = rhfNew.distance2D(gRsqAt) > RSQ_SAME;
	gRsqAt = rhfNew;
	gRsqM = gRsqBM[uint(rhfB)];
	gRsqSeenAt = ai.frame;
	if (rhfFar)
		gRsqSince = ai.frame;
	RhfBegin(1, false);   // the units are out already: no gathering
	gRhfJust = true;      // and they are ordered at once
	if (rhfFar)
		RhfLog("turn", gRsqAt, gRsqM, 1, "");
}

// Rank 1: the units meet at the gathering building until the strength asked for is there, or RHF_GATHER_S after the first
// was taken, or the building is lost; then all go. True while they wait.
bool RhfGatherStep(float rhfNeed)
{
	if (!RhfWaiting() || (gRsqU.length() == 0))
		return RhfWaiting();
	if (!gRhfGathLogged) {
		gRhfGathLogged = true;
		RhfLog("gather", gRhfGather, gRsqM, 1, "");
	}
	float rhfThere = 0.f;
	for (uint rhfI = 0; rhfI < gRsqU.length(); ++rhfI) {
		CCircuitUnit@ rhfU = ai.GetTeamUnit(Id(gRsqU[rhfI]));
		if ((rhfU !is null) && (rhfU.GetPos(ai.frame).distance2D(gRhfGather) <= RHF_ARRIVE))
			rhfThere += RsqCost(gRsqU[rhfI]);
	}
	const bool rhfLost = (ai.GetTeamUnit(Id(gRhfGatherId)) is null);
	const bool rhfEnough = (rhfThere >= rhfNeed);
	const bool rhfLate = (ai.frame - gRsqHeldAt >= RHF_GATHER_S * SECOND);
	if (!rhfLost && !rhfEnough && !rhfLate)
		return true;
	gRhfGone = true;
	gRhfJust = true;
	RhfLog("go", gRsqAt, gRsqM, 1, rhfLost ? "lost" : (rhfEnough ? "there" : "late"));
	return false;
}

// Rank 1, no single unit left: our own groups within the raid radius of home that are not on a real front go for the rest
void RhfGroups(float rhfNeed)
{
	// the response is held for RSQ_HOLD_S, as the squad is, and rests before it can start again
	if (ai.frame < gRhfGrpRest) {
		gRhfGT.resize(0);
		return;
	}
	if ((gRhfGT.length() > 0) && (ai.frame - gRhfGrpFrom >= RSQ_HOLD_S * SECOND)) {
		gRhfGT.resize(0);
		gRhfGrpRest = ai.frame + RHF_GRP_REST_S * SECOND;
		return;
	}
	const bool rhfWas = (gRhfGT.length() > 0);
	SnTasks();
	const AIFloat3 rhfGoal = RhfGoal();
	const float rhfFarR = RhfFarR();
	AIFloat3 rhfTo = rhfGoal;
	rhfTo.y = ai.GetElevationAt(rhfTo);
	const float rhfR = ai.GetTunable("apex_raid_home_r", TUNE_RAID_HOME_R);
	const int rhfUntil = ai.frame + 6 * SECOND;
	array<bool> rhfUsed(gSnT.length(), false);
	array<IUnitTask@> rhfKeep;
	float rhfSent = 0.f;
	// the groups sent before stay sent, whatever ring they stand on now, until the raid ends: their metal is subtracted
	for (uint rhfI = 0; rhfI < gSnT.length(); ++rhfI) {
		for (uint rhfK = 0; rhfK < gRhfGT.length(); ++rhfK) {
			if (gSnT[rhfI] is gRhfGT[rhfK]) {
				rhfUsed[rhfI] = true;   // (used, so it is not picked again, even when dropped below)
				const AIFloat3 rhfKc(gSnTX[rhfI], 0.f, gSnTZ[rhfI]);
				if (rhfKc.distance2D(Builder::gHomePos) > rhfFarR)
					break;   // it has gone far from home: let go

				rhfKeep.insertLast(gSnT[rhfI]);
				rhfSent += gSnTM[rhfI];
				gSnT[rhfI].SetNetMove(rhfTo, rhfUntil, true);
				break;
			}
		}
	}
	const bool rhfLane = RsqRealLane(gLaneAt);
	// this seat's hold point (172 publishes it; read by name, as holdpush.as is included after this file)
	const AIFloat3 rhfHop(ai.ReadTeamValue(ai.teamId, "hophx", -1.f), 0.f, ai.ReadTeamValue(ai.teamId, "hophz", -1.f));
	const bool rhfHopOk = OnMap(rhfHop);
	while (rhfSent < rhfNeed) {
		int rhfBi = -1;
		float rhfBd = 0.f;
		for (uint rhfI = 0; rhfI < gSnT.length(); ++rhfI) {
			if (rhfUsed[rhfI])
				continue;
			const AIFloat3 rhfC(gSnTX[rhfI], 0.f, gSnTZ[rhfI]);
			if ((rhfC.distance2D(Builder::gHomePos) > rhfR) || RsqAtFront(rhfC))
				continue;   // never a real front's group (a back seat's rally point is no front)
			// not at, ahead of or half way to the front, as RsqPlace keeps the single units
			if (rhfLane && ((ForwardFraction(rhfC) >= ForwardFraction(gLaneAt))
				|| (rhfC.distance2D(gLaneAt) < 0.5f * gLaneAt.distance2D(Builder::gHomePos))))
				continue;
			// nor the group standing at a hold point that is not near home
			if (rhfHopOk && (rhfHop.distance2D(Builder::gHomePos) > rhfR) && (rhfC.distance2D(rhfHop) <= RHF_HOLD_R))
				continue;
			if (!ai.GroundConnected(rhfC, rhfGoal))
				continue;
			const float rhfD = rhfC.distance2D(rhfGoal);
			if ((rhfBi < 0) || (rhfD < rhfBd)) {
				rhfBi = int(rhfI);
				rhfBd = rhfD;
			}
		}
		if (rhfBi < 0)
			break;
		rhfUsed[uint(rhfBi)] = true;
		gSnT[uint(rhfBi)].SetNetMove(rhfTo, rhfUntil, true);
		rhfKeep.insertLast(gSnT[uint(rhfBi)]);
		rhfSent += gSnTM[uint(rhfBi)];
	}
	if (!rhfWas && (rhfKeep.length() > 0))
		gRhfGrpFrom = ai.frame;
	gRhfGT = rhfKeep;
	gRhfGroupM = rhfSent;
}

}  // namespace Military
