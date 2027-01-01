namespace Air {

// apex_air_every (docs/tunables.md): every seat's air plant priced by what it yields, the wing launched on the
// planes it has, fighters bought and flown against the enemy air we see.
int gEvOn = -1;
bool EveryOn()
{
	if (gEvOn < 0)
		gEvOn = (ai.GetTunable("apex_air_every", TUNE_AIR_EVERY) > 0.f) ? 1 : 0;
	return gEvOn > 0;
}

// their aircraft as we know them, seen or remembered
int gEvSnapAt = -1000000;
float gEvFoeAirM = 0.f, gEvFoeFtrM = 0.f, gEvFoeStrM = 0.f;
float gEvFoeFtrHp = 0.f, gEvFoeFtrDps = 0.f, gEvFoeStrHp = 0.f, gEvFoeSpd = 0.f;

void EvSnapFoeAir()
{
	if ((gEvSnapAt >= 0) && (ai.frame - gEvSnapAt < 5 * SECOND))
		return;
	gEvSnapAt = ai.frame;
	ai.PublishTeamValue("ftrhave", EvFighterHaveM());
	gEvFoeAirM = 0.f; gEvFoeFtrM = 0.f; gEvFoeStrM = 0.f;
	gEvFoeFtrHp = 0.f; gEvFoeFtrDps = 0.f; gEvFoeStrHp = 0.f;
	float spd = 0.f;
	int n = 0;
	// remembered air (foemem.as, TUNE_FOE_AIR_MEM) when on: every plane identified and not seen dying
	const bool mem = Military::FaOn();
	const int total = mem ? int(Military::FoeAirDefN()) : aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = mem ? Military::FoeAirDefAt(uint(i)) : aiEnemyMgr.GetEnemyUnitDefAt(i);
		if ((d <= 0) || (d > Catalog::gDefCount))
			continue;
		if (!Catalog::gFlyer[d] || !Catalog::gMobile[d] || Catalog::gBuilder[d] || (Catalog::gPower[d] <= 1.f))
			continue;
		int cnt = 1;
		if (mem) {
			cnt = Military::FoeAirCountOf(d);
			if (cnt <= 0)
				continue;
		} else {
			const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
			if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
				continue;
		}
		const float m = Catalog::gCostM[d] * float(cnt);
		gEvFoeAirM += m;
		// A plane is what it can hit: a gunship with one AA launcher (legfort) hits our ground AND our fighters,
		// and read as a fighter alone it hid 57,000 m of strike air (his 10-17 SD-129 game).
		const float a = NaAirDps(d);
		const bool hitsGround = Catalog::gSurfDpsOn ? (Catalog::gSurfDps[d] > 0.f) : (Catalog::gSurfT[d] > 0.01f);
		if (a > 0.f) {
			gEvFoeFtrM += m;
			gEvFoeFtrHp += Catalog::gHealth[d] * float(cnt);
			gEvFoeFtrDps += a * float(cnt);
		}
		if (hitsGround || (a <= 0.f)) {
			gEvFoeStrM += m;
			gEvFoeStrHp += Catalog::gHealth[d] * float(cnt);
		}
		spd += Catalog::gSpeed[d] * float(cnt);
		n += cnt;
	}
	gEvFoeSpd = (n > 0) ? spd / float(n) : 0.f;
}

// Their strike planes' flight from their side to our home: the time our fighters have to kill them.
float EvFoeFlightS()
{
	return EvFoeFlightAt(gEvFoeSpd);
}

float EvFoeFlightAt(float spd)
{
	if (!Builder::gHomeSet || (spd <= 0.f))
		return 0.f;
	const AIFloat3 foe = NaFoe();
	if (!OnMap(foe))
		return 0.f;
	return foe.distance2D(Builder::gHomePos) / spd;
}

// The time our fighters get at their bombers: from where our radar first shows them to the base, not their
// whole flight from home, which only lengthens on a big map.
float EvInterceptS(int f)
{
	return EvInterceptAt(f, gEvFoeSpd);
}

float EvInterceptAt(int f, float spd)
{
	if (spd <= 0.f)
		return 0.f;
	float r = Catalog::gLosR[f];
	const array<int>@ own = Market::OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		if (!Catalog::gMobile[own[i]] && (Catalog::gRadarR[own[i]] > r))
			r = Catalog::gRadarR[own[i]];
	}
	const float t = r / spd;
	const float fl = EvFoeFlightAt(spd);
	return ((fl > 0.f) && (fl < t)) ? fl : t;
}

