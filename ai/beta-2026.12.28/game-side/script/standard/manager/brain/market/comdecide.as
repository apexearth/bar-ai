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

// WHAT A GROUP ON OUR BUILDINGS COSTS WHILE HE WORKS (his 12-21: one raider took the lab while he built beside it): he
// weighed only what comes for him, so a group busy on the lab, a solar line or his forward extractor never entered it.
// Staying loses what stands in its reach, at the share it beats the guns there; going costs his hand time out, through
// the fight and back. He goes where he wins the fight and the first is the larger.
bool gCsDefend = false;
AIFloat3 gCsDefAt(-1.f, 0.f, -1.f);
float gCsDefLost = 0.f, gCsDefCost = 0.f;
int gCsDefN = 0, gCsDefLogAt = -999999;
void ComDefendPick(CCircuitUnit@ u, const AIFloat3& in here, float hpMax)
{
	gCsDefend = false;
	const int cd = int(u.circuitDef.id);
	const float spd = (Catalog::gSpeed[cd] > 1.f) ? Catalog::gSpeed[cd] : 1.f;
	const float rate = WalkRateWith(Catalog::gBuildPower[cd], Wage());
	float bestNet = 0.f, topLost = -1.f, topCost = 0.f, topD = 0.f;
	int seen = 0, staked = 0, lose = 0;
	const int nG = aiEnemyMgr.GetEnemyGroupCount();
	array<AIFloat3> aP;
	array<float> aDps, aHp, aRg;
	array<int> aN, aTier;
	for (int gi = 0; gi < nG; ++gi) {
		const AIFloat3 gp = aiEnemyMgr.GetEnemyGroupPos(gi);
		if (!OnMap(gp))
			continue;
		float dps = 0.f, hpS = 0.f;
		int n = 0, tier = 0;
		const int nU = aiEnemyMgr.GetEnemyGroupUnitCount(gi);
		for (int k = 0; k < nU; ++k) {
			const int d = aiEnemyMgr.GetEnemyGroupUnitDef(gi, k);
			if (!Catalog::ValidId(d) || !Catalog::gMobile[d] || Catalog::gFlyer[d]
				|| (Catalog::gSurfT[d] <= 0.f) || (Catalog::gSurfDps[d] <= 0.f))
				continue;
			++n;
			dps += ComFoeDps(d);
			hpS += Catalog::gHealth[d];
			const int t = DefTier(d);
			if (t > tier)
				tier = t;
		}
		if ((n == 0) || (dps <= 0.f))
			continue;
		aP.insertLast(gp);
		aDps.insertLast(dps);
		aHp.insertLast(hpS);
		aRg.insertLast(GroupMobileReach(gi, false) + 64.f);
		aN.insertLast(n);
		aTier.insertLast(tier);
	}
	// THE FIGHT AT THE PLACE HE WALKS TO IS EVERYTHING THAT REACHES IT: the other groups standing in reach of it and
	// their guns there. Priced against the one group on our buildings, he walked 1,500 to five raiders, met their
	// commander and two light towers beside them and died twelve seconds after arriving (4v4 Comet, 12-26).
	for (uint i = 0; i < aP.length(); ++i) {
		const AIFloat3 gp = aP[i];
		const float stake = StakeAt(gp, aRg[i]);
		float dps = 0.f, hpS = 0.f;
		int n = 0, tier = 0;
		for (uint j = 0; j < aP.length(); ++j) {
			if ((j != i) && (aP[j].distance2D(gp) > aRg[j]))
				continue;
			dps += aDps[j];
			hpS += aHp[j];
			n += aN[j];
			if (aTier[j] > tier)
				tier = aTier[j];
		}
		++seen;
		if (stake <= 0.f)
			continue;
		++staked;
		float gd = 0.f, gh = 0.f;
		ComGunAt(gp, gd, gh);
		const float tGuns = (gd > 0.f) ? (aHp[i] / gd) : 1e6f;
		const float tFoe = (gh > 0.f) ? (gh / aDps[i]) : 0.f;
		const float lost = stake * tGuns / (tGuns + tFoe);
		float secs = 0.f;
		float after = ComFightHpAfter(gCsHp, hpMax, gCsMyDps, gd, gh, dps, hpS, 0.f, n, secs);
		if (hpMax > 0.f)
			after -= ai.GetEnemyStaticDpsAt(gp, gComArmor) / hpMax * secs;
		if ((after <= 0.f) || (after < ComBar(u, gCsHp, tier))) {
			++lose;
			continue;
		}
		const float cost = (2.f * here.distance2D(gp) / spd + secs) * rate;
		if ((topLost < 0.f) || (lost - cost > topLost - topCost)) {
			topLost = lost;
			topCost = cost;
			topD = here.distance2D(gp);
		}
		if (lost - cost > bestNet) {
			bestNet = lost - cost;
			gCsDefend = true;
			gCsDefAt = gp;
			gCsDefLost = lost;
			gCsDefCost = cost;
		}
	}
	if ((staked > 0) && (ai.frame - gCsDefDbgAt >= 30 * SECOND)) {
		gCsDefDbgAt = ai.frame;
		AiLog(Factory::T() + "apex: com-defend-top t=" + ai.teamId + " groups=" + seen + " onStake=" + staked + " lose=" + lose
			+ " lost=" + int(topLost) + " cost=" + int(topCost) + " d=" + int(topD) + " rate=" + formatFloat(rate, "", 0, 2)
			+ " go=" + (gCsDefend ? 1 : 0));
	}
}
int gCsDefDbgAt = -999999;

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
float gCsStaticDps = 0.f;
float gCsMeetDps = 0.f;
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
float gCsHurtRate = 0.f;  // health share lost per second to what we cannot see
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

