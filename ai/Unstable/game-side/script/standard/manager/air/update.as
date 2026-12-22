namespace Air {

// Called from Military::AiMakeTask. True means "give this unit no task at all".
//
// There is no way to LAND an aircraft from AngelScript: CmdFindPad and CmdWait
// exist in C++ but only CmdMoveTo is registered, so the strongest available form
// of hiding is a unit with no orders, which hovers where it was built. That is
// weaker than the strategy asks for -- these planes are visible to anything that
// scouts our base -- but it does keep them off the map until the strike.
bool HoldsUnit(CCircuitUnit@ unit)
{
	ResolveDefs();
	const int id = unit.circuitDef.id;
	if (HvyHolds(unit))   // apex-patch (local) 199: a Tyrannus or Dragon is the heavy wing's (heavywing.as)
		return true;
	if (BsHolds(unit))   // apex-patch (local) 99m: on its one target (BsTick)
		return true;
	// apex-patch (local) 188: a spare fighter on a raid (spare.as) keeps its orders, whether it is on our wave or an ally's.
	// ACCEPTED: with its home base attacked by ground it finishes the raid first (gDefendHome opens only what comes below).
	if (FspTouring(unit.id))
		return true;
	if (Market::LiftHolds(unit))
		return true;
	if (IsLookDef(id) && (ShellLook(unit) || AtomicLookHolds(unit) || LookDispatch(unit)))
		return true;
	// A fighter on cover keeps its guard order; CoverWatch sends it home.
	if (Covering(unit.id))
		return true;
	if (FlightHolds(unit))
		return true;
	// A TORPEDO FLYER WITH NO FLOATING TARGET HAS NOTHING TO SHOOT ANYWHERE
	// ON THE MAP -- its weapons read zero surf and zero air threat -- yet
	// stock routing gave the ones we owned attack orders against land
	// armies, a flight into AA with nothing to fire (watched live, 118
	// lost). Held at home until enemy SUBS are actually seen -- the same
	// readable signal production prices them on; then stock naval targeting
	// may have them.
	// ...or SHIPS: a torpedo hits anything in the water, and on a water map
	// production bought them on the navy budget while this held them for want
	// of subs alone (none of 33 logged deaths was on a fighting task).
	if ((Catalog::gPower[id] > 1.f) && (Catalog::gSurfT[id] <= 0.01f)
		&& (Catalog::gAirT[id] <= 0.01f)
		&& (Market::EnemyWetCount() <= 0)
		&& (!Military::EnemyAfloat()
			|| (Military::EnemyCostOf(Unit::Role::SUB.type) <= 1.f)))
		return true;
	bool strikeDef = false;
	for (int i = 0; i < 5; ++i) {
		CCircuitDef@ d = StrikeDef(i);
		if ((d !is null) && (id == int(d.id))) {
			strikeDef = true;
			break;
		}
	}
	if (!strikeDef)
		return TairHolds(unit);
	// The base itself is under attack: everything flies, and nothing about the
	// strike plan applies.
	if (gDefendHome)
		return false;
	// A STRIKE OWNS ONLY WHAT IT LAUNCHED WITH. A plane finished while the wave
	// is out keeps holding: joining a run already in progress arrives alone,
	// after the surprise, into the AA the wave woke up.
	if (gStrike && NukeStageHolds(unit))   // apex-patch (local) 185: staged on the line, outside their anti-air
		return true;
	if (gStrike && RfyPendingHold(unit))   // apex-patch (local) 187: a flown raid's bomber 185 has just let go hovers until RfyTick takes it; the wave never goes through the election
		return true;
	if (gStrike)
		return InWave(unit.id) ? false : HoldHome(unit);
	if (IsAtomicDef(id) && !NukeOn())   // apex-patch (local) 185: with the volley on a Liche waits with the wing
		return AtomicHold(unit);
	if (TairOn())
		return true;
	// The lead HOLDS, armed or not: this returned Armed(), so an unarmed lead
	// handed every plane to the stock attack as it left the pad -- 91 Thunders
	// built, 91 dead one at a time, no strike flown (apexearth 2026-09-11:
	// "build up bombers, and then eventually attack enemy eco in a large
	// mass"). EVERYONE ELSE holds too: a released fighter or bomber lands in
	// stock tasks that wander it to the front line, where it dies for nothing
	// -- apexearth: "they primarily only fly overhead of our bases... A bomber
	// is not supposed to attack armies... they should mass up and then bomb
	// enemies behind the lines." Held aircraft hover at the plant, which is
	// home; the wave release lives in Update().
	if (IsAirLead())
		return HoldHome(unit);
	return (ai.GetTunable("apex_air_home_wave", TUNE_AIR_HOME_WAVE) > 0.f) && HoldHome(unit);
}

// A held plane has no task, so it hovers wherever its last one ended: after a strike that is over their AA.
int gHoldHomeN = 0;
array<int> gHhId;
array<int> gHhAt;
bool HoldHome(CCircuitUnit@ unit)
{
	if ((ai.GetTunable("apex_air_hold_home", TUNE_AIR_HOLD_HOME) <= 0.f) || !Builder::gHomeSet)
		return true;
	const bool atRally = TairOn() && (TairPhase() != TA_PH_NONE);
	const AIFloat3 at = atRally ? TairRally() : Builder::gHomePos;
	float r = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R) * 1.5f;
	if (!atRally && (aiMilitaryMgr.GetBaseDefRange() > r))
		r = aiMilitaryMgr.GetBaseDefRange();
	const AIFloat3 p = unit.GetPos(ai.frame);
	if (!OnMap(at) || (p.distance2D(at) <= r))
		return true;
	int slot = -1;
	for (uint i = 0; i < gHhId.length(); ++i) {
		if (gHhId[i] == unit.id) {
			slot = int(i);
			break;
		}
	}
	if ((slot >= 0) && (ai.frame - gHhAt[slot] < 10 * 30))
		return true;
	if (slot < 0) {
		if (gHhId.length() >= 256) {
			gHhId.resize(0);
			gHhAt.resize(0);
		}
		slot = int(gHhId.length());
		gHhId.insertLast(unit.id);
		gHhAt.insertLast(0);
	}
	gHhAt[slot] = ai.frame;
	unit.CmdMoveTo(at);
	++gHoldHomeN;
	AiLog(Factory::T() + "apex: air hold-home " + unit.circuitDef.GetName() + " #" + unit.id + " from "
		+ int(p.x) + "," + int(p.z) + " d=" + int(p.distance2D(at)) + " n=" + gHoldHomeN);
	return true;
}

// THE TEAM INTERCEPTOR POOL. Each player publishes the enemy AIR value over
// its own home; any player holding fighters (and not mid-strike) flies them to
// the worst-hit ally, re-issuing the move every few seconds so the stock task
// cannot recall them while the raid lasts. Fighters auto-engage whatever air
// they find there; when the ally's published value clears, the re-issue stops
// and stock tasks drift them home. No cap: response scales with what we hold.
// Under apex_gather the intercept is a launch: the fighters held when it starts go, and one finished
// while it lasts waits for the next.
// The raid's planes as they are now, not the place they hurt: the costliest seen armed flyer
// within r of `at`, led by its velocity over the flight from `from`. `at` when none is seen.
AIFloat3 FoeAirNow(const AIFloat3& in at, const AIFloat3& in from, float r, float spd)
{
	AIFloat3 best = at;
	float bestM = 0.f;
	const float r2 = r * r;
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if ((d <= 0) || (d > Catalog::gDefCount) || !Catalog::gFlyer[d] || !Catalog::gMobile[d]
			|| Catalog::gBuilder[d] || (Catalog::gPower[d] <= 1.f))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
		if ((p.x - at.x) * (p.x - at.x) + (p.z - at.z) * (p.z - at.z) > r2)
			continue;
		if (Catalog::gCostM[d] <= bestM)
			continue;
		bestM = Catalog::gCostM[d];
		float lead = (spd > 0.f) ? (from.distance2D(p) / spd) : 0.f;
		if (lead > 6.f)
			lead = 6.f;
		best = p + aiEnemyMgr.GetEnemyUnitVelAt(i) * lead;
		if (!OnMap(best))
			best = p;
	}
	return best;
}

array<Id> gInterceptRoster;
int gAllyAirOn = -1;
bool AllyAirOn()
{
	if (gAllyAirOn < 0)
		gAllyAirOn = (ai.GetTunable("apex_ally_air", TUNE_ALLY_AIR) > 0.f) ? 1 : 0;
	return gAllyAirOn > 0;
}

