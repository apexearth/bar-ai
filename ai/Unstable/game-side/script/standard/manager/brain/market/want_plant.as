namespace Market {
// A RETIREMENT IS A DECISION, NOT A VACANCY: a def we retire keeps a discount
// for a window, so the market cannot re-buy what it just reclaimed. Set at
// reclaim EXECUTION and only for the OBSOLETE proposer -- eating a wall that
// pens a unit says nothing about wanting the def again.
array<int> gDefRetiredAt;
void NoteDefRetired(int d)
{
	// resize() zero-fills, so 0 is the "never retired" sentinel.
	if (int(gDefRetiredAt.length()) <= Catalog::gDefCount)
		gDefRetiredAt.resize(uint(Catalog::gDefCount + 1));
	if ((d > 0) && (d < int(gDefRetiredAt.length())))
		gDefRetiredAt[d] = (ai.frame > 0) ? ai.frame : 1;
}
float RetiredDefMul(int d)
{
	if ((d <= 0) || (d >= int(gDefRetiredAt.length()))
		|| (gDefRetiredAt[d] <= 0))
		return 1.f;
	// A DEF WE RETIRED AS OBSOLETE IS NOT BOUGHT WHILE IT STILL IS (apexearth
	// 2026-09-14: "We keep making the same obsolete buildings we've
	// reclaimed... if it is obsolete we shouldn't be making it, need some
	// buffer in there so we aren't flipflopping"). A discount in a
	// proportional draw still wins its share; the bar is the dwarf test the
	// retirement itself ran, so it lifts only when the thing stops being
	// obsolete. The window discount below stays for everything else.
	if (((Catalog::gMakeE[d] > 0.f) && (GenObsoleteOnArrival(d) || RecycleFor(d)))   // apex-patch (local) 232
		|| ((Catalog::gConvCapacity[d] > 0.f) && ConvObsoleteOnArrival(d)))
		return 0.f;
	const float win = ai.GetTunable("apex_replant_window_s", TUNE_REPLANT_WINDOW_S);
	if (float(ai.frame - gDefRetiredAt[d]) >= win * float(SECOND))
		return 1.f;
	return ai.GetTunable("apex_replant_discount", TUNE_REPLANT_DISCOUNT);
}

// Geothermal: same shape as mex -- a def that must stand on its own spot.
Want@ ProposeGeo(CCircuitUnit@ unit)
{
	Want w;
	const int uid = int(unit.circuitDef.id);
	int geoId = -1;
	const array<int>@ builds = Catalog::BuildsOf(uid);
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || !Catalog::gNeedGeo[d])
			continue;
		if ((geoId < 0) || (Catalog::gMakeE[d] > Catalog::gMakeE[geoId]))
			geoId = d;
	}
	if (geoId < 0)
		return w;
	// A geo is paid for in ENERGY (armgeo: 13,000 E): stalled, it waits until
	// our income could pay that within its own build (as ProposeEnergy's rungs).
	if (HardEStall() && (Catalog::gCostE[geoId]
			> Eco::EInc() * Catalog::BuildSecondsAt(geoId, EffBP(Catalog::gBuildPower[uid]))))
		return w;
	const AIFloat3 here = unit.GetPos(ai.frame);
	const int spot = aiEconomyMgr.FindOpenGeoSpot(unit, here);
	if (spot < 0)
		return w;
	const AIFloat3 pos = aiEconomyMgr.GetGeoSpotPos(spot);
	if (EcoFar(pos) || (Front::FoeKnown() && Builder::PastFront(pos)))
		return w;
	const float speed = Catalog::gSpeed[uid];
	const float walkSec = (speed > 1.f) ? (here.distance2D(pos) / speed) : 60.f;
	const float geoSec = Catalog::BuildSecondsAt(geoId, EffBP(Catalog::gBuildPower[uid]));
	// Only the share anything would use: a vent on top of a wasted band makes
	// no metal either (see ERealizeShare).
	const float gain = Catalog::gMakeE[geoId] * EPriceAt(geoSec)
			* ERealizeShare(Catalog::gMakeE[geoId], geoSec);
	w.kind = WK_GEO;
	@w.def = Catalog::Def(geoId);
	w.pos = pos;
	w.spotId = spot;
	// a vent is a generator: its time is a horizon share, as every energy rung's is (TUNE_ECO_HORIZON)
	ValueOf(geoId, gain, walkSec, Catalog::gBuildPower[uid], w, true, 0.f, EcoHorizonOn() || EcoReturnOn());
	return w;
}

// A plant's output discounts by its own LATENCY (same law as EPriceAt):
// horizon/(horizon+latency), where latency is lab-build + con-build. This is
// what makes the natural opening (mex, mex, solar, THEN lab) emerge with no
// scripted order -- at frame zero the lab's 70s halves it below the mex.
float PipeLatencySec(int plantId, float askerBP)
{
	const float labSec = Catalog::BuildSecondsAt(plantId, EffBP(askerBP));
	float conSec = 45.f;
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		if (Catalog::gMobile[prods[p]] && Catalog::gBuilder[prods[p]]) {
			const float cs = Catalog::BuildSecondsAt(prods[p],
					Catalog::gBuildPower[plantId]);
			if (cs < conSec)
				conSec = cs;
		}
	}
	return labSec + conSec;
}

float PipeLatencyMult(int plantId, float askerBP)
{
	const float H = ai.GetTunable("apex_pipe_latency_h", TUNE_PIPE_LATENCY_H);
	const float h = (H > 1.f) ? H : 60.f;
	return h / (h + PipeLatencySec(plantId, askerBP));
}

// BUILD POWER PER SECOND OF LINE TIME: the con half priced every line as if
// it filled the gap at one rate, and an air line delivers 55 BP per 50 s where
// a bot lab delivers 75 per 22 (measured: air openings on every wet map,
// bought for the reach of cons that arrive at a third of the rate).
float PipeRate(int plantId)
{
	float best = 0.f;
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		const int pd = prods[p];
		if (!Catalog::gMobile[pd] || !Catalog::gBuilder[pd])
			continue;
		const float sec = Catalog::BuildSecondsAt(pd, Catalog::gBuildPower[plantId]);
		const float r = Catalog::gBuildPower[pd] / ((sec > 1.f) ? sec : 1.f);
		if (r > best)
			best = r;
	}
	return best;
}

// Relative to the best line the ASKER could start: the catalog's "tier" is
// config-attributed and puts the hard-variant plants and lootbox nanos
// beside a bot lab.
array<float> gAskRate;

float PipeRateMul(int plantId, int askerDef)
{
	if (int(gAskRate.length()) <= Catalog::gDefCount) {
		gAskRate.resize(Catalog::gDefCount + 1);
		for (uint i = 0; i < gAskRate.length(); ++i)
			gAskRate[i] = -1.f;
	}
	if (gAskRate[askerDef] < 0.f) {
		float best = 0.f;
		string row = "";
		const array<int>@ builds = Catalog::BuildsOf(askerDef);
		for (uint i = 0; i < builds.length(); ++i) {
			const int d = builds[i];
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
				|| Catalog::gFloater[d] || Catalog::gSub[d]
				|| (Catalog::gBuildsList[d].length() == 0))
				continue;   // a plant that stands in water is no land line's peer
			const float r = PipeRate(d);
			if (r > best)
				best = r;
			row += " " + Catalog::Def(d).GetName() + "=" + formatFloat(r, "", 0, 2);
		}
		if (best <= 0.f)
			return 1.f;   // never cache a zero
		gAskRate[askerDef] = best;
		AiLog("apex: pipe-rate t=" + ai.teamId + " " + Catalog::Def(askerDef).GetName()
			+ " best=" + formatFloat(best, "", 0, 2) + row);
	}
	const float m = PipeRate(plantId) / gAskRate[askerDef];
	return (m > 1.f) ? 1.f : m;
}

// Real water share, the same bar amphib capability is priced against: the
// engine's water flag trips on a pond, which must not buy a shipyard.
bool MapHasWater()
{
	if (aiTerrainMgr.IsWaterAVoid())
		return false;
	float lp = aiTerrainMgr.GetLandPercent();
	if (lp <= 1.5f)
		lp *= 100.f;   // scale-proof: fraction or percent
	return lp <= 100.f - ai.GetTunable("apex_water_pct", TUNE_WATER_PCT);
}

// A floating plant needs water it can actually stand in, within the same
// radius the rear prices every other build against. FindBuildSiteNear is not
// free and this is asked per builder election, so it is cached; an off-map
// result means no reachable water.
AIFloat3 gWetPlantSite(-1.f, 0.f, -1.f);
int gNextWetCheck = 149;   // phase offset -- see AiUpdate lockstep note

int gNextLakeLog = 0;
AIFloat3 WetPlantSite(CCircuitDef@ plant, const AIFloat3& in anchor)
{
	if (ai.frame < gNextWetCheck)
		return gWetPlantSite;
	gNextWetCheck = ai.frame + 10 * SECOND;
	const float near = BaseR() /* apex-patch (local) 150 */;
	const float nearS = (near < 2.f * ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH)) ? near : 2.f * ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH);   // apex-patch (local) 150: the engine's search stays as it was
	const AIFloat3 wet = ai.FindBuildSiteNear(plant, anchor, nearS);
	gWetPlantSite = (OnMap(wet) && (wet.distance2D(anchor) <= near) && FoeSailsTo(wet))
			? wet : AIFloat3(-1.f, 0.f, -1.f);
	if (OnMap(gWetPlantSite) || !OnMap(wet))
		return gWetPlantSite;
	// The nearest water is a lake no enemy hull reaches: other water in reach.
	float bestD = 0.f;
	for (int k = 0; k < 8; ++k) {
		const float a = float(k) * 0.7853982f;
		const AIFloat3 probe(anchor.x + cos(a) * nearS * 0.6f, 0.f,
				anchor.z + sin(a) * nearS * 0.6f);
		if (!OnMap(probe))
			continue;
		const AIFloat3 w2 = ai.FindBuildSiteNear(plant, probe, nearS * 0.6f);
		if (!OnMap(w2) || (w2.distance2D(anchor) > near) || !FoeSailsTo(w2))
			continue;
		const float dd = w2.distance2D(anchor);
		if (!OnMap(gWetPlantSite) || (dd < bestD)) {
			gWetPlantSite = w2;
			bestD = dd;
		}
	}
	if (!OnMap(gWetPlantSite) && (ai.frame >= gNextLakeLog)) {
		gNextLakeLog = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: lake-yard refused t=" + ai.teamId
			+ " at=" + int(wet.x) + "," + int(wet.z));
	}
	return gWetPlantSite;
}

// ...and the water THIS ASKER can build from: the nearest wet site is the
// deep side of a beach a bot con cannot stand on, so the ring around the
// anchor is asked for a shore it can (the veto's own test, per asker).
array<AIFloat3> gWetSiteFor;
array<int> gWetSiteAt;
// the last frame a constructor other than the commander had a yard site it can reach
int gWetOtherAt = 0;
// ...and the last frame one asked and found none
int gWetOtherFailAt = 0;

AIFloat3 WetPlantSiteFor(CCircuitDef@ plant, const AIFloat3& in anchor,
		int askerDef, const AIFloat3& in here)
{
	if (int(gWetSiteFor.length()) <= Catalog::gDefCount) {
		gWetSiteFor.resize(Catalog::gDefCount + 1);
		gWetSiteAt.resize(Catalog::gDefCount + 1);
		for (uint i = 0; i < gWetSiteAt.length(); ++i) {
			gWetSiteAt[i] = 0;
			gWetSiteFor[i] = AIFloat3(-1.f, 0.f, -1.f);
		}
	}
	if (ai.frame < gWetSiteAt[askerDef])
		return gWetSiteFor[askerDef];
	gWetSiteAt[askerDef] = ai.frame + 10 * SECOND;
	CCircuitDef@ ask = Catalog::Def(askerDef);
	const float reach = Catalog::gBuildDist[askerDef];
	const float near = BaseR() /* apex-patch (local) 150 */;
	const float nearS = (near < 2.f * ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH)) ? near : 2.f * ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH);   // apex-patch (local) 150
	const bool other = !ask.IsRoleAny(Unit::Role::COMM.mask);
	AIFloat3 best = WetPlantSite(plant, anchor);
	const AIFloat3 first = best;
	if (OnMap(best) && !NearBlockedFor(best, int(plant.id))
		&& ai.CanDefReachAt(ask, here, best, reach)) {
		gWetSiteFor[askerDef] = best;
		if (other)
			gWetOtherAt = ai.frame;
		return best;
	}
	best = AIFloat3(-1.f, 0.f, -1.f);
	float bestD = 0.f;
	for (int k = 0; k < 8; ++k) {
		const float a = float(k) * 0.7853982f;
		const AIFloat3 probe(anchor.x + cos(a) * nearS * 0.6f, 0.f,
				anchor.z + sin(a) * nearS * 0.6f);
		if (!OnMap(probe))
			continue;
		const AIFloat3 wet = ai.FindBuildSiteNear(plant, probe, nearS * 0.6f);
		if (!OnMap(wet) || (wet.distance2D(anchor) > near)
			|| NearBlockedFor(wet, int(plant.id)) || !FoeSailsTo(wet))
			continue;
		if (!ai.CanDefReachAt(ask, here, wet, reach))
			continue;
		const float dd = wet.distance2D(anchor);
		if (!OnMap(best) || (dd < bestD)) {
			best = wet;
			bestD = dd;
		}
	}
	// The shore beside the nearest wet site: rings around it for ground this asker can stand on
	// (GitHub #4). Up to 24 probes, so a miss backs off 30 s.
	if (!OnMap(best) && OnMap(first)) {
		for (int r = 1; (r <= 3) && !OnMap(best); ++r) {
			for (int k = 0; k < 8; ++k) {
				const float a = float(k) * 0.7853982f;
				const AIFloat3 probe(first.x + cos(a) * 300.f * float(r), 0.f,
						first.z + sin(a) * 300.f * float(r));
				if (!OnMap(probe))
					continue;
				const AIFloat3 wet = ai.FindBuildSiteNear(plant, probe, 300.f);
				if (!OnMap(wet) || (wet.distance2D(anchor) > near)
					|| NearBlockedFor(wet, int(plant.id)) || !FoeSailsTo(wet)
					|| !ai.CanDefReachAt(ask, here, wet, reach))
					continue;
				const float dd = wet.distance2D(anchor);
				if (!OnMap(best) || (dd < bestD)) {
					best = wet;
					bestD = dd;
				}
			}
		}
		if (!OnMap(best))
			gWetSiteAt[askerDef] = ai.frame + 30 * SECOND;
	}
	gWetSiteFor[askerDef] = best;
	if (other) {
		if (OnMap(best))
			gWetOtherAt = ai.frame;
		else
			gWetOtherFailAt = ai.frame;
	}
	return best;
}

// A plant's DOMAIN: land, air or water. Two plants are parallel capacity only
// within one domain -- a shipyard is the only door into the water, so land
// lines neither price it out nor divide its value.
const int PC_LAND = 0;
const int PC_AIR = 1;
const int PC_WATER = 2;

// -- The naval election ------------------------------------------------------
//
// apexearth 2026-08-28: "1 or 2 teams to make some navy in the game", REAL
// shipyards and not hovers. So the water mandate is HELD like the air lead:
// the closest-shore teams build, everyone else never proposes a water plant
// and never marches a commander to the beach. Deterministic from the
// blackboard (AnswerShare): each team publishes its distance, closest holds.

const string TV_NAVDIST = "navdist";
const string TV_NAVX = "navx";
const string TV_NAVZ = "navz";

// A REAL navy floats: a plant counts only if something it builds is a ship
// or a sub. The hover platform floats but its products do not -- it is the
// "oops - not what I meant".
bool PlantMakesShips(int d)
{
	const array<int>@ pr = Catalog::gBuildsList[d];
	for (uint i = 0; i < pr.length(); ++i) {
		if (Catalog::gFloater[pr[i]] || Catalog::gSub[pr[i]])
			return true;
	}
	return false;
}

// The faction's cheapest buildable real shipyard, for the site probe.
// NEVER latch a miss: gAvailable is frame-dependent (the catalog trap), so
// an empty scan re-runs on a 30s throttle instead of caching -1 forever.
int gNavShipDef = -1;
int gNavShipAt = -999999;

int NavShipyardDef()
{
	if ((gNavShipDef > 0) || (ai.frame < gNavShipAt + 30 * SECOND))
		return gNavShipDef;
	gNavShipAt = ai.frame;
	int best = -1;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| !Catalog::gFloater[d]
			|| (Catalog::gBuildsList[d].length() == 0))
			continue;
		if (!PlantMakesShips(d))
			continue;
		if ((best < 0) || (Catalog::gCostM[d] < Catalog::gCostM[best]))
			best = d;
	}
	gNavShipDef = best;
	return best;
}

// Published on the defence-line cadence (Military::PublishDefence calls this).
void NavalPublish()
{
	float dist = 1e9f;
	const int sd = NavShipyardDef();
	if ((sd > 0) && MapHasWater() && Builder::gHomeSet
		// A shore that keeps killing the order is not a usable shore: while
		// the shipyard sits in abort-backoff this team reads itself
		// ineligible and the mandate ROTATES to the next-closest. Without
		// this the elected team holds the mandate all game and builds none.
		&& !Builder::AbortBackoff(sd))
	{
		const AIFloat3 wet = WetPlantSite(Catalog::Def(sd), Builder::gHomePos);
		if (OnMap(wet)) {
			dist = Builder::gHomePos.distance2D(wet);
			ai.PublishTeamValue(TV_NAVX, wet.x);
			ai.PublishTeamValue(TV_NAVZ, wet.z);
		}
	}
	ai.PublishTeamValue(TV_NAVDIST, dist);
}

// A ship hull the yard makes, for "is that shore the same body of water".
int gNavHullDef = -1;
int NavHullDef()
{
	if (gNavHullDef > 0)
		return gNavHullDef;
	const int sd = NavShipyardDef();
	if (sd <= 0)
		return -1;
	const array<int>@ pr = Catalog::gBuildsList[sd];
	for (uint i = 0; i < pr.length(); ++i) {
		if (Catalog::gMobile[pr[i]] && Catalog::gFloater[pr[i]]) {
			gNavHullDef = pr[i];
			break;
		}
	}
	return gNavHullDef;
}

// apex-patch (local) 260: SEA SEATS (spec docs/superpowers/specs/2026-12-22-apex-sea-seats-design.md, user-approved
// 2026-12-22; BARb's sea seats open a yard at minute 2). A seat whose commander SPAWNED on water (home height < 0, set by
// the start-spread DLL 245b or by the lobby) opens with a T1 shipyard, holds the naval mandate whatever the quota, owes
// its OWN T2 yard apex_sea_t2_after_s after its T1 yard stood, and proposes no land or air plant until it has won the sea
// (SeaDominant), while it owns a yard. No seat cap (user ruling): water clusters and spacing bound the count.
// Switches: apex_sea_seat (the whole patch), apex_sea_first (the hold only); 0 = the stack as installed.
// ACCEPTED (spec 8.2): a sea seat leans on land seats for land defence; BARb plays the same way. Impact: game length.
// ACCEPTED (spec 8.2): EnemyWetM() counts only enemy ships and yards we have seen, so a hidden fleet makes the ratio look
//   better than it is: a seat may start one land plant while it exists; once seen it re-holds new plants within 10 s.
// ACCEPTED (spec 12.5): NavalLead's `ahead` quota of the LAND seats does not know about sea seats, so a team may have more
//   navy holders than the quota. Impact: more yards, which is the aim on a water map.
// ACCEPTED (plan T3.2): the wet-unreach row is today's unchanged path; apex_first_lab must stay 0 (a set first lab keeps
//   only labs in the first-plant filter and would drop the yard).
bool gSeatLatched = false;     // 260: SeaSeat() read the home height once; rehome.as moves gHomePos later, so never again
bool gSeatOn = false;
int gSeatLatchFrame = -1;
bool gSeatYardEver = false;    // 260: an own yard was ever standing or ordered with a builder
bool gSeatRelLogged = false;
int gSeatT1At = -1;            // 260: the frame an own T1 yard was first seen standing
bool gSeatDom = false;
bool gSeatDomSeen = false;
int gSeatDomAt = -999999;
bool gSeatNoYardLogged = false;

// Our own yards (PlantMakesShips plants) of a tier (0 = any; 2 = T2 and up, else T1), counted from our standing units
// and our orders with a builder on them. An order with no crew (ComIsOrphan) does not count; allies are never counted
// (YardHave counts them).
int gSeatScanFrame = -1;       // 260: SeatYardScan results are good for one frame
array<int> gSeatScanMemo(6, 0);
int SeatYardScan(int syTier, bool syStandOnly)
{
	const int syKey = ((syTier <= 0) ? 0 : ((syTier >= 2) ? 2 : 1)) * 2 + (syStandOnly ? 1 : 0);
	if (gSeatScanFrame == ai.frame)
		return gSeatScanMemo[syKey];
	gSeatScanFrame = ai.frame;
	// One pass fills every (tier, standing-only) key: none, T1 or T2+ by standing or standing-plus-orders.
	array<int> syCnt(6, 0);
	const array<int>@ syOwn = OwnedDefs();
	for (uint syOi = 0; syOi < syOwn.length(); ++syOi) {
		const int syD = syOwn[syOi];
		if ((gOwnCount[syD] > 0) && !Catalog::gMobile[syD] && (Catalog::gBuildsList[syD].length() > 0)
			&& (PlantClass(syD) == PC_WATER) && PlantMakesShips(syD)) {
			const int syK = (PlantTier(syD) >= 2) ? 2 : 1;
			syCnt[0] += gOwnCount[syD];
			syCnt[1] += gOwnCount[syD];
			syCnt[syK * 2] += gOwnCount[syD];
			syCnt[syK * 2 + 1] += gOwnCount[syD];
		}
	}
	// 260: the T2 clock runs from the first frame a finished own T1 yard is seen, and resets when none stands
	if (syCnt[3] > 0) {
		if (gSeatT1At < 0)
			gSeatT1At = ai.frame;
	} else {
		gSeatT1At = -1;
	}
	for (uint syCi = 0; syCi < ComLen(); ++syCi) {
		const int syC = gComDef[syCi];
		if ((gComState[syCi] == CS_FINISHED) || ComIsOrphan(syCi) || !Catalog::ValidId(syC) || Catalog::gMobile[syC]
			|| (Catalog::gBuildsList[syC].length() == 0) || (PlantClass(syC) != PC_WATER) || !PlantMakesShips(syC))
			continue;
		// an order nobody is walking to has no builder on it (as AnyPlantInFlight)
		if ((gComState[syCi] == CS_ORDERED) && (gComTask[syCi] !is null) && (Requests::Workers(gComTask[syCi]) == 0))
			continue;
		const int syK2 = (PlantTier(syC) >= 2) ? 2 : 1;
		++syCnt[0];
		++syCnt[syK2 * 2];
	}
	for (uint syI = 0; syI < 6; ++syI)
		gSeatScanMemo[syI] = syCnt[syI];
	if (syCnt[0] > 0)
		gSeatYardEver = true;
	return gSeatScanMemo[syKey];
}
int SeatYardN() { return SeatYardScan(0, false); }
int SeatYardTier(int syT) { return SeatYardScan(syT, false); }

// True for a seat whose commander spawned below sea level on a water map. Decided once, when home is known.
bool SeaSeat()
{
	if (ai.GetTunable("apex_sea_seat", TUNE_SEA_SEAT) <= 0.f)
		return false;
	if (gSeatLatched)
		return gSeatOn;
	if (!MapHasWater() || !Builder::gHomeSet)
		return false;
	gSeatLatched = true;
	gSeatLatchFrame = ai.frame;
	const float ssH = ai.GetElevationAt(Builder::gHomePos);
	gSeatOn = ssH < 0.f;
	if (gSeatOn)
		AiLog(Factory::T() + "apex: sea-seat t=" + ai.teamId + " at=" + int(Builder::gHomePos.x) + ","
			+ int(Builder::gHomePos.z) + " h=" + int(ssH));
	return gSeatOn;
}

// The first plant of a sea seat is a yard (or a crosser line) until it has one ordered or standing, for at most
// apex_sea_seat_first_s after the latch; then the rule releases so the seat is never left without a plant.
bool SeaFirstPlant()
{
	if (!SeaSeat())
		return false;
	if (SeatYardN() > 0)
		return false;
	if (ai.frame < gSeatLatchFrame + int(ai.GetTunable("apex_sea_seat_first_s", TUNE_SEA_SEAT_FIRST_S)) * SECOND)
		return true;
	if (!gSeatYardEver && !gSeatRelLogged) {
		gSeatRelLogged = true;
		AiLog(Factory::T() + "apex: sea-seat-release t=" + ai.teamId);
	}
	return false;
}

// A sea seat owes its own T2 yard once its own T1 yard has stood apex_sea_t2_after_s (no wealth waiver, no land T2 lab:
// a T1 sea constructor builds it) and it has no T2 yard of its own, standing or ordered with a builder.
bool SeatT2Owed()
{
	if (!SeaSeat())
		return false;
	if (SeatYardTier(2) > 0)
		return false;   // the scan also keeps gSeatT1At: -1 unless an own T1 yard stands
	if (gSeatT1At < 0)
		return false;
	return ai.frame - gSeatT1At >= int(ai.GetTunable("apex_sea_t2_after_s", TUNE_SEA_T2_AFTER_S)) * SECOND;
}

// apex-patch (local) 275: SEA DOMINANCE BY WATER BODY (spec docs/superpowers/specs/2026-12-22-apex-sea-seats-design.md section
// 19; the user, 2026-12-23: "the bot needs to beat its own contiguous sea space, so if all sea is connected, enemy must have 0
// sea. if isthmus then only its side needs to have 0 sea."). With apex_sea_dom_body > 0 the share test is replaced: dominant when
// the sea is controlled, or our navy metal is at least apex_sea_dom_min and no known enemy ship, sea constructor or water plant
// is in the water body our yard's ships can reach (CanDefReachAt from our yard, a combat ship it builds as the probe). 0 = 260's.
// ACCEPTED: enemy units never seen are not counted, so a hidden fleet reads as none. Impact: an early release, bounded by the
//   own-fleet minimum and undone the moment one is seen.
// ACCEPTED: the hold can last the whole game against a navy that never dies. That is the user's rule.
// True when a known enemy sea presence lies in the water body of our own standing yard (or we have no yard to judge from).
// `fsbFoe` names the first one found.
bool FoeSeaInBody(string &out fsbFoe)
{
	fsbFoe = "";
	const double fsbT0 = Perf::T0();
	// our own standing yard nearest home: its def and position
	int fsbYard = -1;
	AIFloat3 fsbPos(-1.f, 0.f, -1.f);
	float fsbBest = 0.f;
	const AIFloat3 fsbHome = Builder::gHomeSet ? Builder::gHomePos : AIFloat3(-1.f, 0.f, -1.f);
	for (uint fsbI = 0; fsbI < Factory::gFacUnits.length(); ++fsbI) {
		CCircuitUnit@ fsbF = Factory::gFacUnits[fsbI];
		if ((fsbF is null) || (fsbF.circuitDef is null))
			continue;
		const int fsbD = int(fsbF.circuitDef.id);
		if ((PlantClass(fsbD) != PC_WATER) || !PlantMakesShips(fsbD))
			continue;
		const AIFloat3 fsbP = fsbF.GetPos(ai.frame);
		const float fsbDist = OnMap(fsbHome) ? fsbP.distance2D(fsbHome) : 0.f;
		if ((fsbYard < 0) || (fsbDist < fsbBest)) {
			fsbYard = fsbD;
			fsbPos = fsbP;
			fsbBest = fsbDist;
		}
	}
	if ((fsbYard < 0) || !OnMap(fsbPos)) {
		fsbFoe = "noyard";
		Perf::Add("sea.dombody", fsbT0);
		return true;   // no yard to judge from: not dominant
	}
	// the probe: a combat ship this yard builds, else any mobile navy def it builds
	int fsbProbe = -1;
	const array<int>@ fsbB = Catalog::BuildsOf(fsbYard);
	for (uint fsbK = 0; fsbK < fsbB.length(); ++fsbK) {
		const int fsbC = fsbB[fsbK];
		if (!Catalog::ValidId(fsbC) || !Catalog::gMobile[fsbC] || !IsNavyDef(fsbC))
			continue;
		if (!Catalog::gBuilder[fsbC]) {
			fsbProbe = fsbC;
			break;
		}
		if (fsbProbe < 0)
			fsbProbe = fsbC;
	}
	if (fsbProbe < 0) {
		fsbFoe = "noprobe";
		Perf::Add("sea.dombody", fsbT0);
		return true;
	}
	const float fsbRange = (Catalog::gMaxRange[fsbProbe] > 1.f) ? Catalog::gMaxRange[fsbProbe] : 200.f;
	const int fsbTot = aiEnemyMgr.GetEnemyUnitTotal();
	for (int fsbE = 0; fsbE < fsbTot; ++fsbE) {
		const int fsbEd = aiEnemyMgr.GetEnemyUnitDefAt(fsbE);
		if (!Catalog::ValidId(fsbEd))
			continue;
		const bool fsbSea = (Catalog::gMobile[fsbEd] && IsNavyDef(fsbEd))
			|| (!Catalog::gMobile[fsbEd] && (Catalog::gBuildsList[fsbEd].length() > 0) && (PlantClass(fsbEd) == PC_WATER));
		if (!fsbSea)
			continue;
		const AIFloat3 fsbEp = aiEnemyMgr.GetEnemyUnitPosAt(fsbE);
		if (!OnMap(fsbEp))
			continue;
		if (ai.CanDefReachAt(Catalog::Def(fsbProbe), fsbPos, fsbEp, fsbRange)) {
			fsbFoe = Catalog::Def(fsbEd).GetName();
			Perf::Add("sea.dombody", fsbT0);
			return true;
		}
	}
	Perf::Add("sea.dombody", fsbT0);
	return false;
}

// Has this seat won the sea? Water scouted and clear of enemy yards and ships, or our own navy metal at least the
// minimum and at least ratio x the known enemy wet metal x our answer share. Re-read every 10 s, logged on change.
bool SeaDominant()
{
	const bool sdCtl = WaterControlled();   // keeps its scouting slices running every frame it is asked
	if (ai.frame < gSeatDomAt + 10 * SECOND)
		return gSeatDom;
	gSeatDomAt = ai.frame;
	const float sdMine = NavyValue();
	const float sdShare = AnswerShare();
	const float sdFoe = EnemyWetM() * sdShare;
	const bool sdWon = sdCtl || ((sdMine >= ai.GetTunable("apex_sea_dom_min", TUNE_SEA_DOM_MIN))
		&& (sdMine >= ai.GetTunable("apex_sea_dom_ratio", TUNE_SEA_DOM_RATIO) * sdFoe));
	// apex-patch (local) 275: by water body, when switched on
	const bool sdBody = ai.GetTunable("apex_sea_dom_body", TUNE_SEA_DOM_BODY) > 0.f;
	string sdFoeIn = "-";
	const bool sdFin = sdBody
		? ((sdMine >= ai.GetTunable("apex_sea_dom_body_min", TUNE_SEA_DOM_BODY_MIN)) && (sdCtl || !FoeSeaInBody(sdFoeIn)))   // the 30000 floor holds for the scouted-empty sea too
		: sdWon;
	if (!gSeatDomSeen || (sdFin != gSeatDom)) {
		gSeatDomSeen = true;
		AiLog(Factory::T() + "apex: sea-dom t=" + ai.teamId + " on=" + (sdFin ? 1 : 0) + " mine=" + int(sdMine)
			+ " foe=" + int(EnemyWetM()) + " share=" + int(sdShare * 100.f) + "% ctl=" + (sdCtl ? 1 : 0)
			+ " body=" + (sdBody ? 1 : 0) + " foeIn=" + sdFoeIn);   // apex-patch (local) 275
	}
	gSeatDom = sdFin;
	return gSeatDom;
}

