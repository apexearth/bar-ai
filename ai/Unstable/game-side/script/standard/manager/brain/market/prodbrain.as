namespace Market {
// THE BASE'S PRODUCTION PICK (todo/central-build-brain.md, phase 2). One question for the base: of every
// plant, tech lab and strategic building any builder type of ours can start, which do we want? Read off the
// answers each builder type already holds (the memo), so it is a scan, not an election. Production wants of
// any other def leave every builder's list, so a T1 constructor no longer buys a lab copy the gantry it
// cannot build outranks; the pick itself competes in each election at its own price. (Handing the pick to
// a builder ahead of its election was tried at b4d32be9: plants at v=0.001 jumped every extractor, 4-23
// against v0.5.26 on the Mac. Choosing production against the rest is the base-wide decision, phase 3.)

const array<int> PB_SLOTS = {1, 7, 12};   // ProposeTech, ProposePlant, ProposeSuper
const int PB_STALE = 60 * SECOND;          // an answer a minute old is still what the base knows
int gPbAt = -1;
int gPbDef = -1;
int gPbUd = -1;
float gPbValue = 0.f;
float gPbSecond = 0.f;
int gPbSecondDef = -1;
int gPbDrops = 0;
int gNextPbLog = 0;

bool PbKind(int k)
{
	return (k == WK_PLANT) || (k == WK_TECH) || (k == WK_SUPER);
}

// apex-patch (local) 263: THE FIRST GANTRY OUTRANKS PLANT COPIES IN THE PICK (user 2026-12-22: "fix prodbrain to value first gantry
// for each bot above [second] T2"; "yes first gantry should also outrank T1 plant copies"; "When allowed"). The pick ranks by price,
// and a gantry's price never beat a plant copy's (pick=legavp:0.017 against leggant:0.006 in a01ea56d41ad), so decide.as's gantry
// pushes (140, 150) never saw the gantry. While a push would order our first gantry and the memo holds a priced gantry want, every
// land plant that is not a gantry is compared just below it. Spec docs/superpowers/specs/2026-12-22-apex-gantry-pick-design.md.
int gPbGantAt = -1;         // the frame gPbGantOk was read
bool gPbGantOk = false;     // a push would order our first gantry, and the cap has not timed out
int gPbCapSeat = -1;         // apex-patch (local) 263: the team host when the cap counter last ran (review 263)
int gPbCapUsed = 0;         // frames the cap decided the pick (D4); counted as 140's gGfhUsed counts held time
int gPbCapPrevAt = -1;      // the previous tick's frame
bool gPbCapWas = false;     // the previous tick was deciding
int gPbRearmAt = 0;         // the cap is off until this frame (0 = armed)
float gPbGantV = 0.f;       // the best gantry want's value this tick (0 = none or not allowed)
int gPbCapped = 0;          // plants compared at the cap this tick
const int PB_REARM = 120 * SECOND;   // apex-patch (local) 263: how long a timed-out cap rests (150's hoist rests 2 minutes too)

// a plant the cap lowers: a land production plant that is not a gantry. GfhAdvPlant without the tier test, and not a water plant
// (guard 1: a land gantry is no substitute for a sea seat's yard)
bool PbCapPlant(int d)
{
	if (!Catalog::ValidId(d) || Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0) || IsGantryDef(d))
		return false;
	return PlantClass(d) != PC_WATER;
}

// A push would order our first gantry (D1), and the cap has not timed out (D4). Cached per frame.
bool PbGantAllowed()
{
	if (gPbGantAt == ai.frame)
		return gPbGantOk;
	gPbGantAt = ai.frame;
	gPbGantOk = false;
	if (ai.GetTunable("apex_pb_gant_first", TUNE_PB_GANT_FIRST) <= 0.f)
		return false;
	// ACCEPTED (263): with no gantry offer in hand (not affordable, no site) the pick is by price, and 177 holds a second T2 plant
	// for at most apex_gantry_first_max_s (40 s) of held time.
	if (gPbRearmAt > 0) {
		if (ai.frame < gPbRearmAt)
			return false;
		gPbRearmAt = 0;
		gPbCapUsed = 0;
		AiLog(Factory::T() + "apex: pb-gant t=" + ai.teamId + " rearm");
	}
	if (IsthYardHold())
		return false;   // 141 removes the gantry in decide.as until a sea seat's first yard is ordered
	if (!((TeamGantIsHost() && GantFirstHold()) || (OwnT3Eligible() && OwnT3Hoistable())))
		return false;
	gPbGantOk = true;
	return true;
}

