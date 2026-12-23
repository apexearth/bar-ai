namespace Market {

//------------------------------------------------------------------------------
// apex-patch (local) 145 (spec docs/superpowers/specs/2026-12-19-apex-sea-buildout-design.md): THE SEA BUILD-OUT AROUND THE SHIPYARD (user 2026-12-19:
// "shipyards don't have many construction turrets around them at all, they need to be similar to at least T2 factories
// and T3 gantries"; "need to have both t1 and t2 sea constructors once turrets are done around shipyards, they need to
// build eco and static defenses around shipyards. if overflowing add more T2 shipyards and naval air bases, and naval
// T3 gantries"). Four parts: each yard keeps sea constructors (SeaConOrder); a yard's turret floor is raised and land
// builders stop retrying shore sites for 60 s (SeaYardFloor, NoteYardLandDrop); once the ring stands the sea
// constructors prefer work near their yard (SeaWalkMul, SeaWorkNote); and while the bank is rich the seat adds T2
// yards, a seaplane platform and a naval gantry (SeaGrowWant).
// ACCEPTED: the walk multiplier applies to every want a sea constructor prices, not only eco and defence; hover
// constructors count as T1 sea constructors even when they later work on land.
//------------------------------------------------------------------------------
int SbCon1()
{
	return int(ai.GetTunable("apex_sea_con_t1", TUNE_SEA_CON_T1));
}

// a mobile non-commander constructor that works on water: a ship, a submarine or a hover
bool SbConDef(int sbD)
{
	if ((sbD < 1) || (sbD > Catalog::gDefCount) || !Catalog::gMobile[sbD] || !Catalog::gBuilder[sbD] || Catalog::gFlyer[sbD])
		return false;
	if (!(Catalog::gFloater[sbD] || Catalog::gSub[sbD] || Catalog::gAmphib[sbD]))
		return false;
	return !Catalog::Def(sbD).IsRoleAny(Unit::Role::COMM.mask);
}

// 1 for a constructor a T1 yard (or a hover plant) makes, 2 for one only a T2 yard makes, 0 unknown
array<int> gSbTier;
int SbConTier(int sbD)
{
	if (Catalog::gAmphib[sbD])
		return 1;
	if ((gSbTier.length() == 0) && (Catalog::gDefCount > 0)) {
		gSbTier.resize(uint(Catalog::gDefCount + 1));
		for (int sbY = 1; sbY <= Catalog::gDefCount; ++sbY) {
			if (Catalog::gMobile[sbY] || (Catalog::gBuildsList[sbY].length() == 0) || (PlantClass(sbY) != PC_WATER))
				continue;
			const int sbT = PlantTier(sbY);
			const array<int>@ sbB = Catalog::gBuildsList[sbY];
			for (uint sbJ = 0; sbJ < sbB.length(); ++sbJ) {
				const int sbE = sbB[sbJ];
				if (!SbConDef(sbE))
					continue;
				if ((gSbTier[uint(sbE)] == 0) || (sbT < gSbTier[uint(sbE)]))
					gSbTier[uint(sbE)] = sbT;
			}
		}
	}
	return (sbD < int(gSbTier.length())) ? gSbTier[uint(sbD)] : 0;
}

// a standing yard of ours (makes ships) nearest to a point
CCircuitUnit@ SbYardOf(const AIFloat3& in sbP)
{
	CCircuitUnit@ sbBest = null;
	float sbBd = 0.f;
	for (uint sbI = 0; sbI < Factory::gFacUnits.length(); ++sbI) {
		CCircuitUnit@ sbF = Factory::gFacUnits[sbI];
		if ((sbF is null) || (sbF.circuitDef is null))
			continue;
		const int sbFd = int(sbF.circuitDef.id);
		if ((PlantClass(sbFd) != PC_WATER) || !PlantMakesShips(sbFd))
			continue;
		const float sbDd = sbF.GetPos(ai.frame).distance2D(sbP);
		if ((sbBest is null) || (sbDd < sbBd)) {
			@sbBest = sbF;
			sbBd = sbDd;
		}
	}
	return sbBest;
}

// the sea constructors whose nearest yard is this one, by tier
void SbCounts(CCircuitUnit@ sbY, int &out sbC1, int &out sbC2)
{
	sbC1 = 0;
	sbC2 = 0;
	for (uint sbI = 0; sbI < gWorkers.length(); ++sbI) {
		CCircuitUnit@ sbU = gWorkers[sbI];
		if ((sbU is null) || (sbU.circuitDef is null) || !SbConDef(int(sbU.circuitDef.id)))
			continue;
		CCircuitUnit@ sbH = SbYardOf(sbU.GetPos(ai.frame));
		if ((sbH is null) || (sbH.id != sbY.id))
			continue;
		if (SbConTier(int(sbU.circuitDef.id)) >= 2)
			++sbC2;
		else
			++sbC1;
	}
}

CCircuitDef@ SbConPick(int sbFd, int sbTier)
{
	CCircuitDef@ sbBest = null;
	float sbBp = -1.f;
	const array<int>@ sbB = Catalog::BuildsOf(sbFd);
	for (uint sbI = 0; sbI < sbB.length(); ++sbI) {
		const int sbD = sbB[sbI];
		if (!SbConDef(sbD) || !Catalog::gAvailable[sbD] || (SbConTier(sbD) != sbTier))
			continue;
		if (Catalog::gBuildPower[sbD] > sbBp) {
			sbBp = Catalog::gBuildPower[sbD];
			@sbBest = Catalog::Def(sbD);
		}
	}
	return sbBest;
}

int gSbConLogAt = 0;
// The orders given, so what is queued or building counts and each yard rests between orders: the facqueue's slots are
// not readable from script, and its 16 of them could otherwise all become constructors.
array<int> gSbOrdYard;
array<int> gSbOrdAt;
const int SB_ORD_PEND = 90 * SECOND;
const int SB_ORD_GAP = 60 * SECOND;
// part 1: a yard keeps apex_sea_con_t1 T1 sea constructors; a T2 yard also keeps apex_sea_con_t2 T2 ones
CCircuitDef@ SeaConOrder(CCircuitUnit@ sbFac)
{
	if ((SbCon1() <= 0) || (sbFac is null) || (sbFac.circuitDef is null))
		return null;
	const int sbFd = int(sbFac.circuitDef.id);
	if ((PlantClass(sbFd) != PC_WATER) || !PlantMakesShips(sbFd))
		return null;
	for (int sbJ = int(gSbOrdAt.length()) - 1; sbJ >= 0; --sbJ) {
		if (ai.frame - gSbOrdAt[uint(sbJ)] >= SB_ORD_PEND) {
			gSbOrdAt.removeAt(uint(sbJ));
			gSbOrdYard.removeAt(uint(sbJ));
		}
	}
	int sbPend = 0;
	bool sbRest = false;
	for (uint sbJ = 0; sbJ < gSbOrdAt.length(); ++sbJ) {
		if (gSbOrdYard[sbJ] != int(sbFac.id))
			continue;
		++sbPend;
		if (ai.frame - gSbOrdAt[sbJ] < SB_ORD_GAP)
			sbRest = true;
	}
	if (sbRest)
		return null;
	int sbC1 = 0;
	int sbC2 = 0;
	SbCounts(sbFac, sbC1, sbC2);
	const int sbN2 = int(ai.GetTunable("apex_sea_con_t2", TUNE_SEA_CON_T2));
	const int sbTier = PlantTier(sbFd);
	CCircuitDef@ sbPick = null;
	if ((sbTier <= 1) && (sbC1 + sbPend < SbCon1()))
		@sbPick = SbConPick(sbFd, 1);
	else if ((sbTier >= 2) && (sbC2 + sbPend < sbN2))
		@sbPick = SbConPick(sbFd, 2);
	if (sbPick !is null) {
		gSbOrdYard.insertLast(int(sbFac.id));
		gSbOrdAt.insertLast(ai.frame);
	}
	if ((sbPick !is null) && (ai.frame >= gSbConLogAt)) {
		gSbConLogAt = ai.frame + 20 * SECOND;
		const AIFloat3 sbYp = sbFac.GetPos(ai.frame);
		AiLog(Factory::T() + "apex: sea-con t=" + ai.teamId + " yard=" + int(sbYp.x) + "," + int(sbYp.z) + " t1=" + sbC1 + "/"
			+ SbCon1() + " t2=" + sbC2 + "/" + sbN2 + " pend=" + sbPend + " order=" + sbPick.GetName());
	}
	return sbPick;
}

// part 2: a yard's turret minimum. base is the stock floor (2 / 4 / 9 by tier). T1 yard 9; T2 yard the seat's gantry
// target, else 18.
int SeaYardFloor(int sbTier, int sbBase)
{
	const int sbF1 = int(ai.GetTunable("apex_yard_floor_t1", TUNE_YARD_FLOOR_T1));
	if (sbF1 <= 0)
		return sbBase;
	int sbFl = sbF1;
	if (sbTier >= 2) {
		sbFl = int(ai.GetTunable("apex_yard_floor_t2", TUNE_YARD_FLOOR_T2));
		// apex-patch (local) 183: a T2 yard keeps its own 18; the gantry's 40-250 is a number no yard reaches, and SbRingMet never held
		for (uint sbI = 0; (sbI < Factory::gFacUnits.length()) && !YrOn(); ++sbI) {
			CCircuitUnit@ sbF = Factory::gFacUnits[sbI];
			if ((sbF is null) || (sbF.circuitDef is null) || !IsGantryDef(int(sbF.circuitDef.id)))
				continue;
			const int sbG = GantryNanoWant(int(sbF.circuitDef.id));
			if (sbG > 0)
				sbFl = sbG;
			break;
		}
	}
	return (sbFl > sbBase) ? sbFl : sbBase;
}

// a yard's turret ring is at its minimum (cached 5 s per yard)
array<int> gSbRingId;
array<int> gSbRingAt;
array<bool> gSbRingOk;
bool SbRingMet(CCircuitUnit@ sbY)
{
	const int sbId = int(sbY.id);
	int sbK = -1;
	for (uint sbI = 0; sbI < gSbRingId.length(); ++sbI) {
		if (gSbRingId[sbI] == sbId) {
			sbK = int(sbI);
			break;
		}
	}
	if (sbK < 0) {
		sbK = int(gSbRingId.length());
		gSbRingId.insertLast(sbId);
		gSbRingAt.insertLast(-999999);
		gSbRingOk.insertLast(false);
	}
	if (ai.frame - gSbRingAt[uint(sbK)] >= 5 * SECOND) {
		gSbRingAt[uint(sbK)] = ai.frame;
		const int sbRt = PlantTier(int(sbY.circuitDef.id));
		const int sbHave = NanoHaveAt(sbY.GetPos(ai.frame));
		gSbRingOk[uint(sbK)] = (sbHave >= SeaYardFloor(sbRt, (sbRt >= 3) ? 9 : ((sbRt == 2) ? 4 : 2)))
			// apex-patch (local) 183: a yard that found no water spot in the last minute counts as met at the T1 number
			|| (YrOn() && (sbHave >= 9) && (ai.frame - gYrNoSiteAt < 60 * SECOND));
	}
	return gSbRingOk[uint(sbK)];
}

// part 2, land retry: a land turret request at a yard that was dropped unstarted marks that yard floating-only for 60 s
array<AIFloat3> gYardFloatAt;
array<int> gYardFloatUntil;
int gYardLandSkip = 0;
void NoteYardLandDrop(const AIFloat3& in sbP, float sbReach)
{
	const AIFloat3 sbY = NearestYard(sbP);
	if (!OnMap(sbY) || (sbY.distance2D(sbP) > sbReach) || (SbCon1() <= 0))
		return;
	for (uint sbI = 0; sbI < gYardFloatAt.length(); ++sbI) {
		if (gYardFloatAt[sbI].distance2D(sbY) < 8.f) {
			gYardFloatUntil[sbI] = ai.frame + 60 * SECOND;
			return;
		}
	}
	gYardFloatAt.insertLast(sbY);
	gYardFloatUntil.insertLast(ai.frame + 60 * SECOND);
	AiLog(Factory::T() + "apex: yard-float t=" + ai.teamId + " yard=" + int(sbY.x) + "," + int(sbY.z) + " for=60 skipped=" + gYardLandSkip);
}

bool YardFloatingOnly(const AIFloat3& in sbY)
{
	for (uint sbI = 0; sbI < gYardFloatAt.length(); ++sbI)
		if ((gYardFloatAt[sbI].distance2D(sbY) < 8.f) && (ai.frame < gYardFloatUntil[sbI]))
			return true;
	return false;
}

// part 3: once the yard's ring stands, a sea constructor's walks inside apex_sea_area of its yard are halved, and
// outside it tripled
float SeaWalkMul(CCircuitUnit@ sbU, const AIFloat3& in sbTo)
{
	if ((sbU is null) || (sbU.circuitDef is null) || (SbCon1() <= 0) || !SbConDef(int(sbU.circuitDef.id)))
		return 1.f;
	CCircuitUnit@ sbY = SbYardOf(sbU.GetPos(ai.frame));
	if ((sbY is null) || !SbRingMet(sbY))
		return 1.f;
	// a hover or amphibious constructor counts only near its yard; ships always
	const int sbWd = int(sbU.circuitDef.id);
	if (!Catalog::gFloater[sbWd] && !Catalog::gSub[sbWd]
		&& (sbU.GetPos(ai.frame).distance2D(sbY.GetPos(ai.frame)) > 2.f * ai.GetTunable("apex_sea_area", TUNE_SEA_AREA)))
		return 1.f;
	return (sbTo.distance2D(sbY.GetPos(ai.frame)) <= ai.GetTunable("apex_sea_area", TUNE_SEA_AREA)) ? 0.5f : 3.f;
}

int gSbWorkAt = 0;
void SeaWorkNote(CCircuitUnit@ sbU, Want@ sbW)
{
	if ((sbU is null) || (sbW is null) || (sbW.def is null) || (SbCon1() <= 0) || (ai.frame < gSbWorkAt))
		return;
	if ((sbU.circuitDef is null) || !SbConDef(int(sbU.circuitDef.id)))
		return;
	const bool sbEco = (sbW.kind == WK_ENERGY) || (sbW.kind == WK_MEX) || (sbW.kind == WK_CONVERT) || (sbW.kind == WK_GEO);
	const bool sbDef = (sbW.kind == WK_PROTECT) || (sbW.kind == WK_AIRDEF);
	if (!sbEco && !sbDef)
		return;
	CCircuitUnit@ sbY = SbYardOf(sbU.GetPos(ai.frame));
	if ((sbY is null) || !SbRingMet(sbY))
		return;
	gSbWorkAt = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: sea-work t=" + ai.teamId + " con=" + sbU.circuitDef.GetName() + " kind=" + (sbEco ? "eco" : "def")
		+ " def=" + sbW.def.GetName() + " dist=" + int(sbW.pos.distance2D(sbY.GetPos(ai.frame))));
}

