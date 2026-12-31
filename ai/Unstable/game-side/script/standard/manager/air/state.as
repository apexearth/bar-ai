namespace Air {

// One owner per unit: an aircraft in a player task (the army model holds it, or a player ordered it) is not ours to
// command, so every air roster, count and order is taken over the rest. Nothing held: the engine's own list.
bool Held(CCircuitUnit@ u)
{
	if (u is null)
		return false;
	IUnitTask@ t = u.task;
	return (t !is null) && (t.GetType() == Task::Type::PLAYER);
}

array<CCircuitUnit@>@ DropHeld(array<CCircuitUnit@>@ us)
{
	if (us is null)
		return us;
	uint keep = 0;
	for (uint i = 0; i < us.length(); ++i) {
		if (Held(us[i]))
			continue;
		if (keep != i)
			@us[keep] = us[i];
		++keep;
	}
	if (keep != us.length())
		us.resize(keep);
	return us;
}

// The whole-map list (r = 0) is kept a frame per def; every own count change moves gOwnStamp, so a dead unit never
// stays in it. Callers only read it.
array<int> gCmdFrame, gCmdStamp, gCmdHeld;
array<array<CCircuitUnit@>@> gCmdList;
array<CCircuitUnit@>@ Commanded(CCircuitDef@ d, const AIFloat3 &in pos, float r)
{
	if ((d is null) || (r > 0.f))
		return DropHeld(ai.GetOwnUnitsOfDef(d, pos, r));
	const int id = int(d.id);
	if (uint(id) >= gCmdFrame.length()) {
		const uint n = uint(((Catalog::gDefCount > id) ? Catalog::gDefCount : id) + 1);
		gCmdFrame.resize(n);
		gCmdStamp.resize(n);
		gCmdHeld.resize(n);
		gCmdList.resize(n);
		for (uint i = 0; i < n; ++i)
			gCmdFrame[i] = -1;
	}
	if ((gCmdFrame[id] == ai.frame) && (gCmdStamp[id] == Market::gOwnStamp))
		return gCmdList[id];
	array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(d, pos, 0.f);
	const int all = (us is null) ? 0 : int(us.length());
	@us = DropHeld(us);
	gCmdHeld[id] = all - ((us is null) ? 0 : int(us.length()));
	@gCmdList[id] = us;
	gCmdFrame[id] = ai.frame;
	gCmdStamp[id] = Market::gOwnStamp;
	return us;
}

// Finished units of d the model holds now.
int HeldOf(CCircuitDef@ d)
{
	if (d is null)
		return 0;
	Commanded(d, Builder::gHomePos, 0.f);
	return gCmdHeld[int(d.id)];
}

// What we command of d: the count less the model's.
int CmdHave(CCircuitDef@ d)
{
	const int n = Have(d) - HeldOf(d);
	return (n < 0) ? 0 : n;
}


//------------------------------------------------------------------------------
// Surprise air eco-assassination: one player per ally team quietly builds a T2
// air force, holds it at home while it grows, then throws all of it at the
// enemy economy and never brings it back. The value is in hitting before the
// enemy's anti-air exists -- see AIR_AA_CEILING.
//------------------------------------------------------------------------------

// Mid-game only: before this the whole team is pooling metal behind the tech
// lead, and an air plant competes with it. Kept short of the T1->T2 transition
// itself, since that transition IS the pooling window this AI's team strategy
// is built on. THE AIR RAID OPENS ON AN ECONOMY, NOT A CLOCK. apexearth
// 2026-09-01: "bombers are for late game... when we have 200m/s or more... not
// really an early game thing... we don't want to make air too early, it makes
// us weak on ground." Measured over 122 games against BARb hard: corshad
// (Whirlwind) was 21.9% of ALL our combat metal against BARb's 4.8% -- a fifth
// of the army in bombers -- while our anti-air ran 1.4% against their 3.2% and
// our kill/loss ratio was 0.48 to their 0.93. We fielded the air force AND
// skipped the answer to theirs. AIR_FROM was 11 game-minutes, a timer, which
// is the one thing this AI is not allowed to gate progression on -- "late
// game" here always means economy size. The bomber's own price is the
// replacement; the frame constant is kept only as the floor below which
// nothing has an economy worth reading.
const int   AIR_FROM       = 4 * MINUTE;

// The candidate's OWN metal income, out of reach of the 4v4 benchmark and
// comfortable at hosted-game income. Kept low deliberately: waiting for a
// bigger income is waiting for the enemy to build the anti-air that cancels
// the strategy's whole premise of surprise.
const float AIR_MIN_INCOME = 40.f;

// Enemy anti-air already on the field, in metal, above which we do not start.
// GetEnemyCost sums what we have SEEN, so it is a floor on their AA rather than a
// measurement of it -- which biases this gate towards committing.
const float AIR_AA_CEILING = 2500.f;

// 12 basic bombers is ~1,800 metal, a real strike on economy, with 8 fighters
// as escort rather than a matching wing.
const int   AIR_BOMBERS    = 12;
const int   AIR_FIGHTERS   = 8;

// Scale the strike size with our own economy: AIR_BOMBERS/AIR_FIGHTERS above
// are the floor; a stronger economy affords, and profits more from, a bigger
// strike. There is no ceiling: income bounds the strike on one side and their
// AA sizes it on the other (see ScaledBombers).
const float AIR_SCALE_INCOME = 30.f;   // extra metal/s per extra bomber above the floor

// THE STRIKE TARGET: enemy ECONOMY, ranked by value over the AA covering it
// (apexearth 2026-09-11: "build up bombers, and then eventually attack enemy
// eco in a large mass"). The map is swept in cells of apex_air_cluster_r, a
// few cells per update; a cell's prize is the metal of the structures in it
// and its cover the air-threat map read for one of our own bombers. The best
// cell of the last complete sweep is the target, and its prize is what the
// wing is worth. Not GetEnemyCostAt, which is a unit COUNT (docs/traps.md S28).
array<AIFloat3> gStrikeCells;
uint gStrikeCellI = 0;
bool gStrikeCurHas = false;
float gStrikeCurScore = 0.f, gStrikeCurPrize = 0.f, gStrikeCurAA = 0.f;
AIFloat3 gStrikeCurAt;
bool gStrikeHas = false;
bool gFrontCurHas = false, gStrikeFront = false;
float gFrontCurScore = 0.f, gFrontCurPrize = 0.f, gFrontCurAA = 0.f;
AIFloat3 gFrontCurAt;
float gStrikePrize = 0.f, gStrikeAA = 0.f;
AIFloat3 gStrikeAt;
int gStrikeSweeps = 0;
// The atomic bomber's cell from the same sweep: prize times ONE plane's chance
// over it, so a base under one flak outranks an empty cell of two mexes.
bool gAtomCellCurHas = false, gAtomCellHas = false;
float gAtomCellCurScore = 0.f, gAtomCellCurPrize = 0.f;
float gAtomCellPrize = 0.f;
AIFloat3 gAtomCellCurAt, gAtomCellAt;

CCircuitUnit@ AnyBomber()
{
	for (int i = 0; i < StrikeN(); ++i) {
		if (!StrikeBomb(i))
			continue;
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if ((us is null) || (us.length() == 0))
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if (us[k] !is null)
				return us[k];
		}
	}
	return null;
}

