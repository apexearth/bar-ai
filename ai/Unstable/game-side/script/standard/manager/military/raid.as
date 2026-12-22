namespace Military {

//------------------------------------------------------------------------------
// THE RAID IS ASKED FOR, NOT WAITED FOR.
//
// apexearth 2026-09-05: "I don't see why higher level knowledge can't choose to
// do a raid. If we know that there are some pretty undefended areas we should
// be able to ask for a raid, and pull units from wherever seems appropriate in
// order to make a raid happen."
//
// The C++ pool is the opposite shape. DefaultMakeTask drops each raider into
// its own one-unit CDefendTask and a pack exists only if enough of them happen
// to merge before quota.raid.min; measured, thirteen raiders reached that pool
// in one 16-minute game and no raid ever formed. Here the decision comes first:
// find ground of theirs worth taking that nothing is holding, size the pack
// against what IS holding it, then take the units out of whatever they are
// doing and hand them to a raid task.
//
// What this does NOT do is choose where the pack goes. CRaidTask::FindTarget
// owns that and is already economy-first; nothing in the bindings can hand a
// fighter task a target. So the ground found here decides WHETHER to raid and
// HOW BIG, and the task picks the door.
//------------------------------------------------------------------------------

IUnitTask@ gAskTask;         // the pack being assembled, if one is
array<int> gAskClaim;        // pulled units, waiting to re-elect onto it
int   gAskAt = -999999;
float gAskNeed = 0.f;        // power the pack is being built to
AIFloat3 gAskTarget;
bool  gAskHas = false;
int   gAskLogAt = -999999;
int   gAskPulled = 0;        // cumulative, for the log

bool RaidClaimed(int id)
{
	for (uint i = 0; i < gAskClaim.length(); ++i) {
		if (gAskClaim[i] == id)
			return true;
	}
	return false;
}

void DropRaidClaim(int id)
{
	for (uint i = 0; i < gAskClaim.length(); ++i) {
		if (gAskClaim[i] == id) {
			gAskClaim.removeAt(i);
			return;
		}
	}
}

// The pack, created on the first claimed unit's re-election rather than up
// front: an empty fighter task is a task the manager may reap before anything
// reaches it.
IUnitTask@ RaidTaskFor(CCircuitUnit@ unit)
{
	if ((gAskTask !is null) && !gAskTask.IsDead())
		return gAskTask;
	@gAskTask = aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::RAID));
	NrApplyGoal(gAskTask);
	// born at the GO: its roster is what that GO claimed
	JwCommit(gAskTask, gAskClaim, int(unit.id));
	return gAskTask;
}

float TaskPower(IUnitTask@ t)
{
	if ((t is null) || t.IsDead())
		return 0.f;
	array<CCircuitUnit@>@ on = t.GetUnits();
	if (on is null)
		return 0.f;
	float p = 0.f;
	for (uint i = 0; i < on.length(); ++i) {
		if ((on[i] !is null) && (on[i].circuitDef !is null))
			p += on[i].circuitDef.power;
	}
	return p;
}

// GROUND OF THEIRS THAT NOTHING IS HOLDING.
//
// Candidates are the map's own metal spots -- the only per-place list the
// script layer has, and the thing raids are for. A spot counts as theirs when
// it is nearer their anchor than ours, which needs no threshold and no
// scouting. `prize` is enemy metal standing on it, `guard` is the influence
// that would shoot at us there; the best spot is the most metal per unit of
// guard. Returns false when nothing of theirs has been seen at any of them,
// which is the honest reading before contact.
// METAL MAPS HAVE NO SPOTS, so the spot loop has nothing to score. A grid at
// the threat pitch stands in for the spot list there, a few cells per update,
// and the best of the last sweep is what RaidTarget answers with.
array<AIFloat3> gRaidCells;
uint  gRaidCellI = 0;
bool  gRaidGridHas = false;
AIFloat3 gRaidGridAt;
float gRaidGridGuard = 0.f;
float gRaidCurScore = 0.f;
bool  gRaidCurHas = false;
AIFloat3 gRaidCurAt;
float gRaidCurGuard = 0.f;

void RaidGridStep()
{
	if (!Builder::gHomeSet || !Market::gSpotsCached || (Market::gAllSpots.length() > 0))
		return;
	const float r = ai.GetTunable("apex_threat_r", TUNE_THREAT_R);
	if (r <= 1.f)
		return;
	if (gRaidCells.length() == 0) {
		const float w = float(AiTerrainWidth());
		const float h = float(AiTerrainHeight());
		for (float z = r * 0.5f; z < h; z += r) {
			for (float x = r * 0.5f; x < w; x += r)
				gRaidCells.insertLast(AIFloat3(x, 0.f, z));
		}
		if (gRaidCells.length() == 0)
			return;
	}
	const AIFloat3 foe = Front::FoeAnchor();
	// Four cells per one-second update: a sweep of the whole map in ~20 s,
	// the ask's own cadence.
	for (int step = 0; step < 4; ++step) {
		const AIFloat3 sp = gRaidCells[gRaidCellI];
		if (!OnMap(foe) || (sp.distance2D(foe) < sp.distance2D(Builder::gHomePos))) {
			const float prize = aiEnemyMgr.GetEnemyStructCostAt(sp, r);
			if (prize > 1.f) {
				const float g = ai.GetEnemyInflAt(sp);
				const float score = prize / (1.f + g);
				if (!gRaidCurHas || (score > gRaidCurScore)) {
					gRaidCurHas = true;
					gRaidCurScore = score;
					gRaidCurAt = sp;
					gRaidCurGuard = g;
				}
			}
		}
		if (++gRaidCellI >= gRaidCells.length()) {
			gRaidCellI = 0;
			gRaidGridHas = gRaidCurHas;
			gRaidGridAt = gRaidCurAt;
			gRaidGridGuard = gRaidCurGuard;
			gRaidCurHas = false;
			gRaidCurScore = 0.f;
		}
	}
}

bool gRaidPrizeLogged = false;
bool gRaidBlindLogged = false;
// HOW MUCH GROUND WE HAVE NOT LOOKED AT: the spots on their half that hold
// nothing we remember. A refusal for want of intel is demand for intel (his
// 2026-09-22 rule: "if we lack intel then we need scouts"), so the count is
// published for the scout role's target rather than thrown away.
int gIntelGapSpots = 0;
int IntelGapSpots() { return gIntelGapSpots; }

bool RaidTarget(AIFloat3& out at, float& out guard)
{
	// NEVER CacheSpots() from here. It latches on first call, and calling it
	// from this pass -- which runs from frame 1, before want_mex first asks --
	// moved when the whole map's spot list is taken. Measured 2026-09-05: metal
	// built 8,775 -> 3,150 on the same seed with this director doing nothing
	// else. Read the list its owner has already built, or wait.
	if (!Builder::gHomeSet)
		return false;
	if (Market::gAllSpots.length() == 0) {
		if (!gRaidGridHas)
			return false;
		at = gRaidGridAt;
		guard = gRaidGridGuard;
		return true;
	}
	AIFloat3 foe = Front::FoeAnchor();
	if (!OnMap(foe)) {
		foe = aiEnemyMgr.GetEnemyPos();
		if (!OnMap(foe))
			return false;
	}
	const float r = ai.GetTunable("apex_threat_r", TUNE_THREAT_R);
	float best = 0.f;
	bool have = false;
	for (uint i = 0; i < Market::gAllSpots.length(); ++i) {
		const AIFloat3 sp = Market::gAllSpots[i];
		if (!OnMap(sp))
			continue;
		if (sp.distance2D(foe) >= sp.distance2D(Builder::gHomePos))
			continue;   // our half: not a raid
		// REMEMBERED METAL, NOT WHAT WE CAN SEE RIGHT NOW. This read
		// GetEnemyCostAt, which despite the comment above returns a COUNT OF
		// VISIBLE ENEMY UNITS -- so a spot only scored while two of their units
		// happened to be standing on it in our line of sight. We ran zero scout
		// tasks in the measured game, so it was zero everywhere and all 58 asks
		// refused ("no enemy ground seen") while their base sat in our own
		// registry at 57,777 metal. Structures are also the right prize: a raid
		// is for their economy, not for meeting their army on their ground.
		const float prize = aiEnemyMgr.GetEnemyStructCostAt(sp, r);
		// S7 -- log the first call that could POSSIBLY be informative, not the
		// first call full stop: at frame 150 nothing of theirs has been seen,
		// so a raw 0 there proves only that the binding is callable. Waits for
		// the registry to hold enemy structures at all, then reports what this
		// spot read against the whole-map total.
		if (!gRaidPrizeLogged) {
			const float tot = aiEnemyMgr.GetEnemyStructCost();
			if (tot > 0.f) {
				gRaidPrizeLogged = true;
				AiLog("apex: raid-prize S7 raw GetEnemyStructCostAt=" + prize
					+ " structTotal=" + tot + " r=" + r);
			}
		}
		if (prize <= 1.f)
			continue;
		const float g = ai.GetEnemyInflAt(sp);
		const float score = prize / (1.f + g);
		if (score > best) {
			best = score;
			at = sp;
			guard = g;
			have = true;
		}
	}
	if (have)
		gIntelGapSpots = 0;   // something of theirs is known; the eyes did their job
	// THE SPOTS ARE THE TARGET EVEN WHEN NOTHING HAS BEEN SEEN. The prize
	// above is REMEMBERED structure metal, and in the first six minutes we
	// have scouted nothing, so it reads zero at every spot and the whole
	// director refuses -- 128 asks in eight games, two of them answered
	// (2026-09-22). A spot on their half is where their extractor and its
	// engineer are, whether or not we have looked: his directive is to
	// harass their engineers and mexes with cheap raiders, and the nearest
	// one is also the shortest walk. Only while we have seen nothing at
	// all; the moment a structure is remembered the scoring above owns it.
	if (!have && (aiEnemyMgr.GetEnemyStructCost() <= 1.f)) {
		float near = 0.f;
		gIntelGapSpots = 0;
		for (uint i = 0; i < Market::gAllSpots.length(); ++i) {
			const AIFloat3 sp = Market::gAllSpots[i];
			if (!OnMap(sp))
				continue;
			const float dHome = sp.distance2D(Builder::gHomePos);
			if (sp.distance2D(foe) >= dHome)
				continue;   // our half: not a raid
			++gIntelGapSpots;
			if (!have || (dHome < near)) {
				near = dHome;
				at = sp;
				guard = ai.GetEnemyInflAt(sp);
				have = true;
			}
		}
		if (have && !gRaidBlindLogged) {
			gRaidBlindLogged = true;
			AiLog("apex: raid blind-target at=" + int(at.x) + "," + int(at.z)
				+ " (nothing of theirs seen yet; nearest spot on their half)");
		}
	}
	return have;
}

