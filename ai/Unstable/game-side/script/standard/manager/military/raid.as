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

void UpdateRaidAsk()
{
	SrTick();   // apex-patch (local) 105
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
