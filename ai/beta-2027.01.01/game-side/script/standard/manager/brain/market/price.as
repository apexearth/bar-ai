namespace Market {
//------------------------------------------------------------------------------
// The currency's two live prices.
//------------------------------------------------------------------------------

// LATCHED, NOT CACHED. CCircuitAI::GetTunable freezes a value on first read and
// never re-reads it, so holding it here is the SAME number -- no staleness
// trade. Every one of these sits on the per-candidate path: ValueOf prices each
// def of each want through them, so the string and the keyed lookup were paid
// once per candidate per election. Same latch coverage.as already applies to
// its own two (CwTuneFill).
bool  gPrTuneSet = false;
float gPrSpaceM = 0.f;
float gPrPaybackH = 0.f;
float gPrLockup = 0.f;
bool  gPrLateBuild = false;
float gPrAssistShare = 0.f;
float gPrEResponse = 0.f;
bool  gPrEBillOn = false;
float gPrEHeadroom = 0.f;
float gPrELookahead = 0.f;
bool  gPrERealizeOn = false;
float gPrEWasteWorth = 0.f;
bool  gPrMRealizeOn = false;
float gPrMWasteWorth = 0.f;
bool  gPrWalkForgone = false;
float gVwWalk = 1.f, gVwBuild = 1.f, gVwDisp = 1.f, gVwLate = 1.f, gVwFlow = 1.f, gVwECost = 1.f;
float gVwFeedBank = 0.5f, gVwMcsFrom = 0.35f, gVwMcsSpan = 0.45f, gVwMcsDepth = 0.8f;
void PrTuneFill()
{
	if (gPrTuneSet)
		return;
	gPrTuneSet = true;
	gPrSpaceM = ai.GetTunable("apex_space_m", TUNE_SPACE_M);
	gPrPaybackH = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	gPrLockup = ai.GetTunable("apex_lockup", TUNE_LOCKUP);
	gPrLateBuild = ai.GetTunable("apex_late_build", TUNE_LATE_BUILD) > 0.f;
	gPrAssistShare = ai.GetTunable("apex_assist_share", TUNE_ASSIST_SHARE);
	gPrEResponse = ai.GetTunable("apex_e_response", TUNE_E_RESPONSE);
	gPrEBillOn = ai.GetTunable("apex_e_bill_share", TUNE_E_BILL_SHARE) > 0.f;
	gPrEHeadroom = ai.GetTunable("apex_e_headroom", TUNE_E_HEADROOM);
	gPrELookahead = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	gPrERealizeOn = ai.GetTunable("apex_e_realize", TUNE_E_REALIZE) > 0.f;
	gPrEWasteWorth = ai.GetTunable("apex_e_waste_worth", TUNE_E_WASTE_WORTH);
	gPrMRealizeOn = ai.GetTunable("apex_m_realize", TUNE_M_REALIZE) > 0.f;
	gPrMWasteWorth = ai.GetTunable("apex_m_waste_worth", TUNE_M_WASTE_WORTH);
	gPrWalkForgone = ai.GetTunable("apex_walk_forgone", TUNE_WALK_FORGONE) > 0.f;
	gVwWalk = ai.GetTunable("apex_vw_walk", TUNE_VW_WALK);
	gVwBuild = ai.GetTunable("apex_vw_build", TUNE_VW_BUILD);
	gVwDisp = ai.GetTunable("apex_vw_disp", TUNE_VW_DISP);
	gVwLate = ai.GetTunable("apex_vw_late", TUNE_VW_LATE);
	gVwFlow = ai.GetTunable("apex_vw_flow", TUNE_VW_FLOW);
	gVwECost = ai.GetTunable("apex_vw_ecost", TUNE_VW_ECOST);
	gVwFeedBank = ai.GetTunable("apex_vw_feed_bank", TUNE_VW_FEED_BANK);
	gVwMcsFrom = ai.GetTunable("apex_vw_mcs_from", TUNE_VW_MCS_FROM);
	gVwMcsSpan = ai.GetTunable("apex_vw_mcs_span", TUNE_VW_MCS_SPAN);
	gVwMcsDepth = ai.GetTunable("apex_vw_mcs_depth", TUNE_VW_MCS_DEPTH);
}

float PayH()
{
	PrTuneFill();
	return gPrPaybackH;
}

// The wage of one builder-second: the metal flow each working builder carries.
// A choice that occupies a builder longer forgoes more of this.
float Wage()
{
	const int workers = int(aiBuilderMgr.GetWorkerCount());
	return Eco::MInc() / float(workers < 1 ? 1 : workers);
}

// WHAT A SECOND OF THIS BUILDER'S WALK COSTS. apexearth 2026-09-02, watching
// a commander build one tower at the front, walk 2,600 elmos back to guard a
// mex and 2,600 back to the front: "I'd guess we're not treating walks as
// expensive as they should be treated." Wage is the fleet's average earning
// per hand; a walking builder forgoes its OWN output, which for a 300-BP
// commander is three times a con's. The rate is what this lathe converts
// per second when building the faction's light tower -- the same yardstick
// the wall prices in -- and never below the wage it stood in for.
// The yardstick is metal per BP-second on the light tower, which is constant --
// latched, because SideDef3 is a def lookup BY NAME and this is priced into
// every Want's tCost. Zero until the def table answers, and never latched off
// a miss (the same law as BestConvRatio).
float gWalkTowerM = 0.f;
float gWalkTowerBT = 0.f;

// apex_walk_forgone: a builder-second is its own BP at what one BP-second pulls
// (the 7/80 of Requests::DRAIN that BPCapacity uses), times the share of the
// fleet's capacity the economy can feed -- EPrice's own flow. Income / worker
// count priced every hand's second, the commander's included, near zero in a
// big fleet, and a full bank priced it at income spread over idle hands.
int gBrFrame = -1;
float gBrShare = 1.f;
float BuilderShare()
{
	if (gBrFrame != ai.frame) {
		gBrFrame = ai.frame;
		PrTuneFill();
		const float cap = BPCapacity();
		const float la = (gPrELookahead > 1.f) ? gPrELookahead : 30.f;
		const float feed = Eco::MInc() + Eco::MCur() / la;
		gBrShare = (cap > 0.01f) ? (feed / cap) : 1.f;
		if (gBrShare > 1.f)
			gBrShare = 1.f;
		else if (gBrShare < 0.f)
			gBrShare = 0.f;
	}
	return gBrShare;
}

float BuilderRate(float bp)
{
	return bp * (7.f / 80.f) * BuilderShare();
}

bool WalkForgoneOn()
{
	PrTuneFill();
	return gPrWalkForgone;
}

// The build seconds' rate: this builder's own when the switch is on.
float BuildRateWith(float builderBP, float wage)
{
	return (WalkForgoneOn() && (builderBP > 0.f)) ? BuilderRate(builderBP) : wage;
}

// A wage for a named hand -- the proposers that bill a builder's time without ValueOf.
float WageOf(CCircuitUnit@ unit)
{
	if (!WalkForgoneOn() || (unit is null))
		return Wage();
	const float bp = Catalog::gBuildPower[int(unit.circuitDef.id)];
	return (bp > 0.f) ? BuilderRate(bp) : Wage();
}

float WalkRateWith(float builderBP, float wage)
{
	if (WalkForgoneOn() && (builderBP > 0.f))
		return BuilderRate(builderBP);
	return WalkRateOld(builderBP, wage);
}

// Wage is an engine worker-count query plus two economy reads, and ValueOf
// wanted it twice on one line -- here and again for the build's own seconds.
float WalkRateOld(float builderBP, float wage)
{
	if (builderBP <= 0.f)
		return wage;
	if (gWalkTowerBT <= 1.f) {
		CCircuitDef@ light = SideDef3("armllt", "corllt", "leglht");
		if (light is null)
			return wage;
		const int ld = int(light.id);
		if (!Catalog::ValidId(ld) || (Catalog::gBuildTime[ld] <= 1.f))
			return wage;
		gWalkTowerM = Catalog::gCostM[ld];
		gWalkTowerBT = Catalog::gBuildTime[ld];
	}
	const float own = gWalkTowerM * builderBP / gWalkTowerBT;
	return (own > wage) ? own : wage;
}

float WalkRate(float builderBP)
{
	return WalkRateWith(builderBP, Wage());
}

// A builder's walk to a site, in seconds. Straight-line: no path cost query
// reaches script (CircuitAI's QueryCostMap is unbound), so blocked ground
// reads as free.
float WalkSecTo(CCircuitUnit@ unit, const AIFloat3& in to)
{
	if ((unit is null) || !OnMap(to))
		return 0.f;
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	if (speed <= 1.f)
		return 60.f;
	return unit.GetPos(ai.frame).distance2D(to) / speed;
}

// The floor exchange rate for energy: what a standing E/s is worth in metal
// once the converter that realizes it is paid for.
float gEPriceFloor = -1.f;
int gEFloorAt = 0;
// Smoothed energy-pull growth, E/s per second.
float gEPullPrev = -1.f;
int gEPullPrevAt = 0;
float gEPullGrowth = 0.f;
float gESurplusEma = 0.f;
float gEExcessEma = 0.f;   // the engine's own excess, smoothed like the surplus
float gEDemandPk = 0.f;
void TrackEPull()
{
	if (ai.frame < gEPullPrevAt + 5 * SECOND)
		return;
	const float pull = Eco::EPull();
	if (gEPullPrev >= 0.f) {
		const float dt = float(ai.frame - gEPullPrevAt) / float(SECOND);
		const float g = (pull - gEPullPrev) / ((dt > 1.f) ? dt : 1.f);
		gEPullGrowth = 0.7f * gEPullGrowth + 0.3f * g;
	}
	gEPullPrev = pull;
	gEPullPrevAt = ai.frame;
	// Slow EMA of the E surplus: converters must price the DURABLE surplus,
	// not a spike (a T1 converter outbidding a mex walk, watched -- the
	// third appearance of the temporal-consistency law).
	const float sur = Eco::EInc() - Eco::EPull();
	gESurplusEma = 0.9f * gESurplusEma + 0.1f * ((sur > 0.f) ? sur : 0.f);
	// ...AND WHAT IS ACTUALLY THROWN AWAY. Pull spikes with every build
	// burst, so income - pull read 3-33 E/s while the engine's own excess
	// read 600-1,000 and the bank sat at 80-99% (gate games, 13 min of
	// waste with converters at gain 0.07). The converter prices the larger
	// of the two, both smoothed the same way.
	// ...and what the engine SENT to allies: above the share level our unused
	// energy leaves for a teammate, and excess reads 0.
	const float exc = aiEconomyMgr.energy.excess + aiEconomyMgr.energy.sent;
	gEExcessEma = 0.9f * gEExcessEma + 0.1f * ((exc > 0.f) ? exc : 0.f);
	// REAL DEMAND, WHICH PULL UNDERSTATES. Pull is throttled demand and it
	// also dips to nothing whenever the fleet is between jobs -- read raw, it
	// called a working economy's whole generation wasted one tick and starving
	// the next. Rises instantly, decays slowly, so a lull does not erase what
	// the fleet was drawing a minute ago. Converters are excluded: they are
	// the sink for what nothing else wants, not a consumer to supply.
	const float dem = Eco::EPull() - ConvUseE();
	const float d0 = (dem > 0.f) ? dem : 0.f;
	gEDemandPk = (d0 > gEDemandPk) ? d0 : (0.97f * gEDemandPk + 0.03f * d0);
	gEPullEma = (gEPullEma < 0.f) ? d0 : (0.9f * gEPullEma + 0.1f * d0);
	ErTrackE();
}
// The pull the frames hold over time, converters aside, smoothed like the surplus above.
float gEPullEma = -1.f;
float EPullSmooth()
{
	TrackEPull();
	return (gEPullEma >= 0.f) ? gEPullEma : (Eco::EPull() - ConvUseE());
}

// THE PACE THE GAME LETS EVERY BUILD RUN AT: the scarcer of metal and energy, each supply its income plus what its bank
// pays over the lookahead, against the demand. Every build slows to it, so each draws energy and metal only at that pace:
// metal pulled at five times its supply and energy at twice leaves energy spare, and a generator then buys nothing (his
// 12-16 ruling; solars beside a moho on one hand, converters refused with 621 E/s spilling from a full bank).
int gPaceAt = -1;
float gPaceK = 1.f;
float PaceK()
{
	if (gPaceAt == ai.frame)
		return gPaceK;
	gPaceAt = ai.frame;
	const float lk = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float look = (lk > 1.f) ? lk : 30.f;
	const float supM = SustainedMInc() + ((Eco::MCur() > 0.f) ? Eco::MCur() : 0.f) / look;
	const float supE = Eco::EInc() + ((Eco::ECur() > 0.f) ? Eco::ECur() : 0.f) / look;
	const float dM = Eco::MPull();
	const float dE = EPullSmooth();
	float k = 1.f;
	if ((dM > supM) && (dM > 0.f))
		k = supM / dM;
	if ((dE > supE) && (dE > 0.f) && (supE / dE < k))
		k = supE / dE;
	gPaceK = (k > 0.f) ? k : 0.f;
	return gPaceK;
}
// THE WORK A NEW GENERATOR'S ENERGY SETS FREE: while the frames draw more energy than comes in, every build runs at the
// pace, so energy added raises the pace for all of them until metal is the scarcer, and the metal they draw is then
// spent that much faster. Its own output alone said a generator was worth least exactly while every build stalled for
// it (40 games, minute 10: 379 E/s drawn on 348 made, bank 49%; BARb 540 on 647, 75%)
float PaceLiftM(float addE)
{
	if (addE <= 0.f)
		return 0.f;
	float lift = 0.f;
	const float k0 = PaceK();
	const float dE = EPullSmooth();
	if ((k0 < 1.f) && (dE > 0.f)) {
		const float lk = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
		const float look = (lk > 1.f) ? lk : 30.f;
		const float dM = Eco::MPull();
		// THE LIFT LASTS ONLY AS FAR AS THE METAL INCOME FEEDS IT: the ladder adds it to income for good and carries the
		// bank on its own, so a bank drawn over the lookahead read as a lasting stream (1,000-1,300 metal at minute 2 lifted
		// a solar 0.43 -> 6.53 and an advanced solar 1.71 -> 10.81 past a fully kept extractor, Comet 12-19)
		const float supM = SustainedMInc();
		const float supE = Eco::EInc() + ((Eco::ECur() > 0.f) ? Eco::ECur() : 0.f) / look + addE;
		float k = (supE / dE < 1.f) ? (supE / dE) : 1.f;
		if ((dM > supM) && (dM > 0.f) && (supM / dM < k))
			k = supM / dM;
		lift = (k > k0) ? (k - k0) * MPullSmooth() : 0.f;
	}
	// ...AND THE SPILL IT LETS THE WAITING WORK SPEND: metal thrown from a full bank while the plan owes energy is
	// demand the pull never shows, since nothing starts that the energy cannot feed. Read off the pull alone, a fusion
	// was worth the frames it sped up and nothing for the plants and army the spill would have bought (his 12-16
	// watch: 800 m/s spilled, 570k energy owed, fusions dropped, no gantry)
	const float spill = (SustainedMInc() - Eco::MPull()) * MFullW();
	if ((spill > 0.f) && (gPnOwedE > Eco::ECur()) && (gPnOwedE > 1.f)) {
		const float byE = addE * gPnOwedM / gPnOwedE;
		lift += (byE < spill) ? byE : spill;
	}
	return lift;
}

// The metal twin of the block above. Nothing is excluded from the demand here:
// a converter is a metal SOURCE, not a draw on it.
float gMPullPrev = -1.f;
int gMPullPrevAt = 0;
float gMPullGrowth = 0.f;
float gMDemandPk = 0.f;
float gMFullEma = 0.f;
void TrackMPull()
{
	if (ai.frame < gMPullPrevAt + 5 * SECOND)
		return;
	const float pull = Eco::MPull();
	if (gMPullPrev >= 0.f) {
		const float dt = float(ai.frame - gMPullPrevAt) / float(SECOND);
		const float g = (pull - gMPullPrev) / ((dt > 1.f) ? dt : 1.f);
		gMPullGrowth = 0.7f * gMPullGrowth + 0.3f * g;
	}
	gMPullPrev = pull;
	gMPullPrevAt = ai.frame;
	// Rises instantly, decays slowly -- the same temporal-consistency law the
	// energy side needed: metal pull dips to nothing between jobs.
	const float md0 = (pull > 0.f) ? pull : 0.f;
	gMDemandPk = (md0 > gMDemandPk) ? md0 : (0.97f * gMDemandPk + 0.03f * md0);
	gMFullEma = 0.8f * gMFullEma + 0.2f * (aiEconomyMgr.isMetalFull ? 1.f : 0.f);
	const float msur = Eco::MInc() - pull;
	gMSurplusEma = 0.9f * gMSurplusEma + 0.1f * ((msur > 0.f) ? msur : 0.f);
	gMPullEma = (gMPullEma < 0.f) ? md0 : (0.9f * gMPullEma + 0.1f * md0);
}
float gMPullEma = -1.f;
float MPullSmooth()
{
	TrackMPull();
	return (gMPullEma >= 0.f) ? gMPullEma : Eco::MPull();
}
float gMSurplusEma = 0.f;
float MSurplusSmooth()
{
	TrackMPull();
	return gMSurplusEma;
}

// HOW FULL THE BANK HAS BEEN, not whether it is full this tick (his 10-20: "we have air going
// out to get more mexes when we can't even spend the metal we have"). A bank at the brim read full one sample and
// short the next, the realize share flipped 0.02 <-> 1.00 with it, and the extractor walks were bought on the 1.00
// samples. Over ~25 s; a bank that has sat full also shows the held peak and the spend in flight are stale.
float MFullW() { return gMFullEma; }

int gMFullSince = -1, gMFullAt = -1, gMPushRealOn = -1;
float gMFullTrustVal = 1.f;
float MFullTrust()
{
	if (gMFullAt == ai.frame)
		return gMFullTrustVal;
	gMFullAt = ai.frame;
	if (gMPushRealOn < 0)
		gMPushRealOn = ((ai.GetTunable("apex_mex_push_real", TUNE_MEX_PUSH_REAL) > 0.f) && FieldMexOn()) ? 1 : 0;
	const float st = Eco::MStor();
	if ((st <= 1.f) || (Eco::MCur() < 0.95f * st))
		gMFullSince = -1;
	else if (gMFullSince < 0)
		gMFullSince = ai.frame;
	gMFullTrustVal = 1.f;
	if ((gMPushRealOn > 0) && (gMFullSince >= 0)) {
		const float look = (gPrELookahead > 1.f) ? gPrELookahead : 30.f;
		gMFullTrustVal = look / (look + float(ai.frame - gMFullSince) / float(SECOND));
	}
	return gMFullTrustVal;
}

// A conversion ratio is not a price until a converter stands (apexearth:
// "we have to have a converter for that to even be true"). Per 1 E/s of
// throughput we own 1/cap of a converter, so its metal, its own energy bill
// and its build time amortize against the metal it makes over apex_conv_horizon
// seconds. Solved for P directly because the converter's energy cost is
// denominated in the price being computed:
//
//   P = (eff*cap*H - costM - buildSec*wage) / (cap*H + costE)
//
// Restricted to converters something we own can actually place -- the naive
// max over the catalog anchored the floor on the T2 converter (0.01724) and

// the scavenger units above it from frame zero.
float EPriceFloor()
{
	if ((gEPriceFloor >= 0.f) && (ai.frame < gEFloorAt))
		return gEPriceFloor;
	gEFloorAt = ai.frame + 30 * SECOND;
	const float H = ai.GetTunable("apex_conv_horizon", TUNE_CONV_HORIZON);
	const float h = (H > 1.f) ? H : 600.f;
	const float wage = Wage();
	float bp = EffBP(0.f);
	if (bp < 100.f)
		bp = 100.f;   // frame zero has no fleet; a solo con's order of magnitude
	float best = 0.f;      // among converters we can place
	float bestAny = 0.f;   // fallback: any converter in the catalog
	float bestRaw = 0.f;   // the undiscounted ratio of whichever def wins
	int bestId = 0;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		const float cap = Catalog::gConvCapacity[i];
		if (!Catalog::gAvailable[i] || (Catalog::gConvRatio[i] <= 0.f) || (cap <= 0.f))
			continue;
		const float bs = Catalog::BuildSecondsAt(i, bp);
		const float num = Catalog::gConvRatio[i] * cap * h
				- Catalog::gCostM[i] - bs * wage;
		const float den = cap * h + Catalog::gCostE[i];
		if ((num <= 0.f) || (den <= 0.f))
			continue;
		const float net = num / den;
		if (net > bestAny) {
			bestAny = net;
			if (best <= 0.f) {
				bestRaw = Catalog::gConvRatio[i];
				bestId = i;
			}
		}
		if (CanBuildEver(i) && (net > best)) {
			best = net;
			bestRaw = Catalog::gConvRatio[i];
			bestId = i;
		}
	}
	gEPriceFloor = (best > 0.f) ? best : bestAny;
	if (ai.GetTunable("apex_efloor_diag", TUNE_EFLOOR_DIAG) > 0.f) {
		AiLog("apex: efloor t=" + ai.teamId
			+ " floor=" + formatFloat(gEPriceFloor, "", 0, 5)
			+ " raw=" + formatFloat(bestRaw, "", 0, 5)
			+ " def=" + ((bestId > 0) ? Catalog::Def(bestId).GetName() : "-")
			+ " owned=" + ((best > 0.f) ? 1 : 0)
			+ " bp=" + formatFloat(bp, "", 0, 0)
			+ " wage=" + formatFloat(wage, "", 0, 2)
			+ " eInc=" + formatFloat(Eco::EInc(), "", 0, 0)
			+ " ePull=" + formatFloat(Eco::EPull(), "", 0, 0)
			+ " convUse=" + formatFloat(ConvUseE(), "", 0, 0)
			+ " convCap=" + formatFloat(ConvCapE(), "", 0, 0)
			+ " realize=" + formatFloat(ERealizeShare(20.f, 30.f), "", 0, 2)
			+ " fleetAsk=" + formatFloat(FleetAskE(), "", 0, 0)
			+ " bpCap=" + formatFloat(BPCapacity(), "", 0, 1)
			+ " mInc=" + formatFloat(Eco::MInc(), "", 0, 1)
			+ " mCur=" + formatFloat(Eco::MCur(), "", 0, 0));
	}
	return gEPriceFloor;
}