// SIZE THE PACK AGAINST WHAT HOLDS THE GROUND, never a flat number: one
// Incisor cannot take an LLT and two can. The local defence is converted at
// the same Grunt-class power-per-metal the massing code uses, and beaten by
// apex_local_edge -- the margin already calibrated for "do we locally out-power
// them". Floored at quota.raid.min, which is the smallest pack the raid task
// itself is willing to be.
float RaidPackNeed(const AIFloat3& in at)
{
	const float r = ai.GetTunable("apex_threat_r", TUNE_THREAT_R);
	const float foeM = ArmedNearM(at, r);
	float need = foeM * 0.017f * ai.GetTunable("apex_local_edge", TUNE_LOCAL_EDGE);
	const float floorNow = aiMilitaryMgr.quota.raid.min;
	return (need > floorNow) ? need : floorNow;
}

// May we take units off what they are doing? Only with the base actually
// covered and quiet. CoverShort is the share of our own worth no turret or
// guard reaches, and 0.05 is VirtualPost's own definition of "covered" -- the
// same bar that decides when to stop buying light units, reused rather than
// invented.
bool RaidMayPull()
{
	if (StockArmy())
		return false;
	if (Builder::BaseUnderAttack() || BaseContested() || BaseRaided())
		return false;
	return CoverShort() <= 0.05f;
}

// Worth pulling for a raid: it can fight, it is not a flyer or a builder, and
// it is not the one thing holding a post. Raiders first -- the class is built
// for this -- then whatever else is cheapest, because a raid that costs the
// line its heavy units is not a raid we wanted.
bool RaidWorthPulling(CCircuitUnit@ u)
{
	if ((u is null) || (u.circuitDef is null))
		return false;
	if (SrOn() && Catalog::gSub[int(u.circuitDef.id)])   // apex-patch (local) 105: subs raid at sea
		return false;
	const CCircuitDef@ d = u.circuitDef;
	if (d.IsAbleToFly() || !d.IsMobile())
		return false;
	if (!Market::LineCombat(int(d.id)))
		return false;
	return d.power > 1.f;
}

// Army metal over their seen army at the match ratio, less what is already
// raiding: what a raid may take without the main body falling short.
float RaidSurplusM()
{
	float raiding = 0.f;
	for (uint i = 0; i < gCombatId.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gCombatId[i]));
		if ((u is null) || (u.circuitDef is null) || (u.task is null))
			continue;
		if ((u.task.GetType() == int(Task::Type::FIGHTER))
			&& (u.task.GetFightType() == int(Task::FightType::RAID)))
			raiding += u.circuitDef.costM;
	}
	const float need = EnemyArmyCost() * ai.GetTunable("apex_match_ratio", TUNE_MATCH_RATIO);
	return Market::ArmyValue() - raiding - need;
}

// Power standing in every live RAID task, whoever assembled it.
float RaidPowerLive()
{
	float p = 0.f;
	for (uint i = 0; i < gSquads.length(); ++i) {
		IUnitTask@ t = gSquads[i];
		if ((t is null) || t.IsDead())
			continue;
		if (t.GetFightType() == int(Task::FightType::RAID))
			p += TaskPower(t);
	}
	return p;
}

// Is this escort surplus? The exact inverse of the test that assigned it
// (EscortNeeded): the worker is no longer exposed, or what guards it still
// meets what it is owed without this unit. Taking escorts regardless cost
// metal built 10,732 -> 7,963 over three seeds; taking none at all leaves
// raids short on a side whose spare army IS the escorts.
// The worker comes from the escort registry: a fighter task's target handle
// reads null. "Cover meets the threat seen" was true wherever no enemy was in
// sight, so a raid GO took the escort a median 17 s after it was assigned.
bool EscortSpare(Id uid)
{
	const int vid = Market::EscortOf(uid);
	if (vid < 0)
		return true;   // guarding nobody in the registry: no worker to expose
	CCircuitUnit@ vip = ai.GetTeamUnit(vid);
	CCircuitUnit@ me = ai.GetTeamUnit(uid);
	if ((vip is null) || (me is null) || (me.circuitDef is null))
		return true;
	const float expo = Market::WorkerExposure(vip);
	if (expo <= 0.f)
		return true;
	const int d = int(me.circuitDef.id);
	const float mineM = Catalog::gCostM[d];
	const float owedM = Market::EscortOwedM(vip, expo, mineM,
		ai.GetTunable("apex_expose_r", TUNE_EXPOSE_R), Catalog::gFlyer[d]);
	return Market::EscortMetalOn(vip.id) - mineM >= owedM;
}

