namespace Market {
//------------------------------------------------------------------------------
// WHAT A COMBAT UNIT IS WORTH -- one function, weighted by exponent.
//
// apexearth 2026-08-25: "We don't seem to value range and damage enough, maybe
// not AOE effects enough... RANGE, DAMAGE, HP. These are the golden metrics."
//
// Every metric is normalised by the mean over the GAME's own mobile combat
// units, so the exponents are scale-free and no divisor has to be invented.
// The exponents are tunables: this file states the shape of the answer, and
// which algorithm we are actually running is an experiment, not a decree.
//------------------------------------------------------------------------------

// Means over the field, not over what we own -- a mean taken over an empty
// army calls everything average. Never latch a zero: availability is
// frame-dependent, so recompute until the field is non-empty (BestConvRatio,
// LineMeans, same rule).
float gWMDps = -1.f, gWMAlpha = 0.f, gWMHp = 0.f, gWMRng = 0.f, gWMAoe = 0.f, gWMCost = 0.f;

// NOTHING WE CANNOT BUILD BELONGS IN THE YARDSTICK.
//
// apexearth: "Well the defs shouldn't show things we can't even use, right???"
// -- and he is right. gAvailable is `maxThisUnit > 0`, which is the GAME's
// permission, not ours: critters and Scavenger units pass it while no factory
// we could ever own produces them. Measured, the worth ranking's top twelve
// held critter_penguinking (20,000 metal), corblackhy (21,000), corprince and
// two drones, and the means every real unit is normalised against were
// dps=256.4 and hp=7,741 -- inflated by units that are not in the game we
// play, which shifts every score in the model.
//
// Producible is the honest test: something builds it. A critter is spawned by
// the map and a drone by its parent unit, so neither appears in any
// buildoptions list.
// gBuiltBy alone was not enough: it drops critters and drones (nothing lists
// them) but keeps SCAVENGER units, which have their own factories in the def
// tree and so are "built by something" -- corblackhy at 21,000 metal still
// ranked 5th, and the range mean was still being set by guns we will never
// own. The honest test is reachability from OUR OWN commander: breadth-first
// over buildoptions, so a def counts only if a chain of things we can build
// leads to it.
array<bool> gOurTree;
bool gOurTreeOk = false;

void BuildOurTree()
{
	if (gOurTreeOk)
		return;
	gOurTree.resize(Catalog::gDefCount + 1);
	for (int i = 0; i <= Catalog::gDefCount; ++i)
		gOurTree[i] = false;
	array<int> queue;
	// Seed: everything we actually own right now. The commander is there from
	// frame 0, and anything gifted or captured legitimately joins the tree.
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		if ((gOwnCount[d] > 0) && !gOurTree[int(d)]) {
			gOurTree[int(d)] = true;
			queue.insertLast(int(d));
		}
	}
	if (queue.length() == 0)
		return;   // nothing owned yet: ask again next call
	for (uint qi = 0; qi < queue.length(); ++qi) {
		const array<int>@ b = Catalog::gBuildsList[queue[qi]];
		for (uint i = 0; i < b.length(); ++i) {
			const int nd = b[i];
			if (!gOurTree[nd] && Catalog::gAvailable[nd]) {
				gOurTree[nd] = true;
				queue.insertLast(nd);
			}
		}
	}
	gOurTreeOk = true;
}

bool Producible(int di)
{
	BuildOurTree();
	if (!gOurTreeOk)
		return Catalog::gBuiltBy[di].length() > 0;   // pre-seed fallback
	return gOurTree[di];
}

bool WorthScorable(int di)
{
	return Catalog::gMobile[di] && !Catalog::gBuilder[di]
		&& (Catalog::gPower[di] > 1.f) && (Catalog::gCostM[di] > 0.f)
		&& (Catalog::gHealth[di] > 0.f) && !Catalog::gKamikaze[di]
		&& Producible(di);
}

void WorthMeans()
{
	if (gWMDps > 0.f)
		return;
	// Not before the build tree is known, or the means latch on the fallback.
	BuildOurTree();
	if (!gOurTreeOk) {
		gWMDps = -1.f;
		return;
	}
	float dp = 0.f, al = 0.f, hp = 0.f, rr = 0.f, ao = 0.f, cm = 0.f;
	const bool sr = ScoreReadOn();
	int n = 0;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !WorthScorable(d))
			continue;
		dp += sr ? Catalog::gScoreSurfDps[d] : Catalog::gSurfDps[d];
		al += sr ? Catalog::gVolSurf[d] : Catalog::gSurfAlpha[d];
		hp += Catalog::gHealth[d];
		rr += sr ? Catalog::gScoreLandR[d] : Catalog::gLandRange[d];
		ao += Catalog::gAoe[d];
		cm += Catalog::gCostM[d];
		++n;
	}
	if ((n <= 0) || (dp <= 0.f)) {
		gWMDps = -1.f;   // not yet knowable; ask again next call
		return;
	}
	gWMDps = dp / float(n);
	gWMAlpha = al / float(n);
	gWMHp = hp / float(n);
	gWMRng = rr / float(n);
	gWMAoe = ao / float(n);
	gWMCost = cm / float(n);
	ScoreMoveLog();
}

// Once, when the means latch: each scorable def's core and range term on the old reads (one projectile, any
// weapon's reach) against the score's reads, so what the 12-08 reading fix moved is listed before any game.
void ScoreMoveLog()
{
	float dp = 0.f, al = 0.f, rr = 0.f;
	int n = 0;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !WorthScorable(d))
			continue;
		dp += Catalog::gSurfDps[d];
		al += Catalog::gSurfAlpha[d];
		rr += Catalog::gLandRange[d];
		++n;
	}
	if ((n <= 0) || (al <= 0.f) || (rr <= 0.f))
		return;
	const float oMA = al / float(n), oMR = rr / float(n), oMD = dp / float(n);
	const float wD = ai.GetTunable("apex_worth_dps", TUNE_WORTH_DPS);
	const float wA = ai.GetTunable("apex_worth_alpha", TUNE_WORTH_ALPHA);
	const float wR = ai.GetTunable("apex_worth_range", TUNE_WORTH_RANGE);
	const float rw = ai.GetTunable("apex_range_worth", TUNE_RANGE_WORTH);
	AiLog("apex: score-means on=" + (ScoreReadOn() ? 1 : 0) + " dps=" + formatFloat(oMD, "", 0, 1) + "->" + formatFloat(gWMDps, "", 0, 1)
		+ " alpha=" + formatFloat(oMA, "", 0, 1) + "->" + formatFloat(gWMAlpha, "", 0, 1)
		+ " range=" + formatFloat(oMR, "", 0, 0) + "->" + formatFloat(gWMRng, "", 0, 0) + " n=" + n);
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !WorthScorable(d))
			continue;
		const float oA = WorthWetOnly(d) ? Catalog::gAlpha[d] : (WorthVsAir(d) ? Catalog::gAirAlpha[d] : Catalog::gSurfAlpha[d]);
		const float oR = WorthVsAir(d) ? Catalog::gAirRange[d] : Catalog::gLandRange[d];
		const float oD = WorthWetOnly(d) ? Catalog::gDps[d] : (WorthVsAir(d) ? Catalog::gAirDps[d] : Catalog::gSurfDps[d]);
		const float nA = WorthAlpha(d), nR = WorthRange(d), nD = WorthDps(d);
		float core = 1.f;
		if ((wD != 0.f) && (oD > 0.f) && (nD > 0.f))
			core *= pow((nD / gWMDps) / (oD / oMD), wD);
		if ((wA != 0.f) && (oA > 0.f) && (nA > 0.f))
			core *= pow((nA / gWMAlpha) / (oA / oMA), wA);
		if ((wR != 0.f) && (oR > 0.f) && (nR > 0.f))
			core *= pow((nR / gWMRng) / (oR / oMR), wR);
		const float rtO = 1.f + oR / oMR * rw, rtN = 1.f + nR / gWMRng * rw;
		AiLog("apex: score-move def=" + Catalog::Def(d).GetName() + " core=" + formatFloat(core, "", 0, 3)
			+ " dps=" + formatFloat(oD, "", 0, 1) + "->" + formatFloat(nD, "", 0, 1)
			+ " alpha=" + formatFloat(oA, "", 0, 0) + "->" + formatFloat(nA, "", 0, 0)
			+ " range=" + formatFloat(oR, "", 0, 0) + "->" + formatFloat(nR, "", 0, 0)
			+ " rangeT1=" + formatFloat(rtO, "", 0, 3) + "->" + formatFloat(rtN, "", 0, 3)
			+ " ppc1=" + formatFloat(core * rtN / rtO, "", 0, 3)
			+ " role=" + Catalog::gRole[d] + " tier=" + DefTier(d)
			+ " fly=" + (Catalog::gFlyer[d] ? 1 : 0));
	}
}

