namespace Brain {

// The per-election work slice for one factory line's batch, in microseconds.
// 1 ms keeps the worst factory frame near the cost of a single order instead of
// sixteen of them; the remaining slots are ordered by the next election, a
// frame or two later, which the build-seconds window cannot notice.
const int BATCH_SLICE_US = 1000;

//------------------------------------------------------------------------------
// THE PRODUCTION EXECUTOR. KILL PHASE (docs/how-it-works.md): the quota
// machinery is gone; what remains is the line MECHANICS -- adoption, the
// Wait-hold, the recruit abort and sweep, and the sent-ledger. Every factory
// line is taken and held; Market::ConOrderFor hands this executor its orders.
// Nothing here computes what to build.
//
// A line is kept fed a WINDOW of work rather than a single order: the Wait
// task ignores OnUnitIdle, so a line that finishes its last unit sits idle
// until the timeout re-elects it.
//
// THE TWO SCHEMES CANNOT SHARE A FACTORY. CRecruitTask::Finish() calls
// Cancel(), which CmdRemoves every build order still queued, so one recruit
// task on a driven line wipes whatever the executor ordered. A driven line is
// held on a Wait task and answered by nothing else.
//------------------------------------------------------------------------------

// The Wait task's timeout, in frames. When it expires the factory goes idle and
// AiMakeTask is called for it again, which is our re-entry point.
const int FQ_WAIT = 10 * SECOND;   // 30 made one unit per ~25s: the line idled on its own hold

array<Id> gFQId;                 // factories we drive, by id
array<CCircuitUnit@> gFQFac;     // ...and their handles, parallel to gFQId
array<int> gFQSeen;              // ...and the queue depth we last observed
array<int> gFQAt;                // ...and the frame we last sent one an order
array<int> gFQEvt;               // ...and the frame the line last did ANYTHING
array<float> gFQOutM;            // ...and the army metal it delivered, decaying over the fill window
array<int> gFQOutAt;             // ...as of this frame
array<float> gFQConT;            // ...and the build time it spent on constructors and on army, on the same clock
array<float> gFQArmT;
array<int> gFQDoneAt;            // ...and the frame its last unit left the pad
array<float> gFQDeadS;           // ...and its measured pad seconds per unit beyond the lathe's own, -1 unmeasured

// EVERY ORDER STILL OUTSTANDING, as a flat FIFO of (line, def) pairs, retired
// only when the unit is FINISHED. Reads lag sends by a whole order window
// (AICallback.cpp), so CountQueued cannot retire an entry -- it reads zero for
// work that is really on the line, and retiring on it made the ledger
// undercount and the line over-order.
array<int> gFQPendLine;
array<CCircuitDef@> gFQPendDef;
array<int> gFQPendAt;            // ...and the frame each was sent

int gFQOrders = 0;               // build orders issued, all lines
float gFQArmyM = 0.f;            // army metal ordered, all lines
int gFQConN = 0;                 // constructors ordered
int gFQCeilConN = 0;             // ...of them reaching the ceiling tier
int gFQMilReq = 0;               // military task requests, see NoteMilRequest
int gFQLost = 0;                 // orders presumed lost
int gNextFQLog = 0;
int gFQIdleLog = 0;

// Plants idle because nothing they build is wanted, and since when. A stall
// or a jam is not this: those are not the plant's own uselessness.
array<Id> gPlantIdleId;
array<int> gPlantIdleSince;

void NotePlantIdle(Id id, bool idle)
{
	for (uint i = 0; i < gPlantIdleId.length(); ++i) {
		if (gPlantIdleId[i] != id)
			continue;
		if (!idle) {
			gPlantIdleId.removeAt(i);
			gPlantIdleSince.removeAt(i);
		}
		return;
	}
	if (idle) {
		gPlantIdleId.insertLast(id);
		gPlantIdleSince.insertLast(ai.frame);
	}
}

int PlantIdleS(Id id)
{
	for (uint i = 0; i < gPlantIdleId.length(); ++i)
		if (gPlantIdleId[i] == id)
			return (ai.frame - gPlantIdleSince[i]) / SECOND;
	return 0;
}
int gFQBatchLog = 0;

void PendAdd(int line, CCircuitDef@ d)
{
	gFQPendLine.insertLast(line);
	gFQPendDef.insertLast(d);
	gFQPendAt.insertLast(ai.frame);
	Market::AatNotePend(d);
}

int PendCount(int line, CCircuitDef@ d)
{
	int n = 0;
	for (uint i = 0; i < gFQPendLine.length(); ++i) {
		if ((gFQPendLine[i] == line) && ((d is null) || (gFQPendDef[i] is d)))
			++n;
	}
	return n;
}

// Orders SENT for this def on any line and not yet visible as a unit. The
// count of what we own lags a send by the whole walk window, so any "read what
// we have, top it up" demand issues one order per tick for that window --
// measured as nine jammers against a demand of two.
int PendAnyOf(int defId)
{
	int n = 0;
	for (uint i = 0; i < gFQPendDef.length(); ++i) {
		if ((gFQPendDef[i] !is null) && (int(gFQPendDef[i].id) == defId))
			++n;
	}
	return n;
}

// Drop the OLDEST n entries for this line: the queue is FIFO, so the orders that
// have become visible are the ones we sent first.
void PendDrop(int line, int n)
{
	for (uint i = 0; (i < gFQPendLine.length()) && (n > 0); ) {
		if (gFQPendLine[i] == line) {
			gFQPendLine.removeAt(i);
			gFQPendDef.removeAt(i);
			gFQPendAt.removeAt(i);
			--n;
			continue;
		}
		++i;
	}
}

// Lines shift down when one is forgotten, so every stored index must shift too.
void PendReindex(int gone)
{
	for (int i = int(gFQPendLine.length()) - 1; i >= 0; --i) {
		if (gFQPendLine[i] == gone) {
			gFQPendLine.removeAt(i);
			gFQPendDef.removeAt(i);
			gFQPendAt.removeAt(i);
		} else if (gFQPendLine[i] > gone) {
			gFQPendLine[i] -= 1;
		}
	}
}

// What actually builds on this line: the plant's own workertime plus the share
// of the assist turrets standing over the base. Which turret serves which line
// is not tracked; an even share is enough to size a queue with.
// The line's REAL lathe: its own arm plus the nano ring actually reaching it.
// The fleet-average AssistBPShare form under-read a ringed gantry ~2.5x, so
// the batch loop buffered "15 seconds" that drained in six and the line sat
// dry until the next Wait -- his watched "labs weren't making anything" while
// the bank pegged full.
float LineBuildPower(CCircuitUnit@ fac)
{
	if ((fac is null) || (fac.circuitDef is null))
		return 0.f;
	const float own = Catalog::gBuildPower[int(fac.circuitDef.id)];
	if (own <= 0.f)
		return 0.f;
	return own + Market::RingBPAt(fac.GetPos(ai.frame));
}

// Work outstanding on a line, in seconds of that line's own build time.
// `skipHead` drops the oldest entry -- the one the plant is building now.
//
// THE BUFFER IS WHAT MATTERS, NOT THE TOTAL. Measuring total work let a single
// long unit satisfy the target on its own: every unit an armlab makes takes 11
// to 28 seconds, so one order cleared a 15-second bar, and the line went empty
// the moment it finished and stayed empty until the next election (apexearth,
// watched: "we are idle until we queue the next unit"). What must never run
// out is the work standing BEHIND the head.
// Split so the batch loop can take the line's lathe ONCE: LineBuildPower asks
// the engine for the plant's position and sweeps the nano grid around it, and
// the loop below re-took it for all sixteen slots.
float LineSecondsBp(int line, float bp, bool skipHead)
{
	if (bp <= 0.f)
		return 1e9f;
	float sec = 0.f;
	bool head = skipHead;
	for (uint i = 0; i < gFQPendLine.length(); ++i) {
		if ((gFQPendLine[i] != line) || (gFQPendDef[i] is null))
			continue;
		if (head) {          // the ledger is FIFO: the oldest is in progress
			head = false;
			continue;
		}
		sec += Catalog::BuildSecondsAt(int(gFQPendDef[i].id), bp);
	}
	return sec;
}

// Combat metal the lines will have FINISHED within `horizonS`, each line's
// FIFO walked at its own lathe; the part of an order that lands past the
// horizon is not army yet and does not count against the army target.
float PendArmyMWithin(float horizonS)
{
	float m = 0.f;
	for (uint l = 0; l < gFQFac.length(); ++l) {
		const float bp = LineBuildPower(gFQFac[l]);
		if (bp <= 0.f)
			continue;
		float at = 0.f;
		for (uint i = 0; (i < gFQPendLine.length()) && (at < horizonS); ++i) {
			if ((gFQPendLine[i] != int(l)) || (gFQPendDef[i] is null))
				continue;
			const int d = int(gFQPendDef[i].id);
			const float sec = Catalog::BuildSecondsAt(d, bp);
			const float start = at;
			at += sec;
			if (!Catalog::gMobile[d] || Catalog::gBuilder[d]
				|| (Catalog::gPower[d] <= 1.f) || Catalog::gKamikaze[d])
				continue;
			float frac = (sec > 0.f) ? ((horizonS - start) / sec) : 1.f;
			if (frac > 1.f)
				frac = 1.f;
			m += Catalog::gCostM[d] * frac;
		}
	}
	return m;
}

float LineSeconds(int line, CCircuitUnit@ fac, bool skipHead)
{
	return LineSecondsBp(line, LineBuildPower(fac), skipHead);
}

// How deep a line is kept, in seconds of work. Anything under the re-election
// gap is idle time by construction; the margin over it covers the order lag,
// which is a whole window of its own at benchmark speed.
float LineWindow()
{
	const float m = ai.GetTunable("apex_fac_queue", TUNE_FAC_QUEUE);
	return float(FQ_WAIT) / float(SECOND) * ((m > 1.f) ? m : 1.f);
}

bool FacQueueOn()
{
	return ai.GetTunable("apex_fac_queue_brain", TUNE_FAC_QUEUE_BRAIN) > 0.f;
}

int FQIndex(Id id)
{
	for (uint i = 0; i < gFQId.length(); ++i) {
		if (gFQId[i] == id)
			return int(i);
	}
	return -1;
}

// Is this line ours? Factory::AiMakeTask asks before anything else runs.
bool DrivenFactory(CCircuitUnit@ fac)
{
	return (fac !is null) && (FQIndex(fac.id) >= 0);
}

// CCircuitUnit is registered NOCOUNT, so a stored handle is not nulled when the
// engine destroys the unit -- `is null` stays false on freed memory. Every entry
// here must be dropped from AiUnitRemoved, which is what ReleaseFactory does.
void FQForget(Id id)
{
	const int i = FQIndex(id);
	if (i < 0)
		return;
	gFQId.removeAt(i);
	gFQFac.removeAt(i);
	gFQSeen.removeAt(i);
	gFQAt.removeAt(i);
	gFQEvt.removeAt(i);
	gFQOutM.removeAt(i);
	gFQOutAt.removeAt(i);
	gFQConT.removeAt(i);
	gFQArmT.removeAt(i);
	gFQDoneAt.removeAt(i);
	gFQDeadS.removeAt(i);
	PendReindex(i);
}

// A dead factory must not keep its line: ids are reused, and the next unit to
// take this one would silently inherit "the Brain owns this line".
void ReleaseFactory(Id id)
{
	FQForget(id);
}

void AbortRecruitsOn(CCircuitUnit@ fac)
{
	array<IUnitTask@> doomed;
	for (uint i = 0; i < Factory::gQTask.length(); ++i) {
		IUnitTask@ t = Factory::gQTask[i];
		if (t is null)
			continue;
		array<CCircuitUnit@>@ on = t.GetUnits();
		// An UNSTARTED recruit task -- no factory has taken it -- is backlog
		// nothing can ever start once every line is driven.
		if ((on is null) || (on.length() == 0)) {
			doomed.insertLast(t);
			continue;
		}
		for (uint u = 0; u < on.length(); ++u) {
			if (on[u].id == fac.id) {
				doomed.insertLast(t);
				break;
			}
		}
	}
	// Abort() runs AiTaskRemoved, which mutates gQTask -- collect first, then act.
	for (uint i = 0; i < doomed.length(); ++i)
		doomed[i].Abort();
	if (doomed.length() > 0) {
		AiLog(Factory::T() + "apex: facqueue aborted " + doomed.length()
			+ " recruit task(s) still holding " + fac.circuitDef.GetName()
			+ " #" + fac.id);
	}
}

// Take a line and hold it. The first Wait replaces whatever a recruit task left
// on the factory; repeat is turned off because a looping queue is production
// with no target at all. During the kill phase no orders are ever laid.
IUnitTask@ FactoryQueueTask(CCircuitUnit@ fac)
{
	if (!FacQueueOn() || (fac is null))
		return null;

	int line = FQIndex(fac.id);
	if (line < 0) {
		gFQId.insertLast(fac.id);
		gFQFac.insertLast(fac);
		gFQSeen.insertLast(0);
		gFQAt.insertLast(ai.frame);
		gFQEvt.insertLast(ai.frame);
		gFQOutM.insertLast(0.f);
		gFQOutAt.insertLast(ai.frame);
		gFQConT.insertLast(0.f);
		gFQArmT.insertLast(0.f);
		gFQDoneAt.insertLast(-1);
		gFQDeadS.insertLast(-1.f);
		line = int(gFQId.length()) - 1;
		AbortRecruitsOn(fac);
		fac.CmdRepeat(false);
		AiLog(Factory::T() + "apex: facqueue takes " + fac.circuitDef.GetName()
			+ " #" + fac.id + " (CRecruitTask off for this line)");
	}

	// A DROUGHT, not a stale read, is what retires an order the engine never
	// took: nothing visible on the line, nothing finished off it, and nothing
	// sent to it for a minute. NoteProduced is the honest retirement.
	int pend = PendCount(line, null);   // one walk of the ledger, not three
	if ((pend > 0) && (fac.CountQueued(null) == 0)
		&& (ai.frame - gFQEvt[line] > 60 * SECOND))
	{
		gFQLost += pend;
		PendDrop(line, pend);
		pend = 0;
	}

	// KEEP THE LINE FED. One order per election idled the plant for the whole
	// re-election gap after every unit: IWaitTask ignores OnUnitIdle, so
	// nothing looks at a finished line until the Wait times out. The batch is
	// measured as the build SECONDS standing BEHIND the unit in progress, so
	// the plant always has the next order in hand when one completes. Each slot is priced by the market separately, against a ledger
	// that already holds the slots before it -- so a floor satisfied by slot 0
	// does not repeat, and the mix is the market's, not a ratio table's.
	array<CCircuitDef@> batch;
	const int outstanding = pend;
	const float window = LineWindow();
	// The bound is a non-termination guard (a def with no build time), not a
	// cap on production: LineSeconds grows with every slot and ends the loop.
	// TIME-SLICED, NOT JUST BOUNDED BY SLOTS. Filling the whole window in one
	// call is what a 137.8 ms sim frame looks like: measured on Supreme Isthmus
	// v2.1, 1v1 cortex, +100%, minute 31 -- ConOrderFor averages 2.1 ms and
	// peaks at 8.9 ms once the base is large, and sixteen of those land in the
	// same frame. apexearth's standing rule is that no logic does much in ONE
	// sim frame; a throttle has to slice, not merely fire less often.
	//
	// So the batch stops when it has spent its slice and picks up on the next
	// election. Nothing is lost: the window is measured in build SECONDS, so
	// finishing it two or three frames later is invisible to the plant, and the
	// first slot is always ordered so a line can never starve on the budget.
	const double _tBatch = ai.ClockUs();
	// The queue depth is walked ONCE and then carried: every slot appends to the
	// tail of a FIFO, so the new order's own build seconds are the whole change
	// -- except for the first entry on an empty line, which becomes the head
	// skipHead drops.
	const double _tLb = Perf::T0();
	const float lineBp = LineBuildPower(fac);
	int lineHave = pend;
	float lineSec = LineSecondsBp(line, lineBp, true);
	Perf::Add("fq.line", _tLb);
	string stop = "window";
	// Past the slice the rest of the window is drawn from the election's own
	// ranked list: the same mix without the pricing walk, and a line that
	// would otherwise stand one unit deep until the next election.
	bool redraw = false;
	for (int slot = 0; slot < 16; ++slot) {
		if (lineSec >= window)
			break;
		if (!redraw && (slot > 0)
			&& ((ai.ClockUs() - _tBatch) > double(BATCH_SLICE_US))) {
			stop = "slice";
			redraw = true;
		}
		const double _tCo = Perf::T0();
		CCircuitDef@ o = redraw ? Market::RedrawFor(fac, slot)
				: Market::ConOrderFor(fac, line, slot);
		Perf::Add(redraw ? "fq.redraw" : "fq.con", _tCo);
		if (o is null) {
			stop = redraw ? "slice" : ("null:" + Market::gNoOrder);
			break;
		}
		if (Market::TestTurtleSkips(o))
			continue;
		batch.insertLast(o);
		if (slot == 0)
			Market::LabOrderNote(fac, o);
		PendAdd(line, o);
		Market::EcoSeatNoteOrder(o);
		Market::SmallHardNoteOrder(o);
		Market::EarlyBallNoteOrder(o);
		Market::OpenRaceNoteOrder(o);
		Market::CounterMixNoteOrder(o);
		Air::AnsNoteOrder(o);
		if (lineHave > 0)
			lineSec += Catalog::BuildSecondsAt(int(o.id), lineBp);
		++lineHave;
	}
	// AN ELECTION THAT ORDERS NOTHING IS IDLE FACTORY TIME. Logged with the
	// market's own reason, rate-limited per line, because the gap between
	// orders is otherwise invisible.
	if ((batch.length() > 0) && (lineSec < window) && (ai.frame >= gFQBatchLog)) {
		gFQBatchLog = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: facqueue short " + fac.circuitDef.GetName()
			+ " #" + fac.id + " ordered=" + batch.length() + " pend=" + outstanding
			+ " sec=" + int(lineSec) + "/" + int(window) + " stop=" + stop
			+ " us=" + int(ai.ClockUs() - _tBatch));
	}
	NotePlantIdle(fac.id, (batch.length() == 0) && (fac.CountQueued(null) == 0)
		&& (Market::gNoOrder == "no-candidate"));
	if ((batch.length() == 0) && (fac.CountQueued(null) == 0)
		&& (ai.frame >= gFQIdleLog))
	{
		gFQIdleLog = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: facqueue idle " + fac.circuitDef.GetName()
			+ " #" + fac.id + " nothing ordered: "
			+ (Market::gNoOrder.length() > 0 ? Market::gNoOrder : "priced-out"));
	}
	if (batch.length() > 0) {
		// EXACTLY ONE UNIT PER ORDER: a SHIFT append is multiplied by five
		// inside CFactoryCAI, so CmdAppendBuild (an insert at the end) is the
		// append that queues what the market asked for. FIFO, as the ledger
		// assumes: at position 1 every later batch jumped the earlier ones, and
		// on a line kept fed an order waited for ever while the ledger held it
		// pending (rc3-rc2-A9504 t1: a T2 con from 12.8 min, never built).
		uint first = 0;
		// A replace order WIPES the queue it lands on, so it is only safe on a
		// line with nothing outstanding at all -- an order still in flight has
		// not landed yet and would be erased by it.
		if ((outstanding == 0) && (fac.CountQueued(null) == 0)) {
			fac.CmdBuildUnit(batch[0], 1, true);
			first = 1;
		}
		for (uint i = first; i < batch.length(); ++i)
			fac.CmdAppendBuild(batch[i]);
		gFQAt[line] = ai.frame;
		gFQEvt[line] = ai.frame;
		gFQOrders += int(batch.length());
		for (uint bi = 0; bi < batch.length(); ++bi) {
			const int bd = int(batch[bi].id);
			FQNoteLathe(bd);
			if (Catalog::gBuilder[bd]) {
				++gFQConN;
				if (Market::ReachesCeiling(bd))
					++gFQCeilConN;
			} else if (Catalog::gPower[bd] > 1.f) {
				gFQArmyM += Catalog::gCostM[bd];
			}
		}
	}
	// A slice that stopped short comes back next second, not next window:
	// one order outruns the slice, so the line was fed one unit per window.
	const bool cut = (stop == "slice") && (lineSec < window);
	return aiFactoryMgr.Enqueue(TaskS::Wait(false, cut ? SECOND : FQ_WAIT));
}

