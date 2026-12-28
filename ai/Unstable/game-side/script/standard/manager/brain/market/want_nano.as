namespace Market {
int gNextNanoWantLog = 0;
float gArmyLinesOut = 0.f;   // army metal/s the lines delivered, at the last army-branch read
int gNanoMetalCut = 0;   // nano candidates whose gain the metal feed cut
// Which demand sited the want (w.spotId). Execute honours the first three
// instead of re-deriving the ground, so a line-bought turret stands at the line.
const int NS_FORT = 1;
const int NS_ARMY = 2;
const int NS_LINE = 3;
const int NS_SINK = 4;
const int NS_FARM = 5;
const int NS_FLOOR = 6;
const int NS_YARD = 7;   // beside a yard, at the exact spot priced: the land probe cannot place it

// BARb's floor (apexearth 2026-09-11, twice: "we have to do at least that
// good"; "factories with insufficient supporting nanos should have nanos as
// very important placement by them"): every standing factory keeps 2 / 4 / 9
// caretakers in reach for a T1 / T2 / T3 plant, as stock counts them. Returns
// the worst shortfall and that factory; live nano requests in reach count.
int gFloorYardLoss = 0, gFloorYardAssist = 0, gFloorYardShort = 0;
int gFloorFrame = 0;   // 1 when the worst-short plant is still a frame

int FactoryNanoShort(AIFloat3& out at)
{
	int worst = 0;
	gFloorYardLoss = 0;
	gFloorYardAssist = 0;
	gFloorYardShort = 0;
	gFloorFrame = 0;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if (f is null)
			continue;
		const AIFloat3 fp = f.GetPos(ai.frame);
		if (!OnMap(fp))
			continue;
		const int gap = FloorGapAt(fp, int(f.circuitDef.id));
		if (gap > worst) {
			worst = gap;
			at = fp;
		}
	}
	PlantFrames();
	for (uint k = 0; k < gPlantFrameDef.length(); ++k) {
		const int gap = FloorGapAt(gPlantFramePos[k], gPlantFrameDef[k]);
		if (gap > worst) {
			worst = gap;
			at = gPlantFramePos[k];
			gFloorFrame = 1;
		}
	}
	return worst;
}

int FloorGapAt(const AIFloat3& in fp, int d)
{
	const int tier = PlantTier(d);
	// A gantry keeps the lathe that spends our income (GantryNanoWant),
	// whatever the bank reads.
	const bool gantry = IsGantryDef(d);
	const int want = gantry
			? (NanoBlockFull(d) ? 0 : GantryNanoWant(d))
			: ((tier >= 3) ? 9 : ((tier == 2) ? 4 : 2));
	// A plant whose ground is being raided does not hoist its turret
	// past the draw: the floor sent a nano to the same raided row 104
	// times in one game, every frame killed (watched). Priced like any
	// other want there, it waits for the gun the loss field is buying.
	const bool yard = PlantClass(d) == PC_WATER;
	if (LossNearM(fp, NanoMaxReach()) > 200.f) {
		if (yard)
			++gFloorYardLoss;
		return 0;
	}
	int have = 0;
	NanoNear(fp, NanoMaxReach());
	for (uint q = 0; q < gNanoGrid.hit.length(); ++q) {
		const uint i = uint(gNanoGrid.hit[q]);
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		if (fp.distance2D(gOwnNanoPos[i]) < 0.9f * r)
			++have;
	}
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ lt = Requests::gLive[li];
		if ((lt is null) || lt.IsDead() || (lt.buildDef is null)
			|| (lt.GetBuildType() != Task::BuildType::NANO))
			continue;
		const AIFloat3 lp = lt.GetBuildPos();
		if (OnMap(lp) && (fp.distance2D(lp)
				< 0.9f * Catalog::gBuildDist[int(lt.buildDef.id)]))
			++have;
	}
	// Stock's own gate on that count is its isAssistRequired -- the bank
	// above a fifth of storage and no energy stall -- and its caretakers
	// stand by minute 2 (0.4 per plant at 4 min, 1.7 at 8, measured
	// 2026-09-22). The income arithmetic that stood here asked 26 m/s for
	// the first turret and 44 for the second, which at 12-15 m/s per
	// player held our first plant nano past minute 8.
	if (!gantry && !aiFactoryMgr.isAssistRequired) {
		if (yard)
			++gFloorYardAssist;
		return 0;
	}
	if (yard && (want > have))
		++gFloorYardShort;
	return want - have;
}

