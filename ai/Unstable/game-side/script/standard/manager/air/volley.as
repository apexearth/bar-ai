namespace Air {

//------------------------------------------------------------------------------
// apex-patch (local) 185: A FIFTH OF THE ARMADA'S ADVANCED BOMBERS ARE NUCLEAR, AND THEY OPEN AN ATTACK WITH A VOLLEY
// (user 2026-12-20: "arm air, should incorporate 50% of it's bombers to be nuclear bombers in it's wings. while defending
// they can still do as they do, and focus fire, but when attacking before attack, out of enemy static aa the bombers need
// to spread and then attack an enemy base with up to 3 nuclear bombers per target on the first volley, subsequently to that
// they can revert to normal attack pattern."; then: "change the split to be 20% liches and 80% other bombers").
//
//  - buying: an advanced air plant about to order a bomber orders a Liche while the team's Liches are under a fifth of
//    its Liches and Phoenixes (standing and on order, every seat), else a Phoenix (NukeWant, StrikeGainFor);
//  - the Liche flies with the wing, never alone (HoldsUnit);
//  - a wave of three or more Liches stages on a line outside the reach of every known fixed anti-air gun, each Liche in its
//    own place; then the Liches take the richest buildings round the strike point, at most three on each (BsTake mode 2);
//  - after it a Liche is a raid bomber like the others (BsTick turns mode 2 into 0).
// apex_nuke_volley 0 = as before (solo Liche runs).
//------------------------------------------------------------------------------

bool NukeOn()
{
	ResolveDefs();
	return (gBomberN !is null) && (gBomber !is null)
		&& (ai.GetTunable("apex_nuke_volley", TUNE_NUKE_VOLLEY) > 0.f);
}

// ---- buying ----------------------------------------------------------------

int gVlyPubAt = -1000000;

// Finished units of the def plus the orders not yet finished. Have() counts a nanoframe and Brain::PendAnyOf keeps its order
// until the unit finishes (NoteProduced), so adding the two counted a plane under construction twice.
int NukeOwnOf(CCircuitDef@ d)
{
	if (d is null)
		return 0;
	int n = Brain::PendAnyOf(int(d.id));
	array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(d, Builder::gHomePos, 0.f);
	for (uint k = 0; (us !is null) && (k < us.length()); ++k) {
		if ((us[k] !is null) && Main::WasFinished(int(us[k].id)))
			++n;
	}
	return n;
}

// This seat's Liches and Phoenixes, standing and on order, for the other seats to read. Forced at each order so that
// a seat ordering a moment later (the blackboard is process-wide) already counts it.
void NukePublish(bool force)
{
	if (!NukeOn())
		return;
	if (!force && (ai.frame < gVlyPubAt + SECOND))
		return;
	gVlyPubAt = ai.frame;
	ai.PublishTeamValue("nuke_l", float(NukeOwnOf(gBomberN)));
	ai.PublishTeamValue("nuke_p", float(NukeOwnOf(gBomber)));
	ai.PublishTeamValue("nuke_f", float(ai.frame));
}

// The team's Liches and Phoenixes: ours as they stand, the other seats' as last published (ignored once 30 s old, a seat
// gone dead stops counting).
void NukeCount(int &out nL, int &out nP)
{
	nL = NukeOwnOf(gBomberN);
	nP = NukeOwnOf(gBomber);
	if (gMatesCache is null)
		@gMatesCache = ai.GetTeamIds();
	array<Id>@ ms = gMatesCache;
	for (uint i = 0; (ms !is null) && (i < ms.length()); ++i) {
		const int t = int(ms[i]);
		if (t == ai.teamId)
			continue;
		const float pf = ai.ReadTeamValue(t, "nuke_f", -1.f);
		if ((pf < 0.f) || (ai.frame - int(pf) > 30 * SECOND))
			continue;
		nL += int(ai.ReadTeamValue(t, "nuke_l", 0.f));
		nP += int(ai.ReadTeamValue(t, "nuke_p", 0.f));
	}
}

int gVlyWantAt = -1;
bool gVlyWant = false;
int gVlyWantLogAt = 0;

// Is the next advanced bomber a Liche? One more Liche must still leave them at most apex_nuke_share of the Liches and
// Phoenixes (the 0.001 keeps 1 of 5 on the line it is). Cached for the frame; an order resets it (NukeNoteOrder).
// ACCEPTED: two seats pricing in the same frame before either has ordered can both read "a Liche"; the next order sees both.
bool NukeWant()
{
	if (!NukeOn())
		return false;
	if (gVlyWantAt == ai.frame)
		return gVlyWant;
	gVlyWantAt = ai.frame;
	gVlyWant = false;
	const int ld = int(gBomberN.id);
	if (!Catalog::ValidId(ld) || !Catalog::gAvailable[ld])
		return false;
	const int own = NukeOwnOf(gBomberN);
	if ((Catalog::gLimit[ld] > 0) && (Catalog::gLimit[ld] < 1000000) && (own >= Catalog::gLimit[ld]))
		return false;
	// a poor seat does not draw a Liche: its income must pay one in apex_nuke_pay_s
	if (Eco::MInc() * ai.GetTunable("apex_nuke_pay_s", TUNE_NUKE_PAY_S) < Catalog::gCostM[ld])
		return false;
	int nL = 0;
	int nP = 0;
	NukeCount(nL, nP);
	const float share = ai.GetTunable("apex_nuke_share", TUNE_NUKE_SHARE);
	gVlyWant = float(nL + 1) <= share * float(nL + nP + 1) + 0.001f;
	if (ai.frame >= gVlyWantLogAt) {
		gVlyWantLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: nuke-share t=" + ai.teamId + " liche=" + nL + " phoenix=" + nP
			+ " order=" + (gVlyWant ? "liche" : "phoenix"));
	}
	return gVlyWant;
}