// 1 a T2 shipyard, 2 a seaplane platform, 3 a naval gantry, 0 none of those
int SbGrowKind(int sbD)
{
	if ((sbD < 1) || (sbD > Catalog::gDefCount) || Catalog::gMobile[sbD] || (Catalog::gBuildsList[sbD].length() == 0)
		|| (PlantClass(sbD) != PC_WATER))
		return 0;
	if (IsGantryDef(sbD))
		return 3;
	if (PlantMakesShips(sbD))
		return (PlantTier(sbD) >= 2) ? 1 : 0;
	return 2;
}

// part 4: while the bank is rich, with every T2 yard's ring at its minimum: more T2 yards (to apex_sea_t2yard_max), then a
// seaplane platform, then a naval gantry (not under the team gantry's first hold), one at a time. Standing plants and
// frames both count: a stage is complete only when its plant stands and none is rising.
int gSbGrowAt = 0;
Want@ SeaGrowWant(CCircuitUnit@ sbU)
{
	if ((SbCon1() <= 0) || !BankRich() || (ai.frame < gSbGrowAt) || (sbU.circuitDef is null))
		return null;
	const int sbUd = int(sbU.circuitDef.id);
	if (!SbConDef(sbUd))
		return null;
	array<int> sbHave(4, 0);
	array<int> sbFr(4, 0);
	for (int sbD = 1; (sbD <= Catalog::gDefCount) && (sbD < int(gOwnCount.length())); ++sbD) {
		if (gOwnCount[uint(sbD)] <= 0)
			continue;
		const int sbK = SbGrowKind(sbD);
		if (sbK > 0)
			sbHave[uint(sbK)] += gOwnCount[uint(sbD)];
	}
	PlantFrames();
	for (uint sbI = 0; sbI < gPlantFrameDef.length(); ++sbI) {
		const int sbK = SbGrowKind(gPlantFrameDef[sbI]);
		if (sbK > 0)
			++sbFr[uint(sbK)];
	}
	if (sbHave[1] <= 0)
		return null;
	for (uint sbI = 0; sbI < Factory::gFacUnits.length(); ++sbI) {
		CCircuitUnit@ sbF = Factory::gFacUnits[sbI];
		if ((sbF is null) || (sbF.circuitDef is null))
			continue;
		const int sbFd = int(sbF.circuitDef.id);
		if ((SbGrowKind(sbFd) == 1) && !SbRingMet(sbF))
			return null;
	}
	const int sbMax = int(ai.GetTunable("apex_sea_t2yard_max", TUNE_SEA_T2YARD_MAX));
	int sbStage = 0;   // 1 another T2 yard, 2 seaplane platform, 3 naval gantry
	if (sbHave[1] + sbFr[1] < sbMax)
		sbStage = 1;
	else if (sbFr[1] == 0) {
		if (sbHave[2] + sbFr[2] == 0)
			sbStage = 2;
		else if ((sbFr[2] == 0) && (sbHave[3] + sbFr[3] == 0) && !(TeamGantIsHost() && GantFirstHold()))
			sbStage = 3;
	}
	if (sbStage == 0)
		return null;
	CCircuitDef@ sbDef = null;
	const array<int>@ sbB = Catalog::BuildsOf(sbUd);
	for (uint sbI = 0; (sbDef is null) && (sbI < sbB.length()); ++sbI) {
		const int sbD = sbB[sbI];
		if (Catalog::gAvailable[sbD] && (SbGrowKind(sbD) == sbStage))
			@sbDef = Catalog::Def(sbD);
	}
	if ((sbDef is null) || Requests::LiveOfDef(sbDef))
		return null;
	CCircuitUnit@ sbY = OnvYardNear(sbU.GetPos(ai.frame));   // apex-patch (local) 222: a T2 yard, the seaplane platform and the naval gantry anchor at a home yard, not an outpost's (SbYardOf with the switch off)
	if (sbY is null)
		return null;
	const AIFloat3 sbSite = ai.FindBuildSiteNear(sbDef, sbY.GetPos(ai.frame), 700.f);
	if (!OnMap(sbSite))
		return null;
	Want@ sbW = Want();
	sbW.kind = WK_PLANT;
	@sbW.def = sbDef;
	sbW.pos = sbSite;
	sbW.posted = true;
	ValueOf(int(sbDef.id), 1.f, WalkSecTo(sbU, sbSite), Catalog::gBuildPower[sbUd], sbW);
	gSbGrowAt = ai.frame + 20 * SECOND;   // only a want that is returned rests the slot
	AiLog(Factory::T() + "apex: sea-grow t=" + ai.teamId + " def=" + sbDef.GetName() + " why=bank at=" + int(sbSite.x) + ","
		+ int(sbSite.z));
	return sbW;
}

