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
const int NS_YARDFLOOR = 8;   // apex-patch (local) 183: a yard's own minimum: placed as NS_YARD, hoisted as NS_FLOOR
const int NS_SPFRONT = 9;   // apex-patch (local) 249: beside the front's spill dome: sited at w.pos, no bank-wide batch

// BARb's floor (apexearth 2026-09-11, twice: "we have to do at least that
// good"; "factories with insufficient supporting nanos should have nanos as
// very important placement by them"): every standing factory keeps 2 / 4 / 9
// caretakers in reach for a T1 / T2 / T3 plant, as stock counts them. Returns
// the worst shortfall and that factory; live nano requests in reach count.
int gFloorYardLoss = 0, gFloorYardAssist = 0, gFloorYardShort = 0;
int gFloorFrame = 0;   // 1 when the worst-short plant is still a frame

// apex-patch (local) 235 (spec docs/superpowers/specs/2026-12-22-apex-bare-plants-nano-design.md): a plant with no construction turret in reach
// gets one before any other plant's, the gantry's included; the turret's want is not priced out by a forecast energy shortfall while no stall
// is on (ProposeNano); an outpost's turret stands at its bare plant (OgrNanoAnchor). 0 = as before.
bool NanoBareOn()
{
	return ai.GetTunable("apex_nano_bare_first", TUNE_NANO_BARE_FIRST) > 0.f;
}

// apex-patch (local) 235: scope is the asking hand's outpost slot (-1 home); -2 asks for no scope (today's rule). With the switch on and a scope
// given, only the plants on that scope's ground are looked at, and a bare plant (short, no turret in reach) beats any plant that has one.
// ACCEPTED: a plant with one turret but under its minimum still waits behind the gantry (the user chose "bare plants first", not a round-robin).
// apex-patch (local) 247 part 4: the class a plant with a gap ranks as while its seat spills: 3 bare (235), 2 gantry, 1 T2 plant, 0 the rest
int SpillRank(int spD, bool spBare)
{
	if (spBare)
		return 3;
	// ACCEPTED: a gantry with a large gap absorbs every spill nano until full; T2 labs wait (Alex chose gantry first)
	if (IsGantryDef(spD))
		return 2;
	return (PlantTier(spD) == 2) ? 1 : 0;
}

int FactoryNanoShort(AIFloat3& out at, int scope = -2)
{
	int worst = 0;
	const bool spOn = SpillNano();   // apex-patch (local) 247
	int spBestRank = -1;
	int spBestHave = 0;
	gSpPick = "gap";
	gFloorYardLoss = 0;
	gFloorYardAssist = 0;
	gFloorYardShort = 0;
	gFloorFrame = 0;
	const bool bfOn = (scope != -2) && NanoBareOn() && OgrOn();   // apex-patch (local) 235 review: outpost crews take nano wants only when outposts grow, else the choice is global
	bool bfWorstBare = false;   // apex-patch (local) 235: the plant held in `at` is bare
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if (f is null)
			continue;
		const AIFloat3 fp = f.GetPos(ai.frame);
		if (!OnMap(fp))
			continue;
		if (bfOn && (OpoOwnerAt(fp, true) != scope))
			continue;   // apex-patch (local) 235: another base's plant is that base's hands' to serve
		const int gap = FloorGapAt(fp, int(f.circuitDef.id));
		const bool bfBare = bfOn && (gap > 0) && (NanoHaveAt(fp) == 0);   // apex-patch (local) 235
		if (spOn) {   // apex-patch (local) 247: bare (235) > gantry with a gap > the T2 plant with the fewest nanos in reach (ties: larger gap) > largest gap
			if (gap > 0) {
				const int spRk = SpillRank(int(f.circuitDef.id), bfBare);
				const int spHv = (spRk == 1) ? NanoHaveAt(fp) : 0;
				if ((spRk > spBestRank) || ((spRk == spBestRank) && ((spRk == 1) ? ((spHv < spBestHave) || ((spHv == spBestHave) && (gap > worst))) : (gap > worst)))) {
					worst = gap;
					at = fp;
					spBestRank = spRk;
					spBestHave = spHv;
				}
			}
		} else if (bfOn ? ((gap > 0) && ((bfBare != bfWorstBare) ? bfBare : (gap > worst))) : (gap > worst)) {   // apex-patch (local) 235
			worst = gap;
			at = fp;
			bfWorstBare = bfBare;
		}
	}
	PlantFrames();
	for (uint k = 0; k < gPlantFrameDef.length(); ++k) {
		if (bfOn && (OpoOwnerAt(gPlantFramePos[k], true) != scope))
			continue;   // apex-patch (local) 235
		const int gap = FloorGapAt(gPlantFramePos[k], gPlantFrameDef[k]);
		const bool bfBareF = bfOn && (gap > 0) && (NanoHaveAt(gPlantFramePos[k]) == 0);   // apex-patch (local) 235
		if (spOn) {   // apex-patch (local) 247: as above, frames take part
			if (gap > 0) {
				const int spRkF = SpillRank(gPlantFrameDef[k], bfBareF);
				const int spHvF = (spRkF == 1) ? NanoHaveAt(gPlantFramePos[k]) : 0;
				if ((spRkF > spBestRank) || ((spRkF == spBestRank) && ((spRkF == 1) ? ((spHvF < spBestHave) || ((spHvF == spBestHave) && (gap > worst))) : (gap > worst)))) {
					worst = gap;
					at = gPlantFramePos[k];
					gFloorFrame = 1;
					spBestRank = spRkF;
					spBestHave = spHvF;
				}
			}
		} else if (bfOn ? ((gap > 0) && ((bfBareF != bfWorstBare) ? bfBareF : (gap > worst))) : (gap > worst)) {   // apex-patch (local) 235
			worst = gap;
			at = gPlantFramePos[k];
			gFloorFrame = 1;
			bfWorstBare = bfBareF;
		}
	}
	if (spOn && (worst > 0))
		gSpPick = (spBestRank == 3) ? "bare" : ((spBestRank == 2) ? "gantry" : ((spBestRank == 1) ? "t2" : "gap"));   // apex-patch (local) 247
	return worst;
}