// apex_air_answer: the fighter metal that kills, inside that time, the strike raid remembered over our own
// ground (the most seen there at once, or one plane that killed ours, over BLEED_TAU). Ours alone, so no
// team share: an ally's raid is its own.
float EvFighterMemM(int f)
{
	return Market::AirAnswerOn() ? EvFighterMemRaw(f) : 0.f;
}

float EvFighterMemRaw(int f)
{
	if ((f <= 0) || (f > Catalog::gDefCount))
		return 0.f;
	const float hp = Market::AatRaidHp();
	const float dps = NaAirDps(f);
	if ((hp <= 0.f) || (dps <= 0.f))
		return 0.f;
	const float tau = EvInterceptAt(f, Market::AatRaidSpd());
	if (tau <= 0.f)
		return 0.f;
	return hp / (tau * dps) * Catalog::gCostM[f];
}

// The metal of fighter f that answers their air: enough to win the square-law fight against their fighters,
// and enough air dps to kill their bombers and gunships inside their flight to us.
float EvFighterWantM(int f)
{
	if ((f <= 0) || (f > Catalog::gDefCount))
		return 0.f;
	EvSnapFoeAir();
	const float hp = Catalog::gHealth[f];
	const float dps = NaAirDps(f);
	const float c = Catalog::gCostM[f];
	if ((hp <= 0.f) || (dps <= 0.f) || (c <= 0.f))
		return 0.f;
	float n = sqrt(gEvFoeFtrHp * gEvFoeFtrDps / (hp * dps));
	const float tau = EvInterceptS(f);
	if ((tau > 0.f) && (gEvFoeStrHp > 0.f)) {
		const float nK = gEvFoeStrHp / (tau * dps);
		if (nK > n)
			n = nK;
	}
	return n * c;
}

float EvFighterHaveM()
{
	float have = FighterMetalHeld();
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd !is null)
			have += float(Brain::PendAnyOf(int(fd.id))) * Catalog::gCostM[int(fd.id)];
	}
	return have;
}

int gFtrTeamOn = -1;
bool FtrTeamOn()
{
	if (gFtrTeamOn < 0)
		gFtrTeamOn = (ai.GetTunable("apex_ftr_team", TUNE_FTR_TEAM) > 0.f) ? 1 : 0;
	return gFtrTeamOn > 0;
}

// the team's fighters, held and ordered: every seat publishes its own (EvSnapFoeAir), ours read live
float TeamFighterHaveM()
{
	float all = EvFighterHaveM();
	array<Id>@ mates = ai.GetTeamIds();
	for (uint i = 0; (mates !is null) && (i < mates.length()); ++i)
		if (int(mates[i]) != ai.teamId)
			all += ai.ReadTeamValue(int(mates[i]), "ftrhave", 0.f);
	return all;
}

float EvFighterShare()
{
	const float team = Military::TeamArmyCost();
	const float mine = aiMilitaryMgr.armyCost;
	return (team > mine && team > 1.f) ? (mine / team) : 1.f;
}

// The production price of one more fighter of def d: the shortfall against their air, over the fill window.
float EveryFighterGainFor(int d, float fillSec)
{
	if (!IsFighterDef(d))
		return 0.f;
	const float have = EvFighterHaveM();
	const float mem = EvFighterMemM(d);
	float owed = mem - have;
	// THE TEAM'S SHORTFALL (his 11-01): each seat answered only its army share, so no seat bought the air plant a
	// whole team's need called for (mirror 4v4s: plant value 12-20 against 326-841, no plant, the side lost to air)
	if (FtrTeamOn()) {
		const float teamOwed = EvFighterWantM(d) - TeamFighterHaveM();
		if (teamOwed > owed)
			owed = teamOwed;
	} else {
		const float shareOwed = EvFighterWantM(d) * EvFighterShare() - have;
		if (shareOwed > owed)
			owed = shareOwed;
	}
	if (owed <= 0.f)
		return 0.f;
	return owed / ((fillSec > 1.f) ? fillSec : 180.f);
}

