namespace Air {

// THE AIR STRIKE AS A PRICED DECISION (his 2026-10-05 report: a clear fusion a
// fresh bomber could kill is left standing; 48 gunships idle at home). Two
// groups decide on the same head: the bombers held at home (kind 0) and the
// gunships (kind 1). Every economy cell of theirs we know is priced: what dies
// there -- its metal and the income it denies them until rebuilt -- against
// the planes lost to the AA we know of on the way in, over the cell and on the
// way out, and their fighters that can reach the cell before we do. Damage is
// a race: our dps falls as their AA takes planes one by one, so a group either
// finishes the cell or is spent. GO flies the group at the best cell; WAIT
// keeps the bombers held and the gunships on home ground. Only what a player
// could know: remembered structures and units seen.

const string NNA_AIR = "kind,grpN,grpM,grpHP,grpDps,grpSpd,tgtV,tgtHP,tgtN,aaT,aaPath,aaFtr,flyS,killS,killF,lossN,lossM,netM,obsSurv,foeAAM,legacy,held,minute";
const int NA_WAIT = 0;
const int NA_GO = 1;
const int NA_N = 2;
const float NA_EPS = 0.01f;
const uint NA_CANDS = 32;

bool gNaHeader = false;
bool gNaCellOn = false;        // the wave in flight was sent at a priced economy cell
AIFloat3 gNaCellAt;
int gNaCellCleared = 0;
float gNaFlat = -1.f;
int gNaNextAt = -1;
int gNaTeamGoSeen = -1;   // the last team-army operation whose GO the strike decision answered
int gNaPhase = 0;
int gNaDecN = 0, gNaGoN = 0, gNaDevN = 0, gNaGoB = 0, gNaGoG = 0, gNaPullN = 0;
int gNaWaitFrom = -1;          // the bombers' last launch, or their first decision
int gNaLateN = 0;              // launches the cadence forced over a WAIT
int gNaRuleHeldN = 0;          // bomber GOs the net asked over the rule's WAIT, held (apex_wing_rule)
int gNaDeepN = 0;              // gunship decisions offered the unseen base
int gNaDeepLookAt = -1;        // our gunships last stood over it
bool gNaForced = false;        // this decision's GO was the cadence's, not the net's
int gNaLegacyNext = 0;
int gNaLegacyFrame = -1000;
string gNaLegacyWhy = "";
int gNaGunNow = -1;            // the gunship decision in force
AIFloat3 gNaGunGoal;
float gNaGunR = 0.f;
int gNaArriveAt = 0;
IUnitTask@ gNaTask = null;     // the gunships' own raid
array<int> gNaClaim;           // gunships pulled off a home pool, waiting to re-elect onto it
int gNaLogAt = 0;
int gNaGunN = 0, gNaGunHome = 0, gNaGunOut = 0;
float gNaE2M = -1.f;
float gNaObsDmg = -1.f;        // measured metal destroyed per bomber sent, for the type being priced
float gNaObsLost = -1.f;       // ...and planes lost per run

// the enemy as we know it, one snapshot per decision
array<AIFloat3> gNaTurP;        // their armed ground statics: the push's breach is made of these
array<int> gNaTurD;
int gNaBreachLogAt = 0;
array<AIFloat3> gNaEcoP;        // their economy: where, what, what its death costs them
array<int> gNaEcoD;
array<float> gNaEcoV;
array<AIFloat3> gNaArmP;        // their ground army, as last seen
array<int> gNaArmD;
bool gNaCellArmy = false;       // the cell the last decision chose is their army
int gNaArmyCandN = 0, gNaArmyBestN = 0, gNaArmyGoN = 0;
float gNaArmySeenM = 0.f;
array<AIFloat3> gNaAAP;         // their ground and static AA: where, reach, air dps
array<float> gNaAAR;
array<float> gNaAAV;
array<int> gNaAAD;            // the def, for an AA strike's metal and hp
array<AIFloat3> gNaFtP;         // their fighters: where, speed, air dps
array<float> gNaFtS;
array<float> gNaFtV;
int gNaSnapAt = -1;
int gNaCsAt = -1;
float gNaCsD = -1.f;
float gNaKeyD = 0.f;           // the deciding wing's damage before the AA spends it, x the AA: dps n^2 h / 2
uint gNaExtra0 = 0, gNaExtra1 = 0;
array<float> gNaAAG;
int gNaAAGw = 0, gNaAAGh = 0, gNaAAGAt = -2;
float gNaAAGc = 0.f;

// the bomber target that wing production prices (NaDemandStep)
array<int> gNaNeedDef;
array<int> gNaNeedN;
array<float> gNaNeedV;

class NaCand {
	AIFloat3 at;
	float v = 0.f;
	float hp = 0.f;
	int n = 0;
	float aaT = 0.f;      // air dps over the cell
	float aaR = 0.f;      // the longest air reach among the AA over it
	float aaH = 0.f;      // the health of the AA over it
	bool army = false;
}

class NaPrice {
	AIFloat3 at;
	float v = 0.f, hp = 0.f, aaT = 0.f, aaPath = 0.f, aaFtr = 0.f;
	float flyS = 0.f, killS = 0.f, killF = 0.f, lossN = 0.f, lossM = 0.f, netM = 0.f;
	int n = 0;
	bool army = false;
}

bool IsGunshipDef(int d)
{
	if ((d <= 0) || (d > Catalog::gDefCount))
		return false;
	return Catalog::gFlyer[d] && Catalog::gMobile[d] && !Catalog::gBuilder[d]
		&& !IsBomberDef(d) && !IsFighterDef(d) && !Catalog::gKamikaze[d]
		&& Catalog::gHitsLand[d] && (Catalog::gPower[d] > 1.f)
		&& (Catalog::gSurfT[d] > Catalog::gAirT[d]);
}

// Metal one energy is worth: the best converter the game offers.
float NaE2M()
{
	if (gNaE2M > 0.f)
		return gNaE2M;
	float r = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gAvailable[d] && (Catalog::gConvRatio[d] > r))
			r = Catalog::gConvRatio[d];
	}
	gNaE2M = (r > 0.f) ? r : 1.f / 60.f;
	return gNaE2M;
}

float NaAirDps(int d)
{
	if (Catalog::gSurfDpsOn)
		return Catalog::gAirDps[d];
	const float t = Catalog::gAirT[d] + Catalog::gSurfT[d] + Catalog::gWaterT[d];
	return (t > 0.f) ? Catalog::gDps[d] * Catalog::gAirT[d] / t : 0.f;
}

// OUR ESCORT MEETS THEIR FIGHTERS (his 11-09: "we often didn't have enough fighters when we would send in the
// bombers"). Under apex_air_escort_priced the fighters that would fly with the wave take their air dps off the
// fighters of theirs that reach the cell, so a strike with too few escorts prices lower and waits; the escort the
// wing asks the plant for (EscortWant) covers their fighters at the chosen cell.
int gNaEscOn = -1;
float gNaFtrNeed = 0.f;     // their fighters' air dps at the last bomber decision's best cell
bool NaEscortOn()
{
	if (gNaEscOn < 0)
	{
		gNaEscOn = (ai.GetTunable("apex_air_escort_priced", TUNE_AIR_ESCORT_PRICED) > 0.f) ? 1 : 0;
		AiLog("apex: escort-on t=" + ai.teamId + " on=" + gNaEscOn + " f=" + ai.frame);
	}
	return gNaEscOn > 0;
}

float NaEscortDps()
{
	if (!NaEscortOn())
		return 0.f;
	float a = 0.f;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(fd, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		const float per = NaAirDps(int(fd.id));
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && !Covering(us[k].id) && (FlightOutIdx(us[k].id) < 0)
				&& !InList(gHunters, us[k].id) && !FspTouring(us[k].id))   // apex-patch (local) 188: a fighter on a raid is no escort at home
				a += per;
		}
	}
	if (ai.GetTunable("apex_fighter_reserve", TUNE_FIGHTER_RESERVE) > 0.f)
		a *= 0.5f;   // apex-patch (local) 99p: half the home fighters stay home
	return a;
}

// apex-patch (local) 100: the fighters that fly with the next wave (free at home, half under 99p) as health and
// metal: they take their share of the AA on the way and over the cell (NaEval).
int gNaSoakAt = -1;
float gNaSoakH = 0.f, gNaSoakM = 0.f;
void NaSoakScan()
{
	if (gNaSoakAt == ai.frame)
		return;
	gNaSoakAt = ai.frame;
	gNaSoakH = 0.f;
	gNaSoakM = 0.f;
	if (!AirSoakOn())
		return;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(fd, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && !Covering(us[k].id) && (FlightOutIdx(us[k].id) < 0)
				&& !InList(gHunters, us[k].id) && !FspTouring(us[k].id)) {   // apex-patch (local) 188
				gNaSoakH += Catalog::gHealth[int(fd.id)];
				gNaSoakM += Catalog::gCostM[int(fd.id)];
			}
		}
	}
	if (ai.GetTunable("apex_fighter_reserve", TUNE_FIGHTER_RESERVE) > 0.f) {
		gNaSoakH *= 0.5f;
		gNaSoakM *= 0.5f;
	}
}

float NaEscorted(int kind, float ftrA, float escD)
{
	if ((kind != 0) || (escD <= 0.f))
		return ftrA;
	return (ftrA > escD) ? (ftrA - escD) : 0.f;
}

int NaEscortNeedN()
{
	if (!NaEscortOn() || (gNaFtrNeed <= 0.f))
		return 0;
	CCircuitDef@ fd = ((gFighter !is null) && (Have(gPlant2) > 0)) ? gFighter : gFighter1;
	if (fd is null)
		return 0;
	const float per = NaAirDps(int(fd.id));
	const int n = (per > 0.f) ? int(gNaFtrNeed / per) + 1 : 0;
	if (ai.frame >= gNaEscLogAt) {
		gNaEscLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: escort-price t=" + ai.teamId + " theirDps=" + int(gNaFtrNeed)
			+ " oursDps=" + int(NaEscortDps()) + " needN=" + n + " def=" + fd.GetName()
			+ " fighters=" + Fighters() + " scaled=" + ScaledFighters());
	}
	return n;
}
int gNaEscLogAt = 0, gNaEscSetLogAt = 0;

// GO NOW OR GO WITH THE ESCORT (issue #7): the strike now at the escort we have, against the same strike once the
// fighters it lacks are built, each as net metal per second over its cycle (escort build, flight out and back,
// rebuilding what it loses). The wait wins only on that rate.
int gNaEscWaitN = 0, gNaEscWaitLogAt = 0;
float NaEscortEtaS(float missDps)
{
	const bool t2 = (gFighter !is null) && (Have(gPlant2) > 0);
	CCircuitDef@ fd = t2 ? gFighter : gFighter1;
	CCircuitDef@ pd = t2 ? gPlant2 : gPlant1;
	if ((fd is null) || (pd is null) || (Have(pd) <= 0))
		return -1.f;
	const float per = NaAirDps(int(fd.id));
	const float bp = Catalog::gBuildPower[int(pd.id)] * float(Have(pd));
	const float inc = Eco::MInc();
	if ((per <= 0.f) || (bp <= 0.f) || (inc <= 0.f))
		return -1.f;
	const float n = ceil(missDps / per);
	const float tB = n * Catalog::gBuildTime[int(fd.id)] / bp;
	const float tM = n * Catalog::gCostM[int(fd.id)] / inc;
	return (tB > tM) ? tB : tM;
}

bool NaEscortWaitPays(const NaCand@ c, NaPrice@ now, float escD, int n, float h, float dps1, float cost1, float spd,
	float obs)
{
	if (!NaEscortOn() || (gNaFtrNeed <= escD) || (now is null) || FspQuietNow())   // apex-patch (local) 188: no launch waits for fighters in a quiet sky
		return false;
	const float tE = NaEscortEtaS(gNaFtrNeed - escD);
	if (tE <= 0.f)
		return false;
	NaPrice@ full = NaPrice();
	NaEval(c, now.aaPath, NaEscorted(0, NaFighterAA(c.at, now.flyS), gNaFtrNeed), n, h, dps1, cost1, spd, now.flyS,
		true, obs, full);
	if (full.netM <= 0.f)
		return false;
	const float inc = Eco::MInc();
	const float cycNow = 2.f * now.flyS + ((inc > 0.f) ? now.lossM / inc : 0.f);
	const float cycFull = tE + 2.f * now.flyS + ((inc > 0.f) ? full.lossM / inc : 0.f);
	const float rNow = now.netM / ((cycNow > 1.f) ? cycNow : 1.f);
	const float rFull = full.netM / ((cycFull > 1.f) ? cycFull : 1.f);
	const bool wait = rFull > rNow;
	if (wait)
		++gNaEscWaitN;
	if (ai.frame >= gNaEscWaitLogAt) {
		gNaEscWaitLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: escort-wait t=" + ai.teamId + " wait=" + (wait ? 1 : 0) + " netNow=" + int(now.netM)
			+ " netFull=" + int(full.netM) + " etaS=" + int(tE) + " cycNow=" + int(cycNow) + " cycFull=" + int(cycFull)
			+ " lossNow=" + int(now.lossM) + " lossFull=" + int(full.lossM) + " escD=" + int(escD)
			+ " need=" + int(gNaFtrNeed) + " waits=" + gNaEscWaitN);
	}
	return wait;
}
bool gHoardGo = false;   // apex-patch (local) 99n: this decision's GO is the hoard's
int gHoardGoN = 0;

