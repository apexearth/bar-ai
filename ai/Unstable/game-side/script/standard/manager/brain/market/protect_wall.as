namespace Market {

//------------------------------------------------------------------------------
// THE WALL: ground-defence sites are slots on the perimeter of what we own.
//
// apexearth 2026-08-30: "Ideally we create a long wall of towers wrapping
// around our base, joining with any allied tower walls that we have. We'd
// expect the wall to push outwards towards our enemies if we expand outwards,
// so older towers in the back can eventually be reclaimed" -- and explicitly:
// do not build this on the front-line or base-border models.
//
// So the wall is derived from the one thing that is always true: where our own
// buildings stand. The rim (protect_field.as) is the per-bearing hull of our
// assets; the wall is that hull pushed out by a standoff and sampled at tower
// pitch, so filled slots form a contiguous line of fire. A new mex or lab on
// any bearing moves that bearing's rim, and the wall follows on the next
// rebuild -- outward growth for free, and the stranded-tower reclaim
// (want_reclaim.as) retires the guns the wall has grown past.
//
// A bearing an ALLY's base sits beyond is theirs to hold: our wall ends where
// their wall begins, the same cone test the closure ring uses. A bearing that
// runs off the map is a wall already. Slots are QUANTIZED -- the rim reading
// is stepped in 256-elmo increments -- so the wall does not creep a few elmos
// every rebuild and re-elect a builder mid-walk; it stays put until the base
// genuinely outgrows it, then steps outward.
//
// The wall only offers PLACES. What a slot is worth -- stake behind it, the
// wave arriving, cover shortfall, hazard -- is priced by the same auction
// terms as every other candidate (protect_fill.as, DefSiteFill).
//------------------------------------------------------------------------------

array<AIFloat3> gWallP;        // slot positions, perimeter order
// The same points as flat floats. WallAdds is asked once per candidate site of
// every fill and walks all of them; at 64 slots and ~70 sites that is ~4,500
// distance2D method calls a fill, for a compare that is two subtractions.
array<float>    gWallX;
array<float>    gWallZ;
array<float>    gWallThreat;   // position-only senses, cached on the field stamp
array<float>    gWallInfl;     // our own influence at the slot: army AND towers
array<float>    gWallAtk;      // metal of ours lost on this slot's bearing
float           gWallAtkMean = 0.f;
int             gNextWallLog = 0;
float           gWallInflMean = 0.f;
array<float>    gWallCover;
array<float>    gWallHz;
array<float>    gWallSiege;
array<bool>     gWallOpen;     // no standing tower of ours covers this slot
array<bool>     gWallLine;     // slot belongs to the FRONT LINE, not the ring
array<int>      gWallRow;      // line row: 0 teeth/light, 1 mains, 2 support; -1 ring
array<float>    gWallLat;      // signed lateral offset along the line, elmos
array<bool>     gWallAdj;      // a neighbouring slot is already held
int             gWallAdjAt = -999999;   // ...built on first ask per wall stamp
float           gWallAdjPitch = 0.f;
array<float>    gWallR;        // the wall's radius per rim bearing
bool            gWallROk = false;
AIFloat3        gWallMid;      // the hull the wall wraps: the TEAM's when the
                               // blackboard has it, else our own
bool            gWallTeam = false;
array<bool>     gWallWalk;     // per bearing: their ground can walk in here
float           gWallLineRPrev = 0.f;  // last line radius: a quantum of hysteresis
float           gWallDbgLineR = 0.f;   // the line's geometry, for the log
float           gWallDbgMexFwd = 0.f;
float           gWallDbgHalfD = 0.f;
int             gWallDbgLineN = 0;
// THE FRONT LINE (apexearth, watching a 2v2: "I'm expecting a clear line of
// towers across the map"). A ring wraps one base; a front is a LINE: slots
// along the perpendicular to the home->enemy axis, standing at the wall's
// forward radius, running laterally until the map edge or an ALLY'S LANE --
// their line continues ours, which is what joins two allies' walls into one
// front. The ring stays for the flanks and rear the line does not cover.
bool            gWallLineOk = false;
AIFloat3        gWallA;        // the line's anchor point
AIFloat3        gWallF;        // unit home->enemy direction
int             gWallAt = -999999;
const int  WALL_MAX_SLOTS = 96;   // three line rows and the ring
const int  WALL_LINE_ROWS = 3;
const float WALL_QUANT = 256.f;

// WHERE SLOT n SITS ALONG THE WALL. A tight cluster of guns, then a gap, then
// the next cluster -- the average spacing is exactly the old uniform pitch, so
// the wall asks for the same number of guns on the same perimeter; they are
// only grouped (apexearth 2026-09-09: "make clusters of defense all tightly
// packed and then put spacing between each of those clusters"). Inside a
// cluster the guns cover each other, which one pitch apart they do not.
float WallSlotDist(int n, float pitch)
{
	int k = int(ai.GetTunable("apex_wall_cluster", TUNE_WALL_CLUSTER));
	if (k < 1)
		k = 1;
	if (k == 1)
		return float(n) * pitch;
	float tf = ai.GetTunable("apex_wall_cluster_tight", TUNE_WALL_CLUSTER_TIGHT);
	if (tf < 0.05f)
		tf = 0.05f;
	if (tf > 1.f)
		tf = 1.f;
	const int c = n / k;
	const int j = n % k;
	return float(c) * pitch * float(k) + float(j) * pitch * tf;
}

void WallEmitSlot(const AIFloat3& in s, bool line, float expFrac,
		int row = -1, float lat = 0.f)
{
	gWallRow.insertLast(row);
	gWallLat.insertLast(lat);
	const bool open = !PfCoveredAt(s);   // same test, off the tower index
	const float cv = CoverAt(s);
	gWallP.insertLast(s);
	gWallX.insertLast(s.x);
	gWallZ.insertLast(s.z);
	gWallThreat.insertLast(ThreatAt(s));
	gWallInfl.insertLast(ai.GetAllyInflAt(s));
	gWallCover.insertLast(cv);
	gWallHz.insertLast(HazardWith(s, cv));
	gWallSiege.insertLast(SiegeWith(s, cv, expFrac));
	gWallOpen.insertLast(open);
	gWallLine.insertLast(line);
}

// One row of line slots: the row's anchor, then outward each side a pitch at
// a time until the map edge, an ally's lane or the choke's shoulder. False
// once the slot table is full.
bool WallEmitRow(const AIFloat3& in rowA, const AIFloat3& in lat, float pitch,
		float lineHalf, const array<float>& in hx, const array<float>& in hz,
		float expFrac, int row)
{
	WallEmitSlot(rowA, true, expFrac, row, 0.f);
	for (int sideK = -1; sideK <= 1; sideK += 2) {
		for (int k = 1; k <= WALL_MAX_SLOTS; ++k) {
			const float dk = WallSlotDist(k, pitch);
			if ((lineHalf >= 0.f) && (dk > lineHalf))
				break;   // past the choke's shoulder
			const AIFloat3 s = rowA + lat * (dk * float(sideK));
			if (!OnMap(s))
				break;
			bool allyLane = false;
			const float dUs = s.distance2D(gWallMid);
			for (uint m = 0; !allyLane && (m < hx.length()); ++m) {
				if (s.distance2D(AIFloat3(hx[m], 0.f, hz[m])) < dUs)
					allyLane = true;
			}
			if (allyLane)
				break;
			WallEmitSlot(s, true, expFrac, row, dk * float(sideK));
			if (int(gWallP.length()) >= WALL_MAX_SLOTS)
				return false;
		}
	}
	return int(gWallP.length()) < WALL_MAX_SLOTS;
}

void WallPrep()
{
	PfRebuild();
	if (gWallAt == gPfAt)
		return;
	gWallAt = gPfAt;
	gWallP.resize(0);
	gWallX.resize(0);
	gWallZ.resize(0);
	gWallThreat.resize(0);
	gWallInfl.resize(0);
	gWallAtk.resize(0);
	gWallCover.resize(0);
	gWallHz.resize(0);
	gWallSiege.resize(0);
	gWallOpen.resize(0);
	gWallLine.resize(0);
	gWallRow.resize(0);
	gWallLat.resize(0);
	gWallAdj.resize(0);
	gWallROk = false;
	gWallLineOk = false;
	if (!gPfRimOk)
		return;
	const double _tWall = Perf::T0();
	const float lightR = Brain::LightTowerRange();
	const float standoff = lightR
			* ai.GetTunable("apex_wall_standoff", TUNE_WALL_STANDOFF);
	float pitch = lightR * ai.GetTunable("apex_wall_pitch", TUNE_WALL_PITCH);
	if (pitch < 64.f)
		pitch = 64.f;

	// A LONE FAR MEX MUST NOT DRAG THE WALL ACROSS THE MAP. The raw rim is the
	// furthest thing on each bearing, so one scouting-claimed mex 3,500 out
	// put wall slots mid-map, 4,000-elmo walks behind them and frames the army
	// never stood near (23 of 32 towers lost, first exercise game). The wall
	// wraps where the MASS of the base is: each bearing's radius is capped at
	// a multiple of the worth-weighted RMS distance of everything we own, so a
	// real expansion (many buildings, real worth) moves the cap and a stray
	// claim does not.
	// ...over the BUILDINGS ONLY. Extractors carry capitalized STREAM worth,
	// which dominates the field's total late game, and mexes are exactly what
	// sprawls: with them in the basis the cap grew to half the map by minute
	// 40, every tower read thousands of elmos interior, and the wall-stranded
	// retirement ate the standing defence (measured: def 340/34,451, 17 of 21
	// towers lost, most to our own reclaim). The wall follows where the base's
	// buildings go; mexes beyond it are outposts, not wall.
	float rms = 0.f;
	{
		float sw = 0.f;
		float sd2 = 0.f;
		for (uint i = 0; i < gPfPos.length(); ++i) {
			if ((i < gPfIsMex.length()) && gPfIsMex[i])
				continue;
			const float dd = gPfPos[i].distance2D(gPfMid);
			sd2 += gPfWorth[i] * dd * dd;
			sw += gPfWorth[i];
		}
		if (sw > 1.f)
			rms = sqrt(sd2 / sw);
	}
	const float capR = rms * ai.GetTunable("apex_wall_reach", TUNE_WALL_REACH);
	// THE TEAM'S HULL, NOT OURS (protect_team.as): the wall wraps what the
	// team owns, so a player behind an ally builds on the team's edge instead
	// of ringing its own base inside it.
	TeamHullPrep();
	gWallTeam = gThOk && (gThMates > 0);
	gWallMid = gWallTeam ? gThMid : gPfMid;
	// One radius per bearing: capped, stepped so growth inside a quantum does
	// not move the wall, standoff outside the buildings.
	array<float> wr(PF_RAYS, 0.f);
	float perim = 0.f;
	for (int b = 0; b < PF_RAYS; ++b) {
		float rb = gWallTeam ? gThR[b] : gPfRimR[b];
		if (!gWallTeam && (capR > 1.f) && (rb > capR))
			rb = capR;
		float rq = float(int(rb / WALL_QUANT)) * WALL_QUANT + standoff;
		if (rq < standoff)
			rq = standoff;
		wr[b] = rq;
		perim += rq * (6.2831853f / float(PF_RAYS));
	}
	if (perim / pitch > float(WALL_MAX_SLOTS))
		pitch = perim / float(WALL_MAX_SLOTS);
	gWallR = wr;
	gWallROk = true;

	// Teammate homes off the blackboard, for the ally-shield cone -- the same
	// source and cone ClosurePrep uses, never GetAllyInflAt (it counts us).
	array<float> hx;
	array<float> hz2;
	if (gShieldMates is null)
		@gShieldMates = ai.GetTeamIds();
	if (!gWallTeam && (gShieldMates !is null)) {
		for (uint m = 0; m < gShieldMates.length(); ++m) {
			if (int(gShieldMates[m]) == ai.teamId)
				continue;
			const float mx = ai.ReadTeamValue(int(gShieldMates[m]), "homex", -1.f);
			const float mz = ai.ReadTeamValue(int(gShieldMates[m]), "homez", -1.f);
			if ((mx < 0.f) || (mz < 0.f))
				continue;
			hx.insertLast(mx);
			hz2.insertLast(mz);
		}
	}

	RiskFill();
	RiskFillSiege();
	const float expFrac = ai.GetTunable("apex_enemy_prior", TUNE_ENEMY_PRIOR);
	// A bearing their ground cannot walk -- cliff, water, off the map -- is a
	// wall already and gets no slot.
	gWallWalk.resize(PF_RAYS);
	{
		AIFloat3 foeW;
		const bool foeWOk = FoeRef(foeW);
		const float wedgeW = 6.2831853f / float(PF_RAYS);
		int nWalkable = 0;
		for (int b = 0; b < PF_RAYS; ++b) {
			const float ang = wedgeW * (float(b) + 0.5f);
			const AIFloat3 e = gWallMid + AIFloat3(cos(ang), 0.f, sin(ang)) * wr[b];
			gWallWalk[b] = !foeWOk || (OnMap(e) && ai.GroundConnected(e, foeW));
			if (gWallWalk[b])
				++nWalkable;
		}
		// Nothing walkable is a failed test, not a fortress (protect_team.as).
		if (nWalkable == 0) {
			for (int b = 0; b < PF_RAYS; ++b) {
				const float ang = wedgeW * (float(b) + 0.5f);
				gWallWalk[b] = OnMap(gWallMid
						+ AIFloat3(cos(ang), 0.f, sin(ang)) * wr[b]);
			}
		}
	}
	// THE LINE FIRST -- see the header. Anchored at the wall's forward radius
	// on the enemy bearing, running along the perpendicular until the map
	// edge (a wall already) or an ally's lane (a slot closer to their home
	// than ours is theirs to hold -- their line continues ours).
	AIFloat3 foeP;
	if (FoeRef(foeP)) {
		AIFloat3 fd = foeP - gWallMid;
		const float foeD = sqrt(fd.SqLength2D());
		if (foeD > 1.f) {
			fd *= (1.f / foeD);
			// THE LINE STANDS AT THE FRONTIER, NOT THE BASE (apexearth
			// 2026-08-30: "Players often walk up to map halfway point,
			// capping mexes, and then making the tower wall"). Its distance
			// is the furthest extractor we have actually CAPPED along the
			// enemy axis -- claimed ground, the one read here that is never
			// a model -- bounded by the halfway point so a lone deep claim
			// cannot drag it into their half. No forward mexes yet means it
			// hugs the base hull; every capped mex walks it out.
			float lineR = wr[gWallTeam ? TeamRayOf(gWallMid + fd * 1000.f)
					: PfRayOf(gWallMid + fd * 1000.f)];
			float mexFwd = 0.f;
			for (uint i = 0; i < gPfPos.length(); ++i) {
				if ((i >= gPfIsMex.length()) || !gPfIsMex[i])
					continue;
				const float df = (gPfPos[i].x - gWallMid.x) * fd.x
						+ (gPfPos[i].z - gWallMid.z) * fd.z;
				if (df > mexFwd)
					mexFwd = df;
			}
			// ...and the team's: the frontier is the furthest capped mex any
			// member holds toward them, so one line stands for all of us.
			if (gWallTeam && (gShieldMates !is null)) {
				for (uint m = 0; m < gShieldMates.length(); ++m) {
					const int t = int(gShieldMates[m]);
					if (t == ai.teamId)
						continue;
					const float mx = ai.ReadTeamValue(t, TV_PF_FX, -1.f);
					const float mz = ai.ReadTeamValue(t, TV_PF_FZ, -1.f);
					if ((mx < 0.f) || (mz < 0.f))
						continue;
					const float df = (mx - gWallMid.x) * fd.x
							+ (mz - gWallMid.z) * fd.z;
					if (df > mexFwd)
						mexFwd = df;
				}
			}
			if (mexFwd + standoff > lineR)
				lineR = float(int(mexFwd / WALL_QUANT)) * WALL_QUANT
						+ standoff;
			// Halfway is measured from HOME, not from the base centroid: the
			// centroid walks forward with every capped mex, so a cap taken
			// from it put the line at 0.65 of the start separation -- their
			// half of the map (measured: lineFwd=0.65, 42 wins for mex
			// guards and none for the line, a commander dead at 0.43).
			float halfD = foeD * 0.5f;
			if (Builder::gHomeSet) {
				const AIFloat3 hrel = gWallMid - Builder::gHomePos;
				const AIFloat3 frel = foeP - Builder::gHomePos;
				const float midAhead = (frel.x * fd.x + frel.z * fd.z) * 0.5f
						- (hrel.x * fd.x + hrel.z * fd.z);
				if (midAhead < halfD)
					halfD = midAhead;
			}
			if (halfD < standoff)
				halfD = standoff;
			if (lineR > halfD)
				lineR = float(int(halfD / WALL_QUANT)) * WALL_QUANT;
			if (lineR < standoff)
				lineR = standoff;
			// THE GUNS COME UP UNDER THE ARMY. The hull-and-mexes radius is
			// the floor; the line stands as far forward as the ground the
			// army actually holds, up to halfway: from halfway back a pitch
			// at a time until a point our influence holds and theirs does
			// not. A base ringed at its own hull has no room to grow behind
			// the line; a line at halfway with nothing holding it is a row of
			// guns dying alone (measured both ways). Stepped a quantum at a
			// time so the army's ebb and flow does not walk the line.
			{
				float rSafe = lineR;
				for (float r = float(int(halfD / WALL_QUANT)) * WALL_QUANT;
						r > lineR; r -= pitch) {
					const AIFloat3 p = gWallMid + fd * r;
					if (!OnMap(p) || Builder::SiteHot(p))
						continue;
					// Ground the front-line model calls OURS -- presence
					// above its floor and twice theirs -- and not the
					// contested edge itself: the pitch ahead is not theirs.
					if ((Front::Classify(p) != Front::OURS)
						|| (Front::Classify(p + fd * pitch) == Front::THEIRS))
						continue;
					rSafe = r;
					break;
				}
				float rq = float(int(rSafe / WALL_QUANT)) * WALL_QUANT + standoff;
				if (rq < lineR)
					rq = lineR;
				if ((gWallLineRPrev > 0.f)
					&& (rq > gWallLineRPrev - WALL_QUANT)
					&& (rq < gWallLineRPrev + WALL_QUANT))
					rq = gWallLineRPrev;   // within a quantum: stay put
				if (rq > halfD)
					rq = float(int(halfD / WALL_QUANT)) * WALL_QUANT;
				if (rq < lineR)
					rq = lineR;
				lineR = rq;
				gWallLineRPrev = lineR;
			}
			AIFloat3 anchor = gWallMid + fd * lineR;
			gWallDbgLineR = lineR;
			gWallDbgMexFwd = mexFwd;
			gWallDbgHalfD = halfD;
			// THE NARROWEST PASSAGE WINS (apexearth: "Ideally we hold a
			// frontline at a narrower part of the map... holding that line
			// is best"). With a choke on our lane the line stands on it and
			// runs along its own cross-section, end to end plus a shoulder
			// each side; the frontier-of-capped-mexes rule above is the
			// stand-in for a lane with no choke. The choke is picked between
			// home and their base, so it is inside the halfway bound.
			AIFloat3 chokeAt;
			AIFloat3 chokeAcross;
			float chokeHalfW = 0.f;
			const bool onChoke = ChokeTarget(chokeAt, chokeAcross, chokeHalfW);
			AIFloat3 lineLat(-fd.z, 0.f, fd.x);
			float lineHalf = -1.f;   // < 0: run to the map edge or an ally lane
			if (onChoke) {
				lineLat = chokeAcross;
				// The line faces across its own run, toward them.
				AIFloat3 nrm(-lineLat.z, 0.f, lineLat.x);
				if ((nrm.x * fd.x + nrm.z * fd.z) < 0.f)
					nrm = AIFloat3(-nrm.x, 0.f, -nrm.z);
				fd = nrm;
				// OUR MOUTH OF THE PASSAGE, NOT ITS MIDDLE. The choke's
				// centre is the map's centre on Aethermoor, contested
				// equally from both ends (apexearth, watching: "the logic
				// of the front line on this particular map... seemed to
				// want to make our guys just build directly in the center
				// of the map"). The guns stand a tower's reach back on our
				// side, so the passage itself is in their range and whoever
				// comes through it walks into them.
				anchor = chokeAt - fd * lightR;
				lineHalf = chokeHalfW + pitch;
				// AS CLOSE TO THE CHOKE AS IS SAFE (apexearth: "Build
				// defenses as close as is safe, no point half-building
				// something only to lose it"). From our mouth of the passage
				// the anchor steps back toward home a pitch at a time until
				// it stands on ground that is not hot and that our influence
				// holds; as the army pushes forward the line follows it up,
				// and while the passage is theirs the line is wherever ours
				// ends -- never the passage itself, never only the base.
				{
					const AIFloat3 homeP = Builder::gHomeSet
							? Builder::gHomePos : gWallMid;
					const AIFloat3 relA = anchor - homeP;
					const float span = relA.x * fd.x + relA.z * fd.z;
					const int steps = int(span / pitch) - 1;
					for (int st = 0; st < steps; ++st) {
						const bool safe = OnMap(anchor)
								&& !Builder::SiteHot(anchor)
								&& (ai.GetAllyInflAt(anchor) >= ai.GetEnemyInflAt(anchor));
						if (safe)
							break;
						anchor -= fd * pitch;
					}
				}
			}
			if (OnMap(anchor)) {
				gWallLineOk = true;
				gWallA = anchor;
				gWallF = fd;
				// TWO ROWS DEEP (apexearth: "if you're not gonna build all
				// the stuff and you just half ass it, then it's never gonna
				// work... It needs to be really strong to succeed"). One
				// tower per slot was the whole line; the second row, a
				// pitch behind the first, doubles it and puts the guns in
				// each other's cover.
				for (int row = 0; row < WALL_LINE_ROWS; ++row) {
					const AIFloat3 rowA = anchor - fd * (pitch * float(row));
					if (!OnMap(rowA) || !WallEmitRow(rowA, lineLat, pitch,
							lineHalf, hx, hz2, expFrac, row))
						break;
				}
			}
		}
	}
	// The ring covers what the line does not: slots sit ON each wedge's own
	// radius -- polar, never a chord between vertices: a chord between a big
	// lobe and a small one cut up to 2,000 elmos inside the lobe (measured,
	// first exercise game: rimD -1026 at election on wall slots).
	const float wedge = 6.2831853f / float(PF_RAYS);
	// The ring is walked as ONE arc so a cluster is not cut in half by a
	// bearing boundary: slot n sits at WallSlotDist(n) elmos around it.
	float arcAt = 0.f;
	int slotN = 0;
	const uint nLineSlots = gWallP.length();
	const float lineNear2 = (1.5f * pitch) * (1.5f * pitch);
	for (int b = 0; b < PF_RAYS; ++b) {
		const float arc = wr[b] * wedge;
		// The LINE is the wall where it actually runs, not across a 60-degree
		// cone: a line on a choke is as wide as the passage, and the
		// approaches beside it on the enemy side were left without a slot
		// at all (Isthmus: the three bearings they come from empty). A ring
		// slot near a line slot yields to it; every other bearing keeps its
		// ring.
		while (WallSlotDist(slotN, pitch) < arcAt)
			++slotN;
		for (; WallSlotDist(slotN, pitch) < arcAt + arc; ++slotN) {
			const float ang = wedge * float(b)
					+ (WallSlotDist(slotN, pitch) - arcAt) / wr[b];
			const AIFloat3 dir(cos(ang), 0.f, sin(ang));
			const AIFloat3 s = gWallMid + dir * wr[b];
			if (!OnMap(s))
				continue;   // the map edge is a wall already
			if (!gWallWalk[b])
				continue;   // so is ground they cannot walk
			bool nearLine = false;
			for (uint li = 0; !nearLine && (li < nLineSlots); ++li) {
				const float dx = s.x - gWallX[li];
				const float dz = s.z - gWallZ[li];
				nearLine = (dx * dx + dz * dz) < lineNear2;
			}
			if (nearLine)
				continue;   // the line holds this ground
			bool shielded = false;
			for (uint m = 0; !shielded && (m < hx.length()); ++m) {
				const float vx = hx[m] - gWallMid.x;
				const float vz = hz2[m] - gWallMid.z;
				const float along = vx * dir.x + vz * dir.z;
				if (along <= wr[b])
					continue;
				const float lx = vx - dir.x * along;
				const float lz = vz - dir.z * along;
				if (lx * lx + lz * lz <= 0.09f * along * along)
					shielded = true;
			}
			if (shielded)
				continue;   // the ally's wall holds this bearing; ours joins it
			WallEmitSlot(s, false, expFrac);
			if (int(gWallP.length()) >= WALL_MAX_SLOTS)
				break;
		}
		arcAt += arc;
		if (int(gWallP.length()) >= WALL_MAX_SLOTS)
			break;
	}
	// The adjacency pass that used to stand here is now built on demand --
	// see WallAdjPrep. It is every slot against every slot, and nothing has
	// asked it a question since the pull stopped consulting it.
	{
		float sm = 0.f;
		for (uint i = 0; i < gWallInfl.length(); ++i)
			sm += gWallInfl[i];
		gWallInflMean = (gWallInfl.length() > 0)
				? (sm / float(gWallInfl.length())) : 0.f;
	}
	// WHICH WAY THEY HAVE ACTUALLY COME. Our own losses carry the bearing the
	// damage arrived on; the decayed loss field is already that record, read
	// here per slot instead of as one number (apexearth 2026-09-09: "learn what
	// direction enemies are attacking us from and make more defenses in those
	// angles"). A slot's weight is the lost metal within 60 degrees of it,
	// tapering to nothing at the edge of that cone.
	DecayLossField();
	gWallAtk.resize(gWallP.length());
	float atkSum = 0.f;
	for (uint i = 0; i < gWallP.length(); ++i) {
		float sx = gWallP[i].x - gWallMid.x;
		float sz = gWallP[i].z - gWallMid.z;
		const float sl = sqrt(sx * sx + sz * sz);
		float w = 0.f;
		if (sl > 1.f) {
			sx /= sl;
			sz /= sl;
			for (uint j = 0; j < gLossM.length(); ++j) {
				float lx = gLossX[j] - gWallMid.x;
				float lz = gLossZ[j] - gWallMid.z;
				const float ll = sqrt(lx * lx + lz * lz);
				if (ll < 1.f)
					continue;   // a loss at the centre has no bearing
				const float c = (lx * sx + lz * sz) / ll;
				if (c > 0.5f)
					w += gLossM[j] * (c - 0.5f) * 2.f;
			}
		}
		gWallAtk[i] = w;
		atkSum += w;
	}
	gWallAtkMean = (gWallAtk.length() > 0)
			? (atkSum / float(gWallAtk.length())) : 0.f;
	// The wall's own shape, since nothing else can see it: how many slots, how
	// tightly the clusters pack, and how uneven our cover is around the ring.
	if (ai.frame >= gNextWallLog) {
		gNextWallLog = ai.frame + 30 * SECOND;
		int nTight = 0;
		int nStep = 0;
		float minStep = 0.f;
		for (uint i = 1; i < gWallP.length(); ++i) {
			const float dd = gWallP[i].distance2D(gWallP[i - 1]);
			if (dd > pitch * 4.f)
				continue;   // a different arc, not a neighbour
			++nStep;
			if (dd < pitch * 0.75f)
				++nTight;
			if ((minStep <= 0.f) || (dd < minStep))
				minStep = dd;
		}
		float atkHi = 0.f;
		for (uint i = 0; i < gWallAtk.length(); ++i) {
			if (gWallAtk[i] > atkHi)
				atkHi = gWallAtk[i];
		}
		float lo = 0.f, hi = 0.f;
		for (uint i = 0; i < gWallInfl.length(); ++i) {
			if ((i == 0) || (gWallInfl[i] < lo)) lo = gWallInfl[i];
			if ((i == 0) || (gWallInfl[i] > hi)) hi = gWallInfl[i];
		}
		int nLine = 0;
		int nWalk = 0;
		for (uint i = 0; i < gWallLine.length(); ++i)
			if (gWallLine[i])
				++nLine;
		for (int b = 0; b < PF_RAYS; ++b)
			if (gWallWalk[b])
				++nWalk;
		AiLog(Factory::T() + "apex: wall t=" + ai.teamId
			+ " team=" + (gWallTeam ? 1 : 0) + " mates=" + gThMates
			+ " mid=" + int(gWallMid.x) + "," + int(gWallMid.z)
			+ " line=" + (gWallLineOk ? 1 : 0) + " lineN=" + nLine
			+ " anchor=" + int(gWallA.x) + "," + int(gWallA.z)
			+ " lineR=" + int(gWallDbgLineR) + " mexFwd=" + int(gWallDbgMexFwd)
			+ " halfD=" + int(gWallDbgHalfD) + " walk=" + nWalk
			+ " slots=" + gWallP.length()
			+ " pitch=" + int(pitch)
			+ " tight=" + nTight + "/" + nStep
			+ " min=" + int(minStep)
			+ " infl=" + formatFloat(lo, "", 0, 2) + "/"
			+ formatFloat(gWallInflMean, "", 0, 2) + "/"
			+ formatFloat(hi, "", 0, 2)
			+ " atk=" + int(gWallAtkMean) + " atkmax=" + int(atkHi)
			+ " crowd=" + formatFloat(PfCrowd(), "", 0, 2)
			+ " local=" + formatFloat(PfCrowdAt(gPfMid, Brain::LightTowerRange()), "", 0, 2)
			+ " m/cell=" + formatFloat(PfMetalPerCell(), "", 0, 2));
	}
	gWallAdjPitch = pitch;
	gWallAdjAt = -999999;
	Perf::Add("prot.wall", _tWall);
}

// Adjacency, for the creep: a slot whose neighbour is already HELD may rise
// under that tower's fire even where the enemy stands. Built on first ask per
// wall stamp and against HELD slots only -- it was every slot against every
// slot in WallPrep, for a reading DefSiteFill can no longer reach. Kept
// because the creep is his ruling; rewiring the pull to it is his decision.
void WallAdjPrep()
{
	WallPrep();
	if (gWallAdjAt == gWallAt)
		return;
	gWallAdjAt = gWallAt;
	const uint n = gWallP.length();
	gWallAdj.resize(n);
	array<uint> held;
	for (uint j = 0; j < n; ++j) {
		if (!gWallOpen[j])
			held.insertLast(j);
	}
	const float rr = gWallAdjPitch * 1.6f;
	const float rr2 = rr * rr;
	for (uint i = 0; i < n; ++i) {
		bool adj = false;
		for (uint k = 0; !adj && (k < held.length()); ++k) {
			const uint j = held[k];
			const float dx = gWallX[i] - gWallX[j];
			const float dz = gWallZ[i] - gWallZ[j];
			if ((i != j) && ((dx * dx + dz * dz) <= rr2))
				adj = true;
		}
		gWallAdj[i] = adj;
	}
}

uint PfWallSlots(array<AIFloat3>& out sites)
{
	WallPrep();
	sites = gWallP;
	return sites.length();
}

float PfWallThreat(uint i) { return gWallThreat[i]; }

// WHICH SIDE IS THE OPEN ONE. Our own influence at a slot -- the army standing
// there and the guns already up -- against the wall's own average, so the
// number says THIS side against the others rather than anything absolute
// (apexearth 2026-09-09: "our fight logic ... often leaves 1 side of our base
// heavily undefended ... detect which side that is and concentrate defenses
// there"). 1.0 on an average bearing; the bounds keep one empty arc from
// owning the whole pull.
// The same shape as PfWallThin: 1.0 on an average bearing, 2.0 where the
// damage has been landing, 0.5 on a side nothing has ever come from. Flat 1.0
// until something of ours has died, so it says nothing before it knows.
float PfWallAtk(uint i)
{
	if ((i >= gWallAtk.length()) || (gWallAtkMean <= 0.f))
		return 1.f;
	float f = 2.f * gWallAtk[i] / (gWallAtk[i] + gWallAtkMean);
	if (f < 0.5f)
		f = 0.5f;
	if (f > 2.f)
		f = 2.f;
	return f;
}

float PfWallThin(uint i)
{
	if ((i >= gWallInfl.length()) || (gWallInflMean <= 0.f))
		return 1.f;
	float f = 2.f * gWallInflMean / (gWallInfl[i] + gWallInflMean);
	if (f < 0.5f)
		f = 0.5f;
	if (f > 2.f)
		f = 2.f;
	return f;
}
bool WallSlotOpen(uint i)
{
	return (i < gWallOpen.length()) && gWallOpen[i];
}

bool WallSlotLine(uint i)
{
	return (i < gWallLine.length()) && gWallLine[i];
}

int WallSlotRow(uint i)
{
	return (i < gWallRow.length()) ? gWallRow[i] : -1;
}

// The slot of `row` directly behind (or ahead of) slot i on the line: same
// lateral offset, another row. -1 when the line has none there.
int WallSlotInRow(uint i, int row)
{
	if ((i >= gWallLat.length()) || !gWallLine[i])
		return -1;
	for (uint j = 0; j < gWallLat.length(); ++j) {
		if ((j == i) || !gWallLine[j] || (gWallRow[j] != row))
			continue;
		if (gWallLat[j] == gWallLat[i])
			return int(j);
	}
	return -1;
}

bool WallSlotAdjHeld(uint i)
{
	WallAdjPrep();
	return (i < gWallAdj.length()) && gWallAdj[i];
}

// How much of the LINE stands: covered line slots / line slots. -1 without a
// line. "It needs to extend the whole way" is judged on this number.
float WallLineFill()
{
	WallPrep();
	if (!gWallLineOk)
		return -1.f;
	int n = 0;
	int held = 0;
	for (uint i = 0; i < gWallLine.length(); ++i) {
		if (!gWallLine[i])
			continue;
		++n;
		if (!gWallOpen[i])
			++held;
	}
	return (n > 0) ? (float(held) / float(n)) : -1.f;
}
// HOW WIDE THE LINE IS, in slots. lineFill alone cannot be read: values of
// 0.00, 0.50 and 1.00 across a team say nothing about whether the line is 2
// slots or 40, and the whole question ("we have almost no defenses really on
// our front line") is a question about its width. The lateral walk stops at
// the first slot nearer a teammate's home than ours, which in a packed team
// box is close by, so this is the number that says whether each player's line
// is a sliver.
// Total wall slots, line and ring together -- the denominator lineSlots is a
// share of.
int PfWallSlotCount()
{
	WallPrep();
	return int(gWallP.length());
}

int WallLineSlots()
{
	WallPrep();
	int n = 0;
	for (uint i = 0; i < gWallLine.length(); ++i) {
		if (gWallLine[i])
			++n;
	}
	return n;
}

// THE HELD LINE, for what fortifies it. apexearth 2026-09-02, after a 4v4
// whose line stood for ten minutes: "One thing we didn't do well that game
// was making Jammers/radar up front, and anti air." The centroid of the
// line slots a standing tower covers, one pitch back toward home so the
// sensor stands behind the guns; `n` is how many slots are held. False
// while fewer than `minHeld` are.
bool WallLineHeld(AIFloat3& out at, int& out n, int minHeld)
{
	WallPrep();
	n = 0;
	if (!gWallLineOk)
		return false;
	float sx = 0.f, sz = 0.f;
	for (uint i = 0; i < gWallLine.length(); ++i) {
		if (!gWallLine[i] || gWallOpen[i])
			continue;
		sx += gWallP[i].x;
		sz += gWallP[i].z;
		++n;
	}
	if (n < minHeld)
		return false;
	const float pitch = Brain::LightTowerRange()
			* ai.GetTunable("apex_wall_pitch", TUNE_WALL_PITCH);
	at = AIFloat3(sx / float(n), 0.f, sz / float(n)) - gWallF * pitch;
	return OnMap(at);
}

// The held line on ground plainly ours: two slots held, not hot, and our
// influence at twice theirs. What fortifies the line (sensors, AA, a lathe)
// sites here -- the choke flickers hot and cold as the fight moves, and
// "quiet this second" sent builders 3,000 elmos to let go on arrival.
// Three engine reads and a walk over the line's slots, for an answer with no
// arguments: SenseGainOf asks it once per CANDIDATE, so every radar, jammer,
// shield and AA tower in the list re-derived the same frame's answer.
// THE SUPPORT ROW'S BEST SLOT for a lathe: the row behind the mains whose
// reach holds the most standing gun worth and no lathe yet. A nano behind a
// tower heals it while it fights, so the line survives the attack it would
// otherwise lose; one per reach, spread along the line rather than one at
// the line's centroid.
// `cls` < 0 asks for a lathe slot (no lathe of ours in reach); a protect
// class asks for that class's slot (none of it committed in reach) -- the
// shield behind the mains against their tanks and artillery.
bool WallSupportSlot(float reach, AIFloat3& out at, float& out guns, int cls = -1)
{
	WallPrep();
	guns = 0.f;
	if (!gWallLineOk || (reach <= 1.f))
		return false;
	int best = -1;
	for (uint j = 0; j < gWallP.length(); ++j) {
		if (!gWallLine[j] || (gWallRow[j] != WALL_LINE_ROWS - 1))
			continue;
		const float g = PfTowerKillNear(gWallP[j], reach);
		if ((g <= guns) || Builder::SiteHot(gWallP[j]))
			continue;
		if ((cls < 0) ? ComLatheNear(gWallP[j], reach)
				: ProtCovered(cls, gWallP[j], reach))
			continue;
		guns = g;
		best = int(j);
	}
	if (best < 0)
		return false;
	at = gWallP[uint(best)];
	return OnMap(at);
}

// A TOOTH POINT ON THE FRONT ROW: a step enemy-ward of a front-row slot
// whose mains behind stand, along the row at tooth pitch, the first spot
// nothing of ours occupies. Teeth split the attacker's fire in front of the
// guns; they are worthless where no gun stands behind them.
bool WallTeethPoint(AIFloat3& out p)
{
	WallPrep();
	if (!gWallLineOk)
		return false;
	const float pitch = Brain::LightTowerRange()
			* ai.GetTunable("apex_wall_pitch", TUNE_WALL_PITCH);
	const AIFloat3 lat(-gWallF.z, 0.f, gWallF.x);
	const int nK = int(pitch / 48.f) + 1;
	for (uint i = 0; i < gWallP.length(); ++i) {
		if (!gWallLine[i] || (gWallRow[i] != 0))
			continue;
		const int mj = WallSlotInRow(i, 1);
		if ((mj < 0) || gWallOpen[uint(mj)])
			continue;
		if (Builder::SiteHot(gWallP[i]))
			continue;
		for (int k = 0; k < nK; ++k) {
			const AIFloat3 c = gWallP[i] + gWallF * 140.f
					+ lat * (48.f * float(k));
			if (!OnMap(c))
				break;
			array<CCircuitUnit@>@ near = ai.GetOwnStructsNear(c, 40.f);
			if ((near !is null) && (near.length() > 0))
				continue;
			p = c;
			return true;
		}
	}
	return false;
}

int      gWlqAt = -999999;
bool     gWlqOk = false;
AIFloat3 gWlqPos;
int      gWlqN = 0;
bool WallLineQuiet(AIFloat3& out at, int& out n)
{
	if (gWlqAt != ai.frame) {
		gWlqAt = ai.frame;
		gWlqOk = WallLineHeld(gWlqPos, gWlqN, 2)
				&& !Builder::SiteHot(gWlqPos)
				&& (ai.GetAllyInflAt(gWlqPos) > ai.GetEnemyInflAt(gWlqPos) * 2.f);
	}
	at = gWlqPos;
	n = gWlqN;
	return gWlqOk;
}

// The line's anchor point itself, for the army to stand on.
bool WallLineAnchor(AIFloat3& out at)
{
	WallPrep();
	if (!gWallLineOk)
		return false;
	at = gWallA;
	return OnMap(at);
}

// Where the line's anchor stands on the home->enemy axis; -9 without a line.
float WallLineFwd()
{
	WallPrep();
	return gWallLineOk ? Military::ForwardFraction(gWallA) : -9.f;
}

float PfWallCover(uint i)  { return gWallCover[i]; }
float PfWallHz(uint i)     { return gWallHz[i]; }
float PfWallSiege(uint i)  { return gWallSiege[i]; }

// Share of wall slots something standing already covers; -1 before the wall
// exists. The number the wall is judged on, logged in `apex: fronttowers`.
float WallClosureFrac()
{
	WallPrep();
	if (gWallOpen.length() == 0)
		return -1.f;
	int closed = 0;
	for (uint i = 0; i < gWallOpen.length(); ++i) {
		if (!gWallOpen[i])
			++closed;
	}
	return float(closed) / float(gWallOpen.length());
}

// How far OUTSIDE the wall this position is; negative is behind it, and the
// magnitude is how deep. 0 while the wall does not exist yet, which no caller
// may read as "on the wall" without checking it stands.
float WallRimDist(const AIFloat3& in p)
{
	WallPrep();
	if (!gWallROk)
		return 0.f;
	// In the line's cone, depth is measured against the LINE: signed
	// distance along the enemy axis, so the line's advance is what strands
	// a tower there, not the ring radius behind it.
	if (gWallLineOk) {
		AIFloat3 d = p - gWallMid;
		const float l = sqrt(d.SqLength2D());
		if ((l > 1.f)
			&& ((d.x * gWallF.x + d.z * gWallF.z) / l > 0.5f))
		{
			return (p.x - gWallA.x) * gWallF.x
					+ (p.z - gWallA.z) * gWallF.z;
		}
	}
	return p.distance2D(gWallMid)
			- gWallR[gWallTeam ? TeamRayOf(p) : PfRayOf(p)];
}

bool WallStands()
{
	WallPrep();
	return gWallROk;
}

// Is the wall AHEAD of this position -- the wall point on its own bearing --
// covered by a standing tower? The wall-stranded retirement requires it:
// nothing is obsolete before its better is standing, or the wall's own
// outward steps put the standing line on a build-reclaim treadmill (measured:
// 27 towers built, 17 self-reclaimed, 10 standing).
bool WallAheadHeld(const AIFloat3& in p)
{
	WallPrep();
	if (!gWallROk || (gWallP.length() == 0))
		return false;
	// The wall ahead of a tower is its NEAREST slot -- line or ring, the
	// section it belonged to. Held means a standing tower covers that slot.
	uint ni = 0;
	float nd = 1e30f;
	// Squared distance: same argmin, without a square root per slot.
	for (uint i = 0; i < gWallX.length(); ++i) {
		const float dx = p.x - gWallX[i];
		const float dz = p.z - gWallZ[i];
		const float dd = dx * dx + dz * dz;
		if (dd < nd) {
			nd = dd;
			ni = i;
		}
	}
	return !gWallOpen[ni];
}

// Of the wall segment this candidate's reach spans, how much was open? Full
// shielded-stake credit for plugging a hole, none for standing on a segment
// already covered -- the saturation that makes a redundant post worthless.
float WallAdds(const AIFloat3& in at, float reach)
{
	WallPrep();
	if ((reach <= 0.f) || (gWallP.length() == 0))
		return 0.f;
	int inReach = 0;
	int open = 0;
	const float r2 = reach * reach;
	for (uint i = 0; i < gWallX.length(); ++i) {
		const float dx = at.x - gWallX[i];
		const float dz = at.z - gWallZ[i];
		if ((dx * dx + dz * dz) > r2)
			continue;
		++inReach;
		if (gWallOpen[i])
			++open;
	}
	return (inReach > 0) ? (float(open) / float(inReach)) : 0.f;
}

// THE BASE-FRONT SLOT for decide.as's push: the open ring slot most squarely
// facing the enemy, while the danger arriving within the army's fill time
// beats home strength. Refreshed every 2 s; a slot handed out is held 30 s so
// the next hands do not walk to the same ground.
int gBfSlot = -1;
int gBfAt = -999999;
int gBfFilled = 0;
int gBfWanted = 0;
int gBfOpen = 0;     // open front slots, for the log
int gBfAggroUntil = -1;
bool gBfActive = false;
array<int> gBfTakenAt;
CCircuitDef@ gBfMedium = null;
CCircuitDef@ gBfHeavy = null;
void BaseFrontRefresh()
{
	if (ai.frame < gBfAt + 2 * SECOND)
		return;
	gBfAt = ai.frame;
	gBfSlot = -1;
	if (gBfMedium is null)
		@gBfMedium = SideDef3("armbeamer", "corhllt", "leghlt");
	if (gBfHeavy is null)
		@gBfHeavy = SideDef3("armhlt", "corhlt", "leghlt");
	if (Military::Stance() == Military::S_AGGRESSIVE)
		gBfAggroUntil = ai.frame + 120 * SECOND;
	gBfActive = Military::Outmassed() || (ai.frame < gBfAggroUntil)
			|| (HfOn() && HfPressedNow());   // apex-patch (local) 108: pushed at our front, the lasers too
	AIFloat3 foe;
	if (!gBfActive || (gBfMedium is null) || !FoeRef(foe))
		return;
	const uint n = gWallP.length();
	if (gBfTakenAt.length() != n) {
		gBfTakenAt.resize(n);
		for (uint i = 0; i < n; ++i)
			gBfTakenAt[i] = -999999;
	}
	AIFloat3 toF = foe - gWallMid;
	const float lF = sqrt(toF.SqLength2D());
	if (lF < 1.f)
		return;
	// The slot facing what comes (FaceAt: the start prior plus the raided side),
	// beside guns already standing until their knot beats the raid.
	int open = 0;
	float bestScore = 0.f;
	const float bfWave = KnotWave(PfTowerKill(int(gBfMedium.id)));
	for (uint i = 0; i < n; ++i) {
		if (WallSlotLine(i) || (ai.frame <= gBfTakenAt[i] + 30 * SECOND))
			continue;
		const float sc = FaceAt(gWallP[i])
				* KnotKappa(PfCoverPoint(gWallP[i], gWallP[i], -1.f, 0.f), bfWave);
		if (WallSlotOpen(i))
			++open;
		if (sc > bestScore) {
			bestScore = sc;
			gBfSlot = int(i);
		}
	}
	// What we own of the two guns, wherever they stand: a gun raised beside a
	// full slot fills no slot, and counting slots let the push run forever.
	int owned = 0;
	if (uint(gBfMedium.id) < gOwnCount.length())
		owned += gOwnCount[uint(gBfMedium.id)];
	if ((gBfHeavy !is null) && (uint(gBfHeavy.id) < gOwnCount.length()))
		owned += gOwnCount[uint(gBfHeavy.id)];
	gBfFilled = owned;
	gBfOpen = open;
	{
		const float gunM = Catalog::gCostM[int(gBfMedium.id)];
		const float trade = ai.GetTunable("apex_def_trade", TUNE_DEF_TRADE);
		float threatM = Military::EnemyArmyCost();
		if (Military::OurArmyNow() > threatM)
			threatM = Military::OurArmyNow();
		gBfWanted = GunpCount(int(ceil(threatM / ((gunM * trade > 1.f) ? (gunM * trade) : 1.f))));
	}
	if (owned >= gBfWanted)
		gBfSlot = -1;
}

// apex-patch (local) 108: HEAVY GUNS ON THE FRONT (user 2026-12-11: "bulwarks and pulsars (and legion equivalent) ...
// these need to go to the front but consider team effort not overbuild per bot. need at least 1 per bot at front, and
// then consider if being overwhelmed add additional ones until our army is strong enough to push back"; "light
// defenses, about 3 per heavy ... slightly in front of the heavy to take care of the spam"; "not llt, rather the light
// T2 towers"). The front is our forward-most wall slot; its zone counts the team's heavies (ours and allies'). One is
// owed; while the enemy armed metal there outweighs the team's army there, one more at a time up to apex_hfront_max.
// Each heavy in the zone is screened by apex_hfront_screen light T2 towers apex_hfront_screen_d in front of it.
// ACCEPTED: two allies deciding in the same second may both order (the cap bounds it); our own order counts as
// pending for 90 s; the screen points are not checked for an enemy-held spot.
const array<string> HF_HEAVY = {"armanni", "cordoom", "legbastion"};
const array<string> HF_SCREEN = {"armpb", "corvipe", "legapopupdef"};
array<int> gHfHeavyId, gHfScreenId;
array<AIFloat3> gHfHeavyAt, gHfScreenAt, gHfOrdAt;
array<int> gHfOrdUntil;
array<bool> gHfOrdHeavy;
AIFloat3 gHfFront, gHfFoe;
bool gHfFrontOk = false, gHfPressed = false;
int gHfAt = -999999, gHfLogAt = 0;
float gHfFoeM = 0.f, gHfOurM = 0.f;
// apex-patch (local) 119: the pinned heavy slot, the foe direction its screens face, when it was planned and last used
AIFloat3 gHfPlanAt, gHfPlanFoe;
bool gHfPlanOk = false;
int gHfPlanSince = 0, gHfPlanSeen = 0, gHpsLogAt = 0;
bool HfOn()
{
	return ai.GetTunable("apex_hfront", TUNE_HFRONT) > 0.f;
}
void HfIds()
{
	if (gHfHeavyId.length() > 0)
		return;
	for (uint hfI = 0; hfI < HF_HEAVY.length(); ++hfI) {
		CCircuitDef@ hfH = ai.GetCircuitDef(HF_HEAVY[hfI]);
		gHfHeavyId.insertLast((hfH !is null) ? int(hfH.id) : -1);
		CCircuitDef@ hfS = ai.GetCircuitDef(HF_SCREEN[hfI]);
		gHfScreenId.insertLast((hfS !is null) ? int(hfS.id) : -1);
	}
}
// This builder's def from one of the two lists, or null.
CCircuitDef@ HfPick(CCircuitUnit@ hfU, bool hfHeavy)
{
	HfIds();
	const array<int>@ hfB = Catalog::BuildsOf(int(hfU.circuitDef.id));
	if (hfB is null)
		return null;
	const array<int>@ hfL = hfHeavy ? gHfHeavyId : gHfScreenId;
	for (uint hfI = 0; hfI < hfL.length(); ++hfI)
		if ((hfL[hfI] > 0) && (hfB.find(hfL[hfI]) >= 0))
			return Catalog::Def(hfL[hfI]);
	return null;
}
// Standing towers of a list, ours and allies', within hfR of hfP.
void HfStanding(const array<int>@ hfL, const AIFloat3& in hfP, float hfR, array<AIFloat3>& out hfOut)
{
	hfOut.resize(0);
	for (uint hfI = 0; hfI < hfL.length(); ++hfI) {
		if (hfL[hfI] <= 0)
			continue;
		array<CCircuitUnit@>@ hfUs = ai.GetOwnUnitsOfDef(Catalog::Def(hfL[hfI]), Builder::gHomePos, 0.f);
		if (hfUs is null)
			continue;
		for (uint hfK = 0; hfK < hfUs.length(); ++hfK) {
			if (hfUs[hfK] is null)
				continue;
			const AIFloat3 hfQ = hfUs[hfK].GetPos(ai.frame);
			if (hfQ.distance2D(hfP) <= hfR)
				hfOut.insertLast(hfQ);
		}
	}
	const array<float>@ hfAd = ai.GetAllyDefences();
	if (hfAd is null)
		return;
	const uint hfOwnN = hfOut.length();
	for (uint hfK = 0; hfK + 2 < hfAd.length(); hfK += 3) {
		if (hfL.find(int(hfAd[hfK + 2])) < 0)
			continue;
		const AIFloat3 hfQ(hfAd[hfK], 0.f, hfAd[hfK + 1]);
		if (hfQ.distance2D(hfP) > hfR)
			continue;
		bool hfDup = false;   // review 108: the list may hold our own towers too
		for (uint hfJ = 0; (hfJ < hfOwnN) && !hfDup; ++hfJ)
			hfDup = hfOut[hfJ].distance2D(hfQ) < 50.f;
		if (!hfDup)
			hfOut.insertLast(hfQ);
	}
}
// review 108: an order counts as pending for HF_PEND, then as tried: a site still empty after that (the executor
// refused it) is skipped until HF_TRIED, so the next slot is taken instead.
const int HF_PEND = 180 * SECOND;
const int HF_TRIED = 480 * SECOND;
bool HfOrdNear(const AIFloat3& in hfP, float hfR, bool hfHeavy, bool hfTried = false)
{
	for (uint hfI = 0; hfI < gHfOrdAt.length(); ++hfI)
		if ((gHfOrdHeavy[hfI] == hfHeavy) && (ai.frame - gHfOrdUntil[hfI] < (hfTried ? HF_TRIED : HF_PEND))
			&& (gHfOrdAt[hfI].distance2D(hfP) <= hfR))
			return true;
	return false;
}
int HfOrdCount(bool hfHeavy, int hfWithin = HF_PEND)
{
	int hfN = 0;
	for (uint hfI = 0; hfI < gHfOrdAt.length(); ++hfI)
		if ((gHfOrdHeavy[hfI] == hfHeavy) && (ai.frame - gHfOrdUntil[hfI] < hfWithin))
			++hfN;
	return hfN;
}
void HfNoteOrder(const AIFloat3& in hfP, bool hfHeavy)
{
	for (int hfI = int(gHfOrdAt.length()) - 1; hfI >= 0; --hfI)
		if (ai.frame - gHfOrdUntil[uint(hfI)] >= HF_TRIED) {
			gHfOrdAt.removeAt(uint(hfI));
			gHfOrdUntil.removeAt(uint(hfI));
			gHfOrdHeavy.removeAt(uint(hfI));
		}
	gHfOrdAt.insertLast(hfP);
	gHfOrdUntil.insertLast(ai.frame);   // review 108: now the order's frame
	gHfOrdHeavy.insertLast(hfHeavy);
	if (hfHeavy && gHfPlanOk && (gHfPlanAt.distance2D(hfP) <= 350.f))   // apex-patch (local) 119: the plan's heavy is ordered
		gHfPlanOk = false;
}
// Every 5 s: the front, the team's heavies and screens there, and whether we are pushed.
void HfRefresh()
{
	if (ai.frame - gHfAt < 5 * SECOND)
		return;
	gHfAt = ai.frame;
	HfIds();
	WallPrep();   // review 108: the wall slots are built lazily
	gHfFrontOk = false;
	gHfPressed = false;
	gHfHeavyAt.resize(0);
	gHfScreenAt.resize(0);
	if (!FoeRef(gHfFoe) || (gWallP.length() == 0))
		return;
	float hfBest = 1e9f;
	for (uint hfI = 0; hfI < gWallP.length(); ++hfI) {
		const float hfD = gWallP[hfI].distance2D(gHfFoe);
		if (hfD < hfBest) {
			hfBest = hfD;
			gHfFront = gWallP[hfI];
		}
	}
	gHfFrontOk = true;
	const float hfR = ai.GetTunable("apex_hfront_r", TUNE_HFRONT_R);
	HfStanding(gHfHeavyId, gHfFront, hfR, gHfHeavyAt);
	HfStanding(gHfScreenId, gHfFront, hfR + 600.f, gHfScreenAt);
	gHfFoeM = Military::SeenOn() ? Military::FoeSeenNear(gHfFront, 2500.f) : ai.GetEnemyArmedCostNear(gHfFront, 2500.f);   // apex-patch (local) 210: the army seen now
	gHfOurM = ai.GetAllyArmyMAt(gHfFront, 2500.f);
	for (uint hfI = 0; hfI < Military::gCombatId.length(); ++hfI) {
		CCircuitUnit@ hfU = ai.GetTeamUnit(Id(Military::gCombatId[hfI]));
		if ((hfU is null) || (hfU.circuitDef is null))
			continue;
		if (hfU.GetPos(ai.frame).distance2D(gHfFront) <= 2500.f)
			gHfOurM += Catalog::gCostM[int(hfU.circuitDef.id)];
	}
	gHfPressed = gHfFoeM > gHfOurM;
}
bool HfPressedNow()
{
	HfRefresh();
	return gHfFrontOk && gHfPressed;
}
int HfHave()
{
	return int(gHfHeavyAt.length()) + HfOrdCount(true);
}
int HfWant()
{
	int hfW = 1;
	// apex-patch (local) 243: enemy T3 seen makes HfWant ask for more heavies (have + 1) and lifts its cap by
	// apex_t3_heavy_extra. It does not set gHfPressed: the affordability horizon and the super-hold are unchanged.
	// ACCEPTED: FoeT3M keeps a floor once T3 is seen, so the extra heavies keep coming after the T3 dies (up to
	// apex_t3_heavy_extra more per front; BARb fields T3 continuously after its first). Switch 0 = as before.
	const bool thOn = (ai.GetTunable("apex_t3_heavy", TUNE_T3_HEAVY) > 0.f) && (Military::FoeT3M() > 0.f);
	if (gHfPressed || thOn)
		hfW = HfHave() + 1;
	int hfMax = int(ai.GetTunable("apex_hfront_max", TUNE_HFRONT_MAX));
	if (thOn)
		hfMax += int(ai.GetTunable("apex_t3_heavy_extra", TUNE_T3_HEAVY_EXTRA));
	// apex-patch (local) 249: rung 3 of the spill ladder lifts the cap while it is open (never lowers it)
	if (RungOpen(3)) {
		const int spfrMax = int(ai.GetTunable("apex_spill_hfront_max", TUNE_SPILL_HFRONT_MAX));
		if (spfrMax > hfMax)
			hfMax = spfrMax;
	}
	return (hfW < hfMax) ? hfW : hfMax;
}
// apex-patch (local) 249 (spec docs/superpowers/specs/2026-12-22-apex-spill-rungs-design.md part 2, rung 3): THE FRONT'S DOME AND ITS NANOS.
// apex-patch (local) 249 rework (the spec's amendment, Alex 2026-12-22): While rung 3 is open (the seat has spilled for apex_spill_rung3_min
// minutes), the zone 108 keeps (around the forward-most wall slot, so it follows 246's front) gets one shield dome once its anchors stand
// (a heavy, or two screen towers) and no dome covers their centroid; while enemy plasma or artillery is a fact at the zone, overlapping
// domes up to apex_spill_front_domes_max. Nanos are owed per OUR standing static structure in the zone (a shield or an armed static):
// apex_spill_front_nanos_heavy for a dome, a tier 2+ turret or a long-range static, apex_spill_front_nanos_light for the rest, and the
// want goes beside the structure most short. The want is hoisted like 108's heavy (why "spillfront"); the dome rides the PROT_SHIELD post,
// the turret NS_SPFRONT, which execute sites at the structure and does not batch.
// ACCEPTED: no loss-near skip for the front nanos: while the seat spills, metal is free and the nanos repair under fire; nanos lost at a
// shelled front are replaced every 10 s, bounded by energy (HardEStall, the pressed-front afford tests).
// ACCEPTED: a dome left behind when the zone moves (246) is a rear shield, not waste; its nanos stay with it.
// ACCEPTED: two seats electing in the same second may both order a dome (the ledger counts an order from the next election); nanos are
// counted per seat (our own turrets in reach of our own structures), so each seat tops up its own.
// ACCEPTED: the dome sits at the heavies' centroid, which for heavies spread over the 2,000 zone covers only part of them, and the
// centroid drifts as heavies are added (a dome ordered earlier then reads as covering, or not, from the new site).
// ACCEPTED: the standing heavies counted are the team's (allies' included, as 108 counts them); an ally's dome covers the site (and counts
// against the stack limit) but is owed no nanos by us: only structures of ours are counted.
// ACCEPTED: the front zone is 2,000 elmos wide and a nano counts for every structure in its reach, so a long wall may be served by fewer
// nanos than its sum of targets; energy (HardEStall, the pressed-front afford) still limits how many go up.
// ACCEPTED: stacked domes stand half a radius off the first, turned a quarter round each time; the executor may move one to the nearest
// buildable ground, and the cover test counts it wherever it lands within the dome radius of the site.
int gSpfrOrdAt = -999999;   // the frame a spill-front dome order was last taken (3 minutes before another)
int gSpfrTryAt = -999999, gSpfrLogAt = -999999, gSpfrLogChgAt = -999999, gSpfrFirstAt = -1, gSpfrDefSeenAt = -999999;
bool SpfrOn()
{
	const bool spfrOn = RungOpen(3) && HfOn();
	if (!spfrOn)
		gSpfrFirstAt = -1;
	else if (gSpfrFirstAt < 0)
		gSpfrFirstAt = ai.frame;
	return spfrOn;
}
// This hand's best affordable static shield def for a site: not mobile, available, a floater only on a wet site (a land def never on
// a wet one); the widest dome that fits spfrCapM and spfrFlowE wins. spfrWidest is the widest buildable one's radius, affordable or not (0 = none).
CCircuitDef@ SpfrDomeDef(CCircuitUnit@ spfrU, const AIFloat3& in spfrAt, float spfrCapM, float spfrFlowE, float& out spfrWidest)
{
	spfrWidest = 0.f;
	const array<int>@ spfrB = Catalog::BuildsOf(int(spfrU.circuitDef.id));
	if (spfrB is null)
		return null;
	const bool spfrWet = WaterLineAt(spfrAt);
	int spfrBest = -1;
	for (uint spfrI = 0; spfrI < spfrB.length(); ++spfrI) {
		const int spfrD = spfrB[spfrI];
		if (!Catalog::gAvailable[spfrD] || Catalog::gMobile[spfrD] || !Catalog::gShield[spfrD] || Catalog::gSub[spfrD]
			|| (Catalog::gFloater[spfrD] != spfrWet))
			continue;
		if (Catalog::gShieldR[spfrD] > spfrWidest)
			spfrWidest = Catalog::gShieldR[spfrD];
		if ((Catalog::gCostM[spfrD] > spfrCapM) || (Catalog::gCostE[spfrD] > spfrFlowE))
			continue;
		if ((spfrBest < 0) || (Catalog::gShieldR[spfrD] > Catalog::gShieldR[spfrBest]))
			spfrBest = spfrD;
	}
	return (spfrBest > 0) ? Catalog::Def(spfrBest) : null;
}
// This hand's biggest construction turret that is not obsolete for it (the nano want's own filters).
CCircuitDef@ SpfrNanoDef(CCircuitUnit@ spfrU, bool spfrWet)
{
	const array<int>@ spfrB = Catalog::BuildsOf(int(spfrU.circuitDef.id));
	if (spfrB is null)
		return null;
	int spfrBest = -1;
	for (uint spfrI = 0; spfrI < spfrB.length(); ++spfrI) {
		const int spfrD = spfrB[spfrI];
		if (!Catalog::gAvailable[spfrD] || Catalog::gMobile[spfrD] || Catalog::gSub[spfrD] || (Catalog::gFloater[spfrD] != spfrWet)
			|| (Catalog::gBuildPower[spfrD] <= 0.f) || (Catalog::gBuildsList[spfrD].length() > 0) || LatheObsoleteFor(spfrU, spfrD))
			continue;
		if ((spfrBest < 0) || (Catalog::gBuildPower[spfrD] > Catalog::gBuildPower[spfrBest]))
			spfrBest = spfrD;
	}
	return (spfrBest > 0) ? Catalog::Def(spfrBest) : null;
}
// apex-patch (local) 249 rework: STATE FOR THE LOG AND THE NANO COUNT (spec amendment, Alex 2026-12-22). Refreshed by SpfrWant.
int gSpfrHeavies = 0, gSpfrDomes = 0, gSpfrDomeMax = 1, gSpfrStructs = 0, gSpfrNanoNeed = 0, gSpfrNanoHave = 0, gSpfrOfferN = 0;
bool gSpfrPlasma = false;
string gSpfrWhy = "";
int gSpfrPlAt = -999999;   // the plasma read is cached 2 s (it walks the super-weapon defs)
bool gSpfrPlVal = false;
int gSpfrStAt = -999999;   // the structure census is cached 3 s
array<AIFloat3> gSpfrStPos;
array<int> gSpfrStHave, gSpfrStNeed;
array<int> gSpfrLkDefs;   // the tactical-missile / paralyzer launcher defs (no census class holds them)
bool gSpfrLkOk = false;
array<int> gSpfrDomeOrdAts;   // apex-patch (local) 249 rework: the frames of this seat's dome orders, for the rolling cap
const int SPFR_STRUCT_MAX = 80;   // the most structures counted in one census
const int SPFR_STACK_GAP = 60 * SECOND;   // between stacked domes (the first dome keeps its 3 minutes)

// `spill-front` on a change (at most every 10 s) and as a heartbeat each minute
string gSpfrSigS = "";
void SpfrLog()
{
	if ((ai.frame - gSpfrLogChgAt < 10 * SECOND) && (ai.frame - gSpfrLogAt < 60 * SECOND))   // apex-patch (local) 249 rework: the time test first, the signature only after it
		return;
	const string spfrSig = "" + int(gHfFront.x / 256.f) + ":" + int(gHfFront.z / 256.f) + ":" + gSpfrHeavies + ":" + gSpfrDomes + ":"
			+ (gSpfrPlasma ? 1 : 0) + ":" + gSpfrStructs + ":" + gSpfrNanoHave + ":" + gSpfrNanoNeed + ":" + gSpfrWhy;
	const bool spfrChg = (spfrSig != gSpfrSigS) && (ai.frame - gSpfrLogChgAt >= 10 * SECOND);
	if (!spfrChg && (ai.frame - gSpfrLogAt < 60 * SECOND))
		return;
	gSpfrSigS = spfrSig;
	gSpfrLogAt = ai.frame;
	gSpfrLogChgAt = ai.frame;
	AiLog(Factory::T() + "apex: spill-front t=" + ai.teamId + " zone=" + int(gHfFront.x) + "," + int(gHfFront.z)
		+ " heavies=" + gSpfrHeavies + " shield=" + ((gSpfrDomes > 0) ? 1 : 0) + " nanos=" + gSpfrNanoHave
		+ " domes=" + gSpfrDomes + "/" + gSpfrDomeMax + " plasma=" + (gSpfrPlasma ? 1 : 0) + " structs=" + gSpfrStructs
		+ " nanoNeed=" + gSpfrNanoNeed + " nanoHave=" + gSpfrNanoHave + " offers=" + gSpfrOfferN
		+ ((gSpfrWhy.length() > 0) ? (" why=" + gSpfrWhy) : ""));
}

void SpfrNoteOrder(bool spfrDome)
{
	gSpfrTryAt = ai.frame;
	if (spfrDome) {
		gSpfrOrdAt = ai.frame;
		gSpfrDomeOrdAts.insertLast(ai.frame);
	}
}

// apex-patch (local) 249 rework: IS ENEMY PLASMA OR ARTILLERY A FACT AT THE FRONT ZONE. Reuses 103's signal (ShFSite): a known enemy
// super-weapon gun (the same def list, gShFDefs) within its own range plus the zone radius of the front, or shells that have landed
// in the zone (Military::ShelledNearM, the ledger 115 reads). ACCEPTED: guns in the fog count once seen, as 103's do.
bool SpfrPlasmaAt(const AIFloat3& in spfrAt, float spfrZoneR)
{
	if (ai.frame - gSpfrPlAt < 2 * SECOND)
		return gSpfrPlVal;
	gSpfrPlAt = ai.frame;
	gSpfrPlVal = false;
	if (!gShFDefsOk) {
		gShFDefsOk = true;
		for (int spfrK = 1; spfrK <= Catalog::gDefCount; ++spfrK)
			if (IsSuperWeapon(spfrK) && !Catalog::gStock[spfrK])
				gShFDefs.insertLast(spfrK);
	}
	for (uint spfrK = 0; (spfrK < gShFDefs.length()) && !gSpfrPlVal; ++spfrK) {
		CCircuitDef@ spfrCd = Catalog::Def(gShFDefs[spfrK]);
		if (spfrCd is null)
			continue;
		if (ai.CountEnemyDefNear(spfrCd.id, spfrAt, Catalog::gMaxRange[gShFDefs[spfrK]] + spfrZoneR) > 0)
			gSpfrPlVal = true;
	}
	if (!gSpfrPlVal && (Military::ShelledNearM(spfrAt, spfrZoneR) > 0.f))
		gSpfrPlVal = true;
	return gSpfrPlVal;
}

// The lowest tier among a def's builders (DefTier takes the highest, which rates a T1 turret T2 whenever a T2 hand can also build it).
int SpfrTier(int spfrD)
{
	if (!Catalog::ValidId(spfrD))
		return 1;
	const array<int>@ spfrBy = Catalog::gBuiltBy[spfrD];
	int spfrT = 0;
	for (uint spfrI = 0; spfrI < spfrBy.length(); ++spfrI) {
		const int spfrAt = Factory::userData[spfrBy[spfrI]].attr;
		const int spfrB = ((spfrAt & Factory::Attr::T3) != 0) ? 3 : (((spfrAt & Factory::Attr::T2) != 0) ? 2 : 1);
		if ((spfrT == 0) || (spfrB < spfrT))
			spfrT = spfrB;
	}
	return (spfrT > 0) ? spfrT : 1;
}

// OUR standing static structures in the front zone that are a shield or an armed static defence, with the nanos each is owed and has.
// Heavy (target apex_spill_front_nanos_heavy): a dome, a long-range static (plasma, paralyzer and tactical-missile launchers), any
// armed static of tier >= 2. Light (apex_spill_front_nanos_light): the rest (T1 and pop-up turrets). Read from the census lists
// (ours only, standing), so an ally's dome or a dome still a frame owes nothing here. Cached 3 s.
// ACCEPTED: a nano in build reach of several structures counts toward each, so clustered towers share nanos, as players' blocks do.
// ACCEPTED: the count is per seat (our own nanos, our own structures); allies top up their own.
void SpfrCensus()
{
	if (ai.frame - gSpfrStAt < 3 * SECOND)
		return;
	gSpfrStAt = ai.frame;
	gSpfrStPos.resize(0);
	gSpfrStHave.resize(0);
	gSpfrStNeed.resize(0);
	gSpfrStructs = 0;
	gSpfrNanoNeed = 0;
	gSpfrNanoHave = 0;
	const int spfrNH = int(ai.GetTunable("apex_spill_front_nanos_heavy", TUNE_SPILL_FRONT_NANOS_HEAVY));
	const int spfrNL = int(ai.GetTunable("apex_spill_front_nanos_light", TUNE_SPILL_FRONT_NANOS_LIGHT));
	if ((spfrNH <= 0) && (spfrNL <= 0))
		return;
	const float spfrZoneR = ai.GetTunable("apex_hfront_r", TUNE_HFRONT_R);
	HfIds();   // apex-patch (local) 249 rework: the screen ids are read below
	const array<int> spfrCls = {PROT_SHIELD, PROT_DEF, PROT_SUPER};
	for (uint spfrC = 0; spfrC < 3; ++spfrC) {
		const int spfrK = spfrCls[spfrC];
		for (uint spfrI = 0; (spfrI < gProtPos[spfrK].length()) && (spfrI < gProtDefId[spfrK].length()); ++spfrI) {
			if (gSpfrStPos.length() >= uint(SPFR_STRUCT_MAX))
				break;
			const AIFloat3 spfrP = gProtPos[spfrK][spfrI];
			if (!OnMap(spfrP) || (spfrP.distance2D(gHfFront) > spfrZoneR))
				continue;
			// apex-patch (local) 249 rework: 108's screen turrets (pop-ups included) are light whatever their tier
			const int spfrDid = gProtDefId[spfrK][spfrI];
			const bool spfrHeavy = (spfrK != PROT_DEF) || ((gHfScreenId.find(spfrDid) < 0) && (SpfrTier(spfrDid) >= 2));
			gSpfrStPos.insertLast(spfrP);
			gSpfrStNeed.insertLast(spfrHeavy ? spfrNH : spfrNL);
		}
	}
	if (!gSpfrLkOk) {
		gSpfrLkOk = true;
		for (int spfrD = 1; spfrD <= Catalog::gDefCount; ++spfrD)
			if ((Catalog::LauncherKind(spfrD) == Catalog::LK_TACTICAL) && !Catalog::gMobile[spfrD])
				gSpfrLkDefs.insertLast(spfrD);
	}
	for (uint spfrL = 0; spfrL < gSpfrLkDefs.length(); ++spfrL) {
		array<CCircuitUnit@>@ spfrUs = ai.GetOwnUnitsOfDef(Catalog::Def(gSpfrLkDefs[spfrL]), Builder::gHomePos, 0.f);
		if (spfrUs is null)
			continue;
		for (uint spfrK = 0; (spfrK < spfrUs.length()) && (gSpfrStPos.length() < uint(SPFR_STRUCT_MAX)); ++spfrK) {
			if (spfrUs[spfrK] is null)
				continue;
			const AIFloat3 spfrP = spfrUs[spfrK].GetPos(ai.frame);
			if (!OnMap(spfrP) || (spfrP.distance2D(gHfFront) > spfrZoneR))
				continue;
			gSpfrStPos.insertLast(spfrP);
			gSpfrStNeed.insertLast(spfrNH);
		}
	}
	for (uint spfrI = 0; spfrI < gSpfrStPos.length(); ++spfrI) {
		const int spfrHave = NanoHaveAt(gSpfrStPos[spfrI]);
		gSpfrStHave.insertLast(spfrHave);
		gSpfrNanoNeed += gSpfrStNeed[spfrI];
		gSpfrNanoHave += (spfrHave < gSpfrStNeed[spfrI]) ? spfrHave : gSpfrStNeed[spfrI];
	}
	gSpfrStructs = int(gSpfrStPos.length());
}

// apex-patch (local) 249 rework: the front's dome(s). One per zone normally; while enemy plasma or artillery is a fact at the zone, up
// to apex_spill_front_domes_max overlapping domes (the cover test counts domes against that limit). Null when none is owed or ordered
// now; gSpfrWhy says why when a dome is owed but cannot go.
Want@ SpfrDomeWant(CCircuitUnit@ spfrU, float spfrCapM, float spfrFlowE)
{
	// apex-patch (local) 249 fix: the anchors are the standing heavies (apex_spill_front_min_heavies, 1), or else the zone's standing screen
	// towers (108's light T2 turrets, apex_spill_front_min_towers) so a fortified front with no finished heavy still gets its dome.
	// ACCEPTED: with no heavy the dome sits at the screens' centroid pulled 150 toward home, not at the forward-most tower.
	// ACCEPTED: a heavy hoisted for the zone's ordered-but-not-standing screens does not count (HfStanding is standing only).
	const int spfrMinH = int(ai.GetTunable("apex_spill_front_min_heavies", TUNE_SPILL_FRONT_MIN_HEAVIES));
	const int spfrMinT = int(ai.GetTunable("apex_spill_front_min_towers", TUNE_SPILL_FRONT_MIN_TOWERS));
	const array<AIFloat3>@ spfrAnch = gHfHeavyAt;
	gSpfrHeavies = int(gHfHeavyAt.length());
	if (gSpfrHeavies < ((spfrMinH > 1) ? spfrMinH : 1)) {
		if ((spfrMinT <= 0) || (int(gHfScreenAt.length()) < spfrMinT))
			return null;
		@spfrAnch = gHfScreenAt;
		gSpfrHeavies = int(gHfScreenAt.length());
	}
	float spfrX = 0.f, spfrZ = 0.f;
	for (uint spfrI = 0; spfrI < spfrAnch.length(); ++spfrI) {
		spfrX += spfrAnch[spfrI].x;
		spfrZ += spfrAnch[spfrI].z;
	}
	AIFloat3 spfrSite(spfrX / float(spfrAnch.length()), 0.f, spfrZ / float(spfrAnch.length()));
	if (Builder::gHomeSet) {
		const float spfrD = Builder::gHomePos.distance2D(spfrSite);
		const float spfrPull = ai.GetTunable("apex_spill_front_pull", TUNE_SPILL_FRONT_PULL);
		if (spfrD > 1.f) {
			AIFloat3 spfrDir = Builder::gHomePos - spfrSite;
			spfrDir.y = 0.f;
			spfrDir.SafeNormalize2D();
			spfrSite = spfrSite + spfrDir * ((spfrD < spfrPull) ? spfrD : spfrPull);
		}
	}
	if (!OnMap(spfrSite))
		return null;
	float spfrWidest = 0.f;
	CCircuitDef@ spfrDome = SpfrDomeDef(spfrU, spfrSite, spfrCapM, spfrFlowE, spfrWidest);
	if (spfrWidest > 0.f)
		gSpfrDefSeenAt = ai.frame;
	// one radius for the cover test: the widest dome this hand could build, else 400
	const float spfrR = (spfrWidest > 1.f) ? spfrWidest : 400.f;
	const int spfrCover = ProtCoverCount(PROT_SHIELD, spfrSite, spfrR);
	gSpfrDomes = spfrCover;
	if (spfrCover >= gSpfrDomeMax)
		return null;
	// apex-patch (local) 249 rework: the executor may site a dome beyond the radius, so the cover test never reads it and the order repeats.
	// This seat's dome orders in a rolling 5 minutes stop at the stack limit (a zone hop does not reset it).
	// ACCEPTED: a dome re-sited far away still counts as one order here; the cap frees as the orders age out.
	for (int spfrQ = int(gSpfrDomeOrdAts.length()) - 1; spfrQ >= 0; --spfrQ)
		if (ai.frame - gSpfrDomeOrdAts[uint(spfrQ)] >= 5 * 60 * SECOND)
			gSpfrDomeOrdAts.removeAt(uint(spfrQ));
	if (int(gSpfrDomeOrdAts.length()) >= gSpfrDomeMax) {
		gSpfrWhy = "domecap";
		return null;
	}
	if (spfrDome is null) {
		if (spfrWidest > 0.f)   // buildable, but 108's tests refuse it
			gSpfrWhy = "poor";
		else if ((ai.frame - gSpfrDefSeenAt >= 60 * SECOND) && (ai.frame - gSpfrFirstAt >= 60 * SECOND))
			gSpfrWhy = "nodef";   // no hand of ours may build a dome: logged once none has been able to for a minute
		return null;
	}
	if (HardEStall()) {
		gSpfrWhy = "poor";
		return null;
	}
	if ((ai.frame - gSpfrTryAt < 10 * SECOND)
		|| (ai.frame - gSpfrOrdAt < ((spfrCover > 0) ? SPFR_STACK_GAP : (3 * 60 * SECOND))))
		return null;
	// a stacked dome overlaps the first: half a radius off the site, turned a quarter further round for each dome already there
	AIFloat3 spfrAt = spfrSite;
	if (spfrCover > 0) {
		AIFloat3 spfrDir = Builder::gHomePos - spfrSite;
		spfrDir.y = 0.f;
		spfrDir.SafeNormalize2D();
		const float spfrAng = 0.7854f + 1.5708f * float(spfrCover - 1);
		const float spfrOx = spfrDir.x * cos(spfrAng) - spfrDir.z * sin(spfrAng);
		const float spfrOz = spfrDir.x * sin(spfrAng) + spfrDir.z * cos(spfrAng);
		const AIFloat3 spfrStk(spfrSite.x + spfrOx * spfrR * 0.5f, 0.f, spfrSite.z + spfrOz * spfrR * 0.5f);
		if (OnMap(spfrStk))
			spfrAt = spfrStk;
	}
	const int spfrDd = int(spfrDome.id);
	Want@ spfrW = Want();
	spfrW.kind = WK_PROTECT;
	spfrW.spotId = PROT_SHIELD;
	@spfrW.def = spfrDome;
	spfrW.pos = spfrAt;
	spfrW.posted = true;
	const float spfrSpd = Catalog::gSpeed[int(spfrU.circuitDef.id)];
	ValueOf(spfrDd, 1.f, (spfrSpd > 1.f) ? (spfrU.GetPos(ai.frame).distance2D(spfrAt) / spfrSpd) : 30.f,
			Catalog::gBuildPower[int(spfrU.circuitDef.id)], spfrW, true);
	return spfrW;
}

// apex-patch (local) 249 rework: the nano beside the structure most short of its target (SpfrCensus). Our standing structures are the
// anchor, not our standing dome: the first build read "our dome standing within R of the heavies' centroid" and never passed it (see
// the plan, Diagnosis). Today's tests stay: HardEStall, the pressed-front cap and flow, the 10 s throttle stamped at the order.
Want@ SpfrNanoWant(CCircuitUnit@ spfrU, float spfrCapM, float spfrFlowE)
{
	SpfrCensus();
	if (gSpfrStructs == 0)
		return null;
	int spfrBest = -1, spfrBestShort = 0;
	for (uint spfrI = 0; spfrI < gSpfrStPos.length(); ++spfrI) {
		const int spfrShort = gSpfrStNeed[spfrI] - gSpfrStHave[spfrI];
		if ((spfrShort > spfrBestShort)
			|| ((spfrShort == spfrBestShort) && (spfrShort > 0) && (spfrBest >= 0)
				&& (gSpfrStPos[spfrI].distance2D(gHfFront) < gSpfrStPos[uint(spfrBest)].distance2D(gHfFront)))) {
			spfrBest = int(spfrI);
			spfrBestShort = spfrShort;
		}
	}
	if (spfrBest < 0)
		return null;
	if (ai.frame - gSpfrTryAt < 10 * SECOND)
		return null;
	const AIFloat3 spfrAt = gSpfrStPos[uint(spfrBest)];
	CCircuitDef@ spfrNano = SpfrNanoDef(spfrU, WaterLineAt(spfrAt));
	if (spfrNano is null) {
		gSpfrWhy = "nonano";   // this hand has no construction turret to build (seen in the log, never silent)
		return null;
	}
	const int spfrNd = int(spfrNano.id);
	if (HardEStall() || (Catalog::gCostM[spfrNd] > spfrCapM) || (Catalog::gCostE[spfrNd] > spfrFlowE)) {
		gSpfrWhy = "poor";
		return null;
	}
	Want@ spfrN = Want();
	spfrN.kind = WK_NANO;
	spfrN.spotId = NS_SPFRONT;
	@spfrN.def = spfrNano;
	spfrN.pos = spfrAt;
	ValueOf(spfrNd, Catalog::gBuildPower[spfrNd] * (7.f / 80.f), WalkSecTo(spfrU, spfrAt),
			Catalog::gBuildPower[int(spfrU.circuitDef.id)], spfrN);
	++gSpfrOfferN;
	return spfrN;
}

Want@ SpfrWant(CCircuitUnit@ spfrU)
{
	if (!SpfrOn())
		return null;
	// an outpost's hand builds its own base's turrets (OgrRoute); the commander is not sent to a front
	if ((OgrAskSlot(spfrU) >= 0) || spfrU.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return null;
	HfRefresh();
	if (!gHfFrontOk)
		return null;
	gSpfrWhy = "";
	gSpfrDomes = 0;
	gSpfrHeavies = int(gHfHeavyAt.length());
	// the dome limit: one, or apex_spill_front_domes_max while plasma or artillery is a fact at the zone (a limit of 1 or less never reads it)
	gSpfrDomeMax = 1;
	gSpfrPlasma = false;
	const int spfrCfg = int(ai.GetTunable("apex_spill_front_domes_max", TUNE_SPILL_FRONT_DOMES_MAX));
	if (spfrCfg > 1) {
		gSpfrPlasma = SpfrPlasmaAt(gHfFront, ai.GetTunable("apex_hfront_r", TUNE_HFRONT_R));
		if (gSpfrPlasma)
			gSpfrDomeMax = spfrCfg;
	}
	const float spfrHor = gHfPressed
			? ai.GetTunable("apex_hfront_afford_pressed_s", TUNE_HFRONT_AFFORD_PRESSED_S)
			: ai.GetTunable("apex_hfront_afford_s", TUNE_HFRONT_AFFORD_S);
	const float spfrCapM = EcoPowerM() * spfrHor;
	const float spfrFlowE = Eco::EInc() * spfrHor;
	// apex-patch (local) 249 rework: the census runs every time (the log reads it whichever branch wins); a dome and a nano that are both
	// wanted alternate by 5 s slots (even: the dome first, odd: the nano first), and a branch with nothing to offer falls through to the other.
	SpfrCensus();
	Want@ spfrOut = null;
	if (((ai.frame / (5 * SECOND)) % 2) == 0) {
		@spfrOut = SpfrDomeWant(spfrU, spfrCapM, spfrFlowE);
		if (spfrOut is null)
			@spfrOut = SpfrNanoWant(spfrU, spfrCapM, spfrFlowE);
	} else {
		@spfrOut = SpfrNanoWant(spfrU, spfrCapM, spfrFlowE);
		if (spfrOut is null)
			@spfrOut = SpfrDomeWant(spfrU, spfrCapM, spfrFlowE);
	}
	SpfrLog();
	return spfrOut;
}
// apex-patch (local) 108f: the hoists no later filter may drop (the home-crew economy split dropped every heavy:
// 109 of 110 heavy-front hoists in the 2026-12-11 game ended on economy work, while supers went up).
bool HfKeepWhy(const string& in hkWhy)
{
	return (hkWhy == "heavyfront") || (hkWhy == "heavyscreen") || (hkWhy == "leaktower")
		|| (hkWhy == "raidpost")   // apex-patch (local) 159
		|| (hkWhy == "spillfront")   // apex-patch (local) 249
		|| (hkWhy == "spilloutpost")   // apex-patch (local) 250
		|| (hkWhy == "comllt")   // apex-patch (local) 113
		|| (hkWhy == "gantguard")   // apex-patch (local) 142
		|| (hkWhy == "isthbeach")   // apex-patch (local) 198: the beach turrets
		|| (hkWhy == "isthplat")   // apex-patch (local) 228: the plateau claim
		|| (hkWhy == "isthisle") || (hkWhy == "isthjoin");   // apex-patch (local) 126 (132: isthjoin): a priced-at-zero island item or complex still goes
}
// apex-patch (local) 108f: while a heavy is owed at a pressed front and this hand can build one, it starts no super.
int gHfSuperLogAt = 0;
// review 108f: the last frame the heavy was refused as unaffordable (cap, energy, estall), and the last hoist
int gHfPoorAt = -999999;
int gHfTryAt = -999999;
// apex-patch (local) 208: when the hold began (or the heavy count last rose), the heavy count then, the end of a timed release, the log state
int gHfHoldSince = -1;
int gHfHaveSeen = 0;
int gHfFreeUntil = -999999;
int gHfFreeLogAt = 0;
bool gHfWasFree = false;
bool HfSuperHold(CCircuitUnit@ hsU)
{
	if ((ai.GetTunable("apex_hfront_super_wait", TUNE_HFRONT_SUPER_WAIT) <= 0.f) || !HfPressedNow()) {
		gHfHoldSince = -1;   // apex-patch (local) 208: the front is no longer pressed, the count starts again
		gHfWasFree = false;
		return false;
	}
	if (ai.frame - gHfPoorAt < 30 * SECOND) {   // review 108f: a heavy we cannot afford holds nothing back
		gHfHoldSince = -1;   // apex-patch (local) 208: time not holding does not count
		return false;
	}
	if (HfHave() >= HfWant()) {
		gHfHoldSince = -1;
		return false;
	}
	if (HfPick(hsU, true) is null) {
		gHfHoldSince = -1;
		return false;
	}
	// apex-patch (local) 208: the hold lets go while metal floats, and after standing too long with no new heavy
	{
		const float hsFloat = ai.GetTunable("apex_hfront_super_float", TUNE_HFRONT_SUPER_FLOAT);
		const float hsShare = (Eco::MStor() > 1.f) ? (Eco::MCur() / Eco::MStor()) : 0.f;
		const int hsMaxF = int(ai.GetTunable("apex_hfront_super_max_s", TUNE_HFRONT_SUPER_MAX_S)) * SECOND;
		string hsFreeWhy = "";
		if ((hsFloat > 0.f) && (hsShare >= hsFloat)) {
			hsFreeWhy = "float";
			gHfHoldSince = -1;   // not holding: the count starts again
		} else if (hsMaxF > 0) {
			if (ai.frame < gHfFreeUntil) {
				gHfHoldSince = gHfFreeUntil;   // the hold's count starts when the free window ends
				gHfHaveSeen = HfHave();
				hsFreeWhy = "timeout";
			} else {
				if ((gHfHoldSince < 0) || (HfHave() > gHfHaveSeen))
					gHfHoldSince = ai.frame;
				gHfHaveSeen = HfHave();
				if (ai.frame - gHfHoldSince >= hsMaxF) {
					gHfFreeUntil = ai.frame + hsMaxF;
					gHfHoldSince = gHfFreeUntil;
					hsFreeWhy = "timeout";
				}
			}
		}
		if (hsFreeWhy != "") {
			if (!gHfWasFree || (ai.frame >= gHfFreeLogAt)) {
				gHfFreeLogAt = ai.frame + 60 * SECOND;
				AiLog("apex: hfront-super-free t=" + ai.teamId + " why=" + hsFreeWhy + " share=" + int(hsShare * 100.f)
					+ " have=" + HfHave() + " want=" + HfWant());
			}
			gHfWasFree = true;
			return false;
		}
		gHfWasFree = false;
	}
	if (ai.frame >= gHfSuperLogAt) {
		gHfSuperLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: hfront-super-hold t=" + ai.teamId + " have=" + HfHave() + " want=" + HfWant()
			+ " by=" + hsU.circuitDef.GetName());
	}
	return true;
}
// apex-patch (local) 113: BOMBERS WAIT WHILE THE FRONT IS PRESSED (his 2026-12-11: "a lot of resources are wasted
// using bombers as defense when pressed"; ~28,800 metal of bombers lost after the fronts were pressed). Fighters,
// gunships, Dragon and Tyrannus are still built.
int gBpPressedAt = -999999;
int gBpLogAt = 0;
bool BombPauseNow()
{
	if (ai.GetTunable("apex_bomb_pause", TUNE_BOMB_PAUSE) <= 0.f)
		return false;
	if (HfPressedNow())
		gBpPressedAt = ai.frame;
	return ai.frame - gBpPressedAt <= int(ai.GetTunable("apex_bomb_pause_hold_s", TUNE_BOMB_PAUSE_HOLD_S)) * SECOND;
}
bool BombPauseKeeps(int bpD)
{
	const string bpN = Catalog::Def(bpD).GetName();
	return (bpN == "corcrwh") || (bpN == "legfort");
}
void BombPauseNote(int bpD)
{
	if (ai.frame < gBpLogAt)
		return;
	gBpLogAt = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: bomb-pause t=" + ai.teamId + " dropped=" + Catalog::Def(bpD).GetName()
		+ " pressedAgo=" + ((ai.frame - gBpPressedAt) / SECOND));
}
// apex-patch (local) 113: THE COMMANDER'S FIRST TOWER FACES THEM (his 2026-12-11: "commanders build a LLT tower in
// base to cover expected attack vector from enemy"). Once, after the first plant is ordered: the base rim on the line
// from the base toward the enemy reference, snapped to a wall slot; pushed out 150 at a time past the interior rule.
// apex-patch (local) 122: AFTER THE COMMANDER'S FIRST ECO (user 2026-12-18: "the LLT needs to come after the first 6
// eco buildings by the commander"). gCfEcoN counts the extractors, energy, geo and converters the commander has
// executed (decide.as); the tower waits for apex_com_llt_eco of them. ACCEPTED: an executed build that is later
// aborted still counts; 113's 10-minute give-up still applies.
int gCfEcoN = 0;
bool gCfLltDone = false;
int gCfLltAt = -1;
int gCfLltTries = 0;
int gCfLltTryAt = -999999;
AIFloat3 gCfLltSite;
bool gCfLltSiteOk = false;
bool CfTowerSite(int ctD, AIFloat3 &out ctAt)
{
	ctAt = Builder::gHomePos;
	AIFloat3 ctFoe;
	if (!Builder::gHomeSet || !FoeRef(ctFoe))
		return false;
	const AIFloat3 ctMid = gPfRimOk ? gPfMid : Builder::gHomePos;
	float ctR = PfHullRadius();
	if (ctR < 300.f)
		ctR = 500.f;
	AIFloat3 ctDir = ctFoe - ctMid;
	if (ctDir.SqLength2D() < 1.f)
		return false;
	ctDir.SafeNormalize2D();
	for (int ctK = 0; ctK < 4; ++ctK) {
		const AIFloat3 ctP = ctMid + ctDir * (ctR + 150.f * float(ctK));
		if (!OnMap(ctP))
			return false;
		float ctBest = 300.f;
		AIFloat3 ctS = ctP;
		for (uint ctI = 0; ctI < gWallP.length(); ++ctI) {
			const float ctDd = gWallP[ctI].distance2D(ctP);
			if (ctDd < ctBest) {
				ctBest = ctDd;
				ctS = gWallP[ctI];
			}
		}
		if (!InteriorGunSite(ctD, ctS)) {
			ctAt = ctS;
			return true;
		}
		if (!InteriorGunSite(ctD, ctP)) {
			ctAt = ctP;
			return true;
		}
	}
	return false;
}
// The commander's want for it, or null. Three tries 20 s apart, then given up; booked done when it executes.
Want@ CfLltWant(CCircuitUnit@ clU)
{
	if (gCfLltDone || (ai.GetTunable("apex_com_llt", TUNE_COM_LLT) <= 0.f)
		|| !clU.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return null;
	if ((ai.frame > 10 * MINUTE) || (gCfLltTries >= 3)) {
		gCfLltDone = true;
		AiLog(Factory::T() + "apex: com-llt t=" + ai.teamId + " ev=gave-up tries=" + gCfLltTries);
		return null;
	}
	if (ai.frame - gCfLltTryAt < 20 * SECOND)
		return null;
	if ((Factory::gFactoryCount == 0) && (Requests::LiveCountOf(int(Task::BuildType::FACTORY)) == 0))
		return null;
	if (gCfEcoN < int(ai.GetTunable("apex_com_llt_eco", TUNE_COM_LLT_ECO)))
		return null;   // apex-patch (local) 122
	CCircuitDef@ clL = SideDef3("armllt", "corllt", "leglht");
	if ((clL is null) || (Catalog::BuildsOf(int(clU.circuitDef.id)).find(int(clL.id)) < 0)) {
		gCfLltDone = true;
		return null;
	}
	const int clD = int(clL.id);
	if ((Eco::ECur() < Catalog::gCostE[clD]) || HardEStall())
		return null;
	AIFloat3 clAt;
	if (!CfTowerSite(clD, clAt))
		return null;
	gCfLltTryAt = ai.frame;
	++gCfLltTries;
	Want@ clW = Want();
	clW.kind = WK_PROTECT;
	clW.spotId = PROT_DEF;
	@clW.def = clL;
	clW.pos = clAt;
	clW.posted = true;
	ValueOf(clD, 1.f, 0.f, Catalog::gBuildPower[int(clU.circuitDef.id)], clW);
	AiLog(Factory::T() + "apex: com-llt t=" + ai.teamId + " ev=try n=" + gCfLltTries + " at=" + int(clAt.x) + ","
		+ int(clAt.z) + " fwd=" + formatFloat(Military::ForwardFraction(clAt), "", 0, 2));
	return clW;
}
// The free wall slot in the zone nearest the foe: no heavy (standing or ordered) within 350.
// apex-patch (local) 118: SKIP A SPOT WE JUST FAILED AT. A quarter of the front no-paths were followed by a new order
// within 250 of the same spot; the block marks (sites.as BlockPoll) knew, the slot pickers never asked.
int gHfMarkSkip = 0;
bool HfSpotMarked(const AIFloat3& in hfP, int hfD)
{
	if (ai.GetTunable("apex_front_skip_mark", TUNE_FRONT_SKIP_MARK) <= 0.f)
		return false;
	if (!NearBlockedDef(hfP, hfD))
		return false;
	++gHfMarkSkip;
	return true;
}
// 118: a block mark on a front tower, and what stands around it (is the site walled in by towers?)
void HfMarkLog(const AIFloat3& in fmkP, int fmkD)
{
	HfIds();
	if ((fmkD <= 0) || ((gHfHeavyId.find(fmkD) < 0) && (gHfScreenId.find(fmkD) < 0)))
		return;
	int fmkTow = 0;
	const array<float>@ fmkAd = ai.GetAllyDefences();
	if (fmkAd !is null) {
		for (uint fmkK = 0; fmkK + 2 < fmkAd.length(); fmkK += 3) {
			const AIFloat3 fmkQ(fmkAd[fmkK], 0.f, fmkAd[fmkK + 1]);
			if (fmkQ.distance2D(fmkP) <= 200.f)
				++fmkTow;
		}
	}
	array<AIFloat3> fmkH, fmkS;
	HfStanding(gHfHeavyId, fmkP, 200.f, fmkH);
	HfStanding(gHfScreenId, fmkP, 200.f, fmkS);
	AiLog(Factory::T() + "apex: front-mark t=" + ai.teamId + " def=" + Catalog::Def(fmkD).GetName()
		+ " at=" + int(fmkP.x) + "," + int(fmkP.z) + " towers=" + fmkTow + " own=" + (fmkH.length() + fmkS.length()));
}
bool HfSlot(AIFloat3& out hfAt, int hfD)
{
	hfAt = gHfFront;
	const float hfR = ai.GetTunable("apex_hfront_r", TUNE_HFRONT_R);
	float hfBest = 1e9f;
	bool hfOk = false;
	for (uint hfI = 0; hfI < gWallP.length(); ++hfI) {
		const AIFloat3 hfP = gWallP[hfI];
		if (hfP.distance2D(gHfFront) > hfR)
			continue;
		bool hfFree = !HfOrdNear(hfP, 350.f, true, true);
		for (uint hfK = 0; (hfK < gHfHeavyAt.length()) && hfFree; ++hfK)
			hfFree = gHfHeavyAt[hfK].distance2D(hfP) > 350.f;
		if (!hfFree)
			continue;
		const float hfFd = hfP.distance2D(gHfFoe);
		if ((hfFd < hfBest) && !HfSpotMarked(hfP, hfD)) {   // 118
			hfBest = hfFd;
			hfAt = hfP;
			hfOk = true;
		}
	}
	return hfOk;
}
// The first empty screen point in front of the heavy nearest the foe.
int gHscLogAt = 0;   // apex-patch (local) 117
bool HfScreenSpot(AIFloat3& out hfAt, int hfD)
{
	hfAt = gHfFront;
	const int hfN = int(ai.GetTunable("apex_hfront_screen", TUNE_HFRONT_SCREEN));
	if (hfN <= 0)
		return false;
	// apex-patch (local) 117: THREE PER HEAVY, COUNTED (user 2026-12-11: "a lot more than expected light T2 defense").
	// Spots alone did not bound it: a tower the site search moved past 120 left its spot "empty" to be ordered again.
	const bool hscOn = ai.GetTunable("apex_hfront_screen_cap", TUNE_HFRONT_SCREEN_CAP) > 0.f;
	const float hscFill = hscOn ? ai.GetTunable("apex_hfront_screen_fill", TUNE_HFRONT_SCREEN_FILL) : 120.f;
	if (hscOn) {
		// review 117: a pending order whose tower already stands (within 400: the site search moves it) counts once
		int hscOrd = 0;
		for (uint hscI = 0; hscI < gHfOrdAt.length(); ++hscI) {
			if (gHfOrdHeavy[hscI] || (ai.frame - gHfOrdUntil[hscI] >= HF_PEND))
				continue;
			bool hscUp = false;
			for (uint hscJ = 0; (hscJ < gHfScreenAt.length()) && !hscUp; ++hscJ)
				hscUp = gHfScreenAt[hscJ].distance2D(gHfOrdAt[hscI]) <= 400.f;
			if (!hscUp)
				++hscOrd;
		}
		const int hscHave = int(gHfScreenAt.length()) + hscOrd;
		const int hscCap = hfN * int(gHfHeavyAt.length());
		if (hscHave >= hscCap) {
			if (ai.frame >= gHscLogAt) {
				gHscLogAt = ai.frame + 60 * SECOND;
				AiLog(Factory::T() + "apex: heavy-screen-cap t=" + ai.teamId + " screens=" + gHfScreenAt.length()
					+ " ord=" + hscOrd + " heavies=" + gHfHeavyAt.length() + " cap=" + hscCap);
			}
			return false;
		}
	}
	array<AIFloat3> hfH = gHfHeavyAt;
	while (hfH.length() > 0) {
		uint hfNear = 0;
		for (uint hfI = 1; hfI < hfH.length(); ++hfI)
			if (hfH[hfI].distance2D(gHfFoe) < hfH[hfNear].distance2D(gHfFoe))
				hfNear = hfI;
		const AIFloat3 hfC = hfH[hfNear];
		hfH.removeAt(hfNear);
		for (int hfK = 0; hfK < hfN; ++hfK) {
			AIFloat3 hfP;
			if (!HfScreenPt(hfC, hfK, gHfFoe, hfP) || !OnMap(hfP))   // 119: the point formula is shared with the pre-screen
				continue;
			bool hfFull = HfOrdNear(hfP, hscFill, false);   // 117: was 120
			for (uint hfS = 0; (hfS < gHfScreenAt.length()) && !hfFull; ++hfS)
				hfFull = gHfScreenAt[hfS].distance2D(hfP) <= hscFill;
			if (!hfFull && !HfSpotMarked(hfP, hfD)) {   // 118
				hfAt = hfP;
				return true;
			}
		}
	}
	return false;
}
// apex-patch (local) 119: screen point hspK in front of hspC, toward hspFoe, with 108's spacing (0, +200, -200, +400
// sideways); false when hspC has no direction to the foe.
bool HfScreenPt(const AIFloat3& in hspC, int hspK, const AIFloat3& in hspFoe, AIFloat3& out hspP)
{
	hspP = hspC;
	AIFloat3 hspDir = hspFoe - hspC;
	hspDir.y = 0.f;
	if (hspDir.SqLength2D() < 1.f)
		return false;
	hspDir.SafeNormalize2D();
	const AIFloat3 hspSide(-hspDir.z, 0.f, hspDir.x);
	const float hspOff = (hspK == 0) ? 0.f : ((hspK % 2 == 1) ? 1.f : -1.f) * 200.f * float((hspK + 1) / 2);
	hspP = hspC + hspDir * ai.GetTunable("apex_hfront_screen_d", TUNE_HFRONT_SCREEN_D) + hspSide * hspOff;
	return true;
}
// apex-patch (local) 119: THE SCREEN BEFORE THE HEAVY (user 2026-12-18: "build 2x t2 towers per heavy laser first, then
// the heavy laser tower"; both finished first, the third after the heavy as 117 has it). The heavy's slot is chosen
// and pinned, apex_hfront_prescreen screens go up in front of it, and the heavy is ordered once they stand.
// Spec: docs/superpowers/specs/2026-12-18-apex-screen-first-design.md.
// ACCEPTED: an ally's tower from GetAllyDefences() counts as finished (the list does not say); screens left at a slot
// the front moved away from stay (117's cap bounds the total); the wait counts only while the heavy is owed and
// affordable (a gap over 60 s restarts it), so the heavy is never sent unscreened just for having been poor.
// review 119: the screen points face the foe as it was when the slot was pinned (a fresh foe direction slid them away
// from towers already built); each tower counts for its nearest point only (points 200 apart, fill 180: one tower
// between two filled both); a plan left unused for 60 s restarts its wait.
float HpsFill()
{
	return (ai.GetTunable("apex_hfront_screen_cap", TUNE_HFRONT_SCREEN_CAP) > 0.f)
		? ai.GetTunable("apex_hfront_screen_fill", TUNE_HFRONT_SCREEN_FILL) : 120.f;
}
// Every screen tower, ours and allies', each once: where it is and whether it is finished. An ally's counts as
// finished unless it sits on one of ours (the ally list may hold ours, nanoframes included).
void HpsScreens(array<AIFloat3>& out hpsAt, array<bool>& out hpsFin)
{
	hpsAt.resize(0);
	hpsFin.resize(0);
	for (uint hpsI = 0; hpsI < gHfScreenId.length(); ++hpsI) {
		if (gHfScreenId[hpsI] <= 0)
			continue;
		array<CCircuitUnit@>@ hpsUs = ai.GetOwnUnitsOfDef(Catalog::Def(gHfScreenId[hpsI]), Builder::gHomePos, 0.f);
		if (hpsUs is null)
			continue;
		for (uint hpsK = 0; hpsK < hpsUs.length(); ++hpsK) {
			if (hpsUs[hpsK] is null)
				continue;
			hpsAt.insertLast(hpsUs[hpsK].GetPos(ai.frame));
			hpsFin.insertLast(Main::WasFinished(int(hpsUs[hpsK].id)));
		}
	}
	const array<float>@ hpsAd = ai.GetAllyDefences();
	if (hpsAd is null)
		return;
	const uint hpsOwnN = hpsAt.length();
	for (uint hpsK = 0; hpsK + 2 < hpsAd.length(); hpsK += 3) {
		if (gHfScreenId.find(int(hpsAd[hpsK + 2])) < 0)
			continue;
		const AIFloat3 hpsQ(hpsAd[hpsK], 0.f, hpsAd[hpsK + 1]);
		bool hpsMine = false;
		for (uint hpsJ = 0; (hpsJ < hpsOwnN) && !hpsMine; ++hpsJ)
			hpsMine = hpsAt[hpsJ].distance2D(hpsQ) < 50.f;
		if (!hpsMine) {
			hpsAt.insertLast(hpsQ);
			hpsFin.insertLast(true);
		}
	}
}
// The owed heavy's next step: -1 no slot; 0 order the heavy at hpsAt; 1 order a screen at hpsAt; 2 wait. hpsSd is this
// hand's screen def (null if it cannot build one), for the no-path marks.
int HfPreScreen(int hfHd, CCircuitDef@ hpsSd, AIFloat3& out hpsAt)
{
	hpsAt = gHfFront;
	const int hpsN = int(ai.GetTunable("apex_hfront_prescreen", TUNE_HFRONT_PRESCREEN));
	if (hpsN <= 0)
		return HfSlot(hpsAt, hfHd) ? 0 : -1;
	const float hpsR = ai.GetTunable("apex_hfront_r", TUNE_HFRONT_R);
	bool hpsKeep = gHfPlanOk && (gHfPlanAt.distance2D(gHfFront) <= hpsR) && !HfOrdNear(gHfPlanAt, 350.f, true, true)
		&& !HfSpotMarked(gHfPlanAt, hfHd);
	for (uint hpsI = 0; (hpsI < gHfHeavyAt.length()) && hpsKeep; ++hpsI)
		hpsKeep = gHfHeavyAt[hpsI].distance2D(gHfPlanAt) > 350.f;
	if (!hpsKeep) {
		AIFloat3 hpsNew;
		if (!HfSlot(hpsNew, hfHd)) {
			gHfPlanOk = false;
			return -1;
		}
		gHfPlanAt = hpsNew;
		gHfPlanFoe = gHfFoe;
		gHfPlanOk = true;
		gHfPlanSince = ai.frame;
	} else if (ai.frame - gHfPlanSeen > 60 * SECOND) {
		gHfPlanSince = ai.frame;   // review 119: the heavy was not owed meanwhile; its screens get their full wait
	}
	gHfPlanSeen = ai.frame;
	hpsAt = gHfPlanAt;
	const float hpsFill = HpsFill();
	const int hpsSdId = (hpsSd !is null) ? int(hpsSd.id) : -1;
	array<AIFloat3> hpsPts;
	for (int hpsK = 0; (hpsK < 4) && (int(hpsPts.length()) < hpsN); ++hpsK) {
		AIFloat3 hpsP;
		if (!HfScreenPt(gHfPlanAt, hpsK, gHfPlanFoe, hpsP) || !OnMap(hpsP))
			continue;
		if ((hpsSdId > 0) && HfSpotMarked(hpsP, hpsSdId))
			continue;
		hpsPts.insertLast(hpsP);
	}
	const int hpsUsable = int(hpsPts.length());
	// each tower goes to its nearest point within fill: 1 = one under way there, 2 = one finished there
	array<int> hpsState(hpsPts.length(), 0);
	array<AIFloat3> hpsTw;
	array<bool> hpsTf;
	HpsScreens(hpsTw, hpsTf);
	for (uint hpsT = 0; hpsT < hpsTw.length(); ++hpsT) {
		int hpsBest = -1;
		float hpsBestD = hpsFill;
		for (uint hpsJ = 0; hpsJ < hpsPts.length(); ++hpsJ) {
			const float hpsD = hpsPts[hpsJ].distance2D(hpsTw[hpsT]);
			if (hpsD <= hpsBestD) {
				hpsBest = int(hpsJ);
				hpsBestD = hpsD;
			}
		}
		if (hpsBest < 0)
			continue;
		const int hpsMark = hpsTf[hpsT] ? 2 : 1;
		if (hpsState[uint(hpsBest)] < hpsMark)
			hpsState[uint(hpsBest)] = hpsMark;
	}
	int hpsFinN = 0, hpsOrd = 0;
	bool hpsFree = false;
	AIFloat3 hpsFreeP = gHfPlanAt;
	for (uint hpsJ = 0; hpsJ < hpsPts.length(); ++hpsJ) {
		if (hpsState[hpsJ] == 2)
			++hpsFinN;
		else if ((hpsState[hpsJ] == 1) || HfOrdNear(hpsPts[hpsJ], hpsFill, false))
			++hpsOrd;
		else if (!hpsFree) {
			hpsFree = true;
			hpsFreeP = hpsPts[hpsJ];
		}
	}
	const int hpsAge = (ai.frame - gHfPlanSince) / SECOND;
	string hpsAct = "wait";
	int hpsRet = 2;
	if (hpsFinN >= hpsUsable) {
		hpsAct = (hpsUsable < hpsN) ? "short" : "heavy";
		hpsRet = 0;
	} else if (hpsAge >= int(ai.GetTunable("apex_hfront_prescreen_wait", TUNE_HFRONT_PRESCREEN_WAIT))) {
		hpsAct = "timeout";
		hpsRet = 0;
	} else if (hpsFree) {
		hpsAct = "screen";
		hpsAt = hpsFreeP;
		hpsRet = 1;
	}
	if ((hpsRet == 0) || (ai.frame >= gHpsLogAt)) {
		gHpsLogAt = ai.frame + 20 * SECOND;
		AiLog(Factory::T() + "apex: heavy-prescreen t=" + ai.teamId + " at=" + int(gHfPlanAt.x) + "," + int(gHfPlanAt.z)
			+ " fin=" + hpsFinN + "/" + hpsN + " ord=" + hpsOrd + " usable=" + hpsUsable + " age=" + hpsAge + " act=" + hpsAct);
	}
	return hpsRet;
}
//------------------------------------------------------------------------------
// apex-patch (local) 111: STRONGER TOWERS WHERE THE ENEMY GETS THROUGH (user 2026-12-11: "i need more defenses
// (stronger than llt) to be put where the enemy is leaking to attack the bots. can the bots identify this?"). The leak
// ring (protect_nn.as: our buildings killed by enemy ground units, LEAK_WIN) names the spots; its placement head moves
// where a gun goes, not which. A spot inside the base or at its rim, or no further than apex_leakt_fwd toward the
// enemy, with apex_leakt_m lost and less than apex_leakt_cover x that in towers near it, gets the light T2 tower of
// 108's screen, else the T1 heavy, up to apex_leakt_max of them.
// ACCEPTED: DefCrowdM counts all our defence metal near the spot, AA included.
const array<string> LW_T1 = {"armhlt", "corhlt", "legdtr"};
array<int> gLwT1Id;
array<int> gLwAllId;   // the screen (T2) ids, then the T1 ids: what a leak spot counts
array<AIFloat3> gLwOrdAt;
array<int> gLwOrdFrame;
int gLwAt = -999999, gLwLogAt = 0, gLwHave = 0;
bool gLwOk = false;
AIFloat3 gLwSpot;
float gLwLost = 0.f, gLwCover = 0.f, gLwFwd = 0.f;
const int LW_PEND = 180 * SECOND;   // an order counts toward the spot's towers this long
const int LW_HOLD = 90 * SECOND;    // and holds the spot from another order this long (let it go up first)
// review 111: an order with no leak tower standing near it after LW_HOLD was refused (the executor drops a gun deep
// in the hull it cannot move out): it stops counting and its spot is skipped for LW_TRIED, as 108's tried slots.
const int LW_TRIED = 480 * SECOND;
array<AIFloat3> gLwTriedAt;
array<int> gLwTriedFrame;
int gLwRefusedN = 0;
void LwSettle()
{
	array<AIFloat3> lwNear;
	for (int lwI = int(gLwOrdAt.length()) - 1; lwI >= 0; --lwI) {
		const uint lwK = uint(lwI);
		if (ai.frame - gLwOrdFrame[lwK] < LW_HOLD)
			continue;
		HfStanding(gLwAllId, gLwOrdAt[lwK], 300.f, lwNear);
		if (lwNear.length() > 0)
			continue;
		gLwTriedAt.insertLast(gLwOrdAt[lwK]);
		gLwTriedFrame.insertLast(ai.frame);
		gLwOrdAt.removeAt(lwK);
		gLwOrdFrame.removeAt(lwK);
		++gLwRefusedN;
	}
	for (int lwI = int(gLwTriedAt.length()) - 1; lwI >= 0; --lwI)
		if (ai.frame - gLwTriedFrame[uint(lwI)] >= LW_TRIED) {
			gLwTriedAt.removeAt(uint(lwI));
			gLwTriedFrame.removeAt(uint(lwI));
		}
}
bool LwTried(const AIFloat3& in lwP)
{
	for (uint lwI = 0; lwI < gLwTriedAt.length(); ++lwI)
		if (gLwTriedAt[lwI].distance2D(lwP) <= 400.f)
			return true;
	return false;
}
bool LwOn()
{
	return ai.GetTunable("apex_leakt", TUNE_LEAKT) > 0.f;
}
void LwIds()
{
	if (gLwAllId.length() > 0)
		return;
	HfIds();
	for (uint lwI = 0; lwI < LW_T1.length(); ++lwI) {
		CCircuitDef@ lwD = ai.GetCircuitDef(LW_T1[lwI]);
		gLwT1Id.insertLast((lwD !is null) ? int(lwD.id) : -1);
	}
	for (uint lwI = 0; lwI < gHfScreenId.length(); ++lwI)
		gLwAllId.insertLast(gHfScreenId[lwI]);
	for (uint lwI = 0; lwI < gLwT1Id.length(); ++lwI)
		gLwAllId.insertLast(gLwT1Id[lwI]);
}
// This hand's leak tower: the light T2 tower of its side, else the T1 heavy, else null.
CCircuitDef@ LwPick(CCircuitUnit@ lwU)
{
	CCircuitDef@ lwS = HfPick(lwU, false);
	if (lwS !is null)
		return lwS;
	LwIds();
	const array<int>@ lwB = Catalog::BuildsOf(int(lwU.circuitDef.id));
	if (lwB is null)
		return null;
	for (uint lwI = 0; lwI < gLwT1Id.length(); ++lwI)
		if ((gLwT1Id[lwI] > 0) && (lwB.find(gLwT1Id[lwI]) >= 0))
			return Catalog::Def(gLwT1Id[lwI]);
	return null;
}
// Our leak-tower orders within lwR of lwP placed in the last lwWithin frames.
int LwOrdNear(const AIFloat3& in lwP, float lwR, int lwWithin)
{
	int lwN = 0;
	for (uint lwI = 0; lwI < gLwOrdAt.length(); ++lwI)
		if ((ai.frame - gLwOrdFrame[lwI] < lwWithin) && (gLwOrdAt[lwI].distance2D(lwP) <= lwR))
			++lwN;
	return lwN;
}
int LwOrdRecent(int lwWithin)
{
	int lwN = 0;
	for (uint lwI = 0; lwI < gLwOrdFrame.length(); ++lwI)
		if (ai.frame - gLwOrdFrame[lwI] < lwWithin)
			++lwN;
	return lwN;
}
void LwNoteOrder(const AIFloat3& in lwP)
{
	for (int lwI = int(gLwOrdAt.length()) - 1; lwI >= 0; --lwI)
		if (ai.frame - gLwOrdFrame[uint(lwI)] >= LW_PEND) {
			gLwOrdAt.removeAt(uint(lwI));
			gLwOrdFrame.removeAt(uint(lwI));
		}
	gLwOrdAt.insertLast(lwP);
	gLwOrdFrame.insertLast(ai.frame);
}
// Every 5 s: the leak spot on our side with the most metal lost that is still short of towers.
void LwRefresh()
{
	if (ai.frame - gLwAt < 5 * SECOND)
		return;
	gLwAt = ai.frame;
	gLwOk = false;
	LwIds();
	LwSettle();   // review 111
	const float lwMinM = ai.GetTunable("apex_leakt_m", TUNE_LEAKT_M);
	const float lwCovK = ai.GetTunable("apex_leakt_cover", TUNE_LEAKT_COVER);
	const float lwMax = ai.GetTunable("apex_leakt_max", TUNE_LEAKT_MAX);
	const float lwFwdMax = ai.GetTunable("apex_leakt_fwd", TUNE_LEAKT_FWD);
	const int lwFrom = ai.frame - LEAK_WIN;
	float lwBest = 0.f;
	array<AIFloat3> lwStand;
	for (uint lwI = 0; lwI < gLkF.length(); ++lwI) {
		if (gLkF[lwI] < lwFrom)
			continue;
		const AIFloat3 lwP(gLkX[lwI], 0.f, gLkZ[lwI]);
		const float lwM = LeakNear(lwP, 600.f, lwFrom, ai.frame + 1, false);
		if ((lwM < lwMinM) || (lwM <= lwBest) || !OnMap(lwP))
			continue;
		const float lwF = Military::ForwardFraction(lwP);
		if (!gLkIn[lwI] && (lwF > lwFwdMax))
			continue;
		const float lwCov = DefCrowdM(lwP, 600.f);
		if (lwCov >= lwCovK * lwM)
			continue;
		if ((LwOrdNear(lwP, 400.f, LW_HOLD) > 0) || LwTried(lwP))   // review 111: tried
			continue;
		HfStanding(gLwAllId, lwP, 400.f, lwStand);
		const int lwHave = int(lwStand.length()) + LwOrdNear(lwP, 400.f, LW_PEND);
		if (float(lwHave) >= lwMax)
			continue;
		lwBest = lwM;
		gLwOk = true;
		gLwSpot = lwP;
		gLwLost = lwM;
		gLwCover = lwCov;
		gLwHave = lwHave;
		gLwFwd = lwF;
	}
}
void LwLog(const string& in lwDef, bool lwForce)
{
	if (!lwForce && (ai.frame < gLwLogAt))
		return;
	gLwLogAt = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: leak-tower t=" + ai.teamId + " def=" + lwDef
		+ " at=" + int(gLwSpot.x) + "," + int(gLwSpot.z) + " lost=" + int(gLwLost) + " cover=" + int(gLwCover)
		+ " have=" + gLwHave + " fwd=" + formatFloat(gLwFwd, "", 0, 2) + " refused=" + gLwRefusedN);
}

