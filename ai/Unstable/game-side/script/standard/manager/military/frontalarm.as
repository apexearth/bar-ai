namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 191: THE ARMY COMES BACK WHEN THE ENEMY ADVANCES (user 2026-12-20: "trace why the army didn't stop the
// centre attack"; spec docs/superpowers/specs/2026-12-20-apex-front-alarm-design.md). The push ran on a count of our army
// half as high again as it was, and raid squads, the largest part of it, take no hold order. Now every seat adds its own
// finished ground army to the count, and an enemy army at a seat's hold point stronger than what we have there raises an
// alarm: the team holds, and the main groups and raid squads of the seats near it go there. A stock raid task does not read
// SetNetMove, so its units are taken one by one, as 171 does, and given back after.
// ACCEPTED: no alarm for an army nobody sees; a raid squad deep in their land may lose units on the way back; no push while
// they keep such an army at our front; a human's or another AI's army is in neither count.
//------------------------------------------------------------------------------
const string TV_FALA = "fala";     // this seat's finished ground army
const string TV_FALQ = "falq";     // 1 = it asks for an alarm at its hold point
const string TV_FALM = "falm";     // the enemy metal there
const string TV_FALO = "falo";     // ours there, turrets in
const string TV_FALG = "falg";     // ... the turrets alone
const string TV_FALN = "faln";     // + a seat's number: this seat's ground army near that seat's hold point
const string TV_FALF = "falf";     // the leader's frame
const string TV_FALT = "falt";     // the seat the leader's alarm is at, -1 = none
const string TV_FALS = "fals";     // apex-patch (local) 213: the frame this seat's current ask began, -1 = not asking
const string TV_FALR = "falr";     // apex-patch (local) 213: the frame this seat's rest ends (it cannot ask before)

const float FAL_MIN_M = 3000.f;    // an army, not a raid
const float FAL_FOE_R = 2500.f;
const float FAL_OUR_R = 1500.f;
const float FAL_REACH = 4500.f;    // seats whose hold point is this near answer
const float FAL_CALM = 0.5f;       // calm under this share of ours there
const int FAL_ON_S = 4;
const int FAL_OFF_S = 20;
const int FAL_ORD_S = 10;          // idle units short of the place are ordered again this often

bool gFalAsk = false;              // this seat asks
int gFalSince = -1;                // the condition to begin (or, asking, to end) holds since this frame
int gFalSeat = -1;                 // the seat the alarm is at
AIFloat3 gFalTo;                   // where this seat's army goes
bool gFalToOk = false;             // it answers
AIFloat3 gFalOrd;                  // where the units held were last sent
int gFalOrdAt = 0;
array<int> gFalU;                  // unit ids held
int gFalGroups = 0;                // main groups sent there this tick
int gFalLogAt = 0;
int gFalAskAt = 0;                 // apex-patch (local) 212: the frame this seat began to ask
int gFalRestTo = 0;                // ... and it cannot ask again before this frame (after an alarm that timed out)
float gFalRestFoe = 0.f;           // apex-patch (local) 213: the enemy seen at the hold point when the front's rest began (a surge is measured against it)
bool gFalWasRest = false;          // ... the last tick was inside a rest
int gFalBaseAt = 0;                // ... the frame that baseline was taken
int gFalSkipAt = 0;                // ... the next rest-skip log

bool FalOn()
{
	return (ai.GetTunable("apex_front_alarm", TUNE_FRONT_ALARM) > 0.f) && HopOn();
}

bool FalAlarm() { return gFalSeat >= 0; }

bool FalHolds(int falId)
{
	return gFalU.find(falId) >= 0;
}

// the army the hold-or-push rule counts: what the seats themselves own, finished
float FalOurM()
{
	if (!FalOn())
		return OurArmyM();
	float falS = 0.f;
	array<Id>@ falMates = ai.GetTeamIds();
	for (uint falI = 0; (falMates !is null) && (falI < falMates.length()); ++falI) {
		const int falT = int(falMates[falI]);
		if (HopFresh(falT, TV_HOPB, 15))
			falS += ai.ReadTeamValue(falT, TV_FALA, 0.f);
	}
	return falS;
}

// a seat's hold point, as it publishes it
bool FalPoint(int falT, AIFloat3& out falP)
{
	falP = AIFloat3(ai.ReadTeamValue(falT, TV_HOPHX, -1.f), 0.f, ai.ReadTeamValue(falT, TV_HOPHZ, -1.f));
	if ((falP.x < 0.f) || !OnMap(falP))
		return false;
	falP.y = ai.GetElevationAt(falP);
	return true;
}

// their ground army near a place; ships are the fleet's matter
float FalFoeM(const AIFloat3& in falP)
{
	float falS = 0.f;
	const int falNg = aiEnemyMgr.GetEnemyGroupCount();
	for (int falG = 0; falG < falNg; ++falG) {
		const AIFloat3 falQ = aiEnemyMgr.GetEnemyGroupPos(falG);
		if (!OnMap(falQ) || (falQ.distance2D(falP) > FAL_FOE_R))
			continue;
		const int falNu = aiEnemyMgr.GetEnemyGroupUnitCount(falG);
		for (int falK = 0; falK < falNu; ++falK) {
			const int falD = aiEnemyMgr.GetEnemyGroupUnitDef(falG, falK);
			if ((falD <= 0) || (falD > Catalog::gDefCount) || !Catalog::gMobile[falD] || Catalog::gFlyer[falD]
				|| Catalog::gBuilder[falD] || (Catalog::gPower[falD] <= 1.f) || Market::IsNavyDef(falD))
				continue;
			falS += Catalog::gCostM[falD];
		}
	}
	return falS;
}

// tells each teammate how much of our ground army stands at its hold point
// (GetAllyArmyMAt counts frames still in the yard and commanders, which would hide an alarm)
void FalNear()
{
	array<float> falX, falZ, falM;
	for (uint falI = 0; falI < gCombatId.length(); ++falI) {
		CCircuitUnit@ falU = ai.GetTeamUnit(Id(gCombatId[falI]));
		if ((falU is null) || (falU.circuitDef is null))
			continue;
		const int falD = int(falU.circuitDef.id);
		if (!Catalog::gMobile[falD] || Catalog::gFlyer[falD] || Catalog::gBuilder[falD] || (Catalog::gSurfDps[falD] <= 0.f)
			|| Market::IsNavyDef(falD))
			continue;
		const AIFloat3 falP = falU.GetPos(ai.frame);
		falX.insertLast(falP.x);
		falZ.insertLast(falP.z);
		falM.insertLast(Catalog::gCostM[falD]);
	}
	array<Id>@ falMates = ai.GetTeamIds();
	for (uint falI = 0; (falMates !is null) && (falI < falMates.length()); ++falI) {
		const int falT = int(falMates[falI]);
		AIFloat3 falAt;
		if (!HopFresh(falT, TV_HOPB, 15) || !FalPoint(falT, falAt))
			continue;
		float falS = 0.f;
		for (uint falK = 0; falK < falM.length(); ++falK)
			if (AIFloat3(falX[falK], 0.f, falZ[falK]).distance2D(falAt) <= FAL_OUR_R)
				falS += falM[falK];
		ai.PublishTeamValue(TV_FALN + falT, falS);
	}
}

// apex-patch (local) 213: the front id a seat stands in, as the deciding seat published it; -1 none or stale
int FalFrontOf(int falLd, int falSeat)
{
	if (!FrOn() || !HopFresh(falLd, TV_LPF, 15))
		return -1;
	const float falV = ai.ReadTeamValue(falLd, TV_LPM + falSeat, -1.f);
	return (falV >= 0.f) ? int(falV + 0.5f) : -1;
}

// every tick: what this seat sees at its own hold point
void FalSense()
{
	ai.PublishTeamValue(TV_FALA, OwnGroundArmyM());
	FalNear();
	if (!gHopAtOk) {
		gFalAsk = false;
		gFalSince = -1;
		gFalWasRest = false;   // apex-patch (local) 213
		ai.PublishTeamValue(TV_FALQ, 0.f);
		ai.PublishTeamValue(TV_FALS, -1.f);   // apex-patch (local) 213
		return;
	}
	// apex-patch (local) 210: with the seen count, the enemy army within FAL_FOE_R of the hold point that we see now
	const float falFoe = SeenOn() ? FoeSeenNear(gHopAt, FAL_FOE_R) : FalFoeM(gHopAt);
	const float falCov = GunsAt(gHopAt);
	const float falGuns = (falCov > 0.f) ? falCov : 0.f;
	float falOur = falGuns;
	array<Id>@ falMates = ai.GetTeamIds();
	for (uint falI = 0; (falMates !is null) && (falI < falMates.length()); ++falI) {
		const int falT = int(falMates[falI]);
		if (HopFresh(falT, TV_HOPB, 15))
			falOur += ai.ReadTeamValue(falT, TV_FALN + ai.teamId, 0.f);
	}
	// apex-patch (local) 212 D1: AN ALARM LASTS AT MOST apex_alarm_max_s (user 2026-12-21: t5 asked at 6.0 min and was still asking at 51.7).
	// It ends then, and this seat cannot ask again for apex_alarm_rest_s; the seats that answered are released by FalRead as for any end.
	// apex-patch (local) 213: ONE CLOCK PER FRONT (user 2026-12-21: "Design the fix"; spec 2026-12-21-apex-front-alarm-clock-design.md). With
	// apex_alarm_per_front the age counts from the earliest ask start among the asking seats of this seat's front, when it is reached every
	// seat of the front ends its ask and rests, and no seat of the front begins to ask in a rest unless the enemy seen at its hold point is
	// apex_alarm_surge times what it saw when the rest began. A seat with no front keeps 212's own clock; with the switch 0 it is 212's.
	// ACCEPTED: when fronts merge or split during an alarm, the new front takes the oldest start among its seats.
	// ACCEPTED: during a rest, the seats there fight at their own hold points; only the call for help stops.
	const bool falPf = ai.GetTunable("apex_alarm_per_front", TUNE_ALARM_PER_FRONT) > 0.f;
	const int falLd = HopLeader();
	const int falFr = falPf ? FalFrontOf(falLd, ai.teamId) : -1;
	const int falRestLen = int(ai.GetTunable("apex_alarm_rest_s", TUNE_ALARM_REST_S)) * SECOND;
	int falEarly = gFalAsk ? gFalAskAt : -1;   // the earliest ask start in this front
	int falRestEnd = gFalRestTo;               // the latest rest end in this front
	bool falMateOff = false;                   // a seat of the front timed out after this seat began to ask
	float falFrontFoe = falFoe;                // the most enemy any seat of the front sees at its hold point
	for (uint falJ = 0; (falFr >= 0) && (falMates !is null) && (falJ < falMates.length()); ++falJ) {
		const int falPt = int(falMates[falJ]);
		if ((falPt == ai.teamId) || !HopFresh(falPt, TV_HOPB, 15) || (FalFrontOf(falLd, falPt) != falFr))
			continue;
		const int falPs = int(ai.ReadTeamValue(falPt, TV_FALS, -1.f));
		if ((falPs >= 0) && ((falEarly < 0) || (falPs < falEarly)))
			falEarly = falPs;
		const int falPr = int(ai.ReadTeamValue(falPt, TV_FALR, 0.f));
		const float falPm = ai.ReadTeamValue(falPt, TV_FALM, 0.f);
		if (falPm > falFrontFoe)
			falFrontFoe = falPm;
		if (falPr > falRestEnd)
			falRestEnd = falPr;
		// relies on every seat sharing apex_alarm_rest_s (a mate's rest start is read back from its end)
		if (gFalAsk && (falPr > ai.frame) && (falPr - falRestLen >= gFalAskAt))
			falMateOff = true;
	}
	const float falMaxS = ai.GetTunable("apex_alarm_max_s", TUNE_ALARM_MAX_S);
	if (gFalAsk && (((falMaxS > 0.f) && (ai.frame - falEarly >= int(falMaxS) * SECOND)) || falMateOff)) {
		string falScope = "";
		if (falFr >= 0)
			falScope = " scope=front front=" + falFr;
		AiLog(Factory::T() + "apex: front-alarm t=" + ai.teamId + " ev=off why=timeout" + falScope
			+ " secs=" + int(float(ai.frame - falEarly) / float(SECOND)) + " foe=" + int(falFoe) + " ours=" + int(falOur));
		gFalAsk = false;
		gFalSince = -1;
		gFalRestTo = ai.frame + falRestLen;
		if (gFalRestTo > falRestEnd)
			falRestEnd = gFalRestTo;
	}
	const bool falResting = ai.frame < falRestEnd;
	// 213: the baseline a surge is measured against is front-wide, taken when this seat first sees a rest, or one that began after the last baseline
	if (falResting && (!gFalWasRest || (falRestEnd - falRestLen > gFalBaseAt))) {
		gFalRestFoe = falFrontFoe;
		gFalBaseAt = ai.frame;
	}
	gFalWasRest = falResting;
	const float falSurgeK = ai.GetTunable("apex_alarm_surge", TUNE_ALARM_SURGE);
	const bool falSurge = falResting && (falFr >= 0) && (falSurgeK > 0.f) && (falFoe >= falSurgeK * ((gFalRestFoe > FAL_MIN_M) ? gFalRestFoe : FAL_MIN_M));
	if (!gFalAsk && falResting && !falSurge && (falFr >= 0) && (falFoe >= FAL_MIN_M) && (falFoe > falOur) && (ai.frame >= gFalSkipAt)) {
		gFalSkipAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: front-alarm t=" + ai.teamId + " ev=rest-skip front=" + falFr + " left=" + int(float(falRestEnd - ai.frame) / float(SECOND))
			+ " foe=" + int(falFoe) + " ours=" + int(falOur) + " base=" + int(gFalRestFoe));
	}
	// a few stragglers are no army: without that, one tank at a lost front would stop every push
	const bool falTurn = gFalAsk ? ((falFoe < FAL_CALM * falOur) || (falFoe < HOP_FOE_M))
		: ((falFoe >= FAL_MIN_M) && (falFoe > falOur) && (!falResting || falSurge));
	if (!falTurn) {
		gFalSince = -1;
	} else if (gFalSince < 0) {
		gFalSince = ai.frame;
	} else if (ai.frame - gFalSince >= (gFalAsk ? FAL_OFF_S : FAL_ON_S) * SECOND) {
		gFalAsk = !gFalAsk;
		gFalSince = -1;
		if (gFalAsk) {
			gFalAskAt = ai.frame;
			if (falResting)
				AiLog(Factory::T() + "apex: front-alarm t=" + ai.teamId + " ev=surge front=" + falFr + " foe=" + int(falFoe) + " base=" + int(gFalRestFoe)
					+ " ours=" + int(falOur));
		} else {
			AiLog(Factory::T() + "apex: front-alarm t=" + ai.teamId + " ev=off why=calm secs=" + int(float(ai.frame - gFalAskAt) / float(SECOND))
				+ " foe=" + int(falFoe) + " ours=" + int(falOur));
		}
	}
	ai.PublishTeamValue(TV_FALM, falFoe);
	ai.PublishTeamValue(TV_FALO, falOur);
	ai.PublishTeamValue(TV_FALG, falGuns);
	ai.PublishTeamValue(TV_FALQ, gFalAsk ? 1.f : 0.f);
	ai.PublishTeamValue(TV_FALS, gFalAsk ? float(gFalAskAt) : -1.f);   // apex-patch (local) 213
	ai.PublishTeamValue(TV_FALR, float(gFalRestTo));
}