// apex-patch (local) 210 D5: their valuable static buildings (Military::BtValDef) in sight or on radar, kept ten seconds, for the
// buildings near a geothermal plant that its explosion takes with it
array<float> gNgX, gNgZ, gNgM;
int gNgAt = -1000000;
void NgRefresh()
{
	if (ai.frame - gNgAt < 10 * SECOND)
		return;
	gNgAt = ai.frame;
	gNgX.resize(0);
	gNgZ.resize(0);
	gNgM.resize(0);
	const int ngTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int ngI = 0; ngI < ngTotal; ++ngI) {
		const int ngD = aiEnemyMgr.GetEnemyUnitDefAt(ngI);
		if (!Military::BtValDef(ngD))
			continue;
		const int ngLos = aiEnemyMgr.GetEnemyUnitLosAt(ngI);
		if ((ngLos < 0) || ((ngLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 ngP = aiEnemyMgr.GetEnemyUnitPosAt(ngI);
		if (!OnMap(ngP))
			continue;
		gNgX.insertLast(ngP.x);
		gNgZ.insertLast(ngP.z);
		gNgM.insertLast(Catalog::gCostM[ngD]);
	}
}

// What a dead economy building costs them: its metal, and its output until one
// of their constructors walks out from their base and builds it again.
float NaPrizeOf(int d, const AIFloat3& in at, const AIFloat3& in foe, float spotInc)
{
	float v = Catalog::gCostM[d];
	Military::NrConSpeed();
	const float rebuildS = at.distance2D(foe) / Military::gNrConSpd
			+ Catalog::gBuildTime[d] / Military::gNrConBP;
	float rate = Catalog::gMakeM[d] + Catalog::gMakeE[d] * NaE2M()
			+ Catalog::gConvCapacity[d] * Catalog::gConvRatio[d];
	if (Catalog::gExtractsM[d] > 0.f)
		rate += spotInc * Catalog::gExtractsM[d];
	// apex-patch (local) 99n: A DEAD PRODUCER COSTS THEM AT LEAST apex_air_impact_s OF ITS OUTPUT (user 2026-12-10: "the
	// cost is a combination of the cost of destroyed and impact to economy and production"), and a factory or nano its
	// build power turned into army at their army's metal per build effort. 0 = stock (rebuild time, no production).
	float npHold = rebuildS;
	const float npImpS = ai.GetTunable("apex_air_impact_s", TUNE_AIR_IMPACT_S);
	if (npImpS > 0.f) {
		if (npHold < npImpS)
			npHold = npImpS;
		if (!Catalog::gMobile[d] && (Catalog::gBuildPower[d] > 0.f))
			rate += Catalog::gBuildPower[d] * BpToM();
	}
	if (rate > 0.f)
		v += rate * npHold;
	// apex-patch (local) 210 D5: A GEOTHERMAL PLANT IS WORTH MORE DEAD (user 2026-12-21: "geos to be increased in value due to them being
	// volatile generally and damage or destroy things nearby"): apex_target_geo_mul times its value, plus the valuable buildings of theirs
	// within its death explosion's radius (Catalog::gBlastR, off the def). 1 = as before.
	if (Catalog::gNeedGeo[d] && (Catalog::gMakeE[d] > 0.f)) {
		const float geoMul = ai.GetTunable("apex_target_geo_mul", TUNE_TARGET_GEO_MUL);
		if (geoMul > 1.f) {
			float geoNear = 0.f;
			const float geoR = Catalog::gBlastR[d];
			if (geoR > 0.f) {
				NgRefresh();
				for (uint geoI = 0; geoI < gNgM.length(); ++geoI) {
					const float geoDx = gNgX[geoI] - at.x;
					const float geoDz = gNgZ[geoI] - at.z;
					const float geoD2 = geoDx * geoDx + geoDz * geoDz;
					if ((geoD2 <= geoR * geoR) && (geoD2 > 256.f))   // not itself
						geoNear += gNgM[geoI];
				}
			}
			v = v * geoMul + geoNear;
		}
	}
	return v;
}

// apex-patch (local) 99n: metal per second one unit of build power makes, as army: the median of cost / build time
// over the catalog's armed mobile defs, computed once the catalog is loaded.
float gBpToM = -1.f;
float BpToM()
{
	if (gBpToM >= 0.f)
		return gBpToM;
	if (Catalog::gDefCount <= 0)
		return 0.f;
	array<float> bpR;
	for (int bpD = 1; bpD <= Catalog::gDefCount; ++bpD) {
		if (!Catalog::gMobile[bpD] || (Catalog::gMaxRange[bpD] <= 0.f) || (Catalog::gBuildTime[bpD] <= 0.f)
			|| (Catalog::gCostM[bpD] <= 0.f))
			continue;
		bpR.insertLast(Catalog::gCostM[bpD] / Catalog::gBuildTime[bpD]);
	}
	// ACCEPTED: with no armed mobile defs the production term is 0 (every side has armed units).
	if (bpR.length() == 0) {
		gBpToM = 0.f;
		return 0.f;
	}
	bpR.sortAsc();
	gBpToM = bpR[bpR.length() / 2];
	AiLog(Factory::T() + "apex: bp-to-m t=" + ai.teamId + " ratio=" + Market::NnF(gBpToM, 4) + " n=" + bpR.length());
	return gBpToM;
}

float gNaSpotInc = -1.f;

// The average metal spot's income, for NaPrizeOf outside the strike snapshot.
float NaSpotInc()
{
	if (gNaSpotInc < 0.f) {
		float s = 0.f;
		for (uint i = 0; i < Market::gAllSpotInc.length(); ++i)
			s += Market::gAllSpotInc[i];
		gNaSpotInc = (Market::gAllSpotInc.length() > 0) ? s / float(Market::gAllSpotInc.length()) : 0.f;
	}
	return gNaSpotInc;
}
array<NaCand@> gNaCs;

void NaSnapEnemy(const AIFloat3& in foe)
{
	if (gNaSnapAt == ai.frame)
		return;
	gNaSnapAt = ai.frame;
	gNaEcoP.resize(0); gNaEcoD.resize(0); gNaEcoV.resize(0);
	gNaAAP.resize(0); gNaAAR.resize(0); gNaAAV.resize(0); gNaAAD.resize(0);
	gNaFtP.resize(0); gNaFtS.resize(0); gNaFtV.resize(0);
	gNaTurP.resize(0); gNaTurD.resize(0);
	gNaArmP.resize(0); gNaArmD.resize(0);
	if (gNaSpotInc < 0.f) {
		float s = 0.f;
		for (uint i = 0; i < Market::gAllSpotInc.length(); ++i)
			s += Market::gAllSpotInc[i];
		gNaSpotInc = (Market::gAllSpotInc.length() > 0) ? s / float(Market::gAllSpotInc.length()) : 0.f;
	}
	const bool armyOn = ai.GetTunable("apex_air_army_cells", TUNE_AIR_ARMY_CELLS) > 0.f;
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if ((d <= 0) || (d > Catalog::gDefCount))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		// apex-patch (local) 99t: past apex_anti_hunt_silos team silos an enemy anti-nuke is a bomber prize, x
		// apex_anti_hunt_mul its cost (user 2026-12-10: "bombing runs should prioritise ANs").
		if (Catalog::gAntiNuke[d] && !Catalog::gFlyer[d] && Brain::AntiHuntOn()) {
			if (Catalog::gMobile[d] && ((los & 3) == 0))
				continue;   // review 99t: a mobile one last seen elsewhere is not there now
			const AIFloat3 nhP = aiEnemyMgr.GetEnemyUnitPosAt(i);
			if (Catalog::gFloater[d] || !(Catalog::gSub[d] || (nhP.y < -16.f))) {
				gNaEcoP.insertLast(nhP);
				gNaEcoD.insertLast(d);
				gNaEcoV.insertLast(Catalog::gCostM[d] * ai.GetTunable("apex_anti_hunt_mul", TUNE_ANTI_HUNT_MUL));
			}
			continue;
		}
		const float aDps = NaAirDps(d);
		if ((aDps > 0.f) && (Catalog::gMaxRange[d] > 0.f)) {
			if (Catalog::gFlyer[d] && Catalog::gMobile[d]) {
				gNaFtP.insertLast(aiEnemyMgr.GetEnemyUnitPosAt(i));
				gNaFtS.insertLast(Catalog::gSpeed[d]);
				gNaFtV.insertLast(aDps);
			} else {
				gNaAAP.insertLast(aiEnemyMgr.GetEnemyUnitPosAt(i));
				gNaAAR.insertLast(Catalog::gAirRange[d]);
				gNaAAV.insertLast(aDps);
				gNaAAD.insertLast(d);
			}
		} else if (armyOn && Catalog::gMobile[d] && !Catalog::gFlyer[d] && !Catalog::gBuilder[d]
			&& (Catalog::gPower[d] > 1.f) && (Catalog::gCostM[d] > 0.f)) {
			const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
			if (!Catalog::gSub[d] && (p.y >= -16.f)) {
				gNaArmP.insertLast(p);
				gNaArmD.insertLast(d);
			}
		} else if (!Catalog::gMobile[d] && (Catalog::gMaxRange[d] > 0.f) && (Catalog::gSurfT[d] > 0.f)) {
			gNaTurP.insertLast(aiEnemyMgr.GetEnemyUnitPosAt(i));
			gNaTurD.insertLast(d);
		} else if (!Catalog::gMobile[d] && (Catalog::gMaxRange[d] <= 0.f)
			&& ((Catalog::gExtractsM[d] > 0.f) || (Catalog::gMakeE[d] > 0.f)
				|| (Catalog::gMakeM[d] > 0.f) || (Catalog::gConvCapacity[d] > 0.f)
				|| (Catalog::gBuildPower[d] > 0.f))) {
			const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
			// a submerged building is no prize to bombs or gunship guns (his 10-22)
			if (!Catalog::gFloater[d] && (Catalog::gSub[d] || (p.y < -16.f)))
				continue;
			gNaEcoP.insertLast(p);
			gNaEcoD.insertLast(d);
			gNaEcoV.insertLast(NaPrizeOf(d, p, foe, gNaSpotInc));
		}
	}
}

// The richest buildings, each with everything of theirs inside the cell around it.
void NaCands(float r, array<NaCand@>& out cs)
{
	if ((gNaCsAt == ai.frame) && (gNaCsD == gNaKeyD)) {
		cs = gNaCs;
		return;
	}
	gNaCsAt = ai.frame;
	gNaCsD = gNaKeyD;
	array<int> top;
	for (uint e = 0; e < gNaEcoV.length(); ++e) {
		uint at = top.length();
		while ((at > 0) && (gNaEcoV[top[at - 1]] < gNaEcoV[e]))
			--at;
		if (at >= NA_CANDS)
			continue;
		top.insertAt(at, int(e));
		if (top.length() > NA_CANDS)
			top.removeLast();
	}
	cs.resize(0);
	for (uint i = 0; i < top.length(); ++i) {
		NaCand c;
		c.at = gNaEcoP[top[i]];
		for (uint e = 0; e < gNaEcoP.length(); ++e) {
			if (gNaEcoP[e].distance2D(c.at) <= r) {
				c.v += gNaEcoV[e];
				c.hp += Catalog::gHealth[gNaEcoD[e]];
				++c.n;
			}
		}
		c.v *= NaEdgeF(c.at);   // apex-patch (local) 99p: the edge of their base first
		for (uint e = 0; e < gNaAAP.length(); ++e) {
			if (gNaAAP[e].distance2D(c.at) <= gNaAAR[e] + r * 0.5f) {
				c.aaT += gNaAAV[e];
				c.aaH += Catalog::gHealth[gNaAAD[e]];
				if (gNaAAR[e] > c.aaR)
					c.aaR = gNaAAR[e];
			}
		}
		cs.insertLast(c);
	}
	gNaExtra0 = cs.length();
	if ((gNaKeyD > 0.f) && EveryOn())
		NaCandsWon(r, top, cs);
	gNaExtra1 = cs.length();
	// The team push's breach while its go stands: the line's guns, struck as
	// the ground push lands (his 2026-10-07: combined air and ground).
	AIFloat3 bAt;
	float bR = 0.f;
	if (Market::PushGoAt(bAt, bR)) {
		NaCand c;
		c.at = bAt;
		for (uint e = 0; e < gNaTurP.length(); ++e) {
			if (gNaTurP[e].distance2D(bAt) <= bR) {
				c.v += Catalog::gCostM[gNaTurD[e]];
				c.hp += Catalog::gHealth[gNaTurD[e]];
				++c.n;
			}
		}
		// the team army's target need not be a turret line: its economy counts too
		for (uint e = 0; e < gNaEcoP.length(); ++e) {
			if (gNaEcoP[e].distance2D(bAt) <= bR) {
				c.v += gNaEcoV[e];
				c.hp += Catalog::gHealth[gNaEcoD[e]];
				++c.n;
			}
		}
		for (uint e = 0; e < gNaAAP.length(); ++e) {
			if (gNaAAP[e].distance2D(c.at) <= gNaAAR[e] + r * 0.5f) {
				c.aaT += gNaAAV[e];
				c.aaH += Catalog::gHealth[gNaAAD[e]];
				if (gNaAAR[e] > c.aaR)
					c.aaR = gNaAAR[e];
			}
		}
		if (c.n > 0)
			cs.insertLast(c);
		if ((c.n > 0) && (ai.frame >= gNaBreachLogAt)) {
			gNaBreachLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: air-breach t=" + ai.teamId + " at=" + int(bAt.x) + "," + int(bAt.z) + " guns=" + c.n + " m=" + int(c.v) + " aa=" + int(c.aaT));
		}
	}
	NaIsleCands(r, cs);   // apex-patch (local) 130
	gNaCs = cs;
}

// apex-patch (local) 130: SUPREME ISTHMUS AIR SEATS STRIKE THE ENEMY ISLANDS (user 2026-12-18: "air from both teams,
// which is spot 14 and 15, should also help contest both of the islands"; "Strike theirs only"; "Priced, weighted 3x").
// Seat 14 (NE) targets seat 5's islands, seat 15 (SW) seat 4's. Each island 126 holds is one more cell: what we have
// seen of theirs on it at its metal, x apex_isth_air_mul, with its anti-air as the risk. NaEval prices it as any other.
int gNaIsleSea = -2;          // -2 not yet decided, -1 off, else the sea seat whose islands we strike
int gNaIsleLogAt = 0;
int NaIsleSea()
{
	if (gNaIsleSea != -2)
		return gNaIsleSea;
	if (!Builder::gHomeSet)
		return -1;
	gNaIsleSea = -1;
	if ((ai.GetTunable("apex_isth_air", TUNE_ISTH_AIR) <= 0.f) || (int(AiTerrainWidth()) != 12288)
		|| (int(AiTerrainHeight()) != 12288))
		return gNaIsleSea;
	const float niR = ai.GetTunable("apex_isth_seat_r", TUNE_ISTH_SEAT_R);
	if (Builder::gHomePos.distance2D(AIFloat3(10150.f, 0.f, 600.f)) <= niR)
		gNaIsleSea = 5;
	else if (Builder::gHomePos.distance2D(AIFloat3(2200.f, 0.f, 11750.f)) <= niR)
		gNaIsleSea = 4;
	if (gNaIsleSea > 0)
		AiLog(Factory::T() + "apex: isth-air t=" + ai.teamId + " sea=" + gNaIsleSea + " ev=seat home="
			+ int(Builder::gHomePos.x) + "," + int(Builder::gHomePos.z));
	return gNaIsleSea;
}
void NaIsleCands(float r, array<NaCand@>& cs)
{
	const int niSea = NaIsleSea();
	if (niSea < 0)
		return;
	const float niR = ai.GetTunable("apex_isth_air_r", TUNE_ISTH_AIR_R);
	const float niMul = ai.GetTunable("apex_isth_air_mul", TUNE_ISTH_AIR_MUL);
	const bool niLog = ai.frame >= gNaIsleLogAt;
	bool niLogged = false;
	array<AIFloat3> niDone;
	for (uint niI = 0; niI < Market::gIlTab.length() / Market::IL_W; ++niI) {
		if (int(Market::gIlTab[niI * Market::IL_W]) != niSea)
			continue;
		const AIFloat3 niAt(Market::gIlTab[niI * Market::IL_W + 4], 0.f, Market::gIlTab[niI * Market::IL_W + 5]);
		bool niSeen = false;
		for (uint niJ = 0; niJ < niDone.length(); ++niJ)
			if (niDone[niJ].distance2D(niAt) < 1.f)
				niSeen = true;
		if (niSeen)
			continue;
		niDone.insertLast(niAt);
		NaCand c;
		c.at = niAt;
		for (uint e = 0; e < gNaAAP.length(); ++e) {
			if (gNaAAP[e].distance2D(niAt) <= niR) {
				c.v += Catalog::gCostM[gNaAAD[e]];
				c.hp += Catalog::gHealth[gNaAAD[e]];
				++c.n;
			}
		}
		for (uint e = 0; e < gNaTurP.length(); ++e) {
			if (gNaTurP[e].distance2D(niAt) <= niR) {
				c.v += Catalog::gCostM[gNaTurD[e]];
				c.hp += Catalog::gHealth[gNaTurD[e]];
				++c.n;
			}
		}
		for (uint e = 0; e < gNaEcoP.length(); ++e) {
			if (gNaEcoP[e].distance2D(niAt) <= niR) {
				c.v += gNaEcoV[e];
				c.hp += Catalog::gHealth[gNaEcoD[e]];
				++c.n;
			}
		}
		if (c.n == 0)
			continue;
		for (uint e = 0; e < gNaAAP.length(); ++e) {
			if (gNaAAP[e].distance2D(niAt) <= gNaAAR[e] + r * 0.5f) {
				c.aaT += gNaAAV[e];
				c.aaH += Catalog::gHealth[gNaAAD[e]];
				if (gNaAAR[e] > c.aaR)
					c.aaR = gNaAAR[e];
			}
		}
		if (niLog) {
			niLogged = true;
			AiLog(Factory::T() + "apex: isth-air t=" + ai.teamId + " sea=" + niSea + " isle=" + int(niAt.x) + ","
				+ int(niAt.z) + " m=" + int(c.v) + " aa=" + int(c.aaT) + " n=" + c.n);
		}
		c.v *= niMul;
		cs.insertLast(c);
	}
	if (niLogged)
		gNaIsleLogAt = ai.frame + 30 * SECOND;
}

// THEIR ARMY IS A CELL WHEN THEIR ECONOMY IS OUT OF REACH (todo/air-swarms-slow-push). Every cell was economy, so
// a wing their anti-air spends before it finishes anything had nothing to price above zero and stood at home.
// The densest blobs of their ground army, each worth its metal against the AA over it, the same race as any
// cell. Offered only then: 12-03, offered always, the first wings of a game left an open economy for 130 metal
// of army (0-2-2 against the same build without it).
void NaArmyCands(float r, array<NaCand@>& cs)
{
	gNaArmySeenM = 0.f;
	const uint nA = gNaArmP.length();
	if ((nA == 0) || (r <= 0.f))
		return;
	const int gw = int(float(AiTerrainWidth()) / r) + 1, gh = int(float(AiTerrainHeight()) / r) + 1;
	array<float> m(gw * gh), sx(gw * gh), sz(gw * gh);
	for (uint i = 0; i < m.length(); ++i) {
		m[i] = 0.f; sx[i] = 0.f; sz[i] = 0.f;
	}
	for (uint e = 0; e < nA; ++e) {
		int x = int(gNaArmP[e].x / r), z = int(gNaArmP[e].z / r);
		x = (x < 0) ? 0 : ((x >= gw) ? gw - 1 : x);
		z = (z < 0) ? 0 : ((z >= gh) ? gh - 1 : z);
		const float c = Catalog::gCostM[gNaArmD[e]];
		m[z * gw + x] += c;
		sx[z * gw + x] += c * gNaArmP[e].x;
		sz[z * gw + x] += c * gNaArmP[e].z;
		gNaArmySeenM += c;
	}
	array<int> top;
	const uint want = NA_CANDS / 4;
	for (uint i = 0; i < m.length(); ++i) {
		if (m[i] <= 0.f)
			continue;
		uint at = top.length();
		while ((at > 0) && (m[top[at - 1]] < m[i]))
			--at;
		if (at >= want)
			continue;
		top.insertAt(at, int(i));
		if (top.length() > want)
			top.removeLast();
	}
	for (uint i = 0; i < top.length(); ++i) {
		NaCand c;
		c.army = true;
		c.at = AIFloat3(sx[top[i]] / m[top[i]], 0.f, sz[top[i]] / m[top[i]]);
		for (uint e = 0; e < nA; ++e) {
			if (gNaArmP[e].distance2D(c.at) <= r) {
				c.v += Catalog::gCostM[gNaArmD[e]];
				c.hp += Catalog::gHealth[gNaArmD[e]];
				++c.n;
			}
		}
		for (uint e = 0; e < gNaAAP.length(); ++e) {
			if (gNaAAP[e].distance2D(c.at) <= gNaAAR[e] + r * 0.5f) {
				c.aaT += gNaAAV[e];
				c.aaH += Catalog::gHealth[gNaAAD[e]];
				if (gNaAAR[e] > c.aaR)
					c.aaR = gNaAAR[e];
			}
		}
		if (c.n > 0) {
			cs.insertLast(c);
			++gNaArmyCandN;
		}
	}
}

// The AA over each cell of the map, so a building's cover is one read.
void NaAAGrid(float r)
{
	if ((gNaAAGAt == gNaSnapAt) && (gNaAAGc == r))
		return;
	gNaAAGAt = gNaSnapAt;
	gNaAAGc = r;
	gNaAAGw = int(float(AiTerrainWidth()) / r) + 1;
	gNaAAGh = int(float(AiTerrainHeight()) / r) + 1;
	gNaAAG.resize(gNaAAGw * gNaAAGh);
	for (uint i = 0; i < gNaAAG.length(); ++i)
		gNaAAG[i] = 0.f;
	const float halfDiag = r * 0.7072f;
	for (uint e = 0; e < gNaAAP.length(); ++e) {
		const float reach = gNaAAR[e] + r * 0.5f;
		int x0 = int((gNaAAP[e].x - reach) / r), x1 = int((gNaAAP[e].x + reach) / r);
		int z0 = int((gNaAAP[e].z - reach) / r), z1 = int((gNaAAP[e].z + reach) / r);
		x0 = (x0 < 0) ? 0 : x0; z0 = (z0 < 0) ? 0 : z0;
		x1 = (x1 >= gNaAAGw) ? gNaAAGw - 1 : x1; z1 = (z1 >= gNaAAGh) ? gNaAAGh - 1 : z1;
		for (int z = z0; z <= z1; ++z) {
			for (int x = x0; x <= x1; ++x) {
				const AIFloat3 c((float(x) + 0.5f) * r, 0.f, (float(z) + 0.5f) * r);
				if (c.distance2D(gNaAAP[e]) <= reach + halfDiag)
					gNaAAG[z * gNaAAGw + x] += gNaAAV[e];
			}
		}
	}
}

float NaAAAt(const AIFloat3& in p)
{
	if ((gNaAAGw <= 0) || (gNaAAGc <= 0.f))
		return 0.f;
	int x = int(p.x / gNaAAGc), z = int(p.z / gNaAAGc);
	x = (x < 0) ? 0 : ((x >= gNaAAGw) ? gNaAAGw - 1 : x);
	z = (z < 0) ? 0 : ((z >= gNaAAGh) ? gNaAAGh - 1 : z);
	return gNaAAG[z * gNaAAGw + x];
}

// THE CELLS THIS WING BEATS (apex_air_every). The richest buildings sit under their AA, so a small wing found
// every one of them a loss and held for a wing one slow plant never fills. Each building is also ranked by
// what the wing at home could kill of it before the AA over it spends the wing -- the race's own
// dps n^2 h / 2A against its health -- and the best of those join the cells NaEval prices.
void NaCandsWon(float r, const array<int>& in top, array<NaCand@>& cs)
{
	NaAAGrid(r);
	array<int> pick;
	array<float> key;
	const uint want = NA_CANDS / 2;
	for (uint e = 0; e < gNaEcoV.length(); ++e) {
		if (top.find(int(e)) >= 0)
			continue;
		const float aa = NaAAAt(gNaEcoP[e]);
		const float hpE = Catalog::gHealth[gNaEcoD[e]];
		float k = gNaEcoV[e];
		if ((aa > 0.f) && (hpE > 0.f)) {
			const float f = gNaKeyD / (aa * hpE);
			if (f < 1.f)
				k *= f;
		}
		uint at = pick.length();
		while ((at > 0) && (key[at - 1] < k))
			--at;
		if (at >= want)
			continue;
		pick.insertAt(at, int(e));
		key.insertAt(at, k);
		if (pick.length() > want) {
			pick.removeLast();
			key.removeLast();
		}
	}
	for (uint i = 0; i < pick.length(); ++i) {
		NaCand c;
		c.at = gNaEcoP[pick[i]];
		for (uint e = 0; e < gNaEcoP.length(); ++e) {
			if (gNaEcoP[e].distance2D(c.at) <= r) {
				c.v += gNaEcoV[e];
				c.hp += Catalog::gHealth[gNaEcoD[e]];
				++c.n;
			}
		}
		for (uint e = 0; e < gNaAAP.length(); ++e) {
			if (gNaAAP[e].distance2D(c.at) <= gNaAAR[e] + r * 0.5f) {
				c.aaT += gNaAAV[e];
				c.aaH += Catalog::gHealth[gNaAAD[e]];
				if (gNaAAR[e] > c.aaR)
					c.aaR = gNaAAR[e];
			}
		}
		cs.insertLast(c);
	}
}

// Air dps times elmos flown inside its reach, on the straight line in.
float NaPathAA(const AIFloat3& in from, const AIFloat3& in to)
{
	const float len = from.distance2D(to);
	if ((len < 1.f) || (gNaAAP.length() == 0))
		return 0.f;
	const float seg = len / 6.f;
	float sum = 0.f;
	const float dx = to.x - from.x, dz = to.z - from.z;
	const float len2 = dx * dx + dz * dz;
	for (uint e = 0; e < gNaAAP.length(); ++e) {
		// over the cell is the race's, not the path's
		if (gNaAAP[e].distance2D(to) <= gNaAAR[e])
			continue;
		// farther from the whole segment than its reach: no sample point on it can be inside (the same sum, one
		// distance instead of six; this pass was 72% of the demand step and grew 107x over an hour)
		float u = ((gNaAAP[e].x - from.x) * dx + (gNaAAP[e].z - from.z) * dz) / len2;
		u = (u < 0.f) ? 0.f : ((u > 1.f) ? 1.f : u);
		const float cx = from.x + dx * u - gNaAAP[e].x, cz = from.z + dz * u - gNaAAP[e].z;
		if (cx * cx + cz * cz > gNaAAR[e] * gNaAAR[e])
			continue;
		for (int k = 0; k < 6; ++k) {
			const float f = (float(k) + 0.5f) / 6.f;
			const AIFloat3 p(from.x + (to.x - from.x) * f, 0.f, from.z + (to.z - from.z) * f);
			if (gNaAAP[e].distance2D(p) <= gNaAAR[e])
				sum += gNaAAV[e] * seg;
		}
	}
	return sum;
}

// A GUNSHIP WING FIGHTS THE AA ON ITS ROUTE (12-10, his 8v8: 18 Tyrannus and 12 gunships held at home all game,
// every one of 49 cells priced lossN=30 killF=0 -- the path AA, 117k-3.5M dps-elmos, was charged as damage taken
// without reply). Each AA whose reach touches the route joins the cell's AA in the square-law race NaEval runs.
NaCand@ NaGunRoute(const AIFloat3& in from, const NaCand@ c)
{
	NaCand@ o = NaCand();
	o = c;
	const float dx = c.at.x - from.x, dz = c.at.z - from.z;
	const float len2 = dx * dx + dz * dz;
	if (len2 < 1.f)
		return o;
	for (uint e = 0; e < gNaAAP.length(); ++e) {
		if (gNaAAP[e].distance2D(c.at) <= gNaAAR[e])
			continue;   // over the cell: already the cell's
		float u = ((gNaAAP[e].x - from.x) * dx + (gNaAAP[e].z - from.z) * dz) / len2;
		u = (u < 0.f) ? 0.f : ((u > 1.f) ? 1.f : u);
		const float cx = from.x + dx * u - gNaAAP[e].x, cz = from.z + dz * u - gNaAAP[e].z;
		if (cx * cx + cz * cz > gNaAAR[e] * gNaAAR[e])
			continue;
		o.aaT += gNaAAV[e];
		o.aaH += Catalog::gHealth[gNaAAD[e]];
		if (gNaAAR[e] > o.aaR)
			o.aaR = gNaAAR[e];
	}
	return o;
}

// Their fighters that reach the cell before we finish there.
// THEIR AA IS A TARGET (his 11-07: "if the enemy has lots of AA we can specifically target the AA. once we kill it
// we are more free to dominate"; "strikes against anti-air can unlock much more valuable strikes later on"; "attack
// aa when seen"). Each seen AA cluster is offered to the bomber wing as a cell worth its own metal plus what its
// death unlocks: how much the best economy strike's priced net rises with that cluster gone, over the cell and
// along the path (the same NaEval, run with and without it). AA guarding nothing worth having stays cheap.
int gNaAAOffered = 0, gNaAAUnlockLogAt = 0;
void NaAACands(array<NaCand@>& cs, float r, const AIFloat3& in ctr, int n, float h, float dps1, float cost1,
	float spd, float obs)
{
	const uint na = gNaAAP.length();
	if ((na == 0) || (cs.length() == 0) || (spd <= 0.f))
		return;
	// the prize: the richest candidate the wing is already offered
	uint pz = 0;
	for (uint i = 1; i < cs.length(); ++i)
		if (cs[i].v > cs[pz].v)
			pz = i;
	const NaCand@ prize = cs[pz];
	const float flyP = ctr.distance2D(prize.at) / spd;
	const float fAP = NaFighterAA(prize.at, flyP);
	NaPrice@ p0 = NaPrice();
	NaEval(prize, NaPathAA(ctr, prize.at), fAP, n, h, dps1, cost1, spd, flyP, true, obs, p0);
	const float net0 = (p0.netM > 0.f) ? p0.netM : 0.f;
	array<bool> taken(na, false);
	for (uint s = 0; s < na; ++s) {
		if (taken[s] || Catalog::gMobile[gNaAAD[s]])
			continue;
		NaCand c;
		c.at = gNaAAP[s];
		array<uint> mem;
		for (uint e = 0; e < na; ++e) {
			if (!taken[e] && !Catalog::gMobile[gNaAAD[e]] && (gNaAAP[e].distance2D(c.at) <= r)) {
				taken[e] = true;
				mem.insertLast(e);
				c.v += Catalog::gCostM[gNaAAD[e]];
				c.hp += Catalog::gHealth[gNaAAD[e]];
				++c.n;
			}
		}
		for (uint e = 0; e < na; ++e) {
			if (gNaAAP[e].distance2D(c.at) <= gNaAAR[e] + r * 0.5f) {
				c.aaT += gNaAAV[e];
				c.aaH += Catalog::gHealth[gNaAAD[e]];
				if (gNaAAR[e] > c.aaR)
					c.aaR = gNaAAR[e];
			}
		}
		// the prize without this cluster: its guns silenced over the cell and along the path
		NaCand q;
		q.at = prize.at;
		q.v = prize.v;
		q.hp = prize.hp;
		q.n = prize.n;
		q.aaT = prize.aaT;
		q.aaR = prize.aaR;
		q.aaH = prize.aaH;
		array<float> keep;
		for (uint m = 0; m < mem.length(); ++m) {
			const uint e = mem[m];
			if (gNaAAP[e].distance2D(prize.at) <= gNaAAR[e] + r * 0.5f) {
				q.aaT -= gNaAAV[e];
				q.aaH -= Catalog::gHealth[gNaAAD[e]];
			}
			keep.insertLast(gNaAAV[e]);
			gNaAAV[e] = 0.f;
		}
		if (q.aaT < 0.f)
			q.aaT = 0.f;
		if (q.aaH < 0.f)
			q.aaH = 0.f;
		const float pathQ = NaPathAA(ctr, prize.at);
		for (uint m = 0; m < mem.length(); ++m)
			gNaAAV[mem[m]] = keep[m];
		NaPrice@ p1 = NaPrice();
		NaEval(q, pathQ, fAP, n, h, dps1, cost1, spd, flyP, true, obs, p1);
		const float unlock = p1.netM - net0;
		if (unlock > 0.f)
			c.v += unlock;
		cs.insertLast(c);
		++gNaAAOffered;
		if ((unlock > 0.f) && (ai.frame >= gNaAAUnlockLogAt)) {
			gNaAAUnlockLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: air-aa-cell t=" + ai.teamId + " at=" + int(c.at.x) + "," + int(c.at.z) + " guns=" + c.n
				+ " m=" + int(c.v - unlock) + " unlock=" + int(unlock) + " prize=" + int(prize.v) + " net0="
				+ int(p0.netM) + " net1=" + int(p1.netM) + " offered=" + gNaAAOffered);
		}
	}
}

