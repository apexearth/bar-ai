namespace Market {
// apex-patch (local) 216 (spec docs/superpowers/specs/2026-12-21-apex-outpost-found-design.md): OUTPOSTS -- FOUNDING, CREWS AND DEFENCE.
//
// User 2026-12-21, after a headless match on All That Glitters: "apex expanded quite wide, but there is not much factories/labs/gantries or
// cannons in a large part of the map". An outpost is a named cluster of our extractors far from home, shared with the team, with its own crew
// of builders sized by its share of our metal income, guarding our extractors and the allied extractors near it. 217 onwards grows it into a base.
//
//   D1 founding   every 30 s: >= apex_outpost_min_mex (226: at most 2 with apex_outpost_pair) of our extractors within 1,200 of their mean, the mean more than apex_outpost_gap from
//                 home and from our other outposts, not on their side of the map, our metal income at least apex_outpost_income, fewer than
//                 apex_outpost_max outposts, not banned. The best group by metal income (halved near an ally) is founded.
//   D2 sharing    each seat publishes its outposts (position, extractors, tech per slot, one stamp); values over 60 s old are ignored.
//   D3 ending     under 2 of our extractors (226: under 1 with apex_outpost_pair) for 60 s: the outpost ends, its crew goes home at once, its centre is banned for 300 s.
//   D4 crews      gCrewOf 2 + slot. Target build power = income share x our build power, at least one builder, at most apex_outpost_crew_cap
//                 of all of it; the home crew keeps apex_outpost_home_keep. Nearest home-crew builders first; no commander.
//   D5 work       an outpost crew's list is field-kind wants within 1,800 of its centre; empty -> back to the home crew.
//   D6 defence    allied extractors within 1,800 of an outpost join the protection field's stake at apex_outpost_ally_w of their worth.
// With apex_outpost 0 nothing here runs: no founding, no publishing, no crew 2+, no stake change.
//
// ACCEPTED: an outpost keeps the centre it was founded at; only its extractor count and income are recounted.
// ACCEPTED: a hoist or a panic that runs before CrewApply (decide.as) can still send an outpost builder elsewhere; outpost-job logs show it.

const int   OPO_SLOTS = 4;            // outposts held at once, at most (apex_outpost_max is clamped to this)
// OPO_CREW0 (gCrewOf of a member of slot s is OPO_CREW0 + s) is declared in crew.as: globals must precede their first use in include order.
const float OPO_CLUSTER_R = 1200.f;   // a group's extractors lie within this of their mean
const float OPO_WORK_R = 1800.f;      // an outpost crew works, and defends allied extractors, within this of the centre
const float OPO_ALLY_R = 2500.f;      // an allied base or outpost this near halves a group's score
const float OPO_PLANT_R = 900.f;      // an allied extractor this near an allied plant is that ally's base, not ours to guard
const int   OPO_END_S = 60;           // seconds under 2 extractors before an outpost ends
const int   OPO_BAN_S = 300;          // seconds a dead outpost's centre cannot be founded again
const int   OPO_TICK_S = 30;          // founding, recount, sharing and crew rebalance clock
const int   OPO_LOG_S = 60;           // log clock per outpost
const int   OPO_FRESH_S = 60;         // an ally's published outposts older than this are ignored
const int   OPO_ALLY_KEY0 = 8192;     // gPfKey of an allied extractor is -(OPO_ALLY_KEY0 + spot) - 1: past any ledger row, apart from every unit id
const string TV_OPOS = "opos";        // the frame a seat last published its outposts

bool gOpoOnRead = false;
bool gOpoOn = false;
bool gOpoPairRead = false;   // apex-patch (local) 226
bool gOpoPair = false;   // apex-patch (local) 226
array<bool> gOpoLive(OPO_SLOTS, false);
array<int> gOpoId(OPO_SLOTS, 0);
array<float> gOpoX(OPO_SLOTS, 0.f);
array<float> gOpoZ(OPO_SLOTS, 0.f);
array<int> gOpoMex(OPO_SLOTS, 0);       // our extractors within OPO_CLUSTER_R of the centre, at the last recount (234: the team's, ours and the allies' seen)
array<int> gOpoOwnN(OPO_SLOTS, 0);      // apex-patch (local) 234: ...of which ours (equals gOpoMex with apex_outpost_team 0)
array<float> gOpoInc(OPO_SLOTS, 0.f);   // their metal income (234: ours only)
array<int> gOpoTech(OPO_SLOTS, 1);
array<int> gOpoLow(OPO_SLOTS, -1);      // frame the count first read under 2, -1 while it holds
array<int> gOpoN(OPO_SLOTS, 0);         // crew members
array<float> gOpoBP(OPO_SLOTS, 0.f);    // their build power
array<int> gOpoAdd(OPO_SLOTS, 0);       // joined since the last crew line
array<int> gOpoRel(OPO_SLOTS, 0);       // released since the last crew line
array<int> gOpoCoolTo(OPO_SLOTS, 0);   // no hand is added to the slot before this frame: its last hand found no job there
array<int> gOpoLogAt(OPO_SLOTS, 0);
// apex-patch (local) 229 (spec docs/superpowers/specs/2026-12-22-apex-outpost-minibase-design.md): OUTPOSTS AS MINI BASES. An outpost's area is a per-slot radius that
// grows on building-site failures (outpost_mini.as, patch 150's rule), ground nearer home stays home's, and its own plants keep constructors of its own crew.
array<float> gOpoR(OPO_SLOTS, OPO_WORK_R);   // 229: the area radius of slot s, 1,800 at founding, never shrinks while the slot lives
array<int> gOpoRSteps(OPO_SLOTS, 0);         // 229: radius steps taken
array<int> gOpoRRest(OPO_SLOTS, 0);          // 229: no step before this frame
int gOpoStepV = -1;                          // 229: apex_outpost_r_step > 0, read once (-1: not read)
int gOpoOwnV = -1;                           // 229: apex_outpost_own_per_plant > 0, read once (-1: not read)
// apex-patch (local) 227: SUPREME ISTHMUS ISLAND AND SEA OUTPOSTS AT 2 EXTRACTORS (spec 2026-12-22-apex-isthmus-isle-outposts-design.md).
// Four fixed groups of 2 spots (two cut-off plateaus, two underwater pairs) may found an outpost from 2 extractors; such a slot ends only at 0
// extractors and crews only builders the engine's path data says can reach it (no unknown-ground escape; members are re-tested).
array<bool> gOpoIsle(OPO_SLOTS, false);     // 227: slot s is an island group
array<int> gOpoIsleRelAt(OPO_SLOTS, 0);     // 227: next reach-release log line per slot
int gIsleLatch = -1;                        // 227: -1 not decided, 0 off, 1 the Isthmus table applies
array<float> gIsleTab = {      // 227: centre x, z, spot a x, z, spot b x, z
	356.f, 1601.f, 177.f, 1544.f, 536.f, 1658.f,
	11931.f, 10686.f, 11752.f, 10629.f, 12110.f, 10743.f,
	3383.f, 6474.f, 3111.f, 6302.f, 3656.f, 6645.f,
	8904.f, 5813.f, 8632.f, 5642.f, 9176.f, 5985.f };
const uint ISLE_W = 6;
const float ISLE_CENTRE_R = 100.f;   // 227: a group's mean lies this near a table centre
const float ISLE_SPOT_R = 64.f;      // 227: a table spot lies this near a spot of the map
array<int> gOpoDefLogAt(OPO_SLOTS, 0);
array<int> gOpoDefAlly(OPO_SLOTS, 0);   // allied extractors within OPO_WORK_R of the outpost
array<int> gOpoDefCov(OPO_SLOTS, 0);    // ...covered by a tower or standing at an allied plant
array<int> gOpoDefUnc(OPO_SLOTS, 0);    // ...in the stake
int gOpoNextId = 1;
int gOpoAny = 0;          // live outposts
int gOpoStaffed = 0;      // live outposts with a crew member
float gOpoCrewBP = 0.f;   // build power of every outpost crew together
int gOpoTickAt = 0;
array<int> gOpoSkipAt(6, 0);   // next skip line per reason (234: a sixth, allyopo)
array<float> gOpoBanX;
array<float> gOpoBanZ;
array<int> gOpoBanTo;
array<float> gOpoAoX;     // allied outposts read from their team values, at the last tick
array<float> gOpoAoZ;
array<int> gOpoAoT;       // apex-patch (local) 234: the publishing team of each allied outpost above
// apex-patch (local) 234 (spec docs/superpowers/specs/2026-12-22-apex-team-outposts-design.md): OUTPOSTS ON THE TEAM'S EXTRACTORS.
// The team list: our extractors and the allied extractors we see (one per spot), rebuilt once per outpost tick before the recount and founding.
array<AIFloat3> gOpoTlPos;
array<float> gOpoTlInc;
array<bool> gOpoTlOwn;
bool gOpoTeamRead = false;
bool gOpoTeam = false;
array<AIFloat3> gOpoAlyPos;   // the allied extractors in the stake
array<float> gOpoAlyW;
array<int> gOpoAlyKey;
array<int> gOpoJobAt(32001, 0);

bool OpoOn()
{
	if (!gOpoOnRead) {
		gOpoOnRead = true;
		gOpoOn = ai.GetTunable("apex_outpost", TUNE_OUTPOST) > 0.f;
	}
	return gOpoOn;
}

// apex-patch (local) 226: the pair switch, read once.
bool OpoPairOn()
{
	if (!gOpoPairRead) {
		gOpoPairRead = true;
		gOpoPair = ai.GetTunable("apex_outpost_pair", TUNE_OUTPOST_PAIR) > 0.f;
	}
	return gOpoPair;
}

// apex-patch (local) 234: the team switch, read once.
bool OpoTeamOn()
{
	if (!gOpoTeamRead) {
		gOpoTeamRead = true;
		gOpoTeam = ai.GetTunable("apex_outpost_team", TUNE_OUTPOST_TEAM) > 0.f;
	}
	return gOpoTeam;
}

// apex-patch (local) 229: the radius switch, read once.
bool OpoStepOn()
{
	if (gOpoStepV < 0)
		gOpoStepV = (ai.GetTunable("apex_outpost_r_step", TUNE_OUTPOST_R_STEP) > 0.f) ? 1 : 0;
	return gOpoStepV > 0;
}

// apex-patch (local) 229: the own-constructor switch, read once.
bool OpoOwnOn()
{
	if (gOpoOwnV < 0)
		gOpoOwnV = (ai.GetTunable("apex_outpost_own_per_plant", TUNE_OUTPOST_OWN_PER_PLANT) > 0.f) ? 1 : 0;
	return gOpoOwnV > 0;
}

// apex-patch (local) 227: true once the map is Supreme Isthmus (size and all eight table spots); decided once gAllSpots is cached.
bool IsleMap()
{
	if (gIsleLatch >= 0)
		return gIsleLatch > 0;
	if (ai.GetTunable("apex_outpost_isle", TUNE_OUTPOST_ISLE) <= 0.f) {
		gIsleLatch = 0;
		return false;
	}
	if (gAllSpots.length() == 0)
		return false;   // CacheSpots has not run yet: decide on a later call
	int islHit = 0;
	if ((int(AiTerrainWidth()) == 12288) && (int(AiTerrainHeight()) == 12288)) {
		for (uint islR = 0; islR < gIsleTab.length() / ISLE_W; ++islR) {
			for (uint islK = 0; islK < 2; ++islK) {
				const AIFloat3 islP(gIsleTab[islR * ISLE_W + 2 + islK * 2], 0.f, gIsleTab[islR * ISLE_W + 3 + islK * 2]);
				bool islFound = false;
				for (uint islS = 0; (islS < gAllSpots.length()) && !islFound; ++islS)
					islFound = (gAllSpots[islS].distance2D(islP) <= ISLE_SPOT_R);
				if (islFound)
					++islHit;
			}
		}
	}
	gIsleLatch = (islHit == 8) ? 1 : 0;
	AiLog(Factory::T() + "apex: outpost-isle t=" + ai.teamId + " ev=map ok=" + gIsleLatch + " spots=" + islHit);
	return gIsleLatch > 0;
}

// The table group whose centre lies within ISLE_CENTRE_R of p, or -1 (always -1 off the Isthmus).
int IsleRow(const AIFloat3& in islAt)
{
	if (!IsleMap())
		return -1;
	for (uint islR = 0; islR < gIsleTab.length() / ISLE_W; ++islR) {
		const AIFloat3 islC(gIsleTab[islR * ISLE_W], 0.f, gIsleTab[islR * ISLE_W + 1]);
		if (islC.distance2D(islAt) <= ISLE_CENTRE_R)
			return int(islR);
	}
	return -1;
}

int OpoMaxN()
{
	int opM = int(ai.GetTunable("apex_outpost_max", TUNE_OUTPOST_MAX));
	if (opM > OPO_SLOTS)
		opM = OPO_SLOTS;
	return (opM < 0) ? 0 : opM;
}

float OpoHomeKeep()
{
	float opK = ai.GetTunable("apex_outpost_home_keep", TUNE_OUTPOST_HOME_KEEP);
	if (opK < 0.f)
		opK = 0.f;
	return (opK > 1.f) ? 1.f : opK;
}

AIFloat3 OpoPos(int s)
{
	return AIFloat3(gOpoX[s], 0.f, gOpoZ[s]);
}

// apex-patch (local) 229: the area radius of outpost s.
float OpoR(int s)
{
	return gOpoR[s];
}

// apex-patch (local) 229, D2: the live outpost that owns the ground at p, or -1 (home's or the field's). The nearest slot whose area holds p;
// with the radius switch on, p must also be nearer that slot's centre than home (a grown area never takes home's ground). ombStaffed: only
// outposts with a crew count. With apex_outpost_r_step 0 there is no home tie: today's test at 1,800.
int OpoOwnerAt(const AIFloat3& in ombP, bool ombStaffed = false)
{
	if ((gOpoAny <= 0) || !OnMap(ombP))
		return -1;
	const bool ombTie = OpoStepOn() && OgrOn() && Builder::gHomeSet;   // apex-patch (local) 229 review: the tie only where the outposts grow
	const float ombHd = ombTie ? ombP.distance2D(Builder::gHomePos) : 1e30f;
	int ombBest = -1;
	float ombBd = 1e30f;
	for (int ombS = 0; ombS < OPO_SLOTS; ++ombS) {
		if (!gOpoLive[ombS] || (ombStaffed && (gOpoN[ombS] <= 0)))
			continue;
		const float ombD = ombP.distance2D(OpoPos(ombS));
		if ((ombD <= gOpoR[ombS]) && (ombD < ombBd) && (ombD < ombHd)) {
			ombBd = ombD;
			ombBest = ombS;
		}
	}
	return ombBest;
}

// apex-patch (local) 229, D5: slot s's own constructor (a live slot, the mark and the crew value agree).
bool OpoIsOwnUnit(CCircuitUnit@ ombU)
{
	if (ombU is null)
		return false;
	const int ombId = int(ombU.id);
	if ((ombId < 0) || (ombId >= int(gOpoOwn.length())) || (gOpoOwn[ombId] <= 0))
		return false;
	const int ombS = gOpoOwn[ombId] - 1;
	return (ombS < OPO_SLOTS) && gOpoLive[ombS] && (gCrewOf[ombId] == OPO_CREW0 + ombS);
}

// apex-patch (local) 229: own constructors alive at all outposts together (counted once a frame).
int OpoOwnTotal()
{
	if (!OpoOwnOn())
		return 0;   // apex-patch (local) 229 review
	if (gOpoOwnTotAt == ai.frame)
		return gOpoOwnTot;
	gOpoOwnTotAt = ai.frame;
	gOpoOwnTot = 0;
	if (gOpoAny <= 0)
		return 0;
	for (uint ombI = 0; ombI < gWorkers.length(); ++ombI) {
		if (OpoIsOwnUnit(gWorkers[ombI]))
			++gOpoOwnTot;
	}
	return gOpoOwnTot;
}

void OpoCount()
{
	gOpoAny = 0;
	gOpoStaffed = 0;
	gOpoCrewBP = 0.f;
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s])
			continue;
		++gOpoAny;
		if (gOpoN[s] > 0)
			++gOpoStaffed;
		gOpoCrewBP += gOpoBP[s];
	}
}

