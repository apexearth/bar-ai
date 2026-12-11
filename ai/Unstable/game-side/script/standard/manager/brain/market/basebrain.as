namespace Market {
// THE BASE BOARD (todo/central-build-brain.md, step 3): every want any builder is offered, one entry per kind, def
// and site, the best price kept, logged each minute beside the build tasks actually started.

const int BB_CELL = 256;
const int BB_TTL = 20 * SECOND;
array<int> gBbKey;
array<Want@> gBbW;
array<int> gBbAt;
array<int> gBbStartKind(WK_REPAIR + 1, 0);
array<float> gBbStartM(WK_REPAIR + 1, 0.f);
int gBbNextLog = 0;

int BbKey(Want@ c)
{
	return ((c.kind * 4096 + int(c.def.id)) * 128 + int(c.pos.x) / BB_CELL) * 128 + int(c.pos.z) / BB_CELL;
}

// Hands' work, not a new project.
bool BbFree(int k)
{
	return (k == WK_ASSIST) || (k == WK_RECLAIM) || (k == WK_REPAIR) || (k == WK_UNIT) || (k == WK_HAND);
}

// THE BASE PLAN (todo/central-build-brain.md step 3): planning, then execution.
// PLANNING: a table of the best next building of every kind for every builder type we own, each answer from that
// kind's own proposer, kept fresh a few questions per election. EXECUTION: a constructor is handed the entry worth most
// to it after its walk and only then is the order made; the entry is asked again at once, so the next copy is priced
// with this one in flight. A constructor with no entry it can take only helps, reclaims or repairs.
const array<int> BP_STEPS = {0, 1, 2, 3, 4, 5, 6, 7, 8, 14, 16, 17, 18};
const int BP_ASKS = 3;
const int BP_STALE = 30 * SECOND;
array<int> gBptUd;
array<int> gBptStep;
array<Want@> gBptW;
array<int> gBptAt;
array<Want@> gBpdW;
array<IUnitTask@> gBpdT;
array<AIFloat3> gBpdAt;
array<int> gBpdDef;
int gBpType = 0, gBpStep = 0;
int gBpOn = -1;
int gBpOpened = 0, gBpExpired = 0, gBpGiven = 0, gBpHandOnly = 0, gBpAsked = 0, gBpAssist = 0, gBpaNone = 0, gBpaLow = 0, gBpaRef = 0, gBpaLogAt = 0;
float gPlBestS = 0.f;

bool BasePlanOn()
{
	if (gBpOn < 0)
		gBpOn = (ai.GetTunable("apex_base_plan", TUNE_BASE_PLAN) > 0.f) ? 1 : 0;
	return gBpOn > 0;
}

bool BlSame(Want@ a, Want@ b)
{
	return (a.kind == b.kind) && (a.def is b.def) && (a.pos.distance2D(b.pos) < 64.f);
}

// A planned item whose task died with nothing standing: that def at that spot is not planned again for a while,
// doubling with each failure there.
array<int> gPlfDef;
array<AIFloat3> gPlfPos;
array<int> gPlfUntil;
array<int> gPlfN;
int gBpFailed = 0;
void PlFailNote(Want@ w)
{
	if ((w.kind != WK_MEX) && (w.kind != WK_MEXUP))
		return;
	const int d = int(w.def.id);
	for (uint i = 0; i < gPlfDef.length(); ++i) {
		if ((gPlfDef[i] == d) && (gPlfPos[i].distance2D(w.pos) < 64.f)) {
			gPlfN[i] = (gPlfN[i] < 6) ? (gPlfN[i] + 1) : 6;
			gPlfUntil[i] = ai.frame + (15 << gPlfN[i]) * SECOND;
			return;
		}
	}
	if (gPlfDef.length() >= 256) {
		gPlfDef.removeAt(0); gPlfPos.removeAt(0); gPlfUntil.removeAt(0); gPlfN.removeAt(0);
	}
	gPlfDef.insertLast(d);
	gPlfPos.insertLast(w.pos);
	gPlfUntil.insertLast(ai.frame + 15 * SECOND);
	gPlfN.insertLast(0);
}
bool PlFailed(Want@ w)
{
	if ((w.kind != WK_MEX) && (w.kind != WK_MEXUP))
		return false;
	const int d = int(w.def.id);
	for (uint i = 0; i < gPlfDef.length(); ++i) {
		if ((gPlfDef[i] == d) && (gPlfPos[i].distance2D(w.pos) < 64.f) && (ai.frame < gPlfUntil[i]))
			return true;
	}
	return false;
}

bool PlStarted(IUnitTask@ t)
{
	return (Requests::Workers(t) > 0) || (Requests::Progress(t) > 0.f);
}
CCircuitUnit@ BpRep(int ud)
{
	CCircuitUnit@ any = null;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || (int(u.circuitDef.id) != ud) || u.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
			continue;
		if (u.task is null)
			return u;
		if (any is null)
			@any = u;
	}
	return any;
}