float NaFighterAA(const AIFloat3& in to, float flyS)
{
	float a = 0.f;
	for (uint e = 0; e < gNaFtP.length(); ++e) {
		if (gNaFtP[e].distance2D(to) <= gNaFtS[e] * flyS)
			a += gNaFtV[e];
	}
	return a;
}

// The race over the cell. n planes of h hp each, dps1 each, cost1 metal each.
// Linear attrition: planes fall at A/h a second, so the damage done by time t
// is dps1 (n t - A t^2 / 2h); the cell dies first or the group does.
float NaEval(const NaCand@ c, float pathAAx, float ftrA, int n, float h, float dps1, float cost1,
	float spd, float flyS, bool back, float obsSurv, NaPrice@ res)
{
	const float N = float(n);
	const float pathD = (spd > 0.f) ? pathAAx / spd : 0.f;
	// apex-patch (local) 100: a bomber wing's fighters take their share of the AA, by health
	// ...at most the wing's own health: a tiny wing is not hidden behind the whole fighter pool
	float soakS = 1.f, soakHf = 0.f;
	if (back && (h > 0.f) && (N > 0.f)) {
		NaSoakScan();
		soakHf = (gNaSoakH > N * h) ? N * h : gNaSoakH;
		if (soakHf > 0.f)
			soakS = N * h / (N * h + soakHf);
	}
	float lostIn = (h > 0.f) ? pathD * soakS / h : N;
	lostIn = (lostIn > N) ? N : lostIn;
	const float N1 = N - lostIn;
	const float A = (c.aaT + ftrA) * soakS;   // apex-patch (local) 100
	float killF = 0.f, tk = 0.f, lostT = 0.f;
	// A GUNSHIP WING SHOOTS THE AA THAT SHOOTS IT (his 11-13: a 80-103 gunship wing held all game, "too scared to use
	// them"). Both sides fall as they fire, so the square law: the wing outlasts AA of health H and dps A when
	// N^2 > A H / (h dps1), keeping sqrt(N^2 - A H / (h dps1)), then has the cell to itself. Their fighters are
	// taken at the AA's health per dps. Bombers do not shoot back and keep the race below.
	const bool race2 = !back && (c.aaT > 0.f) && (c.aaH > 0.f) && (h > 0.f) && (dps1 > 0.f)
		&& (ai.GetTunable("apex_air_gun_race", 1.f) > 0.f);
	if (race2 && (N1 > 0.f)) {
		const float Ht = c.aaH * A / c.aaT;
		const float K = A * Ht / (h * dps1);
		if (N1 * N1 > K) {
			const float Ns = sqrt(N1 * N1 - K);
			lostT = N1 - Ns;
			killF = (c.hp > 0.f) ? 1.f : 0.f;
			tk = Ht / (0.5f * (N1 + Ns) * dps1) + c.hp / (Ns * dps1);
		} else {
			lostT = N1;
		}
	} else if ((N1 > 0.f) && (dps1 > 0.f) && (c.hp > 0.f)) {
		if (A <= 0.f) {
			killF = 1.f;
			tk = c.hp / (N1 * dps1);
		} else {
			const float dMax = dps1 * N1 * N1 * h / (2.f * A);
			if (dMax >= c.hp) {
				float disc = N1 * N1 - 2.f * A * c.hp / (dps1 * h);
				disc = (disc > 0.f) ? disc : 0.f;
				tk = (N1 - sqrt(disc)) * h / A;
				killF = 1.f;
				lostT = A * tk / h;
			} else {
				killF = dMax / c.hp;
				tk = N1 * h / A;
				lostT = N1;
			}
		}
	}
	// THE WING FLIES THROUGH THEIR AA TO REACH THE TARGET AND BACK OUT (apex_aa_dwell; his 10-23: "make sure that
	// pricing factors in enemy AA we've seen"). The kill time alone left a 12-Brawler wing under 6 light AA and a
	// flak priced at killF 1.00 lossN 0.1; it lost all 12. One crossing of the cell's AA reach each way, at the
	// wing's speed, under the cell's whole AA.
	if (!race2 && (ai.GetTunable("apex_aa_dwell", TUNE_AA_DWELL) > 0.f) && (c.aaT > 0.f) && (c.aaR > 0.f) && (spd > 0.f)
		&& (h > 0.f) && (N1 > 0.f))
	{
		const float dwellS = 2.f * c.aaR / spd;
		lostT += c.aaT * soakS * dwellS / h;   // apex-patch (local) 100
		if (lostT > N1) {
			lostT = N1;
			killF = 0.f;
		}
	}
	float N2 = N1 - lostT;
	N2 = (N2 > 0.f) ? N2 : 0.f;
	float lostOut = 0.f;
	if (back && (h > 0.f)) {
		lostOut = pathD * soakS / h;   // apex-patch (local) 100
		lostOut = (lostOut > N2) ? N2 : lostOut;
	}
	float lossN = lostIn + lostT + lostOut;
	// apex-patch (local) 100: what the soak fighters lose, at their metal per health
	// ...and the AA they could not absorb, once they are dead, falls on the bombers
	float ftrLostM = 0.f;
	if ((soakS < 1.f) && (soakHf > 0.f) && (gNaSoakH > 0.f)) {
		float dmgF = lossN * h * (1.f - soakS) / soakS;
		if (dmgF > soakHf) {
			lossN += (dmgF - soakHf) / h;
			dmgF = soakHf;
		}
		ftrLostM = dmgF * gNaSoakM / gNaSoakH;
	}
	// MEASURED BEATS MODELLED: a scored run of this type carries the AA we never saw
	// ...as a number of planes, not a share: AA kills so many per pass, so a wing
	// bigger than the measured run loses no more than it did (his 10-11: mass and rush)
	if (obsSurv >= 0.f) {
		float floorN = N * (1.f - obsSurv);
		if ((gNaObsLost >= 0.f) && (floorN > gNaObsLost))
			floorN = gNaObsLost;
		if (lossN < floorN)
			lossN = floorN;
	}
	lossN = (lossN > N) ? N : lossN;
	// THE WHOLE WING IS SPENT (his 11-07: "of course there will be unexpected AA, i typically just assume 100% loss,
	// question is how much ill be able to kill"). Measured 11-07, 40-minute games at +50: priced loss shares
	// 0.39-0.61 against realized 0.69-0.87 at every wing size -- the AA we never saw. A bomber run is priced at its
	// whole cost; what it destroys is still the drop of the planes that reach the cell (lostIn and the cell's AA
	// above), so a wing that loses a fixed few on the way in pays only when it is big enough to drop on what matters.
	if (back && (ai.GetTunable("apex_air_full_loss", TUNE_AIR_FULL_LOSS) > 0.f))
		lossN = N * RfyLossShare();   // apex-patch (local) 187: the worst loss share of the last three scored raids (at least 0.5); the whole wing with none, as before
	// a building half-shot is repaired: only the ones finished count
	if ((killF < 1.f) && (c.n > 0))
		killF = float(int(killF * float(c.n))) / float(c.n);
	// ...and a scored run of this type caps what a plane sent actually destroys
	float got = c.v * killF;
	// apex-patch (local) 187: a bomber wing's cap is the best damage per arrived bomber of the last three scored raids; with none the run's own record
	float obsCap = gNaObsDmg;
	if (back && (RfyBestDmg() >= 0.f))
		obsCap = RfyBestDmg();
	if ((obsCap >= 0.f) && (got > obsCap * N))
		got = obsCap * N;
	if (res !is null) {
		res.at = c.at; res.v = c.v; res.hp = c.hp; res.n = c.n; res.aaT = c.aaT; res.army = c.army;
		res.aaPath = pathAAx; res.aaFtr = ftrA; res.flyS = flyS; res.killS = tk;
		res.killF = killF; res.lossN = lossN; res.lossM = lossN * cost1 + ftrLostM;   // apex-patch (local) 100
		res.netM = got - lossN * cost1 - ftrLostM;
	}
	return got - lossN * cost1 - ftrLostM;
}