// Recruit orders nobody can ever start, swept up as they appear -- and the
// slip channel: a recruit re-enqueued onto a DRIVEN line inside the GiveOrder
// lag window would build units nobody ordered.
int gNextSweep = 181;   // phase offset -- see AiUpdate lockstep note

void SweepDeadRecruits()
{
	if (ai.frame < gNextSweep)
		return;
	gNextSweep = ai.frame + 5 * SECOND;
	if (gFQFac.length() == 0)
		return;
	const bool allDriven =
			int(gFQFac.length()) >= aiFactoryMgr.GetFactoryCount();

	array<IUnitTask@> doomed;
	for (uint i = 0; i < Factory::gQTask.length(); ++i) {
		IUnitTask@ t = Factory::gQTask[i];
		if (t is null)
			continue;
		array<CCircuitUnit@>@ on = t.GetUnits();
		if ((on is null) || (on.length() == 0)) {
			// Unstarted backlog: only safe to kill when every line is
			// driven -- an undriven factory can still legitimately take it.
			if (allDriven)
				doomed.insertLast(t);
			continue;
		}
		bool onDriven = false;
		for (uint u = 0; u < on.length() && !onDriven; ++u) {
			if (on[u] is null)
				continue;
			for (uint g = 0; g < gFQFac.length(); ++g) {
				if ((gFQFac[g] !is null) && (on[u].id == gFQFac[g].id)) {
					onDriven = true;
					break;
				}
			}
		}
		if (onDriven)
			doomed.insertLast(t);
	}
	for (uint i = 0; i < doomed.length(); ++i)
		doomed[i].Abort();
	if (doomed.length() > 0) {
		AiLog(Factory::T() + "apex: facqueue swept " + doomed.length()
			+ " recruit order(s) no line can start");
	}
}