void StrikeScanStep()
{
	if (!Builder::gHomeSet)
		return;
	const float r = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	if (r <= 1.f)
		return;
	if (gStrikeCells.length() == 0) {
		const float w = float(AiTerrainWidth());
		const float h = float(AiTerrainHeight());
		for (float z = r * 0.5f; z < h; z += r) {
			for (float x = r * 0.5f; x < w; x += r)
				gStrikeCells.insertLast(AIFloat3(x, 0.f, z));
		}
		if (gStrikeCells.length() == 0)
			return;
	}
	CCircuitUnit@ probe = AnyBomber();
	const AIFloat3 foeAt = Front::FoeAnchor();
	const bool foeKnown = OnMap(foeAt) && !((foeAt.x == 0.f) && (foeAt.z == 0.f));
	const float foeFwd = foeKnown ? Military::ForwardFraction(foeAt) : -1.f;
	for (int step = 0; step < 4; ++step) {
		const AIFloat3 sp = gStrikeCells[gStrikeCellI];
		const float prize = aiEnemyMgr.GetEnemyStructCostAt(sp, r);
		if (prize > 1.f) {
			const float aa = CellAA(probe, sp, r);
			const float score = prize / (1.f + aa);
			if (!gStrikeCurHas || (score > gStrikeCurScore)) {
				gStrikeCurHas = true;
				gStrikeCurScore = score;
				gStrikeCurPrize = prize;
				gStrikeCurAA = aa;
				gStrikeCurAt = sp;
			}
			// Their front: no deeper than their army stands.
			if (foeKnown && (Military::ForwardFraction(sp) <= foeFwd)
				&& (!gFrontCurHas || (score > gFrontCurScore)))
			{
				gFrontCurHas = true;
				gFrontCurScore = score;
				gFrontCurPrize = prize;
				gFrontCurAA = aa;
				gFrontCurAt = sp;
			}
			if (gBomberN !is null) {
				const float sN = Catalog::gHealth[int(gBomberN.id)]
						* ai.GetTunable("apex_air_aa_soak", TUNE_AIR_AA_SOAK);
				const float scoreN = (sN > 0.f) ? prize * sN / (sN + aa) : 0.f;
				if (!gAtomCellCurHas || (scoreN > gAtomCellCurScore)) {
					gAtomCellCurHas = true;
					gAtomCellCurScore = scoreN;
					gAtomCellCurPrize = prize;
					gAtomCellCurAt = sp;
				}
			}
		}
		if (++gStrikeCellI >= gStrikeCells.length()) {
			gStrikeCellI = 0;
			gStrikeHas = gStrikeCurHas;
			gStrikePrize = gStrikeCurPrize;
			gStrikeAA = gStrikeCurAA;
			gStrikeAt = gStrikeCurAt;
			// NO GOOD RUN, THEN THEIR FRONT (apexearth 2026-09-29: past a
			// hundred of their fighters the back lines are out of reach, the
			// front is not) -- only when the front is worth more than what gets
			// through to the economy (2026-09-30: "be a bit more brave"). Priced
			// on the wing that will fly, not the planes at home.
			const bool wasFront = gStrikeFront;
			const int flyN = (HomeBombers() > CommitBombers()) ? HomeBombers() : CommitBombers();
			gStrikeFront = gFrontCurHas && (gFrontCurAt.distance2D(gStrikeCurAt) > 1.f)
					&& (gStrikeCurPrize * Throughput(flyN) < gFrontCurPrize);
			if (gStrikeFront) {
				gStrikePrize = gFrontCurPrize;
				gStrikeAA = gFrontCurAA;
				gStrikeAt = gFrontCurAt;
			}
			if (gStrikeFront != wasFront)
				AiLog(Factory::T() + "apex: air target " + (gStrikeFront ? "front" : "deep")
					+ " at=" + int(gStrikeAt.x) + "," + int(gStrikeAt.z)
					+ " prize=" + int(gStrikePrize)
					+ " through=" + formatFloat(Throughput(flyN), "", 0, 2) + " fly=" + flyN
					+ " deep=" + int(gStrikeCurPrize) + " front=" + int(gFrontCurPrize));
			gFrontCurHas = false;
			gFrontCurScore = 0.f;
			gStrikeCurHas = false;
			gStrikeCurScore = 0.f;
			gAtomCellHas = gAtomCellCurHas;
			gAtomCellPrize = gAtomCellCurPrize;
			gAtomCellAt = gAtomCellCurAt;
			gAtomCellCurHas = false;
			gAtomCellCurScore = 0.f;
			++gStrikeSweeps;
		}
	}
}

// Metal standing in the target cell -- before the first sweep completes, in
// one cell around their structures' cost-weighted centre.
float EcoDensity()
{
	if (gStrikeHas)
		return gStrikePrize;
	const AIFloat3 at = aiEnemyMgr.GetEnemyStructPos();
	if (!OnMap(at))
		return 0.f;
	return aiEnemyMgr.GetEnemyStructCostAt(at,
			ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R));
}

// DURABILITY IS WHAT SHRUGS OFF AA, not headcount. An Archaic Dragon carries
// 16,700 hp against a Hailstorm's 1,520 and a Thunder's 670, so twenty heavies
// are a wall of health no light wing of any size matches (apexearth: "those
// things can far more easily shrug off AA... send 20 of them in and the enemy
// will definitely have a hard time"). Soak is therefore wing HEALTH, and the
// def we price is the toughest bomber we can actually field.
float BomberHP()
{
	float hp = 0.f;
	if ((hp <= 0.f) && (gBomber !is null))
		hp = Catalog::gHealth[int(gBomber.id)];
	if ((hp <= 0.f) && (gBomber1 !is null))
		hp = Catalog::gHealth[int(gBomber1.id)];
	return hp;
}

// A STRIKE OVERFLIES ONE BASE. Static AA cannot concentrate the way a field
// army does -- the exact inverse of the defence market's wave ruling -- so
// the whole-map census overstates what one raid must soak by the number of
// bases it is spread across, mirrored from our own team size (TeamExposure's
// symmetric trick; a 1v1 divides by nothing). Sized on the census, want read
// 125 bombers off enemyAA=16,670 while 50 real ones hovered ten minutes at
// home, and STANDING DOWN latched because half of 125 was out of reach.
float StrikeAACost()
{
	float aa = EnemyAACost();
	if (ai.GetTunable("apex_air_aa_split", TUNE_AIR_AA_SPLIT) > 0.f) {
		const float bases = Military::AllyCount();
		if (bases > 1.f)
			aa /= bases;
	}
	return aa;
}

// WHAT FRACTION OF A STRIKE OF n GETS THROUGH. AA is a rate, not a wall: it
// engages one target at a time, so wing health dilutes it and enough bombers
// from enough angles always land some (apexearth: "think 50 or 100 bombers
// coming in from different angles... some will likely get through"). Never
// zero, never a veto -- the old absolute ceiling stood the assassin down
// against 2.5k of AA in a game already won.
float Throughput(int n)
{
	const float aa = StrikeAACost();
	if (aa <= 0.f)
		return 1.f;
	// MEASURED BEATS MODELLED: once a run of this type has been scored, its
	// own survival is the answer -- flak splash, interception and the flight
	// home are all in the number and none of them are in the model.
	const float obs = ObsSurv(DominantBomberDef());
	if (obs >= 0.f)
		return obs;
	const float soak = float(n) * BomberHP()
			* ai.GetTunable("apex_air_aa_soak", TUNE_AIR_AA_SOAK);
	if (soak <= 0.f)
		return 0.f;
	return soak / (soak + aa);
}