// apex-patch (local) 105: SUB RAIDING PARTIES AND A HOME GUARD (user 2026-12-11: "add specific raiding parties for
// subs"; "keep some subs home to defend the fleet"). Our armed subs are held by the script from their first task. A
// share (apex_sub_home_share, at least one from two) patrols the rally by our shipyard; the rest wait there and, four at
// a time (apex_sub_raid_n), fight-move as one pack to the best enemy water target in sight or on radar: ships, subs,
// floating or water buildings, shipyards and economy counting double, less where they are strong and far. A dead or
// lost target takes the next within 3,000, else home; a pack below apex_sub_raid_keep of its launch count goes home; a
// pack that gets no nearer in 60 s bans the target 5 minutes.
// ACCEPTED: no path check (an unreachable target costs a minute); raiders away do not defend; targets are what we see.
array<int> gSrUnit;
array<int> gSrRole;   // 0 waiting at the rally, 1 guard, 2 raiding
array<int> gSrBanId;
array<int> gSrBanTo;
int gSrTickAt = -999999, gSrLaunchN = 0, gSrTid = -1, gSrProgAt = 0, gSrOrdAt = 0, gSrGuardAt = 0;
bool gSrOut = false, gSrRallyOk = false;
AIFloat3 gSrAt, gSrRally;
float gSrBestD = 0.f;
bool SrOn()
{
	return ai.GetTunable("apex_sub_raid", TUNE_SUB_RAID) > 0.f;
}
bool SrHolds(CCircuitUnit@ srU)
{
	return (srU !is null) && (gSrUnit.find(int(srU.id)) >= 0);
}
bool SrTake(CCircuitUnit@ srU)
{
	if (!SrOn() || (srU is null) || (srU.circuitDef is null))
		return false;
	const int srD = int(srU.circuitDef.id);
	if (!Catalog::ValidId(srD) || !Catalog::gSub[srD] || !Catalog::gMobile[srD] || Catalog::gBuilder[srD]
		|| (Catalog::gSurfT[srD] + Catalog::gWaterT[srD] < 0.01f) || (Catalog::gPower[srD] <= 1.f))
		return false;
	gSrUnit.insertLast(int(srU.id));
	gSrRole.insertLast(0);
	IUnitTask@ srT = srU.task;
	if (srT !is null)
		srT.RemoveUnit(srU);
	srU.SetScriptFree(true);
	if (gSrRallyOk)
		srU.CmdMoveTo(gSrRally);
	else
		srU.CmdMoveTo(srU.GetPos(ai.frame));
	return true;
}
void SrRelease(uint srI)
{
	if (srI >= gSrUnit.length())
		return;
	CCircuitUnit@ srU = ai.GetTeamUnit(Id(gSrUnit[srI]));
	gSrUnit.removeAt(srI);
	gSrRole.removeAt(srI);
	if (srU !is null) {
		srU.SetScriptFree(false);
		srU.CmdStop();
	}
}
bool SrBanned(int srId)
{
	for (uint srI = 0; srI < gSrBanId.length(); ++srI)
		if ((gSrBanId[srI] == srId) && (ai.frame < gSrBanTo[srI]))
			return true;
	return false;
}
// The best enemy water target within srMax of srFrom (srMax <= 0: anywhere); its id, or -1.
int SrPick(const AIFloat3& in srFrom, float srMax, AIFloat3& out srAt)
{
	srAt = srFrom;
	int srBest = -1;
	float srBestW = 0.f;
	const int srTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int srE = 0; srE < srTotal; ++srE) {
		const int srD = aiEnemyMgr.GetEnemyUnitDefAt(srE);
		if (!Catalog::ValidId(srD) || Catalog::gFlyer[srD])
			continue;
		const int srLos = aiEnemyMgr.GetEnemyUnitLosAt(srE);
		if ((srLos < 0) || ((srLos & (8 | 32 | 64)) != 0))
			continue;
		if (Catalog::gMobile[srD] && ((srLos & 3) == 0))
			continue;
		if (!Market::IsNavyDef(srD) && !Catalog::gNeedWater[srD])
			continue;
		const AIFloat3 srP = aiEnemyMgr.GetEnemyUnitPosAt(srE);
		if (!OnMap(srP) || (ai.GetElevationAt(srP) > -20.f))
			continue;
		const float srDist = srP.distance2D(srFrom);
		if ((srMax > 0.f) && (srDist > srMax))
			continue;
		const int srId = int(aiEnemyMgr.GetEnemyUnitIdAt(srE));
		if (SrBanned(srId))
			continue;
		const bool srPrize = Air::BsEcoDef(srD) || (!Catalog::gMobile[srD] && (Catalog::gBuildsList[srD].length() > 0));
		const float srW = Catalog::gCostM[srD] * (srPrize ? 2.f : 1.f)
				/ (1.f + ai.GetEnemyInflAt(srP)) / (1.f + srDist / 4000.f);
		if (srW > srBestW) {
			srBestW = srW;
			srBest = srId;
			srAt = srP;
		}
	}
	return srBest;
}
void SrOrder(int srRole, int srKind, const AIFloat3& in srTo)
{
	for (uint srI = 0; srI < gSrUnit.length(); ++srI) {
		if (gSrRole[srI] != srRole)
			continue;
		CCircuitUnit@ srU = ai.GetTeamUnit(Id(gSrUnit[srI]));
		if (srU is null)
			continue;
		if (srKind == 0)
			srU.CmdMoveTo(srTo);
		else if (srKind == 1)
			srU.CmdFightTo(srTo);
		else
			srU.CmdPatrolTo(srTo);
	}
}
void SrLog(const string& in srEv, int srN, const AIFloat3& in srP)
{
	AiLog(Factory::T() + "apex: sub-raid t=" + ai.teamId + " ev=" + srEv + " n=" + srN + " at=" + int(srP.x) + ","
		+ int(srP.z) + " held=" + gSrUnit.length() + " tid=" + gSrTid);
}
void SrTick()
{
	if (ai.frame - gSrTickAt < 5 * SECOND)
		return;
	gSrTickAt = ai.frame;
	if (!SrOn()) {
		while (gSrUnit.length() > 0)
			SrRelease(gSrUnit.length() - 1);
		gSrOut = false;
		return;
	}
	for (int srI = int(gSrUnit.length()) - 1; srI >= 0; --srI)
		if (ai.GetTeamUnit(Id(gSrUnit[uint(srI)])) is null) {
			gSrUnit.removeAt(uint(srI));
			gSrRole.removeAt(uint(srI));
		}
	for (int srI = int(gSrBanId.length()) - 1; srI >= 0; --srI)
		if (ai.frame >= gSrBanTo[uint(srI)]) {
			gSrBanId.removeAt(uint(srI));
			gSrBanTo.removeAt(uint(srI));
		}
	if (gSrUnit.length() == 0) {
		gSrOut = false;
		return;
	}
	// The rally: our shipyard nearest home.
	float srYd = 1e9f;
	for (uint srF = 0; srF < Factory::gFacUnits.length(); ++srF) {
		CCircuitUnit@ srFu = Factory::gFacUnits[srF];
		if ((srFu is null) || (srFu.circuitDef is null) || (Market::PlantClass(int(srFu.circuitDef.id)) != Market::PC_WATER))
			continue;
		const AIFloat3 srFp = srFu.GetPos(ai.frame);
		const float srDd = srFp.distance2D(Builder::gHomePos);
		if (srDd < srYd) {
			srYd = srDd;
			gSrRally = srFp;
		}
	}
	// review 105: not the yard's own footprint (the waiting pack would block its exit): 600 out to sea from it, away
	// from home or to either side, where the water is deep enough; else the yard.
	if (srYd < 1e8f) {
		AIFloat3 srOut = gSrRally - Builder::gHomePos;
		srOut.y = 0.f;
		if (srOut.SqLength2D() < 1.f)
			srOut = AIFloat3(1.f, 0.f, 0.f);
		srOut.SafeNormalize2D();
		const AIFloat3 srSide(-srOut.z, 0.f, srOut.x);
		for (int srK = 0; srK < 3; ++srK) {
			const AIFloat3 srDir = (srK == 0) ? srOut : ((srK == 1) ? srSide : (srSide * -1.f));
			const AIFloat3 srQ = gSrRally + srDir * 600.f;
			if (OnMap(srQ) && (ai.GetElevationAt(srQ) < -20.f)) {
				gSrRally = srQ;
				break;
			}
		}
	}
	if (srYd >= 1e8f) {
		CCircuitUnit@ srU0 = ai.GetTeamUnit(Id(gSrUnit[0]));
		if (srU0 !is null)
			gSrRally = srU0.GetPos(ai.frame);
	}
	gSrRallyOk = true;
	// The guard: the first share of the held, kept before any pack.
	int srHeld = int(gSrUnit.length());
	int srWantG = 0;
	if (srHeld >= 2) {
		srWantG = int(float(srHeld) * ai.GetTunable("apex_sub_home_share", TUNE_SUB_HOME_SHARE));
		if (srWantG < 1)
			srWantG = 1;
	}
	int srG = 0, srRaid = 0, srReady = 0;
	for (uint srI = 0; srI < gSrUnit.length(); ++srI) {
		if (gSrRole[srI] == 1)
			++srG;
		else if (gSrRole[srI] == 2)
			++srRaid;
	}
	for (uint srI = 0; (srI < gSrUnit.length()) && (srG < srWantG); ++srI) {
		if (gSrRole[srI] == 0) {
			gSrRole[srI] = 1;
			++srG;
			gSrGuardAt = 0;
		}
	}
	if (ai.frame >= gSrGuardAt) {
		gSrGuardAt = ai.frame + 30 * SECOND;
		SrOrder(1, 2, gSrRally);
	}
	for (uint srI = 0; srI < gSrUnit.length(); ++srI) {
		if (gSrRole[srI] != 0)
			continue;
		CCircuitUnit@ srU = ai.GetTeamUnit(Id(gSrUnit[srI]));
		if (srU is null)
			continue;
		const AIFloat3 srP = srU.GetPos(ai.frame);
		if (srP.distance2D(gSrRally) <= 600.f)
			++srReady;
		else if (srU.CmdQueueSize() == 0)
			srU.CmdMoveTo(gSrRally);
	}
	if (!gSrOut) {
		int srN = int(ai.GetTunable("apex_sub_raid_n", TUNE_SUB_RAID_N));
		if (srN < 1)
			srN = 1;
		if (srReady < srN)
			return;
		AIFloat3 srTo;
		const int srTid = SrPick(gSrRally, 0.f, srTo);
		if (srTid < 0)
			return;
		srRaid = 0;
		for (uint srI = 0; srI < gSrUnit.length(); ++srI) {
			if (gSrRole[srI] != 0)
				continue;
			CCircuitUnit@ srU = ai.GetTeamUnit(Id(gSrUnit[srI]));
			if ((srU !is null) && (srU.GetPos(ai.frame).distance2D(gSrRally) <= 600.f)) {
				gSrRole[srI] = 2;
				++srRaid;
			}
		}
		gSrOut = true;
		gSrLaunchN = srRaid;
		gSrTid = srTid;
		gSrAt = srTo;
		gSrBestD = 1e9f;
		gSrProgAt = ai.frame;
		gSrOrdAt = ai.frame + 20 * SECOND;
		SrOrder(2, 1, gSrAt);
		SrLog("launch", srRaid, gSrAt);
		return;
	}
	// Out: the pack's middle.
	float srX = 0.f, srZ = 0.f;
	for (uint srI = 0; srI < gSrUnit.length(); ++srI) {
		if (gSrRole[srI] != 2)
			continue;
		CCircuitUnit@ srU = ai.GetTeamUnit(Id(gSrUnit[srI]));
		if (srU is null)
			continue;
		const AIFloat3 srP = srU.GetPos(ai.frame);
		srX += srP.x;
		srZ += srP.z;
	}
	float srKeep = ai.GetTunable("apex_sub_raid_keep", TUNE_SUB_RAID_KEEP);
	if ((srRaid <= 0) || (float(srRaid) < srKeep * float(gSrLaunchN))) {
		for (uint srI = 0; srI < gSrUnit.length(); ++srI)
			if (gSrRole[srI] == 2)
				gSrRole[srI] = 0;
		SrOrder(0, 0, gSrRally);
		gSrOut = false;
		SrLog("home", srRaid, gSrRally);
		return;
	}
	const AIFloat3 srMid(srX / float(srRaid), 0.f, srZ / float(srRaid));
	// The target still known where we look?
	bool srAlive = false;
	const int srTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int srE = 0; (srE < srTotal) && !srAlive; ++srE) {
		if (int(aiEnemyMgr.GetEnemyUnitIdAt(srE)) != gSrTid)
			continue;
		const int srLos = aiEnemyMgr.GetEnemyUnitLosAt(srE);
		const int srTd = aiEnemyMgr.GetEnemyUnitDefAt(srE);
		if ((srLos >= 0) && ((srLos & (8 | 32 | 64)) == 0)
			&& !(Catalog::ValidId(srTd) && Catalog::gMobile[srTd] && ((srLos & 3) == 0))) {   // review 105: as SrPick
			srAlive = true;
			gSrAt = aiEnemyMgr.GetEnemyUnitPosAt(srE);
		}
	}
	const float srD = srMid.distance2D(gSrAt);
	if (srAlive && (srD < gSrBestD - 200.f)) {
		gSrBestD = srD;
		gSrProgAt = ai.frame;
	}
	string srWhy = "";
	if (!srAlive) {
		srWhy = "kill";
	} else if (ai.frame - gSrProgAt > ((srD > 600.f) ? 60 : 90) * SECOND) {   // review 105: there and not killing it too
		srWhy = "ban";
		gSrBanId.insertLast(gSrTid);
		gSrBanTo.insertLast(ai.frame + 300 * SECOND);
	}
	if (srWhy.length() > 0) {
		AIFloat3 srTo;
		const int srTid = SrPick(srMid, 3000.f, srTo);
		SrLog(srWhy, srRaid, gSrAt);
		if (srTid < 0) {
			for (uint srI = 0; srI < gSrUnit.length(); ++srI)
				if (gSrRole[srI] == 2)
					gSrRole[srI] = 0;
			SrOrder(0, 0, gSrRally);
			gSrOut = false;
			SrLog("home", srRaid, gSrRally);
			return;
		}
		gSrTid = srTid;
		gSrAt = srTo;
		gSrBestD = 1e9f;
		gSrProgAt = ai.frame;
		gSrOrdAt = ai.frame + 20 * SECOND;
		SrOrder(2, 1, gSrAt);
		SrLog("target", srRaid, gSrAt);
		return;
	}
	if (ai.frame >= gSrOrdAt) {
		gSrOrdAt = ai.frame + 20 * SECOND;
		SrOrder(2, 1, gSrAt);
	}
}

