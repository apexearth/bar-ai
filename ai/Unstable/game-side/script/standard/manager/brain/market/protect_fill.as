namespace Market {
// THE SITE AUCTION, CACHED PER DEF. Everything in the per-site loop except
// the walk is unit-independent (threat, stake, cover, hazard move on their
// own clocks), yet it re-ran for every defence def of every builder on every
// election: measured 61s of one 686s game inside prot.loop alone, and the
// 37-69ms spikes he can feel at 5x speed. The fill computes each site's
// PREVENTED loss at most once per def per two seconds; the election keeps
// only the walk-weighted argmax. The arithmetic inside is unchanged.
array<array<float>@> gDsPrev;
// Per def, for the fill gDsPrev[d] holds: the slots with prev > 0 by prev, high first, and the
// marked (prev < 0) slots in index order. Rebuilt when the fill hands over a new array.
array<int> gDsOrdAt;
array<array<int>@> gDsOrdOf;
array<array<int>@> gDsNegOf;
const array<int>@ DsOrder(int d, const array<float>@ prevs)
{
	if (int(gDsOrdAt.length()) <= d) {
		gDsOrdAt.resize(uint(d) + 1);
		gDsOrdOf.resize(uint(d) + 1);
		gDsNegOf.resize(uint(d) + 1);
	}
	const int stamp = (d < int(gDsAt.length())) ? gDsAt[d] : -1;
	if ((gDsOrdOf[d] !is null) && (gDsOrdAt[d] == stamp) && (gDsOrdOf[d].length() + gDsNegOf[d].length() <= prevs.length()))
		return gDsOrdOf[d];
	array<int> ord;
	array<int> neg;
	for (uint i = 0; i < prevs.length(); ++i) {
		const float p = prevs[i];
		if (p < 0.f) {
			neg.insertLast(int(i));
			continue;
		}
		if (p <= 0.f)
			continue;
		uint at = ord.length();
		while ((at > 0) && (prevs[uint(ord[at - 1])] < p))
			--at;
		ord.insertAt(at, int(i));
	}
	gDsOrdAt[d] = stamp;
	@gDsOrdOf[d] = ord;
	@gDsNegOf[d] = neg;
	return ord;
}
int gDsFirstN = 0;   // never-filled defs given the extra slot this frame
array<array<float>@> gDsX;
array<array<float>@> gDsZ;
array<array<bool>@> gDsFront;
array<array<bool>@> gDsRing;
array<array<bool>@> gDsWall;
array<array<int>@> gDsKeep;   // keep-out gap id of a site, -1 for every other kind
array<array<bool>@> gDsKnot;  // a site beside one of our gun knots
array<array<float>@> gDsKappa;
array<array<float>@> gDsSpread;   // 131: the T2 spread term per site
array<array<float>@> gDsFace;
array<array<float>@> gDsSup;  // standing gun cover (ours and allies') at the site
array<float> gDsWave;         // the def's knot wave at its last fill
array<int> gDsAt;
array<int> gDsT2Stamp;   // 131: gSpT2Stamp at a T2 def's last fill
array<int> gDsLineN;
int gDsFillFrame = -1;
int gDsFillN = 0;
// The base's own front guns (his 2026-10-04: "we protect our metal extractors,
// but we don't protect our base ... we need medium turrets and the heavy laser
// turrets"). The push itself is in decide.as.
int gBaseFrontOn = -1;
int gBaseFrontHits = 0;   // base-front pushes, logged on elec-slice
bool BaseFrontOn()
{
	if (gBaseFrontOn < 0)
		gBaseFrontOn = (ai.GetTunable("apex_base_front", TUNE_BASE_FRONT) > 0.5f) ? 1 : 0;
	return gBaseFrontOn > 0;
}

// A wall slot's share of the pull by bearing: the line and a mex's first gun
// at the line weight, a ring slot by its angle to the enemy (the rear
// minimum while the line has an open slot).
float WallDirW(uint si, const AIFloat3& in s, bool isMexG, const AIFloat3& in foeP,
		bool foePOk, bool lineOpen, float lw, float rear)
{
	float dirW = 1.f;
	if (isMexG || WallSlotLine(si)) {
		if (lw > 1.f)
			dirW = lw;
	} else if (foePOk) {
		AIFloat3 toS = s - gWallMid;
		AIFloat3 toF = foeP - gWallMid;
		const float lS = sqrt(toS.SqLength2D());
		const float lF = sqrt(toF.SqLength2D());
		if ((lS > 1.f) && (lF > 1.f)) {
			const float cosA = (toS.x * toF.x + toS.z * toF.z) / (lS * lF);
			const float w01 = 0.5f + 0.5f * cosA;
			dirW = rear + (1.f - rear) * w01;
			if (lineOpen)
				dirW = rear;
		}
	}
	return dirW;
}

// Water anywhere a ring of probes inside reach can find it.
bool WaterInReach(const AIFloat3& in s, float r)
{
	if (ai.GetElevationAt(s) < 0.f)
		return true;
	for (int k = 0; k < 8; ++k) {
		const float ang = 6.2831853f * float(k) / 8.f;
		for (int j = 1; j <= 2; ++j) {
			const AIFloat3 p = s + AIFloat3(cos(ang), 0.f, sin(ang)) * (r * 0.5f * float(j));
			if (OnMap(p) && (ai.GetElevationAt(p) < -8.f))
				return true;
		}
	}
	return false;
}

// apex-patch (local) 131: T2 GUNS SPREAD ALONG THE FRONT (user 2026-12-18: "spread the t2 defences ... wide front,
// t2 defenses clumped"; "Diminishing per neighbour"). The keep-out gap with the most stake behind it never reads covered
// while the wave dwarfs the guns, so every T2 gun went to it (t7: 10 Doombringers in 1,900 x 1,200). Each T2+ gun of
// ours or an ally's standing within this gun's reach of the site multiplies its value by apex_t2_spread.
int gSpAllyAt = -999999, gSpOwnStamp = -1, gSpKAt = -1;
int gSpT2Stamp = 0;     // bumped only when OUR set of T2+ guns changes (a T1 tower coming or going is not a reason to refill)
int gSpOwnT2N = -1;
float gSpOwnT2Sum = 0.f;
float gSpK = 1.f;
array<AIFloat3> gSpP;   // standing T2+ guns, ours and allies' (deduped), rebuilt when either list changes
void SpListFill()
{
	AllyStaticsSync();
	if ((gSpAllyAt == gAllyStAt) && (gSpOwnStamp == gProtDefStamp))
		return;
	gSpAllyAt = gAllyStAt;
	gSpOwnStamp = gProtDefStamp;
	gSpP.resize(0);
	for (uint t2lI = 0; (t2lI < gProtPos[PROT_DEF].length()) && (t2lI < gProtDefId[PROT_DEF].length()); ++t2lI)
		if (DrAdvancedGun(gProtDefId[PROT_DEF][t2lI]))
			gSpP.insertLast(gProtPos[PROT_DEF][t2lI]);
	const uint t2lOwnN = gSpP.length();
	float t2lSum = 0.f;
	for (uint t2lK = 0; t2lK < t2lOwnN; ++t2lK)
		t2lSum += gSpP[t2lK].x + gSpP[t2lK].z * 3.f;
	if ((int(t2lOwnN) != gSpOwnT2N) || (t2lSum != gSpOwnT2Sum)) {
		gSpOwnT2N = int(t2lOwnN);
		gSpOwnT2Sum = t2lSum;
		++gSpT2Stamp;
	}
	for (uint t2lJ = 0; (t2lJ < gAllyStPos.length()) && (t2lJ < gAllyStDef.length()); ++t2lJ) {
		if (!DrAdvancedGun(gAllyStDef[t2lJ]))
			continue;
		bool t2lMine = false;   // the ally list may hold our own guns: never count one twice
		for (uint t2lK = 0; t2lK < t2lOwnN; ++t2lK) {
			if (gSpP[t2lK].distance2D(gAllyStPos[t2lJ]) < 1.f) {
				t2lMine = true;
				break;
			}
		}
		if (!t2lMine)
			gSpP.insertLast(gAllyStPos[t2lJ]);
	}
}
int SpT2Stamp()
{
	SpListFill();
	return gSpT2Stamp;
}
float PfSpreadMul(int t2sD, const AIFloat3& in t2sS, float t2sR)
{
	if (!DrAdvancedGun(t2sD))
		return 1.f;
	if (gSpKAt != ai.frame) {
		gSpKAt = ai.frame;
		gSpK = ai.GetTunable("apex_t2_spread", TUNE_T2_SPREAD);
	}
	if ((gSpK < 0.f) || (gSpK >= 1.f))
		return 1.f;
	SpListFill();
	int t2sN = 0;
	for (uint t2sI = 0; t2sI < gSpP.length(); ++t2sI)
		if (gSpP[t2sI].distance2D(t2sS) <= t2sR)
			++t2sN;
	return pow(gSpK, float(t2sN));
}

void DefSiteFill(int d, float reach, float adds, float mexFloorWave,
		float siteWave, float siegeFrac)
{
	const bool waterOnly = !Catalog::gHitsLand[d] && (Catalog::gAirT[d] <= 0.01f)
			&& ((Catalog::gSurfT[d] > 0.01f) || (Catalog::gWaterT[d] > 0.f));
	if (int(gDsAt.length()) <= Catalog::gDefCount) {
		gDsPrev.resize(uint(Catalog::gDefCount + 1));
		gDsX.resize(uint(Catalog::gDefCount + 1));
		gDsZ.resize(uint(Catalog::gDefCount + 1));
		gDsFront.resize(uint(Catalog::gDefCount + 1));
		gDsRing.resize(uint(Catalog::gDefCount + 1));
		gDsWall.resize(uint(Catalog::gDefCount + 1));
		gDsKeep.resize(uint(Catalog::gDefCount + 1));
		gDsKnot.resize(uint(Catalog::gDefCount + 1));
		gDsKappa.resize(uint(Catalog::gDefCount + 1));
		gDsSpread.resize(uint(Catalog::gDefCount + 1));
		gDsFace.resize(uint(Catalog::gDefCount + 1));
		gDsSup.resize(uint(Catalog::gDefCount + 1));
		gDsWave.resize(uint(Catalog::gDefCount + 1));
		gDsAt.resize(uint(Catalog::gDefCount + 1));
		gDsT2Stamp.resize(uint(Catalog::gDefCount + 1));
		gDsLineN.resize(uint(Catalog::gDefCount + 1));
	}
	// 4s, not 2: with the election memo in front of this, misses concentrate
	// the fills -- want.protect still ran 1.2s/min at 1700 m/s on the 2s
	// clock. Defence siting tolerates 4s staleness; the 2-fills-per-frame
	// cap below still bounds the worst frame.
	// Where a type of tower goes is re-ranked once a minute.
	// apex-patch (local) 131: ...except a T2 def once a gun of ours has joined or left: the spread term (PfSpreadMul)
	// would read the old guns for up to a minute and send the next gun to the same gap (review 131).
	const bool t2Stale = DrAdvancedGun(d) && (gDsT2Stamp[d] != SpT2Stamp());
	if (Gate(GATE_FILL_CACHE, (gDsAt[d] > 0) && (ai.frame - gDsAt[d] < 60 * SECOND) && !t2Stale))
		return;
	// A bound on WORK per frame, not on defence: one frame refreshes at most
	// two def fills; a def that already has a cache serves it one election
	// longer.
	//
	// THE CAP APPLIES TO UNCACHED DEFS TOO. It used to read
	// `(gDsAt[d] > 0) && (gDsFillN >= 2)`, so a def that had NEVER been filled
	// bypassed the throttle entirely -- the reasoning being that it "could
	// never enter at all" otherwise. That is false: elections run every frame,
	// so an uncached def gets its turn within a frame or two regardless. What
	// the exemption actually bought was an unbounded frame: the team-wide
	// defence catalogue took the candidate list from ~3 defs to 8-14, and
	// every new def filled on the frame it first appeared. N fills at several
	// ms each, uncapped, in one sim frame.
	if (gDsFillFrame != ai.frame) {
		gDsFillFrame = ai.frame;
		gDsFillN = 0;
		gDsFirstN = 0;
	}
	// ONE FILL PER FRAME, not two. Each costs ~5.5 ms once the base is large,
	// so two is an 11 ms frame from this source alone. The 4-second per-def
	// cache means one-per-frame still refreshes every def many times over --
	// spreading the same work across frames instead of stacking it, which is
	// the standing rule (apexearth: "we should calculate how many frames happen
	// in five seconds and spread out the processing unit by unit throughout the
	// frames... We split out that operation over time").
	// A DEF THAT HAS NEVER BEEN FILLED RETURNS AN EMPTY SITE LIST, and the
	// caller reads empty as "nowhere worth a gun" (def.nosite, 8,078 firings a
	// game, every one of them sites=0 and every one a heavy gun). "We did not
	// look" is not "there is nothing there". The old exemption for uncached
	// defs was unbounded -- 8-14 fills in one frame; this one is bounded at a
	// single extra fill per frame and ends as soon as each def has been filled
	// once.
	const bool neverFilled = (gDsAt[d] <= 0);
	const bool firstPass = neverFilled && (gDsFirstN < 1);
	if (Gate(GATE_FILL_FRAME, (gDsFillN >= 1) && !firstPass))
		return;
	if (firstPass)
		++gDsFirstN;
	++gDsFillN;
	gDsAt[d] = (ai.frame > 0) ? ai.frame : 1;
	gDsT2Stamp[d] = SpT2Stamp();   // 131
	const double _tSites = Perf::T0();
	// THE WALL REPLACES THE INTERIOR (apexearth 2026-08-30: towers blobbed
	// "right around our start area"; the asset-cluster candidates concentrate
	// where the metal is densest, which is always the spawn). With the wall on,
	// ground defence is offered perimeter slots instead of asset centroids,
	// front-line spots or closure-ring bearings; gates and the ally-front post
	// stay -- the concentration doctrine is orthogonal to the wall.
	const bool wallOn = ai.GetTunable("apex_wall", TUNE_WALL) > 0.f;
	array<AIFloat3> sites;
	uint nWall = 0;
	if (wallOn)
		nWall = PfWallSlots(sites);
	else
		PfGuardSites(reach, sites);
	const uint knot0 = sites.length();
	KnotSites(sites, d);
	// ...plus the ground beside every mex still without a gun. Rear sites,
	// so they take the mex floor and the stream stake like any asset site;
	// see MexGuardSites.
	const uint mexG0 = sites.length();
	MexGuardSites(sites, reach);
	const uint nAsset = sites.length();
	// THE DOORWAYS FIRST. apexearth 2026-08-29: "defend chokepoints ahead of
	// where the mexes are... prevent the enemy from getting in there." Every
	// gate of our held ground is a candidate; the fill's own pricing
	// (FrontedStakeAt + ShieldedStakeAlong on the enemy-away axis) already
	// values what a doorway shields, so gates win elections exactly where
	// something real stands behind them. The old single near-anchor choke
	// stays as the fallback while influence is too thin to own any ground.
	uint nGates = 0;
	if (ai.GetTunable("apex_choke_gates", TUNE_CHOKE_GATES) > 0.f)
		{
			array<AIFloat3> gates;
			nGates = Front::GateChokes(gates);
			for (uint gi = 0; gi < gates.length(); ++gi)
				sites.insertLast(gates[gi]);
		}
	if ((nGates == 0) && Base::gAnchorSet) {
		AIFloat3 cp;
		if (Front::FrontChoke(Base::gAnchor, cp)) {
			AIFloat3 site;
			if (!Front::BehindChoke(cp, 180.f, site))
				site = cp;
			sites.insertLast(site);
		}
	}
	// THE FRONT LINE IS OFFERED WHETHER OR NOT THE WALL IS ON.
	//
	// This read `!wallOn`, and the wall is on by default -- so front-line sites
	// were switched off entirely, and every measurement all session showed it:
	// 96% of defence sites came from the wall generator, the front generator
	// won 27 of 696, the ring won 0, and `front-towers` read "front sites won
	// 0x, 0 built, 0 standing" across a whole game. The wall follows the
	// BUILDING RIM, so with the front generator silent the only slots on offer
	// are wherever our buildings happen to be -- which is why 60% of chosen
	// sites land BEHIND the base and none of them face the enemy.
	//
	// apexearth, having asked for this repeatedly: "you never make any good
	// frontline defense, it never happens... frontline, frontline, frontline."
	// The wall keeps the rear and the flanks; the front generator supplies the
	// ground between us and them, and the auction prices both as it always has.
	if (ai.GetTunable("apex_front_line", TUNE_FRONT_LINE) > 0.f) {
		array<AIFloat3> line;
		if (Military::FrontBuildSpots(line)) {
			// BUILT A STEP BEHIND THE EDGE (his ruling: "both" -- setback
			// and escorts): a tower ON the contested edge dies as a frame
			// (s43: all defence task-deaths hurt-retreat/unreach); a few
			// hundred elmos back it finishes and still ranges the approach.
			const float back = ai.GetTunable("apex_def_setback", TUNE_DEF_SETBACK);
			for (uint fi = 0; fi < line.length(); ++fi) {
				AIFloat3 fp = line[fi];
				if (back > 1.f) {
					const AIFloat3 haven = gFarmSet ? gFarmPos
							: (Base::gAnchorSet ? Base::gAnchor : fp);
					AIFloat3 dirB = haven - fp;
					if (dirB.SqLength2D() > 1.f) {
						dirB.SafeNormalize2D();
						const AIFloat3 fp2 = fp + dirB * back;
						if (OnMap(fp2))
							fp = fp2;
					}
				}
				sites.insertLast(fp);
			}
		}
	}
	// EVERY OPEN APPROACH BEARING IS A CANDIDATE (apexearth: enemies attack
	// through the side; "our angle of defense has to be really flexible" --
	// on some maps we are completely surrounded). ClosureAdds already pays a
	// post for the bearings it newly closes, but the asset sites hug our own
	// metal and the front spots cover only hot bearings, so a cold flank
	// never held a site the credit could land on. One candidate per open ring
	// bearing, pulled inward so the def's own reach still covers the ring
	// point with margin (ProtCovered's 0.8). No arc constant: an off-map
	// bearing is a wall, a covered one is closed, and the auction prices the
	// rest individually -- surrounded means every bearing is for sale.
	const uint path0 = sites.length();
	RaidPathSites(sites, reach);
	const uint ringStart = sites.length();
	if (!wallOn && (ai.GetTunable("apex_def_ring", TUNE_DEF_RING) > 0.f)) {
		ClosurePrep();
		if (gClRingOk) {
			for (uint rb = 0; rb < gClRingP.length(); ++rb) {
				if (!gClRingOpen[rb])
					continue;
				AIFloat3 dirR = gClRingP[rb] - gClMid;
				if (dirR.SqLength2D() < NEAR_ZERO)
					continue;
				dirR.SafeNormalize2D();
				float rS = gClRingR - reach * 0.8f;
				if (rS < 64.f)
					rS = 64.f;
				const AIFloat3 rp = gClMid + dirR * rS;
				if (OnMap(rp))
					sites.insertLast(rp);
			}
		}
	}
	// A BACK PLAYER BUYS ITS DEFENCE AT THE FRONT ALLY'S DOOR (his ruling,
	// refusing to host the 8v8: turrets belong "in front of their allies
	// base who is in front of them"). Offered only while a teammate's base
	// stands between ours and the enemy (ShelterMate) -- a front player, and
	// every 1v1, adds nothing here. One candidate: that teammate's home pushed
	// one base-edge toward the enemy. It takes the unmet-target pull our own
	// rim would otherwise take (below). Its stake is that ally's
	// PUBLISHED economy (TV_ASSETM, defenceline.as) times our AnswerShare:
	// each back player buys its SHARE of the team's front guard -- each
	// instance sees only its own towers, so an unshared stake would stack
	// N players' full demand on the same door.
	const uint allyStart = sites.length();
	float allyStake = 0.f;
	AIFloat3 mh;
	const int mate = ShelterMate(mh);
	const bool sheltered = mate >= 0;
	if (wallOn)
		ClosurePrep();
	if (sheltered && gClRingOk && (wallOn
		|| (ai.GetTunable("apex_def_ring", TUNE_DEF_RING) > 0.f))) {
		AIFloat3 foeAt;
		if (FoeRef(foeAt)) {
			const float mAssets = ai.ReadTeamValue(mate,
					Military::TV_ASSETM, 0.f);
			AIFloat3 dirF = foeAt - mh;
			if ((mAssets > 1.f) && (dirF.SqLength2D() > 1.f)) {
				dirF.SafeNormalize2D();
				// Their perimeter, proxied by our own base extent (the only
				// extent a player can read). A gun there reaches out past it.
				float fwdD = gClRingR - Military::FoeReach();
				if (fwdD < 256.f)
					fwdD = 256.f;
				const AIFloat3 ap = mh + dirF * fwdD;
				if (OnMap(ap)) {
					sites.insertLast(ap);
					allyStake = mAssets * AnswerShare();
				}
			}
		}
	}
	// THE KEEP-OUT GAPS THIS SEAT OWNS (protect_keepout.as): the alliance
	// perimeter's open arcs, worst first. While one is open the wall's demand
	// pull goes to closing it, not to the rim slots.
	const uint keepStart = sites.length();
	array<int> keepIds;
	KoFillSites(sites, keepIds);
	const bool koOwn = keepIds.length() > 0;
	Perf::Add("prot.sites", _tSites);
	const double _tLoop = Perf::T0();
	array<float> prevA(sites.length(), 0.f);
	array<int> keepA(sites.length(), -1);
	array<float> xA(sites.length(), 0.f);
	array<float> zA(sites.length(), 0.f);
	array<bool> frontA(sites.length(), false);
	array<bool> ringA(sites.length(), false);
	array<bool> wallA(sites.length(), false);
	array<bool> knotA(sites.length(), false);
	array<float> kappaA(sites.length(), 1.f);
	array<float> spreadA(sites.length(), 1.f);   // 131
	array<float> faceA(sites.length(), 1.f);
	array<float> supA(sites.length(), 0.f);
	FacePrep();
	const float knotWave = KnotWave(adds);
	// AN UNMET TARGET IS DEMAND. DefenceTarget is the economic basis he chose
	// for the standing holding, but insurance pricing alone reads a quiet game
	// as no demand: threat at an unthreatened slot is ~0, every gate below
	// zeroes it, and the target sat at 680/20,021 while eight LLTs stood (the
	// per-def rank read armpb=0.0013 on a T2 hand -- defence could never win a
	// roulette). A wall standing BEFORE anything arrives is the product being
	// bought: every wall slot prices at least the unmet target amortized over
	// the exposure horizon. Held slots too -- a heavy gun behind a light one
	// is the only way the obligation can be spent once the rim is filled.
	//
	// ...AND NOT BEFORE THERE IS A BASE TO WALL. The pull is demand for a
	// wall standing before anything arrives; before the first factory has a
	// frame on the ground there is no base behind it, and at minute one it
	// priced a light tower at 2.4x the lab (target 1,538 around 150 metal of
	// mexes) -- measured, five towers in a row before the lab, lab at 8.3
	// min, game lost. Evidence pricing and the per-mex floor still run.
	// Does the line still have an open slot? Read once per fill.
	const float lineFill = wallOn ? WallLineFill() : -1.f;
	const bool lineOpen = (lineFill >= 0.f) && (lineFill < 1.f);
	// The obligation is a stock; a mex site converts it over the exposure
	// window, a wall slot over the army's fill time (below). TargetFill,
	// not this floor, is what closes it.
	const float horizW = ai.GetTunable("apex_exposed_loss_s",
			TUNE_EXPOSED_LOSS_S);
	// T3 WALKS THROUGH (his 2026-10-12, docs/doctrine.md): an enemy T3 army is not stopped at one gun's circle, so
	// a home-ground post is staked by the base it would reach and expects it inside the exposure window,
	// both by the share of their identified army that is T3. Priced per gun's circle and at the measured
	// rate, a Pulsar read 2.4 m/s on 3,500 m while 400k of T3 walked in (watch game 26: zero built).
	const float t3Share = Military::FoeTierAbove(2);
	const float t3Stake = gPfTotal * t3Share;
	const float t3Hz = (horizW > 1.f) ? (t3Share / horizW) : 0.f;
	const bool dmOn = DefMeasuredOn();
	// The army's fill time: the shortfall closes at the army gap's urgency.
	float fillS = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	if (fillS <= 1.f)
		fillS = 180.f;
	float wallPull = 0.f;
	if (wallOn && PlantFramed()) {
		const float gapM = DefenceTarget() - DefenceValue()
				- DefenceInFlightM();
		if (gapM > 0.f)
			wallPull = gapM;
	}
	ClosurePrep();
	RiskFill();
	RiskFillSiege();
	if (wallOn)
		GapsPrep(siteWave, Brain::LightTowerRange()
				* ai.GetTunable("apex_wall_standoff", TUNE_WALL_STANDOFF));
	// Site-invariant, so read once per fill and not once per site. Each of
	// these was a string built and a lookup done ~300 times a pass, several
	// hundred passes a game-minute across sixteen players; the values are the
	// same for every site in the walk.
	const float tuneWallPitch = ai.GetTunable("apex_wall_pitch", TUNE_WALL_PITCH);
	const float tuneGateDepth = ai.GetTunable("apex_gate_depth", TUNE_GATE_DEPTH);
	const float tuneWaveConc = ai.GetTunable("apex_wave_conc", TUNE_WAVE_CONC);
	const float arriveM = DmArriveMean();
	const float tuneWallLineW = ai.GetTunable("apex_wall_line_w", TUNE_WALL_LINE_W);
	const float tuneWallRear = ai.GetTunable("apex_wall_rear", TUNE_WALL_REAR);
	const float tuneUnprot = ai.GetTunable("apex_unprot_discount", TUNE_UNPROT_DISCOUNT);
	// This def's kill ceiling: two tunable lookups and a surface-DPS walk for
	// a number that is a property of the DEF, asked once per site.
	const float capM = PfKillCapM(d);
	float fillBest = 0.f;
	float wallRear = tuneWallRear;
	if (wallRear < 0.f) wallRear = 0.f;
	if (wallRear > 1.f) wallRear = 1.f;
	AIFloat3 foeP;
	const bool foePOk = FoeRef(foeP);
	// The best slot's shape, so the pull is whole there.
	float shapeMax = 1.f;
	if (wallPull > 0.f) {
		shapeMax = 0.f;
		for (uint wi = 0; wi < nWall; ++wi) {
			const float sh = WallDirW(wi, sites[wi], false, foeP, foePOk, lineOpen,
					tuneWallLineW, wallRear) * PfWallThin(wi) * PfWallAtk(wi);
			if (sh > shapeMax)
				shapeMax = sh;
		}
		if (shapeMax <= 0.f)
			shapeMax = 1.f;
	}
	for (uint si = 0; si < sites.length(); ++si) {
		AIFloat3 s = sites[si];
		if (Gate(GATE_SITE_OFFMAP, !OnMap(s)))
			continue;
		// A gun that only hits water stands where water is in its reach
		// (apexearth 2026-10-02: a coastal torpedo launcher on a wall slot
		// "not even within range of water").
		if (waterOnly && !WaterInReach(s, reach))
			continue;
		const bool isKeep = (si >= keepStart);
		const bool isAllyF = (si >= allyStart) && !isKeep;
		const bool isRing = (si >= ringStart) && !isAllyF && !isKeep;
		const bool isFront = (((si >= nAsset) && !isRing) || isAllyF) && !isKeep;
		const bool isGate = isFront && !isAllyF && (si < nAsset + nGates);
		const bool isPath = (si >= path0) && (si < ringStart);
		const bool isWall = wallOn && (si < nWall);
		// AS CLOSE TO THE FRONT AS IS REASONABLY SAFE (apexearth 2026-09-02:
		// "They're trying to walk straight into the fight to make the
		// defensive turrets... If it's too dangerous then they should pull
		// back or build further away"). A wall slot the enemy holds is not
		// walked into: it steps back toward home a tower pitch at a time
		// until the ground is quiet, and if nothing behind it is, it is not
		// for sale this fill. The slot keeps its index -- open, line,
		// adjacency all read as before -- only where the gun goes moves.
		if (isWall && Builder::SiteHot(s)) {
			AIFloat3 back = WallSlotLine(si)
					? AIFloat3(-gWallF.x, 0.f, -gWallF.z) : (gWallMid - s);
			if (back.SqLength2D() > 1.f) {
				back.SafeNormalize2D();
				const float pitchB = Brain::LightTowerRange()
						* tuneWallPitch;
				s = Builder::PullBack(s, back, pitchB, 3);
			}
			if (Gate(GATE_SITE_OFFMAP, !OnMap(s)))
				continue;
			++gDbgPulled;
		}
		if ((isAllyF || isKeep) && Builder::SiteHot(s)) {
			AIFloat3 back = (isKeep ? gKoMid : mh) - s;
			if (back.SqLength2D() > 1.f) {
				back.SafeNormalize2D();
				s = Builder::PullBack(s, back, Brain::LightTowerRange() * tuneWallPitch, 3);
			}
			if (Gate(GATE_SITE_OFFMAP, !OnMap(s)))
				continue;
		}
		// A mex's own gun is part of the standing holding the target asks
		// for ("1 sentry turret guarding each of our mexes at least"), so
		// its site takes the same demand pull an open wall slot does. One
		// gun: the site is only offered while the mex has none.
		const bool isMexG = (si >= mexG0) && (si < nAsset);
		const bool isKnot = (si >= knot0) && (si < mexG0);
		// The rim and ring slots inside the alliance's growth room stand
		// where the base is about to be; an extractor's own gun is exempt.
		if (!isMexG && !isFront && !isKeep && KoInsideGrowth(s))
			continue;
		if (Gate(GATE_SITE_INTERIOR, !isPath && InteriorGunSite(d, s)))
			continue;
		// Only the GUARD-SITE prefix is in the field's slot cache; the knot and
		// mex guard sites appended after it are not, and gates, front spots and
		// ring sites read their senses live. Wall slots have their own stamp
		// cache -- with the wall on, PfGuardSites never ran and gPfSlot is
		// stale, so PfSite* must not be indexed at all.
		//
		// This read `si < nAsset`, which INCLUDES the mex guard sites: with
		// apex_wall off and one unguarded mex, PfSiteThreat indexed past the
		// end of the slot arrays and the script died on the spot.
		const bool cached = !wallOn && (si < knot0);
		xA[si] = s.x;
		zA[si] = s.z;
		frontA[si] = isFront;
		ringA[si] = isRing;
		wallA[si] = isWall;
		knotA[si] = isKnot;
		float threat = cached ? PfSiteThreat(si)
				: (isWall ? PfWallThreat(si) : ThreatAt(s));
		// A gun is weighed against what arrives, not everything seen near the site: against their whole army one
		// gun stops nothing and no site is worth building (11-28 hosted: threat 194k, stopped 0.000, defence 715
		// of a 9.5k target while 137 structures died). The floors below still raise it.
		if (arriveM > 0.f) {
			if (threat > arriveM) {
				threat = arriveM;
				++gPfArrCapN;
			}
		}
		// THE GATE OVERWHELMS OR IT IS A SPEED BUMP (apexearth 2026-08-29:
		// "Have an unusual amount of tower at some spots. Try to deeply
		// cover those choke points. Easy wins there... It matches
		// concentration with concentration"). A gate's threat is floored at
		// a multiple of the wave that arrives together, so it keeps
		// deepening past parity -- the winrate6 ledger showed thin gates
		// dying WITH the base (81% of tower metal destroyed, K/D 0.65,
		// against stock's concentrated 1.04).
		// ONE PRICE FOR EVERY GUN (his 12-12, seeing three guns by a lone extractor and none by an extractor with two
		// solars): the reason a site was proposed -- gate, wall gap, keep-out piece, extractor -- no longer sets its own
		// danger. The gate's depth floor, the full wave at a walkable gap, the keep-out piece's wave and the extractor's
		// per-depth gun count are gone; every site faces the same wave share and the same raid rates below.
		if (isKeep)
			keepA[si] = keepIds[si - keepStart];
		const float mexFloorHere = 0.f;
		// PLANTS NO LONGER CARRY A STANDING FLOOR. Giving every plant a
		// mex-equivalent floor was mine, and it spammed the base: plants
		// multiply, the floor is permanent, and the global allowance grew with
		// them -- 20-26 towers a team by minute 10, in the base, where nothing
		// is attacking (apexearth: "we make a retarded number of turrets around
		// our base now... 1 mex doesn't need 10 sentry turrets around it").
		//
		// The opening lab is covered by the commander's first-gun rule
		// instead, which is self-limiting to exactly ONE tower and ends the
		// moment it stands.
		// The floor buys a mex its FIRST gun and then stops -- see
		// MexUnguardedInReach. A mex that already has one competes for more on
		// price like anything else; it no longer gets a standing subsidy.
		// The cheap test first: the unguarded walk reads every metal spot,
		// every standing tower and every ordered one, and only decides
		// something where the floor would actually beat measured threat.
		const bool floored = false;
		if ((siteWave > 0.f) && (gPfTotal > 1.f)) {
			const float sStake = cached
					? PfSiteStake(si) : FrontedStakeAt(s, reach);
			float shr = sStake / gPfTotal;
			if (shr > 1.f)
				shr = 1.f;
			const float wHere = siteWave * shr;
			if (wHere > threat)
				threat = wHere;
			float heavy = PfHeavyRef();
			if (heavy > sStake)
				heavy = sStake;
			if (heavy > threat)
				threat = heavy;
			// THE WAVE DOES NOT SPLIT ITSELF. shr apportions the EXPECTED
			// wave among sites, but their massed force all takes one
			// approach -- hz already prices how often, so halving the
			// magnitude too is a double division, and under a small wave
			// `stopped` clips everything a heavy gun brings past it while
			// billing it in full: the cheapest turret wins by construction
			// (measured: threat 2153 against foeSeen 7420; Bulwark at half
			// a Toaster's value on 5x the kill; one Pulsar standing on a
			// massive economy). The wave a site must beat is their fielded
			// army, capped by the stake actually behind this site -- the
			// same cap the heaviest-single-attacker floor above uses.
			if (tuneWaveConc > 0.f) {
				float conc = gRkHost;
				if (conc > sStake)
					conc = sStake;
				if (conc > threat)
					threat = conc;
			}
		}
		// The pull keeps an OPEN wall slot alive through the evidence gates
		// below -- see the wallPull comment above the loop. Threat is floored
		// to 1 first so the shortfall arithmetic stays finite.
		//
		// A WALL SLOT ALWAYS TAKES THE PULL. The danger test for one is the
		// pull-back above, which walks the slot home until the ground is
		// quiet; the adjacency creep this branch was written for (a slot
		// beside a HELD section may rise under that tower's fire) has never
		// been reachable here, because a wall slot passes unconditionally.
		// WallSlotAdjHeld still answers it if the pull is ever rewired.
		//
		// A mex site refused ONLY by this danger gate is not dead -- it is
		// marked with the enemy cost that refused it (negative prevA), and
		// the per-builder election lifts the mark when THAT builder's own
		// guns cover the difference (apexearth 2026-08-30: "Commanders are
		// good early game wall makers here because they can defend
		// themselves"). The mark lives in the per-def cache; the tolerance
		// is the asker's, applied outside it, so a con never inherits a
		// commander's courage from a shared fill.
		// A sheltered seat's rim takes no pull: the ally-front post does.
		// (the demand pull that priced open wall, extractor, ally and keep-out slots apart from their stake, capped by
		// the per-extractor gun count, is gone with the floors: defence's share of spend balances it in the planner)
		const bool pullBase = false;
		float foeHere = -1.f;
		bool pullHere = false;
		if (pullBase) {
			// (This read `GetEnemyCostAt(s, 900) < costM[d]` -- a unit
			// COUNT against 85 metal, so it refused nothing. The slot
			// pull-back above is the danger test now; a wall slot that
			// reached here is on quiet or dominated ground.)
			//
			// A WALL SLOT TAKES THE PULL WHATEVER IS THERE, so only a mex
			// site can ever read foeHere -- and only when the ground under
			// it is hot. Asked unconditionally it was an engine query per
			// slot per fill for a number the branch below could not use.
			if (isWall || isAllyF || isKeep)
				pullHere = true;
			else if (Builder::SiteHot(s))
				foeHere = ai.GetEnemyCostAt(s, 900.f);
			else
				pullHere = true;
		}
		if (pullBase && !pullHere && (foeHere >= 0.f))
			prevA[si] = -foeHere;   // overwritten if evidence prices it below
		if ((pullHere || isPath) && (threat < 1.f))
			threat = 1.f;
		if (Gate(GATE_SITE_THREAT, (threat <= 1.f) && !pullHere && !isPath))
			continue;
		// BOTH STAKE READINGS OUT OF ONE TRAVERSAL. What stands inside the
		// gun's reach and what it shields beyond that reach are the two sides
		// of the same distance compare, and this loop asked for them as two
		// separate walks over every asset we own.
		AIFloat3 foeO;
		const AIFloat3 outDir = (isFront && FoeRef(foeO))
				? (foeO - s) : (s - (isWall ? gWallMid : gPfMid));
		const bool wantShield = isFront || gPfRimOk;
		float sInReach = 0.f;
		float sBeyond = 0.f;
		PfStakeShield(s, reach, outDir, wantShield, sInReach, sBeyond);
		float stake = (cached && (reach >= 64.f))
				? PfSiteStake(si) : sInReach;
		// The stream the tower keeps flowing -- see MexStreamM above. Rear
		// sites only: a front site's stake is the fight, not the farm.
		if (!isFront)
			stake += MexStreamM(s, reach);
		float beyondC = 0.f;
		if (wantShield) {
			const float dClose = wallOn ? WallAdds(s, reach)
					: ClosureAdds(s, reach);
			beyondC = sBeyond * dClose;
			stake += beyondC;
		}
		// The ally-front post guards the ALLY'S holdings: our own stake
		// reads ~zero at their door, so the site is staked by what the
		// teammate published -- see the candidate's comment above.
		if (isAllyF) {
			stake = allyStake;
			beyondC = 0.f;
		}
		if (Gate(GATE_SITE_STAKE, (stake <= 1.f) && !pullHere && !isPath))
			continue;
		// WHAT IT SHIELDS BEHIND IT FACES THE WAVE THAT STAKE INVITES, and what stands in its reach the raid its own stake
		// invites: two claims, each stopped at its own size. Behind it read against the in-reach threat, a line slot with
		// nothing in reach claimed the base (1.9k-10.7k) against a threat of 6-111 and stopped all of it with one tower
		// (Carrot 12-14: hands 2,000 out beside a bare extractor were sent to line slots 4,700 away); with one threat
		// sized by both, an outlying extractor's guard was priced as if it faced the wave aimed at the base.
		float threatB = 0.f;
		if ((beyondC > 0.f) && (siteWave > 0.f) && (gPfTotal > 1.f)) {
			float shrB = beyondC / gPfTotal;
			if (shrB > 1.f)
				shrB = 1.f;
			threatB = siteWave * shrB;
			float heavyB = PfHeavyRef();
			if (heavyB > beyondC)
				heavyB = beyondC;
			if (heavyB > threatB)
				threatB = heavyB;
			if (tuneWaveConc > 0.f) {
				float concB = gRkHost;
				if (concB > beyondC)
					concB = beyondC;
				if (concB > threatB)
					threatB = concB;
			}
		}
		const float cover0 = cached ? PfSiteCover(si)
				: (isWall ? PfWallCover(si) : CoverAt(s));
		// THE FRONT ROW IS A SOAK ROW: a def standing there is worth the fire
		// it absorbs for the mains behind it, not its own gun -- health per
		// metal, so light towers and teeth take it and heavy guns fall back
		// to the mains row. Worth nothing until mains stand behind it.
		float addsHere = adds;
		if (isWall && (WallSlotRow(si) == 0)) {
			const int mj = WallSlotInRow(si, 1);
			const float mainsCover = (mj >= 0) ? PfWallCover(uint(mj)) : 0.f;
			float mainsFrac = (threat > 1.f) ? (mainsCover / threat) : 0.f;
			if (mainsFrac > 1.f)
				mainsFrac = 1.f;
			addsHere = PfAbsorb(d) * mainsFrac;
		}
		const float cover1 = cover0 + CoverAddsAt(s, reach, addsHere);
		float short0 = (threat - cover0) / threat;
		if (short0 < 0.f)
			short0 = 0.f;
		float short1 = (threat - cover1) / threat;
		if (short1 < 0.f)
			short1 = 0.f;
		float stopped = short0 - short1;
		if ((beyondC > 0.f) && (threatB > 1.f) && (stake > beyondC)) {
			float sb0 = (threatB - cover0) / threatB;
			float sb1 = (threatB - cover1) / threatB;
			sb0 = (sb0 > 0.f) ? sb0 : 0.f;
			sb1 = (sb1 > 0.f) ? sb1 : 0.f;
			stopped = ((stake - beyondC) * stopped + beyondC * (sb0 - sb1)) / stake;
		} else if ((beyondC > 0.f) && (threatB > 1.f)) {
			float sb0 = (threatB - cover0) / threatB;
			float sb1 = (threatB - cover1) / threatB;
			stopped = ((sb0 > 0.f) ? sb0 : 0.f) - ((sb1 > 0.f) ? sb1 : 0.f);
		}
		if (floored) {
			const float gained = cover1 - cover0;
			float gunC = cover0 - Military::UnitCoverAt(s) * ai.GetTunable("apex_unit_cover", TUNE_UNIT_COVER);
			if (gunC < 0.f)
				gunC = 0.f;
			float step = mexFloorHere - gunC;
			if (step > gained)
				step = gained;
			stopped = (gained > 0.f) ? (step / gained) : 0.f;
		}
		if (Gate(GATE_SITE_STOP, (stopped <= 0.f) && !pullHere && !isPath))
			continue;
		const float hazard = cached ? PfSiteHz(si)
				: (isWall ? PfWallHz(si) : HazardWith(s, cover0));
		float hz = hazard;
		const float dmRate = dmOn ? DefMeasuredAt(s) : 0.f;
		const float sg = dmOn ? dmRate : (cached ? PfSiteSiege(si)
				: (isWall ? PfWallSiege(si) : SiegeWith(s, cover0, siegeFrac)));
		// HOW OFTEN RAIDS REALLY REACH THIS GROUND, the same for every site: where no gun of ours stands, the measured
		// rate bare ground at this depth is hit at (it was read for extractor sites alone, so a group of extractors and
		// solars beside one read only the raids already seen there, often none).
		if (BareMexOn() && (cover0 - Military::UnitCoverAt(s) * ai.GetTunable("apex_unit_cover", TUNE_UNIT_COVER) <= 1.f)) {
			const float bm = BareMexHzAt(s);
			if (bm > hz)
				hz = bm;
		}
		const float face = FaceAt(s);
		if (sg * face > hz)
			hz = sg * face;
		// A POST CANNOT DEFEND MORE THAN IT CAN KILL. stake is everything
		// inside this def's own reach, which credits a long gun with the
		// whole economy a short one cannot see; PfKillCapM is the metal its
		// damage rate actually destroys over the exposure window. Ceiling,
		// not a scaling -- a tower well inside its own capacity is untouched.
		float stakeK = stake;
		if ((capM > 0.f) && (stakeK > capM))
			stakeK = capM;
		// After the kill cap: against a breach the post protects the base, and `stopped` already holds the
		// gun to its own share of the wave.
		if ((t3Share > 0.f) && Builder::gHomeSet
			&& (s.distance2D(Builder::gHomePos) <= Builder::BASE_DANGER_DIST))
		{
			// Every home post claims the base; each only as far as it lives through the T3 blow.
			const float dur = ((uint(d) < gPkDur.length()) && (gPkDur[d] >= 0.f)) ? gPkDur[d] : 1.f;
			if (stakeK < t3Stake * dur)
				stakeK = t3Stake * dur;
			const float t3HzHere = dmOn ? (t3Share * dmRate) : t3Hz;
			if (hz < t3HzHere)
				hz = t3HzHere;
		}
		// A BUILDING DIES ONCE: an unguarded one is worth its value times its survival, and the gun is worth the survival
		// it adds (his 12-13/12-14: what is not protected is as good as lost; the turret brings it back to its worth).
		// Survival over the stake horizon is the stream's own 1/(1 + rate x T). As a rate with no ceiling, a line slot on
		// busy ground (8-27 arrivals per 1,000 s) read several times the stake it shields, and an outlying extractor's
		// own guard (1.5) never outbid it (Carrot 12-14: 85-93% of outlying extractor time with no turret, release 18-27%).
		float prevented = 0.f;
		{
			float sT = ai.GetTunable("apex_stake_horizon_s", TUNE_STAKE_HORIZON_S);
			if (sT <= 1.f)
				sT = 300.f;
			const float s0 = 1.f / (1.f + hz * sT);
			const float s1 = 1.f / (1.f + hz * (1.f - stopped) * sT);
			prevented = stakeK * (s1 - s0) / sT;
		}
		// THE PULL FACES THE ENEMY. Uniform, it grew the wall by walk
		// distance -- toward builder convenience, not the war (measured over
		// four normal-play games: median tower bearing 45-116 degrees off the
		// enemy base, vs the old blob's 21). A slot's share of the pull
		// follows its bearing: full toward the enemy, tapering to
		// apex_wall_rear directly behind -- his flexible-angle ruling keeps
		// the rear above zero, so the ring still closes once the front is
		// held. Real measured threat is untouched; this shapes only the
		// no-evidence floor.
		if (pullHere && (wallPull > 0.f)) {
			// Line slots ARE the front -- full pull along their whole
			// lateral run, and MORE than full while the line is incomplete
			// (his ruling: "a wall of towers is useless if the enemy can just
			// walk around it. So it needs to extend the whole way"). A mex's
			// first gun ranks with the line, whatever its bearing ("1 sentry
			// turret guarding each of our mexes at least"). THE LINE FIRST,
			// THE RING WHEN THE LINE STANDS: while the line has an open slot
			// a ring slot takes only the rear minimum.
			const float dirW = isAllyF ? shapeMax : (isKeep ? (KoShape(keepA[si]) * shapeMax)
					: WallDirW(si, s, isMexG, foeP, foePOk, lineOpen, tuneWallLineW, wallRear));
			// ONE SLOT HOLDS ONE BUILDING, so the shortfall this slot can
			// answer is that building's cost -- and a mex's guard is its FIRST
			// SENTRY ("1 sentry turret guarding each of our mexes at least"),
			// so the heavy gun's share of the obligation stands on the wall,
			// where the bearing weight faces it at the enemy. Uncapped, the
			// annihilators went to rear mexes (his watch, 2026-09-08).
			// ...AND A WALL SLOT PRICES THE WHOLE SHORTFALL, as an army unit
			// prices the whole army gap: capped at one tower's cost over the
			// exposure window the pull could never beat a mex (an LLT read
			// 0.77 m/s, a 184 s payback) and the target sat unmet until the
			// first loss. apexearth 2026-09-18: buy the defence shortfall on
			// its own. The mex guard keeps its one-sentry cap.
			// ...a sentry per gun the spot EARNS (MexGunsWanted: one at home,
			// four at their door -- his "more defenses the further from home",
			// again 2026-10-02: "better protect the metal extractors ...
			// especially the ones closer to the enemy").
			float slotGap = wallPull;
			const float mexCap = isMexG ? LightTowerCostM() * float(MexGunsWanted(s)) : 0.f;
			if (isMexG && (slotGap > mexCap))
				slotGap = mexCap;
			// NOT A HAZARD ROLL: multiplied by hz as well the pull
			// double-counted and sent rear slots to zero.
			// ...AND THE THIN SIDE FIRST. The bearing our own army and guns
			// have left empty answers the obligation before one already
			// standing behind a line does.
			const float thinW = isWall ? (PfWallThin(si) * PfWallAtk(si)) : 1.f;
			// The direction and thinness terms pick WHICH slot, they do not
			// enlarge the floor -- nor shrink it: the best slot of this fill
			// carries the whole pull, the rest in proportion. Divided by the
			// terms' ceiling instead, an average enemy-facing slot carried a
			// quarter of the shortfall and a 1.4k Pulsar priced under a mex.
			float shape = dirW * thinW / shapeMax;
			if (shape > 1.f)
				shape = 1.f;
			// ...on the ground still SHORT of cover: a slot whose standing
			// guns already meet the wave carries none of the pull, or the
			// same enemy-facing slot takes every gun of the shortfall (a
			// blob of twenty rings at one point, his watch).
			const float pullPrev = ((isWall || isAllyF || isKeep)
					? (slotGap / fillS)
					: ((horizW > 1.f) ? (slotGap / horizW) : slotGap)) * shape
					* ((short0 > 0.f) ? short0 : 0.f);
			if (prevented < pullPrev)
				prevented = pullPrev;
		}
		if (isPath)
			prevented += RaidPathPrevents(s, reach, cover0, cover1);
		prevented *= Military::OpenFraction(s, reach);
		{
			const float k = tuneUnprot;
			if (k > 0.f) {
				const float f0 = (cover0 < threat)
						? (cover0 / threat) : 1.f;
				const float f1 = (cover1 < threat)
						? (cover1 / threat) : 1.f;
				if (f1 > f0)
					prevented += stake * k * (f1 - f0) * hz;
			}
		}
		// A gate deepens past the raid (his concentration ruling), so its knot
		// is as big as the wave it stands against.
		const float supG = PfCoverPoint(s, s, -1.f, 0.f);
		const float wkS = (isGate && (threat > knotWave)) ? threat : knotWave;
		const float kappa = KnotKappa(supG, wkS);
		prevented *= kappa;
		kappaA[si] = kappa;
		const float pfSp = PfSpreadMul(d, s, reach);   // 131
		prevented *= pfSp;
		spreadA[si] = pfSp;
		faceA[si] = face;
		supA[si] = supG;
		prevA[si] = prevented;
		if (((isMexG && Builder::gHomeSet && (s.distance2D(Builder::gHomePos) > 1500.f)) || (isWall && WallSlotLine(si)))
			&& (ai.frame >= gNextMexGLog[isMexG ? 0 : 1])) {
			gNextMexGLog[isMexG ? 0 : 1] = ai.frame + 20 * SECOND;
			AiLog("apex: defmexg t=" + ai.teamId + " " + Catalog::Def(d).GetName() + (isMexG ? " mexg" : " line")
				+ " dHome=" + int(Builder::gHomeSet ? s.distance2D(Builder::gHomePos) : -1.f)
				+ " stake=" + int(stake) + " stakeK=" + int(stakeK) + " inReach=" + int(sInReach) + " beyond=" + int(sBeyond)
				+ " threat=" + int(threat) + " thrB=" + int(threatB) + " beyondC=" + int(beyondC) + " cov0=" + int(cover0) + " stop=" + formatFloat(stopped, "", 0, 3)
				+ " hz=" + formatFloat(hz * 1000.f, "", 0, 3) + " sg=" + formatFloat(sg * 1000.f, "", 0, 3)
				+ " open=" + formatFloat(Military::OpenFraction(s, reach), "", 0, 2) + " kappa=" + formatFloat(kappa, "", 0, 2)
				+ " prev=" + formatFloat(prevented * 1000.f, "", 0, 2));
		}
		if (isAllyF && (ai.frame >= gNextAllyFLog)) {
			gNextAllyFLog = ai.frame + 60 * SECOND;
			AiLog("apex: allyfront cand at=" + int(s.x) + "," + int(s.z)
				+ " stake=" + int(stake) + " threat=" + int(threat)
				+ " prev=" + formatFloat(prevented, "", 0, 2));
		}
		if (isWall) {
			if (prevented > gDbgWallBest) gDbgWallBest = prevented;
		} else if (isFront) {
			if (prevented > gDbgFrontBest) gDbgFrontBest = prevented;
		} else if (isRing) {
			if (prevented > gDbgRingBest) gDbgRingBest = prevented;
		} else if (isKnot) {
			if (prevented > gDbgKnotBest) gDbgKnotBest = prevented;
		} else if (prevented > gDbgAssetBest) {
			gDbgAssetBest = prevented;
		}
		// The defprice diag follows the fill's own argmax; the walk-adjusted
		// winner can differ slightly.
		if (prevented > fillBest) {
			fillBest = prevented;
			gDbgStake = stakeK;
			gDbgCapM = capM;
			gDbgHz = hz;
			gDbgSiege = sg;
			gDbgHazard = hazard;
			gDbgShort0 = short0;
			gDbgShort1 = short1;
			gDbgStopped = stopped;
			gDbgThreat = threat;
			gDbgCover0 = cover0;
			gDbgCover1 = cover1;
		}
	}
	@gDsPrev[d] = prevA;
	@gDsX[d] = xA;
	@gDsZ[d] = zA;
	@gDsFront[d] = frontA;
	@gDsRing[d] = ringA;
	@gDsWall[d] = wallA;
	@gDsKeep[d] = keepA;
	@gDsKnot[d] = knotA;
	@gDsKappa[d] = kappaA;
	@gDsSpread[d] = spreadA;
	@gDsFace[d] = faceA;
	@gDsSup[d] = supA;
	gDsWave[d] = knotWave;
	gDsLineN[d] = int(ringStart - nAsset);
	// This def's OWN argmax terms, stamped with the fill: gDbg* are shared
	// across defs, so reading them after a CACHED fill would report whichever
	// def filled last. Zero when no site priced at all.
	DwEnsure(d);
	gDwKill[d] = adds;
	gDwStake[d] = (fillBest > 0.f) ? gDbgStake : 0.f;
	gDwCapM[d] = (fillBest > 0.f) ? gDbgCapM : 0.f;
	gDwHz[d] = (fillBest > 0.f) ? gDbgHz : 0.f;
	gDwStop[d] = (fillBest > 0.f) ? gDbgStopped : 0.f;
	gDwThreat[d] = (fillBest > 0.f) ? gDbgThreat : 0.f;
	gDwCov0[d] = (fillBest > 0.f) ? gDbgCover0 : 0.f;
	gDwCov1[d] = (fillBest > 0.f) ? gDbgCover1 : 0.f;
	Perf::Add("prot.loop", _tLoop);
}
}  // namespace Market