// apex-patch (local) 145 fixup: the turrets in reach of a plant (standing and requested), counted without FloorGapAt's
// early-outs, so the sea ring test reads the ring and nothing else
int NanoHaveAt(const AIFloat3& in fp)
{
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
	return have;
}

int FloorGapAt(const AIFloat3& in fp, int d)
{
	const int tier = PlantTier(d);
	// A gantry keeps the lathe that spends our income (GantryNanoWant),
	// whatever the bank reads.
	const bool gantry = IsGantryDef(d);
	int want = gantry
			? (NanoBlockFull(d) ? 0 : GantryNanoWant(d))
			: ((tier >= 3) ? 9 : ((tier == 2) ? 4 : 2));
	// A plant whose ground is being raided does not hoist its turret
	// past the draw: the floor sent a nano to the same raided row 104
	// times in one game, every frame killed (watched). Priced like any
	// other want there, it waits for the gun the loss field is buying.
	const bool yard = PlantClass(d) == PC_WATER;
	if (yard && !gantry)
		want = SeaYardFloor(tier, want);   // apex-patch (local) 145: the yard's own minimum
	// apex-patch (local) 247: while the seat's metal spills a T2 plant (a T2 yard too, if its own floor is lower) wants more nanos; the gantry and T1 are unchanged
	if (!gantry && (tier == 2) && SpillNano()) {
		const int spT2 = int(ai.GetTunable("apex_spill_nano_t2", TUNE_SPILL_NANO_T2));
		if (want < spT2)
			want = spT2;
	}
	if (LossNearM(fp, NanoMaxReach()) > 200.f) {
		if (yard)
			++gFloorYardLoss;
		return 0;
	}
	const int have = NanoHaveAt(fp);
	// Stock's own gate on that count is its isAssistRequired -- the bank
	// above a fifth of storage and no energy stall -- and its caretakers
	// stand by minute 2 (0.4 per plant at 4 min, 1.7 at 8, measured
	// 2026-09-22). The income arithmetic that stood here asked 26 m/s for
	// the first turret and 44 for the second, which at 12-15 m/s per
	// player held our first plant nano past minute 8.
	// apex-patch (local) 183: while metal overflows a yard's minimum skips this second gate (the bank is not short)
	// apex-patch (local) 235 D4: a bare plant's floor passes the soft gate (an energy-stall flag or a low metal bank closes it) while metal is not short and no hard stall is on (HardEStall is cached per frame)
	if (!gantry && !aiFactoryMgr.isAssistRequired && !(yard && YrOn() && aiEconomyMgr.isMetalFull)
		&& !((have == 0) && NanoBareOn() && !aiEconomyMgr.isMetalEmpty && !HardEStall())) {
		if (yard)
			++gFloorYardAssist;
		return 0;
	}
	if (yard && (want > have))
		++gFloorYardShort;
	return want - have;
}

