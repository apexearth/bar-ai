namespace Market {

// apex-patch (local) 218: OUTPOSTS GROW (swap only the where). An outpost's crew (outpost.as, 216) also buys the economy wants the
// whole bot has already decided it needs -- plants, tech plants, an air plant, energy, converters, nanos, storage -- and places them at
// the outpost instead of at home. Nothing about WHAT is bought changes: the same proposers answer, and only the site, the walk charged
// and the count of plants (per base, not per bot) differ. Switch: apex_outpost_grow (0 = 216 as installed); apex_outpost 0 turns off both.
//
// ACCEPTED: an outpost's buildings get the engine's plain placement (plants face the map centre; the DLL's base grid covers home only, 2,200).
// ACCEPTED: the outpost builds what the whole bot needs; a bot that needs no plant buys none there either.
// ACCEPTED: plants keep 300 from the outpost's extractors only; towers are not looked for (the engine's own placement keeps them off the ground it holds).

const float OGR_MEX_GAP = 300.f;     // a plant stands this far from every extractor of the outpost
const float OGR_RING = 300.f;        // site search ring step, out to the outpost's radius (OpoR, 229; OPO_WORK_R at 218)
const float OGR_SITE_GAP = 120.f;    // a new site keeps this far from a request already standing

int gOgrOnV = -1;
bool OgrOn()
{
	if (gOgrOnV < 0)
		gOgrOnV = (OpoOn() && (ai.GetTunable("apex_outpost_grow", TUNE_OUTPOST_GROW) > 0.f)) ? 1 : 0;
	return gOgrOnV > 0;
}

int OgrPlantCap()
{
	int ogC = int(ai.GetTunable("apex_outpost_plants", TUNE_OUTPOST_PLANTS));
	// apex-patch (local) 250: rung 4 of the spill ladder lifts the cap while it is open (never lowers it)
	if (RungOpen(4)) {
		const int spoC = int(ai.GetTunable("apex_spill_outpost_plants", TUNE_SPILL_OUTPOST_PLANTS));
		if (spoC > ogC)
			ogC = spoC;
	}
	return (ogC < 1) ? 1 : ogC;
}

// The kinds an outpost crew buys at the outpost: the economy wants. A super want counts only as the air plant.
bool OgrWantKind(Want@ w)
{
	if (w is null)
		return false;
	const int ogK = w.kind;
	if (ogK == WK_SUPER)
		return (w.spotId == SC_AIRPLANT) || (OspWantClass(w) >= 0);   // apex-patch (local) 221: and a tech 2 outpost's gantry, anti-nuke or silo
	return (ogK == WK_PLANT) || (ogK == WK_TECH) || (ogK == WK_ENERGY) || (ogK == WK_CONVERT)
		|| (ogK == WK_NANO) || (ogK == WK_STORE);
}

// The outpost slot of an asker whose wants are shaped for an outpost, else -1.
int OgrAskSlot(CCircuitUnit@ unit)
{
	if ((unit is null) || !OgrOn())
		return -1;
	return OpoSlotOf(unit);
}

//------------------------------------------------------------------------------
// D5 per-base plant counts: the plants of each live outpost, read off the ledger once a second.
//------------------------------------------------------------------------------
int gOgrScanAt = -999999;
array<int> gOgrDefs;      // def of a plant row inside an outpost's area
array<int> gOgrSlot;      // ...and that outpost
array<bool> gOgrDone;     // ...finished
array<AIFloat3> gOgrPos;  // ...where it stands

void OgrScan(bool force)
{
	if (!force && (ai.frame - gOgrScanAt < SECOND))
		return;
	gOgrScanAt = ai.frame;
	gOgrDefs.resize(0);
	gOgrSlot.resize(0);
	gOgrDone.resize(0);
	gOgrPos.resize(0);
	if (gOpoAny <= 0)
		return;
	for (uint ogI = 0; ogI < ComLen(); ++ogI) {
		const int ogD = gComDef[ogI];
		if (!Catalog::ValidId(ogD) || Catalog::gMobile[ogD] || (Catalog::gBuildsList[ogD].length() == 0))
			continue;
		if (((gComState[ogI] & CS_ANY) == 0) || ComAbandoned(ogI) || !OnMap(gComPos[ogI]))
			continue;
		const int ogS = OpoOwnerAt(gComPos[ogI]);   // apex-patch (local) 229: the outpost that owns the ground (its radius, nearer than home)
		if (ogS >= 0) {
			gOgrDefs.insertLast(ogD);
			gOgrSlot.insertLast(ogS);
			gOgrDone.insertLast(gComState[ogI] == CS_FINISHED);
			gOgrPos.insertLast(gComPos[ogI]);
		}
	}
}

// Plants of outpost s (of def d, or every def when d < 0), finished or ordered and not abandoned.
int OgrPlantsAt(int s, int d, bool doneOnly)
{
	OgrScan(false);
	int ogN = 0;
	for (uint ogK = 0; ogK < gOgrDefs.length(); ++ogK) {
		if (gOgrSlot[ogK] != s)
			continue;
		if ((d >= 0) && (gOgrDefs[ogK] != d))
			continue;
		if (doneOnly && !gOgrDone[ogK])
			continue;
		++ogN;
	}
	return ogN;
}

// apex-patch (local) 221: plants of outpost s that count against the cap: every plant but a gantry while outpost supers are on
int OgrCapCount(int s)
{
	OgrScan(false);
	const bool ogSkipG = OspOn();
	const bool ogSkipW = OnvOn();   // apex-patch (local) 222: the naval outpost's yard is outside the cap too
	int ogN = 0;
	for (uint ogK = 0; ogK < gOgrDefs.length(); ++ogK) {
		if (gOgrSlot[ogK] != s)
			continue;
		if (ogSkipG && IsGantryDef(gOgrDefs[ogK]))
			continue;
		if (ogSkipW && (PlantClass(gOgrDefs[ogK]) == PC_WATER))
			continue;
		++ogN;
	}
	return ogN;
}

int OgrAirAt(int s)
{
	OgrScan(false);
	int ogN = 0;
	for (uint ogK = 0; ogK < gOgrDefs.length(); ++ogK) {
		if ((gOgrSlot[ogK] == s) && (PlantClass(gOgrDefs[ogK]) == PC_AIR))
			++ogN;
	}
	return ogN;
}

// A ledger row inside outpost s's area (ProposePlant's kin loops count only these for an outpost's hand).
bool OgrRowIn(int s, uint row)
{
	return (row < gComPos.length()) && OnMap(gComPos[row]) && (OpoOwnerAt(gComPos[row]) == s);   // apex-patch (local) 229
}

// The copy count the tech proposer reads: the asker's own base's, whole bot for a home hand as today.
int OgrCopyCount(CCircuitUnit@ unit, int d)
{
	const int ogS = OgrAskSlot(unit);
	if (ogS >= 0)
		return OgrPlantsAt(ogS, d, false);
	return ComCountOf(d, CS_FINISHED) + ComCountManned(d, CS_FRAMED | CS_ORDERED);
}

// May outpost s take plant d: no water plant, no plant of a tier the outpost has outgrown, one of a def at most, at most the cap in all, one air plant.
bool OgrPlantOk(int s, int d)
{
	if (!Catalog::ValidId(d) || Catalog::gMobile[d])
		return false;
	if (Catalog::gFloater[d] || (PlantClass(d) == PC_WATER) || PlantMakesShips(d))
		return OnvYardOk(s, d);   // apex-patch (local) 222: false (as 218) unless it is the one yard of a naval outpost (outpost_naval.as); the mobile anti-nuke strip below is for land plants only
	// apex-patch (local) 218 review: the owed mobile anti-nuke plant (ProposePlant's anOwed) is sited inside home (AnPlantSiteOk), which this
	// executor never asks: a plant that makes a mobile anti-nuke stays home-only (gantries and other supers are stripped in OgrShape)
	const array<int>@ ogB = Catalog::gBuildsList[d];
	for (uint ogQ = 0; ogQ < ogB.length(); ++ogQ) {
		if (Catalog::gMobile[ogB[ogQ]] && Catalog::gAntiNuke[ogB[ogQ]])
			return false;
	}
	if ((gOpoTech[s] >= 2) && (PlantTier(d) <= 1))
		return false;
	// apex-patch (local) 221: a gantry is outside the plant cap (one per outpost is OspGate's law); no plant counts a gantry against the cap
	if (!(OspOn() && IsGantryDef(d)) && (OgrCapCount(s) >= OgrPlantCap()))
		return false;
	if (OgrPlantsAt(s, d, false) > 0)
		return false;
	if ((PlantClass(d) == PC_AIR) && (OgrAirAt(s) > 0))
		return false;
	return true;
}

//------------------------------------------------------------------------------
// D3 the walk to the outpost
//------------------------------------------------------------------------------
// The want was priced for home; an outpost hand's copy is priced for the outpost: its site is the centre (the real site is found
// at execution), and the walk the price paid is re-measured to it, the way MemoServe re-prices another asker's walk.
void OgrRetarget(CCircuitUnit@ unit, Want@ w, int s)
{
	const AIFloat3 ogC = OpoPos(s);
	w.pos = ogC;
	const float ogNew = WalkSecTo(unit, ogC);
	if ((w.walkSlope <= 0.f) || (ogNew == w.walkSec))
		return;
	const float ogBefore = w.mCost + w.tCost;
	float ogT = w.tCost + (ogNew - w.walkSec) * w.walkSlope;
	if (ogT < 0.f)
		ogT = 0.f;
	const float ogAfter = w.mCost + ogT;
	if ((ogBefore > 0.f) && (ogAfter > 0.f))
		w.value *= ogBefore / ogAfter;
	w.tCost = ogT;
	w.walkSec = ogNew;
}

// D1: shape one want an outpost hand was offered, on the hand's own copy. False drops it.
// Stripped for outpost hands: gantries, long-range guns, silos, anti-nukes, nukes (every super but the air plant), water plants.
bool OgrShape(CCircuitUnit@ unit, Want@ w, int s)
{
	// ACCEPTED: PROT_ANTINUKE is reportedly never proposed as WK_PROTECT (the anti-nuke class is HALF_SUPER, WK_SUPER); kept as a harmless guard
	if (w.kind == WK_PROTECT)
		return w.spotId != PROT_ANTINUKE;
	if (w.kind == WK_SUPER) {
		if (w.spotId != SC_AIRPLANT)
			return OspShape(unit, w, s);   // apex-patch (local) 221: a tech 2 outpost keeps a gantry, anti-nuke or silo (outpost_supers.as); every other super is stripped as in 218
	} else if (!OgrWantKind(w)) {
		return true;
	}
	if ((w.def is null) || (w.value <= 0.f))
		return true;
	const int ogD = int(w.def.id);
	if ((w.kind == WK_PLANT) || (w.kind == WK_TECH) || (w.kind == WK_SUPER)) {
		if (!OgrPlantOk(s, ogD))
			return false;
	} else if (w.kind == WK_NANO) {
		if (OgrPlantsAt(s, -1, true) <= 0)
			return false;
	}
	OgrRetarget(unit, w, s);
	return true;
}

//------------------------------------------------------------------------------
// D2 the where
//------------------------------------------------------------------------------
bool OgrSiteTaken(const AIFloat3& in p)
{
	for (uint ogI = 0; ogI < Requests::gLive.length(); ++ogI) {
		IUnitTask@ ogT = Requests::gLive[ogI];
		if ((ogT is null) || ogT.IsDead() || (ogT.buildDef is null))
			continue;
		const AIFloat3 ogP = ogT.GetBuildPos();
		if (OnMap(ogP) && (ogP.distance2D(p) < OGR_SITE_GAP))
			return true;
	}
	return false;
}

bool OgrNearMex(const array<int>@ rows, const AIFloat3& in p)
{
	for (uint ogQ = 0; ogQ < rows.length(); ++ogQ) {
		if (gLPos[uint(rows[ogQ])].distance2D(p) < OGR_MEX_GAP)
			return true;
	}
	return false;
}

// A site for def at outpost s: the engine's own placement around the centre, then ring by ring out to the work radius.
// A plant starts at the first ring and keeps off the outpost's extractors. (-1,0,-1) when nothing fits.
// apex-patch (local) 218 review: a nano turret is searched around the outpost's finished plant it serves (the nearest to the centre), in tight
// rings, not around the centre out to 1,800: a turret out of reach of every lathe helps nothing.
AIFloat3 OgrNanoAnchor(int s)
{
	const AIFloat3 ogC = OpoPos(s);
	// apex-patch (local) 235: a finished plant of this outpost with no construction turret in reach is served first: the largest floor gap, a tie the nearest the centre
	// apex-patch (local) 235 review: ACCEPTED: a bare plant with no placeable site holds the anchor until a turret is asked in reach; OgrSite's 10 s backoff bounds the retry. Only gap > 0 qualifies (raided or assist-gated plants fall through), which is intended.
	if (NanoBareOn()) {
		int obBestK = -1;
		int obBestGap = 0;
		float obBestD = 1e30f;
		for (uint obK = 0; obK < gOgrDefs.length(); ++obK) {
			if ((gOgrSlot[obK] != s) || !gOgrDone[obK])
				continue;
			if (OnvOn() && (PlantClass(gOgrDefs[obK]) == PC_WATER))
				continue;   // as below: a land nano turret is not searched round the outpost's yard
			if (NanoHaveAt(gOgrPos[obK]) != 0)
				continue;
			const int obGap = FloorGapAt(gOgrPos[obK], gOgrDefs[obK]);
			const float obD = gOgrPos[obK].distance2D(ogC);
			if ((obGap > obBestGap) || ((obGap == obBestGap) && (obBestK >= 0) && (obD < obBestD))) {
				obBestK = int(obK);
				obBestGap = obGap;
				obBestD = obD;
			}
		}
		if (obBestK >= 0)
			return gOgrPos[uint(obBestK)];
	}
	// apex-patch (local) 221: the gantry furthest under its nano want, when it (or its frame) stands at this outpost: the nano goes within 400 of it
	if (OspOn() && GantryShortSite() && (OpoOwnerAt(gGantryShortPos) == s))   // apex-patch (local) 229
		return gGantryShortPos;
	AIFloat3 ogBest = ogC;
	float ogBd = 1e30f;
	for (uint ogK = 0; ogK < gOgrDefs.length(); ++ogK) {
		if ((gOgrSlot[ogK] != s) || !gOgrDone[ogK])
			continue;
		if (OnvOn() && (PlantClass(gOgrDefs[ogK]) == PC_WATER))
			continue;   // apex-patch (local) 222: a land nano turret is not searched round the outpost's yard
		const float ogD = gOgrPos[ogK].distance2D(ogC);
		if (ogD < ogBd) {
			ogBd = ogD;
			ogBest = gOgrPos[ogK];
		}
	}
	return ogBest;
}

AIFloat3 OgrSite(int s, CCircuitDef@ def, bool plant, bool nano, float gap = 0.f)   // apex-patch (local) 221: gap > 0 (a gantry) also keeps that far from plants and towers
{
	const AIFloat3 ogC = OpoPos(s);
	const AIFloat3 ogOrg = nano ? OgrNanoAnchor(s) : ogC;
	const float ogStep = nano ? 100.f : OGR_RING;
	const int ogLast = nano ? 4 : int(gOpoR[s] / OGR_RING + 0.999f);   // apex-patch (local) 229: rings out to the slot's radius (6 at 1,800)
	const array<int>@ ogRows = MexRows();
	for (int ogRing = (plant ? 1 : 0); ogRing <= ogLast; ++ogRing) {
		const float ogR = float(ogRing) * ogStep;
		const int ogSteps = (ogRing == 0) ? 1 : 6;
		for (int ogA = 0; ogA < ogSteps; ++ogA) {
			const float ogAng = float(ogA) * 1.0471976f + float(ogRing) * 0.35f;
			const AIFloat3 ogAsk(ogOrg.x + cos(ogAng) * ogR, ogOrg.y, ogOrg.z + sin(ogAng) * ogR);
			if (!OnMap(ogAsk))
				continue;
			const AIFloat3 ogSite = ai.FindBuildSiteNear(def, ogAsk, 200.f);
			if (!OnMap(ogSite) || (OpoOwnerAt(ogSite) != s) || OgrSiteTaken(ogSite))   // apex-patch (local) 229: inside the slot's area and not home's ground
				continue;
			if (plant && OgrNearMex(ogRows, ogSite))
				continue;
			if ((gap > 0.f) && !OspClear(s, ogSite, gap))   // apex-patch (local) 221
				continue;
			return ogSite;
		}
	}
	return AIFloat3(-1.f, 0.f, -1.f);
}

int gOgrFailAt = 0;
// apex-patch (local) 218 review: a search that found no site (up to 37 engine calls) is not repeated for the same def at the same outpost for 10 s
array<int> gOgrNoAt(OPO_SLOTS, 0);
array<int> gOgrNoDef(OPO_SLOTS, -1);

// A task the outpost's hand was handed that stands outside the outpost's area (Take folds a factory ask onto a live request of the same def
// anywhere): the hand must not walk off to it.
bool OgrOutside(int s, IUnitTask@ t)
{
	if (t is null)
		return false;
	const AIFloat3 ogP = t.GetBuildPos();
	return OnMap(ogP) && (OpoOwnerAt(ogP) != s);   // apex-patch (local) 229
}

// The mirror: a home hand handed an economy task inside a staffed outpost's area (the commander aside).
bool OgrHomeStrays(CCircuitUnit@ unit, IUnitTask@ t)
{
	if ((t is null) || (OpoSlotOf(unit) >= 0) || unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return false;
	return OpoAreaPos(t.GetBuildPos());
}

// The executor for an outpost hand's economy want: the same defs, placed at the outpost. Null when it cannot be placed or taken.
IUnitTask@ OgrExecute(CCircuitUnit@ unit, Want@ w, int s)
{
	if ((w.def is null) || !gOpoLive[s])
		return null;
	const int ogD = int(w.def.id);
	const int ogK = w.kind;
	// apex-patch (local) 221: a tech 2 outpost's gantry (a plant), anti-nuke or silo (a big gun: ring 1 out, off the extractors, like a plant)
	const int ogC = OspWantClass(w);
	const bool ogBig = (ogC == SC_ANTINUKE) || (ogC == SC_SILO);
	const bool ogGant = (ogC == SC_GANTRY);
	if ((ogC >= 0) && ((gOpoTech[s] < 2) || (OspGate(s, ogC) != "")))
		return null;
	const bool ogPlant = ((ogK == WK_PLANT) || (ogK == WK_TECH) || (ogK == WK_SUPER)) && !ogBig;
	if (ogPlant) {
		OgrScan(true);
		if (!OgrPlantOk(s, ogD))
			return null;
	} else if ((ogK == WK_NANO) && (OgrPlantsAt(s, -1, true) <= 0)) {
		return null;
	}
	if (ogGant) {
		IUnitTask@ ogJoin = JoinBig(unit, w);   // as the home gantry path: join one already rising before opening another
		if (ogJoin !is null) {
			if (OgrOutside(s, ogJoin))
				return null;
			return ogJoin;
		}
	}
	if ((ai.frame < gOgrNoAt[s]) && (gOgrNoDef[s] == ogD))
		return null;
	// apex-patch (local) 222: a naval outpost's yard stands at the slot's cached wet site (outpost_naval.as), not on the land ring search
	const bool ogYard = ogPlant && OnvOn() && IsWetYardDef(w.def);
	const bool ogUw = (ogK == WK_ENERGY) && w.posted && (gExecWhy == "spilloutpost") && SpoUwDef(ogD) && OnvAsk(s);   // apex-patch (local) 250: the underwater fusion of rung 4's kit stands at the naval outpost's wet site
	AIFloat3 ogAt;
	if (ogYard)
		ogAt = OnvPlaceAt(w.def, s);
	else if (ogUw)
		ogAt = SpoUwSite(w.def, s);
	else
		ogAt = OgrSite(s, w.def, ogPlant || ogBig, ogK == WK_NANO, ogGant ? OspGantGap(w.def) : 0.f);
	if (!ogYard && !ogUw && (ogK != WK_NANO) && !ogGant)   // apex-patch (local) 229 review: only the radius-bound ring searches count (not a nano's tight rings, not a gantry's gap search)
		OmbNoteSearch(s, ogD, ogAt, OnMap(ogAt));   // apex-patch (local) 229: a land site search, success or failure, counts toward this outpost's radius
	if (!OnMap(ogAt)) {
		gOgrNoAt[s] = ai.frame + 10 * SECOND;
		gOgrNoDef[s] = ogD;
		if (ai.frame >= gOgrFailAt) {
			gOgrFailAt = ai.frame + 30 * SECOND;
			AiLog(Factory::T() + "apex: outpost-build t=" + ai.teamId + " id=" + gOpoId[s] + " kind=" + KindName(ogK)
				+ " def=" + w.def.GetName() + " site=none");
		}
		return null;
	}
	if (ogYard && YardRefuse(unit, w.def, ogAt)) {   // apex-patch (local) 222: a hand that cannot reach the wet site is not sent (another crew hand may be)
		OnvSkipLog(s, "reach");
		return null;
	}
	Task::BuildType ogBt = Task::BuildType::FACTORY;
	float ogCover = 256.f;
	float ogShake = 0.f;
	if (ogBig) {   // apex-patch (local) 221: the home anti-nuke and silo build type, radius and shake (execute.as)
		ogBt = Task::BuildType::BIG_GUN;
		ogCover = 300.f;
		ogShake = SQUARE_SIZE * 16.f;
	}
	if (ogK == WK_ENERGY) {
		ogBt = Task::BuildType::ENERGY;
		ogCover = 128.f;
	} else if (ogK == WK_CONVERT) {
		ogBt = Task::BuildType::CONVERT;
		ogCover = 128.f;
	} else if (ogK == WK_STORE) {
		ogBt = Task::BuildType::CONVERT;
		ogCover = 120.f;
	} else if (ogK == WK_NANO) {
		ogBt = Task::BuildType::NANO;
		ogCover = 64.f;
	}
	if (ogPlant && !ogGant)   // apex-patch (local) 221: the home gantry path tells the team nothing here either
		ai.PublishTeamValue("plant" + ogD, 1.f);   // told to the team at the order, as the home plant is
	IUnitTask@ ogTask = Requests::Take(unit, w.def, ogBt, Task::Priority::NORMAL, ogAt, ogCover, ogShake);
	if (ogTask is null)
		return null;
	if (OgrOutside(s, ogTask))
		return null;   // folded onto a request standing elsewhere: no outpost hand walks home to it
	w.pos = ogAt;
	if (ogYard)
		OnvGateReset(s);   // apex-patch (local) 222 review: the next hand re-reads the has-one count
	AiLog(Factory::T() + "apex: outpost-build t=" + ai.teamId + " id=" + gOpoId[s] + " kind=" + KindName(ogK)
		+ " def=" + w.def.GetName() + " d=" + int(ogAt.distance2D(OpoPos(s))));
	if (ogC >= 0)   // apex-patch (local) 221
		OspLog(s, OspKindOf(ogC), OSP_EV_ORDER, "ok", int(ogAt.distance2D(OpoPos(s))));
	return ogTask;
}

// ExecuteWant's front door (execute.as): an outpost hand's economy want goes to OgrExecute, its other wants only if they lie in its area;
// a home hand takes no economy or assist job inside a staffed outpost's area. Everything else is the old executor, untouched.
IUnitTask@ OgrRoute(CCircuitUnit@ unit, Want@ w, bool &out handled)
{
	handled = false;
	if (!OgrOn())
		return null;
	const int ogS = OpoSlotOf(unit);
	if (ogS >= 0) {
		if (OgrWantKind(w)) {
			handled = true;
			return OgrExecute(unit, w, ogS);
		}
		if (!OpoWantIn(ogS, w)) {
			handled = true;
			return null;
		}
		return null;
	}
	if ((OgrWantKind(w) || (w.kind == WK_ASSIST)) && OpoAreaPos(w.pos) && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)) {
		handled = true;
		return null;
	}
	return null;
}

//------------------------------------------------------------------------------
// D9 (apex-patch (local) 250, spec docs/superpowers/specs/2026-12-22-apex-spill-rungs-design.md part 3, rung 4 of the spill ladder): THE OUTPOST KIT.
// While RungOpen(4) the plant cap, the own-constructor cap and the crew's share are lifted (OgrPlantCap, OpoOwnCap, OpoCrewShare), and each outpost
// lacking it is offered, in this order and as a hoist ahead of 218's economy picks (why "spilloutpost", decide.as):
//   1. a T2 plant that makes T2 constructors: a land plant, or the one yard of a naval outpost where 222 allows it (OnvWants) and a crew hand can build an
//      advanced one; a want of the plant kind, so OgrExecute's checks (OgrPlantOk, site search, radius growth, yard reach) apply as for any plant;
//   2. a fusion-class generator (a generator making at least SPO_FUS_E), the underwater fusion at a naval outpost; a want of the energy kind;
//   3. nanos at the outpost's plants: no new want, 247's spill nanos and 235's bare-plant anchor (OgrNanoAnchor) already ask for them.
// One want per outpost per SPO_TRY_S. A stage another hand has ordered (a ledger row or a live request in the outpost's area) counts as had.
// A stage this hand cannot take, or that the executor could not site, does not hold the next one; the log says why.
// ACCEPTED: no T2 hand at the outpost (a plant needs a T2 constructor to build it) means the T2 plant waits; rung 4 opens at 6 minutes of spill, when
//   every reviewed seat already had T2, and 218's tech-2 promotion and 229's own constructors bring the hand.
// ACCEPTED: the hoist survives the zero-value skip only through HfKeepWhy and apex_front_zero_keep (1); with that at 0 a zero-priced kit want can be dropped.
// ACCEPTED: the want is priced as a hoist (gain 1), not through the proposers' price; it is afforded by the bank (metal cost within the bank), which a
//   seat that has spilled for 6 minutes has.
// ACCEPTED: the fusion is built whether or not energy is being wasted (ProposeEnergy's waste hold does not apply): the point is a base that runs on its
//   own energy if home falls; the metal it takes is metal that was spilling.
// ACCEPTED: at a naval outpost a hand that cannot build the underwater fusion builds a land fusion if the outpost has land to site it on.
//------------------------------------------------------------------------------
const float SPO_FUS_E = 500.f;   // a generator making at least this much energy is fusion-class (a fusion makes 1,000; solar, wind and tide make far less)
const int SPO_TRY_S = 10;        // one kit want per outpost per this many seconds

array<int> gSpoTryAt(OPO_SLOTS, -999999);
array<int> gSpoLogAt(OPO_SLOTS, -999999);
array<int> gSpoLogChgAt(OPO_SLOTS, -999999);
array<int> gSpoSig(OPO_SLOTS, -1);
array<string> gSpoWhy(OPO_SLOTS, "");
array<string> gSpoLogWhy(OPO_SLOTS, "");
array<int> gSpoWhyKit(OPO_SLOTS, -1);
array<int> gSpoWhyAt(OPO_SLOTS, -999999);

bool SpoOn()
{
	return OgrOn() && (gOpoAny > 0) && RungOpen(4);
}

// A plant of tier 2 that makes a T2 constructor: one that reaches the best extractor (land, air) or a sea constructor (a yard). Not a gantry.
bool SpoT2ConDef(int spoD)
{
	if (!Catalog::ValidId(spoD) || Catalog::gMobile[spoD] || (Catalog::gBuildsList[spoD].length() == 0) || (PlantTier(spoD) != 2) || IsGantryDef(spoD))
		return false;
	const bool spoWet = (PlantClass(spoD) == PC_WATER);
	const array<int>@ spoB = Catalog::gBuildsList[spoD];
	for (uint spoI = 0; spoI < spoB.length(); ++spoI) {
		const int spoP = spoB[spoI];
		if (!Catalog::gMobile[spoP] || !Catalog::gBuilder[spoP] || IsAssistDef(spoP) || Catalog::Def(spoP).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		if (spoWet ? SbConDef(spoP) : ReachesCeiling(spoP))
			return true;
	}
	return false;
}

// A fusion-class generator: a building that makes at least SPO_FUS_E energy and needs no vent.
bool SpoFusDef(int spoD)
{
	return Catalog::ValidId(spoD) && !Catalog::gMobile[spoD] && !Catalog::gNeedGeo[spoD] && (Catalog::gMakeE[spoD] >= SPO_FUS_E);
}

// The underwater fusion (patch 149's naval kind 4).
bool SpoUwDef(int spoD)
{
	return SpoFusDef(spoD) && (SeaKindOf(spoD) == 4);
}

// Whether a live build request of ours stands inside outpost s's area for a def the test accepts (0 = T2 plant, 1 = fusion-class generator).
bool SpoLiveAt(int spoS, int spoKind)
{
	for (uint spoI = 0; spoI < Requests::gLive.length(); ++spoI) {
		IUnitTask@ spoT = Requests::gLive[spoI];
		if ((spoT is null) || spoT.IsDead() || (spoT.buildDef is null))
			continue;
		const int spoD = int(spoT.buildDef.id);
		if (!((spoKind == 0) ? SpoT2ConDef(spoD) : SpoFusDef(spoD)))
			continue;
		const AIFloat3 spoP = spoT.GetBuildPos();
		if (OnMap(spoP) && (OpoOwnerAt(spoP) == spoS))
			return true;
	}
	return false;
}

// T2 constructor plants of outpost s, finished or ordered (the ledger), else 1 if one is a live request not yet in it.
int SpoLabsAt(int spoS)
{
	OgrScan(false);
	int spoN = 0;
	for (uint spoK = 0; spoK < gOgrDefs.length(); ++spoK) {
		if ((gOgrSlot[spoK] == spoS) && SpoT2ConDef(gOgrDefs[spoK]))
			++spoN;
	}
	if ((spoN == 0) && SpoLiveAt(spoS, 0))
		spoN = 1;
	return spoN;
}

// Fusion-class generators of outpost s, finished or ordered, else 1 if one is a live request not yet in the ledger.
int SpoFusAt(int spoS)
{
	int spoN = 0;
	for (uint spoI = 0; spoI < ComLen(); ++spoI) {
		if (!SpoFusDef(gComDef[spoI]) || ((gComState[spoI] & CS_ANY) == 0) || ComAbandoned(spoI) || !OnMap(gComPos[spoI]))
			continue;
		if (OpoOwnerAt(gComPos[spoI]) == spoS)
			++spoN;
	}
	if ((spoN == 0) && SpoLiveAt(spoS, 1))
		spoN = 1;
	return spoN;
}

// Construction turrets of ours standing in outpost s's area.
int SpoNanosAt(int spoS)
{
	int spoN = 0;
	for (uint spoI = 0; spoI < gOwnNanoPos.length(); ++spoI) {
		if (OnMap(gOwnNanoPos[spoI]) && (OpoOwnerAt(gOwnNanoPos[spoI]) == spoS))
			++spoN;
	}
	return spoN;
}

// The reason the kit's current stage is not moving, kept per outpost; "nodef" (this hand has nothing to build) yields to a more informative reason
// for a minute, so the many hands that cannot build a T2 plant do not hide why the one that can does not.
void SpoNoteWhy(int spoS, int spoKit, const string& in spoWhy)
{
	const uint spoU = uint(spoS);
	if ((spoWhy == "nodef") && (gSpoWhyKit[spoU] == spoKit) && (gSpoWhy[spoU] != "") && (gSpoWhy[spoU] != "nodef")
		&& (ai.frame - gSpoWhyAt[spoU] < 60 * SECOND))
		return;
	gSpoWhy[spoU] = spoWhy;
	gSpoWhyKit[spoU] = spoKit;
	gSpoWhyAt[spoU] = ai.frame;
}

// `spill-outpost` on a change (at most every 10 s) and as a heartbeat each minute, while rung 4 is open.
void SpoLog(int spoS, int spoKit, int spoLabs, int spoFus, int spoNano)
{
	const uint spoU = uint(spoS);
	const string spoWhy = (gSpoWhyKit[spoU] == spoKit) ? gSpoWhy[spoU] : "";
	const int spoSig = ((spoKit * 8 + ((spoLabs < 7) ? spoLabs : 7)) * 8 + ((spoFus < 7) ? spoFus : 7)) * 64 + ((spoNano < 63) ? spoNano : 63);
	const bool spoChg = ((spoSig != gSpoSig[spoU]) || (spoWhy != gSpoLogWhy[spoU])) && (ai.frame - gSpoLogChgAt[spoU] >= 10 * SECOND);
	if (!spoChg && (ai.frame - gSpoLogAt[spoU] < 60 * SECOND))
		return;
	gSpoSig[spoU] = spoSig;
	gSpoLogWhy[spoU] = spoWhy;
	gSpoLogAt[spoU] = ai.frame;
	gSpoLogChgAt[spoU] = ai.frame;
	string spoKitName = "nanos";
	if (spoKit == 0)
		spoKitName = "t2lab";
	else if (spoKit == 1)
		spoKitName = "fus";
	AiLog(Factory::T() + "apex: spill-outpost t=" + ai.teamId + " id=" + gOpoId[spoS]
		+ " kit=" + spoKitName
		+ " have=lab:" + spoLabs + ",fus:" + spoFus + ",nanos:" + spoNano + ",plants:" + OgrCapCount(spoS) + ",own:" + OpoOwnCount(spoS)
		+ " caps=plants:" + OgrPlantCap() + ",own:" + OpoOwnCap(spoS) + ",crew:" + formatFloat(OpoCrewShare(), "", 0, 2)
		+ ((spoWhy.length() > 0) ? (" why=" + spoWhy) : ""));
}

// An order was taken for a kit want (decide.as, where 249 books its dome): the outpost's 10 s gap runs from here.
void SpoNoteOrder(int spoS)
{
	if ((spoS >= 0) && (spoS < OPO_SLOTS))
		gSpoTryAt[uint(spoS)] = ai.frame;
}

// This hand's T2 plant for outpost s, or null (spoWhy says why): a yard where 222 allows an advanced one, else a land or air plant;
// the cheapest, a land plant before an air plant.
Want@ SpoLabWant(CCircuitUnit@ spoU, int spoS, string &out spoWhy)
{
	spoWhy = "nodef";
	const int spoUd = int(spoU.circuitDef.id);
	const array<int>@ spoB = Catalog::BuildsOf(spoUd);
	if (spoB is null)
		return null;
	const bool spoYardNow = OnvWants(spoS) && (gOnvT2[uint(spoS)] > 0);   // 222: this outpost may take its one yard now, and a crew hand can build an advanced one
	int spoBest = -1;
	for (uint spoI = 0; spoI < spoB.length(); ++spoI) {
		const int spoD = spoB[spoI];
		if (!Catalog::ValidId(spoD) || !Catalog::gAvailable[spoD] || !SpoT2ConDef(spoD))
			continue;
		if ((PlantClass(spoD) == PC_WATER) != spoYardNow)
			continue;   // a naval outpost that may have its yard wants the yard first; any other wants a land (or air) plant
		if (!OgrPlantOk(spoS, spoD)) {
			spoWhy = "cap";
			continue;
		}
		if ((ai.frame < gOgrNoAt[uint(spoS)]) && (gOgrNoDef[uint(spoS)] == spoD)) {
			spoWhy = "site";   // the executor found no site for it within the last 10 s (229's radius growth then retries)
			continue;
		}
		if (Catalog::gCostM[spoD] > Eco::MCur()) {
			spoWhy = "poor";
			continue;
		}
		if (EcoSeatStrict()) {   // the strict eco seat keeps only the plants EcoSeatKeeps allows (an air plant): offer it nothing the election would refuse
			Want spoProbe;
			spoProbe.kind = WK_PLANT;
			@spoProbe.def = Catalog::Def(spoD);
			if (!EcoSeatKeeps(spoProbe)) {
				spoWhy = "seat";
				continue;
			}
		}
		bool spoTake = (spoBest < 0);
		if (!spoTake) {
			const bool spoAirD = (PlantClass(spoD) == PC_AIR);
			const bool spoAirB = (PlantClass(spoBest) == PC_AIR);
			spoTake = (spoAirD != spoAirB) ? !spoAirD : (Catalog::gCostM[spoD] < Catalog::gCostM[spoBest]);   // a land plant before an air plant, then the cheaper
		}
		if (spoTake)
			spoBest = spoD;
	}
	if (spoBest < 0)
		return null;
	spoWhy = "";
	const AIFloat3 spoAt = OpoPos(spoS);
	Want@ spoW = Want();
	spoW.kind = WK_PLANT;
	@spoW.def = Catalog::Def(spoBest);
	spoW.pos = spoAt;
	spoW.posted = true;
	ValueOf(spoBest, 1.f, WalkSecTo(spoU, spoAt), Catalog::gBuildPower[spoUd], spoW, true);
	return spoW;
}

// This hand's fusion-class generator for outpost s, or null (spoWhy says why): the underwater fusion at a naval outpost when this hand builds one,
// else the cheapest land fusion.
Want@ SpoFusWant(CCircuitUnit@ spoU, int spoS, string &out spoWhy)
{
	spoWhy = "nodef";
	const int spoUd = int(spoU.circuitDef.id);
	const array<int>@ spoB = Catalog::BuildsOf(spoUd);
	if (spoB is null)
		return null;
	const bool spoWet = OnvAsk(spoS);
	int spoBest = -1;
	bool spoBestUw = false;
	for (uint spoI = 0; spoI < spoB.length(); ++spoI) {
		const int spoD = spoB[spoI];
		if (!Catalog::gAvailable[spoD] || !SpoFusDef(spoD))
			continue;
		const bool spoUw = SpoUwDef(spoD);
		if (spoUw && !spoWet)
			continue;   // an underwater fusion stands only at a naval outpost's wet site
		if ((ai.frame < gOgrNoAt[uint(spoS)]) && (gOgrNoDef[uint(spoS)] == spoD)) {
			spoWhy = "site";
			continue;
		}
		if (Catalog::gCostM[spoD] > Eco::MCur()) {
			spoWhy = "poor";
			continue;
		}
		if ((spoBest < 0) || (spoUw && !spoBestUw) || ((spoUw == spoBestUw) && (Catalog::gCostM[spoD] < Catalog::gCostM[spoBest]))) {
			spoBest = spoD;
			spoBestUw = spoUw;
		}
	}
	if (spoBest < 0)
		return null;
	spoWhy = "";
	const AIFloat3 spoAt = OpoPos(spoS);
	Want@ spoW = Want();
	spoW.kind = WK_ENERGY;
	@spoW.def = Catalog::Def(spoBest);
	spoW.pos = spoAt;
	spoW.posted = true;
	ValueOf(spoBest, 1.f, WalkSecTo(spoU, spoAt), Catalog::gBuildPower[spoUd], spoW, true);
	return spoW;
}

// The kit want this outpost hand should hoist, or null; also logs the outpost's kit state.
Want@ SpoWant(CCircuitUnit@ spoU)
{
	if (!SpoOn())
		return null;
	const int spoS = OgrAskSlot(spoU);
	if ((spoS < 0) || !gOpoLive[uint(spoS)])
		return null;
	const int spoLabs = SpoLabsAt(spoS);
	const int spoFus = SpoFusAt(spoS);
	const int spoNano = SpoNanosAt(spoS);
	const int spoKit = (spoLabs == 0) ? 0 : ((spoFus == 0) ? 1 : 2);
	Want@ spoW = null;
	if (ai.frame - gSpoTryAt[uint(spoS)] >= SPO_TRY_S * SECOND) {
		string spoWhy = "";
		if (spoLabs == 0) {
			@spoW = SpoLabWant(spoU, spoS, spoWhy);
			if (spoW is null)
				SpoNoteWhy(spoS, 0, spoWhy);
		}
		if ((spoW is null) && (spoFus == 0)) {
			string spoWhyF = "";
			@spoW = SpoFusWant(spoU, spoS, spoWhyF);
			if (spoW is null)
				SpoNoteWhy(spoS, 1, spoWhyF);
		}
	}
	SpoLog(spoS, spoKit, spoLabs, spoFus, spoNano);
	return spoW;
}

// OgrTick's call: the kit state of every live outpost while rung 4 is open, so a stage no hand is working on is still logged.
void SpoTick()
{
	if (!SpoOn())
		return;
	for (int spoS = 0; spoS < OPO_SLOTS; ++spoS) {
		if (!gOpoLive[uint(spoS)])
			continue;
		const int spoLabs = SpoLabsAt(spoS);
		const int spoFus = SpoFusAt(spoS);
		SpoLog(spoS, (spoLabs == 0) ? 0 : ((spoFus == 0) ? 1 : 2), spoLabs, spoFus, SpoNanosAt(spoS));
	}
}

// The site for an underwater fusion at naval outpost s: round the cached wet site, inside the outpost's area (-1,0,-1 when none).
AIFloat3 SpoUwSite(CCircuitDef@ spoDef, int spoS)
{
	const AIFloat3 spoNone(-1.f, 0.f, -1.f);
	const AIFloat3 spoWet = OnvSite(spoS);
	if ((spoDef is null) || !OnMap(spoWet))
		return spoNone;
	const AIFloat3 spoAt = ai.FindBuildSiteNear(spoDef, spoWet, 400.f);
	if (!OnMap(spoAt) || (OpoOwnerAt(spoAt) != spoS) || OgrSiteTaken(spoAt) || NearBlockedFor(spoAt, int(spoDef.id)))
		return spoNone;
	return spoAt;
}

//------------------------------------------------------------------------------
// D6 a T1 outpost becomes tech 2 when we own an advanced constructor
//------------------------------------------------------------------------------
void OgrTick()
{
	if (!OgrOn() || (gOpoAny <= 0))
		return;
	const bool ogCeil = CeilingConsOwned() > 0;
	for (int ogS = 0; ogS < OPO_SLOTS; ++ogS) {
		if (!gOpoLive[ogS] || (gOpoTech[ogS] >= 2) || !ogCeil)
			continue;
		gOpoTech[ogS] = 2;
		AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=tech2 id=" + gOpoId[ogS] + " plants=" + OgrPlantsAt(ogS, -1, false));
	}
	SpoTick();   // apex-patch (local) 250: rung 4's kit state, logged for every live outpost while it is open
}

//------------------------------------------------------------------------------
// D8 a lost home
//------------------------------------------------------------------------------
bool gOgrTestDone = false;

// Test only (apex_rehome_test_s): once, at that game time, the seat of team 0 treats its home as lost.
bool OgrTestLost()
{
	if (gOgrTestDone || (ai.teamId != 0))
		return false;
	const float ogT = ai.GetTunable("apex_rehome_test_s", TUNE_REHOME_TEST_S);
	if ((ogT <= 0.f) || (ai.frame < int(ogT) * SECOND))
		return false;
	gOgrTestDone = true;
	AiLog(Factory::T() + "apex: rehome-test t=" + ai.teamId + " home treated as lost at " + int(ogT) + "s");
	return true;
}

// Plants of ours outside every outpost's area (the home base's).
int OgrHomePlants()
{
	int ogN = 0;
	for (uint ogI = 0; ogI < Factory::gFacUnits.length(); ++ogI) {
		CCircuitUnit@ ogU = Factory::gFacUnits[ogI];
		if (ogU is null)
			continue;
		const AIFloat3 ogP = ogU.GetPos(ai.frame);
		const bool ogIn = (OpoOwnerAt(ogP) >= 0);   // apex-patch (local) 229
		if (!ogIn)
			++ogN;
	}
	return ogN;
}

// The live outpost with the most income whose centre is not held by the enemy, or -1.
int OgrRehomePick()
{
	int ogBest = -1;
	float ogInc = -1.f;
	for (int ogS = 0; ogS < OPO_SLOTS; ++ogS) {
		if (!gOpoLive[ogS] || !OnMap(OpoPos(ogS)) || SpotHot(OpoPos(ogS)))
			continue;
		if (gOpoInc[ogS] > ogInc) {
			ogInc = gOpoInc[ogS];
			ogBest = ogS;
		}
	}
	return ogBest;
}

// The outpost becomes home: its crew goes to the home crew, the slot is cleared WITHOUT a ban (the place is home now).
void OgrMakeHome(int s)
{
	for (uint ogI = 0; ogI < gWorkers.length(); ++ogI) {
		CCircuitUnit@ ogU = gWorkers[ogI];
		if (ogU is null)
			continue;
		const int ogId = int(ogU.id);
		if ((ogId >= 0) && (ogId < int(gCrewOf.length())) && (gCrewOf[ogId] == OPO_CREW0 + s)) {
			gCrewOf[ogId] = 0;
			gOpoOwn[ogId] = 0;   // apex-patch (local) 229 review
			gOpoOwnTotAt = -1;
		}
	}
	OmbOrdPurge(s);   // apex-patch (local) 229
	AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=home id=" + gOpoId[s] + " mex=" + gOpoMex[s]);
	gOpoLive[s] = false;
	gOpoIsle[s] = false;   // apex-patch (local) 227
	gOpoN[s] = 0;
	gOpoBP[s] = 0.f;
	gOpoMex[s] = 0;
	gOpoLow[s] = -1;
	OpoCount();
}

// Whatever was derived from the old home: the leash radius, the base grid and its reservations, the protection field.
// The grid is sent to the DLL again by Base::Frame (SetBaseGrid is a plain setter there).
void OgrResetBase()
{
	gBaseR = 0.f;
	gBaseRest = 0;
	gBaseSeAt.resize(0);
	gBaseSeFail.resize(0);
	gBaseFkAt.resize(0);
	gBaseFkDef.resize(0);
	gBaseFkX.resize(0);
	gBaseFkZ.resize(0);
	for (uint ogK = 0; ogK < Base::gCursor.length(); ++ogK)
		Base::gCursor[ogK] = 0;
	Base::gMinLat = 0.f;
	Base::gMaxLat = 0.f;
	Base::gMaxDepth = 0.f;
	Base::gGrown = false;
	Base::gResIdx.resize(0);
	Base::gResFrame.resize(0);
	Base::gResX.resize(0);
	Base::gResZ.resize(0);
	Base::gResSiteFrame.resize(0);
	Base::gTileX.resize(0);
	Base::gTileZ.resize(0);
	Base::gTileKind.resize(0);
	Base::gTileNext = 0;
	Base::gAxisSet = false;
	Base::gPublished = false;
	gPfAt = -999999;
}

}  // namespace Market