// What 1 E/s of standing generation is worth in metal/s. MODEL: under stall
// pressure, energy is worth the metal throughput it unlocks (income scales
// with E when E-limited: dM/dE ~ mIncome/eIncome); in surplus it is worth
// only the conversion floor.
float EPrice()
{
	PrTuneFill();
	// GAIN side, anchored on the game's own exchange rate (apexearth
	// 2026-08-23: "you have the metal conversion rates from the buildings
	// currently available, that should be how energy income is priced").
	// A stall multiplies the floor -- but only pull ABOVE income is a
	// stall; the perpetuity premium that let energy outbid mohos forever
	// is gone.
	// Supply is income plus the generation already ORDERED, or the demand
	// side's foresight is one-eyed: measured, a wind priced at 0.50 with the
	// bank full and 359 e/s on the way, and five winds went up in one burst.
	const float eInc = Eco::EInc() + EMakeInFlight();
	// Anticipation (apexearth 2026-08-23: "we need to anticipate our coming
	// lack of energy a little better"): price against where pull is HEADED
	// within the lookahead, not where it is.
	TrackEPull();
	// ...plus what we have ORDERED and are not yet drawing: committed work is
	// invisible to energy.pull, so the price could not rise until the stall
	// had already happened.
	// ...and the lines about to run (ECostSpot already counts them; the gain
	// side did not, so a lab under construction raised the E bill of every
	// build and the worth of no generator).
	float ePull = Eco::EPull() + EDrainAhead() + LineDrainE();
	if (gEPullGrowth > 0.f)
		ePull += gEPullGrowth * gPrELookahead;
	// Supply LEADS demand (apexearth 2026-08-23: "we shouldn't even let
	// ourselves get to the point where we've run out of E"): the target is
	// income at headroom over trending pull, so a standing premium exists
	// while income merely MATCHES pull, and the bank never gets raced.
	ePull *= gPrEHeadroom;
	// ...and never below what the hands we own ask at full speed.
	{
		const float ask = FleetAskE();
		if (ePull < ask)
			ePull = ask;
	}
	float excess = (eInc > 0.01f) ? (ePull / eInc - 1.f) : 2.f;
	if (excess > 2.f)
		excess = 2.f;
	if (excess < 0.f)
		excess = 0.f;
	const float eCur = Eco::ECur();
	const float eStore = Eco::EStor();
	if ((eStore > 1.f) && (eCur < 0.25f * eStore) && (excess < 1.f))
		excess = 1.f;
	// A genuine stall throttles the fleet's whole SPENDING flow -- the
	// at-risk quantity is metal.pull, not the converter trickle (measured:
	// floor-anchored stall pricing left an E-stalled game frozen at 635
	// metal produced in 40 minutes; "we e-stalled and should have made a
	// basic solar").
	const float fl = EPriceFloor();
	// THE DERIVATION, NOT A PREMIUM. Lathes run at the smaller of the two
	// feed shares, so one e/s is worth (the metal flow they would run) /
	// (the energy flow they need): the fleet's spend capacity, not the pull
	// the stall has already throttled, bounded by what income and the bank
	// can feed. excess*pull/income overpriced a deep stall six-fold and
	// bought an advanced solar at 64 e/s.
	float flow = BPCapacity();
	{
		const float look = (gPrELookahead > 1.f) ? gPrELookahead : 30.f;
		const float feed = Eco::MInc() + Eco::MCur() / look;
		if (flow > feed)
			flow = feed;
	}
	const float atRisk = ((eInc > 0.01f) && (excess > 0.f))
			? (flow / (eInc * (1.f + excess))) : 0.f;
	return (atRisk > fl) ? atRisk : fl;
}