// The outpost slot this hand crews, or -1.
int OpoSlotOf(CCircuitUnit@ unit)
{
	if (gOpoAny <= 0)
		return -1;
	const int opId = int(unit.id);
	if ((opId < 0) || (opId >= int(gCrewOf.length())))
		return -1;
	const int opS = gCrewOf[opId] - OPO_CREW0;
	return ((opS >= 0) && (opS < OPO_SLOTS) && gOpoLive[opS]) ? opS : -1;
}

bool OpoMember(CCircuitUnit@ unit)
{
	return OpoSlotOf(unit) >= 0;
}

// The field kinds an outpost crew works, as the field crew's (crew.as FieldWant) less the distance rule.
bool OpoFieldKind(int k)
{
	return (k == WK_MEX) || (k == WK_MEXUP) || (k == WK_PROTECT) || (k == WK_SENSE)
		|| (k == WK_RECLAIM) || (k == WK_ASSIST);
}

bool OpoWantIn(int s, Want@ w)
{
	// apex-patch (local) 218: the economy wants (outpost_grow.as) are an outpost crew's too, priced at the outpost's centre
	return (w !is null) && (OpoFieldKind(w.kind) || (OgrOn() && OgrWantKind(w))) && OnMap(w.pos) && (OpoOwnerAt(w.pos) == s);   // apex-patch (local) 229: the area is the slot's radius, nearer home it is home's
}