// apex-patch (local) 127: ISTHMUS HOVER RAIDS (user 2026-12-18: "go for opposite players sea seat, after that hit
// their Tech (8, 9) and Air (14,15)"; spec docs/superpowers/specs/2026-12-18-apex-isthmus-hover-raids-design.md). At
// seats 5 and 4, every armed hover of ours that hits ground is held from its first task and waits at a rally by our
// hover platform. A pack of at least apex_isth_hover_min whose cost is at least apex_isth_hover_margin x the enemy's
// armed metal within 1000 of the target fight-moves there as one; targets go in table order and wrap. A target is done
// when the pack stands within 400 of it and sees under 100 metal of buildings within 800; a pack below
// apex_isth_hover_keep of its launch count goes back; one that gets no nearer in 60 s bans the target
// apex_isth_hover_ban_s and moves on.
// ACCEPTED: raiders away do not defend; hovers from our land plants at those seats are held too.
const uint HR_W = 9;   // seat, then x, z of targets 0..3
array<float> gHrTab = {
	5.f, 5876.f, 740.f, 7400.f, 1200.f, 11400.f, 1900.f, 10150.f, 600.f,
	4.f, 5787.f, 10600.f, 4800.f, 11100.f, 900.f, 10400.f, 2200.f, 11750.f };
