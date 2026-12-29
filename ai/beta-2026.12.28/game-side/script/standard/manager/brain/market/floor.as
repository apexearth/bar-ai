namespace Market {
// NOBODY STANDS STILL. A constructor that ends an election holding nothing
// is build power the economy already paid for and is not spending, and the
// cheapest useful thing a lathe can always do is point it at work somebody
// else has already started -- a guard auto-assists whatever its target
// builds. Reached from BOTH idle exits of Decide: no want priced positive,
// and (the one that actually fires) every priced want refused by the
// executor.
int gNextFloorLog = 0;

// WHAT THE ARBITER PAID FOR EACH JOB IN FLIGHT. A live builder task carries
// its def and its progress but not its price, so "which of the five things
// we are building matters most" was unanswerable and idle hands went to
// whoever was nearest or happened to be first in a list (apexearth
// 2026-08-26: "if 1 of them is way more important than the rest, I'm hoping
// our constructors will assist the building which is the most important").
// The value the winning Want carried is recorded when the task is commissioned
// and read back here -- the market's own currency, not a second opinion.
array<IUnitTask@> gJobTask;
array<float> gJobVal;
array<float> gJobGain;   // metal/s the finished thing returns -- what an
                         // assist on it is actually accelerating
array<int> gJobKind;
array<float> gJobNn;     // the value net's multiplier the job was bought at; an assist on it carries it
// The job BestJobBoss ranked first, for callers that need to price the help
// rather than just walk to it.
IUnitTask@ gBossJob;
int gJobStamp = 0;   // bumped whenever a job record is added, repriced or dropped

// EVERY BUILD STARTED SLOWS EVERY PROJECT IN PROGRESS (his 10-18): the returns of the jobs we are
// building now, per second, which wait while a new build takes the metal they need. TUNE_INFLIGHT_HOLD.
int gIfhOn = -1, gIfhAt = -1, gIfhStamp = -1, gIfhLogAt = 0;
float gIfhGain = 0.f;
bool InFlightHoldOn()
{
	if (gIfhOn < 0)
		gIfhOn = (ai.GetTunable("apex_inflight_hold", TUNE_INFLIGHT_HOLD) > 0.f) ? 1 : 0;
	return gIfhOn > 0;
}
float InFlightGainM()
{
	if (!InFlightHoldOn())
		return 0.f;
	if ((gIfhAt != ai.frame) || (gIfhStamp != gJobStamp)) {
		gIfhAt = ai.frame;
		gIfhStamp = gJobStamp;
		gIfhGain = 0.f;
		for (uint i = 0; i < gJobTask.length(); ++i) {
			IUnitTask@ t = gJobTask[i];
			if ((t is null) || t.IsDead() || (t.buildDef is null) || (gJobGain[i] <= 0.f)
				|| (Requests::Progress(t) >= 1.f))
				continue;
			gIfhGain += gJobGain[i];
		}
		if (LabAssistOn())
			gIfhGain += LabOrdersGainM();
		if (ai.frame >= gIfhLogAt) {
			gIfhLogAt = ai.frame + 60 * SECOND;
			AiLog("apex: inflight-hold t=" + ai.teamId + " gain=" + NnF(gIfhGain, 1) + " jobs=" + gJobTask.length()
				+ " free=" + NnF(FreeMetalFlow(), 1) + " mInc=" + NnF(Eco::MInc(), 1));
		}
	}
	return gIfhGain;
}

// THE HOLD UNDER SHARED METAL (apex_inflight_ps). In a stall every build runs at once and the metal is split among them,
// so a job finishes after sum_k min(c_k, c_j)/income: a new build of cost C delays job j by min(C, c_j)/income, not
// C/income. The jobs in progress (remaining cost, return) and each lab (a stream: unbounded remaining cost), sorted once
// per frame; the charge for any C is then sum_{c_j<C} r_j c_j + C sum_{c_j>=C} r_j, one binary search.
array<float> gPsC, gPsRC, gPsR;   // ascending remaining cost; prefix sum of r*c; suffix sum of r
int gPsAt = -1, gPsStamp = -1;
bool gPsOnSet = false, gPsOn = false;
bool InFlightPsOn()
{
	if (!gPsOnSet) {
		gPsOnSet = true;
		gPsOn = ai.GetTunable("apex_inflight_ps", TUNE_INFLIGHT_PS) > 0.f;
	}
	return gPsOn;
}

void PsRebuild()
{
	if ((gPsAt == ai.frame) && (gPsStamp == gJobStamp))
		return;
	gPsAt = ai.frame;
	gPsStamp = gJobStamp;
	array<float> c, r;
	for (uint i = 0; i < gJobTask.length(); ++i) {
		IUnitTask@ t = gJobTask[i];
		if ((t is null) || t.IsDead() || (t.buildDef is null) || (gJobGain[i] <= 0.f))
			continue;
		const float prog = Requests::Progress(t);
		if (prog >= 1.f)
			continue;
		c.insertLast(Catalog::gCostM[int(t.buildDef.id)] * (1.f - prog));
		r.insertLast(gJobGain[i]);
	}
	if (LabAssistOn()) {
		for (uint i = 0; i < Brain::gFQFac.length(); ++i) {
			CCircuitUnit@ f = Brain::gFQFac[i];
			const int d = LabOrderOf(f);
			if (d <= 0)
				continue;
			const float g = LabProductG(int(f.circuitDef.id), d);
			if (g <= 0.f)
				continue;
			// A LINE IS A STREAM, NOT A JOB: it runs as long as its gap is open, so a build of any cost slows it
			// for the whole of C/income. Its return is the army gap at fill speed -- zero when nothing threatens,
			// large when their army outgrows ours: the risk of investing while the army is still needed.
			c.insertLast(1e9f);
			r.insertLast(g);
		}
	}
	const uint n = c.length();
	array<uint> ord(n);
	for (uint i = 0; i < n; ++i)
		ord[i] = i;
	for (uint i = 1; i < n; ++i) {   // insertion sort: tens of jobs
		const uint k = ord[i];
		int j = int(i) - 1;
		while ((j >= 0) && (c[ord[uint(j)]] > c[k])) {
			ord[uint(j + 1)] = ord[uint(j)];
			--j;
		}
		ord[uint(j + 1)] = k;
	}
	gPsC.resize(n);
	gPsRC.resize(n + 1);
	gPsR.resize(n + 1);
	gPsRC[0] = 0.f;
	for (uint i = 0; i < n; ++i) {
		gPsC[i] = c[ord[i]];
		gPsRC[i + 1] = gPsRC[i] + r[ord[i]] * c[ord[i]];
	}
	gPsR[n] = 0.f;
	for (int i = int(n) - 1; i >= 0; --i)
		gPsR[uint(i)] = gPsR[uint(i + 1)] + r[ord[uint(i)]];
}

// sum over the jobs in progress of return x min(costX, remaining): metal-seconds of their returns a new build of
// costX holds up, before dividing by income
float InFlightHoldM(float costX)
{
	PsRebuild();
	const uint n = gPsC.length();
	uint lo = 0, hi = n;   // first job whose remaining cost is >= costX
	while (lo < hi) {
		const uint mid = (lo + hi) / 2;
		if (gPsC[mid] < costX)
			lo = mid + 1;
		else
			hi = mid;
	}
	return gPsRC[lo] + costX * gPsR[lo];
}

// THE HOLD'S OTHER HALF. A build that holds the projects in flight pays for their returns; a build
// that adds income speeds every one of them by the share of income it adds (his 10-18: "if upgrading
// a metal extractor lets us build EVERYTHING ELSE 15% faster, isn't it super valuable?"). The caller
// discounts it by the same survival and spendable share as its own stream. TUNE_INCOME_ACCEL.
int gIaOn = -1;
float IncomeAccelM(float addM)
{
	if (gIaOn < 0)
		gIaOn = (ai.GetTunable("apex_income_accel", TUNE_INCOME_ACCEL) > 0.f) ? 1 : 0;
	if ((gIaOn == 0) || (addM <= 0.f))
		return 0.f;
	const float inc = Eco::MInc();
	return addM / ((inc > 1.f) ? inc : 1.f) * InFlightGainM();
}

void NoteJob(IUnitTask@ t, Want@ w)
{
	if ((t is null) || (w is null))
		return;
	++gJobStamp;
	for (uint li = 0; (li < Requests::gLive.length()) && (li < Requests::gLiveVal.length()); ++li) {
		if (Requests::gLive[li] is t) {
			Requests::gLiveVal[li] = w.value;
			Requests::gLiveGain[li] = w.gain;
			break;
		}
	}
	for (uint i = 0; i < gJobTask.length(); ++i) {
		if (gJobTask[i] is t) {
			gJobVal[i] = w.value;
			// without its own speed-up: a job's speed-up summed into the next job's speed-up compounded without bound
			// once danger stopped damping it (the eco test at apex_threat_mul=0: extractor gains of 1.6-12 million)
			gJobGain[i] = w.gain - ((w.accelM > 0.f) ? w.accelM : 0.f);
			gJobKind[i] = w.kind;
			gJobNn[i] = w.nnMult;
			return;
		}
	}
	PlantBoughtNote(w);
	gJobTask.insertLast(t);
	gJobVal.insertLast(w.value);
	gJobGain.insertLast(w.gain - ((w.accelM > 0.f) ? w.accelM : 0.f));
	gJobKind.insertLast(w.kind);
	gJobNn.insertLast(w.nnMult);
}

void JobSweep()
{
	for (uint i = 0; i < gJobTask.length(); ) {
		if ((gJobTask[i] is null) || gJobTask[i].IsDead()) {
			gJobTask.removeAt(i);
			gJobVal.removeAt(i);
			gJobGain.removeAt(i);
			gJobKind.removeAt(i);
			gJobNn.removeAt(i);
			++gJobStamp;
			continue;
		}
		++i;
	}
}

// -1 for work the market never priced -- the engine makes tasks of its own
// (build_chain, the native ladders) and those must not be ranked against a
// number they never had.
float JobValue(IUnitTask@ t)
{
	for (uint i = 0; i < gJobTask.length(); ++i) {
		if (gJobTask[i] is t)
			return gJobVal[i];
	}
	return -1.f;
}

// What the finished building returns, metal/s. -1 for work nobody priced.
float JobNn(IUnitTask@ t)
{
	for (uint i = 0; i < gJobTask.length(); ++i) {
		if (gJobTask[i] is t)
			return gJobNn[i];
	}
	return -1.f;
}
float JobGain(IUnitTask@ t)
{
	for (uint i = 0; i < gJobTask.length(); ++i) {
		if (gJobTask[i] is t)
			return gJobGain[i];
	}
	return -1.f;
}

// THE MOST IMPORTANT THING WE ARE BUILDING THAT THIS UNIT CAN STILL HELP.
// Ranked by what the arbiter paid for it, halved for every hand already on
// site (the second lathe on a site doubles its speed, the tenth adds a
// tenth), and discounted for the walk. Every physical bound the join path
// already enforces still holds -- a saturated site cannot absorb another
// drain, and a site that finishes before the walk ends buys nothing.
// Why no job was joinable, for the floor's own diagnostic line.
int gJobSeen = 0, gJobUnpriced = 0, gJobFar = 0, gJobFull = 0,
	gJobLate = 0, gJobCant = 0, gJobHot = 0;

// BOTH RUNGS OUT OF ONE WALK. "Near only" is a FILTER on the same candidate
// set scored the same way, so the near answer is just the best candidate that
// also passed it -- and the caller asked for near, then for any, walking the
// whole live list, the sweep, the crew bounds and the threat probe twice, and
// four times per idle election once BestJobBoss ran its own pair. The near
// winner is left here; the return is the any-distance winner.
IUnitTask@ gJobNearBest;
// ...and the best one within arm's reach of the hand itself, for a commander
// who is already forward. HERE_R is one light tower's build radius plus a
// short walk: the ground he can work without commuting.
const float HERE_R = 600.f;
IUnitTask@ gJobHereBest;
// THE COMMANDER'S LEASH, one test for the election, the floor and the
// chase: home is the ground our own buildings stand on -- the hull rim
// plus the post distance -- inside the eco leash from the start. Not the
// forward FRACTION (measured to the nearest enemy, a raider in the base
// made 400 elmo from the start read a third of the way to them), not a
// box around the lab (it stood 450 behind the start), not half the leash
// along the axis (the base's own mexes stood 1,400 forward of the start).
// He is the game; a job out there is not worth him.
bool ComFar(const AIFloat3& in p)
{
	if (!Builder::gHomeSet)
		return false;
	const float leash = ai.GetTunable("apex_eco_leash", TUNE_ECO_LEASH);
	// Half the rear's leash in any direction. Not along the base axis: on
	// Glacier Pass the axis ran perpendicular to the enemy and a teeth
	// site 1,500 out read as home. The rim below can only tighten this,
	// never loosen it -- every forward tower he builds extends the hull,
	// so an uncapped rim walked him to the middle one post at a time.
	if (p.distance2D(Builder::gHomePos) > 0.5f * leash)
		return true;
	// UNTIL THEY HAVE FIELDED A UNIT THE RIM IS NOT A BOUNDARY: at minute one
	// it is the lab and two solars, and every home mex reads "past it".
	if (!Military::FoeArmySeen())
		return false;
	// The commander's home is the base proper, not its outermost mex: the
	// uncapped rim called a flank claim home and he died there.
	if (!gPfRimOk)
		return false;
	const float past = PfCoreRimDist(p);
	// ...and nothing FORWARD of the rim at all: a mex claim 1,580 elmos
	// out toward the middle, 190 past the core rim, was a walk to mid and
	// a Janus (his "the walk to mid killed the economy").
	if ((past > 0.f) && (Military::ForwardFraction(p) > 0.1f))
		return true;
	return past > 400.f;
}

// What BestLiveJob reads of each live job that does not depend on the asker,
// taken once per frame. Every constructor's election walked the live list and
// did two linear lookups and a crew x guard-ledger scan per job: jobs-squared
// work per asker.
array<IUnitTask@> gJcTask;
array<float> gJcVal;
array<float> gJcGain;
array<AIFloat3> gJcPos;
array<bool> gJcOnMap;
array<bool> gJcFar;
array<float> gJcProg;
array<float> gJcRing;
array<int> gJcGuards;
array<uint> gJcBusy;   // the crew, read once per fill: Workers() builds a unit array per call
int gJcFrame = -1;
int gJcJobStamp = -1;
int gJcLiveStamp = -1;
int gJcGuardStamp = -1;
bool gJcLeashed = false;

int gJcFill = 0;
void JobCacheFill(bool leashed)
{
	JobSweep();
	Requests::SweepDead();
	if ((gJcFrame == ai.frame) && (gJcJobStamp == gJobStamp)
		&& (gJcLiveStamp == Requests::gLiveStamp)
		&& (gJcGuardStamp == gGuardStamp) && (gJcLeashed == leashed))
		return;
	const double _tF = Perf::T0();
	++gJcFill;
	gJcFrame = ai.frame;
	gJcJobStamp = gJobStamp;
	gJcLiveStamp = Requests::gLiveStamp;
	gJcGuardStamp = gGuardStamp;
	gJcLeashed = leashed;
	gJcTask.resize(0);
	gJcVal.resize(0);
	gJcGain.resize(0);
	gJcPos.resize(0);
	gJcOnMap.resize(0);
	gJcFar.resize(0);
	gJcProg.resize(0);
	gJcRing.resize(0);
	gJcGuards.resize(0);
	gJcBusy.resize(0);
	const bool aligned = (Requests::gLiveVal.length() == Requests::gLive.length())
			&& (Requests::gLiveGain.length() == Requests::gLive.length());
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ cand = Requests::gLive[i];
		if ((cand is null) || cand.IsDead()
			|| (cand.GetType() != Task::Type::BUILDER)
			|| (cand.buildDef is null))
			continue;
		const float val = aligned ? Requests::gLiveVal[i] : JobValue(cand);
		if (aligned && ((gJcFill & 63) == 0)) {
			Perf::Note("as.check");
			if ((JobValue(cand) != val) || ((val > 0.f) && (JobGain(cand) != Requests::gLiveGain[i])))
				Perf::Note("as.mismatch");
		}
		const AIFloat3 where = cand.GetBuildPos();
		const bool onMap = OnMap(where);
		gJcTask.insertLast(cand);
		gJcVal.insertLast(val);
		gJcGain.insertLast((val > 0.f) ? (aligned ? Requests::gLiveGain[i] : JobGain(cand)) : -1.f);
		gJcPos.insertLast(where);
		gJcOnMap.insertLast(onMap);
		gJcFar.insertLast((val > 0.f) && onMap && leashed && EcoFar(where));
		gJcProg.insertLast(Requests::Progress(cand));
		gJcRing.insertLast(Requests::RingSeen(cand));
		// One crew array per row: Workers() and GuardsOnJob() each built their own.
		array<CCircuitUnit@>@ crew = cand.GetUnits();
		int guards = 0;
		if ((val > 0.f) && (crew !is null)) {
			for (uint c = 0; c < crew.length(); ++c) {
				if (crew[c] !is null)
					guards += GuardsOn(crew[c].id);
			}
		}
		gJcGuards.insertLast(guards);
		gJcBusy.insertLast((crew is null) ? 0 : crew.length());
	}
	Perf::Add("as.fill", _tF);
	Perf::AddUs("as.rows.live", double(Requests::gLive.length()));
	Perf::AddUs("as.rows.job", double(gJobTask.length()));
}

