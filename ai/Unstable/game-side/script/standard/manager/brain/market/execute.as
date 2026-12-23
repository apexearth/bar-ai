namespace Market {
// apex-patch (local) 262: SEA ENERGY (spec docs/superpowers/specs/2026-12-22-apex-sea-seats-design.md section 14, user
// "also add underwater fusion and more tidal for sea seats"). The generator ladder admits an underwater generator on a
// water map, sited by the floater wet rule; a wet generator or converter want orders up to apex_sea_batch separate wet
// sites, each its own task through Requests::Take (parallel), as land PackSlots does. Switch apex_sea_energy; 0 = as before.
// ACCEPTED: a batch of 4 tidals is priced as one. Impact: up to 3 extra tidals (about 50 metal each) per election when
//   energy is short, which is the point of the change.
bool SeaBatchOn()
{
	return (ai.GetTunable("apex_sea_energy", TUNE_SEA_ENERGY) > 0.f) && MapHasWater();
}

// Orders up to `wbExtra` more wet sites of `wbDef` around `wbAt`, each at least `wbCell` from every taken one. Returns
// the number of new tasks opened.
int SeaBatchTake(CCircuitUnit@ wbUnit, CCircuitDef@ wbDef, Task::BuildType wbBt, const AIFloat3& in wbAt, float wbCell, int wbExtra)
{
	int wbOpen = 0;
	if ((wbUnit is null) || (wbDef is null) || (wbExtra <= 0) || !OnMap(wbAt))   // apex-patch (local) 262: no asker, no reach test, no extra sites
		return 0;
	const double wbT0 = Perf::T0();
	const AIFloat3 wbHere = wbUnit.GetPos(ai.frame);
	const float wbGap = (wbCell > 48.f) ? wbCell : 48.f;
	array<AIFloat3> wbTaken;
	wbTaken.insertLast(wbAt);
	for (int wbK = 0; (wbK < 4 * wbExtra + 4) && (wbOpen < wbExtra); ++wbK) {
		const float wbAng = float(wbK) * 1.5708f + 0.4f * float(wbK / 4);
		const float wbR = wbGap * (1.5f + float(wbK / 4));
		const AIFloat3 wbAsk = wbAt + AIFloat3(cos(wbAng) * wbR, 0.f, sin(wbAng) * wbR);
		if (!OnMap(wbAsk))
			continue;
		const AIFloat3 wbSite = ai.FindBuildSiteNear(wbDef, wbAsk, 600.f);
		if (!OnMap(wbSite) || (wbSite.distance2D(wbAt) > 600.f)
			|| !ai.CanDefReachAt(Catalog::Def(int(wbUnit.circuitDef.id)), wbHere, wbSite, Catalog::gBuildDist[int(wbUnit.circuitDef.id)]))   // apex-patch (local) 262: the first site's reach test
			continue;
		bool wbClear = true;
		for (uint wbI = 0; wbI < wbTaken.length(); ++wbI) {
			if (wbTaken[wbI].distance2D(wbSite) < wbGap) {
				wbClear = false;
				break;
			}
		}
		if (!wbClear)
			continue;
		wbTaken.insertLast(wbSite);
		bool wbMade = false;
		IUnitTask@ wbT = Requests::Take(null, wbDef, wbBt, Task::Priority::NORMAL, wbSite, wbCell, 0.f, wbMade, true);
		if (wbT is null)
			break;   // refused (the in-flight cap or a gate): the rest would be too
		if (wbMade)
			++wbOpen;
	}
	Perf::Add("xw.seabatch", wbT0);
	if (wbOpen > 0)
		AiLog("apex: sea-batch t=" + ai.teamId + " " + wbDef.GetName() + " +" + wbOpen);
	return wbOpen;
}
int gNanoHotRefused = 0;
int gNextNanoHotLog = 0;
int gInteriorRefused = 0;
// Ground-gun executions by outcome (apex: coverall-gate prints them).
int gGunExecGrave = 0;
int gGunExecFerry = 0;
int gGunExecNull = 0;
int gGunExecOk = 0;

// The executor's interior test, shared with the proposers so a site it will
// refuse is never elected (the refusal fell through to energy every election).
// The hull is the one its half-reach disc spans: the longest ray everywhere
// gave a lopsided base's whole front to the interior, wall slots included.
bool InteriorGunGeom(int d, const AIFloat3& in at)
{
	if (!gPfRimOk || !Catalog::ValidId(d) || (Catalog::gSurfT[d] <= 0.01f))
		return false;
	const float h = 0.5f * Catalog::gMaxRange[d];
	return at.distance2D(gPfMid) < PfLocalHullR(at, h) - h;
}
// ...unless it is a mex's only cover (his 2026-10-05): some mex of ours in its
// reach has no gun standing or ordered. The NEAREST mex was asked, and a gun
// for a gunless mex was refused beside a guarded one.
// The waiver holds only where this gun would cover the mex: a doorway slide put 15 turrets in one cell, each waived
// for a mex 280-320 away that it never covered (his 8v8 watch game, 10-24; apex_mex_cover_site).
bool MexCoverSiteOn()
{
	return ai.GetTunable("apex_mex_cover_site", TUNE_MEX_COVER_SITE) > 0.f;
}
bool SoleMexCover(int d, const AIFloat3& in at)
{
	const float r = Catalog::gMaxRange[d];
	const float reach = MexCoverSiteOn() ? MexCoverR(r) : r;
	const float lr = Brain::LightTowerRange();
	const array<int>@ rows = MexRows();
	for (uint q = 0; q < rows.length(); ++q) {
		const AIFloat3 m = gLPos[uint(rows[q])];
		if ((m.distance2D(at) < reach) && !MexHasCover(m, lr))
			return true;
	}
	return false;
}
bool InteriorGunSite(int d, const AIFloat3& in at)
{
	return InteriorGunGeom(d, at) && !SoleMexCover(d, at);
}

// A refused gun site moved to the nearest one the same checks accept, still in
// the gun's reach of the post it was asked for; off-map when there is none.
bool DefSiteOk(int d, const AIFloat3& in p, const AIFloat3& in ask)
{
	return OnMap(p) && (p.distance2D(ask) <= Catalog::gMaxRange[d])
		&& !InteriorGunSite(d, p) && (LiveNotBan() || !TowerGraveNear(p, Catalog::gCostM[d]))
		&& !Builder::SiteHot(p);
}
// Interior: out along its own bearing to where half its reach clears the hull.
AIFloat3 DefOutward(int d, const AIFloat3& in at, const AIFloat3& in ask)
{
	const AIFloat3 none(-1.f, 0.f, -1.f);
	AIFloat3 dir = at - gPfMid;
	if (!gPfRimOk || (dir.SqLength2D() < 1.f))
		return none;
	dir.SafeNormalize2D();
	const float h = 0.5f * Catalog::gMaxRange[d];
	AIFloat3 p = at;
	for (int k = 0; k < 3; ++k) {
		p = gPfMid + dir * (PfLocalHullR(p, h) - h + 16.f);
		if (!InteriorGunGeom(d, p)) {
			// the half of its reach outside the hull must be ground: on the rim
			// that is the map edge it covers nothing (his 10-13: a row of nine
			// along the bottom edge behind the base)
			if (!OnMap(p + dir * h)) {
				++gDefOutwardOffMap;
				return none;
			}
			return DefSiteOk(d, p, ask) ? p : none;
		}
	}
	return none;
}
int gDefOutwardOffMap = 0;

// TOWERS STAND APART (apex_def_spread; his 11-09, watching +0 vs hard_aggressive: "all the defenses kind of all put
// right next to each other ... when one defense gets hit, they all get hit. You need to properly spread things out a
// bit, cover more area as well" -- and "if we run out of room then fine you can make them close together"). Half of
// ours stood within 96 elmos of another (BARb 1 in 8). A gun keeps half its reach from every tower of the team and
// every tower frame in flight -- their circles still overlap, so they cover each other, over twice the ground, and one
// splash takes one. The nearest such site that still reaches its post and passes the site checks; none, it stays.
int gDfsMoved = 0, gDfsKept = 0, gDfsOk = 0, gDfsLogAt = 0;
float DefNearestTowerD(const AIFloat3& in p)
{
	float best = 1e30f;
	for (uint i = 0; i < gPfTwPos.length(); ++i) {
		const float dd = gPfTwPos[i].distance2D(p);
		if (dd < best)
			best = dd;
	}
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ t = Requests::gLive[i];
		if ((t is null) || t.IsDead() || (t.buildDef is null))
			continue;
		const int bd = int(t.buildDef.id);
		if (Catalog::gMobile[bd] || (Catalog::gMaxRange[bd] <= 0.f))
			continue;
		const float dd = t.GetBuildPos().distance2D(p);
		if (dd < best)
			best = dd;
	}
	return best;
}
AIFloat3 DefSpread(int d, const AIFloat3& in at, const AIFloat3& in ask)
{
	float gap = 0.5f * Catalog::gMaxRange[d];
	if (gap < 96.f)
		gap = 96.f;
	if (DefNearestTowerD(at) >= gap) {
		++gDfsOk;
		return at;
	}
	AIFloat3 best = at;
	float bestD = 1e30f;
	for (int ring = 1; ring <= 3; ++ring) {
		const float r = 0.5f * gap * float(ring);
		for (int k = 0; k < 12; ++k) {
			const float a = 6.2831853f * (float(k) + 0.5f * float(ring % 2)) / 12.f;
			const AIFloat3 p = at + AIFloat3(cos(a) * r, 0.f, sin(a) * r);
			if (!DefSiteOk(d, p, ask) || InteriorGunSite(d, p) || (DefNearestTowerD(p) < gap))
				continue;
			const float dd = p.distance2D(at);
			if (dd < bestD) {
				bestD = dd;
				best = p;
			}
		}
		if (bestD < 1e29f)
			break;
	}
	if (bestD < 1e29f)
		++gDfsMoved;
	else
		++gDfsKept;
	if (ai.frame >= gDfsLogAt) {
		gDfsLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: def-spread t=" + ai.teamId + " ok=" + gDfsOk + " moved=" + gDfsMoved
			+ " kept=" + gDfsKept + " gap=" + int(gap));
	}
	return best;
}
// A grave: back toward the base a half-mark at a time (his "pull back or build
// further away"), while the gun still reaches the post.
AIFloat3 DefGraveBack(int d, const AIFloat3& in at, const AIFloat3& in ask)
{
	const AIFloat3 none(-1.f, 0.f, -1.f);
	AIFloat3 dir = (gPfRimOk ? gPfMid : Builder::gHomePos) - at;
	if (dir.SqLength2D() < 1.f)
		return none;
	dir.SafeNormalize2D();
	const float step = 0.5f * BLOCK_NEAR;
	for (int k = 1; float(k) * step <= Catalog::gMaxRange[d]; ++k) {
		const AIFloat3 p = at + dir * (step * float(k));
		if (InteriorGunSite(d, p))
			break;
		if (DefSiteOk(d, p, ask))
			return p;
	}
	return none;
}

// Every ground-gun execution that met a refusal reason: apex: def-refuse.
int gGunRelocInterior = 0;
int gGunRelocGrave = 0;
int gGunOkOther = 0;
int gGunT2Exec = 0;
int gGunT2Ok = 0;
int gGunT2Ref = 0;
void DefRefuseLog(Want@ w, const AIFloat3& in at, const string& in reason,
		const string& in verdict, bool relocated, bool ok)
{
	const int d = int(w.def.id);
	AiLog("apex: def-refuse t=" + ai.teamId + " why=" + gExecWhy + " def=" + w.def.GetName()
		+ " tier=" + DefTier(d) + " at=" + int(at.x) + "," + int(at.z)
		+ " rimD=" + int(PfRimDist(at)) + " reason=" + reason
		+ " verdict=" + verdict + " relocated=" + (relocated ? 1 : 0) + " ok=" + (ok ? 1 : 0));
}
int gInteriorExempt = 0;
int gNextInteriorLog = 0;
int gNextELadderLog = 0;   // the mid-stall energy fallback, 10s apart
// The nano placement probe's cache (see the WK_NANO branch).
int gNextNanoBatchLog = 0;
AIFloat3 gNanoSite(-1.f, 0.f, -1.f);
int gNanoSiteKey = 0;
int gNanoSiteAt = -999999;

// TWO FACTORIES THAT CHOOSE ADJACENT SPOTS WALL EACH OTHER IN. Both asks
// resolve in the same window, before either blocker map entry stands, so the
// block_map yards that keep STANDING factories apart never see the pair
// (apexearth, watching: "two factories choose to make at spots right next to
// each other. So during placement the issue happens"). The ask itself steps
// away from any factory request already in flight; the engine's own search
// still handles the standing world.
// THE EXIT LANE IS PART OF THE FACTORY (apexearth, watching live: "we just
// built a lab with a turret right in front of it - this is a great example
// of that bug where labs are built too close behind other things"). The
// engine's FindBuildSite proves the FOOTPRINT is legal and says nothing
// about the ground units must roll OUT across -- measured in that game: LLT
// at 2480,2880, the lab 13s later at 2376,2926, 114 elmos apart. Any of our
// own committed statics (ordered, framed or standing) inside the lane ahead
// of the site pushes the site one lattice pitch BACK, twice at most -- the
// engine's shake still owns the final legal square.
// A TEAMMATE'S DOORWAY IS A DOORWAY (his watched game 2026-09-28: one of ours
// walled an ally's T2 lab in and nothing got out). Our ledger sees only our
// own statics; the ally list is read on the same lane box, along our axis --
// the facing we cannot read for their plant, and theirs faces the same enemy.
// laneOf: true tests p standing in an allied plant's lane, false tests an
// allied static standing in the lane ahead of a plant at p.
bool AllyLaneHit(const AIFloat3& in p, const AIFloat3& in fwd, bool laneOf)
{
	AllyStaticsSync();
	// An allied plant's own facing, where it is known.
	if (laneOf) {
		for (uint i = 0; i < gAllyPlPos.length(); ++i) {
			const AIFloat3 s = gAllyPlPos[i];
			if (s.distance2D(p) > 242.f)
				continue;
			const int f = gAllyPlFacing[i];
			const AIFloat3 d = (f == 0) ? AIFloat3(0.f, 0.f, 1.f)
					: (f == 1) ? AIFloat3(1.f, 0.f, 0.f)
					: (f == 2) ? AIFloat3(0.f, 0.f, -1.f) : AIFloat3(-1.f, 0.f, 0.f);
			const float rx = p.x - s.x;
			const float rz = p.z - s.z;
			const float ahead = rx * d.x + rz * d.z;
			if ((ahead < 40.f) || (ahead > 220.f))
				continue;
			const float side = rx * d.z - rz * d.x;
			if ((side > -100.f) && (side < 100.f))
				return true;
		}
		if (gAllyPlKnown)
			return false;
	}
	gAllyStGrid.Query(p.x, p.z, 242.f);
	for (uint h = 0; h < gAllyStGrid.hit.length(); ++h) {
		const uint i = uint(gAllyStGrid.hit[h]);
		const int d = gAllyStDef[i];
		if (!Catalog::ValidId(d) || Catalog::gMobile[d])
			continue;
		if (laneOf && (Catalog::gBuildsList[d].length() == 0))
			continue;
		const AIFloat3 s = gAllyStPos[i];
		if (s.distance2D(p) > 242.f)
			continue;
		const float rx = laneOf ? (p.x - s.x) : (s.x - p.x);
		const float rz = laneOf ? (p.z - s.z) : (s.z - p.z);
		const float ahead = rx * fwd.x + rz * fwd.z;
		if ((ahead < 40.f) || (ahead > 220.f))
			continue;
		const float side = rx * fwd.z - rz * fwd.x;
		if ((side > -100.f) && (side < 100.f))
			return true;
	}
	return false;
}