array<int> gHrUnit;
array<int> gHrRole;          // 0 waiting at the rally, 2 out
array<int> gHrBanTo = {-1, -1, -1, -1};
int gHrK = 0;                // the current target
int gHrTickAt = -999999, gHrLaunchN = 0, gHrProgAt = 0, gHrOrdAt = 0, gHrTakeLogN = 0;
float gHrBestD = 0.f;
bool gHrOut = false, gHrRallyOk = false;
int gHrHoldLogAt = 0;   // apex-patch (local) 130: why a pack waits
AIFloat3 gHrRally;
bool HrOn()
{
	return Market::HvOn();
}
bool HrTake(CCircuitUnit@ hrU)
{
	if ((hrU is null) || (hrU.circuitDef is null))
		return false;
	const int hrD = int(hrU.circuitDef.id);
	if (!Catalog::ValidId(hrD) || !Catalog::gMobile[hrD] || Catalog::gBuilder[hrD] || !Catalog::gHitsLand[hrD]
		|| (Catalog::gSurfDps[hrD] <= 0.f) || !HrOn() || !Market::IsHoverDef(hrD))
		return false;
	if (gHrUnit.find(int(hrU.id)) >= 0)
		return true;
	gHrUnit.insertLast(int(hrU.id));
	gHrRole.insertLast(0);
	IUnitTask@ hrT = hrU.task;
	if (hrT !is null)
		hrT.RemoveUnit(hrU);
	hrU.SetScriptFree(true);
	if (gHrRallyOk || HrRallyCalc())   // review 127: never the unset (0,0) rally
		hrU.CmdMoveTo(gHrRally);
	else
		hrU.CmdMoveTo(hrU.GetPos(ai.frame));
	if (int(gHrUnit.length()) >= gHrTakeLogN + 4) {
		gHrTakeLogN = int(gHrUnit.length());
		AiLog(Factory::T() + "apex: isth-hover t=" + ai.teamId + " ev=take n=" + gHrUnit.length());
	}
	return true;
}
void HrRelease(uint hrI)
{
	if (hrI >= gHrUnit.length())
		return;
	CCircuitUnit@ hrU = ai.GetTeamUnit(Id(gHrUnit[hrI]));
	gHrUnit.removeAt(hrI);
	gHrRole.removeAt(hrI);
	if (hrU !is null) {
		hrU.SetScriptFree(false);
		hrU.CmdStop();
	}
}
AIFloat3 HrAt(int hrK)
{
	uint hrRow = 1;   // apex-patch (local) 128: no `0u` literals in this AngelScript
	if (Market::gIsSeat == 5)
		hrRow = 0;
	AIFloat3 hrP(gHrTab[hrRow * HR_W + 1 + uint(hrK) * 2], 0.f, gHrTab[hrRow * HR_W + 2 + uint(hrK) * 2]);
	hrP.y = ai.GetElevationAt(hrP);
	return hrP;
}
// The next target from hrFrom on (itself included) that is not banned, or -1.
int HrNext(int hrFrom)
{
	for (int hrS = 0; hrS < 4; ++hrS) {
		const int hrK = (hrFrom + hrS) % 4;
		if (ai.frame >= gHrBanTo[uint(hrK)])
			return hrK;
	}
	return -1;
}
// Enemy buildings in sight or on radar within hrR of hrP, in metal.
float HrFoeBuildM(const AIFloat3& in hrP, float hrR)
{
	float hrM = 0.f;
	const int hrTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int hrE = 0; hrE < hrTotal; ++hrE) {
		const int hrD = aiEnemyMgr.GetEnemyUnitDefAt(hrE);
		if (!Catalog::ValidId(hrD) || Catalog::gMobile[hrD] || Catalog::gFlyer[hrD])
			continue;
		const int hrLos = aiEnemyMgr.GetEnemyUnitLosAt(hrE);
		if ((hrLos < 0) || ((hrLos & (8 | 32 | 64)) != 0))
			continue;
		if (aiEnemyMgr.GetEnemyUnitPosAt(hrE).distance2D(hrP) <= hrR)
			hrM += Catalog::gCostM[hrD];
	}
	return hrM;
}
void HrOrder(int hrRole, bool hrFight, const AIFloat3& in hrTo, bool hrIdleOnly)
{
	for (uint hrI = 0; hrI < gHrUnit.length(); ++hrI) {
		if (gHrRole[hrI] != hrRole)
			continue;
		CCircuitUnit@ hrU = ai.GetTeamUnit(Id(gHrUnit[hrI]));
		if ((hrU is null) || (hrIdleOnly && (hrU.CmdQueueSize() > 0)))
			continue;
		if (hrFight)
			hrU.CmdFightTo(hrTo);
		else
			hrU.CmdMoveTo(hrTo);
	}
}
void HrLog(const string& in hrEv, const string& in hrMore)
{
	AiLog(Factory::T() + "apex: isth-hover t=" + ai.teamId + " seat=" + Market::gIsSeat + " ev=" + hrEv + " tgt=" + gHrK
		+ " held=" + gHrUnit.length() + hrMore);
}
void HrHome()
{
	for (uint hrI = 0; hrI < gHrUnit.length(); ++hrI)
		gHrRole[hrI] = 0;
	HrOrder(0, false, gHrRally, false);
	gHrOut = false;
}
// Aim the out pack at target hrK (fresh progress clock).
void HrAim(int hrK)
{
	gHrK = hrK;
	gHrBestD = 1e9f;
	gHrProgAt = ai.frame;
	gHrOrdAt = ai.frame + 30 * SECOND;
	HrOrder(2, true, HrAt(hrK), false);
}
// The rally: our hover platform nearest the first island, 400 out over deep water (toward the target, else to either
// side: review 127, as 105, so the pack does not block the platform's exit); else the platform, else the island.
bool HrRallyCalc()
{
	AIFloat3 hrIsle;
	if (!Market::IlFirstIsle(hrIsle))
		return false;
	gHrRally = hrIsle;
	gHrRallyOk = true;
	CCircuitDef@ hrPd = Market::IlHoverDef();
	if (hrPd is null)
		return true;
	array<CCircuitUnit@>@ hrPs = ai.GetOwnUnitsOfDef(hrPd, hrIsle, 1500.f);
	float hrBest = 1e9f;
	if (hrPs !is null)
		for (uint hrJ = 0; hrJ < hrPs.length(); ++hrJ) {
			if (hrPs[hrJ] is null)
				continue;
			const AIFloat3 hrPp = hrPs[hrJ].GetPos(ai.frame);
			if (hrPp.distance2D(hrIsle) < hrBest) {
				hrBest = hrPp.distance2D(hrIsle);
				gHrRally = hrPp;
			}
		}
	if (hrBest >= 1e8f)
		return true;
	AIFloat3 hrDir = HrAt(gHrK) - gHrRally;
	hrDir.y = 0.f;
	if (hrDir.SqLength2D() < 1.f)
		hrDir = AIFloat3(1.f, 0.f, 0.f);
	hrDir.SafeNormalize2D();
	const AIFloat3 hrSide(-hrDir.z, 0.f, hrDir.x);
	for (int hrS = 0; hrS < 3; ++hrS) {
		const AIFloat3 hrW = (hrS == 0) ? hrDir : ((hrS == 1) ? hrSide : (hrSide * -1.f));
		const AIFloat3 hrQ = gHrRally + hrW * 400.f;
		if (OnMap(hrQ) && (ai.GetElevationAt(hrQ) < -20.f)) {
			gHrRally = hrQ;
			break;
		}
	}
	return true;
}
void HrTick()
{
	if (ai.frame - gHrTickAt < 5 * SECOND)
		return;
	gHrTickAt = ai.frame;
	if (!HrOn()) {
		while (gHrUnit.length() > 0)
			HrRelease(gHrUnit.length() - 1);
		gHrOut = false;
		return;
	}
	for (int hrI = int(gHrUnit.length()) - 1; hrI >= 0; --hrI)
		if (ai.GetTeamUnit(Id(gHrUnit[uint(hrI)])) is null) {
			gHrUnit.removeAt(uint(hrI));
			gHrRole.removeAt(uint(hrI));
		}
	if (gHrUnit.length() == 0) {
		gHrOut = false;
		return;
	}
	if (!HrRallyCalc())
		return;
	if (!gHrOut) {
		int hrReady = 0;
		float hrPackM = 0.f;
		for (uint hrI = 0; hrI < gHrUnit.length(); ++hrI) {
			CCircuitUnit@ hrU = ai.GetTeamUnit(Id(gHrUnit[hrI]));
			if (hrU is null)
				continue;
			if (hrU.GetPos(ai.frame).distance2D(gHrRally) <= 600.f) {
				++hrReady;
				hrPackM += Catalog::gCostM[int(hrU.circuitDef.id)];
			} else if (hrU.CmdQueueSize() == 0)
				hrU.CmdMoveTo(gHrRally);
		}
		const int hrK = HrNext(gHrK);
		if (hrK < 0)
			return;
		gHrK = hrK;
		const float hrFoeM = ai.GetEnemyArmedCostNear(HrAt(hrK), 1000.f);
		if ((hrReady < int(ai.GetTunable("apex_isth_hover_min", TUNE_ISTH_HOVER_MIN)))
			|| (hrPackM < ai.GetTunable("apex_isth_hover_margin", TUNE_ISTH_HOVER_MARGIN) * hrFoeM))
		{
			// apex-patch (local) 130: 127's pack of 8 waited silently all game (2026-12-18)
			if (ai.frame >= gHrHoldLogAt) {
				gHrHoldLogAt = ai.frame + 60 * SECOND;
				HrLog("hold", " ready=" + hrReady + " packM=" + int(hrPackM) + " foeM=" + int(hrFoeM) + " rally="
					+ int(gHrRally.x) + "," + int(gHrRally.z));
			}
			return;
		}
		int hrN = 0;
		for (uint hrI = 0; hrI < gHrUnit.length(); ++hrI) {
			CCircuitUnit@ hrU = ai.GetTeamUnit(Id(gHrUnit[hrI]));
			if ((hrU !is null) && (hrU.GetPos(ai.frame).distance2D(gHrRally) <= 600.f)) {
				gHrRole[hrI] = 2;
				++hrN;
			}
		}
		gHrOut = true;
		gHrLaunchN = hrN;
		HrAim(hrK);
		const AIFloat3 hrAt = HrAt(hrK);
		HrLog("launch", " at=" + int(hrAt.x) + "," + int(hrAt.z) + " n=" + hrN + " packM=" + int(hrPackM) + " foeM="
			+ int(hrFoeM));
		return;
	}
	// Out: the pack's middle and its nearest member.
	const AIFloat3 hrTo = HrAt(gHrK);
	int hrOutN = 0;
	float hrX = 0.f, hrZ = 0.f, hrNear = 1e9f;
	for (uint hrI = 0; hrI < gHrUnit.length(); ++hrI) {
		if (gHrRole[hrI] != 2)
			continue;
		CCircuitUnit@ hrU = ai.GetTeamUnit(Id(gHrUnit[hrI]));
		if (hrU is null)
			continue;
		const AIFloat3 hrP = hrU.GetPos(ai.frame);
		hrX += hrP.x;
		hrZ += hrP.z;
		++hrOutN;
		if (hrP.distance2D(hrTo) < hrNear)
			hrNear = hrP.distance2D(hrTo);
	}
	if ((hrOutN <= 0) || (float(hrOutN) < ai.GetTunable("apex_isth_hover_keep", TUNE_ISTH_HOVER_KEEP) * float(gHrLaunchN))) {
		HrLog("back", " why=losses n=" + hrOutN + " of=" + gHrLaunchN);
		HrHome();
		return;
	}
	for (uint hrI = 0; hrI < gHrUnit.length(); ++hrI) {   // review 127: hovers taken while the pack is out
		if (gHrRole[hrI] != 0)
			continue;
		CCircuitUnit@ hrU = ai.GetTeamUnit(Id(gHrUnit[hrI]));
		if ((hrU !is null) && (hrU.CmdQueueSize() == 0) && (hrU.GetPos(ai.frame).distance2D(gHrRally) > 600.f))
			hrU.CmdMoveTo(gHrRally);
	}
	const AIFloat3 hrMid(hrX / float(hrOutN), 0.f, hrZ / float(hrOutN));
	if (hrNear < gHrBestD - 200.f) {
		gHrBestD = hrNear;
		gHrProgAt = ai.frame;
	}
	int hrNextK = -2;   // -2 stay on target
	if ((hrMid.distance2D(hrTo) <= 400.f) && (HrFoeBuildM(hrTo, 800.f) < 100.f)) {
		HrLog("done", "");
		hrNextK = HrNext((gHrK + 1) % 4);
		if (hrNextK == gHrK) {   // review 127: the only open target is this one: home, and come again
			HrHome();
			return;
		}
	} else if (ai.frame - gHrProgAt > 60 * SECOND) {
		gHrBanTo[uint(gHrK)] = ai.frame + int(ai.GetTunable("apex_isth_hover_ban_s", TUNE_ISTH_HOVER_BAN_S)) * SECOND;
		HrLog("ban", "");
		hrNextK = HrNext((gHrK + 1) % 4);
	}
	if (hrNextK == -1) {
		HrLog("back", " why=stuck n=" + hrOutN);
		HrHome();
		return;
	}
	if (hrNextK >= 0) {
		HrAim(hrNextK);
		return;
	}
	if (ai.frame >= gHrOrdAt) {
		gHrOrdAt = ai.frame + 30 * SECOND;
		HrOrder(2, true, hrTo, true);
	}
}