// Called for every order a plant sends (facqueue.as).
void NukeNoteOrder(CCircuitDef@ o)
{
	if ((o is null) || !NukeOn())
		return;
	const int od = int(o.id);
	if ((od != int(gBomberN.id)) && (od != int(gBomber.id)))
		return;
	gVlyWantAt = -1;
	NukePublish(true);
}

// ---- staging and the volley ------------------------------------------------

int gVlyPhase = 0;        // 0 none, 1 staging, 2 the volley is out
int gVlyFrom = 0;         // frame the staging began
int gVlyNextAt = 0;
int gVlyFoeAt = 0;
int gVlyGoAt = 0;
int gVlyPhxAt = 0;        // frame the planes that fly the normal pattern are let go
AIFloat3 gVlyS;           // the strike point it was launched at
AIFloat3 gVlyB;           // the middle of the line
float gVlyD = 0.f;        // the line's distance from the strike point
int gVlyAaN = 0;          // known fixed anti-air
int gVlyPer = 3;
int gVlyLimit = 0;        // frames the staging may last: the flight to the line and the wait on it, 90 s at most in all
int gVlyTargets = 0;
array<int> gVlyStId;          // staged units
array<AIFloat3> gVlyStAt;     // their places
array<bool> gVlyStLich;
array<int> gVlyLichId;        // the Liches the volley began with
array<int> gVlyUid;           // volley holds: the Liche,
array<int> gVlyTaken;         // the frame it was sent,
array<float> gVlyPrev;        // its distance from its target at the last look,
array<AIFloat3> gVlyTpos;     // and where the target is
array<int> gVlyTid;           // the targets taken

bool NukeStaged(int id)
{
	return (gVlyPhase != 0) && (gVlyStId.length() > 0) && (gVlyStId.find(id) >= 0);
}

bool NukeVolleyHeld(int id)
{
	return (gVlyUid.length() > 0) && (gVlyUid.find(id) >= 0);
}

// A target a Liche of the volley is on: the Phoenixes leave it to the Liches (BsPickNearIn).
bool NukeTargetHeld(int tid)
{
	for (uint i = 0; i < gBsTarget.length(); ++i) {
		if ((gBsTarget[i] == tid) && (gBsMode[i] == 2))
			return true;
	}
	return false;
}

AIFloat3 NukeClamp(const AIFloat3& in p)
{
	AIFloat3 q = p;
	const float mw = float(AiTerrainWidth());
	const float mh = float(AiTerrainHeight());
	q.x = (q.x < 64.f) ? 64.f : ((q.x > mw - 64.f) ? mw - 64.f : q.x);
	q.z = (q.z < 64.f) ? 64.f : ((q.z > mh - 64.f) ? mh - 64.f : q.z);
	return q;
}