// Only the allied doorway, for placements whose own packing already keeps
// our lanes (the energy farm): step across the axis while in one.
AIFloat3 OffAllyExit(const AIFloat3& in pos)
{
	if (!Base::Ready() || !OnMap(pos))
		return pos;
	AIFloat3 fwd = Base::gFwd;
	if (Base::AxisIsRearward()) {
		fwd.x = -fwd.x;
		fwd.z = -fwd.z;
	}
	AIFloat3 p = pos;
	for (uint tries = 0; (tries < 3) && AllyLaneHit(p, fwd, true); ++tries) {
		p.x += fwd.z * 140.f;
		p.z -= fwd.x * 140.f;
	}
	return p;
}

AIFloat3 ClearExitLane(const AIFloat3& in pos)
{
	if (!Base::Ready())
		return pos;
	AIFloat3 fwd = Base::gFwd;
	if (Base::AxisIsRearward()) {
		fwd.x = -fwd.x;
		fwd.z = -fwd.z;
	}
	AIFloat3 p = pos;
	for (uint tries = 0; tries < 3; ++tries) {
		bool blocked = false;
		// The lane is 220 ahead by 100 wide, so nothing outside a 242-elmo box
		// can be in it -- the ledger walk was reading the whole base to find it.
		ComNear(p, 242.f);
		for (uint q = 0; q < gComGrid.hit.length(); ++q) {
			const uint i = uint(gComGrid.hit[q]);
			const int d = gComDef[i];
			if (!Catalog::ValidId(d) || Catalog::gMobile[d]
				|| !OnMap(gComPos[i]))
				continue;
			const float rx = gComPos[i].x - p.x;
			const float rz = gComPos[i].z - p.z;
			const float ahead = rx * fwd.x + rz * fwd.z;
			if ((ahead < 40.f) || (ahead > 220.f))
				continue;   // behind or far enough ahead to drive around
			const float side = rx * fwd.z - rz * fwd.x;
			if ((side > -100.f) && (side < 100.f)) {
				blocked = true;
				break;
			}
		}
		if (!blocked)
			blocked = AllyLaneHit(p, fwd, false);
		// A metal spot in the lane is an extractor someone builds there later,
		// ours or an ally's, and a fixed site ignores every yard.
		for (uint s = 0; !blocked && (s < gAllSpots.length()); ++s) {
			const float rx = gAllSpots[s].x - p.x;
			const float rz = gAllSpots[s].z - p.z;
			const float ahead = rx * fwd.x + rz * fwd.z;
			const float side = rx * fwd.z - rz * fwd.x;
			blocked = (ahead >= 40.f) && (ahead <= 220.f) && (side > -100.f) && (side < 100.f);
		}
		if (!blocked)
			return p;
		p.x -= fwd.x * 96.f;
		p.z -= fwd.z * 96.f;
	}
	return p;
}

// The same lane, read the other way: is THIS site standing in the doorway
// of a factory we own or have coming? Towers took the ground in front of
// labs (his LLT at 114 elmos), so a ground-defence site inside any
// factory's exit lane slides sideways, across the axis, until clear.
AIFloat3 OffFactoryExit(const AIFloat3& in pos)
{
	if (!Base::Ready())
		return pos;
	AIFloat3 fwd = Base::gFwd;
	if (Base::AxisIsRearward()) {
		fwd.x = -fwd.x;
		fwd.z = -fwd.z;
	}
	AIFloat3 p = pos;
	for (uint tries = 0; tries < 3; ++tries) {
		bool inLane = false;
		float laneSide = 0.f;
		ComNear(p, 242.f);   // same 220x100 lane box as ClearExitLane
		for (uint q = 0; q < gComGrid.hit.length(); ++q) {
			const uint i = uint(gComGrid.hit[q]);
			const int d = gComDef[i];
			if (!Catalog::ValidId(d) || Catalog::gMobile[d]
				|| (Catalog::gBuildsList[d].length() == 0)
				|| !OnMap(gComPos[i]))
				continue;
			const float rx = p.x - gComPos[i].x;
			const float rz = p.z - gComPos[i].z;
			const float ahead = rx * fwd.x + rz * fwd.z;
			if ((ahead < 40.f) || (ahead > 220.f))
				continue;
			const float side = rx * fwd.z - rz * fwd.x;
			if ((side > -100.f) && (side < 100.f)) {
				inLane = true;
				laneSide = side;
				break;
			}
		}
		const bool ownLane = inLane;
		if (!inLane)
			inLane = AllyLaneHit(p, fwd, true);
		if (!inLane)
			return p;
		// across the axis, out of the doorway: to the nearer edge and a margin past it, so the gun stays by what it guards
		float step = 140.f;
		if (MexCoverSiteOn() && ownLane)
			step = (laneSide >= 0.f) ? (124.f - laneSide) : -(124.f + laneSide);
		p.x += fwd.z * step;
		p.z -= fwd.x * step;
	}
	return p;
}

// AN ALLY'S BASE IS THEIR WALKWAY (apexearth 2026-09-30: an ally builds in our
// base and gets us stuck). A site flush against an allied
// building closes the gaps their units walk through, so it slides away from
// the nearest one, a building width at a time.
const float ALLY_CLEAR = 160.f;
int gAllyClearMoved = 0;
AIFloat3 OffAllyBuildings(const AIFloat3& in pos)
{
	AllyStaticsSync();
	AIFloat3 p = pos;
	for (uint tries = 0; tries < 4; ++tries) {
		int nearI = -1;
		float nearD = ALLY_CLEAR;
		gAllyStGrid.Query(p.x, p.z, ALLY_CLEAR);
		for (uint h = 0; h < gAllyStGrid.hit.length(); ++h) {
			const int i = gAllyStGrid.hit[h];
			const float d = gAllyStPos[uint(i)].distance2D(p);
			if ((d < nearD) || ((d == nearD) && (nearI >= 0) && (i < nearI))) {
				nearD = d;
				nearI = i;
			}
		}
		if (nearI < 0) {
			if (tries > 0)
				++gAllyClearMoved;
			return p;
		}
		AIFloat3 away = p - gAllyStPos[nearI];
		if (away.SqLength2D() < 1.f)
			away = AIFloat3(1.f, 0.f, 0.f);
		away.SafeNormalize2D();
		const AIFloat3 q = p + away * 96.f;
		if (!OnMap(q))
			return pos;
		p = q;
	}
	return pos;   // no clear ground near: the original site stands
}

AIFloat3 ClearOfLiveFactories(const AIFloat3& in pos)
{
	AIFloat3 p = pos;
	for (uint tries = 0; tries < 4; ++tries) {
		bool near = false;
		AIFloat3 at;
		// Ledger COMING plant rows (flipped 2026-08-27): an orphaned factory
		// frame blocks its ground exactly as an ordered one does.
		// Lowest row wins, because the walk this replaces took the first match
		// in ledger order and the bucket order is not that order.
		int firstRow = -1;
		ComNear(p, 512.f);
		for (uint q = 0; q < gComGrid.hit.length(); ++q) {
			const uint i = uint(gComGrid.hit[q]);
			if ((gComState[i] == CS_FINISHED)
				|| (Catalog::gBuildsList[gComDef[i]].length() == 0))
				continue;
			if (OnMap(gComPos[i]) && (p.distance2D(gComPos[i]) < 512.f)
				&& ((firstRow < 0) || (int(i) < firstRow)))
			{
				firstRow = int(i);
			}
		}
		if (firstRow >= 0) {
			at = gComPos[uint(firstRow)];
			near = true;
		}
		if (!near)
			return p;
		AIFloat3 dir = p - at;
		const float len = sqrt(dir.x * dir.x + dir.z * dir.z);
		if (len > 1.f) {
			dir.x /= len;
			dir.z /= len;
		} else if (Base::gAxisSet) {
			dir.x = -Base::gFwd.x;   // straight back into the base
			dir.z = -Base::gFwd.z;
		} else {
			dir.x = 1.f;
			dir.z = 0.f;
		}
		p = at + dir * 560.f;
		if (!OnMap(p))
			return pos;
	}
	return p;
}

// A detour to finish existing work must pay for itself: the EXTRA walk (past
// the site the want was priced for) at the wage, against the metal already
// standing in the work. Adoption used to be distance-blind -- "the same frame
// WHEREVER it stands" -- which re-aimed a winner across the map on a want
// priced for the site beside him (his report: the commander pulled all the
// way home for work his election never priced).
int gNextComAdoptLog = 0;   // apex-patch (local)
bool AdoptWorthDetour(CCircuitUnit@ unit, Want@ w, const AIFloat3 &in at,
		float done)
{
	if (!OnMap(at))
		return false;
	// apex-patch (local): a commander adopts an abandoned job only where his leash lets him build (ComLeashed was
	// checked only on the site he chose; a solar frame 6,300 away walked him across the water into a fleet). Its
	// exemptions carry over: near him (HERE_R), a cleared mex claim, a yard only he can reach.
	// ACCEPTED: the refused orphan stays abandoned; the far-expansion mex path (ExpandFarAdoptOrphan) is not covered.
	if ((ai.GetTunable("apex_com_adopt_leash", TUNE_COM_ADOPT_LEASH) > 0.f)
		&& ComLeashed(unit, w, at)) {
		if (ai.frame >= gNextComAdoptLog) {
			gNextComAdoptLog = ai.frame + 10 * SECOND;
			AiLog("apex: com-adopt-refused t=" + ai.teamId + " " + ((w.def is null) ? "-" : w.def.GetName())
				+ " at=" + int(at.x) + "," + int(at.z)
				+ " home=" + (Builder::gHomeSet ? int(at.distance2D(Builder::gHomePos)) : -1));
		}
		return false;
	}
	const AIFloat3 up = unit.GetPos(ai.frame);
	const float dFrame = up.distance2D(at);
	const float dSite = OnMap(w.pos) ? up.distance2D(w.pos) : dFrame;
	const float extra = dFrame - dSite;
	if (extra <= 0.f)
		return true;   // on the way, or closer than the priced site
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	const float extraSec = (speed > 1.f) ? (extra / speed) : 60.f;
	float d0 = done;
	if (d0 < 0.f) d0 = 0.f;
	else if (d0 > 1.f) d0 = 1.f;
	return extraSec * WageOf(unit) <= d0 * ((w.def is null) ? 0.f : w.def.costM);
}

// PAYING BACK THE STALL INTERRUPT (army.as carries the ledger; this is the
// only half that spends). The frame this unit abandoned is standing with
// nothing bound to it, and the finish-before-founding block below cannot reach
// it: that one only ever looks for an orphan of the def the market JUST
// picked, and the market does not pick the plant again -- the ledger reads it
// as committed, so the next election buys an LLT beside him instead
// (apexearth: "makes a solar, and then decides to make an LLT instead of going
// back to the factory").
//
// A Guard on the frame, not a build task: a build order needs a free square
// and the frame is standing on the only one that matters -- the same shape
// Take() and the adoption block use. Held for as long as the frame has left to
// run at one pair of hands.
IUnitTask@ StallDebtPay(CCircuitUnit@ unit)
{
	CCircuitUnit@ frame = StallDebtFrame(unit);
	if ((frame is null) || (frame.circuitDef is null))
		return null;
	float done = frame.GetHealthPercent();
	if (done < 0.f)
		done = 0.f;
	else if (done > 1.f)
		done = 1.f;
	const float left = frame.circuitDef.costM * (1.f - done);
	const int hold = int(left / Requests::DRAIN) + 10;
	// join-arrive: the frame this hand abandoned, nobody else on it
	IUnitTask@ res = aiBuilderMgr.Enqueue(TaskB::Guard(
			Task::Priority::NORMAL, frame, false, hold * SECOND));
	if (res is null)
		return null;   // the row stands: he owes it at the next election too
	StallDebtSettle(unit);
	const AIFloat3 fp = frame.GetPos(ai.frame);
	AiLog(Factory::T() + "apex: stall-debt paid " + unit.circuitDef.GetName()
		+ " #" + unit.id + " -> " + frame.circuitDef.GetName()
		+ " done=" + formatFloat(done, "", 0, 2)
		+ " at=" + int(fp.x) + "," + int(fp.z)
		+ " (paid=" + DebtPaid() + " dropped=" + DebtDropped() + ")");
	return res;
}

int gMexupNullLogAt = 0;

// A second copy of a plant we own prices zero (the forwarding ruling), and
// the executor refuses it below. The proposers ask this first: the super
// want offered a second T2 air plant 454 times in one game, hoisted past
// the lottery each time, refused each time, and every hand that drew it
// fell to its second pick while the nano wants went unbuilt.
bool PlantCopyRefusable(int d)
{
	if (!Catalog::ValidId(d) || Catalog::gMobile[d])
		return false;
	return (Catalog::gBuildsList[d].length() > 0)
		&& !UnlocksProduct(d)
		&& (ComCountOf(d, CS_FINISHED) + ComCountManned(d, CS_FRAMED | CS_ORDERED) >= 1)
		&& (DupBpSubstMul(d) < 1.f)
		&& !CopyWaived(d) && !MoveWaived(d) && !PadCopyPriced(d);
}