// While a sea seat owns a yard it proposes no land or air plant until SeaDominant. With no yard the hold is off, so the
// seat can never be left without production.
bool SeaFirstHold()
{
	if ((ai.GetTunable("apex_sea_first", TUNE_SEA_FIRST) <= 0.f) || !SeaSeat())
		return false;
	if (SeatYardN() == 0) {
		if (!gSeatNoYardLogged) {
			gSeatNoYardLogged = true;
			AiLog(Factory::T() + "apex: sea-dom-hold off why=noyard t=" + ai.teamId);
		}
		return false;
	}
	gSeatNoYardLogged = false;
	return !SeaDominant();
}

bool gNavLead = false;
int gNavLeadAt = -999999;

bool NavalLead()
{
	if (ai.frame < gNavLeadAt + 10 * SECOND)
		return gNavLead;
	gNavLeadAt = ai.frame;
	if (SeaSeat()) {   // apex-patch (local) 260: a sea seat holds the mandate whatever the quota
		gNavLead = true;
		return gNavLead;
	}
	if (LandLocked()) {
		gNavLead = true;
		return gNavLead;
	}
	array<Id>@ mates = ai.GetTeamIds();
	if ((mates is null) || (mates.length() <= 1)) {
		gNavLead = true;   // solo: the mandate is yours if the map has water
		return gNavLead;
	}
	// HIS NUMBER: "we really just [need] 1 or 2 teams to make some navy".
	const uint quota = (mates.length() >= 6) ? 2 : 1;
	const float mine = ai.ReadTeamValue(ai.teamId, TV_NAVDIST, 1e9f);
	if (mine >= 8e8f) {
		gNavLead = false;   // no usable shore of our own
		return gNavLead;
	}
	// PER BODY OF WATER (his 2026-09-28 on Supreme Isthmus: "two bodies of
	// water, so ideally ... one from each side"): a mate only competes for
	// the mandate when a ship could sail from its shore to ours.
	const AIFloat3 myWet(ai.ReadTeamValue(ai.teamId, TV_NAVX, -1.f), 0.f,
			ai.ReadTeamValue(ai.teamId, TV_NAVZ, -1.f));
	const int hull = NavHullDef();
	uint ahead = 0;
	for (uint i = 0; i < mates.length(); ++i) {
		const int t = int(mates[i]);
		if (t == ai.teamId)
			continue;
		const float d = ai.ReadTeamValue(t, TV_NAVDIST, 1e9f);
		if (d >= 8e8f)
			continue;
		const AIFloat3 theirWet(ai.ReadTeamValue(t, TV_NAVX, -1.f), 0.f,
				ai.ReadTeamValue(t, TV_NAVZ, -1.f));
		if ((hull > 0) && OnMap(myWet) && OnMap(theirWet)
			&& !ai.CanDefReach(Catalog::Def(hull), myWet, theirWet))
			continue;   // another lake: its own lead
		if ((d < mine) || ((d == mine) && (t < ai.teamId)))
			++ahead;
	}
	gNavLead = ahead < quota;
	return gNavLead;
}

int PlantClass(int plantId)
{
	if (Catalog::gFloater[plantId] || Catalog::gSub[plantId]
		|| (Catalog::gNeedWater[plantId] && (ai.GetTunable("apex_plant_class_army", 1.f) > 0.f)))
		return PC_WATER;
	const array<int>@ pr = Catalog::gBuildsList[plantId];
	bool flyCon = false, groundArmy = false;
	for (uint i = 0; i < pr.length(); ++i) {
		const int p = pr[i];
		if (!Catalog::gMobile[p])
			continue;
		if (Catalog::gBuilder[p] && Catalog::gFlyer[p])
			flyCon = true;
		else if (!Catalog::gBuilder[p] && !Catalog::gFlyer[p] && (Catalog::gDps[p] > 0.f))
			groundArmy = true;
	}
	// a lab that also offers a flying constructor is still a ground line while it fields ground combat units (a
	// randomizer roll gave the T3 bot lab an air con: classed air, its army half read the strike net, 0, and 8-9
	// such labs a seat made nothing but constructors, army 1-2% of spend)
	if (flyCon && (!groundArmy || (ai.GetTunable("apex_plant_class_army", 1.f) <= 0.f)))
		return PC_AIR;
	return PC_LAND;
}

// A plant's expansion stream is only the spots ITS OWN constructors reach, so
// a shipyard collapses on a dry map and the land line collapses on a wet one.
// LAND-LOCKED is the sharper reading: ground this plant's cons reach and the
// ASKER cannot -- the half of the economy no land line will ever touch.
array<float> gPlantReach;    // share of open spots this plant's cons reach
array<float> gPlantLocked;   // ...and the share the asker cannot reach at all
array<int> gPlantOpenReach;  // count reached, so water can see its own ground
array<int> gPlantReachAt;

void MeasureReach(int plantId, int conId, const AIFloat3& in from,
		CCircuitUnit@ asker)
{
	if (gPlantReach.length() != Catalog::gMobile.length()) {
		gPlantReach.resize(Catalog::gMobile.length());
		gPlantLocked.resize(Catalog::gMobile.length());
		gPlantOpenReach.resize(Catalog::gMobile.length());
		gPlantReachAt.resize(Catalog::gMobile.length());
		for (uint i = 0; i < gPlantReach.length(); ++i) {
			gPlantReach[i] = 1.f;
			gPlantLocked[i] = 0.f;
			gPlantOpenReach[i] = 0;
			gPlantReachAt[i] = 0;
		}
	}
	if (ai.frame < gPlantReachAt[plantId])
		return;
	gPlantReachAt[plantId] = ai.frame + 30 * SECOND;
	CacheSpots();
	CCircuitDef@ con = Catalog::Def(conId);
	CCircuitDef@ ask = Catalog::Def(int(asker.circuitDef.id));
	const AIFloat3 askAt = asker.GetPos(ai.frame);
	int open = 0;
	int reach = 0;
	int locked = 0;
	for (uint si = 0; si < gAllSpots.length(); ++si) {
		if (LedgerFind(int(si)) >= 0)
			continue;
		if (!OnMap(gAllSpots[si]))
			continue;
		++open;
		if (!ai.CanDefReach(con, from, gAllSpots[si]))
			continue;
		++reach;
		if (!ai.CanDefReach(ask, askAt, gAllSpots[si]))
			++locked;
	}
	gPlantReach[plantId] = (open > 0) ? (float(reach) / float(open)) : 1.f;
	gPlantLocked[plantId] = (open > 0) ? (float(locked) / float(open)) : 0.f;
	gPlantOpenReach[plantId] = reach;
}

// EARLY WATER IS OWNED WATER (apexearth: "the earlier you get into the water
// the more likely you are to own it"). The premium on land-locked ground is
// full while nobody holds it and decays as the enemy's own navy appears --
// their naval cost against our army, so this is a contest reading, not a
// clock.
float WaterUncontested()
{
	// MY SHARE of their navy against MY army -- the same one-against-all
	// shape as the rest of tonight's audit.
	const float foe = Military::EnemyCostOf(Unit::Role::SUB.type)
			* AnswerShare();
	if (foe <= 0.f)
		return 1.f;
	const float ours = ArmyValue();
	return 1.f / (1.f + foe / ((ours > 1.f) ? ours : 1.f));
}

// A land plant whose whole fighting line (AA aside) crosses water: the hover
// lab. Where our land is cut off it is a way onto the water.
bool CrosserLine(int d)
{
	if (!LandLocked() || (PlantClass(d) == PC_WATER))
		return false;
	bool any = false;
	const array<int>@ prods = Catalog::gBuildsList[d];
	for (uint i = 0; i < prods.length(); ++i) {
		const int pd = prods[i];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd))
			continue;
		const CCircuitDef@ cd = Catalog::Def(pd);
		if ((cd !is null) && cd.IsRoleAny(Unit::Role::AA.mask))
			continue;
		if (!SurfaceCrosser(pd) && !IsNavyDef(pd))
			return false;
		any = true;
	}
	return any;
}

int OwnedCrosserPlants()
{
	int n = 0;
	const array<int>@ _own38 = OwnedDefs();
	for (uint _oi38 = 0; _oi38 < _own38.length(); ++_oi38) {
		const uint d = uint(_own38[_oi38]);
		if ((gOwnCount[d] <= 0) || Catalog::gMobile[int(d)]
			|| (Catalog::gBuildsList[int(d)].length() == 0))
			continue;
		if (CrosserLine(int(d)))
			n += gOwnCount[d];
	}
	return n;
}

// A hull that can get out onto the water: flies, walks the bottom, floats,
// or covers more of the map than the land is (a hover).
bool WaterReachDef(int d)
{
	if (Catalog::gFlyer[d] || Catalog::gAmphib[d] || Catalog::gFloater[d])
		return true;
	float lp = aiTerrainMgr.GetLandPercent();
	if (lp <= 1.5f)
		lp *= 100.f;
	return ai.DefMapCoverage(Catalog::Def(d)) > lp + 5.f;
}

// Does a constructor of ours (the commander aside) reach the water?
bool OwnWaterCon()
{
	const array<int>@ _own39 = OwnedDefs();
	for (uint _oi39 = 0; _oi39 < _own39.length(); ++_oi39) {
		const uint d = uint(_own39[_oi39]);
		const int di = int(d);
		if ((gOwnCount[d] <= 0) || !Catalog::gMobile[di] || !Catalog::gBuilder[di]
			|| Catalog::gRezzer[di])
			continue;
		const CCircuitDef@ cd = Catalog::Def(di);
		if ((cd !is null) && !cd.IsRoleAny(Unit::Role::COMM.mask) && WaterReachDef(di))
			return true;
	}
	return false;
}

// This plant makes a constructor that reaches the water (his 2026-09-28: "a
// vehicle plant or hover plant will always be able to get a con into that
// water").
bool PlantMakesWaterCon(int plant)
{
	const array<int>@ pr = Catalog::gBuildsList[plant];
	for (uint i = 0; i < pr.length(); ++i) {
		if (Catalog::gAvailable[pr[i]] && Catalog::gMobile[pr[i]] && Catalog::gBuilder[pr[i]]
			&& !Catalog::gRezzer[pr[i]] && WaterReachDef(pr[i]))
			return true;
	}
	return false;
}

int OwnAirPlants()
{
	int n = 0;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int d = own[i];
		if ((gOwnCount[d] > 0) && !Catalog::gMobile[d] && (Catalog::gBuildsList[d].length() > 0)
			&& (PlantClass(d) == PC_AIR))
			n += gOwnCount[d];
	}
	return n;
}

int OwnedWaterPlants()
{
	int n = 0;
	const array<int>@ _own40 = OwnedDefs();
	for (uint _oi40 = 0; _oi40 < _own40.length(); ++_oi40) {
		const uint d = uint(_own40[_oi40]);
		if ((gOwnCount[d] <= 0) || Catalog::gMobile[int(d)]
			|| (Catalog::gBuildsList[int(d)].length() == 0))
			continue;
		if (PlantClass(int(d)) == PC_WATER)
			n += gOwnCount[d];
	}
	return n;
}

// A plant's TIER, in the only currency separating a T1 lab from its advanced
// version: the best extractor its own constructors can reach. The enemy
// comparison instead uses the plant's own attribute -- that is about what the
// LINE fields, not what its constructors dig.
//
// A SECOND LINE IS THE DEAR WAY TO BUY THROUGHPUT (apexearth 2026-08-27: "the
// right choice is to add more nanos to the lab instead of making another lab.
// You'd only want a second lab if you ran out of room to make nanos"). Read
// off the defs, not his numbers: a construction turret is ~9x the BP per
// metal of an advanced lab. Returned as the RATIO between the two, so nothing
// is forbidden -- the second lab wins when the substitute is unavailable.
int gNextPlantDupLog = 0;
int gNextPadCopyLog = 0;
int gNextPlantLiftLog = 0;
int gNextAdvCopyLog = 0;
int gNextPlantCandLog = 0;
int gNextAirPlantDropLog = 0;
int gPlantHalvesNext = 0, gPlantHalvesAt = -1;
int gNextWetReachLog = 0;
int gNextYardHoldLog = 0;
// When one of our water plants last died (main.as unit-destroyed).
int gYardLostAt = -999999;

float gDupNanoBp = -1.f;   // the catalog's best lathe per metal, found once
// A COPY OR A NANO, PRICED (his 11-10, replacing nanos-before-a-second-plant: "consider where your wealth is ...
// space, build-power, and cost ... each unit does take some time to get off the platform ... eventually you hit
// terminal velocity on a factory and just need to build more of them"). A line delivers R / (bt/B + x) metal/s of
// its order: R the order's metal, bt its build time, B the lathe on it, x the seconds a unit takes to clear the pad.
// A nano adds to the standing line's B (worth less as the pad binds); a copy is a new line with its own pad. Each
// gain is over its cost at today's prices (metal forgiven while it spills, energy at its spot price, the build time
// at the wage). No room for another nano at the line leaves the copy.
int gPchNanoId = -2;
int gPchAt = -1, gPchD = -1;
float gPchVal = 1.f;
float PlantChoiceMul(int d)
{
	if ((gPchAt == ai.frame) && (gPchD == d))
		return gPchVal;
	gPchAt = ai.frame;
	gPchD = d;
	gPchVal = 1.f;
	// A copy adds throughput only past lines that are all working: an idle line, or a copy already ordered, has the
	// capacity it would bring (his 11-11 watch: nine T2 labs and nine hover plants ordered in a minute, most then idle).
	// Asked first: an idle lab has no order to price, and the price below returned before reaching this.
	if (!LinesAllWorking(d) || (ComCountManned(d, CS_FRAMED | CS_ORDERED) >= 1) || PlantOutclassed(d)) {
		gPchVal = 0.f;
		return gPchVal;
	}
	if (NanoBlockFull(d))
		return gPchVal;
	if (gPchNanoId == -2) {
		gPchNanoId = -1;
		float bestR = 0.f;
		for (int n = 1; n <= Catalog::gDefCount; ++n) {
			if (!Catalog::gAvailable[n] || Catalog::gMobile[n] || (Catalog::gBuildPower[n] <= 0.f)
				|| (Catalog::gCostM[n] <= 1.f) || (Catalog::gBuildsList[n].length() > 0) || !CanBuildEver(n))
				continue;
			const float r = Catalog::gBuildPower[n] / Catalog::gCostM[n];
			if (r > bestR) {
				bestR = r;
				gPchNanoId = n;
			}
		}
	}
	const int nd = gPchNanoId;
	if (nd <= 0)
		return gPchVal;
	CCircuitUnit@ line = null;
	float lineBp = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (int(f.circuitDef.id) != d))
			continue;
		const float b = Catalog::gBuildPower[d] + NanoLatheReaching(f.GetPos(ai.frame)) * (80.f / 7.f);
		if ((line is null) || (b < lineBp)) {
			@line = f;
			lineBp = b;
		}
	}
	if (line is null)
		return gPchVal;
	const int p = LabOrderOf(line);
	if ((p <= 0) || (Catalog::gBuildTime[p] <= 1.f) || (Catalog::gCostM[p] <= 1.f))
		return gPchVal;
	const float R = Catalog::gCostM[p];
	const float bt = Catalog::gBuildTime[p];
	const float sp = (Catalog::gSpeed[p] > 10.f) ? Catalog::gSpeed[p] : 10.f;
	const int foot = (Catalog::gFootX[d] > Catalog::gFootZ[d]) ? Catalog::gFootX[d] : Catalog::gFootZ[d];
	const float x = (float(foot) * 16.f * 0.5f + 16.f) / sp + 1.f;
	const float tNow = R / (bt / lineBp + x);
	const float gNano = R / (bt / (lineBp + Catalog::gBuildPower[nd]) + x) - tNow;
	float gCopy = R / (bt / Catalog::gBuildPower[d] + x);
	// ...or what spare metal feeds of the copy at the lathe it would get, when that is more than the bare arm
	// (lab26-null-s1: the copy read 4.24 m/s beside 50 m/s unspent and 1,000 build power not drawn on).
	float cBp = 0.f;
	const float cThr = CopyLineMps(d, cBp);
	const float cSpare = SpareMetalRate();
	const float cFed = (cThr < cSpare) ? cThr : cSpare;
	if (cFed > gCopy)
		gCopy = cFed;
	const float wage = Wage();
	const float ePx = ECostSpot();
	const float bp = EffBP(0.f);
	const float mcs = MCostScale();
	const float cNano = Catalog::gCostM[nd] * mcs + Catalog::gCostE[nd] * ePx
			+ Catalog::BuildSecondsAt(nd, bp) * wage;
	const float cCopy = Catalog::gCostM[d] * mcs + Catalog::gCostE[d] * ePx
			+ Catalog::BuildSecondsAt(d, bp) * wage;
	if ((gNano <= 0.f) || (cNano <= 0.f) || (cCopy <= 0.f)) {
		gPchVal = 1.f;
	} else {
		const float ratio = (gCopy / cCopy) / (gNano / cNano);
		gPchVal = (ratio < 1.f) ? ratio : 1.f;
	}
	if (ai.frame >= gPchLogAt) {
		gPchLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: plant-choice t=" + ai.teamId + " " + Catalog::Def(d).GetName()
			+ " order=" + Catalog::Def(p).GetName() + " B=" + int(lineBp) + " x=" + formatFloat(x, "", 0, 1)
			+ " gNano=" + formatFloat(gNano, "", 0, 2) + " gCopy=" + formatFloat(gCopy, "", 0, 2)
			+ " cNano=" + int(cNano) + " cCopy=" + int(cCopy) + " mcs=" + formatFloat(mcs, "", 0, 2)
			+ " mul=" + formatFloat(gPchVal, "", 0, 2)
			+ " thr=" + formatFloat(cThr, "", 0, 2) + " bp=" + int(cBp) + " spare=" + formatFloat(cSpare, "", 0, 1));
	}
	return gPchVal;
}
int gPchLogAt = 0;

// One more pad of a plant we run [army m/s], and the lathe it is priced at: the standing line's armed orders at the
// new plant's arm plus the seat's build power that draws no metal, over that line's measured pad time. -1 with no
// line of it standing.
float CopyLineMps(int d, float& out bp)
{
	bp = 0.f;
	float best = -1.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (int(f.circuitDef.id) != d))
			continue;
		const int line = Brain::FQIndex(f.id);
		if (line < 0)
			continue;
		if (bp <= 0.f) {
			const float idleM = BPCapacity() - Eco::MPull();
			bp = Catalog::gBuildPower[d] + ((idleM > 0.f) ? idleM * (80.f / 7.f) : 0.f);
		}
		const float t = Brain::LineArmyMixMps(line, bp);
		if (t > best)
			best = t;
	}
	return best;
}

// A copy ProposePlant priced by its pad: the executor's copy law does not refuse what the price let through.
array<int> gPadCopyAt;
void NotePadCopy(int d)
{
	while (int(gPadCopyAt.length()) <= d)
		gPadCopyAt.insertLast(-1000000);
	gPadCopyAt[d] = ai.frame;
}
bool PadCopyPriced(int d)
{
	if ((d < 0) || (d >= int(gPadCopyAt.length())))
		return false;
	return (ai.frame - gPadCopyAt[d]) < 30 * SECOND;
}

float DupBpSubstMul(int d)
{
	if (ai.GetTunable("apex_plant_choice", TUNE_PLANT_CHOICE) > 0.f)
		return PlantChoiceMul(d);
	const float pm = Catalog::gCostM[d];
	if (pm <= 1.f)
		return 1.f;
	const float pbp = Catalog::gBuildPower[d] / pm;
	if ((gDupNanoBp < 0.f) && (Catalog::gDefCount > 0))
		gDupNanoBp = DupNanoBp();
	const float nbp = gDupNanoBp;
	if ((nbp <= 0.f) || (pbp >= nbp))
		return 1.f;
	return pbp / nbp;
}

float DupNanoBp()
{
	float nbp = 0.f;
	for (int n = 1; n <= Catalog::gDefCount; ++n) {
		if (!Catalog::gAvailable[n] || Catalog::gMobile[n])
			continue;
		// A standing lathe that builds nothing of its own: a nano, not a plant.
		if ((Catalog::gBuildPower[n] <= 0.f) || (Catalog::gCostM[n] <= 1.f)
			|| (Catalog::gBuildsList[n].length() > 0))
			continue;
		const float r = Catalog::gBuildPower[n] / Catalog::gCostM[n];
		if (r > nbp)
			nbp = r;
	}
	return nbp;
}

// THE WEALTH WAIVER. The copy ban and the one-advanced-plant-at-a-time
// serialization both argue "the cheaper substitute exists"; structural
// overflow above the drain of a whole extra line is that argument already
bool AirFeedCapOn()
{
	return ai.GetTunable("apex_air_feed_cap", TUNE_AIR_FEED_CAP) > 0.f;
}

// falsified.
bool WealthWaiver()
{
	const float bar = ai.GetTunable("apex_copy_overflow_m", TUNE_COPY_OVERFLOW_M);
	return OverflowM() >= ((bar > 1.f) ? bar : 140.f);
}

// The waiver argues that unspent metal falsifies the nano substitute; an idle
// standing line falsifies the waiver instead -- its metal has no orders, not
// too few lathes -- so a copy of a production def needs every line working.
bool LinesAllWorking(int d)
{
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && (int(f.circuitDef.id) == d) && !LineWorking(f))
			return false;
	}
	return true;
}

// A plant whose nano block is FULL: the last pack walk beside a plant of this
// def found no cell. Until then the copy's metal buys nanos at the standing
// line (apexearth 2026-09-13, their one gantry under 170 nanos: "fewer
// Gantries -- but to better support the gantries we have with nanos").
array<int> gNanoDryAt;

void NoteNanoDry(int d, bool dry)
{
	while (int(gNanoDryAt.length()) <= d)
		gNanoDryAt.insertLast(-1000000);
	gNanoDryAt[d] = dry ? ai.frame : -1000000;
}

bool NanoBlockFull(int d)
{
	if ((d < 0) || (d >= int(gNanoDryAt.length())))
		return false;
	return (ai.frame - gNanoDryAt[d]) < 120 * SECOND;
}

// MORE AIR LINES LATE (his 11-07: "at 40+ minutes definitely want more than one of the air labs"; "allow more air
// labs late"). In 40-minute games at +50 each seat ran one basic and one advanced air plant all game, every bomber,
// fighter, air con and scout queued on the one advanced line, with 15-20 nanos at it. A copy of the advanced air
// plant while the wing waits on planes and every such line works -- the overflow bar the general waiver asks for
// never stands in a late economy that spends everything.
bool AirLateCopy(int d)
{
	if (ai.GetTunable("apex_air_late_copy", TUNE_AIR_LATE_COPY) <= 0.f)
		return false;
	if (!AirPlant(d) || (PlantTier(d) < 2) || PlantOutclassed(d))
		return false;
	// NOT NANOS FIRST HERE (his 11-07, after the first smoke: the block never read full -- 15-24 nanos against a need of
	// 80+, none offered -- "Sometimes it's just not enough room to make enough nanos ... I'm not getting enough planes
	// yet, I'll just make another air lab ... hope that you eventually get enough nanos"). The wing short of planes
	// while every advanced air line already works is the ask.
	const bool shortW = Air::WingShortAny();
	const bool busy = LinesAllWorking(d);
	if (ai.frame >= gAirLateLogAt) {
		gAirLateLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: air-late-copy t=" + ai.teamId + " " + Catalog::Def(d).GetName() + " nanoFull="
			+ (NanoBlockFull(d) ? 1 : 0) + " wingShort=" + (shortW ? 1 : 0) + " linesBusy=" + (busy ? 1 : 0)
			+ " armed=" + (Air::Armed() ? 1 : 0));
	}
	// ...and only on an income that feeds another line: the marginal-line test ProposePlant skips under air-every
	// (his 11-11 watch: a second T2 air lab at 47 m/s, "we don't even have 60 metal per second income").
	return shortW && busy && MarginalLineFed();
}
int gAirLateLogAt = 0;

// THE MARGINAL LINE IS FED: income (plus what spills) supports one more plant than we hold or have ordered, at
// apex_plant_income_per a line (ProposePlant's overLine, the same arithmetic).
bool MarginalLineFed()
{
	TrackIncome();
	const float per = ai.GetTunable("apex_plant_income_per", TUNE_PLANT_INCOME_PER);
	const float structInc = ((gIncEma > 0.f) ? gIncEma : Eco::MInc()) + OverflowM();
	const int supported = 1 + int(structInc / ((per > 1.f) ? per : 50.f));
	return (Factory::gFactoryCount + Requests::LiveCountOf(int(Task::BuildType::FACTORY))) < supported;
}

// apex-patch (local): THE SPEND MANDATE (user 2026-12-10: "grow spending first closer to front lines"). Late games
// stalled near 1,000 m/s with the bank full and 2,000 BP idle: the copy waiver below asks the standing plant's nano
// block to read full first, and with no nanos placed at the plants it never does. While metal has floated for
// apex_spend_float_s, one copy of the best land factory is waived and offered (ProposeSuper, SC_SPEND).
// Floating starts on OverflowM() > 0 (bank >= 80%, income above pull) and ends when the bank falls below half.
int gSfFrom = -1;   // apex-patch (local)
bool SpendMandateLive()
{
	if (ai.GetTunable("apex_spend_mandate", TUNE_SPEND_MANDATE) <= 0.f)
		return false;
	// ACCEPTED: storage <= 1 never clears the float; never that low with a commander alive.
	const float sfSt = Eco::MStor();
	if (OverflowLegacyM() > 0.f) {   // apex-patch (local) 144: a FULL bank floats, not the 10% bank term
		if (gSfFrom < 0)
			gSfFrom = ai.frame;
	} else if ((sfSt > 1.f) && (Eco::MCur() < 0.5f * sfSt)) {
		gSfFrom = -1;
	}
	if (gSfFrom < 0)
		return false;
	return float(ai.frame - gSfFrom) >= ai.GetTunable("apex_spend_float_s", TUNE_SPEND_FLOAT_S) * float(SECOND);
}
// The land factory the mandate copies: the highest tier below the gantry among ours, not air, not floating, with
// a build list and not outclassed; -1 when none.
int SpendPlantDef()
{
	int spBest = -1;
	int spTier = 0;
	for (uint spI = 0; spI < Factory::gFacUnits.length(); ++spI) {
		CCircuitUnit@ spF = Factory::gFacUnits[spI];
		if (spF is null)
			continue;
		const int spD = int(spF.circuitDef.id);
		if (!Catalog::ValidId(spD) || AirPlant(spD) || Catalog::gFloater[spD]
			|| (Catalog::gBuildsList[spD].length() == 0) || PlantOutclassed(spD))
			continue;
		const int spT = PlantTier(spD);
		if ((spT >= 3) || (spT < spTier) || ((spT == spTier) && !FwdTieBetter(spD, spBest)))   // apex-patch (local) 182: of two equal labs, the class we hold fewer of
			continue;
		spBest = spD;
		spTier = spT;
	}
	return spBest;
}

// apex-patch (local) 169: the plant the spend mandate chose for a builder that cannot build the best one; its copy is waived too, for 30 s
int gSpendAltDef = -1;
int gSpendAltAt = -999999;

// SpendPlantDef's ranking, over the plants the builder (a def id) can build; -1 when it can build none.
int SpendPlantDefFor(int spBuilder)
{
	int spBest = -1;
	int spTier = 0;
	for (uint spI = 0; spI < Factory::gFacUnits.length(); ++spI) {
		CCircuitUnit@ spF = Factory::gFacUnits[spI];
		if (spF is null)
			continue;
		const int spD = int(spF.circuitDef.id);
		if (!Catalog::ValidId(spD) || AirPlant(spD) || Catalog::gFloater[spD]
			|| (Catalog::gBuildsList[spD].length() == 0) || PlantOutclassed(spD))
			continue;
		if (Catalog::gBuildsList[spBuilder].find(spD) < 0)
			continue;
		const int spT = PlantTier(spD);
		if ((spT >= 3) || (spT < spTier) || ((spT == spTier) && !FwdTieBetter(spD, spBest)))   // apex-patch (local) 182: of two equal labs, the class we hold fewer of
			continue;
		spBest = spD;
		spTier = spT;
	}
	return spBest;
}

//------------------------------------------------------------------------------
// apex-patch (local) 190: THE SPEND MANDATE BUILDS THE MISSING LAB TYPE FIRST (user 2026-12-20: "why did t7 build 2 T1 vehicle
// labs rather than the second being a bot lab"). SpendPlantDef only ranks plants we hold, so a seat with one vehicle plant
// could only copy it. Where we hold bot labs or vehicle plants of the mandate's tier but not both, the other class is taken
// when this builder can build it and its units reach at least half as much of the map. Switch: apex_mix_lines (152).
//------------------------------------------------------------------------------
int gSpendMixDef = -1;         // the missing-class plant the mandate chose last, -1 when its last pick was another plant
int gSpendMixRestUntil = 0;    // no site, or a refused order, for it: the mandate copies as before until this frame
const int SPEND_MIX_REST_S = 120;

// 1 a T1 bot lab, 2 a T1 vehicle plant, 3 a T2 bot lab, 4 a T2 vehicle plant, 0 anything else
int SpendMixKindOf(int sxD)
{
	const int sxT1 = LineMixKindOf(sxD);
	if ((sxT1 != 0) || !Catalog::ValidId(sxD))
		return sxT1;
	const string sxN = Catalog::Def(sxD).GetName();
	if ((sxN == Factory::armalab) || (sxN == Factory::coralab) || (sxN == Factory::legalab))
		return 3;
	if ((sxN == Factory::armavp) || (sxN == Factory::coravp) || (sxN == Factory::legavp))
		return 4;
	return 0;
}

// the plant of the class we lack beside sxHeld (the mandate's pick), for the builder sxBuilder (a def id); -1 when none is due
int SpendMixDefFor(int sxHeld, int sxBuilder)
{
	if (!LineMixOn() || (ai.frame < gSpendMixRestUntil))
		return -1;
	const int sxK = SpendMixKindOf(sxHeld);
	if (sxK == 0)
		return -1;
	const int sxOther = ((sxK % 2) == 1) ? (sxK + 1) : (sxK - 1);
	for (uint sxI = 0; sxI < Factory::gFacUnits.length(); ++sxI) {
		CCircuitUnit@ sxF = Factory::gFacUnits[sxI];
		if ((sxF !is null) && (SpendMixKindOf(int(sxF.circuitDef.id)) == sxOther))
			return -1;   // both classes are held: the one we hold fewer of, as 182 has it
	}
	const array<int>@ sxB = Catalog::gBuildsList[sxBuilder];
	for (uint sxJ = 0; sxJ < sxB.length(); ++sxJ) {
		const int sxD = sxB[sxJ];
		if (!Catalog::gAvailable[sxD] || (SpendMixKindOf(sxD) != sxOther) || PlantOutclassed(sxD))
			continue;
		if (LineCoverage(sxD) < 0.5f * LineCoverage(sxHeld))
			continue;
		return sxD;
	}
	return -1;
}