// An escort is sized to the threat: the fighters that beat the fighters of theirs we know of, none while they have none.
int EvEscortThreatN(int f)
{
	if ((f <= 0) || (f > Catalog::gDefCount))
		return 0;
	EvSnapFoeAir();
	const float hp = Catalog::gHealth[f];
	const float dps = NaAirDps(f);
	if ((hp <= 0.f) || (dps <= 0.f) || (gEvFoeFtrHp <= 0.f))
		return 0;
	return int(ceil(sqrt(gEvFoeFtrHp * gEvFoeFtrDps / (hp * dps))));
}

// The escort the held wing waits for: its own bombers at the wing's ratio, not the wing it might grow into.
int EvEscortWant()
{
	return EvEscortCap((HeldBombers() * AIR_FIGHTERS + AIR_BOMBERS - 1) / AIR_BOMBERS);
}

// The wing's escort at most what their known fighters call for, read for the fighter we would build.
int EvEscortCap(int want)
{
	if (!EveryOn())
		return want;
	CCircuitDef@ fd = (gFighter !is null && Have(gPlant2) > 0) ? gFighter : gFighter1;
	if (fd is null)
		return want;
	const int nT = EvEscortThreatN(int(fd.id));
	return (nT < want) ? nT : want;
}

// A hunt flight launches whole: the fighters at home past the escort go together once they beat the fighters
// of theirs we know of; one finished later waits for the next flight.
int gEvHuntLaunch = 0, gEvHuntHold = 0, gEvHuntN = 0;
string gEvHuntWhy = "-";

int gEvHuntNoAt = -1000000;

bool EvHuntLaunch(CCircuitUnit@ unit)
{
	if (ai.frame - gEvHuntNoAt < SECOND)
		return false;
	gEvHuntNoAt = ai.frame;
	if (aiEnemyMgr.GetEnemyCostFresh(RT::AIR) <= 0.f) {
		gEvHuntWhy = "noair";
		return false;
	}
	EvSnapFoeAir();
	HuntPrune();
	array<CCircuitUnit@> cand;
	cand.insertLast(unit);
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(fd, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			CCircuitUnit@ u = us[k];
			if ((u is null) || (u.id == unit.id) || InWave(u.id) || Covering(u.id)
				|| (FlightOutIdx(u.id) >= 0) || InList(gHunters, u.id))
				continue;
			cand.insertLast(u);
		}
	}
	const int surplus = int(cand.length()) - EvEscortWant();
	if (surplus <= 0) {
		gEvHuntWhy = "escort";
		return false;
	}
	float hp = 0.f, dps = 0.f;
	for (int k = 0; k < surplus; ++k) {
		const int d = int(cand[k].circuitDef.id);
		hp += Catalog::gHealth[d];
		dps += NaAirDps(d);
	}
	if (hp * dps < gEvFoeFtrHp * gEvFoeFtrDps) {
		++gEvHuntHold;
		gEvHuntWhy = "outmatched";
		return false;
	}
	for (int k = 0; k < surplus; ++k)
		gHunters.insertLast(cand[k].id);
	gEvHuntNoAt = -1000000;
	++gEvHuntLaunch;
	gEvHuntN += surplus;
	gEvHuntWhy = "launch";
	AiLog(Factory::T() + "apex: airevery hunt t=" + ai.teamId + " n=" + surplus
		+ " ours=" + int(sqrt(hp * dps)) + " theirs=" + int(sqrt(gEvFoeFtrHp * gEvFoeFtrDps))
		+ " foeAir=" + int(gEvFoeAirM));
	return true;
}

// THE PLANT'S YIELD. What its strike planes net against the AA we know, per bomber or gunship type: the
// smallest wing that finishes the best cell and comes out ahead, priced over the time this plant takes to
// build that wing. Filled on nnair's demand clock.
array<int> gEvPlantDef(2, -1);
array<float> gEvPlantV(2, 0.f);
array<int> gEvPlantN(2, 0);
array<int> gEvPlantUnit(2, -1);