// COST side: the premium on SPENDING E exists only above balance -- at
// income == pull nothing is starving, and the E bill is the floor. This is
// the asymmetry that lets advsol/fusion be bought while solar-fed: the same
// balance that makes new E supply valuable makes spending E cheap.
float ECostSpot()
{
	PrTuneFill();
	const float eInc = Eco::EInc() + EMakeInFlight();
	const float ePull = Eco::EPull() + EDrainAhead() + LineDrainE();
	float excess = (eInc > 0.01f) ? (ePull / eInc - 1.f) : 2.f;
	if (excess > 2.f)
		excess = 2.f;
	if (excess < 0.f)
		excess = 0.f;
	const float eCur = Eco::ECur();
	const float eStore = Eco::EStor();
	if ((eStore > 1.f) && (eCur < 0.25f * eStore) && (excess < 1.f))
		excess = 1.f;
	// The same derivation and the same flow as EPrice: spending E throttles
	// the same lathes. Priced off metal INCOME (7 m/s) while the gain side
	// read the fleet's flow (47), a 5,000-E advanced solar billed 167.
	float flow = BPCapacity();
	{
		const float look = (gPrELookahead > 1.f) ? gPrELookahead : 30.f;
		const float feed = Eco::MInc() + Eco::MCur() / look;
		if (flow > feed)
			flow = feed;
	}
	const float unlock = ((eInc > 0.01f) && (excess > 0.f))
			? (flow / (eInc * (1.f + excess))) : 0.f;
	const float fl = EPriceFloor();
	return (unlock > fl) ? unlock : fl;
}

