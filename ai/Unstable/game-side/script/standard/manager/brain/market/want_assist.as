namespace Market {
int gFacGuardBids = 0;
int gFacGuardWins = 0;
int gNextFacGuardLog = 0;
int gAssistGuardS = 60;   // the guard stint Execute enqueues for the last assist priced
// Assisting T2+ work is a PRICED want, not an idleness fallback (apexearth
// 2026-08-23: "T1 cons are still not assisting T2 cons, helping build T2+
// buildings, or assisting factories"). A joiner transfers its whole drain
// into a build the market already values at clearing rates; the bill is
// the walk and the occupied time. That beats a marginal solar and loses to
// a fresh mex -- the right ordering by construction.
// THE TURRETS ACTUALLY WORKING A JOB, in metal/s (his 11-05: "should I just help them?"). Counting every turret in
// reach as feeding the job (NanoLatheReaching) read a site inside the base as near-done, so helping it priced at a
// median 0.001 of the start that won instead (bench focus1); a turret works its nearest target, so the ring is the
// one SEEN lathing the frame (Requests::RingSeen, build power) at the job's own metal per build-power second.
float HelpRingM(IUnitTask@ job)
{
	if ((job is null) || (job.buildDef is null))
		return 0.f;
	const int d = int(job.buildDef.id);
	if (!Catalog::ValidId(d) || (Catalog::gBuildTime[d] <= 1.f))
		return 0.f;
	return Requests::RingSeen(job) * Catalog::gCostM[d] / Catalog::gBuildTime[d];
}

// Can this builder def raise a nano turret (a static lathe with no build list)?
array<int> gHandNano;   // per def: 0 unknown, 1 yes, 2 no
bool HandBuildsNano(int uid)
{
	if (int(gHandNano.length()) <= Catalog::gDefCount)
		gHandNano.resize(Catalog::gDefCount + 1);
	if ((uid < 0) || (uid > Catalog::gDefCount))
		return false;
	if (gHandNano[uid] == 0) {
		gHandNano[uid] = 2;
		const array<int>@ b = Catalog::gBuildsList[uid];
		for (uint i = 0; i < b.length(); ++i) {
			const int d = b[i];
			if (Catalog::gAvailable[d] && !Catalog::gMobile[d] && (Catalog::gBuildPower[d] > 0.f)
				&& (Catalog::gBuildsList[d].length() == 0)) {
				gHandNano[uid] = 1;
				break;
			}
		}
	}
	return gHandNano[uid] == 1;
}

// Does a standing basic (non-ceiling) constructor of ours build this def?
bool BasicHandCan(int d)
{
	const array<int>@ _own31 = OwnedDefs();
	for (uint _oi31 = 0; _oi31 < _own31.length(); ++_oi31) {
		const uint c = uint(_own31[_oi31]);
		const int hd = int(c);
		if ((gOwnCount[c] <= 0) || !Catalog::gMobile[hd] || !Catalog::gBuilder[hd]
			|| ReachesCeiling(hd))
			continue;
		if (Catalog::gBuildsList[hd].find(d) >= 0)
			return true;
	}
	return false;
}

// METAL FIRST (apexearth 2026-09-19): the unlock in flight -- an advanced
// plant or a mex upgrade -- takes every free hand that can reach it while
// its crew is short and the feed can carry another. Priced nowhere: the
// priced assist read the T2 lab at v=0.5 and it rose on one hand for 99 s
// with ten allowed. Decide hoists this ahead of the draw.
// A defence gun joins the same way while defence is behind its target; its crew
// cap grows with the shortfall (FeedableCrew), so the further behind, the more
// hands (apexearth 2026-09-28).
int gUnlockAssists = 0;
int gDefJoinAssists = 0;
int gUnlockOrphanJoins = 0;
int gNextUnlockOrphanLog = 0;
void UnlockOrphanLog(const CCircuitDef@ d, float done, const string &in kind)
{
	if ((d is null) || (ai.frame < gNextUnlockOrphanLog))
		return;
	gNextUnlockOrphanLog = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: unlock-orphan t=" + ai.teamId + " " + d.GetName()
		+ " " + kind + " done=" + formatFloat(done, "", 0, 2)
		+ " total=" + gUnlockOrphanJoins);
}

// The build a guard of this boss helps: its own build task, else the task whose frame it is.
IUnitTask@ JobOfBoss(CCircuitUnit@ boss)
{
	if (boss is null)
		return null;
	if ((boss.task !is null) && (boss.task.GetType() == Task::Type::BUILDER)
		&& (boss.task.buildDef !is null) && boss.circuitDef.IsMobile())
		return boss.task;
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ t = Requests::gLive[i];
		if ((t !is null) && !t.IsDead() && (t.target is boss))
			return t;
	}
	return null;
}

