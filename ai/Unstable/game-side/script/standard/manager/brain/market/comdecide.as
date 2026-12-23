namespace Market {
//------------------------------------------------------------------------------
// THE COMMANDER'S SITUATION AND HIS ANSWER TO IT (his 2026-10-05: "We can't
// die, that's paramount. D-gun aggressively and make turrets to defend. Use
// the neural net to assess the situation and respond to it correctly").
//
// The threat is what can reach him before he can reach safety: every enemy
// ground group whose arrival (distance past its gun range over its fastest
// member) falls inside his walk to safety or the time one light tower takes
// him -- any tier, massed T1 included. The fight is read off the catalog's
// own dps and health, not UnitStrength (the commander's threat mod, and dps*hp
// summed linearly, rank him below a handful of T1).
// One body against many keeps full fire until it dies, so they fall one after
// another while their fire falls linearly to zero: he takes half their dps
// times the time he (with the guns and army beside him) needs to kill them,
// his share by health. His D-gun removes the kills its energy buys in that
// time, at the odds a sideways-moving unit leaves the beam.
//
// Against T1 he fights any fight that ends above his engine retreat line (the
// health at which the damage retreat pulls him out of it anyway), hurt or not
// (docs/doctrine.md); against T2, which outranges and outruns him, only one that
// leaves him COM_RETREAT_HEALTH of what he brings. A tower when it stands
// before they arrive and turns the fight; otherwise he leaves now.
// Recorded as `apex: nncom` for a commander net; the rule's pick carries ~all
// the weight and NO discovery game ever flattens it.
//------------------------------------------------------------------------------

const int COM_WORK = 0;
const int COM_FIGHT = 1;
const int COM_TURRET = 2;
const int COM_RETREAT = 3;
const int COM_N = 4;
const float COM_EPS = 0.01f;
const string NNC_COM = "hp,dgReady,dgShots,dgKills,foeHp,foeDps,foeTier,foeN,foeM,nearD,approach,"
	+ "arriveS,gunDps,armyDps,supHp,myDps,fightS,hpAfter,towerS,towersK,hpTower,safeD,safeS,homeD,"
	+ "horizonS,job,fwd,t2caution,hurtUnseen";

string ComOptName(int o)
{
	if (o == COM_WORK) return "WORK";
	if (o == COM_FIGHT) return "FIGHT";
	if (o == COM_TURRET) return "TURRET";
	if (o == COM_RETREAT) return "RETREAT";
	return "-";
}

// Our standing ground guns, rebuilt at most once a second.
array<AIFloat3> gCdTwPos;
array<float> gCdTwDps;
array<float> gCdTwHp;
array<float> gCdTwRng;
int gCdTwAt = -999999;
void ComTowersFill()
{
	if (ai.frame - gCdTwAt < SECOND)
		return;
	gCdTwAt = ai.frame;
	gCdTwPos.resize(0);
	gCdTwDps.resize(0);
	gCdTwHp.resize(0);
	gCdTwRng.resize(0);
	for (uint t = 0; t < gProtPos[PROT_DEF].length(); ++t) {
		const int d = (t < gProtDefId[PROT_DEF].length()) ? gProtDefId[PROT_DEF][t] : -1;
		if (!Catalog::ValidId(d) || (Catalog::gLandRange[d] <= 0.f) || (Catalog::gSurfT[d] <= 0.f))
			continue;
		gCdTwPos.insertLast(gProtPos[PROT_DEF][t]);
		gCdTwDps.insertLast(Catalog::gSurfDps[d]);
		gCdTwHp.insertLast(Catalog::gHealth[d]);
		gCdTwRng.insertLast(Catalog::gLandRange[d]);
	}
}

// Our guns whose range covers `p`.
void ComGunAt(const AIFloat3& in p, float& out dps, float& out hp)
{
	ComTowersFill();
	dps = 0.f;
	hp = 0.f;
	for (uint i = 0; i < gCdTwPos.length(); ++i) {
		if (gCdTwPos[i].distance2D(p) <= gCdTwRng[i]) {
			dps += gCdTwDps[i];
			hp += gCdTwHp[i];
		}
	}
}

// Our mobile ground army within r of p.
void ComArmyAt(const AIFloat3& in p, float r, float& out dps, float& out hp)
{
	dps = 0.f;
	hp = 0.f;
	for (uint i = 0; i < Military::gCombatId.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(Military::gCombatId[i]));
		if ((u is null) || (u.circuitDef is null) || u.circuitDef.IsAbleToFly())
			continue;
		if (u.GetPos(ai.frame).distance2D(p) > r)
			continue;
		const int d = int(u.circuitDef.id);
		dps += Catalog::gSurfDps[d];
		hp += Catalog::gHealth[d] * u.GetHealthPercent();
	}
}

// THE D-GUN IN THE FIGHT: the shots its energy and reload allow in `tFight`,
// each landing with the chance the beam's width leaves a unit moving sideways
// at their speed through the flight (the engine leads the target; a turning
// raider still slips). Kills, at most the n that come inside its range.
float ComDGunKills(CCircuitUnit@ u, float tFight, float foeSpd, float foeR, int n)
{
	const float cost = u.DGunCostE();
	if ((cost <= 0.f) || (n <= 0) || (tFight <= 0.f))
		return 0.f;
	const float eNet = Eco::EInc() - Eco::EPull();
	float shots = floor(Eco::ECur() / cost);
	if (eNet > 0.f)
		shots += floor(eNet * tFight / cost);
	const float rl = u.DGunReload();
	if (rl > 0.f) {
		const float byReload = floor(tFight / rl) + 1.f;
		shots = (byReload < shots) ? byReload : shots;
	}
	const float pSpd = u.DGunSpeed();
	const float rng = u.DGunRange();
	float hit = 1.f;
	if ((pSpd > 0.f) && (foeSpd > 0.f)) {
		// half range on average, the sideways share of a random heading 2/pi
		const float slip = foeSpd * 0.6366f * (0.5f * rng / pSpd);
		const float reach = u.DGunAoe() + foeR;
		if (slip > reach)
			hit = reach / slip;
	}
	const float k = shots * hit;
	return (k > float(n)) ? float(n) : k;
}

// His health share after the fight (0 if he cannot kill them), and the
// seconds it takes.
float ComFightHpAfter(float hp, float hpMax, float myDps, float supDps, float supHp,
		float foeDps, float foeHp, float kills, int n, float& out secs)
{
	secs = 0.f;
	if ((n <= 0) || (foeHp <= 0.f))
		return hp;
	const float keep = 1.f - kills / float(n);
	const float fHp = foeHp * keep;
	const float fDps = foeDps * keep;
	const float ours = myDps + supDps;
	if (ours <= 0.f)
		return 0.f;
	secs = fHp / ours;
	const float mine = hpMax * hp;
	const float share = (mine + supHp > 0.f) ? mine / (mine + supHp) : 1.f;
	const float after = hp - 0.5f * fDps * secs * share / ((hpMax > 1.f) ? hpMax : 1.f);
	return (after > 0.f) ? after : 0.f;
}

bool ComWins(float hp, float after)
{
	return after >= COM_RETREAT_HEALTH * hp;
}

// The health a fight must leave him for him to take it, by the tier he faces.
float ComBar(CCircuitUnit@ u, float hp, int tier)
{
	// FIGHT IF HE WINS, WITH A BUFFER (his 10-14: he fled 5 T1 units an estimate said he beat with 45%
	// left; "a misjudgement is game over"). Over 2,708 search episodes the estimate ran 27 health points
	// low at the median and at worst 18 high, so T1 fights clear 0.2 of his health.
	if ((tier <= 1) && (ai.GetTunable("apex_com_bold", TUNE_COM_BOLD) > 0.f))
		return COM_BOLD_BUFFER;
	return (tier <= 1) ? ComRetreatLine(u) : COM_RETREAT_HEALTH * hp;
}
const float COM_BOLD_BUFFER = 0.2f;

// The assessment, cached per frame.
int gCsAt = -1;
bool gCsThreat = false;
bool gCsWin = false;
bool gCsDgReady = false;
bool gCsT2 = false;
bool gCsFarRet = false;   // 99z: this RETREAT is the leash rule's (far from home at T2)
int gCsTier = 0;
int gCsN = 0;
int gCsJob = -1;
int gCsRule = COM_WORK;
int gCsTowersK = 0;
float gCsHp = 1.f;
// What a unit's land weapons do a second to HIS armour class (C++ GetDpsVs). The averaged surface rate overstated it
// wherever a game makes commanders tough: 11-28 Battle Blitz, most weapons do a tenth to a half to a commander, and
// he read 21 units as 4,850 dps and hid while his base died.
int gComArmor = -1;
float ComFoeDps(int d)
{
	if ((gComArmor < 0) || (Catalog::gSurfDps[d] <= 0.f))
		return Catalog::gSurfDps[d];
	CCircuitDef@ cd = Catalog::Def(d);
	return (cd is null) ? Catalog::gSurfDps[d] : cd.GetDpsVs(gComArmor);
}
// The engine pulls him into retreat below his def's health line and holds him until he is above it. While he works
// with nothing reaching him, or fights a fight he was judged to win, that line is 0 (11-28: at 0.75 of his health
// with a 0.85 line he stood in retreat with no threat for the rest of the game, his base gone, building nothing).
CCircuitDef@ gComLineDef = null;
float gComLineWas = 0.f;
float gComLineHp = 1.f;   // his health at the last tick; a fall is damage from something the threat read does not count
int gComLineHurtAt = -100000;
void ComWorkLine(CCircuitUnit@ u, bool on)
{
	if (on) {
		if ((gComLineDef !is null) || (gShipDef !is null))
			return;
		@gComLineDef = ai.GetCircuitDef(u.circuitDef.id);
		if (gComLineDef is null)
			return;
		gComLineWas = gComLineDef.GetRetreat();
		gComLineDef.SetRetreat(0.f);
	} else if (gComLineDef !is null) {
		gComLineDef.SetRetreat(gComLineWas);
		@gComLineDef = null;
	}
}
float ComRetreatLine(CCircuitUnit@ u)
{
	if (gComLineDef !is null)
		return gComLineWas;
	return (gShipDef !is null) ? gShipRetWas : u.circuitDef.GetRetreat();
}
float gCsMyDps = 0.f;
float gCsFoeHp = 0.f;
float gCsFoeM = 0.f;
float gCsFoeDps = 0.f;
float gCsFoeSpd = 0.f;
float gCsNearD = -1.f;
float gCsApp = 0.f;
float gCsArrive = -1.f;
int gCsOutrun = 0;   // groups he walks away from before they could catch him
float gComRetFoeD = 0.f;   // the nearest threat when last seen
int gComRetCancelN = 0;   // retreats called off: what sent him died, left or fell behind
float gCsGunDps = 0.f;
float gCsArmyDps = 0.f;
float gCsSupHp = 0.f;
float gCsFightS = 0.f;
float gCsHpAfter = 1.f;
float gCsBar = 1.f;
float gCsHpTower = 0.f;
float gCsShots = 0.f;
float gCsKills = 0.f;
float gCsTowerS = 0.f;
float gCsSafeD = 0.f;
float gCsSafeS = 0.f;
float gCsHomeD = -1.f;
float gCsHorizon = 0.f;
float gCsFwd = 0.f;
float gCsHpPrev = 1.f;
int gCsHpPrevAt = -1;
bool gCsHurtUnseen = false;
AIFloat3 gCsSafe;
AIFloat3 gCsFoeAt;
AIFloat3 gCsHere;

int gComStepN = 0;
// Where he withdraws to: the back of our base (the farm, else home), or a
// nearer stand of our guns, not toward the threat, where he would win.
AIFloat3 ComSafePoint(const AIFloat3& in here, const AIFloat3& in foe, bool haveFoe,
		CCircuitUnit@ u, float foeDps, float foeHp, int n, float& out walk)
{
	ComTowersFill();
	AIFloat3 best = RetirePos();
	if (!OnMap(best))
		best = here;
	float bestD = here.distance2D(best);
	const float hereFoe = haveFoe ? here.distance2D(foe) : 0.f;
	// STEP BACK, DON'T GO HOME (his 10-14: he walked 2,800 home from a claim and all the way out
	// again, "a very huge waste of a good resource"): the nearest ground straight away from the threat
	// where it no longer reaches him, sampled at the threat map's resolution.
	if (haveFoe && (ai.GetTunable("apex_com_step", TUNE_COM_STEP) > 0.f) && (hereFoe > 1.f)) {
		const AIFloat3 away = (here - foe) / hereFoe;
		for (float d = 128.f; d < bestD; d += 128.f) {
			AIFloat3 p = here + away * d;
			if (!OnMap(p))
				break;
			if ((ai.GetUnitThreatAt(u, p) <= 0.f) && ComWalks(u, here, p)) {
				best = p;
				bestD = d;
				++gComStepN;
				break;
			}
		}
	}
	const int cd = int(u.circuitDef.id);
	const float hp = u.GetHealthPercent();
	for (uint i = 0; i < gCdTwPos.length(); ++i) {
		const AIFloat3 c = gCdTwPos[i];
		const float d = here.distance2D(c);
		if ((d >= bestD) || (haveFoe && (c.distance2D(foe) < hereFoe) && (d > gCdTwRng[i])))
			continue;
		float gd = 0.f, gh = 0.f, s = 0.f;
		ComGunAt(c, gd, gh);
		if (ComWins(hp, ComFightHpAfter(hp, Catalog::gHealth[cd], Catalog::gSurfDps[cd], gd, gh,
				foeDps, foeHp, 0.f, n, s)))
		{
			best = c;
			bestD = d;
		}
	}
	walk = bestD;
	return best;
}

AIFloat3 gComJobPos;
int gComJobAt = -999999;
int ComJobKind(CCircuitUnit@ u)
{
	IUnitTask@ t = u.task;
	if (t is null)
		return -1;
	if (t.GetType() == Task::Type::BUILDER) {
		const int bt = int(t.GetBuildType());
		if ((bt != int(Task::BuildType::DEFENCE)) && (bt != int(Task::BuildType::PATROL))
			&& OnMap(t.GetBuildPos()))
		{
			gComJobPos = t.GetBuildPos();
			gComJobAt = ai.frame;
		}
		return bt;
	}
	return 100 + int(t.GetType());
}

// Where his self-tower stands: by the job he was on (his mex, his site) when
// that is still beside him, else where he is.
AIFloat3 ComGunAnchor(const AIFloat3& in here)
{
	if ((ai.frame - gComJobAt < 30 * SECOND) && (gComJobPos.distance2D(here) < HERE_R))
		return gComJobPos;
	return here;
}

int ComTowersK() { return gCsTowersK; }
AIFloat3 ComFoeAt() { return gCsThreat ? gCsFoeAt : AIFloat3(-1.f, 0.f, -1.f); }
float ComFoeM() { return gCsFoeM; }