//------------------------------------------------------------------------------
// apex-patch (local) 149 (spec docs/superpowers/specs/2026-12-19-apex-naval-t2-design.md): NAVAL T2 (user 2026-12-19:
// "t2 naval constructions should be built if not already and updated naval mexes and other t2 naval buildings"). A seat
// with a T1 yard and any T2 plant gets a T2 yard (why=seat2); its T2 sea constructors upgrade naval eco first (why=seaup:
// the mex through the existing mex-upgrade path, a T2 naval converter beside T1 floating ones, an underwater fusion beside
// tidals); and a T1 floating converter or tidal is eaten only after its T2 kind stands. Naval kinds are found by NAME.
// ACCEPTED: the by-name lists are today's three sides; a def not in them is not touched. Plot reclaim for room is not held.
//------------------------------------------------------------------------------
const int SEA_UP = 9200;   // spotId of a naval upgrade want, read by the executor

bool SeaT2On()
{
	return ai.GetTunable("apex_sea_t2", TUNE_SEA_T2) > 0.f;
}

// 1 a T1 floating converter, 2 a T2 naval converter, 3 a tidal generator, 4 an underwater fusion, 5 a T2 naval mex, 9 none
array<int> gSeaKind;
int SeaKindOf(int sbD)
{
	if ((sbD < 1) || (sbD > Catalog::gDefCount))
		return 9;
	if (gSeaKind.length() == 0)
		gSeaKind.resize(uint(Catalog::gDefCount + 1));
	if (gSeaKind[uint(sbD)] == 0) {
		int sbR = 9;
		const string sbNm = Catalog::Def(sbD).GetName();
		// apex-patch (local) 261: a converter is found by property, not name (Legion's are legfeconv and leganavaleconv): a
		// non-mobile floater or sub with conversion capacity is kind 1 at the basic tier, else kind 2
		if (!Catalog::gMobile[sbD] && (Catalog::gFloater[sbD] || Catalog::gSub[sbD]) && (Catalog::gConvCapacity[sbD] > 0.f))
			sbR = (ConvFloorTier(sbD) == 1) ? 1 : 2;
		else if ((sbNm == "armfmkr") || (sbNm == "corfmkr") || (sbNm == "legfmkr"))
			sbR = 1;
		else if ((sbNm == "armuwmmm") || (sbNm == "coruwmmm") || (sbNm == "leguwmmm"))
			sbR = 2;
		else if ((sbNm == "armtide") || (sbNm == "cortide") || (sbNm == "legtide"))
			sbR = 3;
		else if ((sbNm == "armuwfus") || (sbNm == "coruwfus") || (sbNm == "leguwfus"))
			sbR = 4;
		else if ((sbNm == "armuwmme") || (sbNm == "coruwmme") || (sbNm == "leguwmme"))
			sbR = 5;
		gSeaKind[uint(sbD)] = sbR;
	}
	return gSeaKind[uint(sbD)];
}

