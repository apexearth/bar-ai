namespace Market {
//------------------------------------------------------------------------------
// THE COMMITMENT LEDGER. One census of every immobile structure we own or have
// committed to, whatever its stage. Every other ownership read in the market is
// a partial truth with a lying window -- gOwnCount sees only finishes,
// Def().count only placed frames (nothing during the builder's walk),
// Requests::gLive only requests that still remember themselves -- and every
// duplicate-purchase bug in this AI's history was a want priced inside one of
// those windows. Proposers ask this ledger instead.
//
// States. ORDERED: a build task exists, nothing stands (the walk window).
// FRAMED: a nanoframe stands (with or without a live task -- an orphaned frame
// stays FRAMED with a null task). FINISHED: the structure works.
//
// Writers are the events (TaskAdded/TaskRemoved/UnitFinished/UnitDestroyed).
// ComSweep is a BACKSTOP for missed events, never the primary signal; it also
// promotes ORDERED->FRAMED, because no script event fires at nanoframe
// creation (verified: the C++ UnitCreated handler never crosses into script).
//
// Unit handles are NEVER stored (CCircuitUnit is NOCOUNT); ids are. The task
// handle is refcounted and safe to hold.
//------------------------------------------------------------------------------

const int CS_ORDERED  = 1;
const int CS_FRAMED   = 2;
const int CS_FINISHED = 4;
const int CS_COMING   = CS_ORDERED | CS_FRAMED;
const int CS_ANY      = CS_ORDERED | CS_FRAMED | CS_FINISHED;

array<int>        gComDef;
array<int>        gComState;
array<Id>         gComId;      // -1 until framed
array<AIFloat3>   gComPos;
array<IUnitTask@> gComTask;    // null once orphaned or finished
array<int>        gComAt;      // frame of last transition

int gComDriftUnit = 0;     // unit vanished without its death event reaching us
int gComDriftTask = 0;     // task vanished without its removal reaching us
int gComDriftEngine = 0;   // ledger vs Def().count disagreement (log-only)
int gComSweepNext = 199;   // phase offset -- see AiUpdate lockstep note
int gComSummaryNext = 0;

uint ComLen() { return gComDef.length(); }

// THE ROWS STILL UNDER CONSTRUCTION, ascending. The ledger keeps every building we stand, and the walks that ask only
// about work in progress went over all of it: the energy the open frames still owe took 9 ms a call late in a game.
array<int> gComOpen;
const array<int>@ ComOpenRows() { return gComOpen; }
void ComOpenGone(uint i)
{
	for (uint k = 0; k < gComOpen.length(); ) {
		if (gComOpen[k] == int(i)) {
			gComOpen.removeAt(k);
			continue;
		}
		if (gComOpen[k] > int(i))
			--gComOpen[k];
		++k;
	}
}

// THE LEDGER'S ROWS BY DEF, in row order: the per-def queries walked every row of a ledger that runs to thousands
// (ComNearest alone ~45M lines in 19 late minutes of an 8v8). Rebuilt when a row is added or removed (gComShape);
// a state or position change keeps the rows where they are. A def id off the catalog takes the full walk.
int gComShape = 0;
int gComByDefShape = -1;
array<array<int>@> gComByDef;
array<int> gComByDefUsed;
const array<int> COM_NO_ROWS;
bool ComRowsOk(int defId)
{
	return (defId >= 0) && (defId <= Catalog::gDefCount);
}
// Rows whose def is of protect class `cls`, ascending: the class asked once per def present, not once per row.
// Kept per class until the ledger's shape moves, once every def in it has its class memoised (census.as).
array<array<int>@> gRowsOfCls;
array<int> gRowsOfClsShape;
const array<int>@ ComRowsOfClass(int cls)
{
	ComRows(0);
	const bool keyed = (cls >= 0) && (cls < 64);
	if (keyed && (gRowsOfCls.length() <= uint(cls))) {
		gRowsOfCls.resize(uint(cls) + 1);
		gRowsOfClsShape.resize(uint(cls) + 1);
		for (uint c = 0; c < gRowsOfCls.length(); ++c)
			if (gRowsOfCls[c] is null) {
				@gRowsOfCls[c] = array<int>();
				gRowsOfClsShape[c] = -1;
			}
	}
	if (keyed && (gRowsOfClsShape[uint(cls)] == gComShape)) {
		return gRowsOfCls[uint(cls)];
	}
	array<int> rows;
	bool fixed = true;
	for (uint u = 0; u < gComByDefUsed.length(); ++u) {
		const int d = gComByDefUsed[u];
		if ((d < 0) || (d >= int(gProtClass.length())) || (gProtClass[d] == 0))
			fixed = false;
		if (ProtClassOf(d) != cls)
			continue;
		const array<int>@ r = gComByDef[uint(d)];
		for (uint k = 0; k < r.length(); ++k)
			rows.insertLast(r[k]);
	}
	rows.sortAsc();
	if (!keyed)
		return rows;
	@gRowsOfCls[uint(cls)] = rows;
	gRowsOfClsShape[uint(cls)] = fixed ? gComShape : -1;
	return gRowsOfCls[uint(cls)];
}

const array<int>@ ComRows(int defId)
{
	if (gComByDefShape != gComShape) {
		for (uint u = 0; u < gComByDefUsed.length(); ++u)
			gComByDef[uint(gComByDefUsed[u])].resize(0);
		gComByDefUsed.resize(0);
		if (gComByDef.length() < uint(Catalog::gDefCount + 1))
			gComByDef.resize(uint(Catalog::gDefCount + 1));
		for (uint i = 0; i < gComDef.length(); ++i) {
			const int d = gComDef[i];
			if (!ComRowsOk(d))
				continue;
			array<int>@ rows = gComByDef[uint(d)];
			if (rows is null) {
				@rows = array<int>();
				@gComByDef[uint(d)] = rows;
			}
			if (rows.length() == 0)
				gComByDefUsed.insertLast(d);
			rows.insertLast(int(i));
		}
		gComByDefShape = gComShape;
	}
	const array<int>@ rows = gComByDef[uint(defId)];
	return (rows is null) ? COM_NO_ROWS : rows;
}

// METAL ALREADY PROMISED, BUT NOT YET DRAWING. A commitment does not remove
// metal from the bank -- the lathe draws it over the whole build -- so every
// claimant reading metal.current sees the SAME pile and spends it independently.
// ORDERED rows ONLY: a FRAMED row's lathe is pulling, and that draw is already
// inside metal.pull, which every caller here tests separately.
float gMOrdVal = 0.f;
int   gMOrdFrame = -1;
int   gMOrdStamp = -1;

float MOrderedM()
{
	if ((gMOrdFrame == ai.frame) && (gMOrdStamp == gComStamp))
		return gMOrdVal;
	float m = 0.f;
	for (uint i = 0; i < ComLen(); ++i) {
		if (gComState[i] == CS_ORDERED)
			m += Catalog::gCostM[gComDef[i]];
	}
	gMOrdFrame = ai.frame;
	gMOrdStamp = gComStamp;
	gMOrdVal = m;
	return m;
}

// THE LEDGER'S REVISION, for the aggregates no index can help: a whole-ledger
// sum has no radius, so the only cheap exact answer is the last one, and this is
// what says it still holds. Bumped by every write to a row -- insert, drop, and
// the state/task/position transitions in between -- so a memo keyed on
// (frame, stamp) cannot survive a change the way a frame-only memo would.
// EVERY writer of gComDef/gComState/gComId/gComPos/gComTask/gComAt is in this
// file; the readers elsewhere never assign.
int gComStamp = 0;

// THE LEDGER'S SPATIAL INDEX, so a "what of ours is near here" ask costs its own
// neighbourhood rather than the whole ledger.
//
// REBUILD-ON-CHANGE, NOT AN INDEX THAT ROTS: ComDrop uses removeAt, so a removal
// shifts every row after it and any stored row index is wrong from that instant.
// The grid is therefore thrown away whenever a row moves, and the next query
// rebuilds it before answering -- the same O(rows) walk it replaces, amortised
// over every query until the next mutation. An APPEND shifts nothing and goes
// straight in, which is what keeps the nano burst (Take, task added, Take again,
// sixteen times in one execution) from rebuilding sixteen times.
Grid::Cells gComGrid;
bool gComGridDirty = true;
uint gComGridN = 0;
// The largest footprint half-extent in the ledger, for the callers whose reach
// is the CANDIDATE's own size (AnchorDefAt). Only ever grows between rebuilds,
// so a stale value is too large, which costs candidates and never answers.
float gComGridMaxHalf = 0.f;

float ComHalfOf(int d)
{
	if (!Catalog::ValidId(d))
		return 0.f;
	const float hx = float(Catalog::gFootX[d]) * 8.f;
	const float hz = float(Catalog::gFootZ[d]) * 8.f;
	return (hx > hz) ? hx : hz;
}

void ComGridDrop()
{
	gComGridDirty = true;
}

void ComGridAppend()
{
	// Only valid for a row appended at the very end of a current grid; anything
	// else falls back to the rebuild.
	if (gComGridDirty || (gComGridN + 1 != gComDef.length())) {
		gComGridDirty = true;
		return;
	}
	const uint i = gComGridN;
	gComGrid.Add(gComPos[i].x, gComPos[i].z);
	const float h = ComHalfOf(gComDef[i]);
	if (h > gComGridMaxHalf)
		gComGridMaxHalf = h;
	gComGridN = gComDef.length();
}

void ComGridBuild()
{
	if (!gComGridDirty && (gComGridN == gComDef.length()))
		return;
	// One bucket per 256 elmos of map: a base-sized query touches a handful of
	// them, and the whole grid is a few hundred ints to clear.
	gComGrid.Begin(256.f, 0.f, 0.f,
			float(AiTerrainWidth()), float(AiTerrainHeight()));
	gComGridMaxHalf = 0.f;
	for (uint i = 0; i < gComDef.length(); ++i) {
		gComGrid.Add(gComPos[i].x, gComPos[i].z);
		const float h = ComHalfOf(gComDef[i]);
		if (h > gComGridMaxHalf)
			gComGridMaxHalf = h;
	}
	gComGridN = gComDef.length();
	gComGridDirty = false;
}

// The largest footprint half-extent any row carries. Through the build, because
// an append that fell back to the rebuild has not folded its own row in yet, and
// a stale-LOW reach is a query that misses.
float ComMaxHalf()
{
	ComGridBuild();
	return gComGridMaxHalf;
}

// Candidate ROWS whose position lies in the box of half-extent `r` around `at`,
// left in gComGrid.hit. A superset of any circle of radius r: the caller applies
// its own test, exactly as it did over the whole ledger.
void ComNear(const AIFloat3 &in at, float r)
{
	ComGridBuild();
	gComGrid.Query(at.x, at.z, r);
}

int ComFindTask(IUnitTask@ t)
{
	if (t is null)
		return -1;
	for (uint i = 0; i < gComTask.length(); ++i) {
		if (gComTask[i] is t)
			return int(i);
	}
	return -1;
}

int ComFindId(Id id)
{
	if (int(id) < 0)
		return -1;
	for (uint i = 0; i < gComId.length(); ++i) {
		if (gComId[i] == id)
			return int(i);
	}
	return -1;
}

void ComDrop(uint i)
{
	ComOpenGone(i);
	gComDef.removeAt(i);
	++gComShape;
	gComState.removeAt(i);
	gComId.removeAt(i);
	gComPos.removeAt(i);
	gComTask.removeAt(i);
	gComAt.removeAt(i);
	ComGridDrop();
	++gComStamp;
}

// Promote a row to FRAMED on the frame unit `uid`. If another row already
// carries that id (a later request adopted an orphaned frame), the two are the
// same structure: keep the id-bearing row, hand it this row's task if it has
// none, and drop this row. Returns the surviving row index.
int ComBindFrame(uint i, Id uid, const AIFloat3 &in where)
{
	for (uint j = 0; j < gComId.length(); ++j) {
		if ((j == i) || (gComId[j] != uid))
			continue;
		if ((gComTask[j] is null) && (gComTask[i] !is null))
			@gComTask[j] = gComTask[i];
		ComDrop(i);
		return (j > i) ? int(j - 1) : int(j);
	}
	gComId[i] = uid;
	gComPos[i] = where;
	ComGridDrop();   // a row that MOVED invalidates its bucket
	++gComStamp;
	if (gComState[i] == CS_ORDERED) {
		gComState[i] = CS_FRAMED;
		gComAt[i] = ai.frame;
	}
	return int(i);
}

void ComTaskAdded(IUnitTask@ task)
{
	if ((task is null) || (task.buildDef is null))
		return;
	const int d = int(task.buildDef.id);
	if (Catalog::gMobile[d])
		return;
	if (ComFindTask(task) >= 0)
		return;
	AatNoteComOrder(d);
	gComDef.insertLast(d);
	++gComShape;
	gComOpen.insertLast(int(gComDef.length()) - 1);
	gComState.insertLast(CS_ORDERED);
	gComId.insertLast(Id(-1));
	gComPos.insertLast(task.GetBuildPos());
	gComTask.insertLast(task);
	gComAt.insertLast(ai.frame);
	ComGridAppend();
	++gComStamp;
}

void ComTaskRemoved(IUnitTask@ task, bool done)
{
	int i = ComFindTask(task);
	if (i < 0)
		return;
	// A removal that follows the frame's own death still carries the target
	// handle; GetTeamUnit is the aliveness test (a destroyed unit is already
	// unregistered by the time this event runs).
	CCircuitUnit@ tgt = task.target;   // transient read only -- NOCOUNT
	if ((tgt !is null) && (tgt.circuitDef !is null)
		&& (ai.GetTeamUnit(tgt.id) !is null))
	{
		i = ComBindFrame(uint(i), tgt.id, tgt.GetPos(ai.frame));
	}
	@gComTask[i] = null;
	++gComStamp;
	// done: the finish event sets/has set FINISHED by id. !done with no frame:
	// nothing stands, the commitment is gone.
	if (!done && (gComState[i] != CS_FINISHED) && (int(gComId[i]) < 0))
		ComDrop(uint(i));
}

void ComUnitFinished(CCircuitUnit@ unit)
{
	if ((unit is null) || (unit.circuitDef is null))
		return;
	const int d = int(unit.circuitDef.id);
	if (Catalog::gMobile[d])
		return;
	const AIFloat3 at = unit.GetPos(ai.frame);
	int i = ComFindId(unit.id);
	if (i < 0) {
		// The finish can land before the task learned its target: match the
		// order by def and ground (build positions are snapped, the pad is
		// geometric tolerance, not policy).
		for (uint j = 0; j < gComDef.length(); ++j) {
			if ((gComState[j] == CS_ORDERED) && (gComDef[j] == d)
				&& (at.distance2D(gComPos[j]) < 64.f))
			{
				i = int(j);
				break;
			}
		}
	}
	if (i < 0) {
		// Never task-tracked: resurrected, or otherwise engine-made.
		gComDef.insertLast(d);
		++gComShape;
		gComState.insertLast(CS_FINISHED);
		gComId.insertLast(unit.id);
		gComPos.insertLast(at);
		IUnitTask@ none = null;
		gComTask.insertLast(none);
		gComAt.insertLast(ai.frame);
		ComGridAppend();
		++gComStamp;
		return;
	}
	i = ComBindFrame(uint(i), unit.id, at);
	{
		const int oi = gComOpen.find(i);
		if (oi >= 0)
			gComOpen.removeAt(oi);
	}
	gComState[i] = CS_FINISHED;
	@gComTask[i] = null;
	gComAt[i] = ai.frame;
	++gComStamp;
}

void ComUnitDead(CCircuitUnit@ unit)
{
	if (unit is null)
		return;
	const int i = ComFindId(unit.id);
	if (i >= 0)
		ComDrop(uint(i));
}

int ComCountOf(int defId, int mask)
{
	int n = 0;
	if (ComRowsOk(defId)) {
		const array<int>@ rows = ComRows(defId);
		for (uint k = 0; k < rows.length(); ++k) {
			if ((gComState[uint(rows[k])] & mask) != 0)
				++n;
		}
		return n;
	}
	for (uint i = 0; i < gComDef.length(); ++i) {
		if ((gComDef[i] == defId) && ((gComState[i] & mask) != 0))
			++n;
	}
	return n;
}

// Unfinished rows count only with hands on them: an unmanned order or frame is
// a held placeholder (the async-sim-orders law) whose manning path IS the
// def's own want -- counting it as satisfied strangles that path.
int ComCountManned(int defId, int mask)
{
	int n = 0;
	const bool byDef = ComRowsOk(defId);
	const array<int>@ rows = byDef ? ComRows(defId) : COM_NO_ROWS;
	const uint len = byDef ? rows.length() : gComDef.length();
	for (uint k = 0; k < len; ++k) {
		const uint i = byDef ? uint(rows[k]) : k;
		if ((gComDef[i] != defId) || ((gComState[i] & mask) == 0))
			continue;
		if (gComState[i] != CS_FINISHED) {
			if ((gComTask[i] is null) || (Requests::Workers(gComTask[i]) == 0))
				continue;
		}
		++n;
	}
	return n;
}

// An order nobody walks to and nothing stands on (Requests::AbandonedOrder).
bool ComAbandoned(uint i)
{
	return (gComState[i] == CS_ORDERED) && Requests::AbandonedOrder(gComTask[i], gComAt[i]);
}

// Any row of this def, a released order aside.
bool ComAnyHeld(int defId)
{
	const bool byDef = ComRowsOk(defId);
	const array<int>@ rows = byDef ? ComRows(defId) : COM_NO_ROWS;
	const uint len = byDef ? rows.length() : gComDef.length();
	for (uint k = 0; k < len; ++k) {
		const uint i = byDef ? uint(rows[k]) : k;
		if ((gComDef[i] == defId) && !ComAbandoned(i))
			return true;
	}
	return false;
}

bool ComAny(int defId, int mask)
{
	const bool byDef = ComRowsOk(defId);
	const array<int>@ rows = byDef ? ComRows(defId) : COM_NO_ROWS;
	const uint len = byDef ? rows.length() : gComDef.length();
	for (uint k = 0; k < len; ++k) {
		const uint i = byDef ? uint(rows[k]) : k;
		if ((gComDef[i] == defId) && ((gComState[i] & mask) != 0))
			return true;
	}
	return false;
}

int ComNearest(int defId, const AIFloat3 &in pos, float reach, int mask)
{
	int best = -1;
	float bestD = reach;
	const bool byDef = ComRowsOk(defId);
	const array<int>@ rows = byDef ? ComRows(defId) : COM_NO_ROWS;
	const uint len = byDef ? rows.length() : gComDef.length();
	for (uint k = 0; k < len; ++k) {
		const uint i = byDef ? uint(rows[k]) : k;
		if ((gComDef[i] != defId) || ((gComState[i] & mask) == 0))
			continue;
		const float dd = pos.distance2D(gComPos[i]);
		if (dd < bestD) {
			bestD = dd;
			best = int(i);
		}
	}
	return best;
}

// Any lathe in the ledger, ordered or standing, within `reach` of `pos`.
bool ComLatheNear(const AIFloat3& in pos, float reach)
{
	// Any match will do, so bucket order costs nothing here.
	ComNear(pos, reach);
	for (uint q = 0; q < gComGrid.hit.length(); ++q) {
		const uint i = uint(gComGrid.hit[q]);
		if (IsLatheDef(gComDef[i]) && (pos.distance2D(gComPos[i]) < reach))
			return true;
	}
	return false;
}

float ComLeftM(uint i)
{
	if (i >= gComDef.length())
		return 0.f;
	const float cost = Catalog::gCostM[gComDef[i]];
	if (gComState[i] == CS_FINISHED)
		return 0.f;
	if (gComTask[i] !is null)
		return cost * (1.f - Requests::Progress(gComTask[i]));
	if (int(gComId[i]) >= 0) {
		CCircuitUnit@ u = ai.GetTeamUnit(gComId[i]);
		if (u !is null)
			return cost * (1.f - u.GetHealthPercent());
	}
	return cost;
}

float ComProgress(uint i)
{
	if (i >= gComDef.length())
		return 0.f;
	if (gComState[i] == CS_FINISHED)
		return 1.f;
	if (gComTask[i] !is null)
		return Requests::Progress(gComTask[i]);
	if (int(gComId[i]) >= 0) {
		CCircuitUnit@ u = ai.GetTeamUnit(gComId[i]);
		if (u !is null) {
			const float h = u.GetHealthPercent();
			return (h < 0.f) ? 0.f : ((h > 1.f) ? 1.f : h);
		}
	}
	return 0.f;
}

// EVERY BIG REACTOR THE LEDGER SAYS IS RISING -- and how many of them could
// still take another pair of hands. The founding gate used to ask gLive, which
// holds TASKS: a frame whose request died is invisible there, and so were the
// ones a nano was quietly finishing. Both are sites, and a gate that cannot
// see them founds another beside them. The ledger is the register that
// survives the task, so the gate asks it instead. Cached per frame: the
// founding gate asks this on every big-energy request and the scan walks the
// whole ledger. Invalidated by hand whenever a big-energy request is
// registered or forgotten, so a second ask in the SAME frame cannot be
// answered from a snapshot taken before the first one landed.
int gBigEFrame = -1;
uint gBigEN = 0;
uint gBigERoom = 0;

void ComBigEInvalidate()
{
	gBigEFrame = -1;
}

// The best energy OUTPUT among expensive-energy buildings currently rising.
// Lives here rather than in Requests because gComDef is a global and market.as
// is included after builder.as.
float ComBigEnergyBestMakeE()
{
	float best = 0.f;
	for (uint i = 0; i < gComDef.length(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const int d = gComDef[i];
		if (!Catalog::ValidId(d))
			continue;
		if (!Requests::IsBigEnergy(ai.GetCircuitDef(d)))
			continue;
		if (Catalog::gMakeE[d] > best)
			best = Catalog::gMakeE[d];
	}
	return best;
}

// The best rising reactor's energy per unit of build time it has LEFT; false
// when none rises. The comparison BigEnergyBetterThanRising makes.
// A rising def that `want` beats on energy per metal AND per build time holds
// nothing against it: an advanced solar under way refused every fusion.
bool ComBigEnergyBestRate(float &out rate, int want = -1)
{
	rate = 0.f;
	bool any = false;
	const bool cmp = Catalog::ValidId(want) && (Catalog::gCostM[want] > 1.f)
			&& (Catalog::gBuildTime[want] > 1.f);
	for (uint i = 0; i < gComDef.length(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const int d = gComDef[i];
		if (!Catalog::ValidId(d))
			continue;
		if (!Requests::IsBigEnergy(ai.GetCircuitDef(d)))
			continue;
		const float bt = Catalog::gBuildTime[d];
		if (bt <= 1.f)
			continue;
		if (cmp && (Catalog::gCostM[d] > 1.f)
				&& (Catalog::gMakeE[want] / Catalog::gCostM[want] > Catalog::gMakeE[d] / Catalog::gCostM[d])
				&& (Catalog::gMakeE[want] / Catalog::gBuildTime[want] > Catalog::gMakeE[d] / bt))
			continue;
		IUnitTask@ t = gComTask[i];
		float left = 1.f;
		if ((t !is null) && !t.IsDead())
			left = 1.f - Requests::Progress(t);
		if (left < 0.02f)
			left = 0.02f;
		const float r = Catalog::gMakeE[d] / (bt * left);
		if (r > rate)
			rate = r;
		any = true;
	}
	return any;
}

uint ComBigEnergyRising(uint &out room)
{
	if (gBigEFrame == ai.frame) {
		room = gBigERoom;
		return gBigEN;
	}
	room = 0;
	uint n = 0;
	for (uint i = 0; i < gComDef.length(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const int d = gComDef[i];
		if (!Catalog::ValidId(d))
			continue;
		CCircuitDef@ def = ai.GetCircuitDef(d);
		if (!Requests::IsBigEnergy(def))
			continue;
		++n;
		IUnitTask@ t = gComTask[i];
		const uint busy = ((t is null) || t.IsDead()) ? 0 : Requests::Workers(t);
		if (busy < Requests::SiteWorkerCap(def))
			++room;
	}
	gBigEFrame = ai.frame;
	gBigEN = n;
	gBigERoom = room;
	return n;
}

string ComBigEnergyRisingDesc()
{
	string s = "";
	for (uint i = 0; i < gComDef.length(); ++i) {
		if (gComState[i] == CS_FINISHED)
			continue;
		const int d = gComDef[i];
		if (!Catalog::ValidId(d))
			continue;
		CCircuitDef@ def = ai.GetCircuitDef(d);
		if (!Requests::IsBigEnergy(def))
			continue;
		IUnitTask@ t = gComTask[i];
		const uint busy = ((t is null) || t.IsDead()) ? 0 : Requests::Workers(t);
		s += " " + def.GetName() + "/" + ((gComState[i] == CS_FRAMED) ? "framed" : "ordered")
			+ "/w" + busy + ((t is null) ? "/noTask" : "")
			+ "/age" + ((ai.frame - gComAt[i]) / SECOND) + "s"
			+ "@" + int(gComPos[i].x) + "," + int(gComPos[i].z);
	}
	return s;
}

// The orphan register: a frame whose request died is FRAMED with no task.
bool ComIsOrphan(uint i)
{
	return (gComState[i] == CS_FRAMED) && (gComTask[i] is null);
}

uint ComOrphanCount(int defId)
{
	uint n = 0;
	for (uint i = 0; i < gComDef.length(); ++i) {
		if ((gComDef[i] == defId) && ComIsOrphan(i))
			++n;
	}
	return n;
}

// Is this one frame still standing orphaned? The stall-interrupt debt asks by
// unit id, not by def: what it owes is the frame IT left, and any other frame
// of the same def is somebody else's job.
bool ComOrphanById(Id frameId)
{
	for (uint i = 0; i < gComId.length(); ++i) {
		if ((gComId[i] == frameId) && ComIsOrphan(i))
			return true;
	}
	return false;
}

bool ComFramedById(Id frameId)
{
	for (uint i = 0; i < gComId.length(); ++i) {
		if ((gComId[i] == frameId) && (gComState[i] == CS_FRAMED))
			return true;
	}
	return false;
}

// The orphaned frame of `defId` nearest `from` (reach < 0 = anywhere),
// resolved to the live unit; a row whose unit is gone is ComSweep's business.
CCircuitUnit@ ComOrphanUnit(int defId, const AIFloat3 &in from, float reach)
{
	CCircuitUnit@ best = null;
	float bestD = (reach < 0.f) ? 1.0e9f : reach;
	// Requests::Take asks this through PendNear on EVERY request, so the walk
	// was (requests) x (ledger rows). A bounded ask goes through the index; an
	// unbounded one (PendAnyOfDef, or an off-map `from`, which prices every row
	// at zero distance) has no box and stays a walk.
	if ((reach >= 0.f) && OnMap(from)) {
		int bestRow = -1;
		ComNear(from, reach);
		for (uint q = 0; q < gComGrid.hit.length(); ++q) {
			const uint i = uint(gComGrid.hit[q]);
			if ((gComDef[i] != defId) || !ComIsOrphan(i))
				continue;
			const float dd = from.distance2D(gComPos[i]);
			// The walk let an equal distance replace the incumbent, so the
			// LAST such row won it; bucket order is not ledger order.
			if ((dd > bestD) || ((dd == bestD) && (int(i) < bestRow)))
				continue;
			CCircuitUnit@ u = ai.GetTeamUnit(gComId[i]);
			if (u is null)
				continue;
			@best = u;
			bestD = dd;
			bestRow = int(i);
		}
		return best;
	}
	for (uint i = 0; i < gComDef.length(); ++i) {
		if ((gComDef[i] != defId) || !ComIsOrphan(i))
			continue;
		const float dd = OnMap(from) ? from.distance2D(gComPos[i]) : 0.f;
		if (dd > bestD)
			continue;
		CCircuitUnit@ u = ai.GetTeamUnit(gComId[i]);
		if (u is null)
			continue;
		@best = u;
		bestD = dd;
	}
	return best;
}

// Shadow reads: a consumer computes its old answer and the ledger's answer,
// returns the old one, and this records the disagreement. A flip whose shadow
// stayed clean is a proven no-op; one that didn't is a measured change, with
// its data in hand before it ships.
array<string> gShadowWho;
array<int> gShadowNext;
array<int> gShadowMiss;
void ComShadowNote(const string &in who, int oldV, int newV)
{
	if (oldV == newV)
		return;
	int s = -1;
	for (uint i = 0; i < gShadowWho.length(); ++i) {
		if (gShadowWho[i] == who) {
			s = int(i);
			break;
		}
	}
	if (s < 0) {
		gShadowWho.insertLast(who);
		gShadowNext.insertLast(0);
		gShadowMiss.insertLast(0);
		s = int(gShadowWho.length()) - 1;
	}
	++gShadowMiss[s];
	if (ai.frame < gShadowNext[s])
		return;
	gShadowNext[s] = ai.frame + 10 * SECOND;
	AiLog("apex: ledger shadow " + who + " old=" + oldV + " new=" + newV
		+ " misses=" + gShadowMiss[s]);
}

void ComDriftLog(uint i, const string &in why)
{
	CCircuitDef@ cd = Catalog::Def(gComDef[i]);
	AiLog("apex: ledger drift t=" + ai.teamId + " "
		+ ((cd is null) ? ("def" + gComDef[i]) : cd.GetName())
		+ " state=" + gComState[i] + " id=" + gComId[i] + " why=" + why);
}

void ComSweep()
{
	if (ai.frame < gComSweepNext)
		return;
	gComSweepNext = ai.frame + 5 * SECOND;
	for (int i = int(gComDef.length()) - 1; i >= 0; --i) {
		const uint ui = uint(i);
		if (gComState[ui] == CS_ORDERED) {
			IUnitTask@ t = gComTask[ui];
			if ((t is null) || t.IsDead()) {
				// Missed removal. A standing frame would have been bound by
				// ComTaskRemoved; with no id here, nothing stands.
				ComDriftLog(ui, "task-gone");
				++gComDriftTask;
				ComDrop(ui);
				continue;
			}
			CCircuitUnit@ tgt = t.target;
			if ((tgt !is null) && (tgt.circuitDef !is null))
				ComBindFrame(ui, tgt.id, tgt.GetPos(ai.frame));
			continue;
		}
		CCircuitUnit@ u = ai.GetTeamUnit(gComId[ui]);
		if ((u is null) || (u.circuitDef is null)) {
			ComDriftLog(ui, "unit-gone");
			++gComDriftUnit;
			ComDrop(ui);
		}
	}
	// Engine cross-check, log-only: Def().count legitimately includes gifts
	// and captures the ledger never saw, so a mismatch is a reading, not a
	// correction.
	{
		array<int> defs;
		array<int> counts;
		for (uint i = 0; i < gComDef.length(); ++i) {
			if ((gComState[i] & (CS_FRAMED | CS_FINISHED)) == 0)
				continue;
			int at = -1;
			for (uint j = 0; j < defs.length(); ++j) {
				if (defs[j] == gComDef[i]) {
					at = int(j);
					break;
				}
			}
			if (at < 0) {
				defs.insertLast(gComDef[i]);
				counts.insertLast(0);
				at = int(defs.length()) - 1;
			}
			++counts[at];
		}
		for (uint j = 0; j < defs.length(); ++j) {
			CCircuitDef@ cd = Catalog::Def(defs[j]);
			if (cd is null)
				continue;
			// A ledger short of the engine WITH an order outstanding is the
			// normal promotion-latency window (frame placed, sweep not yet
			// run), not drift.
			if (counts[j] < cd.count) {
				bool ordered = false;
				for (uint k = 0; k < gComDef.length(); ++k) {
					if ((gComDef[k] == defs[j])
						&& (gComState[k] == CS_ORDERED))
					{
						ordered = true;
						break;
					}
				}
				if (ordered)
					continue;
			}
			if (cd.count != counts[j]) {
				++gComDriftEngine;
				if (ai.frame >= gComSummaryNext) {
					AiLog("apex: ledger enginediff " + cd.GetName()
						+ " ledger=" + counts[j] + " engine=" + cd.count);
				}
			}
		}
	}
	if (ai.frame >= gComSummaryNext) {
		gComSummaryNext = ai.frame + 60 * SECOND;
		int ord = 0, frm = 0, fin = 0;
		for (uint i = 0; i < gComState.length(); ++i) {
			if (gComState[i] == CS_ORDERED) ++ord;
			else if (gComState[i] == CS_FRAMED) ++frm;
			else ++fin;
		}
		int miss = 0;
		for (uint s = 0; s < gShadowMiss.length(); ++s)
			miss += gShadowMiss[s];
		AiLog("apex: ledger t=" + ai.teamId + " rows=" + gComDef.length()
			+ " ord=" + ord + " frm=" + frm + " fin=" + fin
			+ " drift=" + (gComDriftUnit + gComDriftTask)
			+ " enginediff=" + gComDriftEngine + " shadow=" + miss);
	}
}


}  // namespace Market
