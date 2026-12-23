namespace Market {

//------------------------------------------------------------------------------
// THE STRATEGIC WANT: gantries, nuke silos, anti-nukes, long-range guns and the
// best turret a faction owns.
//
// These are not priced the way the rest of the market is priced, on purpose.
// apexearth: "I prefer not to take a purely mathematical approach to this
// topic. It is more of a 'if I can afford this, I'll insert it as a want so we
// make one'." A silo returns destruction, not metal/s, so a market denominated
// in metal/s rates it below a wind turbine forever -- which is why none has
// ever been built here.
//
// So the one question asked is AFFORDABILITY: the bill, metal plus energy at
// the conversion floor, against what the economy makes in apex_super_afford_s
// seconds. That single quantity produces the ladder without a table anywhere --
// at ~160 metal/s a gantry and a silo clear it, at ~90 the long-range gun does,
// at ~36 the anti-nuke does, and below that none do.
//------------------------------------------------------------------------------

const int SC_ANTINUKE = 0;
const int SC_SILO = 1;
const int SC_LRPC = 2;
const int SC_HEAVY = 3;
const int SC_GANTRY = 4;
const int SC_AIRPLANT = 5;
const int SC_TACTICAL = 6;
const int SC_JUNO = 7;
const int SC_SPEND = 8;   // apex-patch (local): the spend mandate's land factory (want_plant.as)

string SuperName(int sc)
{
	if (sc == SC_TACTICAL) return "tactical";
	if (sc == SC_JUNO)     return "juno";
	if (sc == SC_ANTINUKE) return "antinuke";
	if (sc == SC_SILO)     return "silo";
	if (sc == SC_LRPC)     return "lrpc";
	if (sc == SC_HEAVY)    return "heavygun";
	if (sc == SC_GANTRY)   return "gantry";
	if (sc == SC_AIRPLANT) return "airplant";
	if (sc == SC_SPEND)    return "spend";   // apex-patch (local)
	return "?";
}

// A static weapon the turret market must not touch: it out-ranges any tower by
// the same multiple that already caps a tower's usable reach. Read off the def,
// so all three factions -- and anything BAR adds later -- classify themselves.
//
// RANGE, NOT THE STOCKPILE FLAG. Stockpiling was the first test and it named
// armmercury a nuke silo (measured): the long-range AA batteries stockpile too,
// at 2,400 elmos against a silo's 72,000. The air guard below says the same
// thing a second way, because the reach cap is a tunable and 2,400 is not far
// under it.
bool IsSuperWeapon(int d)
{
	if (Catalog::gMobile[d] || Catalog::gBuilder[d] || Catalog::gAntiNuke[d])
		return false;
	if (Catalog::gBuildsList[d].length() > 0)
		return false;
	if (Catalog::gExtractsM[d] > 0.f)
		return false;
	if (Catalog::gMaxRange[d] <= 1.f)
		return false;
	if (Catalog::gAirT[d] > 2.f * Catalog::gSurfT[d])
		return false;   // an air battery is air defence, however far it reaches
	return Catalog::gMaxRange[d] > Brain::LightTowerRange()
			* ai.GetTunable("apex_def_reach_cap", TUNE_DEF_REACH_CAP);
}

// The T3 plant. Marked by name in Main::AiMain, which is where the factory
// brain already learns which plants are T3 -- a derived test ("products dwarf
// what our lines make") named the T1 bot lab a gantry in a 4v4, because with no
// plant standing the ceiling it compares against is the sentinel 1.
//
// Nothing else asks for one: a gantry builds no constructor and no converter,
// so want_tech.as Channel 3 drops it at its unlock gate before pricing. That is
// the mechanism behind "I haven't seen a Gantry".
bool IsGantryDef(int d)
{
	if (Catalog::gMobile[d] || Catalog::gFloater[d] || Catalog::gSub[d])
		return false;
	if (Catalog::gBuildsList[d].length() == 0)
		return false;
	return (Factory::userData[Id(d)].attr & Factory::Attr::T3) != 0;
}

// The cheapest ground turret in the game, which is the yardstick the heavy-gun
// test measures against: "the best defence" is relative to a light tower rather
// than to a number, and the same on every faction. Catalog-wide and constant,
// so it is found once.
float gLightTowerM = -1.f;
float LightTowerCostM()
{
	if (gLightTowerM > 0.f)
		return gLightTowerM;
	gLightTowerM = 0.f;
	// The faction's own light tower, by the same lookup Brain::LightTowerRange
	// uses for its reach. The catalog minimum below is only the fallback: it
	// would anchor on whatever cheap armed oddity a faction ships.
	{
		CCircuitDef@ light = SideDef3("armllt", "corllt", "leglht");
		if (light !is null) {
			gLightTowerM = light.costM;
			return gLightTowerM;
		}
	}
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gBuilder[d])
			continue;
		if (Catalog::gFloater[d] || Catalog::gSub[d])
			continue;
		if (ProtClassOf(d) != PROT_DEF)
			continue;
		if ((gLightTowerM <= 0.f) || (Catalog::gCostM[d] < gLightTowerM))
			gLightTowerM = Catalog::gCostM[d];
	}
	return gLightTowerM;
}

// (THE HEAVY-GUN CLASS IS GONE. It priced a ground turret on AFFORDABILITY --
// (budget-bill)/budget -- which falls as cost rises, so the cheapest member of
// the class won every ticket and the dearest never once. With cover now read as killing
// power rather than as a price tag, the turret auction in protect_want.as can
// reach a T3 gun on its own merits, and it does so without a class target or a
// one-frame-at-a-time gate standing in the way.)

// Memoised on the def, because everything under the availability test is
// STATIC catalog data plus Brain::LightTowerRange, which looks its tower up by
// name on every call -- and this is asked of every build option of every
// builder, every election, plus once per ledger row in SuperCensus. Only a
// def already AVAILABLE is cached: availability is frame-dependent and a "no"
// taken before the tree unlocks must never latch (the BestExtract rule).
array<int> gScoAns;
int SuperClassOf(int d)
{
	if (!Catalog::gAvailable[d])
		return -1;
	const bool memo = (d >= 0) && (d <= Catalog::gDefCount);
	if (memo && (int(gScoAns.length()) <= Catalog::gDefCount)) {
		gScoAns.resize(Catalog::gDefCount + 1);
		for (uint k = 0; k < gScoAns.length(); ++k)
			gScoAns[k] = -2;
	}
	if (memo && (gScoAns[d] != -2))
		return gScoAns[d];
	int r = -1;
	const int lk = Catalog::LauncherKind(d);
	if (lk == Catalog::LK_JUNO)
		r = SC_JUNO;
	else if (lk == Catalog::LK_TACTICAL)
		r = SC_TACTICAL;
	else if (Catalog::gAntiNuke[d] && !Catalog::gMobile[d])
		r = SC_ANTINUKE;
	else if (IsSuperWeapon(d))
		// A stockpiled shot that spawns a unit (the Pawn Launcher) is a long-range gun that fires at will, not a
		// silo the nuke planner holds: as a silo, 23-28 were built a game and their pawns waited for a nuke plan.
		r = (Catalog::gStock[d] && !Catalog::Def(d).IsStockSpawner()) ? SC_SILO : SC_LRPC;
	else if (IsGantryDef(d))
		r = SC_GANTRY;
	if (memo)
		gScoAns[d] = r;
	return r;
}

// The whole bill in metal: its own metal plus its energy at the conversion
// floor. A silo is 7,700 metal and 82,000 energy, and ignoring the second
// number is how a "cheap" strategic build freezes an economy.
float SuperBill(int d)
{
	return Catalog::gCostM[d] + Catalog::gCostE[d] * EPriceFloor();
}

// What the economy makes in apex_super_afford_s seconds. Smoothed: a spike in
// income is not an economy that can carry a gantry.
float SuperBudget()
{
	TrackIncome();
	const float inc = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
	const float sec = ai.GetTunable("apex_super_afford_s", TUNE_SUPER_AFFORD_S);
	return inc * ((sec > 1.f) ? sec : 60.f);
}

// HOW MANY OF THIS CLASS THE ECONOMY WANTS STANDING. Never a cap: a count that
// rises with income, so "at least 1 usually, more if we want to be safer" (his
// words, about anti-nukes) is the same sentence for every class here -- the
// gantry included (apexearth: "if you are super wealthy, always overflowing
// metal, make more Gantries and spend that money").
int SuperTarget(int sc)
{
	TrackIncome();
	const float inc = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
	float per = ai.GetTunable("apex_super_per_income", TUNE_SUPER_PER_INCOME);
	if (per < 1.f)
		per = 150.f;
	per /= PlanMul(sc);
	// The anti-nuke is the one whose first copy is not optional: an uncovered
	// nuke is the whole base. Silos share its spacing (apexearth 2026-08-27,
	// watching: "I like our use of nukes - we could use more"); the other
	// offensive classes double it.
	// The gantry left the doubled spacing 2026-08-28 (apexearth: "We should
	// be more willing to make more gantries too if we're at something like
	// 500m/s - i often see us lose games because we aren't aggressive
	// enough in building in late game") -- at 500 own income the tight
	// spacing wants 4, the doubled one 2.
	// Blind to their silos, extra copies follow what we have built: one more
	// while a cluster worth more than an umbrella stands outside every one
	// (apexearth 2026-09-25: the base had grown out from under its only one).
	// SURVIVE THEIR WORST SALVO (his 10-19): every seen silo full, fired together, ~6 stopped per anti
	// (Brain::AntisForSalvo). A launch is also proof of a silo nobody has seen.
	const int bySalvo = (sc == SC_ANTINUKE) ? Brain::AntisForSalvo() : 0;
	if ((sc == SC_ANTINUKE) && (bySalvo > 0)) {
		const int byInc = 1 + int(inc / per);
		int want = Brain::EnemyNukeSilos() + 1;
		if (bySalvo > want)
			want = bySalvo;
		// Depth is per target, so the count is what stands plus one while any target worth it is short.
		if (AntiDeficit(bySalvo) && (SuperHave(sc) + 1 > want))
			want = SuperHave(sc) + 1;
		return (want > byInc) ? want : byInc;
	}
	if ((sc == SC_ANTINUKE) && (Brain::EnemyNukeSilos() <= 0)) {
		AIFloat3 unused;
		const int have = SuperHave(sc);
		int blindWant = (have > 1) ? have : 1;
		if (UncoveredClusterM(unused) > AntiNukeCostM())
			blindWant = have + 1;
		// apex-patch (local) 219: with no enemy nuke known, 1 per seat, or 2 when rich (AnBlindCap)
		const int blindCap = AnBlindCap();
		if ((blindCap > 0) && (blindWant > blindCap))
			blindWant = blindCap;
		return blindWant;
	}
	// MORE OF THEIR NUKES, MORE OF OUR ANTIS (apexearth 2026-10-03: "if we get
	// really late into the game and the enemy seems to have a lot of nukes, we
	// should build extra anti-nukes"; 08-19: match their launchers). One past
	// the silos seen: a silo stockpiles, an anti stops one missile per reload.
	if (sc == SC_ANTINUKE) {
		const int byInc = 1 + int(inc / per);
		const int bySilo = Brain::EnemyNukeSilos() + 1;
		return (bySilo > byInc) ? bySilo : byInc;
	}
	if ((sc == SC_SILO) || (sc == SC_GANTRY))
		return 1 + int(inc / per);
	return 1 + int(inc / (per * 2.f));
}

// What we hold of each class, standing plus in flight, counted once a frame --
// the classifier walks the whole def table, and this is asked once per
// candidate per election.
array<int> gSuperHave(8, 0);
// NO STRATEGIC SLOT (his 11-12: "we don't want that one at a time thing on, just go on our pricing logic"). Each
// super is priced against the budget that remains; how many stand at once is the pricing's answer. The slot it
// replaced held breach tools behind silos in 36 of 51 readings. gSuperFlight is a count for the log only.
int gSuperFlight = 0;
int gSuperCensusAt = -1;

void SuperCensus()
{
	if (gSuperCensusAt == ai.frame)
		return;
	gSuperCensusAt = ai.frame;
	gSuperFlight = 0;
	for (uint c = 0; c < gSuperHave.length(); ++c)
		gSuperHave[c] = 0;
	OspCensusReset();   // apex-patch (local) 221: the per-outpost counts are read off the same rows
	// One source: standing, half-built, orphaned frame and outstanding order
	// are all rows of the commitment ledger.
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int sc = SuperClassOf(gComDef[ci]);
		if (sc < 0)
			continue;
		if (ComAbandoned(ci)) {
			Requests::NoteOrderRelease(gComTask[ci], gComAt[ci], "super", Requests::ORL_GATE);
			continue;
		}
		// apex-patch (local) 221: a gantry or silo in an outpost's area counts for the seat as before; an anti-nuke there is that outpost's, not home's
		const bool ospIn = OspCensusRow(sc, gComPos[ci]);
		if (!(ospIn && (sc == SC_ANTINUKE)))
			++gSuperHave[sc];
		if ((gComState[ci] != CS_FINISHED) && (sc != SC_GANTRY))
			++gSuperFlight;
	}
	gSuperHave[SC_SILO] += Brain::SiloCountAdjust();
	if (gSuperHave[SC_SILO] < 0)
		gSuperHave[SC_SILO] = 0;
}

int SuperHave(int sc)
{
	SuperCensus();
	return ((sc >= 0) && (sc < int(gSuperHave.length()))) ? gSuperHave[sc] : 0;
}


// Whether decide.as's super-push will jump the queue for this def. An
// anti-nuke against no silo seen is insurance, priced in the draw, except:
// the first once a silo is possible (an interceptor stocks 90 s after the
// build, so one started at the sighting is late), and any while metal
// overflows -- the refusal exists for a starved economy, and a rich one
// should build more things at once (his rulings 2026-09-26/27).
bool SuperPushable(const CCircuitDef@ d)
{
	// The push trusts the proposer's budget cut, which a cannon no longer
	// takes: one the economy cannot pay inside the super horizon wins on
	// value in the draw or not at all (a Ragnarok pushed at 11 minutes).
	if ((d !is null) && (SuperClassOf(int(d.id)) == SC_LRPC)
		&& (SuperBill(int(d.id)) >= SuperBudget()))
		return false;
	// A launcher is a tool of the fight, bought in the draw like one; the
	// push took a Juno 16 times on one seat of his no-T2 8v8.
	if ((d !is null) && (Catalog::LauncherKind(int(d.id)) != Catalog::LK_NONE))
		return false;
	// A gantry is a factory: built only when what it makes is wanted, on its price (his 10-18).
	if ((d !is null) && Catalog::ValidId(int(d.id)) && !Catalog::gMobile[int(d.id)]
		&& (Catalog::gBuildsList[int(d.id)].length() > 0) && (Catalog::gBuildPower[int(d.id)] > 0.f))
		return false;
	if ((d is null) || !Catalog::gAntiNuke[int(d.id)])
		return true;
	if (Brain::EnemyNukeSilos() > 0)
		return true;
	if ((SuperHave(SC_ANTINUKE) <= 0) && Factory::gHaveT2
		&& (Military::FoeTierAbove(1) > 0.f))
		return true;
	return WealthWaiver();
}

// Where a strategic static goes. Silos, gantries and anti-nukes go as deep in
// the base as the tech lab does -- they are the most protection-hungry things
// we own. A long-range gun and a heavy turret face the fight instead: the
// choke behind our own front if there is one, otherwise the base front.
// THE GUN GOES UP ON THE HILL (apexearth 2026-09-16: long-range cannons on
// high ground fire long distances unobstructed; the flat is allowed, hills
// are preferred). The highest legal ground within a short walk of the
// chosen site takes it -- height, then nearness on a tie.
// Highest first, so the engine's site search runs until the first legal one
// instead of once per higher point; the answer is cached per def and spot.
array<int> gHgDef;
array<int> gHgKey;
array<int> gHgAt;
array<AIFloat3> gHgPos;
AIFloat3 HighGroundNear(CCircuitDef@ def, const AIFloat3& in site, float r)
{
	if ((def is null) || !OnMap(site))
		return site;
	const int key = (int(site.x) / 64) * 4096 + (int(site.z) / 64);
	for (uint i = 0; i < gHgDef.length(); ++i) {
		if ((gHgDef[i] == int(def.id)) && (gHgKey[i] == key) && (ai.frame - gHgAt[i] < 10 * SECOND)
				&& !LrBanned(int(def.id), gHgPos[i]))   // 99v
			return gHgPos[i];
	}
	const float h0 = ai.GetElevationAt(site);
	array<float> hs;
	array<float> ds;
	array<AIFloat3> ps;
	const float step = 96.f;
	for (float dz = -r; dz <= r; dz += step) {
		for (float dx = -r; dx <= r; dx += step) {
			const float d = dx * dx + dz * dz;
			if (d > r * r)
				continue;
			const AIFloat3 p = site + AIFloat3(dx, 0.f, dz);
			if (!OnMap(p))
				continue;
			const float h = ai.GetElevationAt(p);
			if (h <= h0)
				continue;
			hs.insertLast(h);
			ds.insertLast(d);
			ps.insertLast(p);
		}
	}
	AIFloat3 best = site;
	array<bool> tried(hs.length(), false);
	for (uint n = 0; n < hs.length(); ++n) {
		int k = -1;
		for (uint j = 0; j < hs.length(); ++j) {
			if (tried[j])
				continue;
			if ((k < 0) || (hs[j] > hs[k]) || ((hs[j] == hs[k]) && (ds[j] < ds[k])))
				k = int(j);
		}
		if (k < 0)
			break;
		tried[k] = true;
		const AIFloat3 s = ai.FindBuildSiteNear(def, ps[k], 64.f);
		if (OnMap(s) && (s.distance2D(ps[k]) <= 64.f) && !NearBlockedFor(s, int(def.id)) && !LrBanned(int(def.id), s)) {
			best = s;
			break;
		}
	}
	uint slot = gHgDef.length();
	for (uint i = 0; i < gHgDef.length(); ++i) {
		if (ai.frame - gHgAt[i] >= 10 * SECOND) {
			slot = i;
			break;
		}
	}
	if (slot == gHgDef.length()) {
		gHgDef.insertLast(0);
		gHgKey.insertLast(0);
		gHgAt.insertLast(0);
		gHgPos.insertLast(best);
	}
	gHgDef[slot] = int(def.id);
	gHgKey[slot] = key;
	gHgAt[slot] = ai.frame;
	gHgPos[slot] = best;
	return best;
}

//------------------------------------------------------------------------------
// apex-patch (local) 223 (spec docs/superpowers/specs/2026-12-21-apex-cannons-behind-turrets-design.md): A SEAT'S FIRST FIVE
// LONG-RANGE CANNONS STAND BEHIND ITS TURRETS (user 2026-12-21: "they should be behind our T2 turrets for the first 5 per
// bot, after that original rules can apply"; with no T2 turret "use any turret, T1 included"; plain and super cannons).
// The site is apex_lr_behind_d straight away from the enemy's centre from one of this seat's own armed ground turrets: tier 2+ first,
// then tier 1, each kind nearest the site the old rules give. No high ground and no forward step for these.
// ACCEPTED: a seat with no armed ground turret, or no base anchor, uses the old site; a turret that dies after the site
// was chosen leaves the cannon where a turret was; the five are counted over the game and not given back when lost.
//------------------------------------------------------------------------------
int gLbhDone = 0;        // long-range cannons this seat has finished
int gLbhLogAt = 0;

void LbhNoteFinished(CCircuitUnit@ unit)
{
	if ((unit is null) || (unit.circuitDef is null))
		return;
	const int d = int(unit.circuitDef.id);
	if (LrPlain(d) || IsSuperGun(d))
		++gLbhDone;
}

// A turret's tier is the lowest plant tier whose builders can raise it; a turret only commanders raise is tier 1.
// TreeTier knows plants only, so this walks builder -> the plant that makes the builder.
array<int> gLbhTier;

int LbhTier(int d)
{
	if (!Catalog::ValidId(d))
		return 1;
	if (int(gLbhTier.length()) <= Catalog::gDefCount)
		gLbhTier.resize(Catalog::gDefCount + 1);
	if (gLbhTier[d] != 0)
		return gLbhTier[d];
	int lbT = 99;
	const array<int>@ lbBy = Catalog::gBuiltBy[d];
	for (uint i = 0; i < lbBy.length(); ++i) {
		const int lbB = lbBy[i];
		if (!Catalog::ValidId(lbB))
			continue;
		int lbBt = 99;
		const array<int>@ lbPl = Catalog::gBuiltBy[lbB];
		for (uint k = 0; k < lbPl.length(); ++k) {
			const int lbPt = TreeTier(lbPl[k]);
			if ((lbPt > 0) && (lbPt < lbBt))
				lbBt = lbPt;
		}
		if (lbBt == 99)   // a hand no plant makes (a commander, upgraded ones included: those raise T2 turrets) says nothing about the tier
			continue;
		if (lbBt < lbT)
			lbT = lbBt;
	}
	if (lbT == 99)
		lbT = 1;
	gLbhTier[d] = lbT;
	const CCircuitDef@ lbCd = Catalog::Def(d);
	AiLog(Factory::T() + "apex: lr-tier t=" + ai.teamId + " def=" + ((lbCd is null) ? "?" : lbCd.GetName()) + " tier=" + lbT + " builders=" + lbBy.length());
	return lbT;
}