//------------------------------------------------------------------------------
// apex-patch (local) 214 (spec docs/superpowers/specs/2026-12-21-apex-float-aggression-design.md D4): HOVER RAID PACKS ON EVERY MAP (user
// 2026-12-21: "hovers build raid parties, and raid more often"). 127's rules for any seat that owns a hover plant: every armed hover
// that hits ground is held at a rally by the plant; a pack of at least apex_hover_raid_min (half of it, at least 2, while the seat
// floats) whose metal is at least apex_hover_raid_margin x the enemy's armed metal within 1000 of the target fight-moves there as one.
// Targets are the seen enemy economy and tech buildings (energy, converters, extractors, plants, nanos) in 800 cells, ranked by their
// metal over the armed metal near them, the nearest first among near ties. A pack under apex_hover_raid_keep of its launch count goes
// back; one that gets no nearer in 60 s bans the target apex_hover_raid_ban_s. On Supreme Isthmus at 127's seats HrOn holds and 127's
// own table stays in charge (FhrOn is false there).
// ACCEPTED: raiders away do not defend (as 127); a hover with no path to the target stands until the ban moves the pack on.
//------------------------------------------------------------------------------
const int FHR_DONE_BAN_S = 120;   // a target the pack cleared is not picked again from the old list for this long
array<int> gFhrUnit;
array<int> gFhrRole;                  // 0 waiting at the rally, 2 out
array<AIFloat3> gFhrBanAt;
array<int> gFhrBanTo;
array<AIFloat3> gFhrTgPos;            // seen targets
array<float> gFhrTgScore;             // ...and their value over the armed metal near them
int gFhrTgAt = -999999;
int gFhrPlantAt = -999999;
int gFhrPlantId = -1;                 // the lowest unit id of our hover plants, -1 none
int gFhrTickAt = -999999;
int gFhrLaunchN = 0;
int gFhrProgAt = 0;
int gFhrOrdAt = 0;
int gFhrTakeLogN = 0;
int gFhrHoldLogAt = 0;
int gFhrGoAt = 0;                     // the last frame the hold began or a pack launched or came home: 180 s of none gives the hold up
int gFhrRefuseTo = -1;                // no hover is taken before this frame
const int FHR_GIVEUP_S = 180;
const int FHR_REFUSE_S = 120;
float gFhrBestD = 0.f;
bool gFhrOut = false;
bool gFhrRallyOk = false;
AIFloat3 gFhrRally;
AIFloat3 gFhrTo;

void FhrPlantRefresh()
{
	if (ai.frame < gFhrPlantAt)
		return;
	gFhrPlantAt = ai.frame + 10 * SECOND;
	gFhrPlantId = -1;
	for (uint fhI = 0; fhI < Factory::gFacUnits.length(); ++fhI) {
		CCircuitUnit@ fhF = Factory::gFacUnits[fhI];
		if ((fhF is null) || (fhF.circuitDef is null) || (Market::FcyKind(int(fhF.circuitDef.id)) != 3))
			continue;
		if ((gFhrPlantId < 0) || (int(fhF.id) < gFhrPlantId))
			gFhrPlantId = int(fhF.id);
	}
}

// the seat owns a hover plant and 127's table is not in charge
bool FhrOn()
{
	if ((ai.GetTunable("apex_hover_raid", TUNE_HOVER_RAID) <= 0.f) || HrOn())
		return false;
	FhrPlantRefresh();
	return gFhrPlantId >= 0;
}

// the rally: 350 out from our first hover plant toward the enemy, so the pack does not block its exit
bool FhrRallyCalc()
{
	if (gFhrPlantId < 0)
		return false;
	CCircuitUnit@ fhP = ai.GetTeamUnit(Id(gFhrPlantId));
	if (fhP is null)
		return false;
	const AIFloat3 fhAt = fhP.GetPos(ai.frame);
	AIFloat3 fhDir = Front::FoeAnchor() - fhAt;
	fhDir.y = 0.f;
	if (fhDir.SqLength2D() < 1.f)
		fhDir = AIFloat3(1.f, 0.f, 0.f);
	fhDir.SafeNormalize2D();
	AIFloat3 fhQ = fhAt + fhDir * 350.f;
	if (!OnMap(fhQ))
		fhQ = fhAt;
	fhQ.y = ai.GetElevationAt(fhQ);
	gFhrRally = fhQ;
	gFhrRallyOk = true;
	return true;
}

bool FhrTake(CCircuitUnit@ fhU)
{
	if ((fhU is null) || (fhU.circuitDef is null))
		return false;
	const int fhD = int(fhU.circuitDef.id);
	if (!Market::FcyArmedShape(fhD) || !Market::FcyIsHover(fhD) || (ai.frame < gFhrRefuseTo) || !FhrOn())
		return false;
	if (gFhrUnit.find(int(fhU.id)) >= 0)
		return true;
	if (gFhrUnit.length() == 0)
		gFhrGoAt = ai.frame;
	gFhrUnit.insertLast(int(fhU.id));
	gFhrRole.insertLast(0);
	IUnitTask@ fhT = fhU.task;
	if (fhT !is null)
		fhT.RemoveUnit(fhU);
	fhU.SetScriptFree(true);
	if (gFhrRallyOk || FhrRallyCalc())
		fhU.CmdMoveTo(gFhrRally);
	else
		fhU.CmdMoveTo(fhU.GetPos(ai.frame));
	if (int(gFhrUnit.length()) >= gFhrTakeLogN + 4) {
		gFhrTakeLogN = int(gFhrUnit.length());
		AiLog(Factory::T() + "apex: hover-raid t=" + ai.teamId + " ev=take n=" + gFhrUnit.length());
	}
	return true;
}

void FhrRelease(uint fhI)
{
	if (fhI >= gFhrUnit.length())
		return;
	CCircuitUnit@ fhU = ai.GetTeamUnit(Id(gFhrUnit[fhI]));
	gFhrUnit.removeAt(fhI);
	gFhrRole.removeAt(fhI);
	if (fhU !is null) {
		fhU.SetScriptFree(false);
		fhU.CmdStop();
	}
}

void FhrLog(const string& in fhEv, const string& in fhMore)
{
	AiLog(Factory::T() + "apex: hover-raid t=" + ai.teamId + " ev=" + fhEv + " held=" + gFhrUnit.length() + fhMore);
}