//------------------------------------------------------------------------------
// apex-patch (local) 159 (spec docs/superpowers/specs/2026-12-19-apex-raid-posts-design.md): RAIDS ARE REMEMBERED, AND THE SIDE THEY
// CAME FROM GETS TOWERS (user 2026-12-19: "after 10 mins or so in an established game, raids will come from different
// directions. ai needs to remember where they came from and build t1 and/or t2 ground and air static defenses there").
// Eight 45 degree sectors round the base centre, ground and air each; a loss of ours to an enemy within the base radius + 800 is
// booked to the victim's sector. A qualifying sector gets towers on the rim along its bisector, by 111's forced-front path.
// ACCEPTED: the victim's position stands in for the raid's direction.
//------------------------------------------------------------------------------
const float RDP_PI = 3.14159265f;
const int RDP_HOLD = 90 * SECOND;     // an order holds the seat's next one this long, and is refused if no tower stands by then
const int RDP_PEND = 180 * SECOND;    // an order counts toward its post's towers this long
const int RDP_TRIED = 300 * SECOND;   // a refused post waits this long
array<float> gRdmLost(16, 0.f);
array<int> gRdmLostAt(16, 0);
array<float> gRdmRaids(16, 0.f);   // apex-patch (local) 159: decayed like the lost metal
array<float> gRdmBig(16, 0.f);
array<float> gRdmCur(16, 0.f);
array<int> gRdmLast(16, -999999);
array<bool> gRdmQual(16, false);
array<int> gRdpG1L;
array<int> gRdpG1H;
array<int> gRdpG2;
array<int> gRdpA1L;
array<int> gRdpA1H;
array<int> gRdpA2;
array<int> gRdpGAll;
array<int> gRdpAAll;
bool gRdpIdsOk = false;
array<AIFloat3> gRdpOrdAt;
array<int> gRdpOrdFrame;
array<int> gRdpOrdDom;
array<AIFloat3> gRdpTriedAt;
array<int> gRdpTriedFrame;
array<int> gRdpTriedDom;   // apex-patch (local) 159: a refused ground post does not bar the air one
int gRdpAt = -999999;
bool gRdpOk = false;
AIFloat3 gRdpPos;
int gRdpDom = 0;
int gRdpSec = 0;
int gRdpHave = 0;
float gRdpCover = 0.f;
float gRdpMax = 0.f;
int gRdpRefused = 0;
// apex-patch (local) 166 (spec docs/superpowers/specs/2026-12-19-apex-raid-posts-v2-design.md)
array<float> gRdmSumX(16, 0.f);   // loss-weighted position sum of a sector key (weight costM), faded with the lost metal
array<float> gRdmSumZ(16, 0.f);
array<float> gRdmSumW(16, 0.f);
array<int> gRdpHotAt(16, -999999);
array<string> gRdpFromS(16, "rim");
array<int> gRdpOrdSeen;   // parallel to gRdpOrdAt: the towers of its domain standing within 300 at order time, -1 once counted built
array<int> gRdpOrdN(2, 0);   // per domain: orders, built, refused
array<int> gRdpBltN(2, 0);
array<int> gRdpRefN(2, 0);
int gRdpSumAt = 0;