void EvDemandStep(float fillSec)
{
	if (!EveryOn())
		return;
	ResolveDefs();
	const AIFloat3 foe = NaFoe();
	if (!OnMap(foe) || !Builder::gHomeSet)
		return;
	NaSnapEnemy(foe);
	const float r = ai.GetTunable("apex_air_cluster_r", TUNE_AIR_CLUSTER_R);
	gNaKeyD = 0.f;
	array<NaCand@> cs;
	NaCands(r, cs);
	const AIFloat3 from = Builder::gHomePos;
	array<float> pAA;
	if ((gNaPAAAt == ai.frame) && (gNaPAA.length() == cs.length()) && (gNaPAAFrom.distance2D(from) < 1.f)) {
		pAA = gNaPAA;
	} else {
		pAA.resize(cs.length());
		for (uint i = 0; i < cs.length(); ++i)
			pAA[i] = NaPathAA(from, cs[i].at);
	}
	const float fs = (fillSec > 1.f) ? fillSec : 180.f;
	for (int pk = 0; pk < 2; ++pk) {
		CCircuitDef@ pd = (pk == 0) ? gPlant1 : gPlant2;
		gEvPlantDef[pk] = (pd is null) ? -1 : int(pd.id);
		gEvPlantV[pk] = 0.f;
		gEvPlantN[pk] = 0;
		gEvPlantUnit[pk] = -1;
		if (pd is null)
			continue;
		const int plant = int(pd.id);
		const float bp = Catalog::gBuildPower[plant];
		if (bp <= 0.f)
			continue;
		const array<int>@ prods = Catalog::gBuildsList[plant];
		for (uint q = 0; q < prods.length(); ++q) {
			const int d = prods[q];
			if (!Catalog::gAvailable[d] || !(IsBomberDef(d) || IsGunshipDef(d)) || IsAtomicDef(d))
				continue;
			const float spd = Catalog::gSpeed[d];
			if ((spd <= 0.f) || (Catalog::gSurfDps[d] <= 0.f))
				continue;
			const float obs = ObsSurv(d);
			gNaObsDmg = ObsDmg(d);
			gNaObsLost = ObsLost(d);
			gNaVolS = IsBomberDef(d) ? VolSec(d) : 0.f;
			for (uint i = 0; i < cs.length(); ++i) {
				const float flyS = from.distance2D(cs[i].at) / spd;
				const float fAA = NaFighterAA(cs[i].at, flyS);
				for (int nn = 1; nn <= 64; nn *= 2) {
					const float net = NaEval(cs[i], pAA[i], fAA, nn, Catalog::gHealth[d], Catalog::gSurfDps[d],
							Catalog::gCostM[d], spd, flyS, true, obs, null);
					if (net <= 0.f)
						continue;
					const float tWing = float(nn) * Catalog::gBuildTime[d] / bp;
					const float v = net / (tWing + fs);
					if (v > gEvPlantV[pk]) {
						gEvPlantV[pk] = v;
						gEvPlantN[pk] = nn;
						gEvPlantUnit[pk] = d;
					}
					break;
				}
			}
		}
	}
}

float EvPlantStrikeOf(int d)
{
	for (int pk = 0; pk < 2; ++pk) {
		if (gEvPlantDef[pk] == d)
			return gEvPlantV[pk];
	}
	return 0.f;
}

bool EvOwnMakes(bool fighter)
{
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const array<int>@ prods = Catalog::gBuildsList[int(f.circuitDef.id)];
		for (uint q = 0; q < prods.length(); ++q) {
			if (fighter ? IsFighterDef(prods[q]) : IsLookDef(prods[q]))
				return true;
		}
	}
	return false;
}

float gEvYStrike = 0.f, gEvYFtr = 0.f, gEvYLook = 0.f;

