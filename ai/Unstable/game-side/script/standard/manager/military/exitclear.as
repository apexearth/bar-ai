namespace Military {

// apex-patch (local) 194: A BUILDING IN A FACTORY'S EXIT IS CLEARED, NOT JUST ASKED ABOUT. 2026-12-20 Isthmus: seat 1's
// solar rose in seat 5's gantry exit. Seat 5 asked for it every 4-6 s from 11.4 min; seat 1 sent one constructor to eat it
// while another finished it, then refused the job on a path mark and outbid it with turrets and extractors until 16.2 min,
// and the gantry's units stood inside from 14.9. Now the owner, on the ask: drops its own order if the building is still a
// frame, so nobody builds what another eats; and once the building has been in the way apex_exit_clear_s, sends its nearest
// constructor and holds him there until it is gone. One building and one hand at a time a bot; its own buildings in its own
// exits go the same way, its turrets first.
// ACCEPTED: an order in a teammate's exit that has no frame yet is not seen (only standing units are tested against the
// exit paths), so it is dropped a few seconds after its frame appears, not before.
array<int> gExbId;       // a building of ours in a factory's exit
array<int> gExbFirst;    // ...first frame it was named
array<int> gExbLast;     // ...last frame it was named
array<int> gExbRest;     // ...no hand is sent before this frame
array<int> gExbStrike;   // ...hands that left it unfinished
int gExbTgt = 0;         // the one being cleared, 0 none
int gExbHand = 0;
int gExbSince = 0;
IUnitTask@ gExbTask = null;
int gExbSent = 0, gExbGone = 0, gExbDropped = 0;
const int EXB_FORGET = 40 * SECOND;    // the yard watch names one every 20-30 s
const int EXB_HOLD = 90 * SECOND;      // a hand that has not cleared it by then is let go
const int EXB_REST = 20 * SECOND;
const float EXB_WALK_S = 60.f;         // no hand is called from further than this
const float EXB_MAX_M = 1000.f;        // [metal] a dearer building stays the reclaim market's to price

bool ExbOn()
{
	return ai.GetTunable("apex_exit_clear_s", TUNE_EXIT_CLEAR_S) > 0.f;
}

int ExbFind(int exbId)
{
	for (uint exbI = 0; exbI < gExbId.length(); ++exbI) {
		if (gExbId[exbI] == exbId)
			return int(exbI);
	}
	return -1;
}

// Never a plant, an extractor, a geo or a dear building; a defence not while the enemy is at it.
bool ExbEligible(CCircuitUnit@ exbB)
{
	if ((exbB is null) || (exbB.circuitDef is null))
		return false;
	const int exbD = int(exbB.circuitDef.id);
	if (Catalog::gMobile[exbD] || (Catalog::gBuildsList[exbD].length() > 0) || (Catalog::gExtractsM[exbD] > 0.f)
		|| Catalog::gNeedGeo[exbD] || (Catalog::gCostM[exbD] > EXB_MAX_M))
		return false;
	return (Market::ProtClassOf(exbD) < 0) || !Builder::SiteHot(exbB.GetPos(ai.frame));
}

// A building of ours is in a factory's exit, ours or a teammate's. exbTurrets: our turrets that were just put on eating it;
// they get a head start on the hand.
void ExbNote(CCircuitUnit@ exbB, int exbTurrets)
{
	if (!ExbOn() || !ExbEligible(exbB))
		return;
	const int exbId = int(exbB.id);
	int exbAt = ExbFind(exbId);
	if (exbAt >= 0) {
		gExbLast[uint(exbAt)] = ai.frame;
	} else {
		exbAt = int(gExbId.length());
		gExbId.insertLast(exbId);
		gExbFirst.insertLast(ai.frame);
		gExbLast.insertLast(ai.frame);
		gExbRest.insertLast(0);
		gExbStrike.insertLast(0);
	}
	if (exbTurrets > 0)
		gExbRest[uint(exbAt)] = ai.frame + EXB_REST;
	// still a frame: the order raising it goes first. Gathered, then aborted: an Abort can re-elect into gLive.
	array<IUnitTask@> exbDrop;
	for (uint exbI = 0; exbI < Requests::gLive.length(); ++exbI) {
		IUnitTask@ exbT = Requests::gLive[exbI];
		if ((exbT is null) || exbT.IsDead() || (exbT.buildDef is null))
			continue;
		CCircuitUnit@ exbF = exbT.target;
		if ((exbF !is null) && (int(exbF.id) == exbId))
			exbDrop.insertLast(exbT);
	}
	for (uint exbI = 0; exbI < exbDrop.length(); ++exbI) {
		if (exbDrop[exbI].IsDead())
			continue;
		++gExbDropped;
		const AIFloat3 exbP = exbB.GetPos(ai.frame);
		AiLog(Factory::T() + "apex: exit-clear t=" + ai.teamId + " ev=drop-order " + exbB.circuitDef.GetName() + " #" + exbId
			+ " at=" + int(exbP.x) + "," + int(exbP.z) + " n=" + gExbDropped);
		Requests::gReleasing = true;   // a release, not a failed site
		exbDrop[exbI].Abort();
		Requests::gReleasing = false;
		gExbFirst[uint(exbAt)] = ai.frame - 60 * SECOND;   // its crew stands there free: the next tick sends one, no wait
	}
}

// Is this building one a factory is waiting on? The reclaim market skips its path marks for it.
bool ExbNamed(int exbId)
{
	return ExbOn() && (ExbFind(exbId) >= 0);
}

void ExbEnd(const string& in exbWhy)
{
	AiLog(Factory::T() + "apex: exit-clear t=" + ai.teamId + " ev=" + exbWhy + " #" + gExbTgt + " hand=#" + gExbHand
		+ " s=" + ((ai.frame - gExbSince) / SECOND) + " sent=" + gExbSent + " gone=" + gExbGone);
	Market::NoteReclaimClaim(Id(gExbTgt), Id(gExbHand), ai.frame);   // the market may offer it again
	gExbTgt = 0;
	gExbHand = 0;
	@gExbTask = null;
}

// The hand's own election hands him the same job back until the building is gone.
IUnitTask@ ExbKeep(CCircuitUnit@ exbU)
{
	if ((gExbHand == 0) || (int(exbU.id) != gExbHand) || (gExbTask is null) || gExbTask.IsDead())
		return null;
	CCircuitUnit@ exbB = ai.GetTeamUnit(Id(gExbTgt));
	if ((exbB is null) || Builder::SiteHot(exbB.GetPos(ai.frame)))
		return null;
	return gExbTask;
}

// The constructor who is there soonest. One with a building to raise counts 20 s further off; one raising a plant is left.
CCircuitUnit@ ExbPick(CCircuitUnit@ exbB)
{
	const AIFloat3 exbP = exbB.GetPos(ai.frame);
	CCircuitUnit@ exbBest = null;
	float exbBestS = EXB_WALK_S;
	for (uint exbI = 0; exbI < Market::gWorkers.length(); ++exbI) {
		CCircuitUnit@ exbW = Market::gWorkers[exbI];
		if ((exbW is null) || (exbW.circuitDef is null) || exbW.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
			continue;
		const int exbWd = int(exbW.circuitDef.id);
		const int exbWu = int(exbW.id);
		if ((exbWu < 0) || (exbWu >= int(Market::gIncGun.length())) || Catalog::gRezzer[exbWd]
			|| (Catalog::gSpeed[exbWd] <= 1.f) || (Market::gGiftWalkTill[exbWu] >= 0))
			continue;
		IUnitTask@ exbT = exbW.task;
		float exbS = 0.f;
		if ((exbT !is null) && (exbT.GetType() == Task::Type::BUILDER)) {
			if (Market::gIncGun[exbWu] && (Market::gIncTask[exbWu] is exbT))
				continue;   // a gun an emergency ordered
			if ((exbT.buildDef !is null) && (Catalog::gBuildsList[int(exbT.buildDef.id)].length() > 0))
				continue;
			CCircuitUnit@ exbOn2 = exbT.target;
			if ((exbOn2 !is null) && (exbOn2.circuitDef !is null) && !Catalog::gMobile[int(exbOn2.circuitDef.id)]
				&& (Catalog::gBuildsList[int(exbOn2.circuitDef.id)].length() > 0))
				continue;   // a guard on a plant or its frame
			if ((exbT.buildDef !is null) || (exbOn2 !is null))
				exbS = 20.f;
		} else if ((exbT !is null) && (exbT.GetType() != Task::Type::IDLE)) {
			continue;   // in retreat, or the player's
		}
		const AIFloat3 exbAt = exbW.GetPos(ai.frame);
		exbS += exbAt.distance2D(exbP) / Catalog::gSpeed[exbWd];
		if ((exbS >= exbBestS) || !ai.CanDefReachAt(Catalog::Def(exbWd), exbAt, exbP, Catalog::gBuildDist[exbWd]))
			continue;
		exbBestS = exbS;
		@exbBest = exbW;
	}
	return exbBest;
}

void ExbTick()
{
	if (!ExbOn())
		return;
	for (int exbI = int(gExbId.length()) - 1; exbI >= 0; --exbI) {
		const uint exbJ = uint(exbI);
		const bool exbDead = ai.GetTeamUnit(Id(gExbId[exbJ])) is null;
		if (!exbDead && (ai.frame - gExbLast[exbJ] <= EXB_FORGET))
			continue;
		if (gExbId[exbJ] == gExbTgt) {
			if (exbDead)
				++gExbGone;
			ExbEnd(exbDead ? "gone" : "unasked");
		}
		gExbId.removeAt(exbJ);
		gExbFirst.removeAt(exbJ);
		gExbLast.removeAt(exbJ);
		gExbRest.removeAt(exbJ);
		gExbStrike.removeAt(exbJ);
	}
	if (gExbTgt != 0) {
		const int exbK = ExbFind(gExbTgt);
		CCircuitUnit@ exbH = ai.GetTeamUnit(Id(gExbHand));
		string exbWhy = "";
		if (exbH is null)
			exbWhy = "hand-lost";
		else if ((gExbTask is null) || gExbTask.IsDead() || !(exbH.task is gExbTask))
			exbWhy = "hand-left";
		else if (ai.frame - gExbSince > EXB_HOLD)
			exbWhy = "too-long";
		if (exbWhy == "")
			return;
		if (exbK >= 0) {
			++gExbStrike[uint(exbK)];
			const bool exbTired = (exbWhy == "too-long") || (gExbStrike[uint(exbK)] >= 3);
			gExbRest[uint(exbK)] = ai.frame + (exbTired ? (3 * EXB_REST) : (EXB_REST / 4));
		}
		IUnitTask@ exbDone = gExbTask;
		ExbEnd(exbWhy);
		if ((exbWhy == "too-long") && (exbDone !is null))
			exbDone.Abort();   // he is let go
		return;
	}
	const int exbWait = int(ai.GetTunable("apex_exit_clear_s", TUNE_EXIT_CLEAR_S) * float(SECOND));
	int exbOld = -1;
	for (uint exbI = 0; exbI < gExbId.length(); ++exbI) {
		if ((ai.frame < gExbRest[exbI]) || (ai.frame - gExbFirst[exbI] < exbWait))
			continue;
		if ((exbOld < 0) || (gExbFirst[exbI] < gExbFirst[uint(exbOld)]))
			exbOld = int(exbI);
	}
	if (exbOld < 0)
		return;
	const uint exbO = uint(exbOld);
	gExbRest[exbO] = ai.frame + EXB_REST;   // a miss below lets the next one have its turn
	CCircuitUnit@ exbB = ai.GetTeamUnit(Id(gExbId[exbO]));
	if ((exbB is null) || (exbB.circuitDef is null) || Market::GantryKept(exbB))
		return;
	const AIFloat3 exbP = exbB.GetPos(ai.frame);
	if (!OnMap(exbP) || Builder::SiteHot(exbP))
		return;
	CCircuitUnit@ exbU = ExbPick(exbB);
	if (exbU is null)
		return;
	IUnitTask@ exbNew = aiBuilderMgr.Enqueue(TaskB::Reclaim(Task::Priority::HIGH, exbB));
	if (exbNew is null)
		return;
	Market::DrsOffJob(int(exbU.id));   // apex-patch (local) 201: taken off whatever it was on, on purpose
	aiBuilderMgr.AssignTask(exbU, exbNew);
	if (!(exbU.task is exbNew))
		return;   // the job is open in the pool; tried again after the rest
	const int exbUid = int(exbU.id);
	gExbTgt = gExbId[exbO];
	gExbHand = exbUid;
	gExbSince = ai.frame;
	@gExbTask = exbNew;
	++gExbSent;
	Market::NoteReclaimClaim(exbB.id, exbU.id, ai.frame + EXB_HOLD, exbB, exbP);
	AiLog(Factory::T() + "apex: exit-clear t=" + ai.teamId + " ev=send " + exbU.circuitDef.GetName() + " #" + exbUid
		+ " to " + exbB.circuitDef.GetName() + " #" + gExbTgt + " at=" + int(exbP.x) + "," + int(exbP.z)
		+ " d=" + int(exbU.GetPos(ai.frame).distance2D(exbP)) + " waited=" + ((ai.frame - gExbFirst[exbO]) / SECOND));
}

}  // namespace Military
