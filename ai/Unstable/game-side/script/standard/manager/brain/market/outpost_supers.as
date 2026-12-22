namespace Market {

// apex-patch (local) 221 (spec docs/superpowers/specs/2026-12-21-apex-outpost-supers-design.md): OUTPOSTS BUILD GANTRIES, ANTI-NUKES AND NUKES.
// 218 stripped every super but the air plant from an outpost crew. At a tech 2 outpost the crew now also takes three super classes, by the
// same proposers (ProposeSuper) and the same seat-wide totals (SuperTarget, GantFirstHold, budgets, one live order per def); only the where
// and the per-base counts change:
//   gantry     one per outpost, outside the 3-plant cap (outpost_grow.as); the seat's gantry total is shared with home's
//   anti-nuke  one per outpost, wanted when the outpost holds big structures worth an anti-nuke, nothing covers it, and a nuke threat is
//              known (or the volley rule wants more than home holds); home's count excludes anti-nukes standing in an outpost's area, and
//              home hands skip the uncovered clusters of a staffed outpost (UncoveredClusterScan)
//   silo       one per outpost, only on our side of the map and only once home holds a silo; the seat's silo total is shared
// Switch: apex_outpost_supers (0 = 218 as installed; apex_outpost_grow 0 or apex_outpost 0 turn it off too).
//
// ACCEPTED: an outpost gantry shares the seat's gantry total, so a second outpost waits until income raises the target.
// ACCEPTED: outpost supers get the engine's plain placement (ring search around the centre, no lattice). The seat's first gantry stays home
//           (OspGate why=home-first), as the first silo does.
// ACCEPTED: a tech 2 outpost whose crew holds an advanced hand is covered by that crew only; while its threat gate is shut its cluster stays
//           uncovered (home hands skip it). With no advanced hand in its crew, home hands cover it as before.

const int OSP_AN = 0;      // the per-outpost count rows: anti-nuke, gantry, silo
const int OSP_GANT = 1;
const int OSP_SILO = 2;
const int OSP_KINDS = 3;
const int OSP_EV_WANT = 0;
const int OSP_EV_ORDER = 1;
const int OSP_EV_SKIP = 2;
const int OSP_LOG_S = 30;           // an outpost-super line per outpost, kind and event at most this often
const float OSP_GANT_PAD = 100.f;   // a gantry keeps its footprint pitch plus this from the outpost's extractors, plants and towers

int gOspOnV = -1;
bool OspOn()
{
	if (gOspOnV < 0)
		gOspOnV = (OgrOn() && (ai.GetTunable("apex_outpost_supers", TUNE_OUTPOST_SUPERS) > 0.f)) ? 1 : 0;
	return gOspOnV > 0;
}

// The row of a super class in the per-outpost counts, or -1 for a class outposts never take.
int OspKindOf(int sc)
{
	if (sc == SC_ANTINUKE)
		return OSP_AN;
	if (sc == SC_GANTRY)
		return OSP_GANT;
	if (sc == SC_SILO)
		return OSP_SILO;
	return -1;
}

string OspKindName(int k)
{
	if (k == OSP_AN)
		return "antinuke";
	if (k == OSP_GANT)
		return "gantry";
	return "silo";
}

array<int> gOspLogAt;
void OspLog(int s, int k, int ev, const string &in why, int dist = -1)
{
	if ((s < 0) || (s >= OPO_SLOTS) || (k < 0) || (k >= OSP_KINDS))
		return;
	if (gOspLogAt.length() == 0)
		gOspLogAt.resize(uint(OPO_SLOTS * OSP_KINDS * 3));
	const uint ospI = uint((s * OSP_KINDS + k) * 3 + ev);
	if (ai.frame < gOspLogAt[ospI])
		return;
	gOspLogAt[ospI] = ai.frame + OSP_LOG_S * SECOND;
	const string ospEv = (ev == OSP_EV_WANT) ? "want" : ((ev == OSP_EV_ORDER) ? "order" : "skip");
	AiLog(Factory::T() + "apex: outpost-super t=" + ai.teamId + " id=" + gOpoId[s] + " kind=" + OspKindName(k)
		+ " ev=" + ospEv + " why=" + why + ((dist >= 0) ? (" d=" + dist) : ""));
}

//------------------------------------------------------------------------------
// D3 the per-outpost counts, read off the ledger by SuperCensus (want_super.as)
//------------------------------------------------------------------------------
array<int> gOspHave;   // [kind * OPO_SLOTS + slot]: ledger rows of a class inside that outpost's area, standing or in flight
int gOspHomeSilo = 0;  // silo rows outside every outpost's area
int gOspHomeGant = 0;  // gantry rows outside every outpost's area (the seat's first gantry stays home)

void OspSize()
{
	if (gOspHave.length() == 0)
		gOspHave.resize(uint(OPO_SLOTS * OSP_KINDS));
}

// The live outpost whose area holds p (the nearest when two overlap), or -1.
int OspSlotAt(const AIFloat3& in p)
{
	if ((gOpoAny <= 0) || !OnMap(p))
		return -1;
	int ospBest = -1;
	float ospBd = OPO_WORK_R;
	for (int ospS = 0; ospS < OPO_SLOTS; ++ospS) {
		if (!gOpoLive[ospS])
			continue;
		const float ospD = p.distance2D(OpoPos(ospS));
		if (ospD <= ospBd) {
			ospBd = ospD;
			ospBest = ospS;
		}
	}
	return ospBest;
}

void OspCensusReset()
{
	OspSize();
	for (uint ospI = 0; ospI < gOspHave.length(); ++ospI)
		gOspHave[ospI] = 0;
	gOspHomeSilo = 0;
	gOspHomeGant = 0;
}

// One ledger row of super class sc standing at p. True when it lies inside an outpost's area (counted there, not at home).
bool OspCensusRow(int sc, const AIFloat3& in p)
{
	const int ospK = OspKindOf(sc);
	if (ospK < 0)
		return false;
	const int ospS = OspOn() ? OspSlotAt(p) : -1;
	if (ospS >= 0) {
		++gOspHave[uint(ospK * OPO_SLOTS + ospS)];
		return true;
	}
	if (sc == SC_SILO)
		++gOspHomeSilo;
	if (sc == SC_GANTRY)
		++gOspHomeGant;
	return false;
}

int OspHave(int k, int s)
{
	SuperCensus();
	if ((k < 0) || (k >= OSP_KINDS) || (s < 0) || (s >= OPO_SLOTS))
		return 0;
	OspSize();
	return gOspHave[uint(k * OPO_SLOTS + s)];
}

//------------------------------------------------------------------------------
// D1 which hands, which wants
//------------------------------------------------------------------------------
// The outpost slot of a hand that takes outpost supers: its crew's outpost, at tech 2, switch on. Else -1.
int OspAskSlot(CCircuitUnit@ unit)
{
	if (!OspOn())
		return -1;
	const int ospS = OgrAskSlot(unit);
	return ((ospS >= 0) && (gOpoTech[ospS] >= 2)) ? ospS : -1;
}

// The super class (SC_GANTRY, SC_ANTINUKE or SC_SILO) of a want an outpost may take, else -1. The spend mandate's gantry is a gantry.
int OspWantClass(Want@ w)
{
	if ((w is null) || (w.kind != WK_SUPER) || (w.def is null) || !OspOn())
		return -1;
	if ((w.spotId == SC_ANTINUKE) || (w.spotId == SC_SILO) || (w.spotId == SC_GANTRY))
		return w.spotId;
	if ((w.spotId == SC_SPEND) && Catalog::ValidId(int(w.def.id)) && IsGantryDef(int(w.def.id)))
		return SC_GANTRY;
	return -1;
}

// A nuke threat we know of, as AntiThreatKnown reads it (want_super.as), under this patch's own name.
bool OspThreatKnown()
{
	return (Brain::NukeShotsRecent() > 0) || (Brain::EnemyNukeSilos() > 0);
}

// The reason outpost s may not take super class sc now, or "" when it may (the truth tables of the spec). Held 1 s.
array<int> gOspGateAt;
array<string> gOspGateWhy;

string OspGateCalc(int s, int k)
{
	if (k == OSP_GANT) {
		if (OspHave(OSP_GANT, s) > 0)
			return "has-one";   // the outpost's copy law: one gantry here, standing or ordered
		// apex-patch (local) 221 review: the seat's first gantry stays home, as the first silo does (standing, framed or ordered, outside every outpost's area)
		return (gOspHomeGant <= 0) ? "home-first" : "";
	}
	if (k == OSP_SILO) {
		if (OspHave(OSP_SILO, s) > 0)
			return "has-one";
		if (gOspHomeSilo <= 0)
			return "home-first";   // the first silo stays home
		if (XfZoneOf(OpoPos(s)) != 0)
			return "zone";         // never the middle, never their side
		return "";
	}
	if (OspHave(OSP_AN, s) > 0)
		return "has-one";
	const AIFloat3 ospC = OpoPos(s);
	if (ProtCovered(PROT_ANTINUKE, ospC, ai.GetTunable("apex_antinuke_r", TUNE_ANTINUKE_R)))
		return "covered";
	float ospBig = 0.f;
	for (uint ospI = 0; ospI < gOwnBig.length(); ++ospI) {
		if ((gOwnBig[ospI] is null) || (gOwnBig[ospI].circuitDef is null))
			continue;
		const AIFloat3 ospP = gOwnBig[ospI].GetPos(ai.frame);
		if (OnMap(ospP) && (ospP.distance2D(ospC) <= OPO_WORK_R))
			ospBig += Catalog::gCostM[int(gOwnBig[ospI].circuitDef.id)];
	}
	if (ospBig < AntiNukeCostM())
		return "small";
	// 219's rule, kept: no blind anti-nuke at an outpost. A threat is known, or the volley rule wants more than home holds.
	if (!OspThreatKnown() && (Brain::AntisForSalvo() <= SuperHave(SC_ANTINUKE)))
		return "no-threat";
	return "";
}

string OspGate(int s, int sc)
{
	const int ospK = OspKindOf(sc);
	if ((ospK < 0) || (s < 0) || (s >= OPO_SLOTS))
		return "kind";
	if (gOspGateAt.length() == 0) {
		gOspGateAt.resize(uint(OPO_SLOTS * OSP_KINDS));
		gOspGateWhy.resize(uint(OPO_SLOTS * OSP_KINDS));
		for (uint ospJ = 0; ospJ < gOspGateAt.length(); ++ospJ)
			gOspGateAt[ospJ] = -999999;
	}
	const uint ospI = uint(s * OSP_KINDS + ospK);
	if (ai.frame - gOspGateAt[ospI] >= SECOND) {
		gOspGateAt[ospI] = ai.frame;
		gOspGateWhy[ospI] = OspGateCalc(s, ospK);
	}
	return gOspGateWhy[ospI];
}

// OgrShape's door for a super want: kept (priced at the outpost) only for a tech 2 outpost's gantry, anti-nuke or silo that passes the gate.
bool OspShape(CCircuitUnit@ unit, Want@ w, int s)
{
	const int ospC = OspWantClass(w);
	if ((ospC < 0) || (gOpoTech[s] < 2))
		return false;
	const string ospWhy = OspGate(s, ospC);
	if (ospWhy != "") {
		OspLog(s, OspKindOf(ospC), OSP_EV_SKIP, ospWhy);
		return false;
	}
	if ((ospC == SC_GANTRY) && !OgrPlantOk(s, int(w.def.id))) {
		OspLog(s, OSP_GANT, OSP_EV_SKIP, "plant");
		return false;
	}
	OgrRetarget(unit, w, s);
	return true;
}

//------------------------------------------------------------------------------
// D3 home hands leave a staffed outpost's clusters to its crew
//------------------------------------------------------------------------------
// Advanced hands (reaching the ceiling) in each outpost's crew, counted from the workers at most once a second.
array<int> gOspCeilN;
int gOspCeilAt = -999999;

int OspCeilCrew(int s)
{
	if ((s < 0) || (s >= OPO_SLOTS))
		return 0;
	if (gOspCeilN.length() == 0)
		gOspCeilN.resize(uint(OPO_SLOTS));
	if (ai.frame - gOspCeilAt >= SECOND) {
		gOspCeilAt = ai.frame;
		for (uint ospI = 0; ospI < gOspCeilN.length(); ++ospI)
			gOspCeilN[ospI] = 0;
		for (uint ospW = 0; ospW < gWorkers.length(); ++ospW) {
			CCircuitUnit@ ospU = gWorkers[ospW];
			if ((ospU is null) || (ospU.circuitDef is null))
				continue;
			const int ospC = OpoSlotOf(ospU);
			if ((ospC >= 0) && ReachesCeiling(int(ospU.circuitDef.id)))
				++gOspCeilN[uint(ospC)];
		}
	}
	return gOspCeilN[uint(s)];
}

// True when p lies inside the area of a tech 2 outpost whose crew holds an advanced hand (one that can build its anti-nuke): home's anti-nuke
// cluster scan leaves such ground to that crew, as 218's front door (OgrRoute, OgrHomeStrays) keeps home hands off it. Any other outpost's
// ground (no crew, tech 1, no advanced hand) is home's to cover.
bool OspSkipHome(const AIFloat3& in p)
{
	if (!OspOn() || (gOpoStaffed <= 0) || !OnMap(p))
		return false;
	for (int ospS = 0; ospS < OPO_SLOTS; ++ospS) {
		if (gOpoLive[ospS] && (gOpoN[ospS] > 0) && (gOpoTech[ospS] >= 2) && (p.distance2D(OpoPos(ospS)) <= OPO_WORK_R)
				&& (OspCeilCrew(ospS) > 0))
			return true;
	}
	return false;
}

//------------------------------------------------------------------------------
// D2 the gantry's room
//------------------------------------------------------------------------------
float OspGantGap(CCircuitDef@ def)
{
	return Lattice::FootPitch(int(def.id)) + OSP_GANT_PAD;
}

// p keeps gap from the outpost's extractors, its plants (finished or ordered) and every tower of ours.
bool OspClear(int s, const AIFloat3& in p, float gap)
{
	OgrScan(false);
	const array<int>@ ospRows = MexRows();
	for (uint ospQ = 0; ospQ < ospRows.length(); ++ospQ) {
		if (gLPos[uint(ospRows[ospQ])].distance2D(p) < gap)
			return false;
	}
	for (uint ospK = 0; ospK < gOgrPos.length(); ++ospK) {
		if ((gOgrSlot[ospK] == s) && (gOgrPos[ospK].distance2D(p) < gap))
			return false;
	}
	for (uint ospT = 0; ospT < gProtPos[PROT_DEF].length(); ++ospT) {
		if (gProtPos[PROT_DEF][ospT].distance2D(p) < gap)
			return false;
	}
	return true;
}

//------------------------------------------------------------------------------
// Two 218 follow-ups from its headless test (apex_outpost_supers 0 leaves both off)
//------------------------------------------------------------------------------
// 1. After a rehome the old home area was founded as an outpost (t0: `found id=3` on the old home, 11 extractors). The old anchor is banned
//    from founding within apex_outpost_gap while it is SpotHot and for at least 600 s after the move (OpoBanned reads OspOldHome).
array<float> gOspOldX;
array<float> gOspOldZ;
array<int> gOspOldTo;

void OspNoteOldHome(const AIFloat3& in old)
{
	if (!OspOn() || !OnMap(old))
		return;
	gOspOldX.insertLast(old.x);
	gOspOldZ.insertLast(old.z);
	gOspOldTo.insertLast(ai.frame + 600 * SECOND);
}

bool OspOldHome(const AIFloat3& in p)
{
	if (gOspOldTo.length() == 0)
		return false;
	const float ospGap = ai.GetTunable("apex_outpost_gap", TUNE_OUTPOST_GAP);
	for (uint ospI = 0; ospI < gOspOldTo.length(); ++ospI) {
		const AIFloat3 ospO(gOspOldX[ospI], 0.f, gOspOldZ[ospI]);
		if ((p.distance2D(ospO) <= ospGap) && ((ai.frame < gOspOldTo[ospI]) || SpotHot(ospO)))
			return true;
	}
	return false;
}

// 2. Crew flapping (t0 outpost 3: n 7 -> 9 -> 3 -> 7 -> 3, rel 4-6 a minute). A hand whose list holds no job of its outpost is released
//    (OpoCrewList) and OpoRebalance, seeing the crew far under its income-share target, adds as many back after the 90 s rest, which find
//    nothing again. The rest now doubles while releases keep coming (90, 180, 360, 480 s) and starts over after 600 s without one.
array<int> gOspBackS;
array<int> gOspBackAt;

int OspBackoff(int s)
{
	if (!OspOn() || (s < 0) || (s >= OPO_SLOTS))
		return 90;
	if (gOspBackS.length() == 0) {
		gOspBackS.resize(uint(OPO_SLOTS));
		gOspBackAt.resize(uint(OPO_SLOTS));
		for (uint ospI = 0; ospI < gOspBackAt.length(); ++ospI)
			gOspBackAt[ospI] = -999999;
	}
	int ospB = 90;
	const int ospAge = ai.frame - gOspBackAt[uint(s)];
	if (ospAge <= 600 * SECOND) {
		ospB = gOspBackS[uint(s)];
		// apex-patch (local) 221 review: doubles once per episode, when the last rest has run out; releases inside one rest (a burst) keep it
		if (ospAge >= ospB * SECOND) {
			ospB *= 2;
			if (ospB > 480)
				ospB = 480;
		}
	}
	gOspBackS[uint(s)] = ospB;
	gOspBackAt[uint(s)] = ai.frame;
	return ospB;
}

}  // namespace Market