// The production half of an air plant's price, m/s: its strike wing's net over the time to build it, less
// what a standing air plant already yields; the fighters it would make against their air while we have no
// plant that makes any; and the look, while nothing we own makes a scout.
float EvPlantProdYield(int d, float fillSec)
{
	ResolveDefs();
	const float fs = (fillSec > 1.f) ? fillSec : 180.f;
	float owned = 0.f;
	if ((gPlant1 !is null) && (Have(gPlant1) > 0))
		owned = EvPlantStrikeOf(int(gPlant1.id));
	if ((gPlant2 !is null) && (Have(gPlant2) > 0) && (EvPlantStrikeOf(int(gPlant2.id)) > owned))
		owned = EvPlantStrikeOf(int(gPlant2.id));
	float strike = EvPlantStrikeOf(d) - owned;
	if (strike < 0.f)
		strike = 0.f;
	const array<int>@ prods = Catalog::gBuildsList[d];
	float ftr = 0.f;
	float look = 0.f;
	const bool ftrOwned = EvOwnMakes(true);
	// what one seat's scout sees the whole team sees: a look a team mate's air plant can fly adds none here (all eight
	// seats had an air plant by minute 9, Supreme Isthmus 8v8 12-28)
	bool lookOwned = EvOwnMakes(false);
	array<Id>@ lookMates = ai.GetTeamIds();
	// ...and the wing and the fighters a team mate's air plant makes in the window are not this plant's: every seat prices
	// the team's one shortfall, and five of five seats read placed an air plant between minute 4.9 and 8.1, one on a
	// fighter yield of 0.85 m/s against 150 metal of their air with two mates' plants standing (Isthmus 8v8 12-28)
	float matePlants = 0.f;
	for (uint i = 0; (lookMates !is null) && (i < lookMates.length()); ++i) {
		if (int(lookMates[i]) == ai.teamId)
			continue;
		const float n = ai.ReadTeamValue(int(lookMates[i]), "airplants", 0.f);
		matePlants += n;
		if (n > 0.f)
			lookOwned = true;
	}
	if ((matePlants > 0.f) && (gPlant1 !is null)) {
		const float mateS = EvPlantStrikeOf(int(gPlant1.id));
		if (mateS > owned) {
			strike = EvPlantStrikeOf(d) - mateS;
			if (strike < 0.f)
				strike = 0.f;
		}
	}
	for (uint q = 0; q < prods.length(); ++q) {
		const int p = prods[q];
		if (!Catalog::gAvailable[p])
			continue;
		if (!ftrOwned && IsFighterDef(p)) {
			float g = EveryFighterGainFor(p, fs);
			if (FtrTeamOn() && (matePlants > 0.f))
				g -= matePlants * Catalog::gCostM[p] / Catalog::BuildSecondsAt(p, Catalog::gBuildPower[d]);
			if (g > ftr)
				ftr = g;
		}
		if (!lookOwned && IsLookDef(p) && (look <= 0.f))
			look = LookWorth() / fs;
	}
	gEvYStrike = strike;
	gEvYFtr = ftr;
	gEvYLook = look;
	return strike + ftr + look;
}

// Where his rulings held an air plant back -- the 1v1 (2026-10-03) and the front seat of a team with a rear
// (2026-10-02) -- the reason was the army: the plant is worth the share of its army target the army holds.
float EvSeatCaution()
{
	AIFloat3 smh;
	const bool front = !IsAirLead() && !Market::gEcoRole && Military::TeamHasSheltered()
		&& (Market::ShelterMate(smh) < 0);
	if (Duel() || front) {
		const float t = Market::ArmyTarget();
		if (t <= 1.f)
			return 1.f;
		const float f = Market::ArmyValue() / t;
		return (f > 1.f) ? 1.f : ((f < 0.f) ? 0.f : f);
	}
	return EvOpeningCaution();
}

// Every other seat (his 12-05: a ground lab and an air plant by minute 4.5 on every seat, every game): the plant is
// worth the share of one fill of the army's spend that the ground army already stands at. Past one fill it reads 1,
// so nothing changes once the army stands. The economy seat and a seat that has seen their aircraft are not held.
float EvOpeningCaution()
{
	// their aircraft seen: the first plant is the answer to them and is not held; a second one is
	if (Market::gEcoRole || Market::EcoOnly()
		|| ((aiEnemyMgr.GetEnemyCostFresh(RT::AIR) > 0.f) && (Market::OwnAirPlants() == 0)))
		return 1.f;
	// Air is worth what the ground lets it be (his 12-05: bombs do not stop a ground army, and anti-air kills planes
	// cheaply): the share of the ground attack that can reach home which home already holds, at any minute.
	const float dr = Military::DangerRatio(Military::DangerHorizonS());
	const float safe = (dr > 1.f) ? (1.f / dr) : 1.f;
	const float own = Market::ArmyValue();
	const float fill = Market::ArmyTargetFull() - own;
	if (fill <= 1.f)
		return safe;
	float f = own / fill;
	f = (f > 1.f) ? 1.f : ((f < 0.f) ? 0.f : f);
	return (f < safe) ? f : safe;
}

