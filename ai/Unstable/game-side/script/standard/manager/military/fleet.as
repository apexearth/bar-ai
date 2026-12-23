namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 189: EACH BOT'S FLEET FIGHTS WITH ITS ALLIES IN THE SAME SEA, THEN SHELLS THE LAND (user 2026-12-20: "why is
// our sea fleet from hokomoko still at home?"; "the fleet needs to fight other fleets when they are 1 to 1 comparison otherwise
// they can defend base. once they have won the sea, they should identify areas where they can reach land by their bombardment
// and assist our army there"; "i don't want team fleet, i want bot fleets ... they can push if their individual fleet is weaker
// than total enemy fleet in the same sea (as assuming the other ally will get the same order)"; spec
// docs/superpowers/specs/2026-12-20-apex-bot-fleets-design.md). Stock groups halted at home (837 halts, 0 go-aheads) and judged
// the enemy alone. Now every bot takes its own armed ships and submarines in its sea (SetScriptFree, off the stock task, the way
// 184 takes heavies) and decides on numbers every bot in the sea reads alike: ours = this bot's warship metal plus every
// teammate's in the same sea, theirs = the highest enemy figure any of them publishes. Defend at 600 out before the yards;
// attack at 1.0 for 10 s, back under 0.8; a home alarm; won sea = bombard (fleetbomb.as); resurrection subs (fleetrez.as).
// ACCEPTED: a teammate that is human or another AI is not counted; the enemy fleet larger than what was seen shows as a
// falling ratio and the fleet goes back under 0.8; metal is a rough measure of a ship; the fleets of one sea sail the same way
// but keep no common formation; the alarm ends at 10% of the fleet near the yards, not at none; hulls that differ between
// bots may judge "the same sea" differently on a map where they differ in draught.
//------------------------------------------------------------------------------
const string TV_FLB = "flb";       // frame: this seat has a sea and runs the patch
const string TV_FLX = "flx";       // a place in its sea
const string TV_FLZ = "flz";
const string TV_FLM = "flm";       // its warship metal in that sea
const string TV_FLE = "fle";       // the enemy warship metal it knows in that sea
const string TV_FLY = "fly";       // the enemy shipyards it knows in that sea
const string TV_FLS = "fls";       // its state (FLS_)
const string TV_FLTX = "fltx";     // where its fleet would sail, -1 none
const string TV_FLTZ = "fltz";
const string TV_FLTF = "fltf";     // the frame it chose it

const int FLS_DEFEND = 0;
const int FLS_GATHER = 1;          // attacking, still gathering
const int FLS_ATTACK = 2;          // attacking, waiting for the others or sailing
const int FLS_BOMB = 3;
const int FLS_ALARM = 4;

const int FP_DEFEND = 0;
const int FP_GATHER = 1;
const int FP_WAIT = 2;
const int FP_SAIL = 3;
const int FP_BOMB = 4;
const int FP_ALARM = 5;

const int FK_WAR = 1;
const int FK_FOL = 2;

const float FL_ATTACK_AT = 1.f;    // ours over theirs, for FL_SURE_S, to attack
const float FL_BACK_AT = 0.8f;     // under this the fleet goes back
const int FL_SURE_S = 10;
const int FL_FRESH_S = 15;         // a teammate's figures older than this are not counted
const int FL_GATHER_S = 45;
const float FL_GATHER_SHARE = 0.6f;
const float FL_GATHER_R = 800.f;
const int FL_MATE_WAIT_S = 45;
const float FL_PLACE_OUT = 600.f;  // the defend place is this far out to sea before the yards
const float FL_DEF_FIGHT = 1800.f; // enemy ships this near the defend place are fought
const float FL_AHEAD = 700.f;      // a ship this far ahead of the middle waits
const float FL_AHEAD_BACK = 500.f;
const float FL_WAVE_SHARE = 0.2f;
const int FL_WAVE_N = 3;
const float FL_SICK = 0.35f;
const float FL_WELL = 0.8f;
const float FL_ALARM_R = 2000.f;
const float FL_ALARM_ON = 0.25f;
const float FL_ALARM_OFF = 0.1f;
const float FL_WON_BELOW = 0.25f;
const float FL_LOST_ABOVE = 0.5f;
const float FL_SEEN_MIN = 0.5f;
const int FL_SEEN_S = 180;
const int FL_LOOK_S = 60;
const int FL_LOOK_AGAIN_S = 300;
const float FL_SPACING = 150.f;
const float FL_DEEP = 20.f;
const float FL_STEP = 384.f;       // the sea points grid, as the water census has it
const float FL_CELL = 128.f;       // the sea test is remembered per cell this size
const int FL_LOG_S = 60;
// apex-patch (local) 189 (review fixes): the sweep, ghosts, stragglers, the sick, the alarm floor, the cost cuts
const int FL_SWEEP_CAP_S = 600;    // a sweep of the sea ends after this, seen or not
const int FL_TOUR_LEG_S = 150;     // a sea point sailed to for this long without being seen is given up
const int FL_GHOST_S = 120;        // a remembered enemy ship not live for this long is not counted
const int FL_FIRST_N = 3;          // with no enemy known a fleet starts out only with this many warships
const float FL_STRAG_R = 2000.f;   // a main ship this far from the middle ...
const int FL_STRAG_S = 60;         // ... for this long is a straggler
const float FL_STRAG_BACK = 1000.f;
const int FL_WAIT_MAX_S = 40;      // a ship far ahead waits for the middle no longer than this
const int FL_SICK_STAY_S = 60;     // a sick ship at the yard whose health has not risen this long goes back
const float FL_SICK_NEAR = 700.f;  // "at the yard"
const float FL_SICK_OFF = 400.f;   // sick ships stand this far off the yard toward the defend place
const float FL_ALARM_MIN = 350.f;  // the least enemy metal near the yards that raises the alarm
const int FL_ALARM_HOLD_S = 30;    // no new alarm for this long after one ends
const int FL_REG_S = 6;            // the registry pass for the enemy's buildings and guns
const float FL_GUN_PAD = 800.f;    // a gun is kept when its reach plus this covers a place the fleet works
const float FL_SHORE_R = 192.f;    // a place on a blocked cell is in our sea when one this far from it is
const int FL_OFF_S = 20;           // seconds outside our sea before a held ship is let go
const int FL_STRAY_N = 3;          // ships in another sea under this do not move the anchor while a yard is left here

class FlUnit {
	int id = 0;
	int def = 0;
	int kind = 1;                  // FK_WAR or FK_FOL
	bool sub = false;
	bool shells = false;           // its guns can reach land
	float rng = 0.f;               // longest reach
	float lrng = 0.f;              // reach on land
	float cost = 0.f;
	bool waiting = false;          // a new ship waiting for its wave
	bool sick = false;
	float hp = 1.f;
	AIFloat3 last;
	int ordKind = 0;               // 0 none, 1 move, 2 fight-move, 3 attack a unit, 4 attack ground, 5 stop
	AIFloat3 ordAt;
	int ordTid = -1;
	int ordFrame = 0;
	int tId = -1;                  // its bombard target
	int tDef = -1;
	AIFloat3 tPos;
	int tSince = 0;
	bool strag = false;            // a main ship left behind: out of the middle and the main figures, keeps its order
	int farSince = -1;             // the frame it was first seen far from the middle, -1 near
	int waitSince = -1;            // the frame it began waiting for the middle, -1 not waiting
	int waitFreeTo = 0;            // it does not wait again before this frame
	float sickBar = 0.35f;         // it goes sick under this health (lowered after a return so it does not go sick at once)
	float hpMark = 1.f;            // its health when it last rose while sick
	int riseAt = 0;                // the frame it last rose, or last was away from the yard, while sick
	int offSince = -1;             // the frame it was first found outside our sea, -1 in it
}

array<FlUnit@> gFlU;
array<int> gFlKindSeen;            // def -> 0 not asked, -1 not a fleet def, FK_WAR, FK_FOL
array<int> gFlStructSeen;          // def -> 0 not asked, -1 nothing, 2 a yard, 3 another building worth a ship's shot
int gFlLostN = 0;
float gFlLostM = 0.f;

// the bot's sea: a place in it, and what is known about every 128-elmo cell of the map (1 same sea, 2 another)
AIFloat3 gFlAnchor;
bool gFlAnchorOk = false;
int gFlAnchorAt = -999999;
int gFlSeaVer = 0;
array<int> gFlCell;
uint gFlCellW = 0;
int gFlBudget = 0;                 // sea tests left this tick

// the sea's points (the 384 grid), when each was last seen, how deep
array<AIFloat3> gFlPt;
array<bool> gFlPtDeep;
array<int> gFlPtSeen;
bool gFlPtBuilt = false;
uint gFlPtCur = 0;
int gFlPtVer = -1;
uint gFlSeenCur = 0;
float gFlSeenShare = 0.f;
AIFloat3 gFlFar;                   // the sea point farthest toward the enemy
bool gFlFarOk = false;
int gFlFarAt = -999999;
// the sweep: with no enemy ship or yard known the fleet visits the sea points not seen lately, nearest unseen next
bool gFlSwept = false;             // the tour is done (or its time passed): the sea counts as swept
int gFlSweepFrom = -1;             // the frame the tour began, -1 not touring
int gFlTourPt = -1;                // the point being sailed to, -1 none
int gFlTourAt = 0;                 // the frame it was chosen
array<int> gFlTourSkip;            // points given up this tour

// what the fleet is
float gFlOwnM = 0.f;               // warship metal of this bot in the sea
float gFlMainM = 0.f;              // ... of those in the main body
float gFlLandM = 0.f;              // ... of those that can shell land
int gFlNWar = 0;
int gFlNMain = 0;
AIFloat3 gFlMid;
bool gFlMidOk = false;

