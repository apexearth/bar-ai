namespace Air {

//------------------------------------------------------------------------------
// apex-patch (local) 188: FIGHTERS WITH NO ENEMY AIR TO FIGHT FLY WITH THE RAIDS (user 2026-12-20: "why so many idle units in
// base?"; at 107 min t8 held 275 fighters and the known enemy air had read 1,168 metal unchanged since 36 min, because a
// plane that died unseen stays in foemem for ever).
//
//  - D1 quiet sky: after apex_ftr_quiet_min minutes, with no armed enemy plane in sight or on radar, identified, for
//    apex_ftr_quiet_s seconds, by any seat. Each seat scans every second and publishes the frame of its last sighting; every
//    seat reads the latest, so one sighting ends the quiet for all of them within 2 s. Scouts, transports, constructors, a
//    plane only remembered and a blip with no def are no sighting;
//  - D2 home guard: per seat apex_ftr_guard_min fighters, or apex_ftr_guard_mul times the fighters that beat the planes seen
//    in the last apex_ftr_seen_s (the square-law count of every.as EvEscortThreatN), the more; the fighters nearest home,
//    advanced first. Every other finished fighter not guarding a scout or constructor is spare;
//  - D3 own raid: in a quiet sky every spare fighter at home goes with a wave of 3 or more bombers (wave.as BuildWave) and
//    never makes the launch wait. As before they guard the bombers on the way and break ahead at the target (the late
//    vanguard); they then spread over the known anti-air guns there, evenly, and fly on to the next gun until the raid ends;
//  - D4 ally raid: a seat that flies a raid (187) publishes its bombers' middle, the target, their number and speed every 2 s.
//    A seat with spare fighters joins the raid of at least apex_ftr_join_min bombers it can catch before the target (the
//    one with most bombers), flies to its middle and then acts as in D3. A value not renewed for apex_ftr_stale_s ends it;
//  - D5 building: in a quiet sky no fighter is bought, by any rule, once the fighters held and ordered reach the guard plus
//    the soak of patch 100 (FspFull); below that today's prices apply, and the share of air defence meant for fighters stays
//    with fighters;
//  - D6: with the quiet over every rule of today is back at once; a fighter on a raid finishes it.
//
// Every fighter has one owner: the wave (gWave), a cover (gCoverUnit), a hunt (gHunters), a scout flight (gFlightOut), a
// constructor escort (Market::EscortOf), a raid of this patch (gFspId), or nobody (home). A fighter is put on gFspId before it
// leaves its task, and HoldsUnit answers "held" for it, so the election leaves it alone. Fighters are never script-free
// (SetScriptFree is for stock-controlled units; with this wing in our hands they are not stock's), as Vanguard and Cover.
// apex_ftr_spare 0 = exactly as before 188.
//------------------------------------------------------------------------------

const string TV_FSP_SEEN = "fspseen";   // frame of this seat's last sighting of an armed enemy plane
const string TV_FSP_RT = "fsprt";       // frame of this seat's last raid value
const string TV_FSP_ON = "fspon";       // 1 while this seat flies a raid
const string TV_FSP_MX = "fspmx";       // the middle of its bombers
const string TV_FSP_MZ = "fspmz";
const string TV_FSP_TX = "fsptx";       // the raid's target
const string TV_FSP_TZ = "fsptz";
const string TV_FSP_N = "fspn";         // bombers flying
const string TV_FSP_V = "fspv";         // their speed

int gFspSw = -1;
bool FspSwitch()
{
	if (gFspSw < 0)
		gFspSw = (ai.GetTunable("apex_ftr_spare", TUNE_FTR_SPARE) > 0.f) ? 1 : 0;
	return gFspSw > 0;
}

// The patch is on and this wing is ours (not the stock army's: its aircraft take no orders from here).
bool FspOn()
{
	if (!FspSwitch())
		return false;
	return !(Military::StockArmy() && !Military::OurAir());
}

bool gFspQuiet = false;     // the sky is quiet (D1), read once a second
int gFspSeenOwn = -1;       // frame this seat last saw an armed plane
int gFspSeenAny = -1;       // the latest frame any seat did
int gFspSkyAt = 0;
int gFspTickAt = 0;
int gFspLogAt = 0;
int gFspGuardN = 8;         // this seat's home guard, read once a second
array<float> gFspPkP(10, 0.f);    // per minute of the last ten: the most hp x dps of their planes seen at once
array<int> gFspPkM(10, -1000);    // ...and the minute each bucket holds
bool gFspFull = false;
int gFspFullAt = -1000000;
bool gFspWaveQ = false;     // the wave out was built in a quiet sky: its fighters break ahead onto the guns (Vanguard)
bool gFspPubOn = false;

bool FspQuietNow()
{
	return gFspQuiet && FspOn();
}

// ---- D1 + D2: the sky, once a second --------------------------------------------------------

// The fighters that beat the planes seen in the last win minutes: the square-law count of every.as EvEscortThreatN on the
// most hp x dps of them seen at once.
int FspThreatN(int win)
{
	CCircuitDef@ fspD = ((gFighter !is null) && (Have(gPlant2) > 0)) ? gFighter : gFighter1;
	if (fspD is null)
		return 0;
	const float fspHp = Catalog::gHealth[int(fspD.id)];
	const float fspDps = NaAirDps(int(fspD.id));
	if ((fspHp <= 0.f) || (fspDps <= 0.f))
		return 0;
	const int fspNow = ai.frame / MINUTE;
	float fspPk = 0.f;
	for (uint fspI = 0; fspI < gFspPkP.length(); ++fspI) {
		if ((fspNow - gFspPkM[fspI] < win) && (gFspPkP[fspI] > fspPk))
			fspPk = gFspPkP[fspI];
	}
	if (fspPk <= 0.f)
		return 0;
	return int(ceil(sqrt(fspPk / (fspHp * fspDps))));
}

void FspLog(const string& in why)
{
	int fspGuard = 0;
	int fspSpare = 0;
	FspCensus(fspGuard, fspSpare);
	int fspAlly = 0;
	for (uint fspI = 0; fspI < gFspSrc.length(); ++fspI) {
		if (gFspSrc[fspI] >= 0)
			++fspAlly;
	}
	const int fspOwn = gWaveFighters;
	AiLog(Factory::T() + "apex: ftr-spare t=" + ai.teamId + " quiet=" + (gFspQuiet ? 1 : 0)
		+ " seenS=" + ((gFspSeenAny < 0) ? -1 : ((ai.frame - gFspSeenAny) / SECOND))
		+ " guard=" + fspGuard + " spare=" + fspSpare + " out=" + (fspOwn + fspAlly) + " own/ally=" + fspOwn + "/" + fspAlly
		+ " want=" + (gFspGuardN + SoakWantN()) + " have=" + Fighters() + " why=" + why);
}

void FspSkyTick()
{
	if (ai.frame < gFspSkyAt)
		return;
	gFspSkyAt = ai.frame + SECOND;
	const int fspQuietMin = int(ai.GetTunable("apex_ftr_quiet_min", TUNE_FTR_QUIET_MIN)) * MINUTE;
	const int fspQuietF = int(ai.GetTunable("apex_ftr_quiet_s", TUNE_FTR_QUIET_S)) * SECOND;
	const int fspSeenS = int(ai.GetTunable("apex_ftr_seen_s", TUNE_FTR_SEEN_S));
	int fspFrom = fspQuietMin - fspSeenS * SECOND;   // nothing before it can matter: the quiet starts at fspQuietMin
	if (fspFrom < 0)
		fspFrom = 0;
	if (ai.frame >= fspFrom) {
		float fspHp = 0.f;
		float fspDps = 0.f;
		bool fspSeen = false;
		const int fspTotal = aiEnemyMgr.GetEnemyUnitTotal();
		for (int fspE = 0; fspE < fspTotal; ++fspE) {
			const int fspDef = aiEnemyMgr.GetEnemyUnitDefAt(fspE);
			// ACCEPTED: a blip with no def (0) is no sighting; the guard and the ground anti-air cover it
			if ((fspDef <= 0) || (fspDef > Catalog::gDefCount) || !Catalog::gFlyer[fspDef] || !Catalog::gMobile[fspDef]
				|| Catalog::gBuilder[fspDef] || (Catalog::gPower[fspDef] <= 1.f) || Market::IsLiftDef(fspDef))
				continue;
			const int fspLos = aiEnemyMgr.GetEnemyUnitLosAt(fspE);
			// in sight or on radar now (1, 2); a plane only remembered (neither bit) is no sighting
			if ((fspLos < 0) || ((fspLos & (8 | 32 | 64)) != 0) || ((fspLos & 3) == 0))
				continue;
			fspSeen = true;
			const float fspA = NaAirDps(fspDef);
			if (fspA > 0.f) {
				fspHp += Catalog::gHealth[fspDef];
				fspDps += fspA;
			}
		}
		if (fspSeen) {
			gFspSeenOwn = ai.frame;
			ai.PublishTeamValue(TV_FSP_SEEN, float(ai.frame));
		}
		const int fspBm = ai.frame / MINUTE;
		const uint fspBi = uint(fspBm % 10);
		if (gFspPkM[fspBi] != fspBm) {
			gFspPkM[fspBi] = fspBm;
			gFspPkP[fspBi] = 0.f;
		}
		if (fspHp * fspDps > gFspPkP[fspBi])
			gFspPkP[fspBi] = fspHp * fspDps;
	}
	int fspLatest = gFspSeenOwn;
	if (gMatesCache is null)
		@gMatesCache = ai.GetTeamIds();
	array<Id>@ fspMs = gMatesCache;
	for (uint fspM = 0; (fspMs !is null) && (fspM < fspMs.length()); ++fspM) {
		const int fspV = int(ai.ReadTeamValue(int(fspMs[fspM]), TV_FSP_SEEN, -1.f));
		if (fspV > fspLatest)
			fspLatest = fspV;
	}
	gFspSeenAny = fspLatest;
	int fspWin = fspSeenS / 60;
	if (fspWin > 10)
		fspWin = 10;
	if (fspWin < 1)
		fspWin = 1;
	gFspGuardN = int(ceil(ai.GetTunable("apex_ftr_guard_mul", TUNE_FTR_GUARD_MUL) * float(FspThreatN(fspWin))));
	const int fspGuardMin = int(ai.GetTunable("apex_ftr_guard_min", TUNE_FTR_GUARD_MIN));
	if (gFspGuardN < fspGuardMin)
		gFspGuardN = fspGuardMin;
	const bool fspQ = (ai.frame >= fspQuietMin) && ((fspLatest < 0) || (ai.frame - fspLatest >= fspQuietF));
	if (fspQ != gFspQuiet) {
		gFspQuiet = fspQ;
		gFspFullAt = -1000000;
		gFspLogAt = ai.frame + 60 * SECOND;
		FspLog(fspQ ? "quiet" : "enemy-air");
	}
}

// ---- D2: the pool, the guard, the spare ----------------------------------------------------------

// Finished fighters that are nobody's: not on the wave, a cover, a scout flight, a constructor's escort or a raid of this
// patch. A hunter is in it: in a quiet sky no plane is hunted. The lists are searched with the engine's find, not a script
// loop per fighter (a big raid out made that 350,000 steps a tick).
void FspPool(array<CCircuitUnit@>& pool)
{
	pool.resize(0);
	for (int fspPass = 0; fspPass < 2; ++fspPass) {
		CCircuitDef@ fspFd = (fspPass == 0) ? gFighter : gFighter1;
		if (fspFd is null)
			continue;
		array<CCircuitUnit@>@ fspUs = Commanded(fspFd, Builder::gHomePos, 0.f);
		if (fspUs is null)
			continue;
		for (uint fspK = 0; fspK < fspUs.length(); ++fspK) {
			CCircuitUnit@ fspU = fspUs[fspK];
			if ((fspU is null) || (gWave.find(fspU.id) >= 0) || (gCoverUnit.find(fspU.id) >= 0) || (gFspId.find(fspU.id) >= 0)
				|| (gFlightOut.find(fspU.id) >= 0) || (Market::EscortOf(fspU.id) >= 0))
				continue;
			pool.insertLast(fspU);
		}
	}
}

// The order of the guard: advanced fighters first, then the nearest home.
float FspKey(CCircuitUnit@ u)
{
	const float fspAdv = ((gFighter !is null) && (int(u.circuitDef.id) == int(gFighter.id))) ? 0.f : 1000000.f;
	return fspAdv + (Builder::gHomeSet ? u.GetPos(ai.frame).distance2D(Builder::gHomePos) : 0.f);
}

// The first `guard` of the pool by that order are the guard; what is left of it goes to spare.
void FspSplit(array<CCircuitUnit@>& pool, uint guard, array<CCircuitUnit@>& spare)
{
	spare.resize(0);
	const uint fspN = pool.length();
	if (fspN <= guard)
		return;
	if (guard == 0) {
		for (uint fspI = 0; fspI < fspN; ++fspI)
			spare.insertLast(pool[fspI]);
		return;
	}
	array<float> fspKey(fspN, 0.f);
	array<float> fspSort(fspN, 0.f);
	for (uint fspA = 0; fspA < fspN; ++fspA) {
		fspKey[fspA] = FspKey(pool[fspA]);
		fspSort[fspA] = fspKey[fspA];
	}
	fspSort.sortAsc();
	const float fspThr = fspSort[guard - 1];
	uint fspLess = 0;
	for (uint fspB = 0; fspB < fspN; ++fspB) {
		if (fspKey[fspB] < fspThr)
			++fspLess;
	}
	uint fspTies = 0;
	if (guard > fspLess)
		fspTies = guard - fspLess;
	for (uint fspC = 0; fspC < fspN; ++fspC) {
		if (fspKey[fspC] < fspThr)
			continue;
		if ((fspKey[fspC] == fspThr) && (fspTies > 0)) {
			--fspTies;
			continue;
		}
		spare.insertLast(pool[fspC]);
	}
}

void FspCensus(int& out guard, int& out spare)
{
	array<CCircuitUnit@> fspPool;
	FspPool(fspPool);
	array<CCircuitUnit@> fspSp;
	FspSplit(fspPool, uint((gFspGuardN > 0) ? gFspGuardN : 0), fspSp);
	const int fspSpN = int(fspSp.length());
	const int fspGdN = int(fspPool.length()) - fspSpN;
	spare = fspSpN;
	guard = fspGdN;
}

// ---- D3: the own wave --------------------------------------------------------------------------------

// BuildWave: in a quiet sky the fighters at home but the guard go with a wave of 3 or more bombers, and a wave of fewer
// takes none (99p: no fighters fly with under 3 bombers); outside a quiet sky 99p's half stays the rule. cand is what
// BuildWave gathered; go gets the ones that fly. False: today's half.
bool FspWaveSpare(array<CCircuitUnit@>& cand, int bombers, array<CCircuitUnit@>& go)
{
	go.resize(0);
	gFspWaveQ = false;
	if (!FspOn() || !gFspQuiet)
		return false;
	if (bombers < 3)
		return true;   // a raid of under 3 bombers takes no fighter in a quiet sky (go stays empty)
	array<CCircuitUnit@> fspPool;
	for (uint fspI = 0; fspI < cand.length(); ++fspI) {
		if ((FlightOutIdx(cand[fspI].id) >= 0) || (Market::EscortOf(cand[fspI].id) >= 0) || FspTouring(cand[fspI].id))
			continue;
		fspPool.insertLast(cand[fspI]);
	}
	FspSplit(fspPool, uint((gFspGuardN > 0) ? gFspGuardN : 0), go);
	for (uint fspJ = 0; fspJ < go.length(); ++fspJ)
		FspFreeHunter(go[fspJ]);
	gFspWaveQ = true;
	return true;
}

// A hunter that is taken into the wave or onto a raid leaves the hunt list AND its hunt task (the stock anti-air task would
// turn it round on the way). A fighter that hunts nothing is left as it is.
void FspFreeHunter(CCircuitUnit@ u)
{
	const int fspH = gHunters.find(u.id);
	if (fspH < 0)
		return;
	gHunters.removeAt(uint(fspH));   // a hunt of planes nobody sees is over
	IUnitTask@ fspT = u.task;
	if ((fspT !is null) && (fspT.GetType() != Task::Type::IDLE) && (fspT.GetType() != Task::Type::NIL))
		fspT.RemoveUnit(u);
}

// The point the own raid of a quiet-sky wave flies at, fixed at its launch (FspNoteLaunch): the live strike point
// (gStrikeAt) is overwritten by the best cell of every new sweep and would pull the fighters off the bombers.
bool gFspLaunchHas = false;
AIFloat3 gFspLaunchAt;

bool FspLaunchFixed()
{
	return gFspLaunchHas && gFspWaveQ && FspOn();
}

// Release (update.as): a wave built in a quiet sky has left for gStrikeAt.
void FspNoteLaunch()
{
	gFspLaunchHas = gFspWaveQ && FspOn() && gStrikeHas && OnMap(gStrikeAt);
	if (gFspLaunchHas)
		gFspLaunchAt = gStrikeAt;
}

// The late vanguard (flight.as): the wave's fighters of a quiet-sky launch go onto the guns.
bool FspVanguard(array<CCircuitUnit@>& go, const AIFloat3& in at)
{
	if (!gFspWaveQ || !FspOn() || (go.length() == 0))
		return false;
	for (uint fspI = 0; fspI < go.length(); ++fspI)
		FspTake(go[fspI], -1, int(fspI), at);
	AiLog(Factory::T() + "apex: air vanguard spare t=" + ai.teamId + " fighters=" + go.length()
		+ " at=" + int(at.x) + "," + int(at.z));
	return true;
}

// ---- the raids of this patch: one owner for each fighter --------------------------------------------

array<Id> gFspId;             // fighters on a raid of this patch
array<int> gFspSrc;           // -1 our own raid, else the seat whose raid
array<int> gFspSlot;          // -2 flying to the raid's middle, else the gun it works on (counted up)
array<int> gFspOrd;           // the frame of its last order
array<AIFloat3> gFspDest;     // where that order sent it
array<int> gFspLedT;          // per raid: the source,
array<int> gFspLedSent;       // the fighters taken,
array<int> gFspLedLost;       // those gone dead or given away,
array<int> gFspLedHome;       // and those sent home alive (the log ftr-raid is written when the raid has none left)
array<AIFloat3> gFspGun;      // the known anti-air guns that reach the raid's cell, by angle round it
array<float> gFspGunA;

bool FspTouring(Id id)
{
	return (gFspId.length() > 0) && (gFspId.find(id) >= 0);
}

// Fighters out with an ally's raid: not at home (HomeFighters, HeldFighters). Those on our own raid are in gWaveFighters.
int FspAllyOut()
{
	int fspN = 0;
	for (uint fspI = 0; fspI < gFspSrc.length(); ++fspI) {
		if (gFspSrc[fspI] >= 0)
			++fspN;
	}
	return fspN;
}

int FspLedger(int src)
{
	const int fspAt = gFspLedT.find(src);
	if (fspAt >= 0)
		return fspAt;
	gFspLedT.insertLast(src);
	gFspLedSent.insertLast(0);
	gFspLedLost.insertLast(0);
	gFspLedHome.insertLast(0);
	return int(gFspLedT.length()) - 1;
}

void FspLedgerClose()
{
	for (uint fspI = gFspLedT.length(); fspI > 0; --fspI) {
		const uint fspK = fspI - 1;
		if (gFspSrc.find(gFspLedT[fspK]) >= 0)
			continue;
		AiLog(Factory::T() + "apex: ftr-raid t=" + ai.teamId + " sent=" + gFspLedSent[fspK] + " lost=" + gFspLedLost[fspK]
			+ " home=" + gFspLedHome[fspK]);
		gFspLedT.removeAt(fspK);
		gFspLedSent.removeAt(fspK);
		gFspLedLost.removeAt(fspK);
		gFspLedHome.removeAt(fspK);
	}
}

// The fighter is on the list BEFORE it leaves its task: leaving it can re-elect it at once, and HoldsUnit must already
// answer "held".
void FspTake(CCircuitUnit@ u, int src, int slot, const AIFloat3& in to)
{
	gFspId.insertLast(u.id);
	gFspSrc.insertLast(src);
	gFspSlot.insertLast(slot);
	gFspOrd.insertLast(ai.frame);
	gFspDest.insertLast(to);
	const uint fspLi = uint(FspLedger(src));
	++gFspLedSent[fspLi];
	const int fspH = gHunters.find(u.id);
	if (fspH >= 0)
		gHunters.removeAt(uint(fspH));
	IUnitTask@ fspT = u.task;
	if ((fspT !is null) && (fspT.GetType() != Task::Type::IDLE) && (fspT.GetType() != Task::Type::NIL))
		fspT.RemoveUnit(u);
	u.CmdMoveTo(to);
}

// Off the list, home if it lives.
void FspRelease(uint k)
{
	CCircuitUnit@ fspU = ai.GetTeamUnit(gFspId[k]);
	const uint fspL = uint(FspLedger(gFspSrc[k]));
	if (fspU is null) {
		++gFspLedLost[fspL];
	} else {
		++gFspLedHome[fspL];
		if (Builder::gHomeSet)
			fspU.CmdMoveTo(Builder::gHomePos);
	}
	gFspId.removeAt(k);
	gFspSrc.removeAt(k);
	gFspSlot.removeAt(k);
	gFspOrd.removeAt(k);
	gFspDest.removeAt(k);
}

void FspReleaseSrc(int src)
{
	for (uint fspI = gFspId.length(); fspI > 0; --fspI) {
		if (gFspSrc[fspI - 1] == src)
			FspRelease(fspI - 1);
	}
	FspLedgerClose();
}

// The own raid is over (RecallWave) or a new one is built (BuildWave).
void FspEndOwn()
{
	gFspWaveQ = false;
	gFspLaunchHas = false;
	if (gFspId.length() > 0)
		FspReleaseSrc(-1);
}

void FspReleaseAll()
{
	for (uint fspI = gFspId.length(); fspI > 0; --fspI)
		FspRelease(fspI - 1);
	FspLedgerClose();
	if (gFspPubOn) {
		ai.PublishTeamValue(TV_FSP_ON, 0.f);
		gFspPubOn = false;
	}
}

// ---- D4: an ally's raid -------------------------------------------------------------------------------

// What this seat publishes while it flies a raid (187): the middle of its bombers, the target, their number and speed, with
// the frame, every 2 s; 0 as soon as it flies none.
void FspPubRaid()
{
	if (RfyLive() && !gRfyHome) {
		float fspX = 0.f;
		float fspZ = 0.f;
		float fspSpd = 0.f;
		int fspCnt = 0;
		for (uint fspI = 0; fspI < gRfyId.length(); ++fspI) {
			CCircuitUnit@ fspU = ai.GetTeamUnit(Id(gRfyId[fspI]));
			if (fspU is null)
				continue;
			const AIFloat3 fspP = fspU.GetPos(ai.frame);
			if (!OnMap(fspP))
				continue;
			fspX += fspP.x;
			fspZ += fspP.z;
			++fspCnt;
			if (fspSpd <= 0.f)
				fspSpd = Catalog::gSpeed[int(fspU.circuitDef.id)];
		}
		if (fspCnt > 0) {
			ai.PublishTeamValue(TV_FSP_MX, fspX / float(fspCnt));
			ai.PublishTeamValue(TV_FSP_MZ, fspZ / float(fspCnt));
			ai.PublishTeamValue(TV_FSP_TX, gRfyS.x);
			ai.PublishTeamValue(TV_FSP_TZ, gRfyS.z);
			ai.PublishTeamValue(TV_FSP_N, float(fspCnt));
			ai.PublishTeamValue(TV_FSP_V, fspSpd);
			ai.PublishTeamValue(TV_FSP_RT, float(ai.frame));
			ai.PublishTeamValue(TV_FSP_ON, 1.f);
			gFspPubOn = true;
			return;
		}
	}
	if (gFspPubOn) {
		ai.PublishTeamValue(TV_FSP_ON, 0.f);
		gFspPubOn = false;
	}
}

// How old a published raid may be and still be believed, in frames: apex_ftr_stale_s, at least three of the seat's own
// ticks. The air update runs every 4th cycle and a lagging host skips whole cycles (Perf::Stretch), so a seat renews its
// value every 4 * Stretch seconds at the slowest.
float FspStaleF()
{
	float fspS = ai.GetTunable("apex_ftr_stale_s", TUNE_FTR_STALE_S);
	const float fspC = 12.f * float(Perf::Stretch());
	if (fspC > fspS)
		fspS = fspC;
	return fspS * float(SECOND);
}

// The raid seat t flies, as it last published it, its middle moved on towards the target by the age of the value at the
// bombers' speed; false when it flies none or its value is older than FspStaleF.
bool FspReadRaid(int t, AIFloat3& out m, AIFloat3& out g, float& out n, float& out v)
{
	m = AIFloat3(0.f, 0.f, 0.f);
	g = AIFloat3(0.f, 0.f, 0.f);
	n = 0.f;
	v = 0.f;
	if (ai.ReadTeamValue(t, TV_FSP_ON, 0.f) < 0.5f)
		return false;
	const float fspRt = ai.ReadTeamValue(t, TV_FSP_RT, -1.f);
	if ((fspRt < 0.f) || (float(ai.frame) - fspRt > FspStaleF()))
		return false;
	AIFloat3 fspM(ai.ReadTeamValue(t, TV_FSP_MX, -1.f), 0.f, ai.ReadTeamValue(t, TV_FSP_MZ, -1.f));
	const AIFloat3 fspG(ai.ReadTeamValue(t, TV_FSP_TX, -1.f), 0.f, ai.ReadTeamValue(t, TV_FSP_TZ, -1.f));
	const float fspV = ai.ReadTeamValue(t, TV_FSP_V, 0.f);
	if (!OnMap(fspM) || !OnMap(fspG))
		return false;
	const float fspDx = fspG.x - fspM.x;
	const float fspDz = fspG.z - fspM.z;
	const float fspLen = sqrt(fspDx * fspDx + fspDz * fspDz);
	const float fspStep = fspV * (float(ai.frame) - fspRt) / float(SECOND);
	if (fspStep >= fspLen)
		fspM = fspG;   // it has had time to be over the target
	else if (fspLen >= 1.f)
		fspM = AIFloat3(fspM.x + fspDx / fspLen * fspStep, 0.f, fspM.z + fspDz / fspLen * fspStep);
	m = fspM;
	g = fspG;
	n = ai.ReadTeamValue(t, TV_FSP_N, 0.f);
	v = fspV;
	return true;
}

// Can a fighter at f, flying vf, meet bombers flying from m to the target tg at vb before they reach it? eta: seconds.
// The bombers are at m + u vb t (u the unit vector to the target); |m - f + u vb t| = vf t is a quadratic in t.
bool FspCatch(const AIFloat3& in f, float vf, const AIFloat3& in m, const AIFloat3& in tg, float vb, float& out eta)
{
	eta = 0.f;
	if ((vf <= 1.f) || (vb <= 1.f))
		return false;
	float fspUx = tg.x - m.x;
	float fspUz = tg.z - m.z;
	const float fspLen = sqrt(fspUx * fspUx + fspUz * fspUz);
	if (fspLen < 1.f)
		return false;   // they are over it
	fspUx /= fspLen;
	fspUz /= fspLen;
	const float fspDx = m.x - f.x;
	const float fspDz = m.z - f.z;
	const float fspA = vb * vb - vf * vf;
	const float fspB = 2.f * (fspDx * fspUx + fspDz * fspUz) * vb;
	const float fspC = fspDx * fspDx + fspDz * fspDz;
	float fspT = -1.f;
	if (abs(fspA) < 0.001f) {
		if (fspB < 0.f)
			fspT = -fspC / fspB;
	} else {
		const float fspDisc = fspB * fspB - 4.f * fspA * fspC;
		if (fspDisc < 0.f)
			return false;
		const float fspSq = sqrt(fspDisc);
		const float fspT1 = (-fspB - fspSq) / (2.f * fspA);
		const float fspT2 = (-fspB + fspSq) / (2.f * fspA);
		if ((fspT1 >= 0.f) && ((fspT2 < 0.f) || (fspT1 < fspT2)))
			fspT = fspT1;
		else if (fspT2 >= 0.f)
			fspT = fspT2;
	}
	if (fspT < 0.f)
		return false;
	eta = fspT;
	return fspT <= fspLen / vb;
}

// The known anti-air guns (static) that reach the cell at `at` of radius r, by angle round it, up to 64 of them (ACCEPTED: past
// 64 the first found are the ones used); reach: the longest of their ranges.
void FspGuns(const AIFloat3& in at, float r, float& out reach)
{
	gFspGun.resize(0);
	gFspGunA.resize(0);
	float fspReach = 0.f;
	reach = 0.f;
	const int fspTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int fspE = 0; fspE < fspTotal; ++fspE) {
		const int fspD = aiEnemyMgr.GetEnemyUnitDefAt(fspE);
		if ((fspD <= 0) || (fspD > Catalog::gDefCount) || Catalog::gMobile[fspD] || (Catalog::gAirRange[fspD] <= 1.f))
			continue;
		const int fspLos = aiEnemyMgr.GetEnemyUnitLosAt(fspE);
		if ((fspLos < 0) || ((fspLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 fspP = aiEnemyMgr.GetEnemyUnitPosAt(fspE);
		if (!OnMap(fspP) || (fspP.distance2D(at) > Catalog::gAirRange[fspD] + r) || (NaAirDps(fspD) <= 0.f))
			continue;
		if (Catalog::gAirRange[fspD] > fspReach)
			fspReach = Catalog::gAirRange[fspD];
		if (gFspGun.length() >= 64)
			continue;
		const float fspAng = atan2(fspP.z - at.z, fspP.x - at.x);
		uint fspAt = gFspGunA.length();
		while ((fspAt > 0) && (gFspGunA[fspAt - 1] > fspAng))
			--fspAt;
		gFspGunA.insertAt(fspAt, fspAng);
		gFspGun.insertAt(fspAt, fspP);
	}
	reach = fspReach;
}

// One raid's fighters, every 2 s: those flying to an ally's bombers follow their middle (and are let go when they can no
// longer catch it); those on the guns fly on to the next gun when they reach theirs. The raid is gone when its seat
// stops publishing it (10 s), or when our own strike is over: its fighters go home.
void FspTourSource(int src, float r)
{
	AIFloat3 fspMid;
	AIFloat3 fspTg;
	float fspN = 0.f;
	float fspV = 0.f;
	if (src < 0) {
		// the raid's own point, fixed at its launch: gStrikeAt/gStrikeHas are overwritten by every new sweep (and are
		// empty when a sweep finds nothing), which would send the fighters off the bombers or all home
		if (!gStrike || !gFspLaunchHas || !OnMap(gFspLaunchAt)) {
			FspReleaseSrc(src);
			return;
		}
		fspTg = gFspLaunchAt;
		fspMid = gFspLaunchAt;
	} else if (!FspReadRaid(src, fspMid, fspTg, fspN, fspV)) {
		FspReleaseSrc(src);
		return;
	}
	float fspReach = 0.f;
	FspGuns(fspTg, r, fspReach);
	const float fspTrig = r + ((fspReach > 0.f) ? fspReach : r);
	const bool fspAtTarget = (src < 0) || (fspMid.distance2D(fspTg) <= fspTrig);
	uint fspCnt = 0;
	for (uint fspI = 0; fspI < gFspSrc.length(); ++fspI) {
		if (gFspSrc[fspI] == src)
			++fspCnt;
	}
	uint fspSeq = 0;
	for (uint fspJ = gFspId.length(); fspJ > 0; --fspJ) {
		const uint fspK = fspJ - 1;
		if (gFspSrc[fspK] != src)
			continue;
		CCircuitUnit@ fspU = ai.GetTeamUnit(gFspId[fspK]);
		if (fspU is null) {
			FspRelease(fspK);
			continue;
		}
		const AIFloat3 fspUp = fspU.GetPos(ai.frame);
		if (gFspSlot[fspK] == -2) {
			if (!fspAtTarget) {
				float fspEta = 0.f;
				if (!FspCatch(fspUp, Catalog::gSpeed[int(fspU.circuitDef.id)], fspMid, fspTg, fspV, fspEta)) {
					FspRelease(fspK);   // the raid cannot be caught any more: it is left alone
					continue;
				}
				if ((fspU.CmdQueueSize() == 0) || (fspMid.distance2D(gFspDest[fspK]) > 200.f)) {
					fspU.CmdMoveTo(fspMid);
					gFspDest[fspK] = fspMid;
					gFspOrd[fspK] = ai.frame;
				}
				continue;
			}
			gFspSlot[fspK] = int(fspSeq);   // the bombers are within reach of the guns: break ahead onto them, spread evenly
		}
		++fspSeq;
		AIFloat3 fspDst = fspTg;
		if (gFspGun.length() > 0) {
			uint fspGi = uint(gFspSlot[fspK]) % gFspGun.length();
			fspDst = gFspGun[fspGi];
			if (fspUp.distance2D(fspDst) <= 250.f) {   // over its gun: on to the next
				++gFspSlot[fspK];
				fspGi = uint(gFspSlot[fspK]) % gFspGun.length();
				fspDst = gFspGun[fspGi];
			}
		} else if (fspCnt > 0) {
			fspDst = DecoyDest(fspTg, r, uint(gFspSlot[fspK]) % fspCnt, fspCnt);   // no gun known: over the target
		}
		if ((fspU.CmdQueueSize() == 0) || (fspDst.distance2D(gFspDest[fspK]) > 60.f)
			|| (ai.frame - gFspOrd[fspK] >= 20 * SECOND)) {
			fspU.CmdMoveTo(fspDst);
			gFspDest[fspK] = fspDst;
			gFspOrd[fspK] = ai.frame;
		}
	}
}

void FspTourTick()
{
	if (gFspId.length() == 0)
		return;
	for (uint fspI = gFspId.length(); fspI > 0; --fspI) {
		if (ai.GetTeamUnit(gFspId[fspI - 1]) is null)
			FspRelease(fspI - 1);   // dead or given away: off the list
	}
	array<int> fspSrcs;
	for (uint fspJ = 0; fspJ < gFspSrc.length(); ++fspJ) {
		if (fspSrcs.find(gFspSrc[fspJ]) < 0)
			fspSrcs.insertLast(gFspSrc[fspJ]);
	}
	const float fspR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	for (uint fspS = 0; fspS < fspSrcs.length(); ++fspS)
		FspTourSource(fspSrcs[fspS], fspR);
}

// The spare fighters join the raid of an ally that they can catch: the one with the most bombers, of at least
// apex_ftr_join_min.
void FspJoinTick()
{
	if (!gFspQuiet || !Builder::gHomeSet)
		return;
	if (gMatesCache is null)
		@gMatesCache = ai.GetTeamIds();
	array<Id>@ fspMs = gMatesCache;
	if (fspMs is null)
		return;
	const float fspMin = ai.GetTunable("apex_ftr_join_min", TUNE_FTR_JOIN_MIN);
	array<int> fspRT;
	array<float> fspRN;
	array<float> fspRV;
	array<AIFloat3> fspRM;
	array<AIFloat3> fspRG;
	for (uint fspI = 0; fspI < fspMs.length(); ++fspI) {
		const int fspT = int(fspMs[fspI]);
		if (fspT == ai.teamId)
			continue;
		AIFloat3 fspM;
		AIFloat3 fspG;
		float fspN = 0.f;
		float fspV = 0.f;
		if (!FspReadRaid(fspT, fspM, fspG, fspN, fspV) || (fspN < fspMin))
			continue;
		fspRT.insertLast(fspT);
		fspRN.insertLast(fspN);
		fspRV.insertLast(fspV);
		fspRM.insertLast(fspM);
		fspRG.insertLast(fspG);
	}
	if (fspRT.length() == 0)
		return;
	array<CCircuitUnit@> fspPool;
	FspPool(fspPool);
	array<CCircuitUnit@> fspSpare;
	FspSplit(fspPool, uint((gFspGuardN > 0) ? gFspGuardN : 0), fspSpare);
	if (fspSpare.length() == 0)
		return;
	array<int> fspJn(fspRT.length(), 0);
	array<float> fspJe(fspRT.length(), 0.f);
	for (uint fspK = 0; fspK < fspSpare.length(); ++fspK) {
		CCircuitUnit@ fspU = fspSpare[fspK];
		const float fspSpd = Catalog::gSpeed[int(fspU.circuitDef.id)];
		const AIFloat3 fspUp = fspU.GetPos(ai.frame);
		int fspBest = -1;
		float fspBestEta = 0.f;
		for (uint fspR = 0; fspR < fspRT.length(); ++fspR) {
			float fspEta = 0.f;
			if (!FspCatch(fspUp, fspSpd, fspRM[fspR], fspRG[fspR], fspRV[fspR], fspEta))
				continue;
			if ((fspBest < 0) || (fspRN[fspR] > fspRN[uint(fspBest)])) {
				fspBest = int(fspR);
				fspBestEta = fspEta;
			}
		}
		if (fspBest < 0)
			continue;
		FspTake(fspU, fspRT[uint(fspBest)], -2, fspRM[uint(fspBest)]);
		++fspJn[uint(fspBest)];
		fspJe[uint(fspBest)] += fspBestEta;
	}
	for (uint fspQ = 0; fspQ < fspRT.length(); ++fspQ) {
		if (fspJn[fspQ] > 0)
			AiLog(Factory::T() + "apex: ftr-join t=" + ai.teamId + " with=" + fspRT[fspQ] + " n=" + fspJn[fspQ]
				+ " eta=" + int(fspJe[fspQ] / float(fspJn[fspQ])));
	}
}

// ---- D5: the buying -----------------------------------------------------------------------------------

// The finished fighters at home that are nobody's (the pool, guard and spare together), read once a second.
int gFspHomeN = 0;
int gFspHomeAt = -1000000;
int FspHomeN()
{
	if (ai.frame < gFspHomeAt + SECOND)
		return gFspHomeN;
	gFspHomeAt = ai.frame;
	array<CCircuitUnit@> fspHp;
	FspPool(fspHp);
	gFspHomeN = int(fspHp.length());
	return gFspHomeN;
}

// In a quiet sky: the fighters held and ordered are at the guard plus the soak of patch 100 (production.as stops every
// fighter route, the AA role's share included, while this is true), and the guard itself is at home: fighters out on a
// raid count in the sum, but they do not make a missing home guard full. Read once a second.
bool FspFull()
{
	if (!gFspQuiet || !FspOn())
		return false;
	if (ai.frame < gFspFullAt + SECOND)
		return gFspFull;
	gFspFullAt = ai.frame;
	int fspHave = Fighters();
	if (gFighter !is null)
		fspHave += Brain::PendAnyOf(int(gFighter.id));
	if (gFighter1 !is null)
		fspHave += Brain::PendAnyOf(int(gFighter1.id));
	gFspFull = (fspHave >= gFspGuardN + SoakWantN()) && (FspHomeN() >= gFspGuardN);
	return gFspFull;
}

// A hunt is over in a quiet sky: its fighter goes back to the pool.
bool FspHuntStands(CCircuitUnit@ unit)
{
	if (!FspQuietNow())
		return false;
	const int fspH = gHunters.find(unit.id);
	if (fspH >= 0)
		gHunters.removeAt(uint(fspH));
	return true;
}

// ---- the tick -------------------------------------------------------------------------------------------

// Everything of this patch that needs the quick clock: the sky scan, the publishing of the raid, the vanguard's break-ahead,
// the tour of the raids. Air::Update (every 4th cycle, and fewer while the host lags) calls it, and so does the raid step
// that runs every cycle (update.as RaidStep, see the patch notes); each part has its own frame throttle, so a call on every
// cycle is harmless and one every 4 s still works.
void FspStep()
{
	if (!FspSwitch())
		return;
	if (!FspOn()) {
		FspQuiet();
		return;
	}
	FspSkyTick();
	if (ai.frame < gFspTickAt)
		return;
	gFspTickAt = ai.frame + 2 * SECOND;
	// the late vanguard of a quiet-sky wave is decided here too, not only every 4th cycle: the bombers fly 4 s between looks.
	// FspOn means the wing is ours, which is when Update runs VanguardWatch at all.
	if (gFspWaveQ && gVanguardDue)
		VanguardWatch();
	FspPubRaid();
	FspTourTick();
	FspJoinTick();
	FspLedgerClose();
	if (ai.frame >= gFspLogAt) {
		gFspLogAt = ai.frame + 60 * SECOND;
		FspLog("minute");
	}
}

// The stock army has the air (or the switch went off): nothing of this patch stays.
void FspQuiet()
{
	if (!FspSwitch())
		return;
	gFspQuiet = false;
	gFspWaveQ = false;
	gFspLaunchHas = false;
	FspReleaseAll();
}

}  // namespace Air