// apex-patch (local): the biggest air raid any seat (ours included) published, read once a second; a BIG raid
// stays live for apex_raid_hold_s after it last read at apex_raid_big.
float gRaidMaxM = 0.f;
int gRaidReadAt = -1000000;
int gRaidLiveUntil = -1;
int gNextRaidLog = 0;
float RaidMaxM()
{
	if (ai.frame - gRaidReadAt < SECOND)
		return gRaidMaxM;
	gRaidReadAt = ai.frame;
	if (gMatesCache is null)
		@gMatesCache = ai.GetTeamIds();
	float m = 0.f;
	array<Id>@ ms = gMatesCache;
	for (uint i = 0; (ms !is null) && (i < ms.length()); ++i) {
		const float r = ai.ReadTeamValue(int(ms[i]), TV_AIRRAID, 0.f);
		if (r > m)
			m = r;
	}
	gRaidMaxM = m;
	if (m >= ai.GetTunable("apex_raid_big", TUNE_RAID_BIG)) {
		if ((ai.frame >= gRaidLiveUntil) || (ai.frame >= gNextRaidLog)) {
			gNextRaidLog = ai.frame + 20 * SECOND;
			AiLog(Factory::T() + "apex: raid-defence t=" + ai.teamId + " raid=" + int(m) + " fighters first");
		}
		gRaidLiveUntil = ai.frame + int(ai.GetTunable("apex_raid_hold_s", TUNE_RAID_HOLD_S)) * SECOND;
	}
	return m;
}
bool RaidDefenseLive()
{
	RaidMaxM();
	return ai.frame < gRaidLiveUntil;
}
void Intercept()
{
	if (Builder::gHomeSet && (ai.frame >= gNextRaidPub)) {
		gNextRaidPub = ai.frame + SECOND;
		float raid = ai.GetEnemyAirCostNear(Builder::gHomePos, ai.GetTunable("apex_intercept_r", TUNE_INTERCEPT_R));
		AIFloat3 at = Builder::gHomePos;
		if (AllyAirOn()) {
			AIFloat3 hurt;
			const float h = Market::AatRaidNow(hurt);
			if ((h > raid) && OnMap(hurt)) {
				raid = h;
				at = hurt;
			}
			ai.PublishTeamValue(TV_AIRRAIDX, at.x);
			ai.PublishTeamValue(TV_AIRRAIDZ, at.z);
		}
		ai.PublishTeamValue(TV_AIRRAID, raid);
		ai.PublishTeamValue(TV_HOMEX, Builder::gHomePos.x);
		ai.PublishTeamValue(TV_HOMEZ, Builder::gHomePos.z);
	}
	if ((ai.frame < gNextInterceptCmd) || Military::StockQuietAir("air"))
		return;
	// The fighters HELD at home are the pool an ally can call on; the ones out
	// with a strike are not, and a raid on an ally must not recall them.
	if (HomeFighters() < int(ai.GetTunable("apex_intercept_min_fighters", TUNE_INTERCEPT_MIN_FIGHTERS)))
		return;
	// Cached: team composition never changes mid-game, and calling
	// GetTeamIds thirty times a second is what exposed the binding's
	// cross-engine bug in the first place.
	if (gMatesCache is null)
		@gMatesCache = ai.GetTeamIds();
	array<Id>@ mates = gMatesCache;
	if (mates is null)
		return;
	const float bar = ai.GetTunable("apex_intercept_min", TUNE_INTERCEPT_MIN);
	int worst = -1;
	float worstRaid = bar;
	for (uint i = 0; i < mates.length(); ++i) {
		const int t = int(mates[i]);
		if (t == ai.teamId)
			continue;   // our own base already releases via defendHome
		const float raid = ai.ReadTeamValue(t, TV_AIRRAID, 0.f);
		if (raid > worstRaid) {
			worstRaid = raid;
			worst = t;
		}
	}
	if (worst < 0) {
		gInterceptRoster.resize(0);
		if (gInterceptTarget >= 0) {
			gInterceptTarget = -1;
			AiLog(Factory::T() + "apex: interceptors stand down");
		}
		return;
	}
	AIFloat3 to;
	to.x = ai.ReadTeamValue(worst, AllyAirOn() ? TV_AIRRAIDX : TV_HOMEX, -1.f);
	to.z = ai.ReadTeamValue(worst, AllyAirOn() ? TV_AIRRAIDZ : TV_HOMEZ, -1.f);
	if (to.x < 0.f) {
		to.x = ai.ReadTeamValue(worst, TV_HOMEX, -1.f);
		to.z = ai.ReadTeamValue(worst, TV_HOMEZ, -1.f);
	}
	if ((to.x < 0.f) || !OnMap(to))
		return;
	gNextInterceptCmd = ai.frame + 2 * SECOND;
	bool fixedRoster = (Military::AirGthOn() || EveryOn()) && (gInterceptTarget == worst);
	if (fixedRoster) {
		array<Id> alive;
		for (uint i = 0; i < gInterceptRoster.length(); ++i) {
			if (ai.GetTeamUnit(gInterceptRoster[i]) !is null)
				alive.insertLast(gInterceptRoster[i]);
		}
		gInterceptRoster = alive;
		fixedRoster = alive.length() > 0;   // the flight is spent: the next one may launch
	}
	if (!fixedRoster)
		gInterceptRoster.resize(0);
	// issue #9: a roster smaller than the raid takes the fighters freed or built since, and an escort leaves a plane
	// worth less than the raid; both in metal
	float rosterM = 0.f;
	for (uint i = 0; fixedRoster && (i < gInterceptRoster.length()); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(gInterceptRoster[i]);
		if (u !is null)
			rosterM += Catalog::gCostM[int(u.circuitDef.id)];
	}
	int sent = 0, held = 0, joined = 0, diverted = 0;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd is null)
			continue;
		array<CCircuitUnit@>@ wings = Commanded(fd, to, 0.f);
		if (wings is null)
			continue;
		AIFloat3 aim = to;
		bool aimed = false;
		for (uint i = 0; i < wings.length(); ++i) {
			if ((wings[i] is null) || InWave(wings[i].id) || FspTouring(wings[i].id))   // apex-patch (local) 188: a fighter on a raid finishes it
				continue;
			const bool listed = InList(gInterceptRoster, wings[i].id);
			if (fixedRoster && !listed && !(worstRaid > rosterM)) {
				if (!Covering(wings[i].id))
					++held;
				continue;
			}
			if (Covering(wings[i].id)) {
				const int k = gCoverUnit.find(wings[i].id);
				CCircuitUnit@ vip = (k >= 0) ? ai.GetTeamUnit(gCoverVip[uint(k)]) : null;
				const float vipM = (vip !is null) ? Catalog::gCostM[int(vip.circuitDef.id)] : 0.f;
				if ((k < 0) || (worstRaid <= vipM))
					continue;
				gCoverUnit.removeAt(uint(k));
				gCoverVip.removeAt(uint(k));
				++diverted;
			}
			if (!fixedRoster || !listed) {
				gInterceptRoster.insertLast(wings[i].id);
				if (fixedRoster) {
					++joined;
					rosterM += Catalog::gCostM[int(fd.id)];
				}
			}
			if (!aimed) {
				aimed = true;
				aim = FoeAirNow(to, wings[i].GetPos(ai.frame),
					ai.GetTunable("apex_intercept_r", TUNE_INTERCEPT_R), Catalog::gSpeed[int(fd.id)]);
				if (ai.frame >= gNextAimLog) {
					gNextAimLog = ai.frame + 20 * SECOND;
					AiLog(Factory::T() + "apex: intercept-aim t=" + ai.teamId + " ally=t" + worst
						+ " place=" + int(to.x) + "," + int(to.z) + " aim=" + int(aim.x) + "," + int(aim.z)
						+ " moved=" + int(aim.distance2D(to)));
				}
			}
			wings[i].CmdPatrolTo(aim);
			++sent;
		}
	}
	Military::JwRefused(int(Task::FightType::AA), held);
	if (((joined > 0) || (diverted > 0)) && (ai.frame >= gNextJoinLog)) {
		gNextJoinLog = ai.frame + 20 * SECOND;
		AiLog(Factory::T() + "apex: intercept-join t=" + ai.teamId + " ally=t" + worst + " raid=" + int(worstRaid)
			+ " rosterM=" + int(rosterM) + " joined=" + joined + " diverted=" + diverted + " roster="
			+ gInterceptRoster.length() + " sent=" + sent);
	}
	if ((sent > 0) && (gInterceptTarget != worst)) {
		gInterceptTarget = worst;
		AiLog(Factory::T() + "apex: intercepting for ally t" + worst
			+ " raid=" + formatFloat(worstRaid, "", 0, 0)
			+ " fighters=" + sent + " at=" + int(to.x) + "," + int(to.z));
	}
}

void Release(const string& in why)
{
	LhReset();   // apex-patch (local) 99p
	gStrike = true;
	BuildWave();
	// A frame is not a bomber: a wave of none ends on the next tick and is
	// released again, every few seconds.
	if (gWaveBombers == 0) {
		gStrike = false;
		gWave.resize(0);
		gRunWave.resize(0);
		gWaveFighters = 0;
		gWaveMass = 0.f;
		return;
	}
	gWaveLaunched = gWaveBombers;
	gWaveArrived = false;
	NoteStrikeLaunched();
	Economy::isSwitchAssist = false;   // stop holding build power on the plant
	// ANTI_STAT makes CBombTask::FindTarget skip enemy army but keep static eco,
	// builders and commanders. CCircuitDef is owned per CCircuitAI instance, so
	// this and the retreat below change nothing for our allies.
	if (gBomber !is null) {
		gBomber.AddAttribute(Unit::Attr::ANTI_STAT.type);
		gBomber.SetRetreat(0.f);
	}
	if (gBomber1 !is null) {
		gBomber1.AddAttribute(Unit::Attr::ANTI_STAT.type);
		gBomber1.SetRetreat(0.f);
	}
	if (gBomberN !is null) {
		gBomberN.AddAttribute(Unit::Attr::ANTI_STAT.type);
		gBomberN.SetRetreat(0.f);
	}
	if (gFighter !is null)
		gFighter.SetRetreat(0.f);
	if (gFighter1 !is null)
		gFighter1.SetRetreat(0.f);
	// ONE MASS AT ONE CELL: the DLL's bomb task hunts inside the focus only
	// and judges the AA over it against the wave's whole power. Published on
	// the team blackboard (strike_x/z/r/p) rather than a new binding, so a
	// DLL without the reader still compiles this script.
	if (gStrikeHas) {
		ai.PublishTeamValue("strike_f", float(ai.frame));
		ai.PublishTeamValue("strike_army", gNaCellArmy ? 1.f : 0.f);
		ai.PublishTeamValue("strike_x", gStrikeAt.x);
		ai.PublishTeamValue("strike_z", gStrikeAt.z);
		ai.PublishTeamValue("strike_p", WavePower());
		ai.PublishTeamValue("strike_s", Throughput(gWaveBombers));
		ai.PublishTeamValue("strike_r",
				ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R));
		FspNoteLaunch();   // apex-patch (local) 188: a quiet-sky raid keeps the point it was launched at (spare.as)
		if (VanguardLateOn())
			gVanguardDue = true;
		else
			Vanguard();
		NaJoinStrike(gStrikeAt, ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R));
	}
	AiLog(Factory::T() + "apex: air strike -- " + why
		+ " bombers=" + Bombers() + " fighters=" + Fighters()
		+ " enemyAA=" + formatFloat(EnemyAACost(), "", 0, 0)
		+ " cell=" + (gNaCellArmy ? "army" : "eco")
		+ " target=" + (gStrikeHas ? (int(gStrikeAt.x) + "," + int(gStrikeAt.z)) : "-")
		+ " prize=" + int(EcoDensity())
		+ " structs=" + int(aiEnemyMgr.GetEnemyStructCost())
		+ " scaled=" + ScaledBombers()
		+ " cellAA=" + formatFloat(gStrikeAA, "", 0, 1));
	NukeStageStart();   // apex-patch (local) 185: a wave of enough Liches stages first
	RfyStart();   // apex-patch (local) 187: the script flies the wave: every bomber taken (or, when 185 stages it, taken as it is let go)
}

