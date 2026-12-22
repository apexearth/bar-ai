namespace Air {

//------------------------------------------------------------------------------
// THE WAVE ROSTER. A strike owns the aircraft that were standing when it
// launched, and nothing else. Without this, gStrike alone opened HoldsUnit for
// every plane, so each one built during a run left the pad alone into airspace
// the wave had already stirred up -- and, because ReArm counted TOTAL bombers,
// that same trickle held the count above the spent bar and the strike never
// re-armed. One wave, then a full rebuild, is worth more than a permanent
// dribble of the same metal.
//------------------------------------------------------------------------------

// The six defs a strike can be made of, in one place so the roster, the hold
// gate and the survivor count cannot drift apart. Indices 0-2 are bombers (2 the atomic), 3-4 fighters.
CCircuitDef@ StrikeDef(int i)
{
	if (i == 0) return gBomber;
	if (i == 1) return gBomber1;
	if (i == 2) return gBomberN;
	if (i == 3) return gFighter;
	if (i == 4) return gFighter1;
	return null;
}

bool InList(const array<Id>@ l, Id id)
{
	if (l is null)
		return false;
	for (uint i = 0; i < l.length(); ++i) {
		if (l[i] == id)
			return true;
	}
	return false;
}

bool InWave(Id id)
{
	return InList(gWave, id);
}

// The wave's bomb tasks, one per bomber type, each made on its first arrival and closed to all but the wave
// (Military::JwCommit): a bomber finished after the launch is held for the next wave.
array<IUnitTask@> gStrikeT;
array<int> gStrikeTDef;

bool StrikeHolds(CCircuitUnit@ unit)
{
	return Military::AirGthOn() && gStrike && InWave(unit.id);
}

IUnitTask@ StrikeTask(CCircuitUnit@ unit)
{
	if (!StrikeHolds(unit))
		return null;
	const int d = int(unit.circuitDef.id);
	for (uint i = 0; i < gStrikeT.length(); ++i) {
		if ((gStrikeTDef[i] == d) && (gStrikeT[i] !is null) && !gStrikeT[i].IsDead())
			return gStrikeT[i];
	}
	IUnitTask@ t = aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::BOMB));
	if (t is null)
		return null;
	Military::JwCommitIds(t, gWave, int(unit.id));
	gStrikeT.insertLast(t);
	gStrikeTDef.insertLast(d);
	return t;
}

// A wave fighter's guard on its bomber: made at the launch, it takes the wave's fighters only.
IUnitTask@ WaveCoverTask(CCircuitUnit@ b, CCircuitUnit@ unit)
{
	IUnitTask@ t = aiMilitaryMgr.Enqueue(TaskF::Guard(b));
	if ((t is null) || t.IsJoinCommitted())
		return t;
	array<CCircuitUnit@>@ on = t.GetUnits();
	if ((on is null) || (on.length() == 0))
		Military::JwCommitIds(t, gWave, int(unit.id));
	return t;
}

// Everything airborne right now becomes the wave. Called from Release().
void BuildWave()
{
	gStrikeT.resize(0);
	gStrikeTDef.resize(0);
	gWave.resize(0);
	gRunWave.resize(0);
	gWaveBombers = 0;
	gWaveMass = 0.f;
	gWaveFighters = 0;
	FspEndOwn();   // apex-patch (local) 188: fighters of the last raid's tour are let go before the roster is built
	// apex_gather: the wave is what stands where it gathers (the team rally, else home); a plane elsewhere --
	// still flying in, or handed over at an ally's base -- is sent there for the next wave
	const bool gth = Military::AirGthOn();
	const bool atRally = TairOn() && (TairPhase() != TA_PH_NONE);
	const AIFloat3 gatherAt = atRally ? TairRally() : Builder::gHomePos;
	float gatherR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R) * 1.5f;
	if (!atRally && (aiMilitaryMgr.GetBaseDefRange() > gatherR))
		gatherR = aiMilitaryMgr.GetBaseDefRange();
	int away = 0;
	// apex-patch (local) 99p: AT LEAST AS MANY FIGHTERS STAY HOME AS GO (user 2026-12-10: "so the base is not left
	// completely open for a counter attack"): fighters at home are gathered, then half of them join.
	array<CCircuitUnit@> ftrHome;
	const bool ftrRes = ai.GetTunable("apex_fighter_reserve", TUNE_FIGHTER_RESERVE) > 0.f;
	gRefitAtLaunch = Fighters();
	for (int i = 0; i < 5; ++i) {
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] is null) || Covering(us[k].id) || BsHolds(us[k]) || FspTouring(us[k].id))   // apex-patch (local) 99m: a held bomber stays on its target; 188: a fighter already with an ally's raid stays there
				continue;
			if (gth && OnMap(gatherAt) && (us[k].GetPos(ai.frame).distance2D(gatherAt) > gatherR)) {
				IUnitTask@ ut = us[k].task;
				if (((ut is null) || (ut.GetType() == Task::Type::IDLE)) && (us[k].CmdQueueSize() == 0))
					us[k].CmdMoveTo(gatherAt);
				++away;
				continue;
			}
			if ((i >= 3) && ftrRes) {   // v0.5.28: StrikeDef 3 and 4 are the fighters
				ftrHome.insertLast(us[k]);
				continue;
			}
			gWave.insertLast(us[k].id);
			if (i < 3) {
				gRunWave.insertLast(us[k].id);
				++gWaveBombers;
				gWaveMass += BomberUnits(d);
			} else {
				++gWaveFighters;
			}
		}
	}
	if (ftrRes) {
		// apex-patch (local) 188: in a quiet sky (no armed enemy plane seen for 5 min) all the fighters at home but the guard go
		// with a wave of 3 or more bombers, not half of them (spare.as FspWaveSpare); otherwise half, as before
		array<CCircuitUnit@> fspGo;
		const bool fspQ = FspWaveSpare(ftrHome, gWaveBombers, fspGo);
		const uint ftrGo = fspQ ? fspGo.length() : (ftrHome.length() / 2);
		for (uint j = 0; j < ftrGo; ++j) {
			if (fspQ)
				gWave.insertLast(fspGo[j].id);
			else
				gWave.insertLast(ftrHome[j].id);
			++gWaveFighters;
		}
		AiLog(Factory::T() + "apex: fighter-reserve t=" + ai.teamId + " home=" + (ftrHome.length() - ftrGo)
			+ " sent=" + ftrGo + " bombers=" + gWaveBombers);
	}
	Military::JwRefused(int(Task::FightType::BOMB), away);
}

// The wave's combined threat value, the mass the bomb task weighs AA against.
float WavePower()
{
	float p = 0.f;
	for (int i = 0; i < 3; ++i) {
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && InWave(us[k].id))
				p += Catalog::gPower[int(d.id)];
		}
	}
	return p;
}

// Prune the roster to what is still flying. Death is the only way out of it, so
// this is also what tells ReArm the run is over.
void ScanWave()
{
	if (gWave.length() == 0) {
		gWaveBombers = 0;
		gWaveMass = 0.f;
		gWaveFighters = 0;
		return;
	}
	array<Id> alive;
	int bomb = 0;
	float mass = 0.f;
	int fight = 0;
	for (int i = 0; i < 5; ++i) {
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] is null) || !InWave(us[k].id))
				continue;
			alive.insertLast(us[k].id);
			if (i < 3) { ++bomb; mass += BomberUnits(d); } else ++fight;
		}
	}
	gWave = alive;
	gWaveBombers = bomb;
	gWaveMass = mass;
	gWaveFighters = fight;
}