//------------------------------------------------------------------------------
// apex-patch (local) 182 (spec docs/superpowers/specs/2026-12-20-apex-forward-plants-design.md): MORE LABS AND GANTRIES, NEARER THE FRONT
// (user 2026-12-20: "they need to keep ecoing and building more labs and gantries closer to the enemy"). While the spend mandate is
// live the mandate also offers an air plant and a further gantry, and sites labs and gantries behind our turrets on the line from
// the base anchor to this seat's own front (patch 179's lane in use, Military::gHopLaneCur).
//------------------------------------------------------------------------------
int gFwdRestUntil = -999999;   // a failed site rests the plan 30 s
bool FwdOn()
{
	if ((ai.GetTunable("apex_fwd_plant", TUNE_FWD_PLANT) <= 0.f) || !SpendMandateLive())
		return false;
	return !EcoRoleActive() && !EcoRoleGrowing();   // not on economy seats
}

// of two equal land labs the one we hold fewer of (bots against vehicles); false with the switch off
bool FwdTieBetter(int fwdA, int fwdB)
{
	if ((ai.GetTunable("apex_fwd_plant", TUNE_FWD_PLANT) <= 0.f) || (fwdB < 0))
		return false;
	return gOwnCount[fwdA] < gOwnCount[fwdB];
}

// no air plant held, and the game is past 10 min
bool FwdAirOwed()
{
	return (ai.frame > 10 * MINUTE) && (OwnAirPlants() == 0);
}

// a finished gantry of ours stands
bool FwdGantFinished()
{
	for (uint fwdI = 0; fwdI < Factory::gFacUnits.length(); ++fwdI) {
		CCircuitUnit@ fwdF = Factory::gFacUnits[fwdI];
		if ((fwdF is null) || (fwdF.circuitDef is null))
			continue;
		const int fwdD = int(fwdF.circuitDef.id);
		if (Catalog::ValidId(fwdD) && IsGantryDef(fwdD) && !AirPlant(fwdD))
			return true;
	}
	return false;
}

// the lowest-tier air plant this builder can build, -1 when none
int FwdAirDefFor(int fwdBuilder)
{
	const array<int>@ fwdB = Catalog::gBuildsList[fwdBuilder];
	int fwdBest = -1;
	for (uint fwdI = 0; fwdI < fwdB.length(); ++fwdI) {
		const int fwdD = fwdB[fwdI];
		if (!Catalog::gAvailable[fwdD] || Catalog::gMobile[fwdD] || Catalog::gFloater[fwdD] || (Catalog::gBuildsList[fwdD].length() == 0)
			|| (PlantClass(fwdD) != PC_AIR))
			continue;
		if ((fwdBest < 0) || (PlantTier(fwdD) < PlantTier(fwdBest)))
			fwdBest = fwdD;
	}
	return fwdBest;
}

// a land gantry this builder can build, -1 when none
int FwdGantDefFor(int fwdBuilder)
{
	const array<int>@ fwdB = Catalog::gBuildsList[fwdBuilder];
	for (uint fwdI = 0; fwdI < fwdB.length(); ++fwdI) {
		const int fwdD = fwdB[fwdI];
		if (Catalog::gAvailable[fwdD] && IsGantryDef(fwdD) && !AirPlant(fwdD))
			return fwdD;
	}
	return -1;
}

// at least two finished ground turrets of ours within 1,500 of the place, one of them nearer the enemy than the place
bool FwdTurretsAt(const AIFloat3& in fwdP, int &out fwdN)
{
	fwdN = 0;
	const AIFloat3 fwdFoe = Front::FoeAnchor();
	if (!OnMap(fwdFoe))
		return false;
	const float fwdPd = fwdP.distance2D(fwdFoe);
	bool fwdAhead = false;
	for (uint fwdI = 0; (fwdI < Military::gFencePos.length()) && (fwdI < Military::gFenceDef.length()); ++fwdI) {
		const CCircuitDef@ fwdDef = Military::gFenceDef[fwdI];
		if ((fwdDef is null) || (fwdDef.GetSurfThreat() <= 0.f) || (Military::gFencePos[fwdI].distance2D(fwdP) > 1500.f))
			continue;
		++fwdN;
		if (Military::gFencePos[fwdI].distance2D(fwdFoe) < fwdPd)
			fwdAhead = true;
	}
	return (fwdN >= 2) && fwdAhead;
}

// The probed sites at 60%, 40% and 20% of the way from the base anchor to the lane in use, kept 5 s (a probe is not cheap).
int gFwdMemoAt = -999999;
int gFwdProbeAt = -999999;   // fix 182: the last probe round, at most one a second
int gFwdMemoDef = -1;
int gFwdMemoMover = -1;
array<AIFloat3> gFwdMemoSite(3, AIFloat3(-1.f, 0.f, -1.f));
array<bool> gFwdMemoOk(3, false);
array<int> gFwdMemoTur(3, 0);

// The forward site for this plant, or (-1, 0, -1) with fwdFrac 0 when none counts (the caller falls back to the base). A place counts when
// turrets stand by it (FwdTurretsAt), the probed site is within 600 of it, out of enemy reach, and the builder can get there.
AIFloat3 FwdPlantSite(CCircuitUnit@ fwdU, int fwdD, float &out fwdFrac, int &out fwdTur)
{
	fwdFrac = 0.f;
	fwdTur = 0;
	const AIFloat3 fwdNone(-1.f, 0.f, -1.f);
	// the lane in use is read, not asked for again: HopLane keeps wait state of its own. ACCEPTED: with no lane yet the plant stands in the base.
	if (!Military::gHopLaneOk || !OnMap(Military::gHopLaneCur) || !(Base::gAnchorSet || Builder::gHomeSet))
		return fwdNone;
	const int fwdMover = int(fwdU.circuitDef.id);
	const bool fwdSame = (gFwdMemoDef == fwdD) && (gFwdMemoMover == fwdMover);
	if (!fwdSame || (ai.frame - gFwdMemoAt >= 5 * SECOND)) {
		// fix 182: one probe round a second whatever asks, and a site probed for another mover is never handed out (the base serves this ask)
		if (ai.frame - gFwdProbeAt < SECOND)
			return fwdNone;
		// ...and a builder farther than 60 s from every site already found for this plant is not worth a probe
		if (fwdSame && (Catalog::gSpeed[fwdMover] > 1.f)) {
			bool fwdAny = false;
			bool fwdNear = false;
			for (uint fwdK = 0; fwdK < 3; ++fwdK) {
				if (!gFwdMemoOk[fwdK])
					continue;
				fwdAny = true;
				if (fwdU.GetPos(ai.frame).distance2D(gFwdMemoSite[fwdK]) / Catalog::gSpeed[fwdMover] <= 60.f)
					fwdNear = true;
			}
			if (fwdAny && !fwdNear)
				return fwdNone;
		}
		gFwdProbeAt = ai.frame;
		gFwdMemoAt = ai.frame;
		gFwdMemoDef = fwdD;
		gFwdMemoMover = fwdMover;
		AIFloat3 fwdA = Builder::gHomePos;
		if (Base::gAnchorSet)
			fwdA = Base::gAnchor;
		const AIFloat3 fwdL = Military::gHopLaneCur;
		for (uint fwdI = 0; fwdI < 3; ++fwdI) {
			gFwdMemoOk[fwdI] = false;
			const float fwdF = 0.6f - 0.2f * float(fwdI);
			AIFloat3 fwdP = fwdA;
			fwdP.x = fwdA.x + fwdF * (fwdL.x - fwdA.x);
			fwdP.z = fwdA.z + fwdF * (fwdL.z - fwdA.z);
			int fwdN = 0;
			if (!FwdTurretsAt(fwdP, fwdN))
				continue;
			const AIFloat3 fwdS = ProbedSite(Catalog::Def(fwdD), Catalog::Def(fwdMover), fwdP);
			if (!OnMap(fwdS) || (fwdS.distance2D(fwdP) > 600.f))
				continue;
			gFwdMemoSite[fwdI] = fwdS;
			gFwdMemoOk[fwdI] = true;
			gFwdMemoTur[fwdI] = fwdN;
		}
	}
	for (uint fwdJ = 0; fwdJ < 3; ++fwdJ) {
		if (!gFwdMemoOk[fwdJ])
			continue;
		const AIFloat3 fwdS2 = gFwdMemoSite[fwdJ];
		if (Builder::InEnemyReach(fwdS2) || !FloorCanReach(fwdU, fwdS2))
			continue;
		fwdFrac = 0.6f - 0.2f * float(fwdJ);
		fwdTur = gFwdMemoTur[fwdJ];
		return fwdS2;
	}
	return fwdNone;
}

bool CopyWaived(int d)
{
	// No waiver buys a copy of an outclassed plant: the retire law reclaims those for their ground (want_reclaim.as).
	if (PlantOutclassed(d))
		return false;
	if (SpendMandateLive() && (d == SpendPlantDef()))   // apex-patch (local): the spend mandate's copy
		return true;
	if ((d == gSpendAltDef) && (ai.frame - gSpendAltAt < 30 * SECOND) && SpendMandateLive())   // apex-patch (local) 169
		return true;
	if (AirPlantOwed(d) || (ai.GetTunable("apex_plant_free", TUNE_PLANT_FREE) > 0.f) || AirLateCopy(d))
		return true;
	// NANOS FIRST, ALWAYS (his rule, restated 2026-09-30 after an overflow
	// waiver skipped it: "make some nanoturrets around the factories before
	// you even consider making a second factory -- you don't ever break it").
	// No copy while the standing plant's nano block has room. Once it is full,
	// overflow (or the eco seat, for the advanced air plant within its income
	// curve) buys the next line.
	if (!NanoBlockFull(d) || GantryShortSite())
		return false;
	if (AirPlant(d) && (PlantTier(d) >= 2)) {
		CCircuitDef@ want = Air::IntelPlantToBuild();
		if ((want !is null) && (int(want.id) == d)
			&& (WealthWaiver() || EcoRoleActive() || gWasEcoSeat))
			return true;
	}
	return WealthWaiver() && LinesAllWorking(d);
}

// A copy bought to MOVE a walled-in plant (the reclaim market's move law):
// the twin is the vacancy's successor, not a duplicate.
array<int> gMoveWaivedAt;
void NoteMoveWaived(int d)
{
	while (int(gMoveWaivedAt.length()) <= d)
		gMoveWaivedAt.insertLast(-1000000);
	gMoveWaivedAt[d] = ai.frame;
	NoteCopyWaived(d);
}
bool MoveWaived(int d)
{
	if ((d < 0) || (d >= int(gMoveWaivedAt.length())))
		return false;
	return (ai.frame - gMoveWaivedAt[d]) < 30 * SECOND;
}

// A copy bought under the waiver is SAFE FROM THE RETIRE LAW for the replant
// window: the squeezed-economy test alone still flapped during spend bursts
// (armshltx reclaimed and rebuilt 5x/game after the first damping), because
// buying the copy is itself what drains the bank below the squeeze bar.
array<int> gCopyWaivedAt;

void NoteCopyWaived(int d)
{
	while (int(gCopyWaivedAt.length()) <= d)
		gCopyWaivedAt.insertLast(-1000000);
	gCopyWaivedAt[d] = ai.frame;
}

bool RecentCopyWaiver(int d)
{
	if ((d < 0) || (d >= int(gCopyWaivedAt.length())))
		return false;
	const float win = ai.GetTunable("apex_replant_window_s", TUNE_REPLANT_WINDOW_S);
	return (ai.frame - gCopyWaivedAt[d]) < int(((win > 1.f) ? win : 600.f) * SECOND);
}

int PlantTier(int plantId)
{
	const int at = Factory::userData[plantId].attr;
	if ((at & Factory::Attr::T3) != 0)
		return 3;
	if ((at & Factory::Attr::T2) != 0)
		return 2;
	return 1;
}

float FoeTierPlantMul(int plantId)
{
	const float k = ai.GetTunable("apex_foe_tier_fade", TUNE_FOE_TIER_FADE);
	if (k <= 0.f)
		return 1.f;
	return 1.f / (1.f + k * Military::FoeTierAbove(PlantTier(plantId)));
}

float PlantReachOf(int plantId)
{
	float best = 0.f;
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		if (!Catalog::gMobile[prods[p]] || !Catalog::gBuilder[prods[p]])
			continue;
		const array<int>@ pb = Catalog::gBuildsList[prods[p]];
		for (uint q = 0; q < pb.length(); ++q) {
			if (Catalog::gExtractsM[pb[q]] > best)
				best = Catalog::gExtractsM[pb[q]];
		}
	}
	return best;
}

// The best tier a domain offers -- what a copy of an outgrown tier is being
// bought INSTEAD OF. Catalog-wide, so refreshed on a slow tick.
array<float> gDomReach(3, 0.f);
int gDomReachAt = 0;

// The best constructor reach among plants we OWN or have ordered, per domain.
// The tier discount compares against this: the catalog's best (below) says
// what the game offers, not what we field.
array<float> gOwnDomReach(3, 0.f);
int gOwnDomReachAt = -1;
float OwnedDomainReach(int dClass)
{
	if (ai.frame >= gOwnDomReachAt) {
		gOwnDomReachAt = ai.frame + 10 * SECOND;
		for (uint c = 0; c < gOwnDomReach.length(); ++c)
			gOwnDomReach[c] = 0.f;
		for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
			CCircuitUnit@ f = Factory::gFacUnits[fi];
			if ((f is null) || (f.circuitDef is null))
				continue;
			const int fd = int(f.circuitDef.id);
			const float r = PlantReachOf(fd);
			const int c = PlantClass(fd);
			if (r > gOwnDomReach[c])
				gOwnDomReach[c] = r;
		}
		for (uint li = 0; li < Requests::gLive.length(); ++li) {
			IUnitTask@ t = Requests::gLive[li];
			if ((t is null) || t.IsDead() || (t.buildDef is null))
				continue;
			const int td = int(t.buildDef.id);
			if (Catalog::gMobile[td] || (Catalog::gBuildsList[td].length() == 0))
				continue;
			const float r = PlantReachOf(td);
			const int c = PlantClass(td);
			if (r > gOwnDomReach[c])
				gOwnDomReach[c] = r;
		}
	}
	return ((dClass >= 0) && (dClass < int(gOwnDomReach.length())))
			? gOwnDomReach[dClass] : 0.f;
}

float BestDomainReach(int dClass)
{
	if (ai.frame >= gDomReachAt) {
		gDomReachAt = ai.frame + 30 * SECOND;
		for (uint c = 0; c < gDomReach.length(); ++c)
			gDomReach[c] = 0.f;
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d])
				continue;
			if (Catalog::gBuildsList[d].length() == 0)
				continue;
			const float r = PlantReachOf(d);
			const int c = PlantClass(d);
			if (r > gDomReach[c])
				gDomReach[c] = r;
		}
	}
	return ((dClass >= 0) && (dClass < int(gDomReach.length())))
			? gDomReach[dClass] : 0.f;
}

// Does this plant make anything no plant we own can make? The flexibility
// case (apexearth: "you're a vehicle producer but want access to rezbots").
// A line that only repeats what we already offer is a pure duplicate.
bool UnlocksProduct(int plantId)
{
	// A product is made if any of its producers is in the commitment ledger
	// in any state -- standing, half-built, orphaned frame or on order
	// (flipped 2026-08-27, shadow clean across the proving games).
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		bool made = false;
		const array<int>@ by = Catalog::gBuiltBy[prods[p]];
		for (uint b = 0; b < by.length(); ++b) {
			if (ComAnyHeld(by[b])) {
				made = true;
				break;
			}
		}
		if (!made)
			return true;
	}
	return false;
}

// A PLANT UNLOCKS WHAT WE WANT, NOT WHAT WE LACK (apexearth 2026-09-22: "these
// plants should only be built if we actually desire to create something out of
// it"). UnlocksProduct above is a capability test, so the hover platform read
// unlocks=1 all game and kept the copy exemption -- full expansion value and an
// escape from the copy ban -- while every unit it could make was worth less
// than what our standing lines already field. This is the same question asked
// in worth: the best NEW combat unit this line would add, over the best one we
// already produce. Against what we OWN, never the catalog -- nothing is
// outgrown before its better exists, and with nothing standing every line is
// an unlock (which is what leaves the opening alone).
float gUnlockOwnBest = 0.f;
int gUnlockOwnAt = -999999;

float OwnedBestUnitWorth()
{
	if (ai.frame < gUnlockOwnAt + 10 * SECOND)
		return gUnlockOwnBest;
	gUnlockOwnAt = ai.frame;
	float best = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0)
			|| !ComAnyHeld(d))
			continue;
		const array<int>@ prods = Catalog::gBuildsList[d];
		for (uint p = 0; p < prods.length(); ++p) {
			if (!Catalog::gAvailable[prods[p]] || !LineCombat(prods[p]))
				continue;
			const float v = LineUnitWorth(prods[p]);
			if (v > best)
				best = v;
		}
	}
	gUnlockOwnBest = best;
	return best;
}

float UnlockWorth(int plantId)
{
	const float own = OwnedBestUnitWorth();
	if (own <= 0.f)
		return 1.f;
	float best = 0.f;
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		const int pd = prods[p];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd))
			continue;
		bool made = false;
		const array<int>@ by = Catalog::gBuiltBy[pd];
		for (uint b = 0; b < by.length(); ++b) {
			if (ComAnyHeld(by[b])) {
				made = true;
				break;
			}
		}
		if (made)
			continue;
		float v = LineUnitWorth(pd);
		// AN UNLOCK WE CANNOT AFFORD TO USE IS NOT AN UNLOCK. The worth of a
		// plant is the products we will actually order out of it, and this
		// asked only whether the product is BETTER, never whether the bill for
		// the plant plus one unit is reachable -- so an Experimental Aircraft
		// Plant at 8,500 metal was bought at 80 metal/s and never built a
		// thing (apexearth, watching). Saturating, so a cheap unlock is
		// untouched and only the far bets are discounted.
		if (ai.GetTunable("apex_unlock_afford", TUNE_UNLOCK_AFFORD) > 0.f) {
			const float horU = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
			const float reachU = EcoPowerM() * ((horU > 1.f) ? horU : 180.f);
			const float billU = Catalog::gCostM[plantId] + Catalog::gCostM[pd];
			if ((reachU > 0.f) && (billU > 0.f))
				v *= reachU / (reachU + billU);
		}
		if (v > best)
			best = v;
	}
	return best / own;
}

// MODEL: a plant's return is its constructor pipeline -- each con carries
// roughly one open spot's stream while expansion ground remains, plus the
// overflow the pipeline would capture (arithmetic, see OverflowM). One named
// discount (apex_plant_pipe) prices the pipeline's losses; no spot ground
// left means no plant value at all.
int gNextPlantParLog = 0;

// HOW MUCH OF THE MAP THIS LINE'S ARMY CAN MOVE AROUND IN, relative to the
// best any line offers (apexearth 2026-09-01: "If we're on a mostly flat map
// then we should be picking tanks... Reach and speed are what matter").
//
// Reach is ai.DefMapCoverage -- the engine's own per-movement-type partition,
// so nothing here samples heights or picks a slope bar. Speed is already in
// the price through MobilityMult. PRODUCTION half only: the constructor half
// self-corrects through MeasureReach's CanDefReach.
array<float> gLineCov;
float gLineCovBest = -1.f;

float LineCoverage(int plantDef)
{
	if (int(gLineCov.length()) <= Catalog::gDefCount)
		gLineCov.resize(Catalog::gDefCount + 1);
	if (gLineCov[plantDef] > 0.f)
		return gLineCov[plantDef];
	// THE MEDIAN PRODUCT, NOT THE BEST ONE. Taking the max meant a single
	// all-terrain product spoke for the whole line: measured on three maps,
	// armalab read 100.0 everywhere while armavp read 73-95, which is not
	// terrain truth, it is one outlier in the T2 bot lab's build list. The
	// median is what the line will actually mass.
	array<float> cov;
	const array<int>@ prods = Catalog::gBuildsList[plantDef];
	for (uint i = 0; i < prods.length(); ++i) {
		const int pd = prods[i];
		if (!Catalog::gMobile[pd] || Catalog::gBuilder[pd]
			|| (Catalog::gPower[pd] <= 1.f))
			continue;
		cov.insertLast(ai.DefMapCoverage(Catalog::Def(pd)));
	}
	if (cov.length() == 0) {
		gLineCov[plantDef] = 1.f;
		return 1.f;
	}
	cov.sortAsc();
	gLineCov[plantDef] = cov[cov.length() / 2];
	if (gLineCov[plantDef] <= 0.f)
		gLineCov[plantDef] = 1.f;
	return gLineCov[plantDef];
}

int gLineCovLogAt = 0;
float LineTerrainMul(int plantDef)
{
	if (ai.GetTunable("apex_line_terrain", TUNE_LINE_TERRAIN) <= 0.f)
		return 1.f;
	if (gLineCovBest < 0.f) {
		gLineCovBest = 0.f;
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
				|| (Catalog::gBuildsList[d].length() == 0))
				continue;
			const float c = LineCoverage(d);
			if (c > gLineCovBest)
				gLineCovBest = c;
		}
	}
	if (gLineCovBest <= 0.f)
		return 1.f;
	const float m = LineCoverage(plantDef) / gLineCovBest;
	// ONE CENSUS, not a rate-limited sample. A per-120s line shows whichever
	// plant happened to ask and cannot answer the only question this measure
	// exists for -- does the map discriminate between the lines at all.
	if (gLineCovLogAt == 0) {
		gLineCovLogAt = 1;
		string row = "";
		for (int d2 = 1; d2 <= Catalog::gDefCount; ++d2) {
			if (!Catalog::gAvailable[d2] || Catalog::gMobile[d2]
				|| (Catalog::gBuildsList[d2].length() == 0))
				continue;
			const float c2 = LineCoverage(d2);
			row += " " + Catalog::Def(d2).GetName()
					+ "=" + formatFloat(c2, "", 0, 1);
		}
		AiLog("apex: line-terrain t=" + ai.teamId
			+ " best=" + formatFloat(gLineCovBest, "", 0, 1) + row);
	}
	return (m > 1.f) ? 1.f : m;
}

// The dry-map x0 the UNIT market already applies (production.as's amphib test,
// same shape), asked where the LINE is priced -- a plant bought for products
// production.as will refuse is bought for nothing.
bool AmphibDead(int pd)
{
	if (!Catalog::gAmphib[pd] || MapHasWater())
		return false;
	const CCircuitDef@ cd = Catalog::Def(pd);
	if ((cd !is null) && cd.IsRoleAny(Unit::Role::AA.mask))
		return false;
	return UnitCore(pd) < 1.f;
}

// A unit that cannot get to the enemy is worth nothing (his ruling 2026-09-27,
// Coast To Coast): towers guard our shore. AA is exempt, the air comes to it;
// a def that cannot stand at home (a ship) is not judged from there.
array<int> gReachAt;
array<bool> gReachDead;
bool gReachProbeLogged = false;

bool ReachDead(int pd)
{
	// A ship holds the water and shells the shore; whether it can sail to
	// their base is not its job (his 2026-09-28: T2 warships read :reach).
	if (!Catalog::gMobile[pd] || Catalog::gFlyer[pd] || !Builder::gHomeSet
		|| Catalog::gFloater[pd] || Catalog::gSub[pd])
		return false;
	if (int(gReachAt.length()) <= Catalog::gDefCount) {
		const uint was = gReachAt.length();
		gReachAt.resize(Catalog::gDefCount + 1);
		gReachDead.resize(Catalog::gDefCount + 1);
		for (uint i = was; i < gReachAt.length(); ++i) {
			gReachAt[i] = -999999;
			gReachDead[i] = false;
		}
	}
	if (ai.frame < gReachAt[pd] + MINUTE)
		return gReachDead[pd];
	gReachAt[pd] = ai.frame;
	CCircuitDef@ cd = Catalog::Def(pd);
	// The start point itself can sit on a sector the pathfinder gives this
	// def no area for (half the seats on Coast To Coast), so take the nearest
	// ground around it that it can stand on.
	AIFloat3 home = Builder::gHomePos;
	bool stands = false;
	for (int ring = 0; (ring <= 8) && !stands && (cd !is null); ++ring) {
		const int n = (ring == 0) ? 1 : 8;
		for (int k = 0; (k < n) && !stands; ++k) {
			const float a = 6.2831853f * float(k) / float(n);
			const AIFloat3 p(Builder::gHomePos.x + 128.f * ring * cos(a), 0.f,
					Builder::gHomePos.z + 128.f * ring * sin(a));
			if (OnMap(p) && ai.CanDefReach(cd, p, p)) {
				home = p;
				stands = true;
			}
		}
	}
	bool dead = false;
	if (!gReachProbeLogged && (cd !is null) && !Catalog::gAmphib[pd]) {
		gReachProbeLogged = true;
		const AIFloat3 fa = Front::FoeAnchor();
		const AIFloat3 bx = aiSetupMgr.GetEnemyBoxCentre();
		AiLog("apex: reach-probe t=" + ai.teamId + " " + cd.GetName()
			+ " home=" + int(home.x) + "," + int(home.z) + " off=" + int(home.distance2D(Builder::gHomePos)) + " stands=" + (stands ? 1 : 0)
			+ " anchor=" + int(fa.x) + "," + int(fa.z) + ":" + (ai.CanDefReachAt(cd, home, fa, 256.f) ? 1 : 0)
			+ " box=" + int(bx.x) + "," + int(bx.z) + ":" + (ai.CanDefReachAt(cd, home, bx, 256.f) ? 1 : 0));
	}
	if ((cd !is null) && !cd.IsRoleAny(Unit::Role::AA.mask) && stands)
	{
		float r = Catalog::gMaxRange[pd];
		if (r < 256.f)
			r = 256.f;
		array<AIFloat3> foe;
		foe.insertLast(Front::FoeAnchor());
		foe.insertLast(aiSetupMgr.GetEnemyBoxCentre());
		foe.insertLast(AIFloat3(float(AiTerrainWidth()) - home.x, 0.f,
				float(AiTerrainHeight()) - home.z));
		dead = true;
		for (uint i = 0; i < foe.length(); ++i) {
			if (OnMap(foe[i]) && ai.CanDefReachAt(cd, home, foe[i], r)) {
				dead = false;
				break;
			}
		}
	}
	if (dead != gReachDead[pd])
		AiLog("apex: reach-dead t=" + ai.teamId + " " + cd.GetName()
			+ " dead=" + (dead ? 1 : 0) + " r=" + int(Catalog::gMaxRange[pd]));
	gReachDead[pd] = dead;
	return dead;
}

// A line with no combat unit to judge (AA answers only what flies to it)
// reaches by default.
bool LineReaches(int plantDef)
{
	bool any = false;
	const array<int>@ prods = Catalog::gBuildsList[plantDef];
	for (uint i = 0; i < prods.length(); ++i) {
		const int pd = prods[i];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd))
			continue;
		const CCircuitDef@ cd = Catalog::Def(pd);
		if ((cd is null) || cd.IsRoleAny(Unit::Role::AA.mask))
			continue;
		if (!ReachDead(pd))
			return true;
		any = true;
	}
	return !any;
}

// A T1 ground line of ours cannot reach the enemy: the island start, where
// the water has to be taken early (his ruling 2026-09-27).
bool gLandLocked = false;
int gLandLockedAt = -999999;

bool LandLocked()
{
	if (ai.frame < gLandLockedAt + 10 * SECOND)
		return gLandLocked;
	gLandLockedAt = ai.frame;
	const bool was = gLandLocked;
	gLandLocked = false;
	int by = -1;
	for (int d = 1; (d <= Catalog::gDefCount) && !gLandLocked; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0) || (LineTier(d) != 1)
			|| (PlantClass(d) != PC_LAND) || !Producible(d))
			continue;
		gLandLocked = !LineReaches(d);
		if (gLandLocked)
			by = d;
	}
	if (gLandLocked != was)
		AiLog("apex: landlocked t=" + ai.teamId + " " + (gLandLocked ? 1 : 0)
			+ " by=" + ((by > 0) ? Catalog::Def(by).GetName() : "-"));
	return gLandLocked;
}

float LineUnitWorth(int pd)
{
	if (AmphibDead(pd) || ReachDead(pd))
		return 0.f;
	const float tFoeSpeed = FoeSpeedCap();
	float v = UnitPPC(pd) * WaterFightMul(pd);
	if (tFoeSpeed > 0.f)
		v *= 1.f + (Catalog::gSpeed[pd] / tFoeSpeed)
				* ai.GetTunable("apex_speed_worth", TUNE_SPEED_WORTH);
	v *= 1.f + (Catalog::gLosR[pd] / 1000.f)
			* ai.GetTunable("apex_los_worth", TUNE_LOS_WORTH);
	return v;
}

// The lines a commander's tree reaches, and their tier by unlock depth --
// Factory::userData only tiers the configured plants, so the underwater
// gantry read T1 and the scavenger labs (built by scavenger cons) ranked at all.
array<int> gLineTier;   // 0 = not in any commander's tree

int LineTier(int d)
{
	if (int(gLineTier.length()) <= Catalog::gDefCount) {
		gLineTier.resize(Catalog::gDefCount + 1);
		for (int i = 0; i <= Catalog::gDefCount; ++i)
			gLineTier[i] = 0;
		array<int> frontier;
		for (int i = 1; i <= Catalog::gDefCount; ++i) {
			const CCircuitDef@ cd = Catalog::Def(i);
			if ((cd !is null) && cd.IsRoleAny(Unit::Role::COMM.mask)) {
				gLineTier[i] = 1;
				frontier.insertLast(i);
			}
		}
		// a builder's tier is the tier of the plant that made it; a plant's
		// tier is its builder's
		while (frontier.length() > 0) {
			array<int> next;
			for (uint f = 0; f < frontier.length(); ++f) {
				const int b = frontier[f];
				const array<int>@ made = Catalog::gBuildsList[b];
				for (uint m = 0; m < made.length(); ++m) {
					const int d2 = made[m];
					if (gLineTier[d2] != 0)
						continue;
					if (Catalog::gMobile[d2]) {
						if (!Catalog::gBuilder[d2])
							continue;
						gLineTier[d2] = gLineTier[b];          // con of this tier
					} else if (Catalog::gBuildsList[d2].length() > 0) {
						// commanders are expanded first, so every plant a
						// commander places is T1; a con places the tier above
						gLineTier[d2] = (gLineTier[b] == 1 && Catalog::Def(b).IsRoleAny(Unit::Role::COMM.mask))
								? 1 : (gLineTier[b] + 1);
					} else {
						continue;
					}
					next.insertLast(d2);
				}
			}
			frontier = next;
		}
	}
	return (d >= 0 && d < int(gLineTier.length())) ? gLineTier[d] : 0;
}

// WHAT A LINE'S UNITS HAVE ACTUALLY TRADED (his ruling 2026-09-22: "per-unit
// performance absolutely should feed into factory selection"). Per unit, the
// exchange record from both sides of the matrix: our copies' record, and the
// enemy's copies of the same def against us -- in a mirror their Janus is
// evidence for a vehicle plant we have never built. The line reads its median
// combat unit; the plant is priced against the best line of its class and
// tier, so the order moves and the class's total does not.
array<float> gRecLine;
int gRecLineAt = -999999;
// Against its own line class's bar, as RecordRaw reads it: "a tank is judged
// as a tank" (his 2026-09-19). Read raw, a vehicle plant's tanks scored under a
// bot lab's skirmishers by construction and no seat ever opened vehicles.
float UnitRecordAny(int d)
{
	const CCircuitDef@ cd = Catalog::Def(d);
	const float bar = RecordBar(LineClassOf(d));
	return 0.5f * (ai.RecordRatio(cd, -1) + ai.RecordFoeRatio(cd, null))
			/ ((bar > 0.01f) ? bar : 1.f);
}