bool NukePointClear(const AIFloat3& in p, const array<AIFloat3>& in aaP, const array<float>& in aaR)
{
	for (uint i = 0; i < aaP.length(); ++i) {
		if (p.distance2D(aaP[i]) <= aaR[i])
			return false;
	}
	return true;
}

void NukeLog(const string& in ev, const string& in why, int nL, int nT, int nKill, int nLost)
{
	AiLog(Factory::T() + "apex: nuke-volley t=" + ai.teamId + " ev=" + ev + " liches=" + nL + " targets=" + nT
		+ " per=" + gVlyPer + " aa=" + gVlyAaN + " killed=" + nKill + " lost=" + nLost
		+ " s=" + ((ai.frame - gVlyFrom) / SECOND) + " why=" + why + " line=" + int(gVlyD));
}

void NukeUnstage(bool lichOnly)
{
	for (uint i = gVlyStId.length(); i > 0; --i) {
		if (lichOnly && !gVlyStLich[i - 1])
			continue;
		gVlyStId.removeAt(i - 1);
		gVlyStAt.removeAt(i - 1);
		gVlyStLich.removeAt(i - 1);
	}
}

// The volley is over (or never began): every staged plane and every hold of it goes back to the normal pattern.
void NukeEnd(const string& in why)
{
	if (gVlyPhase == 0)
		return;
	ai.PublishTeamValue("nuke_stg", -1.f);   // this seat's line is free for the next seat to launch
	// the run's scoring began at the launch (NoteStrikeLaunched); a staging cancelled before the volley moves it on too
	// (not a relaunch: that run was begun after this one's staging)
	if ((gVlyPhase == 1) && (why != "relaunch"))
		gRunSettleAt += ai.frame - gVlyFrom;
	int nKill = 0;
	for (uint i = 0; i < gVlyTid.length(); ++i) {
		if (!BsAlive(gVlyTid[i]))
			++nKill;
	}
	int nLost = 0;
	for (uint i = 0; i < gVlyLichId.length(); ++i) {
		if (ai.GetTeamUnit(Id(gVlyLichId[i])) is null)
			++nLost;
	}
	NukeLog("done", why, int(gVlyLichId.length()), gVlyTargets, nKill, nLost);
	BsReleaseAll(2, "nuke " + why);
	NukeUnstage(false);
	gVlyPhase = 0;
	gVlyUid.resize(0);
	gVlyTaken.resize(0);
	gVlyPrev.resize(0);
	gVlyTpos.resize(0);
	gVlyTid.resize(0);
	gVlyLichId.resize(0);
	gVlyTargets = 0;
}

// How many other seats are staging a volley now (published at their stage start, withdrawn at its end, ignored once 90 s old).
int NukeSeatRank()
{
	if (gMatesCache is null)
		@gMatesCache = ai.GetTeamIds();
	array<Id>@ ms = gMatesCache;
	int rank = 0;
	for (uint i = 0; (ms !is null) && (i < ms.length()); ++i) {
		const int t = int(ms[i]);
		if (t == ai.teamId)
			continue;
		const float sf = ai.ReadTeamValue(t, "nuke_stg", -1.f);
		if ((sf >= 0.f) && (ai.frame - int(sf) <= 90 * SECOND))
			++rank;
	}
	return rank;
}