// Bombers of the SCORED run still alive. Separate from the roster because the
// run settles on its own clock and the roster is cleared when the strike ends.
// A survivor the model has since taken is alive but no longer ours to score: gRunTaken counts them.
int gRunTaken = 0;
int RunSurvivors()
{
	gRunTaken = 0;
	if (gRunWave.length() == 0)
		return 0;
	int n = 0;
	for (int i = 0; i < 3; ++i) {
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && InList(gRunWave, us[k].id)) {
				++n;
				if (Held(us[k]))
					++gRunTaken;
			}
		}
	}
	return n;
}

// Bombers/fighters standing at home, i.e. NOT part of the wave that is out.
// THE WING IS WEIGHED, NOT COUNTED. The bars (ScaledBombers, the deadline)
// were laid out in advanced-bomber units; a heavy gunship counted as ONE of
// them, so nine Tyrannus -- 50k of air -- sat at home for a dozen minutes
// under a bar of 22 (apexearth 2026-09-14: "when are we going to use it? It
// is very boring"). Every bomber def weighs its cost over the advanced
// bomber's; held and flown are compared in those units.
float gWaveMass = 0.f;
float BomberUnits(CCircuitDef@ d)
{
	// The atomic bomber is its own strike (atomic.as): read as ten Phoenixes
	// of mass, one Liche sent a four-plane wave at the deadline bar.
	if ((d is null) || IsAtomicDef(int(d.id)))
		return 0.f;
	const float unit = ((gBomber !is null) && (Catalog::gCostM[int(gBomber.id)] > 1.f))
			? Catalog::gCostM[int(gBomber.id)] : 1000.f;
	const float w = Catalog::gCostM[int(d.id)] / unit;
	return (w < 1.f) ? 1.f : w;
}
float BomberMass()
{
	return float(Have(gBomber)) * BomberUnits(gBomber) + float(Have(gBomber1)) * BomberUnits(gBomber1)
		+ float(Have(gBomberN)) * BomberUnits(gBomberN);
}
int HeldBombers()  { const float n = BomberMass() - gWaveMass;  return (n < 0.f) ? 0 : int(n); }
// health per unit of BomberMass over the wing we own, so a mass of T1s soaks as T1s
float BomberHpPerUnit()
{
	float hp = 0.f;
	for (int k = 0; k < 3; ++k) {
		CCircuitDef@ d = (k == 0) ? gBomber : (k == 1) ? gBomber1 : gBomberN;
		if ((d !is null) && (BomberUnits(d) > 0.f))
			hp += float(Have(d)) * Catalog::gHealth[int(d.id)];
	}
	const float m = BomberMass();
	return (m > 0.f) ? hp / m : 0.f;
}

// The same, of what we command: production prices the counts above (the model's planes are still ours to own, or
// the wing would rebuy what the model took); a launch tests these (they are what would fly).
float CmdBomberMass()
{
	return float(CmdHave(gBomber)) * BomberUnits(gBomber) + float(CmdHave(gBomber1)) * BomberUnits(gBomber1)
		+ float(CmdHave(gBomberN)) * BomberUnits(gBomberN);
}
int HomeBombers()  { const float n = CmdBomberMass() - gWaveMass;  return (n < 0.f) ? 0 : int(n); }

// Finished bombers at home, weighed: def.count includes nanoframes, which no
// wave can take, so one Dragon frame read as 16 bombers home and recalled the
// wave every second.
float StandingHeldMass()
{
	float m = 0.f;
	for (int i = 0; i < 3; ++i) {
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && !InWave(us[k].id))
				m += BomberUnits(d);
		}
	}
	return m;
}
// apex-patch (local) 100: FIGHTERS SOAK THE BOMBERS' AA (user 2026-12-11: "fighters can still soak up ground AA").
// The fighters held for the bombers held at home: apex_air_soak_frac of their metal in the fighter we would build, at
// most apex_air_soak_max, whether or not their fighters are seen. Half fly with the wave (99p), each guarding a bomber
// (air.cover), so they keep its pace. Bought (EscortFighterGainFor) and kept off the hunt (EvEscortWant); the launch
// gate (EscortWant) does not wait for them.
int gSoakAt = -1, gSoakN = 0, gSoakLogAt = 0;
bool AirSoakOn()
{
	return ai.GetTunable("apex_air_soak", TUNE_AIR_SOAK) > 0.f;
}

int SoakWantN()
{
	if (!AirSoakOn())
		return 0;
	if ((gSoakAt >= 0) && (ai.frame < gSoakAt + 2 * SECOND))
		return gSoakN;
	gSoakAt = ai.frame;
	gSoakN = 0;
	CCircuitDef@ sfd = ((gFighter !is null) && (Have(gPlant2) > 0)) ? gFighter : gFighter1;
	if (sfd is null)
		return 0;
	const float sfm = Catalog::gCostM[int(sfd.id)];
	if (sfm <= 0.f)
		return 0;
	float sbm = 0.f;
	for (int i = 0; i < 3; ++i) {   // v0.5.28: StrikeDef 0-2 are the bombers
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && !InWave(us[k].id))
				sbm += Catalog::gCostM[int(d.id)];
		}
	}
	int sn = int(ceil(sbm * ai.GetTunable("apex_air_soak_frac", TUNE_AIR_SOAK_FRAC) / sfm));
	const int scap = int(ai.GetTunable("apex_air_soak_max", TUNE_AIR_SOAK_MAX));
	if (sn > scap)
		sn = scap;
	gSoakN = sn;
	if ((sn > 0) && (ai.frame >= gSoakLogAt)) {
		gSoakLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: air-soak t=" + ai.teamId + " bomberM=" + int(sbm) + " want=" + sn
			+ " def=" + sfd.GetName() + " fighters=" + Fighters() + " ready=" + ReadyFighters());
	}
	return sn;
}

// apex-patch (local) 188: fighters out with an ally's raid (spare.as) are not at home; 0 with the switch off or none out
int HeldFighters() { const int n = Fighters() - gWaveFighters - FspAllyOut(); return (n < 0) ? 0 : n; }
int HomeFighters()
{
	const int n = CmdHave(gFighter) + CmdHave(gFighter1) - gWaveFighters - FspAllyOut();
	return (n < 0) ? 0 : n;
}

// Finished fighters free to fly with the next wave: not out on one, not
// covering, not scouting, not hunting.
int ReadyFighters()
{
	int n = 0;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(fd, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && !InWave(us[k].id) && !Covering(us[k].id)
				&& (FlightOutIdx(us[k].id) < 0) && !InList(gHunters, us[k].id) && !FspTouring(us[k].id))   // apex-patch (local) 188
				++n;
		}
	}
	return n;
}

// The escort a wave waits for: the lead's whole ratio, a home wave half of
// it, as the home wave is half the lead's bombers.
int EscortWant()
{
	if (FspQuietNow())   // apex-patch (local) 188: no launch waits for an escort in a quiet sky (the spare fighters go with it)
		return 0;
	const int f = ScaledFighters();
	const int w = EvEscortCap(IsAirLead() ? f : ((f + 1) / 2));
	const int need = NaEscortNeedN();
	const int base = (need > w) ? need : w;
	return int(ceil(float(base) * ai.GetTunable("apex_escort_mul", TUNE_ESCORT_MUL)));   // apex-patch (local)
}