// REACH YOU CANNOT LAND ON A MOVER IS REACH AGAINST BUILDINGS (apexearth,
// reading the reach class: "those reach units were probably the terribly
// inaccurate rocket launcher dudes... they're only good vs structures").
// An unguided rocket flies where it was pointed; a cannon shell is aimed with
// lead and a tracking missile steers.
//
// CLASSIFICATION ONLY. Discounting this in the PRICE as well was measured worse
// on every counter (10 games: army 17.1% -> 12.5%, built 142k -> 85k): the
// discount also drags the field's range reference down, which pushes the same
// units back into MID and re-saturates the class the correction just emptied.
// What the evidence supports is narrower -- a dumb rocket is not a REACH unit --
// and its combat worth is left exactly as the stats state it.
float ClassRange(int d)
{
	if (!Catalog::gDumbFire[d])
		return Catalog::gLandRange[d];
	return Catalog::gLandRange[d] * ai.GetTunable("apex_aim_miss", TUNE_AIM_MISS);
}

// A def's own worth multiplier. The hardcoded table is the DEFAULT, so a game
// that sets nothing behaves exactly as before; the per-def tunable is the
// "force build what I say is best" lever, and reaches every unit in the game
// without a code edit. Read lazily -- GetTunable caches its first answer for
// the whole game, including a miss, and the gadget publishes after init.
array<float> gWorthMod;
float WorthModOf(int d)
{
	if (int(gWorthMod.length()) <= Catalog::gDefCount)
		gWorthMod.resize(Catalog::gDefCount + 1);
	if (gWorthMod[d] > 0.f)
		return gWorthMod[d];
	const string nm = Catalog::Def(d).GetName();
	const float v = ai.GetTunable("apex_worth_" + nm, UnitWorthMod(nm));
	gWorthMod[d] = (v > 0.f) ? v : 0.0001f;
	return gWorthMod[d];
}

// behaviour.json's "power" key hand-corrects a def the raw stats misread, and
// the DLL applies it to `power` only -- so a score rebuilt from dps/alpha/hp
// would silently discard it (22 defs here: armvader x100, armthor x0.1,
// corak x0.9). Recovered as the ratio between the fused number and its own
// inputs, which is exactly the override and nothing else.
float PowerMod(int d)
{
	const float base = Catalog::gDps[d] * sqrt(Catalog::gAlpha[d])
			* Catalog::gHealth[d] / 16384.f;   // THREAT_MOD = 1/128, squared
	// Only a MISSING basis falls back to 1. A small ratio is a real override
	// -- a commander's power is modded to nearly nothing -- and snapping that
	// up to 1 turns a def the old score called worthless into a top pick.
	if (base <= 0.0001f)
		return 1.f;
	return Catalog::gCombat[d] / base;
}

// RANGE ANSWERS RANGE (apexearth: banishers outranged and killed our T1 too
// easily). Enemy skirm and arty mass is outranging pressure: reach above the
// field mean gains by it, reach below fades. Reactive, on top of whatever
// standing preference apex_worth_range expresses.
float OutrangeMul(int d)
{
	// MY SHARE of the outranging census -- side-wide, it saturated the
	// pressure at 1.0 for every ally in any team game.
	const float outP = (Military::EnemyCostOf(Unit::Role::SKIRM.type)
			+ Military::EnemyCostOf(Unit::Role::ARTY.type))
			* AnswerShare() / 3000.f;
	const float oP = (outP > 1.f) ? 1.f : outP;
	if (oP <= 0.05f)
		return 1.f;
	const float rNorm = ((ScoreReadOn() ? Catalog::gScoreLandR[d] : Catalog::gLandRange[d]) - gWMRng) / gWMRng;
	float rMul = 1.f + rNorm * oP * 1.2f;
	if (rMul < 0.3f)
		rMul = 0.3f;
	if (rMul > 2.5f)
		rMul = 2.5f;
	return rMul;
}

// A LOWER TIER IS WORTH LESS AGAINST A HIGHER ONE (apexearth: "T3 units make
// T2 units much less useful. We should want less and less T2 units and labs
// when enemy has higher tier units"). Continuous in the share of identified
// enemy metal that outranks this def's own tier, and it never reaches zero --
// a fielded T1 still shoots. 0 is the control arm.
float FoeTierMul(int d)
{
	const float k = ai.GetTunable("apex_foe_tier_fade", TUNE_FOE_TIER_FADE);
	if (k <= 0.f)
		return 1.f;
	return 1.f / (1.f + k * Military::FoeTierAbove(DefTier(d)));
}

// ...AND AGAINST OUR OWN ECONOMY'S TIER (apexearth 2026-08-27: "In late game,
// aside from spam we should mostly only be putting our resources into T3
// units and advanced air units. I still see us making T1 hover units and they
// aren't worth the time/effort. If anything they just make more lag").
// Continuous in how far the best line we FIELD outranks this def's tier --
// once a gantry stands, T1 metal is metal the T3 line wanted. Spam is exempt
// by his ruling: cheap fast bodies keep their coverage job at any stage.
int gTopTier = 1;
int gTopTierAt = -1;
int TopOwnPlantTier()
{
	if (ai.frame < gTopTierAt)
		return gTopTier;
	gTopTierAt = ai.frame + 10 * SECOND;
	gTopTier = 1;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int at = Factory::userData[int(f.circuitDef.id)].attr;
		if (((at & Factory::Attr::T3) != 0) && (gTopTier < 3))
			gTopTier = 3;
		else if (((at & Factory::Attr::T2) != 0) && (gTopTier < 2))
			gTopTier = 2;
	}
	return gTopTier;
}

// CAN THIS GAME HAVE T2 AT ALL? A rule that waits "until T2" waits forever when the lobby disabled it (his 11-25: "this
// anticipation for T2, which will never come"). Discovered from the build tree, as a player would: from the commander,
// every unit it can build, every unit those plants and constructors can build, and so on, over available defs only
// (the C++ catalog drops lobby-blocked units). "Disable Tech 2" leaves the gantry unblocked, but nothing reachable
// builds it, so it is not counted. Fixed for the game, asked once.
int gAdvAvail = -1;
bool AdvancedPlantAvailable()
{
	if (gAdvAvail >= 0)
		return gAdvAvail > 0;
	const int D = Catalog::gDefCount;
	array<bool> reach(D + 1, false);
	array<int> q;
	// From what we stand with, once we stand with anything: Battle Blitz keeps the stock first constructors in the
	// catalog, and from them the stock gantry was "available" though nothing of ours builds it, so every plant after
	// the first waited for it all game (11-27: bank full, income 450, one lab).
	OwnReachBuild();
	if (gOwnReachAny) {
		const array<int>@ own = OwnedDefs();
		for (uint i = 0; i < own.length(); ++i) {
			const int d = own[i];
			if ((d > 0) && (d <= D) && (gOwnCount[uint(d)] > 0) && (Catalog::gBuildsList[d].length() > 0)) {
				reach[d] = true;
				q.insertLast(d);
			}
		}
	}
	if (q.length() == 0) {
		// asked before we own a builder: answered from the stock first hands, and asked again later
		bool any = false;
		for (int d = 1; (d <= D) && !any; ++d)
			any = Catalog::gAvailable[d] && Catalog::gT1Hand[d] && !Catalog::gT1Line[d] && Catalog::gMobile[d];
		return any;
	}
	gAdvAvail = 0;
	for (uint qi = 0; qi < q.length(); ++qi) {
		const array<int>@ bl = Catalog::gBuildsList[q[qi]];
		for (uint k = 0; k < bl.length(); ++k) {
			const int b = bl[k];
			if ((b <= 0) || (b > D) || reach[b] || !Catalog::gAvailable[b])
				continue;
			reach[b] = true;
			if (Catalog::gBuildsList[b].length() > 0)
				q.insertLast(b);
		}
	}
	// "advanced" is what the plant makes, not how deep it sits (notech2 leaves the amphibious complex and the seaplane
	// platform at build-tree depth 2): a reachable plant counts only if its best unit buys more combat per metal than
	// the best of the plants the first hands build directly
	float firstBest = 0.f;
	for (int d = 1; d <= D; ++d) {
		if (reach[d] && !Catalog::gMobile[d] && (Catalog::gBuildsList[d].length() > 0)
			&& ((Factory::userData[d].attr & (Factory::Attr::T2 | Factory::Attr::T3)) == 0)) {
			const float v = FacBestPPC(d);
			if (v > firstBest)
				firstBest = v;
		}
	}
	int reached = 0;
	string names = "";
	for (int d = 1; d <= D; ++d) {
		if (!reach[d] || Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0))
			continue;
		if (((Factory::userData[d].attr & (Factory::Attr::T2 | Factory::Attr::T3)) != 0) && (FacBestPPC(d) > firstBest)) {
			gAdvAvail = 1;
			++reached;
			names += " " + Catalog::Def(d).GetName();
		}
	}
	AiLog("apex: adv-reach t=" + ai.teamId + " roots=" + int(q.length() > 0 ? 1 : 0) + " reached=" + q.length()
		+ " advPlants=" + reached + " available=" + gAdvAvail + " |" + names);
	return gAdvAvail > 0;
}

