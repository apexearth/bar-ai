namespace Market {
// THE BASE'S PRODUCTION PICK (todo/central-build-brain.md, phase 2). One question for the base: of every
// plant, tech lab and strategic building any builder type of ours can start, which do we want? Read off the
// answers each builder type already holds (the memo), so it is a scan, not an election. A builder that can
// start the pick is handed it; production wants of any other def leave every builder's list, so a T1
// constructor no longer buys a lab copy the gantry it cannot build outranks.

const array<int> PB_SLOTS = {1, 7, 12};   // ProposeTech, ProposePlant, ProposeSuper
const int PB_STALE = 60 * SECOND;          // an answer a minute old is still what the base knows
int gPbAt = -1;
int gPbDef = -1;
int gPbUd = -1;
float gPbValue = 0.f;
float gPbSecond = 0.f;
int gPbSecondDef = -1;
int gPbHandAt = -100000;
int gPbHandDef = -1;
int gPbHands = 0;
int gPbDrops = 0;
int gPbPrevHandAt = -1;
int gNextPbLog = 0;

bool PbKind(int k)
{
	return (k == WK_PLANT) || (k == WK_TECH) || (k == WK_SUPER);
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
	// The first plant is the opening order's decision (opennet.as).
	if ((gMemoAt.length() == 0) || (Factory::gFactoryCount == 0))
		return;
	const array<int>@ own = OwnedDefs();
	for (uint oi = 0; oi < own.length(); ++oi) {
		const int ud = own[oi];
		if ((ud < 1) || (ud > Catalog::gDefCount) || (gOwnCount[ud] <= 0)
			|| !Catalog::gMobile[ud] || !Catalog::gBuilder[ud])
			continue;
		for (uint si = 0; si < PB_SLOTS.length(); ++si) {
			const int slot = PB_SLOTS[si];
			for (int w = 0; w < MEMO_WAYS; ++w) {
				const int r = ud * MEMO_WAYS + w;
				Want@ c = gMemoW[slot][r];
				if ((c is null) || (c.def is null) || (c.value <= 0.f) || !PbKind(c.kind))
					continue;
				const int at = gMemoAt[slot][r];
				if ((at <= -30000) || (ai.frame - at > PB_STALE))
					continue;
				const int cd = int(c.def.id);
				if ((cd == gPbHandDef) && (at <= gPbHandAt))
					continue;   // the answer the last hand-out consumed
				if (c.value > gPbValue) {
					if (cd != gPbDef) {
						gPbSecond = gPbValue;
						gPbSecondDef = gPbDef;
					}
					gPbValue = c.value;
					gPbDef = cd;
					gPbUd = ud;
				} else if ((cd != gPbDef) && (c.value > gPbSecond)) {
					gPbSecond = c.value;
					gPbSecondDef = cd;
				}
			}
		}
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

// The asker holds the pick: it starts it. Returns the index moved to the front, -1 if none.
int ProdBrainHand(CCircuitUnit@ unit, array<Want@>@ ranked)
{
	ProdBrainTick();
	if (gPbDef < 0)
		return -1;
	for (uint i = 0; i < ranked.length(); ++i) {
		Want@ c = ranked[i];
		if ((c is null) || (c.def is null) || !PbKind(c.kind) || (int(c.def.id) != gPbDef))
			continue;
		if (i > 0) {
			ranked.removeAt(i);
			ranked.insertAt(0, c);
		}
		const float since = (gPbPrevHandAt >= 0) ? float(ai.frame - gPbPrevHandAt) / SECOND : -1.f;
		AiLog("apex: prodbrain t=" + ai.teamId + " hand " + c.def.GetName()
			+ " v=" + formatFloat(c.value, "", 0, 3)
			+ " to " + unit.circuitDef.GetName() + " #" + unit.id
			+ " from=" + ((gPbUd > 0) ? Catalog::Def(gPbUd).GetName() : "?")
			+ " next=" + ((gPbSecondDef >= 0) ? Catalog::Def(gPbSecondDef).GetName() : "-")
			+ ":" + formatFloat(gPbSecond, "", 0, 3)
			+ " sincePrev=" + formatFloat(since, "", 0, 1)
			+ " spare=" + formatFloat(SpareMetalRate(), "", 0, 1)
			+ " drops=" + gPbDrops);
		gPbPrevHandAt = ai.frame;
		gPbHandAt = ai.frame;
		gPbHandDef = gPbDef;
		++gPbHands;
		gPbAt = -1;
		return 0;
	}
	return -1;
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
		+ " hands=" + gPbHands + " drops=" + gPbDrops);
}

}  // namespace Market