// The run is over -- bring the survivors back so they mass with what was built
// while they were away, instead of hovering wherever the last bomb dropped.
void RecallWave()
{
	BsReleaseAll(0, "run end");   // apex-patch (local) 99m: raid holds end before the recall orders
	RfyReleaseRun();   // apex-patch (local) 187: the holds of mode 3 end here too (a run that ended on idleness lets those on a standing target finish it)
	FspEndOwn();   // apex-patch (local) 188: the fighters touring the guns are let go (home) before the recall below
	if (!Builder::gHomeSet)
		return;
	int kept = 0;
	for (int i = 0; i < 5; ++i) {
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] is null) || !InWave(us[k].id) || BsHolds(us[k]))   // apex-patch (local) 99m: defenders keep their order
				continue;
			// Past the point of no return the bomb task presses on; a raw move
			// home here only flip-flops against it (the wave "circling").
			const AIFloat3 at = us[k].GetPos(ai.frame);
			if (gStrikeHas && (RouteThreat(us[k], at, Builder::gHomePos)
					> RouteThreat(us[k], at, gStrikeAt))) {
				++kept;
				continue;
			}
			us[k].CmdMoveTo(Builder::gHomePos);
		}
	}
	if (kept > 0)
		AiLog(Factory::T() + "apex: air recall -- " + kept
			+ " bombers past the point of no return press on");
	AiLog(Factory::T() + "apex: air run end t=" + ai.teamId + " arrived=" + (gWaveArrived ? 1 : 0)
		+ " left=" + gWaveBombers + "/" + gWaveLaunched + " pressed=" + kept);
}

//------------------------------------------------------------------------------
// apex-patch (local) 99m: A BOMBER KEEPS ONE TARGET UNTIL IT DIES (user 2026-12-10: "only retarget when their
// primary target is dead, or they are dead"). The DLL's bomb task re-picks every update, so a raid bomber that has
// reached the strike cell is taken off it and held on one enemy eco or production building ("target Eco and
// production facilities, don't bother with units"); a bomber at home is held on one invader of our or an ally's base
// ("if invaders in bot base or ally base, attack regardless of aa"). Re-aimed only when its target is gone.
//------------------------------------------------------------------------------
array<int> gBsUnit;       // held bomber ids
array<int> gBsTarget;     // the enemy id each is on
array<int> gBsMode;       // 0 raid, 1 defend, 2 volley (185), 3 flown raid (187: target -1 while flying in)
array<float> gBsAlpha;    // its damage per pass, for the cover count
int gBsNextAt = 0;
int gBsLogAt = 0;
int gBsInvN = 0;          // invaders at the last tick (the doctrine's defend trigger)
int gBsInvOwn = 0;
int gBsInvAlly = 0;
int gBsReaims = 0, gBsKills = 0, gBsReleased = 0, gBsRefused = 0, gBsTaken = 0;

bool BsOn()
{
	return ai.GetTunable("apex_bomb_stick", TUNE_BOMB_STICK) > 0.f;
}

// apex-patch (local) 101: RAID BOMBERS WORK THE WHOLE STRIKE AREA (user 2026-12-11: "they should keep hitting anything
// within the area, until they are dead or all enemy is dead"). Past the area's eco buildings (99zz/99zzzz) a raid
// bomber takes its other buildings, then its ground and sea units, by cost, near and quiet first (BsPickNearIn); 99n's
// hunt comes only after. A raid bomber held keeps the run alive (ReArm), and the area must be empty to clear it.
// ACCEPTED: whole waves are lost over the area's AA more often (the user's ruling); bombs miss moving units.
int gBsAreaN = 0;   // enemies in the strike area at the last tick, eco excluded
int gBaPicks = 0, gBaLogAt = 0;
int gBaProgAt = 0;   // the last frame a hold was taken, re-aimed or killed (ReArm keeps a busy run only while recent)
bool BaOn()
{
	return BsOn() && (ai.GetTunable("apex_bomb_area", TUNE_BOMB_AREA) > 0.f);
}

// apex-patch (local) 102: RAIDS THAT STALL SHORT OF THE CELL COMMIT (user 2026-12-11: "large dragon fleets circling just
// outside the enemy base"). A wave bomber within apex_bomb_commit_r of the strike point is held on a target in the
// area, so it flies straight in instead of waiting on the stock bomb task's AA judgement outside.
// ACCEPTED: it flies the straight line through the AA on it, without the approach pattern or the decoys' lead.
int gBcN = 0, gBcLogAt = 0;
float gBcFar = 0.f;
void BcNote(float bcAt)
{
	++gBcN;
	if (bcAt > gBcFar)
		gBcFar = bcAt;
	if (ai.frame >= gBcLogAt) {
		gBcLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: bomb-commit t=" + ai.teamId + " n=" + gBcN + " d=" + int(bcAt)
			+ " far=" + int(gBcFar));
	}
}

int BaPick(CCircuitUnit@ u, const array<int>& in pBI, const array<int>& in pBD, const array<float>& in pBK,
	const array<AIFloat3>& in pBP, const array<int>& in pUI, const array<int>& in pUD, const array<float>& in pUK,
	const array<AIFloat3>& in pUP)
{
	int baT = BsPickNearIn(u, pBI, pBD, pBK, pBP, pBI);
	if (baT < 0)
		baT = BsPickNearIn(u, pUI, pUD, pUK, pUP, pUI);
	if (baT >= 0)
		++gBaPicks;
	return baT;
}

bool BsHolds(CCircuitUnit@ unit)
{
	return (gBsUnit.length() > 0) && (gBsUnit.find(int(unit.id)) >= 0);
}

// A raid target: a building that extracts, generates, converts, stores or builds.
bool BsEcoDef(int d)
{
	if (!Catalog::ValidId(d))
		return false;
	if (Catalog::gAntiNuke[d] && !Catalog::gFlyer[d] && Brain::AntiHuntOn())
		return true;   // apex-patch (local) 99t: bombs stick to and seek anti-nukes too
	if (Catalog::gMobile[d])
		return false;
	return (Catalog::gExtractsM[d] > 0.f) || (Catalog::gMakeM[d] > 0.f) || (Catalog::gMakeE[d] > 0.f)
		|| (Catalog::gConvCapacity[d] > 0.f) || (Catalog::gStoreM[d] > 0.f) || (Catalog::gStoreE[d] > 0.f)
		|| (Catalog::gBuildsList[d].length() > 0) || (Catalog::gBuildPower[d] > 0.f);
}

// apex-patch (local) 99t: an anti-nuke while the team hunts them is worth apex_anti_hunt_mul its cost.
float BsAntiMul(int d)
{
	return (Catalog::gAntiNuke[d] && Brain::AntiHuntOn()) ? ai.GetTunable("apex_anti_hunt_mul", TUNE_ANTI_HUNT_MUL) : 1.f;
}

// Still in our enemy list and not marked dead (the flags military/foemem.as drops on).
bool BsAlive(int tid)
{
	const int bsLos = aiEnemyMgr.GetEnemyUnitLos(tid);
	return (bsLos >= 0) && ((bsLos & (8 | 32 | 64)) == 0);
}

float BsAlphaOf(int d)
{
	if (!Catalog::ValidId(d))
		return 1.f;
	if (Catalog::gSurfAlpha[d] > 0.f)
		return Catalog::gSurfAlpha[d];
	return (Catalog::gAlpha[d] > 0.f) ? Catalog::gAlpha[d] : 1.f;
}