void ComAssess(CCircuitUnit@ u)
{
	if (gCsAt == ai.frame)
		return;
	gCsAt = ai.frame;
	const int cd = int(u.circuitDef.id);
	const AIFloat3 here = u.GetPos(ai.frame);
	gCsHere = here;
	gCsHp = u.GetHealthPercent();
	gCsHurtUnseen = (gCsHpPrevAt >= 0) && (gCsHp < gCsHpPrev - 0.005f);
	gCsHpPrev = gCsHp;
	gCsHpPrevAt = ai.frame;
	gCsMyDps = Catalog::gSurfDps[cd];
	const float hpMax = Catalog::gHealth[cd];
	gCsT2 = Factory::gHaveT2 || CommCaution(u);
	gCsJob = ComJobKind(u);
	gCsFwd = Military::ForwardFraction(here);
	gCsHomeD = Builder::gHomeSet ? here.distance2D(Builder::gHomePos) : -1.f;
	gCsDgReady = u.DGunReady(ai.frame, Eco::ECur());
	const float spd = (Catalog::gSpeed[cd] > 1.f) ? Catalog::gSpeed[cd] : 1.f;
	const float dgR = u.DGunRange();
	CCircuitDef@ light = SideDef3("armllt", "corllt", "leglht");
	const int ld = (light is null) ? -1 : int(light.id);
	const float bp = Catalog::gBuildPower[cd];
	gCsTowerS = ((ld > 0) && (bp > 0.f)) ? Catalog::gBuildTime[ld] / bp : 1e6f;

	// The groups first; the safe point needs where they are, the horizon the
	// safe point.
	const int nG = aiEnemyMgr.GetEnemyGroupCount();
	array<int> gi2;
	array<float> gArr, gHp, gDps, gSpd, gD, gApp, gCost, gR, gRg;
	array<int> gTier, gN, gNc;
	float nearAll = -1.f;
	AIFloat3 nearAt;
	float allDps = 0.f, allHp = 0.f;
	int allN = 0;
	for (int gi = 0; gi < nG; ++gi) {
		const AIFloat3 gp = aiEnemyMgr.GetEnemyGroupPos(gi);
		if (!OnMap(gp))
			continue;
		int tier = 0, nMob = 0, nCl = 0, nKill = 0;
		float vmax = 0.f, dps = 0.f, hpS = 0.f, rad = 0.f;
		const int nU = aiEnemyMgr.GetEnemyGroupUnitCount(gi);
		for (int k = 0; k < nU; ++k) {
			const int d = aiEnemyMgr.GetEnemyGroupUnitDef(gi, k);
			if (!Catalog::ValidId(d) || !Catalog::gMobile[d] || Catalog::gFlyer[d]
				|| (Catalog::gSurfT[d] <= 0.f) || (Catalog::gSurfDps[d] <= 0.f))
				continue;
			++nMob;
			++nKill;
			if (Catalog::gLandRange[d] <= dgR)
				++nCl;
			dps += ComFoeDps(d);
			hpS += Catalog::gHealth[d];
			rad += 4.f * float((Catalog::gFootX[d] > Catalog::gFootZ[d]) ? Catalog::gFootX[d] : Catalog::gFootZ[d]);
			if (Catalog::gSpeed[d] > vmax)
				vmax = Catalog::gSpeed[d];
			const int t = DefTier(d);
			if (t > tier)
				tier = t;
		}
		if ((nMob == 0) || (vmax <= 0.f))
			continue;
		const float dd = gp.distance2D(here);
		const float rng = GroupMobileReach(gi, false);
		const AIFloat3 vv = aiEnemyMgr.GetEnemyGroupVelVec(gi);
		AIFloat3 toMe = here - gp;
		toMe.SafeNormalize2D();
		const float app = vv.x * toMe.x + vv.z * toMe.z;
		const float arr = (dd > rng) ? (dd - rng) / vmax : 0.f;
		// a group walking away is let go, unless it is already on him
		if ((app < -1.f) && (arr > 0.f))
			continue;
		// A group walking into our base walks into his D-gun whatever its range: it is coming for the
		// buildings, not standing off him, and cloaked he is not there to stand off (his 10-12: a Lobber
		// rush read zero D-gun kills and he fled the base).
		if (Builder::gHomeSet && (here.distance2D(Builder::gHomePos) <= Builder::BASE_DANGER_DIST)
			&& (gp.distance2D(Builder::gHomePos) <= Builder::BASE_DANGER_DIST))
		{
			AIFloat3 toHome = Builder::gHomePos - gp;
			toHome.SafeNormalize2D();
			if (vv.x * toHome.x + vv.z * toHome.z > 1.f)
				nCl = nKill;
		}
		gi2.insertLast(gi);
		gArr.insertLast(arr);
		gRg.insertLast(rng);
		gHp.insertLast(hpS);
		gDps.insertLast(dps);
		gSpd.insertLast(vmax);
		gD.insertLast(dd);
		gApp.insertLast(app);
		gCost.insertLast(aiEnemyMgr.GetEnemyGroupCost(gi));
		gR.insertLast(rad / float(nMob));
		gTier.insertLast(tier);
		gN.insertLast(nMob);
		gNc.insertLast(nCl);
		allDps += dps;
		allHp += hpS;
		allN += nMob;
		if ((nearAll < 0.f) || (dd < nearAll)) {
			nearAll = dd;
			nearAt = gp;
		}
	}
	float walk = 0.f;
	gCsSafe = ComSafePoint(here, nearAt, nearAll >= 0.f, u, allDps, allHp, allN, walk);
	gCsSafeD = walk;
	gCsSafeS = walk / spd;
	gCsHorizon = (gCsSafeS > gCsTowerS) ? gCsSafeS : gCsTowerS;
	ComAirAssess(u, here, hpMax);
	gCsFoeHp = 0.f; gCsFoeM = 0.f; gCsFoeDps = 0.f; gCsFoeSpd = 0.f;
	gCsTier = 0; gCsN = 0; gCsNearD = -1.f; gCsApp = 0.f; gCsArrive = -1.f;
	int nClose = 0;
	float rSum = 0.f;
	// A chase, not a stationary target (his 10-13: out claiming mexes, walked home for a parked
	// army 3,770 away "for no good reason"): walking for safety he is caught only at their speed
	// less his own along the escape line. A tower is built standing still, so it keeps the
	// straight arrival.
	AIFloat3 esc = gCsSafe - here;
	esc.SafeNormalize2D();
	for (uint i = 0; i < gi2.length(); ++i) {
		AIFloat3 away = here - aiEnemyMgr.GetEnemyGroupPos(gi2[i]);
		away.SafeNormalize2D();
		const float gain = gSpd[i] - spd * (esc.x * away.x + esc.z * away.z);
		const float caught = (gD[i] <= gRg[i]) ? 0.f : ((gain > 1.f) ? (gD[i] - gRg[i]) / gain : 1e6f);
		if ((caught > gCsSafeS) && (gArr[i] > gCsTowerS)) {
			++gCsOutrun;
			continue;
		}
		gCsFoeHp += gHp[i];
		gCsFoeM += gCost[i];
		gCsFoeDps += gDps[i];
		gCsN += gN[i];
		nClose += gNc[i];
		rSum += gR[i] * float(gN[i]);
		if (gSpd[i] > gCsFoeSpd)
			gCsFoeSpd = gSpd[i];
		if (gTier[i] > gCsTier)
			gCsTier = gTier[i];
		if ((gCsArrive < 0.f) || (gArr[i] < gCsArrive))
			gCsArrive = gArr[i];
		if ((gCsNearD < 0.f) || (gD[i] < gCsNearD)) {
			gCsNearD = gD[i];
			gCsApp = gApp[i];
			gCsFoeAt = aiEnemyMgr.GetEnemyGroupPos(gi2[i]);
		}
	}
	gCsThreat = gCsN > 0;
	const float r = ai.GetTunable("apex_threat_r", TUNE_THREAT_R);
	float gh = 0.f, ah = 0.f;
	ComGunAt(here, gCsGunDps, gh);
	ComArmyAt(here, r, gCsArmyDps, ah);
	gCsSupHp = gh + ah;
	gCsShots = 0.f;
	gCsKills = 0.f;
	gCsFightS = 0.f;
	gCsHpAfter = gCsHp;
	gCsHpTower = 0.f;
	gCsTowersK = 0;
	gCsBar = ComBar(u, gCsHp, gCsTier);
	gCsWin = true;
	gCsFarRet = false;
	if (!gCsThreat) {
		// Losing health with nothing seen is an attacker under the fog.
		gCsRule = gCsHurtUnseen ? COM_RETREAT : COM_WORK;
		// A retreat runs to where it was going while what sent him still chases: the threat drops
		// out of his scan as he leaves, and turning back walked him into it again. Dead, walking
		// off, or left behind, it no longer does (his 10-13: "cancel the walk home if they're
		// defeated or move away").
		bool chased = false;
		for (uint i = 0; (i < gi2.length()) && !chased; ++i)
			chased = (gApp[i] > 1.f) || (gD[i] <= gComRetFoeD);
		if ((gComDec == COM_RETREAT) && OnMap(gComRetTo) && chased
			&& (here.distance2D(gComRetTo) > u.circuitDef.GetBuildDistance()))
			gCsRule = COM_RETREAT;
		else if ((gComDec == COM_RETREAT) && !gCsHurtUnseen)
			++gComRetCancelN;
		ComAirApply();
		return;
	}
	gComRetFoeD = gCsNearD;
	const float cost = u.DGunCostE();
	if (cost > 0.f)
		gCsShots = floor(Eco::ECur() / cost);
	// The D-gun's window is the fight without it.
	float t0 = 0.f;
	ComFightHpAfter(gCsHp, hpMax, gCsMyDps, gCsGunDps + gCsArmyDps, gCsSupHp,
			gCsFoeDps, gCsFoeHp, 0.f, gCsN, t0);
	gCsKills = ComDGunKills(u, t0, gCsFoeSpd, rSum / float(gCsN), nClose);
	gCsHpAfter = ComFightHpAfter(gCsHp, hpMax, gCsMyDps, gCsGunDps + gCsArmyDps, gCsSupHp,
			gCsFoeDps, gCsFoeHp, gCsKills, gCsN, gCsFightS);
	// Hurt, he takes no fight with T2 at all: the rules send him home there.
	gCsWin = (gCsHpAfter > 0.f) && (gCsHpAfter >= gCsBar)
		&& ((gCsTier <= 1) || (gCsHp >= COM_RETREAT_HEALTH));
	// Towers he can stand before the first of them arrives, as far as the bank
	// and income pay for them.
	if ((ld > 0) && !gCsT2 && (gCsTowerS < 1e5f) && (gCsArrive >= gCsTowerS)) {
		int k = int(floor(gCsArrive / gCsTowerS));
		const float cm = Catalog::gCostM[ld], ce = Catalog::gCostE[ld];
		int afford = 99;
		if (cm > 0.f)
			afford = int(floor((Eco::MCur() + Eco::MInc() * gCsArrive) / cm));
		if (ce > 0.f) {
			const int ea = int(floor((Eco::ECur() + Eco::EInc() * gCsArrive) / ce));
			afford = (ea < afford) ? ea : afford;
		}
		k = (afford < k) ? afford : k;
		if (k > 0) {
			gCsTowersK = k;
			float s = 0.f;
			gCsHpTower = ComFightHpAfter(gCsHp, hpMax, gCsMyDps,
					gCsGunDps + gCsArmyDps + float(k) * Catalog::gSurfDps[ld],
					gCsSupHp + float(k) * Catalog::gHealth[ld],
					gCsFoeDps, gCsFoeHp, gCsKills, gCsN, s);
		}
	}
	// Home from T2 is where he works; T1 he beats that reaches him out there is
	// fought, never fled (a lone Tick sent him home).
	if (gCsT2 && ComFar(here) && !(gCsWin && (gCsTier <= 1))) {
		gCsRule = COM_RETREAT;
		gCsFarRet = true;   // 99z
	}
	else if (gCsWin)
		// Engaged and winning, he stays in it while the threat lasts: the arrival
		// against tower-time test only decides whether to start, and its wobble
		// stepped him toward them and back to work each second.
		gCsRule = ((gComDec == COM_FIGHT) || (gCsArrive <= gCsTowerS)) ? COM_FIGHT : COM_WORK;
	else if ((gCsHpTower > 0.f) && (gCsHpTower >= gCsBar))
		gCsRule = COM_TURRET;
	else
		gCsRule = COM_RETREAT;
	ComAirApply();
}

void ComFields(array<float>& out f)
{
	f.resize(0);
	f.insertLast(gCsHp);
	f.insertLast(gCsDgReady ? 1.f : 0.f);
	f.insertLast(gCsShots);
	f.insertLast(gCsKills);
	f.insertLast(gCsFoeHp);
	f.insertLast(gCsFoeDps);
	f.insertLast(float(gCsTier));
	f.insertLast(float(gCsN));
	f.insertLast(gCsFoeM);
	f.insertLast(gCsNearD);
	f.insertLast(gCsApp);
	f.insertLast(gCsArrive);
	f.insertLast(gCsGunDps);
	f.insertLast(gCsArmyDps);
	f.insertLast(gCsSupHp);
	f.insertLast(gCsMyDps);
	f.insertLast(gCsFightS);
	f.insertLast(gCsHpAfter);
	f.insertLast(gCsTowerS);
	f.insertLast(float(gCsTowersK));
	f.insertLast(gCsHpTower);
	f.insertLast(gCsSafeD);
	f.insertLast(gCsSafeS);
	f.insertLast(gCsHomeD);
	f.insertLast(gCsHorizon);
	f.insertLast(float(gCsJob));
	f.insertLast(gCsFwd);
	f.insertLast(gCsT2 ? 1.f : 0.f);
	f.insertLast(gCsHurtUnseen ? 1.f : 0.f);
}

// THE COMMANDER NET'S HOOK: scores each option from the state and the
// commander fields and moves the weights in log space by the trust it has
// earned. A stub until the trainer writes NNC_* -- trust 0, rules alone.
float NnComScore(const array<float>& in st, const array<float>& in com, array<float>& w)
{
	return NnHeadScore(NNC_ON, NNC_STATE, NNC_COM, NNC_S, NNC_O, NNC_H, NNC_XM, NNC_XS, NNC_W1,
		NNC_B1, NNC_W2, NNC_B2, NNC_WO, NNC_BO, NNC_TRUST, st, com, w);
}

int gComDec = COM_WORK;       // the decision in force
float gComFlat = 0.f;         // discovery games: chance a decision goes safer (NnHeadFlat)
int gComExpUntil = -1, gComExpPick = -1, gComExpN = 0, gComExpNext = 0;
int gComDecAt = -999999;
int gComNextAt = -1;
int gComRuleSeen = -1;   // the rule's choice at the last decision
int gComAssessAt = -1;
bool gComHeader = false;
int gComDecN = 0;
array<int> gComChosenN(COM_N, 0);
array<int> gComRuleN(COM_N, 0);
array<int> gComEffF(COM_N, 0);
int gComTickAt = -1;
int gComWithdrawN = 0;
int gComCowerN = 0;     // left a T1 fight he was winning (`apex: com-cower`)
int gComStandN = 0;     // a withdrawal walk turned back into a stand
int gComDgOpp = 0;      // seconds with the D-gun ready and a foe group within its range
int gComDgMiss = 0;     // ... and no D-gun order in that second
int gComDgSeen = 0;
int gComDropN = 0;
int gComDropAt = -999999;
int gComStatAt = 0;
double gComUsSum = 0.0;
double gComUsMax = 0.0;
// the turret episode, for its outcome line
int gComTurAt = -1;
float gComTurHp = 0.f;
float gComTurFoe = 0.f;
float gComTurGun = 0.f;
int gComTurN = 0;
int gComTurHeld = 0;

// He is leaving by `action` while the assessment says he beats what is on him.
bool ComCowerNote(CCircuitUnit@ u, const string& in action)
{
	if (!gCsThreat || !gCsWin || (gCsTier > 1))
		return false;
	++gComCowerN;
	AiLog(Factory::T() + "apex: com-cower t=" + ai.teamId + " action=" + action
		+ " foeM=" + int(gCsFoeM) + " foeTier=" + gCsTier + " foeN=" + gCsN
		+ " foeHp=" + int(gCsFoeHp) + " foeDps=" + int(gCsFoeDps)
		+ " ownHp=" + int(gCsHp * Catalog::gHealth[int(u.circuitDef.id)]) + " ownDps=" + int(gCsMyDps)
		+ " dgunShots=" + int(gCsShots) + " dgKills=" + formatFloat(gCsKills, "", 0, 1)
		+ " after=" + int(gCsHpAfter * 100.f) + " bar=" + int(gCsBar * 100.f) + " n=" + gComCowerN);
	return true;
}

// Nothing on him he does not beat (no T2, no fight lost, no unseen attacker),
// and above his engine retreat line.
bool ComStands() { return gCsWin && (gCsTier <= 1) && !gCsHurtUnseen && (gCsHp >= gCsBar) && (gCaVerdict < 0); }

int ComDecision() { return gComDec; }
bool ComRetreating() { return gComDec == COM_RETREAT; }
bool ComTurreting() { return gComDec == COM_TURRET; }

string ComSitText()
{
	return "hp=" + int(gCsHp * 100.f) + " after=" + int(gCsHpAfter * 100.f)
		+ " foe=" + int(gCsFoeM) + "m/T" + gCsTier + "x" + gCsN
		+ " dps=" + int(gCsFoeDps) + "/hp=" + int(gCsFoeHp)
		+ " vs dps=" + int(gCsMyDps) + "+" + int(gCsGunDps + gCsArmyDps)
		+ " fight=" + formatFloat(gCsFightS, "", 0, 1) + "s"
		+ " near=" + int(gCsNearD) + " arrive=" + formatFloat(gCsArrive, "", 0, 1) + "s"
		+ " safe=" + int(gCsSafeD) + "/" + formatFloat(gCsSafeS, "", 0, 1) + "s outrun=" + gCsOutrun + " called-off=" + gComRetCancelN
		+ " dg=" + (gCsDgReady ? 1 : 0) + "/" + formatFloat(gCsKills, "", 0, 1)
		+ " fwd=" + formatFloat(gCsFwd, "", 0, 2) + " t2=" + (gCsT2 ? 1 : 0)
		+ " unseen=" + (gCsHurtUnseen ? 1 : 0);
}