// A yard stands in water, so its turrets float beside it: a floating turret
// is a candidate only for a yard, sited on water within its own reach of it.
bool WaterLineAt(const AIFloat3& in p)
{
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && (f.circuitDef !is null)
			&& (PlantClass(int(f.circuitDef.id)) == PC_WATER)
			&& (f.GetPos(ai.frame).distance2D(p) < 64.f))
			return true;
	}
	return false;
}

AIFloat3 NearestYard(const AIFloat3& in from)
{
	AIFloat3 best(-1.f, 0.f, -1.f);
	float bestD = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null)
			|| (PlantClass(int(f.circuitDef.id)) != PC_WATER))
			continue;
		const AIFloat3 p = f.GetPos(ai.frame);
		const float dd = p.distance2D(from);
		if (!OnMap(best) || (dd < bestD)) {
			best = p;
			bestD = dd;
		}
	}
	return best;
}

array<AIFloat3> gWetNanoSite;
array<AIFloat3> gWetNanoYard;
array<int> gWetNanoDef;
array<int> gWetNanoUntil;

AIFloat3 WetNanoSite(int d, const AIFloat3& in yard, float radius = -1.f)
{
	int k = -1;
	for (uint i = 0; i < gWetNanoDef.length(); ++i) {
		if ((gWetNanoDef[i] == d) && (gWetNanoYard[i].distance2D(yard) < 1.f)) {
			k = int(i);
			break;
		}
	}
	if (k < 0) {
		if (gWetNanoDef.length() >= 16) {
			gWetNanoDef.removeAt(0);
			gWetNanoYard.removeAt(0);
			gWetNanoSite.removeAt(0);
			gWetNanoUntil.removeAt(0);
		}
		k = int(gWetNanoDef.length());
		gWetNanoDef.insertLast(d);
		gWetNanoYard.insertLast(yard);
		gWetNanoSite.insertLast(AIFloat3(-1.f, 0.f, -1.f));
		gWetNanoUntil.insertLast(0);
	}
	if (ai.frame < gWetNanoUntil[k])
		return gWetNanoSite[k];
	gWetNanoUntil[k] = ai.frame + 10 * SECOND;
	const float bd = (radius > 0.f) ? radius : Catalog::gBuildDist[d];
	const AIFloat3 s = ai.FindBuildSiteNear(Catalog::Def(d), yard, bd);
	gWetNanoSite[k] = (OnMap(s) && (s.distance2D(yard) <= bd))
			? s : AIFloat3(-1.f, 0.f, -1.f);
	return gWetNanoSite[k];
}

// THE TURRET THE ENERGY WOULD UNBLOCK (his 10-20: "not enough build power. Make more nano
// turrets earlier"; his rule that an enabler inherits the value of what it enables). A turret held back only by
// energy loses its gain to the cap above; the generator that closes that gap carries it, so the solar comes first
// and the turret follows on energy that exists. Pricing the turret past the cap without building the energy took
// it from the upgrades (-31%, the deleted TUNE_NANO_E_COST).
float gNebM = 0.f, gNebE = 0.f;
int gNebAt = -999999;
void NanoEBlockNote(float lostM, float shortE)
{
	if ((lostM <= 0.f) || (shortE <= 1.f))
		return;
	if ((ai.frame - gNebAt > 5 * SECOND) || (lostM > gNebM)) {
		gNebM = lostM;
		gNebE = shortE;
		gNebAt = ai.frame;
	}
}
float NanoEBlockGain(float makeE)
{
	if ((ai.frame - gNebAt > 5 * SECOND)
		|| (gNebE <= 1.f) || (makeE <= 0.f))
		return 0.f;
	return gNebM * ((makeE < gNebE) ? (makeE / gNebE) : 1.f);
}