IUnitTask@ BestLiveJob(CCircuitUnit@ unit, bool requireFeed)
{
	gJobSeen = 0; gJobUnpriced = 0; gJobFar = 0; gJobFull = 0;
	gJobLate = 0; gJobCant = 0; gJobHot = 0;
	@gJobNearBest = null;
	@gJobHereBest = null;
	float nearScore = 0.f;
	float hereScore = 0.f;
	IUnitTask@ best = null;
	float bestScore = 0.f;
	const AIFloat3 me = unit.GetPos(ai.frame);
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	// EcoFar's first two terms do not read the site; taken once.
	const bool leashed = EcoQuiet() && Builder::gHomeSet;
	const bool isComm = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	JobCacheFill(leashed);
	for (uint i = 0; i < gJcTask.length(); ++i) {
		IUnitTask@ cand = gJcTask[i];
		if (cand.IsDead())
			continue;
		if (cand is unit.task)
			continue;
		++gJobSeen;
		const float val = gJcVal[i];
		if (val <= 0.f) {
			++gJobUnpriced;
			continue;   // never priced, or priced at nothing
		}
		const AIFloat3 where = gJcPos[i];
		if (!gJcOnMap[i])
			continue;
		const bool far = isComm ? ComFar(where) : gJcFar[i];
		if (far)
			++gJobFar;
		const float progress = gJcProg[i];
		// Starting a building needs the build option; adding a lathe to a
		// nanoframe that already stands does not.
		if ((progress <= 0.f) && !unit.circuitDef.CanBuild(cand.buildDef)) {
			++gJobCant;
			continue;
		}
		const uint busy = gJcBusy[i];
		// The score needs nothing the gates below compute, so a job that could not raise any of
		// the three bests it is eligible for is passed over before them: the gates only remove.
		const float dist = me.distance2D(where);
		const float walkSec = (speed > 1.f) ? (dist / speed) : 60.f;
		const float hands = float(busy) + float(gJcGuards[i])
				+ gJcRing[i] * (NANO_ABSORB / 200.f) / Requests::DRAIN;
		const float score = val / (hands + 1.f) / (1.f + walkSec / 60.f);
		if ((score <= bestScore) && (far || (score <= nearScore))
			&& ((dist >= HERE_R) || (score <= hereScore)))
			continue;
		// THE CREW CAP IS A CLAIM ABOUT THE ECONOMY, NOT ABOUT THIS SITE:
		// SiteWorkerCap splits the income's hands EVENLY over live sites, so
		// with thirteen of them every one reads "full" at a single lathe --
		// measured, and it is why this rung never fired at all. While the
		// economy has flow going unspent there is room for another lathe, and
		// it belongs to the most valuable job rather than to whichever site
		// happened to fall under its equal share. Self-limiting with no
		// number anywhere: each hand that joins raises pull and closes the
		// gap behind it.
		if (requireFeed && (busy >= Requests::CrewCapFor(cand, Requests::SiteWorkerCap(cand.buildDef)))
			&& (FreeMetalFlow() < Requests::DRAIN)) {
			++gJobFull;
			continue;   // the income genuinely cannot feed another hand
		}
		if (Requests::JoinArriveOn()) {
			if (!Requests::JoinOkTask(requireFeed ? Requests::JA_FLOOR : Requests::JA_ASSIST,
					unit, cand, gJcGain[i])) {
				++gJobLate;
				continue;
			}
		} else {
			if (requireFeed
				&& !Requests::WorthJoiningSite(cand, dist, speed,
					Catalog::gBuildPower[int(unit.circuitDef.id)])) {
				++gJobLate;
				continue;   // it lands before we arrive
			}
			if (Builder::ThreatFor(unit, where) > Builder::CON_THREAT_VETO) {
				++gJobHot;
				continue;
			}
			// The hands on it are its crew, the guards already following that
			// crew, and the ring SEEN lathing it (his watched seat: 30 guards on
			// one nano builder at a site full of turrets, advanced converters
			// raised alone where none stood).
			if (requireFeed
				&& Requests::NanoFed(cand, (busy > 0) ? busy : 1, dist, speed)) {
				++gJobFull;
				continue;
			}
		}
		if (!far && (score > nearScore)) {
			nearScore = score;
			@gJobNearBest = cand;
		}
		// THE WORK HE IS STANDING IN, for a hand that has already walked out.
		// "Near" above is measured from HOME, so once the commander is
		// forward every job around him reads far and the near-preference
		// pulls him back. His rule 2026-09-22: having walked to a mid mex
		// he should spend time there rather than commute -- and standing
		// there is what defends it.
		if ((dist < HERE_R) && (score > hereScore)) {
			hereScore = score;
			@gJobHereBest = cand;
		}
		if (score > bestScore) {
			bestScore = score;
			@best = cand;
		}
	}
	return best;
}