bool LbhGun(const CCircuitDef@ d)
{
	return (d !is null) && !d.IsMobile() && (d.GetSurfThreat() > 0.f);
}

// the rule holds for the next cannon: under the count, an anchor to be behind toward, and a turret of ours standing
bool LbhActive()
{
	if (float(gLbhDone) >= ai.GetTunable("apex_lr_behind_n", TUNE_LR_BEHIND_N))
		return false;
	if (!Base::gAnchorSet)
		return false;
	for (uint i = 0; (i < Military::gFencePos.length()) && (i < Military::gFenceDef.length()); ++i) {
		if (LbhGun(Military::gFenceDef[i]))
			return true;
	}
	return false;
}

// their bases, as SuperGunSite groups them: known factories within 2,500 of one another
void LbhBases(array<AIFloat3>& lbB)
{
	array<float> lbW;
	const int lbTot = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < lbTot; ++e) {
		const int ed = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if ((ed <= 0) || (ed > Catalog::gDefCount) || Catalog::gMobile[ed] || (Catalog::gBuildsList[ed].length() == 0))
			continue;
		const int lbLos = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((lbLos < 0) || ((lbLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 lbEp = aiEnemyMgr.GetEnemyUnitPosAt(e);
		if (!OnMap(lbEp))
			continue;
		int lbNear = -1;
		for (uint b = 0; b < lbB.length(); ++b) {
			if (lbB[b].distance2D(lbEp) < 2500.f) {
				lbNear = int(b);
				break;
			}
		}
		if (lbNear < 0) {
			lbB.insertLast(lbEp);
			lbW.insertLast(1.f);
		} else {
			const uint lbN = uint(lbNear);
			AIFloat3 lbMid = lbB[lbN];
			lbMid.x = (lbMid.x * lbW[lbN] + lbEp.x) / (lbW[lbN] + 1.f);
			lbMid.z = (lbMid.z * lbW[lbN] + lbEp.z) / (lbW[lbN] + 1.f);
			lbB[lbN] = lbMid;
			lbW[lbN] += 1.f;
		}
	}
}

//------------------------------------------------------------------------------
// apex-patch (local) 233 (spec docs/superpowers/specs/2026-12-22-apex-cannon-reach-gun-storage-design.md): A PLAIN CANNON'S SITE
// MUST REACH WHAT IT IS PRICED ON. 223's point behind the turret nearest the gate choke stood 6,000+ from their base on
// Glitters Extended and every priced cannon read inReachM 0. A turret point that holds no remembered enemy structure metal
// within 0.9 of the cannon's range is skipped; with none left (or, with 223 off, a stock site that reaches nothing) the site
// walks from our base toward the nearest known enemy structure, in 256 steps, to the first safe point in reach.
// ACCEPTED: the reading is remembered metal, so a base never seen gives no walk and today's site stands.
//------------------------------------------------------------------------------
array<bool> gLbhWalk(ai.GetDefCount() + 1, false);   // this def's last site was a reach-walk point (the 223 gates read LbhHeldFor)
int gLrReachLogAt = 0;

bool LrReachOn()
{
	return ai.GetTunable("apex_lr_reach", TUNE_LR_REACH) > 0.f;
}

// 223's gates (99r's move-up, lr-behind-none, 203's home fallback) hold while 223 is active and the def's site is not a walk point
bool LbhHeldFor(int d)
{
	if (!LbhActive())
		return false;
	return !(Catalog::ValidId(d) && gLbhWalk[uint(d)]);
}

void LrReachLog(int d, const string& in src, const AIFloat3& in at, float inM, const string& in why)
{
	if (ai.frame < gLrReachLogAt)
		return;
	gLrReachLogAt = ai.frame + 30 * SECOND;
	const CCircuitDef@ lrCd = Catalog::Def(d);
	AiLog(Factory::T() + "apex: lr-reach t=" + ai.teamId + " def=" + ((lrCd is null) ? "?" : lrCd.GetName()) + " src=" + src
		+ " at=" + int(at.x) + "," + int(at.z) + " inM=" + int(inM) + " why=" + why);
}

// the first point on the line from our base to the nearest known enemy structure whose 0.9-range circle holds enemy structure
// metal; off-map when the walk stops first (map edge, forward limit, unsafe or banned point) or no structure is known
AIFloat3 LrReachSite(CCircuitUnit@ unit, int d, string &out lrWhy)
{
	const AIFloat3 lrNone(-1.f, 0.f, -1.f);
	lrWhy = "no-anchor";
	if ((unit is null) || !Catalog::ValidId(d) || !Base::gAnchorSet || !OnMap(Base::gAnchor))
		return lrNone;
	const float lrR = 0.9f * Catalog::gMaxRange[d];
	if (lrR <= 1.f) {
		lrWhy = "no-range";
		return lrNone;
	}
	lrWhy = "no-struct";
	bool lrHave = false;
	float lrBd = 0.f;
	AIFloat3 lrFoe;
	const int lrTot = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < lrTot; ++e) {   // their structures, as LbhBases reads the list
		const int ed = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if ((ed <= 0) || (ed > Catalog::gDefCount) || Catalog::gMobile[ed])
			continue;
		const int lrLos = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((lrLos < 0) || ((lrLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 lrEp = aiEnemyMgr.GetEnemyUnitPosAt(e);
		if (!OnMap(lrEp))
			continue;
		const float lrDd = Base::gAnchor.distance2D(lrEp);
		if (!lrHave || (lrDd < lrBd)) {
			lrHave = true;
			lrBd = lrDd;
			lrFoe = lrEp;
		}
	}
	if (!lrHave || (lrBd < 1.f))
		return lrNone;
	const float lrFwd = BgOn() ? ai.GetTunable("apex_super_gun_fwd", TUNE_SUPER_GUN_FWD) : ai.GetTunable("apex_lrpc_fwd_max", TUNE_LRPC_FWD_MAX);
	const float lrDx = (lrFoe.x - Base::gAnchor.x) / lrBd;
	const float lrDz = (lrFoe.z - Base::gAnchor.z) / lrBd;
	lrWhy = "short";
	for (float lrS = 256.f; lrS < lrBd; lrS += 256.f) {
		const AIFloat3 lrP(Base::gAnchor.x + lrDx * lrS, 0.f, Base::gAnchor.z + lrDz * lrS);
		if (!OnMap(lrP)) {
			lrWhy = "offmap";
			break;
		}
		if (Military::ForwardFraction(lrP) > lrFwd) {
			lrWhy = "fwd";
			break;
		}
		if (!ai.BuildSiteSafe(unit, lrP)) {
			lrWhy = "unsafe";
			break;
		}
		if (LrBanned(d, lrP)) {   // apex-patch (local) 233 (review): a banned spot is stepped past, not the end of the walk
			lrWhy = "banned";
			continue;
		}
		if (aiEnemyMgr.GetEnemyStructCostAt(lrP, lrR) > 0.f) {
			lrWhy = "ok";
			return lrP;
		}
	}
	return lrNone;
}

// 223 off (or no behind point): the site a plain cannon gets is the stock one if it reaches, else the walk's, else the stock one
AIFloat3 LrReachPick(CCircuitUnit@ unit, int d, const AIFloat3& in site)
{
	if (Catalog::ValidId(d))
		gLbhWalk[uint(d)] = false;
	if (!LrReachOn() || !LrPlain(d))
		return site;
	const float rpR = 0.9f * Catalog::gMaxRange[d];
	const float rpIn = (OnMap(site) && (rpR > 1.f)) ? aiEnemyMgr.GetEnemyStructCostAt(site, rpR) : 0.f;
	if (rpIn > 0.f) {
		LrReachLog(d, "stock", site, rpIn, "ok");
		return site;
	}
	string rpWhy;
	const AIFloat3 rpW = LrReachSite(unit, d, rpWhy);
	if (OnMap(rpW)) {
		gLbhWalk[uint(d)] = true;
		LrReachLog(d, "walk", rpW, aiEnemyMgr.GetEnemyStructCostAt(rpW, rpR), rpWhy);
		return rpW;
	}
	LrReachLog(d, "stock", site, rpIn, rpWhy);
	return site;
}

// The point behind a turret, or an off-map point when no turret gives one. Called only while LbhActive().
AIFloat3 LbhSite(CCircuitUnit@ unit, CCircuitDef@ def, const AIFloat3& in stock)
{
	const AIFloat3 lbNone(-1.f, 0.f, -1.f);
	const int lbD = int(def.id);
	const bool lbSuper = IsSuperGun(lbD);
	const float lbBack = ai.GetTunable("apex_lr_behind_d", TUNE_LR_BEHIND_D);
	const AIFloat3 lbRef = OnMap(stock) ? stock : Base::gAnchor;
	array<AIFloat3> lbBases;
	if (lbSuper)
		LbhBases(lbBases);
	const float lbReach = 0.9f * Catalog::gMaxRange[lbD];
	AIFloat3 lbFoe;   // the steady enemy centre LrFwdSite reads
	if (!Front::FoeMid(lbFoe))
		lbFoe = Front::FoeAnchor();
	const bool lbFoeOk = OnMap(lbFoe) && ((lbFoe.x > 1.f) || (lbFoe.z > 1.f));
	const float lbFwdMax = ai.GetTunable("apex_super_gun_fwd", TUNE_SUPER_GUN_FWD);
	const bool lbReachOn = !lbSuper && LrReachOn();   // apex-patch (local) 233: a plain cannon's turret point must reach enemy structure
	if (Catalog::ValidId(lbD))
		gLbhWalk[uint(lbD)] = false;   // 233: this site is a turret point (or none) unless the reach walk below says otherwise
	AIFloat3 lbBest = lbNone;
	int lbBestTier = 0;
	string lbBestName = "-";
	int lbSeen = 0;
	for (int lbPass = 0; (lbPass < 2) && !OnMap(lbBest); ++lbPass) {   // tier 2+ turrets, then tier 1
		float lbBd = 0.f;
		for (uint i = 0; (i < Military::gFencePos.length()) && (i < Military::gFenceDef.length()); ++i) {
			const CCircuitDef@ lbT = Military::gFenceDef[i];
			if (!LbhGun(lbT))
				continue;
			const int lbTier = LbhTier(int(lbT.id));
			if ((lbPass == 0) != (lbTier >= 2))
				continue;
			++lbSeen;
			const AIFloat3 lbTp = Military::gFencePos[i];
			// behind = the turret stands between the cannon and the enemy: step straight away from their centre. (Toward our
			// anchor was the first try: for a turret behind the base that points at the enemy, and cannons stood in front.)
			AIFloat3 lbP;
			if (lbFoeOk) {
				const float lbLen = lbTp.distance2D(lbFoe);
				if (lbLen < 1.f)
					continue;
				lbP = AIFloat3(lbTp.x + (lbTp.x - lbFoe.x) / lbLen * lbBack, 0.f, lbTp.z + (lbTp.z - lbFoe.z) / lbLen * lbBack);
			} else {   // no enemy known yet: toward our anchor
				const float lbLen = lbTp.distance2D(Base::gAnchor);
				if (lbLen < 1.f)
					continue;
				const float lbS = (lbBack < lbLen) ? lbBack : lbLen * 0.5f;
				lbP = AIFloat3(lbTp.x + (Base::gAnchor.x - lbTp.x) / lbLen * lbS, 0.f, lbTp.z + (Base::gAnchor.z - lbTp.z) / lbLen * lbS);
			}
			if (!OnMap(lbP) || !ai.BuildSiteSafe(unit, lbP))
				continue;
			if (BgOn() && (Military::ForwardFraction(lbP) > lbFwdMax))   // 203's final test would refuse it: try the next turret
				continue;
			if (lbSuper ? BgBanned(lbP) : LrBanned(lbD, lbP))
				continue;
			if (lbSuper && (SgCount(lbBases, lbP, lbReach) <= 0))   // 203: a super cannon in reach of no base is no cannon
				continue;
			if (lbReachOn && (aiEnemyMgr.GetEnemyStructCostAt(lbP, lbReach) <= 0.f))   // apex-patch (local) 233: a gun that reaches nothing is no cannon
				continue;
			const float lbDd = lbP.distance2D(lbRef);
			if (!OnMap(lbBest) || (lbDd < lbBd)) {
				lbBest = lbP;
				lbBd = lbDd;
				lbBestTier = lbTier;
				lbBestName = lbT.GetName();
			}
		}
	}
	if (ai.frame >= gLbhLogAt) {
		gLbhLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: lr-behind t=" + ai.teamId + " def=" + def.GetName() + " n=" + gLbhDone + " turret=" + lbBestName
			+ " tier=" + lbBestTier + " at=" + int(lbBest.x) + "," + int(lbBest.z) + " stock=" + int(stock.x) + "," + int(stock.z)
			+ " turrets=" + lbSeen + " why=" + (OnMap(lbBest) ? "ok" : "none"));
	}
	if (lbReachOn) {   // apex-patch (local) 233: no turret point reaches: walk from our base toward their nearest structure
		if (OnMap(lbBest)) {
			LrReachLog(lbD, "turret", lbBest, aiEnemyMgr.GetEnemyStructCostAt(lbBest, lbReach), "ok");
		} else {
			string lbWhy;
			const AIFloat3 lbWalk = LrReachSite(unit, lbD, lbWhy);
			if (OnMap(lbWalk)) {
				gLbhWalk[uint(lbD)] = true;   // released: the 223 gates treat this site as the old rules treat theirs
				LrReachLog(lbD, "walk", lbWalk, aiEnemyMgr.GetEnemyStructCostAt(lbWalk, lbReach), lbWhy);
				return lbWalk;
			}
			LrReachLog(lbD, "none", lbNone, 0.f, lbWhy);
		}
	}
	return lbBest;
}

AIFloat3 SuperSite(CCircuitUnit@ unit, int sc, CCircuitDef@ def = null)
{
	const AIFloat3 here = unit.GetPos(ai.frame);
	if (sc == SC_LRPC) {
		AIFloat3 flat = SuperSite(unit, SC_HEAVY);
		if ((def !is null) && LbhActive())   // apex-patch (local) 223: behind one of our turrets, or no site
			return LbhSite(unit, def, flat);
		if ((def !is null) && IsSuperGun(int(def.id))) {   // apex-patch (local) 99r: reach two of their bases
			flat = SuperGunSite(def, flat);
			if (BgOn()) {   // apex-patch (local) 203: no site is no site; high ground only while it stays inside the limit
				if (!OnMap(flat))
					return flat;
				const AIFloat3 ssHg = HighGroundNear(def, flat, 600.f);
				if (OnMap(ssHg) && (Military::ForwardFraction(ssHg) <= ai.GetTunable("apex_super_gun_fwd", TUNE_SUPER_GUN_FWD))
					&& !BgBanned(ssHg))
					return ssHg;
				return flat;
			}
		} else if (def !is null) {   // apex-patch (local) 99v
			const AIFloat3 ssStep = LrFwdSite(unit, int(def.id), flat);
			if (ssStep.distance2D(flat) > 1.f)
				return LrReachPick(unit, int(def.id), HighGroundNear(def, ssStep, 192.f));   // review 99v: high ground near the step, not 600 past it; 233: and it must reach
		}
		return LrReachPick(unit, (def is null) ? -1 : int(def.id), HighGroundNear(def, flat, 600.f));   // apex-patch (local) 233: a plain cannon's stock site must reach, else the walk's
	}
	if ((sc == SC_LRPC) || (sc == SC_HEAVY)) {
		if (Base::gAnchorSet) {
			// ONE GUN PER DOORWAY (apexearth 2026-09-13, his screenshot:
			// three Pulsars in the same blob while the raided flank had
			// nothing). The gate with the fewest supers already standing
			// in reach takes the next one; the old single front choke is
			// the fallback when no gate is known.
			array<AIFloat3> gates;
			if (Front::GateChokes(gates) > 0) {
				int bestN = 1 << 30;
				AIFloat3 bestAt;
				bool got = false;
				for (uint gi = 0; gi < gates.length(); ++gi) {
					AIFloat3 site;
					if (!Front::BehindChoke(gates[gi], 180.f, site))
						site = gates[gi];
					if (!OnMap(site))
						continue;
					const int n = ProtCoverCount(PROT_SUPER, site, 1200.f);
					if (n < bestN) {
						bestN = n;
						bestAt = site;
						got = true;
					}
				}
				if (got)
					return bestAt;
			}
			AIFloat3 cp;
			if (Front::FrontChoke(Base::gAnchor, cp)) {
				AIFloat3 site;
				if (!Front::BehindChoke(cp, 180.f, site))
					site = cp;
				if (OnMap(site))
					return site;
			}
			if (Base::gAxisSet) {
				const AIFloat3 p = Base::gAnchor + Base::gFwd * 300.f;
				if (OnMap(p))
					return p;
			}
		}
	}
	const AIFloat3 interior = InteriorSite(here, Catalog::Def(int(unit.circuitDef.id)));
	// A plant rises where the lathe already stands.
	if ((def !is null) && ((sc == SC_GANTRY) || (sc == SC_AIRPLANT)))
		return LatheSite(def, Catalog::Def(int(unit.circuitDef.id)), interior);
	return interior;
}

float gAntiNukeCostM = 0.f;
float gAntiPrevM = 0.f;
float AntiNukeCostM()
{
	if (gAntiNukeCostM > 0.f)
		return gAntiNukeCostM;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::ValidId(d) || !Catalog::gAvailable[d] || !Catalog::gAntiNuke[d]
				|| Catalog::gMobile[d])
			continue;
		if ((gAntiNukeCostM <= 0.f) || (Catalog::gCostM[d] < gAntiNukeCostM))
			gAntiNukeCostM = Catalog::gCostM[d];
	}
	return gAntiNukeCostM;
}

// The most big-structure metal one umbrella could cover that none covers now,
// centred on one of those structures. An umbrella worth less than its own
// cost is not built.
int gUncovAt = -1;
float gUncovM = 0.f;
AIFloat3 gUncovPos;
float UncoveredClusterM(AIFloat3& out at)
{
	if (gUncovAt == ai.frame) {
		at = gUncovPos;
		return gUncovM;
	}
	gUncovAt = ai.frame;
	gUncovM = UncoveredClusterScan(gUncovPos);
	at = gUncovPos;
	return gUncovM;
}

float UncoveredClusterScan(AIFloat3& out at, int depth = 1)
{
	const float r = ai.GetTunable("apex_antinuke_r", TUNE_ANTINUKE_R);
	array<AIFloat3> pos;
	array<float> m;
	for (uint i = 0; i < gOwnBig.length(); ++i) {
		if ((gOwnBig[i] is null) || (gOwnBig[i].circuitDef is null))
			continue;
		const AIFloat3 p = gOwnBig[i].GetPos(ai.frame);
		if (!OnMap(p) || ((depth <= 1) ? ProtCovered(PROT_ANTINUKE, p, r) : (ProtCoverCount(PROT_ANTINUKE, p, r) >= depth)))
			continue;
		if (OspSkipHome(p))   // apex-patch (local) 221: a staffed outpost's own crew covers its cluster; home hands leave it
			continue;
		pos.insertLast(p);
		m.insertLast(Catalog::gCostM[int(gOwnBig[i].circuitDef.id)]);
	}
	float best = 0.f;
	for (uint i = 0; i < pos.length(); ++i) {
		float sum = 0.f;
		for (uint j = 0; j < pos.length(); ++j)
			if (pos[i].distance2D(pos[j]) < r)
				sum += m[j];
		if (sum > best) {
			best = sum;
			at = pos[i];
		}
	}
	return best;
}

// The metal of ours an anti-nuke at `at` would cover that no standing one does: what a warhead there would take.
float AntiPreventsM(const AIFloat3 &in at)
{
	const float r = ai.GetTunable("apex_antinuke_r", TUNE_ANTINUKE_R);
	float m = 0.f;
	for (uint i = 0; i < gOwnBig.length(); ++i) {
		if ((gOwnBig[i] is null) || (gOwnBig[i].circuitDef is null))
			continue;
		const AIFloat3 p = gOwnBig[i].GetPos(ai.frame);
		if (!OnMap(p) || (p.distance2D(at) >= r) || ProtCovered(PROT_ANTINUKE, p, r))
			continue;
		m += Catalog::gCostM[int(gOwnBig[i].circuitDef.id)];
	}
	return m;
}

// A second anti-nuke belongs over ground the first one does not reach.
int gDeepAt = -1;
float gDeepM = 0.f;
AIFloat3 gDeepPos;
// A target short of its salvo depth: the core, or a cluster worth more than the antis it needs.
// The core's antis, with what they hold now: their restock race against the silos (Brain::AntisForSalvo).
int CoreAntiNeed(const AIFloat3& in core, float r)
{
	const int k = ProtCoverCount(PROT_ANTINUKE, core, r);
	return Brain::AntisForSalvo(k, Brain::AntiStockNear(core, r));
}

bool AntiDeficit(int need)
{
	if (need <= 0)
		return false;
	const float r = ai.GetTunable("apex_antinuke_r", TUNE_ANTINUKE_R);
	const AIFloat3 core = gFarmSet ? gFarmPos
			: (Base::gAnchorSet ? Base::gAnchor : Builder::gHomePos);
	if (OnMap(core) && (ProtCoverCount(PROT_ANTINUKE, core, r) < CoreAntiNeed(core, r)))
		return true;
	if (gDeepAt != ai.frame) {
		gDeepAt = ai.frame;
		gDeepM = UncoveredClusterScan(gDeepPos, need);
	}
	return gDeepM > float(need) * AntiNukeCostM();
}

bool AntiNukeSite(CCircuitUnit@ unit, AIFloat3& out at)
{
	const float r = ai.GetTunable("apex_antinuke_r", TUNE_ANTINUKE_R);
	const AIFloat3 core = gFarmSet ? gFarmPos
			: (Base::gAnchorSet ? Base::gAnchor : Builder::gHomePos);
	if (OnMap(core) && !ProtCovered(PROT_ANTINUKE, core, r)) {
		at = SuperSite(unit, SC_ANTINUKE);
		return OnMap(at);
	}
	if (UncoveredClusterM(at) > AntiNukeCostM())
		return true;
	// DEPTH AT THE CORE (apexearth 2026-09-13: "in late game we may want our
	// anti nuke coverage to go from just 1 AN to ~3 AN"): a second and third
	// umbrella over the core once the economy is large -- a volley beats one
	// stockpile, and the base under it is the whole game.
	if (OnMap(core)) {
		TrackIncome();
		const float inc = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
		int depth = 1 + int(inc / 400.f);
		if (depth > 3)
			depth = 3;
		// ...and one past their silos, whatever our income (his 2026-10-03).
		const int bySilo = Brain::EnemyNukeSilos() + 1;
		if ((Brain::EnemyNukeSilos() > 0) && (bySilo > depth))
			depth = bySilo;
		// ...and enough over the core to live through their worst salvo (his 10-19).
		const int bySalvo = CoreAntiNeed(core, r);
		if (bySalvo > depth)
			depth = bySalvo;
		if (ProtCoverCount(PROT_ANTINUKE, core, r) < depth) {
			at = SuperSite(unit, SC_ANTINUKE);
			return OnMap(at);
		}
	}
	// ...and any cluster worth more than the antis its own salvo depth costs: the salvo can land anywhere.
	const int need = Brain::AntisForSalvo();
	if (need > 1) {
		if (gDeepAt != ai.frame) {
			gDeepAt = ai.frame;
			gDeepM = UncoveredClusterScan(gDeepPos, need);
		}
		if (gDeepM > float(need) * AntiNukeCostM()) {
			at = gDeepPos;
			return true;
		}
	}
	return false;
}

// An advanced plant under construction, and its ledger row: read by the assist path and the guards' log. Starts are
// no longer serialized on it (his 12-09 ruling: plant starts are the pricing's to decide, not a one-at-a-time rule).
int gAdvInFlightRow = -1;   // the ledger row the last true answer stood on
bool AdvPlantInFlight()
{
	gAdvInFlightRow = -1;
	for (uint ci = 0; ci < ComLen(); ++ci) {
		if (gComState[ci] == CS_FINISHED)
			continue;
		const int d = gComDef[ci];
		if (!Catalog::ValidId(d) || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0))
			continue;
		if ((Factory::userData[d].attr
			& (Factory::Attr::T2 | Factory::Attr::T3)) == 0)
			continue;
		// An order nobody is walking to is not in flight (the same clause
		// as AnyPlantInFlight): an abandoned T2 vehicle plant order
		// deferred every T2 lab ask for the five minutes it took to time
		// out (his Isthmus game, T2 at 15.7 min against their 6.5).
		if ((gComState[ci] == CS_ORDERED) && (gComTask[ci] !is null)
			&& (Requests::Workers(gComTask[ci]) == 0))
			continue;
		gAdvInFlightRow = int(ci);
		return true;
	}
	return false;
}