float RecordLineMul(int plantDef)
{
	if (int(gRecLine.length()) <= Catalog::gDefCount)
		gRecLine.resize(Catalog::gDefCount + 1);
	if (ai.frame >= gRecLineAt + MINUTE) {
		gRecLineAt = ai.frame;
		array<float> own(Catalog::gDefCount + 1, 0.f);
		array<float> best(12, 0.f);
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			gRecLine[d] = 1.f;
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
				|| (Catalog::gBuildsList[d].length() == 0) || (LineTier(d) == 0)
				|| !Producible(d))
				continue;
			array<float> r;
			const array<int>@ prods = Catalog::gBuildsList[d];
			for (uint i = 0; i < prods.length(); ++i) {
				if (Catalog::gAvailable[prods[i]] && LineCombat(prods[i]))
					r.insertLast(UnitRecordAny(prods[i]));
			}
			if (r.length() == 0)
				continue;
			r.sortAsc();
			own[d] = r[r.length() / 2];
			const int k = PlantClass(d) * 4 + ((LineTier(d) > 3) ? 3 : LineTier(d));
			if (own[d] > best[k])
				best[k] = own[d];
		}
		string row = "";
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (own[d] <= 0.f)
				continue;
			const int k = PlantClass(d) * 4 + ((LineTier(d) > 3) ? 3 : LineTier(d));
			gRecLine[d] = own[d] / best[k];
			if (PlantClass(d) == PC_LAND)
				row += " " + Catalog::Def(d).GetName() + "=" + formatFloat(gRecLine[d], "", 0, 2)
						+ "(" + formatFloat(own[d], "", 0, 2) + ")";
		}
		AiLog("apex: record-line t=" + ai.teamId + row);
	}
	return gRecLine[plantDef];
}

// WHAT THE TEAM ALREADY FIELDS.
//
// apexearth, watching a 4v4 on Comet Catcher 2026-09-01: "I'm still seeing us
// start with 4 bot labs on comet catcher. Enemy seems to have done 2 bot labs,
// 1 vehicle, and 1 air."
//
// Four players, one map, one valuation, no coordination -- so all four compute
// the same answer and all four build it. The duplicate-line rule right below
// this reads ComLen(), OUR OWN commitment ledger, so it cannot see a teammate's
// lab at all; the only team-aware thing in the whole plant want is the naval
// lead's distance. BARb ends up with 2 bots, a vehicle and an air plant and so
// has answers we do not.
//
// A teammate's line is NOT a duplicate of mine -- their build power does not
// claim my ground and their cons do not serve my sites. What it does cover is
// the PRODUCTION half: the unit types that line fields exist on the team
// whether I built it or not. So this discounts prodOwn only, exactly where
// FoeTierPlantMul and LineTerrainMul already apply, and leaves conHalf whole.
//
// Not exclusivity: nothing forbids a fourth bot lab. It simply prices below the
// first vehicle plant once three teammates already field bots, which is the
// difference between a rule and a value.
int gTeamPlantAt = -999999;
array<int> gTeamPlantN;
int gMatesNoGround = 0;     // AI mates (they publish "apexseat") with no ground army plant standing or in flight
int gOurFront = 0;          // ours, as published in "apexfront": 2 = a ground army plant standing or building
int gMatesGround = 0;       // AI mates that already field one
array<int> gGroundArmyPlant; // per def: 0 unknown, 1 yes, 2 no

bool GroundArmyPlant(int d)
{
	if (int(gGroundArmyPlant.length()) <= Catalog::gDefCount)
		gGroundArmyPlant.resize(Catalog::gDefCount + 1);
	if (gGroundArmyPlant[d] == 0) {
		bool yes = false;
		if (PlantClass(d) == PC_LAND) {
			const array<int>@ pr = Catalog::gBuildsList[d];
			for (uint i = 0; (i < pr.length()) && !yes; ++i) {
				const int p = pr[i];
				yes = Catalog::gAvailable[p] && Catalog::gMobile[p] && !Catalog::gBuilder[p] && !Catalog::gFlyer[p];
			}
		}
		gGroundArmyPlant[d] = yes ? 1 : 2;
	}
	return gGroundArmyPlant[d] == 1;
}

// HIS 11-14: "imagine the entire team goes air ... and then they don't have ground ... you need those tanky ground
// units to create a front line." The production half of a ground army plant carries the front line of every AI mate
// who fields none: 1 + w x those mates. Every mate on ground reads exactly today's price. A seat that already fields
// one carries that front: its next ground plant is priced as before (reviewer 11-15: 8x on a second lab in a 7v7).
// The front is ONE team need (team-thinks-as-one, his 11-15 "split it"): shared over every seat that answers or could,
// us, the mates without ground and the mates already on it, so seven air mates do not all turn to ground at once.
float TeamFrontMul(int d)
{
	const float w = ai.GetTunable("apex_team_front", 1.f);
	if ((w <= 0.f) || !GroundArmyPlant(d))
		return 1.f;
	TeamPlantRefresh();
	if (gOurFront >= 2)
		return 1.f;
	return 1.f + w * float(gMatesNoGround) / float(1 + gMatesNoGround + gMatesGround);
}

void TeamPlantRefresh()
{
	// Every seat elects its first lab in the same opening seconds; read on a
	// 10 s clock, all eight saw an empty team and all eight opened bots.
	if ((ai.frame - gTeamPlantAt < 10 * SECOND) && (Factory::gFactoryCount > 0))
		return;
	gTeamPlantAt = ai.frame;
	if (int(gTeamPlantN.length()) <= Catalog::gDefCount)
		gTeamPlantN.resize(Catalog::gDefCount + 1);
	for (int i = 0; i <= Catalog::gDefCount; ++i)
		gTeamPlantN[i] = 0;
	// Publish what WE hold, so every mate can read it.
	ai.PublishTeamValue("apexseat", 1.f);
	int front = 0;   // 0 no plant, 1 plants but no ground army plant, 2 a ground army plant (standing or building)
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int cd = gComDef[ci];
		if (Catalog::gBuildsList[cd].length() == 0)
			continue;
		if ((gComState[ci] != CS_FINISHED)
			&& ((gComTask[ci] is null)
				|| (Requests::Workers(gComTask[ci]) == 0)))
			continue;
		ai.PublishTeamValue("plant" + cd, 1.f);
		if (front < 2)
			front = GroundArmyPlant(cd) ? 2 : 1;
	}
	// The front term reads its own value, republished every refresh: "plant<d>" is never cleared, so a mate that
	// lost its ground lab read as still holding it, and one with no plant yet read as having no ground.
	gOurFront = front;
	ai.PublishTeamValue("apexfront", float(front));
	ai.PublishTeamValue("apexbeat", float(ai.frame + 1));
	array<Id>@ mates = ai.GetTeamIds();
	gMatesNoGround = 0;
	gMatesGround = 0;
	if (mates is null)
		return;
	array<bool> ground(mates.length(), false);
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0))
			continue;
		const bool ga = GroundArmyPlant(d);
		int n = 0;
		for (uint m = 0; m < mates.length(); ++m) {
			const int t = int(mates[m]);
			if (t == ai.teamId)
				continue;   // our own copies are the duplicate rule's job
			if (ai.ReadTeamValue(t, "plant" + d, 0.f) > 0.5f) {
				++n;
				if (ga)
					ground[m] = true;
			}
		}
		gTeamPlantN[d] = n;
	}
	// A mate counts when it has published lately (a dead seat stops), holds a plant, and none of them is ground army.
	for (uint m = 0; m < mates.length(); ++m) {
		const int t = int(mates[m]);
		if (t == ai.teamId)
			continue;
		const float beat = ai.ReadTeamValue(t, "apexbeat", 0.f);
		if ((beat <= 0.f) || (float(ai.frame) - beat > 90.f * SECOND))
			continue;
		const float mf = ai.ReadTeamValue(t, "apexfront", 0.f);
		if ((mf > 0.5f) && (mf < 1.5f))
			++gMatesNoGround;
		else if (mf >= 1.5f)
			++gMatesGround;
	}
}

// The production half's discount for a line the team already fields. 1.0 when
// nobody has it; falling as mates take it up, never to zero -- a fourth copy
// still produces, it is just no longer the team's best use of the metal.
float TeamLineMul(int d)
{
	if (ai.GetTunable("apex_team_line", TUNE_TEAM_LINE) <= 0.f)
		return 1.f;
	TeamPlantRefresh();
	if (int(gTeamPlantN.length()) <= d)
		return 1.f;
	const float w = ai.GetTunable("apex_team_line", TUNE_TEAM_LINE);
	return 1.f / (1.f + w * float(gTeamPlantN[d]));
}

// DISCOVERY TRIES OTHER PLANTS. The opening plant is an argmax at the first
// election, before any enemy is seen, and opened with a bot lab in 152 of 152
// games (BARb: 85 bot / 67 vehicle) -- the nets never saw anything else. In a
// discovery game each ground plant type carries one multiplier rolled for the
// whole game (e^(1.5 N)), so openings and T2 plant types vary and their
// outcomes are recorded; nnMult keeps the market's own value in the record.
array<float> gPlantExpMult;
void PlantExpApply(int d, Want& c)
{
	NnExploreRoll();
	if (!gNnExplore || (c.value <= 0.f) || (d < 0) || Catalog::gFlyer[d])
		return;
	const array<int>@ made = Catalog::gBuildsList[d];
	bool fliesOnly = (made.length() > 0);
	for (uint i = 0; fliesOnly && (i < made.length()); ++i)
		fliesOnly = Catalog::gFlyer[made[i]] || !Catalog::gMobile[made[i]];
	// An air plant varies too, once a ground plant stands: the opening stays
	// ground (his 10-02).
	if (fliesOnly && (Factory::gFacUnits.length() == 0))
		return;
	if (gPlantExpMult.length() <= uint(d)) {
		const uint was = gPlantExpMult.length();
		gPlantExpMult.resize(d + 1);
		for (uint i = was; i < gPlantExpMult.length(); ++i)
			gPlantExpMult[i] = 0.f;
	}
	if (gPlantExpMult[d] <= 0.f)
		gPlantExpMult[d] = pow(2.7182818f, 1.0f * NnGauss());
	c.value *= gPlantExpMult[d];
	c.nnMult *= gPlantExpMult[d];
}

// HANDS ARE HANDS (TUNE_HANDS_ONCE; his 10-17: the T2 lab starts its T2 cons and an advanced air
// plant goes up beside it -- fusions and upgraded mexes first, air once the economy carries it).
// reachKin counts copies within a domain, so a T2 lab already making T2 cons left an advanced air
// plant's build-power half at full price. Here every finished or manned plant of any domain that
// makes a builder of at least this plant's builder tier is the same hands.
int gHoOn = -1;
bool HandsOnceOn()
{
	if (gHoOn < 0)
		gHoOn = (ai.GetTunable("apex_hands_once", TUNE_HANDS_ONCE) > 0.f) ? 1 : 0;
	return gHoOn > 0;
}

// A DOMINATED BUILDER ADDS NO HANDS (his 10-20: "why do we believe the vehicle plant pays
// its cost within the horizon? Its vehicles are all too slow to keep up"). A plant standing or manned that already
// makes a builder reaching as far and moving at least as fast answers every job this plant's builder could: its
// constructor half is worth nothing here, whatever domain it is in.
bool HandsDominated(int d, int con)
{
	if (!Catalog::ValidId(con))
		return false;
	const float myReach = PlantReachOf(d);
	const float myMob = MobilityMult(con);
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int rd = gComDef[ci];
		if ((rd == d) || (Catalog::gBuildsList[rd].length() == 0) || (PlantReachOf(rd) < myReach))
			continue;
		if ((gComState[ci] != CS_FINISHED)
			&& ((gComTask[ci] is null) || (Requests::Workers(gComTask[ci]) == 0)))
			continue;
		const array<int>@ ps = Catalog::gBuildsList[rd];
		for (uint p = 0; p < ps.length(); ++p) {
			const int pd = ps[p];
			if (Catalog::gAvailable[pd] && Catalog::gMobile[pd] && Catalog::gBuilder[pd]
				&& (MobilityMult(pd) >= myMob) && (DefTier(pd) >= DefTier(con)))
				return true;
		}
	}
	return false;
}

int HandKinOf(int d, int con)
{
	if (!Catalog::ValidId(con))
		return 0;
	const int tier = DefTier(con);
	int n = 0;
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int rd = gComDef[ci];
		if ((rd == d) || (Catalog::gBuildsList[rd].length() == 0))
			continue;
		if ((gComState[ci] != CS_FINISHED)
			&& ((gComTask[ci] is null) || (Requests::Workers(gComTask[ci]) == 0)))
			continue;
		const array<int>@ ps = Catalog::gBuildsList[rd];
		for (uint p = 0; p < ps.length(); ++p) {
			const int pd = ps[p];
			if (Catalog::gAvailable[pd] && Catalog::gMobile[pd] && Catalog::gBuilder[pd] && (DefTier(pd) >= tier)) {
				++n;
				break;
			}
		}
	}
	return n;
}

int gPlantPaybackCut = 0, gPlantPaybackLogAt = 0;
// Why a plant was not priced for a commander, at most one line every 20 s a reason (Battle Blitz: surplus metal and
// no second lab).
dictionary gPlantSkipAt;
void PlantSkipNote(CCircuitUnit@ unit, int d, const string& in why)
{
	if ((unit is null) || (!unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && !((d > 0) && AirPlant(d) && (PlantTier(d) >= 2))))
		return;
	const string key = why + ":" + d;
	int at = -100000;
	gPlantSkipAt.get(key, at);
	if (ai.frame - at < 20 * SECOND)
		return;
	gPlantSkipAt.set(key, ai.frame);
	AiLog("apex: plant-skip t=" + ai.teamId + " " + ((d > 0) ? Catalog::Def(d).GetName() : "-") + " why=" + why
		+ " fac=" + Factory::gFactoryCount + " over=" + int(OverflowM()));
}


// apex-patch (local) 99u: SHIPYARDS BEFORE EXTRA LAND PLANTS WHILE WASTING (user 2026-12-10: "before building extra
// land buildings due to wasting resources add shipyards first (either commander or air con) then the land
// buildings"). On a water map, while the wealth waiver holds, one T1 yard is owed, and one T2 yard once we stand at
// T2. Owned or in the plant ledger counts as had. Until had, no other plant is proposed, and a builder that can
// build the owed yard proposes it past the naval-lead and marginal-line gates. Released after apex_yard_first_s
// owed with no yard started, so an unplaceable yard cannot hold the land plants forever.
int gYfGaveTier = 0;   // review 99u: the tier given up on
int gYfTier = 0;   // 0 none owed, 1 a T1 yard, 2 a T2 yard
int gYfSince = -1;
int gYfLogAt = 0;

int YardHave(int yhTier)
{
	int yhN = 0;
	const array<int>@ yhOwn = OwnedDefs();
	for (uint oi = 0; oi < yhOwn.length(); ++oi) {
		const int yhD = yhOwn[oi];
		if ((gOwnCount[yhD] > 0) && !Catalog::gMobile[yhD] && (Catalog::gBuildsList[yhD].length() > 0)
			&& (PlantClass(yhD) == PC_WATER) && PlantMakesShips(yhD) && ((PlantTier(yhD) >= 2) == (yhTier >= 2)))
			yhN += gOwnCount[yhD];
	}
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int yhC = gComDef[ci];
		if ((gComState[ci] != CS_FINISHED) && Catalog::ValidId(yhC) && !Catalog::gMobile[yhC]
			&& (Catalog::gBuildsList[yhC].length() > 0) && (PlantClass(yhC) == PC_WATER) && PlantMakesShips(yhC)
			&& ((PlantTier(yhC) >= 2) == (yhTier >= 2)))
			++yhN;
	}
	AllyStaticsSync();
	for (uint s = 0; s < gAllyStDef.length(); ++s) {
		const int yhA = gAllyStDef[s];
		if (Catalog::ValidId(yhA) && !Catalog::gMobile[yhA] && (Catalog::gBuildsList[yhA].length() > 0)
			&& (PlantClass(yhA) == PC_WATER) && PlantMakesShips(yhA) && ((PlantTier(yhA) >= 2) == (yhTier >= 2)))
			++yhN;   // review 99u: an ally's yard is the team's
	}
	return yhN;
}

// Can this def build a yard of the owed tier?
bool YardBuilder(int ybU, int ybTier)
{
	const array<int>@ ybB = Catalog::BuildsOf(ybU);
	for (uint i = 0; i < ybB.length(); ++i) {
		const int ybD = ybB[i];
		if (Catalog::gAvailable[ybD] && !Catalog::gMobile[ybD] && !Catalog::gSub[ybD]
			&& (Catalog::gBuildsList[ybD].length() > 0) && (PlantClass(ybD) == PC_WATER) && PlantMakesShips(ybD)
			&& ((PlantTier(ybD) >= 2) == (ybTier >= 2)))
			return true;
	}
	return false;
}

// apex-patch (local) 112: CONTEST THE SEA (his 2026-12-11: "how come the normal barbs build sea so much better than
// APEX"). The enemy had 5 yards and 16-19 ships; one of our eight seats had a yard, priced near zero everywhere else
// (yard-gain reach=0.05 dominated=1) and 99u's owed yard waits on overflow and stops at one per team. While the enemy
// has a navy, each seat with a reachable shore near home owes its OWN T1 yard until the team matches their count.
// Our own yards, standing or ordered by the commander, any tier: YardHave without the allies.
int YardOwnN()
{
	int soN = 0;
	const array<int>@ soOwn = OwnedDefs();
	for (uint oi = 0; oi < soOwn.length(); ++oi) {
		const int soD = soOwn[oi];
		if ((gOwnCount[soD] > 0) && !Catalog::gMobile[soD] && (Catalog::gBuildsList[soD].length() > 0)
			&& (PlantClass(soD) == PC_WATER) && PlantMakesShips(soD))
			soN += gOwnCount[soD];
	}
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int soC = gComDef[ci];
		if ((gComState[ci] != CS_FINISHED) && Catalog::ValidId(soC) && !Catalog::gMobile[soC]
			&& (Catalog::gBuildsList[soC].length() > 0) && (PlantClass(soC) == PC_WATER) && PlantMakesShips(soC))
			++soN;
	}
	return soN;
}
// apex-patch (local) 123: SUPREME ISTHMUS SEA SEATS (user 2026-12-18; spec docs/superpowers/specs/
// 2026-12-18-apex-isthmus-sea-design.md). A bot whose commander spawned within apex_isth_seat_r of start position 5,
// 3, 2 or 4 of a 12288x12288 map opens with a T1 yard at that seat's sea spot, with apex_isth_nano construction
// turrets on the shore beside it; seats 5 and 4 move to a backup spot once a yard of ours has stood and none is left.
// ACCEPTED: another map of the same size with a spawn near a seat tries the spot 3 times, then gives up.
// ACCEPTED: the turrets are counted by orders, so one that dies is not replaced.
int gIsSeat = -2;            // -2 not checked yet, -1 none, else the start position index
bool gIsBackup = false;      // seats 5 and 4: the main yard was lost
bool gIsStood = false;       // a yard of ours has stood since the current spot was taken
bool gIsNear = false;        // 134: the backup spot is nearer home, so it is the first spot and main the rebuild
bool gIsGo = false;          // 134: the base is up (or the time ran out): the first yard may go
int gIsWaitLogAt = 0;
int gIsEStallAt = -999999;   // 134: the last frame an energy stall was seen
int gIsYardTries = 0;
int gIsYardTryAt = -999999;
bool gIsYardGaveUp = false;
int gIsNanoN = 0;            // construction turrets ordered at the current shore point
int gIsNanoTries = 0;
int gIsNanoTryAt = -999999;
array<float> gIsTab = {      // seat, start x, z, main x, z, main shore x, z, backup x, z (-1 none), backup shore x, z
	5.f, 730.f, 7300.f, 3256.f, 6476.f, 3378.f, 6373.f, 730.f, 4256.f, 768.f, 4476.f,
	3.f, 4800.f, 11100.f, 5787.f, 10600.f, 5550.f, 10641.f, -1.f, -1.f, -1.f, -1.f,
	2.f, 7400.f, 1200.f, 5876.f, 740.f, 5996.f, 532.f, -1.f, -1.f, -1.f, -1.f,
	4.f, 11600.f, 5000.f, 8381.f, 6253.f, 8381.f, 6141.f, 11280.f, 7952.f, 11316.f, 7747.f };
const uint IS_W = 11;
// The table row of our seat, or -1. Decided once, when home is known.
int IsRow()
{
	if (gIsSeat == -2) {
		if (!Builder::gHomeSet)
			return -1;
		gIsSeat = -1;
		if ((ai.GetTunable("apex_isth_sea", TUNE_ISTH_SEA) > 0.f) && (int(AiTerrainWidth()) == 12288)
			&& (int(AiTerrainHeight()) == 12288))
		{
			const float isR = ai.GetTunable("apex_isth_seat_r", TUNE_ISTH_SEAT_R);
			for (uint ir = 0; ir < gIsTab.length() / IS_W; ++ir) {
				const AIFloat3 isS(gIsTab[ir * IS_W + 1], 0.f, gIsTab[ir * IS_W + 2]);
				if (Builder::gHomePos.distance2D(isS) <= isR) {
					gIsSeat = int(gIsTab[ir * IS_W]);
					if (gIsTab[ir * IS_W + 7] >= 0.f) {   // 134: the nearer of the two spots first
						const AIFloat3 isMain(gIsTab[ir * IS_W + 3], 0.f, gIsTab[ir * IS_W + 4]);
						const AIFloat3 isBack(gIsTab[ir * IS_W + 7], 0.f, gIsTab[ir * IS_W + 8]);
						gIsNear = Builder::gHomePos.distance2D(isBack) < Builder::gHomePos.distance2D(isMain);
					}
					AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=seat home="
						+ int(Builder::gHomePos.x) + "," + int(Builder::gHomePos.z));
				}
			}
		}
	}
	if (gIsSeat < 0)
		return -1;
	for (uint jr = 0; jr < gIsTab.length() / IS_W; ++jr) {
		if (int(gIsTab[jr * IS_W]) == gIsSeat)
			return int(jr);
	}
	return -1;
}
// apex-patch (local) 163 (spec docs/superpowers/specs/2026-12-19-apex-sea-yard-reach-design.md): A WET YARD IS WORKED ONLY BY A HAND THAT
// CAN REACH IT. Isthmus 12-19: a land-only corcv held the commander's yard order at (3256,6476) and died unreach-safe twice (gap 756,
// range 196), then the seat gave up for good and never tried its second spot.
bool gIsAlt = false;            // 163: the other of the seat's two spots is the one in use
int gIsYardWaitTo = 0;          // 163: both spots failed twice; no new try before this frame
int gYrLogAt = 0;
bool SeaYardOn()
{
	return ai.GetTunable("apex_sea_yard_reach", TUNE_SEA_YARD_REACH) > 0.f;
}
// apex-patch (local) 193: the general rules threw the seat's first yard away without trying its site (2026-12-20, seat 5: priced
// at exactly 0 at 4.0 min, then kept off by an extractor walk at 4.6), and both counted as tries at the primary spot. A
// sea seat's yard and shore turrets are now placed whatever their price and kept once ordered, the yard also takes its hand
// off a job he is still walking to, and only an order that reached ExecuteWant counts as a try.
bool IsSeaWhy(const string& in iyWhy)
{
	return SeaYardOn() && ((iyWhy == "isthsea") || (iyWhy == "isthnano"));
}
void IsSeaTried(const string& in iyWhy)
{
	if (iyWhy == "isthsea")
		++gIsYardTries;
	else if (iyWhy == "isthnano")   // apex-patch (local) 198: decide.as also keeps the beach turrets
		++gIsNanoTries;
}
// a plant that makes ships and stands on water
bool IsWetYardDef(CCircuitDef@ iwD)
{
	if (iwD is null)
		return false;
	const int iwId = int(iwD.id);
	return !Catalog::gMobile[iwId] && (Catalog::gBuildsList[iwId].length() > 0) && (PlantClass(iwId) == PC_WATER) && PlantMakesShips(iwId);
}
// commander, amphibious, ship, hover, submarine or air: matched by def properties
bool YardHandOk(CCircuitUnit@ yhU)
{
	const CCircuitDef@ yhD = yhU.circuitDef;   // 163 fix: circuitDef is const
	const int yhId = int(yhD.id);
	return yhD.IsRoleAny(Unit::Role::COMM.mask) || Catalog::gAmphib[yhId] || Catalog::gFloater[yhId] || Catalog::gSub[yhId]
		|| Catalog::gFlyer[yhId];
}
// the hand can stand within its build range of the site (unknown ground counts as reachable, as decide.as)
bool YardReachOk(CCircuitUnit@ yrU, const AIFloat3& in yrAt)
{
	const int yrId = int(yrU.circuitDef.id);
	const float yrRange = Catalog::gBuildDist[yrId] - 16.f;   // 163 review: as the C++ unreach test
	const AIFloat3 yrUp = yrU.GetPos(ai.frame);
	if (!ai.CanDefReachAt(Catalog::Def(yrId), yrUp, yrUp, yrRange))
		return true;
	return ai.CanDefReachAt(Catalog::Def(yrId), yrUp, yrAt, yrRange);
}
// true when this hand may not be given this wet yard task
bool YardRefuse(CCircuitUnit@ yfU, CCircuitDef@ yfD, const AIFloat3& in yfAt)
{
	if ((yfU is null) || (yfU.circuitDef is null) || !SeaYardOn() || !OnMap(yfAt) || !IsWetYardDef(yfD) || YardHandOk(yfU))
		return false;
	if (YardReachOk(yfU, yfAt))
		return false;
	if (ai.frame >= gYrLogAt) {
		gYrLogAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: yard-refuse t=" + ai.teamId + " u=" + yfU.id + " at=" + int(yfAt.x) + "," + int(yfAt.z)
			+ " gap=" + int(yfU.GetPos(ai.frame).distance2D(yfAt)) + " range=" + int(Catalog::gBuildDist[int(yfU.circuitDef.id)]));   // gap: straight line
	}
	return true;
}
// 163 review: a yard order no hand has worked for 120 s is dropped, so the seat's try logic issues it again
int gYodAt = 0;
void YardOrphanDrop()
{
	if (ai.frame < gYodAt)
		return;
	gYodAt = ai.frame + 10 * SECOND;
	for (uint yoI = 0; yoI < Requests::gLive.length(); ++yoI) {
		IUnitTask@ yoT = Requests::gLive[yoI];
		if ((yoT is null) || yoT.IsDead() || !IsWetYardDef(yoT.buildDef))
			continue;
		if ((Requests::Workers(yoT) == 0) && (ai.frame - Requests::gLiveAt[yoI] > 120 * SECOND)) {
			AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=orphan-drop");
			yoT.Abort();
			break;
		}
	}
}
// the yard moved toward the shore: buildable, within 600 of the spot, and in the hand's reach
bool YardSnap(CCircuitUnit@ ysU, CCircuitDef@ ysD, const AIFloat3& in ysFrom, const AIFloat3& in ysShore, AIFloat3& out ysOut)
{
	ysOut = ysFrom;
	for (int ysI = 1; ysI <= 8; ++ysI) {
		const float ysT = float(ysI) * 0.125f;
		const AIFloat3 ysP(ysFrom.x + (ysShore.x - ysFrom.x) * ysT, 0.f, ysFrom.z + (ysShore.z - ysFrom.z) * ysT);
		if (!OnMap(ysP))
			continue;
		const AIFloat3 ysS = ai.FindBuildSiteNear(ysD, ysP, 150.f);
		if (!OnMap(ysS) || (ysS.distance2D(ysFrom) > 600.f) || NearBlockedFor(ysS, int(ysD.id)))
			continue;
		if (YardReachOk(ysU, ysS)) {
			ysOut = ysS;
			return true;
		}
	}
	return false;
}
// Our current yard spot and its shore point.
void IsSpot(int isRow, AIFloat3 &out isYard, AIFloat3 &out isShore)
{
	uint ib = uint(isRow) * IS_W + 3;   // apex-patch (local) 128: no `7u` literals in this AngelScript (bots failed to load)
	if (((gIsBackup != gIsNear) != gIsAlt) && (gIsTab[uint(isRow) * IS_W + 7] >= 0.f))   // 134: gIsNear swaps the two; 163: gIsAlt swaps back
		ib = uint(isRow) * IS_W + 7;
	isYard = AIFloat3(gIsTab[ib], 0.f, gIsTab[ib + 1]);
	isShore = AIFloat3(gIsTab[ib + 2], 0.f, gIsTab[ib + 3]);
	isYard.y = ai.GetElevationAt(isYard);
	isShore.y = ai.GetElevationAt(isShore);
}
// Our own finished yards (OwnedDefs counts finished units).
int IsYardStanding()
{
	int isN = 0;
	const array<int>@ isOwn = OwnedDefs();
	for (uint oi = 0; oi < isOwn.length(); ++oi) {
		const int isD = isOwn[oi];
		if ((gOwnCount[isD] > 0) && !Catalog::gMobile[isD] && (Catalog::gBuildsList[isD].length() > 0)
			&& (PlantClass(isD) == PC_WATER) && PlantMakesShips(isD))
			isN += gOwnCount[isD];
	}
	return isN;
}
// Track the main yard's loss: a yard has stood and none of ours is left, standing or ordered.
void IsLossPoll(int isRow)
{
	if (IsYardStanding() > 0) {
		gIsStood = true;
		return;
	}
	if (!gIsStood || (YardOwnN() > 0))
		return;
	gIsStood = false;
	gIsYardTries = 0;
	gIsYardGaveUp = false;
	gIsAlt = false;   // 163
	gIsYardWaitTo = 0;
	if (SeaYardOn()) {
		// 163 review: after a loss the seat goes back to its primary spot, not to the one that just died; the spot flags reset together
		gIsBackup = false;
		gIsNanoN = 0;
		gIsNanoTries = 0;
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=lost spot=primary");
		return;
	}
	if (!gIsBackup && (gIsTab[uint(isRow) * IS_W + 7] >= 0.f)) {
		gIsBackup = true;
		gIsNanoN = 0;
		gIsNanoTries = 0;
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=backup");
	}
}
// apex-patch (local) 134 (user 2026-12-18: "start normally at its starting location ... not just metal, but also a
// local lab and energy ... then expand to one of the two spots for sea"). The base is up when every metal spot within
// apex_isth_base_r of home has a mex of ours, a land factory of ours stands, and no energy stall was seen for 30 s;
// or at apex_isth_go_s. Latched.
bool IsBaseUp()
{
	if (gIsGo)
		return true;
	CacheSpots();
	const float ibR = ai.GetTunable("apex_isth_base_r", TUNE_ISTH_BASE_R);
	int ibN = 0, ibHave = 0, ibAlly = 0;
	CCircuitDef@ ibMex = SideDef3("armmex", "cormex", "legmex");   // 141
	for (uint ibI = 0; ibI < gAllSpots.length(); ++ibI) {
		if (gAllSpots[ibI].distance2D(Builder::gHomePos) > ibR)
			continue;
		++ibN;
		if (OnMap(NearestMex(gAllSpots[ibI], 48.f)))
			++ibHave;
		else if ((ibMex !is null) && ai.MexAllyBlocked(ibMex, gAllSpots[ibI])) {
			++ibHave;   // apex-patch (local) 141: an ally holds it (his Isthmus 12-19: t0 took one of t5's four)
			++ibAlly;
		}
	}
	bool ibLab = false;
	const array<int>@ ibOwn = OwnedDefs();
	for (uint ibO = 0; ibO < ibOwn.length(); ++ibO) {
		const int ibD = ibOwn[ibO];
		if ((gOwnCount[ibD] > 0) && !Catalog::gMobile[ibD] && (Catalog::gBuildsList[ibD].length() > 0)
			&& (PlantClass(ibD) == PC_LAND))
		{
			ibLab = true;
			break;
		}
	}
	const bool ibE = (ai.frame - gIsEStallAt) >= 30 * SECOND;
	const bool ibTime = ai.frame >= int(ai.GetTunable("apex_isth_go_s", TUNE_ISTH_GO_S)) * SECOND;
	if ((ibHave >= ibN) && ibLab && ibE) {
		gIsGo = true;
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=go why=base spots=" + ibHave
			+ "/" + ibN + " ally=" + ibAlly);
		return true;
	}
	if (ibTime) {
		gIsGo = true;
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=go why=time spots=" + ibHave
			+ "/" + ibN + " ally=" + ibAlly + " lab=" + (ibLab ? 1 : 0) + " estall=" + (ibE ? 0 : 1));
		return true;
	}
	if (ai.frame >= gIsWaitLogAt) {
		gIsWaitLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=wait spots=" + ibHave + "/" + ibN
			+ " ally=" + ibAlly + " lab=" + (ibLab ? 1 : 0) + " estall=" + (ibE ? 0 : 1));
	}
	return false;
}
// apex-patch (local) 141 (user 2026-12-19, spec docs/superpowers/specs/2026-12-19-apex-isthmus-sea-yard-design.md):
// a request for the sea seat's T1 yard while it has none is not held by the request queue's concentration cap.
bool IsSeaYardAsk(CCircuitDef@ syDef)
{
	if ((syDef is null) || (IsRow() < 0) || gIsYardGaveUp || (YardOwnN() > 0))
		return false;
	CCircuitDef@ syY = SideDef3("armsy", "corsy", "legsy");
	return (syY !is null) && (int(syDef.id) == int(syY.id));
}
// apex-patch (local) 141: a sea seat starts no T2 or T3 plant before its first yard is ordered. Latched off once
// the yard is ordered, the seat gives up or moves to its backup, or apex_isth_t2_hold_s has passed.
int gIyhAt = -1;
bool gIyhOn = false;
bool gIyhDone = false;
int gIyhLogAt = 0;
int gIyhDropped = 0;
bool IsthYardHold()
{
	if (gIyhAt == ai.frame)
		return gIyhOn;
	gIyhAt = ai.frame;
	if (gIyhDone || (IsRow() < 0)) {
		gIyhOn = false;
		return false;
	}
	const float iyhCap = ai.GetTunable("apex_isth_t2_hold_s", TUNE_ISTH_T2_HOLD_S);
	string iyhWhy = "";
	if (YardOwnN() > 0)
		iyhWhy = "yard";
	else if (gIsYardGaveUp)
		iyhWhy = "gave-up";
	else if (gIsBackup)
		iyhWhy = "backup";
	else if ((iyhCap <= 0.f) || (ai.frame >= int(iyhCap) * SECOND))
		iyhWhy = "time";
	gIyhOn = (iyhWhy == "");
	if (!gIyhOn) {
		gIyhDone = true;
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=t2free why=" + iyhWhy
			+ " dropped=" + gIyhDropped);
	}
	return gIyhOn;
}
void IsthYardHoldNote(int iyhN)
{
	gIyhDropped += iyhN;
	if (ai.frame >= gIyhLogAt) {
		gIyhLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=t2hold dropped=" + gIyhDropped);
	}
}
// The forced want for this builder, or null: the yard while we have none, then the shore turrets.
Want@ IsSeaWant(CCircuitUnit@ isU)
{
	const int isRow = IsRow();
	if (isRow < 0)
		return null;
	IsLossPoll(isRow);
	if (!gIsGo && aiEconomyMgr.isEnergyStalling)   // 134: sampled on every builder's decision, not only the commander's
		gIsEStallAt = ai.frame;
	AIFloat3 isYard, isShore;
	IsSpot(isRow, isYard, isShore);
	const int isUd = int(isU.circuitDef.id);
	if (YardOwnN() == 0) {
		// 163 review: an amphibious constructor may take a new yard order too; an orphaned yard task is dropped so the retry re-issues it
		if (gIsYardGaveUp || !(isU.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || (SeaYardOn() && Catalog::gAmphib[isUd])))
			return null;
		YardOrphanDrop();
		if (!gIsStood && !gIsBackup && !IsBaseUp())   // apex-patch (local) 134: the first yard waits for the base
			return null;
		if (SeaYardOn()) {
			// 163: two tries at a spot, then the seat's other spot; both twice, then wait and begin again (never given up for good)
			if (ai.frame < gIsYardWaitTo)
				return null;
			if (gIsYardTries >= 2) {
				gIsYardTries = 0;
				if (!gIsAlt && (gIsTab[uint(isRow) * IS_W + 7] >= 0.f)) {
					gIsAlt = true;
					AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=switch spot=secondary");
				} else {
					gIsAlt = false;
					gIsYardWaitTo = ai.frame + int(ai.GetTunable("apex_sea_yard_retry_s", TUNE_SEA_YARD_RETRY_S)) * SECOND;
					AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=wait why=both-failed");
					return null;
				}
				IsSpot(isRow, isYard, isShore);
			}
		} else if (gIsYardTries >= 3) {
			gIsYardGaveUp = true;
			AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what=yard at="
				+ int(isYard.x) + "," + int(isYard.z));
			return null;
		}
		if (ai.frame - gIsYardTryAt < 20 * SECOND)
			return null;
		CCircuitDef@ isY = SideDef3("armsy", "corsy", "legsy");
		if ((isY is null) || (Catalog::BuildsOf(isUd).find(int(isY.id)) < 0)) {
			gIsYardGaveUp = true;
			AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what=no-yard-def");
			return null;
		}
		gIsYardTryAt = ai.frame;
		if (!SeaYardOn())   // 193: else counted when it executes (IsSeaTried)
			++gIsYardTries;
		// 163: the asker must reach the spot; if not, the yard is moved toward the shore, else left to the commander
		AIFloat3 isAt = isYard;
		string isReach = "ok";
		if (SeaYardOn() && !YardHandOk(isU) && !YardReachOk(isU, isYard)) {   // 163 review: only a land-only asker gets a snapped site
			AIFloat3 isSn;
			if (YardSnap(isU, isY, isYard, isShore, isSn)) {
				isAt = isSn;
				isReach = "snap";
			} else {
				isReach = "none";
			}
		}
		AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=try n=" + (gIsYardTries + (SeaYardOn() ? 1 : 0)) + " at="
			+ int(isAt.x) + "," + int(isAt.z) + " from=" + int(isU.GetPos(ai.frame).distance2D(isAt))
			+ " spot=" + (gIsAlt ? "secondary" : "primary") + " by=" + isU.circuitDef.GetName() + " reach=" + isReach);
		Want@ isW = Want();
		isW.kind = WK_PLANT;
		@isW.def = isY;
		isW.pos = isAt;
		isW.posted = true;
		ValueOf(int(isY.id), 1.f, 0.f, Catalog::gBuildPower[isUd], isW);
		return isW;
	}
	const int isNeed = int(ai.GetTunable("apex_isth_nano", TUNE_ISTH_NANO));
	if ((gIsNanoN >= isNeed) || (gIsNanoTries >= isNeed + 3) || (ai.frame - gIsNanoTryAt < 20 * SECOND))
		return null;
	CCircuitDef@ isT = SideDef3("armnanotc", "cornanotc", "legnanotc");
	if ((isT is null) || (Catalog::BuildsOf(isUd).find(int(isT.id)) < 0)) {
		if (isT is null) {   // review 123: say so once, rather than never building them
			gIsNanoTries = isNeed + 3;
			AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what=no-nano-def");
		}
		return null;
	}
	if (isU.GetPos(ai.frame).distance2D(isShore) > 2500.f)
		return null;
	gIsNanoTryAt = ai.frame;
	if (!SeaYardOn())   // 193
		++gIsNanoTries;
	Want@ isN = Want();
	isN.kind = WK_NANO;
	isN.spotId = NS_YARD;
	@isN.def = isT;
	isN.pos = isShore;
	isN.posted = true;
	ValueOf(int(isT.id), 1.f, 0.f, Catalog::gBuildPower[isUd], isN);
	return isN;
}
// apex-patch (local) 198 (spec docs/superpowers/specs/2026-12-20-apex-isthmus-beach-design.md): BEACH DEFENCES FOR THE ISTHMUS SEA SEATS
// (user 2026-12-20: "both t6 and t14 are being raided from their end beaches ... after they establish a shipyard, they need to build some
// static defenses t1 and then t2 at those areas"). Seats 5, 3, 4 and 2 each have a landing beach and a shore point by the base. Once the
// seat's first yard has stood and its construction turrets are ordered, one hand at a time puts up, per point, T1 (a light and a heavy ground
// turret, one anti-air) and then T2 (two ground, one anti-air), by the raid posts' own lists (protect_wall.as RdpList) and helper cap.
// Counted by what stands (own and allied, HfStanding), so a lost turret is ordered again once the point is calm.
// ACCEPTED: the construction turrets count as done when ordered (as 123), not when standing.
// ACCEPTED: a point no hand of ours can reach waits until one can; the commander and metal-field hands are never asked.
const uint ISB_W = 4;   // seat, kind (0 beach, 1 shore), x, z
const uint ISB_N = 6;   // counts per point: dom * 3 + cls (ground light, ground heavy, ground T2, air light, air heavy, air T2)
array<float> gIsbTab = {
	5.f, 0.f, 600.f, 5120.f,
	5.f, 1.f, 480.f, 6300.f,
	3.f, 0.f, 7300.f, 11290.f,
	3.f, 1.f, 6080.f, 11152.f,
	4.f, 0.f, 11688.f, 7168.f,
	4.f, 1.f, 11808.f, 5988.f,
	2.f, 0.f, 4988.f, 998.f,
	2.f, 1.f, 6208.f, 1136.f };
