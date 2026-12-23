namespace Market {
// A fusion priced at v=0.00 because one con's 13-minute solo build was billed its whole gain per second
// (his 10-15 eco seat): energy and converters take the horizon-share pricing mex upgrades use.
int gEcoHzOn = -1;
bool EcoHorizonOn()
{
	if (gEcoHzOn < 0)
		gEcoHzOn = (ai.GetTunable("apex_eco_horizon", TUNE_ECO_HORIZON) > 0.f) ? 1 : 0;
	return gEcoHzOn > 0;
}

// EVERY GENERATOR THIS ASKER PRICED, best value first. The proposer returns one
// rung, and the executor can be refused exactly that rung -- an advanced solar
// is strictly serial, a def at its in-flight cap is "full" -- with nothing to
// fall back on, so the asker ends the election holding nothing. Recorded per
// asker id, because StallWatch dry-runs this for other units.
array<int> gEAlt;
array<float> gEAltV;
int gEAltFor = -1;
int gNextEPickLog = 0;
int gNextEBigLog = 0;

// Wasted e/s beyond what the converters already in flight will eat. Read by
// both proposers: a generator while this is positive buys more of what is
// being thrown away.
float EnergyUnconverted()
{
	const float eWasted = (gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma;
	return eWasted - ConvCapInFlight();
}

// The smallest converter we can build eats this much e/s: the unit of waste
// that is a converter's job rather than noise (the opening's full energy
// bank otherwise reads as waste).
float gConvUnit = -1.f;
float ConverterUnitE()
{
	if (gConvUnit > 0.f)
		return gConvUnit;
	float best = 0.f;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::gAvailable[i] || Catalog::gMobile[i] || (Catalog::gConvCapacity[i] <= 0.f))
			continue;
		if ((best <= 0.f) || (Catalog::gConvCapacity[i] < best))
			best = Catalog::gConvCapacity[i];
	}
	gConvUnit = (best > 0.f) ? best : 70.f;
	return gConvUnit;
}

// Waste a converter is the answer to: at least one converter's own eat.
bool EnergyWasting()
{
	return EnergyUnconverted() >= ConverterUnitE();
}

int gGenHeldLogAt = 0;
// The crew a generator's site would get.
float GenCrewBP(int uid, int d, float nanoLathe)
{
	return Catalog::gBuildPower[uid] * float(Requests::SiteWorkerCap(Catalog::Def(d))) + nanoLathe;
}

Want@ ProposeEnergy(CCircuitUnit@ unit)
{
	Want w;
	const int uid = int(unit.circuitDef.id);
	// NO GENERATOR WHILE ENERGY IS BEING THROWN AWAY (apexearth 2026-09-16,
	// 5,800 e/s income, 2,000 wasted, a fusion elected 41 times: "instead
	// we're making even more energy... very stupid"). Reverses the 09-11
	// "energy always" ruling for exactly this case: the converters are the
	// answer to waste, and a rung priced beside them was drawn anyway.
	// Not a gate on the rungs (tried, measured worse -- commit 28504349):
	// the waste is the converters' price. The instrument stays.
	if (EnergyWasting() && (ai.frame >= gGenHeldLogAt)) {
		gGenHeldLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: gen-wasting t=" + ai.teamId + " unconverted="
			+ int(EnergyUnconverted()) + " e/s");
	}
	{   // apex-patch (local) 239: the first reactor is a floor want, ahead of the ladder
		Want@ rfFw = ReactorFloorWant(unit);
		if (rfFw !is null)
			return rfFw;
	}
	// apex-patch (local) 239: while a reactor of this seat is in flight, no advanced solar is started beside it
	// ACCEPTED: slower energy ramp for 1-2 min while the reactor builds; off in a hard stall; wind/solar/tidal untouched
	const bool rfSkipAdv = ReactorFloorOn() && !HardEStall() && (ReactorPending() > 0);
	const double _tPre = Perf::T0();
	const AIFloat3 eSite = EcoSiteFor(unit);
	gEAlt.resize(0);
	gEAltV.resize(0);
	gEAltFor = int(unit.id);
	const array<int>@ builds = Catalog::BuildsOf(uid);
	// Stalled: a generator whose energy bill our income cannot pay within its
	// own build is held back (a 5,000-E advanced solar at 57 e/s folded the
	// fleet onto it for minutes); a wind turbine's 175 E is paid in seconds.
	const bool stalled = HardEStall();
	// NOTHING IN THIS BLOCK VARIES WITH THE RUNG. Every one of them was re-asked
	// for each generator in the ladder: two of them walk the def table, one
	// walks every standing turret, and the tunables build a string and hit a map.
	const float genBP = EffBP(Catalog::gBuildPower[uid]);
	const float genRatio = BestConvRatio();
	const float genPower = EcoPowerM();
	const float genGrowK = ai.GetTunable("apex_energy_growth", TUNE_ENERGY_GROWTH);
	const bool  genSurvOn = ai.GetTunable("apex_eco_survival", TUNE_ECO_SURVIVAL) > 0.f;
	// ...but not while metal is wasted (his 10-21: attack metal excess): energy per metal ranks generators by a
	// currency we are throwing away, and the cost side already forgives the metal. Standing down there, eco +0
	// air-first, seeds 251-254: minute 20 +15% (se 6%), mean income +16% (4/4), energy at 14 +32%.
	const bool  genInferiorOn = !MetalWasting();
	const float genBestEPerM = genInferiorOn ? OwnedBestEPerM() : 0.f;
	// SpaceRentM is perCell x cells x k, so one cell's worth answers every
	// footprint -- it walked the whole defence field per rung for the same number.
	const float genRentCell = SpaceRentM(eSite, 1);
	const bool  genDiag = (ai.GetTunable("apex_efloor_diag", TUNE_EFLOOR_DIAG) > 0.f) || gWtRunning;
	// ROOM IS LOCAL (protect_field.as on PfCrowd: the base-wide fill FALLS as
	// the base grows, 0.024 in a full base against 0.15 at the site). The
	// ground a reactor competes for is the ground around where it would stand.
	const float genCrowdCell = PfCrowdAt(eSite, 400.f) * PfMetalPerCell()
			* ai.GetTunable("apex_room_worth", TUNE_ROOM_WORTH);
	// A STALL IS ENDED BY WHAT ARRIVES SOONEST, not by the best rate of return:
	// the growth premium scales with a generator's size, so an afus out-valued
	// a fusion 4:1 while taking four times as long to close the same deficit
	// (apexearth 2026-09-08: "too early btw, fusion would have been smarter").
	const float stallDef = HardEStall() ? EnergyDeficitNowE() : 0.f;
	float bestClose = 0.f;
	const bool etaOn = EtaOn();
	const float etaP = EcoPowerM();
	// ...AND THE SAME ERROR IS LIVE ONE RUNG HIGHER, outside the stall: the
	// growth premium below is linear in a generator's output and so is its
	// cost, so value rises with size and the biggest reactor on the list wins
	// for being big. Charged instead on the share of the plan's own horizon
	// the generator would be paying over (docs/tunables.md TUNE_ENERGY_GROWTH_ARRIVE).
	const bool genArriveOn = ai.GetTunable("apex_energy_growth_arrive",
			TUNE_ENERGY_GROWTH_ARRIVE) > 0.f;
	// One number for every rung; the ETA arm below asked the turret grid for it
	// once per generator.
	const float genNanoBP = (genArriveOn || etaOn) ? NanoLatheReaching(eSite) : 0.f;
	// Seconds to the target following the ladder AS IT STANDS: the window new
	// income has to compound in before the plan is over.
	const float genHorizonS = genArriveOn ? EtaWith(0, 0.f, 0.f, false) : 0.f;
	string bigLine = "";
	int etaD = -1;
	float etaS = 0.f;
	Want etaW;
	AIFloat3 etaSite = eSite;
	Perf::Add("en.pre", _tPre);
	const bool eSeaOn = SeaBatchOn();   // apex-patch (local) 262: underwater generators are admitted on a water map
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || (Catalog::gSub[d] && !eSeaOn))   // apex-patch (local) 262
			continue;
		if (Catalog::gMakeE[d] <= 1.f)
			continue;
		if (rfSkipAdv && !BigEcoDef(d) && (Catalog::gCostM[d] >= 250.f) && !Catalog::gNeedGeo[d])
			continue;   // apex-patch (local) 239: the advanced solar waits for the reactor
		// A floater is priced at water this hand can build from, and placed
		// there (execute.as) -- never at the land farm (the armfmkr churn).
		AIFloat3 site = eSite;
		if (Catalog::gFloater[d] || Catalog::gSub[d]) {   // apex-patch (local) 262: a sub generator is sited by the same wet rule
			if (!MapHasWater())
				continue;
			const AIFloat3 hereE = unit.GetPos(ai.frame);
			AIFloat3 anchorE = NearestYard(hereE);
			if (!OnMap(anchorE))
				anchorE = Builder::gHomeSet ? Builder::gHomePos : eSite;
			site = WetNanoSite(d, anchorE, 600.f);
			if (!OnMap(site) || !ai.CanDefReachAt(Catalog::Def(uid), hereE, site,
					Catalog::gBuildDist[uid]))
				continue;
		}
		// NEVER BUILD WHAT WE WOULD EAT: a rung the per-cell dwarf test
		// already marks edible is obsolete ON ARRIVAL (his "we should never
		// want to create obsolete buildings" -- the reclaim-rebuild loop was
		// this ladder re-placing the wind the reclaim side had just eaten).
		// The hard-stall basic solar keeps its "full stop" ruling.
		// ...EXCEPT WHILE ENERGY IS SHORT: the dwarf law made the advanced
		// solar obsolete the moment a fusion-capable hand existed, so a stall
		// at 1,300 E/s was answered with a ten-minute fusion by the T2 hands
		// and basic solars by the T1 ones, and nothing in between (his Comet
		// 1v1: 27 basic solars, 10 advanced, one fusion, the enemy at 250
		// m/s). A deficit is closed by what ARRIVES soonest; the ETA pick
		// below chooses among all rungs while it lasts.
		// ...AND NOT A VETO ON THE ETA (his 10-25: "the fix is to refine the logic, probably in the eta algorithm
		// portion"): obsolete only bars the market's pick; the ETA ladder still prices the rung on its real time
		// to the target. With the pack, minute-20 metal 503 -> 709 over ETA reach alone.
		const bool obsolete = GenObsoleteOnArrival(d) && !stalled;
		if (obsolete && !etaOn)
			continue;
		// A PREFERENCE THAT STILL LEAVES AN ANSWER. The zero-E rung cannot win
		// ground it has none of -- on a water base solar has nowhere to stand --
		// so the dearer rungs stay in the ladder below as fallbacks and only
		// lose their claim on the WINNER.
		const bool barred = stalled
			&& (Catalog::gCostE[d] > Eco::EInc() * Catalog::BuildSecondsAt(d, genBP));
		if (Catalog::gNeedGeo[d])
			continue;   // vents are the geo want's ground, not free placement
		Want c;
		float bSec = Catalog::BuildSecondsAt(d, genBP);
		bSec *= EStretch(Catalog::gCostE[d], bSec);
		const float fPrice = EPriceAt(bSec);
		// The hands that would actually stand on this site. Shared with the
		// ETA arm at the foot of the loop, which fills it if this does not.
		float crewBP = 0.f;
		if (genArriveOn)
			crewBP = GenCrewBP(uid, d, genNanoBP);
		float fArr = 1.f;
		float fGrow = 1.f, fSurv = 1.f, fInf = 1.f, fReal = 1.f, fRent = 0.f;
		float gain = Catalog::gMakeE[d] * fPrice;
		// ECO COMPOUNDS, AND ENERGY IS ECO (apexearth: "we are not properly
		// multiplying the benefits of a strong eco... the more we boost eco the
		// more all of our other metrics get boosted"). Decays with wealth on
		// its own, so it stops mattering once we are rich.
		// ONE CURRENCY, ONE DENOMINATOR. Measured against ENERGY income alone
		// this premium saturated: a fusion roughly doubles energy income and
		// so took the full 9x, while a moho adding 5 m/s onto 40 m/s of metal
		// took 1.6x out of the identical formula. That gap was an artefact of
		// the two economies' granularity, not a fact about the game
		// (apexearth: "all our T2 cons are going for a fusion before making
		// any T2 mexes... T2 mex is much faster, and quadruples the mex value.
		// The math MUST reflect this"). Both sides now ask one question --
		// what share of TOTAL economic power does this add -- with energy
		// carried at what a converter would actually pay for it.
		{
			// At the conversion floor: the compounding part is the permanent
			// income, and pricing it at the stall premium saturated the 9x
			// on any big generator mid-stall (an advanced solar at 64 e/s).
			const float mkM = Catalog::gMakeE[d] * genRatio;
			float mkEff = mkM;
			// The CREW's seconds, not one lathe's: priced solo every reactor
			// misses every horizon and the ladder would stop at fusions.
			if (genArriveOn && (genHorizonS > 1.f)) {
				float aSec = Catalog::BuildSecondsAt(d,
						(crewBP > genBP) ? crewBP : genBP);
				aSec *= EStretch(Catalog::gCostE[d], aSec);
				const float pay = genHorizonS - aSec;
				fArr = (pay > 0.f) ? (pay / genHorizonS) : 0.f;
				mkEff = mkM * fArr;
			}
			// THE PREMIUM MUST NOT BE BOUGHT WITH SIZE. gain is already linear
			// in a generator's output, so multiplying it again by that output's
			// share of the economy counts the addition twice -- and because the
			// denominator is max(economy, output), anything bigger than the whole
			// economy collects the FULL multiplier. One 30,000 E reactor took 9x
			// where thirty 1,000 E ones adding the same energy take 1.27x each,
			// which is why the biggest rung always won and why the scavenger
			// pack's t3 reactors cost a third of the economy.
			// Read the appetite off the ECONOMY instead: every rung in one
			// election then carries the same premium, and the ranking is left to
			// gain over cost, when it arrives, and what we can absorb.
			float growNum = mkEff;
			const bool growFlat =
					ai.GetTunable("apex_energy_growth_flat", TUNE_ENERGY_GROWTH_FLAT) > 0.f;
			if (growFlat)
				growNum = EnergyDeficitE() * genRatio;
			float growDen = (genPower > growNum) ? genPower : growNum;
			if (growDen < 1.f)
				growDen = 1.f;   // a surplus (growNum < 0) with no generation was a divide by zero
			fGrow = 1.f + genGrowK * growNum / growDen;
			gain *= fGrow;
			// The arrival discount rode inside mkEff; with the premium flat it has
			// to be charged on its own or a ten-minute build pays nothing for the
			// wait.
			if (growFlat && genArriveOn && (fArr >= 0.f) && (fArr < 1.f))
				gain *= fArr;
		}
		// A DEFERRED PURCHASE IS WORTH ONLY WHAT SURVIVES TO PAY IT BACK. An
		// afus is minutes of building and more of payback, and if the base
		// falls first its gain was zero -- the energy price said nothing about
		// that, which is the same hole the tech want already closed
		// (apexearth: "we keep making AFUS and its so insanely stupid. Enemy
		// walks up to us with a tzar and just completely annihilates us. one
		// unit and we have nothing to defend ourselves against it").
		// Scales with the build's own latency, so cheap fast generators are
		// untouched and only the long bets are discounted; and with measured
		// hazard, so it lifts by itself once the base is actually covered.
		if (genSurvOn) {
			const double _tSv = Perf::T0();
			fSurv = TechSurvival(d, Catalog::gBuildPower[uid]);
			Perf::Add("en.surv", _tSv);
			gain *= fSurv;
		}
		// INFERIOR WORK IS WORTH LESS, IT IS NOT FORBIDDEN. The same build
		// power spent through a constructor that CAN build the better
		// generator returns more energy per metal, so this one's gain carries
		// the ratio. A preference, not a veto: with nobody able to do better
		// the ratio is 1, so the opening is untouched, and a worker whose only
		// option is the inferior one still takes it when nothing else competes
		// -- it just loses to assisting the better build first.
		// Void while the stall bars the better rung: nobody can build it either.
		if (genInferiorOn && !stalled) {
			const float mine = (Catalog::gCostM[d] > 0.f)
					? (Catalog::gMakeE[d] / Catalog::gCostM[d]) : 0.f;
			if ((genBestEPerM > mine) && (mine > 0.f)) {
				fInf = mine / genBestEPerM;
				gain *= fInf;
			}
		}
		// AND ONLY THE PART OF IT ANYTHING WOULD USE. Generation on top of an
		// already-wasted band makes no metal until a converter chews it, so its
		// gain decays across the waste line instead of being priced as though a
		// converter were free and standing. See ERealizeShare in price.as.
		fReal = ERealizeShare(Catalog::gMakeE[d], bSec);
		gain *= fReal;
		gain += NanoEBlockGain(Catalog::gMakeE[d]);
		if (gain <= 0.f)
			continue;
		const float walkSec = WalkSecTo(unit, site);
		const double _tVo = Perf::T0();
		ValueOf(d, gain, walkSec, Catalog::gBuildPower[uid], c, true, 0.f, EcoHorizonOn() || EcoReturnOn());
		Perf::Add("en.value", _tVo);
		// Rent on the defended ground this footprint would occupy -- PLUS the
		// measured scarcity of base room, the same term RetireGain charges.
		// Priced only on the reclaim side, the pair could not converge: the
		// buy side kept placing wind (best E per METAL) on ground the retire
		// side was clearing for being worst E per CELL -- 232 winds built
		// across one watched 8v8 whose players already owned AFUS and had
		// "run out of building room" (apexearth). One law, both halves.
		{
			const float cellsE = float((Catalog::gAreaCells[d] > 0)
					? Catalog::gAreaCells[d] : 1);
			const double _tBl = Perf::T0();
			const float blast = BlastCollateralM(site, d);   // its fuse, and its neighbours'
			Perf::Add("en.blast", _tBl);
			const float rent = ((Catalog::gAreaCells[d] > 0)
						? (genRentCell * float(Catalog::gAreaCells[d])) : 0.f)
					+ genCrowdCell * cellsE
					+ blast;
			if (rent > 0.f) {
				fRent = rent;
				c.mCost += rent;
				c.value = (c.gain > 0.f) ? (c.gain / (c.mCost + c.tCost)) : 0.f;
			}
		}
		if (genDiag) {
			const float wage = Wage();
			const float walkM = walkSec * WalkRateWith(Catalog::gBuildPower[uid], wage);
			const float buildM = c.buildSec * BuildRateWith(Catalog::gBuildPower[uid], wage);
			const float lateM = c.gain * (walkSec + (gPrLateBuild ? c.buildSec : 0.f));
			AiLog("apex: ewant t=" + ai.teamId + " " + unit.circuitDef.GetName()
				+ " #" + unit.id + " " + Catalog::Def(d).GetName()
				+ (barred ? " barred" : "")
				+ " v=" + formatFloat(c.value, "", 0, 2)
				+ " close=" + formatFloat((stallDef > 0.f)
					? (((Catalog::gMakeE[d] < stallDef) ? Catalog::gMakeE[d] : stallDef)
						/ (walkSec + ((bSec > c.buildSec) ? bSec : c.buildSec) + 1.f)) : 0.f, "", 0, 2)
				+ " gain=" + formatFloat(c.gain, "", 0, 2)
				+ " (mkE=" + formatFloat(Catalog::gMakeE[d], "", 0, 1)
				+ " P=" + formatFloat(fPrice, "", 0, 3)
				+ " grow=" + formatFloat(fGrow, "", 0, 2)
				+ " arr=" + formatFloat(fArr, "", 0, 2)
				+ " surv=" + formatFloat(fSurv, "", 0, 2)
				+ " inf=" + formatFloat(fInf, "", 0, 2)
				+ " real=" + formatFloat(fReal, "", 0, 2) + ")"
				+ " m=" + formatFloat(c.mCost, "", 0, 0)
				+ " (M" + formatFloat(Catalog::gCostM[d] * MCostScale(), "", 0, 0)
				+ "+E" + formatFloat(Catalog::gCostE[d]
					* EPriceCostAt(c.buildSec, Catalog::gCostE[d]), "", 0, 0)
				+ "+A" + Catalog::gAreaCells[d]
				+ "+rent" + formatFloat(fRent, "", 0, 0) + ")"
				+ " t=" + formatFloat(c.tCost, "", 0, 0)
				+ " (walk" + formatFloat(walkM, "", 0, 0)
				+ "+build" + formatFloat(buildM, "", 0, 0)
				+ "+late" + formatFloat(lateM, "", 0, 0)
				+ "+rest" + formatFloat(c.tCost - walkM - buildM - lateM, "", 0, 0)
				+ " [disp" + formatFloat(gPrLastDisp, "", 0, 0) + "(stream" + formatFloat(gPrLastDispS, "", 0, 0) + " hold" + formatFloat(gPrLastDispH, "", 0, 0) + " dur" + formatFloat(gPrLastDur, "", 0, 0) + " share" + formatFloat(gPrLastShare, "", 0, 2) + " free" + formatFloat(FreeMetalFlow(), "", 0, 1) + ")" + " lock" + formatFloat(gPrLastLockC, "", 0, 0)
				+ " flow" + formatFloat(gPrLastFlow, "", 0, 0) + " risk" + formatFloat(gPrLastRisk, "", 0, 0)
				+ " lateC" + formatFloat(gPrLastLateC, "", 0, 0) + " hz" + formatFloat(gPrLastHzShare, "", 0, 2) + "]"
				+ ") walk=" + formatFloat(walkSec, "", 0, 0)
				+ "s build=" + formatFloat(c.buildSec, "", 0, 0)
				+ "s | e " + int(Eco::ECur()) + "/" + int(Eco::EStor())
				+ " inc=" + int(Eco::EInc())
				+ " pull=" + int(Eco::EPull())
				+ " drainIF=" + int(EDrainInFlight())
				+ " makeIF=" + int(EMakeInFlight())
				+ " spot=" + formatFloat(EPrice(), "", 0, 3)
				+ " floor=" + formatFloat(EPriceFloor(), "", 0, 4)
				+ " mPull=" + int(Eco::MPull())
				+ " mInc=" + formatFloat(Eco::MInc(), "", 0, 1)
				+ " stall=" + (HardEStall() ? 1 : 0)
				+ " barred=" + (barred ? 1 : 0));
		}
		if (c.value > 0.f) {
			uint at = 0;
			while ((at < gEAltV.length()) && (gEAltV[at] >= c.value))
				++at;
			gEAlt.insertAt(at, d);
			gEAltV.insertAt(at, c.value);
		}
		bool wins = !barred && !obsolete && (c.value > w.value);
		if (!barred && (stallDef > 0.f)) {
			// A stalled economy shares its income across every build, so an
			// energy-costing rung builds slower, not never: bSec carries that
			// (EStretch), and a bill income cannot pay at all is `barred`.
			float wait = walkSec + ((bSec > c.buildSec) ? bSec : c.buildSec);
			const float closes = (Catalog::gMakeE[d] < stallDef) ? Catalog::gMakeE[d] : stallDef;
			const float close = closes / ((wait > 1.f) ? wait : 1.f);
			wins = (close > bestClose);
			if (wins)
				bestClose = close;
		}
		if (wins) {
			w = c;
			w.kind = WK_ENERGY;
			@w.def = Catalog::Def(d);
			w.pos = site;
		}
		// WHICH GENERATOR: the one that brings the target soonest, not the one
		// the multiplier stack rates highest. The ladder already decides which
		// KIND of growth holds the economy's ticket; the proposer chose the DEF
		// with premiums that priced a plant by the square of its size, so it
		// offered the ladder an advanced fusion and never a fusion (apexearth:
		// "we lose because we try to make AFUS before making fusion"). Same
		// question, same arithmetic, one level down -- in a stall too: the
		// closes-soonest rule is a RATE, so a deficit past 3,000 e/s handed
		// every stalled election to the advanced fusion (measured, 14 of 16),
		// where the ladder's energy arm makes a 69,000 E bill wait its turn.
		if (etaOn && !barred && (c.value > 0.f)) {
			const double _tEt = Perf::T0();
			const float gM = Catalog::gMakeE[d] * ConvRate();
			if (crewBP <= 0.f)
				crewBP = GenCrewBP(uid, d, genNanoBP);
			const float s = walkSec + EtaWithN(d, gM, 0.f, false, EtaBatchN(gM, etaP), crewBP);
			Perf::Add("en.eta", _tEt);
			if ((etaD < 0) || (s < etaS)) {
				etaS = s;
				etaD = d;
				etaW = c;
				etaSite = site;
			}
			if (Catalog::gCostM[d] > 3000.f)
				bigLine += " " + Catalog::Def(d).GetName() + "=" + int(s);
		}
	}
	// A reactor-class election is logged whether or not the two agree: the
	// pick that mattered was the one the disagreement filter never showed.
	if (etaOn && (bigLine.length() > 0) && (w.def !is null) && (ai.frame >= gNextEBigLog)) {
		gNextEBigLog = ai.frame + 5 * SECOND;
		AiLog(Factory::T() + "apex: ebig t=" + ai.teamId + " " + unit.circuitDef.GetName()
			+ " #" + unit.id + " mkt=" + w.def.GetName()
			+ " eta=" + ((etaD > 0) ? Catalog::Def(etaD).GetName() : "-")
			+ " |" + bigLine
			// The room terms, so "value the space more" can be read against
			// what the site actually charges (apexearth 2026-09-13).
			+ " | hz=" + int(genHorizonS)
			+ " rentCell=" + formatFloat(genRentCell, "", 0, 2)
			+ " crowdCell=" + formatFloat(genCrowdCell, "", 0, 2)
			+ " crowd=" + formatFloat(PfCrowd(), "", 0, 3)
			+ " local=" + formatFloat(PfCrowdAt(eSite, 400.f), "", 0, 3)
			+ " m/cell=" + formatFloat(PfMetalPerCell(), "", 0, 1));
	}
	if (etaOn && (etaD > 0) && (w.def is null)) {
		// every rung the market could pick was obsolete: the ETA's soonest is the answer
		w = etaW;
		w.kind = WK_ENERGY;
		@w.def = Catalog::Def(etaD);
		w.pos = etaSite;
	} else if (etaOn && (etaD > 0) && (w.def !is null) && (int(w.def.id) != etaD)) {
		const float mktS = w.walkSec + EtaWithN(int(w.def.id),
				Catalog::gMakeE[int(w.def.id)] * ConvRate(), 0.f, false,
				EtaBatchN(Catalog::gMakeE[int(w.def.id)] * ConvRate(), etaP), 0.f);
		// A TIE GOES TO THE MARKET. The ladder's seconds carry a per-order
		// latency guess on every rung of the plan; a reactor it calls sooner
		// by less than that guess is not sooner (measured: fusion 7800 s
		// against the advanced fusion's 8257 at 1,142 income, every election,
		// so the AFUS never came -- his "we keep building fusion for too
		// long"). The market's pick carries survival, the crew it would get,
		// the room and the compounding the ladder does not price.
		// THE TIE-BREAK WAS SYMMETRIC AND THE CONSEQUENCES ARE NOT. The market's
		// pick is the bigger reactor in every disagreement measured (168 of 221
		// in a watched game, never once smaller), so a flat latency allowance
		// always hands the tie to the larger commitment. Being wrong about a
		// fusion costs its build; being wrong about an epic fusion freezes the
		// whole fleet for the length of one. Charge the difference: the market
		// must beat the ladder by a share of the extra fleet-time it locks up.
		float latBar = gLadderLatS;
		{
			const float cb = ai.GetTunable("apex_eta_commit_bonus", TUNE_ETA_COMMIT_BONUS);
			if (cb > 0.f) {
				const float ubp = Catalog::gBuildPower[uid];
				const float bp = (ubp > 1.f) ? ubp : 100.f;
				const float extra = Catalog::BuildSecondsAt(int(w.def.id), bp)
						- Catalog::BuildSecondsAt(etaD, bp);
				if (extra > 0.f)
					latBar -= cb * extra;
			}
		}
		const bool sooner = etaS < mktS - latBar;
		if (ai.frame >= gNextEPickLog) {
			gNextEPickLog = ai.frame + 15 * SECOND;
			AiLog(Factory::T() + "apex: epick t=" + ai.teamId + " " + unit.circuitDef.GetName()
				+ " mkt=" + w.def.GetName() + " v=" + formatFloat(w.value * 1000.f, "", 0, 2)
				+ " eta=" + Catalog::Def(etaD).GetName() + " s=" + int(etaS)
				+ " mktS=" + int(mktS) + " lat=" + int(latBar)
				+ (sooner ? " eta-wins" : " tie-mkt"));
		}
		if (sooner) {
			w = etaW;
			w.kind = WK_ENERGY;
			@w.def = Catalog::Def(etaD);
			w.pos = etaSite;
		}
	}
	// A generator dearer than a minute of metal income is re-priced once with
	// every factor logged, so the pick can be posed in tools/wanttest.py.
	if (!gWtRunning && !genDiag && (w.def !is null)
		&& (Catalog::gCostM[int(w.def.id)] > 60.f * Eco::MInc())
		&& (ai.frame >= gNextEBigWhyAt))
	{
		gNextEBigWhyAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: ebig-why t=" + ai.teamId + " pick=" + w.def.GetName()
			+ " mInc=" + int(Eco::MInc()) + " eInc=" + int(Eco::EInc())
			+ " convCap=" + int(ConvCapE()) + " convUse=" + int(ConvUseE())
			+ " ecoP=" + int(EcoPowerM()) + " -- every rung follows");
		gWtRunning = true;
		ProposeEnergy(unit);
		gWtRunning = false;
	}
	if (!gWtRunning)
		ErNotePrice(WK_ENERGY, w);
	return w;
}