// The best tier among our standing GROUND (and water) plants.
int TopGroundPlantTier()
{
	int top = 1;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int fd = int(f.circuitDef.id);
		if (AirPlant(fd))
			continue;
		const int t = PlantTier(fd);
		if (t > top)
			top = t;
	}
	return top;
}

// IN A 1V1, T2 IS A GROUND LAB FIRST (apexearth 2026-10-03: "when we're doing
// a one versus one ... we don't flip to tier two with an air lab. Usually we
// can't defend ourselves properly if we do that").
int gDuelAirLogAt = 0;
bool DuelAirTechHeld(int d)
{
	// No duel in an economy-only game: the hold kept the T2 air lab off the tech lane of every air-first eco test,
	// a 1v1 against an idle opponent (16 holds a game).
	const bool held = AirPlant(d) && (PlantTier(d) >= 2) && (Military::AllyCount() <= 1.f)
		&& !LandLocked() && (TopGroundPlantTier() < 2) && !EcoOnly();
	if (held && (ai.frame >= gDuelAirLogAt)) {
		gDuelAirLogAt = ai.frame + 60 * SECOND;
		AiLog("apex: duel-air-held t=" + ai.teamId + " " + Catalog::Def(d).GetName());
	}
	return held;
}

float OwnTierMul(int d)
{
	const float k = ai.GetTunable("apex_own_tier_fade", TUNE_OWN_TIER_FADE);
	if (k <= 0.f)
		return 1.f;
	// ONE FODDER BAR, not two. This read apex_spam_cost (150) while the
	// military routing read apex_fodder_cost (100) for the same idea, and 150
	// exempted exactly the units apexearth wants gone: "we're still making
	// thugs, rocket bots, which at the T2 stage become super duper
	// worthless... Grunts are still good because they are just fodder (rascal
	// vehicle scouts too)." Rocko 120 and Hammer 130 sat under the old bar and
	// so never faded; Grunt 42, Rascal 31 and Pawn 54 sit under the shared one
	// and still do. His spec draws the line between those two groups, and
	// unifying the bars is what puts it there.
	if (Catalog::gCostM[d] < Military::FODDER_COST())
		return 1.f;
	// Against the top plant of the unit's own kind: an advanced AIR plant replaces no ground unit, and faded by it the
	// T1 ground line starved while it was still the only ground army (his 10-24: "If our T2 choice is an air lab, we
	// end up having no ground army because we stop making T1 units").
	const int top = Catalog::gFlyer[d] ? TopOwnPlantTier()
			: ((Catalog::gFloater[d] || Catalog::gSub[d]) ? TopOwnWaterPlantTier() : TopOwnLandPlantTier());
	const int above = top - DefTier(d);
	if (above <= 0)
		return 1.f;
	return 1.f / (1.f + k * float(above));
}

// Once a T2 plant stands no T1 ground unit is made, fodder included -- the
// count is the lag (apexearth 2026-09-27). A drop, not a price:
// OwnTierMul only reorders a lab whose whole list is one tier, so the T1 lab
// still made 367 Thugs at T3. Ground AA is left alone -- it answers air.
// Only a LAND plant replaces the T1 ground line: an advanced air plant or
// shipyard is T2 too, and counting it would leave no ground army at all.
int gTopLandTier = 1;
int gTopLandTierAt = -1;
int gLand2At = -1;   // apex-patch (local) 237: first frame the top land tier read >= 2; -1 while it reads below 2
int TopOwnLandPlantTier()
{
	if (ai.frame < gTopLandTierAt)
		return gTopLandTier;
	gTopLandTierAt = ai.frame + 10 * SECOND;
	gTopLandTier = 1;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int fd = int(f.circuitDef.id);
		if (PlantClass(fd) != PC_LAND)
			continue;
		const int at = Factory::userData[fd].attr;
		if (((at & Factory::Attr::T3) != 0) && (gTopLandTier < 3))
			gTopLandTier = 3;
		else if (((at & Factory::Attr::T2) != 0) && (gTopLandTier < 2))
			gTopLandTier = 2;
	}
	// apex-patch (local) 237: when the T2 plant first stood, for Outgrown's timer.
	// ACCEPTED: tier read up to 10 s stale after the T2 lab dies -> at most 10 s of no T1 combat orders; the cache already does this for the old rule
	if (gTopLandTier < 2)
		gLand2At = -1;
	else if (gLand2At < 0)
		gLand2At = ai.frame;
	return gTopLandTier;
}

int gTopWaterTier = 1;
int gTopWaterTierAt = -1;
int TopOwnWaterPlantTier()
{
	if (ai.frame < gTopWaterTierAt)
		return gTopWaterTier;
	gTopWaterTierAt = ai.frame + 10 * SECOND;
	gTopWaterTier = 1;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int fd = int(f.circuitDef.id);
		if ((PlantClass(fd) == PC_WATER) && (LineTier(fd) > gTopWaterTier))
			gTopWaterTier = LineTier(fd);
	}
	return gTopWaterTier;
}

// A ground scout that is not also a raider.
bool IsLateScout(int d)
{
	if (!Catalog::ValidId(d) || !Catalog::gMobile[d] || Catalog::gFlyer[d]
		|| Catalog::gBuilder[d])
		return false;
	const CCircuitDef@ cd = Catalog::Def(d);
	return (cd !is null) && cd.IsRoleAny(Unit::Role::SCOUT.mask)
		&& !cd.IsRoleAny(Unit::Role::RAIDER.mask);
}

// Ground scouts standing plus queued, capped like rez bots and constructors.
int ScoutFleetHave()
{
	int n = 0;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		if (IsLateScout(int(d)))
			n += gOwnCount[d] + Brain::PendAnyOf(int(d));
	}
	return n;
}

bool Outgrown(int d)
{
	const int top = TopOwnPlantTier();
	if ((top < 2) || Catalog::gFlyer[d])
		return false;
	if ((Catalog::gAirT[d] > 0.f) && (Catalog::gSurfT[d] <= 0.f))
		return false;
	const int tier = DefTier(d);
	// A land lab replaces nothing on the water: a ship waits for our T2 yard.
	if (Catalog::gFloater[d] || Catalog::gSub[d])
		return TopOwnWaterPlantTier() > tier;   // no gantry unit replaces a ship
	if ((tier == 1) && SurfaceCrosser(d))
		return false;
	// Scouts are exempt (his ruling 2026-09-29): they keep taking fire while
	// the army attacks. T1 raiders are not.
	if ((tier == 1) && IsLateScout(d))
		return false;
	// T2 is not stopped by T3 (his 2026-09-29): fewer of them, through the
	// gantry's yield and OwnTierMul, never none.
	if (tier == 1)
	{
		if (TopOwnLandPlantTier() < 2)   // apex-patch (local) 237
			return false;
		if (!T2SwitchPending())
			return true;
		// apex-patch (local) 237: the switch holds T1 back only until a T2 plant has stood for a while or the foe fields T2+.
		// ACCEPTED: a T1 lab idles once its combat units are outgrown -> lab time unused; its metal goes to the T2 line
		if (ai.GetTunable("apex_t1_cut", TUNE_T1_CUT) <= 0.f)
			return false;
		const float t1cAfter = ai.GetTunable("apex_t1_cut_after_s", TUNE_T1_CUT_AFTER_S);
		const float t1cFoe = ai.GetTunable("apex_t1_cut_foe", TUNE_T1_CUT_FOE);
		// apex-patch (local) 237 review: no cut while danger is near home (T1 is the quick answer there), and the foe term waits until the T2 plant has stood 30 s so one T2 scout or constructor seen early does not cut T1 at once
		if (EcoDangerNear())
			return false;
		if (gLand2At < 0)
			return false;
		const float t1cAge = float(ai.frame - gLand2At);
		return (t1cAge >= t1cAfter * float(SECOND))
			|| ((t1cAge >= 30.f * float(SECOND)) && (Military::FoeTierAbove(1) >= t1cFoe));
	}
	return false;
}