Want@ ProposeUnlockAssist(CCircuitUnit@ unit, bool defence)
{
	Want w;
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return w;
	// Not withheld while the feed is short: the frame's share of a short feed
	// is its share of the lathes drawing on it, and the crew stays bounded by
	// what the income feeds (SiteWorkerCap).
	if (defence && (DefenceShortfall() <= 0.f))
		return w;
	const AIFloat3 here = unit.GetPos(ai.frame);
	const int jaPath = defence ? Requests::JA_DEFJOIN : Requests::JA_UNLOCK;
	const float myBP = Catalog::gBuildPower[int(unit.circuitDef.id)];
	IUnitTask@ best = null;
	float bestD = 0.f;
	for (uint li = 0; li < Requests::gLive.length(); ++li) {
		IUnitTask@ lt = Requests::gLive[li];
		if ((lt is null) || lt.IsDead() || (lt.buildDef is null))
			continue;
		if (defence) {
			// The peel's own test: a ring-fed frame is trimmed to its founder.
			if ((ProtClassOf(int(lt.buildDef.id)) != PROT_DEF)
				|| Requests::NanoFed(lt, Requests::Workers(lt), 0.f, 0.f))
				continue;
		} else if (!Requests::IsMetalUnlock(lt.buildDef))
			continue;
		const AIFloat3 bp = lt.GetBuildPos();
		if (CrewSplitOn() && !CrewIsField(unit) && FieldSite(bp))
			continue;   // the home crew does not walk out to field work
		if (OpoBars(unit, bp))
			continue;   // apex-patch (local) 216: nor does an outpost's hand go beyond its outpost
		// Guards count against the cap. They never become Workers -- they sit
		// on a Guard task -- so counting only the crew, every free hand saw a
		// short site and piled on: the priced assist above already folds them
		// in for the same reason.
		// An unmanned unlock frame is taken up too: its def's want stands
		// aside while the request lives (LiveOfDef), so nothing else returns
		// to it and the frame decays.
		const bool orphan = !defence && (Requests::Workers(lt) == 0) && (lt.target !is null);
		if (!OnMap(bp) || ((Requests::Workers(lt) == 0) && !orphan)
			|| ((Requests::Workers(lt) + uint(GuardsOnJob(lt)))
				>= Requests::CrewCapFor(lt, Requests::SiteWorkerCap(lt.buildDef))))
			continue;
		if (!ai.CanDefReach(Catalog::Def(int(unit.circuitDef.id)), here, bp))
			continue;
		float d = here.distance2D(bp);
		if (Requests::JoinArriveOn()) {
			if (lt is unit.task)
				continue;
			const float worth = Requests::JoinWorthTask(jaPath, unit, lt, JobGain(lt));
			if (worth <= 0.f)
				continue;
			if (worth <= Requests::gJaWalkCost) {
				Requests::JoinCountRefuse(jaPath, Requests::JA_WHY_COST);
				continue;
			}
			d = Requests::gJaWalkCost - worth;   // the best net worth ranks first
		}
		if ((best is null) || (d < bestD)) {
			@best = lt;
			bestD = d;
		}
	}
	// ...an ally's gantry in reach, while we own none: its frame, and under a
	// T3 plan its production too (plannet.as).
	if ((best is null) && !defence && (SuperHave(SC_GANTRY) == 0)) {
		AIFloat3 agAt;
		int agDef = -1;
		float agDone = 0.f;
		const int ag = AllyGantryFor(unit, agAt, agDef, agDone);
		// The ally's own hands are unseen: one founder at ours, plus our guards.
		if ((ag >= 0) && ((agDone < 1.f) || (gPlan == NG_T3))
			&& (uint(AllyGuardsOn(ag)) < Requests::SiteWorkerCap(Catalog::Def(agDef)))
			&& (!Requests::JoinArriveOn() || (agDone >= 1.f)
				|| Requests::JoinOk(jaPath, unit, agAt, Requests::JoinArriveSec(unit, agAt),
					Catalog::gBuildTime[agDef] * (1.f - agDone),
					float(AllyGuardsOn(ag) + 1) * myBP, myBP, -1.f)))
		{
			w.kind = WK_ASSIST;
			w.pos = agAt;
			w.spotId = ag;
			w.gain = 1.f;
			w.mCost = 1.f;
			w.tCost = 1.f;
			w.value = 1.f;
			@w.def = Catalog::Def(agDef);
			@gAssistTarget = null;
			gAssistTargetId = -1;
			gAssistAllyId = ag;
			gAssistGuardS = (agDone < 1.f)
				? int(Catalog::gCostM[agDef] * (1.f - agDone) / Requests::DRAIN) + 10 : 60;
			return w;
		}
	}
	// ...an ally's important frame in reach (his 11-12: "allies help each other with important buildings"): a silo,
	// anti-nuke, gun, launcher, Juno or advanced air plant still rising, on the same reach, crew cap and arrival test.
	if ((best is null) && !defence && (ai.GetTunable("apex_ally_key", 1.f) > 0.f)) {
		AIFloat3 akAt;
		int akDef = -1;
		float akDone = 0.f;
		const int ak = AllyGantryFor(unit, akAt, akDef, akDone, false);
		if ((ak >= 0) && (akDone < 1.f)
			&& (uint(AllyGuardsOn(ak)) < Requests::SiteWorkerCap(Catalog::Def(akDef)))
			&& (!Requests::JoinArriveOn()
				|| Requests::JoinOk(jaPath, unit, akAt, Requests::JoinArriveSec(unit, akAt),
					Catalog::gBuildTime[akDef] * (1.f - akDone),
					float(AllyGuardsOn(ak) + 1) * myBP, myBP, -1.f)))
		{
			w.kind = WK_ASSIST;
			w.pos = akAt;
			w.spotId = ak;
			w.gain = 1.f;
			w.mCost = 1.f;
			w.tCost = 1.f;
			w.value = 1.f;
			@w.def = Catalog::Def(akDef);
			@gAssistTarget = null;
			gAssistTargetId = -1;
			gAssistAllyId = ak;
			gAssistGuardS = int(Catalog::gCostM[akDef] * (1.f - akDone) / Requests::DRAIN) + 10;
			++gAllyKeyAsks;
			return w;
		}
	}
	// ...and an advanced plant frame whose request died with its builder: it
	// still holds every other advanced plant ask (AdvPlantInFlight), its own
	// def included, so this is the only way back to it.
	if ((best is null) && !defence && AdvPlantInFlight() && (gAdvInFlightRow >= 0)
		&& ComIsOrphan(uint(gAdvInFlightRow)))
	{
		const uint row = uint(gAdvInFlightRow);
		CCircuitUnit@ fr = ai.GetTeamUnit(gComId[row]);
		if (fr is null)
			return w;
		const uint onFrame = uint(GuardsOn(fr.id));
		if (onFrame >= Requests::SiteWorkerCap(Catalog::Def(gComDef[row])))
			return w;
		const AIFloat3 fp = fr.GetPos(ai.frame);
		if (!OnMap(fp) || !ai.CanDefReach(Catalog::Def(int(unit.circuitDef.id)), here, fp))
			return w;
		float done = fr.GetHealthPercent();
		done = (done < 0.f) ? 0.f : ((done > 1.f) ? 1.f : done);
		if (Requests::JoinArriveOn()
			&& !Requests::JoinOk(jaPath, unit, fp, Requests::JoinArriveSec(unit, fp),
				Catalog::gBuildTime[gComDef[row]] * (1.f - done), float(onFrame) * myBP, myBP, -1.f))
			return w;
		w.kind = WK_ASSIST;
		w.joinPath = jaPath;
		w.pos = fp;
		w.spotId = int(fr.id);
		w.gain = 1.f;
		w.mCost = 1.f;
		w.tCost = 1.f;
		w.value = 1.f;
		@w.def = Catalog::Def(gComDef[row]);
		@gAssistTarget = fr;
		gAssistTargetId = fr.id;
		gAssistGuardS = int(Catalog::gCostM[gComDef[row]] * (1.f - done) / Requests::DRAIN) + 10;
		++gUnlockOrphanJoins;
		++gUnlockAssists;
		UnlockOrphanLog(w.def, done, "frame");
		return w;
	}
	if (best is null)
		return w;
	array<CCircuitUnit@>@ on = best.GetUnits();
	CCircuitUnit@ boss = null;
	for (uint i = 0; (on !is null) && (i < on.length()); ++i) {
		if ((on[i] !is null) && (on[i].id != unit.id)) {
			@boss = on[i];
			break;
		}
	}
	if ((boss is null) && !defence && (best.target !is null)) {
		@boss = best.target;   // the frame itself: Execute joins the task, else guards it
		++gUnlockOrphanJoins;
		UnlockOrphanLog(best.buildDef, Requests::Progress(best), "task");
	}
	if (boss is null)
		return w;
	w.kind = WK_ASSIST;
	w.joinPath = jaPath;
	w.pos = best.GetBuildPos();
	w.spotId = int(boss.id);
	w.gain = 1.f;
	w.mCost = 1.f;
	w.tCost = 1.f;
	w.value = 1.f;
	@w.def = best.buildDef;
	@gAssistTarget = boss;
	gAssistTargetId = boss.id;
	gAssistGuardS = 60;
	if (defence)
		++gDefJoinAssists;
	else
		++gUnlockAssists;
	return w;
}

