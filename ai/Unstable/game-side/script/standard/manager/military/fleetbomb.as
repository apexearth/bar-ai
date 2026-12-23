namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 189 D5: ONCE THE SEA IS WON THE FLEET SHELLS THE LAND (user 2026-12-20: "once they have won the sea, they
// should identify areas where they can reach land by their bombardment and assist our army there"). The targets are the enemy
// buildings and ground units that some point of our sea has in gun range: first those within 1,500 of the army's push target
// (or its hold point), turrets and units first; else the most valuable buildings. The station is the deep sea point from which
// the fleet's guns reach the most target value, refused where known enemy guns that reach it weigh over half the fleet; it is
// chosen again every 30 s and left only for one worth 25% more, or when nothing is left in reach. Each ship fires at the best
// target in its own reach and keeps it until it is dead, changing after 45 s only when another is in reach. Submarines
// cannot hit land: they patrol on the seaward side.
// Review fixes: the target test and the station use the same (deep) sea points; a target with notable friendly metal beside it
// is left alone; the pick is scored in slices over several ticks on at most 16 clusters per set; a cell table says at one lookup
// whether any station reaches a place.
// ACCEPTED: gun range does not prove a clear shot (a cliff may block it; the 45 s change covers it); the station is judged on
// guns the enemy has shown, and a ship that lands in a bad place is not moved until the next choice; a cluster is scored at its
// middle, so a wide one is scored roughly; the cell table reaches a little farther than the guns (its slack is 0.75 of a cell),
// so a target at the very edge may be kept that no ship can then fire at.
//------------------------------------------------------------------------------
const float FL_FIRST_R = 1500.f;   // targets this near the army's anchor come first
const int FL_CHANGE_S = 45;
const int FL_SKIP_S = 120;
const int FL_STATION_S = 30;
const int FL_SCAN_S = 6;
const float FL_MOVE_GAIN = 1.25f;
const float FL_DANGER = 0.5f;
const uint FL_TG_CAP = 80;
const float FL_CLUSTER_R = 450.f;  // targets of a set this near one another score as one
const uint FL_CL_CAP = 16;         // at most this many clusters a set go to the station scoring
const float FL_FRIEND_R = 200.f;   // our own units this near a land target ...
const float FL_FRIEND_M = 250.f;   // ... weighing this much keep the fleet from shelling it
const uint FL_PICK_SLICE = 60;     // sea points scored a tick
const int FL_PICK_MIN_S = 12;      // the station is chosen early (the targets changed) no oftener than this

array<int> gFlTgId;
array<int> gFlTgDef;
array<AIFloat3> gFlTgPos;
array<float> gFlTgVal;
array<int> gFlTgSet;               // 1 near the army, 2 a valuable building elsewhere
array<AIFloat3> gFlClPos;          // the targets in clusters, for the station scoring
array<float> gFlClVal;
array<int> gFlClSet;
array<float> gFlRcM(40, 0.f);      // the fleet's land metal by reach, bucket k = reach from 100k
array<float> gFlRcCum(41, 0.f);    // metal of ships reaching at least 100k
float gFlRmax = 0.f;
AIFloat3 gFlArmyAt;
bool gFlArmyOk = false;
int gFlBmScanAt = -999999;
int gFlBmEpochAt = -999999;
AIFloat3 gFlSt;                    // the station
bool gFlStOk = false;
int gFlStSet = 3;                  // 1 beside the army, 2 valuable buildings, 3 nothing in reach
AIFloat3 gFlStDir(0.f, 0.f, 1.f);  // from the station toward the targets
int gFlBmMoved = 0;
int gFlBmKills = 0;
int gFlBmLogAt = 0;
array<int> gFlSkId;
array<int> gFlSkTo;
array<bool> gFlGrid;               // the 384 grid: a DEEP sea point of our sea in the cell (the stations' points)
uint gFlGridCols = 0;
uint gFlGridRows = 0;
uint gFlGridN = 0;
int gFlGridVer = -1;
int gFlGridGen = 0;                // counts the grid's rebuilds
array<bool> gFlReach;              // the grid cells some station reaches with the fleet's longest guns
int gFlReachGen = -1;
int gFlReachRb = -1;
int gFlTgSig = 0;                  // a sum over the target ids: changes when the set does
int gFlPickSig = -1;               // its value when the station was last chosen
bool gFlScanned = false;           // a scan has run since the bombard began
bool gFlPkOn = false;              // a station choice is being scored
int gFlPkSet = 1;
uint gFlPkAt = 0;
array<float> gFlPkSc;
int gFlPkFrom = 0;                 // the first choice waits for this frame (each bot a different one)

void FlBombEnter()
{
	// apex-patch (local) 189 (review): eight bots enter on the same frame; the scan and the first choice are offset by seat
	gFlBmScanAt = ai.frame + (ai.teamId % 3) * 2 * SECOND;
	gFlPkFrom = gFlBmScanAt + (ai.teamId % 4) * 2 * SECOND;
	gFlBmEpochAt = -999999;
	gFlScanned = false;
	gFlPkOn = false;
	gFlPickSig = -1;
	gFlTgSig = 0;
	gFlStOk = false;
	gFlStSet = 3;
	for (uint flI = 0; flI < gFlU.length(); ++flI)
		gFlU[flI].tId = -1;
}

// where the army stands or pushes: the target of the push, else its hold point
bool FlArmyPt(AIFloat3& out flP)
{
	flP = gFlAnchor;
	if (!HopOn())
		return false;
	if ((gHopPhase == HOP_GO) && gHopToOk) {
		flP = gHopTo;
		return true;
	}
	if (gHopAtOk) {
		flP = gHopAt;
		return true;
	}
	return false;
}

// the fleet's land reach in 100-elmo buckets, and the longest
void FlBombClasses()
{
	for (uint flK = 0; flK < 40; ++flK)
		gFlRcM[flK] = 0.f;
	gFlRmax = 0.f;
	for (uint flI = 0; flI < gFlU.length(); ++flI) {
		FlUnit@ flB = gFlU[flI];
		if ((flB.kind != FK_WAR) || !flB.shells || flB.sick)
			continue;
		uint flK = uint(flB.lrng / 100.f);
		if (flK > 39)
			flK = 39;
		gFlRcM[flK] += flB.cost;
		if (flB.lrng > gFlRmax)
			gFlRmax = flB.lrng;
	}
	gFlRcCum[40] = 0.f;
	for (int flJ = 39; flJ >= 0; --flJ)
		gFlRcCum[uint(flJ)] = gFlRcCum[uint(flJ) + 1] + gFlRcM[uint(flJ)];
}

// the share of the fleet's land metal whose guns reach flD
float FlReachFrac(float flD)
{
	if (gFlRcCum[0] <= 1.f)
		return 0.f;
	const uint flK = uint(ceil(flD / 100.f));
	if (flK > 39)
		return 0.f;
	return gFlRcCum[flK] / gFlRcCum[0];
}

// which cells of the 384 grid hold a DEEP sea point (rebuilt when the sea or its points change). apex-patch (local) 189 (review): deep
// only, as the station is, so a target reachable only from the shallows no longer passes the test and then finds no station
void FlGridBuild()
{
	if ((gFlGridVer == gFlSeaVer) && (gFlGridN == gFlPt.length()))
		return;
	gFlGridVer = gFlSeaVer;
	gFlGridN = gFlPt.length();
	++gFlGridGen;
	gFlGridCols = uint(float(AiTerrainWidth()) / FL_STEP) + 1;
	gFlGridRows = uint(float(AiTerrainHeight()) / FL_STEP) + 1;
	gFlGrid.resize(0);
	gFlGrid.resize(gFlGridCols * gFlGridRows);
	for (uint flI = 0; flI < gFlPt.length(); ++flI) {
		if (!gFlPtDeep[flI])
			continue;
		const uint flIx = uint(gFlPt[flI].z / FL_STEP) * gFlGridCols + uint(gFlPt[flI].x / FL_STEP);
		if (flIx < gFlGrid.length())
			gFlGrid[flIx] = true;
	}
}

// the cells some deep sea point reaches with the longest guns, once per grid or reach change (a 100-elmo step of the longest
// gun); a place then needs one lookup, not a walk over the cells round it. The cell's own size is allowed for (0.75 of a cell)
void FlReachBuild()
{
	FlGridBuild();
	const int flRb = int(gFlRmax / 100.f);
	if ((gFlReachGen == gFlGridGen) && (gFlReachRb == flRb))
		return;
	gFlReachGen = gFlGridGen;
	gFlReachRb = flRb;
	gFlReach.resize(0);
	gFlReach.resize(gFlGridCols * gFlGridRows);
	const float flR = gFlRmax + FL_STEP * 0.75f;
	const float flR2 = flR * flR;
	const int flRc = int(flR / FL_STEP) + 1;
	const int flCols = int(gFlGridCols);
	const int flRows = int(gFlGridRows);
	for (int flZ = 0; flZ < flRows; ++flZ) {
		for (int flX = 0; flX < flCols; ++flX) {
			if (!gFlGrid[uint(flZ * flCols + flX)])
				continue;
			for (int flQz = flZ - flRc; flQz <= flZ + flRc; ++flQz) {
				if ((flQz < 0) || (flQz >= flRows))
					continue;
				const float flDz = float(flQz - flZ) * FL_STEP;
				for (int flQx = flX - flRc; flQx <= flX + flRc; ++flQx) {
					if ((flQx < 0) || (flQx >= flCols))
						continue;
					const float flDx = float(flQx - flX) * FL_STEP;
					if (flDx * flDx + flDz * flDz <= flR2)
						gFlReach[uint(flQz * flCols + flQx)] = true;
				}
			}
		}
	}
}

// does some station have flP in reach of the longest guns: one lookup
bool FlReachAt(const AIFloat3& in flP)
{
	if ((gFlRmax <= 0.f) || (gFlGridCols == 0))
		return false;
	const uint flIx = uint(flP.z / FL_STEP) * gFlGridCols + uint(flP.x / FL_STEP);
	return (flIx < gFlReach.length()) && gFlReach[flIx];
}

// a target kept when it is among the best FL_TG_CAP of its set
void FlTgAdd(int flId, int flD, const AIFloat3& in flP, float flV, int flSet)
{
	uint flN = 0;
	int flLow = -1;
	for (uint flI = 0; flI < gFlTgSet.length(); ++flI) {
		if (gFlTgSet[flI] != flSet)
			continue;
		++flN;
		if ((flLow < 0) || (gFlTgVal[flI] < gFlTgVal[uint(flLow)]))
			flLow = int(flI);
	}
	if (flN < FL_TG_CAP) {
		gFlTgId.insertLast(flId);
		gFlTgDef.insertLast(flD);
		gFlTgPos.insertLast(flP);
		gFlTgVal.insertLast(flV);
		gFlTgSet.insertLast(flSet);
	} else if ((flLow >= 0) && (flV > gFlTgVal[uint(flLow)])) {
		const uint flA = uint(flLow);
		gFlTgId[flA] = flId;
		gFlTgDef[flA] = flD;
		gFlTgPos[flA] = flP;
		gFlTgVal[flA] = flV;
	}
}

// apex-patch (local) 189 (review): a kept target with notable friendly metal (ours or an ally's, ai.GetFriendlyCostIn) within 200 is
// dropped: the shells would fall on our own units
void FlTgFriendly()
{
	for (int flI = int(gFlTgId.length()) - 1; flI >= 0; --flI) {
		const uint flA = uint(flI);
		if (ai.GetFriendlyCostIn(gFlTgPos[flA], FL_FRIEND_R) < FL_FRIEND_M)
			continue;
		gFlTgId.removeAt(flA);
		gFlTgDef.removeAt(flA);
		gFlTgPos.removeAt(flA);
		gFlTgVal.removeAt(flA);
		gFlTgSet.removeAt(flA);
	}
}

// apex-patch (local) 189 (review): the targets of each set in clusters (450 apart), the richest 16 a set kept: the station scoring
// walks these, not every target
void FlTgCluster()
{
	gFlClPos.resize(0);
	gFlClVal.resize(0);
	gFlClSet.resize(0);
	for (uint flI = 0; flI < gFlTgSet.length(); ++flI) {
		int flAt = -1;
		for (uint flC = 0; (flC < gFlClPos.length()) && (flAt < 0); ++flC)
			if ((gFlClSet[flC] == gFlTgSet[flI]) && (gFlClPos[flC].distance2D(gFlTgPos[flI]) <= FL_CLUSTER_R))
				flAt = int(flC);
		if (flAt < 0) {
			gFlClPos.insertLast(gFlTgPos[flI]);
			gFlClVal.insertLast(gFlTgVal[flI]);
			gFlClSet.insertLast(gFlTgSet[flI]);
		} else {
			const uint flA = uint(flAt);
			const float flW = gFlClVal[flA] + gFlTgVal[flI];
			if (flW > 0.f) {
				gFlClPos[flA] = AIFloat3((gFlClPos[flA].x * gFlClVal[flA] + gFlTgPos[flI].x * gFlTgVal[flI]) / flW, 0.f,
					(gFlClPos[flA].z * gFlClVal[flA] + gFlTgPos[flI].z * gFlTgVal[flI]) / flW);
				gFlClVal[flA] = flW;
			}
		}
	}
	for (int flSet = 1; flSet <= 2; ++flSet) {
		uint flN = 0;
		int flLow = -1;
		for (uint flJ = 0; flJ < gFlClSet.length(); ++flJ) {
			if (gFlClSet[flJ] != flSet)
				continue;
			++flN;
			if ((flLow < 0) || (gFlClVal[flJ] < gFlClVal[uint(flLow)]))
				flLow = int(flJ);
		}
		if ((flN > FL_CL_CAP) && (flLow >= 0)) {
			gFlClPos.removeAt(uint(flLow));
			gFlClVal.removeAt(uint(flLow));
			gFlClSet.removeAt(uint(flLow));
			--flSet;   // the same set again until it is down to the cap
		}
	}
}

// every FL_SCAN_S: the enemy buildings and ground units some sea point reaches
void FlLandScan()
{
	gFlTgId.resize(0);
	gFlTgDef.resize(0);
	gFlTgPos.resize(0);
	gFlTgVal.resize(0);
	gFlTgSet.resize(0);
	gFlClPos.resize(0);
	gFlClVal.resize(0);
	gFlClSet.resize(0);
	gFlTgSig = 0;
	for (int flK = int(gFlSkId.length()) - 1; flK >= 0; --flK) {
		if (ai.frame >= gFlSkTo[uint(flK)]) {
			gFlSkId.removeAt(uint(flK));
			gFlSkTo.removeAt(uint(flK));
		}
	}
	gFlArmyOk = FlArmyPt(gFlArmyAt);
	if (gFlRmax <= 0.f)
		return;
	FlReachBuild();
	const int flTotal = aiEnemyMgr.GetEnemyUnitTotal();
	if (flTotal <= 0)
		return;
	const array<float>@ flSl = aiEnemyMgr.GetEnemyUnitsSlice(0, flTotal);
	const int flGot = (flSl is null) ? 0 : int(flSl.length()) / 7;
	int flSeen = 0;
	for (int flK2 = 0; (flK2 < flGot) && (flSeen < 900); ++flK2) {
		const uint flB = uint(flK2) * 7;
		const int flD = int(flSl[flB + 1]);
		if (!Catalog::ValidId(flD) || Catalog::gFlyer[flD] || (Catalog::gCostM[flD] < 30.f))
			continue;
		const bool flStat = !Catalog::gMobile[flD];
		const bool flArmed = (Catalog::gPower[flD] > 1.f) && (Catalog::gMaxRange[flD] > 0.f);
		if (!flStat && (!flArmed || Market::IsNavyDef(flD)))
			continue;
		const int flLos = int(flSl[flB + 2]);
		if ((flLos < 0) || ((flLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 flP(flSl[flB + 3], 0.f, flSl[flB + 4]);
		if (!OnMap(flP) || (((flLos & 1) == 0) && ai.IsPosInLos(flP)))
			continue;
		++flSeen;
		if (!FlReachAt(flP))
			continue;
		if (flStat && !Catalog::gFloater[flD] && (ai.GetElevationAt(flP) < -3.f))
			continue;   // under the water: a ship's gun cannot touch it
		const int flId = int(flSl[flB]);
		if (FlSkipped(flId))
			continue;
		const float flV = Catalog::gCostM[flD] * (flArmed ? 3.f : 1.f);
		if (gFlArmyOk && (flP.distance2D(gFlArmyAt) <= FL_FIRST_R))
			FlTgAdd(flId, flD, flP, flV, 1);
		else if (flStat)
			FlTgAdd(flId, flD, flP, flV, 2);
	}
	FlTgFriendly();
	FlTgCluster();
	for (uint flI = 0; flI < gFlTgId.length(); ++flI)
		gFlTgSig = (gFlTgSig + gFlTgId[flI] * 7 + 1) % 1000003;
}

bool FlSkipped(int flId)
{
	for (uint flI = 0; flI < gFlSkId.length(); ++flI)
		if ((gFlSkId[flI] == flId) && (ai.frame < gFlSkTo[flI]))
			return true;
	return false;
}

// the target is dead, or remembered where our eyes now show nothing; flDead: the registry says it died (a unit that only
// left the registry is gone but not counted a kill)
bool FlTgGone(int flId, const AIFloat3& in flP, bool &out flDead)
{
	flDead = false;
	const int flLos = aiEnemyMgr.GetEnemyUnitLos(flId);
	if (flLos < 0)
		return true;
	if ((flLos & (8 | 32 | 64)) != 0) {
		flDead = true;
		return true;
	}
	return ((flLos & 1) == 0) && ai.IsPosInLos(flP);
}

// what the fleet's guns reach of one set's value (its clusters) from a place
float FlScoreAt(const AIFloat3& in flP, int flSet)
{
	float flS = 0.f;
	for (uint flI = 0; flI < gFlClSet.length(); ++flI) {
		if (gFlClSet[flI] != flSet)
			continue;
		const float flF = FlReachFrac(gFlClPos[flI].distance2D(flP));
		if (flF > 0.f)
			flS += gFlClVal[flI] * flF;
	}
	return flS;
}

// the metal of known enemy guns that reach a place
float FlDanger(const AIFloat3& in flP)
{
	float flS = 0.f;
	for (uint flI = 0; flI < gFlGnDef.length(); ++flI)
		if (gFlGnPos[flI].distance2D(flP) <= Catalog::gMaxRange[gFlGnDef[flI]])
			flS += Catalog::gCostM[gFlGnDef[flI]];
	return flS;
}

// where the front is: the army's anchor, the front line, the middle of their side
AIFloat3 FlFrontPt()
{
	AIFloat3 flP;
	if (gFlArmyOk)
		return gFlArmyAt;
	if (FrontLinePos(flP))
		return flP;
	if (Front::FoeMid(flP))
		return flP;
	return gFlFarOk ? gFlFar : gFlAnchor;
}

// the middle of one set's targets, weighted by value
AIFloat3 FlTgCentre(int flSet, const AIFloat3& in flFrom)
{
	float flS = 0.f, flX = 0.f, flZ = 0.f;
	for (uint flI = 0; flI < gFlTgSet.length(); ++flI) {
		if (gFlTgSet[flI] != flSet)
			continue;
		flS += gFlTgVal[flI];
		flX += gFlTgVal[flI] * gFlTgPos[flI].x;
		flZ += gFlTgVal[flI] * gFlTgPos[flI].z;
	}
	if (flS <= 0.f)
		return flFrom;
	return AIFloat3(flX / flS, 0.f, flZ / flS);
}

void FlStationSet(const AIFloat3& in flP, int flSet)
{
	if (!gFlStOk || (gFlSt.distance2D(flP) > 200.f)) {
		gFlSt = flP;
		++gFlBmMoved;
	}
	gFlStOk = true;
	gFlStSet = flSet;
	if (flSet == 3)
		gFlStDir = FlDirTo(gFlSt, FlFrontPt());
	else
		gFlStDir = FlDirTo(gFlSt, FlTgCentre(flSet, FlFrontPt()));
}

// the next set after flAfter (1 or 2) that has a cluster, else 3
int FlPickNextSet(int flAfter)
{
	for (int flSet = flAfter + 1; flSet <= 2; ++flSet)
		for (uint flI = 0; flI < gFlClSet.length(); ++flI)
			if (gFlClSet[flI] == flSet)
				return flSet;
	return 3;
}

// nothing in reach, or every place refused: the sea point nearest the army's front
void FlPickNothing()
{
	const int flNp = FlNearPt(FlFrontPt(), 1000000.f, false);
	if (flNp >= 0)
		FlStationSet(gFlPt[uint(flNp)], 3);
	else
		FlStationSet(gFlPlaceOk ? gFlPlace : gFlAnchor, 3);
}

// apex-patch (local) 189 (review): the station choice, every 30 s (or at 12 s at the earliest when the targets changed and none was
// in reach): the deep sea point from which the guns reach the most value in the army's set, else in the other set, scored
// in slices of 60 points a tick and applied at the end; the stay-put rule keeps the present one unless another is worth 25% more
void FlPickBegin()
{
	gFlBmEpochAt = ai.frame;
	gFlPickSig = gFlTgSig;
	const uint flN = gFlPt.length();
	if (flN == 0) {
		gFlSt = gFlPlaceOk ? gFlPlace : gFlAnchor;
		gFlStOk = true;
		gFlStSet = 3;
		return;
	}
	const int flSet = FlPickNextSet(0);
	if (flSet > 2) {
		FlPickNothing();
		return;
	}
	gFlPkSet = flSet;
	gFlPkAt = 0;
	gFlPkSc.resize(0);
	gFlPkSc.resize(flN);
	gFlPkOn = true;
}

void FlPickStep()
{
	const uint flN = gFlPt.length();
	if (flN != gFlPkSc.length()) {   // the sea's points changed under it: begin again
		gFlPkOn = false;
		gFlBmEpochAt = -999999;
		return;
	}
	uint flEnd = gFlPkAt + FL_PICK_SLICE;
	if (flEnd > flN)
		flEnd = flN;
	for (uint flJ = gFlPkAt; flJ < flEnd; ++flJ)
		gFlPkSc[flJ] = gFlPtDeep[flJ] ? FlScoreAt(gFlPt[flJ], gFlPkSet) : 0.f;
	gFlPkAt = flEnd;
	if (flEnd < flN)
		return;
	gFlPkOn = false;
	array<bool> flUsed(flN, false);
	bool flGot = false;
	for (int flTry = 0; (flTry < 6) && !flGot; ++flTry) {
		int flBest = -1;
		for (uint flK = 0; flK < flN; ++flK)
			if (!flUsed[flK] && (gFlPkSc[flK] > 0.f) && ((flBest < 0) || (gFlPkSc[flK] > gFlPkSc[uint(flBest)])))
				flBest = int(flK);
		if (flBest < 0)
			break;
		const uint flA = uint(flBest);
		flUsed[flA] = true;
		if (FlDanger(gFlPt[flA]) > FL_DANGER * gFlOwnM)
			continue;
		flGot = true;
		const float flCur = gFlStOk ? FlScoreAt(gFlSt, gFlPkSet) : 0.f;
		const bool flMove = !gFlStOk || (flCur <= 0.f) || (gFlPkSc[flA] >= FL_MOVE_GAIN * flCur) || (gFlPkSet < gFlStSet)
			|| (FlDanger(gFlSt) > FL_DANGER * gFlOwnM);
		if (flMove)
			FlStationSet(gFlPt[flA], gFlPkSet);
		else
			FlStationSet(gFlSt, gFlPkSet);
	}
	if (flGot)
		return;
	const int flNext = FlPickNextSet(gFlPkSet);
	if (flNext <= 2) {
		gFlPkSet = flNext;
		gFlPkAt = 0;
		gFlPkOn = true;
		return;
	}
	FlPickNothing();
}

// the best target in a ship's own reach: the army's set first, the most value; not the one it avoids
int FlPickTarget(FlUnit@ flB, int flAvoid)
{
	int flBest = -1;
	for (uint flI = 0; flI < gFlTgId.length(); ++flI) {
		if ((gFlTgId[flI] == flAvoid) || FlSkipped(gFlTgId[flI]))
			continue;
		if (gFlTgPos[flI].distance2D(flB.last) > flB.lrng * 0.97f)
			continue;
		if ((flBest < 0) || (gFlTgSet[flI] < gFlTgSet[uint(flBest)])
			|| ((gFlTgSet[flI] == gFlTgSet[uint(flBest)]) && (gFlTgVal[flI] > gFlTgVal[uint(flBest)])))
			flBest = int(flI);
	}
	return flBest;
}

// the ship takes the target, unless our own units stand beside it now (checked again as the firing starts): then the target is
// left alone for 2 min and the ship has none
void FlSetTarget(FlUnit@ flB, uint flI)
{
	if (ai.GetFriendlyCostIn(gFlTgPos[flI], FL_FRIEND_R) >= FL_FRIEND_M) {
		gFlSkId.insertLast(gFlTgId[flI]);
		gFlSkTo.insertLast(ai.frame + FL_SKIP_S * SECOND);
		flB.tId = -1;
		return;
	}
	flB.tId = gFlTgId[flI];
	flB.tDef = gFlTgDef[flI];
	flB.tPos = gFlTgPos[flI];
	flB.tSince = ai.frame;
}

// one shelling ship: keeps its target until it is dead, shoots only what is in its reach
void FlFire(FlUnit@ flB, CCircuitUnit@ flU, const AIFloat3& in flSpot)
{
	if (flB.tId >= 0) {
		for (uint flI = 0; flI < gFlTgId.length(); ++flI) {   // a unit that moved: where the last scan saw it
			if (gFlTgId[flI] == flB.tId) {
				flB.tPos = gFlTgPos[flI];
				break;
			}
		}
		bool flDead = false;
		if (FlTgGone(flB.tId, flB.tPos, flDead)) {
			if (flDead)
				++gFlBmKills;
			flB.tId = -1;
		} else if (flB.last.distance2D(flB.tPos) > flB.lrng) {
			flB.tId = -1;   // out of its reach now
		} else if (ai.GetFriendlyCostIn(flB.tPos, FL_FRIEND_R) >= FL_FRIEND_M) {   // our own units have come up to it
			gFlSkId.insertLast(flB.tId);
			gFlSkTo.insertLast(ai.frame + FL_SKIP_S * SECOND);
			flB.tId = -1;
		} else if (ai.frame - flB.tSince >= FL_CHANGE_S * SECOND) {
			// still standing after 45 s: another one, when another is in reach; the first is left alone for 2 min
			const int flAlt = FlPickTarget(flB, flB.tId);
			if (flAlt >= 0) {
				gFlSkId.insertLast(flB.tId);
				gFlSkTo.insertLast(ai.frame + FL_SKIP_S * SECOND);
				FlSetTarget(flB, uint(flAlt));
			} else {
				flB.tSince = ai.frame;
			}
		}
	}
	if (flB.tId < 0) {
		const int flPick = FlPickTarget(flB, -1);
		if (flPick >= 0)
			FlSetTarget(flB, uint(flPick));
	}
	if (flB.tId >= 0)
		FlGive(flB, flU, 3, flB.tPos, flB.tId);
	else
		FlGive(flB, flU, 1, flSpot, -1);
}

// the bombarding fleet, every tick: the targets every 6 s, the station every 30 s, then each ship's order
void FlBombOrders(const AIFloat3& in flBase)
{
	if ((ai.frame >= gFlBmScanAt) && !gFlPkOn) {
		gFlBmScanAt = ai.frame + FL_SCAN_S * SECOND;
		FlBombClasses();
		FlLandScan();
		gFlScanned = true;
	}
	if (gFlScanned && !gFlPkOn && (ai.frame >= gFlPkFrom)) {
		const bool flDue = !gFlStOk || (ai.frame >= gFlBmEpochAt + FL_STATION_S * SECOND)
			|| ((gFlStSet == 3) && (gFlTgId.length() > 0) && (gFlTgSig != gFlPickSig)
				&& (ai.frame >= gFlBmEpochAt + FL_PICK_MIN_S * SECOND));   // something new came into reach
		if (flDue)
			FlPickBegin();
	}
	if (gFlPkOn)
		FlPickStep();
	const uint flNm = gFlOrdMain.length();
	if (!gFlStOk) {
		// no station yet (the first choice takes a few ticks): the ships stand before the yards
		for (uint flW = 0; flW < flNm; ++flW) {
			FlUnit@ flB = gFlU[gFlOrdMain[flW]];
			CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
			if (flU !is null)
				FlGive(flB, flU, 1, FlSpot(flW, flNm, flBase, gFlDir), -1);
		}
		return;
	}
	uint flSurf = 0;
	uint flSubs = 0;
	for (uint flI = 0; flI < flNm; ++flI) {
		if (gFlU[gFlOrdMain[flI]].sub)
			++flSubs;
		else
			++flSurf;
	}
	uint flRs = 0;
	uint flRu = 0;
	int flShips = 0;
	for (uint flJ = 0; flJ < flNm; ++flJ) {
		FlUnit@ flB = gFlU[gFlOrdMain[flJ]];
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
		if (flU is null)
			continue;
		++flShips;
		if (flB.sub) {
			// submarines cannot hit land: they patrol on the seaward side of the station
			FlGive(flB, flU, 1, FlSpot(flRu, flSubs, gFlSt - gFlStDir * 400.f, gFlStDir), -1);
			++flRu;
			continue;
		}
		const AIFloat3 flSpot = FlSpot(flRs, flSurf, gFlSt, gFlStDir);
		++flRs;
		if (flB.shells)
			FlFire(flB, flU, flSpot);
		else
			FlGive(flB, flU, 1, flSpot, -1);
	}
	if (ai.frame >= gFlBmLogAt) {
		gFlBmLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: fleet-fire t=" + ai.teamId + " at=" + (gFlStOk ? ("" + int(gFlSt.x) + "," + int(gFlSt.z)) : "-")
			+ " targets=" + gFlTgId.length() + " army=" + ((gFlStSet == 1) ? 1 : 0) + " ships=" + flShips
			+ " moved=" + gFlBmMoved + " kills=" + gFlBmKills + " set=" + gFlStSet);
		gFlBmMoved = 0;
	}
}

}  // namespace Military