// The score. Raw, before any of the situational multipliers -- this is what
// normalizes the line, so it must not carry anything that varies per election.
//
// THE COST EXPONENT IS A CHOICE OF LANCHESTER LAW, not a taste for expensive
// things. gCombat is quadratic in quality (dps and hp both rise with cost), so
// combat/cost rises with cost. The draw does NOT divide by cost again (production.as
// multiplies gainA by cost and divides it back out), so at 1 the price is
// dps x sqrt(alpha) x hp / cost; the square-law per-metal index would be / cost^2
// (docs/tunables.md TUNE_EARLY_BALL has the Pawn/Centurion arithmetic).
array<float> gUcRaw;
// An anti-air unit is worth its fire at aircraft; the AA role's target holds it to the air we see.
bool WorthVsAir(int d)
{
	return Catalog::gSurfDpsOn && (Catalog::gRole[d] == int(Unit::Role::AA.type));
}
// A weapon that only fires into water reads zero against both surface and air: its damage is the def's whole.
bool WorthWetOnly(int d) { return (Catalog::gSurfT[d] <= 0.01f) && (Catalog::gAirT[d] <= 0.01f) && (Catalog::gDps[d] > 0.f); }
// apex_score_read (12-08 test arm): reach from weapons that deal damage, alpha as one volley, an aircraft's sweep
// beam per pass on one target. Off: the reads before 12-08, exactly.
bool ScoreReadOn() { return ai.GetTunable("apex_score_read", TUNE_SCORE_READ) > 0.f; }
float WorthDps(int d)
{
	if (ScoreReadOn())
		return WorthWetOnly(d) ? Catalog::gScoreDps[d] : (WorthVsAir(d) ? Catalog::gScoreAirDps[d] : Catalog::gScoreSurfDps[d]);
	return WorthWetOnly(d) ? Catalog::gDps[d] : (WorthVsAir(d) ? Catalog::gAirDps[d] : Catalog::gSurfDps[d]);
}
float WorthAlpha(int d)
{
	if (ScoreReadOn())
		return WorthWetOnly(d) ? Catalog::gVolAlpha[d] : (WorthVsAir(d) ? Catalog::gVolAir[d] : Catalog::gVolSurf[d]);
	return WorthWetOnly(d) ? Catalog::gAlpha[d] : (WorthVsAir(d) ? Catalog::gAirAlpha[d] : Catalog::gSurfAlpha[d]);
}
float WorthRange(int d)
{
	if (ScoreReadOn())
		return WorthVsAir(d) ? Catalog::gScoreAirR[d] : Catalog::gScoreLandR[d];
	return WorthVsAir(d) ? Catalog::gAirRange[d] : Catalog::gLandRange[d];
}

float UnitCoreRaw(int d)
{
	WorthMeans();
	if (gWMDps <= 0.f)
		return Catalog::gCombat[d] / Catalog::gCostM[d];
	// Catalog stats over means latched for the game: one answer per def.
	if (int(gUcRaw.length()) <= Catalog::gDefCount) {
		gUcRaw.resize(Catalog::gDefCount + 1);
		for (uint i = 0; i < gUcRaw.length(); ++i)
			gUcRaw[i] = -1.f;
	}
	if (gUcRaw[d] < 0.f)
		gUcRaw[d] = UnitCoreRawCalc(d);
	return gUcRaw[d];
}

float UnitCoreRawCalc(int d)
{
	float v = 1.f;
	const float wDps = ai.GetTunable("apex_worth_dps", TUNE_WORTH_DPS);
	const float wAlpha = ai.GetTunable("apex_worth_alpha", TUNE_WORTH_ALPHA);
	const float wHp = ai.GetTunable("apex_worth_hp", TUNE_WORTH_HP);
	const float wRng = ai.GetTunable("apex_worth_range", TUNE_WORTH_RANGE);
	const float wAoe = ai.GetTunable("apex_worth_aoe", TUNE_WORTH_AOE);
	const float wCost = ai.GetTunable("apex_worth_cost", TUNE_WORTH_COST);
	if (wDps != 0.f)
		v *= pow(WorthDps(d) / gWMDps, wDps);
	if (wAlpha != 0.f)
		v *= pow(WorthAlpha(d) / gWMAlpha, wAlpha);
	if (wHp != 0.f)
		v *= pow(Catalog::gHealth[d] / gWMHp, wHp);
	if (wRng != 0.f)
		v *= pow(WorthRange(d) / gWMRng, wRng);
	// 1 + share, not a bare power: aoe == 0 is a real value for most units and
	// must not zero the product.
	if ((wAoe != 0.f) && (gWMAoe > 0.f))
		v *= pow(1.f + Catalog::gAoe[d] / gWMAoe, wAoe);
	if (wCost != 0.f)
		v /= pow(Catalog::gCostM[d] / gWMCost, wCost);
	return v * PowerMod(d);
}

// A DEF THE MODEL HAS NO EVIDENCE ABOUT IS PRICED AT ITS CLASS, NOT AT ITS
// STATS -- the fallback RecordRatioVs already applies to a matchup with no
// history, moved onto the SCORE, because the record cannot reach a def nobody
// has fought with yet. docs/tunables.md `TUNE_EVIDENCE_SHRINK` has the measurement.
//
// Median and interquartile range, never a mean and a deviation: a mean over a
// population containing the outlier is the outlier's own average, which is the
// argument this file's header already makes about the field means. Both are
// static, so the table is built once.
array<float> gEvidCeil;
array<float> gEvidSig;
bool gEvidStatsOk = false;

void EvidenceStats()
{
	if (gEvidStatsOk)
		return;
	WorthMeans();
	if (gWMDps <= 0.f)
		return;
	gEvidCeil.resize(LC_N);
	gEvidSig.resize(LC_N);
	array<array<float>> byCls(LC_N);
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::ValidId(i) || !Catalog::gAvailable[i] || !WorthScorable(i))
			continue;
		byCls[LineClassOf(i)].insertLast(UnitCoreRaw(i));
	}
	int filled = 0;
	for (int c = 0; c < LC_N; ++c) {
		gEvidCeil[c] = 0.f;
		gEvidSig[c] = 0.f;
		const uint n = byCls[c].length();
		if (n < 8)
			continue;
		byCls[c].sortAsc();
		// IQR / 1.349 is the normal-distribution equivalent of a standard
		// deviation; nothing here is a chosen number.
		const float sig = (byCls[c][(n * 3) / 4] - byCls[c][n / 4]) / 1.349f;
		if (sig <= 0.f)
			continue;
		gEvidCeil[c] = byCls[c][n / 2] + sig;
		gEvidSig[c] = sig;
		++filled;
	}
	// Before LineMeans() can answer, LineClassOf calls everything LC_MID and
	// three of the four buckets are empty -- latching there would fix every
	// class's reference to the one that happened to be filled.
	if (filled >= 2)
		gEvidStatsOk = true;
}

array<float> gEvidKeep;
array<float> gEvidKeepLog;
int gEvidKeepAt = -999999;

float EvidenceShrink(int d, float core)
{
	const float k = ai.GetTunable("apex_evidence_shrink", TUNE_EVIDENCE_SHRINK);
	if ((k <= 0.f) || (core <= 0.f))
		return core;
	EvidenceStats();
	if (!gEvidStatsOk)
		return core;
	if (int(gEvidKeep.length()) <= Catalog::gDefCount) {
		gEvidKeep.resize(Catalog::gDefCount + 1);
		gEvidKeepLog.resize(Catalog::gDefCount + 1);
	}
	if (ai.frame >= gEvidKeepAt + 30 * SECOND) {
		gEvidKeepAt = ai.frame;
		for (int i = 0; i <= Catalog::gDefCount; ++i)
			gEvidKeep[i] = 0.f;   // 0 = not yet answered this window
	}
	float keep = gEvidKeep[d];
	if (keep == 0.f) {
		const int c = LineClassOf(d);
		const float cl = gEvidCeil[c];
		const float sig = gEvidSig[c];
		if ((sig <= 0.f) || (core <= cl)) {
			gEvidKeep[d] = 1.f;   // inside its class's own spread: ordinary
			return core;
		}
		// Evidence is the record's own count -- A-equivalents of metal lost --
		// against the prior the matrix already weighs a matchup by, so a type
		// earns its stats back at exactly the rate the record trusts them.
		const CCircuitDef@ cdef = Catalog::Def(d);
		const float prior = ai.GetTunable("apex_record_prior", TUNE_RECORD_PRIOR);
		const float n = float(ai.RecordCount(cdef, -1));
		const float w = ((n + prior) > 0.f) ? (n / (n + prior)) : 0.f;
		const float over = (core - cl) / sig;
		keep = w + (1.f - w) / (1.f + over);
		keep = 1.f - k * (1.f - keep);
		// Never exactly zero: 0 is the "not answered this window" sentinel, and
		// pow(x, 0.001) is the full collapse to the ceiling anyway.
		if (keep < 0.001f)
			keep = 0.001f;
		if (keep > 1.f)
			keep = 1.f;
		gEvidKeep[d] = keep;
		if (abs(keep - gEvidKeepLog[d]) > 0.02f) {
			gEvidKeepLog[d] = keep;
			AiLog(Factory::T() + "apex: evidence " + cdef.GetName()
				+ " keep=" + formatFloat(keep, "", 0, 3)
				+ " core=" + formatFloat(core, "", 0, 4)
				+ " -> " + formatFloat(cl * pow(core / cl, keep), "", 0, 4)
				+ " ceil=" + formatFloat(cl, "", 0, 4)
				+ " sig=" + formatFloat(sig, "", 0, 4)
				+ " over=" + formatFloat(over, "", 0, 1)
				+ " n=" + int(n) + " cls=" + c);
		}
	}
	if (keep >= 1.f)
		return core;
	const float cl2 = gEvidCeil[LineClassOf(d)];
	if (core <= cl2)
		return core;
	return cl2 * pow(core / cl2, keep);
}

float UnitCore(int d)
{
	return EvidenceShrink(d, UnitCoreRaw(d));
}