Want@ ProposeNano(CCircuitUnit@ unit)
{
	Want w;
	// Overflow is nano demand in its own right: a nano never walks, so it
	// absorbs overflow at face value even when the mobile fleet's paper
	// capacity looks sufficient. And a WORKING factory with no nano in
	// reach is full demand by itself -- the first lab must not build cons
	// unassisted while metal overflows (apexearth 2026-08-23, twice).
	// Raw overflow is NOT nano demand: overflow that persists after the
	// last nano proves nanos are not absorbing it (a full-metal stall
	// bought nanos at face value forever while the T2 lab priced at
	// nothing -- watched). BP demand sizes against income (BPGap) and
	// against lines with real work (UnservedLineSpend) -- the honest-
	// feedback law; overflow's buyers are converters, storage and tech.
	// NANOS SERVE FACTORIES AND BIG BUILDS ONLY (apexearth: "these nano
	// farms are just not working out... ditch that idea entirely. The
	// nanos are just for factories and expensive buildings like fusions
	// and afus"). Demand: working lines short of hands, or a fusion-tier
	// frame standing without its ring of ~3 (his read of stock's
	// caretaker logic). The income-headroom gap (BPGap) buys constructors
	// now, never farm turrets.
	AIFloat3 linePos;
	float lineNeed = NeediestLine(linePos);
	// A SHIFT IS NOT A SHORTAGE OF LATHE WHILE LATHE STANDS IDLE -- the law the
	// waste term below already runs under. Alone of the terms here the shift is
	// not bounded by FreeMetalFlow, and a turret landing out of the buying
	// line's reach raises LowerLinesEat and so raises that line's OWN shift, so
	// it ran away: docs/tunables.md.
	if (gLineShift > 0.f) {
		const float slack = IdleNanoLatheM();
		lineNeed -= (slack < gLineShift) ? slack : gLineShift;
		if (lineNeed < 0.f)
			lineNeed = 0.f;
	}
	bool haveLine = (lineNeed > 0.f) && OnMap(linePos);
	AIFloat3 sinkPos = AIFloat3(-1.f, 0.f, -1.f);
	float sinkNeed = 0.f;
	bool sinkPlanned = false;
	// The free flow and the two shares are the same question for every site --
	// they were re-asked once per live request.
	const float snFree = FreeMetalFlow()
			* ai.GetTunable("apex_nano_site_share", TUNE_NANO_SITE_SHARE);
	const float snH = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	for (uint si = 0; si < Requests::gLive.length(); ++si) {
		IUnitTask@ st = Requests::gLive[si];
		if ((st is null) || (st.buildDef is null))
			continue;
		const int bd = int(st.buildDef.id);
		if (!NanoSinkWorthy(bd))
			continue;
		const AIFloat3 sp3 = st.GetBuildPos();
		if (!OnMap(sp3))
			continue;
		// The sink's own metal density prices what lathe here can absorb:
		// an AFUS runs 0.11 m per buildtime-unit where the 7/80 flat said
		// 0.0875 for everything.
		const float sdens = (Catalog::gBuildTime[bd] > 1.f)
				? (Catalog::gCostM[bd] / Catalog::gBuildTime[bd])
				: (7.f / 80.f);
		const float ringEat = RingBPAt(sp3) * sdens;
		// ONE LAW FOR EVERY SITE: demand is what the economy can feed the
		// site, less the lathe already standing on it. A binary "fewer than
		// three" priced a frame at full free flow and counted its crew as
		// demand rather than as supply, in a currency no factory could
		// match -- so build sites took the turrets a queued, nano-less lab
		// was asking for (apexearth: "we rarely make them around factories
		// that are building units").
		float crew3 = 0.f;
		array<CCircuitUnit@>@ cu3 = st.GetUnits();
		if (cu3 !is null) {
			for (uint ci = 0; ci < cu3.length(); ++ci) {
				if ((cu3[ci] !is null) && (cu3[ci].circuitDef !is null))
					crew3 += Catalog::gBuildPower[int(cu3[ci].circuitDef.id)]
							* sdens;
			}
		}
		// WHAT THE SITE CAN BE FED, NOT A NUMBER. This clamped demand at a
		// bare 35 metal/s, and one nano absorbs NANO_ABSORB (17.5) -- so TWO
		// turrets zeroed the demand at any income, forever. Measured in a
		// watched game: five T2 bot labs with at most four nanos between them
		// and a gantry on five, against an enemy gantry running 38 (apexearth:
		// "they're going to kick our ass"). Spare metal flow is the honest
		// bound and it already scales with the economy and the bank, so the
		// turret count rises with income on its own and needs no ceiling.
		float need = snFree - crew3 - ringEat;
		// A FRAME'S STREAM DIES AT COMPLETION where a line's runs forever, so
		// the sink's need is scaled by its remaining life over the payback
		// horizon: cost over what the crew already eats. A bare afus reads
		// minutes of life and takes its first turrets (his ruling); a crewed
		// frame reads seconds and stops outbidding every working lab with the
		// whole feed -- measured 2074 sink sitings against 2 line sitings,
		// mean priced need 389 m/s, while 46% of income overflowed.
		// ...but a PLANT's frame is the plant's ring, and a BIG ECO frame
		// stands in the reactor cluster where the next one is raised: their
		// turrets keep working at completion, so neither is life-scaled
		// (apexearth 2026-09-18: the turrets served the factories while the
		// fusions were raised by hands alone).
		if ((Catalog::gBuildsList[bd].length() == 0) && !BigEcoDef(bd)) {
			const float eat = crew3 + ringEat;
			const float oneNano = 200.f * sdens;
			float life = Catalog::gCostM[bd]
					/ ((eat > oneNano) ? eat : oneNano);
			float sh = life / ((snH > 1.f) ? snH : 900.f);
			if (sh < 1.f)
				need *= sh;
		}
		if (need > sinkNeed) {
			sinkNeed = need;
			sinkPos = sp3;
		}
	}
	// A FRAME THE PLAN HOLDS IS A SINK BEFORE ITS FIRST HAND ARRIVES: priced only once it had a crew, the turrets came
	// after the frame. The first advanced fusion was put down with lathe for 229 s in its reach and took 203, with the
	// metal bank full for those three minutes and 12-26 of 57-156 turrets in reach of a big frame (Mac economy game,
	// 12-27). Same law as a live frame, with no crew; the turret stands beside the footprint, on the asker's side.
	if (PlannerOn()) {
		const AIFloat3 from = unit.GetPos(ai.frame);
		for (uint pi = 0; pi < PnListLen(); ++pi) {
			int bd = -1;
			AIFloat3 sp3;
			AIFloat3 listed;
			// the plan lists a generator at the farm's point; the executor puts it where the lathe is (LatheSite)
			if (!PnUnstartedFrame(pi, bd, listed) || !NanoSinkWorthy(bd) || !LatheSiteLast(bd, sp3))
				continue;
			const float sdens = (Catalog::gBuildTime[bd] > 1.f) ? (Catalog::gCostM[bd] / Catalog::gBuildTime[bd]) : (7.f / 80.f);
			const float ringEat = RingBPAt(sp3) * sdens;
			float need = snFree - ringEat;
			if ((Catalog::gBuildsList[bd].length() == 0) && !BigEcoDef(bd)) {
				const float oneNano = 200.f * sdens;
				const float sh = Catalog::gCostM[bd] / ((ringEat > oneNano) ? ringEat : oneNano) / ((snH > 1.f) ? snH : 900.f);
				if (sh < 1.f)
					need *= sh;
			}
			if (need <= sinkNeed)
				continue;
			const float half = 4.f * float(((Catalog::gFootX[bd] > Catalog::gFootZ[bd]) ? Catalog::gFootX[bd] : Catalog::gFootZ[bd]) + 3) + 16.f;
			const float dx = from.x - sp3.x, dz = from.z - sp3.z;
			const float dl = sqrt(dx * dx + dz * dz);
			AIFloat3 beside = sp3;
			if (dl > 1.f) {
				beside.x += dx / dl * half;
				beside.z += dz / dl * half;
			} else
				beside.x += half;
			if (!OnMap(beside))
				continue;
			sinkNeed = need;
			sinkPos = beside;
			sinkPlanned = true;
		}
	}
	// AN ARMY SHORTFALL IS NANO DEMAND (apexearth: "if we have need for more
	// army, one solution is adding a nano turret near the factory"). A line's
	// own spend can be fully served while the army we need is still short --
	// the answer then is not another line, it is more lathe on the one we have.
	// Bounded by what the economy can actually feed, so it never buys hands
	// that would stand idle.
	float armyNeed = 0.f;
	AIFloat3 armyPos;
	{
		const float gap = ArmyTarget() - ArmyValue();
		if (gap > 0.f) {
			float wantRate = gap / ArmyFillS();
			const float free4 = FreeMetalFlow();
			if (wantRate > free4)
				wantRate = free4;
			// NET OFF THE LATHE ALREADY THERE. Every other demand term here
			// subtracts the hands already serving the site; this one did not, so
			// an army below target bought a turret however many were standing --
			// and the turret, being a structure, raised gAssetsM and so raised
			// ArmyTarget, while builders are excluded from ArmyValue and so can
			// never close the gap. Build power demanding build power.
			// ...and the lathe is what the lines DELIVER, not their nameplate:
			// 22.5 m/s of nameplate stood against ~4 m/s delivered, and no
			// turret went up at a lab from minute 3 to 19 (his 10-13 watch game).
			float lathe = 0.f;
			if ((wantRate > 0.f) && AnyLineSite(armyPos, lathe)) {
				gArmyLinesOut = 0.f;
				for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
					if (Factory::gFacUnits[fi] !is null)
						gArmyLinesOut += Brain::LineOutMps(Factory::gFacUnits[fi].id);
				}
				armyNeed = wantRate - gArmyLinesOut;
				if (armyNeed < 0.f)
					armyNeed = 0.f;
			}
		}
	}
	// Fed by what is spare on average, not on one tick: the raw flow reads free
	// metal at an empty bank, and the line's shift term had no bound. The floor
	// and the fortification keep their own rulings.
	// ...and net of the lathe already standing idle, as the waste term is.
	TrackIncome();
	const float idleL = IdleNanoLatheM();
	const float spareS = gMSpareEma + Eco::MCur() / 60.f;
	if (lineNeed > spareS)
		lineNeed = spareS;
	if (sinkNeed > spareS)
		sinkNeed = spareS;
	if (armyNeed > spareS)
		armyNeed = spareS;
	const float idleAtLine = OnMap(linePos) ? IdleNanoLatheNear(linePos) : idleL;
	lineNeed = (lineNeed > idleAtLine) ? (lineNeed - idleAtLine) : 0.f;
	// Only lathe idle WITHIN REACH of the frame answers it: turrets idle at a
	// quiet lab across the base zeroed a fusion's demand (apexearth 2026-10-02:
	// "we're overflowing and we don't have enough build power").
	const float idleAtSink = OnMap(sinkPos) ? IdleNanoLatheNear(sinkPos) : idleL;
	const float idleAtArmy = OnMap(armyPos) ? IdleNanoLatheNear(armyPos) : idleL;
	sinkNeed = (sinkNeed > idleAtSink) ? (sinkNeed - idleAtSink) : 0.f;
	armyNeed = (armyNeed > idleAtArmy) ? (armyNeed - idleAtArmy) : 0.f;
	haveLine = (lineNeed > 0.f) && OnMap(linePos);
	float over = (sinkNeed > lineNeed) ? sinkNeed : lineNeed;
	if (armyNeed > over)
		over = armyNeed;
	// METAL WE FAIL TO SPEND IS NANO DEMAND IN ITS OWN RIGHT (apexearth
	// 2026-08-27: "We didn't have nearly enough nano turrets to spend the
	// amount of metal we were making... we'd need 20x the amount"). Overflow
	// is the measured failure to spend, so the lathe fleet grows until the
	// waste stops -- no count, no cooldown, and it reads zero the moment the
	// economy is actually being spent. Sited by the fallback chain below.
	// ...NET OF THE TURRETS ALREADY IDLE: waste beside lathe with nothing to
	// lathe is a shortage of sites, not of turrets.
	{
		const float wasted = OverflowM() - IdleNanoLatheM();
		if (wasted > over)
			over = wasted;
	}
	// THE FORTIFICATION WANTS LATHE. apexearth 2026-08-30: "T1 cons around
	// that frontline make the nano turrets. These are to help build faster,
	// and to heal up these defenses when they come under attack. The result
	// is a strong fortification that will survive."
	//
	// A nano was priced purely as build power, so the repair half of that was
	// worth nothing anywhere in this AI. A lathe standing in the guns returns
	// the tower metal it keeps alive, and the ground where that pays is the
	// ground that has already been eating towers -- Military::FenceLostNear is
	// a freshness-weighted count of our OWN guns lost near a point, so the
	// demand appears where defences actually die and decays on its own when
	// they stop dying. No count, no timer: a quiet wall prices zero.
	float fortNeed = 0.f;
	AIFloat3 fortPos;
	{
		// The reach this builder could actually stand a lathe with.
		float nanoReach = 0.f;
		const array<int>@ nb = Catalog::BuildsOf(int(unit.circuitDef.id));
		for (uint ni = 0; ni < nb.length(); ++ni) {
			const int nd = nb[ni];
			if (Catalog::gAvailable[nd] && IsLatheDef(nd)
				&& (Catalog::gBuildDist[nd] > nanoReach))
				nanoReach = Catalog::gBuildDist[nd];
		}
		AIFloat3 fwd;
		if ((nanoReach > 1.f) && Military::ForwardMostFence(fwd) && OnMap(fwd)) {
			const float fenceM = Military::FenceGunMetalNear(fwd, nanoReach);
			const float lost = Military::FenceLostNear(fwd, nanoReach);
			const float h = ai.GetTunable("apex_exposed_loss_s",
					TUNE_EXPOSED_LOSS_S);
			if ((fenceM > 1.f) && (lost > 0.f) && (h > 1.f)) {
				// Metal per second of gun that this ground has been losing --
				// the rate a lathe here is answering. Same currency as every
				// other term above (FreeMetalFlow), so it competes rather
				// than overrides.
				fortNeed = fenceM * lost / h;
				fortPos = fwd;
			}
		}
		// THE HELD LINE WANTS ITS LATHE BEFORE IT STARTS DYING (apexearth
		// 2026-09-02: "make nano turrets up there. If we're fighting enemies,
		// we can fight within range of our nano turrets and then get healed
		// while we fight"). Worth the gun metal standing on the line times
		// the hazard there -- what a lathe keeps alive per second -- while no
		// lathe stands or is ordered within reach of it.
		AIFloat3 fl;
		float flGuns = 0.f;
		if ((nanoReach > 1.f) && WallSupportSlot(nanoReach, fl, flGuns)) {
			const float lineNano = flGuns * HazardWith(fl, CoverAt(fl));
			if (lineNano > fortNeed) {
				fortNeed = lineNano;
				fortPos = fl;
			}
		}
	}
	if (fortNeed > over)
		over = fortNeed;
	float labNeed = 0.f;
	if (LabNanoOn()) {
		LabNanoScan();
		if (OnMap(gLnPos))
			labNeed = gLnNeed;
	}
	if (labNeed > over)
		over = labNeed;
	// The floor bids the turret's whole drain at the short factory; Decide
	// hoists a floor-sourced want ahead of the draw.
	AIFloat3 floorPos;
	const int floorShort = FactoryNanoShort(floorPos);
	const float floorNeed = ((floorShort > 0) && OnMap(floorPos)) ? 200.f * (7.f / 80.f) : 0.f;
	if (floorNeed > over)
		over = floorNeed;
	// Energy a new lathe could draw: what the standing work commits, not the
	// momentary pull -- a lull between jobs priced turrets that then ran stalled.
	float nanoSpareE = Eco::EInc() + EMakeInFlight();
	float eDem = 0.f, eFlight = 0.f, eBank = 0.f;
	{
		TrackEPull();
		float dem = Eco::EPull() - ConvUseE();
		if (dem < gEDemandPk)
			dem = gEDemandPk;
		eDem = dem;
		eFlight = EDrainAhead() + LineDrainE();
		nanoSpareE -= dem + eFlight;
		// The bank over the stall horizon, as MetalFreeRate counts metal's: 11,000 stored read as nothing
		// and held every lathe off for minutes with 7,000 metal banked (his 10-12 watch game 8).
		const float h = EGenBuildSeconds();
		eBank = Eco::ECur() / ((h > 1.f) ? h : 1.f);
		if (eBank > -nanoSpareE)
			eBank = (nanoSpareE < 0.f) ? -nanoSpareE : 0.f;
		nanoSpareE += eBank;
		// ...but energy spilling from a full bank now is spare whatever the
		// estimate says: the cut held lathe off while both banks spilled.
		if (aiEconomyMgr.isEnergyFull) {
			const float exc = aiEconomyMgr.energy.excess;
			if (nanoSpareE < exc)
				nanoSpareE = exc;
		}
	}
	// What the nano want saw, whether or not it bids (sampled 10 s): the
	// line's free flow against what it eats is the whole "not supporting
	// the factory" question.
	if (ai.frame >= gNextNanoWantLog) {
		gNextNanoWantLog = ai.frame + 10 * SECOND;
		AIFloat3 lp0;
		float lathe0 = 0.f;
		AnyLineSite(lp0, lathe0);
		AiLog(Factory::T() + "apex: nanowant " + unit.circuitDef.GetName()
			+ " gantry=" + (GantryShortSite() ? ((GantryShortIsFrame() ? "frame:" : "")
				+ gGantryShortN + "/" + gGantryShortWant) : "ok")
			+ " frames=" + gPlantFrameDef.length() + " floorFrame=" + gFloorFrame
			+ " feed=" + formatFloat(FreeMetalFlow(), "", 0, 1)
			+ " spare=" + formatFloat(spareS, "", 0, 1)
			+ " line=" + formatFloat(lineNeed, "", 0, 1)
			+ " shift=" + formatFloat(gLineShift, "", 0, 1)
			+ " lathe=" + formatFloat(lathe0, "", 0, 1)
			+ " sink=" + formatFloat(sinkNeed, "", 0, 1) + (sinkPlanned ? "(planned)" : "")
			+ " army=" + formatFloat(armyNeed, "", 0, 1) + " delivered=" + formatFloat(gArmyLinesOut, "", 0, 1)
			+ " waste=" + formatFloat(OverflowM(), "", 0, 1)
			+ " idle=" + formatFloat(IdleNanoLatheM(), "", 0, 1)
			+ " fort=" + formatFloat(fortNeed, "", 0, 1)
			+ " lab=" + formatFloat(labNeed, "", 0, 1)			+ " floor=" + floorShort
			+ " yard(short/loss/assist)=" + gFloorYardShort + "/" + gFloorYardLoss
				+ "/" + gFloorYardAssist
			+ " over=" + formatFloat(over, "", 0, 1)
			+ " mfree=" + formatFloat(MetalFreeRate(), "", 0, 1) + " metalCut=" + gNanoMetalCut
			+ " eSpare=" + int(nanoSpareE) + "(inc " + int(Eco::EInc()) + " dem " + int(eDem)
				+ " flight " + int(eFlight) + " bank " + int(eBank) + ")" + " eDens=" + formatFloat(LineEnergyDensity(), "", 0, 2)
			+ " bank=" + int(Eco::MCur()) + "/" + int(Eco::MStor()));
	}
	if (over <= 0.5f)
		return w;
	// The turret STANDS where the demand is. A nano bought to serve a line was
	// sited at the eco farm, which is behind the anchor and outside assist
	// reach -- so it could never touch the line that priced it.
	AIFloat3 site = EcoSiteFor(unit);
	int src = NS_FARM;
	// The line takes the tie: a factory converts lathe into army for the rest
	// of the game where a frame stops paying at completion, and the >= the
	// other way sent every overflow-bought turret to a sink. An unset sinkPos
	// is (-1,-1), so the zero-vs-zero case no longer reads as an on-map sink.
	// The fortification takes the site whenever it priced the demand: a lathe
	// bought to hold the wall is worth nothing at the eco farm.
	if ((floorNeed > 0.f) && OnMap(floorPos)) {
		site = floorPos;
		src = NS_FLOOR;
	} else if ((labNeed > 0.f) && (labNeed >= over)) {
		site = gLnPos;
		src = NS_LAB;
	} else if ((fortNeed >= over) && OnMap(fortPos)) {
		site = fortPos;
		src = NS_FORT;
	} else if ((armyNeed >= over) && OnMap(armyPos)) {
		site = armyPos;
		src = NS_ARMY;
	} else if (haveLine && (lineNeed >= sinkNeed)) {
		site = linePos;
		src = NS_LINE;
	} else if ((sinkNeed > 0.f) && OnMap(sinkPos)) {
		site = sinkPos;
		src = NS_SINK;
	}
	const int uid = int(unit.circuitDef.id);
	const array<int>@ builds = Catalog::BuildsOf(uid);
	const bool yardSite = WaterLineAt(site);
	// A floating turret serves the yard, whichever line is neediest overall.
	const AIFloat3 yardAt = yardSite ? site : NearestYard(unit.GetPos(ai.frame));
	const float nanoFreeM = MetalFreeRate();
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gSub[d])
			continue;
		AIFloat3 dSite = site;
		if (Catalog::gFloater[d] || yardSite) {
			if (!OnMap(yardAt))
				continue;
			dSite = WetNanoSite(d, yardAt);
			if (!OnMap(dSite) || !ai.CanDefReachAt(Catalog::Def(uid), unit.GetPos(ai.frame),
					dSite, Catalog::gBuildDist[uid]))
				continue;
		}
		if ((Catalog::gBuildPower[d] <= 0.f) || (Catalog::gBuildsList[d].length() > 0))
			continue;
		// NEVER BUILD WHAT WE WOULD EAT, one family over (apexearth
		// 2026-09-22: "We never treat our T1 construction turrets as obsolete
		// buildings. Eventually the space is better used with T2 construction
		// turrets"). Per hand, as the converter is: the basic turret always
		// won this loop on value -- 4x the metal and 4x the energy for 3x the
		// lathe -- so the advanced one was never built once in a 16-game
		// batch, at any demand.
		if (LatheObsoleteFor(unit, d))
			continue;
		float gainN = 0.f;
		if (src == NS_LAB) {
			gainN = LabNanoGain(d, labNeed);
		} else {
			const float drain = Catalog::gBuildPower[d] * (7.f / 80.f);
			gainN = (over < drain) ? over : drain;
			// A lathe pulls energy as well as metal, so it is worth the share of
			// its ask the energy economy can feed: overflow caused by an e-stall
			// bought the nanos that deepened it (apexearth, watching: "even our
			// nano turrets... are stalling because we lack energy").
			{
				const float askE = Catalog::gBuildPower[d] * LineEnergyDensity() * gainN / drain;
				if (askE > 1.f) {
					const float full = gainN;
					gainN *= (nanoSpareE <= 0.f) ? 0.f : ((nanoSpareE < askE) ? (nanoSpareE / askE) : 1.f);
					// Metal spilling for minutes (his 11-10 Full Metal Plate: energy won 142 of 155 elections and
					// the turrets still waited): the generator carries every turret the spill could feed, at the
					// lathe's metal per E, so a fusion outbids one more solar.
					if ((MFullTrust() < 0.5f) && (full > 0.f) && (over > full)) {
						const float lostAll = over - gainN;
						NanoEBlockNote(lostAll, lostAll * askE / full);
					} else {
						NanoEBlockNote(full - gainN, askE - ((nanoSpareE > 0.f) ? nanoSpareE : 0.f));
					}
				}
			}
			// ...and no more than the metal feed has left over: while what is asked
			// already exceeds what income and bank can feed, more lathe adds nothing.
			if (gainN > nanoFreeM) {
				gainN = (nanoFreeM > 0.f) ? nanoFreeM : 0.f;
				++gNanoMetalCut;
			}
		}
		// what the turrets we stand deliver: a seat whose nanos sit idle does not get the full absorb from the next one
		if (ai.GetTunable("apex_nano_payback", TUNE_NANO_PAYBACK) > 0.f)
			gainN *= 1.f - gNanoIdleShare;
		Want c;
		ValueOf(d, gainN, WalkSecTo(unit, dSite),
				Catalog::gBuildPower[uid], c);
		if (c.value > w.value) {
			w = c;
			w.kind = WK_NANO;
			@w.def = Catalog::Def(d);
			w.pos = dSite;
			w.spotId = (yardSite || Catalog::gFloater[d]) ? NS_YARD : src;
		}
	}
	// THE PLANT RULE ON THE NANO (his 10-20 ruling: a hand whose best buy cannot earn back its cost within the payback
	// horizon helps a build instead). His 10-28 T1-only game: one seat stood 631 turrets at minute 35, 383 idle,
	// bought at gain 0.06-0.26 m/s "over nothing" -- hours to repay -- and his game lagged.
	if ((w.def !is null) && (ai.GetTunable("apex_nano_payback", TUNE_NANO_PAYBACK) > 0.f)) {
		const float h = PayH();
		if ((h > 1.f) && (w.gain * h < w.mCost + w.tCost)) {
			++gNanoPaybackCut;
			if (ai.frame >= gNanoPaybackLogAt) {
				gNanoPaybackLogAt = ai.frame + 30 * SECOND;
				AiLog("apex: nano-payback t=" + ai.teamId + " gain=" + NnF(w.gain, 2) + " cost="
					+ int(w.mCost + w.tCost) + " h=" + int(h) + " cut=" + gNanoPaybackCut);
			}
			return Want();
		}
	}
	return w;
}
int gNanoPaybackCut = 0, gNanoPaybackLogAt = 0;


}  // namespace Market