// the enemy in the sea, this tick
array<int> gFlEsId;
array<int> gFlEsDef;
array<AIFloat3> gFlEsPos;
float gFlEsM = 0.f;
AIFloat3 gFlEsHeavy;
bool gFlEsHeavyOk = false;
array<AIFloat3> gFlEyPos;          // shipyards
array<AIFloat3> gFlEbPos;          // other buildings on the water
array<int> gFlGnDef;               // known armed ground and sea units and turrets, the enemy's guns (those the fleet works near)
array<AIFloat3> gFlGnPos;
int gFlUnk = 0;                    // sea tests not yet made this tick
array<bool> gFlEsEmpty;            // unit id -> its remembered spot was seen empty; ignored until it is live again
array<int> gFlSgDef;               // the static guns of the last registry pass
array<AIFloat3> gFlSgPos;
int gFlRegAt = -999999;
int gFlRegVer = -1;
int gFlRegUnk = 0;                 // sea tests the last registry pass could not make
array<AIFloat3> gFlRelPos;         // the places the fleet works at, for the gun cut

// our yards in the sea, the defend place
array<AIFloat3> gFlYardPos;
AIFloat3 gFlPlace;
bool gFlPlaceOk = false;
AIFloat3 gFlDir(0.f, 0.f, 1.f);    // from the place toward the enemy
int gFlPlaceAt = -999999;

// the decision
int gFlPhase = FP_DEFEND;
bool gFlAtk = false;
int gFlSureAt = -1;
int gFlGatherAt = 0;
int gFlWaitAt = -1;
bool gFlWon = false;
bool gFlAlarm = false;
int gFlAlarmHoldTo = 0;            // no new alarm before this frame
AIFloat3 gFlAlarmAt;
int gFlLookAt = -1;
int gFlLookDoneAt = -999999;
bool gFlLooking = false;
float gFlOurs = 0.f;
float gFlTheirs = 0.f;
int gFlMates = 0;
int gFlYardsN = 0;
AIFloat3 gFlTo;
bool gFlToOk = false;
AIFloat3 gFlOwnT;
bool gFlOwnTOk = false;
int gFlLogAt = 0;
bool gFlPubOff = false;
array<uint> gFlOrdMain;            // this tick: the main warships, short guns first
array<uint> gFlOrdWait;
array<uint> gFlOrdFol;
array<uint> gFlOrdSick;
int gFlWaves = 0;
int gFlTakeN = 0;
int gFlNoteAt = 0;
int gFlNoteN = 0;

bool FlOn()
{
	return (ai.GetTunable("apex_fleet", TUNE_FLEET) > 0.f) && StockArmy() && Builder::gHomeSet
		&& (Market::NavHullDef() > 0);
}

bool FlHolds(int flId)
{
	for (uint flI = 0; flI < gFlU.length(); ++flI)
		if (gFlU[flI].id == flId)
			return true;
	return false;
}

FlUnit@ FlUnitOf(int flId)
{
	for (uint flI = 0; flI < gFlU.length(); ++flI)
		if (gFlU[flI].id == flId)
			return gFlU[flI];
	return null;
}

string FlPhaseName(int flP)
{
	if (flP == FP_GATHER)
		return "gather";
	if (flP == FP_WAIT)
		return "wait";
	if (flP == FP_SAIL)
		return "attack";
	if (flP == FP_BOMB)
		return "bombard";
	if (flP == FP_ALARM)
		return "alarm";
	return "defend";
}

// the state this seat publishes
int FlCode()
{
	if (gFlPhase == FP_GATHER)
		return FLS_GATHER;
	if ((gFlPhase == FP_WAIT) || (gFlPhase == FP_SAIL))
		return FLS_ATTACK;
	if (gFlPhase == FP_BOMB)
		return FLS_BOMB;
	if (gFlPhase == FP_ALARM)
		return FLS_ALARM;
	return FLS_DEFEND;
}

AIFloat3 FlDirTo(const AIFloat3& in flA, const AIFloat3& in flB)
{
	const float flDx = flB.x - flA.x;
	const float flDz = flB.z - flA.z;
	const float flL = sqrt(flDx * flDx + flDz * flDz);
	if (flL < 1.f)
		return AIFloat3(0.f, 0.f, 1.f);
	return AIFloat3(flDx / flL, 0.f, flDz / flL);
}

// a gun that fires at ships and land only: not an anti-air only def
bool FlAaOnly(int flD)
{
	return (Catalog::gAirT[flD] > 0.f) && (Catalog::gSurfDps[flD] <= 0.5f) && (Catalog::gWaterT[flD] <= 0.01f);
}

// 0 not ours to take, FK_WAR an armed ship or submarine, FK_FOL an anti-air, radar or jammer ship. Constructors, resurrection
// subs and (with the post rule on) anti-nuke ships keep their own rules.
int FlKindOf(int flD)
{
	if (!Catalog::ValidId(flD))
		return 0;
	if (int(gFlKindSeen.length()) <= flD)
		gFlKindSeen.resize(uint(flD + 1));
	if (gFlKindSeen[flD] == 0) {
		int flK = -1;
		if (Market::IsNavyDef(flD) && Catalog::gMobile[flD] && !Catalog::gFlyer[flD] && !Catalog::gBuilder[flD]
			&& !Catalog::gRezzer[flD])
		{
			const bool flAa = FlAaOnly(flD);
			if (!flAa && (Catalog::gPower[flD] > 1.f) && (Catalog::gMaxRange[flD] > 0.f))
				flK = FK_WAR;
			else if (flAa || (Catalog::gRadarR[flD] > 0.f) || (Catalog::gJamR[flD] > 100.f))
				flK = FK_FOL;
		}
		gFlKindSeen[flD] = flK;
	}
	if (gFlKindSeen[flD] <= 0)
		return 0;
	if (Catalog::gAntiNuke[flD] && Market::MobAnOn())   // read every time: the post rule can start after the first look
		return 0;
	return gFlKindSeen[flD];
}

// the reach of its guns on land: the surface weapon's, else the longest
float FlLandRange(int flD)
{
	float flR = Catalog::gLandRange[flD];
	if (flR <= 0.f)
		flR = Catalog::gMaxRange[flD];
	return flR;
}

// 2 a shipyard, 3 another building worth a ship's shot, -1 neither
int FlStructKind(int flD)
{
	if (!Catalog::ValidId(flD))
		return 0;
	if (int(gFlStructSeen.length()) <= flD)
		gFlStructSeen.resize(uint(flD + 1));
	if (gFlStructSeen[flD] == 0) {
		int flK = -1;
		if (!Catalog::gMobile[flD] && !Catalog::gFlyer[flD]) {
			if ((Catalog::gBuildsList[flD].length() > 0) && (Market::PlantClass(flD) == Market::PC_WATER))
				flK = 2;
			else if (Catalog::gCostM[flD] >= 100.f)
				flK = 3;
		}
		gFlStructSeen[flD] = flK;
	}
	return (gFlStructSeen[flD] > 0) ? gFlStructSeen[flD] : 0;
}

//------------------------------------------------------------------------------
// the sea
//------------------------------------------------------------------------------

// 1 the cell holding flP is in the bot's sea, 2 it is not, 0 not tested yet (the tests are few a tick; flForce makes one)
int FlSeaCell(const AIFloat3& in flP, bool flForce)
{
	if (!gFlAnchorOk || !OnMap(flP))
		return 2;
	const int flHull = Market::NavHullDef();
	if (flHull <= 0)
		return 2;
	if (gFlCellW == 0) {
		gFlCellW = uint(float(AiTerrainWidth()) / FL_CELL) + 1;
		const uint flRows = uint(float(AiTerrainHeight()) / FL_CELL) + 1;
		gFlCell.resize(gFlCellW * flRows);
	}
	const uint flIx = uint(flP.z / FL_CELL) * gFlCellW + uint(flP.x / FL_CELL);
	if (flIx >= gFlCell.length())
		return 2;
	if (gFlCell[flIx] == 0) {
		if (!flForce && (gFlBudget <= 0))
			return 0;
		--gFlBudget;
		gFlCell[flIx] = ai.CanDefReach(Catalog::Def(flHull), gFlAnchor, flP) ? 1 : 2;
	}
	return int(gFlCell[flIx]);
}

// The sea of a place, shores included: a ship, a yard or a wreck close to the land stands on a cell that reads as blocked
// (first game 2026-12-20: t6's ships were let go and taken again every few seconds along the coast), so a blocked cell asks the
// eight places FL_SHORE_R round it too. 1 our sea, 2 another, 0 not known yet.
int FlSeaOf(const AIFloat3& in flP, bool flForce = false)
{
	const int flHere = FlSeaCell(flP, flForce);
	if ((flHere != 2) || !OnMap(flP))
		return flHere;
	bool flOpen = false;
	for (int flI = -1; flI <= 1; ++flI) {
		for (int flJ = -1; flJ <= 1; ++flJ) {
			if ((flI == 0) && (flJ == 0))
				continue;
			const AIFloat3 flN(flP.x + float(flI) * FL_SHORE_R, 0.f, flP.z + float(flJ) * FL_SHORE_R);
			if (!OnMap(flN))
				continue;
			const int flC = FlSeaCell(flN, flForce);
			if (flC == 1)
				return 1;
			if (flC == 0)
				flOpen = true;
		}
	}
	return flOpen ? 0 : 2;
}

void FlSeaReset()
{
	gFlCell.resize(0);
	gFlCellW = 0;
	++gFlSeaVer;
}

void FlSetAnchor(const AIFloat3& in flP, const string &in flWhy)
{
	const int flHull = Market::NavHullDef();
	const bool flSame = gFlAnchorOk && (flHull > 0) && ai.CanDefReach(Catalog::Def(flHull), gFlAnchor, flP);
	if (flSame)
		return;
	gFlAnchor = flP;
	gFlAnchorOk = true;
	FlSeaReset();
	AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=sea at=" + int(flP.x) + "," + int(flP.z) + " why=" + flWhy);
}