// A place inside the work radius of an outpost that has a crew: that crew's, not the home or field crew's.
bool OpoAreaPos(const AIFloat3& in p)
{
	if ((gOpoStaffed <= 0) || !OnMap(p))
		return false;
	const int ombO = OpoOwnerAt(p);   // apex-patch (local) 229: the owner, as OpoWantIn reads it; staffed or not at all (was a loop over the staffed slots at OPO_WORK_R)
	return (ombO >= 0) && (gOpoN[ombO] > 0);
}

bool OpoAreaWant(Want@ w)
{
	return (w !is null) && (OpoFieldKind(w.kind) || (OgrOn() && OgrWantKind(w))) && OpoAreaPos(w.pos);   // apex-patch (local) 218: and the economy wants
}

// An outpost hand may not take a job farther than the work radius from its centre.
bool OpoBars(CCircuitUnit@ unit, const AIFloat3& in at)
{
	const int opS = OpoSlotOf(unit);
	if (opS < 0) {
		// apex-patch (local) 218: a home hand starts no floor or assist job inside a staffed outpost's area (that crew's), the commander aside
		return OgrOn() && OpoAreaPos(at) && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	}
	return !OnMap(at) || (OpoOwnerAt(at) != opS);   // apex-patch (local) 229: was the distance to the centre over OPO_WORK_R
}

// The side a hand elects on (crewelect.as): 0 for everyone but an outpost's crew.
int OpoSide(CCircuitUnit@ unit)
{
	return OpoSlotOf(unit) + 1;
}

// Room for a field hand of build power bp without taking the home crew under its keep.
bool OpoFieldRoom(float bp)
{
	if (gOpoCrewBP <= 0.f)
		return true;
	return (gCrewFieldBP + bp + gOpoCrewBP) <= gCrewAllBP * (1.f - OpoHomeKeep());
}

// apex-patch (local) 250: the share of our build power one outpost's crew may hold: apex_outpost_crew_cap, and while rung 4 of the spill ladder
// is open the larger of that and apex_spill_outpost_crew.
// ACCEPTED: the lifted share is a ceiling; OpoRebalance's budget (all but apex_outpost_home_keep, less the field crew's third) still bounds the crew.
float OpoCrewShare()
{
	float spoSh = ai.GetTunable("apex_outpost_crew_cap", TUNE_OUTPOST_CREW_CAP);
	if (RungOpen(4)) {
		const float spoUp = ai.GetTunable("apex_spill_outpost_crew", TUNE_SPILL_OUTPOST_CREW);
		if (spoUp > spoSh)
			spoSh = spoUp;
	}
	return spoSh;
}

// D5: shape an outpost hand's list. True when it keeps a list of this outpost's jobs; false when it was released home.
bool OpoCrewList(CCircuitUnit@ unit, array<Want@>@ ranked)
{
	const int opId = int(unit.id);
	const int opS = gCrewOf[opId] - OPO_CREW0;
	if ((opS < 0) || (opS >= OPO_SLOTS) || !gOpoLive[opS]) {
		gCrewOf[opId] = 0;
		return false;
	}
	array<Want@> opKept;
	for (uint i = 0; i < ranked.length(); ++i) {
		if (OpoWantIn(opS, ranked[i]))
			opKept.insertLast(ranked[i]);
	}
	if ((opKept.length() == 0) && OpoIsOwnUnit(unit)) {
		OpoOwnIdle(unit, opS, ranked);   // apex-patch (local) 229, D6: an own constructor with no job here stays and helps the outpost's plant; it is not released
		return true;
	}
	if (opKept.length() == 0) {
		gCrewOf[opId] = 0;
		++gOpoRel[opS];
		gOpoCoolTo[opS] = ai.frame + OspBackoff(opS) * SECOND;   // apex-patch (local) 216: no join-and-release loop every rebalance; 221: the rest doubles while it keeps recurring
		if (gOpoN[opS] > 0) {
			--gOpoN[opS];
			const float opBp = Catalog::gBuildPower[int(unit.circuitDef.id)];
			gOpoBP[opS] = (gOpoBP[opS] > opBp) ? (gOpoBP[opS] - opBp) : 0.f;
			OpoCount();
		}
		return false;
	}
	ranked.resize(0);
	for (uint i = 0; i < opKept.length(); ++i)
		ranked.insertLast(opKept[i]);
	return true;
}

