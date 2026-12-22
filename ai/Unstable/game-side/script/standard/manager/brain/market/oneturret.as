// apex-patch (local) 173: FINISH THE BIG TURRET THAT IS RISING BEFORE STARTING ANOTHER (his 2026-12-20: "they need
// to help finish the one being built (even if it's by another team) before starting theirs, too many are being
// killed half way through"). Measured in that game: 25 heavy turrets lost half-built by 23 min, nine Pit Bulls in
// one minute inside 500 elmos from six seats, one hand on each. Ground turrets wait for ground turrets only,
// anti-air for anti-air only.
namespace Market {

const string TV_OT_HANDS = "othn";   // + frame id: this seat's hands on that frame
const string TV_OT_AT = "otat";      // + frame id: when that was counted

array<int> gOtCls, gOtId, gOtDef;            // the frames rising now, ours and the allies'
array<AIFloat3> gOtPos;
array<float> gOtDone;
array<bool> gOtOwn;
int gOtScanAt = -999999;

array<int> gOtHelpU, gOtHelpF;       // our helpers: unit, the frame it was sent to
array<AIFloat3> gOtHelpP;
array<IUnitTask@> gOtFerryT;         // guns built at home to be flown up: their own rules
bool gOtSkip = false;

int gOtTickAt = -999999;
int gOtSumAt = 0;
int gOtRefLogAt = 0;
int gOtHelpN = 0, gOtFullN = 0, gOtHotN = 0, gOtFarN = 0, gOtSwitchN = 0;

bool OneTurretOn()
{
	return ai.GetTunable("apex_one_turret", TUNE_ONE_TURRET) > 0.f;
}

// 0 = not such a turret, 1 = ground, 2 = anti-air
int OtClass(int otD)
{
	if (!Catalog::ValidId(otD) || Catalog::gMobile[otD]
		|| (Catalog::gCostM[otD] < ai.GetTunable("apex_one_turret_m", TUNE_ONE_TURRET_M)))
		return 0;
	const int otPc = ProtClassOf(otD);
	return (otPc == PROT_DEF) ? 1 : ((otPc == PROT_AA) ? 2 : 0);
}

void OtRow(int otC, int otF, int otD, const AIFloat3& in otP, float otDn, bool otMine)
{
	gOtCls.insertLast(otC);
	gOtId.insertLast(otF);
	gOtPos.insertLast(otP);
	gOtDef.insertLast(otD);
	gOtDone.insertLast((otDn < 0.f) ? 0.f : ((otDn > 1.f) ? 1.f : otDn));   // a fresh frame's health reads below 0
	gOtOwn.insertLast(otMine);
}

void OtScan()
{
	if (ai.frame - gOtScanAt < SECOND / 2)
		return;
	gOtScanAt = ai.frame;
	gOtCls.resize(0);
	gOtId.resize(0);
	gOtDef.resize(0);
	gOtPos.resize(0);
	gOtDone.resize(0);
	gOtOwn.resize(0);
	for (int otC = 1; otC <= 2; ++otC) {
		const array<int>@ otRows = ComRowsOfClass((otC == 1) ? PROT_DEF : PROT_AA);
		for (uint otQ = 0; otQ < otRows.length(); ++otQ) {
			const uint otR = uint(otRows[otQ]);
			if ((otR >= gComDef.length()) || (OtClass(gComDef[otR]) != otC))
				continue;
			int otF = -1;
			if (gComState[otR] == CS_FRAMED) {
				otF = int(gComId[otR]);
			} else if ((gComState[otR] == CS_ORDERED) && (gComTask[otR] !is null) && !gComTask[otR].IsDead()) {
				CCircuitUnit@ otT = gComTask[otR].target;   // the ledger binds the frame a few seconds late
				if (otT !is null)
					otF = int(otT.id);
			}
			if (otF < 0)
				continue;
			CCircuitUnit@ otU = ai.GetTeamUnit(Id(otF));
			if (otU is null)
				continue;
			OtRow(otC, otF, gComDef[otR], otU.GetPos(ai.frame), otU.GetHealthPercent(), true);
		}
	}
	const array<float>@ otAb = ai.GetAllyBuilds();
	if (otAb is null)
		return;
	for (uint otQ = 0; otQ + 4 < otAb.length(); otQ += 5) {
		const int otC = OtClass(int(otAb[otQ + 2]));
		if ((otC == 0) || (otAb[otQ + 4] >= 1.f))
			continue;
		AIFloat3 otP(otAb[otQ], 0.f, otAb[otQ + 1]);
		otP.y = ai.GetElevationAt(otP);
		OtRow(otC, int(otAb[otQ + 3]), int(otAb[otQ + 2]), otP, otAb[otQ + 4], false);
	}
}

// the helper's note still holds: it guards something where its frame stands
bool OtNoteLive(uint otI)
{
	CCircuitUnit@ otU = ai.GetTeamUnit(Id(gOtHelpU[otI]));
	if ((otU is null) || (otU.task is null) || (otU.task.GetType() != Task::Type::BUILDER)
		|| (int(otU.task.GetBuildType()) != int(Task::BuildType::GUARD)))
		return false;
	return otU.task.GetBuildPos().distance2D(gOtHelpP[otI]) <= 100.f;
}

// Is this unit helping such a turret? (172's stay rule asks)
bool OtHelps(CCircuitUnit@ otU)
{
	if (otU is null)
		return false;
	const int otI = gOtHelpU.find(int(otU.id));
	return (otI >= 0) && OtNoteLive(uint(otI));
}

void OtUnnote(int otUid)
{
	const int otI = gOtHelpU.find(otUid);
	if (otI < 0)
		return;
	gOtHelpU.removeAt(uint(otI));
	gOtHelpF.removeAt(uint(otI));
	gOtHelpP.removeAt(uint(otI));
}

// our hands on a frame: on its own order, or sent to help it
int OtHandsOwn(int otF, int otNotU)
{
	int otN = 0;
	for (uint otI = 0; otI < gWorkers.length(); ++otI) {
		CCircuitUnit@ otU = gWorkers[otI];
		if ((otU is null) || (int(otU.id) == otNotU) || (otU.task is null)
			|| (otU.task.GetType() != Task::Type::BUILDER) || (otU.task.buildDef is null))
			continue;
		CCircuitUnit@ otT = otU.task.target;
		if ((otT !is null) && (int(otT.id) == otF))
			++otN;
	}
	for (uint otI = 0; otI < gOtHelpU.length(); ++otI) {
		if ((gOtHelpF[otI] == otF) && (gOtHelpU[otI] != otNotU) && OtNoteLive(otI))
			++otN;
	}
	return otN;
}

int OtHands(int otF, int otNotU)
{
	int otN = OtHandsOwn(otF, otNotU);
	array<Id>@ otMates = ai.GetTeamIds();
	for (uint otI = 0; (otMates !is null) && (otI < otMates.length()); ++otI) {
		const int otM = int(otMates[otI]);
		if ((otM == ai.teamId)
			|| (float(ai.frame) - ai.ReadTeamValue(otM, TV_OT_AT + otF, -999999.f) > 5.f * float(SECOND)))
			continue;
		otN += int(ai.ReadTeamValue(otM, TV_OT_HANDS + otF, 0.f));
	}
	return otN;
}

void OtPublish(int otF)
{
	ai.PublishTeamValue(TV_OT_HANDS + otF, float(OtHandsOwn(otF, -1)));
	ai.PublishTeamValue(TV_OT_AT + otF, float(ai.frame));
}

bool OtRises(int otC, const AIFloat3& in otAt)
{
	const float otR = ai.GetTunable("apex_one_turret_r", TUNE_ONE_TURRET_R);
	for (uint otI = 0; otI < gOtId.length(); ++otI) {
		if ((gOtCls[otI] == otC) && (gOtPos[otI].distance2D(otAt) <= otR))
			return true;
	}
	return false;
}

// our live order whose frame this is
IUnitTask@ OtOrderOf(int otF)
{
	for (uint otI = 0; otI < Requests::gLive.length(); ++otI) {
		IUnitTask@ otK = Requests::gLive[otI];
		if ((otK is null) || otK.IsDead())
			continue;
		CCircuitUnit@ otT = otK.target;
		if ((otT !is null) && (int(otT.id) == otF))
			return otK;
	}
	return null;
}

// The answer to "I want this turret here" while another of its class rises near: the task to help with it, or null
// when it is full or its ground too hot. otRise false = start your own: nothing rises, or this hand cannot reach what
// does, or that is finished before it gets there.
IUnitTask@ OtInstead(CCircuitUnit@ otU, CCircuitDef@ otW, const AIFloat3& in otAt, bool &out otRise, const string& in otEv)
{
	otRise = false;
	if ((otW is null) || gOtSkip || !OneTurretOn() || !OnMap(otAt))
		return null;
	const int otC = OtClass(int(otW.id));
	if (otC == 0)
		return null;
	OtScan();
	if (!OtRises(otC, otAt))
		return null;
	otRise = true;
	if ((otU is null) || (otU.circuitDef is null))
		return null;
	const float otR = ai.GetTunable("apex_one_turret_r", TUNE_ONE_TURRET_R);
	const int otCrew = int(ai.GetTunable("apex_one_turret_crew", TUNE_ONE_TURRET_CREW));
	const int otUd = int(otU.circuitDef.id);
	const bool otCom = otU.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	const AIFloat3 otHere = otU.GetPos(ai.frame);
	const float otSp = (Catalog::gSpeed[otUd] > 1.f) ? Catalog::gSpeed[otUd] : 1.f;
	const float otBp = (Catalog::gBuildPower[otUd] > 1.f) ? Catalog::gBuildPower[otUd] : 1.f;
	int otBest = -1;
	int otBestN = 0;
	string otWhy = "far";
	for (uint otI = 0; otI < gOtId.length(); ++otI) {
		if ((gOtCls[otI] != otC) || (gOtPos[otI].distance2D(otAt) > otR))
			continue;
		if ((otBest >= 0) && (gOtDone[otI] <= gOtDone[uint(otBest)]))
			continue;
		const AIFloat3 otP = gOtPos[otI];
		if ((otCom && ComFar(otP)) || (!Catalog::gFlyer[otUd] && !ai.CanDefReach(Catalog::Def(otUd), otHere, otP)))
			continue;
		if (Builder::ThreatFor(otU, otP) > Builder::CON_THREAT_VETO) {
			otWhy = "hot";
			continue;
		}
		const int otN = OtHands(gOtId[otI], int(otU.id));
		if (otN >= otCrew) {
			otWhy = "full";
			continue;
		}
		// the hands on it are done before this one arrives (asked again every 2 s of the walk, OtSwitch)
		if ((otN > 0) && (otHere.distance2D(otP) / otSp
				> Catalog::gBuildTime[gOtDef[otI]] * (1.f - gOtDone[otI]) / (otBp * float(otN))))
			continue;
		otBest = int(otI);
		otBestN = otN;
	}
	if (otBest < 0) {
		if (otWhy == "full")
			++gOtFullN;
		else if (otWhy == "hot")
			++gOtHotN;
		else {
			++gOtFarN;
			otRise = false;
			return null;
		}
		if (ai.frame >= gOtRefLogAt) {
			gOtRefLogAt = ai.frame + 5 * SECOND;
			AiLog(Factory::T() + "apex: one-turret t=" + ai.teamId + " ev=" + otWhy + " " + otU.circuitDef.GetName()
				+ " #" + otU.id + " want=" + otW.GetName() + " at=" + int(otAt.x) + "," + int(otAt.z));
		}
		return null;
	}
	const uint otB = uint(otBest);
	const int otF = gOtId[otB];
	const AIFloat3 otPb = gOtPos[otB];
	const float otDn = gOtDone[otB];
	// held for the walk and the rest of the build at this one pair of hands; it ends with the frame anyway
	float otS = otHere.distance2D(otPb) / otSp + Catalog::gBuildTime[gOtDef[otB]] * (1.f - otDn) / otBp + 10.f;
	if (otS < 30.f)
		otS = 30.f;
	else if (otS > 240.f)
		otS = 240.f;
	IUnitTask@ otK = null;
	if (gOtOwn[otB]) {
		IUnitTask@ otOrd = OtOrderOf(otF);
		if ((otOrd !is null) && (Requests::Workers(otOrd) == 0)) {
			@otK = otOrd;   // its builder is gone: the order itself is taken up
		} else {
			CCircuitUnit@ otFr = ai.GetTeamUnit(Id(otF));
			if (otFr !is null)
				@otK = aiBuilderMgr.Enqueue(TaskB::Guard(Task::Priority::NORMAL, otFr, false, int(otS) * SECOND));
		}
	} else {
		@otK = aiBuilderMgr.Enqueue(TaskB::GuardAlly(Task::Priority::NORMAL, otF, otPb, int(otS) * SECOND));
	}
	if (otK is null)
		return null;
	OtUnnote(int(otU.id));
	if (otK.buildDef is null) {
		gOtHelpU.insertLast(int(otU.id));
		gOtHelpF.insertLast(otF);
		gOtHelpP.insertLast(otPb);
	}
	++gOtHelpN;
	// this hand is on it from the next tick; the others must not count the place as free till then
	ai.PublishTeamValue(TV_OT_HANDS + otF, float(OtHandsOwn(otF, int(otU.id)) + 1));
	ai.PublishTeamValue(TV_OT_AT + otF, float(ai.frame));
	AiLog(Factory::T() + "apex: one-turret t=" + ai.teamId + " ev=" + otEv + " " + otU.circuitDef.GetName() + " #" + otU.id
		+ " want=" + otW.GetName() + " frame=#" + otF + (gOtOwn[otB] ? " own" : " ally")
		+ " at=" + int(otPb.x) + "," + int(otPb.z) + " d=" + int(otHere.distance2D(otPb))
		+ " done=" + formatFloat(otDn, "", 0, 2) + " hands=" + (otBestN + 1));
	return otK;
}

void OtFerryNote(IUnitTask@ otK)
{
	if (otK !is null)
		gOtFerryT.insertLast(otK);
}

bool OtFerried(IUnitTask@ otK)
{
	for (uint otI = 0; otI < gOtFerryT.length(); ++otI) {
		if (gOtFerryT[otI] is otK)
			return true;
	}
	return false;
}

// Orders of ours still without a frame while another of the class rises near: their hands go to help it.
void OtSwitch()
{
	array<IUnitTask@> otDrop;
	for (uint otI = 0; otI < Requests::gLive.length(); ++otI) {
		IUnitTask@ otK = Requests::gLive[otI];
		if ((otK is null) || otK.IsDead() || (otK.GetType() != Task::Type::BUILDER) || (otK.buildDef is null)
			|| (otK.target !is null) || OtFerried(otK))
			continue;
		// an order its hands have just left for the rising frame would stand as a promise nobody keeps
		if ((Requests::Workers(otK) == 0)
			&& ((otI >= Requests::gLiveAt.length()) || (ai.frame - Requests::gLiveAt[otI] < 5 * SECOND)))
			continue;
		const int otC = OtClass(int(otK.buildDef.id));
		if ((otC == 0) || !OnMap(otK.GetBuildPos()) || !OtRises(otC, otK.GetBuildPos()))
			continue;
		otDrop.insertLast(otK);
	}
	for (uint otI = 0; otI < otDrop.length(); ++otI) {
		IUnitTask@ otK = otDrop[otI];
		if (otK.IsDead())
			continue;
		CCircuitDef@ otW = otK.buildDef;
		const AIFloat3 otAt = otK.GetBuildPos();
		array<CCircuitUnit@>@ otCrew = otK.GetUnits();
		bool otKeep = false;
		for (uint otJ = 0; (otCrew !is null) && (otJ < otCrew.length()); ++otJ) {
			if (otCrew[otJ] is null)
				continue;
			bool otRise = false;
			IUnitTask@ otTo = OtInstead(otCrew[otJ], otW, otAt, otRise, "switch");
			if (otTo !is null) {
				DrsOffJob(int(otCrew[otJ].id));   // apex-patch (local) 201: switched to another job on purpose, this one is not handed back
				aiBuilderMgr.AssignTask(otCrew[otJ], otTo);
			}
			else if (!otRise)
				otKeep = true;   // out of this hand's way: it goes on with its own
		}
		if (otKeep || otK.IsDead())
			continue;
		++gOtSwitchN;
		Requests::gReleasing = true;   // a release, not a failed site
		otK.Abort();
		Requests::gReleasing = false;
	}
}

void OneTurretTick()
{
	if (ai.frame - gOtTickAt < 2 * SECOND)
		return;
	gOtTickAt = ai.frame;
	gOtSkip = false;
	for (int otI = int(gOtHelpU.length()) - 1; otI >= 0; --otI) {
		if (!OtNoteLive(uint(otI)))
			OtUnnote(gOtHelpU[uint(otI)]);
	}
	for (int otI = int(gOtFerryT.length()) - 1; otI >= 0; --otI) {
		if ((gOtFerryT[uint(otI)] is null) || gOtFerryT[uint(otI)].IsDead())
			gOtFerryT.removeAt(uint(otI));
	}
	if (!OneTurretOn())
		return;
	OtScan();
	OtSwitch();
	for (uint otI = 0; otI < gOtId.length(); ++otI)
		OtPublish(gOtId[otI]);
	if (ai.frame >= gOtSumAt) {
		gOtSumAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: one-turret-sum t=" + ai.teamId + " rising=" + gOtId.length() + " helpers=" + gOtHelpU.length()
			+ " help=" + gOtHelpN + " full=" + gOtFullN + " hot=" + gOtHotN + " far=" + gOtFarN + " switch=" + gOtSwitchN);
	}
}

}  // namespace Market
