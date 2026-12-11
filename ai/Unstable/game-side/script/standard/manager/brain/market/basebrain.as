namespace Market {
// THE BASE BOARD (todo/central-build-brain.md, step 3): every want any builder is offered, one entry per kind, def
// and site, the best price kept. Every 2 s the base fills a portfolio from it in value order until the metal flow
// is spoken for: what to start and how many. With apex_base_pick on, a builder may start only a portfolio def, up to
// its count; joining a standing build, reclaim and repair stay open to every hand.

const int BB_CELL = 256;
const int BB_TTL = 20 * SECOND;
const int BB_PLAN = 2 * SECOND;
array<int> gBbKey;
array<Want@> gBbW;
array<int> gBbAt;
array<int> gBbBy;
array<int> gBbStartKind(WK_REPAIR + 1, 0);
array<float> gBbStartM(WK_REPAIR + 1, 0.f);
array<int> gBbPickKd;     // kind * 4096 + def of each portfolio def
array<int> gBbPickN;      // how many the portfolio wants started this plan
array<int> gBbPickDone;   // how many were started since the plan
int gBbPlanAt = -1;
int gBbPlans = 0;
float gBbBudget = 0.f, gBbPull = 0.f, gBbCut = 0.f, gBbMargin = 0.f;
int gBbTaken = 0;
int gBbNextLog = 0;
int gBbDrops = 0, gBbKept = 0;
int gBpOn = -1;

bool BasePickOn()
{
	if (gBpOn < 0)
		gBpOn = int(ai.GetTunable("apex_base_pick", TUNE_BASE_PICK) + 0.5f);
	return gBpOn > 0;
}

int BbKey(Want@ c)
{
	return ((c.kind * 4096 + int(c.def.id)) * 128 + int(c.pos.x) / BB_CELL) * 128 + int(c.pos.z) / BB_CELL;
}

int BbKd(Want@ c)
{
	return c.kind * 4096 + int(c.def.id);
}

// Hands' work, not a new project: never held to the portfolio.
bool BbFree(int k)
{
	return (k == WK_ASSIST) || (k == WK_RECLAIM) || (k == WK_REPAIR) || (k == WK_UNIT) || (k == WK_HAND);
}

void BoardNote(CCircuitUnit@ unit, const array<Want@>@ ranked)
{
	const int now = ai.frame;
	const int by = int(unit.circuitDef.id);
	for (uint i = 0; i < ranked.length(); ++i) {
		Want@ c = ranked[i];
		if ((c is null) || (c.def is null) || (c.value <= 0.f) || !OnMap(c.pos) || BbFree(c.kind))
			continue;
		const int k = BbKey(c);
		int at = gBbKey.find(k);
		if (at < 0) {
			gBbKey.insertLast(k);
			gBbW.insertLast(WantCopy(c));
			gBbAt.insertLast(now);
			gBbBy.insertLast(by);
			continue;
		}
		if ((now - gBbAt[at] > BB_TTL) || (c.value >= gBbW[at].value)) {
			@gBbW[at] = WantCopy(c);
			gBbBy[at] = by;
		}
		gBbAt[at] = now;
	}
}

array<IUnitTask@> gBbSeenT(256);
int gBbSeenAt = 0;
void BoardStarted(Want@ c, IUnitTask@ t)
{
	if ((c is null) || (c.kind < 0) || (c.def is null) || (t is null))
		return;
	for (uint i = 0; i < gBbSeenT.length(); ++i) {
		if (gBbSeenT[i] is t)
			return;
	}
	@gBbSeenT[uint(gBbSeenAt)] = t;
	gBbSeenAt = (gBbSeenAt + 1) % int(gBbSeenT.length());
	if (uint(c.kind) >= gBbStartKind.length()) {
		gBbStartKind.resize(uint(c.kind) + 1);
		gBbStartM.resize(uint(c.kind) + 1);
	}
	++gBbStartKind[c.kind];
	gBbStartM[c.kind] += c.mCost;
	const int pi = gBbPickKd.find(BbKd(c));
	if (pi >= 0)
		++gBbPickDone[pi];
}

// Metal draw of a project while it builds: its metal over its build time, the time floored so a want priced with a
// huge crew does not read as an instant sink.
float BbDraw(Want@ c)
{
	return c.mCost / ((c.buildSec > 10.f) ? c.buildSec : 10.f);
}

void BoardPlan()
{
	if ((gBbPlanAt >= 0) && (ai.frame - gBbPlanAt < BB_PLAN))
		return;
	gBbPlanAt = ai.frame;
	++gBbPlans;
	const int now = ai.frame;
	for (int i = int(gBbKey.length()) - 1; i >= 0; --i) {
		if (now - gBbAt[i] <= BB_TTL)
			continue;
		gBbKey.removeAt(i);
		gBbW.removeAt(i);
		gBbAt.removeAt(i);
		gBbBy.removeAt(i);
	}
	array<int> order;
	for (uint i = 0; i < gBbW.length(); ++i) {
		uint at = 0;
		while ((at < order.length()) && (gBbW[order[at]].value >= gBbW[i].value))
			++at;
		order.insertAt(at, int(i));
	}
	gBbBudget = Eco::MInc() + Eco::MCur() / 60.f;
	gBbPull = Eco::MPull();
	float free = gBbBudget - gBbPull;
	gBbPickKd.resize(0);
	gBbPickN.resize(0);
	gBbPickDone.resize(0);
	gBbCut = 0.f;
	gBbTaken = 0;
	// The best project always opens: a base whose metal is all spoken for still starts the one thing worth most,
	// and the flow it frees is the next plan's.
	for (uint oi = 0; oi < order.length(); ++oi) {
		if ((free <= 0.f) && (gBbTaken > 0))
			break;
		Want@ c = gBbW[order[oi]];
		free -= BbDraw(c);
		gBbCut = c.value;
		++gBbTaken;
		const int kd = BbKd(c);
		const int pi = gBbPickKd.find(kd);
		if (pi >= 0) {
			++gBbPickN[pi];
		} else {
			gBbPickKd.insertLast(kd);
			gBbPickN.insertLast(1);
			gBbPickDone.insertLast(0);
		}
	}
	// The margin: the value at which the metal flow ran out. A flow the whole board does not use has none.
	gBbMargin = (free <= 0.f) ? gBbCut : 0.f;
}

// A new project this hand was offered that is not the base's pick, or whose count the base has started, leaves its
// list. Before the first plant stands the opening order decides.
bool BasePickDrops(Want@ c)
{
	if (!BasePickOn() || (c is null) || (c.def is null) || BbFree(c.kind) || (Factory::gFactoryCount == 0)
		|| (gBbPlans < 2))
		return false;
	if (gBpOn == 2) {
		if (c.value >= gBbMargin) {
			++gBbKept;
			return false;
		}
		++gBbDrops;
		return true;
	}
	const int pi = gBbPickKd.find(BbKd(c));
	if ((pi >= 0) && (gBbPickDone[pi] < gBbPickN[pi])) {
		++gBbKept;
		return false;
	}
	++gBbDrops;
	return true;
}

void BoardLog()
{
	if (ai.frame < gBbNextLog)
		return;
	gBbNextLog = ai.frame + 60 * SECOND;
	string pick = "", did = "";
	for (uint i = 0; i < gBbPickKd.length(); ++i) {
		const int kd = gBbPickKd[i];
		pick += " " + KindName(kd / 4096) + ":" + Catalog::Def(kd % 4096).GetName() + "x" + gBbPickN[i];
	}
	for (uint k = 0; k < gBbStartKind.length(); ++k) {
		if (gBbStartKind[k] > 0)
			did += " " + KindName(int(k)) + "x" + gBbStartKind[k] + "(" + int(gBbStartM[k]) + "m)";
		gBbStartKind[k] = 0;
		gBbStartM[k] = 0.f;
	}
	AiLog("apex: basebrain t=" + ai.teamId + " on=" + (BasePickOn() ? gBpOn : 0) + " board=" + gBbW.length()
		+ " budget=" + formatFloat(gBbBudget, "", 0, 1) + " pull=" + formatFloat(gBbPull, "", 0, 1)
		+ " bp=" + formatFloat(BPCapacity(), "", 0, 1) + " portfolio=" + gBbTaken
		+ " cut=" + formatFloat(gBbCut * 1000.f, "", 0, 2) + " margin=" + formatFloat(gBbMargin * 1000.f, "", 0, 2) + " kept=" + gBbKept + " dropped=" + gBbDrops
		+ " |pick" + pick + " |started" + did);
	gBbKept = 0;
	gBbDrops = 0;
}

}  // namespace Market