// apex-patch (local) 183 (spec docs/superpowers/specs/2026-12-20-apex-yard-ring-design.md): THE YARD'S OWN QUESTION. FactoryNanoShort names
// the one plant with the largest gap, and beside a gantry's 40-250 a yard short by 9 never was; a yard's turret was marked NS_YARD, which
// the nano floor hoist (NS_FLOOR only) did not take. A constructor that can build a floating turret now asks first for the nearest
// own yard it can reach that is short; the want is that yard's turret at its whole drain, marked NS_YARDFLOOR (hoisted as a floor,
// placed as NS_YARD). ACCEPTED: a yard that is still a frame is not asked (FactoryNanoShort sees frames, this does not); sea constructors
// killed on the way are replaced by patches 145 and 180 and the ring stays short meanwhile.
bool YrOn()
{
	return ai.GetTunable("apex_yard_ring", TUNE_YARD_RING) > 0.f;
}

// per def: 0 unknown, 1 builds no floating turret, 2 builds one (what the def can ever build, not what stands available now)
array<int> gYrCan;
bool YrCanFloat(int yrD)
{
	if ((yrD < 1) || (yrD > Catalog::gDefCount))
		return false;
	if (gYrCan.length() <= uint(Catalog::gDefCount))
		gYrCan.resize(uint(Catalog::gDefCount + 1));
	if (gYrCan[uint(yrD)] == 0) {
		gYrCan[uint(yrD)] = 1;
		const array<int>@ yrB = Catalog::BuildsOf(yrD);
		for (uint yrI = 0; yrI < yrB.length(); ++yrI) {
			if (Catalog::gFloater[yrB[yrI]] && IsNanoTurret(yrB[yrI])) {
				gYrCan[uint(yrD)] = 2;
				break;
			}
		}
	}
	return gYrCan[uint(yrD)] == 2;
}

// the turret requests live within reach of a yard: the ones rising (NanoHaveAt counts them with the standing ones)
int YrRising(const AIFloat3& in yrP)
{
	int yrN = 0;
	for (uint yrL = 0; yrL < Requests::gLive.length(); ++yrL) {
		IUnitTask@ yrT = Requests::gLive[yrL];
		if ((yrT is null) || yrT.IsDead() || (yrT.buildDef is null) || (yrT.GetBuildType() != Task::BuildType::NANO))
			continue;
		const AIFloat3 yrLp = yrT.GetBuildPos();
		if (OnMap(yrLp) && (yrP.distance2D(yrLp) < 0.9f * Catalog::gBuildDist[int(yrT.buildDef.id)]))
			++yrN;
	}
	return yrN;
}

// The nearest own yard (not a gantry, which has its own want) this constructor can reach and that is short: its gap, and where.
// 0 when there is none, the switch is off, or the constructor builds no floating turret. FloorGapAt carries the gates (200 metal lost near
// the yard, the engine's assist test) and counts its stats; those counters are put back so the nanowant line reads as before.
int YardRingAsk(CCircuitUnit@ yrU, AIFloat3& out yrAt)
{
	if (!YrOn() || (yrU is null) || (yrU.circuitDef is null) || !YrCanFloat(int(yrU.circuitDef.id)))
		return 0;
	const int yrUd = int(yrU.circuitDef.id);
	const AIFloat3 yrUp = yrU.GetPos(ai.frame);
	const int yrS1 = gFloorYardLoss;
	const int yrS2 = gFloorYardAssist;
	const int yrS3 = gFloorYardShort;
	int yrBest = 0;
	float yrBestD = 0.f;
	for (uint yrI = 0; yrI < Factory::gFacUnits.length(); ++yrI) {
		CCircuitUnit@ yrF = Factory::gFacUnits[yrI];
		if ((yrF is null) || (yrF.circuitDef is null))
			continue;
		const int yrFd = int(yrF.circuitDef.id);
		if ((PlantClass(yrFd) != PC_WATER) || IsGantryDef(yrFd))
			continue;
		const AIFloat3 yrFp = yrF.GetPos(ai.frame);
		if (!OnMap(yrFp))
			continue;
		const float yrDd = yrFp.distance2D(yrUp);
		if ((yrBest > 0) && (yrDd >= yrBestD))
			continue;
		const int yrGap = FloorGapAt(yrFp, yrFd);
		if ((yrGap <= 0) || !ai.CanDefReachAt(Catalog::Def(yrUd), yrUp, yrFp, Catalog::gBuildDist[yrUd]))
			continue;
		yrBest = yrGap;
		yrBestD = yrDd;
		yrAt = yrFp;
	}
	gFloorYardLoss = yrS1;
	gFloorYardAssist = yrS2;
	gFloorYardShort = yrS3;
	return yrBest;
}