// every 30 s: the bot's sea is the one holding most of its warship metal (another only when it holds 30% more), else its
// nearest shipyard's
void FlAnchorTick()
{
	if (gFlAnchorOk && (ai.frame < gFlAnchorAt + 30 * SECOND))
		return;
	gFlAnchorAt = ai.frame;
	const int flHull = Market::NavHullDef();
	if (flHull <= 0)
		return;
	CCircuitDef@ flHd = Catalog::Def(flHull);
	if (flHd is null)
		return;
	array<AIFloat3> flGp;
	array<float> flGm;
	array<int> flGn;   // ships in each group; plain local arrays go to the array<>@ parameters as in nanopack.as:362,449
	int flSeen = 0;
	for (uint flI = 0; (flI < gFlU.length()) && (flSeen < 60); ++flI) {
		if (gFlU[flI].kind != FK_WAR)
			continue;
		++flSeen;
		FlAnchorAdd(flHd, flGp, flGm, flGn, gFlU[flI].last, gFlU[flI].cost);
	}
	for (uint flJ = 0; (flJ < gCombatId.length()) && (flSeen < 60); ++flJ) {
		if (FlHolds(gCombatId[flJ]))
			continue;
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(gCombatId[flJ]));
		if ((flU is null) || (flU.circuitDef is null) || (FlKindOf(int(flU.circuitDef.id)) != FK_WAR))
			continue;
		const AIFloat3 flP = flU.GetPos(ai.frame);
		if (!OnMap(flP))
			continue;
		++flSeen;
		FlAnchorAdd(flHd, flGp, flGm, flGn, flP, Catalog::gCostM[int(flU.circuitDef.id)]);
	}
	int flBest = -1;
	for (uint flK = 0; flK < flGm.length(); ++flK)
		if ((flBest < 0) || (flGm[flK] > flGm[uint(flBest)]))
			flBest = int(flK);
	if (flBest >= 0) {
		if (!gFlAnchorOk) {
			FlSetAnchor(flGp[uint(flBest)], "ships");
		} else {
			float flCur = 0.f;
			bool flCurSea = false;
			for (uint flL = 0; flL < flGp.length(); ++flL) {
				if (ai.CanDefReach(flHd, gFlAnchor, flGp[flL])) {
					flCur = flGm[flL];
					flCurSea = (int(flL) == flBest);
				}
			}
			// a stray ship or two in another sea does not move the anchor while the bot still has a yard in its own
			if (!flCurSea && (flGm[uint(flBest)] > 1.3f * flCur)
				&& ((gFlYardPos.length() == 0) || (flGn[uint(flBest)] >= FL_STRAY_N)))
				FlSetAnchor(flGp[uint(flBest)], "ships");
		}
		return;
	}
	const AIFloat3 flY = Market::NearestYard(Builder::gHomePos);
	if (OnMap(flY) && (!gFlAnchorOk || !ai.CanDefReach(flHd, gFlAnchor, flY)))
		FlSetAnchor(flY, "yard");
}

// groups the ships by sea: a ship joins the first group whose first ship it can sail to
void FlAnchorAdd(CCircuitDef@ flHd, array<AIFloat3>@ flGp, array<float>@ flGm, array<int>@ flGn, const AIFloat3& in flP, float flM)
{
	for (uint flI = 0; flI < flGp.length(); ++flI) {
		if (ai.CanDefReach(flHd, flGp[flI], flP)) {
			flGm[flI] += flM;
			++flGn[flI];
			return;
		}
	}
	if (flGp.length() < 3) {
		flGp.insertLast(flP);
		flGm.insertLast(flM);
		flGn.insertLast(1);
	}
}

// the sea's points, built a few a tick once the sea is known
void FlPointsStep()
{
	if (!gFlAnchorOk)
		return;
	if (gFlPtVer != gFlSeaVer) {
		gFlPt.resize(0);
		gFlPtDeep.resize(0);
		gFlPtSeen.resize(0);
		gFlPtCur = 0;
		gFlSeenCur = 0;
		gFlPtBuilt = false;
		gFlPtVer = gFlSeaVer;
		gFlFarOk = false;
		gFlFarAt = -999999;
		FlSweepReset();   // its point numbers are gone
	}
	if (!gFlPtBuilt) {
		const int flHull = Market::NavHullDef();
		CCircuitDef@ flHd = Catalog::Def(flHull);
		if (flHd is null)
			return;
		const uint flCols = uint(float(AiTerrainWidth()) / FL_STEP) + 1;
		const uint flRows = uint(float(AiTerrainHeight()) / FL_STEP) + 1;
		int flDone = 0;
		while ((gFlPtCur < flCols * flRows) && (flDone < 60)) {
			const uint flCx = gFlPtCur % flCols;
			const uint flCz = gFlPtCur / flCols;
			++gFlPtCur;
			const AIFloat3 flP(float(flCx) * FL_STEP + FL_STEP * 0.5f, 0.f, float(flCz) * FL_STEP + FL_STEP * 0.5f);
			if (!OnMap(flP))
				continue;
			const float flEl = ai.GetElevationAt(flP);
			if (flEl >= 0.f)
				continue;
			++flDone;
			if (!ai.CanDefReach(flHd, gFlAnchor, flP))
				continue;
			gFlPt.insertLast(flP);
			gFlPtDeep.insertLast(flEl <= -FL_DEEP);
			gFlPtSeen.insertLast(-999999);
		}
		if (gFlPtCur >= flCols * flRows) {
			gFlPtBuilt = true;
			AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=points n=" + gFlPt.length());
		}
	}
	// which points the team's eyes have had lately: a slice a tick
	const uint flN = gFlPt.length();
	if (flN > 0) {
		for (uint flK = 0; flK < 48; ++flK) {
			gFlSeenCur = (gFlSeenCur + 1) % flN;
			if (ai.IsPosInLos(gFlPt[gFlSeenCur]))
				gFlPtSeen[gFlSeenCur] = ai.frame;
		}
		uint flSeen = 0;
		for (uint flJ = 0; flJ < flN; ++flJ)
			if (ai.frame - gFlPtSeen[flJ] < FL_SEEN_S * SECOND)
				++flSeen;
		gFlSeenShare = float(flSeen) / float(flN);
	} else {
		gFlSeenShare = 0.f;
	}
	// the point farthest toward the enemy
	if (gFlPtBuilt && (flN > 0) && (ai.frame >= gFlFarAt + 30 * SECOND)) {
		gFlFarAt = ai.frame;
		uint flBest = 0;
		float flBf = -1.f;
		for (uint flM = 0; flM < flN; ++flM) {
			const float flF = ForwardFraction(gFlPt[flM]);
			if (flF > flBf) {
				flBf = flF;
				flBest = flM;
			}
		}
		gFlFar = gFlPt[flBest];
		gFlFarOk = true;
	}
}

// the sea point nearest a place (-1 when none within flR)
int FlNearPt(const AIFloat3& in flP, float flR, bool flDeep)
{
	int flBest = -1;
	float flBd = flR;
	for (uint flI = 0; flI < gFlPt.length(); ++flI) {
		if (flDeep && !gFlPtDeep[flI])
			continue;
		const float flD = gFlPt[flI].distance2D(flP);
		if (flD <= flBd) {
			flBd = flD;
			flBest = int(flI);
		}
	}
	return flBest;
}

//------------------------------------------------------------------------------
// taking and giving back the ships
//------------------------------------------------------------------------------

bool FlTakeOk(CCircuitUnit@ flU)
{
	if ((flU is null) || (flU.circuitDef is null) || !gFlAnchorOk)
		return false;
	if (FlKindOf(int(flU.circuitDef.id)) == 0)
		return false;
	if (flU.IsSquadOwned())   // a squad's unit refuses script orders
		return false;
	const AIFloat3 flP = flU.GetPos(ai.frame);
	return OnMap(flP) && (FlSeaOf(flP) == 1);
}

void FlTakeUnit(CCircuitUnit@ flU, const string &in flWhy)
{
	const int flD = int(flU.circuitDef.id);
	FlUnit@ flB = FlUnit();
	flB.id = int(flU.id);
	flB.def = flD;
	flB.kind = FlKindOf(flD);
	flB.sub = Catalog::gSub[flD];
	flB.rng = Catalog::gMaxRange[flD];
	flB.lrng = FlLandRange(flD);
	flB.shells = Catalog::gHitsLand[flD] && !Catalog::gSub[flD] && (flB.lrng > 100.f);
	flB.cost = Catalog::gCostM[flD];
	flB.last = flU.GetPos(ai.frame);
	flB.hp = flU.GetHealthPercent();
	flB.waiting = ((gFlPhase == FP_SAIL) || (gFlPhase == FP_BOMB)) && (gFlNMain > 0) && (flB.kind == FK_WAR);
	flB.ordFrame = ai.frame;
	flB.sickBar = FL_SICK;
	flB.hpMark = flB.hp;
	flB.riseAt = ai.frame;
	gFlU.insertLast(flB);
	flU.SetScriptFree(true);   // first: the DLL drops RemoveUnit on a stock-controlled unit's fighter task
	IUnitTask@ flT = flU.task;
	if ((flT !is null) && (flT.GetType() != Task::Type::IDLE))
		flT.RemoveUnit(flU);
	++gFlTakeN;
	FlNote("take " + flWhy + " n=" + gFlU.length() + (flB.waiting ? " wave" : ""));
}

// one line a note, at most 30 a minute
void FlNote(const string &in flTxt)
{
	if (ai.frame >= gFlNoteAt) {
		gFlNoteAt = ai.frame + 60 * SECOND;
		gFlNoteN = 0;
	}
	if (++gFlNoteN > 30)
		return;
	AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=" + flTxt);
}

// the election: a new ship is taken here, before stock control would have it
bool FlTake(CCircuitUnit@ flU)
{
	if ((flU is null) || (flU.circuitDef is null))
		return false;
	if (FlHolds(int(flU.id)))
		return true;
	if ((FlKindOf(int(flU.circuitDef.id)) == 0) || !FlOn())   // the cheap def test first: every land unit is elected here too
		return false;
	if (!gFlAnchorOk || flU.IsSquadOwned())
		return false;
	const AIFloat3 flP = flU.GetPos(ai.frame);
	if (!OnMap(flP) || (FlSeaOf(flP, true) != 1))
		return false;
	FlTakeUnit(flU, "new");
	return true;
}

// stop first, or a script-free unit's order stays; then it is stock's again
void FlRelease(uint flI, const string &in flWhy)
{
	FlUnit@ flB = gFlU[flI];
	CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
	if (flU !is null) {
		flU.CmdStop();
		flU.SetScriptFree(false);
	}
	FlNote("back " + flWhy + " u=" + flB.id);
	gFlU.removeAt(flI);
}