void ComDecide(CCircuitUnit@ u, const string& in why)
{
	const double t0 = ai.ClockUs();
	array<float> com;
	ComFields(com);
	array<float> st;
	NnState(null, st);
	// Out of a fight, turret or retreat back to WORK on two assessments in a row:
	// a threat dropping out of the scan for one second flipped him and back.
	if ((gCsRule == COM_WORK) && (gComDec != COM_WORK) && (gComDec >= 0)) {
		if (++gComWorkVotes < 2)
			gCsRule = gComDec;
	} else
		gComWorkVotes = 0;
	const int rule = gCsRule;
	// Nothing near he cannot beat: no draw or trial may send him off.
	const bool stand = ComStands();
	array<float> w(COM_N);
	// The floor lets the net pick another option; it never draws him out of a
	// retreat (789 RETREAT->WORK in a day were this floor, not the net), nor
	// into one he has no cause for.
	for (int o = 0; o < COM_N; ++o)
		w[o] = (o == rule) ? 1.f
			: (((rule == COM_RETREAT) || (stand && (o == COM_RETREAT))) ? 0.f : COM_EPS);
	const float trust = NnComScore(st, com, w);
	// No enemy near him: there is no fight, tower or retreat to take, only work -- an
	// impossibility, not a judgement. Drawn anyway, FIGHT stood him on hold-position
	// for its 30 s with nothing in sight (10 1v1s, 2 won, 20-125 buildings in 3 min).
	// Only when the RULE says work: a rule retreat with nothing in the scan (shelled from
	// out of sight, health falling) masked to WORK killed 27 of 84 commanders working.
	if (!gCsThreat && (rule == COM_WORK)) {
		for (int o = 0; o < COM_N; ++o)
			w[o] = (o == COM_WORK) ? 1.f : 0.f;
	}
	float sum = 0.f;
	for (int o = 0; o < COM_N; ++o)
		sum += w[o];
	array<float> p(COM_N);
	for (int o = 0; o < COM_N; ++o)
		p[o] = (trust > 0.f) ? w[o] / sum : ((o == rule) ? 1.f : 0.f);
	int chosen = rule;
	// Discovery only ever toward SAFER: work or fight may become a turret or a
	// retreat, a turret a retreat -- held 15 s so what followed is its doing.
	// Nothing ever explores him into a fight the rule would leave.
	gComFlat = NnHeadFlat();
	const bool trial = (gComFlat > 0.f) && (rule != COM_RETREAT) && !stand && gCsThreat;
	const bool held = trial && (ai.frame < gComExpUntil) && (gComExpPick > rule);
	const bool canTry = trial && !held && (ai.frame >= gComExpNext);
	const bool explore = canTry;
	// The logged odds are the ones he ran with: a held trial is certain, and
	// a trial's share is mixed into the rule's or net's odds.
	if (held) {
		for (int o = 0; o < COM_N; ++o)
			p[o] = (o == gComExpPick) ? 1.f : 0.f;
	} else if (canTry) {
		const float toTurret = ((rule < COM_TURRET) && (gCsTowersK > 0)) ? 0.5f : 0.f;
		for (int o = 0; o < COM_N; ++o)
			p[o] *= 1.f - gComFlat;
		p[COM_TURRET] += gComFlat * toTurret;
		p[COM_RETREAT] += gComFlat * (1.f - toTurret);
	}
	if (held)
		chosen = gComExpPick;
	else if (canTry && (float(AiRandom(0, 10000)) / 10000.f < gComFlat)) {
		chosen = ((rule < COM_TURRET) && (gCsTowersK > 0) && (AiRandom(0, 1) == 0)) ? COM_TURRET : COM_RETREAT;
		gComExpPick = chosen;
		gComExpUntil = ai.frame + 15 * SECOND;
		// he decides every second under threat: one trial a minute at most
		gComExpNext = ai.frame + 60 * SECOND;
		++gComExpN;
	} else if ((trust > 0.f) && (gComFlat > 0.f)) {
		const float r = float(AiRandom(0, 10000)) / 10000.f;
		float acc = 0.f;
		chosen = COM_N - 1;
		for (int o = 0; o < COM_N; ++o) {
			acc += w[o] / sum;
			if (r < acc) {
				chosen = o;
				break;
			}
		}
	} else if (trust > 0.f) {
		chosen = NnTop(w, rule);
		NnOneHot(p, chosen);
	}
	const int was = gComDec;
	gComDec = chosen;
	gComDecAt = ai.frame;
	++gComDecN;
	++gComChosenN[chosen];
	++gComRuleN[rule];
	if (!gComHeader) {
		gComHeader = true;
		AiLog("apex: nncom-schema v1 state=" + NN_STATE + " com=" + NNC_COM
			+ " opt=name,w,p opts=WORK,FIGHT,TURRET,RETREAT");
	}
	string ln = "apex: nncom t=" + ai.teamId + " f=" + ai.frame + " why=" + why
		+ " rule=" + ComOptName(rule) + " ex=" + (explore ? 1 : 0) + " trust=" + NnF(trust, 2) + " |";
	for (uint k = 0; k < st.length(); ++k)
		ln += ((k == 0) ? " " : ",") + NnF(st[k], 2);
	ln += " |";
	for (uint k = 0; k < com.length(); ++k)
		ln += ((k == 0) ? " " : ",") + NnF(com[k], 3);
	for (int o = 0; o < COM_N; ++o)
		ln += ((o == 0) ? " | " : " ; ") + ComOptName(o) + "," + NnF(w[o], 4) + "," + NnF(p[o], 6);
	ln += " | chosen=" + chosen;
	AiLog(ln);
	if ((chosen == COM_RETREAT) && (was != COM_RETREAT)) {
		++gComWithdrawN;
		AiLog(Factory::T() + "apex: com-withdraw t=" + ai.teamId + " " + ComSitText());
		ComCowerNote(u, (rule == COM_RETREAT) ? "rule" : "net");
	}
	if ((chosen == COM_TURRET) && (was != COM_TURRET)) {
		gComTurAt = ai.frame;
		gComTurHp = gCsHp;
		gComTurFoe = gCsFoeHp;
		gComTurGun = gCsGunDps;
		++gComTurN;
		AiLog(Factory::T() + "apex: com-turret t=" + ai.teamId + " k=" + gCsTowersK
			+ " hpTower=" + int(gCsHpTower * 100.f) + " " + ComSitText());
	} else if ((chosen != COM_TURRET) && (was == COM_TURRET) && (gComTurAt >= 0)) {
		if (gCsGunDps > gComTurGun)
			++gComTurHeld;
		AiLog(Factory::T() + "apex: com-turret-end t=" + ai.teamId
			+ " secs=" + ((ai.frame - gComTurAt) / SECOND) + " next=" + ComOptName(chosen)
			+ " hp=" + int(gComTurHp * 100.f) + "->" + int(gCsHp * 100.f)
			+ " gunDps=" + int(gComTurGun) + "->" + int(gCsGunDps)
			+ " foeHp=" + int(gComTurFoe) + "->" + int(gCsFoeHp));
		gComTurAt = -1;
	}
	const double us = ai.ClockUs() - t0;
	gComUsSum += us;
	if (us > gComUsMax)
		gComUsMax = us;
}

// Once a second from CommWatch. Assessed every second while anything is in
// his horizon, every five otherwise; decided when the rule's pick changes, every
// three seconds under threat, every thirty in peace.
//------------------------------------------------------------------------------
// apex-patch (local) 109: THE COMMANDER HUNTS A T3 UNIT NEAR HIM (user 2026-12-11: "Dgun T3 units close to it, say
// within double the Dgun range. it needs to cloak and then walk to unit to dgun (unless enemy unit is in water, then
// move away from it"). He is taken off his task and walked straight at it, cloaked; the engine's D-gun action fires
// as he comes into reach (the script has no manual-fire order). One in water: he walks to 2x range from it, homeward.
// ACCEPTED: enemy detectors and the target's own sight still see him cloaked; the walk in is the user's call.
// LIVE-CHECK: the D-gun fires while he is script-free on a move (com-hunt ev=fired against ev=timeout).
const int CH_NONE = 0;
const int CH_HUNT = 1;
const int CH_AWAY = 2;
int gChMode = CH_NONE;
int gChUnit = -1;
int gChTarget = -1;
int gChTargetDef = -1;
int gChStartAt = 0;
int gChDgo = 0;
int gChNextAt = 0;
int gChStartN = 0, gChEndN = 0;
int gChFiredAt = -1;      // review 109: the D-gun order rose; he keeps on it 2 s before release (a stop cancels the shot)
int gChAwayUntil = 0;     // review 109: after a step away, no step away for 60 s (a T3 fleet off the coast)
array<int> gChBanId;
array<int> gChBanUntil;
AIFloat3 gChLastAt;       // apex-patch (local) 168: where the target was last seen
int gChMissN = 0;         // apex-patch (local) 168: whole seconds in a row with no T3 in sight

bool ChOn() { return ai.GetTunable("apex_com_hunt", TUNE_COM_HUNT) > 0.f; }

// apex-patch (local) 170 (spec docs/superpowers/specs/2026-12-20-apex-com-hunt-hold-design.md): THE HUNT RUNS TO THE SHOT. 22 of 29
// hunts were ended by a builder job or the engine's hurt retreat, and the idle task he hunts on carries no D-gun action.
// ACCEPTED: the action takes the best shot in range, so a lighter unit can take it on the way in.
bool ChHoldOn() { return ai.GetTunable("apex_com_hunt_hold", TUNE_COM_HUNT_HOLD) > 0.f; }

// While he hunts or steps away his elections wait (decide.as).
bool ChHolds(CCircuitUnit@ chU)
{
	// apex-patch (local) 200: nor does one the cloak guard holds quiet before a T3 unit
	if ((chU !is null) && gCcfPrep && (int(chU.id) == gCgUnit) && !CcfRetreat(chU))
		return true;
	return (gChMode != CH_NONE) && (chU !is null) && (int(chU.id) == gChUnit) && ChHoldOn();
}

bool ChBanned(int chId)
{
	for (uint chI = gChBanId.length(); chI > 0; --chI) {
		if (ai.frame >= gChBanUntil[chI - 1]) {
			gChBanId.removeAt(chI - 1);
			gChBanUntil.removeAt(chI - 1);
		}
	}
	return gChBanId.find(chId) >= 0;
}

void ChBan(int chId, int chSec)
{
	gChBanId.insertLast(chId);
	gChBanUntil.insertLast(ai.frame + chSec * SECOND);
}

// An enemy in sight or on radar, not dead or a ghost (the filter of comrush.as).
bool ChSeen(int chLos)
{
	return (chLos >= 0) && ((chLos & (4 | 8 | 32 | 64)) == 0) && ((chLos & 3) != 0);
}

// Where the unit is now; false when it is dead or out of sight and radar.
bool ChWhere(int chId, AIFloat3 &out chAt)
{
	chAt = AIFloat3(0.f, 0.f, 0.f);
	const int chN = aiEnemyMgr.GetEnemyUnitTotal();
	for (int chI = 0; chI < chN; ++chI) {
		if (int(aiEnemyMgr.GetEnemyUnitIdAt(chI)) != chId)
			continue;
		if (!ChSeen(aiEnemyMgr.GetEnemyUnitLosAt(chI)))
			return false;
		chAt = aiEnemyMgr.GetEnemyUnitPosAt(chI);
		return OnMap(chAt);
	}
	return false;
}

// apex-patch (local) 168: why a sighting failed. Returns whether the unit is in the enemy list; chLos is its raw flags (-1 when absent).
bool ChProbe(int chId, int &out chLos)
{
	chLos = -1;
	const int chN = aiEnemyMgr.GetEnemyUnitTotal();
	for (int chI = 0; chI < chN; ++chI) {
		if (int(aiEnemyMgr.GetEnemyUnitIdAt(chI)) != chId)
			continue;
		chLos = aiEnemyMgr.GetEnemyUnitLosAt(chI);
		return true;
	}
	return false;
}

// The nearest enemy T3 ground or sea unit within chR of him, not banned.
bool ChFind(const AIFloat3& in chHere, float chR, int &out chId, int &out chDef, AIFloat3 &out chAt)
{
	chId = -1;
	chDef = -1;
	chAt = chHere;
	float chBest = chR;
	const int chN = aiEnemyMgr.GetEnemyUnitTotal();
	for (int chI = 0; chI < chN; ++chI) {
		const int chD = aiEnemyMgr.GetEnemyUnitDefAt(chI);
		if (!Catalog::ValidId(chD) || Catalog::gFlyer[chD] || !Catalog::gMobile[chD] || (DefTier(chD) < 3)
			|| (Catalog::gMaxRange[chD] <= 0.f))   // review 109: armed only
			continue;
		if (!ChSeen(aiEnemyMgr.GetEnemyUnitLosAt(chI)))
			continue;
		const AIFloat3 chP = aiEnemyMgr.GetEnemyUnitPosAt(chI);
		const float chDist = chP.distance2D(chHere);
		if ((chDist > chBest) || !OnMap(chP))
			continue;
		const int chU = int(aiEnemyMgr.GetEnemyUnitIdAt(chI));
		if (ChBanned(chU))
			continue;
		chBest = chDist;
		chId = chU;
		chDef = chD;
		chAt = chP;
	}
	return chId >= 0;
}

bool ChWet(const AIFloat3& in chAt)
{
	return ai.GetElevationAt(chAt) < 0.f;
}

// chR from the unit, toward home (from it toward him with no home); him where he stands if that is off the map.
AIFloat3 ChAwayPos(const AIFloat3& in chHere, const AIFloat3& in chAt, float chR)
{
	AIFloat3 chTo = Builder::gHomeSet ? Builder::gHomePos : chHere;
	float chDx = chTo.x - chAt.x, chDz = chTo.z - chAt.z;
	float chL = sqrt(chDx * chDx + chDz * chDz);
	if (chL < 1.f) {
		chDx = chHere.x - chAt.x;
		chDz = chHere.z - chAt.z;
		chL = sqrt(chDx * chDx + chDz * chDz);
	}
	if (chL < 1.f)
		return chHere;
	const AIFloat3 chP(chAt.x + chDx / chL * chR, chHere.y, chAt.z + chDz / chL * chR);
	return OnMap(chP) ? chP : chHere;
}

void ChLog(CCircuitUnit@ u, const string& in chEv, float chDist, float chDgr)
{
	AiLog(Factory::T() + "apex: com-hunt t=" + ai.teamId + " ev=" + chEv
		+ " target=" + (Catalog::ValidId(gChTargetDef) ? Catalog::Def(gChTargetDef).GetName() : "-")
		+ " d=" + int(chDist) + " dgr=" + int(chDgr)
		+ " hp=" + ((u is null) ? -1 : int(u.GetHealthPercent() * 100.f)) + " e=" + int(Eco::ECur())
		+ " dgo=" + ((u is null) ? -1 : u.DGunOrders()) + " starts=" + gChStartN + " ends=" + gChEndN);
}

// Off his task and under script orders (the hold of air/wave.as BsTake).
void ChTake(CCircuitUnit@ u)
{
	IUnitTask@ chT = u.task;
	// apex-patch (local) 170: not off the idle task; that takes him off the list of units offered work, for good
	if ((chT !is null) && (!ChHoldOn() || (int(chT.GetType()) != int(Task::Type::IDLE))))
		chT.RemoveUnit(u);
	u.SetScriptFree(true);
	gChUnit = int(u.id);
	gChStartAt = ai.frame;
	gCgSet = false;   // apex-patch (local) 160: the hunt owns the cloak from here
}

// Back to his rules: uncloaked, free, stopped, and decided again at once.
void ChEnd(CCircuitUnit@ u, const string& in chEv, float chDist, float chDgr)
{
	CcfRelease(u);   // apex-patch (local) 200: his fire state back, the wait over, on every way out of the hunt
	if (u !is null) {
		u.CmdCloak(false);
		u.SetScriptFree(false);
		u.CmdStop();
		if (ChHoldOn())
			ComWorkLine(u, false);   // apex-patch (local) 170: ComEnforce sets it again at its next run
	}
	++gChEndN;
	ChLog(u, chEv, chDist, chDgr);
	gChMode = CH_NONE;
	gChTarget = -1;
	gChTargetDef = -1;
	gChFiredAt = -1;
	gComAssessAt = -1;
	gComNextAt = ai.frame;
}

//------------------------------------------------------------------------------
// apex-patch (local) 160 (spec docs/superpowers/specs/2026-12-19-apex-com-cloak-busy-design.md): THE COMMANDER CLOAKS BEFORE A T3 UNIT
// IS NEAR, AND IS NEVER IDLE IN THE BASE (user 2026-12-19: "t7 just dgunned a juggernaught ... it didn't cloak"; "i don't want
// commanders standing idle in the base"). The DLL's own D-gun walks in; 109's hunt cloaks only when it starts one. The guard keeps
// the cloak on while such a unit is near, and uncloaks only a cloak it set itself.
//------------------------------------------------------------------------------
bool CgOn()
{
	return ai.GetTunable("apex_com_cloak_guard", TUNE_COM_CLOAK_GUARD) > 0.f;
}

bool gCgSet = false;   // the guard's own cloak
int gCgUnit = -1;
int gCgNearAt = 0;
int gCgNextAt = 0;

// The nearest armed enemy ground or sea unit within cgR of him that is a T3 or worth apex_com_cloak_m of metal.
bool CgThreat(const AIFloat3& in cgHere, float cgR, int &out cgDef, float &out cgDist, float &out cgT3Dist)
{
	cgDef = -1;
	cgDist = cgR;
	cgT3Dist = 1e9f;   // apex-patch (local) 200: the nearest T3 among them, whatever stands nearer
	const float cgM = ai.GetTunable("apex_com_cloak_m", TUNE_COM_CLOAK_M);
	const int cgN = aiEnemyMgr.GetEnemyUnitTotal();
	for (int cgI = 0; cgI < cgN; ++cgI) {
		const int cgD = aiEnemyMgr.GetEnemyUnitDefAt(cgI);
		if (!Catalog::ValidId(cgD) || Catalog::gFlyer[cgD] || !Catalog::gMobile[cgD] || (Catalog::gMaxRange[cgD] <= 0.f))
			continue;
		if ((DefTier(cgD) < 3) && (Catalog::gCostM[cgD] < cgM))
			continue;
		if (!ChSeen(aiEnemyMgr.GetEnemyUnitLosAt(cgI)))
			continue;
		const AIFloat3 cgP = aiEnemyMgr.GetEnemyUnitPosAt(cgI);
		const float cgK = cgP.distance2D(cgHere);
		if ((cgK > cgR) || !OnMap(cgP))
			continue;
		if ((DefTier(cgD) >= 3) && (cgK < cgT3Dist))
			cgT3Dist = cgK;   // apex-patch (local) 200
		if (cgK > cgDist)
			continue;
		cgDist = cgK;
		cgDef = cgD;
	}
	return cgDef >= 0;
}

void CgLog(bool cgOn, int cgDef, float cgDist)
{
	AiLog(Factory::T() + "apex: com-cloak t=" + ai.teamId + " on=" + (cgOn ? 1 : 0) + " tgt="
		+ (Catalog::ValidId(cgDef) ? Catalog::Def(cgDef).GetName() : "-") + " d=" + int(cgDist) + " e=" + int(Eco::ECur()));
}

// Once a second from CommWatch, before the hunt and the front (a hunt in progress owns the cloak).
void CgTick(CCircuitUnit@ cgU)
{
	if (int(cgU.id) != gCgUnit) {   // 160: a new commander; the old one, if alive, loses the cloak we set
		if (gCgSet && (gCgUnit >= 0)) {
			CCircuitUnit@ cgOld = ai.GetTeamUnit(Id(gCgUnit));
			if (cgOld !is null)
				cgOld.CmdCloak(false);
		}
		gCcfNoPrepUntil = 0;
		if (gCcfFire || gCcfPrep || gCcfWait) {   // apex-patch (local) 200: the old commander, if alive, gets his fire state back
			CCircuitUnit@ cgFire = null;
			if (gCgUnit >= 0)
				@cgFire = ai.GetTeamUnit(Id(gCgUnit));
			CcfRelease(cgFire);
		}
		gCgUnit = int(cgU.id);
		gCgSet = false;
	}
	if (gChMode != CH_NONE)
		return;   // the hunt owns the cloak (ChTake cleared ours; ChEnd uncloaks)
	if (ai.frame < gCgNextAt)
		return;
	gCgNextAt = ai.frame + SECOND;
	const float cgRng = cgU.DGunRange();
	if (!CgOn() || (cgRng <= 0.f)) {
		if (gCgSet) {
			cgU.CmdCloak(false);
			gCgSet = false;
		}
		if (gCcfPrep)
			CcfRelease(cgU);   // apex-patch (local) 200
		return;
	}
	const float cgR = ai.GetTunable("apex_com_cloak_r", TUNE_COM_CLOAK_R);
	int cgDef = -1;
	float cgDist = 0.f;
	float cgT3 = 0.f;
	if (CgThreat(cgU.GetPos(ai.frame), (cgR + 1.f) * cgRng, cgDef, cgDist, cgT3))
		gCgNearAt = ai.frame;
	const float cgCost = cgU.DGunCostE();
	if (!gCgSet) {
		if ((cgDef >= 0) && (cgDist <= cgR * cgRng) && (Eco::ECur() >= cgCost + ai.GetTunable("apex_com_cloak_e", TUNE_COM_CLOAK_E))) {
			cgU.CmdCloak(true);
			gCgSet = true;
			CgLog(true, cgDef, cgDist);
		}
	} else if ((ai.frame - gCgNearAt >= 5 * SECOND) || (Eco::ECur() < cgCost)) {
		cgU.CmdCloak(false);
		gCgSet = false;
		CgLog(false, cgDef, cgDist);
	}
	CcfGuardStep(cgU, cgT3, cgR * cgRng);   // apex-patch (local) 200
}