// Re-arm once the run is over. Two ways it ends, and neither is a clock:
//
//  - the wave is spent, or
//  - what has been built while it was away is already the bigger force, so
//    there is nothing left for the remnant to add by staying out.
//
// Either way the survivors come home and mass with the pool, and the next
// Release throws the whole thing at once.
void ReArm()
{
	if (Military::StockQuietAir("air"))
		return;
	if (!gStrike)
		return;
	ScanWave();
	// BOMBERS ONLY: the strike force IS the bombers; fighters loiter and rarely
	// die, so counting them kept `have` above the bar forever (apexearth,
	// watching: "the few bombers that I do see are just solo attacking").
	// Spent means half of what launched is gone; an absolute three read a
	// small wave as spent on the tick it left and Release/ReArm flapped.
	const int have = gWaveBombers;
	// Weight against weight: a count of 14 Dragons against one Dragon's 16
	// units at home recalled the wave the moment the next one finished.
	const int held = int(StandingHeldMass());
	// ...or the cell it was sent at is cleared and the wave is over it: the run
	// committed to the cell, and the bomb task otherwise hunts on until half the
	// wave is dead (two Dragons, 10,200 metal, after a cell worth 9,066).
	// apex-patch (local) 187: a flown raid ends by its own rules (raidfly.as RfyEndWhy: empty, clear, cap, idle, late), not by the cell,
	// the half lost or the bigger force at home
	const bool rfyRun = RfyLive();
	if (rfyRun) {
		const string rfyWhy = RfyEndWhy(have);
		if (rfyWhy == "")
			return;
		RfyFinish(rfyWhy);
	}
	bool cleared = false;
	if (gNaCellOn && !rfyRun) {
		const float cr = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
		for (uint i = 0; (i < gWave.length()) && !gWaveArrived; ++i) {
			CCircuitUnit@ wu = ai.GetTeamUnit(gWave[i]);
			gWaveArrived = (wu !is null) && (wu.GetPos(ai.frame).distance2D(gNaCellAt) <= cr);
		}
		if ((aiEnemyMgr.GetEnemyStructCostAt(gNaCellAt, cr) <= 1.f) && (!BaOn() || (gBsAreaN == 0))) {   // 101
			for (uint i = 0; (i < gWave.length()) && !cleared; ++i) {
				CCircuitUnit@ wu = ai.GetTeamUnit(gWave[i]);
				cleared = (wu !is null) && (wu.GetPos(ai.frame).distance2D(gNaCellAt) <= cr);
			}
		}
	}
	// apex-patch (local) 99n: SURVIVORS HUNT (user 2026-12-10: "if some survive they retarget others they see"): a
	// cleared cell does not end the run while a held raid bomber is on a target (BsTick, 99m), here or seen nearby.
	// ACCEPTED: the spent rule below still ends a hunting run; it is the stock safety for a wave nobody can see from.
	if (cleared && BsRaidBusy() && (ai.GetTunable("apex_bomb_seek_r", TUNE_BOMB_SEEK_R) > 0.f))
		cleared = false;
	// A RUN DOES NOT TURN BACK BEFORE IT DROPS (his 11-14, watching: the bombers "are met by the enemy fighters and
	// then we turn around and we just run ... we're just dying to enemy fighters"; his standing "Air bombing attacks
	// should never retreat. You'll take 75% losses and achieve nothing"). Half the wave lost on the way IN recalled
	// the rest through the same fighters with their bombs. Before the wave reaches its cell, losses do not end it.
	// A wave that cannot reach its cell within twice the run's settle window (apex_air_settle_s) is not pressing on.
	const bool pressOn = gNaCellOn && !gWaveArrived && (have > 0)
			&& (ai.GetTunable("apex_air_press_on", 1.f) > 0.f)
			&& (ai.frame < gRunSettleAt + int(ai.GetTunable("apex_air_settle_s", TUNE_AIR_SETTLE_S)) * SECOND);
	// ...nor does a bigger force built at home since: it is the next wave, not a reason to fly this one back (pkg3/esc1:
	// 38 of 39 bombers recalled before any reached the cell).
	// apex-patch (local) 101: ...nor does a raid bomber still holding on a target in the area (user 2026-12-11: "until
	// they are dead or all enemy is dead"): half lost or outweighed does not end it.
	if (!rfyRun && !cleared && (have > 0) && (pressOn || ((have * 2 >= gWaveLaunched) && (float(held) <= gWaveMass))
		|| (BaOn() && BsRaidBusy()
			&& (ai.frame - gBaProgAt < int(ai.GetTunable("apex_bomb_area_idle_s", TUNE_BOMB_AREA_IDLE_S)) * SECOND))))
		return;
	if (cleared) {
		++gNaCellCleared;
		AiLog(Factory::T() + "apex: wave home -- cell cleared at " + int(gNaCellAt.x) + "," + int(gNaCellAt.z)
			+ " bombers=" + have + "/" + gWaveLaunched + " n=" + gNaCellCleared);
	}
	RunEndAdjust();   // apex-patch (local) 99p: raid size and refit
	gNaCellOn = false;
	RecallWave();
	ai.PublishTeamValue("strike_r", 0.f);
	gStrike = false;
	gBsAreaN = 0;   // apex-patch (local) 101 (review): no stale area count into the next run
	gWave.resize(0);
	gWaveBombers = 0;
	gWaveFighters = 0;
	// A fresh massing window and a fresh frozen bar for the next run --
	// without this the deadline is permanently in the past and every rebuild
	// trickles out at the floor instead of massing.
	gCommitFrame = ai.frame;
	gCommitBombers = ScaledBombers();
	RollDeadline();
	AiLog(Factory::T() + "apex: air strike over -- " + have
		+ " of the wave home, " + held + " built since; massing them together"
		+ " for the next run");
}

// EYES ON WHAT SHELLS US (his 11-07: "Humans will often sit under jammer with long-range units and just shell
// the AI"; "go ahead with the air scout vision on the shell points"). Fire on our structures from something we
// cannot see leaves a shell point in the DLL (apex_shell_answer: the shot's direction at the weapon's range). One
// air scout per live point flies there and hovers while the point lives, so the shooter is seen and the defenders'
// marked-shooter search can take it; when the point lapses the scout returns to its other looks.
array<int> gShId;
array<AIFloat3> gShAt;
array<int> gShUntil;
int gShSent = 0, gShHeld = 0, gShLogAt = 0;

bool ShellLiveNear(const AIFloat3& in at)
{
	const int n = aiMilitaryMgr.GetShellPointCount();
	for (int i = 0; i < n; ++i) {
		const AIFloat3 p = aiMilitaryMgr.GetShellPointAt(i);
		if (OnMap(p) && (p.distance2D(at) < 300.f))
			return true;
	}
	return false;
}

bool ShellLook(CCircuitUnit@ unit)
{
	const int n = aiMilitaryMgr.GetShellPointCount();
	const int uid = int(unit.id);
	for (uint c = 0; c < gShId.length(); ) {
		if ((gShUntil[c] <= ai.frame) || !ShellLiveNear(gShAt[c])) {
			gShId.removeAt(c);
			gShAt.removeAt(c);
			gShUntil.removeAt(c);
			continue;
		}
		if (gShId[c] == uid) {
			if (unit.GetPos(ai.frame).distance2D(gShAt[c]) > 200.f)
				unit.CmdMoveTo(gShAt[c]);
			++gShHeld;
			return true;
		}
		++c;
	}
	if (n <= 0)
		return false;
	const AIFloat3 from = unit.GetPos(ai.frame);
	AIFloat3 best(-1.f, 0.f, -1.f);
	float bestD = -1.f;
	// apex-patch (local) 99zzz: the edge away from their army, not the nearest (the near edge is the front)
	const AIFloat3 shFoe = aiEnemyMgr.GetEnemyPos();
	const bool shFar = (ai.GetTunable("apex_scout_rotate", TUNE_SCOUT_ROTATE) > 0.f) && OnMap(shFoe)
		&& (shFoe.SqLength2D() > 1.f);
	for (int i = 0; i < n; ++i) {
		const AIFloat3 p = aiMilitaryMgr.GetShellPointAt(i);
		if (!OnMap(p) || aiMilitaryMgr.GetShellPointSeen(i) || (aiMilitaryMgr.GetShellPointStake(i) <= 0.f))
			continue;
		bool taken = false;
		for (uint c = 0; (c < gShAt.length()) && !taken; ++c)
			taken = gShAt[c].distance2D(p) < 300.f;
		if (taken)
			continue;
		const float d = shFar ? (1.0e6f - p.distance2D(shFoe)) : from.distance2D(p);   // 99zzz
		if ((bestD < 0.f) || (d < bestD)) {
			bestD = d;
			best = p;
		}
	}
	if (bestD < 0.f)
		return false;
	unit.CmdMoveTo(best);
	gShId.insertLast(uid);
	gShAt.insertLast(best);
	gShUntil.insertLast(ai.frame + 60 * SECOND);
	++gShSent;
	if (ai.frame >= gShLogAt) {
		gShLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: shell-look t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + uid
			+ " -> " + int(best.x) + "," + int(best.z) + " sent=" + gShSent + " held=" + gShHeld
			+ " flying=" + gShId.length());
	}
	return true;
}

