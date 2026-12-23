namespace Market {
//------------------------------------------------------------------------------
// The arbiter's builder side. Called only from Brain::Decide.
//------------------------------------------------------------------------------
// PERF NESTING. Perf::Add is a flat accumulator, so the ONLY summable children
// of hk.maketask.builder are:
//   bld.flee + bld.rezzer + want.* + dec.* + exec.want + residual
// The rest are views or grandchildren: xk.<kind> is exec.want's own interval
// under a second name, xw.* is inside ExecuteWant, memo.* is a zero-duration
// Note. want.* is charged from BOTH ElecPump calls (maketask's prologue and
// Decide's); dec.* and exec.want are Decide's alone.
//------------------------------------------------------------------------------

int gNextIdleLog = 0;
int gNextZeroWantLog = 0;
int gNextAuctionDiag = 0;
int gNextAaPanicLog = 0;
int gNextDefPanicLog = 0;
int gNextHoistLog = 0;
array<int> gLastDecideAt(32001, -30000);   // per-unit-id, Spring ids cap at 32k
// THE JOB A HAND IS ON IS A CANDIDATE, NOT A BLANK. C++ hides the unit's
// assignment before every re-election, so the hold in maketask.as never
// sees it and a walking constructor rolled the draw afresh every 3 s --
// a 60 s walk survived only if twenty rolls all landed on the same
// category (his watch: "constructors go on long journeys, get to the
// other side and turn around"). The incumbent's walk is partly paid, so
// its value only rises en route: a drawn challenger must beat it; the
// hoists (estall, cover, role) still override.
array<IUnitTask@> gIncTask(32001);
array<float> gIncVal(32001, 0.f);
array<float> gIncWalk0(32001, 0.f);   // the walk the job started with (TUNE_HOIST_WAITS prices what is already paid)
// The job is a gun an emergency ordered (cover, aa, defpanic). The market prices it far under the draw (a mex
// guard at v=10 against a mex at 220), so the next ordinary election took the hand off it: 11-07, 22% of mex-guard
// pushes were drawn off after a median 18-22 s, half of those never got a gun. Only another emergency moves it.
array<bool> gIncGun(32001, false);
int gGunHeldN = 0;

// cpgate-stat: elections by a hand standing within tower reach of an unguarded mex, by how far the cover push
// got: 0 another push, 1 no plant framed, 2 no defence want, 3 want not at a mex in reach, 4 interior site,
// 5 floor, 6 covered, 7 ledger has a gun, 8 bill over the bar, 9 pushed.
array<int> gCpN(10, 0);
int gCpChances = 0;
int gCpLogAt = 0;
int gCpBillN = 0;
int gCpLightN = 0;   // pushes that took the light tower in place of a heavy gun over the bar
bool CpChance(CCircuitUnit@ unit)
{
	const float near = Brain::LightTowerRange();
	const AIFloat3 at = NearestMex(unit.GetPos(ai.frame), near);
	return OnMap(at) && MexUnguardedInReach(at, near);
}
// Stage 2 split: no ground-defence want proposed / proposed at value 0 with a displacement charge (the
// do-nothing rule) / at value 0 otherwise / valued but dropped before ranking.
array<int> gCpNw(4, 0);
void CpNoWant(const array<Want@>@ wants)
{
	int k = 0;
	for (uint i = 0; i < wants.length(); ++i) {
		const Want@ c = wants[i];
		if ((c is null) || (c.kind != WK_PROTECT) || (c.spotId != PROT_DEF))
			continue;
		k = (c.value > 0.f) ? 3 : ((c.pcDisp > 0.f) ? 1 : 2);
		break;
	}
	++gCpNw[k];
}

int CpAt(int stage, int s)
{
	if ((stage >= 2) && (s > stage))
		return s;
	return stage;
}
void CpNote(int stage)
{
	if ((stage >= 0) && (stage < int(gCpN.length()))) {
		++gCpChances;
		++gCpN[stage];
	}
	if (ai.frame < gCpLogAt)
		return;
	gCpLogAt = ai.frame + 60 * SECOND;
	string s = "apex: cpgate-stat t=" + ai.teamId + " chances=" + gCpChances + " light=" + gCpLightN
		+ " nowant=" + gCpNw[0] + "/" + gCpNw[1] + "/" + gCpNw[2] + "/" + gCpNw[3] + " |";
	for (uint i = 0; i < gCpN.length(); ++i)
		s += " " + gCpN[i];
	AiLog(s);
}

// A dead unit's id comes back on a new unit: its rows start clean, and the dead job is let go.
void DecideIdGone(int id)
{
	if ((id < 0) || (id >= int(gIncTask.length())))
		return;
	@gIncTask[id] = null;
	gIncVal[id] = 0.f;
	gIncWalk0[id] = 0.f;
	gIncGun[id] = false;
	gLastDecideAt[id] = -30000;
	gGiftWalkTill[id] = -1;
	gYoungN[id] = 0;
	gWkExpoAt[id] = -30000;
	DrsForget(id);   // apex-patch (local) 201
}
// The walk each incumbent job started with, for the sunk-walk hold below.

// HOW MUCH OF THE WALK IS ALREADY SPENT. His ruling of 2026-09-02 is that a
// builder should not walk INTO danger. The hold below was applying it to a
// different question -- whether a hand already most of the way there abandons
// the trip because one scout stands near the destination -- and that is what
// this answers. A bar on the fraction of the original walk already paid, not
// an exemption from the ruling.
int gKeepJob = 0;
int gHoistWaitN = 0;   // hoists that waited for a hand walking to a live job (TUNE_HOIST_WAITS)
int gSameTypeKeep = 0;   // confirmations whose same-type answer was dropped for the job in hand
int gSameJobKeep = 0;    // re-elections whose winner was the building in hand, kept instead of re-ordered
int gHwOn = -1;
bool HoistWaitsOn()
{
	if (gHwOn < 0)
		gHwOn = (ai.GetTunable("apex_hoist_waits", TUNE_HOIST_WAITS) > 0.f) ? 1 : 0;
	return gHwOn > 0;
}
int gKeepMin = 0;      // keeps this minute
int gOffCrewMin = 0;   // incumbents forgotten because the hand was taken off them
int gNextKeepLog = 0;
// Which builder may drop its work for the first AA tower, and when it claimed
// that. One at a time: the tower is 80 metal, abandoning every frame in the
// base is not.
int gAaClaim   = -1;
int gAaClaimAt = -30000;
// Same one-at-a-time claim for the ground-defence panic.
int gDefClaim   = -1;
int gDefClaimAt = -30000;

// Why a builder ends an election holding nothing: per-kind count of wants
// that ranked but could not be turned into a task.
array<int> gExecFail(32, 0);
int gExecNone = 0;
int gComFwdLogAt = -999999;   // see the commander forward skip in the exec loop
float gExecRunnerV = -1.f;    // the runner-up's value while the exec loop runs ExecuteWant; -1 none known
float gExecWantV = -1.f;      // the executing want's own value then
int gNextExecLog = 0;
int gNextComRefuseLog = 0;

// The decide and exec lines are one ~20-term concatenation per election and per
// execution, built whether or not anyone reads the infolog. On by default --
// review.py, trace.py, rebuild_lag.py and audit.py all parse them.
int gDecideLogOn = -1;
bool DecideLogOn()
{
	if (gDecideLogOn < 0)
		gDecideLogOn = (ai.GetTunable("apex_decide_log", TUNE_DECIDE_LOG) > 0.f) ? 1 : 0;
	return gDecideLogOn > 0;
}

//------------------------------------------------------------------------------
// THE ELECTION MEMO. A proposer's answer is the WORLD (site auctions, target
// scans, ladder rankings -- slow) plus the ASKER (walk time, eligibility --
// fast, and shared by every builder of one def). The stack re-derived the
// world for every asking builder: measured on a 37-min 1v1 at ~1700 m/s with
// 655 builders, 407 full stacks a minute at ~9.5ms each -- the largest single
// AI cost and the 30-146ms sim hitches. So the six proven-expensive proposers
// share their answer per ASKING DEF for MEMO_TTL, and an EXECUTED want evicts
// its kind at once: the execution changes the very counts that priced it, and
// serving the stale copy to the next builder is the stampede bug in one line.
// Only proposers whose site is world-anchored may sit here -- mex, geo and
// mexup pick spots relative to the asker and stay live. The handed-out want
// is always a COPY: Decide mutates gain/value in place (retire discount,
// exposure charge), and a shared object would compound those per election.
//------------------------------------------------------------------------------
// THE CEILING, NOT THE VALIDITY TEST. Validity is MemoKey below -- the stamps of
// the data the answer was computed from. This only bounds the half no stamp can
// reach: every cached value runs through ValueOf, whose income, pull, bank, wage
// and build-power terms move EVERY frame (price.as:388-533), so a copy is always
// mispriced by however old it is. Default 45 is what the clock alone used to be,
// which makes this the throughput knob and its default behaviour-preserving.
int gMemoTtl = -1;
int MemoTtl()
{
	if (gMemoTtl < 0)
		gMemoTtl = int(ai.GetTunable("apex_memo_ttl", TUNE_MEMO_TTL));
	return (gMemoTtl > 1) ? gMemoTtl : 1;
}
// One more mex matters less the more income already stands, so the spot
// answer is re-asked once per that many mexes' worth of time (apexearth
// 2026-09-20); an executed claim still evicts it at once.
int MemoTtlMex()
{
	const float spot = SpotM() * IncomeMult();
	const float inc = Eco::MInc();
	const float n = (spot > 0.f) ? (inc / spot) : 1.f;
	// On the old 45-frame base, not MemoTtl, and never past 20 s.
	const int t = 45 * int((n > 1.f) ? n : 1.f);
	return (t < 20 * SECOND) ? t : (20 * SECOND);
}
// A copy this old ALWAYS recomputes, on its own bounded budget. The stack
// calls the memo slots in one fixed order, so energy+tech drained the whole
// 2-per-frame budget on every election and protect served its frame-25
// empty answer for MINUTES (measured 2026-08-30 via prot-enter: first real
// protect run at 4.4-16 min depending on the game; the commander's never
// ran at all -- which is why the first mexes stood naked for the tick).
const int   MEMO_STARVED = 450;   // 15s
const uint  MEMO_N = 13;
const array<string> MEMO_CORE_NAMES = {"mc.energy", "mc.tech", "mc.nano", "mc.sense", "mc.reclobs", "mc.protect", "mc.mexup", "mc.plant", "mc.mex", "mc.airdef", "mc.geo", "mc.teeth", "mc.super"};
// The mex slot keeps gMexOpen with its answer: a served copy must leave the
// other proposers reading what the computation read.
array<bool> gMemoMexOpen;
array<array<int>@> gMemoAt;     // per slot: per-askerDef frame stamp
array<array<Want@>@> gMemoW;    // per slot: the pristine cached answer
// A starved copy that was ALREADY deferred once recomputes next time whatever
// the budget says. The stack calls the slots in one fixed order, so the two
// starved recomputes a frame always went to the same two slots, and a def
// that decides rarely -- the commander, every minute or two -- never got past
// them: his protect copy stayed the frame-25 empty answer until another
// builder's execution evicted it.
array<array<bool>@> gMemoDeferred;
// An eviction invalidates one KIND, so the memo carries the reverse index: per
// kind, the cells holding an answer of that kind. Walking MEMO_N x every def
// instead was ~3.1M iterations a game.
array<array<int>@> gMemoKindCells;   // kind -> packed slot*stride + askerDef
array<array<int>@> gMemoKindPos;     // per cell: its index in that kind's list
int gMemoStride = 0;
// The stamps of what each slot reads, so an entry dies when its inputs move
// rather than when a timer runs out. NOT COVERED, and named because it cannot
// be fixed from here: six of the seven slots read the commitment ledger or
// Requests::gLive and NOTHING stamps either, so an order by another builder
// moves an input this key cannot see. MemoEvictKind covers the executed kind
// only. See docs/tunables.md, apex_memo_ttl.
array<array<int>@> gMemoKey;   // per slot: per-askerDef validity key
array<array<int>@> gMemoKeyNF; // the same key without the stall/full flags, for the miss census
array<array<int>@> gMemoSetOf; // gOwnSetStamp when the row was filled: an own miss with it unchanged moved cell

// FOUR OF THE SEVEN PICK THEIR SITE FROM THE ASKER'S OWN POSITION -- protect and
// sense take the nearest gap or slot, obsolete-reclaim the nearest victim, mexup
// the nearest spot -- so one answer per def was one builder's site handed to
// every other builder of its kind, which is the rule in this header ("only
// proposers whose site is world-anchored may sit here") broken in four places.
// The asker's cell joins their key: builders standing together still share, and
// a builder across the base gets its own answer. The cell is the light tower's
// reach, this tree's unit for "the same piece of ground".
float gMemoCell = 0.f;
int MemoKey(int slot, CCircuitUnit@ unit, bool flags = true)
{
	// The stall state is an input: a tower priced on a full bank was served
	// 16 s later with the bank at 10, its 680 E bill still forgiven.
	// gOwnSetStamp STAYS: left to MemoTtl, stale answers were refused at
	// execution and all-refused elections doubled (his-settings 8v8, 10-01).
	int k = gOwnSetStamp * 4 + ((flags && HardEStall()) ? 1 : 0)
			+ ((flags && aiEconomyMgr.isEnergyFull) ? 2 : 0);
	// Not in the key: the protect field and the front (each re-stamps on a
	// clock whether or not it moved); MemoTtl bounds their staleness. A FREED
	// spot is: without it a dead extractor's spot waited out the answer's whole
	// life and extraction fell a third behind. A claim is not -- the claimed
	// spot evicts the answers naming it (MemoEvictKind).
	if (slot == 8)
		k = k * 31 + gLFreeStamp;
	if (slot == 12)   // apex-patch (local) 140: the gantry-first hold changes what ProposeSuper offers
		k = k * 8 + (GantFirstHold() ? 1 : 0) + (OwnGantWanted() ? 2 : 0) + (AdvPlantHold() ? 4 : 0);   // 177: so does our own due gantry
	if (slot == 12)   // 178: and the role to build a super cannon
		k = k * 2 + (RgnMine() ? 1 : 0);
	if ((slot == 12) && PlainDueOn())   // apex-patch (local) 266: and the due kind and an orphan frame to take up
		k = k * 8 + gRgnKind * 2 + ((gRgnOrphDef > 0) ? 1 : 0);
	if ((slot == 12) && TgpOn())   // apex-patch (local) 205: and the turret groups that still need a launcher (their served signature)
		k = k * 16 + (gTgpSerial % 16);
	if (MemoPosSlot(slot)) {
		if (gMemoCell <= 1.f)
			gMemoCell = Brain::LightTowerRange();
		const AIFloat3 p = unit.GetPos(ai.frame);
		const float mcK = MemoCellK();
		k = k * 31 + int(p.x / mcK) * 4093 + int(p.z / mcK);
	}
	return k;
}

// SEVERAL ANSWERS PER DEF. One row per def made builders of one kind standing
// in different cells evict each other on every election (27% hits in his-
// settings 8v8); the asker's cell now picks one of MEMO_WAYS rows.
const int MEMO_WAYS = 4;
int MemoWay(int slot, CCircuitUnit@ unit)
{
	if (!MemoPosSlot(slot))
		return 0;
	const AIFloat3 p = unit.GetPos(ai.frame);
	if (gMemoCell <= 1.f)
		gMemoCell = Brain::LightTowerRange();
	const float mcK = MemoCellK();
	const int h = int(p.x / mcK) * 7 + int(p.z / mcK) * 3;
	return ((h % MEMO_WAYS) + MEMO_WAYS) % MEMO_WAYS;
}

// TUNE_MEMO_REPRICE: a position-keyed answer is shared over a region four cells wide and its walk is
// re-priced for the asker on the slope ValueOf charged (walkSlope). Keyed to the exact cell, a hand that
// had walked one cell on missed (memo.m.own 25,336 of 41,366 misses, his scav 8v8).
int gMrOn = -1;
bool MemoReprOn()
{
	if (gMrOn < 0)
		gMrOn = (ai.GetTunable("apex_memo_reprice", TUNE_MEMO_REPRICE) > 0.f) ? 1 : 0;
	return gMrOn > 0;
}
float MemoCellK()
{
	if (gMemoCell <= 1.f)
		gMemoCell = Brain::LightTowerRange();
	return MemoReprOn() ? (gMemoCell * 4.f) : gMemoCell;
}
bool MemoPosSlot(int slot)
{
	// The super slot (12) is world-anchored under TUNE_SITE_CACHE: its sites hang off the base, and keyed by the
	// asker's cell it hit 33% (his 8v8). Its walk is still re-priced per asker (MemoServe).
	if ((slot == 12) && SiteCacheOn())
		return false;
	return (slot == 3) || (slot == 4) || (slot == 5) || (slot == 6) || (slot == 8) || (slot >= 9);
}
Want@ MemoServe(int slot, int r, CCircuitUnit@ unit)
{
	Want@ c = WantCopy(gMemoW[slot][r]);
	if ((c is null) || !MemoReprOn() || !(MemoPosSlot(slot) || (((slot == 12) || (slot == 7) || (slot == 1)) && SiteCacheOn())) || !OnMap(c.pos) || (c.walkSlope <= 0.f))
		return c;
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	const float walk = (speed > 1.f) ? (unit.GetPos(ai.frame).distance2D(c.pos) / speed) : 60.f;
	const float before = c.mCost + c.tCost;
	float t = c.tCost + (walk - c.walkSec) * c.walkSlope;
	if (t < 0.f)
		t = 0.f;
	c.pcWalk += t - c.tCost;
	c.tCost = t;
	c.walkSec = walk;
	const float after = c.mCost + t;
	if ((before > 0.f) && (after > 0.f))
		c.value *= before / after;
	return c;
}

Want@ WantCopy(Want@ s)
{
	if (s is null)
		return null;
	Want c;
	c.kind = s.kind;
	@c.def = s.def;
	c.pos = s.pos;
	c.spotId = s.spotId;
	@c.target = s.target;
	c.retire = s.retire;
	c.posted = s.posted;
	c.refill = s.refill;
	c.gain = s.gain;
	c.mCost = s.mCost;
	c.tCost = s.tCost;
	c.value = s.value;
	c.buildSec = s.buildSec;
	c.walkSec = s.walkSec;
	c.walkSlope = s.walkSlope;
	c.wfDelta = s.wfDelta;
	c.src = s.src;
	c.funded = s.funded;
	c.pcWalk = s.pcWalk; c.pcBuild = s.pcBuild; c.pcDisp = s.pcDisp; c.pcLock = s.pcLock;
	c.pcFlow = s.pcFlow; c.pcRisk = s.pcRisk; c.pcLate = s.pcLate; c.pcOpp = s.pcOpp; c.persMul = s.persMul; c.pcLand = s.pcLand; c.accelM = s.accelM;
	return c;
}

Want@ MemoSlotCall(int slot, CCircuitUnit@ unit)
{
	if (slot == 0) return ProposeEnergy(unit);
	if (slot == 1) return ProposeTech(unit);
	if (slot == 2) return ProposeNano(unit);
	if (slot == 3) return ProposeSense(unit);
	if (slot == 4) return ProposeReclaimObsolete(unit);
	if (slot == 6) return ProposeMexUp(unit);
	if (slot == 7) return ProposePlant(unit);
	if (slot == 8) return ProposeMex(unit);
	if (slot == 9) return ProposeAirDef(unit);
	if (slot == 10) return ProposeGeo(unit);
	if (slot == 12) return ProposeSuper(unit);
	return ProposeProtect(unit);
}

// The reverse index is maintained on the one line that writes a cached answer:
// unlink the cell from the kind it used to hold, then link it to the new one.
// Swap-remove, so both halves are O(1).
void MemoUnlink(int slot, int ud)
{
	Want@ old = gMemoW[slot][ud];
	if (old is null)
		return;
	const int k = old.kind;
	if ((k < 0) || (uint(k) >= gMemoKindCells.length()) || (gMemoKindCells[k] is null))
		return;
	array<int>@ cells = gMemoKindCells[k];
	const int at = gMemoKindPos[slot][ud];
	if ((at < 0) || (uint(at) >= cells.length()))
		return;
	const int last = int(cells.length()) - 1;
	if (at != last) {
		const int moved = cells[last];
		cells[at] = moved;
		gMemoKindPos[moved / gMemoStride][moved % gMemoStride] = at;
	}
	cells.removeLast();
	gMemoKindPos[slot][ud] = -1;
}

void MemoLink(int slot, int ud, Want@ w)
{
	gMemoKindPos[slot][ud] = -1;
	if (w is null)
		return;
	const int k = w.kind;
	if (k < 0)
		return;
	if (gMemoKindCells.length() <= uint(k))
		gMemoKindCells.resize(uint(k) + 1);
	if (gMemoKindCells[k] is null) {
		array<int> a;
		@gMemoKindCells[k] = a;
	}
	gMemoKindPos[slot][ud] = int(gMemoKindCells[k].length());
	gMemoKindCells[k].insertLast(slot * gMemoStride + ud);
}

// ONE MORE SERVING OF A STALE ANSWER BEATS TWO HEAVY REFRESHES IN ONE FRAME
// (his rule: "we don't want to ever do too much in any one frame... we
// should be distributing operations across multiple frames"). At most two
// memo cores recompute per sim frame; a stale slot past the cap serves its
// cached copy one election longer -- DefSiteFill's fills-per-frame shape,
// lifted to the memo. A slot with nothing cached always computes (it cannot
// serve what it never had), and an EVICTED slot recomputes too: its stamp
// is reset to the never-filled marker, because the eviction means the
// cached answer was consumed and re-serving it is the stampede bug.
int gMemoFreshFrame = -1;
int gMemoFreshN = 0;
// A recompute every MEMO_FRESH_GAP frames PER PROPOSER at most; past it a cell
// serves its stale copy (or nothing, if evicted). Cells never filled always
// compute. Per proposer, not one budget for all: one shared gap went to the
// busiest proposers and the nano want, starved of refreshes, all but vanished.
const int MEMO_FRESH_GAP = 8;
array<int> gMemoFreshNext(MEMO_N, 0);
bool MemoBusy(int slot)
{
	return ai.frame < gMemoFreshNext[uint(slot)];
}
int gMemoStarvN = 0;

Want@ MemoPropose(int slot, CCircuitUnit@ unit)
{
	// apex-patch (local) 218: an outpost hand's plant, tech and air-plant answers count its own base's plants (ProposePlant, ProposeTech), so
	// they are neither read from nor written to the memo, which is keyed for the whole bot
	if (((slot == 7) || (slot == 1) || (slot == 12)) && (OgrAskSlot(unit) >= 0))
		return MemoSlotCall(slot, unit);
	// apex-patch (local) 235 review: an outpost hand's nano answer is scoped to its own base's plants (FactoryNanoShort), so it is neither read from nor written to the memo; home hands keep sharing home-scoped answers
	if ((slot == 2) && NanoBareOn() && (OgrAskSlot(unit) >= 0))
		return MemoSlotCall(slot, unit);
	if (gMemoAt.length() == 0) {
		gMemoAt.resize(MEMO_N);
		gMemoW.resize(MEMO_N);
		gMemoDeferred.resize(MEMO_N);
		gMemoKindPos.resize(MEMO_N);
		gMemoKey.resize(MEMO_N);
		gMemoKeyNF.resize(MEMO_N);
		gMemoSetOf.resize(MEMO_N);
		const uint rows = uint((Catalog::gDefCount + 1) * MEMO_WAYS);
		gMemoStride = int(rows);
		gMemoMexOpen.resize(rows);
		for (uint s = 0; s < MEMO_N; ++s) {
			array<int> a(rows, -30000);
			array<Want@> ws(rows);
			array<bool> df(rows, false);
			array<int> kp(rows, -1);
			array<int> mk(rows, 0);
			@gMemoAt[s] = a;
			@gMemoW[s] = ws;
			@gMemoDeferred[s] = df;
			@gMemoKindPos[s] = kp;
			@gMemoKey[s] = mk;
			array<int> mk2(rows, 0);
			@gMemoKeyNF[s] = mk2;
			array<int> ms(rows, -1);
			@gMemoSetOf[s] = ms;
		}
	}
	const int ud = int(unit.circuitDef.id);
	if ((ud < 1) || (ud > Catalog::gDefCount))
		return MemoSlotCall(slot, unit);
	// Valid while nothing it was computed from has moved AND inside the ceiling
	// the per-frame prices need.
	const int key = MemoKey(slot, unit);
	const int r = ud * MEMO_WAYS + MemoWay(slot, unit);
	if ((gMemoKey[slot][r] == key)
		&& (ai.frame - gMemoAt[slot][r] < ((slot == 8) ? MemoTtlMex() : MemoTtl()))) {
		Perf::Note("memo.hit");
		if (slot == 8)
			gMexOpen = gMemoMexOpen[r];
		return MemoServe(slot, r, unit);
	}
	// Why it missed: never computed / the stall-or-full flags moved / ownership or a slot's own stamp moved / aged out.
	if (gMemoAt[slot][r] <= -30000)
		Perf::Note("memo.m.empty");
	else if (gMemoKey[slot][r] != key)
		Perf::Note((gMemoKeyNF[slot][r] == MemoKey(slot, unit, false)) ? "memo.m.flag"
				: ((gMemoSetOf[slot][r] == gOwnSetStamp) ? "memo.m.cell" : "memo.m.own"));
	else
		Perf::Note("memo.m.ttl");
	if (gMemoFreshFrame != ai.frame) {
		gMemoFreshFrame = ai.frame;
		gMemoFreshN = 0;
		gMemoStarvN = 0;
	}
	// ONE FRESH CORE A FRAME, and an EVICTED cell past it offers nothing this
	// time rather than recomputing: its kind was just executed, so its old copy
	// is the stampede and a recompute is the ~1 ms the AI could not afford
	// (memo cores were a third of all AI time, his-settings 8v8). The asker
	// takes another of its wants; the next frame recomputes.
	// A want with no spot (a metal-field extractor, placed beside its own builder) has no stampede to stop: served.
	if ((gMemoAt[slot][r] <= -30000) && (gMemoW[slot][r] !is null) && MemoBusy(slot)
		&& !((slot == 8) && FieldMexOn() && (gMemoW[slot][r].spotId < 0)))
	{
		Perf::Note("memo.embargo");
		if (slot == 8)
			gMexOpen = gMemoMexOpen[r];
		return null;
	}
	if ((gMemoAt[slot][r] > -30000) && MemoBusy(slot)) {
		// Past the normal budget: only a STARVED copy may still recompute,
		// and at most two of those a frame -- see MEMO_STARVED above --
		// unless it was starved AND deferred the last time it was asked.
		const bool starved = ai.frame - gMemoAt[slot][r] > MEMO_STARVED;
		if (!starved || ((gMemoStarvN >= 2) && !gMemoDeferred[slot][r])) {
			Perf::Note("memo.defer");
			if (starved)
				gMemoDeferred[slot][r] = true;
			if (slot == 8)
				gMexOpen = gMemoMexOpen[r];
			return MemoServe(slot, r, unit);
		}
		++gMemoStarvN;
	}
	++gMemoFreshN;
	gMemoFreshNext[uint(slot)] = ai.frame + MEMO_FRESH_GAP;
	Perf::Note("memo.miss");
	const double _tMemo = Perf::T0();
	Want@ fresh = MemoSlotCall(slot, unit);
	Perf::Add(MEMO_CORE_NAMES[uint(slot)], _tMemo);
	if (slot == 8)
		gMemoMexOpen[r] = gMexOpen;
	gMemoAt[slot][r] = ai.frame;
	gMemoKey[slot][r] = key;
	gMemoKeyNF[slot][r] = MemoKey(slot, unit, false);
	gMemoSetOf[slot][r] = gOwnSetStamp;
	gMemoDeferred[slot][r] = false;
	MemoUnlink(slot, r);
	@gMemoW[slot][r] = fresh;
	MemoLink(slot, r, fresh);
	return WantCopy(fresh);
}

// THE FRAME'S ELECTION SLICE. Spend is charged AS IT HAPPENS and tested between
// proposers, which is the only way it can bound the frame it is checked on: the
// old budget was tested at the door of the whole election and charged after it
// returned, so it stopped the next builder and never this one. Everything else
// here follows from that -- the set is assembled a few steps at a time and
// Decide holds the builder at null until it is whole.
// The trade, the numbers and how to move it: docs/tunables.md, apex_elec_frame_us.
int gElecFrame = -1;
double gElecSpentUs = 0.0;
double gElecPumpUs = 0.0;   // of gElecSpentUs, what the pump's steps took
double gElecCallUs = 0.0;   // of that, what THIS call has already charged itself
double gElecBudgetUs = -1.0;
bool gElecFinishing = false;

// 19 proposers, then the finish: rank, price the exposure, hoist the panics,
// draw, execute. The finish is a step of its own because it is the other half
// of the frame cost, and a frame with nothing left to spend must be able to
// hold it over exactly the way it holds a proposer over.
const int ELEC_STEPS = 21;
// Each step's own measured cost. A step is opened only when what it is EXPECTED
// to cost still fits the slice -- checking after the fact leaves the frame
// carrying the overshoot, which is the bug this replaces.
array<double> gStepEma(uint(ELEC_STEPS), 0.0);

// His 16-AI budget: 20% of a 33.3 ms frame over sixteen AIs.
const double AI_FRAME_BUDGET_US = 417.0;

// His ruling 2026-09-26: when the host lags, elect less often. The slice falls
// from the tunable toward the whole AI's per-frame budget as the lag ladder
// climbs (Perf::LagSeverity, 0..3), and returns as the sim catches up.
double ElecFrameUs()
{
	if (gElecBudgetUs < 0.0)
		gElecBudgetUs = double(ai.GetTunable("apex_elec_frame_us",
				TUNE_ELEC_FRAME_US));
	const double sev = double(Perf::LagSeverity()) / 3.0;
	if ((sev <= 0.0) || (gElecBudgetUs <= AI_FRAME_BUDGET_US))
		return gElecBudgetUs / double(Perf::Stretch());
	return (gElecBudgetUs + (AI_FRAME_BUDGET_US - gElecBudgetUs) * ((sev < 1.0) ? sev : 1.0)) / double(Perf::Stretch());
}

// Carried across frames: a step dearer than the slice leaves a debt the next
// frames repay by electing nothing, so the average stays under the slice.
double gElecCredit = 0.0;
double gElecRollWall = -1.0;

// THE FRAME SPENDS WHAT THE QUEUE NEEDS, NOT THE WHOLE SLICE. Each pending set is due by its
// builder's next visit (gRevisitEma frames after it opened); a frame owes each set its
// remaining step cost over the frames it has left, never less than one whole set, so a burst is
// spread and an overdue set takes up to the slice. ElecFrameUs stays the ceiling and the credit.
double gElecDemandUs = 0.0;
double ElecRemainUs(Elec@ st)
{
	const int s0 = (st is null) ? 0 : st.step;
	return gRemainAt[uint((s0 < 0) ? 0 : ((s0 > ELEC_STEPS) ? ELEC_STEPS : s0))];
}
double ElecWindow()
{
	return (gRevisitEma > 1.f) ? double(gRevisitEma) : 1.0;
}
// What is left of a set from each step on, summed forward from that step; rebuilt only when a step's cost moves.
array<double> gRemainAt(uint(ELEC_STEPS) + 1, 0.0);
void StepEmaSet(uint s, double v)
{
	gStepEma[s] = v;
	for (uint a = 0; a <= s; ++a) {
		double r = 0.0;
		for (uint t = a; t < uint(ELEC_STEPS); ++t)
			r += gStepEma[t];
		gRemainAt[a] = r;
	}
}
void ElecDemandRefresh()
{
	const double w = ElecWindow();
	gElecDemandUs = 0.0;
	for (uint q = 0; q < gElecQ.length(); ++q) {
		const int uid = gElecQ[q];
		Elec@ st = ((uid >= 0) && (uid < int(gElecOf.length()))) ? gElecOf[uid] : null;
		if (st is null)
			continue;
		double left = w - double(ai.frame - st.startFrame);
		if (left < 1.0)
			left = 1.0;
		gElecDemandUs += gRemainAt[uint((st.step < ELEC_STEPS) ? st.step : ELEC_STEPS)] / left;
	}
}
double ElecSliceUs()
{
	// At least one whole set: a hand alone still decides inside its own visit.
	const double one = ElecRemainUs(null);
	const double need = (gElecDemandUs > one) ? gElecDemandUs : one;
	const double cap = ElecFrameUs();
	return (need < cap) ? need : cap;
}

// apex-patch (local) 180: BUILDERS KEEP WORKING. While the average budget binds (the host is short of time) the queue of
// waiting builders raises it: 1 + waiting / 8, at most apex_elec_avg_mul. Not while catching up behind the server, nor
// while the game runs under apex_lag_speed x the bar (the real slowdown patch 169 keeps). 1 = as before.
double gBkwMul = 1.0;
double ElecAvgMul()
{
	const float bkwCap = ai.GetTunable("apex_elec_avg_mul", TUNE_ELEC_AVG_MUL);
	if ((bkwCap <= 1.f) || (gElecQ.length() == 0) || Perf::CatchingUp())
		return 1.0;
	if (Perf::SimSpeed() < ((Perf::SetSpeed() > 0.f) ? 1.f : 0.f) * ai.GetTunable("apex_lag_speed", TUNE_LAG_SPEED))
		return 1.0;
	double bkwM = 1.0 + double(gElecQ.length()) / 8.0;
	if (bkwM > double(bkwCap))
		bkwM = double(bkwCap);
	gBkwMul = bkwM;
	return bkwM;
}

void ElecFrameRoll()
{
	if (gElecFrame != ai.frame) {
		const double slice = ElecFrameUs();
		double frames = double((gElecFrame < 0) ? 1 : (ai.frame - gElecFrame));
		// Catching up, the slice is owed per wall-clock frame at the game's speed, not per frame replayed:
		// the same CPU a real second however many frames the host is running through (Perf::CatchingUp).
		const double now = ai.ClockUs();
		if ((gElecRollWall > 0.0) && Perf::CatchingUp()) {
			const double wallFrames = (now - gElecRollWall) * 30.0 * double(Perf::SetSpeed()) / 1.0e6;
			if (wallFrames < frames)
				frames = wallFrames;
		}
		gElecRollWall = now;
		// THE AVERAGE IS BUDGETED, THE BURST IS NOT (TUNE_ELEC_AVG_US): credit accrues at the average a frame may
		// spend, and saved credit still pays a burst up to the slice. Accrued at the slice itself, the average
		// could reach 8 ms an AI a frame, and the lag ladder cut it only once the game had already fallen below
		// realtime for every player (his +100 scav 8v8: 1.6-1.8 ms an AI a frame, elections about half).
		double rate = slice;
		const double avgUs = double(ai.GetTunable("apex_elec_avg_us", TUNE_ELEC_AVG_US));
		const bool adapt = ai.GetTunable("apex_elec_avg_adapt", TUNE_ELEC_AVG_ADAPT) > 0.f;
		if ((avgUs > 0.0) && (avgUs < rate) && (!adapt || Perf::HostShort())) {
			rate = avgUs * ElecAvgMul();   // apex-patch (local) 180: the queue of waiting builders raises the average
			if (rate > slice)
				rate = slice;
		}
		gElecCredit += rate * frames;
		if (gElecCredit > slice)
			gElecCredit = slice;
		gElecFrame = ai.frame;
		gElecSpentUs = 0.0;
		gElecPumpUs = 0.0;
		ElecDemandRefresh();
	}
}

void ElecSpend(double us)
{
	ElecFrameRoll();
	if (us > 0.0) {
		gElecSpentUs += us;
		gElecCredit -= us;
	}
}

// What the caller (maketask.as) owes on top of what the election charged itself:
// the prologue, the safety rungs and the finish stage. Every return path still
// counts without instrumenting each one, and nothing is counted twice.
void ElecSpendRest(double totalUs)
{
	double rest = totalUs - gElecCallUs;
	if (rest < 0.0)
		rest = 0.0;
	if (gElecFinishing) {
		// The finish is not timed on its own -- it has a dozen return paths --
		// so its estimate is this call's whole remainder. That over-counts the
		// prologue into it, which errs toward holding the finish over.
		gElecFinishing = false;
		const uint fs = uint(ELEC_STEPS) - 1;
		StepEmaSet(fs, (gStepEma[fs] <= 0.0) ? rest
				: (gStepEma[fs] * 0.8 + rest * 0.2));
	}
	gElecCallUs = 0.0;
	ElecSpend(rest);
}

bool ElecAfford(int step)
{
	ElecFrameRoll();
	if (gElecCredit <= 0.0)
		return false;
	if (gElecSpentUs <= 0.0)
		return true;   // a step dearer than the whole slice must still run once
	// The finish is budgeted against finishes only: the pump spends the slice
	// on other sets' steps at the door of every hook call, and a whole set's
	// own visit would otherwise find nothing left, every visit.
	const double spent = (step == ELEC_STEPS - 1) ? (gElecSpentUs - gElecPumpUs) : gElecSpentUs;
	return spent + gStepEma[uint(step)] <= ElecSliceUs();
}

void ElecCharge(int step, double us)
{
	if (us < 0.0)
		us = 0.0;
	StepEmaSet(uint(step), (gStepEma[uint(step)] <= 0.0) ? us
			: (gStepEma[uint(step)] * 0.8 + us * 0.2));
	gElecCallUs += us;
	ElecSpend(us);
}

// One partly-assembled want set. Keyed by unit id and validated by def: a slot
// whose owner died and whose id the engine handed to a different unit reads as
// a different def and is thrown away rather than finished for the wrong builder.
final class Elec {
	int defId = -1;
	int askedAt = -30000;   // last ask; nobody asks for a dead builder's slot
	int startFrame = 0;     // when this set opened -- its age, and the draw's clock
	int step = 0;           // the next step to run
	array<Want@> wants;
	// THE STACK IS NOT ORDER-FREE ACROSS BUILDERS. ProposeMex writes two
	// namespace values that the plant and the three reclaim proposers read back
	// in the same election -- whether any mex spot is open TO THIS ASKER
	// (want_mex.as:450 -> want_plant.as:832, want_reclaim.as:166) and what the
	// best spot yields (want_mex.as:554 -> SpotM() -> want_plant.as:761). Within
	// one builder the slice keeps the order; BETWEEN builders it could drop
	// another asker's probe in between, so the set carries its own copy.
	bool sMexOpen = false;
	float sSpotM = -1.f;
}
array<Elec@> gElecOf(32001);   // per-unit-id, Spring ids cap at 32k
// A builder that STOPS ASKING has taken a task elsewhere or died, and its
// half-built set answers a world that has moved on. The engine gives an idle
// builder one AiMakeTask per pass of its idle set, and a pass is at most
// TEAM_SLOWUPDATE_RATE (15) runs of CBuilderManager::UpdateIdle, which runs
// every 8 frames -- so silence for twice that is abandonment, not a pause.
// Only silence resets a set: being held back by the budget must not, or a
// saturated frame would restart the very elections it is starving.
const int ELEC_LAPSE = 2 * 15 * 8;   // frames
// Silence is a multiple of the revisit period as MEASURED: with 300 idle
// builders the pass outran the fixed 8 s, and every sliced set expired
// before its own builder came back to collect it.
float gRevisitEma = 0.f;   // frames between one builder's visits
int ElecLapse()
{
	const int byVisit = int(4.f * gRevisitEma);
	return (byVisit > ELEC_LAPSE) ? byVisit : ELEC_LAPSE;
}

// THE PENDING SETS, OLDEST FIRST. FIFO is the whole aging rule: the slice goes
// to the election that has waited longest, and one that wins finishes and
// leaves, so nothing is jumped and nothing starves. Only unit IDS live here --
// CCircuitUnit is NOCOUNT and must never be stored (commit.as) -- and
// ai.GetTeamUnit is this tree's aliveness test for them.
array<int> gElecQ;
int gElecWorstWait = 0;
int gElecPartial = 0;
int gElecDone = 0;
int gElecDropped = 0;
int gElecDropLapse = 0;   // silent past ELEC_LAPSE
int gElecDropTask = 0;    // put on a build since it opened
int gElecHeld = 0;        // whole, and the slice could not afford the finish
int gDecBounce = 0;       // the 2-s re-election gate
int gNextElecLog = 0;
// EXTRACTORS THE ENEMY KILLED, decaying over apex_eco_raid_tau. An upgrade's
// removal and a reclaim carry no attacker and never arrive here.
float gMexLost = 0.f;
int gMexLostAt = 0;
void MexLossDecay()
{
	const float tau = ai.GetTunable("apex_eco_raid_tau", TUNE_ECO_RAID_TAU);
	const float dt = float(ai.frame - gMexLostAt) / float(SECOND);
	gMexLostAt = ai.frame;
	if ((tau > 1.f) && (dt > 0.f))
		gMexLost *= pow(2.718282f, -dt / tau);
}
array<int> gMexKillF;   // frames of the same kills, pruned past MEX_KILL_WIN
const int MEX_KILL_WIN = 180 * SECOND;
void NoteMexKilled()
{
	MexLossDecay();
	gMexLost += 1.f;
	gMexKillF.insertLast(ai.frame);
}
int MexKilledRecent()
{
	uint k = 0;
	while ((k < gMexKillF.length()) && (ai.frame - gMexKillF[k] > MEX_KILL_WIN))
		++k;
	if (k > 0)
		gMexKillF.removeRange(0, k);
	return int(gMexKillF.length());
}
// Recent losses over what stands plus what was recently lost.
float MexLossShare()
{
	MexLossDecay();
	if (gMexLost < 0.05f)
		return 0.f;
	return gMexLost / (float(OwnMexCount()) + gMexLost);
}
int gComEscort = 0;      // commander sent to the lab while escorts are owed
int gDefYieldMex = 0;     // forced-gun elections that went to the vote: a mex was on the list
int gComStayKind = -1;    // the job a self-gun was put up to guard
AIFloat3 gComStayPos;
int gComStayUntil = 0;
int gComEscMetalSkip = 0; // ...and not sent, because the feed could not cover his lathe there
int gComEscStallSkip = 0; // ...or because energy would stall with him there
int gComMetalAsk = 0;     // commander elections while out of metal
int gComMetal = 0;        // ...that took a claim or reclaim off his list
int gComLabNextAt = 0;   // the opening assist alternates: a minute at the lab, a minute of his own work

// The commander leaving a factory assist for other work and coming back to it
// (apexearth 2026-10-08: "walk to some spot of his base momentarily, then walk
// back to the factory ... a half dozen times").
int gComFlips = 0;
int gComLabState = 0;     // 1 on a factory guard, -1 left one, 0 neither yet
int gComLeftAt = 0;
string gComLeftFor = "";
int gComAwayJobs = 0;
void ComFlipNote(CCircuitUnit@ unit, Want@ w, IUnitTask@ t, const string& in why)
{
	if ((w is null) || (t is null) || !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return;
	bool atLab = false;
	if ((w.kind == WK_ASSIST) && (t.GetType() == Task::Type::BUILDER)
		&& (int(t.GetBuildType()) == int(Task::BuildType::GUARD)))
	{
		for (uint fi = 0; (fi < Brain::gFQFac.length()) && !atLab; ++fi)
			atLab = (Brain::gFQFac[fi] !is null) && (int(Brain::gFQFac[fi].id) == w.spotId);
	}
	if (atLab) {
		if (gComLabState < 0) {
			++gComFlips;
			AiLog(Factory::T() + "apex: com-flip t=" + ai.teamId + " #" + unit.id
				+ " left=" + gComLeftFor + " jobs=" + gComAwayJobs
				+ " awayS=" + ((ai.frame - gComLeftAt) / SECOND)
				+ " back=" + why + " total=" + gComFlips);
		}
		gComLabState = 1;
		gComGuardEnd = "";
		return;
	}
	if (gComLabState > 0) {
		gComLabState = -1;
		gComLeftAt = ai.frame;
		gComAwayJobs = 0;
		gComLeftFor = (gComGuardEnd.isEmpty() ? "stint" : gComGuardEnd) + ">" + why
				+ ">" + KindName(w.kind) + ":" + ((w.def is null) ? "-" : w.def.GetName());
	}
	if (gComLabState < 0)
		++gComAwayJobs;
}
// BUILDER TIME AT THIS HAND'S RUNNER-UP, WITH ONE STEP OF FORESIGHT (his
// 2026-10-04: "the walk might equal the build times" and "use some foresight
// about what's good to do next after that current build"). Choosing A delays the
// hand's best other job B by walk(A) + build(A) + walk(A -> B) - walk(B), and B's
// stream is lost for that long. The wage (WageOf) already charged for
// A's walk and build is netted out. A frontier hand weighing a home nano now
// pays the round trip in the claims around it; a hand at home barely notices.
// It replaced the 45-s far-hand rule.
int gOppRepriced = 0;
int gOppFlips = 0;
// THE VALUE MIX (his 10-17: "how balanced our values are for what we can build"). Per want kind per
// minute: elections that offered it (its best in each), wins, geometric mean value, mean value over the
// winner's when it lost, mean gain and cost. Log only.
const int VM_K = 17;
array<int> gVmOff(VM_K, 0), gVmWin(VM_K, 0), gVmLost(VM_K, 0);
array<float> gVmLogV(VM_K, 0.f), gVmRel(VM_K, 0.f), gVmGain(VM_K, 0.f), gVmCost(VM_K, 0.f);
array<string> gVmTop(VM_K, "");
int gVmN = 0, gVmAt = 0;
// THE VALUE OF EACH ITEM (his 10-18: "all of our valuations by item showing min/max/avg ... minute by
// minute"): every want offered in an election, by kind and def -- count, min, mean, max of its value
// (x1000, as the decide line prints it). Indexed kind x def, so a note is O(1). Log only.
array<int> gViSlot;   // (kind, def) -> slot, -1 none
array<int> gViKind, gViDef, gViN;
array<float> gViMin, gViMax, gViSum;
void ValItemNote(const array<Want@>@ ranked)
{
	const int D = Catalog::gDefCount + 1;
	if (gViSlot.length() == 0)
		gViSlot.resize(uint(VM_K * D));
	if (gViKind.length() == 0) {
		for (uint i = 0; i < gViSlot.length(); ++i)
			gViSlot[i] = -1;
	}
	for (uint i = 0; i < ranked.length(); ++i) {
		Want@ w = ranked[i];
		if ((w is null) || (w.kind < 0) || (w.kind >= VM_K))
			continue;
		const int d = (w.def is null) ? 0 : int(w.def.id);
		if ((d < 0) || (d >= D))
			continue;
		const uint key = uint(w.kind * D + d);
		int s = gViSlot[key];
		if (s < 0) {
			s = int(gViKind.length());
			gViSlot[key] = s;
			gViKind.insertLast(w.kind);
			gViDef.insertLast(d);
			gViN.insertLast(0);
			gViMin.insertLast(0.f);
			gViMax.insertLast(0.f);
			gViSum.insertLast(0.f);
		}
		const float v = w.value * 1000.f;
		if ((gViN[s] == 0) || (v < gViMin[s]))
			gViMin[s] = v;
		if ((gViN[s] == 0) || (v > gViMax[s]))
			gViMax[s] = v;
		gViSum[s] += v;
		++gViN[s];
	}
}
void ValItemLog()
{
	string s = "";
	for (uint i = 0; i < gViKind.length(); ++i) {
		if (gViN[i] == 0)
			continue;
		s += " " + KindName(gViKind[i]) + ":" + ((gViDef[i] > 0) ? Catalog::Def(gViDef[i]).GetName() : "-")
			+ ":" + gViN[i] + ":" + formatFloat(gViMin[i], "", 0, 3) + ":" + formatFloat(gViSum[i] / float(gViN[i]), "", 0, 3)
			+ ":" + formatFloat(gViMax[i], "", 0, 3);
		gViN[i] = 0;
	}
	if (s.length() > 0)
		AiLog(Factory::T() + "apex: valitem t=" + ai.teamId + s);
}
// HELP BESIDE EVERY START (his 11-05: "is somebody else already doing this? Should I just help them?"). Per seat per
// minute: elections a start won, how many had a help (assist) want on offer, and how it was priced against the winner.
int gHsStarts = 0, gHsOffered = 0, gHsHelpHigher = 0, gHsHelpWon = 0, gHsAt = 0;
float gHsLogRatio = 0.f;
void HelpStatNote(const array<Want@>@ ranked, Want@ top)
{
	if (top is null)
		return;
	if (top.kind == WK_ASSIST) {
		++gHsHelpWon;
	} else if ((top.kind != WK_RECLAIM) && (top.def !is null)) {
		++gHsStarts;
		float hv = -1.f;
		for (uint i = 0; i < ranked.length(); ++i) {
			if ((ranked[i] !is null) && (ranked[i].kind == WK_ASSIST) && (ranked[i].value > hv))
				hv = ranked[i].value;
		}
		if (hv > 0.f) {
			++gHsOffered;
			if (hv > top.value)
				++gHsHelpHigher;
			if (top.value > 0.f)
				gHsLogRatio += log(hv / top.value);
		}
	}
	if (ai.frame < gHsAt)
		return;
	gHsAt = ai.frame + 60 * SECOND;
	AiLog(Factory::T() + "apex: help-stat t=" + ai.teamId + " starts=" + gHsStarts + " helpOffered=" + gHsOffered
		+ " helpPricedHigher=" + gHsHelpHigher + " helpWon=" + gHsHelpWon
		+ " helpOverStart=" + formatFloat((gHsOffered > 0) ? pow(2.718282f, gHsLogRatio / float(gHsOffered)) : 0.f, "", 0, 3));
	gHsStarts = 0; gHsOffered = 0; gHsHelpHigher = 0; gHsHelpWon = 0;
	gHsLogRatio = 0.f;
}

void ValMixNote(const array<Want@>@ ranked, Want@ top)
{
	if ((ranked is null) || (top is null))
		return;
	array<bool> seen(VM_K, false);
	for (uint i = 0; i < ranked.length(); ++i) {
		Want@ w = ranked[i];
		if (w is null)
			continue;
		const int k = w.kind;
		if ((k < 0) || (k >= VM_K) || seen[k])
			continue;
		seen[k] = true;
		++gVmOff[k];
		gVmLogV[k] += log((w.value > 1e-9f) ? w.value : 1e-9f);
		gVmGain[k] += w.gain;
		gVmCost[k] += w.mCost + w.tCost;
		if (w is top) {
			++gVmWin[k];
			gVmTop[k] = (w.def is null) ? "-" : w.def.GetName();
		} else {
			++gVmLost[k];
			gVmRel[k] += w.value / ((top.value > 1e-9f) ? top.value : 1e-9f);
		}
	}
	ValItemNote(ranked);
	++gVmN;
	if (ai.frame < gVmAt)
		return;
	gVmAt = ai.frame + 60 * SECOND;
	ValItemLog();
	string s = "";
	for (int k = 1; k < VM_K; ++k) {
		if (gVmOff[k] == 0)
			continue;
		const float n = float(gVmOff[k]);
		s += " " + KindName(k) + ":" + gVmOff[k] + "/" + gVmWin[k]
			+ "/v" + formatFloat(pow(2.7182818f, gVmLogV[k] / n) * 1000.f, "", 0, 2)
			+ "/r" + formatFloat((gVmLost[k] > 0) ? gVmRel[k] / float(gVmLost[k]) : 0.f, "", 0, 2)
			+ "/g" + formatFloat(gVmGain[k] / n, "", 0, 2)
			+ "/c" + formatFloat(gVmCost[k] / n, "", 0, 0)
			+ ((gVmTop[k] != "") ? ("/" + gVmTop[k]) : "");
		gVmOff[k] = 0; gVmWin[k] = 0; gVmLost[k] = 0;
		gVmLogV[k] = 0.f; gVmRel[k] = 0.f; gVmGain[k] = 0.f; gVmCost[k] = 0.f; gVmTop[k] = "";
	}
	AiLog(Factory::T() + "apex: valmix t=" + ai.teamId + " elections=" + gVmN + s);
	gVmN = 0;
}

void OppTimeReprice(CCircuitUnit@ unit, array<Want@>@ ranked)
{
	if (ranked.length() < 2)
		return;
	const float spd = Catalog::gSpeed[int(unit.circuitDef.id)];
	const float wage = WageOf(unit);
	const bool wf = WalkForgoneOn();
	const float wageOld = wf ? Wage() : wage;
	Want@ top0 = ranked[0];
	const uint n = (ranked.length() < 8) ? ranked.length() : 8;
	for (uint i = 0; i < n; ++i) {
		Want@ a = ranked[i];
		Want@ b = (i == 0) ? ranked[1] : ranked[0];
		if ((b.gain <= 0.f) || !OnMap(a.pos) || !OnMap(b.pos) || (a.gain <= 0.f))
			continue;
		const float walkAB = (spd > 1.f) ? (a.pos.distance2D(b.pos) / spd) : 0.f;
		float delay = a.walkSec + a.buildSec + walkAB - b.walkSec;
		// TUNE_OPP_WAIT: b waits only until another hand takes it, measured (calib.as OppWaitOf)
		if (OppWaitOn()) {
			const float w = OppWaitOf(b.kind);
			if (delay > w)
				delay = w;
		}
		if (delay <= 0.f)
			continue;
		const float extra = b.gain * delay - wage * (a.walkSec + a.buildSec);
		if (extra <= 0.f)
			continue;
		// A copy: a want can be cached and handed to more than one hand.
		Want@ c = Want();
		c = a;
		c.tCost += extra;
		c.pcOpp += extra;
		if (wf) {
			float extraOld = b.gain * delay - wageOld * (a.walkSec + a.buildSec);
			if (extraOld < 0.f)
				extraOld = 0.f;
			c.wfDelta += extra - extraOld;
		}
		const float cost = c.mCost + c.tCost;
		if (cost > 0.f)
			c.value = c.gain / cost;
		@ranked[i] = c;
		++gOppRepriced;
	}
	// Re-sort what was repriced; the tail below it was never touched.
	for (uint i = 1; i < n; ++i) {
		Want@ w = ranked[i];
		uint j = i;
		while ((j > 0) && (ranked[j - 1].value < w.value)) {
			@ranked[j] = ranked[j - 1];
			--j;
		}
		@ranked[j] = w;
	}
	if (ranked[0] !is top0)
		++gOppFlips;
}

// apex: walkforgone-stat -- the best want by value under the builder's own rate
// against the best under the old wage (wfDelta taken back out), per election.
int gWfElec = 0, gWfFlip = 0, gWfComElec = 0, gWfComFlip = 0;
float gWfWalkNew = 0.f, gWfWalkOld = 0.f, gWfComWalkNew = 0.f, gWfComWalkOld = 0.f;
float gWfComRate = 0.f;
int gWfLogAt = 0;
void WalkForgoneStat(CCircuitUnit@ unit, array<Want@>@ ranked)
{
	if (!WalkForgoneOn() || (ranked.length() == 0))
		return;
	const int ud = int(unit.circuitDef.id);
	const float spd = Catalog::gSpeed[ud];
	const AIFloat3 up = unit.GetPos(ai.frame);
	int iNew = -1, iOld = -1;
	float vNew = 0.f, vOld = 0.f;
	for (uint i = 0; i < ranked.length(); ++i) {
		Want@ w = ranked[i];
		const float c = w.mCost + w.tCost;
		const float c0 = c - w.wfDelta;
		const float v0 = (c0 > 0.f) ? (w.value * c / c0) : w.value;
		if ((iNew < 0) || (w.value > vNew)) { iNew = int(i); vNew = w.value; }
		if ((iOld < 0) || (v0 > vOld)) { iOld = int(i); vOld = v0; }
	}
	const AIFloat3 pn = ranked[iNew].pos;
	const AIFloat3 po = ranked[iOld].pos;
	const float wn = ((spd > 1.f) && OnMap(pn)) ? (up.distance2D(pn) / spd) : 0.f;
	const float wo = ((spd > 1.f) && OnMap(po)) ? (up.distance2D(po) / spd) : 0.f;
	const bool flip = (iNew != iOld);
	++gWfElec;
	gWfWalkNew += wn;
	gWfWalkOld += wo;
	if (flip)
		++gWfFlip;
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)) {
		++gWfComElec;
		gWfComWalkNew += wn;
		gWfComWalkOld += wo;
		if (flip)
			++gWfComFlip;
		gWfComRate = BuilderRate(Catalog::gBuildPower[ud]);
	}
	if (ai.frame < gWfLogAt)
		return;
	gWfLogAt = ai.frame + 60 * SECOND;
	const float n = float((gWfElec > 0) ? gWfElec : 1);
	const float nc = float((gWfComElec > 0) ? gWfComElec : 1);
	AiLog(Factory::T() + "apex: walkforgone-stat t=" + ai.teamId
		+ " share=" + formatFloat(BuilderShare(), "", 0, 2)
		+ " wage=" + formatFloat(Wage(), "", 0, 2)
		+ " rate80=" + formatFloat(BuilderRate(80.f), "", 0, 2)
		+ " comRate=" + formatFloat(gWfComRate, "", 0, 2)
		+ " elec=" + gWfElec + " flips=" + gWfFlip
		+ " walkS=" + formatFloat(gWfWalkNew / n, "", 0, 1) + "/" + formatFloat(gWfWalkOld / n, "", 0, 1)
		+ " com=" + gWfComFlip + "/" + gWfComElec
		+ " comWalkS=" + formatFloat(gWfComWalkNew / nc, "", 0, 1) + "/" + formatFloat(gWfComWalkOld / nc, "", 0, 1));
}