Want@ ProposeAssist(CCircuitUnit@ unit)
{
	Want w;
	const int uid = int(unit.circuitDef.id);
	// (The "only lesser cons may assist" gate is gone with the repricing: a
	// role may change how much, never whether. A ceiling con's own upgrade
	// work is now priced against the acceleration below and wins on its own
	// merits, so the ban was deciding an auction the auction can decide.)
	// THE MOST IMPORTANT JOB IN FLIGHT TAKES THE HELP FIRST (apexearth
	// 2026-08-26: "if 1 of them is way more important than the rest, I'm
	// hoping our constructors will assist the building which is the most
	// important"). What follows it is the fallback for work the market never
	// priced: build power compounds, so a worker raising a nano outranks one
	// raising a factory, then serving cons, then a line with a queue.
	double _tA = Perf::T0();
	CCircuitUnit@ boss = BestJobBoss(unit);
	Perf::Add("as.boss", _tA);
	_tA = Perf::T0();
	// A worker raising a FACTORY outranks everything -- one con on the T2
	// plant was the measured bottleneck (apexearth: "we are more efficient
	// when we assist building some things").
	// ONE PASS, not two. The factory walk and the nano walk below it ran the
	// same three filters over the same list in the same order, and the second
	// only ran when the first found nothing -- so whenever no factory is being
	// raised (the common case) the whole worker fleet was walked twice, with a
	// GetPos and a leash test each time. The factory still wins outright and the
	// nano is still the fallback, and each is the same element its own walk
	// returned: first in gWorkers order, same filters.
	if (boss is null) {
		CCircuitUnit@ firstNano = null;
		// THE LEASH IS ASKED LAST. Only a FACTORY or a NANO worker can win here,
		// and the two are a handful of the fleet -- but the leash test came
		// first, so every one of the thirty-odd workers paid a GetPos and an
		// EcoFar to be rejected on its build type a line later. Same filters,
		// same order of decision: a far worker is still skipped.
		for (uint bf = 0; bf < gWorkers.length(); ++bf) {
			CCircuitUnit@ wf = gWorkers[bf];
			if ((wf is null) || (wf.task is null) || (wf.id == unit.id))
				continue;
			if (wf.task.GetType() != Task::Type::BUILDER)
				continue;
			const int bt = int(wf.task.GetBuildType());
			const bool isFac = (bt == int(Task::BuildType::FACTORY));
			const bool isNano = (bt == int(Task::BuildType::NANO));
			if (!isFac && !(isNano && (firstNano is null)))
				continue;
			if (EcoFar(wf.GetPos(ai.frame)) || !FloorStandOk(unit, wf.GetPos(ai.frame)))   // apex-patch (local) 175
				continue;
			if (isFac) {
				@boss = wf;
				break;
			}
			@firstNano = wf;
		}
		if (boss is null)
			@boss = firstNano;
	}
	if (boss is null) {
		@boss = NextServingCon();
		if ((boss !is null) && !FloorStandOk(unit, boss.GetPos(ai.frame)))   // apex-patch (local) 175
			@boss = null;
	}
	if ((boss !is null) && ((boss.task is null)
			|| (boss.task.GetType() != Task::Type::BUILDER)))
		@boss = null;
	if (boss is null) {
		for (uint i = 0; i < Brain::gFQFac.length(); ++i) {
			CCircuitUnit@ f = Brain::gFQFac[i];
			if ((f !is null) && (f.CountQueued(null) > 0) && FloorStandOk(unit, f.GetPos(ai.frame))) {   // apex-patch (local) 175
				@boss = f;
				break;
			}
		}
	}
	Perf::Add("as.fallback", _tA);
	_tA = Perf::T0();
	if (boss is null)
		return w;
	// A fallback boss's own task is the job: the pricing below reads its
	// gain and its progress; without it every fallback bid the flat
	// transfer.
	if ((gBossJob is null) && boss.circuitDef.IsMobile() && (boss.task !is null)
		&& (boss.task.GetType() == Task::Type::BUILDER))
		@gBossJob = boss.task;
	// A CEILING CON DOES NOT ASSIST WORK A BASIC HAND CAN DO. Its exclusive
	// work -- the advanced converter, the fusion -- is what nobody else can
	// start; a T2 con holding a T1 con's nano frame is that work undone
	// (apexearth 2026-09-14, watching a full bank: "bunch of T2 cons doing
	// nothing but assisting T1 cons. come on... this is STUPID logic").
	// Only while basic hands exist to do it instead.
	if (ReachesCeiling(uid) && (gBossJob !is null) && (gBossJob.buildDef !is null)
		&& !ReachesCeiling(int(gBossJob.buildDef.id)) && BasicHandCan(int(gBossJob.buildDef.id)))
		return w;
	// A lathe cannot draw without energy: assist delivers its drain TIMES
	// what the E economy can feed it (measured stall: lab -> mex -> assist
	// while solar lost the auction at a drained bank; the assist was
	// worthless and blocking the fix).
	float eFeed = 1.f;
	if (HardEStall()) {
		eFeed = 0.1f;
	} else {
		const float eInc = Eco::EInc();
		const float ePull = Eco::EPull();
		if ((ePull > 1.f) && (eInc < ePull))
			eFeed = eInc / ePull;
	}
	float myDrain = Catalog::gBuildPower[uid] * (7.f / 80.f) * eFeed;
	// THE METAL TWIN of eFeed above, and the missing half of the temporal
	// law: an assist delivers at most the flow the economy has unspent.
	// gain=myDrain at mCost=1 bid in the hundreds at a fed site, which is
	// how com + 3 cons all fed a 5-minute T2 lab while 2 safe mexes sat
	// open (apexearth's 10 m/s arithmetic). At zero free flow the want
	// dies and the mex claims win the room.
	{
		const float mFree = FreeMetalFlow();
		if (mFree < myDrain)
			myDrain = mFree;
	}
	if (myDrain <= 0.05f)
		return w;
	// Against a factory boss the bid is bounded by what the line actually
	// leaves unserved -- and floored at a trickle so SOME help arrives.
	if ((boss !is null) && !boss.circuitDef.IsMobile()) {
		const float u = UnservedLineSpend();
		if (u < myDrain)
			myDrain = (u > 1.f) ? u : 1.f;
	}
	const AIFloat3 bp = boss.GetPos(ai.frame);
	const float speed = Catalog::gSpeed[uid];
	const float walkSec = (speed > 1.f)
			? (unit.GetPos(ai.frame).distance2D(bp) / speed) : 60.f;
	// THE RETURN ON AN ASSIST IS THE ACCELERATION, NOT THE TRANSFER
	// (apexearth 2026-08-26). Metal moved into a site is metal the market
	// already committed -- pricing the drain itself made every assist worth
	// the same, so helping a fusion and helping a wind turbine bid alike.
	// What the second lathe actually buys is the building arriving sooner:
	//
	//   B  = busy * DRAIN          the flow the site already draws
	//   d  = my fed drain          what I add on top
	//   R  = costM * (1-progress)  metal still to go
	//   dT = R*d / (B*(B+d))       how much sooner it lands
	//   Tocc = R / (B+d)           how long I am stuck here
	//   gain = G * dT / H          the one-off, annuitized
	//
	// The return scales with the JOB's own return G and falls away as the
	// site fills -- one hand on a lonely fusion is worth the fusion, the
	// tenth hand is worth a tenth of it. Unfed drain gives dT = 0 and the
	// want dies on its own, which is the eFeed/FreeMetalFlow bound above
	// doing its work rather than a second rule.
	//
	// DIVIDING BY THE PAYBACK HORIZON IS WHAT MAKES IT COMPARABLE. Every
	// other want's gain is a rate that runs forever; an assist buys a
	// ONE-OFF G*dT metal and then stops. Priced as a rate over its own
	// stint it read as enormous exactly when the stint was shortest -- a
	// site seconds from done bid v=446 against a mex at 18 (measured), which
	// is the arithmetic saying "infinite return for no time" rather than
	// anything real. Annuitized over the same horizon the rest of the market
	// pays back against, a nearly-finished site is worth nearly nothing to
	// join and a lonely reactor is worth a lot.
	float H = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	if (H < 1.f)
		H = 900.f;
	// Work nobody priced is still a ONE-OFF: the metal the stint moves,
	// annuitized like the priced case. As a standing rate it bid like a
	// permanent stream.
	float occupiedSec = 60.f;
	float gainRate = myDrain * occupiedSec / H;
	if ((gBossJob !is null) && (gBossJob.buildDef !is null)) {
		const float G = JobGain(gBossJob);
		// ...the guards already sent and the ring reaching the site
		// included, or the fortieth guard prices like the first.
		const uint hands = Requests::Workers(gBossJob) + uint(GuardsOnJob(gBossJob));
		const float B = float((hands > 0) ? hands : 1) * Requests::DRAIN
				+ HelpRingM(gBossJob);
		float R = gBossJob.buildDef.costM
				* (1.f - Requests::Progress(gBossJob));
		if (R < 1.f)
			R = 1.f;
		const float savedSec = R * myDrain / (B * (B + myDrain));
		occupiedSec = R / (B + myDrain);
		gainRate = (G > 0.f) ? (G * savedSec / H)
				: (myDrain * occupiedSec / H);
		if (Requests::JoinArriveOn() && boss.circuitDef.IsMobile()) {
			const float worth = Requests::JoinWorth(Requests::JA_ASSIST, unit,
					gBossJob.GetBuildPos(), walkSec, R, B, myDrain, G,
					Requests::NanoFed(gBossJob, (hands > 0) ? hands : 1,
						walkSec * speed, speed));
			if (worth <= 0.f)
				return w;
			occupiedSec = Requests::gJaOcc;
			gainRate = worth / H;
		}
	}

	Perf::Add("as.price", _tA);
	w.kind = WK_ASSIST;
	if (boss.circuitDef.IsMobile() && (gBossJob !is null))
		w.joinPath = Requests::JA_ASSIST;
	w.pos = bp;
	w.spotId = int(boss.id);
	w.gain = gainRate;
	// The metal the stint moves is NOT the assist's cost: the market paid it
	// when it bought the job, and billing every helper for it again left
	// one hand on the T2 lab. The annuitized gain already falls as hands
	// pile on; the hand's own time is the cost.
	w.mCost = 1.f;
	// The seconds this actually commits, not a flat stint: a lonely 9,000
	// metal reactor is a ten-minute posting and has to be priced as one.
	w.tCost = (walkSec + occupiedSec) * WageOf(unit);
	w.value = w.gain / (w.mCost + w.tCost);
	// HELPING A JOB IS BUYING MORE OF IT (his 11-06: "if you only have one constructor trying to make a heavy laser
	// turret, it's probably not going to finish"). The value nets multiply every start (1.5-15x on towers) and no
	// assist, so help on a tower read 1-10% of starting another: our towers took twice BARb's time, half the heavy
	// lasers and Punishers never finished. An assist carries the multiplier its job was bought at. 2v2 vs BARb, 24
	// pairs: income at 12 min +10 (t 2.9), at 20 +17 (t 2.4), army +2.6k (t 2.6), heavy lasers unfinished 55% -> 32%.
	if (gBossJob !is null) {
		const float jn = JobNn(gBossJob);
		if (jn > 0.f) {
			w.value *= jn;
			w.nnMult *= jn;
		}
	}
	@gAssistTarget = boss;
	gAssistTargetId = (boss !is null) ? boss.id : -1;
	gAssistGuardS = 60;
	return w;
}

