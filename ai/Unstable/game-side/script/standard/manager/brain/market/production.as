namespace Market {

// The TEST turtle (apex_test_turtle; todo/break-the-front.md): its plants make constructors and nothing that fights.
bool TestTurtleSkips(const CCircuitDef@ o)
{
	return (ai.GetTunable("apex_test_turtle", 0.f) > 0.f) && (Catalog::BuildsOf(int(o.id)).length() == 0);
}

// apex: flowe-stat each minute: the picks the free-metal E bill held and passed, by def.
array<int> gFlowEHeldDef;
array<int> gFlowEHeldN;
int gFlowEPass = 0;
int gFlowELogAt = 0;

void FlowENote(int d, bool held)
{
	if (held) {
		const int i = gFlowEHeldDef.find(d);
		if (i < 0) {
			gFlowEHeldDef.insertLast(d);
			gFlowEHeldN.insertLast(1);
		} else {
			gFlowEHeldN[i]++;
		}
	} else {
		++gFlowEPass;
	}
	if (ai.frame < gFlowELogAt)
		return;
	gFlowELogAt = ai.frame + 60 * SECOND;
	string s = "";
	for (uint i = 0; i < gFlowEHeldDef.length(); ++i)
		s += " " + Catalog::Def(gFlowEHeldDef[i]).GetName() + ":" + gFlowEHeldN[i];
	AiLog(Factory::T() + "apex: flowe-stat t=" + ai.teamId + " pass=" + gFlowEPass + " held=" + s);
	gFlowEHeldDef.resize(0);
	gFlowEHeldN.resize(0);
	gFlowEPass = 0;
}

// Spilling metal makes the metal free, not the energy: the order still pays its E bill.
bool FlowEHeld(CCircuitUnit@ fac, int d, float gain, float v, float &out vE)
{
	vE = v;
	if ((FreeMetalFlow() <= 0.5f) || (gWantEmaV <= 0.f) || (Catalog::gCostE[d] <= 0.f)
		|| (ai.GetTunable("apex_flow_e_bill", TUNE_FLOW_E_BILL) <= 0.f))
		return false;
	const float bp = Catalog::gBuildPower[int(fac.circuitDef.id)];
	const float bSec = (bp > 0.f) ? (Catalog::gBuildTime[d] / bp) : 30.f;
	const float eBill = Catalog::gCostE[d] * EPriceCostAt(bSec, Catalog::gCostE[d]);
	if (eBill > 0.f)
		vE = gain / eBill;
	const bool held = vE < gWantEmaV * ai.GetTunable("apex_line_floor", TUNE_LINE_FLOOR);
	FlowENote(d, held);
	return held;
}

// The scout's own gain, which falls with every one pending: the redraw reads it again.
float LookGainNow(int d, float fillS, bool ebOn)
{
	const float gainLk = Air::LookGainFor(d, fillS);
	const float gainW = ebOn ? EarlyBallScoutGain(d, fillS) : Air::WatchGainFor(d, fillS);
	const float gainTrip = Military::LookBuyGain(d, fillS);
	float g = (gainLk > gainW) ? gainLk : gainW;
	return (gainTrip > g) ? gainTrip : g;
}

// The best power-per-metal a factory can field, tier fades included -- the
// line's quality against the enemy it faces. 10 s memo per factory def.
array<float> gFacPPC;
array<int>   gFacPPCAt;
array<int>   gFacPPCDef;
// The same without units that cannot hit the ground (AirOnlyAA): anti-air output is scored on the ground ruler, so it
// is not comparable line quality between plants.
array<float> gFacPPCSurf;
array<int>   gFacPPCSurfDef;
array<int>   gFacPPCLogAt;
string gYieldLog = "";
float FacBestPPC(int facDef)
{
	if (int(gFacPPC.length()) <= Catalog::gDefCount) {
		gFacPPC.resize(uint(Catalog::gDefCount + 1));
		gFacPPCAt.resize(uint(Catalog::gDefCount + 1));
		gFacPPCDef.resize(uint(Catalog::gDefCount + 1));
		gFacPPCSurf.resize(uint(Catalog::gDefCount + 1));
		gFacPPCSurfDef.resize(uint(Catalog::gDefCount + 1));
		for (uint i = 0; i < gFacPPCAt.length(); ++i)
			gFacPPCAt[i] = -999999;
	}
	if (ai.frame - gFacPPCAt[facDef] < 10 * SECOND)
		return gFacPPC[facDef];
	gFacPPCAt[facDef] = ai.frame;
	float best, bestS;
	int bd, bdS;
	FacPPCScan(facDef, best, bd, bestS, bdS);
	gFacPPC[facDef] = best;
	gFacPPCDef[facDef] = bd;
	gFacPPCSurf[facDef] = bestS;
	gFacPPCSurfDef[facDef] = bdS;
	FacPPCLog(facDef);
	return best;
}

void FacPPCScan(int facDef, float& out best, int& out bd, float& out bestS, int& out bdS)
{
	best = 0.f;
	bestS = 0.f;
	bd = -1;
	bdS = -1;
	const array<int>@ pl = Catalog::BuildsOf(facDef);
	for (uint i = 0; i < pl.length(); ++i) {
		const int d = pl[i];
		if (!Catalog::gAvailable[d] || !Catalog::gMobile[d] || Catalog::gBuilder[d]
			|| (Catalog::gPower[d] <= 1.f) || Catalog::gKamikaze[d])
			continue;
		const float v = UnitPPC(d);
		if (v > best) {
			best = v;
			bd = d;
		}
		if ((v > bestS) && !AirOnlyAA(d)) {
			bestS = v;
			bdS = d;
		}
	}
}

float FacBestPPCSurf(int facDef)
{
	FacBestPPC(facDef);
	return gFacPPCSurf[facDef];
}

// The value the better-lines yield compares plants on: under apex_air_yield, land and air plants on their
// ground-hitting units; a water plant keeps the old number (its budget is NavyShare's).
float YieldPPC(int facDef, bool yieldAll)
{
	if (yieldAll && (PlantClass(facDef) != PC_WATER))
		return FacBestPPCSurf(facDef);
	return FacBestPPC(facDef);
}

bool PlantYieldAll()
{
	return ai.GetTunable("apex_air_yield", TUNE_AIR_YIELD) > 0.f;
}

// At most once a minute per plant def, from the memo's own recompute: no extra pricing calls, so nothing moves.
void FacPPCLog(int facDef)
{
	if (int(gFacPPCLogAt.length()) <= Catalog::gDefCount) {
		gFacPPCLogAt.resize(uint(Catalog::gDefCount + 1));
		for (uint i = 0; i < gFacPPCLogAt.length(); ++i)
			gFacPPCLogAt[i] = -999999;
	}
	if (ai.frame < gFacPPCLogAt[facDef] + 60 * SECOND)
		return;
	gFacPPCLogAt[facDef] = ai.frame;
	const int b = gFacPPCDef[facDef];
	const int bs = gFacPPCSurfDef[facDef];
	AiLog(Factory::T() + "apex: fac-ppc t=" + ai.teamId + " fac=" + Catalog::Def(facDef).GetName()
		+ " best=" + ((b > 0) ? Catalog::Def(b).GetName() : "-") + " ppc=" + formatFloat(gFacPPC[facDef], "", 0, 4)
		+ " bestSurf=" + ((bs > 0) ? Catalog::Def(bs).GetName() : "-")
		+ " ppcSurf=" + formatFloat(gFacPPCSurf[facDef], "", 0, 4));
}

// Metal per second a factory turns into its best unit: its own build power
// plus the lathe on it, over that unit's build effort per metal.
float FacMetalRate(CCircuitUnit@ f)
{
	const int fd = int(f.circuitDef.id);
	FacBestPPC(fd);
	const int bd = gFacPPCDef[fd];
	if ((bd < 0) || (Catalog::gBuildTime[bd] <= 1.f))
		return 0.f;
	const float bp = Catalog::gBuildPower[fd] + RingBPAt(f.GetPos(ai.frame));
	return bp * Catalog::gCostM[bd] / Catalog::gBuildTime[bd];
}

//------------------------------------------------------------------------------
// apex-patch (local) 181 (spec docs/superpowers/specs/2026-12-20-apex-t3-share-design.md): THREE QUARTERS OF THE LAND ARMY IS T3
// once a gantry stands (user 2026-12-20: "once t3 is on the field it needs to make up the largest majority of land army"; "75% T3
// until we start overflowing resources, then there is no limit"). Measured in army metal DELIVERED, Brain::LineOutMps: a unit
// counts when it FINISHES (NoteProduced), never half-built, and fades with the fill window (e-fold apex_army_fill_s, 180 s).
//------------------------------------------------------------------------------
int gT3sxFrame = -1;        // the frame the state below was taken
bool gT3sxOvf = false;      // metal overflow latch: starts at OverflowLegacyM() > 0, ends when the bank is under half
bool gT3sxHold = false;     // the lower land labs take no army unit
bool gT3sxHad = false;      // a finished gantry of ours was standing at the last read
int gT3sxFinAt = -999999;   // the frame the first gantry finished
int gT3sxOutAt = -999999;   // the last frame the gantries delivered a unit (or finished)
float gT3sxPrevG = 0.f;     // the gantries' delivered metal at the last read
int gT3sxPrevAt = 0;
float gT3sxL0 = 0.f;        // fix 181: the lower labs' delivered metal when the first gantry finished (only spending after it counts)
int gT3sxL0At = 0;
float gT3sxIvl = 0.f;       // fix 181: seconds between the gantries' last two outputs
int gT3sxLogAt = 0;

void T3sxRefresh()
{
	if (gT3sxFrame == ai.frame)
		return;
	gT3sxFrame = ai.frame;
	gT3sxHold = false;
	const float t3sxShare = ai.GetTunable("apex_t3_share", TUNE_T3_SHARE);
	if (t3sxShare <= 0.f) {
		gT3sxOvf = false;
		gT3sxHad = false;
		return;
	}
	const float t3sxSt = Eco::MStor();
	if (OverflowLegacyM() > 0.f)
		gT3sxOvf = true;
	else if ((t3sxSt > 1.f) && (Eco::MCur() < 0.5f * t3sxSt))
		gT3sxOvf = false;
	const float t3sxTau = Brain::LineOutTauS();
	int t3sxGantN = 0;
	float t3sxG = 0.f;
	float t3sxL = 0.f;
	for (uint t3sxI = 0; t3sxI < Factory::gFacUnits.length(); ++t3sxI) {
		CCircuitUnit@ t3sxF = Factory::gFacUnits[t3sxI];
		if ((t3sxF is null) || (t3sxF.circuitDef is null))
			continue;
		const int t3sxD = int(t3sxF.circuitDef.id);
		if (!Catalog::ValidId(t3sxD) || Catalog::gMobile[t3sxD] || (Catalog::gBuildsList[t3sxD].length() == 0)
			|| AirPlant(t3sxD) || (PlantClass(t3sxD) != PC_LAND))
			continue;
		const float t3sxM = Brain::LineOutMps(t3sxF.id) * t3sxTau;
		if (IsGantryDef(t3sxD)) {
			++t3sxGantN;
			t3sxG += t3sxM;
		} else if (PlantTier(t3sxD) < 3) {
			t3sxL += t3sxM;
		}
	}
	if (t3sxGantN <= 0) {
		gT3sxHad = false;   // a lost gantry ends the share at once; the next first one has its grace again
		return;
	}
	if (!gT3sxHad) {
		gT3sxHad = true;
		gT3sxFinAt = ai.frame;
		gT3sxOutAt = ai.frame;
		gT3sxPrevG = t3sxG;
		gT3sxPrevAt = ai.frame;
		gT3sxL0 = t3sxL;   // fix 181
		gT3sxL0At = ai.frame;
		gT3sxIvl = 0.f;
	}
	// a unit finished since the last read: more delivered than the last read left after its fade
	const float t3sxDt = float(ai.frame - gT3sxPrevAt) / float(SECOND);
	const float t3sxExp = gT3sxPrevG * ((t3sxDt > 0.f) ? pow(2.718282f, -t3sxDt / t3sxTau) : 1.f);
	if (t3sxG > t3sxExp + 1.f) {
		gT3sxIvl = float(ai.frame - gT3sxOutAt) / float(SECOND);   // fix 181: the gap between outputs sets how long a silence is a stall
		gT3sxOutAt = ai.frame;
	}
	gT3sxPrevG = t3sxG;
	gT3sxPrevAt = ai.frame;
	const float t3sxStallS = (gT3sxIvl * 1.5f > 60.f) ? (gT3sxIvl * 1.5f) : 60.f;   // fix 181: max(60 s, 1.5 x the last interval)
	const bool t3sxStalled = float(ai.frame - gT3sxOutAt) > t3sxStallS * float(SECOND);   // D4
	// fix 181: the lower labs' earlier delivery fades out of the count, so only spending after the finish is held against the share
	float t3sxLeff = t3sxL - gT3sxL0 * pow(2.718282f, -float(ai.frame - gT3sxL0At) / float(SECOND) / t3sxTau);
	if (t3sxLeff < 0.f)
		t3sxLeff = 0.f;
	const float t3sxRatio = (t3sxShare >= 1.f) ? 0.f : ((1.f - t3sxShare) / t3sxShare);
	const float t3sxGrace = 2000.f * pow(0.5f, float(ai.frame - gT3sxFinAt) / float(300 * SECOND));
	const bool t3sxOverPlain = t3sxLeff >= t3sxRatio * t3sxG;
	const bool t3sxOver = t3sxLeff >= t3sxRatio * t3sxG + t3sxGrace;
	string t3sxWhy = "share";
	if (gT3sxOvf) {
		t3sxWhy = "overflow";
	} else if (t3sxStalled) {
		t3sxWhy = "stalled";
	} else if (t3sxOver) {
		gT3sxHold = true;
	} else if (t3sxOverPlain) {
		t3sxWhy = "grace";
	}
	if (ai.frame >= gT3sxLogAt) {
		gT3sxLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: t3share t=" + ai.teamId + " gant=" + int(t3sxG) + " low=" + int(t3sxLeff)
			+ " share=" + int(((t3sxLeff + t3sxG) > 1.f) ? (100.f * t3sxLeff / (t3sxLeff + t3sxG)) : 0.f)
			+ " hold=" + (gT3sxHold ? 1 : 0) + " why=" + t3sxWhy);
	}
}

// metal overflows (D3): no share, and every plant has army to build
bool T3sxOverflow()
{
	T3sxRefresh();
	return gT3sxOvf && gT3sxHad;   // fix 181: no finished gantry, as before
}

// this lower land lab takes no army unit now
bool T3sxHolds(int t3sxFd)
{
	T3sxRefresh();
	if (!gT3sxHold || !Catalog::ValidId(t3sxFd) || Catalog::gMobile[t3sxFd])
		return false;
	return !AirPlant(t3sxFd) && (PlantClass(t3sxFd) == PC_LAND) && (PlantTier(t3sxFd) < 3);
}

//------------------------------------------------------------------------------
// The production market's first Want: one constructor at a time while open
// expansion ground remains. Serialized by the sent-ledger, never by a count.
//------------------------------------------------------------------------------

// A "T2 con" in play terms: a constructor whose build list reaches the best
// extractor the game offers. Tracks the CEILING rather than a tier name, so
// it moves with the game rather than with a hardcoded def.
// Memoised on the ceiling itself: the answer is a function of BestExtract()
// and the static build tree, and prod.cands asks it once per owned def per
// CANDIDATE def. BestExtract latches once positive (it never caches a zero),
// so the table is rebuilt at most once.
array<int> gRcAns;
float gRcCeil = -1.f;
bool ReachesCeiling(int defId)
{
	const float ceilM = BestExtract();
	if (ceilM <= 0.f)
		return false;
	if (gRcCeil != ceilM) {
		gRcCeil = ceilM;
		gRcAns.resize(0);
		gRcAns.resize(Catalog::gDefCount + 1);
		for (uint k = 0; k < gRcAns.length(); ++k)
			gRcAns[k] = -1;
	}
	const bool memo = (defId >= 0) && (defId < int(gRcAns.length()));
	if (memo && (gRcAns[defId] >= 0))
		return gRcAns[defId] > 0;
	bool hit = false;
	const array<int>@ b = Catalog::gBuildsList[defId];
	for (uint q = 0; q < b.length(); ++q) {
		if (Catalog::gExtractsM[b[q]] >= ceilM) {
			hit = true;
			break;
		}
	}
	if (memo)
		gRcAns[defId] = hit ? 1 : 0;
	return hit;
}

// THE COMMANDER IS NOT A CONSTRUCTOR FOR THIS PURPOSE. It is mobile, it is a
// builder, and it reaches the ceiling (it builds the T1 extractor), so it
// satisfied the floor on its own from frame zero: want = 1 + inc/25 is 1.4 at
// 10 metal/s, have = 1, so need came out 0 and the line ordered NOTHING until
// income passed 25 (apexearth, watched: "we aren't making early game
// constructors. We should have 2 or 3 constructors within the first 5
// minutes"). It also has its own job -- the opening, and it cannot be replaced
// if it dies working -- so counting it as one of the crew both hides the
// shortfall and puts it in the crowd.
// Once per frame per ownership change, not once per candidate def: prod.cands
// calls this inside its candidate loop, and the walk carries a Catalog::Def
// engine call for every one of the 949 slots.
const int ECO_SEAT_T2_LAND_CONS = 4;
// The strict seat keeps the advanced hands its upgrades can use (his 10-15: four T2 cons and 97 T1 walkers).
int EcoSeatT2LandCons()
{
	if (!EcoSeatStrict())
		return ECO_SEAT_T2_LAND_CONS;
	const int up = UpgradeHandsWant() + int(TeamTechOwed() + 0.5f);
	return (up > ECO_SEAT_T2_LAND_CONS) ? up : ECO_SEAT_T2_LAND_CONS;
}
int gCcoFrame = -30000;
int gCcoOwn = -1;
int gCcoVal = 0;
int CeilingConsOwned()
{
	if ((gCcoFrame == ai.frame) && (gCcoOwn == gOwnStamp))
		return gCcoVal;
	gCcoFrame = ai.frame;
	gCcoOwn = gOwnStamp;
	// ONE COUNT (11-25): walking and flying hands alike. Counting only flyers once a plant offered them let the air
	// plant refill the whole floor while the ground hands stood (Mac, Carrot 4v4: 84 of 90 T1 air cons). Which kind a
	// new hand is, is HandBest's.
	int n = 0;
	const array<int>@ _own18 = OwnedDefs();
	for (uint _oi18 = 0; _oi18 < _own18.length(); ++_oi18) {
		const uint c = uint(_own18[_oi18]);
		if ((gOwnCount[c] <= 0) || !Catalog::gMobile[int(c)]
			|| !Catalog::gBuilder[int(c)]
			|| Catalog::Def(int(c)).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		if (ReachesCeiling(int(c)))
			n += gOwnCount[c];
	}
	gCcoVal = n;
	return n;
}

// Every ceiling con standing, walking or flying -- what an ally reads as "has T2 hands".
int CeilingConsAny()
{
	int n = 0;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int c = own[i];
		if ((gOwnCount[uint(c)] > 0) && Catalog::gMobile[c] && Catalog::gBuilder[c]
			&& ReachesCeiling(c) && !Catalog::Def(c).IsRoleAny(Unit::Role::COMM.mask))
			n += gOwnCount[uint(c)];
	}
	return n;
}

//------------------------------------------------------------------------------
// apex-patch (local) 151 (spec docs/superpowers/specs/2026-12-19-apex-faction-kit-design.md): A FULL FACTION KIT ON EVERY SEAT
// (user 2026-12-19: "make sure the bots share cons with each other so they each have all factions available for them to build.
// this way when their second T2 or T3 buildings are popping up they can be of a different faction"). The faction of a def is
// its name prefix; a seat's own faction is its commander's.
//------------------------------------------------------------------------------
bool KitOn()
{
	return ai.GetTunable("apex_kit", TUNE_KIT) > 0.f;
}

// 1 arm, 2 cortex, 4 legion, 0 anything else
int KitFacOf(int kfD)
{
	if (!Catalog::ValidId(kfD))
		return 0;
	const string kfN = Catalog::Def(kfD).GetName();
	if (kfN.length() < 3)
		return 0;
	const string kfP = kfN.substr(0, 3);
	if (kfP == "arm")
		return 1;
	if (kfP == "cor")
		return 2;
	if (kfP == "leg")
		return 4;
	return 0;
}

int gKitOwn = -1;
int KitOwnFac()
{
	if (gKitOwn < 0) {
		if ((Builder::gComm is null) || (Builder::gComm.circuitDef is null))
			return 0;
		gKitOwn = KitFacOf(int(Builder::gComm.circuitDef.id));
	}
	return gKitOwn;
}

// the T2 constructors we hold of a faction
int KitConsOf(int kcFac)
{
	int kcN = 0;
	const array<int>@ kcOwn = OwnedDefs();
	for (uint kcI = 0; kcI < kcOwn.length(); ++kcI) {
		const int kcD = kcOwn[kcI];
		if ((gOwnCount[uint(kcD)] > 0) && Catalog::gMobile[kcD] && Catalog::gBuilder[kcD] && ReachesCeiling(kcD)
			&& !Catalog::Def(kcD).IsRoleAny(Unit::Role::COMM.mask) && (KitFacOf(kcD) == kcFac))
			kcN += gOwnCount[uint(kcD)];
	}
	return kcN;
}

// the factions we hold a T2 constructor of
int KitMask()
{
	int kmM = 0;
	const array<int>@ kmOwn = OwnedDefs();
	for (uint kmI = 0; kmI < kmOwn.length(); ++kmI) {
		const int kmD = kmOwn[kmI];
		if ((gOwnCount[uint(kmD)] > 0) && Catalog::gMobile[kmD] && Catalog::gBuilder[kmD] && ReachesCeiling(kmD)
			&& !Catalog::Def(kmD).IsRoleAny(Unit::Role::COMM.mask))
			kmM |= KitFacOf(kmD);
	}
	return kmM;
}
// Ceiling cons ordered and not yet standing, walking or flying.
int CeilingPendAny()
{
	int n = 0;
	for (uint i = 0; i < Brain::gFQPendDef.length(); ++i) {
		CCircuitDef@ pd = Brain::gFQPendDef[i];
		if ((pd !is null) && ReachesCeiling(int(pd.id)))
			++n;
	}
	return n;
}

// Walking ceiling cons, standing and queued, whatever plants exist.
int CeilingWalkersAll()
{
	int n = 0;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int c = own[i];
		if ((gOwnCount[uint(c)] > 0) && Catalog::gMobile[c] && Catalog::gBuilder[c]
			&& !Catalog::gFlyer[c] && ReachesCeiling(c)
			&& !Catalog::Def(c).IsRoleAny(Unit::Role::COMM.mask))
			n += gOwnCount[uint(c)];
	}
	for (uint i = 0; i < Brain::gFQPendDef.length(); ++i) {
		CCircuitDef@ pd = Brain::gFQPendDef[i];
		if ((pd !is null) && !Catalog::gFlyer[int(pd.id)] && ReachesCeiling(int(pd.id)))
			++n;
	}
	return n;
}

// Ceiling cons ordered but not yet standing -- the factory queues plus the
// send-ledger. gOwnCount counts FINISHED units only, so without this the
// floor below re-orders for the whole build and lands a crowd.
int CeilingConsInFlight()
{
	int n = 0;
	for (uint i = 0; i < Brain::gFQPendDef.length(); ++i) {
		CCircuitDef@ pd = Brain::gFQPendDef[i];
		if ((pd !is null) && ReachesCeiling(int(pd.id)))
			++n;
	}
	return n;
}

// apex-patch (local) 229 review: the advanced constructors home owns / has ordered, an outpost's own ones left out (CeilingConsOwned itself still counts
// them: it gates the crew split and the outposts' tech 2 switch).
int CeilingConsHome()
{
	const int ombN = CeilingConsOwned() - OpoOwnCeilTotal();
	return (ombN < 0) ? 0 : ombN;
}
int CeilingInFlightHome()
{
	const int ombN = CeilingConsInFlight() - OpoOwnOrderedCeil();
	return (ombN < 0) ? 0 : ombN;
}

// EVERY CONSTRUCTOR WE OWN, ANY TIER, EXCLUDING THE COMMANDER.
//
// CeilingConsOwned above answers a narrower question -- cons that reach
// BestExtract(), which scans every available def and so means the MOHO. No T1
// con qualifies, and neither does the commander, so that floor is a T2-con
// floor exactly as its name says: measured firing at 9.5 minutes ordering an
// armack, never in the opening. Nothing anywhere asked for constructors as
// such, which is why the opening had none and whether a player got any early
// came down to the proportional draw (measured 3v3: two teams ordered armck at
// factory picks 1-2, the third at picks 5-6, and looked from outside like it
// never built them at all).
//
// The commander is excluded because it is not one of the crew -- it has the
// opening to run and cannot be replaced if it dies working.

int ConsOwnedAny()
{
	int n = 0;
	const array<int>@ _own19 = OwnedDefs();
	for (uint _oi19 = 0; _oi19 < _own19.length(); ++_oi19) {
		const uint c = uint(_own19[_oi19]);
		if ((gOwnCount[c] <= 0) || !Catalog::gMobile[int(c)]
			|| !Catalog::gBuilder[int(c)]
			|| Catalog::Def(int(c)).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		n += gOwnCount[c];
	}
	n -= OpoOwnTotal();   // apex-patch (local) 229: an outpost's own constructors are extra to home's floor and every count that reads it (0 with apex_outpost_own_per_plant 0)
	return (n < 0) ? 0 : n;
}

// Ordered but not standing. gOwnCount counts FINISHED units, and an order is
// not applied on the frame it is issued, so without this the floor re-orders
// for the whole build and lands a crowd.
int ConsInFlightAny()
{
	int n = 0;
	for (uint i = 0; i < Brain::gFQPendDef.length(); ++i) {
		CCircuitDef@ pd = Brain::gFQPendDef[i];
		if ((pd !is null) && pd.IsMobile() && pd.IsBuilder()
			&& !pd.IsRoleAny(Unit::Role::COMM.mask))
			++n;
	}
	// ...and the ones a builder is making from its own list (want_unit.as)
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ t = Requests::gLive[i];
		if ((t is null) || t.IsDead() || (t.buildDef is null))
			continue;
		if (t.buildDef.IsMobile() && t.buildDef.IsBuilder() && !t.buildDef.IsRoleAny(Unit::Role::COMM.mask))
			++n;
	}
	n -= OpoOwnOrderedTotal();   // apex-patch (local) 229: the outposts' own constructor orders in flight are not home's
	return (n < 0) ? 0 : n;
}

// THE CONSTRUCTOR FLOOR, from apexearth's own two readings: "at like 12 income
// we still want 2 or 3 cons... often I want 3 even at just 12 income" and "at
// 100 metal per second we should have at least 5". Those two points fix the
// line: 2.7 + inc/44 gives 3.0 at 12 m/s and 5.0 at 100. Not a cap -- nothing
// stops the auction buying more when they are worth more.
// Metal per second one ordinary constructor can SPEND. The same conversion
// BPCapacity uses (build power x 7/80), over the mobile non-commander builders
// we actually own -- so it is what our own fleet is made of, not a def table
// guess. Falls back to the cheapest available builder before we own any.
float ConWorkerBP()
{
	float bp = 0.f;
	int n = 0;
	const array<int>@ _own20 = OwnedDefs();
	for (uint _oi20 = 0; _oi20 < _own20.length(); ++_oi20) {
		const uint c = uint(_own20[_oi20]);
		const int d = int(c);
		if ((gOwnCount[c] <= 0) || !Catalog::gMobile[d] || !Catalog::gBuilder[d]
			|| Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		bp += float(gOwnCount[c]) * Catalog::gBuildPower[d];
		n += gOwnCount[c];
	}
	if (n > 0)
		return (bp / float(n)) * (7.f / 80.f);
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gAvailable[d] && Catalog::gMobile[d] && Catalog::gBuilder[d]
			&& (Catalog::gBuildPower[d] > 0.f))
			return Catalog::gBuildPower[d] * (7.f / 80.f);
	}
	return 0.f;
}

// Metal per second no number of hands could spend: income less the pull the
// present fleet would exert at full energy feed.
float UnspentByHands()
{
	const float share = EFeedShare();
	const float pull = Eco::MPull() / ((share > 0.05f) ? share : 0.05f);
	return Eco::MInc() - pull;
}

// A PURE ASSIST UNIT: the Butler and the Twitcher -- a fast, unarmed
// builder a ceiling-tier lab offers BESIDE its real constructor, reaching
// only the basic tier (0.6-0.67 BP per metal at 75-90 speed against the T2
// con's 0.40 at 33). Metal we cannot spend is a shortage of LATHE, and this
// is the cheapest mobile lathe such a lab makes, so it takes the unspent
// term where it exists (apexearth 2026-09-14: "if we're thinking in terms of
// 'i need more build power' then the butler would have been the better
// choice"). Armed helpers (the spider, the spy) are not it: a first draft
// that read "lathes, no build options" bought 117 spies.
// What our own build tree reaches from the units we stand with (the commander first). Battle Blitz keeps the stock
// advanced lab in the catalog, where the Butler sits beside the advanced constructor, but nothing of ours builds it:
// there the Butler is the only constructor, and read as a helper it was never ordered (0 constructors for 14 minutes).
array<bool> gOwnReach;
bool gOwnReachAny = false;
void OwnReachBuild()
{
	const int D = Catalog::gDefCount;
	gOwnReach.resize(uint(D + 1));
	for (uint i = 0; i < gOwnReach.length(); ++i)
		gOwnReach[i] = false;
	gOwnReachAny = false;
	array<int> q;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int d = own[i];
		if ((d > 0) && (d <= D) && (gOwnCount[uint(d)] > 0) && (Catalog::gBuildsList[d].length() > 0)) {
			gOwnReach[d] = true;
			q.insertLast(d);
		}
	}
	for (uint qi = 0; qi < q.length(); ++qi) {
		const array<int>@ bl = Catalog::gBuildsList[q[qi]];
		for (uint k = 0; k < bl.length(); ++k) {
			const int b = bl[k];
			if ((b <= 0) || (b > D) || gOwnReach[b] || !Catalog::gAvailable[b])
				continue;
			gOwnReach[b] = true;
			gOwnReachAny = true;
			if (Catalog::gBuildsList[b].length() > 0)
				q.insertLast(b);
		}
	}
}

// A generator or extractor this builder can raise that out-produces every one our mobile builders can; 0 = none.
// (11-28 review: any plant or energy building new to our hands counted, so in a stock game a vehicle constructor
// was forced for the advanced vehicle plant and an amphibious one for a tidal generator on a dry map.)
array<bool> gHandCan;
float gHandBestE = 0.f, gHandBestX = 0.f;
int gHandCanStamp = -1;
int OpensNewBuilding(int d)
{
	if (gHandCanStamp != gOwnSetStamp) {
		gHandCanStamp = gOwnSetStamp;
		gHandCan.resize(uint(Catalog::gDefCount + 1));
		for (uint i = 0; i < gHandCan.length(); ++i)
			gHandCan[i] = false;
		gHandBestE = 0.f;
		gHandBestX = 0.f;
		const array<int>@ own = OwnedDefs();
		for (uint i = 0; i < own.length(); ++i) {
			const int o = own[i];
			if ((gOwnCount[uint(o)] <= 0) || !Catalog::gMobile[o])
				continue;
			const array<int>@ ob = Catalog::gBuildsList[o];
			for (uint k = 0; k < ob.length(); ++k) {
				const int hb = ob[k];
				gHandCan[hb] = true;
				if ((hb <= 0) || (hb > Catalog::gDefCount) || Catalog::gMobile[hb] || !Catalog::gAvailable[hb])
					continue;
				if (Catalog::gMakeE[hb] > gHandBestE)
					gHandBestE = Catalog::gMakeE[hb];
				if (Catalog::gExtractsM[hb] > gHandBestX)
					gHandBestX = Catalog::gExtractsM[hb];
			}
		}
	}
	const array<int>@ bl = Catalog::BuildsOf(d);
	for (uint k = 0; k < bl.length(); ++k) {
		const int b = bl[k];
		if ((b <= 0) || (b > Catalog::gDefCount) || Catalog::gMobile[b] || !Catalog::gAvailable[b] || gHandCan[b])
			continue;
		if (Catalog::gFloater[b])
			continue;
		if ((Catalog::gMakeE[b] > gHandBestE) || (Catalog::gExtractsM[b] > gHandBestX))
			return b;
	}
	return 0;
}