// ANY tier. T1 starts had no serialization at all, and his watched loss
// bought plant:armlab and plant:armhp EIGHT FRAMES apart at 16.7 min while
// losing -- the same "huge no no" one tier down. Same law, same waiver.
bool AnyPlantInFlight()
{
	gAdvInFlightRow = -1;
	for (uint ci = 0; ci < ComLen(); ++ci) {
		if (gComState[ci] == CS_FINISHED)
			continue;
		const int d = gComDef[ci];
		if (!Catalog::ValidId(d) || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0))
			continue;
		// An order nobody is walking to is not in flight; it is the orphan
		// the next plant ask adopts (Requests::Take's fork test).
		if ((gComState[ci] == CS_ORDERED) && (gComTask[ci] !is null)
			&& (Requests::Workers(gComTask[ci]) == 0))
			continue;
		// Nor is a crewless frame: counted, it deferred the only ask that
		// re-adopts it, and the frame rotted.
		if (ComIsOrphan(ci))
			continue;
		gAdvInFlightRow = int(ci);
		return true;
	}
	return false;
}

// apex-patch (local) 248 (spec 2026-12-22-apex-spill-rungs-design.md part 1): RUNG 2, MORE PLANTS WHILE THE BANK SPILLS.
// Plants in flight, counted by AnyPlantInFlight's own rules (an order nobody walks to, and a crewless frame, are not in flight),
// up to sprCap (the count stops there). Leaves gAdvInFlightRow alone.
int SprPlantsInFlight(int sprCap)
{
	int sprN = 0;
	for (uint sprI = 0; sprI < ComLen(); ++sprI) {
		if (gComState[sprI] == CS_FINISHED)
			continue;
		const int sprD = gComDef[sprI];
		if (!Catalog::ValidId(sprD) || Catalog::gMobile[sprD] || (Catalog::gBuildsList[sprD].length() == 0))
			continue;
		if ((gComState[sprI] == CS_ORDERED) && (gComTask[sprI] !is null) && (Requests::Workers(gComTask[sprI]) == 0))
			continue;
		if (ComIsOrphan(sprI))
			continue;
		if (++sprN >= sprCap)
			break;
	}
	return sprN;
}

int SprInflightCap()
{
	const int sprC = int(ai.GetTunable("apex_spill_plants_inflight", TUNE_SPILL_PLANTS_INFLIGHT));
	return (sprC > 1) ? sprC : 1;
}

// the T2 land or sea plant (a yard too) of ours with the most army metal delivered (Brain::LineOutMps, the figure gArmyLinesOut sums) that this builder
// can build and has no live request; -1 when no T2 line has delivered anything
// ACCEPTED: LineOutMps is an average decaying with apex_army_fill_s (180 s), not a strict 5 minute window; a def with a live request is skipped, so two copies in flight are of two different plants
int SprBusiestT2Def(CCircuitUnit@ sprU)
{
	int sprBest = -1;
	float sprMps = 0.f;
	for (uint sprI = 0; sprI < Factory::gFacUnits.length(); ++sprI) {
		CCircuitUnit@ sprF = Factory::gFacUnits[sprI];
		if ((sprF is null) || (sprF.circuitDef is null))
			continue;
		const int sprD = int(sprF.circuitDef.id);
		if (!Catalog::ValidId(sprD) || AirPlant(sprD) || IsGantryDef(sprD)
			|| (Catalog::gBuildsList[sprD].length() == 0) || (PlantTier(sprD) != 2))
			continue;
		const float sprGot = Brain::LineOutMps(sprF.id);
		if ((sprGot <= sprMps) || !sprU.circuitDef.CanBuild(Catalog::Def(sprD)) || Requests::LiveOfDef(Catalog::Def(sprD)))
			continue;
		sprMps = sprGot;
		sprBest = sprD;
	}
	return sprBest;
}

// every finished land gantry of ours has its nanos: FloorGapAt (247's T2/gantry floor) reads 0 or less for each, and one stands
int gSprNanoedAt = -999999;
bool gSprNanoed = false;
bool SprGantryNanoed()
{
	if (ai.frame - gSprNanoedAt < SECOND)
		return gSprNanoed;
	gSprNanoedAt = ai.frame;
	bool sprAny = false;
	bool sprFull = true;
	for (uint sprI = 0; sprI < Factory::gFacUnits.length(); ++sprI) {
		CCircuitUnit@ sprF = Factory::gFacUnits[sprI];
		if ((sprF is null) || (sprF.circuitDef is null))
			continue;
		const int sprD = int(sprF.circuitDef.id);
		if (!Catalog::ValidId(sprD) || !IsGantryDef(sprD) || AirPlant(sprD))
			continue;
		const AIFloat3 sprP = sprF.GetPos(ai.frame);
		if (!OnMap(sprP))
			continue;
		sprAny = true;
		if (FloorGapAt(sprP, sprD) > 0)
			sprFull = false;
	}
	gSprNanoed = sprAny && sprFull;
	return gSprNanoed;
}

int gNextAdvDeferLog = 0;
void AdvDeferLog(const string& in what)
{
	if (ai.frame < gNextAdvDeferLog)
		return;
	gNextAdvDeferLog = ai.frame + 30 * SECOND;
	string row = "";
	if ((gAdvInFlightRow >= 0) && (gAdvInFlightRow < int(ComLen()))) {
		const uint r = uint(gAdvInFlightRow);
		row = " " + Catalog::Def(gComDef[r]).GetName() + " state=" + gComState[r]
			+ " at=" + int(gComPos[r].x) + "," + int(gComPos[r].z)
			+ " task=" + ((gComTask[r] is null) ? "none" : "live")
			+ " workers=" + ((gComTask[r] is null) ? 0 : Requests::Workers(gComTask[r]))
			// why nobody helps it (11-14: an advanced air plant one hand built for 12 min held the T2 lab; its
			// assist was never offered): is it the unlock the assist path serves, and who else stands there
			+ " unlock=" + (Requests::IsMetalUnlock(Catalog::Def(gComDef[r])) ? 1 : 0)
			+ " makesUp=" + (MakesUpgradeHands(gComDef[r]) ? 1 : 0)
			+ " upPlant=" + (UpgradeHandPlantStanding() ? 1 : 0)
			+ " cap=" + ((gComTask[r] is null) ? 0 : int(Requests::SiteWorkerCap(Catalog::Def(gComDef[r]))))
			+ " done=" + ((gComTask[r] is null) ? "-" : formatFloat(Requests::Progress(gComTask[r]), "", 0, 2));
	}
	AiLog("apex: adv-plant defer t=" + ai.teamId + " " + what
		+ " -- an advanced plant is already in flight:" + row);
}

int gNextSuperLog = 0;
int gNextLrpcLog = 0;
array<int> gNextSiegeLog(2, 0);
float gLrpcInReach = 0.f;

// Metal per hit point of a structure, read off the defs: what a shell that
// lands on a building takes away from the owner. The median, because a sum
// ratio is owned by the cosmetic hats at 5.6M hp.
float gStructMPerHp = -1.f;
float StructMetalPerHp()
{
	if (gStructMPerHp > 0.f)
		return gStructMPerHp;
	array<float> r;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || (Catalog::gHealth[d] <= 0.f)
				|| (Catalog::gCostM[d] <= 1.f))
			continue;
		r.insertLast(Catalog::gCostM[d] / Catalog::gHealth[d]);
	}
	if (r.length() > 0) {
		r.sortAsc();
		gStructMPerHp = r[r.length() / 2];
	}
	return (gStructMPerHp > 0.f) ? gStructMPerHp : 0.1f;
}

// A GUN IS WORTH THE BASE IT GRINDS DOWN (apexearth 2026-09-29: "if you built a
// Ragnarok and just shot that directly at the enemy base, you eventually wear
// down all their shields and then they'll die"). Metal of their structures it
// destroys per second over the amortisation window, capped by what stands in
// reach. Affordability priced these on (budget-bill)/budget, which is why no
// rapid-fire cannon was built in ~60 games. Blind, the start box in reach
// stands for their base at the nuke's prior (docs/doctrine.md: they jam; the base is in
// the box). Returns the in-reach metal through inReachM for the log.
// ONE PRICE FOR A DEAD BUILDING, WHOEVER KILLS IT (apex_lrpc_prize; his 10-24: our own LRPC massing -- he won Canis
// River with ~17, ours stopped at 4-8). A gun's kills were credited as the buildings' metal alone, ~32 m/s whatever
// stood in reach, while a bomber's prize (NaPrizeOf) is the metal and the output lost until they rebuild. The ratio
// of the two over what stands in this gun's reach; held 30 s per 512-elmo area.
array<int> gLpKey;
array<int> gLpAt;
array<float> gLpRatio;
float LrpcPrizeRatio(const AIFloat3& in at, float reach)
{
	if (ai.GetTunable("apex_lrpc_prize", TUNE_LRPC_PRIZE) <= 0.f)
		return 1.f;
	const int key = int(at.x / 512.f) * 1000 + int(at.z / 512.f);
	const int k = gLpKey.find(key);
	if ((k >= 0) && (ai.frame < gLpAt[uint(k)] + 30 * SECOND))
		return gLpRatio[uint(k)];
	AIFloat3 foe = aiSetupMgr.GetEnemyBoxCentre();
	const bool foeOk = OnMap(foe);
	float metal = 0.f, prize = 0.f;
	const float spotInc = Air::NaSpotInc();
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if ((d <= 0) || (d > Catalog::gDefCount) || Catalog::gMobile[d])
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
		if (p.distance2D(at) > reach)
			continue;
		metal += Catalog::gCostM[d];
		prize += Air::NaPrizeOf(d, p, foeOk ? foe : p, spotInc);
	}
	const float ratio = (metal > 1.f) ? ((prize > metal) ? prize / metal : 1.f) : 1.f;
	if (k >= 0) {
		gLpAt[uint(k)] = ai.frame;
		gLpRatio[uint(k)] = ratio;
	} else {
		gLpKey.insertLast(key);
		gLpAt.insertLast(ai.frame);
		gLpRatio.insertLast(ratio);
		if (gLpKey.length() > 64) {
			gLpKey.removeAt(0);
			gLpAt.removeAt(0);
			gLpRatio.removeAt(0);
		}
	}
	return ratio;
}

// apex-patch (local) 99v: MORE LRPCS OVER TIME, SITED FORWARD (user 2026-12-10: "i want more and more lrpcs to be
// built so by end game there is enough flying around to destroy solo T3 units and be dangerous enough for groups of
// t3"; "building them closer to the front as the game goes on").
bool LrPlain(int d)
{
	return Catalog::ValidId(d) && !Catalog::gMobile[d] && (SuperClassOf(d) == SC_LRPC) && !IsSuperGun(d);
}

// V1 SITES WHERE ORDERS KEEP DYING ARE DROPPED. 112 min into a 16-AI game one seat had 40 LRPC orders and one gun:
// the same unreachable high ground was re-picked. Orders at a site are counted once a minute (builders joining one
// order are one); apex_lrpc_site_fails within apex_lrpc_ban_s with no gun standing there bans it.
array<AIFloat3> gLbPos;
array<int> gLbFirst;
array<int> gLbLast;
array<int> gLbN;
int gLbRestUntil = 0;   // review 99v

void LrSiteNote(int d, const AIFloat3& in at)
{
	if (!LrPlain(d) || !OnMap(at))
		return;
	const int lbBan = int(ai.GetTunable("apex_lrpc_ban_s", TUNE_LRPC_BAN_S)) * SECOND;
	for (uint i = 0; i < gLbPos.length(); ++i) {
		if (gLbPos[i].distance2D(at) > 300.f)
			continue;
		if (ai.frame - gLbLast[i] < 60 * SECOND)
			return;
		if ((gLbN[i] >= int(ai.GetTunable("apex_lrpc_site_fails", TUNE_LRPC_SITE_FAILS)))
				&& (ai.frame - gLbLast[i] <= lbBan))
			return;   // review 99v: banned already; a note must not keep it banned forever
		if (ai.frame - gLbFirst[i] > lbBan) {
			gLbFirst[i] = ai.frame;
			gLbN[i] = 0;
		}
		gLbLast[i] = ai.frame;
		++gLbN[i];
		if (gLbN[i] == int(ai.GetTunable("apex_lrpc_site_fails", TUNE_LRPC_SITE_FAILS)))
			AiLog(Factory::T() + "apex: lrpc-ban t=" + ai.teamId + " at=" + int(gLbPos[i].x) + "," + int(gLbPos[i].z)
				+ " n=" + gLbN[i]);
		return;
	}
	gLbPos.insertLast(at);
	gLbFirst.insertLast(ai.frame);
	gLbLast.insertLast(ai.frame);
	gLbN.insertLast(1);
}

bool LrBanned(int d, const AIFloat3& in at)
{
	if (BgBanned(at) && (LrPlain(d) || IsSuperGun(d)))
		return true;   // apex-patch (local) 203: a site where a super cannon's order died or its frame was lost (BgBanSite)
	if (!LrPlain(d) || !OnMap(at) || (ai.GetTunable("apex_lrpc_ban_s", TUNE_LRPC_BAN_S) <= 0.f))
		return false;
	const int lbBan = int(ai.GetTunable("apex_lrpc_ban_s", TUNE_LRPC_BAN_S)) * SECOND;
	const int lbFails = int(ai.GetTunable("apex_lrpc_site_fails", TUNE_LRPC_SITE_FAILS));
	for (uint i = 0; i < gLbPos.length(); ++i) {
		if ((gLbN[i] < lbFails) || (ai.frame - gLbLast[i] > lbBan) || (gLbPos[i].distance2D(at) > 300.f))
			continue;
		bool lbLive = false;   // review 99v: an order or frame in the ledger at the site
		for (uint ci = 0; ci < ComLen(); ++ci) {
			if ((gComState[ci] != CS_FINISHED) && LrPlain(gComDef[ci]) && !ComIsOrphan(ci)
					&& (gComPos[ci].distance2D(gLbPos[i]) <= 300.f)) {
				lbLive = true;
				break;
			}
		}
		if (lbLive)
			continue;
		array<CCircuitUnit@>@ lbUs = ai.GetOwnUnitsOfDef(Catalog::Def(d), gLbPos[i], 300.f);
		if ((lbUs !is null) && (lbUs.length() > 0))
			continue;   // a gun (or its frame) stands there: the site works
		return true;
	}
	return false;
}

// V2 ENEMY GROUND ARMY IN REACH, seen or on radar, armed at the surface; T3 counted apex_lrpc_t3_mul. Gathered every 2 s.
int gLaAt = -1;
array<AIFloat3> gLaPos;
array<float> gLaM;

float LrArmyIn(const AIFloat3& in at, float reach)
{
	if ((gLaAt < 0) || (ai.frame - gLaAt >= 2 * SECOND)) {
		gLaAt = ai.frame;
		gLaPos.resize(0);
		gLaM.resize(0);
		const float laT3 = ai.GetTunable("apex_lrpc_t3_mul", TUNE_LRPC_T3_MUL);
		const int laTotal = aiEnemyMgr.GetEnemyUnitTotal();
		for (int e = 0; e < laTotal; ++e) {
			const int laD = aiEnemyMgr.GetEnemyUnitDefAt(e);
			if (!Catalog::ValidId(laD) || !Catalog::gMobile[laD] || Catalog::gFlyer[laD] || (Catalog::gSurfT[laD] <= 0.01f))
				continue;
			const int laLos = aiEnemyMgr.GetEnemyUnitLosAt(e);
			if ((laLos < 0) || ((laLos & (8 | 32 | 64)) != 0) || ((laLos & (1 | 2)) == 0))
				continue;
			gLaPos.insertLast(aiEnemyMgr.GetEnemyUnitPosAt(e));
			gLaM.insertLast(Catalog::gCostM[laD] * ((DefTier(laD) >= 3) ? laT3 : 1.f));
		}
	}
	float laSum = 0.f;
	for (uint k = 0; k < gLaPos.length(); ++k) {
		if (gLaPos[k].distance2D(at) <= reach)
			laSum += gLaM[k];
	}
	return laSum;
}