// THE ECONOMY BUILD A HAND SPEEDS (TUNE_ASSIST_ECO). The priced assist above
// joins the job BestJobBoss ranks by value per cost per hand -- a cheap tower
// beats a fusion there -- and bounds the hand by FreeMetalFlow, which a
// spending economy holds near zero: late basic hands priced it ~0 and laid
// towers. Here each economy frame in flight is offered at its own gain times
// the seconds this hand's drain saves it (the arithmetic above), bounded by
// the crew the site can absorb (SiteWorkerCap).
bool AssistEcoOn() { return ai.GetTunable("apex_assist_eco", TUNE_ASSIST_ECO) > 0.f; }

array<IUnitTask@> gAeTask;
array<int> gAeKind;
array<float> gAeG;
array<float> gAeR;
array<float> gAeRing;
array<int> gAeHands;
array<int> gAeCap;
array<bool> gAeBasicCan;
array<bool> gAeField;
array<AIFloat3> gAePos;
int gAeBuiltAt = -1;

bool AeEcoKind(int k, int d)
{
	if ((k == WK_ENERGY) || (k == WK_GEO) || (k == WK_CONVERT) || (k == WK_MEX)
		|| (k == WK_MEXUP) || (k == WK_TECH) || (k == WK_PLANT) || (k == WK_STORE))
		return true;
	return (k == WK_SUPER) && Catalog::ValidId(d) && (Catalog::gBuildsList[d].length() > 0);
}

// Our economy frames in flight, once a second.
void AssistEcoList()
{
	if ((gAeBuiltAt >= 0) && (ai.frame < gAeBuiltAt + SECOND))
		return;
	gAeBuiltAt = ai.frame;
	JobSweep();
	gAeTask.resize(0); gAeKind.resize(0); gAeG.resize(0); gAeR.resize(0);
	gAeRing.resize(0); gAeHands.resize(0); gAeCap.resize(0); gAeBasicCan.resize(0);
	gAeField.resize(0); gAePos.resize(0);
	for (uint i = 0; i < gJobTask.length(); ++i) {
		IUnitTask@ t = gJobTask[i];
		if ((t is null) || t.IsDead() || (t.GetType() != Task::Type::BUILDER)
			|| (t.buildDef is null))
			continue;
		const bool up = (gJobKind[i] == WK_MEXUP);
		if (up)
			++gAuJobs;
		if (gJobGain[i] <= 0.f) {
			if (up)
				++gAuNoGain;
			continue;
		}
		const int d = int(t.buildDef.id);
		if (!AeEcoKind(gJobKind[i], d))
			continue;
		const uint workers = Requests::Workers(t);
		if ((workers == 0) && (t.target is null)) {
			if (up)
				++gAuNoFrame;
			continue;   // nobody there and no frame: nothing to lathe yet
		}
		if (up)
			++gAuListed;
		const AIFloat3 bp = t.GetBuildPos();
		if (!OnMap(bp))
			continue;
		float R = Catalog::gCostM[d] * (1.f - Requests::Progress(t));
		if (R < 1.f)
			continue;
		gAeTask.insertLast(t);
		gAeKind.insertLast(gJobKind[i]);
		gAeG.insertLast(gJobGain[i]);
		gAeR.insertLast(R);
		gAeRing.insertLast(NanoLatheReaching(bp));
		int hands = int(workers) + GuardsOnJob(t);
		if (t.target !is null)
			hands += GuardsOn(t.target.id);
		gAeHands.insertLast(hands);
		gAeCap.insertLast(int(Requests::SiteWorkerCap(t.buildDef)));
		gAeBasicCan.insertLast(!ReachesCeiling(d) && BasicHandCan(d));
		gAeField.insertLast(FieldSite(bp));
		gAePos.insertLast(bp);
	}
}