// Once a minute, each yard: its ring against its minimum, and the reason it is not growing.
int gYrNextLog = 0;
int gYrNoSiteAt = -999999;   // frame of the last yard want that found no water spot
int gYrNoSite = 0;   // yard wants since the last line whose turret had no water spot in reach
void YardRingLog()
{
	if (!YrOn() || (ai.frame < gYrNextLog))
		return;
	gYrNextLog = ai.frame + 60 * SECOND;
	int yrHands = 0;
	for (uint yrW = 0; yrW < gWorkers.length(); ++yrW) {
		CCircuitUnit@ yrWu = gWorkers[yrW];
		if ((yrWu !is null) && (yrWu.circuitDef !is null) && YrCanFloat(int(yrWu.circuitDef.id)))
			++yrHands;
	}
	for (uint yrI = 0; yrI < Factory::gFacUnits.length(); ++yrI) {
		CCircuitUnit@ yrF = Factory::gFacUnits[yrI];
		if ((yrF is null) || (yrF.circuitDef is null))
			continue;
		const int yrFd = int(yrF.circuitDef.id);
		if ((PlantClass(yrFd) != PC_WATER) || IsGantryDef(yrFd))
			continue;
		const AIFloat3 yrFp = yrF.GetPos(ai.frame);
		if (!OnMap(yrFp))
			continue;
		const int yrTier = PlantTier(yrFd);
		const int yrWant = SeaYardFloor(yrTier, (yrTier >= 3) ? 9 : ((yrTier == 2) ? 4 : 2));
		const int yrHave = NanoHaveAt(yrFp);
		string yrWhy = "ok";
		if (LossNearM(yrFp, NanoMaxReach()) > 200.f)
			yrWhy = "loss";
		else if (!aiFactoryMgr.isAssistRequired && !aiEconomyMgr.isMetalFull)
			yrWhy = "assist";
		else if (yrHave >= yrWant)
			yrWhy = "full";
		else if (yrHands == 0)
			yrWhy = "nohand";
		else if (gYrNoSite > 0)
			yrWhy = "nosite";
		AiLog(Factory::T() + "apex: yard-ring t=" + ai.teamId + " yard=" + int(yrFp.x) + "," + int(yrFp.z)
			+ " def=" + yrF.circuitDef.GetName() + " have=" + yrHave + " want=" + yrWant + " rising=" + YrRising(yrFp)
			+ " hands=" + yrHands + " why=" + yrWhy);
	}
	gYrNoSite = 0;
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
	int floorShort = FactoryNanoShort(floorPos, OpoSlotOf(unit));   // apex-patch (local) 235: the asking hand's own base
	// apex-patch (local) 183: a constructor that can build a floating turret asks for the nearest short yard first, apart from the other plants
	YardRingLog();
	{
		AIFloat3 yrPos;
		const int yrShort = YardRingAsk(unit, yrPos);
		if ((yrShort > 0) && OnMap(yrPos)) {
			floorPos = yrPos;
			floorShort = yrShort;
		}
	}
	// apex-patch (local) 235: the floor's plant has no turret in reach (after the yard ring may have replaced it) and no hard stall is on
	// ACCEPTED: this first turret is ordered on a forecast energy shortfall when no hard stall is on (one turret's drain per bare plant).
	const bool bfFloorBare = NanoBareOn() && (floorShort > 0) && OnMap(floorPos) && (NanoHaveAt(floorPos) == 0) && !HardEStall();
	const float floorNeed = ((floorShort > 0) && OnMap(floorPos)) ? 200.f * (7.f / 80.f) : 0.f;
	if (floorNeed > over)
		over = floorNeed;
	// Energy a new lathe could draw: what the standing work commits, not the
	// momentary pull -- a lull between jobs priced turrets that then ran stalled.
	float nanoSpareE = Eco::EInc() + EMakeInFlight();
	float eDem = 0.f, eFlight = 0.f, eBank = 0.f;
	float spNowDem = 0.f;   // apex-patch (local) 247: the pull now, without the converters, before the held peak
	{
		TrackEPull();
		float dem = Eco::EPull() - ConvUseE();
		spNowDem = dem;
		// apex-patch (local) 247: while the metal bank spills the demand is what is pulled now, not the peak held for minutes
		// ACCEPTED: a build burst then a lull reads high spare, and a nano may be ordered that later runs stalled; with the metal bank full that costs only spilled metal
		if ((dem < gEDemandPk) && !SpillENow())
			dem = gEDemandPk;
		eDem = dem;
		eFlight = EDrainInFlight() + LineDrainE();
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
			+ " sink=" + formatFloat(sinkNeed, "", 0, 1)
			+ " army=" + formatFloat(armyNeed, "", 0, 1) + " delivered=" + formatFloat(gArmyLinesOut, "", 0, 1)
			+ " waste=" + formatFloat(OverflowM(), "", 0, 1)
			+ " idle=" + formatFloat(IdleNanoLatheM(), "", 0, 1)
			+ " fort=" + formatFloat(fortNeed, "", 0, 1)
			+ " lab=" + formatFloat(labNeed, "", 0, 1)			+ " floor=" + floorShort + " bare=" + (bfFloorBare ? 1 : 0)   // apex-patch (local) 235
			+ " yard(short/loss/assist)=" + gFloorYardShort + "/" + gFloorYardLoss
				+ "/" + gFloorYardAssist
			+ " over=" + formatFloat(over, "", 0, 1)
			+ " mfree=" + formatFloat(MetalFreeRate(), "", 0, 1) + " metalCut=" + gNanoMetalCut
			+ " eSpare=" + int(nanoSpareE) + "(inc " + int(Eco::EInc()) + " dem " + int(eDem)
				+ " flight " + int(eFlight) + " bank " + int(eBank) + ")" + " eDens=" + formatFloat(LineEnergyDensity(), "", 0, 2)
			+ " bank=" + int(Eco::MCur()) + "/" + int(Eco::MStor())
			+ (SpillSwitch() ? (" pk=" + int(gEDemandPk) + " now=" + int(spNowDem) + " cvSrc=" + SpillCvSrc()
				+ " spill=" + (SpillOn() ? 1 : 0) + " pick=" + gSpPick) : ""));   // apex-patch (local) 247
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
	const bool sbSea = IsNavyDef(uid) || Catalog::gAmphib[uid];   // apex-patch (local) 145
	const bool yrFloor = (src == NS_FLOOR) && yardSite && YrOn();   // apex-patch (local) 183: the floor stands at a yard
	// A floating turret serves the yard, whichever line is neediest overall.
	const AIFloat3 yardAt = yardSite ? site : NearestYard(unit.GetPos(ai.frame));
	const float nanoFreeM = MetalFreeRate();
	bool bfWantBare = false;   // apex-patch (local) 235: the chosen want is a bare plant's first turret
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gSub[d])
			continue;
		AIFloat3 dSite = site;
		if (Catalog::gFloater[d] || yardSite) {
			if (!OnMap(yardAt))
				continue;
			if (!sbSea && YardFloatingOnly(yardAt)) {   // apex-patch (local) 145: a land builder stops retrying the shore
				++gYardLandSkip;
				continue;
			}
			dSite = WetNanoSite(d, yardAt);
			if (!OnMap(dSite) && yrFloor && Catalog::gFloater[d])
			{
				++gYrNoSite;   // apex-patch (local) 183: the log's nosite
				gYrNoSiteAt = ai.frame;   // and SbRingMet's: a yard with no water spot left counts as met at 9
			}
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
		// apex-patch (local) 183: a yard's minimum bids the turret's whole drain, as a plant's does: no cut of the
		// energy or metal feed or of the idle turrets may price it out of the hoist
		if (yrFloor)
			gainN = Catalog::gBuildPower[d] * (7.f / 80.f);
		// apex-patch (local) 235: the first turret at a bare plant bids its whole drain too (no energy forecast, metal feed or idle cut), unless 183's yard rule already did
		const bool bfBareNow = bfFloorBare && (src == NS_FLOOR) && !yrFloor;
		if (bfBareNow)
			gainN = Catalog::gBuildPower[d] * (7.f / 80.f);
		Want c;
		ValueOf(d, gainN, WalkSecTo(unit, dSite),
				Catalog::gBuildPower[uid], c);
		if (c.value > w.value) {
			w = c;
			bfWantBare = bfBareNow;   // apex-patch (local) 235
			w.kind = WK_NANO;
			@w.def = Catalog::Def(d);
			w.pos = dSite;
			w.spotId = yrFloor ? NS_YARDFLOOR : ((yardSite || Catalog::gFloater[d]) ? NS_YARD : src);   // apex-patch (local) 183
		}
	}
	// THE PLANT RULE ON THE NANO (his 10-20 ruling: a hand whose best buy cannot earn back its cost within the payback
	// horizon helps a build instead). His 10-28 T1-only game: one seat stood 631 turrets at minute 35, 383 idle,
	// bought at gain 0.06-0.26 m/s "over nothing" -- hours to repay -- and his game lagged.
	// apex-patch (local) 183: not a yard's minimum, which is owed whatever it pays back
	if ((w.def !is null) && (w.spotId != NS_YARDFLOOR) && !bfWantBare && (ai.GetTunable("apex_nano_payback", TUNE_NANO_PAYBACK) > 0.f)) {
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

// apex-patch (local) 252 (spec docs/superpowers/specs/2026-12-22-apex-nano-hands-design.md): A SEAT NEVER LOSES THE MEANS TO BUILD NANOS.
// A T2 hand lists no construction turret with the extra-units option off, so a seat that loses its plants and its T1 hands cannot rebuild
// one (live game 2026-12-22, seat t7: 50 nanos lost, 6,400 metal banked, the lone T2 hand building converters). Two switches:
// apex_plant_first (1): a seat that had a plant and has none that makes a hand able to build a turret, and none in flight, hoists the
// plant want that makes one above every other hoist (decide.as, after the last one). apex_nano_hands_min (2): each seat keeps that many
// mobile non-commander units whose build list holds a turret def; below it a standing plant orders one (production.as, beside 180's floor).
// Prefix Nhd. Both switches 0 = today's path exactly.
// ACCEPTED: the commander is neither counted nor sent (kept out of risky jobs, may be the D-gun); a seat with no hand but the commander keeps today's path.
// ACCEPTED: a seat with no hand at all (the commander aside) orders nothing; the gadget may share units.
// ACCEPTED: a T2 lab alone standing makes no hand without a turret in its list, so a seat with only that lab gets its T1 lab rebuilt first (a T2 lab listing a consul counts as a plant).
// ACCEPTED: a seat that never had a plant (the opening) is not "plant first": the opening net owns that order. Nor is a seat that has not gone T2 given the hands floor.
bool NhdPlantFirstOn()
{
	return ai.GetTunable("apex_plant_first", TUNE_PLANT_FIRST) > 0.f;
}
int NhdMin()
{
	return int(ai.GetTunable("apex_nano_hands_min", TUNE_NANO_HANDS_MIN));
}

// the nano def test of the loop in ProposeNano, minus the per-hand LatheObsoleteFor
bool NhdNanoDef(int d)
{
	return Catalog::ValidId(d) && Catalog::gAvailable[d] && !Catalog::gMobile[d] && !Catalog::gSub[d] && !Catalog::gFloater[d]   // the land floor: a floating turret is no way to rebuild the land nanos
		&& (Catalog::gBuildPower[d] > 0.f) && (Catalog::gBuildsList[d].length() == 0);
}

array<int> gNhdHandMemo;    // per def: -1 unknown, 0 no, 1 a mobile non-commander builder whose build list holds a turret def
array<int> gNhdMakesMemo;   // per def: -1 unknown, 0 no, 1 a plant whose build list holds such a hand
array<int> gNhdPickMemo;    // per plant def: -2 unknown, -1 none, else its cheapest such hand
array<int> gNhdCapDefs;     // every def that is such a hand, for the counts
void NhdMemoReady()
{
	const uint n = uint(Catalog::gDefCount + 1);
	if ((gNhdHandMemo.length() == n) || (Catalog::gDefCount <= 0))
		return;
	gNhdHandMemo.resize(n);
	gNhdMakesMemo.resize(n);
	gNhdPickMemo.resize(n);
	for (uint i = 0; i < n; ++i) {
		gNhdHandMemo[i] = -1;
		gNhdMakesMemo[i] = -1;
		gNhdPickMemo[i] = -2;
	}
	gNhdCapDefs.resize(0);
}
bool NhdHandDef(int h)
{
	NhdMemoReady();
	if (!Catalog::ValidId(h) || (gNhdHandMemo.length() == 0))
		return false;
	if (gNhdHandMemo[h] < 0) {
		bool yes = Catalog::gAvailable[h] && Catalog::gMobile[h] && Catalog::gBuilder[h] && (Catalog::gCostM[h] > 1.f)
			&& !Catalog::Def(h).IsRoleAny(Unit::Role::COMM.mask);
		if (yes) {
			yes = false;
			const array<int>@ nb = Catalog::gBuildsList[h];
			for (uint q = 0; (q < nb.length()) && !yes; ++q)
				yes = NhdNanoDef(nb[q]);
		}
		gNhdHandMemo[h] = yes ? 1 : 0;
		if (yes)
			gNhdCapDefs.insertLast(h);
	}
	return gNhdHandMemo[h] == 1;
}
// every def decided once, so the counts see them all
void NhdCapAll()
{
	NhdMemoReady();
	if ((gNhdHandMemo.length() == 0) || (gNhdHandMemo[0] == 7))
		return;
	for (int h = 1; h <= Catalog::gDefCount; ++h)
		NhdHandDef(h);
	gNhdHandMemo[0] = 7;   // slot 0 is no def: the "all decided" mark
}
// this plant lists a hand able to build a construction turret
bool NhdPlantMakes(int p)
{
	NhdMemoReady();
	if (!Catalog::ValidId(p) || (gNhdMakesMemo.length() == 0))
		return false;
	if (gNhdMakesMemo[p] < 0) {
		bool yes = !Catalog::gMobile[p] && !Catalog::gSub[p] && (Catalog::gBuildsList[p].length() > 0);
		if (yes) {
			yes = false;
			const array<int>@ pb = Catalog::gBuildsList[p];
			for (uint q = 0; (q < pb.length()) && !yes; ++q)
				yes = NhdHandDef(pb[q]);
		}
		gNhdMakesMemo[p] = yes ? 1 : 0;
	}
	return gNhdMakesMemo[p] == 1;
}
// the cheapest such hand this plant lists: a T2 lab's own consul or fast constructor where it has one, else a T1 lab's constructor
int NhdPickOf(int p)
{
	NhdMemoReady();
	if (!Catalog::ValidId(p) || (gNhdPickMemo.length() == 0))
		return -1;
	if (gNhdPickMemo[p] == -2) {
		int best = -1;
		const array<int>@ pb = Catalog::gBuildsList[p];
		for (uint q = 0; q < pb.length(); ++q) {
			// what production.as's candidate loop drops before the 252 block is no pick: a rezzer, an armed builder, an amphibious one with no water
			const int ph = pb[q];
			if (NhdHandDef(ph) && !Catalog::gRezzer[ph] && (Catalog::gSurfT[ph] + Catalog::gAirT[ph] <= 0.01f)
				&& !(Catalog::gAmphib[ph] && !Catalog::gFlyer[ph] && !MapHasWater()) && ((best < 0) || (Catalog::gCostM[pb[q]] < Catalog::gCostM[best])))
				best = pb[q];
		}
		gNhdPickMemo[p] = best;
	}
	return gNhdPickMemo[p];
}

// ---- Part 1: plant first ----
bool gNhdHadPlant = false;   // this seat has had a plant that makes such a hand
int gNhdNoAt = -1000;
bool gNhdNo = false;
int gNhdOrphanDef = -1;      // an orphaned frame or idle order of such a plant: its def is the one to take up again
int gNhdHoistAt = -1000000;   // the frame a plant-first want was last handed out
bool NhdNoPlant()
{
	if (ai.frame - gNhdHoistAt < 5 * SECOND)
		return false;   // one just handed out: its order is not in the ledger yet, and a second hand must not found a second plant
	if (ai.frame - gNhdNoAt < 2 * SECOND)
		return gNhdNo;
	gNhdNoAt = ai.frame;
	gNhdNo = false;
	gNhdOrphanDef = -1;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || !NhdPlantMakes(int(f.circuitDef.id)))
			continue;
		gNhdHadPlant = true;   // a gantry alone does not make one: NhdPlantMakes is false for it
		return false;
	}
	if (!gNhdHadPlant)
		return false;
	// in flight as AnyPlantInFlight reads it: not finished, not an order nobody walks to, not a crewless orphan frame
	for (uint ci = 0; ci < ComLen(); ++ci) {
		if ((gComState[ci] == CS_FINISHED) || !NhdPlantMakes(gComDef[ci]))
			continue;
		if ((gComState[ci] == CS_ORDERED) && (gComTask[ci] !is null) && (Requests::Workers(gComTask[ci]) == 0)) {
			gNhdOrphanDef = gComDef[ci];
			continue;
		}
		if (ComIsOrphan(ci)) {
			gNhdOrphanDef = gComDef[ci];
			continue;
		}
		return false;
	}
	gNhdNo = true;
	return true;
}
string gNhdPfKey = "";
int gNhdPfAt = 0;
void NhdPfLog(const string &in why, const string &in def, CCircuitUnit@ unit)
{
	const string key = why + ":" + def;
	if ((key == gNhdPfKey) && (ai.frame < gNhdPfAt))
		return;
	gNhdPfKey = key;
	gNhdPfAt = ai.frame + 60 * SECOND;
	AiLog(Factory::T() + "apex: plant-first t=" + ai.teamId + " def=" + def + " why=" + why + " by=" + unit.circuitDef.GetName() + " #" + unit.id);
}
// The plant want to hoist for this hand, or null: why in the log says which gate held it.
Want@ NhdPlantFirstWant(CCircuitUnit@ unit)
{
	if (!NhdPlantFirstOn() || unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || !NhdNoPlant())
		return null;
	const int uid = int(unit.circuitDef.id);
	const array<int>@ builds = Catalog::BuildsOf(uid);
	int best = -1;
	float bestK = 0.f;
	bool backoff = false;
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gSub[d] || Catalog::gFloater[d] || !NhdPlantMakes(d))
			continue;   // a yard needs a wet site: left to today's path
		// AbortBackoff is false for a plant: the abort streak itself (events.as), three fast aborts within 120 s
		if ((d < int(Builder::gAbortStreak.length())) && (Builder::gAbortStreak[d] >= 3) && (ai.frame < Builder::gAbortAt[d] + 120 * SECOND)) {
			backoff = true;
			continue;
		}
		// an orphan of such a plant first (the ask folds onto it), then a T1 land lab, cheapest, then any plant
		float k = Catalog::gCostM[d];
		if ((PlantClass(d) != PC_LAND) || (PlantTier(d) > 1))
			k += 1000000.f;
		if (d == gNhdOrphanDef)
			k -= 2000000.f;
		if ((best < 0) || (k < bestK)) {
			best = d;
			bestK = k;
		}
	}
	if (best < 0) {
		NhdPfLog(backoff ? "backoff" : "nodef", "-", unit);
		return null;
	}
	CCircuitDef@ pd = Catalog::Def(best);
	const AIFloat3 ask = InteriorSite(EcoSiteFor(unit), Catalog::Def(uid));
	AIFloat3 at = LatheSite(pd, Catalog::Def(uid), ask);
	if (!OnMap(at))
		at = ask;
	if (!OnMap(at)) {
		NhdPfLog("nosite", pd.GetName(), unit);
		return null;
	}
	if (Builder::InEnemyReach(at)) {
		NhdPfLog("reach", pd.GetName(), unit);
		return null;
	}
	Want@ w = Want();
	w.kind = WK_PLANT;
	@w.def = pd;
	w.pos = at;
	ValueOf(best, 1.f, WalkSecTo(unit, at), Catalog::gBuildPower[uid], w);
	if (w.value < 0.0001f)
		w.value = 0.0001f;   // priced at nothing it is skipped as a zero want (decide.as), and this one is owed
	NhdPfLog("hoist", pd.GetName(), unit);
	gNhdHoistAt = ai.frame;
	return w;
}

