namespace Market {
//------------------------------------------------------------------------------
// THE ETA OBJECTIVE, ECONOMY-ONLY (docs/how-it-works.md, the `eta-objective`
// skill).
//
// The market prices ONE STEP: gain per metal-second, compared now. A per-instant
// price cannot say "worse this minute, sooner to the goal", which is the whole
// difference between ranking options and reaching a target. This file names a
// TARGET -- a level of economic power -- and answers the plan's question
// instead: which first move reaches it soonest.
//
// The ladder is the entire model. Growth investments are sorted by PAYBACK, and
// the ladder takes the shortest-payback growth still standing until the target
// is reached. Mexes before tech, upgrades after tech, and the switch to reactors
// once the ground is claimed are consequences of the pool EMPTYING; there is no
// ordering rule, no threshold and no cap anywhere in this file.
//------------------------------------------------------------------------------

// Reach this multiple of today's economic power. A target has to be far enough
// away that a long build's delay is felt and near enough that the ladder still
// terminates: 4x is about one era of this game, an opening economy to a mid one.
const float ETA_TARGET_MUL = 12.f;
// THE BANK IS ECONOMY WE HOLD (his 12-22): read as the flow it supplies over the payback horizon. A multiple of income
// alone set the opening target at 12 m/s, the commander's own extractors reached it in 17-72 s, the lab read 106-475 s,
// and every round one more extractor won while the 1,000 starting metal spilled; the lab came at 0.8-1.2 min to
// v0.5.28's 0.3 (Comet 4v4 12-22).
float EtaBankPower(float bank)
{
	const float H = PayH();
	return ((H > 1.f) && (bank > 0.f)) ? (bank / H) : 0.f;
}
// The farther of a multiple of what we hold and the ground still ours to take.
// THE GROUND AT WHAT IT CAN CARRY, not at the extractor we happen to hold: our open ground and every held spot under
// the best extractor the game offers. Read at the basic extractor's yield, the target was reached without the advanced
// lab on every map with ground left, its plan read 800-1,700 s against 450-770 without it, the lab's worth sat at
// 0.4-1.3 beside a turret's 1.8-2.4, one hand started it and left it at 1% three times and it never stood
// (plansync28 s5); started at minute 5.6-8.0 it stood at 8.9-11.2 in the seven other games
float gGroundCeilM = 0.f;
int gGroundCeilAt = -999999;
float GroundCeilStream()
{
	if (ai.frame - gGroundCeilAt < 5 * SECOND)
		return gGroundCeilM;
	gGroundCeilAt = ai.frame;
	float bestX = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gAvailable[d] && (Catalog::gExtractsM[d] > bestX))
			bestX = Catalog::gExtractsM[d];
	}
	const int nowDef = ClaimExtractDef(null);
	const float nowX = (nowDef > 0) ? Catalog::gExtractsM[nowDef] : 0.f;
	float g = GroundStream();
	if ((nowX > 0.f) && (bestX > nowX))
		g *= bestX / nowX;
	const float im = IncomeMult();
	for (uint i = 0; i < gLSpot.length(); ++i) {
		if ((gLExtract[i] > 0.f) && (bestX > gLExtract[i]))
			g += gLIncome[i] * im * (bestX - gLExtract[i]);
	}
	gGroundCeilM = g;
	return g;
}

float EtaTargetOf(float P, float bank)
{
	const float grow = (P + EtaBankPower(bank)) * EtaMul();
	const float ground = P + GroundCeilStream();
	return (ground > grow) ? ground : grow;
}
float gEtaTraceMul = 0.f;   // > 0 only inside eta-tech-trace: the same plans read to a farther target
float EtaMul() { return (gEtaTraceMul > 0.f) ? gEtaTraceMul : ETA_TARGET_MUL; }

const int   ETA_MAX_STEPS = 64;
const float ETA_BIG = 1.0e9f;
// The generator tail is inexhaustible, so it is closed in geometric chunks
// rather than one panel at a time -- each chunk grows the economy by this much.
// (A closed form would want a logarithm, which this AngelScript has no binding
// for.) At 4x the target this converges in about seven chunks.
const float ETA_CHUNK = 0.25f;
const int   ETA_INF_N = 1000000;

// One rung of the growth ladder: a thing we could build, what it costs, what it
// adds to economic power, and how many of them the map still has in it.
final class Pool {
	array<int> def;
	array<float> cost;
	array<float> gain;
	array<int> n;
	array<bool> mob;   // only MOBILE hands can build it: a spot is where it is
	array<float> costE;   // its energy bill: a rung is fed in BOTH currencies
	array<float> makeE;   // and what it adds to the energy feed once it stands
	array<float> key;     // its place in the ladder: payback over survival
	array<int> hands;     // our mobile builders that can build it: a batch runs that wide
	array<float> army;    // > 0: an army line, its gain that share of the power standing when it is taken
	array<bool> vent;     // a geo: every geo rung shares the open vents, whichever stands on them
}

void PoolTake(Pool@ p, array<int>& n, uint c, int k)
{
	if (!p.vent[c]) {
		n[c] -= k;
		return;
	}
	for (uint q = 0; q < n.length(); ++q) {
		if (p.vent[q])
			n[q] = (n[q] > k) ? (n[q] - k) : 0;
	}
}

Pool@ gPoolNow;
// the advanced lab not yet started and its head from now, for plans that take it later (set each planner round)
int gEtaDeferLab = 0;
float gEtaDeferHead = 0.f;
float gEtaDeferConBP = 0.f;
int gEtaDeferConD = -1;
// the deferred lab's constructor stream, priced in EtaWithN as the tech first move prices its own, run from the lab's moment
float gEtaDeferRate = 0.f;
float gEtaDeferConE = 0.f;
float gLadderTierT0 = 0.f;
float gEtaDeferBP1 = 1.f;
float gEtaDeferSurv = 1.f;
int gPoolAt = -999999;

// THE LAB IS WORTH ITS WHOLE TREE: what it makes, what those build, the factories among them (the gantry) and what
// they make, enabled units only (gAvailable: the game's limits and the reach-cut).
array<array<bool>@> gTechReach;
const array<bool>@ TechReach(int lab)
{
	if (int(gTechReach.length()) <= Catalog::gDefCount)
		gTechReach.resize(Catalog::gDefCount + 1);
	if (gTechReach[lab] !is null)
		return gTechReach[lab];
	array<bool>@ r = array<bool>(uint(Catalog::gDefCount + 1), false);
	array<int> q;
	r[lab] = true;
	q.insertLast(lab);
	for (uint qi = 0; qi < q.length(); ++qi) {
		const array<int>@ bl = Catalog::gBuildsList[q[qi]];
		for (uint k = 0; k < bl.length(); ++k) {
			const int b = bl[k];
			if ((b <= 0) || (b > Catalog::gDefCount) || r[b] || !Catalog::gAvailable[b])
				continue;
			r[b] = true;
			if (Catalog::gBuildsList[b].length() > 0)
				q.insertLast(b);
		}
	}
	@gTechReach[lab] = r;
	return r;
}

int gPoolConvLogAt = 0;
// A converter's bill is its metal and its energy at the conversion rate: the basic one costs 1 metal and 1,150 energy,
// and filtered on metal alone it was never a rung, so the plan never saw converting a spilling bank (his Cortex game
// 12-17: 11,750 E/s spilled at minute 37 beside one advanced converter)
float ConvRungCost(int d)
{
	return Catalog::gCostM[d] + Catalog::gCostE[d] * ConvRate();
}
bool PoolAdmits(int d, const array<bool>@ reach)
{
	return CanBuildEver(d) || ((reach !is null) && (d < int(reach.length())) && reach[d]);
}

// A plant's line is the best ground-hitting unit it fields, in the DLL's fighting power per metal. The mean over every
// unit it can make scored the advanced bot lab under the T1 lines (1.12 against 1.21, Carrot 12-13).
array<float> gLineCpmV;
array<int> gLineCpmU;
float LineCpm(int f)
{
	if (int(gLineCpmV.length()) <= Catalog::gDefCount) {
		gLineCpmV.resize(Catalog::gDefCount + 1);
		gLineCpmU.resize(Catalog::gDefCount + 1);
		for (uint i = 0; i < gLineCpmV.length(); ++i)
			gLineCpmV[i] = -1.f;
	}
	if (gLineCpmV[f] >= 0.f)
		return gLineCpmV[f];
	const float ref = CombatPerMetalMean();
	float best = 0.f;
	gLineCpmU[f] = -1;
	const array<int>@ pr = Catalog::gBuildsList[f];
	for (uint i = 0; i < pr.length(); ++i) {
		const int pd = pr[i];
		if (!Catalog::gAvailable[pd] || !LineCombat(pd) || AirOnlyAA(pd))
			continue;
		const float v = Catalog::gPower[pd] / Catalog::gCostM[pd];
		if (v > best) {
			best = v;
			gLineCpmU[f] = pd;
		}
	}
	gLineCpmV[f] = (ref > 0.f) ? (best / ref) : best;
	return gLineCpmV[f];
}

string LineWho(int f)
{
	if ((f <= 0) || (f >= int(gLineCpmU.length())))
		return "-";
	const int u = gLineCpmU[f];
	return Catalog::Def(f).GetName() + ":" + ((u > 0) ? Catalog::Def(u).GetName() : "-");
}
float gOwnLineAt = -1.f;
float gOwnLine = 0.f;
int gOwnLineDef = -1;
float OwnLineCpm()
{
	if (gOwnLineAt == float(gOwnSetStamp))
		return gOwnLine;
	gOwnLineAt = float(gOwnSetStamp);
	gOwnLine = 0.f;
	gOwnLineDef = -1;
	for (int f = 1; f <= Catalog::gDefCount; ++f) {
		if (!Catalog::gAvailable[f] || Catalog::gMobile[f] || (Catalog::gBuildsList[f].length() == 0))
			continue;
		if (!((f < int(gOwnCount.length())) && (gOwnCount[f] > 0)))
			continue;
		if (!PlantHasCombat(f))
			continue;
		const float w = LineCpm(f);
		if (w > gOwnLine) {
			gOwnLine = w;
			gOwnLineDef = f;
		}
	}
	return gOwnLine;
}

bool PlantHasCombat(int f)
{
	const array<int>@ pr = Catalog::gBuildsList[f];
	for (uint i = 0; i < pr.length(); ++i) {
		if (Catalog::gAvailable[pr[i]] && LineCombat(pr[i]))
			return true;
	}
	return false;
}

// A BETTER LINE MAKES EVERY METAL OF THE ARMY'S SHARE WORTH MORE: the share of power the army spends, times how much
// more fight per metal the line brings over the best we field (or over `floor`, a line the plan already holds).
float ArmyLineGainMul(int f, float floor)
{
	const float w0 = OwnLineCpm();
	if ((w0 <= 0.f) || !PlantHasCombat(f))
		return 0.f;
	const float base = (floor > w0) ? floor : w0;
	const float w = LineCpm(f);
	if (w <= base)
		return 0.f;
	return Brain::TargetShare(Brain::ARMY) * (w - base) / w0;
}

array<Pool@> gTechPool;
array<int> gTechPoolAt;
Pool@ TechPool(int lab)
{
	PoolRefresh();
	if (int(gTechPool.length()) <= Catalog::gDefCount) {
		gTechPool.resize(Catalog::gDefCount + 1);
		gTechPoolAt.resize(Catalog::gDefCount + 1);
	}
	if ((gTechPool[lab] !is null) && (gTechPoolAt[lab] == gPoolAt))
		return gTechPool[lab];
	if (gTechPool[lab] is null) {
		Pool p;
		@gTechPool[lab] = p;
	}
	gTechPoolAt[lab] = gPoolAt;
	if (ai.frame >= gTechLineLogAt) {
		gTechLineLog = true;
		gTechLineLogAt = ai.frame + 60 * SECOND;
	}
	PoolFill(gTechPool[lab], TechReach(lab), lab);
	return gTechPool[lab];
}
int gEtaAllyUp = 0;
float gPoolSpotWalkS = 0.f;   // mean walk home -> open spot, one hand

float ConvRate()
{
	const float own = OwnConvCeil();
	return (own > 0.f) ? own : BestConvRatio();
}

// Sorted insert by payback. Feed-bound steps have rate dI*P/cost, so ranking by
// cost/dI is EXACT and P-independent while metal is the binding constraint --
// which is what lets the ladder walk the pool in order instead of re-scanning it
// at every step.
// Metal per energy at the feeds as they stand: the pool is ordered by payback
// in both currencies, so a rung's energy bill counts at what it costs to feed.
// Metal alone put a 5,000 E advanced solar ahead of a zero-E solar with the
// bank full and every lathe energy-throttled.
float gPoolMPerE = 0.f;
float PoolEq(float cost, float costE)
{
	return cost + costE * gPoolMPerE;
}

// THE LADDER AND ITS FIRST MOVE MUST AGREE. The first move runs under the
// hazard at home (EtaWithN); a pool sorted on bare payback still put the
// advanced fusion ahead of the fusion for every rung AFTER the first, so the
// two moves differed only in their opening step and the plan behind both was
// AFUS-heavy. A rung's place is its payback over its own survival.
float gPoolSurvBP = 1.f;
float gPoolMobBP = 1.f;
float gPoolP = 1.f;
void PoolInsert(Pool@ p, int d, float cost, float gain, int n, bool mob, float armyMul = 0.f, bool vent = false)
{
	if (armyMul > 0.f)
		gain = gPoolP * armyMul;
	if ((p is null) || (cost <= 1.f) || (gain <= 0.0001f) || (n <= 0))
		return;
	float surv = TechSurvival(d, gPoolSurvBP);
	if (surv < 0.05f)
		surv = 0.05f;
	int hands = 0;
	const array<int>@ bb = Catalog::gBuiltBy[d];
	for (uint q = 0; q < bb.length(); ++q) {
		if (Catalog::gMobile[bb[q]] && (bb[q] < int(gOwnCount.length())))
			hands += gOwnCount[bb[q]];
	}
	if (hands < 1)
		hands = 1;
	// Seconds per power at today's feed and lathe, not metal per power: the
	// metal order is the same for feed-bound rungs and wrong for the big
	// lathe-bound ones (an afus at 711 s ranked ahead of a fusion at 300,
	// and a moho-first path was charged a slice of that afus while the
	// fusion sat behind it).
	float tp = PoolEq(cost, Catalog::gCostE[d]) / gPoolP;
	{
		const int wide = (n < hands) ? n : hands;
		const float fleet = mob ? gPoolMobBP : gPoolSurvBP;
		float each = RungBP(d, fleet);
		if ((wide > 1) && (each * float(wide) > fleet))
			each = fleet / float(wide);
		const float bt = Catalog::BuildSecondsAt(d, each) / float((wide > 0) ? wide : 1);
		if (bt > tp)
			tp = bt;
	}
	const float pb = tp / gain / surv;
	uint at = 0;
	while ((at < p.def.length()) && (p.key[at] <= pb))
		++at;
	p.def.insertAt(at, d);
	p.cost.insertAt(at, cost);
	p.gain.insertAt(at, gain);
	p.n.insertAt(at, n);
	p.mob.insertAt(at, mob);
	p.costE.insertAt(at, Catalog::gCostE[d]);
	p.makeE.insertAt(at, Catalog::gMakeE[d]);
	p.key.insertAt(at, pb);
	p.hands.insertAt(at, hands);
	p.army.insertAt(at, armyMul);
	p.vent.insertAt(at, vent);
}

// reach: the world after a plant (TechReach), null for what we can build now.
int BestExtractDef(const array<bool>@ reach)
{
	int best = 0;
	float bx = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || (Catalog::gExtractsM[d] <= 0.f))
			continue;
		if (!PoolAdmits(d, reach))
			continue;
		if (Catalog::gExtractsM[d] > bx) {
			bx = Catalog::gExtractsM[d];
			best = d;
		}
	}
	return best;
}

int ClaimExtractDef(const array<bool>@ reach)
{
	int best = 0;
	float bc = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || (Catalog::gExtractsM[d] <= 0.f))
			continue;
		if (!PoolAdmits(d, reach))
			continue;
		const float c = Catalog::gCostM[d];
		if ((c > 1.f) && ((best == 0) || (c < bc))) {
			bc = c;
			best = d;
		}
	}
	return best;
}