// The outpost job log (the "no mixing" check): every job an outpost hand starts with its distance to its centre, and any other hand's job
// that starts inside an outpost's work radius. Per hand, 5 s apart when it is outside the radius, else 30 s.
void OpoJobNote(CCircuitUnit@ unit, Want@ w)
{
	if ((gOpoAny <= 0) || (w is null) || !OnMap(w.pos))
		return;
	const int opId = int(unit.id);
	if ((opId < 0) || (opId >= int(gOpoJobAt.length())))
		return;
	const int opMine = OpoSlotOf(unit);
	int opNear = -1;
	float opNd = 1e30f;
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s])
			continue;
		const float opD = w.pos.distance2D(OpoPos(s));
		if (opD < opNd) {
			opNd = opD;
			opNear = s;
		}
	}
	if (opNear < 0)
		return;
	if (opMine >= 0) {
		opNear = opMine;
		opNd = w.pos.distance2D(OpoPos(opMine));
	} else {
		// apex-patch (local) 229: another hand's job counts when it starts on ground an outpost owns (its radius, nearer than home)
		const int ombOwn = OpoOwnerAt(w.pos);
		if (ombOwn < 0)
			return;
		opNear = ombOwn;
		opNd = w.pos.distance2D(OpoPos(ombOwn));
	}
	if (ai.frame < gOpoJobAt[opId])
		return;
	gOpoJobAt[opId] = ai.frame + ((opNd > gOpoR[opNear]) ? 5 : 30) * SECOND;   // apex-patch (local) 229: the slot's radius
	AiLog(Factory::T() + "apex: outpost-job t=" + ai.teamId + " id=" + gOpoId[opNear] + " unit=" + opId
		+ " crew=" + ((opMine >= 0) ? "outpost" : "other") + " d=" + int(opNd) + " kind=" + KindName(w.kind));
}

//------------------------------------------------------------------------------
// D1 founding
//------------------------------------------------------------------------------
bool OpoBanned(const AIFloat3& in p)
{
	for (uint i = 0; i < gOpoBanTo.length(); ) {
		if (gOpoBanTo[i] <= ai.frame) {
			gOpoBanX.removeAt(i);
			gOpoBanZ.removeAt(i);
			gOpoBanTo.removeAt(i);
			continue;
		}
		if (p.distance2D(AIFloat3(gOpoBanX[i], 0.f, gOpoBanZ[i])) <= OPO_CLUSTER_R)
			return true;
		++i;
	}
	return OspOldHome(p);   // apex-patch (local) 221: nor the home we left
}

// An ally's start, a plant of theirs or one of their published outposts within OPO_ALLY_R of p.
bool OpoAllyNear(const AIFloat3& in p)
{
	for (uint i = 0; i < gOpoAoX.length(); ++i) {
		if (p.distance2D(AIFloat3(gOpoAoX[i], 0.f, gOpoAoZ[i])) <= OPO_ALLY_R)
			return true;
	}
	for (uint i = 0; i < gAllyPlPos.length(); ++i) {
		if (p.distance2D(gAllyPlPos[i]) <= OPO_ALLY_R)
			return true;
	}
	array<Id>@ opMates = ai.GetTeamIds();
	for (uint i = 0; (opMates !is null) && (i < opMates.length()); ++i) {
		const int opT = int(opMates[i]);
		if (opT == ai.teamId)
			continue;
		const AIFloat3 opHome(ai.ReadTeamValue(opT, "homex", -1.f), 0.f, ai.ReadTeamValue(opT, "homez", -1.f));
		if (OnMap(opHome) && (p.distance2D(opHome) <= OPO_ALLY_R))
			return true;
	}
	return false;
}

// D2, the reading side: the allies' published outposts that are fresh.
void OpoReadAllies()
{
	gOpoAoX.resize(0);
	gOpoAoZ.resize(0);
	gOpoAoT.resize(0);   // apex-patch (local) 234
	array<Id>@ opMates = ai.GetTeamIds();
	for (uint i = 0; (opMates !is null) && (i < opMates.length()); ++i) {
		const int opT = int(opMates[i]);
		if (opT == ai.teamId)
			continue;
		const float opStamp = ai.ReadTeamValue(opT, TV_OPOS, -1.f);
		if ((opStamp < 0.f) || (ai.frame - int(opStamp) > OPO_FRESH_S * SECOND))
			continue;
		for (int s = 0; s < OPO_SLOTS; ++s) {
			if (ai.ReadTeamValue(opT, "opo" + s + "m", 0.f) <= 0.f)
				continue;
			const AIFloat3 opAt(ai.ReadTeamValue(opT, "opo" + s + "x", -1.f), 0.f, ai.ReadTeamValue(opT, "opo" + s + "z", -1.f));
			if (!OnMap(opAt))
				continue;
			gOpoAoX.insertLast(opAt.x);
			gOpoAoZ.insertLast(opAt.z);
			gOpoAoT.insertLast(opT);   // apex-patch (local) 234: whose outpost it is
		}
	}
}

// D2, the writing side.
void OpoPublish()
{
	for (int s = 0; s < OPO_SLOTS; ++s) {
		ai.PublishTeamValue("opo" + s + "m", gOpoLive[s] ? float(gOpoMex[s]) : 0.f);
		ai.PublishTeamValue("opo" + s + "x", gOpoX[s]);
		ai.PublishTeamValue("opo" + s + "z", gOpoZ[s]);
		ai.PublishTeamValue("opo" + s + "t", float(gOpoTech[s]));
	}
	ai.PublishTeamValue(TV_OPOS, float(ai.frame));
}

// apex-patch (local) 234, D1: the team list. Our extractors (MexRows, as OpoFound and OpoRecount read them) and, with the team switch on, the allied
// extractors we see (OpoAllySync's spot lookup and dedup; a spot in our ledger is ours, not the ally's). Once per outpost tick; AllyStaticsSync has run.
void OpoTeamBuild()
{
	gOpoTlPos.resize(0);
	gOpoTlInc.resize(0);
	gOpoTlOwn.resize(0);
	const array<int>@ otmRows = MexRows();
	const float otmMul = IncomeMult();
	for (uint otmQ = 0; otmQ < otmRows.length(); ++otmQ) {
		const uint otmI = uint(otmRows[otmQ]);
		gOpoTlPos.insertLast(gLPos[otmI]);
		gOpoTlInc.insertLast(gLIncome[otmI] * otmMul * gLExtract[otmI]);
		gOpoTlOwn.insertLast(true);
	}
	if (!OpoTeamOn())
		return;
	array<int> otmSeen;
	for (uint otmA = 0; (otmA < gAllyStPos.length()) && (otmA < gAllyStDef.length()); ++otmA) {
		const float otmExt = Catalog::gExtractsM[gAllyStDef[otmA]];
		if (otmExt <= 0.f)
			continue;
		const AIFloat3 otmP = gAllyStPos[otmA];
		gSpotGrid.Query(otmP.x, otmP.z, 64.f);
		int otmSpot = -1;
		for (uint otmH = 0; (otmH < gSpotGrid.hit.length()) && (otmSpot < 0); ++otmH) {
			const int otmSi = gSpotGrid.hit[otmH];
			if ((otmSi >= 0) && (uint(otmSi) < gAllSpots.length()) && (gAllSpots[uint(otmSi)].distance2D(otmP) < 64.f))
				otmSpot = otmSi;
		}
		if ((otmSpot < 0) || (uint(otmSpot) >= gAllSpotInc.length()))
			continue;
		if (otmSeen.find(otmSpot) >= 0)
			continue;   // a second allied building on the same spot
		otmSeen.insertLast(otmSpot);
		if (LedgerFind(otmSpot) >= 0)
			continue;   // a spot in our ledger is ours (counted above once it extracts)
		gOpoTlPos.insertLast(otmP);
		gOpoTlInc.insertLast(gAllSpotInc[uint(otmSpot)] * otmMul * otmExt);
		gOpoTlOwn.insertLast(false);
	}
}

// apex-patch (local) 234, D2: an ally's fresh published outpost lies within otmGap of otmAt.
bool OpoAlliedOpoWithin(const AIFloat3& in otmAt, float otmGap)
{
	for (uint otmI = 0; otmI < gOpoAoX.length(); ++otmI) {
		if (otmAt.distance2D(AIFloat3(gOpoAoX[otmI], 0.f, gOpoAoZ[otmI])) <= otmGap)
			return true;
	}
	return false;
}