int gRezSiteRefused = 0;
// apex-patch (local) 104: THE BASE LAID OUT AROUND ITS SHELLED-FRONT SHIELDS (user 2026-12-11: "at the front facing
// edge of the shield, strongest defenses should be placed. could also put some aa, an, factories and long range
// cannons behind and side of the shield"). A shelled dome is a standing shield of ours in range of an enemy long-range
// gun we know of (patch 103's defs). Each has three edge slots (0.7 of its radius toward their base) and three rear
// and side slots. A ground gun ordered within 1.5 radii of one goes to its nearest free edge slot; AA, an anti-nuke,
// one of our long-range cannons or a plant (not the first, not floating) ordered where their guns reach goes to the
// nearest free rear or side slot within apex_shield_lay_r. Moves only what is already being built.
// ACCEPTED: an anti-nuke moved forward can leave some of the base outside its cover; our cannon behind a dome reaches
// a little less far; guns in the fog count once seen.
int gSlyAt = -999999, gSlyLogAt = 0;
array<AIFloat3> gSlyDome;
array<float> gSlyR;
array<AIFloat3> gSlyF;
bool SlyOn()
{
	return ai.GetTunable("apex_shield_layout", TUNE_SHIELD_LAYOUT) > 0.f;
}
bool SlyInReach(const AIFloat3& in slyP)
{
	for (uint slyK = 0; slyK < gShFDefs.length(); ++slyK) {
		CCircuitDef@ slyCd = Catalog::Def(gShFDefs[slyK]);
		if (slyCd is null)
			continue;
		if (ai.CountEnemyDefNear(slyCd.id, slyP, Catalog::gMaxRange[gShFDefs[slyK]]) > 0)
			return true;
	}
	return false;
}
void SlyDomes()
{
	if (ai.frame - gSlyAt < 5 * SECOND)
		return;
	gSlyAt = ai.frame;
	gSlyDome.resize(0);
	gSlyR.resize(0);
	gSlyF.resize(0);
	if (!gShFDefsOk) {
		gShFDefsOk = true;
		for (int slyK = 1; slyK <= Catalog::gDefCount; ++slyK)
			if (IsSuperWeapon(slyK) && !Catalog::gStock[slyK])
				gShFDefs.insertLast(slyK);
	}
	const AIFloat3 slyFoe = Front::FoeAnchor();
	if (!OnMap(slyFoe))
		return;
	for (uint slyI = 0; (slyI < gProtPos[PROT_SHIELD].length()) && (slyI < gProtDefId[PROT_SHIELD].length()); ++slyI) {
		const AIFloat3 slyP = gProtPos[PROT_SHIELD][slyI];
		const int slyD = gProtDefId[PROT_SHIELD][slyI];
		if (!OnMap(slyP) || (slyD <= 0) || (slyD > Catalog::gDefCount))
			continue;
		const float slyR = Catalog::gShieldR[slyD];
		if ((slyR < 100.f) || !SlyInReach(slyP))
			continue;
		AIFloat3 slyF = slyFoe - slyP;
		slyF.y = 0.f;
		if (slyF.SqLength2D() < 1.f)
			continue;
		slyF.SafeNormalize2D();
		gSlyDome.insertLast(slyP);
		gSlyR.insertLast(slyR);
		gSlyF.insertLast(slyF);
	}
}
bool SlySlot(uint slyI, bool slyEdge, const AIFloat3& in slyNear, AIFloat3& out slyAt)
{
	slyAt = slyNear;
	const AIFloat3 slyP = gSlyDome[slyI];
	const float slyR = gSlyR[slyI];
	const AIFloat3 slyF = gSlyF[slyI];
	const AIFloat3 slyL(-slyF.z, 0.f, slyF.x);
	float slyBest = 1e9f;
	bool slyOk = false;
	for (int slyK = 0; slyK < 3; ++slyK) {
		const float slyS = (slyK == 0) ? 0.f : ((slyK == 1) ? 1.f : -1.f);
		AIFloat3 slyQ;
		if (slyEdge)
			slyQ = slyP + slyF * (0.7f * slyR) + slyL * (0.4f * slyS * slyR);
		else if (slyK == 0)
			slyQ = slyP - slyF * (0.45f * slyR);
		else
			slyQ = slyP + slyL * (0.6f * slyS * slyR) - slyF * (0.1f * slyR);
		if (!OnMap(slyQ))
			continue;
		array<CCircuitUnit@>@ slyNb = ai.GetOwnStructsNear(slyQ, 80.f);
		if ((slyNb !is null) && (slyNb.length() > 0))
			continue;
		const float slyDd = slyQ.distance2D(slyNear);
		if (slyDd < slyBest) {
			slyBest = slyDd;
			slyAt = slyQ;
			slyOk = true;
		}
	}
	return slyOk;
}
void SlyMove(Want@ w)
{
	if (!SlyOn() || (w.def is null) || w.def.IsMobile() || !OnMap(w.pos))
		return;
	const int slyD = int(w.def.id);
	int slyMode = 0;   // 1 = a dome's edge, 2 = behind or beside it
	if (w.kind == WK_PROTECT) {
		if (w.posted || (w.refill >= 0))   // review 104: a hoist's own post or a refill keeps its ground
			return;
		if (Catalog::gShield[slyD] || Catalog::gRadar[slyD] || Catalog::gJammer[slyD] || (Catalog::gSurfT[slyD] <= 0.01f))
			return;
		slyMode = 1;
	} else if (w.kind == WK_AIRDEF) {
		slyMode = 2;
	} else if (w.kind == WK_SUPER) {
		if (Catalog::gAntiNuke[slyD] || (IsSuperWeapon(slyD) && !Catalog::gStock[slyD]))
			slyMode = 2;
	} else if (w.kind == WK_PLANT) {
		if (!Catalog::gFloater[slyD] && (Factory::gFacUnits.length() > 0))
			slyMode = 2;
	}
	if (slyMode == 0)
		return;
	SlyDomes();
	if (gSlyDome.length() == 0)
		return;
	if ((slyMode == 2) && !SlyInReach(w.pos))
		return;
	// review 104: AA and an anti-nuke are sited for what they cover; they move only a short way, so the cover stays
	float slyLim = ai.GetTunable("apex_shield_lay_r", TUNE_SHIELD_LAY_R);
	if (w.kind == WK_AIRDEF)
		slyLim = 0.5f * Catalog::gMaxRange[slyD];
	else if (Catalog::gAntiNuke[slyD])
		slyLim = 500.f;
	int slyBest = -1;
	float slyBestD = 1e9f;
	AIFloat3 slyBestAt = w.pos;
	for (uint slyI = 0; slyI < gSlyDome.length(); ++slyI) {
		const float slyDd = w.pos.distance2D(gSlyDome[slyI]);
		const float slyCap = (slyMode == 1) ? (1.5f * gSlyR[slyI]) : (slyLim + gSlyR[slyI]);
		if ((slyDd > slyCap) || (slyDd >= slyBestD))
			continue;
		AIFloat3 slyAt;
		if (!SlySlot(slyI, slyMode == 1, w.pos, slyAt))
			continue;
		if ((slyMode == 2) && (slyAt.distance2D(w.pos) > slyLim))   // review 104: the slot itself within the limit
			continue;
		slyBest = int(slyI);
		slyBestD = slyDd;
		slyBestAt = slyAt;
	}
	if (slyBest < 0)
		return;
	if (ai.frame >= gSlyLogAt) {
		gSlyLogAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: shield-lay t=" + ai.teamId + " kind=" + w.kind + " def=" + w.def.GetName()
			+ " from=" + int(w.pos.x) + "," + int(w.pos.z) + " to=" + int(slyBestAt.x) + "," + int(slyBestAt.z)
			+ " dome=" + int(gSlyDome[uint(slyBest)].x) + "," + int(gSlyDome[uint(slyBest)].z));
	}
	w.pos = slyBestAt;
}

// apex-patch (local) 143: the wave's counters, logged every 30 s while the cap binds
int gNwLogAt = 0;
int gNwJoined = 0;
int gNwRefused = 0;

// apex-patch (local) 218: the front door. An outpost's hand places its economy wants at the outpost (outpost_grow.as); a home hand takes
// none inside a staffed outpost's area. Every other call is the executor below, untouched, and with apex_outpost_grow 0 every call is.
IUnitTask@ ExecuteWant(CCircuitUnit@ unit, Want@ w)
{
	if ((unit !is null) && (w !is null) && OgrOn()) {
		bool exHandled = false;
		IUnitTask@ exTask = OgrRoute(unit, w, exHandled);
		if (exHandled)
			return exTask;
	}
	IUnitTask@ exOut = ExecuteWantBody(unit, w);
	// 218 review: Take folds a plant or energy ask onto a live request of the same def anywhere; a home hand does not walk to an outpost's
	if ((exOut !is null) && (unit !is null) && (w !is null) && OgrOn() && OgrWantKind(w) && OgrHomeStrays(unit, exOut))
		return null;
	return exOut;
}

