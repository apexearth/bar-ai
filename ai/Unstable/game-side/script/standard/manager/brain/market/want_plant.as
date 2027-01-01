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
	if (((Catalog::gMakeE[d] > 0.f) && GenObsoleteOnArrival(d))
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

// HOW FAST A LINE'S CONSTRUCTOR CLAIMS A SPOT: the walk at its speed plus the cheapest extractor at its build
// power. Every plant's expansion was credited the same stream, so a vehicle constructor's 54 speed and 90 build
// power bought nothing over a bot's 36 and 80 (his 12-16: Red Comet is flat, vehicles near equal or better).
array<float> gConMexSec;
float ConClaimSec(int con)
{
	if (int(gConMexSec.length()) <= Catalog::gDefCount) {
		gConMexSec.resize(Catalog::gDefCount + 1);
		for (uint i = 0; i < gConMexSec.length(); ++i)
			gConMexSec[i] = -1.f;
	}
	if (gConMexSec[con] < 0.f) {
		float best = 0.f;
		const array<int>@ b = Catalog::BuildsOf(con);
		for (uint i = 0; i < b.length(); ++i) {
			const int md = b[i];
			if (!Catalog::gAvailable[md] || (Catalog::gExtractsM[md] <= 0.f))
				continue;
			const float s = Catalog::BuildSecondsAt(md, Catalog::gBuildPower[con]);
			if ((best <= 0.f) || (s < best))
				best = s;
		}
		gConMexSec[con] = best;
	}
	const float sp = Catalog::gSpeed[con];
	float dist = gAvgWalkDist;
	if (Catalog::gFlyer[con])
		dist *= ai.GetTunable("apex_fly_short", TUNE_FLY_SHORT);
	return ((sp > 1.f) ? dist / sp : 0.f) + gConMexSec[con];
}
float LineClaimSec(int plantId)
{
	float best = 0.f;
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		const int pd = prods[p];
		if (!Catalog::gAvailable[pd] || !Catalog::gMobile[pd] || !Catalog::gBuilder[pd])
			continue;
		float s = ConClaimSec(pd);
		// ...after the constructor exists: its time on this plant's lathe and its metal at our income. Timed from a
		// constructor already standing, vehicles and hovers out-claimed bots (3.35 and 4.50 against 2.30) and the first
		// lab was a vehicle, air or hover plant in six of seven games (Isthmus 12-27)
		if (s > 0.f) {
			const float inc = Eco::MInc();
			const float feed = Catalog::gCostM[pd] / ((inc > 0.5f) ? inc : 0.5f);
			const float lathe = Catalog::BuildSecondsAt(pd, Catalog::gBuildPower[plantId]);
			s += (feed > lathe) ? feed : lathe;
		}
		if ((s > 0.f) && ((best <= 0.f) || (s < best)))
			best = s;
	}
	return best;
}
// Against the fastest claimer among the plants the asker could start, as PipeRateMul reads its pipe.
float ClaimRateMul(int plantId, int askerDef)
{
	const float own = LineClaimSec(plantId);
	if (own <= 0.f)
		return 1.f;
	float best = own;
	const array<int>@ builds = Catalog::BuildsOf(askerDef);
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gFloater[d] || Catalog::gSub[d]
			|| (Catalog::gBuildsList[d].length() == 0))
			continue;
		const float s = LineClaimSec(d);
		if ((s > 0.f) && (s < best))
			best = s;
	}
	return best / own;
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
	const float near = ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH);
	const AIFloat3 wet = ai.FindBuildSiteNear(plant, anchor, near);
	gWetPlantSite = (OnMap(wet) && (wet.distance2D(anchor) <= near) && FoeSailsTo(wet))
			? wet : AIFloat3(-1.f, 0.f, -1.f);
	if (OnMap(gWetPlantSite) || !OnMap(wet))
		return gWetPlantSite;
	// The nearest water is a lake no enemy hull reaches: other water in reach.
	float bestD = 0.f;
	for (int k = 0; k < 8; ++k) {
		const float a = float(k) * 0.7853982f;
		const AIFloat3 probe(anchor.x + cos(a) * near * 0.6f, 0.f,
				anchor.z + sin(a) * near * 0.6f);
		if (!OnMap(probe))
			continue;
		const AIFloat3 w2 = ai.FindBuildSiteNear(plant, probe, near * 0.6f);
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
	const float near = ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH);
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
		const AIFloat3 probe(anchor.x + cos(a) * near * 0.6f, 0.f,
				anchor.z + sin(a) * near * 0.6f);
		if (!OnMap(probe))
			continue;
		const AIFloat3 wet = ai.FindBuildSiteNear(plant, probe, near * 0.6f);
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
const string TV_NAVDRY = "navdry";
const string TV_CUTOFF = "cutoff";
const string TV_CUTAIR = "cutair";