// an owned builder type of ours whose memo rows the pick reads
bool PbUdOk(int ud)
{
	return (ud >= 1) && (ud <= Catalog::gDefCount) && (gOwnCount[ud] > 0) && Catalog::gMobile[ud] && Catalog::gBuilder[ud];
}

// one memo row as the pick reads it: its want, or null when the row is empty, unpriced, not production, or stale.
// Both passes use it, so they cannot disagree on which rows count.
Want@ PbRowWant(int ud, int slot, int w)
{
	const int r = ud * MEMO_WAYS + w;
	Want@ c = gMemoW[slot][r];
	if ((c is null) || (c.def is null) || (c.value <= 0.f) || !PbKind(c.kind))
		return null;
	const int at = gMemoAt[slot][r];
	if ((at <= -30000) || (ai.frame - at > PB_STALE))
		return null;
	return c;
}

// the best value of a gantry want in the memo (0 = none)
float PbGantBest()
{
	float pbBest = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint oi = 0; oi < own.length(); ++oi) {
		if (!PbUdOk(own[oi]))
			continue;
		for (uint si = 0; si < PB_SLOTS.length(); ++si)
			for (int w = 0; w < MEMO_WAYS; ++w) {
				Want@ c = PbRowWant(own[oi], PB_SLOTS[si], w);
				if ((c is null) || !Catalog::ValidId(int(c.def.id)) || !IsGantryDef(int(c.def.id)))
					continue;
				if (c.value > pbBest)
					pbBest = c.value;
			}
	}
	return pbBest;
}

// The scan: the highest-valued production want. With pbCapTo > 0 a plant for PbCapPlant is compared at no more than 0.999 of it.
// Returns the highest raw value among the plants it lowered.
float PbScan(float pbCapTo)
{
	gPbDef = -1;
	gPbUd = -1;
	gPbValue = 0.f;
	gPbSecond = 0.f;
	gPbSecondDef = -1;
	gPbCapped = 0;
	float pbRawMax = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint oi = 0; oi < own.length(); ++oi) {
		const int ud = own[oi];
		if (!PbUdOk(ud))
			continue;
		for (uint si = 0; si < PB_SLOTS.length(); ++si) {
			const int slot = PB_SLOTS[si];
			for (int w = 0; w < MEMO_WAYS; ++w) {
				Want@ c = PbRowWant(ud, slot, w);
				if (c is null)
					continue;
				const int cd = int(c.def.id);
				float pbCv = c.value;
				// ACCEPTED (263): a super that is not a plant (Bertha, anti-nuke, silo, LRPC), a mex-up or any other want priced above the
				// gantry still wins the pick; only land plants are lowered to just under it.
				if ((pbCapTo > 0.f) && (pbCv > 0.999f * pbCapTo) && PbCapPlant(cd)) {
					if (pbCv > pbRawMax)
						pbRawMax = pbCv;
					pbCv = 0.999f * pbCapTo;
					++gPbCapped;
				}
				if (pbCv > gPbValue) {
					if (cd != gPbDef) {
						gPbSecond = gPbValue;
						gPbSecondDef = gPbDef;
					}
					gPbValue = pbCv;
					gPbDef = cd;
					gPbUd = ud;
				} else if ((cd != gPbDef) && (pbCv > gPbSecond)) {
					gPbSecond = pbCv;
					gPbSecondDef = cd;
				}
			}
		}
	}
	return pbRawMax;
}