// the conHalf's hands term for an air plant: spilled metal is metal short of hands, whatever the gap reads
float EvHandsTerm(float bpGapTerm, float pipe)
{
	const float over = Market::OverflowM() * pipe;
	return (over > bpGapTerm) ? over : bpGapTerm;
}

int gEvTurretAt = -1;
float gEvTurretR = 0.f;
// The air constructor's build power per metal against the best constructor a plant we stand can make.
float EvConEff(int con)
{
	if ((con <= 0) || (Catalog::gCostM[con] <= 0.f))
		return 1.f;
	float best = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const array<int>@ prods = Catalog::gBuildsList[int(f.circuitDef.id)];
		for (uint q = 0; q < prods.length(); ++q) {
			const int p = prods[q];
			if (!Catalog::gAvailable[p] || !Catalog::gMobile[p] || !Catalog::gBuilder[p] || (Catalog::gCostM[p] <= 0.f))
				continue;
			const float r = Catalog::gBuildPower[p] / Catalog::gCostM[p];
			if (r > best)
				best = r;
		}
	}
	// ...and against the cheapest build power of all, a turret our constructors can raise (his 11-05: every spend
	// against what it takes away from -- 7 of 8 seats bought an advanced air plant to spend overflowing metal on air
	// constructors, at about a quarter of a turret's build power per metal before the plant's own bill).
	if (gEvTurretAt != ai.frame) {
		gEvTurretAt = ai.frame;
		gEvTurretR = 0.f;
		const array<int>@ own = Market::OwnedDefs();
		for (uint ci = 0; ci < own.length(); ++ci) {
			const int hd = own[ci];
			if ((Market::gOwnCount[hd] <= 0) || !Catalog::gMobile[hd] || !Catalog::gBuilder[hd])
				continue;
			const array<int>@ opts = Catalog::gBuildsList[hd];
			for (uint q = 0; q < opts.length(); ++q) {
				const int p = opts[q];
				if (!Catalog::gAvailable[p] || Catalog::gMobile[p] || (Catalog::gBuildPower[p] <= 0.f)
					|| (Catalog::gBuildsList[p].length() > 0) || (Catalog::gCostM[p] <= 0.f))
					continue;
				const float r = Catalog::gBuildPower[p] / Catalog::gCostM[p];
				if (r > gEvTurretR)
					gEvTurretR = r;
			}
		}
	}
	if (gEvTurretR > best)
		best = gEvTurretR;
	return (best > 0.f) ? (Catalog::gBuildPower[con] / Catalog::gCostM[con]) / best : 1.f;
}

// stat ledger
float gEvPlantVBest = 0.f, gEvAltV = 0.f;
int gEvPlantDefBest = -1, gEvOffers = 0, gEvWins = 0;
float gEvCaution = 1.f;

int gEvOfferAt = -1;

void EvNotePlant(int d, float v, float caution)
{
	++gEvOffers;
	gEvOfferAt = ai.frame;
	gEvCaution = caution;
	if (v > gEvPlantVBest) {
		gEvPlantVBest = v;
		gEvPlantDefBest = d;
	}
}

void EvNoteElection(float topV, float nextV, bool airTop)
{
	if (!EveryOn() || (gEvOfferAt != ai.frame))
		return;
	if (airTop) {
		++gEvWins;
		gEvAltV = nextV;
	} else {
		gEvAltV = topV;
	}
}

// the wing decision, per kind (0 bombers, 1 gunships)
array<string> gEvWingWhy(2, "-");
array<int> gEvGoN(2, 0);
array<int> gEvHoldN(2, 0);
int gEvGoSmall = 0;

void EvNoteWing(int kind, int chosen, bool have, float net, int n, bool extra)
{
	if ((kind < 0) || (kind > 1))
		return;
	if (chosen == NA_GO) {
		++gEvGoN[kind];
		if (extra)
			++gEvGoSmall;
		gEvWingWhy[kind] = "go(n" + n + ",net" + int(net) + (extra ? ",small" : "") + ")";
	} else {
		++gEvHoldN[kind];
		gEvWingWhy[kind] = have ? ("hold(n" + n + ",net" + int(net) + ")") : ("hold(n" + n + ",nocell)");
	}
}