// WHAT A SEAT'S FLEET COSTS THE TEAM, in seconds: the army its lane goes without, the fleet's share of the seat's army
// over the stake horizon for the part of the lane that is dry, and the walk to its shore. On the walk alone the middle
// seats of Supreme Isthmus built the ships and the seat beside the west lake never held the job (4 of 4 games, 12-30)
const float NAVY_SEAT_SHARE = 0.75f;
const float NAV_WALK = 40.f;
float NavSeatCost(int t, float dist)
{
	const float dry = ai.ReadTeamValue(t, TV_NAVDRY, 1.f);
	const float T = ai.GetTunable("apex_stake_horizon_s", TUNE_STAKE_HORIZON_S);
	return dry * NAVY_SEAT_SHARE * T + dist / NAV_WALK;
}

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
		if (!Catalog::gAvailable[d] || !CanBuildEver(d) || Catalog::gMobile[d]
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
	ai.PublishTeamValue(TV_CUTOFF, LandLocked() ? 1.f : 0.f);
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

bool gNavLead = false;
int gNavLeadAt = -999999;

// Water this seat can put a yard in: a seat cut off on dry ground has none to take, and held to water plants only
// it built no plant at all (a walled start on a hills map, 16 minutes).
bool OwnShore()
{
	const int sd = NavShipyardDef();
	return (sd > 0) && MapHasWater() && Builder::gHomeSet
		&& OnMap(WetPlantSite(Catalog::Def(sd), Builder::gHomePos));
}

// THE TEAM'S AIR SEAT AMONG ITS CUT-OFF SEATS. A seat with no walk to the enemy gives up no land army by flying; of
// two or more, the one furthest from its water gives up least at sea. Held once taken: it is paid for in plants.
bool gCutAir = false;
int gCutAirAt = -999999;
bool CutOffAirSeat()
{
	if (ai.frame < gCutAirAt + 5 * SECOND)
		return gCutAir;
	gCutAirAt = ai.frame;
	array<Id>@ mates = ai.GetTeamIds();
	if ((mates is null) || (mates.length() <= 1))
		return gCutAir;
	int best = -1, cut = 0;
	float bestD = -1.f;
	for (uint i = 0; i < mates.length(); ++i) {
		const int t = int(mates[i]);
		if (ai.ReadTeamValue(t, TV_CUTAIR, 0.f) > 0.5f) {
			gCutAir = (t == ai.teamId);
			return gCutAir;
		}
		if ((ai.ReadTeamValue(t, TV_CUTOFF, 0.f) < 0.5f) || (ai.ReadTeamValue(t, Military::TV_ECOSEAT, 0.f) > 0.5f))
			continue;
		++cut;
		const float d = ai.ReadTeamValue(t, TV_NAVDIST, 1e9f);
		if (d > bestD) {
			bestD = d;
			best = t;
		}
	}
	gCutAir = (cut >= 2) && (best == ai.teamId);
	if (gCutAir && (ai.frame >= 10 * SECOND)) {
		ai.PublishTeamValue(TV_CUTAIR, 1.f);
		AiLog(Factory::T() + "apex: cutoff-air t=" + ai.teamId + " of=" + cut + " shore=" + int(bestD));
	}
	return gCutAir;
}

// No walking line reaches them and this seat does not take the water: what flies is the only army it can field, so
// the ground-before-air holds have no ground army to wait for.
bool AirOnlyOut()
{
	return LandLocked() && (!OwnShore() || CutOffAirSeat());
}

bool NavalLead()
{
	if (ai.frame < gNavLeadAt + 10 * SECOND)
		return gNavLead;
	gNavLeadAt = ai.frame;
	if (LandLocked() && CutOffAirSeat()) {
		gNavLead = false;
		return gNavLead;
	}
	if (LandLocked() && OwnShore()) {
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
	const float myCost = NavSeatCost(ai.teamId, mine);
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
		if ((d >= 8e8f) || (ai.ReadTeamValue(t, TV_CUTAIR, 0.f) > 0.5f))
			continue;
		const AIFloat3 theirWet(ai.ReadTeamValue(t, TV_NAVX, -1.f), 0.f,
				ai.ReadTeamValue(t, TV_NAVZ, -1.f));
		if ((hull > 0) && OnMap(myWet) && OnMap(theirWet)
			&& !ai.CanDefReach(Catalog::Def(hull), myWet, theirWet))
			continue;   // another lake: its own lead
		const float c = NavSeatCost(t, d);
		if ((c < myCost) || ((c == myCost) && (t < ai.teamId)))
			++ahead;
	}
	gNavLead = ahead < quota;
	if (gNavLead && (ai.frame >= gNavOwedLogAt)) {
		gNavOwedLogAt = ai.frame + MINUTE;
		const int sd = NavShipyardDef();
		string hands = "";
		if (sd > 0) {
			const array<int>@ by = Catalog::gBuiltBy[sd];
			for (uint i = 0; i < by.length(); ++i)
				hands += " " + Catalog::Def(by[i]).GetName() + ":" + gOwnCount[uint(by[i])] + (WaterReachDef(by[i]) ? "w" : "");
		}
		AiLog(Factory::T() + "apex: navy-owed t=" + ai.teamId + " rate=" + NnF(NavyOwedRate(), 2) + " share=" + NnF(NavyShare(), 2)
			+ " target=" + int(ArmyTargetFull()) + " navy=" + int(NavyValue()) + " yards=" + OwnedWaterPlants()
			+ " yard=" + ((sd > 0) ? Catalog::Def(sd).GetName() : "-") + hands);
	}
	return gNavLead;
}
int gNavOwedLogAt = 0;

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
bool LineAllCrossers(int d)
{
	if (PlantClass(d) == PC_WATER)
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
bool CrosserLine(int d)
{
	return LandLocked() && LineAllCrossers(d);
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
	return CrossesWater(d);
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

// THE FLEET A NAVAL SEAT OWES AND HAS NO YARD FOR, metal a second: no other line can spend it, so it is what the first
// yard adds, and what the first hand able to raise that yard adds. Priced on extractors alone, a lab of the two water
// seats on Supreme Isthmus always made the hand that stops at the beach: a lead for 23 minutes, no yard (12-30)
float NavyOwedRate()
{
	if (!MapHasWater() || !NavalLead() || (OwnedWaterPlants() > 0))
		return 0.f;
	const float gap = ArmyTargetFull() * NavyShare() - NavyValue();
	if (gap <= 0.f)
		return 0.f;
	const float fill = gap / ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	const float feed = Eco::MInc() * Brain::TargetShare(Brain::ARMY) * NavyShare();
	return (fill < feed) ? fill : feed;
}

float YardHandWorth(int d)
{
	const int sd = NavShipyardDef();
	if ((sd <= 0) || !WaterReachDef(d))
		return 0.f;
	const array<int>@ by = Catalog::gBuiltBy[sd];
	bool can = false;
	for (uint i = 0; i < by.length(); ++i) {
		const int b = by[i];
		if (b == d)
			can = true;
		const CCircuitDef@ bd = Catalog::Def(b);
		if ((gOwnCount[uint(b)] > 0) && WaterReachDef(b) && (bd !is null) && !bd.IsRoleAny(Unit::Role::COMM.mask))
			return 0.f;
	}
	return can ? NavyOwedRate() : 0.f;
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
int gNextPlantZeroLog = 0;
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

bool CopyWaived(int d)
{
	// No waiver buys a copy of an outclassed plant: the retire law reclaims those for their ground (want_reclaim.as).
	if (PlantOutclassed(d))
		return false;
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

// The best combat unit a line fields, in the one unit-worth currency; 0 for a line with none.
// THE INCOME A PLANT'S LINE IS FED AT OVER ITS LIFE: our seats' share of the map's spots at our extractor's
// yield, or what we make now if more. Priced at the minute-1 income, every unit over ~100 metal read unaffordable
// and the first plant was chosen for its cheapest unit (his 12-16: holding half the map, is the vehicle plant fine?)
float PlantLifeMInc()
{
	CacheSpots();
	array<Id>@ mates = ai.GetTeamIds();
	const int seats = ((mates is null) || (mates.length() < 1)) ? 1 : int(mates.length());
	int foes = int(ai.GetEnemyTeamSize());
	if (foes < 1)
		foes = seats;
	const float fair = float(gAllSpots.length()) * float(seats) / float(seats + foes) / float(seats);
	const float held = fair * SpotM();
	const float now = Eco::MInc();
	return (held > now) ? held : now;
}

float BestLineUnitWorth(int plantId)
{
	float best = 0.f;
	const float life = PlantLifeMInc();
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		const int pd = prods[p];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd))
			continue;
		// the line's record is RecordLineMul's, taken once: each unit's own record left in counted it twice
		const float rec = RecordMul(pd);
		const float v = LineUnitWorthAt(pd, life) / ((rec > 0.f) ? rec : 1.f);
		if (v > best)
			best = v;
	}
	return best;
}

int gLineWorthLogN = 0;
void LogLineWorth(int plantId)
{
	if (gLineWorthLogN >= 12)
		return;
	++gLineWorthLogN;
	string row = "";
	const array<int>@ prods = Catalog::gBuildsList[plantId];
	for (uint p = 0; p < prods.length(); ++p) {
		const int pd = prods[p];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd))
			continue;
		row += " " + Catalog::Def(pd).GetName() + "=" + formatFloat(LineUnitWorth(pd), "", 0, 3)
			+ "(ppc" + formatFloat(UnitPPC(pd), "", 0, 3) + ",wet" + formatFloat(WaterFightMul(pd), "", 0, 2)
			+ ",spd" + int(Catalog::gSpeed[pd]) + ",m" + int(Catalog::gCostM[pd]) + ")";
	}
	AiLog("apex: line-worth-units t=" + ai.teamId + " " + Catalog::Def(plantId).GetName() + " foeSpd=" + int(FoeSpeedCap()) + " needSpd=" + int(CoverNeedSpeed()) + row);
}