bool FalAsks(int falT)
{
	AIFloat3 falP;
	return HopFresh(falT, TV_HOPB, 15) && (ai.ReadTeamValue(falT, TV_FALQ, 0.f) > 0.5f) && FalPoint(falT, falP);
}

// the deciding seat, every tick, before HopLead: one alarm, at the asking point with the most foe over ours
void FalLead()
{
	const int falWas = gFalSeat;
	if ((gFalSeat < 0) || !FalAsks(gFalSeat)) {
		gFalSeat = -1;
		float falBest = 0.f;
		array<Id>@ falMates = ai.GetTeamIds();
		for (uint falI = 0; (falMates !is null) && (falI < falMates.length()); ++falI) {
			const int falT = int(falMates[falI]);
			if (!FalAsks(falT))
				continue;
			const float falV = ai.ReadTeamValue(falT, TV_FALM, 0.f) - ai.ReadTeamValue(falT, TV_FALO, 0.f);
			if ((gFalSeat < 0) || (falV > falBest)) {
				gFalSeat = falT;
				falBest = falV;
			}
		}
	}
	if (gFalSeat != falWas) {
		gHopLeadAt = 0;   // the phase follows at once
		const int falL = (gFalSeat >= 0) ? gFalSeat : falWas;
		AIFloat3 falP;
		const bool falOk = FalPoint(falL, falP);
		AiLog(Factory::T() + "apex: front-alarm t=" + ai.teamId + " ev=" + ((gFalSeat < 0) ? "off" : ((falWas < 0) ? "on" : "move"))
			+ " seat=t" + falL + " at=" + (falOk ? (int(falP.x) + "," + int(falP.z)) : "-")
			+ " foe=" + int(ai.ReadTeamValue(falL, TV_FALM, 0.f)) + " ours=" + int(ai.ReadTeamValue(falL, TV_FALO, 0.f))
			+ " guns=" + int(ai.ReadTeamValue(falL, TV_FALG, 0.f)) + " ratio=" + formatFloat(gHopRatio, "", 0, 2)
			+ " seen=" + int(FoeSeenM()));   // apex-patch (local) 210
	}
	ai.PublishTeamValue(TV_FALT, float(gFalSeat));
	ai.PublishTeamValue(TV_FALF, float(ai.frame));
}

