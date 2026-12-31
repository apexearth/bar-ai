namespace Market {
// The nano FARM -- a PLANNED spot, not wherever the first nano landed
// (apexearth 2026-08-23: "we should ahead of time know generally some
// really good spots to build the economy... as far away from any active
// threat as we can"). The base frame's axis points at the front, so the
// farm sits BEHIND the anchor; the frame follows the frontline senses, so
// "behind" is already "away from influence".
AIFloat3 gFarmPos;
bool gFarmSet = false;

// Safe ground for a healthy unit told to leave the front: the farm when
// planned, else home. A function so files compiled before this one
// (Builder::Retreat in sitesafety.as) can read it -- the globals above are
// not visible there.
AIFloat3 RetirePos()
{
	if (gFarmSet)
		return gFarmPos;
	if (Builder::gHomeSet)
		return Builder::gHomePos;
	return AIFloat3(-1.f, 0.f, -1.f);
}

// The best available nano's reach -- the coverage circle everything in the
// farm must fit inside.
float gNanoRange = -1.f;
float NanoRange()
{
	if (gNanoRange > 0.f)
		return gNanoRange;
	float best = 0.f;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::gAvailable[i] || Catalog::gMobile[i])
			continue;
		if ((Catalog::gBuildPower[i] <= 0.f) || (Catalog::gBuildsList[i].length() > 0))
			continue;
		if (Catalog::gBuildDist[i] > best)
			best = Catalog::gBuildDist[i];
	}
	// Sanity-capped: an exotic long-reach def must not widen the farm
	// (a 1000-elmo reach def once did, and the Take radius it fed collapsed
	// every eco want into one standing request -- a fleet-wide freeze).
	if (best > 500.f)
		best = 500.f;
	gNanoRange = (best > 64.f) ? best : 400.f;
	return gNanoRange;
}

// How wide one row of the farm runs before the next stacks behind it. A wide
// row is a LINE, and a line is walked end to end; the same slots in a narrower
// row make a block, where the next slot is always adjacent to the last
// (apexearth: "those winds are a little bit too far on both sides, so we have
// to walk - should make tighter, less walking").
// What one nano turret absorbs of a line's production appetite, metal/s.
// Every demand term that buys lathe subtracts the lathe already standing --
// that subtraction is the only thing that closes the loop, since a turret is a
// standing structure and so RAISES ArmyTarget through gAssetsM while never
// counting toward ArmyValue.
const float NANO_ABSORB = 17.5f;

// Whether growth honours the aisle as well as the seed. A tunable because it
// trades directly against base sprawl: a cluster that may not grow toward its
// neighbour seeds another one further out instead.
bool AisleOnGrow()
{
	return ai.GetTunable("apex_aisle_grow", TUNE_AISLE_GROW) > 0.f;
}

float FarmRowW()
{
	const float w = ai.GetTunable("apex_farm_row_w", TUNE_FARM_ROW_W);
	return (w > 64.f) ? w : 64.f;
}
// How far back the farm has actually been used. Read by InteriorSite to keep
// factories clear of the block.

// Every metal spot on the map, cached on first use -- planned placements
// must never stand on one (watched: buildings over mexes).
array<AIFloat3> gAllSpots;
// The MAP's raw income for each spot. CEconomyManager::GetMexSpotIncome reads a
// fixed entry of the metal manager's spot table, so it is the same number all
// game -- and PickSpot asked the engine for it once per map spot per election.
array<float> gAllSpotInc;
bool gSpotsCached = false;
// The spot list is fixed for the game, and FarmSlot asks this question once per
// candidate slot -- so the walk was (slots) x (every mex on the map).
Grid::Cells gSpotGrid;
void CacheSpots()
{
	if (gSpotsCached)
		return;
	gSpotsCached = true;
	for (int i = 0; i < 4096; ++i) {   // a metal map keeps its whole tiling (C++ apex_metal_full, up to 3000)
		const AIFloat3 sp = aiEconomyMgr.GetMexSpotPos(i);
		if (sp.x < 0.f)
			break;
		gAllSpots.insertLast(sp);
		gAllSpotInc.insertLast(aiEconomyMgr.GetMexSpotIncome(i));
	}
	gSpotGrid.Begin(256.f, 0.f, 0.f,
			float(AiTerrainWidth()), float(AiTerrainHeight()));
	string ls;
	for (uint i = 0; i < gAllSpots.length(); ++i) {
		gSpotGrid.Add(gAllSpots[i].x, gAllSpots[i].z);
		ls += " " + int(gAllSpots[i].x) + "," + int(gAllSpots[i].z);
	}
	// The map's spot table, once: tools check every placed line against it.
	AiLog("apex: spots t=" + ai.teamId + " n=" + gAllSpots.length() + ls);
}
// A mex spot within r that is ours or still free: ground worth standing on.
// A spot the enemy has built on reads their cost at the point and is a raid
// target, not held ground.
bool HeldOrOpenSpotNear(const AIFloat3& in p, float r)
{
	CacheSpots();
	gSpotGrid.Query(p.x, p.z, r);
	for (uint q = 0; q < gSpotGrid.hit.length(); ++q) {
		const int si = gSpotGrid.hit[q];
		const AIFloat3 sp = gAllSpots[uint(si)];
		if (p.distance2D(sp) >= r)
			continue;
		if (LedgerFind(si) >= 0)
			return true;
		if (ai.GetEnemyCostAt(sp, 48.f) <= 0.f)
			return true;
	}
	return false;
}

bool NearSpotR(const AIFloat3& in p, float r)
{
	CacheSpots();
	gSpotGrid.Query(p.x, p.z, r);
	for (uint q = 0; q < gSpotGrid.hit.length(); ++q) {
		if (p.distance2D(gAllSpots[uint(gSpotGrid.hit[q])]) < r)
			return true;
	}
	return false;
}

bool NearSpot(const AIFloat3& in p)
{
	return NearSpotR(p, 100.f);
}

//------------------------------------------------------------------------------
// THE TEMPORAL-CONSISTENCY LAW's shared primitives (apexearth's 10 m/s
// arithmetic: com + 3 cons feeding a T2 lab while 2 safe mexes sat open).
// Every proposer that claims "my BP converts to progress" buys from
// FreeMetalFlow; every feed-bound build is charged what it postpones via
// OpenSpotStream + UpDemand. New pricing goes through these, not around.
//------------------------------------------------------------------------------

// Metal flow the economy has genuinely unspent: income above pull, plus a
// bank trickle. This is ALL the throughput another pair of hands can add
// anywhere -- marginal BP at a fed site is worth zero.
float FreeMetalFlow()
{
	const float free = (Eco::MInc() - Eco::MPull() - WalkingDrainM())
			+ Eco::MCur() / 60.f + TeamTechInflow();
	return (free > 0.f) ? free : 0.f;
}

// The drain of hands still walking to their job: not in the pull yet, drawn the moment they arrive (his 11-11 watch:
// every hand sent to two T2 labs the bank could not feed, while the extractors that would have fed them sat unbuilt).
int gWalkDrainAt = -1;
float gWalkDrain = 0.f;
float WalkingDrainM()
{
	if (gWalkDrainAt == ai.frame)
		return gWalkDrain;
	gWalkDrainAt = ai.frame;
	float d = 0.f;
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ t = Requests::gLive[li];
		if ((t is null) || (t.buildDef is null))
			continue;
		array<CCircuitUnit@>@ crew = t.GetUnits();
		if (crew is null)
			continue;
		const AIFloat3 at = t.GetBuildPos();
		// The job's own metal per build-power second: an extractor draws a fraction of what a fusion does.
		const int jd = int(t.buildDef.id);
		const float dens = (Catalog::gBuildTime[jd] > 1.f) ? (Catalog::gCostM[jd] / Catalog::gBuildTime[jd]) : (7.f / 80.f);
		// A hand building a big frame stands its reach plus the footprint off the centre, not inside its reach.
		const float half = float((Catalog::gFootX[jd] > Catalog::gFootZ[jd]) ? Catalog::gFootX[jd] : Catalog::gFootZ[jd]) * 8.f;
		for (uint c = 0; c < crew.length(); ++c) {
			CCircuitUnit@ u = crew[c];
			if (u is null)
				continue;
			const int ud = int(u.circuitDef.id);
			if (u.GetPos(ai.frame).distance2D(at) > Catalog::gBuildDist[ud] + half)
				d += Catalog::gBuildPower[ud] * dens;
		}
	}
	for (uint g = 0; g < gGuardUnit.length(); ++g) {
		CCircuitUnit@ u = gGuardUnit[g];
		CCircuitUnit@ b = gGuardBoss[g];
		if ((u is null) || (b is null))
			continue;
		// A guard draws only while its boss builds something: one following a walking commander draws nothing.
		IUnitTask@ bt = b.task;
		if ((bt is null) || (bt.GetType() != Task::Type::BUILDER) || (bt.buildDef is null))
			continue;
		const int bd = int(bt.buildDef.id);
		const int ud = int(u.circuitDef.id);
		const float bHalf = float((Catalog::gFootX[bd] > Catalog::gFootZ[bd]) ? Catalog::gFootX[bd] : Catalog::gFootZ[bd]) * 8.f;
		if (u.GetPos(ai.frame).distance2D(b.GetPos(ai.frame)) <= Catalog::gBuildDist[ud] + bHalf)
			continue;
		const float gDens = (Catalog::gBuildTime[bd] > 1.f) ? (Catalog::gCostM[bd] / Catalog::gBuildTime[bd]) : (7.f / 80.f);
		d += Catalog::gBuildPower[ud] * gDens;
	}
	gWalkDrain = d;
	return d;
}

// Where a fusion-tier generator belongs: beside standing or building kin,
// else the deep rear of the base axis, furthest from the enemy.
AIFloat3 BigEnergySite()
{
	const float bar = ai.GetTunable("apex_big_e", TUNE_BIG_E);
	const array<int>@ _own29 = OwnedDefs();
	for (uint _oi29 = 0; _oi29 < _own29.length(); ++_oi29) {
		const uint d = uint(_own29[_oi29]);
		if ((gOwnCount[d] <= 0) || (Catalog::gMakeE[int(d)] < bar))
			continue;
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(Catalog::Def(int(d)),
				Builder::gHomePos, 8000.f);
		if ((us !is null) && (us.length() > 0) && (us[us.length() - 1] !is null))
			return us[us.length() - 1].GetPos(ai.frame);
	}
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ lt = Requests::gLive[li];
		if ((lt is null) || (lt.buildDef is null))
			continue;
		if (Catalog::gMakeE[int(lt.buildDef.id)] >= bar) {
			const AIFloat3 kp = lt.GetBuildPos();
			if (OnMap(kp))
				return kp;
		}
	}
	if (Base::gAnchorSet && Base::gAxisSet) {
		AIFloat3 back = Base::gAnchor
				- Base::gFwd * ai.GetTunable("apex_fus_back", TUNE_FUS_BACK);
		if (OnMap(back))
			return back;
	}
	return Builder::gHomePos;
}

// The richest UNGUARDED building cluster (apexearth: "we still don't
// defend the buildings we make with simple sentry defenses -- a 50 metal
// enemy unit destroys 100s of our value"). Anchors are where structures
// actually gather: factories, the fusion pack, the farm. Clock-gated;
// coverage within 450 zeroes a site.
AIFloat3 gInsPos;
float gInsM = 0.f;
int gInsAt = 127;   // phase offset -- see AiUpdate lockstep note
void RefreshInsureCluster()
{
	if (ai.frame < gInsAt)
		return;
	gInsAt = ai.frame + 10 * SECOND;
	gInsM = 0.f;
	array<AIFloat3> sites;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		if (Factory::gFacUnits[fi] !is null)
			sites.insertLast(Factory::gFacUnits[fi].GetPos(ai.frame));
	}
	sites.insertLast(BigEnergySite());
	if (gFarmSet)
		sites.insertLast(gFarmPos);
	for (uint si = 0; si < sites.length(); ++si) {
		if (!OnMap(sites[si]) || ProtCovered(PROT_DEF, sites[si], 450.f))
			continue;
		float m = 0.f;
		const array<int>@ _own30 = OwnedDefs();
		for (uint _oi30 = 0; _oi30 < _own30.length(); ++_oi30) {
			const uint dd = uint(_own30[_oi30]);
			if ((gOwnCount[dd] <= 0) || Catalog::gMobile[int(dd)])
				continue;
			array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(
					Catalog::Def(int(dd)), sites[si], 500.f);
			if (us !is null)
				m += float(us.length()) * Catalog::gCostM[int(dd)];
		}
		if (m > gInsM) {
			gInsM = m;
			gInsPos = sites[si];
		}
	}
}


// Metal spots are sacred ground: an UNCLAIMED spot is legal terrain to the
// engine's site search, so a factory landed smack on one (watched). Intent
// positions step backward (then sideways) until the footprint clears.
AIFloat3 ClearOfSpots(const AIFloat3& in pos, float clear)
{
	if (!NearSpotR(pos, clear))
		return pos;
	for (int step = 1; step <= 8; ++step) {
		if (Base::gAxisSet) {
			AIFloat3 b = pos - Base::gFwd * (96.f * float(step));
			if (OnMap(b) && !NearSpotR(b, clear))
				return b;
			AIFloat3 l = pos + Base::gAcross * (96.f * float(step));
			if (OnMap(l) && !NearSpotR(l, clear))
				return l;
			AIFloat3 rr = pos - Base::gAcross * (96.f * float(step));
			if (OnMap(rr) && !NearSpotR(rr, clear))
				return rr;
		}
	}
	return pos;
}

// Where this def already stands or is already going, near the farm. Gathered
// ONCE per placement: the island test runs per candidate slot, and
// GetOwnUnitsOfDef walks every unit we own.
// FUSION AND AFUS ARE ONE BUILDING FOR LAYOUT PURPOSES.
//
// apexearth 2026-08-31: "We should prefer to build our AFUS/fusion nearby each
// other so they can take advantage of nearby nano turrets to build even
// faster. If we can ensure the nanos are nice and tightly packed then the afus
// can also be nice and tightly packed."
//
// The lattice's kinship was per-DEF, so an advanced fusion read a fusion as a
// FOREIGN def: rule 4 refused every slot touching one, and the two tiers were
// pushed apart by construction rather than by any spacing decision. Both tiers
// also sized their cluster cap off their own count alone, so three fusions and
// four AFUS became four clusters of two instead of one block a turret ring can
// serve.
//
// The predicate is the one FarmSlot already uses for the blast-aisle rule --
// cost or output that only a reactor reaches -- so there is no second
// definition of "reactor" in this file. Advanced solar (350 metal, 75 e/s) and
// geothermal (560, 300) are both outside it.
bool BigEcoDef(int d)
{
	return Catalog::ValidId(d) && !Catalog::gMobile[d]
			&& ((Catalog::gCostM[d] >= 2500.f)
				|| (Catalog::gMakeE[d] >= 400.f));
}

// Same layout class: the same def, or two reactors.
bool LayoutKin(int a, int b)
{
	return (a == b) || (BigEcoDef(a) && BigEcoDef(b));
}

// How many of this def's LAYOUT CLASS we have committed to, at any stage. The
// cluster cap is a statement about how much of the economy one blast reaches,
// and that is a property of the reactors, not of one tier of them.
int LayoutKinCount(int defId)
{
	if (!BigEcoDef(defId))
		return (uint(defId) < gOwnCount.length()) ? gOwnCount[defId] : 0;
	int n = 0;
	for (uint i = 0; i < ComLen(); ++i) {
		if (LayoutKin(defId, gComDef[i]))
			++n;
	}
	return n;
}