int gAeOffered = 0, gAeWon = 0, gAeTaken = 0, gAeTowersBeat = 0, gAeListN = 0;
float gAeOfferV = 0.f, gAeTakenV = 0.f, gAeAltV = 0.f;
array<int> gAeOfferK(WK_REPAIR + 1);
array<int> gAeTakenK(WK_REPAIR + 1);
int gAeStatAt = 0;
// extractor-upgrade frames: jobs seen by the sweep, listed, and why a hand passed one by
int gAuJobs = 0, gAuNoGain = 0, gAuNoFrame = 0, gAuListed = 0;
int gAuCap = 0, gAuCeil = 0, gAuCant = 0, gAuWorth = 0, gAuLate = 0, gAuVal = 0, gAuReach = 0;

void AssistEcoStat()
{
	if (ai.frame < gAeStatAt)
		return;
	gAeStatAt = ai.frame + 60 * SECOND;
	string byOff = "", byTak = "";
	for (int k = 0; k <= WK_REPAIR; ++k) {
		if (gAeOfferK[k] > 0)
			byOff += " " + KindName(k) + "=" + gAeOfferK[k];
		if (gAeTakenK[k] > 0)
			byTak += " " + KindName(k) + "=" + gAeTakenK[k];
		gAeOfferK[k] = 0;
		gAeTakenK[k] = 0;
	}
	AiLog(Factory::T() + "apex: assisteco-stat t=" + ai.teamId + " frames=" + gAeListN
		+ " offered=" + gAeOffered + " won=" + gAeWon + " taken=" + gAeTaken
		+ " vOffer=" + formatFloat((gAeOffered > 0) ? 1000.f * gAeOfferV / gAeOffered : 0.f, "", 0, 2)
		+ " vTaken=" + formatFloat((gAeTaken > 0) ? 1000.f * gAeTakenV / gAeTaken : 0.f, "", 0, 2)
		+ " vAlt=" + formatFloat((gAeTaken > 0) ? 1000.f * gAeAltV / gAeTaken : 0.f, "", 0, 2)
		+ " towersBeat=" + gAeTowersBeat + " |offer" + byOff + " |taken" + byTak
			+ " |up jobs=" + gAuJobs + " noGain=" + gAuNoGain + " noFrame=" + gAuNoFrame + " listed=" + gAuListed
			+ " cap=" + gAuCap + " field=" + gAuCeil + " cant=" + gAuCant + " worth0=" + gAuWorth + " late=" + gAuLate
			+ " priced=" + gAuVal);
	gAuJobs = 0; gAuNoGain = 0; gAuNoFrame = 0; gAuListed = 0;
	gAuCap = 0; gAuCeil = 0; gAuCant = 0; gAuWorth = 0; gAuLate = 0; gAuVal = 0;
	gAeOffered = 0; gAeWon = 0; gAeTaken = 0; gAeTowersBeat = 0;
	gAeOfferV = 0.f; gAeTakenV = 0.f; gAeAltV = 0.f;
}

bool IsAssistEco(Want@ w)
{
	return (w !is null) && (w.kind == WK_ASSIST) && (w.assistEcoS > 0);
}

Want@ AssistEcoPick(CCircuitUnit@ unit, Want@ priced)
{
	if (!AssistEcoOn())
		return priced;
	AssistEcoStat();
	AssistEcoList();
	gAeListN = int(gAeTask.length());
	if (gAeTask.length() == 0)
		return priced;
	const int uid = int(unit.circuitDef.id);
	const bool isComm = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	const bool ceil = ReachesCeiling(uid);
	const bool homeCrew = CrewSplitOn() && !CrewIsField(unit) && !isComm;
	const float myDrain = Catalog::gBuildPower[uid] * (7.f / 80.f);
	if (myDrain <= 0.f)
		return priced;
	const AIFloat3 here = unit.GetPos(ai.frame);
	const float speed = Catalog::gSpeed[uid];
	float H = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	if (H < 1.f)
		H = 900.f;
	const float wage = WageOf(unit);
	array<float> val(gAeTask.length());
	array<float> gn(gAeTask.length());
	array<float> tc(gAeTask.length());
	array<float> occ(gAeTask.length());
	array<float> jnn(gAeTask.length());
	for (uint i = 0; i < gAeTask.length(); ++i) {
		val[i] = 0.f;
		IUnitTask@ t = gAeTask[i];
		const bool up = (gAeKind[i] == WK_MEXUP);
		if (t.IsDead() || (t is unit.task))
			continue;
		if (gAeHands[i] >= gAeCap[i]) {
			if (up)
				++gAuCap;
			continue;
		}
		if (homeCrew && gAeField[i]) {
			if (up)
				++gAuCeil;
			continue;
		}
		if (OpoBars(unit, gAePos[i]))
			continue;   // apex-patch (local) 216: an outpost's hand joins nothing beyond its outpost
		if (ceil && gAeBasicCan[i])
			continue;   // a ceiling hand leaves to basic hands what they can do
		// A hand that cannot start the frame may still walk with the one that can and lathe it once it stands
		// (passed by 2,248 times on upgrade frames); with nobody on the job there is no one to follow.
		if ((t.target is null) && !unit.circuitDef.CanBuild(t.buildDef) && (!up || (Requests::Workers(t) == 0))) {
			if (up)
				++gAuCant;
			continue;
		}
		if (isComm && ComFar(gAePos[i]))
			continue;
		float d = myDrain;
		const float room = float(gAeCap[i] - gAeHands[i]) * Requests::DRAIN;
		if (room < d)
			d = room;
		const float B = float((gAeHands[i] > 0) ? gAeHands[i] : 1) * Requests::DRAIN + gAeRing[i];
		const float walkSec = (speed > 1.f) ? (here.distance2D(gAePos[i]) / speed) : 60.f;
		if (Requests::JoinArriveOn()) {
			const float worth = Requests::JoinWorth(Requests::JA_ASSIST, unit, gAePos[i], walkSec,
					gAeR[i], B, d, gAeG[i]);
			if (worth <= 0.f) {
				if (up)
					++gAuWorth;
				continue;
			}
			if (up)
				++gAuVal;
			occ[i] = Requests::gJaOcc;
			gn[i] = worth / H;
			tc[i] = (walkSec + occ[i]) * wage;
			val[i] = gn[i] / (1.f + tc[i]);
			continue;
		}
		const float R = gAeR[i] - B * walkSec;
		if (R <= 0.f) {
			if (up)
				++gAuLate;
			continue;   // it lands before this hand arrives
		}
		if (up)
			++gAuVal;
		const float savedSec = R * d / (B * (B + d));
		occ[i] = R / (B + d);
		gn[i] = gAeG[i] * savedSec / H;
		tc[i] = (walkSec + occ[i]) * wage;
		val[i] = gn[i] / (1.f + tc[i]);
		// The frame was bought at its job's net multiplier and every start it competes with carries one; without it
		// help on a first advanced lab was offered 1,216 times and taken 23 (11 labs, median 190 s on 1-5 hands).
		const float jn = JobNn(gAeTask[i]);
		jnn[i] = (jn > 0.f) ? jn : 1.f;
		val[i] *= jnn[i];
	}
	for (uint tries = 0; tries < gAeTask.length(); ++tries) {
		int bi = -1;
		for (uint i = 0; i < val.length(); ++i) {
			if ((val[i] > 0.f) && ((bi < 0) || (val[i] > val[uint(bi)])))
				bi = int(i);
		}
		if (bi < 0)
			return priced;
		const uint b = uint(bi);
		const float v = val[b];
		val[b] = 0.f;
		IUnitTask@ t = gAeTask[b];
		const AIFloat3 bp = gAePos[b];
		if (!ai.CanDefReach(Catalog::Def(uid), here, bp)
			|| (!Requests::JoinArriveOn()
				&& (Builder::ThreatFor(unit, bp) > Builder::CON_THREAT_VETO)))
			continue;
		CCircuitUnit@ boss = null;
		array<CCircuitUnit@>@ on = t.GetUnits();
		for (uint k = 0; (on !is null) && (k < on.length()); ++k) {
			if ((on[k] !is null) && (on[k].id != unit.id)) {
				@boss = on[k];
				break;
			}
		}
		if (boss is null)
			@boss = t.target;
		if (boss is null)
			continue;
		++gAeOffered;
		gAeOfferV += v;
		++gAeOfferK[gAeKind[b]];
		if ((priced !is null) && (priced.kind == WK_ASSIST) && (priced.value >= v))
			return priced;
		++gAeWon;
		Want w;
		w.kind = WK_ASSIST;
		w.joinPath = Requests::JA_ASSIST;
		w.pos = bp;
		w.spotId = int(boss.id);
		@w.def = t.buildDef;
		w.gain = gn[b];
		w.mCost = 1.f;
		w.tCost = tc[b];
		w.value = v;
		w.nnMult = jnn[b];
		// Elections are staged across frames, so the executor resolves the
		// boss from spotId rather than the shared gAssistTarget.
		const float walkSec = (speed > 1.f) ? (here.distance2D(bp) / speed) : 60.f;
		w.assistEcoS = int(walkSec + occ[b]) + 10;
		return w;
	}
	return priced;
}