//------------------------------------------------------------------------------
// apex-patch (local) 200 (spec docs/superpowers/specs/2026-12-20-apex-com-cloak-first-design.md): THE COMMANDER CLOAKS BEFORE HE WALKS TO A
// T3 UNIT (user 2026-12-20: "t1 didn't cloack before dgunning sol invictus"). The game refuses a cloak for 4.3 s after a decloak it
// forced (a shot, building, an enemy close by; unit_cloak.lua). A cloak order of ON does nothing while the want-cloak flag already
// stands and sets it again after the DLL switched it off, so it is sent every second while he is held; 109 ordered the cloak and the walk
// in one breath, 160 ordered the cloak and left him working. D1: with a T3 within reach the guard holds fire, drops his job and
// orders the cloak, and he takes no job while it stays. D2: the hunt starts the same way and he walks when he has been quiet
// apex_com_cloak_wait_s seconds (a D-gun in range fires at once; after apex_com_cloak_late_s he walks as he is). D3: the DLL's
// comship rule is not fed while he is held. D4: the fire state is given back on every way out.
// ACCEPTED: the shot itself uncloaks him (the game). The DLL's own 60 s cloak watch, a retreat task and the 1 s hold-fire reset may
// still change the cloak or the fire state; the fire state is sent again every second while he is held.
//------------------------------------------------------------------------------
const int CCF_HOLD = 0;     // fire state: hold fire
const int CCF_RETURN = 1;   // fire state: return fire (what the DLL's retreat task sets)
bool gCcfPrep = false;      // the guard holds him quiet (D1)
bool gCcfWait = false;      // the hunt stands and waits (D2)
bool gCcfFire = false;      // we set his fire state to hold and owe it back
bool gCcfDgPushed = false;  // the guard put a D-gun action on his idle task
bool gCcfNearLogged = false;
int gCcfQuietFrom = -1;     // since when he has been quiet: no shot, no job, no order
int gCcfT3At = -1000000;    // the last second a T3 unit stood within the guard's reach
int gCcfDgSeen = 0;
int gCcfDgAt = -1000000;
int gCcfPrepAt = 0;         // when the standing prep began
int gCcfNoPrepUntil = 0;    // no new prep before this frame (a prep ran out)

bool CcfOn()
{
	return ai.GetTunable("apex_com_cloak_first", TUNE_COM_CLOAK_FIRST) > 0.f;
}

// True while he is held (quiet before the walk, or on the walk with his fire held) and must not be fed comship (D3).
bool CcfHeld()
{
	return gCcfPrep || gCcfWait || gCcfFire;
}

// A retreat of either kind: the engine's own task, or the script's decision (a Move task given by ComEnforce). It wins over the guard's prep.
bool CcfRetreat(CCircuitUnit@ rtU)
{
	if (gComDec == COM_RETREAT)
		return true;
	IUnitTask@ rtT = rtU.task;
	return (rtT !is null) && (int(rtT.GetType()) == int(Task::Type::RETREAT));
}

// D3: the cloak order of ON, once a second while he is held; never OFF from here and not during the engine's retreat (that is the
// DLL's own choice). Energy at least his D-gun cost.
void CcfCloakOn(CCircuitUnit@ coU)
{
	IUnitTask@ coT = coU.task;
	if ((coT !is null) && (int(coT.GetType()) == int(Task::Type::RETREAT)))
		return;
	if (Eco::ECur() >= coU.DGunCostE())
		coU.CmdCloak(true);
}

// The guard holds him quiet and he is not retreating: no front walk, no work, no election.
bool CcfStill(CCircuitUnit@ stU)
{
	if (!gCcfPrep || (stU is null) || (int(stU.id) != gCgUnit))
		return false;
	return !CcfRetreat(stU);
}

// Could a hunt start now but for the distance: his health and energy as the hunt asks, a T3 unit in reach that is not banned, and not in water.
bool CcfHuntCould(CCircuitUnit@ hcU, float hcReach)
{
	if (!ChOn() || (hcU.GetHealthPercent() < ai.GetTunable("apex_com_hunt_hp", TUNE_COM_HUNT_HP))
		|| (Eco::ECur() < hcU.DGunCostE() + ai.GetTunable("apex_com_hunt_e", TUNE_COM_HUNT_E)))
		return false;
	int hcId, hcDef;
	AIFloat3 hcAt;
	if (!ChFind(hcU.GetPos(ai.frame), hcReach, hcId, hcDef, hcAt))
		return false;
	return !ChWet(hcAt);
}

void CcfLog(const string& in lgEv, int lgWaitF, float lgDist)
{
	AiLog(Factory::T() + "apex: com-prep t=" + ai.teamId + " ev=" + lgEv + " waited=" + (lgWaitF / SECOND) + " d=" + int(lgDist));
}

// Hold fire, drop the job, stop, and no walking in for a D-gun (the hunt's walk is its own step). The quiet counts from now.
void CcfQuiet(CCircuitUnit@ quU)
{
	quU.SetFireState(CCF_HOLD);
	gCcfFire = true;
	IUnitTask@ quT = quU.task;
	if ((quT !is null) && (int(quT.GetType()) != int(Task::Type::IDLE)))
		quT.RemoveUnit(quU);
	quU.CmdStop();
	quU.SetDGunClose(false);
	gCcfQuietFrom = ai.frame;
	gCcfDgSeen = quU.DGunOrders();
	gCcfDgAt = -1000000;
}

// Each second while he is held: the fire state again (the DLL gives it back when the cloak goes), a job or an order that came
// back is taken off him, and a shot starts the quiet over. A stop right after a D-gun order would cancel the shot, so none then.
void CcfKeep(CCircuitUnit@ kU)
{
	kU.SetFireState(CCF_HOLD);
	const int kDgo = kU.DGunOrders();
	if (kDgo != gCcfDgSeen) {
		gCcfDgSeen = kDgo;
		gCcfDgAt = ai.frame;
		gCcfQuietFrom = ai.frame;
	}
	CcfCloakOn(kU);
	if (ai.frame - gCcfDgAt <= 4 * SECOND)
		return;
	IUnitTask@ kT = kU.task;
	const bool kJob = (kT !is null) && (int(kT.GetType()) != int(Task::Type::IDLE));
	if (kJob) {
		kT.RemoveUnit(kU);
		kU.PushDGun(kU.DGunRange());   // the removal cleared his actions
	}
	if (kJob || (kU.CmdQueueSize() > 0)) {
		kU.CmdStop();
		gCcfQuietFrom = ai.frame;
	}
}

// D4: his fire state back (return fire in a retreat, his own otherwise), the hold and the wait over, decided again at once.
// Safe with no unit (a new commander) and when nothing is held.
void CcfRelease(CCircuitUnit@ rlU)
{
	if (gCcfFire && (rlU !is null) && (rlU.circuitDef !is null)) {
		IUnitTask@ rlT = rlU.task;
		const bool rlRet = (rlT !is null) && (int(rlT.GetType()) == int(Task::Type::RETREAT));
		rlU.SetFireState(rlRet ? CCF_RETURN : rlU.circuitDef.GetFireState());
	}
	const bool rlHad = gCcfFire || gCcfPrep || gCcfWait;
	gCcfFire = false;
	gCcfPrep = false;
	gCcfWait = false;
	gCcfDgPushed = false;
	gCcfQuietFrom = -1;
	if (rlHad) {
		gComAssessAt = -1;
		gComNextAt = ai.frame;
	}
}

// D1, once a second from CgTick after the guard's own step. gCgSet says the guard has the cloak ordered (it pays the energy bar).
void CcfGuardStep(CCircuitUnit@ gsU, float gsT3Dist, float gsReach)
{
	if (gsT3Dist <= gsReach)
		gCcfT3At = ai.frame;
	if (!CcfOn() || !gCgSet || (ai.frame - gCcfT3At >= 5 * SECOND)) {
		if (gCcfPrep) {
			CcfRelease(gsU);
			gCcfNoPrepUntil = ai.frame + 10 * SECOND;   // a T3 unit going in and out of reach does not hold him again at once
		}
		return;
	}
	if (gCcfPrep) {
		if (CcfRetreat(gsU)) {   // a retreat of either kind wins: the prep is let go and ComEnforce runs again
			CcfLog("retreat", ai.frame - gCcfPrepAt, gsT3Dist);
			CcfRelease(gsU);
			return;
		}
		if (ai.frame - gCcfPrepAt >= int(ai.GetTunable("apex_com_cloak_prep_s", TUNE_COM_CLOAK_PREP_S) * float(SECOND))) {
			CcfLog("limit", ai.frame - gCcfPrepAt, gsT3Dist);   // no hunt came of it: he is let go, and the old guard applies for a while
			CcfRelease(gsU);
			gCcfNoPrepUntil = ai.frame + int(ai.GetTunable("apex_com_cloak_rest_s", TUNE_COM_CLOAK_REST_S) * float(SECOND));
			return;
		}
		CcfKeep(gsU);
		return;
	}
	// no prep while a hunt could not start anyway, while he walks home to heal, retreats, or after a prep ran out
	if ((ai.frame < gCcfNoPrepUntil) || (gCfMode == CF_HEAL) || CcfRetreat(gsU) || !CcfHuntCould(gsU, gsReach))
		return;
	gCcfPrep = true;
	gCcfPrepAt = ai.frame;
	if (CfHolds(gsU))
		CfFree(gsU, CF_NONE, "ccf");   // the front's walk or fight is over
	ComWorkLine(gsU, false);   // his normal retreat line stands while he is held (ComEnforce does not run)
	CcfQuiet(gsU);
	gsU.PushDGun(gsU.DGunRange());   // the idle task has none; a D-gun in range still fires
	gCcfDgPushed = true;
	gsU.CmdCloak(true);
	CcfLog("quiet", 0, gsT3Dist);
}

// D2, at the start of a hunt (after ChTake): hold fire, stop, cloak. Quiet from the guard's hold counts.
void CcfHuntBegin(CCircuitUnit@ hbU, bool hbHadPrep, int hbQuietWas, float hbDist)
{
	gCcfPrep = false;
	gCcfWait = true;
	gCcfNearLogged = false;
	CcfQuiet(hbU);
	if (hbHadPrep && (hbQuietWas >= 0)) {
		gCcfQuietFrom = hbQuietWas;
	} else {
		hbU.CmdCloak(true);
		CcfLog("quiet", 0, hbDist);
	}
}

// D2, once a second while the hunt waits (from ChTick, after the hurt/retask/fired reads). 0 = the chain below goes on (he walks);
// 1 = he stands; 2 = the hunt ended.
int CcfWaitStep(CCircuitUnit@ wsU, bool wsSeen, bool wsHold, float wsHp, float wsDist, float wsDgr, const AIFloat3& in wsAt)
{
	if (!CcfOn()) {   // the switch went off: his fire state back and the walk as before 200
		CcfRelease(wsU);
		gChStartAt = ai.frame;
		return 0;
	}
	if (gChFiredAt >= 0) {   // the shot went: the hunt ends two seconds on, as it does
		if (ai.frame - gChFiredAt >= 2 * SECOND) {
			ChEnd(wsU, "fired", wsDist, wsDgr);
			return 2;
		}
		return 1;
	}
	if (wsHp < 0.25f) {
		ChEnd(wsU, "hurt", wsDist, wsDgr);
		return 2;
	}
	if (!wsSeen) {
		if (wsHold)
			return 1;   // a miss inside the grace: he stands
		ChEnd(wsU, "gone", wsDist, wsDgr);
		return 2;
	}
	if (ChWet(wsAt)) {   // it went into the water: the step away of the chain below, with his fire state back
		CcfRelease(wsU);
		return 0;
	}
	const int wsWaited = (gCcfQuietFrom >= 0) ? (ai.frame - gCcfQuietFrom) : 0;
	const bool wsQuiet = wsWaited >= int(ai.GetTunable("apex_com_cloak_wait_s", TUNE_COM_CLOAK_WAIT_S) * float(SECOND));
	const bool wsLate = ai.frame - gChStartAt >= int(ai.GetTunable("apex_com_cloak_late_s", TUNE_COM_CLOAK_LATE_S) * float(SECOND));
	if (wsQuiet || wsLate) {
		CcfLog(wsQuiet ? "walk" : "late", wsWaited, wsDist);
		gCcfWait = false;
		gChStartAt = ai.frame;   // the 20 s of the hunt count from when he sets off
		return 0;
	}
	if (wsDist <= wsDgr) {   // in D-gun range: the action fires at once, cloaked or not
		if (!gCcfNearLogged) {
			gCcfNearLogged = true;
			CcfLog("near", wsWaited, wsDist);
		}
	}
	CcfKeep(wsU);
	return 1;
}

// A commander who is genuinely free (decision WORK, no threat near, no task, no orders, not lathing, not moving) for 5 s from
// apex_com_busy_from_s guards what is being made inside the leash: a factory with work queued, or a plant, gantry or converter
// frame being raised. Never a mobile hand; never over a move, patrol, hold or trap. The guard is re-checked every 30 s and
// dropped when its target is done, gone or outside the leash, so his own rules elect again. A BUILDER task with a build def
// stuck 120 s is dropped.
int gCbUnit = -1;
int gCbIdleFrom = -1;
int gCbNextAt = 0;
int gCbNoneLogAt = 0;
int gCbGuardId = -1;      // the unit he guards for this reason, or -1
bool gCbGuardFac = false; // that unit is a factory (else a frame)
int gCbCheckAt = 0;
void CbLog(float cbWas, const string& in cbNow, const string& in cbTarget)
{
	AiLog(Factory::T() + "apex: com-busy t=" + ai.teamId + " was=" + formatFloat(cbWas, "", 0, 1) + " now=" + cbNow
		+ " target=" + cbTarget);
}

// the guarded unit still earns the guard: a factory with orders queued, or a frame not yet finished, inside the leash
bool CbTargetOk(CCircuitUnit@ cbT, bool cbFac)
{
	if ((cbT is null) || (cbT.circuitDef is null) || !Base::gAnchorSet)
		return false;
	if (cbT.GetPos(ai.frame).distance2D(Base::gAnchor) > BaseR())
		return false;
	if (cbFac)
		return (cbT.GetHealthPercent() >= 1.f) && (cbT.CmdQueueSize() > 0);
	return cbT.GetHealthPercent() < 1.f;
}