// Sorted insert, highest key first.
void BsInsert(array<int>& ids, array<int>& defs, array<float>& keys, int tid, int d, float key)
{
	uint bsAt = keys.length();
	while ((bsAt > 0) && (keys[bsAt - 1] < key))
		--bsAt;
	ids.insertAt(bsAt, tid);
	defs.insertAt(bsAt, d);
	keys.insertAt(bsAt, key);
}

// apex-patch (local) 99zz: BsInsert that keeps each candidate's position beside it.
void BsInsertP(array<int>& ids, array<int>& defs, array<float>& keys, array<AIFloat3>& pos, int tid, int d, float key,
	const AIFloat3& in p)
{
	uint bnAt = keys.length();
	while ((bnAt > 0) && (keys[bnAt - 1] < key))
		--bnAt;
	ids.insertAt(bnAt, tid);
	defs.insertAt(bnAt, d);
	keys.insertAt(bnAt, key);
	pos.insertAt(bnAt, p);
}

// apex-patch (local) 99zz: A RAID BOMBER PICKS NEAR, QUIET TARGETS (user 2026-12-10: "once bombers go into enemy
// base, they need to pick much closer targets, as they are being shredded by AA"). Of the richest apex_bomb_near_n
// candidates, value / (1 + d / apex_bomb_near_d), cut by apex_bomb_aa_w of its route's air threat relative to the
// worst route among them (no threat scale assumed). Uncovered first, as BsPick.
// ACCEPTED: the threat is the straight line now, not where AA will be when he arrives.
int gBnLogAt = 0;
int gBnLogN = 0;
int gBnPicks = 0;
int BsPickNearIn(CCircuitUnit@ u, const array<int>& in ids, const array<int>& in defs, const array<float>& in keys,
	const array<AIFloat3>& in pos, const array<int>& in cellIds)   // 99zzzz: cellIds only for the log's src
{
	if ((u is null) || (ai.GetTunable("apex_bomb_near", TUNE_BOMB_NEAR) <= 0.f))
		return BsPick(ids, defs);
	// apex-patch (local) 185: a plane that is not a Liche leaves the volley's targets to the Liches that are on them; they
	// are left out BEFORE the cap, so that the cap is not filled with targets it cannot take
	const bool bnVolley = (gBsMode.find(2) >= 0) && !IsAtomicDef(int(u.circuitDef.id));
	const int bnCap = int(ai.GetTunable("apex_bomb_near_n", TUNE_BOMB_NEAR_N));
	array<int> bnIds, bnDefs;
	array<float> bnKeys;
	array<AIFloat3> bnPos;
	for (uint bnK = 0; (bnK < ids.length()) && ((bnCap <= 0) || (bnIds.length() < uint(bnCap))); ++bnK) {
		if (bnVolley && NukeTargetHeld(ids[bnK]))
			continue;
		bnIds.insertLast(ids[bnK]);
		bnDefs.insertLast(defs[bnK]);
		bnKeys.insertLast(keys[bnK]);
		bnPos.insertLast(pos[bnK]);
	}
	const uint bnN = bnIds.length();
	if (bnN == 0)
		return -1;
	const AIFloat3 bnHere = u.GetPos(ai.frame);
	const float bnD0r = ai.GetTunable("apex_bomb_near_d", TUNE_BOMB_NEAR_D);
	const float bnD0 = (bnD0r > 1.f) ? bnD0r : 1.f;
	const float bnW = ai.GetTunable("apex_bomb_aa_w", TUNE_BOMB_AA_W);
	array<float> bnThr(bnN);
	float bnMax = 0.f;
	for (uint bnI = 0; bnI < bnN; ++bnI) {
		bnThr[bnI] = (OnMap(bnHere) && OnMap(bnPos[bnI])) ? RouteThreat(u, bnHere, bnPos[bnI]) : 0.f;
		if (bnThr[bnI] > bnMax)
			bnMax = bnThr[bnI];
	}
	const float bnFloor = ai.GetTunable("apex_bomb_aa_floor", TUNE_BOMB_AA_FLOOR);
	const float bnRef = (bnMax > bnFloor) ? bnMax : bnFloor;   // review 99zz
	int bnBest = -1, bnAny = -1;
	float bnBestS = -1.f, bnAnyS = -1.f;
	for (uint bnI = 0; bnI < bnN; ++bnI) {
		float bnS = bnKeys[bnI] / (1.f + bnPos[bnI].distance2D(bnHere) / bnD0);
		if (bnRef > 0.f) {
			const float bnF = 1.f - bnW * bnThr[bnI] / bnRef;
			bnS = (bnF > 0.f) ? (bnS * bnF) : 0.f;
		}
		if (bnS > bnAnyS) {
			bnAnyS = bnS;
			bnAny = int(bnI);
		}
		float bnDmg = 0.f;
		for (uint bnJ = 0; bnJ < gBsTarget.length(); ++bnJ) {
			if (gBsTarget[bnJ] == bnIds[bnI])
				bnDmg += gBsAlpha[bnJ];
		}
		if ((bnDmg < Catalog::gHealth[bnDefs[bnI]]) && (bnS > bnBestS)) {
			bnBestS = bnS;
			bnBest = int(bnI);
		}
	}
	if (bnBest < 0)
		bnBest = bnAny;
	if (bnBest < 0)
		return -1;
	++gBnPicks;
	if (ai.frame >= gBnLogAt) {
		gBnLogAt = ai.frame + 60 * SECOND;
		gBnLogN = 0;
	}
	if (gBnLogN < 10) {
		++gBnLogN;
		AiLog(Factory::T() + "apex: bomb-near t=" + ai.teamId + " #" + int(u.id) + " -> "
			+ Catalog::Def(bnDefs[bnBest]).GetName() + " key=" + int(bnKeys[bnBest])
			+ " d=" + int(bnPos[bnBest].distance2D(bnHere)) + " thr=" + formatFloat(bnThr[bnBest], "", 0, 2) + " of=" + formatFloat(bnMax, "", 0, 2)
			+ " cands=" + bnN + " picks=" + gBnPicks
			+ " src=" + ((cellIds.find(bnIds[bnBest]) >= 0) ? "cell" : "sight"));
	}
	return bnIds[bnBest];
}

// apex-patch (local) 99zzzz: A RAID BOMBER ALSO WEIGHS THE RICH BUILDINGS IT CAN SEE (user 2026-12-11: "aiming for
// wind while there are fusions, builders and advanced solars around"). Eco buildings in sight within apex_bomb_seek_r
// of him join the cell's candidates, in key order, before 99zz's scoring. Builders stay out (user 2026-12-10).
// ACCEPTED: a sight candidate can sit outside the raid cell; the route-AA cut still applies.
int BsPickNear(CCircuitUnit@ u, const array<int>& in ids, const array<int>& in defs, const array<float>& in keys,
	const array<AIFloat3>& in pos, const array<int>& in siIds, const array<int>& in siDefs,
	const array<float>& in siKeys, const array<AIFloat3>& in siPos)
{
	if ((u is null) || (siIds.length() == 0) || (ai.GetTunable("apex_bomb_sight", TUNE_BOMB_SIGHT) <= 0.f))
		return BsPickNearIn(u, ids, defs, keys, pos, ids);
	array<int> mgId = ids;
	array<int> mgDef = defs;
	array<float> mgKey = keys;
	array<AIFloat3> mgPos = pos;
	const float bnSkR = ai.GetTunable("apex_bomb_seek_r", TUNE_BOMB_SEEK_R);
	const AIFloat3 bnFrom = u.GetPos(ai.frame);
	for (uint bnK = 0; bnK < siIds.length(); ++bnK) {
		if ((siPos[bnK].distance2D(bnFrom) > bnSkR) || (ids.find(siIds[bnK]) >= 0))
			continue;
		BsInsertP(mgId, mgDef, mgKey, mgPos, siIds[bnK], siDefs[bnK], siKeys[bnK], siPos[bnK]);
	}
	return BsPickNearIn(u, mgId, mgDef, mgKey, mgPos, ids);
}