void OpoSkip(int opWhy, const string &in opName, const AIFloat3& in opAt, int opN, float opInc)
{
	if (ai.frame < gOpoSkipAt[opWhy - 1])
		return;
	gOpoSkipAt[opWhy - 1] = ai.frame + OPO_LOG_S * SECOND;
	AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=skip why=" + opName + " x=" + int(opAt.x) + " z=" + int(opAt.z)
		+ " mex=" + opN + " inc=" + NnF(opInc, 1));
}

void OpoFound()
{
	const bool opTeam = OpoTeamOn();   // apex-patch (local) 234
	const float opAllyW = ai.GetTunable("apex_outpost_ally_w", TUNE_OUTPOST_ALLY_W);   // apex-patch (local) 234
	int opMin = int(ai.GetTunable("apex_outpost_min_mex", TUNE_OUTPOST_MIN_MEX));
	if (opMin < 1)
		opMin = 1;
	// apex-patch (local) 226: with the pair switch on, 2 extractors found an outpost on every map.
	if (OpoPairOn() && (opMin > 2))
		opMin = 2;
	int opEff = opMin;   // apex-patch (local) 227: on Supreme Isthmus a 2-spot island group may found from 2
	if ((opEff > 2) && IsleMap())
		opEff = 2;
	if (gOpoTlPos.length() < uint(opEff))   // apex-patch (local) 234: the team list (ours only with apex_outpost_team 0)
		return;
	const float opGap = ai.GetTunable("apex_outpost_gap", TUNE_OUTPOST_GAP);
	const float opIncGate = ai.GetTunable("apex_outpost_income", TUNE_OUTPOST_INCOME);
	const int opMax = OpoMaxN();
	int opLive = 0;
	int opFree = -1;
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (gOpoLive[s])
			++opLive;
		else if (opFree < 0)
			opFree = s;
	}
	float opBestScore = -1.f;
	AIFloat3 opBestAt;
	int opBestN = 0;
	int opBestOwn = 0;   // apex-patch (local) 234
	float opBestInc = 0.f;
	bool opBestAlly = false;
	bool opBestIsl = false;   // 227
	for (uint a = 0; a < gOpoTlPos.length(); ++a) {   // apex-patch (local) 234: over the team list (was MexRows rows into gLPos)
		const uint opIa = a;
		array<int> opMem;
		for (uint b = 0; b < gOpoTlPos.length(); ++b) {
			if (gOpoTlPos[b].distance2D(gOpoTlPos[opIa]) <= OPO_CLUSTER_R)
				opMem.insertLast(int(b));
		}
		// Drop the farthest from the mean until every one lies within OPO_CLUSTER_R of it.
		bool opOk = false;
		AIFloat3 opMean;
		while (opMem.length() >= uint(opEff)) {
			float opSx = 0.f, opSz = 0.f;
			for (uint m = 0; m < opMem.length(); ++m) {
				opSx += gOpoTlPos[uint(opMem[m])].x;
				opSz += gOpoTlPos[uint(opMem[m])].z;
			}
			opMean = AIFloat3(opSx / float(opMem.length()), 0.f, opSz / float(opMem.length()));
			float opFar = 0.f;
			uint opFarAt = 0;
			for (uint m = 0; m < opMem.length(); ++m) {
				const float opDm = gOpoTlPos[uint(opMem[m])].distance2D(opMean);
				if (opDm > opFar) {
					opFar = opDm;
					opFarAt = m;
				}
			}
			if (opFar <= OPO_CLUSTER_R) {
				opOk = true;
				break;
			}
			opMem.removeAt(opFarAt);
		}
		if (!opOk)
			continue;
		const bool opIsl = (IsleRow(opMean) >= 0);   // 227
		if ((opMem.length() < uint(opMin)) && !((opMem.length() == 2) && opIsl))
			continue;   // 227: under the minimum and not an island pair: dropped silently, as before
		float opInc = 0.f;
		float opIncAlly = 0.f;   // apex-patch (local) 234: the allied members' income
		int opOwnN = 0;
		for (uint m = 0; m < opMem.length(); ++m) {
			if (gOpoTlOwn[uint(opMem[m])]) {
				opInc += gOpoTlInc[uint(opMem[m])];
				++opOwnN;
			} else {
				opIncAlly += gOpoTlInc[uint(opMem[m])];
			}
		}
		if (opTeam && (opOwnN == 0))
			continue;   // apex-patch (local) 234: a group with none of our extractors is some ally's to found: dropped silently
		const int opN = int(opMem.length());
		// The truth table, in its order.
		int opWhy = 0;
		if (opMean.distance2D(Builder::gHomePos) <= opGap)
			opWhy = 1;
		for (int s = 0; (opWhy == 0) && (s < OPO_SLOTS); ++s) {
			if (gOpoLive[s] && (opMean.distance2D(OpoPos(s)) <= opGap))
				opWhy = 1;
		}
		if ((opWhy == 0) && (XfZoneOf(opMean) == 2))
			opWhy = 2;
		else if ((opWhy == 0) && (Eco::MInc() < opIncGate))
			opWhy = 3;
		else if ((opWhy == 0) && ((opLive >= opMax) || (opFree < 0)))
			opWhy = 4;
		else if ((opWhy == 0) && OpoBanned(opMean))
			opWhy = 5;
		else if ((opWhy == 0) && opTeam && OpoAlliedOpoWithin(opMean, opGap))
			opWhy = 6;   // apex-patch (local) 234: an ally already holds an outpost here: the first to found wins
		if (opWhy != 0) {
			const array<string> opNames = {"gap", "zone", "income", "max", "ban", "allyopo"};
			OpoSkip(opWhy, opNames[uint(opWhy - 1)], opMean, opN, opInc);
			continue;
		}
		const bool opAlly = OpoAllyNear(opMean);
		const float opScore = (opInc + opIncAlly * opAllyW) * (opAlly ? 0.5f : 1.f);   // apex-patch (local) 234: allied extractors score at apex_outpost_ally_w (none with the switch at 0)
		if (opScore > opBestScore) {
			opBestScore = opScore;
			opBestAt = opMean;
			opBestN = opN;
			opBestOwn = opOwnN;   // apex-patch (local) 234
			opBestInc = opInc;
			opBestAlly = opAlly;
			opBestIsl = opIsl;
		}
	}
	if ((opBestScore < 0.f) || (opFree < 0))
		return;
	gOpoLive[opFree] = true;
	gOpoIsle[opFree] = opBestIsl;   // 227
	gOpoR[opFree] = OPO_WORK_R;   // apex-patch (local) 229: every outpost starts at 1,800 and grows by failures (outpost_mini.as)
	gOpoRSteps[opFree] = 0;
	gOpoRRest[opFree] = 0;
	OmbSearchReset(opFree);
	OmbOrdPurge(opFree);
	gOpoId[opFree] = gOpoNextId;
	++gOpoNextId;
	gOpoX[opFree] = opBestAt.x;
	gOpoZ[opFree] = opBestAt.z;
	gOpoMex[opFree] = opBestN;
	gOpoOwnN[opFree] = opBestOwn;   // apex-patch (local) 234
	gOpoInc[opFree] = opBestInc;   // 234: our own income only
	gOpoTech[opFree] = (CeilingConsOwned() > 0) ? 2 : 1;   // 216 records it; 217 grows the outpost by it
	gOpoLow[opFree] = -1;
	gOpoCoolTo[opFree] = 0;
	gOpoN[opFree] = 0;
	gOpoBP[opFree] = 0.f;
	gOpoAdd[opFree] = 0;
	gOpoRel[opFree] = 0;
	gOpoLogAt[opFree] = ai.frame + OPO_LOG_S * SECOND;
	gOpoDefLogAt[opFree] = ai.frame + OPO_LOG_S * SECOND;
	OpoCount();
	string opFoundTail = "";   // apex-patch (local) 234: own and team counts, with the switch on
	if (opTeam)
		opFoundTail = " own=" + opBestOwn + " team=" + opBestN;
	AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=found id=" + gOpoId[opFree] + " x=" + int(opBestAt.x) + " z=" + int(opBestAt.z)
		+ " mex=" + opBestN + " inc=" + NnF(opBestInc, 1) + " tech=" + gOpoTech[opFree] + " ally=" + (opBestAlly ? 1 : 0)
			+ " isle=" + (opBestIsl ? 1 : 0) + opFoundTail);
}