// The scout the look bought flies it: a raw move across their structures
// (the mirrored start until one is seen), held in the idle task so nothing
// re-routes it, and handed back to stock the moment the look is not wanted.
bool LookDispatch(CCircuitUnit@ unit)
{
	if (int(unit.id) == gLookScout)
		return true;
	if ((gLookScout >= 0) || !LookPays(int(unit.circuitDef.id)))
		return false;
	// A pass that showed nothing means the mirror is not where they live:
	// the next one crosses their army instead, then the mirror again wider.
	AIFloat3 over = Front::FoeAnchor();
	if ((gLookMiss % 2) == 1) {
		const AIFloat3 army = aiEnemyMgr.GetEnemyPos();
		if (OnMap(army) && (army.distance2D(over) > 1000.f)
			&& (army.SqLength2D() > 1.f))
			over = army;
	}
	if (!OnMap(over))
		return false;
	const float ang = float((ai.frame / SECOND) % 8) * 0.785398f;
	const AIFloat3 jit = over + AIFloat3(cos(ang), 0.f, sin(ang))
			* (500.f * float(1 + (gLookMiss / 2) % 3));
	if (OnMap(jit))
		over = jit;
	gLookWay = LookRoute(unit, over);
	gLookLeg = gLookWay.distance2D(over) > 1.f ? 0 : 1;
	unit.CmdMoveTo((gLookLeg == 0) ? gLookWay : over);
	Cover(unit, over, "look");
	gLookScout = int(unit.id);
	gLookDef = int(unit.circuitDef.id);
	gLookTarget = over;
	gLookSeen0 = aiEnemyMgr.GetEnemyStructCost();
	++gLookFlown;
	Military::LookDrop(Military::LOOK_WING);
	AiLog(Factory::T() + "apex: air look " + unit.circuitDef.GetName()
		+ " #" + unit.id + " -> " + int(over.x) + "," + int(over.z)
		+ ((gLookLeg == 0) ? (" via " + int(gLookWay.x) + "," + int(gLookWay.z)) : "")
		+ " structs=" + int(gLookSeen0)
		+ " mirror=" + int(MirrorPrize())
		+ " stale=" + formatFloat(LookStale(), "", 0, 2)
		+ " p=" + formatFloat(LookDelivery(), "", 0, 2)
		+ " worth=" + int(LookWorth()));
	return true;
}

// The straight line crosses the front, where the scout dies before it sees
// anything. Three approaches -- straight, and wide around either flank -- are
// read off the air-threat map for this scout; the quietest one is flown, as
// a waypoint first when it is not the straight line.
float RouteThreat(CCircuitUnit@ unit, const AIFloat3& in a, const AIFloat3& in b)
{
	float sum = 0.f;
	for (int i = 1; i <= 6; ++i) {
		const AIFloat3 p = a + (b - a) * (float(i) / 6.f);
		if (OnMap(p))
			sum += ai.GetUnitThreatAt(unit, p);
	}
	return sum;
}

// apex-patch (local): the waypoint of approach pattern pat from orig to over: 0 direct, 1/2 the left/right flank at
// half the span, 3 the map edge nearest the midpoint, 4 the opposite edge. Returns over itself when the pattern
// does not fit (waypoint too near the midpoint, or a detour over 2.6x the direct line).
AIFloat3 RoutePoint(const AIFloat3& in orig, const AIFloat3& in over, int pat)
{
	const AIFloat3 axis = over - orig;
	const float span = axis.Length2D();
	if ((pat <= 0) || (span < 1.f))
		return over;
	const float mw = float(AiTerrainWidth());
	const float mh = float(AiTerrainHeight());
	const AIFloat3 mid = orig + axis * 0.5f;
	AIFloat3 w = mid;
	if (pat <= 2) {
		const AIFloat3 perp(-axis.z / span, 0.f, axis.x / span);
		w = mid + perp * (0.5f * span * ((pat == 1) ? -1.f : 1.f));
	} else {
		int e = 0;
		float m = mid.x;
		if (mw - mid.x < m) { m = mw - mid.x; e = 1; }
		if (mid.z < m) { m = mid.z; e = 2; }
		if (mh - mid.z < m) { m = mh - mid.z; e = 3; }
		if (pat == 4)
			e = e ^ 1;
		if (e == 0) w.x = 96.f;
		else if (e == 1) w.x = mw - 96.f;
		else if (e == 2) w.z = 96.f;
		else w.z = mh - 96.f;
	}
	w.x = (w.x < 64.f) ? 64.f : ((w.x > mw - 64.f) ? mw - 64.f : w.x);
	w.z = (w.z < 64.f) ? 64.f : ((w.z > mh - 64.f) ? mh - 64.f : w.z);
	if ((w.distance2D(mid) < 500.f) || (orig.distance2D(w) + w.distance2D(over) > 2.6f * span))
		return over;
	return w;
}

// apex-patch (local): watch scouts on a waypoint go on to their destination once there; lost ones are dropped.
void ScoutLegWatch()
{
	if ((gScWpId.length() == 0) || ((ai.frame % SECOND) != 0))
		return;
	for (uint i = 0; i < gScWpId.length(); ) {
		CCircuitUnit@ u = ai.GetTeamUnit(gScWpId[i]);
		bool done = (u is null);
		if (!done && (u.GetPos(ai.frame).distance2D(gScWpVia[i]) < 300.f)) {
			u.CmdMoveTo(gScWpTo[i]);
			done = true;
		}
		if (done) {
			gScWpId.removeAt(i); gScWpTo.removeAt(i); gScWpVia.removeAt(i);
			continue;
		}
		++i;
	}
}

AIFloat3 LookRoute(CCircuitUnit@ unit, const AIFloat3& in over)
{
	const AIFloat3 orig = unit.GetPos(ai.frame);
	if (ai.GetTunable("apex_scout_routes", TUNE_SCOUT_ROUTES) > 0.f) {   // apex-patch (local)
		// least threat over all five patterns, in rotation order so ties go to the least recently flown
		float bestT = -1.f;
		AIFloat3 bestW = over;
		int bestP = 0, bestK = 0;
		for (int k = 0; k < 5; ++k) {
			const int pat = (gRouteN + k) % 5;
			if (gRouteBad[pat]) {
				gRouteBad[pat] = false;
				continue;
			}
			const AIFloat3 w = RoutePoint(orig, over, pat);
			if ((pat > 0) && (w.distance2D(over) < 1.f))
				continue;
			const float t = (pat == 0) ? RouteThreat(unit, orig, over)
					: (RouteThreat(unit, orig, w) + RouteThreat(unit, w, over));
			if ((bestT < 0.f) || (t < bestT)) {
				bestT = t;
				bestW = w;
				bestP = pat;
				bestK = k;
			}
		}
		gRouteN += bestK + 1;
		gLookPat = bestP;
		return bestW;
	}
	AIFloat3 axis = over - orig;
	const float span = axis.Length2D();
	if (span < 1.f)
		return over;
	AIFloat3 perp(-axis.z / span, 0.f, axis.x / span);
	const AIFloat3 mid = orig + axis * 0.5f;
	float bestT = RouteThreat(unit, orig, over);
	AIFloat3 best = over;
	const float wide = 0.5f * span;
	const float mw = float(AiTerrainWidth());
	const float mh = float(AiTerrainHeight());
	for (int side = -1; side <= 1; side += 2) {
		AIFloat3 w = mid + perp * (wide * float(side));
		w.x = (w.x < 64.f) ? 64.f : ((w.x > mw - 64.f) ? mw - 64.f : w.x);
		w.z = (w.z < 64.f) ? 64.f : ((w.z > mh - 64.f) ? mh - 64.f : w.z);
		if (w.distance2D(mid) < 500.f)
			continue;
		const float t = RouteThreat(unit, orig, w) + RouteThreat(unit, w, over);
		if (t < bestT) {
			bestT = t;
			best = w;
		}
	}
	return best;
}

// The look is delivered when the scout's sight reaches the target; a scout
// that dies short of it delivers whatever it saw on the way, and the census
// says how much that was.
void LookWatch()
{
	if (gLookScout < 0)
		return;
	CCircuitUnit@ scout = null;
	if (gLookDef > 0) {
		array<CCircuitUnit@>@ us = Commanded(Catalog::Def(gLookDef),
				Builder::gHomePos, 0.f);
		if (us !is null) {
			for (uint i = 0; i < us.length(); ++i) {
				if ((us[i] !is null) && (int(us[i].id) == gLookScout)) {
					@scout = us[i];
					break;
				}
			}
		}
	}
	const float seen = aiEnemyMgr.GetEnemyStructCost();
	const bool saw = seen > gLookSeen0 + 1.f;
	if (scout !is null) {
		const AIFloat3 at = scout.GetPos(ai.frame);
		if ((gLookLeg == 0) && (at.distance2D(gLookWay) < 300.f)) {
			gLookLeg = 1;
			scout.CmdMoveTo(gLookTarget);
		}
		if (at.distance2D(gLookTarget) > Catalog::gLosR[gLookDef])
			return;
	}
	if (saw) {
		gLookAt = ai.frame;
		gLookMiss = 0;
		++gLookDelivered;
	} else {
		++gLookMiss;
		if (scout is null)
			gRouteBad[gLookPat] = true;   // apex-patch (local): this approach died blind -- skip it next time
	}
	AiLog(Factory::T() + "apex: air look " + ((scout is null) ? "lost" : "landed")
		+ " #" + gLookScout + " structs=" + int(gLookSeen0) + "->" + int(seen)
		+ " miss=" + gLookMiss
		+ " next=" + int(MarginalGain(BuyableBomberDef(), HeldBombers())));
	CoverRelease(Id(gLookScout), (scout is null) ? "look lost" : "look landed");
	gLookScout = -1;
}

// EYES OVER THEIR BASE (apexearth, watching carefully: "I don't see any
// scouts flying over their base"). Stock scout tasks chase unscouted MEX
// clusters and go quiet once the map is claimed -- the enemy BASE is never
// their destination, so the peep fleet stood at home while EnemyArmyCost
// read blind. Every apex_scout_over_s an idle cheap air scout is sent
// across the enemy position; at 39 metal a pass, dying there is a fair
// price for the army target reading something real. The move order is raw
// on purpose: when it completes (or the scout dies) the unit goes idle and
// stock scouting takes it back.
int gNextOverflight = 0;
int gScRot = 0;   // apex-patch (local) 99zzz: the slot the first free scout of a sortie takes
int gSpotLogAt = 0, gSpotSeen = 0, gSpotPeak = 0;