// Called at the end of Release: a wave of enough Liches goes to a line first.
void NukeStageStart()
{
	if (gVlyPhase != 0)
		NukeEnd("relaunch");
	gVlyFrom = ai.frame;
	gVlyD = 0.f;
	gVlyAaN = 0;
	gVlyTargets = 0;
	gVlyPer = int(ai.GetTunable("apex_nuke_per", TUNE_NUKE_PER));
	if (gVlyPer < 1)
		gVlyPer = 1;
	if (!NukeOn() || !BsOn() || !gStrikeHas || !OnMap(gStrikeAt) || !Builder::gHomeSet || gDefendHome)
		return;
	const int liD = int(gBomberN.id);
	array<int> wId;
	array<AIFloat3> wPos;
	array<bool> wLich;
	AIFloat3 cen(0.f, 0.f, 0.f);
	int nLich = 0;
	for (uint i = 0; i < gWave.length(); ++i) {
		CCircuitUnit@ wu = ai.GetTeamUnit(gWave[i]);
		if ((wu is null) || (wu.circuitDef is null))
			continue;
		const AIFloat3 wp = wu.GetPos(ai.frame);
		if (!OnMap(wp))
			continue;
		const bool isL = int(wu.circuitDef.id) == liD;
		wId.insertLast(int(wu.id));
		wPos.insertLast(wp);
		wLich.insertLast(isL);
		if (isL)
			++nLich;
		cen = cen + wp;
	}
	int minN = int(ai.GetTunable("apex_nuke_min_n", TUNE_NUKE_MIN_N));
	if (minN < 1)
		minN = 1;
	if ((nLich < minN) || (wId.length() == 0))
		return;
	cen = cen * (1.f / float(wId.length()));
	const AIFloat3 s = gStrikeAt;
	AIFloat3 away = cen - s;
	const float dist = away.Length2D();
	if (dist < 700.f) {
		gVlyS = s;
		NukeLog("skip", "near", nLich, 0, 0, 0);
		return;
	}
	away = away * (1.f / dist);   // from the strike point toward the wave
	const AIFloat3 perp(-away.z, 0.f, away.x);
	// the Liches in order along the line, so that no two cross to reach their places
	array<int> lIx;
	array<float> lLat;
	for (uint i = 0; i < wId.length(); ++i) {
		if (!wLich[i])
			continue;
		const float lat = (wPos[i].x - cen.x) * perp.x + (wPos[i].z - cen.z) * perp.z;
		uint at = lLat.length();
		while ((at > 0) && (lLat[at - 1] > lat))
			--at;
		lIx.insertAt(at, int(i));
		lLat.insertAt(at, lat);
	}
	const int nl = int(lIx.length());
	// the known fixed anti-air, finished or remembered, with the reach of its gun and a margin
	array<AIFloat3> aaP;
	array<float> aaR;
	const float pad = ai.GetTunable("apex_nuke_aa_pad", TUNE_NUKE_AA_PAD);
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < total; ++e) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if (!Catalog::ValidId(d) || Catalog::gMobile[d] || (Catalog::gAirRange[d] <= 1.f) || (NaAirDps(d) <= 0.f))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 ep = aiEnemyMgr.GetEnemyUnitPosAt(e);
		if (!OnMap(ep) || (((los & 1) == 0) && ai.IsPosInLos(ep)))
			continue;
		aaP.insertLast(ep);
		aaR.insertLast(Catalog::gAirRange[d] + pad);
	}
	const float gap = ai.GetTunable("apex_nuke_gap", TUNE_NUKE_GAP);
	const float dMax = dist - 150.f;   // not behind where the wave stands
	float dPick = -1.f;
	// seats launching together do not stage on the same points: each one further back than the seat before it
	// ACCEPTED: the block of planes behind a line is deeper than the step, so two seats' blocks can still meet
	const int seatRank = NukeSeatRank();
	for (float vlD = 500.f + float(seatRank) * ai.GetTunable("apex_nuke_rank_d", TUNE_NUKE_RANK_D);
			(vlD <= dMax) && (dPick < 0.f); vlD += 150.f) {
		bool clear = NukePointClear(s + away * vlD, aaP, aaR);
		for (int j = 0; (j < nl) && clear; ++j) {
			const AIFloat3 pt = s + away * vlD + perp * ((float(j) - 0.5f * float(nl - 1)) * gap);
			clear = NukePointClear(NukeClamp(pt), aaP, aaR);
		}
		if (clear)
			dPick = vlD;
	}
	// ACCEPTED: with no gap between us and them outside their anti-air the line is where the wave stands (our own ground).
	const bool edge = dPick < 0.f;
	if (edge)
		dPick = dMax;
	gVlyS = s;
	gVlyD = dPick;
	gVlyAaN = int(aaP.length());
	gVlyB = NukeClamp(s + away * dPick);
	gVlyStId.resize(0);
	gVlyStAt.resize(0);
	gVlyStLich.resize(0);
	gVlyLichId.resize(0);
	for (int j = 0; j < nl; ++j) {
		const AIFloat3 pl = NukeClamp(gVlyB + perp * ((float(j) - 0.5f * float(nl - 1)) * gap));
		const int wi = lIx[uint(j)];
		gVlyStId.insertLast(wId[uint(wi)]);
		gVlyStAt.insertLast(pl);
		gVlyStLich.insertLast(true);
		gVlyLichId.insertLast(wId[uint(wi)]);
	}
	// The other planes spread in ranks behind the Liche line (further from the target), one place each, apex_nuke_plane_gap
	// apart in a rank and between ranks, every other rank shifted half a step, as wide as the square root of their number so
	// that a wing of 350 is a block of about 19 by 19, not a line of kilometres. A place inside known anti-air is skipped.
	// ACCEPTED: a place clamped to the map edge can share its spot with another; with no clear place left in 400 tries the
	// plane takes the last one tried.
	const float pgap = ai.GetTunable("apex_nuke_plane_gap", TUNE_NUKE_PLANE_GAP);
	const int nOther = int(wId.length()) - nl;
	int perRank = int(ceil(sqrt(float(nOther))));
	if (perRank < 1)
		perRank = 1;
	int rk = 1;
	int col = 0;
	for (uint i = 0; i < wId.length(); ++i) {
		if (wLich[i])
			continue;
		AIFloat3 pl = gVlyB;
		for (int tries = 0; tries < 400; ++tries) {
			const float lat = (float(col) - 0.5f * float(perRank - 1)) * pgap + (((rk % 2) == 0) ? 0.5f * pgap : 0.f);
			pl = NukeClamp(gVlyB + away * (float(rk) * pgap) + perp * lat);
			++col;
			if (col >= perRank) {
				col = 0;
				++rk;
			}
			if (NukePointClear(pl, aaP, aaR))
				break;
		}
		gVlyStId.insertLast(wId[i]);
		gVlyStAt.insertLast(pl);
		gVlyStLich.insertLast(false);
	}
	float liSpd = Catalog::gSpeed[liD];
	if (liSpd <= 1.f)
		liSpd = 200.f;
	// the stage clock counts from the launch, so it is the flight to the line plus the wait on it, 90 s at most in all
	const int flightF = int(cen.distance2D(gVlyB) / liSpd * float(SECOND));
	const int waitF = int(ai.GetTunable("apex_nuke_stage_s", TUNE_NUKE_STAGE_S)) * SECOND;
	const int hardF = int(ai.GetTunable("apex_nuke_stage_max_s", TUNE_NUKE_STAGE_MAX_S)) * SECOND;
	gVlyLimit = (flightF + waitF > hardF) ? hardF : (flightF + waitF);
	for (uint i = 0; i < gVlyStId.length(); ++i) {
		CCircuitUnit@ su = ai.GetTeamUnit(Id(gVlyStId[i]));
		if (su is null)
			continue;
		IUnitTask@ st = su.task;
		if ((st !is null) && (st.GetType() != Task::Type::IDLE) && (st.GetType() != Task::Type::NIL))
			st.RemoveUnit(su);
		su.CmdMoveTo(gVlyStAt[i]);
	}
	gVlyPhase = 1;
	ai.PublishTeamValue("nuke_stg", float(ai.frame));
	gVlyNextAt = ai.frame + SECOND;
	gVlyFoeAt = ai.frame + 2 * SECOND;
	NukeLog("stage", edge ? "edge" : "clear", nl, 0, 0, 0);
}