float gPoolOpenW = 0.f;   // the open ground we can take and keep, in spots (PoolFill)
void PoolFill(Pool@ p, const array<bool>@ reach, int lab = 0)
{
	if (p is null)
		return;
	p.def.resize(0);
	p.cost.resize(0);
	p.gain.resize(0);
	p.n.resize(0);
	p.mob.resize(0);
	p.costE.resize(0);
	p.makeE.resize(0);
	p.key.resize(0);
	p.hands.resize(0);
	p.army.resize(0);
	p.vent.resize(0);
	{
		const float pm = EcoPowerM();
		// ONE ENERGY TAKEN FROM THE OTHER BUILDS LEAVES THE METAL IT WOULD HAVE SPENT WITH THEM, and never less than a
		// converter makes of it: power over the free surplus ran away as the bank emptied (0.68 m per E at minute 13
		// priced an advanced solar's 5,000 E at 3,400 m, and the plan was 394 solars and no reactor, Carrot watch 12-14)
		const float rs = SpendRatioE();
		const float cr = ConvRate();
		// ...ONLY WHILE ENERGY IS WHAT HOLDS THE BUILDS BACK: the larger pull over income binds (his 12-16), and a full bank
		// binds nothing. Priced at 0.1 m per E with metal at 0 and the energy bank 94% full, an advanced solar's 4,000 E
		// read 400 m dearer and the plan bought plain solars by the fifty to v0.5.28's advanced ones (Comet 4v4 12-22)
		const float mInc = Eco::MInc(), eInc = Eco::EInc();
		const float mRat = MPullSmooth() / ((mInc > 0.5f) ? mInc : 0.5f);
		const float eRat = (EPullSmooth() - UpkeepDrainE()) / ((eInc > 1.f) ? eInc : 1.f);
		const bool eBinds = (eRat > mRat) && (Eco::ECur() < 0.9f * Eco::EStor());
		gPoolMPerE = (eBinds && (rs > 0.01f) && (1.f / rs > cr)) ? (1.f / rs) : cr;
		const float fb = EtaFleetBP();
		gPoolSurvBP = (fb > 1.f) ? fb : 1.f;
		const float mb = gPoolSurvBP * MobileBPShare();
		gPoolMobBP = (mb > 1.f) ? mb : 1.f;
		gPoolP = (pm > 0.5f) ? pm : 0.5f;
	}
	const float rate = ConvRate();
	const float im = IncomeMult();

	// OPEN GROUND. Priced at the last probed spot yield; per-spot yields differ
	// and this carries the average, which is the model's coarsest term.
	CacheSpots();
	const int claimDef = ClaimExtractDef(reach);
	// THE OPEN GROUND IS WHAT WE CAN TAKE AND KEEP: each spot we do not hold counts as the chance it is still open when
	// a hand walks there from home, times the road surviving it; a hot spot is none (the hand is pulled off it). Every
	// spot not ours counted whole put the enemy's half of the map on our ladder: on Comet at +50 the planner started
	// 945 extractors for 114 built and no upgrade all game, while the ladder never once preferred T2.
	// The claim rung carries the mean walk from home to that ground, weighted the same, on top of the latency.
	gPoolSpotWalkS = 0.f;
	float openW = 0.f;
	if (claimDef > 0) {
		float speed = 0.f;
		const array<int>@ bb = Catalog::gBuiltBy[claimDef];
		for (uint q = 0; q < bb.length(); ++q) {
			if (Catalog::gMobile[bb[q]] && (Catalog::gSpeed[bb[q]] > speed))
				speed = Catalog::gSpeed[bb[q]];
		}
		SpotTableFill();
		float sum = 0.f;
		const array<int>@ lidx = LedgerIdx();
		for (uint si = 0; si < gAllSpots.length(); ++si) {
			if ((int(si) < int(lidx.length())) && (lidx[si] >= 0))
				continue;
			if ((si >= gPtState.length()) || (gPtState[si] != PT_OPEN))
				continue;
			const float d = Builder::gHomeSet ? Builder::gHomePos.distance2D(gAllSpots[si]) : 0.f;
			const float walk = (speed > 1.f) ? (d / speed) : 0.f;
			const float w = ExpandFarPOpen(int(si), walk) * (1.f - gPtRisk[si]);
			if (w <= 0.f)
				continue;
			openW += w;
			sum += w * walk;
		}
		if (openW > 0.f)
			gPoolSpotWalkS = sum / openW;
	}
	gPoolOpenW = openW;
	const int open = int(openW + 0.5f);
	if ((open > 0) && (claimDef > 0))
		PoolInsert(p, claimDef, Catalog::gCostM[claimDef], SpotM(), open, true);

	// HELD GROUND: the upgrade each standing extractor still has left in it.
	const int openGeo = aiEconomyMgr.OpenGeoSpotCount();
	const int upDef = BestExtractDef(reach);
	if (upDef > 0) {
		for (uint i = 0; i < gLSpot.length(); ++i) {
			if (gLExtract[i] <= 0.f)
				continue;
			float dI = gLIncome[i] * im
					* (Catalog::gExtractsM[upDef] - gLExtract[i]);
			// AN UPGRADE IS WORTH WHAT IT EARNS WHILE IT STANDS: on a spot with no gun the measured extractor hazard
			// there takes its share of the payback, so the advanced path counts only the income likely to survive.
			// Counted whole, the advanced lab went up at 5-9 minutes on 20 m/s while their raiders took the bare
			// extractors it was to upgrade (his 12-16 BARb watch: check that the assets are defended first)
			const int sp = gLSpot[i];
			if ((dI > 0.f) && (sp >= 0) && (sp < BM_SPOTS) && gBmBare[sp]) {
				const float pay = Catalog::gCostM[upDef] / dI;
				dI /= 1.f + BareMexHzAt(gLPos[i]) * pay;
			}
			if (dI > 0.f)
				PoolInsert(p, upDef, Catalog::gCostM[upDef], dI, 1, true);
		}
		// THE TECH SEAT'S LAB UPGRADES THE TEAM'S EXTRACTORS, NOT ITS OWN ALONE: its constructors are handed to the
		// seats that stay T1, as the market's lab want counts (AllyUpgradeSpots). Priced on its own spots, the lab
		// never shortened the tech seat's plan (679 s without it, 685 with) and stood at minute 10 with 0-2 advanced
		// constructors by minute 12; v0.5.29's tech seat had its lab at 7.0-7.9 and 4-6 (4v4 Comet, 12-28)
		if (lab != 0)
			gEtaAllyUp = 0;
		if ((lab != 0) && TeamTechActive() && TeamTechIsSeat()) {
			const int nowDef = BestExtractDef(null);
			if ((nowDef <= 0) || (Catalog::gExtractsM[upDef] > Catalog::gExtractsM[nowDef])) {
				array<AIFloat3> aPos;
				array<int> aSpot;
				array<float> aInc;
				array<float> aExt;
				AllyUpgradeSpots(aPos, aSpot, aInc, aExt);
				for (uint i = 0; i < aPos.length(); ++i) {
					const float dI = aInc[i] * im * (Catalog::gExtractsM[upDef] - aExt[i]);
					if (dI > 0.f) {
						PoolInsert(p, upDef, Catalog::gCostM[upDef], dI, 1, true);
						++gEtaAllyUp;
					}
				}
			}
		}
	}

	// CONVERSION IS A RUNG WHILE ENERGY SPILLS. The tail below carries energy
	// at the conversion anchor, which assumes the converters exist: with the
	// bank full and 959 e/s wasted, the ladder kept buying fusions and never
	// the 380-metal converter that turns the spill into 10 m/s. What is
	// actually wasted, less what is already in flight to eat it, is the
	// rung's pool; a converter adds nothing once it is gone.
	{
		float spill = (gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma;
		spill -= ConvCapInFlight();
		int bestC = 0;
		float bestPb = 0.f;
		for (int d = 1; (spill > 1.f) && (d <= Catalog::gDefCount); ++d) {
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gFloater[d]
				|| Catalog::gSub[d] || (Catalog::gConvCapacity[d] <= 0.f)
				|| (Catalog::gConvRatio[d] <= 0.f))
				continue;
			if (!PoolAdmits(d, reach))
				continue;
			if (Catalog::gBuiltBy[d].length() == 0)
				continue;
			const float cap = Catalog::gConvCapacity[d];
			const float chew = (spill < cap) ? spill : cap;
			const float pb = chew * Catalog::gConvRatio[d] * (1.f - MFullW()) / ConvRungCost(d);
			if (pb > bestPb) {
				bestPb = pb;
				bestC = d;
			}
		}
		if (ai.frame >= gPoolConvLogAt) {
			gPoolConvLogAt = ai.frame + 60 * SECOND;
			AiLog("apex: pool-conv t=" + ai.teamId + " exc=" + int(gEExcessEma) + " sur=" + int(gESurplusEma)
				+ " inFlight=" + int(ConvCapInFlight()) + " spill=" + int(spill)
				+ " best=" + ((bestC > 0) ? Catalog::Def(bestC).GetName() : "-") + " reach=" + ((reach !is null) ? 1 : 0));
		}
		if (bestC > 0) {
			const float cap = Catalog::gConvCapacity[bestC];
			const int n = int(spill / cap) + 1;
			const float chew = (spill < cap) ? spill : cap;
			PoolInsert(p, bestC, ConvRungCost(bestC),
					chew * Catalog::gConvRatio[bestC] * (1.f - MFullW()), n, false);
		}
	}
	// THE TAIL: generation, which nothing exhausts. Energy is carried at the
	// conversion anchor, the same rate EcoPowerM values it at -- so a converter
	// is power-neutral here by construction and is not a growth rung until
	// the spill above says otherwise.
	array<int> geoDs;
	array<float> geoIs;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d])
			continue;
		if (!PoolAdmits(d, reach))
			continue;
		// a generator that stands only in water is no rung on dry ground: tidals at 22 s each on Carrot Mountains read
		// energy as cheap, and the solar the frames were starved for never ranked (12-13)
		if ((Catalog::gSub[d] || Catalog::gFloater[d] || Catalog::gNeedWater[d]) && !MapHasWater())
			continue;
		// ...and nothing NOBODY builds (a free reactor no unit can place
		// read as five cheap rungs of the T2 ladder).
		if (Catalog::gBuiltBy[d].length() == 0)
			continue;
		float dI = Catalog::gMakeM[d];
		if (Catalog::gMakeE[d] > 0.f)
			dI += Catalog::gMakeE[d] * rate;
		if (dI <= 0.f)
			continue;
		// A geo is a vent-limited rung like a moho is a spot-limited one. Left
		// out, a path starting with the geo held power no other path could
		// reach, and the ladder sent T2 cons across the map for it over mohos
		// priced four times higher.
		// ...and the vents are ONE count, whichever geo stands on them: the land and the underwater geo each took every
		// vent, so the T2 plan held two advanced geos for one vent and read faster at 20 m/s of income.
		if (Catalog::gNeedGeo[d]) {
			if ((openGeo <= 0) || ((Catalog::gSub[d] || Catalog::gFloater[d] || Catalog::gNeedWater[d]) && !MapHasWater()))
				continue;
			geoDs.insertLast(d);
			geoIs.insertLast(dI);
			continue;
		}
		PoolInsert(p, d, Catalog::gCostM[d], dI, ETA_INF_N, false);
	}
	// ...and offered to every geo, not the one with the best payback: the advanced geo took the vent from the T2 plan
	// while no T2 hand could stand it, and the plain geo -- the largest single step on Carrot -- left the plan (12-14)
	for (uint gi = 0; gi < geoDs.length(); ++gi)
		PoolInsert(p, geoDs[gi], Catalog::gCostM[geoDs[gi]], geoIs[gi], openGeo, false, 0.f, true);
	// THE PLANT'S TREE FIGHTS TOO: the best factory it reaches beyond its own line (the gantry) is a rung whose gain
	// is the army's share of power made that much stronger per metal.
	if (lab > 0) {
		const float labW = PlantHasCombat(lab) ? LineCpm(lab) : 0.f;
		int bestF = 0;
		float bestMul = 0.f;
		string seen = "";
		for (int f = 1; (reach !is null) && (f <= Catalog::gDefCount); ++f) {
			if ((f == lab) || !reach[f] || Catalog::gMobile[f] || CanBuildEver(f)
				|| (Catalog::gBuildsList[f].length() == 0) || !PlantHasCombat(f))
				continue;
			const float mul = ArmyLineGainMul(f, labW);
			if (gTechLineLog)
				seen += " " + LineWho(f) + "=" + formatFloat(LineCpm(f), "", 0, 2);
			if (mul > bestMul) {
				bestMul = mul;
				bestF = f;
			}
		}
		if (bestF > 0)
			PoolInsert(p, bestF, Catalog::gCostM[bestF], 0.f, 1, false, bestMul);
		if (gTechLineLog) {
			gTechLineLog = false;
			AiLog("apex: tech-line t=" + ai.teamId + " lab=" + Catalog::Def(lab).GetName()
				+ " own=" + formatFloat(OwnLineCpm(), "", 0, 2) + "(" + LineWho(gOwnLineDef) + ")"
				+ " labLine=" + formatFloat(labW, "", 0, 2) + "(" + LineWho(lab) + ")"
				+ " labMul=" + formatFloat(ArmyLineGainMul(lab, 0.f), "", 0, 3)
				+ " best=" + ((bestF > 0) ? Catalog::Def(bestF).GetName() : "none")
				+ " mul=" + formatFloat(bestMul, "", 0, 3) + " share=" + formatFloat(Brain::TargetShare(Brain::ARMY), "", 0, 2)
				+ " |" + seen);
		}
	}
}
bool gTechLineLog = false;
int gTechLineLogAt = 0;

void PoolRefresh()
{
	if ((gPoolNow !is null) && (ai.frame - gPoolAt < 5 * SECOND))
		return;
	gPoolAt = ai.frame;
	if (gPoolNow is null) {
		Pool a;
		@gPoolNow = a;
	}
	PoolFill(gPoolNow, null);
}

// METAL FEEDS THE LATHE: a step takes the longer of what the fleet can build and
// what the economy can pay for. This is the plan's max() term, per rung.
// ...and the plan's max() has a THIRD arm: the energy bill over the energy
// that can feed it. A T2 lab is 15,000 E; at 300 e/s of income and a pull to
// match, it stood 5.6 minutes after its frame in the canon game while his,
// on 1,200 e/s, stood in one. Without this arm the ladder could not see that
// a solar shortens the lab.
// One unit's share of a batch of k built `wide` at a time: the metal and
// energy feeds are charged for all k, the lathe for k/wide of them.
// WHAT A STEP LEAVES IN THE BANK: zeroed after the first move, a solar (155 m) threw away 470 of 625 banked metal and
// the extractor after it waited on income, so the extractor came first in every plan and the solar never came (12-13)
float BankAfter(int d, int k, float bank)
{
	const float b = bank - float(k) * (Catalog::gCostM[d] + Catalog::gCostE[d] * gPoolMPerE);
	return (b > 0.f) ? b : 0.f;
}

// A SHORT SUPPLY IS SHARED, NOT QUEUED: the engine slows every build by one factor, income over what all of them
// draw, so a new build stands in its lathe time stretched by (pull + its draw) / income. Fed only the surplus past
// today's pull, a fusion on one T2 hand (60 E/s of 3,500) read 20,000-90,000 s whenever the bank was empty and no
// reactor stood all game while v0.5.28's energy went 3,500 -> 12,000 (Carrot watch 12-14). What it takes from the
// others is the metal arm's costE x gPoolMPerE.
float gSnEI = 0.f;
// The free energy a frame that still owes selfE reads: the bank is net of what the open frames owe, and this frame's own
// debt is paid from it, not charged against it. Netted of itself, the commander's first lab read 161 s on a 952 E bank it
// alone owed, he left it at 18% for a wind and it decayed (Full Metal Plate 12-18: lab at 1.2 min, v0.5.28's at 0.34)
float EnergyNetFor(float eNet, float selfE)
{
	if (selfE <= 0.f)
		return eNet;
	const float look = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float before = Eco::ECur() - gPnOwedE;
	const float after = before + selfE;
	const float add = ((after > 0.f) ? after : 0.f) - ((before > 0.f) ? before : 0.f);
	return eNet + add / ((look > 1.f) ? look : 30.f);
}