int gNextEBigWhyAt = 0;

// TOTAL ECONOMIC POWER, in metal/s. Metal income alone is not how big the
// economy is: what pays for buildings is metal AND the energy a converter
// would turn into metal, and reading only the metal side made every
// "how big are we" question answer near zero whenever energy ran ahead.
// Measured on a map with no metal spots at all: 183 e/s of income, 46k
// energy wasted, 3 m/s of metal, BPGap pinned at zero, and so the factory
// want never cleared its own floor -- one builder, no factory and nothing
// built for a whole game, with the enemy AI stuck the same way. Only the
// surplus nothing already converts is counted; standing converters' output
// is inside metal.income already (apexearth: "if math is not prioritizing
// what would double or triple our total economic power, then the math is
// wrong").
float StandingConvCap()
{
	float cap = 0.f;
	for (uint cd = 1; cd < gOwnCount.length(); ++cd) {
		if (gOwnCount[cd] > 0)
			cap += float(gOwnCount[cd]) * Catalog::gConvCapacity[int(cd)];
	}
	return cap;
}

// GROUND TRUTH FOR THE CONVERTER FLEET. BAR's own converter gadget
// (game_energy_conversion.lua) publishes the team's maker capacity and what
// they are actually chewing as team rules params, and it charges that draw as
// each maker's unit energy use -- which lands in the team's energy PULL. So
// pull is already net of standing converters, and anything reading a surplus
// must not subtract them a second time. Falls back to the catalog when the
// params are absent (a game without that gadget).
float ConvCapE()
{
	if (Eco::gOn && (Eco::gConvCap >= 0.f))
		return Eco::gConvCap;
	const float cap = ai.GetTeamRulesParam("mmCapacity", -1.f);
	return (cap >= 0.f) ? cap : StandingConvCap();
}

float ConvUseE()
{
	if (Eco::gOn && (Eco::gConvUse >= 0.f))
		return Eco::gConvUse;
	const float use = ai.GetTeamRulesParam("mmUse", -1.f);
	if ((use >= 0.f) && (ai.GetTunable("apex_e_realize", TUNE_E_REALIZE) > 0.f))
		return use;
	// No param: assume the fleet chews whatever surplus it can hold.
	const float sur = Eco::EInc() - Eco::EPull();
	const float cap = StandingConvCap();
	if (sur <= 0.f)
		return 0.f;
	return (sur < cap) ? sur : cap;
}

// Converter capacity ORDERED and not yet standing: not in pull, not in the
// rules params, and the only reason a second converter want should read a
// smaller surplus than the first.
// Capacity that is COMING, not merely ordered: an order no hand is on
// counts only for what stands of it. Ordered-but-unstaffed converters read
// as capacity, the want priced at zero behind them, and 10k E/s overflowed
// for ten minutes with 7,200 metal of converters "in flight" (watched).
float ConvCapInFlight()
{
	float cap = 0.f;
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ t = Requests::gLive[i];
		if ((t is null) || t.IsDead() || (t.buildDef is null))
			continue;
		const float c = Catalog::gConvCapacity[int(t.buildDef.id)];
		if (c <= 0.f)
			continue;
		if (Requests::Workers(t) > 0)
			cap += c;
		else
			cap += c * Requests::Progress(t);
	}
	return cap;
}

// ENERGY WE HAVE ALREADY ORDERED AND ARE NOT YET DRAWING. energy.pull is what
// the fleet draws NOW, so the bill for work already committed is invisible
// until its frames are placed -- which is why the first energy want cannot
// price above the converter floor until the stall it should have prevented has
// already arrived (measured: first energy decision 73 seconds in, with pull
// already 2.5x income at two minutes). Same shape as ConvCapInFlight above:
// live requests, remaining cost over remaining time.
// ENERGY WE HAVE ALREADY ORDERED AND WILL SOON MAKE. The mirror of the drain
// above, and the number that says whether the answer to a stall is big enough
// yet.
// A WHOLE-LEDGER SUM HAS NO RADIUS, so the index cannot help it; what it has is
// gComStamp. Every asker in one election reads the same ledger, so the second
// walk onward is the first walk's answer -- and the stamp, not the frame alone,
// is what makes that safe: a task added mid-frame moves it. The rest of what
// this reads (def catalogue) is fixed for the game.
float gEMakeVal = 0.f;
int   gEMakeFrame = -1;
int   gEMakeStamp = -1;

// HOW LONG A NEW GENERATOR TAKES TO STAND UP, for the cheapest rung we can
// actually build. HardEStall asks it whether the energy bank outlasts the fix:
// a stall is a stall the moment the store will run dry before a generator
// finishes, whatever share of the bank is left. Same filters the generator
// ladder itself uses, so the two cannot disagree about what a generator is.
// Every term is buildTime / one build power, so the quickest generator is the
// catalog's least build time: found once, not over 900 defs per stall check.
int gEGenFastDef = 0;   // 0 = not looked yet, -1 = none
float EGenBuildSeconds()
{
	if ((gEGenFastDef == 0) && (Catalog::gDefCount > 0)) {
		gEGenFastDef = -1;
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gFloater[d]
				|| Catalog::gSub[d] || Catalog::gNeedGeo[d])
				continue;
			if ((Catalog::gMakeE[d] <= 1.f) || (Catalog::gBuildTime[d] <= 0.f))
				continue;
			if ((gEGenFastDef < 0) || (Catalog::gBuildTime[d] < Catalog::gBuildTime[gEGenFastDef]))
				gEGenFastDef = d;
		}
	}
	if (gEGenFastDef <= 0)
		return -1.f;
	return Catalog::BuildSecondsAt(gEGenFastDef, EffBP(0.f));
}

float EMakeInFlight()
{
	if ((gEMakeFrame == ai.frame) && (gEMakeStamp == gComStamp))
		return gEMakeVal;
	// Ledger COMING rows (flipped 2026-08-27): an orphaned generator frame
	// is energy on the way exactly as an ordered one is -- nanos finish it.
	// Energy-costing generation counts only at the share its own bill can be
	// fed: ordered advanced solars stuck at a dry bank read as hundreds of
	// e/s of coming supply, which priced the nanos that kept them stuck
	// (seed 12, minutes 12-19: nano gain at its full 17.2 with the bank at 1).
	float s = 1.f;
	{
		const float need = Eco::EPull() + EDrainInFlight();
		const float have = Eco::EInc() + Eco::ECur() / 30.f;
		if ((need > have) && (have > 0.f))
			s = have / need;
	}
	float e = 0.f;
	for (uint i = 0; i < ComLen(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const int d = gComDef[i];
		e += Catalog::gMakeE[d] * ((Catalog::gCostE[d] > 1.f) ? s : 1.f);
	}
	gEMakeFrame = ai.frame;
	gEMakeStamp = gComStamp;
	gEMakeVal = e;
	return e;
}

// What the ordered generators make ONCE FED -- the make the stall hoist
// has to compare its answer against: a second frame started beside a
// crawling reactor draws on the same feed, so it arrives no sooner than
// the first would have with the hands on it.
float EMakeOrderedE()
{
	float e = 0.f;
	for (uint i = 0; i < ComLen(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		e += Catalog::gMakeE[gComDef[i]];
	}
	return e;
}

// IS THE ANSWER TO THIS STALL BIG ENOUGH? Energy asks fold onto one standing
// request unless the bank is overflowing -- and during a stall it never is, so
// every builder that wanted energy joined the SAME turbine and we answered a
// three-hundred-a-second deficit thirty-five at a time (apexearth: "when we run
// out of energy we'll make 1 or 2 more wind... and we keep running out of
// energy"). Parallel sites open exactly while what we have ordered still does
// not cover the shortfall, and close by themselves the moment it does. The
// in-flight request cap still bounds how many.
// Headroom-scaled pull less income less what is ordered: the one number the
// stall hoist, the interrupt and the parallel-site rule all answer to.
float EnergyDeficitE()
{
	float need = (Eco::EPull() + EDrainInFlight())
			* ai.GetTunable("apex_e_headroom", TUNE_E_HEADROOM);
	// ...and never below the standing fleet's full-speed ask.
	{
		const float ask = FleetAskE() + GunAskE();   // apex-patch (local) 99r: a starved super gun
		if (need < ask)
			need = ask;
	}
	return need - Eco::EInc() - EMakeInFlight();
}

// The deficit as it stands, with nothing in flight credited: what a generator
// started now would close. Crediting the frames already crawling in the stall
// read a deep stall as covered and handed the pick back to plain price.
float EnergyDeficitNowE()
{
	float need = Eco::EPull()
			* ai.GetTunable("apex_e_headroom", TUNE_E_HEADROOM);
	const float ask = FleetAskE() + GunAskE();   // apex-patch (local) 99r
	if (need < ask)
		need = ask;
	return need - Eco::EInc();
}


// Same memo, same reason. Build progress and EffBP are both settled for the
// frame, so the stamp is the only thing that can move under it.
float gEDrainVal = 0.f;
int   gEDrainFrame = -1;
int   gEDrainStamp = -1;

float EDrainInFlight()
{
	if (ai.GetTunable("apex_e_committed", TUNE_E_COMMITTED) <= 0.f)
		return 0.f;
	if ((gEDrainFrame == ai.frame) && (gEDrainStamp == gComStamp))
		return gEDrainVal;
	// Ledger COMING rows (flipped 2026-08-27): orphaned frames carry their
	// remaining E bill exactly as live requests do.
	// ONE FLEET, SHARED: each row was priced at the whole fleet's assist share
	// lathing it alone, so N frames read as N half-fleets (2,658 e/s of "drain"
	// on 621 e/s of income, 2026-09-08). The fleet is divided among the rows.
	uint rows = 0;
	for (uint i = 0; i < ComLen(); ++i) {
		if ((gComState[i] != CS_FINISHED) && (Catalog::gCostE[gComDef[i]] > 1.f)
			&& (ComProgress(i) < 1.f))
			++rows;
	}
	const float bpEach = EffBP(0.f) / float((rows > 0) ? rows : 1);
	float e = 0.f;
	for (uint i = 0; i < ComLen(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const int d = gComDef[i];
		if (Catalog::gCostE[d] <= 1.f)
			continue;
		float left = 1.f - ComProgress(i);
		if (left <= 0.f)
			continue;
		if (left > 1.f)
			left = 1.f;
		const float sec = Catalog::BuildSecondsAt(d, bpEach);
		if (sec > 1.f)
			e += Catalog::gCostE[d] * left / sec;
	}
	gEDrainFrame = ai.frame;
	gEDrainStamp = gComStamp;
	gEDrainVal = e;
	return e;
}

// The energy the LINES will pull once they run, that the pull does not
// show yet: a factory in flight, or standing with nothing queued, draws
// nothing today and its full production drain the moment it works. Priced
// in before the stall (apexearth: "make energy earlier, that'll save us
// metal in the long run" -- the stall rule then buys 155-metal solars where
// 40-metal winds would have done). E per buildtime of the dearest mobile
// product, the same product LineDensity reads for metal.
float ProductDrainE(int facId)
{
	float dens = 0.f;
	float best = 0.f;
	const array<int>@ pr = Catalog::BuildsOf(facId);
	for (uint q = 0; q < pr.length(); ++q) {
		if (!Catalog::gMobile[pr[q]] || (Catalog::gCostM[pr[q]] <= best))
			continue;
		best = Catalog::gCostM[pr[q]];
		if (Catalog::gBuildTime[pr[q]] > 1.f)
			dens = Catalog::gCostE[pr[q]] / Catalog::gBuildTime[pr[q]];
	}
	return Catalog::gBuildPower[facId] * dens;
}

// ONLY THE LEDGER HALF IS MEMOED. LineWorking reads the factory's pending
// queue, and the executor enqueues INSIDE a frame, so a frame-keyed answer for
// the standing lines would be one order out of date.
// Energy per build-power-second of the hungriest standing line: what one
// point of assisting lathe asks of the energy economy.
float LineEnergyDensity()
{
	float dens = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int fd = int(f.circuitDef.id);
		if (Catalog::gBuildPower[fd] <= 0.f)
			continue;
		const float d = ProductDrainE(fd) / Catalog::gBuildPower[fd];
		if (d > dens)
			dens = d;
	}
	return dens;
}

float gLineDrainComVal = 0.f;
int   gLineDrainComFrame = -1;
int   gLineDrainComStamp = -1;

float LineDrainE()
{
	float e = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null) || LineWorking(f))
			continue;   // working: its draw is already in the pull
		e += ProductDrainE(int(f.circuitDef.id));
	}
	if ((gLineDrainComFrame == ai.frame) && (gLineDrainComStamp == gComStamp))
		return e + gLineDrainComVal;
	float c = 0.f;
	for (uint i = 0; i < ComLen(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const int d = gComDef[i];
		if (Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0))
			continue;
		c += ProductDrainE(d);
	}
	gLineDrainComFrame = ai.frame;
	gLineDrainComStamp = gComStamp;
	gLineDrainComVal = c;
	return e + c;
}

// Best metal-per-energy any converter we could actually build reaches.
float gBestConvRatio = -1.f;
float BestConvRatio()
{
	// NEVER CACHE A ZERO. Catalog::gAvailable is frame-dependent (the DLL's
	// IsAvailable(frame)), so a first call before converters unlock would latch
	// 0 forever -- and with it EcoPowerM collapses to metal income and the whole
	// no-mex-map fix goes inert. It did exactly that once the growth premium
	// started calling this from the first election onward.
	if (gBestConvRatio > 0.f)
		return gBestConvRatio;
	gBestConvRatio = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gAvailable[d] && (Catalog::gConvCapacity[d] > 0.f)
			&& (Catalog::gConvRatio[d] > gBestConvRatio))
			gBestConvRatio = Catalog::gConvRatio[d];
	}
	return gBestConvRatio;
}

float EcoPowerM()
{
	TrackEPull();
	// ALL the energy we make, not just the part we are wasting (apexearth:
	// "it's not just the converter from T2 that matters, it's the units, the
	// energy, many things"). Every unit and every building costs energy as
	// well as metal, so energy the economy is usefully SPENDING is economic
	// power too -- counting only the surplus said an economy running hot on
	// energy had no energy value at all, which is backwards. What standing
	// converters chew is subtracted because their metal output is already
	// inside metal.income; the rest is carried at the conversion anchor, the
	// game's own exchange rate and the floor price of energy everywhere else
	// in this market.
	float p = Eco::MInc();
	// Subtract what converters ACTUALLY chew, not their nameplate capacity.
	// Converters run on surplus and idle when energy is tight, so subtracting
	// full capacity erased real energy income -- with capacity above income it
	// valued all of our energy at zero, which is the opposite of the intent.
	// The gadget publishes the draw itself; the surplus-vs-capacity estimate
	// under it is the fallback (ConvUseE).
	const float chewed = ConvUseE();
	// And at a rate we can actually REALIZE: the game's best converter is no
	// use if nothing we own can place it.
	const float own = OwnConvCeil();
	const float rate = (own > 0.f) ? own : BestConvRatio();
	// SPENT, not made: energy thrown away buys nothing, and the army and
	// defence targets sized from it took the hands that would convert it.
	float eUsed = Eco::EInc();
	const float ePull = Eco::EPull();
	if (ePull < eUsed)
		eUsed = ePull;
	const float eNet = eUsed - chewed;
	if (eNet > 0.f)
		p += eNet * rate;
	return p;
}

// WHAT TIER UNLOCKS ON THE ENERGY SIDE. The tech want's whole demand is
// UpDemand -- the mex-upgrade stream -- so on a map with no metal spots it is
// identically zero and ProposeTech returns before pricing anything. No T2 lab
// is ever proposed, which means no advanced converter and no AFUS, and the
// economy has no way to grow at all (apexearth: "T1 lab -> t1 con -> t2 lab ->
// fusion/afus + advanced converter, absolutely good right???" -- yes, and we
// could not express it).
//
// Same shape as UpDemand, in the same currency: the extra metal per second a
// better conversion ratio would make from the energy we already have. Zero
// once we own the best converter in the game, exactly like the upgrade stream
// goes to zero once every spot is mohoed.
float ConvRatioReach(const array<int>@ builds)
{
	float best = 0.f;
	if (builds is null)
		return best;
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (Catalog::gAvailable[d] && (Catalog::gConvCapacity[d] > 0.f)
			&& (Catalog::gConvRatio[d] > best))
			best = Catalog::gConvRatio[d];
	}
	return best;
}