array<int> gIsbC(48, 0);          // standing turrets per table row and count slot
array<int> gIsbPrev(8, -1);       // the row's total at the last poll (-1 none yet)
array<int> gIsbRestTo(8, -1);
array<int> gIsbSkipK(40, -1);     // per row and item: no site found, skipped until
array<int> gIsbNoSiteAt(40, -999999);   // per row and item: the last frame the site search found none (a T1 item then counts as done for 5 min)
array<int> gIsbLogAt(8, -999999);       // per row: the last skip line
array<int> gIsbReachLogAt(8, -999999);  // per row: the last noreach line
int gIsbYardAt = 0;               // the last frame a yard of ours was known to stand
array<int> gIsbLossF(24, -999999);   // the last three loss frames per row, oldest first
array<int> gIsbTries(8, 0);       // orders at the row with no new turret standing since
array<bool> gIsbHot(8, false);
array<int> gIsbSiteAt(8, -999999);
array<int> gIsbSiteDef(8, -1);
array<float> gIsbSiteX(8, 0.f);
array<float> gIsbSiteZ(8, 0.f);
int gIsbPollAt = 0;
int gIsbReadyAt = 0;
bool gIsbYard = false;            // a yard of ours has stood (latched: its loss does not stop the beach)
bool gIsbReady = false;
int gIsbTryAt = -999999;
int gIsbLastPt = -1;
int gIsbOrdAt = -999999;
int gIsbOrdDef = -1;              // the order in flight (or the last one): its def and site, so a re-order lands on the same frame
float gIsbOrdX = 0.f;
float gIsbOrdZ = 0.f;
Want@ gIsbLast = null;           // the last beach want made: ExecuteWant places exactly this one
IUnitTask@ gIsbOrdTask = null;    // the order in flight
bool IsbOn()
{
	return (ai.GetTunable("apex_isth_beach", TUNE_ISTH_BEACH) > 0.f) && (IsRow() >= 0);
}
// D5 (every map): the same switch
bool IsbWaterOn()
{
	return ai.GetTunable("apex_isth_beach", TUNE_ISTH_BEACH) > 0.f;
}
float IsbR()
{
	return ai.GetTunable("apex_isth_beach_r", TUNE_ISTH_BEACH_R);
}
bool IsbMine(uint ibmR)
{
	return int(gIsbTab[ibmR * ISB_W]) == gIsSeat;
}
AIFloat3 IsbPt(uint ibpR)
{
	AIFloat3 ibpP(gIsbTab[ibpR * ISB_W + 2], 0.f, gIsbTab[ibpR * ISB_W + 3]);
	ibpP.y = ai.GetElevationAt(ibpP);
	return ibpP;
}
// standing turrets of a class at a row; the light T1 anti-air slot takes the heavy one too
int IsbHave(uint ihR, int ihDom, int ihCls)
{
	const uint ihB = ihR * ISB_N;
	if ((ihDom == 1) && (ihCls == 0))
		return gIsbC[ihB + 3] + gIsbC[ihB + 4];
	return gIsbC[ihB + uint(ihDom * 3 + ihCls)];
}
// a list with no def the game has: its item can never stand
bool IsbListNone(int ilnDom, int ilnCls)
{
	RdpIds();
	const array<int>@ ilnL = RdpList(ilnDom, ilnCls);
	for (uint ilnJ = 0; ilnJ < ilnL.length(); ++ilnJ) {
		if ((ilnL[ilnJ] > 0) && Catalog::gAvailable[ilnL[ilnJ]])
			return false;
	}
	return true;
}
// the row's whole T1 set stands: a point gets no T2 before it, whoever asks. An item counts as done when its list has no available
// def, or the site search found no site for it in the last 5 minutes (not when merely one builder cannot build it).
bool IsbT1Done(uint idR)
{
	for (uint idK = 0; idK < 3; ++idK) {
		const int idDom = (idK == 2) ? 1 : 0;
		const int idCls = (idK == 1) ? 1 : 0;
		if ((IsbHave(idR, idDom, idCls) > 0) || (ai.frame - gIsbNoSiteAt[idR * 5 + idK] < 300 * SECOND) || IsbListNone(idDom, idCls))
			continue;
		return false;
	}
	return true;
}
// A hand that cannot reach the nominal point even from a build range plus the search radius: a cheap filter before any site search.
// As FloorCanReach: a hand whose own position fails the same test is not refused.
bool IsbNearOk(CCircuitUnit@ noU, const AIFloat3& in noAt)
{
	const int noId = int(noU.circuitDef.id);
	const AIFloat3 noUp = noU.GetPos(ai.frame);
	const float noR = Catalog::gBuildDist[noId] + 64.f + IsbR();
	return !ai.CanDefReachAt(Catalog::Def(noId), noUp, noUp, noR) || ai.CanDefReachAt(Catalog::Def(noId), noUp, noAt, noR);
}
string IsbCounts(uint ibcR)
{
	const int ibcA = ((IsbHave(ibcR, 0, 0) > 0) ? 1 : 0) + ((IsbHave(ibcR, 0, 1) > 0) ? 1 : 0) + ((IsbHave(ibcR, 1, 0) > 0) ? 1 : 0);
	const int ibcB = ((gIsbC[ibcR * ISB_N + 2] > 1) ? 2 : gIsbC[ibcR * ISB_N + 2]) + ((gIsbC[ibcR * ISB_N + 5] > 0) ? 1 : 0);
	return " t1=" + ibcA + "/3 t2=" + ibcB + "/3";
}
void IsbLog(uint iblR, const string& in iblEv, const string& in iblDef, const AIFloat3& in iblAt, const string& in iblTail)
{
	AiLog(Factory::T() + "apex: isth-beach t=" + ai.teamId + " seat=" + gIsSeat + " pt=" + ((int(gIsbTab[iblR * ISB_W + 1]) == 0) ? "beach" : "shore")
		+ " ev=" + iblEv + " def=" + iblDef + " at=" + int(iblAt.x) + "," + int(iblAt.z) + IsbCounts(iblR) + iblTail);
}
// The seat's first yard has stood and its construction turrets are ordered (or given up): latched, logged once.
bool IsbReady()
{
	if (gIsbReady)
		return true;
	if (ai.frame < gIsbReadyAt)
		return false;
	gIsbReadyAt = ai.frame + 3 * SECOND;
	if (!gIsbYard && (IsYardStanding() > 0)) {
		gIsbYard = true;
		gIsbYardAt = ai.frame;
	}
	if (!gIsbYard)
		return false;
	const int ibrNeed = int(ai.GetTunable("apex_isth_nano", TUNE_ISTH_NANO));
	if ((gIsNanoN < ibrNeed) && (gIsNanoTries < ibrNeed + 3))
		return false;
	gIsbReady = true;
	AiLog(Factory::T() + "apex: isth-beach t=" + ai.teamId + " seat=" + gIsSeat + " ev=ready nano=" + gIsNanoN);
	return true;
}
// Every 5 s: what stands at each point of our seat, the losses, the rests and whether live enemies are there.
void IsbPoll()
{
	if (ai.frame < gIsbPollAt)
		return;
	gIsbPollAt = ai.frame + 5 * SECOND;
	RdpIds();
	// ACCEPTED: counted within the search radius plus 60: the site finder may return a square a little past its radius
	const float ipR = IsbR() + 60.f;
	float ipHeavyM = 200.f;   // a T1 ground turret of ours that no list names is light below the heavy's price, else heavy
	const array<int>@ ipHL = RdpList(0, 1);
	for (uint ipH = 0; ipH < ipHL.length(); ++ipH) {
		if ((ipHL[ipH] > 0) && Catalog::gAvailable[ipHL[ipH]]) {
			ipHeavyM = Catalog::gCostM[ipHL[ipH]];
			break;
		}
	}
	const int ipRestF = int(ai.GetTunable("apex_isth_beach_rest_s", TUNE_ISTH_BEACH_REST_S)) * SECOND;
	for (uint ipI = 0; ipI < gIsbTab.length() / ISB_W; ++ipI) {
		if (!IsbMine(ipI))
			continue;
		const AIFloat3 ipP = IsbPt(ipI);
		int ipN = 0;
		for (uint ipD = 0; ipD < 2; ++ipD) {
			for (uint ipK = 0; ipK < 3; ++ipK) {
				array<AIFloat3> ipSt;
				HfStanding(RdpList(int(ipD), int(ipK)), ipP, ipR, ipSt);
				gIsbC[ipI * ISB_N + ipD * 3 + ipK] = int(ipSt.length());
				ipN += int(ipSt.length());
			}
		}
		// our other standing turrets (the census) count for their class, so no duplicate is built beside an armferret or an armbeamer
		for (uint ipC = 0; ipC < 2; ++ipC) {
			const int ipPc = (ipC == 0) ? PROT_DEF : PROT_AA;
			for (uint ipJ = 0; (ipJ < gProtPos[ipPc].length()) && (ipJ < gProtDefId[ipPc].length()); ++ipJ) {
				const int ipDef = gProtDefId[ipPc][ipJ];
				if ((ipDef <= 0) || (ipDef > Catalog::gDefCount) || Catalog::gMobile[ipDef] || (RdpAll(0).find(ipDef) >= 0)
					|| (RdpAll(1).find(ipDef) >= 0) || (gProtPos[ipPc][ipJ].distance2D(ipP) > ipR))
					continue;
				const bool ipGr = Catalog::gSurfT[ipDef] > 0.01f;
				if (!ipGr && (Catalog::gAirT[ipDef] <= 0.01f))
					continue;
				const bool ipT1 = T1Tower(ipDef);
				int ipSl = 5;
				if (ipGr)
					ipSl = ipT1 ? ((Catalog::gCostM[ipDef] < ipHeavyM) ? 0 : 1) : 2;
				else if (ipT1)
					ipSl = 3;
				++gIsbC[ipI * ISB_N + uint(ipSl)];
				++ipN;
			}
		}
		const uint ipB = ipI * 3;
		if (gIsbPrev[ipI] >= 0) {
			if (ipN < gIsbPrev[ipI]) {
				const int ipLost = gIsbPrev[ipI] - ipN;
				for (int ipL = 0; ipL < ipLost && ipL < 3; ++ipL) {
					gIsbLossF[ipB] = gIsbLossF[ipB + 1];
					gIsbLossF[ipB + 1] = gIsbLossF[ipB + 2];
					gIsbLossF[ipB + 2] = ai.frame;
				}
				IsbLog(ipI, "lost", "-", ipP, "");
				if (gIsbLossF[ipB] >= ai.frame - 300 * SECOND) {   // three losses within 5 minutes
					gIsbRestTo[ipI] = ai.frame + ipRestF;
					gIsbLossF[ipB] = -999999;
					gIsbLossF[ipB + 1] = -999999;
					gIsbLossF[ipB + 2] = -999999;
					gIsbTries[ipI] = 0;
					IsbLog(ipI, "rest", "-", ipP, " why=losses");
				}
			} else if (ipN > gIsbPrev[ipI]) {
				gIsbTries[ipI] = 0;
				IsbLog(ipI, "stands", "-", ipP, "");
			}
		}
		gIsbPrev[ipI] = ipN;
		if (gIsbTries[ipI] >= 4) {   // orders that raised nothing: the point rests too
			gIsbRestTo[ipI] = ai.frame + ipRestF;
			gIsbTries[ipI] = 0;
			IsbLog(ipI, "rest", "-", ipP, " why=noprogress");
		}
		gIsbHot[ipI] = (ai.GetEnemyArmedCostNear(ipP, 600.f) > 0.f) || Builder::SiteLiveHot(ipP);
	}
}
// The order in flight: while its task lives and a hand works it. A task nobody has worked for 150 s ends it too: the next order
// for that site finds the same task or frame (IsbSite, Requests::Take). Its end forces a recount, so the turret it raised is not ordered twice.
bool IsbInFlight()
{
	if (gIsbOrdTask is null)
		return false;
	if (gIsbOrdTask.IsDead() || (ai.frame - gIsbOrdAt >= 600 * SECOND)   // absolute cap
		|| ((ai.frame - gIsbOrdAt >= 150 * SECOND) && (Requests::Workers(gIsbOrdTask) == 0))) {
		@gIsbOrdTask = null;
		gIsbPollAt = 0;
		return false;
	}
	return true;
}
// item k: 0 light ground, 1 heavy ground, 2 light anti-air (T1); 3 two T2 ground, 4 one T2 anti-air
void IsbItem(uint iiK, int &out iiTier, int &out iiDom, int &out iiCls, int &out iiNeed)
{
	iiTier = (iiK < 3) ? 1 : 2;
	iiDom = ((iiK == 2) || (iiK == 4)) ? 1 : 0;
	iiCls = (iiK == 1) ? 1 : ((iiK >= 3) ? 2 : 0);
	iiNeed = (iiK == 3) ? 2 : 1;
}
// The nearest buildable land within apex_isth_beach_r of the row's point, off factory exits; a point with none is skipped for 60 s.
bool IsbSite(uint isR, CCircuitDef@ isD, AIFloat3& out isOut)
{
	const AIFloat3 isP = IsbPt(isR);
	isOut = isP;
	const int isDi = int(isD.id);
	if ((gIsbSiteDef[isR] == isDi) && (ai.frame - gIsbSiteAt[isR] < 10 * SECOND)) {
		isOut = AIFloat3(gIsbSiteX[isR], ai.GetElevationAt(isP), gIsbSiteZ[isR]);
		return true;
	}
	// A frame of this def nobody works, or the order we placed that is still live, is found again rather than founded beside:
	// Requests::Take adopts a frame or task within 48 of the spot (PendNear, EmptyFrameOf, CoverFor).
	CCircuitUnit@ isF = Requests::PendNear(isD, isP, IsbR() + 60.f);
	if (isF !is null) {
		isOut = isF.GetPos(ai.frame);
		return true;
	}
	const AIFloat3 isOrd(gIsbOrdX, 0.f, gIsbOrdZ);
	if ((gIsbOrdDef == isDi) && (isOrd.distance2D(isP) <= IsbR() + 60.f) && IlOrdered(isD, isOrd, 48.f)) {
		isOut = isOrd;
		return true;
	}
	AIFloat3 isS = ai.FindBuildSiteNear(isD, isP, IsbR());
	if (OnMap(isS)) {
		const AIFloat3 isO = OffFactoryExit(isS);
		if (isO.distance2D(isS) > 1.f) {
			const AIFloat3 isS2 = ai.FindBuildSiteNear(isD, isO, 120.f);
			if (OnMap(isS2) && (isS2.distance2D(isP) <= IsbR()))
				isS = isS2;
		}
	}
	if (!OnMap(isS)) {
		if (ai.frame - gIsbLogAt[isR] >= 60 * SECOND) {   // the caller skips the item for 60 s
			gIsbLogAt[isR] = ai.frame;
			IsbLog(isR, "skip", isD.GetName(), isP, " why=nosite");
		}
		return false;
	}
	gIsbSiteDef[isR] = isDi;
	gIsbSiteAt[isR] = ai.frame;
	gIsbSiteX[isR] = isS.x;
	gIsbSiteZ[isR] = isS.z;
	isOut = isS;
	return true;
}
// The forced want for this builder: the first short item (T1 beach, T1 shore, T2 beach, T2 shore) it can build, reach and the seat can pay.
Want@ IsbWant(CCircuitUnit@ ibU)
{
	if (!IsbOn() || !IsbReady())
		return null;
	if ((ibU is null) || (ibU.circuitDef is null) || ibU.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || CrewIsField(ibU))
		return null;
	if ((ai.frame - gIsbTryAt < 20 * SECOND) || HardEStall() || IsbInFlight())
		return null;
	IsbPoll();
	const int ibUd = int(ibU.circuitDef.id);
	if (YardOwnN() > 0)
		gIsbYardAt = ai.frame;
	// ACCEPTED: an amphibious hand that already holds a beach job when the yard is lost keeps it
	if (Catalog::gAmphib[ibUd] && (YardOwnN() == 0) && (ai.frame - gIsbYardAt < 600 * SECOND))
		return null;   // an amphibious hand may be the yard's builder: not given a beach job while it has none (until none has stood for 10 min)
	const array<int>@ ibB = Catalog::BuildsOf(ibUd);
	if (ibB is null)
		return null;
	const float ibHor = ai.GetTunable("apex_hfront_afford_s", TUNE_HFRONT_AFFORD_S);
	const float ibWalk = ai.GetTunable("apex_isth_beach_walk_s", TUNE_ISTH_BEACH_WALK_S);
	for (int ibTier = 1; ibTier <= 2; ++ibTier) {
		for (uint ibR = 0; ibR < gIsbTab.length() / ISB_W; ++ibR) {
			if (!IsbMine(ibR) || gIsbHot[ibR] || (ai.frame < gIsbRestTo[ibR]))
				continue;
			if ((ibTier == 2) && !IsbT1Done(ibR))
				continue;   // no T2 at a point before its own T1 set stands, whoever asks
			const AIFloat3 ibP = IsbPt(ibR);
			if (WalkSecTo(ibU, ibP) > ibWalk)   // straight-line; SeaWalkMul only touches sea constructors, which cannot build turrets
				continue;
			if (!IsbNearOk(ibU, ibP)) {
				if (ai.frame - gIsbReachLogAt[ibR] >= 60 * SECOND) {
					gIsbReachLogAt[ibR] = ai.frame;
					IsbLog(ibR, "skip", "-", ibP, " why=noreach by=" + ibU.circuitDef.GetName());
				}
				continue;
			}
			for (uint ibK = 0; ibK < 5; ++ibK) {
				int ibIt, ibDom, ibCls, ibNeed;
				IsbItem(ibK, ibIt, ibDom, ibCls, ibNeed);
				if ((ibIt != ibTier) || (IsbHave(ibR, ibDom, ibCls) >= ibNeed) || (ai.frame < gIsbSkipK[ibR * 5 + ibK]))
					continue;
				CCircuitDef@ ibD = null;
				const array<int>@ ibL = RdpList(ibDom, ibCls);
				for (uint ibJ = 0; ibJ < ibL.length(); ++ibJ) {
					if ((ibL[ibJ] > 0) && (ibB.find(ibL[ibJ]) >= 0) && Catalog::gAvailable[ibL[ibJ]]) {
						@ibD = Catalog::Def(ibL[ibJ]);
						break;
					}
				}
				if (ibD is null)
					continue;
				const int ibDi = int(ibD.id);
				if ((ibTier == 2) && ((Catalog::gCostM[ibDi] > EcoPowerM() * ibHor) || (Eco::EInc() * ibHor < Catalog::gCostE[ibDi])))
					continue;   // the raid posts' price limit
				AIFloat3 ibS;
				if (!IsbSite(ibR, ibD, ibS)) {
					gIsbSkipK[ibR * 5 + ibK] = ai.frame + 60 * SECOND;   // no site: this item waits, the others go on
					gIsbNoSiteAt[ibR * 5 + ibK] = ai.frame;
					continue;
				}
				if (!FloorCanReach(ibU, ibS))
					continue;
				Want@ ibW = Want();
				ibW.kind = (ibDom == 1) ? WK_AIRDEF : WK_PROTECT;
				ibW.spotId = (ibDom == 1) ? PROT_AA : PROT_DEF;
				@ibW.def = ibD;
				ibW.pos = ibS;
				ibW.posted = true;
				ValueOf(ibDi, 1.f, 0.f, Catalog::gBuildPower[ibUd], ibW);
				@gIsbLast = ibW;
				gIsbLastPt = int(ibR);
				gIsbTryAt = ai.frame;
				return ibW;
			}
		}
	}
	return null;
}
// decide.as, after the unit's election kept this task (not after a same-type swap to an older one): booked once per task. A task
// without a build def is a guard on a frame of ours (Take's resume-frame): it is the order in flight, but not a new try.
void IsbNoteExec(CCircuitUnit@ neU, Want@ neW, IUnitTask@ neT)
{
	if ((neT is gIsbOrdTask) || (gIsbLastPt < 0) || (neW.def is null))
		return;
	// only our site: a build task by its build position, a guard by its frame's; else not booked and no try
	AIFloat3 neP = neW.pos;
	if (neT.buildDef !is null)
		neP = neT.GetBuildPos();
	else if (neT.target !is null)
		neP = neT.target.GetPos(ai.frame);
	else
		return;
	if (!OnMap(neP) || (neP.distance2D(neW.pos) > 150.f))
		return;
	@gIsbOrdTask = neT;
	gIsbOrdAt = ai.frame;
	gIsbOrdDef = int(neW.def.id);
	gIsbOrdX = neW.pos.x;
	gIsbOrdZ = neW.pos.z;
	if (neT.buildDef is null) {
		IsbLog(uint(gIsbLastPt), "adopt", neW.def.GetName(), neW.pos, " by=" + neU.circuitDef.GetName());
		return;
	}
	++gIsbTries[uint(gIsbLastPt)];
	IsbLog(uint(gIsbLastPt), "order", neW.def.GetName(), neW.pos, " by=" + neU.circuitDef.GetName());
}
// The tower of the beach order in flight: the helpers' and the crew's target (RdpPostTarget, the take.as concentration cap)
bool IsbTarget(const CCircuitDef@ itD, const AIFloat3& in itAt)
{
	return (gIsbLast !is null) && (itD !is null) && (gIsbLast.def !is null) && (int(itD.id) == int(gIsbLast.def.id))
		&& (ai.frame - gIsbTryAt < 180 * SECOND) && (gIsbLast.pos.distance2D(itAt) <= 150.f);
}
// apex-patch (local) 126: ISTHMUS ISLAND OUTPOSTS (user 2026-12-18: "Both 5 and 4 should contest the little islands
// in their sea ... They need to build anti-air there"; spec docs/superpowers/specs/2026-12-18-apex-isthmus-isles-
// design.md, written as patch 124). Seats 5 and 4 hold their islands with anti-air, a light tower each and one radar
// per sea, at fixed flat points, in table order. Constructor ships cannot build land defences (review 126), so the
// chain is: once apex_isth_isle_ships armed ships stand, the yard makes a constructor ship; it builds an amphibious
// complex at the main shore point; that makes one amphibious constructor, the only builder given island items.
// Each is placed exactly (execute.as). Lost items, the complex and the constructor are rebuilt; an island with enemy
// armed value over apex_isth_isle_threat within 400 is skipped.
const uint IL_W = 6;   // seat, kind (0 anti-air, 1 tower, 2 radar), x, z, island centre x, z
array<float> gIlTab = {
	5.f, 0.f, 3144.f, 5953.f, 3144.f, 5953.f,
	5.f, 0.f, 3623.f, 5997.f, 3623.f, 5997.f,
	5.f, 1.f, 3080.f, 5953.f, 3144.f, 5953.f,
	5.f, 1.f, 3623.f, 5933.f, 3623.f, 5997.f,
	5.f, 2.f, 3623.f, 6061.f, 3623.f, 5997.f,
	4.f, 0.f, 8641.f, 6281.f, 8641.f, 6281.f,
	4.f, 0.f, 8303.f, 5898.f, 8303.f, 5898.f,
	4.f, 0.f, 8801.f, 5916.f, 8801.f, 5916.f,
	4.f, 0.f, 9138.f, 6331.f, 9138.f, 6331.f,
	4.f, 1.f, 8625.f, 6217.f, 8641.f, 6281.f,
	4.f, 1.f, 8367.f, 5914.f, 8303.f, 5898.f,
	4.f, 1.f, 9074.f, 6331.f, 9138.f, 6331.f,
	4.f, 2.f, 8689.f, 6329.f, 8641.f, 6281.f };