int ScaledBombers()
{
	const int extra = int(Eco::MInc() * Market::PlanAirMult()
			/ AIR_SCALE_INCOME);
	const int want = AIR_BOMBERS + extra;
	// AA RAISES THE MASS NEEDED, it does not forbid the raid: enough bombers
	// saturate it. No flat ceiling here -- income bounds the strike on one side
	// and their AA sizes it on the other.
	const float perBomber = BomberHP()
			* ai.GetTunable("apex_air_aa_soak", TUNE_AIR_AA_SOAK);
	const int forAA = (perBomber > 0.01f)
			? int(StrikeAACost() / perBomber) : 0;
	const int capped = want + forAA;
	// A ONE-SHOT basic bomber (Legion's Martyr): each sortie expends the whole
	// wing, so a reusable-bomber count buys one alpha strike and a pile of
	// corpses. Until the reusable advanced bomber exists, want a fraction.
	// apexearth 2026-08-15: "we made too many martyrs... those guys are 1 shot"
	if ((gBomber1 !is null) && (gBomber1.GetName() == "legkam")
		&& (Have(gBomber) == 0))
	{
		const float s = ai.GetTunable("apex_oneshot_bomber_scale", TUNE_ONESHOT_BOMBER_SCALE);
		const int scaled = int(float(capped) * s + 0.99f);
		return (scaled < 1) ? 1 : scaled;
	}
	return capped;
}

int ScaledFighters()
{
	// Same escort ratio as the floor (8 fighters per 12 bombers), scaled
	// with the bomber count rather than income directly.
	return int(float(ScaledBombers()) * float(AIR_FIGHTERS) / float(AIR_BOMBERS));
}

// Enqueue does not dedup and CCircuitDef::count only moves when a unit is
// registered, so back-to-back orders overshoot the target. Same reason
// Factory::RUSH_CON_SPACING exists.
const int   AIR_ORDER_SPACING = 2 * SECOND;

// How many aircraft to queue per order, so the plant never stands idle between
// them. CmdBuild takes one def per call and Spring's CMD_REPEAT is not bound to
// the script; CFactoryManager::DefaultMakeTask picks up queued-but-unassigned
// recruits as the plant frees up, so queue depth substitutes for a repeat flag.
// Overshoot is bounded by the same check that gates a single order: only issued
// while short of ScaledBombers()/ScaledFighters().
const int   AIR_BATCH = 6;

// Massing forever is its own failure. Past this, strike with whatever is built
// provided it is at least half a force.
const int   AIR_DEADLINE   = 4 * MINUTE;

// How far behind on the ground cancels the whole strategy. Above parity by a
// clear margin, so an even fight does not veto it; see the check in Update().
const float GROUND_LOST_RATIO = 1.5f;

// One writer per slot, as with the tech-lead election in factory.as: every
// instance publishes its own income, and only the elector publishes the answer.
const string TV_AIRINC  = "airinc";
const string TV_AIRLEAD = "airlead";
// The team interceptor pool (apexearth 2026-08-18): every player publishes
// enemy AIR value over its own home plus its home coords; players holding
// fighters fly them to the worst-hit ally and re-issue while the raid lasts.
const string TV_AIRRAID = "airraid";
const string TV_HOMEX   = "homex";
const string TV_HOMEZ   = "homez";
const string TV_AIRRAIDX = "airraidx";
const string TV_AIRRAIDZ = "airraidz";
int gNextRaidPub = 0;
int gNextInterceptCmd = 0;
int gNextAimLog = 0;
int gNextJoinLog = 0;
int gInterceptTarget = -1;
array<Id>@ gMatesCache = null;

// The aircraft one strike owns: filled at Release, pruned as they die, empty
// while nothing is out. Anything not in it is held at home, whatever gStrike
// says -- see wave.as.
array<Id> gWave;
array<Id> gRunWave;      // the bombers of the run being SCORED, for SettleStrike
// The base is being invaded: every aircraft flies, wave or not. NOT a strike --
// routing it through gStrike released a single bomber as a "wave", ReArm called
// that wave spent on the same tick, and the pair flapped every update.
bool gDefendHome   = false;
int  gWaveBombers  = 0;
int  gWaveFighters = 0;

int  gAirLead      = -1;
int  gLeadCheckedAt = -1000;
int  gCommitFrame  = -1;
// The wing size promised when the strike was committed to (and again when a
// run ends), frozen so the go-anyway bar has a fixed number to be half of.
// ScaledBombers tracks income and their growing AA, so a release gate that
// compares against the LIVE want chases a treadmill and the wing never flies.
int  gCommitBombers = 0;
int CommitBombers() { return gCommitBombers; }
// HIS CADENCE (2026-08-29): an air attack every 5 to 10 minutes. Fixed at the
// middle since 2026-10-12 (his call: nothing random from game to game); the
// held wing goes at this age whatever its price says (NaDecide).
const int AIR_CADENCE = 450 * SECOND;
int  gDeadlineFrames = AIR_DEADLINE;

void RollDeadline()
{
	gDeadlineFrames = AIR_CADENCE;
}

// The bomber count past which a wave goes anyway: half the force committed
// to, decaying by half again each further deadline period past the first,
// never under the floor wing. Frozen at commit (see gCommitBombers) so a
// want that grows with income and their AA cannot outrun the wave forever.
float DeadlineBombBar()
{
	float bar = 0.5f * float(gCommitBombers);
	if (gCommitFrame >= 0) {
		const int past = ai.frame - (gCommitFrame + gDeadlineFrames);
		if (past > 0)
			bar /= 1.f + float(past) / float(gDeadlineFrames);
	}
	if (bar < float(AIR_BOMBERS))
		bar = float(AIR_BOMBERS);
	return bar;
}
bool gStrike       = false;
int  gNextAirOrder = 0;
int  gNextProbe    = 0;
int  gNextLog      = 0;
int  gNextElectLog = 0;
bool gAnnounced    = false;

bool gDefsResolved = false;
CCircuitDef@ gPlant1  = null;   // T1 air plant
CCircuitDef@ gPlant2  = null;   // T2 air plant
CCircuitDef@ gCon1    = null;   // T1 air constructor
CCircuitDef@ gCon2    = null;   // T2 air constructor

//------------------------------------------------------------------------------
// STRIKE OUTCOME LEDGER. apexearth: "if you were able to gauge the success of a
// bombing run then that tells you if hailstorms are viable... sometimes you
// don't know until you try." Survival and delivered damage are MEASURED per
// bomber type and fed back, so the choice between a cheap probe and a heavy
// wing stops being a modelling guess. The model below is only the prior, and
// the prior deliberately favours the cheap fast bomber -- trying a Hailstorm
// run first is correct, and a failed one is what buys Dragons.
//------------------------------------------------------------------------------
array<float> gObsSurv;   // per def: measured survival fraction, <0 unmeasured
array<float> gObsDmg;    // per def: measured metal destroyed per bomber sent
array<float> gObsLost;   // per def: measured planes lost per run, <0 unmeasured
array<int> gObsAt;       // ...and the frame of the last run scored
// A LESSON FADES. A type priced below its cost flies no more runs, so nothing ever corrected its record: four seats
// lost 1 to 36 bombers each by minute 27 and no seat bought another (hosted 8v8). Gone after the ghost horizon.
float ObsFresh(int d)
{
	if ((d < 0) || (d >= int(gObsAt.length())) || (gObsAt[d] < 0))
		return 0.f;
	const float H = ai.GetTunable("apex_ghost_stale_min", TUNE_GHOST_STALE_MIN) * float(MINUTE);
	const float f = (H > 1.f) ? (1.f - float(ai.frame - gObsAt[d]) / H) : 1.f;
	return (f > 0.f) ? f : 0.f;
}
int   gRunDef      = -1;
int   gRunSent     = 0;
int   gRunPlan     = 0;  // the wing the model sized for this type at launch (0 = none)
float gRunKilled = 0.f;  // enemy structure metal that died in the target cell, by us
AIFloat3 gRunAt;         // the cell the run was sent at
int   gRunSettleAt = 0;
int   gWaveLaunched = 0; // bombers the current wave left with
bool  gWaveArrived = false;  // a bomber of the wave has reached the cell it was sent at