float EnergyShareSec(int d, float bt, float eAvail, float handBP = 0.f, float selfE = 0.f)
{
	const float costE = Catalog::gCostE[d];
	if (costE <= 0.f)
		return 0.f;
	float inc = gEtaSnapOn ? gSnEI : Eco::EInc();
	if (inc < 1.f)
		inc = 1.f;
	const float draw = costE / bt;
	// ...but a step is taken whole or not at all, so in a stall the small steps fit and a build drawing more than
	// the working lines gets only what they leave: the commander's extractor stood at 1% for three minutes beside a
	// lab making fleas on 30 E/s (Red Comet +0, 12-15)
	// ...and not only the lines' steps: every hand on a frame with a smaller step is served first too. Netted of the
	// pull instead, the commander's extractor read 24 E/s beside a constructor's extractor and a lab making Peewees on
	// 45 E/s, got 5, and stood 99 s against the 10 expected while a solar needing no energy waited (Comet +50, 12-15)
	if (handBP > 0.f) {
		const float handDraw = costE * handBP / ((Catalog::gBuildTime[d] > 1.f) ? Catalog::gBuildTime[d] : 1.f);
		// THE BANK PAYS AT THE BUILD'S OWN DRAW until it is empty, then the income left over does. Spread over the
		// lookahead as a trickle, an extractor due in 6 s on a 650 bank read 477 s, the commander left it at 4% and no
		// extractor stood for two minutes (plansync24 s1)
		const float net = inc - SmallerStepsE(handDraw, d);
		if (draw <= net)
			return bt;
		const float f = ((selfE > 0.f) && (selfE < costE)) ? (selfE / costE) : 1.f;
		// never more than the bank holds: the bill added back is in the owed sum only once the frame is counted
		float bankFree = Eco::ECur() - gPnOwedE + ((selfE > 0.f) ? selfE : 0.f);
		if (bankFree > Eco::ECur())
			bankFree = Eco::ECur();
		const float t1 = (bankFree > 0.f) ? (bankFree / (draw - net)) : 0.f;
		if (t1 >= bt * f)
			return bt;
		const float rest = costE * f - draw * t1;
		return (t1 + rest / ((net > 1.f) ? net : 1.f)) / f;
	}
	const float x = 1.f + (draw - eAvail) / inc;
	return (x > 1.f) ? (bt * x) : bt;
}

int gSmallStepAt = -1;
array<float> gSmallStepDraw;
array<int> gSmallStepOf;
// The energy per second of every step drawing now that is smaller than `step`: the working lines' products and the
// hands standing at a frame. A rising plant's first unit is not billed against that plant's own frame: it draws
// nothing until the frame stands.
float SmallerStepsE(float step, int notOf = -1)
{
	if (gSmallStepAt != ai.frame) {
		gSmallStepAt = ai.frame;
		gSmallStepDraw.resize(0);
		gSmallStepOf.resize(0);
		for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
			CCircuitUnit@ f = Factory::gFacUnits[fi];
			if ((f is null) || (f.circuitDef is null))
				continue;
			// A PLANT JUST STOOD, OR BETWEEN TWO UNITS, DRAWS FOR ITS NEXT ONE WITHIN SECONDS: read as idle, the commander
			// took a 500 E extractor the second the lab was done, the lab's first constructor drew the 30 E/s ahead of it
			// and the extractor stood 136 s for the 12 expected; that seed stalled 49-55% of its first four minutes and
			// made 422-434 metal a second at minute 20 to the other seeds' 538-815 (Mac economy games, 12-27)
			const bool working = LineWorking(f);
			if (!working && (Brain::FQIndex(f.id) >= 0) && !LineHeld(f))
				continue;
			const int fd = int(f.circuitDef.id);
			const array<int>@ pr = Catalog::BuildsOf(fd);
			float lo = -1.f;
			for (uint q = 0; q < pr.length(); ++q) {
				const int pd = pr[q];
				if (!Catalog::gMobile[pd] || (Catalog::gBuildTime[pd] <= 1.f)
					|| (working ? (f.CountQueued(Catalog::Def(pd)) <= 0) : (!Catalog::gBuilder[pd] || !Catalog::gAvailable[pd])))
					continue;
				const float e = Catalog::gBuildPower[fd] * Catalog::gCostE[pd] / Catalog::gBuildTime[pd];
				if ((lo < 0.f) || (e < lo))
					lo = e;
			}
			if (lo > 0.f) {
				gSmallStepDraw.insertLast(lo);
				gSmallStepOf.insertLast(-1);
			}
		}
		// ...and a plant still rising draws for its first unit before a step taken now is done: the commander took the
		// extractor six seconds before the lab stood and it took 129 s for the 9 expected (Mac plansync14 s1, 78% of the
		// first four minutes stalled)
		for (uint li = 0; li < Requests::gLive.length(); ++li) {
			IUnitTask@ lt = Requests::gLive[li];
			if ((lt is null) || (lt.buildDef is null) || (lt.target is null))
				continue;
			const int fd = int(lt.buildDef.id);
			if (Catalog::gMobile[fd] || (Catalog::gBuildsList[fd].length() == 0))
				continue;
			const array<int>@ pr = Catalog::BuildsOf(fd);
			float lo = -1.f;
			for (uint q = 0; q < pr.length(); ++q) {
				const int pd = pr[q];
				if (!Catalog::gMobile[pd] || (Catalog::gBuildTime[pd] <= 1.f) || !Catalog::gBuilder[pd] || !Catalog::gAvailable[pd])
					continue;
				const float e = Catalog::gBuildPower[fd] * Catalog::gCostE[pd] / Catalog::gBuildTime[pd];
				if ((lo < 0.f) || (e < lo))
					lo = e;
			}
			if (lo > 0.f) {
				gSmallStepDraw.insertLast(lo);
				gSmallStepOf.insertLast(fd);
			}
		}
		for (uint i = 0; i < gWorkers.length(); ++i) {
			CCircuitUnit@ u = gWorkers[i];
			if ((u is null) || (u.circuitDef is null))
				continue;
			IUnitTask@ t = u.task;
			if ((t is null) || (t.GetType() != Task::Type::BUILDER) || (t.buildDef is null) || (t.target is null))
				continue;
			const int bd = int(t.buildDef.id);
			const int ud = int(u.circuitDef.id);
			if ((Catalog::gBuildTime[bd] <= 1.f) || (Catalog::gCostE[bd] <= 0.f))
				continue;
			const float half = 8.f * float((Catalog::gFootX[bd] > Catalog::gFootZ[bd]) ? Catalog::gFootX[bd] : Catalog::gFootZ[bd]);
			if (u.GetPos(ai.frame).distance2D(t.GetBuildPos()) > Catalog::gBuildDist[ud] + half + 32.f)
				continue;
			gSmallStepDraw.insertLast(Catalog::gBuildPower[ud] * Catalog::gCostE[bd] / Catalog::gBuildTime[bd]);
			gSmallStepOf.insertLast(-1);
		}
	}
	float s = 0.f;
	for (uint i = 0; i < gSmallStepDraw.length(); ++i) {
		if ((gSmallStepDraw[i] < step) && ((notOf < 0) || (gSmallStepOf[i] != notOf)))
			s += gSmallStepDraw[i];
	}
	return s;
}

int gWlDrawAt = -1;
float gWlDraw = 0.f;
// The draw of the smallest step a working line has queued: the product it builds is one of these.
float WorkingLineDrawE()
{
	if (gWlDrawAt == ai.frame)
		return gWlDraw;
	gWlDrawAt = ai.frame;
	gWlDraw = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int fd = int(f.circuitDef.id);
		const array<int>@ pr = Catalog::BuildsOf(fd);
		float lo = -1.f;
		for (uint q = 0; q < pr.length(); ++q) {
			const int pd = pr[q];
			if (!Catalog::gMobile[pd] || (Catalog::gBuildTime[pd] <= 1.f) || (f.CountQueued(Catalog::Def(pd)) <= 0))
				continue;
			const float e = Catalog::gBuildPower[fd] * Catalog::gCostE[pd] / Catalog::gBuildTime[pd];
			if ((lo < 0.f) || (e < lo))
				lo = e;
		}
		if (lo > gWlDraw)
			gWlDraw = lo;
	}
	return gWlDraw;
}

// ENERGY THE BANK IS THROWING AWAY DISPLACES NOTHING: the share of a build's draw the spill covers costs what a converter
// would have made of it. At the spend mix's 0.35 m per E a converter's 1,150 E read 400 m while 17% of our energy spilled
// for four minutes and the release converted 68,000 E (Glacier 12-15)
float EBillM(int d, float bt)
{
	const float costE = Catalog::gCostE[d];
	if (costE <= 0.f)
		return 0.f;
	const float draw = costE / ((bt > 0.1f) ? bt : 0.1f);
	float f = gEExcessEma / draw;
	if (f > 1.f)
		f = 1.f;
	else if (f < 0.f)
		f = 0.f;
	const float cr = ConvRate();
	const float mpe = (gPoolMPerE > cr) ? gPoolMPerE : cr;
	return costE * (f * cr + (1.f - f) * mpe);
}

float StepSecWide(int d, float cost, float P, float bank, float bp, float eAvail, int k, int wide)
{
	float bt = Catalog::BuildSecondsAt(d, bp) / float(wide);
	if (bt < 0.1f)
		bt = 0.1f;
	float need = cost + EBillM(d, bt) - bank / float(k);
	if (need < 0.f)
		need = 0.f;
	float feed = (P > 0.01f) ? (need / P) : ETA_BIG;
	const float feedE = EnergyShareSec(d, bt, eAvail);
	if (feedE > feed)
		feed = feedE;
	return (feed > bt) ? feed : bt;
}

float StepSec(int d, float cost, float P, float bank, float bp, float eAvail, float handBP = 0.f)
{
	float bt = Catalog::BuildSecondsAt(d, bp);
	if (bt < 0.1f)
		bt = 0.1f;
	// THE ENERGY BILL IS METAL THE CONVERTERS DID NOT MAKE. Charged only as a
	// wait for energy to arrive, a 69,000 E reactor on an economy that lives
	// by conversion read as cheap: the energy it eats over its build is metal
	// income the sim went on counting (apexearth: "if you're building an
	// advanced fusion then you don't have as much energy to do the
	// conversion, which makes it so you don't have as much metal"). The pool's
	// own metal-per-energy rate turns the bill into the metal it displaces.
	float need = cost + EBillM(d, bt) - bank;
	if (need < 0.f)
		need = 0.f;
	float feed = (P > 0.01f) ? (need / P) : ETA_BIG;
	const float feedE = EnergyShareSec(d, bt, eAvail, handBP);
	if (feedE > feed)
		feed = feedE;
	return (feed > bt) ? feed : bt;
}

// What feeds an energy bill: the whole income, as the metal arm reads the
// whole metal income -- the ladder displaces today's spending on both sides.
// Netting the pull off read ~1 e/s under any build and priced a lab at its
// energy cost in seconds.
float EtaEnergyAvail()
{
	const float e = EtaEnergyFree(true);
	return (e > 1.f) ? e : 1.f;
}

// THE DEMAND ALREADY UNMET STAYS IN THE LADDER: floored at zero, a pull three times the income read the same as an
// even one, so the next extractor's 500 E was priced as if it drew the whole income alone (29 s; it took 83) and three
// extractors and a lab went before the first solar (Comet 12-15, minute 1)
float EtaEnergyNet()
{
	// ...less what is drawn now: LineDrainE counts only idle lines (a working one's draw "is in the pull"), and nothing
	// here took the pull, so a lab lathing constructors left 34 E/s read as free while every frame stalled. The pull
	// as measured, converters aside (they eat only what is spare); a working line priced at its dearest product read
	// a stall at 1,300 E banked.
	// ...THE PULL OVER TIME, not this tick's: it jumps as each frame starts or stops drawing, and a lab's stand time
	// read 16 s one round and 955 the next, so it was started on one reading and left on the next (Carrot 12-14)
	return EtaEnergyFree(false);
}

float EtaEnergyFree(bool floored)
{
	float e = Eco::EInc() + EMakeInFlight() - (LineDrainE() + EPullSmooth()) * PaceK();
	if (floored && (e < 0.f))
		e = 0.f;
	const float look = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	// the bank less what the standing frames still owe: at minute 0.5 the lab owed 900 E of a 26 E bank, and the
	// ladder read 45 E/s free and ranked a solar a fifth of an extractor while every frame stalled
	// ...only down to an empty bank: owed past it is paid from income over the frames' own time, beside a new build, and
	// the wait behind them is the queue's (PnScore's hold). Subtracted whole, 7,000 E owed read -230 E/s and put every
	// lab 960 s away while 79 m/s went to the bank (Carrot 12-14, minute 11)
	const float bankFree = Eco::ECur() - gPnOwedE;
	if (bankFree > 0.f)
		e += bankFree / ((look > 1.f) ? look : 30.f);
	return e;
}

// The share of the fleet's lathe that can walk to a spot. A nano turret adds
// build power the claim and upgrade rungs cannot use, and crediting it to
// them bought 14 nano turrets in the first twelve minutes of a 172-spot map
// while six constructors held the whole claim ladder (Carrot, 2026-09-08).
int   gMbsFrame = -1;
int   gMbsOwn = -1;
float gMbsVal = 1.f;
float MobileBPShare()
{
	if ((gMbsFrame == ai.frame) && (gMbsOwn == gOwnStamp))
		return gMbsVal;
	gMbsFrame = ai.frame;
	gMbsOwn = gOwnStamp;
	gMbsVal = MobileBPShareNow();
	return gMbsVal;
}

float MobileBPShareNow()
{
	float mobile = 0.f;
	float all = 0.f;
	const array<int>@ _own16 = OwnedDefs();
	for (uint _oi16 = 0; _oi16 < _own16.length(); ++_oi16) {
		const uint c = uint(_own16[_oi16]);
		const int d = int(c);
		// A nano turret is not IsBuilder() (no build options), and it is
		// the static lathe this share exists to see: gated on gBuilder it
		// read 1.0 for every team with any number of turrets standing.
		if ((gOwnCount[c] <= 0) || (Catalog::gBuildPower[d] <= 0.f))
			continue;
		if (Catalog::gMobile[d] && !Catalog::gBuilder[d])
			continue;
		if (!Catalog::gMobile[d] && (Catalog::gBuildsList[d].length() > 0))
			continue;   // a factory
		const float bpd = float(gOwnCount[c]) * Catalog::gBuildPower[d];
		all += bpd;
		if (Catalog::gMobile[d])
			mobile += bpd;
	}
	return (all > 0.f) ? (mobile / all) : 1.f;
}

// METAL WE CANNOT SPEND IS NOT POWER. Every build draws energy with its metal, at the mix our spending really draws
// (the two demand peaks, measured the same way); metal income past what our energy can spend alongside it only fills
// the bank. Counted whole, the ladder reached its target on extractors alone while energy sat empty a third of the
// game and the bank overflowed, and no generator or lab ever came first.
float SpendRatioE()
{
	TrackEPull();
	TrackMPull();
	// Before anything has been spent the ratio is the frames we have started: unmeasured it read 0, and with it the
	// metal no energy could spend counted whole; the opening (a 950 E lab, 500 E extractors on 45 E/s) is when it
	// binds most (his 12-13: metal is worth nothing without the energy to spend it).
	// WHAT WE ARE SPENDING NOW, the frames we have started with it: the demand peaks of each currency came from
	// different moments (the lab's 950 E / 500 m frame set the opening's ratio near 2), so 55 E/s read as feeding
	// 11 m/s of building while extractor frames (500 E / 50 m) stalled for most of four minutes (12-13)
	// ...but only until anything draws: the frames drawing are already in the pull, and a stall slows every draw by
	// one factor, so the pull's own ratio is the mix our money goes to. The backlog added at 30 s read the queue of
	// extractor and solar frames (10 E/m) as where metal goes; we spent 21 E per metal, read 10-15, saw 0-35 m/s of
	// 240 locked while 36% spilled, and energy lost to extractors all game (Carrot 12-14, half v0.5.28's energy)
	const float mp = MPullSmooth();
	const float ep = EPullSmooth() - UpkeepDrainE();
	if ((mp > 0.5f) && (ep > 1.f))
		return ep / mp;
	const float m = mp + gPnOwedM / 30.f;
	const float e = ep + gPnOwedE / 30.f;
	if ((m > 0.5f) && (e > 1.f))
		return e / m;
	if ((gMDemandPk < 1.f) || (gEDemandPk < 1.f))
		return 0.f;
	return gEDemandPk / gMDemandPk;
}

// ENERGY THAT RUNS BUILDINGS BUILDS NOTHING: an extractor draws 3 E/s, a moho 20, for as long as it stands. Counted
// as income free to build with, 1,400 E/s read as spending all 123 m/s while 500 of it ran ~100 extractors and a
// fifth of our metal spilled from a full bank (Carrot 12-14, minute 14.5: locked 0, spilled 22%).
int gUpkFrame = -1, gUpkStamp = -1;
float gUpkVal = 0.f;
float UpkeepDrainE()
{
	if ((gUpkFrame == ai.frame) && (gUpkStamp == gOwnStamp))
		return gUpkVal;
	gUpkFrame = ai.frame;
	gUpkStamp = gOwnStamp;
	float e = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int d = own[i];
		if (gOwnCount[d] <= 0)
			continue;
		const float u = Catalog::gUpkeepE[d] - Catalog::gConvCapacity[d];
		if (u > 0.f)
			e += float(gOwnCount[d]) * u;
	}
	gUpkVal = e;
	return e;
}