array<int> gAssistFlag;   // per def: -1 unknown, 0 no, 1 yes
bool IsAssistDef(int d)
{
	if (!Catalog::ValidId(d))
		return false;
	if (uint(d) >= gAssistFlag.length()) {
		// resize fills with 0 = "no", which memoised every def as not
		// an assist unit before a single test ran.
		const uint was = gAssistFlag.length();
		gAssistFlag.resize(uint(Catalog::gDefCount + 1));
		for (uint k = was; k < gAssistFlag.length(); ++k)
			gAssistFlag[k] = -1;
	}
	if (gAssistFlag[d] < 0) {
		bool yes = Catalog::gAvailable[d] && Catalog::gMobile[d] && Catalog::gBuilder[d]
			&& !Catalog::gFlyer[d] && (Catalog::gBuildPower[d] > 0.f)
			&& (Catalog::gDps[d] <= 0.f) && (Catalog::gCostM[d] > 1.f)
			&& !ReachesCeiling(d)
			&& !Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask);
		if (yes) {
			// ...offered beside a ceiling constructor: the T1 lab's own con
			// is a starter, not a helper.
			yes = false;
			OwnReachBuild();
			for (int f = 1; (f <= Catalog::gDefCount) && !yes; ++f) {
				if (Catalog::gMobile[f] || (Catalog::gBuildsList[f].length() == 0))
					continue;
				if (gOwnReachAny && !gOwnReach[f])
					continue;
				const array<int>@ pr = Catalog::gBuildsList[f];
				bool mine = false, ceil = false;
				for (uint q = 0; q < pr.length(); ++q) {
					if (pr[q] == d)
						mine = true;
					// a real constructor: Battle Blitz's lab offers the Butler beside only the armed decoy
					// commander, and read as a helper it was never ordered (0 constructors for 14 minutes)
					else if (Catalog::gMobile[pr[q]] && Catalog::gBuilder[pr[q]]
						&& ReachesCeiling(pr[q]) && (Catalog::gDps[pr[q]] <= 0.f)
						&& !Catalog::Def(pr[q]).IsRoleAny(Unit::Role::COMM.mask))
						ceil = true;
				}
				yes = mine && ceil;
			}
		}
		// Not memoised before the ceiling is known: ReachesCeiling reads
		// false for everything until BestExtract names the moho, and a "no"
		// cached then stood for the game (measured: corfast assist=0 with
		// every other flag right).
		if ((BestExtract() > 0.f) && gOwnReachAny)
			gAssistFlag[d] = yes ? 1 : 0;
		return yes;
	}
	return gAssistFlag[d] == 1;
}

array<int> gAssistLogged;
int AssistDefOf(int facDef)
{
	int best = -1;
	float bestPerM = 0.f;
	const array<int>@ pr = Catalog::BuildsOf(facDef);
	// Once per plant def: which product qualifies and why not (the first
	// draft bought spies; the second bought nothing and nobody could say why).
	const bool logNow = (gAssistLogged.find(facDef) < 0);
	if (logNow)
		gAssistLogged.insertLast(facDef);
	for (uint q = 0; q < pr.length(); ++q) {
		const int d = pr[q];
		if (logNow && Catalog::gMobile[d] && Catalog::gBuilder[d]) {
			AiLog("apex: assistdef t=" + ai.teamId + " lab=" + Catalog::Def(facDef).GetName()
				+ " " + Catalog::Def(d).GetName()
				+ " avail=" + (Catalog::gAvailable[d] ? 1 : 0)
				+ " fly=" + (Catalog::gFlyer[d] ? 1 : 0)
				+ " bp=" + int(Catalog::gBuildPower[d])
				+ " dps=" + formatFloat(Catalog::gDps[d], "", 0, 2)
				+ " ceil=" + (ReachesCeiling(d) ? 1 : 0)
				+ " assist=" + (IsAssistDef(d) ? 1 : 0));
		}
		if (!IsAssistDef(d))
			continue;
		const float perM = Catalog::gBuildPower[d] / Catalog::gCostM[d];
		if (perM > bestPerM) {
			bestPerM = perM;
			best = d;
		}
	}
	return best;
}

// Does a standing plant of ours offer a FLYING constructor (of the ceiling
// tier when asked)? The floors are rules that fill from whichever lab asks
// first, and the bot lab asks most; a walker's every start costs the walk
// (apexearth 2026-09-14: "we're not making the air cons we need to really
// scale and build fast without the slow walking being an issue"). While a
// plant offers the flyer, the walking labs leave the floor to it.
bool FlyingConLab(bool ceiling)
{
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if (f is null)
			continue;
		const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
		for (uint q = 0; q < pr.length(); ++q) {
			const int d = pr[q];
			if (Catalog::gAvailable[d] && Catalog::gMobile[d] && Catalog::gBuilder[d]
				&& Catalog::gFlyer[d] && (!ceiling || ReachesCeiling(d)))
				return true;
		}
	}
	return false;
}

// WHICH KIND OF HAND (11-25, one count): build power delivered per metal, a job's walk taken out. The walk is the
// open ground's mean step (SpotHandsOwed) at the hand's own speed; the job is one claim at its own build power.
float gSpotStep = 0.f;   // mean elmos from one open spot to the nearest held one or home
float HandValue(int d)
{
	const float bp = Catalog::gBuildPower[d];
	const float cost = Catalog::gCostM[d] + Catalog::gCostE[d] * ConvRate();
	if ((bp <= 0.f) || (cost <= 1.f))
		return 0.f;
	float share = 1.f;
	const int claimDef = ClaimExtractDef(false);
	if ((gSpotStep > 0.f) && (Catalog::gSpeed[d] > 1.f) && (claimDef > 0)) {
		const float job = Catalog::BuildSecondsAt(claimDef, bp);
		const float walk = gSpotStep / Catalog::gSpeed[d];
		share = job / (job + walk);
	}
	return bp * share / cost;
}

// The best hand our standing plants offer (ceiling: only hands that reach the ceiling); every 5 s.
int gHandBestAt = -1000;
float gHandBestAny = 0.f;
float gHandBestCeil = 0.f;
array<float> gHandVal;   // by def, this refresh: HandValue of each hand a standing plant offers, -1 = not a hand
// A hand is a builder that can build an extractor (no minelayer, no assist unit, no
// commander) and whose pool is not full; scored with the best in one refresh, so the best plant never reads below it.
bool BuildsExtractor(int d)
{
	const array<int>@ bl = Catalog::BuildsOf(d);
	for (uint i = 0; i < bl.length(); ++i) {
		const int b = bl[i];
		if ((b > 0) && (b <= Catalog::gDefCount) && !Catalog::gMobile[b] && (Catalog::gExtractsM[b] > 0.f))
			return true;
	}
	return false;
}

void HandRefresh()
{
	if (ai.frame - gHandBestAt < 5 * SECOND)
		return;
	gHandBestAt = ai.frame;
	gHandBestAny = 0.f;
	gHandBestCeil = 0.f;
	gHandVal.resize(Catalog::gDefCount + 1);
	for (uint i = 0; i < gHandVal.length(); ++i)
		gHandVal[i] = -1.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
		for (uint q = 0; q < pr.length(); ++q) {
			const int d = pr[q];
			if ((d <= 0) || (d > Catalog::gDefCount) || (gHandVal[d] >= 0.f))
				continue;
			if (!Catalog::gAvailable[d] || !Catalog::gMobile[d] || !Catalog::gBuilder[d]
				|| Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask) || IsAssistDef(d) || ConPoolFull(d))
				continue;
			if (!BuildsExtractor(d))
				continue;
			const float v = HandValue(d);
			gHandVal[d] = v;
			if (v > gHandBestAny)
				gHandBestAny = v;
			if (ReachesCeiling(d) && (v > gHandBestCeil))
				gHandBestCeil = v;
		}
	}
}

float HandBest(bool ceiling)
{
	HandRefresh();
	return ceiling ? gHandBestCeil : gHandBestAny;
}

// This plant's hand is the one a floor's gap should take: a hand, scored in the same refresh as the best.
bool HandIsBest(int d, bool ceiling)
{
	HandRefresh();
	if ((d <= 0) || (d >= int(gHandVal.length())) || (gHandVal[d] < 0.f))
		return false;
	return gHandVal[d] >= (ceiling ? gHandBestCeil : gHandBestAny) * 0.999f;
}

int gSpotHandsAt = -1000;
int gSpotHandsVal = 0;
int gSpotHandsBind = 0;   // ConsNeedAny calls the open spots decided
int gConFloorYieldN = 0;  // con-floor orders that yielded to an army behind its share
int gCfHand = 0;   // floor asks left to a plant with a better hand
int gCfyFoe = 0, gCfyFtr = 0, gCfyShare = 0, gCfCap = 0, gCfUpk = 0, gCfHold = 0, gEarnMexN = 0, gEarnMexRadar = 0, gCfAsk = 0, gCfNoNeed = 0;
int gNextSpotHandsLog = 0;
int gNextT2SkipLog = 0;
int ConsNeedAny(bool walkers = false)
{
	return ConsNeedAt(walkers, gConFloorMul);
}

// mul: the constructor net's floor size (econet.as nncon), 1 = the rule's
int ConsNeedAt(bool walkers, float mul)
{
	const float per = ai.GetTunable("apex_con_per_m", TUNE_CON_PER_M);
	float want = ai.GetTunable("apex_con_base", TUNE_CON_BASE)
			+ ConFloorIncomeTerm(per);
	// METAL WE CANNOT SPEND IS A SHORTAGE OF HANDS, AND THE LINE ABOVE CANNOT
	// SEE IT. It asks what our INCOME implies; the question that decides the
	// game is whether we can spend what we earn. Watched 2026-09-08 on Supreme
	// Isthmus: three constructors held for the whole game while the metal bank
	// sat at 1546 of 1550 and 3,605 metal was thrown away -- and the floor was
	// satisfied, because 2.7 + 33/44 asks for exactly 3 (apexearth: "We're full
	// on metal and our energy is like 1/5th the enemies... we should make more
	// cons in my opinion").
	//
	// The extra hands are derived, not decreed: unspent metal per second is
	// income we are failing to convert, and one constructor converts its own
	// build power's worth per second. So the shortfall in hands is exactly
	// unspent / per-con build power. It reads zero the moment we can spend our
	// income again, which is what makes it a demand and not a cap.
	// ...net of what the hands we have would spend if energy let them: an
	// e-throttled fleet leaves metal unspent without being too few, and more
	// hands add energy draw, not metal spend.
	// ...never by a pure assist unit (apexearth 2026-09-27: unspent metal
	// does not buy Butlers); as constructors only while no lab offers one --
	// a T1 con is also the starter the full bank needed.
	// The income cannot see open ground: the hands that claim it are owed too.
	const int spotK = SpotHandsOwed();
	// The hands short and the spot hands are derived counts, not rates: the floor's multiplier (the con net reads
	// ~5.5-6.7 where the rule is 2.5) scales only the base-and-income guess. Scaled, they asked 200-400 constructors
	// a seat on a 2x-income map (11-14 Legion batch).
	if (ai.GetTunable("apex_con_spot_count", 1.f) > 0.f) {
		want *= mul;
		if (!AnyAssistLab())
			want += HandsShort();
		if (float(spotK) > want) {
			want = float(spotK);
			++gSpotHandsBind;
		}
	} else {
		if (!AnyAssistLab())
			want += HandsShort();
		if (float(spotK) > want) {
			want = float(spotK);
			++gSpotHandsBind;
		}
		want *= mul;
	}
	const int have = ConsOwnedAny() + ConsInFlightAny();
	const int gap = int(want) - have - SpareHands(walkers ? 0 : (FlyingConLab(false) ? 1 : 2));
	return (gap > 0) ? gap : 0;
}

// THE HANDS OUR OPEN SPOTS OWE: the k that claims them all soonest. Paying for
// k hands takes k*C/P (C a hand's metal plus energy at the conversion rate, P
// economic power) and k hands claim N spots in N*c/k (c = one claim's walk plus
// build), so the sum is least at k = sqrt(N*c*P/C). Our share of the open
// ground only: nearer our home than a mate's or the mirrored start.
int SpotHandsOwed()
{
	if (ai.frame - gSpotHandsAt < 5 * SECOND)
		return gSpotHandsVal;
	gSpotHandsAt = ai.frame;
	gSpotHandsVal = 0;
	if (!Builder::gHomeSet)
		return 0;
	int con = -1;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if (f is null)
			continue;
		const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
		for (uint q = 0; q < pr.length(); ++q) {
			const int d = pr[q];
			if (!Catalog::gAvailable[d] || !Catalog::gMobile[d] || !Catalog::gBuilder[d]
				|| Catalog::gFlyer[d] || (Catalog::gBuildPower[d] <= 0.f)
				|| Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask))
				continue;
			if ((con < 0) || (Catalog::gCostM[d] < Catalog::gCostM[con]))
				con = d;
		}
	}
	const int claimDef = ClaimExtractDef(false);
	if ((con < 0) || (claimDef <= 0) || (Catalog::gSpeed[con] <= 1.f))
		return 0;
	CacheSpots();
	const AIFloat3 home = Builder::gHomePos;
	array<AIFloat3> refs;   // the homes that are not ours: mates', and the mirror
	refs.insertLast(AIFloat3(float(AiTerrainWidth()) - home.x, 0.f, float(AiTerrainHeight()) - home.z));
	array<Id>@ mates = ai.GetTeamIds();
	for (uint m = 0; (mates !is null) && (m < mates.length()); ++m) {
		if (int(mates[m]) == ai.teamId)
			continue;
		const float x = ai.ReadTeamValue(int(mates[m]), "homex", -1.f);
		const float z = ai.ReadTeamValue(int(mates[m]), "homez", -1.f);
		if ((x >= 0.f) && (z >= 0.f))
			refs.insertLast(AIFloat3(x, 0.f, z));
	}
	const array<int>@ lidx = LedgerIdx();
	const array<bool>@ allyHeld = AllyHeldSpots();
	array<AIFloat3> open;
	const int mexD = LnbMexDef();
	for (uint si = 0; si < gAllSpots.length(); ++si) {
		if ((int(si) < int(lidx.length())) && (lidx[si] >= 0))
			continue;
		if ((si < allyHeld.length()) && allyHeld[si])
			continue;
		const AIFloat3 sp = gAllSpots[si];
		if (!OnMap(sp) || NearBlockedDef(sp, mexD))   // a con death is read live below (enemy cost), never a 3-min ban
			continue;
		if (ai.GetEnemyCostAt(sp, 48.f) > 0.f)
			continue;
		const float dh = home.distance2D(sp);
		bool ours = true;
		for (uint r = 0; ours && (r < refs.length()); ++r)
			ours = (dh < refs[r].distance2D(sp));
		if (ours)
			open.insertLast(sp);
	}
	const uint n = open.length();
	if (n == 0)
		return 0;
	// One claim's walk: the step to the nearest of home, a held spot or another open one.
	float stepSum = 0.f;
	for (uint i = 0; i < n; ++i) {
		float best = home.distance2D(open[i]);
		for (uint j = 0; j < n; ++j) {
			if (j != i) {
				const float dj = open[i].distance2D(open[j]);
				if (dj < best)
					best = dj;
			}
		}
		for (uint j = 0; j < gLPos.length(); ++j) {
			const float dj = open[i].distance2D(gLPos[j]);
			if (dj < best)
				best = dj;
		}
		stepSum += best;
	}
	gSpotStep = stepSum / float(n);
	const float walkS = (stepSum / float(n)) / Catalog::gSpeed[con];
	const float cycS = walkS + Catalog::BuildSecondsAt(claimDef, Catalog::gBuildPower[con]);
	const float costC = Catalog::gCostM[con] + Catalog::gCostE[con] * ConvRate();
	const float pw = EcoPowerM();
	if ((costC <= 1.f) || (pw <= 0.f))
		return 0;
	int k = int(floor(sqrt(float(n) * cycS * pw / costC) + 0.5f));
	if (k < 1)
		k = 1;
	gSpotHandsVal = k;
	if (ai.frame >= gNextSpotHandsLog) {
		gNextSpotHandsLog = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: spothands t=" + ai.teamId + " floorYield=" + gConFloorYieldN
			+ " yFoe=" + gCfyFoe + " yFtr=" + gCfyFtr + " yShare=" + gCfyShare
			+ " outEarn=" + (gOutEarn ? 1 : 0) + " earn=" + formatFloat(gEarnOurs * 1000.f, "", 0, 1) + "/" + formatFloat(gEarnTheirs * 1000.f, "", 0, 1)
			+ " theirMex=" + gEarnMexN + " radarOnly=" + gEarnMexRadar
			+ " cfHand=" + gCfHand + " cfCap=" + gCfCap + " cfUpk=" + gCfUpk + " cfHold=" + gCfHold + " cfAsk=" + gCfAsk + " cfNoNeed=" + gCfNoNeed
			+ " armyShare=" + formatFloat(Brain::ShareOf(Brain::ARMY), "", 0, 3) + "/" + formatFloat(Brain::TargetShare(Brain::ARMY), "", 0, 3)
			+ " conMul=" + formatFloat(gConFloorMul, "", 0, 2) + " open=" + n
			+ " walkS=" + formatFloat(walkS, "", 0, 1)
			+ " cycS=" + formatFloat(cycS, "", 0, 1)
			+ " S=" + formatFloat(SpotM(), "", 0, 2)
			+ " C=" + formatFloat(costC, "", 0, 0)
			+ " P=" + formatFloat(pw, "", 0, 1)
			+ " k=" + k
			+ " have=" + (ConsWalking(false) + ConsWalking(true))
			+ " bind=" + gSpotHandsBind);
	}
	return k;
}

// Ground constructors owned (or ordered): the floor a ground plant answers. Air
// cons are counted against the same floor only at an air plant, so an air plant
// adds hands instead of standing in for the ones that walk to the spots.
int ConsWalking(bool inFlight)
{
	int n = 0;
	if (inFlight) {
		for (uint i = 0; i < Brain::gFQPendDef.length(); ++i) {
			CCircuitDef@ pd = Brain::gFQPendDef[i];
			if ((pd !is null) && pd.IsMobile() && pd.IsBuilder() && !pd.IsAbleToFly()
				&& !pd.IsRoleAny(Unit::Role::COMM.mask))
				++n;
		}
		n -= OpoOwnOrderedWalk();   // apex-patch (local) 229
		return (n < 0) ? 0 : n;
	}
	const array<int>@ own = OwnedDefs();
	for (uint q = 0; q < own.length(); ++q) {
		const uint c = uint(own[q]);
		if ((gOwnCount[c] > 0) && Catalog::gMobile[int(c)] && Catalog::gBuilder[int(c)]
			&& !Catalog::gFlyer[int(c)] && !Catalog::Def(int(c)).IsRoleAny(Unit::Role::COMM.mask))
			n += gOwnCount[c];
	}
	n -= OpoOwnWalking();   // apex-patch (local) 229: an outpost's own walking constructors are extra to home's floor
	return (n < 0) ? 0 : n;
}

// The lathe that is spending right now, at the nominal density: every static
// builder, plus the mobile hands standing at a frame with progress. A hand
// walking to its site, or fleeing a raid, lathes nothing and is not evidence
// of what a hand converts -- counted, the cons a full bank bought raised
// the fleet and not the spend, and the term asked for more (11 cons and no
// army in five minutes).
float gWorkBpVal = 0.f;
float gWorkHandsVal = 0.f;
int gWorkBpAt = -1;
void WorkingLathe()
{
	if (gWorkBpAt == ai.frame)
		return;
	gWorkBpAt = ai.frame;
	float bp = 0.f;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		if ((gOwnCount[d] > 0) && !Catalog::gMobile[int(d)]
			&& (Catalog::gBuildPower[int(d)] > 0.f))
			bp += float(gOwnCount[d]) * Catalog::gBuildPower[int(d)] * (7.f / 80.f);
	}
	float hands = 0.f;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || (u.task is null) || (Requests::Progress(u.task) <= 0.01f))
			continue;
		bp += Catalog::gBuildPower[int(u.circuitDef.id)] * (7.f / 80.f);
		hands += 1.f;
	}
	gWorkBpVal = bp;
	gWorkHandsVal = hands;
}

// Constructors short of the income, at the rate the hands we have ACTUALLY
// spend. The nominal density read a T1 con as 7.9 m/s of lathe while three
// of them and the commander spent 17 of 25 between them, so every 8v8 ally
// stood on a full bank for its first six minutes (1.3k metal spilled each,
// BARb's cons 2x ours) with this term at zero. The lab is not the converter
// of that metal either: its line was fed the whole time.
// Our standing extraction against theirs as we know it: every extractor of
// theirs identified (seen once, remembered), by its extraction rate. Their
// energy is unseen on both sides of the comparison.
int gEarnAt = -999999;
bool gOutEarn = true;
float gEarnOurs = 0.f, gEarnTheirs = 0.f;
// apex-patch (local) 238: the per-seat army share applies in team games only; 1v1 keeps today's tests
bool TeamArmyShareOn()
{
	return (ai.GetTunable("apex_team_army_share", TUNE_TEAM_ARMY_SHARE) > 0.5f) && (ai.GetTeamIds().length() > 1);
}

bool WeOutEarnThem()
{
	if (ai.frame < gEarnAt + 10 * SECOND)
		return gOutEarn;
	gEarnAt = ai.frame;
	gEarnTheirs = 0.f;
	gEarnMexN = 0;
	gEarnMexRadar = 0;
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if (!Catalog::ValidId(d) || Catalog::gMobile[d] || (Catalog::gExtractsM[d] <= 0.f))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if (los < 0)
			continue;
		++gEarnMexN;
		if (((los & 1) == 0) && ((los & 2) != 0))
			++gEarnMexRadar;
		gEarnTheirs += Catalog::gExtractsM[d];
	}
	gEarnOurs = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint k = 0; k < own.length(); ++k) {
		const int d = own[k];
		if ((gOwnCount[d] > 0) && !Catalog::gMobile[d] && (Catalog::gExtractsM[d] > 0.f))
			gEarnOurs += float(gOwnCount[d]) * Catalog::gExtractsM[d];
	}
	// apex-patch (local) 238: a team game compares this seat's extraction with its share of the enemy's
	// ACCEPTED: allies unpublished in the first seconds -> AnswerShare 1/N (cached 5 s), a looser test for up to 5 s while the enemy army seen is still ~0
	const float tasWo = TeamArmyShareOn() ? AnswerShare() : 1.f;
	gOutEarn = gEarnOurs >= gEarnTheirs * tasWo;
	return gOutEarn;
}

// THE RAID GAP (his 10-13: "we aren't making raiders anymore so no raids are slowing their
// income"; raiders raid, the line holds): the pack the raid director wants at its best
// target, less the raid power already out, in this raider's units at its cost -- priced like
// the army gap. Nothing while no raid target is known. Read every 2 s.
int gRaidGapAt = -999999;
float gRaidGapP = 0.f;
// apex-patch (local) 105: THE FLEET'S MIX (user 2026-12-11: "i need coretex arm and legion to all build flagships as
// well as other ships and submarines"; "does the fleet have some AA part of it?"). For any faction, by the yard's own
// build list: its costliest armed ship at apex_navy_capital_m or more is its flagship, owed one from
// apex_navy_capital_from of fleet and one more per apex_navy_capital_per; subs are held at apex_navy_sub_share of the
// fleet's metal, naval AA at apex_navy_aa_share once enemy air has been seen. A short kind is not dropped as losing (nor
// AA as aafull), and its role weight and power ratio are at least its shortfall.
// ACCEPTED: a flagship or sub built against a poor record may trade badly; shallow water still refuses subs (h2o).
int gNmAt = -1, gNmLogAt = 0;
float gNmFleet = 0.f, gNmSubM = 0.f, gNmAAM = 0.f;
bool NmOn()
{
	return ai.GetTunable("apex_navy_mix", TUNE_NAVY_MIX) > 0.f;
}
bool NmArmed(int nmD)
{
	return (Catalog::gSurfT[nmD] + Catalog::gWaterT[nmD] + Catalog::gAirT[nmD]) >= 0.01f;
}
void NmFleet()
{
	if (gNmAt == ai.frame)
		return;
	gNmAt = ai.frame;
	gNmFleet = NavyValue();
	gNmSubM = 0.f;
	gNmAAM = 0.f;
	const array<int>@ nmOwn = OwnedDefs();
	for (uint nmI = 0; nmI < nmOwn.length(); ++nmI) {
		const int nmD = nmOwn[nmI];
		if ((nmD <= 0) || (uint(nmD) >= gOwnCount.length()) || (gOwnCount[uint(nmD)] <= 0))
			continue;
		if (!Catalog::gMobile[nmD] || Catalog::gBuilder[nmD] || !IsNavyDef(nmD) || !NmArmed(nmD))
			continue;
		const float nmM = float(gOwnCount[uint(nmD)]) * Catalog::gCostM[nmD];
		if (Catalog::gSub[nmD])
			gNmSubM += nmM;
		else if (Catalog::gRole[nmD] == int(Unit::Role::AA.type))
			gNmAAM += nmM;
	}
}
// The yard's flagship: its costliest armed combat ship at apex_navy_capital_m or more; -1 when none.
int NmCapital(const array<int>@ nmProds)
{
	if (!NmOn() || (nmProds is null))
		return -1;
	const float nmMin = ai.GetTunable("apex_navy_capital_m", TUNE_NAVY_CAPITAL_M);
	int nmBest = -1;
	for (uint nmI = 0; nmI < nmProds.length(); ++nmI) {
		const int nmD = nmProds[nmI];
		if (!Catalog::ValidId(nmD) || !Catalog::gMobile[nmD] || Catalog::gBuilder[nmD] || !IsNavyDef(nmD)
			|| !NmArmed(nmD) || (Catalog::gCostM[nmD] < nmMin))
			continue;
		if ((nmBest < 0) || (Catalog::gCostM[nmD] > Catalog::gCostM[nmBest]))
			nmBest = nmD;
	}
	return nmBest;
}
// 0..1: how short the fleet is of this kind.
float NmShort(int nmD, int nmCapD)
{
	if (!NmOn() || !Catalog::ValidId(nmD) || !IsNavyDef(nmD) || Catalog::gBuilder[nmD] || !Catalog::gMobile[nmD]
		|| !NmArmed(nmD))
		return 0.f;
	NmFleet();
	float nmS = 0.f;
	string nmKind = "";
	int nmHave = 0, nmWant = 0;
	if (nmD == nmCapD) {
		nmKind = "flagship";
		if (gNmFleet >= ai.GetTunable("apex_navy_capital_from", TUNE_NAVY_CAPITAL_FROM)) {
			float nmPer = ai.GetTunable("apex_navy_capital_per", TUNE_NAVY_CAPITAL_PER);
			if (nmPer < 1000.f)
				nmPer = 1000.f;
			nmWant = 1 + int(gNmFleet / nmPer);
			nmHave = ((uint(nmD) < gOwnCount.length()) ? gOwnCount[uint(nmD)] : 0) + Brain::PendAnyOf(nmD);
			if (nmHave < nmWant)
				nmS = 1.f;
		}
	} else if (Catalog::gSub[nmD]) {
		nmKind = "sub";
		const float nmT = ai.GetTunable("apex_navy_sub_share", TUNE_NAVY_SUB_SHARE) * gNmFleet;
		if (nmT > 1.f)
			nmS = (nmT - gNmSubM) / nmT;
	} else if ((Catalog::gRole[nmD] == int(Unit::Role::AA.type)) && (Military::AirSeenEver() > 0.f)) {
		nmKind = "aa";
		const float nmT = ai.GetTunable("apex_navy_aa_share", TUNE_NAVY_AA_SHARE) * gNmFleet;
		if (nmT > 1.f)
			nmS = (nmT - gNmAAM) / nmT;
	}
	if (nmS <= 0.f)
		return 0.f;
	if (nmS > 1.f)
		nmS = 1.f;
	if (ai.frame >= gNmLogAt) {
		gNmLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: navy-mix t=" + ai.teamId + " def=" + Catalog::Def(nmD).GetName() + " kind=" + nmKind
			+ " nm=" + formatFloat(nmS, "", 0, 2) + " fleet=" + int(gNmFleet) + " subM=" + int(gNmSubM)
			+ " aaM=" + int(gNmAAM) + " have=" + nmHave + " want=" + nmWant);
	}
	return nmS;
}

float RaidGapM(int d)
{
	const CCircuitDef@ cd = Catalog::Def(d);
	if ((cd is null) || !cd.IsRoleAny(Unit::Role::RAIDER.mask) || cd.IsRoleAny(Unit::Role::SCOUT.mask)
		|| Catalog::gFlyer[d] || (Catalog::gPower[d] <= 1.f))
		return 0.f;
	if (ai.frame >= gRaidGapAt + 2 * SECOND) {
		gRaidGapAt = ai.frame;
		gRaidGapP = 0.f;
		AIFloat3 at;
		float guard = 0.f;
		if (Military::RaidTarget(at, guard)) {
			gRaidGapP = Military::RaidPackNeed(at) - Military::RaidPowerLive();
			if (gRaidGapP < 0.f)
				gRaidGapP = 0.f;
		}
	}
	return gRaidGapP / Catalog::gPower[d] * Catalog::gCostM[d];
}

// The army standing is short of the enemy army we have seen, at the match ratio.
int gFoeOutgunsAt = -1;
bool gFoeOutguns = false;
int gFoeOutgunsN = 0;
int gFoeOutgunsLogAt = 0;
bool ArmyShortOfFoe()
{
	if (gFoeOutgunsAt == ai.frame)
		return gFoeOutguns;
	gFoeOutgunsAt = ai.frame;
	// apex-patch (local) 238: a team game owes this seat its share of the enemy army, not all of it
	// ACCEPTED: allies unpublished in the first seconds -> AnswerShare 1/N (cached 5 s), a looser test for up to 5 s while the enemy army seen is still ~0
	const float tasAf = TeamArmyShareOn() ? AnswerShare() : 1.f;
	const float need = Military::EnemyArmyCost() * ai.GetTunable("apex_match_ratio", TUNE_MATCH_RATIO) * tasAf;
	const float have = ArmyValue();
	gFoeOutguns = need > have;
	if (gFoeOutguns) {
		++gFoeOutgunsN;
		if (ai.frame >= gFoeOutgunsLogAt) {
			gFoeOutgunsLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: confloor-yield t=" + ai.teamId + " n=" + gFoeOutgunsN
				+ " need=" + int(need) + " army=" + int(have) + " earn=" + formatFloat(gEarnOurs, "", 0, 3) + "/" + formatFloat(gEarnTheirs, "", 0, 3));
		}
	}
	return gFoeOutguns;
}

float HandsShort()
{
	TrackIncome();
	const float inc = Eco::MInc();
	const float share = EFeedShare();
	const float spent = (inc - gMSpareEma) / ((share > 0.05f) ? share : 0.05f);
	const float unspent = inc - spent;
	WorkingLathe();
	const float conBp = ConWorkerBP();
	if ((unspent <= 0.f) || (spent <= 0.f) || (gWorkBpVal <= 0.f) || (conBp <= 0.f)
		|| (gWorkHandsVal <= 0.f))
		return 0.f;
	const float short = unspent / (conBp * spent / gWorkBpVal);
	// Bounded by the hands the measurement was taken on.
	return (short < gWorkHandsVal) ? short : gWorkHandsVal;
}

// Does any standing plant of ours offer a pure assist unit?
bool AnyAssistLab()
{
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && (AssistDefOf(int(f.circuitDef.id)) >= 0))
			return true;
	}
	return false;
}

// How far under the floor we are. The floor SCALES WITH INCOME -- one con
// plus one per 25 metal/s (apexearth 2026-08-23: "at 100 metal per second we
// should have at least 5"). Any lab qualifies: air, bot or vehicle cons all
// reach the ceiling, and the ReachesCeiling test is def-based, not lab-based.
// A CONSTRUCTOR FLOOR IS BOUNDED BY THE FEED. The income term below is a
// line with no ceiling: at 6,070 m/s it asked for 245 advanced constructors
// (his watch: 150 standing, 234 dead, the advanced air plant a con factory
// for the game and one bomber held of a 299 wing). Hands are lathe, and
// lathe past what the income keeps fed is idle -- so the income term stops
// at the hands the feed has room for: (income x headroom - BPCapacity) over
// one con's own lathe. The unspent-metal term below is the other half of
// the same law and stays.
float ConFloorIncomeTerm(float per)
{
	const float inc = Eco::MInc();
	float term = inc / ((per > 1.f) ? per : 25.f);
	const float hands = inc * ai.GetTunable("apex_con_feed_headroom", TUNE_CON_FEED_HEADROOM);
	// The turrets count against the floor only on the seat, whose ruling is
	// "nanos, not cons". A front player's constructors do what no turret
	// can -- the mohos, the spots -- and counting its turrets read a floor
	// of one advanced con whatever the income.
	const float owned = gEcoRole ? BPCapacity() : MobileBPCapacity();
	const float bp = ConWorkerBP();
	float room = 0.f;
	if ((hands > owned) && (bp > 0.f))
		room = (hands - owned) / bp;
	return (term < room) ? term : room;
}

int CeilingConsNeed()
{
	const float per = ai.GetTunable("apex_t2_con_per_m", TUNE_T2_CON_PER_M);
	float want = ai.GetTunable("apex_t2_con_base", TUNE_T2_CON_BASE)
			+ ConFloorIncomeTerm(per);
	// Unspent metal is hands we lack, at the ceiling tier as at the first:
	// Carrot at 30 min, 9 T2 cons to BARb's 13 and 9 mohos to 18 with 6k
	// metal spilled per game (2026-09-08). ...but it is LATHE we lack, not
	// starters: where a lab offers a pure assist unit the term buys that
	// (apexearth: "If I had 1000 income i would only have 42 T2 cons").
	if (!AnyAssistLab()) {
		const float unspent = UnspentByHands();
		if (unspent > 0.f) {
			const float bp = ConWorkerBP();
			if (bp > 0.f)
				want += unspent / bp;
		}
	}
	// The tech seat's lab also makes the hands its allies' upgrades are short of (TUNE_TEAM_TECH).
	const float up = float(UpgradeHandsWant()) + TeamTechOwed();
	if (up > want)
		want = up;
	const int have = CeilingConsHome() + CeilingInFlightHome();   // apex-patch (local) 229 review: an outpost's own advanced constructors do not fill home's floor
	return (float(have) < want) ? (int(want) - have) : 0;
}