void FlReleaseAll(const string &in flWhy)
{
	if (gFlU.length() > 0)
		AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=back-all " + flWhy + " n=" + gFlU.length());
	while (gFlU.length() > 0) {
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(gFlU[gFlU.length() - 1].id));
		if (flU !is null) {
			flU.CmdStop();
			flU.SetScriptFree(false);
		}
		gFlU.removeLast();
	}
	gFlPhase = FP_DEFEND;
	gFlAtk = false;
	gFlWon = false;
	gFlAlarm = false;
	gFlAlarmHoldTo = 0;
	FlSweepReset();
}

// every tick: forget the dead, let go of one the DLL gave a task, and of one that is in another sea
void FlForget()
{
	for (int flI = int(gFlU.length()) - 1; flI >= 0; --flI) {
		FlUnit@ flB = gFlU[uint(flI)];
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
		if ((flU is null) || (flU.circuitDef is null)) {
			if (flB.kind == FK_WAR) {
				++gFlLostN;
				gFlLostM += flB.cost;
			}
			gFlU.removeAt(uint(flI));
			continue;
		}
		const AIFloat3 flP = flU.GetPos(ai.frame);
		if (OnMap(flP))
			flB.last = flP;
		flB.hp = flU.GetHealthPercent();
		IUnitTask@ flT = flU.task;
		if ((flT !is null) && (flT.GetType() != Task::Type::IDLE)) {
			flU.SetScriptFree(false);
			FlNote("back taken u=" + flB.id);
			gFlU.removeAt(uint(flI));
			continue;
		}
		// a ship does not change seas by itself (the anchor may): it is let go only after FL_OFF_S outside ours
		if (FlSeaOf(flB.last) != 2)
			flB.offSince = -1;
		else if (flB.offSince < 0)
			flB.offSince = ai.frame;
		else if (ai.frame - flB.offSince >= FL_OFF_S * SECOND)
			FlRelease(uint(flI), "other sea");
	}
}

// stock-held ships in our sea that no election has handed us (the ones already out when the patch starts, or given back)
void FlTakeReady()
{
	for (uint flI = 0; flI < gCombatId.length(); ++flI) {
		const int flId = gCombatId[flI];
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(flId));
		if ((flU is null) || (flU.circuitDef is null) || (FlKindOf(int(flU.circuitDef.id)) == 0))
			continue;
		if (FlHolds(flId) || !FlTakeOk(flU))
			continue;
		IUnitTask@ flT = flU.task;
		if ((flT !is null) && (flT.GetType() != Task::Type::IDLE) && (flT.GetType() != Task::Type::FIGHTER))
			continue;   // retreating or otherwise busy: later
		FlTakeUnit(flU, "ready");
	}
}

//------------------------------------------------------------------------------
// the figures
//------------------------------------------------------------------------------

// the metal and the middle of the main ships: not waiting, not sick; stragglers only when flAll (the middle is 0,0,0 when none)
float FlMainCentre(bool flAll, AIFloat3& out flC)
{
	float flM = 0.f, flX = 0.f, flZ = 0.f;
	for (uint flI = 0; flI < gFlU.length(); ++flI) {
		FlUnit@ flB = gFlU[flI];
		if ((flB.kind != FK_WAR) || flB.sick || flB.waiting || (flB.strag && !flAll))
			continue;
		flM += flB.cost;
		flX += flB.cost * flB.last.x;
		flZ += flB.cost * flB.last.z;
	}
	flC = AIFloat3(0.f, 0.f, 0.f);
	if (flM > 1.f)
		flC = AIFloat3(flX / flM, 0.f, flZ / flM);
	return flM;
}

void FlSum()
{
	gFlOwnM = 0.f;
	gFlMainM = 0.f;
	gFlLandM = 0.f;
	gFlNWar = 0;
	gFlNMain = 0;
	// apex-patch (local) 189 (review): a sick ship is not strength
	for (uint flI = 0; flI < gFlU.length(); ++flI) {
		FlUnit@ flB = gFlU[flI];
		if ((flB.kind != FK_WAR) || flB.sick)
			continue;
		++gFlNWar;
		gFlOwnM += flB.cost;
		if (flB.shells)
			gFlLandM += flB.cost;
	}
	// apex-patch (local) 189 (review): a main ship more than 2,000 from the middle for 60 s is a straggler (out of the middle and
	// the main figures, keeps its order) and is a main ship again within 1,000; if all would straggle none does
	AIFloat3 flC;
	if (FlMainCentre(false, flC) <= 1.f) {
		for (uint flJ = 0; flJ < gFlU.length(); ++flJ) {
			gFlU[flJ].strag = false;
			gFlU[flJ].farSince = -1;
		}
	}
	if (FlMainCentre(false, flC) > 1.f) {
		for (uint flK = 0; flK < gFlU.length(); ++flK) {
			FlUnit@ flS = gFlU[flK];
			if ((flS.kind != FK_WAR) || flS.sick || flS.waiting) {
				flS.strag = false;
				flS.farSince = -1;
				continue;
			}
			const float flFar = flS.last.distance2D(flC);
			if (flS.strag) {
				if (flFar <= FL_STRAG_BACK) {
					flS.strag = false;
					flS.farSince = -1;
				}
			} else if (flFar > FL_STRAG_R) {
				if (flS.farSince < 0) {
					flS.farSince = ai.frame;
				} else if (ai.frame - flS.farSince >= FL_STRAG_S * SECOND) {
					flS.strag = true;
					FlNote("straggler u=" + flS.id + " far=" + int(flFar));
				}
			} else {
				flS.farSince = -1;
			}
		}
	}
	gFlMainM = FlMainCentre(false, flC);
	gFlMidOk = (gFlMainM > 1.f);
	if (gFlMidOk)
		gFlMid = flC;
	for (uint flL = 0; flL < gFlU.length(); ++flL)
		if ((gFlU[flL].kind == FK_WAR) && !gFlU[flL].sick && !gFlU[flL].waiting && !gFlU[flL].strag)
			++gFlNMain;
}

// enemy ships, shipyards, buildings on the water and guns we know of, in our sea
// apex-patch (local) 189 (review): the places the fleet works at; a gun that cannot reach one of them (its reach plus 800) is not kept,
// so the 600-gun cap no longer drops near guns in registry order
void FlRelBuild()
{
	gFlRelPos.resize(0);
	if (gFlMidOk)
		gFlRelPos.insertLast(gFlMid);
	if (gFlPlaceOk)
		gFlRelPos.insertLast(gFlPlace);
	if (gFlStOk && (gFlPhase == FP_BOMB))
		gFlRelPos.insertLast(gFlSt);
	for (uint flI = 0; (flI < gFlYardPos.length()) && (flI < 4); ++flI)
		gFlRelPos.insertLast(gFlYardPos[flI]);
	if (gFlToOk)
		gFlRelPos.insertLast(gFlTo);
	for (uint flJ = 0; (flJ < gFzCandPos.length()) && (flJ < 4); ++flJ)   // where the rez subs work
		gFlRelPos.insertLast(gFzCandPos[flJ]);
	for (uint flK = 0; (flK < gFlClPos.length()) && (flK < 4); ++flK)   // where the bombard targets are
		gFlRelPos.insertLast(gFlClPos[flK]);
	if (gFlRelPos.length() == 0)
		gFlRelPos.insertLast(gFlAnchor);
}

bool FlGunRel(const AIFloat3& in flP, float flRng)
{
	const float flR = flRng + FL_GUN_PAD;
	for (uint flI = 0; flI < gFlRelPos.length(); ++flI)
		if (gFlRelPos[flI].distance2D(flP) <= flR)
			return true;
	return false;
}

// apex-patch (local) 189 (review): the registry pass, every FL_REG_S (at once when the sea changed, in 2 s again when a sea test was
// left): the enemy's shipyards, other buildings on the water and static guns. Its mobile units come from the enemy memory
// every tick (FlEnemyStep), so the whole registry is copied once in six seconds, not every two.
void FlRegistryStep()
{
	if ((gFlRegVer == gFlSeaVer) && (ai.frame < gFlRegAt))
		return;
	gFlRegVer = gFlSeaVer;
	gFlRegAt = ai.frame + (FL_REG_S + ai.teamId % 3) * SECOND;
	gFlEyPos.resize(0);
	gFlEbPos.resize(0);
	gFlSgDef.resize(0);
	gFlSgPos.resize(0);
	gFlRegUnk = 0;
	const int flTotal = aiEnemyMgr.GetEnemyUnitTotal();
	if (flTotal <= 0)
		return;
	const array<float>@ flSl = aiEnemyMgr.GetEnemyUnitsSlice(0, flTotal);
	const int flGot = (flSl is null) ? 0 : int(flSl.length()) / 7;
	for (int flK = 0; flK < flGot; ++flK) {
		const uint flB = uint(flK) * 7;
		const int flD = int(flSl[flB + 1]);
		if (!Catalog::ValidId(flD) || Catalog::gMobile[flD])
			continue;
		const int flLos = int(flSl[flB + 2]);
		if ((flLos < 0) || ((flLos & (8 | 32 | 64)) != 0))
			continue;
		const bool flArmed = (Catalog::gPower[flD] > 1.f) && !Catalog::gFlyer[flD] && (Catalog::gMaxRange[flD] > 0.f)
			&& !FlAaOnly(flD);
		const int flSk = FlStructKind(flD);
		if (!flArmed && (flSk == 0))
			continue;
		const AIFloat3 flP(flSl[flB + 3], 0.f, flSl[flB + 4]);
		if (!OnMap(flP) || (((flLos & 1) == 0) && ai.IsPosInLos(flP)))
			continue;
		if (flArmed && (gFlSgDef.length() < 400) && FlGunRel(flP, Catalog::gMaxRange[flD])) {
			gFlSgDef.insertLast(flD);
			gFlSgPos.insertLast(flP);
		}
		if (flSk == 0)
			continue;
		if ((flSk == 3) && (ai.GetElevationAt(flP) >= -3.f))
			continue;
		const int flSea = FlSeaOf(flP);
		if (flSea == 0) {
			++gFlRegUnk;
			continue;
		}
		if (flSea != 1)
			continue;
		if (flSk == 2)
			gFlEyPos.insertLast(flP);
		else if (gFlEbPos.length() < 200)
			gFlEbPos.insertLast(flP);
	}
	if (gFlRegUnk > 0)
		gFlRegAt = ai.frame + 2 * SECOND;
}