// the late-game ramp: 1 until apex_lrpc_ramp_from minutes, then +1 per apex_lrpc_ramp_min minutes
float LrRamp()
{
	const float lrMin = float(ai.frame) / float(60 * SECOND);
	const float lrFrom = ai.GetTunable("apex_lrpc_ramp_from", TUNE_LRPC_RAMP_FROM);
	const float lrPer = ai.GetTunable("apex_lrpc_ramp_min", TUNE_LRPC_RAMP_MIN);
	if ((lrPer <= 0.f) || (lrMin <= lrFrom))
		return 1.f;
	const float lrRamp = 1.f + (lrMin - lrFrom) / lrPer;
	const float lrMax = ai.GetTunable("apex_lrpc_ramp_max", TUNE_LRPC_RAMP_MAX);   // review 99v
	return ((lrMax > 1.f) && (lrRamp > lrMax)) ? lrMax : lrRamp;
}

// V3 THE SITE STEPS FORWARD WITH THE GAME: from apex_lrpc_fwd_from minutes, along the line toward the enemy, to the
// forward fraction that grows to apex_lrpc_fwd_max at apex_lrpc_fwd_full, stopping at the last point our builder
// would call safe and that is not banned.
int gLfLogAt = 0;

AIFloat3 LrFwdSite(CCircuitUnit@ unit, int d, const AIFloat3& in flat)
{
	const float lfMin = float(ai.frame) / float(60 * SECOND);
	const float lfFrom = ai.GetTunable("apex_lrpc_fwd_from", TUNE_LRPC_FWD_FROM);
	const float lfFull = ai.GetTunable("apex_lrpc_fwd_full", TUNE_LRPC_FWD_FULL);
	const float lfMax = ai.GetTunable("apex_lrpc_fwd_max", TUNE_LRPC_FWD_MAX);
	if ((unit is null) || !OnMap(flat) || (lfMax <= 0.f) || (lfMin < lfFrom) || (lfFull <= lfFrom))
		return flat;
	float lfF = lfMax * (lfMin - lfFrom) / (lfFull - lfFrom);
	if (lfF > lfMax)
		lfF = lfMax;
	AIFloat3 lfFoe;   // review 99v: the stable enemy axis ForwardFraction itself reads, not a moving army
	if (!Front::FoeMid(lfFoe))
		lfFoe = Front::FoeAnchor();
	if (!OnMap(lfFoe) || ((lfFoe.x <= 1.f) && (lfFoe.z <= 1.f)) || (lfFoe.distance2D(flat) < 512.f))
		return flat;
	const float lfLen = lfFoe.distance2D(flat);
	const float lfDx = (lfFoe.x - flat.x) / lfLen;
	const float lfDz = (lfFoe.z - flat.z) / lfLen;
	AIFloat3 lfStand = flat;
	for (float lfS = 256.f; lfS < lfLen; lfS += 256.f) {
		const AIFloat3 lfP(flat.x + lfDx * lfS, 0.f, flat.z + lfDz * lfS);
		if (!OnMap(lfP) || (Military::ForwardFraction(lfP) > lfF))
			break;
		if (!ai.BuildSiteSafe(unit, lfP) || LrBanned(d, lfP))
			break;
		lfStand = lfP;
	}
	if (ai.frame >= gLfLogAt) {
		gLfLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: lrpc-site t=" + ai.teamId + " fwd=" + formatFloat(Military::ForwardFraction(lfStand), "", 0, 2)
			+ " want=" + formatFloat(lfF, "", 0, 2) + " step=" + int(lfStand.distance2D(flat))
			+ " at=" + int(lfStand.x) + "," + int(lfStand.z));
	}
	return lfStand;
}

int gLgLogAt = 0;

float LrpcGain(int d, const AIFloat3& in at, float &out inReachM)
{
	const float reach = Catalog::gMaxRange[d];
	inReachM = (reach > 1.f) ? aiEnemyMgr.GetEnemyStructCostAt(at, reach) : 0.f;
	const AIFloat3 box = aiSetupMgr.GetEnemyBoxCentre();
	if ((inReachM <= 0.f) && OnMap(box) && (box.distance2D(at) <= reach))
		inReachM = ai.GetTunable("apex_nuke_base_value", TUNE_NUKE_BASE_VALUE);
	const float hz = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	const float horizon = (hz > 1.f) ? hz : 300.f;
	float killM = Catalog::gSurfDps[d] * StructMetalPerHp() * horizon;
	const float lgKill1 = killM;   // 99v: one gun's grind over the horizon, before the structures cap it
	// The next cannon grinds only what the standing ones leave: the count
	// comes out of what is in reach, not out of a ladder on income.
	float lrpcMul = ai.GetTunable("apex_lrpc_mul", TUNE_LRPC_MUL);   // apex-patch (local)
	if (lrpcMul < 1.f)
		lrpcMul = 1.f;
	float left = inReachM - (float(SuperHave(SC_LRPC)) / lrpcMul) * killM;
	if (left < 0.f)
		left = 0.f;
	if (killM > left)
		killM = left;
	// Counter-battery: killing their cannons stops what they shell us with. The
	// share of them this one newly removes over the horizon, at half the rate
	// on average as the kills arrive in turn.
	float counter = 0.f;
	const float plasma = Military::PlasmaLossRate();
	int foeN = EnemyLRPCs();
	if ((foeN <= 0) && (plasma > 0.f))
		foeN = 1;
	if ((plasma > 0.f) && (foeN > 0) && (Catalog::gHealth[d] > 1.f)) {
		const float kills = Catalog::gSurfDps[d] * horizon / Catalog::gHealth[d];
		const float have = float(SuperHave(SC_LRPC)) / lrpcMul;   // apex-patch (local)
		float f0 = have * kills / float(foeN);
		float f1 = (have + 1.f) * kills / float(foeN);
		f0 = (f0 < 1.f) ? f0 : 1.f;
		f1 = (f1 < 1.f) ? f1 : 1.f;
		counter = plasma * (f1 - f0) * 0.5f;
	}
	const float lgBase = killM * LrpcPrizeRatio(at, reach) / horizon + counter;
	if (!LrPlain(d))
		return lgBase;   // 99v: super guns as 99r left them
	if (float(SuperHave(SC_LRPC)) >= ai.GetTunable("apex_lrpc_cap", TUNE_LRPC_CAP))
		return 0.f;
	// an army is not used up like a base: each gun's share of it, up to what one gun grinds
	float lgArmy = LrArmyIn(at, reach) * ai.GetTunable("apex_lrpc_army_share", TUNE_LRPC_ARMY_SHARE);
	if (lgArmy > lgKill1)
		lgArmy = lgKill1;
	const float lgRamp = LrRamp();
	const float lgOut = (lgBase + lgArmy / horizon) * lgRamp;
	if (ai.frame >= gLgLogAt) {
		gLgLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: lrpc-gain t=" + ai.teamId + " struct=" + formatFloat(lgBase, "", 0, 1)
			+ " army=" + formatFloat(lgArmy / horizon, "", 0, 1) + " ramp=" + formatFloat(lgRamp, "", 0, 2)
			+ " have=" + SuperHave(SC_LRPC) + " at=" + int(at.x) + "," + int(at.z));
	}
	return lgOut;
}

// A LAUNCHER ANSWERS THE TURRETS OUR ARMY DIES TO (apexearth 2026-09-30):
// worth the metal we are losing to their defences that the standing launchers
// do not already answer. A paralyzer kills nothing (its dps reads ~0), so one
// answers the whole loss at that spot.
float TacticalGain(int d)
{
	const float stake = Military::StaticLossRate();
	if (stake <= 0.f)
		return 0.f;
	float cap = Catalog::gSurfDps[d] * StructMetalPerHp();
	// A stockpiled missile fires once per reload, so its dps reads near zero too, yet each shot erases a tower
	// cluster: it answers the loss at its spot like the paralyzer (11-12 turtle: cortron capped at 0.42 m/s against
	// 13 m/s lost to their guns, never built).
	if ((cap <= 0.01f * stake) || (cap > stake) || Catalog::gStock[d])
		cap = stake;
	float left = stake - float(SuperHave(SC_TACTICAL)) * cap;
	return (left < cap) ? ((left > 0.f) ? left : 0.f) : cap;
}

// Metal of their radar and jammers we know of: what a Juno removes. Summed a
// few defs per call.
float gFoeIntelM = 0.f;
float gFoeIntelAcc = 0.f;
int gFoeIntelDef = 1;
float FoeIntelM()
{
	const float w = float(AiTerrainWidth());
	const float h = float(AiTerrainHeight());
	const AIFloat3 mid(w * 0.5f, 0.f, h * 0.5f);
	const float r = sqrt(w * w + h * h) * 0.5f + 1.f;
	for (int k = 0; k < 8; ++k) {
		if (gFoeIntelDef > Catalog::gDefCount) {
			gFoeIntelM = gFoeIntelAcc;
			gFoeIntelAcc = 0.f;
			gFoeIntelDef = 1;
		}
		const int d = gFoeIntelDef++;
		if ((Catalog::gRadar[d] || Catalog::gJammer[d]) && (Catalog::gCostM[d] > 1.f))
			gFoeIntelAcc += Catalog::gCostM[d] * float(ai.CountEnemyDefNear(d, mid, r));
	}
	return gFoeIntelM;
}

// A SILO IS WORTH WHAT ITS WARHEADS DESTROY (his 10-11: unlimited range, and
// devastating against too few anti-nukes). A strike's worth -- their base at the
// director's standing value, or a richer economy cell it knows -- over the missiles
// the SIGHTED anti-nukes make it cost, net of each missile's own bill, at the rate
// this market's slice can feed missiles after the silos already standing, never
// faster than a silo stockpiles. Seen anti-nukes are what make it wait.
const float NUKE_MISSILE_M = 1000.f;     // armsilo.lua's warhead: metal and energy per shot,
const float NUKE_MISSILE_E = 125000.f;   // ...and its stockpile time
const float NUKE_STOCK_S = 120.f;

float SiloGain(float slice)
{
	const float bill = NUKE_MISSILE_M + NUKE_MISSILE_E * EPriceFloor();
	float worth = ai.GetTunable("apex_nuke_base_value", TUNE_NUKE_BASE_VALUE);
	if (Brain::gNkEcoSeen > worth)
		worth = Brain::gNkEcoSeen;
	const AIFloat3 mirror(AiTerrainWidth() - Builder::gHomePos.x, 0.f,
			AiTerrainHeight() - Builder::gHomePos.z);
	const int antis = OnMap(mirror) ? Brain::AntisCovering(mirror) : 0;
	const float per = 1.f + float(antis) * ai.GetTunable("apex_nuke_per_anti", TUNE_NUKE_PER_ANTI);
	const float net = worth / per - bill;
	const float spare = slice - float(SuperHave(SC_SILO)) * bill / NUKE_STOCK_S;
	float rate = (spare > 0.f) ? spare / bill : 0.f;
	if (rate > 1.f / NUKE_STOCK_S)
		rate = 1.f / NUKE_STOCK_S;
	const float gain = (net > 0.f) ? rate * net : 0.f;
	if (ai.frame >= gSiloGainLogAt) {
		gSiloGainLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: silo-gain worth=" + int(worth) + " antis=" + antis
			+ " per=" + int(per) + " bill=" + int(bill) + " net=" + int(net)
			+ " slice=" + formatFloat(slice, "", 0, 1) + " have=" + SuperHave(SC_SILO)
			+ " spare=" + formatFloat(spare, "", 0, 1) + " gain=" + formatFloat(gain, "", 0, 2));
	}
	return gain;
}
int gSiloGainLogAt = 0;

float JunoGain()
{
	if (SuperHave(SC_JUNO) > 0)
		return 0.f;
	const float hz = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	return FoeIntelM() / ((hz > 1.f) ? hz : 300.f);
}

// THE TARGET FIRST, THEN THE SITE (apexearth 2026-09-30): the turret group we
// mean to hit, and the gun stands outside its reach, inside the gun's own --
// halfway between the two. A gun that does not outrange it gets no site.
bool SiegeSite(CCircuitUnit@ unit, int d, AIFloat3 &out at)
{
	const AIFloat3 home = Base::gAnchorSet ? Base::gAnchor : unit.GetPos(ai.frame);
	AIFloat3 foe;
	float foeR = 0.f, foeM = 0.f;
	if (!Military::TurretTarget(foe, foeR, foeM))
		{ gSiegeSiteWhy = "no-target"; return false; }
	// Outrange the line's guns, not their super weapon: one LRPC behind a turtle's wall (reach 4,650) refused every
	// EMP launcher (3,650) against towers of 1,380 (11-12 turtle pilot).
	foeR = Military::TurretLineReach();
	const float reach = Catalog::gMaxRange[d];
	if (reach <= foeR)
		{ gSiegeSiteWhy = "outranged(r" + int(reach) + "<=line" + int(foeR) + ")"; return false; }
	const AIFloat3 back = home - foe;
	const float len = sqrt(back.x * back.x + back.z * back.z);
	if (len < 1.f)
		{ gSiegeSiteWhy = "at-home"; return false; }
	float stand = (reach + foeR) * 0.5f;
	if (stand > len)
		stand = len;
	at = foe + back * (stand / len);
	gSiegeSiteWhy = OnMap(at) ? "ok" : "offmap";
	return OnMap(at);
}
string gSiegeSiteWhy = "-";

string gGantryWhy = "";
float gGantryV = 0.f;
int gNextGantryWhyLog = 0;

// What a metal spent through this gantry fights for, over a metal spent through the best line we already run.
bool gLineWorthLogged = false;
float gGantUnlock = 0.f;
int gGantLiftAt = -1;
int gGantLiftDef = -1;
float gGantLift = 1.f;
float gGantLiftBest = 0.f;
float gGantConc = 1.f;
float GantryLift(int d, int allyDef = -1)
{
	if ((gGantLiftAt == ai.frame) && (gGantLiftDef == d))
		return gGantLift;
	gGantLiftAt = ai.frame;
	gGantLiftDef = d;
	float best = 0.f;
	float bestCost = 0.f;
	if (Catalog::ValidId(allyDef)) {
		best = PlantTopWorth(allyDef);
		bestCost = gTopCost;
	}
	for (uint ci = 0; ci < ComLen(); ++ci) {
		if (gComState[ci] != CS_FINISHED)
			continue;
		const int pd = gComDef[ci];
		if (!Catalog::ValidId(pd) || Catalog::gMobile[pd] || (Catalog::gBuildsList[pd].length() == 0))
			continue;
		const float w = PlantTopWorth(pd);
		if (w > best) {
			best = w;
			bestCost = gTopCost;
		}
	}
	gGantLiftBest = best;
	const float own = PlantTopWorth(d);
	const float ownCost = gTopCost;
	gGantLift = (best > 0.f) ? (own / best) : 1.f;
	// A big unit keeps its whole damage until it dies; a swarm of the same total stats loses damage as members fall,
	// so the one unit wins with about half its health left. In power units (sqrt of dps x health) a unit k times the
	// line's size fights as sqrt(2k/(k+1)) of its stats.
	const float k = (bestCost > 0.f) ? (ownCost / bestCost) : 1.f;
	gGantConc = (k > 1.f) ? sqrt(2.f * k / (k + 1.f)) : 1.f;
	gGantLift *= gGantConc;
	return gGantLift;
}

// A line fields the units we pick from it, so it is worth its best combat unit per metal, not the mean of its list (the
// gantry's Juggernaut and Behemoth at ~0.12 power per metal were averaged with its 0.03 artillery). gTopCost: that
// unit's cost.
float gTopCost = 0.f;
float PlantTopWorth(int d)
{
	const float ref = CombatPerMetalMean();
	gTopCost = 0.f;
	float best = 0.f;
	const array<int>@ prods = Catalog::gBuildsList[d];
	for (uint i = 0; i < prods.length(); ++i) {
		const int pd = prods[i];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd))
			continue;
		const float w = Catalog::gPower[pd] / Catalog::gCostM[pd];
		if (w > best) {
			best = w;
			gTopCost = Catalog::gCostM[pd];
		}
	}
	return (ref > 0.f) ? (best / ref) : best;
}

float PlantMeanUnitCost(int d)
{
	const array<int>@ prods = Catalog::gBuildsList[d];
	float sum = 0.f;
	int n = 0;
	for (uint i = 0; i < prods.length(); ++i) {
		const int pd = prods[i];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd))
			continue;
		sum += Catalog::gCostM[pd];
		++n;
	}
	return (n > 0) ? (sum / float(n)) : 0.f;
}

// A nuke threat we know of: one of their silos seen, or a warhead that reached us.
bool AntiThreatKnown(int sc)
{
	return (sc == SC_ANTINUKE) && ((Brain::NukeShotsRecent() > 0) || (Brain::EnemyNukeSilos() > 0));
}

//------------------------------------------------------------------------------
// apex-patch (local) 219 (spec docs/superpowers/specs/2026-12-21-apex-an-threat-design.md): ANTI-NUKES FOLLOW THE ENEMY
// NUKE THREAT (user 2026-12-21: "i am seeing matches where enemy has none, we have 5 nukes and 22 ANs"). In the 21:39
// game one ally silo set off 106's "ours" trigger on all 8 seats, each owed 2 mobile anti-nukes, and the blind static
// count grew one per uncovered cluster. With apex_an_threat_only on, "ours" owes no mobile anti-nuke, and with no
// enemy nuke known the static count stops at 1 per seat, 2 once smoothed metal income reaches apex_an_blind_rich.
// ACCEPTED: the cap is per seat (8 rich seats may stand 16); our own silos alone buy no anti-nuke.
//------------------------------------------------------------------------------
bool AnThreatOnly()
{
	return ai.GetTunable("apex_an_threat_only", TUNE_AN_THREAT_ONLY) > 0.f;
}

// The most static anti-nukes wanted while no enemy nuke threat is known; 0 = no cap (switch off, or a threat known).
int AnBlindCap()
{
	if (!AnThreatOnly() || AntiThreatKnown(SC_ANTINUKE))
		return 0;
	TrackIncome();
	const float abInc = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
	return (abInc >= ai.GetTunable("apex_an_blind_rich", TUNE_AN_BLIND_RICH)) ? 2 : 1;
}

void GantryWhy(int sc, const string &in why)
{
	if (sc == SC_GANTRY)
		gGantryWhy = why;
}

// Why no gantry is asked for while none stands: the skips in ProposeSuper were silent (his 10-17
// game: first frame lost at 14.4 min, no gantry ask until 26.7 at 240-480 m/s with storage full).
void GantryWhyLog(CCircuitUnit@ unit, const string &in why, float v, const Want@ w)
{
	if ((ai.frame < gNextGantryWhyLog) || (why == "not-offered") || (SuperHave(SC_GANTRY) > 0))
		return;
	const array<int>@ bo = Catalog::BuildsOf(int(unit.circuitDef.id));
	bool can = false;
	for (uint i = 0; (i < bo.length()) && !can; ++i)
		can = (SuperClassOf(bo[i]) == SC_GANTRY);
	if (!can)
		return;
	gNextGantryWhyLog = ai.frame + 30 * SECOND;
	AiLog("apex: gantry-why t=" + ai.teamId + " by=" + unit.circuitDef.GetName() + " " + why
		+ " v=" + formatFloat(v * 1000.f, "", 0, 2)
		+ " best=" + ((w.def is null) ? "none" : w.def.GetName())
		+ " bestV=" + formatFloat(w.value * 1000.f, "", 0, 2)
		+ " inc=" + int((gIncEma > 0.f) ? gIncEma : Eco::MInc())
		+ " over=" + int(OverflowM())
		+ " flight=" + gSuperFlight
		+ " lift=" + formatFloat(gGantLift, "", 0, 2)
		+ " gantW=" + formatFloat((gGantLiftDef > 0) ? PlantTopWorth(gGantLiftDef) : 0.f, "", 0, 2)
		+ " bestLineW=" + formatFloat(gGantLiftBest, "", 0, 2)
		+ " conc=" + formatFloat(gGantConc, "", 0, 2)
		+ " unlock=" + formatFloat(gGantUnlock, "", 0, 2)
		+ " armyFlow=" + formatFloat(ArmySpendFlow(), "", 0, 1)
		+ " spare=" + formatFloat(SpareMetalRate(), "", 0, 1));
}