// The best ratio anything we already own can place.
// Same reason as BPCapacity: EcoPowerM runs this per candidate through every
// growth premium in the market, and it is a 580-slot walk with a build-options
// walk inside it.
int gOccFrame = -30000;
int gOccOwn = -1;
float gOccVal = 0.f;
// THE SAME CEILING IN CELLS. The converter want discounts a rung that converts
// less per cell than the best one -- but it measured "best" against what the
// ASKING HAND can build, and the commander cannot build the advanced one, so
// its basic converter always priced at full value and the commander went on
// filling a squeezed base with them at 300 metal/s (apexearth 2026-09-09: "we
// don't have enough room so we really shouldn't be making stuff like this";
// 17 of 24 basic-converter elections in one game were the commander's).
// A ceiling, not a refusal: a hand may still build the basic, it is simply
// worth what its ground is worth.
int gOccCellFrame = -30000;
int gOccCellOwn = -1;
float gOccCellVal = 0.f;

float ConvPerCellReach(const array<int>@ builds)
{
	float best = 0.f;
	if (builds is null)
		return best;
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || (Catalog::gConvCapacity[d] <= 0.f))
			continue;
		const float cells = float((Catalog::gAreaCells[d] > 0)
				? Catalog::gAreaCells[d] : 1);
		const float pc = Catalog::gConvCapacity[d] * Catalog::gConvRatio[d] / cells;
		if (pc > best)
			best = pc;
	}
	return best;
}

float OwnConvCellCeil()
{
	if ((gOccCellFrame == ai.frame) && (gOccCellOwn == gOwnStamp))
		return gOccCellVal;
	gOccCellFrame = ai.frame;
	gOccCellOwn = gOwnStamp;
	float best = 0.f;
	const array<int>@ _own32 = OwnedDefs();
	for (uint _oi32 = 0; _oi32 < _own32.length(); ++_oi32) {
		const uint d = uint(_own32[_oi32]);
		const int di = int(d);
		if ((gOwnCount[d] <= 0) || !Catalog::gMobile[di] || !Catalog::gBuilder[di])
			continue;
		const float pc = ConvPerCellReach(Catalog::gBuildsList[di]);
		if (pc > best)
			best = pc;
	}
	gOccCellVal = best;
	return best;
}

float OwnConvCeil()
{
	if ((gOccFrame == ai.frame) && (gOccOwn == gOwnStamp))
		return gOccVal;
	gOccFrame = ai.frame;
	gOccOwn = gOwnStamp;
	float best = 0.f;
	const array<int>@ _own33 = OwnedDefs();
	for (uint _oi33 = 0; _oi33 < _own33.length(); ++_oi33) {
		const uint d = uint(_own33[_oi33]);
		const int di = int(d);
		if ((gOwnCount[d] <= 0) || !Catalog::gMobile[di] || !Catalog::gBuilder[di])
			continue;
		const float r = ConvRatioReach(Catalog::gBuildsList[di]);
		if (r > best)
			best = r;
	}
	gOccVal = best;
	return best;
}

// Energy nothing is already converting -- what a better ratio would act on.
float ConvertibleE()
{
	const float e = Eco::EInc() - StandingConvCap();
	return (e > 0.f) ? e : 0.f;
}

float ConvUpDemand()
{
	const float gapR = BestConvRatio() - OwnConvCeil();
	if (gapR <= 0.f)
		return 0.f;
	return ConvertibleE() * gapR;
}

// The BP closed loop: the fleet's standing lathe capacity vs what income
// can feed. Idle builders do not PULL, so "overflow" reads high exactly
// when parked BP is the problem -- capacity is the honest measure
// (measured: 18 assist bots bought against overflow their own idleness
// sustained).
// ONCE PER FRAME, NOT ONCE PER CANDIDATE. EffBP calls this, ValueOf calls
// EffBP, and every want prices every candidate def through ValueOf -- so this
// 580-slot walk (with a GetTunable inside it) ran hundreds of times a frame
// during a mexup proposal. Its inputs are the owned counts and the catalog.
int gBpCapFrame = -30000;
int gBpCapOwn = -1;
float gBpCapVal = 0.f;
// WHAT THE HANDS WE OWN ASK OF THE ENERGY ECONOMY AT FULL SPEED. Pull is what
// the lathes draw this second, throttled by the very stall being priced; the
// standing fleet's ask is fixed by its build power and its line's energy
// density, and it is the demand generation has to lead if energy is ever
// to be ahead of the nanos that create the pull (apexearth: "we should
// have a concept of 'always making energy'... energy is the staple").
float gFleetAskVal = 0.f;
int   gFleetAskFrame = -1;
float FleetAskE()
{
	if (gFleetAskFrame == ai.frame)
		return gFleetAskVal;
	gFleetAskFrame = ai.frame;
	float ask = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && (f.circuitDef !is null))
			ask += ProductDrainE(int(f.circuitDef.id));
	}
	// Nano turrets assist the lines and ask at the line's density; mobile
	// constructors build structures and ask at the structures' density (a
	// commander on mexes and a lab is ~80 e/s, not the lab's product rate --
	// priced at the line's rate it bought energy before the second mex).
	const float lineDens = LineEnergyDensity();
	const float buildDens = BuildEnergyDensity();
	const array<int>@ _own34 = OwnedDefs();
	for (uint _oi34 = 0; _oi34 < _own34.length(); ++_oi34) {
		const uint d = uint(_own34[_oi34]);
		if ((gOwnCount[d] <= 0) || (Catalog::gBuildPower[int(d)] <= 0.f))
			continue;
		const int id = int(d);
		if (!Catalog::gMobile[id] && (Catalog::gBuildsList[id].length() > 0))
			continue;   // a factory: counted above at its own product rate
		const float dens = Catalog::gMobile[id] ? buildDens : lineDens;
		ask += float(gOwnCount[d]) * Catalog::gBuildPower[id] * dens;
	}
	// Hands the metal feed cannot run do not ask for energy. Same bound EPrice
	// already puts on this same fleet (price.as). Unbounded, the ask rises with
	// our own build power and floors four separate demand terms, so
	// ERealizeShare read 1.00 -- "all of it will be used" -- at income 499
	// against pull 278 with the bank full.
	if (ai.GetTunable("apex_e_feed_bound", TUNE_E_FEED_BOUND) > 0.f) {
		const float cap = BPCapacity();
		const float look = (gPrELookahead > 1.f) ? gPrELookahead : 30.f;
		const float feed = Eco::MInc()
				+ Eco::MCur() / look;
		if ((cap > 0.f) && (feed < cap))
			ask *= feed / cap;
	}
	gFleetAskVal = ask;
	return ask;
}

// Energy per build-power-second of the structures our constructors can
// place: the mean over the available immobile, non-factory catalogue.
float gBuildDensVal = -1.f;
float BuildEnergyDensity()
{
	if (gBuildDensVal > 0.f)
		return gBuildDensVal;
	float sum = 0.f;
	int n = 0;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() > 0) || (Catalog::gBuildTime[d] <= 1.f))
			continue;
		sum += Catalog::gCostE[d] / Catalog::gBuildTime[d];
		++n;
	}
	if (n <= 0)
		return 0.f;   // not cached: defs may not be available yet
	gBuildDensVal = sum / float(n);
	return gBuildDensVal;
}

float BPCapacity()
{
	if ((gBpCapFrame == ai.frame) && (gBpCapOwn == gOwnStamp))
		return gBpCapVal;
	gBpCapFrame = ai.frame;
	gBpCapOwn = gOwnStamp;
	float cap = 0.f;
	const array<int>@ _own35 = OwnedDefs();
	for (uint _oi35 = 0; _oi35 < _own35.length(); ++_oi35) {
		const uint d = uint(_own35[_oi35]);
		if (gOwnCount[d] <= 0)
			continue;
		if (Catalog::gBuildPower[int(d)] <= 0.f)
			continue;
		float unitCap = float(gOwnCount[d]) * Catalog::gBuildPower[int(d)] * (7.f / 80.f);
		// A walking con is not a lathe: mobile BP spends much of its life in
		// transit, so it counts at a discount -- full-weight counting read
		// 40 road-bound cons as 280 m/s of build power and starved the nano
		// farm while metal overflowed (apexearth: "the solution is nano
		// turrets").
		if (Catalog::gMobile[int(d)])
			unitCap *= ai.GetTunable("apex_mobile_bp_eff", TUNE_MOBILE_BP_EFF);
		cap += unitCap;
	}
	gBpCapVal = cap;
	return cap;
}

// BPCapacity's metal rate for the build power already ordered: nanos and plants in the
// request book, a frame counted by its progress as ConvCapInFlight does.
int gBpFlightFrame = -1;
float gBpFlightVal = 0.f;
float BpSpendInFlightM()
{
	if (gBpFlightFrame == ai.frame)
		return gBpFlightVal;
	gBpFlightFrame = ai.frame;
	float cap = 0.f;
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ t = Requests::gLive[i];
		if ((t is null) || t.IsDead() || (t.buildDef is null))
			continue;
		const int d = int(t.buildDef.id);
		if (Catalog::gMobile[d] || (Catalog::gBuildPower[d] <= 0.f))
			continue;
		const float c = Catalog::gBuildPower[d] * (7.f / 80.f);
		cap += (Requests::Workers(t) > 0) ? c : c * Requests::Progress(t);
	}
	gBpFlightVal = cap;
	return cap;
}

// The mobile part of BPCapacity, same discount.
float MobileBPCapacity()
{
	float cap = 0.f;
	const array<int>@ _own36 = OwnedDefs();
	for (uint _oi36 = 0; _oi36 < _own36.length(); ++_oi36) {
		const uint d = uint(_own36[_oi36]);
		if ((gOwnCount[d] <= 0) || !Catalog::gMobile[int(d)]
			|| (Catalog::gBuildPower[int(d)] <= 0.f))
			continue;
		cap += float(gOwnCount[d]) * Catalog::gBuildPower[int(d)] * (7.f / 80.f)
				* ai.GetTunable("apex_mobile_bp_eff", TUNE_MOBILE_BP_EFF);
	}
	return cap;
}

// Smoothed income growth rate, m/s per second -- the compounding signal.
float gIncPrev = -1.f;
int gIncPrevAt = 0;
float gIncGrowth = 0.f;
float gIncEma = -1.f;
float gMSpareEma = 0.f;
float gReclaimCumPrev = -1.f;

void TrackIncome()
{
	if (ai.frame < gIncPrevAt + 10 * SECOND)
		return;
	float inc = Eco::MInc();
	// STRUCTURAL income: a reclaim burst is a spike, not a standard of
	// living -- labs must not be licensed off it (apexearth). The EMA alone
	// still followed a minutes-long post-battle wreck feast, so the reclaim
	// RATE (dev_team_income's cumulative apexReclaimM, differentiated over
	// this same sample) is subtracted before smoothing. Param absent (a
	// hosted game without our gadgets) reads -1 and the raw income stands.
	const float recCum = ai.GetTeamRulesParam("apexReclaimM", -1.f);
	if ((recCum >= 0.f) && (gReclaimCumPrev >= 0.f)
		&& (recCum > gReclaimCumPrev))
	{
		const float dts = float(ai.frame - gIncPrevAt) / float(SECOND);
		const float recRate = (recCum - gReclaimCumPrev)
				/ ((dts > 1.f) ? dts : 1.f);
		inc -= recRate;
		if (inc < 0.f)
			inc = 0.f;
	}
	if (recCum >= 0.f)
		gReclaimCumPrev = recCum;
	gIncEma = (gIncEma < 0.f) ? inc : (0.85f * gIncEma + 0.15f * inc);
	if (gIncPrev >= 0.f) {
		const float dt = float(ai.frame - gIncPrevAt) / float(SECOND);
		const float g = (inc - gIncPrev) / ((dt > 1.f) ? dt : 1.f);
		gIncGrowth = 0.7f * gIncGrowth + 0.3f * g;
	}
	// Metal nothing is already spending, smoothed. Raw pull dips to nothing
	// whenever the fleet is between jobs, so an instantaneous read calls a
	// fully committed economy idle one tick and starving the next -- the same
	// trap TrackEPull documents on the energy side.
	const float sur = inc - Eco::MPull();
	gMSpareEma = 0.85f * gMSpareEma + 0.15f * ((sur > 0.f) ? sur : 0.f);
	gIncPrev = inc;
	gIncPrevAt = ai.frame;
}

// The metal rate a NEW consumer could actually be fed at: what nothing is
// spending, plus what we are already throwing away.
float SpareMetalRate()
{
	return gMSpareEma + OverflowM();
}

// Lathe capacity still worth buying: income x headroom minus the fleet --
// plus the income the compounding economy will have within the lookahead
// (apexearth 2026-08-23: idle cons were "not valuing the forward-looking
// compounding effect" of standing build power).
// WORK WE HAVE COMMITTED TO AND NOT BUILT, in metal. Live requests priced at
// what is left of them, so a queue of unstarted frames reads as demand for
// hands rather than as nothing at all.
float gBacklogVal = 0.f;
int   gBacklogFrame = -1;
int   gBacklogStamp = -1;
int   gBacklogRows = 0;   // unfinished rows behind gBacklogVal, for the bpgap line

float BacklogM()
{
	if ((gBacklogFrame == ai.frame) && (gBacklogStamp == gComStamp))
		return gBacklogVal;
	// Ledger COMING rows (flipped 2026-08-27): the orphaned-frame mass is
	// backlog too -- it is exactly the committed work gLive forgot.
	float m = 0.f;
	int rows = 0;
	for (uint i = 0; i < ComLen(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const float left = 1.f - ComProgress(i);
		if (left <= 0.f)
			continue;
		m += Catalog::gCostM[gComDef[i]] * left;
		++rows;
	}
	gBacklogFrame = ai.frame;
	gBacklogStamp = gComStamp;
	gBacklogVal = m;
	gBacklogRows = rows;
	return m;
}

// The structural-income EMA, for callers outside this file (the front
// budget publishes it as the team's minc-net lane; the gantry budget sums
// that lane). Functions are module-wide, market globals are not.
float StructuralIncomeEma()
{
	TrackIncome();
	return (gIncEma > 0.f) ? gIncEma : Eco::MInc();
}

int gBpGapLogAt = 0;

// The fraction of the fleet's lathe time energy permits: income plus ordered
// generation over pull, 1 when nothing throttles.
// Metal is being thrown away: the bank is full and income exceeds what the
// fleet draws. In that state metal is not the cost of anything, hands and
// energy are (canon game 2026-09-08: 34k of 65k metal made was wasted by
// minute 20 against an inactive opponent while 35 stall answers were held).
bool MetalWasting()
{
	return aiEconomyMgr.isMetalFull
		&& (Eco::MInc() > Eco::MPull());
}

float EFeedShare()
{
	const float pull = Eco::EPull();
	if (pull <= 0.01f)
		return 1.f;
	const float s = (Eco::EInc() + EMakeInFlight()) / pull;
	return (s < 0.f) ? 0.f : ((s > 1.f) ? 1.f : s);
}

float BPGap()
{
	TrackIncome();
	const float head = ai.GetTunable("apex_bp_headroom", TUNE_BP_HEADROOM);
	const float ahead = ai.GetTunable("apex_bp_lookahead", TUNE_BP_LOOKAHEAD);
	const float ecoP = EcoPowerM();
	const float futureInc = ecoP
			+ ((gIncGrowth > 0.f) ? gIncGrowth * ahead : 0.f);
	const float tgt = futureInc * ((head > 0.f) ? head : 1.15f);
	const float cap = BPCapacity();
	float gap = tgt - cap;
	// A bank climbing past half storage is deferred spend the standing
	// lathe already failed to serve (measured: 9.4k banked at 234 m/s
	// income with ~30 nanos - the income target alone reads "satisfied"
	// exactly when the backlog is worst).
	const float bank = Eco::MCur();
	const float st2 = Eco::MStor();
	float bankTerm = 0.f;
	if ((st2 > 1.f) && (bank > 0.5f * st2))
		bankTerm = (bank - 0.5f * st2) / 60.f;
	// Only the share energy lets the lathes run: a bank that fills because
	// the hands are e-throttled is not a hands shortage, and reading it as
	// one bought 3,200-E nano turrets into the stall that filled it.
	gap += bankTerm * EFeedShare();
	// AND THE WORK ALREADY ORDERED. Income headroom alone cannot see a queue:
	// order fifteen turrets and this number does not move, so the turrets come
	// out of expansion's hands instead of buying their own (apexearth: "we'll
	// need some more constructors built... ideally the brain is in charge of
	// detecting whether or not we have a proper balance"). Same horizon as the
	// bank clause above, and distinct from it -- bank is metal nothing spent,
	// backlog is work nothing built. Self-limiting: BPCapacity is subtracted
	// above, so the gap closes as the hands arrive.
	const float bl = ai.GetTunable("apex_bp_backlog_s", TUNE_BP_BACKLOG_S);
	const bool logNow = (ai.frame >= gBpGapLogAt);
	// The ledger walk stays off the path in the control arm; the log still
	// needs the raw number, so it is asked for on the logging frame only.
	const float rawBl = ((bl > 1.f) || logNow) ? BacklogM() : 0.f;
	float blTerm = 0.f;
	if (bl > 1.f)
		blTerm = rawBl / bl;
	// A FLOOR, NOT AN ADDEND. Added to the income clause the backlog was
	// swallowed whole: nameplate BPCapacity runs 4-6x actual income, so `net`
	// sits at -120 to -200 and no positive term survives it. Measured 196 of
	// 225 logged bpgap minutes at gap=0.0 -- and a constructor's whole
	// build-power gain is BPGap()*util (production.as), so hands were worth
	// nothing to buy while 6,020 metal of ordered work stood unbuilt and the
	// bank read 0%. Unfinished work is its own evidence and does not need the
	// income clause's permission. Still self-limiting: the backlog closes as
	// the hands arrive.
	if (gap < blTerm)
		gap = blTerm;
	const float gapM = (gap > 0.f) ? gap : 0.f;
	// EVERY CLAUSE SEPARATELY, once a minute. The three clauses are in the same
	// currency and nothing printed which of them carries the number, so a gap
	// that never closes could not be told from one that closes and reopens --
	// `net` is the income clause after capacity, and it is the only one that
	// can go negative.
	if (logNow) {
		gBpGapLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: bpgap gap=" + formatFloat(gapM, "", 0, 1)
			+ " tgt=" + formatFloat(tgt, "", 0, 1)
			+ " eco=" + formatFloat(ecoP, "", 0, 1)
			+ " grow=" + formatFloat(futureInc - ecoP, "", 0, 1)
			+ " cap=" + formatFloat(cap, "", 0, 1)
			+ " net=" + formatFloat(tgt - cap, "", 0, 1)
			+ " bank=" + formatFloat(bankTerm, "", 0, 1)
			+ " blog=" + formatFloat(blTerm, "", 0, 1)
			+ " rawM=" + int(rawBl)
			+ " rows=" + gBacklogRows
			+ " mInc=" + formatFloat(Eco::MInc(), "", 0, 1)
			+ " bank%=" + int((st2 > 1.f) ? (100.f * bank / st2) : -1.f));
	}
	return gapM;
}

// Metal income nothing is spending: the arithmetic case for more build
// capacity. A new builder's return includes the overflow it would capture --
// this is the closed-loop build-power term, not a model.
// apex-patch (local) 144 (spec docs/superpowers/specs/2026-12-19-apex-spend-bank-storage-design.md): the spare metal also counts the bank above apex_bank_floor of
// storage (user 2026-12-19: "expand eco, bp and units production more aggressively while metal is above 10% of total
// bots storage capacity"), spread over apex_bank_spend_s. With the floor at 0 this is today's rule exactly.
int gBkLogAt = 0;
int gBkFrame = -1;
bool gBkRich = false;
float gBkVal = 0.f;
float gBkSpare = 0.f;   // apex-patch (local) 148: the spare-bank term alone, m/s
// the income term as it was before 144: income over pull, real only once the bank is filling (80% of storage)
float OverflowLegacyM()
{
	const float bkOver = Eco::MInc() - Eco::MPull();
	if (bkOver <= 0.f)
		return 0.f;
	// Only real once the bank is filling; a draining bank absorbs the gap.
	const float bkSt = Eco::MStor();
	if ((bkSt > 1.f) && (Eco::MCur() < 0.8f * bkSt))
		return 0.f;
	return bkOver;
}

// one read of the tunables and the economy per frame: OverflowM is asked dozens of times a frame
void BkRefresh()
{
	if (gBkFrame == ai.frame)
		return;
	gBkFrame = ai.frame;
	const float bkF = ai.GetTunable("apex_bank_floor", TUNE_BANK_FLOOR);
	const float bkSt = Eco::MStor();
	const float bkLegacy = OverflowLegacyM();
	float bkSpare = 0.f;
	gBkRich = (bkF > 0.f) && (bkSt > 1.f) && (Eco::MCur() > bkF * bkSt);
	if (gBkRich) {
		const float bkS = ai.GetTunable("apex_bank_spend_s", TUNE_BANK_SPEND_S);
		bkSpare = (Eco::MCur() - bkF * bkSt) / ((bkS > 1.f) ? bkS : 60.f);
	}
	gBkVal = bkLegacy + bkSpare;
	gBkSpare = bkSpare;   // apex-patch (local) 148
	if ((bkF > 0.f) && (ai.frame >= gBkLogAt)) {
		gBkLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: bank-spend t=" + ai.teamId + " cur=" + int(Eco::MCur()) + " stor=" + int(bkSt)
			+ " floor=" + int(bkF * bkSt) + " spare=" + formatFloat(bkSpare, "", 0, 1) + " over=" + formatFloat(bkLegacy, "", 0, 1));
	}
}

//------------------------------------------------------------------------------
// apex-patch (local) 154 (spec docs/superpowers/specs/2026-12-19-apex-hands-rich-design.md): SPEND AN EARLY FLOAT ON HANDS
// (user 2026-12-19: "there seems to be too much metal being floated at the start"). At 3-5 min the seats pulled 8-18 m/s
// of 21-30 m/s income while the bank sat at its cap: the nameplate build power never read short, the army-share hold held
// the nanos and the constructor floor, and 147's converter floor took the builders.
//------------------------------------------------------------------------------
int gHrLogAt = 0;

// the bank is rich and the feature is on. BankRich is true from frame 0 (the full start bank), so this can be on at the
// start: intended
bool HandsRichOn()
{
	return (ai.GetTunable("apex_hands_rich", TUNE_HANDS_RICH) > 0.f) && BankRich();
}

// the metal pull (Eco::MPull, the economy manager's pull) is under apex_hands_pull_frac of the income
// (apex-patch (local) 251: the body is HandsRichPullToday; HandsRichPull below drops it while the spill rung 5 holds)
bool HandsRichPullToday()
{
	// apex-patch (local) 169: a nearly full bank buys whatever the pull is (the builder caps still apply)
	if (HandsRichOn() && (Eco::MStor() > 1.f) && (Eco::MCur() >= ai.GetTunable("apex_hands_full", TUNE_HANDS_FULL) * Eco::MStor()))
		return true;
	return HandsRichOn() && (Eco::MPull() < ai.GetTunable("apex_hands_pull_frac", TUNE_HANDS_PULL_FRAC) * Eco::MInc());
}