// Fed from AiEnemyDestroyed: what the run is scored on. The cell's standing
// value before and after read 0 for three runs that the death log showed
// killing 3.6k -- they rebuild, and the registry lags -- so the deaths are
// counted as they happen. Not gated on byUs: a bomb whose plane is already
// dead when it lands reports no attacker, which is most of a wave's kills
// (docs/traps.md S30); the cell and the run's window are the attribution.
void NoteEnemyDeath(CCircuitDef@ edef, const AIFloat3& in pos, bool byUs)
{
	GunRunNoteDeath(edef, pos);
	if ((gRunDef < 0) || (edef is null) || edef.IsMobile())
		return;
	if (!OnMap(pos) || !OnMap(gRunAt))
		return;
	if (pos.distance2D(gRunAt)
			<= ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R))
		gRunKilled += edef.costM;
}

void ObsInit()
{
	if (gObsSurv.length() == 0) {
		gObsSurv.resize(Catalog::gDefCount + 1);
		gObsDmg.resize(Catalog::gDefCount + 1);
		gObsLost.resize(Catalog::gDefCount + 1);
		gObsAt.resize(Catalog::gDefCount + 1);
		for (uint i = 0; i < gObsSurv.length(); ++i) {
			gObsSurv[i] = -1.f;
			gObsDmg[i] = -1.f;
			gObsLost[i] = -1.f;
			gObsAt[i] = -1;
		}
	}
}

// The type that actually flew, so the outcome is attributed to it.
bool IsBomberDef(int d)
{
	if ((gBomber  !is null) && (int(gBomber.id)  == d)) return true;
	if ((gBomber1 !is null) && (int(gBomber1.id) == d)) return true;
	if ((gBomberN !is null) && (int(gBomberN.id) == d)) return true;
	for (uint i = 0; i < gBombX.length(); ++i) {
		if (int(gBombX[i].id) == d)
			return true;
	}
	return false;
}

// The bomber the plant would build next: the advanced one where it exists.
int BuyableBomberDef()
{
	if (gBombX.length() > 0) {
		// units remade by the game: the one our plants can make that brings the most bombs through per metal
		int best = -1;
		float bestV = 0.f;
		for (int i = 0; i < StrikeN(); ++i) {
			CCircuitDef@ b = StrikeShared(i) ? StrikeDef(i) : null;
			if ((b is null) || !b.IsAbleToFly() || !b.IsAvailable(ai.frame) || !Market::CanBuildEver(int(b.id)))
				continue;
			const int d = int(b.id);
			const float v = Catalog::gVolSurf[d] * Catalog::gHealth[d] / (Catalog::gCostM[d] * Catalog::gCostM[d] + 1.f);
			if (v > bestV) {
				bestV = v;
				best = d;
			}
		}
		if (best >= 0)
			return best;
	}
	if ((gBomber !is null) && gBomber.IsAvailable(ai.frame))
		return int(gBomber.id);
	if (gBomber1 !is null)
		return int(gBomber1.id);
	return -1;
}

// WHAT THE NEXT BOMBER ADDS to the strike, in metal. Measured per bomber once
// a run of this type has been scored; before that, the target cell's prize
// times the share of the wing the model says gets through, differenced at
// the wing that stands. This is also where "eventually" comes from: the wing
// grows while the next plane raises what the strike destroys by more than
// the plane costs, and goes when it no longer does -- no clock. With no AA
// seen the model cannot rank, and the standing floor wing applies.
float MarginalGain(int d, int n)
{
	if (d < 0)
		return 0.f;
	const float oneWay = OneWayGain(d, n);
	if (oneWay >= 0.f)
		return oneWay;
	ObsInit();
	const float fresh = ((d < int(gObsDmg.length())) && (gObsDmg[d] >= 0.f)) ? ObsFresh(d) : 0.f;
	// Sized against everything they own, not one cell: a mass that survives
	// the AA works through their base cell by cell, and one cell's 16k
	// priced a six-plane wing (measured) -- not the mass he asked for. The
	// prior is optimistic on purpose; the scored run replaces it.
	// THEIR BASE IS AT LEAST OUR OWN, MIRRORED: the census only holds what
	// is in sight, so it read 36k against a mirror of 690k and the wing lost
	// every draw to fighters (apexearth: "I want to see us making bombers
	// and doing bombing raids... Our bombing logic is boring"). The same
	// floor the nuke director prices its mirrored target on.
	float prize = aiEnemyMgr.GetEnemyStructCost();
	const float mirror = MirrorPrize();
	if (mirror > prize)
		prize = mirror;
	const float model = WingGain(d, n, prize);
	return (fresh > 0.f) ? (fresh * gObsDmg[d] + (1.f - fresh) * model) : model;
}

// THE NEXT BOMBER IS BOUGHT FOR THE WING IT COMPLETES: the best mean gain a plane, from the planes held to any larger
// wing. Their anti-air fires for the seconds we are over it, so it takes a number of planes, not a share: below that
// number a wing brings back nothing, and every plane past it drops its whole load.
float WingGain(int d, int n, float prize)
{
	float tin = 0.f, tout = 0.f;
	if ((prize <= 0.f) || !NaToll(d, tin, tout))
		return PrizeGain(d, n, prize);
	const float base = WingTakes(d, n, prize, tin, tout);
	float best = WingTakes(d, n + 1, prize, tin, tout) - base;
	int top = ScaledBombers();
	const int past = n + int(2.f * (tin + tout)) + 1;
	top = (top > past) ? top : past;
	for (int k = 1; k <= 8; ++k) {
		const int N = n + ((top - n) * k + 7) / 8;
		const float g = (WingTakes(d, N, prize, tin, tout) - base) / float(N - n);
		if (g > best)
			best = g;
	}
	if (ai.frame >= gWingLogAt) {
		gWingLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: wing-toll def=" + Catalog::Def(d).GetName() + " held=" + n + " in=" + formatFloat(tin, "", 0, 1)
			+ " out=" + formatFloat(tout, "", 0, 1) + " top=" + top + " perPlane=" + int(best) + " cost=" + int(Catalog::gCostM[d]));
	}
	return best;
}
int gWingLogAt = 0;

// What a wing of N destroys over the runs it lives through, in metal.
float WingTakes(int d, int N, float prize, float tin, float tout)
{
	const float vol = (Catalog::gVolSurf[d] > 0.f) ? Catalog::gVolSurf[d] : Catalog::gVolAlpha[d];
	float runs = 1.f;
	AIFloat3 foe = Front::FoeAnchor();
	if (!OnMap(foe))
		foe = aiEnemyMgr.GetEnemyPos();
	if (Builder::gHomeSet && OnMap(foe) && (Catalog::gSpeed[d] > 1.f)) {
		const float sortie = 2.f * Builder::gHomePos.distance2D(foe) / Catalog::gSpeed[d];
		runs = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H) / ((sortie > 1.f) ? sortie : 1.f);
	}
	const float first = float(N) - tin;
	if (first <= 0.f)
		return 0.f;
	const float lose = tin + tout;
	if (lose > 0.f) {
		const float lives = first / lose + 1.f;
		runs = (lives < runs) ? lives : runs;
	}
	runs = (runs < 1.f) ? 1.f : runs;
	const float drops = runs * first - 0.5f * lose * runs * (runs - 1.f);
	const float g = drops * vol * StructMetalPerHp();
	return (g < prize) ? g : prize;
}