// Army metal ORDERED but not yet standing. gOwnCount counts FINISHED units and
// an order takes a whole lag window to become visible, so without this every
// slot of a batch -- and every election inside the lag window -- prices against
// the same gap and buys it over again.
// TWO KINDS OF AA ANSWER TWO QUESTIONS. Ground AA defends the ground it stands
// on; only a fighter denies the airspace and makes the raids stop. Counted as
// one role, 21,000 metal of mobile AA closed the gap and the fighters were
// never bought (apexearth: "not making enough anti-air to convince them to
// stop. We should have fighters").
void AASplit(bool flyer, float tIn, float vIn, float& out rTarget, float& out rValue)
{
	rTarget = tIn;
	rValue = vIn;
	const float fShare = ai.GetTunable("apex_aa_fighter_share", TUNE_AA_FIGHTER_SHARE);
	const float escort = Air::CoverDemandM();
	if (fShare > 0.f) {
		float airPart = rTarget - escort;
		if (airPart < 0.f)
			airPart = 0.f;
		const float fTgt = airPart * fShare + escort;
		if (flyer) {
			const float wingF = (ai.GetTunable("apex_wing_build", TUNE_WING_BUILD) > 0.f) ? Air::WingFighterWantM() : 0.f;
			rTarget = (wingF > fTgt) ? wingF : fTgt;
			rValue = Air::FighterMetalHeld();
			if (Air::FspFull())
				rTarget = rValue;   // apex-patch (local) 188: a quiet sky with the guard and the soak held has no fighter gap (the ground share below is untouched: it does not take it over)
		} else {
			rTarget -= fTgt;
			rValue -= Air::FighterMetalHeld();
		}
		if (rTarget < 0.f)
			rTarget = 0.f;
		if (rValue < 0.f)
			rValue = 0.f;
	} else if (!flyer) {
		rTarget -= escort;
	}
	if (!flyer && AatOn()) {
		const float t = rValue + AatGroundShortM();
		if (t > rTarget)
			rTarget = t;
	}
}

// Frame-memoised per hull: FighterMetalHeld walks the def table.
int gAAGapAt = -1;
array<float> gAAGap = {0.f, 0.f};
// TUNE_REZ_LIFE: a rez bot banks its share of the wreck stream for as long as
// it lives, and the fleet's own death rate says how long that is; it pays for
// itself only past its cost. The medic half is cut by the same life over its
// fill window.
int gNextRezLifeLog = 0, gRezLifeN = 0, gRezLifeCut = 0;
float RezLifeGain(int d, float eatPs, float medicG, float hFill, float hRez)
{
	const float h = (hRez > 1.f) ? hRez : 900.f;
	const float costM = Catalog::gCostM[d];
	float fleetM = costM;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int o = own[i];
		if ((gOwnCount[o] > 0) && Catalog::gRezzer[o])
			fleetM += float(gOwnCount[o]) * Catalog::gCostM[o];
	}
	const float lostPs = Military::RezLostRateM();
	float life = h;
	if ((lostPs > 0.f) && (fleetM / lostPs < life))
		life = fleetM / lostPs;
	const float wreck = eatPs * life - costM;
	float medicK = (hFill > 1.f) ? (life / hFill) : 1.f;
	if (medicK > 1.f)
		medicK = 1.f;
	const float medic = medicG * medicK;
	float g = (wreck > medic) ? wreck : medic;
	if (g < 0.f)
		g = 0.f;
	++gRezLifeN;
	if (g <= 0.01f)
		++gRezLifeCut;
	if (ai.frame >= gNextRezLifeLog) {
		gNextRezLifeLog = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: rezlife-stat t=" + ai.teamId
			+ " lostPs=" + formatFloat(lostPs, "", 0, 2)
			+ " fleetM=" + int(fleetM)
			+ " life=" + int(life) + "/" + int(h)
			+ " eat=" + formatFloat(eatPs, "", 0, 2)
			+ " wreckNet=" + int(wreck)
			+ " medic=" + int(medic) + "/" + int(medicG)
			+ " gain=" + int(g)
			+ " priced=" + gRezLifeN + " cut=" + gRezLifeCut);
	}
	return g;
}

float AARoleGap(bool flyer, float armyT)
{
	if (gAAGapAt != ai.frame) {
		gAAGapAt = ai.frame;
		gAAGap[0] = -1e9f;
		gAAGap[1] = -1e9f;
	}
	const uint k = flyer ? 1 : 0;
	if (gAAGap[k] < -1e8f) {
		const int r = int(Unit::Role::AA.type);
		float t, v;
		AASplit(flyer, RoleTarget(r, armyT), RoleValue(r), t, v);
		gAAGap[k] = t - v;
	}
	return gAAGap[k];
}

float ArmyInFlightM()
{
	// The metal a queued unit turns into army within the fill window, not its
	// price tag: a Korgoth (29,000) and a Juggernaut (20,000) queued on one
	// gantry read as 49k of army held the instant they were ordered, the
	// ~98k target was met on paper, and every line -- the second gantry
	// included -- cut its whole slate as gap0 for four minutes at 1,000 m/s.
	const float fillS = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	return Brain::PendArmyMWithin((fillS > 1.f) ? fillS : 180.f);
}

// Why the last ConOrderFor call declined. The facqueue logs it when a line
// comes back with nothing: an election that orders nothing is idle factory
// time, and until this existed the reason was invisible.
string gNoOrder = "";

// The last draw's ranked list, so a line whose election ran out of slice after
// one order can fill the rest of its window from the same distribution
// (measured: every nano'd lab on the seat idle 80% of the game at one order
// per 10 s election, ConOrderFor 16-79 ms a call).
array<int> gRedrawDef;
array<float> gRedrawV;
array<float> gRedrawGain;
bool gRedrawEb = false;
array<float> gLookRaw;
float gRedrawSum = 0.f;
float gRedrawObsM = 0.f;
float gRedrawUpM = 0.f;
int gRedrawFac = -1;
int gRedrawAt = -1;

// BUILD POWER IS BOUGHT IN TWO AUCTIONS THAT NEVER COMPETE: the factory buys
// constructors and the want market buys lathes, so a constructor's share of the
// build-power gap has never been priced against the cheaper way to buy the same
// thing. A nano turret is 200 build power for 210 metal; a T2 ground
// constructor is 180 for 430, and it walks to the work and stands on the cell
// we wanted to build on (apexearth 2026-09-23).
float gBestLatheBPM = -1.f;

// THE FASTEST HAND WE CAN FIELD. A lathe delivers its build power from the
// moment it stands; a hand delivers its own only while it is AT the work, and
// a ground constructor moves at 33-36 against an aircraft's 192-208
// (apexearth 2026-09-23: ground hands "are too slow for scaling properly").
// Measured against the quickest builder we own, so it is a ratio the game
// supplies rather than a number chosen here.
float gFastBuilder = -1.f;

float FastestBuilderSpeed()
{
	if (gFastBuilder > 0.f)
		return gFastBuilder;
	float top = 0.f;
	const array<int>@ _own21 = OwnedDefs();
	for (uint _oi21 = 0; _oi21 < _own21.length(); ++_oi21) {
		const uint cd = uint(_own21[_oi21]);
		const int di = int(cd);
		if ((gOwnCount[cd] <= 0) || !Catalog::gMobile[di] || !Catalog::gBuilder[di])
			continue;
		if (Catalog::gSpeed[di] > top)
			top = Catalog::gSpeed[di];
	}
	if (top > 0.f)
		gFastBuilder = top;
	return top;
}

// THE CHEAPEST SOURCE OF A SQUAD SENSOR, over every def any of our builders
// can make. The support need is "a radar per squad", which is one question for
// the fleet -- but it is priced per FACTORY, so a gantry that can only build
// T3 answered it with a 1,250-metal drone carrier while a radar bot costs a
// fraction of that (apexearth, watching: the drone carriers "were 90%
// useless"). A carrier reads as a sensor at all because its weapons are its
// drones, so the unarmed test above passes it.
float gCheapSupM = -1.f;
float gCheapJamM = -1.f;

float CheapestSupportM(bool isJam)
{
	float memo = isJam ? gCheapJamM : gCheapSupM;
	if (memo > 0.f)
		return memo;
	float best = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !Catalog::gMobile[d] || Catalog::gBuilder[d])
			continue;
		if (Catalog::gSurfT[d] + Catalog::gAirT[d] >= 0.01f)
			continue;
		if (isJam ? !Catalog::gJammer[d] : !Catalog::gRadar[d])
			continue;
		const float m = Catalog::gCostM[d];
		if (m <= 1.f)
			continue;
		if ((best <= 0.f) || (m < best))
			best = m;
	}
	if (best > 0.f) {
		if (isJam)
			gCheapJamM = best;
		else
			gCheapSupM = best;
	}
	return best;
}

float BestLatheBPPerM()
{
	// Never cache a zero: availability is frame-dependent and an early scan
	// would latch the ratio off forever.
	if (gBestLatheBPM > 0.f)
		return gBestLatheBPM;
	float topBPM = 0.f;
	for (int ld = 1; ld <= Catalog::gDefCount; ++ld) {
		if (!Catalog::gAvailable[ld] || !IsLatheDef(ld))
			continue;
		const float lm = Catalog::gCostM[ld];
		if (lm <= 1.f)
			continue;
		const float lr = Catalog::gBuildPower[ld] / lm;
		if (lr > topBPM)
			topBPM = lr;
	}
	if (topBPM > 0.f)
		gBestLatheBPM = topBPM;
	return topBPM;
}

int gLabBest = -1;
bool LabBestOn()
{
	if (gLabBest < 0)
		gLabBest = (ai.GetTunable("apex_lab_best", TUNE_LAB_BEST) > 0.f) ? 1 : 0;
	return (gLabBest > 0) || ProduceFocus();
}

int gAocOn = -1;
bool ArmyOneCurrencyOn()
{
	if (gAocOn < 0)
		gAocOn = (ai.GetTunable("apex_army_one_currency", TUNE_ARMY_ONE_CURRENCY) > 0.f) ? 1 : 0;
	return gAocOn > 0;
}

CCircuitDef@ RedrawFor(CCircuitUnit@ fac, int slot)
{
	// A redraw reuses this election's prices; under the best-priced pick it would only repeat the first unit.
	if ((fac is null) || (gRedrawAt != ai.frame) || (gRedrawFac != int(fac.id))
		|| (gRedrawSum <= 0.f) || LabBestOn())
		return null;
	uint h = uint(ai.frame) * 2654435761 + uint(fac.id) * 40503
			+ uint(slot) * 2246822519;
	h ^= (h >> 13);
	float roll = float(h % 10000) / 10000.f * gRedrawSum;
	uint pick = 0;
	bool hit = false;
	for (uint ci = 0; ci < gRedrawV.length(); ++ci) {
		roll -= gRedrawV[ci];
		if (roll <= 0.f) {
			pick = ci;
			hit = true;
			break;
		}
	}
	if (!hit && (gRedrawObsM + gRedrawUpM > 0.f)) {
		if (roll > gRedrawUpM)
			++gLoDefer;
		else
			++gUkNone;
		return null;
	}
	const int pd = gRedrawDef[pick];
	float pv = gRedrawV[pick];
	float pg = (pick < gRedrawGain.length()) ? gRedrawGain[pick] : 0.f;
	if (Air::IsLookDef(pd) && (pg > 0.f)
		&& (ai.GetTunable("apex_flow_e_bill", TUNE_FLOW_E_BILL) > 0.f)) {
		const float fillS = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
		const float now = LookGainNow(pd, fillS, gRedrawEb);
		const float then = (pd < int(gLookRaw.length())) ? gLookRaw[pd] : 0.f;
		if (now <= 0.f)
			return null;
		const float k = (then > 0.f) ? (now / then) : 1.f;
		if (k < 1.f) {
			pv *= k;
			pg *= k;
		}
	}
	if ((FreeMetalFlow() <= 0.5f) && (gWantEmaV > 0.f)
		&& (pv < gWantEmaV
			* ai.GetTunable("apex_line_floor", TUNE_LINE_FLOOR)))
		return null;
	float vE;
	if (FlowEHeld(fac, pd, pg, pv, vE))
		return null;
	// The batch refill skips the draw's checks, so the caps are asked again
	// here: it took a capped fleet to 47/40.
	if (Catalog::gMobile[pd] && Catalog::gBuilder[pd]) {
		const bool advHand = Catalog::gAdvHand[pd] && (ConTierHave(1) > ConTierHave(2));
		if (Catalog::gRezzer[pd] ? (RezFleetHave() >= RezFleetCap())
				: ((ConPoolFull(pd))
					|| ConStandsIdle(Catalog::gFlyer[pd], Catalog::gAdvHand[pd] ? 2 : 1)))
			return null;
	}
	if (EcoOnly() && !Catalog::gBuilder[pd] && !(LiftTurretsOn() && IsLiftDef(pd)))
		return null;   // the economy-only benchmark: hands only, every path
	return Catalog::Def(pd);
}

// The line's own ranking, defrank's pattern (his zero-Titan report at
// ~500 m/s: which TERM zeroes a candidate is invisible in every log, and a
// hosted game leaves no infolog to read it from afterwards). One line per
// factory def per minute: every mobile combat candidate with its draw
// weight (v x1000, decide's convention) or the reason it never entered.
array<int> gNextProdRankOf;
int gNextRezLog = 0;

// His ruling 2026-09-26: rez bots stop at max(20, 2% of the lobby's per-player
// maxunits), all rezzer types together, standing plus queued. Not
// GetUnitLimit: BAR's dynamic-maxunits gadget lifts that to ~3,900 in an 8v8.
int gRezCap = -1;
int RezFleetCap()
{
	if (gRezCap < 0) {
		int lim = int(parseInt(string(aiSetupMgr.GetModOptions()["maxunits"])));
		if (lim <= 0)
			lim = 2000;
		gRezCap = (lim / 50 > 20) ? lim / 50 : 20;
	}
	return gRezCap;
}

// Constructors capped like rez bots (apexearth 2026-09-27: "limit those flat
// out the same way we limit rezbots"): a high-bonus economy cannot be spent
// by more hands, and every extra con is lag.
// The cap is per pool: T1 ground, T2+ ground and air constructors each have
// their own, sized by the cap nets (econet.as) from the base.
int ConPoolOf(int d)
{
	if (Catalog::gFlyer[d])
		return 2;
	return Catalog::gAdvHand[d] ? 1 : 0;
}
int ConPoolHave(int pool)
{
	int n = 0;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		const int di = int(d);
		if (Catalog::gMobile[di] && Catalog::gBuilder[di] && !Catalog::gRezzer[di]
			&& (Catalog::gCostM[di] > 1.f) && (ConPoolOf(di) == pool)
			&& !Catalog::Def(di).IsRoleAny(Unit::Role::COMM.mask))
			n += gOwnCount[d] + Brain::PendAnyOf(di);
	}
	return n;
}
int ConPoolCap(int pool)
{
	return int(ceil(float(RezFleetCap()) * ((pool == 2) ? gAirCapMul : gConCapMul)));
}
bool ConPoolFull(int d)
{
	const int pool = ConPoolOf(d);
	return ConPoolHave(pool) >= ConPoolCap(pool);
}
// The floors obey the same cap: they skipped it, 74-235 cons against 40 at +50 and 143-232 in his 11-14 game.
// apex-patch (local) 268: SEA-SEAT CONSTRUCTOR CAP (spec docs/superpowers/specs/2026-12-22-apex-sea-seats-design.md section 17,
// user "Cap at BARb level"). A sea seat's shipyard is its only plant, so the whole plain constructor floor (about 26 hands)
// came out of the yard ahead of warships: 15-37 sea constructors and 13-35% of metal, against BARb's 5-7 and 5-6%. For
// the whole game (live fix: 260's hold released at 7 min and the yard went back to 26-30 cons) the floor orders a walking constructor from a yard only while ConsOwnedAny + in flight is
// below apex_sea_con_cap (TUNE 8; 0 = off); the yard then falls through to the draw. The T2 floor, the first-hand rule,
// 260's sea-con opening and the draw are untouched.
// ACCEPTED: a sea seat whose constructors die below the cap rebuilds them through the floor as before.
// ACCEPTED: priced (draw) constructors can still exceed the cap. Impact: a few more when the draw values them.
int gSeaConCapN = 0;
int gSeaConCapLogAt = -999999;
bool SeaConCapped(CCircuitUnit@ sccFac, bool sccWalker)
{
	const int sccCap = int(ai.GetTunable("apex_sea_con_cap", TUNE_SEA_CON_CAP));
	if ((sccCap <= 0) || !sccWalker || (sccFac is null) || !SeaSeat())   // 268 live fix: the whole game, not only under the hold (the hold released at 7 min)
		return false;
	const int sccFid = int(sccFac.circuitDef.id);
	if ((PlantClass(sccFid) != PC_WATER) || !PlantMakesShips(sccFid))
		return false;
	const int sccHave = ConsOwnedAny() + ConsInFlightAny();
	if (sccHave < sccCap)
		return false;
	++gSeaConCapN;
	if (ai.frame >= gSeaConCapLogAt) {
		gSeaConCapLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: sea-con-cap t=" + ai.teamId + " have=" + sccHave + " cap=" + sccCap
			+ " skipped=" + gSeaConCapN);
	}
	return true;
}

bool FloorUnderCap(int d)
{
	return (ai.GetTunable("apex_con_floor_cap", 1.f) <= 0.f) || !ConPoolFull(d);
}
int ScoutFleetCap()
{
	float cap = float(RezFleetCap()) * gScoutCapMul;
	if (PersOn())
		cap *= PersScoutCapMul();
	return int(ceil(cap));
}

// A patrol must beat the raider it finds (his 10-13: 98-235 Rovers bought on
// the coverage and screen terms): a scout patrols nothing. Raiders keep it.
bool PatrolFodder(int d)
{
	const CCircuitDef@ cd = Catalog::Def(d);
	if (EarlyBallOn())   // pawn and grunt carry "scout" as an attribute, which the loader adds as a role
		return Catalog::gRole[d] == int(Unit::Role::SCOUT.type);
	return (cd !is null) && cd.IsRoleAny(Unit::Role::SCOUT.mask);
}

// THE SCOUT FLEET GROWS WITH THE WAR (his 10-13: "in the late game a swarm is
// delightfully distracting for enemy fire - early game we definitely don't need
// a ton of these"; docs/doctrine.md: late, fodder runs at their base for vision and
// distraction). The screen term buys scouts while their metal is under a share
// of the army -- two for sight at least -- and stops there.
const float SCOUT_ARMY_SHARE = 0.05f;
int gScreenHaveAt = -1;
bool gScreenRoom = true;
bool ScreenFleetRoom()
{
	if (gScreenHaveAt == ai.frame)
		return gScreenRoom;
	gScreenHaveAt = ai.frame;
	float have = 0.f, cheapest = 1e9f;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		if (!IsLateScout(int(d)))
			continue;
		const float c = Catalog::gCostM[int(d)];
		if (Catalog::gAvailable[int(d)] && (c > 0.f) && (c < cheapest))
			cheapest = c;
		have += float(gOwnCount[d] + Brain::PendAnyOf(int(d))) * c;
	}
	float capM = SCOUT_ARMY_SHARE * ArmyValue();
	if ((cheapest < 1e9f) && (capM < 2.f * cheapest))
		capM = 2.f * cheapest;
	gScreenRoom = have < capM;
	return gScreenRoom;
}
// Constructors as a share of our mobile units, for the nets.
float gConShareVal = 0.f;
int gConShareAt = -100000;
float ConShare()
{
	if (ai.frame - gConShareAt < 2 * SECOND)
		return gConShareVal;
	gConShareAt = ai.frame;
	int all = 0;
	const array<int>@ own = OwnedDefs();
	for (uint k = 0; k < own.length(); ++k)
		if (Catalog::gMobile[own[k]])
			all += gOwnCount[own[k]];
	gConShareVal = (all > 0) ? (float(ConFleetHave()) / float(all)) : 0.f;
	return gConShareVal;
}
// The defs that count as the constructor fleet: properties of the def, read once.
array<int> gConFleetDefs;
bool gConFleetDefsSet = false;
int ConFleetHave()
{
	if (!gConFleetDefsSet && (gOwnCount.length() > 1)) {
		gConFleetDefsSet = true;
		for (uint d = 1; d < gOwnCount.length(); ++d) {
			const int di = int(d);
			if (Catalog::gMobile[di] && Catalog::gBuilder[di] && !Catalog::gRezzer[di]
				&& (Catalog::gCostM[di] > 1.f)
				&& !Catalog::Def(di).IsRoleAny(Unit::Role::COMM.mask))
				gConFleetDefs.insertLast(di);
		}
	}
	int n = 0;
	for (uint k = 0; k < gConFleetDefs.length(); ++k) {
		const int di = gConFleetDefs[k];
		n += gOwnCount[di] + Brain::PendAnyOf(di);
	}
	return n;
}

// No new constructor while one we own stands idle (apexearth 2026-09-27:
// "don't make constructors when we aren't even using the ones we have").
// ...of the same KIND: an idle bot con cannot do an air con's job, and it held
// the eco seat's lost air cons unreplaced (his watch 2026-09-28: four air
// cons, all on one build, while the team overflowed 114k).
// ...and of at least the same TIER: an idle T1 hand cannot do a T2 hand's job,
// and blocked every advanced constructor while basic ones stood about.
bool ConStandsIdle(bool flyer, int tier = 1)
{
	// apex-patch (local) 107: T2 air constructors are refused only once a quarter of them stand idle (at least one).
	// apex-patch (local) 180: idle means idle for every kind: a builder in the election queue is waiting, not idle, and a
	// kind is refused only once a quarter of it (at least one) is idle (apex_wait_job_s 0 = the old rule)
	const bool bkwIdleQ = ai.GetTunable("apex_wait_job_s", TUNE_WAIT_JOB_S) > 0.f;
	const bool xaN = (flyer && (tier >= 2) && (XaWant() > 0)) || bkwIdleQ;
	int xaIdle = 0, xaAll = 0;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ w = gWorkers[i];
		if ((w is null) || (w.circuitDef is null))
			continue;
		const int wd = int(w.circuitDef.id);
		if (!Catalog::gMobile[wd] || Catalog::gRezzer[wd] || (Catalog::gCostM[wd] <= 1.f)
			|| w.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
			|| (Catalog::gFlyer[wd] != flyer) || ((tier >= 2) && !Catalog::gAdvHand[wd]))
			continue;
		if (xaN)
			++xaAll;
		IUnitTask@ t = w.task;
		if (((t is null) || (t.GetType() == Task::Type::IDLE)) && !(bkwIdleQ && ElecPending(w))) {
			if (!xaN)
				return true;
			++xaIdle;
		}
	}
	if (xaN) {
		int xaNeed = int(ceil(0.25f * float(xaAll)));
		if (xaNeed < 1)
			xaNeed = 1;
		return xaIdle >= xaNeed;
	}
	return false;
}

// apex-patch (local) 180: A MINIMUM THAT GROWS (his 2026-12-20: "even land builders are sparse, they need to keep ecoing").
// Each seat keeps 3 + income / apex_con_min_per land constructors and as many air ones, at most 10 of each; spare hands are
// not subtracted. Below it a plant that can build one orders one, one at a time per kind (the pending order of the kind
// holds the next), through the same gates as the other con floors. Amphibious and sea constructors count as land ones; an
// economy seat (EcoSeatStrict) keeps the air minimum only; the metal bank under 5% waits.
// ACCEPTED: a kind's constructors that cannot take mex jobs (assist-only) are not counted.
int gBkwConAt = -1000, gBkwConLand = 0, gBkwConAir = 0, gBkwConLandPend = 0, gBkwConAirPend = 0;
int gBkwConN = 0, gBkwConNextLog = 0;
int BkwConWant()
{
	const float per = ai.GetTunable("apex_con_min_per", TUNE_CON_MIN_PER);
	if (per <= 0.f)
		return 0;
	const int n = 3 + int(Eco::MInc() / per);
	return (n > 10) ? 10 : n;
}
void BkwConCount()
{
	if (ai.frame - gBkwConAt < 2 * SECOND)
		return;
	gBkwConAt = ai.frame;
	gBkwConLand = 0;
	gBkwConAir = 0;
	gBkwConLandPend = 0;
	gBkwConAirPend = 0;
	for (uint bd = 1; bd < gOwnCount.length(); ++bd) {
		const int bdi = int(bd);
		if (!Catalog::gMobile[bdi] || !Catalog::gBuilder[bdi] || Catalog::gRezzer[bdi] || (Catalog::gCostM[bdi] <= 1.f)
			|| Catalog::Def(bdi).IsRoleAny(Unit::Role::COMM.mask) || IsAssistDef(bdi))
			continue;
		const int bp = Brain::PendAnyOf(bdi);
		if (Catalog::gFlyer[bdi]) {
			gBkwConAir += gOwnCount[bd];
			gBkwConAirPend += bp;
		} else {
			gBkwConLand += gOwnCount[bd];
			gBkwConLandPend += bp;
		}
	}
}
// This plant's constructor d is the one the minimum of its kind orders now.
bool BkwConMinWants(int d)
{
	const int want = BkwConWant();
	if ((want <= 0) || !Catalog::ValidId(d) || !Catalog::gMobile[d] || !Catalog::gBuilder[d] || Catalog::gRezzer[d]
		|| (Catalog::gCostM[d] <= 1.f) || IsAssistDef(d) || Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask))
		return false;
	const bool air = Catalog::gFlyer[d];
	if (!air && EcoSeatStrict())
		return false;
	if ((Eco::MStor() > 0.f) && (Eco::MCur() < 0.05f * Eco::MStor()))
		return false;
	BkwConCount();
	const int have = air ? gBkwConAir : gBkwConLand;
	const int pend = air ? gBkwConAirPend : gBkwConLandPend;
	if ((pend > 0) || (have >= want))
		return false;
	// the best hand of the line takes it, unless the kind stands at under half its minimum
	return HandIsBest(d, false) || (have * 2 < want);
}
void ConMinLog()
{
	if (ai.frame < gBkwConNextLog)
		return;
	gBkwConNextLog = ai.frame + 60 * SECOND;
	BkwConCount();
	const int want = BkwConWant();
	AiLog(Factory::T() + "apex: con-min t=" + ai.teamId + " land=" + gBkwConLand + "/" + (EcoSeatStrict() ? 0 : want)
		+ " air=" + gBkwConAir + "/" + want + " pend=" + gBkwConLandPend + "/" + gBkwConAirPend + " ordered=" + gBkwConN);
	gBkwConN = 0;
}

// Constructors of this tier (2 = advanced and above), standing plus queued.
int ConTierHave(int tier)
{
	int n = 0;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		const int di = int(d);
		if (!Catalog::gMobile[di] || !Catalog::gBuilder[di] || Catalog::gRezzer[di]
			|| (Catalog::gCostM[di] <= 1.f) || Catalog::Def(di).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		const int t = Catalog::gAdvHand[di] ? 2 : 1;
		if (t == tier)
			n += gOwnCount[d] + Brain::PendAnyOf(di);
	}
	return n;
}

int RezFleetHave()
{
	int n = 0;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		if (Catalog::gRezzer[d])
			n += gOwnCount[d] + Brain::PendAnyOf(int(d));
	}
	return n;
}

// `slot` is the position in the line's batch: the facqueue asks repeatedly
// until the queue is deep enough, and every ask is priced against a ledger
// that already carries the slots before it.
// Every mobile radar we own and every mobile jammer, whatever def. The demand
// is a pair per squad; counting per def multiplied it by however many sensor
// types the labs happened to offer.
int gNextAllocLog = 0;
int gSupHaveAt = -1;
float gSupRadarN = 0.f;
float gSupJamN = 0.f;
// The strongest mobile radar/jammer radius in the game -- static def data,
// so caching is safe (availability plays no part in a reference).
float gSupRadarRef = -1.f;
float gSupJamRef = -1.f;

float SupRef(bool jam)
{
	if (jam ? (gSupJamRef > 0.f) : (gSupRadarRef > 0.f))
		return jam ? gSupJamRef : gSupRadarRef;
	float best = 1.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gMobile[d] || Catalog::gBuilder[d])
			continue;
		const float r = jam ? Catalog::gJamR[d] : Catalog::gRadarR[d];
		if (r > best)
			best = r;
	}
	if (jam)
		gSupJamRef = best;
	else
		gSupRadarRef = best;
	return best;
}
void SupportCensus()
{
	if (gSupHaveAt == ai.frame)
		return;
	gSupHaveAt = ai.frame;
	gSupRadarN = 0;
	gSupJamN = 0;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		const int di = int(d);
		if (!Catalog::gMobile[di] || Catalog::gBuilder[di])
			continue;
		if (!Catalog::gRadar[di] && !Catalog::gJammer[di])
			continue;
		if (Catalog::gSurfT[di] + Catalog::gAirT[di] > 0.01f)
			continue;
		// What we OWN plus what we have already SENT for: gOwnCount only counts
		// finished units, so topping up against it re-orders for the whole walk
		// window.
		// CAPABILITY, NOT WARM BODIES (apexearth: "take one more look at the
		// radar planes - i don't see them still... we lack vision"). A
		// Peeper's 730-elmo set counted as one full radar, so three scouts
		// read the quota as filled and the Oracle's demand priced zero
		// forever. Each unit now counts as its share of the best mobile
		// set's radius.
		const float nHave = float(gOwnCount[d] + Brain::PendAnyOf(di));
		if (Catalog::gRadar[di])
			gSupRadarN += nHave * (Catalog::gRadarR[di] / SupRef(false));
		else
			gSupJamN += nHave * (Catalog::gJamR[di] / SupRef(true));
	}
}

// ARMY DEMAND FROM METAL NOTHING ELSE IS SPENDING (apexearth 2026-09-05: "if
// we're crazy rich and aren't empty on metal then we should just keep making
// army. The objective is to win!"). FreeMetalFlow, not OverflowM: the latter
// reports nothing until the bank passes 80% of storage, and the bank never got
// there because the constructors were spending the same free metal on more
// plants -- so a satisfied target idled every line, gantries included, while
// the auction kept buying lines to stand idle beside them.
float RichArmyGapM()
{
	// gMSpareEma, not the raw tick and not FreeMetalFlow. The raw income-pull
	// "calls a fully committed economy idle one tick and starving the next"
	// (want_energy.as:501), and FreeMetalFlow adds the bank as a 60s drawdown,
	// so a 600-metal bank read as free metal at minute 3 and this floor fired
	// through the whole opening. Both were measured: battery trade mean 0.495
	// control -> 0.446 freeflow -> 0.568 raw-tick, con retreats up on two maps
	// in both. The smoothed spare is the same fact without either error.
	TrackIncome();
	const float fillS = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	float m = gMSpareEma * ((fillS > 1.f) ? fillS : 180.f);
	// THE OTHER HALF OF THE BALANCE. The budget corrector steers what
	// CONSTRUCTORS build and this file never consults it, so spare metal
	// becomes army whatever the army row says: measured 0.32 held against a
	// 0.202 target while defence sat at 0.142 against 0.288 with its own
	// multiplier railed at the clamp. Amplifying the starved categories
	// cannot work while the overfed one is not on the scale.
	return m;
}


// Spare metal becomes army only while we out-build them (apexearth 2026-09-25,
// Koom 8v8: our army led theirs while they out-earned us 2x). The economy
// signal we have for them is the structure metal we have seen; ours is the
// team's own, summed across allies.
const string TV_ASSETS = "apexAssetsM";
// HOW MUCH OF THEIR HALF WE HAVE LOOKED AT: the metal spots on their half that
// were in our sight within the ghost horizon. One scout's strip over their
// front is not their base; this is the share the unseen estimate gives way to.
array<AIFloat3> gFoeHalfPt;
array<int> gFoeHalfSeen;
void FoeHalfPoll()
{
	if ((gFoeHalfPt.length() == 0) && (gAllSpots.length() > 0)) {
		for (uint s = 0; s < gAllSpots.length(); ++s) {
			if (Military::ForwardFraction(gAllSpots[s]) > 0.5f) {
				gFoeHalfPt.insertLast(gAllSpots[s]);
				gFoeHalfSeen.insertLast(-999999);
			}
		}
	}
	for (uint i = 0; i < gFoeHalfPt.length(); ++i) {
		if (ai.IsPosInLos(gFoeHalfPt[i]))
			gFoeHalfSeen[i] = ai.frame;
	}
}