void SpotCensus()
{
	if ((ai.frame % (5 * SECOND)) != 0)
		return;
	const int n = aiMilitaryMgr.GetSpotWantedCount();
	if (n > 0)
		++gSpotSeen;
	if (n > gSpotPeak)
		gSpotPeak = n;
	if ((ai.frame >= gSpotLogAt) && (gSpotSeen > 0)) {
		gSpotLogAt = ai.frame + 60 * SECOND;
		AiLog("apex: spot-wanted t=" + ai.teamId + " now=" + n + " samples=" + gSpotSeen + " peak=" + gSpotPeak);
	}
}

void ScoutOverflight()
{
	if (Military::StockQuietAir("air"))
		return;
	const float per = ai.GetTunable("apex_scout_over_s", TUNE_SCOUT_OVER_S);
	if (per <= 0.f)
		return;
	if (ai.frame < gNextOverflight)
		return;
	gNextOverflight = ai.frame + int(per) * SECOND;
	const AIFloat3 foe = aiEnemyMgr.GetEnemyPos();
	if (!OnMap(foe))
		return;
	// apex-patch (local): T2 radar scouts fly over with the rest instead of holding the forward post.
	// ACCEPTED: a plane still flying from the last pass is not re-sent.
	const bool t2Over = ai.GetTunable("apex_scout_t2_over", TUNE_SCOUT_T2_OVER) > 0.f;
	int sentT1 = 0, sentT2 = 0;
	// The radar plane stations FORWARD, not over the farm: its set reaches
	// ~2,300 elmos, so 45% of the way to the enemy paints their approaches
	// and the ground the silo wants lit ("our nukes don't land in smart
	// places because we haven't seen those smart places").
	if (Builder::gHomeSet) {
		const array<int>@ ownedR = Market::OwnedDefs();
		for (uint oi = 0; oi < ownedR.length(); ++oi) {
			const int rd = ownedR[oi];
			if (!Catalog::gAvailable[rd] || !Catalog::gMobile[rd]
				|| !Catalog::gFlyer[rd] || Catalog::gBuilder[rd]
				|| !Catalog::gRadar[rd]
				|| (Catalog::gCostM[rd] <= 100.f)
				|| (t2Over && IsT2ScoutDef(rd)))   // apex-patch (local)
				continue;
			array<CCircuitUnit@>@ rs = Commanded(Catalog::Def(rd),
					foe, 0.f);
			if (rs is null)
				continue;
			for (uint ri = 0; ri < rs.length(); ++ri) {
				if ((rs[ri] is null) || (rs[ri].CmdQueueSize() > 0))
					continue;
				AIFloat3 post = Builder::gHomePos
						+ (foe - Builder::gHomePos) * 0.45f;
				const float angR = float((ai.frame / SECOND + int(ri) * 3) % 8)
						* 0.785398f;
				post += AIFloat3(cos(angR), 0.f, sin(angR)) * 400.f;
				if (!OnMap(post))
					continue;
				rs[ri].CmdMoveTo(post);
				Cover(rs[ri], post, "radar-post");
				AiLog("apex: radar-post " + Catalog::Def(rd).GetName()
					+ " #" + rs[ri].id + " -> " + int(post.x) + "," + int(post.z));
				break;
			}
		}
	}
	// Every idle scout flies each pass, not one: even ones cross their army,
	// odd ones their base, each on its own ring offset so two never watch the
	// same ground.
	AIFloat3 base = Front::FoeAnchor();
	if (!OnMap(base))
		base = foe;
	// The first scouts fly the wanted looks (Military::LookTake), best first.
	array<int> exTaken;   // apex-patch (local) 99o: cells explored this pass
	const bool exOn = ai.GetTunable("apex_scout_explore", TUNE_SCOUT_EXPLORE) > 0.f;
	// apex-patch (local) 99zzz: slots rotate across sorties, so a lone scout is not always sent to their army (user
	// 2026-12-11: "why are air scouts so interested in the front ... investigate what backline is doing")
	const bool rotOn = ai.GetTunable("apex_scout_rotate", TUNE_SCOUT_ROTATE) > 0.f;
	int looked = 0;
	int sent = 0;
	string firstName = "";
	const array<int>@ ownedS = Market::OwnedDefs();
	for (uint oi = 0; oi < ownedS.length(); ++oi) {
		const int d = ownedS[oi];
		if (!Catalog::gAvailable[d] || !Catalog::gMobile[d]
			|| !Catalog::gFlyer[d] || Catalog::gBuilder[d]
			|| (Catalog::gPower[d] > 1.f)
			|| ((Catalog::gCostM[d] > 100.f) && !(t2Over && IsT2ScoutDef(d)))   // apex-patch (local)
			|| Market::IsLiftDef(d))   // a transport is cheap and unarmed but no scout: it was flown over their base (his 10-20)
			continue;
		array<CCircuitUnit@>@ us = Commanded(Catalog::Def(d),
				foe, 0.f);
		if (us is null)
			continue;
		for (uint i = 0; i < us.length(); ++i) {
			if ((us[i] is null) || (us[i].CmdQueueSize() > 0)
				|| (int(us[i].id) == gLookScout))
				continue;
			AIFloat3 over;
			const bool trip = IsLookDef(d) && Military::LookTake(us[i], Military::LOOK_AIR, over);
			if (trip) {
				++looked;
			} else {
				const int k = sent - looked;
				const int kr = k + (rotOn ? gScRot : 0);   // 99zzz
				// apex-patch (local) 99o: every other free scout explores the stalest cell (user 2026-12-10); the rest
				// keep watching their army and base, the first still the army.
				const int exCell = (exOn && ((kr % 2) == 1)) ? SmPick(us[i].GetPos(ai.frame), exTaken) : -1;
				if (exCell >= 0) {
					exTaken.insertLast(exCell);
					over = SmCentre(exCell);
					AiLog(Factory::T() + "apex: scout-explore t=" + ai.teamId + " cell=" + int(over.x) + "," + int(over.z)
						+ " age=" + ((gSmSeen[exCell] < 0) ? "never" : ("" + ((ai.frame - gSmSeen[exCell]) / SECOND)))
						+ " edge=" + (SmEdge(exCell) ? 1 : 0) + " k=" + k);
				} else {
				const AIFloat3 at = (exOn ? ((kr % 4) == 0) : ((kr % 2) == 0)) ? foe : base;
				const float ang = (float((ai.frame / SECOND) % 8) + float(k) * 2.4f) * 0.785398f;
				over = at + AIFloat3(cos(ang), 0.f, sin(ang)) * (500.f * float(1 + (k / 2) % 3));
				if (!OnMap(over))
					over = at;
				}
			}
			AIFloat3 via = over;
			if (!trip && (ai.GetTunable("apex_scout_routes", TUNE_SCOUT_ROUTES) > 0.f)) {   // apex-patch (local)
				via = RoutePoint(us[i].GetPos(ai.frame), over, gRouteN % 5);
				++gRouteN;
			}
			if (via.distance2D(over) > 1.f) {
				gScWpId.insertLast(us[i].id);
				gScWpTo.insertLast(over);
				gScWpVia.insertLast(via);
				us[i].CmdMoveTo(via);
			} else {
				us[i].CmdMoveTo(over);
			}
			if (trip || (sent == 0))
				Cover(us[i], over, trip ? "look-trip" : "overflight");
			if (sent == 0)
				firstName = Catalog::Def(d).GetName();
			++sent;
			if (IsT2ScoutDef(d))   // apex-patch (local)
				++sentT2;
			else
				++sentT1;
		}
	}
	if (sentT1 + sentT2 > 0)   // apex-patch (local)
		AiLog("apex: scout-sortie t=" + ai.teamId + " t1=" + sentT1 + " t2=" + sentT2 + " rot=" + gScRot);
	if (rotOn && (sent > looked))
		gScRot = (gScRot + 1) % 4;   // 99zzz
	if (sent > 0)
		AiLog("apex: overflight " + firstName + " sent=" + sent + " look=" + looked
			+ " army=" + int(foe.x) + "," + int(foe.z) + " base=" + int(base.x) + "," + int(base.z));
}

// apex-patch (local) 187: Update runs only every fourth cycle (about 4 s, main.as), which left a raid bomber whose target
// had died up to 4 s without a new one. The holds, the volley and the raid keep their own 1 and 2 s clocks: they are asked
// on the cycles between as well.
void RaidStep()
{
	if (Military::StockQuietAir("air"))
		return;
	BsTick();
	NukeTick();
	RfyTick();
	HvyTick();   // apex-patch (local) 199
	FspStep();   // apex-patch (local) 188
}