// TIER IS NOT STRENGTH. A type is replaced by a higher tier only where that tier holds something better: with
// changed unit stats a basic unit can beat every advanced one, and dropping it for its tier buys the worse army.
array<float> gBestCoreTier;
int gBestCoreTierAt = -999999;
bool BeatsHigherTiers(int d)
{
	if ((gBestCoreTier.length() == 0) || (ai.frame >= gBestCoreTierAt + 30 * SECOND)) {
		gBestCoreTierAt = ai.frame;
		gBestCoreTier.resize(4);
		for (uint t = 0; t < 4; ++t)
			gBestCoreTier[t] = 0.f;
		for (int i = 1; i <= Catalog::gDefCount; ++i) {
			if (!Catalog::ValidId(i) || !Catalog::gAvailable[i] || Catalog::gFlyer[i] || !WorthScorable(i))
				continue;
			const int ti = DefTier(i);
			if ((ti < 1) || (ti > 3))
				continue;
			const float c = UnitCore(i);
			if (c > gBestCoreTier[ti])
				gBestCoreTier[ti] = c;
		}
	}
	const int td = DefTier(d);
	float above = 0.f;
	for (int t = td + 1; t <= 3; ++t) {
		if (gBestCoreTier[t] > above)
			above = gBestCoreTier[t];
	}
	return (above > 0.f) && (UnitCore(d) > above);
}

// CHANGED STATS (tweakdefs / tweakunits set, as the randomizer does): some units come out far above the field, and
// the game is won by massing those. The index is fight value for the same metal, dps x hp / cost^2: flat across the
// standard game (every unit within ~11x of the median), 40x to 2000x for a changed game's best.
int gStatsChanged = -1;
bool StatsChanged()
{
	if (gStatsChanged < 0) {
		gStatsChanged = 0;
		dictionary@ mo = aiSetupMgr.GetModOptions();
		for (int n = 0; (n <= 9) && (gStatsChanged == 0); ++n) {
			const string sfx = (n == 0) ? "" : ("" + n);
			if ((string(mo["tweakdefs" + sfx]).length() > 0) || (string(mo["tweakunits" + sfx]).length() > 0))
				gStatsChanged = 1;
		}
		AiLog("apex: stats-changed t=" + ai.teamId + " " + gStatsChanged);
	}
	return gStatsChanged > 0;
}

// Ground and sea army only: the air line and the answer to air are bought on their own needs.
bool StandoutEligible(int d)
{
	return WorthScorable(d) && !Catalog::gFlyer[d]
		&& (Catalog::gRole[d] != int(Unit::Role::AA.type));
}

float StandoutRaw(int d)
{
	WorthMeans();
	if ((gWMDps <= 0.f) || (gWMCost <= 0.f) || (Catalog::gCostM[d] <= 0.f))
		return 0.f;
	return UnitCoreRaw(d) / (Catalog::gCostM[d] / gWMCost);
}

float gStandMed = 0.f;
// Times the field's median, faded by the bill against what income makes in the unit-afford window.
float StandoutX(int d, float extraBill)
{
	if (!StandoutEligible(d))
		return 0.f;
	if (gStandMed <= 0.f) {
		WorthMeans();
		if (gWMDps <= 0.f)
			return 0.f;
		array<float> v;
		int topD = 0;
		float topS = 0.f;
		for (int i = 1; i <= Catalog::gDefCount; ++i) {
			if (!Catalog::ValidId(i) || !Catalog::gAvailable[i] || !StandoutEligible(i))
				continue;
			const float s = StandoutRaw(i);
			if (s > 0.f)
				v.insertLast(s);
			if (s > topS) {
				topS = s;
				topD = i;
			}
		}
		if (v.length() < 8)
			return 0.f;
		v.sortAsc();
		gStandMed = v[v.length() / 2];
		if (gStandMed <= 0.f)
			return 0.f;
		AiLog("apex: standout-field t=" + ai.teamId + " n=" + v.length()
			+ " top=" + Catalog::Def(topD).GetName() + " x=" + formatFloat(topS / gStandMed, "", 0, 1)
			+ " p90=" + formatFloat(v[v.length() * 9 / 10] / gStandMed, "", 0, 1));
	}
	const float reach = EcoPowerM() * ai.GetTunable("apex_unit_afford_s", TUNE_UNIT_AFFORD_S);
	const float bill = Catalog::gCostM[d] + extraBill;
	if (reach <= bill)
		return 0.f;
	return StandoutRaw(d) / gStandMed * (reach - bill) / reach;
}

int gStandLiveAt = -999999;
array<bool> gStandLogged;
void StandoutNote(int d, float x)
{
	gStandLiveAt = ai.frame;
	if (int(gStandLogged.length()) <= Catalog::gDefCount)
		gStandLogged.resize(Catalog::gDefCount + 1);
	if (!gStandLogged[d]) {
		gStandLogged[d] = true;
		AiLog("apex: standout t=" + ai.teamId + " " + Catalog::Def(d).GetName()
			+ " x=" + formatFloat(x, "", 0, 1) + " cost=" + formatFloat(Catalog::gCostM[d], "", 0, 0)
			+ " hp=" + formatFloat(Catalog::gHealth[d], "", 0, 0));
	}
}
// One of our lines offered a standout within the last 90 seconds.
bool StandoutLive()
{
	return ai.frame < gStandLiveAt + 90 * SECOND;
}

// The best standout the plants we hold already make, and how far a plant we do not hold would lift it.
float gStandOwnBest = 0.f;
int gStandOwnAt = -999999;
float StandoutOwnBest()
{
	if (ai.frame < gStandOwnAt + 10 * SECOND)
		return gStandOwnBest;
	gStandOwnAt = ai.frame;
	float best = 0.f;
	for (int p = 1; p <= Catalog::gDefCount; ++p) {
		if (!Catalog::ValidId(p) || Catalog::gMobile[p] || (Catalog::gBuildsList[p].length() == 0) || !ComAnyHeld(p))
			continue;
		const array<int>@ prods = Catalog::gBuildsList[p];
		for (uint i = 0; i < prods.length(); ++i) {
			if (!Catalog::gAvailable[prods[i]])
				continue;
			const float x = StandoutX(prods[i], 0.f);
			if (x > best)
				best = x;
		}
	}
	gStandOwnBest = best;
	return best;
}
float StandoutPlantPull(int plant)
{
	if (!StatsChanged() || ComAnyHeld(plant))
		return 1.f;
	float best = 0.f;
	int bestD = 0;
	const array<int>@ prods = Catalog::gBuildsList[plant];
	for (uint i = 0; i < prods.length(); ++i) {
		if (!Catalog::gAvailable[prods[i]])
			continue;
		const float x = StandoutX(prods[i], Catalog::gCostM[plant]);
		if (x > best) {
			best = x;
			bestD = prods[i];
		}
	}
	if (best < TUNE_STANDOUT_X)
		return 1.f;
	const float own = StandoutOwnBest();
	const float pull = best / ((own > 1.f) ? own : 1.f);
	if (pull <= 1.f)
		return 1.f;
	if (int(gStandLogged.length()) <= Catalog::gDefCount)
		gStandLogged.resize(Catalog::gDefCount + 1);
	if (!gStandLogged[plant]) {
		gStandLogged[plant] = true;
		AiLog("apex: standout-plant t=" + ai.teamId + " " + Catalog::Def(plant).GetName()
			+ " for " + Catalog::Def(bestD).GetName() + " x=" + formatFloat(best, "", 0, 1)
			+ " own=" + formatFloat(own, "", 0, 1) + " pull=" + formatFloat(pull, "", 0, 1));
	}
	return pull;
}

// ...and with the per-election terms the candidate is judged on. The line
// normalizer uses UnitCore, the candidate uses this, which is what lets the
// ratio exceed 1 -- the same asymmetry the raw gCombat/linePPC pair had.
// WHAT A BODY IS WORTH IN A FIGHT, no metal in it (apexearth: "value himself
// based on what we perceive his power to be from his hp, range, dps, speed...
// and we should value enemies like this too, not based on metal"). The same
// metrics and exponents as UnitCore, minus the cost divisor, times the
// production line's speed term. 1.0 is the game's average mobile combat unit.
float UnitStrength(int d)
{
	WorthMeans();
	if (gWMDps <= 0.f)
		return Catalog::gCombat[d];
	float v = 1.f;
	const float wDps = ai.GetTunable("apex_worth_dps", TUNE_WORTH_DPS);
	const float wAlpha = ai.GetTunable("apex_worth_alpha", TUNE_WORTH_ALPHA);
	const float wHp = ai.GetTunable("apex_worth_hp", TUNE_WORTH_HP);
	const float wRng = ai.GetTunable("apex_worth_range", TUNE_WORTH_RANGE);
	const float wAoe = ai.GetTunable("apex_worth_aoe", TUNE_WORTH_AOE);
	if (wDps != 0.f)
		v *= pow(WorthDps(d) / gWMDps, wDps);
	if (wAlpha != 0.f)
		v *= pow(WorthAlpha(d) / gWMAlpha, wAlpha);
	if (wHp != 0.f)
		v *= pow(Catalog::gHealth[d] / gWMHp, wHp);
	if (wRng != 0.f)
		v *= pow(WorthRange(d) / gWMRng, wRng);
	if ((wAoe != 0.f) && (gWMAoe > 0.f))
		v *= pow(1.f + Catalog::gAoe[d] / gWMAoe, wAoe);
	v *= 1.f + (Catalog::gSpeed[d] / FoeSpeedCap())
			* ai.GetTunable("apex_speed_worth", TUNE_SPEED_WORTH);
	return v * PowerMod(d);
}