bool RdpOn()
{
	return ai.GetTunable("apex_raid_posts", TUNE_RAID_POSTS) > 0.f;
}

bool RdpV2On()   // apex-patch (local) 166
{
	return ai.GetTunable("apex_raidmem_v2", TUNE_RAIDMEM_V2) > 0.f;
}

int RdpHelpers()   // apex-patch (local) 166
{
	return int(ai.GetTunable("apex_raidmem_helpers", TUNE_RAIDMEM_HELPERS));
}

void RdpAdd(array<int>& rdL, const string& in rdN)
{
	CCircuitDef@ rdD = ai.GetCircuitDef(rdN);
	if (rdD !is null)
		rdL.insertLast(int(rdD.id));
}

// every name is in the unitdefs; a def a game lacks is simply not in its list
void RdpIds()
{
	if (gRdpIdsOk)
		return;
	gRdpIdsOk = true;
	RdpAdd(gRdpG1L, "armllt");
	RdpAdd(gRdpG1L, "corllt");
	RdpAdd(gRdpG1L, "leglht");
	RdpAdd(gRdpG1H, "armhlt");
	RdpAdd(gRdpG1H, "corhlt");
	RdpAdd(gRdpG1H, "legdtr");
	RdpAdd(gRdpG2, "armpb");
	RdpAdd(gRdpG2, "corvipe");
	RdpAdd(gRdpG2, "legapopupdef");
	RdpAdd(gRdpA1L, "armrl");
	RdpAdd(gRdpA1L, "corrl");
	RdpAdd(gRdpA1L, "legrl");
	RdpAdd(gRdpA1H, "armcir");
	RdpAdd(gRdpA1H, "cormadsam");
	RdpAdd(gRdpA1H, "legrhapsis");
	RdpAdd(gRdpA2, "armflak");
	RdpAdd(gRdpA2, "corflak");
	RdpAdd(gRdpA2, "legflak");
	for (uint rdI = 0; rdI < gRdpG1L.length(); ++rdI)
		gRdpGAll.insertLast(gRdpG1L[rdI]);
	for (uint rdI = 0; rdI < gRdpG1H.length(); ++rdI)
		gRdpGAll.insertLast(gRdpG1H[rdI]);
	for (uint rdI = 0; rdI < gRdpG2.length(); ++rdI)
		gRdpGAll.insertLast(gRdpG2[rdI]);
	for (uint rdI = 0; rdI < gRdpA1L.length(); ++rdI)
		gRdpAAll.insertLast(gRdpA1L[rdI]);
	for (uint rdI = 0; rdI < gRdpA1H.length(); ++rdI)
		gRdpAAll.insertLast(gRdpA1H[rdI]);
	for (uint rdI = 0; rdI < gRdpA2.length(); ++rdI)
		gRdpAAll.insertLast(gRdpA2[rdI]);
}