array<int> gIlTries;
array<int> gIlTryAt;
array<int> gIlRestTo;
array<bool> gIlStood;
array<bool> gIlNoDef;
int gIlSkipLogAt = -999999;
bool gIlGo = false;          // our armed ships reached apex_isth_isle_ships once: the chain runs from then on
int gIlPlTries = 0;          // amphibious complex tries, as for the items
int gIlPlTryAt = -999999;
int gIlPlRestTo = -1;
int gIlConAt = -999999;      // the last forced ship / amphibious constructor order
Want@ gIlLast = null;        // the last island want made: ExecuteWant places exactly this one
bool IlOn()
{
	return (ai.GetTunable("apex_isth_isle", TUNE_ISTH_ISLE) > 0.f) && (IsRow() >= 0)
		&& ((gIsSeat == 5) || (gIsSeat == 4));
}
CCircuitDef@ IlAmphPlant()
{
	return SideDef3("armamsub", "coramsub", "legamphlab");
}
CCircuitDef@ IlAmphCon()
{
	return SideDef3("armbeaver", "cormuskrat", "legotter");
}
CCircuitDef@ IlDef(uint ilI)
{
	const int ilK = int(gIlTab[ilI * IL_W + 1]);
	if (ilK == 0)
		return SideDef3("armrl", "corrl", "legrl");
	if (ilK == 1)
		return SideDef3("armllt", "corllt", "leglht");
	return SideDef3("armrad", "corrad", "legrad");
}
AIFloat3 IlPos(uint ilI, uint ilOff)
{
	AIFloat3 ilP(gIlTab[ilI * IL_W + ilOff], 0.f, gIlTab[ilI * IL_W + ilOff + 1]);
	ilP.y = ai.GetElevationAt(ilP);
	return ilP;
}
// A live order of ours for `ilD` within `ilR` of `ilP` (any distance when ilR < 0).
bool IlOrdered(CCircuitDef@ ilD, const AIFloat3& in ilP, float ilR)
{
	for (uint ilLi = 0; ilLi < Requests::gLive.length(); ++ilLi) {
		IUnitTask@ ilT = Requests::gLive[ilLi];
		if ((ilT !is null) && !ilT.IsDead() && (ilT.buildDef !is null) && (ilT.buildDef.id == ilD.id)
			&& ((ilR < 0.f) || (ilT.GetBuildPos().distance2D(ilP) <= ilR)))
			return true;
	}
	return false;
}
// One of ours of the item's def stands within 48 of its point, or an order of ours for it is live there.
bool IlHeld(uint ilI, CCircuitDef@ ilD, bool &out ilStands)
{
	ilStands = false;
	const AIFloat3 ilP = IlPos(ilI, 2);
	array<CCircuitUnit@>@ ilUs = ai.GetOwnUnitsOfDef(ilD, ilP, 48.f);
	if ((ilUs !is null) && (ilUs.length() > 0)) {
		ilStands = true;
		return true;
	}
	return IlOrdered(ilD, ilP, 48.f);
}
// Any item of our seat not held.
bool IlOwed()
{
	for (uint ilI = 0; ilI < gIlTab.length() / IL_W; ++ilI) {
		if (int(gIlTab[ilI * IL_W]) != gIsSeat)
			continue;
		CCircuitDef@ ilD = IlDef(ilI);
		bool ilSt;
		if ((ilD !is null) && !IlHeld(ilI, ilD, ilSt))
			return true;
	}
	return false;
}
// Our armed ships, standing.
int IlArmedShips()
{
	int ilA = 0;
	const array<int>@ ilOwn = OwnedDefs();
	for (uint ilOi = 0; ilOi < ilOwn.length(); ++ilOi) {
		const int ilD = ilOwn[ilOi];
		if ((gOwnCount[ilD] > 0) && Catalog::gMobile[ilD] && !Catalog::gBuilder[ilD] && IsNavyDef(ilD)
			&& (Catalog::gDps[ilD] > 0.f))
			ilA += gOwnCount[ilD];
	}
	return ilA;
}
// A mobile navy builder that can build the amphibious complex (a constructor ship, not a rez ship).
bool IlShipCon(int ilD, int ilPl)
{
	return Catalog::gMobile[ilD] && Catalog::gBuilder[ilD] && !Catalog::gRezzer[ilD] && IsNavyDef(ilD)
		&& (Catalog::BuildsOf(ilD).find(ilPl) >= 0);
}
// Our constructor ships that can build the complex, standing.
int IlConShips(int ilPl)
{
	int ilC = 0;
	const array<int>@ ilOwn = OwnedDefs();
	for (uint ilOi = 0; ilOi < ilOwn.length(); ++ilOi) {
		const int ilD = ilOwn[ilOi];
		if ((gOwnCount[ilD] > 0) && IlShipCon(ilD, ilPl))
			ilC += gOwnCount[ilD];
	}
	return ilC;
}
// The chain runs: our seat, items owed, and the armed-ship threshold met once (latched, logged once).
bool IlGo()
{
	if (!IlOn())
		return false;
	if (!gIlGo && (IlArmedShips() >= int(ai.GetTunable("apex_isth_isle_ships", TUNE_ISTH_ISLE_SHIPS)))) {
		gIlGo = true;
		AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=go ships=" + IlArmedShips());
	}
	return gIlGo;
}
// The amphibious complex for a constructor ship: once, at the main shore point, while none stands or is ordered.
Want@ IlPlantWant(CCircuitUnit@ ilU, int ilUd, CCircuitDef@ ilPl)
{
	if ((gOwnCount[int(ilPl.id)] > 0) || !IlShipCon(ilUd, int(ilPl.id)) || (ai.frame < gIlPlRestTo)
		|| (ai.frame - gIlPlTryAt < 20 * SECOND))
		return null;
	const int ilR = IsRow();
	AIFloat3 ilP(gIsTab[uint(ilR) * IS_W + 5], 0.f, gIsTab[uint(ilR) * IS_W + 6]);
	ilP.y = ai.GetElevationAt(ilP);
	if (IlOrdered(ilPl, ilP, -1.f) || !IlOwed())
		return null;
	if (gIlPlTries >= 3) {
		gIlPlTries = 0;
		gIlPlRestTo = ai.frame + int(ai.GetTunable("apex_isth_isle_rest_s", TUNE_ISTH_ISLE_REST_S)) * SECOND;
		AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what="
			+ ilPl.GetName() + " rest");
		return null;
	}
	gIlPlTryAt = ai.frame;
	++gIlPlTries;
	Want@ ilW = Want();
	ilW.kind = WK_PLANT;
	@ilW.def = ilPl;
	ilW.pos = ilP;
	ilW.posted = true;
	ValueOf(int(ilPl.id), 1.f, 0.f, Catalog::gBuildPower[ilUd], ilW);
	@gIlLast = ilW;
	return ilW;
}
// The forced want for this builder: a constructor ship gets the amphibious complex; the amphibious constructor gets
// the first unbuilt item of our seat. Anyone else: null.
Want@ IlWant(CCircuitUnit@ ilU)
{
	if (!IlGo())
		return null;
	const int ilUd = int(ilU.circuitDef.id);
	CCircuitDef@ ilAc = IlAmphCon();
	if ((ilAc is null) || (ilUd != int(ilAc.id))) {
		CCircuitDef@ ilPl = IlAmphPlant();
		if (ilPl is null)
			return null;
		return IlPlantWant(ilU, ilUd, ilPl);
	}
	const uint ilN = gIlTab.length() / IL_W;
	if (gIlTries.length() != ilN) {
		gIlTries.resize(ilN);
		gIlTryAt.resize(ilN);
		gIlRestTo.resize(ilN);
		gIlStood.resize(ilN);
		gIlNoDef.resize(ilN);
		for (uint ilJ = 0; ilJ < ilN; ++ilJ) {
			gIlTries[ilJ] = 0;
			gIlTryAt[ilJ] = -999999;
			gIlRestTo[ilJ] = -1;
			gIlStood[ilJ] = false;
			gIlNoDef[ilJ] = false;
		}
	}
	const float ilThr = ai.GetTunable("apex_isth_isle_threat", TUNE_ISTH_ISLE_THREAT);
	for (uint ilI = 0; ilI < ilN; ++ilI) {
		if (int(gIlTab[ilI * IL_W]) != gIsSeat)
			continue;
		CCircuitDef@ ilD = IlDef(ilI);
		if (ilD is null) {
			if (!gIlNoDef[ilI]) {
				gIlNoDef[ilI] = true;
				AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what=no-def i="
					+ ilI);
			}
			continue;
		}
		bool ilStands;
		if (IlHeld(ilI, ilD, ilStands)) {
			if (ilStands)
				gIlStood[ilI] = true;
			continue;
		}
		if (gIlStood[ilI]) {
			gIlStood[ilI] = false;
			gIlTries[ilI] = 0;
			gIlRestTo[ilI] = -1;
			AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=rebuild what="
				+ ilD.GetName() + " at=" + int(gIlTab[ilI * IL_W + 2]) + "," + int(gIlTab[ilI * IL_W + 3]));
		}
		if (ai.frame < gIlRestTo[ilI])
			continue;
		if (ai.GetEnemyArmedCostNear(IlPos(ilI, 4), 400.f) > ilThr) {
			if (ai.frame >= gIlSkipLogAt + 30 * SECOND) {
				gIlSkipLogAt = ai.frame;
				AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=skip why=threat at="
					+ int(gIlTab[ilI * IL_W + 4]) + "," + int(gIlTab[ilI * IL_W + 5]));
			}
			continue;
		}
		if (gIlTries[ilI] >= 3) {
			gIlTries[ilI] = 0;
			gIlRestTo[ilI] = ai.frame + int(ai.GetTunable("apex_isth_isle_rest_s", TUNE_ISTH_ISLE_REST_S)) * SECOND;
			AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what="
				+ ilD.GetName() + " rest at=" + int(gIlTab[ilI * IL_W + 2]) + "," + int(gIlTab[ilI * IL_W + 3]));
			continue;
		}
		if ((ai.frame - gIlTryAt[ilI] < 20 * SECOND) || (Catalog::BuildsOf(ilUd).find(int(ilD.id)) < 0))
			continue;
		gIlTryAt[ilI] = ai.frame;
		++gIlTries[ilI];
		const int ilK = int(gIlTab[ilI * IL_W + 1]);
		Want@ ilW = Want();
		ilW.kind = (ilK == 0) ? WK_AIRDEF : ((ilK == 1) ? WK_PROTECT : WK_SENSE);
		ilW.spotId = (ilK == 0) ? PROT_AA : ((ilK == 1) ? PROT_DEF : PROT_RADAR);
		@ilW.def = ilD;
		ilW.pos = IlPos(ilI, 2);
		ilW.posted = true;
		ValueOf(int(ilD.id), 1.f, 0.f, Catalog::gBuildPower[ilUd], ilW);
		@gIlLast = ilW;
		return ilW;
	}
	return IlHoverWant(ilUd);   // apex-patch (local) 127: no item owed now: the hover platform
}
// apex-patch (local) 127: ISTHMUS HOVER PLATFORM (spec docs/superpowers/specs/2026-12-18-apex-isthmus-hover-raids-
// design.md). Once an island anti-air of ours stands, the amphibious constructor builds one floating hover platform
// within 300 of the seat's first island; the hovers it makes are raided by Military::HrTick (raid.as).
int gHvTries = 0;
int gHvTryAt = -999999;
int gHvRestTo = -1;
bool gHvNoDef = false;
CCircuitDef@ IlHoverDef()
{
	return SideDef3("armfhp", "corfhp", "legfhp");
}
bool HvOn()
{
	return (ai.GetTunable("apex_isth_hover", TUNE_ISTH_HOVER) > 0.f) && IlOn();
}
// The seat's first island centre (the first table row of our seat), or false.
bool IlFirstIsle(AIFloat3 &out hvP)
{
	hvP = AIFloat3(0.f, 0.f, 0.f);
	for (uint hvI = 0; hvI < gIlTab.length() / IL_W; ++hvI) {
		if (int(gIlTab[hvI * IL_W]) != gIsSeat)
			continue;
		hvP = IlPos(hvI, 4);
		return true;
	}
	return false;
}
Want@ IlHoverWant(int hvUd)
{
	if (!HvOn() || (ai.frame < gHvRestTo) || (ai.frame - gHvTryAt < 20 * SECOND))
		return null;
	CCircuitDef@ hvD = IlHoverDef();
	if (hvD is null) {
		if (!gHvNoDef) {
			gHvNoDef = true;
			AiLog(Factory::T() + "apex: isth-hover t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what=no-def");
		}
		return null;
	}
	if (gOwnCount[int(hvD.id)] > 0) {
		gHvTries = 0;   // review 127: a platform stands: the next loss starts fresh
		return null;
	}
	if (Catalog::BuildsOf(hvUd).find(int(hvD.id)) < 0)
		return null;
	bool hvAa = false;   // an island anti-air of ours stands (126 marks it as it sees it); ACCEPTED (review 127): any
	                     // island's, and the first island is not threat-checked here
	for (uint hvI = 0; (hvI < gIlStood.length()) && (hvI < gIlTab.length() / IL_W); ++hvI)
		if (gIlStood[hvI] && (int(gIlTab[hvI * IL_W]) == gIsSeat) && (int(gIlTab[hvI * IL_W + 1]) == 0))
			hvAa = true;
	AIFloat3 hvP;
	if (!hvAa || !IlFirstIsle(hvP) || IlOrdered(hvD, hvP, -1.f))
		return null;
	if (gHvTries >= 3) {
		gHvTries = 0;
		gHvRestTo = ai.frame + int(ai.GetTunable("apex_isth_isle_rest_s", TUNE_ISTH_ISLE_REST_S)) * SECOND;
		AiLog(Factory::T() + "apex: isth-hover t=" + ai.teamId + " seat=" + gIsSeat + " ev=gave-up what="
			+ hvD.GetName() + " rest");
		return null;
	}
	gHvTryAt = ai.frame;
	++gHvTries;
	AiLog(Factory::T() + "apex: isth-hover t=" + ai.teamId + " seat=" + gIsSeat + " ev=plant what=" + hvD.GetName()
		+ " at=" + int(hvP.x) + "," + int(hvP.z) + " n=" + gHvTries);
	Want@ hvW = Want();
	hvW.kind = WK_PLANT;
	@hvW.def = hvD;
	hvW.pos = hvP;
	hvW.posted = true;
	ValueOf(int(hvD.id), 1.f, 0.f, Catalog::gBuildPower[hvUd], hvW);
	@gIlLast = hvW;
	return hvW;
}
// A plant's forced order: the amphibious constructor from the complex while none stands, else a constructor ship
// from the yard while no complex and no such ship stands. At most one forced order per 90 s.
CCircuitDef@ IlConOrder(const array<int>@ ilProds)
{
	if ((ai.frame - gIlConAt < 90 * SECOND) || !IlGo())
		return null;
	CCircuitDef@ ilAc = IlAmphCon();
	CCircuitDef@ ilPl = IlAmphPlant();
	if ((ilAc is null) || (ilPl is null))
		return null;
	int ilBest = -1;
	if ((ilProds.find(int(ilAc.id)) >= 0) && (gOwnCount[int(ilAc.id)] == 0) && Catalog::gAvailable[int(ilAc.id)])
		ilBest = int(ilAc.id);
	else if ((gOwnCount[int(ilPl.id)] == 0) && (IlConShips(int(ilPl.id)) == 0)) {
		for (uint ilPi = 0; ilPi < ilProds.length(); ++ilPi) {
			const int ilP = ilProds[ilPi];
			if (!Catalog::gAvailable[ilP] || !IlShipCon(ilP, int(ilPl.id)))
				continue;
			if ((ilBest < 0) || (Catalog::gCostM[ilP] < Catalog::gCostM[ilBest]))
				ilBest = ilP;
		}
	}
	if ((ilBest < 0) || !IlOwed())
		return null;
	gIlConAt = ai.frame;
	AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=con def="
		+ Catalog::Def(ilBest).GetName() + " ships=" + IlArmedShips());
	return Catalog::Def(ilBest);
}
// apex-patch (local) 132: SUPREME ISTHMUS LAND SEATS ENTER THE SEAS (user 2026-12-18 voice call: "at about 20-25
// minutes 11, 7, 10 and 6 enter the seas, at 5's, 3's, 4's and 2's main spots"; "Own yard beside it"; "At 20 min, if they
// can afford it"). From apex_isth_join_s a T1 constructor of that seat (never the commander) builds the side's T1 yard
// within 400 of the partner's main yard spot (123's gIsTab), placed exactly through 126's ExecuteWant path; re-ordered
// at most once per apex_isth_join_rest_s while no yard of ours stands or is ordered within 800 of the spot.
// ACCEPTED: another 12288 x 12288 map with a spawn near one of these starts builds a yard at that point (as for 123).
const uint SJ_W = 4;          // seat, start x, z, partner sea seat
array<float> gSjTab = {
	11.f, 2560.f, 8000.f, 5.f,
	7.f, 4300.f, 9880.f, 3.f,
	10.f, 9700.f, 4300.f, 4.f,
	6.f, 7955.f, 2412.f, 2.f };
int gSjSeat = -2;             // -2 not checked yet, -1 none, else our start position index
AIFloat3 gSjSpot;
int gSjTryAt = -999999;       // the last yard ORDER (set in decide.as when the task exists): the rest runs from it
int gSjAskAt = -999999;       // the last want made: a short guard against same-tick repeats (review 132)
bool gSjStood = false;
Want@ gSjLast = null;         // the last join want made: ExecuteWant places exactly this one
bool SjSpot()
{
	if (gSjSeat == -2) {
		if (!Builder::gHomeSet)
			return false;
		gSjSeat = -1;
		if ((ai.GetTunable("apex_isth_join", TUNE_ISTH_JOIN) > 0.f) && (int(AiTerrainWidth()) == 12288)
			&& (int(AiTerrainHeight()) == 12288))
		{
			const float sjR = ai.GetTunable("apex_isth_seat_r", TUNE_ISTH_SEAT_R);
			for (uint sjI = 0; sjI < gSjTab.length() / SJ_W; ++sjI) {
				const AIFloat3 sjS(gSjTab[sjI * SJ_W + 1], 0.f, gSjTab[sjI * SJ_W + 2]);
				if (Builder::gHomePos.distance2D(sjS) > sjR)
					continue;
				const int sjP = int(gSjTab[sjI * SJ_W + 3]);
				for (uint sjJ = 0; sjJ < gIsTab.length() / IS_W; ++sjJ) {
					if (int(gIsTab[sjJ * IS_W]) != sjP)
						continue;
					gSjSeat = int(gSjTab[sjI * SJ_W]);
					gSjSpot = AIFloat3(gIsTab[sjJ * IS_W + 3], 0.f, gIsTab[sjJ * IS_W + 4]);
					gSjSpot.y = ai.GetElevationAt(gSjSpot);
					AiLog(Factory::T() + "apex: isth-join t=" + ai.teamId + " seat=" + gSjSeat + " ev=seat partner="
						+ sjP + " spot=" + int(gSjSpot.x) + "," + int(gSjSpot.z));
				}
			}
		}
	}
	return gSjSeat >= 0;
}
// The forced want for this builder, or null.
Want@ SjWant(CCircuitUnit@ sjU)
{
	if (!SjSpot())
		return null;
	if (ai.frame < int(ai.GetTunable("apex_isth_join_s", TUNE_ISTH_JOIN_S)) * SECOND)
		return null;
	CCircuitDef@ sjY = SideDef3("armsy", "corsy", "legsy");
	if ((sjY is null) || sjU.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return null;
	const int sjUd = int(sjU.circuitDef.id);
	if (Catalog::BuildsOf(sjUd).find(int(sjY.id)) < 0)
		return null;
	array<CCircuitUnit@>@ sjHave = ai.GetOwnUnitsOfDef(sjY, gSjSpot, 800.f);
	if ((sjHave !is null) && (sjHave.length() > 0)) {
		if (!gSjStood) {
			gSjStood = true;
			AiLog(Factory::T() + "apex: isth-join t=" + ai.teamId + " seat=" + gSjSeat + " ev=yard at="
				+ int(sjHave[0].GetPos(ai.frame).x) + "," + int(sjHave[0].GetPos(ai.frame).z));
		}
		return null;
	}
	gSjStood = false;
	if (IlOrdered(sjY, gSjSpot, 800.f))
		return null;
	if ((ai.frame - gSjTryAt < int(ai.GetTunable("apex_isth_join_rest_s", TUNE_ISTH_JOIN_REST_S)) * SECOND)
		|| (ai.frame - gSjAskAt < 20 * SECOND))
		return null;
	if ((Eco::MInc() < 15.f) && (Eco::MCur() < Catalog::gCostM[int(sjY.id)]))
		return null;
	gSjAskAt = ai.frame;
	AiLog(Factory::T() + "apex: isth-join t=" + ai.teamId + " seat=" + gSjSeat + " ev=try at=" + int(gSjSpot.x) + ","
		+ int(gSjSpot.z) + " by=" + sjU.circuitDef.GetName() + " from=" + int(sjU.GetPos(ai.frame).distance2D(gSjSpot)));
	Want@ sjW = Want();
	sjW.kind = WK_PLANT;
	@sjW.def = sjY;
	sjW.pos = gSjSpot;
	sjW.posted = true;
	ValueOf(int(sjY.id), 1.f, 0.f, Catalog::gBuildPower[sjUd], sjW);
	@gSjLast = sjW;
	return sjW;
}

// A yard site within apex_sea_shore_r of home that a yard builder of ours can reach from home (30 s cache).
int gScShoreAt = -999999;
bool gScShore = false;
bool ScShore()
{
	if (ai.frame < gScShoreAt + 30 * SECOND)
		return gScShore;
	gScShoreAt = ai.frame;
	gScShore = false;
	const int scY = NavShipyardDef();
	if (!Builder::gHomeSet || !Catalog::ValidId(scY))
		return false;
	const float scR = ai.GetTunable("apex_sea_shore_r", TUNE_SEA_SHORE_R);
	const array<int>@ scOwn = OwnedDefs();
	for (uint oi = 0; (oi < scOwn.length()) && !gScShore; ++oi) {
		const int scD = scOwn[oi];
		if ((gOwnCount[scD] <= 0) || !Catalog::gMobile[scD] || !Catalog::gBuilder[scD] || !YardBuilder(scD, 1))
			continue;
		const AIFloat3 scAt = WetPlantSiteFor(Catalog::Def(scY), Builder::gHomePos, scD, Builder::gHomePos);
		gScShore = OnMap(scAt) && (scAt.distance2D(Builder::gHomePos) <= scR);
	}
	return gScShore;
}
// The sea contest owes this seat a T1 yard of its own.
int gScLogAt = 0;
int gScGaveAt = -999999;
int gScGaveN = 0;   // review 112: sea give-ups; after two the seat stops owing
bool ScOwed()
{
	if (!SeaContested())
		return false;
	const int scOwnN = YardOwnN();
	const int scTeamN = YardHave(1) + YardHave(2);
	const int scFoeN = (gWcFoeYards > 1) ? gWcFoeYards : 1;
	const bool scOwe = (scOwnN == 0) && (scTeamN < scFoeN) && ScShore();
	if (ai.frame >= gScLogAt) {
		gScLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: sea-contest t=" + ai.teamId + " foeYards=" + gWcFoeYards + " foeShips=" + gWcFoeShips
			+ " teamYards=" + scTeamN + " own=" + scOwnN + " shore=" + (gScShore ? 1 : 0) + " owed=" + (scOwe ? 1 : 0));
	}
	return scOwe;
}

// The owed yard tier (0 = none), team-wide for us: needs a builder of ours that can build it.
int YardFirstOwed()
{
	// review 99u: no per-frame cache (a second builder asked in the same frame must see the first yard's order)
	if ((ai.GetTunable("apex_yard_first", TUNE_YARD_FIRST) <= 0.f) || !MapHasWater()) {
		gYfTier = 0;
		return 0;
	}
	int yfNeed = 0;
	if (YardHave(1) + YardHave(2) == 0)
		yfNeed = 1;
	else if ((TopOwnPlantTier() >= 2) && (YardHave(2) == 0))
		yfNeed = 2;
	const bool yfSea = ScOwed();   // apex-patch (local) 112: the enemy's navy owes this seat its own T1 yard
	if (yfSea)
		yfNeed = 1;
	const bool yfSeat = !yfSea && SeatT2Owed();   // apex-patch (local) 260: a sea seat's own T2 yard, no waiver
	if (yfSeat)
		yfNeed = 2;   // apex-patch (local) 260
	if (yfSea && (gYfGaveTier == 1) && (gScGaveN < 2)
		&& (ai.frame - gScGaveAt > int(ai.GetTunable("apex_sea_retry_s", TUNE_SEA_RETRY_S)) * SECOND)) {
		gYfGaveTier = 0;   // 112: a sea give-up re-arms
		gYfSince = -1;
	}
	if (yfNeed == 0) {   // the yard stands: the clock and the give-up reset
		gYfSince = -1;
		gYfGaveTier = 0;
		gYfTier = 0;
		return 0;
	}
	// review 99u: a seat with no plant standing rebuilds its line first; a tier given up stays given up until a yard
	// of it stands (overflow flapping round the waiver bar must not re-arm the hold)
	int yfT = yfNeed;
	if ((Factory::gFactoryCount == 0) || (!WealthWaiver() && !yfSea && !yfSeat) || (gYfGaveTier == yfNeed))   // 112: sea, no waiver; 260: sea seat's T2 yard
		yfT = 0;
	if (yfT > 0) {
		bool yfCan = false;
		const array<int>@ yfOwn = OwnedDefs();
		for (uint oi = 0; oi < yfOwn.length(); ++oi) {
			const int yfD = yfOwn[oi];
			if ((gOwnCount[yfD] > 0) && Catalog::gMobile[yfD] && Catalog::gBuilder[yfD] && YardBuilder(yfD, yfT)) {
				yfCan = true;
				break;
			}
		}
		if (!yfCan)
			yfT = 0;
	}
	if (yfT > 0) {
		if (gYfSince < 0) {
			gYfSince = ai.frame;
		} else if (ai.frame - gYfSince > int(ai.GetTunable("apex_yard_first_s", TUNE_YARD_FIRST_S)) * SECOND) {
			gYfGaveTier = yfT;   // owed too long with nothing started: other plants go ahead
			gScGaveAt = ai.frame;   // apex-patch (local) 112
			if (yfSea)
				++gScGaveN;
			AiLog(Factory::T() + "apex: plant-yard-first t=" + ai.teamId + " gave-up T" + yfT);
			yfT = 0;
		}
	}
	gYfTier = yfT;
	return yfT;
}

// apex-patch (local) 99w: THE PLANT THAT MAKES MOBILE ANTI-NUKES (user 2026-12-10: "i don't see mobile ANs being
// built"; 11 of 16 seats owed 3-6 and had none, because no plant of theirs could make one: Cortex seats owned the T2
// bot lab, Legion seats no T2 vehicle plant). While land ones are owed and no plant of ours (standing or ordered)
// makes one, the cheapest plant that does is owed, 99u's way: others wait, a builder that can build it proposes it.
// 99u's owed yard goes first. Released after apex_an_plant_s owed with nothing started, until such a plant stands.
int gApSince = -1;
bool gApGave = false;
int gApLogAt = 0;
int gApTarget = 0;      // 99y: the def the clock runs for (plant, constructor or lab)
int gApAskAt = -1;      // 99y: last frame a builder able to build the owed plant asked
int gApConDef = 0;      // 99y: the constructor owed now (0 none)
int gApConN = 0;        // 99y: constructors ordered this episode
int gApNoneLogAt = 0;
int gApConAt = -1;      // review 99y: frame of the last constructor order
int gApGaveAt = -1;     // apex-patch (local) 186: when it gave up (it asks again after apex_an_retry_s)
int gApOwedAt = -1000000;   // apex-patch (local) 186: the last frame an owed plant was returned (decide.as hoists it)
string gApStep = "none";

bool AnPlantMakes(int d)
{
	if (!Catalog::ValidId(d))
		return false;
	const array<int>@ apB = Catalog::gBuildsList[d];
	for (uint i = 0; i < apB.length(); ++i) {
		const int apD = apB[i];
		if (Catalog::ValidId(apD) && Catalog::gAvailable[apD] && Catalog::gMobile[apD] && Catalog::gAntiNuke[apD]
			&& !Catalog::gBuilder[apD] && !IsNavyDef(apD))
			return true;
	}
	return false;
}