// An enemy group's strength: its visible members, each by UnitStrength.
float EnemyGroupStrength(int gi)
{
	float s = 0.f;
	const int n = aiEnemyMgr.GetEnemyGroupUnitCount(gi);
	for (int k = 0; k < n; ++k) {
		const int d = aiEnemyMgr.GetEnemyGroupUnitDef(gi, k);
		if ((d > 0) && (d <= Catalog::gDefCount) && Catalog::gMobile[d]
			&& (Catalog::gPower[d] > 1.f))
			s += UnitStrength(d);
	}
	return s;
}

// Strength per metal on each side, so a metal comparison becomes a strength
// one (apexearth: "compare strength"). A side with nothing fielded reads
// as the other side's quality, and both empty leaves the metal ratio alone.
int gQualAt = -1;
float gFoeQual = 0.f;
float gOurQual = 0.f;
bool QualityDef(int d)
{
	return (d > 0) && (d <= Catalog::gDefCount) && Catalog::gMobile[d]
		&& !Catalog::gBuilder[d] && (Catalog::gPower[d] > 1.f)
		&& (Catalog::gCostM[d] > 0.f);
}
void UpdateQuality()
{
	if (ai.frame - gQualAt < 5 * SECOND)
		return;
	gQualAt = ai.frame;
	float oS = 0.f, oM = 0.f;
	const array<int>@ _own49 = OwnedDefs();
	for (uint _oi49 = 0; _oi49 < _own49.length(); ++_oi49) {
		const uint d = uint(_own49[_oi49]);
		if ((gOwnCount[d] <= 0) || !QualityDef(int(d)))
			continue;
		oS += float(gOwnCount[d]) * UnitStrength(int(d));
		oM += float(gOwnCount[d]) * Catalog::gCostM[d];
	}
	float fS = 0.f, fM = 0.f;
	const int nG = aiEnemyMgr.GetEnemyGroupCount();
	for (int gi = 0; gi < nG; ++gi) {
		const int n = aiEnemyMgr.GetEnemyGroupUnitCount(gi);
		for (int k = 0; k < n; ++k) {
			const int d = aiEnemyMgr.GetEnemyGroupUnitDef(gi, k);
			if (!QualityDef(d))
				continue;
			fS += UnitStrength(d);
			fM += Catalog::gCostM[d];
		}
	}
	gOurQual = (oM > 0.f) ? oS / oM : 0.f;
	gFoeQual = (fM > 0.f) ? fS / fM : 0.f;
	if (gOurQual <= 0.f)
		gOurQual = (gFoeQual > 0.f) ? gFoeQual : 1.f;
	if (gFoeQual <= 0.f)
		gFoeQual = gOurQual;
}
float FoeQualityM() { UpdateQuality(); return gFoeQual; }
float OurQualityM() { UpdateQuality(); return gOurQual; }
// theirs/ours as strength, from the two metal totals.
float StrRatio(float theirsM, float oursM)
{
	if (theirsM <= 0.f)
		return 0.f;
	if (oursM <= 1.f)
		return 1e6f;
	return (theirsM * FoeQualityM()) / (oursM * OurQualityM());
}

// The hold multiplier, live only while ground is being lost; the tunable
// reaches every def the way apex_worth_<name> does.
array<float> gHoldMod;
float HoldModOf(int d)
{
	if (!(Military::LosingGround() || Military::BaseContested()))
		return 1.f;
	if (int(gHoldMod.length()) <= Catalog::gDefCount)
		gHoldMod.resize(Catalog::gDefCount + 1);
	if (gHoldMod[d] > 0.f)
		return gHoldMod[d];
	const string nm = Catalog::Def(d).GetName();
	const float v = ai.GetTunable("apex_hold_" + nm, UnitHoldMod(nm));
	gHoldMod[d] = (v > 0.f) ? v : 1.f;
	return gHoldMod[d];
}

float UnitPPC(int d)
{
	const float tCore = UnitCore(d);
	const float tWmod = WorthModOf(d);
	const float tHold = HoldModOf(d);
	float v = tCore * tWmod * tHold;
	// REACH IS ONLY WORTH WHAT SOMETHING ELSE IS ABSORBING (apexearth: "low HP
	// units with more range... on their own they're garbage"). Scaled by the
	// share of our line that can stand in front, so reach pays exactly as much
	// as we have shield to buy it with.
	const float tShield = ShieldShare();
	const float tRange = 1.f + (WorthRange(d) / gWMRng)
			* ai.GetTunable("apex_range_worth", TUNE_RANGE_WORTH) * tShield;
	v *= tRange;
	float tHpDisc = 1.f, tSafe = 0.f;
	// STANDOFF SURVIVABILITY: hit points are only worth paying for by a unit
	// that can actually be shot. apexearth 2026-08-30: "we outrange most of
	// what can shoot back at us and we have the speed to stay far enough
	// away... make HP matter less when range is higher."
	//
	// EXPOSURE is the share of the armed mobile field that can reach us, after
	// allowing for the two ways of not being reached: outrunning what outranges
	// us, or standing behind something that absorbs. PfOutrangedFrac is read
	// off the game's own range distribution, so the pivot is where the units
	// actually are and not a mean anybody chose.
	//
	// Applied in UnitPPC, NOT UnitCore. UnitCore normalises the line, so a
	// change there moves the candidate and the yardstick together -- three
	// attempts at this on 2026-08-30 did exactly that, and the last one took
	// reach from 0.19 to 0.03 of the army while tanks went to 0.65, because
	// scaling the hp EXPONENT by range hands the biggest bonus to whoever owns
	// the most hit points, which is the short-range brawlers. This form can
	// only ever DISCOUNT the hp term UnitCore already charged: at full exposure
	// it changes nothing at all.
	{
		const float wHp = ai.GetTunable("apex_worth_hp", TUNE_WORTH_HP);
		const float relHp = (gWMHp > 0.f) ? (Catalog::gHealth[d] / gWMHp) : 0.f;
		if ((wHp != 0.f) && (relHp > 0.f)) {
			float keep = ShieldShare();
			const float cap = FoeSpeedCap();
			if (cap > 1.f) {
				const float sp = Catalog::gSpeed[d] / cap;
				if (sp > keep)
					keep = (sp > 1.f) ? 1.f : sp;
			}
			float safe = PfOutrangedFrac(d) * keep;
			if (safe > 1.f)
				safe = 1.f;
			// ONLY A DISCOUNT, WHICH IS WHAT THE NOTE ABOVE ALREADY CLAIMS THIS
			// IS: "This form can only ever DISCOUNT the hp term UnitCore already
			// charged". That holds for relHp > 1 and inverts below it -- pow()
			// of a number under one is under one, and dividing by it MULTIPLIES.
			// So a unit with below-average hit points was not merely forgiven
			// its fragility, it was paid for it, and the bonus grew with speed
			// because `keep` rises with speed.
			//
			// Measured 2026-09-08 from a standing T2 bot lab, both units
			// available: Platypus (260m, 1170hp, speed 90) scored p=10.956
			// against Fatboy (1400m, 7800hp, speed 30) at p=0.120 -- 91x --
			// while their RAW power per metal is 0.034 against 0.029, a factor
			// of 1.2. apexearth: a Fatboy would have beaten them easily, but we
			// made one Hound and then a Platypus, which is useless here.
			tSafe = safe;
			if ((safe > 0.f) && (relHp > 1.f)) {
				tHpDisc = pow(relHp, wHp * safe);
				v /= tHpDisc;
			}
		}
	}
	const float tOut = OutrangeMul(d);
	v *= tOut;
	const float tFoeT = FoeTierMul(d);
	v *= tFoeT;
	const float tOwnT = OwnTierMul(d);
	v *= tOwnT;
	const float tRec = RecordMul(d);
	v *= tRec;
	WorthTermsLog(d, tCore, tWmod, tHold, tShield, tRange, tSafe, tHpDisc, tOut, tFoeT, tOwnT, tRec, v);
	return v;
}