// what the leader says, and whether this seat answers: its own threatened front first
void FalRead(int falL)
{
	const int falWas = gFalToOk ? gFalSeat : -1;
	gFalSeat = -1;
	if (HopFresh(falL, TV_FALF, 15)) {
		const float falV = ai.ReadTeamValue(falL, TV_FALT, -1.f);
		if (falV >= 0.f)
			gFalSeat = int(falV + 0.5f);
	}
	gFalToOk = false;
	gFrCallAtk = false;   // apex-patch (local) 204
	if (FrOn()) {   // 204: every asking front is an alarm; this seat answers its own, else the nearest within reach (fronts.as)
		FrAnswer();
		return;
	}
	AIFloat3 falP;
	if ((gFalSeat < 0) || !gHopAtOk || !FalPoint(gFalSeat, falP))
		return;
	if (gFalAsk || (gFalSeat == ai.teamId)) {
		gFalTo = gHopAt;
		gFalTo.y = ai.GetElevationAt(gFalTo);
		gFalToOk = true;
	} else if (falP.distance2D(gHopAt) <= ((falWas == gFalSeat) ? 1.2f : 1.f) * FAL_REACH) {   // no flicker at the edge
		gFalTo = falP;
		gFalToOk = true;
	}
}

// a raid squad's ground unit that nothing else holds, wherever it is to go (apex-patch (local) 204: FalFree's tests apart from where the
// call is, so fronts.as counts the units that can answer one; the tests and their order are 191's)
bool FalTakable(CCircuitUnit@ falU)
{
	if ((falU is null) || !RsqDef(falU.circuitDef) || BtDef(falU.circuitDef))
		return false;
	const int falR = Catalog::gRole[int(falU.circuitDef.id)];
	if ((falR == int(Unit::Role::ARTY.type)) || (falR == int(Unit::Role::AA.type)))
		return false;
	IUnitTask@ falK = falU.task;
	if ((falK is null) || (falK.GetType() != Task::Type::FIGHTER) || (falK.GetFightType() != Task::FightType::RAID))
		return false;
	if (GgcHolds(falU) || GgcOther(int(falU.id)) || falU.IsSquadOwned())
		return false;
	const AIFloat3 falP = falU.GetPos(ai.frame);
	if (!OnMap(falP) || (gRsqLive && RsqPlace(falP)))   // a raid in our base: the new units there are for it (171)
		return false;
	return true;
}