int gSmNextLog = 0;   // apex-patch (local)
Want@ ProposeSuper(CCircuitUnit@ unit)
{
	Want w;
	Want wIns;
	Want wGun;    // apex-patch (local) 178: the super cannon of the elected seat
	Want wGant;   // apex-patch (local) 177: the best gantry, whatever else is on offer
	if (!gLineWorthLogged) {
		gLineWorthLogged = true;
		string s = "";
		for (int d = 1; d <= Catalog::gDefCount; ++d)
			if (Catalog::gAvailable[d] && !Catalog::gMobile[d] && (Catalog::gBuildsList[d].length() > 0))
				s += " " + Catalog::Def(d).GetName() + "=" + formatFloat(PlantLineWorth(d), "", 0, 2);
		AiLog("apex: line-worth t=" + ai.teamId + s);
	}
	if (ai.GetTunable("apex_super_want", TUNE_SUPER_WANT) <= 0.f)
		return w;
	const float budget = SuperBudget();
	if (budget <= 0.f)
		{ GantryWhyLog(unit, "no-budget", 0.f, w); return w; }
	const int uid = int(unit.circuitDef.id);
	const int ospS = OspAskSlot(unit);   // apex-patch (local) 221: the outpost a tech 2 outpost hand crews, else -1 (every home and tech 1 hand)
	const array<int>@ builds = Catalog::BuildsOf(uid);
	const AIFloat3 here = unit.GetPos(ai.frame);
	const float speed = Catalog::gSpeed[uid];
	const float share = ai.GetTunable("apex_super_share", TUNE_SUPER_SHARE);
	gGantryWhy = "not-offered";
	gGantryV = 0.f;
	const float power = EcoPowerM();
	// NO GANTRY BEFORE THE MILITARY IT FEEDS (apexearth 2026-09-13: "We need
	// to make sure we do not make a gantry until we intend to make military
	// -- nothing non military comes out of there"). The rear specialist's
	// army target is zero while it grows, so its gantry's is too.
	const bool noLines = EcoRoleGrowing();
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		const int sc = SuperClassOf(d);
		if (sc < 0)
			continue;
		// apex-patch (local) 221: an outpost hand takes only a gantry, anti-nuke or silo, and only what its outpost's gate lets through
		if (ospS >= 0) {
			if (OspKindOf(sc) < 0)
				continue;
			const string ospWhy = OspGate(ospS, sc);
			if (ospWhy != "")
				{ OspLog(ospS, OspKindOf(sc), OSP_EV_SKIP, ospWhy); continue; }
		}
		// apex-patch (local) 203: our own orphan frame of this def is taken up where it stands, whatever the site rules say of a new one
		const bool bgOrph = (sc == SC_LRPC) && BgOn() && (gRgnOrphDef > 0) && (d == gRgnOrphDef) && RgnMine() && RgnDueDef(d);   // apex-patch (local) 266: a due-kind frame (IsSuperGun with the switch off)
		// apex-patch (local) 140: the team builds its first gantry first (teamgant.as GantFirstHold)
		if (GantFirstHold() && ((sc == SC_LRPC) || (sc == SC_SILO) || ((sc == SC_ANTINUKE) && !AntiThreatKnown(sc))
				|| ((sc != SC_GANTRY) && GfhAdvPlant(d) && (GfhOwnAdv() >= 1))))
			{ GfhNoteHeld(SuperName(sc) + ":" + Catalog::Def(d).GetName()); continue; }
		if ((sc != SC_GANTRY) && GfhAdvPlant(d) && (GfhOwnAdv() >= 1) && AdvPlantHold())   // 177
			{ GfhNoteHeld(SuperName(sc) + ":" + Catalog::Def(d).GetName()); continue; }
		// apex-patch (local) 178: super cannons go to the elected seat only, and it buys no plain one until it has ordered
		// apex-patch (local) 266: the elected seat takes only the due kind of cannon (with the switch off: no plain one, as before); another
		// seat takes no super one while 178 counts (RgnEvery() > 0), and a plain one on price as ever
		if ((sc == SC_LRPC) && RgnOn()
				&& (RgnMine() ? ((PlainDueOn() ? (LrPlain(d) || IsSuperGun(d)) : LrPlain(d)) && !RgnDueDef(d)) : ((RgnEvery() > 0) && IsSuperGun(d)) || (PlainDueOn() && (gRgnKind == RGK_SUPER) && LrPlain(d))))   // 266: while a super one is due, no plain one on price either
			continue;
		if ((sc == SC_GANTRY) && StrikeBuilding())
			continue;   // a tier-up waits for the strike (strike.as)
		// ...and no big gun or heavy turret either: they are the military
		// ("makes no military, focusing on economy"). The anti-nuke stays,
		// priced on the enemy's silos as before -- and the SILO comes in with
		// the seat's ramp (his "some nuclear missile launchers" from half the
		// target), scaled below.
		if (noLines && (sc != SC_ANTINUKE) && !((sc == SC_SILO) && (EcoRoleRamp() > 0.f))
				&& !((sc == SC_GANTRY) && EcoSeatT3()))
			{ GantryWhy(sc, "eco-role"); continue; }
		if (Catalog::gFloater[d] || Catalog::gSub[d])
			{ GantryWhy(sc, "floater"); continue; }
		if ((sc == SC_GANTRY) && OwnT3WetBlocked(d, builds))   // apex-patch (local) 150: a land seat prices the land gantry
			{ GantryWhy(sc, "wet-gantry"); continue; }
		// AFFORDABILITY IS TWO ARRAY READS; the tests under it walk the live
		// register and the whole commitment ledger. Same test as the one
		// below, taken first for every class whose budget IS the plain one --
		// the gantry's team purse is computed further down and keeps its
		// place.
		if ((sc != SC_GANTRY) && (sc != SC_LRPC) && !AntiThreatKnown(sc) && (SuperBill(d) >= budget * PlanMul(sc)))
			{ GantryWhy(sc, "afford"); continue; }
		// apex-patch (local) 205: a second launcher may be ordered while one is live only when a strong turret group still needs one and this
		// builder has a legal site for it (and no duty or limit holds the seat's launchers back)
		if (Requests::LiveOfDef(Catalog::Def(d)) && !((sc == SC_TACTICAL) && TgpClass(d) && (TgpHoldWhy() == "") && TgpGroupWant(unit, d)))
			{ GantryWhy(sc, "live-request"); continue; }
		// apex-patch (local) 221: an outpost's anti-nuke is wanted by its own gate (OspGate), not by home's count against home's target
		if ((sc != SC_LRPC) && (sc != SC_TACTICAL) && (sc != SC_JUNO) && !((ospS >= 0) && (sc == SC_ANTINUKE))
				&& (SuperHave(sc) >= SuperTarget(sc)))
			{ GantryWhy(sc, "have>=target"); continue; }
		// HIS RULING, the same law as the plant and tech lanes: a super that
		// is a PRODUCTION LINE (gantry, advanced air plant) and already
		// stands manned gets nanos, not a twin -- this lane kept electing a
		// second armshltx into the door 155 times in one 44-minute game.
		// GUNS (nukes, annihilators, big berthas) are untouched: owning more
		// of those is legitimate scaling, and SuperTarget already governs it.
		if ((Catalog::gBuildsList[d].length() > 0)
			&& ((ComCountOf(d, CS_FINISHED)
				+ ComCountManned(d, CS_FRAMED | CS_ORDERED)) >= 1)
			&& (DupBpSubstMul(d) < 1.f)
			&& (ospS < 0)   // apex-patch (local) 221: an outpost hand's copy law is per outpost (OspGate: one gantry here)
			&& !CopyWaived(d))
			{ GantryWhy(sc, "copy-law"); continue; }
		const float bill = SuperBill(d);
		// ONE LINE, THE TEAM'S PURSE (apexearth 2026-08-28: "I saw a team
		// with 400m/s income and no gantry -- we can have a gantry at like
		// 100 m/s"). The copy law keeps the gantry one per side and ally
		// nanos man it, so its affordability reads the TEAM's income over
		// its own horizon -- the per-player budget needed ~155 m/s EACH,
		// which a 4v4 sharing 400 never reaches (measured same day: first
		// corgant election 27.8-28.6 min, gain 6-9.5, none ever finished).
		float teamInc = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
		float classBudget = budget;
		float hostMul = 1.f;
		if (sc == SC_GANTRY) {
			// No wait behind an advanced plant in flight (11-28: the gantry stood at v=0 from minute 23 to 29.4 on 350-570
			// m/s while two advanced labs went up, and was first ordered at 32.7 on 713). A lab is no substitute for
			// it; its bill against the team's income is the price.
			// its ground is still being cleared: the hands that would die on no-site reclaim it
			if ((ospS < 0) && PlotClearing(d))   // apex-patch (local) 221: home's plot is not an outpost's
				{ GantryWhy(sc, "plot"); continue; }
			{
				AIFloat3 agAt;
				int agDef = -1;
				float agDone = 0.f;
				if ((SuperHave(SC_GANTRY) == 0) && !MetalWasting() && !OwnT3Eligible()   // apex-patch (local) 150: its own, not the ally's
					&& (AllyGantryFor(unit, agAt, agDef, agDone) >= 0))
				{
					AdvDeferLog("gantry(ally's)");
					{ GantryWhy(sc, "ally-gantry"); continue; }
				}
			}
			// Below the host anchor the gain scales by (own/anchor)^2, as the
			// tunable says: a hard skip left most of an 8v8 at 60-130 m/s
			// with no gantry at 38 minutes (apexearth 2026-09-27).
			// OUR OWN PURSE, not the team's: since every player keeps a gantry
			// (09-27) each pays for its own, and the team sum licensed one at
			// 50 m/s in an 8v8 (his 2026-09-28: "some of them started a gantry
			// at like 50 metal income. It's just not enough").
			// ...EXCEPT THE TEAM'S FIRST GANTRY'S HOST (his 10-31, teamgant.as): the others send what it is short
			float purse = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
			if (TeamGantIsHost() && (SuperHave(SC_GANTRY) == 0))
				purse += TgPayersInc();
			{
				const float anchor = ai.GetTunable("apex_gantry_host_inc", TUNE_GANTRY_HOST_INC);
				if ((anchor > 0.f) && (purse < anchor))
					hostMul = (purse * purse) / (anchor * anchor);
			}
			teamInc = purse;
			const float gsec = ai.GetTunable("apex_gantry_afford_s",
					TUNE_GANTRY_AFFORD_S);
			classBudget = teamInc * ((gsec > 1.f) ? gsec : 100.f) * PlanMul(sc);
		}
		// A SEEN SILO OR A LANDED WARHEAD: the anti covers every clustered ally, so the team's purse affords it (his
		// 11-12 game: five seats started on top of each other, warheads landed at 16.6 and 20.3 min, the first anti
		// was ordered at 21.7; no single seat's minute of income covered the bill). Allies help raise it (ally-key).
		if (AntiThreatKnown(sc)) {
			const float asec = ai.GetTunable("apex_super_afford_s", TUNE_SUPER_AFFORD_S);
			classBudget = (teamInc + TgPayersInc()) * ((asec > 1.f) ? asec : 60.f);
		}
		// A cannon's price is its time to afford (ValueOf), not this cut; so is an anti against nukes we know of (its gain is
		// the loss it prevents).
		if ((sc == SC_GANTRY) && (bill >= classBudget) && OwnT3Eligible() && (OwnT3Afford(bill) || GtrBankPays(bill)))   // apex-patch (local) 150: the bank pays for it; 209: and on a retry, a half-full store does
			classBudget = bill * 1.5f;
		if ((sc != SC_LRPC) && !AntiThreatKnown(sc) && (bill >= classBudget))
			{ GantryWhy(sc, "afford"); continue; }   // cannot afford it; nothing else about it matters
		AIFloat3 at;
		int tgpMode = 0;       // apex-patch (local) 205: 1 a strong turret group's site, 2 the loss-driven site of 99r, 0 not a launcher's want
		float tgpGain = 0.f;   // ... and the group's value
		if (sc == SC_ANTINUKE) {
			// INSURANCE HAS AN INCOME FLOOR, and the queue-jump below is what
			// made it the first strategic build of every game: the anti-nuke is
			// the cheapest class here, so it clears the affordability test long
			// before a gantry or a silo and took every super-push. A SEEN enemy
			// silo overrides the bar -- being poor does not make the warhead
			// cheaper.
			if ((Brain::EnemyNukeSilos() <= 0) && (Brain::NukeSalvoMax() <= 0)) {
				TrackIncome();
				const float incNow = (gIncEma > 0.f)
						? gIncEma : Eco::MInc();
				if (incNow < Policy::AntinukeIncome())
					continue;
			}
			if (ospS >= 0)
				at = OpoPos(ospS);   // apex-patch (local) 221: an outpost's anti-nuke is placed at the outpost (OgrExecute's ring search)
			else if (!AntiNukeSite(unit, at))
				continue;
		} else if (sc == SC_TACTICAL) {
			if (TgpClass(d)) {   // apex-patch (local) 205: a strong group's site, else the loss-driven one
				const string tgpHold = TgpHoldWhy();   // a duty that comes first, or a launcher rising already
				if (tgpHold != "")
					{ GantryWhy(sc, "tgp-" + tgpHold); continue; }
				tgpMode = TgpSiteFor(unit, d, at, tgpGain);
				if (tgpMode == 0)
					{ GantryWhy(sc, "no-site:" + gSiegeSiteWhy); continue; }
			} else if (!SiegeSite(unit, d, at))
				{ GantryWhy(sc, "no-site:" + gSiegeSiteWhy); continue; }
		} else if (ospS >= 0) {
			at = OpoPos(ospS);   // apex-patch (local) 221: an outpost's gantry or silo: the centre, priced there; OgrExecute finds the site
		} else {
			if (LrPlain(d) && (ai.frame < gLbRestUntil))
				{ GantryWhy(sc, "lrpc-rest"); continue; }   // review 99v: a banned site was the answer just now
			if ((sc == SC_LRPC) && BgOn() && !bgOrph && (ai.frame < gBgRestTo[uint(d)]))
				{ GantryWhy(sc, "bg-rest"); continue; }   // apex-patch (local) 203: this def had no site a moment ago; it looks again after 60 s
			const double _tSs = Perf::T0();
			const int sKey = -(d * 16 + sc + 1);
			if (!SiteCacheOn() || !SiteCacheGet(sKey, at, ((sc == SC_LRPC) || (sc == SC_HEAVY)) ? MemoTtl() : -1)
					|| ((sc == SC_LRPC) && LrBanned(d, at))) {   // 99v
				at = SuperSite(unit, sc, Catalog::Def(d));
				if ((sc == SC_LRPC) && !OnMap(at) && !BgOn() && LbhHeldFor(d))   // apex-patch (local) 223: no point behind a turret is no site; 233: a reach-walk site is not held
					{ GantryWhy(sc, "lr-behind-none"); continue; }
				if ((sc == SC_LRPC) && BgOn() && !OnMap(at)) {   // apex-patch (local) 203: no point in reach of a base
					if (!bgOrph) {
						BgRestDef(d);
						{ GantryWhy(sc, "bg-nobase"); continue; }
					}
					at = gRgnOrphPos;   // the orphan frame stands where it stands (it is priced there below)
				} else if (SiteCacheOn())
					SiteCachePut(sKey, at);
			}
			Perf::Add("super.site", _tSs);
			// The cannon moves up only when its home site cannot reach the
			// turrets our army dies to.
			AIFloat3 foe, siege;
			float foeR = 0.f, foeM = 0.f;
			if ((sc == SC_LRPC) && !IsSuperGun(d) && !LbhHeldFor(d) && Military::TurretTarget(foe, foeR, foeM)   // 99r; 223: the first five stay behind the turret
					&& (at.distance2D(foe) > Catalog::gMaxRange[d])
					&& SiegeSite(unit, d, siege))
				at = HighGroundNear(Catalog::Def(d), siege, 600.f);
		}
		const double _tSp = Perf::T0();
		if ((tgpMode != 1) && (ospS < 0))   // apex-patch (local) 205: a group's site was found legal and tested for this builder already; 221: an outpost's is OgrExecute's
			at = ProbedSite(Catalog::Def(d), Catalog::Def(int(unit.circuitDef.id)), at);
		Perf::Add("super.probe", _tSp);
		if ((sc == SC_GANTRY) && (ospS < 0))   // apex-patch (local) 142: no further toward the enemy than the builder's own base
			at = GgcGantSite(unit, Catalog::Def(d), at);
		if (!OnMap(at))
			{ GantryWhy(sc, "offmap"); continue; }
		if (tgpMode == 2) {
			// apex-patch (local) 205: D4, the loss-driven site keeps the rules of a group's: outside every known group's reach, not banned,
			// safe for the builder and reached by it
			const string tgpWhy = TgpSiteWhy(unit, d, at);
			TgpSiteLog(d, at, tgpWhy);
			if (tgpWhy != "")
				{ GantryWhy(sc, "tgp-" + tgpWhy); continue; }
		}
		if ((sc == SC_LRPC) && BgOn() && !bgOrph) {
			// apex-patch (local) 203: D1, the final site of either cannon kind must be inside the forward limit and not banned. A plain
			// cannon whose moved site fails tries the home site once. The builder's own tests (safe, reach) are decide.as's, per builder:
			// this want is memoed for every builder of the def.
			string bgWhy = BgSiteWhy(null, d, at);
			if ((bgWhy != "") && LrPlain(d) && !LbhHeldFor(d)) {   // apex-patch (local) 223: the first five do not fall back to the home site
				const AIFloat3 bgHome = ProbedSite(Catalog::Def(d), Catalog::Def(uid), SuperSite(unit, SC_HEAVY));
				if (BgSiteWhy(null, d, bgHome) == "") {
					at = bgHome;
					bgWhy = "";
				}
			}
			BgSiteLog(d, at, bgWhy);
			if (bgWhy != "") {
				BgRestDef(d);
				{ GantryWhy(sc, "bg-" + bgWhy); continue; }
			}
		}
		if ((sc == SC_LRPC) && !bgOrph && LrBanned(d, at)) {   // review 99v: the probe can land back on a banned site
			gLbRestUntil = ai.frame + 30 * SECOND;
			{ GantryWhy(sc, "lrpc-banned"); continue; }
		}
		// AFFORDABILITY IS THE GAIN. What is left of the budget once the bill
		// is paid, as a share of it, times the slice of economic power this
		// market may speak for -- so the same structure is worth nothing at the
		// income that can barely pay for it and nearly the full slice at the
		// income that shrugs it off.
		const float afford = (classBudget - bill) / classBudget;
		float gain = power * share * afford;
		float lrpcInM = 0.f;
		if (sc == SC_LRPC)
			gain = LrpcGain(d, at, lrpcInM);
		else if (sc == SC_TACTICAL) {
			gain = TacticalGain(d);
			if ((tgpMode == 1) && (tgpGain > gain))   // apex-patch (local) 205: D5, a strong group is worth its metal over 300 s
				gain = tgpGain;
		} else if (sc == SC_JUNO)
			gain = JunoGain();
		else if (sc == SC_SILO)
			gain = ((gain > 0.f) ? gain : 0.f)
					+ SiloGain(power * share);
		// THEIR NUKES, SEEN OR LANDED (his 12-10, counters in reverse): the anti is worth the loss it prevents, the
		// metal it covers that nothing else does times the missiles a second their silos field. Unseen, the
		// insurance price above stands.
		else if ((sc == SC_ANTINUKE) && AntiThreatKnown(sc)) {
			Brain::NukeSalvoMax();
			gAntiPrevM = AntiPreventsM(at);
			gain = gAntiPrevM * Brain::gNpFoeRate;
		}
		gain *= PlanMul(sc);
		// the seat's war comes in with its ramp -- but not the team's T3 it builds (EcoSeatT3): at the ramp's square
		// the gantry lost to the seat's T2 air plant every election (37 vs 44) and none was built in 3 games
		if (noLines && !((sc == SC_GANTRY) && EcoSeatT3()))
			gain *= EcoRoleRamp();
		// THE GANTRY IS A PRODUCTION LINE, NOT A GUN. Affordability alone
		// rewards being CHEAP -- (budget-bill)/budget is near zero for the
		// most expensive structure in the game -- so it lost every election
		// to the light classes on this list. Its return is a line's return:
		// the metal we are wasting plus the army gap only its products fill,
		// still ramped by how comfortably we can pay for it.
		if (sc == SC_GANTRY) {
			const float fillS = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
			// TEAM GAP for the one team-scoped want: the ally-share division
			// that fixed the 4v4 economy reads each player its slice of the
			// census, but ONE shared line answers the census whole -- full
			// enemy army at match ratio against the team's whole standing.
			float gapF = Military::EnemyArmyCost() * ai.GetTunable("apex_match_ratio", TUNE_MATCH_RATIO)
					- Military::TeamArmyCost();
			if (gapF < 0.f)
				gapF = 0.f;
			const float gapStream = gapF / ((fillS > 1.f) ? fillS : 60.f);
			// A gantry is a line (the unspent metal a lab copy is priced on, SpareMetalRate, plus the army gap) at its
			// units' worth over the best line the team already runs, plus that difference on every metal the army
			// spends (his 12-09). With a gantry standing, ours or an ally's, the difference is nil and only the line
			// is left: a second gantry is throughput.
			AIFloat3 fgAt;
			int fgDef = -1;
			float fgDone = 0.f;
			if (AllyGantryFor(unit, fgAt, fgDef, fgDone) < 0)
				fgDef = -1;
			const float lift = GantryLift(d, fgDef);
			const float lineM = SpareMetalRate() + gapStream;
			gGantUnlock = (lift > 1.f) ? ArmySpendFlow() * (lift - 1.f) : 0.f;
			gain = lineM * lift + gGantUnlock;
			// CAPABILITY INSURANCE (apexearth: "If the enemy comes at us
			// with a Behemoth and we do not have one we are in big
			// trouble"): the answer to enemy T3 has to exist BEFORE one is
			// seen -- a gantry plus its first heavy is minutes of build
			// time nothing can compress once the Behemoth is already on the
			// lawn. Worth a share of the team income that could field T3,
			// even with no gap and no waste on the books.
			// Insurance keyed to the HOST's own structural income, not the
			// team's: 0.5x a team of eight read 150+ gain at minute five and
			// out-bid everything the moment the host gate opened ("making it
			// at 80m/s - it is too early now"). The team purse still decides
			// affordability above; the host's economy sizes the urgency.
			const float insure = ((gIncEma > 0.f)
						? gIncEma : Eco::MInc())
					* ai.GetTunable("apex_gantry_insure", TUNE_GANTRY_INSURE)
					* afford;
			if (insure > gain)
				gain = insure;
			gain *= hostMul;
		}
		// DEFENCE BEFORE THE BIG GUN (apexearth 2026-08-28: "We consistently
		// make Basilisk before T3 or even T2 defense - we need better
		// defense esp when we're losing"). An offensive super is a luxury a
		// covered base earns: its gain scales with the fill of the standing
		// defence target, which sinks exactly when we are losing (towers
		// dying faster than they are replaced). A discount, never a gate --
		// at zero standing defence the gun keeps the floor share -- and the
		// antinuke (insurance) and gantry (production) are untouched.
		// ...except a cannon that already reaches their buildings (apexearth
		// 2026-09-30, Glacier Pass: "if we were to make an LRPC cannon, we would
		// just be able to hit their base... we should be making a whole ton").
		// Its count is what stands in reach, inside LrpcGain.
		if ((sc == SC_SILO) || ((sc == SC_LRPC) && (lrpcInM <= 0.f))) {
			const float dt = DefenceTarget();
			float fill = 1.f;
			if (dt > 1.f) {
				fill = DefenceValue() / dt;
				if (fill > 1.f)
					fill = 1.f;
			}
			const float dfloor = ai.GetTunable("apex_offense_def_floor",
					TUNE_OFFENSE_DEF_FLOOR);
			gain *= dfloor + (1.f - dfloor) * fill;
		}
		// A GUN IS WORTH WHAT IT CAN REACH (apexearth: "I would rather it be
		// a nuke silo"). Affordability alone made the cheaper class the first
		// strategic build; a warhead reaches their base wherever it is, a gun
		// only what stands inside its range. Same discount shape as the
		// defence fill above, never a gate.
		// REMEMBERED STRUCTURE METAL, not ai.GetEnemyCostAt: that one is a
		// count of enemies visible right now, which at a gun site behind our
		// own line is zero all game (inReach=0.00 in every reading).
		if (sc == SC_LRPC)
			gLrpcInReach = lrpcInM;   // what it can reach is already inside LrpcGain
		if ((sc == SC_GANTRY) && !EcoQuiet())
			gain *= RushMul(Catalog::gCostM[d]);
		const bool rgnD = (sc == SC_LRPC) && RgnMine() && RgnDueDef(d);   // 178: the count decides, not the gain   // apex-patch (local) 266: of the due kind
		if (rgnD && (gain < 1.f))
			gain = 1.f;
		if (rgnD && (gRgnOrphDef > 0)) {   // our abandoned frame first: the same def at its place takes it up
			if (d != gRgnOrphDef)
				continue;
			at = gRgnOrphPos;
		}
		if (gain <= 0.f)
			{ GantryWhy(sc, "gain<=0"); continue; }
		const float walkSec = (speed > 1.f) ? (here.distance2D(at) / speed) : 60.f;
		Want c;
		ValueOf(d, gain, walkSec, Catalog::gBuildPower[uid], c);
		if ((sc == SC_GANTRY) && (ospS < 0))
			{ NotePlantAsk(d, gain, c.value); gGantryWhy = "priced"; gGantryV = c.value; }
		if (ospS >= 0)   // apex-patch (local) 221
			OspLog(ospS, OspKindOf(sc), OSP_EV_WANT, "ok");
		if (((sc == SC_TACTICAL) || (sc == SC_JUNO)) && (ai.frame >= gNextSiegeLog[sc - SC_TACTICAL])) {
			gNextSiegeLog[sc - SC_TACTICAL] = ai.frame + 30 * SECOND;
			AiLog("apex: siege t=" + ai.teamId + " " + Catalog::Def(d).GetName()
				+ " have=" + SuperHave(sc) + " staticLoss=" + formatFloat(Military::StaticLossRate(), "", 0, 2)
				+ " foeIntelM=" + int(gFoeIntelM)
				+ " target=" + int(Military::gTurretPos.x) + "," + int(Military::gTurretPos.z)
				+ " targetM=" + int(Military::gTurretM) + " targetR=" + int(Military::gTurretReach)
				+ " at=" + int(at.x) + "," + int(at.z)
				+ " tgp=" + tgpMode + " tgpGain=" + formatFloat(tgpGain, "", 0, 2) + " rising=" + gTgpRiseOwn + "/" + gTgpRiseTeam
				+ " gain=" + formatFloat(gain, "", 0, 2)
				+ " v=" + formatFloat(c.value * 1000.f, "", 0, 2));
		}
		if ((sc == SC_LRPC) && (ai.frame >= gNextLrpcLog)) {
			gNextLrpcLog = ai.frame + 30 * SECOND;
			AiLog("apex: lrpc t=" + ai.teamId + " " + Catalog::Def(d).GetName()
				+ " bill=" + int(bill) + " budget=" + int(budget)
				+ " have=" + SuperHave(sc) + " mPerHp=" + formatFloat(StructMetalPerHp(), "", 0, 3)
				+ " defFill=" + formatFloat((DefenceTarget() > 1.f)
					? (DefenceValue() / DefenceTarget()) : 1.f, "", 0, 2)
				+ " inReachM=" + int(gLrpcInReach)
				+ " at=" + int(at.x) + "," + int(at.z)
				+ " gain=" + formatFloat(gain, "", 0, 2)
				+ " m=" + int(c.mCost) + " t=" + int(c.tCost)
				+ " tWalk=" + int(gPrLastWalkC) + " tBuild=" + int(gPrLastBuildC) + " tLate=" + int(gPrLastLateC)
				+ " tLock=" + int(gPrLastLockC) + " disp=" + int(gPrLastDisp) + "(stream" + formatFloat(gPrLastDispS, "", 0, 0) + " hold" + formatFloat(gPrLastDispH, "", 0, 0) + " dur" + formatFloat(gPrLastDur, "", 0, 0) + " share" + formatFloat(gPrLastShare, "", 0, 2) + " free" + formatFloat(FreeMetalFlow(), "", 0, 1) + ")" + " risk=" + int(gPrLastRisk)
				+ " flow=" + int(gPrLastFlow) + " inc=" + int(Eco::MInc())
				+ " v=" + formatFloat(c.value * 1000.f, "", 0, 2)
				+ " best=" + ((w.def is null) ? "none" : (SuperName(w.spotId) + ":" + w.def.GetName()))
				+ " bestV=" + formatFloat(w.value * 1000.f, "", 0, 2));
		}
		if (rgnD && ((wGun.def is null) || (c.value > wGun.value))) {   // 178
			wGun = c;
			wGun.kind = WK_SUPER;
			@wGun.def = Catalog::Def(d);
			wGun.pos = at;
			wGun.spotId = sc;
		}
		if ((sc == SC_GANTRY) && ((wGant.def is null) || (c.value > wGant.value))) {   // 177
			wGant = c;
			wGant.kind = WK_SUPER;
			@wGant.def = Catalog::Def(d);
			wGant.pos = at;
			wGant.spotId = sc;
		}
		// A candidate the push refuses may not hide one it would take: a
		// second anti-nuke outranked the gantry for nine minutes, the push
		// skipped it, the draw never picked it, and nothing was built.
		Want@ slot = wIns;
		if (SuperPushable(Catalog::Def(d)))
			@slot = w;
		if (c.value > slot.value) {
			slot = c;
			slot.kind = WK_SUPER;
			@slot.def = Catalog::Def(d);
			slot.pos = at;
			slot.spotId = sc;
		}
	}
	// THE AIR MANDATE HAS NO OTHER BUYER. Air::IntelPlantToBuild carries
	// apexearth's whole ruling -- one basic plant past the mandatory income,
	// advanced plants scaling one per apex_adv_air_income, army-fed gate --
	// and the Brain overhaul left it with ZERO consumers: a watched 8v8 had a
	// player at 2,168 metal/s with two T1 air labs and no advanced plant.
	// Priced here as what it is, a strategic line the economy can carry, on
	// the same affordability shape as the rest of this market.
	{
		CCircuitDef@ ap = StrikeBuilding() ? null : Air::IntelPlantToBuild();
		if ((ap !is null) && DuelAirTechHeld(int(ap.id)))
			@ap = null;
		if ((ap !is null) && AdvPlantHold() && GfhAdvPlant(int(ap.id)) && (GfhOwnAdv() >= 1)) {   // 140
			GfhNoteHeld("airplant:" + ap.GetName());
			@ap = null;
		}
		if ((ap !is null) && unit.circuitDef.CanBuild(ap)
			&& !Requests::LiveOfDef(ap) && (!PlantCopyRefusable(int(ap.id)) || (OgrAskSlot(unit) >= 0)))   // apex-patch (local) 218: an outpost's own air plant is limited per base (OgrPlantOk)
		{
			const float bill = SuperBill(int(ap.id));
			if (bill < budget) {
				const AIFloat3 at3 = ProbedSite(ap,
						Catalog::Def(int(unit.circuitDef.id)),
						SuperSite(unit, SC_AIRPLANT, ap));
				if (OnMap(at3)) {
					const float afford = (budget - bill) / budget;
					const float gain = power * share * afford
							* PlanMul(SC_AIRPLANT) * AirLineGroundMul(int(ap.id));
					if (gain > 0.f) {
						const float wSec3 = (speed > 1.f)
								? (here.distance2D(at3) / speed) : 60.f;
						Want c3;
						ValueOf(int(ap.id), gain, wSec3,
								Catalog::gBuildPower[uid], c3);
						if (c3.value > w.value) {
							w = c3;
							w.kind = WK_SUPER;
							@w.def = ap;
							w.pos = at3;
							w.spotId = SC_AIRPLANT;
						}
					}
				}
			}
		}
	}
	// apex-patch (local): THE SPEND MANDATE (see SpendMandateLive). One copy of the best land factory, halfway
	// between home and the army front, priced at the metal it stops wasting; one factory in flight at a time.
	if (SpendMandateLive()) {
		int smD = SpendPlantDef();
		bool smAlt = false;
		// apex-patch (local) 169: the best plant this builder cannot build is not the best it can; take the best it can
		if ((smD >= 0) && !unit.circuitDef.CanBuild(Catalog::Def(smD)) && (ai.GetTunable("apex_spend_any_plant", TUNE_SPEND_ANY_PLANT) > 0.f)) {
			smD = SpendPlantDefFor(int(unit.circuitDef.id));
			smAlt = true;
		}
		// apex-patch (local) 190: bot labs or vehicle plants held but not both: the missing class first
		const int smMixD = (smD >= 0) ? SpendMixDefFor(smD, uid) : -1;
		if (smMixD >= 0) {
			smD = smMixD;
			smAlt = false;   // the first of its class is no copy: it needs no waiver
		}
		// apex-patch (local) 182: the mandate also offers an air plant (none held, past 10 min) and, with a gantry standing, one more gantry
		const bool smFwdOn = FwdOn();
		if (smFwdOn) {
			const int smAirD = FwdAirOwed() ? FwdAirDefFor(uid) : -1;
			const int smGantD = (FwdGantFinished() && !AdvPlantHold() && (SuperHave(SC_GANTRY) < SuperTarget(SC_GANTRY))) ? FwdGantDefFor(uid) : -1;
			if (smAirD >= 0) {
				smD = smAirD;
				smAlt = true;   // its copy is waived for 30 s once chosen (169)
			} else if (smGantD >= 0) {
				smD = smGantD;
				smAlt = true;
			}
		}
		// apex-patch (local) 248: while rung 2 is open the pick is: today's gap-filling picks (182's owed air plant, 190's missing lab class) > a copy of the busiest T2 plant > a second gantry once every gantry has its nanos > the rest of today's pick. Outpost hands keep today's pick.
		const bool sprOn = RungOpen(2);
		string sprPick = "";
		// apex-patch (local) 248 fix: while rung 2 is open the mandate never offers a plant below tier 2 (the T1 plant flood seen in two headless games); an owed missing class counts only if its def is T2+, and the fallback pick below holds with why=t1 when it is T1. This guard is local to rung 2: 169's fallback and want_plant.as are unchanged.
		bool sprT1 = false;
		if (sprOn && (ospS < 0)) {
			const bool sprAirOwed = smFwdOn && FwdAirOwed() && (FwdAirDefFor(uid) >= 0) && (PlantTier(FwdAirDefFor(uid)) >= 2);
			const bool sprMixOwed = (smMixD >= 0) && (PlantTier(smMixD) >= 2);
			const bool sprOwed = sprAirOwed || sprMixOwed;
			const int sprCopyD = sprOwed ? -1 : SprBusiestT2Def(unit);
			const int sprGantD = (!sprOwed && smFwdOn && FwdGantFinished() && !AdvPlantHold() && (SuperHave(SC_GANTRY) < SuperTarget(SC_GANTRY)) && SprGantryNanoed())
					? FwdGantDefFor(uid) : -1;
			if (sprOwed) {
				if (!sprAirOwed) {   // the missing lab class beats the copy and the gantry (182's gantry offer may have overwritten it)
					smD = smMixD;
					smAlt = false;   // the first of its class is no copy: it needs no waiver
				}
				sprPick = "owed";
			}
			else if (sprCopyD >= 0) {
				smD = sprCopyD;
				smAlt = true;   // the copy is waived for 30 s once chosen (169)
				sprPick = "copy";
			} else if (sprGantD >= 0) {
				smD = sprGantD;
				smAlt = true;
				sprPick = "gantry";
			} else if ((smD >= 0) && (PlantTier(smD) < 2)) {   // today's pick is a T1 plant: hold
				smD = -1;
				sprT1 = true;
				sprPick = "t1";
			} else
				sprPick = "today";
		}
		// apex-patch (local) 221: an outpost hand takes only the mandate's extra gantry, and only where its outpost holds none
		if ((ospS >= 0) && ((smD < 0) || !IsGantryDef(smD) || (sprOn && (PlantTier(smD) < 2)) || (OspGate(ospS, SC_GANTRY) != "")))
			smD = -1;
		CCircuitDef@ smDef = (smD >= 0) ? Catalog::Def(smD) : null;
		string smWhy = "ok";
		AIFloat3 smAt(-1.f, 0.f, -1.f);
		float smFwdFrac = -1.f;   // apex-patch (local) 182: the share of the way to the front taken, -1 the base
		int smFwdTur = 0;
		bool smFrontOk = false;
		if (sprT1)
			smWhy = "t1";   // apex-patch (local) 248 fix
		else if (smDef is null)
			smWhy = "nodef";
		else if (!unit.circuitDef.CanBuild(smDef))
			smWhy = "cantbuild";
		else if (AdvPlantHold() && GfhAdvPlant(smD) && (GfhOwnAdv() >= 1))   // 140
			smWhy = "gantfirst";
		// ACCEPTED: an order with no hand on it counts as in flight until 182's own stuck rule frees it (SprPlantsInFlight keeps AnyPlantInFlight's filters), so one stuck order halves rung 2 for its life: at most one extra plant delayed
		else if (sprOn ? (SprPlantsInFlight(SprInflightCap()) >= SprInflightCap()) : AnyPlantInFlight())   // apex-patch (local) 248: rung 2 allows apex_spill_plants_inflight in flight
			smWhy = "inflight";
		else if (Requests::LiveOfDef(smDef))
			smWhy = "live";
		else if (smFwdOn && (ai.frame < gFwdRestUntil))
			smWhy = "rest";   // apex-patch (local) 182: a failed site rests the plan 30 s
		else if (smFwdOn && !sprOn && !MarginalLineFed())   // apex-patch (local) 248: rung 2 skips the income test, the bank is full
			smWhy = "income";   // never more plants than income supports
		else if (!Builder::gHomeSet)
			smWhy = "nosite";
		else {
			AIFloat3 smFront;
			smFrontOk = (Builder::ArmyFront(smFront) >= 0.f) && OnMap(smFront);
			AIFloat3 smMid = Builder::gHomePos;
			// ACCEPTED: the midpoint may be contested when the army is deep in enemy land (user chose halfway).
			if (smFrontOk) {
				smMid.x = 0.5f * (Builder::gHomePos.x + smFront.x);
				smMid.z = 0.5f * (Builder::gHomePos.z + smFront.z);
			}
			if (ospS >= 0) {   // apex-patch (local) 221: an outpost's gantry is priced at its centre
				smMid = OpoPos(ospS);
				smAt = smMid;
			} else if (!smFwdOn)
				smAt = ProbedSite(smDef, Catalog::Def(uid), smMid);
			else if (AirPlant(smD)) {   // apex-patch (local) 182: an air plant stands in the base
				smMid = SuperSite(unit, SC_AIRPLANT, smDef);
				smAt = ProbedSite(smDef, Catalog::Def(uid), smMid);
			} else {
				float smF = 0.f;
				int smT = 0;
				const AIFloat3 smFs = FwdPlantSite(unit, smD, smF, smT);
				if (smF > 0.f) {
					smMid = smFs;
					smAt = smFs;
					smFwdFrac = smF;
					smFwdTur = smT;
				} else {   // no place counts: the base, as today
					smMid = InteriorSite(Builder::gHomePos, Catalog::Def(uid));
					smAt = ProbedSite(smDef, Catalog::Def(uid), smMid);
				}
			}
			const float smGain = OverflowM();
			// The probe never fails outright: past 600 elmos it falls back to rings round the base anchor, which is
			// not forward, so a site that far from the midpoint counts as none.
			if (!OnMap(smAt) || (smAt.distance2D(smMid) > 600.f))
				{ smWhy = "nosite"; if (smFwdOn) gFwdRestUntil = ai.frame + 30 * SECOND;
				if ((smMixD >= 0) && (smD == smMixD)) gSpendMixRestUntil = ai.frame + SPEND_MIX_REST_S * SECOND; }   // 190
			else if (smFwdOn && (speed > 1.f) && (here.distance2D(smAt) / speed > 60.f))
				smWhy = "far";   // apex-patch (local) 182: left for a builder that reaches the site within 60 s
			else if (smGain <= 0.f)
				smWhy = "nogain";
			else {
				const float smWalk = (speed > 1.f) ? (here.distance2D(smAt) / speed) : 60.f;
				Want smC;
				ValueOf(smD, smGain, smWalk, Catalog::gBuildPower[uid], smC);
				if (!((w.def !is null) && (w.spotId == SC_ANTINUKE) && AntiThreatKnown(SC_ANTINUKE)) && (smFwdOn || (smC.value > w.value))) {   // fix 182: a chosen anti-nuke against a known threat stays   // apex-patch (local) 182: the mandate's plant is taken, not priced against the rest
					w = smC;
					w.kind = WK_SUPER;
					@w.def = smDef;
					w.pos = smAt;
					w.spotId = SC_SPEND;
					gSpendMixDef = (smD == smMixD) ? smD : -1;   // apex-patch (local) 190
					if (smAlt) {   // apex-patch (local) 169: the waiver of the alternative plant starts only when its want is chosen
						gSpendAltDef = smD;
						gSpendAltAt = ai.frame;
					}
				}
			}
		}
		if (ai.frame >= gSmNextLog) {
			gSmNextLog = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: spend-mandate t=" + ai.teamId + " "
				+ ((smDef is null) ? "none" : smDef.GetName())
				+ " floatS=" + ((ai.frame - gSfFrom) / SECOND)
				+ " overflow=" + formatFloat(OverflowM(), "", 0, 1)
				+ " at=" + int(smAt.x) + "," + int(smAt.z)
				+ " front=" + (smFrontOk ? 1 : 0) + " mix=" + (((smMixD >= 0) && (smD == smMixD)) ? 1 : 0) + " why=" + smWhy
				+ (sprOn ? (" rung=2 pick=" + ((sprPick == "") ? "outpost" : sprPick) + " inflight=" + SprPlantsInFlight(SprInflightCap()) + "/" + SprInflightCap()) : ""));   // apex-patch (local) 248
				if (smFwdOn)
				AiLog(Factory::T() + "apex: fwd-plant t=" + ai.teamId + " def=" + ((smDef is null) ? "none" : smDef.GetName())
					+ " at=" + int(smAt.x) + "," + int(smAt.z) + " frac=" + ((smFwdFrac > 0.f) ? formatFloat(smFwdFrac, "", 0, 1) : "base")
					+ " turrets=" + smFwdTur + " have=" + Factory::gFactoryCount + " why=" + smWhy);
		}
	}
	// apex-patch (local) 140: a gantry is never pushable, so any pushable want hid it from the host's draw; while the
	// team holds for it the host offers the gantry, unless an anti-nuke against a known nuke threat is on offer
	if ((wIns.def !is null) && (wIns.spotId == SC_GANTRY) && TeamGantIsHost() && GantFirstHold()
		&& !((w.def !is null) && (w.spotId == SC_ANTINUKE) && AntiThreatKnown(SC_ANTINUKE)))
		w = wIns;
	const bool supAnti = (w.def !is null) && (w.spotId == SC_ANTINUKE) && AntiThreatKnown(SC_ANTINUKE);
	if ((wGun.def !is null) && !supAnti)   // apex-patch (local) 178
		w = wGun;
	// apex-patch (local) 177: our own gantry, when due, is offered before any other super but an anti-nuke against a known nuke
	if ((wGant.def !is null) && OwnGantWanted() && !supAnti)
		w = wGant;
	GantryWhyLog(unit, gGantryWhy, gGantryV, w);
	if ((w.def is null) && (wIns.def !is null))
		w = wIns;
	if ((w.def !is null) && (ai.frame >= gNextSuperLog)) {
		gNextSuperLog = ai.frame + 30 * SECOND;
		AiLog("apex: super t=" + ai.teamId + " " + SuperName(w.spotId)
			+ ":" + w.def.GetName()
			+ " bill=" + int(SuperBill(int(w.def.id)))
			+ " budget=" + int((w.spotId == SC_GANTRY)
				? (Military::TeamSum(Military::TV_MINC_NET,
						Eco::MInc())
					* ai.GetTunable("apex_gantry_afford_s", TUNE_GANTRY_AFFORD_S))
				: budget)
			+ " have=" + SuperHave(w.spotId) + "/" + SuperTarget(w.spotId)
			+ " at=" + int(w.pos.x) + "," + int(w.pos.z)
			+ " v=" + formatFloat(w.value * 1000.f, "", 0, 2)
			+ ((w.spotId == SC_ANTINUKE) ? (" prevM=" + int(gAntiPrevM) + " foeRate=" + formatFloat(Brain::gNpFoeRate * 60.f, "", 0, 2) + "/min") : ""));
	}
	return w;
}