void EvNoteSkip(int kind, const string &in why)
{
	if ((kind >= 0) && (kind <= 1))
		gEvWingWhy[kind] = why;
}

int gEvStatAt = 0;

int gEvPubAt = 0;
void EveryStat()
{
	if (ai.frame >= gEvPubAt) {
		gEvPubAt = ai.frame + 5 * SECOND;
		ResolveDefs();
		ai.PublishTeamValue("airplants", float(Have(gPlant1) + Have(gPlant2)));
	}
	if (ai.frame < gEvStatAt)
		return;
	gEvStatAt = ai.frame + 60 * SECOND;
	int seats = 0, mates = 0;
	if (gMatesCache is null)
		@gMatesCache = ai.GetTeamIds();
	array<Id>@ ms = gMatesCache;
	if (ms !is null) {
		for (uint i = 0; i < ms.length(); ++i) {
			++mates;
			if (ai.ReadTeamValue(int(ms[i]), "airplants", 0.f) > 0.5f)
				++seats;
		}
	}
	int bombers = 0, fighters = 0, gunships = 0, scouts = 0, cons = 0, idle = 0;
	float ftrM = 0.f;
	const array<int>@ own = Market::OwnedDefs();
	for (uint oi = 0; oi < own.length(); ++oi) {
		const int d = own[oi];
		if (!Catalog::gFlyer[d] || !Catalog::gMobile[d])
			continue;
		array<CCircuitUnit@>@ us = Commanded(Catalog::Def(d), Builder::gHomePos, 0.f);
		const int n = (us is null) ? 0 : int(us.length());
		if (n == 0)
			continue;
		if (Catalog::gBuilder[d]) {
			cons += n;
			continue;
		}
		if (IsBomberDef(d))
			bombers += n;
		else if (IsFighterDef(d)) {
			fighters += n;
			ftrM += float(n) * Catalog::gCostM[d];
		} else if (IsGunshipDef(d))
			gunships += n;
		else if (Catalog::gPower[d] <= 1.f)
			scouts += n;
		if (Catalog::gPower[d] <= 1.f)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && (us[k].CmdQueueSize() == 0))
				++idle;
		}
	}
	int ftrPend = 0;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd !is null)
			ftrPend += Brain::PendAnyOf(int(fd.id));
	}
	EvSnapFoeAir();
	float ftrWant = 0.f;
	CCircuitDef@ wf = (gFighter !is null && Have(gPlant2) > 0) ? gFighter : gFighter1;
	if (wf !is null)
		ftrWant = EvFighterWantM(int(wf.id)) * EvFighterShare();
	const float tauI = (wf !is null) ? EvInterceptS(int(wf.id)) : 0.f;
	LifeStat();
	AiLog(Factory::T() + "apex: airevery-stat t=" + ai.teamId + " on=" + (EveryOn() ? 1 : 0)
		+ " seats=" + seats + "/" + mates
		+ " plants=" + Have(gPlant1) + "," + Have(gPlant2)
		+ " plantV=" + Market::NnF(gEvPlantVBest * 1000.f, 2)
		+ ((gEvPlantDefBest > 0) ? (":" + Catalog::Def(gEvPlantDefBest).GetName()) : "")
		+ " altV=" + Market::NnF(gEvAltV * 1000.f, 2)
		+ " offers=" + gEvOffers + " wins=" + gEvWins
		+ " y=[strike " + Market::NnF(gEvYStrike, 2) + " ftr " + Market::NnF(gEvYFtr, 2)
		+ " look " + Market::NnF(gEvYLook, 2) + " caution " + Market::NnF(gEvCaution, 2) + "]"
		+ " air=[bomb " + bombers + " ftr " + fighters + " gun " + gunships + " scout " + scouts + " con " + cons + "]"
		+ " idle=" + idle
		+ " wing=[b " + gEvWingWhy[0] + " g " + gEvWingWhy[1] + "]"
		+ " go=" + gEvGoN[0] + "/" + gEvGoN[1] + " hold=" + gEvHoldN[0] + "/" + gEvHoldN[1] + " small=" + gEvGoSmall
		+ " foeAir=" + int(gEvFoeAirM) + "(ftr " + int(gEvFoeFtrM) + " strike " + int(gEvFoeStrM) + ")"
		+ " ourFtrM=" + int(ftrM) + " ftrWant=" + int(ftrWant) + " tau=" + int(tauI) + "/" + int(EvFoeFlightS()) + " ftrPend=" + ftrPend
		+ " hunt=" + gEvHuntLaunch + "/" + gEvHuntN + "/" + gEvHuntHold + ":" + gEvHuntWhy);
	gEvPlantVBest = 0.f;
	gEvPlantDefBest = -1;
	gEvOffers = 0;
	gEvWins = 0;
}

