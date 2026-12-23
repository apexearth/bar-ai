namespace Market {
// apex-patch (local) 228: SUPREME ISTHMUS PLATEAUS CLAIMED BY AIR CONSTRUCTORS (spec docs/superpowers/specs/2026-12-22-apex-isthmus-plateau-claim-design.md).
//
// 227 lets the two cut-off plateaus found outposts at 2 extractors, but PickSpot scores a spot as income / (walk + 1) and a plateau 5,700-7,300
// from every home always loses to a nearer spot, so no seat ever built there (30-min headless 8v8). One seat of our team owns each plateau, and
// claims it by force with an air constructor (ordered from its air plant when it has none).
//
//   D1 table      per plateau: two extractor spots and one anti-air point; active only while IsleMap() and apex_isth_plateau > 0.
//   D2 owner      every 30 s (the outpost tick) each seat publishes plair (an air plant or air constructor owned or pending) and a stamp; the owner of a
//                 plateau is the seat with fresh plair = 1 whose home is nearest its centre (ties: lower team id). Every seat computes it alike.
//   D3 con        the owner of a plateau with an open item and no air constructor (standing or pending): its air plant makes the cheapest one that
//                 can fly and build an extractor, one at a time, ahead of its price ranking (production.as).
//   D4 claim      the owner's air constructor nearest the plateau gets the current item at ranked[0] (decide.as, why "isthplat"): the two extractors
//                 (the spot nearer the unit first), then the anti-air once both stand.
//   D5 tries      per item 3 tries 20 s apart, then 120 s rest; an item is skipped while the unit's threat reading there is over apex_aircon_safe_thr
//                 or someone else's extractor or an enemy stands on the spot.
// With apex_isth_plateau 0 (or 227 off, or another map) nothing here runs: no publishing, no order, no want.
//
// ACCEPTED: for up to one 30 s tick after a change two seats may each think they own a plateau; at worst two air constructors fly once.
// ACCEPTED: an air constructor in an outpost crew has its wants refused outside the outpost's area (outpost_grow.as OgrRoute); the plateau's own
// outpost, once founded, is where it works.
// apex-patch (local) 230: FIX OF 228 (spec section "Fix: patch 230"), under the same switch apex_isth_plateau (no new tunable).
//   D2' owner sticks with the holder: each tick every seat also publishes plhW / plhE, how many of its own extractors stand on each plateau (same
//       stamp as plair). The owner is first the fresh-stamp seat of our team holding the most there (ties: lower id), air or not; only when nobody
//       holds one does D2's nearest-with-air rule apply.
//   D4' anti-air after the first extractor: items run nearer spot, anti-air (open once one of OUR extractors stands there), other spot.
//   Ally-held spots are skipped with no tries spent and logged why=ally; enemy-held spots keep why=taken.
// ACCEPTED: the anti-air opens once ONE extractor of the plateau is ours standing (230; 228 waited for both); a holder without an air constructor cannot
// work its anti-air until its air plant makes one (D3).

const int IPL_N = 2;                // plateaus
const uint IPL_W = 8;               // table row: centre x, z, spot a x, z, spot b x, z, anti-air x, z
const int IPL_FRESH_S = 60;         // a seat's published plair older than this is ignored
const int IPL_TRY_GAP_S = 20;       // between two tries at one item
const int IPL_TRIES = 3;            // tries before the rest
const int IPL_REST_S = 120;         // the rest after the tries
const int IPL_REFRESH_S = 3;        // the item states are recounted this often
const int IPL_NEAR_S = 5;           // the nearest air constructor is picked this often
const int IPL_CON_GAP_S = 30;       // between two air constructor orders
const int IPL_LOG_S = 60;           // skip line clock per plateau
const float IPL_ITEM_R = 48.f;      // an item is done while one of ours of its kind stands, or is ordered, this near its point
const string IPL_AIR = "plair";     // team value: 1 when this seat owns an air plant or an air constructor
const string IPL_STAMP = "plairt";  // team value: the frame it was published
const string IPL_HOLD_W = "plhW";   // apex-patch (local) 230: team value: how many of this seat's extractors stand on the west plateau
const string IPL_HOLD_E = "plhE";   // apex-patch (local) 230: ...and on the east plateau

array<float> gIplTab = {   // 228: centre x, z, spot a x, z, spot b x, z, anti-air point x, z (anti-air points: flat ground, supreme_green.smf)
	356.f, 1601.f, 177.f, 1544.f, 536.f, 1658.f, 372.f, 1761.f,
	11931.f, 10686.f, 11752.f, 10629.f, 12110.f, 10743.f, 11931.f, 10798.f };
array<int> gIplOwner(IPL_N, -1);       // the owning team of each plateau, -1 none
array<int> gIplOwnerSaid(IPL_N, -2);   // the owner last logged
array<int> gIplHold(IPL_N, 0);         // apex-patch (local) 230: how many of OUR extractors stand on each plateau (0-2), set by the tick
array<int> gIplSt(6, 0);               // item state, plateau * 3 + item: 0 open, 1 ordered, 2 stands, 3 held by someone else
array<int> gIplTries(6, 0);
array<int> gIplTryAt(6, -999999);
array<int> gIplRestTo(6, -1);
array<int> gIplSid(4, -2);             // the gAllSpots index of each extractor spot: -2 not looked up, -1 none
array<int> gIplNearId(IPL_N, -1);      // the owner's air constructor nearest each plateau: its unit id, never a handle
array<int> gIplNearAt(IPL_N, -999999);
array<int> gIplSkipAt(IPL_N, 0);
bool gIplSelfAir = false;
bool gIplOwnsAny = false;              // this seat owns some plateau (set by the tick)
bool gIplAnyOpen = false;              // ...and an item of it is owed (set by the refresh)
int gIplRefAt = -999999;
int gIplConAt = -999999;
Want@ gIplLast = null;                 // the last plateau want made: decide.as keeps it, ExecuteWant places an anti-air exactly
array<int> gIplConDefs;                // the air constructor defs: they fly, build, and place an extractor
bool gIplConBuilt = false;

bool IplOn()
{
	return IsleMap() && (ai.GetTunable("apex_isth_plateau", TUNE_ISTH_PLATEAU) > 0.f);
}

CCircuitDef@ IplAaDef()
{
	return SideDef3("armrl", "corrl", "legrl");
}

// plateau p, offset 0 centre, 2 + 2 * item the item's point (item 0 and 1 the extractor spots, 2 the anti-air).
AIFloat3 IplPos(int iqP, int iqOff)
{
	const uint iqAt = uint(iqP) * IPL_W + uint(iqOff);
	AIFloat3 iqA(gIplTab[iqAt], 0.f, gIplTab[iqAt + 1]);
	iqA.y = ai.GetElevationAt(iqA);
	return iqA;
}

AIFloat3 IplItemPos(int iqP, int iqK)
{
	return IplPos(iqP, 2 + 2 * iqK);
}

// The air constructors, found once: mobile flying builders that are not the commander, not rezzers, and can place an extractor.
const array<int>@ IplConDefs()
{
	if (!gIplConBuilt) {
		gIplConBuilt = true;
		for (int iqD = 1; iqD <= Catalog::gDefCount; ++iqD) {
			if (!Catalog::ValidId(iqD) || !Catalog::gFlyer[iqD] || !Catalog::gMobile[iqD] || !Catalog::gBuilder[iqD]
				|| Catalog::gRezzer[iqD] || (Catalog::gCostM[iqD] <= 1.f) || Catalog::Def(iqD).IsRoleAny(Unit::Role::COMM.mask))
				continue;
			const array<int>@ iqB = Catalog::BuildsOf(iqD);
			bool iqMex = false;
			for (uint iqI = 0; (iqI < iqB.length()) && !iqMex; ++iqI)
				iqMex = (Catalog::gExtractsM[iqB[iqI]] > 0.f) && !Catalog::gMobile[iqB[iqI]] && !Catalog::gNeedWater[iqB[iqI]];   // review 228: a seaplane constructor's extractor is an underwater one
			if (iqMex)
				gIplConDefs.insertLast(iqD);
		}
	}
	return gIplConDefs;
}

bool IplIsCon(int iqD)
{
	return IplConDefs().find(iqD) >= 0;
}

// Our air constructors standing or ordered from a plant and not yet seen.
int IplConCount()
{
	const array<int>@ iqDs = IplConDefs();
	int iqN = 0;
	for (uint iqI = 0; iqI < iqDs.length(); ++iqI) {
		const int iqD = iqDs[iqI];
		iqN += ((iqD < int(gOwnCount.length())) ? gOwnCount[iqD] : 0) + Brain::PendAnyOf(iqD);
	}
	return iqN;
}

// This seat owns an air plant or an air constructor, standing or (the constructor) ordered.
bool IplHaveAir()
{
	const array<int>@ iqOwn = OwnedDefs();
	for (uint iqI = 0; iqI < iqOwn.length(); ++iqI) {
		const int iqD = iqOwn[iqI];
		if ((gOwnCount[iqD] > 0) && (AirPlant(iqD) || IplIsCon(iqD)))
			return true;
	}
	return IplConCount() > 0;
}

// D2: publish plair and its stamp, then the owner of each plateau from the values of every seat of our team (our own read locally).
void IplTick()
{
	if (!IplOn() || !Builder::gHomeSet)
		return;
	gIplSelfAir = IplHaveAir();
	ai.PublishTeamValue(IPL_AIR, gIplSelfAir ? 1.f : 0.f);
	ai.PublishTeamValue(IPL_STAMP, float(ai.frame));
	// apex-patch (local) 230: our own extractors standing on each plateau (the same "stands" as IplRefresh), published under the same stamp.
	for (int iqH = 0; iqH < IPL_N; ++iqH) {
		gIplHold[iqH] = (IplMexStands(IplItemPos(iqH, 0)) ? 1 : 0) + (IplMexStands(IplItemPos(iqH, 1)) ? 1 : 0);
		string iqHKey = IPL_HOLD_W;   // an if/else, not a ternary of two const strings
		if (iqH != 0)
			iqHKey = IPL_HOLD_E;
		ai.PublishTeamValue(iqHKey, float(gIplHold[iqH]));
	}
	array<Id>@ iqTeams = ai.GetTeamIds();
	gIplOwnsAny = false;
	for (int iqP = 0; iqP < IPL_N; ++iqP) {
		const AIFloat3 iqC = IplPos(iqP, 0);
		int iqBest = -1;
		float iqBestD = 0.f;
		int iqHoldBest = 0;   // apex-patch (local) 230: the most extractors one seat holds here (0 none) and its team id
		int iqHoldT = -1;
		for (uint iqI = 0; (iqTeams !is null) && (iqI < iqTeams.length()); ++iqI) {
			const int iqT = int(iqTeams[iqI]);
			bool iqAir = false;
			AIFloat3 iqHome;
			int iqHn = 0;
			if (iqT == ai.teamId) {
				iqAir = gIplSelfAir;
				iqHome = Builder::gHomePos;
				iqHn = gIplHold[iqP];
			} else {
				const float iqStamp = ai.ReadTeamValue(iqT, IPL_STAMP, -1.f);
				if ((iqStamp < 0.f) || (ai.frame - int(iqStamp) > IPL_FRESH_S * SECOND))
					continue;
				iqAir = ai.ReadTeamValue(iqT, IPL_AIR, 0.f) > 0.5f;
				iqHome = AIFloat3(ai.ReadTeamValue(iqT, "homex", -1.f), 0.f, ai.ReadTeamValue(iqT, "homez", -1.f));
				string iqRKey = IPL_HOLD_W;
				if (iqP != 0)
					iqRKey = IPL_HOLD_E;
				iqHn = int(ai.ReadTeamValue(iqT, iqRKey, 0.f) + 0.5f);
			}
			if ((iqHn > iqHoldBest) || ((iqHn == iqHoldBest) && (iqHn > 0) && (iqT < iqHoldT))) {
				iqHoldBest = iqHn;
				iqHoldT = iqT;
			}
			if (!iqAir || !OnMap(iqHome))
				continue;
			const float iqD = iqHome.distance2D(iqC);
			if ((iqBest < 0) || (iqD < iqBestD) || ((iqD == iqBestD) && (iqT < iqBest))) {
				iqBest = iqT;
				iqBestD = iqD;
			}
		}
		if (iqHoldBest > 0)
			iqBest = iqHoldT;   // apex-patch (local) 230: a seat holding extractors here keeps the plateau, air or not
		gIplOwner[iqP] = iqBest;
		if (iqBest == ai.teamId)
			gIplOwnsAny = true;
		if (gIplOwnerSaid[iqP] != iqBest) {
			gIplOwnerSaid[iqP] = iqBest;
			AiLog(Factory::T() + "apex: isth-plat t=" + ai.teamId + " p=" + ((iqP == 0) ? "W" : "E") + " ev=owner seat=" + iqBest
				+ " hold=" + iqHoldBest);
		}
	}
}

// The gAllSpots index of extractor spot k (0, 1) of plateau p, or -1.
int IplSpotId(int iqP, int iqK)
{
	const int iqI = iqP * 2 + iqK;
	if (gIplSid[iqI] == -2) {
		if (gAllSpots.length() == 0)
			return -1;
		gIplSid[iqI] = -1;
		const AIFloat3 iqA = IplItemPos(iqP, iqK);
		for (uint iqS = 0; iqS < gAllSpots.length(); ++iqS) {
			if (gAllSpots[iqS].distance2D(iqA) <= ISLE_SPOT_R) {
				gIplSid[iqI] = int(iqS);
				break;
			}
		}
	}
	return gIplSid[iqI];
}

// One of our extractors stands within IPL_ITEM_R of the point.
bool IplMexStands(const AIFloat3& in iqAt)
{
	const array<int>@ iqOwn = OwnedDefs();
	for (uint iqI = 0; iqI < iqOwn.length(); ++iqI) {
		const int iqD = iqOwn[iqI];
		if ((gOwnCount[iqD] <= 0) || (Catalog::gExtractsM[iqD] <= 0.f) || Catalog::gMobile[iqD])
			continue;
		array<CCircuitUnit@>@ iqUs = ai.GetOwnUnitsOfDef(Catalog::Def(iqD), iqAt, IPL_ITEM_R);
		if ((iqUs !is null) && (iqUs.length() > 0))
			return true;
	}
	return false;
}

// A live order of ours for an extractor within IPL_ITEM_R of the point.
bool IplMexOrdered(const AIFloat3& in iqAt)
{
	for (uint iqL = 0; iqL < Requests::gLive.length(); ++iqL) {
		IUnitTask@ iqT = Requests::gLive[iqL];
		if ((iqT !is null) && !iqT.IsDead() && (iqT.buildDef !is null) && (Catalog::gExtractsM[int(iqT.buildDef.id)] > 0.f)
			&& (iqT.GetBuildPos().distance2D(iqAt) <= IPL_ITEM_R))
			return true;
	}
	return false;
}

// The item states of the plateaus this seat owns, recounted every IPL_REFRESH_S.
void IplRefresh()
{
	if (ai.frame - gIplRefAt < IPL_REFRESH_S * SECOND)
		return;
	gIplRefAt = ai.frame;
	gIplAnyOpen = false;
	const array<bool>@ iqHeld = AllyHeldSpots();
	CCircuitDef@ iqAa = IplAaDef();
	for (int iqP = 0; iqP < IPL_N; ++iqP) {
		if (gIplOwner[iqP] != ai.teamId) {
			for (int iqK = 0; iqK < 3; ++iqK)
				gIplSt[iqP * 3 + iqK] = 0;
			continue;
		}
		bool iqMexAny = false;   // apex-patch (local) 230: one of our extractors stands (was: both)
		for (int iqK = 0; iqK < 2; ++iqK) {
			const AIFloat3 iqAt = IplItemPos(iqP, iqK);
			const int iqSid = IplSpotId(iqP, iqK);
			int iqS = 0;
			if (IplMexStands(iqAt))
				iqS = 2;
			else if (((iqSid >= 0) && (LedgerFind(iqSid) >= 0)) || IplMexOrdered(iqAt))
				iqS = 1;
			else if ((iqSid >= 0) && (uint(iqSid) < iqHeld.length()) && iqHeld[uint(iqSid)])
				iqS = 3;
			gIplSt[iqP * 3 + iqK] = iqS;
			if (iqS == 2)
				iqMexAny = true;
			if (iqS == 0)
				gIplAnyOpen = true;
		}
		int iqAs = 2;
		if (iqAa !is null) {
			const AIFloat3 iqAaAt = IplItemPos(iqP, 2);
			array<CCircuitUnit@>@ iqUs = ai.GetOwnUnitsOfDef(iqAa, iqAaAt, IPL_ITEM_R);
			if ((iqUs !is null) && (iqUs.length() > 0))
				iqAs = 2;
			else if (IlOrdered(iqAa, iqAaAt, IPL_ITEM_R))
				iqAs = 1;
			else
				iqAs = 0;
		}
		gIplSt[iqP * 3 + 2] = iqAs;
		if (iqMexAny && (iqAs == 0))
			gIplAnyOpen = true;
	}
}

// D3: the cheapest air constructor this air plant makes, while the seat owns a plateau with an open item and has none (standing or ordered).
CCircuitDef@ IplConOrder(int iqFac, const array<int>@ iqProds)
{
	if (!gIplOwnsAny || (iqProds is null) || (ai.frame - gIplConAt < IPL_CON_GAP_S * SECOND) || !IplOn() || !AirPlant(iqFac))
		return null;
	IplRefresh();
	if (!gIplAnyOpen || (IplConCount() > 0))
		return null;
	int iqBest = -1;
	for (uint iqI = 0; iqI < iqProds.length(); ++iqI) {
		const int iqD = iqProds[iqI];
		if (!IplIsCon(iqD) || !Catalog::gAvailable[iqD])
			continue;
		if ((iqBest < 0) || (Catalog::gCostM[iqD] < Catalog::gCostM[iqBest]))
			iqBest = iqD;
	}
	if (iqBest < 0)
		return null;
	gIplConAt = ai.frame;
	AiLog(Factory::T() + "apex: isth-plat t=" + ai.teamId + " ev=con def=" + Catalog::Def(iqBest).GetName());
	return Catalog::Def(iqBest);
}

// The owner's air constructor nearest the plateau (its unit id), kept IPL_NEAR_S; -1 with none.
int IplNearCon(int iqP)
{
	if ((ai.frame - gIplNearAt[iqP] < IPL_NEAR_S * SECOND) && (gIplNearId[iqP] >= 0)) {
		CCircuitUnit@ iqKept = ai.GetTeamUnit(Id(gIplNearId[iqP]));
		if ((iqKept !is null) && (OpoSlotOf(iqKept) < 0))   // review 228: not a hand an outpost crew has taken
			return gIplNearId[iqP];
	}
	gIplNearAt[iqP] = ai.frame;
	gIplNearId[iqP] = -1;
	const AIFloat3 iqC = IplPos(iqP, 0);
	const array<int>@ iqDs = IplConDefs();
	float iqBestD = 1e9f;
	for (uint iqI = 0; iqI < iqDs.length(); ++iqI) {
		const int iqD = iqDs[iqI];
		if ((iqD >= int(gOwnCount.length())) || (gOwnCount[iqD] <= 0))
			continue;
		array<CCircuitUnit@>@ iqUs = ai.GetOwnUnitsOfDef(Catalog::Def(iqD), iqC, 30000.f);
		for (uint iqJ = 0; (iqUs !is null) && (iqJ < iqUs.length()); ++iqJ) {
			if ((iqUs[iqJ] is null) || (OpoSlotOf(iqUs[iqJ]) >= 0))   // review 228: an outpost crew's hand has its wants outside the outpost refused (OgrRoute, OpoBars), and its anti-air is no field kind
				continue;
			const float iqDist = iqUs[iqJ].GetPos(ai.frame).distance2D(iqC);
			if (iqDist < iqBestD) {
				iqBestD = iqDist;
				gIplNearId[iqP] = int(iqUs[iqJ].id);
			}
		}
	}
	return gIplNearId[iqP];
}

// The cheapest extractor the unit can place.
CCircuitDef@ IplMexDef(int iqUd)
{
	const array<int>@ iqB = Catalog::BuildsOf(iqUd);
	int iqBest = -1;
	for (uint iqI = 0; iqI < iqB.length(); ++iqI) {
		const int iqD = iqB[iqI];
		if (!Catalog::gAvailable[iqD] || (Catalog::gExtractsM[iqD] <= 0.f) || Catalog::gMobile[iqD] || Catalog::gNeedWater[iqD])
			continue;
		if ((iqBest < 0) || (Catalog::gCostM[iqD] < Catalog::gCostM[iqBest]))
			iqBest = iqD;
	}
	if (iqBest < 0)
		return null;
	return Catalog::Def(iqBest);
}

void IplSkipLog(int iqP, const string &in iqWhy, const AIFloat3& in iqAt)
{
	if (ai.frame < gIplSkipAt[iqP])
		return;
	gIplSkipAt[iqP] = ai.frame + IPL_LOG_S * SECOND;
	AiLog(Factory::T() + "apex: isth-plat t=" + ai.teamId + " p=" + ((iqP == 0) ? "W" : "E") + " ev=skip why=" + iqWhy + " at="
		+ int(iqAt.x) + "," + int(iqAt.z));
}

// D4, D5: the forced want for this builder, or null. Only the owner's air constructor nearest a plateau it owns gets one.
Want@ IplWant(CCircuitUnit@ iqU)
{
	if (!gIplOwnsAny || (iqU is null) || (iqU.circuitDef is null) || !IplOn())
		return null;
	const int iqUd = int(iqU.circuitDef.id);
	if (!IplIsCon(iqUd) || (OpoSlotOf(iqU) >= 0))   // review 228: and not an outpost crew's hand
		return null;
	IplRefresh();
	const AIFloat3 iqHere = iqU.GetPos(ai.frame);
	for (int iqP = 0; iqP < IPL_N; ++iqP) {
		if ((gIplOwner[iqP] != ai.teamId) || (IplNearCon(iqP) != int(iqU.id)))
			continue;
		// apex-patch (local) 230: the extractor spot nearer the unit first, then the anti-air, then the other spot
		int iqOrder0 = 0;
		int iqOrder1 = 1;
		if (IplItemPos(iqP, 1).distance2D(iqHere) < IplItemPos(iqP, 0).distance2D(iqHere)) {
			iqOrder0 = 1;
			iqOrder1 = 0;
		}
		for (int iqN = 0; iqN < 3; ++iqN) {
			const int iqK = (iqN == 0) ? iqOrder0 : ((iqN == 1) ? 2 : iqOrder1);
			const int iqIdx = iqP * 3 + iqK;
			const int iqSt = gIplSt[iqIdx];
			if (iqSt == 2)
				gIplTries[iqIdx] = 0;
			if (iqSt != 0) {
				if ((iqSt == 3) && (iqK < 2))
					IplSkipLog(iqP, "ally", IplItemPos(iqP, iqK));   // apex-patch (local) 230: an ally holds the spot: skipped, no try spent (was logged taken)
				continue;
			}
			if (iqK == 2) {
				if ((gIplSt[iqP * 3] != 2) && (gIplSt[iqP * 3 + 1] != 2))
					continue;   // apex-patch (local) 230: the anti-air opens once one of our extractors stands
			}
			if (ai.frame < gIplRestTo[iqIdx])
				continue;
			const AIFloat3 iqAt = IplItemPos(iqP, iqK);
			if ((iqK < 2) && (ai.GetEnemyCostAt(iqAt, IPL_ITEM_R) > 0.f)) {
				IplSkipLog(iqP, "taken", iqAt);
				continue;
			}
			if (ai.GetUnitThreatAt(iqU, iqAt) > ai.GetTunable("apex_aircon_safe_thr", TUNE_AIRCON_SAFE_THR)) {
				IplSkipLog(iqP, "threat", iqAt);
				continue;
			}
			if (gIplTries[iqIdx] >= IPL_TRIES) {
				gIplTries[iqIdx] = 0;
				gIplRestTo[iqIdx] = ai.frame + IPL_REST_S * SECOND;
				AiLog(Factory::T() + "apex: isth-plat t=" + ai.teamId + " p=" + ((iqP == 0) ? "W" : "E") + " ev=rest item="
					+ ((iqK < 2) ? "mex" : "aa") + " at=" + int(iqAt.x) + "," + int(iqAt.z));
				continue;
			}
			if (ai.frame - gIplTryAt[iqIdx] < IPL_TRY_GAP_S * SECOND)
				continue;
			Want@ iqW = Want();
			iqW.posted = true;
			iqW.pos = iqAt;
			if (iqK < 2) {
				const int iqSid = IplSpotId(iqP, iqK);
				CCircuitDef@ iqMd = IplMexDef(iqUd);
				if ((iqMd is null) || (iqSid < 0) || (aiEconomyMgr.FindOpenMexSpot(iqU, gAllSpots[uint(iqSid)], 99.f) != iqSid)) {
					IplSkipLog(iqP, "taken", iqAt);   // no open spot for this hand: held by someone, or nothing to place it with
					continue;
				}
				iqW.kind = WK_MEX;
				@iqW.def = iqMd;
				iqW.pos = gAllSpots[uint(iqSid)];
				iqW.spotId = iqSid;
				ValueOf(int(iqMd.id), 1.f, 0.f, Catalog::gBuildPower[iqUd], iqW);
			} else {
				CCircuitDef@ iqAa = IplAaDef();
				if ((iqAa is null) || (Catalog::BuildsOf(iqUd).find(int(iqAa.id)) < 0))
					continue;
				iqW.kind = WK_AIRDEF;
				iqW.spotId = PROT_AA;
				@iqW.def = iqAa;
				ValueOf(int(iqAa.id), 1.f, 0.f, Catalog::gBuildPower[iqUd], iqW);
			}
			gIplTryAt[iqIdx] = ai.frame;
			++gIplTries[iqIdx];
			AiLog(Factory::T() + "apex: isth-plat t=" + ai.teamId + " p=" + ((iqP == 0) ? "W" : "E") + " ev=claim item="
				+ ((iqK < 2) ? "mex" : "aa") + " at=" + int(iqAt.x) + "," + int(iqAt.z) + " by=" + iqU.circuitDef.GetName()
				+ " n=" + gIplTries[iqIdx]);
			@gIplLast = iqW;
			return iqW;
		}
	}
	return null;
}

}  // namespace Market