// The group a decision is about: held bombers (kind 0) or gunships (kind 1).
array<CCircuitUnit@> gNaU;
array<IUnitTask@> gNaT;

void NaSnapGroup(int kind, float& out grpM, float& out hp, float& out dps, float& out spd, AIFloat3& out ctr)
{
	gNaU.resize(0);
	gNaT.resize(0);
	grpM = 0.f; hp = 0.f; dps = 0.f; spd = 0.f;
	float cx = 0.f, cz = 0.f;
	if (kind == 0) {
		for (int i = 0; i < 2; ++i) {
			CCircuitDef@ d = StrikeDef(i);
			if (d is null)
				continue;
			array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
			if (us is null)
				continue;
			for (uint k = 0; k < us.length(); ++k) {
				if ((us[k] is null) || InWave(us[k].id) || Covering(us[k].id))
					continue;
				gNaU.insertLast(us[k]);
				gNaT.insertLast(null);
			}
		}
	} else {
		for (uint i = 0; i < Military::gSquads.length(); ++i) {
			IUnitTask@ t = Military::gSquads[i];
			if ((t is null) || t.IsDead())
				continue;
			const int ft = t.GetFightType();
			if ((ft != int(Task::FightType::RAID)) && (ft != int(Task::FightType::DEFEND)))
				continue;
			array<CCircuitUnit@>@ on = t.GetUnits();
			if (on is null)
				continue;
			for (uint j = 0; j < on.length(); ++j) {
				if ((on[j] is null) || (on[j].circuitDef is null)
					|| !IsGunshipDef(int(on[j].circuitDef.id)))
					continue;
				gNaU.insertLast(on[j]);
				gNaT.insertLast(t);
			}
		}
	}
	for (uint i = 0; i < gNaU.length(); ++i) {
		const int d = int(gNaU[i].circuitDef.id);
		grpM += Catalog::gCostM[d];
		hp += Catalog::gHealth[d];
		dps += Catalog::gSurfDps[d];
		spd = ((spd <= 0.f) || (Catalog::gSpeed[d] < spd)) ? Catalog::gSpeed[d] : spd;
		const AIFloat3 p = gNaU[i].GetPos(ai.frame);
		cx += p.x; cz += p.z;
	}
	if (gNaU.length() > 0) {
		ctr = AIFloat3(cx / float(gNaU.length()), 0.f, cz / float(gNaU.length()));
		ctr.y = ai.GetElevationAt(ctr);
	}
}

float NnAirScore(const array<float>& in st, const array<float>& in f, array<float>& w)
{
	return Market::NnHeadScore(Market::NNA_ON, Market::NNA_STATE, NNA_AIR, Market::NNA_S,
		Market::NNA_O, Market::NNA_H, Market::NNA_XM, Market::NNA_XS, Market::NNA_W1,
		Market::NNA_B1, Market::NNA_W2, Market::NNA_B2, Market::NNA_WO, Market::NNA_BO,
		Market::NNA_TRUST, st, f, w);
}