const array<int>@ RdpAll(int rdDom)
{
	if (rdDom == 1)
		return gRdpAAll;
	return gRdpGAll;
}

// cls 0 = the light T1 tower, 1 = the T1 heavy, 2 = the T2 tower
const array<int>@ RdpList(int rdDom, int rdCls)
{
	if (rdDom == 1) {
		if (rdCls == 0)
			return gRdpA1L;
		if (rdCls == 1)
			return gRdpA1H;
		return gRdpA2;
	}
	if (rdCls == 0)
		return gRdpG1L;
	if (rdCls == 1)
		return gRdpG1H;
	return gRdpG2;
}

int RdpSector(const AIFloat3& in rdAt, const AIFloat3& in rdC)
{
	const float rdA = atan2(rdAt.z - rdC.z, rdAt.x - rdC.x) + RDP_PI;
	int rdS = int(rdA / (RDP_PI * 0.25f));
	if (rdS > 7)
		rdS = 7;
	if (rdS < 0)
		rdS = 0;
	return rdS;
}

float RdpLostNow(uint rdK)
{
	const float rdHalf = ai.GetTunable("apex_raidmem_half_s", TUNE_RAIDMEM_HALF_S) * float(SECOND);
	if (rdHalf <= 1.f)
		return gRdmLost[rdK];
	return gRdmLost[rdK] * pow(0.5f, float(ai.frame - gRdmLostAt[rdK]) / rdHalf);
}