// apex-patch (local) 251 (spec 2026-12-22-apex-spill-rungs-design.md part 4, rung 5): OVERFLOW BUYS NANOS, NOT CONSTRUCTORS.
// While rung 2 is open (the spill flag has stood on for its minutes) and apex_spill_hands is on, the rich-bank pull stops
// at 180's floor: the constructors we own (ConsOwnedAny) are at or above the floor's want (BkwConWant). Below the floor, or
// with the floor off (want 0: nothing says what "above" is), the pull is today's. 180's own floor orders are another path
// and are kept. Cached per frame: ConsOwnedAny walks the owned defs and the readers ask many times a frame.
// ACCEPTED: ConsOwnedAny counts land, air and T2 hands together, the floor's want is per kind (spec text).
// ACCEPTED: ConsOwnedAny also counts rezzers, assist-only hands, sea hands and gCostM<=1 units and subtracts 229's outpost
// constructors, while the floor's own per-kind count (BkwConCount) does not: e.g. 3 air hands and 0 land can refuse the pull,
// and land hands then come only from 180's floor orders, one at a time.
int gSphFrame = -1;
bool gSphRefuse = false;
bool SphRefusesCons()
{
	if (gSphFrame == ai.frame)
		return gSphRefuse;
	gSphFrame = ai.frame;
	gSphRefuse = false;
	if (ai.GetTunable("apex_spill_hands", TUNE_SPILL_HANDS) <= 0.f)
		return false;
	if (!RungOpen(2))
		return false;
	const int sphWant = BkwConWant();
	gSphRefuse = (sphWant > 0) && (ConsOwnedAny() >= sphWant);
	return gSphRefuse;
}

bool HandsRichPull()
{
	const bool sphToday = HandsRichPullToday();
	return sphToday && !SphRefusesCons();
}

void HandsRichLog()
{
	if (!HandsRichOn() || (ai.frame < gHrLogAt))
		return;
	gHrLogAt = ai.frame + 30 * SECOND;
	int hrNanos = 0;
	const array<int>@ hrOwn = OwnedDefs();
	for (uint hrI = 0; hrI < hrOwn.length(); ++hrI)
		if (IsNanoTurret(hrOwn[hrI]))
			hrNanos += gOwnCount[uint(hrOwn[hrI])];
	const bool hrPause = HandsRichConvPause();   // apex-patch (local) 165: evaluated first, it sets the why
	string sphWhy = gHcpWhy;
	if (!hrPause && HandsRichPullToday() && SphRefusesCons())
		sphWhy = "spill-nanos";   // apex-patch (local) 251: the pull would buy, rung 5 says nanos
	AiLog(Factory::T() + "apex: hands-rich t=" + ai.teamId + " cur=" + int(Eco::MCur()) + " stor=" + int(Eco::MStor())
		+ " inc=" + formatFloat(Eco::MInc(), "", 0, 1) + " pull=" + formatFloat(Eco::MPull(), "", 0, 1)
		+ " cons=" + ConsOwnedAny() + " nanos=" + hrNanos + " on=1 buy=" + (HandsRichPull() ? 1 : 0)
		+ " convPause=" + (hrPause ? 1 : 0) + " why=" + sphWhy);   // apex-patch (local) 165; 251: sphWhy
}
bool BankRich()
{
	BkRefresh();
	return gBkRich;
}

float OverflowM()
{
	BkRefresh();
	return gBkVal;
}

// apex-patch (local) 148: 144's spare-bank term alone: (MCur - floor x MStor) / apex_bank_spend_s, m/s; 0 unless BankRich
float BkSpareM()
{
	BkRefresh();
	return gBkSpare;
}

//------------------------------------------------------------------------------
// apex-patch (local) 214 (spec docs/superpowers/specs/2026-12-21-apex-float-aggression-design.md): A SEAT THAT FLOATS (user 2026-12-21:
// "we are wasting metal in that game, our aggression should increase ... all factories producing and sending units to the front").
// Floating starts when the metal bank has been at apex_float_on of storage for apex_float_on_s and ends under apex_float_off. Read by
// production (every plant works, the cycles), the spam send, the plant retire law and the team push; published to the team.
//------------------------------------------------------------------------------
const string TV_FLGON = "flgon";   // 1 while this seat floats, else 0
const string TV_FLGK = "flgk";     // its metal bank, share of storage
int gFlgFrame = -1;
bool gFlgOn = false;
int gFlgOverAt = -1;
int gFlgPubAt = 0;

void FlgRefresh()
{
	if (gFlgFrame == ai.frame)
		return;
	gFlgFrame = ai.frame;
	if (ai.GetTunable("apex_float_aggr", TUNE_FLOAT_AGGR) <= 0.f) {
		gFlgOn = false;
		gFlgOverAt = -1;
		return;
	}
	const float flgSt = Eco::MStor();
	const float flgShare = (flgSt > 1.f) ? (Eco::MCur() / flgSt) : 0.f;
	if (!gFlgOn) {
		if ((ai.frame >= int(ai.GetTunable("apex_float_from_s", TUNE_FLOAT_FROM_S)) * SECOND)   // ACCEPTED: the start bank is full and is not thrown away
			&& (flgShare >= ai.GetTunable("apex_float_on", TUNE_FLOAT_ON))) {
			if (gFlgOverAt < 0) {
				gFlgOverAt = ai.frame;
			} else if (ai.frame - gFlgOverAt >= int(ai.GetTunable("apex_float_on_s", TUNE_FLOAT_ON_S)) * SECOND) {
				gFlgOn = true;
				AiLog(Factory::T() + "apex: float-aggr t=" + ai.teamId + " ev=on bank=" + int(Eco::MCur()) + " stor=" + int(flgSt));
			}
		} else {
			gFlgOverAt = -1;
		}
	} else if (flgShare < ai.GetTunable("apex_float_off", TUNE_FLOAT_OFF)) {
		gFlgOn = false;
		gFlgOverAt = -1;
		AiLog(Factory::T() + "apex: float-aggr t=" + ai.teamId + " ev=off bank=" + int(Eco::MCur()) + " stor=" + int(flgSt));
	}
	if (ai.frame >= gFlgPubAt) {
		gFlgPubAt = ai.frame + 5 * SECOND;
		ai.PublishTeamValue(TV_FLGON, gFlgOn ? 1.f : 0.f);
		ai.PublishTeamValue(TV_FLGK, flgShare);
	}
}

// this seat floats now
bool FloatOn()
{
	FlgRefresh();
	return gFlgOn;
}

// THE BANK IS PINNED: we are producing more energy than we consume, right now,
// whatever the surplus arithmetic says.
//
// `income - pull` measured 782-2,249 e/s in a game whose own excess counter
// says ~31,000 e/s was thrown away (Red Comet 1v1 +100%: 46% and 56% of all
// energy produced, wasted). Pull is DEMAND, and a fleet of 250 nano turrets
// asks for energy it is not drawing -- so the difference understates the waste
// by more than an order of magnitude, and the converter want priced a 600 e/s
// machine against a 1,000 e/s surplus that one order exhausted. That is why
// the fleet stalled at 11-13 while half the grid was lost.
//
// A full bank cannot be mistaken in the same way: it means the next converter
// runs at its FULL capacity until it stops being full. And it is self-limiting
// -- absorb enough and the pin breaks, and the ordinary surplus pricing takes
// over again. No threshold on how much waste is too much, and no cap on the
// fleet; the same shape SlackFrac uses on the metal side.
// ...AND THE ENERGY FILLING IT IS OURS. An ally's periodic overflow tops the
// bank up for a moment, this read full, and the converter want bought for
// energy we do not make (apexearth: "1 team is overflowing into the other team
// periodically... we're getting tricked into making more converters"). Full
// means what we make exceeds what we use; the engine's own usage says so.
bool EnergyPinned()
{
	const float st = Eco::EStor();
	// Full is the share level: above it the engine sends the rest to allies,
	// so with teammates the bank never reaches 98%.
	float full = aiEconomyMgr.energy.share - 0.02f;
	if ((full > 0.98f) || (full < 0.5f))
		full = 0.98f;
	return (st > 1.f) && (Eco::ECur() >= full * st)
			&& (Eco::EInc() >= aiEconomyMgr.energy.usage);
}

// apex-patch (local) 147 (spec docs/superpowers/specs/2026-12-19-apex-energy-to-slider-design.md): hold energy at the
// conversion slider. His 12-19 game: banks at 10,800-21,000 (95-99%) with 700-4,474 E/s of excess and 5-8 T1 converters
// reclaimed a seat, because a T1 hand's only converter was obsolete beside the T2 one and the converter want waited on
// a surplus the bank had already hidden. While the bank averages above mmLevel plus a band, converters are a floor.
const int CV_FLOOR = 9100;   // spotId of the floor want: the hoist and the executor read it
const int CV_GUNSTORE = 9101;   // apex-patch (local) 244: spotId of a tracked super-gun storage want: the hoist and the executor read it
const int EN_REACTOR = 9102;   // apex-patch (local) 239: spotId of the reactor floor want: the hoist reads it (9101 is 244's)
array<float> gCvfBankS(20, 0.f);
array<float> gCvfExcS(20, 0.f);
int gCvfAt = -999999;
int gCvfIdx = 0;
int gCvfN = 0;
float gCvfBank = 0.f;   // 20 s average of ECur / EStor
float gCvfExc = 0.f;    // 20 s average of the excess, E/s
bool gCvfOn = false;
int gCvfLogAt = 0;

bool ConvFloorEnabled()
{
	return ai.GetTunable("apex_conv_floor", TUNE_CONV_FLOOR) > 0.f;
}

void ConvFloorLog()
{
	AiLog("apex: conv-floor t=" + ai.teamId
		+ " bank%=" + int(100.f * gCvfBank)
		+ " level=" + formatFloat(ConvLevel(), "", 0, 2)
		+ " excess=" + int(gCvfExc)
		+ " cap=" + int(ConvCapE())
		+ " want=" + int(ConvCapE() + gCvfExc)
		+ " inflight=" + int(ConvCapInFlight())
		+ (gCvfOn ? " on" : " off"));
}

//------------------------------------------------------------------------------
// apex-patch (local) 247 (spec docs/superpowers/specs/2026-12-22-apex-spill-sink-design.md) part 1: THE SPILL FLAG. A 30 s EMA of the seat's
// metal bank fraction, stepped at most once a second by whoever asks (ConvFloorTick is lazy and returns early with the floor off, so the
// flag steps itself). On at apex_spill_on, off under apex_spill_off, its last state between. MStor <= 1 reads 0. 0 = never on.
//------------------------------------------------------------------------------
// ACCEPTED: the flag reads this seat's own bank; its overflow may only be filling an ally's, so converters pause a little early (Alex chose the seat trigger)
float gSpEma = 0.f;
int gSpAt = -1;
bool gSpOn = false;
int gSpLogAt = 0;
int gSpPaused = 0;      // converter elections refused while spilling, since the last spill-conv line (part 2)
string gSpPick = "gap"; // the plant class FactoryNanoShort picked (part 4)
int gSpOnAt = -1;       // apex-patch (local) 248: the frame the flag last turned on, -1 while off (the spill clock)
array<bool> gSprOpen(5, false);   // apex-patch (local) 248: the last logged open state of rung n (index 2..4)

bool SpillSwitch()
{
	return ai.GetTunable("apex_spill", TUNE_SPILL) > 0.f;
}

void SpillTick()
{
	if (!SpillSwitch()) {
		gSpOn = false;
		gSpEma = 0.f;
		gSpAt = -1;
		gSpOnAt = -1;   // apex-patch (local) 248
		SprLogTick();   // apex-patch (local) 248: a runtime switch-off logs the rungs closed
		return;
	}
	if ((gSpAt >= 0) && (ai.frame < gSpAt + SECOND))
		return;
	// the EMA starts at 0 on purpose (the bank is full at frame 0), so the flag takes about 70 s to turn on from a full bank
	const float spSt = Eco::MStor();
	const float spFrac = (spSt > 1.f) ? (Eco::MCur() / spSt) : 0.f;
	// the first step moves the EMA one second's worth; a reader back after a silence steps by the time gone, at most the whole 30 s
	float spK = (gSpAt < 0) ? (1.f / 30.f) : (float(ai.frame - gSpAt) / float(SECOND) / 30.f);
	if (spK > 1.f)
		spK = 1.f;
	gSpAt = ai.frame;
	gSpEma += (spFrac - gSpEma) * spK;
	const bool spWas = gSpOn;
	if (gSpEma >= ai.GetTunable("apex_spill_on", TUNE_SPILL_ON))
		gSpOn = true;
	else if (gSpEma < ai.GetTunable("apex_spill_off", TUNE_SPILL_OFF))
		gSpOn = false;
	// apex-patch (local) 248: the spill clock starts when the flag turns on and resets when it turns off
	// ACCEPTED: a bank dipping under the off line resets the clock, so the rungs close and reopen only after their minutes again; reopening late costs at most that many minutes of spill
	if (gSpOn && !spWas)
		gSpOnAt = ai.frame;
	else if (!gSpOn)
		gSpOnAt = -1;
	if ((gSpOn != spWas) || (gSpOn && (ai.frame >= gSpLogAt))) {
		gSpLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: spill t=" + ai.teamId + " " + (gSpOn ? "on" : "off") + " ema=" + formatFloat(gSpEma, "", 0, 2)
			+ " cur=" + int(Eco::MCur()) + " stor=" + int(spSt) + " min=" + formatFloat(SpillMin(), "", 0, 1));
		if (gSpOn)
			AiLog(Factory::T() + "apex: spill-conv t=" + ai.teamId + " asks=" + gSpPaused);
		gSpPaused = 0;
	}
	SprLogTick();   // apex-patch (local) 248
}

bool SpillOn()
{
	SpillTick();
	return gSpOn;
}

bool SpillConvStop()
{
	return SpillOn() && (ai.GetTunable("apex_spill_conv_stop", TUNE_SPILL_CONV_STOP) > 0.f);
}

bool SpillENow()
{
	return SpillOn() && (ai.GetTunable("apex_spill_e_now", TUNE_SPILL_E_NOW) > 0.f);
}

bool SpillNano()
{
	return SpillOn() && (ai.GetTunable("apex_spill_nano", TUNE_SPILL_NANO) > 0.f);
}

// apex-patch (local) 248 (spec 2026-12-22-apex-spill-rungs-design.md part 0): THE SPILL CLOCK. Minutes since the flag last turned on, 0 while off.
// Read without stepping the flag (callers that need it fresh ask SpillOn() first, as RungOpen does).
float SpillMin()
{
	if (!gSpOn || (gSpOnAt < 0))
		return 0.f;
	return float(ai.frame - gSpOnAt) / float(MINUTE);
}

// the rung's own switch: 2 is apex_spill_plants, 3 is apex_spill_front (249), 4 is apex_spill_outposts (250)
bool SprSwitch(int sprN)
{
	if (sprN == 2)
		return ai.GetTunable("apex_spill_plants", TUNE_SPILL_PLANTS) > 0.f;
	if (sprN == 3)   // apex-patch (local) 249
		return ai.GetTunable("apex_spill_front", TUNE_SPILL_FRONT) > 0.f;
	if (sprN == 4)   // apex-patch (local) 250
		return ai.GetTunable("apex_spill_outposts", TUNE_SPILL_OUTPOSTS) > 0.f;
	return false;
}

float SprMinFor(int sprN)
{
	if (sprN == 2)
		return ai.GetTunable("apex_spill_rung2_min", TUNE_SPILL_RUNG2_MIN);
	if (sprN == 3)
		return ai.GetTunable("apex_spill_rung3_min", TUNE_SPILL_RUNG3_MIN);
	return ai.GetTunable("apex_spill_rung4_min", TUNE_SPILL_RUNG4_MIN);
}

// rung n (2..4) is open: the flag is on, has stood on for its minutes, and the rung's own switch is on. Closed whenever the flag is off.
bool RungOpen(int sprN)
{
	if ((sprN < 2) || (sprN > 4) || !SprSwitch(sprN))
		return false;
	return SpillOn() && (SpillMin() >= SprMinFor(sprN));
}

// the open state read without stepping the flag again (SpillTick calls this after its own step)
bool SprOpenNow(int sprN)
{
	return (sprN >= 2) && (sprN <= 4) && SprSwitch(sprN) && gSpOn && (SpillMin() >= SprMinFor(sprN));
}

// `rung=N open|closed` once on each change
void SprLogTick()
{
	for (int sprN = 2; sprN <= 4; ++sprN) {
		const bool sprNow = SprOpenNow(sprN);
		if (sprNow == gSprOpen[sprN])
			continue;
		gSprOpen[sprN] = sprNow;
		AiLog(Factory::T() + "apex: spill-rung t=" + ai.teamId + " rung=" + sprN + (sprNow ? " open" : " closed") + " min=" + formatFloat(SpillMin(), "", 0, 1));
	}
}

// where ConvUseE reads the converters' draw from (the nanowant log, part 3)
string SpillCvSrc()
{
	if (Eco::gOn && (Eco::gConvUse >= 0.f))
		return "posed";
	if ((ai.GetTeamRulesParam("mmUse", -1.f) >= 0.f) && (ai.GetTunable("apex_e_realize", TUNE_E_REALIZE) > 0.f))
		return "mmUse";
	return "fallback";
}

//------------------------------------------------------------------------------
// apex-patch (local) 164 (spec docs/superpowers/specs/2026-12-19-apex-conv-slider-design.md): BUILD CONVERTERS UNTIL THE BANK SITS AT THE
// SLIDER (user 2026-12-19: "converters should be built until energy conversion slider is hit, they will turn off themselves"). Isthmus
// t8: bank 96% against a 0.75 slider, floor excess=2084, 158's conv-tier gap=-600, bankRefused=262, nothing in flight. The two figures
// were different measures: the floor log's excess is the raw 20 s average, the tier log's gap had ConvCapInFlight() taken off it, and
// that sum counts a converter with a hand on it at its FULL capacity from the first second (a frame at 2% reads as 100%). Every sizing
// question now reads ConvSizeGap(): one gap, and in-flight capacity is taken off it the same way everywhere.
//------------------------------------------------------------------------------
bool ConvSliderOn()
{
	return ConvFloorEnabled() && (ai.GetTunable("apex_conv_slider", TUNE_CONV_SLIDER) > 0.f);
}
float gCvsBank = -1.f;   // 30 s EMA of ECur / EStor
float gCvsSent = 0.f;    // 10 s EMA of energy.sent, E/s
int gCvsHiS = 0;         // seconds the bank EMA has stood at 0.90 or more
int gCvsLowS = 0;        // seconds the bank EMA has stood at or under slider + margin
bool gCvsShort = false;
int gCvsLogAt = 0;
void ConvSliderTick(float cvsFrac)
{
	if (!ConvSliderOn()) {
		gCvsShort = false;
		gCvsBank = -1.f;
		gCvsSent = 0.f;   // apex-patch (local) 164 review: everything resets with the tunable off
		gCvsHiS = 0;
		gCvsLowS = 0;
		return;
	}
	const float cvsLevel = ConvLevel();
	if (gCvsBank < 0.f)
		gCvsBank = cvsLevel;   // 164 review: seeded at the slider, so frame zero's full bank is not a first sample
	gCvsBank += (cvsFrac - gCvsBank) / 30.f;
	gCvsSent += (aiEconomyMgr.energy.sent - gCvsSent) / 10.f;
	const bool cvsLate = ai.frame >= int(ai.GetTunable("apex_conv_slider_from_s", TUNE_CONV_SLIDER_FROM_S)) * SECOND;
	gCvsHiS = (cvsLate && (gCvsBank >= 0.9f)) ? (gCvsHiS + 1) : 0;
	const bool cvsBank = cvsLate && (gCvsBank > cvsLevel + ai.GetTunable("apex_conv_slider_margin", TUNE_CONV_SLIDER_MARGIN));
	gCvsLowS = cvsBank ? 0 : (gCvsLowS + 1);
	const bool cvsWas = gCvsShort;
	string cvsWhy = "bank";
	if (cvsBank)
		gCvsShort = true;   // sent is logged, not a trigger
	else if (gCvsShort && (!cvsLate || (gCvsLowS >= 60))) {
		gCvsShort = false;
		cvsWhy = "clear";
	}
	if ((gCvsShort != cvsWas) || (gCvsShort && (ai.frame >= gCvsLogAt))) {
		gCvsLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: conv-slider t=" + ai.teamId + " bank=" + formatFloat(gCvsBank, "", 0, 2) + " level="
			+ formatFloat(cvsLevel, "", 0, 2) + " sent=" + int(gCvsSent) + " short=" + (gCvsShort ? 1 : 0) + " minN=" + ConvMinN()
			+ " why=" + cvsWhy);
	}
}
// converters of a tier in flight at least: two once the bank has stood at 0.90 for 60 s while short
int ConvMinN()
{
	return (gCvsShort && (gCvsHiS >= 60)) ? 2 : 1;
}
// THE gap every sizing rule reads (before anything in flight is taken off): the floor's excess, and while short the larger of what
// is shipped and one unit of capacity
float ConvSizeGap()
{
	if (!gCvsShort)
		return gCvfExc;
	float cvgG = gCvfExc;
	if (gCvsSent > cvgG)
		cvgG = gCvsSent;
	float cvgU = ConvUnitCap(2);
	if (cvgU <= 0.f)
		cvgU = ConvUnitCap(1);
	return (cvgU > cvgG) ? cvgU : cvgG;
}

// The one 1 s sampler. A reader that comes back after 20 s of silence starts the window over.
void ConvFloorTick()
{
	if (!ConvFloorEnabled()) {
		gCvfOn = false;
		gCvfN = 0;
		gCvsShort = false;   // 164
		return;
	}
	ConvTierLog();   // apex-patch (local) 156
	if (ai.frame < gCvfAt + SECOND)
		return;
	if (ai.frame > gCvfAt + 20 * SECOND) {
		gCvfN = 0;
		gCvfIdx = 0;
	}
	gCvfAt = ai.frame;
	const float cvfSt = Eco::EStor();
	const float cvfFrac = (cvfSt > 1.f) ? (Eco::ECur() / cvfSt) : 0.f;
	float cvfX = aiEconomyMgr.energy.excess;
	if (cvfX < 0.f)
		cvfX = 0.f;
	if (ESurpSentOn()) {
		const float cvfEs = ESurplusNowE();   // apex-patch (local) 155: excess + sent, no 98% gate
		if (cvfEs > cvfX)
			cvfX = cvfEs;
	} else if (cvfFrac >= 0.98f) {
		const float cvfSp = Eco::EInc() - Eco::EPull();
		if (cvfSp > 0.f)
			cvfX += cvfSp;
	}
	gCvfBankS[gCvfIdx] = cvfFrac;
	gCvfExcS[gCvfIdx] = cvfX;
	gCvfIdx = (gCvfIdx + 1) % 20;
	if (gCvfN < 20)
		++gCvfN;
	float cvfSumB = 0.f, cvfSumX = 0.f;
	for (int cvfK = 0; cvfK < gCvfN; ++cvfK) {
		cvfSumB += gCvfBankS[cvfK];
		cvfSumX += gCvfExcS[cvfK];
	}
	gCvfBank = cvfSumB / float(gCvfN);
	gCvfExc = cvfSumX / float(gCvfN);
	ConvSliderTick(cvfFrac);   // apex-patch (local) 164
	const float cvfLevel = ConvLevel();
	const bool cvfWas = gCvfOn;
	if (!gCvfOn && (gCvfN >= 10)
		&& (gCvfBank > cvfLevel + ai.GetTunable("apex_conv_floor_band", TUNE_CONV_FLOOR_BAND)))
		gCvfOn = true;
	else if (gCvfOn && (gCvfBank <= cvfLevel))
		gCvfOn = false;
	if ((gCvfOn != cvfWas) || (ai.frame >= gCvfLogAt)) {
		gCvfLogAt = ai.frame + 30 * SECOND;
		ConvFloorLog();
	}
	ConvLapseTick();   // apex-patch (local) 156
}