float FoeHalfCoverage()
{
	if (gFoeHalfPt.length() == 0)
		return 0.f;
	const float horizon = ai.GetTunable("apex_ghost_stale_min", TUNE_GHOST_STALE_MIN) * float(MINUTE);
	int n = 0;
	for (uint i = 0; i < gFoeHalfPt.length(); ++i) {
		if (float(ai.frame - gFoeHalfSeen[i]) < horizon)
			++n;
	}
	return float(n) / float(gFoeHalfPt.length());
}

bool gEcoBehind = true;
int gEcoBehindAt = -999999;
bool EcoBehind()
{
	if (ai.frame < gEcoBehindAt + 30 * SECOND)
		return gEcoBehind;
	gEcoBehindAt = ai.frame;
	ai.PublishTeamValue(TV_ASSETS, gAssetsM);
	float ours = 0.f;
	array<Id>@ mates = ai.GetTeamIds();
	for (uint i = 0; (mates !is null) && (i < mates.length()); ++i)
		ours += ai.ReadTeamValue(int(mates[i]), TV_ASSETS, 0.f);
	if (ours < gAssetsM)
		ours = gAssetsM;
	// BLIND IS NOT AHEAD. Seen structure metal alone read us far ahead of a
	// jammed enemy that out-spent us on economy, and the spare metal went to
	// army while they out-expanded us. What we have not looked at is the
	// mirror of ours (their economy started equal to ours), giving way to what
	// we saw as our eyes cover their half (FoeHalfCoverage).
	// ...and an enemy that is not fielding army is putting it into economy (his
	// 2026-09-29): what they have not shown us as army, out of a total that
	// mirrors ours, is theirs as structures.
	const float seen = aiEnemyMgr.GetEnemyStructCost();
	const float stale = 1.f - FoeHalfCoverage();
	float est = ours + Military::TeamArmyCost() - Military::EnemyArmyCost();
	if (est < ours)
		est = ours;
	float theirs = seen;
	if (est > seen)
		theirs = seen + (est - seen) * stale;
	gEcoBehind = (theirs >= ours);
	AiLog("apex: ecoside t=" + ai.teamId + " ours=" + int(ours) + " theirs=" + int(theirs)
		+ " seen=" + int(seen) + " est=" + int(est) + " stale=" + formatFloat(stale, "", 0, 2)
		+ " behind=" + (gEcoBehind ? 1 : 0));
	return gEcoBehind;
}

// THE SPAM LINE (his 10-24, the smart BARb he watched: "a factory set up to send units to the enemy base, and then
// they just make the spam units out of that factory"). In the spam phase the seat's first T1 land plant makes only
// its fastest fodder per metal; Military::SpamSend sends each one off. Past our T2 that plant is otherwise outgrown,
// so this is its idle capacity; the scout cap does not bind it.
int gSpamFacId = -1;
int gSpamFacAt = -1;
int gSpamDefLog = -1;
CCircuitDef@ SpamLineDef(CCircuitUnit@ fac)
{
	// only once a T2 LAND plant makes the ground army: a seat whose T2 was an air plant gave its one land lab to spam
	// and built no ground army from minute 15 to 45 (his watch game, 10-24)
	// none in the eco test (his 11-22 watch: ~2k metal of spam in an eco-only game)
	if (EcoOnly() || !Military::SpamSendOn() || !Military::SpamPhase() || (TopOwnLandPlantTier() < 2)
		|| (fac is null) || (fac.circuitDef is null))
		return null;
	if (ai.frame >= gSpamFacAt) {
		gSpamFacAt = ai.frame + 10 * SECOND;
		gSpamFacId = -1;
		for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
			CCircuitUnit@ f = Factory::gFacUnits[fi];
			if ((f is null) || (f.circuitDef is null))
				continue;
			const int fd = int(f.circuitDef.id);
			if ((PlantClass(fd) != PC_LAND)
				|| ((Factory::userData[fd].attr & (Factory::Attr::T2 | Factory::Attr::T3)) != 0))
				continue;
			if ((gSpamFacId < 0) || (int(f.id) < gSpamFacId))
				gSpamFacId = int(f.id);
		}
	}
	if (int(fac.id) != gSpamFacId)
		return null;
	const array<int>@ bo = Catalog::gBuildsList[int(fac.circuitDef.id)];
	int best = -1;
	float bestV = 0.f;
	for (uint i = 0; i < bo.length(); ++i) {
		const int d = bo[i];
		if (!Catalog::ValidId(d) || !Catalog::gAvailable[d] || (Catalog::gDps[d] <= 0.f)
			|| (Catalog::gCostM[d] <= 0.f) || !Military::IsFodder(Catalog::Def(d)))
			continue;
		const float v = Catalog::gSpeed[d] / Catalog::gCostM[d];
		if (v > bestV) {
			bestV = v;
			best = d;
		}
	}
	if (best < 0)
		return null;
	if (best != gSpamDefLog) {
		gSpamDefLog = best;
		AiLog(Factory::T() + "apex: spam-line t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + int(fac.id)
			+ " makes " + Catalog::Def(best).GetName());
	}
	return Catalog::Def(best);
}

//------------------------------------------------------------------------------
// apex-patch (local) 214 (spec docs/superpowers/specs/2026-12-21-apex-float-aggression-design.md D3): THE FLOAT CYCLES. While the seat
// floats (want_energy.as FloatOn), once a T2 plant stands, every T1 land plant builds each armed land unit it can make in turn (the
// units are sent into an enemy base by hooks.as SpamSend), every T1 shipyard its armed subs, its AA ship and its two dearest armed
// ships (the fleet and the sub packs take them), and every hover plant its armed hovers (hover raid packs, raid.as). A constructor, a
// resurrection unit, a scout or an unarmed unit the normal rules want is built in between.
// ACCEPTED: a plant of the cycle ignores the army gap and the unit rotation; the cycle is the order while it floats.
//------------------------------------------------------------------------------
array<int> gFcyKind;      // per plant def id: 1 + kind (0 not worked out yet); kind 0 none, 1 T1 land, 2 T1 shipyard, 3 hover plant
array<int> gFcyHov;       // per def id: 1 + (hover ? 1 : 0), 0 not worked out yet
array<int> gFcyCur;       // per plant (unit id): the next place in its cycle
int gFcyLogAt = 0;

bool FcyIsHover(int fcD)
{
	if (int(gFcyHov.length()) <= Catalog::gDefCount)
		gFcyHov.resize(uint(Catalog::gDefCount + 1));
	if (gFcyHov[uint(fcD)] == 0)
		gFcyHov[uint(fcD)] = IsHoverDef(fcD) ? 2 : 1;
	return gFcyHov[uint(fcD)] == 2;
}

// an armed fighting unit that does not fly, fixed by its def alone (no availability or reach)
bool FcyArmedAny(int fcD)
{
	return Catalog::ValidId(fcD) && Catalog::gMobile[fcD] && !Catalog::gBuilder[fcD] && !Catalog::gRezzer[fcD]
		&& !Catalog::gFlyer[fcD] && !Catalog::gKamikaze[fcD] && (Catalog::gDps[fcD] > 0.f) && (Catalog::gCostM[fcD] > 0.f);
}

// ...and it hits ground
bool FcyArmedShape(int fcD)
{
	return FcyArmedAny(fcD) && Catalog::gHitsLand[fcD] && (Catalog::gSurfDps[fcD] > 0.f);
}

// the armed land unit a T1 land plant cycles and SpamSend sends in: not a hover (the packs take those) and not a boat
bool FcyLandShape(int fcD)
{
	return FcyArmedShape(fcD) && !Catalog::gFloater[fcD] && !Catalog::gSub[fcD] && (DefTier(fcD) == 1) && !FcyIsHover(fcD);
}

// hooks.as SpamSend: this finished unit goes into an enemy base because its seat floats
bool FcySends(const CCircuitDef@ fcCd)
{
	return (fcCd !is null) && FloatOn() && FcyLandShape(int(fcCd.id));
}

// 1 a T1 land plant, 2 a T1 shipyard, 3 a hover plant (most of its armed units hover), 0 none
int FcyKind(int fcFd)
{
	if (!Catalog::ValidId(fcFd) || Catalog::gMobile[fcFd] || (Catalog::gBuildsList[fcFd].length() == 0))
		return 0;
	if (int(gFcyKind.length()) <= Catalog::gDefCount)
		gFcyKind.resize(uint(Catalog::gDefCount + 1));
	if (gFcyKind[uint(fcFd)] != 0)
		return gFcyKind[uint(fcFd)] - 1;
	int fcHov = 0;
	int fcAll = 0;
	const array<int>@ fcB = Catalog::gBuildsList[fcFd];
	for (uint fcI = 0; fcI < fcB.length(); ++fcI) {
		if (!FcyArmedShape(fcB[fcI]))
			continue;
		++fcAll;
		if (FcyIsHover(fcB[fcI]))
			++fcHov;
	}
	int fcK = 0;
	if (AirPlant(fcFd))
		fcK = 0;   // a seaplane platform or an air plant is not a cycle plant
	else if ((fcHov > 0) && (2 * fcHov >= fcAll))
		fcK = 3;
	else if (PlantTier(fcFd) == 1) {
		if (PlantClass(fcFd) == PC_WATER)
			fcK = 2;
		else if ((PlantClass(fcFd) == PC_LAND) && !AirPlant(fcFd))
			fcK = 1;
	}
	gFcyKind[uint(fcFd)] = fcK + 1;
	return fcK;
}

// the defs this plant cycles now, in build-list order (ships: subs, then the AA ship, then the two dearest armed ships)
array<int> FcyList(int fcFd, int fcKind)
{
	array<int> fcOut;
	const array<int>@ fcB = Catalog::gBuildsList[fcFd];
	int fcAa = -1, fcTop1 = -1, fcTop2 = -1;
	for (uint fcI = 0; fcI < fcB.length(); ++fcI) {
		const int fcD = fcB[fcI];
		if (!FcyArmedAny(fcD) || !Catalog::gAvailable[fcD] || ReachDead(fcD))
			continue;
		if (fcKind == 1) {
			if (!FcyArmedShape(fcD))
				continue;
			if (FcyLandShape(fcD))
				fcOut.insertLast(fcD);
		} else if (fcKind == 3) {
			if (FcyArmedShape(fcD) && FcyIsHover(fcD))
				fcOut.insertLast(fcD);
		} else if (Catalog::gSub[fcD]) {
			fcOut.insertLast(fcD);
		} else if (Catalog::gFloater[fcD]) {
			if (Catalog::gRole[fcD] == int(Unit::Role::AA.type)) {
				if ((fcAa < 0) || (Catalog::gCostM[fcD] > Catalog::gCostM[fcAa]))
					fcAa = fcD;
			} else if ((fcTop1 < 0) || (Catalog::gCostM[fcD] > Catalog::gCostM[fcTop1])) {
				fcTop2 = fcTop1;
				fcTop1 = fcD;
			} else if ((fcTop2 < 0) || (Catalog::gCostM[fcD] > Catalog::gCostM[fcTop2])) {
				fcTop2 = fcD;
			}
		}
	}
	if (fcAa >= 0)
		fcOut.insertLast(fcAa);
	if (fcTop1 >= 0)
		fcOut.insertLast(fcTop1);
	if (fcTop2 >= 0)
		fcOut.insertLast(fcTop2);
	return fcOut;
}

CCircuitDef@ FcyOrder(CCircuitUnit@ fcFac, int fcLine, int fcSlot)
{
	if ((fcFac is null) || (fcFac.circuitDef is null) || !FloatOn() || EcoOnly())
		return null;
	const int fcFd = int(fcFac.circuitDef.id);
	const int fcKind = FcyKind(fcFd);
	if (fcKind == 0)
		return null;
	// the cycles start once a T2 plant stands, as the spam line did (SpamPhase); the land cycle needs the send to run
	if (fcKind == 1) {
		if (!Military::SpamSendOn() || !Military::SpamPhase() || (TopOwnLandPlantTier() < 2))
			return null;
	} else if ((TopOwnLandPlantTier() < 2) && (TopOwnWaterPlantTier() < 2)) {
		return null;
	}
	if (HardEStall() || (Brain::YardSlot(fcFac.id) >= 0) || (Perf::LagSeverity() > 0.f))
		return null;
	// the seat's own base is under a raid (197): the units defend, normal production
	if (Military::RhfOn() && Military::gRsqLive && (Military::gRsqRank == 1))
		return null;
	const array<int> fcL = FcyList(fcFd, fcKind);
	const int fcId = int(fcFac.id);
	if ((fcL.length() == 0) || (fcId < 0))
		return null;
	// what the normal rules want and the cycle leaves alone: a constructor, a rez unit, a scout, an unarmed unit, and a forced
	// order (anti-air, an owed anti-nuke or stockpile unit)
	CCircuitDef@ fcOwn = ConOrderT3(fcFac, fcLine, fcSlot);
	if (fcOwn !is null) {
		const int fcOd = int(fcOwn.id);
		if (Catalog::gBuilder[fcOd] || Catalog::gRezzer[fcOd] || (Catalog::gDps[fcOd] <= 0.f) || IsLateScout(fcOd)
			|| (Catalog::gRole[fcOd] == int(Unit::Role::AA.type)) || Catalog::gAntiNuke[fcOd] || Catalog::gStock[fcOd])
			return fcOwn;
	}
	if (fcId >= int(gFcyCur.length()))
		gFcyCur.resize(uint(fcId + 1024));
	const int fcPick = fcL[uint(gFcyCur[uint(fcId)] % int(fcL.length()))];
	++gFcyCur[uint(fcId)];
	if (ai.frame >= gFcyLogAt) {
		gFcyLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: float-cycle t=" + ai.teamId + " " + fcFac.circuitDef.GetName() + " #" + fcId + " kind=" + fcKind
			+ " pick=" + Catalog::Def(fcPick).GetName() + " of=" + fcL.length());
	}
	return Catalog::Def(fcPick);
}

// THE SPAM LAB KEEPS WHAT ONLY IT MAKES: its own pick first; a rez bot or a constructor keeps the order (the T1 bot
// lab is often the only source of both), anything else is spam
CCircuitDef@ ConOrderFor(CCircuitUnit@ fac, int line, int slot)
{
	if (fac is null)
		return null;
	{   // apex-patch (local) 214: a seat that floats cycles its T1 land / sea / hover plants (above)
		CCircuitDef@ fcyDef = FcyOrder(fac, line, slot);
		if (fcyDef !is null)
			return fcyDef;
	}
	CCircuitDef@ sp = SpamLineDef(fac);
	if (sp is null)
		return ConOrderT3(fac, line, slot);
	CCircuitDef@ own = ConOrderT3(fac, line, slot);
	if ((own !is null) && (Catalog::gRezzer[int(own.id)] || Catalog::gBuilder[int(own.id)])
		&& !OtherPlantMakes(fac, int(own.id)))
		return own;
	return sp;
}

// Another standing plant of ours makes what `own` is (a rez bot, or a constructor of its tier or lower): the spam lab
// is not the only source (12-09 Altored: the vehicle plant made 41 constructors from minute 15 while the spam lab
// stopped for 25 rez bots and 20 constructors; spam stalled minutes 16-21).
bool OtherPlantMakes(CCircuitUnit@ fac, int own)
{
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null) || (f.id == fac.id))
			continue;
		const array<int>@ bo = Catalog::gBuildsList[int(f.circuitDef.id)];
		for (uint i = 0; i < bo.length(); ++i) {
			const int d = bo[i];
			if (!Catalog::ValidId(d) || !Catalog::gAvailable[d] || !Catalog::gMobile[d])
				continue;
			if ((Catalog::gRezzer[own] ? Catalog::gRezzer[d] : (Catalog::gBuilder[d] && !Catalog::gRezzer[d])) && (DefTier(d) <= DefTier(own)))
				return true;
		}
	}
	return false;
}

//------------------------------------------------------------------------------
// apex-patch (local) 153 (spec docs/superpowers/specs/2026-12-19-apex-unit-rotation-design.md): UNIT ROTATION (user 2026-12-19:
// "bots need to be able to rotate across the different units and use them ... have that system degrade the value of a unit
// once it's built, and increase the value when not built"). Each combat unit's final price at a plant is multiplied by a
// per-seat freshness: the cap while never ordered, times the drop on every order (floored), regained lazily per whole minute.
//------------------------------------------------------------------------------
array<float> gRotFresh;   // stored freshness per def id, valid where gRotSeen
array<int> gRotAt;        // frame of the def's last order
array<bool> gRotSeen;
dictionary gRotLogAt;

bool RotateOn()
{
	return ai.GetTunable("apex_rotate", TUNE_ROTATE) > 0.f;
}

void RotateInit()
{
	if (int(gRotFresh.length()) > Catalog::gDefCount)
		return;
	gRotFresh.resize(Catalog::gDefCount + 1);
	gRotAt.resize(Catalog::gDefCount + 1);
	gRotSeen.resize(Catalog::gDefCount + 1);
}

// a unit that fights for the army: not a constructor, rezzer, scout, anti-nuke, radar, jammer or kamikaze; a transport has
// no weapon and so no dps
bool RotateCombat(int rcD)
{
	if (!Catalog::ValidId(rcD) || !Catalog::gMobile[rcD] || (Catalog::gDps[rcD] <= 0.f))
		return false;
	if (Catalog::gBuilder[rcD] || Catalog::gRezzer[rcD] || Catalog::gAntiNuke[rcD] || Catalog::gStock[rcD]
		|| Catalog::gRadar[rcD] || Catalog::gJammer[rcD] || Catalog::gKamikaze[rcD])
		return false;
	return !Catalog::Def(rcD).IsRoleAny(Unit::Role::SCOUT.mask | Unit::Role::COMM.mask);
}

// the freshness of a def now: the cap if never ordered, else the stored value plus the gain per whole minute
float RotateFresh(int rfD)
{
	RotateInit();
	const float rfCap = ai.GetTunable("apex_rotate_cap", TUNE_ROTATE_CAP);
	if ((rfD < 0) || (rfD >= int(gRotSeen.length())) || !gRotSeen[uint(rfD)])
		return rfCap;
	const float rfV = gRotFresh[uint(rfD)]
		+ ai.GetTunable("apex_rotate_gain", TUNE_ROTATE_GAIN) * float((ai.frame - gRotAt[uint(rfD)]) / MINUTE);
	return (rfV < rfCap) ? rfV : rfCap;
}

// the price multiplier of a candidate: a counter (anti-air) is never delayed by rotation
float RotateMul(int rmD)
{
	if (!RotateOn() || !RotateCombat(rmD) || (Catalog::gRole[rmD] == int(Unit::Role::AA.type)))
		return 1.f;
	return RotateFresh(rmD);
}

// one drop per order actually issued at a plant (facqueue.as), counters included
void RotateNoteOrder(CCircuitUnit@ rnFac, const CCircuitDef@ rnDef)
{
	if (!RotateOn() || (rnFac is null) || (rnDef is null))
		return;
	const int rnD = int(rnDef.id);
	if (!RotateCombat(rnD))
		return;
	const float rnWas = RotateFresh(rnD);
	const float rnFloor = ai.GetTunable("apex_rotate_floor", TUNE_ROTATE_FLOOR);
	const float rnNew = rnWas * ai.GetTunable("apex_rotate_drop", TUNE_ROTATE_DROP);
	gRotFresh[uint(rnD)] = (rnNew > rnFloor) ? rnNew : rnFloor;
	gRotAt[uint(rnD)] = ai.frame;
	gRotSeen[uint(rnD)] = true;
	const string rnKey = "" + rnFac.id;
	int rnLast = -1000000;
	gRotLogAt.get(rnKey, rnLast);
	if (ai.frame - rnLast < 60 * SECOND)
		return;
	gRotLogAt.set(rnKey, ai.frame);
	// the three freshest combat defs this plant can make
	const array<int>@ rnOwn = Catalog::gBuildsList[int(rnFac.circuitDef.id)];
	int rnT1 = -1;
	int rnT2 = -1;
	int rnT3 = -1;
	float rnV1 = -1.f;
	float rnV2 = -1.f;
	float rnV3 = -1.f;
	for (uint rnI = 0; rnI < rnOwn.length(); ++rnI) {
		const int rnC = rnOwn[rnI];
		if (!Catalog::gAvailable[rnC] || !RotateCombat(rnC))
			continue;
		const float rnF = RotateFresh(rnC);
		if (rnF > rnV1) {
			rnT3 = rnT2;
			rnV3 = rnV2;
			rnT2 = rnT1;
			rnV2 = rnV1;
			rnT1 = rnC;
			rnV1 = rnF;
		} else if (rnF > rnV2) {
			rnT3 = rnT2;
			rnV3 = rnV2;
			rnT2 = rnC;
			rnV2 = rnF;
		} else if (rnF > rnV3) {
			rnT3 = rnC;
			rnV3 = rnF;
		}
	}
	string rnTop = "";
	if (rnT1 >= 0)
		rnTop += Catalog::Def(rnT1).GetName() + "=" + formatFloat(rnV1, "", 0, 2);
	if (rnT2 >= 0)
		rnTop += "," + Catalog::Def(rnT2).GetName() + "=" + formatFloat(rnV2, "", 0, 2);
	if (rnT3 >= 0)
		rnTop += "," + Catalog::Def(rnT3).GetName() + "=" + formatFloat(rnV3, "", 0, 2);
	AiLog(Factory::T() + "apex: rotate t=" + ai.teamId + " fac=" + rnFac.circuitDef.GetName() + " pick=" + rnDef.GetName()
		+ " fresh=" + formatFloat(rnWas, "", 0, 2) + " top=" + rnTop);
}
// apex-patch (local) 99w: per lab (unit id), the forced order it gave last: 1 anti-air, 2 anti-nuke
dictionary gAnAaLast;