// The first target in order whose held bombers' damage is still short of its health; when all are covered, the first.
int BsPick(const array<int>& in ids, const array<int>& in defs)
{
	for (uint bsI = 0; bsI < ids.length(); ++bsI) {
		float bsDmg = 0.f;
		for (uint bsJ = 0; bsJ < gBsTarget.length(); ++bsJ) {
			if (gBsTarget[bsJ] == ids[bsI])
				bsDmg += gBsAlpha[bsJ];
		}
		if (bsDmg < Catalog::gHealth[defs[bsI]])
			return ids[bsI];
	}
	return (ids.length() > 0) ? ids[0] : -1;
}

// Hold a bomber on one target. The entry goes in BEFORE RemoveUnit (as Vanguard's gFlightOut does): leaving the task
// can re-elect it at once, and HoldsUnit must already answer "held".
int gSdN = 0;        // apex-patch (local) 110: diverts taken
int gSdLogAt = 0;

bool BsTake(CCircuitUnit@ u, int mode, int tid)
{
	gBsUnit.insertLast(int(u.id));
	gBsTarget.insertLast(tid);
	gBsMode.insertLast(mode);
	gBsAlpha.insertLast(BsAlphaOf(int(u.circuitDef.id)));
	IUnitTask@ bsT = u.task;
	if (bsT !is null)
		bsT.RemoveUnit(u);
	u.SetScriptFree(true);
	if (u.CmdAttackEnemy(tid)) {
		++gBsTaken;
		gBaProgAt = ai.frame;   // apex-patch (local) 101
		return true;
	}
	++gBsRefused;
	BsRelease(gBsUnit.length() - 1);
	return false;
}

// Back to the election: SetScriptFree off, and a stop so the idle event re-elects it.
void BsRelease(uint i)
{
	if (i >= gBsUnit.length())
		return;
	CCircuitUnit@ u = ai.GetTeamUnit(Id(gBsUnit[i]));
	gBsUnit.removeAt(i);
	gBsTarget.removeAt(i);
	gBsMode.removeAt(i);
	gBsAlpha.removeAt(i);
	++gBsReleased;
	if (u !is null) {
		u.SetScriptFree(false);
		u.CmdStop();
	}
}

// mode -1: every hold; else only that mode's.
void BsReleaseAll(int mode, const string& in why)
{
	int bsN = 0;
	for (uint i = gBsUnit.length(); i > 0; --i) {
		if ((mode < 0) || (gBsMode[i - 1] == mode) || ((mode == 0) && (gBsMode[i - 1] == 2))) {   // apex-patch (local) 185: the volley (mode 2) ends with the raid
			BsRelease(i - 1);
			++bsN;
		}
	}
	if (bsN > 0)
		AiLog(Factory::T() + "apex: bomb-stick t=" + ai.teamId + " released=" + bsN + " why=" + why
			+ " taken=" + gBsTaken + " reaims=" + gBsReaims + " kills=" + gBsKills + " refused=" + gBsRefused);
}

// Any raid bomber still held on a target (99n keeps the run going while one is).
bool BsRaidBusy()
{
	if ((gBsMode.find(0) >= 0) || (gBsMode.find(2) >= 0))   // apex-patch (local) 185: a volley Liche on its target keeps the run alive
		return true;
	for (uint bsI = 0; bsI < gBsMode.length(); ++bsI) {   // apex-patch (local) 187: so does a flown raid bomber on a target (mode 3)
		if ((gBsMode[bsI] == 3) && (gBsTarget[bsI] >= 0))
			return true;
	}
	return false;
}

// The radius a base is defended in: where HoldHome gathers bombers.
float BsBaseR()
{
	float bsR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R) * 1.5f;
	if (aiMilitaryMgr.GetBaseDefRange() > bsR)
		bsR = aiMilitaryMgr.GetBaseDefRange();
	return bsR;
}

// apex-patch (local) 99n: a raid bomber with nothing left in its cell takes the richest eco or production building in
// our sight now within apex_bomb_seek_r of it, by prize, preferring one its fellows' bombs do not already cover.
int gBsSeeks = 0, gBsSeekLogN = 0, gBsSeekLogAt = 0;
int BsSeek(CCircuitUnit@ u, const array<int>& in ids, const array<int>& in defs, const array<float>& in vals,
	const array<AIFloat3>& in pos)
{
	const AIFloat3 skAt = u.GetPos(ai.frame);
	const float skR = ai.GetTunable("apex_bomb_seek_r", TUNE_BOMB_SEEK_R);
	int skBest = -1, skAny = -1;
	for (uint skI = 0; skI < ids.length(); ++skI) {
		if (pos[skI].distance2D(skAt) > skR)
			continue;
		if ((skAny < 0) || (vals[skI] > vals[skAny]))
			skAny = int(skI);
		float skDmg = 0.f;
		for (uint skJ = 0; skJ < gBsTarget.length(); ++skJ) {
			if (gBsTarget[skJ] == ids[skI])
				skDmg += gBsAlpha[skJ];
		}
		if ((skDmg < Catalog::gHealth[defs[skI]]) && ((skBest < 0) || (vals[skI] > vals[skBest])))
			skBest = int(skI);
	}
	// ACCEPTED: when every target in reach is already covered, the richest is still taken (overkill while hunting).
	if (skBest < 0)
		skBest = skAny;
	if (skBest < 0)
		return -1;
	++gBsSeeks;
	if (ai.frame >= gBsSeekLogAt) {
		gBsSeekLogAt = ai.frame + 60 * SECOND;
		gBsSeekLogN = 0;
	}
	if (gBsSeekLogN < 10) {
		++gBsSeekLogN;
		AiLog(Factory::T() + "apex: bomb-seek t=" + ai.teamId + " #" + int(u.id) + " -> "
			+ Catalog::Def(defs[skBest]).GetName() + " prize=" + int(vals[skBest])
			+ " d=" + int(pos[skBest].distance2D(skAt)) + " seeks=" + gBsSeeks);
	}
	return ids[skBest];
}