// One more pad of a land line we run [army m/s] and its lathe: what a new line of another kind is fed like.
// kin: that line's def.
float KinPadMps(int dClass, float& out bp, int& out kin)
{
	bp = 0.f;
	kin = -1;
	float best = -1.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null) || (PlantClass(int(f.circuitDef.id)) != dClass))
			continue;
		float kbp = 0.f;
		const float t = CopyLineMps(int(f.circuitDef.id), kbp);
		if (t > best) {
			best = t;
			bp = kbp;
			kin = int(f.circuitDef.id);
		}
	}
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

// Their base is ground, not a point: the middle of a start box can be a cliff or a pond. On that point alone 7 of 8
// seats on Glacial Gap read as cut off and built ships, hovers and aircraft with a walk to the enemy open (12-30)
bool ReachesGroundNear(CCircuitDef@ cd, const AIFloat3& in from, const AIFloat3& in at, float r)
{
	for (int ring = 0; ring <= 4; ++ring) {
		const int n = (ring == 0) ? 1 : 8;
		for (int k = 0; k < n; ++k) {
			const float a = 6.2831853f * float(k) / float(n);
			const AIFloat3 p(at.x + 256.f * ring * cos(a), 0.f, at.z + 256.f * ring * sin(a));
			if (OnMap(p) && ai.CanDefReachAt(cd, from, p, r))
				return true;
		}
	}
	return false;
}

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
	if (!gReachProbeLogged && (cd !is null) && !Catalog::gAmphib[pd] && !IsHoverDef(pd)) {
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
		for (uint i = 0; (i < foe.length()) && dead; ++i) {
			if ((i == 1) && (foe[1].distance2D(foe[0]) < 1.f))
				continue;
			dead = !ReachesGroundNear(cd, home, foe[i], r);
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

// Whether what WALKS out of this plant gets to them: an amphibious tank on a vehicle plant's list crosses the seabed,
// and by it alone every island seat with a vehicle plant read as connected (Glacial Gap, 12-30). 1, 0, or -1: none walks.
int LineWalks(int plantDef)
{
	bool any = false;
	const array<int>@ prods = Catalog::gBuildsList[plantDef];
	for (uint i = 0; i < prods.length(); ++i) {
		const int pd = prods[i];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd) || Catalog::gFlyer[pd] || Catalog::gAmphib[pd] || IsHoverDef(pd))
			continue;
		const CCircuitDef@ cd = Catalog::Def(pd);
		if ((cd is null) || cd.IsRoleAny(Unit::Role::AA.mask))
			continue;
		if (!ReachDead(pd))
			return 1;
		any = true;
	}
	return any ? 0 : -1;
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
	// cut off means no walking line reaches them. One dead line was enough before: a seat whose bots could walk out
	// and whose hovers could not read as cut off, was offered only the hover lab, and built no plant in 42 minutes
	// (8v8 Baryon Tar Lake 12-29, the economy seat: 204k made, 25k spent)
	bool walks = false;
	for (int d = 1; (d <= Catalog::gDefCount) && !walks; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0) || (LineTier(d) != 1)
			|| (PlantClass(d) != PC_LAND) || !Producible(d) || LineAllCrossers(d))
			continue;
		const int w = LineWalks(d);
		if (w > 0)
			walks = true;
		else if (w == 0)
			by = d;
	}
	gLandLocked = !walks && (by > 0);
	if (gLandLocked != was)
		AiLog("apex: landlocked t=" + ai.teamId + " " + (gLandLocked ? 1 : 0)
			+ " by=" + ((by > 0) ? Catalog::Def(by).GetName() : "-"));
	return gLandLocked;
}