// apex_air_answer: a plant whose fighters the line would price is not quiet (the all-quiet gate ran before them).
bool AnswerFighterOwed(const array<int>@ prods)
{
	if (!Market::AirAnswerOn() || (prods is null))
		return false;
	const float fill = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	for (uint i = 0; i < prods.length(); ++i) {
		const int d = prods[i];
		if (!IsFighterDef(d) || !Catalog::gAvailable[d])
			continue;
		const float g = EscortFighterGainFor(d, fill)
				+ (EveryOn() ? EveryFighterGainFor(d, fill) : HuntFighterGainFor(d, fill));
		if (g > 0.f)
			return true;
	}
	return false;
}

int gAnsOrdered = 0;
void AnsNoteOrder(const CCircuitDef@ o)
{
	if ((o !is null) && IsFighterDef(int(o.id)))
		++gAnsOrdered;
}

// apex: airanswer-stat, both arms: the fighter want's terms, what we hold and ordered, the AA defs priced.
int gAnsStatAt = 0;
void AnswerStat()
{
	if (ai.frame < gAnsStatAt)
		return;
	gAnsStatAt = ai.frame + 60 * SECOND;
	ResolveDefs();
	EvSnapFoeAir();
	CCircuitDef@ wf = (gFighter !is null && Have(gPlant2) > 0) ? gFighter : gFighter1;
	const int f = (wf is null) ? -1 : int(wf.id);
	float nSq = 0.f, nNow = 0.f, tauNow = 0.f, tauMem = 0.f, mem = 0.f, gain = 0.f;
	if (f > 0) {
		const float hp = Catalog::gHealth[f];
		const float dps = NaAirDps(f);
		const float c = Catalog::gCostM[f];
		if ((hp > 0.f) && (dps > 0.f)) {
			nSq = sqrt(gEvFoeFtrHp * gEvFoeFtrDps / (hp * dps)) * c;
			tauNow = EvInterceptS(f);
			if (tauNow > 0.f)
				nNow = gEvFoeStrHp / (tauNow * dps) * c;
		}
		tauMem = EvInterceptAt(f, Market::AatRaidSpd());
		mem = EvFighterMemRaw(f);
		const float fill = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
		gain = EveryOn() ? EveryFighterGainFor(f, fill) : HuntFighterGainFor(f, fill);
	}
	int pend = 0;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd !is null)
			pend += Brain::PendAnyOf(int(fd.id));
	}
	AiLog(Factory::T() + "apex: airanswer-stat t=" + ai.teamId + " on=" + (Market::AirAnswerOn() ? 1 : 0)
		+ " every=" + (EveryOn() ? 1 : 0)
		+ " raid=" + int(Market::AatRaidHp()) + "hp/" + int(Market::AatRaidM()) + "m/" + int(Market::AatRaidSpd()) + "spd"
		+ " lossAir=" + Market::NnF(Market::AatLossAirRate(), 2)
		+ " ftr=" + ((wf is null) ? "-" : wf.GetName())
		+ " want=[sq " + int(nSq) + " now " + int(nNow) + " mem " + int(mem) + " share " + Market::NnF(EvFighterShare(), 2)
		+ " fresh " + int(aiEnemyMgr.GetEnemyCostFresh(RT::AIR)) + "]"
		+ " tau=" + int(tauNow) + "/" + int(tauMem)
		+ " gain=" + Market::NnF(gain, 3)
		+ " have=" + int(EvFighterHaveM()) + " held=" + HeldFighters() + "/" + Fighters() + " pend=" + pend
		+ " ordered=" + gAnsOrdered + " hunters=" + gHunters.length()
		+ Market::AansAAPart());
	gAnsOrdered = 0;
}

}  // namespace Air