CCircuitDef@ ConOrderForInner(CCircuitUnit@ fac, int line, int slot)
{
	if (fac is null)
		return null;
	{
		CCircuitDef@ askDef = TeamTechAskOrder(fac);
		if (askDef !is null)
			return askDef;
	}
	const double _tPre = Perf::T0();
	WorthDiag();      // self-gated, once, and only when asked for
	LineClassDiag();  // likewise: the class split, once the field is known
	gNoOrder = "";
	if (int(gNextProdRankOf.length()) <= Catalog::gDefCount)
		gNextProdRankOf.resize(Catalog::gDefCount + 1);
	const int prankUid = int(fac.circuitDef.id);
	const bool prankNow = (ai.frame >= gNextProdRankOf[prankUid]);
	string prank = "";
	// Production pays the E-flow discipline too: a factory pumping pawns
	// through a stall both causes it and starves the opening (watched:
	// hard e-stall, a minute without a mex). But once METAL is overflowing
	// the mute is upside down: the engine already throttles a fed line to
	// the energy actually there, while an emptied queue idles the whole
	// lathe fleet AND stops pulling E, hiding the demand the energy market
	// prices generators against. Stock produces straight through its
	// stalls; muted, we read factory duty 38-45% with 28% of all metal
	// made wasted through the decisive midgame (nanofix-s3). eFeedA below
	// still prices the stall into every army gain.
	const bool orcStall = HardEStall() && (OverflowLegacyM() <= 0.5f);   // apex-patch (local) 144: the mute lifts on a full bank, as before
	if (orcStall) {
		if (!OpenRaceOn()) {
			gNoOrder = "e-stall";
			return null;
		}
		OpenRaceNoteStall();
	}
	// A plant whose yard is jammed makes nothing until it clears: every unit
	// it adds stands in the same pen and paths against it.
	if (Brain::YardSlot(fac.id) >= 0) {
		gNoOrder = "yard-jammed";
		return null;
	}
	{   // apex-patch (local) 229: an outpost's own plant orders the constructors its outpost is short of (outpost_mini.as), extra to home's floor
		CCircuitDef@ ombCon = OpoConOrder(fac);
		if (ombCon !is null) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
				+ " -> produce:" + ombCon.GetName() + " (outpost-own)");
			return ombCon;
		}
	}
	// apex-patch (local): THE SCOUT FLOOR -- a plant that makes scouts keeps one of each tier up, ahead of the ranking.
	// ACCEPTED: a lost scout is rebuilt every time, its metal and the plant's time with it.
	if (ai.GetTunable("apex_scout_floor", TUNE_SCOUT_FLOOR) > 0.f) {
		CCircuitDef@ scoutFl = Air::ScoutFloorOrder(Catalog::BuildsOf(int(fac.circuitDef.id)));
		if (scoutFl !is null) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
				+ " -> produce:" + scoutFl.GetName() + " (scout-floor)");
			return scoutFl;
		}
	}
	{   // apex-patch (local) 126: the Isthmus island constructor ship (want_plant.as IlConOrder)
		CCircuitDef@ ilCon = IlConOrder(Catalog::BuildsOf(int(fac.circuitDef.id)));
		if (ilCon !is null) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
				+ " -> produce:" + ilCon.GetName() + " (isth-isle)");
			return ilCon;
		}
	}
	{   // apex-patch (local) 228: the air constructor that claims an Isthmus plateau (plateau.as IplConOrder)
		CCircuitDef@ iplCon = IplConOrder(int(fac.circuitDef.id), Catalog::BuildsOf(int(fac.circuitDef.id)));
		if (iplCon !is null) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
				+ " -> produce:" + iplCon.GetName() + " (isth-plat)");
			return iplCon;
		}
	}
	{   // apex-patch (local) 145: each yard keeps its sea constructors (seabuild.as)
		CCircuitDef@ sbCon = SeaConOrder(fac);
		if (sbCon !is null) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
				+ " -> produce:" + sbCon.GetName() + " (sea-con)");
			return sbCon;
		}
	}
	// apex-patch (local) 99y: the constructor the mobile anti-nuke chain needs (want_plant.as AnConOrder).
	{
		CCircuitDef@ anCon = AnConOrder(Catalog::BuildsOf(int(fac.circuitDef.id)));
		if (anCon !is null) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
				+ " -> produce:" + anCon.GetName() + " (an-con)");
			return anCon;
		}
	}
	// apex-patch (local): the air constructor a T2 air plant needs, while T2 air is owed (Air::T1StrikeBlocked).
	{
		CCircuitDef@ t2Con = Air::T2AirConOrder(Catalog::BuildsOf(int(fac.circuitDef.id)));
		if (t2Con !is null) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
				+ " -> produce:" + t2Con.GetName() + " (t2air-con)");
			return t2Con;
		}
	}
	// THE ESCORT FLOOR, ahead of everything: a constructor working without a
	// guard is a write-off waiting to happen, and the cheapest answer costs a
	// few seconds of one line. It outranks the all-quiet gate and the
	// in-flight gate below -- like the con floor, this is a rule, not a bid,
	// and it self-limits to the number of unescorted workers.
	// (The escort FLOOR that used to return here is gone -- an escort is now a
	// priced candidate in the loop below, like every other product. A floor
	// cannot be out-ranked however cheap the alternative, which is the shape
	// the plan forbids; the gain is EscortGain and the demand still
	// self-limits to the number of unescorted workers.)
	// The T2-con floor outranks the all-quiet gate: "at least 2" is not
	// contingent on there being other demand.
	const int ceilNeed = CeilingConsNeed();
	// The all-quiet gate and the block below asked the same six questions, and
	// each is a walk of the whole def table -- so every one ran twice per order.
	const float upD = UpDemand();
	const bool unlockOn = ai.GetTunable("apex_t2con_unlock", TUNE_T2CON_UNLOCK) > 0.f;
	const float bpGap = BPGap();
	float armyT0 = ArmyTarget();
	float armyVal0 = ArmyValue();
	// apex-patch (local) 196: under attack the eco seat's T3 and heavy-bomber plants get an army share
	const bool ecwPlant = EcoWarPlant(Catalog::BuildsOf(int(fac.circuitDef.id)));
	if (ecwPlant && (armyT0 < EcoWarTarget()))
		armyT0 = EcoWarTarget();
	{
		const float navyShare = NavyShare();
		if (navyShare > 0.f) {
			if (PlantClass(int(fac.circuitDef.id)) == PC_WATER) {
				armyT0 = ArmyTargetFull() * navyShare;
				armyVal0 = NavyValue();
			} else {
				armyT0 *= 1.f - navyShare;
				armyVal0 -= NavyValue();
				if (armyVal0 < 0.f)
					armyVal0 = 0.f;
			}
		}
	}
	const float armyFlight0 = ArmyInFlightM();
	const float armyHave = armyVal0 + armyFlight0;
	const bool ovfHands = OverflowBuysHands();
	const float richGap = RichArmyGapM();
	const float waterGap = WaterArmyGap(int(fac.circuitDef.id));
	const bool t3sxOvf = T3sxOverflow() && !EcoRoleGrowing();   // apex-patch (local) 181: overflowing metal builds army at every plant, also with the target met
	const bool flgOn = FloatOn();   // apex-patch (local) 214: a seat that floats makes every plant work (the gate, the yield, the gap floor, the skips below)
	if (!t3sxOvf && !flgOn && (ceilNeed <= 0) && !gMexOpen && (upD <= 0.5f) && (bpGap <= 0.5f)
		&& (armyT0 - armyHave <= 0.5f)
		&& (AARoleGap(false, armyT0) <= 0.5f) && (AARoleGap(true, armyT0) <= 0.5f)
		&& (richGap <= 0.5f) && (waterGap <= 0.5f)
		&& !Air::AnswerFighterOwed(Catalog::BuildsOf(int(fac.circuitDef.id)))
		&& (MobAnLabOrder(Catalog::BuildsOf(int(fac.circuitDef.id))) <= 0))   // apex-patch (local) 99q
	{
		gNoOrder = "all-quiet";
		return null;
	}
	const int fid = int(fac.circuitDef.id);
	const array<int>@ prods = Catalog::BuildsOf(fid);
	// apex-patch (local) 99w: with both forced orders owed at one lab they take turns (t3's T2 vehicle plant gave all
	// its decisions to anti-air while 5 mobile anti-nukes were owed)
	const int aad = (AatOn() && !EcoOnly()) ? AatLabOrder(prods) : 0;
	const int mad = !EcoOnly() ? MobAnLabOrder(prods) : MobAnSpareOrder(prods);   // apex-patch (local) 186: an economy seat owes none but may build a spare
	const string aaKey = "" + fac.id;
	bool anTurn = false;
	if ((aad > 0) && (mad > 0) && (ai.GetTunable("apex_an_aa_turns", TUNE_AN_AA_TURNS) > 0.f)) {
		int aaLast = 0;
		gAnAaLast.get(aaKey, aaLast);
		anTurn = (aaLast == 1);
	}
	if (!anTurn) {
		if (aad > 0) {
			gAnAaLast.set(aaKey, 1);
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
				+ " #" + fac.id + " -> produce:" + Catalog::Def(aad).GetName()
				+ " (aa-threat short=" + int(AatGroundShortM()) + ")");
			return Catalog::Def(aad);
		}
	}
	{   // apex-patch (local) 99q: an owed mobile anti-nuke comes before the price ranking
		if (mad > 0) {
			gAnAaLast.set(aaKey, 2);
			MobAnSupplyNoteOrder(mad);   // apex-patch (local) 186: a spare in flight is not ordered again
			const bool madNavy = IsNavyDef(mad);
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
				+ " #" + fac.id + " -> produce:" + Catalog::Def(mad).GetName()
				+ " (mobile-an owed=" + (madNavy ? MobAnOwedNavy() : MobAnOwedLand()) + " have=" + MobAnHave(madNavy) + ")");
			return Catalog::Def(mad);
		}
	}
	// Each product priced, best value ordered. A constructor's gain: the
	// tier-unique upgrade demand it unlocks, at DIMINISHING returns per con
	// already serving (the binary version stopped at exactly one T2 con);
	// plus its worth as mobile build power (overflow capture at its drain);
	// plus the open-spot stream if ground remains to claim.
	const float util = Utilization();
	const float over = bpGap * util;
	const float mobileCeil = OwnedMobileCeil();
	LossDecay();
	float armyGap = armyT0 - armyHave;
	string gapSrc = "target";
	// COVERAGE IS ARMY DEMAND: the light units the base still needs so a
	// guard stands by every building (military/guardposts.as, his "units
	// are cover" ruling). Not a share of income -- what the base's own
	// spread asks for, and it grows with the base, never with a clock.
	float coverShare = 0.f;   // how much of the gap is coverage, 0..1
	{
		const float coverGap = Military::CoverNeedM() - armyFlight0;
		if (coverGap > armyGap) {
			armyGap = coverGap;
			gapSrc = "cover";
		}
		// COVER IS THE FIRST CLAIM ON THE LAB. A proportional share let a
		// big army target drown the coverage need under the role prior
		// (watched: 13 Pawns to 40 Rocko/Hammer with 30 Pawns of cover
		// unmet all game); apexearth: "the first units out of the factory
		// are the light ones... we still need a lot more light units".
		if ((armyGap > 1.f) && (coverGap > 0.f))
			coverShare = 1.f;
	}
	const float fillS = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	const float armyFillS = ArmyFillS();
	// METAL WE FAIL TO SPEND IS ARMY DEMAND (his standing law: the economy
	// is for spending; waste is free army) -- see RichArmyGapM for why the
	// signal is free flow and not the storage-gated overflow.
	// ...UNLESS THE TARGET IS ECONOMY, in which case metal we cannot spend is a
	// shortage of HANDS, not of army -- which is the same thing the ladder's
	// max() says when a step is build-bound rather than feed-bound. The
	// constructor gain below already prices overflow capture, so the metal has
	// somewhere to go.
	float richBal = richGap;
	// Before our own T2 lab stands, spare metal is the T2 lab's, not T1 army
	// (apexearth 2026-09-26: at +100% the T1 window is too short to use).
	// ...and behind them it is the economy's -- unless the economy is not
	// taking it: metal we are throwing away buys army, idle factory time is
	// free (his 2026-09-28, Supreme Isthmus: use the factories and make units
	// instead of leaving them idle; bank 93% and wasting while behind=1).
	// ...and SPARE MONEY GOES INTO THE ECONOMY (apexearth 2026-10-03, again):
	// army takes it only while it is actually being thrown away. The army
	// itself is held at their parity by ArmyFloor.
	// ...EXCEPT AT THE GANTRY (his 11-22: "extra income always should be going into more production of T3"; the gantries
	// of his Talus 7v7 stood idle 130-180 s each at army gap 0 while the bank was not yet spilling): a T3 ground line
	// takes the spare flow whether or not it is being thrown away
	const bool t3Sink = (ai.GetTunable("apex_t3_sink", TUNE_T3_SINK) > 0.f) && (PlantTier(fid) >= 3) && !AirPlant(fid);
	if (((TopOwnPlantTier() < 2) && AdvancedPlantAvailable()) || (!MetalWasting() && !t3Sink))
		richBal = 0.f;
	if ((!ovfHands || t3Sink) && (richBal > armyGap)) {
		armyGap = richBal;
		gapSrc = t3Sink ? "t3sink" : "rich";
	}
	// THE ROLE MEANS IT (apexearth 2026-09-13: the rear specialist "makes no
	// military, focusing on economy"). ArmyTarget reads zero while it grows,
	// but the cover need, the spilled-metal floor and the escort bid all
	// bought army past it -- his watched specialist spent 76k on army against
	// 48k on economy and lost the most metal on its team. While growing, none
	// of those asks; the raid valve (EcoDangerNear) ends the growth instead.
	// ...EXCEPT METAL IT IS THROWING AWAY (his 11-10: "all the excess metal, it better be going into military"; 11-25:
	// "the eco player never seems to get to the point of making army"). In his T1-only Hellas Basin game the eco seat's
	// power sat at 430-490 under a 500 target for 25 minutes with its bank full at 2,000, growing all game and making
	// nothing: the economy it names was out of reach, and the metal it could not spend on economy was wasted, not army.
	const bool ecoGrowing = EcoRoleGrowing();
	if (ecoGrowing && !ecwPlant && (EcoRoleRamp() <= 0.f)) {
		armyGap = (MetalWasting() && !ovfHands) ? richGap : 0.f;   // ArmyTarget already carries the ramp past half the target
		gapSrc = (armyGap > 0.f) ? "ecowaste" : gapSrc;
		coverShare = 0.f;
	}
	// THE BETTER LINES SPEND FIRST. Every factory filled the whole army gap
	// on its own, so a T1 lab kept turning out Hammers at full rate beside a
	// T2 lab against an enemy that was all T2 (Carrot 1v1: 179 T1-lab orders
	// in the last ten minutes at foe tier above1=0.94). This line is left the
	// gap the better lines cannot spend within the fill window at their own
	// build rate -- with one T2 lab that is a few hundred metal, which is what
	// fodder is for; a big gap the T2 lab cannot fill is still T1's to fill.
	// Coverage demand (cheap bodies) is not taken away: the better lines do
	// not make it.
	// ...NOT WHILE METAL IS BEING THROWN AWAY. The better lines' capacity is
	// nameplate, not spend: a full bank is the proof they are not taking it,
	// and yielding to them left every air plant of a team idle at 99% bank
	// (his watch13, 2026-09-28: 677 m/s, one T2 lab building, three idle).
	// ...AND THE GANTRY IS BETTER THAN EVERY LOWER LAB (apexearth 2026-09-29:
	// fewer T2 units once T3 stands, the gantry's output first), whatever its
	// units score per metal. Air plants never yield (apex_air_yield on: they do, and every plant compares on ground-hitting units).
	const bool wasting = MetalWasting();
	const bool spill = wasting && (ai.GetTunable("apex_m_realize", TUNE_M_REALIZE) > 0.f);   // the rich seat spends: drops below stand down
	const bool airLine = AirPlant(fid);
	// apex_air_yield: one rule for every plant, compared on what hits the ground.
	const bool yieldAll = PlantYieldAll();
	if (wasting || t3sxOvf || flgOn) {   // apex-patch (local) 181: overflow ends the yield too; 214: so does floating
		gYieldLog = wasting ? " yield=off(wasting)" : (flgOn ? " yield=off(float)" : " yield=off(overflow)");
	} else if (airLine && !yieldAll) {
		gYieldLog = " yield=off(air)";
	} else {
		const float mine = YieldPPC(fid, yieldAll);
		const int myTier = PlantTier(fid);
		float betterCap = 0.f;
		float plateMps = 0.f, gotMps = 0.f;
		bool gantryUp = false;
		for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
			CCircuitUnit@ f2 = Factory::gFacUnits[fi];
			if ((f2 is null) || (f2.circuitDef is null) || (int(f2.id) == int(fac.id)))
				continue;
			const int f2d = int(f2.circuitDef.id);
			const bool gantryOver = (PlantTier(f2d) >= 3) && (PlantTier(f2d) > myTier) && !AirPlant(f2d) && !airLine;
			if ((YieldPPC(f2d, yieldAll) <= mine) && !gantryOver)
				continue;
			gantryUp = gantryUp || gantryOver;
			// Only the window its own queue leaves free: a gantry holding
			// minutes of T3 orders would take the whole gap from the T2 lab
			// and spend none of it.
			const int l2 = Brain::FQIndex(f2.id);
			const float busy = (l2 >= 0) ? Brain::LineSeconds(l2, f2, false) : 0.f;
			// What it has delivered, not its nameplate: the nameplate counts every
			// nano in reach, shared with this lab, and a gantry with no ring yet.
			// Read 4x its real output across the switch and left T2 idle.
			float rate2 = FacMetalRate(f2);
			plateMps += rate2;
			const float got2 = Brain::LineOutMps(f2.id);
			gotMps += got2;
			if (got2 < rate2)
				rate2 = got2;
			if (busy < fillS)
				betterCap += rate2 * (fillS - busy);
		}
		if ((betterCap > 0.f) || gantryUp) {
			const float coverGapKeep = armyGap * coverShare;
			float left = armyGap - betterCap;
			if (left < coverGapKeep)
				left = coverGapKeep;
			if (left < 0.f)
				left = 0.f;
			if ((gPlan == NG_T3) && gantryUp)
				left = coverGapKeep;   // the team plan: everything but fodder to the gantry
			if (left > coverGapKeep)
				left = coverGapKeep + gTierMixMul * (left - coverGapKeep);
			// The spare-metal sink re-enters as its own gap per candidate, so it
			// yields too, or a full bank kept every T1 lab running beside T2.
			richBal -= betterCap;
			if (richBal < 0.f)
				richBal = 0.f;
			gYieldLog = " yield=" + int(armyGap - left) + " betterCap=" + int(betterCap)
				+ " richLeft=" + int(richBal) + (airLine ? " kind=air" : "");
			if (gantryUp && (ai.frame >= gTierMixLogAt)) {
				gTierMixLogAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: tiermix t=" + ai.teamId + " fac=" + fac.circuitDef.GetName()
					+ " gap=" + int(armyGap) + " keep=" + int(left) + " cover=" + int(coverGapKeep)
					+ " plate=" + NnF(plateMps, 1) + " got=" + NnF(gotMps, 1)
					+ " mineGot=" + NnF(Brain::LineOutMps(fac.id), 1)
					+ " lag=" + NnF(Perf::LagSeverity(), 1) + " v=" + NnF(gTierMixMul, 2));
			}
			armyGap = left;
		} else {
			gYieldLog = airLine ? " yield=0 betterCap=0 kind=air" : "";
		}
	}
	if (waterGap > armyGap) {
		armyGap = waterGap;
		gapSrc = "water";
	}
	// apex-patch (local) 181: a lower land lab over its share of the metal delivered takes no army unit, but the cover gap and the raid
	// answer (RaidGapM below) stay open; while metal overflows every plant is owed army worth its own build rate over the fill window.
	// ACCEPTED: the energy rules still decide what is built while metal overflows.
	const bool t3sxHold = !t3sxOvf && !flgOn && !airLine && T3sxHolds(fid);   // apex-patch (local) 214: not while floating
	if (t3sxHold) {
		float t3sxKeep = Military::CoverNeedM() - armyFlight0;
		if (t3sxKeep < 0.f)
			t3sxKeep = 0.f;
		if (armyGap > t3sxKeep) {
			armyGap = t3sxKeep;
			gapSrc = "t3share";
		}
		richBal = 0.f;
		gYieldLog += " t3share=hold";
	} else if (t3sxOvf || flgOn) {   // apex-patch (local) 214: floating is overflow for every plant, a gantry or not
		const float t3sxFloor = FacMetalRate(fac) * armyFillS;
		if (armyGap < t3sxFloor) {
			armyGap = t3sxFloor;
			gapSrc = "overflow";
		}
	}
	// UNDER LAG, FEWER AND BIGGER UNITS (apexearth 2026-10-03: "if we see the FPS
	// in the game below 30, can we just make less T2 units and focus only on the
	// T3 units? We can still make airplanes"). A T1 line makes no army; a T2 line
	// keeps only what the top tier does not deliver -- the yield above, at its
	// measured output (his 09-29: fewer T2 once T3 stands, never none; 10-10: the
	// zeroed T2 left too few units on the field). No spare-metal sink, no cover.
	if (!airLine && (Perf::LagSeverity() > 0.f) && (PlantTier(fid) < TopGroundPlantTier())) {
		if (PlantTier(fid) < 2)
			armyGap = 0.f;
		richBal = 0.f;   // the spilled-metal sink bought Mammoths past the cut
		coverShare = 0.f;
		gapSrc = (armyGap > 0.f) ? "lagkeep" : "lag";
	}
	// The eco role no longer DISCOUNTS army production -- it removes army from
	// this player's target (ArmyTarget returns 0 while growing), so armyGap is
	// already zero here and a second multiplier would apply the same rule
	// twice. What the role still changes is WHICH unit the late budget buys:
	// the quality bias further down.
	const float roleMul = 1.f;
	// THE STAKE (apexearth 2026-08-23): "all the value we have built up will
	// be lost if we have insufficient army." Under-matched, a unit's worth
	// scales with EVERYTHING we own -- expected loss = total value x defeat
	// probability -- tapering to normal at parity. One modeled weight.
	float stakeMul = 1.f;
	int rezDef = -1, rezHave = 0;
	float rezRestore = 0.f, rezStream = 0.f, rezCap = 0.f, rezEat = 0.f;
	float pLineSum = 0.f;
	int pLineN = 0;
	{
		const float aT0 = armyT0;
		if ((aT0 > 1.f) && (armyGap > 0.f)) {
			// Towers lighten the stake, but only LOCALLY (apexearth): static
			// defense standing in the core counts toward the army at an
			// immobility discount; a remote mex sentry defends its patch,
			// not the base.
			float coreStaticM = 0.f;
			if (gFarmSet) {
				for (uint sd2 = 0; sd2 < gProtUnit[PROT_DEF].length(); ++sd2) {
					if (gProtUnit[PROT_DEF][sd2] is null)
						continue;
					const AIFloat3 sp2 = gProtPos[PROT_DEF][sd2];
					if ((sp2.distance2D(gFarmPos) < 1200.f)
						|| (Base::gAnchorSet && (sp2.distance2D(Base::gAnchor) < 1200.f)))
						coreStaticM += Catalog::gCostM[gProtDefId[PROT_DEF][sd2]];
				}
			}
			const float lightened = armyGap - coreStaticM
					* ai.GetTunable("apex_static_guard", TUNE_STATIC_GUARD);
			const float effGapS = (lightened > 0.f) ? lightened : 0.f;
			const float deficit = effGapS / aT0;
			stakeMul = 1.f + deficit
					* ((gAssetsM + armyVal0) / aT0)
					* ai.GetTunable("apex_stake_weight", TUNE_STAKE_WEIGHT);
			if (stakeMul > 8.f)
				stakeMul = 8.f;
		}
	}
	// BUILD POWER IS A CLOSED LOOP (his standing ruling, unapplied here):
	// a new pair of hands is worth the feed it can get, and the upgrade
	// stream a con unlocks queues behind the same starved feed once the
	// fleet outnumbers what income keeps fed. Measured (his watched loss):
	// armacv v=146 at income 52 m/s -- the line spent 9 of 25 orders on
	// T2 cons while the army was funded at 0.15, and at the end more metal
	// stood in constructors than in living army.
	float feedRoom = 1.f;
	float starterNeed = 0.f;
	{
		// HANDS ARE LATHE, AND A NANO IS A HAND. Counted as constructors
		// against income/drain, the forecast licensed 260 cons at 1,231 m/s
		// and saw no turret at all (his eco seat: "100 advanced land cons...
		// we should use a lot more nano turrets, and a lot less
		// constructors"). BPCapacity is the same fleet in metal/s, turrets
		// at face value and walkers at their measured discount.
		const float hands = Eco::MInc()
				* ai.GetTunable("apex_con_feed_headroom", TUNE_CON_FEED_HEADROOM);
		const float ownedHands = BPCapacity();
		starterNeed = hands;
		// No need is no room -- not full room, which is what the old guard
		// read when the need was under half a hand (measured: starters=0.5
		// room=1.00 on the seat).
		feedRoom = 0.f;
		if ((hands > 0.5f) && (hands > ownedHands))
			feedRoom = (hands - ownedHands) / hands;
		// A PREDICTION THAT THE WASTE REFUTES. The line above forecasts how many
		// lathes the income can keep fed and caps hands there. Overflow is the
		// measurement that says the forecast is wrong: we are throwing metal
		// away WITH the hands we have, so those hands cannot spend it whatever
		// the formula predicts. Measured on the economy-only board -- bank
		// pegged at the storage cap from minute 6, 46.6% of all metal produced
		// wasted by minute 10, and feedRoom holding constructor production at
		// exactly zero on ten builders.
		//
		// Floored at the share of income nothing is spending, so it is
		// self-cancelling: the moment the metal is being spent the floor is zero
		// again and the forecast governs. NOT gated on a full bank -- see
		// SlackFrac. Only while the target is economy; elsewhere the unspent
		// metal already has somewhere to go (the army sink above), which is what
		// hid this.
		// ...whatever the target: with 200 m/s spilling the hands cannot be
		// "already enough" (measured: room=0 against over=67-242 for ten
		// minutes, no constructor bought).
		{
			const float slack = SlackFrac();
			if (feedRoom < slack)
				feedRoom = slack;
		}
	}
	// T1 AIR ARMY ENDS AT T2 (apexearth: "We need to stop making T1 air army
	// when we have T2 available"): armed fliers from a basic air plant price
	// out once our own advanced air plant stands -- the same metal buys the
	// advanced airframe. Builders and unarmed scouts keep flowing.
	bool t1AirMute = false;
	if ((PlantClass(fid) == PC_AIR) && (PlantTier(fid) == 1)) {
		const array<int>@ _own22 = OwnedDefs();
		for (uint _oi22 = 0; _oi22 < _own22.length(); ++_oi22) {
			const uint ad = uint(_own22[_oi22]);
			const int adi = int(ad);
			if ((gOwnCount[ad] <= 0) || Catalog::gMobile[adi]
				|| (Catalog::gBuildsList[adi].length() == 0))
				continue;
			if ((PlantClass(adi) == PC_AIR) && (PlantTier(adi) >= 2)) {
				t1AirMute = true;
				break;
			}
		}
	}
	// Best power-per-cost this line can produce, for normalizing army bids.
	float linePPC = 0.f;
	for (uint i = 0; i < prods.length(); ++i) {
		const int d = prods[i];
		if (!Catalog::gAvailable[d] || !Catalog::gMobile[d]
			|| Catalog::gBuilder[d] || (Catalog::gPower[d] <= 1.f)
			|| Catalog::gKamikaze[d])
			continue;
		const float ppc = UnitCore(d);
		if (ppc > linePPC)
			linePPC = ppc;
	}
	// PROPORTIONAL DRAW, not argmax: a persistent 10% price edge under
	// winner-take-all became 29 cons and zero army from a vehicle lab
	// (measured, ladder t001) -- the same lesson the old Brain's roulette
	// carved into project memory. Candidates weight by value.
	array<int> candDef;
	array<float> candV;
	array<float> candGain;
	float sumV = 0.f;
	int best = -1;
	float bestV = 0.f;
	float bestGain = 0.f;
	Perf::Add("prod.pre", _tPre);
	const double _tProds = Perf::T0();
	// Two fleet counts the candidate loop below used to re-walk the whole def
	// table for, once per candidate. Negative means "not taken yet".
	int landT1 = -1;
	float claimers = -1.f;
	const float bdhKeep = Brain::BudgetHoldKeep(Brain::BUILDPOWER);
	// EVERYTHING BELOW IS THE SAME ANSWER FOR EVERY CANDIDATE. PatrolShort
	// alone walks the whole def table twice and was called twice per
	// candidate; RoleTarget/RoleValue walk it once each per candidate.
	const float tPatrolMiss = PatrolMiss();   // the cover and screen terms saturate on this half alone
	const float tFoeSpeed = FoeSpeedCap();
	const float tShRaidW = SmallHardRaidW();
	const bool ebOn = EarlyBallOn();
	const bool ebLogNow = ebOn && !AirPlant(fid) && EarlyBallPpcDue(int(fac.id));
	array<uint> ebIdx;
	array<float> ebNoV;
	const bool cmOn = CounterMixOn();
	array<uint> cmIdx;
	array<uint> padIdx;
	const bool ecoRoleOn = EcoRoleActive();
	const bool ecoQuietOn = EcoQuiet();
	const bool ecoStrictOn = EcoSeatStrict();
	const float bestExt = BestExtract();
	const float incA = Eco::MInc();
	const float tLineBite = ai.GetTunable("apex_line_bite", TUNE_LINE_BITE);
	const float tSpeedWorth = ai.GetTunable("apex_speed_worth", TUNE_SPEED_WORTH);
	const float tCoverWorth = ai.GetTunable("apex_cover_worth", TUNE_COVER_WORTH);
	const float tLosWorth = ai.GetTunable("apex_los_worth", TUNE_LOS_WORTH);
	const float tScreenWorth = ai.GetTunable("apex_screen_worth", TUNE_SCREEN_WORTH);
	const float tEcoArmyMinM = ai.GetTunable("apex_eco_army_min_m", TUNE_ECO_ARMY_MIN_M);
	const float tEcoConKeep = ai.GetTunable("apex_eco_con_keep", TUNE_ECO_CON_KEEP);
	const float tRezUtil = ai.GetTunable("apex_rez_util", TUNE_REZ_UTIL);
	const float tSquadM = ai.GetTunable("apex_squad_m", TUNE_SQUAD_M);
	const float tIntelRate = ai.GetTunable("apex_intel_rate", TUNE_INTEL_RATE);
	const float tWaterPct = ai.GetTunable("apex_water_pct", TUNE_WATER_PCT);
	const float uBudget = incA * ai.GetTunable("apex_unit_afford_s", TUNE_UNIT_AFFORD_S);
	const bool aoeOn = AoeOn();
	const float tWDps = aoeOn ? ai.GetTunable("apex_worth_dps", TUNE_WORTH_DPS) : 0.f;
	const float aoeOwnV = aoeOn ? AoeOwnValue() : 0.f;
	AoeStatLog(armyT0);
	// The energy-feed throttle reads two economy scalars and nothing about the
	// candidate at all.
	float eFeedA = 1.f;
	{
		const float eI = Eco::EInc();
		const float eP = Eco::EPull();
		if ((eP > 1.f) && (eI < eP))
			eFeedA = eI / eP;
	}
	// Lazily taken, because the branch that needs each one may never be
	// reached: negative (or -2 for the int) means "not taken yet".
	int escShort = -2;
	float escGain = -1.f;
	float supSquads = -1.f;
	float supAdvArmy = -1.f;
	float floatVal = -1.f;
	int amphBan = -1;
	int nmCapD = -2;   // apex-patch (local) 105: this yard's flagship, taken when first needed
	int consNeedA = -1;
	float bpProt = -1.f;
	// RoleTarget and RoleValue are per ROLE, and a line offers far more
	// candidates than roles. Linear over at most a handful of entries.
	array<int> rcRole;
	array<float> rcTgt;
	array<float> rcVal;
	// Metal first takes only army above its share: no window of weakness (his 2026-10-05).
	const bool metalPath = MetalPathStarved() && (armyHave >= armyT0) && (Military::ProtectMult() <= 1.f);
	int rezFleet = -1;
	int conFleet = -1;
	for (uint i = 0; i < prods.length(); ++i) {
		const int d = prods[i];
		if (!Catalog::gAvailable[d] || !Catalog::gMobile[d])
			continue;
		// The def's own cap (behaviour.json "limit"): the Tick's screen axis
		// out-prices every pawn, and its config says five.
		// A screen class counts its recent dead against the limit too: the
		// standing count never reached it while the lab replaced every flea
		// that died at its post.
		// ...and its queued orders, or the cap leaks by the queue depth.
		// Radars and jammers are unarmed too, but not screen: the Ticks' dead
		// filled their cap of two with none standing.
		const int screenDead = ((Catalog::gPower[d] <= 1.01f)
					&& !Catalog::gRadar[d] && !Catalog::gJammer[d])
				? int(Military::ScreenLostM() / ((Catalog::gCostM[d] > 1.f) ? Catalog::gCostM[d] : 1.f))
				: 0;
		if ((Catalog::gLimit[d] > 0) && (Catalog::gLimit[d] < 1000000)
			&& (gOwnCount[d] + Brain::PendAnyOf(d) + screenDead >= Catalog::gLimit[d])) {
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":limit";
			continue;
		}
		// apex-patch (local) 188: a quiet sky with the guard and the soak held buys no fighter, by any route
		if (Air::IsFighterDef(d) && Air::FspFull()) {
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":fspfull";
			continue;
		}
		if (Catalog::gRezzer[d]) {
			if (rezFleet < 0)
				rezFleet = RezFleetHave();
			if (rezFleet >= RezFleetCap()) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":rezcap";
				continue;
			}
		} else if (Catalog::gBuilder[d] && Catalog::gMobile[d]) {
			// A DRY MAP BUYS NO AMPHIBIOUS HANDS while the line has land ones (his
			// 10-13: "why do we make beavers"): BuildsOf is in def order, so the
			// floor took armbeaver -- 65% longer to build -- before armcv every time.
			if (Catalog::gAmphib[d] && !Catalog::gFlyer[d] && !MapHasWater()) {
				bool landCon = false;
				for (uint q = 0; (q < prods.length()) && !landCon; ++q) {
					const int qd = prods[q];
					landCon = (qd != d) && Catalog::gAvailable[qd] && Catalog::gBuilder[qd]
						&& Catalog::gMobile[qd] && !Catalog::gAmphib[qd] && !Catalog::gFlyer[qd]
						&& (Catalog::gAdvHand[qd] == Catalog::gAdvHand[d]);
				}
				if (landCon) {
					if (prankNow)
						prank += " " + Catalog::Def(d).GetName() + ":dry";
					continue;
				}
			}
			// each tier and the air have their own pool
			if (ConPoolFull(d)) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":concap";
				continue;
			}
			if (ConStandsIdle(Catalog::gFlyer[d], Catalog::gAdvHand[d] ? 2 : 1)) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":conidle";
				continue;
			}
		}
		if (Catalog::gBuilder[d] && ProduceHoldsCons()) {
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":produce";
			continue;
		}
		if (EcoOnly() && !Catalog::gBuilder[d] && !(LiftTurretsOn() && IsLiftDef(d)))
			continue;   // the economy-only benchmark: hands only
		if (ecoStrictOn && !EcoSeatFacKeeps(d)) {
			++gEsFacRef;
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":ecoseat";
			continue;
		}
		if (Air::IsBomberDef(d) && !BombPauseKeeps(d) && BombPauseNow()) {   // apex-patch (local) 113
			BombPauseNote(d);
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":bombpause";
			continue;
		}
		if (Air::IsBomberDef(d) && Air::RefitOn()) {   // apex-patch (local) 99p: fighters first after a raid
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":refit";
			continue;
		}
		// Metal first: the unlock in flight takes the feed (guards.as).
		// ...except the fleet where our land is cut off: every yard builds
		// fighting ships from the start (his ruling 2026-09-28). A recon scout is
		// eyes, not army: without it the behind-test reads a jammed base as small.
		// ...and a fighter their seen air is beating us for is the answer to it, not army above its share (his 10-24:
		// "we don't seem to react to enemy air with enough fighters"; his v0.4.0 game, minute 12: want 1,324 of fighters
		// against their raid, 0 owned, armfig refused "metalpath" while the T2 lab went up).
		if (metalPath && !Catalog::gBuilder[d] && !Air::IsLookDef(d)
			&& !((Catalog::gFloater[d] || Catalog::gSub[d]) && LandLocked())
			&& !(Air::IsFighterDef(d) && (Air::EveryFighterGainFor(d, 180.f) > 0.f))
			&& !(Air::IsFighterDef(d) && Air::NaEscortOn() && (Air::EscortFighterGainFor(d, 180.f) > 0.f))
			&& !(Air::IsFighterDef(d) && Air::RefitOn())) {   // apex-patch (local) 99p
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":metalpath";
			continue;
		}
		// Not lifted by a full bank (the spill exception below is for ground lines a tier behind): a basic air plant beside
		// an advanced one ordered 147 T1 fighters in ten minutes of his 10-19 Odderon game, 926 standing at minute 48.
		if (t1AirMute && !Catalog::gBuilder[d] && (Catalog::gPower[d] > 1.f)
			&& !((ai.GetTunable("apex_wing_build", TUNE_WING_BUILD) > 0.f) && Air::WingShort(d))
			&& !(Air::IsFighterDef(d) && Air::RefitOn()))   // apex-patch (local) 99p
			continue;
		// THE WING'S LOOK: an air scout bought for what seeing their economy
		// adds to the first bomber's price (Air::LookGainFor). A second demand
		// beside the support one below, not instead of it.
		if (!Catalog::gBuilder[d] && Air::IsLookDef(d)) {
			// The wanted-look trips are max'd, not summed: the watch and the
			// wing's look are themselves registered as looks.
			const float gainLk = Air::LookGainFor(d, fillS);
			const float gainW = ebOn ? EarlyBallScoutGain(d, fillS) : Air::WatchGainFor(d, fillS);
			const float gainTrip = Military::LookBuyGain(d, fillS);
			float gainL = (gainLk > gainW) ? gainLk : gainW;
			string why = (gainW > gainLk) ? ":watch(v" : ":look(v";
			if (gainTrip > gainL) {
				gainL = gainTrip;
				why = ":trip(v";
			}
			if (int(gLookRaw.length()) <= d)
				gLookRaw.resize(d + 1);
			gLookRaw[d] = gainL;
			gainL *= roleMul;
			if (gainL > 0.f) {
				const float vL = gainL / Catalog::gCostM[d];
				candDef.insertLast(d);
				candV.insertLast(vL);
				candGain.insertLast(gainL);
				sumV += vL;
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + why + formatFloat(vL, "", 0, 3) + ")";
			}
		}
		// THE WANTED LOOKS, on the ground: a scout bought for the trip no
		// scout we have can fly (Military::LookBuyGain), under the fleet cap.
		if (!Catalog::gBuilder[d] && (Military::LookScoutOf(d) == 2)
			&& (ScoutFleetHave() < RezFleetCap())) {
			const float gainG = Military::LookBuyGain(d, fillS) * roleMul;
			if (gainG > 0.f) {
				const float vG = gainG / Catalog::gCostM[d];
				candDef.insertLast(d);
				candV.insertLast(vG);
				candGain.insertLast(gainG);
				sumV += vG;
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":trip(v" + formatFloat(vG, "", 0, 3) + ")";
			}
		}
		// THE SCOUT FLIGHT: planes massed to see their base (Air::FlightGainFor).
		if (!Catalog::gBuilder[d] && Air::IsFlightDef(d) && !(ebOn && Air::IsLookDef(d))) {
			const float gainF = Air::FlightGainFor(d, fillS) * roleMul;
			if (gainF > 0.f) {
				const float vF = gainF / Catalog::gCostM[d];
				candDef.insertLast(d);
				candV.insertLast(vF);
				candGain.insertLast(gainF);
				sumV += vF;
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName()
						+ ":flight(v" + formatFloat(vF, "", 0, 3) + ")";
			}
		}
		// THE WING'S ESCORT: fighters the lead's wave waits for.
		if (Air::IsFighterDef(d)) {
			const float gainE = (Air::EscortFighterGainFor(d, fillS) + Air::SoakFighterGainFor(d, fillS)   // apex-patch (local) 100
					+ (Air::EveryOn() ? Air::EveryFighterGainFor(d, fillS) : Air::HuntFighterGainFor(d, fillS))) * roleMul;
			if (gainE > 0.f) {
				candDef.insertLast(d);
				candV.insertLast(gainE);
				candGain.insertLast(gainE);
				sumV += gainE;
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName()
						+ ":escortf(v" + formatFloat(gainE, "", 0, 3) + ")";
			}
		}
		if (!Catalog::gBuilder[d] && IsLiftDef(d)) {
			const float gainT = LiftGainFor(d, fillS) * roleMul;
			if (gainT > 0.f) {
				const float vT = gainT / Catalog::gCostM[d];
				candDef.insertLast(d);
				candV.insertLast(vT);
				candGain.insertLast(gainT);
				sumV += vT;
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName()
						+ ":lift(v" + formatFloat(vT, "", 0, 3) + ")";
			}
			continue;
		}
		// SUPPORT: mobile eyes and static-cover. One radar and one jammer per
		// squad that can actually take one (apexearth: "we only need up to 2 of
		// these per squad that we have"); attachment is the military layer's,
		// production is ours.
		//
		// AN ARMED UNIT IS ARMY. gRadar/gJammer also flag anything carrying
		// radarDistance > 900 or jam > 100, which is a Commando, a Phantom and
		// a battleship -- priced here they never entered the army market at
		// all, and each one drew its own copy of the demand below.
		// THE FLEET'S OWN EYES AND JAMMER (his 2026-09-28: "put a radar jammer
		// on them"). Where our land is cut off, a ship carrying radar/sonar --
		// armed or not, the Herring is both -- or a jammer is fleet support,
		// sized on our navy, one each per squad of ships.
		const bool navySup = IsNavyDef(d) && Catalog::gMobile[d] && (NavyShare() > 0.f)
				&& ((Catalog::gRadarR[d] > 0.f) || (Catalog::gJamR[d] > 100.f))
				&& !(NmOn() && NmArmed(d));   // apex-patch (local) 105: an armed ship is army
		if (Catalog::gMobile[d] && !Catalog::gBuilder[d]
			&& (navySup || ((Catalog::gSurfT[d] + Catalog::gAirT[d] < 0.01f)
				&& (Catalog::gRadar[d] || Catalog::gJammer[d]))))
		{
			if (Catalog::gFlyer[d] && Air::ScoutsDie())
				continue;
			SupportCensus();
			const bool isJamS = navySup ? (Catalog::gJamR[d] > 100.f) : !Catalog::gRadar[d];
			const float haveS = navySup ? NavySupportCount(isJamS)
					: (isJamS ? gSupJamN : gSupRadarN);
			// THE DEMAND IS SQUADS, AND IT IS ONE QUESTION PER CLASS.
			// It was AdvArmyValue/squadM asked once per DEF: eight sensor defs
			// each targeting the same fifteen "squads" is a hundred and twenty
			// units, which is what he counted. EscortSquadCount is the live
			// number of groups CSupportTask will actually attach one to.
			const float squadM = tSquadM;
			if (supSquads < 0.f) {
				supSquads = float(int(Military::EscortSquadCount())) + Military::SiegeSupportSlots();
				supAdvArmy = AdvArmyValue();
			}
			const float squads = supSquads;
			float need = supAdvArmy / ((squadM > 1.f) ? squadM : 2000.f);
			if (squads < need)
				need = squads;
			if ((need < 1.f) && (squads >= 1.f))
				need = 1.f;
			if (navySup) {
				const float navyM = NavyValue();
				need = navyM / ((squadM > 1.f) ? squadM : 2000.f);
				if ((need < 1.f) && (navyM > 0.f))
					need = 1.f;
			}
			// One slot, one price: a def that costs many times the cheapest
			// source of the same sensor fills the slot many times worse --
			// among its own kind: a radar bot cannot sail with the fleet.
			if (!navySup
				&& (ai.GetTunable("apex_support_per_metal", TUNE_SUPPORT_PER_METAL) > 0.f)) {
				const float cheapS = CheapestSupportM(isJamS);
				const float mineS = Catalog::gCostM[d];
				if ((cheapS > 0.f) && (mineS > cheapS))
					need *= cheapS / mineS;
			}
			if (ai.frame >= gSupportDiagAt) {
				gSupportDiagAt = ai.frame + 60 * SECOND;
				AiLog("apex: support-diag t=" + ai.teamId + " def="
					+ Catalog::Def(d).GetName()
					+ " cls=" + (isJamS ? "jam" : "radar")
					+ " have=" + formatFloat(haveS, "", 0, 2)
					+ " own=" + gOwnCount[d]
					+ " pend=" + Brain::PendAnyOf(int(d))
					+ " R=" + gSupRadarN + "/J=" + gSupJamN
					+ " need=" + formatFloat(need, "", 0, 2)
					+ " squads=" + int(squads)
					+ " adv=" + formatFloat(supAdvArmy, "", 0, 0));
			}
			if (need <= 0.f)
				continue;
			// WHAT THE NEXT ONE IS WORTH IS THE SQUAD IT FINDS WITHOUT ONE.
			// The old form paid the full shortfall rate below the line and
			// nothing above it, so the tenth bid as hard as the first. Priced
			// per unit on the share of squads still uncovered, it falls with
			// every one bought and reaches zero when every squad has one --
			// not a limit: an escort with no squad to attach to escorts
			// nothing. `need` is the live squad count, so this grows with the
			// army like everything else.
			float uncov = (need - haveS) / need;
			if (uncov > 1.f)
				uncov = 1.f;
			// ...and the candidate EARNS its own share: an Oracle covering
			// three times the ground earns three times the gain, so per
			// cost the real set competes with the scout instead of losing
			// to its price tag.
			const float capW = isJamS
					? (Catalog::gJamR[d] / SupRef(true))
					: (Catalog::gRadarR[d] / SupRef(false));
			const float gainS = (uncov > 0.f)
					? (uncov * squadM * tIntelRate
						/ 60.f * roleMul * capW * (Catalog::gFlyer[d] ? Air::LifeShare(d, fillS) : 1.f))
					: 0.f;
			if (gainS > 0.f) {
				const float vS = gainS / Catalog::gCostM[d];
				candDef.insertLast(d);
				candV.insertLast(vS);
				candGain.insertLast(gainS);
				sumV += vS;
			}
			continue;
		}
		// THE TEAM AIR PLAN'S GUNSHIPS: the team's shortfall against its target, at their return there.
		if (!Catalog::gBuilder[d] && !ecoGrowing && Air::IsGunshipDef(d)) {
			const float gainTa = Air::TairGainFor(d, fillS) * roleMul;
			if (gainTa > 0.f) {
				candDef.insertLast(d);
				candV.insertLast(gainTa);
				candGain.insertLast(gainTa);
				sumV += gainTa;
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":teamair(v" + formatFloat(gainTa, "", 0, 3) + ")";
				continue;
			}
		}
		// THE ASSASSIN'S WING. The air eco-raid is the one demand the army gap
		// cannot express: these bombers are bought to delete an enemy economy in
		// one pass, not to hold a line. Priced per bomber over the whole raid its
		// type would need, so a type requiring a hundred to survive their AA
		// carries that. Nothing here is a gate -- if the raid does not pay, the
		// gain is zero and the line builds OTHER army. A bomber never falls
		// through to the line pricing: it cannot hold ground, and priced there
		// by power-per-cost it flies alone to the stock attack.
		if (!Catalog::gBuilder[d] && Air::IsBomberDef(d)) {
			const float gainB = ecoGrowing ? 0.f : Air::StrikeGainFor(d, fillS, armyGap) * roleMul;
			if (gainB > 0.f) {
				// THE SAME CURRENCY AS THE ARMY BID. The army candidate's
				// value below is its demand RATE (gap over the fill window,
				// scaled by relative quality) -- the cost is multiplied in
				// and divided out again. Dividing the strike rate by cost
				// here priced a Phoenix at v=45.8 beside a Brawler at
				// v=58018 (his 8v8: 159 Hawks, 0 bombers), so the wing only
				// ever grew while the army gap was shut.
				const float vB = gainB;
				candDef.insertLast(d);
				candV.insertLast(vB);
				candGain.insertLast(gainB);
				sumV += vB;
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":wing=" + formatFloat(vB * 1000.f, "", 0, 2);
			} else if (prankNow) {
				prank += " " + Catalog::Def(d).GetName() + ":wing0(" + (ecoGrowing ? "eco-seat" : Air::StrikeWhy(d)) + ")";
			}
			continue;
		}
		// ESCORT: a guard for a worker walking outside safe ground. Priced,
		// not decreed -- see EscortGain. Eligibility stays the military hook's
		// (EscortWorthy), because anything else ordered here would be produced
		// and then refuse the duty.
		Market::EscortFieldCensus();
		// The scout cap binds an escort buy too, or a lab whose every other unit
		// is outgrown buys scouts as escorts without end.
		const bool escCapped = IsLateScout(d) && (ScoutFleetHave() >= ScoutFleetCap());
		if (escCapped && prankNow && EscortWorthy(d))
			prank += " " + Catalog::Def(d).GetName() + ":esc-capped";
		if (!Catalog::gBuilder[d] && EscortWorthy(d) && !ecoGrowing && !Outgrown(d) && !escCapped) {
			if (escShort < -1)
				escShort = EscortShortfall() - gEscSpare;
			if (escShort - EscortInFlight(Catalog::Def(d)) > 0) {
				if (escGain < 0.f)
					escGain = EscortGain(fillS);
				const float gainE = escGain * roleMul;
				if (gainE > 0.f) {
					// on the army bid's footing (rate x power per metal against the
					// line's best); gain / cost put it 1e5 under every army bid
					const float vE = gainE * ((linePPC > 0.f) ? (UnitCore(d) / linePPC) : 1.f);
					candDef.insertLast(d);
					candV.insertLast(vE);
					candGain.insertLast(gainE);
					sumV += vE;
					if (prankNow)
						prank += " " + Catalog::Def(d).GetName()
							+ ":esc=" + formatFloat(vE * 1000.f, "", 0, 2) + "(g" + formatFloat(gainE, "", 0, 2) + ")";
					// NO `continue`. This bid used to END the def's evaluation,
					// so a cheap fast unit left the army market entirely and --
					// unlike :cut, :eco and :gap0 -- said nothing on its way
					// out. EscortWorthy is cheap-and-fast, which is also the
					// definition of a raider, so this branch was silently
					// settling a question the market exists to settle. Both bids
					// stand as candidates now: a def wanted for two jobs has two
					// demands, and the draw weighs them.
				}
			}
		}
		// ARMY: fill the gap, best power-per-cost first, diminishing per
		// copy owned so the mix diversifies by arithmetic, not by table.
		// Overflowing metal keeps the line running past the target: idle
		// factory time is free, and army beats waste (watched: "way too
		// much idle time on our T1 lab").
		if (!Catalog::gBuilder[d]) {
			// A suicide unit's power is one detonation -- ammunition, not
			// standing army ("we're just making tumbleweeds", watched 8v8).
			// It never enters the army market; a munitions want can price
			// it honestly later if ever wanted.
			if (Catalog::gKamikaze[d])
				continue;
			// REZ BOTS classify as non-builders (empty build list), so they
			// land HERE, not the builder branch -- which is why none were
			// ever made (watched, twice). Their gain: the recoverable loss
			// pool plus a standing medic share of the army -- LESS WHAT THE
			// FLEET ALREADY SERVES. The old 1/(1+0.33N) divisor never
			// saturated: at a big game's pool the cutoff sat at ~48,000
			// bots, and apexearth counted 256 on the field ("theres not 256
			// rezbots worth of work to do"). The demand is a STREAM in
			// metal/s; each standing bot serves its work rate times a
			// utilization share (walking, spread wrecks), and a new bot is
			// worth only the remainder, capped by its own rate -- the fleet
			// sizes itself to the work and stops.
			// Priced after the loop, on the line's own scale (see rezwant);
			// a raw m/s here was 1/1000th of a pawn's ticket.
			if (Catalog::gRezzer[d]) {
				rezDef = d;
				rezHave = (int(d) < int(gOwnCount.length())) ? gOwnCount[d] : 0;
				rezCap = Catalog::gBuildPower[d] * LineMetalPerEffort()
						* tRezUtil;
				rezStream = RezRateM();
				// Only the wrecks its hull can reach (his 09-13 report: land
				// reclaim bought rez subs and no navy).
				if (!Catalog::gAmphib[d] && !Catalog::gFlyer[d]) {
					const float wet = Military::WreckWetShare();
					const bool boat = Catalog::gFloater[d] || Catalog::gSub[d];
					// ...and only the repairs it can reach: a boat mends ships,
					// not the land army (his 2026-09-28: rez subs first out of
					// a new yard, priced on our damaged bots).
					float fleet = 0.f;
					if (boat) {
						const float armyV = ArmyValue();
						fleet = (armyV > 1.f) ? (NavyValue() / armyV) : 0.f;
						if (fleet > 1.f)
							fleet = 1.f;
					}
					rezStream = gRezRepairRate * (boat ? fleet : (1.f - fleet))
							+ gRezWreckRate * (boat ? wet : (1.f - wet));
				}
				float unmet = rezStream - float(rezHave) * rezCap;
				if (unmet > rezCap)
					unmet = rezCap;
				// A fleet losing more than it could ever return is not
				// short of bots: the wrecks are under the enemy's guns.
				if (Military::RezLostRateM() >= float(rezHave + 1) * rezCap)
					unmet = 0.f;
				rezEat = (unmet > 0.f) ? unmet : 0.f;
				rezRestore = rezEat * roleMul;
				// apex-patch (local) 189: a fleet short of its resurrection boats asks for one, inside the rez limit
				if (Military::FlzShort() && (Catalog::gFloater[d] || Catalog::gSub[d]) && (rezEat < rezCap)) {
					rezEat = rezCap;
					rezRestore = rezEat * roleMul;
				}
				continue;
			}
		// Until T3-grade units, the quiet rear builds NO army (apexearth);
			// the bar is the cheapest gantry-tier assault (corshiva 1550,
			// read from the defs 2026-07-30). FIGHTERS are the exception
			// once an air lab stands ("we *do* want fighters"): they guard
			// the air-con fleet, sized by the AA target below.
			const bool airGuard = Catalog::gFlyer[d] && (Catalog::gAirT[d] > 0.f);
			if ((roleMul < 1.f) && !airGuard && (Catalog::gCostM[d]
					< tEcoArmyMinM)) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":eco";
				continue;
			}
			// A LOSING TRADE IS NOT A CANDIDATE. The record already discounts
			// a type against its class bar, but a discount on a lab's whole
			// list only reorders the lab's draw; it never removes anything, so
			// the T1 lab kept turning out Hammers at 0.43 metal-for-metal
			// against a T2 field. A type trading under its class bar against
			// what the enemy fields now is dropped outright (apexearth
			// 2026-09-20: "when we see the enemy having Tier 2 units on the
			// field that dominate Tier 1 units ... stop making Tier 1").
			// Fodder and air-only AA are never judged (RecordRaw reads 1 for
			// them), so spam survives -- the cheap body wastes the same fire.
			// A type we have never lost one of has no trade to lose: a 90-metal
			// scratch read the Juggernaut as 0.9997 and dropped it for a game.
			// ...only where they field a tier above it, his ruling's case (most of
			// their identified metal); elsewhere RecordMul prices the record (his
			// 10-13: Flash and Stout dropped while the exempt Rover was bought 165x).
			// ...NOT WHILE METAL IS BEING THROWN AWAY, as the yield above: a losing trade beats none
			// (his 10-18 2v2: a vehicle-only seat at 105 m/s and a full bank built no tanks, all :losing).
			if (nmCapD == -2)
				nmCapD = NmCapital(prods);   // apex-patch (local) 105
			const float nmShort = NmShort(d, nmCapD);
			if ((ai.GetTunable("apex_record_bite", TUNE_RECORD_BITE) > 0.f)
				&& (nmShort <= 0.f)   // apex-patch (local) 105: a kind the fleet is short of is not dropped on its record
				&& !flgOn   // apex-patch (local) 214: a losing trade beats throwing the metal away, at every plant
				&& !(spill && (TopOwnLandPlantTier() - DefTier(d) <= 1))   // rich at T2 masses T1; at T3 it is only unit count (his 10-19: T1 Janus at T3)
				&& (RecordRaw(d) < 1.f)
				&& (ai.RecordCount(Catalog::Def(d), -1) > 0)
				&& (Military::FoeTierAbove(DefTier(d)) > 0.5f)
				&& !BeatsHigherTiers(d))
			{
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":losing";
				continue;
			}
			// A full bank does not bring the outgrown tier back (his 10-19: "fewer stronger units is what I've always
			// advocated for"): lifted, his Odderon army at minute 38 was Thugs, Garpikes and Hammers beside a Krow.
			if (!flgOn && !(spill && (ai.GetTunable("apex_spill_outgrown", TUNE_SPILL_OUTGROWN) > 0.f) && (TopOwnLandPlantTier() - DefTier(d) <= 1)) && Outgrown(d) && !BeatsHigherTiers(d)) {   // apex-patch (local) 214: floating lifts the tier limit
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":outgrown";
				continue;
			}
			if (!flgOn && T3Weak(d, fid, prods)) {   // apex-patch (local) 125: match their heaviest T3; 214: not while floating
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":t3weak";
				continue;
			}
			if (IsLateScout(d) && (ScoutFleetHave() >= ScoutFleetCap())) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":scoutcap";
				continue;
			}
			// The seat's growth owns metal the economy can use, and what its bank
			// spills flows to the teammates at the front.
			const float sinkGap = (ovfHands || ecoGrowing) ? 0.f : (richBal * roleMul);
			float effGap = (armyGap > sinkGap) ? armyGap : sinkGap;
		if (!t3sxHold && (RichLineM() * armyFillS > effGap))   // apex-patch (local) 181: not while held; 148: a rich bank keeps the lines producing, whatever overflow buys (metal: m/s over the fill window)
			effGap = RichLineM() * armyFillS;
		if (!t3sxHold && gRlWaive && (effGap < 1.f + BkSpareM() * armyFillS))   // apex-patch (local) 181: not while held; 148: the idle pass waives the gap test
			effGap = 1.f + BkSpareM() * armyFillS;
			// THE ESCORT GAP IS ARMY GAP (his 10-13: "the flash is a good escort for
			// cons"; "rovers are not good escorts"): an escort-worthy unit bids for
			// the cons short of a guard at its own cost, priced like the rest of
			// the army -- the separate loss-rate bid sat 75x under it.
			if (!t3sxHold && !Catalog::gBuilder[d] && EscortWorthy(d)) {   // apex-patch (local) 181: no army by the escort door while held
				if (escShort < -1)
					escShort = EscortShortfall() - gEscSpare;
				const int owed = escShort - EscortInFlight(Catalog::Def(d));
				if (owed > 0)
					effGap += float(owed) * Catalog::gCostM[d];
			}
			if (!Catalog::gBuilder[d])
				effGap += RaidGapM(d) + Military::SiegeGapM(d);
			// AA is not army (ArmyValue leaves it out): it fills its own role gap
			// even when the ground army is at target or yielded to a better line.
			if (Catalog::gRole[d] == int(Unit::Role::AA.type)) {
				const float aaGap = AARoleGap(Catalog::gFlyer[d], armyT0);
				if (aaGap > effGap)
					effGap = aaGap;
			}
			if ((effGap <= 0.f) || (Catalog::gPower[d] <= 1.f) || (linePPC <= 0.f)) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":gap0";
				continue;
			}
			// The golden metrics, weighted by exponent (market/worth.as).
			// Carries the by-name worth override, the reach-vs-shield bonus
			// and the reach-answers-reach response with it.
			float ppc = UnitPPC(d);
			const float ppcCore = ppc;   // before the sight, screen and afford terms
			gEbPrev = ppc;
			string ebS = "";
			bool ebScr = false;
			// A WEAPON THAT ONLY FIRES INTO WATER answers what FLOATS.
			// Surf/air threat are the DLL's own read of what a def can hit
			// -- a plain torpedo contributes to neither, so a torpedo
			// bomber's whole arsenal reads zero here while gPower (which
			// UnitPPC prices) still counts it at full value: 118 Cormorants
			// at 400 metal, top of the enemy AA's kill table, on a game
			// whose afloat latch never fired. Dry, there is no target at
			// any price; afloat, its gap is the seen floating value, not
			// the land army gap (ships mostly read as land roles in the
			// enemy census, so seen SUB value is the readable floor -- an
			// undercount, never zero when the threat is real).
			if ((Catalog::gSurfT[d] <= 0.01f) && (Catalog::gAirT[d] <= 0.01f)) {
				// A sub hits anything sitting in the water, not only subs.
				if (floatVal < 0.f) {
					const float subsM = Military::EnemyCostOf(Unit::Role::SUB.type);
					const float armyM = Military::EnemyArmyCost();
					floatVal = Military::EnemyAfloat()
							? (((armyM > subsM) ? armyM : subsM) * AnswerShare()) : 0.f;
					// Where our land is cut off their army has to cross the
					// water, so it is afloat by construction; blind, the navy
					// budget stands in (his: "we are not making any submarines").
					if (NavyShare() > 0.f) {
						float wetM = ((armyM > subsM) ? armyM : subsM) * AnswerShare();
						const float navyM = ArmyTargetFull() * NavyShare();
						if (navyM > wetM)
							wetM = navyM;
						if (wetM > floatVal)
							floatVal = wetM;
					}
					// Ships and yards we know of are targets whatever their army ashore weighs.
					const float knownWet = EnemyWetM() * AnswerShare();
					if (knownWet > floatVal)
						floatVal = knownWet;
				}
				if (floatVal <= 1.f) {
					if (prankNow)
						prank += " " + Catalog::Def(d).GetName() + ":h2o";
					continue;
				}
				if (floatVal < effGap)
					ppc *= floatVal / effGap;
			}
			// x0 ON DRY MAPS (apexearth: "amphib should be x0" -- and a
			// tiny pond flips the engine's water flag, so the bar is real
			// water share of the map, ~15%).
			// JUDGE LAND WORTH, NOT THE FLAG (his ruling after prodrank's
			// first catch: the TITAN carries BAR's amphibious flag and was
			// x0 on every dry map -- zero built at 500 m/s). A unit whose
			// core worth stands at or above the field reference pays for
			// its guns, not its waterline; the x0 keeps zeroing only the
			// dedicated crossers, whose mobility premium drags their
			// per-metal worth below it.
			// AA IS NOT A DEDICATED CROSSER. Its core worth sits below the
			// field reference because UnitCore weighs dps the mean is
			// ground-dominated by, and an AA unit's guns only answer air --
			// so the x0 above caught the ONLY two mobile AA bots we own
			// (armjeth, armaak) on every dry map, all game, however much air
			// was overhead. Measured: `armjeth:amph` / `armaak:amph` on every
			// prodrank line of a 25-minute game that lost energy and mexes to
			// bombers. The rule keeps zeroing crossers; it stops zeroing the
			// answer to the thing crossing overhead.
			const CCircuitDef@ amphDef = Catalog::Def(d);
			const bool amphIsAA = (amphDef !is null)
					&& amphDef.IsRoleAny(Unit::Role::AA.mask);
			if (Catalog::gAmphib[d] && !amphIsAA && (UnitCore(d) < 1.f)) {
				if (amphBan < 0) {
					float lp = aiTerrainMgr.GetLandPercent();
					if (lp <= 1.5f)
						lp *= 100.f;   // scale-proof: fraction or percent
					amphBan = (aiTerrainMgr.IsWaterAVoid()
							|| (lp > 100.f - tWaterPct)) ? 1 : 0;
				}
				if (amphBan > 0) {
					if (prankNow)
						prank += " " + Catalog::Def(d).GetName() + ":amph";
					continue;
				}
			}
			if (ReachDead(d)) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":reach";
				continue;
			}
			ppc *= WaterFightMul(d) * SubImmunityMul(d);
			if (ebLogNow)
				ebS += EbF("wet", ppc);
			// The rear specialist buys quality: weight by unit size so the
			// draw lands on the biggest thing the lab offers, not spam that
			// arrives late or never.
			if (ecoRoleOn) {
				float qual = Catalog::gCostM[d] / 1000.f;
				if (qual < 0.1f)
					qual = 0.1f;
				if (qual > 5.f)
					qual = 5.f;
				ppc *= qual;
			}
			// AND THE STANDING COMPOSITION TARGET: tank / middle / reach / dps
			// as shares of army metal, each class worth more per metal the
			// further below its share it is. Proportional, never a veto.
			// The ground line's shares price ground units only: a bomber is not the ground line's reach (his 11-11,
			// "completely separate air from ground"; the air line prices its own).
			if (!Catalog::gFlyer[d])
				ppc *= (1.f + tLineBite * LineShortfall(LineClassOf(d))) * PersClassMul(LineClassOf(d));
			if (ebLogNow)
				ebS += EbF("ls", ppc);
			float aoeH = 0.f;
			float aoeMul = 1.f;
			if (aoeOn) {
				aoeH = AoeHits(d);
				if (aoeH > 0.f) {
					aoeMul = pow(1.f + aoeH, tWDps);
					ppc *= aoeMul;
				}
			}
			// SPEED IS VALUE (apexearth: "they're fast, we need to properly
			// value speed"). A fast unit reaches the fight, catches raiders,
			// and disengages -- none of which shows up in combat-per-metal.
			// Normalised on 100 elmos/s, roughly a T1 bot.
			// Measured against the fastest ground unit the GAME offers, not a
			// flat 100 elmos/s: the bar is what may be raiding us, and we
			// assume they built the fastest thing they could (apexearth).
			ppc *= 1.f + (Catalog::gSpeed[d] / tFoeSpeed) * tSpeedWorth;
			// Short contact: their income a fast unit can deny before their army answers (smallhard.as).
			ppc *= 1.f + tShRaidW * Catalog::gSpeed[d] / tFoeSpeed;
			if (ebLogNow)
				ebS += EbF("spd", ppc);
			const float ebMul = ebOn ? EarlyBallMul(d) : 1.f;
			ppc *= ebMul;
			if (ebLogNow)
				ebS += EbF("eb", ppc);
			// AND COVERAGE: ground patrolled per metal, worth something only
			// while the fleet is short of the sites it has to watch. This is
			// what buys pawns early -- cheap and fast is the most coverage per
			// metal there is -- and it fades as the fleet fills.
			if (CoverCapable(d) && !PatrolFodder(d))
				// ...on the patrol reading, which the units bought here fill: the
				// posted-guard share never fell (see PatrolMiss) and this term
				// alone bought a plant's worth of Darts every minute.
				ppc *= 1.f + tCoverWorth * CoverPerMetal(d) * tPatrolMiss;
			// THE COVERAGE SHARE OF THE GAP IS PRICED BY COVER, NOT BY COMBAT
			// (apexearth: "quantify the value of grunts when it comes to
			// defending a base from raiders. It is the speed that they have...
			// being able to cover more of the base structures"). Ground
			// covered per metal is speed over cost; the share of the gap that
			// is coverage is priced on that axis outright, the rest as before.
			// ...BUT ONLY FOR A UNIT THAT CAN ACTUALLY HOLD A POST. coverShare is
			// one scalar for the whole election, so every candidate got the
			// coverage axis whether or not it can answer what threatens a
			// building. CoverUnitDef -- the function that decides what the
			// coverage need is DENOMINATED in -- already excludes flyers and
			// anything that cannot fight on the ground, and the need itself is
			// quoted in armfast. The demand model knows a flyer cannot stand a
			// guard post; the pricing model did not, and CoverPerMetal is just
			// speed-over-cost, which an aircraft wins outright.
			//
			// This is the same argument the water case already makes 80 lines
			// up ("A WEAPON THAT ONLY FIRES INTO WATER answers what FLOATS"),
			// one axis over: a Jethro and a Freedom Fighter answer what flies,
			// and the base's raider-coverage gap is not their gap. Measured
			// 2026-09-08: a Freedom Fighter reached p=16515 against the line
			// mean and scored v=357672 where the Banshee beside it scored 3057.
			const float covD = (CoverCapable(d) && !PatrolFodder(d)) ? coverShare : 0.f;
			if (covD > 0.f)
				ppc *= pow(CoverPerMetal(d), covD);
			if (ebLogNow)
				ebS += EbF("cov", ppc);
			const float ebCov = ebOn ? EarlyBallCoverMul(d, incA, fillS) : 1.f;
			ppc *= ebCov;
			if (ebLogNow)
				ebS += EbF("field", ppc);
			// EYES (apexearth: "we tend to lack scouts... need some kind of
			// value requirement on raider style units and scouts"). Sight is
			// what every other sense in this AI is built on -- the danger
			// model, the army target and the commander's engage test all read
			// zero while we are blind (EnemyArmyCost logged 0 for entire
			// games). A unit's LOS is therefore worth something on its own.
			ppc *= 1.f + (Catalog::gLosR[d] / 1000.f) * tLosWorth;
			if (ebLogNow)
				ebS += EbF("los", ppc);
			// A SCOUT IS NOT A BAD SOLDIER. UnitCore prices dps and hp against
			// cost, and on that yardstick a Tick -- 60 hp, 50 dps, 21 metal --
			// scores far below a Pawn, a gap no speed or sight multiplier on
			// top of it can close because they all multiply that same near-zero
			// core. What a screen sells is ground seen and fire drawn, neither
			// of which is combat, so it is priced on its own axis and the unit
			// is worth the BETTER of the two readings (apexearth: "the arm tick
			// is actually a better choice than the pawn -- super high speed,
			// los, and affordability"). Saturates on the same patrol shortfall
			// the coverage term uses, so the screen stops being bought once the
			// ground is watched.
			{
				WorthMeans();
				const float mineM = Catalog::gCostM[d];
				const float kS = tScreenWorth;
				if ((kS > 0.f) && (mineM > 1.f) && (gWMCost > 1.f)
					&& !Catalog::gFlyer[d] && ScreenFleetRoom())
				{
					const float dash = 1.f + Catalog::gSpeed[d] / tFoeSpeed;
					const float screen = kS * (Catalog::gLosR[d] / 1000.f)
							* dash * tPatrolMiss / (mineM / gWMCost);
					if (screen > ppc) {
						ppc = screen;
						ebScr = true;
					}
				}
			}
			if (ebLogNow)
				ebS += EbF("scr", ppc);
			// AFFORDABLE NOW BEATS STRONG LATER WHILE WE ARE POOR (apexearth:
			// "pawns are good early game when we cannot afford much stronger
			// things"). Seconds of income the unit costs, against the window
			// we are trying to fill the army gap in. Self-cancelling: as
			// income grows the same unit costs fewer seconds and the discount
			// fades, so this is an economy term, never a clock.
			if (incA > 0.1f) {
				const float fieldSec = Catalog::gCostM[d] / incA;
				const float hA = armyFillS;
				ppc *= hA / (hA + fieldSec);
			}
			// MASS FIRST, T3 FROM SURPLUS (his ruling, after 267,850 metal
			// of T3 lost a massing war at 254 m/s): a unit's bid fades as
			// its bill approaches what income makes in apex_unit_afford_s
			// seconds -- the supers' own affordability shape, applied to
			// the unit line. A pawn barely notices; a Juggernaut needs the
			// income that shrugs it off. No tier table: cost is the tier.
			float affM = 1.f;
			{
				const float uBill = Catalog::gCostM[d];
				if ((uBudget > 1.f) && (uBill >= uBudget)) {
					if (prankNow)
						prank += " " + Catalog::Def(d).GetName() + ":aff0";
					continue;
				}
				if (uBudget > 1.f) {
					affM = (uBudget - uBill) / uBudget;
					ppc *= affM;
				}
			}
			if (ebLogNow)
				ebS += EbF("aff", ppc);
			// CHANGED STATS: while one of our lines offers a unit far above the field, the rest of the ground army is not ordered.
			if (StatsChanged() && StandoutEligible(d)) {
				const float standX = StandoutX(d, 0.f);
				if (standX >= TUNE_STANDOUT_X)
					StandoutNote(d, standX);
				else if (StandoutLive()) {
					if (prankNow)
						prank += " " + Catalog::Def(d).GetName() + ":outclassed";
					continue;
				}
			}
			const float have = float((int(d) < int(gOwnCount.length()))
					? gOwnCount[d] : 0);
			// The gap is a STREAM the line fills; clamping the gain to one
			// unit's cost made a Pawn bid 0.6 against any gap size and army
			// never outbid a constructor (two straight BARb losses).
			// (eFeedA is hoisted above the loop: the metal-feed throttle is
			// gone, so nothing left in it reads the candidate. A zero bank
			// spending its whole income is PERFECT efficiency, not danger --
			// apexearth: "'out of metal' is simply failing to spend... we need
			// to spend more." Builds at an empty bank slow to income speed by
			// the engine's own physics, which is the correct state.)
			// This unit's role fills its own NEED gap; a saturated role's
			// units price to the floor whatever their power-per-cost.
			const int rIdx = Catalog::gRole[d];
			int rSlot = -1;
			for (uint rq = 0; rq < rcRole.length(); ++rq) {
				if (rcRole[rq] == rIdx) {
					rSlot = int(rq);
					break;
				}
			}
			if (rSlot < 0) {
				rSlot = int(rcRole.length());
				rcRole.insertLast(rIdx);
				rcTgt.insertLast(RoleTarget(rIdx, armyT0));
				rcVal.insertLast(RoleValue(rIdx));
			}
			float rTarget = rcTgt[rSlot];
			float rValue = rcVal[rSlot];
			// The cover half of the AA target is FIGHTER demand: a ground AA
			// unit cannot fly beside a scout (the 23-Crashers-vs-no-air game).
			if (rIdx == int(Unit::Role::AA.type))
				AASplit(Catalog::gFlyer[d], rcTgt[rSlot], rcVal[rSlot], rTarget, rValue);
			const float rGap = rTarget - rValue;
			// AA answers their air and nothing else: at or over its target it is
			// not bought, whatever its anti-air damage prices it at as army
			// (apexearth 2026-09-26: 105k of AA against 22k of enemy air, 44% of
			// the army, the Archangel ranked a top army unit on air damage).
			if ((rIdx == int(Unit::Role::AA.type)) && (rGap <= 0.f) && (nmShort <= 0.f)) {   // 105: fleet AA short is not full
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName() + ":aafull";
				continue;
			}
			float roleW = (rTarget > 1.f) ? (rGap / rTarget) : 0.f;
			// THE PORTFOLIO FLOOR MUST NOT REVIVE A ROLE THAT IS WORTH NOTHING.
			// It keeps a never-first role from starving, which is right for the
			// combat roles that all carry a baseline share. AA does not: it is a
			// pure counter and RoleTarget refuses it a baseline outright ("it has
			// no value without enemy air"). Floored anyway, a target of exactly
			// zero came back as 0.05 and the draw bought it -- measured
			// 2026-09-07: enemyAirFresh=0 all game, AA target 0, and 1,500 metal
			// of Crashers held, 30% of the army (apexearth, watching: "we've made
			// 23 AA units and have seen 0 enemy air"). A role the model asks for
			// none of gets none.
			if ((rTarget > 1.f) || (ai.GetTunable("apex_role_floor_zero", TUNE_ROLE_FLOOR_ZERO) <= 0.f)) {
				if (roleW < 0.05f)
					roleW = 0.05f;   // never exactly zero: portfolio floor
			}
			// The coverage share of the gap is not a composition question: a
			// guard by every building is asked for by the base, whatever
			// role share the army's mix would give that unit.
			// COVERAGE MUST NOT REVIVE A ROLE THE MODEL PRICED AT ZERO.
			//
			// This line ran immediately after the portfolio-floor guard above
			// and overwrote its answer: coverShare is 1.0 whenever the base has
			// unmet guard coverage, so roleW became 1.0 for EVERY candidate,
			// AA included. The floor fix took AA from 0.05 to 0.00 and this took
			// it to 1.00 -- worse than the bug that was fixed.
			//
			// Measured 2026-09-08, one factory two samples apart, with
			// enemyAirFresh=0 and enemyAirRaw=0 on all 48 rolemix lines:
			//   armjeth=0(p10.166,r0.00,a0.92)          <- role model, correct
			//   armjeth=6969.69(g871.21,p80.268,r1.00)  <- coverage overwrote it
			// 42 of 177 production decisions that game were anti-air, 1,730
			// metal of it, against an enemy that never built an aircraft
			// (apexearth: "we have 17 AA and the enemy has no air. I've asked
			// for us to fix this multiple times").
			//
			// Same predicate as the price axis: a unit that cannot hold a post
			// gets no coverage share, and its role model answer stands.
			const float covR = CoverCapable(d) ? coverShare : 0.f;
			const float roleWNo = covR + (1.f - covR) * roleW;
			if (aoeH > 0.f) {
				const float sW = AoeRoleW(aoeH, armyT0, aoeOwnV);
				roleW = sW + (1.f - sW) * roleW;
			}
			roleW = covR + (1.f - covR) * roleW;
			if (nmShort > 0.f) {   // apex-patch (local) 105: the fleet's mix
				if (roleW < nmShort)
					roleW = nmShort;
				if (ppc < linePPC * nmShort)
					ppc = linePPC * nmShort;
			}
			float gainA = (effGap / armyFillS)
					* (ppc / linePPC) * roleW * stakeMul
					/ (1.f + have * 0.05f) * eFeedA;
			// The quiet rear's fighters ignore the suppressed army gap and
			// price straight off their own AA gap -- the air census is not
			// role-suppressed, so the guard fleet tracks REAL enemy air.
			const bool gainViaRole = !((roleMul < 1.f) && airGuard);
			if (!gainViaRole) {
				gainA = ((rGap > 0.f) ? rGap : 0.f)
						/ armyFillS
						* (ppc / linePPC) / (1.f + have * 0.05f) * eFeedA;
			}
			// TUNE_ARMY_ONE_CURRENCY (his 10-18/10-19: get the valuations balanced). One unit closes at most its own
			// strength of the gap -- its cost times the strength factor p, never more than the gap -- over the
			// fill time, so its gain is min(gap, cost x p)/fill in metal/s and its value that per metal, the
			// currency every other want and the constructor are priced in. Step 3 of todo/one-pricing-scale.md.
			if (ArmyOneCurrencyOn()) {
				const float gapUsed = gainViaRole ? effGap : ((rGap > 0.f) ? rGap : 0.f);
				const float pR = ppc / linePPC;
				const float holds = Catalog::gCostM[d] * pR;
				if ((gapUsed > 0.f) && (pR > 0.f) && (Catalog::gCostM[d] > 0.f))
					gainA *= ((holds < gapUsed) ? holds : gapUsed) / (gapUsed * pR) / Catalog::gCostM[d];
			}
			if ((ArmyOneCurrencyOn() ? (gainA * Catalog::gCostM[d]) : gainA) <= 0.01f) {
				if (prankNow)
					prank += " " + Catalog::Def(d).GetName()
						+ "=0(p" + formatFloat(ppc / linePPC, "", 0, 3)
						+ ",r" + formatFloat(roleW, "", 0, 2)
						+ ",a" + formatFloat(affM, "", 0, 2) + ")";
				continue;
			}
			// COST WAS DIVIDED OUT TWICE, AND IT MADE EVERY EXPENSIVE UNIT
			// UNBUYABLE.
			//
			// `ppc` is UnitPPC -- power PER COST -- so `gainA` above is already
			// a per-metal quantity. Dividing it by cost again makes the score
			// proportional to power / cost^2, and a unit is then punished by the
			// SQUARE of its price. Measured 2026-09-08 off the army rank line in
			// 20260907-203921, from a standing T2 bot lab with Fatboy available:
			//
			//   armamph (Platypus, 260m)  g=867.87  ->  867.87/260  = 3.338
			//   armfboy (Fatboy,  1400m)  g= 44.01  ->   44.01/1400 = 0.031
			//
			// Fatboy last of nine, at 1/106th the Platypus. The cost ratio alone
			// (1400/260)^2 is 29x of that before any question of which unit is
			// actually better. apexearth, watching: a Fatboy would have beaten
			// them easily, but we made one Hound and then a Platypus, which is
			// useless here.
			//
			// `v = gain / cost` is the right shape and every other want kind
			// uses it, so the half that is wrong is the GAIN: it must be the
			// absolute power this unit adds, not power per metal. Multiplying by
			// cost here restores that -- vA then comes out proportional to
			// ppc, which is value per metal, exactly once. This also makes
			// candGain comparable with the other kinds' absolute gains, which it
			// was not before.
			gainA *= Catalog::gCostM[d];
			const float vA = gainA / Catalog::gCostM[d];
			if (aoeH > 0.f)
				AoeRecord(d, aoeMul, roleW, roleWNo, vA,
					vA / aoeMul * ((gainViaRole && (roleW > 0.f)) ? (roleWNo / roleW) : 1.f));
			if (ebOn) {
				const float ebM = ebScr ? 1.f : (ebMul * ebCov);
				ebIdx.insertLast(candV.length());
				ebNoV.insertLast(vA / ebM);
				EarlyBallNoteCand(d, ppcCore / linePPC, ppc / linePPC, ebMul, ebCov);
			}
			if (ebLogNow)
				AiLog(Factory::T() + "apex: earlyball-ppc t=" + ai.teamId + " fac=" + fac.circuitDef.GetName()
					+ " " + Catalog::Def(d).GetName() + EarlyBallPpcParts(d, linePPC) + " |" + ebS
					+ " p=" + NnF(ppc / linePPC, 3) + " r=" + NnF(roleW, 2) + " have=" + int(have)
					+ " v=" + NnF(vA * 1000.f, 1));
			if (cmOn && !ebScr && CmGround(d) && !Catalog::gFloater[d] && !Catalog::gSub[d])
				cmIdx.insertLast(candV.length());
			padIdx.insertLast(candV.length());
			candDef.insertLast(d);
			candV.insertLast(vA);
			candGain.insertLast(gainA);
			sumV += vA;
			// The medic is priced against the line's SOLDIERS, not against
			// their sight and screen premiums: on the final ratio a rez bot
			// read 26 soldiers' worth at minute one with no wreck on the map.
			pLineSum += ppcCore / linePPC;
			++pLineN;
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName()
					+ "=" + formatFloat(vA * 1000.f, "", 0, 2)
					+ "(g" + formatFloat(gainA, "", 0, 2)
					+ ",p" + formatFloat(ppc / linePPC, "", 0, 3)
					+ ",pc" + formatFloat(ppcCore / linePPC, "", 0, 3)
					+ ",r" + formatFloat(roleW, "", 0, 2)
					+ ",a" + formatFloat(affM, "", 0, 2) + ",G" + formatFloat(effGap, "", 0, 0) + ",k" + formatFloat(stakeMul, "", 0, 2)
					+ ((aoeMul > 1.f) ? (",s" + formatFloat(aoeMul, "", 0, 2)) : "") + ")";
			continue;
		}
		// An ARMED producible builder is a decoy-class unit: it pays for a
		// gun and a disguise nobody asked for (apexearth: "do not want
		// them; maybe useful for later logic").
		if (Catalog::gSurfT[d] + Catalog::gAirT[d] > 0.01f)
			continue;
		if (prankNow)
			prank += " " + Catalog::Def(d).GetName() + ":b";
		float gain = 0.f;
		float upOnly = 0.f;
		float reach = 0.f;
		const array<int>@ pb = Catalog::gBuildsList[d];
		for (uint q = 0; q < pb.length(); ++q) {
			if (Catalog::gExtractsM[pb[q]] > reach)
				reach = Catalog::gExtractsM[pb[q]];
		}
		// THE T2 CON FLOOR. Under it this is not an auction: the line
		// orders one now, ahead of the proportional draw and the
		// opportunity floor below. A ceiling con priced against army
		// loses whenever the army gap is open, and the stake multiplier
		// keeps it open -- so the floor is a rule, not a bid. The
		// hard-e-stall and in-flight gates above still hold.
		// THE PLAIN CONSTRUCTOR FLOOR, ahead of the proportional draw for the
		// same reason the T2 one is: a con priced against army loses whenever
		// the army gap is open, and the symmetric prior keeps it open by
		// construction. Any tier counts -- this asks for hands, not reach.
		// One count of hands, walking and flying (11-25); the gap goes to the plant whose hand HandIsBest.
		const bool walker = !Catalog::gFlyer[d];
		if (consNeedA < 0)
			consNeedA = ConsNeedAny(walker);
		// THE FIRST OF A CONSTRUCTOR THAT OPENS WHAT NO HAND OF OURS CAN RAISE (11-27, Battle Blitz online: only the
		// Printer builds a fusion; the Butler reached the best extractor there, so the advanced floor read dozens of
		// constructors owned and 8 seats ordered no Printer). Economy and plants only: a minelayer opens mines.
		if ((Catalog::gDps[d] <= 0.f) && !Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask) && (OpensNewBuilding(d) > 0)) {
			int pendD = 0;
			for (uint pi = 0; pi < Brain::gFQPendDef.length(); ++pi) {
				if ((Brain::gFQPendDef[pi] !is null) && (int(Brain::gFQPendDef[pi].id) == d))
					++pendD;
			}
			if ((gOwnCount[uint(d)] + pendD == 0) && (Catalog::Def(d).maxThisUnit > 0)) {
				AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
					+ " #" + fac.id + " -> produce:" + Catalog::Def(d).GetName()
					+ " (first hand that opens " + Catalog::Def(OpensNewBuilding(d)).GetName() + ")");
				return Catalog::Def(d);
			}
		}
		// FIGHTERS OWED COME BEFORE THE FLOORS (his 10-31): the army share cannot see the air answer, so at its share
		// with no fighters the con floor took the air plant (32 T2 air cons to 2 fighters, 60k of fighters wanted)
		const bool ftrOwed = !walker && Air::AnswerFighterOwed(prods);
		// ...but never past the army's share: forced cons ahead of the draw held
		// army spend at 0-8% of a 33% target through minute 6 while BARb fielded
		// 1,750 metal of army and its raiders ate our cons and mexes (91 normal
		// games, round 4). Behind its share the line prices army and cons in
		// the draw like everything else.
		// Never before the first con: spend counts at completion and the lab is
		// excluded, so a commander mex done before the lab's first order read the
		// army at 0% and the first con waited behind 1-9 combat units (13 of 32
		// Comet 1v1 seats, up to 5 min).
		// The constructor head (econet.as) sizes the floor and the army share it yields to,
		// target / v: a step at 1x left the head two behaviours, all cons or the rule.
		// v also sets how many cons come before the army may take the factory (1x = the first,
		// the rule): at share 0 the army always reads behind, so no v could ask for cons first
		// (held 3.5-8x still made ~2 cons by minute 3; BARb makes 3 straight).
		// ...and never while the army cannot answer the army we have seen (his
		// 10-13: the base never dies; the floors bought 38 cons while 216 metal
		// of army stood against thousands).
		// ...but only while we out-earn them (his 10-13): out-earned, expansion is
		// the only way to close their lead, and yielding starved the cons for a
		// whole game (Comet 40 min: 4-11 extractors against their 59).
		const bool foeOutguns = ArmyShortOfFoe() && WeOutEarnThem();
		const float yieldMul = (gConFloorMul > 0.01f) ? gConFloorMul : 0.01f;
		const float yieldCons = (gConFloorMul > 1.f) ? gConFloorMul : 1.f;
		// A SEAT WITH NO HANDS LEFT NEVER YIELDS ITS FLOOR (his 11-14: "we'll lose our base and we don't really try
		// to rebuild it even when there's nobody contesting it"). The yield is for a seat with hands to spare; below
		// his own base floor ("at 12 income we still want 2 or 3 cons") nothing can be rebuilt at all. Measured: 98
		// seats on disk fell to 0-1 cons with their commander and labs alive (aa1-cm-C9505 t0: 13 -> 0 in 8 min, the
		// floor asking 75-77 and firing 3 times, 75 extractors lost and not rebuilt).
		const bool handsBare = (ai.GetTunable("apex_con_bare_floor", 1.f) > 0.f)
				&& (float(ConsOwnedAny() + ConsInFlightAny()) < ai.GetTunable("apex_con_base", TUNE_CON_BASE));
		// apex-patch (local) 154: a rich bank waives only the army-share yield; the foe and fighter yields stay
		// apex-patch (local) 238: with apex_team_army_share on, the yield fires below apex_con_yield_k of the army target
		// share, with no gConFloorMul; an economy seat (gEcoRole, or the economy-only benchmark) keeps today's test
		// ACCEPTED: the yield fires at a higher army share -> fewer extractors in the opening; Comet (4-11 vs 59) is the known failure, kept in check by k 0.8, handsBare and the rich-bank waiver; measured on the panel
		const bool tasOn = TeamArmyShareOn() && !gEcoRole && !EcoOnly();
		const float tasK = ai.GetTunable("apex_con_yield_k", TUNE_CON_YIELD_K);
		const bool tasBehind = tasOn
			? (Brain::ShareOf(Brain::ARMY) < Brain::TargetShare(Brain::ARMY) * tasK)
			: (Brain::ShareOf(Brain::ARMY) * yieldMul < Brain::TargetShare(Brain::ARMY));
		const bool armyBehind = !handsBare && (foeOutguns || ftrOwed || (!HandsRichOn() && (Brain::gSpentTotal > 1.f)
			&& (float(ConsOwnedAny() + ConsInFlightAny()) >= yieldCons)
			&& tasBehind));
		const bool floorOn = !armyBehind;
		if (!floorOn && (consNeedA > 0)) {
			++gConFloorYieldN;
			if (foeOutguns)
				++gCfyFoe;
			else if (ftrOwed)
				++gCfyFtr;
			else
				++gCfyShare;
		}
		if ((consNeedA > 0) && floorOn && walker && OpenRaceOn()) {
			const int orcF = OpenRacePick(fac, fid, prods, d, slot);
			if (orcF > 0) {
				AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
					+ " #" + fac.id + " -> produce:" + Catalog::Def(orcF).GetName()
					+ " (open race over " + Catalog::Def(d).GetName() + " need=" + consNeedA + ")");
				return Catalog::Def(orcF);
			}
		}
		bool cfGo = false;
		if (walker) {
			if (consNeedA > 0)
				++gCfAsk;
			else
				++gCfNoNeed;
		}
		if ((consNeedA > 0) && floorOn) {
			if (!HandIsBest(d, false))
				++gCfHand;
			else if (!FloorUnderCap(d))
				++gCfCap;
			else if (!UpkeepFloorPasses(d, fac, slot))
				++gCfUpk;
			else if (!Brain::BudgetHoldPasses(Brain::BDH_CON, Brain::BUILDPOWER, uint(fac.id) + uint(slot) * 97))
				++gCfHold;
			else if (SeaConCapped(fac, walker))   // apex-patch (local) 268: a sea seat at the constructor cap leaves the yard to the draw
				{ }
			else
				cfGo = true;
		}
		if (cfGo) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
				+ " #" + fac.id + " -> produce:" + Catalog::Def(d).GetName()
				+ " (con floor need=" + consNeedA
				+ " have=" + (walker ? ConsWalking(false) : ConsOwnedAny())
				+ " inflight=" + (walker ? ConsWalking(true) : ConsInFlightAny())
				+ " inc=" + formatFloat(Eco::MInc(), "", 0, 1)
				+ " short=" + formatFloat(HandsShort(), "", 0, 1)
				+ " spot=" + SpotHandsOwed() + " spare=" + SpareHands() + " mul=" + formatFloat(gConFloorMul, "", 0, 2)
				+ " hands=" + formatFloat(EtaHandsShare(), "", 0, 2) + ")");
			return Catalog::Def(d);
		}
		// One at a time, like the air-con floor; past one, cons are priced (his 2026-10-05).
		// WHY AN ADVANCED PLANT MADE NO ADVANCED CON (11-14: a T2 air plant's first and only order was a 5,100 m
		// Dragon at v=41,108, seven minutes of plant time, no T2 air con; his live game: "only one T2 con. Just one").
		// NO T2 HANDS, NO YIELD (his 11-14: "the first priority ... should be to upgrade our metal extractors"). The
		// ground lab hands this floor to the advanced air plant, and the air plant yields it to fighters owed, so with
		// both standing neither made one (pkg3-rc-A9501: one T2 con from minute 14 to 30, no moho finished; t1 four
		// moho 12 min after T2, the release's seats 6-8). Under the base con floor, walking and flying counted
		// together, the floor never yields and either plant fills it, one at a time.
		const bool ceilBare = (ceilNeed > 0) && (ai.GetTunable("apex_con_bare_ceiling", 1.f) > 0.f)
				&& (float(CeilingConsAny() + CeilingPendAny()) < ai.GetTunable("apex_con_base", TUNE_CON_BASE));
		const bool ceilOpen = ceilBare ? (CeilingPendAny() == 0)
				: (!foeOutguns && !ftrOwed && HandIsBest(d, true) && (CeilingConsInFlight() == 0));
		if ((ceilNeed > 0) && ReachesCeiling(d) && (ai.frame >= gNextT2SkipLog)) {
			const bool upk = UpkeepFloorPasses(d, fac, slot);
			const bool cap = FloorUnderCap(d);
			const bool hold = Brain::BudgetHoldPasses(Brain::BDH_T2CON, Brain::BUILDPOWER, uint(fac.id) + uint(slot) * 97);
			if (!ceilOpen || !(cap || ceilBare) || !upk || !hold) {
				gNextT2SkipLog = ai.frame + 30 * SECOND;
				AiLog("apex: t2floor-skip t=" + ai.teamId + " " + fac.circuitDef.GetName() + " " + Catalog::Def(d).GetName()
					+ " need=" + ceilNeed + " have=" + CeilingConsOwned() + " foeOutguns=" + (foeOutguns ? 1 : 0)
					+ " ftrOwed=" + (ftrOwed ? 1 : 0) + " handBest=" + (HandIsBest(d, true) ? 1 : 0)
					+ " inflight=" + CeilingConsInFlight() + " cap=" + (cap ? 1 : 0) + " upkeep=" + (upk ? 1 : 0)
					+ " budgetHold=" + (hold ? 1 : 0) + " bare=" + (ceilBare ? 1 : 0) + " any=" + CeilingConsAny()
					+ " pend=" + CeilingPendAny());
			}
		}
		// The fleet cap pools every flyer, T1 air cons too: a seat full of them could never order its first T2 air con.
		if ((ceilNeed > 0) && ceilOpen && ReachesCeiling(d) && (ceilBare || FloorUnderCap(d)) && UpkeepFloorPasses(d, fac, slot)
			&& Brain::BudgetHoldPasses(Brain::BDH_T2CON, Brain::BUILDPOWER, uint(fac.id) + uint(slot) * 97)) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
				+ " #" + fac.id + " -> produce:" + Catalog::Def(d).GetName()
				+ " (t2-con floor need=" + ceilNeed
				+ " have=" + CeilingConsOwned()
				+ " inflight=" + CeilingConsInFlight()
				+ " inc=" + formatFloat(Eco::MInc(), "", 0, 1) + " bare=" + (ceilBare ? 1 : 0) + ")");
			return Catalog::Def(d);
		}
		// apex-patch (local) 107: late, our T2 air plant keeps the T2 air constructors owed, one at a time.
		if (!ftrOwed && !foeOutguns && XaFloorWants(d) && FloorUnderCap(d) && UpkeepFloorPasses(d, fac, slot)
			&& Brain::BudgetHoldPasses(Brain::BDH_T2CON, Brain::BUILDPOWER, uint(fac.id) + uint(slot) * 97)) {
			AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
				+ " #" + fac.id + " -> produce:" + Catalog::Def(d).GetName()
				+ " (aircon floor want=" + XaWant() + " have=" + gXaHaveN + " einc=" + int(Eco::EInc()) + ")");
			return Catalog::Def(d);
		}
		// apex-patch (local) 252: the minimum of constructors whose build list holds a construction turret, a floor of its own (NhdMinWants):
		// 180's count takes T2 hands, which list none, so a seat of T2 hands alone orders no hand that can rebuild a nano. Not under
		// foeOutguns or the army yield: a seat that cannot rebuild its nanos is not helped by more army.
		if (!ftrOwed && NhdMinWants(d, fac) && FloorUnderCap(d) && UpkeepFloorPasses(d, fac, slot)
			&& Brain::BudgetHoldPasses(Brain::BDH_CON, Brain::BUILDPOWER, uint(fac.id) + uint(slot) * 97)) {
			NhdNoteOrder(d, fac);
			AiLog(Factory::T() + "apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
				+ " #" + fac.id + " -> produce:" + Catalog::Def(d).GetName()
				+ " (nano hands have=" + gNhdHave + " want=" + NhdMin() + ")");
			return Catalog::Def(d);
		}
		// apex-patch (local) 180: the minimum of land and of air constructors, one at a time per kind (BkwConMinWants).
		if (!ftrOwed && (handsBare || !foeOutguns) && BkwConMinWants(d) && FloorUnderCap(d) && UpkeepFloorPasses(d, fac, slot)
			&& Brain::BudgetHoldPasses(Brain::BDH_CON, Brain::BUILDPOWER, uint(fac.id) + uint(slot) * 97)) {
			++gBkwConN;
			// counted at once: the counts are cached 2 s and several plants asking in that window would each order one
			if (Catalog::gFlyer[d])
				++gBkwConAirPend;
			else
				++gBkwConLandPend;
			AiLog(Factory::T() + "apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName()
				+ " #" + fac.id + " -> produce:" + Catalog::Def(d).GetName()
				+ " (con minimum land=" + gBkwConLand + " air=" + gBkwConAir + " want=" + BkwConWant() + ")");
			return Catalog::Def(d);
		}
		// The quiet rear caps LAND con production at its keep-fleet (+2 for
		// attrition): the bank-driven BP gap must buy nanos and air cons,
		// not a walking crowd the reclaimer eats back (watched churn; conT1
		// hit 24 at 15m on the bank term).
		// ...and the strict seat once it has a lab past T1: its labs make only constructors, so without
		// this the basic lab poured out 97 walkers onto assists while the advanced line waited (his 10-15).
		if ((ecoQuietOn || (EcoSeatStrict() && AdvancedHandOwned()))
				&& !Catalog::gFlyer[d] && (reach < bestExt)) {
			// Nothing in this walk depends on the candidate `d`, and it sat
			// inside the candidate loop -- 949 slots per candidate. Taken at
			// most once per pass, on first use, so the count is the same.
			if (landT1 < 0) {
				landT1 = 0;
				for (uint lc = 1; lc < gOwnCount.length(); ++lc) {
					if ((gOwnCount[lc] > 0) && Catalog::gMobile[int(lc)]
						&& Catalog::gBuilder[int(lc)] && !Catalog::gFlyer[int(lc)]) {
						if (!ReachesCeiling(int(lc)))
							landT1 += gOwnCount[lc];
					}
				}
			}
			// ...not while metal spills past nanos standing idle: they cannot
			// start a frame, so the shortage is hands (his 2026-10-03 eco seat:
			// 157 m/s of nanos idle, bank full from 5.6 to 13 min, lab idle).
			// the strict seat answers overflow with air cons and its air plant, never more walkers
			if ((float(landT1) >= tEcoConKeep + 2.f)
				&& (EcoSeatStrict() || !(wasting && (IdleNanoLatheM() > 0.f) && !FlyingConLab(false)))) {
				if (prankNow)
					prank += "keep";
				continue;
			}
		}
		// ...and few advanced LAND cons: walkers block the ground the seat is
		// building on (his 2026-10-02 ruling). Air cons are not limited here.
		if (ecoQuietOn && walker && (reach >= bestExt)
			&& (CeilingWalkersAll() >= EcoSeatT2LandCons())) {
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":ecokeep";
			continue;
		}
		// A pure assist unit is not bought for claims or unspent metal: its
		// claim term was never netted and it is the cheapest fast claimer, so
		// 53 Butlers walked to far mexes in one game (apexearth 2026-09-27).
		if (IsAssistDef(d)) {
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName() + ":assistfloor";
			continue;
		}
		// >= the game ceiling, not > our own: requiring the next con to
		// EXCEED what the first one reaches made a second armack impossible
		// (measured: one T2 con per game, forever).
		const float mob = MobilityMult(d);
		// A rezzer that also BUILDS lands here instead of the non-builder
		// branch above, and must price off the same stream and the same
		// per-bot rate: build power is not metal/s, so it can be neither
		// subtracted from a metal/s stream nor added to `gain`.
		if (Catalog::gRezzer[d]) {
			const int haveRez = (int(d) < int(gOwnCount.length())) ? gOwnCount[d] : 0;
			const float perBotB = Catalog::gBuildPower[d] * LineMetalPerEffort()
					* tRezUtil;
			float unmetB = RezRateM() - float(haveRez) * perBotB;
			if (unmetB > perBotB)
				unmetB = perBotB;
			if (unmetB > 0.f)
				gain += unmetB;
		}
		if (unlockOn && (reach >= bestExt)) {
			upOnly = mob * UpgradeUnlockM(CeilingConsHome() + CeilingInFlightHome());   // apex-patch (local) 229 review: home's hands
			if (upOnly > 0.f) {
				++gUnlockPriced;
				gUnlockLastM = upOnly;
			}
		} else if ((upD > 0.5f) && (reach >= bestExt)) {
			// The upgrade stream divides among cons who can REACH it -- a
			// T1 fleet cannot moho anything, so the first T2 con serves
			// the whole 4x stream alone and prices like it (apexearth,
			// watching: "we make a T2 lab but don't even make a T2 con to
			// start off"). Dividing by ServingCons counted busy T1 hands
			// against demand only a T2 con can touch.
			const int ceilCons = CeilingConsHome();   // apex-patch (local) 229 review
			upOnly = mob * upD / float(1 + ceilCons);
		}
		const float drain = Catalog::gBuildPower[d] * (7.f / 80.f);
		float capG = mob * ((over < drain) ? over : drain);
		{
			const float bpm = ai.GetTunable("apex_bp_vs_lathe", TUNE_BP_VS_LATHE);
			const float myM = Catalog::gCostM[d];
			if ((bpm > 0.f) && (myM > 1.f)) {
				const float latheBPM = BestLatheBPPerM();
				float myBP = Catalog::gBuildPower[d];
				if (ai.GetTunable("apex_bp_travel", TUNE_BP_TRAVEL) > 0.f) {
					const float topS = FastestBuilderSpeed();
					const float myS = Catalog::gSpeed[d];
					if ((topS > 0.f) && (myS > 0.f) && (myS < topS))
						myBP *= myS / topS;
				}
				const float myBPM = myBP / myM;
				if ((latheBPM > 0.f) && (myBPM < latheBPM))
					capG *= (1.f - bpm) + bpm * (myBPM / latheBPM);
			}
		}
		gain += capG;
		float claimGain = 0.f;
		if (gMexOpen && (reach > 0.f)) {
			// A con claims spot after spot -- a stream of STREAMS -- but the
			// STREAMS ARE FINITE: 37 cons once chased 13 spots and easy BARb
			// walked over an armyless base (measured, ladder game 1). The
			// claim gain divides by claimers per open spot -- the unserved-
			// demand law, fourth application.
			CacheSpots();
			const float open = float(ClaimableSpots());
			// Loop-invariant: the claimer fleet does not depend on which unit
			// the line is pricing. Taken once per pass on first use.
			if (claimers < 0.f) {
				claimers = 0.f;
				for (uint cd2 = 1; cd2 < gOwnCount.length(); ++cd2) {
					if ((gOwnCount[cd2] > 0) && Catalog::gMobile[int(cd2)]
						&& Catalog::gBuilder[int(cd2)])
						claimers += float(gOwnCount[cd2]);
				}
			}
			float share = (open > 0.f) ? (open / (claimers + 1.f)) : 0.f;
			if (share > 1.f)
				share = 1.f;
			// Over the payback horizon every other economic buy is amortised
			// on: a claimed spot streams for the game, not for one fill window.
			const float hClaim = PayH();
			claimGain = mob * util * SpotM() * (((hClaim > 1.f) ? hClaim : 900.f) / 60.f)
					* share;
			// the spot race prices the hand's own speed and the spots it wins first -- shared over the claimers like
			// the claim above (his 11-15 no-air game: 12 open spots it never won, our claim rate 0, so each new con
			// priced as the only claimer while 100 stood: "a huge blob of just a bunch of constructors")
			if (SpotRaceOn() && (reach > 0.f)) {
				float sH, sTR, sA, sArr, sHold, sFree;
				OpenRaceClock(fid, sH, sTR, sA, sArr, sHold);
				const float sBp = Brain::LineBuildPower(fac);
				string sT;
				claimGain = (sBp > 0.f) ? util * SpotRaceConM(d, Catalog::gBuildTime[d] / sBp, sH, sTR, sHold, sFree, sT) / 60.f * share : 0.f;
			}
		}
		// UNPROTECTED BUILD POWER IS DISCOUNTED BUILD POWER (apexearth: "we
		// are currently walking our constructors out alone and they die...
		// a con outside of our home safe territory immediately has 0 value").
		// Buying another pair of hands to send out unescorted buys less than
		// it costs, so what a new con is worth scales with the share of the
		// build power we already have that is actually protected. It lifts by
		// itself the moment escorts exist -- and the escort want is priced on
		// the same metal (EscortMetalAtRisk), so the two trade against each
		// other honestly instead of both being flat.
		if (bpProt < 0.f)
			bpProt = BPProtectedFrac();
		gain *= bpProt;
		// Rez bots eat the field, not the feed; every other builder pays
		// the closed-loop room for its LATHE. Not for its claims: a mex
		// creates the income the room says is missing, and gated on the
		// room the claim value read zero all game once a few turrets stood
		// (5 constructors to their 16, mexes 3-4 to their 11 at minute 12).
		if (!Catalog::gRezzer[d])
			gain *= feedRoom;
		gain += claimGain * bpProt;
		// ...nor for the upgrade stream only an advanced hand can serve: the
		// basic fleet that fills the room cannot moho anything (apexearth
		// 2026-10-02: "we don't have enough constructors").
		gain += upOnly * bpProt;
		if (gain <= 0.5f) {
			// A cut candidate leaves no trace otherwise -- it is absent from
			// prodrank, so "we stopped making pawns" reads as a lost election
			// rather than a unit that was never offered.
			if (prankNow)
				prank += " " + Catalog::Def(d).GetName()
					+ ":cut(g" + formatFloat(gain, "", 0, 3)
					+ (Catalog::gBuilder[d] ? (" prot=" + formatFloat(bpProt, "", 0, 2)
						+ " room=" + formatFloat(feedRoom, "", 0, 2)
						+ " claim=" + formatFloat(claimGain, "", 0, 1)
						+ " over=" + formatFloat(over, "", 0, 1)
						+ " open=" + (gMexOpen ? 1 : 0)
						+ " upD=" + formatFloat(upD, "", 0, 1)) : "") + ")";
			continue;
		}
		const float v = gain / Catalog::gCostM[d] * bdhKeep;
		if (bdhKeep < 1.f)
			Brain::BudgetHoldNoteFac(bdhKeep);
		if (prankNow)
			prank += "=" + formatFloat(v * 1000.f, "", 0, 2) + "(g" + formatFloat(gain, "", 0, 2)
				+ ",claim" + formatFloat(claimGain, "", 0, 1) + ",room" + formatFloat(feedRoom, "", 0, 2)
				+ ",up" + formatFloat(upOnly, "", 0, 1) + ")";
		candDef.insertLast(d);
		candV.insertLast(v);
		candGain.insertLast(gain);
		sumV += v;
	}
	// The early ball reorders the army, it does not outbid constructors: the army's total ticket stays.
	if (ebIdx.length() > 0) {
		float ebSumW = 0.f, ebSumN = 0.f;
		for (uint ebi = 0; ebi < ebIdx.length(); ++ebi) {
			ebSumW += candV[ebIdx[ebi]];
			ebSumN += ebNoV[ebi];
		}
		if ((ebSumW > 0.f) && (ebSumN > 0.f)) {
			const float ebFr = ebSumN / ebSumW;
			for (uint ebi = 0; ebi < ebIdx.length(); ++ebi) {
				sumV += candV[ebIdx[ebi]] * (ebFr - 1.f);
				candV[ebIdx[ebi]] *= ebFr;
				candGain[ebIdx[ebi]] *= ebFr;
			}
		}
	}
	CounterMixApply(candV, candGain, candDef, cmIdx);
	// Metal nothing spends leaves only as fast as the pad moves it: its share of the line's feed is priced at each
	// unit's own metal per pad second (lab25-null-s1: armpw held a ringed armlab near 27 m/s under a full bank).
	float padFree = 0.f, padW = 0.f, padTopS = 0.f;
	int padTop = -1;
	if (padIdx.length() > 0) {
		padFree = FreeMetalFlow();
		const float pBp = Brain::LineBuildPower(fac);
		if ((pBp > 0.f) && ((padFree > 0.f) || prankNow)) {
			const int pLine = Brain::FQIndex(fac.id);
			if (padFree > 0.f) {
				const float pEat = Brain::LineQueueMps(pLine, pBp);
				const float pFeed = pEat + padFree;
				padW = padFree / pFeed;
				array<float> pM(padIdx.length(), 1.f);
				float s0 = 0.f, s1 = 0.f;
				for (uint pi = 0; pi < padIdx.length(); ++pi) {
					const float mps = Brain::PadMps(pLine, candDef[padIdx[pi]], pBp);
					pM[pi] = (1.f - padW) * pEat + padW * ((mps < pFeed) ? mps : pFeed);
					s0 += candV[padIdx[pi]];
					s1 += candV[padIdx[pi]] * pM[pi];
				}
				// The army's total ticket stays: this reorders it, it does not outbid constructors.
				if ((s0 > 0.f) && (s1 > 0.f)) {
					float s2 = 0.f;
					for (uint pi = 0; pi < padIdx.length(); ++pi) {
						candV[padIdx[pi]] *= pM[pi] * (s0 / s1);
						candGain[padIdx[pi]] *= pM[pi] * (s0 / s1);
						s2 += candV[padIdx[pi]];
					}
					sumV += s2 - s0;
				}
			}
			float topV = 0.f;
			for (uint pi = 0; pi < padIdx.length(); ++pi) {
				if ((padTop < 0) || (candV[padIdx[pi]] > topV)) {
					padTop = candDef[padIdx[pi]];
					topV = candV[padIdx[pi]];
				}
			}
			if (padTop >= 0)
				padTopS = Catalog::BuildSecondsAt(padTop, pBp) + Brain::PadDeadS(pLine);
		}
	}
	if (rezDef >= 0) {
		const float pLine = (pLineN > 0) ? (pLineSum / float(pLineN)) : 1.f;
		const float hM = (fillS > 1.f) ? fillS : 60.f;
		const float pMedic = rezRestore * hM / Catalog::gCostM[rezDef] * pLine;
		// Times cost like gainA above: pMedic is already per metal, and
		// without it the medic was divided by its price twice (v=6974 against
		// a pawn's 350276 at 36 m/s of wrecks and repair, 0 bots standing).
		float gainM = ((armyGap > 0.f) ? armyGap : 0.f) / hM * pMedic * stakeMul
				* eFeedA * Catalog::gCostM[rezDef];
		// THE WRECKS AND THE RETIRED BUILDINGS ARE A STREAM WHATEVER THE
		// ARMY: the medic form above is zero wherever the army target is
		// (the eco seat), and the seat is where old solars and converters
		// pile up (apexearth 2026-09-14: "I think it should be okay for them
		// to [make rezbots]"). The unmet stream, in the con's own m/s
		// currency, stands on its own.
		// ...over the payback horizon, as the constructor's claim is: raw
		// m/s read v=25 against a pawn's 3,240 with 839 m/s of wrecks on the
		// field and fourteen bots standing (his watch: "we are lacking
		// rezbots").
		const float hRez = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
		if (ArmyOneCurrencyOn()) {
			// One currency (TUNE_ARMY_ONE_CURRENCY): the medic fills its own cost of the gap, and the wrecks
			// are the m/s it can eat -- not a stock over the payback horizon (armrectr 35,464 against armham 424).
			if (armyGap > Catalog::gCostM[rezDef])
				gainM *= Catalog::gCostM[rezDef] / armyGap;
			if (rezEat * eFeedA > gainM)
				gainM = rezEat * eFeedA;
		} else {
			const float lifeG = RezLifeGain(rezDef, rezEat * eFeedA, gainM, hM, hRez);
			if (ai.GetTunable("apex_rez_life", TUNE_REZ_LIFE) > 0.f)
				gainM = lifeG;
			else if (rezEat * eFeedA * ((hRez > 1.f) ? hRez : 900.f) > gainM)
				gainM = rezEat * eFeedA * ((hRez > 1.f) ? hRez : 900.f);
		}
		// apex-patch (local) 135: very-safe corpses waiting grow the fleet over time, one more bot per apex_rez_grow_s
		// of game while they wait, valued at the unit the corpse raises
		const float rgWait = Builder::RzSafeWaitM();
		if (rgWait > 0.f) {
			const float rgStep = ai.GetTunable("apex_rez_grow_s", TUNE_REZ_GROW_S);
			const int rgCap = 1 + ai.frame / (((rgStep > 1.f) ? int(rgStep) : 300) * SECOND);
			const int rgHave = RezFleetHave();
			const float rgShare = ai.GetTunable("apex_rez_wreck_share", TUNE_REZ_WRECK_SHARE);
			float rgGain = rgWait / ((rgShare > 0.05f) ? rgShare : 0.05f);
			if (ArmyOneCurrencyOn())
				rgGain /= 60.f;
			if ((rgHave < rgCap) && (rgHave < RezFleetCap()) && (gainM < rgGain))
				gainM = rgGain;
		}
		// apex-patch (local) 172: a push wants more rez bots than it began with: as good as the line's best unit until they stand
		const float hopOldKeep = Brain::BUDGET_MIN / Brain::BUDGET_MAX;
		const float hopKeep = (bdhKeep < hopOldKeep) ? hopOldKeep : bdhKeep;
		if (Military::HopRezShort()) {
			float hopTopV = 0.f;
			for (uint hopVi = 0; hopVi < candV.length(); ++hopVi)
				if (candV[hopVi] > hopTopV)
					hopTopV = candV[hopVi];
			const float hopGain = hopTopV * Catalog::gCostM[rezDef] / hopKeep;
			if (gainM < hopGain)
				gainM = hopGain;
		}
		const float vM = gainM / Catalog::gCostM[rezDef] * hopKeep;
		if (gainM > 0.01f) {
			candDef.insertLast(rezDef);
			candV.insertLast(vM);
			candGain.insertLast(gainM);
			sumV += vM;
		}
		if (prankNow)
			prank += " " + Catalog::Def(rezDef).GetName() + "="
				+ formatFloat(vM * 1000.f, "", 0, 2) + "(rez g"
				+ formatFloat(gainM, "", 0, 2) + ")";
		if (ai.frame >= gNextRezLog) {
			gNextRezLog = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: rezwant t=" + ai.teamId
				+ " stream=" + formatFloat(rezStream, "", 0, 2)
				+ " cap=" + formatFloat(rezCap, "", 0, 2)
				+ " have=" + rezHave
				+ " fleet=" + RezFleetHave() + "/" + RezFleetCap()
				+ " restore=" + formatFloat(rezRestore, "", 0, 2)
				+ " pLine=" + formatFloat(pLine, "", 0, 1)
				+ " pMedic=" + formatFloat(pMedic, "", 0, 1)
				+ " cov=" + formatFloat(coverShare, "", 0, 2)
					+ " gap=" + int(armyGap)
				+ " repairPs=" + formatFloat(gRezRepairRate, "", 0, 2)
				+ " wreckPs=" + formatFloat(gRezWreckRate, "", 0, 2)
				+ " v=" + formatFloat(vM * 1000.f, "", 0, 2)
				+ " sumV=" + formatFloat(sumV * 1000.f, "", 0, 0));
		}
	}
	if (OpenRaceOn() && (candDef.length() > 0))
		sumV = OpenRaceFeedPrice(fac, candDef, candV, candGain, sumV, eFeedA, rezDef, orcStall);
	// apex-patch (local) 181 D5: a plant that can build a Dragon (corcrwh) and has priced it (it is a candidate, so the seat can pay for it)
	// buys no lighter bomber meanwhile. The Liche is patch 185's.
	if (ai.GetTunable("apex_t3_share", TUNE_T3_SHARE) > 0.f) {
		int t3sxDragon = -1;
		for (uint t3sxDi = 0; t3sxDi < candDef.length(); ++t3sxDi) {
			if ((candV[t3sxDi] > 0.f) && (Catalog::Def(candDef[t3sxDi]).GetName() == "corcrwh")) {
				t3sxDragon = candDef[t3sxDi];
				break;
			}
		}
		// fix 181: only when the Dragon is affordable: half its cost in the bank, or this plant's rate over the fill window covers it
		if ((t3sxDragon >= 0) && ((Eco::MCur() >= 0.5f * Catalog::gCostM[t3sxDragon]) || (FacMetalRate(fac) * armyFillS >= Catalog::gCostM[t3sxDragon]))) {
			for (uint t3sxBi = 0; t3sxBi < candDef.length(); ++t3sxBi) {
				const int t3sxBd = candDef[t3sxBi];
				if ((candV[t3sxBi] <= 0.f) || !Air::IsBomberDef(t3sxBd) || Air::IsAtomicDef(t3sxBd))
					continue;
				sumV -= candV[t3sxBi];
				candV[t3sxBi] = 0.f;
				candGain[t3sxBi] = 0.f;
				if (prankNow)
					prank += " " + Catalog::Def(t3sxBd).GetName() + ":dragon-first";
			}
			if (sumV < 0.f)
				sumV = 0.f;
		}
	}
	Perf::Add("prod.cands", _tProds);
	if (prankNow && (prank.length() > 0)) {
		gNextProdRankOf[prankUid] = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: prodrank fac=" + fac.circuitDef.GetName()
			+ " t=" + ai.teamId
			+ " inc=" + formatFloat(Eco::MInc(), "", 0, 0)
			+ " gap=" + int(armyGap) + " src=" + gapSrc + " wgap=" + int(waterGap) + " aT=" + int(armyT0) + " aV=" + int(armyVal0) + " ll=" + (LandLocked() ? 1 : 0)
			+ " flight=" + int(armyFlight0)
			+ " cons=" + ConFleetHave() + "/" + RezFleetCap()
			+ " n=" + candDef.length() + gYieldLog + prank
			+ " padflow=" + formatFloat(padFree, "", 0, 1)
			+ " padtop=" + ((padTop >= 0) ? Catalog::Def(padTop).GetName() : "-")
			+ " padsec=" + formatFloat(padTopS, "", 0, 1) + " padw=" + formatFloat(padW, "", 0, 2));
	}
	if ((candDef.length() == 0) || (sumV <= 0.f)) {
		gNoOrder = "no-candidate";
		return null;
	}
	// MACRO DECIDES THE MIX, MICRO PICKS THE UNIT.
	//
	// The composition target was a NUDGE on each candidate's price
	// (`apex_line_bite` x LineShortfall). Five separate attempts to make reach
	// reach its share that way all failed -- apex_range_worth, a ShieldShare
	// unwind, a range-scaled hp exponent, a standoff-exposure discount, and the
	// tier fade -- and the metal-weighted reach share never left 0.04-0.07
	// against a target of 0.35. It cannot work: the per-metal spread between a
	// Sheldon (0.16 dps/metal) and a Termite (0.61) is about twelvefold, and a
	// multiplier that also touches the competition can only buy more of
	// everything.
	//
	// A SHARE IS PRODUCED BY ALLOCATING, NOT BY WEIGHTING. So the class the
	// team owes the most metal to is chosen first, and the draw runs among that
	// class's candidates. Same shape as the two changes that DID work today:
	// the reactor slot going to the best member rather than the first asker,
	// and the defence auction ranking the team's catalogue rather than one
	// constructor's. Both worked by changing what is being chosen BETWEEN.
	//
	// Non-combat candidates (constructors, rez bots) are never filtered out --
	// they are not part of the composition and starving them would stop the
	// economy. And when no class is owed anything, or this factory builds none
	// of the owed class, the whole list stands.
	if (ai.GetTunable("apex_line_alloc", TUNE_LINE_ALLOC) > 0.f) {
		TrackLine();
		float lineTot = 0.f;
		for (int lc = 0; lc < LC_N; ++lc)
			lineTot += gLineM[lc];
		// THE MOST-OWED CLASS THIS FACTORY CAN BUILD. The team's single most-owed class idled every lab that
		// could not build it (the yield below: army 544k -> 60k when the plant that could pay never did; his
		// 11-11 hosted game, reach 0.02 of a 0.35 target with the weighting alone). A lab now pays the
		// largest debt among its own classes; the yield is left for a lab that can pay none of them.
		array<bool> canCls(LC_N, false);
		for (uint ci0 = 0; ci0 < candDef.length(); ++ci0) {
			if (LineCombat(candDef[ci0]) && !Catalog::gFlyer[candDef[ci0]] && (candV[ci0] > 0.f))
				canCls[LineClassOf(candDef[ci0])] = true;
		}
		bool anyGround = false;
		for (int lc3 = 0; lc3 < LC_N; ++lc3)
			anyGround = anyGround || canCls[lc3];
		int owedCls = -1;
		float owedM = 0.f;
		int teamCls = -1;
		float teamM = 0.f;
		for (int lc2 = 0; lc2 < LC_N; ++lc2) {
			const float owe = LineTarget(lc2) * lineTot - gLineM[lc2];
			if (owe > teamM) {
				teamM = owe;
				teamCls = lc2;
			}
			if (canCls[lc2] && (owe > owedM)) {
				owedM = owe;
				owedCls = lc2;
			}
		}
		if (owedCls < 0) {
			owedCls = teamCls;
			owedM = teamM;
		}
		if (owedCls >= 0) {
			array<int> aDef;
			array<float> aV;
			array<float> aG;
			float aSum = 0.f;
			bool anyCombat = false;
			for (uint ai2 = 0; ai2 < candDef.length(); ++ai2) {
				const int cd = candDef[ai2];
				const bool combat = LineCombat(cd) && !Catalog::gFlyer[cd];   // ground only: air keeps its own list
				if (combat && (LineClassOf(cd) != owedCls))
					continue;
				if (combat)
					anyCombat = true;
				aDef.insertLast(cd);
				aV.insertLast(candV[ai2]);
				aG.insertLast(candGain[ai2]);
				aSum += candV[ai2];
			}
			// Only take the filtered list if it still offers a combat unit --
			// otherwise this factory cannot serve the owed class and keeps its
			// full list rather than being reduced to constructors.
			// BOTH BRANCHES LOGGED. A line that only prints when the filter
			// APPLIES cannot tell "never ran" from "ran and this factory
			// cannot serve the owed class" -- the same blindness the gate
			// census exists to remove, reintroduced here on the first try.
			const bool applied = anyCombat && (aSum > 0.f);
			// THE LAB THAT CANNOT SERVE THE DEBT STANDS DOWN -- but only if
			// something else can serve it. apexearth's ruling, 2026-08-30: "If
			// T2 is available then perhaps the T1 lab does nothing. If T2 is
			// not available then the T1 lab does the best it can." Without the
			// second half this idles the whole economy on a map where nobody
			// has teched; with it, a T1 lab keeps working right up until the
			// advanced plant that can pay the debt exists.
			//
			// The debt must be worth at least one purchasable unit of the owed
			// class before anyone stands down -- an 18-metal shortfall is not a
			// reason to idle a factory. That bar is the cheapest member our own
			// plants can build, so it is read off the unit table rather than
			// chosen.
			bool yield = false;
			if (!applied && anyGround) {   // a lab with no ground fighter (an air plant) is outside the ground line: never yields to it
				const float cheapest = ClassCheapestOwned(owedCls);
				yield = (cheapest > 0.f) && (owedM >= cheapest);
			}
			if (ai.frame >= gNextAllocLog) {
				gNextAllocLog = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: linealloc t=" + ai.teamId
					+ " fac=" + fac.circuitDef.GetName()
					+ " owed=" + LineClassName(owedCls)
					+ " byM=" + int(owedM)
					+ " armyM=" + int(lineTot)
					+ (applied
						? (" APPLIED cand=" + candDef.length() + "->" + aDef.length())
						: (yield
							? (" YIELD (a plant that can serve it stands; cheapest="
								+ int(ClassCheapestOwned(owedCls)) + ")")
							: " CANNOT-SERVE, no plant can either -- best effort")));
			}
			if (yield) {
				gNoOrder = "line-alloc-yield";
				return null;
			}
			if (applied) {
				candDef = aDef;
				candV = aV;
				candGain = aG;
				sumV = aSum;
			}
		}
	}
	// apex-patch (local): an ally under a big air raid -- fighters first until it is stopped.
	if (Air::RaidDefenseLive()) {
		const float rftr = ai.GetTunable("apex_raid_ftr_mul", TUNE_RAID_FTR_MUL);
		sumV = 0.f;
		for (uint rci = 0; rci < candV.length(); ++rci) {
			if (Air::IsFighterDef(candDef[rci]))
				candV[rci] *= rftr;
			sumV += candV[rci];
		}
	}
	if (gPlan == NG_AIR) {
		sumV = 0.f;
		for (uint ci = 0; ci < candV.length(); ++ci) {
			const int cd = candDef[ci];
			if (Catalog::gFlyer[cd] && !Catalog::gBuilder[cd] && (Catalog::gPower[cd] > 1.f))
				candV[ci] *= PlanAirMult();
			sumV += candV[ci];
		}
	}
	if (PersOn())
		sumV = PersProdApply(candDef, candV, sumV);
	array<float> facMult;
	sumV = NnFacScore(fac, candDef, candV, candGain, facMult);
	// The share a dominated unit loses stays in sumV as the better line's
	// ticket: drawn, this line orders nothing and the better line spends it.
	// Off, the shares are still taken so lineobs-stat reads the shadow.
	// ...only while the better line can spend it: a spilling bank is metal no line is drawing, and the dominated unit
	// beats wasting it (his 11-11 watch: twenty idle labs on line-obsolete while metal overflowed).
	float obsM = 0.f;
	{
		const bool loOn = LineObsOn();
		const int askTier = PlantTier(fid);
		const float mStore = aiEconomyMgr.metal.storage;
		const float mFill = (mStore > 1.f) ? Eco::MCur() / mStore : 0.f;
		const float obsSpill = (Eco::MInc() > Eco::MPull()) ? ((mFill < 1.f) ? mFill : 1.f) : 0.f;
		for (uint ci = 0; ci < candV.length(); ++ci) {
			const float s0 = LineObsShare(candDef[ci], askTier);
			const float s = s0 + (1.f - s0) * obsSpill;
			if (loOn && (s < 1.f)) {
				obsM += candV[ci] * (1.f - s);
				candV[ci] *= s;
			}
		}
		++gLoOrders;
		LineObsLog();
	}
	// apex-patch (local) 153: the final price of a combat unit, after every filter above, takes its freshness (counters 1.0)
	// ...renormalised over the rotated entries, so the plant's total ticket keeps its scale (it changes the split among combat
	// units, not whether the plant orders)
	if (RotateOn()) {
		float rotBefore = 0.f;
		float rotAfter = 0.f;
		for (uint rotI = 0; rotI < candDef.length(); ++rotI) {
			const float rotM = RotateMul(candDef[rotI]);
			if (rotM != 1.f) {
				rotBefore += candV[rotI];
				rotAfter += candV[rotI] * rotM;
			}
		}
		if ((rotBefore > 0.f) && (rotAfter > 0.f)) {
			const float rotK = rotBefore / rotAfter;
			for (uint rotJ = 0; rotJ < candDef.length(); ++rotJ) {
				const float rotN = RotateMul(candDef[rotJ]);
				if (rotN != 1.f)
					candV[rotJ] *= rotN * rotK;
			}
		}
	}
	// Like the obsolete share, the upkeep charge stays in sumV as a no-order ticket.
	const float upM0 = UpkeepCharge(candDef, candV);
	const float upM = UpkeepOn() ? upM0 : 0.f;
	gRedrawObsM = obsM;
	gRedrawUpM = upM;
	// Deterministic weighted pick: seeded from frame+line so replays hold.
	uint h = uint(ai.frame) * 2654435761 + uint(fac.id) * 40503
			+ uint(slot) * 2246822519;
	h ^= (h >> 13);
	const float rollF = float(h % 10000) / 10000.f;
	UpkeepNote(candDef, sumV, rollF);
	VScaleLabNote(candDef, candV);
	float roll = rollF * sumV;
	uint pick = 0;
	bool hit = false;
	if (LabBestOn()) {
		// THE BEST-PRICED UNIT (his 10-19: a new T2 lab's first unit was an Incinerator at 784 over the T2 con at
		// 2,494, drawn at one in ten). Each slot is priced again with the last one pending, so a unit's price
		// falls as its kind comes; the no-order tickets win when they outweigh every candidate together.
		float candSum = 0.f;
		for (uint ci = 0; ci < candV.length(); ++ci) {
			candSum += candV[ci];
			if (candV[ci] > candV[pick])
				pick = ci;
		}
		hit = (candV.length() > 0) && (candV[pick] > 0.f) && (candSum >= obsM + upM);
		roll = hit ? 0.f : ((obsM >= upM) ? upM + 1.f : 0.f);
	} else {
		for (uint ci = 0; ci < candV.length(); ++ci) {
			roll -= candV[ci];
			if (roll <= 0.f) {
				pick = ci;
				hit = true;
				break;
			}
		}
	}
	if (!hit && (obsM + upM > 0.f)) {
		if (roll > upM) {
			++gLoDefer;
			gNoOrder = "line-obsolete";
		} else {
			gNoOrder = "unit-upkeep";
		}
		return null;
	}
	best = candDef[pick];
	if (PersOn())
		PersNotePick(best);
	bestV = candV[pick];
	bestGain = candGain[pick];
	gRedrawDef = candDef;
	gRedrawV = candV;
	gRedrawGain = candGain;
	gRedrawEb = ebOn;
	gRedrawSum = sumV;
	gRedrawFac = int(fac.id);
	gRedrawAt = ai.frame;
	// Priced in the same currency; factory time is free while the line idles.
	// OPPORTUNITY FLOOR: the draw compares a line's candidates only against
	// each other, so a saturated line kept producing v=1.2 cons while
	// fusion money earned v=30+ outside (measured: 22 armacks, 1 fusion).
	// The floor is a SCARCITY question, gated on FreeMetalFlow: with
	// unspent flow standing, an idle line is pure waste whatever the EMA
	// says. The old OverflowM gate (bank at 80% storage) opened far too
	// late, and the per-metal EMA compare structurally idled every
	// expensive T2 line meanwhile (A/B, seed 5: 1 produce decide in 5.5
	// minutes at floor 0.25 vs a real stream at 0). In true scarcity the
	// per-metal compare is right -- metal IS the constraint there.
	if ((FreeMetalFlow() <= 0.5f) && (gWantEmaV > 0.f)
		&& (bestV < gWantEmaV
			* ai.GetTunable("apex_line_floor", TUNE_LINE_FLOOR))) {
		gNoOrder = "line-floor v=" + formatFloat(bestV * 1000.f, "", 0, 2)
				+ " ema=" + formatFloat(gWantEmaV * 1000.f, "", 0, 2);
		return null;
	}
	float vE;
	if (FlowEHeld(fac, best, bestGain, bestV, vE)) {
		gNoOrder = "line-floor-e v=" + formatFloat(vE * 1000.f, "", 0, 2)
				+ " ema=" + formatFloat(gWantEmaV * 1000.f, "", 0, 2);
		return null;
	}
	AiLog("apex: decide t=" + ai.teamId + " " + fac.circuitDef.GetName() + " #" + fac.id
		+ " -> produce:" + Catalog::Def(best).GetName()
		+ " v=" + formatFloat(bestV * 1000.f, "", 0, 2)
		+ " (gain=" + formatFloat(bestGain, "", 0, 2)
		+ " m=" + formatFloat(Catalog::gCostM[best], "", 0, 0)
		+ " serving=" + ServingCons()
		+ " hands=" + formatFloat(EtaHandsShare(), "", 0, 2)
		+ " lathe=" + formatFloat(starterNeed, "", 0, 0) + "/" + formatFloat(BPCapacity(), "", 0, 0)
		+ " room=" + formatFloat(feedRoom, "", 0, 2) + ")");
	if (DecideLogOn())
		NnFacRecord(fac, candDef, candV, candGain, sumV, pick, facMult);
	return Catalog::Def(best);
}