// A taken eco assist: one more hand on its frame until the list is rebuilt.
void AssistEcoTaken(Want@ w, array<Want@>@ ranked)
{
	if (!IsAssistEco(w))
		return;
	++gAeTaken;
	gAeTakenV += w.value;
	for (uint i = 0; i < gAePos.length(); ++i) {
		if (gAePos[i].distance2D(w.pos) < 1.f) {
			++gAeHands[i];
			++gAeTakenK[gAeKind[i]];
			break;
		}
	}
	float alt = 0.f;
	int altK = WK_NONE;
	for (uint i = 0; i < ranked.length(); ++i) {
		if ((ranked[i] !is null) && (ranked[i].kind != WK_ASSIST) && (ranked[i].value > alt)) {
			alt = ranked[i].value;
			altK = ranked[i].kind;
		}
	}
	gAeAltV += alt;
	if ((altK == WK_PROTECT) || (altK == WK_TEETH))
		++gAeTowersBeat;
}

// BARb'S FLOOR, the other half (apexearth 2026-09-11: "OK"): a constructor
// within 600 elmos of a factory that is recruiting guards it for 10 s while
// the bank is above 20% of storage and energy is not stalling -- stock
// EconomyManager.cpp CheckMobileAssistRequired, the bank test being what
// economy.as already writes into isAssistRequired. Priced at the hand's own
// fed drain -- the factory converts it into army for the rest of the game --
// and taken only where it beats the priced assist above. Measured before it:
// 0.8-0.9% of our constructor time on a factory against BARb's 12.8-21.6%.
// A LAB'S ORDER IS A PROJECT IN FLIGHT (TUNE_LAB_ASSIST; his 10-18: "T2 con wants to be made but everyone
// supported the gauntlet"). A lab's queue was unpriced, so the hold never charged a build for delaying it and a
// guard on the lab bid a flat floor. The order is priced in the builder market's currency: a constructor carries
// what its plant was bought for, shared with the hands of its tier we hold; an army unit, the gap its own cost
// fills over the fill window.
int gLaOn = -1;
bool LabAssistOn()
{
	if (gLaOn < 0)
		gLaOn = (ai.GetTunable("apex_lab_assist", TUNE_LAB_ASSIST) > 0.f) ? 1 : 0;
	return gLaOn > 0;
}
array<int> gLaFac;
array<int> gLaDef;
array<float> gPlantBoughtG;
void LabOrderNote(CCircuitUnit@ fac, CCircuitDef@ o)
{
	if ((fac is null) || (o is null))
		return;
	for (uint i = 0; i < gLaFac.length(); ++i) {
		if (gLaFac[i] == int(fac.id)) {
			gLaDef[i] = int(o.id);
			return;
		}
	}
	gLaFac.insertLast(int(fac.id));
	gLaDef.insertLast(int(o.id));
}
int LabOrderOf(CCircuitUnit@ f)
{
	if (f is null)
		return -1;
	for (uint i = 0; i < gLaFac.length(); ++i) {
		if (gLaFac[i] == int(f.id)) {
			const int d = gLaDef[i];
			return (Catalog::ValidId(d) && (f.CountQueued(Catalog::Def(d)) > 0)) ? d : -1;
		}
	}
	return -1;
}
void PlantBoughtNote(Want@ w)
{
	if ((w is null) || (w.def is null) || ((w.kind != WK_TECH) && (w.kind != WK_PLANT)))
		return;
	const int d = int(w.def.id);
	if (int(gPlantBoughtG.length()) <= d)
		gPlantBoughtG.resize(d + 1);
	gPlantBoughtG[d] = w.gain;
}
float LabProductG(int fd, int d)
{
	if (!Catalog::ValidId(d) || !Catalog::ValidId(fd))
		return 0.f;
	if (Catalog::gBuilder[d] && Catalog::gMobile[d]) {
		int held = 0;
		const array<int>@ own = OwnedDefs();
		for (uint i = 0; i < own.length(); ++i) {
			const int od = own[i];
			if ((gOwnCount[od] > 0) && Catalog::gBuilder[od] && Catalog::gMobile[od]
				&& (Catalog::gAdvHand[od] == Catalog::gAdvHand[d])
				&& !Catalog::Def(od).IsRoleAny(Unit::Role::COMM.mask))
				held += gOwnCount[od];
		}
		const float pg = (fd < int(gPlantBoughtG.length())) ? gPlantBoughtG[fd] : 0.f;
		float g = pg / float(1 + held);
		// A HAND IS PRICED BY THE SPENDING IT UNLOCKS, as a turret is (his 10-21): the spill its
		// lathe would spend, at most its own drain (eco-only).
		if (EcoSpendOn()) {
			const float drain = Catalog::gBuildPower[d] * (7.f / 80.f);
			const float over = OverflowM();
			const float spend = (over < drain) ? over : drain;
			if (spend > g)
				g = spend;
		}
		return g;
	}
	const float gap = ArmyTarget() - ArmyValue();
	if (gap <= 0.f)
		return 0.f;
	float fill = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	if (fill < 1.f)
		fill = 180.f;
	return ((Catalog::gCostM[d] < gap) ? Catalog::gCostM[d] : gap) / fill;
}
float LabOrdersGainM()
{
	float s = 0.f;
	for (uint i = 0; i < Brain::gFQFac.length(); ++i) {
		CCircuitUnit@ f = Brain::gFQFac[i];
		const int d = LabOrderOf(f);
		if (d > 0)
			s += LabProductG(int(f.circuitDef.id), d);
	}
	return s;
}