// The structure register, indexed. Rebuilt only when the register itself
// changes, which is a placement or a death -- not once per asker.
Grid::Cells gSeenGrid;
int gSeenGridStamp = -1;
void SeenGridSync()
{
	if (gSeenGridStamp == Lattice::gSeenStamp)
		return;
	gSeenGridStamp = Lattice::gSeenStamp;
	gSeenGrid.Begin(256.f, 0.f, 0.f,
			float(AiTerrainWidth()), float(AiTerrainHeight()));
	for (uint i = 0; i < Lattice::gSeen.length(); ++i)
		gSeenGrid.Add(Lattice::gSeen[i].x, Lattice::gSeen[i].z);
}

// Ground held by a structure of a DIFFERENT layout class, nearest first.
// Negative when nothing foreign stands within `within`; the layout only ever
// compares this against the touch and aisle radii, so a structure further out
// than that is indistinguishable from none and the index can skip it -- the
// walk was (candidate slots) x (every structure we own), and the second term
// grows all game.
float LayoutForeignGap(int defId, const AIFloat3& in p, float within)
{
	SeenGridSync();
	gSeenGrid.Query(p.x, p.z, within);
	const bool big = BigEcoDef(defId);
	float best = -1.f;
	for (uint q = 0; q < gSeenGrid.hit.length(); ++q) {
		const uint i = uint(gSeenGrid.hit[q]);
		// Rule 4 is per-def; the reactor tiers are one building for layout.
		if (big ? LayoutKin(defId, Lattice::gSeenDef[i])
				: (Lattice::gSeenDef[i] == defId))
			continue;
		const float d = Lattice::gSeen[i].distance2D(p);
		if ((best < 0.f) || (d < best))
			best = d;
	}
	return best;
}

void KinNear(CCircuitDef@ def, array<AIFloat3>& out kin)
{
	kin.resize(0);
	if (def is null)
		return;
	// The commitment ledger, not GetOwnUnitsOfDef: it is per-def, and the
	// window that matters is exactly when two tiers decide together -- an
	// ORDERED reactor has to be kin or the second one starts its own cluster.
	if (BigEcoDef(int(def.id))) {
		for (uint i = 0; i < ComLen(); ++i) {
			if (LayoutKin(int(def.id), gComDef[i]) && OnMap(gComPos[i]))
				kin.insertLast(gComPos[i]);
		}
		return;
	}
	array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(def, gFarmPos, 6000.f);
	if (us !is null) {
		for (uint i = 0; i < us.length(); ++i) {
			if (us[i] !is null)
				kin.insertLast(us[i].GetPos(ai.frame));
		}
	}
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ t = Requests::gLive[i];
		if ((t is null) || (t.buildDef !is def))
			continue;
		const AIFloat3 bp = t.GetBuildPos();
		if (OnMap(bp))
			kin.insertLast(bp);
	}
}

// Sizes of the connected clusters `kin` forms, one entry per kin. Two of a def
// belong to the same cluster when they touch on the lattice, so a cluster is
// exactly the block a builder works without walking -- and its size is what
// says whether the next one starts here or somewhere else.
void ClusterSizes(const array<AIFloat3>& in kin, float link, array<int>& out size)
{
	const uint n = kin.length();
	array<int> grp(n, -1);
	array<int> count;
	array<uint> pend;
	int groups = 0;
	for (uint i = 0; i < n; ++i) {
		if (grp[i] >= 0)
			continue;
		// Flood from i: anything touching the growing set joins it. Each member
		// is expanded ONCE, off a pending list -- the re-sweep-until-nothing-
		// grew form this replaces rescanned the whole set per member, O(kin^3),
		// and kin is every reactor we have committed to.
		grp[i] = groups;
		count.insertLast(1);
		pend.resize(0);
		pend.insertLast(i);
		while (pend.length() > 0) {
			const uint a = pend[pend.length() - 1];
			pend.removeLast();
			for (uint b = 0; b < n; ++b) {
				if ((grp[b] >= 0) || (kin[a].distance2D(kin[b]) > link))
					continue;
				grp[b] = groups;
				++count[groups];
				pend.insertLast(b);
			}
		}
		++groups;
	}
	size.resize(n);
	for (uint i = 0; i < n; ++i)
		size[i] = count[grp[i]];
}

// THE BASE LAYOUT, one slot at a time (apexearth 2026-08-25). A building goes
// beside kin of its own def -- top, bottom, left or right -- until that cluster
// is big enough, and then the next one starts a fresh cluster an aisle away.
// Nothing is spaced by what its death does; see manager/lattice.as.
//
// Slots come off the shared lattice anchored on the BASE ANCHOR, not the farm
// centre: C++ snaps every placement onto the anchor's grid
// (CCircuitAI::SnapToBaseGrid), so a scan run from any other origin has each
// answer moved off the phase the scan itself is walking. The farm only decides
// where on the lattice to start looking.
//
// A slot is taken only if the engine agrees it is buildable AT THAT POINT. The
// old code handed out a row/column intent and let the task's own 1600-elmo
// search settle it, which is what turned a blocked slot into a building across
// the base and lost the lattice phase for everything after it.
// THE DENSEST STANDING LATHE: the turret with the most build power reaching
// it, which is the heart of whichever cluster is thickest. Invalid when no
// nano stands at all.
// THE GROUP OF TURRETS WITH THE MOST SPARE LATHE FOR THIS ASKER. One heart
// sent every ask to one group; with four or five groups standing the other
// rings idled and the walk to the one was the build time (apexearth
// 2026-09-14: "I see 4 or 5 groups of nanos, we should be willing to make
// something next to each of them in parallel... the walk times also make
// us incredibly slow"). Each turret stands for its ring: the ring's build
// power over the frames already rising in its reach, over the asker's
// walk. Invalid when no turret stands.
AIFloat3 LatheSiteFor(CCircuitUnit@ unit)
{
	AIFloat3 best(-1.f, 0.f, -1.f);
	float bestScore = 0.f;
	if (gOwnNanoPos.length() == 0)
		return best;
	const AIFloat3 me = (unit !is null) ? unit.GetPos(ai.frame) : AIFloat3(-1.f, 0.f, -1.f);
	const float speed = (unit !is null) ? Catalog::gSpeed[int(unit.circuitDef.id)] : 0.f;
	// The frames rising, once: a live request with a standing nanoframe.
	array<AIFloat3> rising;
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ lt = Requests::gLive[li];
		if ((lt is null) || lt.IsDead() || (lt.target is null))
			continue;
		const AIFloat3 lp = lt.GetBuildPos();
		if (OnMap(lp))
			rising.insertLast(lp);
	}
	for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
		const AIFloat3 p = gOwnNanoPos[i];
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		const float bp = RingBPAt(p);
		if (bp <= 0.f)
			continue;
		int sites = 0;
		for (uint k = 0; k < rising.length(); ++k) {
			if (p.distance2D(rising[k]) < r)
				++sites;
		}
		const float spare = bp / float(1 + sites);
		const float walkSec = ((speed > 1.f) && OnMap(me)) ? (me.distance2D(p) / speed) : 0.f;
		const float score = spare / (1.f + walkSec / 60.f);
		if (score > bestScore) {
			bestScore = score;
			best = p;
		}
	}
	return best;
}

// LATHE STANDING WITH NOTHING TO LATHE [m/s]: turrets with no rising frame
// in reach. Waste beside idle turrets is not a lathe shortage (his watched
// seat: 328 turrets at 848 income, "lots of idle nano turrets").
float gIdleNanoM = 0.f;
float gBusyNanoBP = 0.f;
int gIdleNanoAt = -999999;
float IdleNanoLatheM()
{
	if (ai.frame - gIdleNanoAt < 5 * SECOND)
		return gIdleNanoM;
	gIdleNanoAt = ai.frame;
	gBusyNanoBP = 0.f;
	array<AIFloat3> rising;
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ lt = Requests::gLive[li];
		if ((lt is null) || lt.IsDead() || (lt.target is null))
			continue;
		const AIFloat3 lp = lt.GetBuildPos();
		if (OnMap(lp))
			rising.insertLast(lp);
	}
	// A factory turning out units is lathe work too: its product is no builder
	// task, so a ring feeding a gantry read idle and cancelled the gantry's own
	// nano demand.
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && LineWorking(f))
			rising.insertLast(f.GetPos(ai.frame));
	}
	float idle = 0.f;
	gIdleNanoFlag.resize(gOwnNanoPos.length());
	for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		bool busy = false;
		for (uint k = 0; (k < rising.length()) && !busy; ++k)
			busy = gOwnNanoPos[i].distance2D(rising[k]) < r;
		gIdleNanoFlag[i] = !busy;
		if (!busy)
			idle += NANO_ABSORB;
		else if (i < gOwnNanoBP.length())
			gBusyNanoBP += gOwnNanoBP[i];
	}
	gIdleNanoM = idle;
	return idle;
}

// Idle lathe that could serve THIS spot: a turret is static, so an idle one at
// another line does nothing for the line asking.
array<bool> gIdleNanoFlag;
float IdleNanoLatheNear(const AIFloat3& in p)
{
	IdleNanoLatheM();
	float idle = 0.f;
	for (uint i = 0; (i < gOwnNanoPos.length()) && (i < gIdleNanoFlag.length()); ++i) {
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		if (gIdleNanoFlag[i] && (gOwnNanoPos[i].distance2D(p) < r))
			idle += NANO_ABSORB;
	}
	return idle;
}

// Build power [workertime] of the turrets that DO have something in reach,
// counted in the same pass. The retirement market's load test: what the fleet
// is actually carrying, not what it could carry.
float BusyNanoBP()
{
	IdleNanoLatheM();
	return gBusyNanoBP;
}

// WHERE A BIG FRAME RISES FASTEST: the legal footprint the most standing
// lathe already reaches. Its arrival is the bill over the lathe that can
// touch it, so the turrets choose the ground, not the farm flank. The K
// richest turret rings are probed, one per block.
const int LATHE_SITE_PROBES = 6;
// The cell C++ will keep, not the engine's raw square, or the score is read
// off ground the build never stands on.
AIFloat3 LatticeFit(CCircuitDef@ def, const AIFloat3& in raw)
{
	if (!OnMap(raw))
		return raw;
	const float pitch = Lattice::FootPitch(int(def.id));
	AIFloat3 cell = ai.SnapToLattice(def, raw);
	for (int tries = 0; tries < 3; ++tries) {
		// THE COMMIT'S OWN QUESTION (CanPlaceCell): the cell exactly, the
		// engine's footprint test at the task's facing, every reservation.
		// Any weaker probe passed cells the commit refused (S36).
		AIFloat3 got;
		if (ai.CanPlaceCell(def, cell, got))
			return got;
		const AIFloat3 next = ai.FindBuildSiteNear(def, cell, pitch * 3.f);
		if (!OnMap(next))
			return next;
		cell = ai.SnapToLattice(def, next);
	}
	return cell;
}
array<int> gLSDefs;
array<AIFloat3> gLSPos;
array<int> gLSAt;

// Where the last frame of this def was sited: the ground its next one is due on.
bool LatheSiteLast(int d, AIFloat3 &out pos)
{
	for (uint i = 0; i < gLSDefs.length(); ++i) {
		if ((gLSDefs[i] == d) && OnMap(gLSPos[i])) {
			pos = gLSPos[i];
			return true;
		}
	}
	return false;
}
array<AIFloat3> gLSFrom;
// What of ours stands within r of a point, the three commonest defs -- the
// answer to "no room" being terrain or our own T1 clutter.
string StandingNear(const AIFloat3& in at, float r)
{
	array<int> defs;
	array<int> n;
	ComNear(at, r);
	for (uint q = 0; q < gComGrid.hit.length(); ++q) {
		const int d = gComDef[uint(gComGrid.hit[q])];
		if (!Catalog::ValidId(d) || Catalog::gMobile[d])
			continue;
		int k = defs.find(d);
		if (k < 0) {
			defs.insertLast(d);
			n.insertLast(1);
		} else {
			n[uint(k)] += 1;
		}
	}
	string txt = "(";
	for (int pass = 0; pass < 3; ++pass) {
		int best = -1;
		for (uint i = 0; i < defs.length(); ++i) {
			if ((n[i] > 0) && ((best < 0) || (n[i] > n[uint(best)])))
				best = int(i);
		}
		if (best < 0)
			break;
		txt += Catalog::Def(defs[uint(best)]).GetName() + "x" + n[uint(best)] + " ";
		n[uint(best)] = 0;
	}
	return txt + ")";
}

// Live requests with a standing nanoframe within r of a point.
// RisingNear's positions, read once: a lathe-site probe asked it per turret, each asking every live task.
void RisingPositions(array<AIFloat3>& out ps)
{
	ps.resize(0);
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ lt = Requests::gLive[li];
		if ((lt is null) || lt.IsDead() || (lt.target is null))
			continue;
		const AIFloat3 lp = lt.GetBuildPos();
		if (OnMap(lp))
			ps.insertLast(lp);
	}
}
int RisingNearIn(const array<AIFloat3>& in ps, const AIFloat3& in at, float r)
{
	int n = 0;
	for (uint i = 0; i < ps.length(); ++i) {
		if (ps[i].distance2D(at) < r)
			++n;
	}
	return n;
}

// RingBPAt at each turret, kept while the turret grid holds the same turrets in the same places.
array<float> gRingBPNano;
int gRingBPEra = -1;

int RisingNear(const AIFloat3& in at, float r)
{
	int n = 0;
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ lt = Requests::gLive[li];
		if ((lt is null) || lt.IsDead() || (lt.target is null))
			continue;
		const AIFloat3 lp = lt.GetBuildPos();
		if (OnMap(lp) && (lp.distance2D(at) < r))
			++n;
	}
	return n;
}

// ROOM FOR THE RING (apexearth 2026-09-20: a plant goes where there is room
// for nano turrets around it, not against a wall). The ring a line is due is
// its ceiling-weighted share of the ECONOMY'S POWER (LineSiteFor's share
// taken over EcoPowerM, not the free flow: free flow times the next turret
// and read 0 for every line of a 20-minute game) at the line's product
// density, net of the plant's own arm; counted only where a turret could
// stand -- the walk that will place them. Slots past that ring are not bought.
bool NanoDefLike(int d)
{
	return Catalog::gAvailable[d] && !Catalog::gMobile[d] && !Catalog::gFloater[d]
		&& !Catalog::gSub[d] && (Catalog::gBuildPower[d] > 0.f)
		&& (Catalog::gBuildsList[d].length() == 0);
}

// The ring is whoever's to build: the T2 con that places the gantry builds
// no nano at all (read nano=- for every gantry and fusion), so the mover's
// own list is tried first and any hand of ours second.
int NanoDefOf(CCircuitDef@ mover)
{
	int best = -1;
	if (mover !is null) {
		const array<int>@ builds = Catalog::BuildsOf(int(mover.id));
		for (uint i = 0; i < builds.length(); ++i) {
			const int d = builds[i];
			if (NanoDefLike(d) && ((best < 0) || (Catalog::gBuildPower[d] > Catalog::gBuildPower[best])))
				best = d;
		}
	}
	for (uint c = 1; (best < 0) && (c < gOwnCount.length()); ++c) {
		const int hd = int(c);
		if ((gOwnCount[c] <= 0) || !Catalog::gMobile[hd] || !Catalog::gBuilder[hd])
			continue;
		const array<int>@ builds = Catalog::BuildsOf(hd);
		for (uint i = 0; i < builds.length(); ++i) {
			const int d = builds[i];
			if (NanoDefLike(d) && ((best < 0) || (Catalog::gBuildPower[d] > Catalog::gBuildPower[best])))
				best = d;
		}
	}
	return best;
}