// The hand working the most valuable job, for callers that guard a UNIT
// rather than take the task -- the priced assist want's target.
// WHICH JOB MATTERS MOST is a different question from WHETHER ANOTHER LATHE
// CAN BE FED. When the economy has nothing unspent, no hand adds progress
// anywhere -- but the hand should still be standing beside the work that
// matters most, because that is where it starts drawing the moment flow
// frees. So this ranks with the feed test off.
// A boss this hand cannot reach is a guard that dies as unreach a second later, every second: two ship cons
// guarded land work 4,000 elmos inland 154 times in 35 s (Isthmus 10-23). The test C++ applies.
bool FloorCanReach(CCircuitUnit@ unit, const AIFloat3& in at)
{
	if (!OnMap(at))
		return false;
	const int uid = int(unit.circuitDef.id);
	const AIFloat3 up = unit.GetPos(ai.frame);
	const float r = Catalog::gBuildDist[uid] + 64.f;
	return !ai.CanDefReachAt(Catalog::Def(uid), up, up, r) || ai.CanDefReachAt(Catalog::Def(uid), up, at, r);
}

CCircuitUnit@ BestJobBoss(CCircuitUnit@ unit)
{
	@gBossJob = null;
	IUnitTask@ any = BestLiveJob(unit, false);
	// A commander who is already outside the leash finishes what is around
	// him before he walks home for work.
	IUnitTask@ job = null;
	// A commander far from home takes work HERE: keeping him forward was
	// bought on a metric that is a coin flip within a start box (AUC 0.528)
	// while we lost 1.81 commanders a game to BARb's 0.38.
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
		&& ComFar(unit.GetPos(ai.frame)) && (gJobHereBest !is null))
		@job = gJobHereBest;
	if (job is null)
		@job = (gJobNearBest !is null) ? gJobNearBest : any;
	if (job is null)
		return null;
	if (!FloorCanReach(unit, job.GetBuildPos()))
		return null;
	if (CrewSplitOn() && !CrewIsField(unit) && FieldSite(job.GetBuildPos())
		&& !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return null;   // the home crew does not walk out to field work
	@gBossJob = job;
	array<CCircuitUnit@>@ on = job.GetUnits();
	if ((on is null) || (on.length() == 0))
		return null;
	for (uint i = 0; i < on.length(); ++i) {
		if ((on[i] !is null) && (on[i].id != unit.id))
			return on[i];
	}
	return null;
}