float LockedM(float m, float e, float r)
{
	if (r <= 0.f)
		return 0.f;
	const float x = m - e / r;
	return (x > 0.f) ? x : 0.f;
}

// One unit of rung j at this state: its power less the metal it locks, or plus the metal its energy frees.
float RungEff(Pool@ p, int j, float P, float mL, float eL, float rS, float lk)
{
	if (p.army[j] > 0.f)
		return P * p.army[j];
	const float gE = p.makeE[j];
	float gM = p.gain[j] - gE * ConvRate();
	if (gM < 0.f)
		gM = 0.f;
	return p.gain[j] - (LockedM(mL + gM, eL + gE, rS) - lk);
}

// A LAB'S CONSTRUCTOR STREAM IS PAID OUT OF THE SAME FEED AS THE RUNGS: charged its energy and not its metal, the advanced
// lab's constructors read as free hands, and the lab now beat the lab later by 25-70 s at 20-34 m/s (12-16 batches)
float EtaConDraw(float P, float draw)
{
	const float left = P - ((draw > 0.f) ? draw : 0.f);
	return (left > 0.5f) ? left : 0.5f;
}

float LadderRun(Pool@ p, float P, float bank, float bp, float bpMob, float eAvail, float target, int consumed,
		float mL = 0.f, float eL = 0.f, float rS = 0.f, float deferHead = 0.f)
{
	if (p is null)
		return ETA_BIG;
	array<int> n = p.n;   // the ladder eats this copy, not the cached pool
	// a rung's lathe record and whether we can build it do not change during a walk and are the same for every rung
	// of one def; read at every step for every rung they were most of the walk's calls
	array<float> rEff(n.length());
	array<bool> rCan(n.length());
	array<int> dIdx(n.length());
	array<int> dDefs;
	array<uint> dFirst;
	for (uint c = 0; c < n.length(); ++c) {
		int k = dDefs.find(p.def[c]);
		if (k < 0) {
			k = int(dDefs.length());
			dDefs.insertLast(p.def[c]);
			dFirst.insertLast(c);
			rEff[c] = Requests::EffBPFor(p.def[c]) + gLadderAddBP;
			rCan[c] = CanBuildEver(p.def[c]);
		} else {
			rEff[c] = rEff[dFirst[k]];
			rCan[c] = rCan[dFirst[k]];
		}
		dIdx[c] = k;
	}
	array<int> seenAt(dDefs.length(), -1);
	array<int> sjAt(n.length(), -1);
	array<float> sjOf(n.length());
	// the deferred lab is shared by every upgrade it unlocks: a rung weighing whether to take it carries its share, the
	// whole head is paid when it is taken. Charged whole to the first upgrade, the plan never took the lab and filled
	// with ten advanced solars instead (pn-techpath, 12-16)
	float deferKey = 0.f;
	if (deferHead > 0.f) {
		int nt = 0;
		for (uint c = 0; c < n.length(); ++c)
			if ((n[c] > 0) && (n[c] < ETA_INF_N) && !rCan[c])
				nt += n[c];
		deferKey = deferHead / float((nt > 1) ? nt : 1);
	}
	if (consumed > 0) {
		for (uint c = 0; c < n.length(); ++c) {
			if ((p.def[c] == consumed) && (n[c] > 0) && (n[c] < ETA_INF_N)) {
				PoolTake(p, n, c, 1);
				break;
			}
		}
	}
	float t = 0.f;
	uint i = 0;
	int steps = 0;
	float conFrozen = -1.f;
	// EVERY RUNG IS WALKED TO. The first move charges its own walk; the rest of
	// the ladder arrived free, so ten winds and one advanced solar read as the
	// same time and the ladder preferred the winds (measured: 179 of 386
	// disagreements with the market were advsol -> wind). The fleet's own
	// measured wait from committing to breaking ground, spread across the hands
	// that walk in parallel -- the same way build time is already spread across
	// the fleet's lathe.
	const float lat = RungWalkS();
	// RUNGS ARE TAKEN IN BATCHES, not one at a time. A step budget spent one
	// solar or one claim at a time cannot reach a target that scales with the
	// economy: measured at P=63.6 against a target of 254.4, the walk ran out of
	// steps among the open claims and returned "unreachable", which silently
	// switched the whole objective off exactly when the economy got big. Each
	// batch is sized to grow the economy by ETA_CHUNK, so the work is bounded
	// whatever the pool holds. Priced at the batch's STARTING power, which
	// understates the speedup within a batch and so overestimates time -- the
	// conservative direction.
	const float rate = ConvRate();
	float lk = LockedM(mL, eL, rS);
	while ((P - lk < target) && (steps < ETA_MAX_STEPS)) {
		while ((i < n.length()) && (n[i] <= 0))
			++i;
		if (i >= n.length())
			return ETA_BIG;   // nothing left on the board that grows
		const float Pe = P - lk;
		// THE NEXT RUNG IS THE FASTEST ONE NOW, at this step's power, bank and energy feed, and by the power it ADDS: what
		// it makes less what it locks for want of energy, plus what its energy frees. By the raw metal, a solar-first path
		// took two extractors at +0.5 each with nothing to spend them, read 438 s against 122, and the solar never came
		// (his watch game 12-13: a solar speeds every build we have, an extractor without energy speeds none).
		int c = int(i);
		float ge = 0.f;
		{
			// METAL AND ENERGY ARE BOUGHT TOGETHER: a claim the energy cannot spend is priced with the generators that
			// let it spend, its whole metal over both times. Alone, an extractor with no energy and a solar with nothing
			// held back both read near zero; the solar path took eight solars at 0.25 power each and lost 249 s to 155,
			// so every plan put the extractor first and the solars it promised never came (his 12-13: metal, energy and
			// build power are worth nothing apart)
			int gd = -1;
			float gS = 0.f, gMk = 0.f, gG = 0.f;
			if (rS > 0.f) {
				float best = ETA_BIG;
				for (uint j = i; j < n.length(); ++j) {
					if ((n[j] <= 0) || (p.makeE[j] <= 0.f) || (p.army[j] > 0.f))
						continue;
					const float rb0 = p.mob[j] ? bpMob : bp;
					const float sj = StepSec(p.def[j], p.cost[j], P, bank, ((rEff[j] > 1.f) && (rEff[j] < rb0)) ? rEff[j] : rb0, eAvail)
							+ (((deferHead > 0.f) && !rCan[j]) ? deferKey : 0.f);
					sjAt[j] = steps;
					sjOf[j] = sj;
					if (sj / p.makeE[j] < best) {
						best = sj / p.makeE[j];
						gd = int(j);
						gS = sj;
						gMk = p.makeE[j];
						gG = p.gain[j];
					}
				}
			}
			// rungs of one def cost and make the same and stand in the pool best gain first, so the first one standing
			// is the one that def can offer: every held extractor's upgrade read at every step made a plan ~1 ms
			float kBest = ETA_BIG;
			for (uint j = i; j < n.length(); ++j) {
				if ((n[j] <= 0) || (seenAt[dIdx[j]] == steps))
					continue;
				seenAt[dIdx[j]] = steps;
				const float raw = (p.army[j] > 0.f) ? (P * p.army[j]) : p.gain[j];
				const float gj = (rS > 0.f) ? RungEff(p, int(j), P, mL, eL, rS, lk) : raw;
				const float rb = p.mob[j] ? bpMob : bp;
				const float sj = (sjAt[j] == steps) ? sjOf[j]
						: (StepSec(p.def[j], p.cost[j], P, bank, ((rEff[j] > 1.f) && (rEff[j] < rb)) ? rEff[j] : rb, eAvail)
						+ (((deferHead > 0.f) && !rCan[j]) ? deferKey : 0.f));
				float kj = (gj > 0.0001f) ? (sj / gj) : ETA_BIG;
				float gUse = gj;
				if ((gd >= 0) && (int(j) != gd) && (gj < raw * 0.999f)) {
					const float nG = (raw - gj) * rS / gMk;
					const float gB = raw + nG * (gG - gMk * rate);
					const float kb = (gB > 0.0001f) ? ((sj + nG * gS) / gB) : ETA_BIG;
					if (kb < kj) {
						kj = kb;
						gUse = raw;
					}
				}
				if (gUse <= 0.0001f)
					continue;
				if (gLadderTrace && (p.makeE[j] > 0.f) && (gLadderTraceS.length() < 900))
					gLadderTraceS += " ?" + Catalog::Def(p.def[j]).GetName() + ":" + formatFloat(sj, "", 0, 1) + "/" + formatFloat(gj, "", 0, 2) + "/" + formatFloat(raw, "", 0, 2) + "=" + formatFloat(kj, "", 0, 1);
				if (kj < kBest) {
					kBest = kj;
					c = int(j);
					ge = gUse;
				}
			}
			if (kBest >= ETA_BIG)
				return ETA_BIG;   // nothing left that adds power
		}
		const float g = (p.army[c] > 0.f) ? (P * p.army[c]) : p.gain[c];
		const float gE = (p.army[c] > 0.f) ? 0.f : p.makeE[c];
		float gM = (p.army[c] > 0.f) ? 0.f : (g - gE * rate);
		if (gM < 0.f)
			gM = 0.f;
		float want = Pe * ETA_CHUNK;
		if (Pe + want > target)
			want = target - Pe;
		int k = int(want / ge) + 1;
		// a generator's batch stops once the locked metal is freed, where its worth falls back to conversion; a claim
		// batch that outruns the energy is credited only what can be spent (lk2 below), the next generator the rest
		if ((rS > 0.f) && (lk > 0.f) && (gE > 0.f)) {
			const int ku = int(lk * rS / gE) + 1;
			if (k > ku)
				k = ku;
		}
		if (k > n[c])
			k = n[c];
		// THE LAB WHEN ITS RUNGS COME UP: a plan that has not started it may still build it the moment the next rung needs
		// it, paying its head then. Without that a plan read the tier as never, and the lab now beat a path that
		// would have taken the same moves with the lab after them (his 12-16 BARb watch: the lab at 6-10 minutes on 20 m/s,
		// its first advanced rung ten steps behind the basic ones)
		if ((deferHead > 0.f) && !rCan[c]) {
			// ...priced as the tech first move prices its own head, at the income the plan has reached by then
			const int dl = gEtaDeferLab;
			if ((gEtaDeferPreD > 0) && !PlantLeadsToPool(consumed)) {
				const int pd = gEtaDeferPreD;
				if (!gEtaDeferPreOwned) {
					const float pS = StepSec(pd, Catalog::gCostM[pd], P, bank, gEtaDeferBP1, eAvail);
					t += pS;
					eAvail = EbSpend(pS, Catalog::gCostE[pd]);
					bank = BankAfter(pd, 1, bank);
				}
				if (gEtaDeferPreConD > 0) {
					const float fbp = Catalog::gBuildPower[pd];
					const float cS = StepSec(gEtaDeferPreConD, Catalog::gCostM[gEtaDeferPreConD], P, bank, (fbp > 1.f) ? fbp : 1.f, eAvail);
					t += cS;
					eAvail = EbSpend(cS, Catalog::gCostE[gEtaDeferPreConD]);
					bank = BankAfter(gEtaDeferPreConD, 1, bank);
				}
			}
			const float lS = StepSec(dl, Catalog::gCostM[dl], P, bank, gEtaDeferBP1, eAvail);
			t += lS / gEtaDeferSurv;
			eAvail = EbSpend(lS, Catalog::gCostE[dl]);
			bank = BankAfter(dl, 1, bank);
			if (gEtaDeferConD > 0) {
				const float lbp = Catalog::gBuildPower[dl];
				const float lcS = StepSec(gEtaDeferConD, Catalog::gCostM[gEtaDeferConD], P, bank, (lbp > 1.f) ? lbp : 1.f, eAvail);
				t += lcS;
				eAvail = EbSpend(lcS, Catalog::gCostE[gEtaDeferConD]);
				bank = BankAfter(gEtaDeferConD, 1, bank);
			}
			gLadderTierRate = gEtaDeferRate;
			gLadderTierConBP = gEtaDeferConBP;
			gLadderTierT0 = t;
			gEbF -= gEtaDeferConE * gEtaDeferRate;
			eAvail = EbSpend(0.f, 0.f);
			if (gEtaDeferConD > 0)
				P = EtaConDraw(P, Catalog::gCostM[gEtaDeferConD] * gEtaDeferRate);
			if (gLadderTrace)
				gLadderTraceS += " lab@" + int(t);
			deferHead = 0.f;
		}
		// A rung nothing we own can build yet is the new tier's: its hands
		// are the lab's first constructor and the ceiling hands we hold, not
		// the fleet (gLadderTierBP, set by the tech first move).
		const bool tierRung = p.mob[c] && !rCan[c] && (gLadderTierBP > 0.f);
		const float tierMade = gLadderTierRate * ((t > gLadderTierT0) ? (t - gLadderTierT0) : 0.f);
		// ...OR WHEN THE LIST OWES NO MORE HANDS: a seat holding 53 hands for a list that needed 27 stood a second, third
		// and fourth advanced air plant for the constructors each would add (8v8 Isthmus 12-28)
		if ((conFrozen < 0.f) && (gLadderConRate > 0.f) && (gEtaConOwed >= 0.f) && (gLadderConBP > 1.f)
			&& (gLadderConRate * t * gLadderConBP >= gEtaConOwed))
		{
			conFrozen = gEtaConOwed / gLadderConBP;
			P += gLadderConCutP;
			mL += gLadderConCutM;
			eL += gLadderConCutE;
			gEbF += gLadderConCutE;
			eAvail = EbSpend(0.f, 0.f);
			if (gLadderTrace)
				gLadderTraceS += " owed" + int(conFrozen) + "@" + int(t);
		}
		const float conMade = (conFrozen >= 0.f) ? conFrozen : (gLadderConRate * t);
		const float rbp = p.mob[c]
				? (tierRung ? (gLadderTierBP + tierMade * gLadderTierConBP) : (bpMob + conMade * gLadderConBP))
				: bp;
		// k units are fed one after another but lathed side by side: 127
		// winds read 1,400 s serial when twenty hands stand them in ~70,
		// and every head that trimmed that tail by a few power -- a fusion
		// over a moho -- won the ladder on it.
		int handsC = p.hands[c];
		if (tierRung)
			handsC += int(tierMade);
		else if (p.mob[c])
			handsC += int(conMade);
		const int wide = (k < handsC) ? k : handsC;
		// ...SIDE BY SIDE THEY SHARE ONE FLEET: each unit lathed at the crew one build has measured (a home solar
		// crowded by nanos, 700-1,500 BP) times every hand building one read the fleet's lathe many times over -- 16
		// solars in 2 s, so a plain solar beat every advanced solar and reactor (104 solars to 19, Carrot 12-14)
		float bpEach = ((rEff[c] > 1.f) && (rEff[c] < rbp)) ? rEff[c] : rbp;
		if ((wide > 1) && (bpEach * float(wide) > rbp))
			bpEach = rbp / float(wide);
		const float stepS = StepSecWide(p.def[c], p.cost[c], P, bank, bpEach, eAvail, k, (wide > 0) ? wide : 1);
		float rlat = lat;
		if (p.mob[c] && (Catalog::gExtractsM[p.def[c]] > 0.f) && (gPoolSpotWalkS > 0.f)) {
			// ...SHARED BY THE HANDS THE PLAN HAS BY THEN, the ones it has made too: over today's alone, a lab's constructors
			// shortened no walk, and the commander built a solar, an extractor and two towers before the lab at 1.1 min
			// while v0.5.28's stood at 0.3 (25-29 extractors at minute 5 to our 13-21, 4v4 Comet 12-20)
			const float walkers = float(aiBuilderMgr.GetWorkerCount()) + (tierRung ? tierMade : conMade);
			rlat += gPoolSpotWalkS / ((walkers < 1.f) ? 1.f : walkers);
			// THE LAB STOPS MAKING HANDS WHEN HANDS NO LONGER HOLD THE CLAIMS BACK: once the walk shared over them is
			// shorter than the metal a claim waits on, its metal goes back to the claims. Drawn to the target, a lab's
			// constructors took 2 of 3 m/s for the whole plan, each extractor after it waited 100-190 s on metal, and
			// the lab read 4x slower than the commander alone (Comet 4v4 12-22, lab at 0.9 min to v0.5.28's 0.3)
			if (!tierRung && (gLadderConRate > 0.f) && (conFrozen < 0.f) && (rlat - lat <= stepS)) {
				conFrozen = conMade;
				P += gLadderConCutP;
				mL += gLadderConCutM;
				eL += gLadderConCutE;
				gEbF += gLadderConCutE;
				eAvail = EbSpend(0.f, 0.f);
				if (gLadderTrace)
					gLadderTraceS += " hands" + int(conMade) + "@" + int(t);
			}
		}
		if (gLadderTrace)
			gLadderTraceS += " " + Catalog::Def(p.def[c]).GetName() + "x" + k
				+ "@" + int(stepS) + "+" + int(rlat) + "(P" + int(Pe) + ",bp" + int(bpEach) + ",e" + int(eAvail) + ",mpe" + formatFloat(gPoolMPerE, "", 0, 3) + ",bk" + int(bank) + ")";
		const float lk2 = LockedM(mL + float(k) * gM, eL + float(k) * gE, rS);
		const float dPe = float(k) * g - (lk2 - lk);
		// The last batch is charged for the power still needed, not for the
		// whole unit: a target 7 power past four afus read a fifth (1,392 s),
		// and that overshoot -- not the rungs -- decided fusion over moho.
		float fill = 1.f;
		if ((target > Pe) && (dPe > target - Pe))
			fill = (target - Pe) / dPe;
		t += float(k) * (stepS + rlat) * fill;
		gLadderLatS += float(k) * rlat * fill;
		EbSpend(float(k) * (stepS + rlat) * fill, float(k) * Catalog::gCostE[p.def[c]] * fill);
		bank = BankAfter(p.def[c], k, bank);
		P += float(k) * g;
		mL += float(k) * gM;
		eL += float(k) * gE;
		lk = lk2;
		gEbF += float(k) * p.makeE[c];
		eAvail = EbSpend(0.f, 0.f);
		PoolTake(p, n, c, k);
		++steps;
	}
	return (P - lk >= target) ? t : ETA_BIG;
}