void CbTick(CCircuitUnit@ cbU, const AIFloat3& in cbP, int cbTt, int cbQ, bool cbWorking, float cbMoved)
{
	if (int(cbU.id) != gCbUnit) {   // a new commander: nothing of the old one's state holds
		gCbUnit = int(cbU.id);
		gCbIdleFrom = -1;
		gCbNextAt = 0;
		gCbGuardId = -1;
		gCbCheckAt = 0;
	}
	if (ai.GetTunable("apex_com_busy", TUNE_COM_BUSY) <= 0.f)
		return;
	if (float(ai.frame) < ai.GetTunable("apex_com_busy_from_s", TUNE_COM_BUSY_FROM_S) * float(SECOND))
		return;
	if ((gComDec != COM_WORK) || gCsThreat || (gChMode != CH_NONE) || gCcfPrep) {   // fighting, retreating, a turret post, a hunt (200: or held quiet by the guard): not free
		gCbIdleFrom = -1;
		gCbGuardId = -1;
		return;
	}
	IUnitTask@ cbT = cbU.task;
	if ((cbT !is null) && (cbT.buildDef !is null) && (cbTt == int(Task::Type::BUILDER)) && (gCwStillFrom >= 0)
		&& (ai.frame - gCwStillFrom > 120 * SECOND) && !cbWorking && (ai.frame >= gCbNextAt)) {
		gCbNextAt = ai.frame + 5 * SECOND;
		cbT.RemoveUnit(cbU);   // a build task open 120 s with no progress is dropped
		CbLog(float(ai.frame - gCwStillFrom) / float(SECOND), "drop", "-");
		return;
	}
	if (gCbGuardId >= 0) {
		const bool cbHeld = (cbTt < 0) || (cbTt == int(Task::Type::IDLE));
		if (!cbHeld) {
			gCbGuardId = -1;   // his own rules gave him a job: the guard is over
		} else if (ai.frame >= gCbCheckAt) {
			gCbCheckAt = ai.frame + 30 * SECOND;
			if (!CbTargetOk(ai.GetTeamUnit(Id(gCbGuardId)), gCbGuardFac)) {
				CbLog(0.f, "release", "-");
				gCbGuardId = -1;
				gCbIdleFrom = -1;
				gCbNextAt = ai.frame + 5 * SECOND;
				cbU.CmdStop();   // the election runs on his next idle second
				return;
			}
		}
		if (gCbGuardId >= 0)
			return;
	}
	const bool cbIdle = ((cbTt < 0) || (cbTt == int(Task::Type::IDLE))) && (cbQ <= 0) && !cbWorking && (cbMoved < 8.f);
	if (!cbIdle) {
		gCbIdleFrom = -1;
		return;
	}
	if (gCbIdleFrom < 0)
		gCbIdleFrom = ai.frame;
	if ((ai.frame - gCbIdleFrom < 5 * SECOND) || (ai.frame < gCbNextAt) || !Builder::gHomeSet || !Base::gAnchorSet)
		return;
	gCbNextAt = ai.frame + 5 * SECOND;
	const float cbLeash = BaseR();
	CCircuitUnit@ cbBest = null;
	float cbBestD = cbLeash;
	string cbNow = "assist";
	bool cbFac = false;
	// a plant, gantry or converter frame a hand of ours is raising inside the leash
	for (uint cbI = 0; cbI < gWorkers.length(); ++cbI) {
		CCircuitUnit@ cbW = gWorkers[cbI];
		if ((cbW is null) || (cbW is cbU) || (cbW.circuitDef is null))
			continue;
		IUnitTask@ cbWt = cbW.task;
		if ((cbWt is null) || (cbWt.buildDef is null) || (int(cbWt.GetType()) != int(Task::Type::BUILDER)))
			continue;
		const int cbD = int(cbWt.buildDef.id);
		if (!IsPlant(cbD) && !BigEcoDef(cbD) && (Catalog::gConvCapacity[cbD] <= 0.f))
			continue;
		CCircuitUnit@ cbFr = cbWt.target;   // the frame itself, never the hand
		if ((cbFr is null) || !CbTargetOk(cbFr, false))
			continue;
		const float cbK = cbFr.GetPos(ai.frame).distance2D(cbP);
		if (cbK < cbBestD) {
			cbBestD = cbK;
			@cbBest = cbFr;
		}
	}
	if (cbBest is null) {
		cbNow = "guard";
		cbBestD = cbLeash;
		for (uint cbI = 0; cbI < Factory::gFacUnits.length(); ++cbI) {
			CCircuitUnit@ cbF = Factory::gFacUnits[cbI];
			if ((cbF is null) || !CbTargetOk(cbF, true))
				continue;
			const float cbK = cbF.GetPos(ai.frame).distance2D(cbP);
			if (cbK < cbBestD) {
				cbBestD = cbK;
				@cbBest = cbF;
				cbFac = true;
			}
		}
	}
	const float cbWas = float(ai.frame - gCbIdleFrom) / float(SECOND);
	if (cbBest is null) {
		if (ai.frame >= gCbNoneLogAt) {
			gCbNoneLogAt = ai.frame + 30 * SECOND;
			CbLog(cbWas, "none", "-");
		}
		return;
	}
	cbU.CmdGuard(cbBest);
	gCbGuardId = int(cbBest.id);
	gCbGuardFac = cbFac;
	gCbCheckAt = ai.frame + 30 * SECOND;
	gCbIdleFrom = -1;
	CbLog(cbWas, cbNow, cbBest.circuitDef.GetName());
}
//------------------------------------------------------------------------------
// apex-patch (local) 161 (spec docs/superpowers/specs/2026-12-19-apex-con-help-design.md): A CONSTRUCTOR THAT WAITS HELPS. User
// 2026-12-19: "if they are waiting for something for more than 10 seconds, they should assist nearby constructors rather than being
// idle"; "constructors in bases waiting ... either assist building or factory production until needed to do something again".
// Below the election: a hand (not the commander, not a rezzer) with no job, a wait task or a still build task, no orders and no
// movement for apex_con_help_s guards a busy constructor, else a factory with a queue, else patrols the base. Each is a timed hold:
// the raw order leaves his task IDLE, so the builder tick still elects him (a forced hoist or any real job takes him at once),
// and at the end of the hold he is stopped (as 109's ChEnd and 160's release do) and elected again.
//------------------------------------------------------------------------------
const int CN_N = 32001;
array<int> gCnIdleFrom(CN_N, -1);
array<int> gCnHoldTo(CN_N, 0);
array<int> gCnKind(CN_N, 0);   // 0 none, 1 guarding a constructor, 2 guarding a factory, 3 patrolling
array<int> gCnTgt(CN_N, -1);
array<int> gCnTryTo(CN_N, 0);   // no new assignment before this frame (a patrol point that failed)
array<float> gCnPx(CN_N, 0.f);
array<float> gCnPz(CN_N, 0.f);
int gCnNextAt = 0;
int gCnSumAt = 0;
int gCnHelped = 0;
float gCnIdleS = 0.f;

// a dead hand's slot is reused by a later unit id: clear every field (WorkerGone, with CrewForget)
void CnForget(int cnId)
{
	if ((cnId < 0) || (cnId >= CN_N))
		return;
	gCnIdleFrom[cnId] = -1;
	gCnHoldTo[cnId] = 0;
	gCnKind[cnId] = 0;
	gCnTgt[cnId] = -1;
	gCnTryTo[cnId] = 0;
	gCnPx[cnId] = 0.f;
	gCnPz[cnId] = 0.f;
}

bool CnOn()
{
	return ai.GetTunable("apex_con_help", TUNE_CON_HELP) > 0.f;
}

// how many hands hold this target for this reason (the asker included once it holds)
int CnHelpers(int cnTgt, int cnKind)
{
	int cnN = 0;
	for (uint cnI = 0; cnI < gWorkers.length(); ++cnI) {
		CCircuitUnit@ cnW = gWorkers[cnI];
		if (cnW is null)
			continue;
		const int cnId = int(cnW.id);
		if ((cnId >= 0) && (cnId < CN_N) && (gCnKind[cnId] == cnKind) && (gCnTgt[cnId] == cnTgt))
			++cnN;
	}
	return cnN;
}

// Seconds of work left on what this constructor is doing now at its build power plus cnHelp hands, or -1 when it is not at it.
// Reclaims and plant frames count double in the choice (cnPlant).
float CnLeft(CCircuitUnit@ cnW, int cnHelp, bool &out cnPlant)
{
	cnPlant = false;
	if ((cnW is null) || (cnW.circuitDef is null))
		return -1.f;
	IUnitTask@ cnT = cnW.task;
	if ((cnT is null) || (int(cnT.GetType()) != int(Task::Type::BUILDER)) || (cnW.CmdQueueSize() <= 0))
		return -1.f;
	const int cnBt = int(cnT.GetBuildType());
	if ((cnBt == int(Task::BuildType::PATROL)) || (cnBt == int(Task::BuildType::GUARD)) || (cnBt == int(Task::BuildType::WAIT)))
		return -1.f;
	const int cnWd = int(cnW.circuitDef.id);
	const float cnBp = Catalog::gBuildPower[cnWd] * float(1 + cnHelp);
	if (cnBp <= 0.f)
		return -1.f;
	const AIFloat3 cnAt = cnT.GetBuildPos();
	if (OnMap(cnAt) && (cnW.GetPos(ai.frame).distance2D(cnAt) > Catalog::gBuildDist[cnWd] + 96.f))
		return -1.f;   // still walking to it
	if (cnT.buildDef !is null) {
		CCircuitUnit@ cnF = cnT.target;
		if ((cnF is null) || (cnF.GetHealthPercent() >= 1.f))
			return -1.f;   // no frame yet, or finished
		const int cnD = int(cnT.buildDef.id);
		cnPlant = IsPlant(cnD) || BigEcoDef(cnD);
		return Catalog::gBuildTime[cnD] * (1.f - cnF.GetHealthPercent()) / cnBp;
	}
	if ((cnBt == int(Task::BuildType::RECLAIM)) || (cnBt == int(Task::BuildType::RESURRECT)) || (cnBt == int(Task::BuildType::REPAIR))) {
		cnPlant = (cnBt == int(Task::BuildType::RECLAIM));
		return 60.f / float(1 + cnHelp);   // the work is not measured here: more hands cut it
	}
	return -1.f;
}

// the post to patrol: 159's most-raided sector's post, else halfway from the base centre to the nearest factory
bool CnPatrolAt(const AIFloat3& in cnFrom, AIFloat3& out cnP)
{
	if (!Base::gAnchorSet)
		return false;
	cnP = Base::gAnchor;
	if (RdpBooking()) {
		float cnBest = 0.f;
		int cnSec = -1;
		for (uint cnK = 0; cnK < 16; ++cnK) {
			if (gRdmLast[cnK] < 0)
				continue;
			const float cnL = RdpLostNow(cnK);
			if (cnL > cnBest) {
				cnBest = cnL;
				cnSec = int(cnK / 2);
			}
		}
		if (cnSec >= 0) {
			cnP = RdpPostAt(cnSec);
			return OnMap(cnP);
		}
	}
	float cnBd = 1.0e9f;
	for (uint cnI = 0; cnI < Factory::gFacUnits.length(); ++cnI) {
		CCircuitUnit@ cnF = Factory::gFacUnits[cnI];
		if ((cnF is null) || (cnF.circuitDef is null))
			continue;
		const AIFloat3 cnFp = cnF.GetPos(ai.frame);
		const float cnK = cnFp.distance2D(cnFrom);
		if ((cnK < cnBd) && (cnFp.distance2D(Base::gAnchor) <= BaseR())) {
			cnBd = cnK;
			cnP = (Base::gAnchor + cnFp) * 0.5f;
		}
	}
	return OnMap(cnP);
}

void CnLog(CCircuitUnit@ cnU, const string& in cnAct, const string& in cnTgt, float cnLeft, int cnHelp)
{
	AiLog(Factory::T() + "apex: con-help t=" + ai.teamId + " u=" + cnU.id + " act=" + cnAct + " target=" + cnTgt
		+ " left=" + int(cnLeft) + " helpers=" + cnHelp);
}

// End a hold; stop = hand him back to the election (idle, as 160's release does)
void CnRelease(CCircuitUnit@ cnU, bool cnStop)
{
	const int cnId = int(cnU.id);
	gCnKind[cnId] = 0;
	gCnTgt[cnId] = -1;
	gCnIdleFrom[cnId] = -1;
	if (cnStop)
		cnU.CmdStop();
}

// The first fallback that fits; true when an order went out.
bool CnAssign(CCircuitUnit@ cnU, const AIFloat3& in cnPos)
{
	const int cnId = int(cnU.id);
	float cnR = ai.GetTunable("apex_con_help_r", TUNE_CON_HELP_R);
	if (cnU.circuitDef.IsAbleToFly())
		cnR *= 2.f;
	const int cnMax = int(ai.GetTunable("apex_con_help_max", TUNE_CON_HELP_MAX));
	const float cnWalk = ai.GetTunable("apex_conv_floor_walk_s", TUNE_CONV_FLOOR_WALK_S) * 2.f;
	CCircuitUnit@ cnBest = null;
	float cnBestS = -1.0e9f;
	float cnBestLeft = 0.f;
	int cnBestHelp = 0;
	for (uint cnI = 0; cnI < gWorkers.length(); ++cnI) {
		CCircuitUnit@ cnW = gWorkers[cnI];
		if ((cnW is null) || (cnW is cnU) || (cnW.circuitDef is null))
			continue;
		const AIFloat3 cnWp = cnW.GetPos(ai.frame);
		const float cnK = cnWp.distance2D(cnPos);
		if (cnK > cnR)
			continue;
		IUnitTask@ cnWt = cnW.task;
		if ((cnWt !is null) && YardRefuse(cnU, cnWt.buildDef, cnWt.GetBuildPos()))   // 163: not a wet yard it cannot reach
			continue;
		const int cnH = CnHelpers(int(cnW.id), 1);
		const bool cnRaid = (cnWt !is null) && !IsbTarget(cnWt.buildDef, cnWt.GetBuildPos())   // apex-patch (local) 198: a beach turret gets no raid-post bonus
			&& RdpPostTarget(cnWt.buildDef, cnWt.GetBuildPos());   // apex-patch (local) 166
		if (cnH >= ((cnRaid && (RdpHelpers() > cnMax)) ? RdpHelpers() : cnMax))
			continue;
		bool cnPlant = false;
		const float cnL = CnLeft(cnW, cnH, cnPlant);
		if ((cnL <= 10.f) || Builder::SiteLiveHot(cnWp) || Builder::InEnemyReach(cnWp))
			continue;
		if (!FloorCanReach(cnU, cnWp) || (WalkSecTo(cnU, cnWp) > cnWalk))
			continue;   // 161 review: the election's own reach and walk tests
		const float cnS = cnL * (cnPlant ? 2.f : 1.f) - cnK * 0.001f + (cnRaid ? 100000.f : 0.f);   // 166: raid-post towers first
		if (cnS > cnBestS) {
			cnBestS = cnS;
			@cnBest = cnW;
			cnBestLeft = cnL;
			cnBestHelp = cnH;
		}
	}
	string cnAct = "assist";
	int cnKind = 1;
	if (cnBest is null) {
		cnAct = "factory";
		cnKind = 2;
		float cnBd = cnR;
		const int cnFMax = int(ai.GetTunable("apex_con_help_fac_max", TUNE_CON_HELP_FAC_MAX));
		for (uint cnI = 0; cnI < Factory::gFacUnits.length(); ++cnI) {
			CCircuitUnit@ cnF = Factory::gFacUnits[cnI];
			if ((cnF is null) || !CbTargetOk(cnF, true))
				continue;
			const AIFloat3 cnFp = cnF.GetPos(ai.frame);
			const float cnK = cnFp.distance2D(cnPos);
			if ((cnK >= cnBd) || !FloorCanReach(cnU, cnFp) || (WalkSecTo(cnU, cnFp) > cnWalk) || Builder::InEnemyReach(cnFp))
				continue;
			const int cnH = CnHelpers(int(cnF.id), 2);
			if (cnH >= cnFMax)
				continue;
			cnBd = cnK;
			@cnBest = cnF;
			cnBestLeft = 0.f;
			cnBestHelp = cnH;
		}
	}
	AIFloat3 cnP;
	if (cnBest is null) {   // 161 review: the patrol point is proven before anything is let go or ordered
		if (!CnPatrolAt(cnPos, cnP) || Builder::SiteLiveHot(cnP) || Builder::InEnemyReach(cnP)) {
			gCnTryTo[cnId] = ai.frame + 30 * SECOND;
			return false;
		}
	}
	IUnitTask@ cnT = cnU.task;
	if ((cnT !is null) && (int(cnT.GetType()) != int(Task::Type::IDLE))) {
		DrsOffJob(int(cnU.id));   // apex-patch (local) 201: let go on purpose, never handed back
		cnT.RemoveUnit(cnU);   // a wait task or a still build task: let it go
	}
	if (cnBest !is null) {
		cnU.CmdGuard(cnBest);
		gCnKind[cnId] = cnKind;
		gCnTgt[cnId] = int(cnBest.id);
		CnLog(cnU, cnAct, (cnBest.circuitDef is null) ? "-" : cnBest.circuitDef.GetName(), cnBestLeft, cnBestHelp + 1);
	} else {
		cnU.CmdPatrolTo(cnP);
		gCnKind[cnId] = 3;
		gCnTgt[cnId] = -1;
		CnLog(cnU, "patrol", "" + int(cnP.x) + "," + int(cnP.z), 0.f, 0);
	}
	gCnHoldTo[cnId] = ai.frame + int(ai.GetTunable("apex_con_help_hold_s", TUNE_CON_HELP_HOLD_S)) * SECOND;
	gCnIdleFrom[cnId] = -1;
	++gCnHelped;
	return true;
}

// Once a second from the update tick (main.as), after CommWatch.
void ConHelpTick()
{
	if (ai.frame < gCnNextAt)
		return;
	gCnNextAt = ai.frame + SECOND;
	const bool cnOn = CnOn();
	const int cnWaitF = int(ai.GetTunable("apex_con_help_s", TUNE_CON_HELP_S)) * SECOND;
	const int cnHoldF = int(ai.GetTunable("apex_con_help_hold_s", TUNE_CON_HELP_HOLD_S)) * SECOND;
	bool cnDone = false;
	for (uint cnI = 0; cnI < gWorkers.length(); ++cnI) {
		CCircuitUnit@ cnU = gWorkers[cnI];
		if ((cnU is null) || (cnU.circuitDef is null) || !cnU.circuitDef.IsMobile())
			continue;
		const int cnId = int(cnU.id);
		if ((cnId < 0) || (cnId >= CN_N))
			continue;
		const AIFloat3 cnPos = cnU.GetPos(ai.frame);
		const float cnMoved = (gCnPx[cnId] == 0.f) ? 999.f : cnPos.distance2D(AIFloat3(gCnPx[cnId], 0.f, gCnPz[cnId]));
		gCnPx[cnId] = cnPos.x;
		gCnPz[cnId] = cnPos.z;
		if (cnU.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || Builder::IsRezzer(cnU))
			continue;
		IUnitTask@ cnT = cnU.task;
		const int cnTt = (cnT is null) ? -1 : int(cnT.GetType());
		if (gCnKind[cnId] > 0) {
			if ((cnTt >= 0) && (cnTt != int(Task::Type::IDLE))) {
				CnRelease(cnU, false);   // a job came: a forced order or the election took him
			} else if (ai.frame >= gCnHoldTo[cnId]) {
				CnRelease(cnU, true);
			} else if (Builder::SiteLiveHot(cnPos) || Builder::InEnemyReach(cnPos)) {
				CnRelease(cnU, true);   // 161 review: the ground under him turned hot
			} else if ((cnU.CmdQueueSize() <= 0) && (ai.frame - (gCnHoldTo[cnId] - cnHoldF) >= 2 * SECOND)) {
				CnRelease(cnU, true);   // the order is gone: his guard target died
			} else if ((gCnKind[cnId] <= 2) && ai.GetTeamUnit(Id(gCnTgt[cnId])) !is null
				&& (Builder::SiteLiveHot(ai.GetTeamUnit(Id(gCnTgt[cnId])).GetPos(ai.frame))
					|| Builder::InEnemyReach(ai.GetTeamUnit(Id(gCnTgt[cnId])).GetPos(ai.frame)))) {
				CnRelease(cnU, true);   // the target's ground is hot
			} else if (gCnKind[cnId] == 1) {
				bool cnPl = false;
				CCircuitUnit@ cnTg = ai.GetTeamUnit(Id(gCnTgt[cnId]));
				const float cnL = CnLeft(cnTg, CnHelpers(gCnTgt[cnId], 1), cnPl);
				if (cnL < 3.f)
					CnRelease(cnU, true);   // the helped job ended or its builder left
			} else if (gCnKind[cnId] == 2) {
				if (!CbTargetOk(ai.GetTeamUnit(Id(gCnTgt[cnId])), true))
					CnRelease(cnU, true);
			}
			continue;
		}
		const bool cnWaiting = ((cnTt < 0) || (cnTt == int(Task::Type::IDLE)) || (cnTt == int(Task::Type::WAIT))
			|| (cnTt == int(Task::Type::BUILDER))) && (cnU.CmdQueueSize() <= 0) && (cnMoved < 8.f);
		if (!cnWaiting) {
			gCnIdleFrom[cnId] = -1;
			continue;
		}
		if (gCnIdleFrom[cnId] < 0)
			gCnIdleFrom[cnId] = ai.frame;
		gCnIdleS += 1.f;
		if (!cnOn || cnDone || (ai.frame < gCnTryTo[cnId]) || (ai.frame - gCnIdleFrom[cnId] < cnWaitF) || Builder::InEnemyReach(cnPos))
			continue;
		if (CnAssign(cnU, cnPos))
			cnDone = true;   // one hand per tick
	}
	if (ai.frame >= gCnSumAt) {
		gCnSumAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: con-help-sum t=" + ai.teamId + " helped=" + gCnHelped + " idleS=" + int(gCnIdleS));
		gCnHelped = 0;
		gCnIdleS = 0.f;
	}
}