// What to lend a lathe to, best first: build power compounds, so a worker
// raising a nano outranks one raising a factory, which outranks any other
// build, which outranks a line that merely has something queued. Guards,
// patrols and reclaims are not bosses -- a guard chain does no work.
CCircuitUnit@ FloorBoss(CCircuitUnit@ unit, bool nearOnly)
{
	CCircuitUnit@ nano = null;
	CCircuitUnit@ fac = null;
	CCircuitUnit@ any = null;
	const bool leashed = nearOnly && EcoQuiet() && Builder::gHomeSet;
	const bool isComm = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	const bool homeCrew = CrewSplitOn() && !CrewIsField(unit) && !isComm;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ w = gWorkers[i];
		if ((w is null) || (w.id == unit.id) || (w.task is null))
			continue;
		if (w.task.GetType() != Task::Type::BUILDER)
			continue;
		if (homeCrew && FieldSite(w.task.GetBuildPos()))
			continue;
		if (isComm ? ComFar(w.GetPos(ai.frame)) : (leashed && EcoFar(w.GetPos(ai.frame))))
			continue;
		const int bt = int(w.task.GetBuildType());
		{
			const bool open = (bt == int(Task::BuildType::NANO)) ? (nano is null)
					: ((bt == int(Task::BuildType::FACTORY)) ? (fac is null) : (any is null));
			if (open && !FloorCanReach(unit, w.task.GetBuildPos()))
				continue;
		}
		if (Requests::JoinArriveOn() && (w.task.buildDef !is null)) {
			const bool slotTaken = (bt == int(Task::BuildType::NANO)) ? (nano !is null)
					: ((bt == int(Task::BuildType::FACTORY)) ? (fac !is null) : (any !is null));
			if (slotTaken
				|| !Requests::JoinOkTask(Requests::JA_FLOOR, unit, w.task, JobGain(w.task)))
				continue;
		}
		if (bt == int(Task::BuildType::NANO)) {
			if (nano is null)
				@nano = w;
		} else if (bt == int(Task::BuildType::FACTORY)) {
			if (fac is null)
				@fac = w;
		} else if ((bt != int(Task::BuildType::GUARD))
				&& (bt != int(Task::BuildType::PATROL))
				&& (bt != int(Task::BuildType::WAIT))
				&& (bt != int(Task::BuildType::COMBAT))
				&& (bt != int(Task::BuildType::RECLAIM))
				&& (bt != int(Task::BuildType::RESURRECT))) {
			if (any is null)
				@any = w;
		}
	}
	if (nano !is null)
		return nano;
	if (fac !is null)
		return fac;
	if (any !is null)
		return any;
	for (uint i = 0; i < Brain::gFQFac.length(); ++i) {
		CCircuitUnit@ f = Brain::gFQFac[i];
		if (f is null)
			continue;
		if (leashed && EcoFar(f.GetPos(ai.frame)))
			continue;
		if (f.CountQueued(null) > 0)
			return f;
	}
	return null;
}