// THE LATHE A RUNG REALLY GETS. The fleet's whole build power is what the
// serial ladder assumes for every rung, and for a field of solars that is
// fair -- twenty hands on twenty panels. One reactor cannot use twenty hands,
// and the crew that turns up is fewer still than the cap admits: the measured
// effective lathe per def (Requests::EffBPFor) is what we have finished at,
// and once one has finished it is the number, for the first move and for
// every later rung of the same def alike.
// ...plus the lathe the first move ADDS: the cap swallowed a nano's addBP
// whole, so the ladder could never prefer a turret and the one eco ticket
// never carried it -- a wind at v=4.65 beat the nano at v=51.72, and one
// turret stood while the bank overflowed (his 8v8, 2026-09-11).
float gLadderAddBP = 0.f;
// The new tier's mobile lathe once a tech first move stands: the lab's first
// constructor plus the ceiling hands already owned. 0 = not a tech plan.
float gLadderTierBP = 0.f;
// ...and the lab goes on making them: constructors a second, and the lathe each adds (one T2 hand held for the whole
// plan read the advanced economy slower than T1 at 4x, 8x and 16x targets: Carrot 12-14, lab-first 1,044 s to 858)
float gLadderTierRate = 0.f;
float gLadderTierConBP = 0.f;
// A FIRST PLANT'S CONSTRUCTORS: hands for the rungs we can already build, a second at the plant's lathe or at the
// feed, whichever is slower. Priced as army alone, the first plant read nothing until income rose; on Supreme
// Isthmus the commander built alone for 5 minutes beside a full bank (12-15)
int gEtaPlantConD = -1;
AIFloat3 gEtaPlantConAt;
float gEtaOldRate = 0.f, gEtaOldBP = 0.f, gEtaOldM = 0.f, gEtaOldE = 0.f;
float gLadderConRate = 0.f;
float gEtaConOwed = -1.f;   // build power of hands the plan's list still owes; under 0 = not measured
float gLadderConCutP = 0.f, gLadderConCutM = 0.f, gLadderConCutE = 0.f;
float gLadderConBP = 0.f;

// THE SHARE OF THE SPOTS NOT OURS THAT A CONSTRUCTOR BORN AT `from` CAN STAND WITHIN BUILD RANGE OF: its hands claim
// only those. Counted whole, a shipyard at minute 1 read 1.01 of the economy row on Supreme Isthmus for ship
// constructors that then failed 370-500 land extractors a game, and the seat sat at 30 m/s against BARb's 250 (12-18)
array<int> gConReachD;
array<int> gConReachAt;
array<float> gConReachS;
float ConReachShare(int conD, const AIFloat3& in from)
{
	if ((conD <= 0) || !OnMap(from))
		return 1.f;
	CacheSpots();
	int k = gConReachD.find(conD);
	if ((k >= 0) && (ai.frame - gConReachAt[k] < 30 * SECOND))
		return gConReachS[k];
	CCircuitDef@ cd = Catalog::Def(conD);
	const float r = Catalog::gBuildDist[conD] + 64.f;
	int n = 0, ok = 0;
	for (uint i = 0; i < gAllSpots.length(); ++i) {
		if (LedgerFind(int(i)) >= 0)
			continue;
		++n;
		if (ai.CanDefReachAt(cd, from, gAllSpots[i], r))
			++ok;
	}
	const float s = (n > 0) ? (float(ok) / float(n)) : 1.f;
	if (k < 0) {
		AiLog("apex: con-reach t=" + ai.teamId + " " + cd.GetName() + " from=" + int(from.x) + "," + int(from.z)
			+ " spots=" + ok + "/" + n);
		gConReachD.insertLast(conD);
		gConReachAt.insertLast(ai.frame);
		gConReachS.insertLast(s);
	} else {
		gConReachAt[k] = ai.frame;
		gConReachS[k] = s;
	}
	return s;
}
// the last plan's first move: its seconds, and the fleet lathe it ran at (eta-tech-trace)
float gEtaHeadS = 0.f, gEtaHeadBP = 0.f;   // the last plan's first move: its seconds, and the fleet lathe it ran at
int gEtaTechTraceAt = 0;
bool gLadderTrace = false;
string gLadderTraceS;
float CeilingHandsBP()
{
	float bpc = 0.f;
	const array<int>@ _own17 = OwnedDefs();
	for (uint _oi17 = 0; _oi17 < _own17.length(); ++_oi17) {
		const uint c = uint(_own17[_oi17]);
		const int d = int(c);
		if ((gOwnCount[c] <= 0) || !Catalog::gMobile[d] || !Catalog::gBuilder[d])
			continue;
		if (ReachesCeiling(d))
			bpc += float(gOwnCount[c]) * Catalog::gBuildPower[d];
	}
	return bpc;
}
// The latency the last EtaWithN plan carried: the part of its seconds that is
// a per-order guess, not lathe or feed -- the resolution two plans can be
// told apart at.
float gLadderLatS = 0.f;
// THE PLAN IS LATHED BY THE FLEET'S OWN HANDS, not by the share of it that folds onto another's build (EffBP(0)): read
// that way, one commander's 300 lathed every rung at 54, the lab read 95 s for his 16, and he built a solar, towers and an
// extractor before it while v0.5.28's lab stood at 0.3 min (4v4 Comet 12-20)
float EtaFleetBP()
{
	return BPCapacity() * (80.f / 7.f);
}

float RungBP(int d, float bp)
{
	const float eff = Requests::EffBPFor(d) + gLadderAddBP;
	return ((eff > 1.f) && (eff < bp)) ? eff : bp;
}

float RungWalkS()
{
	const int workers = int(aiBuilderMgr.GetWorkerCount());
	return Requests::StartLatencyS() / float((workers < 1) ? 1 : workers);
}

// Seconds to the target if we start by building def d (0 = follow the ladder as
// it stands). addBP is how a lathe helps: it buys HANDS, not income, and shows
// its value only where the ladder is build-bound rather than feed-bound.
// A crew the caller has decided to dedicate is the first move's lathe as it stands, not capped by past builds.
bool gEtaCrewDecided = false;
// How long the economy as it stands takes to stand d: the plan's first step, over its survival, as EtaWithN prices it.
float EtaHeadSec(int d, float crewBP = 0.f)
{
	float P = gEtaSnapOn ? gSnP : EcoPowerM();
	if (P < 0.5f)
		P = 0.5f;
	float bp = gEtaSnapOn ? gSnBp : EtaFleetBP();
	if (bp < 1.f)
		bp = 1.f;
	float bp1 = ((crewBP > 1.f) && (crewBP < bp)) ? crewBP : RungBP(d, bp);
	float surv = TechSurvival(d, bp);
	if (surv < 0.05f)
		surv = 0.05f;
	// ...ITS ENERGY AS ITS METAL: the income less the standing lines' draw, beside the builds now lathing, not after them;
	// the wait behind those is PnScore's hold. Fed only what their pull left, a vehicle plant read 20 s one round and
	// 1,600 the next with 2,500 E banked at 800 E/s, and 4-8k metal sat in the bank at minute 20 (Carrot 12-14)
	float e = PnLinesLeaveE() + EMakeInFlight();
	const float look = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float bankFree = Eco::ECur() - gPnOwedE;
	if (bankFree > 0.f)
		e += bankFree / ((look > 1.f) ? look : 30.f);
	if (e < 1.f)
		e = 1.f;
	return StepSec(d, Catalog::gCostM[d], P, gEtaSnapOn ? gSnBank : Eco::MCur(), bp1, e) / surv;
}

float EtaWith(int d, float gainM, float addBP, bool tech, float crewBP = 0.f)
{
	return EtaWithN(d, gainM, addBP, tech, 1, crewBP);
}