void FlEnemyStep()
{
	gFlEsId.resize(0);
	gFlEsDef.resize(0);
	gFlEsPos.resize(0);
	gFlEsM = 0.f;
	gFlUnk = 0;
	FlRelBuild();
	FlRegistryStep();
	gFlGnDef = gFlSgDef;
	gFlGnPos = gFlSgPos;
	// ships and mobile guns, seen or remembered: the enemy memory has them by unit. A ship not live for 120 s is dropped, and one
	// whose remembered spot was seen empty is ignored until it is live again (so it does not count again each time that sight lapses)
	for (uint flS = 0; flS < gFmId.length(); ++flS) {
		const int flId = gFmId[flS];
		const int flD = gFmDef[flS];
		if ((flId < 0) || (flD <= 0) || !Catalog::ValidId(flD))
			continue;
		const AIFloat3 flP = gFmPos[flS];
		if (!OnMap(flP))
			continue;
		if (gFmLive[flS]) {
			if ((flId < int(gFlEsEmpty.length())) && gFlEsEmpty[uint(flId)])
				gFlEsEmpty[uint(flId)] = false;
		} else {
			if (ai.frame - gFmSeen[flS] > FL_GHOST_S * SECOND)
				continue;
			if ((flId < int(gFlEsEmpty.length())) && gFlEsEmpty[uint(flId)])
				continue;
			if (ai.IsPosInLos(flP)) {
				if (flId >= int(gFlEsEmpty.length()))
					gFlEsEmpty.resize(uint(flId + 1));
				gFlEsEmpty[uint(flId)] = true;
				continue;
			}
		}
		const float flRng = Catalog::gMaxRange[flD];
		if ((flRng > 0.f) && (Catalog::gPower[flD] > 1.f) && !Catalog::gFlyer[flD] && !FlAaOnly(flD)
			&& (gFlGnDef.length() < 600) && FlGunRel(flP, flRng))
		{
			gFlGnDef.insertLast(flD);
			gFlGnPos.insertLast(flP);
		}
		if (FlKindOf(flD) != FK_WAR)
			continue;
		const int flSea = FlSeaOf(flP);
		if (flSea == 0) {
			++gFlUnk;
			continue;
		}
		if (flSea != 1)
			continue;
		gFlEsId.insertLast(flId);
		gFlEsDef.insertLast(flD);
		gFlEsPos.insertLast(flP);
		gFlEsM += Catalog::gCostM[flD];
	}
	FlHeavy();
	gFlUnk += gFlRegUnk;
}

// the heaviest group of enemy ships: 640-elmo bins, the best bin's metal-weighted middle
void FlHeavy()
{
	gFlEsHeavyOk = false;
	array<int> flBk;
	array<float> flBm;
	array<float> flBx;
	array<float> flBz;
	for (uint flI = 0; flI < gFlEsPos.length(); ++flI) {
		const AIFloat3 flP = gFlEsPos[flI];
		const int flKey = int(flP.x / 640.f) * 64 + int(flP.z / 640.f);
		const float flM = Catalog::gCostM[gFlEsDef[flI]];
		int flAt = flBk.find(flKey);
		if (flAt < 0) {
			flBk.insertLast(flKey);
			flBm.insertLast(0.f);
			flBx.insertLast(0.f);
			flBz.insertLast(0.f);
			flAt = int(flBk.length()) - 1;
		}
		const uint flA = uint(flAt);
		flBm[flA] += flM;
		flBx[flA] += flM * flP.x;
		flBz[flA] += flM * flP.z;
	}
	int flBest = -1;
	for (uint flJ = 0; flJ < flBm.length(); ++flJ)
		if ((flBest < 0) || (flBm[flJ] > flBm[uint(flBest)]))
			flBest = int(flJ);
	if ((flBest >= 0) && (flBm[uint(flBest)] > 0.f)) {
		const uint flU = uint(flBest);
		gFlEsHeavy = AIFloat3(flBx[flU] / flBm[flU], 0.f, flBz[flU] / flBm[flU]);
		gFlEsHeavyOk = true;
	}
}

// the enemy ship metal within flR of a place, and the middle of it
float FlThreatNear(const AIFloat3& in flP, float flR, AIFloat3& out flC)
{
	flC = flP;
	float flS = 0.f, flX = 0.f, flZ = 0.f;
	for (uint flI = 0; flI < gFlEsPos.length(); ++flI) {
		if (gFlEsPos[flI].distance2D(flP) > flR)
			continue;
		const float flM = Catalog::gCostM[gFlEsDef[flI]];
		flS += flM;
		flX += flM * gFlEsPos[flI].x;
		flZ += flM * gFlEsPos[flI].z;
	}
	if (flS > 0.f)
		flC = AIFloat3(flX / flS, 0.f, flZ / flS);
	return flS;
}

// our yards in the sea (every 10 s) and the defend place: 600 out to sea before the yard nearest the enemy side
void FlPlaceStep()
{
	if (gFlPlaceOk && (ai.frame < gFlPlaceAt))
		return;
	gFlPlaceAt = ai.frame + 10 * SECOND;
	gFlYardPos.resize(0);
	for (uint flI = 0; flI < Factory::gFacUnits.length(); ++flI) {
		CCircuitUnit@ flF = Factory::gFacUnits[flI];
		if ((flF is null) || (flF.circuitDef is null) || (Market::PlantClass(int(flF.circuitDef.id)) != Market::PC_WATER))
			continue;
		const AIFloat3 flP = flF.GetPos(ai.frame);
		if (OnMap(flP) && (FlSeaOf(flP, true) == 1))
			gFlYardPos.insertLast(flP);
	}
	AIFloat3 flFoe = Front::FoeAnchor();
	if (gFlFarOk)
		flFoe = gFlFar;
	if (gFlYardPos.length() == 0) {
		// no shipyard left: it stands where the fleet is
		if (gFlMidOk) {
			gFlPlace = gFlMid;
			gFlPlaceOk = true;
			if (OnMap(flFoe))
				gFlDir = FlDirTo(gFlMid, flFoe);
		}
		return;
	}
	uint flBest = 0;
	float flBd = -1.f;
	// apex-patch (local) 222: a yard inside an outpost's area is not the defend place while another yard stands (it still counts for repair and alarms)
	bool flHomeY = false;
	for (uint flH = 0; flH < gFlYardPos.length(); ++flH) {
		if (!Market::OnvInOutpost(gFlYardPos[flH]))
			flHomeY = true;
	}
	for (uint flJ = 0; flJ < gFlYardPos.length(); ++flJ) {
		if (flHomeY && Market::OnvInOutpost(gFlYardPos[flJ]))
			continue;
		const float flD = OnMap(flFoe) ? gFlYardPos[flJ].distance2D(flFoe) : 0.f;
		if ((flBd < 0.f) || (flD < flBd)) {
			flBd = flD;
			flBest = flJ;
		}
	}
	const AIFloat3 flYard = gFlYardPos[flBest];
	AIFloat3 flDir = OnMap(flFoe) ? FlDirTo(flYard, flFoe) : gFlDir;
	AIFloat3 flPl = flYard + flDir * FL_PLACE_OUT;
	const int flNp = FlNearPt(flPl, 500.f, false);
	if (flNp >= 0)
		flPl = gFlPt[uint(flNp)];
	else if (!OnMap(flPl) || (ai.GetElevationAt(flPl) >= -2.f))
		flPl = flYard;
	if (!gFlPlaceOk || (flPl.distance2D(gFlPlace) > 200.f))
		gFlPlace = flPl;
	gFlPlaceOk = true;
	if (OnMap(flFoe))
		gFlDir = FlDirTo(gFlPlace, flFoe);
}

//------------------------------------------------------------------------------
// the decision
//------------------------------------------------------------------------------