// HoldsUnit: a staged plane goes to its place and waits there with no task.
bool NukeStageHolds(CCircuitUnit@ unit)
{
	if ((gVlyPhase == 0) || (gVlyStId.length() == 0))
		return false;
	const int ix = gVlyStId.find(int(unit.id));
	if (ix < 0)
		return false;
	if ((gVlyPhase >= 2) && (ai.frame >= gVlyPhxAt))
		return false;
	const AIFloat3 p = unit.GetPos(ai.frame);
	if ((p.distance2D(gVlyStAt[uint(ix)]) > 250.f) && (unit.CmdQueueSize() == 0))
		unit.CmdMoveTo(gVlyStAt[uint(ix)]);
	return true;
}

// An armed enemy flyer in sight near the line: the line is under attack.
bool NukeFoeNear()
{
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < total; ++e) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if (!Catalog::ValidId(d) || !Catalog::gFlyer[d] || !Catalog::gMobile[d] || Catalog::gBuilder[d]
			|| (Catalog::gPower[d] <= 1.f))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0) || ((los & 3) == 0))
			continue;
		if (aiEnemyMgr.GetEnemyUnitPosAt(e).distance2D(gVlyB) <= 1200.f)
			return true;
	}
	return false;
}

// The first volley: the Liches take the richest buildings round the strike point, most three on each.
void NukeVolleyGo(const string& in why)
{
	const int liD = int(gBomberN.id);
	array<int> lId;
	array<AIFloat3> lAt;
	for (uint i = 0; i < gVlyStId.length(); ++i) {
		if (!gVlyStLich[i])
			continue;
		CCircuitUnit@ lu = ai.GetTeamUnit(Id(gVlyStId[i]));
		if ((lu is null) || BsHolds(lu))
			continue;
		lId.insertLast(gVlyStId[i]);
		lAt.insertLast(gVlyStAt[i]);
	}
	NukeUnstage(true);   // taken below, or let go to the normal pattern
	const float reach = ai.GetTunable("apex_nuke_reach", TUNE_NUKE_REACH);
	const float minM = ai.GetTunable("apex_nuke_min_m", TUNE_NUKE_MIN_M);
	const float splash = ai.GetTunable("apex_nuke_splash", TUNE_NUKE_SPLASH);
	AIFloat3 foe = NaFoe();
	if (!OnMap(foe))
		foe = gVlyS;
	const float spot = NaSpotInc();
	array<int> tId, tDef;
	array<float> tVal;
	array<AIFloat3> tPos;
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < total; ++e) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if (!Catalog::ValidId(d) || Catalog::gMobile[d] || Catalog::gFlyer[d] || (Catalog::gCostM[d] < minM))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 ep = aiEnemyMgr.GetEnemyUnitPosAt(e);
		if (!OnMap(ep) || (ep.distance2D(gVlyS) > reach))
			continue;
		if ((ep.y < -16.f) && !Catalog::gFloater[d])
			continue;   // a submerged building: no bomb reaches it
		if (((los & 1) == 0) && ai.IsPosInLos(ep))
			continue;   // remembered, and the ground is seen empty: gone
		BsInsertP(tId, tDef, tVal, tPos, int(aiEnemyMgr.GetEnemyUnitIdAt(e)), d, NaPrizeOf(d, ep, foe, spot) * BsAntiMul(d), ep);
		if (tId.length() > 64) {
			tId.removeLast();
			tDef.removeLast();
			tVal.removeLast();
			tPos.removeLast();
		}
	}
	const float alpha = BsAlphaOf(liD);
	array<bool> used(lId.length(), false);
	array<AIFloat3> taken;
	int left = int(lId.length());
	int nT = 0;
	int nL = 0;
	for (uint ti = 0; (ti < tId.length()) && (left > 0); ++ti) {
		bool covered = false;
		for (uint j = 0; (j < taken.length()) && !covered; ++j)
			covered = tPos[ti].distance2D(taken[j]) <= splash;
		if (covered)
			continue;
		int need = int(ceil(Catalog::gHealth[tDef[ti]] / alpha));
		if (need > gVlyPer)
			need = gVlyPer;
		if (need > left)
			need = left;
		if (need < 1)
			need = 1;
		int got = 0;
		for (int rr = 0; rr < need; ++rr) {
			int best = -1;
			float bestD = 0.f;
			for (uint i = 0; i < lId.length(); ++i) {
				if (used[i])
					continue;
				const float dd = lAt[i].distance2D(tPos[ti]);
				if ((best < 0) || (dd < bestD)) {
					best = int(i);
					bestD = dd;
				}
			}
			if (best < 0)
				break;
			used[uint(best)] = true;
			--left;
			CCircuitUnit@ lu = ai.GetTeamUnit(Id(lId[uint(best)]));
			if ((lu !is null) && BsTake(lu, 2, tId[ti])) {
				gVlyUid.insertLast(lId[uint(best)]);
				gVlyTaken.insertLast(ai.frame);
				gVlyPrev.insertLast(1.0e9f);
				gVlyTpos.insertLast(tPos[ti]);
				++got;
				++nL;
			}
		}
		if (got > 0) {
			++nT;
			taken.insertLast(tPos[ti]);
			gVlyTid.insertLast(tId[ti]);
		}
	}
	gVlyTargets = nT;
	gVlyPhase = 2;
	gVlyGoAt = ai.frame;
	ai.PublishTeamValue("nuke_stg", -1.f);   // the line is left: the next seat may stage there
	// the run was scored from the launch (NoteStrikeLaunched); its settle window starts when the volley does
	gRunSettleAt += ai.frame - gVlyFrom;
	// the Phoenixes and the fighters start two seconds after; with no Liche sent they start now
	gVlyPhxAt = ai.frame + ((nL > 0) ? int(ai.GetTunable("apex_nuke_phx_s", TUNE_NUKE_PHX_S)) * SECOND : 0);
	NukeLog("go", why, nL, nT, 0, 0);
}

