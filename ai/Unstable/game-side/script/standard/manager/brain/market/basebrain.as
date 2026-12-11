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
		+ " |started" + did + " |top" + top);
}

}  // namespace Market