// SPARE HANDS: distinct constructors the market had nothing for in the last 30 s. The con floors subtract them --
// a hand standing spare is supply already there (his 11-14 game: 120+ air cons on make-work assists, "no positive
// want", while the floor asked for 98).
array<int> gSpareId;
array<int> gSpareAt;
array<bool> gSpareFly;
void NoteSpareHand(int id, bool fly)
{
	for (uint i = 0; i < gSpareId.length(); ++i) {
		if (gSpareId[i] == id) {
			gSpareAt[i] = ai.frame;
			return;
		}
	}
	gSpareId.insertLast(id);
	gSpareAt.insertLast(ai.frame);
	gSpareFly.insertLast(fly);
}
// kind: 0 walkers, 1 flyers, 2 any -- each floor subtracts the spare hands of the kind it counts
int SpareHands(int kind = 2)
{
	if (ai.GetTunable("apex_con_spare", 1.f) <= 0.f)
		return 0;
	int n = 0;
	for (int i = int(gSpareId.length()) - 1; i >= 0; --i) {
		if (ai.frame - gSpareAt[i] > 30 * SECOND) {
			gSpareId.removeAt(uint(i));
			gSpareAt.removeAt(uint(i));
			gSpareFly.removeAt(uint(i));
		} else if ((kind == 2) || ((kind == 1) == gSpareFly[i])) {
			++n;
		}
	}
	return n;
}

