namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 142: THE RISING GANTRY HAS GUARDS (user 2026-12-19: "it needs to be a bit more protected, as it's
// being contested by enemy now"; spec docs/superpowers/specs/2026-12-19-apex-gantry-guard-crew-design.md). On the host
// only, while its gantry frame stands unfinished, up to apex_gant_guard_share of its ground army (at least
// apex_gant_guard_min) is taken off its pool or idle and posted in front of the frame, toward the enemy. The units are
// taken the way 127 takes hovers (off their task, script-free, fight-moved to a post) and let go when the frame
// finishes or dies, or the host changes. A unit that elects while the guard is short is taken at its election; one
// already posted keeps its post on re-election.
// ACCEPTED: a guard does not chase raiders past the post; the towers are the decide.as want (GgcTowerWant).
//------------------------------------------------------------------------------
array<int> gGgcU;           // the guards' unit ids, in post order
int gGgcTickAt = -999999;
int gGgcLogAt = 0;
int gGgcWantAt = -1;
int gGgcWantN = 0;
bool gGgcWas = false;

bool GgcOn()
{
	return ai.GetTunable("apex_gant_guard", TUNE_GANT_GUARD) > 0.f;
}

// a unit that may stand guard: armed, mobile, ground, no builder, commander or transport, not a charger
bool GgcDef(const CCircuitDef@ ggcDef)
{
	if (ggcDef is null)
		return false;
	const int ggcD = int(ggcDef.id);
	return Catalog::ValidId(ggcD) && StockDef(ggcDef) && !ggcDef.IsAbleToFly() && (Catalog::gPower[ggcD] > 1.f)
		&& !Market::IsNavyDef(ggcD) && !IsChargerDef(ggcDef);
}

// held by another layer of ours already
bool GgcOther(int ggcId)
{
	// 142 fixup: also the units another layer sent script-free: spam sends (hooks.as SpamSend), the commander's
	// SetScriptFree holds (comdecide.as), and a unit on a task (escort, lrpc guns, wave) is not idle or pooled anyway
	if ((ggcId >= 0) && (ggcId < int(gSpamSentAt.length())) && (gSpamSentAt[uint(ggcId)] > 0))
		return true;
	return (gHrUnit.find(ggcId) >= 0) || (gSrUnit.find(ggcId) >= 0) || RsqHolds(ggcId)   // 171: or on its way to a raid
		|| BtHolds(ggcId)   // 184: or a heavy taken for the push
		|| FalHolds(ggcId);   // 191: or called to a threatened front
}

bool GgcHolds(CCircuitUnit@ ggcU)
{
	return (ggcU !is null) && (gGgcU.find(int(ggcU.id)) >= 0);
}

// the host's frame is rising and the guard is on
bool GgcActive(AIFloat3 &out ggcAt, Id &out ggcFrame)
{
	ggcFrame = Id(-1);
	if (!GgcOn() || !Builder::gHomeSet || !Market::TeamGantIsHost())
		return false;
	return Market::OwnGantryRising(ggcAt, ggcFrame);
}

// how many stand guard: the share of the army (guards included), not under the minimum, not over the army
int GgcWant()
{
	if (gGgcWantAt == ai.frame)
		return gGgcWantN;
	gGgcWantAt = ai.frame;
	int ggcArmy = int(gGgcU.length());
	for (uint ggcI = 0; ggcI < gCombatId.length(); ++ggcI) {
		if (gGgcU.find(gCombatId[ggcI]) >= 0)
			continue;
		CCircuitUnit@ ggcU = ai.GetTeamUnit(Id(gCombatId[ggcI]));
		if ((ggcU !is null) && GgcDef(ggcU.circuitDef))
			++ggcArmy;
	}
	const int ggcMin = int(ai.GetTunable("apex_gant_guard_min", TUNE_GANT_GUARD_MIN));
	int ggcW = int(float(ggcArmy) * ai.GetTunable("apex_gant_guard_share", TUNE_GANT_GUARD_SHARE));
	if (ggcW < ggcMin)
		ggcW = ggcMin;
	gGgcWantN = (ggcW < ggcArmy) ? ggcW : ggcArmy;
	return gGgcWantN;
}

// guard k's post: in front of the frame toward the enemy, in rows of five (inside the 600 the spec names)
AIFloat3 GgcPost(uint ggcK, const AIFloat3& in ggcAt)
{
	AIFloat3 ggcDir(1.f, 0.f, 0.f);
	const AIFloat3 ggcFoe = Front::FoeAnchor();
	if (OnMap(ggcFoe)) {
		const float ggcL = ggcFoe.distance2D(ggcAt);
		if (ggcL >= 1.f) {
			ggcDir = ggcFoe - ggcAt;
			ggcDir.y = 0.f;
			ggcDir = ggcDir * (1.f / ggcL);
		}
	}
	const AIFloat3 ggcSide(-ggcDir.z, 0.f, ggcDir.x);
	const float ggcOff = (float(ggcK % uint(5)) - 2.f) * 90.f;
	const float ggcRow = float((ggcK / uint(5)) % uint(4));
	AIFloat3 ggcP = ggcAt + ggcDir * (200.f + 80.f * ggcRow) + ggcSide * ggcOff;
	ggcP.y = 0.f;
	if (!OnMap(ggcP))
		ggcP = ggcAt;
	return ggcP;
}

void GgcTakeUnit(CCircuitUnit@ ggcU, const AIFloat3& in ggcAt)
{
	gGgcU.insertLast(int(ggcU.id));
	ggcU.SetScriptFree(true);   // 171: first -- the DLL drops RemoveUnit on a stock-controlled unit's fighter task
	IUnitTask@ ggcT = ggcU.task;
	if ((ggcT !is null) && (ggcT.GetType() != Task::Type::IDLE))   // 171: off the idle task it would never be offered work again
		ggcT.RemoveUnit(ggcU);
	ggcU.CmdFightTo(GgcPost(gGgcU.length() - 1, ggcAt));
}

// A unit electing while the guard is short is posted (null: held where it is until its post order walks it).
bool GgcTake(CCircuitUnit@ ggcU)
{
	if ((ggcU is null) || (ggcU.circuitDef is null))
		return false;
	if (GgcHolds(ggcU))
		return true;
	if (!GgcDef(ggcU.circuitDef) || GgcOther(int(ggcU.id)))
		return false;
	AIFloat3 ggcAt;
	Id ggcFr = Id(-1);
	if (!GgcActive(ggcAt, ggcFr) || (int(gGgcU.length()) >= GgcWant()))
		return false;
	GgcTakeUnit(ggcU, ggcAt);
	return true;
}

void GgcReleaseAll(const string &in ggcWhy)
{
	const int ggcN = int(gGgcU.length());
	for (uint ggcI = 0; ggcI < gGgcU.length(); ++ggcI) {
		CCircuitUnit@ ggcU = ai.GetTeamUnit(Id(gGgcU[ggcI]));
		if (ggcU !is null) {
			ggcU.CmdStop();   // 171: first, or the DLL drops it
			ggcU.SetScriptFree(false);
		}
	}
	gGgcU.resize(0);
	if (gGgcWas || (ggcN > 0))
		AiLog(Factory::T() + "apex: gant-guard t=" + ai.teamId + " off why=" + ggcWhy + " posted=0 was=" + ggcN);
	gGgcWas = false;
}

// every 2 s: forget the dead, release when the frame is done, pull idle and pooled units up to the want, re-send posts
void GgcTick()
{
	if (ai.frame - gGgcTickAt < 2 * SECOND)
		return;
	gGgcTickAt = ai.frame;
	for (int ggcI = int(gGgcU.length()) - 1; ggcI >= 0; --ggcI)
		if (ai.GetTeamUnit(Id(gGgcU[uint(ggcI)])) is null)
			gGgcU.removeAt(uint(ggcI));
	AIFloat3 ggcAt;
	Id ggcFr = Id(-1);
	if (!GgcActive(ggcAt, ggcFr)) {
		if (gGgcWas || (gGgcU.length() > 0))
			GgcReleaseAll(GgcOn() ? "done" : "off");
		return;
	}
	gGgcWas = true;
	const int ggcWant = GgcWant();
	// up to four a tick, the nearest first, from units idle or in a defend pool
	for (int ggcPass = 0; (ggcPass < 4) && (int(gGgcU.length()) < ggcWant); ++ggcPass) {
		CCircuitUnit@ ggcBest = null;
		float ggcBestD = 6000.f;
		for (uint ggcJ = 0; ggcJ < gCombatId.length(); ++ggcJ) {
			if (gGgcU.find(gCombatId[ggcJ]) >= 0)
				continue;
			CCircuitUnit@ ggcU = ai.GetTeamUnit(Id(gCombatId[ggcJ]));
			if ((ggcU is null) || !GgcDef(ggcU.circuitDef) || GgcOther(gCombatId[ggcJ]))
				continue;
			IUnitTask@ ggcT = ggcU.task;
			const bool ggcFree = (ggcT is null) || (ggcT.GetType() == Task::Type::IDLE)
				|| ((ggcT.GetType() == Task::Type::FIGHTER) && (ggcT.GetFightType() == int(Task::FightType::DEFEND)));
			if (!ggcFree)
				continue;
			const float ggcD = ggcU.GetPos(ai.frame).distance2D(ggcAt);
			if (ggcD < ggcBestD) {
				ggcBestD = ggcD;
				@ggcBest = ggcU;
			}
		}
		if (ggcBest is null)
			break;
		GgcTakeUnit(ggcBest, ggcAt);
	}
	// a guard standing idle off its post walks to it again
	for (uint ggcK = 0; ggcK < gGgcU.length(); ++ggcK) {
		CCircuitUnit@ ggcU = ai.GetTeamUnit(Id(gGgcU[ggcK]));
		if (ggcU is null)
			continue;
		const AIFloat3 ggcPost = GgcPost(ggcK, ggcAt);
		if ((ggcU.CmdQueueSize() == 0) && (ggcU.GetPos(ai.frame).distance2D(ggcPost) > 150.f))
			ggcU.CmdFightTo(ggcPost);
	}
	if (ai.frame >= gGgcLogAt) {
		gGgcLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: gant-guard t=" + ai.teamId + " at=" + int(ggcAt.x) + "," + int(ggcAt.z)
			+ " posted=" + gGgcU.length() + " want=" + ggcWant);
	}
}

}  // namespace Military