//------------------------------------------------------------------------------
// apex-patch (local) 155 (spec docs/superpowers/specs/2026-12-19-apex-energy-sent-design.md): CONVERT THE ENERGY WE SHIP AWAY
// (user 2026-12-19: "energy is still being wasted"). A near-full bank leaves for allies as `sent`, not `excess`, so 147's
// floor and the converter rule read zero surplus while metal sat at 0 and energy at 80-96%; energy kept winning the election.
// ESurplusE is gen-wasting's own measure (price.as TrackEPull: excess + sent, smoothed), not a second one.
//------------------------------------------------------------------------------
int gEsLogAt = 0;

bool ESurpSentOn()
{
	return ai.GetTunable("apex_e_surplus_sent", TUNE_E_SURPLUS_SENT) > 0.f;
}

float ESurplusE()
{
	TrackEPull();
	return (gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma;
}

// what the engine throws away or ships right now: the smoothed surplus lags a converter that has just started running
float ESurplusNowE()
{
	const float esnX = aiEconomyMgr.energy.excess + aiEconomyMgr.energy.sent;
	const float esnS = ESurplusE();
	return (esnX < esnS) ? ((esnX > 0.f) ? esnX : 0.f) : esnS;
}

// metal is the shortage: out of feed, or under 144's 10% bank floor
bool EMetalShortNow()
{
	return MetalShort(0.f) || !BankRich();
}

// while metal is short, one converter per tier at a time (ordered or framed)
// converters of a tier ordered or framed, not counting an order with no worker for over a minute (a stuck one)
int ConvSerialInFlight(int sfTier)
{
	int sfN = 0;
	for (uint sfI = 0; sfI < Requests::gLive.length(); ++sfI) {
		IUnitTask@ sfT = Requests::gLive[sfI];
		if ((sfT is null) || sfT.IsDead() || (sfT.buildDef is null))
			continue;
		if (ConvFloorTier(int(sfT.buildDef.id)) != sfTier)
			continue;
		if ((Requests::Workers(sfT) == 0) && (ai.frame - Requests::gLiveAt[sfI] > 60 * SECOND))
			continue;
		++sfN;
	}
	return sfN;
}

// apex-patch (local) 165 (spec docs/superpowers/specs/2026-12-19-apex-hands-conv-pause-design.md): 154's converter pause holds only while
// hands are being bought and no energy is wasted. The builder-buying readers (budget, eta, production) keep HandsRichOn.
// gCvsShort and ESurplusE do not read this, so there is no loop.
string gHcpWhy = "pulled";
bool HandsRichConvPause()
{
	gHcpWhy = "pulled";
	if (!HandsRichOn())
		return false;
	if (ai.GetTunable("apex_hands_conv_pause", TUNE_HANDS_CONV_PAUSE) <= 0.f) {
		gHcpWhy = "buying";
		return true;   // off: the old pause
	}
	if (!HandsRichPull())
		return false;
	gHcpWhy = "wasting";
	if (gCvsShort || (ESurplusE() >= ConverterUnitE()))
		return false;
	gHcpWhy = "buying";
	return true;
}

bool ConvSerialNow()
{
	if (HandsRichConvPause())   // apex-patch (local) 165
		return false;   // 154 pauses converting
	return (ai.GetTunable("apex_conv_serial", TUNE_CONV_SERIAL) > 0.f) && EMetalShortNow();
}

bool ConvSerialBlocked(int csTier)
{
	if ((csTier <= 0) || !ConvSerialNow())
		return false;
	// a gap under the floor's 30 E/s keeps the old one per tier
	const bool csGap = ConvGapCapOn() && (gCvsShort || ((ConvSizeGap() - ConvCapInFlight()) >= 30.f));   // 164: one gap
	return ConvSerialInFlight(csTier) >= (csGap ? ConvGapCap(csTier) : 1);   // apex-patch (local) 158
}

// unconverted energy is the shortage: no new energy while it stands above one converter, a stall aside
bool EHeldUnconv()
{
	if (ai.GetTunable("apex_e_hold_unconv", TUNE_E_HOLD_UNCONV) <= 0.f)
		return false;
	if (HandsRichConvPause() || !EMetalShortNow() || HardEStall())   // apex-patch (local) 165
		return false;
	if (gCvsShort)
		return false;   // apex-patch (local) 164: the bank is above the slider, so energy is not held for converters; they are built
	return (ESurplusE() - ConvCapInFlight()) >= ConverterUnitE();
}

void ESurplusLog()
{
	if (ai.frame < gEsLogAt)
		return;
	gEsLogAt = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: e-surplus t=" + ai.teamId + " excess=" + int(aiEconomyMgr.energy.excess) + " sent="
		+ int(aiEconomyMgr.energy.sent) + " unconv=" + int(ESurplusE() - ConvCapInFlight()) + " conv-cap=" + int(ConvCapE())
		+ " inflight=" + int(ConvCapInFlight()) + " metal-short=" + (EMetalShortNow() ? 1 : 0) + " energy-held="
		+ (EHeldUnconv() ? 1 : 0));
}
bool ConvFloorOn()
{
	ConvFloorTick();
	return gCvfOn;
}

// No converter is eaten while the bank averages above the slider.
bool ConvFloorEatBlock()
{
	ConvFloorTick();
	return ConvFloorEnabled() && (gCvfN > 0) && (gCvfBank > ConvLevel());
}

// 2 = an advanced converter (T2 hands), 1 = a basic one, 0 = neither (the T3 converter keeps its own pricing)
int ConvFloorTier(int cvfD)
{
	const float cvfC = Catalog::gConvCapacity[cvfD];
	if (cvfC >= 1500.f)
		return 0;
	if (cvfC >= 300.f)
		return 2;
	return (cvfC > 0.f) ? 1 : 0;
}

//------------------------------------------------------------------------------
// apex-patch (local) 156 (spec docs/superpowers/specs/2026-12-19-apex-conv-tier-safe-clear-design.md): T2 CONVERTERS FIRST, AND
// A T1 CONVERTER REPLACED ONCE THEY COVER IT (user 2026-12-19: "a lot of T1 converters that are not being replaced by T2").
// The floor handed every T1 hand a T1 converter (t5: 342 armmakr orders against 59 advanced), T2 lost on rent, and 147's
// no-eat rule held every T1 converter all game.
//------------------------------------------------------------------------------
bool ConvT2FirstOn()
{
	return ai.GetTunable("apex_conv_t2_first", TUNE_CONV_T2_FIRST) > 0.f;
}

// a completed mobile builder of ours that can place an advanced land converter
bool ConvBuildsT2(int ctD)
{
	const array<int>@ ctL = Catalog::BuildsOf(ctD);
	for (uint ctI = 0; ctI < ctL.length(); ++ctI) {
		const int ctB = ctL[ctI];
		if (Catalog::gAvailable[ctB] && !Catalog::gMobile[ctB] && !Catalog::gFloater[ctB] && !Catalog::gSub[ctB]
			&& (ConvFloorTier(ctB) == 2))
			return true;
	}
	return false;
}

// completed land converters by tier (finished units only), the most T1 capacity the seat has stood, and whether a T2 hand
// stands; once a frame
int gCtAt = -1;
bool gCtSeat = false;
float gCvT1 = 0.f;
float gCvT2 = 0.f;
float gCvPeak1 = 0.f;
float gCvPend = 0.f;
int gCvN1 = 0;
int gCvN2 = 0;
void ConvTierRefresh()
{
	if (gCtAt == ai.frame)
		return;
	gCtAt = ai.frame;
	gCvT1 = 0.f;
	gCvT2 = 0.f;
	gCvPend = 0.f;
	gCvN1 = 0;
	gCvN2 = 0;
	for (int ctD = 1; (ctD <= Catalog::gDefCount) && (ctD < int(gOwnCount.length())); ++ctD) {
		const int ctN = gOwnCount[uint(ctD)];
		if (ctN <= 0)
			continue;
		if (Catalog::gMobile[ctD])
			continue;
		if (Catalog::gFloater[ctD] || Catalog::gSub[ctD])
			continue;
		const int ctT = ConvFloorTier(ctD);
		if (ctT == 1) {
			gCvT1 += Catalog::gConvCapacity[ctD] * float(ctN);
			gCvN1 += ctN;
		} else if (ctT == 2) {
			gCvT2 += Catalog::gConvCapacity[ctD] * float(ctN);
			gCvN2 += ctN;
		}
	}
	if (gCvT1 > gCvPeak1)
		gCvPeak1 = gCvT1;
	// a T1 already claimed for reclaim stays standing until it dies: its capacity is booked at once
	for (uint ctJ = 0; ctJ < gOwnConv.length(); ++ctJ) {
		CCircuitUnit@ ctU = gOwnConv[ctJ];
		if ((ctU is null) || (ctU.circuitDef is null))
			continue;
		const int ctC = int(ctU.circuitDef.id);
		if (Catalog::gFloater[ctC] || Catalog::gSub[ctC] || (ConvFloorTier(ctC) != 1))
			continue;
		if (ReclaimClaimed(ctU.id, ctU.id))
			gCvPend += Catalog::gConvCapacity[ctC];
	}
}

// a T2 hand of ours that is not on field duty and reaches the converter site within the floor's walk limit
int gCtSeatAt = 0;
bool ConvSeatCon()
{
	if (ai.frame < gCtSeatAt)
		return gCtSeat;
	gCtSeatAt = ai.frame + 30;
	gCtSeat = false;
	const float scWalk = ai.GetTunable("apex_conv_floor_walk_s", TUNE_CONV_FLOOR_WALK_S);
	for (uint scI = 0; !gCtSeat && (scI < gWorkers.length()); ++scI) {
		CCircuitUnit@ scU = gWorkers[scI];
		if ((scU is null) || (scU.circuitDef is null))
			continue;
		if (!ConvBuildsT2(int(scU.circuitDef.id)) || CrewIsField(scU))
			continue;
		if (WalkSecTo(scU, EcoSiteFor(scU)) <= scWalk)
			gCtSeat = true;
	}
	return gCtSeat;
}

// T2-first lapses for the seat after 90 s of a short floor with no advanced converter ordered and none more standing, and
// is armed again once one is ordered (the floor then gives every hand a converter as before)
bool gCtLapse = false;
int gCtStuckAt = 0;
int gCtLastN2 = 0;
void ConvLapseTick()
{
	if (!ConvT2FirstOn()) {
		gCtLapse = false;
		gCtStuckAt = 0;
		return;
	}
	ConvTierRefresh();
	const bool ltOrd = ConvFloorInFlight(2) > 0;
	if (gCvN2 > gCtLastN2)
		gCtStuckAt = 0;
	gCtLastN2 = gCvN2;
	if (gCtLapse) {
		if (ltOrd) {
			gCtLapse = false;
			gCtStuckAt = 0;
			AiLog(Factory::T() + "apex: conv-tier t=" + ai.teamId + " rearm t2=" + gCvN2 + " lapse=0");
		}
		return;
	}
	if (ltOrd || !ConvSeatCon() || !ConvFloorShortRaw()) {
		gCtStuckAt = 0;
		return;
	}
	if (gCtStuckAt == 0) {
		gCtStuckAt = ai.frame + 1;
		return;
	}
	if (ai.frame - gCtStuckAt >= 90 * SECOND) {
		gCtLapse = true;
		AiLog(Factory::T() + "apex: conv-tier t=" + ai.teamId + " t1=" + gCvN1 + " t2=" + gCvN2 + " t2cap=" + int(gCvT2)
			+ " floorT1=1 lapse=1");
	}
}
// T2 comes first on this seat: on, and a T2 hand of ours can raise an advanced converter
bool ConvT2Only()
{
	if (!ConvT2FirstOn() || gCtLapse)
		return false;
	return ConvSeatCon();
}

// 147's no-eat rule still holds a T1 converter unless a completed T2 capacity covers what has been eaten of the T1s, what
// is approved this frame, and this one (144's peak rule)
bool ConvReplaceFits(int crD)
{
	if (ai.GetTunable("apex_conv_replace", TUNE_CONV_REPLACE) <= 0.f)
		return false;
	if ((ConvFloorTier(crD) != 1) || Catalog::gFloater[crD] || Catalog::gSub[crD])
		return false;
	ConvTierRefresh();
	return (gCvPeak1 - gCvT1 + gCvPend + Catalog::gConvCapacity[crD]) <= gCvT2;
}

// the booking form: true = held; false = go, and its capacity counts against the cover for the rest of the frame
bool ConvReplaceHold(int crD)
{
	if (!ConvReplaceFits(crD))
		return true;
	gCvPend += Catalog::gConvCapacity[crD];
	return false;
}

// energy per build cell of the densest basic converter there is: what a T2 hand's rent is measured against
float gCvRefCell = 0.f;
float ConvT1RefCell()
{
	if (gCvRefCell > 0.f)
		return gCvRefCell;
	float crBest = 0.f;
	for (int crD = 1; crD <= Catalog::gDefCount; ++crD) {
		if (!Catalog::gAvailable[crD] || Catalog::gMobile[crD] || Catalog::gFloater[crD] || Catalog::gSub[crD]
			|| (ConvFloorTier(crD) != 1))
			continue;
		const float crPer = Catalog::gConvCapacity[crD] / float((Catalog::gAreaCells[crD] > 0) ? Catalog::gAreaCells[crD] : 1);
		if (crPer > crBest)
			crBest = crPer;
	}
	gCvRefCell = crBest;
	return crBest;
}

//------------------------------------------------------------------------------
// apex-patch (local) 158 (spec docs/superpowers/specs/2026-12-19-apex-conv-gap-cap-design.md): CONVERTER THROUGHPUT SIZED TO THE GAP
// (Isthmus 12-19, 25 min: 18,772 / 6,554 / 2,462 E/s unconverted at inflight=600, one T2 converter, while 155's one-per-tier rule and
// 156's T2-first lock-out left every T1 hand idle: convwhy cand=2070 nodef=2065).
//------------------------------------------------------------------------------
bool ConvGapCapOn()
{
	return ai.GetTunable("apex_conv_gap_cap", TUNE_CONV_GAP_CAP) > 0.f;
}

// the best converter capacity of the tier a hand of ours can build (read every 10 s)
int gCgUnitAt = -999999;
float gCgUnit1 = 0.f;
float gCgUnit2 = 0.f;
float ConvUnitCap(int ucTier)
{
	if (ai.frame - gCgUnitAt >= 300) {
		gCgUnitAt = ai.frame;
		gCgUnit1 = 0.f;
		gCgUnit2 = 0.f;
		for (int ucD = 1; ucD <= Catalog::gDefCount; ++ucD) {
			if (!Catalog::gAvailable[ucD] || Catalog::gMobile[ucD] || Catalog::gFloater[ucD] || Catalog::gSub[ucD])
				continue;
			const int ucT = ConvFloorTier(ucD);
			if ((ucT == 1) && (Catalog::gConvCapacity[ucD] > gCgUnit1))
				gCgUnit1 = Catalog::gConvCapacity[ucD];
			else if ((ucT == 2) && (Catalog::gConvCapacity[ucD] > gCgUnit2))
				gCgUnit2 = Catalog::gConvCapacity[ucD];
		}
	}
	return (ucTier == 2) ? gCgUnit2 : gCgUnit1;
}

// converters of the tier the whole gap (gCvfExc, before anything in flight) would take, held to the tier's tunable (at
// least one); callers compare it with ConvSerialInFlight(tier), the count that skips stuck orders
int ConvGapCap(int gcTier)
{
	const float gcUnit = ConvUnitCap(gcTier);
	const int gcMax = (gcTier == 2) ? int(ai.GetTunable("apex_conv_floor_t2_inflight", TUNE_CONV_FLOOR_T2_INFLIGHT))
			: int(ai.GetTunable("apex_conv_floor_inflight", TUNE_CONV_FLOOR_INFLIGHT));
	int gcN = 1;
	const float gcGap = ConvSizeGap();   // apex-patch (local) 164
	if ((gcUnit > 0.f) && (gcGap > 0.f))
		gcN = int(ceil(gcGap / gcUnit));
	if (gcN < ConvMinN())
		gcN = ConvMinN();
	if (gcN > gcMax)
		gcN = gcMax;
	return (gcN < 1) ? 1 : gcN;
}

// the gap is the T2 in flight plus a few advanced converters: T1 hands may help
bool ConvT1Relief()
{
	if (!ConvGapCapOn())
		return false;
	const float rlUnit = ConvUnitCap(2);
	if (rlUnit <= 0.f)
		return false;
	// apex-patch (local) 158: T1 hands already on the way count against the gap too
	const float rlGap = ConvSizeGap() - float(ConvSerialInFlight(2)) * rlUnit - float(ConvSerialInFlight(1)) * ConvUnitCap(1);
	return rlGap >= ai.GetTunable("apex_conv_t1_relief_n", TUNE_CONV_T1_RELIEF_N) * rlUnit;
}
int gCtLogAt = 0;
void ConvTierLog()
{
	if (ai.frame < gCtLogAt)
		return;
	gCtLogAt = ai.frame + 60 * SECOND;
	ConvTierRefresh();
	AiLog(Factory::T() + "apex: conv-tier t=" + ai.teamId + " t1=" + gCvN1 + " t2=" + gCvN2 + " t2cap=" + int(gCvT2)
		+ " floorT1=" + (ConvT2Only() ? 0 : 1) + " lapse=" + (gCtLapse ? 1 : 0) + " gap=" + int(ConvSizeGap() - ConvCapInFlight())
		+ " excess=" + int(gCvfExc) + " inflightE=" + int(ConvCapInFlight()) + " short=" + (gCvsShort ? 1 : 0)
		+ " cap1=" + ConvGapCap(1) + " cap2=" + ConvGapCap(2) + " t1relief=" + (ConvT1Relief() ? 1 : 0));
}

int ConvFloorInFlight(int cvfTier)
{
	int cvfCount = 0;
	for (uint cvfI = 0; cvfI < Requests::gLive.length(); ++cvfI) {
		IUnitTask@ cvfT = Requests::gLive[cvfI];
		if ((cvfT is null) || cvfT.IsDead() || (cvfT.buildDef is null))
			continue;
		if (ConvFloorTier(int(cvfT.buildDef.id)) == cvfTier)
			++cvfCount;
	}
	return cvfCount;
}

// Short while standing plus coming capacity is under what the fleet converts plus what it throws away.
bool ConvFloorShortRaw()
{
	if (!ConvFloorOn())
		return false;
	if (HandsRichConvPause())   // apex-patch (local) 165
		return false;   // apex-patch (local) 164 review: 154's pause and the lapse detection read as before
	if (gCvsShort)
		return true;   // slider-short is short whatever the net gap reads
	return (gCvfExc - ConvCapInFlight()) >= 30.f;
}

// apex-patch (local) 154: the floor pauses while a rich bank buys hands (ConvFloorWant proposes nothing)
bool ConvFloorShort()
{
	if (HandsRichConvPause())   // apex-patch (local) 165
		return false;
	if (SpillConvStop())   // apex-patch (local) 247: matters only with 247b / 239, whose reactor floor reads this (ConvFloorWant is reached only after the spill pause here); its convshort stand-down lifts while spilling
		return false;
	return ConvFloorShortRaw();
}

int ConvSerialAwareInFlight(int saTier)
{
	return ConvSerialNow() ? ConvSerialInFlight(saTier) : ConvFloorInFlight(saTier);
}

// The floor want of one builder: the best advanced converter it can raise while fewer than apex_conv_floor_inflight
// stand ordered, else the best basic one on the same cap. Priced at the metal the excess it absorbs would make.
Want@ ConvFloorWant(CCircuitUnit@ unit)
{
	if (!ConvFloorShort())
		return null;
	if (gCvsShort && (ConvCapE() + ConvCapInFlight() >= ConvBandE()))
		return null;   // apex-patch (local) 164 review: the band is full, as ProposeConvert tests it
	const int cvfU = int(unit.circuitDef.id);
	const array<int>@ cvfB = Catalog::BuildsOf(cvfU);
	int cvfAdv = -1;
	int cvfBas = -1;
	for (uint cvfI = 0; cvfI < cvfB.length(); ++cvfI) {
		const int cvfD = cvfB[cvfI];
		if (!Catalog::gAvailable[cvfD] || Catalog::gMobile[cvfD] || Catalog::gFloater[cvfD]
			|| Catalog::gSub[cvfD])
			continue;   // as ProposeConvert: no floaters on land
		const int cvfTr = ConvFloorTier(cvfD);
		if ((cvfTr == 2) && ((cvfAdv < 0) || (Catalog::gConvCapacity[cvfD] > Catalog::gConvCapacity[cvfAdv])))
			cvfAdv = cvfD;
		else if ((cvfTr == 1) && ((cvfBas < 0) || (Catalog::gConvCapacity[cvfD] > Catalog::gConvCapacity[cvfBas])))
			cvfBas = cvfD;
	}
	int cvfMax = int(ai.GetTunable("apex_conv_floor_inflight", TUNE_CONV_FLOOR_INFLIGHT));
	if ((cvfMax > 1) && ConvSerialNow())
		cvfMax = 1;   // apex-patch (local) 155
	// apex-patch (local) 156: with a T2 hand standing the floor gives a basic hand nothing and the advanced one a cap of its own
	const bool cvfT2o = ConvT2Only();
	int cvfMax2 = cvfMax;
	if (cvfT2o) {
		cvfMax2 = int(ai.GetTunable("apex_conv_floor_t2_inflight", TUNE_CONV_FLOOR_T2_INFLIGHT));
		if ((cvfMax2 > 1) && ConvSerialNow())
			cvfMax2 = 1;
	}
	if (ConvGapCapOn() && ConvSerialNow()) {   // apex-patch (local) 158: sized to the gap, not one per tier
		cvfMax = ConvGapCap(1);
		cvfMax2 = ConvGapCap(2);
	}
	int cvfPick = -1;
	if ((cvfAdv >= 0) && (ConvSerialAwareInFlight(2) < cvfMax2))
		cvfPick = cvfAdv;
	else if ((!cvfT2o || ConvT1Relief()) && (cvfBas >= 0) && (ConvSerialAwareInFlight(1) < cvfMax))
		cvfPick = cvfBas;
	if (cvfPick < 0)
		return null;
	if (CrewIsField(unit))
		return null;   // a constructor on field or front duty is not pulled home
	const AIFloat3 cvfSite = EcoSiteFor(unit);
	const float cvfWalk = WalkSecTo(unit, cvfSite);
	if (cvfWalk > ai.GetTunable("apex_conv_floor_walk_s", TUNE_CONV_FLOOR_WALK_S))
		return null;
	float cvfChew = Catalog::gConvCapacity[cvfPick];
	if (cvfChew > ConvSizeGap())
		cvfChew = ConvSizeGap();   // apex-patch (local) 164
	Want cvfW;
	ValueOf(cvfPick, cvfChew * Catalog::gConvRatio[cvfPick], cvfWalk,
		Catalog::gBuildPower[cvfU], cvfW, true, 0.f, EcoHorizonOn() || EcoReturnOn());
	if (cvfW.value <= 0.f)
		return null;
	cvfW.kind = WK_CONVERT;
	@cvfW.def = Catalog::Def(cvfPick);
	cvfW.pos = cvfSite;
	cvfW.spotId = CV_FLOOR;
	return cvfW;
}
// apex-patch (local) 239 (spec docs/superpowers/specs/2026-12-22-apex-beat-barb-design.md): the first reactor is a floor want.
// A T2 hand's fusion lost to an advanced solar on the survival discount, the blast rent and the build length, so a seat sat
// on advanced solars for minutes while a reactor was the answer.
bool ReactorFloorOn()
{
	return ai.GetTunable("apex_reactor_floor", TUNE_REACTOR_FLOOR) > 0.f;
}