//------------------------------------------------------------------------------
// D3 recount and ending
//------------------------------------------------------------------------------
// apex-patch (local) 234 review: no default string argument (none exists elsewhere in the tree): OpoEnd keeps its signature, OpoEndWhy takes the logged reason.
void OpoEndWhy(int s, const string &in opEndWhy)   // apex-patch (local) 234: the reason logged ("mex" as before; "dup ally=<team>")
{
	// The crew goes home at once; the buildings stay ours.
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if (u is null)
			continue;
		const int opId = int(u.id);
		if ((opId >= 0) && (opId < int(gCrewOf.length())) && (gCrewOf[opId] == OPO_CREW0 + s)) {
			gCrewOf[opId] = 0;
			gOpoOwn[opId] = 0;   // apex-patch (local) 229: its own constructors are home hands from now on
			gOpoOwnTotAt = -1;
		}
	}
	AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=end id=" + gOpoId[s] + " why=" + opEndWhy + " mex=" + gOpoMex[s]);
	AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=ban id=" + gOpoId[s] + " x=" + int(gOpoX[s]) + " z=" + int(gOpoZ[s])
		+ " secs=" + OPO_BAN_S);
	gOpoBanX.insertLast(gOpoX[s]);
	gOpoBanZ.insertLast(gOpoZ[s]);
	gOpoBanTo.insertLast(ai.frame + OPO_BAN_S * SECOND);
	OmbOrdPurge(s);   // apex-patch (local) 229
	gOpoLive[s] = false;
	gOpoIsle[s] = false;   // 227
	gOpoN[s] = 0;
	gOpoBP[s] = 0.f;
	gOpoMex[s] = 0;
	gOpoOwnN[s] = 0;   // apex-patch (local) 234
	gOpoLow[s] = -1;
	OpoCount();
}

void OpoEnd(int s)
{
	OpoEndWhy(s, "mex");
}

// apex-patch (local) 234, D4: one outpost per place. A live slot of ours whose centre lies within apex_outpost_gap of a fresh outpost of an ally
// with a lower team id ends (crew home, centre banned). Two seats that found in one tick therefore resolve to the lower id within a tick.
void OpoDupEnd()
{
	if (!OpoTeamOn() || (gOpoAny <= 0))
		return;
	const float opDupGap = ai.GetTunable("apex_outpost_gap", TUNE_OUTPOST_GAP);
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s])
			continue;
		int opDupT = -1;
		for (uint k = 0; (k < gOpoAoX.length()) && (k < gOpoAoZ.length()) && (k < gOpoAoT.length()) && (opDupT < 0); ++k) {
			if ((gOpoAoT[k] < ai.teamId) && (OpoPos(s).distance2D(AIFloat3(gOpoAoX[k], 0.f, gOpoAoZ[k])) <= opDupGap))
				opDupT = gOpoAoT[k];
		}
		if (opDupT >= 0)
			OpoEndWhy(s, "dup ally=" + opDupT);
	}
}

void OpoRecount()
{
	const int opHold = OpoPairOn() ? 1 : 2;   // apex-patch (local) 226: extractors that keep an outpost alive
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s])
			continue;
		const AIFloat3 opC = OpoPos(s);
		int opN = 0;   // apex-patch (local) 234: the team's extractors within the radius (the team list; ours only with the switch at 0)
		int opOwnC = 0;
		float opInc = 0.f;   // ...our own income
		for (uint q = 0; q < gOpoTlPos.length(); ++q) {
			if (gOpoTlPos[q].distance2D(opC) <= OPO_CLUSTER_R) {
				++opN;
				if (gOpoTlOwn[q]) {
					++opOwnC;
					opInc += gOpoTlInc[q];
				}
			}
		}
		gOpoMex[s] = opN;
		gOpoOwnN[s] = opOwnC;
		gOpoInc[s] = opInc;
		if (opN >= (gOpoIsle[s] ? 1 : opHold)) {   // apex-patch (local) 226: was opN >= 2; 227: an island pair holds until it has none
			gOpoLow[s] = -1;
		} else if (gOpoLow[s] < 0) {
			gOpoLow[s] = ai.frame;
		} else if (ai.frame - gOpoLow[s] >= OPO_END_S * SECOND) {
			OpoEnd(s);
		}
	}
}

//------------------------------------------------------------------------------
// D4 crews
//------------------------------------------------------------------------------
// Part-way through a building: its task has a frame standing.
bool OpoBusy(CCircuitUnit@ unit)
{
	IUnitTask@ opT = unit.task;
	return (opT !is null) && (opT.GetType() == Task::Type::BUILDER) && (opT.target !is null);
}

// apex-patch (local) 227: strict reach for an island slot: the engine's path test from where the hand stands to the centre, with no
// unknown-ground escape (FloorCanReach passes a unit on ground the area map does not know). Air has no mobile type and always passes.
// ACCEPTED: the per-job reach test (decide.as) keeps its unknown-ground escape; only the join and the member re-test are strict.
bool OpoIsleReach(CCircuitUnit@ u, int s)
{
	const AIFloat3 islC = OpoPos(s);
	if (!OnMap(islC))
		return false;
	const int islD = int(u.circuitDef.id);
	return ai.CanDefReachAt(Catalog::Def(islD), u.GetPos(ai.frame), islC, Catalog::gBuildDist[islD] + 64.f);
}

// The nearest home-crew hand that could join slot s (its job done, a commander never); a ceiling hand when wantCeil.
CCircuitUnit@ OpoPick(int s, bool wantCeil)
{
	const AIFloat3 opC = OpoPos(s);
	CCircuitUnit@ opBest = null;
	float opBestD = 1e30f;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || (u.circuitDef is null) || u.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || !CrewHand(u))
			continue;
		const int opId = int(u.id);
		if ((opId < 0) || (opId >= int(gCrewOf.length())) || (gCrewOf[opId] != 0))
			continue;
		const int opDef = int(u.circuitDef.id);
		if ((Catalog::gBuildPower[opDef] <= 0.f) || (wantCeil && !ReachesCeiling(opDef)) || OpoBusy(u))
			continue;
		const float opD = u.GetPos(ai.frame).distance2D(opC);
		if ((opD < opBestD) && (gOpoIsle[s] ? OpoIsleReach(u, s) : FloorCanReach(u, opC))) {   // 227
			opBestD = opD;
			@opBest = u;
		}
	}
	return opBest;
}