// Every factor of one def's UnitPPC, from the call that just computed them: first call, then every 5 min per def.
// The core's own factors are re-derived from catalog stats and the latched means only (no cached state is read
// or refreshed), so the line moves nothing.
array<int> gWtLogAt;
void WorthTermsLog(int d, float core, float wmod, float hold, float shield, float rng, float safe, float hpDisc,
	float outM, float foeT, float ownT, float rec, float ppc)
{
	if (int(gWtLogAt.length()) <= Catalog::gDefCount) {
		gWtLogAt.resize(uint(Catalog::gDefCount + 1));
		for (uint i = 0; i < gWtLogAt.length(); ++i)
			gWtLogAt[i] = -999999;
	}
	if (ai.frame < gWtLogAt[d] + 300 * SECOND)
		return;
	gWtLogAt[d] = ai.frame;
	string s = Factory::T() + "apex: worth-terms t=" + ai.teamId + " def=" + Catalog::Def(d).GetName()
		+ " ppc=" + formatFloat(ppc, "", 0, 4) + " core=" + formatFloat(core, "", 0, 4);
	if (gWMDps > 0.f) {
		const float raw = (gUcRaw.length() > uint(d)) ? gUcRaw[d] : -1.f;
		const float wDps = ai.GetTunable("apex_worth_dps", TUNE_WORTH_DPS);
		const float wAlpha = ai.GetTunable("apex_worth_alpha", TUNE_WORTH_ALPHA);
		const float wHp = ai.GetTunable("apex_worth_hp", TUNE_WORTH_HP);
		const float wRng = ai.GetTunable("apex_worth_range", TUNE_WORTH_RANGE);
		const float wAoe = ai.GetTunable("apex_worth_aoe", TUNE_WORTH_AOE);
		const float wCost = ai.GetTunable("apex_worth_cost", TUNE_WORTH_COST);
		const float fD = (wDps != 0.f) ? pow(WorthDps(d) / gWMDps, wDps) : 1.f;
		const float fA = (wAlpha != 0.f) ? pow(WorthAlpha(d) / gWMAlpha, wAlpha) : 1.f;
		const float fH = (wHp != 0.f) ? pow(Catalog::gHealth[d] / gWMHp, wHp) : 1.f;
		const float fR = (wRng != 0.f) ? pow(WorthRange(d) / gWMRng, wRng) : 1.f;
		const float fO = ((wAoe != 0.f) && (gWMAoe > 0.f)) ? pow(1.f + Catalog::gAoe[d] / gWMAoe, wAoe) : 1.f;
		const float fC = (wCost != 0.f) ? 1.f / pow(Catalog::gCostM[d] / gWMCost, wCost) : 1.f;
		s += " raw=" + formatFloat(raw, "", 0, 4) + " evid=" + formatFloat((raw > 0.f) ? core / raw : 0.f, "", 0, 3)
			+ " | dps=" + formatFloat(WorthDps(d), "", 0, 1) + "/" + formatFloat(gWMDps, "", 0, 1) + "^" + formatFloat(wDps, "", 0, 2)
			+ "=" + formatFloat(fD, "", 0, 3)
			+ " alpha=" + formatFloat(WorthAlpha(d), "", 0, 1) + "/" + formatFloat(gWMAlpha, "", 0, 1) + "^" + formatFloat(wAlpha, "", 0, 2)
			+ "=" + formatFloat(fA, "", 0, 3)
			+ " hp=" + formatFloat(Catalog::gHealth[d], "", 0, 0) + "/" + formatFloat(gWMHp, "", 0, 0) + "^" + formatFloat(wHp, "", 0, 2)
			+ "=" + formatFloat(fH, "", 0, 3)
			+ " range=" + formatFloat(WorthRange(d), "", 0, 0) + "/" + formatFloat(gWMRng, "", 0, 0) + "^" + formatFloat(wRng, "", 0, 2)
			+ "=" + formatFloat(fR, "", 0, 3)
			+ " aoe=" + formatFloat(Catalog::gAoe[d], "", 0, 0) + "/" + formatFloat(gWMAoe, "", 0, 0) + "^" + formatFloat(wAoe, "", 0, 2)
			+ "=" + formatFloat(fO, "", 0, 3)
			+ " cost=" + formatFloat(Catalog::gCostM[d], "", 0, 0) + "/" + formatFloat(gWMCost, "", 0, 0) + "^" + formatFloat(wCost, "", 0, 2)
			+ "=" + formatFloat(fC, "", 0, 3)
			+ " powmod=" + formatFloat(PowerMod(d), "", 0, 3);
	}
	s += " | wmod=" + formatFloat(wmod, "", 0, 3) + " hold=" + formatFloat(hold, "", 0, 3)
		+ " rangeT=" + formatFloat(rng, "", 0, 3) + " shield=" + formatFloat(shield, "", 0, 3)
		+ " hpdisc=" + formatFloat(hpDisc, "", 0, 3) + " safe=" + formatFloat(safe, "", 0, 3)
		+ " outr=" + formatFloat(outM, "", 0, 3) + " foeT=" + formatFloat(foeT, "", 0, 3)
		+ " ownT=" + formatFloat(ownT, "", 0, 3) + " rec=" + formatFloat(rec, "", 0, 3)
		+ " | vsAir=" + (WorthVsAir(d) ? 1 : 0) + " wet=" + (WorthWetOnly(d) ? 1 : 0)
		+ " fly=" + (Catalog::gFlyer[d] ? 1 : 0) + " surfDps=" + formatFloat(Catalog::gSurfDps[d], "", 0, 1)
		+ " allDps=" + formatFloat(Catalog::gDps[d], "", 0, 1) + " airDps=" + formatFloat(Catalog::gAirDps[d], "", 0, 1)
		+ " surfAlpha=" + formatFloat(Catalog::gSurfAlpha[d], "", 0, 1) + " speed=" + formatFloat(Catalog::gSpeed[d], "", 0, 0)
		+ " combat=" + formatFloat(Catalog::gCombat[d], "", 0, 2) + " tier=" + DefTier(d);
	AiLog(s);
}

// THE TRACK RECORD (apexearth 2026-09-16): a type is bought at what it
// has actually traded, not what its stats promise -- a ranking around the
// army's mean, never a ban (the prior in the DLL keeps the floor at
// prior/(prior+window)). Fodder is bought to die and fighters are always
// needed, so neither is judged.
//
// READ AGAINST WHAT THEY FIELD (apexearth 2026-09-19: "if the enemy has
// Tzars or Fatboys ... I shouldn't be building weak short-range units").
// The DLL keeps one bucket per (our type, what killed it) and weights them
// by the enemy attackers it currently knows of, by metal; a matchup with no
// deaths of its own reads as its killer's tier, then as the pool. The tier
// table is pushed once so the DLL can do that fallback.
// A TANK IS JUDGED AS A TANK (apexearth 2026-09-19: "it's supposed to take
// more damage, it's supposed to have a lower damage efficiency"). The bar a
// type must clear is what its own line class measurably achieves -- the
// deaths-weighted record of every scorable def in the class, shrunk toward
// 1 by the prior -- capped at 1 so dealing its own health is still the
// ceiling. Recomputed every 30 s.
array<float> gRecordBar;   // sized on first use: army.as's LC_N is declared later
int gRecordBarAt = -1;
float RecordBar(int cls)
{
	if (gRecordBar.length() == 0) {
		gRecordBar.resize(LC_N);
		for (int c = 0; c < LC_N; ++c)
			gRecordBar[c] = 1.f;
	}
	if ((gRecordBarAt >= 0) && (ai.frame < gRecordBarAt + 30 * SECOND))
		return gRecordBar[cls];
	gRecordBarAt = ai.frame;
	const float prior = ai.GetTunable("apex_record_prior", TUNE_RECORD_PRIOR);
	array<float> num(LC_N, prior), den(LC_N, prior);
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::ValidId(i) || !Catalog::gAvailable[i] || !WorthScorable(i))
			continue;
		const CCircuitDef@ cd = Catalog::Def(i);
		const int n = ai.RecordCount(cd, -1);
		if (n <= 0)
			continue;
		const int c = LineClassOf(i);
		num[c] += float(n) * ai.RecordRatio(cd, -1);
		den[c] += float(n);
	}
	for (int c = 0; c < LC_N; ++c) {
		const float b = num[c] / den[c];
		gRecordBar[c] = (b < 1.f) ? b : 1.f;
	}
	return gRecordBar[cls];
}

// THE RECORD RANKS, IT DOES NOT SHRINK THE ARMY. A raw discount lowers a
// unit's worth, and worth is what army wants bid against economy and
// defence with -- measured 2026-09-20, 20 paired games: army metal -15%,
// metal -10%, D% worse in 16 of 20. So every multiplier is divided by the
// mean over the buildable army (recomputed every 30 s): the average price
// is unchanged and only the order moves.
float gRecordMean = 1.f;
int gRecordMeanAt = -1;
// Fighters, and ground AA that cannot shoot the ground: killed by ground units it
// could never hit, its dealt/health read "losing" and dropped every flak truck
// and Archangel from the candidate list after the first death.
bool AirOnlyAA(int d)
{
	const CCircuitDef@ cdef = Catalog::Def(d);
	if ((cdef is null) || !cdef.IsRoleAny(Unit::Role::AA.mask))
		return false;
	return cdef.IsAbleToFly() || (Catalog::gSurfT[d] <= 0.01f);
}