void BsTick()
{
	if (!BsOn()) {
		if (gBsUnit.length() > 0)
			BsReleaseAll(-1, "off");
		gBsInvN = 0;
		return;
	}
	if (ai.frame < gBsNextAt)
		return;
	gBsNextAt = ai.frame + 2 * SECOND;
	for (uint i = gBsUnit.length(); i > 0; --i) {
		if (ai.GetTeamUnit(Id(gBsUnit[i - 1])) is null) {
			gBsUnit.removeAt(i - 1);
			gBsTarget.removeAt(i - 1);
			gBsMode.removeAt(i - 1);
			gBsAlpha.removeAt(i - 1);
		}
	}
	const float clR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	float bcR = ai.GetTunable("apex_bomb_commit_r", TUNE_BOMB_COMMIT_R);   // apex-patch (local) 102
	if (bcR < clR)
		bcR = clR;
	const float baseR = BsBaseR();
	// The bases defended: ours first, then each Apex ally's published home, nearest first.
	// ACCEPTED: a human ally publishes no home and is not covered; a dead ally's home stays covered (harmless).
	array<AIFloat3> bases;
	if (Builder::gHomeSet)
		bases.insertLast(Builder::gHomePos);
	array<Id>@ bsMates = ai.GetTeamIds();
	for (uint m = 0; (bsMates !is null) && (m < bsMates.length()); ++m) {
		const int mate = int(bsMates[m]);
		if (mate == ai.teamId)
			continue;
		const float hx = ai.ReadTeamValue(mate, "homex", -1.f);
		const float hz = ai.ReadTeamValue(mate, "homez", -1.f);
		if ((hx < 0.f) || (hz < 0.f))
			continue;
		const AIFloat3 hp(hx, 0.f, hz);
		uint bsAt = bases.length();
		while (Builder::gHomeSet && (bsAt > 1)
			&& (bases[bsAt - 1].distance2D(Builder::gHomePos) > hp.distance2D(Builder::gHomePos)))
			--bsAt;
		bases.insertAt(bsAt, hp);
	}
	const bool raidOn = gStrike && gStrikeHas;
	array<int> rId, rDef;
	array<float> rKey;
	array<AIFloat3> rPos;   // 99zz
	const bool baOn = raidOn && BaOn();   // apex-patch (local) 101: the rest of the area, buildings then units
	array<int> baBId, baBDef, baUId, baUDef;
	array<float> baBKey, baUKey;
	array<AIFloat3> baBPos, baUPos;
	array<int> baMob;   // every enemy unit listed: a raid hold on one outside the area or our sight is re-picked
	array<int> siId, siDef;   // 99zzzz: eco buildings in sight, for the raid pick
	array<float> siKey;
	array<AIFloat3> siPos;
	const bool siOn = raidOn && (ai.GetTunable("apex_bomb_sight", TUNE_BOMB_SIGHT) > 0.f);
	array<int> dId, dDef;
	array<float> dKey;
	// apex-patch (local) 110: the big invaders among them, for a strike aircraft near one
	const bool sdOn = ai.GetTunable("apex_bomb_divert", TUNE_BOMB_DIVERT) > 0.f;
	const float sdM = ai.GetTunable("apex_bomb_divert_m", TUNE_BOMB_DIVERT_M);
	const float sdR = ai.GetTunable("apex_bomb_divert_r", TUNE_BOMB_DIVERT_R);
	array<int> sdId, sdDef, sdOwn;
	array<AIFloat3> sdPos;
	array<int> hId, hDef;   // apex-patch (local) 99n: in-sight eco targets for hunting survivors
	array<float> hVal;
	array<AIFloat3> hPos;
	const bool seekOn = raidOn && (ai.GetTunable("apex_bomb_seek_r", TUNE_BOMB_SEEK_R) > 0.f);
	const AIFloat3 skFoe = seekOn ? NaFoe() : Builder::gHomePos;
	array<int> bsGone;   // buildings remembered where our sight now shows nothing: dead out of view
	int invOwn = 0;
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < total; ++e) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if (!Catalog::ValidId(d))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 ep = aiEnemyMgr.GetEnemyUnitPosAt(e);
		const int eid = int(aiEnemyMgr.GetEnemyUnitIdAt(e));
		// a geo killed out of our sight stays in the list as a ghost; held on it, a bomber attacked empty ground
		// (user 2026-12-10). Seen ground without the building in sight means it is gone.
		if (Catalog::gMobile[d] && Catalog::gAntiNuke[d] && ((los & 3) == 0))
			continue;   // review 99t: a mobile anti-nuke out of sight and radar is not where we remember it
		if (!Catalog::gMobile[d] && ((los & 1) == 0) && ai.IsPosInLos(ep)) {
			bsGone.insertLast(eid);
			continue;
		}
		if (raidOn && BsEcoDef(d) && (ep.distance2D(gStrikeAt) <= clR))
			BsInsertP(rId, rDef, rKey, rPos, eid, d, Catalog::gCostM[d] * BsAntiMul(d), ep);   // x: 99t; 99zz: pos
		if (siOn && ((los & 1) != 0) && BsEcoDef(d))   // 99zzzz
			BsInsertP(siId, siDef, siKey, siPos, eid, d, Catalog::gCostM[d] * BsAntiMul(d), ep);
		if (baOn && Catalog::gMobile[d])
			baMob.insertLast(eid);
		// ...that a bomb can hit: no aircraft, submarine or submerged building (review 101)
		if (baOn && !BsEcoDef(d) && !Catalog::gFlyer[d] && !Catalog::gSub[d] && (ep.y >= -16.f) && ((los & 3) != 0)
			&& (ep.distance2D(gStrikeAt) <= clR)) {
			if (Catalog::gMobile[d])
				BsInsertP(baUId, baUDef, baUKey, baUPos, eid, d, Catalog::gCostM[d], ep);
			else
				BsInsertP(baBId, baBDef, baBKey, baBPos, eid, d, Catalog::gCostM[d], ep);
		}
		if (seekOn && ((los & 1) != 0) && BsEcoDef(d)) {
			hId.insertLast(eid);
			hDef.insertLast(d);
			hVal.insertLast(NaPrizeOf(d, ep, skFoe, NaSpotInc()) * BsAntiMul(d));   // x: 99t
			hPos.insertLast(ep);
		}
		if (Catalog::gFlyer[d] || ((los & 3) == 0))
			continue;
		// not worth a bomber: an unarmed builder (res bots, constructors) in a base (user 2026-12-10: "exclude them")
		if ((Catalog::gBuildPower[d] > 0.f) && ((Catalog::gMaxRange[d] <= 0.f) || (Catalog::gDps[d] <= 0.f)))
			continue;
		for (uint b = 0; b < bases.length(); ++b) {
			if (ep.distance2D(bases[b]) > baseR)
				continue;
			// ACCEPTED: invaders are bombed regardless of their AA (user's ruling 2026-12-10).
			BsInsert(dId, dDef, dKey, eid, d, Catalog::gCostM[d] - float(b) * 1.0e7f);
			if (sdOn && (Catalog::gCostM[d] >= sdM)) {   // apex-patch (local) 110
				sdId.insertLast(eid);
				sdDef.insertLast(d);
				sdPos.insertLast(ep);
				sdOwn.insertLast((Builder::gHomeSet && (b == 0)) ? 1 : 0);
			}
			if (Builder::gHomeSet && (b == 0))
				++invOwn;
			break;
		}
	}
	gBsInvN = int(dId.length());
	gBsAreaN = int(baBId.length() + baUId.length());   // apex-patch (local) 101 (0 with no raid or the toggle off)
	gBsInvOwn = invOwn;
	gBsInvAlly = gBsInvN - invOwn;
	if (gBsInvN == 0)
		BsReleaseAll(1, "clear");
	if (!raidOn)
		BsReleaseAll(0, "noraid");
	// Held bombers: kept while the target stands (a defender's also while it is still inside a defended base).
	for (uint i = gBsUnit.length(); i > 0; --i) {
		const uint k = i - 1;
		if (gBsMode[k] == 3)   // apex-patch (local) 187: a raid bomber the script flies (raidfly.as) keeps its target until it is dead; RfyTick owns it
			continue;
		const bool isDef = (gBsMode[k] == 1);
		bool alive = BsAlive(gBsTarget[k]) && (bsGone.find(gBsTarget[k]) < 0);
		// apex-patch (local) 101 (review): a raid hold on a unit that left the area, or our sight and radar, re-picks
		bool baLeft = false;
		if (alive && !isDef && baOn && (baMob.find(gBsTarget[k]) >= 0) && (baUId.find(gBsTarget[k]) < 0)
			&& (rId.find(gBsTarget[k]) < 0) && (hId.find(gBsTarget[k]) < 0)) {
			alive = false;
			baLeft = true;
		}
		// apex-patch (local) 185: a volley Liche (mode 2) whose target is gone, which has passed over it or whose 40 s are out
		// is a raid bomber from here (mode 0): it picks as the others do (BsPickNear below), and its kill counts as any.
		const int vlEnd = (gBsMode[k] == 2) ? NukeVolleyEnd(k, alive) : 0;
		if (vlEnd > 0) {
			if (RfyFlies(gBsUnit[k])) {   // apex-patch (local) 187: it joins the flown raid: no target yet, RfyTick gives it one
				gBsMode[k] = 3;
				gBsTarget[k] = -1;
				continue;
			}
			gBsMode[k] = 0;
			if (alive) {
				alive = false;
				baLeft = true;
			}
		}
		if (alive && (!isDef || (dId.find(gBsTarget[k]) >= 0))) {
			// an order the engine dropped (rearm, a ghost, no path) is given again, or the hold ends
			CCircuitUnit@ ku = ai.GetTeamUnit(Id(gBsUnit[k]));
			if ((ku !is null) && (ku.CmdQueueSize() == 0) && !ku.CmdAttackEnemy(gBsTarget[k])) {
				++gBsRefused;
				BsRelease(k);
			}
			continue;
		}
		if (!alive && !baLeft) {
			++gBsKills;
			gBaProgAt = ai.frame;   // apex-patch (local) 101
		}
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gBsUnit[k]));
		gBsTarget[k] = -1;   // off the cover count while it picks
		int nt = isDef ? BsPick(dId, dDef) : BsPickNear(u, rId, rDef, rKey, rPos, siId, siDef, siKey, siPos);   // 99zz, 99zzzz
		if (!isDef && (nt < 0) && baOn && (u !is null))   // apex-patch (local) 101: the rest of the area
			nt = BaPick(u, baBId, baBDef, baBKey, baBPos, baUId, baUDef, baUKey, baUPos);
		if (!isDef && (nt < 0) && seekOn && (u !is null))   // apex-patch (local) 99n: hunt
			nt = BsSeek(u, hId, hDef, hVal, hPos);
		if ((u !is null) && (nt >= 0) && u.CmdAttackEnemy(nt)) {
			gBsTarget[k] = nt;
			++gBsReaims;
			gBaProgAt = ai.frame;   // apex-patch (local) 101
		} else {
			BsRelease(k);
		}
	}
	// apex-patch (local) 102 (review): the ring commits only when half the wave is inside it, so the wave goes in together
	bool bcGo = false;
	if (raidOn && (bcR > clR)) {
		int bcIn = 0, bcAll = 0;
		for (int bcS = 0; bcS < 3; ++bcS) {   // v0.5.28: StrikeDef 0-2 are the bombers
			CCircuitDef@ bcSd = StrikeDef(bcS);
			if (bcSd is null)
				continue;
			array<CCircuitUnit@>@ bcUs = Commanded(bcSd, Builder::gHomePos, 0.f);
			if (bcUs is null)
				continue;
			for (uint bcK = 0; bcK < bcUs.length(); ++bcK) {
				if ((bcUs[bcK] is null) || !InWave(bcUs[bcK].id) || NukeVolleyHeld(int(bcUs[bcK].id)))   // 185: a volley Liche flies its own way
					continue;
				++bcAll;
				if (bcUs[bcK].GetPos(ai.frame).distance2D(gStrikeAt) <= bcR)
					++bcIn;
			}
		}
		bcGo = (bcAll > 0) && (bcIn * 2 >= bcAll);
	}
	// New holds: wave bombers that reached the cell; bombers at home while a base is invaded. The bomber slots
	// only (v0.5.28: StrikeDef 0-2; 3 and 4 are fighters), and only planes the model commands.
	for (int s = 0; s < 3; ++s) {
		CCircuitDef@ sd = StrikeDef(s);
		if (sd is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(sd, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			CCircuitUnit@ u = us[k];
			if ((u is null) || BsHolds(u) || RfyFlies(int(u.id)))   // apex-patch (local) 187: a flown raid bomber is RfyTick's
				continue;
			const AIFloat3 up = u.GetPos(ai.frame);
			// apex-patch (local) 110: a big invader near it comes before the raid or the muster
			if (sdId.length() > 0) {
				int sdK = -1;
				float sdBest = sdR;
				for (uint sdI = 0; sdI < sdId.length(); ++sdI) {
					const float sdD = up.distance2D(sdPos[sdI]);
					if (sdD <= sdBest) {
						sdBest = sdD;
						sdK = int(sdI);
					}
				}
				if ((sdK >= 0) && BsTake(u, 1, sdId[sdK])) {
					++gSdN;
					if (ai.frame >= gSdLogAt) {
						gSdLogAt = ai.frame + 10 * SECOND;
						AiLog(Factory::T() + "apex: bomb-divert t=" + ai.teamId + " def=" + sd.GetName()
							+ " target=" + Catalog::Def(sdDef[sdK]).GetName() + " cost=" + int(Catalog::gCostM[sdDef[sdK]])
							+ " d=" + int(sdBest) + " base=" + ((sdOwn[sdK] == 1) ? "own" : "ally")
							+ " wave=" + ((gStrike && InWave(u.id)) ? 1 : 0) + " n=" + gSdN);
					}
					continue;
				}
			}
			const bool inWave = gStrike && InWave(u.id);
			if (inWave) {
				if (NukeStaged(int(u.id)))   // apex-patch (local) 185: staged on the line, outside their anti-air: no raid hold yet
					continue;
				// apex-patch (local) 102: from the approach ring (apex_bomb_commit_r), not only inside the area
				const float bcD = up.distance2D(gStrikeAt);
				const bool bcOk = (bcD <= clR) || (bcGo && (bcD <= bcR));
				const int bcProg = gBaProgAt;   // review 102: a hold from the ring is not progress (101's keep-alive)
				if (raidOn && (rId.length() > 0) && bcOk) {
					const int vlPk = BsPickNear(u, rId, rDef, rKey, rPos, siId, siDef, siKey, siPos);   // 99zz, 99zzzz
					if ((vlPk >= 0) && BsTake(u, 0, vlPk) && (bcD > clR)) {   // apex-patch (local) 185: -1 when every candidate is the volley's
						BcNote(bcD);
						gBaProgAt = bcProg;
					}
				} else if (baOn && bcOk) {   // apex-patch (local) 101
					const int baTk = BaPick(u, baBId, baBDef, baBKey, baBPos, baUId, baUDef, baUKey, baUPos);
					if ((baTk >= 0) && BsTake(u, 0, baTk) && (bcD > clR)) {
						BcNote(bcD);
						gBaProgAt = bcProg;
					}
				}
				continue;
			}
			if (!MusterLive() && (gBsInvN > 0) && Builder::gHomeSet && (up.distance2D(Builder::gHomePos) <= baseR))
				BsTake(u, 1, BsPick(dId, dDef));
		}
	}
	if (baOn && BsRaidBusy() && (ai.frame >= gBaLogAt)) {   // apex-patch (local) 101
		gBaLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: bomb-area t=" + ai.teamId + " held=" + gBsUnit.length() + " eco=" + rId.length()
			+ " bld=" + baBId.length() + " units=" + baUId.length() + " picksArea=" + gBaPicks
			+ " left=" + gWaveBombers + "/" + gWaveLaunched);
	}
	if ((ai.frame >= gBsLogAt) && ((gBsUnit.length() > 0) || (gBsInvN > 0))) {
		gBsLogAt = ai.frame + 60 * SECOND;
		int nRaid = 0;
		for (uint i = 0; i < gBsMode.length(); ++i)
			if ((gBsMode[i] == 0) || (gBsMode[i] == 2) || (gBsMode[i] == 3))   // apex-patch (local) 185: the volley's holds are raid holds; 187: so are the flown raid's
				++nRaid;
		AiLog(Factory::T() + "apex: bomb-stick t=" + ai.teamId
			+ " mode=" + ((gBsInvN > 0) ? "defend" : "raid")
			+ " held=" + gBsUnit.length() + " raidHeld=" + nRaid + " raidT=" + rId.length()
			+ " invaders=" + gBsInvN + " own=" + gBsInvOwn + " ally=" + gBsInvAlly + " bases=" + bases.length()
			+ " taken=" + gBsTaken + " reaims=" + gBsReaims + " kills=" + gBsKills
			+ " released=" + gBsReleased + " refused=" + gBsRefused + " seeks=" + gBsSeeks);
	}
}