IUnitTask@ ExecuteWantBody(CCircuitUnit@ unit, Want@ w)
{
	SeaWorkNote(unit, w);   // apex-patch (local) 145
	// apex-patch (local) 126: an Isthmus island outpost goes exactly where it was priced: the defence siting (def swap,
	// DefSitePick, OffAllyBuildings, interior and grave rules, spread, ferry) would push it off a 150-220 island.
	// The want object itself is tested: gExecWhy is set only by decide.as and stays stale for other callers.
	if ((w is gIlLast) && (w.def !is null) && OnMap(w.pos))
		return Requests::Take(unit, w.def, (w.kind == WK_PLANT) ? Task::BuildType::FACTORY
				: ((w.kind == WK_SENSE) ? Task::BuildType::RADAR : Task::BuildType::DEFENCE),
				Task::Priority::NORMAL, w.pos, (w.kind == WK_PLANT) ? 300.f : 48.f, 0.f);
	if ((w is gIplLast) && (w.kind == WK_AIRDEF) && (w.def !is null) && OnMap(w.pos))   // apex-patch (local) 228: the plateau's anti-air goes exactly where it was sited (a plateau extractor takes the extractor path below)
		return Requests::Take(unit, w.def, Task::BuildType::DEFENCE, Task::Priority::NORMAL, w.pos, 48.f, 0.f);
	if ((w is gIsbLast) && (w.def !is null) && OnMap(w.pos))   // apex-patch (local) 198: a beach turret goes exactly where it was sited (as the island items); decide.as books the order
		return Requests::Take(unit, w.def, Task::BuildType::DEFENCE, Task::Priority::NORMAL, w.pos, 48.f, 0.f);
	if ((w is gSjLast) && (w.def !is null) && OnMap(w.pos))   // apex-patch (local) 132: beside the partner's yard spot
		return Requests::Take(unit, w.def, Task::BuildType::FACTORY, Task::Priority::NORMAL, w.pos, 400.f, 0.f);
	if ((w.def !is null) && (w.kind != WK_RECLAIM) && (w.kind != WK_ASSIST) && PlotImportant(int(w.def.id)))
		NotePlantAsk(int(w.def.id), w.gain, w.value);
	// Never on a wreck our rez bots are raising: the engine's builder reclaims
	// a wreck in its way, and a rebuild ate a fusion five rez bots had at 60%.
	if ((w.def !is null) && !w.def.IsMobile() && (w.kind != WK_RECLAIM) && (w.kind != WK_ASSIST)
		&& OnMap(w.pos))
	{
		const float foot = Lattice::FootPitch(int(w.def.id));
		if ((ai.GetWreckValueAt(w.pos, foot) > 0.f)
			&& Builder::RezWorkingNear(w.pos, foot))
		{
			if ((++gRezSiteRefused % 10) == 1)
				AiLog("apex: rez-site refused t=" + ai.teamId + " " + w.def.GetName()
					+ " at=" + int(w.pos.x) + "," + int(w.pos.z) + " n=" + gRezSiteRefused);
			return null;
		}
	}
	SlyMove(w);   // apex-patch (local) 104: around the shelled-front shields, before adoption matches the position
	// FINISH BEFORE FOUNDING, for EVERY static kind. The adoption block used
	// to sit below the branches that return early, so mex, mexup, tech, nano,
	// sense and protect never reached it -- their orphans rotted while fresh
	// sites opened beside them.
	if ((w.def !is null) && !w.def.IsMobile()
		&& (w.kind != WK_RECLAIM) && (w.kind != WK_ASSIST))
	{
		const double _tOr = Perf::T0();
		IUnitTask@ orph0 = Requests::OrphanOf(w.def);
		Perf::Add("xw.orph", _tOr);
		if ((orph0 !is null) && !Requests::StandsInFor(w.def, w.pos, orph0.GetBuildPos()))
			@orph0 = null;
		if ((orph0 !is null) && YardRefuse(unit, w.def, orph0.GetBuildPos()))   // apex-patch (local) 163 review: a refused hand adopts no wet yard
			@orph0 = null;
		if ((orph0 !is null) && !BgAdoptOk(unit, w.def, orph0.GetBuildPos()))   // apex-patch (local) 203: a cannon order only where this hand may stand
			@orph0 = null;
		const bool xfClaim = (orph0 !is null) && (w.kind == WK_MEX) && ExpandFarOn()
				&& (orph0.target is null);
		if ((orph0 !is null) && (xfClaim ? ExpandFarAdoptOrphan(unit, w, orph0)
				: AdoptWorthDetour(unit, w, orph0.GetBuildPos(), Requests::Progress(orph0)))) {
			if (xfClaim)
				ExpandFarHoldNote(unit, orph0.GetBuildPos());
			if (Requests::OrderReleaseOn()) {
				const int oli = Requests::LiveIndex(orph0);
				if ((oli >= 0) && Requests::AbandonedAt(uint(oli)))
					Requests::NoteOrderRelease(orph0, Requests::gLiveAt[oli], "adopt", Requests::ORL_ACT);
			}
			return orph0;
		}
		const double _tPe = Perf::T0();
		CCircuitUnit@ pf0 = Requests::PendAnyOfDef(w.def, unit.GetPos(ai.frame));
		Perf::Add("xw.pend", _tPe);
		if ((pf0 !is null) && Requests::StandsInFor(w.def, w.pos, pf0.GetPos(ai.frame))
			&& BgAdoptOk(unit, w.def, pf0.GetPos(ai.frame))   // apex-patch (local) 203
			&& (Builder::ThreatFor(unit, pf0.GetPos(ai.frame))
				<= Builder::CON_THREAT_VETO)
			&& AdoptWorthDetour(unit, w, pf0.GetPos(ai.frame),
				pf0.GetHealthPercent()))
		{
			float done0 = pf0.GetHealthPercent();
			if (done0 < 0.f)
				done0 = 0.f;
			else if (done0 > 1.f)
				done0 = 1.f;
			const float left0 = w.def.costM * (1.f - done0);
			const int hold0 = int(left0 / Requests::DRAIN) + 10;
			// join-arrive: a standing frame with no request, nobody else on it
			IUnitTask@ g0 = aiBuilderMgr.Enqueue(TaskB::Guard(
					Task::Priority::NORMAL, pf0, false, hold0 * SECOND));
			if (g0 !is null) {
				AiLog(Factory::T() + "apex: frame-adopt " + w.def.GetName()
					+ " done=" + formatFloat(done0, "", 0, 2)
					+ " at=" + int(pf0.GetPos(ai.frame).x)
					+ "," + int(pf0.GetPos(ai.frame).z));
				return g0;
			}
		}
	}
	// THE DOOR. His stated laws, checked where the metal is spent -- a logged
	// backstop, never the mechanism: the pricing above is supposed to make
	// these fire ZERO times, and the audit asserts exactly that. Placed AFTER
	// the adoption block so finishing a standing frame is never refused.
	// Law 1: no founding a copy of a plant we already run (the escape is a
	// substitute that cannot exist -- see DupBpSubstMul).
	if ((w.def !is null) && (w.kind != WK_RECLAIM) && (w.kind != WK_ASSIST)
		&& PlantCopyRefusable(int(w.def.id)))
	{
		AiLog("apex: INVARIANT plant-copy refused t=" + ai.teamId + " "
			+ w.def.GetName()
			+ " fin=" + ComCountOf(int(w.def.id), CS_FINISHED)
			+ " coming=" + ComCountManned(int(w.def.id), CS_FRAMED | CS_ORDERED));
		return null;
	}
	if ((w.def !is null) && !w.def.IsMobile()
		&& (w.kind != WK_RECLAIM) && (w.kind != WK_ASSIST)
		&& (Catalog::gBuildsList[int(w.def.id)].length() > 0)
		&& !UnlocksProduct(int(w.def.id))
		&& (ComCountOf(int(w.def.id), CS_FINISHED)
			+ ComCountManned(int(w.def.id), CS_FRAMED | CS_ORDERED) >= 1)
		&& (DupBpSubstMul(int(w.def.id)) < 1.f))
	{
		AiLog("apex: copy waived t=" + ai.teamId + " " + w.def.GetName()
			+ " overflow=" + int(OverflowM()));
		NoteCopyWaived(int(w.def.id));
	}
	// A metal-field extractor (want_mex.as ProposeFieldMex) executes as a converter: no spot, placed where a converter
	// is. Every reader after it sees a converter, which keeps the shared extractor offer open to the other hands (kept
	// as an extractor, 11-10 release, the hands lost it: 18 vs 34 extractors at 12 min); the opening reads it as its
	// extractor step (decide.as fieldMexDone).
	if ((w.kind == WK_MEX) && (w.spotId < 0) && (w.def !is null) && FieldMexOn())
		w.kind = WK_CONVERT;
	if (w.kind == WK_MEX) {
		// Help the one already going before opening another, exactly as every
		// other build type does -- the metal path used to skip this rung.
		IUnitTask@ jm = Requests::JoinSpot(unit, w.def, w.pos);
		if (jm !is null) {
			ExpandFarHoldNote(unit, jm.GetBuildPos());
			return jm;
		}
		// TaskB::Spot, not Common: CBMexTask::Execute refuses to issue the
		// build order unless IsOpenSpot(spotId) holds, and Common leaves
		// spotId at -1 (measured: one decide, then a game-long freeze).
		IUnitTask@ t = aiBuilderMgr.Enqueue(TaskB::Spot(Task::BuildType::MEX,
				Task::Priority::NORMAL, w.def, w.pos, w.spotId));
		if (t !is null) {
			LedgerClaim(w.spotId, w.pos, aiEconomyMgr.GetMexSpotIncome(w.spotId));
			const AIFloat3 uAt = unit.GetPos(ai.frame);
			const float sp = Catalog::gSpeed[int(unit.circuitDef.id)];
			ExpandFarNoteExec(w.pos, XfPOpen(w.spotId, (sp > 1.f) ? uAt.distance2D(w.pos) / sp : 60.f),
					ExpandFarRoadRisk(uAt, w.pos));
			ExpandFarHoldNote(unit, t.GetBuildPos());
		}
		return t;
	}
	if (w.kind == WK_MEXUP) {
		IUnitTask@ ju = Requests::JoinSpot(unit, w.def, w.pos);
		if (ju !is null)
			return ju;
		IUnitTask@ mu = aiBuilderMgr.Enqueue(TaskB::Spot(Task::BuildType::MEXUP,
				Task::Priority::NORMAL, w.def, w.pos, w.spotId));
		if ((mu is null) && (ai.frame >= gMexupNullLogAt)) {
			gMexupNullLogAt = ai.frame + 5 * SECOND;
			AiLog("apex: mexup-null t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
				+ " " + w.def.GetName() + " spot=" + w.spotId + " at=" + int(w.pos.x) + "," + int(w.pos.z)
				+ " canBuild=" + (unit.circuitDef.CanBuild(w.def) ? 1 : 0));
		}
		return mu;
	}
	if (w.kind == WK_TECH) {
		IUnitTask@ jt = JoinBig(unit, w);
		if (jt !is null)
			return jt;
		// Probed last: the C++ reach-safe veto marks refused ground, and a
		// deterministic site would otherwise be re-elected into it forever.
		// A FLOATING plant keeps the water it was priced against -- the
		// spot-clearance and exit-lane nudges walk the base axis and would
		// put an advanced shipyard inland, the same exemption ProposePlant
		// already makes for the T1 one.
		const AIFloat3 tAt = Catalog::gFloater[int(w.def.id)]
				? w.pos
				: PlantNudge(w.def, Catalog::Def(int(unit.circuitDef.id)), w.pos);
		return Requests::Take(unit, w.def, Task::BuildType::FACTORY,
				Task::Priority::NORMAL, tAt, 256.f, 0.f);
	}
	if ((w.kind == WK_PROTECT) || (w.kind == WK_SENSE)
		|| (w.kind == WK_AIRDEF)) {
		// his 10-14: the refill raises demand at the gap; the type and site nets still choose
		const bool refillW = RefillLive(w.refill);
		if (refillW)
			RefillNoteWon();
		if (!(w.posted && HfKeepWhy(gExecWhy)))   // apex-patch (local) 108f: a posted heavy or leak tower keeps its type
			@w = DefTypePick(w, unit);
		// THE chokepoint, not the proposers: three separate PROT_DEF gain
		// branches each carried their own ValueOf-and-continue, and gating
		// two of them still let claws through (measured three times).
		// Whatever proposes, nothing EXECUTES ground defence on the quiet
		// rear.
		// Classify by the DEF, not spotId: the defence branches store the
		// CLUSTER id in spotId, so a PROT_DEF compare only caught cluster 4
		// -- claws sailed past this gate on every other cluster (three
		// "airtight" runs, measured 2026-08-23). A ground-shooting weapon
		// is ground defence wherever it points; AA (air-only threat) stays
		// allowed, matching the audit's mDefAA split.
		const bool groundDef = (w.def !is null)
				&& (Catalog::gSurfT[int(w.def.id)] > 0.01f);
		// apex-patch (local) 207: the last check for a T1 heavy tower from a T1 hand once the bot has a T2 builder (a
		// posted heavy or leak tower keeps its type above). Helping a frame of its class already rising nearby stays allowed.
		const bool t1hRef = groundDef && T1hRefuses(int(w.def.id), Catalog::BuildsOf(int(unit.circuitDef.id)));
		if (t1hRef) {
			const int t1hCls = OtClass(int(w.def.id));
			bool t1hHelp = false;
			if ((t1hCls != 0) && OneTurretOn()) {
				OtScan();
				t1hHelp = OtRises(t1hCls, w.pos);
			}
			if (!t1hHelp) {
				T1hNote(int(w.def.id), unit, true);
				return null;
			}
		}
		const bool isT2 = groundDef && !T1Tower(int(w.def.id));
		if (isT2)
			++gGunT2Exec;
		if (groundDef)
			AiLog("apex: prot-exec t=" + ai.teamId + " def=" + w.def.GetName()
					+ " depth=" + (gPfRimOk ? int(PfHullRadius() - w.pos.distance2D(gPfMid)) : -9999)
					+ " hull=" + int(PfHullRadius())
					+ " role=" + (gEcoRole ? 1 : 0)
					+ " danger=" + (EcoDangerNear() ? 1 : 0)
					+ " streak=" + gEcoDangerStreak);
		const int bt = (w.spotId == PROT_RADAR) ? int(Task::BuildType::RADAR)
				: ((w.spotId == PROT_DEF) || (w.spotId == PROT_SHIELD)
					|| (w.spotId == PROT_AA) || (w.spotId == SPOT_SIGHT))
					? int(Task::BuildType::DEFENCE)
				: (w.spotId == PROT_ANTINUKE) ? int(Task::BuildType::BIG_GUN)
				: int(Task::BuildType::ENERGY);
		// 600, not 300: the defence auction's best site jitters between
		// neighbouring cluster centres as the 2s cache refills, and at 300 the
		// re-elected want missed the standing request next door -- a new task
		// per election, each killing the last (117 tasks, 2 towers, watched).
		// Ground the C++ reach veto has refused is re-probed, not re-taken:
		// a targeting facility was elected into the same unreachable corner
		// 21 times in a row, eating a fifth of the eco seat's elections.
		const AIFloat3 pickAt = groundDef ? DefSitePick(w, unit) : w.pos;
		AIFloat3 sAt = groundDef ? OffAllyBuildings(OffFactoryExit(DefTypeSited(pickAt))) : w.pos;
		// NO GUN IN THE BASE INTERIOR (apexearth 2026-09-19: "imagine you
		// only have 12 towers and six of them are in the center of your
		// base... by the time those towers are defending anything you've
		// already lost half your base"). A gun stands where at least half
		// its reach lies outside the base's hull; deeper in, it covers
		// buildings that are already behind everything it could stop.
		const AIFloat3 askAt = sAt;
		string hit = "";
		if (groundDef && InteriorGunSite(int(w.def.id), sAt)) {
			hit = "interior";
			const AIFloat3 o = DefOutward(int(w.def.id), sAt, askAt);
			if (!OnMap(o)) {
				++gInteriorRefused;
				if (ai.frame >= gNextInteriorLog) {
					gNextInteriorLog = ai.frame + 30 * SECOND;
					AiLog("apex: interior-gun refused t=" + ai.teamId + " "
						+ w.def.GetName() + " at=" + int(sAt.x) + "," + int(sAt.z)
						+ " depth=" + int(PfLocalHullR(sAt, 0.5f * Catalog::gMaxRange[int(w.def.id)])
							- sAt.distance2D(gPfMid)) + " -- " + gInteriorRefused + " refused");
				}
				if (isT2)
					++gGunT2Ref;
				DefRefuseLog(w, sAt, hit, "-", false, false);
				return null;
			}
			sAt = o;
			++gGunRelocInterior;
		}
		// A gun no stronger than one that just died here is not an answer
		// here: the ground is outgunned, and the market goes on to its next
		// want (a stronger gun, or elsewhere). Under apex_live_not_ban only while
		// what killed it still reaches the site, and then as a price.
		if (groundDef && LiveNotBan()) {
			const int gd = int(w.def.id);
			const float gbs = Catalog::BuildSecondsAt(gd, Catalog::gBuildPower[int(unit.circuitDef.id)]);
			if (GraveDangerM(sAt, gd, gbs) > 0.f) {
				hit = (hit == "") ? "grave" : (hit + "+grave");
				++gLnbGraveLive;
				const AIFloat3 b = GraveBestSite(w, unit, sAt, askAt, gbs);
				if (!GraveKeeps(w, unit, b, gbs)) {
					++gLnbGraveDropped;
					++gGunExecGrave;
					if (isT2)
						++gGunT2Ref;
					DefRefuseLog(w, b, hit, "priced", b.distance2D(sAt) > 1.f, false);
					return null;
				}
				if (b.distance2D(sAt) > 1.f) {
					sAt = b;
					++gGunRelocGrave;
					++gLnbGraveMoved;
				}
			} else if (GraveNearAny(sAt, Catalog::gCostM[gd])) {
				++gLnbGraveDead;
			}
		} else if (groundDef && TowerGraveNear(sAt, Catalog::gCostM[int(w.def.id)])) {
			hit = (hit == "") ? "grave" : (hit + "+grave");
			const AIFloat3 b = DefGraveBack(int(w.def.id), sAt, askAt);
			if (!OnMap(b)) {
				++gGunExecGrave;
				if (isT2)
					++gGunT2Ref;
				DefRefuseLog(w, sAt, hit, "-", false, false);
				return null;
			}
			sAt = b;
			++gGunRelocGrave;
		}
		if (groundDef && (ai.GetTunable("apex_def_spread", TUNE_DEF_SPREAD) > 0.f))
			sAt = DefSpread(int(w.def.id), sAt, askAt);
		const bool soleCover = groundDef && InteriorGunGeom(int(w.def.id), sAt)
				&& SoleMexCover(int(w.def.id), sAt);
		if (NearBlockedDef(sAt, int(w.def.id))) {
			const AIFloat3 ask = sAt;
			sAt = ProbedSite(w.def, Catalog::Def(int(unit.circuitDef.id)), sAt);
			// A radar is worth only if it watches the ask; the probe's fallback
			// ring round the eco site does not.
			if ((w.spotId == PROT_RADAR) && (sAt.distance2D(ask) >= Catalog::gRadarR[int(w.def.id)]
					* ai.GetTunable("apex_radar_overlap", TUNE_RADAR_OVERLAP))) {
				AiLog("apex: radar-site refused t=" + ai.teamId + " ask=" + int(ask.x) + "," + int(ask.z)
					+ " probe=" + int(sAt.x) + "," + int(sAt.z));
				return null;
			}
		}
		// The relocations above, past the ground a request folds on (600, below), are priced too.
		if ((sAt.distance2D(pickAt) > 600.f) && !SiteMoveKeeps(w, unit, sAt, false)) {
			if (groundDef) {
				if (isT2)
					++gGunT2Ref;
				DefRefuseLog(w, sAt, (hit == "") ? "moved" : (hit + "+moved"), "-", hit != "", false);
			}
			return null;
		}
		if ((sAt.distance2D(w.pos) > 1.f) && ComLeashed(unit, w, sAt)) {
			++gSmLeash;
			return null;
		}
		AIFloat3 fHome;
		const int fRoute = FerryRoute(unit, w, sAt, fHome);
		if (fRoute == 0) {
			if (groundDef) {
				++gGunExecFerry;
				if (isT2)
					++gGunT2Ref;
				DefRefuseLog(w, sAt, (hit == "") ? "ferry" : (hit + "+ferry"), "-", hit != "", false);
			}
			return null;
		}
		if (t1hRef) {   // apex-patch (local) 207: only helping a rising one, never a new frame (the site is final here)
			bool t1hRise = false;
			IUnitTask@ t1hH = null;
			if (fRoute != 1)
				@t1hH = OtInstead(unit, w.def, sAt, t1hRise, "help");
			if (t1hRise)
				return t1hH;
			T1hNote(int(w.def.id), unit, true);
			return null;
		}
		Requests::gLastWhat = "";
		const int can0 = Requests::gGateRef[Requests::G_CANBUILD];
		const int back0 = Requests::gGateRef[Requests::G_BACKOFF];
		IUnitTask@ sTask = null;
		bool sMade = false;
		if (fRoute == 1) {
			gOtSkip = true;   // apex-patch (local) 173: a gun built at home and flown up is not one of a front's
			@sTask = Requests::Take(unit, w.def, Task::BuildType(bt),
					Task::Priority::NORMAL, fHome, 150.f, SQUARE_SIZE * 16.f);
			gOtSkip = false;
			OtFerryNote(sTask);
			FerryCommit(sTask !is null);
		} else {
			// A hoist's post is distinct by construction (one per gap mex, one
			// per wall slot), so only the same ground is the same request; 600
			// folded a cheap gun onto its neighbour's and refused it "covered".
			Requests::SetRefillAsk(refillW);
			@sTask = Requests::Take(unit, w.def, Task::BuildType(bt),
					Task::Priority::NORMAL, sAt, w.posted ? Requests::SAME_SITE : 600.f,
					SQUARE_SIZE * 16.f, sMade);
			Requests::SetRefillAsk(false);
		}
		if (groundDef && (sTask !is null) && (sTask.buildDef is w.def)) {
			RefillNoteOrder(int(w.def.id), sAt, w.gain);
			if (refillW)
				RefillNoteOrdered();
		}
		if (groundDef) {
			string verdict = Requests::gLastWhat;
			if (verdict == "")
				verdict = (Requests::gGateRef[Requests::G_CANBUILD] > can0) ? "canbuild"
					: (Requests::gGateRef[Requests::G_BACKOFF] > back0) ? "backoff" : "enqueue";
			if (sTask is null) {
				++gGunExecNull;
				if (isT2)
					++gGunT2Ref;
				DefRefuseLog(w, sAt, (hit == "") ? "takeNull" : (hit + "+takeNull"), verdict, hit != "", false);
			} else {
				++gGunExecOk;
				if (isT2)
					++gGunT2Ok;
				// A fold onto other work (concentrate) builds no gun.
				if ((sTask.buildDef is null) || (sTask.buildDef !is w.def))
					++gGunOkOther;
				if (hit != "")
					DefRefuseLog(w, sAt, hit, verdict, true, true);
			}
		}
		if ((w.spotId == SPOT_SIGHT) && (sTask !is null) && sMade)
			Military::JsNoteSightOrder(sAt);
		if (fRoute == 1)
			return sTask;
		if (soleCover && (sTask !is null)) {
			++gInteriorExempt;
			AiLog("apex: interior-gun exempt t=" + ai.teamId + " " + w.def.GetName()
				+ " at=" + int(sAt.x) + "," + int(sAt.z)
				+ " depth=" + int(PfLocalHullR(sAt, 0.5f * Catalog::gMaxRange[int(w.def.id)])
					- sAt.distance2D(gPfMid))
				+ " -- the mex's only cover, " + gInteriorExempt + " exempt");
		}
		// The team hears the order now, not when the frame appears.
		if (sMade && !groundDef)
			PublishSenseClaim(w.spotId, sAt);
		return sTask;
	}
	if (w.kind == WK_SUPER) {
		// A gantry is a factory and goes through the plant's own siting and
		// join; everything else here is a static weapon. BIG_GUN is the
		// engine's own build type for one, which the anti-nuke already used.
		// The mandated air plant is a factory the same way.
		// apex-patch (local): the spend mandate's land factory takes a plant's own lane nudges (a ground plant has a
		// doorway to keep clear, which the air plant and gantry branch below does not check).
		if (w.spotId == SC_SPEND) {
			IUnitTask@ smJoin = JoinBig(unit, w);
			if (smJoin !is null)
				return smJoin;
			const AIFloat3 smNudge = PlantNudge(w.def, Catalog::Def(int(unit.circuitDef.id)), w.pos);
			IUnitTask@ smTake = Requests::Take(unit, w.def, Task::BuildType::FACTORY,
					Task::Priority::NORMAL, smNudge, 256.f, 0.f);
			if ((smTake is null) && FwdOn())   // fix 182: a refused order rests the forward plan 30 s, like a failed site
				gFwdRestUntil = ai.frame + 30 * SECOND;
			if ((smTake is null) && (int(w.def.id) == gSpendMixDef))   // apex-patch (local) 190: copies again for a while
				gSpendMixRestUntil = ai.frame + SPEND_MIX_REST_S * SECOND;
			return smTake;
		}
		if ((w.spotId == SC_GANTRY) || (w.spotId == SC_AIRPLANT)) {
			if (w.spotId == SC_GANTRY)
				NotePlantAsk(int(w.def.id), w.gain, w.value);
			IUnitTask@ jg = JoinBig(unit, w);
			if (jg !is null)
				return jg;
			AIFloat3 ggcAsk = ClearOfLiveFactories(ClearOfSpots(w.pos, 180.f));
			if (w.spotId == SC_GANTRY)   // apex-patch (local) 142: the nudges move a gantry's ask 200 toward the enemy at most
				ggcAsk = GgcMoveBound(w.pos, ggcAsk);
			return Requests::Take(unit, w.def, Task::BuildType::FACTORY,
					Task::Priority::NORMAL, ggcAsk, 256.f, 0.f);
		}
		if (w.spotId == SC_LRPC)
			LrSiteNote(int(w.def.id), w.pos);   // apex-patch (local) 99v
		const int sbt = (w.spotId == SC_HEAVY) ? int(Task::BuildType::DEFENCE)
				: int(Task::BuildType::BIG_GUN);
		AIFloat3 bgSpot = ClearOfSpots(w.pos, 120.f);
		// apex-patch (local) 203: the nudge off the neighbours' spots may carry a cannon past the forward limit or onto a banned place;
		// then it stays where it was priced
		if ((w.spotId == SC_LRPC) && BgOn() && (BgSiteWhy(null, int(w.def.id), bgSpot) != ""))
			bgSpot = w.pos;
		// apex-patch (local) 205: and a launcher's may not be carried into a turret group's reach or onto a banned place
		if ((w.spotId == SC_TACTICAL) && TgpClass(int(w.def.id)) && (TgpNudgeWhy(bgSpot) != ""))
			bgSpot = w.pos;
		return Requests::Take(unit, w.def, Task::BuildType(sbt),
				Task::Priority::NORMAL, bgSpot, 300.f,
				SQUARE_SIZE * 16.f);
	}
	if (w.kind == WK_REPAIR) {
		if ((w.target is null) || (w.target.GetHealthPercent() >= 0.99f))
			return null;
		++gRepWins;
		RepairNote(unit, w.target);
		return aiBuilderMgr.Enqueue(TaskB::Repair(Task::Priority::NORMAL, w.target));
	}
	if ((w.kind == WK_UNIT) || (w.kind == WK_HAND)) {
		// a mobile unit from a builder's own list, built beside it (the engine walks it out like a lab's)
		return Requests::Take(unit, w.def, Task::BuildType::RECRUIT,
				Task::Priority::NORMAL, w.pos, 400.f, SQUARE_SIZE * 8.f);
	}
	if (w.kind == WK_TEETH) {
		return Requests::Take(unit, w.def, Task::BuildType::DEFENCE,
				Task::Priority::LOW, w.pos, 300.f, SQUARE_SIZE * 4.f);
	}
	if (w.kind == WK_ASSIST) {
		if ((gAssistTarget is null) && (gAssistAllyId >= 0) && (w.spotId == gAssistAllyId)) {
			// join-arrive: priced by ProposeUnlockAssist
			IUnitTask@ ga = aiBuilderMgr.Enqueue(TaskB::GuardAlly(Task::Priority::NORMAL,
					gAssistAllyId, w.pos, gAssistGuardS * SECOND));
			if (ga !is null) {
				AllyGuardNote(unit, gAssistAllyId);
				GgcCrewSent(unit, gAssistAllyId);   // apex-patch (local) 142
				AiLog("apex: ally-gantry t=" + ai.teamId + " " + unit.circuitDef.GetName()
					+ " #" + unit.id + " -> " + w.def.GetName() + " #" + gAssistAllyId
					+ " at=" + int(w.pos.x) + "," + int(w.pos.z) + " plan=" + NgName(gPlan)
					+ " hands=" + AllyGuardsOn(gAssistAllyId));
			}
			return ga;
		}
		if ((gDjTarget !is null) && (int(gDjTargetId) == w.spotId) && (int(gAssistTargetId) != w.spotId)) {
			@gAssistTarget = gDjTarget;
			gAssistTargetId = gDjTargetId;
			gAssistGuardS = gDjGuardS;
		}
		if (IsAssistEco(w)) {
			CCircuitUnit@ eb = ai.GetTeamUnit(Id(w.spotId));
			if (eb is null)
				return null;
			@gAssistTarget = eb;
			gAssistTargetId = eb.id;
			gAssistGuardS = w.assistEcoS;
		}
		// The ID, never the handle, decides whether this is still the boss
		// the want priced -- reading .id off a destroyed unit IS the crash
		// this pattern causes (see gAssistTargetId).
		if ((gAssistTarget is null) || (int(gAssistTargetId) != w.spotId))
			return null;
		// A hand that can place the def takes its own order, not a guard: the
		// first to arrive starts the frame instead of trailing the lead's
		// walk. Flyers go ahead only to a safe site.
		if ((w.def !is null) && OnMap(w.pos) && unit.circuitDef.CanBuild(w.def)
			&& !(Catalog::gFlyer[int(unit.circuitDef.id)]
				&& (Builder::SiteHot(w.pos) || Builder::PastFront(w.pos))))
		{
			IUnitTask@ jt = Requests::JoinSpot(unit, w.def, w.pos);
			if (jt !is null) {
				AiLog("apex: assist-own t=" + ai.teamId + " " + unit.circuitDef.GetName()
					+ " #" + unit.id + " -> " + w.def.GetName()
					+ " at=" + int(w.pos.x) + "," + int(w.pos.z)
					+ " workers=" + Requests::Workers(jt));
				if (w.joinPath >= 0)
					Requests::JoinTaken(w.joinPath, unit, jt, jt, w.pos);
				return jt;
			}
		}
		if (!FloorStandOk(unit, gAssistTarget.GetPos(ai.frame)))   // apex-patch (local) 175: the engine would drop it a second later
			return null;
		// join-arrive: priced by its proposer (ProposeUnlockAssist, DefJoinOffer, ProposeAssist, AssistEcoPick)
		IUnitTask@ gt = aiBuilderMgr.Enqueue(TaskB::Guard(Task::Priority::LOW,
				gAssistTarget, false, gAssistGuardS * SECOND));
		if (gt !is null) {
			GuardNote(unit, gAssistTarget);
			if (w.joinPath >= 0) {
				IUnitTask@ bj = JobOfBoss(gAssistTarget);
				if (bj !is null)
					Requests::JoinTaken(w.joinPath, unit, bj, gt, bj.GetBuildPos());
			}
		}
		return gt;
	}
	if ((w.kind == WK_RECLAIM) && (w.spotId == RCM_SPOT)) {
		if (!OnMap(w.pos))
			return null;
		// The wreck's own footprint while the energy bank is full, as EnqueueWreckReclaim does.
		const float sweep = aiEconomyMgr.isEnergyFull ? (SQUARE_SIZE * 12) : Builder::WRECK_RADIUS;
		return aiBuilderMgr.Enqueue(TaskB::Reclaim(Task::Priority::NORMAL, w.pos,
				1000.f, Builder::WRECK_TIMEOUT, sweep, true));
	}
	if (w.kind == WK_RECLAIM) {
		CCircuitUnit@ tgt = w.target;
		if ((tgt is null) || (int(tgt.id) != w.spotId))
			return null;
		if (GantryKept(tgt))
			return null;
		// A condemned unit stands for it -- walking away made the reclaimer
		// chase it across the base (apexearth).
		if (tgt.circuitDef.IsMobile() && !Military::StockQuietUnit(tgt, "reclaim"))
			tgt.CmdMoveTo(unit.GetPos(ai.frame));
		IUnitTask@ rt = aiBuilderMgr.Enqueue(TaskB::Reclaim(Task::Priority::NORMAL, tgt));
		if (rt !is null) {
			const int td = int(tgt.circuitDef.id);
			if (w.retire && !Catalog::gMobile[td])
				NoteDefRetired(td);
			if (!Catalog::gMobile[td] && (ProtClassOf(td) == PROT_DEF)) {
				const AIFloat3 rp = tgt.GetPos(ai.frame);
				AiLog("apex: reclaim-def t=" + ai.teamId + " def=" + tgt.circuitDef.GetName()
					+ " #" + tgt.id + " at=" + int(rp.x) + "," + int(rp.z)
					+ " retire=" + (w.retire ? 1 : 0)
					+ " coverLeft=" + int(DefCoverWithout(td, rp)) + " threat=" + int(ThreatAt(rp))
					+ " have=" + int(DefenceValue()) + " target=" + int(DefenceTarget()));
			}
			// The claim's clock is the eat time (cost/90, the same arithmetic
			// tCost uses) plus a walk pad; expiry frees a dead worker's victim.
			NoteReclaimClaim(tgt.id, unit.id,
					ai.frame + int((60.f + Catalog::gCostM[td] / 90.f) * SECOND),
					tgt, tgt.GetPos(ai.frame));
			if (gReclaimTgt.length() > 1)
				AiLog("apex: reclaim-parallel t=" + ai.teamId
						+ " victims=" + gReclaimTgt.length());
		}
		return rt;
	}
	if (w.kind == WK_NANO) {
		if ((w.spotId == NS_YARD) || (w.spotId == NS_YARDFLOOR)) {
			// apex-patch (local) 183: a yard's minimum may open a site beside the yard while fewer than two rise there, outside
			// patch 143's wave (the full gate); a request already on that ground is joined, not doubled. ACCEPTED: the
			// concentration gate in Take (all live sites against the income's cap) still holds it.
			bool yrMade = false;
			const bool yrOpen = (w.spotId == NS_YARDFLOOR) && OnMap(w.pos) && (YrRising(w.pos) < 2)
					&& (Requests::CoverFor(w.def, w.pos, 64.f) is null);
			return OnMap(w.pos)
					? Requests::Take(unit, w.def, Task::BuildType::NANO,
						Task::Priority::NORMAL, w.pos, 64.f, SQUARE_SIZE * 4.f, yrMade, yrOpen)
					: null;
		}
		// Nanos serve factories and big frames only (apexearth): the
		// hungriest working line or the biggest uncovered build site takes
		// the turret; failing either, it parks beside any factory.
		AIFloat3 slot = w.pos;
		// A floor turret stands at its factory; nothing below re-sites it.
		// A TURRET STANDS WHERE IT WAS PRICED (his 10-21: "we have 100+ turrets around our labs, few around the eco
		// we're building"). Re-sited at the neediest line first, a turret bought for a frame or for the spill went to a
		// plant whenever any line read short: 64 of 114 turrets in a plant's reach at minute 20, 257 of 581 at 30.
		const bool atWork = (w.spotId == NS_SINK) || (w.spotId == NS_FARM) || (w.spotId == NS_SPFRONT);   // apex-patch (local) 249: the front dome's turret stands where it was priced
		bool sited = (((w.spotId == NS_FLOOR) || (w.spotId == NS_LAB)) || atWork) && OnMap(w.pos);
		// The line's pull is priced ONCE, in NeediestLine, so the turret is
		// sited by the same arithmetic that bought it.
		float worst = 0.f;
		bool lineSited = false;
		// THE HELD FRONT LINE FIRST (apexearth: "make nano turrets up there.
		// If we're fighting enemies, we can fight within range of our nano
		// turrets and then get healed while we fight"; his fortification
		// doctrine's fourth point). A pitch behind the guns, one per
		// section -- while no lathe stands or is ordered within this one's
		// reach of the line's centre and the ground is plainly ours.
		// ...and only when the fortification is what priced it; taken first
		// whatever bought the turret, the wall took a starving line's nano.
		if (!sited && (w.spotId == NS_FORT)) {
			AIFloat3 fl;
			float flGuns = 0.f;
			const float bd = Catalog::gBuildDist[int(w.def.id)];
			if ((bd > 1.f) && WallSupportSlot(bd, fl, flGuns)) {
				slot = fl;
				sited = true;
				lineSited = true;
			}
		}
		CCircuitUnit@ lineAt = null;
		string lineName = "wall";
		if (!sited) {
			AIFloat3 lp;
			float ln = 0.f;
			if (LineSiteFor(lp, ln, lineAt)) {
				worst = ln;
				slot = lp;
				sited = true;
				lineSited = true;
				if (lineAt !is null)
					lineName = lineAt.circuitDef.GetName();
				else if (Catalog::Def(gGantryShortDef) !is null)
					lineName = Catalog::Def(gGantryShortDef).GetName() + "(frame)";
			}
		}
		// NEAR THE METAL SINKS (apexearth: "if we are not empty on metal...
		// build nano turrets near the things that are currently spending
		// metal"): a live build site competes under the same bar as the
		// lines -- free flow less the lathe already on it. Bank-gated -- at an empty bank the lathe already outruns
		// income and pre-positioning BP at a sink serves nothing.
		const float mSt = Eco::MStor();
		if ((w.spotId != NS_FLOOR) && (w.spotId != NS_LAB) && (w.spotId != NS_SPFRONT) && (mSt > 1.f) && (Eco::MCur() > mSt
				* ai.GetTunable("apex_nano_sink_bank", TUNE_NANO_SINK_BANK))) {
			// Same hoist as the want side: one free-flow read for the walk.
			const float skFeed = FreeMetalFlow()
					* ai.GetTunable("apex_nano_site_share", TUNE_NANO_SITE_SHARE);
			const float skH = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
			for (uint li = 0; li < Requests::gLive.length(); ++li) {
				IUnitTask@ lt = Requests::gLive[li];
				if ((lt is null) || (lt.buildDef is null))
					continue;
				// BIG SITES ONLY, as the want side prices them: unfiltered,
				// this loop parked turrets at 50-metal MEXES and stole every
				// one a queued lab had asked for (measured: 13 of 14 sinks
				// were armmex/armmakr).
				const int bd3 = int(lt.buildDef.id);
				if (!NanoSinkWorthy(bd3))
					continue;
				array<CCircuitUnit@>@ crew = lt.GetUnits();
				if ((crew is null) || (crew.length() == 0))
					continue;
				const AIFloat3 sp = lt.GetBuildPos();
				if (!OnMap(sp))
					continue;
				// The sink's own metal density converts BP on it into m/s,
				// as the want side prices it.
				const float sdens2 = (Catalog::gBuildTime[bd3] > 1.f)
						? (Catalog::gCostM[bd3] / Catalog::gBuildTime[bd3])
						: (7.f / 80.f);
				float drain = 0.f;
				for (uint ci = 0; ci < crew.length(); ++ci) {
					if (crew[ci] !is null)
						drain += Catalog::gBuildPower[int(crew[ci].circuitDef.id)]
								* sdens2;
				}
				const float ringEat2 = RingBPAt(sp) * sdens2;
				// The crew is SUPPLY, not demand: a frame whose cons already
				// eat the free flow earns nothing from another turret.
				// Priced in the want side's currency (site_share) -- unshared
				// feed here let a sink outbid the line that won the want.
				float u2 = skFeed - drain - ringEat2;
				// Same remaining-life scale as the want side (see
				// want_nano.as): a frame's stream dies at completion, a
				// line's does not.
				{
					const float eat2 = drain + ringEat2;
					const float oneNano2 = 200.f * sdens2;
					float life2 = Catalog::gCostM[bd3]
							/ ((eat2 > oneNano2) ? eat2 : oneNano2);
					float sh2 = life2 / ((skH > 1.f) ? skH : 900.f);
					if (sh2 < 1.f)
						u2 *= sh2;
				}
				// A sink displaces a line only while it is short of hands:
				// with nothing unserved the turret stands where the flow
				// will go later, and a line outlives every frame.
				if ((u2 > worst) && ((u2 > 0.f) || (lineAt is null))) {
					worst = u2;
					slot = sp;
					sited = true;
					lineSited = false;
					AiLog("apex: nano-to-sink t=" + ai.teamId + " at "
							+ lt.buildDef.GetName()
							+ " drain=" + formatFloat(u2, "", 0, 1));
				}
			}
		}
		// Bare big frames (no crew yet) are sites too: "if you're making
		// these fusions or afus somewhere, just go ahead and make nanos
		// beside them." A line already over its share yields to one.
		if (!sited || ((lineAt !is null) && (worst <= 0.f))) {
			for (uint li = 0; li < Requests::gLive.length(); ++li) {
				IUnitTask@ lt2 = Requests::gLive[li];
				if ((lt2 is null) || (lt2.buildDef is null))
					continue;
				const int bd2 = int(lt2.buildDef.id);
				if (!NanoSinkWorthy(bd2))
					continue;
				// Over a served line only the reactor cluster wins: the
				// next one is raised there, a tower frame is raised once.
				if (sited && !BigEcoDef(bd2))
					continue;
				const AIFloat3 sp4 = lt2.GetBuildPos();
				if (OnMap(sp4)) {
					slot = sp4;
					sited = true;
					lineSited = false;
					break;
				}
			}
		}
		if (!sited) {
			float bigCeil = -1.f;
			for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
				CCircuitUnit@ f2 = Factory::gFacUnits[fi];
				if ((f2 is null) || !OnMap(f2.GetPos(ai.frame)))
					continue;
				const float c2 = LineCostCeil(f2);
				if (c2 > bigCeil) {
					bigCeil = c2;
					slot = f2.GetPos(ai.frame);
					sited = true;
				}
			}
		}
		if (!sited)
			return null;
		// Ground the con would let go of on arrival (con-letgo: SiteHot) is
		// not offered: elect, walk, let go, elect the same slot ran every
		// three seconds for minutes after a raid killed the frames there.
		if (Builder::SiteHot(slot) && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)) {
			++gNanoHotRefused;
			if (ai.frame >= gNextNanoHotLog) {
				gNextNanoHotLog = ai.frame + 30 * SECOND;
				AiLog("apex: nano-hot refused t=" + ai.teamId
					+ " at=" + int(slot.x) + "," + int(slot.z)
					+ " total=" + gNanoHotRefused);
			}
			return null;
		}
		if (lineSited)
			AiLog("apex: nano-to-line t=" + ai.teamId
					+ " " + lineName
					+ " net=" + formatFloat(worst, "", 0, 1)
					+ " ring=" + formatFloat(RingBPAt(slot), "", 0, 0)
					+ " src=" + w.spotId);
		// THE SINK'S OWN CENTER IS OCCUPIED GROUND. Every branch above names
		// the factory's or the frame's exact position, so the turret can
		// never stand on it: measured 447 nano executions, FOUR frames ever
		// created, zero finished, in one 37-minute game.
		//
		// PACKED, NOT SCATTERED (apexearth 2026-08-31: "We tend to space our
		// nano turrets too much. They use too much room... nano turrets
		// should prefer to be placed right next to each other"). The old
		// answer put each asker on its own compass spoke 96-192 elmos out and
		// then let an engine search wander 300 further, so a ring of turrets
		// took several times the ground the same lathe needs. Now the walk
		// starts at the cell TOUCHING the anchor's footprint and takes the
		// first one nothing has claimed, which is the definition of packing.
		//
		// The doorway is the only ground it refuses -- and only for a plant
		// whose units roll (see PackSlots).
		const int nAnchor = AnchorDefAt(OnMap(slot) ? slot : w.pos);
		const float nPitch = Lattice::FootPitch(int(w.def.id));
		array<AIFloat3> nPacked;
		{
			const double _tProbe = Perf::T0();
			PackSlots(int(w.def.id), OnMap(slot) ? slot : w.pos,
					nAnchor, 1, nPacked);
			Perf::Add("xw.nanoprobe", _tProbe);
		}
		if (Catalog::ValidId(nAnchor) && (Catalog::gBuildsList[nAnchor].length() > 0))
			NoteNanoDry(nAnchor, nPacked.length() == 0);
		if (nPacked.length() > 0) {
			slot = nPacked[0];
		} else {
			// Every cell in reach is taken. The engine's own search is the
			// fallback, cached as before -- an asker that finds no packed
			// cell must still be able to place somewhere rather than idle.
			const AIFloat3 raw = OnMap(slot) ? slot : w.pos;
			const int nk = (int(raw.x) >> 8) * 4096 + (int(raw.z) >> 8) + 1;
			if ((nk != gNanoSiteKey) || (ai.frame - gNanoSiteAt >= 2 * SECOND))
			{
				gNanoSiteKey = nk;
				gNanoSiteAt = ai.frame;
				const double _tProbe2 = Perf::T0();
				gNanoSite = ai.FindBuildSiteNear(w.def, raw, 300.f);
				Perf::Add("xw.nanoprobe", _tProbe2);
			}
			if (OnMap(gNanoSite))
				slot = gNanoSite;
		}
		// PARALLEL on purpose: the default Take folds every nano ask onto
		// the one standing request -- "burst=1 forever" (requests.as's own
		// measurement) -- the root of every "not enough nanos" report. Each
		// decider opens its OWN slot; FarmSlot's rows make the block
		// rectangular; the income-derived InFlight cap still bounds it.
		bool made = false;
		const AIFloat3 nSlot = OnMap(slot) ? slot : w.pos;
		// COVER MUST BE NARROWER THAN THE PITCH. CoverFor treats any live
		// request of the same def inside `radius` as the same job, so the flat
		// 64 refused every cell a 48-elmo lattice offers next door -- packing
		// and the cover test cannot both be right at the same radius. Half a
		// pitch still folds two asks aimed at one cell, which is all it was
		// ever for; PackSlots is what keeps distinct asks off each other.
		const float nCover = (nPitch > 2.f) ? (nPitch * 0.5f) : 64.f;
		// apex-patch (local) 143: the parallel open only while fewer than the wave are rising; at the cap the normal
		// path joins a rising turret in reach, or claims an idle request, or returns null (the builder takes its next want)
		const uint nwCap = Requests::NanoWaveCap();
		const bool nwOpen = (nwCap == 0) || (Requests::InFlight(w.def) < nwCap);
		IUnitTask@ nFirst = Requests::Take(unit, w.def, Task::BuildType::NANO,
				Task::Priority::NORMAL, nSlot, nCover, 0.f,
				made, nwOpen);
		if (!nwOpen) {
			if (nFirst is null)
				++gNwRefused;
			else if (!made)
				++gNwJoined;
			if (ai.frame >= gNwLogAt) {
				gNwLogAt = ai.frame + 30 * SECOND;
				AiLog("apex: nano-wave t=" + ai.teamId + " live=" + Requests::InFlight(w.def) + " cap=" + nwCap
					+ " waste=" + (BankRich() ? 1 : 0) + " joined=" + gNwJoined + " refused=" + gNwRefused);
			}
		}

		// HOW MANY, NOT WHETHER (apexearth: "the single build request could
		// expand out into 2, 5, 10, 20, whatever we can afford" -- and, on
		// the first draft's flow arithmetic: "your logic of 'each nano
		// absorbs 17.5m/s' is not the right mentality... if we have 2000
		// metal in the bank and we are surplus metal income then just go
		// ahead and make 10 easy"). So: BANKED METAL DIVIDED BY THE PRICE,
		// whenever income runs surplus -- no absorption model, no full-bank
		// gate. The extras stand as unmanned requests adopt-orphan hands to
		// the next askers; the ring bearings keep them off each other's
		// ground. No cap: the bank is the bound and surplus refills it.
		if ((nFirst !is null) && (w.spotId != NS_SPFRONT)) {   // apex-patch (local) 249: exactly the dome's turrets, no bank-wide batch
			const float bankN = Eco::MCur();
			if (Eco::MInc() > Eco::MPull()) {
				const float perM = Catalog::gCostM[int(w.def.id)];
				int wantN = int((bankN / ((perM > 1.f) ? perM : 200.f)) + 0.5f);
				wantN -= int(Requests::InFlight(w.def));
				// apex-patch (local) 143: the extras are bounded by the wave as well as by the bank
				if ((nwCap > 0) && (wantN > int(nwCap) - int(Requests::InFlight(w.def))))
					wantN = int(nwCap) - int(Requests::InFlight(w.def));
				// A WORK SLICE, NOT A NANO CAP: each Take below is a ledger
				// collision scan, and a rich bank asked for 100+ in ONE
				// execution -- exec.knano measured 11.7ms per call, the
				// single largest exec cost. Executions recur (56/min in the
				// same game), InFlight subtracts what stands, so the bank
				// still converts to the same request total within seconds --
				// the work just stops landing inside one sim frame.
				if (wantN > 16)
					wantN = 16;
				if (wantN > 1) {
					int opened = 0;
					// ACROSS EVERY LINE, NOT ONE RING (his watch at 46m: one
					// cluster of 217 turrets, bare gantries, batch +1 with
					// covered=662 and tooFar=77k -- the extras all aimed at
					// one site whose 8 spokes fill instantly). Round-robin
					// over the standing factories, each asked ONCE for the
					// packed cells beside it: one lattice walk per line
					// rather than one per turret, because a walk per turret
					// re-scans the same rings and that is the bulk-in-one-
					// frame shape the frame budget forbids.
					const double _tBatch = Perf::T0();
					const uint nFacs = Factory::gFacUnits.length();
					// A short gantry frame is one more line, after the standing ones.
					const bool gFrame = GantryShortIsFrame();
					const uint nLines = nFacs + (gFrame ? 1 : 0);
					int left = wantN - 1;
					const uint lines = (nLines > 0) ? nLines : 1;
					string walkLog = "";
					string lastRef = "";
					// BY UNSERVED SPEND, NOT BY HEAD (apexearth 2026-09-13, on
					// their one gantry under 170 nanos against our six under
					// fewer: "fewer Gantries -- but to better support the
					// gantries we have with nanos"). An equal split handed an
					// idle air plant as much as the working gantry.
					const float bFeed = FreeMetalFlow();
					const float bFloor = LineSpend();
					const float bCeil = LineCeilSum();
					array<float> needK(nLines, 0.f);
					float needSum = 0.f;
					// A gantry under its 50 takes the whole batch.
					const bool gAny = GantryShortSite();
					for (uint fk = 0; fk < nFacs; ++fk) {
						needK[fk] = gAny
								? ((Factory::gFacUnits[fk] is gGantryShort) ? 1.f : 0.f)
								: LineUnserved(Factory::gFacUnits[fk], bFeed, bFloor, bCeil);
						needSum += needK[fk];
					}
					if (gFrame) {
						needK[nFacs] = 1.f;
						needSum += 1.f;
					}
					for (uint fi2 = 0; (fi2 < lines) && (left > 0); ++fi2) {
						AIFloat3 baseK = nSlot;
						int anchorK = nAnchor;
						int askK = left / int(lines - fi2);
						if (fi2 >= nFacs) {
							if (gFrame) {
								baseK = gGantryShortPos;
								anchorK = gGantryShortDef;
							}
							if (needSum > 0.f)
								askK = left;
						} else {
							CCircuitUnit@ fK = Factory::gFacUnits[fi2];
							if (fK is null)
								continue;
							const AIFloat3 fp = fK.GetPos(ai.frame);
							if (!OnMap(fp))
								continue;
							baseK = fp;
							anchorK = int(fK.circuitDef.id);
							if (needSum > 0.f) {
								if (needK[fi2] <= 0.f)
									continue;
								askK = int(float(wantN - 1) * needK[fi2] / needSum + 0.5f);
								if (askK > left)
									askK = left;
							}
						}
						if (askK < 1)
							askK = 1;
						array<AIFloat3> packK;
						PackSlots(int(w.def.id), baseK, anchorK, askK, packK);
						if (nLines > 0)
							NoteNanoDry(anchorK, packK.length() == 0);
						// No factory standing leaves the anchor at -1.
						walkLog += " " + ((Catalog::Def(anchorK) !is null) ? Catalog::Def(anchorK).GetName() : "-")
								+ ((fi2 >= nFacs) && gFrame ? "(frame)" : "")
								+ ":ask" + askK + "/got" + packK.length()
								+ "/taken" + gNPTaken + "/lane" + gNPLane
								+ "/door" + gNPDoor + "/out" + gNPOut;
						int folded = 0;
						int refused = 0;
						for (uint si2 = 0; si2 < packK.length(); ++si2) {
							if ((nwCap > 0) && (Requests::InFlight(w.def) >= nwCap))   // apex-patch (local) 143
								break;
							bool mk = false;
							IUnitTask@ tk = Requests::Take(null, w.def,
									Task::BuildType::NANO,
									Task::Priority::NORMAL,
									packK[si2], nCover, 0.f, mk, true);
							if (mk) {
								++opened;
								--left;
							} else if (tk !is null) {
								++folded;
							} else {
								++refused;
								lastRef = Requests::gLastWhat;
							}
						}
						walkLog += "/fold" + folded + "/ref" + refused
								+ ((refused > 0) ? (":" + lastRef) : "");
					}
					Perf::Add("xw.nanobatch", _tBatch);
					if ((opened > 0) || (ai.frame >= gNextNanoBatchLog)) {
						gNextNanoBatchLog = ai.frame + 30 * SECOND;
						AiLog("apex: nano batch t=" + ai.teamId
							+ " +" + opened + " want=" + wantN
							+ " over=" + int(OverflowM())
							+ " bank=" + int(bankN) + " armyGap=" + gLineArmyGapN + walkLog);
					}
				}
			}
		}
		return nFirst;
	}
	if (w.kind == WK_GEO) {
		return aiBuilderMgr.Enqueue(TaskB::Spot(Task::BuildType::GEO,
				Task::Priority::NORMAL, w.def, w.pos, w.spotId));
	}
	// An overflowing bank opens PARALLEL sites: the serialized default folds
	// every asker onto one standing request, and one fusion at a time was
	// the 45%-excess bottleneck. parallel skips the fold; the wealth cap
	// (EffectiveCap) still bounds it.
	// ...and a stall opens them too. Overflow is not the only reason to build
	// two things at once: a deficit nothing in flight will cover is the other,
	// and it is the one that mattered, because a stall guarantees the bank is
	// NOT overflowing and so guaranteed the answer was serialized.
	// A deficit AND a bank that covers the rung: the metal is there to feed a second site.
	bool par = (MCostScale() < 1.f)
			|| ((w.kind == WK_ENERGY) && (EnergyDeficitE() > 0.f) && (w.def !is null)
				&& Requests::BankCovers(w.def));
	// ...and OVERFLOWING ENERGY opens them for the one building that exists to
	// absorb it. The test above reads the METAL side only -- MCostScale is a
	// metal stall -- so a converter, whose entire trigger is energy we are
	// throwing away, was serialized to one site at a time exactly when twenty
	// were wanted.
	if ((w.kind == WK_CONVERT) && (gESurplusEma > 1.f))
		par = true;
	// GIANTS MULTIPLY ONLY ON A BANK THAT PAYS FOR ALL OF THEM (apexearth,
	// watching a fusion and two AFUS rise beside 1-2 standing fusions: "it
	// was bad scaling. We would have done better early on without that").
	// The wealth-parallel branch opened big-energy frames the bank could
	// not cover -- 24k of parallel bills on a 14k bank. His own test,
	// applied to the giants: parallel only while the bank could pay the
	// whole in-flight big-energy fleet plus this one outright; otherwise
	// the ask folds onto the frame already rising.
	if (par && (w.kind == WK_ENERGY) && (w.def !is null)
		&& (Catalog::gCostM[int(w.def.id)] >= 2500.f)) {
		float gBill = Catalog::gCostM[int(w.def.id)];
		for (uint gi = 0; gi < ComLen(); ++gi) {
			if (gComState[gi] == CS_FINISHED)
				continue;
			const int gd = gComDef[gi];
			if (!Catalog::ValidId(gd) || Catalog::gMobile[gd])
				continue;
			if ((Catalog::gCostM[gd] >= 2500.f) && (Catalog::gMakeE[gd] >= 400.f))
				gBill += Catalog::gCostM[gd];
		}
		if (Eco::MCur() < gBill)
			par = false;
	}
	// A parallel site of the same def may already stand near this hand or the spot:
	// the join-or-new net decides whether it gets these hands (joinnet.as).
	if (par && ((w.kind == WK_CONVERT) || (w.kind == WK_ENERGY)) && (w.def !is null)) {
		IUnitTask@ jt = JoinOrNew(unit, w.def, w.pos);
		if (jt !is null)
			return jt;
	}
	bool crtd = false;
	// A LATTICE SLOT IS COVERED ONLY BY ITS OWN CELL. Requests::Take joins any
	// live request for the same def inside the cover radius, and at 96 elmos
	// that swallowed every NEIGHBOUR: a converter tiles on 48, so the slot next
	// door was read as "already being built" and the ask became a second worker
	// on the standing site instead of the building beside it. Same-def
	// structures could not be requested closer than 96 apart while a sibling
	// request was live, which is the spacing, not any blast radius.
	const float cell = Lattice::StrideOf(int(w.def.id));
	if (w.kind == WK_ENERGY) {
		// Generators pack beside their own kind, fusion tier included
		// (apexearth: "place those next to each other... fusions belong
		// in the back of the map, furthest from the enemy"). The farm sits in
		// the rear of the base axis, which is that ground.
		const bool floats = Catalog::gFloater[int(w.def.id)] || (Catalog::gSub[int(w.def.id)] && SeaBatchOn());   // apex-patch (local) 262: an underwater generator keeps its wet site too (switch on)
		AIFloat3 slot = floats ? w.pos
				: (gFarmSet ? FarmSlot(int(w.def.id), unit) : BigEnergySite());
		// A DETERMINISTIC SLOT RE-ELECTED INTO REFUSED GROUND IS A DEADLOCK.
		// FarmSlot is a pure function of the farm, so when the C++ reach-safe
		// veto refuses that ground the next election computes the same answer
		// and the task dies again. Tech, plant and super already probe for
		// exactly this reason (see WK_TECH above); energy did not, and it is
		// the one that builds the fusions -- a team can lose every advanced
		// fusion it orders at one position with why=unreach-safe.
		//
		// Probed ONLY when the mark is near this slot, so the farm's packing --
		// generators beside their own kind, in the rear -- is untouched in
		// every other case.
		if ((unit !is null) && !floats && NearBlockedDef(slot, int(w.def.id))) {
			slot = ProbedSite(w.def,
					Catalog::Def(int(unit.circuitDef.id)), slot);
		}
		// A BIG FRAME GOES WHERE THE BUILD POWER IS (apexearth 2026-10-03: "pick
		// eco places for buildings which have good buildpower nearby ... the
		// eco buildings are ill-supported"). The converter branch does the same.
		if ((unit !is null) && !floats && OnMap(slot) && (NanoSinkWorthy(int(w.def.id)) || IdleLatheWorthy(int(w.def.id))))
			slot = LatheSite(w.def, Catalog::Def(int(unit.circuitDef.id)), slot);
		// Cross-def: an elected advsol joins the fusion being built. Not a
		// zero-E rung mid-stall: "make a basic solar" was routed onto a
		// 5,000-E advanced solar and the whole fleet fed it through a
		// three-minute stall.
		if (!(HardEStall() && (Catalog::gCostE[int(w.def.id)] <= 0.f))) {
			IUnitTask@ jt = JoinBigEnergy(unit, w.def);
			if (jt !is null)
				return jt;
		}
		// OFF THE METAL SPOTS, whatever the generator costs and wherever the
		// slot came from: the spot's footprint plus the generator's. w.pos is
		// cleared as well because the stall ladder below falls back to it.
		const float clr = (Catalog::gCostM[int(w.def.id)] > 500.f) ? 150.f : 120.f;
		w.pos = ClearOfSpots(w.pos, clr);
		if (OnMap(slot) && !floats)
			slot = OffFactoryExit(OffAllyExit(ClearOfSpots(slot, clr)));
		// The slot handed over, so a frame that stands elsewhere is traced
		// to the request or to the engine's search, not guessed.
		if (BigEcoDef(int(w.def.id)))
			AiLog("apex: energy-site t=" + ai.teamId + " " + w.def.GetName()
				+ " slot=" + int(slot.x) + "," + int(slot.z)
				+ " ring=" + int(RingBPAt(slot))
				+ " farm=" + int(w.pos.x) + "," + int(w.pos.z));
		IUnitTask@ et = Requests::Take(unit, w.def, Task::BuildType::ENERGY,
				Task::Priority::NORMAL, OnMap(slot) ? slot : w.pos, cell, 0.f,
				crtd, par);
		if (floats && crtd && !par && SeaBatchOn())   // apex-patch (local) 262: a wet generator orders a batch of separate wet sites (not on a rich seat's parallel ask)
			SeaBatchTake(unit, w.def, Task::BuildType::ENERGY, OnMap(slot) ? slot : w.pos, cell,
					int(ai.GetTunable("apex_sea_batch", TUNE_SEA_BATCH)) - 1);
		if (et !is null)
			return et;
		// REFUSED IS NOT "NOTHING TO DO" WHILE WE ARE STALLED. The rung the
		// proposer picked can be unstartable on its own terms -- an advanced
		// solar is strictly serial, a def at its in-flight cap answers "full"
		// -- and the asker then idles through the very stall it was elected to
		// answer (apexearth, watching: the commander "could be making a basic
		// solar" and instead "sits around waiting for the energy situation to
		// get fixed"). So walk down the same ladder the proposer already priced
		// and take the best rung that will actually start. Only while HARD
		// stalled: outside one, the serialization is the rule that stops a base
		// of wind turbines, and a builder with no energy job has other work.
		if (!HardEStall() || (unit is null) || (gEAltFor != int(unit.id)))
			return null;
		// Mid-stall a rung whose energy bill our income cannot pay within its own
		// build is never the answer: this ladder handed a 5,000-E advanced solar
		// to a builder at 57 e/s and the fleet folded onto it for three minutes.
		// The affordable rungs, in the order the energy want ranked them.
		const float stallBP = Catalog::gBuildPower[int(unit.circuitDef.id)];
		for (uint pass = 0; pass < 1; ++pass) {
		for (uint k = 0; k < gEAlt.length(); ++k) {
			const int ad = gEAlt[k];
			if ((w.def !is null) && (ad == int(w.def.id)))
				continue;
			if (Catalog::gFloater[ad] || Catalog::gSub[ad])
				continue;   // apex-patch (local) 262: this fallback sites every rung on land
			if (Catalog::gCostE[ad] > Eco::EInc() * Catalog::BuildSecondsAt(ad, stallBP))
				continue;
			CCircuitDef@ adef = Catalog::Def(ad);
			if (adef is null)
				continue;
			AIFloat3 aslot = gFarmSet ? FarmSlot(ad, unit) : BigEnergySite();
			if (OnMap(aslot) && (NanoSinkWorthy(ad) || IdleLatheWorthy(ad)))
				aslot = LatheSite(adef, Catalog::Def(int(unit.circuitDef.id)), aslot);
			if (OnMap(aslot))
				aslot = ClearOfSpots(aslot, 120.f);
			bool acrtd = false;
			IUnitTask@ at = Requests::Take(unit, adef, Task::BuildType::ENERGY,
					Task::Priority::NORMAL, OnMap(aslot) ? aslot : w.pos,
					Lattice::StrideOf(ad), 0.f, acrtd, par);
			if (at is null)
				continue;
			if (ai.frame >= gNextELadderLog) {
				gNextELadderLog = ai.frame + 10 * SECOND;
				AiLog("apex: e-ladder " + unit.circuitDef.GetName() + " #" + unit.id
					+ " refused " + w.def.GetName() + " mid-stall -> "
					+ adef.GetName());
			}
			return at;
		}
		}
		return null;
	}
	if (w.kind == WK_CONVERT) {
		if (w.spotId == SEA_UP) {   // apex-patch (local) 149: a naval upgrade is built at the site it was priced at
			if (Catalog::gMakeE[int(w.def.id)] > 0.f)
				return Requests::Take(unit, w.def, Task::BuildType::ENERGY, Task::Priority::NORMAL, w.pos, 256.f, 0.f);
			return Requests::Take(unit, w.def, Task::BuildType::CONVERT, Task::Priority::NORMAL, w.pos, 256.f, 0.f);
		}
		// apex-patch (local) 261: a floating or underwater converter keeps the wet site it was priced at, as WK_ENERGY does:
		// no farm slot, probe, lathe pull, spot clearance or lattice batch (all land ground)
		const bool cxWet = Catalog::gFloater[int(w.def.id)] || Catalog::gSub[int(w.def.id)];
		AIFloat3 slot = (gFarmSet && !cxWet) ? FarmSlot(int(w.def.id), unit) : w.pos;
		// The same deadlock the energy branch probes for: the farm slot is
		// deterministic, and a seat whose farm sits past a cliff lost every
		// advanced converter it ordered at one point (27 unreach deaths,
		// zero built, 91% of its energy thrown away).
		if ((unit !is null) && !cxWet && NearBlockedDef(slot, int(w.def.id)))   // apex-patch (local) 261
			slot = ProbedSite(w.def,
					Catalog::Def(int(unit.circuitDef.id)), slot);
		// THE BLOCK GOES WHERE THE LATHE IS (apexearth 2026-10-02: converters
		// "up on a hill" with no turret in reach took minutes while energy
		// spilled). The slot is scored against every nano block, the idle
		// ones first (LatheSite divides by what is already rising there).
		if ((unit !is null) && OnMap(slot) && !cxWet)   // apex-patch (local) 261
			slot = LatheSite(w.def, Catalog::Def(int(unit.circuitDef.id)), slot);
		const AIFloat3 cAt = cxWet ? w.pos : OffFactoryExit(ClearOfSpots(OnMap(slot) ? slot : w.pos, 120.f));   // apex-patch (local) 261
		IUnitTask@ cFirst = Requests::Take(unit, w.def, Task::BuildType::CONVERT,
				Task::Priority::NORMAL, cAt, cell, 0.f, crtd, par);
		// HOW MANY, NOT WHETHER -- the same law the nano burst already uses,
		// with the SURPLUS in place of the bank (apexearth, on the nanos: "the
		// single build request could expand out into 2, 5, 10, 20, whatever we
		// can afford"). The count is arithmetic, not a cap: energy we are
		// failing to convert, divided by what one of these chews, bounded by
		// the metal that pays for them. An advanced converter is 380 metal for
		// 600 e/s at 0.01724 -- 10.3 metal/s, a 37-second payback -- so the
		// bound that binds is nearly always the surplus.
		//
		// ConvCapInFlight is already subtracted, so what is ordered is not
		// asked for twice.
		if (cFirst !is null) {
			const int cvd = int(w.def.id);
			const float capD = Catalog::gConvCapacity[cvd];
			const float perM = Catalog::gCostM[cvd];
			if ((capD > 1.f) && (perM > 1.f)) {
				const float spare = ((gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma) - ConvCapInFlight();
				// WHILE THE BANK IS PINNED, METAL IS THE ONLY REAL BOUND.
				// The surplus EMA is built from `pull`, which is demand and
				// understates the waste by an order of magnitude (see
				// EnergyPinned) -- reading it here capped the burst at one.
				// The energy a converter eats is energy we are demonstrably
				// throwing away, so what it actually costs is 380 metal for
				// 10.3 metal/s, and the bank is what says how many of those
				// we can start. It self-limits twice over: the bank empties,
				// and the pin breaks once enough capacity stands.
				int wantC = EnergyPinned() ? ETA_INF_N : int(spare / capD);
				// ...and never past the storage band: a pinned bank is also
				// what a full band looks like, and it bought converters that
				// could never run (his 8v8: 1,455 converters, 0 storage).
				const int bandN = int(ConvBandLeftE() / capD);
				if (wantC > bandN)
					wantC = bandN;
				// AFFORDABLE AGAINST INCOME, NOT THE INSTANTANEOUS BANK.
				//
				// This read metal.current / price, and we now deliberately run
				// a near-empty bank ("relying on storage is lazy -- make sure
				// spend the metal"), so afford was 0 or 1 and the burst never
				// fired once: measured, `conv batch` 0 times in a whole game
				// while armmmkr held a mean of 1.8 in flight against a cap of
				// 24, and 46-58% of all energy produced was thrown away.
				//
				// A converter is 380 metal returning 10.3 metal/s -- a
				// 37-second payback -- so the honest question is not "is it in
				// the bank" but "can this economy carry it", which is the same
				// seconds-of-economic-power test the defence dominance rule
				// uses. apexearth, on exactly this shape: "once we can afford
				// it we need to build them."
				const float affordM = EcoPowerM()
						* ai.GetTunable("apex_conv_afford_s", TUNE_CONV_AFFORD_S);
				const int afford = int(affordM / perM);
				if (wantC > afford)
					wantC = afford;
				// A WORK SLICE, NOT A CONVERTER CAP. Each Take is a ledger
				// collision scan and the lattice walk has its own budget;
				// executions recur many times a minute and ConvCapInFlight
				// subtracts what stands, so the surplus still converts to the
				// same fleet within seconds -- the work just stops landing
				// inside one sim frame.
				if (wantC > 16)
					wantC = 16;   // two rows of eight (his 2x8 block)
				if (cxWet && crtd && !par && (wantC > 1) && SeaBatchOn() && (w.spotId != CV_FLOOR) && (w.spotId != CV_GUNSTORE)) {   // apex-patch (local) 262: a wet converter orders up to the priced count, at most the batch, as separate wet sites
					const int wbN = int(ai.GetTunable("apex_sea_batch", TUNE_SEA_BATCH));
					SeaBatchTake(unit, w.def, Task::BuildType::CONVERT, cAt, cell, ((wantC < wbN) ? wantC : wbN) - 1);
				}
				if ((wantC > 1) && !cxWet && (w.spotId != CV_FLOOR) && (w.spotId != CV_GUNSTORE)) {   // apex-patch (local) 261: the batch packs land lattice slots   // apex-patch (local) 147: the floor is one at a time; 244: so is a tracked gun store
					const double _tC = Perf::T0();
					array<AIFloat3> packC;
					PackSlots(cvd, cAt, -1, wantC - 1, packC);
					int cOpen = 0;
					for (uint ci = 0; ci < packC.length(); ++ci) {
						bool mkc = false;
						IUnitTask@ ct = Requests::Take(null, w.def, Task::BuildType::CONVERT,
								Task::Priority::NORMAL, packC[ci], cell, 0.f,
								mkc, true);
						if (mkc)
							++cOpen;
					}
					Perf::Add("xw.convbatch", _tC);
					if (cOpen > 0)
						AiLog("apex: conv batch t=" + ai.teamId
							+ " +" + cOpen
							+ " surplus=" + int(gESurplusEma)
							+ " inflight=" + int(ConvCapInFlight())
							+ " cap=" + int(capD));
				}
			}
		}
		return cFirst;
	}
	if (w.kind == WK_STORE) {
		// apex-patch (local) 144: ProposeStore offers storage again (the 2026-08-27 tripwire retired with the ruling)
		const AIFloat3 stAt = OffFactoryExit(ClearOfSpots(w.pos, 120.f));
		return Requests::Take(unit, w.def, Task::BuildType::CONVERT, Task::Priority::NORMAL, stAt, 120.f, 0.f);
	}
	if (w.kind == WK_PLANT) {
		IUnitTask@ jt = JoinBig(unit, w);
		if (jt !is null)
			return jt;
		// A floating plant keeps the water it was priced against -- the
		// spot-clearance nudge walks the base axis and puts a shipyard inland.
		// ...and never in ANOTHER factory's doorway either (his live catch:
		// "a t1 vehicle lab blocked by a T2 vehicle lab").
		const AIFloat3 at = Catalog::gFloater[int(w.def.id)]
				? w.pos
				: (Factory::gFacUnits.length() == 0)
					? FirstPlantSite(w.def, unit, w.pos)
					: PlantNudge(w.def, Catalog::Def(int(unit.circuitDef.id)), w.pos);
		// Told to the team at the order, so the next seat's opening reads it.
		ai.PublishTeamValue("plant" + int(w.def.id), 1.f);
		// No shake: a random jitter throws away the site just chosen.
		return Requests::Take(unit, w.def, Task::BuildType::FACTORY,
				Task::Priority::NORMAL, at, 256.f, 0.f);
	}
	return null;
}