// ours over theirs, and the state; every bot in the sea reads the same published numbers
void FlDecide()
{
	float flOurs = gFlOwnM;
	float flTheirs = gFlEsM;
	int flYards = int(gFlEyPos.length());
	int flMates = 0;
	bool flMateAtk = false;
	bool flMateGather = false;
	int flLead = ai.teamId;
	array<Id>@ flIds = ai.GetTeamIds();
	for (uint flI = 0; (flIds !is null) && (flI < flIds.length()); ++flI) {
		const int flT = int(flIds[flI]);
		if ((flT == ai.teamId) || !HopFresh(flT, TV_FLB, FL_FRESH_S))
			continue;
		const AIFloat3 flMp(ai.ReadTeamValue(flT, TV_FLX, -1.f), 0.f, ai.ReadTeamValue(flT, TV_FLZ, -1.f));
		if (!OnMap(flMp) || (FlSeaOf(flMp, true) != 1))
			continue;
		++flMates;
		const int flSt = int(ai.ReadTeamValue(flT, TV_FLS, 0.f) + 0.5f);
		// apex-patch (local) 189 (review): a teammate called home (alarm) cannot join an attack: its metal is not counted
		if (flSt != FLS_ALARM)
			flOurs += ai.ReadTeamValue(flT, TV_FLM, 0.f);
		const float flTe = ai.ReadTeamValue(flT, TV_FLE, 0.f);
		if (flTe > flTheirs)
			flTheirs = flTe;
		const int flYy = int(ai.ReadTeamValue(flT, TV_FLY, 0.f) + 0.5f);
		if (flYy > flYards)
			flYards = flYy;
		if ((flSt == FLS_GATHER) || (flSt == FLS_ATTACK)) {
			flMateAtk = true;
			if (flT < flLead)
				flLead = flT;
			if (flSt == FLS_GATHER)
				flMateGather = true;
		}
	}
	gFlOurs = flOurs;
	gFlTheirs = flTheirs;
	gFlMates = flMates;
	gFlYardsN = flYards;
	const float flRatio = (flTheirs > 1.f) ? (flOurs / flTheirs) : 1000.f;
	const bool flNoFoe = (flTheirs <= 1.f) && (flYards == 0);
	const int flOldPhase = gFlPhase;
	FlSweepStep(!flNoFoe);
	FlAlarmStep();
	// won: no shipyard known and the enemy ships under a quarter of ours, the sea seen; lost again at half or a yard
	if (gFlWon) {
		if ((flYards > 0) || (flTheirs > FL_LOST_ABOVE * flOurs) || (gFlOwnM <= 1.f)) {
			gFlWon = false;
			AiLog(Factory::T() + "apex: fleet-lost t=" + ai.teamId + " ours=" + int(flOurs) + " theirs=" + int(flTheirs)
				+ " yards=" + flYards);
		}
	} else if ((gFlUnk == 0) && (gFlOwnM > 1.f) && (flYards == 0) && (flTheirs < FL_WON_BELOW * flOurs)
		&& ((gFlSeenShare >= FL_SEEN_MIN) || gFlSwept))   // apex-patch (local) 189 (review): or the sweep of the sea is done
	{
		gFlWon = true;
		AiLog(Factory::T() + "apex: fleet-won t=" + ai.teamId + " ours=" + int(flOurs) + " theirs=" + int(flTheirs)
			+ " seen=" + formatFloat(gFlSeenShare, "", 0, 2) + " swept=" + (gFlSwept ? 1 : 0));
	}
	// attack at 1.0 for 10 s, keep it to 0.8, follow a teammate between 0.8 and 1.0
	bool flAttack = false;
	if (gFlOwnM > 1.f) {
		if (flRatio >= FL_ATTACK_AT) {
			if (gFlSureAt < 0)
				gFlSureAt = ai.frame;
		} else {
			gFlSureAt = -1;
		}
		if (gFlAtk)
			flAttack = (flRatio >= FL_BACK_AT);
		else if ((gFlSureAt >= 0) && (ai.frame - gFlSureAt >= FL_SURE_S * SECOND))
			flAttack = true;
		else if ((flRatio >= FL_BACK_AT) && flMateAtk)
			flAttack = true;
	} else {
		gFlSureAt = -1;
	}
	// look first: no enemy known and little of the sea seen, the fastest ship sails toward the enemy side, the decision waits
	gFlLooking = false;
	if (flAttack && !gFlAtk && !gFlWon && !gFlAlarm && flNoFoe && (gFlSeenShare < FL_SEEN_MIN) && !gFlSwept
		&& (ai.frame - gFlLookDoneAt > FL_LOOK_AGAIN_S * SECOND))
	{
		if (gFlLookAt < 0) {
			gFlLookAt = ai.frame;
			AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=look seen=" + formatFloat(gFlSeenShare, "", 0, 2));
		}
		if (ai.frame - gFlLookAt >= FL_LOOK_S * SECOND) {
			gFlLookDoneAt = ai.frame;
			gFlLookAt = -1;
		} else {
			flAttack = false;
			gFlLooking = true;
		}
	} else if (gFlLookAt >= 0) {
		gFlLookDoneAt = ai.frame;
		gFlLookAt = -1;
	}
	// apex-patch (local) 189 (review): with no enemy known (the ratio reads 1000) a fleet does not start out until it has 3 warships;
	// the look-first scout above may still go, and so may a small fleet whose allies here make it three times its own weight
	if (flAttack && !gFlAtk && flNoFoe && (gFlNWar < FL_FIRST_N) && (gFlOurs < float(FL_FIRST_N) * gFlOwnM))
		flAttack = false;
	int flNew = gFlPhase;
	if (gFlAlarm) {
		flNew = FP_ALARM;
		gFlAtk = false;
	} else if (gFlWon) {
		flNew = FP_BOMB;
		gFlAtk = false;
	} else if (flAttack) {
		if (!gFlAtk) {
			gFlAtk = true;
			flNew = FP_GATHER;
			gFlGatherAt = ai.frame;
			gFlWaitAt = -1;
		} else if (gFlPhase == FP_GATHER) {
			float flNear = 0.f;
			for (uint flJ = 0; flJ < gFlU.length(); ++flJ) {
				FlUnit@ flB = gFlU[flJ];
				if ((flB.kind == FK_WAR) && !flB.waiting && !flB.sick && !flB.strag && gFlPlaceOk
					&& (flB.last.distance2D(gFlPlace) <= FL_GATHER_R))
					flNear += flB.cost;
			}
			if (!gFlPlaceOk || (gFlMainM <= 1.f) || (flNear >= FL_GATHER_SHARE * gFlMainM)
				|| (ai.frame - gFlGatherAt >= FL_GATHER_S * SECOND))
			{
				flNew = FP_WAIT;
				gFlWaitAt = ai.frame;
			}
		} else if (gFlPhase == FP_WAIT) {
			if (!(flMateGather && (ai.frame - gFlWaitAt < FL_MATE_WAIT_S * SECOND)))
				flNew = FP_SAIL;
		} else if (gFlPhase != FP_SAIL) {
			flNew = FP_GATHER;
			gFlGatherAt = ai.frame;
		}
	} else {
		gFlAtk = false;
		flNew = FP_DEFEND;
	}
	if (flNew != gFlPhase) {
		gFlPhase = flNew;
		if (flNew == FP_BOMB)
			FlBombEnter();
		FlLogLine("change");
	}
	if ((gFlPhase != flOldPhase) && (gFlPhase != FP_SAIL) && (gFlPhase != FP_BOMB))
		FlWaveAll();
	FlWaveStep();
	FlTargetStep(flLead);
}

void FlSweepReset()
{
	gFlSwept = false;
	gFlSweepFrom = -1;
	gFlTourPt = -1;
	gFlTourSkip.resize(0);
}

// apex-patch (local) 189 (review): with no enemy ship or yard known the sea is swept: while the fleet sails, it goes to the sea point
// nearest its middle that has not been seen since 3 min before the tour began, one after the other. The sea counts as swept when none is
// left, or after 10 min; an enemy ship or yard seen puts it all back.
void FlSweepStep(bool flFoe)
{
	if (flFoe) {
		if (gFlSwept || (gFlSweepFrom >= 0))
			FlSweepReset();
		return;
	}
	if (gFlSwept || !gFlPtBuilt || (gFlPt.length() == 0))
		return;
	if (gFlSweepFrom < 0) {
		if (gFlPhase != FP_SAIL)
			return;
		gFlSweepFrom = ai.frame;
		AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=sweep-begin seen=" + formatFloat(gFlSeenShare, "", 0, 2));
	}
	const int flCut = gFlSweepFrom - FL_SEEN_S * SECOND;
	if (gFlTourPt >= 0) {
		if ((uint(gFlTourPt) >= gFlPt.length()) || (gFlPtSeen[uint(gFlTourPt)] >= flCut)) {
			gFlTourPt = -1;
		} else if ((ai.frame - gFlTourAt >= FL_TOUR_LEG_S * SECOND)
			|| (FlDanger(gFlPt[uint(gFlTourPt)]) > FL_DANGER * gFlOwnM)) {   // it takes too long, or known guns that outweigh half the fleet reach it
			gFlTourSkip.insertLast(gFlTourPt);
			gFlTourPt = -1;
		}
	}
	if (gFlTourPt < 0) {
		const AIFloat3 flFrom = gFlMidOk ? gFlMid : (gFlPlaceOk ? gFlPlace : gFlAnchor);
		int flBest = -1;
		float flBd = 0.f;
		for (uint flI = 0; flI < gFlPt.length(); ++flI) {
			if ((gFlPtSeen[flI] >= flCut) || (gFlTourSkip.find(int(flI)) >= 0))
				continue;
			const float flD = gFlPt[flI].distance2D(flFrom);
			if ((flBest < 0) || (flD < flBd)) {
				flBd = flD;
				flBest = int(flI);
			}
		}
		if (flBest >= 0) {
			gFlTourPt = flBest;
			gFlTourAt = ai.frame;
		} else {
			gFlSwept = true;
			AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=sweep-done seen=" + formatFloat(gFlSeenShare, "", 0, 2)
				+ " skipped=" + gFlTourSkip.length());
		}
	}
	if (!gFlSwept && (ai.frame - gFlSweepFrom >= FL_SWEEP_CAP_S * SECOND)) {
		gFlSwept = true;
		gFlTourPt = -1;
		AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " ev=sweep-cap seen=" + formatFloat(gFlSeenShare, "", 0, 2));
	}
}

// the home alarm: enemy ships of a quarter of the fleet within 2,000 of one of our yards; over when under a tenth is left
void FlAlarmStep()
{
	float flWorst = 0.f;
	AIFloat3 flWc;
	for (uint flI = 0; flI < gFlYardPos.length(); ++flI) {
		AIFloat3 flC;
		const float flS = FlThreatNear(gFlYardPos[flI], FL_ALARM_R, flC);
		if (flS > flWorst) {
			flWorst = flS;
			flWc = flC;
		}
	}
	if (!gFlAlarm) {
		// apex-patch (local) 189 (review): a metal floor (one small ship does not pull the fleet home), and a hold after an alarm ends
		const float flBar = (FL_ALARM_ON * gFlOwnM > FL_ALARM_MIN) ? (FL_ALARM_ON * gFlOwnM) : FL_ALARM_MIN;
		if ((ai.frame >= gFlAlarmHoldTo) && (gFlOwnM > 1.f) && (flWorst >= flBar)) {
			gFlAlarm = true;
			gFlAlarmAt = flWc;
			AiLog(Factory::T() + "apex: fleet-alarm t=" + ai.teamId + " on enemy=" + int(flWorst) + " own=" + int(gFlOwnM)
				+ " at=" + int(flWc.x) + "," + int(flWc.z));
		}
		return;
	}
	if ((flWorst < FL_ALARM_OFF * gFlOwnM) || (gFlOwnM <= 1.f)) {
		gFlAlarm = false;
		gFlAlarmHoldTo = ai.frame + FL_ALARM_HOLD_S * SECOND;
		AiLog(Factory::T() + "apex: fleet-alarm t=" + ai.teamId + " off enemy=" + int(flWorst) + " own=" + int(gFlOwnM));
		return;
	}
	if (flWorst > 0.f)
		gFlAlarmAt = flWc;
}

// ships that came while the fleet is out wait at the defend place for their wave
void FlWaveAll()
{
	for (uint flI = 0; flI < gFlU.length(); ++flI)
		gFlU[flI].waiting = false;
}