//------------------------------------------------------------------------------
// apex-patch (local) 99m: A POINT BEHIND THE ARMY FRONT, home + frac x (army front - home); false with no army
// front. v0.5.23 patrolled the heavy bomber tier there; v0.5.28 flies heavies as gunships, so only the point
// stays (110's gun-guard uses it).
//------------------------------------------------------------------------------
int gHpPtAt = -1;   // apex-patch (local) 102: the AA-checked patrol point, cached
AIFloat3 gHpPtC;
bool gHpPtOk = false;
float gHpPtF = 0.f, gHpPtT = 0.f, gHpF = 0.f, gHpThr = -1.f;
int gHpPtSince = 0;   // when the cached point last changed (it moves outward only after apex 20 s clean there)
// v0.5.28: heavies fly as gunships on raid or defend squads; any one of ours is the AA probe. Null with none.
CCircuitUnit@ GunProbe()
{
	for (uint i = 0; i < Military::gSquads.length(); ++i) {
		IUnitTask@ t = Military::gSquads[i];
		if ((t is null) || t.IsDead())
			continue;
		array<CCircuitUnit@>@ on = t.GetUnits();
		if (on is null)
			continue;
		for (uint j = 0; j < on.length(); ++j) {
			if ((on[j] !is null) && (on[j].circuitDef !is null) && IsGunshipDef(int(on[j].circuitDef.id)))
				return on[j];
		}
	}
	return null;
}