// The first move taken k times over. A single wind against a single advanced
// solar is not a comparison: the ladder's cheap rungs make up the difference in
// power at almost no cost, so the smaller first step always won on step cost
// alone and the economy was told to build winds. Candidates are compared at the
// ladder's own batch size -- enough of each to grow the economy by ETA_CHUNK --
// so twenty winds pay twenty walks, twenty cells and twenty energy bills
// against one advanced solar's (apexearth: "concentrated efforts on advsol
// might look even better").
// firstBP: the lathe that will actually stand on the first move -- the crew the
// request layer will admit plus the nano turrets in reach -- when the caller
// knows it. The fleet's whole build power put an advanced fusion up in 104 s in
// the simulator; two T2 constructors took 15 minutes over it in the game.
// THE SHARE OF THE FIRST MOVE STILL TO BUILD: a frame a third built is charged the rest, not a fresh start (a solar 34%
// built read 503 s against a fresh extractor's 186, and a lone hand left it, four times in two minutes, 12-13)
float gEtaHeadLeft = 1.f;
// THE PLAN AFTER THE FIRST MOVE is a function of the state the move leaves: twenty solar sites and every running frame
// of one def replayed the same ladder, ~150 runs every 2 s and 600 ms passes in his watch game (12-13). Kept for one
// frame, keyed on every input the walk reads.
int gTailAt = -1;
int gEtaRunN = 0;
// ONE SNAPSHOT OF THE ECONOMY PRICES A WHOLE PLANNER ROUND: its projects are priced over several frames, and read live
// each would see a slightly different bank and miss the plan the one before it already walked.
bool gEtaSnapOn = false;
int gSnId = 0;
float gSnP = 0.f, gSnRS = 0.f, gSnMInc = 0.f, gSnEL = 0.f, gSnEA = 0.f, gSnBank = 0.f, gSnBp = 0.f, gSnMob = 0.f, gSnEBank = 0.f;
// THE ENERGY BANK IS SPENT ONCE: read as a flow of bank/lookahead beside every step, three extractors and a lab each
// drew the same 1,000 E and the first solar waited until it was gone (Comet vs BARb 12-18: energy 21 of 1,100 at
// minute 1.5 with 1,000 metal unspent, v0.5.28 3 solars by then). The walk carries the free flow and the bank apart;
// each step's bill comes out of the bank and the flow over the step refills it, up to storage.
float gEbF = 0.f, gEbB = 0.f, gEbLook = 30.f, gEbCap = 0.f;
void EbBegin(float eAvail)
{
	const float lk = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	gEbLook = (lk > 1.f) ? lk : 30.f;
	float b = gEtaSnapOn ? gSnEBank : (Eco::ECur() - gPnOwedE);
	gEbB = (b > 0.f) ? b : 0.f;
	gEbF = eAvail - gEbB / gEbLook;
	gEbCap = Eco::EStor();
}
float EbSpend(float s, float costE)
{
	gEbB += gEbF * s - costE;
	if (gEbB < 0.f)
		gEbB = 0.f;
	if ((gEbCap > 0.f) && (gEbB > gEbCap))
		gEbB = gEbCap;
	return gEbF + gEbB / gEbLook;
}
// THE ECONOMY AT ITS SUSTAINED RATES, over the lookahead the bank is spent over: read at the instant, the plan with no
// start swung 182 -> 526 -> 662 s in a minute as frames started, finished and were raided, and an advanced lab priced at
// one moment beat the no-start plan read at another (Red Comet +0 vs BARb, 12-16: the lab at 13-30 m/s every game)
int gSnAt = -1;
float SnEma(float prev, float now, float w)
{
	return (gSnAt < 0) ? now : (prev + (now - prev) * w);
}
void EtaSnapTake()
{
	++gSnId;
	const float lk = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float look = (lk > 1.f) ? lk : 30.f;
	// ...over no more time than the game has run: over a lookahead that started before income did, the opening read a
	// quarter of the power it had (0.5 m/s to 2.0 at 15 s), every claim waited on metal, and the lab that brings hands
	// lost to the commander alone until minute 0.9 (Comet 4v4 12-22)
	const float ran = float(ai.frame) / float(SECOND);
	const float win = ((ran > 1.f) && (ran < look)) ? ran : look;
	float w = (gSnAt < 0) ? 1.f : (float(ai.frame - gSnAt) / float(SECOND) / win);
	if (w > 1.f)
		w = 1.f;
	gSnP = SnEma(gSnP, EcoPowerM(), w);
	gSnRS = SpendRatioE();
	gSnMInc = SnEma(gSnMInc, SustainedMInc(), w);
	gSnEL = SnEma(gSnEL, Eco::EInc() - ConvKeptE() - UpkeepDrainE(), w);
	gSnEI = SnEma(gSnEI, Eco::EInc(), w);
	gSnEA = SnEma(gSnEA, EtaEnergyNet(), w);
	gSnAt = ai.frame;
	gSnBank = Eco::MCur();
	gSnEBank = Eco::ECur() - gPnOwedE;
	gSnBp = EtaFleetBP();
	gSnMob = MobileBPShare();
}
array<float> gTailK;
array<float> gTailV;
array<float> gTailH;
float EtaWithN(int d, float gainM, float addBP, bool tech, int k, float firstBP)
{
	double _tE = Perf::T0();
	PoolRefresh();
	Perf::Add("et.pool", _tE);
	_tE = Perf::T0();
	float P = gEtaSnapOn ? gSnP : EcoPowerM();
	if (P < 0.5f)
		P = 0.5f;
	const float rS = gEtaSnapOn ? gSnRS : SpendRatioE();
	// METAL IS HELD BACK BY THE ENERGY FREE TO SPEND IT, after what the started frames still owe and the army's share,
	// not by the whole income: 60 E/s read as feeding 8 m/s while 1,000 E was owed and 4 E/s was free, so nothing read
	// as held back and a solar was worth 0.2 power where it unlocked 4 (Carrot 12-13)
	const float armyK = 1.f - Brain::TargetShare(Brain::ARMY);
	float mL = (gEtaSnapOn ? gSnMInc : SustainedMInc()) * armyK;
	float eL = gEtaSnapOn ? gSnEL : (Eco::EInc() - ConvKeptE() - UpkeepDrainE());
	{
		const float ef = gEtaSnapOn ? ((gSnEA > 1.f) ? gSnEA : 1.f) : EtaEnergyAvail();
		if (ef < eL)
			eL = ef;
	}
	// METAL A FULL BANK SPILLS IS METAL NOTHING SPENDS, whatever the share says it should: the army's lines turned out 25
	// of their 82 m/s and a quarter of the metal spilled, yet the builds' energy read room to spare, and an extractor
	// upgrade read as power where none of its metal could be spent (his 12-14 watch). The spill is held as locked.
	{
		const float spill = MSurplusSmooth() * MFullW();
		if ((spill > 0.f) && (rS > 0.f)) {
			float eCap = (mL - spill) * rS;
			// ...BUT ENERGY THAT SPILLS TOO IS FREE: metal spills there for want of hands, not energy, and capped at the
			// metal spent the lab's constructors read a 1,600 s energy wait with 30-70 E/s thrown away, so the first lab
			// read 90 s slower than none and never stood (Full Metal Plate 12-19, Cortex)
			const float eSpill = (Eco::ECur() >= 0.95f * Eco::EStor()) ? (Eco::EInc() - EPullSmooth()) : 0.f;
			if (eCap < eSpill)
				eCap = eSpill;
			if (eCap < 0.f)
				eCap = 0.f;
			if (eCap < eL)
				eL = eCap;
		}
	}
	if (eL < 0.f)
		eL = 0.f;
	float P0 = P - LockedM(mL, eL, rS);
	if (P0 < 0.5f)
		P0 = 0.5f;
	const float rate = ConvRate();
	float bank = gEtaSnapOn ? gSnBank : Eco::MCur();
	const float target = EtaTargetOf(P0, bank);
	float bp = gEtaSnapOn ? gSnBp : EtaFleetBP();
	if (bp < 1.f)
		bp = 1.f;
	float bpMob = bp * (gEtaSnapOn ? gSnMob : MobileBPShare());
	if (bpMob < 1.f)
		bpMob = 1.f;
	float eAvail = gEtaSnapOn ? gSnEA : EtaEnergyNet();
	EbBegin(eAvail);
	float t = 0.f;
	gLadderAddBP = 0.f;
	gLadderLatS = 0.f;
	if (d > 0) {
		if (k < 1)
			k = 1;
		const float lat = RungWalkS();
		// A PLAN THAT DIES BEFORE IT PAYS ARRIVES LATER, NOT NEVER: what is lost
		// is rebuilt, so a first move that survives its own build with
		// probability s costs 1/s of its time in expectation. TechSurvival is
		// that s, from the measured hazard at home over the build's latency and
		// pay time. Without it the ladder on Greenest Fields put the advanced
		// fusion 200 s ahead of the fusion and watched it die half-built.
		float surv = TechSurvival(d, bp);
		if (surv < 0.05f)
			surv = 0.05f;
		float bp1 = (Catalog::gExtractsM[d] > 0.f) ? bpMob : bp;
		if ((firstBP > 1.f) && (firstBP < bp1))
			bp1 = firstBP;
		if (!gEtaCrewDecided)
			bp1 = RungBP(d, bp1);
		for (int u = 0; u < k; ++u) {
			const float hLeft = (u == 0) ? gEtaHeadLeft : 1.f;
			const float hS = StepSec(d, Catalog::gCostM[d], P, bank, bp1, eAvail);
			t += hS / surv * hLeft;
			eAvail = EbSpend(hS * hLeft, Catalog::gCostE[d] * hLeft);
			if (gLadderTrace)
				gLadderTraceS += " head@" + int(t) + "(gain" + formatFloat(gainM, "", 0, 2) + ",surv" + formatFloat(surv, "", 0, 2) + ",bp" + int(bp1) + ",e" + int(eAvail) + ",bk" + int(bank) + ",P" + int(P) + ")";
			if (u > 0) {
				t += lat;   // the first unit's walk is the asker's own, charged by the caller
				gLadderLatS += lat;
			}
			bank = BankAfter(d, 1, bank);
			if (gainM > 0.f) {
				P += gainM;
				const float hE = Catalog::gMakeE[d];
				const float hM = gainM - hE * rate;
				mL += (hM > 0.f) ? hM : 0.f;
				eL += hE;
			}
			if (addBP > 0.f) {
				bp += addBP;
				gLadderAddBP += addBP;
			}
			if (Catalog::gMakeE[d] > 0.f) {
				gEbF += Catalog::gMakeE[d];
				eAvail = EbSpend(0.f, 0.f);
			}
		}
		// THE LAB IS NOT THE TIER. Its rungs are built by the constructor it
		// makes: the cheapest builder it fields is the next step, at the
		// lab's own lathe, and the tier's mobile rungs then run on that hand
		// (plus any ceiling hands we hold), not on the whole fleet.
		if (tech) {
			int conD = -1;
			const array<int>@ fp = Catalog::gBuildsList[d];
			for (uint pi = 0; pi < fp.length(); ++pi) {
				if (Catalog::gMobile[fp[pi]] && Catalog::gBuilder[fp[pi]]
					&& ((conD < 0) || (Catalog::gCostM[fp[pi]] < Catalog::gCostM[conD])))
					conD = fp[pi];
			}
			if (conD > 0) {
				const float labBP = Catalog::gBuildPower[d];
				const float cS = StepSec(conD, Catalog::gCostM[conD], P, bank,
						(labBP > 1.f) ? labBP : 1.f, eAvail);
				t += cS;
				eAvail = EbSpend(cS, Catalog::gCostE[conD]);
				bank = BankAfter(conD, 1, bank);
				// ...with the fleet ASSISTING it, at the share EffBP grants
				// every build: a T1 hand cannot start a moho, but it can lathe
				// the frame the T2 hand opened.
				const float tier = Catalog::gBuildPower[conD] + CeilingHandsBP()
						+ bpMob * ai.GetTunable("apex_assist_share", TUNE_ASSIST_SHARE);
				gLadderTierBP = (tier > 1.f) ? tier : 1.f;
				// ...AND EVERY LATER CONSTRUCTOR IS PAID FOR, as the basic plant's are: at the feed's pace, its energy
				// out of what the rungs share, and only the lab time the line gives constructors. Free and nonstop, the
				// upgrades read lathed by 7,100-8,000 build power and the lab won at 15-40 metal a second (his 12-16
				// BARb watch: an advanced lab at 15 m/s with pawns taking the extractors)
				float conS = Catalog::BuildSecondsAt(conD, (labBP > 1.f) ? labBP : 1.f);
				const float feedS = Catalog::gCostM[conD] / ((mL > 0.5f) ? mL : 0.5f);
				if (feedS > conS)
					conS = feedS;
				const float conE = Catalog::gCostE[conD];
				const float feedES = conE / ((eL > 1.f) ? eL : 1.f);
				if (feedES > conS)
					conS = feedES;
				float conShare = Brain::FQConLatheShare();
				if (!(conShare > 0.f))
					conShare = 0.f;
				gLadderTierRate = (conS > 0.1f) ? (conShare / conS) : 0.f;
				gLadderTierConBP = Catalog::gBuildPower[conD];
				gEbF -= conE * gLadderTierRate;
				eAvail = EbSpend(0.f, 0.f);
				P = EtaConDraw(P, Catalog::gCostM[conD] * gLadderTierRate);
				mL -= Catalog::gCostM[conD] * gLadderTierRate;
				if (mL < 0.f)
					mL = 0.f;
				eL -= conE * gLadderTierRate;
				if (eL < 0.f)
					eL = 0.f;
			}
			P += P * ArmyLineGainMul(d, 0.f);
		}
		if ((gEtaPlantConD > 0) && !tech) {
			const int conD = gEtaPlantConD;
			const float labBP = Catalog::gBuildPower[d];
			float conS = Catalog::BuildSecondsAt(conD, (labBP > 1.f) ? labBP : 1.f);
			const float feedS = Catalog::gCostM[conD] / ((mL > 0.5f) ? mL : 0.5f);
			if (feedS > conS)
				conS = feedS;
			// ...and its energy, taken from the feed the rungs after it share: 1,600 E a constructor is 46 E/s at the
			// lab's lathe, more than the whole income at minute 1 on +0 (Red Comet 12-15: the lab after one extractor,
			// and the commander's next extractor stalled three minutes)
			const float conE = Catalog::gCostE[conD];
			const float feedES = conE / ((eL > 1.f) ? eL : 1.f);
			if (feedES > conS)
				conS = feedES;
			gLadderConRate = (conS > 0.1f) ? (1.f / conS) : 0.f;
			gLadderConBP = Catalog::gBuildPower[conD] * ConReachShare(conD, gEtaPlantConAt);
			gEbF -= conE * gLadderConRate;
			eAvail = EbSpend(0.f, 0.f);
			const float p0 = P, m0 = mL, e0 = eL;
			P = EtaConDraw(P, Catalog::gCostM[conD] * gLadderConRate);
			mL -= Catalog::gCostM[conD] * gLadderConRate;
			if (mL < 0.f)
				mL = 0.f;
			eL -= conE * gLadderConRate;
			if (eL < 0.f)
				eL = 0.f;
			gLadderConCutP = p0 - P;
			gLadderConCutM = m0 - mL;
			gLadderConCutE = conE * gLadderConRate;
		}
	}
	if ((gEtaOldRate > 0.f) && !tech) {
		float r = gEtaOldRate;
		const float capM = ((mL > 0.5f) ? mL : 0.5f) / ((gEtaOldM > 1.f) ? gEtaOldM : 1.f);
		const float capE = ((eL > 1.f) ? eL : 1.f) / ((gEtaOldE > 1.f) ? gEtaOldE : 1.f);
		if (r > capM)
			r = capM;
		if (r > capE)
			r = capE;
		const float all = gLadderConRate + r;
		gLadderConBP = (gLadderConBP * gLadderConRate + gEtaOldBP * r) / all;
		gLadderConRate = all;
		gEbF -= gEtaOldE * r;
		eAvail = EbSpend(0.f, 0.f);
		const float p0 = P, m0 = mL;
		P = EtaConDraw(P, gEtaOldM * r);
		mL -= gEtaOldM * r;
		if (mL < 0.f)
			mL = 0.f;
		eL -= gEtaOldE * r;
		if (eL < 0.f)
			eL = 0.f;
		gLadderConCutP += p0 - P;
		gLadderConCutM += m0 - mL;
		gLadderConCutE += gEtaOldE * r;
	}
	Perf::Add("et.head", _tE);
	_tE = Perf::T0();
	gEtaHeadS = t;
	gEtaHeadBP = bp;
	// a plan that does not start the advanced lab may start it later (LadderRun deferHead): its pool is the lab's, its
	// tier rungs built by the lab's constructor with the fleet assisting, as the tech first move prices them
	const int deferLab = (!(tech && (d > 0)) && (gEtaDeferLab > 0) && (gEtaDeferHead > 0.f)) ? gEtaDeferLab : 0;
	if ((deferLab > 0) && (gLadderTierBP <= 0.f)) {
		const float tier = gEtaDeferConBP + CeilingHandsBP() + bpMob * ai.GetTunable("apex_assist_share", TUNE_ASSIST_SHARE);
		gLadderTierBP = (tier > 1.f) ? tier : 1.f;
		gEtaDeferRate = 0.f;
		gEtaDeferConE = 0.f;
		const int dc = gEtaDeferConD;
		if (dc > 0) {
			const float lbp = Catalog::gBuildPower[deferLab];
			float cs = Catalog::BuildSecondsAt(dc, (lbp > 1.f) ? lbp : 1.f);
			const float fm = Catalog::gCostM[dc] / ((mL > 0.5f) ? mL : 0.5f);
			const float fe = Catalog::gCostE[dc] / ((eL > 1.f) ? eL : 1.f);
			if (fm > cs)
				cs = fm;
			if (fe > cs)
				cs = fe;
			float sh = Brain::FQConLatheShare();
			if (!(sh > 0.f))
				sh = 0.f;
			gEtaDeferRate = (cs > 0.1f) ? (sh / cs) : 0.f;
			gEtaDeferConE = Catalog::gCostE[dc];
		}
	}
	const array<float> key = {float(tech ? -d : d), P, bank, bp, bpMob, eAvail, gEbB, target, mL, eL, rS, gLadderTierBP, gLadderAddBP, gLadderConRate, gLadderConBP, gEtaConOwed, float(deferLab), (deferLab > 0) ? gEtaDeferHead : 0.f, ((deferLab > 0) && (gEtaDeferPreD > 0) && !PlantLeadsToPool(d)) ? float(gEtaDeferPreD) : 0.f};
	float tail = -1.f;
	const int stamp = gEtaSnapOn ? -gSnId : ai.frame;
	if (gTailAt != stamp) {
		gTailAt = stamp;
		gTailK.resize(0);
		gTailV.resize(0);
		gTailH.resize(0);
	}
	// one sum per stored key, compared first: the full key is 17 floats and a round holds dozens of tails
	float kh = 0.f;
	for (uint ki = 0; ki < key.length(); ++ki)
		kh += key[ki] * (1.37f + float(ki));
	if (!gLadderTrace) {
		for (uint ci = 0; (ci < gTailV.length()) && (tail < 0.f); ++ci) {
			if (gTailH[ci] != kh)
				continue;
			bool same = true;
			for (uint ki = 0; same && (ki < key.length()); ++ki)
				same = gTailK[ci * key.length() + ki] == key[ki];
			if (same)
				tail = gTailV[ci];
		}
	}
	if (tail < 0.f) {
		++gEtaRunN;
		if (deferLab > 0)
			tail = LadderRun(TechPool(deferLab), P, bank, bp, bpMob, eAvail, target, d, mL, eL, rS, gEtaDeferHead);
		else
			tail = LadderRun((tech && (d > 0)) ? TechPool(d) : gPoolNow, P, bank, bp, bpMob, eAvail, target, d, mL, eL, rS);
		for (uint ki = 0; ki < key.length(); ++ki)
			gTailK.insertLast(key[ki]);
		gTailV.insertLast(tail);
		gTailH.insertLast(kh);
	}
	const float eta = t + tail;
	Perf::Add("et.ladder", _tE);
	gLadderAddBP = 0.f;
	gLadderTierBP = 0.f;
	gLadderTierRate = 0.f;
	gLadderTierT0 = 0.f;
	gLadderTierConBP = 0.f;
	gLadderConRate = 0.f;
	gLadderConBP = 0.f;
	gLadderConCutP = 0.f;
	gLadderConCutM = 0.f;
	gLadderConCutE = 0.f;
	return eta;
}

// How many of def d make one of the ladder's batches from power P.
int EtaBatchN(float gainM, float P)
{
	if (gainM <= 0.0001f)
		return 1;
	const int k = int(P * ETA_CHUNK / gainM) + 1;
	return (k < 1) ? 1 : k;
}

// HOW MUCH OF THE NEXT STEP IS WAITING FOR HANDS. 1: the next rung is
// build-bound (more lathe shortens it); 0: it is fed-bound (more lathe
// changes nothing). Sizes constructors and nano turrets by the ladder
// instead of by unspent metal, which bought 470 constructors in twenty
// minutes of the economy-only canon (2026-09-08).
int gHandsLogAt = 0;
float gHandsVal = 0.f;
int gHandsAt = -100000;
float EtaHandsShare()
{
	// A state reading asked on every election frame; the economy behind it moves slower.
	if (ai.frame - gHandsAt < 2 * SECOND)
		return gHandsVal;
	gHandsAt = ai.frame;
	gHandsVal = EtaHandsShareNow();
	return gHandsVal;
}

float EtaHandsShareNow()
{
	PoolRefresh();
	Pool@ p = gPoolNow;
	if (p is null)
		return 1.f;
	float P = EcoPowerM();
	if (P < 0.5f)
		P = 0.5f;
	float bp = EtaFleetBP();
	if (bp < 1.f)
		bp = 1.f;
	const float bpMob = (bp * MobileBPShare() > 1.f) ? (bp * MobileBPShare()) : 1.f;
	// The WHOLE walk to the target, not one rung: at 700 m/s a 26-metal mex is
	// fed in 0.04 s and no fleet lathes it faster, so rung by rung every step
	// read as hands-bound and the factories never stopped (209 air cons).
	// Summed, the lathe time and the feed time over the same batches say
	// which of the two the target is actually waiting on.
	const float target = EtaTargetOf(P, Eco::MCur());
	float eAvail = EtaEnergyAvail();
	float tBuild = 0.f;
	float tFeed = 0.f;
	uint i = 0;
	int steps = 0;
	array<int> n = p.n;
	while ((P < target) && (steps < ETA_MAX_STEPS)) {
		while ((i < n.length()) && (n[i] <= 0))
			++i;
		if (i >= n.length())
			break;
		const float g = (p.army[i] > 0.f) ? (P * p.army[i]) : p.gain[i];
		float want = P * ETA_CHUNK;
		if (P + want > target)
			want = target - P;
		int k = int(want / g) + 1;
		if (k > n[i])
			k = n[i];
		float bt = Catalog::BuildSecondsAt(p.def[i], p.mob[i] ? bpMob : bp);
		if (bt < 0.1f)
			bt = 0.1f;
		// THE START LATENCY IS NOT HANDS. It is the wait from order to
		// breaking ground, and more constructors do not shorten it -- they
		// lengthen it, and this read it as build time: a hundred hands at
		// 1,142 income said tBuild=1578 against tFeed=242 over 500 cheap
		// rungs and bought 147 more advanced constructors (his watched eco
		// seat: "we have like 100 advanced bot cons, way too many").
		tBuild += float(k) * bt;
		tFeed += float(k) * p.cost[i] / P;
		P += float(k) * g;
		eAvail += float(k) * p.makeE[i];
		PoolTake(p, n, i, k);
		++steps;
	}
	if (ai.frame >= gHandsLogAt) {
		gHandsLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: hands t=" + ai.teamId + " tBuild=" + int(tBuild) + " tFeed=" + int(tFeed)
			+ " bp=" + int(bp) + " bpMob=" + int(bpMob) + " P=" + int(P) + " steps=" + steps
			+ " first=" + ((p.def.length() > 0) ? Catalog::Def(p.def[0]).GetName() : "-"));
	}
	if ((tBuild <= 0.f) || (tFeed >= tBuild))
		return 0.f;
	return 1.f - tFeed / tBuild;
}