// The owed plant def (0 = none). Not cached: a second builder asked in the same frame must see the first one's order.
int AnPlantOwed()
{
	if ((ai.GetTunable("apex_an_plant", TUNE_AN_PLANT) <= 0.f) || !MobAnOn() || EcoOnly() || EcoQuiet()
		|| (MobAnOwedLand() <= MobAnHaveOwn())) {   // apex-patch (local) 186: a spare built for a teammate is not ours
		gApSince = -1;   // review 99w: nothing owed, so a later debt starts its own clock and hold
		gApGave = false;
		gApConDef = 0;   // 99y: the episode ends
		gApConN = 0;
		gApTarget = 0;
		return 0;
	}
	// apex-patch (local) 186: while a teammate can supply the unit, no plant is asked for and no other plant is held
	if (MobAnSupplied()) {
		gApSince = -1;
		gApGave = false;
		gApConDef = 0;
		gApConN = 0;
		gApTarget = 0;
		return 0;
	}
	const array<int>@ apOwn = OwnedDefs();
	for (uint oi = 0; oi < apOwn.length(); ++oi) {
		const int apD = apOwn[oi];
		if ((gOwnCount[apD] > 0) && !Catalog::gMobile[apD] && (Catalog::gBuildsList[apD].length() > 0)
			&& AnPlantMakes(apD)) {
			gApSince = -1;   // one stands: the clock and the give-up reset
			gApGave = false;
			gApConDef = 0;   // 99y
			gApConN = 0;
			gApTarget = 0;
			return 0;
		}
	}
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int apC = gComDef[ci];
		if ((gComState[ci] != CS_FINISHED) && Catalog::ValidId(apC) && !Catalog::gMobile[apC]
			&& (Catalog::gBuildsList[apC].length() > 0) && AnPlantMakes(apC)) {
			gApSince = -1;   // one is ordered
			gApConDef = 0;   // 99y
			return 0;
		}
	}
	if (Factory::gFactoryCount == 0) {
		gApSince = -1;
		gApConDef = 0;
		return 0;   // a seat with no plant standing rebuilds its line first
	}
	gApConDef = 0;
	int apBest = 0;
	for (uint oi = 0; oi < apOwn.length(); ++oi) {
		const int apU = apOwn[oi];
		if ((gOwnCount[apU] <= 0) || !Catalog::gMobile[apU] || !Catalog::gBuilder[apU])
			continue;
		const array<int>@ apB = Catalog::BuildsOf(apU);
		for (uint i = 0; i < apB.length(); ++i) {
			const int apD = apB[i];
			if (Catalog::gAvailable[apD] && !Catalog::gMobile[apD] && !Catalog::gSub[apD]
				&& (Catalog::gBuildsList[apD].length() > 0) && AnPlantMakes(apD)
				&& ((apBest == 0) || (Catalog::gCostM[apD] < Catalog::gCostM[apBest])))
				apBest = apD;
		}
	}
	// apex-patch (local) 99y: THE CHAIN. With no builder of ours able to build an anti-nuke plant, the constructor
	// that can (step=con, made by a plant of ours, nothing held), else the plant that makes that constructor
	// (step=lab, owed like the anti-nuke plant).
	const bool apChain = ai.GetTunable("apex_an_chain", TUNE_AN_CHAIN) > 0.f;
	int apTgt = apBest;
	string apStep = "plant";
	if ((apBest == 0) && apChain) {
		const int apCon = AnConFor(0);
		if (apCon > 0) {
			apStep = "con";
			apTgt = apCon;
		} else {
			for (uint oi = 0; oi < apOwn.length(); ++oi) {
				const int apU = apOwn[oi];
				if ((gOwnCount[apU] <= 0) || !Catalog::gMobile[apU] || !Catalog::gBuilder[apU])
					continue;
				const array<int>@ apB = Catalog::BuildsOf(apU);
				for (uint i = 0; i < apB.length(); ++i) {
					const int apD = apB[i];
					if (Catalog::gAvailable[apD] && !Catalog::gMobile[apD] && !Catalog::gSub[apD]
						&& (Catalog::gBuildsList[apD].length() > 0) && AnLabMakesCon(apD)
						&& ((apStep != "lab") || (Catalog::gCostM[apD] < Catalog::gCostM[apTgt]))) {
						apStep = "lab";
						apTgt = apD;
					}
				}
			}
		}
	}
	gApStep = (apTgt > 0) ? apStep : "none";
	if (apTgt == 0) {
		gApSince = -1;
		if (apChain && (ai.frame >= gApNoneLogAt)) {
			gApNoneLogAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " step=none land=" + MobAnOwedLand() + "/"
				+ MobAnHave(false));
		}
		return 0;
	}
	if (apTgt != gApTarget) {   // 99y: each step gets its own clock and give-up
		gApTarget = apTgt;
		gApSince = -1;
		gApGave = false;
		gApConN = 0;   // review 99y: and its own constructor budget
	}
	// review 99y: a step under way (its lab framed or ordered, its constructor queued) does not run the clock out
	bool apBusy = (apStep == "con") && (Brain::PendAnyOf(apTgt) > 0);
	for (uint ci = 0; !apBusy && (apStep == "lab") && (ci < ComLen()); ++ci)
		apBusy = (gComState[ci] != CS_FINISHED) && (gComDef[ci] == apTgt);
	if (apBusy && !gApGave)
		gApSince = ai.frame;
	// apex-patch (local) 186: after giving up it rests apex_an_retry_s and asks again (nothing else started the plant again)
	if (gApGave && MobAnSupplyOn() && (ai.frame - gApGaveAt >= int(ai.GetTunable("apex_an_retry_s", TUNE_AN_RETRY_S)) * SECOND)) {
		gApGave = false;
		gApSince = ai.frame;
		AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " retry " + Catalog::Def(apTgt).GetName() + " step=" + apStep);
	}
	if (gApGave)
		return 0;
	if (gApSince < 0) {
		gApSince = ai.frame;
	} else if (ai.frame - gApSince > int(ai.GetTunable("apex_an_plant_s", TUNE_AN_PLANT_S)) * SECOND) {
		gApGave = true;   // owed too long with nothing started: other plants go ahead
		gApGaveAt = ai.frame;   // apex-patch (local) 186
		AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " gave-up " + Catalog::Def(apTgt).GetName()
			+ " step=" + apStep);
		return 0;
	}
	if (apStep == "con") {
		gApConDef = apTgt;
		return 0;   // nothing held while the constructor is made
	}
	// 99y: an owed plant that no builder able to build it has asked for in apex_an_ask_s gets a fresh constructor
	// that can (a new one asks at once; the able one may be busy for minutes)
	if (apChain && (apStep == "plant")) {
		const int apRef = (gApAskAt > gApSince) ? gApAskAt : gApSince;
		if (ai.frame - apRef > int(ai.GetTunable("apex_an_ask_s", TUNE_AN_ASK_S)) * SECOND)
			gApConDef = AnConFor(apTgt);
	}
	gApOwedAt = ai.frame;   // apex-patch (local) 186
	return apTgt;
}

// apex-patch (local) 99y: per def, cached: 1 yes, 2 no, 0 unknown.
array<int> gApMk;   // a plant that makes an available land mobile anti-nuke
array<int> gApCk;   // a mobile builder that builds such a plant

bool AnPlantMakesC(int d)
{
	if (!Catalog::ValidId(d))
		return false;
	if (gApMk.length() <= uint(d))
		gApMk.resize(Catalog::gDefCount + 1);
	if ((gApMk[d] == 0) || ((gApMk[d] >= 2) && (ai.frame - (gApMk[d] - 2) > 30 * SECOND)))
		gApMk[d] = AnPlantMakes(d) ? 1 : (ai.frame + 2);   // review 99y: a "no" is the frame it was found, +2
	return gApMk[d] == 1;
}

// A mobile builder that can build the given plant (0: any anti-nuke plant).
bool AnConBuilds(int c, int plantD)
{
	if (!Catalog::ValidId(c) || !Catalog::gAvailable[c] || !Catalog::gMobile[c] || !Catalog::gBuilder[c])
		return false;
	if (plantD > 0)
		return Catalog::BuildsOf(c).find(plantD) >= 0;
	if (gApCk.length() <= uint(c))
		gApCk.resize(Catalog::gDefCount + 1);
	if ((gApCk[c] == 0) || ((gApCk[c] >= 2) && (ai.frame - (gApCk[c] - 2) > 30 * SECOND))) {
		gApCk[c] = ai.frame + 2;   // review 99y: a "no" is re-asked after 30 s
		const array<int>@ acB = Catalog::BuildsOf(c);
		for (uint i = 0; i < acB.length(); ++i) {
			const int acD = acB[i];
			if (Catalog::ValidId(acD) && Catalog::gAvailable[acD] && !Catalog::gMobile[acD] && !Catalog::gSub[acD]
				&& (Catalog::gBuildsList[acD].length() > 0) && AnPlantMakesC(acD)) {
				gApCk[c] = 1;
				break;
			}
		}
	}
	return gApCk[c] == 1;
}

// A plant whose products include a constructor that can build an anti-nuke plant.
bool AnLabMakesCon(int d)
{
	if (!Catalog::ValidId(d))
		return false;
	const array<int>@ alP = Catalog::gBuildsList[d];
	for (uint i = 0; i < alP.length(); ++i) {
		if (AnConBuilds(alP[i], 0))
			return true;
	}
	return false;
}

// The cheapest constructor a standing plant of ours makes that can build plantD (0: any anti-nuke plant); 0 none.
int AnConFor(int plantD)
{
	int acBest = 0;
	const array<int>@ acOwn = OwnedDefs();
	for (uint oi = 0; oi < acOwn.length(); ++oi) {
		const int acF = acOwn[oi];
		if ((gOwnCount[acF] <= 0) || Catalog::gMobile[acF] || (Catalog::gBuildsList[acF].length() == 0))
			continue;
		const array<int>@ acP = Catalog::gBuildsList[acF];
		for (uint i = 0; i < acP.length(); ++i) {
			const int acC = acP[i];
			if (AnConBuilds(acC, plantD) && ((acBest == 0) || (Catalog::gCostM[acC] < Catalog::gCostM[acBest])))
				acBest = acC;
		}
	}
	return acBest;
}

// apex-patch (local) 99y: the owed constructor for this lab's products (production.as), at most apex_an_con_max per
// owed episode, none while one is pending.
CCircuitDef@ AnConOrder(const array<int>@ prods)
{
	if ((prods is null) || EcoOnly() || (ai.GetTunable("apex_an_chain", TUNE_AN_CHAIN) <= 0.f))
		return null;
	AnPlantOwed();   // refreshes gApConDef (ProposePlant may not have run: an in-flight plant returns before it)
	if ((gApConDef <= 0) || (prods.find(gApConDef) < 0) || (Brain::PendAnyOf(gApConDef) > 0)
		|| (float(gApConN) >= ai.GetTunable("apex_an_con_max", TUNE_AN_CON_MAX))
		|| ((gApConAt >= 0) && (ai.frame - gApConAt < 30 * SECOND)))
		return null;
	gApConAt = ai.frame;   // review 99y: two labs asking in one frame, or a decision not queued, do not spend both
	++gApConN;
	return Catalog::Def(gApConDef);
}

// apex-patch (local) 151: a T2 lab or gantry of ANOTHER faction than the seat's own, while the seat already runs that class
// of plant in its own faction: priced as variety (apex_kit_variety) and not a copy of its own.
bool KitVarietyFor(int kvD)
{
	if (!KitOn())
		return false;
	const int kvOwn = KitOwnFac();
	const int kvF = KitFacOf(kvD);
	if ((kvOwn == 0) || (kvF == 0) || (kvF == kvOwn))
		return false;
	const bool kvGant = IsGantryDef(kvD);
	if (!kvGant && (PlantTier(kvD) < 2))
		return false;
	// only the FIRST plant of that class in the other faction is variety; a foreign copy stays kin
	for (uint kvJ = 0; kvJ < ComLen(); ++kvJ) {
		const int kvS = gComDef[kvJ];
		if ((Catalog::gBuildsList[kvS].length() == 0) || (KitFacOf(kvS) != kvF) || ComAbandoned(kvJ)
			|| ((gComState[kvJ] != CS_FINISHED) && (gComState[kvJ] != CS_FRAMED)))
			continue;
		if (kvGant ? IsGantryDef(kvS) : (!IsGantryDef(kvS) && (PlantTier(kvS) >= 2) && (PlantClass(kvS) == PlantClass(kvD))))
			return false;
	}
	for (uint kvI = 0; kvI < ComLen(); ++kvI) {
		const int kvR = gComDef[kvI];
		if ((Catalog::gBuildsList[kvR].length() == 0) || (KitFacOf(kvR) != kvOwn) || ComAbandoned(kvI))
			continue;
		if ((gComState[kvI] != CS_FINISHED) && ((gComTask[kvI] is null) || (Requests::Workers(gComTask[kvI]) == 0)))
			continue;
		if (kvGant ? IsGantryDef(kvR) : (!IsGantryDef(kvR) && (PlantTier(kvR) >= 2) && (PlantClass(kvR) == PlantClass(kvD))))
			return true;
	}
	return false;
}
//------------------------------------------------------------------------------
// apex-patch (local) 152 (spec docs/superpowers/specs/2026-12-19-apex-vehicle-line-design.md): VEHICLES AS THE SECOND LINE
// (user 2026-12-19: "vehicles are not very well prioritised, need to give them similar weightings to bots so a wider variety
// of army is used"). 11 of 14 seats opened with a bot lab and then skipped the vehicle plant as "overline" 30-44 times,
// so the T2 vehicle plant (reached only by vehicle constructors) was never ordered.
//------------------------------------------------------------------------------
bool LineMixOn()
{
	return ai.GetTunable("apex_mix_lines", TUNE_MIX_LINES) > 0.f;
}

// 1 the T1 bot lab, 2 the T1 vehicle plant, 0 anything else
int LineMixKindOf(int lmD)
{
	if (!Catalog::ValidId(lmD))
		return 0;
	const string lmN = Catalog::Def(lmD).GetName();
	if ((lmN == Factory::armlab) || (lmN == Factory::corlab) || (lmN == Factory::leglab))
		return 1;
	if ((lmN == Factory::armvp) || (lmN == Factory::corvp) || (lmN == Factory::legvp))
		return 2;
	return 0;
}

// our place in the team roster (ai.GetTeamIds, ordered by team id, self included): no publish dependency, so it is the
// same at frame 1
int LineMixSeatIdx()
{
	array<Id>@ lmTeam = ai.GetTeamIds();
	if (lmTeam is null)
		return 0;
	for (uint lmI = 0; lmI < lmTeam.length(); ++lmI)
		if (int(lmTeam[lmI]) == ai.teamId)
			return int(lmI);
	return 0;
}

bool gLmOpenLogged = false;
// The opener where the map suits bots and vehicles alike: odd seats open with the vehicle plant (1), even with the bot lab
// (2). 0 leaves the choice to the market.
int LineMixOpener(const array<int>@ lmBuilds)
{
	if (!LineMixOn() || (lmBuilds is null))
		return 0;
	float lmBot = -1.f;
	float lmVeh = -1.f;
	for (uint lmI = 0; lmI < lmBuilds.length(); ++lmI) {
		const int lmD = lmBuilds[lmI];
		if (!Catalog::gAvailable[lmD])
			continue;
		const int lmK = LineMixKindOf(lmD);
		if (lmK == 0)
			continue;
		const float lmC = LineCoverage(lmD);
		if (lmK == 1) {
			if (lmC > lmBot)
				lmBot = lmC;
		} else if (lmC > lmVeh)
			lmVeh = lmC;
	}
	if ((lmBot <= 0.f) || (lmVeh <= 0.f))
		return 0;
	const float lmHi = (lmBot > lmVeh) ? lmBot : lmVeh;
	const float lmLo = (lmBot > lmVeh) ? lmVeh : lmBot;
	const bool lmClose = (lmHi - lmLo) <= ai.GetTunable("apex_mix_open_band", TUNE_MIX_OPEN_BAND) * lmHi;
	if (!gLmOpenLogged) {
		gLmOpenLogged = true;
		AiLog(Factory::T() + "apex: line-mix t=" + ai.teamId + " bots=" + formatFloat(lmBot, "", 0, 1) + " vehicles="
			+ formatFloat(lmVeh, "", 0, 1) + " why=" + (lmClose ? "open" : "kept") + " seat=" + LineMixSeatIdx());
	}
	if (!lmClose)
		return 0;
	return ((LineMixSeatIdx() % 2) == 1) ? 1 : 2;
}

int gLmSecondLogged = 0;
// A T1 land plant of a class we run none of is no "over the line" while we run a T1 plant of the other class
bool LineMixSecond(int lsD)
{
	if (!LineMixOn())
		return false;
	const int lsK = LineMixKindOf(lsD);
	if (lsK == 0)
		return false;
	int lsRun1 = 0;
	int lsRun2 = 0;
	for (uint lsI = 0; lsI < ComLen(); ++lsI) {
		const int lsR = LineMixKindOf(gComDef[lsI]);
		if ((lsR == 0) || ComAbandoned(lsI) || ((gComState[lsI] != CS_FINISHED) && (gComState[lsI] != CS_FRAMED)))
			continue;
		if (lsR == 1)
			++lsRun1;
		else
			++lsRun2;
	}
	const bool lsEx = (lsK == 1) ? ((lsRun1 == 0) && (lsRun2 > 0)) : ((lsRun2 == 0) && (lsRun1 > 0));
	if (lsEx && ((gLmSecondLogged & lsK) == 0)) {
		gLmSecondLogged |= lsK;
		AiLog(Factory::T() + "apex: line-mix t=" + ai.teamId + " bots=" + lsRun1 + " vehicles=" + lsRun2 + " why=second def="
			+ Catalog::Def(lsD).GetName());
	}
	return lsEx;
}
// apex-patch (local) 186: a site for the owed anti-nuke plant: on the map, out of the enemy's reach, and inside the base once
// the base plan has grown (before that there is no footprint to be inside of).
bool AnPlantSiteOk(const AIFloat3& in anAt)
{
	if (!OnMap(anAt) || Builder::InEnemyReach(anAt))
		return false;
	// Base::Inside is a depth band (lateral slack is 100000), so it can refuse a flank site behind the anchor: within the base radius also passes
	return !Base::Ready() || !Base::gGrown || Base::Inside(anAt) || (Builder::gHomeSet && (anAt.distance2D(Builder::gHomePos) <= BaseR()));
}

