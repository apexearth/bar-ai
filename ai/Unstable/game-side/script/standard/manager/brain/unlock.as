namespace Brain {
// THE COUNTER MAP (todo/counters-and-unlocks.md, phase 0: instrument only). Every enemy building we know of
// that blocks a weapon of ours -- a nuke interceptor, a shield, AA -- read from its stats, never its name.
// Counters that stand under each other's cover form one group: a group is killed whole or unlocks nothing.
// Each group is priced by what our strike systems gain with it gone, each through its own pricing code.

const int CK_ANTI = 0;
const int CK_SHIELD = 1;
const int CK_AA = 2;

array<AIFloat3> gCmP;
array<int> gCmD;
array<int> gCmK;
array<int> gCmG;
array<int> gCgK;        // per group: kind
array<int> gCgN;
array<AIFloat3> gCgC;   // centre
array<float> gCgOwn;    // its own metal
array<float> gCgHp;     // health plus shield charge
array<float> gCgR;      // the reach of its cover from the centre
array<float> gCgNuke;   // our best nuke strike's net gain with this group gone
int gCmAt = -1000000;
int gCmNextLog = 0;
float gCmNukeBase = 0.f;

float CounterReach(int k, int d)
{
	if (k == CK_ANTI)
		return Catalog::gAntiR[d];
	if (k == CK_SHIELD)
		return Catalog::gShieldR[d];
	return Catalog::gAirRange[d];
}

int CounterKind(int d)
{
	if (Catalog::gMobile[d])
		return -1;
	if (Catalog::gAntiNuke[d] && (Catalog::gAntiR[d] > 0.f))
		return CK_ANTI;
	if (Catalog::gShield[d] && (Catalog::gShieldR[d] > 0.f))
		return CK_SHIELD;
	if ((Catalog::gAirDps[d] > 0.f) && (Catalog::gAirRange[d] > 0.f))
		return CK_AA;
	return -1;
}

int CmRoot(array<int>@ par, int i)
{
	while (par[i] != i) {
		par[i] = par[par[i]];
		i = par[i];
	}
	return i;
}

void CounterScan()
{
	gCmP.resize(0); gCmD.resize(0); gCmK.resize(0); gCmG.resize(0);
	gCgK.resize(0); gCgN.resize(0); gCgC.resize(0); gCgOwn.resize(0); gCgHp.resize(0); gCgR.resize(0);
	gCgNuke.resize(0);
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if (!Catalog::ValidId(d))
			continue;
		const int k = CounterKind(d);
		if (k < 0)
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (4 | 8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
		if (!OnMap(p))
			continue;
		gCmP.insertLast(p);
		gCmD.insertLast(d);
		gCmK.insertLast(k);
	}
	const int n = int(gCmP.length());
	array<int> par(n);
	for (int i = 0; i < n; ++i)
		par[i] = i;
	for (int i = 0; i < n; ++i) {
		const float ri = CounterReach(gCmK[i], gCmD[i]);
		for (int j = i + 1; j < n; ++j) {
			if (gCmK[j] != gCmK[i])
				continue;
			const float rj = CounterReach(gCmK[j], gCmD[j]);
			const float r = (ri > rj) ? ri : rj;
			if (gCmP[i].SqDistance2D(gCmP[j]) < r * r) {
				const int a = CmRoot(par, i), b = CmRoot(par, j);
				if (a != b)
					par[b] = a;
			}
		}
	}
	array<int> gid(n, -1);
	for (int i = 0; i < n; ++i) {
		const int r = CmRoot(par, i);
		if (gid[r] < 0) {
			gid[r] = int(gCgK.length());
			gCgK.insertLast(gCmK[i]);
			gCgN.insertLast(0);
			gCgC.insertLast(AIFloat3(0.f, 0.f, 0.f));
			gCgOwn.insertLast(0.f);
			gCgHp.insertLast(0.f);
			gCgR.insertLast(0.f);
			gCgNuke.insertLast(0.f);
		}
		const int g = gid[r];
		gCmG.insertLast(g);
		const int d = gCmD[i];
		++gCgN[g];
		gCgC[g] = gCgC[g] + gCmP[i];
		gCgOwn[g] += Catalog::gCostM[d];
		gCgHp[g] += Catalog::gHealth[d] + Catalog::gShieldP[d];
	}
	for (uint g = 0; g < gCgC.length(); ++g)
		gCgC[g] = gCgC[g] * (1.f / float(gCgN[g]));
	for (int i = 0; i < n; ++i) {
		const int g = gCmG[i];
		const float reach = sqrt(gCmP[i].SqDistance2D(gCgC[g])) + CounterReach(gCmK[i], gCmD[i]);
		if (reach > gCgR[g])
			gCgR[g] = reach;
	}
}

// The interceptors of group g within r of pos: what AntisCovering subtracts while the ranking prices g gone.
int GroupAntisNear(int g, const AIFloat3 &in pos, float r)
{
	if ((g < 0) || (g >= int(gCgK.length())))
		return 0;
	int n = 0;
	for (uint i = 0; i < gCmG.length(); ++i) {
		if ((gCmG[i] == g) && (gCmP[i].SqDistance2D(pos) < r * r))
			++n;
	}
	return n;
}

// A strike's net: the metal it kills less the missiles it burns to get through the antis over it.
float NukeNet(float cost, int antis)
{
	const float missileM = ai.GetTunable("apex_nuke_missile_cost", TUNE_NUKE_MISSILE_COST);
	const int need = 1 + antis * int(ai.GetTunable("apex_nuke_per_anti", TUNE_NUKE_PER_ANTI));
	return cost - float(need) * missileM;
}

float NukeBestNet(int ignoreGrp)
{
	AIFloat3 pos;
	int antis = 0;
	float cost = 0.f, eco = 0.f;
	bool def = false, breach = false;
	string kind;
	if (NukeRank(ignoreGrp, pos, antis, cost, def, breach, kind, eco) <= 0.f)
		return 0.f;
	return NukeNet(cost, antis);
}

// Metal of ours whose weapons a shield of this def stops.
float ShieldBlocksOurs(int d)
{
	const int it = Catalog::gShieldIT[d];
	if (it == 0)
		return 0.f;
	float m = 0.f;
	const array<int>@ own = Market::OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int u = own[i];
		if ((u < 1) || (u > Catalog::gDefCount) || (Market::gOwnCount[u] <= 0))
			continue;
		if ((Catalog::gShotSh[u] & it) != 0)
			m += Catalog::gCostM[u] * float(Market::gOwnCount[u]);
	}
	return m;
}