// apex-patch (local) 159: raid count and the biggest raid fade with the lost metal's half-life (both are stamped by gRdmLostAt)
float RdpFadeNow(uint rdK)
{
	const float rdHalf = ai.GetTunable("apex_raidmem_half_s", TUNE_RAIDMEM_HALF_S) * float(SECOND);
	if (rdHalf <= 1.f)
		return 1.f;
	return pow(0.5f, float(ai.frame - gRdmLostAt[rdK]) / rdHalf);
}

float RdpRaidsNow(uint rdK)
{
	return gRdmRaids[rdK] * RdpFadeNow(rdK);
}

float RdpBigNow(uint rdK)
{
	return gRdmBig[rdK] * RdpFadeNow(rdK);
}

// apex-patch (local) 159: our standing defence metal of ONE domain near the post (AA for air, ground guns for ground)
float RdpCoverM(const AIFloat3& in rdP, float rdR, int rdDom)
{
	const array<int>@ rdL = RdpAll(rdDom);
	float rdM = 0.f;
	for (uint rdI = 0; rdI < gProtPos[PROT_DEF].length(); ++rdI) {
		if (rdI >= gProtDefId[PROT_DEF].length())
			break;
		const int rdD = gProtDefId[PROT_DEF][rdI];
		if ((rdD <= 0) || (rdD > Catalog::gDefCount) || (rdL.find(rdD) < 0))
			continue;
		if (gProtPos[PROT_DEF][rdI].distance2D(rdP) < rdR)
			rdM += Catalog::gCostM[rdD];
	}
	return rdM;
}