int gRedecideFrames = -1;
int RedecideFrames()
{
	if (gRedecideFrames < 0)
		gRedecideFrames = int(ai.GetTunable("apex_redecide_s", TUNE_REDECIDE_S) * SECOND);
	return gRedecideFrames;
}

array<int> gYoungN(32001, 0);   // per unit id: young returns in a row
int YoungWait(int n)
{
	if (n <= 0)
		return 0;
	int w = SECOND / 4;
	for (int k = 1; (k < n) && (w < RedecideFrames()); ++k)
		w *= 2;
	return (w < RedecideFrames()) ? w : RedecideFrames();
}

// The nineteen proposers, one per step, IN THE ORDER THE ATOMIC STACK RAN THEM.
// That order is load-bearing, not cosmetic: ProposeMex's probe feeds the plant
// and the three reclaim proposers (see class Elec). Slicing preserves it, so a
// set assembled over five frames is priced the same way one assembled in one is.
// WHAT A KIND OF HAND BUYS NOW (2026-10-01). Each def keeps, per step, the
// election count at which that step last produced the want it executed. A step
// that has not won in the def's last STEP_STALE elections is priced only every
// STEP_EXPLORE-th election: an assist drone priced turrets, labs, radars and
// supers on every election and built extractors, and a late T1 hand that only
// assists still priced the towers it built at minute five. A win prices the
// step every time again. Energy and assist always run; the panics
// keep their steps while they hold.
const int STEP_LEARN = 40;
const int STEP_EXPLORE = 12;
const int STEP_STALE = 30;
array<int> gStepElec;
array<int> gStepWin;
int gStepSkipped = 0;
int gNextStepLog = 0;
bool StepSkip(int step, CCircuitUnit@ unit)
{
	// Never skipped: energy and assist, and the wants a hoist reaches for in the
	// list -- plant (first plant), mexup (first T2), nano (the nano floor). A
	// floor whose want was skipped cannot fire, and losing to the draw is
	// exactly when a floor is needed: nanos lost to assists, then stopped
	// being asked for at all.
	if ((step == 1) || (step == 13) || (step == 3) || (step == 6) || (step == 8))
		return false;
	if ((step == 0) && XaExpander(unit))   // apex-patch (local) 107: an expander keeps asking for spots
		return false;
	if ((step == 4) && ConvFloorOn())   // apex-patch (local) 147: a floor whose want was skipped cannot fire
		return false;
	const int d = int(unit.circuitDef.id);
	if ((d < 0) || (d > Catalog::gDefCount) || (gStepElec.length() == 0))
		return false;
	const int n = gStepElec[d];
	if ((n < STEP_LEARN) || ((n % STEP_EXPLORE) == 0))
		return false;
	if (n - gStepWin[d * ELEC_STEPS + step] <= STEP_STALE)
		return false;
	// Defence short of its target is an obligation, not a habit to learn: its
	// executions mostly arrive through hoists (coverall, basefront) that never
	// credit this step, so learning skipped the question it must keep asking.
	if ((step == 14) && ((DefenceValue() <= 0.f) || (DefenceShortfall() > 0.f)))
		return false;	if ((step == 17) && (Military::AirSeenEver() > 0.f) && !ProtAnyComing(PROT_AA))
		return false;
	++gStepSkipped;
	return true;
}

void StepWon(CCircuitUnit@ unit, Want@ w)
{
	const int d = int(unit.circuitDef.id);
	if ((w is null) || (w.src < 0) || (w.src >= ELEC_STEPS) || (d < 0) || (d > Catalog::gDefCount)
		|| (gStepElec.length() == 0))
		return;
	gStepWin[d * ELEC_STEPS + w.src] = gStepElec[d];
	if (ai.frame >= gNextStepLog) {
		gNextStepLog = ai.frame + 60 * SECOND;
		AiLog("apex: stepworth t=" + ai.teamId + " skipped=" + gStepSkipped);
	}
}

int gLimitDropN = 0;
int gReclBlkDropN = 0, gReclBlkLogAt = 0;
int gLimitLogAt = 0;
int gUlOn = -1;
bool UnitLimitOn()
{
	if (gUlOn < 0)
		gUlOn = (ai.GetTunable("apex_unit_limit", TUNE_UNIT_LIMIT) > 0.f) ? 1 : 0;
	return gUlOn > 0;
}
Want@ ProposeStep(int step, CCircuitUnit@ unit)
{
	if (step == 0) {
		if (gStepElec.length() == 0) {
			gStepElec.resize(uint(Catalog::gDefCount + 1));
			gStepWin.resize(uint((Catalog::gDefCount + 1) * ELEC_STEPS));
		}
		const int d0 = int(unit.circuitDef.id);
		if ((d0 >= 0) && (d0 <= Catalog::gDefCount))
			++gStepElec[d0];
		++gDfElec;
		DefFunnelLog();
	}
	if (StepSkip(step, unit)) {
		if (step == 14)
			++gDfSkipped;
		return null;
	}
	const double _t = Perf::T0();
	Want@ w = null;
	if (step == 0)       { @w = MemoPropose(8, unit);         Perf::Add("want.mex", _t); }
	else if (step == 1)  { if (!OutForUpgrades(unit)) @w = MemoPropose(0, unit);  Perf::Add("want.energy", _t); }
	else if (step == 2)  { @w = MemoPropose(10, unit);        Perf::Add("want.geo", _t); }
	else if (step == 3)  { @w = MemoPropose(7, unit);         Perf::Add("want.plant", _t); }
	else if (step == 4)  { if (!OutForUpgrades(unit)) @w = ProposeConvert(unit);  Perf::Add("want.convert", _t); }
	else if (step == 5)  { @w = ProposeStore(unit);           Perf::Add("want.store", _t); }
	// Memoised: unmemoised this one is O(builders x mex spots) and grows all game.
	else if (step == 6)  { @w = MemoPropose(6, unit);         Perf::Add("want.mexup", _t); }
	else if (step == 7)  { @w = MemoPropose(1, unit);         Perf::Add("want.tech", _t); }
	// apex-patch (local) 183: slot 2 is memoised by def, and the yard ring picks the yard by where the asker stands; only the
	// builders that can float a turret skip the memo (a few sea hands), so the land builders' hit rate and cost are untouched
	else if (step == 8)  { @w = (YrOn() && YrCanFloat(int(unit.circuitDef.id))) ? ProposeNano(unit) : MemoPropose(2, unit);   Perf::Add("want.nano", _t); }
	else if (step == 9)  { @w = MemoPropose(4, unit);         Perf::Add("want.reclobs", _t); }
	else if (step == 10) { @w = ProposeBuilderUnit(unit);     Perf::Add("want.unit", _t); }
	else if (step == 11) { @w = ProposeReclaimPenned(unit);   Perf::Add("want.reclpen", _t); }
	else if (step == 19) { @w = ProposeRepair(unit);          Perf::Add("want.repair", _t); }
	else if (step == 12) { @w = ProposeReclaimSquatter(unit); Perf::Add("want.reclsqt", _t); }
	else if (step == 13) { if (!OutForUpgrades(unit)) @w = ProposeFactoryGuard(unit, AssistEcoPick(unit, ProposeAssist(unit)));  Perf::Add("want.assist", _t); }
	else if (step == 14) {
		if (!EcoOnly()) {
			@w = MemoPropose(5, unit);
			++gDfAsked;
			if ((w !is null) && (w.kind == WK_PROTECT) && (w.value > 0.f)) {
				++gDfProposed;
				++gDmOffered;
			}
		}
		Perf::Add("want.protect", _t);
	}
	else if (step == 16) { if (!EcoOnly()) @w = MemoPropose(3, unit);   Perf::Add("want.sense", _t); }
	else if (step == 17) { if (!EcoOnly()) @w = MemoPropose(9, unit);   Perf::Add("want.airdef", _t); }
	else if (step == 18) { if (!EcoOnly()) @w = MemoPropose(12, unit);  Perf::Add("want.super", _t); }
	else                 { @w = ProposeReclaimMetal(unit);    Perf::Add("want.reclmetal", _t); }
	// A def at its unit limit cannot be built (a lobby restriction, or the def's own maxthisunit): his 10-17
	// 3-extractor games elected mex 400-665 times after the cap, every walk refused by the engine.
	// IsAvailable(frame) also carries behaviour.json's since/cooldown/limit -- BARb's timers and caps (converters
	// banned to 5 min, LLTs to 70 s, storage capped at 1) -- so only the count against maxThisUnit, and only under
	// the switch: maxThisUnit is the JSON limit folded with the game's, and the JSON caps are not ours.
	if (UnitLimitOn() && (w !is null) && (w.def !is null) && (w.def.maxThisUnit <= w.def.count)) {
		++gLimitDropN;
		if (ai.frame >= gLimitLogAt) {
			gLimitLogAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: unit-limit t=" + ai.teamId + " drops=" + gLimitDropN + " last=" + w.def.GetName()
				+ " max=" + w.def.GetMaxThisUnit());
		}
		return null;
	}
	// Ground a walk or reclaim could not reach carries the C++ mark (BuilderTask "unreach-safe"); the rez bots
	// read it and the builder reclaim market did not -- 683 reclaim aborts on 154 spots, up to 35 on one, in
	// the 16-AI benchmark (his 10-19: back off what a unit cannot get to). And the executor's own safety test, the
	// refusal those aborts actually were (threat 2.8 against a constructor's power 0).
	if ((w !is null) && (w.kind == WK_RECLAIM) && OnMap(w.pos)
		&& ((NearPathBlocked(w.pos) && !((w.target !is null) && Military::ExbNamed(w.spotId))) || ((w.target is null) && !Catalog::gRezzer[int(unit.circuitDef.id)] && !ai.BuildSiteSafe(unit, w.pos))))
	{
		++gReclBlkDropN;
		if (ai.frame >= gReclBlkLogAt) {
			gReclBlkLogAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: reclaim-unreach t=" + ai.teamId + " drops=" + gReclBlkDropN
				+ " at=" + int(w.pos.x) + "," + int(w.pos.z));
		}
		return null;
	}
	// apex-patch (local) 218: an outpost hand's economy wants are shaped for the outpost (stripped, limited per base, priced at its centre)
	if (w !is null) {
		const int ogS = OgrAskSlot(unit);
		if ((ogS >= 0) && !OgrShape(unit, w, ogS))
			return null;
	}
	ChargeTrip(w, unit);
	if (w !is null)
		w.src = step;
	return w;
}