string NaName(int o) { return (o == NA_GO) ? "GO" : "WAIT"; }

AIFloat3 NaFoe()
{
	AIFloat3 foe = Front::FoeAnchor();
	if (!OnMap(foe))
		foe = aiEnemyMgr.GetEnemyPos();
	return foe;
}

array<NaPrice@> gNaAskP;
array<uint> gNaAskI;
int gNaAskDec = 0, gNaAskGot = 0, gNaAskMiss = 0;
float gNaAskWait = 0.f;

// Every candidate a decision priced, so a model can be taught the whole choice, not only the winner. Joined to its
// "apex: nnair" line by t, f and kind; i is the candidate's index, the army cells after the economy cells.
void NaLogCand(int kind, uint i, int n, float cost1, NaPrice@ p)
{
	gNaAskP.insertLast(p);
	gNaAskI.insertLast(i);
	AiLog("apex: nnair-cand t=" + ai.teamId + " f=" + ai.frame + " kind=" + kind + " i=" + i + " at=" + int(p.at.x)
		+ "," + int(p.at.z) + " v=" + int(p.v) + " hp=" + int(p.hp) + " bld=" + p.n + " army=" + (p.army ? 1 : 0)
		+ " wing=" + n + " planeM=" + int(cost1) + " aaT=" + int(p.aaT) + " aaPath=" + int(p.aaPath) + " aaFtr="
		+ int(p.aaFtr) + " flyS=" + int(p.flyS) + " killS=" + int(p.killS) + " killF=" + Market::NnF(p.killF, 3)
		+ " lossN=" + Market::NnF(p.lossN, 2) + " netM=" + int(p.netM));
}

// The helper's scores replace the rule's expected kill and loss per candidate (Fable L128). The DLL hands it the list
// and waits for the answer; no answer (no --air-ask, no helper, a timeout) keeps the rule's numbers, and a score equal
// to the rule's at its printed precision keeps the rule's exact one, so an echo changes nothing. Returns the index in
// gNaAskP of the best candidate after the scores, -1 with no answer.
int NaAsk(int kind, int n, float grpM, float hpSum, float dpsSum, float spd, float cost1, float obs)
{
	gNaAskWait = 0.f;
	const uint nc = gNaAskP.length();
	if (nc == 0)
		return -1;
	++gNaAskDec;
	const int held = (kind == 0) ? HomeBombers() : n;
	string q = "Q " + gNaAskDec + " " + ai.frame + " " + kind + " " + nc + " " + held + "\n";
	array<float> kM(nc), lM(nc);
	for (uint k = 0; k < nc; ++k) {
		NaPrice@ p = gNaAskP[k];
		kM[k] = p.netM + p.lossM;
		lM[k] = p.lossM;
		q += "A " + gNaAskDec + " " + gNaAskI[k] + " " + int(p.at.x) + " " + int(p.at.z) + " " + int(p.v) + " "
			+ int(p.hp) + " " + p.n + " " + (p.army ? 1 : 0) + " " + n + " " + int(grpM) + " " + int(hpSum) + " "
			+ int(dpsSum) + " " + Market::NnF(spd, 2) + " " + int(cost1) + " " + int(p.aaT) + " " + int(p.aaPath) + " "
			+ int(p.aaFtr) + " " + Market::NnF(p.flyS, 1) + " " + Market::NnF(p.killS, 1) + " "
			+ Market::NnF(p.killF, 3) + " " + Market::NnF(p.lossN, 3) + " " + Market::NnF(kM[k], 2) + " "
			+ Market::NnF(lM[k], 2) + " " + Market::NnF(obs, 3) + "\n";
	}
	const string rep = ai.ArmyNetAirAsk(q);
	if (rep.length() == 0) {
		++gNaAskMiss;
		return -1;
	}
	++gNaAskGot;
	int moved = 0, scored = 0;
	array<string>@ lines = rep.split("\n");
	for (uint l = 0; l < lines.length(); ++l) {
		array<string>@ t = lines[l].split(" ");
		if ((t.length() >= 3) && (t[0] == "W") && (int(parseInt(t[1])) == gNaAskDec)) {
			const float w = float(parseFloat(t[2]));
			gNaAskWait = (w > 0.f) ? w : 0.f;
			continue;
		}
		if ((t.length() < 5) || (t[0] != "S") || (int(parseInt(t[1])) != gNaAskDec))
			continue;
		const uint ci = uint(parseInt(t[2]));
		for (uint k = 0; k < nc; ++k) {
			if (gNaAskI[k] != ci)
				continue;
			++scored;
			const float rk = float(parseFloat(t[3]));
			const float rl = float(parseFloat(t[4]));
			if ((abs(rk - kM[k]) > 0.006f) || (abs(rl - lM[k]) > 0.006f)) {
				NaPrice@ p = gNaAskP[k];
				p.lossM = rl;
				p.lossN = (cost1 > 0.f) ? rl / cost1 : p.lossN;
				p.netM = rk - rl;
				++moved;
			}
			break;
		}
	}
	int bestK = 0;
	for (uint k = 1; k < nc; ++k)
		if (gNaAskP[k].netM > gNaAskP[bestK].netM)
			bestK = int(k);
	AiLog("apex: nnair-ask t=" + ai.teamId + " f=" + ai.frame + " kind=" + kind + " dec=" + gNaAskDec + " cands=" + nc
		+ " scored=" + scored + " moved=" + moved + " wait=" + Market::NnF(gNaAskWait, 1) + " best=" + gNaAskI[bestK]
		+ " net=" + int(gNaAskP[bestK].netM) + " got=" + gNaAskGot + " miss=" + gNaAskMiss);
	return bestK;
}