//------------------------------------------------------------------------------
// apex-patch (local) 99q: MOBILE ANTI-NUKES (user 2026-12-10: "the t2 shipyard should build mobile ANs and have them
// follow the fleet, but they are also decent for energy scaling"; land: "~ 50% of them be concentrated behind the
// front, while the rest can be spread across the bots and ally bases"). Never built before: the anti-nuke want is
// structure-only and the factory price loop drops them as gap0 (no combat power). Owed: enemy silos + 1 once a silo
// is known; naval see MobAnOwedNavy (138).
//------------------------------------------------------------------------------
array<int> gMaDefs;
bool gMaDefsSet = false;
int gMaLogAt = 0;

const array<int>@ MobAnDefs()
{
	if (!gMaDefsSet) {
		gMaDefsSet = true;
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (Catalog::ValidId(d) && Catalog::gMobile[d] && Catalog::gAntiNuke[d] && !Catalog::gBuilder[d])
				gMaDefs.insertLast(d);
		}
	}
	return gMaDefs;
}

bool MobAnOn()
{
	return ai.GetTunable("apex_mobile_an", TUNE_MOBILE_AN) > 0.f;
}

// apex-patch (local) 106: THREE TRIGGERS, REMEMBERED (user 2026-12-11: "have it start building either when spotted,
// when received/defended against a nuke or when bots team starts building nukes"). An enemy silo seen (its peak
// count), an enemy nuke that landed on us or was intercepted, or a silo of ours or an ally's (finished or pending):
// any one holds for apex_mobile_an_mem seconds, and owes silos + 1 (at least 2), up to apex_mobile_an_max.
// ACCEPTED: a destroyed enemy silo still counts until the memory lapses; an ally's silo may count only once finished.
int gMaTrigAt = -1000000, gMaSiloN = 0, gMaSiloAt = -1000000, gMaOursAt = -1000000, gMaHitAt = -1000000;
int MobAnMemF()
{
	return int(ai.GetTunable("apex_mobile_an_mem", TUNE_MOBILE_AN_MEM) * float(SECOND));
}
void MobAnTrig()
{
	if (ai.frame - gMaTrigAt < 10 * SECOND)
		return;
	gMaTrigAt = ai.frame;
	const int maMem = MobAnMemF();
	const int maNow = Brain::EnemyNukeSilos();
	if (ai.frame - gMaSiloAt > maMem)
		gMaSiloN = 0;
	if (maNow > 0) {
		if (maNow > gMaSiloN)
			gMaSiloN = maNow;
		gMaSiloAt = ai.frame;
	}
	bool maOurs = false;
	for (uint maD = 1; (maD < gOwnCount.length()) && !maOurs; ++maD) {
		const int maDi = int(maD);
		if (SuperClassOf(maDi) != SC_SILO)
			continue;
		maOurs = (gOwnCount[maD] + Brain::PendAnyOf(maDi)) > 0;
	}
	if (!maOurs) {
		const array<float>@ maAl = ai.GetAllyStatics();
		if (maAl !is null) {
			for (uint k = 0; (k + 2 < maAl.length()) && !maOurs; k += 3) {
				const int maAd = int(maAl[k + 2]);
				maOurs = Catalog::ValidId(maAd) && (SuperClassOf(maAd) == SC_SILO);
			}
		}
	}
	if (maOurs)
		gMaOursAt = ai.frame;
	const uint maShots = Brain::gNpShotAt.length();   // review 106: our own copy, the nuke log is pruned sooner
	if ((maShots > 0) && (Brain::gNpShotAt[maShots - 1] > gMaHitAt))
		gMaHitAt = Brain::gNpShotAt[maShots - 1];
}
bool MobAnHitRecent()
{
	return ai.frame - gMaHitAt <= MobAnMemF();
}
string MobAnTrigNames()
{
	const int maMem = MobAnMemF();
	string maS = "";
	if ((gMaSiloN > 0) && (ai.frame - gMaSiloAt <= maMem))
		maS += "seen,";
	if ((maMem > 0) && MobAnHitRecent())
		maS += "hit,";
	if ((maMem > 0) && (ai.frame - gMaOursAt <= maMem))
		maS += AnThreatOnly() ? "ours(off)," : "ours,";   // apex-patch (local) 219: ours no longer owes one
	return (maS.length() > 0) ? maS.substr(0, maS.length() - 1) : "none";
}

