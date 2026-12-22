namespace Market {
int gNextNoSiteLog = 0;
// A T1 tower is one the T1 LINE can build -- gT1Line, not gT1Hand, because
// gT1Hand includes the commander and a levelled commander reaches well above
// its tier. corcomlvl5..10 build cordoom (Bulwark, 3000m), so gT1Hand called it
// a T1 tower and it took the late-T1 discount; the Cerberus, whose builder list
// has no commander, did not. Same tier, 50x apart on a technicality.
// Does this build list hold a tower above T1?
bool HandHasT2Tower(const array<int>@ b)
{
	if (b is null)
		return false;
	for (uint i = 0; i < b.length(); ++i) {
		const int o = b[i];
		if (Catalog::gMobile[o] || !Catalog::gAvailable[o]
			|| (ProtClassOf(o) != PROT_DEF))
			continue;
		if (!T1Tower(o))
			return true;
	}
	return false;
}

// Metal standing in towers a basic hand can build.
float T1TowerStandingM()
{
	float m = 0.f;
	for (uint i = 0; i < gProtDefId[PROT_DEF].length(); ++i) {
		const int d = gProtDefId[PROT_DEF][i];
		if (T1Tower(d))
			m += Catalog::gCostM[d];
	}
	return m;
}

// An owned hand past the T1 line. CeilingConsOwned is not this: with tech 2
// disabled the ceiling IS tier 1, and every T1 hand read as advanced.
bool AdvancedHandOwned()
{
	for (uint c = 1; c < gOwnCount.length(); ++c) {
		if ((gOwnCount[c] > 0) && Catalog::gMobile[int(c)] && Catalog::gBuilder[int(c)]
				&& (int(c) < int(Catalog::gT1Hand.length())) && !Catalog::gT1Hand[int(c)]
				&& ReachesCeiling(int(c)))
			return true;
	}
	return false;
}

bool T1Tower(int d)
{
	const array<int>@ bb = Catalog::gBuiltBy[d];
	for (uint q = 0; q < bb.length(); ++q) {
		const int b = bb[q];
		if ((b < int(Catalog::gT1Line.length())) && Catalog::gT1Line[b])
			return true;
	}
	return false;
}

// apex-patch (local) 207: NO GAUNTLETS OR AGITATORS FROM T1 BUILDERS ONCE THE BOT HAS A T2 BUILDER (his 2026-12-21: "gauntlets
// should not be built once we have access to t2 defenses unless the bot doesn't have any other builders"). 123 orders in one game,
// 95 after the first T2 builder, all from T1 builders, which never take the late-T1 discount below (their own list has no T2 tower)
// and, as the note there says, no multiplier loses an auction of one: so this is a refusal.
// ACCEPTED: a bot whose only T2 builder is a ship or a plane far away still refuses them on land; an ally's T2 builders do not count.
int gT1hCheckAt = -999999;
bool gT1hHas = false;
int gT1hCount = 0;   // orders refused at the chokepoint or the final-site check
int gT1hSkips = 0;   // auction and refill skips
int gT1hLogAt = 0;

// A finished mobile builder of ours whose build list holds a tower above T1, read once per 5 s.
bool T1hBotHasT2Builder()
{
	if (ai.frame - gT1hCheckAt < 5 * SECOND)
		return gT1hHas;
	gT1hCheckAt = ai.frame;
	bool t1hHas = false;
	const array<int>@ t1hOwn = OwnedDefs();
	for (uint t1hI = 0; (t1hI < t1hOwn.length()) && !t1hHas; ++t1hI) {
		const int t1hD = t1hOwn[t1hI];
		if (!Catalog::gMobile[t1hD] || !Catalog::gBuilder[t1hD])
			continue;
		// a commander stays home and does not stand for the bot's T2 hands: a levelled one lists T2 towers
		if (Catalog::Def(t1hD).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		t1hHas = HandHasT2Tower(Catalog::BuildsOf(t1hD));
	}
	gT1hHas = t1hHas;
	return t1hHas;
}

// Is this tower one a hand with these builds may not start now: a T1 tower of apex_t1_heavy_m or more, the hand itself
// cannot build a T2 tower, and the bot has a T2 builder.
bool T1hRefuses(int d, const array<int>@ askerBuilds)
{
	if (ai.GetTunable("apex_t1_heavy_late", TUNE_T1_HEAVY_LATE) <= 0.f)
		return false;
	if (!Catalog::ValidId(d) || Catalog::gMobile[d]
		|| (Catalog::gCostM[d] < ai.GetTunable("apex_t1_heavy_m", TUNE_T1_HEAVY_M))
		|| (ProtClassOf(d) != PROT_DEF) || !T1Tower(d))
		return false;
	if (HandHasT2Tower(askerBuilds))
		return false;
	return T1hBotHasT2Builder();
}

// One refusal counted; one line a minute carries the count since the last.
void T1hNote(int d, CCircuitUnit@ unit, bool order)
{
	if (order)
		++gT1hCount;
	else
		++gT1hSkips;
	if (ai.frame < gT1hLogAt)
		return;
	gT1hLogAt = ai.frame + 60 * SECOND;
	AiLog(Factory::T() + "apex: t1heavy-refused t=" + ai.teamId + " def=" + Catalog::Def(d).GetName()
		+ " by=" + unit.circuitDef.GetName() + " n=" + gT1hCount + " skips=" + gT1hSkips);
	gT1hCount = 0;
	gT1hSkips = 0;
}

// A DEFENCE SLOT HOLDS ONE BUILDING, SO THE QUESTION IS NOT VALUE PER METAL.
//
// apexearth 2026-09-01, watching 15 Gauntlets die to Juggernauts: "Even on
// paper gauntlet isn't that good because you very quickly end up with a single
// building that covers more range and more than triples the DPS (a pulsar!) So
// why build something that so quickly becomes outdated?... idk how to turn that
// into a mathematical result."
//
// This is the turn. Per-metal ranking is correct when you buy QUANTITY; a wall
// slot is a PLACE, and a place holds exactly one gun. Measured, the per-metal
// rule is monotonically decreasing in price -- kill rises 207 -> 445 (2.15x)
// across armllt -> armguard while cost rises 85 -> 1250 (14.7x) -- so it buys
// the cheapest thing on the shelf every time, and the game bore that out: 83
// light towers and 27 beamers against one Pulsar.
//
// The player's rule is DOMINANCE, not efficiency: a Gauntlet reaches 1,220 for
// 105 dps and a Pulsar reaches 1,400 for 1,091, so the Gauntlet is beaten on
// both axes at once and its metal is stranded the moment the better gun is
// affordable.
//
// A PRICE, NOT A REFUSAL: a refused gun is never priced, so neither the draw
// nor a net can learn what it is for. The place holds one gun, so the dominated gun keeps
// the share of the dominator's kill it would put there; what it saves in
// metal is already in ValueOf's denominator.
//
// AFFORDABILITY IS THE WHOLE GUARD. Without it a Pulsar we cannot pay for
// would make every tower obsolete and we would build nothing at all -- so the
// dominating gun must be one this economy can actually buy, which is exactly
// his "once we can afford it we need to build them". Below that, the Gauntlet
// is not outdated, it is what we can have.
// `affordM` is EcoPowerM() x apex_def_afford_s, read once per election by the
// caller: it is the same number for every candidate and every build option.
// A tower's price in metal, its energy at the conversion rate.
float TowerCostEq(int d)
{
	return Catalog::gCostM[d] + Catalog::gCostE[d] * BestConvRatio();
}

float DefObsoleteShare(const array<int>@ b, int d, float affordM)
{
	if (b is null)
		return 1.f;
	const float myR = Catalog::gMaxRange[d];
	const float myK = PfTowerKill(d);
	const float myC = TowerCostEq(d);
	if ((myR <= 0.f) || (myK <= 0.f) || (myC <= 0.f))
		return 1.f;
	float share = 1.f;
	for (uint i = 0; i < b.length(); ++i) {
		const int o = b[i];
		if ((o == d) || Catalog::gMobile[o] || !Catalog::gAvailable[o]
			|| (ProtClassOf(o) != PROT_DEF))
			continue;
		// Energy counts: on metal alone an Epic Pulsar (13,500 m + 450,000 E)
		// read affordable at ~480 m/s and obsoleted the Pulsar.
		if (TowerCostEq(o) > affordM)
			continue;   // cannot have it yet: d is not outdated, it is the answer
		// Beaten on BOTH axes -- reach and killing power. Either alone is a
		// trade-off; both together is obsolescence.
		if (Catalog::gMaxRange[o] < myR)
			continue;
		const float oK = PfTowerKill(o);
		if (oK <= myK)
			continue;
		const float oC = TowerCostEq(o);
		const float s = myK / oK;
		if (s < share)
			share = s;
		if (!T1Tower(d) && (ai.frame >= gNextObsoleteLog)) {
			gNextObsoleteLog = ai.frame + 30 * SECOND;
			AiLog(Factory::T() + "apex: def-obsolete " + Catalog::Def(d).GetName()
				+ " by " + Catalog::Def(o).GetName()
				+ " share=" + formatFloat(s, "", 0, 3)
				+ " kill=" + int(myK) + "/" + int(oK)
				+ " costEq=" + int(myC) + "/" + int(oC) + " afford=" + int(affordM)
				+ " ecoP=" + int(EcoPowerM()));
		}
	}
	return share;
}

// The ground guns our owned advanced hands can build, rebuilt on a clock.
array<int> gAdvGuns;
int gAdvGunsAt = -999999;
int gAdvObsN = 0, gAdvObsAsk = 0, gNextAdvObsLog = 0;
float gAdvObsMin = 1.f;

const array<int>@ AdvGuns()
{
	if (ai.frame < gAdvGunsAt + 10 * SECOND)
		return gAdvGuns;
	gAdvGunsAt = ai.frame;
	gAdvGuns.resize(0);
	for (uint c = 1; c < gOwnCount.length(); ++c) {
		if ((gOwnCount[c] <= 0) || !Catalog::gMobile[int(c)] || !Catalog::gBuilder[int(c)]
				|| (int(c) >= int(Catalog::gT1Hand.length())) || Catalog::gT1Hand[int(c)])
			continue;
		const array<int>@ b = Catalog::gBuildsList[int(c)];
		if (b is null)
			continue;
		for (uint i = 0; i < b.length(); ++i) {
			const int o = b[i];
			if (Catalog::gMobile[o] || !Catalog::gAvailable[o] || (ProtClassOf(o) != PROT_DEF)
					|| T1Tower(o) || (gAdvGuns.find(o) >= 0))
				continue;
			gAdvGuns.insertLast(o);
		}
	}
	return gAdvGuns;
}

float DefTeamObsolete(int d, float affordM)
{
	if (!T1Tower(d))
		return 1.f;
	const array<int>@ adv = AdvGuns();
	if (adv.length() == 0)
		return 1.f;
	++gAdvObsAsk;
	const float s = DefObsoleteShare(adv, d, affordM);
	if (s < 1.f) {
		++gAdvObsN;
		if (s < gAdvObsMin)
			gAdvObsMin = s;
	}
	if (ai.frame >= gNextAdvObsLog) {
		gNextAdvObsLog = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: advobs-stat guns=" + adv.length() + " ask=" + gAdvObsAsk
			+ " cut=" + gAdvObsN + " minShare=" + formatFloat(gAdvObsMin, "", 0, 3)
			+ " afford=" + int(affordM));
	}
	return s;
}

// The same share where a basic hand's tower is picked outside the proposer: refill, the
// base-front and cover hoists, the field crew and the defence role.
int gTobAffAt = -1;
float gTobAff = 0.f;
float TeamObsShare(int d)
{
	if ((d <= 0) || (d > Catalog::gDefCount) || !T1Tower(d)
		|| (ai.GetTunable("apex_def_team_obsolete", TUNE_DEF_TEAM_OBSOLETE) <= 0.f)
		|| (ai.GetTunable("apex_def_dominance", TUNE_DEF_DOMINANCE) <= 0.f))
		return 1.f;
	const array<int>@ adv = AdvGuns();
	if (adv.length() == 0)
		return 1.f;
	if (gTobAffAt != ai.frame) {
		gTobAffAt = ai.frame;
		const float affS = ai.GetTunable("apex_def_afford_s", TUNE_DEF_AFFORD_S);
		gTobAff = EcoPowerM() * ((affS > 1.f) ? affS : 30.f);
	}
	return DefObsoleteShare(adv, d, gTobAff);
}

bool TeamObsCut(Want@ w)
{
	return (w !is null) && (w.kind == WK_PROTECT) && (w.def !is null)
		&& (TeamObsShare(int(w.def.id)) < 1.f);
}

// apex: t1tower-path -- basic towers chosen per decide path a minute, and how
// many of each carried the team-obsolete cut; lent/priced are the hoists that
// sent a cut tower to be priced instead.
array<string> gTobWhy;
array<int> gTobN;
array<int> gTobCutN;
int gTobFieldLent = 0, gTobBfPriced = 0, gTobCovPriced = 0, gTobRefillCut = 0;
int gTobNextLog = 0;
void TobPathNote(const string& in why, Want@ top)
{
	if ((top is null) || (top.kind != WK_PROTECT) || (top.def is null) || !T1Tower(int(top.def.id)))
		return;
	const string k = (top.refill >= 0) ? ("refill/" + why) : why;
	int i = gTobWhy.find(k);
	if (i < 0) {
		gTobWhy.insertLast(k);
		gTobN.insertLast(0);
		gTobCutN.insertLast(0);
		i = int(gTobWhy.length()) - 1;
	}
	++gTobN[i];
	if (TeamObsCut(top))
		++gTobCutN[i];
}

void TobPathLog()
{
	if (ai.frame < gTobNextLog)
		return;
	gTobNextLog = ai.frame + 60 * SECOND;
	string ln = Factory::T() + "apex: t1tower-path t=" + ai.teamId
		+ " fieldLent=" + gTobFieldLent
		+ " bfPriced=" + gTobBfPriced + " covPriced=" + gTobCovPriced
		+ " refillCut=" + gTobRefillCut + " |";
	for (uint i = 0; i < gTobWhy.length(); ++i)
		ln += " " + gTobWhy[i] + "=" + gTobN[i] + "/cut" + gTobCutN[i];
	AiLog(ln);
}

bool gWallEffDiag = false;
int gNextObsoleteLog = 0;

int gNextWaterDefLog = 0;
int gNextWaterPickLog = 0;

Want@ ProposeProtectHalf(CCircuitUnit@ unit, int half)
{
	Want w;
	Want own;
	const double _tPw = Perf::T0();
	if (Gate(GATE_ASSETS, gAssetsM < 1.f))
		return w;
	if ((half == HALF_GROUND) && StrikeHoldsDefence())
		return w;
	// DEFENCE MUST NOT WAIT ON A NANO. This used to require gFarmSet, which
	// only flips when the first nano TURRET finishes -- measured at frame
	// 5718, so no LLT, AA, radar or shield could even be proposed for the
	// first 3.2 minutes, which is exactly when raiders take undefended mexes
	// and solars (apexearth, watched: "we made several solars/mexes which we
	// did not protect with a sentry turret... our llt defense early game is
	// not strong enough"). The farm is only ever a DEFAULT POSITION; the
	// anchor serves before it exists, and PROT_DEF/PROT_RADAR pick their own
	// sites anyway.
	const int ruid = int(unit.circuitDef.id);
	if (int(gNextDefRankOf.length()) <= Catalog::gDefCount)
		gNextDefRankOf.resize(Catalog::gDefCount + 1);
	const bool rankNow = (half == HALF_GROUND)
			&& (ai.frame >= gNextDefRankOf[ruid]);
	// Why is the first defence price MINUTES late? (first defprice measured
	// at 8.8 and 16.2 min in back-to-back games while targets logged from
	// frame 25). One line per half-minute: is this function even reached,
	// and with what candidate list.
	if ((half == HALF_GROUND) && (ai.frame >= gNextProtEnterLog)) {
		gNextProtEnterLog = ai.frame + 30 * SECOND;
		AiLog("apex: prot-enter by=" + unit.circuitDef.GetName()
			+ " builds=" + Catalog::BuildsOf(ruid).length()
			+ " assets=" + int(gAssetsM)
			+ " defsClassed=" + gProtDefId[PROT_DEF].length());
	}
	if (rankNow) {
		gDefRankDef.resize(0);
		gDefRankV.resize(0);
	}
	gWhyDef.resize(0);
	const int uid = int(unit.circuitDef.id);
	if (half == HALF_GROUND) {
		DtReset(uid);
		++gKoElec;
	}
	const array<int>@ builds = Catalog::BuildsOf(uid);
	const float rate = ai.GetTunable("apex_insure_rate", TUNE_INSURE_RATE);
	// The no-turret test (docs/doctrine.md): radar and units are the whole defence.
	const bool defOff = ai.GetTunable("apex_def_off", TUNE_DEF_OFF) > 0.f;
	// (Normalising the TTD discount against the quickest buildable turret --
	// so defence as a category paid nothing and only the ordering inside it
	// moved -- was tried and REVERTED: it raised defence's share of spend but
	// bought MORE of the slow turret, not less. The absolute discount below is
	// what actually moves the mix.)
	AIFloat3 core = gFarmPos;
	if (!gFarmSet) {
		core = Base::gAnchorSet ? Base::gAnchor : Builder::gHomePos;
		if (Gate(GATE_CORE, !OnMap(core)))
			return w;
	}
	// THE CANDIDATE LIST IS THE TEAM'S, NOT THE ASKER'S. Ground defence is
	// ranked over every tower any of our builders can make, so an Agitator is
	// compared against the Cerberus that will actually be built instead of
	// against the two other T1 towers this particular hand happens to own.
	// Every other class stays local: a radar or a jammer is answered by
	// whoever is standing there, and there is no tier argument to lose.
	array<int> cand = builds;
	if (half == HALF_GROUND) {
		const array<int>@ team = TeamDefenceDefs();
		for (uint tq = 0; tq < team.length(); ++tq) {
			bool have = false;
			for (uint bq = 0; bq < cand.length() && !have; ++bq)
				have = (cand[bq] == team[tq]);
			if (!have)
				cand.insertLast(team[tq]);
		}
	}
	// EVERYTHING BELOW THAT DOES NOT DEPEND ON THE CANDIDATE, READ ONCE.
	// Five towers reach the ground branch in a normal election, and each of
	// these re-derived a side-wide aggregate for an answer identical across
	// all five: DefenceValue walks every standing turret, EcoPowerM and
	// ArmyTargetFull the def table, PfCrowd the rim's PF_RAYS wedges.
	const bool isGround = (half == HALF_GROUND);
	const float hUSpeed = Catalog::gSpeed[uid];
	const AIFloat3 hUPos = unit.GetPos(ai.frame);
	float hTrade = 0.f;
	float hMexFloorWave = 0.f;
	float hSiteWave = 0.f;
	float hEnemyPrior = 0.f;
	float hWage = 0.f;
	float hWalkRate = 0.f;
	float hWalkW = 0.f;
	float hUGuardM = 0.f;
	float hHorizS = 0.f;
	float hHorizPay = 0.f;
	float hGap = -1.f;      // unmet defence target, or <0 for "no wall pull"
	bool  hWallUp = false;
	float hRentPerCell = 0.f;
	float hFill = 0.f;
	float hEffBP = 0.f;
	float hTeamPow = 0.f;
	float hTeamPowAll = 0.f;
	float hBehind = 1.f;    // their fielded army over ours, never under 1
	float hAffordM = 0.f;
	float hTtdH = 0.f;
	bool  hDomOn = false;
	bool  hEffOn = false;
	bool  hTeamObs = false;
	float hLineW = 1.f;    // read inside the slot loop, same for every slot
	float hBestEff = -1.f;  // the wall-efficiency benchmark, built on first ask
	if (isGround) {
		hTrade = ai.GetTunable("apex_def_trade", TUNE_DEF_TRADE);
		hMexFloorWave = MexCoverFloorM() * hTrade;
		hSiteWave = ArmyTargetFull()
				* ai.GetTunable("apex_def_prior_share", TUNE_DEF_PRIOR_SHARE)
				* TeamExposure();
		hEnemyPrior = ai.GetTunable("apex_enemy_prior", TUNE_ENEMY_PRIOR);
		hWage = WageOf(unit);
		hWalkRate = WalkRate(Catalog::gBuildPower[uid]);
		hWalkW = ai.GetTunable("apex_def_site_walk", TUNE_DEF_SITE_WALK);
		hUGuardM = (PfKillRef() > 0.f)
				? (Catalog::gSurfT[uid] / PfKillRef()) : 0.f;
		hHorizS = ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S);
		if (hHorizS <= 1.f)
			hHorizS = TUNE_EXPOSED_LOSS_S;
		hHorizPay = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
		if (hHorizPay <= 1.f)
			hHorizPay = 300.f;
		// The land share only: the water share is WaterDefenceGap's, bought
		// by floating guns below.
		const float dHave = DefenceValue() - WaterDefenceHave();
		const float dWant = DefenceTarget() * (1.f - NavyShare());
		if (PlantFramed())   // see the fill: no wall before a base
			hGap = dWant - dHave - DefenceInFlightM();
		hWallUp = WallStands();
		hRentPerCell = hWallUp ? (PfMetalPerCell() * PfCrowd()) : 0.f;
		hFill = TargetFill(dHave, dWant);
		hEffBP = EffBP(Catalog::gBuildPower[uid]);
		const float affS = ai.GetTunable("apex_def_afford_s", TUNE_DEF_AFFORD_S);
		hAffordM = EcoPowerM() * ((affS > 1.f) ? affS : 30.f);
		// Rank against the best tower we could BUY, not the best that exists --
		// see TeamBestTowerPowerAffordable. 0 restores the old behaviour for
		// the A/B; both numbers are printed in `apex: defwhy`.
		hTeamPowAll = TeamBestTowerPower();
		hTeamPow = (ai.GetTunable("apex_def_teampow_afford", TUNE_DEF_TEAMPOW_AFFORD) > 0.f)
				? TeamBestTowerPowerAffordable(hAffordM)
				: hTeamPowAll;
		if (hTeamPow <= 0.f)
			hTeamPow = hTeamPowAll;   // nothing affordable yet: unchanged
		{
			const float ours = Military::TeamArmyCost();
			const float theirs = Military::EnemyArmyCost();
			hBehind = ((ours > 0.f) && (theirs > ours)) ? (theirs / ours) : 1.f;
		}
		hTtdH =ai.GetTunable("apex_def_ttd_h", TUNE_DEF_TTD_H);
		hDomOn = ai.GetTunable("apex_def_dominance", TUNE_DEF_DOMINANCE) > 0.f;
		hEffOn = ai.GetTunable("apex_wall_efficient", TUNE_WALL_EFFICIENT) > 0.f;
		hLineW = ai.GetTunable("apex_wall_line_w", TUNE_WALL_LINE_W);
		hTeamObs = ai.GetTunable("apex_def_team_obsolete", TUNE_DEF_TEAM_OBSOLETE) > 0.f;
	}
	if (isGround) Perf::Add("pw.prep", _tPw);
	const double _tPc = Perf::T0();
	for (uint i = 0; i < cand.length(); ++i) {
		const int d = cand[i];
		// A water-only gun on a land map: the wall pull prices the shortfall, not
		// the kill, so it would win walls it can never defend.
		// A geo gun (cor Cerberus) stands only on a vent: it won the T2 pick and was never placed.
		if (Gate(GATE_AVAIL, !Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| Catalog::gFloater[d] || Catalog::gSub[d] || Catalog::gNeedGeo[d]
			|| ((Catalog::gSurfT[d] <= 0.f) && (Catalog::gWaterT[d] > 0.f) && !MapHasWater())))
			continue;
		const int cls = ProtClassOf(d);
		if (Gate(GATE_CLASS, cls < 0))
			continue;
		if (Gate(GATE_HALF, HalfOfClass(cls) != half))
			continue;
		if (defOff && ((cls == PROT_DEF) || (cls == PROT_AA)))
			continue;
		// apex-patch (local) 207: not a candidate for a T1 hand once the bot has a T2 builder
		if ((cls == PROT_DEF) && T1hRefuses(d, builds)) {
			T1hNote(d, unit, false);
			continue;
		}
		// Recorded HERE, before any gate: a candidate that never reaches the
		// price is exactly the one worth seeing, and a list built at the end
		// cannot show it. -1 means "classed as a turret and then dropped".
		if (rankNow && (cls == PROT_DEF)) {
			gDefRankDef.insertLast(d);
			gDefRankV.insertLast(-1.f);
		}
		float gain = 0.f;
		AIFloat3 at = core;
		if (cls == PROT_DEF) {
			// ONE AUCTION OVER PLACES, not an ordered cascade. Gain is the
			// expected loss this turret would PREVENT: the stake standing in
			// its reach, times how often lethal force arrives there, times
			// the share of the local threat it newly stops.
			//
			// Diminishing returns are arithmetic here rather than a crowding
			// divisor -- once standing cover already exceeds the threat, the
			// next turret prevents nothing and prices itself out. That is
			// also what retired the quiet-rear veto: a rear nothing can
			// reach has no threat, so it buys no towers without being
			// forbidden to.
			const float reach = (Catalog::gMaxRange[d] > 1.f)
					? Catalog::gMaxRange[d] : 500.f;
			const float adds = PfTowerKill(d);
			const bool waterOnly = (Catalog::gSurfT[d] <= 0.f) && (Catalog::gWaterT[d] > 0.f);
			// THE WAVE A POST MUST BEAT IS THE ONE THAT ARRIVES TOGETHER, not
			// the reading at this instant. Under that floor one cheap tower
			// saturates the shortfall -- measured, `short=1.00->0.00` off a
			// single Beamer -- and everything a heavy gun brings past it is
			// discarded by the clip below while its full metal and energy bill
			// is charged, so the auction can only ever buy the cheapest turret
			// in the list. Same symmetric expectation DefenceTarget already
			// floors on, apportioned by the share of our worth standing in
			// this post's reach: near zero early, and it grows with the army.
			DwEnsure(d);
			gDwObs[d] = hDomOn ? DefObsoleteShare(builds, d, hAffordM) : 1.f;
			if (hDomOn && hTeamObs) {
				const float teamObs = DefTeamObsolete(d, hAffordM);
				if (teamObs < gDwObs[d])
					gDwObs[d] = teamObs;
			}
			Gate(GATE_DEF_OBSOLETE, gDwObs[d] < 1.f);
			{ const double _tF = Perf::T0(); DefSiteFill(d, reach, adds, hMexFloorWave, hSiteWave, hEnemyPrior); Perf::Add("pw.fill", _tF); }
			const float kCost = Catalog::gCostM[d]
					+ Catalog::BuildSecondsAt(d, hEffBP) * hWage;
			AIFloat3 bestAt = at;
			float bestGain = 0.f;
			float bestScore = 0.f;
			bool bestIsFront = false;
			bool bestIsRing = false;
			bool bestIsWall = false;
			bool bestIsLine = false;
			bool bestIsKeep = false;
			bool bestIsKnot = false;
			float bestKappa = 1.f;
			float bestSpread = 1.f;   // 131
			float bestFace = 1.f;
			float bestSup = 0.f;
			// THE ASKER'S OWN GUNS ARE TOLERANCE (his ruling: commanders are
			// good early wall makers because they can defend themselves). A
			// negative cached prev is a wall slot the danger gate refused,
			// holding the enemy cost that refused it; this builder may take
			// it if its kill power -- in the same light-tower-metal currency
			// cover uses -- covers the difference. Zero for an unarmed con.
			float wallPullP = 0.f;
			if (hGap > 0.f) {
				// Bounded at one building, for the reason DefSiteFill is:
				// a slot holds one gun, so it answers one gun's worth of
				// the shortfall and no more.
				float gapP = hGap;
				if (gapP > Catalog::gCostM[d])
					gapP = Catalog::gCostM[d];
				if (gapP > 0.f)
					wallPullP = gapP / hHorizS;
			}
			const float rentCells = float((Catalog::gAreaCells[d] > 0)
					? Catalog::gAreaCells[d] : 1);
			const double _tSl = Perf::T0();
			const array<float>@ prevs = gDsPrev[d];
			if (prevs !is null) {
				// The five site arrays are handles into a per-def cache;
				// indexing gDsX[d][si] resolved the outer array on every
				// read of every slot.
				const array<float>@ dsX = gDsX[d];
				const array<float>@ dsZ = gDsZ[d];
				const array<bool>@ dsFront = gDsFront[d];
				const array<bool>@ dsRing = gDsRing[d];
				const array<bool>@ dsWall = gDsWall[d];
				const array<int>@ dsKeep = gDsKeep[d];
				const array<bool>@ dsKnot = gDsKnot[d];
				const array<float>@ dsKappa = gDsKappa[d];
				const array<float>@ dsSpread = gDsSpread[d];   // 131
				const array<float>@ dsFace = gDsFace[d];
				const array<float>@ dsSup = gDsSup[d];
				const bool dsTerms = (dsKnot !is null) && (dsKappa !is null) && (dsFace !is null)
						&& (dsSup !is null) && (dsKnot.length() == prevs.length());
				// BEST FIRST, AND STOP WHEN NOTHING LEFT CAN WIN. A slot scores at most
				// prev x hHorizPay / kCost (standS <= hHorizPay, the bill >= kCost), so the
				// slots are walked by that ceiling and the walk ends below the best found.
				const float ubK = (kCost > 0.f) ? (hHorizPay / kCost) : 1e30f;
				const float negUb = wallPullP * ((hLineW > 1.f) ? hLineW : 1.f) * ubK;
				const array<int>@ ord = DsOrder(d, prevs);
				const array<int>@ negs = gDsNegOf[d];
				uint qi = 0, ni = 0;
				while (true) {
					int pick = -1;
					float ub = 0.f;
					const float posUb = (qi < ord.length()) ? (prevs[uint(ord[qi])] * ubK) : -1.f;
					if ((negs !is null) && (ni < negs.length()) && (negUb >= posUb)) {
						pick = negs[ni++];
						ub = negUb;
					} else if (qi < ord.length()) {
						pick = ord[qi++];
						ub = posUb;
					}
					if ((pick < 0) || (ub <= bestScore))
						break;
					const uint si = uint(pick);
					float prev = prevs[si];
					if (prev < 0.f) {
						if (Gate(GATE_SLOT_MARK,
								(-prev >= Catalog::gCostM[d] + hUGuardM)
								|| (wallPullP <= 0.f)))
							continue;
						prev = wallPullP
								* (WallSlotLine(si) ? hLineW : 1.f);
					}
					if (Gate(GATE_SLOT_DEAD, prev <= 0.f))
						continue;
					const AIFloat3 s = AIFloat3(dsX[si], 0.f, dsZ[si]);
					if (waterOnly && !SailableWaterNear(s, reach))
						continue;
					const float walkRaw = (hUSpeed > 1.f)
							? (hUPos.distance2D(s) / hUSpeed) : 60.f;
					const int kid = ((dsKeep !is null) && (si < dsKeep.length())) ? dsKeep[si] : -1;
					if ((kid >= 0) && KoWrongGun(kid, d, hEffBP, walkRaw, builds))
						continue;
					const float wSec = walkRaw * hWalkW;
					// AN INTERIOR TOWER PAYS FOR ITS GROUND (apexearth:
					// "we fill our bases up with tons of turrets... while
					// they're there we have no room to build a lot of
					// other stuff"). Behind the wall is base interior;
					// when the base is crowded those cells carry the same
					// metal-per-cell price the obsolete-reclaim market
					// puts on ground. Free on the wall, the line and the
					// open flanks -- an empty base charges nothing.
					float rentS = 0.f;
					if (hWallUp && (WallRimDist(s) < 0.f))
						rentS = hRentPerCell * rentCells;
					// WHAT THE POST PREVENTS OVER ITS PAYBACK HORIZON, per
					// metal spent -- the walk shortens the window it stands
					// for and bills the builder's time, nothing more.
					//
					// The horizon is the amortisation window the mex stream
					// is capitalised over (apex_reclaim_amort, 300 s), not
					// the 120 s exposure window and not the 900 s payback
					// horizon. Against 120 s a 72-second walk to the map's
					// choke (3,800 elmos on Aethermoor) left a slot 40% of
					// its worth while a ring slot ten seconds away kept 92%,
					// and no tower ever stood on the choke; against 900 s
					// the walk stopped mattering at all and opening cons
					// walked 1,500 elmos to line slots past the mex they
					// were standing on (guard 4/8 at minute 8, three
					// openings with one tower). At 300 s the choke keeps
					// three quarters and the mex underfoot still wins.
					//
					// It was prev / (kCost + wSec*wage + prev*wSec): the
					// walk charged at the site's own prevention rate. That
					// is 1/(payback + walk), and a pull-priced slot pays
					// back in a second or two, so among wall slots the
					// score reduced to 1/walk and the nearest open slot won
					// whatever it was worth -- the line lost to the rear
					// ring on distance alone until the ring closed.
					float standS = hHorizPay - wSec;
					if (standS < 0.f)
						standS = 0.f;
					const float score = prev * standS
							/ (kCost + rentS + wSec * hWalkRate);
					if (score > bestScore) {
						bestScore = score;
						bestGain = prev;
						bestAt = s;
						bestIsFront = dsFront[si];
						bestIsRing = dsRing[si];
						bestIsWall = dsWall[si];
						bestIsLine = bestIsWall && WallSlotLine(si);
						bestIsKeep = kid >= 0;
						bestIsKnot = dsTerms && dsKnot[si];
						bestKappa = dsTerms ? dsKappa[si] : 1.f;
						bestSpread = 1.f;
						if ((dsSpread !is null) && (si < dsSpread.length()))
							bestSpread = dsSpread[si];
						bestFace = dsTerms ? dsFace[si] : 1.f;
						bestSup = dsTerms ? dsSup[si] : 0.f;
					}
				}
			}
			gDbgLineN = gDsLineN[d];
			// WHY THE BIGGEST GATE IN THE GAME CLOSES. `apex: defwhy` samples
			// only elections a tower WON, so def.nosite -- 8,078 refusals in
			// one game, the largest by far -- has never been looked at. Same
			// shape as defwhy, on the refusal instead of the win.
			if ((bestGain <= 0.f) && (ai.frame >= gNextNoSiteLog)
				&& (ai.GetTunable("apex_nosite_diag", TUNE_NOSITE_DIAG) > 0.f)) {
				gNextNoSiteLog = ai.frame + 10 * SECOND;
				float pMax = 0.f;
				int pNeg = 0;
				const array<float>@ pv = gDsPrev[d];
				if (pv !is null) {
					for (uint pi = 0; pi < pv.length(); ++pi) {
						if (pv[pi] > pMax) pMax = pv[pi];
						if (pv[pi] < 0.f) ++pNeg;
					}
				}
				AiLog(Factory::T() + "apex: nosite " + Catalog::Def(d).GetName()
					+ " sites=" + ((pv !is null) ? pv.length() : 0)
					+ " negative=" + pNeg
					+ " bestPrev=" + formatFloat(pMax, "", 0, 4)
					+ " gap=" + formatFloat(hGap, "", 0, 0)
					+ " wallPull=" + formatFloat(wallPullP, "", 0, 4)
					+ " lineN=" + gDbgLineN);
			}
			if (Gate(GATE_DEF_NOSITE, bestGain <= 0.f))
				continue;
			DwEnsure(d);
			gDwRaw[d] = bestGain;
			gDwTtd[d] = 1.f;
			gDwT1[d] = 1.f;
			gDwEff[d] = 1.f;
			gDwFill[d] = 1.f;
			gDwTeam[d] = 1.f;
			gDwVal[d] = 0.f;
			gDwSite[d] = bestIsKeep ? 4 : (bestIsWall ? 3 : (bestIsFront ? 1
					: (bestIsRing ? 2 : (bestIsKnot ? 5 : 0))));
			gDwKappa[d] = bestKappa;
			gDwSpread[d] = bestSpread;   // 131
			gDwFace[d] = bestFace;
			gDwSup[d] = bestSup;
			gDwWave[d] = gDsWave[d];
			if (bestIsKeep)
				++gKoWonN;
			// SATURATE. Every other major want has a target it reaches and then
			// stops asking; ground defence never had one, so it was bought
			// marginally forever at a value that never decayed -- the hazard it
			// multiplies is floored by a prior scaling with our OWN economy, so
			// turrets simply tracked the economy: 175% of it, against stock's 52%.
			// This is the same shape the AA branch above already uses against
			// AirSeenEver, and the same shape ArmyTarget has always had.
			// TIME TO DEFENCE (apexearth: "we need to build the quicker
			// defenses there on the front line. TTD can be very important").
			// A turret prevents nothing while it is still a nanoframe, so its
			// gain is worth only the share of the threat window it will
			// actually be standing for -- the same temporal-consistency
			// discount ProposePlant applies to a lab's first constructor and
			// EPriceAt applies to energy.
			//
			// Build time barely reached the price before this: it entered only
			// as BuildSecondsAt * Wage, about 116 metal against an Agitator's
			// 1300, so a turret taking seven times as long as a Guard paid
			// about nine percent for the privilege. Measured, 94% of the
			// Agitators we lost died unfinished.
			//
			// The horizon is apex_exposed_loss_s -- the window this AI already
			// uses for "an exposed asset is expected to be lost" -- so a turret
			// that takes as long to build as the thing it guards takes to die
			// is worth half. Reused rather than invented; apex_def_ttd_h
			// separates the two if the front wants sharper pressure than the
			// rear.
			{
				// THE LATHE ALREADY STANDING ON THAT GROUND IS BUILD POWER.
				//
				// apexearth 2026-08-31: "we should like to make even more
				// defenses when we have nanos nearby when we're closer to the
				// enemy." This is that, and it needs no new multiplier: the
				// discount above is the share of the threat window the turret
				// will actually be STANDING for, and a site inside a nano ring
				// finishes in a fraction of the time. Only the asking
				// builder's own BP was counted, so a slot covered by six
				// turrets priced exactly like bare ground.
				//
				// It aims itself at the front, which is why it answers the
				// second half of his sentence too. The discount is
				// ttdH/(ttdH+bSec), so it bites hardest where bSec is largest
				// against the window -- the exposed forward ground where 94%
				// of the Agitators we lost died unfinished. A rear slot whose
				// discount is already near 1 has nothing to gain from it.
				const float bSec = Catalog::BuildSecondsAt(d,
						hEffBP + RingBPAt(bestAt));
				if ((hTtdH > 1.f) && (bSec > 0.f)) {
					gDwTtd[d] = hTtdH / (hTtdH + bSec);
					bestGain *= gDwTtd[d];
				}
			}
			// apexearth 2026-08-30: a Gauntlet-class tower "competes heavily
			// with our transition to T2 and is completely outclassed by the
			// T2 it's expected to be fighting."
			//
			// A REFUSAL, NOT A DISCOUNT -- and the measurement is why. This was
			// a 0.02 multiplier for a day, and Agitators kept appearing.
			// `apex: defwhy` finally showed the reason: `priced=1`,
			// `RUNNERUP none`. Every discount DID apply (xT1late 0.020,
			// xWallEff 0.031, xTeamPow 0.139, driving val to 0.0000) and the
			// Agitator won anyway, because it was the ONLY defence candidate
			// that reached pricing -- the cheaper towers were dropped at
			// site.nostop, their ground already covered, while a 1245-elmo gun
			// still found open ground. No multiplier can lose an auction of
			// one -- so what stops a T1 tower now is the team-wide candidate
			// list plus GATE_DEF_ROUTE, and this term only breaks the tie
			// between two towers that both reached pricing (apexearth, twice,
			// the second time: "We've gone over and proved how they are
			// low-value defense... Fix it with priority").
			// Dominated on reach AND killing power by something we can
			// afford right now: its metal is stranded on arrival.
			// Both refusals below are counted: they hid 320 of 418
			// candidates a game and every defwhy read "RUNNERUP none".
			// ...outclassed by a gun THIS hand can build: a T1 hand filling
			// the shortfall (below) has no better option to be discounted
			// against, and a T2 hand's light tower still is.
			if (T1Tower(d) && HandHasT2Tower(builds)) {
				gDwT1[d] = ai.GetTunable("apex_t1_def_late", TUNE_T1_DEF_LATE);
				bestGain *= gDwT1[d];
			}
			bestGain *= gDwObs[d];
			// A WALL SLOT IS DEMAND FOR A WALL, NOT FOR A BIG GUN. Its gain
			// is the def-INDEPENDENT unmet-target pull, so the only thing
			// separating two towers there is the power scaling further down,
			// which rewards the highest power the builder can make -- and for
			// a T1 hand that is the Agitator. Measured in a watched game: 35
			// of them placed on wall slots at forward fraction -0.40 to -0.64,
			// i.e. BEHIND the base, at gain 0.00 (apexearth: "why the heck is
			// a T1 con making defenses anyways... teal is about to have 7 of
			// them"). On a slot priced by pull rather than by threat, rank by
			// cover per metal -- the currency the rest of this auction uses.
			// ...NOT ON THE LINE. A line slot holds the strongest gun this
			// economy affords -- the dominance rule above has already
			// dropped what a better affordable gun outclasses -- because a
			// line of the cheapest tower per metal is the half-built line
			// he is watching fail ("It needs to be really strong to
			// succeed"). The per-metal ranking stays for the ring.
			// ...and not on a slot carrying the SHORTFALL pull either: that
			// pull asks for the strongest gun the economy affords, and by
			// cover per metal it bought a ring of light towers (his watch).
			if (bestIsWall && !bestIsLine && hEffOn && (wallPullP <= 0.f)
				&& (Catalog::gCostM[d] > 1.f)) {
				const float eff = PfTowerKill(d) / Catalog::gCostM[d];
				// The benchmark is over the ASKER's build list, so it is the
				// same number for every candidate; built on the first ask.
				if (hBestEff < 0.f) {
					hBestEff = 0.f;
					for (uint bq = 0; bq < builds.length(); ++bq) {
						const int bd = builds[bq];
						if (Catalog::gMobile[bd] || !Catalog::gAvailable[bd]
							|| (ProtClassOf(bd) != PROT_DEF)
							|| (Catalog::gCostM[bd] <= 1.f))
						{
							continue;
						}
						const float be = PfTowerKill(bd) / Catalog::gCostM[bd];
						if (be > hBestEff)
							hBestEff = be;
					}
				}
				if ((hBestEff > 0.f) && (eff < hBestEff)) {
					gDwEff[d] = eff / hBestEff;
					bestGain *= gDwEff[d];
				}
				// WHICH TOWER DOES THIS RULE ACTUALLY PICK, AND WHY.
				// apexearth, watching: teal made 15 Gauntlet turrets where five
				// Pulsars would have saved us. The numbers say he is right -- Gauntlet
				// 105 dps for 1,250 metal against Pulsar 1,091 for 3,500, so
				// 3.7x the damage per metal -- and this ranking is what stands
				// between them. One census of every candidate the builder can
				// make, so the term that decides is a fact and not a theory.
				if (!gWallEffDiag) {
					gWallEffDiag = true;
					for (uint bq2 = 0; bq2 < builds.length(); ++bq2) {
						const int bd2 = builds[bq2];
						if (Catalog::gMobile[bd2] || !Catalog::gAvailable[bd2]
							|| (ProtClassOf(bd2) != PROT_DEF)
							|| (Catalog::gCostM[bd2] <= 1.f))
							continue;
						AiLog("apex: wall-eff t=" + ai.teamId
							+ " " + Catalog::Def(bd2).GetName()
							+ " m=" + int(Catalog::gCostM[bd2])
							+ " hp=" + int(Catalog::gHealth[bd2])
							+ " surfDps=" + formatFloat(PfSurfDps(bd2), "", 0, 1)
							+ " kill=" + formatFloat(PfTowerKill(bd2), "", 0, 3)
							+ " eff=" + formatFloat(PfTowerKill(bd2) / Catalog::gCostM[bd2], "", 0, 5));
					}
				}
			}

			gDwFill[d] = hFill;
			gain = bestGain * gDwFill[d];
			if (Gate(GATE_DEF_FILL, gain <= 0.f))
				continue;
			at = bestAt;
			if (ai.frame >= gNextDefPriceLog) {
				gNextDefPriceLog = ai.frame + 30 * SECOND;
				AiLog("apex: defprice t=" + ai.teamId
					+ " gain=" + formatFloat(gain, "", 0, 2)
					+ " stake=" + formatFloat(gDbgStake, "", 0, 0)
					+ " threat=" + formatFloat(gDbgThreat, "", 0, 0)
					+ " cover=" + formatFloat(gDbgCover0, "", 0, 0)
					+ "->" + formatFloat(gDbgCover1, "", 0, 0)
					// How much of the cover at the chosen site is MOBILE. A
					// turret bought because units happened to be standing there
					// is a turret whose reason walks away.
					+ " unitCover=" + formatFloat(Military::UnitCoverAt(bestAt), "", 0, 0)
					+ " short=" + formatFloat(gDbgShort0, "", 0, 2)
					+ "->" + formatFloat(gDbgShort1, "", 0, 2)
					+ " hz=" + formatFloat(gDbgHz, "", 0, 5)
					+ " (hazard=" + formatFloat(gDbgHazard, "", 0, 5)
					+ " siege=" + formatFloat(gDbgSiege, "", 0, 5)
					// Printed whether or not apex_hz_approach is on: the term
					// has to be readable at the site where the decision is
					// actually made, not only at home.
					+ " appr=" + formatFloat(ApproachP(bestAt,
							Military::OurArmyNow() + gDbgCover0), "", 0, 3) + ")"
					+ " | econM=" + formatFloat(gAssetsM - gProtM, "", 0, 0)
					+ " protM=" + formatFloat(gProtM, "", 0, 0)
					+ " army=" + formatFloat(ArmyValue(), "", 0, 0)
					+ " foeSeen=" + formatFloat(Military::EnemyArmyCost(), "", 0, 0)
					+ " | mex=" + OwnMexCount()
					+ " mexFloor=" + int(MexCoverFloorM() * float(OwnMexCount()))
					+ " defHave=" + int(DefenceValue())
					+ " defTarget=" + int(DefenceTarget()));
			}
			Perf::Add("pw.slots", _tSl);
			NoteDefSite(bestIsFront, bestIsRing, bestIsWall, bestIsKnot, bestKappa);
			// Is the chosen post in FRONT of the base or behind it? He reports
			// towers landing behind, which the site list alone cannot show.
			if (ai.frame >= gNextDefFwdLog) {
				gNextDefFwdLog = ai.frame + 30 * SECOND;
				AiLog("apex: defplace " + Catalog::Def(d).GetName()
					+ " walk=" + int(unit.GetPos(ai.frame).distance2D(bestAt))
					+ " mexSite=" + ((SiteIsMex(bestAt)) ? 1 : 0)
					+ " fwd=" + formatFloat(Military::ForwardFraction(bestAt), "", 0, 2)
					+ " anchorFwd=" + formatFloat(Base::gAnchorSet
						? Military::ForwardFraction(Base::gAnchor) : -9.f, "", 0, 2)
					+ " front=" + (bestIsFront ? 1 : 0)
					+ " ring=" + (bestIsRing ? 1 : 0)
					+ " wall=" + (bestIsWall ? 1 : 0)
					+ " line=" + (bestIsLine ? 1 : 0)
					+ " knot=" + (bestIsKnot ? 1 : 0)
					+ " kappa=" + formatFloat(bestKappa, "", 0, 2)
					+ " sup=" + int(bestSup) + "/" + int(gDsWave[d])
					+ " face=" + formatFloat(bestFace, "", 0, 2)
					// Distance to the nearest map wall, and the share of the
					// approach that is real map there. The wall used to PAY.
					+ " edgeD=" + int(EdgeDist(bestAt))
					+ " open=" + formatFloat(Military::OpenFraction(bestAt, 500.f), "", 0, 2)
					+ " rimD=" + int(PfRimDist(bestAt))
					+ " wallD=" + int(WallStands() ? WallRimDist(bestAt) : -9999.f)
					+ " rimR=" + int(PfRimAt(bestAt))
					+ " gain=" + formatFloat(bestGain, "", 0, 2));
			}
		} else {
			const double _tS = Perf::T0();
			const bool sOk = SenseGainOf(unit, d, cls, core, rate, at, gain);
			Perf::Add((cls == PROT_RADAR) ? "sense.radar" : ((cls == PROT_JAM) ? "sense.jam"
					: ((cls == PROT_AA) ? "sense.aa" : "sense.other")), _tS);
			if (!sOk)
				continue;
		}
		// GROUND THE C++ REACH VETO REFUSED IS NOT A SITE. Bought anyway, the
		// executor's probe ring put the want on the base ring far from the
		// line it was priced for, which stayed uncovered, so it won again.
		// A gun is re-sited within its own range by the executor's probe and
		// keeps its worth; it is the unarmed classes whose fallback served
		// nothing.
		if ((cls != PROT_DEF) && Gate(GATE_SITE_BLOCKED, NearBlockedDef(at, d)))
			continue;
		// ROUTE THE WANT TO A HAND THAT CAN FULFIL IT. apexearth 2026-08-27:
		// "if our defence want is for T3 we should *not* be routing it through
		// T1 cons. It should only get to the cons which could potentially
		// fulfill it." The candidate list is this unit's OWN build options, so
		// a T1 con can only ever answer a defence want with a light tower --
		// measured over one game, 187 of 201 defence elections were run by T1
		// constructors and 32 of 36 defence wins were armllt, while the Pulsar
		// reached the ranking 9 times in the whole match. Scaling the T1
		// answer by how far short of the team's best tower it falls stops the
		// budget being spent on light towers before the heavy gun is ever
		// asked for. Continuous, and 1 while nothing better is owned -- early
		// game, and any faction/con that already holds the best option.
		if (cls == PROT_DEF) {
			const float mine = Catalog::Def(d).power;
			const float team = hTeamPow;
			if ((team > 0.f) && (mine > 0.f) && (team > mine)) {
				DwEnsure(d);
				gDwTeam[d] = mine / team;
				gain *= gDwTeam[d];
			} else if ((hBehind > 1.f) && (mine > 0.f) && (TowerCostEq(d) <= hAffordM)) {
				// SERIOUSLY BEHIND, THE BEST GUN (his 2026-10-12: lean into T3 defence, the one saving
				// grace a losing side has): the top tower we can buy is worth as many times more as their
				// army outweighs ours.
				DwEnsure(d);
				gDwTeam[d] = hBehind;
				gain *= hBehind;
			}
			if (Gate(GATE_DEF_TEAM, gain <= 0.f))
				continue;
		}
		if (Gate(GATE_ZERO_GAIN, gain <= 0.f))
			continue;
		Want c;
		const float walkSec = (hUSpeed > 1.f)
				? (hUPos.distance2D(at) / hUSpeed) : 60.f;
		const double _tPv = Perf::T0();
		ValueOf(d, gain, walkSec, Catalog::gBuildPower[uid], c,
				cls != PROT_DEF);
		Perf::Add("pw.value", _tPv);
		if (cls == PROT_AA)
			AansNoteAA(d, gain, c.value, c.mCost + c.tCost);
		if (rankNow && (cls == PROT_DEF) && (gDefRankDef.length() > 0))
			gDefRankV[gDefRankV.length() - 1] = c.value;
		if (cls == PROT_DEF) {
			DwEnsure(d);
			gDwVal[d] = c.value;
			EdDefGainNote(d, gain);
			gWhyDef.insertLast(d);
			if ((half == HALF_GROUND) && unit.circuitDef.CanBuild(Catalog::Def(d)))
				DtNote(uid, d, c.value, at);
		}
		if (c.value > w.value) {
			w = c;
			w.kind = (half == HALF_SENSE) ? WK_SENSE
					: ((half == HALF_AIRDEF) ? WK_AIRDEF : WK_PROTECT);
			@w.def = Catalog::Def(d);
			w.pos = at;
			w.spotId = cls;
		}
		// The best gun THIS hand can place, for the shortfall below.
		if ((cls == PROT_DEF) && (c.value > own.value)
			&& unit.circuitDef.CanBuild(Catalog::Def(d))) {
			own = c;
			own.kind = WK_PROTECT;
			@own.def = Catalog::Def(d);
			own.pos = at;
			own.spotId = cls;
		}
	}
	if (isGround) Perf::Add("pw.cands", _tPc);
	if ((half == HALF_AIRDEF) && (w.def !is null))
		AansNoteWin(int(w.def.id));
	if (rankNow && (gDefRankDef.length() > 0)) {
		gNextDefRankOf[ruid] = ai.frame + 60 * SECOND;
		string r = "";
		for (uint q = 0; q < gDefRankDef.length(); ++q) {
			r += " " + Catalog::Def(gDefRankDef[q]).GetName()
				+ "=" + formatFloat(gDefRankV[q], "", 0, 4)
				+ "/kill" + formatFloat(PfTowerKill(gDefRankDef[q]), "", 0, 1)
				+ "/ok" + formatFloat(PfOverkill(gDefRankDef[q]), "", 0, 2)
				+ "/obs" + formatFloat(gDwObs[gDefRankDef[q]], "", 0, 2);
		}
		// ...and what this builder could offer but never did. A candidate list
		// of two out of a T2 constructor is a filter question, not a price one.
		string dropped = "";
		for (uint q2 = 0; q2 < builds.length(); ++q2) {
			const int dq = builds[q2];
			if (Catalog::gMobile[dq] || (Catalog::gMaxRange[dq] <= 1.f))
				continue;
			if (Catalog::gAvailable[dq] && !Catalog::gFloater[dq]
				&& !Catalog::gSub[dq] && (ProtClassOf(dq) == PROT_DEF))
				continue;
			dropped += " " + Catalog::Def(dq).GetName()
				+ ":avail=" + (Catalog::gAvailable[dq] ? 1 : 0)
				+ ",float=" + (Catalog::gFloater[dq] ? 1 : 0)
				+ ",sub=" + (Catalog::gSub[dq] ? 1 : 0)
				+ ",cls=" + ProtClassOf(dq);
		}
		AiLog(Factory::T() + "apex: defrank by="
			+ unit.circuitDef.GetName() + " n=" + gDefRankDef.length()
			+ " aRef=" + int(PfAlphaRef())
			+ " foeSeen=" + int(ai.GetEnemyMaxMobileCostM())
			+ " ourBest=" + int(OwnedBestMobileCostM()) + r
			+ " | dropped:" + dropped);
	}
	// WHY THIS TOWER AND NOT THE OTHER ONE. Only the Want that actually won
	// this election, decomposed against the def that came second, because a
	// product of a dozen terms cannot be attributed from the product alone.
	// Rate-limited, and the line says how many wins it stands for.
	if ((half == HALF_GROUND) && (w.def !is null) && (w.spotId == PROT_DEF)) {
		++gDefWhyWins;
		if (ai.frame >= gNextDefWhyLog) {
			gNextDefWhyLog = ai.frame + 20 * SECOND;
			const int wd = int(w.def.id);
			DwEnsure(wd);
			int rd = -1;
			for (uint q = 0; q < gWhyDef.length(); ++q) {
				const int cd = gWhyDef[q];
				if (cd == wd)
					continue;
				if ((rd < 0) || (gDwVal[cd] > gDwVal[rd]))
					rd = cd;
			}
			AiLog(Factory::T() + "apex: defwhy by=" + unit.circuitDef.GetName()
				+ " SAMPLE 1of" + gDefWhyWins + "wins"
				+ " priced=" + gWhyDef.length()
				+ " || WIN " + DefWhyTerms(wd)
				+ " || RUNNERUP "
				+ ((rd >= 0) ? DefWhyTerms(rd) : "none"));
			gDefWhyWins = 0;
		}
	}
	// ROUTE, DO NOT SUBSTITUTE. His ruling twice over -- 2026-08-27, "if our
	// defence want is for T3 we should *not* be routing it through T1 cons. It
	// should only get to the cons which could potentially fulfill it", and
	// 2026-08-30, "why are you letting the little guy make the decision?".
	// It was implemented as a discount (xTeamPow) both times, which cannot
	// work: a discount still leaves the inferior tower as the asker's best
	// answer, and it gets spent. So the hand that cannot build what the team
	// decided on proposes NOTHING here and goes and does something else; the
	// want waits for a hand that can fulfil it.
	// THE WATER'S SHARE: a floating gun out from our yard, or from where the
	// yard will stand, until the water share of the defence target is held.
	if (half == HALF_GROUND) {
		const float wGap = WaterDefenceGap();
		if ((NavyShare() > 0.f) && (ai.frame >= gNextWaterDefLog)) {
			gNextWaterDefLog = ai.frame + 30 * SECOND;
			AiLog(Factory::T() + "apex: waterdef-gap t=" + ai.teamId + " "
				+ unit.circuitDef.GetName() + " gap=" + int(wGap)
				+ " defT=" + int(DefenceTarget()) + " best=" + ((w.def !is null) ? w.def.GetName() : "-")
				+ " v=" + formatFloat(w.value * 1000.f, "", 0, 2));
		}
		if (wGap > 0.f) {
			const int uidW = int(unit.circuitDef.id);
			const AIFloat3 hereW = unit.GetPos(ai.frame);
			AIFloat3 anchorW = NearestYard(hereW);
			if (!OnMap(anchorW) && (NavShipyardDef() > 0) && Builder::gHomeSet)
				anchorW = WetPlantSiteFor(Catalog::Def(NavShipyardDef()),
						Builder::gHomePos, uidW, hereW);
			// IN FRONT of the yard, toward them, not behind it (his watch).
			if (OnMap(anchorW)) {
				const AIFloat3 foeW = Front::FoeAnchor();
				if (OnMap(foeW)) {
					const float dxW = foeW.x - anchorW.x;
					const float dzW = foeW.z - anchorW.z;
					const float lW = sqrt(dxW * dxW + dzW * dzW);
					if (lW > 1.f) {
						const AIFloat3 fwdW(anchorW.x + 300.f * dxW / lW, 0.f,
								anchorW.z + 300.f * dzW / lW);
						if (OnMap(fwdW))
							anchorW = fwdW;
					}
				}
			}
			if (OnMap(anchorW)) {
				float horW = ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S);
				if (horW <= 1.f)
					horW = TUNE_EXPOSED_LOSS_S;
				const array<int>@ blW = Catalog::BuildsOf(uidW);
				Want bestW;
				for (uint bi = 0; bi < blW.length(); ++bi) {
					const int dW = blW[bi];
					if (!Catalog::gAvailable[dW] || Catalog::gMobile[dW]
						|| !(Catalog::gFloater[dW] || Catalog::gSub[dW])
						|| (ProtClassOf(dW) != PROT_DEF))
						continue;
					const AIFloat3 aW = WaterGunAnchor(dW, anchorW, hereW);
					if (!OnMap(aW))
						continue;
					const AIFloat3 sW = WetNanoSite(dW, aW, 250.f);
					if (!OnMap(sW) || !ai.CanDefReachAt(Catalog::Def(uidW), hereW,
							sW, Catalog::gBuildDist[uidW]))
						continue;
					const float gapW = (wGap < Catalog::gCostM[dW]) ? wGap : Catalog::gCostM[dW];
					Want cW;
					ValueOf(dW, gapW / horW, WalkSecTo(unit, sW),
							Catalog::gBuildPower[uidW], cW);
					// Its own budget: while the water share is unfilled the
					// best floating gun wins, not the best tower overall --
					// and one that hits UNDER the waterline first: their subs
					// and walking commanders are what kill our water (his
					// watch: Corals and no torpedo launcher).
					// ...unless they field hovers, which a torpedo cannot hit:
					// then the laser tower on the water (his refinement).
					// ...but never before the first torpedo launcher stands:
					// their subs are always the threat to our water.
					// apex-patch (local) 198: ...and before any launcher stands too, until one such gun does (Isthmus 12-20: t6 kept
					// picking a launcher against hover tanks and never bought a gun)
					const bool surfFirst = EnemyHoversSeen() && ((WaterTorpHave() > 0) || (IsbWaterOn() && (WaterSurfHave() == 0)));
					const bool torpW = surfFirst ? (Catalog::gSurfT[dW] > 0.01f)
							: (Catalog::gWaterT[dW] > 0.01f);
					const bool bestTorp = (bestW.def !is null) && (surfFirst
							? (Catalog::gSurfT[int(bestW.def.id)] > 0.01f)
							: (Catalog::gWaterT[int(bestW.def.id)] > 0.01f));
					if ((bestW.def is null) || (torpW && !bestTorp)
						|| ((torpW == bestTorp) && (cW.value > bestW.value))) {
						bestW = cW;
						bestW.kind = WK_PROTECT;
						@bestW.def = Catalog::Def(dW);
						bestW.pos = sW;
						bestW.spotId = PROT_DEF;
					}
				}
				if (bestW.def !is null) {
					w = bestW;
					if (ai.frame >= gNextWaterPickLog) {
						gNextWaterPickLog = ai.frame + 10 * SECOND;
						AiLog(Factory::T() + "apex: waterdef-pick t=" + ai.teamId + " "
							+ unit.circuitDef.GetName() + " -> " + bestW.def.GetName()
							+ " torps=" + WaterTorpHave() + " hovers=" + (EnemyHoversSeen() ? 1 : 0)
							+ " at=" + int(bestW.pos.x) + "," + int(bestW.pos.z));
					}
				}
			}
		}
	}
	// EYES ON THE WATER (his 2026-09-28: "make sure we make our radar"): where
	// our land is cut off, one floating radar/sonar out by our yard.
	if ((half == HALF_SENSE) && (NavyShare() > 0.f)) {
		bool haveWet = false;
		for (uint i = 0; (i < gProtDefId[PROT_RADAR].length()) && !haveWet; ++i) {
			const int rd = gProtDefId[PROT_RADAR][i];
			haveWet = Catalog::gFloater[rd] || Catalog::gSub[rd];
		}
		for (uint i = 0; (i < Requests::gLive.length()) && !haveWet; ++i) {
			IUnitTask@ t = Requests::gLive[i];
			if ((t !is null) && (t.buildDef !is null)
				&& (ProtClassOf(int(t.buildDef.id)) == PROT_RADAR)
				&& Catalog::gFloater[int(t.buildDef.id)])
				haveWet = true;
		}
		if (!haveWet) {
			const int uidR = int(unit.circuitDef.id);
			const AIFloat3 hereR = unit.GetPos(ai.frame);
			AIFloat3 anchorR = NearestYard(hereR);
			if (!OnMap(anchorR) && (NavShipyardDef() > 0) && Builder::gHomeSet)
				anchorR = WetPlantSiteFor(Catalog::Def(NavShipyardDef()),
						Builder::gHomePos, uidR, hereR);
			const array<int>@ blR = Catalog::BuildsOf(uidR);
			for (uint bi = 0; OnMap(anchorR) && (bi < blR.length()); ++bi) {
				const int dR = blR[bi];
				if (!Catalog::gAvailable[dR] || Catalog::gMobile[dR]
					|| !Catalog::gFloater[dR] || (ProtClassOf(dR) != PROT_RADAR))
					continue;
				const AIFloat3 sR = WetNanoSite(dR, anchorR, 400.f);
				if (!OnMap(sR) || !ai.CanDefReachAt(Catalog::Def(uidR), hereR,
						sR, Catalog::gBuildDist[uidR]))
					continue;
				Want cR;
				ValueOf(dR, Catalog::gCostM[dR] / 60.f, WalkSecTo(unit, sR),
						Catalog::gBuildPower[uidR], cR);
				w = cR;
				w.kind = WK_SENSE;
				@w.def = Catalog::Def(dR);
				w.pos = sR;
				w.spotId = PROT_RADAR;
				break;
			}
		}
	}
	if (half == HALF_SENSE)
		JamSightPropose(unit, w);
	if ((half == HALF_GROUND) && !defOff) {
		const double _tRf = Perf::T0();
		Want@ rf = RefillPropose(unit);
		Perf::Add("pw.refill", _tRf);
		if ((rf !is null) && ((w.def is null) || !unit.circuitDef.CanBuild(w.def) || (rf.value > w.value))) {
			RefillNoteOffered();
			if (ai.frame >= gRfOfferLogAt) {
				gRfOfferLogAt = ai.frame + 10 * SECOND;
				AiLog(Factory::T() + "apex: refill-offer t=" + ai.teamId + " def=" + rf.def.GetName()
					+ " v=" + formatFloat(rf.value, "", 0, 2) + " gain=" + formatFloat(rf.gain, "", 0, 3)
					+ " ownV=" + formatFloat(w.value, "", 0, 2) + " at=" + int(rf.pos.x) + "," + int(rf.pos.z));
			}
			return rf;
		}
	}
	if ((w.def !is null) && (half == HALF_GROUND)
		&& !unit.circuitDef.CanBuild(w.def)) {
		// ...UNLESS THE SHORTFALL STANDS. apexearth 2026-09-18: "let the T1
		// cons fill the shortfall with their best gun." The team's gun still
		// waits for a hand that can build it; this hand answers the unmet
		// target with the best it has, and stops when the target is met.
		// ...not the commander: he stays home.
		// ...and bounded at ONE gun of its own kind standing: the fill is
		// the stopgap until the hand that can build the team's gun arrives,
		// not a wall of light towers (25 inside 250 elmos of one base, his
		// watch).
		if ((hGap > 0.f) && (own.def !is null)
			&& !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
			&& (T1TowerStandingM() + DefenceInFlightM() < Catalog::gCostM[int(own.def.id)])) {
			Gate(GATE_DEF_OWN, true);
			return own;
		}
		Gate(GATE_DEF_ROUTE, true);
		Want none;
		return none;
	}
	return w;
}

// NO ROLE VETO HERE, DELIBERATELY. What the rear specialist should build is
// decided by what the want is WORTH to it -- covered ground behind teammates
// prices near nothing, so it loses the auction on arithmetic. apexearth:
// "if want for defence or army is 0 then we should have none. It should
// really be that simple."
Want@ ProposeProtect(CCircuitUnit@ unit)
{
	TargetLog();
	LogDefGates();
	return ProposeProtectHalf(unit, HALF_GROUND);
}

Want@ ProposeSense(CCircuitUnit@ unit)
{
	return ProposeProtectHalf(unit, HALF_SENSE);
}

Want@ ProposeAirDef(CCircuitUnit@ unit)
{
	return ProposeProtectHalf(unit, HALF_AIRDEF);
}


}  // namespace Market