// 1: the target is gone, 2: the Liche has passed over it or its time is out (it is a raid bomber from now on), 0: it stays.
int NukeVolleyEnd(uint k, bool alive)
{
	if (!alive)
		return 1;
	const int ix = gVlyUid.find(gBsUnit[k]);
	if (ix < 0)
		return 2;
	const uint v = uint(ix);
	if (ai.frame - gVlyTaken[v] >= int(ai.GetTunable("apex_nuke_life_s", TUNE_NUKE_LIFE_S)) * SECOND)
		return 2;
	CCircuitUnit@ u = ai.GetTeamUnit(Id(gBsUnit[k]));
	if (u is null)
		return 0;
	const float dNow = u.GetPos(ai.frame).distance2D(gVlyTpos[v]);
	const float dPrev = gVlyPrev[v];
	gVlyPrev[v] = dNow;
	// it came within 900 and now goes away from it: it has dropped
	if ((dPrev <= 900.f) && (dNow > dPrev + 60.f))
		return 2;
	return 0;
}

void NukeStageWatch()
{
	string cancel = "";
	if (!gStrike)
		cancel = "over";
	else if (!gStrikeHas || !OnMap(gVlyS))
		cancel = "lost";
	else if (gDefendHome)
		cancel = "defend";
	const float arriveR = ai.GetTunable("apex_nuke_arrive_r", TUNE_NUKE_ARRIVE_R);
	int alive = 0;
	int arrived = 0;
	int lich = 0;
	for (uint i = gVlyStId.length(); i > 0; --i) {
		CCircuitUnit@ su = ai.GetTeamUnit(Id(gVlyStId[i - 1]));
		if (su is null) {
			gVlyStId.removeAt(i - 1);
			gVlyStAt.removeAt(i - 1);
			gVlyStLich.removeAt(i - 1);
			continue;
		}
		++alive;
		if (gVlyStLich[i - 1])
			++lich;
		if (su.GetPos(ai.frame).distance2D(gVlyStAt[i - 1]) <= arriveR)
			++arrived;
	}
	if ((cancel == "") && (alive == 0))
		cancel = "dead";
	if ((cancel == "") && (lich == 0))
		cancel = "few";
	if (cancel != "") {
		NukeEnd(cancel);
		return;
	}
	string go = "";
	if (float(arrived) >= ai.GetTunable("apex_nuke_arrive_f", TUNE_NUKE_ARRIVE_F) * float(alive))
		go = "arrived";
	else if (ai.frame - gVlyFrom >= gVlyLimit)
		go = "time";
	else if (ai.frame >= gVlyFoeAt) {
		gVlyFoeAt = ai.frame + 2 * SECOND;
		if (NukeFoeNear())
			go = "fighters";
	}
	if (go != "")
		NukeVolleyGo(go);
}

void NukeVolleyWatch()
{
	if ((ai.frame >= gVlyPhxAt) && (gVlyStId.length() > 0))
		NukeUnstage(false);
	for (uint i = gVlyUid.length(); i > 0; --i) {
		const int ix = gBsUnit.find(gVlyUid[i - 1]);
		if ((ix < 0) || (gBsMode[uint(ix)] != 2)) {
			gVlyUid.removeAt(i - 1);
			gVlyTaken.removeAt(i - 1);
			gVlyPrev.removeAt(i - 1);
			gVlyTpos.removeAt(i - 1);
		}
	}
	if ((gVlyUid.length() == 0) && (ai.frame >= gVlyPhxAt))
		NukeEnd("volley over");
	else if (ai.frame - gVlyGoAt > 90 * SECOND)
		NukeEnd("late");
}

// Once a second from Update, next to BsTick.
void NukeTick()
{
	if ((gVlyPhase == 0) || (ai.frame < gVlyNextAt))
		return;
	gVlyNextAt = ai.frame + SECOND;
	if (gVlyPhase == 1)
		NukeStageWatch();
	else
		NukeVolleyWatch();
}

}  // namespace Air