// THE NEXT JOB'S DOORSTEP (his 12-14): a hand with nothing it can feed waits beside the planned job nearest to being
// worth starting, inside its reach, so it is there when that job's turn comes; waiting is a job too. Before this every
// such hand guarded the one job that mattered most and 125 constructors stood in each other's way. A doorstep holds
// the hulls that fit in the ring within reach of the site, each with room to walk.
array<int> gSbU;
array<int> gSbP;
array<int> gSbUntil;
int gSbN = 0, gSbFull = 0, gSbRoad = 0, gSbLogAt = 0;

int StandbyCount(int pid)
{
	int n = 0;
	for (uint i = 0; i < gSbP.length(); ) {
		if (gSbUntil[i] < ai.frame) {
			gSbU.removeAt(i);
			gSbP.removeAt(i);
			gSbUntil.removeAt(i);
			continue;
		}
		if (gSbP[i] == pid)
			++n;
		++i;
	}
	return n;
}

IUnitTask@ StandbyNext(CCircuitUnit@ unit)
{
	if (!PlannerOn())
		return null;
	const int uid = int(unit.id);
	for (uint i = 0; i < gSbU.length(); ++i) {
		if (gSbU[i] == uid) {
			gSbU.removeAt(i);
			gSbP.removeAt(i);
			gSbUntil.removeAt(i);
			break;
		}
	}
	const int ud = int(unit.circuitDef.id);
	const float reach = Catalog::gBuildDist[ud];
	const float hull = 32.f * float((Catalog::gFootX[ud] > 0) ? Catalog::gFootX[ud] : 1);
	const AIFloat3 me = unit.GetPos(ai.frame);
	const AIFloat3 home = Builder::gHomeSet ? Builder::gHomePos : me;
	const int dwell = 20 * SECOND;
	for (uint i = 0; i < gPnOrd.length(); ++i) {
		PnProj@ q = gPnOrd[i];
		if (q.gone || (q.t !is null) || (q.w is null) || (q.w.def is null) || (q.sv <= 0.f) || !OnMap(q.w.pos)
			|| !unit.circuitDef.CanBuild(q.w.def) || PlFailed(q.w))
			continue;
		const float rT = 8.f * float(Catalog::gFootX[int(q.w.def.id)]);
		const float rO = rT + reach;
		const float room = 3.1416f * (rO * rO - rT * rT) / (hull * hull);
		const int n = StandbyCount(q.id);
		if (float(n) + 1.f > room) {
			++gSbFull;
			continue;
		}
		if (PnRoad(unit, q) <= 0.f) {
			++gSbRoad;
			continue;
		}
		float dx = home.x - q.w.pos.x;
		float dz = home.z - q.w.pos.z;
		float dl = sqrt(dx * dx + dz * dz);
		if (dl < 1.f) {
			dx = 1.f;
			dz = 0.f;
			dl = 1.f;
		}
		const float a = atan2(dz, dx) + ((n % 2 == 0) ? 1.f : -1.f) * 0.45f * float((n + 1) / 2);
		const float r = rT + 0.6f * reach;
		AIFloat3 at = AIFloat3(q.w.pos.x + r * cos(a), q.w.pos.y, q.w.pos.z + r * sin(a));
		if (!OnMap(at))
			at = q.w.pos;
		if (me.distance2D(q.w.pos) <= rO)
			at = me;
		IUnitTask@ mt = aiBuilderMgr.Enqueue(TaskB::Move(Task::Priority::LOW, at, dwell));
		if (mt is null)
			return null;
		gSbU.insertLast(uid);
		gSbP.insertLast(q.id);
		gSbUntil.insertLast(ai.frame + dwell);
		++gSbN;
		if (ai.frame >= gSbLogAt) {
			gSbLogAt = ai.frame + 30 * SECOND;
			AiLog(Factory::T() + "apex: standby t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + uid
				+ " by " + q.w.def.GetName() + " at=" + int(q.w.pos.x) + "," + int(q.w.pos.z)
				+ " sv=" + formatFloat(q.sv, "", 0, 2) + " here=" + (n + 1) + "/" + int(room)
				+ " n=" + gSbN + " full=" + gSbFull + " road=" + gSbRoad + " standing=" + gSbU.length());
		}
		return mt;
	}
	return null;
}