float LineUnitWorth(int pd)
{
	return LineUnitWorthAt(pd, Eco::MInc());
}
float LineUnitWorthAt(int pd, float mInc)
{
	if (AmphibDead(pd) || ReachDead(pd))
		return 0.f;
	float v = UnitPPC(pd) * WaterFightMul(pd) * SpeedWorthMul(pd);
	v *= 1.f + (Catalog::gLosR[pd] / 1000.f)
			* ai.GetTunable("apex_los_worth", TUNE_LOS_WORTH);
	// A STRONG UNIT NEEDS THE ECONOMY BEHIND IT (his 12-12, the Halberd): its worth is held to the share of one
	// fill of our army spend it leaves for the rest, the form the unlock's bill already takes.
	const float horA = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	const float fillM = mInc * Brain::TargetShare(Brain::ARMY) * ((horA > 1.f) ? horA : 180.f);
	if ((fillM > 0.f) && (Catalog::gCostM[pd] > 0.f))
		v *= fillM / (fillM + Catalog::gCostM[pd]);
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

// THE PART OF A PLANT'S HANDS WE DO NOT ALREADY MAKE: against a standing plant that reaches as far, only the speed its
// constructor adds over that plant's best counts. Counted whole unless matched or beaten, a hover plant at minute 1.8
// and an air plant at 4 were bought for their constructors beside a bot lab, on 17 metal/s; all eight seats built an
// air plant and five held three or more plant types by minute 14 (Supreme Isthmus 8v8, 12-28)
float HandsExcess(int d, int con)
{
	if (!Catalog::ValidId(con))
		return 1.f;
	const float myReach = PlantReachOf(d);
	const float myMob = MobilityMult(con);
	float held = 0.f;
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int rd = gComDef[ci];
		if ((rd == d) || (Catalog::gBuildsList[rd].length() == 0) || (PlantReachOf(rd) < myReach))
			continue;
		if ((gComState[ci] != CS_FINISHED)
			&& ((gComTask[ci] is null) || (Requests::Workers(gComTask[ci]) == 0)))
			continue;
		const array<int>@ ps = Catalog::gBuildsList[rd];
		for (uint q = 0; q < ps.length(); ++q) {
			const int pd = ps[q];
			if (!Catalog::gAvailable[pd] || !Catalog::gMobile[pd] || !Catalog::gBuilder[pd] || (DefTier(pd) < DefTier(con)))
				continue;
			const float m = MobilityMult(pd);
			if (m > held)
				held = m;
		}
	}
	if ((held <= 0.f) || (myMob <= 0.f))
		return 1.f;
	return (myMob > held) ? ((myMob - held) / myMob) : 0.f;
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


// THE PLANT THAT MAKES MOBILE ANTI-NUKES. While land ones are owed and no plant of ours (standing or ordered) makes
// one, the cheapest plant that does is owed: others wait, a builder that can build it proposes it. Released after
// apex_an_plant_s owed with nothing started, until such a plant stands.
int gApSince = -1;
bool gApGave = false;
int gApLogAt = 0;
int gApTarget = 0;      // the def the clock runs for (plant, constructor or lab)
int gApAskAt = -1;      // last frame a builder able to build the owed plant asked
int gApConDef = 0;      // the constructor owed now (0 none)
int gApConN = 0;        // constructors ordered this episode
int gApNoneLogAt = 0;
int gApConAt = -1;      // frame of the last constructor order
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

// The owed plant def (0 = none). Kept for one frame while the ledger's rows and what we own are unchanged: a second
// builder's order in the same frame adds a row, so it still shows. Uncached it walked the whole ledger on every plant
// proposal and every factory slot, thousands of rows in a late 8v8.
int gApMemoAt = -1, gApMemoShape = -1, gApMemoOwn = -1, gApMemoVal = 0;
int AnPlantOwed()
{
	if ((gApMemoAt == ai.frame) && (gApMemoShape == gComShape) && (gApMemoOwn == gOwnStamp))
		return gApMemoVal;
	gApMemoVal = AnPlantOwedNow();
	gApMemoAt = ai.frame;
	gApMemoShape = gComShape;
	gApMemoOwn = gOwnStamp;
	return gApMemoVal;
}
int AnPlantOwedNow()
{
	if ((ai.GetTunable("apex_an_plant", TUNE_AN_PLANT) <= 0.f) || !MobAnOn() || EcoOnly() || EcoQuiet()
		|| (MobAnOwedLand() <= MobAnHave(false))) {
		gApSince = -1;   // nothing owed, so a later debt starts its own clock and hold
		gApGave = false;
		gApConDef = 0;   // the episode ends
		gApConN = 0;
		gApTarget = 0;
		return 0;
	}
	const array<int>@ apOwn = OwnedDefs();
	for (uint oi = 0; oi < apOwn.length(); ++oi) {
		const int apD = apOwn[oi];
		if ((gOwnCount[apD] > 0) && !Catalog::gMobile[apD] && (Catalog::gBuildsList[apD].length() > 0)
			&& AnPlantMakesC(apD)) {
			gApSince = -1;   // one stands: the clock and the give-up reset
			gApGave = false;
			gApConDef = 0;
			gApConN = 0;
			gApTarget = 0;
			return 0;
		}
	}
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int apC = gComDef[ci];
		if ((gComState[ci] != CS_FINISHED) && Catalog::ValidId(apC) && !Catalog::gMobile[apC]
			&& (Catalog::gBuildsList[apC].length() > 0) && AnPlantMakesC(apC)) {
			gApSince = -1;   // one is ordered
			gApConDef = 0;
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
				&& (Catalog::gBuildsList[apD].length() > 0) && AnPlantMakesC(apD)
				&& ((apBest == 0) || (Catalog::gCostM[apD] < Catalog::gCostM[apBest])))
				apBest = apD;
		}
	}
	// THE CHAIN. With no builder of ours able to build an anti-nuke plant, the constructor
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
	if (apTgt != gApTarget) {   // each step gets its own clock; the give-up holds for the episode
		gApTarget = apTgt;
		gApSince = -1;
		gApConN = 0;   // and its own constructor budget
	}
	if (gApGave)
		return 0;
	// the step's lab framed or ordered: under way, nothing else is held (the anti-nuke plant ordered releases the same
	// way above). It used to restart the clock instead, so a lab frame starved of metal or hands held every other
	// plant for as long as it stood
	if (apStep == "lab") {
		for (uint ci = 0; ci < ComLen(); ++ci) {
			if ((gComState[ci] != CS_FINISHED) && (gComDef[ci] == apTgt)) {
				if (gApSince < 0)
					gApSince = ai.frame;
				return 0;
			}
		}
	}
	if (gApSince < 0) {
		gApSince = ai.frame;
	} else if (ai.frame - gApSince > int(ai.GetTunable("apex_an_plant_s", TUNE_AN_PLANT_S)) * SECOND) {
		gApGave = true;   // owed too long with nothing started: other plants go ahead
		AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " gave-up " + Catalog::Def(apTgt).GetName()
			+ " step=" + apStep);
		return 0;
	}
	if (apStep == "con") {
		gApConDef = apTgt;
		return 0;   // nothing held while the constructor is made
	}
	// an owed plant that no builder able to build it has asked for in apex_an_ask_s gets a fresh constructor
	// that can (a new one asks at once; the able one may be busy for minutes)
	if (apChain && (apStep == "plant")) {
		const int apRef = (gApAskAt > gApSince) ? gApAskAt : gApSince;
		if (ai.frame - apRef > int(ai.GetTunable("apex_an_ask_s", TUNE_AN_ASK_S)) * SECOND)
			gApConDef = AnConFor(apTgt);
	}
	return apTgt;
}