// Reactor orders and frames not yet finished, from the commit ledger (the pattern EMakeInFlight uses): PendAnyOf counts
// factory-queue unit orders only, so it cannot see a building ordered to a constructor.
int gRfPendFrame = -1;
int gRfPendVal = 0;
int ReactorPending()
{
	if (gRfPendFrame == ai.frame)
		return gRfPendVal;
	int rfN = 0;
	for (uint rfI = 0; rfI < ComLen(); ++rfI) {
		if (gComState[rfI] == CS_FINISHED)
			continue;
		const int rfD = gComDef[rfI];
		if (!BigEcoDef(rfD) || (Catalog::gMakeE[rfD] <= 0.f) || Catalog::gNeedGeo[rfD])
			continue;
		// an orphan frame (no task) and an abandoned order (nobody walks to it) are adopted by the floor's own want, not waited for
		if (ComIsOrphan(rfI) || ComAbandoned(rfI))
			continue;
		++rfN;
	}
	gRfPendFrame = ai.frame;
	gRfPendVal = rfN;
	return rfN;
}

bool ReactorStanding()
{
	const array<int>@ rfOwn = OwnedDefs();
	for (uint rfI = 0; rfI < rfOwn.length(); ++rfI) {
		const uint rfD = uint(rfOwn[rfI]);
		const int rfDi = int(rfD);
		if ((gOwnCount[rfD] > 0) && !Catalog::gMobile[rfDi] && !Catalog::gFloater[rfDi] && !Catalog::gSub[rfDi]
			&& !Catalog::gNeedGeo[rfDi] && BigEcoDef(rfDi) && (Catalog::gMakeE[rfDi] > 0.f))
			return true;
	}
	return false;
}

int gRfFloorLogAt = 0;
int gRfCalls = 0;
int gRfSkipStall = 0;
int gRfSkipWasting = 0;
int gRfSkipConvShort = 0;
int gRfSkipInc = 0;
int gRfSkipPending = 0;
int gRfSkipField = 0;
int gRfSkipWalk = 0;
int gRfSkipNone = 0;
int gRfSkipValue = 0;
int gRfSkipCool = 0;
int gRfCoolUntil = 0;   // apex-patch (local) 239: no reactor floor until this frame (a hoisted reactor nobody took)
int gRfOfferSince = 0;
int gRfOfferLast = -999999;
int gRfFloorOffered = 0;

void ReactorFloorLog(const string &in rfPick, const string &in rfWhy)
{
	if (ai.frame < gRfFloorLogAt)
		return;
	gRfFloorLogAt = ai.frame + 30 * SECOND;
	AiLog("apex: reactor-floor t=" + ai.teamId + " pick=" + rfPick + " inc=" + int(Eco::MInc()) + " why=" + rfWhy
		+ " calls=" + gRfCalls + " offered=" + gRfFloorOffered
		+ " skip=stall:" + gRfSkipStall + ",wasting:" + gRfSkipWasting + ",convshort:" + gRfSkipConvShort
		+ ",inc:" + gRfSkipInc + ",pending:" + gRfSkipPending + ",field:" + gRfSkipField
		+ ",walk:" + gRfSkipWalk + ",none:" + gRfSkipNone + ",value:" + gRfSkipValue + ",cool:" + gRfSkipCool);
}

// The floor want of one builder: the reactor it can raise from its own build list, priced like the converter floor.
Want@ ReactorFloorWant(CCircuitUnit@ unit)
{
	if (!ReactorFloorOn())
		return null;
	++gRfCalls;
	string rfWhy = "";
	string rfName = "-";
	if (ai.frame < gRfCoolUntil) {
		++gRfSkipCool;
		ReactorFloorLog(rfName, "cool");
		return null;
	}
	if (ReactorPending() > 0)
		gRfOfferSince = 0;   // a ledger row exists: the reactor was taken
	Want@ rfR = ReactorFloorPick(unit, rfWhy, rfName);
	if (rfR !is null) {
		// offered for 60 s with no ledger row: the hoist is not being taken, so stand down for 60 s
		if ((gRfOfferSince <= 0) || (ai.frame - gRfOfferLast > 30 * SECOND))
			gRfOfferSince = ai.frame;
		gRfOfferLast = ai.frame;
		if (ai.frame - gRfOfferSince >= 60 * SECOND) {
			gRfCoolUntil = ai.frame + 60 * SECOND;
			gRfOfferSince = 0;
			rfWhy = "cool-start";
		}
	}
	ReactorFloorLog(rfName, rfWhy);
	return rfR;
}

Want@ ReactorFloorPick(CCircuitUnit@ unit, string &out rfWhy, string &out rfName)
{
	if (HardEStall()) {
		++gRfSkipStall;
		rfWhy = "stall";
		return null;
	}
	if (EnergyWasting()) {
		++gRfSkipWasting;
		rfWhy = "wasting";
		return null;
	}
	if (ConvFloorShort()) {
		++gRfSkipConvShort;
		rfWhy = "convshort";
		return null;
	}
	const float rfInc = Eco::MInc();
	if (rfInc < ai.GetTunable("apex_reactor_from_m", TUNE_REACTOR_FROM_M)) {
		++gRfSkipInc;
		rfWhy = "inc";
		return null;
	}
	if (ReactorPending() > 0) {
		++gRfSkipPending;
		rfWhy = "pending";
		return null;
	}
	if (CrewIsField(unit)) {
		++gRfSkipField;
		rfWhy = "field";
		return null;   // a constructor on field or front duty is not pulled home
	}
	const AIFloat3 rfSite = EcoSiteFor(unit);
	const float rfWalk = WalkSecTo(unit, rfSite);
	if (rfWalk > ai.GetTunable("apex_conv_floor_walk_s", TUNE_CONV_FLOOR_WALK_S)) {
		++gRfSkipWalk;
		rfWhy = "walk";
		return null;
	}
	const bool rfBig = ReactorStanding() && (rfInc >= ai.GetTunable("apex_afus_from_m", TUNE_AFUS_FROM_M));
	const int rfU = int(unit.circuitDef.id);
	const array<int>@ rfB = Catalog::BuildsOf(rfU);
	int rfPick = -1;
	for (uint rfI = 0; rfI < rfB.length(); ++rfI) {
		const int rfD = rfB[rfI];
		// ACCEPTED: water-only base -> no land reactor; the naval-fusion ladder is unchanged (yard path out of scope)
		if (!Catalog::gAvailable[rfD] || Catalog::gMobile[rfD] || Catalog::gFloater[rfD] || Catalog::gSub[rfD]
			|| Catalog::gNeedGeo[rfD] || (Catalog::gMakeE[rfD] <= 0.f) || !BigEcoDef(rfD))
			continue;
		if (rfPick < 0)
			rfPick = rfD;
		else if (rfBig ? (Catalog::gMakeE[rfD] > Catalog::gMakeE[rfPick])
				: (Catalog::gCostM[rfD] < Catalog::gCostM[rfPick]))
			rfPick = rfD;
	}
	if (rfPick < 0) {
		++gRfSkipNone;
		rfWhy = "none";
		return null;
	}
	rfName = Catalog::Def(rfPick).GetName();
	Want rfW;
	ValueOf(rfPick, Catalog::gMakeE[rfPick] * BestConvRatio(), rfWalk,
		Catalog::gBuildPower[rfU], rfW, true, 0.f, EcoHorizonOn() || EcoReturnOn());
	if (rfW.value <= 0.f) {
		++gRfSkipValue;
		rfWhy = "value";
		return null;
	}
	rfW.kind = WK_ENERGY;
	@rfW.def = Catalog::Def(rfPick);
	rfW.pos = rfSite;
	rfW.spotId = EN_REACTOR;
	++gRfFloorOffered;
	rfWhy = rfBig ? "offer-big" : "offer";
	return rfW;
}
int gCwCalls = 0;      // ProposeConvert entries
int gCwBank = 0;       // ...refused: the energy bank is not near full
int gCwNoSurplus = 0;  // ...refused: nothing left after what is ordered
int gCwBand = 0;       // ...refused: the storage band is full, storage priced instead
int gCwCand = 0;       // buildable converter defs seen
int gCwObsolete = 0;
int gCwGround = 0;   // ...whose yield net of its ground was nothing   // ...dropped as edible by a better one
int gCwNoDef = 0;      // reached the loop and priced nothing
int gCwProposed = 0;   // a Want came out
float gCwSurplus = 0.f;
float gCwVal = 0.f;
int gCwLogAt = 0;

void ConvWhyLog()
{
	if (ai.frame < gCwLogAt)
		return;
	gCwLogAt = ai.frame + 30 * SECOND;
	const float st = Eco::EStor();
	AiLog("apex: convwhy t=" + ai.teamId
		+ " calls=" + gCwCalls
		+ " bankRefused=" + gCwBank
		+ " noSurplus=" + gCwNoSurplus
		+ " bandFull=" + gCwBand + " band=" + int(ConvBandE())
		+ " cand=" + gCwCand
		+ " obsolete=" + gCwObsolete
		+ " ground=" + gCwGround
		+ " nodef=" + gCwNoDef
		+ " proposed=" + gCwProposed
		+ " surplus=" + int(gCwSurplus)
		+ " wasted=" + int((gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma)
		+ " excess=" + int(aiEconomyMgr.energy.excess)
		+ " sent=" + int(aiEconomyMgr.energy.sent)
		+ " share=" + formatFloat(aiEconomyMgr.energy.share, "", 0, 2)
		+ " ema=" + int(gESurplusEma)
		+ " inflight=" + int(ConvCapInFlight())
		+ " standing=" + int(StandingConvCap())
		+ " bank%=" + int((st > 1.f) ? (100.f * Eco::ECur() / st) : -1.f)
		+ " pinned=" + (EnergyPinned() ? 1 : 0)
		+ " v=" + formatFloat(gCwVal, "", 0, 3));
}

// Converters: worth exactly the energy surplus they would chew, at their own
// ratio. Pure catalog arithmetic, no model.
int gNextConvPriceLog = 0;
// THE STORAGE BAND (apexearth 2026-09-30: "we can't even store as much energy
// as those converters want to convert"). game_energy_conversion converts, twice
// a game second, only what the bank holds above the slider's level, so the
// fleet can never chew more than 2 x storage x (1 - level) E/s however many
// converters stand. Past that the answer is storage; an AI cannot move the
// slider (the gadget takes it only from a player's message).
const float CONV_TICKS_PER_S = 2.f;
float ConvLevel()
{
	return ai.GetTeamRulesParam("mmLevel", 0.75f);
}
float ConvBandE()
{
	return CONV_TICKS_PER_S * Eco::EStor() * (1.f - ConvLevel());
}
float ConvBandLeftE()
{
	return ConvBandE() - ConvCapE() - ConvCapInFlight();
}

//------------------------------------------------------------------------------
// apex-patch (local) 157 (spec docs/superpowers/specs/2026-12-19-apex-estore-floor-design.md): ONE ENERGY STORAGE BY MINUTE 5, AHEAD OF
// METAL STORAGE (user 2026-12-19: "each bot needs to have at least one e storage by 5 minute mark"; "energy storage is much more
// important, and we are all on almost empty metal"). The only energy-storage path was ProposeStorage, reached when the converter
// band was full, while 144's metal storage was active on seats with metal near 0.
//------------------------------------------------------------------------------
bool EStoreFloorOn()
{
	return ai.GetTunable("apex_estore_floor", TUNE_ESTORE_FLOOR) > 0.f;
}

// per def: 0 unknown, 1 not energy storage, 2 energy storage (144's table), 3 a T1 energy storage the floor may order
array<int> gEsK;
int EStoreKindOf(int esD)
{
	if ((esD < 1) || (esD > Catalog::gDefCount))
		return 1;
	if (gEsK.length() == 0)
		gEsK.resize(uint(Catalog::gDefCount + 1));
	if (gEsK[uint(esD)] == 0) {
		const string esNm = Catalog::Def(esD).GetName();
		int esR = 1;
		if ((esNm == "armestor") || (esNm == "corestor") || (esNm == "legestor") || (esNm == "armuwes") || (esNm == "coruwes"))
			esR = 3;
		else if (SuKindOf(esD) == 2)
			esR = 2;
		gEsK[uint(esD)] = esR;
	}
	return gEsK[uint(esD)];
}

// completed energy storage of ours (any tier); read once a frame (a cache over seconds let a second first store through)
int gEsReadAt = 0;
int gEsStand = 0;
float gEsStandCap = 0.f;
float gEsLiveCap = 0.f;
int EStoreStanding()
{
	if (ai.frame != gEsReadAt) {
		gEsReadAt = ai.frame;
		gEsStand = 0;
		gEsStandCap = 0.f;
		for (int esD = 1; (esD <= Catalog::gDefCount) && (esD < int(gOwnCount.length())); ++esD) {
			if ((gOwnCount[uint(esD)] > 0) && (EStoreKindOf(esD) >= 2)) {
				gEsStand += gOwnCount[uint(esD)];
				gEsStandCap += Catalog::gStoreE[esD] * float(gOwnCount[uint(esD)]);
			}
		}
	}
	return gEsStand;
}

// what the seat's energy storage buildings hold (the commander's and the base's allowance not counted)
float EStoreStandCap()
{
	EStoreStanding();
	return gEsStandCap;
}

// energy storage ordered or framed
int EStoreLive()
{
	int esN = 0;
	gEsLiveCap = 0.f;
	for (uint esI = 0; esI < Requests::gLive.length(); ++esI) {
		IUnitTask@ esT = Requests::gLive[esI];
		if ((esT is null) || esT.IsDead() || (esT.buildDef is null))
			continue;
		if ((Requests::Workers(esT) == 0) && (ai.frame - Requests::gLiveAt[esI] > 60 * SECOND))
			continue;   // an order with no worker for a minute is stuck (as 155's ConvSerialInFlight)
		if (EStoreKindOf(int(esT.buildDef.id)) >= 2) {
			++esN;
			gEsLiveCap += Catalog::gStoreE[int(esT.buildDef.id)];
		}
	}
	return esN;
}

// T1 metal storage waits for the first energy storage, and while metal is short there is nothing to store
bool gMsHoldLogged = false;
bool MStoreHeld()
{
	if (ai.GetTunable("apex_mstore_hold", TUNE_MSTORE_HOLD) <= 0.f)
		return false;
	if (EStoreFloorOn() && (EStoreStanding() == 0)) {
		if (ai.frame < 600 * SECOND)
			return true;
		if (!gMsHoldLogged) {
			gMsHoldLogged = true;
			AiLog(Factory::T() + "apex: mstore-hold t=" + ai.teamId + " released: no energy storage at 10 min");
		}
	}
	return EMetalShortNow();
}

// apex-patch (local) 162 (spec docs/superpowers/specs/2026-12-19-apex-estore-tone-design.md): a finished T2 lab or gantry stands
bool EStoreT2Done()
{
	for (uint esI = 0; esI < Factory::gFacUnits.length(); ++esI) {
		CCircuitUnit@ esF = Factory::gFacUnits[esI];
		if ((esF is null) || (esF.circuitDef is null) || (esF.GetHealthPercent() < 1.f))
			continue;
		if (PlantTier(int(esF.circuitDef.id)) >= 2)
			return true;
	}
	return false;
}

int gEsWaitAt = 0;
int gEsOrderAt = 0;
Want@ EStoreFloorWant(CCircuitUnit@ unit)
{
	if (!EStoreFloorOn())
		return null;
	if (float(ai.frame) < ai.GetTunable("apex_estore_floor_s", TUNE_ESTORE_FLOOR_S) * float(SECOND))
		return null;
	const int esLive = EStoreLive();
	if (esLive > 0)
		return null;   // one in flight per seat
	// past the first store: energy storage buildings keep apex_estore_secs of income, held while metal is short and the
	// bank is under half full (the first store is never held)
	const bool esScale = (EStoreStanding() > 0);
	float esNeed = 0.f;
	if (esScale) {
		// 162: past the first store, scaling waits for a finished T2 lab or gantry and the scale clock
		const float esScaleS = ai.GetTunable("apex_estore_scale_s", TUNE_ESTORE_SCALE_S);
		if ((esScaleS > 0.f) && ((float(ai.frame) < esScaleS * float(SECOND)) || !EStoreT2Done())) {
			if (ai.frame >= gEsWaitAt) {
				gEsWaitAt = ai.frame + 60 * SECOND;
				AiLog(Factory::T() + "apex: estore-floor t=" + ai.teamId + " have=" + EStoreStanding() + " ordered=" + esLive + " stage=wait-t2");
			}
			return null;
		}
		esNeed = ai.GetTunable("apex_estore_secs", TUNE_ESTORE_SECS) * Eco::EInc();
		if (esNeed <= EStoreStandCap())
			return null;
		const float esBank = (Eco::EStor() > 1.f) ? (Eco::ECur() / Eco::EStor()) : 1.f;
		if (EMetalShortNow() && (esBank < 0.5f))
			return null;
	}
	if (!esScale && (ai.frame >= gEsWaitAt)) {
		gEsWaitAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: estore-floor t=" + ai.teamId + " have=" + EStoreStanding() + " ordered=" + esLive + " stage=first waiting");
	}
	const int esU = int(unit.circuitDef.id);
	const array<int>@ esB = Catalog::BuildsOf(esU);
	int esT1 = -1;
	int esT2 = -1;
	for (uint esI = 0; esI < esB.length(); ++esI) {
		const int esD = esB[esI];
		if (!Catalog::gAvailable[esD] || Catalog::gMobile[esD])
			continue;
		const int esK = EStoreKindOf(esD);
		if (esK == 3) {
			if ((esT1 < 0) || (Catalog::gSub[esT1] && !Catalog::gSub[esD]))
				esT1 = esD;   // a land one before an underwater one
		} else if ((esK == 2) && ((esT2 < 0) || (Catalog::gStoreE[esD] > Catalog::gStoreE[esT2])))
			esT2 = esD;
	}
	// the first store is T1; later ones T1 while the gap is under one T2 store, else T2 (or T2 when the asker has no T1)
	const bool esUseT2 = (esT2 >= 0) && ((esT1 < 0) || (esScale && ((esNeed - EStoreStandCap()) >= Catalog::gStoreE[esT2])));
	const int esPick = esUseT2 ? esT2 : esT1;
	if (esPick < 0)
		return null;
	if (CrewIsField(unit))
		return null;
	const AIFloat3 esSite = EcoSiteFor(unit);
	const float esWalk = WalkSecTo(unit, esSite);
	if (esWalk > ai.GetTunable("apex_conv_floor_walk_s", TUNE_CONV_FLOOR_WALK_S))
		return null;
	float esGain = Catalog::gStoreE[esPick];
	const float esCap = Eco::EInc() * 30.f;
	if (esGain > esCap)
		esGain = esCap;
	esGain *= BestConvRatio();
	if (esGain <= 0.f)
		esGain = 1.f;
	Want esW;
	ValueOf(esPick, esGain, esWalk, Catalog::gBuildPower[esU], esW, true, 0.f, EcoHorizonOn() || EcoReturnOn());
	if (esW.value <= 0.f) {
		if (esScale)
			return null;
		esW.value = 0.001f;   // the first store is never dropped on its price
		if (esW.gain <= 0.f)
			esW.gain = esGain;
	}
	esW.kind = WK_CONVERT;
	@esW.def = Catalog::Def(esPick);
	esW.pos = esSite;
	esW.spotId = CV_FLOOR;   // the floor hoist and the one-at-a-time executor read it
	if (ai.frame >= gEsOrderAt) {
		gEsOrderAt = ai.frame + 15 * SECOND;
		AiLog(Factory::T() + "apex: estore-floor t=" + ai.teamId + " have=" + EStoreStanding() + " ordered=" + esLive + " stage=" + (esScale ? "scale" : "first") + " def=" + esW.def.GetName()
			+ " at=" + int(esSite.x) + "," + int(esSite.z) + " by=" + unit.circuitDef.GetName() + " want=" + int(esNeed) + " stor="
			+ int(EStoreStandCap()) + " inc=" + int(Eco::EInc()));
	}
	return esW;
}
int gNextStoreLog = 0;
int gStoreProposed = 0;
// apex-patch (local) 244: the gap [E] a tracked gun store is asked for (set by GunStoreWant around its ProposeStorage call, else 0)
float gGstGap = 0.f;
int gGstLogAt = 0;   // apex-patch (local) 244: frame of the next `apex: gunstore` log (decide.as)
// apex-patch (local) 244: the largest T2 energy store's capacity among the defs we can build, read every 10 s; 0 = none known
int gGstCapAt = -999999;
float gGstCap = 0.f;
// apex-patch (local) 244 (review): the T2 store the gun path may buy passes ProposeStorage's own filter, not 157's kind alone
bool GstT2Ok(int gstK)
{
	return Catalog::gAvailable[gstK] && !Catalog::gMobile[gstK] && !Catalog::gFloater[gstK] && !Catalog::gSub[gstK]
		&& (Catalog::gStoreE[gstK] >= 1000.f) && (Catalog::gStoreM[gstK] <= 1.f) && (Catalog::gConvCapacity[gstK] <= 0.f)
		&& (Catalog::gMakeE[gstK] < 1.f) && (Catalog::gPower[gstK] <= 1.f) && !Catalog::gShield[gstK] && (EStoreKindOf(gstK) == 2);
}
float GstT2Cap()
{
	if (ai.frame - gGstCapAt < 10 * SECOND)
		return gGstCap;
	gGstCapAt = ai.frame;
	gGstCap = 0.f;
	for (int gstC = 1; gstC <= Catalog::gDefCount; ++gstC) {
		if (!GstT2Ok(gstC))   // apex-patch (local) 244 (review)
			continue;
		if (Catalog::gStoreE[gstC] > gGstCap)
			gGstCap = Catalog::gStoreE[gstC];
	}
	return gGstCap;
}

// Storage worth what the wider band lets us convert: the energy we throw away,
// up to what one more store opens, at the best ratio we convert at.
Want@ ProposeStorage(CCircuitUnit@ unit, float eWasted)
{
	Want w;
	const int uid = int(unit.circuitDef.id);
	const array<int>@ builds = Catalog::BuildsOf(uid);
	const float level = ConvLevel();
	const AIFloat3 site = EcoSiteFor(unit);
	// apex-patch (local) 244: a tracked gun store whose gap is a T2 store or more is bought only as the largest T2 energy store (157's kind rule); this builder without one offers nothing
	const bool gstOn = (gGstGap > 0.f);
	int gstT2 = -1;
	bool gstOnlyT2 = false;
	if (gstOn) {
		if (CrewIsField(unit) || (WalkSecTo(unit, site) > ai.GetTunable("apex_conv_floor_walk_s", TUNE_CONV_FLOOR_WALK_S)))
			return w;   // apex-patch (local) 244 (review): the hoisted gun store has 157's walk cap: a far hand does not cross the map for it
		for (uint gstI = 0; gstI < builds.length(); ++gstI) {
			const int gstD = builds[gstI];
			if (!GstT2Ok(gstD))   // apex-patch (local) 244 (review)
				continue;
			if ((gstT2 < 0) || (Catalog::gStoreE[gstD] > Catalog::gStoreE[gstT2]))
				gstT2 = gstD;
		}
		if ((gstT2 >= 0) && (gGstGap >= Catalog::gStoreE[gstT2]))
			gstOnlyT2 = true;
		else if ((gstT2 < 0) && (GstT2Cap() > 0.f) && (gGstGap >= GstT2Cap()))
			return w;   // a builder without a T2 store buys no small ones for a gap this wide
	}
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gFloater[d]
			|| Catalog::gSub[d] || (Catalog::gStoreE[d] < 1000.f)
			|| (Catalog::gStoreM[d] > 1.f)   // metal storage stays off (his 2026-08-27 ruling)
			|| (Catalog::gConvCapacity[d] > 0.f) || (Catalog::gMakeE[d] >= 1.f)
			|| (Catalog::gPower[d] > 1.f)   // a Pulsar holds energy too: storage is not a gun
			|| Catalog::gShield[d])   // nor a shield: its 3,000-metal dome holds energy (bought as storage 10-20)
			continue;
		if (gstOnlyT2 && (d != gstT2))   // apex-patch (local) 244
			continue;
		if (Requests::LiveOfDef(Catalog::Def(d)))
			return w;   // one store at a time: the band it opens is not read yet
		float useful = CONV_TICKS_PER_S * (1.f - level) * Catalog::gStoreE[d];
		if (useful > eWasted)
			useful = eWasted;
		if (useful <= 0.f)
			continue;
		Want c;
		ValueOf(d, useful * BestConvRatio(), WalkSecTo(unit, site),
				Catalog::gBuildPower[uid], c, true, 0.f, EcoHorizonOn() || EcoReturnOn());
		if (gstOn && (c.value < 0.001f)) {   // apex-patch (local) 244: a tracked gun store is never dropped on its converter price (the hoist reads it)
			c.value = 0.001f;
			if (c.gain <= 0.f)
				c.gain = useful * BestConvRatio();
		}
		if (c.value > w.value) {
			w = c;
			w.kind = WK_CONVERT;
			@w.def = Catalog::Def(d);
			w.pos = site;
		}
	}
	if ((w.value > 0.f) && (ai.frame >= gNextStoreLog)) {
		gNextStoreLog = ai.frame + 30 * SECOND;
		++gStoreProposed;
		AiLog("apex: estore t=" + ai.teamId + " " + w.def.GetName()
			+ " band=" + int(ConvBandE()) + " conv=" + int(ConvCapE() + ConvCapInFlight())
			+ " wasted=" + int(eWasted) + " stor=" + int(Eco::EStor())
			+ " level=" + formatFloat(level, "", 0, 2)
			+ " gain=" + formatFloat(w.gain, "", 0, 2)
			+ " v=" + formatFloat(w.value * 1000.f, "", 0, 2) + " why=" + gStoreWhy);   // why: 99r
	}
	return w;
}

