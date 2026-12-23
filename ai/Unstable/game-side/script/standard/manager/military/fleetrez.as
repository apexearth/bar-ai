namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 189 D6: RESURRECTION SUBS WORK FOR THE FLEET (user 2026-12-20: "add resurrection subs concept where they
// like res bots, either res dead ships when safe, or reclaim if enemy too close"). Every resurrection boat of a bot that has
// a fleet in its sea leaves the land rules (medic split, idle station) and works the sea: it stands 400 behind the fleet's
// middle (at the defend place while the fleet is there), and takes the wrecks of both sides within 2,000 of the middle or of
// our yards, the richest first. The verdict at a wreck reads the known armed enemies, each with its range:
//   a gun that can hit a submarine reaches it -> leave;   any gun reaches it, or would within 1,000 -> reclaim;
//   otherwise -> raise;   a wreck that cannot be raised (rubble) is reclaimed.
// Every 2 s a held job is judged again: a raise turns into a reclaim when an enemy comes close, and the sub leaves when the
// wreck can be hit (a hit on the sub itself is the flee rule's: it leaves as it does on land). Up to four subs raise one
// ship. Order of work: commander rescue (168), raise, repair a fleet ship under 80%, reclaim, stand by. The new ship is a
// fleet ship, so a sub repairs it to 80% while the place is safe. Boats do not count as strength.
// ACCEPTED: a resurrection broken off returns nothing; the raised/eaten counts are taken when a job ends and are rough; the
// wreck probes may find land wrecks near the shore first (the sea test drops them, so a probe can come up empty).
//------------------------------------------------------------------------------
const int FZ_RAISE = 1;
const int FZ_RECLAIM = 2;
const int FZ_REPAIR = 3;
const int FZ_HOLD = 4;
const float FZ_NEAR_R = 2000.f;    // wrecks within this of the fleet's middle or one of our yards
const float FZ_FAR_MARGIN = 1000.f;
const int FZ_CREW = 4;             // subs on one ship
const uint FZ_CAND_CAP = 8;
const int FZ_LEAVE_S = 20;
const float FZ_BEHIND = 400.f;
const int FZ_PROBE_S = 4;
// apex-patch (local) 189 (review)
const float FZ_PROBE_R = 450.f;    // each wreck probe asks this far round its point (was 900): a rich land wreck hides fewer water ones
const float FZ_PROBE_GAP = 600.f;  // sea-point probes are at least this far from one another
const uint FZ_PROBE_N = 12;
const float FZ_HOLD_R = 200.f;     // a boat this near its stand is there
const int FZ_ELECT_S = 2;          // an idle boat runs the election this often

class FzJob {
	int sub = 0;
	IUnitTask@ task;
	int kind = 0;
	AIFloat3 at;
	int tgt = -1;                  // the ship under repair
	int since = 0;
}

array<FzJob@> gFzJobs;
array<AIFloat3> gFzCandPos;        // wrecks the fleet's boats can work, richest first
array<float> gFzCandM;
array<bool> gFzCandRez;            // it can be raised (not rubble)
int gFzRefAt = -999999;
array<int> gFzLeave(32001, 0);     // frame until which a boat keeps away from where it was hit
array<int> gFzElAt(32001, 0);      // frame before which an idle boat does not run the election again
int gFzRaised = 0;
int gFzEaten = 0;
int gFzLeft = 0;
int gFzChanged = 0;
int gFzLogAt = 0;
array<int> gFzBoatDefs;
int gFzDefCount = -1;
int gFzBoats = 0;
bool gFzShort = false;

bool FlzOn()
{
	return (ai.GetTunable("apex_fleet_rez", TUNE_FLEET_REZ) > 0.f) && FlOn() && gFlAnchorOk;
}

// a boat that raises and eats wrecks
bool FzBoat(int fzD)
{
	return Catalog::ValidId(fzD) && Catalog::gRezzer[fzD] && Catalog::gMobile[fzD] && !Catalog::gFlyer[fzD]
		&& (Catalog::gFloater[fzD] || Catalog::gSub[fzD]);
}

// the boats the fleet wants: none under 5 warships, 2 from 5, one more for every 10 ships, 6 at most
int FlzWantN()
{
	if (gFlNWar < 5)
		return 0;
	int fzW = 2 + gFlNWar / 10;
	if (fzW > 6)
		fzW = 6;
	return fzW;
}

// production asks: is the fleet short of boats, with room under the rez limit
bool FlzShort()
{
	return gFzShort;
}

// this boat works for the fleet: it has a fleet to work for and is in its sea
bool FlzMine(CCircuitUnit@ fzU)
{
	if ((fzU is null) || (fzU.circuitDef is null) || !FzBoat(int(fzU.circuitDef.id)))
		return false;
	if ((gFlNWar <= 0) || !FlzOn() || !Builder::IsRezzer(fzU))
		return false;
	const AIFloat3 fzP = fzU.GetPos(ai.frame);
	return OnMap(fzP) && (FlSeaOf(fzP, true) == 1);
}

// 0 leave (a gun that hits a sub reaches the place), 1 reclaim (a gun reaches it or would within 1,000), 2 raise
int FlzVerdict(const AIFloat3& in fzP)
{
	int fzV = 2;
	for (uint fzI = 0; fzI < gFlGnDef.length(); ++fzI) {
		const int fzD = gFlGnDef[fzI];
		const float fzGap = gFlGnPos[fzI].distance2D(fzP) - Catalog::gMaxRange[fzD];
		if (fzGap <= 0.f) {
			if (Catalog::gWaterT[fzD] > 0.01f)
				return 0;
			fzV = 1;
		} else if (fzGap < FZ_FAR_MARGIN) {
			fzV = 1;
		}
	}
	return fzV;
}

// is a place within reach of the fleet's middle or one of our yards
bool FzNearFleet(const AIFloat3& in fzP)
{
	if (gFlMidOk && (gFlMid.distance2D(fzP) <= FZ_NEAR_R))
		return true;
	for (uint fzI = 0; fzI < gFlYardPos.length(); ++fzI)
		if (gFlYardPos[fzI].distance2D(fzP) <= FZ_NEAR_R)
			return true;
	return false;
}

void FzCandAdd(const AIFloat3& in fzP, bool fzRez)
{
	if (!OnMap(fzP) || !FzNearFleet(fzP) || (ai.GetElevationAt(fzP) >= 0.f) || (FlSeaOf(fzP, true) != 1))
		return;
	for (uint fzI = 0; fzI < gFzCandPos.length(); ++fzI) {
		if (gFzCandPos[fzI].distance2D(fzP) <= 100.f) {
			if (fzRez)
				gFzCandRez[fzI] = true;
			return;
		}
	}
	const float fzM = ai.GetWreckValueAt(fzP, 96.f);
	if (fzM <= 0.f)
		return;
	uint fzAt = 0;
	while ((fzAt < gFzCandM.length()) && (gFzCandM[fzAt] >= fzM))
		++fzAt;
	if (fzAt >= FZ_CAND_CAP)
		return;
	gFzCandPos.insertAt(fzAt, fzP);
	gFzCandM.insertAt(fzAt, fzM);
	gFzCandRez.insertAt(fzAt, fzRez);
	if (gFzCandPos.length() > FZ_CAND_CAP) {
		gFzCandPos.removeLast();
		gFzCandM.removeLast();
		gFzCandRez.removeLast();
	}
}

// every 4 s: the richest wrecks around the middle and the yards (a few probes, 900 apart, the engine's own wreck query)
void FlzRefresh()
{
	if (ai.frame < gFzRefAt)
		return;
	gFzRefAt = ai.frame + FZ_PROBE_S * SECOND;
	gFzCandPos.resize(0);
	gFzCandM.resize(0);
	gFzCandRez.resize(0);
	array<AIFloat3> fzPr;
	if (gFlMidOk)
		fzPr.insertLast(gFlMid);
	for (uint fzY = 0; (fzY < gFlYardPos.length()) && (fzY < 3); ++fzY)
		fzPr.insertLast(gFlYardPos[fzY]);
	for (uint fzP = 0; (fzP < gFlPt.length()) && (fzPr.length() < FZ_PROBE_N); ++fzP) {
		if (!FzNearFleet(gFlPt[fzP]))   // within 2,000 of the middle or one of our yards
			continue;
		bool fzFar = true;
		for (uint fzQ = 0; fzFar && (fzQ < fzPr.length()); ++fzQ)
			fzFar = (fzPr[fzQ].distance2D(gFlPt[fzP]) >= FZ_PROBE_GAP);
		if (fzFar)
			fzPr.insertLast(gFlPt[fzP]);
	}
	// apex-patch (local) 189 (review): more probes with a smaller radius; the engine's query answers the richest wreck in the circle
	// whatever lies under it, so a rich land wreck near the shore hid every water wreck within 900 of the probe. It has no way to ask
	// for "the next one below", so the circle is made small instead. The cost is the same order: 12 probes, 2 queries each, every 4 s.
	for (uint fzK = 0; fzK < fzPr.length(); ++fzK) {
		const AIFloat3 fzRezAt = Builder::BestRezAt(fzPr[fzK], FZ_PROBE_R, Builder::WRECK_MIN);
		if (fzRezAt.x >= 0.f)
			FzCandAdd(fzRezAt, true);
		const AIFloat3 fzAnyAt = Builder::BestWreckAt(fzPr[fzK], FZ_PROBE_R, Builder::WRECK_MIN);
		if (fzAnyAt.x >= 0.f)
			FzCandAdd(fzAnyAt, false);
	}
}

FzJob@ FzJobOf(int fzId)
{
	for (uint fzI = 0; fzI < gFzJobs.length(); ++fzI)
		if (gFzJobs[fzI].sub == fzId)
			return gFzJobs[fzI];
	return null;
}

void FzDrop(int fzId)
{
	for (uint fzI = 0; fzI < gFzJobs.length(); ++fzI) {
		if (gFzJobs[fzI].sub == fzId) {
			gFzJobs.removeAt(fzI);
			return;
		}
	}
}

void FzTrack(int fzId, IUnitTask@ fzT, int fzKind, const AIFloat3& in fzAt, int fzTgt)
{
	FzDrop(fzId);
	FzJob@ fzJ = FzJob();
	fzJ.sub = fzId;
	@fzJ.task = fzT;
	fzJ.kind = fzKind;
	fzJ.at = fzAt;
	fzJ.tgt = fzTgt;
	fzJ.since = ai.frame;
	gFzJobs.insertLast(fzJ);
}

// the task the subs on a raise at a place share (null when none), and how many they are (apex-patch (local) 189 (review): the task
// is returned and the count goes out by int &out, as ChProbe does in comdecide.as:905; the first form had a handle in an out parameter)
IUnitTask@ FzCrew(const AIFloat3& in fzP, int &out fzN)
{
	IUnitTask@ fzT = null;
	fzN = 0;
	for (uint fzI = 0; fzI < gFzJobs.length(); ++fzI) {
		FzJob@ fzJ = gFzJobs[fzI];
		if ((fzJ.kind != FZ_RAISE) || (fzJ.task is null) || fzJ.task.IsDead() || (fzJ.at.distance2D(fzP) > 150.f))
			continue;
		++fzN;
		if (fzT is null)
			@fzT = fzJ.task;
	}
	return fzT;
}

// a stand for a boat: walk there by a plain move (the area reclaim the land bots use eats a wreck on the way and at the stand),
// null when it is already there
IUnitTask@ FzHoldAt(CCircuitUnit@ fzU, const AIFloat3& in fzAt)
{
	if (fzU.GetPos(ai.frame).distance2D(fzAt) <= FZ_HOLD_R)
		return null;
	return aiBuilderMgr.Enqueue(TaskB::Move(Task::Priority::LOW, fzAt, 20 * SECOND));
}

// is there work a boat could take now: a raise with room in its crew, or a wreck to eat (the checks of the election)
bool FzHasWork(CCircuitUnit@ fzU)
{
	for (uint fzI = 0; fzI < gFzCandPos.length(); ++fzI) {
		const AIFloat3 fzAt = gFzCandPos[fzI];
		const int fzV = FlzVerdict(fzAt);
		if ((fzV == 0) || !Builder::RezReaches(fzU, fzAt))
			continue;
		if ((fzV == 2) && gFzCandRez[fzI]) {
			int fzCrew = 0;
			FzCrew(fzAt, fzCrew);
			if (fzCrew < FZ_CREW)
				return true;
		} else {
			return true;
		}
	}
	return false;
}

// where a boat waits: the defend place while the fleet is there, else 400 behind its middle on the home side
AIFloat3 FzHoldPos()
{
	AIFloat3 fzP = gFlPlaceOk ? gFlPlace : gFlAnchor;
	if (gFlMidOk && (!gFlPlaceOk || (gFlMid.distance2D(gFlPlace) > 800.f))) {
		AIFloat3 fzDir = gFlDir;
		if ((gFlPhase == FP_SAIL) && gFlToOk)
			fzDir = FlDirTo(gFlMid, gFlTo);
		else if ((gFlPhase == FP_BOMB) && gFlStOk)
			fzDir = gFlStDir;
		fzP = gFlMid - fzDir * FZ_BEHIND;
	}
	const int fzNp = FlNearPt(fzP, 600.f, false);
	return (fzNp >= 0) ? gFlPt[uint(fzNp)] : fzP;
}

// the election of one boat of the fleet
IUnitTask@ FlzElect(CCircuitUnit@ fzU)
{
	const int fzId = int(fzU.id);
	FzDrop(fzId);
	if ((fzId >= 0) && (fzId < int(gFzLeave.length())) && (ai.frame < gFzLeave[fzId]))
		return Builder::Retreat(fzU);
	// apex-patch (local) 189 (review): an idle boat is asked on every idle update; the election runs for it every 2 s at most
	if ((fzId >= 0) && (fzId < int(gFzElAt.length()))) {
		if (ai.frame < gFzElAt[fzId])
			return null;
		gFzElAt[fzId] = ai.frame + FZ_ELECT_S * SECOND;
	}
	FlzRefresh();
	IUnitTask@ fzT = Builder::RezzerComRescue(fzU);
	if (fzT !is null)
		return fzT;
	// raise: the richest wreck that can be raised, safe, within reach, with room in its crew
	for (uint fzI = 0; fzI < gFzCandPos.length(); ++fzI) {
		if (!gFzCandRez[fzI])
			continue;
		const AIFloat3 fzAt = gFzCandPos[fzI];
		if ((FlzVerdict(fzAt) != 2) || !Builder::RezReaches(fzU, fzAt))
			continue;
		int fzCrew = 0;
		IUnitTask@ fzJoin = FzCrew(fzAt, fzCrew);
		if (fzCrew >= FZ_CREW)
			continue;
		if (fzJoin !is null) {
			FzTrack(fzId, fzJoin, FZ_RAISE, fzAt, -1);
			return fzJoin;
		}
		IUnitTask@ fzNew = aiBuilderMgr.Enqueue(TaskB::Resurrect(Task::Priority::HIGH, fzAt, 100.f, 90 * SECOND, 64.f));
		if (fzNew is null)
			continue;
		FzTrack(fzId, fzNew, FZ_RAISE, fzAt, -1);
		return fzNew;
	}
	// repair: the most hurt fleet ship under 80% where it is safe, two boats on a ship at most
	int fzShip = -1;
	float fzHp = FL_WELL;
	for (uint fzJ = 0; fzJ < gFlU.length(); ++fzJ) {
		FlUnit@ fzB = gFlU[fzJ];
		if ((fzB.hp >= fzHp) || (FlzVerdict(fzB.last) != 2) || !Builder::RezReaches(fzU, fzB.last))
			continue;
		int fzOn = 0;
		for (uint fzK = 0; fzK < gFzJobs.length(); ++fzK)
			if ((gFzJobs[fzK].kind == FZ_REPAIR) && (gFzJobs[fzK].tgt == fzB.id))
				++fzOn;
		if (fzOn >= 2)
			continue;
		fzHp = fzB.hp;
		fzShip = fzB.id;
	}
	if (fzShip >= 0) {
		CCircuitUnit@ fzTarget = ai.GetTeamUnit(Id(fzShip));
		if (fzTarget !is null) {
			IUnitTask@ fzRep = aiBuilderMgr.Enqueue(TaskB::Repair(Task::Priority::NORMAL, fzTarget));
			if (fzRep !is null) {
				FzTrack(fzId, fzRep, FZ_REPAIR, fzTarget.GetPos(ai.frame), fzShip);
				return fzRep;
			}
		}
	}
	// reclaim: a wreck that cannot be raised, or one with an enemy close; not one it could raise (the crew was full)
	for (uint fzC = 0; fzC < gFzCandPos.length(); ++fzC) {
		const AIFloat3 fzAt = gFzCandPos[fzC];
		const int fzV = FlzVerdict(fzAt);
		if ((fzV == 0) || ((fzV == 2) && gFzCandRez[fzC]) || !Builder::RezReaches(fzU, fzAt))
			continue;
		IUnitTask@ fzEat = aiBuilderMgr.Enqueue(TaskB::Reclaim(Task::Priority::NORMAL, fzAt, 1000.f,
				Builder::WRECK_TIMEOUT, 160.f, true));
		if (fzEat is null)
			continue;
		FzTrack(fzId, fzEat, FZ_RECLAIM, fzAt, -1);
		return fzEat;
	}
	// nothing to work: stand by the fleet
	IUnitTask@ fzHold = FzHoldAt(fzU, FzHoldPos());   // 189 (review): a plain move, not the land bots' area reclaim (it eats the wrecks to raise)
	if (fzHold !is null)
		FzTrack(fzId, fzHold, FZ_HOLD, fzU.GetPos(ai.frame), -1);
	return fzHold;
}

void FlzOff()
{
	gFzJobs.resize(0);
	gFzCandPos.resize(0);
	gFzCandM.resize(0);
	gFzCandRez.resize(0);
	gFzShort = false;
	gFzBoats = 0;
}

// the boats we have and are making
void FzCountBoats()
{
	if (gFzDefCount != Catalog::gDefCount) {
		gFzDefCount = Catalog::gDefCount;
		gFzBoatDefs.resize(0);
		for (int fzD = 1; fzD <= Catalog::gDefCount; ++fzD)
			if (FzBoat(fzD))
				gFzBoatDefs.insertLast(fzD);
	}
	int fzN = 0;
	for (uint fzI = 0; fzI < gFzBoatDefs.length(); ++fzI) {
		const int fzD = gFzBoatDefs[fzI];
		fzN += (fzD < int(Market::gOwnCount.length())) ? Market::gOwnCount[uint(fzD)] : 0;
		fzN += Brain::PendAnyOf(fzD);
	}
	gFzBoats = fzN;
}

// every 2 s, after the fleet's own tick
void FlzTick()
{
	if (!FlzOn()) {
		FlzOff();
		return;
	}
	FlzRefresh();
	for (int fzI = int(gFzJobs.length()) - 1; fzI >= 0; --fzI) {
		FzJob@ fzJ = gFzJobs[uint(fzI)];
		CCircuitUnit@ fzU = ai.GetTeamUnit(Id(fzJ.sub));
		if ((fzU is null) || (fzJ.task is null)) {
			gFzJobs.removeAt(uint(fzI));
			continue;
		}
		if (fzJ.task.IsDead() || !(fzU.task is fzJ.task)) {
			// apex-patch (local) 189 (review): counted only when the task itself ended (a boat that left it did not finish it), and a
			// raise shared by several boats once: by the boat first in the list
			if (fzJ.task.IsDead()) {
				if (fzJ.kind == FZ_RAISE) {
					bool fzDup = false;
					for (int fzL = fzI - 1; (fzL >= 0) && !fzDup; --fzL)
						fzDup = (gFzJobs[uint(fzL)].kind == FZ_RAISE) && (gFzJobs[uint(fzL)].task is fzJ.task);
					if (!fzDup)
						++gFzRaised;
				} else if (fzJ.kind == FZ_RECLAIM) {
					++gFzEaten;
				}
			}
			gFzJobs.removeAt(uint(fzI));
			continue;
		}
		if (fzJ.kind == FZ_HOLD) {
			// a boat standing by or walking to its stand takes work when a job exists (nothing else wakes it)
			if ((gFzCandPos.length() > 0) && FzHasWork(fzU)) {
				fzJ.task.RemoveUnit(fzU);
				gFzJobs.removeAt(uint(fzI));
			}
			continue;
		}
		if (fzJ.kind == FZ_REPAIR) {
			// judged like the others: it ends at 80%, when the ship is gone, or when an enemy comes near the ship
			FlUnit@ fzRb = FlUnitOf(fzJ.tgt);
			bool fzEnd = (fzRb is null) || (fzRb.hp >= FL_WELL);
			if (!fzEnd) {
				const int fzRv = FlzVerdict(fzRb.last);
				if (fzRv != 2) {
					fzEnd = true;
					if (fzRv == 0) {
						++gFzLeft;
						if ((fzJ.sub >= 0) && (fzJ.sub < int(gFzLeave.length())))
							gFzLeave[fzJ.sub] = ai.frame + FZ_LEAVE_S * SECOND;
					} else {
						++gFzChanged;
					}
				}
			}
			if (fzEnd) {
				fzJ.task.RemoveUnit(fzU);
				gFzJobs.removeAt(uint(fzI));
			}
			continue;
		}
		if ((fzJ.kind != FZ_RAISE) && (fzJ.kind != FZ_RECLAIM))
			continue;
		const int fzV = FlzVerdict(fzJ.at);
		if ((fzJ.kind == FZ_RAISE) && (fzV == 1)) {
			// an enemy came close: the wreck is eaten instead
			fzJ.task.RemoveUnit(fzU);
			++gFzChanged;
			gFzJobs.removeAt(uint(fzI));
		} else if (fzV == 0) {
			// the wreck can be hit: the boat leaves
			fzJ.task.RemoveUnit(fzU);
			++gFzLeft;
			if ((fzJ.sub >= 0) && (fzJ.sub < int(gFzLeave.length())))
				gFzLeave[fzJ.sub] = ai.frame + FZ_LEAVE_S * SECOND;
			gFzJobs.removeAt(uint(fzI));
		}
	}
	FzCountBoats();
	gFzShort = (FlzWantN() > 0) && (gFzBoats < FlzWantN()) && (Market::RezFleetHave() < Market::RezFleetCap());
	if (ai.frame >= gFzLogAt) {
		gFzLogAt = ai.frame + 60 * SECOND;
		int fzRaising = 0;
		int fzReclaiming = 0;
		int fzRepairing = 0;
		for (uint fzK = 0; fzK < gFzJobs.length(); ++fzK) {
			if (gFzJobs[fzK].kind == FZ_RAISE)
				++fzRaising;
			else if (gFzJobs[fzK].kind == FZ_RECLAIM)
				++fzReclaiming;
			else if (gFzJobs[fzK].kind == FZ_REPAIR)
				++fzRepairing;
		}
		AiLog(Factory::T() + "apex: fleet-rez t=" + ai.teamId + " subs=" + gFzBoats + " want=" + FlzWantN()
			+ " raising=" + fzRaising + " reclaiming=" + fzReclaiming + " repairing=" + fzRepairing
			+ " raised=" + gFzRaised + " eaten=" + gFzEaten + " left=" + gFzLeft + " changed=" + gFzChanged
			+ " wrecks=" + gFzCandPos.length());
		gFzRaised = 0;
		gFzEaten = 0;
		gFzLeft = 0;
		gFzChanged = 0;
	}
}

}  // namespace Military