// The E price a build DELIVERING IN buildSec seconds earns: the scarcity
// premium decays toward the floor over the market's own supply-response time
// (about one solar's build). A 7,000-second AFUS priced at today's stall
// premium froze our only T2 con for a whole game (measured, 2026-08-23).
// What spending E during this build actually FORGOES. While the E bank is
// full and income exceeds pull, the spent energy was being wasted -- its
// cost is forgiven outright (apexearth 2026-08-23: "you can forgive cost
// when we have extra of something like energy").
float EPriceCostAt(float buildSec, float costE)
{
	PrTuneFill();
	const float fl = EPriceFloor();
	const float spot = ECostSpot();
	// AN E BILL IS A DRAIN, AND WHAT MAKES IT AFFORDABLE IS INCOME. The
	// build-length decay below knows only how long the build runs, so a 5,000 E
	// advanced solar was charged at ~the conversion floor whatever the economy
	// earned -- and the market bought one while stalled at 100 E/s, where its
	// 63 E/s of draw is most of everything we make (apexearth: "an advanced
	// solar is hardly affordable at 100e/s income. And it costs a lot of energy
	// to make. So income restrictions must apply"). Charge the share of income
	// the build's own drain eats at the scarcity price, the rest at the floor:
	// the same building is cheap at 400 E/s and unaffordable at 100, on income
	// alone. While stalled (apexearth: "it only matters when we're
	// e-stalling") -- and while the build would CAUSE one: its drain is known
	// before the order exists, and if income plus the bank cannot carry it
	// for the whole build it stalls us, so it is billed as if we were.
	float k;
	bool eBill = gPrEBillOn && (costE > 0.f) && (buildSec > 1.f);
	// The bank is not spare while the frames already standing still owe it (the planner's ledger): at the first frame
	// a full 1,000 E bank priced a wind turbine's 175 E at nothing while the lab beside it owed most of the bank, and
	// the commander stalled energy building it (his watch game, 12-13).
	const float bankFree = Eco::ECur() - gPnOwedE;
	if (eBill && !HardEStall()) {
		const float drain = costE / buildSec;
		const float over = (Eco::EPull() - ConvUseE() + ConvKeptE() + EDrainAhead() + drain)
				- Eco::EInc() - EMakeInFlight();
		eBill = (over > 0.f) && (over * buildSec > bankFree);
	}
	// Forgiven only when the build does NOT drain the bank and income also
	// covers the lines about to run. Forgiven on the full bank alone, three
	// 3,200-E nano turrets priced at zero energy in one minute and emptied it.
	// ...and when the surplus itself carries this build's drain, bank full
	// or not: with income 1,700 over a pull of 700 and the bank swinging
	// 76-100%, a one-metal converter was billed 110-160 metal of energy and
	// priced below the overflow it would eat (gate game, 19 min of waste).
	// Energy neither stored nor used has no price.
	if (!eBill) {
		const float spare = Eco::EInc() + EMakeInFlight()
				- Eco::EPull() + ConvUseE() - ConvKeptE() - LineDrainE();
		const float drain = (buildSec > 1.f) ? (costE / buildSec) : costE;
		if ((aiEconomyMgr.isEnergyFull && (spare > 0.f) && (bankFree >= costE)) || (spare >= drain))
			return 0.f;
	}
	if (eBill) {
		const float eInc = Eco::EInc();
		const float drain = costE / buildSec;
		k = (eInc > 0.01f) ? (drain / eInc) : 1.f;
	} else {
		const float resp = gPrEResponse;
		k = ((resp > 1.f) ? resp : 45.f) / ((buildSec > 1.f) ? buildSec : 1.f);
	}
	if (k > 1.f)
		k = 1.f;
	return fl + (spot - fl) * k;
}

