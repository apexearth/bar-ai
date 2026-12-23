namespace Military {

//------------------------------------------------------------------------------
// apex-patch (local) 204: LOCAL BREAKTHROUGHS (user 2026-12-20: "when apex tests army value against enemy, does it test it localised
// or across the whole front? in wide maps especially local breakthroughs could be very valuable"; spec
// docs/superpowers/specs/2026-12-20-apex-local-push-design.md). 172 decided for the whole team on all our ground army against all of
// theirs, and 191's one alarm held everyone. Now the hold points of the seats are fronts (D1), each seat publishes its finished
// ground army at each (D2), the deciding seat counts what the enemy has there (D3: foemem's units at the place they were last
// known, their armed turrets, and an equal share of the army we believe in but cannot place), picks each front's target (D4), and
// decides each front's attack (D5). A front's state, target and the front each seat takes part in are published; HopRead (172)
// puts them in place of the team's phase and target for a seat that attacks, so 172's orders, 184/202's heavies and the fleet follow
// them; a raid squad's units are taken the way 191 takes them (one list, gFalU, so never by the alarm and the attack both). The team
// attack takes the target of the best front (D6) and tests the army without the seats that answer an alarm (D7). Alarms are per
// asking front, and the seats near one answer it (D7, FrAnswer).
// With apex_local_push 0 nothing here runs and 172, 191, 184 and 202 act as before.
// ACCEPTED: the enemy's unseen army is an equal share, not a hidden mass (the attack turns back under 1x); two fronts may pick one
// target; a teammate who is not our bot is not counted; their shields, anti-nukes and commanders are not in the numbers; when the
// deciding seat dies the next one starts the fronts from hold; "metal lost" at the end of an attack is what the seats' finished
// armies lost between two looks, net of what was finished in those seconds, and "destroyed" is the valuable buildings that left
// the list near the target; at most FR_MAX fronts, FR_MAXV valuable buildings and FR_MAXT turrets are looked at.
//------------------------------------------------------------------------------
const string TV_LPB = "lpb";       // frame: this seat runs the patch
const string TV_LPF = "lpf";       // the leader's frame when it published the fronts
const string TV_LPC = "lpc";       // the leader's number of fronts
const string TV_LPI = "lpi";       // + k: the id of front k
const string TV_LPX = "lpx";       // + id: the front's place
const string TV_LPZ = "lpz";
const string TV_LPTX = "lptx";     // + id: its target, -1 none
const string TV_LPTZ = "lptz";
const string TV_LPS = "lps";       // + id: its state, HOP_HOLD, HOP_GATHER or HOP_GO
const string TV_LPM = "lpm";       // + a seat: the id of the front it stands in, -1 none
const string TV_LPA = "lpa";       // + a seat: the id of the front whose attack it takes part in, -1 none
const string TV_LPO = "lpo";       // + a front id: this seat's finished ground army counted at that front
const string TV_LPY = "lpy";       // 1 = this seat answers an alarm at another front (its army is out of the team's test; 211)
const string TV_LPN = "lpn";       // + a front id: the part of that army within FR_NEAR_R of the front's place (the gathering)
const string TV_LPQX = "lpqx";     // + id: the target an attack had just before it changed it (FR_OLD_S), -1 none
const string TV_LPQZ = "lpqz";
const string TV_LPQF = "lpqf";     // + id: the frame that old target stopped being the target
const string TV_LPW = "lpw";       // + id: 1 = the front's army is at FR_WIN_AT or more of theirs and no alarm stands there (212: its seats hold ahead of their towers)

const int FR_MAX = 8;              // fronts looked at, at most
const int FR_CAND = 4;             // targets priced for a front, besides the one it has
const int FR_TRIES = 12;
const uint FR_MAXV = 96;           // their valuable buildings kept, the most valuable (as 184's BT_MAXV)
const uint FR_MAXT = 1500;         // their armed turrets kept
const float FR_JOIN_R = 2000.f;    // D1: hold points this near one another are one front ...
const float FR_KEEP_R = 2400.f;    // ... and stay one to this
const float FR_PLACE_KEEP = 600.f; // the place stays where it was while the middle's nearest point is within this of it
const float FR_OUR_R = 2500.f;     // D2: ours at a front: within this of it ...
const float FR_LINE_R = 1000.f;    // ... or this near the line from it to its target, while it attacks
const float FR_FOE_R = 3500.f;     // D3: their units within this of the front, ...
const float FR_FOE_LINE = 1000.f;  // ... this near the line to its target, ...
const float FR_FOE_TGT = 1500.f;   // ... or this near its target
const float FR_TUR_R = 800.f;      // their turrets this near the line or the target
const float FR_TUR_PAD = 100.f;    // apex-patch (local) 210: with the seen count a turret counts when its own range plus this reaches the route
const float FR_BUFFER_M = 5000.f;  // D4: added to what they have on the way
const float FR_WALK_D = 3000.f;    // ... and to the distance
const float FR_SHIFT = 1.5f;       // another target must be worth this much more ...
const int FR_SHIFT_S = 20;         // ... for this long
const float FR_MIN_M = 5000.f;     // D5: ours at a front at least this much to attack
const int FR_SURE_S = 10;
const int FR_END_S = 5;
const int FR_REST_S = 30;
const float FR_END_AT = 1.f;       // 204's end line: ours over theirs under this for FR_END_S ended the attack (211: apex_local_push_back, 0.7; no longer read)
const float FR_WIN_OFF = 0.8f;     // apex-patch (local) 212: ... and not winning any more under this (hysteresis)
const float FR_WIN_AT = 1.f;       // apex-patch (local) 212: a front at this ratio or more, with no alarm, is winning: its seats hold ahead of their towers
const float FR_NEAR_R = 800.f;     // the gathering: ours this near the front's place is "there" (172's HOP_NEAR)
const float FR_FAR_R = 4500.f;     // their units this near the far half of the line to the target count at half weight
const float FR_OLD_R = 2500.f;     // an attack that changed its target: ours and theirs still count this near the old one ...
const int FR_OLD_S = 20;           // ... for this long
const int FR_TLOG_S = 20;          // a front's "target" line at most this often
const int FR_LOOK_MAX_S = 10;      // a look that takes longer than this is dropped (it takes about 1 to 2 s)
const int FR_VALID_S = 12;         // the last publication is renewed by a heartbeat for this long, no longer
const int FR_LEAD_S = 5;           // the look steps only while HopTick said this seat leads within this many seconds
const int FR_COUNT_STEP = 400;     // their points counted per step
const int FR_REG_STEP = 700;       // registry entries looked at per step

class FrFront {
	int id = 0;                    // the lowest seat of the front
	AIFloat3 at;                   // its place
	AIFloat3 to;                   // its target
	bool toOk = false;
	float val = 0.f;               // the target's value (D4)
	int st = 0;                    // HOP_HOLD, HOP_GATHER or HOP_GO
	int stAt = 0;                  // frame the state began
	int startAt = 0;               // frame the attack began, the gathering in
	int sureAt = -1;               // frame the ratio began to hold at the start line
	int underAt = -1;              // frame it fell under the end line
	int underPub = -1;             // apex-patch (local) 211: the seen list's publication that look read (the turn-back needs a second one)
	int restTo = 0;                // no attack before this frame
	int logAt = 0;
	int shAt = -1;                 // since this frame another target is worth FR_SHIFT times as much
	AIFloat3 shTo;
	bool alarm = false;            // a seat of it asks for an alarm
	bool win = false;              // apex-patch (local) 212: winning: on from FR_WIN_AT, off under FR_WIN_OFF or with an alarm
	bool fresh = true;             // not yet in a log line
	float ours = 0.f;
	float theirs = 0.f;
	float seenM = 0.f;             // theirs: in sight
	float remM = 0.f;              // ... remembered
	float shareM = 0.f;            // ... the equal share of the unplaced
	float turM = 0.f;              // ... turrets
	float ratio = 0.f;
	float nearM = 0.f;             // the part of ours at its place (the gathering's share)
	AIFloat3 oldTo;                // the target it had before the last change, for FR_OLD_S
	bool oldOk = false;
	int oldAt = 0;
	AIFloat3 tlTo;                 // the target of its last "target" log line
	bool tlOk = false;
	int tlAt = -1000000;
	float falaPrev = -1.f;         // the seats' finished armies at the last look while it attacked
	float lostM = 0.f;
	int kills = 0;
	array<int> seats;
	array<int> tIds;               // the valuable buildings at its target at the last look
}

int gFrOnFrame = -1;
bool gFrOnV = false;

// this seat: what the deciding seat published
array<int> gFrRid;
array<float> gFrRx, gFrRz, gFrRtx, gFrRtz, gFrRox, gFrRoz;
array<int> gFrRst, gFrRoa;
int gFrMine = -1;                  // the front this seat stands in
int gFrAtkId = -1;                 // the front whose attack it takes part in
bool gFrWin = false;               // apex-patch (local) 212: the front it stands in is winning (TV_LPW)
bool gFrLocal = false;             // it acts on a front's attack
bool gFrCallAtk = false;           // gFalTo is that attack's target, not an alarm
int gFrAnsSeat = -1;               // the seat whose alarm it answered at the last look
int gFrAnsN = 0;                   // apex-patch (local) 212: how many seats may answer that alarm, and how many were willing (this seat included)
int gFrAnsOf = 0;
int gFrSenseAt = 0;
array<int> gFrPub;                 // fronts it published an army at

// the deciding seat
array<FrFront@> gFrF;
array<int> gFrSId, gFrSLab, gFrSF, gFrSA;   // the seats that run the patch, their labels, fronts and attacks
array<float> gFrSX, gFrSZ;
array<int> gFrPrevSeat, gFrPrevFront, gFrPrevAtk;
array<float> gFrUx, gFrUz, gFrUw;  // their armed ground units: place, metal weight
array<bool> gFrUl;                 // ... seen now
array<float> gFrTx, gFrTz, gFrTm;  // their armed turrets
array<float> gFrTr;                // apex-patch (local) 210: ... and the reach of each (the seen count counts a turret that reaches the route)
float gFrGunPubM = 0.f;            // 210: long-range guns (apex_front_gun_r and over) left out of the last look, metal ...
int gFrGunPubN = 0;                // ... and number
float gFrGunM = 0.f;               // ... the look under way
int gFrGunN = 0;
array<int> gFrVid;                 // their valuable buildings
array<float> gFrVx, gFrVz, gFrVp, gFrVc;   // ... place, prize, the prize of the place
float gFrUnplaced = 0.f;           // the army we believe in and cannot place
float gFrPlacedM = 0.f;            // what the scan placed (certainty-weighted)
array<float> gFrFax, gFrFaz, gFrFtx, gFrFtz, gFrFdx, gFrFdz, gFrFl2, gFrFox, gFrFoz;
array<float> gFrFlb, gFrFfb;       // per front, 4 each: x low, x high, z low, z high of the line's box and of the far half's box
array<int> gFrFoa;
array<bool> gFrFhas, gFrFho, gFrQL;
// the look (one call each step, from each chunk of the slow update, on the arrays of the same look; no unit handle is kept): 0 none,
// 1 their units, 2 their buildings (a cursor), 3 prices one front per call, 4 counts (a cursor), 5 decides and publishes
int gFrLookPub = -1;               // apex-patch (local) 211: the seen list's publication (gFmPublishedAt) the look under way reads
int gFrStep = 0;
int gFrCur = 0;                    // the point the count is at (their units, then their turrets)
int gFrRegPos = 0;                 // the registry entry the scan is at
int gFrRegTot = 0;
int gFrLeadAt = -1;                // HopTick's last frame as the deciding seat
bool gFrPubOk = false;             // the last publication is valid
int gFrPubAt = 0;
int gFrLookAt = 0;
int gFrPick = 0;                   // the front priced next
bool gFrEst = false;

bool FrOn()
{
	if (gFrOnFrame != ai.frame) {
		gFrOnFrame = ai.frame;
		gFrOnV = (ai.GetTunable("apex_local_push", TUNE_LOCAL_PUSH) > 0.f) && FalOn();
	}
	return gFrOnV;
}

// the square of the distance of a point from the segment a to a + (dx, dz)
float FrSegD2(float frPx, float frPz, float frAx, float frAz, float frDx, float frDz, float frL2)
{
	float frT = 0.f;
	if (frL2 > 1.f) {
		frT = ((frPx - frAx) * frDx + (frPz - frAz) * frDz) / frL2;
		if (frT < 0.f)
			frT = 0.f;
		else if (frT > 1.f)
			frT = 1.f;
	}
	const float frQx = frPx - (frAx + frDx * frT);
	const float frQz = frPz - (frAz + frDz * frT);
	return frQx * frQx + frQz * frQz;
}

//------------------------------------------------------------------------------
// every seat
//------------------------------------------------------------------------------

// what the deciding seat published: the fronts, and the front this seat stands in and attacks with
void FrReadLead(int frL)
{
	gFrRid.resize(0);
	gFrRx.resize(0);
	gFrRz.resize(0);
	gFrRtx.resize(0);
	gFrRtz.resize(0);
	gFrRox.resize(0);
	gFrRoz.resize(0);
	gFrRoa.resize(0);
	gFrRst.resize(0);
	gFrMine = -1;
	gFrAtkId = -1;
	gFrWin = false;   // apex-patch (local) 212
	if (!HopFresh(frL, TV_LPF, 15))
		return;   // stale = hold, as for 172
	const int frN = int(ai.ReadTeamValue(frL, TV_LPC, 0.f) + 0.5f);
	for (int frK = 0; (frK < frN) && (frK < FR_MAX); ++frK) {
		const float frI = ai.ReadTeamValue(frL, TV_LPI + frK, -1.f);
		if (frI < 0.f)
			continue;
		const int frId = int(frI + 0.5f);
		gFrRid.insertLast(frId);
		gFrRx.insertLast(ai.ReadTeamValue(frL, TV_LPX + frId, -1.f));
		gFrRz.insertLast(ai.ReadTeamValue(frL, TV_LPZ + frId, -1.f));
		gFrRtx.insertLast(ai.ReadTeamValue(frL, TV_LPTX + frId, -1.f));
		gFrRtz.insertLast(ai.ReadTeamValue(frL, TV_LPTZ + frId, -1.f));
		gFrRox.insertLast(ai.ReadTeamValue(frL, TV_LPQX + frId, -1.f));
		gFrRoz.insertLast(ai.ReadTeamValue(frL, TV_LPQZ + frId, -1.f));
		gFrRoa.insertLast(int(ai.ReadTeamValue(frL, TV_LPQF + frId, 0.f)));
		gFrRst.insertLast(int(ai.ReadTeamValue(frL, TV_LPS + frId, 0.f) + 0.5f));
	}
	const float frMi = ai.ReadTeamValue(frL, TV_LPM + ai.teamId, -1.f);
	if (frMi >= 0.f) {
		gFrMine = int(frMi + 0.5f);
		gFrWin = (ai.ReadTeamValue(frL, TV_LPW + gFrMine, 0.f) > 0.5f);   // 212
	}
	const float frAi = ai.ReadTeamValue(frL, TV_LPA + ai.teamId, -1.f);
	if (frAi >= 0.f)
		gFrAtkId = int(frAi + 0.5f);
}

// D2: the front (its index in gFrR*) a place counts at: the nearest within FR_OUR_R of it, or FR_LINE_R of the line to its target
// while it attacks; -1 none
int FrOurAt(float frPx, float frPz)
{
	int frBest = -1;
	float frBd = 0.f;
	for (uint frK = 0; frK < gFrRid.length(); ++frK) {
		const float frDx = frPx - gFrRx[frK];
		const float frDz = frPz - gFrRz[frK];
		const float frD2 = frDx * frDx + frDz * frDz;
		bool frIn = (frD2 <= FR_OUR_R * FR_OUR_R);
		if (!frIn && (gFrRst[frK] == HOP_GO) && (gFrRtx[frK] >= 0.f)) {
			const float frLx = gFrRtx[frK] - gFrRx[frK];
			const float frLz = gFrRtz[frK] - gFrRz[frK];
			frIn = (FrSegD2(frPx, frPz, gFrRx[frK], gFrRz[frK], frLx, frLz, frLx * frLx + frLz * frLz) <= FR_LINE_R * FR_LINE_R);
		}
		if (!frIn && (gFrRst[frK] == HOP_GO) && (gFrRox[frK] >= 0.f) && (ai.frame - gFrRoa[frK] < FR_OLD_S * SECOND)) {   // its target changed a moment ago: its units there still count
			const float frOx = frPx - gFrRox[frK];
			const float frOz = frPz - gFrRoz[frK];
			frIn = (frOx * frOx + frOz * frOz <= FR_OLD_R * FR_OLD_R);
		}
		if (frIn && ((frBest < 0) || (frD2 < frBd))) {
			frBest = int(frK);
			frBd = frD2;
		}
	}
	return frBest;
}

// a unit at this place stands at the front this seat is in, or at the one it attacks with
bool FrMineAt(const AIFloat3& in frP)
{
	const int frK = FrOurAt(frP.x, frP.z);
	if (frK < 0)
		return false;
	const int frId = gFrRid[uint(frK)];
	return (frId == gFrMine) || (frId == gFrAtkId);
}

// every tick, from HopRead: the team's phase and target stay as they were, unless this seat answers an alarm (it reads no attack, the
// team's or a front's) or takes part in a front's attack while the team holds
void FrApply(int frL)
{
	gFrLocal = false;
	if (!FrOn())
		return;
	FrReadLead(frL);
	if (gFalToOk) {
		gHopPhase = HOP_HOLD;
		gHopToOk = false;
		gFrOverTo = true;
		return;
	}
	if ((gFrTeamPhase != HOP_HOLD) || (gFrAtkId < 0))
		return;
	const int frK = gFrRid.find(gFrAtkId);
	if (frK < 0)
		return;
	const uint frU = uint(frK);
	if ((gFrRst[frU] != HOP_GO) || (gFrRtx[frU] < 0.f))
		return;
	const AIFloat3 frT(gFrRtx[frU], 0.f, gFrRtz[frU]);
	if (!OnMap(frT))
		return;
	// ACCEPTED: 184's BtGo counts the heavies that wait for the go across the whole team, not per front, so a heavy of a front that
	// does not attack can be counted as waiting; it is taken only by the seat whose effective phase is GO.
	gHopPhase = HOP_GO;
	gHopTo = frT;
	gHopToOk = true;
	gFrOverTo = true;
	gFrLocal = true;
}

// D7, from FalRead: every asking seat is an alarm. This seat stands at its own front when it asks; else it answers the nearest asking
// seat within FAL_REACH of its hold point (the one it answered last time unless another is 300 nearer; FAL_REACH x 1.2 for it).
void FrAnswer()
{
	const int frWas = gFrAnsSeat;
	gFrAnsSeat = -1;
	gFrAnsN = 0;   // apex-patch (local) 212
	gFrAnsOf = 0;
	if (!gHopAtOk)
		return;
	if (gFalAsk) {
		gFalTo = gHopAt;
		gFalTo.y = ai.GetElevationAt(gFalTo);
		gFalToOk = true;
		gFrAnsSeat = ai.teamId;
		return;
	}
	int frBest = -1;
	float frBe = 0.f;
	AIFloat3 frBp;
	array<Id>@ frMates = ai.GetTeamIds();
	for (uint frI = 0; (frMates !is null) && (frI < frMates.length()); ++frI) {
		const int frT = int(frMates[frI]);
		AIFloat3 frP;
		if ((frT == ai.teamId) || !FalAsks(frT) || !FalPoint(frT, frP))
			continue;
		const float frD = frP.distance2D(gHopAt);
		if (frD > ((frT == frWas) ? 1.2f : 1.f) * FAL_REACH)
			continue;
		const float frE = (frT == frWas) ? (frD - 300.f) : frD;
		if ((frBest < 0) || (frE < frBe)) {
			frBest = frT;
			frBe = frE;
			frBp = frP;
		}
	}
	if (frBest < 0)
		return;
	// apex-patch (local) 212 D2: of the seats that would answer this alarm (a hold point within FAL_REACH of the asking one, not asking
	// themselves) at most apex_alarm_share of them, rounded up, the nearest first, answer; the others go on as their front or the team does.
	// Every seat reads the same published hold points, so each works out the same order. ACCEPTED: a seat counts as willing for the asker
	// it is nearest to, not every one it could answer; a seat that answered last time ranks 300 nearer; at the edge of the share a rank
	// can change when a hold point moves.
	const float frShare = ai.GetTunable("apex_alarm_share", TUNE_ALARM_SHARE);
	if (frShare < 1.f) {
		const float frMyD = gHopAt.distance2D(frBp) - ((frBest == frWas) ? 300.f : 0.f);
		int frOf = 1;       // this seat
		int frRank = 0;     // willing seats ahead of it
		for (uint frI = 0; (frMates !is null) && (frI < frMates.length()); ++frI) {
			const int frT = int(frMates[frI]);
			AIFloat3 frP;
			if ((frT == ai.teamId) || (frT == frBest) || FalAsks(frT) || !FalPoint(frT, frP))
				continue;
			const float frD = frP.distance2D(frBp);
			if (frD > FAL_REACH)
				continue;
			++frOf;
			if ((frD < frMyD) || ((frD == frMyD) && (frT < ai.teamId)))
				++frRank;
		}
		int frN = int(ceil(frShare * float(frOf)));
		if (frN < 1)
			frN = 1;
		gFrAnsN = frN;
		gFrAnsOf = frOf;
		if (frRank >= frN)
			return;
	}
	gFalTo = frBp;
	gFalToOk = true;
	gFrAnsSeat = frBest;
}

// D5, after HopRead: a seat that takes part in a front's attack calls its raid squads' units to the target, through 191's list (gFalU),
// so no unit is ever held by the alarm and the attack both; a seat that answers an alarm keeps the alarm's call
void FrCall()
{
	if (!FrOn() || gFalToOk || !gFrLocal)
		return;
	gFalTo = gHopTo;
	gFalTo.y = ai.GetElevationAt(gFalTo);
	gFalToOk = true;
	gFrCallAtk = true;
}

// the metal of the seats that answer an alarm now (their armies are out of the team's test)
float FrAnsM()
{
	float frS = 0.f;
	array<Id>@ frMates = ai.GetTeamIds();
	for (uint frI = 0; (frMates !is null) && (frI < frMates.length()); ++frI) {
		const int frT = int(frMates[frI]);
		if (HopFresh(frT, TV_HOPB, 15) && (ai.ReadTeamValue(frT, TV_LPY, 0.f) > 0.5f))
			frS += ai.ReadTeamValue(frT, TV_FALA, 0.f);
	}
	return frS;
}

// can this unit answer a front's attack: a unit of a main group (172's test, HopGroups), one the attack's own call holds (191's list),
// a heavy 184 holds or can take, or a raid unit 191 would take (FalTakable). Not artillery or anti-air of a raid squad, a squad's own
// unit, a gantry guard, a unit in a raid on our base, or one in no group; and not a unit held by an alarm's call.
bool FrCanObey(CCircuitUnit@ frU)
{
	const int frId = int(frU.id);
	if (GgcHolds(frU) || GgcOther(frId) || frU.IsSquadOwned())
		return false;
	if (BtHolds(frId))
		return true;
	if (BtDef(frU.circuitDef))
		return BtTaskOk(frU);
	if (FalHolds(frId))
		return gFrCallAtk;
	IUnitTask@ frK = frU.task;
	if ((frK !is null) && (frK.GetType() == Task::Type::FIGHTER)) {
		const int frFt = frK.GetFightType();
		if ((frFt == Task::FightType::DEFEND) || (frFt == Task::FightType::ATTACK))
			return true;
	}
	return FalTakable(frU);
}

// apex-patch (local) 211 D4: this seat answers an alarm at ANOTHER front: its army is out of every front's count and of the team's test.
// A seat that asks itself, or answers an alarm at its own front (one front, or two seats of it), still counts its army there: 207 took
// all of them out, so with every seat in one front answering one alarm the front counted about an eighth of its army.
bool FrAwayNow()
{
	if (!gFalToOk || gFrCallAtk || (gFrAnsSeat == ai.teamId))
		return false;
	if (gFrAnsSeat < 0)
		return true;
	const float frAf = ai.ReadTeamValue(HopLeader(), TV_LPM + gFrAnsSeat, -1.f);   // the front the asking seat stands in, as the deciding seat published it
	return !((gFrMine >= 0) && (frAf >= 0.f) && (int(frAf + 0.5f) == gFrMine));
}

// every tick: whether this seat answers an alarm; every 5 s: its finished ground army at each front that can answer an attack there
void FrSense()
{
	if (!FrOn())
		return;
	const bool frAway = FrAwayNow();   // answering an alarm at another front: out of every front's test (211: not at its own front)
	ai.PublishTeamValue(TV_LPY, frAway ? 1.f : 0.f);
	if (ai.frame < gFrSenseAt)
		return;
	gFrSenseAt = ai.frame + 5 * SECOND;
	// ACCEPTED: 191's FalNear (1500 round each seat's own hold point) is kept as it was beside this per-front count, so that
	// apex_local_push 0 and the alarm's own delays stay exactly 191's; the two differ at the edges only.
	array<float> frM(gFrRid.length(), 0.f);
	array<float> frNr(gFrRid.length(), 0.f);
	for (uint frI = 0; (frI < gCombatId.length()) && !frAway; ++frI) {
		CCircuitUnit@ frU = ai.GetTeamUnit(Id(gCombatId[frI]));
		if ((frU is null) || (frU.circuitDef is null))
			continue;
		const int frD = int(frU.circuitDef.id);
		if (!Catalog::gMobile[frD] || Catalog::gFlyer[frD] || Catalog::gBuilder[frD] || (Catalog::gSurfDps[frD] <= 0.f)
			|| Market::IsNavyDef(frD) || !FrCanObey(frU))
			continue;
		const AIFloat3 frP = frU.GetPos(ai.frame);
		const int frK = FrOurAt(frP.x, frP.z);
		if (frK >= 0) {
			frM[uint(frK)] += Catalog::gCostM[frD];
			const float frNx = frP.x - gFrRx[uint(frK)];
			const float frNz = frP.z - gFrRz[uint(frK)];
			if (frNx * frNx + frNz * frNz <= FR_NEAR_R * FR_NEAR_R)
				frNr[uint(frK)] += Catalog::gCostM[frD];
		}
	}
	for (uint frQ = 0; frQ < gFrRid.length(); ++frQ) {
		ai.PublishTeamValue(TV_LPO + gFrRid[frQ], frM[frQ]);
		ai.PublishTeamValue(TV_LPN + gFrRid[frQ], frNr[frQ]);
	}
	for (int frW = int(gFrPub.length()) - 1; frW >= 0; --frW) {   // a front that is gone: its old number is no army
		if (gFrRid.find(gFrPub[uint(frW)]) >= 0)
			continue;
		ai.PublishTeamValue(TV_LPO + gFrPub[uint(frW)], 0.f);
		ai.PublishTeamValue(TV_LPN + gFrPub[uint(frW)], 0.f);
		gFrPub.removeAt(uint(frW));
	}
	for (uint frX = 0; frX < gFrRid.length(); ++frX)
		if (gFrPub.find(gFrRid[frX]) < 0)
			gFrPub.insertLast(gFrRid[frX]);
}

// the deciding seat's fronts are dropped when this seat leads no more; they start again from hold when it does
void FrNotLead()
{
	gFrF.resize(0);
	gFrPrevSeat.resize(0);
	gFrPrevFront.resize(0);
	gFrPrevAtk.resize(0);
	gFrLeadGo = false;
	gFrStep = 0;   // a look under way is dropped: its arrays are cleared by the next one, no handle is kept
	gFrLeadAt = -1;
	gFrPubOk = false;   // no heartbeat for what this seat published: its fronts go stale in 15 s, and the seats read hold
}

// switched off (or 172 is): everything this patch holds is let go
void FrStop()
{
	if (gFrOverTo) {
		gHopTo = gFrTeamTo;
		gHopToOk = gFrTeamToOk;
		gFrOverTo = false;
	}
	gFrLocal = false;
	gFrCallAtk = false;
	gFrAnsSeat = -1;
	gFrMine = -1;
	gFrAtkId = -1;
	gFrWin = false;   // apex-patch (local) 212
	gFrBackAt = -1;
	gFrRid.resize(0);
	gFrRx.resize(0);
	gFrRz.resize(0);
	gFrRtx.resize(0);
	gFrRtz.resize(0);
	gFrRox.resize(0);
	gFrRoz.resize(0);
	gFrRoa.resize(0);
	gFrRst.resize(0);
	FrNotLead();
}

//------------------------------------------------------------------------------
// the deciding seat
//------------------------------------------------------------------------------

FrFront@ FrFindF(int frId)
{
	for (uint frI = 0; frI < gFrF.length(); ++frI)
		if (gFrF[frI].id == frId)
			return gFrF[frI];
	return null;
}

int FrPrevFrontOf(int frT)
{
	for (uint frI = 0; frI < gFrPrevSeat.length(); ++frI)
		if (gFrPrevSeat[frI] == frT)
			return gFrPrevFront[frI];
	return -1;
}

int FrPrevAtkOf(int frT)
{
	for (uint frI = 0; frI < gFrPrevSeat.length(); ++frI)
		if (gFrPrevSeat[frI] == frT)
			return gFrPrevAtk[frI];
	return -1;
}

void FrLog(FrFront@ frF, const string &in frEv)
{
	frF.logAt = ai.frame + 60 * SECOND;
	frF.fresh = false;
	AiLog(Factory::T() + "apex: front t=" + ai.teamId + " id=" + frF.id + " ev=" + frEv
		+ " at=" + int(frF.at.x) + "," + int(frF.at.z) + " ours=" + int(frF.ours) + " theirs=" + int(frF.theirs)
		+ " seen=" + int(frF.seenM) + " mem=" + int(frF.remM) + " share=" + int(frF.shareM) + " tur=" + int(frF.turM)
		+ " blipM=" + int(gFmSnBlipM) + " gunsOut=" + gFrGunPubN   // apex-patch (local) 210: the dots' metal in the seen count (all fronts), the long-range guns left out
		+ " ratio=" + formatFloat(frF.ratio, "", 0, 2)
		+ " to=" + (frF.toOk ? (int(frF.to.x) + "," + int(frF.to.z)) : "-")
		+ " st=" + frF.st + " seats=" + frF.seats.length() + " partM=" + int((frF.st == HOP_GO) ? frF.ours : 0.f)
		+ " alarm=" + (frF.alarm ? 1 : 0));
}

// an attack (or its gathering) ends: back to hold, and rests FR_REST_S unless it was joined into the team's or the front is gone
void FrEnd(FrFront@ frF, const string &in frWhy, bool frRest)
{
	if (frF.st != HOP_HOLD) {
		AiLog(Factory::T() + "apex: front t=" + ai.teamId + " id=" + frF.id + " ev=end why=" + frWhy
			+ " secs=" + int(float(ai.frame - frF.startAt) / float(SECOND)) + " lostM=" + int(frF.lostM)
			+ " destroyed=" + frF.kills + " at=" + int(frF.at.x) + "," + int(frF.at.z)
			+ " ours=" + int(frF.ours) + " theirs=" + int(frF.theirs) + " ratio=" + formatFloat(frF.ratio, "", 0, 2)
			+ " to=" + (frF.toOk ? (int(frF.to.x) + "," + int(frF.to.z)) : "-"));
	}
	// ACCEPTED: heavies (184/202) already out far are not called back when a local attack ends; they keep walking as they do when
	// the team's push ends, and units taken through gFalU come back by 191's own release.
	frF.st = HOP_HOLD;
	frF.stAt = ai.frame;
	frF.sureAt = -1;
	frF.underAt = -1;
	frF.oldOk = false;
	frF.nearM = 0.f;
	frF.falaPrev = -1.f;
	frF.lostM = 0.f;
	frF.kills = 0;
	if (frRest) {   // apex-patch (local) 211: after turning back for being weaker the rest is apex_local_push_rest_s (207: the same 30 s as for any end)
		const int frRestS = (frWhy == "weak") ? int(ai.GetTunable("apex_local_push_rest_s", TUNE_LOCAL_PUSH_REST_S)) : FR_REST_S;
		frF.restTo = ai.frame + frRestS * SECOND;
	}
}

// D1: the seats that run the patch and have a hold point form fronts: points within FR_JOIN_R of one another (FR_KEEP_R for two that
// were in one front at the last look) are one; its id is its lowest seat, its place the nearest of its points to their middle
// (kept while that stays within FR_PLACE_KEEP of it)
void FrGroup()
{
	gFrSId.resize(0);
	gFrSX.resize(0);
	gFrSZ.resize(0);
	array<Id>@ frMates = ai.GetTeamIds();
	for (uint frI = 0; (frMates !is null) && (frI < frMates.length()); ++frI) {
		const int frT = int(frMates[frI]);
		AIFloat3 frP;
		if (!HopFresh(frT, TV_HOPB, 15) || !HopFresh(frT, TV_LPB, 15) || !FalPoint(frT, frP))
			continue;
		gFrSId.insertLast(frT);
		gFrSX.insertLast(frP.x);
		gFrSZ.insertLast(frP.z);
	}
	const uint frNs = gFrSId.length();
	gFrSLab.resize(0);
	for (uint frI = 0; frI < frNs; ++frI)
		gFrSLab.insertLast(int(frI));
	for (uint frI = 0; frI < frNs; ++frI) {
		const int frPi = FrPrevFrontOf(gFrSId[frI]);
		for (uint frJ = frI + 1; frJ < frNs; ++frJ) {
			if (gFrSLab[frI] == gFrSLab[frJ])
				continue;
			const float frDx = gFrSX[frI] - gFrSX[frJ];
			const float frDz = gFrSZ[frI] - gFrSZ[frJ];
			const float frD2 = frDx * frDx + frDz * frDz;
			const bool frLink = (frD2 <= FR_JOIN_R * FR_JOIN_R)
				|| ((frD2 <= FR_KEEP_R * FR_KEEP_R) && (frPi >= 0) && (frPi == FrPrevFrontOf(gFrSId[frJ])));
			if (!frLink)
				continue;
			const int frKeep = (gFrSLab[frI] < gFrSLab[frJ]) ? gFrSLab[frI] : gFrSLab[frJ];
			const int frDrop = (gFrSLab[frI] < gFrSLab[frJ]) ? gFrSLab[frJ] : gFrSLab[frI];
			for (uint frK = 0; frK < frNs; ++frK)
				if (gFrSLab[frK] == frDrop)
					gFrSLab[frK] = frKeep;
		}
	}
	array<int> frLab;   // one entry per front: its label and its id
	array<int> frCid;
	for (uint frI = 0; frI < frNs; ++frI) {
		if (frLab.find(gFrSLab[frI]) >= 0)
			continue;
		int frMin = gFrSId[frI];
		for (uint frJ = 0; frJ < frNs; ++frJ)
			if ((gFrSLab[frJ] == gFrSLab[frI]) && (gFrSId[frJ] < frMin))
				frMin = gFrSId[frJ];
		frLab.insertLast(gFrSLab[frI]);
		frCid.insertLast(frMin);
	}
	for (uint frI = 1; frI < frCid.length(); ++frI) {   // by id
		const int frKi = frCid[frI];
		const int frKl = frLab[frI];
		int frJ = int(frI) - 1;
		while ((frJ >= 0) && (frCid[uint(frJ)] > frKi)) {
			frCid[uint(frJ) + 1] = frCid[uint(frJ)];
			frLab[uint(frJ) + 1] = frLab[uint(frJ)];
			--frJ;
		}
		frCid[uint(frJ + 1)] = frKi;
		frLab[uint(frJ + 1)] = frKl;
	}
	while (frCid.length() > uint(FR_MAX)) {
		frCid.removeLast();
		frLab.removeLast();
	}
	for (int frI = int(gFrF.length()) - 1; frI >= 0; --frI) {   // a front whose lowest seat leads none now: merged, or gone
		FrFront@ frO = gFrF[uint(frI)];
		if (frCid.find(frO.id) >= 0)
			continue;
		FrEnd(frO, "merge", false);
		FrLog(frO, "gone");
		ai.PublishTeamValue(TV_LPS + frO.id, float(HOP_HOLD));   // its seats stop attacking now, not when the look ends
		ai.PublishTeamValue(TV_LPQX + frO.id, -1.f);
		gFrF.removeAt(uint(frI));
	}
	array<FrFront@> frNew;
	gFrSF.resize(0);
	for (uint frI = 0; frI < frNs; ++frI)
		gFrSF.insertLast(-1);
	for (uint frC = 0; frC < frCid.length(); ++frC) {
		FrFront@ frF = FrFindF(frCid[frC]);
		const bool frIsNew = (frF is null);
		if (frIsNew)
			@frF = FrFront();
		frF.id = frCid[frC];
		frF.seats.resize(0);
		float frMx = 0.f;
		float frMz = 0.f;
		for (uint frI = 0; frI < frNs; ++frI) {
			if (gFrSLab[frI] != frLab[frC])
				continue;
			frF.seats.insertLast(gFrSId[frI]);
			gFrSF[frI] = frF.id;
			frMx += gFrSX[frI];
			frMz += gFrSZ[frI];
		}
		if (frF.seats.length() == 0)
			continue;
		frMx /= float(frF.seats.length());
		frMz /= float(frF.seats.length());
		int frBi = -1;
		float frBd = 0.f;
		for (uint frI = 0; frI < frNs; ++frI) {
			if (gFrSLab[frI] != frLab[frC])
				continue;
			const float frDx = gFrSX[frI] - frMx;
			const float frDz = gFrSZ[frI] - frMz;
			if ((frBi < 0) || (frDx * frDx + frDz * frDz < frBd)) {
				frBi = int(frI);
				frBd = frDx * frDx + frDz * frDz;
			}
		}
		AIFloat3 frCand(gFrSX[uint(frBi)], 0.f, gFrSZ[uint(frBi)]);
		if (frIsNew || (frCand.distance2D(frF.at) > FR_PLACE_KEEP)) {
			frCand.y = ai.GetElevationAt(frCand);
			frF.at = frCand;
		}
		frNew.insertLast(frF);
	}
	gFrF = frNew;
}

// the prize of the valuable buildings within BT_CLUSTER of a place (184's BtPlaceVal, on this scan's list)
float FrPlaceVal(const AIFloat3& in frP)
{
	float frS = 0.f;
	for (uint frI = 0; frI < gFrVp.length(); ++frI) {
		const float frDx = gFrVx[frI] - frP.x;
		const float frDz = gFrVz[frI] - frP.z;
		if (frDx * frDx + frDz * frDz <= BT_CLUSTER * BT_CLUSTER)
			frS += gFrVp[frI];
	}
	return frS;
}

// step 1 of a look: their units from foemem, where they were last known. A unit out of sight counts at the share foemem is sure of it
// (its certainty), so what foemem put back at their base is not placed here: unplaced = FoeArmyM less every unit placed here. A known
// unit that is near no front weighs on none.
void FrScanUnits()
{
	gFrUx.resize(0);
	gFrUz.resize(0);
	gFrUw.resize(0);
	gFrUl.resize(0);
	float frPlaced = 0.f;
	const float frBlipSpd = (gDgFoeSpd > 1.f) ? gDgFoeSpd : Market::FoeSpeedCap();
	// apex-patch (local) 210: with the seen count their units are the list foemem keeps of those in sight or on radar now (all counted as
	// seen; none remembered, none placed at their base), so the registry loop below is skipped
	const bool frSnOn = SeenOn();
	gFrLookPub = gFmPublishedAt;   // apex-patch (local) 211
	const uint frNSlots = frSnOn ? uint(0) : gFmId.length();
	for (uint frS = 0; frS < frNSlots; ++frS) {
		if (gFmId[frS] < 0)
			continue;
		const int frD = gFmDef[frS];
		float frM = gFmBlipM;
		float frSpd = frBlipSpd;
		float frRng = 0.f;
		bool frNavy = false;
		if (frD > 0) {
			if (!Catalog::ValidId(frD) || Catalog::gBuilder[frD] || (DgStr(frD) <= 0.f))
				continue;
			frM = Catalog::gCostM[frD];
			frSpd = Catalog::gSpeed[frD];
			frRng = Catalog::gLandRange[frD];
			frNavy = Market::IsNavyDef(frD);
		}
		if ((frSpd <= 1.f) || (frM <= 0.f))
			continue;
		float frW = 1.f;
		const bool frLive = gFmLive[frS];
		if (!frLive) {
			const float frDt = float(ai.frame - gFmSeen[frS]) / float(SECOND);
			float frGap = DgRim(gFmPos[frS]) - frRng;
			if (frGap < 0.f)
				frGap = 0.f;
			float frTw = frGap / frSpd;
			if (frTw < DG_BIN_S)
				frTw = DG_BIN_S;
			frW = frTw / (frTw + ((frDt > 0.f) ? frDt : 0.f));
		}
		frPlaced += frM * frW;
		if (frNavy)
			continue;
		gFrUx.insertLast(gFmPos[frS].x);
		gFrUz.insertLast(gFmPos[frS].z);
		gFrUw.insertLast(frM * frW);
		gFrUl.insertLast(frLive);
	}
	if (frSnOn) {
		for (uint frQ = 0; frQ < gFmSnW.length(); ++frQ) {
			gFrUx.insertLast(gFmSnX[frQ]);
			gFrUz.insertLast(gFmSnZ[frQ]);
			gFrUw.insertLast(gFmSnW[frQ]);
			gFrUl.insertLast(true);
		}
		frPlaced = gFmSnM;
	}
	gFrPlacedM = frPlaced;
	gFrTx.resize(0);   // the registry scan that follows starts empty
	gFrTz.resize(0);
	gFrTm.resize(0);
	gFrTr.resize(0);   // apex-patch (local) 210
	gFrGunM = 0.f;
	gFrGunN = 0;
	gFrVid.resize(0);
	gFrVx.resize(0);
	gFrVz.resize(0);
	gFrVp.resize(0);
	gFrVc.resize(0);
	gFrRegPos = 0;
	gFrRegTot = aiEnemyMgr.GetEnemyUnitTotal();
}

// step 2 of a look, repeated: their armed turrets and valuable buildings, FR_REG_STEP registry entries a call. True when done.
// ACCEPTED: the registry's order can change between two calls, so an entry can be seen twice or missed in a look; the next look has it.
bool FrScanRegStep()
{
	if (gFrRegPos >= gFrRegTot) {
		for (uint frI = 0; frI < gFrVp.length(); ++frI)
			gFrVc.insertLast(FrPlaceVal(AIFloat3(gFrVx[frI], 0.f, gFrVz[frI])));
		gFrGunPubM = gFrGunM;   // apex-patch (local) 210: the look's long-range guns left out, for the logs
		gFrGunPubN = gFrGunN;
		return true;
	}
	const int frWant = ((gFrRegTot - gFrRegPos) < FR_REG_STEP) ? (gFrRegTot - gFrRegPos) : FR_REG_STEP;
	const array<float>@ frSl = aiEnemyMgr.GetEnemyUnitsSlice(gFrRegPos, frWant);
	gFrRegPos += frWant;
	const int frGot = (frSl is null) ? 0 : (int(frSl.length()) / 7);
	const AIFloat3 frFoeAt = Air::NaFoe();
	const float frInc = Air::NaSpotInc();
	const bool frSnOn = SeenOn();   // apex-patch (local) 210
	const float frGunR = ai.GetTunable("apex_front_gun_r", TUNE_FRONT_GUN_R);
	for (int frK = 0; frK < frGot; ++frK) {
		const uint frB = uint(frK) * 7;
		const int frE = int(frSl[frB + 1]);
		if ((frE <= 0) || !Catalog::ValidId(frE) || Catalog::gMobile[frE] || Catalog::gFlyer[frE])
			continue;
		const bool frVal = BtValDef(frE);
		// apex-patch (local) 210: a gun of apex_front_gun_r range or more is no tower with the seen count: it hurts us whether we attack or
		// not, and is a target as any other (counted in the log only)
		const bool frGun = frSnOn && (Catalog::gPower[frE] > 1.f) && Catalog::gHitsLand[frE] && (Catalog::gLandRange[frE] >= frGunR);
		const bool frTur = !frGun && (Catalog::gPower[frE] > 1.f) && Catalog::gHitsLand[frE] && (gFrTx.length() < FR_MAXT);
		if (!frVal && !frTur && !frGun)
			continue;
		const int frLos = int(frSl[frB + 2]);
		if ((frLos < 0) || ((frLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 frP(frSl[frB + 3], 0.f, frSl[frB + 4]);
		if (!OnMap(frP) || (((frLos & 1) == 0) && ai.IsPosInLos(frP)))   // a ghost: our sight shows an empty place
			continue;
		if (frGun) {
			gFrGunM += Catalog::gCostM[frE];
			++gFrGunN;
		}
		if (frTur) {
			gFrTx.insertLast(frP.x);
			gFrTz.insertLast(frP.z);
			gFrTm.insertLast(Catalog::gCostM[frE]);
			gFrTr.insertLast(Catalog::gLandRange[frE]);   // apex-patch (local) 210
		}
		if (!frVal)
			continue;
		const float frV = Air::NaPrizeOf(frE, frP, frFoeAt, frInc);   // 184's prize
		const int frId = int(frSl[frB]);
		if (gFrVid.length() < FR_MAXV) {
			gFrVid.insertLast(frId);
			gFrVx.insertLast(frP.x);
			gFrVz.insertLast(frP.z);
			gFrVp.insertLast(frV);
			continue;
		}
		uint frLow = 0;
		for (uint frI = 1; frI < gFrVp.length(); ++frI)
			if (gFrVp[frI] < gFrVp[frLow])
				frLow = frI;
		if (frV <= gFrVp[frLow])
			continue;
		gFrVid[frLow] = frId;
		gFrVx[frLow] = frP.x;
		gFrVz[frLow] = frP.z;
		gFrVp[frLow] = frV;
	}
	return false;
}

// D4: their units and turrets on the way from a to b: near the line, or at b
float FrWay(const AIFloat3& in frA, const AIFloat3& in frB)
{
	const float frDx = frB.x - frA.x;
	const float frDz = frB.z - frA.z;
	const float frL2 = frDx * frDx + frDz * frDz;
	float frS = 0.f;
	// a point outside the box round the line (the widest radius used below) is on neither test: skipped before the segment distance
	const float frXlo = ((frA.x < frB.x) ? frA.x : frB.x) - FR_FOE_TGT;
	const float frXhi = ((frA.x < frB.x) ? frB.x : frA.x) + FR_FOE_TGT;
	const float frZlo = ((frA.z < frB.z) ? frA.z : frB.z) - FR_FOE_TGT;
	const float frZhi = ((frA.z < frB.z) ? frB.z : frA.z) + FR_FOE_TGT;
	for (uint frI = 0; frI < gFrUw.length(); ++frI) {
		if ((gFrUx[frI] < frXlo) || (gFrUx[frI] > frXhi) || (gFrUz[frI] < frZlo) || (gFrUz[frI] > frZhi))
			continue;
		const float frTx = gFrUx[frI] - frB.x;
		const float frTz = gFrUz[frI] - frB.z;
		if ((frTx * frTx + frTz * frTz <= FR_FOE_TGT * FR_FOE_TGT)
			|| (FrSegD2(gFrUx[frI], gFrUz[frI], frA.x, frA.z, frDx, frDz, frL2) <= FR_FOE_LINE * FR_FOE_LINE))
			frS += gFrUw[frI];
	}
	const bool frSnOn = SeenOn();   // apex-patch (local) 210
	const float frTurW = frSnOn ? ai.GetTunable("apex_front_tur_w", TUNE_FRONT_TUR_W) : 1.f;
	for (uint frI = 0; frI < gFrTm.length(); ++frI) {
		if (frSnOn) {   // 210: a turret on the way is one whose own range plus FR_TUR_PAD reaches the route
			const float frSnR = gFrTr[frI] + FR_TUR_PAD;
			if ((gFrTx[frI] < ((frA.x < frB.x) ? frA.x : frB.x) - frSnR) || (gFrTx[frI] > ((frA.x < frB.x) ? frB.x : frA.x) + frSnR)
				|| (gFrTz[frI] < ((frA.z < frB.z) ? frA.z : frB.z) - frSnR) || (gFrTz[frI] > ((frA.z < frB.z) ? frB.z : frA.z) + frSnR))
				continue;
			if (FrSegD2(gFrTx[frI], gFrTz[frI], frA.x, frA.z, frDx, frDz, frL2) <= frSnR * frSnR)
				frS += gFrTm[frI] * frTurW;
			continue;
		}
		if ((gFrTx[frI] < frXlo) || (gFrTx[frI] > frXhi) || (gFrTz[frI] < frZlo) || (gFrTz[frI] > frZhi))
			continue;
		const float frTx = gFrTx[frI] - frB.x;
		const float frTz = gFrTz[frI] - frB.z;
		if ((frTx * frTx + frTz * frTz <= FR_TUR_R * FR_TUR_R)
			|| (FrSegD2(gFrTx[frI], gFrTz[frI], frA.x, frA.z, frDx, frDz, frL2) <= FR_TUR_R * FR_TUR_R))
			frS += gFrTm[frI];
	}
	return frS;
}

void FrSetTarget(FrFront@ frF, const AIFloat3& in frTo, float frVal, const string &in frWhy)
{
	if (frF.toOk && (frF.st == HOP_GO)) {   // an attack that changes its target: its units are still at the old one for a while
		frF.oldTo = frF.to;
		frF.oldOk = true;
		frF.oldAt = ai.frame;
	}
	frF.to = frTo;
	frF.to.y = ai.GetElevationAt(frF.to);
	frF.toOk = true;
	frF.val = frVal;
	frF.shAt = -1;
	// the log line only for a target that moved more than BT_CLUSTER, and at most every FR_TLOG_S
	if ((ai.frame - frF.tlAt >= FR_TLOG_S * SECOND) && (!frF.tlOk || (frTo.distance2D(frF.tlTo) > BT_CLUSTER))) {
		frF.tlAt = ai.frame;
		frF.tlTo = frTo;
		frF.tlOk = true;
		FrLog(frF, "target " + frWhy);
	}
}

// D4: among their valuable buildings reachable on the ground from the front: the prize of the place over (what they have on the way +
// FR_BUFFER_M) over (the distance + FR_WALK_D). Kept until it is gone, or another is worth FR_SHIFT times as much for FR_SHIFT_S.
// The best FR_CAND by prize over walk are priced, so the count is a few passes over their units.
void FrPickTarget(FrFront@ frF)
{
	if (frF.st == HOP_GO) {   // what stood at the target at the last look and is not on the list now was destroyed
		for (uint frI = 0; frI < frF.tIds.length(); ++frI)
			if (gFrVid.find(frF.tIds[frI]) < 0)
				++frF.kills;
	}
	float frCurS = 0.f;
	bool frHas = false;
	if (frF.toOk) {
		const float frCp = FrPlaceVal(frF.to);
		frHas = (frCp > 0.f) && ai.GroundConnected(frF.at, frF.to);
		if (frHas)
			frCurS = frCp / (FrWay(frF.at, frF.to) + FR_BUFFER_M) / (frF.at.distance2D(frF.to) + FR_WALK_D);
	}
	array<int> frPick;
	array<int> frSeen;
	for (int frTry = 0; (frTry < FR_TRIES) && (int(frPick.length()) < FR_CAND); ++frTry) {
		int frB = -1;
		float frBs = 0.f;
		for (uint frI = 0; frI < gFrVc.length(); ++frI) {
			if (frSeen.find(int(frI)) >= 0)
				continue;
			const float frS = gFrVc[frI] / (frF.at.distance2D(AIFloat3(gFrVx[frI], 0.f, gFrVz[frI])) + FR_WALK_D);
			if ((frB < 0) || (frS > frBs)) {
				frB = int(frI);
				frBs = frS;
			}
		}
		if (frB < 0)
			break;
		frSeen.insertLast(frB);
		const AIFloat3 frBp(gFrVx[uint(frB)], 0.f, gFrVz[uint(frB)]);
		bool frDup = false;
		for (uint frJ = 0; frJ < frPick.length(); ++frJ)
			if (AIFloat3(gFrVx[uint(frPick[frJ])], 0.f, gFrVz[uint(frPick[frJ])]).distance2D(frBp) <= BT_CLUSTER)
				frDup = true;
		if (frDup || !ai.GroundConnected(frF.at, frBp))
			continue;
		frPick.insertLast(frB);
	}
	int frBest = -1;
	float frBestS = 0.f;
	for (uint frI = 0; frI < frPick.length(); ++frI) {
		const uint frV = uint(frPick[frI]);
		const AIFloat3 frVp(gFrVx[frV], 0.f, gFrVz[frV]);
		const float frS = gFrVc[frV] / (FrWay(frF.at, frVp) + FR_BUFFER_M) / (frF.at.distance2D(frVp) + FR_WALK_D);
		if ((frBest < 0) || (frS > frBestS)) {
			frBest = int(frV);
			frBestS = frS;
		}
	}
	if (frBest >= 0) {
		const AIFloat3 frTo(gFrVx[uint(frBest)], 0.f, gFrVz[uint(frBest)]);
		if (!frHas) {
			FrSetTarget(frF, frTo, frBestS, frF.toOk ? "gone" : "new");
		} else {
			frF.val = frCurS;
			if (frTo.distance2D(frF.to) <= BT_CLUSTER) {
				frF.shAt = -1;
			} else if (frBestS >= FR_SHIFT * frCurS) {
				if ((frF.shAt < 0) || (frTo.distance2D(frF.shTo) > BT_CLUSTER)) {
					frF.shAt = ai.frame;
					frF.shTo = frTo;
				} else if (ai.frame - frF.shAt >= FR_SHIFT_S * SECOND) {
					FrSetTarget(frF, frTo, frBestS, "shift");
				}
			} else {
				frF.shAt = -1;
			}
		}
	} else if (frHas) {
		frF.val = frCurS;
		frF.shAt = -1;
	} else {
		if (frF.toOk && frF.tlOk && (ai.frame - frF.tlAt >= FR_TLOG_S * SECOND)) {
			frF.tlAt = ai.frame;
			frF.tlOk = false;
			FrLog(frF, "target none");
		}
		frF.toOk = false;
		frF.val = 0.f;
		frF.shAt = -1;
	}
	frF.tIds.resize(0);
	if (frF.toOk) {
		for (uint frI = 0; frI < gFrVp.length(); ++frI) {
			const float frDx = gFrVx[frI] - frF.to.x;
			const float frDz = gFrVz[frI] - frF.to.z;
			if (frDx * frDx + frDz * frDz <= BT_CLUSTER * BT_CLUSTER)
				frF.tIds.insertLast(gFrVid[frI]);
		}
	}
}

// is this place inside the box round the far half of front frI's line (FR_FAR_R out)
bool FrInFarBox(uint frI, float frPx, float frPz)
{
	const uint frB = frI * 4;
	return (frPx >= gFrFfb[frB]) && (frPx <= gFrFfb[frB + 1]) && (frPz >= gFrFfb[frB + 2]) && (frPz <= gFrFfb[frB + 3]);
}

// D3: a point of theirs counts at the front nearest to it among those it is near (a unit: within FR_FOE_R of the place or FR_FOE_TGT of
// the target; a turret: within FR_TUR_R of the target), and at each front whose line to its target it stands near (FR_FOE_LINE;
// a turret FR_TUR_R). kind: 0 a unit in sight, 1 a unit remembered, 2 a turret.
void FrCountPt(float frPx, float frPz, float frW, int frKind)
{
	const uint frN = gFrF.length();
	int frNear = -1;
	float frNd = 0.f;
	int frFar = -1;      // the front whose line's far half it stands nearest to, within FR_FAR_R, when it counts nowhere else
	float frFd = 0.f;
	float frGot = 0.f;   // what was counted of it
	for (uint frI = 0; frI < frN; ++frI) {
		const float frDx = frPx - gFrFax[frI];
		const float frDz = frPz - gFrFaz[frI];
		const float frD2 = frDx * frDx + frDz * frDz;
		bool frNr = (frKind != 2) && (frD2 <= FR_FOE_R * FR_FOE_R);
		bool frLn = false;
		if (gFrFhas[frI]) {
			const float frTx = frPx - gFrFtx[frI];
			const float frTz = frPz - gFrFtz[frI];
			const float frTr = (frKind == 2) ? FR_TUR_R : FR_FOE_TGT;
			const float frLr = (frKind == 2) ? FR_TUR_R : FR_FOE_LINE;
			if (frTx * frTx + frTz * frTz <= frTr * frTr)
				frNr = true;
			const uint frB = frI * 4;   // the box round the line first: most points are outside it
			if ((frPx >= gFrFlb[frB]) && (frPx <= gFrFlb[frB + 1]) && (frPz >= gFrFlb[frB + 2]) && (frPz <= gFrFlb[frB + 3]))
				frLn = (FrSegD2(frPx, frPz, gFrFax[frI], gFrFaz[frI], gFrFdx[frI], gFrFdz[frI], gFrFl2[frI]) <= frLr * frLr);
		}
		if (gFrFho[frI] && (ai.frame - gFrFoa[frI] < FR_OLD_S * SECOND)) {   // an attack that changed its target in the last FR_OLD_S: theirs
			const float frOx = frPx - gFrFox[frI];                          // near the old one count, as ours do (the same radius)
			const float frOz = frPz - gFrFoz[frI];
			if (frOx * frOx + frOz * frOz <= FR_OLD_R * FR_OLD_R)
				frNr = true;
		}
		gFrQL[frI] = frLn;
		if (frLn) {
			FrFront@ frL = gFrF[frI];
			if (frKind == 0)
				frL.seenM += frW;
			else if (frKind == 1)
				frL.remM += frW;
			else
				frL.turM += frW;
			frGot += frW;
		} else if (!frNr && (frKind != 2) && gFrFhas[frI] && FrInFarBox(frI, frPx, frPz)) {
			const float frFh = FrSegD2(frPx, frPz, gFrFax[frI] + gFrFdx[frI] * 0.5f, gFrFaz[frI] + gFrFdz[frI] * 0.5f,
				gFrFdx[frI] * 0.5f, gFrFdz[frI] * 0.5f, gFrFl2[frI] * 0.25f);
			if ((frFh <= FR_FAR_R * FR_FAR_R) && ((frFar < 0) || (frFh < frFd))) {
				frFar = int(frI);
				frFd = frFh;
			}
		}
		if (frNr && ((frNear < 0) || (frD2 < frNd))) {
			frNear = int(frI);
			frNd = frD2;
		}
	}
	if ((frNear >= 0) && !gFrQL[uint(frNear)]) {
		FrFront@ frNf = gFrF[uint(frNear)];
		if (frKind == 0)
			frNf.seenM += frW;
		else if (frKind == 1)
			frNf.remM += frW;
		else
			frNf.turM += frW;
		frGot += frW;
	}
	if ((frGot <= 0.f) && (frFar >= 0)) {   // beyond the usual reach but on the way to the target: at half weight
		FrFront@ frFf = gFrF[uint(frFar)];
		if (frKind == 0)
			frFf.seenM += 0.5f * frW;
		else
			frFf.remM += 0.5f * frW;
		frGot = 0.5f * frW;
	}
}

// apex-patch (local) 210 D3: with the seen count a turret counts at the nearest front whose route (its place to its target, or its place
// alone) its own range plus FR_TUR_PAD reaches, and at that one only
void FrCountTower(float frPx, float frPz, float frW, float frRng, float frTw)
{
	const float frRr = frRng + FR_TUR_PAD;
	int frBest = -1;
	float frBd = 0.f;
	for (uint frI = 0; frI < gFrF.length(); ++frI) {
		const float frD2 = FrSegD2(frPx, frPz, gFrFax[frI], gFrFaz[frI], gFrFdx[frI], gFrFdz[frI], gFrFl2[frI]);
		if ((frD2 <= frRr * frRr) && ((frBest < 0) || (frD2 < frBd))) {
			frBest = int(frI);
			frBd = frD2;
		}
	}
	if (frBest >= 0)
		gFrF[uint(frBest)].turM += frW * frTw;
}

// D3, step 4 of a look, first call: each front's line, its boxes and its old target, and the count reset
void FrCountInit()
{
	const uint frN = gFrF.length();
	gFrFlb.resize(0);
	gFrFfb.resize(0);
	gFrFoa.resize(0);
	gFrCur = 0;
	gFrFax.resize(0);
	gFrFaz.resize(0);
	gFrFtx.resize(0);
	gFrFtz.resize(0);
	gFrFdx.resize(0);
	gFrFdz.resize(0);
	gFrFl2.resize(0);
	gFrFox.resize(0);
	gFrFoz.resize(0);
	gFrFhas.resize(0);
	gFrFho.resize(0);
	gFrQL.resize(0);
	for (uint frI = 0; frI < frN; ++frI) {
		FrFront@ frF = gFrF[frI];
		frF.seenM = 0.f;
		frF.remM = 0.f;
		frF.turM = 0.f;
		gFrFax.insertLast(frF.at.x);
		gFrFaz.insertLast(frF.at.z);
		gFrFtx.insertLast(frF.toOk ? frF.to.x : 0.f);
		gFrFtz.insertLast(frF.toOk ? frF.to.z : 0.f);
		const float frDx = frF.toOk ? (frF.to.x - frF.at.x) : 0.f;
		const float frDz = frF.toOk ? (frF.to.z - frF.at.z) : 0.f;
		gFrFdx.insertLast(frDx);
		gFrFdz.insertLast(frDz);
		gFrFl2.insertLast(frDx * frDx + frDz * frDz);
		gFrFhas.insertLast(frF.toOk);
		const bool frOld = frF.oldOk && (frF.st == HOP_GO);
		gFrFho.insertLast(frOld);
		gFrFox.insertLast(frOld ? frF.oldTo.x : 0.f);
		gFrFoz.insertLast(frOld ? frF.oldTo.z : 0.f);
		gFrFoa.insertLast(frF.oldAt);
		gFrQL.insertLast(false);
		// the boxes: round the whole line (the widest radius of the line test) and round its far half (FR_FAR_R)
		const float frAx = frF.at.x;
		const float frAz = frF.at.z;
		const float frTx = frAx + frDx;
		const float frTz = frAz + frDz;
		const float frMx = frAx + frDx * 0.5f;
		const float frMz = frAz + frDz * 0.5f;
		gFrFlb.insertLast(((frAx < frTx) ? frAx : frTx) - FR_FOE_LINE);
		gFrFlb.insertLast(((frAx < frTx) ? frTx : frAx) + FR_FOE_LINE);
		gFrFlb.insertLast(((frAz < frTz) ? frAz : frTz) - FR_FOE_LINE);
		gFrFlb.insertLast(((frAz < frTz) ? frTz : frAz) + FR_FOE_LINE);
		gFrFfb.insertLast(((frMx < frTx) ? frMx : frTx) - FR_FAR_R);
		gFrFfb.insertLast(((frMx < frTx) ? frTx : frMx) + FR_FAR_R);
		gFrFfb.insertLast(((frMz < frTz) ? frMz : frTz) - FR_FAR_R);
		gFrFfb.insertLast(((frMz < frTz) ? frTz : frMz) + FR_FAR_R);
	}
}

// step 4 of a look, repeated: up to FR_COUNT_STEP of their points (their units, then their turrets), from the cursor. True when all
// are counted and the shares are set.
bool FrCountStep()
{
	const uint frN = gFrF.length();
	const int frNu = int(gFrUw.length());
	const int frTot = frNu + int(gFrTm.length());
	const bool frSnOn = SeenOn();   // apex-patch (local) 210
	const float frTurW = frSnOn ? ai.GetTunable("apex_front_tur_w", TUNE_FRONT_TUR_W) : 1.f;
	int frDone = 0;
	while ((gFrCur < frTot) && (frDone < FR_COUNT_STEP)) {
		if (gFrCur < frNu) {
			const uint frU = uint(gFrCur);
			FrCountPt(gFrUx[frU], gFrUz[frU], gFrUw[frU], gFrUl[frU] ? 0 : 1);
		} else {
			const uint frT = uint(gFrCur - frNu);
			if (frSnOn)   // apex-patch (local) 210: the nearest front whose route the turret reaches
				FrCountTower(gFrTx[frT], gFrTz[frT], gFrTm[frT], gFrTr[frT], frTurW);
			else
				FrCountPt(gFrTx[frT], gFrTz[frT], gFrTm[frT], 2);
		}
		++gFrCur;
		++frDone;
	}
	if (gFrCur < frTot)
		return false;
	// the army we believe in and could not place (foemem put it back at their base): the equal share per front
	// apex-patch (local) 210: none with the seen count, which counts only what is seen now
	const float frFoe = frSnOn ? 0.f : FoeArmyM();
	gFrUnplaced = (frFoe > gFrPlacedM) ? (frFoe - gFrPlacedM) : 0.f;
	for (uint frI = 0; frI < frN; ++frI) {
		FrFront@ frF = gFrF[frI];
		frF.shareM = gFrUnplaced / float(frN);
		frF.theirs = frF.seenM + frF.remM + frF.shareM + frF.turM;
	}
	return true;
}

// D5: the state of each front
void FrDecide(bool frEst, bool frTeam)
{
	const float frAtBase = ai.GetTunable("apex_local_push_at", TUNE_LOCAL_PUSH_AT);
	const float frAt = FlgPushAtOr(frAtBase);   // apex-patch (local) 214: the float bar while the team floats
	const float frBackAt = FlgPushBackOr(ai.GetTunable("apex_local_push_back", TUNE_LOCAL_PUSH_BACK));   // apex-patch (local) 211: the end line (FR_END_AT in 207); 214: the float one
	for (uint frI = 0; frI < gFrF.length(); ++frI) {
		FrFront@ frF = gFrF[frI];
		float frFala = 0.f;
		for (uint frJ = 0; frJ < frF.seats.length(); ++frJ)
			frFala += ai.ReadTeamValue(frF.seats[frJ], TV_FALA, 0.f);
		const float frR = frF.ours / ((frF.theirs > 1.f) ? frF.theirs : 1.f);
		frF.ratio = frR;
		// ACCEPTED: "metal lost" is the net drop of the seats' finished armies between two looks; what was finished meanwhile hides some.
		if (frF.st == HOP_GO) {   // the seats' finished armies, less what fell between two looks
			if ((frF.falaPrev >= 0.f) && (frFala < frF.falaPrev))
				frF.lostM += frF.falaPrev - frFala;
			frF.falaPrev = frFala;
		} else {
			frF.falaPrev = -1.f;
		}
		if (frTeam) {   // the team attacks: no local decisions, and a front that was attacking joins it
			if (frF.st != HOP_HOLD)
				FrEnd(frF, "team", false);
			frF.sureAt = -1;
			frF.underAt = -1;
			continue;
		}
		if (frF.st == HOP_HOLD) {
			const bool frCan = frEst && frF.toOk && (frF.ours >= FR_MIN_M) && (frR >= frAt) && !frF.alarm
				&& (ai.frame >= frF.restTo);
			if (!frCan) {
				frF.sureAt = -1;
			} else if (frF.sureAt < 0) {
				frF.sureAt = ai.frame;
			} else if (ai.frame - frF.sureAt >= FR_SURE_S * SECOND) {
				frF.st = HOP_GATHER;
				frF.stAt = ai.frame;
				frF.startAt = ai.frame;
				frF.sureAt = -1;
				frF.underAt = -1;
				frF.lostM = 0.f;
				frF.kills = 0;
				frF.falaPrev = -1.f;
				FrLog(frF, "gather");
				if ((frAt < frAtBase) && (frR < frAtBase))   // apex-patch (local) 214: the lower bar of a floating team started it
					AiLog(Factory::T() + "apex: float-push t=" + ai.teamId + " kind=front ratio=" + formatFloat(frR, "", 0, 2)
						+ " at=" + formatFloat(frAt, "", 0, 2) + " ours=" + int(frF.ours) + " theirs=" + int(frF.theirs));
			}
			continue;
		}
		string frWhy = "";
		if (frF.alarm)
			frWhy = "alarm";
		else if (!frF.toOk)
			frWhy = "target";
		else if (!frEst)
			frWhy = "noest";
		else if (frF.ours <= 1.f)   // the army alone decides, main groups or raid squads: none left ends it
			frWhy = "noarmy";
		if (frR < frBackAt) {
			if (frF.underAt < 0) {
				frF.underAt = ai.frame;
				frF.underPub = gFrLookPub;
			}
		} else {
			frF.underAt = -1;
		}
		// 211: with the seen count the list is renewed once a registry sweep (about 5 s), so the turn-back needs two looks on two publications
		if ((frWhy == "") && (frF.underAt >= 0) && (ai.frame - frF.underAt >= FR_END_S * SECOND)
			&& (!SeenOn() || (gFrLookPub != frF.underPub)))
			frWhy = "weak";   // apex-patch (local) 211: was "ratio"
		if (frWhy != "") {
			FrEnd(frF, frWhy, true);
			continue;
		}
		if ((frF.st == HOP_GATHER) && ((frF.nearM >= HOP_GATHER_SHARE * frF.ours) || (ai.frame - frF.stAt >= HOP_GATHER_S * SECOND))) {
			frF.st = HOP_GO;
			frF.stAt = ai.frame;
			FrLog(frF, "go");
		}
	}
}

// D5: a seat of another front whose point is within apex_local_join_r (211; FAL_REACH in 207) of an attacking front joins it while its own
// front, without that seat's army, is still at the start line (the end line once it has joined) or has no enemy; and no alarm stands
// at its own front
void FrJoin(bool frTeam)
{
	const uint frNs = gFrSId.length();
	const float frAt = FlgPushAtOr(ai.GetTunable("apex_local_push_at", TUNE_LOCAL_PUSH_AT));   // apex-patch (local) 214: the float bar while the team floats
	const float frBackAt = FlgPushBackOr(ai.GetTunable("apex_local_push_back", TUNE_LOCAL_PUSH_BACK));   // apex-patch (local) 211: the line a joined seat's own front must stay over; 214: the float one
	const float frJoinR = ai.GetTunable("apex_local_join_r", TUNE_LOCAL_JOIN_R);   // 211: FAL_REACH in 207
	gFrSA.resize(0);
	for (uint frI = 0; frI < frNs; ++frI)
		gFrSA.insertLast(-1);
	if (frTeam)
		return;
	for (uint frI = 0; frI < frNs; ++frI) {
		FrFront@ frO = FrFindF(gFrSF[frI]);
		if (frO is null)
			continue;
		if (frO.st == HOP_GO) {
			gFrSA[frI] = frO.id;
			continue;
		}
		if ((frO.st != HOP_HOLD) || frO.alarm)
			continue;
		const int frPrev = FrPrevAtkOf(gFrSId[frI]);
		FrFront@ frBest = null;
		float frBd = 0.f;
		for (uint frJ = 0; frJ < gFrF.length(); ++frJ) {
			FrFront@ frA = gFrF[frJ];
			if ((frA.st != HOP_GO) || (frA.id == frO.id))
				continue;
			const float frD = AIFloat3(gFrSX[frI], 0.f, gFrSZ[frI]).distance2D(frA.at);
			if (frD > ((frPrev == frA.id) ? 1.2f : 1.f) * frJoinR)
				continue;
			// apex-patch (local) 211: the best target value, not the nearest front (the front it joined last time wins unless another is
			// worth FR_SHIFT times as much); 207 took the nearest within FAL_REACH
			const float frSc = frA.val * ((frPrev == frA.id) ? FR_SHIFT : 1.f);
			if ((frBest is null) || (frSc > frBd)) {
				@frBest = frA;
				frBd = frSc;
			}
		}
		if (frBest is null)
			continue;
		float frRest = frO.ours - ai.ReadTeamValue(gFrSId[frI], TV_LPO + frO.id, 0.f);
		if (frRest < 0.f)
			frRest = 0.f;
		const float frNeed = (frPrev == frBest.id) ? frBackAt : frAt;
		const float frOwnR = frRest / ((frO.theirs > 1.f) ? frO.theirs : 1.f);
		if ((frO.seenM + frO.remM + frO.turM < 1.f) || (frOwnR >= frNeed)) {
			gFrSA[frI] = frBest.id;
			if (frPrev != frBest.id)   // 211: a seat joins another front's attack
				AiLog(Factory::T() + "apex: front t=" + ai.teamId + " ev=join seat=" + gFrSId[frI] + " from=" + frO.id + " to=" + frBest.id
					+ " ownRatio=" + formatFloat(frOwnR, "", 0, 2));
		}
	}
}

// apex-patch (local) 212: true when no armed ground turret of theirs (a big gun is not in the list, 210) reaches, with its range and 100 more, the
// point apex_hold_ahead_win - HOP_AHEAD further from the front's place towards the enemy anchor (about where the seats' hold point would stand)
bool FrAheadSafe(const AIFloat3& in frP)
{
	const float frAhd = ai.GetTunable("apex_hold_ahead_win", TUNE_HOLD_AHEAD_WIN) - HOP_AHEAD;
	const AIFloat3 frFoe = Front::FoeAnchor();
	if ((frAhd <= 0.f) || !OnMap(frFoe))
		return true;
	const float frDx = frFoe.x - frP.x;
	const float frDz = frFoe.z - frP.z;
	const float frLen = sqrt(frDx * frDx + frDz * frDz);
	if (frLen <= 1.f)
		return true;
	const float frPx = frP.x + frDx * (frAhd / frLen);
	const float frPz = frP.z + frDz * (frAhd / frLen);
	const float frGunR = ai.GetTunable("apex_front_gun_r", TUNE_FRONT_GUN_R);
	for (uint frI = 0; (frI < gFrTx.length()) && (frI < gFrTz.length()) && (frI < gFrTr.length()); ++frI) {
		if (gFrTr[frI] >= frGunR)
			continue;
		const float frTx = gFrTx[frI] - frPx;
		const float frTz = gFrTz[frI] - frPz;
		const float frReach = gFrTr[frI] + 100.f;
		if (frTx * frTx + frTz * frTz <= frReach * frReach)
			return false;
	}
	return true;
}

void FrPublish()
{
	const uint frN = gFrF.length();
	ai.PublishTeamValue(TV_LPC, float(frN));
	for (uint frI = 0; frI < frN; ++frI) {
		FrFront@ frF = gFrF[frI];
		ai.PublishTeamValue(TV_LPI + int(frI), float(frF.id));
		ai.PublishTeamValue(TV_LPX + frF.id, frF.at.x);
		ai.PublishTeamValue(TV_LPZ + frF.id, frF.at.z);
		ai.PublishTeamValue(TV_LPTX + frF.id, frF.toOk ? frF.to.x : -1.f);
		ai.PublishTeamValue(TV_LPTZ + frF.id, frF.toOk ? frF.to.z : -1.f);
		ai.PublishTeamValue(TV_LPS + frF.id, float(frF.st));
		const bool frOld = frF.oldOk && (frF.st == HOP_GO);
		ai.PublishTeamValue(TV_LPQX + frF.id, frOld ? frF.oldTo.x : -1.f);
		ai.PublishTeamValue(TV_LPQZ + frF.id, frOld ? frF.oldTo.z : -1.f);
		ai.PublishTeamValue(TV_LPQF + frF.id, float(frF.oldAt));
		// apex-patch (local) 212: winning from FR_WIN_AT, until it falls under FR_WIN_OFF or an alarm stands; and only where no turret of theirs
		// covers the point ahead
		if (frF.alarm || (frF.ratio < FR_WIN_OFF))
			frF.win = false;
		else if (frF.ratio >= FR_WIN_AT)
			frF.win = true;
		ai.PublishTeamValue(TV_LPW + frF.id, (frF.win && FrAheadSafe(frF.at)) ? 1.f : 0.f);
	}
	array<Id>@ frMates = ai.GetTeamIds();
	for (uint frI = 0; (frMates !is null) && (frI < frMates.length()); ++frI) {
		const int frT = int(frMates[frI]);
		const int frX = gFrSId.find(frT);
		ai.PublishTeamValue(TV_LPM + frT, (frX >= 0) ? float(gFrSF[uint(frX)]) : -1.f);
		ai.PublishTeamValue(TV_LPA + frT, (frX >= 0) ? float(gFrSA[uint(frX)]) : -1.f);
	}
	gFrPrevSeat = gFrSId;
	gFrPrevFront = gFrSF;
	gFrPrevAtk = gFrSA;
	ai.PublishTeamValue(TV_LPF, float(ai.frame));
	gFrPubOk = true;
	gFrPubAt = ai.frame;
}

// every HopTick of the deciding seat: it leads; and the last publication, while it is valid, is kept fresh for the seats that read it
// (a look takes about 1 to 2 s, and the looks are 5 to 6 s apart, but HopTick comes only every 2 s)
void FrBeat()
{
	gFrLeadAt = ai.frame;
	if (gFrPubOk && (ai.frame - gFrPubAt <= FR_VALID_S * SECOND) && FrOn())
		ai.PublishTeamValue(TV_LPF, float(ai.frame));
}

// step 0 of a look: the fronts and what each seat says of them (cheap reads only)
void FrLookStart()
{
	FrGroup();
	gFrLookAt = ai.frame;
	if (gFrF.length() == 0) {
		FrJoin(true);   // sizes the seats' attack list
		FrPublish();
		return;
	}
	gFrEst = FoeMemReady() && (FoeArmyM() > 1.f);   // no army estimate yet: no attack
	for (uint frI = 0; frI < gFrF.length(); ++frI) {
		FrFront@ frF = gFrF[frI];
		if (frF.oldOk && (ai.frame - frF.oldAt >= FR_OLD_S * SECOND))
			frF.oldOk = false;
		float frS = 0.f;
		float frNr = 0.f;
		bool frAl = false;
		for (uint frJ = 0; frJ < gFrSId.length(); ++frJ) {
			frS += ai.ReadTeamValue(gFrSId[frJ], TV_LPO + frF.id, 0.f);
			frNr += ai.ReadTeamValue(gFrSId[frJ], TV_LPN + frF.id, 0.f);
		}
		for (uint frJ = 0; frJ < frF.seats.length(); ++frJ)
			if (FalAsks(frF.seats[frJ]))
				frAl = true;
		frF.ours = frS;
		frF.nearM = frNr;
		frF.alarm = frAl;
	}
	gFrPick = 0;
	gFrStep = 1;
}

// step 5 of a look: each front's state, who joins, what is published, the log lines
void FrLookDecide()
{
	const bool frTeam = (gHopLeadPhase != HOP_HOLD);
	FrDecide(gFrEst, frTeam);
	FrJoin(frTeam);
	FrPublish();
	for (uint frI = 0; frI < gFrF.length(); ++frI) {
		FrFront@ frF = gFrF[frI];
		if (frF.fresh)
			FrLog(frF, "new");
		else if (ai.frame >= frF.logAt)
			FrLog(frF, "stat");
	}
}

// The deciding seat's look. HopLead (every 5 s, in HopTick) sets gFrLeadGo; then one step of the look runs on each call of this, which
// is made from each chunk of the slow update (main.as UpdateChunk: every 3 frames with the DLL's frame hook, ten at once per 30
// frames without), while HopTick says this seat leads. Each step works on the arrays of the same look; no unit handle is kept:
// 0 the fronts and the seats' numbers; 1 their units from foemem; 2 their turrets and valuable buildings, FR_REG_STEP entries a call;
// 3 the target of one front a call; 4 the counts, FR_COUNT_STEP points a call; 5 the states, the joiners, the publishing.
// The counts come after the targets (they use each front's line to its target). A look ends early, to step 0 and nothing published,
// when this seat stops leading (FrNotLead, FrStop), the patch is off, or the look has taken more than FR_LOOK_MAX_S (logged once; the
// next look waits for HopLead's next turn, 5 s).
void FrStepTick()
{
	if (gFrStep == 0) {
		if (!gFrLeadGo)
			return;   // the usual case: nothing under way
		gFrLeadGo = false;
		if (!FrOn() || (gFrLeadAt < 0) || (ai.frame - gFrLeadAt > FR_LEAD_S * SECOND))
			return;
		{ double frT = Perf::T0(); FrLookStart(); Perf::Add("up.frgroup", frT); }
		return;
	}
	if (!FrOn() || (gFrLeadAt < 0) || (ai.frame - gFrLeadAt > FR_LEAD_S * SECOND) || (gFrF.length() == 0)) {
		gFrStep = 0;
		return;
	}
	if (ai.frame - gFrLookAt > FR_LOOK_MAX_S * SECOND) {
		AiLog(Factory::T() + "apex: front t=" + ai.teamId + " ev=look dropped step=" + gFrStep + " fronts=" + gFrF.length());
		gFrStep = 0;
		gFrLeadGo = false;
		return;
	}
	if (gFrStep == 1) {
		{ double frT = Perf::T0(); FrScanUnits(); Perf::Add("up.frunits", frT); }
		gFrStep = 2;
	} else if (gFrStep == 2) {
		bool frDone = false;
		{ double frT = Perf::T0(); frDone = FrScanRegStep(); Perf::Add("up.frreg", frT); }
		if (frDone)
			gFrStep = 3;
	} else if (gFrStep == 3) {
		if (gFrPick < int(gFrF.length())) {
			double frT = Perf::T0();
			FrPickTarget(gFrF[uint(gFrPick)]);
			Perf::Add("up.frprice", frT);
			++gFrPick;
		}
		if (gFrPick >= int(gFrF.length())) {
			FrCountInit();
			gFrStep = 4;
		}
	} else if (gFrStep == 4) {
		bool frDone = false;
		{ double frT = Perf::T0(); frDone = FrCountStep(); Perf::Add("up.frcount", frT); }
		if (frDone)
			gFrStep = 5;
	} else {
		{ double frT = Perf::T0(); FrLookDecide(); Perf::Add("up.frdecide", frT); }
		gFrStep = 0;
	}
}

// D6: the team's target is the best front's: the highest D4 value among those reachable from where the groups stand. Kept while a front
// still has it. False when there is none, and the nearest enemy as before is taken.
bool FrTeamTarget(const AIFloat3& in frFrom)
{
	if (!FrOn() || (gFrF.length() == 0))
		return false;
	if (gHopToOk) {
		for (uint frI = 0; frI < gFrF.length(); ++frI)
			if (gFrF[frI].toOk && (gFrF[frI].to.distance2D(gHopTo) <= 400.f))
				return true;
	}
	int frB = -1;
	for (uint frI = 0; frI < gFrF.length(); ++frI) {
		if (!gFrF[frI].toOk || ((frB >= 0) && (gFrF[frI].val <= gFrF[uint(frB)].val)))
			continue;
		if (ai.GroundConnected(frFrom, gFrF[frI].to))
			frB = int(frI);
	}
	if (frB < 0)
		return false;
	gHopTo = gFrF[uint(frB)].to;
	gHopToOk = true;
	return true;
}

}  // namespace Military