// One decision for one group. Returns the option chosen, -1 when there was no group.
int NaDecide(int kind, const string why)
{
	if (!Builder::gHomeSet || TairOn()) {
		if (kind == 0)
			LhReset();   // apex-patch (local) 99p
		EvNoteSkip(kind, "teamair");
		return -1;
	}
	if ((kind == 0) && gStrike) {
		LhReset();   // apex-patch (local) 99p
		EvNoteSkip(kind, "out");
		return -1;
	}
	const double _t = Perf::T0();
	float grpM, hpSum, dpsSum, spd;
	AIFloat3 ctr = Builder::gHomePos;
	NaSnapGroup(kind, grpM, hpSum, dpsSum, spd, ctr);
	const int n = int(gNaU.length());
	if ((n == 0) || (spd <= 0.f)) {
		if (kind == 0)
			LhReset();   // apex-patch (local) 99p
		EvNoteSkip(kind, "none");
		Perf::Add("air.nnair", _t);
		return -1;
	}
	const bool legacy = (kind == 0) && (ai.frame - gNaLegacyFrame <= 8);
	const AIFloat3 foe = NaFoe();
	NaSnapEnemy(OnMap(foe) ? foe : ctr);
	const float r = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	array<NaCand@> cs;
	gNaKeyD = EveryOn() ? dpsSum * hpSum * 0.5f : 0.f;
	NaCands(r, cs);
	const uint ex0 = gNaExtra0, ex1 = gNaExtra1;
	gNaKeyD = 0.f;
	// THE BASE NOBODY HAS SEEN (his 2026-10-12: the gunships never got deep enough to find the fusions,
	// and with no air scout bought for them they hit edge mexes or flew at cells worth 0). A gunship wing
	// prices their mirrored start as a cell holding the economy we have not found yet.
	if ((kind == 1) && Builder::gHomeSet) {
		// the enemy start box nearest us (apex_gun_refuse): the mirror is empty on a map whose starts are not
		// point-symmetric -- the wing flew to it ten times in four minutes on gunship_aa_hidden
		AIFloat3 deep(AiTerrainWidth() - Builder::gHomePos.x, 0.f, AiTerrainHeight() - Builder::gHomePos.z);
		if (GunRefuseOn()) {
			const AIFloat3 box = ai.GetNearestEnemyBox(Builder::gHomePos);
			if (box.x >= 0.f)
				deep = box;
		}
		if (OnMap(deep) && (ctr.distance2D(deep) <= r))
			gNaDeepLookAt = ai.frame;
		const float seats = (Military::AllyCount() > 1.f) ? Military::AllyCount() : 1.f;
		float seenHere = 0.f, aaAll = 0.f, ecoM = 0.f;
		for (uint e = 0; e < gNaEcoP.length(); ++e) {
			ecoM += Catalog::gCostM[gNaEcoD[e]];
			if (gNaEcoP[e].distance2D(deep) <= r)
				seenHere += Catalog::gCostM[gNaEcoD[e]];
		}
		float aaHAll = 0.f;
		for (uint e = 0; e < gNaAAV.length(); ++e) {
			aaAll += gNaAAV[e];
			aaHAll += Catalog::gHealth[gNaAAD[e]];
		}
		float fade = 1.f;
		if (gNaDeepLookAt >= 0) {
			const float horizon = ai.GetTunable("apex_ghost_stale_min", TUNE_GHOST_STALE_MIN) * float(MINUTE);
			fade = (horizon > 1.f) ? (float(ai.frame - gNaDeepLookAt) / horizon) : 1.f;
			if (fade > 1.f)
				fade = 1.f;
		}
		const float unseen = (MirrorPrize() / seats - seenHere) * fade;
		const float mph = Market::StructureMetalPerHp();
		if ((unseen > 0.f) && (mph > 0.f) && OnMap(deep)) {
			NaCand c;
			c.at = deep;
			c.v = unseen;
			c.hp = unseen / mph;
			const float per = (gNaEcoP.length() > 0) ? (ecoM / float(gNaEcoP.length())) : unseen;
			c.n = (per > 1.f) ? int(unseen / per) + 1 : 1;
			for (uint e = 0; e < gNaAAP.length(); ++e) {
				if (gNaAAP[e].distance2D(deep) <= gNaAAR[e] + r * 0.5f) {
					c.aaT += gNaAAV[e];
					c.aaH += Catalog::gHealth[gNaAAD[e]];
					if (gNaAAR[e] > c.aaR)
						c.aaR = gNaAAR[e];
				}
			}
			if (c.aaT < aaAll / seats) {
				c.aaT = aaAll / seats;
				c.aaH = aaHAll / seats;
				for (uint e = 0; e < gNaAAR.length(); ++e)
					if (gNaAAR[e] > c.aaR)
						c.aaR = gNaAAR[e];
			}
			cs.insertLast(c);
			++gNaDeepN;
		}
	}
	const float h = hpSum / float(n);
	const float dps1 = dpsSum / float(n);
	const float cost1 = grpM / float(n);
	const float obs = (kind == 0) ? ObsSurv(DominantBomberDef()) : -1.f;
	gNaObsDmg = (kind == 0) ? ObsDmg(DominantBomberDef()) : -1.f;
	gNaObsLost = (kind == 0) ? ObsLost(DominantBomberDef()) : -1.f;
	if ((kind == 0) && (ai.GetTunable("apex_air_aa_unlock", TUNE_AIR_AA_UNLOCK) > 0.f))
		NaAACands(cs, r, ctr, n, h, dps1, cost1, spd, obs);
	NaPrice@ best = NaPrice();
	bool have = false;
	uint bestI = 0;
	bool bestClr = false;   // apex-patch (local) 99p: a cell the wing can clear outranks a richer one it cannot
	const bool clrOn = (kind == 0) && (ai.GetTunable("apex_edge_first", TUNE_EDGE_FIRST) > 0.f);
	const float escD = (kind == 0) ? NaEscortDps() : 0.f;
	bool ecoReach = false;
	gNaAskP.resize(0);
	gNaAskI.resize(0);
	for (uint i = 0; i < cs.length(); ++i) {
		const float flyS = ctr.distance2D(cs[i].at) / spd;
		NaCand@ ci = (kind == 1) ? NaGunRoute(ctr, cs[i]) : cs[i];
		const float pAA = (kind == 1) ? 0.f : NaPathAA(ctr, cs[i].at);
		const float fAA = NaEscorted(kind, NaFighterAA(cs[i].at, flyS), escD);
		NaPrice@ p = NaPrice();
		const float pain = (kind == 1) ? NaPainFade(cs[i].at, r) : 1.f;
		if (pain < 1.f) {
			NaCand pc = ci;
			pc.v *= pain;
			NaEval(pc, pAA, fAA, n, h, dps1, cost1, spd, flyS, kind == 0, obs, p);
		} else {
			NaEval(ci, pAA, fAA, n, h, dps1, cost1, spd, flyS, kind == 0, obs, p);
		}
		NaLogCand(kind, i, n, cost1, p);
		if ((p.killF > 0.f) || (ci.aaT + pAA + fAA <= 0.f))
			ecoReach = true;
		const bool pClr = clrOn && (p.killF >= 0.5f);
		if (!have || (pClr && !bestClr) || ((pClr == bestClr) && (p.netM > best.netM))) {
			bestClr = pClr;
			@best = p;
			have = true;
			bestI = i;
		}
	}
	if (have && !ecoReach && (ai.GetTunable("apex_air_army_cells", TUNE_AIR_ARMY_CELLS) > 0.f)) {
		array<NaCand@> arm;
		NaArmyCands(r, arm);
		for (uint i = 0; i < arm.length(); ++i) {
			const float flyS = ctr.distance2D(arm[i].at) / spd;
			NaPrice@ p = NaPrice();
			NaEval((kind == 1) ? NaGunRoute(ctr, arm[i]) : arm[i], (kind == 1) ? 0.f : NaPathAA(ctr, arm[i].at), NaEscorted(kind, NaFighterAA(arm[i].at, flyS), escD),
				n, h, dps1, cost1, spd, flyS, kind == 0, obs, p);
			NaLogCand(kind, cs.length() + i, n, cost1, p);
			if (p.netM > best.netM) {
				@best = p;
				bestI = cs.length();
			}
		}
	}
	gNaAskWait = 0.f;
	if (have) {
		const int k = NaAsk(kind, n, grpM, hpSum, dpsSum, spd, cost1, obs);
		if (k >= 0) {
			@best = gNaAskP[k];
			bestI = (gNaAskI[k] >= cs.length()) ? cs.length() : gNaAskI[k];
		}
	}
	if (have && (kind == 0) && NaEscortOn()) {
		EvSnapFoeAir();
		const float live = NaFighterAA(best.at, ctr.distance2D(best.at) / spd);
		gNaFtrNeed = (gEvFoeFtrDps > live) ? gEvFoeFtrDps : live;
		if (ai.frame >= gNaEscSetLogAt) {
			gNaEscSetLogAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: escort-need t=" + ai.teamId + " live=" + int(live) + " mem=" + int(gEvFoeFtrDps)
				+ " wingBuys=" + (WingBuys() ? 1 : 0) + " lead=" + (IsAirLead() ? 1 : 0) + " held=" + int(StandingHeldMass()));
		}
	}
	if (have && (kind == 0)) {   // apex-patch (local) 99o: where the wing's wanted look goes
		gNaBestAt = best.at;
		gNaBestHas = true;
	}
	const bool escWait = have && (kind == 0) && (bestI < cs.length())
		&& NaEscortWaitPays(cs[bestI], best, escD, n, h, dps1, cost1, spd, obs);
	int rule;
	if (have)
		rule = ((best.netM > gNaAskWait + ((kind == 0) ? ai.GetTunable("apex_air_net_margin", TUNE_AIR_NET_MARGIN) * grpM : 0.f)) && !escWait)
				? NA_GO : NA_WAIT;   // apex-patch (local): a bomber strike needs a margin, not just net > ask-wait
	else
		rule = legacy ? NA_GO : NA_WAIT;   // nothing of theirs known: the wing's own clock
	array<float> st;
	Market::NnState(null, st);
	const int held = (kind == 0) ? HomeBombers() : n;
	array<float> f;
	f.insertLast(float(kind));
	f.insertLast(float(n));
	f.insertLast(grpM);
	f.insertLast(hpSum);
	f.insertLast(dpsSum);
	f.insertLast(spd);
	f.insertLast(best.v);
	f.insertLast(best.hp);
	f.insertLast(float(best.n));
	f.insertLast(best.aaT);
	f.insertLast(best.aaPath);
	f.insertLast(best.aaFtr);
	f.insertLast(best.flyS);
	f.insertLast(best.killS);
	f.insertLast(best.killF);
	f.insertLast(best.lossN);
	f.insertLast(best.lossM);
	f.insertLast(have ? best.netM : 0.f);
	f.insertLast(obs);
	f.insertLast(EnemyAACost());
	f.insertLast(legacy ? 1.f : 0.f);
	f.insertLast(float(held));
	f.insertLast(float(ai.frame) / 1800.f);
	array<float> w(NA_N);
	for (int o = 0; o < NA_N; ++o)
		w[o] = (o == rule) ? 1.f : NA_EPS;
	const float trust = NnAirScore(st, f, w);
	float sum = 0.f;
	for (int o = 0; o < NA_N; ++o)
		sum += w[o];
	const float flat = Market::NnHeadFlat();
	const bool explore = flat > 0.f;
	if (Market::gNnExplore)
		gNaFlat = flat;
	array<float> pr(NA_N);
	for (int o = 0; o < NA_N; ++o) {
		if ((trust > 0.f) || (flat > 0.f))
			pr[o] = (1.f - flat) * w[o] / sum + flat / float(NA_N);
		else
			pr[o] = (o == rule) ? 1.f : 0.f;
	}
	int chosen = rule;
	if (flat > 0.f) {
		const float x = float(AiRandom(0, 10000)) / 10000.f;
		chosen = (x < pr[NA_WAIT]) ? NA_WAIT : NA_GO;
	} else if (trust > 0.f) {
		chosen = Market::NnTop(pr, rule);
		// THE BOMBER WING MASSES ON ITS OWN PRICE (his 11-07: late air "tends to disappear"; "we dont want to be in
		// a situation where we are perpetually massing"). Measured 11-07, 40-minute games at +50: the net turned
		// 162 of 518 WAITs into GO, the strikes that flew 1-3 bombers into heavy AA at a priced net of -150..-300 --
		// a net trained by the pg loop stopped 11-04 for noise. The rule's WAIT stands for the bombers; the
		// cadence below (AIR_CADENCE) still sends a wing at its bar, so the massing ends.
		if ((kind == 0) && (rule == NA_WAIT) && (chosen == NA_GO)
			&& (ai.GetTunable("apex_wing_rule", TUNE_WING_RULE) > 0.f))
		{
			chosen = NA_WAIT;
			++gNaRuleHeldN;
		}
		// Gunships never go where their own price loses (his 11-15: 100+ gunships hovered over a killF=0, net=-321
		// cell for 14 minutes while their base died; WAIT holds them on home ground).
		if ((kind == 1) && (rule == NA_WAIT) && (chosen == NA_GO) && have && (best.netM < 0.f)) {
			chosen = NA_WAIT;
			++gNaRuleHeldN;
		}
		Market::NnOneHot(pr, chosen);
	}
	// GO needs somewhere to go: with nothing known and no wing clock, WAIT stands
	// ...so WAIT ran with certainty, and the row says so
	if (!have && !((kind == 0) && gStrikeHas)) {
		chosen = NA_WAIT;
		pr[NA_WAIT] = 1.f;
		pr[NA_GO] = 0.f;
	}
	// A wing held a whole cadence since its last launch goes at the best cell it knows (his 2026-10-12, "the wing
	// always flies") -- but not into a run its own price says loses (his 11-13, watching 9 bombers fly at a priced
	// -1,510 into 1,453 metal of AA with one fighter, after a run that lost all 5: "yes do it").
	if (kind == 0) {
		if (gNaWaitFrom < 0)
			gNaWaitFrom = ai.frame;
		if (have && (chosen == NA_WAIT) && ((best.netM >= ai.GetTunable("apex_air_net_margin", TUNE_AIR_NET_MARGIN) * grpM) || (ai.GetTunable("apex_air_cadence_net", 1.f) <= 0.f)) && (ai.frame - gNaWaitFrom >= AIR_CADENCE)
			&& (CmdBomberMass() >= DeadlineBombBar()) && (CmdBomberMass() >= NaFinishBar()))
		{
			chosen = NA_GO;
			pr[NA_WAIT] = 0.f;
			pr[NA_GO] = 1.f;
			++gNaLateN;
			gNaForced = true;
		}
	}
	// apex-patch (local) 99n: A HOARD AT ITS BAR ALL GOES (user 2026-12-10: "once it accumulates to a certain amount they
	// should go out"; "strategic bombings may cost more, but are valuable in longer term ... so first all will go"; the
	// amount: Apex's own wing bar). Patch 50's margin charged the whole held group against each cell, so the larger the
	// hoard the less it flew (t4, 8v8 2026-12-10: 304 decisions, 0 GO). No net, finish or escort test: the wing
	// flies at the best cell it knows, by net, even a negative one.
	if ((kind == 0) && have && (ai.GetTunable("apex_hoard_go", TUNE_HOARD_GO) > 0.f)
		&& (CmdBomberMass() >= DeadlineBombBar()))
	{
		if (chosen == NA_WAIT) {
			chosen = NA_GO;
			pr[NA_WAIT] = 0.f;
			pr[NA_GO] = 1.f;
			gNaForced = true;
		}
		gHoardGo = true;
		++gHoardGoN;
		AiLog(Factory::T() + "apex: hoard-go t=" + ai.teamId + " mass=" + int(CmdBomberMass()) + " bar=" + int(DeadlineBombBar())
			+ " bombers=" + HomeBombers() + " cell=" + int(best.at.x) + "," + int(best.at.z) + " prize=" + int(best.v)
			+ " net=" + int(best.netM) + " escNeedDps=" + int(gNaFtrNeed) + " escDps=" + int(NaEscortDps())
			+ " n=" + gHoardGoN);
		AiLog(Factory::T() + "apex: hoard-cell t=" + ai.teamId + " edge=" + Market::NnF(NaEdgeF(best.at), 2)   // 99p
			+ " clear=" + (bestClr ? 1 : 0) + " killF=" + Market::NnF(best.killF, 2) + " top=" + NaCellTop(best.at, r)
			+ " raidMul=" + Market::NnF(gRaidMul, 2));
	}
	// apex-patch (local) 99o: one hold on a bomber GO (strike look; 99p adds the muster). Any other outcome ends it.
	if (kind == 0) {
		if ((chosen == NA_GO) && have && LhHolds(best.at)) {
			chosen = NA_WAIT;
			pr[NA_WAIT] = 1.f;
			pr[NA_GO] = 0.f;
		} else {
			LhEnd(chosen == NA_GO, have ? best.at : gNaBestAt);
		}
	}
	++gNaDecN;
	if ((chosen != rule) && !gNaForced)
		++gNaDevN;
	gNaForced = false;
	gHoardGo = false;
	if (!gNaHeader) {
		gNaHeader = true;
		AiLog("apex: nnair-schema v2 state=" + Market::NN_STATE + " air=" + NNA_AIR
			+ " opt=name,w,p opts=WAIT,GO");
	}
	string ln = "apex: nnair t=" + ai.teamId + " f=" + ai.frame + " why=" + why + " rule=" + NaName(rule)
		+ " ex=" + (explore ? 1 : 0) + " trust=" + Market::NnF(trust, 2) + " |";
	for (uint k = 0; k < st.length(); ++k)
		ln += ((k == 0) ? " " : ",") + Market::NnF(st[k], 2);
	ln += " |";
	for (uint k = 0; k < f.length(); ++k)
		ln += ((k == 0) ? " " : ",") + Market::NnF(f[k], 3);
	for (int o = 0; o < NA_N; ++o)
		ln += ((o == 0) ? " | " : " ; ") + NaName(o) + "," + Market::NnF(w[o], 4) + "," + Market::NnF(pr[o], 6);
	ln += " | chosen=" + chosen;
	AiLog(ln);
	if (have && best.army) {
		++gNaArmyBestN;
		if (chosen == NA_GO)
			++gNaArmyGoN;
	}
	if (kind == 0)
		gNaCellArmy = have && best.army && (chosen == NA_GO);
	EvNoteWing(kind, chosen, have, best.netM, n, have && (bestI >= ex0) && (bestI < ex1));
	NaBind(kind, chosen, best, have, why, r);
	Perf::Add("air.nnair", _t);
	return chosen;
}

// What the record says is what happens. Bombers: GO releases the wave at the
// cell; WAIT keeps them held. Gunships: GO points every gunship raid at the
// cell and pulls the ones idling in a home pool onto it; WAIT holds their raids
// on home ground, where they still meet whatever comes near.
void NaBind(int kind, int chosen, NaPrice@ best, bool have, const string why, float r)
{
	if (kind == 0) {
		if (chosen != NA_GO)
			return;
		++gNaGoN;
		++gNaGoB;
		gNaWaitFrom = ai.frame;
		if (have) {
			gStrikeHas = true;
			gStrikeAt = best.at;
			gStrikePrize = best.v;
			gNaCellAt = best.at;
			gNaCellOn = true;
			gStrikeAA = best.aaT;
		}
		Release("nnair " + why + " net=" + int(best.netM) + " killF=" + Market::NnF(best.killF, 2)
			+ " lossN=" + Market::NnF(best.lossN, 1));
		return;
	}
	gNaGunNow = chosen;
	if (chosen == NA_GO) {
		++gNaGoN;
		const bool moved = (gNaGunR <= 0.f) || (gNaGunGoal.distance2D(best.at) > r);
		gNaGunGoal = best.at;
		gNaGunR = r;
		if (moved) {
			++gNaGoG;
			GunRunStart(best.at);
			AiLog(Factory::T() + "apex: nnair-go gunships n=" + gNaU.length() + " at="
				+ int(best.at.x) + "," + int(best.at.z) + " v=" + int(best.v)
				+ " killF=" + Market::NnF(best.killF, 2) + " lossN=" + Market::NnF(best.lossN, 1)
				+ " net=" + int(best.netM));
		}
		const float homeR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R) * 2.f;
		NaWingLaunch(homeR);
		const bool gth = Military::AirGthOn();
		for (uint i = 0; i < gNaU.length(); ++i) {
			IUnitTask@ t = gNaT[i];
			if ((t is null) || t.IsDead())
				continue;
			if (gth && (t !is gNaTask) && t.IsJoinCommitted() && !NaAtWait(t, homeR))   // 110: or where it waited
				continue;
			// ONE WING, ONE TASK: a gunship goaled in its own raid flew alone and arrived alone (his 10-12:
			// "they do this with just 1 at a time"), while the GO was priced on all n arriving together.
			if (t is gNaTask) {
				t.SetRaidGoal(gNaGunGoal, gNaGunR);
				continue;
			}
			if (gNaClaim.find(int(gNaU[i].id)) >= 0)
				continue;
			t.RemoveUnit(gNaU[i]);
			gNaClaim.insertLast(int(gNaU[i].id));
			++gNaPullN;
		}
		if (gNaClaim.length() > 64)
			gNaClaim.removeRange(0, gNaClaim.length() - 64);
		Military::JwCommit(gNaTask, gNaClaim);
		return;
	}
	gNaGunGoal = Builder::gHomePos;
	gNaGunR = 0.f;
	NaHoldGunships();
}

// A gunship GO launches the gunships at home: a wing still out keeps its members and its goal and the
// gathered ones go as a new wing; a wing back home forms again (apex_gather).
void NaWingLaunch(float homeR)
{
	if (!Military::AirGthOn() || (gNaTask is null) || gNaTask.IsDead() || !gNaTask.IsJoinCommitted())
		return;
	if (NaAtWait(gNaTask, homeR))   // apex-patch (local) 110: or where it waited
		gNaTask.JoinReopen();
	else
		@gNaTask = null;
}

// THE SAME CELL, THE SAME MOMENT: a bomber strike takes the gunships with it.
void NaJoinStrike(const AIFloat3& in at, float r)
{
	float m, hp, dps, spd;
	AIFloat3 ctr;
	NaSnapGroup(1, m, hp, dps, spd, ctr);
	if (gNaU.length() == 0)
		return;
	NaPrice p;
	p.at = at;
	NaBind(1, NA_GO, p, true, "strike", r);
}

//------------------------------------------------------------------------------
// apex-patch (local) 110: GUNSHIPS WAIT BEHIND THE FRONT (user 2026-12-11: "a bunch of wasps in one of the bots bases,
// and they should be defending just behind the front, i.e. fighting the sol invictus and the titans encroaching on
// our allies"). Under WAIT the gunship raids are goaled at a big enemy ground unit near our base, an Apex ally's base
// or our army's front; with none, at the heavy-patrol point behind the front; with no front, home as before.
// ACCEPTED: an Apex ally's front is not published, only its home.
int gGgAt = -1;
AIFloat3 gGgPos;
float gGgR = 0.f;
string gGgWhy = "";
int gGgN = 0;
int gGgTarget = -1;   // review 110: the unit aimed at, kept while it stays in a zone (no flapping between two)