void UpdateFacQueues()
{
	if (!FacQueueOn())
		return;
	SweepDeadRecruits();
}

float LineOutTauS()
{
	const float s = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	return (s > 1.f) ? s : 180.f;
}

void LineOutDecay(int line)
{
	const float dt = float(ai.frame - gFQOutAt[line]) / float(SECOND);
	if (dt > 0.f) {
		const float k = pow(2.718282f, -dt / LineOutTauS());
		gFQOutM[line] *= k;
		gFQConT[line] *= k;
		gFQArmT[line] *= k;
	}
	gFQOutAt[line] = ai.frame;
}

// Army metal per second this line has actually delivered over the fill window.
// A new plant reads zero until its first units appear, whatever its nameplate.
float LineOutMps(Id facId)
{
	const int line = FQIndex(facId);
	if ((line < 0) || (line >= int(gFQOutM.length())))
		return 0.f;
	const float dt = float(ai.frame - gFQOutAt[line]) / float(SECOND);
	const float tau = LineOutTauS();
	return gFQOutM[line] * ((dt > 0.f) ? pow(2.718282f, -dt / tau) : 1.f) / tau;
}

// Pad seconds per unit the lathe does not explain, from two finishes in a row with the second already ordered.
// The constructors' share of the build time a line delivered over the fill window and has queued: -1 with neither.
float LineConShare(Id facId)
{
	const int line = FQIndex(facId);
	if ((line < 0) || (line >= int(gFQConT.length())))
		return -1.f;
	LineOutDecay(line);
	float con = gFQConT[line];
	float army = gFQArmT[line];
	for (uint i = 0; i < gFQPendLine.length(); ++i) {
		if ((gFQPendLine[i] != line) || (gFQPendDef[i] is null))
			continue;
		const int d = int(gFQPendDef[i].id);
		if (!Catalog::gMobile[d])
			continue;
		if (Catalog::gBuilder[d])
			con += Catalog::gBuildTime[d];
		else if ((Catalog::gPower[d] > 1.f) && !Catalog::gKamikaze[d])
			army += Catalog::gBuildTime[d];
	}
	return ((con + army) > 0.f) ? (con / (con + army)) : -1.f;
}