int NanosDueFor(int did, int nanoDef)
{
	if (!Catalog::ValidId(did) || !Catalog::ValidId(nanoDef)
		|| (Catalog::gBuildsList[did].length() == 0) || (Catalog::gBuildPower[nanoDef] <= 0.f))
		return 0;
	const float lineCeil = LineCostCeilOf(did);
	const float share = EcoPowerM() * lineCeil / (LineCeilSum() + lineCeil);
	const float bp = share / LineDensityOf(did) - Catalog::gBuildPower[did];
	return (bp > 0.f) ? int(ceil(bp / Catalog::gBuildPower[nanoDef])) : 0;
}

float RoomBPAt(int did, int nanoDef, int due, const AIFloat3& in s)
{
	if (due <= 0)
		return 0.f;
	array<AIFloat3> slots;
	const int n = PackSlots(nanoDef, s, did, due, slots, true);
	return float(n) * Catalog::gBuildPower[nanoDef];
}

// Labs in front, fusions behind (his 10-13: "stop making fusions in the front of our base and
// factories in the back"), measured from the middle of what we own -- the first lab stands in the
// spawn corner, so everything is in front of it. Both still take the richest lathe on their side.
// Depth is toward the enemy (ForwardFraction): the doorway axis is flipped on some layouts.
// THE MIDDLE OF THE BASE IS WHERE ITS LATHE STANDS: the worth centroid of everything we own counts every extractor on
// the map, and holding most of Great Divide it sat in the field, so the advanced lab was sited out there and every site
// among the nanos read as the back of the base; raiders killed it twice (his watch, 12-17)
bool LatheCentroid(AIFloat3& out c)
{
	if (gOwnNanoPos.length() == 0) {
		float extent;
		return BaseCentroid(c, extent);
	}
	float cx = 0.f, cz = 0.f;
	for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
		cx += gOwnNanoPos[i].x;
		cz += gOwnNanoPos[i].z;
	}
	c = AIFloat3(cx / float(gOwnNanoPos.length()), 0.f, cz / float(gOwnNanoPos.length()));
	return OnMap(c);
}

bool LatheDepthOk(int did, bool plant, const AIFloat3& in s)
{
	AIFloat3 c;
	if ((!plant && !BigEcoDef(did)) || !LatheCentroid(c))
		return true;
	const float d = Military::ForwardFraction(s) - Military::ForwardFraction(c);
	return plant ? (d >= 0.f) : (d <= 0.f);
}

int gLatheDepthRefused = 0;

// A SITE IS THE TEAM'S ANSWER, NOT THE ASKER'S. LatheSite (7.8 ms) and SuperSite (6.1 ms) were walked
// afresh for every hand that priced the same plant: his 8v8, 1,089 and 1,490 calls. Kept one memo
// lifetime and while our building set holds; C++ re-probes the lattice when the order lands, so a
// slot taken meanwhile still lands on the nearest free cell. TUNE_SITE_CACHE.
int gScOn = -1;
array<int> gScKey;
array<int> gScAt;
array<int> gScStamp;
array<AIFloat3> gScPos;
bool SiteCacheOn()
{
	if (gScOn < 0)
		gScOn = (ai.GetTunable("apex_site_cache", TUNE_SITE_CACHE) > 0.f) ? 1 : 0;
	return gScOn > 0;
}
// A placement stales only the answers whose ground it can touch: its footprint plus the widest plant's
// (a memo-lifetime cache expired exactly when the proposer missed, and hit nothing: his 8v8, siting calls
// 1,074 -> 1,157). ttl < 0: the answer lives until ground near it is taken.
const float SC_TOUCH_SQ = 16.f;
void SiteCacheTouch(const AIFloat3& in p, int defId)
{
	if (!SiteCacheOn() || !Catalog::ValidId(defId))
		return;
	// A NEW LATHE MOVES EVERY ANSWER: LatheSite and the super sites rank ground by the lathe standing there, so a
	// turret anywhere can make another block the best (his 10-20 eco game: the T2 lab went 440 elmos from the
	// turret block, on a site cached before most of them stood).
	const bool lathe = IsLatheDef(defId);
	const float r = float(Catalog::gFootX[defId] + Catalog::gFootZ[defId] + SC_TOUCH_SQ) * SQUARE_SIZE;
	for (uint i = 0; i < gScPos.length(); ++i) {
		if (lathe || (OnMap(gScPos[i]) && (gScPos[i].distance2D(p) < r)))
			gScAt[i] = -1000000;
	}
}
bool SiteCacheGet(int key, AIFloat3 &out p, int ttl = -1)
{
	for (uint i = 0; i < gScKey.length(); ++i) {
		if (gScKey[i] != key)
			continue;
		if ((gScStamp[i] != gOwnSetStamp) || (gScAt[i] < 0)
			|| ((ttl >= 0) && (ai.frame >= gScAt[i] + ttl)))
			return false;
		p = gScPos[i];
		return true;
	}
	return false;
}
void SiteCachePut(int key, const AIFloat3& in p)
{
	for (uint i = 0; i < gScKey.length(); ++i) {
		if (gScKey[i] == key) {
			gScAt[i] = ai.frame;
			gScStamp[i] = gOwnSetStamp;
			gScPos[i] = p;
			return;
		}
	}
	gScKey.insertLast(key);
	gScAt.insertLast(ai.frame);
	gScStamp.insertLast(gOwnSetStamp);
	gScPos.insertLast(p);
}

AIFloat3 LatheSite(CCircuitDef@ def, CCircuitDef@ mover, const AIFloat3& in interior)
{
	if (!SiteCacheOn() || (def is null) || (mover is null))
		return LatheSiteRaw(def, mover, interior);
	const int key = int(def.id) * 4096 + int(mover.id);
	AIFloat3 p;
	if (SiteCacheGet(key, p))
		return p;
	p = LatheSiteRaw(def, mover, interior);
	SiteCachePut(key, p);
	return p;
}

// ONE DEATH TAKES THE WHOLE FIELD. Each blast adds to the last: no fusion's explosion kills the next one alone, two do,
// and the converters between them carry it on. Run over the positions of a lost base, 339 of the 349 reactors,
// converters and turrets that died in 2 s die here too, from any one fusion. Reactors and big converters are read; the
// turrets between them only make it worse.
array<AIFloat3> gChP;
array<int> gChD;
array<int> gChG;      // chain of each building
array<float> gChM;    // metal per chain, its output over the horizon with it
int gChAt = -999999;
float ChainBlast(int d, int n, float dist)
{
	const float R = Catalog::gBlastR[d];
	const float half = 8.f * float((Catalog::gFootX[n] < Catalog::gFootZ[n]) ? Catalog::gFootX[n] : Catalog::gFootZ[n]);
	const float q = (dist > half) ? (dist - half) : 0.f;   // the engine measures to the hull
	if (q >= R)
		return 0.f;
	return Catalog::gBlastD[d] * (R - q) / (R - q * Catalog::gBlastE[d]);
}

void ChainAdd(array<CCircuitUnit@>& us)
{
	for (uint i = 0; i < us.length(); ++i) {
		if ((us[i] is null) || (us[i].circuitDef is null))
			continue;
		const int d = int(us[i].circuitDef.id);
		if (!BigEcoDef(d) || (Catalog::gBlastR[d] <= 0.f))
			continue;
		gChP.insertLast(us[i].GetPos(ai.frame));
		gChD.insertLast(d);
		gChG.insertLast(-1);
	}
}

void ChainFill()
{
	if (ai.frame - gChAt < 10 * SECOND)
		return;
	gChAt = ai.frame;
	gChP.resize(0); gChD.resize(0); gChG.resize(0); gChM.resize(0);
	ChainAdd(gOwnGen);
	ChainAdd(gOwnConv);
	const uint n = gChP.length();
	array<uint> open;
	array<float> took(n);
	for (uint i = 0; i < n; ++i) {
		if (gChG[i] >= 0)
			continue;
		const int c = int(gChM.length());
		gChM.insertLast(0.f);
		gChG[i] = c;
		open.insertLast(i);
		for (uint b = 0; b < n; ++b)
			took[b] = 0.f;
		while (open.length() > 0) {
			const uint a = open[open.length() - 1];
			open.removeLast();
			gChM[c] += Catalog::gCostM[gChD[a]] + ReactorOutM(gChD[a]) * ReactorHorizon();
			for (uint b = 0; b < n; ++b) {
				if (gChG[b] >= 0)
					continue;
				took[b] += ChainBlast(gChD[a], gChD[b], gChP[a].distance2D(gChP[b]));
				if (took[b] < Catalog::gHealth[gChD[b]])
					continue;
				gChG[b] = c;
				open.insertLast(b);
			}
		}
	}
}

// The metal that goes when a reactor at `s` does: every chain its blast starts, or whose blasts together reach it.
float ChainMAt(int d, const AIFloat3& in s)
{
	array<float> took(gChM.length());
	array<bool> hit(gChM.length());
	for (uint c = 0; c < gChM.length(); ++c) {
		took[c] = 0.f;
		hit[c] = false;
	}
	for (uint a = 0; a < gChP.length(); ++a) {
		const float dist = s.distance2D(gChP[a]);
		took[gChG[a]] += ChainBlast(gChD[a], d, dist);
		if (ChainBlast(d, gChD[a], dist) >= Catalog::gHealth[gChD[a]])
			hit[gChG[a]] = true;
	}
	float m = 0.f;
	for (uint c = 0; c < gChM.length(); ++c)
		if (hit[c] || (took[c] >= Catalog::gHealth[d]))
			m += gChM[c];
	return m;
}

// WHAT A REACTOR'S GROUND COSTS, in metal: its output while it is being raised, and at the ground's chance of being hit
// the reactor and every chain it joins, metal and output. Given back as the build power that alone would cost as much.
// Multiplied instead, build power by safety, ten times the turrets beat three times the safety: 48 of 48 in one group.
float ReactorOutM(int d)
{
	return Catalog::gMakeE[d] * ConvRate() * IncomeMult();
}

float ReactorHorizon()
{
	const float T = ai.GetTunable("apex_stake_horizon_s", TUNE_STAKE_HORIZON_S);
	return (T > 1.f) ? T : 300.f;
}

float ReactorSiteBP(int d, const AIFloat3& in s, float bp)
{
	const float outM = ReactorOutM(d);
	if ((bp <= 0.f) || (outM <= 0.f))
		return 0.f;
	const float work = Catalog::gBuildTime[d];
	const float mInc = Eco::MInc();
	const float feedS = (mInc > 0.1f) ? Catalog::gCostM[d] / mInc : 0.f;
	const float sec = (work / bp > feedS) ? (work / bp) : feedS;
	const float live = StreamSurvival(s);
	const float cost = live * outM * sec
			+ (1.f - live) * (Catalog::gCostM[d] + outM * ReactorHorizon() + ChainMAt(d, s));
	return (cost > 0.f) ? (outM * work / cost) : bp;
}

