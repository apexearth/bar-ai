namespace Market {

// apex-patch (local) 229 (spec docs/superpowers/specs/2026-12-22-apex-outpost-minibase-design.md): OUTPOSTS AS MINI BASES.
//
// User 2026-12-22: "setup outposts to have a radius like the base and grow over time as well, like our base. basically make outposts mini bases,
// and additional builders get built by outpost factories over time to grow it".
//
//   D1 radius     each outpost's area (gOpoR, outpost.as) starts at 1,800 and grows by apex_outpost_r_step (600) up to apex_outpost_r_max (3,600) when its
//                 land site searches keep failing: patch 150's rule (BaseNoteSearch) per slot, at most one step per 2 minutes.
//   D2 ownership  OpoOwnerAt (outpost.as): the nearest slot whose area holds the ground, never ground nearer home.
//   D3 cap        OpoOwnCap: apex_outpost_own_per_plant per finished plant at the outpost + one per radius step, at most apex_outpost_own_max.
//   D4 ordering   OpoConOrder (called from ConOrderForInner): a plant on an outpost's ground below its cap orders the best constructor it makes.
//   D5 joining    OpoNoteOwnBorn (called from UnitFinishedInner): a constructor born on an outpost's ground below the cap joins that crew as its own.
//   D6 no job     OpoOwnIdle (called from OpoCrewList): an own constructor with no job here helps the outpost's plant; it never goes home while the slot lives.
// apex_outpost_r_step 0: every area is 1,800 and ownership has no home tie. apex_outpost_own_per_plant 0: no order, no join. apex_outpost 0 or
// apex_outpost_grow 0 turns all of it off.
//
// ACCEPTED: own constructors are ordered and kept only while the crew split is on (we own an advanced constructor), as every outpost crew is (CrewApply).
// ACCEPTED: a naval outpost's wet yard site (outpost_naval.as) is a fixed place, not a land site: its search does not count toward the radius.

//------------------------------------------------------------------------------
// D1 the per-outpost failure rule
//------------------------------------------------------------------------------
array<int> gOmbSeAt;       // site searches in the last 2 minutes, every outpost: the frame
array<int> gOmbSeSlot;     // ...the outpost
array<bool> gOmbSeFail;    // ...failed
array<int> gOmbFkAt;       // failures counted in the last 2 minutes, one per (outpost, def, ~384 of ground): a stuck want counts once
array<int> gOmbFkSlot;
array<int> gOmbFkDef;
array<float> gOmbFkX;
array<float> gOmbFkZ;

// Forget slot s's search log (a step, or a new outpost in the slot).
void OmbSearchReset(int ombS)
{
	for (int ombI = int(gOmbSeAt.length()) - 1; ombI >= 0; --ombI) {
		if (gOmbSeSlot[uint(ombI)] == ombS) {
			gOmbSeAt.removeAt(uint(ombI));
			gOmbSeSlot.removeAt(uint(ombI));
			gOmbSeFail.removeAt(uint(ombI));
		}
	}
	for (int ombK = int(gOmbFkAt.length()) - 1; ombK >= 0; --ombK) {
		if (gOmbFkSlot[uint(ombK)] == ombS) {
			gOmbFkAt.removeAt(uint(ombK));
			gOmbFkSlot.removeAt(uint(ombK));
			gOmbFkDef.removeAt(uint(ombK));
			gOmbFkX.removeAt(uint(ombK));
			gOmbFkZ.removeAt(uint(ombK));
		}
	}
}

// One land site search at outpost s for def (BaseNoteSearch of patch 150, per slot). A failure counts once per def and ~384 elmo of ground in two
// minutes; a def sited by reach (guns, jammers, shields, radars) is not counted either way. A failure may step the slot's radius.
void OmbNoteSearch(int ombS, int ombDef, const AIFloat3& in ombAt, bool ombOk)
{
	if (!OpoStepOn() || (ombS < 0) || (ombS >= OPO_SLOTS) || !gOpoLive[ombS])
		return;
	if (Catalog::ValidId(ombDef) && (BaseReachR(ombDef) > 0.f))
		return;
	while ((gOmbSeAt.length() > 0) && (ai.frame - gOmbSeAt[0] > 2 * MINUTE)) {
		gOmbSeAt.removeAt(0);
		gOmbSeSlot.removeAt(0);
		gOmbSeFail.removeAt(0);
	}
	if (!ombOk) {
		while ((gOmbFkAt.length() > 0) && (ai.frame - gOmbFkAt[0] > 2 * MINUTE)) {
			gOmbFkAt.removeAt(0);
			gOmbFkSlot.removeAt(0);
			gOmbFkDef.removeAt(0);
			gOmbFkX.removeAt(0);
			gOmbFkZ.removeAt(0);
		}
		const AIFloat3 ombWhere = OnMap(ombAt) ? ombAt : OpoPos(ombS);
		for (uint ombK = 0; ombK < gOmbFkAt.length(); ++ombK) {
			if ((gOmbFkSlot[ombK] != ombS) || (gOmbFkDef[ombK] != ombDef))
				continue;
			const float ombDx = ombWhere.x - gOmbFkX[ombK];
			const float ombDz = ombWhere.z - gOmbFkZ[ombK];
			if (ombDx * ombDx + ombDz * ombDz < 384.f * 384.f)
				return;
		}
		gOmbFkAt.insertLast(ai.frame);
		gOmbFkSlot.insertLast(ombS);
		gOmbFkDef.insertLast(ombDef);
		gOmbFkX.insertLast(ombWhere.x);
		gOmbFkZ.insertLast(ombWhere.z);
	}
	gOmbSeAt.insertLast(ai.frame);
	gOmbSeSlot.insertLast(ombS);
	gOmbSeFail.insertLast(!ombOk);
	if (gOmbSeAt.length() > 4000) {
		gOmbSeAt.removeAt(0);
		gOmbSeSlot.removeAt(0);
		gOmbSeFail.removeAt(0);
	}
	if (ombOk)
		return;
	int ombF = 0;
	int ombN = 0;
	for (uint ombI = 0; ombI < gOmbSeAt.length(); ++ombI) {
		if (gOmbSeSlot[ombI] != ombS)
			continue;
		++ombN;
		if (gOmbSeFail[ombI])
			++ombF;
	}
	float ombMax = ai.GetTunable("apex_outpost_r_max", TUNE_OUTPOST_R_MAX);
	if (ombMax < OPO_WORK_R)
		ombMax = OPO_WORK_R;
	if ((ombF >= int(ai.GetTunable("apex_base_grow_fails", TUNE_BASE_GROW_FAILS))) && (2 * ombF >= ombN)
		&& (ai.frame >= gOpoRRest[ombS]) && (gOpoR[ombS] < ombMax))
		OmbStepR(ombS, " fails=" + ombF + " searches=" + ombN + " why=fail");
}

// One radius step of slot s (the rest, the cap and the trigger are the caller's), logged with info.
void OmbStepR(int ombS, const string &in ombInfo)
{
	float ombMax = ai.GetTunable("apex_outpost_r_max", TUNE_OUTPOST_R_MAX);
	if (ombMax < OPO_WORK_R)
		ombMax = OPO_WORK_R;
	float ombNew = gOpoR[ombS] + ai.GetTunable("apex_outpost_r_step", TUNE_OUTPOST_R_STEP);
	if (ombNew > ombMax)
		ombNew = ombMax;
	gOpoR[ombS] = ombNew;
	++gOpoRSteps[ombS];
	gOpoRRest[ombS] = ai.frame + 2 * MINUTE;
	OmbSearchReset(ombS);
	AiLog(Factory::T() + "apex: outpost-r t=" + ai.teamId + " id=" + gOpoId[ombS] + " r=" + int(ombNew) + ombInfo);
}

// The fullness trigger (30 s outpost tick): finished non-extractor buildings of ours on slot s's ground number apex_outpost_r_full x (steps + 1).
const float OMB_FULL_MIN_M = 40.f;   // apex-patch (local) 229 review 2: a structure cheaper than this (metal) does not count toward fullness

void OmbFullTick()
{
	if (!OpoStepOn() || !OgrOn() || (gOpoAny <= 0))
		return;
	const int ombFull = int(ai.GetTunable("apex_outpost_r_full", TUNE_OUTPOST_R_FULL));
	if (ombFull <= 0)
		return;
	array<int> ombCnt(OPO_SLOTS, 0);
	for (uint ombI = 0; ombI < ComLen(); ++ombI) {
		const int ombD = gComDef[ombI];
		if (!Catalog::ValidId(ombD) || Catalog::gMobile[ombD] || (Catalog::gExtractsM[ombD] > 0.f))
			continue;
		if (Catalog::gCostM[ombD] < OMB_FULL_MIN_M)
			continue;   // apex-patch (local) 229 review 2: walls and dragon teeth are not buildings that fill an outpost
		if ((gComState[ombI] != CS_FINISHED) || ComAbandoned(ombI) || !OnMap(gComPos[ombI]))
			continue;
		const int ombS = OpoOwnerAt(gComPos[ombI]);
		if (ombS >= 0)
			++ombCnt[ombS];
	}
	float ombMax = ai.GetTunable("apex_outpost_r_max", TUNE_OUTPOST_R_MAX);
	if (ombMax < OPO_WORK_R)
		ombMax = OPO_WORK_R;
	for (int ombS = 0; ombS < OPO_SLOTS; ++ombS) {
		if (!gOpoLive[ombS] || (ai.frame < gOpoRRest[ombS]) || (gOpoR[ombS] >= ombMax))
			continue;
		if (ombCnt[ombS] >= ombFull * (gOpoRSteps[ombS] + 1))
			OmbStepR(ombS, " why=full bld=" + ombCnt[ombS]);
	}
}

//------------------------------------------------------------------------------
// D3 the cap, the count and the orders placed
//------------------------------------------------------------------------------
// Own constructors outpost s may keep: per finished plant there and one per radius step, at most apex_outpost_own_max. 0 with the switch off.
int OpoOwnCap(int ombS)
{
	if (!OpoOwnOn() || (ombS < 0) || (ombS >= OPO_SLOTS) || !gOpoLive[ombS])
		return 0;
	int ombCap = int(ai.GetTunable("apex_outpost_own_per_plant", TUNE_OUTPOST_OWN_PER_PLANT)) * OgrPlantsAt(ombS, -1, true) + gOpoRSteps[ombS];
	int ombMax = int(ai.GetTunable("apex_outpost_own_max", TUNE_OUTPOST_OWN_MAX));
	// apex-patch (local) 250: rung 4 of the spill ladder lifts the ceiling while it is open (never lowers it)
	// ACCEPTED: the lift is inert below 5 plants (2 per plant + radius steps stays under 8 until then); it works with the plant cap lift

	if (RungOpen(4)) {
		const int spoOwn = int(ai.GetTunable("apex_spill_outpost_own", TUNE_SPILL_OUTPOST_OWN));
		if (spoOwn > ombMax)
			ombMax = spoOwn;
	}
	if (ombCap > ombMax)
		ombCap = ombMax;
	return (ombCap < 0) ? 0 : ombCap;
}

// Own constructors of outpost s alive now.
int OpoOwnCount(int ombS)
{
	int ombN = 0;
	for (uint ombI = 0; ombI < gWorkers.length(); ++ombI) {
		CCircuitUnit@ ombU = gWorkers[ombI];
		if (OpoIsOwnUnit(ombU) && (gOpoOwn[int(ombU.id)] == ombS + 1))
			++ombN;
	}
	return ombN;
}

array<int> gOmbOrdAt;     // orders placed for an outpost's own constructor and not yet finished: the frame
array<int> gOmbOrdSlot;   // ...and the outpost
array<bool> gOmbOrdWalk;  // ...the def ordered walks (is not a flyer)
array<bool> gOmbOrdCeil;  // ...the def ordered reaches the ceiling
const int OMB_ORD_PEND = 240 * SECOND;   // an order not seen finished is forgotten after this (a lab's queue and the walk can take minutes)
array<int> gOmbConLogAt(OPO_SLOTS, 0);

void OmbOrdPrune()
{
	for (int ombI = int(gOmbOrdAt.length()) - 1; ombI >= 0; --ombI) {
		if (ai.frame - gOmbOrdAt[uint(ombI)] >= OMB_ORD_PEND) {
			gOmbOrdAt.removeAt(uint(ombI));
			gOmbOrdSlot.removeAt(uint(ombI));
			gOmbOrdWalk.removeAt(uint(ombI));
			gOmbOrdCeil.removeAt(uint(ombI));
		}
	}
}

// Forget every order of slot s (a new outpost in the slot, or it ended).
void OmbOrdPurge(int ombS)
{
	for (int ombI = int(gOmbOrdSlot.length()) - 1; ombI >= 0; --ombI) {
		if (gOmbOrdSlot[uint(ombI)] == ombS) {
			gOmbOrdAt.removeAt(uint(ombI));
			gOmbOrdSlot.removeAt(uint(ombI));
			gOmbOrdWalk.removeAt(uint(ombI));
			gOmbOrdCeil.removeAt(uint(ombI));
		}
	}
}

int OpoOwnOrdered(int ombS)
{
	OmbOrdPrune();
	int ombN = 0;
	for (uint ombI = 0; ombI < gOmbOrdSlot.length(); ++ombI) {
		if (gOmbOrdSlot[ombI] == ombS)
			++ombN;
	}
	return ombN;
}

// Own-constructor orders in flight for every outpost (home's in-flight count leaves them out).
int OpoOwnOrderedTotal()
{
	if (!OpoOwnOn() || (gOpoAny <= 0))
		return 0;
	OmbOrdPrune();
	return int(gOmbOrdAt.length());
}

// ...of which walkers (ConsWalking's in-flight count).
int OpoOwnOrderedWalk()
{
	if (!OpoOwnOn() || (gOpoAny <= 0))
		return 0;
	OmbOrdPrune();
	int ombN = 0;
	for (uint ombI = 0; ombI < gOmbOrdWalk.length(); ++ombI) {
		if (gOmbOrdWalk[ombI])
			++ombN;
	}
	return ombN;
}

// ...of which reach the ceiling (home's advanced-hand floor leaves them out).
int OpoOwnOrderedCeil()
{
	if (!OpoOwnOn() || (gOpoAny <= 0))
		return 0;
	OmbOrdPrune();
	int ombN = 0;
	for (uint ombI = 0; ombI < gOmbOrdCeil.length(); ++ombI) {
		if (gOmbOrdCeil[ombI])
			++ombN;
	}
	return ombN;
}

// Own constructors alive that reach the ceiling.
int OpoOwnCeilTotal()
{
	if (!OpoOwnOn() || (gOpoAny <= 0))
		return 0;
	int ombN = 0;
	for (uint ombI = 0; ombI < gWorkers.length(); ++ombI) {
		CCircuitUnit@ ombU = gWorkers[ombI];
		if (OpoIsOwnUnit(ombU) && ReachesCeiling(int(ombU.circuitDef.id)))
			++ombN;
	}
	return ombN;
}

// Own constructors alive that walk (ConsWalking's count).
int OpoOwnWalking()
{
	if (!OpoOwnOn() || (gOpoAny <= 0))
		return 0;
	int ombN = 0;
	for (uint ombI = 0; ombI < gWorkers.length(); ++ombI) {
		CCircuitUnit@ ombU = gWorkers[ombI];
		if (OpoIsOwnUnit(ombU) && !Catalog::gFlyer[int(ombU.circuitDef.id)])
			++ombN;
	}
	return ombN;
}

// The oldest order of slot s is finished (or given up).
void OmbOrdRetire(int ombS)
{
	for (uint ombI = 0; ombI < gOmbOrdSlot.length(); ++ombI) {
		if (gOmbOrdSlot[ombI] == ombS) {
			gOmbOrdAt.removeAt(ombI);
			gOmbOrdSlot.removeAt(ombI);
			gOmbOrdWalk.removeAt(ombI);
			gOmbOrdCeil.removeAt(ombI);
			return;
		}
	}
}

//------------------------------------------------------------------------------
// D4 ordering
//------------------------------------------------------------------------------
// The constructor plant fac makes for its outpost, or null: fac stands on slot s's ground, s is below its own cap (counting orders in flight) and the plant
// makes a hand. The best one by the bot's own hand value (HandValue), a ceiling-reaching one first at a tech 2 outpost.
CCircuitDef@ OpoConOrder(CCircuitUnit@ ombFac)
{
	if (!OpoOwnOn() || !OgrOn() || (gOpoAny <= 0) || (ombFac is null) || (ombFac.circuitDef is null) || !CrewSplitOn())
		return null;
	const int ombS = OpoOwnerAt(ombFac.GetPos(ai.frame));
	if (ombS < 0)
		return null;
	const int ombCap = OpoOwnCap(ombS);
	const int ombOwn = OpoOwnCount(ombS);
	const int ombOrd = OpoOwnOrdered(ombS);
	if (ombOwn + ombOrd >= ombCap)
		return null;
	const array<int>@ ombB = Catalog::BuildsOf(int(ombFac.circuitDef.id));
	int ombPick = -1;
	float ombBv = -1.f;
	bool ombPickCeil = false;
	for (uint ombI = 0; ombI < ombB.length(); ++ombI) {
		const int ombD = ombB[ombI];
		if (!Catalog::ValidId(ombD) || !Catalog::gAvailable[ombD] || !Catalog::gMobile[ombD] || !Catalog::gBuilder[ombD]
			|| Catalog::Def(ombD).IsRoleAny(Unit::Role::COMM.mask) || IsAssistDef(ombD) || ConPoolFull(ombD) || !BuildsExtractor(ombD))
			continue;
		const float ombV = HandValue(ombD);
		if (ombV <= 0.f)
			continue;
		const bool ombCeil = (gOpoTech[ombS] >= 2) && ReachesCeiling(ombD);
		if ((ombPick < 0) || (ombCeil && !ombPickCeil) || ((ombCeil == ombPickCeil) && (ombV > ombBv))) {
			ombPick = ombD;
			ombBv = ombV;
			ombPickCeil = ombCeil;
		}
	}
	if (ombPick < 0)
		return null;
	gOmbOrdAt.insertLast(ai.frame);
	gOmbOrdSlot.insertLast(ombS);
	gOmbOrdWalk.insertLast(!Catalog::gFlyer[ombPick]);
	gOmbOrdCeil.insertLast(ReachesCeiling(ombPick));
	if (ai.frame >= gOmbConLogAt[ombS]) {
		gOmbConLogAt[ombS] = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: outpost-con t=" + ai.teamId + " id=" + gOpoId[ombS] + " def=" + Catalog::Def(ombPick).GetName()
			+ " own=" + ombOwn + " ordered=" + (ombOrd + 1) + " cap=" + ombCap);
	}
	return Catalog::Def(ombPick);
}