void FhrOrder(int fhRole, bool fhFight, const AIFloat3& in fhTo, bool fhIdleOnly)
{
	for (uint fhI = 0; fhI < gFhrUnit.length(); ++fhI) {
		if (gFhrRole[fhI] != fhRole)
			continue;
		CCircuitUnit@ fhU = ai.GetTeamUnit(Id(gFhrUnit[fhI]));
		if ((fhU is null) || (fhIdleOnly && (fhU.CmdQueueSize() > 0)))
			continue;
		if (fhFight)
			fhU.CmdFightTo(fhTo);
		else
			fhU.CmdMoveTo(fhTo);
	}
}

void FhrHome()
{
	for (uint fhI = 0; fhI < gFhrUnit.length(); ++fhI)
		gFhrRole[fhI] = 0;
	FhrOrder(0, false, gFhrRally, false);
	gFhrOut = false;
	gFhrGoAt = ai.frame;
}

bool FhrBanned(const AIFloat3& in fhP)
{
	for (uint fhI = 0; fhI < gFhrBanAt.length(); ++fhI) {
		if ((ai.frame < gFhrBanTo[fhI]) && (fhP.distance2D(gFhrBanAt[fhI]) < 600.f))
			return true;
	}
	return false;
}

void FhrBan(const AIFloat3& in fhP, int fhS)
{
	gFhrBanAt.insertLast(fhP);
	gFhrBanTo.insertLast(ai.frame + fhS * SECOND);
	gFhrTgAt = -999999;   // the list is rebuilt at the next pick
	if (gFhrBanAt.length() > 24) {
		gFhrBanAt.removeAt(0);
		gFhrBanTo.removeAt(0);
	}
}