// the capacity a naval def brings: conversion for the converters, energy for the generators
float SeaDefCap(int sbD)
{
	const int sbK = SeaKindOf(sbD);
	if ((sbK == 1) || (sbK == 2))
		return Catalog::gConvCapacity[sbD];
	if ((sbK == 3) || (sbK == 4))
		return Catalog::gMakeE[sbD];
	return 0.f;
}

// completed capacity by kind (finished units only), and the most T1 capacity the seat has stood; once a frame
array<float> gSeaCap(6, 0.f);
array<float> gSeaPeak(6, 0.f);
array<int> gSeaN(6, 0);
int gSeaCapAt = -1;
void SeaCapRefresh()
{
	if (gSeaCapAt == ai.frame)
		return;
	gSeaCapAt = ai.frame;
	for (uint sbK = 0; sbK < 6; ++sbK) {
		gSeaCap[sbK] = 0.f;
		gSeaN[sbK] = 0;
	}
	for (int sbD = 1; (sbD <= Catalog::gDefCount) && (sbD < int(gOwnCount.length())); ++sbD) {
		if (gOwnCount[uint(sbD)] <= 0)
			continue;
		const int sbK = SeaKindOf(sbD);
		if (sbK > 5)
			continue;
		gSeaCap[uint(sbK)] += SeaDefCap(sbD) * float(gOwnCount[uint(sbD)]);
		gSeaN[uint(sbK)] += gOwnCount[uint(sbD)];
	}
	if (gSeaCap[1] > gSeaPeak[1])
		gSeaPeak[1] = gSeaCap[1];
	if (gSeaCap[3] > gSeaPeak[3])
		gSeaPeak[3] = gSeaCap[3];
}