//------------------------------------------------------------------------------
// D5 joining at birth
//------------------------------------------------------------------------------
// A unit finished: a constructor born on slot s's ground, with s below its cap, becomes that outpost's own.
void OpoNoteOwnBorn(CCircuitUnit@ ombU)
{
	if (!OpoOwnOn() || !OgrOn() || (gOpoAny <= 0) || (ombU is null) || (ombU.circuitDef is null) || !CrewSplitOn())
		return;
	const int ombId = int(ombU.id);
	const int ombD = int(ombU.circuitDef.id);
	if ((ombId < 0) || (ombId >= int(gOpoOwn.length())) || (ombId >= int(gCrewOf.length())) || !Catalog::ValidId(ombD))
		return;
	if (!Catalog::gMobile[ombD] || !Catalog::gBuilder[ombD] || (Catalog::gBuildPower[ombD] <= 0.f)
		|| ombU.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || IsAssistDef(ombD) || !BuildsExtractor(ombD))   // apex-patch (local) 229 review: the order's filter, so no rez bots
		return;
	if (OpoIsOwnUnit(ombU))
		return;
	const AIFloat3 ombAt = ombU.GetPos(ai.frame);
	const int ombS = OpoOwnerAt(ombAt);
	if (ombS < 0)
		return;
	if (gOpoIsle[ombS] && !OpoIsleReach(ombU, ombS)) {
		OmbOrdRetire(ombS);   // apex-patch (local) 229 review: the order is spent
		return;
	}
	const int ombCap = OpoOwnCap(ombS);
	const int ombOwn = OpoOwnCount(ombS);
	if (ombOwn >= ombCap) {
		OmbOrdRetire(ombS);   // apex-patch (local) 229 review 2: a constructor finished on its ground at the cap spends the order all the same
		return;
	}
	gCrewOf[ombId] = OPO_CREW0 + ombS;
	gOpoOwn[ombId] = ombS + 1;
	gOpoOwnTotAt = -1;
	OmbOrdRetire(ombS);
	AiLog(Factory::T() + "apex: outpost t=" + ai.teamId + " ev=own id=" + gOpoId[ombS] + " unit=" + ombId + " own=" + (ombOwn + 1) + " cap=" + ombCap);
}