int BptAt(int ud, int step)
{
	for (uint i = 0; i < gBptUd.length(); ++i) {
		if ((gBptUd[i] == ud) && (gBptStep[i] == step))
			return int(i);
	}
	gBptUd.insertLast(ud);
	gBptStep.insertLast(step);
	gBptW.insertLast(null);
	gBptAt.insertLast(-100000);
	return int(gBptUd.length()) - 1;
}

array<int> gBpwNull(20, 0), gBpwZero(20, 0), gBpwHand(20, 0), gBpwFail(20, 0), gBpwOk(20, 0);
void BptAsk(int ud, int step, CCircuitUnit@ rep)
{
	const int i = BptAt(ud, step);
	++gBpAsked;
	Want@ w = ProposeStep(step, rep);
	const int s = (step < 20) ? step : 19;
	if ((w is null) || (w.def is null) || !OnMap(w.pos)) {
		++gBpwNull[s];
		@w = null;
	} else if (w.value <= 0.f) {
		++gBpwZero[s];
		@w = null;
	} else if (BbFree(w.kind)) {
		++gBpwHand[s];
		@w = null;
	} else if (PlFailed(w)) {
		++gBpwFail[s];
		@w = null;
	} else {
		++gBpwOk[s];
		++gBpOpened;
	}
	@gBptW[i] = w;
	gBptAt[i] = ai.frame;
}

void BpTableLog()
{
	string steps = "";
	for (uint k = 0; k < BP_STEPS.length(); ++k) {
		const int s = BP_STEPS[k];
		steps += " s" + s + ":ok" + gBpwOk[s] + "/0v" + gBpwZero[s] + "/nul" + gBpwNull[s] + "/hand" + gBpwHand[s] + "/fail" + gBpwFail[s];
		gBpwOk[s] = 0; gBpwZero[s] = 0; gBpwNull[s] = 0; gBpwHand[s] = 0; gBpwFail[s] = 0;
	}
	string tab = "";
	for (uint i = 0; i < gBptW.length(); ++i) {
		Want@ w = gBptW[i];
		if (w is null)
			continue;
		tab += " " + Catalog::Def(gBptUd[i]).GetName() + ">" + w.def.GetName() + "=" + formatFloat(w.value, "", 0, 2);
	}
	AiLog("apex: baseplan-steps t=" + ai.teamId + steps);
	AiLog("apex: baseplan-table t=" + ai.teamId + tab);
}

// A dispatched item whose task died with nothing standing is a failure at that spot.
void BpdSweep()
{
	for (uint i = 0; i < gBpdT.length(); ) {
		IUnitTask@ t = gBpdT[i];
		if ((t !is null) && !t.IsDead()) {
			++i;
			continue;
		}
		if ((ComNearest(gBpdDef[i], gBpdAt[i], 96.f, CS_ANY) < 0) && (ComNearest(int(gBpdW[i].def.id), gBpdW[i].pos, 96.f, CS_ANY) < 0)) {
			PlFailNote(gBpdW[i]);
			++gBpFailed;
			if (gBpFailed <= 6)
				AiLog("apex: baseplan-fail t=" + ai.teamId + " want=" + gBpdW[i].def.GetName() + "@" + int(gBpdW[i].pos.x)
					+ "," + int(gBpdW[i].pos.z) + " task=" + Catalog::Def(gBpdDef[i]).GetName() + "@" + int(gBpdAt[i].x)
					+ "," + int(gBpdAt[i].z));
		}
		gBpdW.removeAt(i);
		gBpdT.removeAt(i);
		gBpdAt.removeAt(i);
		gBpdDef.removeAt(i);
	}
}