bool GgOn() { return ai.GetTunable("apex_gun_guard", TUNE_GUN_GUARD) > 0.f; }

void GgGoal(AIFloat3 &out ggPos, float &out ggR)
{
	const float ggClR = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	ggPos = Builder::gHomePos;
	ggR = ggClR * 2.f;
	if (!GgOn() || !Builder::gHomeSet)
		return;
	if ((gGgAt >= 0) && (ai.frame < gGgAt + 2 * SECOND)) {
		ggPos = gGgPos;
		ggR = gGgR;
		return;
	}
	gGgAt = ai.frame;
	AIFloat3 ggFront;
	const bool ggFrontOk = (Builder::ArmyFront(ggFront) >= 0.f) && OnMap(ggFront);
	array<AIFloat3> ggZone;
	ggZone.insertLast(Builder::gHomePos);
	if (ggFrontOk)
		ggZone.insertLast(ggFront);
	array<Id>@ ggMates = ai.GetTeamIds();
	for (uint ggM = 0; (ggMates !is null) && (ggM < ggMates.length()); ++ggM) {
		const int ggMate = int(ggMates[ggM]);
		if (ggMate == ai.teamId)
			continue;
		const float ggHx = ai.ReadTeamValue(ggMate, "homex", -1.f);
		const float ggHz = ai.ReadTeamValue(ggMate, "homez", -1.f);
		if ((ggHx >= 0.f) && (ggHz >= 0.f))
			ggZone.insertLast(AIFloat3(ggHx, 0.f, ggHz));
	}
	const float ggZoneR = ai.GetTunable("apex_gun_guard_r", TUNE_GUN_GUARD_R);
	const float ggBigM = ai.GetTunable("apex_gun_guard_m", TUNE_GUN_GUARD_M);
	const AIFloat3 ggRef = ggFrontOk ? ggFront : Builder::gHomePos;
	int ggDef = -1;
	int ggId = -1;
	bool ggKept = false;
	float ggBestD = 1.0e9f;
	AIFloat3 ggBestP = Builder::gHomePos;
	// review 110: no further forward than our front -- the zone around it is ours to hold, not past it into their AA
	const float ggFrontF = ggFrontOk ? Military::ForwardFraction(ggFront) : 1.f;
	const int ggN = aiEnemyMgr.GetEnemyUnitTotal();
	for (int ggE = 0; ggE < ggN; ++ggE) {
		const int ggD = aiEnemyMgr.GetEnemyUnitDefAt(ggE);
		if (!Catalog::ValidId(ggD) || Catalog::gFlyer[ggD] || !Catalog::gMobile[ggD] || Catalog::gSub[ggD])
			continue;
		if ((Catalog::gCostM[ggD] < ggBigM) && (Market::DefTier(ggD) < 3))
			continue;
		const int ggLos = aiEnemyMgr.GetEnemyUnitLosAt(ggE);
		if ((ggLos < 0) || ((ggLos & (4 | 8 | 32 | 64)) != 0) || ((ggLos & 3) == 0))
			continue;
		const AIFloat3 ggP = aiEnemyMgr.GetEnemyUnitPosAt(ggE);
		if (!OnMap(ggP))
			continue;
		bool ggIn = false;
		for (uint ggZ = 0; (ggZ < ggZone.length()) && !ggIn; ++ggZ)
			ggIn = (ggP.distance2D(ggZone[ggZ]) <= ggZoneR);
		if (!ggIn || (Military::ForwardFraction(ggP) > ggFrontF + 0.05f))
			continue;
		const int ggU = int(aiEnemyMgr.GetEnemyUnitIdAt(ggE));
		const float ggDist = ggP.distance2D(ggRef);
		if (ggKept || ((ggU != gGgTarget) && (ggDist >= ggBestD)))
			continue;
		ggKept = (ggU == gGgTarget);
		ggBestD = ggDist;
		ggDef = ggD;
		ggId = ggU;
		ggBestP = ggP;
	}
	gGgTarget = ggId;
	string ggWhy = "home";
	if (ggDef >= 0) {
		ggPos = ggBestP;
		ggR = ggClR;
		ggWhy = Catalog::Def(ggDef).GetName();
	} else {
		AIFloat3 ggPt;
		if (ggFrontOk && HeavyPatrolPoint(ggPt)) {
			ggPos = ggPt;
			ggWhy = "front";
		}
	}
	if ((ggWhy != gGgWhy) || (ggPos.distance2D(gGgPos) > 600.f)) {
		++gGgN;
		AiLog(Factory::T() + "apex: gun-guard t=" + ai.teamId + " at=" + int(ggPos.x) + "," + int(ggPos.z)
			+ " target=" + ggWhy + " cost=" + ((ggDef >= 0) ? int(Catalog::gCostM[ggDef]) : 0)
			+ " home=" + int(ggPos.distance2D(Builder::gHomePos)) + " n=" + gGgN);
	}
	gGgPos = ggPos;
	gGgR = ggR;
	gGgWhy = ggWhy;
}

// At home, or (110) every member within r of where it waited.
bool NaAtWait(IUnitTask@ t, float r)
{
	if (Military::JwHome(t, r))
		return true;
	if (!GgOn() || (gGgAt < 0) || (ai.frame - gGgAt > 5 * SECOND) || (t is null) || t.IsDead())   // review 110: stale
		return false;
	array<CCircuitUnit@>@ on = t.GetUnits();
	if ((on is null) || (on.length() == 0))
		return false;
	const float awR = (gGgR > r) ? gGgR : r;
	for (uint i = 0; i < on.length(); ++i) {
		if ((on[i] !is null) && (on[i].GetPos(ai.frame).distance2D(gGgPos) > awR))
			return false;
	}
	return true;
}

// Gunship raids under WAIT hunt only around home -- (110) around where they wait.
void NaHoldGunships()
{
	AIFloat3 ggAt;
	float ggR;
	GgGoal(ggAt, ggR);
	for (uint i = 0; i < Military::gSquads.length(); ++i) {
		IUnitTask@ t = Military::gSquads[i];
		if ((t is null) || t.IsDead() || (t.GetFightType() != int(Task::FightType::RAID)))
			continue;
		if (NaAirTask(t))
			t.SetRaidGoal(ggAt, ggR);
	}
}

// A raid task flown by aircraft: the ground raid decision does not own it.
bool NaAirTask(IUnitTask@ t)
{
	if ((t is null) || t.IsDead())
		return false;
	array<CCircuitUnit@>@ on = t.GetUnits();
	if ((on is null) || (on.length() == 0))
		return false;
	for (uint i = 0; i < on.length(); ++i) {
		if ((on[i] !is null) && (on[i].circuitDef !is null) && on[i].circuitDef.IsAbleToFly())
			return true;
	}
	return false;
}

bool NaClaimed(CCircuitUnit@ unit)
{
	if ((unit is null) || (gNaClaim.length() == 0))
		return false;
	const int at = gNaClaim.find(int(unit.id));
	if (at < 0)
		return false;
	gNaClaim.removeAt(at);
	return true;
}

// Called from Military::MakeTaskInner for a claimed gunship.
IUnitTask@ NaTask(CCircuitUnit@ unit)
{
	if ((gNaTask is null) || gNaTask.IsDead()) {
		@gNaTask = aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::RAID));
		Military::JwCommit(gNaTask, gNaClaim, int(unit.id));
	}
	if ((gNaTask !is null) && (gNaGunNow == NA_GO) && (gNaGunR > 0.f))
		gNaTask.SetRaidGoal(gNaGunGoal, gNaGunR);
	return gNaTask;
}

// The old release rules (massed, worth, deadline, home wave) still say when the
// wing thinks it is ready; they are an input to the decision now, not a release.
void NaLegacy(const string why)
{
	if (Military::StockQuietAir("air"))
		return;
	gNaLegacyFrame = ai.frame;
	gNaLegacyWhy = why;
	if (ai.frame >= gNaLegacyNext) {
		gNaLegacyNext = ai.frame + 10 * SECOND;
		NaDecide(0, "legacy:" + why);
	}
}

// apex-patch (local): THE WING WE CAN FIELD. How many of d we can hold within apex_air_finish_s: what we own, plus
// what our air plants that list d build in that time at their own build power (nano towers not counted). At least
// one more than we own while any plant of ours makes d. -1 (no cap) when none does: a type we cannot build yet
// keeps its stock need, so the plant that makes it is still priced on it.
int WingReach(int d)
{
	if (!Catalog::ValidId(d) || (Catalog::gBuildTime[d] <= 0.f))
		return 0;
	const int wrOwn = Have(Catalog::Def(d));
	float wrRate = 0.f;
	for (int wrJ = 0; wrJ < 2; ++wrJ) {
		CCircuitDef@ wrPl = (wrJ == 0) ? gPlant1 : gPlant2;
		if ((wrPl is null) || (Have(wrPl) <= 0))
			continue;
		const array<int>@ wrBl = Catalog::BuildsOf(int(wrPl.id));
		if ((wrBl is null) || (wrBl.find(d) < 0))
			continue;
		wrRate += float(Have(wrPl)) * Catalog::gBuildPower[int(wrPl.id)] / Catalog::gBuildTime[d];
	}
	if (wrRate <= 0.f)
		return -1;
	const int wrMore = int(wrRate * ai.GetTunable("apex_air_finish_s", TUNE_AIR_FINISH_S));
	return wrOwn + ((wrMore > 1) ? wrMore : 1);
}
int gWrLogAt = 0;   // apex-patch (local)

// apex-patch (local): T1 BOMBERS THAT NO LONGER PAY. Set by NaDemandStep when it knew of target cells and found no
// T1-bomber wing that comes out ahead at any of them; cleared the moment one does. Held apex_t2air_block_s, it owes
// the side its T2 air plant (IntelPlantToBuild) and the air constructor that places it (T2AirConOrder).
int gT1BlockFrom = -1;
int gT2OwedLogAt = 0;
bool T1StrikeBlocked()
{
	if ((ai.GetTunable("apex_t2air_unblock", TUNE_T2AIR_UNBLOCK) <= 0.f) || (gT1BlockFrom < 0))
		return false;
	return float(ai.frame - gT1BlockFrom) >= ai.GetTunable("apex_t2air_block_s", TUNE_T2AIR_BLOCK_S) * float(SECOND);
}

// apex-patch (local): the air constructor the T2 air plant needs (no ground constructor can build that plant), once,
// from a plant that makes it, while T2 air is owed and none is held or queued. Null otherwise.
CCircuitDef@ T2AirConOrder(const array<int>@ prods)
{
	if ((prods is null) || (gCon1 is null) || (gPlant2 is null) || !T1StrikeBlocked())
		return null;
	const int conD = int(gCon1.id);
	if ((Have(gPlant2) > 0) || HaveAirCon() || !Catalog::gAvailable[conD] || (prods.find(conD) < 0)
		|| (Brain::PendAnyOf(conD) > 0))
		return null;
	return gCon1;
}

// What the wing needs for the best cell, per bomber type: the smallest wing
// that finishes the cell and still comes out ahead, and what that run nets.
// Production prices bombers on it (StrikeGainFor).
void NaDemandStep()
{
	if (gNaNeedDef.length() != 2) {
		gNaNeedDef.resize(2);
		gNaNeedN.resize(2);
		gNaNeedV.resize(2);
	}
	const AIFloat3 foe = NaFoe();
	if (!OnMap(foe))
		return;
	const double _tS = Perf::T0();
	NaSnapEnemy(foe);
	Perf::Add("air.nd.snap", _tS);
	const double _tC = Perf::T0();
	const float r = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	array<NaCand@> cs;
	gNaKeyD = 0.f;
	NaCands(r, cs);
	Perf::Add("air.nd.cands", _tC);
	const double _tP = Perf::T0();
	const AIFloat3 from = Builder::gHomePos;
	array<float> pAA(cs.length());
	for (uint i = 0; i < cs.length(); ++i)
		pAA[i] = NaPathAA(from, cs[i].at);
	gNaPAA = pAA;
	gNaPAAAt = ai.frame;
	gNaPAAFrom = from;
	Perf::Add("air.nd.pathaa", _tP);
	gNdCandsN += int(cs.length());
	const double _tE = Perf::T0();
	const bool reachOn = ai.GetTunable("apex_air_reach", TUNE_AIR_REACH) > 0.f;   // apex-patch (local)
	string wrLine = "";   // apex-patch (local)
	bool t1Paid = false;   // apex-patch (local): some T1-bomber wing pays at some cell, before the reach cap
	for (int k = 0; k < 2; ++k) {
		CCircuitDef@ cd = StrikeDef(k);
		gNaNeedDef[k] = (cd is null) ? -1 : int(cd.id);
		gNaNeedN[k] = 0;
		gNaNeedV[k] = 0.f;
		if (cd is null)
			continue;
		const int d = int(cd.id);
		const float spd = Catalog::gSpeed[d];
		if ((spd <= 0.f) || (Catalog::gDps[d] <= 0.f))
			continue;
		const float obs = ObsSurv(d);
		gNaObsDmg = ObsDmg(d);
		gNaObsLost = ObsLost(d);
		// apex-patch (local): only a wing we can field within apex_air_finish_s sets the need (-1: no cap).
		// ACCEPTED: nano towers assisting the plant are not counted, so the cap can read low.
		const int reachK = reachOn ? WingReach(d) : -1;
		if (reachOn)
			wrLine += " " + cd.GetName() + "=" + Have(cd) + "/" + reachK;
		for (uint i = 0; i < cs.length(); ++i) {
			// no wing nets more than the cell holds
			if (cs[i].v <= gNaNeedV[k])
				continue;
			const float flyS = from.distance2D(cs[i].at) / spd;
			const float fAA = NaFighterAA(cs[i].at, flyS);
			for (int nn = 1; nn <= 64; nn *= 2) {
				// doubling, then halving down to the smallest wing that pays
				const float net = NaEval(cs[i], pAA[i], fAA, nn, Catalog::gHealth[d], Catalog::gSurfDps[d],
						Catalog::gCostM[d], spd, flyS, true, obs, null);
				if (net <= 0.f)
					continue;
				int lo = (nn > 1) ? nn / 2 + 1 : 1;
				int need = nn;
				float v = net;
				int hi = nn - 1;
				while (lo <= hi) {
					const int m = (lo + hi) / 2;
					const float nm = NaEval(cs[i], pAA[i], fAA, m, Catalog::gHealth[d], Catalog::gSurfDps[d],
							Catalog::gCostM[d], spd, flyS, true, obs, null);
					if (nm > 0.f) {
						need = m;
						v = nm;
						hi = m - 1;
					} else {
						lo = m + 1;
					}
				}
				if (k == 1)   // apex-patch (local): gBomber1 in v0.5.28's numbering
					t1Paid = true;
				if ((reachK >= 0) && (need > reachK))   // apex-patch (local): a wing we cannot field in time
					break;
				if (v > gNaNeedV[k]) {
					gNaNeedV[k] = v;
					gNaNeedN[k] = need;
				}
				break;
			}
		}
	}
	Perf::Add("air.nd.eval", _tE);
	if (ai.frame >= gNdLogAt) {
		gNdLogAt = ai.frame + 60 * SECOND;
		AiLog("apex: nademand-size t=" + ai.teamId + " cands=" + cs.length() + " candsSum=" + gNdCandsN);
	}
	if (reachOn && (wrLine != "") && (ai.frame >= gWrLogAt)) {   // apex-patch (local)
		gWrLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: wing-reach t=" + ai.teamId + wrLine);
	}
	// apex-patch (local): the T1 bomber (k = 1, gBomber1) with cells known and no paying wing (see T1StrikeBlocked)
	// -- judged before the reach cap (t1Paid), so a wing we cannot field yet does not read as T1 bombers failing
	if ((gBomber1 !is null) && (cs.length() > 0) && (gNaNeedDef[1] == int(gBomber1.id))) {
		if (t1Paid)
			gT1BlockFrom = -1;
		else if (gT1BlockFrom < 0)
			gT1BlockFrom = ai.frame;
	}
}
int gNdCandsN = 0;
int gNdLogAt = 0;
// The route AA of NaDemandStep's candidates, reused by EvDemandStep on the same frame (the same cached NaCands list
// and the same home): it was computed twice back to back.
array<float> gNaPAA;
int gNaPAAAt = -1;
AIFloat3 gNaPAAFrom;