bool RdpBooking()
{
	return RdpOn() && Base::gAnchorSet
		&& (float(ai.frame) >= ai.GetTunable("apex_raidmem_from_s", TUNE_RAIDMEM_FROM_S) * float(SECOND));
}

// Our finished building or constructor killed by an identified (or shell-named) enemy, main.as UnitDestroyedByInner.
void RdpNoteLoss(const AIFloat3& in rdAt, const CCircuitDef@ rdMine, const CCircuitDef@ rdAtk)
{
	if ((rdMine is null) || (rdMine.costM <= 0.f) || !RdpBooking() || !OnMap(rdAt))
		return;
	// apex-patch (local) 166: no killer (dead or unseen, a bomber's) books only when their air was seen near it just now
	if ((rdAtk is null) && (!RdpV2On() || !AatAirSeenNear(rdAt, ai.GetTunable("apex_raidmem_air_seen_r", TUNE_RAIDMEM_AIR_SEEN_R),
			int(ai.GetTunable("apex_raidmem_air_seen_s", TUNE_RAIDMEM_AIR_SEEN_S)) * SECOND)))
		return;
	if (Catalog::gMobile[int(rdMine.id)] && !Catalog::gBuilder[int(rdMine.id)])
		return;
	if (rdAt.distance2D(Base::gAnchor) > BaseR() + 800.f)
		return;
	bool rdAir = (rdAtk !is null) && rdAtk.IsAbleToFly();
	if (!rdAir && RdpV2On() && AatAirSeenNear(rdAt, ai.GetTunable("apex_raidmem_air_seen_r", TUNE_RAIDMEM_AIR_SEEN_R),
			int(ai.GetTunable("apex_raidmem_air_seen_s", TUNE_RAIDMEM_AIR_SEEN_S)) * SECOND))
		rdAir = true;   // apex-patch (local) 166: their air was over it
	const uint rdK = uint(RdpSector(rdAt, Base::gAnchor) * 2 + (rdAir ? 1 : 0));
	gRdmRaids[rdK] = RdpRaidsNow(rdK);   // 159: fade to now before the stamp moves
	gRdmBig[rdK] = RdpBigNow(rdK);
	const float rdFd = RdpFadeNow(rdK);   // apex-patch (local) 166: the position sums fade with the lost metal
	gRdmSumX[rdK] = gRdmSumX[rdK] * rdFd + rdAt.x * rdMine.costM;
	gRdmSumZ[rdK] = gRdmSumZ[rdK] * rdFd + rdAt.z * rdMine.costM;
	gRdmSumW[rdK] = gRdmSumW[rdK] * rdFd + rdMine.costM;
	gRdmLost[rdK] = RdpLostNow(rdK) + rdMine.costM;
	gRdmLostAt[rdK] = ai.frame;
	if (ai.frame - gRdmLast[rdK] > 60 * SECOND) {
		gRdmRaids[rdK] += 1.f;
		gRdmCur[rdK] = 0.f;
	}
	gRdmCur[rdK] += rdMine.costM;
	if (gRdmCur[rdK] > gRdmBig[rdK])
		gRdmBig[rdK] = gRdmCur[rdK];
	gRdmLast[rdK] = ai.frame;
}