// True while a hunt or a step away holds him: CommWatch then leaves him alone.
bool ChTick(CCircuitUnit@ u)
{
	if ((gChMode != CH_NONE) && (int(u.id) != gChUnit)) {   // a new commander: the old hold died with the old one
		gChMode = CH_NONE;
		gChTarget = -1;
		CcfRelease(null);   // apex-patch (local) 200
	}
	if (ai.frame < gChNextAt)
		return gChMode != CH_NONE;
	gChNextAt = ai.frame + SECOND;
	const AIFloat3 chHere = u.GetPos(ai.frame);
	const float chDgr = u.DGunRange();
	if (!ChOn() || (chDgr <= 0.f)) {
		if (gChMode != CH_NONE)
			ChEnd(u, "off", 0.f, chDgr);
		return false;
	}
	const float chR = chDgr * ai.GetTunable("apex_com_hunt_r", TUNE_COM_HUNT_R);
	const float chHp = u.GetHealthPercent();
	if (gChMode == CH_NONE) {
		int chNewId, chNewDef;
		AIFloat3 chNewAt;
		if (!ChFind(chHere, chR, chNewId, chNewDef, chNewAt))
			return false;
		gChTarget = chNewId;
		gChTargetDef = chNewDef;
		if (ChWet(chNewAt)) {
			if (ai.frame < gChAwayUntil) {   // review 109
				gChTarget = -1;
				gChTargetDef = -1;
				return false;
			}
			CcfRelease(u);   // apex-patch (local) 200: a prep that stands is let go; he does not keep fire held on the step away
			ChTake(u);
			gChMode = CH_AWAY;
			u.CmdMoveTo(ChAwayPos(chHere, chNewAt, chR));
			++gChStartN;
			ChLog(u, "water", chNewAt.distance2D(chHere), chDgr);
			return true;
		}
		if ((chHp < ai.GetTunable("apex_com_hunt_hp", TUNE_COM_HUNT_HP)) || !u.DGunReady(ai.frame, Eco::ECur())
			|| (Eco::ECur() < u.DGunCostE() + ai.GetTunable("apex_com_hunt_e", TUNE_COM_HUNT_E))) {
			gChTarget = -1;
			gChTargetDef = -1;
			return false;
		}
		// apex-patch (local) 200: the guard's hold passes to the hunt, with its quiet time and its D-gun action when it still stands
		const bool ccfWait = CcfOn() && ChHoldOn();
		const bool ccfHad = gCcfPrep;
		const int ccfQuietWas = gCcfQuietFrom;
		IUnitTask@ ccfT = u.task;
		const bool ccfDg = gCcfPrep && gCcfDgPushed && ((ccfT is null) || (int(ccfT.GetType()) == int(Task::Type::IDLE)));
		ChTake(u);
		gChMode = CH_HUNT;
		if (ChHoldOn()) {   // apex-patch (local) 170: no hurt retreat on the walk in, and a D-gun to fire at the end of it
			ComWorkLine(u, true);
			if (!ccfDg)
				u.PushDGun(chDgr);
		}
		gChFiredAt = -1;
		gChLastAt = chNewAt;   // apex-patch (local) 168
		gChMissN = 0;
		gChDgo = u.DGunOrders();
		if (ccfWait) {
			CcfHuntBegin(u, ccfHad, ccfQuietWas, chNewAt.distance2D(chHere));   // apex-patch (local) 200: hold fire, stop, cloak; he walks when quiet
		} else {
			u.CmdCloak(true);
			u.SetDGunClose(true);
			u.CmdMoveTo(chNewAt);
		}
		++gChStartN;
		ChLog(u, "start", chNewAt.distance2D(chHere), chDgr);
		return true;
	}
	AIFloat3 chAt;
	bool chSeen = ChWhere(gChTarget, chAt);
	bool chHold = false;   // apex-patch (local) 168: a miss inside the grace: he walks on to the last sighting after the retask/hurt/timeout checks
	if (gChMode == CH_HUNT) {   // apex-patch (local) 168: a missed sighting does not end the hunt (spec 2026-12-19-apex-com-hunt-rez-design.md)
		if (chSeen) {
			gChLastAt = chAt;
			gChMissN = 0;
		} else {
			int chMissLos;
			const bool chMissIn = ChProbe(gChTarget, chMissLos);
			int chReId, chReDef;
			AIFloat3 chReAt;
			int chGrace = int(ai.GetTunable("apex_com_hunt_grace", TUNE_COM_HUNT_GRACE));
			if (chGrace > 5)
				chGrace = 5;   // at most 5 s
			const bool chReFound = (chGrace > 1) && ChFind(gChLastAt, 2.f * chDgr, chReId, chReDef, chReAt);   // grace 1 = the old behaviour: no reacquire
			AiLog(Factory::T() + "apex: com-hunt t=" + ai.teamId + " ev=miss id=" + gChTarget
				+ " inList=" + (chMissIn ? 1 : 0) + " los=" + chMissLos
				+ " d=" + int(gChLastAt.distance2D(chHere)) + " reacq=" + (chReFound ? chReId : -1)
				+ " miss=" + (gChMissN + 1));
			if (chReFound) {
				gChTarget = chReId;
				gChTargetDef = chReDef;
				gChLastAt = chReAt;
				gChMissN = 0;
				chAt = chReAt;
				chSeen = true;
			} else {
				++gChMissN;
				chHold = (gChMissN < chGrace) && OnMap(gChLastAt);
			}
		}
	}
	const float chDist = chSeen ? chAt.distance2D(chHere) : -1.f;
	// review 109 (LIVE-CHECK): a builder task handed to him while script-free means the hold does not hold
	IUnitTask@ chHas = u.task;
	if ((chHas !is null) && (int(chHas.GetType()) != int(Task::Type::IDLE))) {
		// apex-patch (local) 170: taken back off him and the hunt goes on; a step away gives up only a builder job
		const int chTy = int(chHas.GetType());
		const bool chKeep = ChHoldOn() && ((gChMode == CH_HUNT) ? (chTy != int(Task::Type::PLAYER))
			: (chTy == int(Task::Type::BUILDER)));
		if (!chKeep) {
			if (gChTarget >= 0)
				ChBan(gChTarget, 60);
			ChEnd(u, "retask" + chTy, chDist, chDgr);
			return false;
		}
		chHas.RemoveUnit(u);
		if (gChMode == CH_HUNT) {
			u.PushDGun(chDgr);   // the removal cleared his actions
			if (gCcfWait) {   // apex-patch (local) 200: the job is off him, the quiet starts over (CcfKeep sends the cloak order each second)
				u.SetFireState(CCF_HOLD);
				u.CmdStop();
				gCcfQuietFrom = ai.frame;
			} else {
				if (gCcfFire)
					u.SetFireState(CCF_HOLD);   // a removed retreat task gave his fire state back
				u.CmdCloak(true);    // and a retreat handles the cloak itself
			}
		}
		ChLog(u, "untask" + chTy, chDist, chDgr);
	}
	if ((gChMode == CH_HUNT) && (gChFiredAt < 0) && (u.DGunOrders() > gChDgo))
		gChFiredAt = ai.frame;
	if ((gChMode == CH_HUNT) && gCcfWait) {   // apex-patch (local) 200: the wait before the walk
		const int ccfStep = CcfWaitStep(u, chSeen, chHold, chHp, chDist, chDgr, chAt);
		if (ccfStep == 1)
			return true;
		if (ccfStep == 2)
			return false;
	}
	if ((gChMode == CH_HUNT) && gCcfFire && !gCcfWait) {   // apex-patch (local) 200: on the walk too
		if (Eco::ECur() < u.DGunCostE())
			u.CmdCloak(false);   // below the D-gun's cost the cloak is dropped, as the guard does (nothing else did on the walk)
		else if (Eco::ECur() >= u.DGunCostE() + ai.GetTunable("apex_com_cloak_e", TUNE_COM_CLOAK_E))
			CcfCloakOn(u);       // the order of ON each second, at the guard's own energy bar so it does not flip (a later ChEnd orders it off)
	}
	if (gChMode == CH_HUNT) {
		if (!chSeen) {
			if (chHold && (ai.frame - gChStartAt > 20 * SECOND)) {   // apex-patch (local) 168
				ChBan(gChTarget, 60);
				ChEnd(u, "timeout", chDist, chDgr);
			} else if (chHold && (chHp < 0.25f)) {
				ChEnd(u, "hurt", chDist, chDgr);
			} else if (chHold) {
				u.SetDGunClose(true);
				u.CmdMoveTo(gChLastAt);
				return true;
			} else {
				ChEnd(u, (gChFiredAt >= 0) ? "fired-gone" : "gone", chDist, chDgr);
			}
		} else if ((gChFiredAt >= 0) && (ai.frame - gChFiredAt >= 2 * SECOND)) {
			ChEnd(u, "fired", chDist, chDgr);
		} else if (ai.frame - gChStartAt > 20 * SECOND) {
			ChBan(gChTarget, 60);
			ChEnd(u, "timeout", chDist, chDgr);
		} else if (chHp < 0.25f) {
			ChEnd(u, "hurt", chDist, chDgr);
		} else if (ChWet(chAt)) {
			u.CmdCloak(false);
			if (ChHoldOn())
				ComWorkLine(u, false);   // apex-patch (local) 170: stepping away he may retreat
			gChMode = CH_AWAY;
			gChStartAt = ai.frame;
			u.CmdMoveTo(ChAwayPos(chHere, chAt, chR));
			ChLog(u, "water", chDist, chDgr);
			return true;
		} else {
			u.SetDGunClose(true);
			u.CmdMoveTo(chAt);
			return true;
		}
		return false;
	}
	// CH_AWAY: done at 2x range, when it leaves the water or our sight, or after 20 s; it is let be for 30 s
	if (!chSeen || !ChWet(chAt) || (chDist >= 0.95f * chR) || (ai.frame - gChStartAt > 20 * SECOND)) {
		if (chSeen)
			ChBan(gChTarget, 30);
		gChAwayUntil = ai.frame + 60 * SECOND;   // review 109
		ChEnd(u, "away", chDist, chDgr);
		return false;
	}
	u.CmdMoveTo(ChAwayPos(chHere, chAt, chR));
	return true;
}

// apex-patch (local) 113: THE COMMANDER'S EARLY FRONT (his 2026-12-11: "bring their commanders front to fight the
// light T1 units for the first 10 or so minutes, they are to retreat back to base to heal up if they fall below half
// health"; and: "he can build structures while at front like LLT, mexes and e as well as assist other builders if no
// enemy near by, otherwise he can fight. if he is building an llt he doesn't need to stop it to fight one or two
// enemy units, but may need to retreat if there are a lot").
// GO walks him to the front post (script-free); WORK leaves him to his rules with the leash measured from the post
// as well as home (ComFar); FIGHT attack-moves on light enemies near him (script-free); HEAL walks him home.
// A hunt (109) outranks it; the window is the opening.
const int CF_NONE = 0;
const int CF_GO = 1;
const int CF_WORK = 2;
const int CF_FIGHT = 3;
const int CF_HEAL = 4;
int gCfMode = CF_NONE;
int gCfUnit = -1;
int gCfNextAt = 0;
int gCfAt = 0;
int gCfHomeAt = -1;
int gCfChN = 0;
int gCfTgtDef = -1;
int gCfTakeN = 0;
int gCfHealN = 0;
AIFloat3 gCfPost;
bool gCfPostOk = false;
int gCfPostAt = -999999;
int gCfGoAt = 0;          // review 113: after a danger or crowd retreat, no walk out for 60 s
int gCfRegroupAt = 0;     // review 113: one regroup a minute
bool gCfHealDanger = false;

// Script-free states: his elections wait (decide.as).
bool CfHolds(CCircuitUnit@ cfU)
{
	return ((gCfMode == CF_GO) || (gCfMode == CF_FIGHT) || (gCfMode == CF_HEAL)) && (cfU !is null)
		&& (int(cfU.id) == gCfUnit);
}

// While he works at the front, a site near the post is not far (floor.as ComFar).
bool CfWorkAllows(const AIFloat3& in cfP)
{
	return (gCfMode == CF_WORK) && gCfPostOk
		&& (cfP.distance2D(gCfPost) <= 0.5f * BaseR() /* apex-patch (local) 150 */);
}

void CfLog(CCircuitUnit@ u, const string& in cfEv, const AIFloat3& in cfAt)
{
	AiLog(Factory::T() + "apex: com-front t=" + ai.teamId + " ev=" + cfEv
		+ " tgt=" + (Catalog::ValidId(gCfTgtDef) ? Catalog::Def(gCfTgtDef).GetName() : "-")
		+ " hp=" + int(u.GetHealthPercent() * 100.f) + " at=" + int(cfAt.x) + "," + int(cfAt.z)
		+ " post=" + (gCfPostOk ? (int(gCfPost.x) + "," + int(gCfPost.z)) : "-")
		+ " takes=" + gCfTakeN + " heals=" + gCfHealN);
}

// The front post, refreshed every 30 s: our army's front, else his tower's site, else the rim toward them.
bool CfPostRefresh()
{
	if (ai.frame < gCfPostAt + 30 * SECOND)
		return gCfPostOk;
	gCfPostAt = ai.frame;
	AIFloat3 cfF;
	if ((Builder::ArmyFront(cfF) >= 0.f) && OnMap(cfF) && (Military::ForwardFraction(cfF) <= 0.6f)) {
		gCfPost = cfF;
		gCfPostOk = true;
	} else if (gCfLltSiteOk) {
		gCfPost = gCfLltSite;
		gCfPostOk = true;
	} else {
		CCircuitDef@ cfL = SideDef3("armllt", "corllt", "leglht");
		gCfPostOk = (cfL !is null) && CfTowerSite(int(cfL.id), cfF);
		if (gCfPostOk)
			gCfPost = cfF;
	}
	return gCfPostOk;
}

// Light enemies (armed, mobile, ground, tier 1, not a commander, not in water, not deep in their ground) near our
// home or an ally's: the nearest to him (cfAt), how many within 600 of him (cfNear); and whether a T2+ unit or a
// commander of theirs is within 700 of him.
bool CfFind(const AIFloat3& in cfHere, int &out cfDef, AIFloat3 &out cfAt, int &out cfNear, bool &out cfDanger)
{
	cfDef = -1;
	cfAt = cfHere;
	cfNear = 0;
	cfDanger = false;
	array<AIFloat3> cfZone;
	cfZone.insertLast(Builder::gHomePos);
	if (gCfPostOk)
		cfZone.insertLast(gCfPost);
	array<Id>@ cfMates = ai.GetTeamIds();
	for (uint cfM = 0; (cfMates !is null) && (cfM < cfMates.length()); ++cfM) {
		const int cfMate = int(cfMates[cfM]);
		if (cfMate == ai.teamId)
			continue;
		const float cfHx = ai.ReadTeamValue(cfMate, "homex", -1.f);
		const float cfHz = ai.ReadTeamValue(cfMate, "homez", -1.f);
		if ((cfHx >= 0.f) && (cfHz >= 0.f))
			cfZone.insertLast(AIFloat3(cfHx, 0.f, cfHz));
	}
	const float cfR = ai.GetTunable("apex_com_front_r", TUNE_COM_FRONT_R);
	float cfBest = 1e9f;
	const int cfN = aiEnemyMgr.GetEnemyUnitTotal();
	for (int cfI = 0; cfI < cfN; ++cfI) {
		const int cfD = aiEnemyMgr.GetEnemyUnitDefAt(cfI);
		if (!Catalog::ValidId(cfD) || Catalog::gFlyer[cfD] || !Catalog::gMobile[cfD] || (Catalog::gMaxRange[cfD] <= 0.f))
			continue;
		if (!ChSeen(aiEnemyMgr.GetEnemyUnitLosAt(cfI)))
			continue;
		const AIFloat3 cfP = aiEnemyMgr.GetEnemyUnitPosAt(cfI);
		if (!OnMap(cfP))
			continue;
		const float cfDist = cfP.distance2D(cfHere);
		if (Catalog::Def(cfD).IsRoleAny(Unit::Role::COMM.mask) || (DefTier(cfD) >= 2)) {
			if (cfDist < 700.f)
				cfDanger = true;
			continue;
		}
		if (ChWet(cfP) || (Military::ForwardFraction(cfP) > 0.6f))
			continue;
		if (cfDist <= 600.f)
			++cfNear;
		if (cfDist >= cfBest)
			continue;
		bool cfIn = false;
		for (uint cfZ = 0; (cfZ < cfZone.length()) && !cfIn; ++cfZ)
			cfIn = (cfZone[cfZ].distance2D(cfP) <= cfR);
		if (!cfIn)
			continue;
		cfBest = cfDist;
		cfDef = cfD;
		cfAt = cfP;
	}
	return cfDef >= 0;
}