bool EtaOn()
{
	return ai.GetTunable("apex_eta", TUNE_ETA) > 0.f;
}

// OVERFLOW BUYS HANDS, NOT ARMY.
//
// This used to be EcoOnly() and it used to zero ArmyTarget outright, because
// the target named economy and nothing else. Army now has a target of its own
// -- a share of the economy we have built, ArmyTarget in army.as -- so the
// suppression is gone and what is left is the narrower statement that outlived
// it: metal we are failing to spend is a shortage of BUILD POWER, not evidence
// that we need soldiers. That is the same thing the ladder's max() says when a
// step is build-bound rather than feed-bound, and it is why the three
// production floors that dump overflow into units still ask.
//
// Army is bought against its target, at its price, like everything else.
//
// A hands shortage is a fleet that cannot lathe the income; the switch alone
// made the statement unconditional and idled full gantries beside a full bank.
bool OverflowBuysHands()
{
	if (!EtaOn())
		return false;
	return BPCapacity() < Eco::MInc();
}

// THE SHARE OF OUR INCOME NOTHING IS SPENDING.
//
// Storage-independent on purpose. OverflowM() only reports once the bank is
// past 80% of storage, which is a LATE report of a fact available immediately
// -- measured on the economy-only board, the bank pegged at its cap around
// minute 5 and the AI first "noticed" it had too few hands at minute 6, having
// already thrown away 792 metal (apexearth: "relying on storage is lazy --
// make sure spend the metal. (need more build power)").
//
// income - pull is the same fact with no buffer in the way. Smoothed because
// pull dips to nothing whenever the fleet is between jobs, so the raw tick
// reads "wasting everything" several times a minute in a perfectly busy base.
float gSlackEma = 0.f;
int gSlackAt = -999999;
float SlackFrac()
{
	if (ai.frame - gSlackAt >= SECOND) {
		gSlackAt = ai.frame;
		const float inc = Eco::MInc();
		// the overdraw is averaged with the dips, then cut at zero: cut first, every dip in pull counted as waste and no
		// overdraw against it, so a seat pulling 185 on 127 income read 0.30 slack and kept ordering constructors
		// (the eco seat: 51% of its metal in build power at minute 20, Supreme Isthmus 8v8 12-28)
		float f = 0.f;
		if (inc > 0.1f)
			f = (inc - Eco::MPull()) / inc;
		if (f > 1.f)
			f = 1.f;
		if (f < -1.f)
			f = -1.f;
		gSlackEma = 0.9f * gSlackEma + 0.1f * f;
	}
	return (gSlackEma > 0.f) ? gSlackEma : 0.f;
}

// WHAT THE ETA CAN HONESTLY PRICE. Economic power is extraction plus generation,
// so those are the only first moves whose worth this objective can state. A
// factory's return is army, a converter's and a store's return is already inside
// EcoPowerM's own valuation of energy, and assist adds no def at all -- all four
// keep their market price rather than being ranked by a target that cannot see
// what they are for.
bool EtaRanks(Want@ w)
{
	if ((w is null) || (w.def is null))
		return false;
	return (w.kind == WK_MEX) || (w.kind == WK_MEXUP) || (w.kind == WK_ENERGY)
			|| (w.kind == WK_GEO) || (w.kind == WK_NANO) || (w.kind == WK_TECH)
			|| (w.kind == WK_CONVERT) || ((w.kind == WK_PROTECT) && (w.keptM > 0.f))
			|| ((w.kind == WK_SENSE) && (w.spotId == PROT_SHIELD) && (w.keptM > 0.f))
			|| ((w.kind == WK_SUPER) && (w.spotId == SC_ANTINUKE) && (w.keptM > 0.f));
}

// The first move's contribution to ECONOMIC POWER, read from the catalog rather
// than from the want's market gain. The two are not the same number: a market
// gain carries scarcity premiums, survival discounts and stated preferences,
// and feeding those into the ladder inflates the economy with income that will
// never arrive (measured on the first probe -- a vehicle plant's capability gain
// entered as metal/s and reached the target in 83s against a mex's 280).
float gEtaKeptK = 1.f;
float DPowerOf(Want@ w, int d)
{
	// A GUARD ADDS THE STREAM IT KEEPS: the plan reads every extractor as standing for good, so the share raiders
	// would take is income the tower brings back. Ranked off the plan, guards topped out at the economy's best market
	// value while open economy rows read above it, and no hand started one while energy was owed (12-16: 5.8 extractors
	// lost a game by minute 10, 85% with no tower near)
	if (w.kind == WK_PROTECT)
		return (w.keptM > 0.f) ? (w.keptM * gEtaKeptK) : 0.f;
	// A MISSILE SHIELD ADDS WHAT IT KEEPS, as a guard does: ranked off the plan, against the economy's best market value
	// (a wind's reclaim read 545 to its 8), seats priced one for seven minutes and started none; two of eight had one at
	// minute 26 against six of BARb's eight (Supreme Isthmus 8v8 12-28)
	if (w.kind == WK_SUPER)
		return (w.keptM > 0.f) ? w.keptM : 0.f;
	// A DOME ADDS THE METAL IT KEEPS STANDING UNDER SHELLS, as the missile shield does: off the plan every dome read
	// 1e9 s to the target and 0.01-0.03 beside a gun's 1.4 at the same market value; six of eight seats priced one for
	// 12 minutes under long-range fire and started none (Baryon Tar Lake 8v8 online, 12-29)
	if ((w.kind == WK_SENSE) && (w.spotId == PROT_SHIELD))
		return (w.keptM > 0.f) ? w.keptM : 0.f;
	if (w.kind == WK_MEX)
		return (w.gain > 0.f) ? w.gain : SpotM();
	if (w.kind == WK_MEXUP) {
		const int li = LedgerFind(w.spotId);
		if ((li >= 0) && (gLExtract[li] > 0.f))
			return gLIncome[li] * IncomeMult()
					* (Catalog::gExtractsM[d] - gLExtract[li]);
		// THE EXTRACTOR UNDER A STARTED UPGRADE IS GONE: the spot yields nothing until the frame stands, so finishing
		// it is the whole yield. Read as no gain, a constructor left each upgrade it started for one on a standing
		// extractor and tore that down too (his 12-16 BARb watch: upgrade abandoned for another upgrade)
		if ((li >= 0) && (gLIncome[li] > 0.f))
			return gLIncome[li] * IncomeMult() * Catalog::gExtractsM[d];
		if ((w.spotId >= 0) && (uint(w.spotId) < gAllSpotInc.length()) && (gAllSpotInc[w.spotId] > 0.f))
			return gAllSpotInc[w.spotId] * IncomeMult() * Catalog::gExtractsM[d];
		return 0.f;
	}
	if (w.kind == WK_CONVERT) {
		// The spill it eats, not its nameplate: the tail's rung is the same.
		float spill = (gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma;
		spill -= ConvCapInFlight();
		// ...nor the energy the started frames are still owed: read as spare when the bank filled for a moment, a basic
		// converter went up at minute 2.8 on 131 E/s with 1,500 E owed and 66 metal banked (Mac economy game, 12-27)
		if (PlannerOn()) {
			const float lkC = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
			spill -= gPnOwedE / ((lkC > 1.f) ? lkC : 30.f);
		}
		const float cap = Catalog::gConvCapacity[d];
		const float chew = (spill < cap) ? spill : cap;
		return (chew > 0.f) ? chew * Catalog::gConvRatio[d] * (1.f - MFullW()) : 0.f;
	}
	float dI = Catalog::gMakeM[d];
	if (Catalog::gMakeE[d] > 0.f)
		dI += Catalog::gMakeE[d] * ConvRate();
	return (dI > 0.f) ? dI : 0.f;
}

// WHAT THE SPOT YIELDS, not the offer's price: the extractor's offer gain carries its growth and acceleration
// premiums, and fed to the plan as income the first extractor read 15-22 m/s on spots that yield ~2. Every path that
// began with one won by the solars after it unlocking that phantom metal: extractors before solars, and solars left
// half built for extractors (his watch games, 12-13). DPowerOf keeps the offer's read for the nets trained on it.
int gGroundLogAt = 0;
float PlanPowerOf(Want@ w, int d)
{
	if ((w.kind == WK_MEX) || (w.kind == WK_MEXUP)) {
		// an upgrade's added stream stands no longer than the spot does: read as kept for good, the advanced
		// constructors upgraded the raided field extractors while three in the core stood untouched (his Great Divide
		// watch, 12-17)
		const float y = (w.kind == WK_MEXUP) ? DPowerOf(w, d)
				: (((w.spotId >= 0) && (uint(w.spotId) < gAllSpotInc.length()) && (gAllSpotInc[w.spotId] > 0.f))
				? (gAllSpotInc[w.spotId] * IncomeMult() * Catalog::gExtractsM[d]) : SpotM());
		// ...AND ONLY WHAT IT KEEPS STANDING BARE, as the pair price reads it: its guard is credited the rest, so the
		// two add up to the stream. Read as standing for good, the next extractor outranked every guard (12 games vs
		// BARb: 36% of forward extractors got a gun within 60 s, BARb's 71%; 48% died before one started, BARb 18%)
		if (PnGunInReach(w.pos, Brain::LightTowerRange()))
			return y;
		const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
		return y * PnBareKeep(w.pos, d, float(ai.frame) / float(SECOND), (hRaw > 1.f) ? hRaw : 900.f, y);
	}
	if (((w.kind == WK_ENERGY) || (w.kind == WK_GEO)) && (Catalog::gMakeE[d] > 0.f)) {
		// ENERGY IS POWER AT THE RATE WE DRAW WHAT WE ALREADY MAKE (the converter rung's spill): made 534, used 299 at
		// minute 4, and each further solar still read whole; four commanders started 26 solars to 6 extractors (12-28)
		float spill = (gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma;
		spill -= ConvCapInFlight();
		if (PlannerOn()) {
			const float lkC = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
			spill -= gPnOwedE / ((lkC > 1.f) ? lkC : 30.f);
		}
		const float made = Eco::EInc();
		const float drawn = ((spill > 0.f) && (made > 0.f)) ? ((spill < made) ? (1.f - spill / made) : 0.f) : 1.f;
		// ...LESS WHAT ITS GROUND WOULD MAKE under the densest generator any of our constructors builds, by how full it is
		float kept = 1.f;
		const float genTeamK = ai.GetTunable("apex_gen_team_ground", TUNE_GEN_TEAM_GROUND);
		if ((genTeamK > 0.f) && OnMap(w.pos) && (Catalog::gAreaCells[d] > 0)) {
			kept = 1.f - genTeamK * float(Catalog::gAreaCells[d]) * TeamBestEcell() * PfCrowdAt(w.pos, 400.f) / Catalog::gMakeE[d];
			if (kept < 0.f)
				kept = 0.f;
			if (ai.frame >= gGroundLogAt) {
				gGroundLogAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: gen-ground t=" + ai.teamId + " " + w.def.GetName() + " kept=" + formatFloat(kept, "", 0, 2)
					+ " cells=" + Catalog::gAreaCells[d] + " teamEcell=" + formatFloat(TeamBestEcell(), "", 0, 1)
					+ " crowd=" + formatFloat(PfCrowdAt(w.pos, 400.f), "", 0, 3) + " makeE=" + int(Catalog::gMakeE[d]));
			}
		}
		return Catalog::gMakeM[d] + ((DPowerOf(w, d) - Catalog::gMakeM[d]) * drawn + PaceLiftM(Catalog::gMakeE[d])) * kept;
	}
	return DPowerOf(w, d);
}

// The first move is walked to: a 26-metal claim two minutes down the road is
// not a 5-second rung, and priced as one it sent every hand across the map
// while the bank sat full.
// A LAB OPENS THE ADVANCED POOL ONLY WHEN ITS CONSTRUCTORS BUILD THE BEST EXTRACTOR OUR TREE HAS, or a better
// converter than our hands do. Every lab the tech proposal offered was walked with the whole pool behind it, and a
// floating hover platform offered for the offshore extractor its constructor adds read as an advanced lab: the plan
// with it first reached the target in 1,300 s against 7,500-10,700 without, on a constructor that builds nothing
// advanced (Isthmus economy game, 12-28: the platform first in ten games of twelve). Such a lab is walked on
// today's pool; the ground only its constructor reaches is not in the ladder (issues/team-games-12-28.md).
array<int> gLabOpens;
int gLabOpensStamp = -1;
bool LabOpensPool(int d)
{
	if ((gLabOpensStamp != gOwnStamp) || (int(gLabOpens.length()) <= Catalog::gDefCount)) {
		gLabOpensStamp = gOwnStamp;
		gLabOpens.resize(0);
		gLabOpens.resize(Catalog::gDefCount + 1);
	}
	if (gLabOpens[d] == 0)
		gLabOpens[d] = LabOpensPoolRaw(d) ? 1 : -1;
	return gLabOpens[d] > 0;
}

// WHAT OUR HANDS MUST FIRST STAND TO BUILD THAT LAB WHEN NONE OF THEM CAN: a plant and its constructor. A seat with
// only its commander had no advanced lab in any plan, so a first plant brought the target no nearer than a wind
// turbine did and none was built for 16 minutes (Isthmus economy game, 12-28). A plan whose first move is a plant
// that leads to such a lab has paid for it already.
int gEtaDeferPreD = 0;
int gEtaDeferPreConD = -1;
bool gEtaDeferPreOwned = false;
array<int> gPlantLeads;
int gPlantLeadsStamp = -1;
bool PlantLeadsToPool(int d)
{
	if (d <= 0)
		return false;
	if ((gPlantLeadsStamp != gOwnStamp) || (int(gPlantLeads.length()) <= Catalog::gDefCount)) {
		gPlantLeadsStamp = gOwnStamp;
		gPlantLeads.resize(0);
		gPlantLeads.resize(Catalog::gDefCount + 1);
	}
	if (gPlantLeads[d] != 0)
		return gPlantLeads[d] > 0;
	gPlantLeads[d] = -1;
	const array<int>@ fp = Catalog::gBuildsList[d];
	for (uint q = 0; (q < fp.length()) && (gPlantLeads[d] < 0); ++q) {
		const int c = fp[q];
		if (!Catalog::gAvailable[c] || !Catalog::gMobile[c] || !Catalog::gBuilder[c])
			continue;
		const array<int>@ cb = Catalog::gBuildsList[c];
		for (uint r = 0; r < cb.length(); ++r) {
			const int l = cb[r];
			if (Catalog::gAvailable[l] && !Catalog::gMobile[l] && (Catalog::gBuildsList[l].length() > 0) && LabOpensPool(l)) {
				gPlantLeads[d] = 1;
				break;
			}
		}
	}
	return gPlantLeads[d] > 0;
}

bool LabOpensPoolRaw(int d)
{
	const float ceil = BestExtract();
	const float conv = OwnConvCeil();
	const array<int>@ prods = Catalog::gBuildsList[d];
	for (uint p = 0; p < prods.length(); ++p) {
		const int pd = prods[p];
		if (!Catalog::gMobile[pd] || !Catalog::gBuilder[pd])
			continue;
		const array<int>@ pb = Catalog::gBuildsList[pd];
		for (uint q = 0; q < pb.length(); ++q) {
			if ((ceil > 0.f) && Catalog::gAvailable[pb[q]] && (Catalog::gExtractsM[pb[q]] >= ceil))
				return true;
		}
		if (ConvRatioReach(pb) > conv)
			return true;
	}
	return false;
}

float EtaOfWant(Want@ w, float crewBP = 0.f)
{
	if (!EtaRanks(w))
		return ETA_BIG;
	const int d = int(w.def.id);
	gEtaCrewDecided = crewBP > 1.f;
	float r;
	if (w.kind == WK_NANO) {
		// a turret assists the builds in its reach as any other hand does: on EffBP's scale it adds its lathe times the
		// assist share; whole, one turret read as tripling the fleet and was started at minute 2 (12-17)
		PrTuneFill();
		r = w.walkSec + EtaWith(d, 0.f, Catalog::gBuildPower[d] * gPrAssistShare, false, crewBP);
	} else if (w.kind == WK_TECH) {
		// TUNE_TEAM_TECH: handouts already bring part of what the lab saves; it keeps the rest.
		const float m = TeamTechMul(d, false);
		const float b = (m < 1.f) ? EtaBaseThisFrame() : 0.f;
		// ...a lab that does not open the pool is a plant, walked as one (its constructors and what they cost): as a
		// tech row it paid for no constructor and read 140 s sooner than the vehicle plant beside it
		const bool opens = LabOpensPool(d);
		const float pe = opens ? ETA_BIG : EtaPlantCons(w, crewBP);
		gEtaCrewDecided = crewBP > 1.f;
		const float e = EtaWith(d, 0.f, 0.f, opens, crewBP);
		r = ((m < 1.f) && (e < b) && (b < ETA_BIG)) ? (w.walkSec + b - (b - e) * m) : (w.walkSec + e);
		if (!opens && (pe < ETA_BIG))
			r = pe;
	} else {
		r = w.walkSec + EtaWith(d, PlanPowerOf(w, d), 0.f, false, crewBP);
	}
	// ...PLUS WHAT ITS SITE COSTS: the ground it holds, the crowding it adds and what its blast takes with it, in the
	// seconds of income that metal is worth. The market charged these and the plan, which decides, dropped them, so a
	// field of basic solars cost no room and a reactor beside the base risked nothing (his 12-16)
	if ((w.siteM > 0.f) && (r < ETA_BIG)) {
		const float P = EcoPowerM();
		r += w.siteM / ((P > 0.1f) ? P : 0.1f);
	}
	gEtaCrewDecided = false;
	return r;
}

// Whether constructor a builds every economy building (extractor or generator) constructor b builds.
bool ConEcoCovers(int a, int b)
{
	if ((a <= 0) || (b <= 0) || (Catalog::gBuildPower[a] <= 0.f) || Catalog::Def(a).IsRoleAny(Unit::Role::COMM.mask))
		return false;
	const array<int>@ la = Catalog::gBuildsList[a];
	const array<int>@ lb = Catalog::gBuildsList[b];
	for (uint i = 0; i < lb.length(); ++i) {
		const int e = lb[i];
		if (Catalog::gMobile[e] || ((Catalog::gExtractsM[e] <= 0.f) && (Catalog::gMakeE[e] <= 0.f)) || !Catalog::gAvailable[e])
			continue;
		// a building the ladder has no rung for is no economy added: the air constructor's underwater geothermal
		// made every air plant new hands, credited whole (0.7-0.97) on a plan slower than the one without it
		if (((Catalog::gSub[e] || Catalog::gFloater[e] || Catalog::gNeedWater[e]) && !MapHasWater())
			|| (Catalog::gNeedGeo[e] && (aiEconomyMgr.OpenGeoSpotCount() <= 0)))
			continue;
		if (la.find(e) < 0)
			return false;
	}
	return true;
}

// a plant's plan read by the constructors it adds; ETA_BIG when it makes none a standing plant does not
int gEtaOldLogAt = 0;
array<float> gEtaPlantShare;
float EtaPlantShare(int d)
{
	return ((d > 0) && (d < int(gEtaPlantShare.length())) && (gEtaPlantShare[d] > 0.f)) ? gEtaPlantShare[d] : 1.f;
}

float EtaPlantCons(Want@ w, float crewBP = 0.f)
{
	if ((w is null) || (w.def is null) || ((w.kind != WK_PLANT) && (w.kind != WK_TECH)))
		return ETA_BIG;
	const int d = int(w.def.id);
	int conD = -1;
	const array<int>@ fp = Catalog::gBuildsList[d];
	for (uint pi = 0; pi < fp.length(); ++pi) {
		const int c = fp[pi];
		if (!Catalog::gAvailable[c] || !Catalog::gMobile[c] || !Catalog::gBuilder[c] || (Catalog::gBuildPower[c] <= 0.f)
			|| Catalog::Def(c).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		if ((conD < 0) || (Catalog::gCostM[c] < Catalog::gCostM[conD]))
			conD = c;
	}
	if (conD <= 0)
		return ETA_BIG;
	// A NEW PLANT'S CONSTRUCTORS ARE WORTH WHAT THEY ADD TO THE STREAM THE STANDING PLANTS CAN MAKE: both ladders carry
	// the standing plants' stream of hands that build the same economy, and the row is charged what that stream alone
	// already saves. Credited whole against a ladder with no stream, an air plant tied for the fastest path at minute
	// 2-4 on all eight seats, 3 kinds of plant a seat by minute 10 to BARb's 1.4 (Supreme Isthmus 8v8, 12-28)
	float oR = 0.f, oBP = 0.f, oM = 0.f, oE = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int fd = int(f.circuitDef.id);
		const array<int>@ fl = Catalog::gBuildsList[fd];
		int c = -1;
		for (uint k = 0; k < fl.length(); ++k) {
			const int e = fl[k];
			if (!Catalog::gAvailable[e] || !Catalog::gMobile[e] || !Catalog::gBuilder[e])
				continue;
			if ((e != conD) && !ConEcoCovers(e, conD))
				continue;
			if ((c < 0) || (Catalog::gCostM[e] < Catalog::gCostM[c]))
				c = e;
		}
		if (c < 0)
			continue;
		const float lbp = Catalog::gBuildPower[fd];
		const float cs = Catalog::BuildSecondsAt(c, (lbp > 1.f) ? lbp : 1.f);
		if (cs <= 0.1f)
			continue;
		const float rf = 1.f / cs;
		oR += rf;
		oBP += rf * Catalog::gBuildPower[c] * ConReachShare(c, w.pos);
		oM += rf * Catalog::gCostM[c];
		oE += rf * Catalog::gCostE[c];
	}
	{
		const float nbp = Catalog::gBuildPower[d];
		const float ns = Catalog::BuildSecondsAt(conD, (nbp > 1.f) ? nbp : 1.f);
		const float nR = (ns > 0.1f) ? (1.f / ns) : 0.f;
		if (int(gEtaPlantShare.length()) <= Catalog::gDefCount)
			gEtaPlantShare.resize(Catalog::gDefCount + 1);
		gEtaPlantShare[d] = (oR + nR > 0.f) ? (nR / (oR + nR)) : 1.f;
	}
	float oldSaves = 0.f;
	if (oR > 0.f) {
		const float base = EtaWith(0, 0.f, 0.f, false);
		gEtaOldRate = oR;
		gEtaOldBP = oBP / oR;
		gEtaOldM = oM / oR;
		gEtaOldE = oE / oR;
		const float same = EtaWith(0, 0.f, 0.f, false);
		if ((same < base) && (base < ETA_BIG))
			oldSaves = base - same;
	}
	gEtaPlantConD = conD;
	gEtaPlantConAt = w.pos;
	gEtaCrewDecided = crewBP > 1.f;
	float r = w.walkSec + EtaWith(d, 0.f, 0.f, false, crewBP);
	gEtaCrewDecided = false;
	gEtaPlantConD = -1;
	gEtaOldRate = 0.f;
	if (r < ETA_BIG)
		r += oldSaves;
	if (ai.frame >= gEtaOldLogAt) {
		gEtaOldLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: plant-stream t=" + ai.teamId + " " + w.def.GetName() + " con=" + Catalog::Def(conD).GetName()
			+ " oldRate=" + formatFloat(oR, "", 0, 3) + " oldBP=" + int((oR > 0.f) ? (oBP / oR) : 0.f)
			+ " oldSaves=" + int(oldSaves) + " share=" + formatFloat(EtaPlantShare(d), "", 0, 2) + " eta=" + int(r));
	}
	return r;
}