void Update()
{
	{ double _tA = Perf::T0(); SettleStrike(); Perf::Add("air.SettleStrike", _tA); }
	{ double _tA = Perf::T0(); ResolveDefs(); Perf::Add("air.ResolveDefs", _tA); }
	{ double _tA = Perf::T0(); ReArm(); Perf::Add("air.ReArm", _tA); }
	const bool airCtl = !Military::StockQuietAir("air");   // apex_stock_army: the wing's control stands down, unless apex_our_air
	if (airCtl) {
	{ double _tA = Perf::T0(); AtomicWatch(); Perf::Add("air.AtomicWatch", _tA); }
	{ double _tA = Perf::T0(); AtomicLookWatch(); Perf::Add("air.AtomicLookWatch", _tA); }
	{ double _tA = Perf::T0(); LookWatch(); Perf::Add("air.LookWatch", _tA); }
	ScoutLegWatch();   // apex-patch (local)
	SmTick();   // apex-patch (local) 99o
	{ double _tA = Perf::T0(); FlightWatch(); Perf::Add("air.FlightWatch", _tA); }
	{ double _tA = Perf::T0(); VanguardWatch(); Perf::Add("air.VanguardWatch", _tA); }
	{ double _tA = Perf::T0(); ShareWing(); Perf::Add("air.ShareWing", _tA); }
	}
	{ double _tA = Perf::T0(); Market::EnemyWetCount(); Perf::Add("air.EnemyWetCount", _tA); }
	{ double _tA = Perf::T0(); Market::FoeHalfPoll(); Perf::Add("air.FoeHalfPoll", _tA); }
	if (airCtl) {
	{ double _tA = Perf::T0(); CoverWatch(); Perf::Add("air.CoverWatch", _tA); }
	{ double _tA = Perf::T0(); StrikeScanStep(); Perf::Add("air.StrikeScanStep", _tA); }
	{ double _tA = Perf::T0(); NaUpdate(); Perf::Add("air.NaUpdate", _tA); }
	}
	TairUpdate();
	NukePublish(false);   // apex-patch (local) 185: this seat's Liches and Phoenixes, for the team's share
	EveryStat();
	AnswerStat();
	ai.PublishTeamValue(TV_AIRINC, Eco::MInc());
	if (Factory::ElectorTeamId() == ai.teamId)
		{ double _tA = Perf::T0(); RunElection(); Perf::Add("air.RunElection", _tA); }
	Intercept();
	SpotCensus();

	// BOMBER DOCTRINE, every player, every tick: bombers never hunt armies.
	// ANTI_STAT keeps static economy, builders and commanders as targets; the
	// one exception is the enemy INSIDE our base (BaseContested, not merely
	// near) while their AA is thin -- apexearth: "a bomber's priority is
	// *only* an army during home base defense... its only if the enemy is
	// getting really close and danger is high. We will certainly lose a lot
	// of air if the enemy has flak trucks."
	if (airCtl) {
		BsTick();   // apex-patch (local) 99m
		NukeTick();   // apex-patch (local) 185
		RfyTick();   // apex-patch (local) 187
		HvyTick();   // apex-patch (local) 199
		FspStep();   // apex-patch (local) 188: the quiet sky, the spare fighters on the raids (also called every cycle from RaidStep)
		// apex-patch (local) 99m: defend while an invader stands in our or an ally's base, regardless of AA (user
		// 2026-12-10); the stock test read influence at the home point only, against the map-wide AA.
		const bool defendHome = BsOn() ? (gBsInvN > 0) : (Military::BaseContested()
			&& (EnemyAACost() < ai.GetTunable("apex_bomb_defend_aa", TUNE_BOMB_DEFEND_AA)));
		gDefendHome = defendHome;
		// EVERY bomber tier, not just the two basic ones: the heavy (index 0)
		// and the atomic (3) were given ANTI_STAT once at Release and never
		// again, so they kept hunting army through a base invasion and kept
		// ignoring it after one.
		//
		// A bombing run never turns around: the bomb is the sortie's whole
		// value and the flak is thickest on the way BACK OUT -- apexearth:
		// "Air bombing attacks should never retreat. You'll take 75% losses
		// and achieve nothing." Previously zeroed only at Release; a wave
		// that took hits inbound still peeled home with bombs unspent.
		for (int i = 0; i <= 2; ++i) {
			CCircuitDef@ b = StrikeDef(i);
			if (b is null)
				continue;
			if (defendHome) b.DelAttribute(Unit::Attr::ANTI_STAT.type);
			else            b.AddAttribute(Unit::Attr::ANTI_STAT.type);
			b.SetRetreat(0.f);
		}
		// A held force does not hover through a base invasion -- gDefendHome
		// opens HoldsUnit directly, without pretending a strike is under way.
	} else {
		RfyQuiet();   // apex-patch (local) 187: the stock army has the air: no flown raid and no tail stays script-free
		FspQuiet();   // apex-patch (local) 188: ...and no fighter stays on a raid of this patch
		HvyQuiet();   // apex-patch (local) 199: ...and no plane of the heavy wing stays script-free
	}

	// A NON-LEAD player's wave: mass at home, then strike together. Half the
	// lead's scaled force is a real raid without hoarding a second air army.
	if (!IsAirLead() && !gStrike
		&& (ai.GetTunable("apex_air_home_wave", TUNE_AIR_HOME_WAVE) > 0.f)
		&& (StandingHeldMass() * 2.f >= float(ScaledBombers()))
		&& (FspQuietNow() || (ReadyFighters() >= EscortWant())))   // apex-patch (local) 188: no launch waits for fighters in a quiet sky
	{
		NaLegacy("home wave massed");
	}
	// ...and whoever holds the pool flies it on the lead's own terms (apexearth
	// 2026-10-03: "anybody should be able to do this stuff ... what's the use of
	// piling bombers and then never ever using them"): t11 sat on 39 pooled
	// bombers for 13 minutes waiting on an escort count.
	if (!IsAirLead() && !gStrike && (HomeBombers() >= AIR_BOMBERS) && !WingGrowing())
		NaLegacy("pool at its worth");

	if (!IsAirLead() || gStrike)
		return;

	if (!gAnnounced && Armed()) {
		gAnnounced = true;
		AiLog(Factory::T() + "apex: air assassin armed, enemyAA="
			+ formatFloat(EnemyAACost(), "", 0, 0)
			+ "/" + formatFloat(AIR_AA_CEILING, "", 0, 0));
	}

	// Constructors and nanos assist the plant while the force is being built.
	// Economy::AiUpdateEconomy recomputes isAssistRequired every update, so the
	// flag has to be asserted here rather than set once; it is dropped again in
	// Release() so the assist does not outlive the strike.
	if (Committed() && WingGrowing())
		Economy::isSwitchAssist = true;

	// Do not start an air force while the ground war is being lost badly: the
	// assassin fields no ground army while it builds, affordable from a stable
	// position and not from a losing one. GROUND_LOST_RATIO rather than
	// Military::LosingGround(), which fires at mere parity and would cancel the
	// strategy almost always -- this wants a real deficit. Checked only before
	// COMMITTING; a force already paid for is better spent than abandoned, and
	// Update()'s own abort path below handles anti-air appearing mid-build.
	// A wing already standing is not held hostage to it: with planes bought,
	// the clock below starts and the strike rules apply.
	const float ourGround = Military::TeamArmyCost();
	const float foeGround = Military::EnemyArmyCost();
	// The ground-war hold-off that stood here is gone (see WingBuys); the
	// deficit is logged with the commit instead.
	if (!Committed() && (Bombers() == 0) && (foeGround > ourGround * GROUND_LOST_RATIO)
		&& (ai.frame >= gNextLog)) {
		gNextLog = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: air assassin committing behind on the ground "
			+ formatFloat(ourGround, "", 0, 0) + " vs " + formatFloat(foeGround, "", 0, 0));
	}

	if (!Committed() && Armed()) {
		CCircuitDef@ first = FactoryToBuild();
		if (first !is null) {
			gCommitFrame = ai.frame;
			gCommitBombers = ScaledBombers();
			RollDeadline();
			AiLog(Factory::T() + "apex: air assassin committing, first plant "
				+ first.GetName());
		} else if (Bombers() > 0) {
			// The wing can stand without this player ever ASKING for a
			// plant -- the market builds air plants on its own law, so
			// FactoryToBuild() reads null and nothing starts the clock, and
			// the wing is held forever. A standing bomber commits the
			// deadline.
			gCommitFrame = ai.frame;
			gCommitBombers = ScaledBombers();
			RollDeadline();
			AiLog(Factory::T() + "apex: air clock started -- wing standing, "
				+ Bombers() + " bombers, sizing " + gCommitBombers
				+ ", window " + (gDeadlineFrames / MINUTE) + "m");
		}
	}

	// Standing down is gone: a wing that cannot grow any further goes with
	// what stands, because the next plane not paying is the end of "build up"
	// and the beginning of "eventually" -- and the planes are already bought.
	// What stands must still be a wing: below the floor this threw a spent
	// run's survivors back out the tick they were recalled, six at a time.
	if (Massed()) {
		NaLegacy("massed");
	} else if (Committed() && !WingGrowing() && (HomeBombers() >= AIR_BOMBERS)) {
		NaLegacy("wing at its worth");
	} else if (Committed() && (ai.frame > gCommitFrame + gDeadlineFrames)
		&& (CmdBomberMass() >= DeadlineBombBar()))
	{
		NaLegacy("deadline");
	}

	// Why we are NOT armed, when we hold the role -- without this the only
	// evidence is silence, indistinguishable from a dead build.
	if (!Armed() && (ai.frame >= gNextLog)) {
		gNextLog = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: air lead NOT armed"
			+ " frame=" + ai.frame + "/" + AIR_FROM
			+ " enemyAA=" + formatFloat(EnemyAACost(), "", 0, 0)
			+ "/" + formatFloat(AIR_AA_CEILING, "", 0, 0)
			+ " prize=" + int(EcoDensity())
			+ " next=" + formatFloat(MarginalGain(BuyableBomberDef(), HeldBombers()), "", 0, 0)
			+ " held=" + HeldBombers() + "/" + ScaledBombers());
	}

	// Heartbeat. A gate that never fires and an input that is dead read the same
	// in a log that only prints on transitions.
	if (Armed() && (ai.frame >= gNextLog)) {
		gNextLog = ai.frame + 60 * SECOND;
		CCircuitDef@ want = FactoryToBuild();
		const int buy = BuyableBomberDef();
		AiLog(Factory::T() + "apex: air " + Bombers() + "/" + ScaledBombers()
			+ " bombers, " + Fighters() + "/" + ScaledFighters() + " fighters"
			+ " bar=" + (Committed() ? int(DeadlineBombBar()) : -1)
			+ " plants=" + Have(gPlant1) + "," + Have(gPlant2)
			+ " cons=" + (HaveAirCon() ? "1" : "0")
			+ " want=" + ((want is null) ? "-" : want.GetName())
			+ " enemyAA=" + formatFloat(EnemyAACost(), "", 0, 0)
			+ " structs=" + int(aiEnemyMgr.GetEnemyStructCost())
			+ " cell=" + int(EcoDensity())
			+ " next=" + int(MarginalGain(buy, HeldBombers()))
			+ "/" + ((buy < 0) ? 0 : int(Catalog::gCostM[buy]
				* ai.GetTunable("apex_air_payoff", TUNE_AIR_PAYOFF)))
			+ " held=" + HeldBombers());
	}
}