// apex-patch (local) 99r (233: the block of ProposeConvert, as a function): storage for a super gun's shot, or null.
// 233: with apex_gun_store_early the energy the bank is short of is what the store is worth (GunAskE is 0 until a gun starves).
Want@ GunStoreWant(CCircuitUnit@ unit)
{
	const float gsNeed = GunStoreNeedE();
	if ((gsNeed <= 0.f) || (Eco::EStor() >= gsNeed))
		return null;
	float gsAsk = GunAskE();
	if (GunEarlyOn() && (gsNeed - Eco::EStor() > gsAsk))
		gsAsk = gsNeed - Eco::EStor();
	gStoreWhy = "gun";
	if (GunTrackOn())
		gGstGap = gsNeed - Eco::EStor();   // apex-patch (local) 244: ProposeStorage reads the gap for its T2-only rule and its price floor
	Want@ gsW = ProposeStorage(unit, gsAsk);
	gGstGap = 0.f;
	gStoreWhy = "conv";
	if ((gsW !is null) && (gsW.value > 0.f)) {
		if (GunTrackOn())
			gsW.spotId = CV_GUNSTORE;   // apex-patch (local) 244: the gun-store hoist and the one-at-a-time executor read it
		return gsW;
	}
	return null;
}

// apex-patch (local) 261: SEA CONVERTERS (spec docs/superpowers/specs/2026-12-22-apex-sea-seats-design.md section 13, user
// "Build 261" 2026-12-22). ProposeConvert skipped every floating and underwater converter ("floaters need water; land-base
// v1"), so Apex sea seats stood at 11-42 metal income with 0 floating converters against BARb's 20-32 each (xn8_2362). With
// apex_sea_conv > 0, a water map and a reachable wet site (the generator ladder's rule: NearestYard else home, WetNanoSite
// 600, CanDefReachAt) a floater or sub converter is priced like any converter and placed AT that site (execute.as). It never
// enters the land per-cell ceilings (cvBestPerCell, ConvObsoleteFor, the denser-converter ground charge).
// ACCEPTED: a land seat with a sea constructor (hover cons count) may also buy floating converters near a yard. Impact:
//   conversion on water instead of land, the same metal.
Want@ ProposeConvert(CCircuitUnit@ unit)
{
	Want w;
	TrackEPull();
	{   // apex-patch (local) 157: the first energy storage, ahead of everything below
		Want@ esFw = EStoreFloorWant(unit);
		if (esFw !is null)
			return esFw;
	}
	if (GunEarlyOn()) {   // apex-patch (local) 233: a super cannon's bank is asked for ahead of the rich-bank pause
		Want@ gsEw = GunStoreWant(unit);
		if (gsEw !is null)
			return gsEw;
	}
	if (HandsRichConvPause())   // apex-patch (local) 165
		return w;   // apex-patch (local) 154: a rich bank orders no new makers (and eats none: 147's no-reclaim rule holds)
	if (SpillConvStop()) {   // apex-patch (local) 247: the seat's metal bank is full, so a converter's metal would be thrown away; the standing ones stay
		// ACCEPTED: a converter already ordered finishes (about one converter's metal); cancelling frames would waste what was spent
		// ACCEPTED: energy overflowing while metal is also full has no converter this rung (a converter's output would spill too)
		++gSpPaused;
		if (!GunEarlyOn()) {   // the early case asked above; the late gun store is asked here (unlike 165's pause, which skips it)
			Want@ spGs = GunStoreWant(unit);
			if (spGs !is null)
				return spGs;
		}
		return w;
	}
	if (!GunEarlyOn()) {   // apex-patch (local) 99r: a starved super gun needs a bank that holds its shot; 233: moved up (above) while apex_gun_store_early is on
		Want@ gsW = GunStoreWant(unit);
		if (gsW !is null)
			return gsW;
	}
	{   // apex-patch (local) 147: the converter floor
		Want@ cvfFw = ConvFloorWant(unit);
		if (cvfFw !is null)
			return cvfFw;
	}
	// Converters recycle OVERFLOW only: the conversion ratio IS the energy
	// floor price, so converting non-overflowing E is value-neutral by our
	// own definitions -- a converter never outbids a slightly-longer mex
	// walk again (apexearth's call, twice). Overflow = the surplus the E bank
	// cannot absorb.
	const float eStore2 = Eco::EStor();
	// THE OVERFLOW ON ITS WAY (his 10-20 "making the converters before you've finished the afus",
	// 10-21 "we are clearly not anticipating energy overflow"). Converters answered only a full bank and a surplus
	// already spilling; the generation being built arrives as overflow unless its converters rise beside it. The
	// forward surplus is income and that generation, less pull, the energy builds under way will draw, and the
	// converters already ordered.
	// ...and less the converters that stand idle, which eat it first (11-27 Battle Blitz online: 25 converters with
	// 1,680 E/s of capacity on 900 E/s of income, and each extractor under construction read as overflow on its way).
	float eIdleConv = ConvCapE() - ConvUseE();
	if (eIdleConv < 0.f)
		eIdleConv = 0.f;
	const float eAhead = Eco::EInc() + EMakeInFlight() - Eco::EPull() - EDrainInFlight() - ConvCapInFlight() - eIdleConv;
	// WHY THERE IS NO CONVERTER. Measured 2026-08-31 on Red Comet 1v1 +100%:
	// 46-56% of all energy thrown away, the bank pinned at 87-99% of storage
	// for the whole game, and `energy/convert` winning ZERO elections while
	// nanos won 1,709 -- so the parallel-site fix landed on a path that was
	// carrying no traffic. Each early exit below is now countable rather than
	// silent; the last line says which one is eating the want.
	++gCwCalls;
	if ((eStore2 > 1.f) && (eAhead <= 1.f) && !gCvsShort   // apex-patch (local) 164: slider-short lifts the bank exit
		&& (Eco::ECur() < 0.85f * eStore2)) {
		++gCwBank;
		ConvWhyLog();
		return w;
	}
	// Energy pull ALREADY carries what standing converters draw (see ConvCapE
	// above), so the surplus EMA is net of them; subtracting their capacity a
	// second time hid a saturated fleet's remaining waste entirely and is why
	// capacity stopped growing while energy overflowed. What is NOT in pull is
	// the capacity we have already ordered.
	const bool realize = ai.GetTunable("apex_e_realize", TUNE_E_REALIZE) > 0.f;
	const bool er = EcoReturnOn();
	const float eWasted = (gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma;
	float eSurplus = realize
			? (eWasted - ConvCapInFlight())
			: (eWasted - StandingConvCap());
	if (er)
		eSurplus = ErConvRoomE();
	if (eAhead > eSurplus)
		eSurplus = eAhead;
	if (gCvsShort) {   // apex-patch (local) 164: the noSurplus exit reads the one sizing gap
		const float cvsRoom = ConvSizeGap() - ConvCapInFlight();
		if (cvsRoom > eSurplus)
			eSurplus = cvsRoom;
	}
	gCwSurplus = eSurplus;
	// A pinned bank is its own evidence -- see EnergyPinned. The EMA is the
	// wrong instrument there, so it does not get to veto.
	// A FULL BANK IS NOT WASTE AT FRAME ZERO. The game grants full energy
	// storage at the start, so EnergyPinned() reads pinned=1 with excess,
	// surplus and the waste EMA all at zero, and the first election of the
	// game bought a converter -- 1.64 of them per player before minute 4
	// against BARb's none, each one eating the energy that then forced the
	// stall rule to buy basic solars. His ruling is converters on WASTE;
	// with nothing wasted there is nothing for one to modulate.
	const bool pinned = !er && EnergyPinned() && (eWasted > 1.f);
	if ((eSurplus <= 1.f) && !pinned) {
		++gCwNoSurplus;
		ConvWhyLog();
		return w;
	}
	// The band is full: another converter would stand idle.
	const float bandLeft = ConvBandLeftE();
	if (bandLeft < 1.f) {
		++gCwBand;
		ConvWhyLog();
		return ProposeStorage(unit, eWasted);
	}
	const int uid = int(unit.circuitDef.id);
	const AIFloat3 cSite = EcoSiteFor(unit);
	const array<int>@ builds = Catalog::BuildsOf(uid);
	// Invariant across the rungs -- see the same hoist in the generator ladder.
	const float cvPower = EcoPowerM();
	const float cvGrowK = ai.GetTunable("apex_energy_growth", TUNE_ENERGY_GROWTH);
	const float cvRentCell = SpaceRentM(cSite, 1);
	const float cvCrowdCell = PfCrowdAt(cSite, 400.f) * PfMetalPerCell()
			* ai.GetTunable("apex_room_worth", TUNE_ROOM_WORTH);
	// INFERIOR WORK IS WORTH LESS here as on the generator side: metal per
	// cell against the best converter THIS asker can place. Priced per metal
	// alone the 1-metal T1 converter always won -- 207 of them and 2 advanced
	// by minute 20 of the canon game against his 94 advanced.
	float cvBestPerCell = 0.f;
	float cv6T1Cell = 0.f;   // apex-patch (local) 156: energy per cell of the densest basic converter
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gFloater[d]
			|| Catalog::gSub[d] || (Catalog::gConvCapacity[d] <= 0.f))
			continue;
		const float cells = float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		const float pc = Catalog::gConvCapacity[d] * Catalog::gConvRatio[d] / cells;
		if (pc > cvBestPerCell)
			cvBestPerCell = pc;
		if ((ConvFloorTier(d) == 1) && (Catalog::gConvCapacity[d] / cells > cv6T1Cell))
			cv6T1Cell = Catalog::gConvCapacity[d] / cells;   // apex-patch (local) 156
	}
	if (cv6T1Cell <= 0.f)
		cv6T1Cell = ConvT1RefCell();   // apex-patch (local) 156: a T2 hand builds no basic converter
	// ...against what ANY of our hands could put on that ground, not only this
	// one. See OwnConvCellCeil.
	{
		const float teamCell = OwnConvCellCeil();
		if (teamCell > cvBestPerCell)
			cvBestPerCell = teamCell;
	}
	float cvDisp = 0.f, cvRisk = 0.f, cvFlow = 0.f, cvChew = 0.f;
	const bool cvSea = (ai.GetTunable("apex_sea_conv", TUNE_SEA_CONV) > 0.f) && MapHasWater();   // apex-patch (local) 261
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		const bool cvWet = Catalog::gFloater[d] || Catalog::gSub[d];   // apex-patch (local) 261
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || (cvWet && !cvSea))
			continue;   // floaters need water (see armfmkr churn); 261: with apex_sea_conv they are sited at wet ground below
		if (Catalog::gConvCapacity[d] <= 0.f)
			continue;
		++gCwCand;
		if (ConvSerialBlocked(ConvFloorTier(d)))
			continue;   // apex-patch (local) 155: metal is short and one of this tier is already on its way
		if ((ConvFloorTier(d) == 1) && ConvT2Only() && !ConvT1Relief() && ConvFloorShortRaw())
			continue;   // apex-patch (local) 156: a T2 hand stands, so no basic converter while the floor is short
		// apex-patch (local) 261: a wet converter is priced at water this hand can build from, as the generator ladder does
		AIFloat3 cvSite = cSite;
		if (cvWet) {
			const AIFloat3 cvHere = unit.GetPos(ai.frame);
			AIFloat3 cvAnchor = NearestYard(cvHere);
			if (!OnMap(cvAnchor))
				cvAnchor = Builder::gHomeSet ? Builder::gHomePos : cSite;
			cvSite = WetNanoSite(d, cvAnchor, 600.f);
			if (!OnMap(cvSite) || !ai.CanDefReachAt(Catalog::Def(uid), cvHere, cvSite, Catalog::gBuildDist[uid]))
				continue;
		}
		// Same law as the generator ladder: never build a converter the
		// per-cell dwarf test already marks edible.
		// Per HAND, not globally -- see ConvObsoleteFor. Most constructors
		// can only build the basic one, and refusing it there converts
		// nothing at all.
		// ...unless the bank is pinned and the denser fleet, standing or
		// staffed, does not cover the surplus: then any converter beats the
		// energy thrown away (his rule: overflowing means converters, the
		// only question is how many). Watched: standing=0, 4-5k E/s excess,
		// T1 hands refusing the basic as obsolete-on-arrival while the T2
		// hands priced the advanced one out.
		if (!cvWet && ConvObsoleteFor(unit, d) && !ConvFloorShortRaw()) {   // apex-patch (local) 147: no hand is refused its converter while the floor is on; 261: water is not the land farm
			const bool starved = EnergyPinned()
					&& (DenserConvStandingE(d) + ConvCapInFlight() < eSurplus);
			if (!starved) {
				++gCwObsolete;
				continue;
			}
		}
		// A full bank prices the NEXT converter at full capacity -- and the
		// ones already ordered are that next converter. Pricing it at the
		// engine's measured excess instead was tried 2026-09-11 and lost on
		// both maps (ISSUES); the excess is logged beside it, unused.
		float chew = (eSurplus < Catalog::gConvCapacity[d])
				? eSurplus : Catalog::gConvCapacity[d];
		if (chew > bandLeft)
			chew = bandLeft;
		if (pinned) {
			// Capacity standing idle is what the pin is NOT: the bank pinned
			// full through five idle converters and bought a sixth at full
			// chew each time.
			float idle = ConvCapE() - ConvUseE();
			if (idle < 0.f)
				idle = 0.f;
			// HOW MUCH MORE CONVERSION WE NEED IS ONE NUMBER, NOT ONE PER
			// NAMEPLATE. Subtracting the idle and the in-flight from each
			// def's OWN capacity made the same absolute shortfall leave a
			// 6,000 e/s converter with 5,400 of headroom and a 600 e/s one
			// with none, so idle capacity selected the biggest def on the
			// board -- the Epic Energy Converter priced gain 76.5 against the
			// advanced converter's 0.44 (apexearth, watching, twice). Compute
			// the shortfall once, then let each def cover as much of it as it
			// can: equal need, and the cheaper way to cover it wins.
			if (ai.GetTunable("apex_conv_feed_cap", TUNE_CONV_FEED_CAP) > 0.f) {
				const float lookN = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
				float feedN = Eco::EInc();
				if (lookN > 1.f)
					feedN += Eco::ECur() / lookN;
				float needN = feedN - idle - ConvCapInFlight();
				if (needN < 0.f)
					needN = 0.f;
				const float coverN = (needN < Catalog::gConvCapacity[d])
						? needN : Catalog::gConvCapacity[d];
				if (coverN > chew)
					chew = coverN;
			} else {
				const float open = Catalog::gConvCapacity[d] - ConvCapInFlight() - idle;
				if (open > chew)
					chew = open;
			}
		}
		// And never more than the economy feeds, whichever branch set it.
		if (ai.GetTunable("apex_conv_feed_cap", TUNE_CONV_FEED_CAP) > 0.f) {
			const float lookC = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
			float feed = Eco::EInc();
			if (lookC > 1.f)
				feed += Eco::ECur() / lookC;
			if (chew > feed)
				chew = feed;
		}
		if (chew < 0.f)
			chew = 0.f;
		Want c;
		// THE SAME ECO-COMPOUNDING PREMIUM THE GENERATOR GETS. A generator is
		// priced as though its energy were already metal and then multiplied by
		// what that adds to total economic power; the converter that actually
		// makes that metal was the only half of the pair paying flat, so the
		// pair could never be bought in the order that realizes it.
		// ITS GROUND IS WORTH THE DENSEST CONVERTER'S OUTPUT WHILE AN ECO BUILDING WAITS FOR ROOM, AND FROM THE MOMENT A
		// HAND OF OURS CAN RAISE THE DENSER ONE (his 10-30: "still making basic converters when WE NEED ADVANCED
		// CONVERTERS"; crowd replay: 373 basic against 117 advanced orders from minute 8, all from T1 hands and the
		// commander). Per builder-second the basic converts 1.6x more (70 E for 2,600 against 600 for 35,000), so only
		// the ground decides. Holding it is a flow: per cell, what the best converter we can build makes there beyond this
		// one comes off the yield BEFORE the growth premium, realize share and acceleration, which scale the yield (a seat
		// at 0-6 m/s of its own priced a basic at 41-87 m/s, and the charge taken after them changed nothing: crowd3,
		// 537 basic against 171 advanced).
		float cYield = chew * Catalog::gConvRatio[d];
		// ...BY THE SHARE OF OUR CONVERSION THE DENSER ONE ALREADY DOES. The full charge from the first T2 hand cost the
		// economy against v0.4.09 (ng1, 8 1v1s: with it off 5-0-3 and 1.86x the metal earned, against the code-only
		// arm's 3-1-4 and 0.77x): one hand at 20-40 m/s raises advanced converters far slower than the energy comes,
		// and a basic's ground is nobody's then. It is the advanced fleet's ground once that fleet does the converting
		// -- the 500 m/s seats of his crowd games -- so the charge scales with the denser converters' share of our
		// conversion capacity, and is whole while an eco building waits for room.
		DenserHandsSecs(d, 0.f);
		float groundW = 0.f;
		if (EcoRoomShort()) {
			groundW = 1.f;
		} else if (gDhBest >= 0) {
			const float denserE = DenserConvStandingE(d);
			const float allE = ConvCapE();
			groundW = (allE > denserE) ? (denserE / allE) : ((denserE > 0.f) ? 1.f : 0.f);
		}
		if (cvWet)
			groundW = 0.f;   // apex-patch (local) 261: the land farm's ground charge does not apply on water
		if (groundW > 0.f) {
			RefreshBestCells();
			const float cellsR = float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
			const float mineE = Catalog::gConvCapacity[d] / cellsR;
			if (gBestMcell > mineE)
				cYield -= groundW * cellsR * (gBestMcell - mineE) * BestConvRatio();
		}
		if (cYield <= 0.f) {
			++gCwGround;
			continue;
		}
		float cGain = cYield;
		float cAccel = 0.f;
		if ((cvBestPerCell > 0.f) && !cvWet) {   // apex-patch (local) 261: no land per-cell ceiling for a floater
			const float cellsI = float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
			const float mine = Catalog::gConvCapacity[d] * Catalog::gConvRatio[d] / cellsI;
			if (mine < cvBestPerCell)
				cGain *= mine / cvBestPerCell;
		}
		if (realize) {
			// THE SAME SIZE DOUBLE-COUNT THE GENERATOR HAD. cGain is already
			// linear in what this converter chews, and multiplying it again by
			// its own share of the economy means anything bigger than the whole
			// economy takes the full multiplier -- so the Epic Energy Converter
			// kept winning at 9,000 metal even after its chew was capped to the
			// energy we actually make (apexearth, watching, twice). The
			// appetite is the spare energy the ECONOMY has, which is one number
			// for every candidate in the election.
			float growC = cGain;
			if (ai.GetTunable("apex_energy_growth_flat", TUNE_ENERGY_GROWTH_FLAT) > 0.f) {
				growC = eSurplus * BestConvRatio();
				if (growC < 0.f)
					growC = 0.f;
			}
			cGain *= 1.f + cvGrowK
					* growC / ((cvPower > growC) ? cvPower : ((growC > 0.f) ? growC : 1.f));
		}
		{
			const float cvReal = MRealizeShare(cYield,
					Catalog::BuildSecondsAt(d, Catalog::gBuildPower[uid]));   // its metal must be spendable too
			cGain *= cvReal;
			cAccel = IncomeAccelM(cYield) * cvReal;
			cGain += cAccel;
		}
		ValueOf(d, cGain, WalkSecTo(unit, cvSite),   // apex-patch (local) 261
				Catalog::gBuildPower[uid], c, true, 0.f, EcoHorizonOn() || EcoReturnOn());
		c.accelM = cAccel;
		// SPACE IS WHAT THE ADVANCED CONVERTER BUYS. Ratio alone says T1 is
		// nearly as good and far cheaper; what T2 actually buys is ten times
		// the throughput behind the same guns, and a body that does not die to
		// one hit (apexearth). The rent prices the first; the second is the
		// stream's own survival, which cover already raises.
		{
			const float cellsC = float((Catalog::gAreaCells[d] > 0)
					? Catalog::gAreaCells[d] : 1);
			float rent = cvWet ? BlastCollateralM(cvSite, d)   // apex-patch (local) 261: water has no land rent or crowding; the blast is taken at the wet site
				: (((Catalog::gAreaCells[d] > 0)
						? (cvRentCell * float(Catalog::gAreaCells[d])) : 0.f)
					+ cvCrowdCell * cellsC
					+ BlastCollateralM(cSite, d));   // its fuse, and its neighbours'
			// apex-patch (local) 156: the ground is charged per E/s converted, against the basic converter's energy per cell
			if (ConvT2FirstOn() && (cv6T1Cell > 0.f)) {
				const float cv6Mine = Catalog::gConvCapacity[d] / cellsC;
				if (cv6Mine > cv6T1Cell)
					rent *= cv6T1Cell / cv6Mine;
			}
			if (rent > 0.f) {
				c.mCost += rent;
				c.value = (c.gain > 0.f) ? (c.gain / (c.mCost + c.tCost)) : 0.f;
			}
		}
		if (c.value > w.value) {
			w = c;
			w.kind = WK_CONVERT;
			@w.def = Catalog::Def(d);
			w.pos = cvSite;   // apex-patch (local) 261: the wet site for a floater
			cvDisp = gPrLastDisp;
			cvRisk = gPrLastRisk;
			cvFlow = gPrLastFlow;
			cvChew = chew;
		}
	}
	if (w.value > 0.f) {
		++gCwProposed;
		gCwVal = w.value;
		ErNotePrice(WK_CONVERT, w);
		ErNoteChew(cvChew);
		// The price, term by term: the seat wasted 24k E/s with the converter
		// at v=8 under an assist at v=17, and only m= and t= were readable.
		if (ai.frame >= gNextConvPriceLog) {
			gNextConvPriceLog = ai.frame + 30 * SECOND;
			const int cd2 = int(w.def.id);
			const float wage = Wage();
			const float lock = (PayH() > 1.f)
					? (Catalog::gCostM[cd2] * (w.buildSec / PayH()) * gPrLockup) : 0.f;
			AiLog("apex: convprice t=" + ai.teamId + " " + w.def.GetName()
				+ " v=" + formatFloat(w.value * 1000.f, "", 0, 2)
				+ " gain=" + formatFloat(w.gain, "", 0, 2)
				+ " m=" + int(w.mCost) + " (metal=" + int(Catalog::gCostM[cd2] * MCostScale())
				+ " e=" + int(Catalog::gCostE[cd2] * EPriceCostAt(w.buildSec, Catalog::gCostE[cd2]))
				+ " space=" + int(float(Catalog::gAreaCells[cd2]) * gPrSpaceM)
				+ " rent=" + int(w.mCost - Catalog::gCostM[cd2] * MCostScale()
					- Catalog::gCostE[cd2] * EPriceCostAt(w.buildSec, Catalog::gCostE[cd2])
					- float(Catalog::gAreaCells[cd2]) * gPrSpaceM) + ")"
				+ " t=" + int(w.tCost) + " (build=" + int(w.buildSec) + "s walk=" + int(w.walkSec)
				+ "s wage=" + formatFloat(wage, "", 0, 1)
				+ " late=" + int(w.gain * w.walkSec) + " lock=" + int(lock)
				+ " rest=" + int(w.tCost - w.walkSec * WalkRateWith(Catalog::gBuildPower[uid], wage)
					- w.buildSec * BuildRateWith(Catalog::gBuildPower[uid], wage) - w.gain * w.walkSec - lock)
				+ " disp=" + int(cvDisp) + " risk=" + int(cvRisk) + " flow=" + int(cvFlow)
				+ " dstream=" + formatFloat(DisplacedStreamM(), "", 0, 1)
				+ " mInc=" + formatFloat(Eco::MInc(), "", 0, 1) + ")");
		}
	} else {
		++gCwNoDef;
	}
	ConvWhyLog();
	return w;
}