// THE PRICE CARD (his 10-26: "a lot of this is easily discoverable by logging things out more"): every term of the
// winner's and the runner-up's price in one line -- gain, metal, each tCost charge, the net, and `post`, what is left
// of value after gain/(m+t): any multiplier nothing names shows there. One a seat per 10 s, and the first win of a def.
int gPcAt = 0;
array<bool> gPcSeen;
string PcPart(Want@ w)
{
	if (w is null)
		return "-";
	const float base = (w.mCost + w.tCost > 0.f) ? (w.gain / (w.mCost + w.tCost)) : 0.f;
	return KindName(w.kind) + ":" + ((w.def is null) ? "-" : w.def.GetName())
		+ " v=" + formatFloat(w.value * 1000.f, "", 0, 2) + " g=" + formatFloat(w.gain, "", 0, 2)
		+ " m=" + int(w.mCost) + " t=" + int(w.tCost)
		+ " [walk" + int(w.pcWalk) + " build" + int(w.pcBuild) + " disp" + int(w.pcDisp) + " lock" + int(w.pcLock)
		+ " flow" + int(w.pcFlow) + " risk" + int(w.pcRisk) + " late" + int(w.pcLate) + " opp" + int(w.pcOpp) + " land" + int(w.pcLand) + "]"
		+ " nn=" + formatFloat(w.nnMult, "", 0, 3) + " pers=" + formatFloat(w.persMul, "", 0, 3)
		+ " post=" + formatFloat((base > 0.f) ? (w.value / base) : 0.f, "", 0, 3);
}
void PriceCard(CCircuitUnit@ unit, Want@ top, Want@ next, const string &in why)
{
	if (top is null)
		return;
	const int d = (top.def is null) ? 0 : int(top.def.id);
	if (int(gPcSeen.length()) <= d)
		gPcSeen.resize(d + 1);
	const bool first = (d > 0) && !gPcSeen[d];
	if (!first && (ai.frame < gPcAt))
		return;
	if (d > 0)
		gPcSeen[d] = true;
	if (!first)
		gPcAt = ai.frame + 10 * SECOND;
	AiLog(Factory::T() + "apex: pricecard t=" + ai.teamId + " u=" + unit.circuitDef.GetName() + " why=" + why
		+ " inc=" + int(Eco::MInc()) + " | win " + PcPart(top) + " | 2nd " + PcPart(next));
}

// The exposure Decide charges an immobile want's gain at `at`.
float ExposeCharge(Want@ c, const AIFloat3& in at, bool airBuilder, float unitM, float lossH, float frameK)
{
	const float exposed = ExpectedLossAt(at, c.def.costM);
	if (exposed <= 0.f)
		return 0.f;
	float charge = ((c.kind == WK_PROTECT) || ((c.kind == WK_SENSE) && (c.spotId == PROT_SHIELD))
			|| ((c.kind == WK_AIRDEF) && AatOn())) ? 0.f : exposed;
	// An air con pays for its own exposure too, towers included; ground
	// cons have the C++ road check.
	if (airBuilder)
		charge += ExpectedLossAt(at, unitM);
	if ((frameK > 0.f) && (c.buildSec > 0.f) && (lossH > 1.f))
		charge += exposed * frameK * (c.buildSec / lossH);
	return charge;
}

// A shipyard whose shore no other constructor of ours has reached for two minutes is the commander's to
// build, inside the eco leash from home (GitHub #4: yards 20-30 minutes late on Isthmus).
int gYardComLogAt = 0;
bool YardOnlyCom(Want@ w, const AIFloat3& in at)
{
	if ((w.kind != WK_PLANT) || (w.def is null) || !Builder::gHomeSet)
		return false;
	const int d = int(w.def.id);
	if (!Catalog::gFloater[d] || !PlantMakesShips(d))
		return false;
	// another constructor asked for a yard site and found none it can reach, and none has found one since
	if ((gWetOtherFailAt <= 0) || (ai.frame - gWetOtherFailAt > 2 * MINUTE) || (ai.frame - gWetOtherAt <= 2 * MINUTE))
		return false;
	if (at.distance2D(Builder::gHomePos) > BaseR() /* apex-patch (local) 150 */)
		return false;
	// the leash's own rule stands: nothing forward of the base rim once their army has been seen
	if (Military::FoeArmySeen() && gPfRimOk && (PfCoreRimDist(at) > 0.f) && (Military::ForwardFraction(at) > 0.1f))
		return false;
	if (ai.frame >= gYardComLogAt) {
		gYardComLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: yard-com t=" + ai.teamId + " " + w.def.GetName() + " at=" + int(at.x) + "," + int(at.z)
			+ " d=" + int(at.distance2D(Builder::gHomePos)) + " otherAgo=" + ((ai.frame - gWetOtherAt) / SECOND));
	}
	return true;
}

// The commander's leash on one job site: the exec loop's test, and the executor's on a moved site.
bool ComLeashed(CCircuitUnit@ unit, Want@ w, const AIFloat3& in at)
{
	if (!unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return false;
	const bool comClaim = (w.kind == WK_MEX)
			|| ((w.kind == WK_RECLAIM) && (w.spotId == RCM_SPOT));
	if (YardOnlyCom(w, at))
		return false;
	return ComFar(at) && (at.distance2D(unit.GetPos(ai.frame)) > HERE_R)
		&& !(comClaim && !gCsT2 && ComClaimOk(unit, at));
}

// EVERY WANT PAYS THE ASKER'S ROAD, not only the mex want: a T2 con walked
// 6,000 elmo to raise an advanced radar and a flak at an outpost mex and
// died there (his 1v1, minute 20). The charge is the expected loss on the
// trip -- TripRisk times what the asker is worth, the commander being worth
// everything we own -- and it is assigned, not accumulated, because memoed
// wants come back as the same object.
int gHotRoadHeld = 0;
int gUnreachHeld = 0;
int gUnreachLogN = 0;
void ChargeTrip(Want@ w, CCircuitUnit@ unit)
{
	if ((w is null) || (w.kind == WK_NONE) || !OnMap(w.pos) || (w.value <= 0.f))
		return;
	if (w.kind == WK_MEX)
		return;
	// apex-patch (local) 163 review: a wet yard this hand cannot reach is refused in the election, so the hand falls through to its next want
	if (YardRefuse(unit, w.def, w.pos)) {
		w.value = 0.f;
		return;
	}
	// apex-patch (local) 203: a cannon site this builder may not stand at (unsafe, or out of its reach) is no job for it; the want is
	// shared by every builder of the def, so the test is per builder, here
	if ((w.kind == WK_SUPER) && (BgOn() || TgpOn()) && (w.def !is null) && BgOrderClass(int(w.def.id))) {   // apex-patch (local) 205: and a launcher
		const string cgWhy = BgBuilderWhy(unit, int(w.def.id), w.pos);
		if (cgWhy != "") {
			if (TgpClass(int(w.def.id)))
				TgpSiteLog(int(w.def.id), w.pos, cgWhy);
			else
				BgSiteLog(int(w.def.id), w.pos, cgWhy);
			w.value = 0.f;
			return;
		}
		if (TgpClass(int(w.def.id)) && !TgpStillWanted(int(w.def.id), w.pos)) {   // the group it was for is served by now
			w.value = 0.f;
			return;
		}
	}
	const float c = w.mCost + w.tCost;
	if ((c <= 0.f) || (w.value <= 0.f))
		return;
	// The road C++ refused this hand for heat a moment ago is still hot: the job cannot be done by it now
	// (apex_hot_road_memo).
	if ((ai.GetTunable("apex_hot_road_memo", TUNE_HOT_ROAD_MEMO) > 0.f) && unit.HotRoadTo(w.pos)) {
		w.value = 0.f;
		++gHotRoadHeld;
		return;
	}
	// ...or a site this hand cannot reach at all: two ship cons re-elected a land gun 758 elmos inland for minutes,
	// each killed a second later as unreach-safe (Isthmus 10-23). The test C++ applies, asked first.
	if (ai.GetTunable("apex_hot_road_memo", TUNE_HOT_ROAD_MEMO) > 0.f) {
		const int uid = int(unit.circuitDef.id);
		float reach = Catalog::gBuildDist[uid];
		if (w.def !is null) {
			const int bd = int(w.def.id);
			// half the footprint, and the 8 lattice rings C++ searches for a free slot before it builds (a coastal gun
			// named in the water was built 276 elmos away on the shore, Comet 10-23)
			reach += 136.f * float((Catalog::gFootX[bd] > Catalog::gFootZ[bd]) ? Catalog::gFootX[bd] : Catalog::gFootZ[bd]);
		}
		// A hand whose own square reads unreachable is in ground the area map does not know (52 of 84 held ship
		// cons, Isthmus 10-23): unknown is not impossible, so it is not asked.
		const AIFloat3 upR = unit.GetPos(ai.frame);
		if (ai.CanDefReachAt(Catalog::Def(uid), upR, upR, reach)
			&& !ai.CanDefReachAt(Catalog::Def(uid), upR, w.pos, reach)) {
			w.value = 0.f;
			++gUnreachHeld;
			if (gUnreachLogN < 6) {
				++gUnreachLogN;
				const AIFloat3 up = upR;
				AiLog(Factory::T() + "apex: unreach-held " + unit.circuitDef.GetName() + " #" + unit.id
					+ " kind=" + w.kind + " def=" + ((w.def !is null) ? w.def.GetName() : "-")
					+ " from=" + int(up.x) + "," + int(up.z) + " to=" + int(w.pos.x) + "," + int(w.pos.z)
					+ " d=" + int(up.distance2D(w.pos)) + " reach=" + int(reach));
			}
			return;
		}
	}
	if (w.tripM <= 0.f)
		w.valueRaw = w.value;
	const float worth = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
			? (gAssetsM + ArmyValue()) : Catalog::gCostM[int(unit.circuitDef.id)];
	const AIFloat3 up = unit.GetPos(ai.frame);
	// The learned risk's builder head is this term for the kinds it covers (risk.as).
	w.tripM = (LearnedRiskOn() && (RiskKindIndex(w.kind) >= 0)) ? 0.f : (TripRiskFrom(up, w.pos) * worth);
	// A metal reclaim is a claim: the commander stakes only what there can kill him.
	if ((w.kind == WK_RECLAIM) && (w.spotId == RCM_SPOT)
		&& unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		w.tripM *= ComRaidF(unit, w.pos);
	// tCost bills the walk out only; the builder also walks back to base,
	// so the job pays for however much farther from home it leaves him.
	const int ud = int(unit.circuitDef.id);
	w.backM = 0.f;
	if (Builder::gHomeSet && (Catalog::gSpeed[ud] > 1.f) && OnMap(up)) {
		const float further = w.pos.distance2D(Builder::gHomePos) - up.distance2D(Builder::gHomePos);
		if (further > 0.f)
			w.backM = further / Catalog::gSpeed[ud] * WalkRate(Catalog::gBuildPower[ud]);
		w.tripM += w.backM;
	}
	const float denom = FerryReprice(w, unit, c, c + w.tripM);
	w.value = w.valueRaw * c / denom;
}

// ONE WALK, SEVERAL JOBS. A trip out to the water serves the yard, the tube
// and the radar that stand there, not one urchin at a time (his watch
// 2026-09-28: the commander walked out, built one thing and walked home).
// Each want's road, out and back, is split with the other wants near its
// site in proportion to their value; nearness is the share of the walk out
// the other site saves. Once there, those jobs cost no walk and home does.
int gOutingN = 0;
int gNextOutingLog = 0;

void ShareOuting(CCircuitUnit@ unit, array<Want@>@ wants)
{
	const int ud = int(unit.circuitDef.id);
	const float rate = WalkRate(Catalog::gBuildPower[ud]);
	const AIFloat3 up = unit.GetPos(ai.frame);
	if ((rate <= 0.f) || !OnMap(up))
		return;
	const bool isComm = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	const uint n = wants.length();
	array<float> mul(n, 1.f);
	for (uint i = 0; i < n; ++i) {
		Want@ c = wants[i];
		if ((c is null) || (c.value <= 0.f) || (c.walkSec <= 0.f) || !OnMap(c.pos))
			continue;
		const float far = up.distance2D(c.pos);
		if ((far <= 1.f) || (isComm && ComFar(c.pos) && (far > HERE_R)))
			continue;
		float others = 0.f;
		for (uint j = 0; j < n; ++j) {
			Want@ o = wants[j];
			if ((j == i) || (o is null) || (o.value <= 0.f) || !OnMap(o.pos))
				continue;
			// A job the leash will refuse him once he is there shares nothing.
			if (isComm && ComFar(o.pos) && (o.pos.distance2D(c.pos) > HERE_R))
				continue;
			const float k = 1.f - o.pos.distance2D(c.pos) / far;
			if (k > 0.f)
				others += k * o.value;
		}
		if (others <= 0.f)
			continue;
		const float roadM = c.walkSec * rate + c.backM;
		const float cost = c.mCost + c.tCost + c.tripM;
		const float saved = roadM * others / (c.value + others);
		if ((cost > 0.f) && (saved > 0.f) && (saved < cost))
			mul[i] = cost / (cost - saved);
	}
	for (uint i = 0; i < n; ++i) {
		if (mul[i] > 1.f) {
			wants[i].value *= mul[i];
			++gOutingN;
		}
	}
	if (ai.frame >= gNextOutingLog) {
		gNextOutingLog = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: outing t=" + ai.teamId + " shared=" + gOutingN);
	}
}

bool ElecIdOk(CCircuitUnit@ unit)
{
	const int uid = int(unit.id);
	return (uid >= 0) && (uid < int(gElecOf.length()));
}

// A set this builder has already opened and not yet finished. Read at the door
// of Decide: a resumption must not be turned away by the re-election rate gate.
// A WHOLE set waiting for its finish is a resumption too: the pump completes
// sets between asks, and gating the finish held every sliced election to 2 s.
bool ElecPending(CCircuitUnit@ unit)
{
	if (!ElecIdOk(unit))
		return false;
	Elec@ st = gElecOf[int(unit.id)];
	return (st !is null) && (st.defId == int(unit.circuitDef.id))
			&& (ai.frame - st.askedAt <= ElecLapse());
}

Elec@ ElecOpen(CCircuitUnit@ unit)
{
	const int uid = int(unit.id);
	Elec@ st = gElecOf[uid];
	if (st !is null) {
		const float gap = float(ai.frame - st.askedAt);
		gRevisitEma = (gRevisitEma <= 0.f) ? gap : (gRevisitEma * 0.9f + gap * 0.1f);
	}
	if ((st !is null) && ((st.defId != int(unit.circuitDef.id))
			|| (ai.frame - st.askedAt > ElecLapse()))) {
		ElecDrop(uid);   // and its queue entry: a reopen used to leave a duplicate behind
		@st = null;   // recycled onto another unit, or abandoned -- see ElecLapse
	}
	if (st is null) {
		Elec fresh;
		fresh.defId = int(unit.circuitDef.id);
		fresh.startFrame = ai.frame;
		@st = fresh;
		@gElecOf[uid] = st;
		// THE COSTLIEST WAIT GOES FIRST. Under host lag the slice rations
		// elections and a hand waited up to two minutes (his watch
		// 2026-09-28: a nano at the gantry "maybe in 20 minutes"). A waiting
		// builder wastes its build power, so a new election queues ahead of
		// every hand with less; equals keep their order. Same work per frame.
		const float bp = Catalog::gBuildPower[int(unit.circuitDef.id)];
		uint at = gElecQ.length();
		for (uint q = 0; q < gElecQ.length(); ++q) {
			CCircuitUnit@ qu = ai.GetTeamUnit(gElecQ[q]);
			if ((qu !is null) && (qu.circuitDef !is null)
				&& (Catalog::gBuildPower[int(qu.circuitDef.id)] < bp)) {
				at = q;
				break;
			}
		}
		gElecQ.insertAt(at, uid);
		gElecDemandUs += ElecRemainUs(st) / ElecWindow();
	}
	st.askedAt = ai.frame;
	return st;
}

void ElecDrop(int uid)
{
	if ((uid >= 0) && (uid < int(gElecOf.length())))
		@gElecOf[uid] = null;
	for (uint i = 0; i < gElecQ.length(); ++i) {
		if (gElecQ[i] == uid) {
			gElecQ.removeAt(i);
			return;
		}
	}
}

// Run steps until the set is whole or the frame's slice runs out. The restore
// at the top is the cross-builder ordering fix -- see class Elec.
bool ElecSteps(CCircuitUnit@ unit, Elec@ st)
{
	if (st.step > 0) {
		gMexOpen = st.sMexOpen;
		gLastSpotM = st.sSpotM;
	}
	while (st.step < ELEC_STEPS - 1) {
		if (!ElecAfford(st.step))
			return false;
		const double t0 = ai.ClockUs();
		st.wants.insertLast(ProposeStep(st.step, unit));
		const double us = ai.ClockUs() - t0;
		ElecCharge(st.step, us);
		gElecPumpUs += us;
		++st.step;
		st.sMexOpen = gMexOpen;
		st.sSpotM = gLastSpotM;
	}
	return true;
}

// THE STEPS DO NOT WAIT FOR THEIR OWN BUILDER TO BE HANDED BACK. The engine
// revisits an idle builder once per pass of its idle set, so tying the step rate
// to that made an election take (idle builders) x (slices) passes -- ten seconds
// with ten of them waiting. A half-built set is state we own, so every builder
// update pumps the queue instead, INCLUDING the ones that return early holding a
// task. The engine's hook now only starts and finishes an election.
void ElecPump()
{
	ElecFrameRoll();
	uint i = 0;
	while (i < gElecQ.length()) {
		if ((gElecCredit <= 0.0) || (gElecSpentUs > ElecSliceUs()))
			return;
		const int uid = gElecQ[i];
		Elec@ st = ((uid >= 0) && (uid < int(gElecOf.length())))
				? gElecOf[uid] : null;
		CCircuitUnit@ u = (st is null) ? null : ai.GetTeamUnit(uid);
		// Dead, recycled onto another unit, silent past ELEC_LAPSE, or put on a
		// build by the engine since it opened: none of those is still electing,
		// and finishing the set would hand a job to a unit that has one.
		bool gone = (st is null) || (u is null)
				|| (st.defId != int(u.circuitDef.id));
		if (!gone && (ai.frame - st.askedAt > ElecLapse())) {
			gone = true;
			++gElecDropLapse;
		}
		if (!gone) {
			IUnitTask@ held = u.task;
			gone = (held !is null) && (held.GetType() == Task::Type::BUILDER);
			if (gone)
				++gElecDropTask;
		}
		if (gone) {
			++gElecDropped;
			if ((uid >= 0) && (uid < int(gElecOf.length())))
				@gElecOf[uid] = null;
			gElecQ.removeAt(i);
			continue;
		}
		if (!ElecSteps(u, st))
			return;   // the slice ran out inside this set; it keeps its place
		++i;          // whole: it waits for its own update to finish and leave
	}
}

// apex-patch (local) 180: A DIRECT JOB FOR THE BUILDER WHO HAS WAITED. Under host lag the slice rations the elections and a
// queued builder waited minutes (worstWaitS 520-874) beside open metal. One that has waited apex_wait_job_s takes the
// better of its metal spot and extractor upgrade: the two proposers' own answers (every gate in them holds), handed to
// the finish of Decide as the whole set, so the exposure charge, the ranking filters and ExecuteWant with its claim are
// the elected want's own path. Safest here: the engine's make-task hook is the only place a task is handed to a waiting
// builder, and this runs inside it, with the builder's queue entry dropped by the same lines that drop a finished set.
// One builder a second a seat; each waiting builder takes its turn as the engine asks it. One with neither on offer keeps its
// place and is not asked again for 10 s (the early return on gBkwTryAt costs no proposer time). The commander, rez bots and a set about to finish by itself are left to the election.
// ACCEPTED: when the finish then refuses both wants the entry has been dropped and the builder queues anew.
// ACCEPTED: step 0 counts one more election for the def's step-learning (ProposeStep).
int gBkwNextAt = 0;
int gBkwN = 0;
int gBkwNone = 0;
array<int> gBkwTryAt(32001, 0);
bool BkwDirect(CCircuitUnit@ unit, Elec@ st, array<Want@>@ bkwOut)
{
	const float bkwWaitS = ai.GetTunable("apex_wait_job_s", TUNE_WAIT_JOB_S);
	if (bkwWaitS <= 0.f)
		return false;
	const int bkwWait = int(bkwWaitS * float(SECOND));
	if ((ai.frame < gBkwNextAt) || (ai.frame - st.startFrame < bkwWait))
		return false;
	const int bkwUid = int(unit.id);
	if ((bkwUid < 0) || (bkwUid >= int(gBkwTryAt.length())) || (ai.frame < gBkwTryAt[bkwUid]))
		return false;
	const int bkwDef = int(unit.circuitDef.id);
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || Catalog::gRezzer[bkwDef])
		return false;
	// a whole set the slice can finish is the election's own business
	if ((st.step >= ELEC_STEPS - 1) && ElecAfford(ELEC_STEPS - 1))
		return false;
	Want@ bkwM = ProposeStep(0, unit);
	Want@ bkwU = ProposeStep(6, unit);
	if ((bkwM !is null) && (bkwM.value > 0.f))
		bkwOut.insertLast(bkwM);
	if ((bkwU !is null) && (bkwU.value > 0.f))
		bkwOut.insertLast(bkwU);
	if (bkwOut.length() == 0) {
		gBkwTryAt[bkwUid] = ai.frame + 10 * SECOND;
		++gBkwNone;
		return false;
	}
	gBkwNextAt = ai.frame + SECOND;
	++gBkwN;
	return true;
}

void ElecLog()
{
	if (ai.frame < gNextElecLog)
		return;
	gNextElecLog = ai.frame + 60 * SECOND;
	AiLog("apex: elec-slice done=" + gElecDone + " partial=" + gElecPartial
		+ " held=" + gElecHeld + " bounce=" + gDecBounce + " hotRoad=" + gHotRoadHeld + " unreach=" + gUnreachHeld
		+ " dropped=" + gElecDropped + " (lapse=" + gElecDropLapse
		+ " task=" + gElecDropTask + ") queued=" + gElecQ.length()
		+ " worstWaitS=" + formatFloat(float(gElecWorstWait) / float(SECOND), "", 0, 2)
		+ " revisitS=" + formatFloat(gRevisitEma / float(SECOND), "", 0, 2)
		+ " sliceUs=" + int(ElecFrameUs()) + " needUs=" + int(ElecSliceUs())
		+ " credit=" + int(gElecCredit)
		+ " mul=" + formatFloat(float(gBkwMul), "", 0, 2) + " direct=" + gBkwN + " directNone=" + gBkwNone   // apex-patch (local) 180
		+ " lagSev=" + formatFloat(Perf::LagSeverity(), "", 0, 1)
		+ " keep=" + gKeepMin + " offCrew=" + gOffCrewMin
		+ " mexLoss=" + formatFloat(MexLossShare(), "", 0, 2) + " covPicked=" + gCovPicked
		+ " oppRepriced=" + gOppRepriced + " oppFlips=" + gOppFlips + " comEscort=" + gComEscort + " comHomeAssist=" + gComHomeAssist + "/" + gComHomeAssistAsk + " comHomeNone=" + gComHomeNone + " ladderSpill=" + gLadderSpillSkip + " comRush=" + gComRushAssist + "/" + gComRushAsk + " conRush=" + gConRushAssist + "/" + gConRushAsk + " comEscMetalSkip=" + gComEscMetalSkip + " comEscStallSkip=" + gComEscStallSkip + " comLabLeft=" + gComLabLeft + " comLabIdle=" + gComLabIdle + " comFlips=" + gComFlips + " comMetal=" + gComMetal + "/" + gComMetalAsk + " baseFront=" + gBaseFrontHits + " bfFilled=" + gBfFilled + "/" + gBfWanted + " bfOpen=" + gBfOpen + " bfActive=" + (gBfActive ? 1 : 0) + " wallN=" + gWallP.length()
		+ " stance=" + Military::Stance());
	{
		string se = "apex: elec-steps t=" + ai.teamId + " us=";
		for (uint s = 0; s < gStepEma.length(); ++s)
			se += ((s == 0) ? "" : ",") + int(gStepEma[s]);
		AiLog(se);
	}
	ConMinLog();   // apex-patch (local) 180: con-min once a minute, beside the elec-slice line
	DrsLog();   // apex-patch (local) 201: decide-rest, before worstWaitS is reset below
	gBkwN = 0;
	gBkwNone = 0;
	gBkwMul = 1.0;
	gKeepMin = 0;
	gOffCrewMin = 0;
	gElecDone = 0;
	gElecPartial = 0;
	gElecDropped = 0;
	gElecDropLapse = 0;
	gElecDropTask = 0;
	gElecHeld = 0;
	gDecBounce = 0;
	gHotRoadHeld = 0;
	gUnreachHeld = 0;
	gUnreachLogN = 0;
	gElecWorstWait = 0;
}

// An executed want of kind K evicts every cached answer of that kind, for
// every asker class -- see the memo's header comment.
// A want this hand was refused at this site does not win its next draw: an
// unplaceable tower held the top price for twelve minutes while every
// fallthrough bought eco and the first lab never came (his Carrot 8v8).
array<int> gRefUnit;
array<int> gRefKind;
array<int> gRefDef;
array<AIFloat3> gRefPos;
array<int> gRefAt;
int gRefDropped = 0;
int gNextRefLog = 0;
const int REFUSAL_MEMO_S = 45;

int gPlantRefLogAt = 0;
const float COM_HOME_REACH = 1400.f;   // WRDistilled's COMMANDER_WALK
int gComHomeAssistAsk = 0, gComHomeAssist = 0, gComHomeNone = 0, gComRushAsk = 0, gComRushAssist = 0, gConRushAsk = 0, gConRushAssist = 0;
void NoteRefused(CCircuitUnit@ unit, Want@ w)
{
	const int did = (w.def is null) ? -1 : int(w.def.id);
	for (uint i = 0; i < gRefUnit.length(); ++i) {
		if ((gRefUnit[i] == int(unit.id)) && (gRefKind[i] == w.kind) && (gRefDef[i] == did)) {
			gRefPos[i] = w.pos;
			gRefAt[i] = ai.frame;
			return;
		}
	}
	if (gRefUnit.length() >= 128) {
		gRefUnit.removeAt(0); gRefKind.removeAt(0); gRefDef.removeAt(0);
		gRefPos.removeAt(0); gRefAt.removeAt(0);
	}
	gRefUnit.insertLast(int(unit.id));
	gRefKind.insertLast(w.kind);
	gRefDef.insertLast(did);
	gRefPos.insertLast(w.pos);
	gRefAt.insertLast(ai.frame);
}

// ...and by EVERY hand for a shorter while: the memo serves one answer to all
// builders of a def, so a site one was refused was handed to the next, executed
// and refused again (all-refused elections ~30% of the total, each a whole
// election for nothing). Most refusals are the site's, not the hand's.
const int REFUSAL_TEAM_S = 15;
bool RecentlyRefused(CCircuitUnit@ unit, Want@ w)
{
	const int did = (w.def is null) ? -1 : int(w.def.id);
	const int uid = int(unit.id);
	for (uint i = 0; i < gRefUnit.length(); ++i) {
		if ((gRefKind[i] != w.kind) || (gRefDef[i] != did))
			continue;
		const int age = ai.frame - gRefAt[i];
		if (age > ((gRefUnit[i] == uid) ? REFUSAL_MEMO_S : REFUSAL_TEAM_S) * SECOND)
			continue;
		if (!OnMap(w.pos) || !OnMap(gRefPos[i]) || (w.pos.distance2D(gRefPos[i]) < 160.f))
			return true;
	}
	return false;
}

void MemoEvictKind(int k, int spot = -1)
{
	if ((k < 0) || (uint(k) >= gMemoKindCells.length()) || (gMemoKindCells[k] is null))
		return;
	array<int>@ cells = gMemoKindCells[k];
	for (uint i = 0; i < cells.length(); ++i) {
		const int cell = cells[i];
		const int s = cell / gMemoStride;
		const int r = cell % gMemoStride;
		// A claimed extractor spot stales only the answers naming THAT spot:
		// the rest name other spots, and the ledger is read live (PickSpot).
		if ((spot >= 0) && (gMemoW[s][r] !is null) && (gMemoW[s][r].spotId != spot))
			continue;
		gMemoAt[s][r] = -30000;
	}
}

// A plant with a frame on the ground or standing. An ORDER is not one: the
// order can still fail to place, and rules that key on it pull the commander
// off the very lab they are waiting for.
bool PlantFramed()
{
	if (Factory::gT1FacUnit !is null)
		return true;
	for (uint ci = 0; ci < ComLen(); ++ci) {
		if (gComState[ci] == CS_ORDERED)
			continue;
		const int d = gComDef[ci];
		if (!Catalog::ValidId(d) || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0)
			|| (Catalog::gBuildPower[d] <= 0.f))
			continue;
		return true;
	}
	return false;
}

int gOfferN = 0;
int gOffer1 = 0;
int gOfferSum = 0;
int gNextOfferLog = 0;
array<int> gOffer1Kind(16, 0);

// The market's categories onto the budget's five rows. Only the four with an
// honest counterpart are steered: produce, sense, super and reclaim have no row
// of their own and stay at 1 rather than borrow someone else's shortfall.
float BudgetCatMult(int c)
{
	if ((c == CAT_METAL) || (c == CAT_ENERGY)) {
		const float ecoM = Brain::BudgetMult(Brain::ECONOMY);
		// apex-patch (local) 172: extractors, and energy while it is short, keep the old floor
		if ((ecoM < Brain::BUDGET_MIN) && ((c == CAT_METAL) || (Eco::ECur() < 0.3f * Eco::EStor())))
			return Brain::BUDGET_MIN;
		return ecoM;
	}
	if (c == CAT_BP)
		return Brain::BudgetMult(Brain::BUILDPOWER);
	if (c == CAT_DEFENCE)
		return Brain::BudgetMult(Brain::DEFENCE);
	if (c == CAT_AIRDEF)
		return Brain::BudgetMult(Brain::AIRDEF);
	return 1.f;
}

// The per-category draw, on a ranked list: the best want of each category
// holds a ticket proportional to its value; the drawn one is hoisted to
// ranked[0]. `salt` varies the roll for a redraw within the same frame.
// `atFrame` is the frame the ELECTION OPENED, not the frame it finished on, so
// a set assembled over several frames rolls the same number an atomic one would
// have rolled. Without that the slice changes the draw for no reason.
// The tickets: one per category, weighted as the draw weighs them. Returns
// their sum; catBest carries each ticket's want.
int gEtaPickLogAt = 0;
int gEtaPickTraceAt = 0;
// his 10-13: only close picks are drawn -- a 9.9 never beats a 113.
const float DRAW_CLOSE = 0.5f;
int gDrawCloseLadder = 0;
int gDrawCloseCat = 0;
int gDrawCloseLogAt = 0;