// apex-patch (local) 125: MATCH THEIR HEAVIEST T3 (spec docs/superpowers/specs/2026-12-18-apex-record-per-metal-
// design.md). At a T3 plant, while an enemy T3 is remembered (Military::FoeT3Combat), a T3 mobile ground combat type
// weaker (Catalog::gCombat) than apex_t3_match times it is skipped -- unless none of the plant's such types is strong
// enough, when only the strongest is kept. Constructors, AA and other unscored types are never judged.
int gT3LogAt = -999999;
int gT3Skipped = 0;     // T3Weak skips during the current decision
bool gT3Off = false;    // the rule suspended for a re-decision
// review 125: a strong unit can still be refused by a later filter (reach, aff0, outclassed), so the weak ones it
// skipped would leave the plant idle. A decision that ends with no order after the rule skipped something is made
// once more without the rule.
CCircuitDef@ ConOrderT3Pick(CCircuitUnit@ t3Fu, int t3Line, int t3Slot)
{
	gT3Skipped = 0;
	gT3Off = false;
	CCircuitDef@ t3R = ConOrderForInner(t3Fu, t3Line, t3Slot);
	if ((t3R !is null) || (gT3Skipped == 0))
		return t3R;
	const int t3Was = gT3Skipped;
	gT3Off = true;
	@t3R = ConOrderForInner(t3Fu, t3Line, t3Slot);
	gT3Off = false;
	AiLog(Factory::T() + "apex: t3-match t=" + ai.teamId + " fac=" + t3Fu.circuitDef.GetName() + " ev=fallback skipped="
		+ t3Was + " pick=" + ((t3R !is null) ? t3R.GetName() : "-"));
	return t3R;
}
// apex-patch (local) 146 (spec docs/superpowers/specs/2026-12-19-apex-t3-mix-design.md): HEAVIES PLUS A MIX (user 2026-12-19: "how come our AI only building
// the heaviest T3, it doesn't even built T3 Arm units"; "Heavies plus a mix"). 125's skip of every T3 weaker than
// apex_t3_match times the enemy's heaviest becomes a share: while lighter types are under their cap of the seat's recent
// judged T3 orders, T3Weak skips nothing and the market prices them; at the cap it is 125 exactly.
// ACCEPTED: the cap is a ceiling, not a quota, and the first orders of the ring swing it widely.
array<int> gT3MixRing;   // 1 = light, 0 = heavy, the last apex_t3_mix_n judged T3 orders of this seat
int gT3MixLogAt = 0;