bool HeavyPatrolPoint(AIFloat3 &out pt)
{
	pt = Builder::gHomePos;
	if (!Builder::gHomeSet)
		return false;
	AIFloat3 hpFront;
	if ((Builder::ArmyFront(hpFront) < 0.f) || !OnMap(hpFront))
		return false;
	const float hpF = ai.GetTunable("apex_heavy_patrol_frac", TUNE_HEAVY_PATROL_FRAC);
	pt.x = Builder::gHomePos.x + hpF * (hpFront.x - Builder::gHomePos.x);
	pt.z = Builder::gHomePos.z + hpF * (hpFront.z - Builder::gHomePos.z);
	gHpF = hpF;
	gHpThr = -1.f;
	// apex-patch (local) 102: OUTSIDE THEIR AA (user 2026-12-11: "large dragon fleets circling just outside the enemy
	// base"). From hpF toward home in 0.1 steps, the first point whose air threat to one of our heavies is at most
	// apex_heavy_patrol_thr, else the least threatened. Cached 5 s; with no heavy alive, the fixed point.
	// ACCEPTED: the threat map knows only the AA we have seen.
	const float hsThr = ai.GetTunable("apex_heavy_patrol_thr", TUNE_HEAVY_PATROL_THR);
	if (hsThr < 0.f)
		return OnMap(pt);
	if (gHpPtOk && (gHpPtAt >= 0) && (ai.frame < gHpPtAt + 5 * SECOND)) {
		pt = gHpPtC;
		gHpF = gHpPtF;
		gHpThr = gHpPtT;
		return OnMap(pt);
	}
	CCircuitUnit@ hsProbe = GunProbe();   // v0.5.28: heavies are gunships
	if (hsProbe is null)
		return OnMap(pt);
	int hsBest = -1;
	float hsBestT = 0.f, hsBestF = hpF, hsPickF = -1.f, hsPickT = 0.f;
	AIFloat3 hsBestP = pt, hsPickP = pt;
	for (int hsI = 0; hsI < 10; ++hsI) {
		const float hsF = hpF - 0.1f * float(hsI);
		if (hsF < 0.099f)
			break;
		AIFloat3 hsP = Builder::gHomePos;
		hsP.x = Builder::gHomePos.x + hsF * (hpFront.x - Builder::gHomePos.x);
		hsP.z = Builder::gHomePos.z + hsF * (hpFront.z - Builder::gHomePos.z);
		if (!OnMap(hsP))
			continue;
		const float hsT = CellAA(hsProbe, hsP, 1400.f);   // review 102: the cell around it, not its centre
		if ((hsBest < 0) || (hsT < hsBestT)) {
			hsBest = hsI;
			hsBestT = hsT;
			hsBestF = hsF;
			hsBestP = hsP;
		}
		if (hsT <= hsThr) {
			hsPickF = hsF;
			hsPickT = hsT;
			hsPickP = hsP;
			break;
		}
	}
	if (hsBest < 0)
		return OnMap(pt);
	// review 102: OUT SLOWLY, IN AT ONCE. A point further out than the current one is taken only after the current one
	// has stood clean for 20 s: AA that drops off the threat map unseen does not pull the patrol in and out.
	const float hsNewF = (hsPickF >= 0.f) ? hsPickF : hsBestF;
	if (gHpPtOk && (hsNewF > gHpPtF + 0.01f) && (ai.frame - gHpPtSince < 20 * SECOND)) {
		const float hsOldT = CellAA(hsProbe, gHpPtC, 1400.f);
		if (hsOldT <= hsThr) {
			pt = gHpPtC;
			gHpF = gHpPtF;
			gHpThr = hsOldT;
			gHpPtT = hsOldT;
			gHpPtAt = ai.frame;
			return OnMap(pt);
		}
	}
	if (!gHpPtOk || (hsNewF < gHpPtF - 0.01f) || (hsNewF > gHpPtF + 0.01f))
		gHpPtSince = ai.frame;
	if (hsPickF >= 0.f) {
		pt = hsPickP;
		gHpF = hsPickF;
		gHpThr = hsPickT;
	} else {
		pt = hsBestP;
		gHpF = hsBestF;
		gHpThr = hsBestT;
	}
	gHpPtAt = ai.frame;
	gHpPtC = pt;
	gHpPtF = gHpF;
	gHpPtT = gHpThr;
	gHpPtOk = true;
	return OnMap(pt);
}

}  // namespace Air