// WHAT A NEW E/s WOULD ACTUALLY TURN INTO METAL. Energy nothing spends and
// no converter chews makes no metal at all, so a generator added on top of a
// wasted band is worth nothing until the converter that realizes it stands
// (apexearth: "if we're already overflowing energy we should understand that
// adding more energy will not add the metal value"). Demand is pull MINUS
// what our own converters draw -- a converter is a sink of last resort, not a
// consumer to lead by a headroom factor -- plus the converter fleet's whole
// capacity, which is the part of an overflow that does become metal. The
// share above that line decays to zero, which is what makes the market buy
// the converter first and the next generator after it; it lifts by itself the
// moment capacity or real demand rises, so nothing is forbidden.
float ERealizeShare(float addE, float buildSec)
{
	PrTuneFill();
	if (addE <= 0.f)
		return 1.f;
	if (!gPrERealizeOn)
		return 1.f;
	TrackEPull();
	const bool er = EcoReturnOn();
	float demand = Eco::EPull() - ConvUseE();
	if (demand < gEDemandPk)
		demand = gEDemandPk;
	if (er)
		demand = ErDemandE();
	if (demand < 0.f)
		demand = 0.f;
	// Anticipation, over the build's own delivery time but never further out
	// than the price's own lookahead -- the pull EMA is not a forecast.
	if (gEPullGrowth > 0.f) {
		const float look = gPrELookahead;
		demand += gEPullGrowth * ((buildSec < look) ? buildSec : look);
	}
	// A BANK THAT IS NOT FULL IS A REAL USE. Energy going into storage is not
	// wasted -- it is spent later, and at frame zero it is the only consumer
	// there is. Charged over the same anticipation window as everything else,
	// so it dries up exactly as the bank fills.
	float fill = 0.f;
	{
		const float look = gPrELookahead;
		const float bankRoom = Eco::EStor() - Eco::ECur();
		if ((bankRoom > 0.f) && (look > 1.f))
			fill = bankRoom / look;
	}
	// NO HEADROOM WHILE THE BANK SPILLS, as on the metal side since 10-18 (his 10-30 crowd games: "short on 3k of
	// energy conversion yet we still were making" generators -- ediag-603: a seat at 30,639 e/s income and 23,210 pull
	// with its bank 96% full read real=1.00 for every fusion, the 1.75x lead on pull putting the target over income,
	// and t10 built 85 reactors from minute 15 against 44 advanced converters while it spilled 12,000 e/s). The lead
	// is for growth not yet asked; energy already thrown away says it is not being asked.
	const bool spilling = EnergyPinned() && (Eco::EInc() > Eco::EPull());
	float target = demand * (spilling ? 1.f : gPrEHeadroom)
			+ ConvCapE() + fill;
	// SPENDING IS DEMAND (eco-only): the metal now spilling is spent only by lathe that does not stand yet, and
	// that lathe draws energy. Without it the share read the standing fleet's ask alone, so spending mode bought less
	// energy (minute 10: 1,243 e/s against 1,506) and the turrets that would have spent the spill never ran.
	if (EcoSpendOn()) {
		const float spill = Eco::MInc() - Eco::MPull();
		if (spill > 0.f)
			target += spill * LineEnergyDensity() * (80.f / 7.f);
	}
	// ...and never below the standing fleet's full-speed ask.
	if (!er) {
		const float ask = FleetAskE() + ConvCapE() + fill;
		if (target < ask)
			target = ask;
	}
	// NEVER ZERO. Energy in the wasted band is not worthless -- it is worth the
	// conversion floor as soon as a converter follows, and the floor price
	// already nets that converter's own cost out. What it is missing is the
	// wait, and the chance nothing ever converts it. So the band keeps a share
	// of its value and simply LOSES to the converter that would realize it
	// (apexearth: "we still should care about energy, so not zero - but we want
	// converters to be above the energy want"). Generation is never switched
	// off by an overflow, which is the standing ruling.
	// ...AND THE CONVERTER MUST ACTUALLY BE FOLLOWING. The flat floor kept
	// buying reactors at 62k e/s income with 21k wasted and 27k of converter
	// standing (his seat, minute 28): the band's worth is the share of the
	// waste a converter already ordered will eat, never more than the
	// floor, never quite zero.
	float floorShare = gPrEWasteWorth;
	{
		const float wasteE = Eco::EInc() - Eco::EPull();
		if (wasteE > 1.f) {
			float follow = ConvCapInFlight() / wasteE;
			if (follow > 1.f)
				follow = 1.f;
			floorShare = gPrEWasteWorth * follow;
			if (floorShare < 0.02f)
				floorShare = 0.02f;
		}
	}
	const float room = target - Eco::EInc() - EMakeInFlight();
	float share = (room <= 0.f) ? 0.f
			: ((room < addE) ? (room / addE) : 1.f);
	if (share < floorShare)
		share = floorShare;
	return share;
}

// The metal twin of ERealizeShare: extraction priced by the share of its metal
// we could actually spend. Energy has always had to prove something would
// absorb it and extraction never did, so a mex held full price while the bank
// spilled. Orthogonal to apex_mexup_boost, which still decides extraction
// against energy whenever the metal can be spent at all. The horizon knobs are
// the energy side's on purpose -- a lookahead is a property of the question,
// not of the resource. See docs/tunables.md.
int gMRealLogAt = 0;
// SPENDING IS THE GOAL (his 10-21: "the goal of eco should perhaps be all about metal and energy SPENDING instead of
// income"): the realize shares price income by what will be spent in eco-only games as in real ones.
bool EcoSpendOn() { return EcoOnly(); }

float MRealizeShare(float addM, float buildSec)
{
	PrTuneFill();
	if (addM <= 0.f)
		return 1.f;
	if (!gPrMRealizeOn)
		return 1.f;
	// NO INCOME, NO WASTE. At frame zero the bank is FULL from the starting
	// grant with income and pull both nothing, so the arithmetic below reads
	// "we cannot spend a thing" and discounts the opening mex to the floor --
	// measured, share=0.250 on the first sample of a fresh game. A resource
	// that is not flowing yet cannot be spilling; the peak-held demand covers
	// every later lull on its own.
	if (Eco::MInc() <= 0.f)
		return 1.f;
	TrackMPull();
	const float fullW = MFullW();
	float demand = Eco::MPull();
	if (demand < gMDemandPk)
		demand += (gMDemandPk - demand) * (1.f - fullW);
	if (demand < 0.f)
		demand = 0.f;
	if (gMPullGrowth > 0.f) {
		const float look = gPrELookahead;
		demand += gMPullGrowth * ((buildSec < look) ? buildSec : look);
	}
	// A bank that is not full is a real use, exactly as on the energy side --
	// and at frame zero it is the only consumer there is.
	float fill = 0.f;
	{
		const float look = gPrELookahead;
		const float bankRoom = Eco::MStor() - Eco::MCur();
		if ((bankRoom > 0.f) && (look > 1.f))
			fill = bankRoom / look;
	}
	// The headroom stands for demand the pull hides while the bank is short; with
	// the bank full the pull is the whole spend, and 1.75x of it read a seat
	// spilling 35 m/s as short of metal (his 10-18 2v2: share 1.0 at a full bank).
	// Build power already ordered is spend on its way.
	const float target = demand * (1.f + (gPrEHeadroom - 1.f) * (1.f - fullW))
			+ BpSpendInFlightM() * (1.f - fullW) + fill;
	// NEVER ZERO, for the reason the energy floor is not zero: demand grows, and
	// a spot claimed now is still ours when it does. The band loses the wait,
	// not the metal -- and, as on the energy side, it keeps only the share of the
	// waste that build power already ordered will spend (his 10-18: "the value of
	// another extractor is close to 0 when we're full and can't use the metal").
	float floorShare = gPrMWasteWorth;
	{
		const float wasteM = Eco::MInc() - Eco::MPull();
		if ((fullW > 0.f) && (wasteM > 1.f)) {
			float follow = BpSpendInFlightM() / wasteM;
			if (follow > 1.f)
				follow = 1.f;
			// Orders are spend on its way only while the bank drains; full for minutes, they are not
			// (his 11-10 Full Metal Plate: bank 99% from minute 6, extractors kept 14-35% of their worth).
			follow *= MFullTrust();
			float wasteFloor = gPrMWasteWorth * follow;
			if (wasteFloor < 0.02f)
				wasteFloor = 0.02f;
			floorShare = fullW * wasteFloor + (1.f - fullW) * gPrMWasteWorth;
		}
	}
	const float room = target - Eco::MInc();
	float share = (room <= 0.f) ? 0.f
			: ((room < addM) ? (room / addM) : 1.f);
	if (share < floorShare)
		share = floorShare;
	if (ai.frame >= gMRealLogAt) {
		gMRealLogAt = ai.frame + 30 * SECOND;
		const float mst = Eco::MStor();
		AiLog("apex: mrealize t=" + ai.teamId
			+ " share=" + formatFloat(share, "", 0, 3)
			+ " addM=" + formatFloat(addM, "", 0, 2)
			+ " mInc=" + int(Eco::MInc())
			+ " mPull=" + int(Eco::MPull())
			+ " pk=" + int(gMDemandPk)
			+ " growth=" + formatFloat(gMPullGrowth, "", 0, 2)
			+ " target=" + int(target)
			+ " fullW=" + formatFloat(fullW, "", 0, 2)
			+ " bank%=" + int((mst > 1.f) ? (100.f * Eco::MCur() / mst) : -1.f));
	}
	return share;
}