float T3MixCap()
{
	return BankRich() ? ai.GetTunable("apex_t3_mix_light_waste", TUNE_T3_MIX_LIGHT_WASTE)
		: ai.GetTunable("apex_t3_mix_light", TUNE_T3_MIX_LIGHT);
}

float T3MixShare()
{
	if (gT3MixRing.length() == 0)
		return 0.f;
	int t3mL = 0;
	for (uint t3mI = 0; t3mI < gT3MixRing.length(); ++t3mI)
		t3mL += gT3MixRing[t3mI];
	return float(t3mL) / float(gT3MixRing.length());
}

// lighter T3 is still under its share: no skip
bool T3MixLightOk()
{
	if (ai.GetTunable("apex_t3_mix_light", TUNE_T3_MIX_LIGHT) <= 0.f)
		return false;
	return T3MixShare() < T3MixCap();
}

void T3MixRecord(CCircuitUnit@ t3mFac, CCircuitDef@ t3mDef)
{
	if ((t3mFac is null) || (t3mFac.circuitDef is null) || (t3mDef is null) || (PlantTier(int(t3mFac.circuitDef.id)) < 3)
		|| !T3Judged(int(t3mDef.id)))
		return;
	const float t3mFoe = Military::FoeT3Combat();
	const float t3mK = ai.GetTunable("apex_t3_match", TUNE_T3_MATCH);
	if ((t3mFoe <= 0.f) || (t3mK <= 0.f))
		return;
	gT3MixRing.insertLast((Catalog::gCombat[int(t3mDef.id)] >= t3mK * t3mFoe) ? 0 : 1);
	int t3mN = int(ai.GetTunable("apex_t3_mix_n", TUNE_T3_MIX_N));
	if (t3mN < 1)
		t3mN = 1;
	while (int(gT3MixRing.length()) > t3mN)
		gT3MixRing.removeAt(0);
	if (ai.frame >= gT3MixLogAt) {
		gT3MixLogAt = ai.frame + 60 * SECOND;
		int t3mLight = 0;
		for (uint t3mI = 0; t3mI < gT3MixRing.length(); ++t3mI)
			t3mLight += gT3MixRing[t3mI];
		AiLog(Factory::T() + "apex: t3-mix t=" + ai.teamId + " heavy=" + (int(gT3MixRing.length()) - t3mLight) + " light=" + t3mLight
			+ " share=" + formatFloat(T3MixShare(), "", 0, 2) + " cap=" + formatFloat(T3MixCap(), "", 0, 2)
			+ " waste=" + (BankRich() ? 1 : 0));
	}
}