// Release the member of slot s farthest from its centre (one not mid-building first); false when it has none.
bool OpoReleaseOne(int s, bool opKeepCeil)
{
	const AIFloat3 opC = OpoPos(s);
	CCircuitUnit@ opWorst = null;
	float opWorstD = -1.f;
	bool opWorstBusy = true;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || (u.circuitDef is null) || (OpoSlotOf(u) != s))
			continue;
		if (OpoIsOwnUnit(u))
			continue;   // apex-patch (local) 229: an own constructor is never released
		if (opKeepCeil && ReachesCeiling(int(u.circuitDef.id)))
			continue;   // apex-patch (local) 216: the tech 2 outpost's one advanced hand is not released only to be fetched back
		const bool opBusy = OpoBusy(u);
		const float opD = u.GetPos(ai.frame).distance2D(opC);
		if ((opWorst is null) || (opWorstBusy && !opBusy) || ((opWorstBusy == opBusy) && (opD > opWorstD))) {
			@opWorst = u;
			opWorstD = opD;
			opWorstBusy = opBusy;
		}
	}
	if (opWorst is null)
		return false;
	const float opBp = Catalog::gBuildPower[int(opWorst.circuitDef.id)];
	gCrewOf[int(opWorst.id)] = 0;
	if (gOpoN[s] > 0)
		--gOpoN[s];
	gOpoBP[s] = (gOpoBP[s] > opBp) ? (gOpoBP[s] - opBp) : 0.f;
	++gOpoRel[s];
	return true;
}

void OpoClearCrews()
{
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if (u is null)
			continue;
		const int opId = int(u.id);
		if ((opId >= 0) && (opId < int(gCrewOf.length())) && (gCrewOf[opId] >= OPO_CREW0)) {
			gCrewOf[opId] = 0;
			gOpoOwn[opId] = 0;   // apex-patch (local) 229
			gOpoOwnTotAt = -1;
		}
	}
	for (int s = 0; s < OPO_SLOTS; ++s) {
		gOpoN[s] = 0;
		gOpoBP[s] = 0.f;
	}
	OpoCount();
}

void OpoRebalance()
{
	if (gOpoAny <= 0)
		return;
	// The fleet and each crew, counted fresh.
	float opAll = 0.f;
	int opNB = 0;
	int opCeilHome = 0;
	array<int> opCeilIn(OPO_SLOTS, 0);
	array<int> opOwnIn(OPO_SLOTS, 0);   // apex-patch (local) 229: own constructors per outpost
	for (int s = 0; s < OPO_SLOTS; ++s) {
		gOpoN[s] = 0;
		gOpoBP[s] = 0.f;
	}
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || (u.circuitDef is null) || u.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
			continue;
		const int opDef = int(u.circuitDef.id);
		const float opBp = Catalog::gBuildPower[opDef];
		if (opBp <= 0.f)
			continue;
		const int opId = int(u.id);
		const bool opOwn = OpoIsOwnUnit(u);   // apex-patch (local) 229: an own constructor is outside the fleet, the budget and the share target
		if (!opOwn) {   // apex-patch (local) 229
			opAll += opBp;   // apex-patch (local) 229
			++opNB;   // apex-patch (local) 229
		}
		if ((opId < 0) || (opId >= int(gCrewOf.length())))
			continue;
		if (!opOwn && (gOpoOwn[opId] > 0)) {
			gOpoOwn[opId] = 0;   // apex-patch (local) 229: a stale mark (its slot ended or its crew value changed)
			gOpoOwnTotAt = -1;
		}
		const int opS = OpoSlotOf(u);
		if ((opS >= 0) && gOpoIsle[opS] && !OpoIsleReach(u, opS)) {
			// 227: an island member that can no longer reach it goes home; the pick applies the same test, so it is not taken back.
			if (opOwn) {   // apex-patch (local) 229: it loses its mark and counts as a home hand from now on
				gOpoOwn[opId] = 0;
				gOpoOwnTotAt = -1;
				opAll += opBp;
				++opNB;
			}
			gCrewOf[opId] = 0;
			++gOpoRel[opS];
			if (ReachesCeiling(opDef))
				++opCeilHome;   // 227: it is a home hand from now on
			if (ai.frame >= gOpoIsleRelAt[opS]) {
				gOpoIsleRelAt[opS] = ai.frame + OPO_LOG_S * SECOND;
				AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=release id=" + gOpoId[opS] + " unit=" + opId + " why=reach");
			}
		} else if (opS >= 0) {
			++gOpoN[opS];
			if (opOwn) {   // apex-patch (local) 229: counted in gOpoN, not in the crew's build power or ceiling hands
				++opOwnIn[opS];
			} else {   // apex-patch (local) 229
				gOpoBP[opS] += opBp;   // apex-patch (local) 229
				if (ReachesCeiling(opDef))   // apex-patch (local) 229
					++opCeilIn[opS];   // apex-patch (local) 229
			}
		} else if (gCrewOf[opId] >= OPO_CREW0) {
			gCrewOf[opId] = 0;   // its outpost has ended
		} else if ((gCrewOf[opId] == 0) && ReachesCeiling(opDef)) {
			++opCeilHome;
		}
	}
	OpoCount();
	if ((opNB == 0) || (opAll <= 1.f))
		return;
	const float opOne = opAll / float(opNB);
	float opSumInc = 0.f;
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (gOpoLive[s])
			opSumInc += gOpoInc[s];
	}
	float opTotInc = Eco::MInc();
	if (opTotInc < opSumInc)
		opTotInc = opSumInc;
	if (opTotInc < 1.f)
		return;
	// What the outposts may hold: all but the home keep, less the field crew's third (taken first while it has jobs).
	const float opReserve = (gCrewJobs > 0) ? (opAll / 3.f) : gCrewFieldBP;
	float opBudget = opAll * (1.f - OpoHomeKeep()) - opReserve;
	if (opBudget < 0.f)
		opBudget = 0.f;
	float opCapShare = OpoCrewShare();   // apex-patch (local) 250: apex_outpost_crew_cap, or the larger rung-4 share while it is open
	if (opCapShare > 1.f)
		opCapShare = 1.f;
	const float opCap = opAll * opCapShare;
	array<float> opTgt(OPO_SLOTS, 0.f);
	float opSumT = 0.f;
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s])
			continue;
		float opT = opAll * (gOpoInc[s] / opTotInc);
		if (opT < opOne)
			opT = opOne;
		if (opT > opCap)
			opT = opCap;
		opTgt[s] = opT;
		opSumT += opT;
	}
	if ((opSumT > opBudget) && (opSumT > 0.f)) {
		const float opK = opBudget / opSumT;
		for (int s = 0; s < OPO_SLOTS; ++s)
			opTgt[s] *= opK;
	}
	// Release what is over target by more than one builder, then add what is short by one.
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s])
			continue;
		while ((gOpoBP[s] - opTgt[s] > opOne) && OpoReleaseOne(s, (gOpoTech[s] >= 2) && (opCeilIn[s] <= 1) && (CeilingConsHome() >= 2))) {
		}
	}
	OpoCount();
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s])
			continue;
		for (int g = 0; g < 4; ++g) {
			// Once we own 2 advanced constructors a tech 2 outpost's crew includes one (one stays home).
			const bool opNeedC = (gOpoTech[s] >= 2) && (opCeilIn[s] == 0) && (CeilingConsHome() >= 2) && (opCeilHome >= 2);   // apex-patch (local) 229 review: home's advanced hands, not the outposts' own
			if (ai.frame < gOpoCoolTo[s])
				break;
			// apex-patch (local) 216: every outpost gets a first builder while the budget holds, even when scaling took its target under one.
			const bool opShort = ((opTgt[s] - gOpoBP[s]) >= opOne) || (gOpoN[s] - opOwnIn[s] == 0);   // apex-patch (local) 229: own constructors are not the first builder
			if (!opShort && !opNeedC)
				break;
			bool opGotCeil = opNeedC;
			CCircuitUnit@ opU = null;
			if (opNeedC)
				@opU = OpoPick(s, true);
			if ((opU is null) && opShort) {
				@opU = OpoPick(s, false);
				opGotCeil = false;
			}
			if (opU is null)
				break;
			const int opDef = int(opU.circuitDef.id);
			const float opBp = Catalog::gBuildPower[opDef];
			if ((gOpoCrewBP + opBp > opBudget) || (gOpoBP[s] + opBp > opCap))
				break;
			gCrewOf[int(opU.id)] = OPO_CREW0 + s;
			++gOpoN[s];
			gOpoBP[s] += opBp;
			gOpoCrewBP += opBp;
			++gOpoAdd[s];
			if (opGotCeil || ReachesCeiling(opDef)) {
				++opCeilIn[s];
				if (opCeilHome > 0)
					--opCeilHome;
			}
		}
	}
	OpoCount();
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s] || (ai.frame < gOpoLogAt[s]))
			continue;
		gOpoLogAt[s] = ai.frame + OPO_LOG_S * SECOND;
		AiLog(Factory::T() + "apex: outpost-crew t=" + ai.teamId + " id=" + gOpoId[s] + " n=" + gOpoN[s] + " bp=" + int(gOpoBP[s])
			+ " target=" + int(opTgt[s]) + " home=" + int(100.f * (opAll - gCrewFieldBP - gOpoCrewBP) / opAll)
			+ " add=" + gOpoAdd[s] + " rel=" + gOpoRel[s] + " t2=" + opCeilIn[s]
			+ " share=" + int(100.f * gOpoBP[s] / opAll) + " all=" + int(opAll) + " field=" + int(gCrewFieldBP)
			+ " plants=" + (OgrOn() ? OgrPlantsAt(s, -1, false) : 0)   // apex-patch (local) 218
			+ " r=" + int(gOpoR[s]) + " own=" + opOwnIn[s] + "/" + OpoOwnCap(s));   // apex-patch (local) 229
		gOpoAdd[s] = 0;
		gOpoRel[s] = 0;
	}
}