AIFloat3 LatheSiteRaw(CCircuitDef@ def, CCircuitDef@ mover, const AIFloat3& in interior)
{
	if ((def is null) || (gOwnNanoPos.length() == 0) || !Base::gAnchorSet)
		return interior;
	const int did = int(def.id);
	{
		AIFloat3 ps;
		if (PlotSite(did, ps))
			return ps;
	}
	for (uint i = 0; i < gLSDefs.length(); ++i) {
		if ((gLSDefs[i] == did) && (ai.frame - gLSAt[i] < 10 * SECOND)) {
			// A cached cell is re-asked exactly: in a busy blob a turret lands
			// on it within the cache's life (measured: six of ours on the
			// asked cell at the commit).
			// A search that found nothing answered with the ask itself, which
			// need not be placeable: re-checking it evicted every hit and the
			// whole probe ran every election.
			if ((gLSPos[i].distance2D(gLSFrom[i]) < 1.f) && (gLSFrom[i].distance2D(interior) < 1.f))
				return interior;
			AIFloat3 chk;
			if (ai.CanPlaceCell(def, gLSPos[i], chk))
				return gLSPos[i];
			gLSAt[i] = -999999;
			break;
		}
	}
	const double _tLs = Perf::T0();
	double _lsFind = 0.0, _lsRoom = 0.0;
	// One probe per BLOCK: the richest squares all sit inside one block,
	// and a big footprint fits nowhere near a block's middle.
	array<AIFloat3> rising;
	RisingPositions(rising);
	NanoMaxReach();
	if ((gRingBPEra != gNanoGridEra) || (gRingBPNano.length() != gOwnNanoPos.length())) {
		gRingBPNano.resize(gOwnNanoPos.length());
		for (uint i = 0; i < gOwnNanoPos.length(); ++i)
			gRingBPNano[i] = RingBPAt(gOwnNanoPos[i]);
		gRingBPEra = gNanoGridEra;
	}
	array<float> ringBP;
	ringBP.resize(gOwnNanoPos.length());
	for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
		ringBP[i] = gRingBPNano[i];
		ringBP[i] /= float(1 + RisingNearIn(rising, gOwnNanoPos[i], (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f));
	}
	array<int> top;
	// A block packed solid with turrets has no ground left in its reach, and the richest were exactly those (his
	// 10-20: "we keep trying to build all our buildings in the same general area which has all of its current nano
	// turret capacity used"). Idle-ranked, the probe walks on until six blocks fit.
	const int probeCap = LATHE_SITE_PROBES * 3;
	int fits = 0;
	for (int k = 0; k < probeCap; ++k) {
		int pick = -1;
		for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
			if ((ringBP[i] <= 0.f) || ((pick >= 0) && (ringBP[i] <= ringBP[uint(pick)])))
				continue;
			const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
			bool dup = false;
			for (uint t = 0; (t < top.length()) && !dup; ++t)
				dup = gOwnNanoPos[i].distance2D(gOwnNanoPos[uint(top[t])]) < r;
			if (!dup)
				pick = int(i);
		}
		if (pick < 0)
			break;
		top.insertLast(pick);
	}
	// A line's nano block is not a lab site: the same eco leash the fallback
	// rings keep, and the constructor's own past-the-front test.
	const float leash = ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH);
	// The interior is a candidate on the same terms: scored where a footprint
	// FITS, not at the ask -- asked inside a block it reads the richest lathe
	// of all and fits nowhere, and the widening walk leaves for bare ground.
	AIFloat3 best = interior;
	float bestBP = -1.f;
	float bestStand = -1.f;
	float bestRoom = 0.f;
	float interiorBP = -1.f;
	const int nanoDef = NanoDefOf(mover);
	const int due = NanosDueFor(did, nanoDef);
	// A ground plant on the rim faces OUT: a site whose doorway the block
	// already fills is the walled-in plant the move law would eat again, so
	// the site backs out of the block until its lane is clear (the same
	// step the executor takes), and is refused only when it cannot.
	const bool doorway = !AirPlant(did) && (Catalog::gBuildsList[did].length() > 0);
	const bool plant = doorway;   // an air plant may stand at the back, on the eco nanos (his 10-13)
	const bool reactor = BigEcoDef(did) && (Catalog::gMakeE[did] > 0.f);
	if (reactor)
		ChainFill();
	// the hands that raise it anywhere: without them ground with no turret by it scored nothing
	const float hands = reactor ? GenCrewBP(int(mover.id), did, 0.f) : 0.f;
	int doorRefused = 0;
	AIFloat3 exitDir(0.f, 0.f, 0.f);
	if (Base::Ready()) {
		exitDir = Base::gFwd;
		if (Base::AxisIsRearward()) {
			exitDir.x = -exitDir.x;
			exitDir.z = -exitDir.z;
		}
	}
	// The ask and then steps along the flank: an unplaceable ask went to the C++ square search,
	// which put an advanced lab in the spawn corner past every depth rule (10-13).
	for (int k = 0; (k < 7) && (interiorBP < 0.f) && OnMap(interior); ++k) {
		AIFloat3 ask0 = interior;
		if ((k > 0) && Base::gAxisSet)
			ask0 = interior + Base::gAcross * (NanoRange() * float((k + 1) / 2) * (((k % 2) == 1) ? 1.f : -1.f));
		else if (k > 0)
			break;
		if (!OnMap(ask0))
			continue;
		const double _tF0 = Perf::T0();
		AIFloat3 s0 = ai.FindBuildSiteNear(def, ask0, NanoRange() * 2.f);
		if (_tF0 > 0.0)
			_lsFind += ai.ClockUs() - _tF0;
		if (OnMap(s0))
			s0 = LatticeFit(def, ClearOfSpots(s0, 180.f));
		if (doorway && OnMap(s0))
			s0 = LatticeFit(def, ClearExitLane(s0));
		if (OnMap(s0) && !NearBlockedFor(s0, did) && ReachableBy(mover, s0) && (!plant || LatheDepthOk(did, plant, s0))
			&& (s0.distance2D(Base::gAnchor) <= leash) && !Builder::PastFront(s0)
			&& !(doorway && (ClearExitLane(s0).distance2D(s0) > 1.f))) {
			best = s0;
			bestStand = RingBPAt(s0);
			bestRoom = RoomBPAt(did, nanoDef, due, s0);
			bestBP = (bestStand + bestRoom + hands) / float(1 + RisingNear(s0, NanoRange()));
			if (reactor)
				bestBP = ReactorSiteBP(did, s0, bestBP);
			else if (!plant)
				bestBP *= StreamSurvival(s0);
			interiorBP = bestBP;
		}
	}
	int fwdRefused = 0;
	string why;
	for (uint t = 0; (t < top.length()) && (fits < LATHE_SITE_PROBES); ++t) {
		const uint i = uint(top[t]);
		// The window is the block's width: the nearest legal footprint to
		// a block's centre is on its rim, and the score below still demands
		// lathe on it.
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		// A doorway plant is asked for on the block's FRONT edge, where its
		// lane opens onto clear ground; backed out of the block from
		// anywhere else it leaves the lathe behind.
		AIFloat3 ask = gOwnNanoPos[i];
		if (doorway)
			ask = ask + exitDir * r;
		else if (BigEcoDef(did)) {
			ask = (Military::ForwardFraction(ask - exitDir * r) <= Military::ForwardFraction(ask + exitDir * r))
				? ask - exitDir * r : ask + exitDir * r;   // a generator takes the block's back edge
		}
		const double _tF = Perf::T0();
		AIFloat3 raw = ai.FindBuildSiteNear(def, ask, r * 2.f);
		// The front edge can be a cliff or the map's edge; the block itself
		// is asked next, and the exit lane backs the site out of it.
		bool fromBlock = false;
		if (!OnMap(raw) && doorway) {
			raw = ai.FindBuildSiteNear(def, gOwnNanoPos[i], r * 2.f);
			fromBlock = OnMap(raw);
		}
		if (_tF > 0.0)
			_lsFind += ai.ClockUs() - _tF;
		AIFloat3 s = OnMap(raw) ? LatticeFit(def, ClearOfSpots(raw, 180.f)) : raw;
		if (doorway && OnMap(s))
			s = LatticeFit(def, ClearExitLane(s));
		if (!OnMap(s) || NearBlockedFor(s, did) || !ReachableBy(mover, s)) {
			why += " " + int(gOwnNanoPos[i].x) + "," + int(gOwnNanoPos[i].z)
				+ (OnMap(raw) ? (OnMap(s) ? (NearBlockedFor(s, did) ? ":blocked" : (":unreach@" + int(s.x) + "," + int(s.z) + "/" + mover.GetName() + "/home" + int(Builder::gHomePos.x) + "," + int(Builder::gHomePos.z))) : ":nofit-cell") : (":nofit" + StandingNear(gOwnNanoPos[i], r)));
			continue;
		}
		if ((s.distance2D(Base::gAnchor) > leash) || Builder::PastFront(s)) {
			++fwdRefused;
			continue;
		}
		if (plant && !LatheDepthOk(did, plant, s)) {
			++gLatheDepthRefused;
			continue;
		}
		if (doorway && (ClearExitLane(s).distance2D(s) > 1.f)) {
			++doorRefused;
			continue;
		}
		// The ring's lathe over the frames already rising in it: several groups, one build beside each.
		++fits;
		const double _tR = Perf::T0();
		const float stand = RingBPAt(s);
		float room = RoomBPAt(did, nanoDef, due, s);
		if (_tR > 0.0)
			_lsRoom += ai.ClockUs() - _tR;
		// A GENERATOR'S GROUND IS WORTH ITS LATHE TIMES ITS CHANCE OF STANDING: refused anywhere in front of the turrets'
		// middle, a fusion took ground 2-6 turrets reach of the 21-78 standing (400-1,200 build power, 38-88 s a
		// fusion against 13) and held 5-9 of 16-23 advanced hands off the extractor upgrades (plansync21 s3: 102
		// sites refused for depth by minute 17, metal bank 94-100%). The enemy's reach is the cost of the front.
		float bp = (stand + room + hands) / float(1 + RisingNear(s, r));
		if (reactor)
			bp = ReactorSiteBP(did, s, bp);
		else if (!plant)
			bp *= StreamSurvival(s);
		if (fromBlock)
			why += " " + int(gOwnNanoPos[i].x) + "," + int(gOwnNanoPos[i].z) + ":block-fit@"
				+ int(s.x) + "," + int(s.z) + "/" + int(bp);
		if ((bp > bestBP) || ((bp == bestBP) && (stand > bestStand))) {
			bestBP = bp;
			bestStand = stand;
			bestRoom = room;
			best = s;
		}
	}
	// ...and ground clear of the heaviest chain, to either flank and behind it: every candidate above stands by the
	// turrets the chain already stands by
	if (reactor && (gChM.length() > 0) && Base::gAxisSet) {
		uint big = 0;
		for (uint c = 1; c < gChM.length(); ++c)
			if (gChM[c] > gChM[big])
				big = c;
		AIFloat3 mid(0.f, 0.f, 0.f);
		float clear = Catalog::gBlastR[did];
		int n = 0;
		for (uint a = 0; a < gChP.length(); ++a) {
			if (gChG[a] != int(big))
				continue;
			mid += gChP[a];
			++n;
			if (Catalog::gBlastR[gChD[a]] > clear)
				clear = Catalog::gBlastR[gChD[a]];
		}
		mid = mid * (1.f / float(n));
		float ext = 0.f;
		for (uint a = 0; a < gChP.length(); ++a)
			if ((gChG[a] == int(big)) && (gChP[a].distance2D(mid) > ext))
				ext = gChP[a].distance2D(mid);
		for (int k = 0; k < 3; ++k) {
			const AIFloat3 dir = (k == 0) ? Base::gAcross : ((k == 1) ? Base::gAcross * -1.f : Base::gFwd * -1.f);
			const AIFloat3 ask = mid + dir * (ext + clear);
			if (!OnMap(ask))
				continue;
			AIFloat3 s = ai.FindBuildSiteNear(def, ask, NanoRange());
			if (OnMap(s))
				s = LatticeFit(def, ClearOfSpots(s, 180.f));
			if (!OnMap(s) || NearBlockedFor(s, did) || !ReachableBy(mover, s) || (s.distance2D(Base::gAnchor) > leash)
				|| Builder::PastFront(s))
				continue;
			const float stand = RingBPAt(s);
			const float room = RoomBPAt(did, nanoDef, due, s);
			const float bp = ReactorSiteBP(did, s, (stand + room + hands) / float(1 + RisingNear(s, NanoRange())));
			why += " clear@" + int(s.x) + "," + int(s.z) + "/" + int(bp);
			if (bp > bestBP) {
				bestBP = bp;
				bestStand = stand;
				bestRoom = room;
				best = s;
			}
		}
	}
	if (reactor)
		why += " chains=" + gChM.length() + " joinM=" + int(ChainMAt(did, best)) + " hitP="
			+ formatFloat(1.f - StreamSurvival(best), "", 0, 3) + " worthBP=" + int(bestBP) + " standBP=" + int(bestStand);
	Perf::AddUs("ls.find", _lsFind);
	Perf::AddUs("ls.room", _lsRoom);
	Perf::Add("ls.raw", _tLs);
	AiLog("apex: lathe-site t=" + ai.teamId + " " + def.GetName()
		+ " interior=" + int(interior.x) + "," + int(interior.z)
		+ " bp=" + int(interiorBP)
		+ " to=" + int(best.x) + "," + int(best.z) + " bp=" + int(bestBP)
		+ " stand=" + int(bestStand) + " room=" + int(bestRoom) + " due=" + due
		+ " nano=" + (Catalog::ValidId(nanoDef) ? Catalog::Def(nanoDef).GetName() : "-")
		+ " share=" + int(EcoPowerM() * LineCostCeilOf(did) / (LineCeilSum() + LineCostCeilOf(did)))
		+ " dens=" + formatFloat(LineDensityOf(did), "", 0, 4)
		+ " probed=" + top.length() + " fwdRefused=" + fwdRefused
		+ " doorRefused=" + doorRefused + " depthRefused=" + gLatheDepthRefused + why);
	if ((bestBP < 0.f) && (interiorBP < 0.f))
		NoteNoRoom(did);
	else if (PlotOf(did) is null)
		NoteValuePlot(did, (bestBP >= 0.f) ? bestBP : interiorBP, (mover is null) ? 0.f : Catalog::gBuildPower[int(mover.id)],
				(bestBP >= 0.f) ? best : interior);
	bool cached = false;
	for (uint i = 0; i < gLSDefs.length(); ++i) {
		if (gLSDefs[i] == did) {
			gLSPos[i] = best;
			gLSAt[i] = ai.frame;
			gLSFrom[i] = interior;
			cached = true;
			break;
		}
	}
	if (!cached) {
		gLSDefs.insertLast(did);
		gLSPos.insertLast(best);
		gLSAt.insertLast(ai.frame);
		gLSFrom.insertLast(interior);
	}
	return best;
}

// Rebuilt per FarmSlot call from that call's own kin and claim sets; kept at
// file scope so Begin reuses the buckets instead of allocating a table a call.
Grid::Cells gFarmKinGrid;
Grid::Cells gFarmClaimGrid;
// Cheap generators pack flush (block_map.json) in groups of ClusterN, groups
// an aisle apart: the ask is the anchor of the nearest group with room, and
// the engine's spiral fills the group from it. A fresh group opens only on
// ground none of our structures stand on -- solars and winds asked from one
// point interleave in one spiral -- and a started one is filled until full.
// ...and converters: asked at the farm centre they have no slot once the
// centre fills and the probe ring places them. A converter yard is a block
// of ClusterN an aisle from the next.
bool GroupedDef(int d)
{
	return Catalog::ValidId(d) && !Catalog::gMobile[d] && !BigEcoDef(d)
			&& ((Catalog::gMakeE[d] > 0.f) || (Catalog::gConvCapacity[d] > 0.f))
			&& !Catalog::gNeedGeo[d];
}
array<int> gGroupLast;
AIFloat3 GroupAnchor(int defId, CCircuitUnit@ unit = null)
{
	CCircuitDef@ def = Catalog::Def(defId);
	// A converter yard starts at the densest turret ring, not the farm
	// centre: raised where no turret reaches, each one was one con's work
	// while forty hands stood where the turrets were (apexearth 2026-09-14).
	// ...at the core's REAR EDGE, not its heart: a converter finishes in
	// seconds under any ring, a gantry or a reactor takes minutes, so the
	// ground the thick ring reaches is theirs.
	// ...and the small generators too, starting HALF a reach back, inside it:
	// a full reach put the yard's first slot at the ring's edge, and 67-73% of
	// solars, advanced solars and converters stood out of every turret's reach
	// (apexearth 2026-09-26: eco is to be built within turret range). The
	// reactors keep the ring's heart through LatheSite.
	AIFloat3 origin = gFarmPos;
	{
		const AIFloat3 heart = LatheSiteFor(unit);
		if (OnMap(heart)) {
			origin = heart;
			// gFwd points at the enemy, as the search below and FarmSlot read
			// it; the doorway's flipped exitDir put the yard a nano range forward.
			if (Base::Ready()) {
				const AIFloat3 rear = heart - Base::gFwd * (0.5f * NanoRange());
				if (OnMap(rear))
					origin = rear;
			}
		}
	}
	const float pitch = Lattice::StrideOf(defId);
	const float side = float(Lattice::ClusterSide()) * pitch;
	const float step = side + Lattice::AisleW();
	// A fresh group needs only its own first cell (apexearth 2026-09-16:
	// different types directly beside each other, "you want things to be
	// very tight"); three-quarters of a side held every foreign cluster a
	// block apart.
	const float within = pitch;
	const float cell = step * 0.5f;       // every kin counts to one anchor
	const int cap = Lattice::ClusterN();
	array<AIFloat3> kin;
	KinNear(def, kin);
	gFarmKinGrid.Begin(256.f, 0.f, 0.f,
			float(AiTerrainWidth()), float(AiTerrainHeight()));
	for (uint k = 0; k < kin.length(); ++k)
		gFarmKinGrid.Add(kin[k].x, kin[k].z);
	// Asked-for ground of another def: its request sits at its own anchor
	// until the engine sites it, which is exactly when two defs would race
	// for one clean anchor.
	array<AIFloat3> claimed;
	for (uint qi = 0; qi < Requests::gLive.length(); ++qi) {
		IUnitTask@ qt = Requests::gLive[qi];
		if ((qt is null) || qt.IsDead() || (qt.buildDef is null) || (qt.buildDef is def))
			continue;
		const AIFloat3 qp = qt.GetBuildPos();
		if (OnMap(qp))
			claimed.insertLast(qp);
	}
	gFarmClaimGrid.Begin(256.f, 0.f, 0.f,
			float(AiTerrainWidth()), float(AiTerrainHeight()));
	for (uint gq = 0; gq < claimed.length(); ++gq)
		gFarmClaimGrid.Add(claimed[gq].x, claimed[gq].z);
	// Never forward of the farm; nearest anchor first, a shallower one on ties.
	const int span = int(Base::HALF_SPAN / step);
	int bi = 0, bj = 0, bn = 0;
	float bestD = -1.f;
	for (int j = 0; j <= span; ++j) {
		for (int i = -span; i <= span; ++i) {
			const AIFloat3 a = origin + Base::gAcross * (float(i) * step)
					- Base::gFwd * (float(j) * step);
			if (!OnMap(a))
				continue;
			const float d = float(i * i + j * j) + float(j) * 0.01f;
			if ((bestD >= 0.f) && (d >= bestD))
				continue;
			int n = 0;
			gFarmKinGrid.Query(a.x, a.z, cell);
			for (uint q = 0; q < gFarmKinGrid.hit.length(); ++q) {
				if (kin[uint(gFarmKinGrid.hit[q])].distance2D(a) < cell)
					++n;
			}
			if (n >= cap)
				continue;
			if (n == 0) {
				if (LayoutForeignGap(defId, a, within) >= 0.f)
					continue;
				bool asked = false;
				gFarmClaimGrid.Query(a.x, a.z, within);
				for (uint q = 0; (q < gFarmClaimGrid.hit.length()) && !asked; ++q)
					asked = claimed[uint(gFarmClaimGrid.hit[q])].distance2D(a) < within;
				if (asked)
					continue;
			}
			bestD = d;
			bi = i;
			bj = j;
			bn = n;
		}
	}
	if (bestD < 0.f)
		return origin;
	if (uint(defId) >= gGroupLast.length())
		gGroupLast.resize(uint(defId) + 1);
	const int key = (bi + 100) * 1000 + bj + 1;
	if (gGroupLast[defId] != key) {
		gGroupLast[defId] = key;
		AiLog("apex: group t=" + ai.teamId + " " + def.GetName()
			+ " anchor=" + bi + "," + bj + " n=" + bn + " kin=" + kin.length()
			+ " step=" + int(step));
	}
	return origin + Base::gAcross * (float(bi) * step)
			- Base::gFwd * (float(bj) * step);
}