int MobAnNukeShare()
{
	const int maMax = int(ai.GetTunable("apex_mobile_an_max", TUNE_MOBILE_AN_MAX));
	const int maMem = MobAnMemF();
	if (maMem <= 0) {
		const int maSilos = Brain::EnemyNukeSilos();
		if (maSilos <= 0)
			return 0;
		return (maSilos + 1 < maMax) ? (maSilos + 1) : maMax;
	}
	MobAnTrig();
	const bool maSeen = (gMaSiloN > 0) && (ai.frame - gMaSiloAt <= maMem);
	const bool maOursOn = !AnThreatOnly() && (ai.frame - gMaOursAt <= maMem);   // apex-patch (local) 219: ours alone owes none
	if (!maSeen && !MobAnHitRecent() && !maOursOn)
		return 0;
	const int maN = (maSeen ? gMaSiloN : 1) + 1;
	return (maN < maMax) ? maN : maMax;
}

int MobAnOwedLand()
{
	return MobAnOn() ? MobAnNukeShare() : 0;
}

// Our T2+ warships alive.
int MobAnT2Ships()
{
	int maN = 0;
	const array<int>@ maOwn = OwnedDefs();
	for (uint oi = 0; oi < maOwn.length(); ++oi) {
		const int maS = maOwn[oi];
		if ((gOwnCount[maS] > 0) && Catalog::gMobile[maS] && IsNavyDef(maS) && !Catalog::gBuilder[maS]
			&& !Catalog::gAntiNuke[maS] && (Catalog::gDps[maS] > 0.f) && (DefTier(maS) >= 2))
			maN += gOwnCount[maS];
	}
	return maN;
}

// apex-patch (local) 138: on a nuke threat, apex_mobile_an_navy_max for the fleet, then one per apex_mobile_an_navy_per_t2
// T2+ warships alive for our yards, those only while metal and energy are not short.
int MobAnOwedNavy()
{
	if (!MobAnOn() || (NavyValue() <= 0.f) || (MobAnNukeShare() <= 0))
		return 0;
	int maOwed = int(ai.GetTunable("apex_mobile_an_navy_max", TUNE_MOBILE_AN_NAVY_MAX));
	const float maPer = ai.GetTunable("apex_mobile_an_navy_per_t2", TUNE_MOBILE_AN_NAVY_PER_T2);
	if ((maPer >= 1.f) && !HardEStall() && !MetalShort(0.f))
		maOwed += int(float(MobAnT2Ships()) / maPer);
	return maOwed;
}

// Finished and queued, of one kind.
int MobAnHave(bool navy)
{
	int maH = 0;
	const array<int>@ maD = MobAnDefs();
	for (uint k = 0; k < maD.length(); ++k) {
		if (IsNavyDef(maD[k]) == navy)
			maH += ((uint(maD[k]) < gOwnCount.length()) ? gOwnCount[uint(maD[k])] : 0) + Brain::PendAnyOf(maD[k]);
	}
	return maH;
}

//------------------------------------------------------------------------------
// apex-patch (local) 186: THE TEAM KEEPS EVERY BOT SUPPLIED WITH MOBILE ANTI-NUKES (user 2026-12-20: "did mobile anti nukes
// get stopped being built?"). In the game of 11:06 t1, t5, t7 and t14 stood at 2 owed / 0 held for over 40 minutes while
// three plants that make them stood idle: AnPlantOwed gave up for good after 300 s. A bot with the plant now builds one more
// for a teammate in debt that has none and gives it at the plant; the own plant is asked for only when nobody can supply.
// Spec docs/superpowers/specs/2026-12-20-apex-anti-nuke-supply-design.md.
// Published every 10 s (an unset value reads as: not a supplier, no debt, no claim):
//   nspmk   the cheapest land mobile anti-nuke a finished plant of ours makes (def id, 0 none)
//   nspdebt the land debt: owed less owned and on order (0 for an economy seat and for 120 s after a loss)
//   nspfor  the team id (+1) of the bot a spare is being built for (0 none)
//   nspgto, nspgat  the bot (+1) we last gave one to, and the frame
//   nspfin  1 while our spare stands finished and is on offer
//   nsprecv how many mobile anti-nukes were given to us within apex_an_supply_cap_s
//------------------------------------------------------------------------------
int gNspSt = 0;          // the spare: 0 none, 1 ordered or being built, 2 finished and waiting, 3 given, not yet seen gone
int gNspFor = -1;        // the team id it is for (-1 none)
bool gNspSeen = false;   // it shows in MobAnHave (queued, being built or finished)
int gNspHave0 = 0;       // MobAnHave(false) when it was ordered
int gNspFin0 = 0;        // finished land mobile anti-nukes when it was ordered
int gNspOrdAt = -1;
int gNspDef = 0;         // the def ordered
int gNspMk = 0;          // the cheapest land mobile anti-nuke a finished plant of ours makes
int gNspTickAt = 0;
int gNspLostAt = -1000000;   // the last frame a finished land mobile anti-nuke of ours was lost
int gNspGiveId = -1;
int gNspGiveAt = -1000000;
int gNspGiftTo = -1;
int gNspSupplier = -1;   // a teammate able to supply us, nearest first (-1 none)
int gNspDebtRef = -1;    // since when our debt has not fallen (-1 no debt)
int gNspDebtPrev = 0;
int gNspSiteLogAt = 0;
int gNspLostLogAt = 0;
int gNspHoistLogAt = 0;
array<int> gNspGivenId;   // units given away: the loss hook must not count them (GiveUnits reports each as destroyed), and none is given twice
array<int> gNspGivenAt;
int gNspFinAt = -1;       // when the spare finished (or was offered from stock)
int gNspClaimAt = -1;     // when the present claim, with no order yet, began
int gNspHoldUntil = 0;    // no claim before this frame
int gNspGiftDebt = 0;     // the receiver's published debt when we gave
array<int> gNspBadId;     // receivers whose debt did not fall after a gift: not supplied for apex_an_supply_bad_s
array<int> gNspBadAt;
array<int> gNspRecvAt;    // when mobile anti-nukes were given to us

bool MobAnSupplyOn()
{
	return MobAnOn() && (ai.GetTunable("apex_an_supply", TUNE_AN_SUPPLY) > 0.f);
}

// Finished land mobile anti-nukes of ours.
int NspFinished()
{
	int nsN = 0;
	const array<int>@ nsD = MobAnDefs();
	for (uint k = 0; k < nsD.length(); ++k) {
		if (!IsNavyDef(nsD[k]) && (uint(nsD[k]) < gOwnCount.length()))
			nsN += gOwnCount[uint(nsD[k])];
	}
	return nsN;
}

// What the seat holds for itself: the spare under way counts for the teammate it is for. Equals MobAnHave(false) when no spare.
int MobAnHaveOwn()
{
	return MobAnHave(false) - ((MobAnSupplyOn() && (gNspSt >= 1) && gNspSeen) ? 1 : 0);
}

// The cheapest land mobile anti-nuke a finished plant of ours makes (0 none).
int NspPlantDef()
{
	int nsBest = 0;
	const array<int>@ nsOwn = OwnedDefs();
	for (uint oi = 0; oi < nsOwn.length(); ++oi) {
		const int nsP = nsOwn[oi];
		if ((gOwnCount[nsP] <= 0) || Catalog::gMobile[nsP] || (Catalog::gBuildsList[nsP].length() == 0))
			continue;
		const array<int>@ nsB = Catalog::gBuildsList[nsP];
		for (uint i = 0; i < nsB.length(); ++i) {
			const int nsD = nsB[i];
			if (Catalog::ValidId(nsD) && Catalog::gAvailable[nsD] && Catalog::gMobile[nsD] && Catalog::gAntiNuke[nsD]
				&& !Catalog::gBuilder[nsD] && !IsNavyDef(nsD)
				&& ((nsBest == 0) || (Catalog::gCostM[nsD] < Catalog::gCostM[nsBest])))
				nsBest = nsD;
		}
	}
	return nsBest;
}

// A teammate that published within 10 s and is still in the game (gift.as TV_GAT, seatout).
bool NspFresh(int nsId)
{
	return (float(ai.frame) - ai.ReadTeamValue(nsId, Military::TV_GAT, -1000000.f) <= 10.f * float(SECOND))
		&& (ai.ReadTeamValue(nsId, "seatout", 0.f) <= 0.f);
}

bool NspHome(int nsId, AIFloat3& out nsAt)
{
	const float nsX = ai.ReadTeamValue(nsId, "homex", -1.f);
	const float nsZ = ai.ReadTeamValue(nsId, "homez", -1.f);
	if ((nsX < 0.f) || (nsZ < 0.f))
		return false;
	nsAt = AIFloat3(nsX, 0.f, nsZ);
	return true;
}

int NspDebtOf(int nsId)
{
	return (nsId >= 0) ? int(ai.ReadTeamValue(nsId, "nspdebt", 0.f) + 0.5f) : 0;
}

void NspLog(const string& in nsEv, int nsDef, int nsTo, const string& in nsWhy)
{
	string nsName = "-";
	if (nsDef > 0)
		nsName = Catalog::Def(nsDef).GetName();
	AiLog(Factory::T() + "apex: an-supply t=" + ai.teamId + " ev=" + nsEv + " def=" + nsName + " to=" + nsTo
		+ " debt=" + NspDebtOf(nsTo) + " have=" + MobAnHave(false) + ((nsWhy.length() > 0) ? (" why=" + nsWhy) : ""));
}

// Other suppliers that stand behind the debt of nsTo. For the choice every other supplier counts; for the gift only those whose
// spare is finished and whose team id is lower, so two that hold one for the same bot do not both stand back.
int NspClaims(int nsTo, const array<Id>@ nsMates, bool nsAll)
{
	int nsC = 0;
	for (uint i = 0; i < nsMates.length(); ++i) {
		const int nsM = int(nsMates[i]);
		if ((nsM == ai.teamId) || (nsM == nsTo) || !NspFresh(nsM))
			continue;
		if (!nsAll && ((nsM > ai.teamId) || (ai.ReadTeamValue(nsM, "nspfin", 0.f) <= 0.f)))
			continue;
		if (int(ai.ReadTeamValue(nsM, "nspfor", 0.f) + 0.5f) == nsTo + 1)
			++nsC;
	}
	return nsC;
}

// A receiver whose debt did not fall after our gift is not supplied for apex_an_supply_bad_s.
bool NspBad(int nsId)
{
	const int nsSpan = int(ai.GetTunable("apex_an_supply_bad_s", TUNE_AN_SUPPLY_BAD_S)) * SECOND;
	for (uint i = 0; i < gNspBadId.length(); ++i) {
		if ((gNspBadId[i] == nsId) && (ai.frame - gNspBadAt[i] < nsSpan))
			return true;
	}
	return false;
}

// A gift to nsTo within apex_an_supply_give_s, by any seat of ours: its published debt has not had the time to fall.
bool NspRecentGift(int nsTo, const array<Id>@ nsMates)
{
	const float nsGive = ai.GetTunable("apex_an_supply_give_s", TUNE_AN_SUPPLY_GIVE_S) * float(SECOND);
	for (uint i = 0; i < nsMates.length(); ++i) {
		const int nsM = int(nsMates[i]);
		if ((int(ai.ReadTeamValue(nsM, "nspgto", 0.f) + 0.5f) == nsTo + 1)
			&& (float(ai.frame) - ai.ReadTeamValue(nsM, "nspgat", -1000000.f) < nsGive))
			return true;
	}
	return false;
}

// The teammate in debt that has no plant, that we supply: nsPrefer if it still qualifies, else the nearest to our home with
// debt left after the other suppliers' claims. Its home must be reachable by land from ours. -1 none.
// ACCEPTED: our home stands for the plant, and two suppliers that choose the same bot in the same second build one unit too many.
int NspPick(const array<Id>@ nsMates, int nsPrefer, int nsDef, bool nsAll)
{
	if ((nsMates is null) || (nsDef <= 0) || !Builder::gHomeSet)
		return -1;
	int nsBest = -1;
	float nsBestD = 0.f;
	bool nsPrefOk = false;
	for (uint i = 0; i < nsMates.length(); ++i) {
		const int nsB = int(nsMates[i]);
		if ((nsB == ai.teamId) || !NspFresh(nsB))
			continue;
		if (ai.ReadTeamValue(nsB, "nspmk", 0.f) > 0.f)
			continue;   // it has its own plant
		const int nsDebt = NspDebtOf(nsB);
		if ((nsDebt <= 0) || NspRecentGift(nsB, nsMates) || (nsDebt - NspClaims(nsB, nsMates, nsAll) <= 0))
			continue;
		// no bound on gifts otherwise: units that die behind the army would drain the team
		if (NspBad(nsB) || (int(ai.ReadTeamValue(nsB, "nsprecv", 0.f) + 0.5f) >= int(ai.GetTunable("apex_an_supply_cap_n", TUNE_AN_SUPPLY_CAP_N))))
			continue;
		AIFloat3 nsHome;
		if (!NspHome(nsB, nsHome) || !ai.CanDefReachAt(Catalog::Def(nsDef), Builder::gHomePos, nsHome, 200.f))
			continue;
		if (nsB == nsPrefer)
			nsPrefOk = true;
		const float nsD = nsHome.distance2D(Builder::gHomePos);
		if ((nsBest < 0) || (nsD < nsBestD)) {
			nsBest = nsB;
			nsBestD = nsD;
		}
	}
	return nsPrefOk ? nsPrefer : nsBest;
}

void NspDrop(const string& in nsWhy)
{
	NspLog("drop", gNspDef, gNspFor, nsWhy);
	gNspSt = 0;
	gNspSeen = false;
	gNspFor = -1;
}