void PadDeadNote(int line, int ud, int sentAt)
{
	if (line >= int(gFQDeadS.length()))
		return;
	const int prev = gFQDoneAt[line];
	gFQDoneAt[line] = ai.frame;
	if ((prev < 0) || (sentAt > prev))
		return;
	const float bp = LineBuildPower(gFQFac[line]);
	if (bp <= 0.f)
		return;
	float dead = float(ai.frame - prev) / float(SECOND) - Catalog::BuildSecondsAt(ud, bp);
	if (dead < 0.f)
		dead = 0.f;
	gFQDeadS[line] = (gFQDeadS[line] < 0.f) ? dead : (0.8f * gFQDeadS[line] + 0.2f * dead);
}

// About 2 s until a line has measured its own (matches/lab25-null-s1: a ringed armlab on armpw held near 27 m/s).
float PadDeadS(int line)
{
	if ((line >= 0) && (line < int(gFQDeadS.length())) && (gFQDeadS[line] >= 0.f))
		return gFQDeadS[line];
	return 2.f;
}

// Metal per second a line moves making this unit, at its lathe and its pad.
float PadMps(int line, int d, float bp)
{
	return Catalog::gCostM[d] / (Catalog::BuildSecondsAt(d, bp) + PadDeadS(line));
}

// What the line's own queue spends [m/s]: queued metal over queued pad seconds.
float LineQueueMps(int line, float bp)
{
	if ((line < 0) || (bp <= 0.f))
		return 0.f;
	float m = 0.f, sec = 0.f;
	for (uint i = 0; i < gFQPendLine.length(); ++i) {
		if ((gFQPendLine[i] != line) || (gFQPendDef[i] is null))
			continue;
		const int d = int(gFQPendDef[i].id);
		m += Catalog::gCostM[d];
		sec += Catalog::BuildSecondsAt(d, bp) + PadDeadS(line);
	}
	return (sec > 0.f) ? (m / sec) : 0.f;
}