// apex-patch (local) 144 (spec docs/superpowers/specs/2026-12-19-apex-spend-bank-storage-design.md): storage is built again, to the measure the user asked for
// ("Build storage earlier"; "we need to add T1 energy and metal storage builds, that convert to T2 storage like
// other eco"). T1 metal storage while storage holds under apex_mstore_s seconds of income; a kind's T2 storage once
// apex_stor_up_n completed T1 stand (T1 energy storage itself stays with ProposeStorage's converter band). The
// reclaim niche this slot once served is not brought back: the old reason ("31 storages stood in one 1v1") is
// answered by the 30 s test and the one-live-request-per-kind rule.
array<int> gStoreLogAt = {0};
array<float> gSuMin = {-1.f, -1.f};
array<float> gSuPeak = {0.f, 0.f};
array<int> gSuLogAt = {0, 0};

float SuCap(int suD, int suK)
{
	return (suK == 0) ? Catalog::gStoreM[suD] : Catalog::gStoreE[suD];
}

// a plain storage of the kind: not a gun, shield, converter or generator (decided once per def)
array<int> gSuIs;   // 0 unknown, 1 metal, 2 energy, 3 neither
array<bool> gSuBuildable;   // some builder of ours can build it
int SuKindOf(int suD)
{
	if ((suD < 1) || (suD > Catalog::gDefCount))
		return 3;
	if (gSuIs.length() == 0)
		gSuIs.resize(uint(Catalog::gDefCount + 1));
	if (gSuIs[uint(suD)] == 0) {
		int suR = 3;
		// live 144: judged by stats, a mex (50 metal) read as T1 metal storage and t1 ate three working armmex. The
		// user's rule: the four storage buildings of each faction, by name, and nothing else.
		const string suNm = Catalog::Def(suD).GetName();
		if ((suNm == "armmstor") || (suNm == "cormstor") || (suNm == "legmstor")
			|| (suNm == "armuwadvms") || (suNm == "coruwadvms") || (suNm == "legamstor"))
			suR = 1;
		else if ((suNm == "armestor") || (suNm == "corestor") || (suNm == "legestor")
			|| (suNm == "armuwadves") || (suNm == "coruwadves") || (suNm == "legadvestore"))
			suR = 2;
		gSuIs[uint(suD)] = suR;
	}
	return gSuIs[uint(suD)];
}

bool SuKindDef(int suD, int suK)
{
	return SuKindOf(suD) == suK + 1;
}

// the defs some builder of ours (available, in a build list) can place
bool SuBuildable(int suD)
{
	if ((gSuBuildable.length() == 0) && (Catalog::gDefCount > 0)) {
		gSuBuildable.resize(uint(Catalog::gDefCount + 1));
		for (int suB = 1; suB <= Catalog::gDefCount; ++suB) {
			if (!Catalog::gBuilder[suB] || !Catalog::gAvailable[suB])
				continue;
			const array<int>@ suL = Catalog::BuildsOf(suB);
			for (uint suJ = 0; suJ < suL.length(); ++suJ)
				if ((suL[suJ] >= 1) && (suL[suJ] <= Catalog::gDefCount) && Catalog::gAvailable[suL[suJ]])
					gSuBuildable[uint(suL[suJ])] = true;
		}
	}
	return (suD >= 0) && (suD < int(gSuBuildable.length())) && gSuBuildable[uint(suD)];
}

// the smallest storage of the kind we can build: the T1 size (a T2 is over half as big again)
float SuMinCap(int suK)
{
	if (gSuMin[uint(suK)] >= 0.f)
		return gSuMin[uint(suK)];
	if (Catalog::gDefCount <= 0)
		return 0.f;
	float suM = 1e9f;
	for (int suD = 1; suD <= Catalog::gDefCount; ++suD)
		if (SuKindDef(suD, suK) && SuBuildable(suD) && (SuCap(suD, suK) < suM))
			suM = SuCap(suD, suK);
	if (suM > 1e8f)
		return 0.f;
	gSuMin[uint(suK)] = suM;
	return suM;
}

// completed storage of the kind: T1 capacity and count, T2 capacity (finished units only, gOwnCount); once a frame
array<int> gSuMemoAt = {-1, -1};
array<float> gSuMemo1 = {0.f, 0.f};
array<float> gSuMemo2 = {0.f, 0.f};
array<int> gSuMemoN = {0, 0};
void SuState(int suK, float &out suT1, float &out suT2, int &out suN1)
{
	const uint suU = uint(suK);
	if (gSuMemoAt[suU] != ai.frame) {
		gSuMemoAt[suU] = ai.frame;
		gSuMemo1[suU] = 0.f;
		gSuMemo2[suU] = 0.f;
		gSuMemoN[suU] = 0;
		const float suMin = SuMinCap(suK);
		for (int suD = 1; (suD <= Catalog::gDefCount) && (suD < int(gOwnCount.length())); ++suD) {
			if ((gOwnCount[uint(suD)] <= 0) || !SuKindDef(suD, suK))
				continue;
			const float suC = SuCap(suD, suK) * float(gOwnCount[uint(suD)]);
			if (SuCap(suD, suK) <= suMin * 1.5f) {
				gSuMemo1[suU] += suC;
				gSuMemoN[suU] += gOwnCount[uint(suD)];
			} else
				gSuMemo2[suU] += suC;
		}
		if (gSuMemo1[suU] > gSuPeak[suU])
			gSuPeak[suU] = gSuMemo1[suU];
	}
	suT1 = gSuMemo1[suU];
	suT2 = gSuMemo2[suU];
	suN1 = gSuMemoN[suU];
}

Want@ ProposeStore(CCircuitUnit@ unit)
{
	Want w;
	const float msS = ai.GetTunable("apex_mstore_s", TUNE_MSTORE_S);
	const float msUp = ai.GetTunable("apex_stor_up_n", TUNE_STOR_UP_N);
	if ((msS <= 0.f) && (msUp <= 0.f))
		return w;
	const int msUid = int(unit.circuitDef.id);
	const array<int>@ msBuilds = Catalog::BuildsOf(msUid);
	const AIFloat3 msSite = EcoSiteFor(unit);
	for (int msK = 0; msK < 2; ++msK) {
		int msLo = -1;
		int msHi = -1;
		bool msLive = false;
		for (uint msI = 0; msI < msBuilds.length(); ++msI) {
			const int msD = msBuilds[msI];
			if (!Catalog::gAvailable[msD] || Catalog::gFloater[msD] || Catalog::gSub[msD] || !SuKindDef(msD, msK))
				continue;
			if (Requests::LiveOfDef(Catalog::Def(msD)))
				msLive = true;
			if ((msLo < 0) || (SuCap(msD, msK) < SuCap(msLo, msK)))
				msLo = msD;
			if ((msHi < 0) || (SuCap(msD, msK) > SuCap(msHi, msK)))
				msHi = msD;
		}
		if ((msLo < 0) || msLive)
			continue;
		float msT1 = 0.f;
		float msT2 = 0.f;
		int msN1 = 0;
		SuState(msK, msT1, msT2, msN1);
		int msPick = -1;
		if ((msUp > 0.f) && (SuCap(msHi, msK) > SuCap(msLo, msK) * 1.5f) && (float(msN1) >= msUp)
			&& (msT2 < gSuPeak[uint(msK)]))   // no more T2 once it covers the T1s
			msPick = msHi;
		else if ((msK == 0) && (msS > 0.f) && (Eco::MStor() < msS * Eco::MInc()) && !MStoreHeld())   // apex-patch (local) 157
			msPick = msLo;
		if (msPick < 0)
			continue;
		const float msInc = (msK == 0) ? Eco::MInc() : Eco::EInc();
		float msGain = SuCap(msPick, msK);
		if (msGain > msInc * 30.f)
			msGain = msInc * 30.f;
		if (msK == 1)
			msGain *= BestConvRatio();
		if (msGain <= 0.f)
			continue;
		Want c;
		ValueOf(msPick, msGain, WalkSecTo(unit, msSite), Catalog::gBuildPower[msUid], c, true, 0.f,
			EcoHorizonOn() || EcoReturnOn());
		if (c.value > w.value) {
			w = c;
			w.kind = WK_STORE;
			@w.def = Catalog::Def(msPick);
			w.pos = msSite;
		}
	}
	if ((w.value > 0.f) && (w.def !is null) && (ai.frame >= gStoreLogAt[0])) {
		gStoreLogAt[0] = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: mstore t=" + ai.teamId + " def=" + w.def.GetName() + " stor=" + int(Eco::MStor())
			+ " inc=" + int(Eco::MInc()) + " v=" + formatFloat(w.value * 1000.f, "", 0, 2));
	}
	return w;
}


//------------------------------------------------------------------------------
// apex-patch (local) 99r: A SUPER GUN NEEDS ITS SHOT IN THE BANK (user 2026-12-10: "if it is draining too fast, build
// energy silos and generators with the goal to try to manage constant fire rate"). A Ragnarok shot is 15,000 E taken
// at once, 25,000 E/s at full rate; the scripts cannot read weapon defs, so the values are tunables named after the
// def. Starved = the bank under one shot (a charged gun, shot 0: income under pull), as a 60 s running share; at
// apex_gun_starve the deficit floor adds the guns' rate and storage is wanted up to a shot over the converter level.
//------------------------------------------------------------------------------
// apex-patch (local) 233: the storage target follows the shot from the order on (spec 2026-12-22-apex-cannon-reach-gun-storage-design.md)
bool GunEarlyOn()
{
	return ai.GetTunable("apex_gun_store_early", TUNE_GUN_STORE_EARLY) > 0.f;
}

// apex-patch (local) 244 (spec 2026-12-22-apex-gun-store-track-design.md): the target follows the frame's progress
bool GunTrackOn()
{
	return GunEarlyOn() && (ai.GetTunable("apex_gun_store_track", TUNE_GUN_STORE_TRACK) > 0.f);
}

float GunShotDefault(const string& in gn)
{
	if (gn == "armvulc")
		return TUNE_GUN_SHOT_E_ARMVULC;
	if (gn == "corbuzz")
		return TUNE_GUN_SHOT_E_CORBUZZ;
	if (gn == "legstarfall")
		return GunEarlyOn() ? TUNE_GUN_SHOT_E_LEGSTARFALL : 0.f;   // apex-patch (local) 233: switch 0 = Starfall's shot 0, as 99r
	return TUNE_GUN_SHOT_E_OTHER;
}

float GunRateDefault(const string& in gn)
{
	if (gn == "armvulc")
		return TUNE_GUN_RATE_E_ARMVULC;
	if (gn == "corbuzz")
		return TUNE_GUN_RATE_E_CORBUZZ;
	if (gn == "legstarfall")
		return TUNE_GUN_RATE_E_LEGSTARFALL;
	return TUNE_GUN_RATE_E_OTHER;
}

float GunShotE(int d)
{
	const string gn = Catalog::Def(d).GetName();
	return ai.GetTunable("apex_gun_shot_e_" + gn, GunShotDefault(gn));
}

float GunRateE(int d)
{
	const string gn = Catalog::Def(d).GetName();
	return ai.GetTunable("apex_gun_rate_e_" + gn, GunRateDefault(gn));
}

int gGunSampAt = -999999;
int gGunLogAt = 0;
int gGunN = 0;
float gGunRate = 0.f;
float gGunShotMax = 0.f;
float gGunStarve = 0.f;
string gStoreWhy = "conv";
float gGunTrackE = 0.f;   // apex-patch (local) 244: the tracked storage target [E], read with GunSample's 1 s cache
float gGunProg = 0.f;     // apex-patch (local) 244: the largest share of its bank any super gun of ours has earned (1 = a gun stands)

void GunSample()
{
	if (ai.frame - gGunSampAt < SECOND)
		return;
	gGunSampAt = ai.frame;
	gGunN = 0;
	gGunRate = 0.f;
	gGunShotMax = 0.f;
	gGunTrackE = 0.f;
	gGunProg = 0.f;
	const bool gstTrack = GunTrackOn();
	const float gstLv = ConvLevel();
	const float gstDiv = (gstLv > 0.1f) ? gstLv : 0.1f;
	float gStarvedN = 0.f;
	const array<int>@ gOwn = OwnedDefs();
	for (uint k = 0; k < gOwn.length(); ++k) {
		const int gd = gOwn[k];
		if ((gOwnCount[uint(gd)] <= 0) || !IsSuperGun(gd))
			continue;
		const int gc = gOwnCount[uint(gd)];
		gGunN += gc;
		gGunRate += GunRateE(gd) * float(gc);
		const float gs = GunShotE(gd);
		if (gs > gGunShotMax)
			gGunShotMax = gs;
		if (gstTrack && (gs > 0.f)) {   // apex-patch (local) 244: a standing gun is owed its whole bank
			const float gstNeed = gs * 1.2f / gstDiv;
			if (gstNeed > gGunTrackE)
				gGunTrackE = gstNeed;
			gGunProg = 1.f;
		}
		bool gStarved = (gs > 0.f) ? (Eco::ECur() < gs) : (Eco::EInc() < Eco::EPull());
		if (GunEarlyOn() && (gs > 0.f) && (Eco::EStor() * ConvLevel() < gs))   // apex-patch (local) 233 (review): a bank that cannot hold the shot is storage's to fix, not generation's
			gStarved = (Eco::EInc() < Eco::EPull());
		if (gStarved)
			gStarvedN += float(gc);
	}
	if (GunEarlyOn()) {   // apex-patch (local) 233: super cannons ordered or framed count for the shot (not for rate or starve), read as EStoreLive reads the live orders
		for (uint gqI = 0; gqI < Requests::gLive.length(); ++gqI) {
			IUnitTask@ gqT = Requests::gLive[gqI];
			if ((gqT is null) || gqT.IsDead() || (gqT.buildDef is null))
				continue;
			if ((Requests::Workers(gqT) == 0) && (ai.frame - Requests::gLiveAt[gqI] > 60 * SECOND))
				continue;   // an order with no worker for a minute is stuck
			const int gqD = int(gqT.buildDef.id);
			if (!IsSuperGun(gqD))
				continue;
			const float gqS = GunShotE(gqD);
			if (gqS > gGunShotMax)
				gGunShotMax = gqS;
		}
	}
	if (gstTrack) {   // apex-patch (local) 244: a super gun's frame (not finished, not abandoned) is owed its bank in proportion to its progress plus a lead; an order with no frame is owed none
		const float gstLead = ai.GetTunable("apex_gun_store_lead", TUNE_GUN_STORE_LEAD);
		for (uint gstR = 0; gstR < ComLen(); ++gstR) {
			if (gComState[gstR] != CS_FRAMED)
				continue;
			const int gstD = gComDef[gstR];
			if (!IsSuperGun(gstD) || ComAbandoned(gstR) || ComIsOrphan(gstR))
				continue;   // apex-patch (local) 244 (review): a frame whose request died (nobody builds it) is owed no bank
			const float gstS = GunShotE(gstD);
			if (gstS <= 0.f)
				continue;
			float gstShare = ComProgress(gstR) + gstLead;
			if (gstShare > 1.f)
				gstShare = 1.f;
			if (gstShare < 0.f)
				gstShare = 0.f;
			const float gstNeedF = gstS * 1.2f / gstDiv * gstShare;
			if (gstNeedF > gGunTrackE)
				gGunTrackE = gstNeedF;
			if (gstShare > gGunProg)
				gGunProg = gstShare;
		}
	}
	const float gNow = (gGunN > 0) ? (gStarvedN / float(gGunN)) : 0.f;
	gGunStarve += (gNow - gGunStarve) / 60.f;
	if (((gGunN > 0) || (gGunShotMax > 0.f)) && (ai.frame >= gGunLogAt)) {   // apex-patch (local) 233: also while a gun is only ordered
		gGunLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: gun-energy t=" + ai.teamId + " guns=" + gGunN + " shot=" + int(gGunShotMax)
			+ " rate=" + int(gGunRate) + " stor=" + int(Eco::EStor()) + " cur=" + int(Eco::ECur())
			+ " inc=" + int(Eco::EInc()) + " pull=" + int(Eco::EPull()) + " starved=" + NnF(gGunStarve, 2)
			+ " askE=" + int(GunAskE()) + " storNeed=" + int(GunStoreNeedE())
			+ " track=" + (gstTrack ? 1 : 0) + " prog=" + NnF(gGunProg, 2));   // apex-patch (local) 244
	}
}

bool GunStarved()
{
	GunSample();
	return (gGunN > 0) && (gGunStarve >= ai.GetTunable("apex_gun_starve", TUNE_GUN_STARVE));
}

float GunAskE()
{
	return GunStarved() ? (gGunRate * ai.GetTunable("apex_gun_fire_share", TUNE_GUN_FIRE_SHARE)) : 0.f;
}

float GunStoreNeedE()
{
	if (GunEarlyOn()) {   // apex-patch (local) 233: the largest shot of the seat's super cannons x 1.2, from the order on; no starve test, no converter-level division
		GunSample();
		if (GunTrackOn())   // apex-patch (local) 244: the bank follows the frame; 0 until one is framed
			return gGunTrackE;
		return (gGunShotMax > 0.f) ? (gGunShotMax * 1.2f) : 0.f;
	}
	if (!GunStarved() || (gGunShotMax <= 0.f))
		return 0.f;
	const float gLevel = ConvLevel();
	return gGunShotMax / ((gLevel > 0.1f) ? gLevel : 0.1f) * 1.2f;
}

}  // namespace Market