// ---- Part 2: keep nano-capable hands ----
int gNhdHaveAt = -1000, gNhdHave = 0, gNhdPend = 0;
int gNhdOrderAt = -1000000;
void NhdCount()
{
	if (ai.frame - gNhdHaveAt < 2 * SECOND)
		return;
	gNhdHaveAt = ai.frame;
	NhdCapAll();
	gNhdHave = 0;
	gNhdPend = 0;
	for (uint i = 0; i < gNhdCapDefs.length(); ++i) {
		const int h = gNhdCapDefs[i];
		if (uint(h) < gOwnCount.length())
			gNhdHave += gOwnCount[uint(h)];
		gNhdPend += Brain::PendAnyOf(h);
	}
}
string gNhdNhKey = "";
int gNhdNhAt = 0;
void NhdHandsLog(const string &in why, const string &in plant, const string &in def)
{
	const string key = "" + gNhdHave + "/" + NhdMin() + ":" + why + ":" + plant + ":" + def;
	if ((key == gNhdNhKey) || (ai.frame < gNhdNhAt))
		return;
	gNhdNhKey = key;
	gNhdNhAt = ai.frame + 5 * SECOND;
	AiLog(Factory::T() + "apex: nano-hands t=" + ai.teamId + " have=" + gNhdHave + " want=" + NhdMin() + " plant=" + plant + " def=" + def + " why=" + why);
}
// This plant's hand d is the one the nano-hands floor orders now (the gates of 180's floor follow at the call).
bool NhdMinWants(int d, CCircuitUnit@ fac)
{
	const int want = NhdMin();
	if ((want <= 0) || !NhdHandDef(d) || (d != NhdPickOf(int(fac.circuitDef.id))))
		return false;
	if (!Factory::gHaveT2)
		return false;   // the opening and the T1 game are 180's: its count is T1 hands, which all list a turret
	if (!Catalog::gFlyer[d] && EcoSeatStrict())
		return false;   // as 180: the economy seat keeps its air constructors only
	NhdCount();
	if (gNhdHave >= want)
		return false;
	const string pn = fac.circuitDef.GetName();
	const string dn = Catalog::Def(d).GetName();
	if ((Eco::MStor() > 0.f) && (Eco::MCur() < 0.05f * Eco::MStor())) {
		NhdHandsLog("bank", pn, dn);
		return false;
	}
	// one order at a time: until it finishes, or 60 s
	if ((ai.frame - gNhdOrderAt < 5 * SECOND) || ((gNhdPend > 0) && (ai.frame - gNhdOrderAt < 60 * SECOND))) {
		NhdHandsLog("pending", pn, dn);
		return false;
	}
	return true;
}
void NhdNoteOrder(int d, CCircuitUnit@ fac)
{
	gNhdOrderAt = ai.frame;
	++gNhdPend;
	NhdHandsLog("order", fac.circuitDef.GetName(), Catalog::Def(d).GetName());
}


}  // namespace Market
