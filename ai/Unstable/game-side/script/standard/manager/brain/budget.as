namespace Brain {

//------------------------------------------------------------------------------
// WHERE THE BUILD RATIO IS DEFINED.
//
// Four independent governors used to decide it between them, none able to see
// the others: gMix set ratios WITHIN the army, the fence budget capped defence
// against income, the Wants ranking bought economy on metal-per-second, and the
// constructor and plant curves bought build power. The split BETWEEN those four
// was an outcome nobody chose, and army was always last because it had no rule
// claiming metal for it.
//
// BudgetMult IS READ BY THE LOG AND NOTHING ELSE: wiring it into the draw's
// ticket odds and the factory's unit gain was measured inert and reverted,
// because the constructor floors in production.as return before anything is
// priced. ISSUES 2026-09-09.
//
// SPEND IS COUNTED FROM WHAT FINISHES. Every manager's AiUnitAdded already
// receives Unit::UseAs, the engine's own answer to "what is this unit for", so
// the categories cost nothing to maintain and cannot drift from what was built.
//------------------------------------------------------------------------------

// AIRDEF IS ITS OWN ROW. Anti-air and land defence used to share one category
// and one want kind, so a number meant only for anti-air throttled every tower
// on the map. See targets.as.
enum Cat { ARMY = 0, DEFENCE = 1, AIRDEF = 2, ECONOMY = 3, BUILDPOWER = 4, CATS = 5 };

array<float> gSpent(CATS, 0.f);
float gSpentTotal = 0.f;
int gNextBudgetLog = 0;
int gSpentAt = 0;

// THE SHARE IS OF RECENT SPEND, NOT OF THE WHOLE GAME. The rows above are a
// running total against a STEADY-STATE target, and the two are not the same
// question: the opening is necessarily almost all build power -- a lab and the
// first constructors -- so a lifetime share reads 1.00 against a 0.17 target
// and damps build power at the one moment it compounds. Old spend fades so
// the ledger reads the mix we are choosing NOW.
void BudgetDecay()
{
	if (ai.frame <= gSpentAt)
		return;
	const float tau = ai.GetTunable("apex_budget_tau", TUNE_BUDGET_TAU);
	const float dt = float(ai.frame - gSpentAt) / float(SECOND);
	gSpentAt = ai.frame;
	if (tau <= 1.f)
		return;
	float a = dt / tau;          // the first-order fade roles.as already uses
	if (a > 1.f)
		a = 1.f;
	const float k = 1.f - a;
	for (int i = 0; i < int(CATS); ++i) {
		gSpent[i] *= k;
		gBdhOrd[i] *= k;
	}
	gSpentTotal *= k;
	gLabBuilderSpent *= k;
	gPlantSpent *= k;
}
float gPlantSpent = 0.f;   // the plants' part of the build power row

// What the labs spend on constructors per second, from the same faded ledger. A lab's lines make the army AND the
// economy's hands: sized from the army's flow alone, Armada's air lab (its constructor plant) lost a third of its
// nanos and a quarter of its air constructors (11-12, arm510c vs arm510m).
float gLabBuilderSpent = 0.f;
float LabBuilderFlow()
{
	BudgetDecay();
	const float tau = ai.GetTunable("apex_budget_tau", TUNE_BUDGET_TAU);
	const float t = float(ai.frame) / float(SECOND);
	if ((tau <= 1.f) || (t <= 1.f))
		return 0.f;
	const float window = tau * (1.f - pow(2.718282f, -t / tau));   // a young game has not filled the fade yet
	return gLabBuilderSpent / window;
}

float ArmyFlow()
{
	BudgetDecay();
	const float tau = ai.GetTunable("apex_budget_tau", TUNE_BUDGET_TAU);
	const float t = float(ai.frame) / float(SECOND);
	if ((tau <= 1.f) || (t <= 1.f))
		return 0.f;
	return gSpent[ARMY] / (tau * (1.f - pow(2.718282f, -t / tau)));
}

// The target split of METAL SPENT. Deliberately one table in one place, so the
// question "what are we trying to build" has a single answer. Every entry is
// tunable.
//
// RELATIVE WEIGHTS, NOT PERCENTAGES: the four rows in targets.as are read at the
// current income and normalised against each other, so raising one row lowers
// the others without anything having to be re-balanced by hand -- the same
// contract the ROLE_ rows already had.
float RawTarget(Cat c)
{
	if ((c == AIRDEF) && Market::AatOn() && (ShareOverride("apex_share_airdef") < 0.f))
		return (RawTarget(ARMY) + RawTarget(DEFENCE)) * Market::AatShareRatio();
	float w = RawBase(c) * Market::PlanShareMult(int(c));
	// Enemy-stance lean: greed against a passive enemy, army/defence against
	// an aggressive one, neutral while blind. See Military::UpdateStance.
	w *= Military::StanceShareMult(int(c));
	// Losing the army faster than it kills raises the ARMY row itself; the
	// normalisation below then pays for it out of every other category. See
	// Military::LossArmyMult -- pressure-scaled and bounded, never a switch.
	if (c == ARMY)
		w *= Military::LossArmyMult() * Market::PersArmyMul() * Military::ProtectMult() * Market::TerritoryArmyMul();
	return w;
}

// GetTunable CACHES the value it returns on the FIRST call (CircuitAI.cpp
// GetTunable), so handing it a live curve as the "default" froze that curve at
// its frame-0 reading for the whole game. Every share below is a function of
// income, income is 0 at frame 0, and SPEND_ARMY's income-0 column is 0.0 --
// so the ARMY row was zero in every game ever played, and the other four sat
// on their opening columns. Read the override against a sentinel instead and
// evaluate the curve fresh on every call.
float ShareOverride(const string &in name)
{
	return ai.GetTunable(name, -1.f);
}

// The curve, read live -- or reproducing the cached frame-0 reading the bug
// produced, which is what every game to date actually played. Turning it on is
// an UNTUNED CHANGE, not just a fix: the targets.as numbers have never been
// exercised past column 0.
float CurveAt(const array<float>& in curve)
{
	return Targets::At(curve, 0.f);
}

float RawBase(Cat c)
{
	if (c == ARMY) {
		const float ov = ShareOverride("apex_share_army");
		if ((ov < 0.f) && Market::TtOnly())
			return Market::TeamTechIsSeat() ? 3.f : 10.f;
		return (ov >= 0.f) ? ov : CurveAt(Targets::SPEND_ARMY);
	}
	if (c == DEFENCE) {
		const float ov = ShareOverride("apex_share_defence");
		if ((ov < 0.f) && Market::TtOnly() && !Market::TeamTechIsSeat())
			return 1.f;
		return (ov >= 0.f) ? ov : CurveAt(Targets::SPEND_DEFENCE);
	}
	if (c == AIRDEF) {
		const float ov = ShareOverride("apex_share_airdef");
		return (ov >= 0.f) ? ov : CurveAt(Targets::SPEND_AIRDEF);
	}
	if (c == ECONOMY) {
		const float ov = ShareOverride("apex_share_economy");
		if ((ov < 0.f) && Market::TtOnly() && !Market::TeamTechIsSeat())
			return 3.f;
		return (ov >= 0.f) ? ov : CurveAt(Targets::SPEND_ECONOMY);
	}
	const float ov = ShareOverride("apex_share_buildpower");
	return (ov >= 0.f) ? ov : CurveAt(Targets::SPEND_BUILDPOWER);
}

// Kept for the frame: 80,000 reads a game each summed every row again (3% of the AI's script time, 4v4 Comet).
array<float> gTgtShare;
int gTgtShareAt = -1;
float TargetShare(Cat c)
{
	if ((gTgtShareAt != ai.frame) || (gTgtShare.length() != uint(CATS))) {
		gTgtShareAt = ai.frame;
		gTgtShare.resize(uint(CATS));
		float sum = 0.f;
		for (int i = 0; i < int(CATS); ++i) {
			gTgtShare[i] = RawTarget(Cat(i));
			sum += gTgtShare[i];
		}
		for (int i = 0; i < int(CATS); ++i)
			gTgtShare[i] = (sum > 0.f) ? (gTgtShare[i] / sum) : 0.f;
		const float pushed = Market::PushedShare();
		if (pushed > 0.f) {
			for (int i = 0; i < int(CATS); ++i)
				gTgtShare[i] *= 1.f - pushed;
			gTgtShare[int(ARMY)] += pushed;
		}
	}
	return gTgtShare[int(c)];
}

// An energy maker is ECONOMY whichever manager reports it: corsolar arrives here
// as UseAs::FENCE and was counted as defence. Decide from the unit, not the
// attribute.
bool IsEnergyBuilding(const CCircuitDef@ d)
{
	return (d !is null) && !d.IsMobile() && (aiEconomyMgr.GetEnergyMake(d) > 1.f);
}

Cat CatOf(const CCircuitDef@ def, Unit::UseAs usage)
{
	if (IsEnergyBuilding(def))
		return ECONOMY;
	// A static anti-air turret is spent from the air-defence row, not the land
	// one -- they are the same UseAs to the engine and must not be to us.
	if ((def !is null) && !def.IsMobile() && def.IsRoleAny(Unit::Role::AA.mask))
		return AIRDEF;
	switch (usage) {
	case Unit::UseAs::COMBAT:
	case Unit::UseAs::SUPER:
		return ARMY;
	case Unit::UseAs::FENCE:
		return DEFENCE;
	case Unit::UseAs::BUILDER:
	case Unit::UseAs::REZZER:
	case Unit::UseAs::FACTORY:
	case Unit::UseAs::ASSIST:
		return BUILDPOWER;
	default:
		break;
	}
	return ECONOMY;   // energy, geo, mex, convert, store, airpad
}

void NoteSpend(CCircuitUnit@ unit, Unit::UseAs usage)
{
	if (unit is null)
		return;
	// THE COMMANDER WAS NEVER A PURCHASE. It arrives at frame 0 and is 2,700
	// metal of the ledger's first reading, which is how build power came to
	// hold 100% of "spend" before anything had been built.
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return;
	// A finished plant's metal is spent and is not army. Left out, eight seats put 14,850 metal into 19 plants by minute
	// 10 against 8 of theirs and every share read near its target, with a third of their army (Supreme Isthmus 8v8).
	const float m = unit.circuitDef.costM;
	if (m <= 0.f)
		return;
	BudgetDecay();
	const Cat cat = CatOf(unit.circuitDef, usage);
	gSpent[cat] += m;
	gSpentTotal += m;
	const int did = int(unit.circuitDef.id);
	if (Catalog::gMobile[did] && Catalog::gBuilder[did])
		gLabBuilderSpent += m;
	if (usage == Unit::UseAs::FACTORY)
		gPlantSpent += m;
	if (cat == ARMY)
		gBdhArmyM += m;
	gBdhOrd[cat] = (gBdhOrd[cat] > m) ? (gBdhOrd[cat] - m) : 0.f;
}

float ShareOf(Cat c)
{
	BudgetDecay();
	return (gSpentTotal > 1.f) ? (gSpent[c] / gSpentTotal) : 0.f;
}

// How much a category's next purchase is worth, relative to its target.
//
// Above target it is damped, below target boosted -- the same "furthest below
// target wins" shape the army mix uses for roles, one level up. Bounded both
// ways so a category can never be switched off entirely.
const float BUDGET_MIN = 0.35f;
const float BUDGET_MAX = 2.0f;

float BudgetMult(Cat c)
{
	if (ai.GetTunable("apex_budget", TUNE_BUDGET) <= 0.f)
		return 1.f;
	const float target = TargetShare(c);
	if (target <= 0.f)
		return BUDGET_MIN;
	// Opening: nothing has been built, so every category reads zero and the
	// multiplier is its cap. That is correct -- everything is under target -- and
	// the ranking between them is unchanged because they all scale together.
	const float have = ShareOf(c);
	const float mult = target / ((have > 0.001f) ? have : 0.001f);
	const bool wide = Market::TtOnly() && !Market::TeamTechIsSeat();
	if (mult > (wide ? 4.f : BUDGET_MAX))
		return wide ? 4.f : BUDGET_MAX;
	if (mult < (wide ? 0.05f : BUDGET_MIN))
		return wide ? 0.05f : BUDGET_MIN;
	return mult;
}

// BUDGET HOLD: an order that skips the draw pays the draw's price. While army is
// under its share, a row over its own keeps mult(row) / mult(army) of an order --
// the relative weight the two would carry in one draw.
enum BdhPath { BDH_CON = 0, BDH_AIRCON = 1, BDH_T2CON = 2, BDH_BPHOIST = 3, BDH_DEFHOIST = 4, BDH_N = 5 };
const array<string> BDH_NAMES = {"conFloor", "airConFloor", "t2ConFloor", "bpHoist", "defHoist"};
bool gBdhOn = false;
bool gBdhRead = false;
array<int> gBdhAsk(BDH_N, 0);
array<int> gBdhSkip(BDH_N, 0);
int gBdhFacN = 0;
float gBdhFacKeep = 0.f;
float gBdhArmyM = 0.f;

bool BudgetHoldOn()
{
	if (!gBdhRead) {
		gBdhRead = true;
		gBdhOn = ai.GetTunable("apex_budget_hold", TUNE_BUDGET_HOLD) > 0.f;
	}
	return gBdhOn;
}

// Ordered and unfinished factory metal (apex_open_race): the hold reads it as spent, so it holds
// from the first order instead of from the first unit to finish.
array<float> gBdhOrd(CATS, 0.f);

void BudgetHoldNoteOrder(float m, bool hands)
{
	BudgetDecay();
	gBdhOrd[hands ? int(BUILDPOWER) : int(ARMY)] += m;
}

// Army and defence are one obligation: what the ground guns leave of their share is the army's to spend, not the
// economy's. The same for the anti-air row: it counts turrets only, and the mobile half of that answer is army.
float ArmyOwedShare()
{
	float left = TargetShare(DEFENCE) - ShareOf(DEFENCE);
	if (left < 0.f)
		left = 0.f;
	if (ai.GetTunable("apex_aa_owed", TUNE_AA_OWED) > 0.f) {
		const float aa = TargetShare(AIRDEF) - ShareOf(AIRDEF);
		left += (aa > 0.f) ? aa : 0.f;
	}
	return TargetShare(ARMY) + left;
}

float BudgetHoldMult(Cat c)
{
	if (!Market::OpenRaceOn())
		return BudgetMult(c);
	if (ai.GetTunable("apex_budget", TUNE_BUDGET) <= 0.f)
		return 1.f;
	const float target = (c == ARMY) ? ArmyOwedShare() : TargetShare(c);
	if (target <= 0.f)
		return BUDGET_MIN;
	BudgetDecay();
	float tot = gSpentTotal;
	for (int i = 0; i < int(CATS); ++i)
		tot += gBdhOrd[i];
	// The hold is asked for hands and nanos, never for a plant: the first lab's own metal read as build power over its
	// share and refused the constructors it was built to make, with the bank full (4v4 Comet, minutes 1-6).
	const float row = gSpent[c] - ((c == BUILDPOWER) ? gPlantSpent : 0.f);
	const float have = (tot > 1.f) ? (row + gBdhOrd[c]) / tot : 0.f;
	const float mult = target / ((have > 0.001f) ? have : 0.001f);
	const bool wide = Market::TtOnly() && !Market::TeamTechIsSeat();
	if (mult > (wide ? 4.f : BUDGET_MAX))
		return wide ? 4.f : BUDGET_MAX;
	if (mult < (wide ? 0.05f : BUDGET_MIN))
		return wide ? 0.05f : BUDGET_MIN;
	return mult;
}

float BudgetHoldKeep(Cat c)
{
	if (!BudgetHoldOn() || (c == ARMY))
		return 1.f;
	const float a = BudgetHoldMult(ARMY);
	if (a <= 1.f)
		return 1.f;
	const float m = BudgetHoldMult(c);
	return (m < 1.f) ? (m / a) : 1.f;
}

// A floor or hoist on `path` fires with probability BudgetHoldKeep; seeded like the line's draw.
bool BudgetHoldPasses(int path, Cat c, uint salt)
{
	++gBdhAsk[path];
	const float k = BudgetHoldKeep(c);
	if (k >= 1.f)
		return true;
	uint h = uint(ai.frame) * 2654435761 + salt * 40503 + uint(path) * 2246822519;
	h ^= (h >> 13);
	if (float(h % 10000) / 10000.f < k)
		return true;
	++gBdhSkip[path];
	return false;
}

void BudgetHoldNoteFac(float keep)
{
	++gBdhFacN;
	gBdhFacKeep += keep;
}

void BudgetHoldLog()
{
	string rows = "";
	const array<string> names = {"army", "def", "aa", "eco", "bp"};
	for (int i = 0; i < int(CATS); ++i)
		rows += " " + names[i] + "=" + formatFloat(ShareOf(Cat(i)), "", 0, 2)
			+ "/" + formatFloat(TargetShare(Cat(i)), "", 0, 2)
			+ "k" + formatFloat(BudgetHoldKeep(Cat(i)), "", 0, 2)
			+ ((gBdhOrd[i] > 0.f) ? ("m" + formatFloat(BudgetHoldMult(Cat(i)), "", 0, 2)) : "");
	string paths = "";
	for (int p = 0; p < int(BDH_N); ++p) {
		paths += " " + BDH_NAMES[p] + "=" + gBdhSkip[p] + "/" + gBdhAsk[p];
		gBdhAsk[p] = 0;
		gBdhSkip[p] = 0;
	}
	AiLog(Factory::T() + "apex: budgethold-stat t=" + ai.teamId + " on=" + (BudgetHoldOn() ? 1 : 0)
		+ rows + " skipped/asked:" + paths
		+ " facBuilders=" + gBdhFacN + "@" + formatFloat((gBdhFacN > 0) ? gBdhFacKeep / float(gBdhFacN) : 1.f, "", 0, 2)
		+ " armyM/min=" + int(gBdhArmyM)
		+ " ordered=" + int(gBdhOrd[ARMY]) + "/" + int(gBdhOrd[BUILDPOWER]));
	gBdhFacN = 0;
	gBdhFacKeep = 0.f;
	gBdhArmyM = 0.f;
}

void BudgetLog()
{
	if (ai.frame < gNextBudgetLog)
		return;
	gNextBudgetLog = ai.frame + 60 * SECOND;
	BudgetHoldLog();
	AiLog(Factory::T() + "apex: budget army=" + formatFloat(ShareOf(ARMY), "", 0, 2)
		+ "/" + formatFloat(TargetShare(ARMY), "", 0, 2)
		+ " def=" + formatFloat(ShareOf(DEFENCE), "", 0, 2)
		+ "/" + formatFloat(TargetShare(DEFENCE), "", 0, 2)
		+ " aa=" + formatFloat(ShareOf(AIRDEF), "", 0, 2)
		+ "/" + formatFloat(TargetShare(AIRDEF), "", 0, 2)
		+ " eco=" + formatFloat(ShareOf(ECONOMY), "", 0, 2)
		+ "/" + formatFloat(TargetShare(ECONOMY), "", 0, 2)
		+ " bp=" + formatFloat(ShareOf(BUILDPOWER), "", 0, 2)
		+ "/" + formatFloat(TargetShare(BUILDPOWER), "", 0, 2)
		// The income the target CURVES are indexed by. Every row in targets.as
		// is a function of this one number, so a wrong reading silently pins
		// every curve to its opening column.
		+ " mult=" + formatFloat(BudgetMult(ARMY), "", 0, 2)
		+ "/" + formatFloat(BudgetMult(DEFENCE), "", 0, 2)
		+ "/" + formatFloat(BudgetMult(AIRDEF), "", 0, 2)
		+ "/" + formatFloat(BudgetMult(ECONOMY), "", 0, 2)
		+ "/" + formatFloat(BudgetMult(BUILDPOWER), "", 0, 2)
		+ " armyW=" + formatFloat(RawBase(ARMY), "", 0, 2) + "*plan" + formatFloat(Market::PlanShareMult(int(ARMY)), "", 0, 2)
		+ "*stance" + formatFloat(Military::StanceShareMult(int(ARMY)), "", 0, 2) + "*loss" + formatFloat(Military::LossArmyMult(), "", 0, 2)
		+ "*pers" + formatFloat(Market::PersArmyMul(), "", 0, 2) + "*prot" + formatFloat(Military::ProtectMult(), "", 0, 2)
		+ " ecoW=" + formatFloat(RawBase(ECONOMY), "", 0, 2) + "*plan" + formatFloat(Market::PlanShareMult(int(ECONOMY)), "", 0, 2)
		+ "*stance" + formatFloat(Military::StanceShareMult(int(ECONOMY)), "", 0, 2)
		+ " defW=" + formatFloat(RawBase(DEFENCE), "", 0, 2) + "*plan" + formatFloat(Market::PlanShareMult(int(DEFENCE)), "", 0, 2)
		+ "*stance" + formatFloat(Military::StanceShareMult(int(DEFENCE)), "", 0, 2)
		+ " inc=" + formatFloat(Eco::MInc(), "", 0, 2)
		+ " total=" + formatFloat(gSpentTotal, "", 0, 0)
		+ " raw=" + formatFloat(gSpent[ARMY], "", 0, 0)
		+ "/" + formatFloat(gSpent[DEFENCE], "", 0, 0)
		+ "/" + formatFloat(gSpent[AIRDEF], "", 0, 0)
		+ "/" + formatFloat(gSpent[ECONOMY], "", 0, 0)
		+ "/" + formatFloat(gSpent[BUILDPOWER], "", 0, 0));
}

}  // namespace Brain