float DrawWeights(array<Want@>@ ranked, array<int>& out catBest, array<float>& out wt)
{
	catBest.resize(CAT_N + 1);
	wt.resize(CAT_N + 1);
	for (int c = 0; c <= CAT_N; ++c) {
		catBest[c] = -1;   // index into ranked, or -1
		wt[c] = 0.f;
	}
	if (ranked.length() == 0)
		return 0.f;
	for (uint ri = 0; ri < ranked.length(); ++ri) {
		const int c = CategoryOf(ranked[ri].kind);
		if (c < 0)
			continue;
		// ranked is sorted by value descending, so the FIRST want seen
		// for a category is that category's argmax -- this is the
		// "highest value energy" pick, made once per election.
		if (catBest[c] < 0)
			catBest[c] = int(ri);
	}
	// ONE ECONOMIC QUESTION while the ETA is on: extraction, generation and
	// build power are three ways of buying a bigger economy sooner, so the
	// ladder answers them together and they hold ONE ticket between them
	// instead of three. See eta.as; CAT_PRODUCE stays out of the merge.
	array<float> catV(CAT_N + 1, -1.f);   // >=0 overrides a ticket's weight
	gDrawLadderTech = -1;
	gDrawLadderMex = -1;
	if (EtaOn()) {
		int pick = EtaEcoPick(ranked);
		if (pick >= 0) {
			if (ranked[pick].kind == WK_MEX)
				gDrawLadderMex = pick;
			for (int c = 0; c < CAT_N; ++c) {
				if (EtaMergedCat(c))
					catBest[c] = -1;
			}
			int pc = CategoryOf(ranked[pick].kind);
			// THE LADDER STEERS TECH. It already prices the lab as a rung and
			// never acted on it, so T2 came from the lottery on the market
			// price alone (commit 608f14b9). When the lab reaches the target
			// sooner than the best mex, generator or hand, it IS the economy
			// pick -- income-scaled by construction, which is his "afford it
			// once built" and "not late" in one number.
			const int techPick = EtaTechPick(ranked);
			if ((techPick >= 0) && (EtaOfWant(ranked[techPick]) < EtaOfWant(ranked[pick]))) {
				if (ai.GetTunable("apex_eta_trace", TUNE_ETA_TRACE) > 0.f) {
					gLadderTrace = true;
					gLadderTraceS = "";
					EtaOfWant(ranked[techPick]);
					AiLog("apex: eta-trace tech:" + gLadderTraceS);
					gLadderTraceS = "";
					EtaOfWant(ranked[pick]);
					AiLog("apex: eta-trace eco:" + gLadderTraceS);
					gLadderTrace = false;
				}
				AiLog("apex: eta-tech t=" + ai.teamId + " "
					+ ((ranked[techPick].def is null) ? "?" : ranked[techPick].def.GetName())
					+ " eta=" + int(EtaOfWant(ranked[techPick]))
					+ " over " + KindName(ranked[pick].kind)
					+ " eta=" + int(EtaOfWant(ranked[pick]))
					+ " P=" + formatFloat(EcoPowerM(), "", 0, 1));
				T2EcoLadderNote(ranked[techPick]);
				pick = techPick;
				pc = CategoryOf(ranked[pick].kind);
				gDrawLadderTech = pick;
			}
			catBest[pc] = pick;
			catV[pc] = EtaEcoWeight(ranked);
			// The ladder's pick carries the best rung's ticket, so a pick the
			// market prices far below that rung wins on the rung's odds and
			// reads why=draw: both geo walks were this.
			{
				int vb = -1;
				for (uint ri = 0; ri < ranked.length(); ++ri) {
					if (EtaMergedCat(CategoryOf(ranked[ri].kind)) && EtaRanks(ranked[ri])) {
						vb = int(ri);
						break;   // ranked is value-sorted
					}
				}
				// Sampled, except a pick priced under half the rung it outranks.
				if ((vb >= 0) && (vb != pick) && ((ai.frame >= gEtaPickLogAt)
						|| (ranked[pick].value < 0.5f * ranked[vb].value))) {
					gEtaPickLogAt = ai.frame + 10 * SECOND;
					AiLog("apex: eta-pick t=" + ai.teamId + " " + KindName(ranked[pick].kind)
						+ ":" + ((ranked[pick].def is null) ? "?" : ranked[pick].def.GetName())
						+ " eta=" + int(EtaOfWant(ranked[pick]))
						+ " v=" + formatFloat(ranked[pick].value, "", 0, 2)
						+ " over " + KindName(ranked[vb].kind)
						+ ":" + ((ranked[vb].def is null) ? "?" : ranked[vb].def.GetName())
						+ " eta=" + int(EtaOfWant(ranked[vb]))
						+ " v=" + formatFloat(ranked[vb].value, "", 0, 2)
						+ " P=" + formatFloat(EcoPowerM(), "", 0, 1)
						+ " eAvail=" + formatFloat(EtaEnergyAvail(), "", 0, 0));
					if ((ranked[vb].kind == WK_MEXUP) && (ai.frame >= gEtaPickTraceAt)) {
						gEtaPickTraceAt = ai.frame + 30 * SECOND;
						gLadderTrace = true;
						gLadderTraceS = "";
						EtaOfWant(ranked[pick]);
						AiLog("apex: eta-pick-trace pick:" + gLadderTraceS);
						gLadderTraceS = "";
						EtaOfWant(ranked[vb]);
						AiLog("apex: eta-pick-trace best:" + gLadderTraceS);
						gLadderTrace = false;
					}
				}
				if ((vb >= 0) && (vb != pick) && (ranked[pick].value < DRAW_CLOSE * ranked[vb].value)) {
					++gDrawCloseLadder;
					catBest[pc] = -1;
					pick = vb;
					pc = CategoryOf(ranked[pick].kind);
					catBest[pc] = pick;
					catV[pc] = EtaEcoWeight(ranked);
					gDrawLadderMex = (ranked[pick].kind == WK_MEX) ? pick : -1;
					gDrawLadderTech = -1;
				}
			}
			// A converter, a store or an assist has no rung, and clearing their
			// category's ticket above deleted them from the draw: they keep
			// their market price, so they keep a ticket.
			for (uint ri = 0; ri < ranked.length(); ++ri) {
				if (EtaMergedCat(CategoryOf(ranked[ri].kind)) && !EtaRanks(ranked[ri])) {
					catBest[CAT_N] = int(ri);
					break;   // ranked is value-sorted
				}
			}
		}
	}
	// HOW SHARP THE DRAW IS. Weighting each ticket by its raw value means a
	// want the market itself rates six times worse still wins one election
	// in six -- measured: 34% of elections took a lower-valued want, and a
	// mex valued 594 lost to a wind generator valued 99 (apexearth: "is it
	// a random 'luck of the draw' sort of event in that moment?"). Odds are
	// taken on the value RATIO to the leader raised to a power, so the
	// exponent alone moves between proportional (1, the old behaviour) and
	// argmax (large) without a threshold anywhere: at 2 a six-fold gap is
	// one election in thirty-six, which keeps a never-first category from
	// starving without letting it outbid arithmetic.
	const float lead = ranked[0].value;
	for (int c = 0; c <= CAT_N; ++c) {
		if ((catBest[c] >= 0) && (ranked[catBest[c]].value < DRAW_CLOSE * lead)) {
			catBest[c] = -1;
			++gDrawCloseCat;
		}
	}
	if (ai.frame >= gDrawCloseLogAt) {
		gDrawCloseLogAt = ai.frame + 60 * SECOND;
		AiLog("apex: draw-close t=" + ai.teamId + " ladderOverruled=" + gDrawCloseLadder
			+ " ticketsDropped=" + gDrawCloseCat);
	}
	const float sharp = ai.GetTunable("apex_draw_sharp", TUNE_DRAW_SHARP);
	// The horizon's whole output and the commitment exponent do not vary with
	// the category; both were re-read for each of the nine.
	const float payH = PayH();
	const float bitCap = EcoPowerM() * ((payH > 1.f) ? payH : 900.f);
	const float commitSh = ai.GetTunable("apex_commit_sharp", TUNE_COMMIT_SHARP);
	float sumV2 = 0.f;
	array<float> biteC(CAT_N + 1, 1.f);
	int nTick = 0;
	for (int c = 0; c <= CAT_N; ++c) {
		if (catBest[c] < 0)
			continue;
		++nTick;
		const float v = (catV[c] >= 0.f) ? catV[c]
				: ranked[catBest[c]].value;
		// A COMMITMENT IS NOT SAMPLED. The cost of drawing a worse option
		// scales with what that option costs: a wrong 40-metal wind is
		// noise, a wrong 9700-metal afus is the game (apexearth: "for these
		// things that are so impactful I feel like we need to go with
		// winner takes all. There is only one right choice here"). Measured
		// the same session: EVERY afus bought was a draw override, priced
		// BELOW the runner-up each time -- 6.30 against 11.58, 8.53 against
		// 13.29 -- so the pricing was right and the lottery bought it
		// anyway at ~30% weight.
		//
		// So the exponent rises with how big a bite this candidate takes
		// out of what the economy can produce over the payback horizon.
		// Continuous and threshold-free: cheap wants keep their sampling,
		// and a want that would consume the whole horizon's output is
		// effectively argmax.
		float sh = sharp;
		float bite = 0.f;
		if ((bitCap > 1.f) && (ranked[catBest[c]].def !is null) && !IsAssistEco(ranked[catBest[c]]))
			bite = ranked[catBest[c]].def.costM / bitCap;
		// The hand's time is the other thing a wrong draw spends: a 1,984-metal
		// geo read a 4% bite and took the only T2 con for five minutes over a
		// moho priced four times higher. Its own time cost over the same
		// horizon is the bite that says so.
		const float tb = ranked[catBest[c]].tCost / ((payH > 1.f) ? payH : 900.f);
		if (tb > bite)
			bite = tb;
		if (bite > 1.f)
			bite = 1.f;
		biteC[c] = bite;
		sh += bite * commitSh;
		float t = v;
		if ((lead > 0.f) && (sh > 0.f) && (sh != 1.f))
			t = lead * pow(v / lead, sh);
		if (ai.GetTunable("apex_budget_after", TUNE_BUDGET_AFTER) > 0.f)
			t *= BudgetCatMult(c);
		wt[c] = t;
		sumV2 += t;
	}
	// An explorer's hand tries the other categories too, but never a commitment
	// at random -- the share shrinks with the bite ("winner takes all" for afus).
	const float flat = 0.5f * NnHeadFlat();
	if ((flat > 0.f) && (nTick > 1) && (sumV2 > 0.f)) {
		const float u = flat * sumV2 / float(nTick);
		float sum2 = 0.f;
		for (int c = 0; c <= CAT_N; ++c) {
			if (catBest[c] < 0)
				continue;
			wt[c] = (1.f - flat) * wt[c] + u * (1.f - biteC[c]);
			sum2 += wt[c];
		}
		sumV2 = sum2;
	}
	return sumV2;
}

int gDrawLadderMex = -1;    // the ranked index the ladder chose as a spot claim, this draw
int gLadderSpillSkip = 0;   // ladder spot claims not forced because the bank spills (apex_mex_push_real)
bool gDrawLadderTaken = false;
Want@ gDrawDefJoin = null;   // this election's priced tower join, which the ladder yields to like a tower
int gLadderYieldN = 0;
int gLadderYieldLogAt = 0;
int gDrawLadderTech = -1;   // the ranked index the ladder chose as tech, this draw
bool CategoryDraw(CCircuitUnit@ unit, array<Want@>@ ranked, uint salt, int atFrame)
{
	bool didDraw = false;
	array<int> catBest;
	array<float> wt;
	const float sumV2 = DrawWeights(ranked, catBest, wt);
	NnNoteDraw(unit, ranked, catBest, wt, sumV2, "draw");
	gDrawLadderTaken = false;
	// A SPILLING BANK IS NOT A RUNG (apex_mex_push_real; his 11-10 metal maps): the ladder hands every hand an open
	// spot as the economy's first move, and on a metal map a spot is always open -- 36% of all builder decisions went to
	// extractors while 74-920k metal spilled. When the metal it adds cannot be spent the claim is not forced; it still
	// stands in the draw at its own (realize-discounted) price.
	if ((gDrawLadderMex >= 0) && (ai.GetTunable("apex_mex_push_real", TUNE_MEX_PUSH_REAL) > 0.f) && FieldMexOn()
		&& (MRealizeShare(2.f, 30.f) < 0.5f))
	{
		++gLadderSpillSkip;
		gDrawLadderMex = -1;
	}
	// AN OPEN SPOT IS NOT SAMPLED EITHER (the plan: a rung is reached when
	// the cheaper growth beneath it is exhausted -- spots taken). The ladder
	// named the claim as the economy's first move and the draw then handed
	// the hand to a tower or a lathe nine times in ten: 1.25 mexes per
	// player in minutes 2-10 against BARb's 3.7, the spots gone to them.
	// A constructor's job; the commander keeps his leash and his draw.
	// TUNE_LADDER_YIELDS: the ladder orders the economy; a tower priced above its claim is not economy and stands
	if ((gDrawLadderMex > 0) && (gDrawLadderMex < int(ranked.length()))
		&& !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
		&& (ai.GetTunable("apex_ladder_yields", TUNE_LADDER_YIELDS) > 0.f)
		&& ((CategoryOf(ranked[0].kind) == CAT_DEFENCE) || ((gDrawDefJoin !is null) && (ranked[0] is gDrawDefJoin)))
		&& (ranked[0].value > ranked[uint(gDrawLadderMex)].value))
	{
		++gLadderYieldN;
		if (ai.frame >= gLadderYieldLogAt) {
			gLadderYieldLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: ladder-yield t=" + ai.teamId + " n=" + gLadderYieldN + " "
				+ ((ranked[0].def is null) ? "?" : ranked[0].def.GetName())
				+ " v=" + formatFloat(ranked[0].value, "", 0, 2) + " over mex v="
				+ formatFloat(ranked[uint(gDrawLadderMex)].value, "", 0, 2));
		}
		gDrawLadderMex = -1;
	}
	if ((gDrawLadderMex > 0) && (gDrawLadderMex < int(ranked.length()))
		&& !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
	{
		Want@ claim = ranked[uint(gDrawLadderMex)];
		ranked.removeAt(uint(gDrawLadderMex));
		ranked.insertAt(0, claim);
		gDrawLadderTaken = true;
		gNnDrawMode = "ladder";
		return true;
	}
	if ((gDrawLadderMex == 0) && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)) {
		gDrawLadderTaken = true;
		gNnDrawMode = "ladder";
		return true;
	}
	// THE BEST-PRICED WANT (TUNE_DRAW_BEST, his 10-19: proper valuation, no overrides): every builder want is
	// priced by one ValueOf, so the top of the ranking stands; the draw sent 40-46% of decisions elsewhere.
	if (ai.GetTunable("apex_draw_best", TUNE_DRAW_BEST) > 0.f)
		return false;
	if (sumV2 > 0.f) {
		uint h2 = uint(atFrame) * 2654435761 + uint(unit.id) * 40503 + salt * 97;
		h2 ^= (h2 >> 13);
		float roll2 = float(h2 % 10000) / 10000.f * sumV2;
		for (int c = 0; c <= CAT_N; ++c) {
			if (catBest[c] < 0)
				continue;
			roll2 -= wt[c];
			if (roll2 <= 0.f) {
				const int ri = catBest[c];
				if (ri > 0) {
					Want@ drawn = ranked[ri];
					ranked.removeAt(uint(ri));
					ranked.insertAt(0, drawn);
					didDraw = true;   // the hoist above did not survive the draw
				}
				break;
			}
		}
	}
	return didDraw;
}

int gStallRefuseLogAt = 0;

bool EcoOnly()
{
	return ai.GetTunable("apex_eco_only", TUNE_ECO_ONLY) > 0.f;
}

// apex-patch (local) 201 (spec docs/superpowers/specs/2026-12-20-apex-repeat-decisions-design.md): BUILDERS DO NOT REPEAT A
// DECISION THAT JUST FOUND NOTHING NEW. While at least apex_decide_rest_q builders queue for a decision (gElecQ), a builder
// (never the commander or a rez bot, never one with a set part-way) that
//   - rests (its last full decision ended "no positive want", see DrsNote) gets IdleFloor at once instead of an election, or
//   - is idle again with the job (gIncTask) it took or confirmed in a full decision within apex_decide_keep_s, still alive, is
//     given it back with no election,
// unless a hard energy stall, the anti-air or defence emergency, or an enemy near it or its job's site ends the skip.
// WHERE A DECISION IS ASKED: MakeTaskInner returns a held BUILDER task before Decide, so a confirmation inside
// IBuilderTask::Reevaluate never gets here; the decisions that do are the idle hand's. A hand is idle with its job alive when the
// DLL's OnUnitIdle dropped it (RemoveAssignee after 2 retries; the task is aborted past TASK_RETRIES), or when a script took it
// off (RemoveUnit / AssignTask). The latter call DrsOffJob, which clears the stamp: the keep is positive evidence (stamp fresh, job
// alive, hand idle and healthy, site quiet), and "taken off on purpose" is an explicit mark. The Reevaluate case
// (ReelectTask is the job) is kept in DrsSkip should it ever reach here.
// ACCEPTED: a job that appears while every helper rests is taken up to 60 s late, or at once by a builder that is not resting.
// ACCEPTED: the skips do not publish a crew list (CrewPublish) and do not renew the 20 s.
const int DRS_REAL = 0;      // what Decide returned is an order of the full decision (or the exit gave nothing)
const int DRS_NOWANT = 1;    // the full decision ended "no positive want" (IdleFloor)
const int DRS_REFUSED = 2;   // ...ended "all wants refused" (IdleFloor)
const int DRS_KEEP = 3;      // a skip: the job in hand kept
const int DRS_FLOOR = 4;     // a skip: the idle floor
int gDrsOn = -1;
int gDrsQ = 4;
int gDrsRestF = 900;
int gDrsKeepF = 600;
array<int> gDrsDef(32001, -1);              // the def the row below belongs to (a reused id with another def clears it)
array<int> gDrsRestTill(32001, -30000);     // frame the rest lasts to
array<int> gDrsNoWant(32001, 0);            // full decisions in a row (1 or 2) that ended "no positive want"
array<int> gDrsConfAt(32001, -30000);       // frame of the last full decision that took or confirmed the job in gIncTask
array<IUnitTask@> gDrsLast(32001);          // what Decide last returned to this builder (the floor job, or its order)
array<int> gDrsSame(32001, 0);              // times in a row the floor handed a resting idle hand the very job it already had
int gDrsKeepFull = 0;                       // full decisions that ended by keeping the job in hand
int gDrsExit = 0;
int gDrsNilId = -1;
int gDrsNilAt = -1;
int gDrsEmAt = 0;
bool gDrsEm = false;
int gDrsFull = 0;
int gDrsFloorSkip = 0;
int gDrsKeepSkip = 0;
int gDrsWoke = 0;
int gDrsRepeat = 0;

bool DrsOn()
{
	if (gDrsOn < 0) {
		gDrsOn = (ai.GetTunable("apex_decide_rest", TUNE_DECIDE_REST) > 0.f) ? 1 : 0;
		gDrsQ = int(ai.GetTunable("apex_decide_rest_q", TUNE_DECIDE_REST_Q));
		gDrsRestF = int(ai.GetTunable("apex_decide_rest_s", TUNE_DECIDE_REST_S) * float(SECOND));
		gDrsKeepF = int(ai.GetTunable("apex_decide_keep_s", TUNE_DECIDE_KEEP_S) * float(SECOND));
	}
	return gDrsOn > 0;
}

// A dead unit's id comes back on a new unit, or a finished unit starts: its rows start clean.
void DrsForget(int id)
{
	if ((id < 0) || (id >= int(gDrsDef.length())))
		return;
	gDrsDef[id] = -1;
	gDrsRestTill[id] = -30000;
	gDrsNoWant[id] = 0;
	gDrsConfAt[id] = -30000;
	gDrsSame[id] = 0;
	@gDrsLast[id] = null;
}

// A builder taken off its job on purpose without the job dying (RemoveUnit, AssignTask to another task: peel, stall interrupt,
// let go, yard refuse, exit clear, one-turret switch, con help, wreck sweep): nothing here may hand the job back, and its rest
// is over. Called at every such site that can touch a construction unit.
void DrsOffJob(int id)
{
	if ((id < 0) || (id >= int(gDrsDef.length())))
		return;
	gDrsRestTill[id] = -30000;
	gDrsConfAt[id] = -30000;
	gDrsSame[id] = 0;
	@gDrsLast[id] = null;
}

// D4, read once a second for the bot: a hard energy stall, or losses with no defence standing or ordered. (The anti-air
// emergency is read by Decide itself, per ask, before the skip.)
bool DrsEmergency()
{
	if (ai.frame < gDrsEmAt)
		return gDrsEm;
	gDrsEmAt = ai.frame + SECOND;
	gDrsEm = HardEStall()
			|| ((BleedM() > 0.f) && (DefenceValue() <= 0.f) && (DefenceInFlightM() <= 0.f));
	return gDrsEm;
}

void DrsDropElec(CCircuitUnit@ unit)
{
	// a set that lapsed (ElecPending false) still sits in the queue until the pump prunes it, and would count towards the 4
	if (ElecIdOk(unit) && (gElecOf[int(unit.id)] !is null))
		ElecDrop(int(unit.id));
}

// The skips (D1-D4). null = take the full decision. Called by the full decision just before the election opens, after
// the safety, stall-debt, crew and plan rungs, which run as before.
IUnitTask@ DrsSkip(CCircuitUnit@ unit, bool aaRaw)
{
	const int uid = int(unit.id);
	if ((uid < 0) || (uid >= int(gDrsDef.length())) || unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
			|| Catalog::gRezzer[int(unit.circuitDef.id)])
		return null;
	if (ElecPending(unit))
		return null;   // D1: this hand's own set is part-way and finishes
	// D1: only while builders wait for a decision (not counting this hand's own lapsed entry, which DrsDropElec removes)
	if (int(gElecQ.length()) - ((ElecIdOk(unit) && (gElecOf[uid] !is null)) ? 1 : 0) < gDrsQ)
		return null;
	const bool resting = gDrsRestTill[uid] > ai.frame;
	// The task Reevaluate is confirming. MakeTaskInner returns a held BUILDER task before Decide, so in practice this is null and
	// the keep below runs for an IDLE hand (the DLL's OnUnitIdle drops the assignee after 2 retries while the task lives on);
	// the Reevaluate case is kept in case a build ever reaches here with it.
	IUnitTask@ curT = aiBuilderMgr.ReelectTask();
	IUnitTask@ incD = gIncTask[uid];
	bool keepable = (incD !is null) && !incD.IsDead() && (incD.GetType() == Task::Type::BUILDER)
			&& (ai.frame - gDrsConfAt[uid] <= gDrsKeepF)
			&& ((curT is null) || (curT is incD));
	if (keepable && (curT is null)) {
		// an idle hand only: not on some other task, and not hurt enough for the DLL's retreat
		IUnitTask@ utD = unit.task;
		keepable = ((utD is null) || (utD.GetType() == Task::Type::IDLE))
				&& (unit.GetHealthPercent() > unit.circuitDef.GetRetreat());
	}
	if (!resting && !keepable)
		return null;
	const double tDrs = Perf::T0();
	// D4: what ends both at once
	if (aaRaw || DrsEmergency() || Builder::SiteLiveHot(unit.GetPos(ai.frame))) {
		if (resting) {
			gDrsRestTill[uid] = -30000;
			++gDrsWoke;
		}
		Perf::Add("dec.drsskip", tDrs);
		return null;
	}
	if (keepable) {
		// the job in hand goes back to the hand (or stays): alive and fresh (above), site on the map, quiet, and not a wet yard
		// the hand cannot reach (maketask.as would refuse it after the decision). A hand taken off on purpose has no stamp left
		// (DrsOffJob). The refused-order loop is bounded by the 20 s stamp, which a skip does not renew, and by the DLL: each idle
		// drop counts in buildFails and the task is aborted past TASK_RETRIES (20); the young-return gate paces the asks.
		const AIFloat3 ipD = incD.GetBuildPos();
		if (OnMap(ipD) && !Builder::SiteHot(ipD) && !Builder::SiteLiveHot(ipD)
				&& ((incD.buildDef is null) || !YardRefuse(unit, incD.buildDef, ipD))) {
			DrsDropElec(unit);
			++gDrsKeepSkip;
			gDrsExit = DRS_KEEP;
			Perf::Add("dec.drsskip", tDrs);
			return incD;
		}
	}
	if (!resting) {
		Perf::Add("dec.drsskip", tDrs);
		return null;
	}
	IUnitTask@ lastD = gDrsLast[uid];
	IUnitTask@ fj = null;
	if (curT !is null) {
		// still working the floor job it was given: confirmed, no second floor call
		const AIFloat3 fpD = curT.GetBuildPos();
		if ((curT is lastD) && !curT.IsDead() && (!OnMap(fpD) || !Builder::SiteLiveHot(fpD)))
			@fj = curT;
	} else {
		// idle. A floor job that is done, or that the DLL dropped while it lives on, is answered by a fresh floor; a deliberate
		// removal has already ended the rest (DrsOffJob). The same live job handed back more than 3 times running (an order the
		// engine keeps refusing) ends the rest: the election decides.
		if (gDrsSame[uid] <= 3) {
			@fj = IdleFloor(unit, "rest");
			if (fj is null) {
				gDrsNilId = uid;   // the floor had nothing at this frame: a "no positive want" exit in the same call need not ask again
				gDrsNilAt = ai.frame;
			} else if ((fj is lastD) && !fj.IsDead()) {
				++gDrsSame[uid];
			} else {
				gDrsSame[uid] = 0;
			}
		}
	}
	if (fj is null) {
		gDrsRestTill[uid] = -30000;   // the floor has nothing for it, or keeps handing it back a refused job: the rest is over
		gDrsSame[uid] = 0;
		++gDrsWoke;
		Perf::Add("dec.drsskip", tDrs);
		return null;
	}
	DrsDropElec(unit);
	++gDrsFloorSkip;
	gDrsExit = DRS_FLOOR;
	Perf::Add("dec.drsskip", tDrs);
	return fj;
}

// What the decision gave, recorded with its frame (D2, D3).
void DrsNote(int uid, IUnitTask@ t)
{
	const int ex = gDrsExit;
	gDrsExit = DRS_REAL;
	if (ex == DRS_KEEP)
		return;   // a skip does not renew the 20 s
	if (ex == DRS_NOWANT) {
		const bool again = gDrsNoWant[uid] > 0;
		gDrsNoWant[uid] = again ? 2 : 1;
		gDrsRestTill[uid] = ai.frame + (again ? 2 * gDrsRestF : gDrsRestF);
		if (again)
			++gDrsRepeat;
		gDrsConfAt[uid] = -30000;
		@gDrsLast[uid] = t;
		return;
	}
	if ((ex == DRS_REFUSED) || (ex == DRS_FLOOR)) {
		if (ex == DRS_REFUSED) {
			gDrsNoWant[uid] = 0;
			gDrsRestTill[uid] = -30000;
		}
		gDrsConfAt[uid] = -30000;
		@gDrsLast[uid] = t;
		return;
	}
	if (t is null)
		return;
	// a real order: the rest is over; the job is kept only when it is the one the election (or a crew join) put in gIncTask
	gDrsNoWant[uid] = 0;
	gDrsRestTill[uid] = -30000;
	gDrsSame[uid] = 0;
	gDrsConfAt[uid] = ((gIncTask[uid] is t) && (t.GetType() == Task::Type::BUILDER)) ? ai.frame : -30000;
	@gDrsLast[uid] = t;
}

// Once a minute, from ElecLog (before it resets worstWaitS).
void DrsLog()
{
	if (!DrsOn())
		return;
	AiLog(Factory::T() + "apex: decide-rest t=" + ai.teamId + " queue=" + gElecQ.length() + " full=" + gDrsFull
		+ " floorSkip=" + gDrsFloorSkip + " keepSkip=" + gDrsKeepSkip + " keepFull=" + gDrsKeepFull + " woke=" + gDrsWoke
		+ " repeatFloor=" + gDrsRepeat
		+ " worstWaitS=" + formatFloat(float(gElecWorstWait) / float(SECOND), "", 0, 2));
	gDrsFull = 0;
	gDrsFloorSkip = 0;
	gDrsKeepSkip = 0;
	gDrsKeepFull = 0;
	gDrsWoke = 0;
	gDrsRepeat = 0;
}

IUnitTask@ Decide(CCircuitUnit@ unit)
{
	if ((unit is null) || (unit.circuitDef is null) || !DrsOn())
		return DrsDecideBody(unit);
	const int uid = int(unit.id);
	if ((uid < 0) || (uid >= int(gDrsDef.length())) || unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
			|| Catalog::gRezzer[int(unit.circuitDef.id)])
		return DrsDecideBody(unit);   // the commander and the rez bots keep every decision
	if (gDrsDef[uid] != int(unit.circuitDef.id)) {
		DrsForget(uid);   // a new unit on a reused id
		gDrsDef[uid] = int(unit.circuitDef.id);
	}
	gDrsExit = DRS_REAL;
	IUnitTask@ drsT = DrsDecideBody(unit);
	DrsNote(uid, drsT);
	return drsT;
}

// apex-patch (local) 224: base extractors are upgraded before T2 converters (counters, switch, log)
int gMfMoved = 0;
int gMfMovedT1 = 0;   // apex-patch (local) 242 review: swaps made over a T1 converter (moved counts both tiers)
int gMfFloor = 0;
int gMfWaste = 0;
int gMfLogAt = 0;

// apex-patch (local) 224 review: the hand's live job is this converter (walking to it or building it); swapping it
// for an upgrade would drop the job half done, the flip the sameJob keep below guards against
int gMfKept = 0;
bool MexFirstMidBuild(CCircuitUnit@ mfU, Want@ mfTop)
{
	const int mfId = int(mfU.id);
	if ((mfId < 0) || (mfId >= int(gIncTask.length())) || (gIncTask[mfId] is null) || gIncTask[mfId].IsDead())
		return false;
	const CCircuitDef@ mfBd = gIncTask[mfId].buildDef;
	if ((mfBd is null) || (mfTop.def is null) || (mfBd.id != mfTop.def.id))
		return false;
	++gMfKept;
	MexFirstLog();
	return true;
}

bool MexFirstOn()
{
	return ai.GetTunable("apex_mex_first", TUNE_MEX_FIRST) > 0.f;
}

// apex-patch (local) 242: [toggle 0/1] mex-first also covers T1 converters and a new mex as the candidate; 0 = 224 as before
bool MexFirstT1On()
{
	return ai.GetTunable("apex_mex_first_t1", TUNE_MEX_FIRST_T1) > 0.f;
}

void MexFirstLog()
{
	if (ai.frame < gMfLogAt)
		return;
	gMfLogAt = ai.frame + 60 * SECOND;
	if ((gMfMoved + gMfFloor + gMfWaste + gMfKept) > 0)
		AiLog(Factory::T() + "apex: mexfirst t=" + ai.teamId + " moved=" + gMfMoved
			+ " t1=" + gMfMovedT1 + " floor=" + gMfFloor + " metalWaste=" + gMfWaste + " kept=" + gMfKept);
}