int gEtaBaseAt = -1;
float gEtaBase = 0.f;
float EtaBaseThisFrame()
{
	if (gEtaBaseAt != ai.frame) {
		gEtaBaseAt = ai.frame;
		gEtaBase = EtaWith(0, 0.f, 0.f, false);
	}
	return gEtaBase;
}

// ONE ECONOMIC QUESTION, ONE ANSWER. Extraction, generation and build power are
// three ways of buying the same thing -- a bigger economy sooner -- so they are
// one question and the ladder answers it. As four separate draw tickets they
// were sampled four times against everything else, which is the same imbalance
// the kinds-to-categories merge already fixed one level down.
//
// CAT_PRODUCE is deliberately NOT in the merge: a factory's return is army,
// which this target does not name, so plants keep their own ticket and their
// market ordering. Tech is priced and logged, but does not steer yet.
bool EtaMergedCat(int c)
{
	return (c == CAT_METAL) || (c == CAT_ENERGY) || (c == CAT_BP);
}

// THE MERGED TICKET'S WEIGHT IS THE ECONOMY'S BEST MARKET VALUE, not the value
// of whichever want the ladder chose. Taking the pick's own value made the ETA
// quietly shrink how much economy competes against defence at all -- the ladder
// often prefers a want the per-instant price rates lower, which is the entire
// point of it, and charging the economy's draw odds for that turns a better
// choice into fewer economy elections. What the ladder decides is WHICH want;
// how loudly economy speaks is not its business.
float EtaEcoWeight(array<Want@>@ ranked)
{
	if (ranked is null)
		return -1.f;
	float best = -1.f;
	for (uint i = 0; i < ranked.length(); ++i) {
		if (!EtaMergedCat(CategoryOf(ranked[i].kind)))
			continue;
		// The RUNGS' best, not the merged categories': a converter is
		// CAT_ENERGY without a rung, so its price was handed to the ladder's
		// pick as that pick's ticket -- a fusion at v=2 drew level with the
		// converter at v=10 while 2,000 e/s was thrown away (his 8v8,
		// 2026-09-16: 41 fusion elections to 42 converter ones).
		if (!EtaRanks(ranked[i]))
			continue;
		if (ranked[i].value > best)
			best = ranked[i].value;
	}
	return best;
}

// The tech lab that reaches the target soonest, or -1. Tech sits in
// CAT_PRODUCE, outside the merge, so the economy pick never saw it; the
// draw compares the two ETAs and lets the lab be the economy's answer.
int EtaTechPick(array<Want@>@ ranked)
{
	if (ranked is null)
		return -1;
	int bestAt = -1;
	float bestEta = ETA_BIG;
	for (uint i = 0; i < ranked.length(); ++i) {
		if (ranked[i].kind != WK_TECH)
			continue;
		const float e = EtaOfWant(ranked[i]) * pow(2.7182818f, -ranked[i].nnTilt);
		if (e < bestEta) {
			bestEta = e;
			bestAt = int(i);
		}
	}
	return bestAt;
}

// The index in `ranked` of the economy want that reaches the target soonest, or
// -1 when nothing in the merged categories can be priced.
int EtaEcoPick(array<Want@>@ ranked)
{
	if (ranked is null)
		return -1;
	int bestAt = -1;
	float bestEta = ETA_BIG;
	for (uint i = 0; i < ranked.length(); ++i) {
		if (!EtaMergedCat(CategoryOf(ranked[i].kind)) || !EtaRanks(ranked[i]))
			continue;
		// a trusted net verdict (nnlog.as) shortens or stretches the time to target
		const float e = EtaOfWant(ranked[i]) * pow(2.7182818f, -ranked[i].nnTilt);
		if (e < bestEta) {
			bestEta = e;
			bestAt = int(i);
		}
	}
	return bestAt;
}

// THE SHADOW READ. Runs whether or not the layer steers, so the two can be
// compared on the same game: what the market's price put first, what the ETA
// would have put first, and the two ETAs side by side.
int gEtaLogAt = 0;
void EtaLog(array<Want@>@ ranked, CCircuitUnit@ unit)
{
	// The shadow read compares two layers. With the ETA layer off
	// (apex_eta=0) there is nothing to compare against, and the ladder run
	// is ~15 ms of simulation per log line.
	if (!EtaOn() && (ai.GetTunable("apex_eta_log", TUNE_ETA_LOG) <= 0.f))
		return;
	if ((ranked is null) || (ranked.length() == 0) || (ai.frame < gEtaLogAt))
		return;
	gEtaLogAt = ai.frame + 15 * SECOND;
	PoolRefresh();
	const float P = EcoPowerM();
	int bestAt = -1;
	float bestEta = ETA_BIG;
	// The market's best answer to the SAME question. `ranked` is value-sorted,
	// so the first steerable want in it IS the market's pick; comparing against
	// ranked[0] compared the two layers on different questions (it is often a
	// turret, which this objective does not price at all).
	int mktAt = -1;
	string parts = "";
	for (uint i = 0; i < ranked.length(); ++i) {
		if (!EtaRanks(ranked[i]))
			continue;
		if ((mktAt < 0) && EtaMergedCat(CategoryOf(ranked[i].kind)))
			mktAt = int(i);
		const float e = EtaOfWant(ranked[i]);
		if (e < bestEta) {
			bestEta = e;
			bestAt = int(i);
		}
		if (e < ETA_BIG) {
			parts += " " + KindName(ranked[i].kind) + ":"
				+ ranked[i].def.GetName() + "="
				+ formatFloat(e, "", 0, 0);
		}
	}
	// The T2 plan against the plan without it, step by step (diagnostic switch): which steps cost the time.
	if ((ai.GetTunable("apex_efloor_diag", TUNE_EFLOOR_DIAG) > 0.f) && (ai.frame >= gEtaTechTraceAt)) {
		for (uint i = 0; i < ranked.length(); ++i) {
			if ((ranked[i].kind != WK_TECH) || (ranked[i].def is null))
				continue;
			gEtaTechTraceAt = ai.frame + 30 * SECOND;
			gLadderTrace = true;
			gLadderTraceS = "";
			const float et = EtaOfWant(ranked[i]);
			AiLog("apex: eta-tech-trace t=" + ai.teamId + " " + ranked[i].def.GetName() + " eta=" + int(et)
				+ " head=" + int(gEtaHeadS) + " bp=" + int(gEtaHeadBP) + " tierBP0=" + int(gLadderTierBP) + " |" + gLadderTraceS);
			gLadderTraceS = "";
			const float eb = EtaWith(0, 0.f, 0.f, false);
			AiLog("apex: eta-tech-trace t=" + ai.teamId + " base eta=" + int(eb) + " |" + gLadderTraceS);
			// ...and to a 16x target, where the efficiency T2 unlocks should show
			gEtaTraceMul = 16.f;
			gLadderTraceS = "";
			const float et16 = EtaOfWant(ranked[i]);
			AiLog("apex: eta-tech-trace16 t=" + ai.teamId + " " + ranked[i].def.GetName() + " eta=" + int(et16)
				+ " head=" + int(gEtaHeadS) + " tierBP0=" + int(gLadderTierBP) + " |" + gLadderTraceS);
			gLadderTraceS = "";
			const float eb16 = EtaWith(0, 0.f, 0.f, false);
			AiLog("apex: eta-tech-trace16 t=" + ai.teamId + " base eta=" + int(eb16) + " |" + gLadderTraceS);
			gEtaTraceMul = 0.f;
			gLadderTrace = false;
			gLadderTraceS = "";
			break;
		}
	}
	// How much cheap growth the map still owes us -- the quantity that ends a
	// regime in the plan, and the one a threshold used to stand in for.
	const float cheap = ServableUpDemand() + OpenSpotStream();
	AiLog(Factory::T() + "apex: eta t=" + ai.teamId
		+ " P=" + formatFloat(P, "", 0, 1)
		+ " tgt=" + formatFloat(EtaTargetOf(P, Eco::MCur()), "", 0, 1) + " ground=" + formatFloat(GroundStream(), "", 0, 1) + " groundCeil=" + formatFloat(GroundCeilStream(), "", 0, 1)
		+ " cheap=" + formatFloat(cheap, "", 0, 2)
		+ " open=" + formatFloat(gPoolOpenW, "", 0, 1)
		+ " base=" + formatFloat(EtaWith(0, 0.f, 0.f, false), "", 0, 0)
		+ " mkt=" + ((mktAt < 0) ? "-"
			: (KindName(ranked[mktAt].kind) + ":"
				+ ranked[mktAt].def.GetName()))
		+ " eta=" + ((bestAt < 0) ? "-"
			: (KindName(ranked[bestAt].kind) + ":"
				+ ranked[bestAt].def.GetName()
				+ "=" + formatFloat(bestEta, "", 0, 0)))
		+ " |" + parts);
}

}  // namespace Market