// A plane that destroys itself to attack is spent on every sortie, so each one lost is a sample: metal destroyed per
// plane lost from the yield record (gross, on targets we could see), against the model's prior by the largest share
// of a planned wing spent so far. Below 0: not such a plane, or none lost yet. The run cells are logged beside it
// only: they count every structure death in the cell, whoever killed it.
array<float> gOneCellM;
array<float> gOneCellSent;
array<float> gOneW;
array<int> gOneLogAt = {-1, -1};
float OneWayGain(int d, int n)
{
	if ((d < 0) || (d >= int(Catalog::gKamikaze.length())) || !Catalog::gKamikaze[d] || !Catalog::gFlyer[d])
		return -1.f;
	float prize = aiEnemyMgr.GetEnemyStructCost();
	const float mirror = MirrorPrize();
	if (mirror > prize)
		prize = mirror;
	return OneWayBlend(d, PrizeGain(d, n, prize), 0);
}

// The same blend for a gross prior per plane the caller names.
float OneWayBlend(int d, float prior, int who)
{
	if ((d < 0) || (d >= int(Catalog::gKamikaze.length())) || !Catalog::gKamikaze[d] || !Catalog::gFlyer[d])
		return -1.f;
	if ((d >= int(gLifeDead.length())) || (gLifeDead[d] <= 0))
		return -1.f;
	const float dead = float(gLifeDead[d]);
	const float per = ai.YieldDealt(Catalog::Def(d), true) / dead;
	const float cell = ((d < int(gOneCellSent.length())) && (gOneCellSent[d] > 0.f))
			? gOneCellM[d] / gOneCellSent[d] : -1.f;
	// The prior is a whole base per plane while no AA is seen, so a share of it kept by halving outlives any game
	// (133,711 then 7,029 a Martyr over 63 lost). It is gone once one planned wing has been spent, and a plan that
	// grows afterwards does not bring it back.
	const int plan = ScaledBombers();
	float w = (plan > 0) ? dead / float(plan) : 1.f;
	if (w > 1.f)
		w = 1.f;
	if (int(gOneW.length()) <= d)
		gOneW.resize(Catalog::gKamikaze.length());
	if (w < gOneW[d])
		w = gOneW[d];
	gOneW[d] = w;
	const float g = (1.f - w) * prior + w * per;
	who = (who == 1) ? 1 : 0;
	if (ai.frame >= gOneLogAt[who] + 60 * SECOND) {
		gOneLogAt[who] = ai.frame;
		AiLog(Factory::T() + "apex: air one-way " + ((who == 1) ? "cell" : "wing") + " def=" + Catalog::Def(d).GetName()
			+ " dead=" + gLifeDead[d] + " yield/plane=" + formatFloat(per, "", 0, 1)
			+ " cell/plane=" + formatFloat(cell, "", 0, 1) + " prior=" + formatFloat(prior, "", 0, 0)
			+ " plan=" + plan + " w=" + formatFloat(w, "", 0, 2) + " gain=" + formatFloat(g, "", 0, 1)
			+ " cost=" + formatFloat(Catalog::gCostM[d], "", 0, 0));
	}
	return g;
}

// The model half of MarginalGain, for a prize the caller names. n is the held wing in BomberMass units, soaked at
// the owned wing's own health per unit, and the candidate adds its own (issue #10: n Dragons read for n T2s priced the
// Dragon at almost nothing); sameType: n counts planes of d itself.
// WHAT ONE PLANE'S BOMBS CAN DESTROY: a volley a sortie, at the metal a point of health of the game's buildings costs,
// for the sorties it lives through or can fly in the payback window. Without it a wing past their anti-air was worth
// everything they own: 2,000-13,000 metal a 150-metal bomber after waves that never came home, 261 bombers and 170
// fighters lost by our eight seats in one game (Supreme Isthmus 8v8, 12-28)
float gStructMph = 0.f;
float StructMetalPerHp()
{
	if (gStructMph > 0.f)
		return gStructMph;
	float m = 0.f, h = 0.f;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (!Catalog::ValidId(i) || !Catalog::gAvailable[i] || Catalog::gMobile[i] || (Catalog::gCostM[i] <= 0.f)
			|| (Catalog::gHealth[i] <= 0.f))
			continue;
		m += Catalog::gCostM[i];
		h += Catalog::gHealth[i];
	}
	if (h > 0.f)
		gStructMph = m / h;
	return gStructMph;
}

int gBombCapLogAt = 0;
float BombDeliverM(int d, float through)
{
	const float vol = (Catalog::gVolSurf[d] > 0.f) ? Catalog::gVolSurf[d] : Catalog::gVolAlpha[d];
	const float mph = StructMetalPerHp();
	if ((vol <= 0.f) || (mph <= 0.f))
		return -1.f;
	float runs = (through < 0.999f) ? (1.f / (1.f - through)) : 1000.f;
	float sortie = 0.f;
	AIFloat3 foe = Front::FoeAnchor();
	if (!OnMap(foe))
		foe = aiEnemyMgr.GetEnemyPos();
	if (Builder::gHomeSet && OnMap(foe) && (Catalog::gSpeed[d] > 1.f)) {
		sortie = 2.f * Builder::gHomePos.distance2D(foe) / Catalog::gSpeed[d];
		const float H = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
		if ((sortie > 1.f) && (H > 1.f) && (H / sortie < runs))
			runs = H / sortie;
	}
	if (ai.frame >= gBombCapLogAt) {
		gBombCapLogAt = ai.frame + 120 * SECOND;
		AiLog(Factory::T() + "apex: bomb-deliver def=" + Catalog::Def(d).GetName() + " volley=" + int(vol)
			+ " mPerHp=" + formatFloat(mph, "", 0, 3) + " through=" + formatFloat(through, "", 0, 2)
			+ " sortieS=" + int(sortie) + " runs=" + formatFloat(runs, "", 0, 1) + " m=" + int(vol * mph * runs));
	}
	return vol * mph * runs;
}

float PrizeGain(int d, int n, float prize, bool sameType = false)
{
	if ((d < 0) || (prize <= 0.f))
		return 0.f;
	const float aa = StrikeAACost();
	const float soak = ai.GetTunable("apex_air_aa_soak", TUNE_AIR_AA_SOAK);
	const float s = Catalog::gHealth[d] * soak;
	if ((aa <= 0.f) || (s <= 0.f)) {
		if (n >= ScaledBombers())
			return 0.f;
		const float c0 = BombDeliverM(d, 1.f);
		return ((c0 >= 0.f) && (c0 < prize)) ? c0 : prize;
	}
	float sRef = s;
	if (!sameType) {
		float r = BomberHpPerUnit() * soak;
		if ((r <= 0.f) && (gBomber !is null))
			r = Catalog::gHealth[int(gBomber.id)] * soak;
		if (r > 0.f)
			sRef = r;
	}
	const float held = float(n) * sRef;
	const float now = held / (held + aa);
	const float next = (held + s) / (held + s + aa);
	const float g = prize * (next - now);
	const float c = BombDeliverM(d, next);
	return ((c >= 0.f) && (c < g)) ? c : g;
}

bool MarginalWorth(int d, int n)
{
	if (d < 0)
		return false;
	return MarginalGain(d, n)
			>= Catalog::gCostM[d] * ai.GetTunable("apex_air_payoff", TUNE_AIR_PAYOFF);
}