// Off his task and under script orders.
void CfTake(CCircuitUnit@ u)
{
	IUnitTask@ cfT = u.task;
	if ((cfT !is null) && (int(cfT.GetType()) != int(Task::Type::IDLE)))   // apex-patch (local) 170: off the idle task he is never offered work again
		cfT.RemoveUnit(u);
	u.SetScriptFree(true);
	gCfUnit = int(u.id);
	gCfChN = gChStartN;
}

// Script-free -> his rules (WORK keeps the mode; NONE ends it), decided again at once.
void CfFree(CCircuitUnit@ u, int cfTo, const string& in cfEv)
{
	if (CfHolds(u)) {
		u.SetScriptFree(false);
		u.CmdStop();
	}
	gCfMode = cfTo;
	gCfAt = ai.frame;
	CfLog(u, cfEv, u.GetPos(ai.frame));
	if (cfTo == CF_NONE) {
		gCfTgtDef = -1;
		gCfNextAt = ai.frame + 10 * SECOND;
	}
	gComAssessAt = -1;
	gComNextAt = ai.frame;
}

void CfHeal(CCircuitUnit@ u, const string& in cfEv)
{
	if (!CfHolds(u))
		CfTake(u);
	gCfMode = CF_HEAL;
	gCfAt = ai.frame;
	gCfHomeAt = -1;
	gCfHealDanger = (cfEv != "heal");
	++gCfHealN;
	u.CmdMoveTo(Builder::gHomePos);
	CfLog(u, cfEv, u.GetPos(ai.frame));
}

// True while a script-free state holds him: CommWatch then leaves him alone.
bool CfTick(CCircuitUnit@ u)
{
	if ((gCfMode != CF_NONE) && ((int(u.id) != gCfUnit) || (gChStartN != gCfChN))) {   // a new commander, or a hunt took him
		gCfMode = CF_NONE;
		gCfTgtDef = -1;
	}
	if (ai.frame < gCfNextAt)
		return CfHolds(u);
	gCfNextAt = ai.frame + 2 * SECOND;
	const bool cfLate = ai.frame >= int(ai.GetTunable("apex_com_front_s", TUNE_COM_FRONT_S)) * SECOND;
	if ((ai.GetTunable("apex_com_front", TUNE_COM_FRONT) <= 0.f) || !Builder::gHomeSet
		|| (cfLate && (gCfMode != CF_HEAL))) {
		if (gCfMode != CF_NONE)
			CfFree(u, CF_NONE, cfLate ? "timeout" : "off");
		return false;
	}
	const AIFloat3 cfHere = u.GetPos(ai.frame);
	const float cfHp = u.GetHealthPercent();
	const float cfOut = ai.GetTunable("apex_com_front_hp_out", TUNE_COM_FRONT_HP_OUT);
	const float cfBack = ai.GetTunable("apex_com_front_hp_back", TUNE_COM_FRONT_HP_BACK);
	if (CfHolds(u)) {   // a job handed to him while script-free is taken back off him
		IUnitTask@ cfHas = u.task;
		if ((cfHas !is null) && (int(cfHas.GetType()) != int(Task::Type::IDLE)))
			cfHas.RemoveUnit(u);
	}
	if (gCfMode == CF_HEAL) {
		const float cfHomeD = cfHere.distance2D(Builder::gHomePos);
		if ((cfHomeD <= 300.f) && (gCfHomeAt < 0))
			gCfHomeAt = ai.frame;
		// review 113: a retreat from danger or a crowd lasts 30 s at least, and he waits 60 s before walking out again
		const bool cfMinDone = !gCfHealDanger || (ai.frame - gCfAt >= 30 * SECOND);
		if ((cfMinDone && (cfHp >= cfBack)) || cfLate || ((gCfHomeAt >= 0) && (ai.frame - gCfHomeAt > 120 * SECOND))
			|| (ai.frame - gCfAt > 240 * SECOND)) {
			if (gCfHealDanger)
				gCfGoAt = ai.frame + 60 * SECOND;
			CfFree(u, CF_NONE, "back");
			return false;
		}
		if (cfHomeD > 300.f)
			u.CmdMoveTo(Builder::gHomePos);
		return true;
	}
	CfPostRefresh();
	int cfTgt, cfNear;
	AIFloat3 cfTo;
	bool cfDanger;
	const bool cfFound = CfFind(cfHere, cfTgt, cfTo, cfNear, cfDanger);
	const int cfMany = int(ai.GetTunable("apex_com_front_many", TUNE_COM_FRONT_MANY));
	if (gCfMode == CF_NONE) {
		if ((cfHp < cfBack) || (gChMode != CH_NONE) || !gCfPostOk || cfDanger || (cfNear >= cfMany)
			|| (ai.frame < gCfGoAt))
			return false;
		const bool cfTowerUp = (gCfLltAt >= 0) && (ai.frame - gCfLltAt > 45 * SECOND);
		if (!cfTowerUp && (ai.frame < 240 * SECOND))
			return false;
		CfTake(u);
		gCfMode = CF_GO;
		gCfAt = ai.frame;
		++gCfTakeN;
		u.CmdMoveTo(gCfPost);
		CfLog(u, "go", gCfPost);
		return true;
	}
	// Half health, a heavy or their commander near him, or a lot of them: home to heal.
	if ((cfHp < cfOut) || cfDanger || (cfNear >= cfMany)) {
		CfHeal(u, (cfHp < cfOut) ? "heal" : (cfDanger ? "danger" : ("many" + cfNear)));
		return true;
	}
	const float cfEngage = ai.GetTunable("apex_com_front_engage", TUNE_COM_FRONT_ENGAGE);
	const bool cfFoeClose = cfFound && (cfTo.distance2D(cfHere) <= cfEngage);
	if (gCfMode == CF_WORK) {
		if (cfFoeClose) {
			// A tower going up is not dropped for one or two of them: it will shoot them itself.
			IUnitTask@ cfJob = u.task;
			const bool cfGun = (cfJob !is null) && (cfJob.GetType() == Task::Type::BUILDER)
				&& (cfJob.GetBuildType() == Task::BuildType::DEFENCE);
			if (cfGun && (cfNear <= 2))
				return false;
			CfTake(u);
			gCfMode = CF_FIGHT;
			gCfAt = ai.frame;
			gCfTgtDef = cfTgt;
			u.CmdFightTo(cfTo);
			CfLog(u, "fight", cfTo);
			return true;
		}
		// drifted out of the post's leash with nothing to do (review 113: the same radius as ComFar's; once a minute)
		if ((cfHere.distance2D(gCfPost) > 0.5f * BaseR() /* apex-patch (local) 150 */)
			&& (ai.frame >= gCfRegroupAt)) {
			IUnitTask@ cfJob2 = u.task;
			if ((cfJob2 is null) || (int(cfJob2.GetType()) == int(Task::Type::IDLE))) {
				gCfRegroupAt = ai.frame + 60 * SECOND;
				CfTake(u);
				gCfMode = CF_GO;
				gCfAt = ai.frame;
				u.CmdMoveTo(gCfPost);
				CfLog(u, "regroup", gCfPost);
				return true;
			}
		}
		return false;
	}
	if (gCfMode == CF_FIGHT) {
		// review 113: out of the fight only past engage + 200, and not within 6 s of joining it
		const bool cfStillClose = cfFound && (cfTo.distance2D(cfHere) <= cfEngage + 200.f);
		if (!cfStillClose && (ai.frame - gCfAt >= 6 * SECOND)) {
			CfFree(u, CF_WORK, "work");
			return false;
		}
		gCfTgtDef = cfTgt;
		u.CmdFightTo(cfTo);
		return true;
	}
	// CF_GO: fight what meets him on the way; at the post, to work.
	if (cfFoeClose) {
		gCfMode = CF_FIGHT;
		gCfAt = ai.frame;
		gCfTgtDef = cfTgt;
		u.CmdFightTo(cfTo);
		CfLog(u, "fight", cfTo);
		return true;
	}
	if ((cfHere.distance2D(gCfPost) <= 300.f) || (ai.frame - gCfAt > 90 * SECOND)) {
		CfFree(u, CF_WORK, "work");
		return false;
	}
	u.CmdMoveTo(gCfPost);
	return true;
}

void ComDecideTick(CCircuitUnit@ u)
{
	if ((u is null) || (u.circuitDef is null) || !CommRules() || (u.GetHealthPercent() <= 0.f))
		return;
	if (gComTickAt >= 0)
		gComEffF[gComDec] += ai.frame - gComTickAt;
	gComTickAt = ai.frame;
	SmallHardComTick(u);
	const bool shipWas = gShip;
	ComShipAssess(u);
	const bool rushWas = gEfrOn;
	EffigyRushTick(u);
	const bool hot = gCsThreat || (gComDec != COM_WORK) || gShip || gEfrOn;
	if ((gComAssessAt >= 0) && (ai.frame - gComAssessAt < (hot ? SECOND : 5 * SECOND))
		&& (gShip == shipWas) && (gEfrOn == rushWas))
		return;
	gComAssessAt = ai.frame;
	ComAssess(u);
	// The ship's test counts his 2,700 metal as army; his own read of the fight
	// (dps and hp, the base's guns and army with him) is the one that says he dies.
	if (gShip && gCsThreat && (gCsHpAfter <= 0.f)) {
		gShip = false;
		gShipHopeless = true;
		++gShipOverruled;
		if (ai.frame >= gShipOverruledLogAt) {
			gShipOverruledLogAt = ai.frame + 10 * SECOND;
			AiLog("apex: com-ship-hopeless t=" + ai.teamId + " n=" + gShipOverruled
				+ " strCom=" + formatFloat(gShipStrCom, "", 0, 2) + " " + ComSitText());
		}
	}
	if (gShip || (gEfrOn && (gCaVerdict != COM_RETREAT)))
		gCsRule = COM_FIGHT;
	const int dgo = u.DGunOrders();
	if (gCsThreat && gCsDgReady && (gCsNearD >= 0.f) && (gCsNearD <= u.DGunRange())) {
		++gComDgOpp;
		if (dgo == gComDgSeen)
			++gComDgMiss;
	}
	gComDgSeen = dgo;
	// A tower the executor would refuse (interior ground, broke, already
	// covered) is no plan: then the fight is lost and he leaves.
	if (gCsRule == COM_TURRET) {
		const int was = gComDec;
		gComDec = COM_TURRET;
		const bool can = ComSelfGun(u, false) !is null;
		gComDec = was;
		if (!can)
			gCsRule = COM_RETREAT;
	}
	if (gComNextAt < 0)
		gComNextAt = (ai.teamId % 15) * SECOND;
	// Re-decide when the RULE changes (the situation moved), not whenever the
	// decision differs from it: a net that chose otherwise was redrawn every tick
	// until it agreed, and each FIGHT tick between cancelled his build order --
	// 48-156 such redraws in the first 3 min, the commander stuck, 6 buildings.
	string why = "";
	if (gCsRule != gComRuleSeen)
		why = "rule";
	else if (ai.frame >= gComNextAt)
		why = gCsThreat ? "threat" : "clock";
	if (why != "") {
		ComDecide(u, why);
		gComRuleSeen = gCsRule;
		gComNextAt = ai.frame + (gCsThreat ? 3 : 30) * SECOND;
	}
	// In the trap he waits for them: the D-gun fires at what walks into reach, it does not walk out to them.
	if (!CcfStill(u)) {   // apex-patch (local) 200: no job, no work line and no walk-in for a D-gun while the guard holds him quiet
		u.SetDGunClose(((gComDec == COM_FIGHT) && !gShip) || ((gComDec == COM_WORK) && !gCsThreat));
		ComEnforce(u);
	}
	if (ai.frame >= gComStatAt) {
		gComStatAt = ai.frame + 60 * SECOND;
		string cn = "", rn = "", en = "";
		for (int o = 0; o < COM_N; ++o) {
			cn += ((o == 0) ? "" : "/") + gComChosenN[o];
			rn += ((o == 0) ? "" : "/") + gComRuleN[o];
			en += ((o == 0) ? "" : "/") + (gComEffF[o] / SECOND);
		}
		AiLog(Factory::T() + "apex: comstat t=" + ai.teamId + " dec=" + gComDecN
			+ " chosen(W/F/T/R)=" + cn + " rule=" + rn + " effSec=" + en
			+ " withdraw=" + gComWithdrawN + " step=" + gComStepN + " outrun=" + gCsOutrun + " calledOff=" + gComRetCancelN + " drop=" + gComDropN + " explored=" + gComExpN
			+ " turret=" + gComTurN + " turretGunUp=" + gComTurHeld
			+ " dgunOrders=" + u.DGunOrders() + " dgOpp=" + gComDgOpp + " dgMiss=" + gComDgMiss
			+ " cower=" + gComCowerN + " stood=" + gComStandN + " ship=" + gShipN + "/" + gShipSec + " trap=" + gComTrapN
			+ " hp=" + int(gCsHp * 100.f) + " now=" + ComOptName(gComDec)
			+ " us avg=" + ((gComDecN > 0) ? int(gComUsSum / double(gComDecN)) : 0)
			+ " max=" + int(gComUsMax));
	}
}

// His job against the decision. A held job is never re-elected, so a
// withdrawal or a fight is ASSIGNED here (RemoveUnit on the idle task orphans
// him); a tower needs the election, so the builder job in its way is let go.
void ComEnforce(CCircuitUnit@ u)
{
	gComArmor = u.circuitDef.GetArmorType();
	// Damage with no group on him is a turret, artillery or a mine: the engine's line is what gets him out of it.
	const float hpNow = u.GetHealthPercent();
	if (hpNow < gComLineHp - 0.001f)
		gComLineHurtAt = ai.frame;
	gComLineHp = hpNow;
	const bool hurt = (ai.frame - gComLineHurtAt < 10 * SECOND);
	ComWorkLine(u, ((gComDec == COM_WORK) && !gCsThreat && !hurt) || (gComDec == COM_FIGHT));
	if (ai.frame - gComDropAt < 3 * SECOND)
		return;
	IUnitTask@ t = u.task;
	const int ty = (t is null) ? -1 : int(t.GetType());
	const int bt = (ty == int(Task::Type::BUILDER)) ? int(t.GetBuildType()) : -1;
	if ((gComDec == COM_RETREAT) || (gComDec == COM_FIGHT)) {
		// The engine's own retreat (he is hurt) heals him; overriding it each
		// time it re-arms on damage left him standing between the two. Not
		// while the base goes down: his retreat line is 0 then, so it cannot re-arm.
		const bool ship = gShip && (gComDec == COM_FIGHT);
		if ((ty == int(Task::Type::RETREAT)) && !ship && !(gEfrOn && (gComDec == COM_FIGHT)))
			return;
		// a fight lets work within his reach go on; with the base going down, a gun only
		if ((gComDec == COM_FIGHT) && (bt >= 0) && (bt != int(Task::BuildType::PATROL))
			&& (!ship || (bt == int(Task::BuildType::DEFENCE)))
			&& (t.GetBuildPos().distance2D(gCsHere) <= u.circuitDef.GetBuildDistance() + 100.f))
			return;
		IUnitTask@ pt = ComDecisionTask(u);
		if ((pt is null) || (pt is t))
			return;
		gComDropAt = ai.frame;
		++gComDropN;
		aiBuilderMgr.AssignTask(u, pt);
	} else if (gComDec == COM_TURRET) {
		if ((bt < 0) || (bt == int(Task::BuildType::DEFENCE)) || (ComSelfGun(u, false) is null))
			return;
		gComDropAt = ai.frame;
		++gComDropN;
		t.RemoveUnit(u);
	} else if ((gComDec == COM_WORK) && (ty == int(Task::Type::RETREAT)) && !gCsThreat && !hurt) {
		// THE ENGINE'S RETREAT ENDS ONLY ON HEALTH (RetreatTask.cpp). With no threat on him and nothing hurting him
		// the wait buys nothing: 11-27 Battle Blitz, he stood at 0.36-0.80 from minute 5 to the end, and there only
		// he builds a factory. He mends as well while he works.
		gComDropAt = ai.frame;
		++gComDropN;
		t.RemoveUnit(u);
	} else {
		return;
	}
	gComGuardEnd = "drop";
	AiLog(Factory::T() + "apex: com-drop t=" + ai.teamId + " for=" + ComOptName(gComDec)
		+ " task=" + ty + "/" + bt
		+ " at=" + int(gCsHere.x) + "," + int(gCsHere.z) + " hp=" + int(gCsHp * 100.f));
}

// Away from them when the back of the base is no refuge: the step of 8 that
// puts the most ground between him and the nearest of them, the least
// enemy influence breaking ties.
// Inside the map is not ground: on a space or island map the point away from
// them is void, and he stood at the edge walking into it (his 10-17, SD-129).
int gComVoidN = 0;
bool ComWalks(CCircuitUnit@ u, const AIFloat3& in from, const AIFloat3& in to)
{
	if (!OnMap(to))
		return false;
	if (ai.CanDefReachAt(Catalog::Def(int(u.circuitDef.id)), from, to, 0.f))
		return true;
	++gComVoidN;
	return false;
}

AIFloat3 ComEvadePos(CCircuitUnit@ u, const AIFloat3& in here)
{
	AIFloat3 best = here;
	float bestScore = -1e9f;
	const float step = HERE_R;
	for (int k = 0; k < 8; ++k) {
		const float a = float(k) * 0.7853981634f;
		AIFloat3 p(here.x + cos(a) * step, here.y, here.z + sin(a) * step);
		if (!ComWalks(u, here, p))
			continue;
		const float sc = p.distance2D(gCsFoeAt) - ai.GetEnemyInflAt(p);
		if (sc > bestScore) {
			bestScore = sc;
			best = p;
		}
	}
	return best;
}