void FlWaveStep()
{
	if ((gFlPhase != FP_SAIL) && (gFlPhase != FP_BOMB))
		return;
	float flW = 0.f;
	int flN = 0;
	for (uint flI = 0; flI < gFlU.length(); ++flI) {
		if (gFlU[flI].waiting) {
			++flN;
			flW += gFlU[flI].cost;
		}
	}
	if (flN == 0)
		return;
	if ((gFlNMain > 0) && (flN < FL_WAVE_N) && (flW < FL_WAVE_SHARE * gFlMainM))
		return;
	FlWaveAll();
	++gFlWaves;
	AiLog(Factory::T() + "apex: fleet-wave t=" + ai.teamId + " n=" + flN + " m=" + int(flW) + " main=" + int(gFlMainM));
}

// where the fleet sails: the lowest-numbered attacking bot of the sea chooses, the others use its choice
void FlTargetStep(int flLead)
{
	gFlOwnTOk = false;
	if (gFlEsHeavyOk) {
		gFlOwnT = gFlEsHeavy;
		gFlOwnTOk = true;
	} else {
		const AIFloat3 flFrom = gFlMidOk ? gFlMid : gFlPlace;
		float flBd = -1.f;
		for (uint flI = 0; flI < gFlEyPos.length(); ++flI) {
			const float flD = gFlEyPos[flI].distance2D(flFrom);
			if ((flBd < 0.f) || (flD < flBd)) {
				flBd = flD;
				gFlOwnT = gFlEyPos[flI];
				gFlOwnTOk = true;
			}
		}
		if (!gFlOwnTOk) {
			for (uint flJ = 0; flJ < gFlEbPos.length(); ++flJ) {
				const float flD = gFlEbPos[flJ].distance2D(flFrom);
				if ((flBd < 0.f) || (flD < flBd)) {
					flBd = flD;
					gFlOwnT = gFlEbPos[flJ];
					gFlOwnTOk = true;
				}
			}
		}
		if (!gFlOwnTOk && (gFlTourPt >= 0) && (uint(gFlTourPt) < gFlPt.length())) {   // 189 (review): the sweep's next sea point
			gFlOwnT = gFlPt[uint(gFlTourPt)];
			gFlOwnTOk = true;
		}
		if (!gFlOwnTOk && gFlFarOk) {
			gFlOwnT = gFlFar;
			gFlOwnTOk = true;
		}
	}
	gFlTo = gFlOwnT;
	gFlToOk = gFlOwnTOk;
	if ((flLead != ai.teamId) && HopFresh(flLead, TV_FLTF, 10)) {
		const AIFloat3 flLp(ai.ReadTeamValue(flLead, TV_FLTX, -1.f), 0.f, ai.ReadTeamValue(flLead, TV_FLTZ, -1.f));
		if (OnMap(flLp)) {
			gFlTo = flLp;
			gFlToOk = true;
		}
	}
}

//------------------------------------------------------------------------------
// orders
//------------------------------------------------------------------------------

// a place in a block of rows, 150 apart: row 0 in front (toward flDir), the long guns at the back
AIFloat3 FlSpot(uint flI, uint flN, const AIFloat3& in flC, const AIFloat3& in flDir)
{
	const uint flCols = uint(sqrt(float(flN))) + 1;
	const uint flRow = flI / flCols;
	const uint flCol = flI % flCols;
	const AIFloat3 flSide(-flDir.z, 0.f, flDir.x);
	const float flOff = float(flCol) - 0.5f * float(flCols - 1);
	AIFloat3 flP = flC + flSide * (flOff * FL_SPACING) - flDir * (float(flRow) * FL_SPACING);
	if (!OnMap(flP) || (ai.GetElevationAt(flP) > -2.f))
		flP = flC;
	return flP;
}

void FlGive(FlUnit@ flB, CCircuitUnit@ flU, int flKind, const AIFloat3& in flTo, int flTid)
{
	bool flSend = (flB.ordKind != flKind) || (flB.ordTid != flTid) || (flB.ordAt.distance2D(flTo) > 200.f);
	if (!flSend && (flKind != 5) && (flKind != 3) && (flKind != 4) && (ai.frame - flB.ordFrame >= 6 * SECOND)
		&& (flU.CmdQueueSize() == 0) && (flB.last.distance2D(flTo) > 250.f))
		flSend = true;
	if (!flSend && ((flKind == 3) || (flKind == 4)) && (ai.frame - flB.ordFrame >= 6 * SECOND) && (flU.CmdQueueSize() == 0))
		flSend = true;   // the engine dropped the order to fire: once more
	if (!flSend)
		return;
	AIFloat3 flT = flTo;
	flT.y = ai.GetElevationAt(flT);
	if (flKind == 1)
		flU.CmdMoveTo(flT);
	else if (flKind == 2)
		flU.CmdFightTo(flT);
	else if (flKind == 3) {
		if (!flU.CmdAttackEnemy(flTid))
			flU.CmdAttackGround(flT);
	} else if (flKind == 4)
		flU.CmdAttackGround(flT);
	else if (flKind == 5)
		flU.CmdStop();
	flB.ordKind = flKind;
	flB.ordTid = flTid;
	flB.ordAt = flTo;
	flB.ordFrame = ai.frame;
}

// the nearest of our yards, to a place
bool FlYardNear(const AIFloat3& in flP, AIFloat3& out flY)
{
	flY = flP;
	float flBd = -1.f;
	for (uint flI = 0; flI < gFlYardPos.length(); ++flI) {
		const float flD = gFlYardPos[flI].distance2D(flP);
		if ((flBd < 0.f) || (flD < flBd)) {
			flBd = flD;
			flY = gFlYardPos[flI];
		}
	}
	return flBd >= 0.f;
}

// apex-patch (local) 189 (review): where a sick ship stands: 400 off the yard toward the defend place (not on the yard's exit), spread
AIFloat3 FlSickSpot(uint flI, uint flN, const AIFloat3& in flY)
{
	const AIFloat3 flDir = gFlPlaceOk ? FlDirTo(flY, gFlPlace) : gFlDir;
	AIFloat3 flC = flY + flDir * FL_SICK_OFF;
	const int flNp = FlNearPt(flC, 600.f, false);
	if (flNp >= 0)
		flC = gFlPt[uint(flNp)];
	return FlSpot(flI, flN, flC, flDir);
}

// is an enemy ship or yard within a ship's reach of it
bool FlFoeInReach(const AIFloat3& in flP, float flR)
{
	for (uint flI = 0; flI < gFlEsPos.length(); ++flI)
		if (gFlEsPos[flI].distance2D(flP) <= flR)
			return true;
	for (uint flJ = 0; flJ < gFlEyPos.length(); ++flJ)
		if (gFlEyPos[flJ].distance2D(flP) <= flR)
			return true;
	return false;
}

void FlOrders()
{
	FlPlaceStep();
	gFlOrdMain.resize(0);
	gFlOrdWait.resize(0);
	gFlOrdFol.resize(0);
	gFlOrdSick.resize(0);
	for (uint flI = 0; flI < gFlU.length(); ++flI) {
		FlUnit@ flB = gFlU[flI];
		// a ship under 35% goes to a yard and returns at 80%. apex-patch (local) 189 (review): nothing there repairs a ship but a
		// resurrection sub, so it also returns when its health has not risen for 60 s at the yard, or when no yard is left; a
		// ship returned that way goes sick again only if it falls 0.1 lower still
		if (flB.sick) {
			if (flB.hp > flB.hpMark + 0.005f) {
				flB.hpMark = flB.hp;
				flB.riseAt = ai.frame;
			}
			AIFloat3 flYn;
			const bool flAtYard = FlYardNear(flB.last, flYn) && (flB.last.distance2D(flYn) <= FL_SICK_NEAR);
			if (!flAtYard)
				flB.riseAt = ai.frame;   // the minute counts from the ship's arrival
			if (flB.hp >= FL_WELL) {
				flB.sick = false;
				flB.sickBar = FL_SICK;
			} else if ((gFlYardPos.length() == 0) || (ai.frame - flB.riseAt >= FL_SICK_STAY_S * SECOND)) {
				flB.sick = false;
				flB.sickBar = ((flB.hp - 0.1f) > 0.f) ? (((flB.hp - 0.1f) < FL_SICK) ? (flB.hp - 0.1f) : FL_SICK) : 0.f;
				FlNote("sick-back u=" + flB.id + " hp=" + int(flB.hp * 100.f));
			}
		} else if ((flB.hp < flB.sickBar) && (gFlYardPos.length() > 0)) {
			flB.sick = true;
			flB.hpMark = flB.hp;
			flB.riseAt = ai.frame;
		} else if (flB.hp >= FL_WELL) {
			flB.sickBar = FL_SICK;
		}
		if (flB.sick) {
			gFlOrdSick.insertLast(flI);
		} else if (flB.kind == FK_FOL) {
			gFlOrdFol.insertLast(flI);
		} else if (flB.waiting) {
			gFlOrdWait.insertLast(flI);
		} else {
			uint flAt = 0;
			while ((flAt < gFlOrdMain.length()) && (gFlU[gFlOrdMain[flAt]].rng <= flB.rng))
				++flAt;
			gFlOrdMain.insertAt(flAt, flI);
		}
	}
	const AIFloat3 flBase = gFlPlaceOk ? gFlPlace : (gFlMidOk ? gFlMid : gFlAnchor);
	AIFloat3 flSailDir = gFlDir;
	if (gFlMidOk && gFlToOk && ((gFlPhase == FP_SAIL) || (gFlPhase == FP_WAIT)))
		flSailDir = FlDirTo(gFlMid, gFlTo);
	// the sick
	for (uint flS = 0; flS < gFlOrdSick.length(); ++flS) {
		FlUnit@ flB = gFlU[gFlOrdSick[flS]];
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
		AIFloat3 flY;
		if ((flU !is null) && FlYardNear(flB.last, flY))
			FlGive(flB, flU, 1, FlSickSpot(flS, uint(gFlOrdSick.length()), flY), -1);
	}
	// the new ships that wait for their wave
	for (uint flW = 0; flW < gFlOrdWait.length(); ++flW) {
		FlUnit@ flB = gFlU[gFlOrdWait[flW]];
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
		if (flU !is null)
			FlGive(flB, flU, 1, FlSpot(flW, gFlOrdWait.length(), flBase - gFlDir * 300.f, gFlDir), -1);
	}
	// the followers sail at the fleet's middle
	AIFloat3 flFolMid = flBase;
	if (gFlMidOk)
		flFolMid = gFlMid;
	const AIFloat3 flFolAt = flFolMid - flSailDir * 300.f;
	for (uint flF = 0; flF < gFlOrdFol.length(); ++flF) {
		FlUnit@ flB = gFlU[gFlOrdFol[flF]];
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
		if (flU !is null)
			FlGive(flB, flU, 1, FlSpot(flF, gFlOrdFol.length(), flFolAt, flSailDir), -1);
	}
	if (gFlPhase == FP_BOMB) {
		FlBombOrders(flBase);
		return;
	}
	const uint flNm = gFlOrdMain.length();
	if (flNm == 0)
		return;
	// the scout of the look: the fastest ship sails toward the enemy side
	int flScout = -1;
	if (gFlLooking && gFlFarOk) {
		float flBs = -1.f;
		for (uint flK = 0; flK < flNm; ++flK) {
			const float flSp = Catalog::gSpeed[gFlU[gFlOrdMain[flK]].def];
			if (flSp > flBs) {
				flBs = flSp;
				flScout = int(flK);
			}
		}
	}
	AIFloat3 flFoeAt;
	bool flFoe = false;
	if (gFlPhase == FP_ALARM) {
		flFoeAt = gFlAlarmAt;
		flFoe = true;
	} else if ((gFlPhase != FP_SAIL) && gFlPlaceOk) {
		flFoe = FlThreatNear(gFlPlace, FL_DEF_FIGHT, flFoeAt) > 0.f;
	}
	for (uint flR = 0; flR < flNm; ++flR) {
		FlUnit@ flB = gFlU[gFlOrdMain[flR]];
		CCircuitUnit@ flU = ai.GetTeamUnit(Id(flB.id));
		if (flU is null)
			continue;
		if (int(flR) == flScout) {
			FlGive(flB, flU, 1, gFlFar, -1);
			continue;
		}
		if (flFoe) {
			FlGive(flB, flU, 2, flFoeAt, -1);
		} else if (gFlPhase == FP_SAIL) {
			if (!gFlToOk) {
				FlGive(flB, flU, 1, FlSpot(flR, flNm, flBase, gFlDir), -1);
				continue;
			}
			// a ship far ahead of the middle waits for it, unless an enemy is in its reach; nobody waits for one behind
			bool flWait = false;
			if (gFlMidOk) {
				const AIFloat3 flDv = FlDirTo(gFlMid, gFlTo);
				const float flAhead = (flB.last.x - gFlMid.x) * flDv.x + (flB.last.z - gFlMid.z) * flDv.z;
				flWait = (flAhead > ((flB.ordKind == 5) ? FL_AHEAD_BACK : FL_AHEAD)) && !FlFoeInReach(flB.last, flB.rng);
			}
			// apex-patch (local) 189 (review): one ship waits ahead for 40 s at most, then sails on for a minute
			if (flWait && (ai.frame < flB.waitFreeTo)) {
				flWait = false;
			} else if (flWait) {
				if (flB.waitSince < 0) {
					flB.waitSince = ai.frame;
				} else if (ai.frame - flB.waitSince >= FL_WAIT_MAX_S * SECOND) {
					flWait = false;
					flB.waitFreeTo = ai.frame + 60 * SECOND;
					flB.waitSince = -1;
				}
			} else {
				flB.waitSince = -1;
			}
			if (flWait)
				FlGive(flB, flU, 5, flB.last, -1);
			else
				FlGive(flB, flU, 2, gFlTo, -1);
		} else {
			// defend, gather, wait: stand in rows before the yards
			FlGive(flB, flU, 1, FlSpot(flR, flNm, flBase, gFlDir), -1);
		}
	}
}