//------------------------------------------------------------------------------
// apex-patch (local) 99o: SIGHT MEMORY. Scouts were sent only where we already believed they were (user 2026-12-10:
// "scout around the edges as well, scout previously unscouted areas"). A grid of cells remembers the frame each
// cell's centre was last in our or an ally's sight; every other free scout flies to the stalest, edges first.
//------------------------------------------------------------------------------
array<int> gSmSeen;   // last frame in sight, -1 never
int gSmW = 0, gSmH = 0, gSmNext = 0, gSmTickAt = 0, gSmapLogAt = 0;
float gSmCell = 1024.f;

bool SmOn()
{
	return (ai.GetTunable("apex_scout_explore", TUNE_SCOUT_EXPLORE) > 0.f)
		|| (ai.GetTunable("apex_strike_look", TUNE_STRIKE_LOOK) > 0.f);
}

void SmInit()
{
	if (gSmW > 0)
		return;
	gSmCell = ai.GetTunable("apex_sight_cell", TUNE_SIGHT_CELL);
	if (gSmCell < 256.f)
		gSmCell = 256.f;
	const float smMw = float(AiTerrainWidth());
	const float smMh = float(AiTerrainHeight());
	gSmW = int(smMw / gSmCell);
	if (float(gSmW) * gSmCell < smMw)
		++gSmW;
	gSmH = int(smMh / gSmCell);
	if (float(gSmH) * gSmCell < smMh)
		++gSmH;
	if (gSmW < 1)
		gSmW = 1;
	if (gSmH < 1)
		gSmH = 1;
	gSmSeen.resize(uint(gSmW * gSmH));
	for (uint c = 0; c < gSmSeen.length(); ++c)
		gSmSeen[c] = -1;
}

// A cell's centre, kept on the map (the last row and column can be narrower than a cell).
AIFloat3 SmCentre(int c)
{
	const float smMw = float(AiTerrainWidth());
	const float smMh = float(AiTerrainHeight());
	float x = (float(c % gSmW) + 0.5f) * gSmCell;
	float z = (float(c / gSmW) + 0.5f) * gSmCell;
	if (x > smMw - 64.f)
		x = smMw - 64.f;
	if (z > smMh - 64.f)
		z = smMh - 64.f;
	return AIFloat3(x, 0.f, z);
}

int SmCellOf(const AIFloat3& in p)
{
	int cx = int(p.x / gSmCell);
	int cz = int(p.z / gSmCell);
	cx = (cx < 0) ? 0 : ((cx >= gSmW) ? gSmW - 1 : cx);
	cz = (cz < 0) ? 0 : ((cz >= gSmH) ? gSmH - 1 : cz);
	return cz * gSmW + cx;
}

bool SmEdge(int c)
{
	const int cx = c % gSmW;
	const int cz = c / gSmW;
	return (cx == 0) || (cz == 0) || (cx == gSmW - 1) || (cz == gSmH - 1);
}

void SmTick()
{
	if (!SmOn())
		return;
	SmInit();
	if (ai.frame < gSmTickAt)
		return;
	gSmTickAt = ai.frame + SECOND;
	const int smN = int(gSmSeen.length());
	for (int s = 0; s < 8; ++s) {
		if (ai.IsPosInLos(SmCentre(gSmNext)))
			gSmSeen[gSmNext] = ai.frame;
		gSmNext = (gSmNext + 1) % smN;
	}
	if (ai.frame >= gSmapLogAt) {
		gSmapLogAt = ai.frame + 60 * SECOND;
		int seen = 0, never = 0, edgeNever = 0;
		for (int c = 0; c < smN; ++c) {
			if (gSmSeen[c] >= 0) {
				++seen;
			} else {
				++never;
				if (SmEdge(c))
					++edgeNever;
			}
		}
		AiLog(Factory::T() + "apex: sight-map t=" + ai.teamId + " seen=" + seen + "/" + smN + " never=" + never
			+ " edgeNever=" + edgeNever + " cell=" + int(gSmCell));
	}
}

// Seconds since the cell at p was last in sight: 0 when it is now, 1e9 never.
float SmAgeAt(const AIFloat3& in p)
{
	if (ai.IsPosInLos(p))
		return 0.f;
	SmInit();
	const int c = SmCellOf(p);
	if (gSmSeen[c] < 0)
		return 1.0e9f;
	return float(ai.frame - gSmSeen[c]) / float(SECOND);
}

// The stalest cell for a scout at `from`, not in `taken`, not inside our base, not seen within a minute: never-seen
// edge cells, then never-seen, then the longest unseen with edges x1.5; nearer first on ties. -1: none.
int SmPick(const AIFloat3& in from, const array<int>& in taken)
{
	SmInit();
	const float baseR = aiMilitaryMgr.GetBaseDefRange();
	int pick = -1;
	float pickS = 0.f;
	for (int c = 0; c < int(gSmSeen.length()); ++c) {
		if (taken.find(c) >= 0)
			continue;
		const AIFloat3 cp = SmCentre(c);
		if (Builder::gHomeSet && (cp.distance2D(Builder::gHomePos) <= baseR))
			continue;
		const bool edge = SmEdge(c);
		float sc;
		if (gSmSeen[c] < 0) {
			sc = 1.0e7f + (edge ? 1.0e6f : 0.f);
		} else {
			const float age = float(ai.frame - gSmSeen[c]) / float(SECOND);
			if (age < 60.f)
				continue;
			sc = age * (edge ? 1.5f : 1.f);
		}
		sc -= cp.distance2D(from) * 0.001f;
		if ((pick < 0) || (sc > pickS)) {
			pick = c;
			pickS = sc;
		}
	}
	return pick;
}

// apex-patch (local) 99o: the nearest idle air look-scout flies straight at `at`; its id, -1 when none.
int StrikeLookSend(const AIFloat3& in at)
{
	CCircuitUnit@ slBest = null;
	float slD = 0.f;
	const array<int>@ slOwned = Market::OwnedDefs();
	for (uint oi = 0; oi < slOwned.length(); ++oi) {
		const int d = slOwned[oi];
		if (!IsLookDef(d))
			continue;
		array<CCircuitUnit@>@ us = Commanded(Catalog::Def(d), at, 0.f);
		if (us is null)
			continue;
		for (uint i = 0; i < us.length(); ++i) {
			if ((us[i] is null) || (us[i].CmdQueueSize() > 0) || (int(us[i].id) == gLookScout))
				continue;
			const float dd = us[i].GetPos(ai.frame).distance2D(at);
			if ((slBest is null) || (dd < slD)) {
				@slBest = us[i];
				slD = dd;
			}
		}
	}
	if (slBest is null)
		return -1;
	slBest.CmdMoveTo(at);
	Cover(slBest, at, "strike-look");
	return int(slBest.id);
}

// apex-patch (local) 99o (+99p muster): ONE HOLD ON A BOMBER GO. Strike look (user 2026-12-10, "Both"): a cell not
// in our sight within apex_strike_look_s gets the nearest idle scout and the launch waits up to
// apex_strike_look_wait_s or until the cell is seen; a fresh cell launches at once with a scout flying ahead.
// ACCEPTED: a strike scout that dies costs the full wait.
int gLhLookFrom = -1;     // the look hold's start, -1 none
bool gLhLeadSent = false;
int gLhLookId = -1;
AIFloat3 gNaBestAt;       // the last bomber decision's best cell (the wing's wanted look goes there)
bool gNaBestHas = false;

AIFloat3 WingLookAt()
{
	if (gNaBestHas && OnMap(gNaBestAt) && (ai.GetTunable("apex_strike_look", TUNE_STRIKE_LOOK) > 0.f))
		return gNaBestAt;
	return Front::FoeAnchor();
}

bool LhLookHolds(const AIFloat3& in at)
{
	if (ai.GetTunable("apex_strike_look", TUNE_STRIKE_LOOK) <= 0.f)
		return false;
	const float age = SmAgeAt(at);
	if (age <= ai.GetTunable("apex_strike_look_s", TUNE_STRIKE_LOOK_S)) {
		if (gLhLookFrom >= 0)
			return false;   // seen while held: LhEnd logs the wait
		if (!gLhLeadSent) {
			gLhLeadSent = true;
			const int lead = StrikeLookSend(at);
			AiLog(Factory::T() + "apex: strike-look t=" + ai.teamId + " cell=" + int(at.x) + "," + int(at.z)
				+ " age=" + int(age) + " scout=" + lead + " waited=0 go=1");
		}
		return false;
	}
	if (gLhLookFrom < 0) {
		gLhLookId = StrikeLookSend(at);
		if (gLhLookId < 0)
			return false;   // nothing to look with: go
		gLhLookFrom = ai.frame;
		AiLog(Factory::T() + "apex: strike-look t=" + ai.teamId + " cell=" + int(at.x) + "," + int(at.z)
			+ " age=" + ((age >= 1.0e8f) ? "never" : ("" + int(age))) + " scout=" + gLhLookId + " waited=0 go=0");
	}
	return ai.frame - gLhLookFrom < int(ai.GetTunable("apex_strike_look_wait_s", TUNE_STRIKE_LOOK_WAIT_S)) * SECOND;
}

// The hold is over: launched (go) or the decision went to WAIT for its own reasons.
void LhEnd(bool go, const AIFloat3& in at)
{
	if (gLhLookFrom >= 0)
		AiLog(Factory::T() + "apex: strike-look t=" + ai.teamId + " cell=" + int(at.x) + "," + int(at.z)
			+ " age=" + int(SmAgeAt(at)) + " scout=" + gLhLookId
			+ " waited=" + ((ai.frame - gLhLookFrom) / SECOND) + " go=" + (go ? 1 : 0));
	gLhLookFrom = -1;
	gLhLookId = -1;
	gLhLeadSent = false;
	MusterEnd(go);   // apex-patch (local) 99p
}

