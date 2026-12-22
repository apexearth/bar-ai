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
AIFloat3 gRsqAt;
AIFloat3 gRsqOrd;                  // where the squad was last sent
bool gRsqLive = false;             // a raid is being looked at
float gRsqM = 0.f;
float gRsqGroupM = 0.f;            // whole groups sent at a massive raid, last tick
int gRsqSince = 0;
int gRsqSeenAt = 0;
int gRsqHeldAt = 0;                // the squad's first take
int gRsqLogAt = 0;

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
	return OnMap(rsqL) && (ForwardFraction(rsqL) >= RSQ_FRONT_F);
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
	RsqPublish(0.f, -1.f);
}

// Every tick, before anything can return: forget the dead, let go of a unit the DLL took (a hurt retreat), follow the
// raid, release when it is gone.
void RsqKeep()
{
	gRsqBX.resize(0);
	gRsqBZ.resize(0);
	gRsqBM.resize(0);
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
	const int rsqNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int rsqI = 0; rsqI < rsqNg; ++rsqI) {
		const AIFloat3 rsqP = aiEnemyMgr.GetEnemyGroupPos(rsqI);
		if (!OnMap(rsqP))
			continue;
		const float rsqD = rsqP.distance2D(gRsqAt);
		if (rsqD > rsqGD)
			continue;
		if (Market::gThOk && (Market::gThR.length() == uint(Market::PF_RAYS))
			&& (rsqP.distance2D(Market::gThMid) > Market::gThR[Market::TeamRayOf(rsqP)] + RSQ_LEAVE))
			continue;
		float rsqSl = 0.f;
		const float rsqMm = GroundArmyOf(rsqI, rsqSl);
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
}

// whole groups were sent at a massive raid (SnAct): told to the team in the same tick, so the next seat counts them
void RsqGroups(float rsqSentM, const AIFloat3& in rsqP)
{
	gRsqGroupM = rsqSentM;
	if (gRsqLive) {
		ai.PublishTeamValue(TV_RSQM, RsqOwnM() + rsqSentM);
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
	AIFloat3 rsqTo = gRsqAt;
	rsqTo.y = ai.GetElevationAt(rsqTo);
	rsqU.CmdFightTo(rsqTo);
	AiLog(Factory::T() + "apex: raid-squad t=" + ai.teamId + " ev=take " + rsqU.circuitDef.GetName() + " #" + rsqU.id
		+ " m=" + int(Catalog::gCostM[int(rsqU.circuitDef.id)]) + " d=" + int(rsqD)
		+ " raid=" + int(gRsqAt.x) + "," + int(gRsqAt.z) + " raidM=" + int(gRsqM));
}

void RsqAct()
{
	if (!RsqOn())
		return;
	// a seat with no squad looks at the largest bare breach the team has not covered
	if (gRsqU.length() == 0) {
		// (the one it was already looking at first, so two raids of like size do not restart its wait)
		int rsqB = -1;
		bool rsqBSame = false;
		for (uint rsqI = 0; rsqI < gRsqBM.length(); ++rsqI) {
			const AIFloat3 rsqP(gRsqBX[rsqI], 0.f, gRsqBZ[rsqI]);
			const bool rsqSame = gRsqLive && (rsqP.distance2D(gRsqAt) <= RSQ_SAME);
			if ((rsqB >= 0) && ((rsqBSame && !rsqSame) || ((rsqBSame == rsqSame) && (gRsqBM[rsqI] <= gRsqBM[uint(rsqB)]))))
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
		if (!gRsqLive || (rsqNew.distance2D(gRsqAt) > RSQ_SAME))
			gRsqSince = ai.frame;
		gRsqLive = true;
		gRsqAt = rsqNew;
		gRsqM = gRsqBM[uint(rsqB)];
		gRsqSeenAt = ai.frame;
	}
	if (!gRsqLive)
		return;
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
		const float rsqD = rsqP.distance2D(gRsqAt);
		if ((rsqD > RSQ_REACH) || !ai.GroundConnected(rsqP, gRsqAt))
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
	AIFloat3 rsqTo = gRsqAt;
	rsqTo.y = ai.GetElevationAt(rsqTo);
	for (uint rsqI = 0; rsqI < gRsqU.length(); ++rsqI) {
		CCircuitUnit@ rsqU = ai.GetTeamUnit(Id(gRsqU[rsqI]));
		if (rsqU is null)
			continue;
		if (rsqMoved || ((rsqU.CmdQueueSize() == 0) && (rsqU.GetPos(ai.frame).distance2D(gRsqAt) > 300.f)))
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

}  // namespace Military