// the seen enemy economy and tech buildings in 800-elmo cells, the eight richest, scored by their metal over the armed metal near
// them; rebuilt every 10 s at most
void FhrTargets()
{
	if (ai.frame < gFhrTgAt)
		return;
	gFhrTgAt = ai.frame + 10 * SECOND;
	gFhrTgPos.resize(0);
	gFhrTgScore.resize(0);
	array<int> fhKey;
	array<float> fhM;
	array<float> fhX;
	array<float> fhZ;
	const int fhTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int fhE = 0; fhE < fhTotal; ++fhE) {
		const int fhD = aiEnemyMgr.GetEnemyUnitDefAt(fhE);
		if (!Catalog::ValidId(fhD) || Catalog::gMobile[fhD] || Catalog::gFlyer[fhD])
			continue;
		if ((Catalog::gMakeE[fhD] <= 0.f) && (Catalog::gConvCapacity[fhD] <= 0.f) && (Catalog::gExtractsM[fhD] <= 0.f)
			&& (Catalog::gBuildPower[fhD] <= 0.f) && (Catalog::gBuildsList[fhD].length() == 0))
			continue;
		const int fhLos = aiEnemyMgr.GetEnemyUnitLosAt(fhE);
		if ((fhLos < 0) || ((fhLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 fhP = aiEnemyMgr.GetEnemyUnitPosAt(fhE);
		if (!OnMap(fhP))
			continue;
		const int fhK = int(fhP.x / 800.f) * 1000 + int(fhP.z / 800.f);
		int fhJ = fhKey.find(fhK);
		if (fhJ < 0) {
			fhKey.insertLast(fhK);
			fhM.insertLast(0.f);
			fhX.insertLast(0.f);
			fhZ.insertLast(0.f);
			fhJ = int(fhKey.length()) - 1;
		}
		const float fhC = Catalog::gCostM[fhD];
		fhM[uint(fhJ)] += fhC;
		fhX[uint(fhJ)] += fhP.x * fhC;
		fhZ[uint(fhJ)] += fhP.z * fhC;
	}
	for (uint fhN = 0; (fhN < 8) && (fhKey.length() > 0); ++fhN) {
		uint fhB = 0;
		for (uint fhJ2 = 1; fhJ2 < fhKey.length(); ++fhJ2) {
			if (fhM[fhJ2] > fhM[fhB])
				fhB = fhJ2;
		}
		if (fhM[fhB] <= 0.f)
			break;
		AIFloat3 fhC2(fhX[fhB] / fhM[fhB], 0.f, fhZ[fhB] / fhM[fhB]);
		fhC2.y = ai.GetElevationAt(fhC2);
		gFhrTgPos.insertLast(fhC2);
		gFhrTgScore.insertLast(fhM[fhB] / (100.f + ai.GetEnemyArmedCostNear(fhC2, 800.f)));
		fhM[fhB] = 0.f;
	}
}

// the best target not banned: the highest score, the nearest to fhFrom among scores within 5%
bool FhrPick(const AIFloat3& in fhFrom, AIFloat3& out fhTo)
{
	FhrTargets();
	int fhBest = -1;
	float fhBestS = 0.f;
	float fhBestD = 0.f;
	for (uint fhI = 0; fhI < gFhrTgPos.length(); ++fhI) {
		if (FhrBanned(gFhrTgPos[fhI]))
			continue;
		const float fhS = gFhrTgScore[fhI];
		const float fhD = gFhrTgPos[fhI].distance2D(fhFrom);
		if ((fhBest < 0) || (fhS > fhBestS * 1.05f) || ((fhS >= fhBestS * 0.95f) && (fhD < fhBestD))) {
			fhBest = int(fhI);
			fhBestS = fhS;
			fhBestD = fhD;
		}
	}
	if (fhBest < 0)
		return false;
	fhTo = gFhrTgPos[uint(fhBest)];
	return true;
}

// Aim the out pack at fhTo (fresh progress clock).
void FhrAim(const AIFloat3& in fhTo)
{
	gFhrTo = fhTo;
	gFhrBestD = 1e9f;
	gFhrProgAt = ai.frame;
	gFhrOrdAt = ai.frame + 30 * SECOND;
	FhrOrder(2, true, gFhrTo, false);
}

void FhrTick()
{
	if (ai.frame - gFhrTickAt < 5 * SECOND)
		return;
	gFhrTickAt = ai.frame;
	if (!FhrOn()) {
		while (gFhrUnit.length() > 0)
			FhrRelease(gFhrUnit.length() - 1);
		gFhrOut = false;
		return;
	}
	for (int fhI = int(gFhrUnit.length()) - 1; fhI >= 0; --fhI) {
		if (ai.GetTeamUnit(Id(gFhrUnit[uint(fhI)])) is null) {
			gFhrUnit.removeAt(uint(fhI));
			gFhrRole.removeAt(uint(fhI));
		}
	}
	if (gFhrUnit.length() == 0) {
		gFhrOut = false;
		return;
	}
	if (!FhrRallyCalc())
		return;
	if (!gFhrOut && (ai.frame - gFhrGoAt > FHR_GIVEUP_S * SECOND)) {   // no target, or the pack never ready: the hovers go back to the army
		FhrLog("giveup", " refuse=" + FHR_REFUSE_S);
		while (gFhrUnit.length() > 0)
			FhrRelease(gFhrUnit.length() - 1);
		gFhrRefuseTo = ai.frame + FHR_REFUSE_S * SECOND;
		return;
	}
	if (!gFhrOut) {
		int fhReady = 0;
		float fhPackM = 0.f;
		for (uint fhJ = 0; fhJ < gFhrUnit.length(); ++fhJ) {
			CCircuitUnit@ fhU = ai.GetTeamUnit(Id(gFhrUnit[fhJ]));
			if ((fhU is null) || (fhU.circuitDef is null))
				continue;
			if (fhU.GetPos(ai.frame).distance2D(gFhrRally) <= 600.f) {
				++fhReady;
				fhPackM += Catalog::gCostM[int(fhU.circuitDef.id)];
			} else if (fhU.CmdQueueSize() == 0) {
				fhU.CmdMoveTo(gFhrRally);
			}
		}
		AIFloat3 fhTo;
		if (!FhrPick(gFhrRally, fhTo))
			return;
		int fhMin = int(ai.GetTunable("apex_hover_raid_min", TUNE_HOVER_RAID_MIN));
		if (Market::FloatOn()) {   // a seat that floats raids with half the pack, at least 2
			fhMin = fhMin / 2;
			if (fhMin < 2)
				fhMin = 2;
		}
		const float fhFoeM = ai.GetEnemyArmedCostNear(fhTo, 1000.f);
		if ((fhReady < fhMin) || (fhPackM < ai.GetTunable("apex_hover_raid_margin", TUNE_HOVER_RAID_MARGIN) * fhFoeM)) {
			if (ai.frame >= gFhrHoldLogAt) {
				gFhrHoldLogAt = ai.frame + 60 * SECOND;
				FhrLog("hold", " ready=" + fhReady + "/" + fhMin + " packM=" + int(fhPackM) + " foeM=" + int(fhFoeM)
					+ " tgt=" + int(fhTo.x) + "," + int(fhTo.z));
			}
			return;
		}
		int fhN = 0;
		for (uint fhJ = 0; fhJ < gFhrUnit.length(); ++fhJ) {
			CCircuitUnit@ fhU2 = ai.GetTeamUnit(Id(gFhrUnit[fhJ]));
			if ((fhU2 !is null) && (fhU2.GetPos(ai.frame).distance2D(gFhrRally) <= 600.f)) {
				gFhrRole[fhJ] = 2;
				++fhN;
			}
		}
		gFhrOut = true;
		gFhrGoAt = ai.frame;
		gFhrLaunchN = fhN;
		FhrAim(fhTo);
		FhrLog("launch", " at=" + int(fhTo.x) + "," + int(fhTo.z) + " n=" + fhN + " packM=" + int(fhPackM) + " foeM=" + int(fhFoeM)
			+ " float=" + (Market::FloatOn() ? 1 : 0));
		return;
	}
	// Out: the pack's middle and its nearest member.
	int fhOutN = 0;
	float fhX = 0.f, fhZ = 0.f, fhNear = 1e9f;
	for (uint fhJ = 0; fhJ < gFhrUnit.length(); ++fhJ) {
		if (gFhrRole[fhJ] != 2)
			continue;
		CCircuitUnit@ fhU3 = ai.GetTeamUnit(Id(gFhrUnit[fhJ]));
		if (fhU3 is null)
			continue;
		const AIFloat3 fhPos = fhU3.GetPos(ai.frame);
		fhX += fhPos.x;
		fhZ += fhPos.z;
		++fhOutN;
		if (fhPos.distance2D(gFhrTo) < fhNear)
			fhNear = fhPos.distance2D(gFhrTo);
	}
	if ((fhOutN <= 0) || (float(fhOutN) < ai.GetTunable("apex_hover_raid_keep", TUNE_HOVER_RAID_KEEP) * float(gFhrLaunchN))) {
		FhrLog("back", " why=losses n=" + fhOutN + " of=" + gFhrLaunchN);
		FhrHome();
		return;
	}
	for (uint fhJ = 0; fhJ < gFhrUnit.length(); ++fhJ) {   // hovers taken while the pack is out wait at the rally
		if (gFhrRole[fhJ] != 0)
			continue;
		CCircuitUnit@ fhU4 = ai.GetTeamUnit(Id(gFhrUnit[fhJ]));
		if ((fhU4 !is null) && (fhU4.CmdQueueSize() == 0) && (fhU4.GetPos(ai.frame).distance2D(gFhrRally) > 600.f))
			fhU4.CmdMoveTo(gFhrRally);
	}
	const AIFloat3 fhMid(fhX / float(fhOutN), 0.f, fhZ / float(fhOutN));
	if (fhNear < gFhrBestD - 200.f) {
		gFhrBestD = fhNear;
		gFhrProgAt = ai.frame;
	}
	bool fhMove = false;
	if ((fhMid.distance2D(gFhrTo) <= 400.f) && (HrFoeBuildM(gFhrTo, 800.f) < 100.f)) {
		FhrLog("done", " at=" + int(gFhrTo.x) + "," + int(gFhrTo.z));
		FhrBan(gFhrTo, FHR_DONE_BAN_S);
		fhMove = true;
	} else if (ai.frame - gFhrProgAt > 60 * SECOND) {
		FhrBan(gFhrTo, int(ai.GetTunable("apex_hover_raid_ban_s", TUNE_HOVER_RAID_BAN_S)));
		FhrLog("ban", " at=" + int(gFhrTo.x) + "," + int(gFhrTo.z));
		fhMove = true;
	}
	if (fhMove) {
		AIFloat3 fhNext;
		if (!FhrPick(gFhrTo, fhNext)) {
			FhrLog("back", " why=no-target n=" + fhOutN);
			FhrHome();
			return;
		}
		FhrAim(fhNext);
		FhrLog("next", " at=" + int(fhNext.x) + "," + int(fhNext.z) + " n=" + fhOutN);
		return;
	}
	if (ai.frame >= gFhrOrdAt) {
		gFhrOrdAt = ai.frame + 30 * SECOND;
		FhrOrder(2, true, gFhrTo, true);
	}
}

void UpdateRaidAsk()
{
	SrTick();   // apex-patch (local) 105
	HrTick();   // apex-patch (local) 127
	FhrTick();   // apex-patch (local) 214
	GgcTick();   // apex-patch (local) 142
	if (StockQuiet("raid"))
		return;
	if (ai.GetTunable("apex_raid_ask", TUNE_RAID_ASK) <= 0.f)
		return;
	RaidGridStep();
	if (NrOn())
		return;   // nnraid.as prices and pulls instead
	if ((ai.frame - gAskAt) < 5 * SECOND)
		return;
	gAskAt = ai.frame;

	// Forget claims whose unit never came back (died between the pull and the
	// re-election), or the list grows for the whole match.
	if (gAskClaim.length() > 32)
		gAskClaim.removeRange(0, gAskClaim.length() - 32);

	AIFloat3 at;
	float guard = 0.f;
	gAskHas = RaidTarget(at, guard);
	if (!gAskHas) {
		if (ai.frame >= gAskLogAt + 30 * SECOND) {
			gAskLogAt = ai.frame;
			AiLog(Factory::T() + "apex: raid ask -- no enemy ground seen"
				+ " (spots=" + Market::gAllSpots.length()
				+ " home=" + (Builder::gHomeSet ? "y" : "n") + ")");
		}
		return;
	}
	gAskTarget = at;
	gAskNeed = RaidPackNeed(at);

	// The pack we already have is every LIVE raid task, not the one handle we
	// happen to hold: the handle goes dead when the task completes or merges,
	// and reading 0 through it meant the "big enough, stop pulling" test never
	// fired. This also counts packs the C++ pool formed on its own, so the
	// director tops up rather than duplicating them.
	const float have = RaidPowerLive() + float(gAskClaim.length());
	if (have >= gAskNeed)
		return;   // the pack is already the size the ground asks for
	if (!RaidMayPull())
		return;

	// Take them out of whatever they are doing. RemoveUnit drops the unit to
	// idle and CIdleTask re-asks AiMakeTask, where the claim routes it onto the
	// pack -- the only way the script layer can move a unit between tasks.
	int pulled = 0;
	const int cap = 4;   // per pass, so one sweep cannot strip the line at once
	for (uint pass = 0; pass < 2; ++pass) {
		for (uint i = 0; (i < gSquads.length()) && (pulled < cap); ++i) {
			IUnitTask@ t = gSquads[i];
			if ((t is null) || t.IsDead() || (t is gAskTask) || IsFlankTask(t))
				continue;
			const int ft = t.GetFightType();
			// An escort is free to take when its worker is standing somewhere
			// already answered -- cover at the worker meets the wave that
			// reaches it -- and expensive to take when it is not.
			const bool escort = ft == int(Task::FightType::GUARD);
			if (!escort && (ft != int(Task::FightType::DEFEND)))
				continue;
			array<CCircuitUnit@>@ on = t.GetUnits();
			if ((on is null) || (on.length() == 0))
				continue;
			for (uint j = 0; (j < on.length()) && (pulled < cap); ++j) {
				CCircuitUnit@ u = on[j];
				if (!RaidWorthPulling(u) || (escort && !EscortSpare(u.id)))
					continue;
				// First pass takes only raiders; second takes anything, so a
				// raid still happens on a side whose lab makes none.
				const bool isRaider = u.circuitDef.IsRoleAny(Unit::Role::RAIDER.mask);
				if ((pass == 0) && !isRaider)
					continue;
				if (RaidClaimed(int(u.id)))
					continue;
				t.RemoveUnit(u);
				gAskClaim.insertLast(int(u.id));
				++pulled;
				++gAskPulled;
			}
		}
		if (pulled > 0)
			break;
	}

	if (ai.frame >= gAskLogAt + 30 * SECOND) {
		gAskLogAt = ai.frame;
		AiLog(Factory::T() + "apex: raid ask at=" + int(gAskTarget.x) + "," + int(gAskTarget.z)
			+ " guard=" + formatFloat(guard, "", 0, 1)
			+ " need=" + formatFloat(gAskNeed, "", 0, 1)
			+ " have=" + formatFloat(RaidPowerLive(), "", 0, 1)
			+ " claimed=" + gAskClaim.length()
			+ " pulled=" + gAskPulled
			+ (RaidMayPull() ? "" : " (base busy, not pulling)"));
	}
}

}  // namespace Military