// The first plant: of the lattice cells the builder reaches without walking
// and the factory task takes as handed, the one whose door is the shortest
// walk to the open spots its first constructors will claim. Ties go to the
// nearer cell, then the one further from the mirrored start -- never to a map
// direction, which is what put side B's lab out of reach and on its mex.
AIFloat3 FirstPlantSite(CCircuitDef@ def, CCircuitUnit@ unit, const AIFloat3& in ask)
{
	const int d = int(def.id);
	const int md = int(unit.circuitDef.id);
	const int fd = (Catalog::gFootX[d] > Catalog::gFootZ[d]) ? Catalog::gFootX[d] : Catalog::gFootZ[d];
	const int fm = (Catalog::gFootX[md] > Catalog::gFootZ[md]) ? Catalog::gFootX[md] : Catalog::gFootZ[md];
	const float pitch = Lattice::FootPitch(d);
	const float half = float(fd) * 8.f;
	const float reach = Catalog::gBuildDist[md] + half;
	// Around the site the plant was priced at: around the builder's feet, a commander standing at a far mex
	// founded the base there, 1,600 elmos from the start, and every solar followed (his 11-02 Glacier Pass).
	AIFloat3 from = unit.GetPos(ai.frame);
	if (OnMap(ask) && (from.distance2D(ask) > reach))
		from = ask;
	const float selfBar = float(fd + fm) * 8.f;   // CBFactoryTask's SelfClearance
	const AIFloat3 mirror(float(AiTerrainWidth()) - from.x, 0.f, float(AiTerrainHeight()) - from.z);
	int k = ConsNeedAny(true);
	if (k < 1)
		k = 1;
	CacheSpots();
	array<float> open;   // spots no one of ours has claimed and the enemy does not hold
	array<AIFloat3> openPos;
	for (uint si = 0; si < gAllSpots.length(); ++si) {
		if ((LedgerFind(int(si)) >= 0) || (ai.GetEnemyCostAt(gAllSpots[si], 48.f) > 0.f))
			continue;
		openPos.insertLast(gAllSpots[si]);
	}
	const int n = int(reach / pitch) + 1;
	array<AIFloat3> seen;
	AIFloat3 best(-1.f, 0.f, -1.f);
	float bestS = 0.f, bestD = 0.f, bestM = 0.f;
	int bestF = -1, nCand = 0, nOk = 0;
	for (int j = -n; j <= n; ++j) {
		for (int i = -n; i <= n; ++i) {
			const AIFloat3 c = ai.SnapToLattice(def, from + AIFloat3(float(i) * pitch, 0.f, float(j) * pitch));
			const float dist = from.distance2D(c);
			if (!OnMap(c) || (dist > reach) || (dist < selfBar))
				continue;
			bool dup = false;
			for (uint q = 0; !dup && (q < seen.length()); ++q)
				dup = seen[q].distance2D(c) < 1.f;
			if (dup)
				continue;
			seen.insertLast(c);
			++nCand;
			if (NearBlockedFor(c, d))
				continue;
			const int f = ai.FactorySiteFacing(def, c);
			if (f < 0)
				continue;
			const AIFloat3 door = Brain::FacingDir(f);
			// Our own committed statics in the doorway (ClearExitLane's box).
			bool lane = false;
			ComNear(c, 242.f);
			for (uint q = 0; !lane && (q < gComGrid.hit.length()); ++q) {
				const uint ci = uint(gComGrid.hit[q]);
				if (!Catalog::ValidId(gComDef[ci]) || Catalog::gMobile[gComDef[ci]])
					continue;
				const float rx = gComPos[ci].x - c.x;
				const float rz = gComPos[ci].z - c.z;
				const float ahead = rx * door.x + rz * door.z;
				const float side = rx * door.z - rz * door.x;
				lane = (ahead >= 40.f) && (ahead <= 220.f) && (side > -100.f) && (side < 100.f);
			}
			if (lane)
				continue;
			++nOk;
			const AIFloat3 exit = c + door * half;
			open.resize(0);
			for (uint s = 0; s < openPos.length(); ++s)
				open.insertLast(exit.distance2D(openPos[s]));
			open.sortAsc();
			float score = 0.f;
			for (int q = 0; (q < k) && (q < int(open.length())); ++q)
				score += open[uint(q)];
			const float m = c.distance2D(mirror);
			const bool better = (bestF < 0) || (score < bestS)
					|| ((score == bestS) && ((dist < bestD) || ((dist == bestD) && (m > bestM))));
			if (better) {
				best = c;
				bestS = score;
				bestD = dist;
				bestM = m;
				bestF = f;
			}
		}
	}
	AiLog("apex: firstplant-site t=" + ai.teamId + " " + def.GetName()
		+ " from=" + int(from.x) + "," + int(from.z)
		+ " cand=" + nCand + " ok=" + nOk + " k=" + k
		+ (bestF >= 0 ? (" at=" + int(best.x) + "," + int(best.z) + " facing=" + bestF
			+ " walk=" + int(bestS) + " fromBuilder=" + int(bestD)) : " none -> nudge"));
	if (bestF < 0)
		return PlantNudge(def, Catalog::Def(md), ask);
	return best;
}