// True: hold this GO.
// apex-patch (local) 99p: a decision that never reached the hold (team air, a strike out, no group) or a launch from
// another path clears it, so a stale timer cannot let a later GO skip its look or muster.
void LhReset()
{
	gLhLookFrom = -1;
	gLhLookId = -1;
	gLhLeadSent = false;
	if (gMusterOn)
		AiLog(Factory::T() + "apex: muster t=" + ai.teamId + " reset waited=" + ((ai.frame - gMuFrom) / SECOND));
	gMusterOn = false;
	gMuFrom = -1;
}

bool LhHolds(const AIFloat3& in at)
{
	if (RefitOn())   // apex-patch (local) 99p: fighters first
		return true;
	const bool lhLook = LhLookHolds(at);
	const bool lhMuster = MusterHolds();   // apex-patch (local) 99p
	return lhLook || lhMuster;
}

//------------------------------------------------------------------------------
// apex-patch (local) 99p: THE RAID MUSTERS (user 2026-12-10: "the bombing raids seem too small now"). The wave took
// only bombers already at home: team 1 held 24 and flew 2, the rest patrolling (99m) or defending an ally. On a GO,
// held bombers are called home and the launch waits for apex_muster_frac of their mass, at most apex_muster_s.
//------------------------------------------------------------------------------
bool gMusterOn = false;
int gMuFrom = -1;
int gMuCalled = 0;

float MusterPresent()
{
	const float muR = BsBaseR();
	float muP = 0.f;
	for (int i = 0; i < 3; ++i) {   // v0.5.28: StrikeDef 0-2 are the bombers
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] is null) || BsHolds(us[k]) || InWave(us[k].id))
				continue;
			if (us[k].GetPos(ai.frame).distance2D(Builder::gHomePos) <= muR)
				muP += BomberUnits(d);
		}
	}
	return muP;
}

// Every held bomber away from home flies home (patrol and defence posts are left for the raid).
void MusterCall()
{
	const float muR = BsBaseR();
	gMuCalled = 0;
	for (int i = 0; i < 3; ++i) {   // v0.5.28: StrikeDef 0-2 are the bombers
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] is null) || BsHolds(us[k]) || InWave(us[k].id))
				continue;
			if (us[k].GetPos(ai.frame).distance2D(Builder::gHomePos) > muR) {
				us[k].CmdMoveTo(Builder::gHomePos);
				++gMuCalled;
			}
		}
	}
}

bool MusterHolds()
{
	const float muFrac = ai.GetTunable("apex_muster_frac", TUNE_MUSTER_FRAC);
	if ((muFrac <= 0.f) || !Builder::gHomeSet)
		return false;
	if (gMusterOn && !MusterLive()) {
		gMusterOn = false;
		gMuFrom = -1;
	}
	const float muHeld = StandingHeldMass();   // finished bombers only: Have() counts frames
	const float muPres = MusterPresent();
	if (muPres >= muFrac * muHeld)
		return false;
	if (!gMusterOn) {
		gMusterOn = true;
		gMuFrom = ai.frame;
		BsReleaseAll(1, "muster");
		MusterCall();
		AiLog(Factory::T() + "apex: muster t=" + ai.teamId + " present=" + int(muPres) + " held=" + int(muHeld)
			+ " called=" + gMuCalled + " waited=0 go=0");
	}
	return ai.frame - gMuFrom < int(ai.GetTunable("apex_muster_s", TUNE_MUSTER_S)) * SECOND;
}

// The muster outlives a WAIT for a grace window (it would otherwise flap: called home, re-taken for defence, called
// again); it ends on a launch, on a reset, or when it lapses.
bool MusterLive()
{
	return gMusterOn && (ai.frame - gMuFrom <= int(ai.GetTunable("apex_muster_s", TUNE_MUSTER_S) + 30.f) * SECOND);
}

void MusterEnd(bool go)
{
	if (!go && MusterLive())
		return;
	if (gMusterOn)
		AiLog(Factory::T() + "apex: muster t=" + ai.teamId + " present=" + int(MusterPresent())
			+ " held=" + int(StandingHeldMass()) + " waited=" + ((ai.frame - gMuFrom) / SECOND) + " go=" + (go ? 1 : 0));
	gMusterOn = false;
	gMuFrom = -1;
}

// apex-patch (local) 99p: A RAID TOO SMALL FOR ITS CELL MAKES THE NEXT ONE BIGGER (user 2026-12-10: "if that bombing
// raid was too small to destroy target ... increase the number of bombers for next raid"): x1.5 on the bar per run
// that ends with buildings still known in its cell, up to x4; x0.8 per run that clears it, down to x1.
float gRaidMul = 1.f;

// apex-patch (local) 99p: FIGHTERS FIRST AFTER A RAID (user 2026-12-10: "prioritise rebuilding fighters then bombers
// after a raid"). From a run's end until the fighters standing at its launch are back, or apex_refit_s, air plants
// build no bombers and fighters skip the mutes, and a bomber GO waits.
// ACCEPTED: an air war lost does not starve bombers past apex_refit_s.
int gRefitFrom = -1;
int gRefitTarget = 0;
int gRefitAtLaunch = 0;

bool RefitOn()
{
	if (gRefitFrom < 0)
		return false;
	if (FspQuietNow()) {   // apex-patch (local) 188: in a quiet sky no launch and no bomber purchase waits for fighters, full or not
		AiLog(Factory::T() + "apex: refit t=" + ai.teamId + " close fighters=" + Fighters() + " target=" + gRefitTarget
			+ " s=" + ((ai.frame - gRefitFrom) / SECOND) + " why=quiet");
		gRefitFrom = -1;
		return false;
	}
	const bool rfDone = Fighters() >= gRefitTarget;
	if (rfDone || (ai.frame - gRefitFrom >= int(ai.GetTunable("apex_refit_s", TUNE_REFIT_S)) * SECOND)) {
		AiLog(Factory::T() + "apex: refit t=" + ai.teamId + " close fighters=" + Fighters() + " target=" + gRefitTarget
			+ " s=" + ((ai.frame - gRefitFrom) / SECOND) + " why=" + (rfDone ? "target" : "cap"));
		gRefitFrom = -1;
		return false;
	}
	return true;
}

void RunEndAdjust()
{
	if (gNaCellOn && (ai.GetTunable("apex_raid_grow", TUNE_RAID_GROW) > 0.f)) {
		const float rgR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
		const bool rgClear = aiEnemyMgr.GetEnemyStructCostAt(gNaCellAt, rgR) <= 1.f;
		// apex-patch (local) 187: after a flown raid the bar moves only when at least half of it arrived (D6), up to apex_raid_mul_max
		const float rgMax = gRfyAdj ? ai.GetTunable("apex_raid_mul_max", TUNE_RAID_MUL_MAX) : 4.f;
		const bool rgHold = gRfyAdj && !gRfyAdjHalf;   // an unscored flown raid: the bar stays
		if (!rgHold && rgClear)
			gRaidMul = (gRaidMul * 0.8f < 1.f) ? 1.f : gRaidMul * 0.8f;
		else if (!rgHold)
			gRaidMul = (gRaidMul * 1.5f > rgMax) ? rgMax : gRaidMul * 1.5f;
		AiLog(Factory::T() + "apex: raid-size t=" + ai.teamId + " mul=" + Market::NnF(gRaidMul, 2)
			+ " cleared=" + (rgClear ? 1 : 0));
	}
	gRfyAdj = false;   // apex-patch (local) 187: read once
	if ((ai.GetTunable("apex_refit_s", TUNE_REFIT_S) > 0.f) && (Fighters() < gRefitAtLaunch)) {
		gRefitFrom = ai.frame;
		gRefitTarget = gRefitAtLaunch;
		AiLog(Factory::T() + "apex: refit t=" + ai.teamId + " open fighters=" + Fighters() + " target=" + gRefitTarget);
	}
}

// apex-patch (local) 99p: the hoard's cell, for the log: its two richest building groups.
string NaCellTop(const AIFloat3& in at, float r)
{
	array<int> ctD;
	array<float> ctV;
	array<int> ctN;
	for (uint e = 0; e < gNaEcoP.length(); ++e) {
		if (gNaEcoP[e].distance2D(at) > r)
			continue;
		const int ctAt = ctD.find(gNaEcoD[e]);
		if (ctAt < 0) {
			ctD.insertLast(gNaEcoD[e]);
			ctV.insertLast(gNaEcoV[e]);
			ctN.insertLast(1);
		} else {
			ctV[ctAt] += gNaEcoV[e];
			++ctN[ctAt];
		}
	}
	string ctS = "";
	for (int pass = 0; pass < 2; ++pass) {
		int ctB = -1;
		for (uint j = 0; j < ctV.length(); ++j)
			if ((ctV[j] >= 0.f) && ((ctB < 0) || (ctV[j] > ctV[ctB])))
				ctB = int(j);
		if (ctB < 0)
			break;
		ctS += ((pass > 0) ? "," : "") + Catalog::Def(ctD[ctB]).GetName() + "x" + ctN[ctB];
		ctV[ctB] = -1.f;
	}
	return ctS;
}

// apex-patch (local) 99p: edge first (user 2026-12-10: "pick targets closer to the edge of the base first, to ensure
// more likelyhood of damage"): a cell's value x (0.6 + 0.4 x the share of their economy nearer their anchor).
float NaEdgeF(const AIFloat3& in at)
{
	if ((ai.GetTunable("apex_edge_first", TUNE_EDGE_FIRST) <= 0.f) || (gNaEcoP.length() == 0))
		return 1.f;
	const AIFloat3 efFoe = NaFoe();
	if (!OnMap(efFoe))
		return 1.f;
	const float efD = at.distance2D(efFoe);
	int efIn = 0;
	for (uint e = 0; e < gNaEcoP.length(); ++e)
		if (gNaEcoP[e].distance2D(efFoe) < efD)
			++efIn;
	return 0.6f + 0.4f * float(efIn) / float(gNaEcoP.length());
}

}  // namespace Air