void BasePlanStep()
{
	BpdSweep();
	const array<int>@ own = OwnedDefs();
	if (own.length() == 0)
		return;
	int skips = 0;
	for (int a = 0; a < BP_ASKS; ++a) {
		if (gBpType >= int(own.length())) {
			gBpType = 0;
			gBpStep = 0;
		}
		const int ud = own[gBpType];
		CCircuitUnit@ rep = null;
		if ((ud > 0) && (ud <= Catalog::gDefCount) && (gOwnCount[ud] > 0) && Catalog::gMobile[ud] && Catalog::gBuilder[ud])
			@rep = BpRep(ud);
		if (rep is null) {
			++gBpType;
			gBpStep = 0;
			if (++skips <= int(own.length()))
				--a;
			continue;
		}
		BptAsk(ud, BP_STEPS[gBpStep], rep);
		++gBpStep;
		if (gBpStep >= int(BP_STEPS.length())) {
			gBpStep = 0;
			++gBpType;
		}
	}
}

int PlanBest(CCircuitUnit@ unit)
{
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	const AIFloat3 at = unit.GetPos(ai.frame);
	int best = -1;
	float bestS = 0.f;
	for (uint i = 0; i < gBptW.length(); ++i) {
		Want@ w = gBptW[i];
		if ((w is null) || (ai.frame - gBptAt[i] > BP_STALE))
			continue;
		if (!unit.circuitDef.CanBuild(w.def) || RecentlyRefused(unit, w) || PlFailed(w))
			continue;
		const float walk = (speed > 1.f) ? (at.distance2D(w.pos) / speed) : 60.f;
		float t = w.tCost + (walk - w.walkSec) * w.walkSlope;
		if (t < 0.f)
			t = 0.f;
		const float before = w.mCost + w.tCost;
		const float after = w.mCost + t;
		const float s = (after > 0.f) ? (w.value * before / after) : w.value;
		if (s > bestS) {
			bestS = s;
			best = int(i);
		}
	}
	gPlBestS = bestS;
	return best;
}

// Nothing in the table this hand can take: its own type's entries are asked again with this hand, whose place and
// state the stand-in's answers did not see.
int gBpReask = 0;
array<int> gBpReaskAt;
IUnitTask@ PlanDispatch(CCircuitUnit@ unit)
{
	int best = PlanBest(unit);
	const int ud = int(unit.circuitDef.id);
	if (gBpReaskAt.length() <= uint(ud))
		gBpReaskAt.resize(uint(ud) + 1);
	if ((best < 0) && (ai.frame - gBpReaskAt[ud] >= 10 * SECOND)) {
		gBpReaskAt[ud] = ai.frame;
		for (uint k = 0; k < BP_STEPS.length(); ++k)
			BptAsk(ud, BP_STEPS[k], unit);
		++gBpReask;
		best = PlanBest(unit);
	}
	if (best < 0)
		return null;
	{
		Want@ aw = ProposeStep(13, unit);
		if ((aw is null) || (aw.value <= 0.f))
			++gBpaNone;
		else if (aw.value <= gPlBestS) {
			++gBpaLow;
			if (ai.frame >= gBpaLogAt) {
				gBpaLogAt = ai.frame + 30 * SECOND;
				AiLog("apex: plan-assist t=" + ai.teamId + " " + unit.circuitDef.GetName() + " assist=" + ((aw.def !is null) ? aw.def.GetName() : "job")
					+ " v=" + formatFloat(aw.value * 1000.f, "", 0, 2) + " gain=" + formatFloat(aw.gain, "", 0, 2)
					+ " under " + gBptW[best].def.GetName() + " v=" + formatFloat(gPlBestS * 1000.f, "", 0, 2));
			}
		} else {
			IUnitTask@ at = ExecuteWant(unit, aw);
			if (at !is null) {
				++gBpAssist;
				return at;
			}
			++gBpaRef;
		}
	}
	if (gBptW[best] is null)
		return null;
	Want@ w = WantCopy(gBptW[best]);
	IUnitTask@ t = ExecuteWant(unit, w);
	@gBptW[best] = null;
	if (t is null) {
		NoteRefused(unit, w);
		++gBpExpired;
		return null;
	}
	for (uint i = 0; i < gBptW.length(); ++i) {
		if ((gBptW[i] !is null) && BlSame(gBptW[i], w))
			@gBptW[i] = null;
	}
	gBpdW.insertLast(w);
	gBpdT.insertLast(t);
	gBpdAt.insertLast(t.GetBuildPos());
	gBpdDef.insertLast((t.buildDef !is null) ? int(t.buildDef.id) : int(w.def.id));
	++gBpGiven;
	BoardStarted(w, t);
	MemoEvictKind(w.kind, (w.kind == WK_MEX) ? w.spotId : -1);
	CCircuitUnit@ rep = BpRep(gBptUd[best]);
	if (rep !is null)
		BptAsk(gBptUd[best], gBptStep[best], rep);
	return t;
}