// WHAT LEFT HIS SIGHT HAS NOT LEFT (his 12-16: the commander does not keep himself safe). The engine drops an enemy
// from its groups once it is out of sight, and a Fatboy outranges what he sees: three of them sent him home at minute
// 26.9, left his sight, he went back to work, and their shells he could not see took him to 28% and killed him on the
// walk out (9 of 12 commander deaths in 59 games were at home, to Fatboys, Snipers and heavies). A dangerous group he
// saw stays in his reckoning at its last position, closing at its own speed, for as long as his walk to safety took
// when it was last seen; seen again, the sighting replaces it.
array<AIFloat3> gComMemPos;
array<int> gComMemAt, gComMemTier, gComMemN, gComMemNc;
array<float> gComMemHp, gComMemDps, gComMemSpd, gComMemCost, gComMemR, gComMemRg, gComMemLife;
float gComMemKeepS = 10.f;
int gComMemLogAt = 0;
void ComMemKeep(float safeS)
{
	gComMemKeepS = (safeS > 10.f) ? safeS : 10.f;
}
void ComMemAdd(const AIFloat3& in here, array<int>& gi2, array<AIFloat3>& gP, array<float>& gArr, array<float>& gHp,
		array<float>& gDps, array<float>& gSpd, array<float>& gD, array<float>& gApp, array<float>& gCost, array<float>& gR,
		array<float>& gRg, array<int>& gTier, array<int>& gN, array<int>& gNc)
{
	// a remembered group a sighting now stands near is that sighting
	for (int k = int(gComMemPos.length()) - 1; k >= 0; --k) {
		const float span = gComMemSpd[k] * float(ai.frame - gComMemAt[k]) / float(SECOND) + gComMemRg[k];
		bool seen = false;
		for (uint i = 0; (i < gP.length()) && !seen; ++i)
			seen = gP[i].distance2D(gComMemPos[k]) <= span;
		const float age = float(ai.frame - gComMemAt[k]) / float(SECOND);
		if (seen || (age > gComMemLife[k])) {
			gComMemPos.removeAt(k); gComMemAt.removeAt(k); gComMemTier.removeAt(k); gComMemN.removeAt(k); gComMemNc.removeAt(k);
			gComMemHp.removeAt(k); gComMemDps.removeAt(k); gComMemSpd.removeAt(k); gComMemCost.removeAt(k); gComMemR.removeAt(k);
			gComMemRg.removeAt(k); gComMemLife.removeAt(k);
		}
	}
	const uint nSeen = gP.length();
	for (uint k = 0; k < gComMemPos.length(); ++k) {
		const float age = float(ai.frame - gComMemAt[k]) / float(SECOND);
		const float dd = here.distance2D(gComMemPos[k]);
		const float close = dd - gComMemRg[k] - gComMemSpd[k] * age;
		gi2.insertLast(-1);
		gP.insertLast(gComMemPos[k]);
		gArr.insertLast((close > 0.f) ? (close / gComMemSpd[k]) : 0.f);
		gHp.insertLast(gComMemHp[k]);
		gDps.insertLast(gComMemDps[k]);
		gSpd.insertLast(gComMemSpd[k]);
		gD.insertLast(dd);
		gApp.insertLast(gComMemSpd[k]);
		gCost.insertLast(gComMemCost[k]);
		gR.insertLast(gComMemR[k]);
		gRg.insertLast(gComMemRg[k]);
		gTier.insertLast(gComMemTier[k]);
		gN.insertLast(gComMemN[k]);
		gNc.insertLast(gComMemNc[k]);
	}
	// what he sees now is remembered from now
	for (uint i = 0; i < nSeen; ++i) {
		gComMemPos.insertLast(gP[i]); gComMemAt.insertLast(ai.frame); gComMemTier.insertLast(gTier[i]); gComMemN.insertLast(gN[i]);
		gComMemNc.insertLast(gNc[i]); gComMemHp.insertLast(gHp[i]); gComMemDps.insertLast(gDps[i]); gComMemSpd.insertLast(gSpd[i]);
		gComMemCost.insertLast(gCost[i]); gComMemR.insertLast(gR[i]); gComMemRg.insertLast(gRg[i]); gComMemLife.insertLast(gComMemKeepS);
	}
	if ((gP.length() > nSeen) && (ai.frame >= gComMemLogAt)) {
		gComMemLogAt = ai.frame + 5 * SECOND;
		AiLog("apex: com-mem t=" + ai.teamId + " seen=" + nSeen + " remembered=" + (gP.length() - nSeen)
			+ " keepS=" + int(gComMemKeepS));
	}
}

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
	gCsHurtRate = (gCsHurtUnseen && (ai.frame > gCsHpPrevAt)) ? (gCsHpPrev - gCsHp) * float(SECOND) / float(ai.frame - gCsHpPrevAt) : 0.f;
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
	array<AIFloat3> gP;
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
		gP.insertLast(gp);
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
	ComMemAdd(here, gi2, gP, gArr, gHp, gDps, gSpd, gD, gApp, gCost, gR, gRg, gTier, gN, gNc);
	for (uint i = 0; i < gP.length(); ++i) {
		if (gi2[i] >= 0)
			continue;
		allDps += gDps[i];
		allHp += gHp[i];
		allN += gN[i];
		if ((nearAll < 0.f) || (gD[i] < nearAll)) {
			nearAll = gD[i];
			nearAt = gP[i];
		}
	}
	float walk = 0.f;
	gCsSafe = ComSafePoint(here, nearAt, nearAll >= 0.f, u, allDps, allHp, allN, walk);
	ComMemKeep(walk / spd);
	gCsSafeD = walk;
	gCsSafeS = walk / spd;
	gCsHorizon = (gCsSafeS > gCsTowerS) ? gCsSafeS : gCsTowerS;
	ComAirAssess(u, here, hpMax);
	gCsStaticDps = OnMap(here) ? ai.GetEnemyStaticDpsAt(here, gComArmor) : 0.f;
	gCsMeetDps = gCsStaticDps;
	// THEIR GUNS THAT REACH WHERE HE STANDS hurt him every second he stays, in a fight or at a job: the estimate
	// counted mobile units only, so beside two light towers it read a fight won and he stood until a third of his
	// health was left (sdps=241, foe=0, win=1).
	const float gunRate = (hpMax > 0.f) ? (gCsStaticDps / hpMax) : 0.f;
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
		AIFloat3 away = here - gP[i];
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
			gCsFoeAt = gP[i];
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
	// LEAVING GIVES THEM WHAT STANDS HERE: 27 retreats and 33 dropped jobs by one commander in 13 minutes of a 4v4.
	// The bar is the chance the estimate is wrong and he dies; he stays while that chance of losing him is under the
	// chance of keeping what is in their reach, so the bar falls by the share the ground is of the two together.
	const float csStake = StakeAt(here, r), csSelf = Catalog::gCostM[int(u.circuitDef.id)];
	if ((csStake > 0.f) && (csSelf > 0.f) && (ai.GetTunable("apex_com_hold", 1.f) > 0.f))
		gCsBar *= csSelf / (csSelf + csStake);
	gCsWin = true;
	// AN UNSEEN HIT IS PRICED BY ITS RATE (12-21): he leaves when, at the health it is taking per second, staying
	// longer would cost him the walk out above his bar. Any scratch sent him home before -- 3% at 2.4 min, nothing in
	// sight, a forward commander walked back from the line he was building
	gCsHurtUnseen = gCsHurtUnseen && ((gCsHp - gCsBar) <= gCsHurtRate * gCsSafeS);
	if ((gunRate > 0.f) && ((gCsHp - gCsBar) <= gunRate * gCsSafeS))
		gCsHurtUnseen = true;
	ComDefendPick(u, here, hpMax);
	if (!gCsThreat) {
		// Losing health with nothing seen is an attacker under the fog.
		gCsRule = gCsHurtUnseen ? COM_RETREAT : (gCsDefend ? COM_FIGHT : COM_WORK);
		if (gCsDefend && (ai.frame - gCsDefLogAt >= 5 * SECOND)) {
			gCsDefLogAt = ai.frame;
			++gCsDefN;
			AiLog(Factory::T() + "apex: com-defend t=" + ai.teamId + " at=" + int(gCsDefAt.x) + "," + int(gCsDefAt.z)
				+ " d=" + int(here.distance2D(gCsDefAt)) + " lost=" + int(gCsDefLost) + " cost=" + int(gCsDefCost)
				+ " hp=" + int(gCsHp * 100.f) + " n=" + gCsDefN);
		}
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
	// THE FIGHT IS HAD WHERE THE TWO MEET, he walking at his speed and they at theirs, under the guns that reach that
	// place: priced with the guns where he stood when he chose, raiders that stayed beside their light towers on our
	// ground read as a fight won from home, and he walked out under the towers and died.
	if (gCsNearD > 0.f) {
		const float app = (gCsApp > 0.f) ? gCsApp : 0.f;
		AIFloat3 meet = here;
		meet.x += (gCsFoeAt.x - here.x) * spd / (spd + app);
		meet.z += (gCsFoeAt.z - here.z) * spd / (spd + app);
		const float md = OnMap(meet) ? ai.GetEnemyStaticDpsAt(meet, gComArmor) : 0.f;
		if (md > gCsMeetDps)
			gCsMeetDps = md;
	}
	gCsHpAfter -= ((hpMax > 0.f) ? (gCsMeetDps / hpMax) : 0.f) * gCsFightS;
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
			gCsHpTower -= gunRate * s;
		}
	}
	// Home from T2 is where he works; T1 he beats that reaches him out there is
	// fought, never fled (a lone Tick sent him home).
	if (gCsT2 && ComFar(here) && !(gCsWin && (gCsTier <= 1)))
		gCsRule = COM_RETREAT;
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
		+ " unseen=" + (gCsHurtUnseen ? 1 : 0)
		+ " win=" + (gCsWin ? 1 : 0) + " bar=" + int(gCsBar * 100.f) + " air=" + ComOptName(gCaVerdict)
		+ " towersK=" + gCsTowersK + " hpTower=" + int(gCsHpTower * 100.f) + " sdps=" + int(gCsStaticDps)
		+ " mdps=" + int(gCsMeetDps);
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
	u.SetDGunClose(((gComDec == COM_FIGHT) && !gShip) || ((gComDec == COM_WORK) && !gCsThreat));
	ComEnforce(u);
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
		if ((gComDec == COM_FIGHT) && !(gCsDefend && !gCsThreat) && (bt >= 0) && (bt != int(Task::BuildType::PATROL))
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
		AiLog("apex: rm-by comdecide #" + u.id);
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
// THE MOVE HIS DECISION GAVE HIM IS HIS ORDERS, NOT IDLE TIME: read as a free hand, the planner gave him a job
// that the next check dropped, 77-160 times a game for four commanders (his 12-21: pulled in many directions)
IUnitTask@ gComOwnT = null;
bool ComHeld(CCircuitUnit@ u)
{
	return (gComOwnT !is null) && (u.task is gComOwnT) && ((gComDec == COM_RETREAT) || (gComDec == COM_FIGHT));
}
IUnitTask@ ComDecisionTask(CCircuitUnit@ u)
{
	IUnitTask@ t = ComDecisionTaskInner(u);
	if (t !is null)
		@gComOwnT = t;
	return t;
}
IUnitTask@ ComDecisionTaskInner(CCircuitUnit@ u)
{
	if (gComDec == COM_RETREAT) {
		const AIFloat3 here = u.GetPos(ai.frame);
		AIFloat3 to = (!gCsThreat && OnMap(gComRetTo)) ? gComRetTo : gCsSafe;   // a held retreat keeps its goal
		bool evade = false;
		if (!OnMap(to) || (here.distance2D(to) <= u.circuitDef.GetBuildDistance())) {
			// At the back of the base and still losing: step away from them
			// once they are in reach.
			if (!gCsThreat || !OnMap(gCsFoeAt) || (gCsArrive > gCsTowerS))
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
				+ " voids=" + gComVoidN);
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
		const bool onFoe = gCsThreat && OnMap(gCsFoeAt)
			&& (gCsFoeSpd <= Catalog::gSpeed[int(u.circuitDef.id)]) && !ComFar(gCsFoeAt);
		const bool defend = !gCsThreat && gCsDefend && OnMap(gCsDefAt);
		const bool close = rush || ship || onFoe || defend;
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
			const AIFloat3 at = rush ? gEfrAt : (defend ? gCsDefAt : (close ? gCsFoeAt : gCsHere));
			if (close && onPatrol && (held.GetBuildPos().distance2D(at) < 300.f))
				return held;
			// A move, not a patrol: a patrolling builder repairs whatever is in reach, which
			// uncloaks him beside them (his 10-14). The move task carries the D-gun just the same.
			IUnitTask@ pt = aiBuilderMgr.Enqueue(TaskB::Move(Task::Priority::HIGH, at, 15 * SECOND));
			if (pt !is null) {
				AiLog(Factory::T() + "apex: com-move t=" + ai.teamId + " why=" + (rush ? "rush" : (defend ? "defend" : (onFoe ? "foe" : (ship ? "ship" : "stand"))))
					+ " to=" + int(at.x) + "," + int(at.z) + " from=" + int(gCsHere.x) + "," + int(gCsHere.z) + " d=" + int(gCsHere.distance2D(at)));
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