Want@ ProposeFactoryGuard(CCircuitUnit@ unit, const Want& in priced)
{
	if (LabAssistOn() && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return LabAssistGuard(unit, priced);
	Want w = priced;
	// Short contact: the commander's lathe at the lab is army owed now, a standing rate
	// while the gap is open; FreeMetalFlow below still bounds it (smallhard.as).
	const float comArmyW = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) ? SmallHardComArmyW() : 0.f;
	if ((!aiFactoryMgr.isAssistRequired && (comArmyW <= 0.f)) || (Brain::gFQFac.length() == 0))
		return w;
	const AIFloat3 me = unit.GetPos(ai.frame);
	CCircuitUnit@ fac = null;
	// The commander's lab at its army price is offered wherever he stands; the walk is billed below.
	float best = 600.f * 600.f;
	for (uint i = 0; i < Brain::gFQFac.length(); ++i) {
		CCircuitUnit@ f = Brain::gFQFac[i];
		if ((f is null) || (f.CountQueued(null) <= 0))
			continue;
		const float d2 = me.SqDistance2D(f.GetPos(ai.frame));
		if (d2 < best) {
			best = d2;
			@fac = f;
		}
	}
	if (fac is null)
		return w;
	const int uid = int(unit.circuitDef.id);
	float eFeed = 1.f;
	{
		const float eInc = Eco::EInc();
		const float ePull = Eco::EPull();
		if ((ePull > 1.f) && (eInc < ePull))
			eFeed = eInc / ePull;
	}
	float drain = Catalog::gBuildPower[uid] * (7.f / 80.f) * eFeed;
	const float mFree = FreeMetalFlow();
	if (mFree < drain)
		drain = mFree;
	if (drain <= 0.05f)
		return w;
	const float speed = Catalog::gSpeed[uid];
	const float walkSec = (speed > 1.f) ? (sqrt(best) / speed) : 60.f;
	// A FLOOR, priced as one: the stint's metal as a one-off over the
	// market's horizon, not a standing rate.
	float H = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	if (H < 1.f)
		H = 900.f;
	// WASTE IS FREE LATHE -- the nano want's own law: while metal overflows a
	// hand on the line converts metal being thrown away, so the stint is worth
	// that rate standing, not a one-off amortised into nothing.
	// ...but only for a hand that cannot raise a lathe itself: one that can is
	// worth more raising the nano that turns the waste into builds after it
	// leaves (a guard's stint adds nothing that stays).
	float over = (HandBuildsNano(uid) && (MFullTrust() >= 0.5f)) ? 0.f : OverflowM();
	if (over > drain)
		over = drain;
	Want g;
	g.kind = WK_ASSIST;
	g.pos = fac.GetPos(ai.frame);
	g.spotId = int(fac.id);
	g.gain = drain * 10.f / H + over + comArmyW * drain;
	g.mCost = drain * 10.f * MCostScale();
	g.tCost = (walkSec + 10.f) * WageOf(unit);
	g.value = g.gain / (g.mCost + g.tCost);
	++gFacGuardBids;
	if (g.value <= w.value)
		return w;
	++gFacGuardWins;
	if (ai.frame >= gNextFacGuardLog) {
		gNextFacGuardLog = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: facguard " + unit.circuitDef.GetName()
			+ " bids=" + gFacGuardBids + " wins=" + gFacGuardWins
			+ " over=" + formatFloat(over, "", 0, 1)
			+ " drain=" + formatFloat(drain, "", 0, 1)
			+ " v=" + formatFloat(g.value * 1000.f, "", 0, 2)
			+ " beat=" + formatFloat(w.value * 1000.f, "", 0, 2));
	}
	@gAssistTarget = fac;
	gAssistTargetId = fac.id;
	gAssistGuardS = 10;
	return g;
}

// The guard priced as the priced assist is: the order's gain times the seconds this hand's drain brings it
// forward, over the payback horizon. Every queued lab is a candidate; the walk is in the price.
int gLaBids = 0, gLaWins = 0, gLaLogAt = 0;
Want@ LabAssistGuard(CCircuitUnit@ unit, const Want& in priced)
{
	Want w = priced;
	const int uid = int(unit.circuitDef.id);
	float eFeed = 1.f;
	{
		const float eInc = Eco::EInc();
		const float ePull = Eco::EPull();
		if ((ePull > 1.f) && (eInc < ePull))
			eFeed = eInc / ePull;
	}
	float drain = Catalog::gBuildPower[uid] * (7.f / 80.f) * eFeed;
	const float mFree = FreeMetalFlow();
	if (mFree < drain)
		drain = mFree;
	if (drain <= 0.05f)
		return w;
	float H = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	if (H < 1.f)
		H = 900.f;
	const float speed = Catalog::gSpeed[uid];
	const AIFloat3 me = unit.GetPos(ai.frame);
	const float wage = WageOf(unit);
	const float over0 = (HandBuildsNano(uid) && (MFullTrust() >= 0.5f)) ? 0.f : OverflowM();
	Want best;
	CCircuitUnit@ bestFac = null;
	float bestOcc = 0.f, bestG = 0.f;
	for (uint i = 0; i < Brain::gFQFac.length(); ++i) {
		CCircuitUnit@ f = Brain::gFQFac[i];
		const int d = LabOrderOf(f);
		if (d <= 0)
			continue;
		const int fd = int(f.circuitDef.id);
		const float G = LabProductG(fd, d);
		const AIFloat3 fp = f.GetPos(ai.frame);
		const float B = Catalog::gBuildPower[fd] * (7.f / 80.f) + NanoLatheReaching(fp);
		if (B <= 0.f)
			continue;
		const float R = (Catalog::gCostM[d] > 1.f) ? Catalog::gCostM[d] : 1.f;
		const float saved = R * drain / (B * (B + drain));
		const float occ = R / (B + drain);
		const float walkSec = (speed > 1.f) ? (me.distance2D(fp) / speed) : 60.f;
		float over = (over0 > drain) ? drain : over0;
		Want g;
		g.kind = WK_ASSIST;
		g.pos = fp;
		g.spotId = int(f.id);
		g.gain = G * saved / H + over;
		g.mCost = 1.f;
		g.tCost = (walkSec + occ) * wage;
		g.value = g.gain / (g.mCost + g.tCost);
		++gLaBids;
		if (g.value > best.value) {
			best = g;
			@bestFac = f;
			bestOcc = occ;
			bestG = G;
		}
	}
	if ((bestFac is null) || (best.value <= w.value))
		return w;
	++gLaWins;
	if (ai.frame >= gLaLogAt) {
		gLaLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: labassist t=" + ai.teamId + " " + unit.circuitDef.GetName()
			+ " -> " + bestFac.circuitDef.GetName() + " G=" + formatFloat(bestG, "", 0, 2)
			+ " v=" + formatFloat(best.value * 1000.f, "", 0, 2)
			+ " beat=" + formatFloat(w.value * 1000.f, "", 0, 2)
			+ " bids=" + gLaBids + " wins=" + gLaWins);
	}
	@gAssistTarget = bestFac;
	gAssistTargetId = bestFac.id;
	gAssistGuardS = int(bestOcc) + 10;
	return best;
}

