namespace Air {

//------------------------------------------------------------------------------
// apex-patch (local) 187: A BIG RAID LAUNCHES, FLIES TOGETHER AND PRESSES THE ATTACK (user 2026-12-20: "what is aldreagon
// AI waiting for, it has a significant bombing force that could break through AA to cripple the enemy"; "once it is being
// fired on near enemy base, it shouldn't try to reposition but bomb it's best target. i've seen the bombers reposition
// multiple times as AA is wittling them down").
//
//  - D1: at the launch (or, when 185 stages the wave, as 185 lets each plane go) every bomber of the wave is taken off its
//    task, script-free, as a hold of mode 3 ("flying in", target -1), and sent to its own place round the strike point
//    (150 apart, in ranks); a flying bomber with no order for 5 s gets it again;
//  - D2: within apex_bomb_commit_r of the strike point, the first bomber that has lost health or stands inside the reach of a
//    known anti-air gun commits the wave: from then on every bomber there takes its best building at once, keeps it until it
//    is dead (a target whose ground is seen empty, or that a bomber stood over 20 s without sight of, is dead), and is never
//    moved, stopped, diverted or recalled while it stands;
//  - D3: a run ends when no bomber is left, when the area is empty and no bomber is on a target, after 90 s with no target
//    given, re-aimed, killed or order given again (once arrived; waiting for half the wave does not count), 4 minutes after
//    the launch with none arrived, or 6 minutes after the launch whatever it is doing; after an idle end a bomber on a
//    standing target keeps it (the tail) until it or its target is dead or the 6 minutes are out;
//  - D4/D5: it is scored when it ends, on the bombers that arrived; the price reads the worst of the last three losses and the
//    best of the last three damages; D6: the go-anyway bar goes up x1.5 to at most 2 after a raid that arrived and left the area
//    standing.
// apex_raid_fly 0 = exactly as before.
//------------------------------------------------------------------------------

bool gRfyRun = false;        // a raid of this patch is out
bool gRfyCommit = false;
bool gRfyHome = false;       // the home base was attacked before the commit: the run ends unscored
AIFloat3 gRfyS;              // the strike point it was launched at
AIFloat3 gRfyFwd;            // from home through the strike point
int gRfyLaunchAt = 0;
int gRfyGoAt = 0;            // the clock of rule d: the launch, or the volley's go when 185 stages the wave
int gRfyCommitAt = 0;
int gRfyProgAt = 0;          // the last frame a raid bomber was given a target, re-aimed or killed one
int gRfyNextAt = 0;
int gRfyLogAt = 0;
bool gRfyLet = false;        // the wave has been let go at its targets (half there, the first fire, or the late limit): stays so
int gRfyTailResendAt = 0;
int gRfyLaunched = 0;
int gRfyArrivedN = 0;        // bombers that have been within the near radius
int gRfyAttackedN = 0;       // bombers that have had a target
int gRfyLost = 0;
int gRfyTaken = 0;
int gRfyResent = 0;
int gRfyTurn = 0;            // raid bombers given another target while the old one still stood (must stay 0)
int gRfyOnN = 0;             // raid bombers on a target after the last tick
float gRfyKilled = 0.f;      // enemy building metal destroyed within the near radius during the run
string gRfyEndWhy = "";
array<int> gRfyId;           // the roster: the bombers launched, and per bomber
array<AIFloat3> gRfyPlace;   // its place,
array<float> gRfyHp;         // its health at the last look,
array<int> gRfyOrd;          // the frame of the last order,
array<bool> gRfyIn;          // whether it has been near,
array<bool> gRfyHad;         // whether it has had a target,
array<float> gRfyOver;       // seconds it has stood over its target without sight of it,
array<AIFloat3> gRfyTpos;    // and where its target is
array<int> gRfyGhost;        // targets counted dead: remembered, never seen again
array<float> gRfyHDmg;       // the last three scored runs: damage per bomber that arrived,
array<float> gRfyHLoss;      // and the share of the bombers launched that was lost,
array<int> gRfyHAt;          // and the frame each was scored (an entry older than 10 minutes is not read)
array<int> gRfyGiven;        // roster bombers given to another team: not losses
array<int> gRfyTail;         // bombers of an ended run that keep a standing target (mode 3 holds), and the frame each must be let go by
array<int> gRfyTailCap;
bool gRfyAdj = false;        // a run of this patch has just ended: RunEndAdjust moves the bar by its rules
bool gRfyAdjHalf = false;

bool RfyOn()
{
	return BsOn() && (ai.GetTunable("apex_raid_fly", TUNE_RAID_FLY) > 0.f);
}

bool RfyLive()
{
	return gRfyRun;
}

bool RfyFlies(int id)
{
	return gRfyRun && (gRfyId.find(id) >= 0);
}

// The radius a bomber counts as arrived in: the commit ring (apex_bomb_commit_r), at least the strike area.
float RfyNearR()
{
	const float rfyC = ai.GetTunable("apex_bomb_commit_r", TUNE_BOMB_COMMIT_R);
	const float rfyA = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	return (rfyC > rfyA) ? rfyC : rfyA;
}

// HoldsUnit: a bomber of the run that is not yet taken (let go by 185 a moment ago) hovers until the next look takes it.
bool RfyPendingHold(CCircuitUnit@ unit)
{
	return gRfyRun && !gRfyHome && !Military::StockQuietAir("air") && (gRfyId.find(int(unit.id)) >= 0);
}

// ---- the price: the last three scored runs ------------------------------------

// The worst loss share of the last three scored runs, at least 0.5; 1 (the whole wing) with none, or with the switch off.
float RfyLossShare()
{
	if (!RfyOn())
		return 1.f;
	const int rfyOld = ai.frame - 600 * SECOND;   // a run older than 10 minutes is not read
	int rfyCnt = 0;
	float rfyW = 0.5f;
	for (uint rfyI = 0; rfyI < gRfyHLoss.length(); ++rfyI) {
		if (gRfyHAt[rfyI] < rfyOld)
			continue;
		++rfyCnt;
		if (gRfyHLoss[rfyI] > rfyW)
			rfyW = gRfyHLoss[rfyI];
	}
	if (rfyCnt == 0)
		return 1.f;
	return (rfyW > 1.f) ? 1.f : rfyW;
}

// The best damage per bomber that arrived of the last three scored runs, none older than 10 minutes; -1 (the old estimate)
// with fewer than two such runs, or with the switch off.
float RfyBestDmg()
{
	if (!RfyOn())
		return -1.f;
	const int rfyOld = ai.frame - 600 * SECOND;
	int rfyCnt = 0;
	float rfyB = 0.f;
	for (uint rfyI = 0; rfyI < gRfyHDmg.length(); ++rfyI) {
		if (gRfyHAt[rfyI] < rfyOld)
			continue;
		++rfyCnt;
		if (gRfyHDmg[rfyI] > rfyB)
			rfyB = gRfyHDmg[rfyI];
	}
	return (rfyCnt >= 2) ? rfyB : -1.f;
}

void RfyHist(float dmgPer, float lossShare)
{
	gRfyHDmg.insertLast(dmgPer);
	gRfyHLoss.insertLast(lossShare);
	gRfyHAt.insertLast(ai.frame);
	if (gRfyHDmg.length() > 3) {
		gRfyHDmg.removeAt(0);
		gRfyHLoss.removeAt(0);
		gRfyHAt.removeAt(0);
	}
}

// share.as: a bomber about to be given to another team is not a loss of the run.
void RfyNoteGiven(int id)
{
	if (gRfyRun && (gRfyId.find(id) >= 0) && (gRfyGiven.find(id) < 0))
		gRfyGiven.insertLast(id);
}

// Fed from NoteEnemyDeath: buildings that die near the strike point while the run is out.
void RfyNoteDeath(CCircuitDef@ edef, const AIFloat3& in pos)
{
	if (!gRfyRun || (edef is null) || edef.IsMobile() || !OnMap(pos))
		return;
	if (pos.distance2D(gRfyS) <= RfyNearR())
		gRfyKilled += edef.costM;
}

// ---- holds ---------------------------------------------------------------------

// RecallWave: the run is over. Its mode 3 holds are given back, but those of a run that ended on idleness, whose target
// stands, go on to the tail (D2): they are never stopped while it stands, until 6 minutes after the launch (apex_raid_cap_s).
// The holds of an earlier run's tail are not touched.
void RfyReleaseRun()
{
	const bool rfyKeep = (gRfyEndWhy == "idle");
	const int rfyCapAt = gRfyLaunchAt + int(ai.GetTunable("apex_raid_cap_s", TUNE_RAID_CAP_S)) * SECOND;
	int rfyN = 0;
	int rfyKept = 0;
	for (uint rfyI = gBsUnit.length(); rfyI > 0; --rfyI) {
		const uint rfyK = rfyI - 1;
		if ((gBsMode[rfyK] != 3) || (gRfyTail.find(gBsUnit[rfyK]) >= 0))
			continue;
		if (rfyKeep && (gBsTarget[rfyK] >= 0) && BsAlive(gBsTarget[rfyK]) && (ai.frame < rfyCapAt)) {
			gRfyTail.insertLast(gBsUnit[rfyK]);
			gRfyTailCap.insertLast(rfyCapAt);
			++rfyKept;
			continue;
		}
		BsRelease(rfyK);
		++rfyN;
	}
	if ((rfyN > 0) || (rfyKept > 0))
		AiLog(Factory::T() + "apex: raid-release t=" + ai.teamId + " released=" + rfyN + " kept=" + rfyKept);
	gRfyEndWhy = "";
	gRfyId.resize(0);
	gRfyPlace.resize(0);
	gRfyHp.resize(0);
	gRfyOrd.resize(0);
	gRfyIn.resize(0);
	gRfyHad.resize(0);
	gRfyOver.resize(0);
	gRfyTpos.resize(0);
}

// A bomber of the roster is gone (dead or given away): out of the roster and out of the holds.
void RfyDrop(uint k)
{
	const int rfyId = gRfyId[k];
	gRfyId.removeAt(k);
	gRfyPlace.removeAt(k);
	gRfyHp.removeAt(k);
	gRfyOrd.removeAt(k);
	gRfyIn.removeAt(k);
	gRfyHad.removeAt(k);
	gRfyOver.removeAt(k);
	gRfyTpos.removeAt(k);
	const int rfyIx = gBsUnit.find(rfyId);
	if (rfyIx >= 0) {
		gBsUnit.removeAt(uint(rfyIx));
		gBsTarget.removeAt(uint(rfyIx));
		gBsMode.removeAt(uint(rfyIx));
		gBsAlpha.removeAt(uint(rfyIx));
	}
	if (gRfyGiven.find(rfyId) < 0)   // a bomber given to another team is not a loss
		++gRfyLost;
}

// Hold a bomber of the roster in mode 3, off its task and script-free, and send it to its place. The entry goes in BEFORE
// RemoveUnit (as BsTake does): leaving the task can re-elect it at once, and HoldsUnit must already answer "held".
void RfyTake(CCircuitUnit@ u, uint k)
{
	gBsUnit.insertLast(int(u.id));
	gBsTarget.insertLast(-1);
	gBsMode.insertLast(3);
	gBsAlpha.insertLast(BsAlphaOf(int(u.circuitDef.id)));
	IUnitTask@ rfyT = u.task;
	if ((rfyT !is null) && (rfyT.GetType() != Task::Type::IDLE) && (rfyT.GetType() != Task::Type::NIL))
		rfyT.RemoveUnit(u);
	u.SetScriptFree(true);
	u.CmdMoveTo(gRfyPlace[k]);
	gRfyOrd[k] = ai.frame;
	++gRfyTaken;
}

// ---- the launch ------------------------------------------------------------------

// Called at the end of Release (after 185's staging began): the roster, the places, and every bomber taken at once unless
// 185 holds the wave on its line.
void RfyStart()
{
	// the tail of an earlier run (bombers still on a standing target) is left alone: RfyTailTick owns it, and the roster
	// below does not take it
	gRfyRun = false;
	gRfyCommit = false;
	gRfyLet = false;
	gRfyGiven.resize(0);
	gRfyHome = false;
	gRfyEndWhy = "";
	gRfyId.resize(0);
	gRfyPlace.resize(0);
	gRfyHp.resize(0);
	gRfyOrd.resize(0);
	gRfyIn.resize(0);
	gRfyHad.resize(0);
	gRfyOver.resize(0);
	gRfyTpos.resize(0);
	gRfyGhost.resize(0);
	gRfyAdj = false;
	if (!RfyOn() || !gStrikeHas || !OnMap(gStrikeAt) || !Builder::gHomeSet || gDefendHome || (gRunWave.length() == 0))
		return;
	AIFloat3 rfyCen(0.f, 0.f, 0.f);
	for (uint rfyI = 0; rfyI < gRunWave.length(); ++rfyI) {
		CCircuitUnit@ rfyU = ai.GetTeamUnit(gRunWave[rfyI]);
		if (rfyU is null)
			continue;
		const AIFloat3 rfyP = rfyU.GetPos(ai.frame);
		if (!OnMap(rfyP) || (gBsUnit.find(int(rfyU.id)) >= 0))   // a bomber already held (the tail) stays as it is
			continue;
		gRfyId.insertLast(int(rfyU.id));
		gRfyPlace.insertLast(gStrikeAt);
		gRfyHp.insertLast(rfyU.GetHealthPercent());
		gRfyOrd.insertLast(ai.frame);
		gRfyIn.insertLast(false);
		gRfyHad.insertLast(false);
		gRfyOver.insertLast(0.f);
		gRfyTpos.insertLast(gStrikeAt);
		rfyCen = rfyCen + rfyP;
	}
	const uint rfyN = gRfyId.length();
	if (rfyN == 0)
		return;
	gRfyS = gStrikeAt;
	rfyCen = rfyCen * (1.f / float(rfyN));
	AIFloat3 rfyAway = rfyCen - gRfyS;
	float rfyDist = rfyAway.Length2D();
	if (rfyDist < 100.f) {
		rfyAway = Builder::gHomePos - gRfyS;
		rfyDist = rfyAway.Length2D();
	}
	if (rfyDist < 1.f)
		rfyAway = AIFloat3(1.f, 0.f, 0.f);
	else
		rfyAway = rfyAway * (1.f / rfyDist);
	const AIFloat3 rfyPerp(-rfyAway.z, 0.f, rfyAway.x);
	gRfyFwd = rfyAway * -1.f;
	// Places: a block as wide as the square root of twice their number, in ranks across the line of flight, the rank
	// nearest the strike point first and each rank ordered across the line so that no two cross to reach theirs. The step
	// shrinks when the block's corner would lie past the near radius.
	int rfyCols = int(ceil(sqrt(2.f * float(rfyN))));
	if (rfyCols < 1)
		rfyCols = 1;
	const int rfyRanks = (int(rfyN) + rfyCols - 1) / rfyCols;
	float rfyStep = ai.GetTunable("apex_raid_place", TUNE_RAID_PLACE);
	if (rfyStep < 50.f)
		rfyStep = 50.f;
	const float rfyHalfW = 0.5f * float(rfyCols - 1) * rfyStep;
	const float rfyHalfD = 0.5f * float(rfyRanks - 1) * rfyStep;
	const float rfyCorner = sqrt(rfyHalfW * rfyHalfW + rfyHalfD * rfyHalfD);
	const float rfyMax = RfyNearR() * 0.9f;
	if (rfyCorner > rfyMax)
		rfyStep = rfyStep * rfyMax / rfyCorner;
	array<float> rfyAlong(rfyN, 0.f);
	array<float> rfyLat(rfyN, 0.f);
	array<int> rfyOrder;
	for (uint rfyI = 0; rfyI < rfyN; ++rfyI) {
		CCircuitUnit@ rfyU = ai.GetTeamUnit(Id(gRfyId[rfyI]));
		AIFloat3 rfyP = rfyCen;
		if (rfyU !is null)
			rfyP = rfyU.GetPos(ai.frame);
		rfyAlong[rfyI] = (rfyP.x - gRfyS.x) * rfyAway.x + (rfyP.z - gRfyS.z) * rfyAway.z;
		rfyLat[rfyI] = (rfyP.x - gRfyS.x) * rfyPerp.x + (rfyP.z - gRfyS.z) * rfyPerp.z;
		uint rfyAt = rfyOrder.length();
		while ((rfyAt > 0) && (rfyAlong[uint(rfyOrder[rfyAt - 1])] > rfyAlong[rfyI]))
			--rfyAt;
		rfyOrder.insertAt(rfyAt, int(rfyI));
	}
	for (int rfyR = 0; rfyR < rfyRanks; ++rfyR) {
		const uint rfyB = uint(rfyR * rfyCols);
		uint rfyE = rfyB + uint(rfyCols);
		if (rfyE > rfyN)
			rfyE = rfyN;
		for (uint rfyI = rfyB + 1; rfyI < rfyE; ++rfyI) {   // insertion sort of the rank by its lateral place
			const int rfyV = rfyOrder[rfyI];
			uint rfyJ = rfyI;
			while ((rfyJ > rfyB) && (rfyLat[uint(rfyOrder[rfyJ - 1])] > rfyLat[uint(rfyV)])) {
				rfyOrder[rfyJ] = rfyOrder[rfyJ - 1];
				--rfyJ;
			}
			rfyOrder[rfyJ] = rfyV;
		}
		const float rfyOffD = (float(rfyR) - 0.5f * float(rfyRanks - 1)) * rfyStep;
		for (uint rfyI = rfyB; rfyI < rfyE; ++rfyI) {
			const float rfyOffL = (float(rfyI - rfyB) - 0.5f * float(rfyE - rfyB - 1)) * rfyStep;
			gRfyPlace[uint(rfyOrder[rfyI])] = NukeClamp(gRfyS + rfyAway * rfyOffD + rfyPerp * rfyOffL);
		}
	}
	gRfyLaunched = int(rfyN);
	gRfyArrivedN = 0;
	gRfyAttackedN = 0;
	gRfyLost = 0;
	gRfyTaken = 0;
	gRfyResent = 0;
	gRfyTurn = 0;
	gRfyOnN = 0;
	gRfyKilled = 0.f;
	gRfyLaunchAt = ai.frame;
	gRfyGoAt = ai.frame;
	gRfyProgAt = ai.frame;
	gRfyNextAt = ai.frame + 2 * SECOND;
	gRfyLogAt = ai.frame + 60 * SECOND;
	gRfyRun = true;
	if (gVlyPhase != 1) {   // 185 stages the wave: each plane is taken as 185 lets it go (RfyTick)
		for (uint rfyI = 0; rfyI < gRfyId.length(); ++rfyI) {
			CCircuitUnit@ rfyU = ai.GetTeamUnit(Id(gRfyId[rfyI]));
			if (rfyU !is null)
				RfyTake(rfyU, rfyI);
		}
	}
	AiLog(Factory::T() + "apex: raid-fly t=" + ai.teamId + " launched=" + gRfyLaunched + " taken=" + gRfyTaken
		+ " resent=" + gRfyResent + " staged=" + ((gVlyPhase == 1) ? 1 : 0) + " at=" + int(gRfyS.x) + "," + int(gRfyS.z)
		+ " cols=" + rfyCols + " ranks=" + rfyRanks + " step=" + int(rfyStep));
}

// ---- the choice of a target ---------------------------------------------------------

// The best of the candidates for a bomber at bp: of those its bombs, with those already on them (cover), can still
// destroy, the most valuable; between values within tie (apex_raid_tie) of the best, the least covered, then the one ahead
// of it, then the nearest. Within maxD of it when maxD > 0, and only those ahead of it (along gRfyFwd) when aheadOnly.
// Candidates are in value order. -1: none.
int RfyPick(const AIFloat3& in bp, const array<int>& in cDef, const array<float>& in cVal, const array<AIFloat3>& in cPos,
	const array<float>& in cover, float maxD, float tie, bool aheadOnly)
{
	const uint rfyN = cDef.length();
	float rfyVMax = -1.f;
	bool rfyNeedy = false;
	for (uint rfyI = 0; rfyI < rfyN; ++rfyI) {
		if ((maxD > 0.f) && (cPos[rfyI].distance2D(bp) > maxD))
			continue;
		if (aheadOnly && (((cPos[rfyI].x - bp.x) * gRfyFwd.x + (cPos[rfyI].z - bp.z) * gRfyFwd.z) <= 0.f))
			continue;
		const bool rfyWant = cover[rfyI] < Catalog::gHealth[cDef[rfyI]];
		if (rfyWant && !rfyNeedy) {
			rfyNeedy = true;
			rfyVMax = -1.f;
		}
		if (rfyNeedy && !rfyWant)
			continue;
		if (cVal[rfyI] > rfyVMax)
			rfyVMax = cVal[rfyI];
	}
	if (rfyVMax < 0.f)
		return -1;
	const float rfyLo = rfyVMax * (1.f - tie);
	int rfyBest = -1;
	float rfyBestR = 0.f;
	bool rfyBestAhead = false;
	float rfyBestD = 0.f;
	for (uint rfyI = 0; rfyI < rfyN; ++rfyI) {
		if ((maxD > 0.f) && (cPos[rfyI].distance2D(bp) > maxD))
			continue;
		if (rfyNeedy && !(cover[rfyI] < Catalog::gHealth[cDef[rfyI]]))
			continue;
		if (cVal[rfyI] < rfyLo)
			continue;
		const bool rfyAhead = ((cPos[rfyI].x - bp.x) * gRfyFwd.x + (cPos[rfyI].z - bp.z) * gRfyFwd.z) > 0.f;
		if (aheadOnly && !rfyAhead)
			continue;
		// inside the value band: the least covered first (what is assigned to it over its health), so that surplus bombers
		// spread over the band instead of all taking the same one; then the one ahead, then the nearest
		const float rfyH = Catalog::gHealth[cDef[rfyI]];
		const float rfyRt = (rfyH > 1.f) ? (cover[rfyI] / rfyH) : 0.f;
		const float rfyD = cPos[rfyI].distance2D(bp);
		const bool rfyLess = (rfyBest < 0) || (rfyRt < rfyBestR - 0.001f);
		const bool rfyTied = !rfyLess && (rfyRt <= rfyBestR + 0.001f);
		if (rfyLess || (rfyTied && ((rfyAhead && !rfyBestAhead) || ((rfyAhead == rfyBestAhead) && (rfyD < rfyBestD))))) {
			rfyBest = int(rfyI);
			rfyBestR = rfyRt;
			rfyBestAhead = rfyAhead;
			rfyBestD = rfyD;
		}
	}
	return rfyBest;
}

// ---- the look, every 2 s ------------------------------------------------------------------

// The tail of an ended run (D2): a bomber that kept a standing target is never stopped while it stands. Its order is given
// again when the engine dropped it (a bomber back from re-arming), and it is let go when the target or the bomber is dead,
// when 6 minutes have passed since the launch (its cap), or when the stock army takes the air over. Called every tick,
// whether or not a new run is out.
void RfyTailTick()
{
	if (gRfyTail.length() == 0)
		return;
	const bool rfyQuiet = Military::StockQuietAir("air");
	const bool rfyResend = ai.frame >= gRfyTailResendAt;
	if (rfyResend)
		gRfyTailResendAt = ai.frame + int(ai.GetTunable("apex_raid_resend_s", TUNE_RAID_RESEND_S)) * SECOND;
	for (uint rfyI = gRfyTail.length(); rfyI > 0; --rfyI) {
		const uint rfyT = rfyI - 1;
		const int rfyIx = gBsUnit.find(gRfyTail[rfyT]);
		if ((rfyIx < 0) || (gBsMode[uint(rfyIx)] != 3)) {   // the hold is gone already
			gRfyTail.removeAt(rfyT);
			gRfyTailCap.removeAt(rfyT);
			continue;
		}
		const uint rfyK = uint(rfyIx);
		CCircuitUnit@ rfyU = ai.GetTeamUnit(Id(gRfyTail[rfyT]));
		if (rfyU is null) {   // dead (or given away): the hold goes with it
			gBsUnit.removeAt(rfyK);
			gBsTarget.removeAt(rfyK);
			gBsMode.removeAt(rfyK);
			gBsAlpha.removeAt(rfyK);
			gRfyTail.removeAt(rfyT);
			gRfyTailCap.removeAt(rfyT);
			continue;
		}
		const int rfyTg = gBsTarget[rfyK];
		bool rfyLet = rfyQuiet || (ai.frame >= gRfyTailCap[rfyT]) || (rfyTg < 0) || !BsAlive(rfyTg);
		if (!rfyLet && rfyResend && (rfyU.CmdQueueSize() == 0) && !rfyU.CmdAttackEnemy(rfyTg)) {
			++gBsRefused;   // the engine no longer knows the target: it counts as dead
			rfyLet = true;
		}
		if (rfyLet) {
			BsRelease(rfyK);
			gRfyTail.removeAt(rfyT);
			gRfyTailCap.removeAt(rfyT);
		}
	}
}

// The stock army has taken the air over (airCtl is off, so RfyTick does not run): every hold of mode 3 is given back.
void RfyQuiet()
{
	if (!gRfyRun && (gRfyTail.length() == 0))
		return;
	gRfyTail.resize(0);
	gRfyTailCap.resize(0);
	if (gRfyRun) {
		gRfyEndWhy = "off";
		gRfyRun = false;
	}
	RfyReleaseRun();
}

void RfyTick()
{
	if (ai.frame < gRfyNextAt)
		return;
	gRfyNextAt = ai.frame + 2 * SECOND;
	RfyTailTick();
	if (!gRfyRun)
		return;
	if (!gStrike) {   // the strike ended some other way: nothing stays script-free
		gRfyEndWhy = "off";
		gRfyRun = false;
		RfyReleaseRun();
		return;
	}
	if (!BsOn())
		return;   // BsTick gave every hold back; ReArm ends the run ("off")
	// the roster loses its dead and its given away
	for (uint rfyI = gRfyId.length(); rfyI > 0; --rfyI) {
		if (ai.GetTeamUnit(Id(gRfyId[rfyI - 1])) is null)
			RfyDrop(rfyI - 1);
	}
	if (gVlyPhase == 1) {   // 185 has the wave on its line: the clock of rule d starts at the volley's go
		gRfyGoAt = ai.frame;
		return;
	}
	if (gDefendHome && !gRfyCommit) {   // the base is attacked before the wave committed: it defends, the run ends unscored
		gRfyHome = true;
		return;
	}
	const uint rfyN = gRfyId.length();
	if (rfyN == 0)
		return;
	const float rfyNearR = RfyNearR();
	const float rfyGhostS = ai.GetTunable("apex_raid_ghost_s", TUNE_RAID_GHOST_S);
	const int rfyResendF = int(ai.GetTunable("apex_raid_resend_s", TUNE_RAID_RESEND_S)) * SECOND;
	const int rfyLateF = int(ai.GetTunable("apex_raid_late_s", TUNE_RAID_LATE_S)) * SECOND;
	const float rfyPickR = ai.GetTunable("apex_raid_pick_r", TUNE_RAID_PICK_R);   // read once a tick, not once a bomber
	const float rfyTie = ai.GetTunable("apex_raid_tie", TUNE_RAID_TIE);
	// the enemy buildings in reach, richest first (at most 80), the anti-air guns that reach into it, and the remembered
	// buildings whose ground is now seen empty
	array<int> rfyCId, rfyCDef;
	array<float> rfyCVal;
	array<AIFloat3> rfyCPos;
	array<float> rfyAaX, rfyAaZ, rfyAaR;
	array<int> rfyGone;
	const int rfyTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int rfyE = 0; rfyE < rfyTotal; ++rfyE) {
		const int rfyD = aiEnemyMgr.GetEnemyUnitDefAt(rfyE);
		if (!Catalog::ValidId(rfyD) || Catalog::gMobile[rfyD])
			continue;
		const int rfyLos = aiEnemyMgr.GetEnemyUnitLosAt(rfyE);
		if ((rfyLos < 0) || ((rfyLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 rfyEp = aiEnemyMgr.GetEnemyUnitPosAt(rfyE);
		if (!OnMap(rfyEp))
			continue;
		const float rfyDx = rfyEp.x - gRfyS.x;
		const float rfyDz = rfyEp.z - gRfyS.z;
		const float rfyDd = sqrt(rfyDx * rfyDx + rfyDz * rfyDz);
		const int rfyEid = int(aiEnemyMgr.GetEnemyUnitIdAt(rfyE));
		if (!gRfyCommit && (rfyAaR.length() < 96) && (Catalog::gAirRange[rfyD] > 1.f) && (NaAirDps(rfyD) > 0.f)
			&& (rfyDd <= rfyNearR + Catalog::gAirRange[rfyD]) && (((rfyLos & 1) != 0) || !ai.IsPosInLos(rfyEp))) {
			rfyAaX.insertLast(rfyEp.x);
			rfyAaZ.insertLast(rfyEp.z);
			rfyAaR.insertLast(Catalog::gAirRange[rfyD]);
		}
		if (rfyDd > rfyNearR)
			continue;
		if (((rfyLos & 1) == 0) && ai.IsPosInLos(rfyEp)) {
			rfyGone.insertLast(rfyEid);
			continue;
		}
		if (Catalog::gFlyer[rfyD] || Catalog::gSub[rfyD] || ((rfyEp.y < -16.f) && !Catalog::gFloater[rfyD]))
			continue;   // no bomb reaches it
		if (gRfyGhost.find(rfyEid) >= 0)
			continue;
		const float rfyVal = Catalog::gCostM[rfyD] * BsAntiMul(rfyD);
		if (rfyVal <= 0.f)
			continue;
		BsInsertP(rfyCId, rfyCDef, rfyCVal, rfyCPos, rfyEid, rfyD, rfyVal, rfyEp);
		if (rfyCId.length() > 80) {
			rfyCId.removeLast();
			rfyCDef.removeLast();
			rfyCVal.removeLast();
			rfyCPos.removeLast();
		}
	}
	// first look: who is near, who is hurt or under a gun, whose target is dead
	array<bool> rfyNear(rfyN, false);
	array<int> rfyIx(rfyN, -1);
	array<float> rfyDist(rfyN, 100000.f);
	int rfyIn = 0;
	bool rfyFire = false;
	for (uint rfyK = 0; rfyK < rfyN; ++rfyK) {
		CCircuitUnit@ rfyU = ai.GetTeamUnit(Id(gRfyId[rfyK]));
		if (rfyU is null)
			continue;
		const int rfyIxK = gBsUnit.find(gRfyId[rfyK]);
		rfyIx[rfyK] = rfyIxK;
		const AIFloat3 rfyP = rfyU.GetPos(ai.frame);
		rfyDist[rfyK] = rfyP.distance2D(gRfyS);
		const bool rfyIsNear = rfyDist[rfyK] <= rfyNearR;
		rfyNear[rfyK] = rfyIsNear;
		const float rfyHp = rfyU.GetHealthPercent();
		const bool rfyHurt = rfyHp < gRfyHp[rfyK] - 0.002f;
		gRfyHp[rfyK] = rfyHp;
		if (rfyIsNear) {
			++rfyIn;
			if (!gRfyIn[rfyK]) {
				gRfyIn[rfyK] = true;
				++gRfyArrivedN;
				if (gRfyArrivedN == 1)
					gRfyProgAt = ai.frame;
			}
			if (!gRfyCommit && !rfyFire) {
				rfyFire = rfyHurt;
				for (uint rfyA = 0; (rfyA < rfyAaR.length()) && !rfyFire; ++rfyA) {
					const float rfyAx = rfyP.x - rfyAaX[rfyA];
					const float rfyAz = rfyP.z - rfyAaZ[rfyA];
					rfyFire = (rfyAx * rfyAx + rfyAz * rfyAz) <= (rfyAaR[rfyA] * rfyAaR[rfyA]);
				}
			}
		}
		if ((rfyIxK < 0) || (gBsMode[uint(rfyIxK)] != 3) || (gBsTarget[uint(rfyIxK)] < 0))
			continue;
		// its target: dead when it is gone from our list, its ground is seen empty, or the bomber has stood over it for
		// apex_raid_ghost_s without sight of it
		const uint rfyUx = uint(rfyIxK);
		const int rfyTid = gBsTarget[rfyUx];
		const bool rfyDown = !BsAlive(rfyTid);
		bool rfyDead = rfyDown || (rfyGone.find(rfyTid) >= 0) || (gRfyGhost.find(rfyTid) >= 0);
		if (!rfyDead) {
			const int rfyTl = aiEnemyMgr.GetEnemyUnitLos(rfyTid);
			if ((rfyTl & 1) != 0) {
				gRfyOver[rfyK] = 0.f;
			} else if (rfyP.distance2D(gRfyTpos[rfyK]) <= 700.f) {
				gRfyOver[rfyK] += 2.f;
				if (gRfyOver[rfyK] >= rfyGhostS) {
					rfyDead = true;
					gRfyGhost.insertLast(rfyTid);
				}
			}
		}
		if (rfyDead) {
			if (rfyDown)
				++gBsKills;
			gBsTarget[rfyUx] = -1;
			gRfyOver[rfyK] = 0.f;
			gRfyProgAt = ai.frame;
		}
	}
	// the first under fire commits the whole wave
	if (!gRfyCommit && rfyFire) {
		gRfyCommit = true;
		gRfyCommitAt = ai.frame;
		AiLog(Factory::T() + "apex: raid-commit-fire t=" + ai.teamId + " at=" + int(gRfyS.x) + "," + int(gRfyS.z)
			+ " inside=" + rfyIn + " of=" + rfyN + " s=" + ((ai.frame - gRfyLaunchAt) / SECOND));
	}
	// the wave is let go at its targets once half of it is there, or once the first is under fire, or when the late limit has
	// passed (it must not wait for ever for the rest); once let go it stays so
	if (!gRfyLet && (gRfyCommit || ((rfyIn * 2) >= int(rfyN)) || (ai.frame - gRfyGoAt >= rfyLateF)))
		gRfyLet = true;
	if (!gRfyLet && (rfyIn > 0))
		gRfyProgAt = ai.frame;   // waiting for the rest of the wave is not idleness (rule c)
	// at most 150 bombers are given a target in one tick, those nearest the enemy first (the cut is the distance by which
	// the 150th nearest of those without one is found, in 64 steps of the near radius)
	float rfyCut = 100000.f;
	int rfyPicks = 0;
	if (gRfyLet) {
		array<int> rfyBkt(64, 0);
		int rfyNeed = 0;
		for (uint rfyK = 0; rfyK < rfyN; ++rfyK) {
			if (!rfyNear[rfyK])
				continue;
			const int rfyIxK = rfyIx[rfyK];
			if ((rfyIxK >= 0) && ((gBsMode[uint(rfyIxK)] != 3) || (gBsTarget[uint(rfyIxK)] >= 0)))
				continue;
			int rfyBi = int(rfyDist[rfyK] / rfyNearR * 64.f);
			if (rfyBi > 63)
				rfyBi = 63;
			++rfyBkt[uint(rfyBi)];
			++rfyNeed;
		}
		if (rfyNeed > 150) {
			int rfyAcc = 0;
			for (int rfyB = 0; rfyB < 64; ++rfyB) {
				rfyAcc += rfyBkt[uint(rfyB)];
				if (rfyAcc >= 150) {
					rfyCut = float(rfyB + 1) * rfyNearR / 64.f;
					break;
				}
			}
		}
	}
	// what is on each target now (one sum per target, kept as bombers are given theirs)
	array<float> rfyCover(rfyCId.length(), 0.f);
	for (uint rfyK = 0; rfyK < rfyN; ++rfyK) {
		const int rfyIxK = rfyIx[rfyK];
		if ((rfyIxK < 0) || (gBsMode[uint(rfyIxK)] != 3) || (gBsTarget[uint(rfyIxK)] < 0))
			continue;
		const int rfyCi = rfyCId.find(gBsTarget[uint(rfyIxK)]);
		if (rfyCi >= 0)
			rfyCover[uint(rfyCi)] += gBsAlpha[uint(rfyIxK)];
	}
	// second look: take what 185 has let go, send those still flying in, give those near and without a target theirs
	for (uint rfyK = 0; rfyK < rfyN; ++rfyK) {
		CCircuitUnit@ rfyU = ai.GetTeamUnit(Id(gRfyId[rfyK]));
		if (rfyU is null)
			continue;
		int rfyIxK = rfyIx[rfyK];
		if (rfyIxK < 0) {
			if (NukeStaged(gRfyId[rfyK]) || NukeVolleyHeld(gRfyId[rfyK]) || (gDefendHome && !gRfyCommit))
				continue;
			RfyTake(rfyU, rfyK);
			rfyIxK = int(gBsUnit.length()) - 1;
			rfyIx[rfyK] = rfyIxK;
		}
		const uint rfyUx = uint(rfyIxK);
		if (gBsMode[rfyUx] != 3)
			continue;   // 185's volley hold (mode 2)
		if (gBsTarget[rfyUx] >= 0) {
			// D2: the target stands, so the bomber is left alone; only the order the engine dropped is given again, to the
			// same target, and not before the order is 5 s old
			if ((rfyU.CmdQueueSize() == 0) && (ai.frame - gRfyOrd[rfyK] >= rfyResendF)) {
				gRfyOrd[rfyK] = ai.frame;
				if (rfyU.CmdAttackEnemy(gBsTarget[rfyUx])) {
					++gRfyResent;
					gRfyProgAt = ai.frame;   // back from re-arming, or the order dropped: it is still at it
				} else {
					++gBsRefused;
					gBsTarget[rfyUx] = -1;   // the engine no longer knows it: it counts as dead
				}
			}
			if (gBsTarget[rfyUx] >= 0)
				continue;
		}
		if (!rfyNear[rfyK]) {
			// still flying in (or driven out of the ring with no target): no order for 5 s gets its place again
			if ((rfyU.CmdQueueSize() == 0) && (ai.frame - gRfyOrd[rfyK] >= rfyResendF)) {
				rfyU.CmdMoveTo(gRfyPlace[rfyK]);
				gRfyOrd[rfyK] = ai.frame;
				++gRfyResent;
			}
			continue;
		}
		if (!gRfyLet || (rfyPicks >= 150) || (rfyDist[rfyK] > rfyCut)) {
			// near, waiting for half the wave or the first fire, or for its turn: it keeps its place (given again when the
			// engine dropped the order, so none hangs without one)
			if ((rfyU.CmdQueueSize() == 0) && (ai.frame - gRfyOrd[rfyK] >= rfyResendF)) {
				rfyU.CmdMoveTo(gRfyPlace[rfyK]);
				gRfyOrd[rfyK] = ai.frame;
				++gRfyResent;
			}
			continue;
		}
		const AIFloat3 rfyBp = rfyU.GetPos(ai.frame);
		int rfyPk = -1;
		if (gRfyHad[rfyK]) {   // D2: after a kill, ahead of it within apex_raid_pick_r first, then any within it
			rfyPk = RfyPick(rfyBp, rfyCDef, rfyCVal, rfyCPos, rfyCover, rfyPickR, rfyTie, true);
			if (rfyPk < 0)
				rfyPk = RfyPick(rfyBp, rfyCDef, rfyCVal, rfyCPos, rfyCover, rfyPickR, rfyTie, false);
		}
		if (rfyPk < 0)
			rfyPk = RfyPick(rfyBp, rfyCDef, rfyCVal, rfyCPos, rfyCover, 0.f, rfyTie, false);
		if (rfyPk < 0) {   // nothing in reach of its bombs: it keeps its place
			if ((rfyU.CmdQueueSize() == 0) && (ai.frame - gRfyOrd[rfyK] >= rfyResendF)) {
				rfyU.CmdMoveTo(gRfyPlace[rfyK]);
				gRfyOrd[rfyK] = ai.frame;
				++gRfyResent;
			}
			continue;
		}
		++rfyPicks;
		const uint rfyPc = uint(rfyPk);
		if ((gBsTarget[rfyUx] >= 0) && BsAlive(gBsTarget[rfyUx]))
			++gRfyTurn;   // never: a bomber is only given a target here while it has none
		if (!rfyU.CmdAttackEnemy(rfyCId[rfyPc])) {
			++gBsRefused;
			continue;
		}
		gBsTarget[rfyUx] = rfyCId[rfyPc];
		rfyCover[rfyPc] += gBsAlpha[rfyUx];
		gRfyTpos[rfyK] = rfyCPos[rfyPc];
		gRfyOver[rfyK] = 0.f;
		gRfyOrd[rfyK] = ai.frame;
		gRfyProgAt = ai.frame;
		if (gRfyHad[rfyK]) {
			++gBsReaims;
		} else {
			gRfyHad[rfyK] = true;
			++gRfyAttackedN;
		}
	}
	int rfyOn = 0;
	for (uint rfyK = 0; rfyK < rfyN; ++rfyK) {
		if ((rfyIx[rfyK] >= 0) && (gBsMode[uint(rfyIx[rfyK])] == 3) && (gBsTarget[uint(rfyIx[rfyK])] >= 0))
			++rfyOn;
	}
	gRfyOnN = rfyOn;
	if (ai.frame >= gRfyLogAt) {
		gRfyLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: raid-fly t=" + ai.teamId + " launched=" + gRfyLaunched + " taken=" + gRfyTaken
			+ " resent=" + gRfyResent + " near=" + rfyIn + " on=" + rfyOn + " arrived=" + gRfyArrivedN
			+ " commit=" + (gRfyCommit ? 1 : 0) + " cands=" + rfyCId.length());
		AiLog(Factory::T() + "apex: raid-turn t=" + ai.teamId + " n=" + gRfyTurn);
	}
}

// ---- the end (ReArm) ------------------------------------------------------------------------

// Why the run ends now, or "". have: bombers of the wave still flying.
string RfyEndWhy(int have)
{
	if (!gRfyRun)
		return "";
	if (!RfyOn())
		return "off";
	if (gRfyHome)
		return "home";
	if (have <= 0)
		return "empty";
	const float rfyCr = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	if ((ai.frame - gRfyLaunchAt >= 10 * SECOND) && (gRfyOnN == 0) && (aiEnemyMgr.GetEnemyStructCostAt(gRfyS, rfyCr) <= 1.f))
		return "clear";
	if (ai.frame - gRfyLaunchAt >= int(ai.GetTunable("apex_raid_cap_s", TUNE_RAID_CAP_S)) * SECOND)
		return "cap";   // an unkillable target cannot hold the run: 6 minutes after the launch it ends, tail and all
	if ((gRfyArrivedN > 0)
		&& (ai.frame - gRfyProgAt >= int(ai.GetTunable("apex_bomb_area_idle_s", TUNE_BOMB_AREA_IDLE_S)) * SECOND))
		return "idle";
	if ((gRfyArrivedN == 0) && (ai.frame - gRfyGoAt >= int(ai.GetTunable("apex_raid_late_s", TUNE_RAID_LATE_S)) * SECOND))
		return "late";
	return "";
}

// The run is over: scored (D4) when at least half of those launched arrived, logged either way. The holds are given
// back by RecallWave (RfyReleaseRun).
void RfyFinish(const string& in why)
{
	int rfyLost = gRfyLost;
	for (uint rfyI = 0; rfyI < gRfyId.length(); ++rfyI) {
		if ((ai.GetTeamUnit(Id(gRfyId[rfyI])) is null) && (gRfyGiven.find(gRfyId[rfyI]) < 0))
			++rfyLost;
	}
	const int rfyL = gRfyLaunched;
	const int rfyA = gRfyArrivedN;
	const bool rfyScored = (why != "off") && (why != "home") && (rfyL > 0) && (rfyA * 2 >= rfyL);
	if (rfyScored) {
		float rfyShare = float(rfyLost) / float(rfyL);
		if (rfyShare > 1.f)
			rfyShare = 1.f;
		RfyHist(gRfyKilled / float(rfyA), rfyShare);
		if (gRunDef >= 0)
			ObsRecord(gRunDef, rfyL, (rfyL > rfyLost) ? (rfyL - rfyLost) : 0, gRfyKilled);
	}
	gRunDef = -1;   // the run is settled here, not by SettleStrike
	AiLog(Factory::T() + "apex: raid-end t=" + ai.teamId + " why=" + why + " launched=" + rfyL + " arrived=" + rfyA
		+ " attacked=" + gRfyAttackedN + " lost=" + rfyLost + " dmg=" + int(gRfyKilled) + " scored=" + (rfyScored ? 1 : 0));
	if (!rfyScored)
		AiLog(Factory::T() + "apex: raid-unscored t=" + ai.teamId + " why=" + why + " arrived=" + rfyA + "/" + rfyL);
	AiLog(Factory::T() + "apex: raid-turn t=" + ai.teamId + " n=" + gRfyTurn);
	gWaveArrived = rfyA > 0;
	gRfyAdj = true;
	gRfyAdjHalf = rfyScored;
	gRfyEndWhy = why;
	gRfyRun = false;
}

}  // namespace Air