void ProdBrainTick()
{
	if (gPbAt == ai.frame)
		return;
	gPbAt = ai.frame;
	gPbDef = -1;
	gPbUd = -1;
	gPbValue = 0.f;
	gPbSecond = 0.f;
	gPbSecondDef = -1;
	gPbGantV = 0.f;
	gPbCapped = 0;
	// The first plant is the opening order's decision (opennet.as).
	if ((gMemoAt.length() == 0) || (Factory::gFactoryCount == 0))
		return;
	{   // review 263: the counter starts again once a gantry of ours is ordered or stands, or the team host changes (as 140's gGfhSeat),
		// before the early return below, which every committed seat takes
		int pbTgDef = -1;
		if ((gPbCapUsed > 0) && ((gPbCapSeat != gTgSeat) || (TgOwnState(pbTgDef) > 0)))
			gPbCapUsed = 0;
		gPbCapSeat = gTgSeat;
	}
	if (PbGantAllowed())
		gPbGantV = PbGantBest();
	const float pbRaw = PbScan(gPbGantV);
	if (gPbGantV <= 0.f) {
		gPbCapWas = false;
		return;
	}
	// D4: the cap is deciding when the pick is a gantry that a plant outpriced. decide.as can still remove an allowed gantry for
	// every builder that can build it (108f's HfSuperHold, a site none reaches), and the pick cannot see that, so the loss is bounded.
	// ACCEPTED (263): up to apex_gantry_first_max_s (40 s) of that per 160 s (the rearm rest).
	const bool pbDeciding = (gPbDef >= 0) && IsGantryDef(gPbDef) && (pbRaw > gPbGantV);
	if (pbDeciding && gPbCapWas && (gPbCapPrevAt >= 0)) {
		const int pbGap = ai.frame - gPbCapPrevAt;
		gPbCapUsed += (pbGap < SECOND) ? pbGap : SECOND;   // a long gap between elections trips nothing in one step
	}
	gPbCapWas = pbDeciding;
	gPbCapPrevAt = ai.frame;
	if (gPbCapUsed > int(ai.GetTunable("apex_gantry_first_max_s", TUNE_GANTRY_FIRST_MAX_S) * float(SECOND))) {
		AiLog(Factory::T() + "apex: pb-gant t=" + ai.teamId + " lapse used=" + (gPbCapUsed / SECOND));
		gPbRearmAt = ai.frame + PB_REARM;
		gPbCapUsed = 0;
		gPbCapWas = false;
		gPbGantAt = ai.frame;
		gPbGantOk = false;
		gPbGantV = 0.f;
		PbScan(0.f);   // the lapse takes effect at once
	}
}

// A production want that is not the base's pick leaves the asker's list.
bool ProdBrainDrops(Want@ c)
{
	if ((c is null) || (c.def is null) || !PbKind(c.kind))
		return false;
	ProdBrainTick();
	if ((gPbDef < 0) || (int(c.def.id) == gPbDef))
		return false;
	++gPbDrops;
	return true;
}

void ProdBrainStat()
{
	if (ai.frame < gNextPbLog)
		return;
	gNextPbLog = ai.frame + 60 * SECOND;
	ProdBrainTick();
	AiLog("apex: prodbrain-stat t=" + ai.teamId
		+ " pick=" + ((gPbDef >= 0) ? Catalog::Def(gPbDef).GetName() : "-")
		+ ":" + formatFloat(gPbValue, "", 0, 3)
		+ " by=" + ((gPbUd > 0) ? Catalog::Def(gPbUd).GetName() : "-")
		+ " next=" + ((gPbSecondDef >= 0) ? Catalog::Def(gPbSecondDef).GetName() : "-")
		+ ":" + formatFloat(gPbSecond, "", 0, 3)
		+ " drops=" + gPbDrops
		+ " gant=" + formatFloat(gPbGantV, "", 0, 3)   // apex-patch (local) 263:
		+ " capped=" + gPbCapped
		+ " capUsed=" + (gPbCapUsed / SECOND)
		+ " rearm=" + ((gPbRearmAt > ai.frame) ? ((gPbRearmAt - ai.frame) / SECOND) : 0));
}

}  // namespace Market