// on the base rim along the sector's bisector, pulled inward until it is on the map
AIFloat3 RdpPostAt(int rdSec)
{
	const float rdAng = (float(rdSec) + 0.5f) * (RDP_PI * 0.25f) - RDP_PI;
	float rdR = BaseR();
	AIFloat3 rdP = Base::gAnchor + AIFloat3(cos(rdAng), 0.f, sin(rdAng)) * rdR;
	for (int rdI = 0; (rdI < 8) && !OnMap(rdP); ++rdI) {
		rdR *= 0.8f;
		rdP = Base::gAnchor + AIFloat3(cos(rdAng), 0.f, sin(rdAng)) * rdR;
	}
	return rdP;
}

// apex-patch (local) 166: the loss-weighted centre of a sector key's raids
bool RdpCentre(uint rdK, AIFloat3& out rdC)
{
	if (!RdpV2On() || (gRdmSumW[rdK] <= 1.f))
		return false;
	rdC = AIFloat3(gRdmSumX[rdK] / gRdmSumW[rdK], 0.f, gRdmSumZ[rdK] / gRdmSumW[rdK]);
	return OnMap(rdC);
}

// apex-patch (local) 166: the post of a sector key: the raid centre pulled apex_raidmem_pullback toward the anchor and held inside
// BaseR, else 159's rim post
AIFloat3 RdpPostFor(uint rdK, bool& out rdCentre)
{
	rdCentre = false;
	AIFloat3 rdC;
	if (RdpCentre(rdK, rdC)) {
		const float rdDx = rdC.x - Base::gAnchor.x;
		const float rdDz = rdC.z - Base::gAnchor.z;
		const float rdDist = sqrt(rdDx * rdDx + rdDz * rdDz);
		float rdRes = rdDist - ai.GetTunable("apex_raidmem_pullback", TUNE_RAIDMEM_PULLBACK);
		if (rdRes < 0.f)
			rdRes = 0.f;
		if (rdRes > BaseR())
			rdRes = BaseR();
		AIFloat3 rdQ = Base::gAnchor;
		if (rdDist > 1.f)
			rdQ = Base::gAnchor + AIFloat3(rdDx / rdDist, 0.f, rdDz / rdDist) * rdRes;
		if (OnMap(rdQ)) {
			rdCentre = true;
			return rdQ;
		}
	}
	return RdpPostAt(int(rdK / 2));
}