//------------------------------------------------------------------------------
// D6 defence
//------------------------------------------------------------------------------
// The allied extractors within an outpost's area (OpoR, 229) of our outposts: those no tower covers (and no allied plant owns) join the stake.
void OpoAllySync()
{
	gOpoAlyPos.resize(0);
	gOpoAlyW.resize(0);
	gOpoAlyKey.resize(0);
	for (int s = 0; s < OPO_SLOTS; ++s) {
		gOpoDefAlly[s] = 0;
		gOpoDefCov[s] = 0;
		gOpoDefUnc[s] = 0;
	}
	const float opW = ai.GetTunable("apex_outpost_ally_w", TUNE_OUTPOST_ALLY_W);
	if ((gOpoAny <= 0) || (opW <= 0.f))
		return;
	const float opH = PfHorizon();
	const float opIncMul = IncomeMult();
	const float opCoverR = Brain::LightTowerRange();
	array<int> opSeen;
	for (uint i = 0; i < gAllyStPos.length(); ++i) {
		const float opExt = Catalog::gExtractsM[gAllyStDef[i]];
		if (opExt <= 0.f)
			continue;
		const AIFloat3 opP = gAllyStPos[i];
		const int opNear = OpoOwnerAt(opP);   // apex-patch (local) 229: the outpost whose area holds it (was the nearest slot within OPO_WORK_R)
		if (opNear < 0)
			continue;
		gSpotGrid.Query(opP.x, opP.z, 64.f);
		int opSpot = -1;
		for (uint q = 0; (q < gSpotGrid.hit.length()) && (opSpot < 0); ++q) {
			const int opSi = gSpotGrid.hit[q];
			if ((opSi >= 0) && (uint(opSi) < gAllSpots.length()) && (gAllSpots[uint(opSi)].distance2D(opP) < 64.f))
				opSpot = opSi;
		}
		if (opSpot < 0)
			continue;
		if (opSeen.find(opSpot) >= 0)
			continue;   // a second allied building on the same spot
		opSeen.insertLast(opSpot);
		const int opKey = -(OPO_ALLY_KEY0 + opSpot) - 1;
		++gOpoDefAlly[opNear];
		bool opBase = false;
		for (uint k = 0; (k < gAllyPlPos.length()) && !opBase; ++k)
			opBase = (opP.distance2D(gAllyPlPos[k]) < OPO_PLANT_R);
		if (opBase || MexHasCover(opP, opCoverR)) {
			++gOpoDefCov[opNear];
			continue;
		}
		const float opWorth = gAllSpotInc[uint(opSpot)] * opIncMul * opExt * opH * opW;
		if (opWorth <= 0.f)
			continue;
		++gOpoDefUnc[opNear];
		gOpoAlyPos.insertLast(opP);
		gOpoAlyW.insertLast(opWorth);
		gOpoAlyKey.insertLast(opKey);
	}
}

// Called by PfRebuild (protect_field.as) before it commits the pass: the allied extractors join the stake.
void OpoStakeAdd()
{
	if (gOpoAlyPos.length() == 0)
		return;
	for (uint i = 0; i < gOpoAlyPos.length(); ++i) {
		gPfNPos.insertLast(gOpoAlyPos[i]);
		gPfNWorth.insertLast(gOpoAlyW[i]);
		gPfNIsMex.insertLast(true);
		gPfNKey.insertLast(gOpoAlyKey[i]);
		gPfTotal += gOpoAlyW[i];
	}
}

void OpoDefLog()
{
	for (int s = 0; s < OPO_SLOTS; ++s) {
		if (!gOpoLive[s] || (ai.frame < gOpoDefLogAt[s]))
			continue;
		gOpoDefLogAt[s] = ai.frame + OPO_LOG_S * SECOND;
		int opTowers = 0;
		for (uint t = 0; t < gProtPos[PROT_DEF].length(); ++t) {
			if (gProtPos[PROT_DEF][t].distance2D(OpoPos(s)) <= gOpoR[s])   // apex-patch (local) 229
				++opTowers;
		}
		AiLog(Factory::T() + "apex: outpost-def t=" + ai.teamId + " id=" + gOpoId[s] + " own=" + gOpoOwnN[s] + " ally=" + gOpoDefAlly[s]
			+ " cov=" + gOpoDefCov[s] + " uncov=" + gOpoDefUnc[s] + " towers=" + opTowers
			+ " an=" + ((OspOn() && (OspHave(OSP_AN, s) > 0)) ? 1 : 0));   // apex-patch (local) 221: an anti-nuke of ours stands or is ordered in its area
	}
}

//------------------------------------------------------------------------------
// The clock
//------------------------------------------------------------------------------
void OpoUpdate()
{
	if (!OpoOn() || (ai.frame < gOpoTickAt))
		return;
	gOpoTickAt = ai.frame + OPO_TICK_S * SECOND;
	if (!Builder::gHomeSet)
		return;
	CacheSpots();
	AllyStaticsSync();
	OpoReadAllies();
	OpoDupEnd();   // apex-patch (local) 234: one outpost per place, the lower team id keeps it
	OpoTeamBuild();   // apex-patch (local) 234: the team list for the recount and founding
	OpoRecount();
	OgrTick();   // apex-patch (local) 218: a T1 outpost becomes tech 2 once we own an advanced constructor
	OmbFullTick();   // apex-patch (local) 229: the fullness trigger of the radius
	OpoFound();
	OnvTick();   // apex-patch (local) 222: each live outpost's wet yard site, at founding and every tick
	OpoPublish();
	IplTick();   // apex-patch (local) 228: plateau owner values (plateau.as)
	if (CrewSplitOn()) {
		CrewRefresh();
		OpoRebalance();
	} else if (gOpoCrewBP > 0.f) {
		OpoClearCrews();
	}
	OpoAllySync();
	OpoDefLog();
}

}  // namespace Market