// Is the wing still worth growing? Asked of the plane we would buy next.
bool WingGrowing()
{
	const int d = BuyableBomberDef();
	return (d >= 0) && (HeldBombers() < ScaledBombers()) && MarginalWorth(d, HeldBombers());
}

// What one more bomber of THIS type returns, per second, to the wing -- the
// value the production draw prices it on. Zero unless we are the elected air
// player, the economy carries air, and the next plane still pays.
float StrikeGainFor(int d, float fillSec, float armyGap)
{
	const float old = StrikeGainWing(d, fillSec);
	const float tgt = IsAtomicDef(d) ? 0.f : NaTargetGain(d, fillSec, armyGap);
	const float g = (tgt > old) ? tgt : old;
	const float team = TairGainFor(d, fillSec);
	return (team > g) ? team : g;
}

float StrikeGainWing(int d, float fillSec)
{
	// ANY PLAYER BUYS (his ruling 2026-09-29: there is not always a lead);
	// ShareWing pools what they hold on one ally, who flies them.
	if (!IsBomberDef(d))
		return 0.f;
	if (!WingBuys())
		return 0.f;
	if (IsAtomicDef(d))
		return IsAirLead() ? AtomicGainFor(fillSec) : 0.f;
	// Priced against the force AT HOME, so a wave already out neither counts
	// towards the next one nor stops it being built -- and against the POOLED
	// wing, or a donor that gave its planes away reads an empty wing forever.
	int held = HeldBombers();
	const int pool = int(TeamWingHeld());
	if (pool > held)
		held = pool;
	// RICH SEATS BUY AIR WHILE IT PAYS (apex_air_rich; his 10-23: "when you're rich, make more T2 air labs, make
	// more air"). ScaledBombers is a count -- a seat at 1,300 m/s read `full 120(pool120)/59` and priced the next
	// bomber at 0, so neither bombers nor a second advanced plant were ever worth anything. Past the count the
	// next bomber is still bought while its measured (or modelled) gain beats its cost; the count keeps its other
	// jobs (when a held wing is massed, the commit size).
	if ((ScaledBombers() <= 0) || ((held >= ScaledBombers()) && !AirRichOn()))
		return 0.f;
	if (!MarginalWorth(d, held))
		return 0.f;
	return MarginalGain(d, held) / ((fillSec > 1.f) ? fillSec : 180.f);
}

bool AirRichOn()
{
	return ai.GetTunable("apex_air_rich", TUNE_AIR_RICH) > 0.f;
}

// Which of StrikeGainFor's gates zeroed it -- the prodrank line's wing0 reason.
string StrikeWhy(int d)
{
	if (!WingBuys())
		return (ai.frame < AIR_FROM) ? "early" : "eco";
	if (IsAtomicDef(d))
		return IsAirLead() ? "atomic" : "atomic-notlead";
	int held = HeldBombers();
	const int pool = int(TeamWingHeld());
	if (pool > held)
		held = pool;
	if (ScaledBombers() <= 0)
		return "scaled0";
	if ((held >= ScaledBombers()) && !AirRichOn())
		return "full " + held + "(pool" + pool + ")/" + ScaledBombers();
	return "worth " + int(MarginalGain(d, held)) + "<" + int(Catalog::gCostM[d]
			* ai.GetTunable("apex_air_payoff", TUNE_AIR_PAYOFF)) + " obs=" + int(ObsDmg(d));
}

// Every wave waits for its escort (EscortWant), so a missing fighter holds
// every bomber at home: it earns what the wing's last bomber does, over the
// share of the escort still missing.
float EscortFighterGainFor(int d, float fillSec)
{
	if (TairOn())
		return TairEscortGainFor(d, fillSec);
	// Any player whose wing launches here: the lead, or one holding bombers.
	if (!IsFighterDef(d) || !WingBuys() || (!IsAirLead() && (StandingHeldMass() <= 0.f)))
		return 0.f;
	const int want = EscortWant();
	const int have = Fighters() + Brain::PendAnyOf(d);
	const int b = BuyableBomberDef();
	if ((want <= 0) || (have >= want) || (b < 0))
		return 0.f;
	int held = HeldBombers();
	const int pool = int(TeamWingHeld());
	if (pool > held)
		held = pool;
	const int last = ScaledBombers() - 1;
	const float gain = MarginalGain(b, (held < last) ? held : last);
	return gain * float(want - have) / float(want) / ((fillSec > 1.f) ? fillSec : 180.f);
}

// THEIR AIR IS HUNTED (apexearth 2026-09-29: a hundred of their fighters kept
// every bomber off their back lines). While they fly, fighters past the wing's
// escort go to the stock anti-air task, which masses against their air and
// skips any target over flak stronger than itself; one hunter stays a hunter.
array<Id> gHunters;
int gHuntPruneAt = -1;
void HuntPrune()
{
	if ((gHuntPruneAt >= 0) && (ai.frame < gHuntPruneAt + 10 * SECOND))
		return;
	gHuntPruneAt = ai.frame;
	array<Id> alive;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(fd, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && InList(gHunters, us[k].id))
				alive.insertLast(us[k].id);
		}
	}
	gHunters = alive;
}

bool Hunts(CCircuitUnit@ unit)
{
	if (!IsFighterDef(int(unit.circuitDef.id)) || InWave(unit.id) || Covering(unit.id)
		|| (FlightOutIdx(unit.id) >= 0))
		return false;
	// A hunter is SURPLUS over the escort, every time it asks, not for life: with the count fallen a hunter kept
	// hunting while the bombers flew bare (his 11-13 game: air.hunt=14, air.cover=1, 0 of 12 fighters home, a 9-bomber
	// run with 1 fighter).
	if (InList(gHunters, unit.id)) {
		HuntPrune();
		// kept against the same reserve it was admitted on (every-seat air admits over the held bombers' escort)
		const int keep = EveryOn() ? EvEscortWant() : ScaledFighters();
		if (Fighters() - gWaveFighters - int(gHunters.length()) >= keep)
			return true;
		gHunters.removeAt(uint(gHunters.find(unit.id)));
		return false;
	}
	if (EveryOn())
		return EvHuntLaunch(unit);
	if (aiEnemyMgr.GetEnemyCostFresh(RT::AIR) <= 0.f)
		return false;
	HuntPrune();
	if (Fighters() - gWaveFighters - int(gHunters.length()) <= ScaledFighters())
		return false;
	gHunters.insertLast(unit.id);
	if (ai.frame >= gHuntLogAt) {
		gHuntLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: air hunt hunters=" + gHunters.length()
			+ " fighters=" + Fighters() + " escort=" + ScaledFighters()
			+ " foeAir=" + int(aiEnemyMgr.GetEnemyCostFresh(RT::AIR)));
	}
	return true;
}
int gHuntLogAt = 0;

// ...and bought for it: the AA counter's own match on their fresh air, our
// share of the team's answer, as fighters rather than any AA -- the ground
// kind cannot reach the air cover over their back lines.
float HuntFighterGainFor(int d, float fillSec)
{
	if (!IsFighterDef(d))
		return 0.f;
	const float team = Military::TeamArmyCost();
	const float mine = aiMilitaryMgr.armyCost;
	const float share = (team > mine && team > 1.f) ? (mine / team) : 1.f;
	float want = aiEnemyMgr.GetEnemyCostFresh(RT::AIR)
			* ai.GetTunable("apex_aa_match", TUNE_AA_MATCH) * share;
	const float mem = EvFighterMemM(d);
	if (mem > want)
		want = mem;
	float have = FighterMetalHeld();
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd !is null)
			have += float(Brain::PendAnyOf(int(fd.id))) * Catalog::gCostM[int(fd.id)];
	}
	if (want <= have)
		return 0.f;
	return (want - have) / ((fillSec > 1.f) ? fillSec : 180.f);
}