IUnitTask@ IdleFloor(CCircuitUnit@ unit, const string &in why)
{
	if (unit is null)
		return null;
	const bool isComm = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	if (!isComm)
		NoteSpareHand(int(unit.id), unit.circuitDef.IsAbleToFly());
	const bool logIt = (ai.frame >= gNextFloorLog);
	// The commander takes only jobs inside his leash (ComFar). Far out
	// with nothing near, he walks home (below), never to any job.
	// FIRST CHOICE: take the most valuable job in flight and work it
	// directly. Taking the task beats guarding whoever holds it -- the hand
	// is counted on the site, so the crew bounds see it and the next idle
	// con ranks the same site as one hand busier.
	{
		IUnitTask@ any = BestLiveJob(unit, true);
		IUnitTask@ job = gJobNearBest;
		if ((job is null) && !isComm)
			@job = any;
		if (job !is null) {
			if (logIt) {
				gNextFloorLog = ai.frame + 30 * SECOND;
				AiLog("apex: floor " + unit.circuitDef.GetName() + " #" + unit.id
					+ " -> join:" + ((job.buildDef is null) ? "?" : job.buildDef.GetName())
					+ " v=" + formatFloat(JobValue(job) * 1000.f, "", 0, 2)
					+ " hands=" + Requests::Workers(job)
					+ " (" + why + ")");
			}
			Requests::JoinTaken(Requests::JA_FLOOR, unit, job, job, job.GetBuildPos());
			return job;
		}
	}
	if (logIt) {
		AiLog("apex: floor-diag live=" + Requests::gLive.length()
			+ " priced=" + gJobTask.length()
			+ " seen=" + gJobSeen + " unpriced=" + gJobUnpriced
			+ " far=" + gJobFar + " cant=" + gJobCant + " full=" + gJobFull
			+ " late=" + gJobLate + " hot=" + gJobHot);
	}
	// The commander stays inside the leash: his death is the game, and a
	// cross-map assist is exactly the walk that kills him.
	// Nothing can be fed right now: stand beside the work that matters most,
	// and fall back to the class order only for work nobody priced.
	if (!isComm) {
		IUnitTask@ sb = StandbyNext(unit);
		if (sb !is null)
			return sb;
	}
	CCircuitUnit@ boss = BestJobBoss(unit);
	if (boss is null)
		@boss = FloorBoss(unit, true);
	if ((boss is null) && !isComm)
		@boss = FloorBoss(unit, false);
	if (boss !is null) {
		// SHORT LEASH. A held builder task is not re-elected, so the floor
		// must not lock a lathe out of the market: the priced assist want
		// commits for a minute, this one only fills the gap until the next
		// election has something to say.
		// join-arrive: BestJobBoss and FloorBoss priced it
		IUnitTask@ gt = aiBuilderMgr.Enqueue(TaskB::Guard(Task::Priority::LOW,
				boss, false, 15 * SECOND));
		if (gt !is null) {
			GuardNote(unit, boss);
			IUnitTask@ fj = JobOfBoss(boss);
			if (fj !is null)
				Requests::JoinTaken(Requests::JA_FLOOR, unit, fj, gt, fj.GetBuildPos());
			if (logIt) {
				gNextFloorLog = ai.frame + 30 * SECOND;
				AiLog("apex: floor " + unit.circuitDef.GetName() + " #" + unit.id
					+ " -> assist:" + boss.circuitDef.GetName() + " #" + boss.id
					+ " on " + (((boss.task is null) || (boss.task.buildDef is null))
						? "?" : boss.task.buildDef.GetName())
					+ " (" + why + ")");
			}
			return gt;
		}
	}
	// A commander with nothing to do out past his leash walks home first.
	if (isComm && ComFar(unit.GetPos(ai.frame))) {
		IUnitTask@ home = Builder::Retreat(unit);
		if (home !is null) {
			if (logIt) {
				gNextFloorLog = ai.frame + 30 * SECOND;
				AiLog("apex: floor " + unit.circuitDef.GetName() + " #" + unit.id
					+ " -> home, past the leash (" + why + ")");
			}
			return home;
		}
	}
	// Nothing to help: metal lying on the ground is still metal.
	IUnitTask@ rt = Builder::IdleFeatureReclaim(unit, isComm);
	if (rt !is null) {
		if (logIt) {
			gNextFloorLog = ai.frame + 30 * SECOND;
			AiLog("apex: floor " + unit.circuitDef.GetName() + " #" + unit.id
				+ " -> reclaim (" + why + ")");
		}
		return rt;
	}
	// Last resort: sit on the farm, where a patrol auto-assists anything
	// that starts there rather than standing wherever it stopped.
	if (gFarmSet) {
		IUnitTask@ pt = aiBuilderMgr.Enqueue(TaskB::Patrol(Task::Priority::LOW,
				gFarmPos, 20 * SECOND));
		if (pt !is null) {
			if (logIt) {
				gNextFloorLog = ai.frame + 30 * SECOND;
				AiLog("apex: floor " + unit.circuitDef.GetName() + " #" + unit.id
					+ " -> farm patrol (" + why + ")");
			}
			return pt;
		}
	}
	if (logIt) {
		gNextFloorLog = ai.frame + 30 * SECOND;
		AiLog("apex: floor " + unit.circuitDef.GetName() + " #" + unit.id
			+ " -> idle, nothing to assist (" + why + ")");
	}
	return null;
}


}  // namespace Market