// Army metal per second this line's armed orders would move at another lathe, over this line's pad time.
float LineArmyMixMps(int line, float bp)
{
	if ((line < 0) || (bp <= 0.f))
		return 0.f;
	float m = 0.f, sec = 0.f;
	for (uint i = 0; i < gFQPendLine.length(); ++i) {
		if ((gFQPendLine[i] != line) || (gFQPendDef[i] is null))
			continue;
		const int d = int(gFQPendDef[i].id);
		if (!Catalog::gMobile[d] || Catalog::gBuilder[d] || (Catalog::gPower[d] <= 1.f) || Catalog::gKamikaze[d])
			continue;
		m += Catalog::gCostM[d];
		sec += Catalog::BuildSecondsAt(d, bp) + PadDeadS(line);
	}
	return (sec > 0.f) ? (m / sec) : 0.f;
}

// The honest reconcile: the ordered unit APPEARED. CountQueued lags sends by
// up to ~45s of game time at bench speed, so ledger-vs-queue comparisons
// starve the line; the finished event does not lie.
void NoteProduced(CCircuitUnit@ unit)
{
	if (unit is null)
		return;
	for (uint i = 0; i < gFQPendDef.length(); ++i) {
		if ((gFQPendDef[i] !is null) && (gFQPendDef[i] is unit.circuitDef)) {
			const int line = gFQPendLine[i];
			if ((line >= 0) && (line < int(gFQEvt.length()))) {
				gFQEvt[line] = ai.frame;
				const int ud = int(unit.circuitDef.id);
				PadDeadNote(line, ud, gFQPendAt[i]);
				if (Catalog::gMobile[ud] && !Catalog::gBuilder[ud] && (Catalog::gPower[ud] > 1.f)
					&& !Catalog::gKamikaze[ud] && (line < int(gFQOutM.length())))
				{
					LineOutDecay(line);
					gFQOutM[line] += Catalog::gCostM[ud];
					gFQArmT[line] += Catalog::gBuildTime[ud];
				} else if (Catalog::gMobile[ud] && Catalog::gBuilder[ud] && (line < int(gFQConT.length()))) {
					LineOutDecay(line);
					gFQConT[line] += Catalog::gBuildTime[ud];
				}
			}
			gFQPendLine.removeAt(i);
			gFQPendDef.removeAt(i);
			gFQPendAt.removeAt(i);
			return;
		}
	}
}