// Would the wing buy a plane at all right now, prize aside: the economy
// carries air, and the ground war is not being lost badly before a wing is
// started (the same gate the commitment waits behind).
bool WingBuys()
{
	if (ai.frame < AIR_FROM)
		return false;
	// (The "losing the ground war" hold-off that stood here is gone: it kept
	// a rich seat from buying a single bomber for the whole game -- seat seed
	// 4, `armpnix:wing0` at 34 min, "holding off -- losing the ground war
	// 60611 vs 103461" -- when a raid on their economy is the answer to a
	// ground war we are losing. apexearth 2026-09-14: "Need more air
	// plants, more air, more everything really.")
	return true;
}

// THE LOOK THE WING IS PRICED ON. MarginalGain reads the enemy structures we
// have SEEN, and nothing else in the air line ever goes to look, so an unseen
// base priced the wing at zero (apexearth: "we absolutely need scouts so we
// know what to hit"). The scout is worth what the look adds to the first
// bomber's gain: a mirror of our own economy against what the census already
// holds, fading to nothing right after a look and growing back over the
// horizon the census forgets on.
int gLookAt = -1;         // frame the last look was delivered, -1: never
int gLookScout = -1;      // the scout flying it, -1: none
int gLookDef = -1;
int gLookMiss = 0;        // passes in a row that showed nothing new
float gLookSeen0 = 0.f;   // the census when it left
AIFloat3 gLookTarget;
AIFloat3 gLookWay;        // the flank waypoint, when the straight line is worse
int gLookLeg = 1;         // 0 flying to the waypoint, 1 to the target
int gLookFlown = 0;
int gLookDelivered = 0;

bool LookOut() { return gLookScout >= 0; }

// The air SCOUT: a transport is unarmed and cheap too, and flew the first one.
bool IsLookDef(int d)
{
	return (d > 0) && Catalog::gAvailable[d] && Catalog::gMobile[d]
		&& Catalog::gFlyer[d] && !Catalog::gBuilder[d]
		&& !Catalog::gKamikaze[d]
		&& (Catalog::gPower[d] <= 1.f) && (Catalog::gCostM[d] <= 100.f)
		&& Catalog::Def(d).IsRoleAny(Unit::Role::SCOUT.mask);
}

// The share of looks that came back with something, measured on this game's
// own flights and the only survival model a 52-metal plane gets.
float LookDelivery()
{
	return float(gLookDelivered + 1) / float(gLookFlown + 2);
}

// Their economy started equal to ours, base for base.
float MirrorPrize()
{
	return Market::gAssetsM * Military::AllyCount();
}

float LookStale()
{
	if (gLookAt < 0)
		return 1.f;
	const float horizon = ai.GetTunable("apex_ghost_stale_min", TUNE_GHOST_STALE_MIN) * float(MINUTE);
	if (horizon <= 1.f)
		return 1.f;
	const float f = float(ai.frame - gLookAt) / horizon;
	return (f > 1.f) ? 1.f : ((f < 0.f) ? 0.f : f);
}

// What a look is worth: the wing's first purchase, or the atomic run waiting on it.
float LookWorth()
{
	const float a = AtomicLookWorth();
	float w = WingLookWorth();
	// The scout seat looks at their economy whether or not a wing is buying:
	// what the look tells EcoBehind is worth the unseen part of their base.
	if (IsScoutSeat()) {
		const float e = FlightWorth() * LookDelivery();
		if (e > w)
			w = e;
	}
	return (a > w) ? a : w;
}

// What a look would add to the wing's first purchase, in metal.
float WingLookWorth()
{
	if (!IsAirLead() || !WingBuys())
		return 0.f;
	const int b = BuyableBomberDef();
	const int held = HeldBombers();
	if ((b < 0) || (ScaledBombers() <= 0) || (held >= ScaledBombers()))
		return 0.f;
	const float seen = aiEnemyMgr.GetEnemyStructCost();
	const float est = MirrorPrize();
	if (est <= seen)
		return 0.f;
	return (PrizeGain(b, held, est) - PrizeGain(b, held, seen)) * LookStale()
			* LookDelivery();
}

// The production draw's price for one more scout of THIS type. A second one
// in the air delivers the same picture the first will, so it adds nothing
// while one is pending or flying.
// Their fighters' metal: the AA role carries them and their ground AA alike,
// so they are read as their air less its bombers and scouts.
float FoeFighterM()
{
	const float m = aiEnemyMgr.GetEnemyCost(RT::AIR) - aiEnemyMgr.GetEnemyCost(RT::BOMBER)
			- aiEnemyMgr.GetEnemyCost(RT::SCOUT);
	return (m > 0.f) ? m : 0.f;
}

// Behind their fighter wall an unarmed plane dies before it looks. The metal
// goes to fighters instead, which see what they fly over and shoot back.
bool ScoutsDie()
{
	return (aiEnemyMgr.GetEnemyCostFresh(RT::AIR) > 0.f) && (FoeFighterM() > 0.f);
}

// THE WATCH: scouting their army to see the next attack coming.
// Worth the enemy army we cannot see now over the army horizon -- the radar's
// surprise term -- shared by the scouts already up, twice that while blind.
// Planes past the look are the stock scout task's.
// A SCOUT THEIR FIGHTERS KILL IS PRICED BY HOW LONG IT LIVES, NOT ZEROED (his 8v8 12-19: far too few scouts to see
// their armies; any enemy fighter at all made every scout worth nothing, and a ground scout was never a watcher):
// LifeShare carries the measured life of the type.
bool IsWatchDef(int d)
{
	if (IsLookDef(d))
		return true;
	return (d > 0) && Catalog::gAvailable[d] && Catalog::gMobile[d] && !Catalog::gFlyer[d] && !Catalog::gBuilder[d]
		&& !Catalog::gKamikaze[d] && (Catalog::gCostM[d] <= 100.f) && Catalog::Def(d).IsRoleAny(Unit::Role::SCOUT.mask);
}
float WatchGainFor(int d, float fillSec)
{
	if (!IsWatchDef(d))
		return 0.f;
	float foeEst = Military::FoeBelievedM();
	foeEst = (Market::ArmyValue() > foeEst) ? Market::ArmyValue() : foeEst;
	const float unseen = foeEst - Military::FoeLiveM();
	if (unseen <= 0.f)
		return 0.f;
	array<CCircuitUnit@>@ up = Commanded(Catalog::Def(d), Builder::gHomePos, 0.f);
	const float n = float((up is null) ? 0 : up.length()) + float(Brain::PendAnyOf(d));
	if (ScoutsDie() && (n >= 1.f))
		return 0.f;   // apex-patch (local): one watch plane per seat while their fighters are up
	return unseen / ((fillSec > 1.f) ? fillSec : 180.f) * Military::ScoutMult() / (1.f + n) * LifeShare(d, (fillSec > 1.f) ? fillSec : 180.f);
}

float LookGainFor(int d, float fillSec)
{
	if (!IsLookDef(d))
		return 0.f;
	if ((gLookScout >= 0) || (Brain::PendAnyOf(d) > 0))
		return 0.f;
	if (!LookPays(d))
		return 0.f;
	return LookWorth() / ((fillSec > 1.f) ? fillSec : 180.f) * LifeShare(d, (fillSec > 1.f) ? fillSec : 180.f);
}