// per def, cached: 1 yes, 2 no, 0 unknown.
array<int> gApMk;   // a plant that makes an available land mobile anti-nuke
array<int> gApCk;   // a mobile builder that builds such a plant

bool AnPlantMakesC(int d)
{
	if (!Catalog::ValidId(d))
		return false;
	if (gApMk.length() <= uint(d))
		gApMk.resize(Catalog::gDefCount + 1);
	if ((gApMk[d] == 0) || ((gApMk[d] >= 2) && (ai.frame - (gApMk[d] - 2) > 30 * SECOND)))
		gApMk[d] = AnPlantMakes(d) ? 1 : (ai.frame + 2);   // a "no" is the frame it was found, +2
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
		gApCk[c] = ai.frame + 2;   // a "no" is re-asked after 30 s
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

// the owed constructor for this lab's products (production.as), at most apex_an_con_max per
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
	gApConAt = ai.frame;   // two labs asking in one frame, or a decision not queued, do not spend both
	++gApConN;
	return Catalog::Def(gApConDef);
}

Want@ ProposePlant(CCircuitUnit@ unit)
{
	Want w;
	if ((gApTarget > 0) && (gApStep == "plant") && (Catalog::BuildsOf(int(unit.circuitDef.id)).find(gApTarget) >= 0))
		gApAskAt = ai.frame;   // asked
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
	// Test mode's army seats: another line is fed when the army's share of income is more than the standing and
	// coming lines can lathe, not at a fixed income per line (one basic lab turns 2-5 m/s into army; at 50 m/s a line
	// the second lab came at minute 8 with the bank full from minute 3).
	const bool overLine = (TtOnly() && !TeamTechIsSeat())
			? (gPnArmyNeed <= gPnArmyCapFull)
			: (Factory::gFactoryCount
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
	const int anOwed = AnPlantOwed();
	const bool anMine = (anOwed > 0) && (Catalog::BuildsOf(int(unit.circuitDef.id)).find(anOwed) >= 0);
	if (anMine)
		gApAskAt = ai.frame;
	if ((anOwed > 0) && (ai.frame >= gApLogAt)) {
		gApLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " def=" + Catalog::Def(anOwed).GetName() + " by="
			+ unit.circuitDef.GetName() + " can=" + (anMine ? 1 : 0) + " land=" + MobAnOwedLand() + "/"
			+ MobAnHave(false) + " step=" + gApStep + ((gApConDef > 0) ? (" con=" + Catalog::Def(gApConDef).GetName()) : ""));
	}
	const int uid = int(unit.circuitDef.id);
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
	if ((stream + pipeTerm + prodHalf <= 0.05f) && !evOn && !anMine) {   // an owed plant is priced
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
	const int firstLab = (Factory::gFactoryCount == 0) ? int(ai.GetTunable("apex_first_lab", TUNE_FIRST_LAB)) : 0;
	// THE FIRST LINE IS PRICED BY WHAT IT FIELDS: every ground lab shared one production half and only the hills
	// told them apart, so bots won every game (12-12, 48 games: no vehicle plant).
	// Against the mean of the lines on offer, so a typical line keeps the army half it had.
	float firstBest = 0.f;
	if (Factory::gFactoryCount == 0) {
		int nLines = 0;
		for (uint i = 0; i < builds.length(); ++i) {
			const int d = builds[i];
			if (Catalog::gAvailable[d] && !Catalog::gMobile[d] && (Catalog::gBuildsList[d].length() > 0)
				&& (PlantClass(d) == PC_LAND)) {
				const float v = BestLineUnitWorth(d);
				LogLineWorth(d);
				if (v > 0.f) {
					firstBest += v;
					++nLines;
				}
			}
		}
		if (nLines > 0)
			firstBest /= float(nLines);
	}

	bool wOwed = false;   // the winner is an owed plant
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
			continue;
		if (TtBarred(d))
			{ PlantSkipNote(unit, d, "onet2"); continue; }   // his 10-24: no air lab in a rush; "stop making factories and just build army from what you have"
		const bool evAir = evOn && (dClass == PC_AIR);
		if ((anOwed > 0) && ((d != anOwed) || !anMine))
			{ PlantSkipNote(unit, d, "an-first"); continue; }   // the owed anti-nuke plant first
		// Past the line count a plant we do not run is not priced, and a copy of one we run keeps only its pad's
		// production half: the spare-flow bound on it is the feed question the count stood in for.
		float cBp = 0.f;
		float cThr = evAir ? -1.f : CopyLineMps(d, cBp);
		// A NEW LINE OF A KIND WE RUN (vehicles beside bots) adds one pad like a copy does, fed by the same spare
		// metal, and is worth its units over ours: it beats another copy of the first lab only when they are better.
		// Better units also take over the army spend the standing line has now: that much metal a second, fielded
		// at the better worth, needs no spare metal at all.
		float padWorth = 1.f;
		float reRoute = 0.f;
		if (!evAir && (cThr < 0.f) && (dClass == PC_LAND) && (Factory::gFactoryCount > 0)
			&& (PlantReachOf(d) <= OwnedDomainReach(dClass))) {
			float kBp = 0.f;
			int kin = -1;
			const float kThr = KinPadMps(dClass, kBp, kin);
			const float own = (kin > 0) ? BestLineUnitWorth(kin) : 0.f;
			if ((kThr >= 0.f) && (own > 0.f) && UnlocksProduct(d)) {
				cThr = kThr;
				cBp = kBp;
				padWorth = BestLineUnitWorth(d) / own;
				if (padWorth > 1.f) {
					float armyPs = Eco::MInc() * Brain::TargetShare(Brain::ARMY);
					if (armyPs > kThr)
						armyPs = kThr;
					reRoute = armyPs * (padWorth - 1.f);
				}
			}
		}
		const bool padCopy = cThr >= 0.f;
		const bool overD = waterOnly && !evAir && !anMine && ((dClass != PC_WATER) || !navalEx);
		if (overD && !padCopy)
			{ PlantSkipNote(unit, d, "overline"); continue; }
		// A naval lead with no hand that can reach its water buys the plant
		// that makes one before any other land plant.
		if ((dClass == PC_LAND) && MapHasWater() && NavalLead()
			&& (OwnedWaterPlants() == 0) && !OwnWaterCon() && !PlantMakesWaterCon(d))
			{ PlantSkipNote(unit, d, "watercon"); continue; }
		// Hovers AND ships (his call 2026-09-28): once a yard stands, the next
		// land plant is the hover lab, whose cons build the land economy too.
		if (LandLocked() && (OwnedWaterPlants() > 0) && (OwnedCrosserPlants() == 0)
			&& (dClass == PC_LAND) && !CrosserLine(d))
			{ PlantSkipNote(unit, d, "hoverfirst"); continue; }
		// Cut off from the enemy, the first plant is one that crosses: a yard, a hover lab or an air plant, on price.
		if (LandLocked() && !AirOnlyOut() && (Factory::gFacUnits.length() == 0) && !AnyPlantInFlight()
			&& (dClass != PC_WATER) && (dClass != PC_AIR) && !CrosserLine(d))
			{ PlantSkipNote(unit, d, "cutoff"); continue; }
		// An air line for a player who is neither the air lead nor the eco
		// seat waits for his mandatory-air income, the same bar the air
		// mandate keeps: this market bought one at 30 income for half a
		// team because air cons reach the whole of a cliff map, and the
		// team fielded air where the enemy walked in with ground.
		// A 1v1's lone player is the air lead by default and waits the same (his
		// 2026-10-03: "we shouldn't be making an air lab early at all").
		if (!evAir && (dClass == PC_AIR) && !LandLocked() && (!Air::IsAirLead() || (Military::AllyCount() <= 1.f))
			&& !gEcoRole && !Military::EnemyAfloat() && !AirOnlyOut()
			&& (Eco::MInc()
				< ai.GetTunable("apex_air_mandatory_income", TUNE_AIR_MANDATORY_INCOME)))
			{ PlantSkipNote(unit, d, "airincome"); continue; }
		// ...and a FRONT seat of a team with a rear builds ground (apexearth
		// 2026-10-02: "they're the first to die to enemies and need strong
		// ground army and defense to survive").
		{
			AIFloat3 smh;
			if (!evAir && (dClass == PC_AIR) && !Air::IsAirLead() && !gEcoRole && !LandLocked()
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
			if (!NavalLead())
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
			// A YARD JUST SUNK IS NOT REBUILT INTO THE SAME FLEET (his
			// 2026-09-28: the south lake's yards died as they finished).
			// While the loss is fresh the next yard waits for a water gun
			// covering its shore; the water-defence want sites one there.
			if ((dClass == PC_WATER) && (ai.frame - gYardLostAt < 3 * MINUTE)
				&& !WaterGunCovers(site, 500.f)) {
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
		// A PLANT WITH NO HANDS IS PRICED ON ITS ARMY ALONE (its constructor half reads zero below). The gantry came only
		// through the super slot, where one winner per asker let an antinuke nothing built take it to minute 40 at
		// 800 m/s spilled (his 12-16 watch)
		const bool hands = bestMob > 0.f;
		if (hands)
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
		const float claimMul = hands ? ClaimRateMul(d, uid) : 1.f;
		const float conHalf = (dominated || overD) ? 0.f
				: ((pipeT + expTerm) * rateMul * claimMul * TeamTechMul(d, true) * (hands ? HandsExcess(d, bestCon) : 1.f));
		// the income the plan withholds from the constructors for the army, past what the lines can lathe, is metal a
		// new line draws: priced only on metal nobody asked for, a copy read nothing while the constructors asked for
		// twice the income and the one lab took its slice of it
		const float held = (TtOnly() && !TeamTechIsSeat() && (gPnArmyNeed > gPnArmyCapFull)) ? (gPnArmyNeed - gPnArmyCapFull) : 0.f;
		float cFeed = (cThr < spareFeed) ? cThr : spareFeed;
		if (cFeed > gapLeft)
			cFeed = gapLeft;
		if ((cFeed < held) && (held <= cThr))
			cFeed = held;
		else if (cFeed < cThr && held > cThr)
			cFeed = cThr;
		// A copy's pad and hands build only what free metal feeds them: the spare rate averages surpluses and reads
		// 34 m/s on a seat spending 165 m/s over its income with 374 banked.
		const float freeM = (FreeMetalFlow() < held) ? held : FreeMetalFlow();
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
				: (padCopy ? (cFeed * padWorth + reRoute) * pipe : prodHalf * ((firstBest > 0.f) ? (BestLineUnitWorth(d) / firstBest) : 1.f))
					* FoeTierPlantMul(d) * LineTerrainMul(d) * TeamLineMul(d) * RecordLineMul(d) * TeamFrontMul(d);
		if ((dClass == PC_WATER) && PlantMakesShips(d)) {
			const float owed = NavyOwedRate() * pipe;
			if (owed > prodOwn)
				prodOwn = owed;
		}
		// WHAT A LINE FIELDS IS WORTH WHAT REACHES THEM. A seat no walking line leaves priced its bot lab's army at
		// 0.88 and its air plant's at nothing once the constructors were covered: six of eight cut-off seats stood a
		// bot lab whose every unit was refused for reach, and no air plant by minute 12 (Kings Assault 8v8, 12-30)
		if (LandLocked()) {
			if (evAir) {
				const float asLine = prodHalf * ((firstBest > 0.f) ? (BestLineUnitWorth(d) / firstBest) : 1.f) * FoeTierPlantMul(d);
				if (asLine > prodOwn)
					prodOwn = asLine;
			} else if (!LineReaches(d)) {
				prodOwn = 0.f;
			}
		}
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
		// the OWED anti-nuke plant is not dropped as worthless: other
		// plants are held for it, so a near-zero value left nothing proposed at all
		const bool owedD = anMine && (d == anOwed);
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
					+ NnF(rateMul, 2) + " claim=" + NnF(claimMul, 2) + ") prod=" + NnF(prodOwn, 3) + " (half=" + NnF(prodHalf, 3) + " foe=" + NnF(FoeTierPlantMul(d), 2)
				+ " terr=" + NnF(LineTerrainMul(d), 2) + " team=" + NnF(TeamLineMul(d), 2) + " rec=" + NnF(RecordLineMul(d), 2)
				+ " air=" + (evAir ? 1 : 0) + ") front=" + NnF(TeamFrontMul(d), 2) + " gain=" + NnF(gain, 3)
				+ " aGap=" + int(aGap) + " lifeM=" + NnF(PlantLifeMInc(), 1));
		}
		if (gain <= 0.05f) {
			if ((dClass == PC_LAND) && (ai.frame >= gNextPlantZeroLog)) {
				gNextPlantZeroLog = ai.frame + 20 * SECOND;
				AiLog(Factory::T() + "apex: plant-zero t=" + ai.teamId + " " + Catalog::Def(d).GetName()
					+ " con=" + NnF(conHalf, 3) + " pipeT=" + NnF(pipeT, 3) + " exp=" + NnF(expTerm, 3)
					+ " dom=" + (dominated ? 1 : 0) + " overD=" + (overD ? 1 : 0) + " hands=" + (hands ? 1 : 0)
					+ " prod=" + NnF(prodOwn, 3) + " copy=" + (padCopy ? 1 : 0) + " cThr=" + NnF(cThr, 2)
					+ " cFeed=" + NnF(cFeed, 2) + " spare=" + NnF(spareFeed, 2) + " gapLeft=" + NnF(gapLeft, 2)
					+ " free=" + NnF(freeM, 2) + " padW=" + NnF(padWorth, 2) + " pipe=" + NnF(pipe, 2)
					+ " prodHalf=" + NnF(prodHalf, 2) + " aGap=" + int(aGap) + " bank=" + int(Eco::MCur())
					+ " inc=" + NnF(Eco::MInc(), 1) + " pull=" + NnF(Eco::MPull(), 1) + " fac=" + Factory::gFactoryCount);
			}
			PlantSkipNote(unit, d, "s2060");
			continue;
		}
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
		for (uint ci = 0; ci < ComLen(); ++ci) {
			const int rd = gComDef[ci];
			if (Catalog::gBuildsList[rd].length() == 0)
				continue;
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
		const float evCaution = (evAir && !LandLocked()) ? Air::EvSeatCaution() : 1.f;
		// The pad copy's production half is already the one new line's own addition, so the copies do not share it.
		const float prodDup = prodOwn * evCaution * ((evAir && !isCopy) ? 1.f : dupSubst);
		// In the opening the constructor half is held with it: an air plant's hands are metal the ground army has not had.
		const float conHeld = conSub * ((evAir && !LandLocked()) ? Air::EvOpeningCaution() : 1.f);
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
				+ " dupGain=" + formatFloat(dupGain, "", 0, 2) + " worth=" + formatFloat(padWorth, "", 0, 2) + " reroute=" + formatFloat(reRoute, "", 0, 2)
				+ " thr=" + formatFloat(cThr, "", 0, 2) + " bp=" + int(cBp)
				+ " spare=" + formatFloat(spareFeed, "", 0, 1) + " gapLeft=" + formatFloat(gapLeft, "", 0, 1)
				+ " feed=" + formatFloat(padCopy ? cFeed : -1.f, "", 0, 2) + " over=" + (overD ? 1 : 0));
		}
		{
			const float ceilX = BestExtract();
			if (ceilX > 0.f)
				dupGain *= 1.f + myReach / ceilX;
		}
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
		if (evAir && !airUpgrade && !LandLocked() && (Air::EvOpeningCaution() < 1.f))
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
		float plantG = dupGain * (hands ? bestMob : 1.f) * PipeLatencyMult(d, Catalog::gBuildPower[uid]) * StandoutPlantPull(d);
		if (owedD) {   // the owed plant's floor reaches its value too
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
		// the ground line discounts an air army, not the walks a transport saves the ground's own hands
		const float gmA = LandLocked() ? 1.f : AirLineGroundMul(d);
		ValueOf(d, (plantG * gmA + liftG * (LiftHandsOn() ? 1.f : gmA)) * BreachPlantMul(d, Catalog::gBuildPower[uid])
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
				+ "=" + formatFloat(c.value * 1000.f, "", 0, 2) + "(g" + formatFloat(c.gain, "", 0, 2) + ",m" + int(c.mCost) + ",t" + int(c.tCost) + ",pg" + formatFloat(plantG, "", 0, 2) + ",pull" + formatFloat(StandoutPlantPull(d), "", 0, 2) + ",alg" + formatFloat(AirLineGroundMul(d), "", 0, 2) + ",br" + formatFloat(BreachPlantMul(d, Catalog::gBuildPower[uid]), "", 0, 2) + ",so" + formatFloat(Builder::PlantSiteOdds(d), "", 0, 2) + ",walkS" + int(c.walkSec) + ",bS" + int(c.buildSec) + ",wkC" + int(gPrLastWalkC) + ",bdC" + int(gPrLastBuildC) + ",dS" + int(gPrLastDispS) + ",dH" + int(gPrLastDispH) + ",late" + int(gPrLastLateC) + ")"
				+ "(con" + formatFloat(conHalf, "", 0, 2)
				+ ",prod" + formatFloat(prodOwn, "", 0, 2)
				+ ",reach" + formatFloat(gPlantReach[d], "", 0, 2)
				+ ",worth" + formatFloat((firstBest > 0.f) ? (BestLineUnitWorth(d) / firstBest) : 1.f, "", 0, 2)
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
			c.value = 0.01f;   // the owed plant is the only candidate left; it is proposed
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
		if ((h > 1.f) && !wOwed && (w.gain * h < w.mCost + w.tCost)) {   // an owed plant is not cut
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