// Where the big eco is asked for -- the safest ground we have. How much a
// standing building sits on it, 1 at the anchor falling to 0 at `r`.
float BigEcoGroundAt(const AIFloat3& in pos, float r)
{
	if (!gFarmSet || (r <= 1.f))
		return 0.f;
	AIFloat3 anchor = gFarmPos;
	if (Base::gAxisSet) {
		const AIFloat3 back = gFarmPos - Base::gFwd * 400.f;
		if (OnMap(back))
			anchor = back;
	}
	const float f = 1.f - pos.distance2D(anchor) / r;
	return (f > 0.f) ? f : 0.f;
}

AIFloat3 FarmSlot(int defId, CCircuitUnit@ unit = null)
{
	CCircuitDef@ def = Catalog::Def(defId);
	if (def is null)
		return gFarmPos;
	if (GroupedDef(defId) && Base::gAxisSet)
		return GroupAnchor(defId, unit);
	// The ask is the farm centre, big energy a step further back (BARb's
	// energyBase2); the engine's spiral and the stock block map choose the
	// square. The lattice scan that stood here is in git (4fca2ee0's tree).
	if (BigEcoDef(defId) && Base::gAxisSet) {
		AIFloat3 back = gFarmPos - Base::gFwd * 400.f;
		// A BIG BUILD GRAVITATES TO THE LATHE (apexearth 2026-09-14: "prefer
		// to build our really large buildings as close as we can to our nano
		// turrets. This is often the difference between whether or not we
		// make it at double speed") -- scored where its footprint FITS, as
		// the gantry is: asked at a ring's heart it fit nowhere there and
		// the engine's search carried it 1,200 elmo to bare ground.
		CCircuitDef@ mover = (unit !is null) ? Catalog::Def(int(unit.circuitDef.id)) : null;
		if (mover !is null) {
			const AIFloat3 site = LatheSite(def, mover, OnMap(back) ? back : gFarmPos);
			if (OnMap(site))
				return site;
		}
		if (OnMap(back))
			return back;
	}
	return gFarmPos;
}

bool BaseCentroid(AIFloat3& out c, float& out extent)
{
	PfRebuild();
	float wsum = 0.f;
	float cx = 0.f, cz = 0.f;
	for (uint i = 0; i < gPfPos.length(); ++i) {
		cx += gPfPos[i].x * gPfWorth[i];
		cz += gPfPos[i].z * gPfWorth[i];
		wsum += gPfWorth[i];
	}
	if (wsum <= 1.f)
		return false;
	c = AIFloat3(cx / wsum, 0.f, cz / wsum);
	if (!OnMap(c))
		return false;
	// How far the base actually reaches, so the closure ring sits just outside
	// it instead of at some radius nobody chose.
	extent = 0.f;
	for (uint i = 0; i < gPfPos.length(); ++i) {
		const float dd = c.distance2D(gPfPos[i]);
		if (dd > extent)
			extent = dd;
	}
	return true;
}

// A SHIELD ARC facing the enemy, wrapping past both flanks.
//
// Posts sit one denied radius outside the base edge, so they meet an attacker
// before it reaches anything, and they are spaced by what each one actually
// denies so the arc has no holes. The arc runs +/-110 degrees off the enemy
// bearing: the enemy half plus both sides ("ensure our sides are also
// covered"), and deliberately not the full circle -- the rear is where towers
// were landing uselessly.
const float SHIELD_ARC = 1.92f;   // 110 degrees in radians

bool ShieldArcSpots(array<AIFloat3>& out pts, float denyR)
{
	pts.resize(0);
	if (denyR < 1.f)
		return false;
	AIFloat3 c;
	float extent = 0.f;
	if (!BaseCentroid(c, extent))
		return false;
	const AIFloat3 foe = aiEnemyMgr.GetEnemyPos();
	if (!OnMap(foe))
		return false;
	AIFloat3 dir = foe - c;
	if (dir.SqLength2D() < NEAR_ZERO)
		return false;
	dir.SafeNormalize2D();
	const float baseAng = atan2(dir.z, dir.x);
	const float ringR = extent + denyR;
	const float arcLen = 2.f * SHIELD_ARC * ringR;
	int n = int(arcLen / (2.f * denyR));
	if (n < 3) n = 3;
	if (n > 12) n = 12;   // a bound on WORK, not on how much defence we may own
	for (int k = 0; k <= n; ++k) {
		const float t = (float(k) / float(n)) * 2.f - 1.f;   // -1..+1
		const float ang = baseAng + t * SHIELD_ARC;
		const AIFloat3 p = c + AIFloat3(cos(ang), 0.f, sin(ang)) * ringR;
		if (OnMap(p))
			pts.insertLast(p);
	}
	return pts.length() > 0;
}

// CAN A BUILDER ACTUALLY GET THERE?
//
// The plant site was chosen on geometry alone -- a lateral offset off the base
// axis -- and nothing asked whether a constructor could reach it. On a map cut
// by terrain that offset lands across a cliff or a channel, and the engine
// then rejects the build order the instant it is issued: the con stands still,
// goes idle, is re-Executed, and idles again about FOURTEEN TIMES A SECOND
// until the task burns its retries and aborts. Measured: 584 aborted advanced
// labs in 14 minutes with the con parked 537 elmos away and the site never
// moving, while cheap builds at the farm went up fine.
//
// ai.CanDefReach is the engine's own answer, so ask it before handing a site
// out rather than discovering it one rejected order at a time.
// ...the builder's question, not the walker's: a con stands within its
// build range of the site, it never stands ON it.
bool ReachableBy(CCircuitDef@ mover, const AIFloat3& in to)
{
	if (!OnMap(to))
		return false;
	if ((mover is null) || !Builder::gHomeSet)
		return true;
	const float r = Catalog::gBuildDist[int(mover.id)];
	return ai.CanDefReachAt(mover, Builder::gHomePos, to, (r > 64.f) ? r : 64.f);
}

// A LAB WHOSE CONS UPGRADE STANDS BY THE EXTRACTORS (apexearth 2026-09-30: an
// advanced lab in the map corner, far from every extractor -- each con it made
// walked the map before it was any use). The middle of the extractors we hold,
// drawn back toward the base anchor until it is no further forward than it.
bool UpgradeAnchor(CCircuitDef@ mover, AIFloat3 &out at)
{
	if (!Base::gAnchorSet)
		return false;
	float sx = 0.f, sz = 0.f;
	int n = 0;
	for (uint i = 0; i < gLSpot.length(); ++i) {
		if (gLExtract[i] > 0.f) {
			sx += gLPos[i].x;
			sz += gLPos[i].z;
			++n;
		}
	}
	if (n < 2)
		return false;
	AIFloat3 p(sx / float(n), 0.f, sz / float(n));
	const float ffA = Military::ForwardFraction(Base::gAnchor);
	for (int k = 0; (k < 8) && (Military::ForwardFraction(p) > ffA); ++k)
		p = p + (Base::gAnchor - p) * 0.25f;
	if (!OnMap(p) || !ReachableBy(mover, p))
		return false;
	at = p;
	return true;
}

int gUoOn = -1;
bool UnlockOnceOn()
{
	if (gUoOn < 0)
		gUoOn = (ai.GetTunable("apex_unlock_once", TUNE_UNLOCK_ONCE) > 0.f) ? 1 : 0;
	return gUoOn > 0;
}

// A plant of ours (gFacUnits holds finished ones) whose units can upgrade extractors.
bool UpgradeHandPlantStanding()
{
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && MakesUpgradeHands(int(f.circuitDef.id)))
			return true;
	}
	return false;
}

bool MakesUpgradeHands(int plant)
{
	const array<int>@ b = Catalog::gBuildsList[plant];
	for (uint q = 0; q < b.length(); ++q) {
		if (Catalog::gMobile[b[q]] && Catalog::gBuilder[b[q]] && ReachesCeiling(b[q]))
			return true;
	}
	return false;
}

AIFloat3 InteriorSite(const AIFloat3& in fallback, CCircuitDef@ mover)
{
	// The first factory rises where the builder stands -- the flank plan is
	// for a base that exists (watched: a long opening walk to lab #1).
	// ...but a lab rebuilt after ours died is not the opening: it went up where a con stood,
	// 2,800 out along the map edge (his 10-13)
	if ((Factory::gFactoryCount == 0) && !Base::gAnchorFinal)
		return fallback;
	if (gFarmSet && Base::gAxisSet) {
		// TAKE THE SAFER FLANK, DO NOT ALTERNATE BLINDLY. gFwd is snapped to a
		// cardinal, so on a map where the enemy sits diagonally gAcross carries
		// a real component TOWARD them -- and a ~700 elmo sideways offset then
		// puts the lab closer to the enemy than the base it is supposed to sit
		// behind (measured: lab at fwd=0.41 while the asker stood at 0.06, and
		// again at -0.07 against an anchor at -0.25). Both flanks are scored on
		// the true enemy bearing and the more rearward one wins; ties still
		// alternate, so a second lab does not stack on the first.
		// A PROPOSER MUST BE PURE. This flipped the flank on every READ, so each
		// time the tech want was priced it asked for the opposite side of the
		// base -- different ground, so CoverFor missed, JoinFor was out of reach
		// (the flanks are ~700 apart) and Take created ANOTHER task. Measured on
		// one player: new=1967 join=6, 517 aborted advanced-lab tasks and zero
		// built, with the assigned constructor turned around every few seconds
		// (builderToSite 502 -> 356 -> 512 -> 325, never converging). The stable
		// FarmSlot positions built fine throughout.
		//
		// The flank still alternates per PLANT -- it just reads the count we
		// already own instead of mutating on every price check.
		const float side = ((Factory::gFactoryCount % 2) == 0) ? 1.f : -1.f;
		// beside the middle of the base (his 10-13: no factories at the back of the base; the
		// flank keeps them off the attack path)
		const AIFloat3 lat = Base::gAcross * (FarmRowW() * 0.5f + 300.f);
		AIFloat3 mid = Base::gAnchor, cen;
		if (LatheCentroid(cen))   // an out param is written back even on false
			mid = cen;
		AIFloat3 pA = mid + lat * side;
		AIFloat3 pB = mid - lat * side;
		const bool okA = OnMap(pA) && ReachableBy(mover, pA);
		const bool okB = OnMap(pB) && ReachableBy(mover, pB);
		if (okA && okB) {
			// the flank away from where their army has been coming in (apex_plant_lee; his 11-09: "We build our T2
			// lab in the path that the enemy attacks us in"), when it has come; else the rearward one by their bearing
			AIFloat3 ap;
			// a clear margin only: the point drifts every 5 s and a flank that flips between price checks never gets built
			if ((ai.GetTunable("apex_plant_lee", TUNE_PLANT_LEE) > 0.f) && Military::ApproachPoint(ap)) {
				const float dA = pA.distance2D(ap), dB = pB.distance2D(ap);
				if (abs(dA - dB) > 300.f)
					return (dB > dA) ? pB : pA;
			}
			return (Military::ForwardFraction(pB) < Military::ForwardFraction(pA))
					? pB : pA;
		}
		if (okA)
			return pA;
		if (okB)
			return pB;
	}
	if (gFarmSet)
		return gFarmPos;
	// NO FARM YET, AND THE FALLBACK IS THE ASKER'S OWN FEET -- so a con that
	// walked forward to claim a mex put the T2 lab up on the front line
	// (apexearth, watched: "we just started T2 lab in a dangerous area...
	// off to the side is a smarter location than in the direct path the enemy
	// would take to attack us"). Off the attack axis, beside the anchor, is
	// that location, and it is the same flank shape the farm branch uses.
	if (Base::gAnchorSet && Base::gAxisSet) {
		const float side2 = ((Factory::gFactoryCount % 2) == 0) ? 1.f : -1.f;
		AIFloat3 a = Base::gAnchor
				+ Base::gAcross * (side2 * (FarmRowW() * 0.5f + 300.f));
		if (OnMap(a) && ReachableBy(mover, a))
			return a;
		a = Base::gAnchor - Base::gAcross * (side2 * (FarmRowW() * 0.5f + 300.f));
		if (OnMap(a) && ReachableBy(mover, a))
			return a;
	}
	if (Base::gAnchorSet && OnMap(Base::gAnchor))
		return Base::gAnchor;
	return fallback;
}

// KEEP LOOKING (apexearth, watching a 2v2: a player at 1,400 metal/s held
// the same failing gantry site for minutes -- "he should keep looking and
// trying. I actually see a ton of available spots right near home").
// InteriorSite is a pure function of the farm and axis, so when its answer
// cannot fit the footprint the C++ search fails at the same anchor forever.
// Probe the chosen spot with the engine's own site search; when it cannot
// deliver, walk rings outward around the base -- further out is allowed,
// unreachable ground is not, and the most rearward candidate on a ring wins.
array<int> gProbeDefs;
array<AIFloat3> gProbePos;
array<int> gProbeAt;
array<AIFloat3> gProbeFrom;   // a cached answer is for ITS ask, not the def

// EVERY REFUSED SLOT, NOT JUST THE LAST ONE.
//
// CCircuitAI::NoteBuildBlocked keeps ONE position, overwritten by each refusal,
// so a base with two bad slots ping-pongs between them: marking B forgets A,
// the next election picks A, marking A forgets B. Measured on SI 8v8 -- after
// the energy path started honouring the mark at all, team 4 went from 21 of 21
// advanced fusions lost to 8 of 64, while team 2 still lost 21 of 22, now
// across exactly TWO positions instead of one.
//
// The mark is polled and accumulated here instead. This is the same mechanism
// with a memory, not a new policy: the C++ side still decides what is refused,
// and script only stops forgetting. Entries expire so ground that becomes
// reachable (a wreck cleared, a lane opened) is not banned for the game.
const float BLOCK_NEAR = 250.f;    // matches the C++ mark's own granularity
const int   BLOCK_TTL  = 3 * MINUTE;
const uint  BLOCK_MAX  = 48;   // a cliff map bans many spots at once
array<AIFloat3> gBlockPos;
array<int> gBlockAt;
// The def each mark was about (-1: unknown). A wind with no free ring slot
// marked the nano block; a gantry probe read the mark and refused the block.
array<int> gBlockDef;