// The best cell's net run, offered while the wing is short of the planes it
// takes -- and, in the army's own currency, the army gap at the rate this run
// returns metal for metal: a line unit trades about its cost, a Phoenix that
// kills an undefended fusion returns several times its own.
// BIG ENOUGH TO FINISH IT (apex_air_finish; his 10-22: "our air attacks stay small when they need to get bigger";
// "massive attacks work better than lots of small attacks"). The cadence launch went at DeadlineBombBar, which falls
// to AIR_BOMBERS the longer it is past due, so late wings flew at a dozen whatever the cell needed. It now also waits
// for the smallest wing that finishes the best known cell (gNaNeedN, the same need NaTargetGain prices bombers
// toward); with no need known the old bar stands alone.
float NaFinishBar()
{
	if (ai.GetTunable("apex_air_finish", TUNE_AIR_FINISH) <= 0.f)
		return 0.f;
	// in BomberMass's units: the need is a count of one bomber type, weighed as BomberMass weighs it. The wing to
	// wait for is the best-paying type's, not the largest: the max made a strike that 3 Thunders finish for 6,330
	// wait on 58 Phoenixes netting 106 (his 10-23: "you don't need to wait for as big an air wing when enemy has
	// little or no AA").
	float need = 0.f;
	float bestV = 0.f;
	for (uint k = 0; k < gNaNeedN.length(); ++k) {
		if ((gNaNeedV.length() <= k) || (gNaNeedDef.length() <= k) || (gNaNeedV[k] <= 0.f) || (gNaNeedN[k] <= 0)
			|| !Catalog::ValidId(gNaNeedDef[k]))
			continue;
		if (gNaNeedV[k] > bestV) {
			bestV = gNaNeedV[k];
			need = float(gNaNeedN[k]) * BomberUnits(Catalog::Def(gNaNeedDef[k]));
		}
	}
	return need;
}

float NaTargetGain(int d, float fillSec, float armyGap)
{
	int held = HeldBombers();
	const int pool = int(TeamWingHeld());
	if (pool > held)
		held = pool;
	for (uint k = 0; k < gNaNeedDef.length(); ++k) {
		if ((gNaNeedDef[k] != d) || (gNaNeedN[k] <= 0) || (gNaNeedV[k] <= 0.f))
			continue;
		if (held >= gNaNeedN[k])
			return 0.f;
		const float fs = (fillSec > 1.f) ? fillSec : 180.f;
		float needV = gNaNeedV[k];
		// needV is net of the planes lost; the measured return is gross, so the plane's cost comes off it.
		const float oneWay = OneWayBlend(d, needV / float(gNaNeedN[k]) + Catalog::gCostM[d], 1);
		if (oneWay >= 0.f) {
			needV = (oneWay - Catalog::gCostM[d]) * float(gNaNeedN[k]);
			if (needV <= 0.f)
				return 0.f;
		}
		const float own = needV / fs;
		const float spend = float(gNaNeedN[k]) * Catalog::gCostM[d];
		const float viaGap = ((armyGap > 0.f) && (spend > 0.f)) ? armyGap / fs * needV / spend : 0.f;
		return (viaGap > own) ? viaGap : own;
	}
	return 0.f;
}

// PAIN POINTS (his 10-23: "Ideally we just remember what our 'pain points' are"): a cell our gunship wing reached
// and could take nothing at. Its value fades to nothing and regrows over the ghost horizon, so the wing does not
// go straight back -- the in-out he watched.
array<AIFloat3> gPainP;
array<int> gPainAt;
int gNaRefusedN = 0;

bool GunRefuseOn()
{
	return ai.GetTunable("apex_gun_refuse", TUNE_GUN_REFUSE) > 0.f;
}

float NaPainFade(const AIFloat3& in at, float r)
{
	if (!GunRefuseOn())
		return 1.f;
	const float horizon = ai.GetTunable("apex_ghost_stale_min", TUNE_GHOST_STALE_MIN) * float(MINUTE);
	float f = 1.f;
	for (uint i = 0; i < gPainP.length(); ++i) {
		if (gPainP[i].distance2D(at) > r)
			continue;
		const float g = (horizon > 1.f) ? float(ai.frame - gPainAt[i]) / horizon : 1.f;
		if (g < f)
			f = (g < 0.f) ? 0.f : g;
	}
	return f;
}

// The wing's goal was refused (C++ CRaidTask): recall it and remember the cell.
void NaCheckRefused()
{
	if (!GunRefuseOn() || (gNaGunNow != NA_GO) || (gNaTask is null) || gNaTask.IsDead() || !gNaTask.IsRaidRefused())
		return;
	gPainP.insertLast(gNaGunGoal);
	gPainAt.insertLast(ai.frame);
	if (gPainP.length() > 16) {
		gPainP.removeAt(0);
		gPainAt.removeAt(0);
	}
	++gNaRefusedN;
	AiLog(Factory::T() + "apex: nnair-refused gunships at=" + int(gNaGunGoal.x) + "," + int(gNaGunGoal.z)
		+ " pains=" + gPainP.length());
	gNaGunNow = NA_WAIT;
	gNaGunGoal = Builder::gHomePos;
	gNaGunR = 0.f;
	NaHoldGunships();
}

// A GUNSHIP RUN, SCORED (his 10-23: targeted training for the air net -- "throwing ourselves against the wall stopped
// working at one point"). Bomber runs carry `air run scored`; a gunship GO had no outcome at all, so the net never saw
// a wing die in AA. From the GO that moves the wing: its planes, the metal of theirs that dies in the cell, and the
// planes still with us after apex_air_settle_s.
array<int> gGunRunIds;
AIFloat3 gGunRunAt;
float gGunRunKilled = 0.f;
float gGunRunSentM = 0.f;
int gGunRunSettleAt = -1;

void GunRunStart(const AIFloat3& in at)
{
	if (gGunRunSettleAt >= 0)
		GunRunSettle();
	gGunRunIds.resize(0);
	gGunRunSentM = 0.f;
	for (uint i = 0; i < gNaU.length(); ++i) {
		if ((gNaU[i] is null) || (gNaU[i].circuitDef is null))
			continue;
		gGunRunIds.insertLast(int(gNaU[i].id));
		gGunRunSentM += gNaU[i].circuitDef.costM;
	}
	gGunRunAt = at;
	gGunRunKilled = 0.f;
	gGunRunSettleAt = ai.frame + int(ai.GetTunable("apex_air_settle_s", TUNE_AIR_SETTLE_S)) * SECOND;
}

void GunRunNoteDeath(CCircuitDef@ edef, const AIFloat3& in pos)
{
	if ((gGunRunSettleAt < 0) || (edef is null) || edef.IsMobile() || !OnMap(pos))
		return;
	if (pos.distance2D(gGunRunAt) <= ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R))
		gGunRunKilled += edef.costM;
}

void GunRunSettle()
{
	const int sent = int(gGunRunIds.length());
	gGunRunSettleAt = -1;
	if (sent <= 0)
		return;
	int home = 0;
	float homeM = 0.f;
	for (uint i = 0; i < Military::gSquads.length(); ++i) {
		IUnitTask@ t = Military::gSquads[i];
		if ((t is null) || t.IsDead())
			continue;
		array<CCircuitUnit@>@ on = t.GetUnits();
		if (on is null)
			continue;
		for (uint j = 0; j < on.length(); ++j) {
			if ((on[j] !is null) && (on[j].circuitDef !is null) && (gGunRunIds.find(int(on[j].id)) >= 0)) {
				++home;
				homeM += on[j].circuitDef.costM;
			}
		}
	}
	AiLog(Factory::T() + "apex: gun run scored sent=" + sent + " home=" + home
		+ " at=" + int(gGunRunAt.x) + "," + int(gGunRunAt.z)
		+ " killedM=" + int(gGunRunKilled) + " lostM=" + int(gGunRunSentM - homeM));
}

// The gunship raid is at its cell and nothing of theirs is left there.
bool NaArrived()
{
	if ((gNaGunNow != NA_GO) || (gNaGunR <= 0.f) || (gNaTask is null) || gNaTask.IsDead())
		return false;
	array<CCircuitUnit@>@ on = gNaTask.GetUnits();
	if (on is null)
		return false;
	for (uint i = 0; i < on.length(); ++i) {
		if ((on[i] !is null) && (on[i].GetPos(ai.frame).distance2D(gNaGunGoal) <= gNaGunR))
			return aiEnemyMgr.GetEnemyStructCostAt(gNaGunGoal, gNaGunR) <= 1.f;
	}
	return false;
}

void NaUpdate()
{
	if (!Builder::gHomeSet || !ApexActive())
		return;
	NaCheckRefused();
	if ((gGunRunSettleAt >= 0) && (ai.frame >= gGunRunSettleAt))
		GunRunSettle();
	if ((gNaGunNow == NA_WAIT) && !TairOn())
		NaHoldGunships();
	// AIR AND LAND TOGETHER (his 10-11): a team-army operation entering GO asks the
	// strike decision now, with the operation's target among the cells, not on its clock
	const int goOp = Market::TeamGoOp();
	if ((goOp > 0) && (goOp != gNaTeamGoSeen)) {
		gNaTeamGoSeen = goOp;
		NaDecide(0, "teamgo");
		NaDecide(1, "teamgo");
	}
	if (gNaNextAt < 0)
		gNaNextAt = ai.frame + (ai.teamId % 15) * SECOND;
	if ((ai.frame >= gNaArriveAt) && NaArrived()) {
		gNaArriveAt = ai.frame + 3 * SECOND;
		NaDecide(1, "arrive");
	} else if (ai.frame >= gNaNextAt) {
		// one piece per tick, a 15 s cycle: demand, gunships, bombers
		gNaNextAt = ai.frame + 5 * SECOND;
		gNaPhase = (gNaPhase + 1) % 3;
		if (gNaPhase == 0) {
			double _t = Perf::T0();
			NaDemandStep();
			Perf::Add("air.nademand", _t);
			const double _t2 = Perf::T0();
			EvDemandStep(ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S));
			Perf::Add("air.evdemand", _t2);
			Perf::Add("air.nnair.demand", _t);
		} else if (gNaPhase == 1) {
			NaDecide(1, "clock");
		} else {
			NaDecide(0, "clock");
		}
	}
	if (ai.frame >= gNaLogAt) {
		gNaLogAt = ai.frame + 60 * SECOND;
		int gn = 0, home = 0, away = 0;
		for (uint i = 0; i < Military::gSquads.length(); ++i) {
			IUnitTask@ t = Military::gSquads[i];
			if ((t is null) || t.IsDead())
				continue;
			array<CCircuitUnit@>@ on = t.GetUnits();
			if (on is null)
				continue;
			for (uint j = 0; j < on.length(); ++j) {
				if ((on[j] is null) || (on[j].circuitDef is null) || !IsGunshipDef(int(on[j].circuitDef.id)))
					continue;
				++gn;
				if (on[j].GetPos(ai.frame).distance2D(Builder::gHomePos)
						<= ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R) * 2.f)
					++home;
				else
					++away;
			}
		}
		string need = "";
		for (uint k = 0; k < gNaNeedDef.length(); ++k) {
			if (gNaNeedDef[k] > 0)
				need += " " + Catalog::Def(gNaNeedDef[k]).GetName() + ":" + gNaNeedN[k] + "/" + int(gNaNeedV[k]);
		}
		AiLog(Factory::T() + "apex: nnair-stat t=" + ai.teamId + " dec=" + gNaDecN + " go=" + gNaGoN
			+ " dev=" + gNaDevN + " goB=" + gNaGoB + " late=" + gNaLateN + " ruleHeld=" + gNaRuleHeldN + " deep=" + gNaDeepN + " goG=" + gNaGoG + " pulled=" + gNaPullN
			+ " gun=" + gn + " home=" + home + " out=" + away + " gunNow=" + gNaGunNow + " refused=" + gNaRefusedN
			+ " held=" + HeldBombers() + " need" + need + " flat=" + Market::NnF(gNaFlat, 2)
			+ " armyM=" + int(gNaArmySeenM) + " armyBest=" + gNaArmyBestN + " armyGo=" + gNaArmyGoN);
	}
}

}  // namespace Air