// The same bar the wing holds its own planes to: the look must return the
// plane it risks, at the strike's payoff. Below it a standing scout is stock's.
bool LookPays(int d)
{
	return LookWorth() >= Catalog::gCostM[d]
			* ai.GetTunable("apex_air_payoff", TUNE_AIR_PAYOFF);
}

int DominantBomberDef()
{
	int bestId = -1;
	int bestN = 0;
	if ((gBomber  !is null) && (Have(gBomber)  > bestN)) { bestN = Have(gBomber);  bestId = int(gBomber.id); }
	if ((gBomber1 !is null) && (Have(gBomber1) > bestN)) { bestN = Have(gBomber1); bestId = int(gBomber1.id); }
	if ((gBomberN !is null) && (Have(gBomberN) > bestN)) { bestN = Have(gBomberN); bestId = int(gBomberN.id); }
	for (uint i = 0; i < gBombX.length(); ++i) {
		if (Have(gBombX[i]) > bestN) {
			bestN = Have(gBombX[i]);
			bestId = int(gBombX[i].id);
		}
	}
	return bestId;
}

void NoteStrikeLaunched()
{
	ObsInit();
	gRunDef = DominantBomberDef();
	gRunSent = gWaveBombers;
	gRunPlan = 0;
	for (uint k = 0; (k < gNaNeedN.length()) && (k < gNaNeedDef.length()); ++k)
		if ((gNaNeedDef[k] == gRunDef) && (gNaNeedN[k] > gRunPlan))
			gRunPlan = gNaNeedN[k];
	gRunAt = gStrikeHas ? gStrikeAt : aiEnemyMgr.GetEnemyStructPos();
	gRunKilled = 0.f;
	gRunSettleAt = ai.frame
			+ int(ai.GetTunable("apex_air_settle_s", TUNE_AIR_SETTLE_S)) * SECOND;
}

// One run, scored. Damage is the drop in the target cluster's value; survival
// is what came home. Both are crude -- the cluster also loses units to our
// ground army, and reinforcements refill it -- so they smooth into an EMA
// rather than replacing the prior outright.
void SettleStrike()
{
	if (Military::StockQuietAir("air"))
		return;
	if ((gRunDef < 0) || (ai.frame < gRunSettleAt))
		return;
	ScoreRun();
}

// Also called as the next wave leaves: its launch takes over the run's roster and toll, and a wing spent inside the
// settle window was never scored, so the worst runs taught nothing.
void ScoreRun()
{
	if (gRunDef < 0)
		return;
	const int sent = gRunSent;
	const int d = gRunDef;
	gRunDef = -1;
	if (sent <= 0)
		return;
	const int left = RunSurvivors();
	if (gRunTaken > 0) {
		AiLog(Factory::T() + "apex: air run unscored def=" + Catalog::Def(d).GetName() + " sent=" + sent
			+ " home=" + left + " taken=" + gRunTaken);
		return;
	}
	float surv = float(left) / float(sent);
	if (surv < 0.f) surv = 0.f;
	if (surv > 1.f) surv = 1.f;
	const float dmg = gRunKilled;
	const float per = dmg / float(sent);
	if ((d < 0) || (d >= int(gObsSurv.length())))
		return;
	if (int(gOneCellM.length()) <= d) {
		gOneCellM.resize(gObsSurv.length());
		gOneCellSent.resize(gObsSurv.length());
	}
	gOneCellM[d] += dmg;
	gOneCellSent[d] += float(sent);
	float w = ai.GetTunable("apex_air_obs_w", TUNE_AIR_OBS_W);
	// A RUN IS AS MUCH EVIDENCE AS IT RISKED (apex_air_obs_evidence; his 10-22: humans mass AA and we keep
	// sending air). His 10-22 game: 89 Shadows in four runs killed nothing and the price still read 177-1,296
	// metal a bomber, because each run halved the model's prior whatever its size. Now a run of the wing the
	// model planned moves the estimate by w, as before, and one of k times that wing by 1-(1-w)^k.
	if ((ai.GetTunable("apex_air_obs_evidence", TUNE_AIR_OBS_EVIDENCE) > 0.f) && (w > 0.f) && (w < 1.f)) {
		// ...of the wing we mass where none was planned: 4 bombers taken as a whole wing settled what 56 would do
		const int full = (gRunPlan > 0) ? gRunPlan : ((ScaledBombers() > 0) ? ScaledBombers() : sent);
		const float k = float(sent) / float(full);
		w = 1.f - pow(1.f - w, k);
	}
	gObsSurv[d] = (gObsSurv[d] < 0.f) ? surv : (1.f - w) * gObsSurv[d] + w * surv;
	gObsAt[d] = ai.frame;
	NoteMiss(d, sent, left, w);
	const float lost = float(sent - left);
	gObsLost[d] = (gObsLost[d] < 0.f) ? lost : (1.f - w) * gObsLost[d] + w * lost;
	// The first run moves the model's own expectation, as later runs move the
	// estimate: taken outright, nine Phoenixes over an empty mirrored cell priced
	// every bomber at 42 metal for the rest of the game (apexearth 2026-09-26).
	float prior = per;
	if (gObsDmg[d] < 0.f) {
		float prize = aiEnemyMgr.GetEnemyStructCost();
		const float mirror = MirrorPrize();
		if (mirror > prize)
			prize = mirror;
		prior = WingGain(d, 0, prize);
	}
	gObsDmg[d]  = (gObsDmg[d]  < 0.f) ? ((1.f - w) * prior + w * per)
			: ((1.f - w) * gObsDmg[d] + w * per);
	AiLog(Factory::T() + "apex: air run scored def=" + Catalog::Def(d).GetName()
		+ " sent=" + sent + " home=" + left
		+ " surv=" + formatFloat(gObsSurv[d], "", 0, 2)
		+ " lost=" + formatFloat(gObsLost[d], "", 0, 1)
		+ " dmg/bomber=" + formatFloat(gObsDmg[d], "", 0, 0)
		+ " plan=" + gRunPlan + " w=" + formatFloat(w, "", 0, 2)
		+ " got=" + formatFloat(per, "", 0, 0) + " prior=" + formatFloat(prior, "", 0, 0));
}

float ObsSurv(int defId)
{
	ObsInit();
	return ((defId >= 0) && (defId < int(gObsSurv.length())) && (gObsSurv[defId] >= 0.f) && (ObsFresh(defId) > 0.f))
			? (1.f - (1.f - gObsSurv[defId]) * ObsFresh(defId)) : -1.f;
}

float ObsLost(int defId)
{
	ObsInit();
	return ((defId >= 0) && (defId < int(gObsLost.length())) && (gObsLost[defId] >= 0.f) && (ObsFresh(defId) > 0.f))
			? (gObsLost[defId] * ObsFresh(defId)) : -1.f;
}

float ObsDmg(int defId)
{
	ObsInit();
	return ((defId >= 0) && (defId < int(gObsDmg.length())) && (gObsDmg[defId] >= 0.f) && (ObsFresh(defId) > 0.f))
			? (gObsDmg[defId] / ObsFresh(defId)) : -1.f;
}

CCircuitDef@ gBomber  = null;   // advanced bomber
CCircuitDef@ gFighter = null;   // advanced fighter
// BASIC tier, built off the T1 plant rather than waiting on the advanced one --
// cheaper, and surprise is cheapest early.
CCircuitDef@ gBomber1  = null;
array<CCircuitDef@> gBombX;   // bombers by their weapon that no name above holds
CCircuitDef@ gBomberN  = null;  // atomic bomber, may be null (Armada only)
CCircuitDef@ gFighter1 = null;

}  // namespace Air