int gBlockPolledAt = -1;
void BlockPoll()
{
	// Once a frame: every NearBlocked in a candidate loop polled the engine.
	if (gBlockPolledAt == ai.frame)
		return;
	gBlockPolledAt = ai.frame;
	AIFloat3 b(-1.f, 0.f, -1.f);
	int def = -1;
	for (int n = 0; (n < 16) && ai.PopBlockedBuild(b, def); ++n) {
		if (OnMap(b))
			BlockAdd(b, def);
	}
}

// WHERE OUR CONSTRUCTORS DIED, for the mark's life: the risk model reads
// only enemies it can see, and a spot a con just died on priced as safe as
// home while the next con walked the same road.
array<AIFloat3> gConDeathPos;
array<int> gConDeathAt;
void NoteConDeath(const AIFloat3& in at)
{
	gConDeathPos.insertLast(at);
	gConDeathAt.insertLast(ai.frame);
	while (gConDeathPos.length() > BLOCK_MAX) {
		gConDeathPos.removeAt(0);
		gConDeathAt.removeAt(0);
	}
}
bool NearConDeath(const AIFloat3& in p)
{
	if (!OnMap(p))
		return false;
	for (uint i = 0; i < gConDeathPos.length(); ) {
		if (ai.frame - gConDeathAt[i] > BLOCK_TTL) {
			gConDeathPos.removeAt(i);
			gConDeathAt.removeAt(i);
			continue;
		}
		if (gConDeathPos[i].distance2D(p) < BLOCK_NEAR)
			return true;
		++i;
	}
	return false;
}

// WHERE OUR TOWERS DIED, and how strong they were: a gun that died on this
// ground was outgunned there, and the same gun again is the same death
// (the commander rebuilt a light tower on one point 22 times under fire).
array<AIFloat3> gGravePos;
array<int> gGraveAt;
array<float> gGraveCost;
array<int> gGraveBy;
void NoteTowerGrave(const AIFloat3& in at, float costM, int byDef)
{
	gGravePos.insertLast(at);
	gGraveAt.insertLast(ai.frame);
	gGraveCost.insertLast(costM);
	gGraveBy.insertLast(byDef);
	while (gGravePos.length() > BLOCK_MAX) {
		gGravePos.removeAt(0);
		gGraveAt.removeAt(0);
		gGraveCost.removeAt(0);
		gGraveBy.removeAt(0);
	}
}
// A gun no stronger than one that died within reach of p in the mark's life.
bool TowerGraveNear(const AIFloat3& in p, float costM)
{
	if (!OnMap(p))
		return false;
	for (uint i = 0; i < gGravePos.length(); ) {
		if (ai.frame - gGraveAt[i] > BLOCK_TTL) {
			gGravePos.removeAt(i);
			gGraveAt.removeAt(i);
			gGraveCost.removeAt(i);
			gGraveBy.removeAt(i);
			continue;
		}
		if ((gGravePos[i].distance2D(p) < BLOCK_NEAR) && (costM <= gGraveCost[i]))
			return true;
		++i;
	}
	return false;
}

void BlockAdd(const AIFloat3& in b, int def)
{
	for (uint i = 0; i < gBlockPos.length(); ++i) {
		if ((gBlockPos[i].distance2D(b) < BLOCK_NEAR) && (gBlockDef[i] == def)) {
			gBlockAt[i] = ai.frame;   // still being refused; keep it alive
			return;
		}
	}
	gBlockPos.insertLast(b);
	gBlockAt.insertLast(ai.frame);
	gBlockDef.insertLast(def);
	while (gBlockPos.length() > BLOCK_MAX) {
		gBlockPos.removeAt(0);
		gBlockAt.removeAt(0);
		gBlockDef.removeAt(0);
	}
}

// A site the script itself found unreachable (the stuck watch: a builder
// that never closed on it) joins the same memory, or it is re-elected the
// moment the task is freed.
void BlockNote(const AIFloat3& in b)
{
	if (OnMap(b))
		BlockAdd(b, -1);
}

bool NearBlocked(const AIFloat3& in p)
{
	return NearBlockedFor(p, -1);
}

// Marks no building type owns: a walk or reclaim that could not get there, or
// the stuck watch. A footprint refused at a slot says nothing about whether a
// bot can walk there and eat a wreck.
bool NearPathBlocked(const AIFloat3& in p)
{
	if (!OnMap(p))
		return false;
	BlockPoll();
	for (uint i = 0; i < gBlockPos.length(); ++i) {
		if ((gBlockDef[i] < 0) && (ai.frame - gBlockAt[i] <= BLOCK_TTL)
			&& (gBlockPos[i].distance2D(p) < BLOCK_NEAR))
			return true;
	}
	return false;
}

// Marks for THIS def, and marks with no def: another def's refusal says
// nothing about this footprint. def < 0 reads every mark. Under
// apex_live_not_ban a smaller footprint's refusal counts too.
bool NearBlockedFor(const AIFloat3& in p, int def)
{
	if (!OnMap(p))
		return false;
	BlockPoll();
	const bool lnb = LiveNotBan();
	bool spared = false;
	for (uint i = 0; i < gBlockPos.length(); ) {
		if (ai.frame - gBlockAt[i] > BLOCK_TTL) {
			gBlockPos.removeAt(i);
			gBlockAt.removeAt(i);
			gBlockDef.removeAt(i);
			continue;
		}
		if (gBlockPos[i].distance2D(p) < BLOCK_NEAR) {
			if ((def < 0) || (gBlockDef[i] < 0) || (gBlockDef[i] == def)
				|| (lnb && MarkBlocks(gBlockDef[i], def))) {
				if (gBlockDef[i] < 0)
					++gLnbRefPath;
				else
					++gLnbRefDef;
				return true;
			}
			spared = true;
		}
		++i;
	}
	if (spared)
		++gLnbSpared;
	return false;
}

AIFloat3 ProbedSite(CCircuitDef@ def, CCircuitDef@ mover, const AIFloat3& in primary)
{
	if ((def is null) || !OnMap(primary))
		return primary;
	// C++ refusals mark the ground (site-search failure, and OnTravelEnd's
	// reach-safe veto -- the loop where a deterministic site was re-elected
	// and aborted forever). A candidate near the mark is skipped, and a
	// cached answer that has since been marked is re-probed, not served.
	BlockPoll();
	const int did = int(def.id);
	for (uint i = 0; i < gProbeDefs.length(); ++i) {
		if ((gProbeDefs[i] == did) && (ai.frame - gProbeAt[i] < 30 * SECOND)
			&& (gProbeFrom[i].distance2D(primary) < Lattice::FootPitch(did))) {
			if (NearBlockedFor(gProbePos[i], did))
				break;
			return gProbePos[i];
		}
	}
	const float seek = 600.f;
	AIFloat3 found = primary;
	bool ok = false;
	{
		const AIFloat3 s = ai.FindBuildSiteNear(def, primary, seek);
		if (OnMap(s) && (s.distance2D(primary) <= seek)
			&& !NearBlockedFor(s, did)) {
			found = s;
			ok = true;
		}
	}
	if (!ok) {
		const AIFloat3 c = gFarmSet ? gFarmPos
				: (Base::gAnchorSet ? Base::gAnchor : primary);
		float ring = 700.f;
		// A fallback site is still THIS want's site. The rings stay inside the
		// eco leash of the base, and a gun stays in reach of what it was
		// placed to cover: a 5,600 ring put the commander's first LLT in the
		// far corner, 5,000 elmo from the lab it covered, and he walked there.
		const float leash = ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH);
		// ...and what it SERVES stays in reach of the primary: a gun's range,
		// a jammer's or a shield's dome, a radar's sweep. Unbounded, a line
		// jammer fell to the base ring 3,400 elmos from the line and the
		// next one stood beside it.
		float reachR = Catalog::gMaxRange[did];
		if (Catalog::gJamR[did] > reachR) reachR = Catalog::gJamR[did];
		if (Catalog::gShieldR[did] > reachR) reachR = Catalog::gShieldR[did];
		if (Catalog::gRadarR[did] > reachR) reachR = Catalog::gRadarR[did];
		// A big frame takes the ring candidate the most lathe reaches, the
		// most rearward one only when none has any.
		const bool lathed = NanoSinkWorthy(did);
		for (uint r = 0; !ok && (r < 4) && (ring <= leash); ++r) {
			float bestFwd = 1e9f;
			float bestLathe = 0.f;
			for (int b = 0; b < 8; ++b) {
				const float ang = float(b) * 0.7853981f;
				const AIFloat3 cand = c
						+ AIFloat3(cos(ang), 0.f, sin(ang)) * ring;
				if (!OnMap(cand) || !ReachableBy(mover, cand))
					continue;
				const AIFloat3 s2 = ai.FindBuildSiteNear(def, cand, seek);
				if (!OnMap(s2) || (s2.distance2D(cand) > seek))
					continue;
				if (NearBlockedFor(s2, did))
					continue;
				if ((reachR > 0.f) && (s2.distance2D(primary) > reachR))
					continue;
				const float fwd = Military::ForwardFraction(s2);
				const float lathe = lathed ? RingBPAt(s2) : 0.f;
				if ((lathe > bestLathe)
					|| ((lathe == bestLathe) && (fwd < bestFwd))) {
					bestLathe = lathe;
					bestFwd = fwd;
					found = s2;
					ok = true;
				}
			}
			if (ok)
				AiLog("apex: site-widen t=" + ai.teamId + " " + def.GetName()
					+ " from=" + int(primary.x) + "," + int(primary.z)
					+ " to=" + int(found.x) + "," + int(found.z)
					+ " ring=" + int(ring));
			ring *= 2.f;
		}
	}
	// Cache even a failed probe: re-running the same arithmetic every
	// election is the loop this exists to break.
	bool cached = false;
	for (uint i = 0; i < gProbeDefs.length(); ++i) {
		if (gProbeDefs[i] == did) {
			gProbePos[i] = found;
			gProbeAt[i] = ai.frame;
			gProbeFrom[i] = primary;
			cached = true;
			break;
		}
	}
	if (!cached) {
		gProbeDefs.insertLast(did);
		gProbePos.insertLast(found);
		gProbeAt.insertLast(ai.frame);
		gProbeFrom.insertLast(primary);
	}
	return found;
}

AIFloat3 EcoSiteFor(CCircuitUnit@ unit)
{
	// The farm latches only once the anchor is final: before the lab the
	// anchor tracks the centroid of what stands (Base::Frame).
	if (!gFarmSet && Base::gAnchorSet && Base::gAxisSet && Base::gAnchorFinal) {
		// Within nano reach of the anchor: the block must serve the lab AND
		// the eco builds beside it (apexearth: nanos "not even within range
		// of the T1 lab they would support").
		float back = ai.GetTunable("apex_farm_back", TUNE_FARM_BACK);
		if (back > NanoRange() * 0.8f)
			back = NanoRange() * 0.8f;
		AIFloat3 spot = Base::gAnchor - Base::gFwd * back;
		// The rear of the axis can be past a cliff (Supreme Isthmus corner
		// seat: farm at 11197,558, every converter and radar asked there
		// died unreachable, 91% of the energy wasted). Walk the farm back
		// toward the anchor until the asker can reach it.
		CCircuitDef@ mover = (unit !is null) ? Catalog::Def(int(unit.circuitDef.id)) : null;
		if ((mover !is null) && !Catalog::gFlyer[int(mover.id)]) {
			for (int step = 0; (step < 4) && (!OnMap(spot) || !ReachableBy(mover, spot)); ++step) {
				back *= 0.5f;
				spot = Base::gAnchor - Base::gFwd * back;
			}
		}
		if (OnMap(spot)) {
			gFarmPos = spot;
			gFarmSet = true;
			AiLog("apex: nano farm planned at "
				+ formatFloat(spot.x, "", 0, 0) + "," + formatFloat(spot.z, "", 0, 0)
				+ " (rear of base axis, r=" + formatFloat(NanoRange(), "", 0, 0) + ")");
		}
	}
	if (gFarmSet)
		return gFarmPos;
	if (Base::gAnchorSet && Base::gAxisSet) {
		float back = ai.GetTunable("apex_farm_back", TUNE_FARM_BACK);
		if (back > NanoRange() * 0.8f)
			back = NanoRange() * 0.8f;
		const AIFloat3 spot = Base::gAnchor - Base::gFwd * back;
		if (OnMap(spot))
			return spot;
	}
	return unit.GetPos(ai.frame);
}

// Nano turrets: standing build power, priced by the BP gap it fills. A nano
// is an immobile lathe with no build options; its drain is its workertime
// at the game's metal-per-workertime rate (7 m/s per 80 WT, the T1 con's
// measured pull).
// Unabsorbed line spend across working factories: each nano near a line
// absorbs ~17.5 m/s; a hot line justifies a RING, not one turret.
// A line's fair share of the production appetite scales with what it can
// BUILD: the T2 lab making 700-metal units earns a bigger nano ring than a
// pawn line (apexearth: "need more nano turrets near our T2 lab").
float LineCostCeilOf(int d)
{
	float ceil = 100.f;
	const array<int>@ pr = Catalog::BuildsOf(d);
	for (uint q = 0; q < pr.length(); ++q) {
		if (Catalog::gMobile[pr[q]] && (Catalog::gCostM[pr[q]] > ceil))
			ceil = Catalog::gCostM[pr[q]];
	}
	return ceil;
}

float LineCostCeil(CCircuitUnit@ f)
{
	return LineCostCeilOf(int(f.circuitDef.id));
}

// Metal per buildtime-unit of the line's flagship product: converts BP
// serving this line into the m/s it can actually absorb. The flat 7/80
// average read a gantry nano at 17.5 m/s when a Vanguard line runs it at
// 7.3 -- so the supply ledger said "served" at half the ring the line
// needed, which is the arithmetic behind their 35-nano gantry vs our 6.
float LineDensityOf(int d)
{
	float dens = 7.f / 80.f;
	float best = 0.f;
	const array<int>@ pr = Catalog::BuildsOf(d);
	for (uint q = 0; q < pr.length(); ++q) {
		if (!Catalog::gMobile[pr[q]] || (Catalog::gCostM[pr[q]] <= best))
			continue;
		best = Catalog::gCostM[pr[q]];
		if (Catalog::gBuildTime[pr[q]] > 1.f)
			dens = Catalog::gCostM[pr[q]] / Catalog::gBuildTime[pr[q]];
	}
	return dens;
}

// ...and its energy per buildtime-unit, from the same flagship.
float LineEDensity(CCircuitUnit@ f)
{
	if ((f is null) || (f.circuitDef is null))
		return 0.f;
	float dens = 0.f;
	float best = 0.f;
	const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
	for (uint q = 0; q < pr.length(); ++q) {
		if (!Catalog::gMobile[pr[q]] || (Catalog::gCostM[pr[q]] <= best))
			continue;
		best = Catalog::gCostM[pr[q]];
		if (Catalog::gBuildTime[pr[q]] > 1.f)
			dens = Catalog::gCostE[pr[q]] / Catalog::gBuildTime[pr[q]];
	}
	return dens;
}

