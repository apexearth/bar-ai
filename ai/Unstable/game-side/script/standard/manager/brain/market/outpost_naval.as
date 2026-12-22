namespace Market {

// apex-patch (local) 222 (spec docs/superpowers/specs/2026-12-21-apex-outpost-naval-design.md): NAVAL OUTPOSTS.
// "Depending on the terrain, so outposts on water grow with naval bases" (user, 216 design). An outpost that sits by water connected to the
// enemy gets one shipyard of its own, and from it the usual per-yard naval machinery (sea constructors, the yard's nano and turret ring,
// floating defence) runs unchanged.
//   D1 a slot is naval (wet=1) when the map has real water, it is not the Isthmus seat map, the faction has a yard and a hull, and a yard site
//      lies within apex_outpost_wet_r of the centre that a foe hull can sail to and nothing blocks. Own per-slot search and cache, redone every 30 s
//      (at most 9 engine searches); the shared home caches (gWetPlantSite, gWetSiteFor) are never read or written here.
//   D2 a naval slot wants one yard, at most one ever standing or ordered in its area, only when the bot already owns a water plant outside every
//      outpost, the slot's metal income is at least apex_outpost_wet_inc, and no yard was lost in the last 3 min. Not counted in the plant cap.
//   D3 hands that pass YardRefuse build it (else why=reach).
//   D4 the fleet's defend place and SeaGrowWant's anchor leave yards inside an outpost's area unless no other yard stands.
// Switch: apex_outpost_naval (0 = 221 as installed; apex_outpost_grow 0 or apex_outpost 0 turn it off too).
//
// ACCEPTED: a yard lost anywhere holds every new yard (home's and outposts') for 3 min.
// ACCEPTED: an outpost that ends leaves its yard standing; it is home's like any yard.
// ACCEPTED: two outposts by the sea may each get one yard (OPO_SLOTS and the income gate bound it).
// ACCEPTED: the cached site is searched with the cheapest yard (NavShipyardDef); a bigger yard is placed by one more search around it (OnvPlaceAt).

const int ONV_TICK_S = 30;     // a slot's wet site is searched at most this often
const int ONV_LOG_S = 60;      // a skip line per outpost at most this often
const int ONV_PROBES = 8;      // probes round the centre when the first search finds nothing usable

int gOnvOnV = -1;
bool OnvOn()
{
	if (gOnvOnV < 0)
		gOnvOnV = (OgrOn() && (ai.GetTunable("apex_outpost_naval", TUNE_OUTPOST_NAVAL) > 0.f)) ? 1 : 0;
	return gOnvOnV > 0;
}

float OnvR()
{
	const float onvR = ai.GetTunable("apex_outpost_wet_r", TUNE_OUTPOST_WET_R);
	return (onvR < 200.f) ? 200.f : onvR;
}

// Per-slot state, sized on first use (OPO_SLOTS is declared by outpost.as, which is included first).
array<int> gOnvWet;        // 1 = a usable wet site is cached
array<float> gOnvX;
array<float> gOnvZ;
array<int> gOnvFor;        // the outpost id the cache belongs to (-1 none)
array<int> gOnvNext;       // no new search before this frame
array<string> gOnvWhy;     // the last logged reason
array<int> gOnvSkipAt;     // next skip line
array<int> gOnvT2;         // 1 = a crew hand can build an advanced yard
array<int> gOnvGateAt;
array<string> gOnvGateWhy;

void OnvSize()
{
	if (gOnvWet.length() > 0)
		return;
	const uint onvN = uint(OPO_SLOTS);
	gOnvWet.resize(onvN);
	gOnvX.resize(onvN);
	gOnvZ.resize(onvN);
	gOnvFor.resize(onvN);
	gOnvNext.resize(onvN);
	gOnvWhy.resize(onvN);
	gOnvSkipAt.resize(onvN);
	gOnvT2.resize(onvN);
	gOnvGateAt.resize(onvN);
	gOnvGateWhy.resize(onvN);
	for (uint onvI = 0; onvI < onvN; ++onvI) {
		gOnvWet[onvI] = 0;
		gOnvX[onvI] = -1.f;
		gOnvZ[onvI] = -1.f;
		gOnvFor[onvI] = -1;
		gOnvNext[onvI] = 0;
		gOnvWhy[onvI] = "";
		gOnvSkipAt[onvI] = 0;
		gOnvT2[onvI] = 0;
		gOnvGateAt[onvI] = -999999;
		gOnvGateWhy[onvI] = "";
	}
}

// True when outpost slot s is live and its cached wet site is usable.
bool OnvAsk(int s)
{
	if (!OnvOn() || (s < 0) || (s >= OPO_SLOTS) || !gOpoLive[s])
		return false;
	OnvSize();
	return (gOnvWet[uint(s)] == 1) && (gOnvFor[uint(s)] == gOpoId[s]);
}

AIFloat3 OnvSite(int s)
{
	if (!OnvAsk(s))
		return AIFloat3(-1.f, 0.f, -1.f);
	return AIFloat3(gOnvX[uint(s)], 0.f, gOnvZ[uint(s)]);
}

// True when p lies inside a live outpost's area (D4: such a yard is not the seat's defend place or grow anchor).
bool OnvInOutpost(const AIFloat3& in p)
{
	return OnvOn() && (OspSlotAt(p) >= 0);
}

void OnvSkipLog(int s, const string &in why)
{
	if ((s < 0) || (s >= OPO_SLOTS))
		return;
	OnvSize();
	if (ai.frame < gOnvSkipAt[uint(s)])
		return;
	gOnvSkipAt[uint(s)] = ai.frame + ONV_LOG_S * SECOND;
	AiLog(Factory::T() + "apex: outpost-naval t=" + ai.teamId + " id=" + gOpoId[s] + " wet=1 why=" + why
		+ " at=" + int(gOnvX[uint(s)]) + "," + int(gOnvZ[uint(s)]));
}

//------------------------------------------------------------------------------
// D1 the slot's wet site
//------------------------------------------------------------------------------
// 0 usable, 1 no site, 2 too far from the centre, 3 a lake no foe hull reaches, 4 blocked
int OnvJudge(const AIFloat3& in onvQ, const AIFloat3& in onvCt, float onvRad, int onvDef)
{
	if (!OnMap(onvQ))
		return 1;
	if (onvQ.distance2D(onvCt) > onvRad)
		return 2;
	if (!FoeSailsTo(onvQ))
		return 3;
	if (NearBlockedFor(onvQ, onvDef))
		return 4;
	return 0;
}

string OnvCodeName(int code)
{
	if (code == 2)
		return "far";
	if (code == 3)
		return "lake";
	if (code == 4)
		return "blocked";
	return "site";
}

// The usable yard site nearest the centre (one search at the centre, then up to 8 probes at half the radius), or (-1,0,-1); code as OnvJudge.
AIFloat3 OnvSearch(int s, int sd, int &out code)
{
	const AIFloat3 onvNone(-1.f, 0.f, -1.f);
	code = 1;
	CCircuitDef@ onvDef = Catalog::Def(sd);
	if (onvDef is null)
		return onvNone;
	const AIFloat3 onvC = OpoPos(s);
	const float onvR = OnvR();
	const AIFloat3 onvW = ai.FindBuildSiteNear(onvDef, onvC, onvR);
	int onvJ = OnvJudge(onvW, onvC, onvR, sd);
	if (onvJ == 0) {
		code = 0;
		return onvW;
	}
	int onvBad = onvJ;
	AIFloat3 onvBest = onvNone;
	float onvBd = 0.f;
	for (int onvK = 0; onvK < ONV_PROBES; ++onvK) {
		const float onvA = float(onvK) * 0.7853982f;
		const AIFloat3 onvP(onvC.x + cos(onvA) * onvR * 0.5f, 0.f, onvC.z + sin(onvA) * onvR * 0.5f);
		if (!OnMap(onvP))
			continue;
		const AIFloat3 onvQ = ai.FindBuildSiteNear(onvDef, onvP, onvR * 0.5f);
		onvJ = OnvJudge(onvQ, onvC, onvR, sd);
		if (onvJ != 0) {
			if (onvJ > onvBad)
				onvBad = onvJ;
			continue;
		}
		const float onvD = onvQ.distance2D(onvC);
		if (!OnMap(onvBest) || (onvD < onvBd)) {
			onvBest = onvQ;
			onvBd = onvD;
		}
	}
	code = OnMap(onvBest) ? 0 : onvBad;
	return onvBest;
}

// Whether any crew hand of slot s can build an advanced yard (read at the slot's tick).
void OnvT2Refresh(int s)
{
	gOnvT2[uint(s)] = 0;
	for (uint onvW = 0; onvW < gWorkers.length(); ++onvW) {
		CCircuitUnit@ onvU = gWorkers[onvW];
		if ((onvU is null) || (onvU.circuitDef is null) || (OpoSlotOf(onvU) != s))
			continue;
		const array<int>@ onvB = Catalog::BuildsOf(int(onvU.circuitDef.id));
		for (uint onvI = 0; onvI < onvB.length(); ++onvI) {
			const int onvD = onvB[onvI];
			if (Catalog::gAvailable[onvD] && Catalog::gFloater[onvD] && IsWetYardDef(Catalog::Def(onvD)) && (PlantTier(onvD) >= 2)) {
				gOnvT2[uint(s)] = 1;
				return;
			}
		}
	}
}

void OnvTickSlot(int s)
{
	OnvSize();
	const uint onvS = uint(s);
	if (!gOpoLive[s]) {
		gOnvWet[onvS] = 0;
		gOnvFor[onvS] = -1;
		return;
	}
	if (gOnvFor[onvS] != gOpoId[s]) {   // a new outpost in the slot: nothing of the old one carries over
		gOnvFor[onvS] = gOpoId[s];
		gOnvNext[onvS] = 0;
		gOnvWet[onvS] = 0;
		gOnvWhy[onvS] = "";
		gOnvX[onvS] = -1.f;
		gOnvZ[onvS] = -1.f;
		gOnvGateAt[onvS] = -999999;
	}
	if (ai.frame < gOnvNext[onvS])
		return;
	gOnvNext[onvS] = ai.frame + ONV_TICK_S * SECOND;
	string onvWhy = "";
	int onvWet = 0;
	AIFloat3 onvAt(-1.f, 0.f, -1.f);
	if (!MapHasWater()) {
		onvWhy = "nowater";
	} else if ((IsRow() >= 0) && !gOpoIsle[s]) {   // apex-patch (local) 227: an island outpost gets the yard
		onvWhy = "isthmus";   // Supreme Isthmus keeps its own hand-tuned sea seats and island outposts (123, 126, 134, 163, 193)
	} else {
		const int onvSd = NavShipyardDef();
		if (onvSd <= 0) {
			onvWhy = "noyard";
		} else if (NavHullDef() <= 0) {
			onvWhy = "nohull";   // no hull to judge a lake by: no yard (never "true by default")
		} else {
			int onvCode = 1;
			onvAt = OnvSearch(s, onvSd, onvCode);
			if (onvCode == 0)
				onvWet = 1;
			else
				onvWhy = OnvCodeName(onvCode);
		}
	}
	OnvT2Refresh(s);
	const AIFloat3 onvOld(gOnvX[onvS], 0.f, gOnvZ[onvS]);
	const bool onvChanged = (gOnvWet[onvS] != onvWet) || (gOnvWhy[onvS] != onvWhy)
		|| ((onvWet == 1) && (!OnMap(onvOld) || (onvOld.distance2D(onvAt) > 150.f)));
	gOnvWet[onvS] = onvWet;
	gOnvWhy[onvS] = onvWhy;
	gOnvX[onvS] = onvAt.x;
	gOnvZ[onvS] = onvAt.z;
	gOnvGateAt[onvS] = -999999;
	if (onvChanged) {
		AIFloat3 onvShow = OpoPos(s);
		string onvShowWhy = onvWhy;
		if (onvWet == 1) {
			onvShow = onvAt;
			onvShowWhy = "ok";
		}
		AiLog(Factory::T() + "apex: outpost-naval t=" + ai.teamId + " id=" + gOpoId[s] + " wet=" + onvWet
			+ " why=" + onvShowWhy + " at=" + int(onvShow.x) + "," + int(onvShow.z));
	}
}

// OpoUpdate's tick (30 s), after founding: every live outpost's wet state.
void OnvTick()
{
	if (!OnvOn() || (gOpoAny <= 0))
		return;
	for (int onvS = 0; onvS < OPO_SLOTS; ++onvS)
		OnvTickSlot(onvS);
}

//------------------------------------------------------------------------------
// D2 the gate: may this outpost want a yard now
//------------------------------------------------------------------------------
// Water plants (finished or ordered) in outpost s's area: ledger rows, and live yard orders not yet in the ledger.
int OnvYardsAt(int s)
{
	OgrScan(false);
	int onvN = 0;
	for (uint onvK = 0; onvK < gOgrDefs.length(); ++onvK) {
		if ((gOgrSlot[onvK] == s) && IsWetYardDef(Catalog::Def(gOgrDefs[onvK])))   // apex-patch (local) 222 review: a yard, not any water plant (a seaplane platform is no second yard)
			++onvN;
	}
	if (onvN > 0)
		return onvN;
	const AIFloat3 onvC = OpoPos(s);
	for (uint onvI = 0; onvI < Requests::gLive.length(); ++onvI) {
		IUnitTask@ onvT = Requests::gLive[onvI];
		if ((onvT is null) || onvT.IsDead() || (onvT.buildDef is null) || !IsWetYardDef(onvT.buildDef))
			continue;
		const AIFloat3 onvP = onvT.GetBuildPos();
		if (OnMap(onvP) && (onvP.distance2D(onvC) <= gOpoR[s]))   // apex-patch (local) 229
			++onvN;
	}
	return onvN;
}

// Water plants of ours outside every live outpost's area (home went naval through Apex's own rules).
int OnvHomeYards()
{
	int onvN = 0;
	for (uint onvI = 0; onvI < Factory::gFacUnits.length(); ++onvI) {
		CCircuitUnit@ onvU = Factory::gFacUnits[onvI];
		if ((onvU is null) || (onvU.circuitDef is null))
			continue;
		if (!IsWetYardDef(Catalog::Def(int(onvU.circuitDef.id))) || OnvInOutpost(onvU.GetPos(ai.frame)))
			continue;
		++onvN;
	}
	return onvN;
}

// The reason outpost s may not want a yard now, or "" when it may. Held 1 s.
string OnvGate(int s)
{
	OnvSize();
	const uint onvS = uint(s);
	if (ai.frame - gOnvGateAt[onvS] < SECOND)
		return gOnvGateWhy[onvS];
	gOnvGateAt[onvS] = ai.frame;
	string onvWhy = "";
	if (OnvHomeYards() <= 0)
		onvWhy = "nohome";   // the bot stays dry as Apex's own naval election chose
	else if (gOpoInc[s] < ai.GetTunable("apex_outpost_wet_inc", TUNE_OUTPOST_WET_INC))
		onvWhy = "inc";
	else if (ai.frame - gYardLostAt < 3 * MINUTE)
		onvWhy = "hold";
	else if (OnvYardsAt(s) > 0)
		onvWhy = "has-one";
	gOnvGateWhy[onvS] = onvWhy;
	return onvWhy;
}

// apex-patch (local) 222 review: the yard order was just placed: the cached gate must not let a second hand in within its 1 s
void OnvGateReset(int s)
{
	OnvSize();
	if ((s >= 0) && (s < OPO_SLOTS))
		gOnvGateAt[uint(s)] = -999999;
}

// True when naval outpost s may take a yard proposal now (logs the income and hold refusals, 60 s per outpost).
bool OnvWants(int s)
{
	if (!OnvAsk(s))
		return false;
	const string onvWhy = OnvGate(s);
	if (onvWhy == "")
		return true;
	if ((onvWhy == "inc") || (onvWhy == "hold") || (onvWhy == "nohome"))   // apex-patch (local) 222 test: nohome logged too
		OnvSkipLog(s, onvWhy);
	return false;
}

// OgrPlantOk's door for a water plant: true only for the one yard a naval outpost may have, of the tier the outpost holds.
bool OnvYardOk(int s, int d)
{
	if (!OnvOn() || !Catalog::ValidId(d) || !Catalog::gFloater[d] || !IsWetYardDef(Catalog::Def(d)))
		return false;
	if (!OnvAsk(s))
		return false;
	// apex-patch (local) 222 review: the yard the executor just failed to place (OgrExecute's 10 s hold) is not proposed again meanwhile: the owed-plant floor must not starve the hand's other plants
	if ((ai.frame < gOgrNoAt[uint(s)]) && (gOgrNoDef[uint(s)] == d))
		return false;
	const int onvTier = PlantTier(d);
	if (gOpoTech[s] >= 2) {
		if ((onvTier <= 1) && (gOnvT2[uint(s)] > 0))
			return false;   // an advanced yard when a crew hand can build one, else the basic one
	} else if (onvTier >= 2) {
		return false;
	}
	return OnvWants(s);
}

//------------------------------------------------------------------------------
// D2/D3 where it stands
//------------------------------------------------------------------------------
// The site for yard def at naval outpost s: the cached site, or for a bigger yard one more search round it. (-1,0,-1) when none.
AIFloat3 OnvPlaceAt(CCircuitDef@ def, int s)
{
	const AIFloat3 onvNone(-1.f, 0.f, -1.f);
	const AIFloat3 onvAt = OnvSite(s);
	if ((def is null) || !OnMap(onvAt))
		return onvNone;
	if (int(def.id) == NavShipyardDef())
		return onvAt;
	const AIFloat3 onvT = ai.FindBuildSiteNear(def, onvAt, 200.f);
	if (!OnMap(onvT) || (onvT.distance2D(OpoPos(s)) > OnvR() + 300.f) || NearBlockedFor(onvT, int(def.id)))
		return onvNone;
	return onvT;
}

//------------------------------------------------------------------------------
// D4 the seat-wide picks leave outpost yards alone
//------------------------------------------------------------------------------
// SbYardOf (seabuild.as) leaving out yards inside an outpost's area, unless no other yard stands.
CCircuitUnit@ OnvYardNear(const AIFloat3& in p)
{
	if (!OnvOn())
		return SbYardOf(p);
	CCircuitUnit@ onvBest = null;
	float onvBd = 0.f;
	for (uint onvI = 0; onvI < Factory::gFacUnits.length(); ++onvI) {
		CCircuitUnit@ onvF = Factory::gFacUnits[onvI];
		if ((onvF is null) || (onvF.circuitDef is null))
			continue;
		const int onvFd = int(onvF.circuitDef.id);
		if ((PlantClass(onvFd) != PC_WATER) || !PlantMakesShips(onvFd))
			continue;
		const AIFloat3 onvFp = onvF.GetPos(ai.frame);
		if (OnvInOutpost(onvFp))
			continue;
		const float onvDd = onvFp.distance2D(p);
		if ((onvBest is null) || (onvDd < onvBd)) {
			@onvBest = onvF;
			onvBd = onvDd;
		}
	}
	if (onvBest is null)
		return SbYardOf(p);
	return onvBest;
}

}  // namespace Market
