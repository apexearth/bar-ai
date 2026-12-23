//------------------------------------------------------------------------------
// apex-patch (local) 205: PARALYZERS AGAINST STRONG DEFENCES, AND FINISHED (user 2026-12-20: "does ai ever build paralyzer?"; "can apex detect
// where there are strong static defenses? build where it can attack those"). Seen: 8 Paralyzer orders, none finished; the wish came only from
// losses to turrets, aimed at the group nearest those losses; a finished launcher fires only where one of our attack squads stands, and the
// units a script steers (184/202 heavies, squads taken by 191 or 204) are in no such squad. Spec
// docs/superpowers/specs/2026-12-20-apex-paralyzers-design.md. apex_emp_groups 0 = as before 205.
// D1 turret groups (TgpWalkStep), D2 rank (TgpRankOf), D3 who is served (TgpRefresh), D4 site (TgpGroupSite), D5 value (TgpPick, want_super.as),
// D6 crew, retry, dead orders (biggun.as widened to this class), D7 fire for steered units (TgpFireTick), D8 logs.
// ACCEPTED: turrets never seen are not in the list; two seats ordering for one group in the same seconds raise two; a launcher whose group is
// destroyed or whose front moved on stands idle and counts for no group; at most TGP_TMAX turrets and TGP_SEEDS groups are made per look;
// a walking heavy that enters the blast after the shot may be frozen too (LIVE-CHECK).
//------------------------------------------------------------------------------
namespace Market {

const string TV_EMPN = "empn";     // this seat's launchers (standing, rising or ordered): how many, at most TGP_PUB
const string TV_EMPX = "empx";     // + k: the place of its k-th launcher
const string TV_EMPZ = "empz";
const string TV_EMPD = "empd";     // + k: its def
const string TV_EMPFX = "empfx";   // the spot this seat's script last fired a launcher at
const string TV_EMPFZ = "empfz";
const string TV_EMPFF = "empff";   // ... and the frame
const string TV_EMPR = "empr";     // how many of this seat's launchers are ordered or rising
const string TV_EMPSN = "empsn";   // the units this seat's script steers: how many positions are published (at most TGP_STEER_PUB)
const string TV_EMPSX = "empsx";   // + k: the place of the k-th
const string TV_EMPSZ = "empsz";
const string TV_EMPSF = "empsf";   // ... and the frame they were published

const int TGP_STEP = 600;          // registry entries looked at per call
const uint TGP_TMAX = 1000;        // turrets kept per look, at most
const int TGP_SEED_STEP = 3;       // groups made per call
const uint TGP_SEEDS = 24;         // groups made per look, at most
const int TGP_GROUPS = 12;         // groups kept, the costliest
const int TGP_LOOK_S = 10;         // a look begins this often
const float TGP_JOIN_R = 600.f;    // D1: members within this of the costliest turret left
const float TGP_LINE_R = 1000.f;   // D2: a group this near the line from a front to its target ranks double
const float TGP_BAND = 200.f;      // D4: the site steps back toward home by this much
const float TGP_SITE_FRAC = 0.95f; // ... up to this share of the launcher's range
const int TGP_TRIES = 3;           // D4: groups tried per look
const float TGP_GAIN_CAP = 10000.f;   // D5: the group's metal at most ...
const float TGP_GAIN_S = 300.f;       // ... over this many seconds
const int TGP_PICK_S = 10;         // a site found is kept this long (while the groups served stay as they were)
const int TGP_NOPICK_S = 30;       // ... and one not found
const int TGP_PUB = 16;            // launchers a seat publishes
const float TGP_SAME_R = 60.f;     // one launcher seen by two sources (ledger, a seat's publication, a frame, a static, a fresh order) within this
const int TGP_PEND_S = 20;         // an order just taken counts as a launcher this long without the ledger
const int TGP_ST_STEP = 1000;      // allied statics looked at per call (3 floats each)
const int TGP_ST_S = 15;           // the allied statics are read this often
const int TGP_FIRE_S = 2;          // D7: a look this often
const int TGP_STEER_MAX = 40;      // ... steered units of this seat kept
const int TGP_STEER_PUB = 8;       // ... and published, thinned evenly
const int TGP_STEER_AGE_S = 6;     // ... a seat's published places count this long
const int TGP_STEER_SCAN = 300;    // ... units of one list looked at, at most
const float TGP_BLAST_VETO = 150.f;   // ... a steered unit of ours this far outside the blast vetoes the spot (the flight time)
const int TGP_TESTS = 6;           // ... spots put to the engine's friendly-cost test per look, at most
const int TGP_SQ_MAX = 80;         // ... squads looked at, at most
const int TGP_SETTLE_S = 10;       // ... after its shot a launcher is held this long, so the DLL does not fire at the same spot
const int TGP_HOLD_S = 8;          // ... a launcher is held for its shot this long at most
const int TGP_FELL_S = 10;         // ... stock fell this recently: the DLL fired, wait
const int TGP_AGAIN_S = 30;        // ... no spot twice within this
const float TGP_NEAR = 400.f;      // ... a steered unit within a turret's reach plus this
const float TGP_BLAST_MIN = 500.f; // ... turret metal in the blast at least
const float TGP_BLAST_SAFE = 1.25f;   // ... none of ours within this many blasts
const uint TGP_NEAR_MAX = 150;     // ... turrets in range looked at, at most
const int TGP_SPOTS = 24;          // ... engaged turrets tried as a spot, at most
const int TGP_AGE_S = 30;          // ... the turret list is no older than this

// ---- the switch, and what a launcher is ----
int gTgpOnFrame = -1;
bool gTgpOnV = false;

bool TgpOn()
{
	if (gTgpOnFrame != ai.frame) {
		gTgpOnFrame = ai.frame;
		gTgpOnV = ai.GetTunable("apex_emp_groups", TUNE_EMP_GROUPS) > 0.f;
	}
	return gTgpOnV;
}

// a tactical launcher (Paralyzer, Catalyst, Perdition), whatever the switch says
array<int> gTgpLauMemo(ai.GetDefCount() + 1, 0);   // 1 yes, -1 no, 0 not asked yet (the kind is read from the def's name)

bool TgpLauncherDef(int tgD)
{
	if (!Catalog::ValidId(tgD) || (uint(tgD) >= gTgpLauMemo.length()))
		return false;
	const int tgV = gTgpLauMemo[uint(tgD)];
	if (tgV != 0)
		return tgV > 0;
	const bool tgIs = !Catalog::gMobile[tgD] && (Catalog::LauncherKind(tgD) == Catalog::LK_TACTICAL);
	gTgpLauMemo[uint(tgD)] = tgIs ? 1 : -1;
	return tgIs;
}

// the class every 203 helper is widened to: a launcher, while the patch is on
bool TgpClass(int tgD)
{
	return TgpOn() && TgpLauncherDef(tgD);
}

// the Paralyzer, by its name as catalog.as knows the launchers (the catalogue does not say what a weapon does to its target)
bool TgpIsEmp(int tgD)
{
	return TgpLauncherDef(tgD) && (Catalog::Def(tgD).GetName().findFirst("armemp") == 0);
}

string TgpTag(int tgD)
{
	return TgpLauncherDef(tgD) ? "emp-group" : "big-gun";
}

array<int> gTgpLauDefs;    // every launcher def
array<int> gTgpEmpDefs;    // ... the Paralyzers
bool gTgpLauOk = false;

void TgpLauInit()
{
	if (gTgpLauOk)
		return;
	gTgpLauOk = true;
	for (int tgD = 1; tgD <= Catalog::gDefCount; ++tgD) {
		if (!TgpLauncherDef(tgD))
			continue;
		gTgpLauDefs.insertLast(tgD);
		if (TgpIsEmp(tgD))
			gTgpEmpDefs.insertLast(tgD);
	}
}

float TgpDist(float tgAx, float tgAz, float tgBx, float tgBz)
{
	const float tgDx = tgAx - tgBx;
	const float tgDz = tgAz - tgBz;
	return sqrt(tgDx * tgDx + tgDz * tgDz);
}

// ---- D1: the turret groups ----
// an armed ground turret of the kind TurretTarget filters: no mobile, no unarmed, no factory, no stockpiler, no super weapon
array<int> gTgpDefOk(ai.GetDefCount() + 1, 0);   // 1 yes, -1 no, 0 not asked yet

bool TgpTurretDef(int tgD)
{
	if (!Catalog::ValidId(tgD) || (uint(tgD) >= gTgpDefOk.length()))
		return false;
	const int tgV = gTgpDefOk[uint(tgD)];
	if (tgV != 0)
		return tgV > 0;
	const bool tgIs = !Catalog::gMobile[tgD] && (Catalog::gLandRange[tgD] > 1.f) && (Catalog::gSurfT[tgD] > 0.f)
		&& (Catalog::gBuildsList[tgD].length() == 0) && !Catalog::gStock[tgD] && !IsSuperWeapon(tgD);
	gTgpDefOk[uint(tgD)] = tgIs ? 1 : -1;
	return tgIs;
}

// the turrets of the last finished look: place, metal, reach, def (D7 reads them too)
array<float> gTgpTx, gTgpTz, gTgpTm, gTgpTr;
array<int> gTgpTd;
int gTgpTAt = -1000000;            // the frame that look ended
// the look under way
array<float> gTgpWx, gTgpWz, gTgpWm, gTgpWr;
array<int> gTgpWd;
array<int> gTgpWa;                 // the group each is in, -1 none yet
array<float> gTgpNx, gTgpNz, gTgpNm, gTgpNr;   // the groups made so far: place, metal, reach
array<int> gTgpNn;                 // ... members
int gTgpPhase = 0;                 // 0 none, 1 reading the registry, 2 making groups, 3 groups made, to be taken over
int gTgpPos = 0;
int gTgpTot = 0;
int gTgpLookAt = 0;                // the next look begins at this frame
// the groups kept: the costliest TGP_GROUPS
array<float> gTgpGx, gTgpGz, gTgpGm, gTgpGr;
array<int> gTgpGn;
array<float> gTgpGk;               // D2: rank
array<int> gTgpGneed;              // D3: launchers it still needs
array<int> gTgpGsv;                // ... launchers that serve it
array<int> gTgpOrd;                // group indices, best rank first
int gTgpStrongN = 0;               // strong groups known
int gTgpSerial = 0;                // moves when the groups or the served change
string gTgpSig = "";
int gTgpRefAt = 0;
int gTgpLogAt = 0;
int gTgpLaunN = 0;                 // launchers of the team, last counted
int gTgpFires = 0;

void TgpWalkStart()
{
	gTgpWx.resize(0);
	gTgpWz.resize(0);
	gTgpWm.resize(0);
	gTgpWr.resize(0);
	gTgpWd.resize(0);
	gTgpWa.resize(0);
	gTgpNx.resize(0);
	gTgpNz.resize(0);
	gTgpNm.resize(0);
	gTgpNr.resize(0);
	gTgpNn.resize(0);
	gTgpPos = 0;
	gTgpTot = aiEnemyMgr.GetEnemyUnitTotal();
	gTgpPhase = 1;
	gTgpLookAt = ai.frame + TGP_LOOK_S * SECOND;
}

// the look is made: the costliest groups are kept, the turrets are kept for D7
void TgpWalkEnd()
{
	const uint tgNg = gTgpNm.length();
	array<bool> tgTaken(tgNg, false);
	gTgpGx.resize(0);
	gTgpGz.resize(0);
	gTgpGm.resize(0);
	gTgpGr.resize(0);
	gTgpGn.resize(0);
	for (int tgK = 0; tgK < TGP_GROUPS; ++tgK) {
		int tgB = -1;
		for (uint tgI = 0; tgI < tgNg; ++tgI) {
			if (!tgTaken[tgI] && ((tgB < 0) || (gTgpNm[tgI] > gTgpNm[uint(tgB)])))
				tgB = int(tgI);
		}
		if (tgB < 0)
			break;
		const uint tgBu = uint(tgB);
		tgTaken[tgBu] = true;
		gTgpGx.insertLast(gTgpNx[tgBu]);
		gTgpGz.insertLast(gTgpNz[tgBu]);
		gTgpGm.insertLast(gTgpNm[tgBu]);
		gTgpGr.insertLast(gTgpNr[tgBu]);
		gTgpGn.insertLast(gTgpNn[tgBu]);
	}
	gTgpTx = gTgpWx;
	gTgpTz = gTgpWz;
	gTgpTm = gTgpWm;
	gTgpTr = gTgpWr;
	gTgpTd = gTgpWd;
	gTgpTAt = ai.frame;
	gTgpPhase = 0;
	// no bump of gTgpSerial here: TgpRefresh moves it only when the served signature changes (every super want's memo keys on it)
	TgpRefresh();   // the ranks and the served are made over the new groups at once: the arrays that hold them are indexed by group
	gTgpRefAt = ai.frame + 2 * SECOND;
}

// step 1 of a look: TGP_STEP registry entries, their armed ground turrets kept. ACCEPTED: the registry's order can change between two calls,
// so an entry can be seen twice or missed in a look; the next look has it.
void TgpReadStep()
{
	if (gTgpPos >= gTgpTot) {
		gTgpWa.resize(gTgpWx.length());
		for (uint tgI = 0; tgI < gTgpWa.length(); ++tgI)
			gTgpWa[tgI] = -1;
		gTgpPhase = 2;
		return;
	}
	const int tgWant = ((gTgpTot - gTgpPos) < TGP_STEP) ? (gTgpTot - gTgpPos) : TGP_STEP;
	const array<float>@ tgSl = aiEnemyMgr.GetEnemyUnitsSlice(gTgpPos, tgWant);
	gTgpPos += tgWant;
	const int tgGot = (tgSl is null) ? 0 : (int(tgSl.length()) / 7);
	for (int tgK = 0; tgK < tgGot; ++tgK) {
		const uint tgB = uint(tgK) * 7;
		const int tgE = int(tgSl[tgB + 1]);
		if (!TgpTurretDef(tgE))
			continue;
		const int tgLos = int(tgSl[tgB + 2]);
		if ((tgLos < 0) || ((tgLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 tgP(tgSl[tgB + 3], 0.f, tgSl[tgB + 4]);
		if (!OnMap(tgP) || (((tgLos & 1) == 0) && ai.IsPosInLos(tgP)))   // a ghost: our sight shows an empty place
			continue;
		if (gTgpWx.length() >= TGP_TMAX) {
			gTgpPos = gTgpTot;
			break;
		}
		gTgpWx.insertLast(tgP.x);
		gTgpWz.insertLast(tgP.z);
		gTgpWm.insertLast(Catalog::gCostM[tgE]);
		gTgpWr.insertLast(Catalog::gLandRange[tgE]);
		gTgpWd.insertLast(tgE);
	}
}

// step 2 of a look: TGP_SEED_STEP groups, greedy, the costliest turret left first, its members within TGP_JOIN_R of it. A group keeps its
// metal, its place (the middle weighted by metal) and its reach (the longest from the place: a member's distance from it plus its range)
void TgpGroupStep()
{
	const uint tgN = gTgpWx.length();
	for (int tgS = 0; tgS < TGP_SEED_STEP; ++tgS) {
		int tgSeed = -1;
		for (uint tgI = 0; tgI < tgN; ++tgI) {
			if ((gTgpWa[tgI] < 0) && ((tgSeed < 0) || (gTgpWm[tgI] > gTgpWm[uint(tgSeed)])))
				tgSeed = int(tgI);
		}
		if ((tgSeed < 0) || (gTgpNm.length() >= TGP_SEEDS)) {
			gTgpPhase = 3;   // the groups are made; they are taken over (and ranked) in the next step, not in this one
			return;
		}
		const uint tgSu = uint(tgSeed);
		const int tgGi = int(gTgpNm.length());
		float tgSm = 0.f;
		float tgSx = 0.f;
		float tgSz = 0.f;
		int tgCn = 0;
		for (uint tgJ = 0; tgJ < tgN; ++tgJ) {
			if (gTgpWa[tgJ] >= 0)
				continue;
			const float tgDx = gTgpWx[tgJ] - gTgpWx[tgSu];
			const float tgDz = gTgpWz[tgJ] - gTgpWz[tgSu];
			if (tgDx * tgDx + tgDz * tgDz > TGP_JOIN_R * TGP_JOIN_R)
				continue;
			gTgpWa[tgJ] = tgGi;
			tgSm += gTgpWm[tgJ];
			tgSx += gTgpWx[tgJ] * gTgpWm[tgJ];
			tgSz += gTgpWz[tgJ] * gTgpWm[tgJ];
			++tgCn;
		}
		const float tgGx = (tgSm > 0.f) ? (tgSx / tgSm) : gTgpWx[tgSu];
		const float tgGz = (tgSm > 0.f) ? (tgSz / tgSm) : gTgpWz[tgSu];
		float tgRe = 0.f;
		for (uint tgQ = 0; tgQ < tgN; ++tgQ) {
			if (gTgpWa[tgQ] != tgGi)
				continue;
			const float tgRq = TgpDist(gTgpWx[tgQ], gTgpWz[tgQ], tgGx, tgGz) + gTgpWr[tgQ];
			if (tgRq > tgRe)
				tgRe = tgRq;
		}
		gTgpNx.insertLast(tgGx);
		gTgpNz.insertLast(tgGz);
		gTgpNm.insertLast(tgSm);
		gTgpNr.insertLast(tgRe);
		gTgpNn.insertLast(tgCn);
	}
}

// each call: one step of the look (a look is begun every TGP_LOOK_S, and takes a few seconds at a step a second)
void TgpWalkStep()
{
	if (!TgpOn())
		return;
	double tgT = Perf::T0();
	TgpWalkOne();
	Perf::Add("tgp.walk", tgT);
}

void TgpWalkOne()
{
	if (gTgpPhase == 0) {
		if (ai.frame < gTgpLookAt)
			return;
		TgpWalkStart();
		return;
	}
	if (gTgpPhase == 1)
		TgpReadStep();
	else if (gTgpPhase == 2)
		TgpGroupStep();
	else
		TgpWalkEnd();
}

// is this place inside the reach of a turret group we know
bool TgpInReach(const AIFloat3& in tgAt)
{
	for (uint tgG = 0; tgG < gTgpGx.length(); ++tgG) {
		if (TgpDist(tgAt.x, tgAt.z, gTgpGx[tgG], gTgpGz[tgG]) <= gTgpGr[tgG])
			return true;
	}
	return false;
}

// ---- D6: sites that failed (203's BgBanSite and BgNoteFail, for this class) ----
array<AIFloat3> gTgpBanPos;
array<int> gTgpBanTo;
array<int> gTgpSiteLogAt(ai.GetDefCount() + 1, 0);

bool TgpBanned(const AIFloat3& in tgAt)
{
	if (!TgpOn() || !OnMap(tgAt))
		return false;
	for (uint tgI = 0; tgI < gTgpBanPos.length(); ++tgI) {
		if ((ai.frame < gTgpBanTo[tgI]) && (gTgpBanPos[tgI].distance2D(tgAt) <= 300.f))
			return true;
	}
	return false;
}

// banned for apex_lrpc_ban_s around 300 elmos (a short one is a rest after a first, unexplained failure); every kept site is asked again
void TgpBanSite(const AIFloat3& in tgAt, const string& in tgWhy, int tgSecs = -1)
{
	if (!TgpOn() || !OnMap(tgAt))
		return;
	const int tgFull = int(ai.GetTunable("apex_lrpc_ban_s", TUNE_LRPC_BAN_S)) * SECOND;
	if (tgFull <= 0)
		return;
	const int tgLen = (tgSecs > 0) ? (tgSecs * SECOND) : tgFull;
	bool tgSet = false;
	for (uint tgI = 0; tgI < gTgpBanPos.length(); ++tgI) {
		if (gTgpBanPos[tgI].distance2D(tgAt) <= 300.f) {
			if (ai.frame + tgLen > gTgpBanTo[tgI])
				gTgpBanTo[tgI] = ai.frame + tgLen;
			tgSet = true;
			break;
		}
	}
	if (!tgSet) {
		if (gTgpBanPos.length() >= 16) {
			gTgpBanPos.removeAt(0);
			gTgpBanTo.removeAt(0);
		}
		gTgpBanPos.insertLast(tgAt);
		gTgpBanTo.insertLast(ai.frame + tgLen);
	}
	++gTgpSerial;
	for (uint tgJ = 0; tgJ < gSupSiteAt.length(); ++tgJ)   // the site answers of ProposeSuper are asked again (as 203's ban does for a cannon)
		gSupSiteAt[tgJ] = -1000000;
	for (uint tgK = 0; tgK < gScKey.length(); ++tgK) {
		const int tgM = -gScKey[tgK] - 1;   // the key of ProposeSuper: -(def * 16 + class + 1)
		if ((tgM >= 0) && ((tgM % 16) == SC_TACTICAL) && TgpLauncherDef(tgM / 16))
			gScAt[tgK] = -1000000;
	}
	AiLog(Factory::T() + "apex: emp-group t=" + ai.teamId + " ev=ban why=" + tgWhy + " at=" + int(tgAt.x) + "," + int(tgAt.z)
		+ " s=" + (tgLen / SECOND));
}

array<AIFloat3> gTgpFailPos;
array<int> gTgpFailAt;
// a failure the script cannot tell the cause of: the first rests the site 60 s, a second at the same place within 300 s bans it
void TgpNoteFail(const AIFloat3& in tgAt, const string& in tgWhy)
{
	if (!TgpOn() || !OnMap(tgAt))
		return;
	for (uint tgI = 0; tgI < gTgpFailPos.length(); ++tgI) {
		if ((gTgpFailPos[tgI].distance2D(tgAt) <= 300.f) && (ai.frame - gTgpFailAt[tgI] <= 300 * SECOND)) {
			gTgpFailPos.removeAt(tgI);
			gTgpFailAt.removeAt(tgI);
			TgpBanSite(tgAt, tgWhy + "-2");
			return;
		}
	}
	if (gTgpFailPos.length() >= 16) {
		gTgpFailPos.removeAt(0);
		gTgpFailAt.removeAt(0);
	}
	gTgpFailPos.insertLast(tgAt);
	gTgpFailAt.insertLast(ai.frame);
	TgpBanSite(tgAt, tgWhy + "-1", 60);
}

// D8: one site line per def per 30 s
void TgpSiteLog(int tgD, const AIFloat3& in tgAt, const string& in tgWhy)
{
	if (!Catalog::ValidId(tgD) || (uint(tgD) >= gTgpSiteLogAt.length()) || (ai.frame < gTgpSiteLogAt[uint(tgD)]))
		return;
	gTgpSiteLogAt[uint(tgD)] = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: emp-group t=" + ai.teamId + " ev=site def=" + Catalog::Def(tgD).GetName() + " at=" + int(tgAt.x) + ","
		+ int(tgAt.z) + " why=" + ((tgWhy == "") ? "picked" : tgWhy));
}

// D4: why a launcher may not stand at this site for this builder, "" when it may: outside the reach of every known turret group, not banned,
// safe for the builder, and the builder gets there (203's tests)
string TgpSiteWhy(CCircuitUnit@ tgU, int tgD, const AIFloat3& in tgAt)
{
	if (!OnMap(tgAt))
		return "nosite";
	if (TgpInReach(tgAt))
		return "turrets";
	if (TgpBanned(tgAt))
		return "ban";
	return BgBuilderWhy(tgU, tgD, tgAt);
}

// the nudge off the neighbours' spots (execute.as) may not carry a launcher into a turret group's reach or onto a banned place
string TgpNudgeWhy(const AIFloat3& in tgAt)
{
	if (!OnMap(tgAt))
		return "nosite";
	if (TgpInReach(tgAt))
		return "turrets";
	return TgpBanned(tgAt) ? "ban" : "";
}

// ---- D3: the launchers of the team, the groups they serve ----
// one launcher into the lists, unless one of its def stands within TGP_SAME_R of it already
// The lists are the launchers' place, def, source and "ordered or rising" flag. A launcher is merged only with one that another SOURCE gave
// (the ledger is 0, an order just taken 1, a seat's publication 100 + the seat, a frame 2, a static 3): two of the same source are two
// launchers, however near, so a second launcher of ours never reads as the first.
void TgpAddL(array<float>@ tgLx, array<float>@ tgLz, array<int>@ tgLd, array<int>@ tgLs, array<int>@ tgLr, float tgX, float tgZ, int tgD,
	int tgSrc, int tgRise)
{
	for (uint tgI = 0; tgI < tgLx.length(); ++tgI) {
		if ((tgLd[tgI] == tgD) && (tgLs[tgI] != tgSrc) && (TgpDist(tgLx[tgI], tgLz[tgI], tgX, tgZ) <= TGP_SAME_R))
			return;
	}
	tgLx.insertLast(tgX);
	tgLz.insertLast(tgZ);
	tgLd.insertLast(tgD);
	tgLs.insertLast(tgSrc);
	tgLr.insertLast(tgRise);
}

// orders just taken: the ledger may bind its row a moment later, the served count must not wait for it (BgNoteOrder)
array<float> gTgpPdX, gTgpPdZ;
array<int> gTgpPdD, gTgpPdAt;
int gTgpRiseOwn = 0;               // this seat's launchers ordered or rising
int gTgpRiseTeam = 0;              // ... and the team's (the seats' last publications)

// the allied statics: a cursor over the array the engine returns, TGP_ST_STEP entries per call, a new read every TGP_ST_S; only the
// launchers are kept (the array holds every allied building, thousands late in a game)
array<float>@ gTgpStH;
uint gTgpStPos = 0;
int gTgpStAt = 0;
array<float> gTgpStX, gTgpStZ, gTgpStWx, gTgpStWz;
array<int> gTgpStD, gTgpStWd;

void TgpStaticsStep()
{
	if (gTgpStH is null) {
		if (ai.frame < gTgpStAt)
			return;
		gTgpStAt = ai.frame + TGP_ST_S * SECOND;
		@gTgpStH = ai.GetAllyStatics();
		gTgpStPos = 0;
		gTgpStWx.resize(0);
		gTgpStWz.resize(0);
		gTgpStWd.resize(0);
		if (gTgpStH is null)
			return;
	}
	uint tgEnd = gTgpStPos + uint(TGP_ST_STEP) * 3;
	if (tgEnd > gTgpStH.length())
		tgEnd = gTgpStH.length();
	for (uint tgI = gTgpStPos; tgI + 2 < tgEnd; tgI += 3) {
		const int tgD = int(gTgpStH[tgI + 2]);
		if (!TgpLauncherDef(tgD))
			continue;
		gTgpStWx.insertLast(gTgpStH[tgI]);
		gTgpStWz.insertLast(gTgpStH[tgI + 1]);
		gTgpStWd.insertLast(tgD);
	}
	gTgpStPos = tgEnd;
	if (gTgpStPos + 2 >= gTgpStH.length()) {
		gTgpStX = gTgpStWx;
		gTgpStZ = gTgpStWz;
		gTgpStD = gTgpStWd;
		@gTgpStH = null;
	}
}

// ours (the ledger: standing, rising or ordered, a released order aside), then the other seats' (what they publish), then the allies' frames
// and standing statics that no seat published
void TgpCollect(array<float>@ tgLx, array<float>@ tgLz, array<int>@ tgLd)
{
	array<int> tgLs;
	array<int> tgLr;
	for (uint tgQ = 0; tgQ < gTgpLauDefs.length(); ++tgQ) {
		const int tgD = gTgpLauDefs[tgQ];
		if (!ComRowsOk(tgD))
			continue;
		const array<int>@ tgRows = ComRows(tgD);
		for (uint tgK = 0; (tgRows !is null) && (tgK < tgRows.length()); ++tgK) {
			const uint tgR = uint(tgRows[tgK]);
			if ((tgR >= gComDef.length()) || ComAbandoned(tgR) || !OnMap(gComPos[tgR]))
				continue;
			TgpAddL(tgLx, tgLz, tgLd, tgLs, tgLr, gComPos[tgR].x, gComPos[tgR].z, tgD, 0, ((gComState[tgR] == CS_FINISHED) || ComIsOrphan(tgR)) ? 0 : 1);   // a frame nobody builds serves its group but does not hold up another launcher
		}
	}
	for (int tgPd = int(gTgpPdAt.length()) - 1; tgPd >= 0; --tgPd) {   // an order just taken, until the ledger shows it
		const uint tgPu = uint(tgPd);
		if (ai.frame - gTgpPdAt[tgPu] > TGP_PEND_S * SECOND) {
			gTgpPdX.removeAt(tgPu);
			gTgpPdZ.removeAt(tgPu);
			gTgpPdD.removeAt(tgPu);
			gTgpPdAt.removeAt(tgPu);
			continue;
		}
		TgpAddL(tgLx, tgLz, tgLd, tgLs, tgLr, gTgpPdX[tgPu], gTgpPdZ[tgPu], gTgpPdD[tgPu], 1, 1);
	}
	gTgpRiseOwn = 0;
	for (uint tgRi = 0; tgRi < tgLr.length(); ++tgRi)
		gTgpRiseOwn += tgLr[tgRi];
	gTgpRiseTeam = gTgpRiseOwn;
	const int tgOwn = (int(tgLx.length()) < TGP_PUB) ? int(tgLx.length()) : TGP_PUB;
	ai.PublishTeamValue(TV_EMPN, float(tgOwn));
	ai.PublishTeamValue(TV_EMPR, float(gTgpRiseOwn));
	for (int tgP = 0; tgP < tgOwn; ++tgP) {
		const uint tgPu = uint(tgP);
		ai.PublishTeamValue(TV_EMPX + tgP, tgLx[tgPu]);
		ai.PublishTeamValue(TV_EMPZ + tgP, tgLz[tgPu]);
		ai.PublishTeamValue(TV_EMPD + tgP, float(tgLd[tgPu]));
	}
	array<Id>@ tgMates = ai.GetTeamIds();
	for (uint tgM = 0; (tgMates !is null) && (tgM < tgMates.length()); ++tgM) {
		const int tgT = int(tgMates[tgM]);
		if ((tgT == ai.teamId) || !TtAlive(tgT))
			continue;
		gTgpRiseTeam += int(ai.ReadTeamValue(tgT, TV_EMPR, 0.f));
		const int tgNm = int(ai.ReadTeamValue(tgT, TV_EMPN, 0.f));
		for (int tgK = 0; (tgK < tgNm) && (tgK < TGP_PUB); ++tgK) {
			const float tgMx = ai.ReadTeamValue(tgT, TV_EMPX + tgK, -1.f);
			const float tgMz = ai.ReadTeamValue(tgT, TV_EMPZ + tgK, -1.f);
			const int tgMd = int(ai.ReadTeamValue(tgT, TV_EMPD + tgK, 0.f));
			if ((tgMx < 0.f) || !TgpLauncherDef(tgMd))
				continue;
			TgpAddL(tgLx, tgLz, tgLd, tgLs, tgLr, tgMx, tgMz, tgMd, 100 + tgT, 0);
		}
	}
	const array<float>@ tgAb = ai.GetAllyBuilds();
	for (uint tgA = 0; (tgAb !is null) && (tgA + 4 < tgAb.length()); tgA += 5) {
		const int tgAd = int(tgAb[tgA + 2]);
		if (TgpLauncherDef(tgAd))
			TgpAddL(tgLx, tgLz, tgLd, tgLs, tgLr, tgAb[tgA], tgAb[tgA + 1], tgAd, 2, 0);
	}
	for (uint tgS = 0; tgS < gTgpStD.length(); ++tgS)   // the statics read by TgpStaticsStep, at most TGP_ST_S old
		TgpAddL(tgLx, tgLz, tgLd, tgLs, tgLr, gTgpStX[tgS], gTgpStZ[tgS], gTgpStD[tgS], 3, 0);
}

// BgNoteOrder (biggun.as): a launcher's order was taken; it is counted as served and rising at once, and published
void TgpNoteOrdered(const AIFloat3& in tgAt, int tgD)
{
	if (!TgpClass(tgD) || !OnMap(tgAt))
		return;
	gTgpPdX.insertLast(tgAt.x);
	gTgpPdZ.insertLast(tgAt.z);
	gTgpPdD.insertLast(tgD);
	gTgpPdAt.insertLast(ai.frame);
	AiLog(Factory::T() + "apex: emp-group t=" + ai.teamId + " ev=order def=" + Catalog::Def(tgD).GetName() + " at=" + int(tgAt.x) + ","
		+ int(tgAt.z));
	TgpRefresh();
	gTgpRefAt = ai.frame + 2 * SECOND;
}

// why this seat offers no launcher now, "" when it may: a duty that comes first (the gantry, an energy stall, the super cannon the seat is
// elected to build), one launcher ordered or rising already, or two over the team (apex_emp_rising)
string TgpHoldWhy()
{
	if (AdvPlantHold())   // 140 and 177, both with their time limits
		return "gantry-first";
	if (HardEStall())
		return "panic";
	if (BgOn() && RgnMine() && (!PlainDueOn() || (gRgnKind == RGK_SUPER)))   // apex-patch (local) 266: only while the due cannon is a super one
		return "supergun";
	if (gTgpRiseOwn >= 1)
		return "rising";
	if (gTgpRiseTeam >= int(ai.GetTunable("apex_emp_rising", TUNE_EMP_RISING)))
		return "rising-team";
	return "";
}

// D2: the group's metal, doubled when it stands within TGP_LINE_R of the line from one of our fronts to its target (204 publishes both),
// or within its own reach of that target
float TgpRankOf(float tgX, float tgZ, float tgM, float tgR)
{
	if (!Military::FrOn())
		return tgM;
	for (uint tgK = 0; tgK < Military::gFrRid.length(); ++tgK) {
		if ((Military::gFrRtx[tgK] < 0.f) || (Military::gFrRx[tgK] < 0.f))
			continue;
		const float tgAx = Military::gFrRx[tgK];
		const float tgAz = Military::gFrRz[tgK];
		const float tgDx = Military::gFrRtx[tgK] - tgAx;
		const float tgDz = Military::gFrRtz[tgK] - tgAz;
		if ((Military::FrSegD2(tgX, tgZ, tgAx, tgAz, tgDx, tgDz, tgDx * tgDx + tgDz * tgDz) <= TGP_LINE_R * TGP_LINE_R)
			|| (TgpDist(tgX, tgZ, Military::gFrRtx[tgK], Military::gFrRtz[tgK]) <= tgR))
			return tgM * 2.f;
	}
	return tgM;
}

int TgpUnservedN()
{
	int tgN = 0;
	for (uint tgG = 0; tgG < gTgpGneed.length(); ++tgG) {
		if (gTgpGneed[tgG] > 0)
			++tgN;
	}
	return tgN;
}

// every 2 s: the launchers counted, the groups ranked and served, our launchers published, the line once a minute
void TgpRefresh()
{
	TgpLauInit();
	array<float> tgLx;
	array<float> tgLz;
	array<int> tgLd;
	TgpCollect(tgLx, tgLz, tgLd);
	gTgpLaunN = int(tgLx.length());
	const uint tgNg = gTgpGx.length();
	gTgpGk.resize(tgNg);
	gTgpGneed.resize(tgNg);
	gTgpGsv.resize(tgNg);
	gTgpOrd.resize(0);
	const float tgM1 = ai.GetTunable("apex_emp_group_m", TUNE_EMP_GROUP_M);
	const float tgM2 = ai.GetTunable("apex_emp_group2_m", TUNE_EMP_GROUP2_M);
	gTgpStrongN = 0;
	for (uint tgG = 0; tgG < tgNg; ++tgG) {
		gTgpGk[tgG] = TgpRankOf(gTgpGx[tgG], gTgpGz[tgG], gTgpGm[tgG], gTgpGr[tgG]);
		const bool tgStrong = gTgpGm[tgG] >= tgM1;
		gTgpGneed[tgG] = tgStrong ? ((gTgpGm[tgG] >= tgM2) ? 2 : 1) : 0;
		gTgpGsv[tgG] = 0;
		if (tgStrong)
			++gTgpStrongN;
		uint tgAt = gTgpOrd.length();   // by rank, best first; a tie keeps the costlier (the lower index)
		while ((tgAt > 0) && (gTgpGk[uint(gTgpOrd[tgAt - 1])] < gTgpGk[tgG]))
			--tgAt;
		gTgpOrd.insertAt(tgAt, int(tgG));
	}
	// the launchers in a fixed order (by place, so every seat counts alike): each serves the best ranked group in its range that still needs one
	array<int> tgSeq;
	for (uint tgI = 0; tgI < tgLx.length(); ++tgI) {
		uint tgPos = tgSeq.length();
		while ((tgPos > 0) && ((tgLx[uint(tgSeq[tgPos - 1])] * 4.f + tgLz[uint(tgSeq[tgPos - 1])]) > (tgLx[tgI] * 4.f + tgLz[tgI])))
			--tgPos;
		tgSeq.insertAt(tgPos, int(tgI));
	}
	for (uint tgJ = 0; tgJ < tgSeq.length(); ++tgJ) {
		const uint tgL = uint(tgSeq[tgJ]);
		const float tgRng = Catalog::gMaxRange[tgLd[tgL]];
		for (uint tgO = 0; tgO < gTgpOrd.length(); ++tgO) {
			const uint tgGo = uint(gTgpOrd[tgO]);
			if ((gTgpGneed[tgGo] > 0) && (TgpDist(tgLx[tgL], tgLz[tgL], gTgpGx[tgGo], gTgpGz[tgGo]) <= tgRng)) {
				--gTgpGneed[tgGo];
				++gTgpGsv[tgGo];
				break;
			}
		}
	}
	string tgSig = "";
	for (uint tgG2 = 0; tgG2 < tgNg; ++tgG2) {
		if (gTgpGneed[tgG2] > 0)
			tgSig = tgSig + int(tgG2) + ":" + gTgpGneed[tgG2] + ",";
	}
	if (tgSig != gTgpSig) {
		gTgpSig = tgSig;
		++gTgpSerial;
	}
	if (ai.frame >= gTgpLogAt) {
		gTgpLogAt = ai.frame + 60 * SECOND;
		const int tgUn = TgpUnservedN();
		string tgBest = "-";
		if (gTgpOrd.length() > 0) {
			const uint tgB0 = uint(gTgpOrd[0]);
			tgBest = "" + int(gTgpGx[tgB0]) + "," + int(gTgpGz[tgB0]) + " m=" + int(gTgpGm[tgB0]) + " rank=" + int(gTgpGk[tgB0])
				+ " reach=" + int(gTgpGr[tgB0]) + " need=" + gTgpGneed[tgB0];
		}
		AiLog(Factory::T() + "apex: emp-group t=" + ai.teamId + " groups=" + tgNg + " strong=" + gTgpStrongN
			+ " served=" + (gTgpStrongN - tgUn) + " unserved=" + tgUn + " launchers=" + gTgpLaunN + " turrets=" + gTgpTx.length()
			+ " best=" + tgBest + " fires=" + gTgpFires);
	}
}

// ---- D4, D5: the site and the value of the best ranked group that needs a launcher ----
// the first point on the line from the group to our home, from half way between its reach and the launcher's range back by TGP_BAND up to
// TGP_SITE_FRAC of the range, that is legal, outside every group's reach, not banned, safe for this builder and reached by it
bool TgpGroupSite(CCircuitUnit@ tgU, int tgD, uint tgG, AIFloat3& out tgAt)
{
	const float tgRange = Catalog::gMaxRange[tgD];
	const float tgGx = gTgpGx[tgG];
	const float tgGz = gTgpGz[tgG];
	if ((gTgpGr[tgG] >= tgRange) || (tgRange <= 1.f))
		return false;   // it outranges us
	const AIFloat3 tgHome = Base::gAnchorSet ? Base::gAnchor : tgU.GetPos(ai.frame);
	const float tgBx = tgHome.x - tgGx;
	const float tgBz = tgHome.z - tgGz;
	const float tgLen = sqrt(tgBx * tgBx + tgBz * tgBz);
	if (tgLen < 1.f)
		return false;
	float tgFrom = (gTgpGr[tgG] + tgRange) * 0.5f;
	if (tgFrom > tgLen)
		tgFrom = tgLen;
	const float tgTo = tgRange * TGP_SITE_FRAC;
	if (tgFrom > tgTo)
		tgFrom = tgTo;   // the half way is past 0.95 of the range: start at 0.95 (the point test below keeps it outside the group's reach)
	CCircuitDef@ tgDef = Catalog::Def(tgD);
	if (tgDef is null)
		return false;
	for (float tgS = tgFrom; (tgS <= tgTo) && (tgS <= tgLen); tgS += TGP_BAND) {
		const AIFloat3 tgPt(tgGx + tgBx / tgLen * tgS, 0.f, tgGz + tgBz / tgLen * tgS);
		if (!OnMap(tgPt) || TgpInReach(tgPt) || TgpBanned(tgPt))
			continue;
		const AIFloat3 tgF = ai.FindBuildSiteNear(tgDef, tgPt, 64.f);
		if (!OnMap(tgF) || (tgF.distance2D(tgPt) > 64.f) || NearBlockedFor(tgF, tgD))
			continue;
		if (TgpSiteWhy(tgU, tgD, tgF) != "")
			continue;
		tgAt = tgF;
		return true;
	}
	return false;
}

array<int> gTgpPkKey;
array<int> gTgpPkAt;
array<int> gTgpPkSerial;
array<bool> gTgpPkOk;
array<AIFloat3> gTgpPkPos;
array<float> gTgpPkGain;

// D4, D5: for this builder and launcher def, the site of the best ranked unserved group that has one (at most TGP_TRIES groups) and its
// value: the group's metal capped at TGP_GAIN_CAP over TGP_GAIN_S seconds, halved for a second launcher. The answer, found or not, is kept
// while the groups served stay as they were (a site tested for this builder def's own safety and reach: ChargeTrip tests it again per builder).
bool TgpPick(CCircuitUnit@ tgU, int tgD, AIFloat3& out tgAt, float& out tgGain)
{
	tgGain = 0.f;
	if ((tgU is null) || (tgU.circuitDef is null))
		return false;
	const int tgKey = tgD * 65536 + int(tgU.circuitDef.id);
	int tgSlot = -1;
	for (uint tgI = 0; tgI < gTgpPkKey.length(); ++tgI) {
		if (gTgpPkKey[tgI] == tgKey) {
			tgSlot = int(tgI);
			break;
		}
	}
	if (tgSlot >= 0) {
		const uint tgSu = uint(tgSlot);
		const int tgTtl = (gTgpPkOk[tgSu] ? TGP_PICK_S : TGP_NOPICK_S) * SECOND;
		if ((gTgpPkSerial[tgSu] == gTgpSerial) && (ai.frame < gTgpPkAt[tgSu] + tgTtl)) {
			tgAt = gTgpPkPos[tgSu];
			tgGain = gTgpPkGain[tgSu];
			return gTgpPkOk[tgSu];
		}
	}
	bool tgOk = false;
	AIFloat3 tgFound;
	float tgG = 0.f;
	int tgTried = 0;
	for (uint tgO = 0; (tgO < gTgpOrd.length()) && (tgTried < TGP_TRIES) && !tgOk; ++tgO) {
		const uint tgGi = uint(gTgpOrd[tgO]);
		if (gTgpGneed[tgGi] <= 0)
			continue;
		++tgTried;
		AIFloat3 tgS;
		if (!TgpGroupSite(tgU, tgD, tgGi, tgS)) {
			TgpSiteLog(tgD, AIFloat3(gTgpGx[tgGi], 0.f, gTgpGz[tgGi]), "nosite");
			continue;
		}
		tgOk = true;
		tgFound = tgS;
		const float tgM = (gTgpGm[tgGi] > TGP_GAIN_CAP) ? TGP_GAIN_CAP : gTgpGm[tgGi];
		tgG = tgM / TGP_GAIN_S;
		if (gTgpGsv[tgGi] >= 1)
			tgG *= 0.5f;
		TgpSiteLog(tgD, tgS, "");
	}
	if (tgSlot < 0) {
		gTgpPkKey.insertLast(tgKey);
		gTgpPkAt.insertLast(0);
		gTgpPkSerial.insertLast(0);
		gTgpPkOk.insertLast(false);
		gTgpPkPos.insertLast(tgFound);
		gTgpPkGain.insertLast(0.f);
		tgSlot = int(gTgpPkKey.length()) - 1;
	}
	const uint tgSv = uint(tgSlot);
	gTgpPkAt[tgSv] = ai.frame;
	gTgpPkSerial[tgSv] = gTgpSerial;
	gTgpPkOk[tgSv] = tgOk;
	gTgpPkPos[tgSv] = tgFound;
	gTgpPkGain[tgSv] = tgG;
	tgAt = tgFound;
	tgGain = tgG;
	return tgOk;
}

// from ProposeSuper for a launcher this builder can build: 0 no want (why in gSiegeSiteWhy), 1 a strong group's site and its value, 2 the
// loss-driven site of today (no strong group known; the site rules are applied after the probe). With a strong group known the loss-driven
// want is not offered: the groups are the answer, served or not.
int TgpSiteFor(CCircuitUnit@ tgU, int tgD, AIFloat3& out tgAt, float& out tgGain)
{
	tgGain = 0.f;
	if (gTgpStrongN > 0) {
		if (TgpUnservedN() <= 0) {   // every strong group has its launchers: none (the truth table)
			gSiegeSiteWhy = "tgp-served";
			return 0;
		}
		if (TgpPick(tgU, tgD, tgAt, tgGain))
			return 1;
		// an unserved group that no launcher can outrange, or has no legal site: the loss-driven want of 99r stands, with the new site rules
	}
	if (!SiegeSite(tgU, tgD, tgAt))
		return 0;
	return 2;
}

// is there an unserved strong group this builder has a legal site for (the answer is the cached TgpPick)
bool TgpGroupWant(CCircuitUnit@ tgU, int tgD)
{
	if (!TgpClass(tgD) || (gTgpStrongN <= 0) || (TgpUnservedN() <= 0))
		return false;
	AIFloat3 tgA;
	float tgG = 0.f;
	return TgpPick(tgU, tgD, tgA, tgG);
}

// a launcher want kept in the memo (decide.as ChargeTrip): not while a duty or the limit holds it back, and with every strong group served
// none (a want of the loss-driven kind passes while one is unserved)
bool TgpStillWanted(int tgD, const AIFloat3& in tgAt)
{
	if (TgpHoldWhy() != "")
		return false;
	if (gTgpStrongN <= 0)
		return true;
	if (TgpUnservedN() <= 0)
		return false;
	return true;
}

// ---- D7: fire for script-steered units (Paralyzers only) ----
// A launcher whose stock holds a missile fires at the place of the turrets with most metal in one blast, when units our script steers are
// engaged with them and the DLL's own aim (CSuperTask::AimLauncher: only where one of our attack squads stands) would not. The unit is held
// (SetScriptFree) from the order to its shot, stopped at once when the stock falls, held TGP_SETTLE_S more so the DLL does not aim at the same
// spot, and then given back; on every other path it is given back too.
const int TGP_IDLE = 0;
const int TGP_AIM = 1;
const int TGP_SETTLE = 2;

array<int> gTgpFid;        // our finished Paralyzers: id,
array<int> gTgpFs;         // ... stock at the last look,
array<int> gTgpFfell;      // ... the frame it last fell,
array<int> gTgpFst;        // ... TGP_IDLE, TGP_AIM (the order is given, the shot is awaited) or TGP_SETTLE (shot, held a while longer),
array<int> gTgpFt;         // ... the frame the order was given (AIM), the frame it is given back (SETTLE),
array<int> gTgpFs0;        // ... the stock at the order,
array<float> gTgpFpx;      // ... and the spot of the shot in flight
array<float> gTgpFpz;
int gTgpHeldN = 0;         // launchers not idle
array<float> gTgpShX;      // spots this seat shot at (the last 8), and when: marked only when the stock really fell
array<float> gTgpShZ;
array<int> gTgpShF;
int gTgpFireAt = 0;
int gTgpSteerNext = 0;
array<float> gTgpSx;       // the units this seat steers, at most TGP_STEER_MAX, thinned evenly, as of the last 2 s look
array<float> gTgpSz;
array<int> gTgpSid;
array<float> gTgpLqx;      // the leaders of our attack and anti-heavy squads, their reach
array<float> gTgpLqz;
array<float> gTgpLqr;
int gTgpLqAt = -1000000;

// the launcher is the DLL's again: its order stopped (a held one would empty the stock onto one spot), its aim given back
void TgpRelease(CCircuitUnit@ tgU, const string& in tgWhy)
{
	if (tgU is null)
		return;
	tgU.CmdStop();
	tgU.SetScriptFree(false);
	AiLog(Factory::T() + "apex: emp-group t=" + ai.teamId + " ev=free id=" + tgU.id + " why=" + tgWhy);
}

// every launcher the script holds is given back: the patch is switched off, or the seat stops
void TgpLetGoAll()
{
	for (uint tgI = 0; tgI < gTgpFid.length(); ++tgI) {
		if (gTgpFst[tgI] == TGP_IDLE)
			continue;
		gTgpFst[tgI] = TGP_IDLE;
		CCircuitUnit@ tgU = ai.GetTeamUnit(Id(gTgpFid[tgI]));
		if (tgU !is null)
			TgpRelease(tgU, "off");
	}
	gTgpHeldN = 0;
}

// the army units a script steers: 184/202 heavies that are out, and the units 191 and 204 hold (gFalU)
void TgpSteered(array<float>@ tgXs, array<float>@ tgZs, array<int>@ tgIds)
{
	for (uint tgI = 0; tgI < Military::gBtU.length(); ++tgI) {
		if (Military::gBtU[tgI].st != Military::BT_OUT)
			continue;
		CCircuitUnit@ tgU = ai.GetTeamUnit(Id(Military::gBtU[tgI].id));
		if (tgU is null)
			continue;
		const AIFloat3 tgP = tgU.GetPos(ai.frame);
		tgXs.insertLast(tgP.x);
		tgZs.insertLast(tgP.z);
		tgIds.insertLast(Military::gBtU[tgI].id);
	}
	for (uint tgJ = 0; (tgJ < Military::gFalU.length()) && (tgJ < uint(TGP_STEER_SCAN)); ++tgJ) {
		CCircuitUnit@ tgV = ai.GetTeamUnit(Id(Military::gFalU[tgJ]));
		if (tgV is null)
			continue;
		const AIFloat3 tgQ = tgV.GetPos(ai.frame);
		tgXs.insertLast(tgQ.x);
		tgZs.insertLast(tgQ.z);
		tgIds.insertLast(Military::gFalU[tgJ]);
	}
}

// every 2 s: this seat's steered units are listed (at most TGP_STEER_MAX of them, thinned evenly) and TGP_STEER_PUB of those published for the
// seats that own a launcher. ACCEPTED: a seat's units beyond the first TGP_STEER_SCAN of its held list are not looked at; fronts.as's published
// states (HOP_GO) say which front is out, not where its units stand, so they would serve worse for the veto
void TgpSteerPub()
{
	array<float> tgXs;
	array<float> tgZs;
	array<int> tgIds;
	TgpSteered(tgXs, tgZs, tgIds);
	gTgpSx.resize(0);
	gTgpSz.resize(0);
	gTgpSid.resize(0);
	const uint tgN = tgXs.length();
	const uint tgKeep = (tgN < uint(TGP_STEER_MAX)) ? tgN : uint(TGP_STEER_MAX);
	for (uint tgK = 0; tgK < tgKeep; ++tgK) {
		const uint tgIx = tgK * tgN / tgKeep;
		gTgpSx.insertLast(tgXs[tgIx]);
		gTgpSz.insertLast(tgZs[tgIx]);
		gTgpSid.insertLast(tgIds[tgIx]);
	}
	const uint tgPub = (tgKeep < uint(TGP_STEER_PUB)) ? tgKeep : uint(TGP_STEER_PUB);
	ai.PublishTeamValue(TV_EMPSN, float(tgPub));
	for (uint tgP = 0; tgP < tgPub; ++tgP) {
		const uint tgIy = tgP * tgKeep / tgPub;
		ai.PublishTeamValue(TV_EMPSX + int(tgP), gTgpSx[tgIy]);
		ai.PublishTeamValue(TV_EMPSZ + int(tgP), gTgpSz[tgIy]);
	}
	ai.PublishTeamValue(TV_EMPSF, float(ai.frame));
}

// the steered units of every seat: this seat's (ids given) and what the others published within TGP_STEER_AGE_S (id -1)
void TgpAllSteered(array<float>@ tgXs, array<float>@ tgZs, array<int>@ tgIds)
{
	for (uint tgI = 0; tgI < gTgpSx.length(); ++tgI) {
		tgXs.insertLast(gTgpSx[tgI]);
		tgZs.insertLast(gTgpSz[tgI]);
		tgIds.insertLast(gTgpSid[tgI]);
	}
	array<Id>@ tgMates = ai.GetTeamIds();
	for (uint tgM = 0; (tgMates !is null) && (tgM < tgMates.length()); ++tgM) {
		const int tgT = int(tgMates[tgM]);
		if ((tgT == ai.teamId) || !TtAlive(tgT))
			continue;
		if (float(ai.frame) - ai.ReadTeamValue(tgT, TV_EMPSF, -1000000.f) > float(TGP_STEER_AGE_S * SECOND))
			continue;
		const int tgNm = int(ai.ReadTeamValue(tgT, TV_EMPSN, 0.f));
		for (int tgK = 0; (tgK < tgNm) && (tgK < TGP_STEER_PUB); ++tgK) {
			const float tgX = ai.ReadTeamValue(tgT, TV_EMPSX + tgK, -1.f);
			if (tgX < 0.f)
				continue;
			tgXs.insertLast(tgX);
			tgZs.insertLast(ai.ReadTeamValue(tgT, TV_EMPSZ + tgK, -1.f));
			tgIds.insertLast(-1);
		}
	}
}

// the DLL's own rule, as far as the script can see it: the leader of one of our ATTACK or AH squads is within a turret's reach plus its own
// range of that turret. The leaders are listed once a frame, TGP_SQ_MAX squads at most (the first unit of a squad stands for its leader)
void TgpLeaders()
{
	if (gTgpLqAt == ai.frame)
		return;
	gTgpLqAt = ai.frame;
	gTgpLqx.resize(0);
	gTgpLqz.resize(0);
	gTgpLqr.resize(0);
	for (uint tgI = 0; (tgI < Military::gSquads.length()) && (tgI < uint(TGP_SQ_MAX)); ++tgI) {
		IUnitTask@ tgT = Military::gSquads[tgI];
		if (tgT is null)
			continue;
		const int tgFt = tgT.GetFightType();
		if ((tgFt != int(Task::FightType::ATTACK)) && (tgFt != int(Task::FightType::AH)))
			continue;
		array<CCircuitUnit@>@ tgOn = tgT.GetUnits();
		if ((tgOn is null) || (tgOn.length() == 0) || (tgOn[0] is null) || (tgOn[0].circuitDef is null))
			continue;
		const AIFloat3 tgP = tgOn[0].GetPos(ai.frame);
		gTgpLqx.insertLast(tgP.x);
		gTgpLqz.insertLast(tgP.z);
		gTgpLqr.insertLast(Catalog::gLandRange[int(tgOn[0].circuitDef.id)]);
	}
}

bool TgpSquadNear(float tgX, float tgZ, float tgReach)
{
	TgpLeaders();
	for (uint tgI = 0; tgI < gTgpLqx.length(); ++tgI) {
		if (TgpDist(gTgpLqx[tgI], gTgpLqz[tgI], tgX, tgZ) <= tgReach + gTgpLqr[tgI])
			return true;
	}
	return false;
}

// a spot shot at within TGP_AGAIN_S, by this seat or another (their last published)
bool TgpSpotRecent(const AIFloat3& in tgAt, float tgR)
{
	for (uint tgI = 0; tgI < gTgpShF.length(); ++tgI) {
		if ((ai.frame - gTgpShF[tgI] < TGP_AGAIN_S * SECOND) && (TgpDist(gTgpShX[tgI], gTgpShZ[tgI], tgAt.x, tgAt.z) <= tgR))
			return true;
	}
	array<Id>@ tgMates = ai.GetTeamIds();
	for (uint tgM = 0; (tgMates !is null) && (tgM < tgMates.length()); ++tgM) {
		const int tgT = int(tgMates[tgM]);
		if (tgT == ai.teamId)
			continue;
		if (float(ai.frame) - ai.ReadTeamValue(tgT, TV_EMPFF, -1000000.f) >= float(TGP_AGAIN_S * SECOND))
			continue;
		if (TgpDist(ai.ReadTeamValue(tgT, TV_EMPFX, -1.f), ai.ReadTeamValue(tgT, TV_EMPFZ, -1.f), tgAt.x, tgAt.z) <= tgR)
			return true;
	}
	return false;
}

// the launcher is ordered at the spot of the turrets in its range with most metal in one blast. Candidates: turrets (TGP_NEAR_MAX in range at
// most) that a steered unit of any seat is within reach + TGP_NEAR of, each with the turret metal in its blast, best first. Each is tried in
// turn (at most TGP_TESTS reach the engine's friendly-cost test) until one passes: the blast holds TGP_BLAST_MIN of turrets, it was not shot at
// lately, no steered unit of any seat is within the blast + TGP_BLAST_VETO (they would walk into it while the missile flies), none of ours of
// any kind within TGP_BLAST_SAFE blasts, and none of our attack or anti-heavy squads is at the turret (then the DLL aims it). True when ordered;
// the shot itself is counted when the stock falls (TgpHeldTick)
bool TgpTryFire(CCircuitUnit@ tgU, int tgD, uint tgFi)
{
	if (ai.frame - gTgpTAt > TGP_AGE_S * SECOND)
		return false;   // the turrets seen are old
	const AIFloat3 tgP = tgU.GetPos(ai.frame);
	const float tgRng = Catalog::gMaxRange[tgD];
	float tgBl = Catalog::gAoe[tgD];
	if (tgBl < 64.f)
		tgBl = 64.f;
	array<int> tgNear;
	for (uint tgI = 0; (tgI < gTgpTx.length()) && (tgNear.length() < TGP_NEAR_MAX); ++tgI) {
		if (TgpDist(gTgpTx[tgI], gTgpTz[tgI], tgP.x, tgP.z) <= tgRng)
			tgNear.insertLast(int(tgI));
	}
	if (tgNear.length() == 0)
		return false;
	array<float> tgAx;
	array<float> tgAz;
	array<int> tgAid;
	TgpAllSteered(tgAx, tgAz, tgAid);
	if (tgAx.length() == 0)
		return false;
	array<int> tgCi;      // candidates: the turret, the metal in its blast, the steered unit that is engaged with it
	array<float> tgCm;
	array<int> tgCb;
	int tgEngaged = 0;
	for (uint tgK = 0; (tgK < tgNear.length()) && (tgEngaged < TGP_SPOTS); ++tgK) {
		const uint tgTi = uint(tgNear[tgK]);
		const float tgReach = gTgpTr[tgTi] + TGP_NEAR;
		int tgBy = -1;
		for (uint tgS = 0; tgS < tgAx.length(); ++tgS) {
			if (TgpDist(tgAx[tgS], tgAz[tgS], gTgpTx[tgTi], gTgpTz[tgTi]) <= tgReach) {
				tgBy = int(tgS);
				break;
			}
		}
		if (tgBy < 0)
			continue;
		++tgEngaged;
		float tgM = 0.f;
		for (uint tgQ = 0; tgQ < tgNear.length(); ++tgQ) {
			const uint tgTj = uint(tgNear[tgQ]);
			if (TgpDist(gTgpTx[tgTj], gTgpTz[tgTj], gTgpTx[tgTi], gTgpTz[tgTi]) <= tgBl)
				tgM += gTgpTm[tgTj];
		}
		if (tgM < TGP_BLAST_MIN)
			continue;
		uint tgAt = tgCm.length();   // by metal, the most first
		while ((tgAt > 0) && (tgCm[tgAt - 1] < tgM))
			--tgAt;
		tgCi.insertAt(tgAt, int(tgTi));
		tgCm.insertAt(tgAt, tgM);
		tgCb.insertAt(tgAt, tgBy);
	}
	int tgTests = 0;
	for (uint tgC = 0; (tgC < tgCi.length()) && (tgTests < TGP_TESTS); ++tgC) {
		const uint tgTi = uint(tgCi[tgC]);
		AIFloat3 tgSpot(gTgpTx[tgTi], 0.f, gTgpTz[tgTi]);
		if (TgpSpotRecent(tgSpot, tgBl))
			continue;
		bool tgVeto = false;   // a steered unit of any seat in or near the blast
		for (uint tgV = 0; tgV < tgAx.length(); ++tgV) {
			if (TgpDist(tgAx[tgV], tgAz[tgV], tgSpot.x, tgSpot.z) <= tgBl + TGP_BLAST_VETO) {
				tgVeto = true;
				break;
			}
		}
		if (tgVeto || TgpSquadNear(gTgpTx[tgTi], gTgpTz[tgTi], gTgpTr[tgTi]))
			continue;
		++tgTests;
		tgSpot.y = ai.GetElevationAt(tgSpot);
		if (ai.GetFriendlyCostIn(tgSpot, TGP_BLAST_SAFE * tgBl) > 0.f)   // every friendly unit, the other seats' too
			continue;
		tgU.CmdAttackGround(tgSpot);
		tgU.SetScriptFree(true);   // held: CSuperTask leaves it alone (with apex_lrpc_focus), and TgpHeldTick gives it back
		gTgpFst[tgFi] = TGP_AIM;
		gTgpFt[tgFi] = ai.frame;
		gTgpFs0[tgFi] = gTgpFs[tgFi];
		gTgpFpx[tgFi] = tgSpot.x;
		gTgpFpz[tgFi] = tgSpot.z;
		++gTgpHeldN;
		const int tgFor = tgAid[uint(tgCb[tgC])];
		CCircuitUnit@ tgBu = null;
		if (tgFor >= 0)
			@tgBu = ai.GetTeamUnit(Id(tgFor));
		string tgName = "ally";
		if ((tgBu !is null) && (tgBu.circuitDef !is null))
			tgName = tgBu.circuitDef.GetName();
		AiLog(Factory::T() + "apex: emp-group t=" + ai.teamId + " ev=aim def=" + Catalog::Def(tgD).GetName() + " id=" + tgU.id + " at="
			+ int(tgSpot.x) + "," + int(tgSpot.z) + " m=" + int(tgCm[tgC]) + " stock=" + gTgpFs[tgFi] + " for=" + tgName + " steered="
			+ tgAx.length());
		return true;
	}
	return false;
}

// a spot this seat does not fire at again for TGP_AGAIN_S
void TgpMarkShot(float tgX, float tgZ)
{
	if (gTgpShF.length() >= 8) {
		gTgpShX.removeAt(0);
		gTgpShZ.removeAt(0);
		gTgpShF.removeAt(0);
	}
	gTgpShX.insertLast(tgX);
	gTgpShZ.insertLast(tgZ);
	gTgpShF.insertLast(ai.frame);
}

// every chunk (main.as), while a launcher is held: the stock fell = the missile is away, so the order is stopped at once and the unit is held
// TGP_SETTLE_S longer (the DLL would aim at the same spot straight away), the shot counted and its spot marked; no fall within TGP_HOLD_S =
// no shot, given back; a unit that is gone is dropped. Cost: nothing while none is held.
void TgpHeldTick()
{
	if (gTgpHeldN <= 0)
		return;
	int tgLive = 0;
	for (uint tgI = 0; tgI < gTgpFid.length(); ++tgI) {
		if (gTgpFst[tgI] == TGP_IDLE)
			continue;
		CCircuitUnit@ tgU = ai.GetTeamUnit(Id(gTgpFid[tgI]));
		if (tgU is null) {
			gTgpFst[tgI] = TGP_IDLE;
			continue;
		}
		const int tgS = tgU.GetStockpile();
		if (gTgpFst[tgI] == TGP_AIM) {
			if (tgS < gTgpFs0[tgI]) {
				const int tgHeld = ai.frame - gTgpFt[tgI];
				tgU.CmdStop();
				gTgpFst[tgI] = TGP_SETTLE;
				gTgpFt[tgI] = ai.frame + TGP_SETTLE_S * SECOND;
				gTgpFs[tgI] = tgS;
				gTgpFfell[tgI] = ai.frame;
				TgpMarkShot(gTgpFpx[tgI], gTgpFpz[tgI]);
				ai.PublishTeamValue(TV_EMPFX, gTgpFpx[tgI]);
				ai.PublishTeamValue(TV_EMPFZ, gTgpFpz[tgI]);
				ai.PublishTeamValue(TV_EMPFF, float(ai.frame));
				++gTgpFires;
				AiLog(Factory::T() + "apex: emp-group t=" + ai.teamId + " ev=fire id=" + tgU.id + " at=" + int(gTgpFpx[tgI]) + ","
					+ int(gTgpFpz[tgI]) + " stock=" + gTgpFs0[tgI] + "->" + tgS + " held=" + tgHeld + "f");
			} else if (ai.frame - gTgpFt[tgI] >= TGP_HOLD_S * SECOND) {
				gTgpFst[tgI] = TGP_IDLE;
				gTgpFfell[tgI] = ai.frame;   // the DLL aims alone for TGP_FELL_S, and this spot is left for TGP_AGAIN_S
				TgpMarkShot(gTgpFpx[tgI], gTgpFpz[tgI]);
				TgpRelease(tgU, "nofire");
			}
		} else if (ai.frame >= gTgpFt[tgI]) {
			gTgpFst[tgI] = TGP_IDLE;
			TgpRelease(tgU, "settled");
		}
		if (gTgpFst[tgI] != TGP_IDLE)
			++tgLive;
	}
	gTgpHeldN = tgLive;
}

// every call (1 s): each of our finished Paralyzers has its stock read (a fall that no order of ours made is the DLL's shot: wait TGP_FELL_S);
// every TGP_FIRE_S the idle ones with a missile are looked at. A record whose launcher is no longer a finished Paralyzer of ours is given
// back if the unit is still there.
void TgpFireTick()
{
	const bool tgLook = (ai.frame >= gTgpFireAt);
	if (tgLook)
		gTgpFireAt = ai.frame + TGP_FIRE_S * SECOND;
	array<int> tgSeen;
	for (uint tgQ = 0; tgQ < gTgpEmpDefs.length(); ++tgQ) {
		const int tgD = gTgpEmpDefs[tgQ];
		if (!ComRowsOk(tgD))
			continue;
		const array<int>@ tgRows = ComRows(tgD);
		for (uint tgK = 0; (tgRows !is null) && (tgK < tgRows.length()); ++tgK) {
			const uint tgR = uint(tgRows[tgK]);
			if ((tgR >= gComDef.length()) || (gComState[tgR] != CS_FINISHED))
				continue;
			const int tgId = int(gComId[tgR]);
			CCircuitUnit@ tgU = ai.GetTeamUnit(Id(tgId));
			if (tgU is null)
				continue;
			tgSeen.insertLast(tgId);
			const int tgS = tgU.GetStockpile();
			int tgFi = gTgpFid.find(tgId);
			if (tgFi < 0) {
				gTgpFid.insertLast(tgId);
				gTgpFs.insertLast(tgS);
				gTgpFfell.insertLast(-1000000);
				gTgpFst.insertLast(TGP_IDLE);
				gTgpFt.insertLast(0);
				gTgpFs0.insertLast(tgS);
				gTgpFpx.insertLast(0.f);
				gTgpFpz.insertLast(0.f);
				tgFi = int(gTgpFid.length()) - 1;
			}
			const uint tgFu = uint(tgFi);
			if (gTgpFst[tgFu] != TGP_IDLE)
				continue;   // TgpHeldTick has it
			if (tgS < gTgpFs[tgFu])
				gTgpFfell[tgFu] = ai.frame;
			gTgpFs[tgFu] = tgS;
			if (!tgLook || (tgS < 1) || (ai.frame - gTgpFfell[tgFu] < TGP_FELL_S * SECOND))
				continue;
			TgpTryFire(tgU, tgD, tgFu);
		}
	}
	for (int tgP = int(gTgpFid.length()) - 1; tgP >= 0; --tgP) {   // a launcher that is not ours and finished any more: its record goes
		const uint tgPu = uint(tgP);
		if (tgSeen.find(gTgpFid[tgPu]) >= 0)
			continue;
		if (gTgpFst[tgPu] != TGP_IDLE) {
			CCircuitUnit@ tgGone = ai.GetTeamUnit(Id(gTgpFid[tgPu]));
			if (tgGone !is null)
				TgpRelease(tgGone, "row");   // its ledger row changed but the unit stands: the DLL has it again
			if (gTgpHeldN > 0)
				--gTgpHeldN;
		}
		gTgpFid.removeAt(tgPu);
		gTgpFs.removeAt(tgPu);
		gTgpFfell.removeAt(tgPu);
		gTgpFst.removeAt(tgPu);
		gTgpFt.removeAt(tgPu);
		gTgpFs0.removeAt(tgPu);
		gTgpFpx.removeAt(tgPu);
		gTgpFpz.removeAt(tgPu);
	}
}

// from BigGunTick, once a second
void TgpTick()
{
	if (!TgpOn()) {
		if (gTgpFid.length() > 0)
			TgpLetGoAll();
		return;
	}
	TgpLauInit();
	TgpStaticsStep();
	if (ai.frame >= gTgpRefAt) {
		gTgpRefAt = ai.frame + 2 * SECOND;
		double tgT2 = Perf::T0();
		TgpRefresh();
		Perf::Add("tgp.refresh", tgT2);
	}
	if (ai.frame >= gTgpSteerNext) {
		gTgpSteerNext = ai.frame + TGP_FIRE_S * SECOND;
		double tgT4 = Perf::T0();
		TgpSteerPub();
		Perf::Add("tgp.steer", tgT4);
	}
	{
		double tgT3 = Perf::T0();
		TgpFireTick();
		Perf::Add("tgp.fire", tgT3);
	}
}

}  // namespace Market