float LineDensity(CCircuitUnit@ f)
{
	if ((f is null) || (f.circuitDef is null))
		return 7.f / 80.f;
	return LineDensityOf(int(f.circuitDef.id));
}

// What the lathe standing at this line actually eats [m/s]: its own arm plus
// the nano ring, at the line's product density.
float LineEat(CCircuitUnit@ f, const AIFloat3& in fp)
{
	return (Catalog::gBuildPower[int(f.circuitDef.id)] + RingBPAt(fp))
			* LineDensity(f);
}

// IS THIS LINE WORKING? CountQueued lags sends by a whole order window and
// reads zero for work that is really on the line (facqueue.as), so the sent
// ledger answers too.
bool LineWorking(CCircuitUnit@ f)
{
	if (f is null)
		return false;
	if (f.CountQueued(null) > 0)
		return true;
	const int line = Brain::FQIndex(f.id);
	return (line >= 0) && (Brain::PendCount(line, null) > 0);
}

// THE WORST-SERVED WORKING LINE, and how short of hands it is. A nano bought
// to serve a factory has to STAND at that factory, so the position comes back
// with the number.
//
// A LINE IS PRICED IN THE SAME CURRENCY AS A BUILD SITE: what the economy can
// feed it, less the lathe already standing on it. It used to be priced on the
// ARMY SHORTFALL rate alone, which sits near zero whenever the army is near
// target -- measured 0.6-2.5 m/s against a build site's 26 m/s, so six of nine
// turrets in a game walked past a queued, nano-less lab to a fusion frame
// (apexearth: "we rarely make them around factories that are building units").
// The queue is the demand signal -- the market already decided those units are
// worth buying; free flow is the ceiling, so lathe is never bought idle.
// One line's unserved spend: its share of the free flow, floored by the
// per-line appetite, less the lathe already standing on it. Zero for a line
// that is not working. The nano batch splits by this, so the gantry with a
// queue takes the turrets and an idle plant takes none.
// ...AND THE WORK MUST BE ARMY. A line whose queue is constructors is not
// spending the flow the nano want prices: a con is a starter, and a turret
// at a con lab only makes cons faster (the eco seat: `line=1003` of nano
// demand at its T2 lab churning constructors, `sink=194` at the reactor
// field where the metal went; 42 turrets against 118 cons). apexearth
// 2026-09-14, on nanos following the spend: "ok on both".
bool LineWorkingArmy(CCircuitUnit@ f)
{
	if (f is null)
		return false;
	// A gantry is a line whether or not it has a queue: without its ring a T3
	// unit takes so long that none is ever bought, so it never earns one.
	if (PlantTier(int(f.circuitDef.id)) >= 3)
		return true;
	if (!LineWorking(f))
		return false;
	const int line = Brain::FQIndex(f.id);
	const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
	for (uint q = 0; q < pr.length(); ++q) {
		const int d = pr[q];
		if (!Catalog::gMobile[d] || Catalog::gBuilder[d])
			continue;
		CCircuitDef@ cd = Catalog::Def(d);
		if (cd is null)
			continue;
		if (f.CountQueued(cd) > 0)
			return true;
		if ((line >= 0) && (Brain::PendCount(line, cd) > 0))
			return true;
	}
	return false;
}

int gLineArmyGapN = 0;
float LineUnserved(CCircuitUnit@ f, float feed, float spendFloor, float sumCeil)
{
	if ((f is null) || !LineWorkingArmy(f))
		return 0.f;
	float share = (sumCeil > 1.f)
			? (feed * LineCostCeil(f) / sumCeil)
			: feed;
	// The appetite floor stays under the free-flow ceiling, or a line reads
	// unserved on an empty bank and buys lathe nothing can feed.
	const float floorCapped = (spendFloor < feed) ? spendFloor : feed;
	if (floorCapped > share)
		share = floorCapped;
	// THE ARMY'S BUDGET SHORTFALL IS UNSERVED TOO (his 10-14 1v1: 171 m/s, the army 8-12k under its own
	// target, 5 nanos all game and none at the T2 labs). Free flow alone read 0 while the eco spent
	// every metal first, so the lines looked served at any throughput.
	if ((ai.GetTunable("apex_line_army_gap", TUNE_LINE_ARMY_GAP) > 0.f) && (Brain::gSpentTotal > 1.f)) {
		float gap = (Brain::TargetShare(Brain::ARMY) - Brain::ShareOf(Brain::ARMY)) * Eco::MInc();
		if (gap > 0.f) {
			gap = (sumCeil > 1.f) ? (gap * LineCostCeil(f) / sumCeil) : gap;
			if (gap > share) {
				share = gap;
				++gLineArmyGapN;
			}
		}
	}
	const AIFloat3 fp = f.GetPos(ai.frame);
	if (!OnMap(fp))
		return 0.f;
	// THE LATHE ALREADY STANDING IS NOT SUBTRACTED. It is busy on a working
	// line, so its eating is already inside the pull that FreeMetalFlow
	// nets off: taking it off again capped a line's lathe at the unspent
	// flow's share however much overflowed. The eco seat's gantries read
	// line=0 with 592 s queued, a full bank and 270 m/s of waste while 77
	// turrets stood idle elsewhere. The flow itself is the stop: each
	// turret bought here pulls, and the free flow falls by what it eats.
	return share;
}

float LineCeilSum()
{
	float sumCeil = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		if ((Factory::gFacUnits[fi] !is null) && LineWorkingArmy(Factory::gFacUnits[fi]))
			sumCeil += LineCostCeil(Factory::gFacUnits[fi]);
	}
	return sumCeil;
}

// What the lines BELOW a line's tier are eating: metal a higher line's
// lathe would take from them. With the T1 lab eating the whole flow on
// pawns, the T2 lab read "no free metal" and got no turrets, and the T1
// pawns died to their T2 (his watch). The free flow is what the
// higher line's turrets shift, not what they wait for.
// ...LATHE THIS LINE ALREADY REACHES IS NOT FLOW IT HAS YET TO TAKE. A
// turret in reach of a lab and of the advanced plant beside it was counted
// in every lower line's eat but subtracted from the higher line's once, so
// each turret raised the higher line's own demand.
float LowerLinesEat(CCircuitUnit@ f, const AIFloat3& in fp)
{
	const int tier = PlantTier(int(f.circuitDef.id));
	float eat = 0.f;
	for (uint gi = 0; gi < Factory::gFacUnits.length(); ++gi) {
		CCircuitUnit@ g = Factory::gFacUnits[gi];
		if ((g is null) || (g is f) || !LineWorkingArmy(g))
			continue;
		if (PlantTier(int(g.circuitDef.id)) >= tier)
			continue;
		eat += (Catalog::gBuildPower[int(g.circuitDef.id)]
				+ RingBPUnshared(g.GetPos(ai.frame), fp)) * LineDensity(g);
	}
	return eat;
}

// Metal the economy actually moves [m/s]: what it can deliver, or what it is
// asking for, whichever is smaller. A reallocation between lines cannot
// exceed it.
float MetalMoved()
{
	const float have = Eco::MInc()
			+ Eco::MCur() / 60.f;
	const float want = Eco::MPull();
	return (want < have) ? want : have;
}

// The winning line's shift term, for the nanowant log: the part of `line`
// that the free flow does not bound.
float gLineShift = 0.f;

float NeediestLine(AIFloat3& out at)
{
	float worst = 0.f;
	float worstShift = 0.f;
	const float feed = FreeMetalFlow();
	// The army want floors every working line's share: the ceiling weight
	// alone let one standing gantry (ceil 29000) starve a T2 lab to ~2% of
	// feed, below its own lathe -- so labs priced zero nano demand while
	// metal overflowed. LineSpend is the per-line army/overflow appetite.
	const float spendFloor = LineSpend();
	const float sumCeil = LineCeilSum();
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if (f is null)
			continue;
		float u = LineUnserved(f, feed, spendFloor, sumCeil);
		// the tech seat's lab also makes the team's constructors (teamtech.as), and its ring is bought for them
		u += TeamTechLineNeed(f);
		float sh = 0.f;
		// A higher line's turrets shift metal off the lines below it, but only
		// what those lines eat: past parity the flow shifts nothing, so with an
		// empty bank the term terminates instead of buying lathe forever.
		// A line's eat is the lathe's CAPACITY, and a capacity is not a flow:
		// it read 862 m/s of shiftable metal on a team building 86, because
		// most of that lathe was standing idle. Metal cannot be moved off the
		// lines below unless it is moving.
		if (LineWorkingArmy(f)) {
			const AIFloat3 fp = f.GetPos(ai.frame);
			float lower = LowerLinesEat(f, fp);
			const float moved = MetalMoved();
			if (lower > moved)
				lower = moved;
			const float shift = lower - LineEat(f, fp);
			if (shift > 0.f) {
				u += shift;
				sh = shift;
			}
		}
		if (u > worst) {
			worst = u;
			worstShift = sh;
			at = f.GetPos(ai.frame);
		}
	}
	gLineShift = worstShift;
	return worst;
}

// A T2+ PLANT RISING IS A LINE ALREADY (apex_nano_early, his 2026-10-17): its frame, or its manned
// order whose site has not moved, takes the nanos the finished plant would, at its own ground.
int gPlantFramesAt = -1;
array<AIFloat3> gPlantFramePos;
array<int> gPlantFrameDef;

bool NanoEarlyOn()
{
	return ai.GetTunable("apex_nano_early", TUNE_NANO_EARLY) > 0.f;
}

void PlantFrames()
{
	if (gPlantFramesAt == ai.frame)
		return;
	gPlantFramesAt = ai.frame;
	gPlantFramePos.resize(0);
	gPlantFrameDef.resize(0);
	if (!NanoEarlyOn())
		return;
	const array<int>@ _or = ComOpenRows();
	for (uint _oi = 0; _oi < _or.length(); ++_oi) {
		const uint i = uint(_or[_oi]);
		const int st = gComState[i];
		if ((st & CS_COMING) == 0)
			continue;
		const int d = gComDef[i];
		if (!Catalog::ValidId(d) || Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0)
			|| (PlantTier(d) < 2) || (PlantClass(d) == PC_WATER))
			continue;
		const AIFloat3 p = gComPos[i];
		if (!OnMap(p))
			continue;
		// An order's site moves when C++ takes the ring search, and the pack walk reads the ledger's.
		if (st == CS_ORDERED) {
			IUnitTask@ t = gComTask[i];
			if ((t is null) || (Requests::Workers(t) == 0) || (t.GetBuildPos().distance2D(p) > 8.f))
				continue;
		}
		gPlantFramePos.insertLast(p);
		gPlantFrameDef.insertLast(d);
	}
}

// A GANTRY TAKES ITS NANOS BEFORE ANYTHING ELSE GETS ONE (apexearth 2026-09-30:
// "if I have 500 metal income, how many construction do I want nearby?... I
// want you to do the math"). Enough lathe to spend our income through the
// gantries: income over the gantries, over what one of our turrets spends
// building that gantry's own units. Armada: 0.0415 metal per build-second
// x 200 build power = 8.3 m/s a turret, so 500 m/s and one gantry is 60.
// Never under BARb's 9; over it, whatever fits in reach -- a full nano block
// ends the ask.
int gGantryWantAt = -1;
int gGantryWant = 9;
int GantryNanoWant(int gd)
{
	if (gGantryWantAt == ai.frame)
		return gGantryWant;
	gGantryWantAt = ai.frame;
	int nG = 0;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && IsGantryDef(int(f.circuitDef.id)))
			++nG;
	}
	PlantFrames();
	for (uint k = 0; k < gPlantFrameDef.length(); ++k) {
		if (IsGantryDef(gPlantFrameDef[k]))
			++nG;
	}
	float m = 0.f, bt = 0.f;
	const array<int>@ b = Catalog::gBuildsList[gd];
	for (uint i = 0; i < b.length(); ++i) {
		const int u = b[i];
		if (Catalog::gAvailable[u] && Catalog::gMobile[u] && (Catalog::gBuildTime[u] > 0.f)) {
			m += Catalog::gCostM[u];
			bt += Catalog::gBuildTime[u];
		}
	}
	float nanoBp = 0.f;
	for (uint i = 0; i < gOwnNano.length(); ++i) {
		if (gOwnNano[i] !is null)
			nanoBp += Catalog::gBuildPower[int(gOwnNano[i].circuitDef.id)];
	}
	nanoBp = (gOwnNano.length() > 0) ? (nanoBp / float(gOwnNano.length())) : 200.f;
	TrackIncome();
	const float inc = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
	int want = 9;
	if ((bt > 0.f) && (nanoBp > 0.f) && (nG > 0)) {
		const float drain = nanoBp * m / bt;
		if (drain > 0.f) {
			const int n = int(ceil(inc / float(nG) / drain));
			if (n > want)
				want = n;
		}
	}
	gGantryWant = want;
	return want;
}

int gGantryShortAt = -1;
bool gGantryShortAny = false;
CCircuitUnit@ gGantryShort = null;   // null when the short gantry is a frame
AIFloat3 gGantryShortPos(-1.f, 0.f, -1.f);
int gGantryShortDef = -1;
int gGantryShortN = 0;
int gGantryShortWant = 0;
int NanosReaching(const AIFloat3& in p)
{
	int n = 0;
	for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
		const CCircuitUnit@ u = (i < gOwnNano.length()) ? gOwnNano[i] : null;
		const float reach = (u !is null) ? Catalog::gBuildDist[int(u.circuitDef.id)] : 400.f;
		if (gOwnNanoPos[i].distance2D(p) <= reach)
			++n;
	}
	return n;
}
// The gantry furthest under its want, finished or (apex_nano_early) rising: gGantryShortPos and
// gGantryShortDef name it, gGantryShort is its unit when finished.
bool GantryShortSite()
{
	if (gGantryShortAt == ai.frame)
		return gGantryShortAny;
	gGantryShortAt = ai.frame;
	gGantryShortAny = false;
	@gGantryShort = null;
	int worstGap = 0;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || !IsGantryDef(int(f.circuitDef.id)))
			continue;
		const AIFloat3 fp = f.GetPos(ai.frame);
		if (!OnMap(fp) || NanoBlockFull(int(f.circuitDef.id)))
			continue;
		const int want = GantryNanoWant(int(f.circuitDef.id));
		const int n = NanosReaching(fp);
		if (want - n > worstGap) {
			worstGap = want - n;
			gGantryShortN = n;
			gGantryShortWant = want;
			@gGantryShort = f;
			gGantryShortPos = fp;
			gGantryShortDef = int(f.circuitDef.id);
			gGantryShortAny = true;
		}
	}
	PlantFrames();
	for (uint k = 0; k < gPlantFrameDef.length(); ++k) {
		const int d = gPlantFrameDef[k];
		if (!IsGantryDef(d) || NanoBlockFull(d))
			continue;
		const int want = GantryNanoWant(d);
		const int n = NanosReaching(gPlantFramePos[k]);
		if (want - n > worstGap) {
			worstGap = want - n;
			gGantryShortN = n;
			gGantryShortWant = want;
			@gGantryShort = null;
			gGantryShortPos = gPlantFramePos[k];
			gGantryShortDef = d;
			gGantryShortAny = true;
		}
	}
	return gGantryShortAny;
}

bool GantryShortIsFrame()
{
	return GantryShortSite() && (gGantryShort is null);
}