float RecordRaw(int d)
{
	const CCircuitDef@ cdef = Catalog::Def(d);
	if (AirOnlyAA(d))   // fodder is judged too (his 10-13): a Rover trades like anything else
		return 1.f;
	const float bar = RecordBar(LineClassOf(d));
	// Uncapped (apexearth 2026-09-20: "we would prefer to try to use the
	// better units"): a type trading above its class bar prices above 1,
	// and the mean below holds the army's total worth where it was.
	return ai.RecordRatioMix(cdef) / ((bar > 0.01f) ? bar : 1.f);
}

float RecordMean()
{
	if ((gRecordMeanAt >= 0) && (ai.frame < gRecordMeanAt + 30 * SECOND))
		return gRecordMean;
	gRecordMeanAt = ai.frame;
	float sum = 0.f;
	int n = 0;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::ValidId(i) || !Catalog::gAvailable[i] || !WorthScorable(i))
			continue;
		sum += RecordRaw(i);
		++n;
	}
	gRecordMean = (n > 0) ? (sum / float(n)) : 1.f;
	if (gRecordMean < 0.05f)
		gRecordMean = 0.05f;
	return gRecordMean;
}

// apex-patch (local) 125: THE RECORD PER METAL (user 2026-12-18: "Judge per metal"; spec docs/superpowers/specs/
// 2026-12-18-apex-record-per-metal-design.md). The DLL's ratio is damage dealt over the unit's own health, which
// prices a 3x sniper and a 0.68x Titan by armour, not by the metal's worth. Times health over metal cost it is
// damage per metal. Only RecordMul reads it; RecordRaw keeps its scale for the :losing rule and the plant check.
// -1 = no record (no deaths, or no cost).
float RecordPM(int d)
{
	const CCircuitDef@ cdef = Catalog::Def(d);
	if ((cdef is null) || (Catalog::gCostM[d] < 1.f) || (ai.RecordCount(cdef, -1) <= 0))
		return -1.f;
	return ai.RecordRatioMix(cdef) * Catalog::gHealth[d] / Catalog::gCostM[d];
}
float gRecordPMMean = 1.f;
int gRecordPMMeanAt = -1;
// The mean over the buildable army that has a record (30 s), so the army's average price is unchanged.
float RecordPMMean()
{
	if ((gRecordPMMeanAt >= 0) && (ai.frame < gRecordPMMeanAt + 30 * SECOND))
		return gRecordPMMean;
	gRecordPMMeanAt = ai.frame;
	float pmSum = 0.f;
	int pmN = 0;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::ValidId(i) || !Catalog::gAvailable[i] || !WorthScorable(i) || AirOnlyAA(i))
			continue;
		const float pmI = RecordPM(i);
		if (pmI < 0.f)
			continue;
		pmSum += pmI;
		++pmN;
	}
	gRecordPMMean = (pmN > 0) ? (pmSum / float(pmN)) : 1.f;
	if (gRecordPMMean < 0.001f)
		gRecordPMMean = 0.001f;
	return gRecordPMMean;
}

bool gRecordTiersSet = false;
array<float> gRecordMulLast;
float RecordMul(int d)
{
	if (ai.GetTunable("apex_record_bite", TUNE_RECORD_BITE) <= 0.f)
		return 1.f;
	const CCircuitDef@ cdef = Catalog::Def(d);
	if (AirOnlyAA(d))
		return 1.f;
	if (!gRecordTiersSet) {
		gRecordTiersSet = true;
		for (int i = 1; i <= Catalog::gDefCount; ++i)
			if (Catalog::ValidId(i))
				ai.RecordSetTier(Catalog::Def(i), DefTier(i));
	}
	const float bar = RecordBar(LineClassOf(d));
	const float rmPM = RecordPM(d);   // apex-patch (local) 125
	const bool rmPMOn = ai.GetTunable("apex_record_per_metal", TUNE_RECORD_PER_METAL) > 0.f;
	const float m = !rmPMOn ? (RecordRaw(d) / RecordMean()) : ((rmPM < 0.f) ? 1.f : (rmPM / RecordPMMean()));
	// The proof that the record reaches a price: logged when it moves.
	if (int(gRecordMulLast.length()) <= Catalog::gDefCount)
		gRecordMulLast.resize(Catalog::gDefCount + 1);
	if ((gRecordMulLast[d] == 0.f) ? (abs(m - 1.f) > 0.05f) : (abs(m - gRecordMulLast[d]) > 0.05f)) {
		gRecordMulLast[d] = m;
		AiLog(Factory::T() + "apex: record-mul " + cdef.GetName() + " " + formatFloat(m, "", 0, 2)
			+ " raw=" + formatFloat(RecordRaw(d), "", 0, 2) + " mean=" + formatFloat(gRecordMean, "", 0, 2)
			+ " bar=" + formatFloat(bar, "", 0, 2) + " cls=" + LineClassOf(d)
			+ " pooled=" + formatFloat(ai.RecordRatio(cdef, -1), "", 0, 2)
			+ " n=" + ai.RecordCount(cdef, -1)
			+ " t1=" + formatFloat(ai.RecordRatio(cdef, 1), "", 0, 2)
			+ " t2=" + formatFloat(ai.RecordRatio(cdef, 2), "", 0, 2)
			+ " t3=" + formatFloat(ai.RecordRatio(cdef, 3), "", 0, 2)
			+ " pm=" + formatFloat(rmPM, "", 0, 3) + " pmMean=" + formatFloat(RecordPMMean(), "", 0, 3));
	}
	return m;
}

// The cheapest measurement there is: what the current exponents actually rank,
// before a single game is spent finding out. apex_worth_diag=1 prints the
// exponents once; 2 also dumps every scorable def, sorted.
bool gWorthDiagDone = false;
void WorthDiag()
{
	const float lvl = ai.GetTunable("apex_worth_diag", TUNE_WORTH_DIAG);
	if ((lvl < 1.f) || gWorthDiagDone)
		return;
	WorthMeans();
	if (gWMDps <= 0.f)
		return;
	gWorthDiagDone = true;
	AiLog("apex: worth t=" + ai.teamId
		+ " dps=" + formatFloat(ai.GetTunable("apex_worth_dps", TUNE_WORTH_DPS), "", 0, 2)
		+ " alpha=" + formatFloat(ai.GetTunable("apex_worth_alpha", TUNE_WORTH_ALPHA), "", 0, 2)
		+ " hp=" + formatFloat(ai.GetTunable("apex_worth_hp", TUNE_WORTH_HP), "", 0, 2)
		+ " rng=" + formatFloat(ai.GetTunable("apex_worth_range", TUNE_WORTH_RANGE), "", 0, 2)
		+ " aoe=" + formatFloat(ai.GetTunable("apex_worth_aoe", TUNE_WORTH_AOE), "", 0, 2)
		+ " cost=" + formatFloat(ai.GetTunable("apex_worth_cost", TUNE_WORTH_COST), "", 0, 2)
		+ " | means dps=" + formatFloat(gWMDps, "", 0, 1)
		+ " alpha=" + formatFloat(gWMAlpha, "", 0, 1)
		+ " hp=" + formatFloat(gWMHp, "", 0, 0)
		+ " rng=" + formatFloat(gWMRng, "", 0, 0)
		+ " aoe=" + formatFloat(gWMAoe, "", 0, 1)
		+ " cost=" + formatFloat(gWMCost, "", 0, 0));
	if (lvl < 2.f)
		return;
	// Insertion sort into a bounded top list: the full field is ~250 defs and
	// only the head of the ranking answers "would this arm prefer a Tzar".
	array<int> top;
	array<float> topV;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !WorthScorable(d))
			continue;
		const float s = UnitCore(d) * WorthModOf(d) * HoldModOf(d);
		uint at = topV.length();
		for (uint i = 0; i < topV.length(); ++i) {
			if (s > topV[i]) {
				at = i;
				break;
			}
		}
		if (at >= 40)
			continue;
		top.insertAt(at, d);
		topV.insertAt(at, s);
		if (top.length() > 40) {
			top.removeLast();
			topV.removeLast();
		}
	}
	for (uint i = 0; i < top.length(); ++i) {
		const int d = top[i];
		AiLog("apex: worth-rank " + (i + 1) + " " + Catalog::Def(d).GetName()
			+ " core=" + formatFloat(topV[i], "", 0, 4)
			+ " m=" + formatFloat(Catalog::gCostM[d], "", 0, 0)
			+ " dps=" + formatFloat(Catalog::gSurfDps[d], "", 0, 1)
			+ " alpha=" + formatFloat(Catalog::gSurfAlpha[d], "", 0, 0)
			+ " hp=" + formatFloat(Catalog::gHealth[d], "", 0, 0)
			+ " rng=" + formatFloat(Catalog::gLandRange[d], "", 0, 0)
			+ " aoe=" + formatFloat(Catalog::gAoe[d], "", 0, 0));
	}
}

}  // namespace Market