// a T1 floating converter or tidal is held until a completed T2 of its kind covers what has been eaten of the T1s plus this one
// (144's peak rule, by kind)
bool SeaEatHold(int sbD)
{
	if (!SeaT2On())
		return false;
	const int sbK = SeaKindOf(sbD);
	if ((sbK != 1) && (sbK != 3))
		return false;
	if (SeaBatchOn())
		return true;   // apex-patch (local) 262: the ladder builds underwater fusion and tidals on its own, so no T1 floating converter or tidal is eaten on a replacement count
	SeaCapRefresh();
	return !((gSeaPeak[uint(sbK)] - gSeaCap[uint(sbK)] + SeaDefCap(sbD)) <= gSeaCap[uint(sbK + 1)]);
}

int gSeaT2LogAt = 0;
void SeaT2Log()
{
	if (ai.frame < gSeaT2LogAt)
		return;
	gSeaT2LogAt = ai.frame + 60 * SECOND;
	SeaCapRefresh();
	int sbYards = 0;
	for (int sbD = 1; (sbD <= Catalog::gDefCount) && (sbD < int(gOwnCount.length())); ++sbD)
		if ((gOwnCount[uint(sbD)] > 0) && (SbGrowKind(sbD) == 1))
			sbYards += gOwnCount[uint(sbD)];
	int sbCons = 0;
	for (uint sbI = 0; sbI < gWorkers.length(); ++sbI) {
		CCircuitUnit@ sbU = gWorkers[sbI];
		if ((sbU is null) || (sbU.circuitDef is null) || !SbConDef(int(sbU.circuitDef.id)))
			continue;
		if (SbConTier(int(sbU.circuitDef.id)) >= 2)
			++sbCons;
	}
	AiLog(Factory::T() + "apex: sea-t2 t=" + ai.teamId + " yard=" + sbYards + " cons=" + sbCons + " mexup=" + gSeaN[5]
		+ " convup=" + gSeaN[2] + " fusion=" + gSeaN[4]);
}