// WHERE the next turret stands: the working army line furthest short of
// its ceiling-weighted share of the flow, NET of the lathe already on it.
// NeediestLine's floored number is the count's currency; used for siting it
// ties every line once the economy is spending, and a tie is the oldest lab.
bool LineSiteFor(AIFloat3& out at, float& out net, CCircuitUnit@& out line)
{
	bool any = false;
	const float feed = FreeMetalFlow();
	const float sumCeil = LineCeilSum();
	if (GantryShortSite()) {
		at = gGantryShortPos;
		net = (feed > 1.f) ? feed : 1.f;
		@line = gGantryShort;
		return true;
	}
	// The line eating least for its weight: the same pick as the largest
	// shortfall of the ceiling-weighted share, but it holds with no free flow.
	// Ranked on the raw shortfall, a spent economy picked the line eating
	// least outright, and a gantry's own arm lost to every T2 lab.
	float bestLoad = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || !LineWorkingArmy(f))
			continue;
		const AIFloat3 fp = f.GetPos(ai.frame);
		if (!OnMap(fp))
			continue;
		const float w = LineCostCeil(f);
		const float eat = LineEat(f, fp);
		const float load = eat / ((w > 1.f) ? w : 1.f);
		if (!any || (load < bestLoad)) {
			bestLoad = load;
			net = ((sumCeil > 1.f) ? (feed * w / sumCeil) : feed) - eat;
			at = fp;
			@line = f;
			any = true;
		}
	}
	return any;
}

// A working line at all, worst-served first -- the site an ARMY shortfall
// wants a lathe at even when the line's own spend is already served.
// The line with the least lathe on it, and HOW MUCH [m/s] is already there.
// The eat is an out param because the caller has to net it off its own
// demand: an army shortfall that ignores the turrets already serving the
// line asks for the same turret forever.
bool AnyLineSite(AIFloat3& out at, float& out lathe)
{
	if (GantryShortSite()) {
		at = gGantryShortPos;
		// A frame's own arm builds nothing yet: only the ring there eats.
		lathe = (gGantryShort !is null) ? LineEat(gGantryShort, at)
				: (RingBPAt(at) * LineDensityOf(gGantryShortDef));
		return true;
	}
	float fewest = -1.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if (f is null)
			continue;
		const AIFloat3 fp = f.GetPos(ai.frame);
		if (!OnMap(fp))
			continue;
		const float eat = LineEat(f, fp);
		if ((fewest < 0.f) || (eat < fewest)) {
			fewest = eat;
			at = fp;
		}
	}
	lathe = (fewest > 0.f) ? fewest : 0.f;
	return fewest >= 0.f;
}

// Lathe [m/s] from standing nanos whose own build reach covers this ground.
// Finished nanos only (the census registry); each contributes NANO_ABSORB.
float NanoLatheReaching(const AIFloat3& in at)
{
	float lathe = 0.f;
	// Nothing further out than the longest reach can cover this ground, so the
	// walk over every turret was reading a base to answer about a square.
	NanoNear(at, NanoMaxReach());
	for (uint q = 0; q < gNanoGrid.hit.length(); ++q) {
		const uint i = uint(gNanoGrid.hit[q]);
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		if (at.distance2D(gOwnNanoPos[i]) < r)
			lathe += NANO_ABSORB;
	}
	return lathe;
}

// Raw build power [BP] from standing nanos whose reach covers this ground.
// IS THIS SITE WORTH PARKING LATHE ON?
//
// It used to ask "is this EXPENSIVE" -- cost >= apex_nano_sink_m (1000) or
// output >= apex_big_e (500). The advanced converter answers no to both: 380
// metal, and it MAKES no energy, it eats it. So the one building that most
// needs help never got any.
//
// apexearth: "That is because we aren't making the T2 advanced converters fast
// enough. How can we make those quicker?" -- and the def says why. Buildtime
// per metal, read off the pinned tree:
//
//     armmmkr  380m / 35,000bt = 92      armafus 9,700m / 312,500bt = 32
//     armmoho  620m / 14,900bt = 24      armfus  4,300m /  70,000bt = 16
//     armnanotc 210m / 5,300bt = 25      armalab 2,900m /  16,200bt =  5
//
// The advanced converter is the most buildtime-dense thing we build, by 3-6x.
// 35,000 buildtime is minutes of one constructor's life for 380 metal, which
// is exactly what a lathe fleet is for -- and metal cost cannot see it.
//
// So the third clause is BUILD TIME, and its bar is derived rather than picked:
// a site is worth a turret's attention when it takes longer to build than the
// turret itself does. Below that the helper costs more time than it saves.
// The yardstick: how long the best turret we could stand takes to build.
// Cached on a slow clock -- NanoSinkWorthy is called inside the per-site loops
// and a full def scan per call is the bulk-work-in-one-frame shape the frame
// budget forbids. What is available changes on tech, not on ticks.
float gLatheBt = -1.f;
int gLatheBtAt = -999999;
float LatheBuildTime()
{
	if ((gLatheBt >= 0.f) && (ai.frame - gLatheBtAt < 30 * SECOND))
		return gLatheBt;
	gLatheBtAt = ai.frame;
	gLatheBt = 0.f;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::gAvailable[i] || Catalog::gMobile[i]
			|| (Catalog::gBuildPower[i] <= 0.f)
			|| (Catalog::gBuildsList[i].length() > 0))
			continue;
		if (Catalog::gBuildTime[i] > gLatheBt)
			gLatheBt = Catalog::gBuildTime[i];
	}
	return gLatheBt;
}

// WORK GOES WHERE TURRETS STAND IDLE (his 10-20: spread the builds so other turrets can help).
// Siting, the join-or-new choice and the request cap read it together: a frame sited at an idle ring, opened
// rather than joined elsewhere, with no wait for the first frame's crew.
bool IdleLatheWorthy(int bd)
{
	return Catalog::ValidId(bd) && !Catalog::gMobile[bd] && (Catalog::gBuildPower[bd] <= 0.f)
		&& (Catalog::gExtractsM[bd] <= 0.f) && (IdleNanoLatheM() > 0.f);
}

bool NanoSinkWorthy(int bd)
{
	if (!Catalog::ValidId(bd))
		return false;
	if ((Catalog::gCostM[bd] >= ai.GetTunable("apex_nano_sink_m", TUNE_NANO_SINK_M))
		|| (Catalog::gMakeE[bd] >= ai.GetTunable("apex_big_e", TUNE_BIG_E)))
		return true;
	const float bt = Catalog::gBuildTime[bd];
	if (bt <= 0.f)
		return false;
	return (LatheBuildTime() > 1.f) && (bt >= LatheBuildTime());
}

// TURRETS STAND IN THE MIDDLE OF WHAT WILL BE BUILT (his 12-10: a ring of turrets round a crater with nothing beside
// them). A turret sent to serve one build stands where it still reaches that build and its circle holds the most open
// buildable ground, so the buildings after it go up around it on every side; ties go to the side nearer the base.
int gNcMoved = 0, gNcKept = 0, gNcLogAt = 0;
// THE TURRETS GROW AS A LINE (his 12-10: build them outwards, buildings above and below, the end left to extend): a
// new one stands beside a standing turret that still reaches the build, on the side whose circle adds the most open
// buildable ground no turret covers yet. With none near, the open-ground site below.
int gNlExtend = 0;
AIFloat3 NanoLineSite(CCircuitDef@ nano, const AIFloat3& in serve, float reach)
{
	AIFloat3 none(-1.f, 0.f, -1.f);
	array<int> near;
	for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
		if (gOwnNanoPos[i].distance2D(serve) <= reach * 3.f)
			near.insertLast(int(i));
	}
	const float pitch = float(Catalog::gFootX[int(nano.id)] * 16);
	if (pitch < 16.f)
		return none;
	const float step = 96.f;
	AIFloat3 best = none;
	int bestS = 0;
	int tried = 0;
	for (uint ni = 0; (ni < near.length()) && (tried < 12); ++ni) {
		const AIFloat3 t = gOwnNanoPos[near[ni]];
		if (t.distance2D(serve) > reach * 0.9f)
			continue;
		++tried;
		for (int dir = 0; dir < 4; ++dir) {
			AIFloat3 c = t;
			if (dir == 0) c.x += pitch;
			else if (dir == 1) c.x -= pitch;
			else if (dir == 2) c.z += pitch;
			else c.z -= pitch;
			if (!OnMap(c) || (c.distance2D(serve) > reach * 0.9f) || !ai.CanBeBuiltAt(nano, c))
				continue;
			int gain = 0;
			for (float dx = -reach; dx <= reach; dx += step) {
				for (float dz = -reach; dz <= reach; dz += step) {
					if (dx * dx + dz * dz > reach * reach)
						continue;
					AIFloat3 p = c;
					p.x += dx;
					p.z += dz;
					if (!OnMap(p))
						continue;
					bool covered = false;
					for (uint k = 0; k < near.length(); ++k) {
						if (gOwnNanoPos[near[k]].distance2D(p) <= reach) {
							covered = true;
							break;
						}
					}
					if (!covered && ai.CanBeBuiltAt(nano, p))
						++gain;
				}
			}
			if (gain > bestS) {
				bestS = gain;
				best = c;
			}
		}
	}
	if (OnMap(best))
		++gNlExtend;
	return best;
}

AIFloat3 NanoCoreSite(CCircuitDef@ nano, const AIFloat3& in serve)
{
	if ((nano is null) || !OnMap(serve))
		return serve;
	const float reach = Catalog::gBuildDist[int(nano.id)];
	if (reach < 64.f)
		return serve;
	{
		const AIFloat3 ln = NanoLineSite(nano, serve, reach);
		if (OnMap(ln)) {
			if (ai.frame >= gNcLogAt) {
				gNcLogAt = ai.frame + 60 * SECOND;
				AiLog("apex: nano-core t=" + ai.teamId + " line=" + gNlExtend + " moved=" + gNcMoved + " kept=" + gNcKept
					+ " last=" + int(serve.x) + "," + int(serve.z) + "->" + int(ln.x) + "," + int(ln.z) + " (line)");
			}
			return ln;
		}
	}
	const float step = 96.f;
	AIFloat3 best = serve;
	float bestS = -1.f;
	for (int ring = 0; ring <= 2; ++ring) {
		const float rr = reach * 0.35f * float(ring);
		const int n = (ring == 0) ? 1 : 8;
		for (int k = 0; k < n; ++k) {
			const float a = 6.2831853f * float(k) / float(n);
			AIFloat3 c = serve;
			c.x += rr * cos(a);
			c.z += rr * sin(a);
			if (!OnMap(c) || !ai.CanBeBuiltAt(nano, c))
				continue;
			int open = 0;
			for (float dx = -reach; dx <= reach; dx += step) {
				for (float dz = -reach; dz <= reach; dz += step) {
					if (dx * dx + dz * dz > reach * reach)
						continue;
					AIFloat3 p = c;
					p.x += dx;
					p.z += dz;
					if (OnMap(p) && ai.CanBeBuiltAt(nano, p))
						++open;
				}
			}
			float s = float(open);
			if (Base::gAnchorSet)
				s -= c.distance2D(Base::gAnchor) / 4096.f;
			if (s > bestS) {
				bestS = s;
				best = c;
			}
		}
	}
	if (best.distance2D(serve) > 1.f)
		++gNcMoved;
	else
		++gNcKept;
	if (ai.frame >= gNcLogAt) {
		gNcLogAt = ai.frame + 60 * SECOND;
		AiLog("apex: nano-core t=" + ai.teamId + " line=" + gNlExtend + " moved=" + gNcMoved + " kept=" + gNcKept + " last=" + int(serve.x)
			+ "," + int(serve.z) + "->" + int(best.x) + "," + int(best.z) + " open=" + int(bestS));
	}
	return best;
}

// How far this ground sits OUTSIDE the nearest standing nano's circle:
// negative when a turret already covers it, and NO_NANO when none stands.
// Signed, so the sentinel cannot be read as "covered".
const float NO_NANO = 1.0e6f;
float NanoGap(const AIFloat3& in at)
{
	float gap = NO_NANO;
	for (uint i = 0; i < gOwnNanoPos.length(); ++i) {
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		const float d = at.distance2D(gOwnNanoPos[i]) - r;
		if (d < gap)
			gap = d;
	}
	return gap;
}

float RingBPAt(const AIFloat3& in at)
{
	float bp = 0.f;
	NanoNear(at, NanoMaxReach());
	for (uint q = 0; q < gNanoGrid.hit.length(); ++q) {
		const uint i = uint(gNanoGrid.hit[q]);
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		if (at.distance2D(gOwnNanoPos[i]) < r)
			bp += (i < gOwnNanoBP.length()) ? gOwnNanoBP[i] : 200.f;
	}
	return bp;
}

// THE RING A BUILDING FRAME GETS: a turret in reach of a working factory takes the factory's product before any
// building (CreateAssistTask), so its power reaches the frame only when no line beside it is working. Counted whole, a
// tower beside the lab read 64 s from done while it rose at one constructor's rate, every hand on it left, and 38 of
// 91 towers decayed (Carrot 12-14).
float RingFrameBPAt(const AIFloat3& in at)
{
	float bp = 0.f;
	NanoNear(at, NanoMaxReach());
	array<int> hit = gNanoGrid.hit;
	for (uint q = 0; q < hit.length(); ++q) {
		const uint i = uint(hit[q]);
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		if (at.distance2D(gOwnNanoPos[i]) >= r)
			continue;
		bool held = false;
		for (uint fi = 0; (fi < Factory::gFacUnits.length()) && !held; ++fi) {
			CCircuitUnit@ f = Factory::gFacUnits[fi];
			held = (f !is null) && (f.GetPos(ai.frame).distance2D(gOwnNanoPos[i]) < r) && LineWorking(f);
		}
		if (!held)
			bp += (i < gOwnNanoBP.length()) ? gOwnNanoBP[i] : 200.f;
	}
	return bp;
}

// Ring BP at `at` that a turret standing at `mine` could not already use:
// a turret in reach of both is already serving both, so it is supply the
// asker has, not flow it has yet to take.
float RingBPUnshared(const AIFloat3& in at, const AIFloat3& in mine)
{
	float bp = 0.f;
	NanoNear(at, NanoMaxReach());
	for (uint q = 0; q < gNanoGrid.hit.length(); ++q) {
		const uint i = uint(gNanoGrid.hit[q]);
		const float r = (i < gOwnNanoReach.length()) ? gOwnNanoReach[i] : 400.f;
		if ((at.distance2D(gOwnNanoPos[i]) < r)
			&& (mine.distance2D(gOwnNanoPos[i]) >= r))
			bp += (i < gOwnNanoBP.length()) ? gOwnNanoBP[i] : 200.f;
	}
	return bp;
}

float UnservedLineSpend()
{
	float unserved = 0.f;
	const float per = LineSpend();
	float sumCeil = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		if ((Factory::gFacUnits[fi] !is null)
			&& LineWorkingArmy(Factory::gFacUnits[fi]))
			sumCeil += LineCostCeil(Factory::gFacUnits[fi]);
	}
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || !LineWorkingArmy(f))
			continue;
		const float share = (sumCeil > 1.f)
				? (per * float(Factory::gFactoryCount) * LineCostCeil(f) / sumCeil)
				: per;
		const AIFloat3 fp = f.GetPos(ai.frame);
		const float u = share - LineEat(f, fp);
		if (u > 0.f)
			unserved += u;
	}
	return unserved;
}


}  // namespace Market