//------------------------------------------------------------------------------
// D6 no job at the outpost
//------------------------------------------------------------------------------
// An own constructor whose list holds no job of its outpost: its list becomes one assist want on the outpost's plant nearest the centre (the
// ordinary assist executor guards it); with no plant the list stays empty and the hand stays where it is (it is not released).
void OpoOwnIdle(CCircuitUnit@ ombU, int ombS, array<Want@>@ ombRanked)
{
	ombRanked.resize(0);
	const AIFloat3 ombC = OpoPos(ombS);
	CCircuitUnit@ ombPlant = null;
	float ombBd = 1e30f;
	for (uint ombI = 0; ombI < Factory::gFacUnits.length(); ++ombI) {
		CCircuitUnit@ ombF = Factory::gFacUnits[ombI];
		if ((ombF is null) || (ombF.circuitDef is null))
			continue;
		const AIFloat3 ombP = ombF.GetPos(ai.frame);
		if (OpoOwnerAt(ombP) != ombS)
			continue;
		const float ombD = ombP.distance2D(ombC);
		if (ombD < ombBd) {
			ombBd = ombD;
			@ombPlant = ombF;
		}
	}
	if (ombPlant is null)
		return;
	Want@ ombW = Want();
	ombW.kind = WK_ASSIST;
	ombW.pos = ombPlant.GetPos(ai.frame);
	ombW.spotId = int(ombPlant.id);
	ombW.gain = 1.f;
	ombW.mCost = 1.f;
	ombW.tCost = 1.f;
	ombW.value = 0.5f;
	@gAssistTarget = ombPlant;
	gAssistTargetId = ombPlant.id;
	gAssistGuardS = 60;
	ombRanked.insertLast(ombW);
}

}  // namespace Market