// The share of our labs' lathe time that goes to constructors, decayed over two minutes: a lab making constructors is
// not spending the army share (the planner's army row reads it, planner.as PnArmyRowMult).
float gFQLatheAll = 0.f;
float gFQLatheCon = 0.f;
int gFQLatheAt = 0;
void FQLatheDecay()
{
	const int dt = ai.frame - gFQLatheAt;
	if (dt <= 0)
		return;
	gFQLatheAt = ai.frame;
	const float k = pow(0.5f, float(dt) / float(120 * SECOND));
	gFQLatheAll *= k;
	gFQLatheCon *= k;
}
void FQNoteLathe(int bd)
{
	FQLatheDecay();
	gFQLatheAll += Catalog::gBuildTime[bd];
	if (Catalog::gBuilder[bd])
		gFQLatheCon += Catalog::gBuildTime[bd];
}
float FQConLatheShare()
{
	FQLatheDecay();
	return (gFQLatheAll > 0.f) ? (gFQLatheCon / gFQLatheAll) : 0.f;
}
void NoteMilRequest()
{
	++gFQMilReq;
}

void LogFacQueues()
{
	if (!FacQueueOn() || (gFQFac.length() == 0))
		return;
	if (ai.frame < gNextFQLog)
		return;
	gNextFQLog = ai.frame + 30 * SECOND;
	string d = "";
	for (uint i = 0; i < gFQFac.length(); ++i) {
		d += " #" + gFQFac[i].id + ":" + gFQFac[i].CountQueued(null)
			+ "+" + PendCount(int(i), null)
			+ "/" + formatFloat(LineSeconds(int(i), gFQFac[i], false), "", 0, 0)
			+ "s buf" + formatFloat(LineSeconds(int(i), gFQFac[i], true), "", 0, 0) + "s";
	}
	int oldest = 0;
	for (uint i = 0; i < gFQPendAt.length(); ++i) {
		if ((ai.frame - gFQPendAt[i]) / SECOND > oldest)
			oldest = (ai.frame - gFQPendAt[i]) / SECOND;
	}
	AiLog(Factory::T() + "apex: facqueue lines=" + gFQFac.length()
		+ " orders=" + gFQOrders + " lost=" + gFQLost
		+ " milreq=" + gFQMilReq + " oldest=" + oldest + "s depth+pend:" + d);
}

}  // namespace Brain