// apex-patch (local) 148 (spec docs/superpowers/specs/2026-12-19-apex-rich-lines-design.md): A RICH BANK KEEPS THE LINES PRODUCING
// (user 2026-12-19: "t5 has a lot of M and E, but gantry is not working"). 14 of t5's 16 gantry idles were no-candidate
// beside a 18,007 / 19,050 metal bank: sinkGap is 0 whenever overflow buys hands, and gap0 refused the whole T3 list.
bool gRlWaive = false;   // the idle pass is running: the gap test is waived
int gRlHeavy = 0;        // 0 either class, 1 only T3 as strong as 125 asks, 2 only the lighter ones
int gRlAt = -1;
float gRlLine = 0.f;
int gRlLogAt = -999999;

bool RichLinesOn()
{
	return ai.GetTunable("apex_rich_lines", TUNE_RICH_LINES) > 0.f;
}

// each working plant's share of the spare bank, m/s, once a frame
float RichLineM()
{
	if (gRlAt == ai.frame)
		return gRlLine;
	gRlAt = ai.frame;
	gRlLine = 0.f;
	if (!RichLinesOn() || !BankRich())
		return 0.f;
	int rlN = 0;
	for (uint rlI = 0; rlI < Factory::gFacUnits.length(); ++rlI) {
		if (LabNanoServes(Factory::gFacUnits[rlI]))
			++rlN;
	}
	if (rlN > 0)
		gRlLine = BkSpareM() / float(rlN);
	return gRlLine;
}

// A T3 plant never idles on a rich bank: the decision, 125's fallback included, found nothing, so once more with the T3 rule
// and the gap test waived. 146's preferred class first (the heavy once the light share is at its cap, else a light), then
// the other. Reach, upkeep and unbuildable refusals stand.
CCircuitDef@ ConOrderRichIdle(CCircuitUnit@ rlFu, int rlLine, int rlSlot)
{
	if (!RichLinesOn() || !BankRich() || (rlFu is null) || (rlFu.circuitDef is null)
		|| (PlantTier(int(rlFu.circuitDef.id)) < 3))
		return null;
	const bool rlHeavyFirst = !T3MixLightOk();
	gRlWaive = true;
	gT3Off = true;
	gRlHeavy = rlHeavyFirst ? 1 : 2;
	CCircuitDef@ rlR = ConOrderForInner(rlFu, rlLine, rlSlot);
	if (rlR is null) {
		gRlHeavy = rlHeavyFirst ? 2 : 1;
		@rlR = ConOrderForInner(rlFu, rlLine, rlSlot);
	}
	gRlWaive = false;
	gT3Off = false;
	gRlHeavy = 0;
	if (ai.frame >= gRlLogAt) {
		gRlLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: t3-rich t=" + ai.teamId + " fac=" + rlFu.circuitDef.GetName()
			+ " pick=" + ((rlR !is null) ? rlR.GetName() : "-") + " why=idle");
	}
	return rlR;
}
CCircuitDef@ ConOrderT3(CCircuitUnit@ t3Fu, int t3Line, int t3Slot)
{
	CCircuitDef@ t3mR = ConOrderT3Pick(t3Fu, t3Line, t3Slot);
	if (t3mR is null)
		@t3mR = ConOrderRichIdle(t3Fu, t3Line, t3Slot);   // apex-patch (local) 148
	T3MixRecord(t3Fu, t3mR);
	return t3mR;
}
bool T3Judged(int t3D)
{
	return (DefTier(t3D) == 3) && Catalog::gMobile[t3D] && !Catalog::gFlyer[t3D] && !Catalog::gBuilder[t3D]
		&& WorthScorable(t3D) && !AirOnlyAA(t3D);
}
bool T3Weak(int t3D, int t3Fac, const array<int>@ t3Prods)
{
	if (gRlWaive && (gRlHeavy != 0) && (PlantTier(t3Fac) >= 3) && T3Judged(t3D)) {   // apex-patch (local) 148: the idle pass takes one class
		const float rlFoe = Military::FoeT3Combat();
		const bool rlStrong = (rlFoe <= 0.f) || (Catalog::gCombat[t3D] >= ai.GetTunable("apex_t3_match", TUNE_T3_MATCH) * rlFoe);
		return (gRlHeavy == 1) ? !rlStrong : rlStrong;
	}
	const float t3K = ai.GetTunable("apex_t3_match", TUNE_T3_MATCH);
	if (gT3Off || (t3K <= 0.f) || (PlantTier(t3Fac) < 3) || !T3Judged(t3D))
		return false;
	const float t3Foe = Military::FoeT3Combat();
	if (t3Foe <= 0.f)
		return false;
	if (T3MixLightOk())   // apex-patch (local) 146: lighter T3 under its share is priced, not skipped
		return false;
	const float t3Need = t3K * t3Foe;
	if (Catalog::gCombat[t3D] >= t3Need)
		return false;
	bool t3Any = false;
	int t3Best = -1;
	for (uint t3I = 0; t3I < t3Prods.length(); ++t3I) {
		const int t3P = t3Prods[t3I];
		if (!Catalog::gAvailable[t3P] || !T3Judged(t3P))
			continue;
		if (Catalog::gCombat[t3P] >= t3Need)
			t3Any = true;
		if ((t3Best < 0) || (Catalog::gCombat[t3P] > Catalog::gCombat[t3Best]))
			t3Best = t3P;
	}
	if (!t3Any && (t3Best == t3D))
		return false;   // none is strong enough: the strongest stays
	++gT3Skipped;
	if (ai.frame >= gT3LogAt + 60 * SECOND) {   // ACCEPTED (review 125): one throttle for all plants, not per plant
		gT3LogAt = ai.frame;
		AiLog(Factory::T() + "apex: t3-match t=" + ai.teamId + " fac=" + Catalog::Def(t3Fac).GetName()
			+ " foe=" + Military::gFoeT3Name + " foeCombat=" + formatFloat(t3Foe, "", 0, 0)
			+ " skip=" + Catalog::Def(t3D).GetName() + " combat=" + formatFloat(Catalog::gCombat[t3D], "", 0, 0)
			+ " any=" + (t3Any ? 1 : 0) + " best=" + ((t3Best >= 0) ? Catalog::Def(t3Best).GetName() : "-"));
	}
	return true;
}
}  // namespace Market