// a raid squad's ground unit that nothing else holds, and that can walk to the call's place
bool FalFree(CCircuitUnit@ falU)
{
	if (!FalTakable(falU))
		return false;
	const AIFloat3 falP = falU.GetPos(ai.frame);
	if (gFrCallAtk && !FrMineAt(falP))   // apex-patch (local) 204: an attack takes only the units that stand at its front
		return false;
	return ai.GroundConnected(falP, gFalTo);
}

// given back to the stock army: stop first, or a stock-controlled unit's script order is dropped
void FalReleaseAll(const string &in falWhy)
{
	const int falN = int(gFalU.length());
	if (falN == 0)
		return;
	float falS = 0.f;
	for (uint falI = 0; falI < gFalU.length(); ++falI) {
		CCircuitUnit@ falU = ai.GetTeamUnit(Id(gFalU[falI]));
		if (falU is null)
			continue;
		falS += RsqCost(gFalU[falI]);
		falU.CmdStop();
		falU.SetScriptFree(false);
	}
	gFalU.resize(0);
	AiLog(Factory::T() + "apex: front-alarm t=" + ai.teamId + " ev=back why=" + falWhy + " n=" + falN + " m=" + int(falS)
		+ " at=" + int(gFalOrd.x) + "," + int(gFalOrd.z));
}