// HOW MUCH LONGER AN ENERGY-COSTING BUILD REALLY TAKES WHILE ENERGY IS SHORT.
// A lathe gets the share of income its drain is of the pull, so the build
// runs at income/pull speed: a 90-second advanced solar is minutes in a
// stall while a zero-E solar keeps its nine seconds (apexearth, watching:
// "when we're stalling right now then fixing that stalling sooner should
// look much more attractive").
float EStretch(float costE, float buildSec)
{
	if ((costE <= 1.f) || (buildSec <= 1.f))
		return 1.f;
	const float drain = costE / buildSec;
	const float need = Eco::EPull() + EDrainAhead() + drain;
	// In-flight generators are not feed: their output arrives when they
	// finish, and they finish on the same starved surplus. Counted, every
	// crawling frame made the next one price as if it already ran.
	const float have = Eco::EInc()
			+ Eco::ECur() / buildSec;
	if ((have <= 0.01f) || (need <= have))
		return 1.f;
	return need / have;
}

// The metal-work a start postpones by deepening the energy stall: every job runs at have/need, so the extra share
// slowed (stall after minus stall before) times the metal the economy is converting, for the build's own duration.
int gEhOn = -1, gEhN = 0, gEhHit = 0, gEhLogAt = 0;
float gEhSum = 0.f;
float EHoldM(int defId, float buildSec)
{
	if (gEhOn < 0)
		gEhOn = (ai.GetTunable("apex_e_hold", TUNE_E_HOLD) > 0.f) ? 1 : 0;
	const float costE = Catalog::gCostE[defId];
	if ((gEhOn == 0) || (costE <= 1.f) || (buildSec <= 1.f))
		return 0.f;
	++gEhN;
	const float have = Eco::EInc() + Eco::ECur() / buildSec;
	if (have <= 0.01f)
		return 0.f;
	const float before = Eco::EPull() + EDrainAhead();
	const float after = before + costE / buildSec;
	const float sBefore = (before > have) ? (1.f - have / before) : 0.f;
	const float sAfter = (after > have) ? (1.f - have / after) : 0.f;
	float m = 0.f;
	if (sAfter > sBefore) {
		// for as long as the stall holds it: the build itself runs at have/after, so it stands after/have times longer
		m = (sAfter - sBefore) * Eco::MPull() * buildSec * (after / have);
		++gEhHit;
		gEhSum += m;
	}
	if (ai.frame >= gEhLogAt) {
		gEhLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: e-hold t=" + ai.teamId + " priced=" + gEhN + " charged=" + gEhHit
			+ " meanM=" + int((gEhHit > 0) ? gEhSum / float(gEhHit) : 0.f) + " have=" + int(have)
			+ " pull=" + int(before) + " mPull=" + NnF(Eco::MPull(), 1));
		gEhN = 0;
		gEhHit = 0;
		gEhSum = 0.f;
	}
	return m;
}

float EPriceAt(float buildSec)
{
	PrTuneFill();
	const float fl = EPriceFloor();
	const float spot = EPrice();
	const float resp = gPrEResponse;
	float k = ((resp > 1.f) ? resp : 45.f) / ((buildSec > 1.f) ? buildSec : 1.f);
	if (k > 1.f)
		k = 1.f;
	return fl + (spot - fl) * k;
}

//------------------------------------------------------------------------------
// Pricing.
//------------------------------------------------------------------------------

// Builds run at fleet-assisted speed, not the asker's solo lathe:
// Requests::Take folds same-def askers onto a site, so a share of the
// standing fleet shows up. Solo pricing made a 99s advsol lose to fast
// solars for every T1 con forever -- the capability multiplier is real
// (apexearth 2026-08-23). MODEL: the share that assists.
float EffBP(float builderBP)
{
	PrTuneFill();
	const float fleet = BPCapacity() * (80.f / 7.f);   // back to workertime units
	const float share = gPrAssistShare;
	if (fleet <= builderBP)
		return builderBP;
	return builderBP + (fleet - builderBP) * share;
}

// The metal mirror of the E forgiveness: a full, still-filling bank means
// the metal bill forgoes almost nothing (measured: 104k excess while
// fusion #3 lost auctions priced in a currency being wasted). A floor
// keeps relative ordering by cost.
float MCostScale()
{
	const float st = Eco::MStor();
	if ((st <= 1.f) || (Eco::MInc() <= Eco::MPull()))
		return 1.f;
	// A high bank is the integral of underpricing: forgiveness ramps in
	// from HALF-full (watched: 3,700 banked while outnumbered -- "we
	// certainly could afford it").
	// NET OF WHAT IS ALREADY PROMISED. Read raw, the same full bank was handed
	// to every claimant in the same instant and each one discounted itself
	// against metal the others had already spoken for (see Market::MOrderedM).
	float bank = Eco::MCur() - MOrderedM();
	if (bank < 0.f)
		bank = 0.f;
	PrTuneFill();
	const float frac = bank / st;
	if (frac <= gVwMcsFrom)
		return 1.f;
	const float f = (frac - gVwMcsFrom) / ((gVwMcsSpan > 0.01f) ? gVwMcsSpan : 0.01f);
	return 1.f - gVwMcsDepth * ((f > 1.f) ? 1.f : f);
}

// A METAL STALL MAKES METAL DEAR (his 10-12: a commander built a tower through minutes of +3 income against
// 15 of spend -- "15/3 = 5x metal importance"). Spend over income, at full weight on an empty bank and none on
// a full one, net of what is already promised. Builds that make metal never pay it (ValueOf), so they win.
float MStallPremium()
{
	const float inc = Eco::MInc();
	const float pull = Eco::MPull();
	if ((pull <= inc) || (ai.GetTunable("apex_mstall_prem", TUNE_MSTALL_PREM) <= 0.f))
		return 1.f;
	const float st = Eco::MStor();
	float frac = 0.f;
	if (st > 1.f) {
		frac = (Eco::MCur() - MOrderedM()) / st;
		frac = (frac < 0.f) ? 0.f : ((frac > 1.f) ? 1.f : frac);
	}
	const float prem = 1.f + (pull / ((inc > 0.5f) ? inc : 0.5f) - 1.f) * (1.f - frac);
	if ((prem > 1.5f) && (ai.frame >= gMStallLogAt)) {
		gMStallLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: mstall t=" + ai.teamId + " prem=" + formatFloat(prem, "", 0, 2)
			+ " inc=" + formatFloat(inc, "", 0, 1) + " pull=" + formatFloat(pull, "", 0, 1)
			+ " bank=" + formatFloat(frac, "", 0, 2));
	}
	return prem;
}
int gMStallLogAt = 0;