void BoardNote(const array<Want@>@ ranked)
{
	const int now = ai.frame;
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
			continue;
		}
		if ((now - gBbAt[at] > BB_TTL) || (c.value >= gBbW[at].value))
			@gBbW[at] = WantCopy(c);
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
}

void BoardLog()
{
	if (ai.frame < gBbNextLog)
		return;
	gBbNextLog = ai.frame + 60 * SECOND;
	if (BasePlanOn())
		BpTableLog();
	const int now = ai.frame;
	for (int i = int(gBbKey.length()) - 1; i >= 0; --i) {
		if (now - gBbAt[i] <= BB_TTL)
			continue;
		gBbKey.removeAt(i);
		gBbW.removeAt(i);
		gBbAt.removeAt(i);
	}
	array<int> order;
	for (uint i = 0; i < gBbW.length(); ++i) {
		uint at = 0;
		while ((at < order.length()) && (gBbW[order[at]].value >= gBbW[i].value))
			++at;
		order.insertAt(at, int(i));
	}
	string top = "", did = "";
	for (uint oi = 0; (oi < order.length()) && (oi < 8); ++oi) {
		Want@ c = gBbW[order[oi]];
		top += " " + KindName(c.kind) + ":" + c.def.GetName() + "=" + formatFloat(c.value * 1000.f, "", 0, 1);
	}
	for (uint k = 0; k < gBbStartKind.length(); ++k) {
		if (gBbStartKind[k] > 0)
			did += " " + KindName(int(k)) + "x" + gBbStartKind[k] + "(" + int(gBbStartM[k]) + "m)";
		gBbStartKind[k] = 0;
		gBbStartM[k] = 0.f;
	}
	AiLog("apex: basebrain t=" + ai.teamId + " board=" + gBbW.length() + " income=" + formatFloat(Eco::MInc(), "", 0, 1)
		+ " pull=" + formatFloat(Eco::MPull(), "", 0, 1) + " bank=" + int(Eco::MCur())
		+ " plan=" + gBptW.length() + " asked=" + gBpAsked + " answers=" + gBpOpened + " given=" + gBpGiven + " refused=" + gBpExpired + " failed=" + gBpFailed + " handOnly=" + gBpHandOnly + " reask=" + gBpReask + " assist=" + gBpAssist + "/none" + gBpaNone + "/low" + gBpaLow + "/ref" + gBpaRef + " |started" + did + " |top" + top);
	gBpAsked = 0;
	gBpOpened = 0;
	gBpGiven = 0;
	gBpExpired = 0;
	gBpFailed = 0;
	gBpHandOnly = 0;
	gBpReask = 0;
}

}  // namespace Market