// The executor's site nudges for a plant, with the step that moved it named
// when the ask and the order part by more than a cell.
AIFloat3 PlantNudge(CCircuitDef@ def, CCircuitDef@ mover, const AIFloat3& in ask)
{
	const AIFloat3 a = ClearOfSpots(ask, 180.f);
	const AIFloat3 b = ClearOfLiveFactories(a);
	const AIFloat3 c = ClearExitLane(b);
	const AIFloat3 d = OffFactoryExit(c);
	AIFloat3 e = ProbedSite(def, mover, d);
	// The probe can move the site hundreds of elmos after the lane checks ran
	// (a T2 lab landed with its exit against a finished vehicle plant's back),
	// so the ground it picked is checked again.
	for (int k = 0; k < 2; ++k) {
		const AIFloat3 e2 = OffFactoryExit(ClearExitLane(e));
		if (e2.distance2D(e) < 1.f)
			break;
		// Marked, or the engine's nearest legal footprint is the same one again.
		BlockAdd(e, int(def.id));
		const AIFloat3 e3 = ProbedSite(def, mover, e2);
		AiLog("apex: plant-nudge relane t=" + ai.teamId + " " + def.GetName()
			+ " probed=" + int(e.x) + "," + int(e.z)
			+ " -> " + int(e3.x) + "," + int(e3.z));
		e = e3;
	}
	if (e.distance2D(ask) > Lattice::FootPitch(int(def.id)))
		AiLog("apex: plant-nudge t=" + ai.teamId + " " + def.GetName()
			+ " ask=" + int(ask.x) + "," + int(ask.z)
			+ " spots=" + int(a.distance2D(ask))
			+ " facs=" + int(b.distance2D(a))
			+ " lane=" + int(c.distance2D(b))
			+ " exit=" + int(d.distance2D(c))
			+ " probed=" + int(e.distance2D(d))
			+ " to=" + int(e.x) + "," + int(e.z));
	return e;
}


}  // namespace Market