// `lateStart`: whether the walk also delays a STREAM worth `gain` a second
// (an extractor's income, a generator's E). A defence want's gain is the
// demand pull -- a target gap amortised over the exposure window, not a flow
// that starts when the gun stands -- and the site election has already
// priced its walk against that window; charging it again here at the pull
// rate put a line slot's tCost at 600-900 against a mex's 100-300 and priced
// the front out of every draw.
float gPrLastDispS = 0.f, gPrLastDispH = 0.f, gPrLastDur = 0.f, gPrLastShare = 0.f;   // stream and in-flight parts
float gPrLastDisp = 0.f;   // the last ValueOf's terms, for the convprice line
float gPrLastRisk = 0.f;
float gPrLastFlow = 0.f;
float gPrLastWalkC = 0.f;
float gPrLastBuildC = 0.f;
float gPrLastLateC = 0.f;
float gPrLastLockC = 0.f;
float gPrLastHzShare = 1.f;
float ValueOf(int defId, float gain, float walkSec, float builderBP, Want@ w,
		bool lateStart = true, float riskM = 0.f, bool horizonLate = false)
{
	PrTuneFill();
	float buildSec = Catalog::BuildSecondsAt(defId, EffBP(builderBP));
	// METAL FEEDS THE LATHE (apexearth: a fusion started before the mohos
	// runs at quarter feed and takes 4x longer -- "the math is bad"). A
	// build's real duration is floored by what income + the bank can pay:
	// this is what re-orders fusion AFTER the mexups, with no sequencing
	// rule anywhere -- the upgrades finish fast AND raise the feed.
	float displacedM = 0.f;
	gPrLastDispS = 0.f;
	gPrLastDispH = 0.f;
	{
		const float mInc = Eco::MInc();
		const float mBank = Eco::MCur();
		if (mInc > 0.1f) {
			// (An affordability multiplier of (cost+committedDebt)/cost was
			// tried here and REVERTED same day: a debt ledger is not a
			// flow commitment -- three seeds wasted 3.5-8.7k and pushed T2
			// past 20m while metal overflowed, which is proof the income
			// was never actually spoken for. The affordability that works
			// is on the GAIN side: unserved demand divides among the pipes
			// in flight.)
			const float feedSec = (Catalog::gCostM[defId] - mBank * gVwFeedBank) / mInc;
			// WHAT IT POSTPONES, WHETHER OR NOT IT IS FEED-BOUND. This charge
			// used to live entirely inside the feed-bound branch, so a def with
			// a huge BUILDTIME -- an afus above all -- had a buildSec long
			// enough that income always kept up, the gate never fired, and it
			// paid nothing at all for the upgrade stream it delays (apexearth:
			// "AFUS value should have been heavily diminished because of how
			// long it would have taken us to create it"; measured, the same
			// afus priced at t=15319 and t=904 in one game, a 17x swing from an
			// all-or-nothing charge). What actually matters is the share of our
			// income the build consumes across its own duration: at share 1 it
			// eats everything and the old feed-bound formula is recovered
			// exactly, and a cheap quick build charges near nothing.
			{
				const float dur = (buildSec > 1.f) ? buildSec : 1.f;
				float share = Catalog::gCostM[defId] / (mInc * dur);
				if (share > 1.f)
					share = 1.f;
				// The upgrade stream (DisplacedStreamM in want_mex.as).
				// Bounded by the hands that could actually SERVE the stream:
				// gAvailable is not tier-gated, so BestExtract names the moho
				// from frame zero and UpDemand counted a stream no builder we
				// own can perform -- taxing every T1 solar and tower for
				// upgrades nobody could have done.
				// A build that returns more per second than the stream it
				// holds up displaces nothing: the advanced converter at 16 m/s
				// was charged 500-2,200 s of "rest" for the mex upgrades its
				// own metal would fund, and priced below them while 5k E/s
				// was thrown away on a metal-starved map.
				// An extractor is the upgrade stream, so it pays no stream charge -- but it shares income with every
				// job in progress like any build (his 11-05: "never 'oh, I'll just make building that mex take
				// LONGER'"; one seat held 35 live requests against a cap of 7, 75 T2 extractor frames left under 10%).
				const bool isMex = Catalog::gExtractsM[defId] > 0.f;
				if (share > 0.f) {
					// ...and every project in progress (TUNE_INFLIGHT_HOLD, his 10-18: each thing we start
					// slows the ones already started), for the share of this build's metal that free
					// flow cannot pay over its own duration -- what overflows holds nobody up.
					float hold = 0.f;
					float holdPsM = 0.f;
					if (InFlightHoldOn()) {
						float paid = FreeMetalFlow() * dur / ((Catalog::gCostM[defId] > 1.f) ? Catalog::gCostM[defId] : 1.f);
						const float unpaid = 1.f - ((paid < 1.f) ? paid : 1.f);
						// TUNE_INFLIGHT_PS: each job waits min(this cost, its own remaining)/income, as metal is shared
						if (InFlightPsOn()) {
							float cx = Catalog::gCostM[defId];
							if (cx > mInc * dur)
								cx = mInc * dur;
							holdPsM = InFlightHoldM(cx) / mInc * unpaid;
						} else {
							hold = InFlightGainM() * unpaid;
						}
					}
					float held = (isMex ? 0.f : DisplacedStreamM()) + hold - ((gain > 0.f) ? gain : 0.f);
					displacedM = held * dur * share + holdPsM;
					gPrLastDispS = (isMex ? 0.f : DisplacedStreamM()) * dur * share;
					gPrLastDispH = hold * dur * share + holdPsM;
					gPrLastDur = dur;
					gPrLastShare = share;
					if (displacedM < 0.f)
						displacedM = 0.f;
				}
			}
			if (feedSec > buildSec) {
				buildSec = feedSec;
				// A feed-bound build eats the whole income for its duration
				// -- so it CHARGES the upgrade stream it postpones. This is
				// the second half of the fusion-before-mohos math: pricing
				// its own slowness narrowed the race (10.06 vs 12.99,
				// measured); pricing what it displaces ends it. A moho's
				// own displacement is trivial, a fusion's is decisive.
				// Charged for FEED COMPETITORS only: streams whose own
				// builds need this income (mohos, 620m each). Open T1
				// claims are ~50m and happen in parallel on freed hands --
				// charging them here double-counted the same income and
				// priced T2 out of a whole 25-minute game (A/B, seed 5:
				// mex 30 and techStart=-1). The pile-on itself is what
				// FreeMetalFlow kills, on the assist side.
				// Do NOT overwrite the charge computed above. Recomputing it
				// here from UpDemand alone dropped the open-spot term at the
				// feed boundary, so a marginally slower build paid LESS
				// displacement than one just under the line -- a step down
				// exactly where the charge should be rising.
			}
		}
	}
	// A RATE THAT HAS NOT STARTED IS NOT INCOME. gain is metal/s and nothing
	// above asks WHEN that rate begins, so a build delivering nothing for
	// eighteen minutes priced almost like one delivering in thirty-six seconds.
	// tCost charges the builder's seconds at Wage, which for an afus is ~3300
	// against a 9700 metal bill: real, but far too small to separate them.
	//
	// A gain is therefore credited only for the share of apex_payback_h it will
	// actually be collecting. Self-correcting on build power and on income --
	// the same afus lands in 110 seconds at 3000 BP and keeps nearly all its
	// value -- so a rich economy buys one and a poor one does not, with no rule
	// saying so. (The size of that gap is NOT settled: see CHANGES.md; a
	// compounding argument for it was checked and does not hold at fixed build
	// power, where the small-step route is lathe-bound and grows linearly.)
	// "IF I DO THIS, WILL I HAVE ENOUGH ENERGY?" (apex_e_hold; his 11-09). The stretch below is only this build's own
	// wait; a start that pushes the pull past what income and bank feed slows EVERY job by the deepened stall share --
	// the lab first (at +0 vs hard_aggressive our pull ran 179/263/400 over income 144/241/358 at 4/6/8 min while
	// BARb's matched theirs, and our labs made 50-80% of theirs per lab). The metal-work it postpones is its bill.
	// Generators pay it too: an advanced solar costs 5,000 E, more than a nano turret; its gain credits what it makes.
	const float eHoldM = EHoldM(defId, buildSec);
	buildSec *= EStretch(Catalog::gCostE[defId], buildSec);
	w.gain = gain;
	w.buildSec = buildSec;
	w.walkSec = (walkSec > 0.f) ? walkSec : 0.f;
	// The E bill at what it actually forgoes (duration-priced, forgiven in
	// overflow) -- pricing it at the spot spike structurally banned every
	// big-E build (advsol, fusion) exactly when they were wanted.
	// The SPACE bill: ground is finite; footprint is paid per cell. MODEL:
	// a flat metal-per-cell price (apex_space_m) until base-crowding senses
	// price it dynamically. This is what makes dense energy (advsol) beat a
	// field of solars at equal payback.
	// A GENERATOR REPAYS ITS OWN ENERGY BILL, so that bill is priced at the
	// conversion floor, never at the stall premium: priced at the premium an
	// economy short of energy could never afford the thing that makes it
	// and bought T1 solars instead all game (20 solars and 4 advanced ones
	// against their 9 and 13 at minute 8, four 2v2s). The build itself is
	// still stretched by the stall above; that part is physical.
	float ePriceE = (Catalog::gMakeE[defId] > 0.f)
			? EPriceFloor()
			: EPriceCostAt(buildSec, Catalog::gCostE[defId]);
	const bool makesM = (Catalog::gExtractsM[defId] > 0.f) || (Catalog::gConvRatio[defId] > 0.f);
	if (makesM && EcoReturnOn()) {
		const float fl = EPriceFloor();
		if (ePriceE < fl)
			ePriceE = fl;
	}
	w.mCost = Catalog::gCostM[defId] * MCostScale() * (makesM ? 1.f : MStallPremium())			+ Catalog::gCostE[defId] * ePriceE * gVwECost
			+ float(Catalog::gAreaCells[defId])
				* gPrSpaceM
			// one more body for a lagging host to run (upkeep.as; 0 when it keeps up): 860 nano turrets stood in an 8v8
			// at 0.71x. An extractor mostly stands where one stood
			+ ((Catalog::gExtractsM[defId] > 0.f) ? 0.f : gUkPrice);
	const float wageNow = Wage();
	w.walkSlope = WalkRateWith(builderBP, wageNow) * gVwWalk;
	gPrLastWalkC = walkSec * w.walkSlope;
	gPrLastBuildC = buildSec * BuildRateWith(builderBP, wageNow) * gVwBuild;
	w.wfDelta = 0.f;
	if (gPrWalkForgone)
		w.wfDelta = gPrLastWalkC + gPrLastBuildC
				- (walkSec * WalkRateOld(builderBP, wageNow) * gVwWalk + buildSec * wageNow * gVwBuild);
	gPrLastLateC = 0.f;
	gPrLastLockC = 0.f;
	gPrLastHzShare = 1.f;
	w.tCost = gPrLastWalkC + gPrLastBuildC
			+ (displacedM + eHoldM) * gVwDisp
			+ riskM;   // the builder's expected loss on the trip, see TripRisk
	// THE INCOME THE WALK ITSELF FORGOES (apexearth: "the cost in that walk
	// sec is ALSO the amount of metal you'd have lost from all that walk time
	// you'd make as metal income if you had built the closer one"). Wage above
	// charges the BUILDER's idle seconds; this charges the ASSET's late start,
	// which is the far larger number for anything that yields a rate. Scales
	// with the gain, so it decides extractor siting and is noise for a nano --
	// no per-kind distance rule anywhere.
	// The build delays the stream exactly as the walk does: a nine-minute
	// reactor paid one builder's wage for its build and outbid a fusion that
	// would have been producing for eight of those minutes.
	// horizonLate: the stream runs for what is left of the payback horizon, so the delay costs that
	// share of the gain -- gain x seconds in the bill drove a moho 1-2 min out to v=1/walk whatever it paid.
	if (lateStart) {
		const float lateS = walkSec + (gPrLateBuild ? buildSec : 0.f);
		const float payH = PayH();
		if (horizonLate && (payH > 1.f)) {
			gPrLastHzShare = (lateS < payH) ? (1.f - lateS / payH) : 0.f;
			gain *= gPrLastHzShare;
			w.gain = gain;
		} else {
			gPrLastLateC = gain * lateS * gVwLate;
			w.walkSlope += gain * gVwLate;
			w.tCost += gPrLastLateC;
		}
	}
	// THE OPTIONS A LONG BUILD COSTS YOU. apexearth: "during that entire time
	// you're making an AFUS you can afford military better and protect
	// yourself. You're giving yourself options... you can put a little bit
	// extra of a penalty on top of 'time' in these things - that works as the
	// 'lack of options' doing that causes."
	//
	// Metal committed to a frame is metal that cannot answer anything for as
	// long as the frame stands, so the cost is the CAPITAL times the fraction
	// of the horizon it is locked for -- superlinear in duration, because both
	// the amount and the wait grow together. A moho at 640 metal and 47 seconds
	// pays ~17; an afus at 9700 and 1097 pays thousands. Nothing is forbidden:
	// the same afus at high build power is short and pays little.
	{
		const float H = PayH();
		const float k = gPrLockup;
		if ((H > 1.f) && (k > 0.f)) {
			gPrLastLockC = Catalog::gCostM[defId] * (buildSec / H) * k;
			w.tCost += gPrLastLockC;
		}
	}
	// The FLOW bill (apexearth 2026-08-23): this build's E drain is a rate,
	// costE/buildSec, and any part of it that income + the bank cannot fund
	// across the build throttles EVERY lathe (pull 300 on income 50 = 1/6th
	// build speed fleet-wide). The inflicted slowdown is charged here as
	// lost fleet throughput -- arithmetic, not a model.
	float flowM = 0.f;
	if ((Catalog::gCostE[defId] > 1.f) && (buildSec > 1.f)) {
		const float wantDrain = Catalog::gCostE[defId] / buildSec;
		const float projPull = Eco::EPull() + wantDrain;
		const float bankRate = Eco::ECur() / buildSec;
		const float unfunded = projPull - Eco::EInc() - bankRate;
		if ((unfunded > 0.f) && (projPull > 1.f)) {
			flowM = buildSec * Eco::MPull() * (unfunded / projPull) * gVwFlow;
			w.tCost += flowM;
		}
	}
	gPrLastDisp = displacedM;
	gPrLastRisk = riskM;
	gPrLastFlow = flowM;
	w.pcWalk = gPrLastWalkC;
	w.pcBuild = gPrLastBuildC;
	w.pcDisp = displacedM * gVwDisp;
	w.pcLock = gPrLastLockC;
	w.pcFlow = flowM;
	w.pcRisk = riskM;
	w.pcLate = gPrLastLateC;
	w.value = gain / (w.mCost + w.tCost);
	// DOING NOTHING IS AN OPTION (his 11-05: "how much am I delaying the other one? ... Maybe I should do nothing").
	// A start whose delay to the jobs in progress costs more than all it returns over the payback horizon leaves us
	// poorer than not starting. 2v2 vs BARb, 24 pairs (11-06): deleting this cost income at 8 min -6 (t -3.0), at
	// 12 min -15.6 (t -2.0), metal killed -3.5k (t -3.2), though the economy test without an enemy gained.
	{
		const float H = PayH();
		if ((H > 1.f) && (w.pcDisp > 0.f) && (w.pcDisp >= gain * H))
			w.value = 0.f;
	}
	return w.value;
}


}  // namespace Market