// switched off
void FalStop()
{
	FalReleaseAll("off");
	if (gFalAsk) {
		ai.PublishTeamValue(TV_FALQ, 0.f);
		ai.PublishTeamValue(TV_FALS, -1.f);   // apex-patch (local) 213
	}
	gFalAsk = false;
	gFalSince = -1;
	gFalSeat = -1;
	gFalToOk = false;
}

// every tick, after the group orders: forget the dead, let go of a unit the DLL took (a hurt retreat), take the raid
// squads' units and send them
void FalAct()
{
	for (int falI = int(gFalU.length()) - 1; falI >= 0; --falI) {
		CCircuitUnit@ falU = ai.GetTeamUnit(Id(gFalU[uint(falI)]));
		if (falU is null) {
			gFalU.removeAt(uint(falI));
			continue;
		}
		IUnitTask@ falK = falU.task;
		if ((falK !is null) && (falK.GetType() != Task::Type::IDLE)) {
			falU.SetScriptFree(false);
			gFalU.removeAt(uint(falI));
		}
	}
	if (!gFalToOk) {
		FalReleaseAll(FalAlarm() ? "far" : "over");
		return;
	}
	const bool falMoved = (gFalU.length() > 0) && (gFalTo.distance2D(gFalOrd) > 200.f);
	if ((gFalU.length() == 0) || falMoved)
		gFalOrd = gFalTo;
	if (falMoved || (ai.frame >= gFalOrdAt)) {
		gFalOrdAt = ai.frame + FAL_ORD_S * SECOND;
		for (uint falI = 0; falI < gFalU.length(); ++falI) {
			CCircuitUnit@ falU = ai.GetTeamUnit(Id(gFalU[falI]));
			if (falU is null)
				continue;
			if (falMoved || ((falU.CmdQueueSize() == 0) && (falU.GetPos(ai.frame).distance2D(gFalTo) > 300.f)))
				falU.CmdFightTo(gFalTo);
		}
	}
	int falNew = 0;
	for (uint falI = 0; falI < gCombatId.length(); ++falI) {
		CCircuitUnit@ falU = ai.GetTeamUnit(Id(gCombatId[falI]));
		if (!FalFree(falU))
			continue;
		gFalU.insertLast(int(falU.id));   // first: the task hook asks FalHolds
		falU.SetScriptFree(true);         // ... and the DLL drops RemoveUnit on a stock-controlled unit's fighter task
		IUnitTask@ falK = falU.task;
		if (falK !is null)
			falK.RemoveUnit(falU);
		falU.CmdFightTo(gFalTo);
		++falNew;
	}
	if ((falNew > 0) || (ai.frame >= gFalLogAt)) {
		if ((gFalU.length() > 0) || (gFalGroups > 0)) {
			gFalLogAt = ai.frame + 15 * SECOND;
			float falS = 0.f;
			for (uint falI = 0; falI < gFalU.length(); ++falI)
				falS += RsqCost(gFalU[falI]);
			AiLog(Factory::T() + "apex: front-alarm t=" + ai.teamId + " ev=call n=" + gFalU.length() + " new=" + falNew
				+ " m=" + int(falS) + " groups=" + gFalGroups + " at=" + int(gFalTo.x) + "," + int(gFalTo.z)
				+ " ans=" + gFrAnsN + " of=" + gFrAnsOf);   // apex-patch (local) 212: seats that may answer this alarm, and seats that were willing
		}
	}
}

}  // namespace Military