// The finished spare goes to the bot it was built for, or to the next one in debt. With none it stays on offer, tried again each
// tick, for apex_an_supply_offer_s; then we keep it (and offer it from stock when a bot is in debt again).
void NspGive(const array<Id>@ nsMates)
{
	const int nsTo = NspPick(nsMates, gNspFor, gNspDef, false);
	if (nsTo < 0) {
		if (ai.frame - gNspFinAt > int(ai.GetTunable("apex_an_supply_offer_s", TUNE_AN_SUPPLY_OFFER_S)) * SECOND)
			NspDrop("none");
		return;
	}
	// the unit that has not been posted yet is still at the plant
	CCircuitUnit@ nsU = null;
	CCircuitUnit@ nsPosted = null;
	const array<int>@ nsDefs = MobAnDefs();
	for (uint k = 0; (k < nsDefs.length()) && (nsU is null); ++k) {
		if (IsNavyDef(nsDefs[k]))
			continue;
		array<CCircuitUnit@>@ nsUs = ai.GetOwnUnitsOfDef(Catalog::Def(nsDefs[k]), Builder::gHomePos,
			float(AiTerrainWidth() + AiTerrainHeight()));
		for (uint j = 0; (nsUs !is null) && (j < nsUs.length()) && (nsU is null); ++j) {
			CCircuitUnit@ nsC = nsUs[j];
			if ((nsC is null) || !Main::WasFinished(int(nsC.id)) || (gNspGivenId.find(int(nsC.id)) >= 0))
				continue;
			if (Military::gMaPostId.find(int(nsC.id)) < 0)
				@nsU = nsC;
			else if (nsPosted is null)
				@nsPosted = nsC;
		}
	}
	if (nsU is null)
		@nsU = nsPosted;
	if (nsU is null) {
		NspDrop("nounit");
		return;
	}
	gNspGivenId.insertLast(int(nsU.id));   // before the call: giving may be reported like a loss
	gNspGivenAt.insertLast(ai.frame);
	array<CCircuitUnit@> nsGive;
	nsGive.insertLast(nsU);
	gNspGiftDebt = NspDebtOf(nsTo);
	ai.GiveUnits(nsGive, nsTo);
	gNspGiveId = int(nsU.id);
	gNspGiveAt = ai.frame;
	gNspGiftTo = nsTo;
	NspLog("give", gNspDef, nsTo, "");
	gNspSt = 3;
	gNspSeen = false;
	gNspFor = -1;
}

// A mobile anti-nuke given to us (main.as AiUnitGiven): counted for the cap on gifts per bot.
void MobAnNoteGiven(CCircuitUnit@ unit)
{
	if ((unit is null) || (unit.circuitDef is null) || !MobAnSupplyOn())
		return;
	const int nsD = int(unit.circuitDef.id);
	if (!Catalog::gMobile[nsD] || !Catalog::gAntiNuke[nsD] || Catalog::gBuilder[nsD] || IsNavyDef(nsD))
		return;
	gNspRecvAt.insertLast(ai.frame);
}

// Every 10 s (main.as): publish, look for a supplier for us, and run the spare.
void MobAnSupplyTick()
{
	if (ai.frame < gNspTickAt)
		return;
	gNspTickAt = ai.frame + 10 * SECOND;
	if (!MobAnSupplyOn())
		return;
	for (uint nsP = 0; nsP < gNspGivenAt.length(); ) {
		if (ai.frame - gNspGivenAt[nsP] > 120 * SECOND) {
			gNspGivenId.removeAt(nsP);
			gNspGivenAt.removeAt(nsP);
		} else {
			++nsP;
		}
	}
	const int nsBadF = int(ai.GetTunable("apex_an_supply_bad_s", TUNE_AN_SUPPLY_BAD_S)) * SECOND;
	for (uint nsQ = 0; nsQ < gNspBadAt.length(); ) {
		if (ai.frame - gNspBadAt[nsQ] > nsBadF) {
			gNspBadId.removeAt(nsQ);
			gNspBadAt.removeAt(nsQ);
		} else {
			++nsQ;
		}
	}
	const int nsCapF = int(ai.GetTunable("apex_an_supply_cap_s", TUNE_AN_SUPPLY_CAP_S)) * SECOND;
	for (uint nsR = 0; nsR < gNspRecvAt.length(); ) {
		if (ai.frame - gNspRecvAt[nsR] > nsCapF)
			gNspRecvAt.removeAt(nsR);
		else
			++nsR;
	}
	const bool nsEco = EcoOnly();
	const int nsOwed = MobAnOwedLand();
	const int nsHave = MobAnHave(false);
	const int nsFin = NspFinished();
	gNspMk = NspPlantDef();
	array<Id>@ nsMates = ai.GetTeamIds();
	// the spare
	if (gNspSt == 3) {
		// GiveUnits drops the unit from the AI at once, so a refusal cannot be seen from here: the receiver's published debt tells
		if (ai.frame - gNspGiveAt >= int(ai.GetTunable("apex_an_supply_chk_s", TUNE_AN_SUPPLY_CHK_S)) * SECOND) {
			if (NspFresh(gNspGiftTo) && (NspDebtOf(gNspGiftTo) >= gNspGiftDebt)) {
				gNspBadId.insertLast(gNspGiftTo);
				gNspBadAt.insertLast(ai.frame);
				NspLog("drop", gNspDef, gNspGiftTo, "nofall");
			}
			gNspSt = 0;
		}
	} else if (gNspSt > 0) {
		if (!gNspSeen && ((nsHave > gNspHave0) || (nsFin > gNspFin0)))
			gNspSeen = true;
		if ((gNspSt == 1) && (nsFin > gNspFin0)) {
			gNspSt = 2;
			gNspSeen = true;
			gNspFinAt = ai.frame;
		}
		if (gNspSeen && !nsEco && (nsHave - 1 < nsOwed))
			NspDrop("own");   // one of ours was lost: the spare fills our own debt first
		else if (gNspMk <= 0)
			NspDrop("plant");
		else if ((gNspSt == 1) && !gNspSeen && (ai.frame - gNspOrdAt > int(ai.GetTunable("apex_an_supply_seen_s", TUNE_AN_SUPPLY_SEEN_S)) * SECOND))
			NspDrop("unseen");   // the order was never queued (ConOrderFor may discard it)
		else if ((gNspSt == 1) && (ai.frame - gNspOrdAt > int(ai.GetTunable("apex_an_supply_wait_s", TUNE_AN_SUPPLY_WAIT_S)) * SECOND))
			NspDrop("late");
	}
	if (gNspSt == 2)
		NspGive(nsMates);
	// our debt, and who can supply it
	int nsRaw = nsEco ? 0 : (nsOwed - MobAnHaveOwn());
	if (nsRaw < 0)
		nsRaw = 0;
	const bool nsCalm = (ai.frame - gNspLostAt) < int(ai.GetTunable("apex_an_supply_calm_s", TUNE_AN_SUPPLY_CALM_S)) * SECOND;
	const int nsDebt = nsCalm ? 0 : nsRaw;
	if (nsRaw <= 0)
		gNspDebtRef = -1;
	else if ((gNspDebtRef < 0) || (nsRaw < gNspDebtPrev))
		gNspDebtRef = ai.frame;
	gNspDebtPrev = nsRaw;
	gNspSupplier = -1;
	if ((nsRaw > 0) && (gNspMk <= 0) && (nsMates !is null) && Builder::gHomeSet) {
		float nsBestD = 0.f;
		for (uint i = 0; i < nsMates.length(); ++i) {
			const int nsM = int(nsMates[i]);
			if ((nsM == ai.teamId) || !NspFresh(nsM))
				continue;
			const int nsMk = int(ai.ReadTeamValue(nsM, "nspmk", 0.f) + 0.5f);
			AIFloat3 nsMh;
			if ((nsMk <= 0) || !NspHome(nsM, nsMh) || !ai.CanDefReachAt(Catalog::Def(nsMk), nsMh, Builder::gHomePos, 200.f))
				continue;
			const float nsD = nsMh.distance2D(Builder::gHomePos);
			if ((gNspSupplier < 0) || (nsD < nsBestD)) {
				gNspSupplier = nsM;
				nsBestD = nsD;
			}
		}
	}
	// the next spare: own debt filled, metal not short, a bot in debt with no plant that no other supplier stands behind
	if (gNspSt == 0) {
		const int nsPrev = gNspFor;
		gNspFor = -1;
		if ((ai.frame >= gNspHoldUntil) && (gNspMk > 0) && (nsEco || (nsOwed - MobAnHaveOwn() <= 0)) && (Factory::gFactoryCount > 0)
			&& !MetalShort(0.f) && !HardEStall())
			gNspFor = NspPick(nsMates, nsPrev, gNspMk, true);
		if (gNspFor < 0) {
			gNspClaimAt = -1;
		} else {
			if (gNspClaimAt < 0)
				gNspClaimAt = ai.frame;
			if (ai.frame - gNspClaimAt > int(ai.GetTunable("apex_an_supply_claim_s", TUNE_AN_SUPPLY_CLAIM_S)) * SECOND) {
				// no order came of the claim: it is let go, so other suppliers are not blocked behind it
				NspLog("drop", gNspMk, gNspFor, "noorder");
				gNspFor = -1;
				gNspClaimAt = -1;
				gNspHoldUntil = ai.frame + int(ai.GetTunable("apex_an_supply_claim_s", TUNE_AN_SUPPLY_CLAIM_S)) * SECOND;
			}
		}
		// a surplus we already own is offered before a new one is ordered
		if ((gNspFor >= 0) && (nsFin - (nsEco ? 0 : nsOwed) > 0)) {
			gNspSt = 2;
			gNspSeen = true;
			gNspDef = gNspMk;
			gNspFinAt = ai.frame;
			gNspClaimAt = -1;
			NspLog("offer", gNspDef, gNspFor, "");
		}
	}
	ai.PublishTeamValue("nspmk", float(gNspMk));
	ai.PublishTeamValue("nspdebt", float(nsDebt));
	ai.PublishTeamValue("nspfor", float(((gNspSt == 1) || (gNspSt == 2) || (gNspSt == 0)) ? (gNspFor + 1) : 0));
	ai.PublishTeamValue("nspgto", float(gNspGiftTo + 1));
	ai.PublishTeamValue("nspgat", float(gNspGiveAt));
	ai.PublishTeamValue("nspfin", float((gNspSt == 2) ? 1 : 0));
	ai.PublishTeamValue("nsprecv", float(gNspRecvAt.length()));
}

// A teammate can supply us, so the own plant is not asked for. Not when our debt has not fallen for apex_an_supply_late_s.
bool MobAnSupplied()
{
	if (!MobAnSupplyOn() || (gNspSupplier < 0))
		return false;
	return (gNspDebtRef < 0) || (ai.frame - gNspDebtRef <= int(ai.GetTunable("apex_an_supply_late_s", TUNE_AN_SUPPLY_LATE_S)) * SECOND);
}

// The unit-destroyed hook (main.as): a finished land mobile anti-nuke of ours lost starts the calm period. One we gave away
// may be reported the same way and does not count.
void MobAnNoteLost(CCircuitUnit@ unit)
{
	if ((unit is null) || (unit.circuitDef is null) || !MobAnSupplyOn())
		return;
	const int nsD = int(unit.circuitDef.id);
	if (!Catalog::gMobile[nsD] || !Catalog::gAntiNuke[nsD] || Catalog::gBuilder[nsD] || IsNavyDef(nsD) || !Main::WasFinished(int(unit.id)))
		return;
	const int nsGi = gNspGivenId.find(int(unit.id));
	if ((nsGi >= 0) && (ai.frame - gNspGivenAt[uint(nsGi)] < 60 * SECOND))
		return;
	gNspLostAt = ai.frame;
	if (ai.frame >= gNspLostLogAt) {
		gNspLostLogAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: an-supply t=" + ai.teamId + " ev=lost def=" + unit.circuitDef.GetName() + " have=" + MobAnHave(false));
	}
}

// The land mobile anti-nuke to build as a spare from these products (0 none): our own debt is filled, the bot it is for is
// chosen, none is under way, and metal is not short.
int MobAnSpareOrder(const array<int>@ prods)
{
	if (!MobAnSupplyOn() || (prods is null) || (gNspSt != 0) || (gNspFor < 0))
		return 0;
	if (!EcoOnly() && (MobAnHaveOwn() < MobAnOwedLand()))
		return 0;
	if (MetalShort(0.f) || HardEStall())
		return 0;
	int nsBest = 0;
	for (uint i = 0; i < prods.length(); ++i) {
		const int nsD = prods[i];
		if (!Catalog::ValidId(nsD) || !Catalog::gAvailable[nsD] || !Catalog::gMobile[nsD] || !Catalog::gAntiNuke[nsD]
			|| Catalog::gBuilder[nsD] || IsNavyDef(nsD))
			continue;
		if ((nsBest == 0) || (Catalog::gCostM[nsD] < Catalog::gCostM[nsBest]))
			nsBest = nsD;
	}
	return nsBest;
}

// The forced order of this def was placed (production.as): when it is the spare, it is now in flight and not repeated.
void MobAnSupplyNoteOrder(int nsD)
{
	if (!MobAnSupplyOn() || (gNspSt != 0) || (gNspFor < 0) || IsNavyDef(nsD))
		return;
	if (!EcoOnly() && (MobAnHaveOwn() < MobAnOwedLand()))
		return;   // an order for our own debt
	gNspSt = 1;
	gNspSeen = false;
	gNspDef = nsD;
	gNspOrdAt = ai.frame;
	gNspHave0 = MobAnHave(false);
	gNspFin0 = NspFinished();
	NspLog("build", nsD, gNspFor, "");
}

// The def this plant owes, cheapest first; 0 when none is owed.
int MobAnLabOrder(const array<int>@ prods)
{
	if (!MobAnOn() || (prods is null))
		return 0;
	if (ai.frame >= gMaLogAt) {
		gMaLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: mobile-an-owed t=" + ai.teamId + " land=" + MobAnOwedLand() + "/" + MobAnHave(false)
			+ " navy=" + MobAnOwedNavy() + "/" + MobAnHave(true) + " silos=" + Brain::EnemyNukeSilos()
			+ " eincome=" + int(Eco::EInc()) + " trig=" + MobAnTrigNames() + " silosMem=" + gMaSiloN   // 106
			+ (MobAnSupplyOn() ? (" supplier=" + gNspSupplier + " spare=" + gNspSt + ">" + gNspFor) : "")   // apex-patch (local) 186
			+ " thr=" + (AntiThreatKnown(SC_ANTINUKE) ? 1 : 0) + " blindCap=" + AnBlindCap());   // apex-patch (local) 219
	}
	int maBest = 0;
	for (uint i = 0; i < prods.length(); ++i) {
		const int d = prods[i];
		if (!Catalog::ValidId(d) || !Catalog::gAvailable[d] || !Catalog::gMobile[d] || !Catalog::gAntiNuke[d]
			|| Catalog::gBuilder[d])
			continue;
		const bool maNavy = IsNavyDef(d);
		if ((maNavy ? MobAnHave(true) : MobAnHaveOwn()) >= (maNavy ? MobAnOwedNavy() : MobAnOwedLand()))   // apex-patch (local) 186: the spare is not ours
			continue;
		if ((maBest == 0) || (Catalog::gCostM[d] < Catalog::gCostM[maBest]))
			maBest = d;
	}
	if (maBest == 0)
		maBest = MobAnSpareOrder(prods);   // apex-patch (local) 186: our own debt is filled; one more for a teammate
	return maBest;
}

//------------------------------------------------------------------------------
// apex-patch (local) 99r: SUPER GUNS (Ragnarok, Calamity, Starfall; user 2026-12-10: "keep the item on auto fire")
// are told apart from Berthas by cost, and are sited where their reach covers at least two enemy bases ("the build
// location should be somewhere that can hit at least 2 enemy bases at once").
//------------------------------------------------------------------------------
bool IsSuperGun(int d)
{
	return Catalog::ValidId(d) && !Catalog::gMobile[d] && (SuperClassOf(d) == SC_LRPC)
		&& (ai.GetTunable("apex_super_gun_auto", TUNE_SUPER_GUN_AUTO) > 0.f)
		&& (Catalog::gCostM[d] >= ai.GetTunable("apex_super_gun_m", TUNE_SUPER_GUN_M));
}

int SgCount(const array<AIFloat3>& in sgBases, const AIFloat3& in at, float reach)
{
	int sgC = 0;
	for (uint b = 0; b < sgBases.length(); ++b) {
		if (sgBases[b].distance2D(at) <= reach)
			++sgC;
	}
	return sgC;
}

array<int> gSupSiteDef;
array<int> gSupSiteAt;
array<AIFloat3> gSupSitePos;

AIFloat3 SuperGunSite(CCircuitDef@ def, const AIFloat3& in stock)
{
	const int sgD = int(def.id);
	const int sgI = gSupSiteDef.find(sgD);
	if ((sgI >= 0) && (ai.frame - gSupSiteAt[uint(sgI)] < 60 * SECOND))
		return gSupSitePos[uint(sgI)];
	// their bases: known factories, grouped within 2,500
	array<AIFloat3> sgB;
	array<float> sgW;
	const int sgTot = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < sgTot; ++e) {
		const int ed = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if ((ed <= 0) || (ed > Catalog::gDefCount) || Catalog::gMobile[ed] || (Catalog::gBuildsList[ed].length() == 0))
			continue;
		const int sgLos = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((sgLos < 0) || ((sgLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 sgEp = aiEnemyMgr.GetEnemyUnitPosAt(e);
		if (!OnMap(sgEp))
			continue;
		int sgNear = -1;
		for (uint b = 0; b < sgB.length(); ++b) {
			if (sgB[b].distance2D(sgEp) < 2500.f) {
				sgNear = int(b);
				break;
			}
		}
		if (sgNear < 0) {
			sgB.insertLast(sgEp);
			sgW.insertLast(1.f);
		} else {
			const uint sgBn = uint(sgNear);
			AIFloat3 sgMid = sgB[sgBn];
			sgMid.x = (sgMid.x * sgW[sgBn] + sgEp.x) / (sgW[sgBn] + 1.f);
			sgMid.z = (sgMid.z * sgW[sgBn] + sgEp.z) / (sgW[sgBn] + 1.f);
			sgB[sgBn] = sgMid;
			sgW[sgBn] += 1.f;
		}
	}
	const float sgR = 0.9f * Catalog::gMaxRange[sgD];
	const float sgFwd = ai.GetTunable("apex_super_gun_fwd", TUNE_SUPER_GUN_FWD);
	// apex-patch (local) 203: with apex_big_guns the stock site is only one candidate, held to the forward limit like the rest, and
	// no point in reach of a base is no site (an off-map answer): a super cannon at the enemy's own cannon ground died there
	const bool sgBg = BgOn();
	AIFloat3 sgBest = stock;
	if (sgBg)
		sgBest = AIFloat3(-1.f, 0.f, -1.f);
	int sgBestN = sgBg ? 0 : SgCount(sgB, stock, sgR);
	float sgBestF = sgBg ? 2.f : Military::ForwardFraction(stock);
	float sgBestD = 0.f;
	if (sgBg && (sgR > 0.f) && OnMap(stock) && (Military::ForwardFraction(stock) <= sgFwd) && !BgBanned(stock)) {
		const int sgSn = SgCount(sgB, stock, sgR);
		if (sgSn > 0) {
			sgBest = stock;
			sgBestN = sgSn;
			sgBestF = Military::ForwardFraction(stock);
		}
	}
	if ((sgB.length() > 0) && (sgR > 0.f)) {
		const float sgMw = float(AiTerrainWidth());
		const float sgMh = float(AiTerrainHeight());
		for (float sgX = 256.f; sgX < sgMw; sgX += 512.f) {
			for (float sgZ = 256.f; sgZ < sgMh; sgZ += 512.f) {
				const AIFloat3 sgP = AIFloat3(sgX, 0.f, sgZ);
				if (ai.GetElevationAt(sgP) <= 0.f)
					continue;
				const float sgF = Military::ForwardFraction(sgP);
				if (sgF > sgFwd)
					continue;
				const int sgN = SgCount(sgB, sgP, sgR);
				if ((sgN <= 0) || (sgN < sgBestN))   // no base in reach: never moves the gun off the stock site
					continue;
				if (sgBg && BgBanned(sgP))   // apex-patch (local) 203: a site that failed is not offered again
					continue;
				const float sgDd = sgP.distance2D(stock);
				if ((sgN > sgBestN) || (sgF < sgBestF - 0.02f) || ((sgF <= sgBestF + 0.02f) && (sgDd < sgBestD))) {
					sgBest = sgP;
					sgBestN = sgN;
					sgBestF = sgF;
					sgBestD = sgDd;
				}
			}
		}
	}
	AiLog(Factory::T() + "apex: super-site t=" + ai.teamId + " def=" + def.GetName() + " bases=" + sgBestN + "/"
		+ sgB.length() + " fwd=" + NnF(sgBestF, 2) + " at=" + int(sgBest.x) + "," + int(sgBest.z)
		+ " stock=" + int(stock.x) + "," + int(stock.z));
	if (sgBg && !OnMap(sgBest))
		BgSiteLog(sgD, sgBest, "nobase");   // apex-patch (local) 203: no point inside the limit reaches a base
	if (sgI >= 0) {
		gSupSiteAt[uint(sgI)] = ai.frame;
		gSupSitePos[uint(sgI)] = sgBest;
	} else {
		gSupSiteDef.insertLast(sgD);
		gSupSiteAt.insertLast(ai.frame);
		gSupSitePos.insertLast(sgBest);
	}
	return sgBest;
}

}  // namespace Market