// apex-patch (local) 166: a tower of ours the raid memory ordered at this place (the helpers' and the crew's target)
bool RdpPostTarget(const CCircuitDef@ rdTd, const AIFloat3& in rdTp)
{
	if (IsbTarget(rdTd, rdTp))   // apex-patch (local) 198: a beach turret takes the raid posts' helpers
		return true;
	if (!RdpV2On() || (rdTd is null))
		return false;
	RdpIds();
	const int rdTid = int(rdTd.id);
	if ((RdpAll(0).find(rdTid) < 0) && (RdpAll(1).find(rdTid) < 0))
		return false;
	for (uint rdI = 0; rdI < gRdpOrdAt.length(); ++rdI)
		if ((ai.frame - gRdpOrdFrame[rdI] < RDP_PEND) && (gRdpOrdAt[rdI].distance2D(rdTp) <= 300.f))
			return true;
	return false;
}

bool RdpStageT2()
{
	for (uint rdI = 0; rdI < Factory::gFacUnits.length(); ++rdI) {
		CCircuitUnit@ rdF = Factory::gFacUnits[rdI];
		if ((rdF is null) || (rdF.circuitDef is null))
			continue;
		if (PlantTier(int(rdF.circuitDef.id)) >= 2)
			return true;
	}
	return false;
}

int RdpOrdNear(const AIFloat3& in rdP, float rdR, int rdWithin, int rdDom)
{
	int rdN = 0;
	for (uint rdI = 0; rdI < gRdpOrdAt.length(); ++rdI)
		if ((ai.frame - gRdpOrdFrame[rdI] < rdWithin) && (gRdpOrdDom[rdI] == rdDom) && (gRdpOrdAt[rdI].distance2D(rdP) <= rdR))
			++rdN;
	return rdN;
}

int RdpOrdRecent(int rdWithin)
{
	int rdN = 0;
	for (uint rdI = 0; rdI < gRdpOrdFrame.length(); ++rdI)
		if (ai.frame - gRdpOrdFrame[rdI] < rdWithin)
			++rdN;
	return rdN;
}

bool RdpTried(const AIFloat3& in rdP, int rdDom)
{
	for (uint rdI = 0; rdI < gRdpTriedAt.length(); ++rdI)
		if ((gRdpTriedDom[rdI] == rdDom) && (gRdpTriedAt[rdI].distance2D(rdP) <= 400.f))
			return true;
	return false;
}

// an order with no tower of its domain standing near it after RDP_HOLD was refused: the post waits RDP_TRIED (111's rule)
void RdpSettle()
{
	for (int rdI = int(gRdpOrdAt.length()) - 1; rdI >= 0; --rdI) {
		const uint rdK = uint(rdI);
		if (ai.frame - gRdpOrdFrame[rdK] < RDP_HOLD)
			continue;
		array<AIFloat3> rdNear;
		HfStanding(RdpAll(gRdpOrdDom[rdK]), gRdpOrdAt[rdK], 300.f, rdNear);
		const uint rdSk = uint(RdpSector(gRdpOrdAt[rdK], Base::gAnchor) * 2 + gRdpOrdDom[rdK]);   // apex-patch (local) 166
		if ((gRdpOrdSeen[rdK] >= 0) && (int(rdNear.length()) > gRdpOrdSeen[rdK])) {   // 166: more towers than at order time, once per order
			gRdpOrdSeen[rdK] = -1;
			++gRdpBltN[uint(gRdpOrdDom[rdK])];
			RdpLog(rdSk, gRdpOrdAt[rdK], int(rdNear.length()), 0.f, "-", "built");
		}
		if ((gRdpOrdSeen[rdK] < 0) || (rdNear.length() > 0))
			continue;   // counted built is never refused
		RdpLog(rdSk, gRdpOrdAt[rdK], 0, 0.f, "-", "refused");
		++gRdpRefN[uint(gRdpOrdDom[rdK])];
		gRdpTriedAt.insertLast(gRdpOrdAt[rdK]);
		gRdpTriedFrame.insertLast(ai.frame);
		gRdpTriedDom.insertLast(gRdpOrdDom[rdK]);   // 159
		gRdpOrdAt.removeAt(rdK);
		gRdpOrdFrame.removeAt(rdK);
		gRdpOrdDom.removeAt(rdK);
		gRdpOrdSeen.removeAt(rdK);   // apex-patch (local) 166
		++gRdpRefused;
	}
	for (int rdI = int(gRdpTriedAt.length()) - 1; rdI >= 0; --rdI)
		if (ai.frame - gRdpTriedFrame[uint(rdI)] >= RDP_TRIED) {
			gRdpTriedAt.removeAt(uint(rdI));
			gRdpTriedFrame.removeAt(uint(rdI));
			gRdpTriedDom.removeAt(uint(rdI));   // 159
		}
}

void RdpLog(uint rdK, const AIFloat3& in rdP, int rdHave, float rdWant, const string& in rdDef, const string& in rdWhy)
{
	AiLog(Factory::T() + "apex: raid-mem t=" + ai.teamId + " sec=" + (rdK / 2) + " dom=" + (((rdK % 2) == 1) ? "air" : "ground")
		+ " raids=" + int(RdpRaidsNow(rdK) + 0.5f) + " lost=" + int(RdpLostNow(rdK)) + " big=" + int(RdpBigNow(rdK))
		+ " post=" + int(rdP.x) + "," + int(rdP.z) + " have=" + rdHave + " want=" + int(rdWant) + " def=" + rdDef
		+ " why=" + rdWhy + " from=" + gRdpFromS[rdK] + " ev=" + rdWhy + " helpers=" + RdpHelpers());   // apex-patch (local) 166
}

// apex-patch (local) 166: orders, towers built and refused per domain, every 120 s once any order exists
void RdpSum()
{
	if (!RdpV2On() || (ai.frame < gRdpSumAt) || ((gRdpOrdN[0] + gRdpOrdN[1]) <= 0))
		return;
	gRdpSumAt = ai.frame + 120 * SECOND;
	AiLog(Factory::T() + "apex: raid-mem-sum t=" + ai.teamId + " ground(o=" + gRdpOrdN[0] + ",b=" + gRdpBltN[0] + ",r=" + gRdpRefN[0]
		+ ") air(o=" + gRdpOrdN[1] + ",b=" + gRdpBltN[1] + ",r=" + gRdpRefN[1] + ")");
}

// Every 5 s: the qualifying sector and domain with the most metal lost that still wants towers.
void RdpRefresh()
{
	if (ai.frame - gRdpAt < 5 * SECOND)
		return;
	gRdpAt = ai.frame;
	gRdpOk = false;
	if (!RdpBooking())
		return;
	RdpIds();
	RdpSettle();
	RdpSum();   // apex-patch (local) 166
	if (RdpOrdRecent(RDP_HOLD) > 0)
		return;   // one post order in flight per seat
	const float rdM = ai.GetTunable("apex_raid_post_m", TUNE_RAID_POST_M);
	const float rdCovK = ai.GetTunable("apex_raid_post_cover", TUNE_RAID_POST_COVER);
	const float rdMax = ai.GetTunable("apex_raid_post_max", TUNE_RAID_POST_MAX);
	float rdBest = 0.f;
	for (uint rdK = 0; rdK < 16; ++rdK) {
		if (gRdmLast[rdK] < 0)
			continue;
		const float rdL = RdpLostNow(rdK);
		if ((RdpRaidsNow(rdK) < 1.5f) && (rdL < rdM))   // 159: two raids, faded, still read 1.5+ for a while
			continue;
		const int rdSec = int(rdK / 2);
		const int rdDom = int(rdK % 2);
		bool rdCen = false;
		const AIFloat3 rdP = RdpPostFor(rdK, rdCen);   // apex-patch (local) 166: the raid centre pulled back, else the rim
		gRdpFromS[rdK] = rdCen ? "centre" : "rim";
		if (!gRdmQual[rdK]) {
			gRdmQual[rdK] = true;
			RdpLog(rdK, rdP, -1, rdMax, "-", "qualifies");
		}
		if (!OnMap(rdP) || RdpTried(rdP, rdDom))
			continue;
		if (MetalShort(0.f) && (ai.frame - gRdmLast[rdK] >= 120 * SECOND))
			continue;
		const float rdCov = RdpCoverM(rdP, 600.f, rdDom);
		if (rdCov >= rdCovK * RdpBigNow(rdK))
			continue;
		array<AIFloat3> rdStand;
		HfStanding(RdpAll(rdDom), rdP, 600.f, rdStand);
		const int rdHave = int(rdStand.length()) + RdpOrdNear(rdP, 600.f, RDP_PEND, rdDom);
		if (float(rdHave) >= rdMax)
			continue;
		// apex-patch (local) 166: a centre post waits for the sector to go quiet and the ground at it to read safe
		if (rdCen && ((ai.frame - gRdmLast[rdK] < int(ai.GetTunable("apex_raidmem_quiet_s", TUNE_RAIDMEM_QUIET_S)) * SECOND)
				|| Builder::SiteLiveHot(rdP))) {
			if (ai.frame - gRdpHotAt[rdK] >= 30 * SECOND) {
				gRdpHotAt[rdK] = ai.frame;
				RdpLog(rdK, rdP, rdHave, rdMax, "-", "hot");
			}
			continue;
		}
		if (rdL <= rdBest)
			continue;
		rdBest = rdL;
		gRdpOk = true;
		gRdpPos = rdP;
		gRdpDom = rdDom;
		gRdpSec = rdSec;
		gRdpHave = rdHave;
		gRdpCover = rdCov;
		gRdpMax = rdMax;
	}
}

// This hand's tower for the post: the stage's own, else the T1 heavy once a light one stands, else the light one.
CCircuitDef@ RdpPick(CCircuitUnit@ rdU)
{
	RdpIds();
	const array<int>@ rdB = Catalog::BuildsOf(int(rdU.circuitDef.id));
	if (rdB is null)
		return null;
	array<AIFloat3> rdLight;
	HfStanding(RdpList(gRdpDom, 0), gRdpPos, 600.f, rdLight);
	array<int> rdOrd;
	if (RdpStageT2()) {
		rdOrd.insertLast(2);
		rdOrd.insertLast(1);
		rdOrd.insertLast(0);
	} else {
		if (rdLight.length() > 0)
			rdOrd.insertLast(1);
		rdOrd.insertLast(0);
	}
	for (uint rdI = 0; rdI < rdOrd.length(); ++rdI) {
		const array<int>@ rdL = RdpList(gRdpDom, rdOrd[rdI]);
		for (uint rdJ = 0; rdJ < rdL.length(); ++rdJ) {
			if ((rdL[rdJ] > 0) && (rdB.find(rdL[rdJ]) >= 0) && Catalog::gAvailable[rdL[rdJ]])
				return Catalog::Def(rdL[rdJ]);
		}
	}
	return null;
}

void RdpNoteOrder()
{
	for (int rdI = int(gRdpOrdAt.length()) - 1; rdI >= 0; --rdI)
		if (ai.frame - gRdpOrdFrame[uint(rdI)] >= RDP_PEND) {
			gRdpOrdAt.removeAt(uint(rdI));
			gRdpOrdFrame.removeAt(uint(rdI));
			gRdpOrdDom.removeAt(uint(rdI));
			gRdpOrdSeen.removeAt(uint(rdI));   // apex-patch (local) 166
		}
	gRdpOrdAt.insertLast(gRdpPos);
	gRdpOrdFrame.insertLast(ai.frame);
	gRdpOrdDom.insertLast(gRdpDom);
	{   // apex-patch (local) 166: the towers standing now, so only a new one counts as built
		array<AIFloat3> rdBase;
		HfStanding(RdpAll(gRdpDom), gRdpPos, 300.f, rdBase);
		gRdpOrdSeen.insertLast(int(rdBase.length()));
	}
	++gRdpOrdN[uint(gRdpDom)];
	gRdpOk = false;   // 159: one order per refresh; the next waits for RdpRefresh (which holds RDP_HOLD)
}
void HfLog(const string& in hfEv, const string& in hfDef, const AIFloat3& in hfP, bool hfForce)
{
	if (!hfForce && (ai.frame < gHfLogAt))
		return;
	gHfLogAt = ai.frame + 60 * SECOND;
	AiLog(Factory::T() + "apex: " + hfEv + " t=" + ai.teamId + " def=" + hfDef + " have=" + HfHave() + " want="
		+ HfWant() + " pressed=" + (gHfPressed ? 1 : 0) + " foeM=" + int(gHfFoeM) + " ourM=" + int(gHfOurM)
		+ " at=" + int(hfP.x) + "," + int(hfP.z) + " markSkip=" + gHfMarkSkip);   // 118
}

// Ground guns that reach our base edge, by Military::DgStr; for the danger pass.
float HomeGunStrength(int& out n)
{
	n = 0;
	float s = 0.f;
	const bool wall = WallStands();
	for (uint i = 0; i < gProtPos[PROT_DEF].length(); ++i) {
		const int d = (i < gProtDefId[PROT_DEF].length()) ? gProtDefId[PROT_DEF][i] : -1;
		if ((d <= 0) || (d > Catalog::gDefCount))
			continue;
		const AIFloat3 p = gProtPos[PROT_DEF][i];
		const float rim = wall ? WallRimDist(p) : p.distance2D(Builder::gHomePos);
		if (rim > Catalog::gLandRange[d])
			continue;
		++n;
		s += Military::DgStr(d);
	}
	return s;
}

}  // namespace Market