//------------------------------------------------------------------------------
// apex-patch (local) 142: THE HOST'S GANTRY GETS HANDS (user 2026-12-19: "could nearby bots send one or two builders to
// assist with the build as well? ... actually all bots that have a base near"; "the host should have the commander help
// build the gantry as well"; spec docs/superpowers/specs/2026-12-19-apex-gantry-guard-crew-design.md). Stock ProposeUnlockAssist
// holds its ally-gantry branch under !defence and both its callers pass true, so it never ran; this offers the one
// branch that matters, with the same fields (gAssistAllyId, gAssistGuardS), so Execute issues the stock ally-assist
// order (TaskB::GuardAlly) and logs its ally-gantry line.
// ACCEPTED: AllyGuardsOn counts our own guards on the frame, so two seats can each send 2; a guard whose frame dies
// ends on its timeout.
//------------------------------------------------------------------------------
int gGgcCrewUnit = -1;
int gGgcComFrame = -1;

// A constructor of a neighbour seat: a hand for the host's rising gantry, or an empty want.
Want@ ProposeGantCrew(CCircuitUnit@ ggcU)
{
	Want@ ggcW = Want();
	const int ggcN = int(ai.GetTunable("apex_gant_crew_n", TUNE_GANT_CREW_N));
	if ((ggcN <= 0) || !TeamGantActive() || TeamGantIsHost() || !Builder::gHomeSet || (ggcU.circuitDef is null)
		|| !ggcU.circuitDef.IsMobile() || ggcU.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return ggcW;
	const int ggcFrame = int(ai.ReadTeamValue(gTgSeat, TV_TG_FRAME, -1.f));
	if (ggcFrame < 0)
		return ggcW;
	AIFloat3 ggcOwnAt;
	Id ggcOwnId = Id(-1);
	if (OwnGantryRising(ggcOwnAt, ggcOwnId))
		return ggcW;   // a seat with its own gantry rising sends nobody
	AllyGantScan();
	int ggcRow = -1;
	for (uint ggcI = 0; (ggcRow < 0) && (ggcI + 4 < gAllyGant.length()); ggcI += 5)
		if (int(gAllyGant[ggcI + 3]) == ggcFrame)
			ggcRow = int(ggcI);
	if (ggcRow < 0)
		return ggcW;
	const uint ggcR = uint(ggcRow);
	const int ggcDef = int(gAllyGant[ggcR + 2]);
	const float ggcDone = gAllyGant[ggcR + 4];
	if (!Catalog::ValidId(ggcDef) || !IsGantryDef(ggcDef) || (ggcDone >= 1.f))
		return ggcW;
	AIFloat3 ggcAt(gAllyGant[ggcR], 0.f, gAllyGant[ggcR + 1]);
	ggcAt.y = ai.GetElevationAt(ggcAt);
	if ((Builder::gHomePos.distance2D(ggcAt) > ai.GetTunable("apex_gant_crew_r", TUNE_GANT_CREW_R))
		|| (AllyGuardsOn(ggcFrame) >= ggcN))
		return ggcW;
	// three constructors at least, and the asker is not the last one at home
	int ggcCons = 0;
	int ggcHome = 0;
	for (uint ggcK = 0; ggcK < gWorkers.length(); ++ggcK) {
		CCircuitUnit@ ggcO = gWorkers[ggcK];
		if ((ggcO is null) || (ggcO.circuitDef is null) || !ggcO.circuitDef.IsMobile()
			|| ggcO.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
			continue;
		++ggcCons;
		if ((ggcO.id != ggcU.id) && (ggcO.GetPos(ai.frame).distance2D(Builder::gHomePos) <= 1500.f))
			++ggcHome;
	}
	if ((ggcCons < 3) || (ggcHome < 1))
		return ggcW;
	// the walk is shorter than our whole build power would take to raise it (as AllyGantryFor), and the ground is reachable
	const int ggcUd = int(ggcU.circuitDef.id);
	const AIFloat3 ggcHere = ggcU.GetPos(ai.frame);
	const float ggcSpeed = Catalog::gSpeed[ggcUd];
	const float ggcOwnS = (gOwnBpRaw > 0.f) ? (Catalog::gBuildTime[ggcDef] / gOwnBpRaw) : 1e9f;
	if ((ggcSpeed <= 0.f) || (ggcHere.distance2D(ggcAt) / ggcSpeed > ggcOwnS)
		|| !ai.CanDefReach(Catalog::Def(ggcUd), ggcHere, ggcAt))
		return ggcW;
	ggcW.kind = WK_ASSIST;
	ggcW.pos = ggcAt;
	ggcW.spotId = ggcFrame;
	ggcW.gain = 1.f;
	ggcW.mCost = 1.f;
	ggcW.tCost = 1.f;
	ggcW.value = 1.f;
	@ggcW.def = Catalog::Def(ggcDef);
	@gAssistTarget = null;
	gAssistTargetId = -1;
	gAssistAllyId = ggcFrame;
	gAssistGuardS = int(Catalog::gCostM[ggcDef] * (1.f - ggcDone) / Requests::DRAIN) + 10;
	gGgcCrewUnit = int(ggcU.id);
	return ggcW;
}

// Execute sent the hand: one line per send.
void GgcCrewSent(CCircuitUnit@ ggcU, int ggcFrame)
{
	if (gGgcCrewUnit != int(ggcU.id))
		return;
	gGgcCrewUnit = -1;
	AiLog(Factory::T() + "apex: gant-crew t=" + ai.teamId + " -> host=t" + gTgSeat + " frame=#" + ggcFrame
		+ " sent=" + AllyGuardsOn(ggcFrame));
}

// The host's commander helps build its own rising gantry, inside apex_gant_com_r and out of a fight.
Want@ GgcComAssist(CCircuitUnit@ ggcU)
{
	Want@ ggcW = Want();
	const float ggcR = ai.GetTunable("apex_gant_com_r", TUNE_GANT_COM_R);
	if ((ggcR <= 0.f) || !TeamGantIsHost() || (ComDecision() != COM_WORK))
		return ggcW;
	AIFloat3 ggcAt;
	Id ggcId = Id(-1);
	if (!OwnGantryRising(ggcAt, ggcId))
		return ggcW;
	CCircuitUnit@ ggcFr = ai.GetTeamUnit(ggcId);
	if ((ggcFr is null) || (ggcFr.circuitDef is null))
		return ggcW;
	const AIFloat3 ggcHere = ggcU.GetPos(ai.frame);
	if ((ggcHere.distance2D(ggcAt) > ggcR) || !ai.CanDefReach(Catalog::Def(int(ggcU.circuitDef.id)), ggcHere, ggcAt))
		return ggcW;
	float ggcDone = ggcFr.GetHealthPercent();
	ggcDone = (ggcDone < 0.f) ? 0.f : ((ggcDone > 1.f) ? 1.f : ggcDone);
	const int ggcDef = int(ggcFr.circuitDef.id);
	ggcW.kind = WK_ASSIST;
	ggcW.pos = ggcAt;
	ggcW.spotId = int(ggcFr.id);
	ggcW.gain = 1.f;
	ggcW.mCost = 1.f;
	ggcW.tCost = 1.f;
	ggcW.value = 1.f;
	@ggcW.def = Catalog::Def(ggcDef);
	@gAssistTarget = ggcFr;
	gAssistTargetId = ggcFr.id;
	gAssistGuardS = int(Catalog::gCostM[ggcDef] * (1.f - ggcDone) / Requests::DRAIN) + 10;
	if (gGgcComFrame != int(ggcId)) {
		gGgcComFrame = int(ggcId);
		AiLog(Factory::T() + "apex: gant-crew t=" + ai.teamId + " com=1 frame=#" + int(ggcId));
	}
	return ggcW;
}

}  // namespace Market