// What CommanderSafety hands him under the decision; null = no override.
int gComRetLogAt = 0;
int gComEvadeN = 0;
AIFloat3 gComRetTo(-1.f, 0.f, -1.f);   // where the retreat in force is going
int gComWorkVotes = 0;   // consecutive WORK verdicts while another decision is in force
int gComRetKeptN = 0;   // RETREAT kept the engine's own retreat task
int gComTrapN = 0;      // step-in fights held as a standing trap
IUnitTask@ ComDecisionTask(CCircuitUnit@ u)
{
	if (gComDec == COM_RETREAT) {
		const AIFloat3 here = u.GetPos(ai.frame);
		AIFloat3 to = (!gCsThreat && OnMap(gComRetTo)) ? gComRetTo : gCsSafe;   // a held retreat keeps its goal
		// 99z: sent home by the leash, he goes home, not to the back corner that is itself past the leash
		// (red's commanders sat 3,000 out at full health for 40 minutes), unless home is worse for him.
		bool cfHome = false;
		if (gCsThreat && gCsFarRet && (ai.GetTunable("apex_com_far_home", TUNE_COM_FAR_HOME) > 0.f)
			&& Builder::gHomeSet && OnMap(Builder::gHomePos)
			&& (ai.GetUnitThreatAt(u, Builder::gHomePos) <= ai.GetUnitThreatAt(u, here)))
		{
			to = Builder::gHomePos;
			cfHome = true;
		}
		bool evade = false;
		if (!OnMap(to) || (here.distance2D(to) <= u.circuitDef.GetBuildDistance())) {
			// At the back of the base and still losing: step away from them
			// once they are in reach.
			if (!gCsThreat || !OnMap(gCsFoeAt) || (gCsArrive > gCsTowerS) || cfHome)
				return null;
			to = ComEvadePos(u, here);
			if (to.distance2D(here) < 1.f)
				return null;
			evade = true;
		}
		IUnitTask@ held = u.task;
		if ((held !is null) && (held.GetType() == Task::Type::BUILDER)
			&& (held.GetBuildType() == Task::BuildType::PATROL)
			&& (held.GetBuildPos().distance2D(to) < 300.f))
			return held;
		// Already on the engine's own retreat (hurt, going for repair): that is a
		// retreat too, and replacing it each election fights it.
		if ((held !is null) && (held.GetType() == Task::Type::RETREAT)) {
			++gComRetKeptN;
			return held;
		}
		const float spd = (Catalog::gSpeed[int(u.circuitDef.id)] > 1.f) ? Catalog::gSpeed[int(u.circuitDef.id)] : 1.f;
		const int dwell = int((here.distance2D(to) / spd + 10.f) * SECOND);
		IUnitTask@ pt = aiBuilderMgr.Enqueue(TaskB::Move(Task::Priority::HIGH, to, dwell));
		gComRetTo = to;
		if (evade)
			++gComEvadeN;
		if ((pt !is null) && (ai.frame >= gComRetLogAt)) {
			gComRetLogAt = ai.frame + 10 * SECOND;
			float gd = 0.f, gh = 0.f;
			ComGunAt(to, gd, gh);
			AiLog(Factory::T() + "apex: com-retreat t=" + ai.teamId + (evade ? " evade" : "")
				+ " to=" + int(to.x) + "," + int(to.z)
				+ " d=" + int(here.distance2D(to)) + " gunDps=" + int(gd) + " evades=" + gComEvadeN + " keptRetreat=" + gComRetKeptN
				+ " voids=" + gComVoidN + " home=" + (cfHome ? 1 : 0));
		}
		return pt;
	}
	if (gComDec == COM_FIGHT) {
		IUnitTask@ held = u.task;
		const bool onPatrol = (held !is null) && (held.GetType() == Task::Type::BUILDER)
			&& (held.GetBuildType() == Task::BuildType::PATROL);
		// Close only on what he can catch; a raider comes to him, so a walk still
		// carrying him off on the last withdrawal becomes a stand.
		// The base's attackers are on our ground and busy with it: no chase.
		const bool ship = gShip && OnMap(gShipAt);
		const bool rush = gEfrOn && !gShip && OnMap(gEfrAt);   // comrush.as: the effigy pays for his death there
		const bool close = rush || ship || (gCsThreat && OnMap(gCsFoeAt)
			&& (gCsFoeSpd <= Catalog::gSpeed[int(u.circuitDef.id)]) && !ComFar(gCsFoeAt));
		const bool leaving = !close && onPatrol && OnMap(gComRetTo)
			&& (held.GetBuildPos().distance2D(gComRetTo) < 300.f);
		if (ship && Builder::gHomeSet) {
			// THE TRAP (his 10-12): stand cloaked on their way into the base -- standing, the cloak is cheap --
			// and let them walk into the D-gun. A patrol to them walked him in uncloaked, laser first.
			AIFloat3 toHome = Builder::gHomePos - gShipAt;
			toHome.SafeNormalize2D();
			AIFloat3 trap = gShipAt + toHome * (u.DGunRange() * 0.9f);
			if (!ComWalks(u, gCsHere, trap) || (gCsHere.distance2D(gShipAt) <= gShipAt.distance2D(trap) + 100.f))
				trap = gCsHere;   // already on their path, inside reach: hold here
			if ((held !is null) && (held.GetType() == Task::Type::BUILDER)
				&& (held.GetBuildType() == Task::BuildType::PATROL) && (held.GetBuildPos().distance2D(trap) < 150.f))
				return held;
			IUnitTask@ pt = aiBuilderMgr.Enqueue(TaskB::Move(Task::Priority::HIGH, trap, 15 * SECOND));
			if (pt !is null) {
				gCommEngageAt = ai.frame;
				++gComTrapN;
				gComRetTo = AIFloat3(-1.f, 0.f, -1.f);
				return pt;
			}
		}
		if (close || leaving) {
			const AIFloat3 at = rush ? gEfrAt : (close ? gCsFoeAt : gCsHere);
			if (close && onPatrol && (held.GetBuildPos().distance2D(at) < 300.f))
				return held;
			// A move, not a patrol: a patrolling builder repairs whatever is in reach, which
			// uncloaks him beside them (his 10-14). The move task carries the D-gun just the same.
			IUnitTask@ pt = aiBuilderMgr.Enqueue(TaskB::Move(Task::Priority::HIGH, at, 15 * SECOND));
			if (pt !is null) {
				if (close)
					gCommEngageAt = ai.frame;
				else
					++gComStandN;
				gComRetTo = AIFloat3(-1.f, 0.f, -1.f);
				return pt;
			}
		}
	}
	return null;
}

// A claim at `pos` asks what can catch him there before he is back under guns.
float ComClaimHpAfter(CCircuitUnit@ u, const AIFloat3& in pos, bool& out heavy)
{
	heavy = false;
	const int cd = int(u.circuitDef.id);
	const float spd = (Catalog::gSpeed[cd] > 1.f) ? Catalog::gSpeed[cd] : 1.f;
	ComTowersFill();
	float back = Builder::gHomeSet ? pos.distance2D(Builder::gHomePos) : 0.f;
	for (uint i = 0; i < gCdTwPos.length(); ++i) {
		const float d = pos.distance2D(gCdTwPos[i]) - gCdTwRng[i];
		if (d < back)
			back = (d > 0.f) ? d : 0.f;
	}
	const float tBack = back / spd;
	const float hp = u.GetHealthPercent();
	float fHp = 0.f, fDps = 0.f, vmax = 0.f;
	int n = 0, nk = 0;
	for (uint i = 0; i < gCrGp.length(); ++i) {
		const float dd = gCrGp[i].distance2D(pos);
		const float arr = (gCrSpd[i] > 0.f) ? ((dd > gCrRng[i]) ? (dd - gCrRng[i]) / gCrSpd[i] : 0.f)
				: ((dd <= gCrRng[i]) ? 0.f : 1e9f);
		if (arr > tBack)
			continue;
		if (gCrHeavy[i])
			heavy = true;
		fHp += gCrHp[i];
		fDps += gCrDps[i];
		n += gCrN[i];
		nk += gCrNk[i];
		if (gCrSpd[i] > vmax)
			vmax = gCrSpd[i];
	}
	{
		AIFloat3 cAt;
		int cDef = 0;
		const float cw = SmallHardComPrior(cAt, cDef);
		if (cw > 0.f) {
			const float dd = cAt.distance2D(pos);
			const float rg = Catalog::gLandRange[cDef], cs = Catalog::gSpeed[cDef];
			const float arr = (cs > 0.f) ? ((dd > rg) ? (dd - rg) / cs : 0.f) : 1e9f;
			if (arr <= tBack) {
				fHp += cw * Catalog::gHealth[cDef];
				fDps += cw * Catalog::gSurfDps[cDef];
				++n;
				++nk;
				if (cs > vmax)
					vmax = cs;
				SmallHardNoteComPriced();
			}
		}
	}
	if (n <= 0)
		return hp;
	float gd = 0.f, gh = 0.f, s = 0.f;
	ComGunAt(pos, gd, gh);
	ComFightHpAfter(hp, Catalog::gHealth[cd], Catalog::gSurfDps[cd], gd, gh, fDps, fHp, 0.f, n, s);
	const float kills = ComDGunKills(u, s, vmax, 12.f, nk);
	return ComFightHpAfter(hp, Catalog::gHealth[cd], Catalog::gSurfDps[cd], gd, gh, fDps, fHp, kills, n, s);
}

// Called where COMMANDER LOST is logged: what the assessment said last.
void ComDeathNote()
{
	if (gComLineDef !is null) {
		gComLineDef.SetRetreat(gComLineWas);
		@gComLineDef = null;
	}
	if (gShipDef !is null) {
		gShipDef.SetRetreat(gShipRetWas);
		@gShipDef = null;
	}
	gShip = false;
	AiLog(Factory::T() + "apex: com-death t=" + ai.teamId + " dec=" + ComOptName(gComDec)
		+ " decAgo=" + ((ai.frame - gComDecAt) / SECOND) + "s rule=" + ComOptName(gCsRule)
		+ " home=" + int(gCsHomeD) + " job=" + gCsJob + " withdraw=" + gComWithdrawN
		+ " " + ComSitText());
}

// THE COMMANDER UNDER STRIKE AIR (TUNE_COM_AIR; his 10-17: "commander retreats when he feels genuinely
// threatened to dying, if it is air he can maybe make AA"). The ground fight never counts fliers, and he
// cannot shoot them: he is in danger only when the strike air that reaches him inside the horizon kills
// him before our AA standing at him kills it. Then a tower of his own that is up in time and turns it is
// built where he stands; else he leaves.
int gCaOn = -1;
bool ComAirOn()
{
	if (gCaOn < 0)
		gCaOn = (ai.GetTunable("apex_com_air", TUNE_COM_AIR) > 0.f) ? 1 : 0;
	return gCaOn > 0;
}
array<int> gCaAADefs;
bool gCaAADefsAt = false;
int gCaVerdict = -1;
CCircuitDef@ gCaTower = null;
float gCaDps = 0.f, gCaHp = 0.f, gCaAA = 0.f, gCaTDie = 0.f, gCaTKill = 0.f;
int gCaThreatN = 0, gCaTurretN = 0, gCaRetreatN = 0, gCaSafeN = 0, gCaLogAt = 0;
const float COM_AIR_TAU = 3.f;   // seconds the health-loss rate is smoothed over: the decision's own 1 s clock x 3 ticks
float gCaHpPrev = 0.f, gCaLoss = 0.f;
int gCaHpAt = -1;

float ComAAAt(const AIFloat3& in at)
{
	if (!gCaAADefsAt) {
		gCaAADefsAt = true;
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (!Catalog::gAvailable[d] || Catalog::gFlyer[d] || (Air::NaAirDps(d) <= 0.f) || (Catalog::gAirRange[d] <= 1.f))
				continue;
			if ((!Catalog::gMobile[d] && (ProtClassOf(d) == PROT_AA)) || AatGroundAADef(d))
				gCaAADefs.insertLast(d);
		}
	}
	float dps = 0.f;
	for (uint i = 0; i < gCaAADefs.length(); ++i) {
		const int d = gCaAADefs[i];
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(Catalog::Def(d), at, Catalog::gAirRange[d]);
		if (us !is null)
			dps += float(us.length()) * Air::NaAirDps(d);
	}
	return dps;
}

void ComAirAssess(CCircuitUnit@ u, const AIFloat3& in here, float hpMax)
{
	gCaVerdict = -1;
	@gCaTower = null;
	gCaDps = 0.f; gCaHp = 0.f; gCaAA = 0.f; gCaTDie = 0.f; gCaTKill = 0.f;
	if (!ComAirOn())
		return;
	const int nG = aiEnemyMgr.GetEnemyGroupCount();
	for (int gi = 0; gi < nG; ++gi) {
		const AIFloat3 gp = aiEnemyMgr.GetEnemyGroupPos(gi);
		if (!OnMap(gp))
			continue;
		float dps = 0.f, hp = 0.f, vmax = 0.f;
		const int nU = aiEnemyMgr.GetEnemyGroupUnitCount(gi);
		for (int k = 0; k < nU; ++k) {
			const int d = aiEnemyMgr.GetEnemyGroupUnitDef(gi, k);
			if (!Catalog::ValidId(d) || !Catalog::gFlyer[d] || Catalog::gBuilder[d] || (Catalog::gSurfDps[d] <= 0.f))
				continue;
			dps += ComFoeDps(d);
			hp += Catalog::gHealth[d];
			if (Catalog::gSpeed[d] > vmax)
				vmax = Catalog::gSpeed[d];
		}
		if ((dps <= 0.f) || (vmax <= 0.f))
			continue;
		const float dd = gp.distance2D(here);
		const float rng = GroupMobileReach(gi, true);
		const AIFloat3 vv = aiEnemyMgr.GetEnemyGroupVelVec(gi);
		AIFloat3 toMe = here - gp;
		toMe.SafeNormalize2D();
		const float arr = (dd > rng) ? (dd - rng) / vmax : 0.f;
		if (((vv.x * toMe.x + vv.z * toMe.z) < -1.f) && (arr > 0.f))
			continue;
		if (arr > gCsHorizon)
			continue;
		gCaDps += dps;
		gCaHp += hp;
	}
	// Genuinely threatened is health actually falling with their strike air on him: a few planes passing
	// read 40 s to death at full health and pulled four commanders off work at 4.5 min (s144, all lost).
	const float hpAbs = gCsHp * hpMax;
	float lossRate = 0.f;
	if ((gCaHpAt >= 0) && (ai.frame > gCaHpAt)) {
		const float dt = float(ai.frame - gCaHpAt) / float(SECOND);
		const float drop = (gCaHpPrev - hpAbs) / dt;
		const float k = (dt < COM_AIR_TAU) ? dt / COM_AIR_TAU : 1.f;
		gCaLoss += (((drop > 0.f) ? drop : 0.f) - gCaLoss) * k;
	}
	gCaHpPrev = hpAbs;
	gCaHpAt = ai.frame;
	lossRate = gCaLoss;
	if ((gCaDps <= 0.f) || (lossRate <= 0.f))
		return;
	++gCaThreatN;
	gCaAA = ComAAAt(here);
	gCaTDie = hpAbs / lossRate;
	gCaTKill = (gCaAA > 0.f) ? gCaHp / gCaAA : 1e9f;
	if (gCaTKill <= gCaTDie) {
		++gCaSafeN;
		return;
	}
	const float bp = Catalog::gBuildPower[int(u.circuitDef.id)];
	const array<int>@ opts = Catalog::BuildsOf(int(u.circuitDef.id));
	float bestEnd = gCaTDie;
	for (uint i = 0; (bp > 0.f) && (opts !is null) && (i < opts.length()); ++i) {
		const int d = opts[i];
		if (!Catalog::ValidId(d) || Catalog::gMobile[d] || (ProtClassOf(d) != PROT_AA) || (Air::NaAirDps(d) <= 0.f)
			|| Catalog::gFloater[d] || !ai.CanBeBuiltAt(Catalog::Def(d), here))
			continue;
		const float tb = Catalog::gBuildTime[d] / bp;
		if ((Catalog::gCostM[d] > Eco::MCur() + Eco::MInc() * tb) || (Catalog::gCostE[d] > Eco::ECur() + Eco::EInc() * tb))
			continue;
		const float end = tb + gCaHp / (gCaAA + Air::NaAirDps(d));
		if (end < bestEnd) {
			bestEnd = end;
			@gCaTower = Catalog::Def(d);
		}
	}
	if (gCaTower !is null) {
		gCaVerdict = COM_TURRET;
		++gCaTurretN;
	} else {
		gCaVerdict = COM_RETREAT;
		++gCaRetreatN;
	}
	if (ai.frame >= gCaLogAt) {
		gCaLogAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: com-air t=" + ai.teamId + " verdict=" + ComOptName(gCaVerdict)
			+ " airDps=" + int(gCaDps) + " airHp=" + int(gCaHp) + " ourAA=" + int(gCaAA)
			+ " tDie=" + formatFloat(gCaTDie, "", 0, 1) + " tKill=" + formatFloat(gCaTKill, "", 0, 1)
			+ " tower=" + ((gCaTower is null) ? "-" : gCaTower.GetName())
			+ " n=" + gCaThreatN + " safe=" + gCaSafeN + " turret=" + gCaTurretN + " retreat=" + gCaRetreatN);
	}
}

// Overrides the ground rule only to save him: a retreat stands, a tower replaces work or a fight.
void ComAirApply()
{
	if (gCaVerdict == COM_RETREAT)
		gCsRule = COM_RETREAT;
	else if ((gCaVerdict == COM_TURRET) && (gCsRule != COM_RETREAT))
		gCsRule = COM_TURRET;
}

bool ComAirTurret() { return (gCaVerdict == COM_TURRET) && (gCaTower !is null); }

Want@ ComAirGun(CCircuitUnit@ unit)
{
	if (!ComAirTurret())
		return null;
	const AIFloat3 site = ComGunAnchor(unit.GetPos(ai.frame));
	if (!OnMap(site))
		return null;
	const int d = int(gCaTower.id);
	Want@ cw = Want();
	cw.kind = WK_AIRDEF;
	cw.spotId = PROT_AA;
	@cw.def = gCaTower;
	cw.pos = site;
	ValueOf(d, 1.f, 0.f, Catalog::gBuildPower[int(unit.circuitDef.id)], cw);
	return cw;
}

}  // namespace Market