// part 1: a completed T1 yard, no T2 yard standing or framed and a completed T2 plant of any kind: the side's T2 yard
int gSbT2At = 0;
Want@ SeaT2YardWant(CCircuitUnit@ sbU)
{
	if (!SeaT2On() || (SbCon1() <= 0) || (ai.frame < gSbT2At) || (sbU.circuitDef is null) || MetalShort(0.f))   // apex-patch (local) 149: not while metal is short
		return null;
	const int sbUd = int(sbU.circuitDef.id);
	if (!SbConDef(sbUd))
		return null;
	SeaT2Log();
	int sbY1 = 0;
	int sbY2 = 0;
	bool sbPlant2 = false;
	for (uint sbI = 0; sbI < Factory::gFacUnits.length(); ++sbI) {
		CCircuitUnit@ sbF = Factory::gFacUnits[sbI];
		if ((sbF is null) || (sbF.circuitDef is null))
			continue;
		const int sbFd = int(sbF.circuitDef.id);
		if (PlantTier(sbFd) >= 2)
			sbPlant2 = true;
		if ((PlantClass(sbFd) == PC_WATER) && PlantMakesShips(sbFd)) {
			if (PlantTier(sbFd) >= 2)
				++sbY2;
			else
				++sbY1;
		}
	}
	if ((sbY1 <= 0) || (sbY2 > 0) || !sbPlant2)
		return null;
	PlantFrames();
	for (uint sbI = 0; sbI < gPlantFrameDef.length(); ++sbI)
		if (SbGrowKind(gPlantFrameDef[sbI]) == 1)
			return null;
	CCircuitDef@ sbDef = null;
	const array<int>@ sbB = Catalog::BuildsOf(sbUd);
	for (uint sbI = 0; (sbDef is null) && (sbI < sbB.length()); ++sbI) {
		const int sbD = sbB[sbI];
		if (Catalog::gAvailable[sbD] && (SbGrowKind(sbD) == 1))
			@sbDef = Catalog::Def(sbD);
	}
	if ((sbDef is null) || Requests::LiveOfDef(sbDef))
		return null;
	CCircuitUnit@ sbY = OnvYardNear(sbU.GetPos(ai.frame));   // apex-patch (local) 222: a T2 yard, the seaplane platform and the naval gantry anchor at a home yard, not an outpost's (SbYardOf with the switch off)
	if (sbY is null)
		return null;
	const AIFloat3 sbSite = ai.FindBuildSiteNear(sbDef, sbY.GetPos(ai.frame), 700.f);
	if (!OnMap(sbSite))
		return null;
	Want@ sbW = Want();
	sbW.kind = WK_PLANT;
	@sbW.def = sbDef;
	sbW.pos = sbSite;
	sbW.posted = true;
	ValueOf(int(sbDef.id), 1.f, WalkSecTo(sbU, sbSite), Catalog::gBuildPower[sbUd], sbW);
	gSbT2At = ai.frame + 20 * SECOND;
	AiLog(Factory::T() + "apex: sea-grow t=" + ai.teamId + " def=" + sbDef.GetName() + " why=seat2 at=" + int(sbSite.x) + ","
		+ int(sbSite.z));
	return sbW;
}