void UpdateCounters()
{
	if (ai.frame - gCmAt < 10 * SECOND)
		return;
	gCmAt = ai.frame;
	const double _t = Perf::T0();
	CounterScan();
	gCmNukeBase = 0.f;
	if (gSiloIds.length() > 0) {
		ScanEnemyStructs();
		gNkQuiet = true;
		gCmNukeBase = NukeBestNet(-1);
		for (uint g = 0; g < gCgK.length(); ++g) {
			if (gCgK[g] != CK_ANTI)
				continue;
			const float without = NukeBestNet(int(g));
			gCgNuke[g] = (without > gCmNukeBase) ? (without - gCmNukeBase) : 0.f;
		}
		gNkQuiet = false;
	}
	Perf::Add("unlock.scan", _t);
	if (ai.frame < gCmNextLog)
		return;
	gCmNextLog = ai.frame + 60 * SECOND;
	array<int> nK = {0, 0, 0}, gK = {0, 0, 0};
	for (uint i = 0; i < gCmK.length(); ++i)
		++nK[gCmK[i]];
	for (uint g = 0; g < gCgK.length(); ++g)
		++gK[gCgK[g]];
	AiLog(Factory::T() + "apex: unlock-stat t=" + ai.teamId
		+ " anti=" + nK[CK_ANTI] + "/" + gK[CK_ANTI]
		+ " shield=" + nK[CK_SHIELD] + "/" + gK[CK_SHIELD]
		+ " aa=" + nK[CK_AA] + "/" + gK[CK_AA]
		+ " silos=" + gSiloIds.length() + " nukeBase=" + int(gCmNukeBase));
	for (uint g = 0; g < gCgK.length(); ++g) {
		if (gCgK[g] == CK_AA)
			continue;
		const int d0 = gCmD[gCmG.find(int(g))];
		AiLog(Factory::T() + "apex: unlock t=" + ai.teamId + " g=" + g
			+ " kind=" + ((gCgK[g] == CK_ANTI) ? "anti" : "shield")
			+ " n=" + gCgN[g] + " def=" + Catalog::Def(d0).GetName()
			+ " at=" + int(gCgC[g].x) + "," + int(gCgC[g].z) + " r=" + int(gCgR[g])
			+ " own=" + int(gCgOwn[g]) + " hp=" + int(gCgHp[g])
			+ ((gCgK[g] == CK_ANTI) ? (" nuke=" + int(gCgNuke[g]))
				: (" regen=" + formatFloat(Catalog::gShieldRegen[d0], "", 0, 1)
					+ " blocksOurs=" + int(ShieldBlocksOurs(d0)))));
	}
}

}  // namespace Brain