IUnitTask@ DrsDecideBody(CCircuitUnit@ unit)
{
	if ((unit is null) || !unit.circuitDef.IsBuilder() || !unit.circuitDef.IsMobile())
		return null;
	if (CfHolds(unit))   // apex-patch (local) 113: the commander at the front takes no job
		return null;
	if (ChHolds(unit))   // apex-patch (local) 170: nor does one on a hunt
		return null;
	WantTestOffer(unit);
	EcoSeatStat();
	ProdBrainStat();
	gElecCallUs = 0.0;
	// A unit whose task keeps dying young re-enters every frame; 2s per
	// unit caps the global decide rate without touching legit elections
	// (a successful decide holds its task far longer than this).
	// A builder that is part-way through assembling its want set is EXEMPT: the
	// gate is there to cap re-elections, and applying it to a resumption would
	// stretch every sliced election by two seconds a step -- "delays of more
	// than a second are unacceptable" (apexearth, maketask.as).
	// ...but only a REPEATED young return waits: the first is a job that ended quickly and the hand
	// is idle now, and each young return after it doubles the wait up to that cap.
	if (!ElecPending(unit)
		&& (int(unit.id) >= 0) && (int(unit.id) < int(gLastDecideAt.length()))) {
		const int uidG = int(unit.id);
		const int since = ai.frame - gLastDecideAt[uidG];
		if (since < YoungWait(gYoungN[uidG])) {
			if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
				++Builder::gComBounce;   // a task that died within 2 s of being handed out
			++gDecBounce;
			return null;
		}
		gYoungN[uidG] = (since < RedecideFrames()) ? (gYoungN[uidG] + 1) : 0;
		gLastDecideAt[uidG] = ai.frame;
	}
	{ double _t = Perf::T0(); WorkerSeen(unit); Perf::Add("dec.worker", _t); }
	{ double _t = Perf::T0(); LedgerSweep(); Perf::Add("dec.sweep", _t); }
	{ double _t = Perf::T0(); RiskDiag(); Perf::Add("dec.riskdiag", _t); }
	// STAYING ALIVE OUTRANKS THE JOB, and it is asked BEFORE the
	// finish-what's-started return below -- a commander with progress on a
	// frame would otherwise never reach this at all, which is exactly the
	// state he dies in (apexearth, watching: "he did *nothing* to protect
	// himself").
	// HIS NEXT LIFE (comrush.as), asked only when his decision is WORK with nothing reaching him, so
	// ahead of the hurt retreat: respawned at 1 hp at home, that would hold him off it while he heals.
	// A commander that lists no effigy never asks.
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && CommRules()) {
		AIFloat3 eSite;
		CCircuitDef@ eDef = EffigyKeepAsk(unit, eSite);
		if (eDef !is null) {
			IUnitTask@ et = Requests::Take(unit, eDef, Task::BuildType::STORE, Task::Priority::HIGH,
					eSite, Requests::SAME_SITE, SQUARE_SIZE * 16.f);
			if (et !is null) {
				EffigyKeepNote(unit, eDef, eSite);
				return et;
			}
		}
	}
	{
		const double _tCs = Perf::T0();
		IUnitTask@ safe = CommanderSafety(unit);
		Perf::Add("dec.comsafe", _tCs);
		if (safe !is null)
			return safe;
	}
	{
		IUnitTask@ gw = GiftWalk(unit);
		if (gw !is null)
			return gw;
	}
	{
		IUnitTask@ exbHold = Military::ExbKeep(unit);   // apex-patch (local) 194: he is clearing a factory's exit
		if (exbHold !is null)
			return exbHold;
	}
	// SEEN THEIR AIR WITH NOTHING THAT SHOOTS UP INTERRUPTS THE JOB
	// (apexearth: "it should interrupt what we are currently doing as a
	// builder. AA coverage is cheap and easy"). The panic below only reorders
	// an election, and a builder with progress on a frame returns under this
	// and never has one. Ends the moment the first tower stands.
	bool aaEmerg = AatOn() ? AatPanic()
			: (!ProtAnyComing(PROT_AA) && (Military::AirSeenEver() > 0.f));
	const bool drsAaRaw = aaEmerg;   // apex-patch (local) 201: the emergency itself, before the claim below hands it to one builder
	if (aaEmerg) {
		const bool stale = (ai.frame - gAaClaimAt) > 20 * SECOND;
		if ((gAaClaim == int(unit.id)) || (gAaClaim < 0) || stale) {
			gAaClaim = int(unit.id);
			gAaClaimAt = ai.frame;
		} else {
			aaEmerg = false;   // someone else is already on it
		}
	} else {
		gAaClaim = -1;
	}
	// (The in-election "finish what's started" hold that lived here was
	// UNREACHABLE: MakeTaskInner returns any held BUILDER task before Decide
	// is ever called, so maketask.as's hold -- at ANY progress -- is the live
	// rule. The aaEmerg claim above stays: it serializes which FREE builder
	// answers the panic.)

	// GO BACK FOR WHAT THE STALL MADE YOU DROP. The one thing maketask.as's
	// hold cannot cover: the stall interrupt ABORTED the task, so there is no
	// held task to return and this unit arrives here free, with a frame of its
	// own standing somewhere. Nothing else asks -- the market re-prices every
	// want from scratch and the plant it left already reads as committed, so
	// the next election buys an LLT beside him instead (apexearth: "instead of
	// going back to the factory"). Below the safety rungs, and below the AA
	// panic, which is an interrupt in its own right.
	if (!aaEmerg) {
		const double _tDb = Perf::T0();
		IUnitTask@ debt = StallDebtPay(unit);
		Perf::Add("dec.stalldebt", _tDb);
		if (debt !is null)
			return debt;
	}
	CrewElectLog();
	if (!aaEmerg) {
		const double _tCe = Perf::T0();
		IUnitTask@ crewJob = CrewTake(unit);
		Perf::Add("dec.crew", _tCe);
		if (crewJob !is null)
			return crewJob;
	}
	// apex-patch (local) 218: an outpost's hand never takes the home plan table's wants
	const bool planHand = BasePlanOn() && !aaEmerg && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && (OgrAskSlot(unit) < 0);
	if (planHand && !ElecPending(unit)) {
		const double _tBp = Perf::T0();
		BasePlanStep();
		IUnitTask@ curJ = aiBuilderMgr.ReelectTask();
		if ((curJ !is null) && !curJ.IsDead() && (curJ.GetType() == Task::Type::BUILDER)) {
			Perf::Add("dec.plan", _tBp);
			return curJ;
		}
		IUnitTask@ pj = PlanDispatch(unit);
		Perf::Add("dec.plan", _tBp);
		if (pj !is null)
			return pj;
		++gBpHandOnly;
	}

	// THE SLICED ELECTION -- see the budget header above. The set is assembled a
	// few proposers at a time and Decide holds the builder at null until it is
	// whole; the finish below then runs atomically on the completed set. A
	// builder with no id we can key on (there is no such thing, but the array
	// is bounded) assembles in one call, exactly as the stack used to.
	ElecLog();
	// apex-patch (local) 201: the skips (D1-D4) -- the idle floor for a resting hand, the job in hand kept -- before an election opens
	if (DrsOn()) {
		IUnitTask@ drsSk = DrsSkip(unit, drsAaRaw);
		if (drsSk !is null)
			return drsSk;
	}
	int elecAt = ai.frame;
	bool bkwWhole = true;   // apex-patch (local) 180: false for a direct job (BkwDirect)
	array<Want@>@ wants;
	if (!ElecIdOk(unit)) {
		array<Want@> whole;
		for (int s = 0; s < ELEC_STEPS - 1; ++s)
			whole.insertLast(ProposeStep(s, unit));
		@wants = whole;
	} else {
		Elec@ st = ElecOpen(unit);
		ElecPump();   // costliest wait first, and this set is in the queue
		array<Want@> bkwW;   // apex-patch (local) 180: the direct job's wants, or empty
		const bool bkwDirect = !aaEmerg && BkwDirect(unit, st, bkwW);   // the holder of the air-panic claim takes no direct job
		if (!bkwDirect && ((st.step < ELEC_STEPS - 1) || !ElecAfford(ELEC_STEPS - 1))) {
			if (st.step < ELEC_STEPS - 1)
				++gElecPartial;
			else
				++gElecHeld;
			Perf::Note("dec.partial");
			return null;
		}
		if (bkwDirect) {
			@wants = bkwW;   // apex-patch (local) 180: the proposers just set gMexOpen / gLastSpotM themselves
			bkwWhole = false;
		} else {
			gMexOpen = st.sMexOpen;    // the finish prices against SpotM() too
			gLastSpotM = st.sSpotM;
			@wants = st.wants;
		}
		elecAt = st.startFrame;
		if (ai.frame - elecAt > gElecWorstWait)
			gElecWorstWait = ai.frame - elecAt;   // the number to read: assembly latency
		ElecDrop(int(unit.id));
		if (bkwWhole)
			++gElecDone;
	}
	++gDrsFull;   // apex-patch (local) 201: a full decision reached its finish
	gElecFinishing = bkwWhole;   // maketask.as charges the finish through ElecSpendRest; apex-patch (local) 180: not a direct job's short one, which would skew the finish estimate
	CrewNoteRun();
	// EXPOSURE IS A COST THE ASSET ITSELF PAYS. A want's return is reduced by
	// the rate at which the thing is expected to be destroyed where it would
	// stand, so an expensive structure on uninsured ground prices itself down
	// -- and either moves somewhere covered, waits for the cover to be worth
	// buying first, or stops being worth building at all. Without this the
	// two decisions are independent and a fusion can win every auction while
	// nothing on the map protects it (apexearth). Same law decide.as already
	// applies to the commander, generalized past him.
	// Protect wants are exempt from the STANDING charge: their gain is already
	// the loss they prevent, so charging them again would price a turret for
	// its own exposure twice.
	//
	// They are NOT exempt from the CONSTRUCTION charge below. A nanoframe has
	// no weapon and a sliver of its final hitpoints, so the gain above -- which
	// assumes the thing ends up standing -- is only collected if the build
	// survives. HazardAt is a loss rate over apex_exposed_loss_s, so the same
	// rate across the build's own duration is what separates a turret that
	// lands in forty seconds from one that spends minutes as a frame. This is
	// the whole difference between a 450m HLT and a 1300m Agitator, and
	// nothing priced it: measured over 54 games, 94% of the Agitators we lost
	// and 100% of the fusions died unfinished, 27% of all metal we ever lost.
	const double _tExpose = Perf::T0();
	const float lossH = ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S);
	const float frameK = ai.GetTunable("apex_frame_risk", TUNE_FRAME_RISK);
	const bool airBuilder = unit.circuitDef.IsAbleToFly();
	for (uint i = 0; i < wants.length(); ++i) {
		Want@ c = wants[i];
		if ((c is null) || (c.value <= 0.f) || (c.def is null))
			continue;
		// An eco assist's def is the frame it joins, whose own price already paid this.
		if (c.def.IsMobile() || !OnMap(c.pos) || IsAssistEco(c))
			continue;
		// A def we RETIRED ON PURPOSE is not re-bought at full price while
		// the window runs -- applied here so every buyer (plant, tech, super,
		// protect, energy) honors the same memory, not only the one proposer
		// that happened to learn it.
		if (c.kind != WK_RECLAIM) {
			const float rm = RetiredDefMul(int(c.def.id));
			if (rm < 1.f) {
				c.gain *= rm;
				c.value = (c.gain > 0.f) ? (c.gain / (c.mCost + c.tCost)) : 0.f;
				if (c.value <= 0.f)
					continue;
			}
		}
		// An unset pos is the origin, and the origin reads as maximally
		// exposed ground -- charging it would quietly suppress every want
		// that forgot to name a site.
		if ((c.pos.x < 1.f) && (c.pos.z < 1.f))
			continue;
		if (LearnedRiskOn() && ApplyLearnedRisk(c, unit))
			continue;
		const float charge = ExposeCharge(c, c.pos, airBuilder,
				Catalog::gCostM[int(unit.circuitDef.id)], lossH, frameK);
		if (charge <= 0.f)
			continue;
		c.gain -= charge;
		c.value = (c.gain > 0.f) ? (c.gain / (c.mCost + c.tCost)) : 0.f;
	}
	Perf::Add("dec.expose", _tExpose);
	{ const double _tSh = Perf::T0(); ShareOuting(unit, wants); Perf::Add("dec.share", _tSh); }
	// Highest value first; a want the executor refuses (ground taken, request
	// standing, join out of reach) falls out and the runner-up is tried --
	// a builder never idles while a positive want remains executable.
	const double _tRank = Perf::T0();
	array<Want@> ranked;
	array<Want@> bgKeepW;   // apex-patch (local) 203
	const bool esStrict = EcoSeatStrict();
	const bool pbKeepOn = ai.GetTunable("apex_due_gun_pb_keep", TUNE_DUE_GUN_PB_KEEP) > 0.f;   // apex-patch (local) 276
	array<Want@> pbKeptW;   // apex-patch (local) 276: due cannon wants the production pick would have dropped; only the 178 hoist may use them
	for (uint i = 0; i < wants.length(); ++i) {
		Want@ c = wants[i];
		if ((c is null) || (c.value <= 0.f)) {
			// apex-patch (local) 203: the elected seat's super cannon is hoisted for where it stands, not for its price (178); one the
			// exposure charge or a thin gain priced at 0 would never reach the hoist (apex-patch (local) 276: a small positive one the
			// production pick drops is kept in ranked instead, pbKeptW). It joins the list after the scoring, at a nothing of
			// a value (the zero-want skip drops it unless it is the hoisted order), for a builder that may stand at its site.
			if ((c !is null) && (c.kind == WK_SUPER) && (c.def !is null) && OnMap(c.pos) && BgOn() && RgnMine()
					&& RgnDueDef(int(c.def.id)) && !RecentlyRefused(unit, c) && (BgBuilderWhy(unit, int(c.def.id), c.pos) == "")
					&& !unit.HotRoadTo(c.pos))
				bgKeepW.insertLast(c);
			continue;
		}
		// apex-patch (local) 276: the elected seat's due cannon is not crossed off by the production pick (the count rule owes it, not its price)
		if (pbKeepOn && (c.kind == WK_SUPER) && (c.def !is null) && RgnMine() && RgnDueDef(int(c.def.id))) {
			pbKeptW.insertLast(c);
		} else if (ProdBrainDrops(c))
			continue;
		if (planHand && !BbFree(c.kind))
			continue;
		if (esStrict && !EcoSeatKeeps(c)) {
			EcoSeatRefuse(c);
			continue;
		}
		if (RecentlyRefused(unit, c)) {
			++gRefDropped;
			if (ai.frame >= gNextRefLog) {
				gNextRefLog = ai.frame + 30 * SECOND;
				AiLog("apex: refused-memo t=" + ai.teamId + " " + unit.circuitDef.GetName()
					+ " #" + unit.id + " drops " + KindName(c.kind) + ":"
					+ ((c.def is null) ? "-" : c.def.GetName())
					+ " at=" + int(c.pos.x) + "," + int(c.pos.z)
					+ " dropped=" + gRefDropped);
			}
			continue;
		}
		{
			const float pm = PersWantMul(c);
			c.value *= pm;
			c.persMul = pm;
		}
		LandApply(c);
		uint at = 0;
		while ((at < ranked.length()) && (ranked[at].value >= c.value))
			++at;
		ranked.insertAt(at, c);
	}
	Perf::Add("dec.rank", _tRank);
	VScaleNote(ranked);
	OppTimeReprice(unit, ranked);
	NnScore(unit, ranked);
	MexTiltCap(ranked);
	WalkForgoneStat(unit, ranked);
	NnTechNote(ranked);
	T2EcoNoteOffer(unit, ranked);
	LabNanoNoteRanked(ranked);
	for (uint bgKi = 0; bgKi < bgKeepW.length(); ++bgKi) {   // apex-patch (local) 203: past NnScore, which would give it the list's mean
		bgKeepW[bgKi].value = 0.000001f;
		ranked.insertLast(bgKeepW[bgKi]);
	}
	const double _tNeed = Perf::T0();
	// HOW MUCH CHOICE A HAND ACTUALLY HAS. 22% of decided metal is spent on a
	// want with no rival, and a price cannot steer a decision with nothing to
	// steer towards -- so count the offers, not just the winner.
	++gOfferN;
	if (ranked.length() <= 1) {
		++gOffer1;
		if (ranked.length() == 1)
			gOffer1Kind[CategoryOf(ranked[0].kind)] += 1;
	}
	gOfferSum += int(ranked.length());
	if (ai.frame >= gNextOfferLog) {
		gNextOfferLog = ai.frame + 60 * SECOND;
		string mix = "";
		for (uint ci = 0; ci < gOffer1Kind.length(); ++ci) {
			if (gOffer1Kind[ci] > 0)
				mix += " " + CatName(int(ci)) + "=" + gOffer1Kind[ci];
		}
		AiLog(Factory::T() + "apex: offers elections=" + gOfferN
			+ " alone=" + gOffer1
			+ " mean=" + formatFloat(float(gOfferSum) / float((gOfferN > 0) ? gOfferN : 1), "", 0, 2)
			+ " |" + mix);
	}
	if (ranked.length() > 0)
		DefRoleLog();
	// THE ETA LAYER. Shadow-logs always; re-ranks the economic categories only
	// while apex_eta is on. Above the panics on purpose -- those are safety and
	// keep their hoist; this only decides which economy want represents its
	// category in the draw below.
	{
		const double _tEta = Perf::T0();
		EtaLog(ranked, unit);
		Perf::Add("dec.eta", _tEta);
	}
	// THEIR AIR WITH NOTHING THAT SHOOTS UP IS AN EMERGENCY, NOT A BID.
	// apexearth: "when enemy starts bombing us and we have 0 AA I expect the
	// very next thing we build to be AA" -- and, later, not to wait for the
	// bombing: seeing their air is the trigger. While it holds, the airdef
	// want skips the lottery rather than taking a proportional share of it.
	// It stops the instant the first tower stands.
	Perf::Add("dec.need", _tNeed);
	const double _tPanic = Perf::T0();
	bool aaPanic = false;
	// What put ranked[0] there -- logged on the decide line, because a hoist
	// and a draw look identical from outside and were read as a broken draw.
	BoardNote(ranked);
	BoardLog();
	string why = "draw";
	array<Want@> bdhSnap;
	if (Brain::BudgetHoldOn())
		bdhSnap = ranked;
	// the wants the ecodef switches sent to the draw instead of hoisting
	Want@ edDj = null;
	Want@ edCov = null;
	Want@ edBf = null;
	bool edFieldDraw = false;
	int edBfSlot = -1;
	EcoDefLog();
	// A WALLED-IN UNIT CAN REACH NOTHING BUT ITS WALL. The pen reclaim
	// held v=143-148 and still lost the commander's election to the stall
	// hoist twice and to the draw once (gate, Frozen Ford s5): two minutes
	// in the pocket with the cure priced and waiting.
	const Id penWall = Military::PenWallOf(unit.id);
	if (penWall != 0) {
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			if ((ranked[ri].kind != WK_RECLAIM) || (ranked[ri].target is null)
					|| (ranked[ri].target.id != penWall))
				continue;
			if (ri > 0) {
				Want@ pw = ranked[ri];
				ranked.removeAt(ri);
				ranked.insertAt(0, pw);
			}
			aaPanic = true;
			why = "penned";
			break;
		}
	}
	if (aaEmerg) {
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			if (ranked[ri].kind != WK_AIRDEF)
				continue;
			if (ri > 0) {
				Want@ aa = ranked[ri];
				ranked.removeAt(ri);
				ranked.insertAt(0, aa);
			}
			aaPanic = true;
			why = "aa";
			if (ai.frame >= gNextAaPanicLog) {
				gNextAaPanicLog = ai.frame + 15 * SECOND;
				AiLog("apex: AA PANIC -- seen "
					+ formatFloat(Military::AirSeenEver(), "", 0, 0)
					+ " metal of enemy air with zero AA standing; "
					+ ((ranked[0].def is null) ? "?" : ranked[0].def.GetName())
					+ " jumps the queue");
			}
			break;
		}
	}
	// A HOME WITH NOTHING DEFENDING IT IS ALSO AN EMERGENCY (apexearth: "I'd
	// also argue a home base with 0 defense on a small 1v1 map vs barb ai is an
	// emergency"). Same shape as the AA panic: both halves measured -- we own
	// zero ground defence AND something is actually killing our structures --
	// so it cannot fire on a hunch and it ends the moment the first tower
	// stands. Ranked ahead of the lottery rather than given a share of it.
	// ...and ONE CLAIMANT AT A TIME, exactly like the AA claim above it: with
	// every electing builder hoisted, a stuck builder re-bought the tower each
	// re-election and each new task killed the last -- 117 armguard tasks, 115
	// same-frame aborts, 2 built, in one watched 8v8.
	bool defClaimOk = true;
	// One read for both halves: the claim and the hoist below asked the
	// identical question, and LossRateAt is a risk-field read, not a field
	// access -- it was taken twice per election, three times when it fired.
	float homeLoss = 0.f;
	bool defEmerg = false;
	if (!aaPanic) {
		// The sensor is the whole field (LossRateAt(home) misses outlying
		// mexes); the exit is the first tower, standing or ordered. "Below
		// DefenceTarget" as the exit is never reached while the economy
		// grows, so the hoist ran all game buying v=0.00 towers -- the
		// shortfall is the priced market's job, and the loss field already
		// prices it at the sites that are dying.
		homeLoss = BleedM();
		defEmerg = (homeLoss > 0.f)
				&& (DefenceValue() <= 0.f) && (DefenceInFlightM() <= 0.f);
	}
	if (defEmerg) {
		const bool dStale = (ai.frame - gDefClaimAt) > 20 * SECOND;
		if ((gDefClaim == int(unit.id)) || (gDefClaim < 0) || dStale) {
			gDefClaim = int(unit.id);
			gDefClaimAt = ai.frame;
		} else {
			defClaimOk = false;
		}
	} else {
		gDefClaim = -1;
	}
	if (defEmerg && defClaimOk) {
		// a dome is the answer to shells, which no tower stops; the list's own ranking picks between them
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			if ((ranked[ri].kind != WK_PROTECT) && !((ranked[ri].kind == WK_SENSE) && (ranked[ri].spotId == PROT_SHIELD)))
				continue;
			if (ri > 0) {
				Want@ dw = ranked[ri];
				ranked.removeAt(ri);
				ranked.insertAt(0, dw);
			}
			aaPanic = true;   // reuse the skip-the-lottery flag
			why = "defpanic";
			if (ai.frame >= gNextDefPanicLog) {
				gNextDefPanicLog = ai.frame + 15 * SECOND;
				AiLog("apex: DEF PANIC -- losing "
					+ formatFloat(homeLoss, "", 0, 2)
					+ " m/s of our own structures with zero defence standing or ordered; "
					+ ((ranked[0].def is null) ? "?" : ranked[0].def.GetName())
					+ " jumps the queue");
			}
			break;
		}
	}
	// A HARD E-STALL IS NOT A LOTTERY (apexearth: "if we are e-stalling...
	// MAKE A BASIC SOLAR. There's no question about it"). The stall interrupt
	// aborts a builder on the strength of a dry-run that says his top want is
	// energy -- and then the roulette re-rolled the freed builder onto
	// whatever else held a ticket: measured, a commander pulled off a
	// nearly-finished mex walk who then bought an armllt at home six times in
	// a row while the stall kept re-interrupting him (the tower is not an
	// ENERGY task, so it was never exempt). Mid-HARD-stall the energy want
	// takes the election outright; the roulette resumes when the bank does.
	//
	// ONE SOLAR ANSWERS "MAKE A BASIC SOLAR". With a generator already on
	// the way the question is answered, and hoisting every further builder
	// onto the same site adds hands to a job that is waiting on metal, not
	// on lathes: measured, 14 of 17 opening elections were this hoist, all of
	// them joining one solar, while three mexes stood without a gun. Energy
	// keeps its ticket in the draw below like anything else.
	// ...AND ALWAYS FOR A BUILDER THE INTERRUPT JUST FREED: it was taken off a
	// standing frame on the promise of this answer, so handing it back to the
	// draw makes the abort pure loss.
	const bool owedE = StallFreedOwed(unit);
	// ONE SOLAR USED TO CALL OFF THE EMERGENCY. The gate was
	// `EMakeInFlight() <= 0`, and EMakeInFlight is energy-per-second on the way,
	// not a count -- so the instant ONE builder started a 20 e/s solar the hoist
	// switched off for every other builder, and they all went back to mexes
	// while the stall continued. apexearth, watching Supreme Isthmus 2026-09-08:
	// "I just see a lot of e-stalling and only 1 con is making any effort to fix
	// that. All it'd take to 3-4x our energy growth would be the commander
	// focusing on improving that situation for a few minutes."
	//
	// Measured in that game at minute 6: income 226 e/s against a pull of 313,
	// bank 25 of 1500, and the builders held 17 mex tasks against 7 energy ones
	// -- and a mex makes the stall WORSE, because it costs energy to build and
	// then adds metal income that needs energy to spend.
	//
	// Keep hoisting while what is ORDERED still does not cover the deficit, and
	// stop by itself when it does: the deficit itself, so the hoist fires for every
	// builder, not only the ones the interrupt had freed.
	// The interrupt's own bar ("above 400 we probably don't need it"): one
	// bar for both by-fiat answers to a stall.
	// ...except with the metal bank full: then the stall is not a transient
	// in the pull, it is income being thrown away (apexearth, watching:
	// "overflowing metal like crazy... we should just have loads of guys
	// making solars").
	// No income bar: the deficit is the fleet's ask against what we make,
	// and it was 1,950 e/s at 773 e/s of income with the hoist switched off
	// by the 400 bar while the metal bank sat full for twelve minutes
	// (Isthmus seed 13, 2026-09-08). Above the bar the market's energy price
	// lost 6 draws in 12 minutes to 37 radars and 36 mexes.
	const bool hoistWorth = true;
	if (!aaPanic && hoistWorth && HardEStall() && ((EnergyDeficitNowE() > 0.f) || owedE)
		) {
		// WHAT IS ORDERED COVERS IT ONCE FED: then the stall wants hands on
		// the crawling frame, not another frame beside it. Watched on Comet
		// Catcher (2026-09-15): the hoist put up a second and a third fusion
		// while the first crawled, and all three then starved on one moho.
		const bool ordered = (EnergyDeficitNowE() - EMakeOrderedE() <= 0.f);
		// A stall wants energy SOON: the generator that delivers fastest, never one that cannot
		// stand within the payback horizon (his 10-15: a T2 con sent to a 9-minute AFUS at v=0.00
		// on 23 m/s, over a 132-value want).
		int fastE = -1;
		float fastRate = 0.f;
		if (!ordered) {
			const float hz = (PayH() > 1.f) ? PayH() : 900.f;
			for (uint rj = 0; rj < ranked.length(); ++rj) {
				if (ranked[rj].kind != WK_ENERGY)
					continue;
				const float s = ranked[rj].walkSec + ranked[rj].buildSec;
				if ((s <= 0.f) || (s > hz))
					continue;
				const float rate = ranked[rj].gain / s;
				if (rate > fastRate) {
					fastRate = rate;
					fastE = int(rj);
				}
			}
		}
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			if (ordered) {
				if (ranked[ri].kind != WK_ASSIST)
					continue;
			} else if (int(ri) != fastE) {
				// "MAKE A BASIC SOLAR" -- not a 900-metal geothermal
				// (watched on Altored: the hoist sent the opening's cons to
				// the vents while the mexes stood unclaimed).
				continue;
			}
			if (ri > 0) {
				Want@ ew = ranked[ri];
				ranked.removeAt(ri);
				ranked.insertAt(0, ew);
			}
			aaPanic = true;   // reuse the skip-the-lottery flag
			why = ordered ? "estall-hands" : "estall";
			StallFreedClear(unit);
			break;
		}
	}
	if ((why != "estall") && (ai.frame >= gNextHoistLog) && aiEconomyMgr.isEnergyEmpty) {
		gNextHoistLog = ai.frame + 15 * SECOND;
		AiLog("apex: nohoist t=" + ai.teamId + " " + unit.circuitDef.GetName()
			+ " aa=" + (aaPanic ? 1 : 0) + " worth=" + (hoistWorth ? 1 : 0)
			+ " hard=" + (HardEStall() ? 1 : 0)
			+ " deficit=" + int(EnergyDeficitE())
			+ " mFull=" + (aiEconomyMgr.isMetalFull ? 1 : 0)
			+ " eInc=" + int(Eco::EInc())
			+ " ranked=" + ranked.length());
	}
	// AFFORDABILITY IS THE WHOLE TEST FOR A STRATEGIC BUILD. apexearth: "it is
	// more of a 'if I can afford this, I'll insert it as a want so we make
	// one'." A gantry or a silo returns destruction rather than metal/s, so it
	// can never out-price a mex per metal and a proportional ticket would draw
	// it once a game at best -- which is the state he is reporting. Its own
	// proposer already refuses unless the economy makes the whole bill inside
	// apex_super_afford_s, only one strategic frame stands at a time, and the
	// counts rise with income, so what this skips is the lottery, not a budget.
	// No converter hoist: tried 2026-09-16 and measured worse (commit
	// 28504349) -- the price wins the draw once the ladder's ticket is its
	// own (eta.as EtaEcoWeight). The flag stays so the chain below reads.
	const bool convertPush = false;
	bool superPush = false;
	const bool upOwed = !aaPanic && UpgradeOwed(unit, ranked);
	// apex-patch (local) 108f: the heavy first -- a hand that could build an owed heavy at a pressed front is offered no
	// super (his 2026-12-11: "APEX bots are building LRPCs before building heavy T2 static defense").
	if (!aaPanic && HfSuperHold(unit)) {
		for (uint hsI = 0; hsI < ranked.length(); ) {
			if ((ranked[hsI].kind == WK_SUPER) && (ranked[hsI].spotId != SC_ANTINUKE) && (ranked[hsI].spotId != SC_SPEND)
				&& !((ranked[hsI].spotId == SC_GANTRY) && TeamGantIsHost() && GantFirstHold()))   // 140
				ranked.removeAt(hsI);
			else
				++hsI;
		}
	}
	// apex-patch (local) 140: while the team holds for its first gantry, no second advanced plant (teamgant.as)
	// ...and no LRPC, silo or insurance anti-nuke, whatever path offered them (review 140)
	// 177: the plants wait for our own gantry too; the other classes only for the team's
	if (!aaPanic && AdvPlantHold()) {
		const bool gfhTeam = GantFirstHold();
		for (uint gfhI = 0; gfhI < ranked.length(); ) {
			const int gfhK = ranked[gfhI].kind;
			const int gfhSc = ranked[gfhI].spotId;
			const bool gfhCls = gfhTeam && (gfhK == WK_SUPER) && ((gfhSc == SC_LRPC) || (gfhSc == SC_SILO)
				|| ((gfhSc == SC_ANTINUKE) && !AntiThreatKnown(gfhSc)));
			const bool gfhAdv = ((gfhK == WK_PLANT) || (gfhK == WK_TECH) || (gfhK == WK_SUPER)) && (ranked[gfhI].def !is null)
				&& GfhAdvPlant(int(ranked[gfhI].def.id)) && (GfhOwnAdv() >= 1);
			if ((gfhCls || gfhAdv) && (ranked[gfhI].def !is null)) {
				GfhNoteHeld((gfhAdv ? "adv:" : (SuperName(gfhSc) + ":")) + ranked[gfhI].def.GetName());
				ranked.removeAt(gfhI);
			} else
				++gfhI;
		}
	}
	// apex-patch (local) 141: an Isthmus sea seat starts no T2 or T3 plant (gantry included) before its first yard is
	// ordered (his 12-19: t5 put 3,865 metal into a T2 lab at 6.0 min with no yard). Assists are not touched.
	if (!aaPanic && IsthYardHold()) {
		int iyhN = 0;
		for (uint iyhI = 0; iyhI < ranked.length(); ) {
			const int iyhK = ranked[iyhI].kind;
			if (((iyhK == WK_PLANT) || (iyhK == WK_TECH) || (iyhK == WK_SUPER)) && (ranked[iyhI].def !is null)
				&& (GfhAdvPlant(int(ranked[iyhI].def.id)) || IsGantryDef(int(ranked[iyhI].def.id)))
				// review 141: a sea seat that hosts the team gantry still builds it (140 caps the team's wait at 240 s)
				&& !(IsGantryDef(int(ranked[iyhI].def.id)) && TeamGantIsHost()))
			{
				ranked.removeAt(iyhI);
				++iyhN;
			} else
				++iyhI;
		}
		if (iyhN > 0)
			IsthYardHoldNote(iyhN);
	}
	if (!aaPanic && !convertPush && (ai.GetTunable("apex_super_push", TUNE_SUPER_PUSH) > 0.f)) {
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			if (ranked[ri].kind != WK_SUPER)
				continue;
			if (!SuperPushable(ranked[ri].def))
				continue;
			if (upOwed && !T2EcoSuperGuards(ranked[ri].def)) {
				T2EcoNoteYield();
				continue;
			}
			if (ri > 0) {
				Want@ sw = ranked[ri];
				ranked.removeAt(ri);
				ranked.insertAt(0, sw);
			}
			superPush = true;
			why = "super";
			AiLog("apex: super-push t=" + ai.teamId + " "
				+ SuperName(ranked[0].spotId) + ":"
				+ ((ranked[0].def is null) ? "?" : ranked[0].def.GetName())
				+ " by " + unit.circuitDef.GetName() + " #" + unit.id);
			break;
		}
	}
	// apex-patch (local) 140: the host commits to the team's gantry while the team holds for it. Unlike the super-push
	// it does not yield to an owed T2 eco upgrade: the hold is capped, and the gantry is what the team is waiting on.
	if (!aaPanic && !superPush && TeamGantIsHost() && GantFirstHold()) {
		for (uint gfpI = 0; gfpI < ranked.length(); ++gfpI) {
			if ((ranked[gfpI].kind != WK_SUPER) || (ranked[gfpI].spotId != SC_GANTRY))
				continue;
			if (gfpI > 0) {
				Want@ gfpW = ranked[gfpI];
				ranked.removeAt(gfpI);
				ranked.insertAt(0, gfpW);
			}
			superPush = true;
			why = "gantfirst";
			if (ai.frame >= gGfhPushAt) {
				gGfhPushAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: gant-first t=" + ai.teamId + " push gantry:"
					+ ((ranked[0].def is null) ? "?" : ranked[0].def.GetName())
					+ " by=" + unit.circuitDef.GetName() + " #" + unit.id);
			}
			break;
		}
	}
	// apex-patch (local) 150: a seat's own first gantry, once the team gantry stands (teamgant.as OwnT3Eligible)
	if (!aaPanic && !superPush && OwnT3Eligible() && OwnT3Hoistable()) {
		bool ot3Found = false;
		for (uint ot3I = 0; ot3I < ranked.length(); ++ot3I) {
			if ((ranked[ot3I].kind != WK_SUPER) || (ranked[ot3I].spotId != SC_GANTRY) || (ranked[ot3I].def is null))
				continue;
			if (ot3I > 0) {
				Want@ ot3W = ranked[ot3I];
				ranked.removeAt(ot3I);
				ranked.insertAt(0, ot3W);
			}
			superPush = true;
			why = "ownt3";
			gOt3At = ai.frame + 2 * MINUTE;
			ot3Found = true;
			AiLog(Factory::T() + "apex: own-t3 t=" + ai.teamId + " def=" + ranked[0].def.GetName() + " why=ownt3 by="
				+ unit.circuitDef.GetName() + " #" + unit.id);
			break;
		}
		if (!ot3Found && (ai.frame >= gOt3LogAt)) {
			gOt3LogAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: own-t3 t=" + ai.teamId + " def=- why=wait gantry=" + gGantryWhy);
		}
	}
	// apex-patch (local) 186: a builder able to build the owed anti-nuke plant takes it ahead of its other jobs, as 177 does the gantry
	// (want_plant.as AnPlantOwed returns it only while no teammate can supply and it has not given up)
	if (!aaPanic && !superPush && MobAnSupplyOn() && (gApTarget > 0) && (gApStep != "con") && (ai.frame - gApOwedAt <= 15 * SECOND)) {
		for (uint anhI = 0; anhI < ranked.length(); ++anhI) {
			if ((ranked[anhI].kind != WK_PLANT) || (ranked[anhI].def is null) || (int(ranked[anhI].def.id) != gApTarget))
				continue;
			if (anhI > 0) {
				Want@ anhW = ranked[anhI];
				ranked.removeAt(anhI);
				ranked.insertAt(0, anhW);
			}
			superPush = true;
			why = "anplant";
			if (ai.frame >= gNspHoistLogAt) {
				gNspHoistLogAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: plant-an-first t=" + ai.teamId + " hoist def=" + ranked[0].def.GetName() + " by=" + unit.circuitDef.GetName() + " #" + unit.id);
			}
			break;
		}
	}
	// apex-patch (local) 182: the spend mandate's plant is taken, not priced against the rest (want_super.as, FwdOn)
	if (!aaPanic && !superPush && FwdOn()) {
		for (uint fwdRi = 0; fwdRi < ranked.length(); ++fwdRi) {
			if ((ranked[fwdRi].kind != WK_SUPER) || (ranked[fwdRi].spotId != SC_SPEND) || (ranked[fwdRi].def is null))
				continue;
			if (fwdRi > 0) {
				Want@ fwdHoistW = ranked[fwdRi];
				ranked.removeAt(fwdRi);
				ranked.insertAt(0, fwdHoistW);
			}
			superPush = true;
			why = "fwdplant";
			break;
		}
	}
	// apex-patch (local) 178: the elected seat orders the team's super cannon (biggun.as). Not pushable on its own: its bill
	// is far past the super budget
	if (!aaPanic && !superPush && RgnMine()) {
		for (uint rgnI = 0; rgnI < ranked.length(); ++rgnI) {
			if ((ranked[rgnI].kind != WK_SUPER) || (ranked[rgnI].def is null) || !RgnDueDef(int(ranked[rgnI].def.id)))   // apex-patch (local) 266: the due kind
				continue;
			// apex-patch (local) 203: a builder that may not stand at the site leaves the order to the next one
			if (BgOn()) {
				const string rgnNo = BgBuilderWhy(unit, int(ranked[rgnI].def.id), ranked[rgnI].pos);
				if (rgnNo != "") {
					BgSiteLog(int(ranked[rgnI].def.id), ranked[rgnI].pos, rgnNo);
					continue;
				}
			}
			if (rgnI > 0) {
				Want@ rgnW = ranked[rgnI];
				ranked.removeAt(rgnI);
				ranked.insertAt(0, rgnW);
			}
			superPush = true;
			why = "biggun";
			for (uint pbCi = 0; pbCi < pbKeptW.length(); ++pbCi) {   // apex-patch (local) 276: an order the hoist took that the production pick would have dropped
				if (pbKeptW[pbCi] is ranked[0]) {
					++gRgnPbKeep;
					break;
				}
			}
			if (!BgOn()) {   // apex-patch (local) 203: with apex_big_guns the hold and the line come when the order is taken (below)
				RgnOrdered();
				AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " order " + ranked[0].def.GetName() + " at="
					+ int(ranked[0].pos.x) + "," + int(ranked[0].pos.z) + " by=" + unit.circuitDef.GetName() + " #" + unit.id);
			}
			break;
		}
	}
	// apex-patch (local) 276: a due cannon the hoist did not take (not elected, no site, an earlier push) is not an ordinary want: pre-276 it
	// was not on the list at all, so it leaves ranked and the budget-hold snapshot here
	if ((why != "biggun") && (pbKeptW.length() > 0)) {
		for (uint pbRi = 0; pbRi < pbKeptW.length(); ++pbRi) {
			for (uint pbRj = 0; pbRj < ranked.length(); ++pbRj) {
				if (ranked[pbRj] is pbKeptW[pbRi]) {
					ranked.removeAt(pbRj);
					break;
				}
			}
			for (uint pbSj = 0; pbSj < bdhSnap.length(); ++pbSj) {
				if (bdhSnap[pbSj] is pbKeptW[pbRi]) {
					bdhSnap.removeAt(pbSj);
					break;
				}
			}
		}
	}
	// COVER WHAT YOU JUST BUILT. A constructor that has just finished a mex is
	// standing on the one piece of ground whose tower costs no walk at all, and
	// the draw below would still send it somewhere else half the time. Every
	// condition here has to hold: the want is ground defence, its site is a mex
	// of ours, that mex is still under the cover floor, and the builder is
	// already within the tower's own reach of it. So this cannot pull defence
	// forward in general -- it closes exactly the gap between building a thing
	// and protecting it.
	bool coverPush = false;
	// An open extractor on the list comes before a forced gun (coverall,
	// basefront, cover, defjoin below); with no mex on offer they fire as
	// before -- only while the expansion head pushes past the rule (econet.as, v > 1).
	bool mexOnList = false;
	for (uint ri = 0; (gMexMul > 1.f) && (ri < ranked.length()) && !mexOnList; ++ri)
		mexOnList = (ranked[ri].kind == WK_MEX);
	// ...ONCE A PLANT EXISTS. Before the lab the jump put a light tower
	// ahead of the factory (mex, mex, mex, tower, solar, lab -- and in one
	// game tower after tower with no factory in 17 minutes). His order:
	// "mexes/energy -> T1 lab -> more energy -> 1 or 2 turrets to guard";
	// the commander's first-gun rule below covers the lab the moment it is
	// ordered.
	// The job a self-gun was put up beside comes next, or the gun guards nothing.
	if (!aaPanic && !superPush && !convertPush && !coverPush && (gComStayUntil > ai.frame)
		&& unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
	{
		for (uint si = 0; si < ranked.length(); ++si) {
			if ((ranked[si].kind == gComStayKind) && (ranked[si].pos.distance2D(gComStayPos) < 150.f)) {
				Want@ sw = ranked[si];
				ranked.removeAt(si);
				ranked.insertAt(0, sw);
				why = "comstay";
				coverPush = true;
				gComStayUntil = 0;
				break;
			}
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush) {   // apex-patch (local) 123: Isthmus sea seat
		Want@ isW = IsSeaWant(unit);
		if (isW !is null) {
			ranked.insertAt(0, isW);
			why = (isW.kind == WK_PLANT) ? "isthsea" : "isthnano";
			coverPush = true;
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush) {   // apex-patch (local) 198: Isthmus sea seat beach defences
		Want@ isbW = IsbWant(unit);
		if (isbW !is null) {
			ranked.insertAt(0, isbW);
			why = "isthbeach";
			coverPush = true;
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush) {   // apex-patch (local) 126: Isthmus island outposts
		Want@ ilW = IlWant(unit);
		if (ilW !is null) {
			ranked.insertAt(0, ilW);
			why = "isthisle";
			coverPush = true;
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush) {   // apex-patch (local) 228: Isthmus plateaus claimed by the owner's air constructor
		Want@ iplW = IplWant(unit);
		if (iplW !is null) {
			ranked.insertAt(0, iplW);
			why = "isthplat";
			coverPush = true;
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush) {   // apex-patch (local) 132: Isthmus land seats enter the seas
		Want@ sjW = SjWant(unit);
		if (sjW !is null) {
			ranked.insertAt(0, sjW);
			why = "isthjoin";
			coverPush = true;
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush) {   // apex-patch (local) 113: his tower facing them
		Want@ clW = CfLltWant(unit);
		if (clW !is null) {
			ranked.insertAt(0, clW);
			why = "comllt";
			coverPush = true;
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush) {
		Want@ sg = ComSelfGun(unit);
		if (sg !is null) {
			if ((ranked.length() > 0) && (ranked[0].kind == WK_MEX)
				&& (ranked[0].pos.distance2D(unit.GetPos(ai.frame)) < 2.f * Brain::LightTowerRange()))
			{
				gComStayKind = ranked[0].kind;
				gComStayPos = ranked[0].pos;
				gComStayUntil = ai.frame + 90 * SECOND;
			}
			ranked.insertAt(0, sg);
			why = "comself";
			coverPush = true;
		}
	}
	// Ahead of the gun hoists, the roles and the draw: coverPush is the flag that skips them.
	if (!aaPanic && !superPush && !convertPush && !coverPush && UpgradeHandHold(unit, ranked)) {
		why = "uphand";
		coverPush = true;
	}
	// EVERY EXTRACTOR HAS A GUN IN REACH (apexearth 2026-10-02: "make sure each
	// one has some level of coverage ... as long as there's one covering at
	// least every mex"). The push below only fires for a hand already standing
	// at the mex with a defence want in its list; this one sends the hand to
	// the nearest gunless extractor. One gun may cover several.
	// Not the growing eco seat: it builds no defence while it grows (his
	// 2026-09-13), and the raid valve ends the growth when it is not safe.
	// ...ONLY WHILE THEY ARE KILLING THEM (his 2026-10-03); otherwise a gun is bought
	// when the valuation says it is worth more than the next claim.
	// The first gate that refused is counted (apex: coverall-gate).
	int covGate = CG_PICK;
	if (aaPanic || superPush || convertPush || coverPush)
		covGate = CG_PUSH;
	else if (mexOnList) {
		covGate = CG_PUSH;
		++gDefYieldMex;
	}
	else if (EcoRoleGrowing())
		covGate = CG_GROW;
	else if (MexLossShare() < ai.GetTunable("apex_mex_loss_cover", TUNE_MEX_LOSS_COVER) / gMexgMul)
		covGate = CG_LOSS;
	else if (!PlantFramed())
		covGate = CG_FRAMED;
	if (covGate == CG_PICK)
	{
		CCircuitDef@ light = SideDef3("armllt", "corllt", "leglht");
		const AIFloat3 uAt = unit.GetPos(ai.frame);
		AIFloat3 gap;
		if ((light is null) || (Catalog::BuildsOf(int(unit.circuitDef.id)).find(int(light.id)) < 0))
			covGate = CG_LIGHT;
		else if (!CoverGapNear(uAt, gap, unit, light))
			covGate = CG_NOGAP;
		else if (CrewSplitOn() && FieldSite(gap) && !CrewIsField(unit))
			covGate = CG_CREW;
		else if (MexHasCover(gap, Brain::LightTowerRange()))
			covGate = CG_COVERED;
		if (covGate == CG_PICK)
		{
			const int ld = int(light.id);
			const float bill = Catalog::gCostM[ld] + Catalog::gCostE[ld] * EPriceCostAt(30.f, Catalog::gCostE[ld]);
			const float pushCap = EcoPowerM() * ai.GetTunable("apex_cover_push_s", TUNE_COVER_PUSH_S);
			// ...AND THE ENERGY IS IN THE BANK (apexearth 2026-10-03: "we make our
			// first factory, then a metal extractor, and then a light laser
			// turret, but we always run out of energy"; the 680 E gun went down
			// at 0.8-2 min with the bank at 22/1200). His order is energy, lab,
			// more energy, then the turrets.
			const bool eBank = Eco::ECur() >= Catalog::gCostE[ld];
			const bool eStall = HardEStall() || aiEconomyMgr.isEnergyStalling;
			const bool eReady = eBank && !eStall;
			CovGateEnergy(bill > pushCap, !eBank, eStall);
			if (bill > pushCap)
				covGate = CG_BILL;
			else if (!eReady)
				covGate = CG_ENERGY;
			if ((bill <= pushCap) && eReady) {
				const AIFloat3 site = CoverAllSite(gap);
				Want@ cw = Want();
				cw.kind = WK_PROTECT;
				cw.spotId = PROT_DEF;
				@cw.def = light;
				cw.pos = site;
				cw.posted = true;
				const float spd = Catalog::gSpeed[int(unit.circuitDef.id)];
				const bool covCut = !CoverPricedOn() && TeamObsCut(cw);
				if (covCut)
					++gTobCovPriced;
				const bool covPriced = CoverPricedOn() || covCut;
				const float covG = covPriced ? EdDefGainNow(ld) : 1.f;
				ValueOf(ld, covG, (spd > 1.f) ? (uAt.distance2D(site) / spd) : 30.f,
						Catalog::gBuildPower[int(unit.circuitDef.id)], cw, !covPriced);
				if (covPriced) {
					if (covG > 0.f) {
						EdInsertByValue(ranked, cw);
						@edCov = cw;
						++gEdCovOffer;
					} else {
						++gEdCovNoPrice;
					}
				} else {
					ranked.insertAt(0, cw);
					++gCovPicked;
					why = "coverall";
					coverPush = true;
				}
			}
		}
	}
	CovGateNote(covGate);
	// THE BASE'S OWN FRONT (his 2026-10-04): while they are coming, medium and
	// heavy lasers on the open base-edge slots facing them -- as many as the enemy
	// army we have seen takes to stop (apex_def_trade) -- built by hands at home.
	// apex-patch (local) 108: the front's heavy gun, then its screen of light T2 towers -- a floor for the team's front.
	if (!aaPanic && !superPush && !convertPush && !coverPush && !mexOnList && PlantFramed() && HfOn()) {   // review 108
		HfRefresh();
		if (gHfFrontOk) {
			CCircuitDef@ hfGun = null;
			AIFloat3 hfAt;
			bool hfHeavy = false;
			string hfWhy = "";   // 108c: which test refused, for the log
			// 108c/d: up to the horizon of economic power (longer while pressed); energy income over it covers the
			// gun's energy; no hard stall
			const float hfHorizon = gHfPressed
					? ai.GetTunable("apex_hfront_afford_pressed_s", TUNE_HFRONT_AFFORD_PRESSED_S)
					: ai.GetTunable("apex_hfront_afford_s", TUNE_HFRONT_AFFORD_S);
			const float hfCap = EcoPowerM() * hfHorizon;
			const float hfEFlow = Eco::EInc() * hfHorizon;
			if (HfHave() < HfWant()) {
				CCircuitDef@ hfH = HfPick(unit, true);
				if (hfH !is null) {
					const int hfHd = int(hfH.id);
					if (Catalog::gCostM[hfHd] > hfCap)
						{ hfWhy = "cap:" + int(Catalog::gCostM[hfHd]) + ">" + int(hfCap); gHfPoorAt = ai.frame; }
					else if ((HfOrdCount(true, 15 * SECOND) > 0) || (ai.frame - gHfTryAt < 10 * SECOND))   // 108 + review 108f: a refused try waits 10 s
						hfWhy = "gap";
					else if (hfEFlow < Catalog::gCostE[hfHd])
						{ hfWhy = "energy:" + int(hfEFlow) + "<" + int(Catalog::gCostE[hfHd]); gHfPoorAt = ai.frame; }
					else if (HardEStall())
						{ hfWhy = "estall"; gHfPoorAt = ai.frame; }
					else {
						// apex-patch (local) 119: the slot is pinned and screened first; the heavy once its screens stand
						CCircuitDef@ hpsS = HfPick(unit, false);
						const int hpsStep = HfPreScreen(hfHd, hpsS, hfAt);   // 118: the def, for the marks
						if (hpsStep < 0)
							hfWhy = "noslot";
						else if (hpsStep == 0) {
							@hfGun = hfH;
							hfHeavy = true;
						} else if ((hpsStep == 1) && (hpsS !is null) && (Catalog::gCostM[int(hpsS.id)] <= hfCap)
								&& (hfEFlow >= Catalog::gCostE[int(hpsS.id)]))
							@hfGun = hpsS;   // a heavyscreen want: booked by HfNoteOrder as a screen
						else
							hfWhy = "prescreen-wait";
					}
				}
			}
			if ((hfGun is null) && (HfHave() >= HfWant())) {
				CCircuitDef@ hfS = HfPick(unit, false);
				if ((hfS !is null) && !HardEStall() && (Catalog::gCostM[int(hfS.id)] <= hfCap)
					&& (hfEFlow >= Catalog::gCostE[int(hfS.id)]) && HfScreenSpot(hfAt, int(hfS.id)))   // 108d: as the heavy; 118: def
					@hfGun = hfS;
			}
			if (hfGun !is null) {
				const int hfD = int(hfGun.id);
				Want@ hfW = Want();
				hfW.kind = WK_PROTECT;
				hfW.spotId = PROT_DEF;
				@hfW.def = hfGun;
				hfW.pos = hfAt;
				hfW.posted = true;
				const AIFloat3 hfUAt = unit.GetPos(ai.frame);
				const float hfSpd = Catalog::gSpeed[int(unit.circuitDef.id)];
				ValueOf(hfD, 1.f, (hfSpd > 1.f) ? (hfUAt.distance2D(hfAt) / hfSpd) : 30.f,
						Catalog::gBuildPower[int(unit.circuitDef.id)], hfW, true);
				ranked.insertAt(0, hfW);   // 108f: booked (HfNoteOrder) when it executes, not here
				gHfTryAt = ai.frame;   // review 108f: the try itself throttles the next
				why = hfHeavy ? "heavyfront" : "heavyscreen";
				coverPush = true;
				HfLog(hfHeavy ? "heavy-front" : "heavy-screen", hfGun.GetName(), hfAt, true);
			} else if (hfWhy.length() > 0) {   // 108c: a hand that could build one, and why it did not
				HfLog("heavy-front", "none:" + hfWhy, gHfFront, false);
			}
		}
	}
	// apex-patch (local) 249: rung 3 of the spill ladder: the front's dome, then its turrets (SpfrWant, protect_wall.as)
	if (!aaPanic && !superPush && !convertPush && !coverPush && !mexOnList && PlantFramed() && HfOn()) {
		Want@ spfrHoist = SpfrWant(unit);
		if (spfrHoist !is null) {
			ranked.insertAt(0, spfrHoist);
			why = "spillfront";
			coverPush = true;
		}
	}
	// apex-patch (local) 250: rung 4 of the spill ladder: an outpost hand's kit, a T2 plant first, then a fusion-class generator (SpoWant, outpost_grow.as)
	if (!aaPanic && !superPush && !convertPush && !coverPush && !mexOnList && (OgrAskSlot(unit) >= 0)) {
		Want@ spoHoist = SpoWant(unit);
		if (spoHoist !is null) {
			ranked.insertAt(0, spoHoist);
			why = "spilloutpost";
			coverPush = true;
		}
	}
	// apex-patch (local) 111: a stronger tower where enemy ground units have been killing our buildings
	if (!aaPanic && !superPush && !convertPush && !coverPush && !mexOnList && PlantFramed() && LwOn()) {
		LwRefresh();
		CCircuitDef@ lwGun = gLwOk ? LwPick(unit) : null;
		if (lwGun !is null) {
			const int lwD = int(lwGun.id);
			const float lwHor = ai.GetTunable("apex_hfront_afford_s", TUNE_HFRONT_AFFORD_S);   // 108d's tests
			string lwWhy = "";
			if (Catalog::gCostM[lwD] > EcoPowerM() * lwHor)
				lwWhy = "cap";
			else if (Eco::EInc() * lwHor < Catalog::gCostE[lwD])
				lwWhy = "energy";
			else if (HardEStall())
				lwWhy = "estall";
			else if (LwOrdRecent(20 * SECOND) > 0)
				lwWhy = "gap";
			if (lwWhy.length() == 0) {
				Want@ lwW = Want();
				lwW.kind = WK_PROTECT;
				lwW.spotId = PROT_DEF;
				@lwW.def = lwGun;
				lwW.pos = gLwSpot;
				lwW.posted = true;
				const AIFloat3 lwUAt = unit.GetPos(ai.frame);
				const float lwSpd = Catalog::gSpeed[int(unit.circuitDef.id)];
				ValueOf(lwD, 1.f, (lwSpd > 1.f) ? (lwUAt.distance2D(gLwSpot) / lwSpd) : 30.f,
						Catalog::gBuildPower[int(unit.circuitDef.id)], lwW, true);
				ranked.insertAt(0, lwW);
				LwNoteOrder(gLwSpot);
				why = "leaktower";
				coverPush = true;
				LwLog(lwGun.GetName(), true);
			} else {
				LwLog("none:" + lwWhy, false);
			}
		}
	}
	// apex-patch (local) 159: a tower on the rim where raids came from, by the leak tower's forced path
	if (!aaPanic && !superPush && !convertPush && !coverPush && !mexOnList && PlantFramed() && RdpOn()) {
		RdpRefresh();
		CCircuitDef@ rpxGun = null;
		if (gRdpOk)
			@rpxGun = RdpPick(unit);
		if ((rpxGun !is null) && !CrewIsField(unit)
			&& (WalkSecTo(unit, gRdpPos) <= ai.GetTunable("apex_conv_floor_walk_s", TUNE_CONV_FLOOR_WALK_S))) {
			const int rpxD = int(rpxGun.id);
			const float rpxHor = ai.GetTunable("apex_hfront_afford_s", TUNE_HFRONT_AFFORD_S);
			string rpxWhy = "";
			if (Catalog::gCostM[rpxD] > EcoPowerM() * rpxHor)
				rpxWhy = "cap";
			else if (Eco::EInc() * rpxHor < Catalog::gCostE[rpxD])
				rpxWhy = "energy";
			else if (HardEStall())
				rpxWhy = "estall";
			if (rpxWhy.length() == 0) {
				Want@ rpxW = Want();
				rpxW.kind = WK_PROTECT;
				rpxW.spotId = PROT_DEF;
				@rpxW.def = rpxGun;
				rpxW.pos = gRdpPos;
				rpxW.posted = true;
				const AIFloat3 rpxUAt = unit.GetPos(ai.frame);
				const float rpxSpd = Catalog::gSpeed[int(unit.circuitDef.id)];
				ValueOf(rpxD, 1.f, (rpxSpd > 1.f) ? (rpxUAt.distance2D(gRdpPos) / rpxSpd) : 30.f,
						Catalog::gBuildPower[int(unit.circuitDef.id)], rpxW, true);
				ranked.insertAt(0, rpxW);
				RdpNoteOrder();
				why = "raidpost";
				coverPush = true;
				RdpLog(uint(gRdpSec * 2 + gRdpDom), gRdpPos, gRdpHave, gRdpMax, rpxGun.GetName(), "order");
			}
		}
	}
	if (!aaPanic && !superPush && !convertPush && !coverPush && !mexOnList && BaseFrontOn() && PlantFramed()) {
		BaseFrontRefresh();
		const AIFloat3 uAt = unit.GetPos(ai.frame);
		if (gBfActive && (gBfFilled < gBfWanted) && ((gBfSlot < 0) || (uint(gBfSlot) >= gWallP.length())))
			Military::DangerNoteBfMiss(true);
		if (gBfActive && (gBfFilled < gBfWanted) && (gBfSlot >= 0) && (uint(gBfSlot) < gWallP.length())
			&& (uAt.distance2D(gWallP[uint(gBfSlot)]) >= 1500.f))
			Military::DangerNoteBfMiss(false);
		// the wall rebuild empties gWallP while gBfSlot still names an old slot
		if (gBfActive && (gBfSlot >= 0) && (uint(gBfSlot) < gWallP.length())
			&& (uAt.distance2D(gWallP[uint(gBfSlot)]) < 1500.f)) {
			const array<int>@ builds = Catalog::BuildsOf(int(unit.circuitDef.id));
			const float pushCap = EcoPowerM() * ai.GetTunable("apex_cover_push_s", TUNE_COVER_PUSH_S);
			CCircuitDef@ gun = null;
			// The heavy only on banked energy; the medium goes up slower in a stall.
			if ((gBfHeavy !is null) && (builds.find(int(gBfHeavy.id)) >= 0)
				&& (Catalog::gCostM[int(gBfHeavy.id)] <= pushCap)
				&& (Eco::ECur() >= Catalog::gCostE[int(gBfHeavy.id)]) && !HardEStall())
				@gun = gBfHeavy;
			else if ((gBfMedium !is null) && (builds.find(int(gBfMedium.id)) >= 0))
				@gun = gBfMedium;
			if (gun !is null) {
				const int gd = int(gun.id);
				const AIFloat3 site = gWallP[uint(gBfSlot)];
				Want@ bw = Want();
				bw.kind = WK_PROTECT;
				bw.spotId = PROT_DEF;
				@bw.def = gun;
				bw.pos = site;
				bw.posted = true;
				const float spd = Catalog::gSpeed[int(unit.circuitDef.id)];
				const bool bfCut = !CoverPricedOn() && TeamObsCut(bw);
				if (bfCut)
					++gTobBfPriced;
				const bool bfPriced = CoverPricedOn() || bfCut;
				const float bfG = bfPriced ? EdDefGainNow(gd) : 1.f;
				ValueOf(gd, bfG, (spd > 1.f) ? (uAt.distance2D(site) / spd) : 30.f,
						Catalog::gBuildPower[int(unit.circuitDef.id)], bw, !bfPriced);
				if (bfPriced) {
					if (bfG > 0.f) {
						EdInsertByValue(ranked, bw);
						@edBf = bw;
						edBfSlot = gBfSlot;
						++gEdBfOffer;
					} else {
						++gEdCovNoPrice;
					}
				} else {
					ranked.insertAt(0, bw);
					gBfTakenAt[uint(gBfSlot)] = ai.frame;
					gBfSlot = -1;
					++gBaseFrontHits;
					Military::DangerNotePush();
					why = "basefront";
					coverPush = true;
				}
			}
		}
	}
	// THE COMMANDER GETS THE ESCORTS OUT (his 2026-10-04, after v0.1.2 lost 2.6x the
	// constructors to v0.1.1: "a commander assisting the factory to get escorts out
	// might help a ton"). While constructors are owed escorts he assists the nearest
	// lab with a queue for a guard period, past the free-metal gate ProposeAssist
	// keeps -- which is why he never assisted early.
	// Not while his best job is a claim, nor while he is out on claims (his
	// 2026-10-05: he can go out and capture mexes).
	if (!aaPanic && !superPush && !convertPush && !coverPush
		&& unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
		&& !ComFar(unit.GetPos(ai.frame))
		&& !((ranked.length() > 0) && ((ranked[0].kind == WK_MEX)
			|| ((ranked[0].kind == WK_RECLAIM) && (ranked[0].spotId == RCM_SPOT))
			// ...nor while it is the home mast (the one sense want sited exactly at home), a short job where he stands: pulled to the lab over it at 1.4 min,
			// he left the radar and the next claims for a 60 s stint (radar on: 1.5 pulls over it per seat vs 0.3)
			|| ((ranked[0].kind == WK_SENSE) && Builder::gHomeSet && (ranked[0].pos.distance2D(Builder::gHomePos) < 1.f))))
		&& (ai.GetTunable("apex_com_escort", TUNE_COM_ESCORT) > 0.5f)
		&& (ai.frame >= gComLabNextAt)   // a stint per 2 min: re-pulled on every election he walked lab <-> job (his 10-10)
		&& ((EscortShortfall() > 0)
			|| ((ai.GetTunable("apex_com_lab_early", TUNE_COM_LAB_EARLY) > 0.5f)   // ...and through the opening (his 2026-10-04)
				&& (TopGroundPlantTier() < 2) && (ArmyValue() < ArmyTarget()))))
	{
		const AIFloat3 uAt = unit.GetPos(ai.frame);
		CCircuitUnit@ lab = null;
		float labD = 1500.f;
		for (uint fi = 0; fi < Brain::gFQFac.length(); ++fi) {
			CCircuitUnit@ f = Brain::gFQFac[fi];
			if ((f is null) || (f.CountQueued(null) <= 0))
				continue;
			const float fd = uAt.distance2D(f.GetPos(ai.frame));
			if (fd < labD) {
				labD = fd;
				@lab = f;
			}
		}
		// Out of metal, his lathe at the lab is waste (his 2026-10-05): he
		// goes only while the feed covers what he would pull there.
		const float comBp = Catalog::gBuildPower[int(unit.circuitDef.id)];
		if ((lab !is null) && MetalShort(comBp * LineDensity(lab))) {
			@lab = null;
			++gComEscMetalSkip;
		}
		// ...and the same for energy: in a stall the stall interrupt takes him
		// off the lab first, so sending him is a round trip to a solar and back.
		if ((lab !is null) && HardEStallWith(comBp * LineDensity(lab), comBp * LineEDensity(lab))) {
			@lab = null;
			++gComEscStallSkip;
		}
		if (lab !is null) {
			Want@ aw = Want();
			aw.kind = WK_ASSIST;
			aw.pos = lab.GetPos(ai.frame);
			aw.spotId = int(lab.id);
			aw.gain = 1.f;
			aw.mCost = 1.f;
			aw.tCost = 1.f;
			aw.value = 0.5f;
			@gAssistTarget = lab;
			gAssistTargetId = lab.id;
			gAssistGuardS = 60;
			ranked.insertAt(0, aw);
			++gComEscort;
			coverPush = true;
			why = "comescort";
			gComLabNextAt = ai.frame + 120 * SECOND;
		}
	}
	// PlantFramed walks the commitment ledger; the tunable is a map lookup, so
	// it is asked first. Under apex_mex_basic the mex just built is guarded before the next is claimed: with the
	// expansion head over 1 the next mex came first every time, and raiders took the last one (10-23, Comet: 15
	// spots raided from minute 2.7, the first tower at 4.8, none inside cover of a raided spot).
	int cpStage = CpChance(unit) ? 1 : -1;
	if (cpStage > 0) {
		if (aaPanic || superPush || convertPush || coverPush)
			cpStage = 0;
		else if (!PlantFramed())
			cpStage = 1;
		else
			cpStage = 2;
	}
	// The sentry per extractor guards a claim out on the map; a metal field's extractors are buildings (his 11-10), and
	// the push put every hand on a tower for the packed ones (11-11 watch: 61 pushes by minute 8 while metal ran out).
	if (!aaPanic && !superPush && !convertPush && !coverPush && (!mexOnList || MexBasicOn())
		&& (ai.GetTunable("apex_cover_push", TUNE_COVER_PUSH) > 0.f) && !StrikeHoldsDefence()
		&& PlantFramed() && !FieldMexOn())
	{
		const float floorWave = MexCoverFloorM()
				* ai.GetTunable("apex_def_trade", TUNE_DEF_TRADE);
		const float near = Brain::LightTowerRange();
		const float pushAff = ai.GetTunable("apex_cover_push_s", TUNE_COVER_PUSH_S);
		const float pushCap = EcoPowerM() * pushAff;
		const AIFloat3 uAt = unit.GetPos(ai.frame);
		// THE PUSH TAKES THE DEFENCE WANT FROM THE PROPOSALS, not only from the ranked list: it re-sites the
		// want on the mex and jumps the queue whatever its value, so a want dropped for its own site (refused
		// there within the memo: "takeNull verdict=covered") or priced to zero there was still the gun the mex
		// needed. 11-07, 24 games: of chances with no defence want ranked, 42% had one dropped and 33% one zeroed.
		array<Want@> cands = ranked;
		for (uint wi = 0; wi < wants.length(); ++wi) {
			Want@ c = wants[wi];
			if ((c !is null) && (c.kind == WK_PROTECT) && (c.spotId == PROT_DEF) && (c.def !is null)
				&& (cands.findByRef(c) < 0))
				cands.insertLast(c);
		}
		for (uint ri = 0; ri < cands.length(); ++ri) {
			Want@ cw = cands[ri];
			if ((cw.kind != WK_PROTECT) || (cw.spotId != PROT_DEF))
				continue;
			cpStage = CpAt(cpStage, 3);
			// REVERTED. Retargeting the want to the nearest mex in reach was
			// mine tonight and it was never shown to help -- mex coverage went
			// 83% to 85%, inside the run-to-run spread -- while it demonstrably
			// hurt: the same mex is the nearest one on every election, so the
			// jump kept firing at it and the commander stacked SIX turrets on
			// one extractor (apexearth, watching: "he makes like 6 mexes this
			// game... finally he decides to defend one and he makes 6 turrets").
			//
			// The queue jump goes back to what it was: it promotes a defence
			// want that is ALREADY sited at a mex, and does not invent one.
			// That leaves the real problem where it belongs -- the wall
			// generator does not offer sites at the things we build -- instead
			// of papering over it with a rule that spends without a bound.
			// THE GUN GOES ON THE MEX THE HAND IS STANDING AT (apexearth
			// 2026-09-17: "focusing our defenses right on our mexes outside
			// our bases"). The auction's best site is somewhere else more
			// often than not; the mex the builder just capped, short of the
			// guns it earns, is the site. Retargeting was tried once and
			// stacked six guns on one mex because cover counted finished
			// towers only -- the ledger test below is what makes it safe.
			{
				const AIFloat3 mexAt = NearestMex(uAt, near);
				if (OnMap(mexAt) && MexUnguardedInReach(mexAt, near))
					cw.pos = mexAt;
			}
			// THE GUN GOES WHERE THE COMMANDER STANDS when something he
			// cannot catch is circling him (apexearth 2026-09-19: "Instead
			// of him chasing them, he should just make a turret where he
			// is... as long as we've got some turret coverage on whatever
			// he's trying to build"). The ground he works is the site.
			const bool scouted = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
					&& FastFoeNear(uAt, near * 2.f,
					Catalog::gSpeed[int(unit.circuitDef.id)]);
			if (scouted && !MexUnguardedInReach(cw.pos, near))
				cw.pos = uAt;
			if ((!SiteIsMex(cw.pos) && !scouted) || (uAt.distance2D(cw.pos) > near))
				continue;
			cpStage = CpAt(cpStage, 4);
			if ((cw.def !is null) && InteriorGunSite(int(cw.def.id), cw.pos))
				continue;
			cpStage = CpAt(cpStage, 5);
			// The same exposure-scaled floor the site loop asks for -- a
			// rear mex's floor is ~zero and the jump must not out-buy it.
			// A mex's FIRST gun is the basic defence, not the gun-push head's to scale (apex_mex_basic): the
			// release net read gunp 0.11-0.16, so GunpCount(1) bought it about one election in eight.
			const bool basic = MexBasicOn();
			float floorHere = floorWave * MexFloorFactor(cw.pos) * (basic ? 1.f : gGunpMul);
			if (DefMeasuredOn())
				floorHere *= DefMeasuredPressure(DefMeasuredAt(cw.pos));
			if ((floorHere <= 1.f) || (!basic && (GunpCount(1) < 1)))
				continue;
			cpStage = CpAt(cpStage, 6);
			const float coverHere = CoverAt(cw.pos);
			if (coverHere >= floorHere)
				continue;
			cpStage = CpAt(cpStage, 7);
			// THE LEDGER, NOT THE FINISHED FIELD. CoverAt reads standing guns,
			// so while the first tower was a frame the jump fired again every
			// election: the commander stacked seven light towers on one mex
			// cluster in eighty seconds at cover=0 throughout (his watch,
			// 2026-09-16: "~7 turrets all made right next to each other at
			// 7m"). A gun ordered within reach of the site's mex is its gun.
			if (!MexUnguardedInReach(cw.pos, near))
				continue;
			cpStage = CpAt(cpStage, 8);
			// ...AND ONLY ONCE THE BASE CAN AFFORD IT (apexearth 2026-08-27:
			// "turrets aren't bad to have but usually thats made after we have
			// our basic base set up. mexes/energy -> T1 lab -> more energy ->
			// 1 or 2 turrets to guard", ruling that the jump should be gated
			// on economic power rather than deleted).
			//
			// This is a QUEUE JUMP, not a price -- it hands the election to a
			// want the market scored at 0.03 against a mex at 88.17, measured
			// -- so at opening income it spends the whole economy on sentries
			// before there is an economy. Affordability is the tower's cost
			// against what we earn: at 4 metal/s a 90-metal LLT is twenty
			// seconds of everything we make, at 20 it is four. The jump waits
			// until that bill is small enough to be worth overriding the
			// auction for; below it the tower still competes on price like
			// anything else, so nothing is forbidden.
			// The bill in one currency: a light tower is 85 metal and 680
			// energy, and four of them went up through a hard stall on the
			// metal half alone.
			if (cw.def !is null) {
				const int cd = int(cw.def.id);
				const float bill = Catalog::gCostM[cd] + Catalog::gCostE[cd]
						* EPriceCostAt(cw.buildSec, Catalog::gCostE[cd]);
				// THE ASK IS A SENTRY. The site's best-priced gun is often a heavy one (11-07, sampled bar refusals:
				// Dragon's Claw 340 m, Beamer 190, HLT 440 against caps of 76-348), and the bar refused the push
				// whole: 41-47% of chances after minute 6. The light tower is the gun the push exists to buy.
				if (bill > pushCap) {
					CCircuitDef@ light = SideDef3("armllt", "corllt", "leglht");
					float lBill = -1.f;
					if ((light !is null) && (light !is cw.def) && unit.circuitDef.CanBuild(light)) {
						const int ld = int(light.id);
						lBill = Catalog::gCostM[ld] + Catalog::gCostE[ld] * EPriceCostAt(cw.buildSec, Catalog::gCostE[ld]);
					}
					if ((lBill < 0.f) || (lBill > pushCap)) {
						if ((++gCpBillN % 8) == 1)
							AiLog("apex: cpgate-bill t=" + ai.teamId + " " + cw.def.GetName() + " bill=" + int(bill)
								+ " light=" + int(lBill) + " cap=" + int(pushCap));
						continue;
					}
					@cw.def = light;
					++gCpLightN;
				}
			}
			cpStage = CpAt(cpStage, 9);
			{
				const int at = ranked.findByRef(cw);
				if (at != 0) {
					if (at > 0)
						ranked.removeAt(uint(at));
					else if (cw.value <= 0.f)
						cw.value = 0.001f;
					ranked.insertAt(0, cw);
				}
			}
			// EXEMPT FROM THE DRAW AGAIN, for the FIRST gun only. The jump
			// was cut back to a hoist when it bought a tower on every claim
			// (96 pushes in one game, metal 28 of 265 elections) -- but that
			// was the cover floor asking for more guns while cover stayed
			// under it. A site is now offered only while its mex has NO gun
			// ordered or standing (MexUnguardedInReach), so the most this can
			// buy is one light tower per extractor, which is the ask
			// (apexearth 2026-09-02: "1 sentry turret guarding each of our
			// mexes at least"). Left to the draw, that gun lost to the next
			// mex about half the time and mexes stood naked past minute six.
			// The affordability bar above still holds it back at opening
			// income.
			why = "cover";
			coverPush = true;
			AiLog("apex: cover-push t=" + ai.teamId + " "
				+ ((ranked[0].def is null) ? "?" : ranked[0].def.GetName())
				+ " by " + unit.circuitDef.GetName() + " #" + unit.id
				+ " walk=" + int(uAt.distance2D(ranked[0].pos))
				+ " cover=" + int(coverHere)
				+ "/" + int(floorWave));
			break;
		}
	}
	if (cpStage == 2)
		CpNoWant(wants);
	CpNote(cpStage);
	// OUT OF METAL THE COMMANDER GETS MORE (his 2026-10-05). His best-priced
	// claim or reclaim is taken; its risk price and the first-gun rule stand.
	if (!aaPanic && !superPush && !convertPush && !coverPush
		&& unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && MetalShort(0.f))
	{
		++gComMetalAsk;
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			const int mk = ranked[ri].kind;
			if (((mk != WK_MEX) && (mk != WK_RECLAIM)) || (ranked[ri].value <= 0.f))
				continue;
			if (ri > 0) {
				Want@ mw = ranked[ri];
				ranked.removeAt(ri);
				ranked.insertAt(0, mw);
			}
			++gComMetal;
			coverPush = true;
			why = "commetal";
			break;
		}
	}
	// PROPORTIONAL DRAW OVER CATEGORIES, argmax inside one (apexearth:
	// "think about eco related things by category... then we pick the
	// highest value energy"). The draw still exists -- winner-takes-all
	// starved every want that never ranked #1 (team 3 bought nanos at
	// v=20-275 for 8 minutes while the T2 lab bid 16.7 once and never won).
	// What changed is WHO gets a ticket: energy/geo/convert/store used to
	// draw four times per election against extraction's two, which is how
	// 672 wind turbines were bought against 1 moho upgrade (measured). One
	// question, one ticket, weighted by that question's best answer.
	// Rebuild is a price, not a rule: no hoist of the spot that just died.
	Perf::Add("dec.panic", _tPanic);
	const double _tRoles = Perf::T0();
	// A ROLED HAND ELECTS INSIDE ITS CATEGORY -- see roles.as. Below the
	// panics, above the draw.
	// BARb's factory floor outranks the draw: a nano want sourced from a
	// factory short of its caretakers is taken, not sampled (apexearth
	// 2026-09-11: "it should be high priority").
	bool floorPush = false;
	const bool defRole = !aaPanic && !superPush && !coverPush && !convertPush
			&& DefRoleApply(unit, ranked);
	if (defRole) {
		floorPush = true;
		why = "defrole";
	}
	// The field crew takes field work, the home crew never walks out (crew.as).
	if (!defRole && !aaPanic && !superPush && !coverPush && !convertPush && CrewApply(unit, ranked)) {
		floorPush = true;
		why = "field";
	}
	if (gCrewDrawn) {
		gCrewDrawn = false;
		edFieldDraw = true;
		++gEdFieldDraw;
	}
	// THE ADVANCED HANDS AT HOME BUILD ECONOMY (apexearth 2026-10-03, watching
	// purple: "we don't keep enough advanced constructors at home ... no more
	// fusions being made for many minutes"; its T2 hands were on Annihilators
	// and flak). While economy work is on offer, a home advanced hand is not
	// offered guns, AA, sensors or supers; the field crew and the basic hands
	// keep building defence.
	if (!floorPush && !aaPanic && !superPush && !edFieldDraw && CrewSplitOn()
		&& !(coverPush && HfKeepWhy(why))   // apex-patch (local) 108f
		&& ReachesCeiling(int(unit.circuitDef.id))
		&& !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
	{
		bool ecoOn = false;
		for (uint i = 0; (i < ranked.length()) && !ecoOn; ++i) {
			const int k = ranked[i].kind;
			ecoOn = (k == WK_ENERGY) || (k == WK_CONVERT) || (k == WK_MEXUP) || (k == WK_GEO)
				|| (k == WK_NANO) || (k == WK_STORE) || (k == WK_TECH);
		}
		if (ecoOn) {
			for (uint i = 0; i < ranked.length(); ) {
				const int k = ranked[i].kind;
				if ((k == WK_PROTECT) || (k == WK_SENSE) || (k == WK_AIRDEF)
					|| ((k == WK_SUPER) && (ranked[i].spotId != SC_SPEND) && !((OspAskSlot(unit) >= 0) && (OspWantClass(ranked[i]) >= 0)))   // apex-patch (local): spend mandate stays; 221: so does a tech 2 outpost hand's gantry, anti-nuke or silo
					|| (k == WK_TEETH))
					ranked.removeAt(i);
				else
					++i;
			}
		}
	}
	// Not while energy is the bottleneck (his 11-02 watch game: the first constructor started a nano at 1:17 in an
	// energy stall and every hand slowed with it); the priced draw buys the generator, and the floor returns after.
	bool rfPush = false;   // apex-patch (local) 239: the reactor floor, ahead of the converter floor
	if (!defRole && !aaPanic && !superPush && !coverPush && !convertPush && !HardEStall()) {
		for (uint rfRi = 0; rfRi < ranked.length(); ++rfRi) {
			if ((ranked[rfRi].kind != WK_ENERGY) || (ranked[rfRi].spotId != EN_REACTOR))
				continue;
			// ACCEPTED: reactor wanted but Take fails -> repeated asks, counted in the reactor-floor log
			if (rfRi > 0) {
				Want@ rfHw = ranked[rfRi];
				ranked.removeAt(rfRi);
				ranked.insertAt(0, rfHw);
			}
			for (uint rfNi = 1; rfNi < ranked.length(); ++rfNi) {   // the nano floor stays next, should the reactor's Take fail
				if ((ranked[rfNi].kind != WK_NANO) || ((ranked[rfNi].spotId != NS_FLOOR) && (ranked[rfNi].spotId != NS_YARDFLOOR)))
					continue;
				if (rfNi > 1) {
					Want@ rfNw = ranked[rfNi];
					ranked.removeAt(rfNi);
					ranked.insertAt(1, rfNw);
				}
				break;
			}
			floorPush = true;
			rfPush = true;
			why = "reactorfloor";
			break;
		}
	}
	bool cvfPush = false;   // apex-patch (local) 147: the converter floor, ahead of the nano floor
	if (!defRole && !aaPanic && !superPush && !coverPush && !convertPush && !rfPush && !HardEStall()) {   // apex-patch (local) 239: !rfPush
		for (uint cvfRi = 0; cvfRi < ranked.length(); ++cvfRi) {
			if ((ranked[cvfRi].kind != WK_CONVERT) || ((ranked[cvfRi].spotId != CV_FLOOR) && (ranked[cvfRi].spotId != CV_GUNSTORE)))   // apex-patch (local) 244: a tracked gun store is hoisted like the floor
				continue;
			const bool cvfGun = (ranked[cvfRi].spotId == CV_GUNSTORE);   // apex-patch (local) 244
			if (cvfRi > 0) {
				Want@ cvfHw = ranked[cvfRi];
				ranked.removeAt(cvfRi);
				ranked.insertAt(0, cvfHw);
			}
			for (uint cvfNi = 1; cvfNi < ranked.length(); ++cvfNi) {   // the nano floor stays next, should the converter's Take fail
				if ((ranked[cvfNi].kind != WK_NANO) || ((ranked[cvfNi].spotId != NS_FLOOR) && (ranked[cvfNi].spotId != NS_YARDFLOOR)))   // apex-patch (local) 183
					continue;
				if (cvfNi > 1) {
					Want@ cvfNw = ranked[cvfNi];
					ranked.removeAt(cvfNi);
					ranked.insertAt(1, cvfNw);
				}
				break;
			}
			floorPush = true;
			cvfPush = true;
			why = cvfGun ? "gunstore" : "convfloor";   // apex-patch (local) 244
			if (cvfGun && (ai.frame >= gGstLogAt) && (ranked[0].def !is null)) {   // apex-patch (local) 244: once per 30 s
				gGstLogAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: gunstore t=" + ai.teamId + " def=" + ranked[0].def.GetName()
					+ " gap=" + int(GunStoreNeedE() - Eco::EStor()) + " prog=" + NnF(gGunProg, 2) + " by=" + unit.circuitDef.GetName());
			}
			break;
		}
	}
	if (!defRole && !aaPanic && !superPush && !coverPush && !convertPush && !cvfPush && !rfPush && !HardEStall()) {   // apex-patch (local) 239: the reactor hoist is not undone by the nano floor
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			if ((ranked[ri].kind != WK_NANO) || ((ranked[ri].spotId != NS_FLOOR) && (ranked[ri].spotId != NS_YARDFLOOR)))   // apex-patch (local) 183: a yard's minimum is a floor too
				continue;
			if (ri > 0) {
				Want@ fw = ranked[ri];
				ranked.removeAt(ri);
				ranked.insertAt(0, fw);
			}
			floorPush = true;
			why = "nanofloor";
			break;
		}
	}
	// METAL FIRST: a free hand joins the unlock in flight (want_assist.as).
	// Not over its own metal work -- a mex, an upgrade or the plant itself.
	const bool djPriced = (ai.GetTunable("apex_ladder_yields", TUNE_LADDER_YIELDS) > 0.f) && DefJoinPriceOn();
	if (!aaPanic && !superPush && !coverPush && !floorPush && !convertPush
		&& (ranked.length() > 0) && (djPriced || ((ranked[0].kind != WK_MEX)
		&& (ranked[0].kind != WK_MEXUP) && (ranked[0].kind != WK_TECH))))
	{
		const double _tUa = Perf::T0();
		// No hand is hoisted onto the metal unlock at a fixed v=1000 (his 10-20 eco game: free cons onto a 29,000-E
		// T2 plant over energy, the energy bank at 119/1975); the plant's assist is its priced want. The defence
		// join below still answers.
		Want@ ua = null;
		Perf::Add("dr.unlock", _tUa);
		string uaWhy = "metalfirst";
		if (((ua is null) || (ua.kind != WK_ASSIST)) && (djPriced || !mexOnList)) {
			if (DefJoinPriceOn()) {
				@ua = null;
				const double _tDj = Perf::T0();
				@edDj = DefJoinOffer(unit, ranked);
				Perf::Add("dr.defjoin", _tDj);
			} else {
				const double _tUj = Perf::T0();
				@ua = ProposeUnlockAssist(unit, true);
				Perf::Add("dr.unlockdef", _tUj);
				uaWhy = "defjoin";
				if ((ua !is null) && (ua.kind == WK_ASSIST))
					DefJoinShadow(unit, ranked, ua);
			}
		}
		if ((ua !is null) && (ua.kind == WK_ASSIST)) {
			ranked.insertAt(0, ua);
			floorPush = true;
			why = uaWhy;
		}
	}
	// THE OPENING ORDER is one recorded decision (opennet.as), not a per-election
	// draw: the draw put the lab anywhere from 3 s to 80 s. Only the panics and
	// the cover hoists above outrank its steps.
	bool openPush = false;
	if (!defRole && !aaPanic && !superPush && !coverPush && OpenHoist(unit, ranked)) {
		openPush = true;
		why = "open";
	}
	bool xaFirst = false;   // apex-patch (local) 107: an expander's safe free spot goes first
	if (!defRole && !aaPanic && !superPush && !coverPush && !openPush && !floorPush && !convertPush
		&& XaMexFirst(unit, ranked)) {   // review 107: never over another hoist's obligation
		xaFirst = true;
		why = "aircon-expand";
	}
	Perf::Add("dec.roles", _tRoles);
	const double _tDraw = Perf::T0();
	@gDrawDefJoin = edDj;
	if ((ranked.length() > 1) && !aaPanic && !superPush && !coverPush && !floorPush && !convertPush && !openPush && !xaFirst)   // apex-patch (local) 107
		if (CategoryDraw(unit, ranked, 0, elecAt))
			why = gDrawLadderTaken ? "ladder" : "draw";
	// A hoisted nano or defence want pays the budget hold; held, the election is the draw.
	// An assist commits no metal of its own: it pays the row of what it lathes, which only
	// defjoin names. The emergencies stand.
	if ((bdhSnap.length() > 1) && (ranked.length() > 0) && (why != "draw") && (why != "ladder")
		&& (why != "estall") && (why != "aa") && (why != "defpanic") && (why != "penned")
		&& (why != "cover") && (why != "heavyfront") && (why != "heavyscreen") && (why != "spillfront")   // 108: a floor, not a ticket
		&& (why != "leaktower") && (why != "raidpost") && (why != "comllt") && (why != "isthbeach") && (why != "isthplat"))   // 111: likewise; review 113: his tower too; 159; 198; 228
	{
		const int hk = ranked[0].kind;
		if (((hk == WK_NANO) && !Brain::BudgetHoldPasses(Brain::BDH_BPHOIST, Brain::BUILDPOWER, uint(unit.id)))
			|| (((CategoryOf(hk) == CAT_DEFENCE) || ((hk == WK_ASSIST) && (why == "defjoin")))
				&& !Brain::BudgetHoldPasses(Brain::BDH_DEFHOIST, Brain::DEFENCE, uint(unit.id))))
		{
			ranked = bdhSnap;
			floorPush = false;
			coverPush = false;
			openPush = false;
			why = "held";
			if (CategoryDraw(unit, ranked, 1, elecAt))
				why = gDrawLadderTaken ? "held-ladder" : "held";
		}
	}
	Perf::Add("dec.draw", _tDraw);
	NnTechPicked(ranked);
	// TUNE_COM_HOME_ASSIST (his 11-03, against WRDistilled: their commander helps the plant at home while ours
	// walked 2,500 out for extractors; their army 5-9x ours from minute 8): past the first plant he takes no job
	// farther than COM_HOME_REACH from home -- every such want leaves the list, so a refusal cannot fall through
	// to one -- and when the job chosen was one, the nearest lab with a queue is his job. After the draw: before
	// it the top want is usually near home and the draw then picks the far extractor.
	if ((ranked.length() > 0) && !aaPanic && unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
		&& (ai.GetTunable("apex_com_home_assist", TUNE_COM_HOME_ASSIST) > 0.f)
		&& (Factory::gFacUnits.length() > 0) && Builder::gHomeSet)
	{
		const bool topFar = OnMap(ranked[0].pos) && (ranked[0].pos.distance2D(Builder::gHomePos) > COM_HOME_REACH);
		array<Want@> nearW;
		for (uint ri = 0; ri < ranked.length(); ++ri) {
			if (!OnMap(ranked[ri].pos) || (ranked[ri].pos.distance2D(Builder::gHomePos) <= COM_HOME_REACH))
				nearW.insertLast(ranked[ri]);
		}
		if (topFar) {
			++gComHomeAssistAsk;
			CCircuitUnit@ lab = null;
			float labD = 1e30f;
			for (uint fi = 0; fi < Brain::gFQFac.length(); ++fi) {
				CCircuitUnit@ f = Brain::gFQFac[fi];
				if ((f is null) || (f.CountQueued(null) <= 0))
					continue;
				const float fd = Builder::gHomePos.distance2D(f.GetPos(ai.frame));
				if (fd < labD) {
					labD = fd;
					@lab = f;
				}
			}
			if (lab !is null) {
				Want@ aw = Want();
				aw.kind = WK_ASSIST;
				aw.pos = lab.GetPos(ai.frame);
				aw.spotId = int(lab.id);
				aw.gain = 1.f;
				aw.mCost = 1.f;
				aw.tCost = 1.f;
				aw.value = 0.5f;
				@gAssistTarget = lab;
				gAssistTargetId = lab.id;
				gAssistGuardS = 60;
				nearW.insertAt(0, aw);
				++gComHomeAssist;
			}
			why = "comhome";
		}
		if (nearW.length() > 0)
			ranked = nearW;
		else
			++gComHomeNone;
	}
	// THE RUSH BUILD-UP: the commander's lathe is the lab's (his 11-09: "assist the first more, or use your commander
	// to assist factory"). One lab stood at full build power while 700-1000 metal banked per seat by minute 6-8, and
	// the commander spent minutes 2-7 on 293 extractor and 144 solar trips against 8 assists. The constructors too ("have
	// the constructors assist the factory too ... you naturally aren't expanding as much"): a hand near home joins while
	// the lab is short of what it could spend and free metal can feed the hand -- the lab is the first claim on metal,
	// expansion takes what it leaves.
	// UNDER THEIR PUSH TOO (apex_danger_assist; his 11-09: "the whole goal here was to simply not die from an enemy
	// rush"): while their army reaches and beats ours sooner than the lab fills the gap (danger.as breach), the same
	// hands make army -- at +0 vs hard_aggressive our labs made 50-80% of theirs per lab, metal banked 700-1000.
	const bool rushCom = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	if ((ranked.length() > 0) && !aaPanic && (why != "estall") && !(coverPush && (HfKeepWhy(why) || IsSeaWhy(why)))   // 108f; 193
		&& ((StrikePhase() == SK_BUILD) || DangerAssistNow())
		&& (rushCom || (Builder::gHomeSet
			&& (unit.GetPos(ai.frame).distance2D(Builder::gHomePos) <= COM_HOME_REACH)
			&& (UnservedLineSpend() > 0.5f)
			&& (FreeMetalFlow() >= Catalog::gBuildPower[int(unit.circuitDef.id)] * (7.f / 80.f)))))
	{
		CCircuitUnit@ lab = null;
		float labD = 1e30f;
		const AIFloat3 cp = unit.GetPos(ai.frame);
		for (uint fi = 0; fi < Brain::gFQFac.length(); ++fi) {
			CCircuitUnit@ f = Brain::gFQFac[fi];
			if ((f is null) || (f.CountQueued(null) <= 0))
				continue;
			const float fd = cp.distance2D(f.GetPos(ai.frame));
			if (fd < labD) {
				labD = fd;
				@lab = f;
			}
		}
		if (rushCom) ++gComRushAsk; else ++gConRushAsk;
		if (lab !is null) {
			Want@ aw = Want();
			aw.kind = WK_ASSIST;
			aw.pos = lab.GetPos(ai.frame);
			aw.spotId = int(lab.id);
			aw.gain = 1.f;
			aw.mCost = 1.f;
			aw.tCost = 1.f;
			aw.value = (ranked[0].value > 0.5f) ? ranked[0].value : 0.5f;
			@gAssistTarget = lab;
			gAssistTargetId = lab.id;
			gAssistGuardS = 60;
			ranked.insertAt(0, aw);
			if (rushCom) ++gComRushAssist; else ++gConRushAssist;
			why = "rushlab";
		}
	}
	// apex-patch (local) 142 (spec docs/superpowers/specs/2026-12-19-apex-gantry-guard-crew-design.md): while the team's gantry rises, the host's commander helps
	// build it, a neighbour seat's constructor sends a hand to it, and the host's own hands put up its towers (why
	// gantcom, gantcrew, gantguard). Not over an air panic, the energy-stall answer or a hard stall.
	if (!aaPanic && (why != "estall") && !HardEStall() && !(BgOn() && (why == "biggun"))) {   // apex-patch (local) 203: not over the elected seat's super cannon order
		const bool ggcCom = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
		Want@ ggcW = null;
		if (ggcCom)
			@ggcW = GgcComAssist(unit);
		else {
			@ggcW = ProposeGantCrew(unit);
			if (ggcW.kind != WK_ASSIST)
				@ggcW = GgcTowerWant(unit);
		}
		if ((ggcW !is null) && ((ggcW.kind == WK_ASSIST) || (ggcW.kind == WK_PROTECT))) {
			ranked.insertAt(0, ggcW);
			if (ggcW.kind == WK_PROTECT) {
				why = "gantguard";
				coverPush = true;
			} else
				why = ggcCom ? "gantcom" : "gantcrew";
		}
	}
	// apex-patch (local) 203 (D4): the team's rising super cannon takes the hands the ordinary draw would have used, after
	// the front turret work, the gantry crew and the panic rules above
	if ((BgOn() || TgpOn()) && (why == "draw") && !aaPanic && !superPush && !coverPush && !floorPush && !cvfPush && !HardEStall()) {
		Want@ bgcW = ProposeBigGunCrew(unit);
		if ((bgcW !is null) && (bgcW.kind == WK_ASSIST)) {
			ranked.insertAt(0, bgcW);
			why = "bgcrew";
		}
	}
	if (!aaPanic && !superPush && !coverPush && (why != "estall") && !HardEStall()) {   // apex-patch (local) 149: the T2 yard and naval upgrades
		Want@ sevW = SeaT2YardWant(unit);
		const bool sevYard = (sevW !is null);
		if (sevW is null)
			@sevW = SeaUpWant(unit);
		if (sevW !is null) {
			ranked.insertAt(0, sevW);
			why = sevYard ? "seat2" : "seaup";
			coverPush = true;
		}
	}
	if (!aaPanic && !superPush && !coverPush && (why != "estall") && !HardEStall()) {   // apex-patch (local) 145: sea growth while the bank is rich
		Want@ sgW = SeaGrowWant(unit);
		if (sgW !is null) {
			ranked.insertAt(0, sgW);
			why = "seagrow";
			coverPush = true;
		}
	}
	// apex-patch (local) 224: a builder about to build a T2 converter upgrades a base extractor on its own list first,
	// unless metal is floating. After every hoist above, before the decide log reads top/next.
	if (MexFirstOn() && !aaPanic && !superPush && !coverPush && !defRole && (ranked.length() > 1)
		&& (ranked[0].kind == WK_CONVERT) && (ranked[0].def !is null)
		&& (ranked[0].spotId != CV_GUNSTORE)   // apex-patch (local) 244: a tracked gun store stays first
		&& ((ConvFloorTier(int(ranked[0].def.id)) == 2)
			// apex-patch (local) 242: the T1 converter (floor included) also yields to a base mex or upgrade
			|| (MexFirstT1On() && (ConvFloorTier(int(ranked[0].def.id)) == 1)))
		&& !MexFirstMidBuild(unit, ranked[0]))   // apex-patch (local) 224 review: a converter already in hand is finished
	{
		CrewRefresh();   // homeR current (5 s clock)
		int mfI = -1;
		for (uint mfJ = 1; mfJ < ranked.length(); ++mfJ) {
			// apex-patch (local) 242: a new mex (WK_MEX) counts as well as an upgrade, with the switch on
			if (((ranked[mfJ].kind == WK_MEXUP) || (MexFirstT1On() && (ranked[mfJ].kind == WK_MEX)))
				&& ((ranked[mfJ].kind == WK_MEXUP) || (ranked[mfJ].value > 0.f))   // apex-patch (local) 242 review: a new-extractor candidate must be worth doing; 224's upgrade path unchanged
				&& !FieldSite(ranked[mfJ].pos)) {
				mfI = int(mfJ);
				break;
			}
		}
		if (mfI > 0) {
			if (MetalWasting()) {
				++gMfWaste;
			} else {
				const bool mfFloor = (ranked[0].spotId == CV_FLOOR);
				const CCircuitDef@ mfW0 = ranked[0].def;   // the converter being displaced (before the move)
				Want@ mfW = ranked[uint(mfI)];
				ranked.removeAt(uint(mfI));
				ranked.insertAt(0, mfW);
				why = "mexfirst";
				++gMfMoved;
				if (ConvFloorTier(int(mfW0.id)) == 1)   // apex-patch (local) 242 review: T1 swaps counted apart
					++gMfMovedT1;
				if (mfFloor)
					++gMfFloor;
			}
		}
		MexFirstLog();
	}
	// apex-patch (local) 252: a seat with no plant that makes a hand able to build a construction turret, and none in flight, puts that
	// plant first, over every hoist above (aa, ownt3, the converter floor, the spill rungs). After the last of them, so none moves it.
	// Not over a live stall, defence, pen or cover hoist (they are the emergencies below). The hand is taken off a job in hand
	// as any non-emergency hoist is: it waits only while hoistWaits holds (a walk to a live job the want does not outbid).
	if ((why == "estall") || (why == "defpanic") || (why == "penned") || (why == "cover")) {
		if (NhdPlantFirstOn() && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && NhdNoPlant())
			NhdPfLog("emergency", "-", unit);
	} else {
		Want@ pfW = NhdPlantFirstWant(unit);
		if (pfW !is null) {
			ranked.insertAt(0, pfW);
			floorPush = true;
			why = "plantfirst";
		}
	}
	Want@ top = (ranked.length() > 0) ? ranked[0] : null;
	Want@ next = (ranked.length() > 1) ? ranked[1] : null;
	// Only an emergency takes a hand off a job it is on: the stall, the
	// air and defence panics, the commander's first gun. The floors and
	// roles wait for a free hand.
	// The stall's FIRST answer (a generator ordered) is worth a hand off
	// its walk; the hands that follow to lathe it are not -- once make is
	// ordered every hand in the base was pulled off its mex walk to assist
	// two solars (42 stall solars in eight minutes, seven mexes built).
	bool emergency = (why == "estall") || (why == "aa")
			|| (why == "defpanic") || (why == "penned") || (why == "cover");
	// METAL FIRST (apexearth 2026-09-19: "focus everything on the thing
	// that gets you more metal"): the stall's answer does not take a hand
	// off a mex upgrade -- the first advanced con left its first moho for
	// a fusion at v=1 over v=16, and the moho came from the third con.
	if ((why == "estall") && (top !is null)) {
		const int uidm = int(unit.id);
		if ((uidm >= 0) && (uidm < int(gIncTask.length())) && (gIncTask[uidm] !is null)
			&& !gIncTask[uidm].IsDead()
			&& (gIncTask[uidm].GetBuildType() == Task::BuildType::MEXUP))
			emergency = false;
	}
	if (!emergency && (top !is null)) {
		const int uidk = int(unit.id);
		if ((uidk >= 0) && (uidk < int(gIncTask.length())) && (gIncTask[uidk] !is null)) {
			IUnitTask@ inc = gIncTask[uidk];
			if (inc.IsDead()) {
				@gIncTask[uidk] = null;
			} else {
				// En route or at the frame alike: a hand with a lab nine
				// tenths up was drawn off it to a mex (his watch). A draw
				// is not new information either: the election that took the
				// job saw the same categories, and a value is a RATE, so a
				// nano always out-rates the plant it would abandon (the T2
				// vehicle plant left 5 s after the order, his Isthmus game).
				const AIFloat3 ip = inc.GetBuildPos();
				// A hand the peel (or any RemoveUnit) took off this job is
				// not on it: handing it back re-attached it to be peeled
				// again, a full election per cycle and never a new job.
				bool onCrew = false;
				array<CCircuitUnit@>@ crew = inc.GetUnits();
				for (uint ci = 0; (crew !is null) && (ci < crew.length()); ++ci) {
					if ((crew[ci] !is null) && (crew[ci].id == unit.id)) {
						onCrew = true;
						break;
					}
				}
				// ...but the ENGINE detaches the hand before every re-election
				// too, so onCrew is false every time and this hold has never
				// once fired. Testing our own removals instead reached only 7%
				// of the cases and lost every game of an arm; see docs/tunables.md.
				// TUNE_HOIST_WAITS: a hoist (floor, role, field, join...) waits for a free hand while this one
				// is still walking to a live job -- the rule above, which the crew test never let fire. The draw
				// still moves it. His 10-18: 56% of the trips that walked > 800 elmos and held < 15 s ended on a hoist.
				// ...unless it outbids the job in hand, whose value has risen with the share of its walk paid.
				const float bdK = Catalog::gBuildDist[int(unit.circuitDef.id)];
				const float remK = unit.GetPos(ai.frame).distance2D(ip);
				const float incNow = gIncVal[uidk] * ((gIncWalk0[uidk] > remK) ? (gIncWalk0[uidk] / ((remK > bdK) ? remK : bdK)) : 1.f);
				const bool drawn = (why == "draw") || (why == "ladder") || (why.findFirst("held") == 0);
				// ...a draw too (11-14: 177 of 300 departures from T2 lab jobs were draws; the comment above is the
				// intent -- a draw is not new information -- and the exemption had no measurement behind it)
				const bool keepOnDraw = ai.GetTunable("apex_keep_on_draw", 1.f) > 0.f;
				const bool hoistWaits = HoistWaitsOn() && OnMap(ip) && !Builder::SiteHot(ip)
						&& (!drawn || keepOnDraw)
						&& !((why == "isthsea") && IsSeaWhy(why))   // apex-patch (local) 193: the first yard does not wait
						&& !(BgOn() && (why == "biggun"))   // apex-patch (local) 203: the elected seat's super cannon is priced near 0 and never outbid the job in hand: its order died here silently
						&& (remK > bdK + 64.f)
						&& (top.value / ((top.nnMult > 0.f) ? top.nnMult : 1.f) <= incNow);
				if (hoistWaits) {
					++gHoistWaitN;
				}
				const bool gunHeld = !hoistWaits && gIncGun[uidk] && OnMap(ip) && !Builder::SiteHot(ip);
				if (gunHeld)
					++gGunHeldN;
				// THE SAME BUILDING IS NOT A NEW JOB (his 11-14: a con on a T2 lab "stops, walks away, and then goes
				// right back to building it again ... a pure waste of time"). The lab is offered twice, as plant and
				// as tech, and the winner flipped between the two; each flip released the order and re-issued it
				// (v0.5.11, 12 games: 39 returns to the same lab, 0-3 s apart).
				const bool sameJob = (ai.GetTunable("apex_keep_same_job", 1.f) > 0.f)
						&& (top.def !is null) && (inc.buildDef !is null) && (top.def.id == inc.buildDef.id)
						&& OnMap(ip) && !Builder::SiteHot(ip);
				if (sameJob)
					++gSameJobKeep;
				// apex-patch (local) 203: the super cannon order does not take the only hands of our own frame that is over a quarter built
				// (another hand of the seat takes the order), nor a gun job (gunHeld above, which holds the emergency ones too)
				const bool bgOwnHold = BgOn() && (why == "biggun") && (inc.target !is null) && (Requests::Workers(inc) <= 1)
						&& (Requests::Progress(inc) > 0.25f);
				const bool dropped = !onCrew && !hoistWaits && !gunHeld && !sameJob && !bgOwnHold;
				if (dropped) {
					if (Requests::OrderReleaseOn()) {
						const int li = Requests::LiveIndex(inc);
						if ((li >= 0) && Requests::AbandonedAt(uint(li)))
							Requests::NoteOrderRelease(inc, Requests::gLiveAt[li], "left", Requests::ORL_LEFT);
					}
					@gIncTask[uidk] = null;
					++gOffCrewMin;
				} else if (OnMap(ip)
						&& !Builder::SiteHot(ip)) {
					++gKeepJob;
					++gKeepMin;
					if (ai.frame >= gNextKeepLog) {
						gNextKeepLog = ai.frame + 30 * SECOND;
						AiLog("apex: keep-job t=" + ai.teamId + " " + unit.circuitDef.GetName()
							+ " #" + unit.id + " v=" + formatFloat(gIncVal[uidk] * 1000.f, "", 0, 2)
							+ " over " + KindName(top.kind) + " v=" + formatFloat(top.value * 1000.f, "", 0, 2)
							+ " kept=" + gKeepJob + " hoistWait=" + gHoistWaitN + " gunHeld=" + gGunHeldN
							+ " sameType=" + gSameTypeKeep + " sameJob=" + gSameJobKeep);
					}
					++gDrsKeepFull;   // apex-patch (local) 201: a full decision that ended by keeping the job
					if (BgOn() && (why == "biggun"))   // apex-patch (local) 203 (D6): the order the hoist wanted is left to another hand
						BgRefusedLog(unit, top, gunHeld ? "keep-gun" : (bgOwnHold ? "keep-frame" : (sameJob ? "keep-same" : (onCrew ? "keep-crew" : "keep-job"))));
					return inc;
				}
			}
		}
	}
	// Auction dump for T2-capable builders, one per 30s, tunable-gated.
	if ((ai.GetTunable("apex_auction_diag", TUNE_AUCTION_DIAG) > 0.f) && (ai.frame >= gNextAuctionDiag)) {
		bool t2able = false;
		const array<int>@ mm = Catalog::BuildsOf(int(unit.circuitDef.id));
		for (uint z = 0; z < mm.length(); ++z) {
			if (Catalog::gCostM[mm[z]] > 3000.f) {
				t2able = true;
				break;
			}
		}
		if (t2able) {
			gNextAuctionDiag = ai.frame + 30 * SECOND;
			string ln = "apex: auction " + unit.circuitDef.GetName() + " #" + unit.id + " |";
			for (uint z = 0; z < ranked.length(); ++z) {
				ln += " " + KindName(ranked[z].kind) + ":"
					+ ((ranked[z].def is null) ? "?" : ranked[z].def.GetName())
					+ " v=" + formatFloat(ranked[z].value * 1000.f, "", 0, 2)
					+ " (g=" + formatFloat(ranked[z].gain, "", 0, 1)
					+ " m=" + formatFloat(ranked[z].mCost, "", 0, 0)
					+ " t=" + formatFloat(ranked[z].tCost, "", 0, 0) + ")";
			}
			AiLog(ln);
		}
	}
	// THE SEAT PLAN DECIDES (apex_seat_plan 1; todo/seat-plan.md): its job for this hand, unless an emergency or a
	// defence kind under its share holds it; an economy start the plan did not admit is not taken.
	if (SeatPlanOn() && !emergency && (why != "plantfirst") && !(BgOn() && (why == "biggun"))) {   // apex-patch (local) 203: the plan's job does not replace the big cannon's order
		SeatPlanUpdate();
		IUnitTask@ planT = SeatPlanDispatch(unit, ranked, top);
		if (planT !is null)
			return planT;
		@top = SeatPlanFilterTop(ranked, top);
	}
	if (top is null) {
		if (ai.frame >= gNextIdleLog) {
			gNextIdleLog = ai.frame + 30 * SECOND;
			AiLog("apex: decide " + unit.circuitDef.GetName() + " #" + unit.id
				+ " -> floor (no positive want)");
		}
		gDrsExit = DRS_NOWANT;   // apex-patch (local) 201: starts the rest (DrsNote)
		if ((gDrsNilId == int(unit.id)) && (gDrsNilAt == ai.frame))
			return null;   // 201: DrsSkip asked the floor for this hand in this very frame and it had nothing
		return IdleFloor(unit, "no positive want");
	}

	gWantEmaV = (gWantEmaV <= 0.f) ? top.value
			: (0.9f * gWantEmaV + 0.1f * top.value);
	if ((top.kind == WK_PROTECT) && (top.spotId == PROT_DEF)) {
		++gDmWon;
		if (why == "draw")
			++gDfTopDraw;
		else
			++gDfTopHoist;
		TobPathNote(why, top);
	}
	TobPathLog();
	LabNanoNoteTop(top);
	if (Air::EveryOn()) {
		float altV = 0.f;
		for (uint z = 0; (z < ranked.length()) && (z < 2); ++z) {
			if (ranked[z] !is top) {
				altV = ranked[z].value;
				break;
			}
		}
		Air::EvNoteElection(top.value, altV,
			(top.kind == WK_PLANT) && (top.def !is null) && AirPlant(int(top.def.id)));
	}
	ValMixNote(ranked, top);
	HelpStatNote(ranked, top);
	{ const double _tSp = Perf::T0(); SeatPlanUpdate(); SeatPlanNote(unit, top); Perf::Add("dec.seatplan", _tSp); }
	if (PersOn())
		PersNoteTop(top);
	// The decide/exec lines are ~20-term concatenations that run at apex_perf=0
	// like everything else; nothing said what they cost.
	const double _tLog = Perf::T0();
	if (DecideLogOn())
		AiLog("apex: decide t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
			+ " -> " + CatName(CategoryOf(top.kind))
			+ "/" + KindName(top.kind) + ":" + ((top.def is null) ? "-" : top.def.GetName())
			+ " v=" + formatFloat(top.value * 1000.f, "", 0, 2)
			+ " (gain=" + formatFloat(top.gain, "", 0, 2)
			+ " m=" + formatFloat(top.mCost, "", 0, 0)
			+ " t=" + formatFloat(top.tCost, "", 0, 0) + ")"
			+ " nn=" + formatFloat(top.nnMult, "", 0, 3)
			+ " why=" + why
			+ ((next is null) ? " over nothing"
				: (" over " + CatName(CategoryOf(next.kind)) + "/" + KindName(next.kind)
					+ " v=" + formatFloat(next.value * 1000.f, "", 0, 2))));
	PriceCard(unit, top, next, why);
	Perf::Add("dec.log", _tLog);
	const double _tPost = Perf::T0();

	// THE COMMANDER NEVER TAKES EXPOSED WORK: his death is the game, so a
	// want's exposure is a cost HE pays at game-loss scale (measured: com
	// died at 15:00 building an LLT at a naked forward mex, medium anchor
	// t000 -- the insurance priced the mex's risk and forgot the asker's).
	const bool isComm = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	// A refused winner is removed; then his adage (2026-09-11): "if you
	// don't know what to do, make energy... or converters". The best economy
	// want left is hoisted, and only a list with none rolls the draw again --
	// falling through to ranked[1] was the value argmax, half of all
	// executions.
	const bool redraw = !aaPanic && !superPush && !coverPush && !floorPush;
	const int topKind = (ranked.length() > 0) ? ranked[0].kind : -1;
	const string topDef = ((ranked.length() > 0) && (ranked[0].def !is null))
			? ranked[0].def.GetName() : "-";
	Perf::Add("dec.post", _tPost);
	if (DecideLogOn())
		NnSnapshot(unit, ranked);
	const uint rankedN = ranked.length();
	for (uint depth = 0; ranked.length() > 0; ++depth) {
		const uint i = 0;
		bool refused = false;
		// THE COMMANDER STAYS HOME: one leash (ComFar) for the election, the
		// floor and the chase. Extraction is NOT exempt (a 0.45-value mex
		// 1900 elmo out won a draw and that walk killed him, watched
		// 2026-09-05).
		// Not a job where he already stands: the leash guards the walk out,
		// and refusing it sent him home from the water with the tube unbuilt.
		// ...except a claim where nothing can kill him (his 2026-10-05), escorted.
		// apex-patch (local) 129: 123's sea yard is at a spot the user named, up to 2,600 from home (seat 5): the leash
		// refused all three tries and seat 5 never opened at sea (2026-12-18 game).
		const bool isSeaYard = (depth == 0) && ((why == "isthsea") || IsSeaWhy(why));   // 193: and its turrets
		if (isComm && !isSeaYard && ComLeashed(unit, ranked[i], ranked[i].pos)) {
			if (ai.frame >= gComFwdLogAt + 30 * SECOND) {
				gComFwdLogAt = ai.frame;
				AiLog("apex: com-fwd skip t=" + ai.teamId + " "
					+ KindName(ranked[i].kind) + " at="
					+ int(ranked[i].pos.x) + "," + int(ranked[i].pos.z)
					+ " ff=" + formatFloat(Military::ForwardFraction(ranked[i].pos), "", 0, 2)
					+ " home=" + (Builder::gHomeSet ? int(ranked[i].pos.distance2D(Builder::gHomePos)) : -1)
					+ " (sampled 30s)");
			}
			refused = true;
		}
		// A want priced at nothing is not built (his 12-05): the fall-through took a tech want at v=0.00 once everything
		// above it was refused, and raised an air plant at minute 2.5.
		// apex-patch (local) 120: a forced front tower (108's heavy and screen, 111's leak tower, 113's commander LLT) is
		// hoisted for where it stands, not for its price, and is often priced at exactly 0: skipped here, it was never
		// booked and the next hand was sent again (2026-12-18: 158 of 213 heavy and 85 of 124 screen hoists dropped).
		const bool isKeep = (depth == 0) && coverPush && (IsSeaWhy(why) || (why == "isthbeach"));   // apex-patch (local) 193: the sea seat's yard and turrets; 198: and its beach turrets
		const bool fzKeep = isKeep || ((depth == 0) && coverPush && HfKeepWhy(why)
				&& (ai.GetTunable("apex_front_zero_keep", TUNE_FRONT_ZERO_KEEP) > 0.f))
				|| ((depth == 0) && superPush && (why == "biggun") && BgOn());   // apex-patch (local) 203 (D2): the hoisted super cannon is priced near 0 and was dropped here, never ordered
		if (!refused && !fzKeep && (ranked[i].value * 1000.f < 0.005f)) {
			if (ai.frame >= gNextZeroWantLog) {
				gNextZeroWantLog = ai.frame + 30 * SECOND;
				AiLog("apex: zero-want skip t=" + ai.teamId + " " + KindName(ranked[i].kind) + " by " + unit.circuitDef.GetName());
			}
			refused = true;
		}
		// The hoists insert after the ranking filtered; the seat's limit holds for them too.
		if (!refused && !isKeep && EcoSeatStrict() && !(ranked[i] is gIlLast) && !(ranked[i] is gSjLast) && !(ranked[i] is gIplLast) && !EcoSeatKeeps(ranked[i])) {   // 126: island wants kept; 228: and the plateau claim
			EcoSeatRefuse(ranked[i]);
			refused = true;
		}
		IUnitTask@ t = null;
		if (!refused) {
			const double _tExec = Perf::T0();
			gExecWhy = (depth == 0) ? why : "fall";
			gExecRunnerV = (ranked.length() > 1) ? ranked[1].value : 0.f;
			gExecWantV = ranked[i].value;
			if (isKeep)
				IsSeaTried(why);   // 193
			@t = ExecuteWant(unit, ranked[i]);
			if (t !is null)
				BoardStarted(ranked[i], t);
			gExecRunnerV = -1.f;
			gExecWantV = -1.f;
			// A CONFIRMATION THAT ANSWERS THE SAME BUILD TYPE KEEPS THE JOB IN HAND. IBuilderTask::Reevaluate
			// keeps the current task whenever the answer is a builder task of its own type, so the new one was
			// never assigned and died as an orphan (his scav 8v8: ~580 radar tasks a game, why=?). Dropped here.
			// The task being confirmed, from the C++ (unit.task is hidden then: sameType read 0); null outside
			// a confirmation, so an idle hand's election is untouched.
			IUnitTask@ curT = aiBuilderMgr.ReelectTask();
			if ((t !is null) && (curT !is null) && (curT !is t) && !curT.IsDead()
				&& (curT.GetType() == Task::Type::BUILDER) && (t.GetType() == Task::Type::BUILDER)
				&& (curT.GetBuildType() == t.GetBuildType()))
			{
				if ((Requests::Workers(t) == 0) && (t.target is null)) {
					const bool bgPrevRel = Requests::gReleasing;   // apex-patch (local) 203: a fresh duplicate dropped here is no failed site
					if (BgOn())
						Requests::gReleasing = true;
					t.Abort();
					Requests::gReleasing = bgPrevRel;
				}
				@t = curT;
				++gSameTypeKeep;
			}
			Perf::Add("exec.want", _tExec);
			// The name is built whether or not anyone is profiling, and the
			// concat plus KindName ran on every execution at apex_perf=0.
			if (Perf::On())
				Perf::Add("xk." + KindName(ranked[i].kind), _tExec);
		}
		if (t !is null) {
			T2EcoNoteExec(unit, ranked[i], (depth == 0) ? why : "fall");
			if ((depth == 0) && ((why == "heavyfront") || (why == "heavyscreen")))   // apex-patch (local) 108f
				HfNoteOrder(ranked[i].pos, why == "heavyfront");
			if ((depth == 0) && (why == "spillfront"))   // apex-patch (local) 249
				SpfrNoteOrder(ranked[i].kind == WK_PROTECT);
			if ((depth == 0) && (why == "spilloutpost"))   // apex-patch (local) 250: the 10 s gap runs from the order, not the offer
				SpoNoteOrder(OgrAskSlot(unit));
			if ((depth == 0) && (why == "comllt")) {   // apex-patch (local) 113
				gCfLltDone = true;
				gCfLltAt = ai.frame;
				gCfLltSite = ranked[i].pos;
				gCfLltSiteOk = true;
				AiLog(Factory::T() + "apex: com-llt t=" + ai.teamId + " ev=exec at=" + int(ranked[i].pos.x) + ","
					+ int(ranked[i].pos.z));
			}
			if ((depth == 0) && (why == "isthjoin")) {   // apex-patch (local) 132
				if ((t.buildDef !is null) && (ranked[i].def !is null) && (t.buildDef.id == ranked[i].def.id))
					gSjTryAt = ai.frame;   // not when the same-type keep swapped in another task
				const AIFloat3 sjSite = t.GetBuildPos();
				AiLog(Factory::T() + "apex: isth-join t=" + ai.teamId + " seat=" + gSjSeat + " ev=exec at="
					+ int(ranked[i].pos.x) + "," + int(ranked[i].pos.z) + " site=" + int(sjSite.x) + "," + int(sjSite.z)
					+ " off=" + int(sjSite.distance2D(ranked[i].pos)) + " by=" + unit.circuitDef.GetName());
			}
			if ((depth == 0) && (why == "isthbeach") && (ranked[i] is gIsbLast) && ((t.buildDef is null)
					|| ((ranked[i].def !is null) && (t.buildDef.id == ranked[i].def.id))))   // apex-patch (local) 198: only what the unit keeps (not a same-type swap)
				IsbNoteExec(unit, ranked[i], t);
			if ((depth == 0) && (why == "isthplat") && (ranked[i] is gIplLast) && (ranked[i].kind == WK_AIRDEF))   // apex-patch (local) 228
				AiLog(Factory::T() + "apex: isth-plat t=" + ai.teamId + " ev=aa at=" + int(ranked[i].pos.x) + "," + int(ranked[i].pos.z)
					+ " by=" + unit.circuitDef.GetName());
			if ((depth == 0) && (why == "isthisle"))   // apex-patch (local) 126
				AiLog(Factory::T() + "apex: isth-isle t=" + ai.teamId + " seat=" + gIsSeat + " ev=build what="
					+ ((ranked[i].def is null) ? "-" : ranked[i].def.GetName()) + " at=" + int(ranked[i].pos.x) + ","
					+ int(ranked[i].pos.z) + " by=" + unit.circuitDef.GetName());
			if ((depth == 0) && ((why == "isthsea") || (why == "isthnano"))) {   // apex-patch (local) 123
				if (why == "isthnano")
					++gIsNanoN;
				AiLog(Factory::T() + "apex: isth-sea t=" + ai.teamId + " seat=" + gIsSeat + " ev="
					+ ((why == "isthsea") ? "yard" : "nano") + " n=" + gIsNanoN + " at=" + int(ranked[i].pos.x) + ","
					+ int(ranked[i].pos.z) + ((gIsBackup != gIsNear) ? " backup" : ""));
			}
			if ((BgOn() || TgpOn()) && (ranked[i].kind == WK_SUPER) && (ranked[i].def !is null) && (t.buildDef !is null)
					&& (t.buildDef.id == ranked[i].def.id) && BgOrderClass(int(ranked[i].def.id)))   // 205: and a launcher
				BgNoteOrder(t, unit);   // apex-patch (local) 203 (D5): who was given the order
			if ((depth == 0) && BgOn()) {   // apex-patch (local) 203
				if ((why == "biggun") && (ranked[i].def !is null) && (t.buildDef !is null) && (t.buildDef.id == ranked[i].def.id)) {
					RgnOrdered();   // held 10 s from the order that was taken, not from the one that was wanted
					AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " order " + ranked[i].def.GetName() + " at="
						+ int(ranked[i].pos.x) + "," + int(ranked[i].pos.z) + " by=" + unit.circuitDef.GetName() + " #" + unit.id);
				} else if (why == "bgcrew")
					BgHelpSent(unit, ranked[i], t);
			} else if ((depth == 0) && TgpOn() && (why == "bgcrew"))   // apex-patch (local) 205: a launcher's crew, with the cannons' switch off
				BgHelpSent(unit, ranked[i], t);
			if (ranked[i].kind == WK_MEXUP)
				++gMuStarted;
			// The execution just changed the counts that priced this kind --
			// every cached answer of it is stale now, whoever asked.
			MemoEvictKind(ranked[i].kind, (ranked[i].kind == WK_MEX) ? ranked[i].spotId : -1);
			// Price tag on the job, so idle hands can later rank what is in
			// flight by what the market paid for it (floor.as).
			// An eco assist's join returns the frame's own task: its price stays the frame's.
			if (IsAssistEco(ranked[i]))
				AssistEcoTaken(ranked[i], ranked);
			else
				NoteJob(t, ranked[i]);
			EcoSeatNoteJob(ranked[i]);
			StepWon(unit, ranked[i]);
			DefRoleExecuted(unit, ranked[i]);
			if ((ranked[i].kind == WK_MEX)
				|| ((ranked[i].kind == WK_RECLAIM) && (ranked[i].spotId == RCM_SPOT)))
				NoteClaim(unit, ranked[i]);
			if ((depth == 0) && (why == "comself"))
				++gComSelfExec;
			EdExecNote(ranked[i], edDj, edCov, edBf, edFieldDraw, edBfSlot);
			// A metal-field extractor executes as a converter (execute.as) but is the opening's extractor step: read as a
			// converter, a MEX2 opening never reached its lab (11-11 gate: commander only, 52 extractors at minute 12).
			const bool fieldMexDone = (ranked[i].kind == WK_CONVERT) && (ranked[i].spotId < 0) && (ranked[i].def !is null)
				&& (Catalog::gExtractsM[int(ranked[i].def.id)] > 0.f);
			OpenNoteExec(isComm, fieldMexDone ? WK_MEX : ranked[i].kind);
			if (isComm && ((ranked[i].kind == WK_MEX) || (ranked[i].kind == WK_ENERGY) || (ranked[i].kind == WK_GEO)
					|| (ranked[i].kind == WK_CONVERT)))
				++gCfEcoN;   // apex-patch (local) 122: the commander's eco buildings, for its LLT
			ComFlipNote(unit, ranked[i], t, (depth == 0) ? why : "fall");
			// What was EXECUTED, not what was drawn -- the decide line above
			// prints ranked[0] even when the executor refuses it, so audits
			// counting decides overcount every refused want. pick>0 is a
			// fallthrough past the drawn winner.
			if (!isComm) {
				ExpandFarNoteElect(ranked[i].kind);
				ErNoteExec(ranked[i].kind);
				OpoJobNote(unit, ranked[i]);   // apex-patch (local) 216: the job an outpost hand starts, and its distance to its outpost
			}
			if (DecideLogOn())
				AiLog("apex: exec t=" + ai.teamId + " " + unit.circuitDef.GetName()
					+ " #" + unit.id + " " + KindName(ranked[i].kind) + ":"
					+ ((ranked[i].def is null) ? "-" : ranked[i].def.GetName())
					+ " pick=" + depth
					+ " at=" + int(ranked[i].pos.x) + "," + int(ranked[i].pos.z)
					+ ExecTaskAt(t, ranked[i]));
			if (DecideLogOn())
				NnRecord(unit, ranked[i], depth, why);
			CalibNoteExec(ranked[i]);
			OppNoteExec(unit, ranked[i].kind, (i == 0) ? ((ranked.length() > 1) ? ranked[1] : null) : ranked[0]);
			if ((int(unit.id) >= 0) && (int(unit.id) < int(gIncTask.length()))) {
				@gIncTask[int(unit.id)] = t;
				gIncVal[int(unit.id)] = ranked[i].value / ranked[i].nnMult;
				gIncGain[int(unit.id)] = ranked[i].gain;
				gIncGun[int(unit.id)] = (depth == 0)
						&& (isKeep || (why == "cover") || (why == "aa") || (why == "defpanic")
							|| (BgOn() && ((why == "biggun") || (why == "bgcrew")))   // apex-patch (local) 203: the walk to the big cannon and the hand sent to help it are held
								|| (TgpOn() && (why == "bgcrew"))   // 205: and to a launcher
							// apex-patch (local) 118: the forced front-tower order, priced near 0, was dropped by the next election
							|| (((why == "heavyfront") || (why == "heavyscreen") || (why == "leaktower") || (why == "raidpost") || (why == "gantguard"))   // 142; 159
								&& (ranked[i].kind == WK_PROTECT) && (ranked[i].spotId == PROT_DEF)
								&& (ai.GetTunable("apex_front_hold", TUNE_FRONT_HOLD) > 0.f))
							// apex-patch (local) 249: the front's dome keeps its order on re-election like the heavy it shields
							|| ((why == "spillfront") && (ranked[i].kind == WK_PROTECT) && (ranked[i].spotId == PROT_SHIELD)
								&& (ai.GetTunable("apex_front_hold", TUNE_FRONT_HOLD) > 0.f))
							// apex-patch (local) 250: the outpost kit's plant or generator keeps its order on re-election (a price of 1 would lose it)
							|| ((why == "spilloutpost") && ((ranked[i].kind == WK_PLANT) || (ranked[i].kind == WK_ENERGY))
								&& (ai.GetTunable("apex_front_hold", TUNE_FRONT_HOLD) > 0.f)));
				// The walk this job started with, so a later election can ask
				// how much of it has already been paid.
				const AIFloat3 tp0 = t.GetBuildPos();
				gIncWalk0[int(unit.id)] = OnMap(tp0) ? unit.GetPos(ai.frame).distance2D(tp0) : 0.f;
			}
			if ((depth == 0) && (why == "gantguard") && (ranked[i].kind == WK_PROTECT) && (ranked[i].spotId == PROT_DEF))
				GgcTowerIssued(ranked[i].pos, ranked[i].def);   // apex-patch (local) 142 fixup: pending once issued
			CrewPublish(unit, ranked);
			return t;
		}
		if (!refused && (uint(ranked[i].kind) < gExecFail.length()))
			++gExecFail[ranked[i].kind];
		if ((ranked[i].kind == WK_PLANT) && (ai.frame >= gPlantRefLogAt)) {
			gPlantRefLogAt = ai.frame + 10 * SECOND;
			AiLog("apex: plant-refused t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
				+ " " + ((ranked[i].def is null) ? "-" : ranked[i].def.GetName()) + " depth=" + depth
				+ " why=" + why + " leashed=" + (refused ? 1 : 0) + " verdict=" + Requests::gLastWhat
				+ " at=" + int(ranked[i].pos.x) + "," + int(ranked[i].pos.z));
		}
		if ((depth == 0) && (why == "biggun") && BgOn()) {   // apex-patch (local) 203 (D6): the order the hoist wanted and nobody took, and the verdict
			if (refused)
				BgRefusedLog(unit, ranked[i], "pre");
			else
				BgRefusedLog(unit, ranked[i], Requests::gLastWhat);
		}
		NoteRefused(unit, ranked[i]);
		// The stall's answer refused: the interrupt that freed this builder
		// will fire again on whatever the fallthrough starts (five in 500
		// frames, watched), so the verdict is worth a line.
		if (!refused && (depth == 0) && (why == "estall") && (ai.frame >= gStallRefuseLogAt)) {
			gStallRefuseLogAt = ai.frame + 3 * SECOND;
			AiLog("apex: stall-answer refused t=" + ai.teamId + " " + unit.circuitDef.GetName()
				+ " #" + unit.id + " " + ((ranked[0].def is null) ? "-" : ranked[0].def.GetName())
				+ " verdict=" + Requests::gLastWhat);
		}
		ranked.removeAt(0);
		// Converters while energy is being thrown away, else energy: the
		// first pass took energy by price and doubled the waste (Isthmus
		// 20.7% -> 41.9%).
		const int ecoKind = (gESurplusEma > 1.f) ? WK_CONVERT : WK_ENERGY;
		int ecoAt = -1;
		for (uint e = 0; (e < ranked.length()) && (ecoAt < 0); ++e) {
			if (ranked[e].kind == ecoKind)
				ecoAt = int(e);
		}
		for (uint e = 0; (e < ranked.length()) && (ecoAt < 0); ++e) {
			if ((ranked[e].kind == WK_ENERGY) || (ranked[e].kind == WK_CONVERT))
				ecoAt = int(e);
		}
		const bool eco = (ecoAt >= 0);
		if ((ecoAt > 0) && !(defRole && DefRoleWant(ranked[0]))) {
			Want@ ew = ranked[uint(ecoAt)];
			ranked.removeAt(uint(ecoAt));
			ranked.insertAt(0, ew);
		}
		if (!eco && redraw && (ranked.length() > 1))
			CategoryDraw(unit, ranked, depth + 1, elecAt);
	}
	// EVERY RANKED WANT REFUSED. The decide line above names what ranked
	// first, NOT what got built -- so a builder can log a decision every
	// update and hold no task at all, which is what sitting on a full bank
	// looks like from the inside. Nothing else reports the fall-through.
	++gExecNone;
	if (ai.frame >= gNextExecLog) {
		gNextExecLog = ai.frame + 30 * SECOND;
		string ln = "apex: exec-refused t=" + ai.teamId
				+ " allNull=" + gExecNone + " |";
		for (uint k = 0; k < gExecFail.length(); ++k) {
			if (gExecFail[k] > 0)
				ln += " " + KindName(int(k)) + "=" + gExecFail[k];
		}
		AiLog(ln);
	}
	// The commander's refusals by name: his stills are what he watches.
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && (ai.frame >= gNextComRefuseLog)) {
		gNextComRefuseLog = ai.frame + 5 * SECOND;
		AiLog("apex: com-refused t=" + ai.teamId + " top=" + KindName(topKind)
			+ ":" + topDef + " verdict=" + Requests::gLastWhat
			+ " ranked=" + rankedN);
	}
	// ...and a refused election is still an idle constructor, which is the
	// exit that actually fires (measured: 472 all-refused elections in one
	// game against zero of the no-want exit above).
	DefRoleForget(int(unit.id));
	gDrsExit = DRS_REFUSED;   // apex-patch (local) 201
	return IdleFloor(unit, "all wants refused");
}

void EdInsertByValue(array<Want@>@ ranked, Want@ w)
{
	uint at = 0;
	while ((at < ranked.length()) && (ranked[at].value >= w.value))
		++at;
	ranked.insertAt(at, w);
}

// apex_defjoin_price: the assist to a tower in flight, priced at what finishing
// it sooner is worth. Our hand b on a crew of B brings the tower forward by
// rem*b/(B(B+b)) over a stint of rem/(B+b): a rate of towerGain*b/B.
Want@ DefJoinOffer(CCircuitUnit@ unit, array<Want@>@ ranked)
{
	CCircuitUnit@ saveT = gAssistTarget;
	const Id saveId = gAssistTargetId;
	const int saveS = gAssistGuardS;
	Want@ w = ProposeUnlockAssist(unit, true);
	CCircuitUnit@ boss = gAssistTarget;
	const Id bossId = gAssistTargetId;
	const int bossS = gAssistGuardS;
	@gAssistTarget = saveT;
	gAssistTargetId = saveId;
	gAssistGuardS = saveS;
	if ((w is null) || (w.kind != WK_ASSIST) || (boss is null) || (w.def is null))
		return null;
	const int priced = DefJoinPrice(unit, ranked, w, boss, bossId);
	if (priced == 0)
		++gEdDjNoGain;
	if (priced <= 0)
		return null;
	EdInsertByValue(ranked, w);
	@gDjTarget = boss;
	gDjTargetId = bossId;
	gDjGuardS = bossS;
	++gEdDjOffer;
	gEdDjV += w.value * 1000.f;
	return w;
}

// Prices the join w in place: 1 priced, 0 the tower's worth is unknown, -1 no build power.
int DefJoinPrice(CCircuitUnit@ unit, array<Want@>@ ranked, Want@ w, CCircuitUnit@ boss, const Id bossId)
{
	const int bi = int(bossId);
	const int td = int(w.def.id);
	IUnitTask@ job = null;
	float towerG = 0.f;
	if ((bi >= 0) && (bi < int(gIncTask.length())) && (gIncTask[bi] !is null)
		&& !gIncTask[bi].IsDead() && (gIncTask[bi].buildDef !is null)
		&& (int(gIncTask[bi].buildDef.id) == td)) {
		@job = gIncTask[bi];
		towerG = gIncGain[bi];
	}
	if ((job is null) && (boss.task !is null) && (boss.task.GetType() == Task::Type::BUILDER))
		@job = boss.task;
	if (towerG <= 0.f) {
		// the founder's price is unknown: what a tower of that kind is worth now
		float anyG = 0.f;
		for (uint i = 0; i < ranked.length(); ++i) {
			if ((ranked[i].kind != WK_PROTECT) || (ranked[i].def is null))
				continue;
			if (int(ranked[i].def.id) == td) {
				towerG = ranked[i].gain;
				break;
			}
			if (ranked[i].gain > anyG)
				anyG = ranked[i].gain;
		}
		if (towerG <= 0.f)
			towerG = anyG;
	}
	if (towerG <= 0.f)
		return 0;
	const int uid = int(unit.circuitDef.id);
	const float b = Catalog::gBuildPower[uid];
	float crewB = 0.f;
	float prog = 0.f;
	if (job !is null) {
		array<CCircuitUnit@>@ on = job.GetUnits();
		for (uint i = 0; (on !is null) && (i < on.length()); ++i)
			if ((on[i] !is null) && (on[i].id != unit.id))
				crewB += Catalog::gBuildPower[int(on[i].circuitDef.id)];
		crewB += float(GuardsOnJob(job)) * b;
		prog = Requests::Progress(job);
	}
	if (crewB <= 1.f)
		crewB = Catalog::gBuildPower[int(boss.circuitDef.id)];
	if ((b <= 0.f) || (crewB <= 0.f))
		return -1;
	float remSec = Catalog::BuildSecondsAt(td, crewB + b) * (1.f - prog);
	const float spd = Catalog::gSpeed[uid];
	float walkSec = (spd > 1.f) ? (unit.GetPos(ai.frame).distance2D(w.pos) / spd) : 30.f;
	w.gain = towerG * b / crewB;
	w.mCost = 1.f;
	if (Requests::JoinArriveOn() && (job !is null)) {
		// The hand's stint starts at its arrival; the tower may be up by then.
		if (Requests::JoinWorthTask(-1, unit, job, towerG) <= 0.f)
			return 0;
		remSec = Requests::gJaOcc;
		walkSec = Requests::gJaArrive;
		w.mCost += Requests::gJaRisk;
	}
	w.tCost = (walkSec + remSec) * WageOf(unit) + w.gain * walkSec;
	w.walkSec = walkSec;
	w.value = w.gain / (w.mCost + w.tCost);
	return 1;
}

// Shadow of the defjoin hoist: what the election would take were the join priced
// like DefJoinOffer prices it, against the auction's own best. No behaviour.
void DefJoinShadow(CCircuitUnit@ unit, array<Want@>@ ranked, Want@ ua)
{
	if ((gAssistTarget is null) || (ua.def is null))
		return;
	++gSdjFired;
	Want sw;
	sw.kind = ua.kind;
	@sw.def = ua.def;
	sw.pos = ua.pos;
	sw.spotId = ua.spotId;
	if (DefJoinPrice(unit, ranked, sw, gAssistTarget, gAssistTargetId) <= 0) {
		++gSdjNoPrice;
		return;
	}
	Want@ best = null;
	for (uint i = 0; i < ranked.length(); ++i)
		if ((best is null) || (ranked[i].value > best.value))
			@best = ranked[i];
	gSdjHoistV += ua.value * 1000.f;
	gSdjJoinV += sw.value * 1000.f;
	++gSdjPriced;
	if ((best is null) || (sw.value >= best.value)) {
		++gSdjAgree;
		gSdjShadowV += sw.value * 1000.f;
		return;
	}
	gSdjShadowV += best.value * 1000.f;
	const string bk = CatName(CategoryOf(best.kind)) + "/" + KindName(best.kind);
	int ki = gSdjKinds.find(bk);
	if (ki < 0) {
		gSdjKinds.insertLast(bk);
		gSdjKindN.insertLast(0);
		ki = int(gSdjKinds.length()) - 1;
	}
	++gSdjKindN[uint(ki)];
	if (gSdjEx.length() < 3)
		gSdjEx.insertLast(unit.circuitDef.GetName() + "#" + unit.id
			+ " assist:" + ua.def.GetName() + "@" + formatFloat(sw.value * 1000.f, "", 0, 2)
			+ ">" + bk + ":" + ((best.def !is null) ? best.def.GetName() : "-")
			+ "@" + formatFloat(best.value * 1000.f, "", 0, 2));
}

void EdExecNote(Want@ w, Want@ dj, Want@ cov, Want@ bf, bool fieldDraw, int bfSlot)
{
	if (w is null)
		return;
	if ((dj !is null) && (w is dj))
		++gEdDjWin;
	if ((cov !is null) && (w is cov)) {
		++gEdCovWin;
		++gCovPicked;
	}
	if ((bf !is null) && (w is bf)) {
		++gEdBfWin;
		if ((bfSlot >= 0) && (uint(bfSlot) < gBfTakenAt.length()))
			gBfTakenAt[uint(bfSlot)] = ai.frame;
		if (gBfSlot == bfSlot)
			gBfSlot = -1;
		++gBaseFrontHits;
		Military::DangerNotePush();
	}
	if (fieldDraw && ((w.kind == WK_PROTECT) || (w.kind == WK_SENSE)) && FieldSite(w.pos))
		++gEdFieldWin;
}


}  // namespace Market