// part 3: a T2 sea constructor upgrades naval eco first: a naval mex (the existing upgrade path), then a T2 naval converter
// beside T1 floating ones, then an underwater fusion beside tidals; one at a time, sited within apex_sea_area of the yard
int gSbUpAt = 0;
Want@ SeaUpWant(CCircuitUnit@ sbU)
{
	if (!SeaT2On() || (SbCon1() <= 0) || (sbU.circuitDef is null) || MetalShort(0.f))   // apex-patch (local) 149: not while metal is short
		return null;
	const int sbUd = int(sbU.circuitDef.id);
	if (!SbConDef(sbUd) || (SbConTier(sbUd) < 2))
		return null;
	CCircuitUnit@ sbY = SbYardOf(sbU.GetPos(ai.frame));
	if (sbY is null)
		return null;
	if (ai.frame >= gSbUpAt) {
		gSbUpAt = ai.frame + 5 * SECOND;
		gMuNaval = true;   // the best NAVAL upgrade, not the best of all (a land mex hid it)
		Want@ sbMx = ProposeMexUp(sbU);
		gMuNaval = false;
		if ((sbMx !is null) && (sbMx.kind == WK_MEXUP) && (sbMx.value > 0.f) && (sbMx.def !is null)
			&& (Catalog::gFloater[int(sbMx.def.id)] || Catalog::gSub[int(sbMx.def.id)]))
			return sbMx;
	}
	SeaCapRefresh();
	const array<int>@ sbB = Catalog::BuildsOf(sbUd);
	for (int sbK = 1; sbK <= 3; sbK += 2) {
		if ((gSeaPeak[uint(sbK)] <= 0.f) || (gSeaCap[uint(sbK + 1)] >= gSeaPeak[uint(sbK)]))
			continue;
		CCircuitDef@ sbDef = null;
		for (uint sbI = 0; (sbDef is null) && (sbI < sbB.length()); ++sbI) {
			const int sbD = sbB[sbI];
			if (Catalog::gAvailable[sbD] && (SeaKindOf(sbD) == sbK + 1))
				@sbDef = Catalog::Def(sbD);
		}
		if ((sbDef is null) || Requests::LiveOfDef(sbDef))
			continue;
		const AIFloat3 sbSite = ai.FindBuildSiteNear(sbDef, sbY.GetPos(ai.frame), ai.GetTunable("apex_sea_area", TUNE_SEA_AREA));
		if (!OnMap(sbSite))
			continue;
		const int sbDd = int(sbDef.id);
		const float sbGain = (sbK == 1) ? (Catalog::gConvCapacity[sbDd] * Catalog::gConvRatio[sbDd])
			: (Catalog::gMakeE[sbDd] * EPrice());
		Want@ sbW = Want();
		sbW.kind = WK_CONVERT;
		@sbW.def = sbDef;
		sbW.pos = sbSite;
		sbW.spotId = SEA_UP;
		ValueOf(sbDd, (sbGain > 1.f) ? sbGain : 1.f, WalkSecTo(sbU, sbSite), Catalog::gBuildPower[sbUd], sbW);
		return sbW;
	}
	return null;
}
}  // namespace Market