Want@ ProposePlant(CCircuitUnit@ unit)
{
	Want w;
	if ((gApTarget > 0) && (gApStep == "plant") && (Catalog::BuildsOf(int(unit.circuitDef.id)).find(gApTarget) >= 0))
		gApAskAt = ai.frame;   // apex-patch (local) review 99y: asked
	// The MARGINAL plant: worth anything only if income supports another
	// line (~50 m/s each, apexearth's number). Not a cap -- a price of zero
	// past what the economy can feed, of any lab type.
	TrackIncome();
	const float per = ai.GetTunable("apex_plant_income_per", TUNE_PLANT_INCOME_PER);
	// Metal nothing is spending counts as spare line capacity on top of the
	// income estimate: it is the direct proof the lines we hold cannot eat
	// what we make (apexearth: "if you are super wealthy, always overflowing
	// metal, make more Gantries... or adv air labs too").
	const float structInc = ((gIncEma > 0.f) ? gIncEma : Eco::MInc())
			+ OverflowM();
	const int supported = 1 + int(structInc / ((per > 1.f) ? per : 50.f));
	const bool overLine = (Factory::gFactoryCount
			+ Requests::LiveCountOf(int(Task::BuildType::FACTORY)) >= supported);
	// ...except the FIRST way into the water. A shipyard is not a second copy
	// of a land line -- it is the only production that reaches water mexes and
	// the water half of the map, so owning a T1 lab must not price it out
	// (apexearth). A second shipyard is parallel capacity like anything else,
	// and pays the marginal-line price again.
	const bool waterOnly = overLine;
	// The first-way-into-the-water exemption belongs to the NAVAL LEAD only:
	// per-player it marched eight commanders to eight beaches.
	// apex_air_every: an air plant carries its own yield, so past the marginal line it is still priced.
	const bool evOn = Air::EveryOn();
	const bool navalEx = MapHasWater() && (OwnedWaterPlants() == 0) && NavalLead();
	const int yfOwed = YardFirstOwed();   // apex-patch (local) 99u
	const bool yfMine = (yfOwed > 0) && YardBuilder(int(unit.circuitDef.id), yfOwed);
	if ((yfOwed > 0) && (ai.frame >= gYfLogAt)) {
		gYfLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: plant-yard-first t=" + ai.teamId + " owed=T" + yfOwed + " by="
			+ unit.circuitDef.GetName() + " can=" + (yfMine ? 1 : 0) + " overflow=" + int(OverflowM()));
	}
	const int anOwed = (yfOwed > 0) ? 0 : AnPlantOwed();   // apex-patch (local) 99w: the yard first
	const bool anMine = (anOwed > 0) && (Catalog::BuildsOf(int(unit.circuitDef.id)).find(anOwed) >= 0);
	if (anMine)
		gApAskAt = ai.frame;   // 99y
	if ((anOwed > 0) && (ai.frame >= gApLogAt)) {
		gApLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " def=" + Catalog::Def(anOwed).GetName() + " by="
			+ unit.circuitDef.GetName() + " can=" + (anMine ? 1 : 0) + " land=" + MobAnOwedLand() + "/"
			+ MobAnHave(false) + " step=" + gApStep + ((gApConDef > 0) ? (" con=" + Catalog::Def(gApConDef).GetName()) : ""));
	}
	const bool seatHold = SeaFirstHold();   // apex-patch (local) 260: once a call, not per candidate
	const int uid = int(unit.circuitDef.id);
	const int ogS = OgrAskSlot(unit);   // apex-patch (local) 218: an outpost hand counts only its own base's plants below (-1 = every plant, as before)
	const bool onvAsk = (ogS >= 0) && OnvWants(ogS);   // apex-patch (local) 222: a naval outpost's hand may propose its one yard (false with the switch off)
	const array<int>@ builds = Catalog::BuildsOf(uid);
	// Expansion stream while ground remains, PLUS the production appetite a
	// new line would serve -- a lost lab re-prices itself from the army gap
	// even when every spot is claimed.
	const float fillS0 = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	const float aGap = ArmyTarget() - ArmyValue();
	const int lines0 = (Factory::gFactoryCount > 0) ? Factory::gFactoryCount : 0;
	float prodTerm = (aGap > 0.f)
			? (aGap / ((fillS0 > 1.f) ? fillS0 : 180.f))
				/ float(1 + lines0)
			: 0.f;
	// A LINE WE CANNOT FEED ADDS NO THROUGHPUT (apexearth: "no point buying a
	// new lab if we cannot fully utilize the first one"). The army gap above
	// is DEMAND, and demand alone was the whole production case for another
	// plant -- so the further behind we fell, the more attractive a second lab
	// became, even while the lines we owned were already spending every metal
	// we made. What a new line can actually serve is bounded by metal nothing
	// is spending; at zero spare it is a slower copy of the queue we have.
	{
		const float spare = SpareMetalRate();
		if (prodTerm > spare)
			prodTerm = spare;
		// With no line standing, the metal nothing spends is what a lab turns into army: the gap
		// read zero while the army was still alive, and a lost lab priced 0.01 for 3.5 minutes
		// while 70% of income was wasted (his 10-13).
		if ((lines0 == 0) && Base::gAnchorFinal && (spare > prodTerm))
			prodTerm = spare;
	}
	const float pipe = ai.GetTunable("apex_plant_pipe", TUNE_PLANT_PIPE)
			* Utilization();
	// The expansion half is per-plant: it is worth the share of open ground
	// this plant's own cons can reach (MeasureReach, applied below).
	const float stream = SpotM() * pipe;
	// The two halves are priced apart because only one of them is a TIER
	// question: the pipeline half (build power and expansion) is worth what
	// this plant's constructors reach, while the production half is worth
	// what the line can put on the field whatever tier it is.
	const float pipeTerm = BPGap() * pipe;
	const float prodHalf = prodTerm * pipe;
	// A copy of a line we run is asked what its pad would add: bounded by the metal nothing spends and by the fill
	// rate the gap still asks beyond what the lines deliver.
	const float spareFeed = SpareMetalRate();
	float gapLeft = (aGap > 0.f) ? (aGap / ((fillS0 > 1.f) ? fillS0 : 180.f)) : 0.f;
	for (uint lf = 0; (gapLeft > 0.f) && (lf < Factory::gFacUnits.length()); ++lf) {
		if (Factory::gFacUnits[lf] !is null)
			gapLeft -= Brain::LineOutMps(Factory::gFacUnits[lf].id);
	}
	if (gapLeft < 0.f)
		gapLeft = 0.f;
	if ((stream + pipeTerm + prodHalf <= 0.05f) && !evOn && !yfMine && !anMine && !onvAsk) {   // apex-patch (local) 99w: an owed plant is priced; 222: and a naval outpost's yard
		{ PlantSkipNote(unit, -1, "noterm"); return w; }
	}
	// None of these varies with the candidate plant; the two flags and the
	// denial premium were re-read per rung, and the fallback anchor -- a base
	// interior probe -- was re-derived for every rung whose own site was unset.
	const float waterFirstK = ai.GetTunable("apex_water_first", TUNE_WATER_FIRST);
	const bool inflOn = ai.GetTunable("apex_plant_inflight", TUNE_PLANT_INFLIGHT) > 0.f;
	const bool substOn = ai.GetTunable("apex_dup_bp_subst", TUNE_DUP_BP_SUBST) > 0.f;
	AIFloat3 homeAnchor;
	bool homeAnchorSet = false;
	AIFloat3 upAnchor;
	bool upAnchorOk = false;
	AIFloat3 winAsk(-1.f, 0.f, -1.f);
	// The opening plant, term by term: the decide line names only the winner.
	const bool candLog = (Factory::gFactoryCount == 0)
			&& (ai.frame >= gNextPlantCandLog);
	string cand = "";
	// his 10-13 test of the opening lab: 1 vehicles first, 2 bots first, 3 air first (his 10-20), 0 the market
	int firstLab = (Factory::gFactoryCount == 0) ? int(ai.GetTunable("apex_first_lab", TUNE_FIRST_LAB)) : 0;
	// apex-patch (local) 152: the tunable still wins; on a land seat where bots and vehicles suit the map alike, seats alternate
	if ((firstLab == 0) && (Factory::gFactoryCount == 0) && (yfOwed <= 0) && (anOwed <= 0) && !LandLocked()
		&& !(MapHasWater() && NavalLead()) && !Air::IsAirLead() && !gEcoRole && !EcoQuiet())
		firstLab = LineMixOpener(builds);
	bool wOwed = false;   // apex-patch (local) review 99w: the winner is an owed plant
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gSub[d])
			continue;   // submerged plants have no placement model
		if (Catalog::gBuildsList[d].length() == 0)
			continue;   // not a factory
		if (firstLab > 0) {
			const string nm = Catalog::Def(d).GetName();
			const bool veh = (nm == Factory::armvp) || (nm == Factory::corvp) || (nm == Factory::legvp);
			const bool bot = (nm == Factory::armlab) || (nm == Factory::corlab) || (nm == Factory::leglab);
			const bool air = (PlantClass(d) == PC_AIR) && (PlantTier(d) <= 1);
			if (!((firstLab == 1) ? veh : ((firstLab == 3) ? air : bot)))
				continue;
		}
		const int dClass = PlantClass(d);
		if (StrikeHoldsPlant(d))
			continue;   // his 10-24: no air lab in a rush; "stop making factories and just build army from what you have"
		const bool evAir = evOn && (dClass == PC_AIR);
		const bool onvY = onvAsk && (dClass == PC_WATER) && OnvYardOk(ogS, d);   // apex-patch (local) 222: this yard is the naval outpost's one
		if ((yfOwed > 0) && ((dClass != PC_WATER) || !yfMine || ((PlantTier(d) >= 2) != (yfOwed >= 2))))
			{ PlantSkipNote(unit, d, "yard-first"); continue; }   // apex-patch (local) 99u: the owed yard first
		if ((anOwed > 0) && ((d != anOwed) || !anMine))
			{ PlantSkipNote(unit, d, "an-first"); continue; }   // apex-patch (local) 99w: the owed anti-nuke plant first
		if (seatHold && (dClass != PC_WATER) && !anMine && (ogS < 0) && !CrosserLine(d))
			{ PlantSkipNote(unit, d, "seafirst"); continue; }   // apex-patch (local) 260: a sea seat wins the sea before land and air plants
		// Past the line count a plant we do not run is not priced, and a copy of one we run keeps only its pad's
		// production half: the spare-flow bound on it is the feed question the count stood in for.
		float cBp = 0.f;
		const float cThr = evAir ? -1.f : CopyLineMps(d, cBp);
		const bool padCopy = cThr >= 0.f;
		const bool overD = waterOnly && !evAir && !anMine && ((dClass != PC_WATER) || !(navalEx || yfMine || onvY))
			&& !LineMixSecond(d);   // 99u/99w; apex-patch (local) 152: the other land class is a second line, not over it
		if (overD && !padCopy)
			{ PlantSkipNote(unit, d, "overline"); continue; }
		// A naval lead with no hand that can reach its water buys the plant
		// that makes one before any other land plant.
		if ((dClass == PC_LAND) && MapHasWater() && NavalLead()
			&& (OwnedWaterPlants() == 0) && !OwnWaterCon() && !PlantMakesWaterCon(d))
			continue;
		// Hovers AND ships (his call 2026-09-28): once a yard stands, the next
		// land plant is the hover lab, whose cons build the land economy too.
		if (LandLocked() && (OwnedWaterPlants() > 0) && (OwnedCrosserPlants() == 0)
			&& (dClass == PC_LAND) && !CrosserLine(d))
			continue;
		// Cut off from the enemy, the first plant is a way onto the water: a
		// yard or a hover lab (his standing call, restated 2026-09-28).
		if ((Factory::gFacUnits.length() == 0) && (LandLocked() || SeaFirstPlant()) && !AnyPlantInFlight()   // apex-patch (local) 260
			&& (dClass != PC_WATER) && !CrosserLine(d))
			continue;
		// An air line for a player who is neither the air lead nor the eco
		// seat waits for his mandatory-air income, the same bar the air
		// mandate keeps: this market bought one at 30 income for half a
		// team because air cons reach the whole of a cliff map, and the
		// team fielded air where the enemy walked in with ground.
		// A 1v1's lone player is the air lead by default and waits the same (his
		// 2026-10-03: "we shouldn't be making an air lab early at all").
		if (!evAir && (dClass == PC_AIR) && (!Air::IsAirLead() || ((Military::AllyCount() <= 1.f) && !LandLocked()))
			&& !gEcoRole && !Military::EnemyAfloat()
			&& (Eco::MInc()
				< ai.GetTunable("apex_air_mandatory_income", TUNE_AIR_MANDATORY_INCOME)))
			{ PlantSkipNote(unit, d, "airincome"); continue; }
		// ...and a FRONT seat of a team with a rear builds ground (apexearth
		// 2026-10-02: "they're the first to die to enemies and need strong
		// ground army and defense to survive").
		{
			AIFloat3 smh;
			if (!evAir && (dClass == PC_AIR) && !Air::IsAirLead() && !gEcoRole
				&& (ShelterMate(smh) < 0) && Military::TeamHasSheltered())
				{ PlantSkipNote(unit, d, "frontseat"); continue; }
		}
		if (!evAir && DuelAirTechHeld(d))
			{ PlantSkipNote(unit, d, "duelheld"); continue; }
		// The water mandate is held and ships-only -- see the naval election
		// above. The commander may place it (the old ban on commanders at
		// water plants was removed at his call 2026-09-28). The backoff kills
		// the elect-order-abort churn for every def alike.
		if (Builder::AbortBackoff(d))
			{ PlantSkipNote(unit, d, "backoff"); continue; }
		if (dClass == PC_WATER) {
			if (!NavalLead() && !yfMine && !onvY)   // 99u: an owed yard is anyone's; 222: and a naval outpost's one yard
				continue;
			if (!PlantMakesShips(d) && (NavShipyardDef() > 0))
				continue;   // a hover platform is not a navy
		}
		const AIFloat3 here = unit.GetPos(ai.frame);
		// A floating plant stands in water, not at the base anchor, and is
		// worth nothing on a map without real water to stand in.
		AIFloat3 site(-1.f, 0.f, -1.f);
		if (Catalog::gFloater[d]) {
			if (!MapHasWater())
				continue;
			// A bot con elected to a beach it cannot build from re-elects
			// the same site forever (unreach-safe x6, no shipyard in 20 min).
			if (onvY)   // apex-patch (local) 222: the outpost's own cached wet site, never home's (the shared caches stay home's)
				site = OnvSite(ogS);
			else
				site = WetPlantSiteFor(Catalog::Def(d),
						Builder::gHomeSet ? Builder::gHomePos : here, uid, here);
			if (!OnMap(site)) {
				if (ai.frame >= gNextWetReachLog) {
					gNextWetReachLog = ai.frame + 60 * SECOND;
					AiLog("apex: wet-unreach t=" + ai.teamId + " " + unit.circuitDef.GetName()
						+ " " + Catalog::Def(d).GetName());
				}
				continue;
			}
			if (onvY && YardRefuse(unit, Catalog::Def(d), site)) {   // apex-patch (local) 222: a hand that cannot reach the outpost's water proposes no yard
				OnvSkipLog(ogS, "reach");
				continue;
			}
			// A YARD JUST SUNK IS NOT REBUILT INTO THE SAME FLEET (his
			// 2026-09-28: the south lake's yards died as they finished).
			// While the loss is fresh the next yard waits for a water gun
			// covering its shore; the water-defence want sites one there.
			if ((dClass == PC_WATER) && (ai.frame - gYardLostAt < 3 * MINUTE)
				&& !WaterGunCovers(site, 500.f)
				&& !(SeaContested() && (ai.frame - gYardLostAt >= 90 * SECOND)   // apex-patch (local) 112 (+review: 90 s)
					&& (ai.GetEnemyArmedCostNear(site, 1500.f) <= 0.f))) {
				if (ai.frame >= gNextYardHoldLog) {
					gNextYardHoldLog = ai.frame + 30 * SECOND;
					AiLog(Factory::T() + "apex: yard-hold t=" + ai.teamId + " "
						+ Catalog::Def(d).GetName() + " at=" + int(site.x) + ","
						+ int(site.z) + " -- guns first");
				}
				continue;
			}
		}
		// A plant that cannot produce a mobile builder buys no expansion --
		// and the builder must be able to EXIST where the plant will stand: a
		// shipyard's ship-cons have no connected area at a land base (measured:
		// armsy chosen on Comet Catcher, a game-long placement failure).
		// The plant inherits its best product's MOBILITY: an air lab's cons
		// fly, which is what lets it compete once the base packs.
		const AIFloat3 at = OnMap(site) ? site : here;
		float bestMob = 0.f;
		int bestCon = -1;
		const array<int>@ prods = Catalog::gBuildsList[d];
		for (uint p = 0; p < prods.length(); ++p) {
			const int pd = prods[p];
			if (Catalog::gMobile[pd] && Catalog::gBuilder[pd]
				&& ai.CanDefReach(Catalog::Def(pd), at, at))
			{
				const float m = MobilityMult(pd);
				if (m > bestMob) {
					bestMob = m;
					bestCon = pd;
				}
			}
		}
		const bool hands = bestMob > 0.f;
		if (!hands)
			{ PlantSkipNote(unit, d, "nohands"); continue; }
		MeasureReach(d, bestCon, at, unit);
		// gMexOpen is the LAND asker's own probe and cannot see water ground,
		// so a water line asks its own reach whether any is open.
		const bool anyOpen = hands && ((dClass == PC_WATER)
				? (gPlantOpenReach[d] > 0) : gMexOpen);
		// Land-locked ground pays its stream AND a denial premium: taking it
		// first is also the enemy not taking it. Water only -- a shipyard's
		// ships hold the ground they claim, where air cons hold nothing.
		const float first = (dClass == PC_WATER)
				? waterFirstK * WaterUncontested()
				: 0.f;
		const float expTerm = anyOpen
				? stream * (gPlantReach[d] + gPlantLocked[d] * first) : 0.f;
		// NOTE: dupSubst is applied to the BUILD-POWER half below, not just to
		// production -- see the duplicate block. Expansion is not substitutable
		// (a nano claims no ground), so only pipeTerm is.
		const float rateMul = PipeRateMul(d, uid);
		float pipeT = !hands ? 0.f : (evAir ? Air::EvHandsTerm(pipeTerm, pipe) * Air::EvConEff(bestCon) : pipeTerm);
		const int handKin = (hands && HandsOnceOn()) ? HandKinOf(d, bestCon) : 0;
		if (handKin > 0)
			pipeT /= float(1 + handKin);
		const bool dominated = hands && HandsDominated(d, bestCon);
		// The team lab's handouts already bring part of an advanced plant's constructors (teamtech.as): seats
		// bought their own through this kind at full price.
		const float conHalf = (dominated || overD) ? 0.f : ((pipeT + expTerm) * rateMul * TeamTechMul(d, true));
		float cFeed = (cThr < spareFeed) ? cThr : spareFeed;
		if (cFeed > gapLeft)
			cFeed = gapLeft;
		// A copy's pad and hands build only what free metal feeds them: the spare rate averages surpluses and reads
		// 34 m/s on a seat spending 165 m/s over its income with 374 banked.
		const float freeM = FreeMetalFlow();
		if (cFeed > freeM)
			cFeed = freeM;
		if (cFeed < 0.f)
			cFeed = 0.f;
		const float handDrain = Catalog::gBuildPower[d] * (7.f / 80.f);
		const float handFeed = (handDrain > 0.1f) ? ((freeM < handDrain) ? (freeM / handDrain) : 1.f) : 1.f;
		// Only the PRODUCTION half is a tier question against THEM: what this
		// line would field is worth less while they field a tier above it. Its
		// constructor half buys mohos and build power, which their tier does
		// not devalue -- so a T2 lab is still bought for its cons.
		float prodOwn = evAir ? Air::EvPlantProdYield(d, fillS0)
				: (padCopy ? cFeed * pipe : prodHalf)
					* FoeTierPlantMul(d) * LineTerrainMul(d) * TeamLineMul(d) * RecordLineMul(d) * TeamFrontMul(d);
		// A LINE WE CANNOT FEED ADDS NO THROUGHPUT, air too (his 10-19: "we still build the second T2 plant too
		// early... I'd never do that until I have multiple fusion alive with energy converters"). The ground
		// half is already capped at the metal nothing spends (prodTerm above); the air yield was not. Converted
		// energy is metal income, so fusions feeding converters are what lift it.
		// The cap holds a new AIR line against the air lines we have (his 11-05: its intent was "not only producing
		// air"; capping the first air plant against every ground line's spend left seats with no air plant against
		// 693 bombers, c05-g1120). Ground survival is the seat caution's (EvSeatCaution).
		const float prodOwnRaw = prodOwn;
		const int airLines = evAir ? OwnAirPlants() : 0;
		const float spareNow = (evAir && AirFeedCapOn()) ? SpareMetalRate() : 0.f;
		if (evAir && (airLines > 0) && AirFeedCapOn() && (prodOwn > spareNow))
			prodOwn = (spareNow > 0.f) ? spareNow : 0.f;
		if (evAir && AirFeedCapOn() && (ai.frame >= gNextAirPlantDropLog)) {
			const float oldCapped = ((lines0 > 0) && (prodOwnRaw > spareNow)) ? ((spareNow > 0.f) ? spareNow : 0.f) : prodOwnRaw;
			const bool dropped = conHalf + prodOwn <= 0.05f;
			const bool freed = !dropped && (conHalf + oldCapped <= 0.05f);
			if (dropped || freed) {
				gNextAirPlantDropLog = ai.frame + 60 * SECOND;
				AiLog(Factory::T() + "apex: airplant-" + (dropped ? "drop" : "freed") + " t=" + ai.teamId + " "
					+ Catalog::Def(d).GetName() + " con=" + NnF(conHalf, 3) + " prod=" + NnF(prodOwnRaw, 3)
					+ " capped=" + NnF(prodOwn, 3) + " oldCapped=" + NnF(oldCapped, 3) + " spare=" + NnF(spareNow, 3)
					+ " lines=" + lines0 + " airPlants=" + airLines + " dominated=" + (dominated ? 1 : 0));
			}
		}
		// Economy-only: a lab builds constructors only, so the army it would field is no part of its worth (a bot
		// lab bought at gain 1.33 and a vehicle plant at 30 beside the air plants, 10-20).
		if (EcoOnly())
			prodOwn = 0.f;
		float gain = conHalf + prodOwn;
		// apex-patch (local) 99w: an OWED plant (99u's yard, the anti-nuke plant) is not dropped as worthless: other
		// plants are held for it, so a near-zero value left nothing proposed at all
		const bool owedD = (yfMine && (dClass == PC_WATER) && PlantMakesShips(d)) || (anMine && (d == anOwed)) || onvY;   // apex-patch (local) 222: a naval outpost's yard is gated by income and by home's own yard, so it is not priced out (gain floor, no payback cut)
		if (owedD) {
			const float owedFloor = ai.GetTunable("apex_owed_plant_gain", TUNE_OWED_PLANT_GAIN);
			if (gain < owedFloor)
				gain = owedFloor;
		}
		if (Factory::gFactoryCount == 0) {
			if (ai.frame >= gPlantHalvesNext) {
				gPlantHalvesNext = ai.frame + 20 * SECOND;
				gPlantHalvesAt = ai.frame;
			}
			if (gPlantHalvesAt == ai.frame)
				AiLog(Factory::T() + "apex: plant-halves t=" + ai.teamId + " " + Catalog::Def(d).GetName()
					+ " con=" + NnF(conHalf, 3) + " (pipe=" + NnF(pipeT, 3) + " exp=" + NnF(expTerm, 3) + " rate="
					+ NnF(rateMul, 2) + ") prod=" + NnF(prodOwn, 3) + " (half=" + NnF(prodHalf, 3) + " foe=" + NnF(FoeTierPlantMul(d), 2)
				+ " terr=" + NnF(LineTerrainMul(d), 2) + " team=" + NnF(TeamLineMul(d), 2) + " rec=" + NnF(RecordLineMul(d), 2)
				+ " air=" + (evAir ? 1 : 0) + ") front=" + NnF(TeamFrontMul(d), 2) + " gain=" + NnF(gain, 3)
				+ " aGap=" + int(aGap));
		}
		if (gain <= 0.05f)
			{ PlantSkipNote(unit, d, "s2060"); continue; }
		// A DUPLICATE line is only parallel capacity: value divides per
		// copy owned (watched: T1 air labs multiplying). And a plant whose
		// cons reach the extraction ceiling outranks a T1 copy -- "we want
		// multiple T2 air labs, not T1 air labs."
		// ...and a "copy" is any plant of the SAME REACH from the same
		// DOMAIN (land/air/water), not the same def -- a T2 bot lab and a T2
		// vehicle lab are parallel capacity of one tier (watched: both
		// bought when one was barely affordable), while a shipyard beside a
		// bot lab is not a copy of anything.
		const float myReach = PlantReachOf(d);
		// A LINE ORDERED IS A LINE, whoever remembers it -- one ledger read
		// (flipped 2026-08-27, shadow-measured first), one membership rule:
		// FINISHED, or hands on it. A builder walking to the site is
		// assigned, so the walk window (no frame yet, engine count 0) still
		// counts -- that was the second-copy hole. An UNMANNED order or
		// frame does not: its manning path is this def's own want (the fold
		// dedups the site), and counting it prices the resume as a duplicate
		// -- which strands the opening factories it was meant to protect.
		int reachKin = 0;
		const bool kitVar = KitVarietyFor(d);   // apex-patch (local) 151
		for (uint ci = 0; ci < ComLen(); ++ci) {
			const int rd = gComDef[ci];
			if (Catalog::gBuildsList[rd].length() == 0)
				continue;
			if ((ogS >= 0) && !OgrRowIn(ogS, ci))
				continue;   // apex-patch (local) 218: another base's plant is no copy of this outpost's
			if (kitVar && (KitFacOf(rd) == KitOwnFac()))
				continue;   // apex-patch (local) 151: another faction's plant is not a copy of our own
			if ((rd != d)
				&& ((PlantReachOf(rd) < myReach) || (PlantClass(rd) != dClass)))
				continue;
			if ((gComState[ci] != CS_FINISHED)
				&& ((gComTask[ci] is null)
					|| (Requests::Workers(gComTask[ci]) == 0)))
				continue;
			++reachKin;
		}
		// A LINE UNDER CONSTRUCTION IS A COMMITMENT WHATEVER ITS DOMAIN.
		// reachKin is a parallel-CAPACITY question and so is rightly per
		// domain, which left the rotation apexearth watched wide open: a bot
		// lab, then a vehicle plant, then an AIR plant, each one a different
		// class and so each priced as though nothing were in flight. Splitting
		// the same income across three unfinished frames finishes none of
		// them. Counted separately from reachKin because this is about the
		// FEED, not about capacity -- and it is a divisor, not a veto, so a
		// genuinely wanted air line still wins once it is worth twice a
		// half-built ground one.
		int liveOther = 0;
		for (uint fo = 0; inflOn && (fo < Requests::gLive.length()); ++fo) {
			IUnitTask@ ot = Requests::gLive[fo];
			if ((ot is null) || ot.IsDead() || (ot.buildDef is null))
				continue;
			const int od = int(ot.buildDef.id);
			if ((od == d) || Catalog::gMobile[od]
				|| (Catalog::gBuildsList[od].length() == 0))
				continue;
			if (PlantClass(od) != dClass)
				++liveOther;
		}
		// A COPY OF A TIER WE HAVE OUTGROWN buys the outgrown tier's
		// pipeline, not the one we would get for the same metal. apexearth:
		// "T1 air labs are mostly only useful for creating T1 air
		// constructors... we shouldn't want more than 1 of them. If our
		// economy is big enough to support multiple T1 air labs, we're better
		// off making T2 aircraft instead" -- and the same for T1 labs
		// generally. So the second line in a domain prices its CONSTRUCTOR
		// half at the share of the domain's best tier its own cons deliver,
		// which is what makes the money go to the advanced plant. Its
		// PRODUCTION half is untouched: a cheap line is still a line, and
		// what it puts on the field is the market's question, not the tier's.
		// Exempt while it unlocks a product nothing we own can make.
		// The tier discount applies to the CON half of EVERY plant, unlock or
		// not: a hover platform's cons are still T1 cons beside a standing T2
		// lab, whatever its products unlock. The unlock exemption stays where
		// it belongs -- on dupKin and the replant memory, the terms about
		// being a COPY. (One watched 1v1 bought 16 plants of ten different
		// defs in 24 minutes; every def change dodged every discount.)
		//
		// Against what we OWN or have in flight, never the catalog:
		// gAvailable is not tier-gated, so the catalog's T2 reach is "best"
		// from frame zero and comparing against it priced the OPENING lab at
		// a third -- first factory at minute nine, a floating hover plant
		// (seed 31). Nothing is outgrown before its better exists.
		float subMul = 1.f;
		{
			const float bestOwn = OwnedDomainReach(dClass);
			if ((myReach > 0.f) && (bestOwn > myReach))
				subMul = myReach / bestOwn;
		}
		// ...and the throughput half of a COPY is ALWAYS priced against the
		// nano substitute, never gated on a momentary NeediestLine read: a
		// line short of hands makes the copy LESS useful, not more. A plant
		// that UNLOCKS products no nano can deliver keeps the old rule --
		// substituted only while an existing line is short of hands -- and
		// DupBpSubstMul returns 1 when no nano def exists to substitute.
		const bool unlockCap = UnlocksProduct(d);
		// asked only where it can decide anything; logged below either way
		const float unlockW = (unlockCap && (reachKin > 0)) ? UnlockWorth(d) : 1.f;
		const bool isCopy = (reachKin > 0)
				&& !(unlockCap && (unlockW >= 1.f));
		// HIS RULING (2026-08-27): a copy of a lab we already run is
		// INELIGIBLE, not discounted -- "the want ... should come out as 0
		// ... we forward our want over to the nano." A zero never enters the
		// ranking, so neither the roulette's residual ticket nor the
		// executor's same-frame fall-through can buy it. The kin must be
		// FINISHED or have hands on it: an unmanned order is manned BY this
		// def's own want, so zeroing on it strangles the build it defers to.
		// The other escape is a substitute that cannot exist
		// (DupBpSubstMul == 1).
		bool dupUsable = false;
		for (uint ci = 0; isCopy && (ci < ComLen()); ++ci) {
			if (gComDef[ci] != d)
				continue;
			if ((ogS >= 0) && !OgrRowIn(ogS, ci))
				continue;   // apex-patch (local) 218
			if ((gComState[ci] == CS_FINISHED)
				|| ((gComTask[ci] !is null)
					&& (Requests::Workers(gComTask[ci]) > 0)))
			{
				dupUsable = true;
				break;
			}
		}
		const bool airLate = isCopy && AirLateCopy(d);
		// (No finished-factory guard: a copy of a lab still in its nanoframe
		// is the earliest and cheapest moment to refuse the duplicate.)
		float dupSubst = 1.f;
		if (substOn && !airLate) {   // a full nano block substitutes nothing
			AIFloat3 nlp;
			if (isCopy || (NeediestLine(nlp) > 0.f))
				dupSubst = DupBpSubstMul(d);
		}
		// A DIFFERENT LAB IS NOT A COPY. The divisor counted every same-reach
		// plant of the domain, so a T2 vehicle lab was halved by a standing T2
		// bot lab that fields entirely different units -- by the same amount
		// as a second bot lab, which fields nothing new. Nothing preferred the
		// variety. His ruling: a second lab of a type we run is the bad buy,
		// one that opens new units "would be OK". So only a plant that fields
		// nothing new pays the parallel-capacity divisor; the BP-substitution
		// price below keeps the real duplicate honest.
		const int dupKin = isCopy ? reachKin : 0;
		// BUILD POWER IS THE HALF THE NANO ACTUALLY REPLACES, and it was the
		// half left undiscounted: dupSubst only touched production while
		// pipeTerm (BPGap) went in at full price, so a duplicate lab was the
		// market's answer to a build-power shortfall. A COPY's expansion half
		// is substituted too -- the cons claim the ground, not the plant, and
		// nanos on the standing kin deliver the same cons cheaper. A new
		// capability keeps its expansion at full value.
		const float conSub = (dominated || overD) ? 0.f : ((pipeT * subMul * dupSubst * (isCopy ? handFeed : 1.f)
				+ expTerm * subMul * (isCopy ? dupSubst : 1.f)) * rateMul);
		// The seat caution (an air army before the ground army fills, in a duel) holds the PRODUCTION half only:
		// the air constructors are the hands that raise the turrets (his 10-20: "we don't have nano turrets because
		// we don't have the air cons building them"). On the whole price it zeroed the plant while no army stood.
		const float evCaution = evAir ? Air::EvSeatCaution() : 1.f;
		// The pad copy's production half is already the one new line's own addition, so the copies do not share it.
		const float prodDup = prodOwn * evCaution * ((evAir && !isCopy) ? 1.f : dupSubst);
		// In the opening the constructor half is held with it: an air plant's hands are metal the ground army has not had.
		const float conHeld = conSub * (evAir ? Air::EvOpeningCaution() : 1.f);
		// A copy adds one pad, which builds constructors or army at any moment, not both: its worth is the better use.
		float dupGain = padCopy ? ((conHeld / float(1 + dupKin) > prodDup) ? (conHeld / float(1 + dupKin)) : prodDup) : ((conHeld + prodDup) / float(1 + dupKin));
		if (liveOther > 0)
			dupGain /= float(1 + liveOther);
		if (padCopy && (dupGain > 0.f))
			NotePadCopy(d);
		// The duplicate decision, in one line, so the audit can assert it
		// rather than infer it from two labs standing.
		if ((((reachKin > 0) || (handKin > 0)) && (ai.frame >= gNextPlantDupLog))
			|| (padCopy && (ai.frame >= gNextPadCopyLog)))
		{
			if (padCopy)
				gNextPadCopyLog = ai.frame + 30 * SECOND;
			else
				gNextPlantDupLog = ai.frame + 30 * SECOND;
			AIFloat3 nlp2;
			AiLog(Factory::T() + "apex: plantdup " + Catalog::Def(d).GetName()
				+ " kin=" + reachKin + " handKin=" + handKin
				+ " dupKin=" + dupKin
				+ " unlocks=" + (unlockCap ? 1 : 0)
				+ " unlockW=" + formatFloat(unlockW, "", 0, 2)
				+ " liveOther=" + liveOther
				+ " subst=" + formatFloat(dupSubst, "", 0, 3)
				+ " lineNeed=" + formatFloat(NeediestLine(nlp2), "", 0, 2)
				+ " prod=" + formatFloat(prodOwn, "", 0, 2)
				+ " con=" + formatFloat(conHalf, "", 0, 2)
				+ " dupGain=" + formatFloat(dupGain, "", 0, 2)
				+ " thr=" + formatFloat(cThr, "", 0, 2) + " bp=" + int(cBp)
				+ " spare=" + formatFloat(spareFeed, "", 0, 1) + " gapLeft=" + formatFloat(gapLeft, "", 0, 1)
				+ " feed=" + formatFloat(padCopy ? cFeed : -1.f, "", 0, 2) + " over=" + (overD ? 1 : 0));
		}
		{
			const float ceilX = BestExtract();
			if (ceilX > 0.f)
				dupGain *= 1.f + myReach / ceilX;
		}
		if (kitVar)
			dupGain *= ai.GetTunable("apex_kit_variety", TUNE_KIT_VARIETY);   // apex-patch (local) 151
		// The quiet rear's expansion is AIR (apexearth: "the goal should be
		// air cons... stop making ground labs"): flying cons don't jam the
		// packed farm, and its army era is gantry-only. GROUND plants stop
		// pricing once one stands; air and water keep their full value --
		// neither one's cons compete for the packed farm's ground.
		if (EcoQuiet() && (Factory::gFactoryCount >= 1) && (dClass == PC_LAND))
			{ PlantSkipNote(unit, d, "ecoquiet"); continue; }
		// Ground first (his 12-05): while the ground army is under one fill, or home cannot hold what can reach it, an
		// air plant is not a candidate. A price cut alone still won against a builder with weak alternatives.
		// The advanced plant of an air line the seat already flies stays a candidate once the metal on hand pays for
		// it: metal the army has left unspent (12-07: basic bombers to minute 29 with 8-10k banked, the plant dropped
		// here on every ask). Let through with nothing banked it was bought at minute 6 and the army at 10 was 40%
		// smaller.
		const bool airUpgrade = evAir && unlockCap && (PlantTier(d) >= 2) && (OwnAirPlants() > 0)
			&& (Eco::MCur() >= Catalog::gCostM[d]);
		if (evAir && !airUpgrade && (Air::EvOpeningCaution() < 1.f) && !(FwdOn() && FwdAirOwed()))   // apex-patch (local) 182: the mandate's air plant is not refused as ground
			{ PlantSkipNote(unit, d, "ground"); continue; }
		// Plants stand at the base anchor -- the middle of what we own;
		// a floating one stands at the water it was priced against. Priced
		// against the walk THERE, not from where the asker happens to stand.
		if (!OnMap(site) && !homeAnchorSet) {
			const double _tA = Perf::T0();
			homeAnchorSet = true;
			homeAnchor = InteriorSite(EcoSiteFor(unit),
					Catalog::Def(int(unit.circuitDef.id)));
			upAnchorOk = UpgradeAnchor(Catalog::Def(int(unit.circuitDef.id)), upAnchor);
			Perf::Add("plant.anchor", _tA);
		}
		// ...beside the lathe that will raise it, when any stands: searched for the winner only, below.
		// Every candidate searched its own (7.6 ms a call, 56 ms worst in an 8v8) to price a walk
		// the anchor already prices.
		const AIFloat3 askAt = (upAnchorOk && MakesUpgradeHands(d)) ? upAnchor : homeAnchor;
		const AIFloat3 lands = OnMap(site) ? site : askAt;
		Want c;
		float plantG = dupGain * bestMob * PipeLatencyMult(d, Catalog::gBuildPower[uid]) * StandoutPlantPull(d);
		if (owedD) {   // apex-patch (local) review 99w: the owed plant's floor reaches its value, not only the s2060 test
			const float owedG = ai.GetTunable("apex_owed_plant_gain", TUNE_OWED_PLANT_GAIN);
			if (plantG < owedG)
				plantG = owedG;
		}
		if (((Factory::userData[d].attr & (Factory::Attr::T2 | Factory::Attr::T3)) != 0)
			&& !EcoQuiet())
			plantG *= RushMul(Catalog::gCostM[d]);
		const float liftG = PlantLiftGain(d);
		if ((liftG > 0.f) && (ai.frame >= gNextPlantLiftLog)) {
			gNextPlantLiftLog = ai.frame + 30 * SECOND;
			AiLog("apex: plant-lift t=" + ai.teamId + " " + Catalog::Def(d).GetName()
					+ " plant=" + formatFloat(plantG, "", 0, 3)
					+ " lift=" + formatFloat(liftG, "", 0, 3));
		}
		ValueOf(d, (plantG + liftG) * AirLineGroundMul(d) * BreachPlantMul(d, Catalog::gBuildPower[uid])
				* Builder::PlantSiteOdds(d),
				WalkSecTo(unit, lands), Catalog::gBuildPower[uid], c);
		if ((isCopy || AirPlant(d)) && (PlantTier(d) >= 2) && (ai.frame >= gNextAdvCopyLog)) {
			gNextAdvCopyLog = ai.frame + 15 * SECOND;
			AiLog(Factory::T() + "apex: advcopy " + Catalog::Def(d).GetName() + " v=" + formatFloat(c.value * 1000.f, "", 0, 2)
				+ " gain=" + formatFloat(c.gain, "", 0, 2) + " m=" + int(c.mCost) + " t=" + int(c.tCost)
				+ " by=" + unit.circuitDef.GetName() + " copy=" + (isCopy ? 1 : 0)
				+ " mob=" + formatFloat(bestMob, "", 0, 2) + " lat=" + formatFloat(PipeLatencyMult(d, Catalog::gBuildPower[uid]), "", 0, 2)
				+ " pull=" + formatFloat(StandoutPlantPull(d), "", 0, 2) + " alg=" + formatFloat(AirLineGroundMul(d), "", 0, 2)
				+ " breach=" + formatFloat(BreachPlantMul(d, Catalog::gBuildPower[uid]), "", 0, 2)
				+ " site=" + formatFloat(Builder::PlantSiteOdds(d), "", 0, 2)
				+ " cau=" + formatFloat(Air::EvOpeningCaution(), "", 0, 2)
				+ " dr=" + formatFloat(Military::DangerRatio(Military::DangerHorizonS()), "", 0, 2)
				+ " army=" + int(ArmyValue()) + "/" + int(ArmyTargetFull()) + " pad=" + (padCopy ? 1 : 0)
				+ " thr=" + formatFloat(cThr, "", 0, 1) + " spare=" + formatFloat(spareFeed, "", 0, 1)
				+ " gapLeft=" + formatFloat(gapLeft, "", 0, 1) + " feed=" + formatFloat(cFeed, "", 0, 1)
				+ " prod=" + formatFloat(prodOwn, "", 0, 2) + " con=" + formatFloat(conHeld, "", 0, 2)
				+ " dup=" + formatFloat(dupGain, "", 0, 2) + " plantG=" + formatFloat(plantG, "", 0, 2)
				+ " lift=" + formatFloat(liftG, "", 0, 2)
				+ " bank=" + int(Eco::MCur()) + " inc=" + formatFloat(Eco::MInc(), "", 0, 1)
				+ " pull=" + formatFloat(Eco::MPull(), "", 0, 1) + " use=" + formatFloat(aiEconomyMgr.metal.usage, "", 0, 1)
				+ " exc=" + formatFloat(aiEconomyMgr.metal.excess, "", 0, 1) + " sent=" + formatFloat(aiEconomyMgr.metal.sent, "", 0, 1)
				+ " stor=" + int(Eco::MStor()) + " mfree=" + formatFloat(MetalFreeRate(), "", 0, 1)
				+ " over=" + formatFloat(OverflowM(), "", 0, 1) + " free=" + formatFloat(freeM, "", 0, 1) + " handFeed=" + formatFloat(handFeed, "", 0, 2));
		}
		if (evAir)
			Air::EvNotePlant(d, c.value, evCaution);
		if (candLog) {
			cand += " " + Catalog::Def(d).GetName()
				+ "=" + formatFloat(c.value, "", 0, 2)
				+ "(con" + formatFloat(conHalf, "", 0, 2)
				+ ",prod" + formatFloat(prodOwn, "", 0, 2)
				+ ",reach" + formatFloat(gPlantReach[d], "", 0, 2)
				+ ",terr" + formatFloat(LineTerrainMul(d), "", 0, 2)
				+ ",rec" + formatFloat(RecordLineMul(d), "", 0, 2)
				+ ",rate" + formatFloat(rateMul, "", 0, 2)
				+ ",mob" + formatFloat(bestMob, "", 0, 2)
				+ ",lat" + formatFloat(PipeLatencyMult(d, Catalog::gBuildPower[uid]), "", 0, 2)
				+ ",site" + formatFloat(Builder::PlantSiteOdds(d), "", 0, 2)
				+ ")";
		}
		PlantExpApply(d, c);
		if (owedD && (c.value <= 0.f))
			c.value = 0.01f;   // review 99w: the owed plant is the only candidate left; it is proposed
		if (c.value > w.value) {
			wOwed = owedD;
			w = c;
			w.kind = WK_PLANT;
			@w.def = Catalog::Def(d);
			w.pos = lands;
			winAsk = OnMap(site) ? AIFloat3(-1.f, 0.f, -1.f) : askAt;
		}
	}
	// A PLANT THAT NEVER PAYS IS NOT BOUGHT (his 10-20 ruling: a hand whose best buy cannot earn
	// back its cost within the payback horizon helps a build instead). With nothing else on offer an amphibious
	// complex won at v=0.00 -- 46 hours to repay -- and every ground lab beside the air plants at 0.02-0.07.
	if (w.def !is null) {
		const float h = PayH();
		if ((h > 1.f) && !wOwed && (w.gain * h < w.mCost + w.tCost)) {   // review 99w: an owed plant is not cut
			++gPlantPaybackCut;
			if (ai.frame >= gPlantPaybackLogAt) {
				gPlantPaybackLogAt = ai.frame + 30 * SECOND;
				AiLog("apex: plant-payback t=" + ai.teamId + " " + w.def.GetName() + " gain=" + formatFloat(w.gain, "", 0, 2)
					+ " cost=" + int(w.mCost + w.tCost) + " h=" + int(h) + " cut=" + gPlantPaybackCut);
			}
			return Want();
		}
	}
	if ((w.def !is null) && OnMap(winAsk)) {
		const double _tL = Perf::T0();
		w.pos = LatheSite(w.def, Catalog::Def(int(unit.circuitDef.id)), winAsk);
		Perf::Add("plant.lathesite", _tL);
	}
	// apex-patch (local) 186: the owed anti-nuke plant stands inside the base and out of the enemy's reach (t1's replacement was
	// destroyed half built at 5112,7253, well forward of its base); none is proposed where that cannot be had
	if ((w.def !is null) && anMine && (int(w.def.id) == anOwed) && MobAnSupplyOn() && !AnPlantSiteOk(w.pos)) {
		if (homeAnchorSet && AnPlantSiteOk(homeAnchor)) {
			w.pos = homeAnchor;
		} else {
			if (ai.frame >= gNspSiteLogAt) {
				gNspSiteLogAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " def=" + w.def.GetName() + " site=held at=" + int(w.pos.x) + "," + int(w.pos.z));
			}
			gApGave = true;   // the rest starts at once: other plants are not held for apex_an_plant_s
			gApGaveAt = ai.frame;
			return Want();
		}
	}
	if (candLog && (cand.length() > 0)) {
		gNextPlantCandLog = ai.frame + 20 * SECOND;
		AiLog("apex: plantcand t=" + ai.teamId + " " + unit.circuitDef.GetName()
			+ " stream=" + formatFloat(stream, "", 0, 2)
			+ " pipe=" + formatFloat(pipeTerm, "", 0, 2)
			+ " prodHalf=" + formatFloat(prodHalf, "", 0, 2) + cand);
	}
	return w;
}


}  // namespace Market