//------------------------------------------------------------------------------
// publish, log, tick
//------------------------------------------------------------------------------

void FlPublishOff()
{
	if (gFlPubOff)
		return;
	gFlPubOff = true;
	ai.PublishTeamValue(TV_FLB, -1.f);
}

// apex-patch (local) 277 (spec docs/superpowers/specs/2026-12-22-apex-sea-front-design.md section 11; user 2026-12-23: "sea front
// should be pointing at the closest, enemy sea fleet next to its base"). Among the enemy warships known in this seat's sea
// (gFlEsPos: seen, or remembered up to FL_GHOST_S), each ship's group is the ships within FL_FRONT_R of it, ships at the map origin skipped; a group
// of at least FL_ALARM_MIN metal counts as a fleet, and the fleet whose metal-weighted middle is nearest home is the front.
// ACCEPTED: enemy ships under FL_ALARM_MIN in every group leave the front at our own fleet's place (265), as one stray boat should.
const float FL_FRONT_R = 800.f;    // ships this near each other are one fleet for the sea front
int gFlFrontBy = -1;               // the last front source logged: 1 an enemy fleet, 0 our own fleet's place, -1 not yet
// some remembered enemy ships carry the map origin as their place (seen in t277b: the front and 189's alarm both at 0,0); 277 skips them
bool FlOriginPos(const AIFloat3& in ffoP)
{
	return (ffoP.x < 1.f) && (ffoP.z < 1.f);
}
bool FlFoeFleetNear(AIFloat3& out ffnP)
{
	ffnP = Builder::gHomePos;
	if (!Builder::gHomeSet)
		return false;
	float ffnBest = -1.f;
	for (uint ffnI = 0; ffnI < gFlEsPos.length(); ++ffnI) {
		if (FlOriginPos(gFlEsPos[ffnI]))
			continue;
		float ffnM = 0.f, ffnX = 0.f, ffnZ = 0.f;
		for (uint ffnJ = 0; ffnJ < gFlEsPos.length(); ++ffnJ) {
			if (FlOriginPos(gFlEsPos[ffnJ]) || (gFlEsPos[ffnJ].distance2D(gFlEsPos[ffnI]) > FL_FRONT_R))
				continue;
			const float ffnS = Catalog::gCostM[gFlEsDef[ffnJ]];
			ffnM += ffnS;
			ffnX += ffnS * gFlEsPos[ffnJ].x;
			ffnZ += ffnS * gFlEsPos[ffnJ].z;
		}
		if (ffnM < FL_ALARM_MIN)
			continue;
		const AIFloat3 ffnC(ffnX / ffnM, 0.f, ffnZ / ffnM);
		const float ffnD = ffnC.distance2D(Builder::gHomePos);
		if ((ffnBest < 0.f) || (ffnD < ffnBest)) {
			ffnBest = ffnD;
			ffnP = ffnC;
		}
	}
	return ffnBest >= 0.f;
}
void FlFrontNote(int ffnBy)
{
	if (ffnBy == gFlFrontBy)
		return;
	gFlFrontBy = ffnBy;
	AiLog(Factory::T() + "apex: sea-front-by t=" + ai.teamId + (ffnBy == 1 ? " foe" : " own") + " enemy-ships=" + gFlEsPos.length());
}

// apex-patch (local) 265: where this seat's war at sea stands, for its sea front: the alarm place, the main body's middle while
// it sails or bombards, else the defend place; false before the fleet has a place.
bool FlFrontPlace(AIFloat3& out ffpP)
{
	// apex-patch (local) 277: the nearest enemy fleet to home comes first; the 265 places below stand while none is known
	if ((ai.GetTunable("apex_sea_front_foe", TUNE_SEA_FRONT_FOE) > 0.f) && FlFoeFleetNear(ffpP)) {
		FlFrontNote(1);
		return true;
	}
	FlFrontNote(0);
	if (gFlAlarm && OnMap(gFlAlarmAt)) {
		ffpP = gFlAlarmAt;
		return true;
	}
	if (((gFlPhase == FP_SAIL) || (gFlPhase == FP_BOMB)) && gFlMidOk) {
		ffpP = gFlMid;
		return true;
	}
	if (gFlPlaceOk) {
		ffpP = gFlPlace;
		return true;
	}
	return false;
}

void FlPublish()
{
	gFlPubOff = false;
	ai.PublishTeamValue(TV_FLB, float(ai.frame));
	ai.PublishTeamValue(TV_FLX, gFlAnchor.x);
	ai.PublishTeamValue(TV_FLZ, gFlAnchor.z);
	ai.PublishTeamValue(TV_FLM, gFlOwnM);
	ai.PublishTeamValue(TV_FLE, gFlEsM);
	ai.PublishTeamValue(TV_FLY, float(gFlEyPos.length()));
	ai.PublishTeamValue(TV_FLS, float(FlCode()));
	ai.PublishTeamValue(TV_FLTX, gFlOwnTOk ? gFlOwnT.x : -1.f);
	ai.PublishTeamValue(TV_FLTZ, gFlOwnTOk ? gFlOwnT.z : -1.f);
	ai.PublishTeamValue(TV_FLTF, float(ai.frame));
}

void FlLogLine(const string &in flWhy)
{
	gFlLogAt = ai.frame + FL_LOG_S * SECOND;
	AiLog(Factory::T() + "apex: fleet t=" + ai.teamId + " sea=" + int(gFlAnchor.x) + "," + int(gFlAnchor.z)
		+ " state=" + FlPhaseName(gFlPhase) + " own=" + int(gFlOwnM) + " ours=" + int(gFlOurs) + " theirs=" + int(gFlTheirs)
		+ " seen=" + formatFloat(gFlSeenShare, "", 0, 2) + " mates=" + gFlMates
		+ " to=" + (gFlToOk ? ("" + int(gFlTo.x) + "," + int(gFlTo.z)) : "-") + " ships=" + gFlU.length()
		+ " lost=" + gFlLostN + " lostM=" + int(gFlLostM) + " why=" + flWhy);
}

// every safety net tick (2 s), after 172 and 184
void FlTick()
{
	if (!FlOn()) {
		FlReleaseAll("off");
		FlzOff();
		FlPublishOff();
		return;
	}
	gFlBudget = 14;
	FlAnchorTick();
	if (!gFlAnchorOk) {
		FlPublishOff();
		return;
	}
	FlPointsStep();
	FlForget();
	FlTakeReady();
	FlSum();
	FlEnemyStep();
	FlDecide();
	FlOrders();
	FlPublish();
	FlzTick();
	if (ai.frame >= gFlLogAt)
		FlLogLine("minute");
}

}  // namespace Military
