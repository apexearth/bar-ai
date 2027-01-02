namespace Market {
// THE BASE PLANNER (his design, restated 12-09 and 12-12; todo/central-build-brain.md step 3). The base decides what to
// build: every project it could start, priced once from the base with no builder's walk in it -- every open extractor
// spot, every extractor of ours an owned builder can upgrade, and the best site of every other kind for every builder
// type we own. Free constructors are assigned: each starts the open project, or helps the started one, it adds most
// to after its walk. A T2 constructor starts what only it can start and moves on; any hand helps a frame (the task
// lathes it, so T1 hands finish a moho). Constructors elect only hand work: reclaim, repair, guard.

const int PN_TICK = 2 * SECOND;
const int PN_KEEP = 10 * SECOND;
const int PN_MEX = 0, PN_UP = 1, PN_ASK = 2;
const array<int> PN_STEPS = {1, 2, 3, 4, 5, 7, 8, 14, 16, 17, 18};

final class PnProj {
	Want@ w;
	IUnitTask@ t;
	int src = PN_ASK;
	int seen = 0;
	int seenRound = 0;  // the census that last offered it
	bool gone = false;  // off the list
	bool movedLog = false;
	int born = 0;       // the round that listed it; unpriced until that round's pricing ends
	int nearAt = -100000; // PnOtherDoneS: the two hands that would have it standing soonest, and when
	int nearU = -1;
	float nearS = -1.f, nearS2 = -1.f;
	int started = -1;
	int askUd = -1;
	int askStep = -1;
	array<int> hands;   // unit ids the planner sent to it
	float handPs = 0.f; // share of a hand's own metal lost per second at the site
	float siteDps = 0.f; // damage per second the enemy buildings we know of put on the site
	int handPsAt = -1000000;
	float sv = 0.f;     // the project's worth on the base's scale
	float svA = 0.f;    // the part of it that is army: what its lathe lets the army share buy
	float genK = 1.f;   // a generator's share against the better one it delays (GenRivalShare)
	float rowM = 1.f;   // its row's weight with it bought (PnRowMultFor)
	float eta = 1.0e9f; // the ladder's time to target with this project first (economy kinds)
	int etaAt = 0;      // the frame it was priced
	float etaN = 1.0e9f; // this round's price, published when the round's pricing ends
	float svAN = 0.f;
	float dep = 0.f;    // the worth of the open frames it lets finish sooner (PnDepSv)
	float crew = 0.f;   // the build power the base dedicates to it (PnPlanBP)
	float crewP = 0.f;  // the crew it is priced at: what the base's bank and income could feed were it first
	bool orphan = false; // its task died with its frame standing
	array<int> excl;    // hands whose road to it is closed this frame
	int exclAt = -1;
	int id = 0;          // serial, for the expected-against-real log
	int expAt = -1;      // frame of its start order
	float expDoneS = -1.f;
	int leaveAt = -1;    // the last time a hand left it, and the time to done the planner expected then
	float leaveOffS = -1.f;
	AIFloat3 framePos;
	bool framed = false;   // the frame rose at framePos (a lattice search can put it off w.pos)
	int ringAt = -1;
	float ring = 0.f;      // turret build power in reach, memo for ringAt
	int hotAt = -1;
	int hot = 0;           // 2 in enemy reach, 1 a live hot site, 0 clear; memo for hotAt
}

// EACH ROW AT ITS SHARE OF WHAT THE HANDS SPEND (his 11-05: resources go out by the target's share of spend; build
// priority follows each kind's share, never one kind first while it is short). The hands build four of the budget's
// rows -- economy, build power, defence, anti-air -- so those four are balanced against each other at their targets'
// proportions; army is the labs' row and its shortfall is theirs to close. Between rows the share decides: a project is
// worth its standing inside its row (its price over the row's best; an economy project's place on the ladder) times
// the row's multiplier, target over recent share. Plants and labs are the economy's (a lab is the ladder's answer to
// tech); radar and supers are defence's.
const int PN_GROUPS = 5;
// A gantry or air plant offered as a super is a plant: in defence's row a tower's price set its scale and the army
// share it spends went unread (his 12-16 watch: army row short 220 m/s, no gantry at minute 40)
int PnGroup(int kind, int sc = -1)
{
	if ((kind == WK_SUPER) && ((sc == SC_GANTRY) || (sc == SC_AIRPLANT)))
		return int(Brain::ARMY);
	if ((kind == WK_NANO) && (sc == NS_FORT))
		return int(Brain::DEFENCE);
	if ((kind == WK_NANO) || (kind == WK_ASSIST))
		return int(Brain::BUILDPOWER);
	if ((kind == WK_PROTECT) || (kind == WK_SENSE) || (kind == WK_SUPER))
		return int(Brain::DEFENCE);
	if (kind == WK_AIRDEF)
		return int(Brain::AIRDEF);
	if (kind == WK_PLANT)
		return int(Brain::ARMY);
	return int(Brain::ECONOMY);
}

// THE ARMY'S SHARE NEEDS A LATHE TO BE SPENT: the plants' row is worth what of that share the standing plants and their
// nanos cannot turn into units. With no plant the whole share banked (Carrot 12-13: metal full at 1,300 for 14 minutes
// while the planner ranked the first lab against extractors on their scale); with lines that already absorb it a copy
// is worth less than its row.
float gPnArmyCap = 0.f;
float gPnArmyNeed = 0.f;
float gPnArmyShare = 0.f;
float gPnArmyCapFull = 0.f;   // what the standing plants could field with their lathe fed
float gPnArmyLathe = 0.f;
float gPnArmyUse = 1.f;
array<int> gPnPlantLateAt(2, 0);
float gPnArmySpare = 0.f;
float gPnArmyConShare = 0.f;
int gPnLabTrAt = 0;
float gPnArmyRun = 0.f;
float gPnArmyBestV = 0.f;
float gPnArmyBestG = 0.f;
// Seconds a plant of def d takes to turn out a constructor that reaches the extraction ceiling; -1 when it makes none.
float PnCeilConS(int d)
{
	float best = -1.f;
	const float bp = Catalog::gBuildPower[d];
	if (bp <= 0.f)
		return -1.f;
	const array<int>@ fp = Catalog::gBuildsList[d];
	for (uint i = 0; i < fp.length(); ++i) {
		const int c = fp[i];
		if (!Catalog::gAvailable[c] || !Catalog::gMobile[c] || !Catalog::gBuilder[c] || !ReachesCeiling(c))
			continue;
		const float s = Catalog::gBuildTime[c] / bp;
		if ((best < 0.f) || (s < best))
			best = s;
	}
	return best;
}

// Seconds until an advanced hand can start spending on upgrades: 0 with one out, a standing plant's constructor time,
// else a framed advanced plant's remaining lathe plus its constructor; -1 when none is coming.
float PnUpgradeDueS()
{
	if (CeilingHandsBP() > 0.f)
		return 0.f;
	float due = -1.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const float s = PnCeilConS(int(f.circuitDef.id));
		if ((s >= 0.f) && ((due < 0.f) || (s < due)))
			due = s;
	}
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		if ((q.w.kind != WK_TECH) || (q.t is null) || q.t.IsDead())
			continue;
		const int d = int(q.w.def.id);
		const float cs = PnCeilConS(d);
		if (cs < 0.f)
			continue;
		float left = 1.f - Requests::Progress(q.t);
		if (left < 0.f)
			left = 0.f;
		const float s = Catalog::gBuildTime[d] * left / ((q.crew > 1.f) ? q.crew : 1.f) + cs;
		if ((due < 0.f) || (s < due))
			due = s;
	}
	return due;
}

float PnArmyRowMult()
{
	float cap = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && (f.circuitDef !is null))
			cap += FacMetalRate(f);
	}
	// lathe time a lab gives constructors buys no army (Carrot 12-13: three of four early orders were constructors, and
	// the one lab counted as the whole army share's lathe)
	gPnArmyConShare = Brain::FQConLatheShare();
	gPnArmyLathe = cap;
	gPnArmyCap = cap * (1.f - gPnArmyConShare);
	gPnArmyCapFull = gPnArmyCap;
	// WHAT THE LINES TURNED OUT, NOT WHAT THEIR LATHE COULD: every nano in reach counted whole (and again on the frames
	// beside it) and no energy stall, two plants read 183-238 m/s of army while we spent 99 m/s in all, 250 m/s spilled
	// and a second plant was priced at nothing (Carrot 12-14: 2 plants against v0.5.28's 8)
	const float flow = Brain::ArmyFlow();
	gPnArmyUse = ((flow > 0.f) && (flow < gPnArmyCap)) ? (flow / gPnArmyCap) : 1.f;
	if ((flow > 0.f) && (flow < gPnArmyCap))
		gPnArmyCap = flow;
	// ...AND WHAT THE LINES BEING BUILT WILL TURN OUT: they stand before any plant not yet started, so the need a new
	// plant fills is what is left after them. Uncounted, every round of an advanced lab's six-minute frame priced the
	// next plant at the whole unmet share (Carrot 12-14: 2.3 advanced labs and 3.1 plants of every tier by minute 14
	// against the release's 1.1 and 2.4)
	gPnArmyRun = 0.f;
	gPnRunId.resize(0);
	gPnRunRate.resize(0);
	gPnRunFtr.resize(0);
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		if ((q.t is null) || q.t.IsDead())
			continue;
		const float r = PnLatheRate(q) * (1.f - gPnArmyConShare);
		gPnArmyRun += r;
		if ((r > 0.f) && (q.w.kind != WK_NANO)) {
			gPnRunId.insertLast(q.id);
			gPnRunRate.insertLast(r);
			gPnRunFtr.insertLast(PnBestFighter(int(q.w.def.id)) >= 0);
		}
	}
	gPnArmyCap += gPnArmyRun;
	gPnArmyCapFull += gPnArmyRun;
	// the army the seat is asked to hold, not the share alone: an eco seat's target is cut and the economy-only test's is
	// nothing, and on the share alone the plan bought plants for an army no line then made (Isthmus 12-27: a second
	// advanced lab, a hover platform and a shipyard that built nothing)
	{
		const float full = ArmyTargetFull();
		const float held = (full > 1.f) ? (ArmyTarget() / full) : 1.f;
		gPnArmyShare = Brain::TargetShare(Brain::ARMY) * ((held < 1.f) ? held : 1.f);
		gPnArmyNeed = gPnArmyShare * Eco::MInc();
	}
	// income a filling bank does not spend is lost when it tops out (Carrot 12-13: 1,300 of 1,300 for 13 minutes on
	// one lab that mostly made constructors); the lathe rate of a lab is not what it spends
	const float stor = Eco::MStor();
	// over time, as the energy pull is read: this tick's surplus swung 1.7 <-> 23.9 m/s between rounds, and a plant
	// started on the high reading was left on the low one (Carrot 12-14)
	float spare = MSurplusSmooth();
	if ((spare < 0.f) || (stor <= 0.f))
		spare = 0.f;
	gPnArmySpare = spare * ((Eco::MCur() < stor) ? (Eco::MCur() / stor) : 1.f);
	// ...AND ONLY WHAT SPILLS BEFORE THE ADVANCED HANDS SPEND IT: a bank filling because no hand can start an upgrade
	// is the upgrades' and fusions' money once the advanced constructor is out. Read by how full the bank was, 18.8 m/s
	// of it priced a second advanced lab at 0.5 while the first stood a frame and no upgrade was done (his 12-16 BARb
	// watch: the second lab's metal should have gone to upgrades and fusion)
	{
		const float due = PnUpgradeDueS();
		if (due >= 0.f) {
			float lost = 0.f;
			if (due < 1.f) {
				const int xd = BestExtractDef(null);
				const float draw = ((xd > 0) && (Catalog::gBuildTime[xd] > 1.f))
						? (CeilingHandsBP() * Catalog::gCostM[xd] / Catalog::gBuildTime[xd]) : 0.f;
				lost = spare - draw;
			} else {
				const float room = stor - Eco::MCur();
				lost = spare - ((room > 0.f) ? room : 0.f) / due;
			}
			gPnArmySpare = (lost > 0.f) ? lost : 0.f;
		}
	}
	gPnArmyBestV = 0.f;
	gPnArmyBestG = 0.f;
	return 1.f;
}

// Metal a second a plant of this def turns into its best line's units on its own lathe.
float PnPlantRate(int d)
{
	FacBestPPC(d);
	const int bd = gFacPPCDef[d];
	if ((bd <= 0) || (Catalog::gBuildTime[bd] <= 1.f))
		return 0.f;
	return Catalog::gBuildPower[d] * Catalog::gCostM[bd] / Catalog::gBuildTime[bd];
}

// The army a plant adds, in metal a second at our line's quality: the share our lines cannot spend, filled at its
// rate times its quality over ours, and the share it takes from our weaker lines at the quality it adds. A T2 line
// counts by how fast it spends: per metal its best bot fights no better than a flea (0.92 against 1.21, Carrot 12-13).
float gPnLastFg = 0.f;
float PnArmyGain(int d)
{
	if (Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0) || !PlantHasCombat(d))
		return 0.f;
	const float rate = PnPlantRate(d);
	const float ag = PnArmyGainAt(d, rate);
	const float fg = PnFighterGain(d, rate);
	gPnLastFg = fg;
	return (fg > ag) ? fg : ag;
}

int PnBestFighter(int d)
{
	const array<int>@ bl = Catalog::gBuildsList[d];
	for (uint i = 0; i < bl.length(); ++i) {
		if (Catalog::gAvailable[bl[i]] && Air::IsFighterDef(bl[i]))
			return bl[i];
	}
	return -1;
}

// THE FIGHTERS OUR AIR ANSWER OWES, AS FAR AS NO STANDING OR RISING LINE CAN MAKE THEM: read as army share alone, an air
// plant was worth nothing once the ground lines could spend the share, and a seat with 55k metal of their air overhead,
// no fighters and no air plant priced one at zero for twenty minutes (his 12-17 8v8)
float PnFighterGain(int d, float rate)
{
	const int f = PnBestFighter(d);
	if (f < 0)
		return 0.f;
	float owed = Air::EveryOn() ? Air::EveryFighterGainFor(f, 0.f) : Air::HuntFighterGainFor(f, 0.f);
	// ...beyond what our anti-air kills of them on the way in: a few early bombers are the flak's, not a plant's. A tower
	// gets their planes only while they cross its reach, and a bomber lets go before it is over its target (his
	// 12-18), so one pass is the most it answers -- at a tower's metal per twice its metal of air, ten flak read as
	// answering 6,000 metal of bombers
	Air::EvSnapFoeAir();
	if ((Air::gEvFoeAirM > 1.f) && (Air::gEvFoeSpd > 1.f) && (Air::gEvFoeStrHp > 1.f)) {
		float killHp = 0.f;
		for (uint i = 0; i < gProtDefId[PROT_AA].length(); ++i) {
			const int a = gProtDefId[PROT_AA][i];
			killHp += Air::NaAirDps(a) * Catalog::gAirRange[a] / Air::gEvFoeSpd;
		}
		const float left = 1.f - killHp * (Air::gEvFoeStrM / Air::gEvFoeStrHp) / Air::gEvFoeAirM;
		owed *= (left > 0.f) ? left : 0.f;
	} else if (Air::gEvFoeAirM <= 1.f) {
		owed = 0.f;
	}
	// ...AND THEIR AIR NOT YET SEEN, LIKELIER AS THE GAME GOES ON: one line able to answer it, held at the chance it
	// comes, over the late-game horizon his nukes are assumed on (his 12-18)
	{
		const float T = ai.GetTunable("apex_nuke_assume_from", TUNE_NUKE_ASSUME_FROM) * 60.f;
		const float t = float(ai.frame) / float(SECOND);
		const float pAir = (t <= 0.5f * T) ? 0.f : ((t >= T) ? 1.f : ((t - 0.5f * T) / (0.5f * T)));
		if (pAir * rate > owed)
			owed = pAir * rate;
	}
	if (owed > gPnArmyNeed)
		owed = gPnArmyNeed;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ u = Factory::gFacUnits[fi];
		if ((u !is null) && (u.circuitDef !is null) && (PnBestFighter(int(u.circuitDef.id)) >= 0))
			owed -= PnPlantRate(int(u.circuitDef.id));
	}
	for (uint i = 0; i < gPnRunId.length(); ++i) {
		if ((gPnRunId[i] != gPnSelfId) && gPnRunFtr[i])
			owed -= gPnRunRate[i];
	}
	if (owed <= 0.f)
		return 0.f;
	return (rate < owed) ? rate : owed;
}

// A turret beside a lab lathes that lab's line: the army it lets the lab spend is its worth, as a new lab's is
// (his 12-13 watch: 1,500 metal banked for ten minutes, turrets priced 0.06 by the economy they grow alone).
float PnNanoArmyGain(const Want@ w)
{
	int fd = -1;
	const float rate = PnNanoRate(w, fd);
	return (fd < 0) ? 0.f : PnArmyGainAt(fd, rate);
}

uint PnListLen()
{
	return gPn.length();
}

// A frame the plan holds that no hand has started: where it will stand and what it is.
bool PnUnstartedFrame(uint i, int &out d, AIFloat3 &out pos)
{
	d = -1;
	PnProj@ p = gPn[i];
	if ((p is null) || p.gone || (p.t !is null) || (p.w is null) || (p.w.def is null) || !OnMap(p.w.pos))
		return false;
	d = int(p.w.def.id);
	pos = p.w.pos;
	return true;
}

// The metal a second of army a frame will lathe once it stands: a plant's own line, a turret's share of its lab's.
float PnLatheRate(PnProj@ p)
{
	const int d = int(p.w.def.id);
	if (p.w.kind == WK_NANO) {
		int fd = -1;
		const float r = PnNanoRate(p.w, fd);
		return (fd < 0) ? 0.f : r;
	}
	if (((p.w.kind != WK_PLANT) && (p.w.kind != WK_TECH) && (PnGroup(p.w.kind, p.w.spotId) != int(Brain::ARMY))) || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0) || !PlantHasCombat(d))
		return 0.f;
	return PnPlantRate(d);
}

float PnNanoRate(const Want@ w, int &out fd)
{
	fd = -1;
	const float reach = Catalog::gBuildDist[int(w.def.id)];
	float best = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int d = int(f.circuitDef.id);
		if ((Catalog::gBuildsList[d].length() == 0) || !PlantHasCombat(d))
			continue;
		if (f.GetPos(ai.frame).distance2D(w.pos) > reach + 64.f)
			continue;
		const float rp = PnPlantRate(d);
		const float r = (Catalog::gBuildPower[d] > 0.f) ? (rp * LineCpm(d) / Catalog::gBuildPower[d]) : 0.f;
		if (r > best) {
			best = r;
			fd = d;
		}
	}
	if (fd < 0)
		return 0.f;
	return PnPlantRate(fd) * Catalog::gBuildPower[int(w.def.id)] / Catalog::gBuildPower[fd];
}

// Energy income less what the standing lines draw for good (a frame's draw ends when it stands).
float PnLinesLeaveE()
{
	float e = Eco::EInc() - ConvKeptE() - UpkeepDrainE();
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && (f.circuitDef !is null))
			e -= ProductDrainE(int(f.circuitDef.id)) * PaceK();
	}
	return (e > 0.f) ? e : 0.f;
}

// The energy the constructors may spend: the income less the larger of what the working lines' queued products draw and
// the army's share, as the metal feed keeps the army's share. Charged at every plant's dearest product, standing or not,
// a lab and a vehicle plant read more than the income, the feed sat at its 1 E/s floor, and a beamer ranked first for two
// minutes waited 13,900 s on its own bill while raiders took the extractors it covered; charged at the queued product
// alone, the constructors took the army's energy and army at minute 10 fell 1,390 -> 970 metal (12 games, Comet 12-15)
float PnBuildFeedE()
{
	const float inc = Eco::EInc() - ConvKeptE() - UpkeepDrainE();
	float lines = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f !is null) && (f.circuitDef !is null))
			lines += LineDrawNowE(f) * PaceK();
	}
	const float army = inc * Brain::TargetShare(Brain::ARMY);
	const float keep = (lines > army) ? lines : army;
	float e = inc - keep;
	// A stall does not hand the constructors nothing: the game splits the income over every draw in proportion to it.
	// Read as zero, the feed sat at its 1 E/s floor while a lab and a vehicle plant drew past the income, an LLT
	// guarding bare extractors waited 2,000-3,900 s on its bill, and nothing was built to stop raiders for ten minutes
	// (Red Comet 12-16: no tower by minute 15, 19 extractors and 10 constructors lost)
	if ((gPnOwedT > 1.f) && (gPnHandsBP > 0.f) && (inc > 0.f)) {
		const float cons = gPnHandsBP * gPnOwedE / gPnOwedT;
		const float split = inc * cons / (cons + keep);
		if (split > e)
			e = split;
	}
	return (e > 0.f) ? e : 0.f;
}

// A PLANT COSTS ITS FEED: once it stands, its line draws its average product's energy for as long as it works, and the
// generators that draw needs beyond today's free income are part of what the plant costs. Priced at its frame alone, a
// lab went up at 0.5 min on the starting bank, drew ~55 E/s against 30 of income, and the planner walked the
// commander off both home extractors for solars (Red Comet 12-15: second extractor at minute 3)
int gPnGenDef = 0, gPnGenAt = -1;
float PnGenMPerE()
{
	if ((gPnGenDef == 0) || (ai.frame >= gPnGenAt)) {
		gPnGenAt = ai.frame + 30 * SECOND;
		gPnGenDef = -1;
		float best = 0.f;
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gFloater[d] || Catalog::gSub[d]
				|| Catalog::gNeedGeo[d] || (Catalog::gMakeE[d] <= 1.f) || !CanBuildEver(d))
				continue;
			const float r = Catalog::gCostM[d] / Catalog::gMakeE[d];
			if ((gPnGenDef < 0) || (r < best)) {
				gPnGenDef = d;
				best = r;
			}
		}
	}
	return (gPnGenDef > 0) ? (Catalog::gCostM[gPnGenDef] / Catalog::gMakeE[gPnGenDef]) : 0.f;
}

float PlantMeanDrainE(int fd)
{
	const array<int>@ pr = Catalog::BuildsOf(fd);
	float s = 0.f;
	int n = 0;
	for (uint q = 0; q < pr.length(); ++q) {
		const int pd = pr[q];
		if (!Catalog::gMobile[pd] || (Catalog::gBuildTime[pd] <= 1.f) || !Catalog::gAvailable[pd])
			continue;
		s += Catalog::gCostE[pd] / Catalog::gBuildTime[pd];
		++n;
	}
	return (n > 0) ? (Catalog::gBuildPower[fd] * s / float(n)) : 0.f;
}

float PlantFeedM(int fd)
{
	float free = Eco::EInc() + EMakeInFlight() - LineDrainE() - EPullSmooth();
	if (free < 0.f)
		free = 0.f;
	const float unfed = PlantMeanDrainE(fd) - free;
	return (unfed > 0.f) ? (unfed * PnGenMPerE()) : 0.f;
}

float LineDrawNowE(CCircuitUnit@ f)
{
	if (!LineWorking(f))
		return 0.f;
	const int fd = int(f.circuitDef.id);
	const array<int>@ pr = Catalog::BuildsOf(fd);
	float lo = -1.f;
	for (uint q = 0; q < pr.length(); ++q) {
		const int pd = pr[q];
		if (!Catalog::gMobile[pd] || (Catalog::gBuildTime[pd] <= 1.f) || (f.CountQueued(Catalog::Def(pd)) <= 0))
			continue;
		const float d = Catalog::gBuildPower[fd] * Catalog::gCostE[pd] / Catalog::gBuildTime[pd];
		if ((lo < 0.f) || (d < lo))
			lo = d;
	}
	return (lo >= 0.f) ? lo : ProductDrainE(fd);
}

float PnLineQ(int d)
{
	const float own = OwnLineCpm();
	float q = (own > 0.f) ? (LineCpm(d) / own) : 1.f;
	// ...TIMES WHAT ITS TIER TRADES AGAINST OURS, as measured this game
	const int u = ((d > 0) && (d < int(gLineCpmU.length()))) ? gLineCpmU[d] : -1;
	const int ou = ((gOwnLineDef > 0) && (gOwnLineDef < int(gLineCpmU.length()))) ? gLineCpmU[gOwnLineDef] : -1;
	if ((u > 0) && (ou > 0))
		q *= TierTrade(DefTier(u)) / TierTrade(DefTier(ou));
	return q;
}

// Lines being stood: each will move up to its rate of the army share onto its own line once it stands.
array<int> gPnRunId;
array<float> gPnRunRate;
array<bool> gPnRunFtr;
int gPnSelfId = -1;

float PnArmyGainAt(int d, float rateFull)
{
	// A NEW LINE IS FED AS THE STANDING ONES ARE: they turn out a share of their lathe for want of metal and energy, and
	// so will it, beyond the metal now spilling. Credited its whole lathe, an advanced lab scored 0.38 of army worth on
	// a seat whose lines ran short of metal, stood at minute 9-11 on three seats of four and then made 5-29 units in
	// 14-16 minutes: plants 15.7k of the team's metal by minute 12 to v0.5.29's 5.6k, army 28.9k to 34.3k (12-27)
	float rate = rateFull * gPnArmyUse + gPnArmySpare;
	if (rate > rateFull)
		rate = rateFull;
	const float q = PnLineQ(d);
	// short of what the standing plants could field fed, not of what they field now: plants starved of metal read as
	// too few plants, and a seat with three on 37 metal/s (need 12.9, fielding 5.5) started a fourth (8v8, 12-28)
	float unmet = gPnArmyNeed - gPnArmyCapFull;
	if (unmet < 0.f)
		unmet = 0.f;
	// army's share of the metal going spare, not all of it: the economy rows spend the same surplus. Counted whole, a
	// hover plant was started at minute 2 on the opening bank beside a bot lab (Supreme Isthmus 8v8 12-28: plants took
	// 19-37% of our seats' metal by minute 10, BARb's 4-10%)
	unmet += gPnArmySpare * gPnArmyShare;
	if (unmet < 0.f)
		unmet = 0.f;
	// ...AND ONLY AS FAST AS THE ENERGY LEFT CAN FEED IT: metal banked for want of energy is no army a new lab can
	// make (his 12-13: metal is worth nothing without the energy to spend it; a vehicle plant at 0.9 min and a second
	// lab at 1.8 on 45 E/s, the frames stalled for most of the first four minutes)
	FacBestPPC(d);
	const int bd = gFacPPCDef[d];
	if ((bd > 0) && (Catalog::gCostM[bd] > 0.f) && (Catalog::gCostE[bd] > 0.f)) {
		// the lines that stand draw for good; a frame's draw ends when it stands (the first lab's own frame took the
		// energy that priced it, 2.00 to 0.35, and the commander left it at 12% four times, Carrot 12-13)
		float eFree = PnLinesLeaveE();
		const float bankE = Eco::ECur() - gPnOwedE;
		if (bankE > 0.f)
			eFree += bankE / 30.f;
		const float mByE = eFree * Catalog::gCostM[bd] / Catalog::gCostE[bd];
		if (unmet > mByE)
			unmet = mByE;
	}
	const float fill = (rate < unmet) ? rate : unmet;
	float shift = ((rate < gPnArmyNeed) ? rate : gPnArmyNeed) - fill;
	if (shift < 0.f)
		shift = 0.f;
	const float lift = (q > 1.f) ? (q - 1.f) : 0.f;
	return fill * q + shift * lift;
}

const float PN_MULT_MIN = 0.35f, PN_MULT_MAX = 2.f;   // the budget's own bounds (budget.as)
float gPnDefK = 1.f;
array<float> gPnShare(PN_GROUPS, 0.f);
array<float> gPnTarget(PN_GROUPS, 0.f);
// TOWERS, SENSORS AND ANTI-AIR ARE WORTH THE LOSS THEY PREVENT, which their own value already prices: pushed again for
// standing under a share of spend, a radar outscored the extractor beside it and 20 four-minute games against BARb
// raised 48 light towers and 13 radars while our extractors stood at 3.8 to its 6.3 (his 12-16 BARb watch)
bool PnLossPriced(int g)
{
	return g == int(Brain::AIRDEF);
}
void PnRowMults()
{
	float sh = 0.f, tg = 0.f;
	for (int g = 0; g < PN_GROUPS; ++g) {
		gPnShare[g] = 0.f;
		gPnTarget[g] = 0.f;
		if ((g == int(Brain::ARMY)) || PnLossPriced(g))
			continue;
		gPnShare[g] = Brain::ShareOf(Brain::Cat(g));
		gPnTarget[g] = Brain::TargetShare(Brain::Cat(g));
		// THE DEFENCE SHARE IS OWED AT THE ATTACK RATE MEASURED, as the holding the election buys toward is sized
		// (DefenceTarget): the table's share assumes the prior's rate. Read at the prior, four seats stood 65 guns by
		// minute 10 with nothing attacking (v0.5.29 30); with the weight on time saved alone they stood 19 by minute 4
		// under attack to its 62, and lost 54k of buildings in minutes 12-24 to its 17k (4v4 Comet, 12-27)
		if (g == int(Brain::DEFENCE)) {
			gPnDefK = DefMeasuredOn() ? DefMeasuredPressure(DefMeasuredMean()) : 1.f;
			gPnTarget[g] *= gPnDefK;
		}
		sh += gPnShare[g];
		tg += gPnTarget[g];
	}
	for (int g = 0; g < PN_GROUPS; ++g) {
		gPnMult[g] = 1.f;
		if (g == int(Brain::ARMY)) {
			gPnMult[g] = PnArmyRowMult();
			continue;
		}
		if ((tg <= 0.f) || PnLossPriced(g))
			continue;
		const float t = gPnTarget[g] / tg;
		if (t <= 0.f) {
			gPnMult[g] = PN_MULT_MIN;
			continue;
		}
		const float h = (sh > 0.f) ? (gPnShare[g] / sh) : 0.f;
		float m = t / ((h > 0.001f) ? h : 0.001f);
		if (m > PN_MULT_MAX)
			m = PN_MULT_MAX;
		if (m < PN_MULT_MIN)
			m = PN_MULT_MIN;
		gPnMult[g] = m;
	}
	gPnRowTg = tg;
	gPnRowSpent = 0.f;
	for (int g = 0; g < PN_GROUPS; ++g) {
		if (g != int(Brain::ARMY))
			gPnRowSpent += Brain::gSpent[g];
	}
	float fillS = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	if (fillS <= 1.f)
		fillS = 180.f;
	gPnRowPriorRaw = Eco::MInc() * fillS - gPnRowSpent - gPnRowOwedAll;
	gPnRowPrior = (gPnRowPriorRaw > 0.f) ? gPnRowPriorRaw : 0.f;
}

// A ROW'S WEIGHT IS ITS SHARE WITH ITS NEXT STEP BOUGHT. Read before it, a row nobody has spent on stands at the cap
// whatever the project costs: at minute 0.5 the radar row weighed 2.00 against the extractors' 0.4 and the commander
// left a half-built extractor for a radar while energy sat at 26 (his watch game, 12-13). The step is the row's
// cheapest open project, one weight for the whole row: read with each project's own bill, a fusion weighed 0.78 to a
// wind's 0.92 for the same energy, as twenty-five winds are charged one at a time (Carrot 12-14, fusion soonest).
float gPnRowTg = 0.f;
float gPnRowSpent = 0.f;
array<float> gPnRowC(PN_GROUPS, 0.f);
// WHAT A ROW HAS STARTED IS SPENT FOR ITS SHARE: a building's cost reaches the row only when it stands, so while three
// turrets went up the fourth read the lag of the first, every hand took one, and from minute 3 no hand took an
// extractor (Carrot 12-14: 7 placed by minute 5 against the release's 11, the 6th onward in only some games)
array<float> gPnRowOwed(PN_GROUPS, 0.f);
float gPnRowOwedAll = 0.f;
// THE SHARES ARE OF THE SPENDING TO COME, not of the few dozen metal spent so far: until one window of income has been
// spent, the rest of it stands in each row at its target. Read on what was spent, a row nobody had touched stood at the
// cap at minute 0.5 and the commander left a half-built solar for a radar, then that radar at 80% (his watch, 12-14).
float gPnRowPrior = 0.f;
float gPnRowPriorRaw = 0.f;
void PnRowSteps()
{
	gPnRowOwedAll = 0.f;
	for (int g = 0; g < PN_GROUPS; ++g) {
		gPnRowC[g] = -1.f;
		gPnRowOwed[g] = 0.f;
	}
	for (uint i = 0; i < gPn.length(); ++i) {
		const int g = PnGroup(gPn[i].w.kind, gPn[i].w.spotId);
		const float c = Catalog::gCostM[int(gPn[i].w.def.id)];
		if ((g != int(Brain::ARMY)) && (gPn[i].t !is null) && !gPn[i].t.IsDead()) {
			gPnRowOwed[g] += c;
			gPnRowOwedAll += c;
		}
		if ((gPnRowC[g] < 0.f) || (c < gPnRowC[g]))
			gPnRowC[g] = c;
	}
	for (int g = 0; g < PN_GROUPS; ++g) {
		if (gPnRowC[g] < 0.f)
			gPnRowC[g] = 0.f;
	}
}
// A row's share lag: its target over its spend share with this step bought.
float PnRowLag(int g, float costM)
{
	const float t = gPnTarget[g] / gPnRowTg;
	if (t <= 0.f)
		return 0.f;
	const float c = (costM > 0.f) ? costM : 0.f;
	const float tot = gPnRowSpent + gPnRowOwedAll + c + gPnRowPrior;
	const float h = (tot > 0.f) ? ((Brain::gSpent[g] + gPnRowOwed[g] + c + t * gPnRowPrior) / tot) : 0.f;
	return t / ((h > 0.001f) ? h : 0.001f);
}

// THE OTHER ROWS ARE SHARES OF THE ECONOMY WE BUILD (his doctrine): a row's weight is its lag over the economy's own.
// Read on its own lag, the economy is nearly all of an opening's spend and every extractor weighed 0.5 against a
// turret's 2 and a nano's 1.5; from minute 3 no hand took one (Carrot 12-14: 7 placed by minute 5 against the
// release's 11-13). Not held under 2: past the opening prior that bound kept ground defence at 5-14% of spend
// against its 19-21% target, half v0.5.28's, while their towers stood on our half (4v4 Comet 12-19).
float PnRowMultFor(int g, float costM)
{
	if ((g == int(Brain::ARMY)) || (gPnRowTg <= 0.f))
		return gPnMult[g];
	const int ge = int(Brain::ECONOMY);
	if ((g == ge) || PnLossPriced(g))
		return 1.f;
	const float r = PnRowLag(g, costM);
	if (r <= 0.f)
		return PN_MULT_MIN;
	const float re = PnRowLag(ge, gPnRowC[ge]);
	const float m = (re > 0.f) ? (r / re) : r;
	return (m < PN_MULT_MIN) ? PN_MULT_MIN : m;
}

// A FRAME IS NOT OVER ITS SHARE FOR STANDING: counted in what its row has started, a tower's own 1,300 metal dropped
// its row from 3.64 to 0.63 the round it was framed, its hand left it at 2% for a solar, the frame decayed, the row
// read 5.75 and it was started again -- 4 to 6 heavy towers, 2 to 4 advanced labs and 6 to 9 nano turrets a game
// ended that way (three 4v4 Comet games against BARb hard, 12-27). Its own weight is its row's without it.
float PnRowMultOwn(PnProj@ p, int g)
{
	if ((g == int(Brain::ARMY)) || (p.t is null) || p.t.IsDead())
		return PnRowMultFor(g, gPnRowC[g]);
	const float own = Catalog::gCostM[int(p.w.def.id)];
	const float prior = gPnRowPrior;
	gPnRowOwed[g] -= own;
	gPnRowOwedAll -= own;
	gPnRowPrior = (gPnRowPriorRaw + own > 0.f) ? (gPnRowPriorRaw + own) : 0.f;
	const float m = PnRowMultFor(g, gPnRowC[g]);
	gPnRowOwed[g] += own;
	gPnRowOwedAll += own;
	gPnRowPrior = prior;
	return m;
}

array<float> gPnBest(PN_GROUPS, 0.f);
float gPnBestAll = 0.f;   // the best value of any kind: the one scale every row is read on
array<float> gPnMult(PN_GROUPS, 1.f);
float gPnEtaMin = 0.f;  // the soonest any economy project brings the target

// ONE ECONOMIC QUESTION, ONE ANSWER (eta.as): which economy project is worth most is the ladder's answer, the soonest
// to the target over this project's.
array<int> gPnEtaD;
array<int> gPnEtaG;
array<float> gPnEtaE;
// AN UNLOCK ALREADY COMING IS NOT BOUGHT TWICE: a second advanced lab framed while one stands half built was credited
// the whole advanced economy against a world without it, both read top and split the energy, and the tier came at half
// the speed (his 12-14 watch). Its economy is the plan's as it stands; it keeps only what its own lathe buys (svA).
// ...NOR AN UNLOCK THAT STANDS: once the first advanced lab stood, a second was priced as the whole advanced economy
// again, a hand that could not build an upgrade started it, and its 2,600 metal came before the upgrades and fusion
// (his 12-16 BARb watch: income 31 against 63 at minute 20). Bought when nothing of the economy its constructors reach
// is new to us.
array<int> gPnUnlockOwnedAt;
array<bool> gPnUnlockOwned;
bool PnUnlockOwned(int lab)
{
	if (int(gPnUnlockOwnedAt.length()) <= Catalog::gDefCount) {
		gPnUnlockOwnedAt.resize(Catalog::gDefCount + 1);
		gPnUnlockOwned.resize(Catalog::gDefCount + 1);
		for (int k = 0; k <= Catalog::gDefCount; ++k)
			gPnUnlockOwnedAt[k] = -1;
	}
	if (gPnUnlockOwnedAt[lab] == gOwnSetStamp)
		return gPnUnlockOwned[lab];
	gPnUnlockOwnedAt[lab] = gOwnSetStamp;
	const array<bool>@ reach = TechReach(lab);
	bool owned = (reach !is null);
	for (int d = 1; owned && (reach !is null) && (d < int(reach.length())); ++d) {
		if (reach[d] && !Catalog::gMobile[d] && ((Catalog::gExtractsM[d] > 0.f) || (Catalog::gMakeE[d] > 0.f))
				&& !CanBuildEver(d))
			owned = false;
	}
	gPnUnlockOwned[lab] = owned;
	return owned;
}

bool PnTechRunning(PnProj@ self)
{
	if ((self !is null) && (self.w.def !is null) && PnUnlockOwned(int(self.w.def.id)))
		return true;
	// ...nor one an ally's lab brings: seven seats handed an advanced constructor each still framed a lab of their own
	// at minutes 4-8 on 18-30 metal a second, and stood at that income to minute 12 (Isthmus 8v8, 12-30)
	if (TeamTechActive() && !TeamTechIsSeat() && (gTtLabState > 0))
		return true;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		if ((q is self) || (q.t is null) || q.t.IsDead())
			continue;
		// an advanced air plant comes in as a plant and brings the same unlock
		if ((q.w.kind == WK_TECH) || ((q.w.kind == WK_PLANT) && (q.w.def !is null) && LabOpensPool(int(q.w.def.id))))
			return true;
	}
	return false;
}

// A second unlock while one is framed: its bill paid first for no gain, then the plan as it stands (read as the plan
// alone, it scored 0.64 of the row and a second advanced lab was framed in 8 of 8 games, 12-14).
float PnEtaUnlockBought(PnProj@ p)
{
	return p.w.walkSec + EtaWith(int(p.w.def.id), 0.f, 0.f, false, p.crewP);
}

// ITS ECONOMY IS THE DELAY ITS BILL PUTS ON THE PLAN: read as the best ETA over its own, a twin that buys nothing kept
// 0.4-0.5 of the best project's worth, and two advanced labs were framed six frames apart at minute 8 on 80 metal a second
// (his 12-14 watch). Against the plan with no move at all its economy is below zero; its lathe (svA) is what it keeps.
float PnUnlockSv(PnProj@ p, float bought)
{
	const float base = EtaBaseThisFrame();
	float eco = 0.f;
	if ((bought > 0.f) && (base > 0.f) && (base < ETA_BIG) && (gPnEtaMin < ETA_BIG))
		eco = p.rowM * gPnEtaMin * (1.f / bought - 1.f / base);
	const float sv = p.svA + eco;
	return (sv > 0.f) ? sv : 0.f;
}

float PnEta(PnProj@ p)
{
	if (p.w.kind == WK_PLANT) {
		float left = 1.f;
		if ((p.t !is null) && !p.t.IsDead())
			left = 1.f - Requests::Progress(p.t);
		gEtaHeadLeft = (left > 0.f) ? left : 0.f;
		const float e = EtaPlantCons(p.w, p.crewP);
		gEtaHeadLeft = 1.f;
		return e;
	}
	if ((p.w.kind == WK_TECH) && ((p.t is null) || p.t.IsDead()) && PnTechRunning(p))
		return PnEtaUnlockBought(p);
	if ((p.t !is null) && !p.t.IsDead()) {
		float left = 1.f - Requests::Progress(p.t);
		if (left < 0.f)
			left = 0.f;
		gEtaHeadLeft = left;
		const float e = EtaOfWant(p.w, p.crewP);
		gEtaHeadLeft = 1.f;
		return e;
	}
	if (p.w.kind == WK_MEX) {
		const int d = int(p.w.def.id);
		// keyed on what the plan reads (the spot's yield), not the offer's price, which differs at every spot: one
		// plan per spot made the pass 500 ms on Carrot Mountains (his watch game, 12-13)
		const int gk = int(PlanPowerOf(p.w, d) * 20.f);
		for (uint i = 0; i < gPnEtaD.length(); ++i) {
			if ((gPnEtaD[i] == d) && (gPnEtaG[i] == gk))
				return gPnEtaE[i];
		}
		const float e = EtaOfWant(p.w, p.crewP);
		gPnEtaD.insertLast(d);
		gPnEtaG.insertLast(gk);
		gPnEtaE.insertLast(e);
		return e;
	}
	return EtaOfWant(p.w, p.crewP);
}

// A ROUND'S PRICES ARE STAGED and published together, so a hand that asks mid-round reads one consistent plan.
array<float> gPnBestN(PN_GROUPS, 0.f);
float gPnBestAllN = 0.f;
float gPnEtaMinN = 0.f;
// THE PLAN WITH NO START, its first rung walked like any start's: a start is worth what it brings the target forward of
// that, never more than the best start. Against the best start alone, a lone advanced lab whose plan arrived at 774 s
// against 297 with nothing started scored full at minute 8 on 27 m/s (his 12-16 BARb watch: T2 too early, ground and
// extractors lost while its frame stood six minutes)
float gPnEtaBase = ETA_BIG;
float gPnEtaBaseN = ETA_BIG;
float PnEtaRef(float wait)
{
	const float b = gPnEtaBase + wait;
	return ((gPnEtaBase < ETA_BIG) && (b < gPnEtaMin)) ? b : gPnEtaMin;
}
// A ROW'S WEIGHT IS ON THE TIME ITS PROJECT SAVES against the plan with no start (base), not on its whole time to
// target: on the whole, a light tower or nano turret that brought the target no nearer scored its row's 1.2-4.7 against
// the best extractor's 1.0 from minute 1, and with nothing attacking four seats stood 17 towers and 7 nano turrets by
// minute 5 to v0.5.29's 4 and 2, on 34 extractors to its 44 (eco pair against NullAI, 12-27). The economy's own
// weight is 1, where this is ref over the time as before.
float PnRowTime(float rowM, float ref, float base, float time)
{
	if ((rowM == 1.f) || !(base < ETA_BIG) || (base <= 0.f))
		return rowM * ref / time;
	// ...and on the time it costs: read at weight 1, a tower that put the target 54 s later still scored 0.83 and was
	// built while energy was short, 59 guns by minute 10 to v0.5.29's 30 with nothing attacking (NullAI, 12-27)
	const float s = 1.f + rowM * (base / time - 1.f);
	return (s > 0.f) ? ((ref / base) * s) : 0.f;
}
const uint PN_KINDS = uint(CAT_N);
// A shield stops shells, so it is read on the guns' scale, not on the sensors' it is filed with: a radar at 3,516 per metal set it
// at 0.07 while long-range guns shelled the base (his Cortex game, 12-17).
int PnCat(const Want@ w)
{
	return ((w.kind == WK_SENSE) && (w.spotId == PROT_SHIELD)) ? CAT_DEFENCE : CategoryOf(w.kind);
}
array<float> gPnBestK(PN_KINDS, 0.f);
array<float> gPnBestKN(PN_KINDS, 0.f);
// the advanced lab a plan may take later: the unstarted one that stands soonest, its head the lab and its first
// constructor at the lab's lathe (eta.as gEtaDeferLab)
int gDcStamp = -1, gDcLab = 0, gDcPlant = 0, gDcCon = -1;
bool gDcOwned = false;
// the cheapest plant, constructor and pool-opening lab our mobile hands lead to, in metal
void PnDeferChain()
{
	if (gDcStamp != gOwnStamp) {
		gDcStamp = gOwnStamp;
		gDcLab = 0;
		gDcPlant = 0;
		gDcCon = -1;
		gDcOwned = false;
		float bestM = -1.f;
		const array<int>@ own = OwnedDefs();
		for (uint oi = 0; oi < own.length(); ++oi) {
			const uint b = uint(own[oi]);
			if ((gOwnCount[b] <= 0) || !Catalog::gMobile[int(b)] || !Catalog::gBuilder[int(b)])
				continue;
			const array<int>@ pl = Catalog::gBuildsList[int(b)];
			for (uint pi = 0; pi < pl.length(); ++pi) {
				const int p1 = pl[pi];
				if (!Catalog::gAvailable[p1] || Catalog::gMobile[p1] || (Catalog::gBuildsList[p1].length() == 0)
					|| (Catalog::gFloater[p1] && !MapHasWater()))
					continue;
				const bool have = gOwnCount[uint(p1)] > 0;
				const array<int>@ cl = Catalog::gBuildsList[p1];
				for (uint ci = 0; ci < cl.length(); ++ci) {
					const int c = cl[ci];
					if (!Catalog::gAvailable[c] || !Catalog::gMobile[c] || !Catalog::gBuilder[c] || (Catalog::gBuildPower[c] <= 0.f))
						continue;
					const array<int>@ ll = Catalog::gBuildsList[c];
					for (uint li = 0; li < ll.length(); ++li) {
						const int l2 = ll[li];
						if (!Catalog::gAvailable[l2] || Catalog::gMobile[l2] || (Catalog::gBuildsList[l2].length() == 0)
							|| (Catalog::gFloater[l2] && !MapHasWater()) || !LabOpensPool(l2))
							continue;
						const float m = (have ? 0.f : Catalog::gCostM[p1]) + Catalog::gCostM[c] + Catalog::gCostM[l2];
						if ((bestM < 0.f) || (m < bestM)) {
							bestM = m;
							gDcLab = l2;
							gDcPlant = p1;
							gDcCon = c;
							gDcOwned = have;
						}
					}
				}
			}
		}
	}
	if (gDcLab <= 0)
		return;
	const int d = gDcLab;
	float h = EtaHeadSec(d, 0.f);
	int conD = -1;
	const array<int>@ fp = Catalog::gBuildsList[d];
	for (uint q = 0; q < fp.length(); ++q) {
		if (Catalog::gMobile[fp[q]] && Catalog::gBuilder[fp[q]]
			&& ((conD < 0) || (Catalog::gCostM[fp[q]] < Catalog::gCostM[conD])))
			conD = fp[q];
	}
	if (conD > 0)
		h += Catalog::BuildSecondsAt(conD, (Catalog::gBuildPower[d] > 1.f) ? Catalog::gBuildPower[d] : 1.f);
	if (!(h > 0.f))
		return;
	gEtaDeferLab = d;
	gEtaDeferHead = h;
	gEtaDeferConBP = (conD > 0) ? Catalog::gBuildPower[conD] : 0.f;
	gEtaDeferConD = conD;
	const float bp = (gSnBp > 1.f) ? gSnBp : 1.f;
	gEtaDeferBP1 = RungBP(d, bp);
	gEtaDeferSurv = TechSurvival(d, bp);
	if (gEtaDeferSurv < 0.05f)
		gEtaDeferSurv = 0.05f;
	gEtaDeferPreD = gDcPlant;
	gEtaDeferPreConD = gDcCon;
	gEtaDeferPreOwned = gDcOwned;
}

void PnDeferLab()
{
	gEtaDeferLab = 0;
	gEtaDeferPreD = 0;
	gEtaDeferPreConD = -1;
	gEtaDeferPreOwned = false;
	gEtaDeferHead = 0.f;
	gEtaDeferConBP = 0.f;
	gEtaDeferConD = -1;
	float best = ETA_BIG;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ p = gPn[i];
		if ((p.w.kind != WK_TECH) || ((p.t !is null) && !p.t.IsDead()) || !LabOpensPool(int(p.w.def.id)))
			continue;
		const int d = int(p.w.def.id);
		float h = EtaHeadSec(d, p.crewP);
		int conD = -1;
		const array<int>@ fp = Catalog::gBuildsList[d];
		for (uint q = 0; q < fp.length(); ++q) {
			if (Catalog::gMobile[fp[q]] && Catalog::gBuilder[fp[q]]
				&& ((conD < 0) || (Catalog::gCostM[fp[q]] < Catalog::gCostM[conD])))
				conD = fp[q];
		}
		if (conD > 0)
			h += Catalog::BuildSecondsAt(conD, (Catalog::gBuildPower[d] > 1.f) ? Catalog::gBuildPower[d] : 1.f);
		if ((h > 0.f) && (h < best)) {
			best = h;
			gEtaDeferLab = d;
			gEtaDeferHead = h;
			gEtaDeferConBP = (conD > 0) ? Catalog::gBuildPower[conD] : 0.f;
			gEtaDeferConD = conD;
			const float bp = (gSnBp > 1.f) ? gSnBp : 1.f;
			gEtaDeferBP1 = ((p.crewP > 1.f) && (p.crewP < bp)) ? p.crewP : RungBP(d, bp);
			gEtaDeferSurv = TechSurvival(d, bp);
			if (gEtaDeferSurv < 0.05f)
				gEtaDeferSurv = 0.05f;
		}
	}
	if (gEtaDeferLab == 0)
		PnDeferChain();
}

void PnScaleBegin()
{
	const float am = gPnMult[int(Brain::ARMY)];
	PnRowMults();
	PnRowSteps();
	gPnMult[int(Brain::ARMY)] = am;
	for (int g = 0; g < PN_GROUPS; ++g)
		gPnBestN[g] = 0.f;
	for (uint k = 0; k < PN_KINDS; ++k)
		gPnBestKN[k] = 0.f;
	gPnBestAllN = 0.f;
	gPnBestGunN = 0.f;
	gPnEtaD.resize(0);
	gPnEtaG.resize(0);
	gPnEtaE.resize(0);
	gPnEtaMinN = ETA_BIG;
	PnCrews();
	EtaSnapTake();
	gEtaSnapOn = true;
	PnDeferLab();
	gPnEtaBaseN = EtaWith(0, 0.f, 0.f, false);
	gEtaSnapOn = false;
	if (ai.frame >= gPnBaseChkAt) {
		gPnBaseChkAt = ai.frame + 30 * SECOND;
		gLadderTrace = true;
		gLadderTraceS = "";
		const float live = EtaWith(0, 0.f, 0.f, false);
		gLadderTrace = false;
		AiLog("apex: pn-basechk t=" + ai.teamId + " snap=" + int(gPnEtaBaseN) + " live=" + int(live) + " P=" + formatFloat(gSnP, "", 0, 1)
			+ "/" + formatFloat(EcoPowerM(), "", 0, 1) + " mInc=" + formatFloat(gSnMInc, "", 0, 1) + " eL=" + int(gSnEL) + " eA=" + int(gSnEA)
			+ "/" + int(EtaEnergyNet()) + " bank=" + int(gSnBank) + " bp=" + int(gSnBp) + " mob=" + formatFloat(gSnMob, "", 0, 2)
			+ " owedM=" + int(gPnOwedM) + " owedE=" + int(gPnOwedE) + " incSrc=" + PnIncSrc() + " |" + gLadderTraceS);
		gLadderTraceS = "";
	}
}
int gPnBaseChkAt = 0;
string PnIncSrc()
{
	float mex = 0.f;
	const array<int>@ rows = MexRows();
	for (uint q = 0; q < rows.length(); ++q)
		mex += gLIncome[uint(rows[q])] * IncomeMult() * gLExtract[uint(rows[q])];
	const float conv = ConvUseE() * ConvRate();
	const float com = (gPnComDef > 0) ? Catalog::gMakeM[gPnComDef] : 0.f;
	return "inc" + formatFloat(Eco::MInc(), "", 0, 1) + "/mex" + formatFloat(mex, "", 0, 1) + "/conv" + formatFloat(conv, "", 0, 1)
		+ "/com" + formatFloat(com, "", 0, 1) + "/rest" + formatFloat(Eco::MInc() - mex - conv - com, "", 0, 1) + "/rows" + rows.length();
}

// A STARTED PROJECT IS PRICED WITHOUT ITS OWN BILL among what is owed: owed, a nano turret's own 3,200 E read as energy its
// factory could not run on, its army worth fell from 0.80 to 0.035 the round after it started, and its hand left it (38
// nano frames dropped in 8 games, 12-13). The projects not started still wait behind it.
void PnPriceOne(PnProj@ p)
{
	float ownM = 0.f, ownE = 0.f, ownPullE = 0.f;
	if ((p.t !is null) && !p.t.IsDead()) {
		const int d = int(p.w.def.id);
		const float left = 1.f - Requests::Progress(p.t);
		if (left > 0.f) {
			ownM = Catalog::gCostM[d] * left;
			ownE = Catalog::gCostE[d] * left;
			// ...and its own draw, which the pull the feed is net of holds while it is lathed (an advanced lab draws
			// 48 E/s from one hand): every hand left such labs at 2-5% for a solar, 36k metal of advanced lab frames
			// dropped in 8 games against the release's 15k of every kind (Comet Catcher 12-14)
			if (Catalog::gBuildTime[d] > 0.f)
				ownPullE = Catalog::gCostE[d] * (PnCrewBP(p, null, true) + PnRingBP(p)) / Catalog::gBuildTime[d];
		}
	}
	gPnOwedM -= ownM;
	gPnOwedE -= ownE;
	const float look = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float dEA = ownE / ((look > 1.f) ? look : 30.f) + ownPullE;
	gSnEA += dEA;
	PnPriceIn(p);
	gSnEA -= dEA;
	gPnOwedM += ownM;
	gPnOwedE += ownE;
}

const uint PN_WALK_K = 32;
array<int> gPnWalkP(PN_WALK_K, 0);
array<int> gPnWalkR(PN_WALK_K, 0);
int gPnWalkAll = 0;
string PnWalkLog()
{
	string s = " runs=" + (gEtaRunN - gPnWalkAll) + " cover=" + gCovGHit + "/" + gCovGMiss + " walk";
	gPnWalkAll = gEtaRunN;
	gCovGHit = 0;
	gCovGMiss = 0;
	for (uint k = 0; k < PN_WALK_K; ++k) {
		if (gPnWalkP[k] > 0)
			s += " " + KindName(int(k)) + ":" + gPnWalkR[k] + "/" + gPnWalkP[k];
		gPnWalkP[k] = 0;
		gPnWalkR[k] = 0;
	}
	return s;
}

void PnPriceIn(PnProj@ p)
{
	const int g = PnGroup(p.w.kind, p.w.spotId);
	if ((g != int(Brain::ARMY)) && (p.w.value > gPnBestAllN))
		gPnBestAllN = p.w.value;
	if ((g == int(Brain::DEFENCE)) && (p.w.keptM > 0.f) && (p.w.value > gPnBestGunN))
		gPnBestGunN = p.w.value;
	if (p.w.value > gPnBestN[g])
		gPnBestN[g] = p.w.value;
	const int pc = PnCat(p.w);
	if ((pc >= 0) && (p.w.value > gPnBestKN[pc]))
		gPnBestKN[pc] = p.w.value;
	p.etaN = ETA_BIG;
	p.svAN = 0.f;
	if ((p.w.kind == WK_PLANT) || (p.w.kind == WK_TECH) || ((p.w.kind == WK_NANO) && (p.w.spotId != NS_FORT)) || (PnGroup(p.w.kind, p.w.spotId) == int(Brain::ARMY))) {
		// a started frame is not its own competition
		const float ownRun = ((p.t !is null) && !p.t.IsDead()) ? (PnLatheRate(p) * (1.f - gPnArmyConShare)) : 0.f;
		gPnArmyCap -= ownRun;
		gPnArmyCapFull -= ownRun;
		gPnSelfId = p.id;
		gPnLastFg = 0.f;
		float ag = (p.w.kind == WK_NANO) ? PnNanoArmyGain(p.w) : PnArmyGain(int(p.w.def.id));
		gPnSelfId = -1;
		gPnArmyCap += ownRun;
		gPnArmyCapFull += ownRun;
		if ((ag > 0.f) && (p.w.kind != WK_NANO) && ((p.t is null) || p.t.IsDead()) && !Catalog::gMobile[int(p.w.def.id)])
			ag *= PnPlantFedE(int(p.w.def.id));
		const float ag0 = ag;
		float headT = 0.f;
		// ARMY THAT COMES LATE IS WORTH LESS NOW: a plant makes nothing until the economy has stood it, so its army is
		// counted over what is left of the payback horizon after that. Counted from its start, an advanced lab that
		// 10 m/s needed 260 s of metal and thousands of seconds of energy to stand outranked the extractors at minute 2
		// and starved every other build for minutes (Carrot 12-13; v0.5.28 opens it at 23 m/s, minute 5)
		if (ag > 0.f) {
			gEtaSnapOn = true;
			float head = EtaHeadSec(int(p.w.def.id), p.crewP);
			gEtaSnapOn = false;
			if ((p.t !is null) && !p.t.IsDead())
				head *= 1.f - Requests::Progress(p.t);
			const float H = PayH();
			ag *= (H > 1.f) ? ((head < H) ? (1.f - head / H) : 0.f) : 1.f;
			headT = head;
			// AGAINST THE ARMY ITS METAL BUYS NOW: what the plant still sinks could stand as army today through the lines
			// already up, as far as their lathe is free, for the whole horizon its own army only reaches after it stands.
			// Unpriced, an advanced lab on 18 m/s outbid the lab beside it making army, and their light vehicles killed
			// the frames (his 12-16 BARb watch)
			if (H > 1.f) {
				float left = p.w.mCost;
				if ((p.t !is null) && !p.t.IsDead())
					left *= 1.f - Requests::Progress(p.t);
				float room = gPnArmyLathe - (gPnArmyCap - gPnArmyRun);
				if (room < 0.f)
					room = 0.f;
				const float now = left / H;
				ag -= (now < room) ? now : room;
				if (ag < 0.f)
					ag = 0.f;
			}
		}
		const float ac = p.w.mCost + p.w.tCost;
		p.svAN = (ac > 0.f) ? (ag / ac) : 0.f;
		const bool trLate = (ai.frame >= 12 * 60 * SECOND) && (ai.frame >= gPnPlantLateAt[(p.w.kind == WK_NANO) ? 1 : 0]);
		if (trLate)
			gPnPlantLateAt[(p.w.kind == WK_NANO) ? 1 : 0] = ai.frame + 20 * SECOND;
		if ((p.w.kind != WK_TECH) && (trLate || ((p.w.kind == WK_PLANT) && (ai.frame < 12 * 60 * SECOND) && ((p.t !is null) || (ag0 > 0.f)))))
			AiLog("apex: pn-plant-trace t=" + ai.teamId + " r=" + gPnRound + " p=" + p.id + " " + p.w.def.GetName()
				+ " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z) + " sv=" + formatFloat(p.sv, "", 0, 2)
				+ " waste=" + formatFloat(OverflowM(), "", 0, 1) + " msm=" + formatFloat(MSurplusSmooth(), "", 0, 1)
				+ " bank=" + int(Eco::MCur()) + "/" + int(Eco::MStor())
				+ " started=" + ((p.t !is null) ? 1 : 0) + " need=" + formatFloat(gPnArmyNeed, "", 0, 1)
				+ " cap=" + formatFloat(gPnArmyCap, "", 0, 1) + " run=" + formatFloat(gPnArmyRun, "", 0, 1) + " spare=" + formatFloat(gPnArmySpare, "", 0, 1)
				+ " con=" + formatFloat(gPnArmyConShare, "", 0, 2) + " ag0=" + formatFloat(ag0, "", 0, 2) + " fg=" + formatFloat(gPnLastFg, "", 0, 2)
				+ " head=" + int(headT) + " ag=" + formatFloat(ag, "", 0, 2) + " ac=" + int(ac)
				+ " eInc=" + int(Eco::EInc()) + " eCur=" + int(Eco::ECur()) + " owedE=" + int(gPnOwedE)
				+ " mInc=" + formatFloat(Eco::MInc(), "", 0, 1) + " mPull=" + formatFloat(Eco::MPull(), "", 0, 1) + " eta=" + int(p.eta) + " etaMin=" + int(gPnEtaMin) + " ref=" + int(PnEtaRef(0.f)) + " rowE=" + formatFloat(PnRowMultFor(int(Brain::ECONOMY), gPnRowC[int(Brain::ECONOMY)]), "", 0, 2));
		if ((p.w.kind == WK_PLANT) && (p.t is null) && (Factory::gFacUnits.length() == 0) && (ai.frame < 2 * 60 * SECOND)
			&& (ai.frame >= gPnLabTrAt)) {
			gPnLabTrAt = ai.frame + 10 * SECOND;
			gLadderTrace = true;
			gLadderTraceS = "";
			const float el = PnEta(p);
			AiLog("apex: lab-trace t=" + ai.teamId + " " + p.w.def.GetName() + " eta=" + int(el) + " head=" + int(gEtaHeadS)
				+ " conRate=" + formatFloat(gLadderConRate, "", 0, 4) + " conBP=" + int(gLadderConBP) + " |" + gLadderTraceS);
			gLadderTraceS = "";
			const float eb = EtaWith(0, 0.f, 0.f, false);
			AiLog("apex: lab-trace t=" + ai.teamId + " base eta=" + int(eb) + " snP=" + formatFloat(gSnP, "", 0, 1) + " P=" + formatFloat(EcoPowerM(), "", 0, 1) + " snM=" + formatFloat(gSnMInc, "", 0, 1) + " mInc=" + formatFloat(SustainedMInc(), "", 0, 1) + " planEta=" + int(p.eta) + " ref=" + int(PnEtaRef(0.f)) + " |" + gLadderTraceS);
			gLadderTrace = false;
			gLadderTraceS = "";
		}
		if (p.svAN > gPnArmyBestV)
			gPnArmyBestV = p.svAN;
		if (ag > gPnArmyBestG)
			gPnArmyBestG = ag;
	}
	if (!EtaOn() || (!EtaRanks(p.w) && (p.w.kind != WK_PLANT)))
		return;
	gEtaSnapOn = true;
	// A GUN KEEPS NOTHING BEFORE THEY CAN BE THERE: the stream it keeps is lost only once their first units reach its
	// site, and a gun that would stand long before that is as well started later. Credited from the start, a light
	// tower at minute 1.3 read 2-8 m/s kept on a seat earning 4 with no enemy on the map, was the plan's best start,
	// and four seats stood 25 guns by minute 5 to v0.5.29's 5 (NullAI, 12-27)
	if ((p.w.kind == WK_PROTECT) && (p.w.keptM > 0.f))
		gEtaKeptK = PnContactShareAt(p, int(Brain::DEFENCE), PnFoeDistAt(p.w.pos));
	const int run0 = gEtaRunN;
	p.etaN = PnEta(p);
	gEtaKeptK = 1.f;
	gEtaSnapOn = false;
	const uint wk = uint(p.w.kind) % PN_WALK_K;
	++gPnWalkP[wk];
	gPnWalkR[wk] += gEtaRunN - run0;
	p.etaAt = ai.frame;
	if (p.etaN < gPnEtaMinN)
		gPnEtaMinN = p.etaN;
}

void PnScaleEnd()
{
	for (int g = 0; g < PN_GROUPS; ++g)
		gPnBest[g] = gPnBestN[g];
	for (uint k = 0; k < PN_KINDS; ++k)
		gPnBestK[k] = gPnBestKN[k];
	gPnBestAll = gPnBestAllN;
	gPnBestGun = gPnBestGunN;
	gPnEtaMin = gPnEtaMinN;
	gPnEtaBase = gPnEtaBaseN;
	gPnPubP = gSnP;
	if (gPnPubAt >= 0)
		gPnPubLenS = float(ai.frame - gPnPubAt) / float(SECOND);
	gPnPubAt = ai.frame;
	for (uint i = 0; i < gPn.length(); ++i)
		gPn[i].eta = gPn[i].etaN;
	// the army row's weight is how much of the army share its best plant buys
	{
		const int ga = int(Brain::ARMY);
		float m = (gPnArmyNeed > 0.f) ? (PN_MULT_MAX * gPnArmyBestG / gPnArmyNeed) : 0.f;
		if (m > PN_MULT_MAX)
			m = PN_MULT_MAX;
		// no floor: a plant whose line the energy cannot run buys no army, and floored at 0.35 the best of them
		// outranked the solars the frames were stalled for (a vehicle plant at 1.5 min, 12-13)
		gPnMult[ga] = m;
		for (uint i = 0; i < gPn.length(); ++i)
			gPn[i].svA = (gPnArmyBestV > 0.f) ? (m * gPn[i].svAN / gPnArmyBestV) : 0.f;
	}
	for (uint i = 0; i < gPn.length(); ++i)
		PnScaleOne(gPn[i]);
	PnQueue();
	PnDeps();
	PnPlantDeps();
	PnOrder();
}

// THE PROJECTS BY WORTH, best first. A hand's score for a project is never above the project's worth (its walk, its
// wait and the work already on it only take away), so a hand's search stops at the first project worth less than the
// best score it has: the same pick, without scoring the whole list for every hand on every check.
array<PnProj@> gPnOrd;
void PnOrder()
{
	array<int64> key(gPn.length());
	for (uint i = 0; i < gPn.length(); ++i) {
		float v = gPn[i].sv;
		if (v < 0.f)
			v = 0.f;
		if (v > 1000.f)
			v = 1000.f;
		key[i] = (int64(1000000000) - int64(double(v) * 1.0e6)) * 4096 + int64(i);
	}
	key.sortAsc();
	gPnOrd.resize(gPn.length());
	for (uint k = 0; k < key.length(); ++k) {
		const int64 q = key[k];
		const int i = int(q % 4096);
		@gPnOrd[k] = gPn[i];
	}
}

// Seconds of income the running frames still owe.
float gPnQueueS = 0.f;
float gPnOwedM = 0.f;
float gPnOwedE = 0.f;
int gPnSpareLogAt = 0, gPnDrawLogAt = 0;
float gPnBuildM = 1.f;   // the income the constructors may spend: all of it less the army's share
float gPnBuildE = 1.f;
float gPnOwedT = 0.f;   // build time the running frames still owe
float gPnOwedHands = 0.f;   // hands the planner has on them

// BUILD POWER IS WORTH WHAT THE INCOME FEEDS OF IT (his 12-16 watch): metal, energy and hands are spent together, so a
// hand added while the income is already all drawn finishes nothing sooner. A construction turret's 3,200 E went up at
// minute 2 on 97 E/s while four extractors were building on an empty bank, and its row's empty share weighed it double.
// What it would draw is the open frames' own mix at its power; what can feed it is the income and the bank over the
// lookahead less what the frames and lines already draw. (Read against every hand's power instead, the walking hands
// counted as drawing, the base read three times over-handed all game and no turret was built in 17 minutes.)
// Its own bill comes out of the bank that would feed it: the opening float read turrets fed at minutes 2-4, three went
// up for 690 metal and the release stood ten more extractors (Comet 4v4 12-25).
int gPnFedLogAt = 0;
float PnBPFedShare(int d)
{
	const float add = Catalog::gBuildPower[d];
	if ((add <= 0.f) || (gPnOwedT <= 1.f))
		return 1.f;
	const float look = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float lk = (look > 1.f) ? look : 30.f;
	const float slackM = Eco::MInc() + (Eco::MCur() - Catalog::gCostM[d]) / lk - MPullSmooth();
	const float slackE = Eco::EInc() - ConvKeptE() + (Eco::ECur() - Catalog::gCostE[d]) / lk - EPullSmooth();
	float f = 1.f;
	if (gPnOwedM > 1.f) {
		const float fm = slackM / (add * gPnOwedM / gPnOwedT);
		if (fm < f)
			f = fm;
	}
	if (gPnOwedE > 1.f) {
		const float fe = slackE / (add * gPnOwedE / gPnOwedT);
		if (fe < f)
			f = fe;
	}
	if (f < 0.f)
		f = 0.f;
	if (ai.frame >= gPnFedLogAt) {
		gPnFedLogAt = ai.frame + 15 * SECOND;
		AiLog(Factory::T() + "apex: pn-bpfed t=" + ai.teamId + " add=" + int(add) + " share=" + formatFloat(f, "", 0, 2)
			+ " slackM=" + formatFloat(slackM, "", 0, 1) + " slackE=" + formatFloat(slackE, "", 0, 1)
			+ " drawM=" + formatFloat(add * gPnOwedM / gPnOwedT, "", 0, 1) + " drawE=" + formatFloat(add * gPnOwedE / gPnOwedT, "", 0, 1)
			+ " owedM=" + int(gPnOwedM) + " owedE=" + int(gPnOwedE));
	}
	return f;
}

// What the running frames owe beyond the bank, in seconds of the constructors' income: a bank that covers it is no wait
// (it read the whole owed bill, so with 1,200 metal banked against 830 owed a start still waited 47 s and the bank filled).
float PnQueueSec()
{
	const float over = gPnOwedM - Eco::MCur();
	return (over > 0.f) ? (over / gPnBuildM) : 0.f;
}

int gPnOwedLogAt = 0;
void PnQueue()
{
	int liveN = 0, bareN = 0, oldF = 0, oldD = -1, dupN = 0;
	float bareM = 0.f, bareE = 0.f;
	// ONE BUILD IS OWED ONCE: every hand sent to a generator of the ladder's batch opens its own entry, and the
	// entries resolve to the one frame the builders share. Billed per entry, one advanced fusion read as twelve
	// (828,000 energy owed for 69,000), the feed read spent and nothing else was started while the bank overflowed
	// (his 12-27 economy watch: 223 of 898 metal a second spent at minute 24)
	array<IUnitTask@> seenT;
	gPnOwedM = 0.f;
	gPnOwedE = 0.f;
	gPnOwedT = 0.f;
	gPnOwedHands = 0.f;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ p = gPn[i];
		if ((p.t is null) || p.t.IsDead())
			continue;
		const float left = 1.f - Requests::Progress(p.t);
		bool dup = false;
		for (uint k = 0; k < seenT.length(); ++k) {
			if (seenT[k] is p.t) {
				dup = true;
				break;
			}
		}
		if (dup) {
			++dupN;
			if (left > 0.f)
				gPnOwedHands += float(p.hands.length());
			continue;
		}
		seenT.insertLast(p.t);
		if (left > 0.f) {
			gPnOwedM += Catalog::gCostM[int(p.w.def.id)] * left;
			gPnOwedE += Catalog::gCostE[int(p.w.def.id)] * left;
			gPnOwedT += Catalog::gBuildTime[int(p.w.def.id)] * left;
			gPnOwedHands += float(p.hands.length());
			if (left >= 0.999f) {
				++bareN;
				bareE += Catalog::gCostE[int(p.w.def.id)];
				bareM += Catalog::gCostM[int(p.w.def.id)];
				if (ai.frame - p.started > oldF) {
					oldF = ai.frame - p.started;
					oldD = int(p.w.def.id);
				}
			}
			++liveN;
		}
	}
	if (ai.frame >= gPnOwedLogAt) {
		gPnOwedLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: pn-owed t=" + ai.teamId + " live=" + liveN + " shared=" + dupN + " bare=" + bareN + " owedM=" + int(gPnOwedM)
			+ " owedE=" + int(gPnOwedE) + " bareM=" + int(bareM) + " bareE=" + int(bareE)
			+ " oldestBare=" + ((oldD > 0) ? Catalog::Def(oldD).GetName() : "-") + ":" + (oldF / SECOND) + "s");
	}
	// THE ARMY'S SHARE IS NOT THE CONSTRUCTORS' TO SPEND: the factory draws from the same income, and with 3,000 metal
	// of frames open it built 380 metal of army against a 1,500 target while raiders killed the hands.
	const float keep = 1.f - Brain::TargetShare(Brain::ARMY);
	// ...NOR IS THE SHARE OWED TO THE TEAM'S TECH SEAT: it is paid out of the bank, and a seat that hands every
	// unit of income to its own frames has none. Our seats had paid 40-356 metal by minute 15 where v0.5.29's had
	// paid 1,100-4,600, and its tech seat built on 30 a second more than its own income (4v4 Comet, 12-28)
	gPnBuildM = Eco::MInc() * keep - TeamTechPayRate();
	if (gPnBuildM < 0.5f)
		gPnBuildM = 0.5f;
	// THE ENERGY THE LINES DRAW IS NOT THE CONSTRUCTORS' TO SPEND: read as income times their metal share, a start's
	// 500 E bill read 60 E/s to pay it while the lab drew all but 1, and three frames opened at once each took five
	// times their time (Carrot 12-14: a radar due in 8 s stood 43, two extractors due in 9 stood 50)
	gPnBuildE = PnBuildFeedE();
	if (gPnBuildE < 1.f)
		gPnBuildE = 1.f;
	// WHAT NOTHING DRAWS IS FREE TO WHOEVER STARTS: the shares above are reserves for the lines and the converters, and
	// income past everything's measured pull spills from a full store whoever it was kept for. Counted as kept, a seat
	// spilling 3,900 E/s from a full store read its open frames as owed 65,000 E, 156 of 229 sampled tower jobs were
	// refused as unfed, and defence took 3-6% of spend against a 20% share while the lines took 50% against 27%.
	if (ai.GetTunable("apex_spare_feed", 1.f) > 0.f) {
		const float stE = aiEconomyMgr.energy.storage, stM = aiEconomyMgr.metal.storage;
		const float fillE = (stE > 1.f) ? Eco::ECur() / stE : 1.f, fillM = (stM > 1.f) ? Eco::MCur() / stM : 1.f;
		const float spE = (Eco::EInc() - EPullSmooth()) * ((fillE < 1.f) ? fillE : 1.f);
		const float spM = (Eco::MInc() - MPullSmooth()) * ((fillM < 1.f) ? fillM : 1.f);
		const float runE = gPnRunESum, wasE = gPnBuildE, wasM = gPnBuildM;
		if (spE + runE > gPnBuildE)
			gPnBuildE = spE + runE;
		if (spM > 0.f)
			gPnBuildM += spM;
		if (ai.frame >= gPnSpareLogAt) {
			gPnSpareLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: pn-spare t=" + ai.teamId + " feedE=" + int(wasE) + "->" + int(gPnBuildE) + " feedM=" + NnF(wasM, 1) + "->"
				+ NnF(gPnBuildM, 1) + " spE=" + int(spE) + " spM=" + NnF(spM, 1) + " fillE=" + NnF(fillE, 2) + " fillM=" + NnF(fillM, 2));
		}
	}
	gPnQueueS = PnQueueSec();
}

// THE SHADOW PRICE OF A RESOURCE IS THE WORK WAITING ON IT: the open frames finish when the slower of metal and energy
// has paid what they owe, and a building that adds to the slower one lets all of them finish sooner. It carries their
// worth by the share of the wait it takes off, net of its own bill; with the bank covering what is owed nothing waits
// and it carries nothing (his 12-16: a light tower that wants energy makes the solar it waits on more important)
// THE SECONDS IT SAVES ARE SECONDS OF THE PLAN, not of the wait: read as a share of the wait, one second off fourteen
// gave a solar 0.39 of the open work's worth and 16 went up in minutes 4-6 on full storage (Comet 4v4 12-25).
float gPnOpenSv = 0.f, gPnDepFin = 0.f;
int gPnDepLogAt = 0;
float PnFinishS(float owed, float feed, float add, float head)
{
	if (owed <= 0.f)
		return 0.f;
	const float f = (feed > 0.01f) ? feed : 0.01f;
	if (f * head >= owed)
		return owed / f;
	const float after = f + add;
	return head + (owed - f * head) / ((after > 0.01f) ? after : 0.01f);
}

// THE PLANT WAITING FOR ENERGY IS WORK A GENERATOR RELEASES: only started frames counted as waiting, so while the first
// lab stood unstarted at 4% fed a solar beside it carried none of its worth, the commander took an extractor 1,100
// out and walked back for the lab (three of four seats, Comet 4v4 12-28). A generator not yet started carries each
// such plant's worth by the share of its line's draw the generator covers.
int gPnPlantDepLogAt = 0;
void PnPlantDeps()
{
	if (ai.GetTunable("apex_plant_dep", 1.f) <= 0.f)
		return;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		if (((q.w.kind != WK_PLANT) && (q.w.kind != WK_TECH)) || ((q.t !is null) && !q.t.IsDead()) || (q.sv <= 0.f)
				|| Catalog::gMobile[int(q.w.def.id)])
			continue;
		float draw = 0.f;
		const float fed = PnPlantFedDraw(int(q.w.def.id), draw);
		if ((fed >= 1.f) || (fed <= 0.01f) || (draw <= 0.f))
			continue;
		// a generator already started keeps its share, or the hand walking to it drops it for the next job; what the
		// started ones cover is not owed to a second one
		float got = fed;
		for (uint pass = 0; pass < 2; ++pass)
		for (uint k = 0; k < gPn.length(); ++k) {
			PnProj@ e = gPn[k];
			const int ed = int(e.w.def.id);
			const bool run = (e.t !is null) && !e.t.IsDead();
			if (((e.w.kind != WK_ENERGY) && (e.w.kind != WK_GEO)) || (run != (pass == 0)) || (Catalog::gMakeE[ed] <= 0.f) || (got >= 1.f))
				continue;
			const float up = Catalog::gMakeE[ed] / draw;
			const float gain = q.sv * ((got + up < 1.f) ? up : (1.f - got));
			if (run)
				got += up;
			e.dep += gain;
			e.sv += gain;
			if (ai.frame >= gPnPlantDepLogAt) {
				gPnPlantDepLogAt = ai.frame + 20 * SECOND;
				AiLog("apex: pn-plantdep t=" + ai.teamId + " plant=" + q.w.def.GetName() + " fed=" + formatFloat(fed, "", 0, 2)
					+ " draw=" + formatFloat(draw, "", 0, 1) + " gen=" + e.w.def.GetName() + " gain=" + formatFloat(gain, "", 0, 2)
					+ " sv=" + formatFloat(e.sv, "", 0, 2) + " plantSv=" + formatFloat(q.sv, "", 0, 2));
			}
		}
	}
}

void PnDeps()
{
	float openSv = 0.f;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		q.dep = 0.f;
		if ((q.t !is null) && !q.t.IsDead() && (Requests::Progress(q.t) < 1.f))
			openSv += q.sv;
	}
	gPnOpenSv = openSv;
	const float owM = (gPnOwedM > Eco::MCur()) ? (gPnOwedM - Eco::MCur()) : 0.f;
	const float owE = (gPnOwedE > Eco::ECur()) ? (gPnOwedE - Eco::ECur()) : 0.f;
	const float tM = PnFinishS(owM, gPnBuildM, 0.f, 0.f);
	const float tE = PnFinishS(owE, gPnBuildE, 0.f, 0.f);
	const float fin = (tM > tE) ? tM : tE;
	gPnDepFin = fin;
	if ((fin <= 1.f) || (openSv <= 0.f))
		return;
	float bp = 0.f;
	for (uint i = 0; i < gPnBP.length(); ++i)
		if (gPnBP[i] > bp)
			bp = gPnBP[i];
	PnProj@ top = null;
	float topSaved = 0.f;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ p = gPn[i];
		const int d = int(p.w.def.id);
		float mAdd = 0.f, eAdd = 0.f;
		// a guard adds the stream it keeps standing (12-16: with no share here every gun read under the running work while
		// metal was owed, and 20 extractors a game fell after minute 10 to 3 guns started)
		if ((p.w.kind == WK_MEX) || (p.w.kind == WK_MEXUP))
			mAdd = DPowerOf(p.w, d);
		else if ((p.w.kind == WK_PROTECT) || ((p.w.kind == WK_NANO) && (p.w.spotId == NS_FORT))
				|| ((p.w.kind == WK_SENSE) && (p.w.spotId == PROT_SHIELD)))
			mAdd = p.w.keptM;
		else if (p.w.kind == WK_CONVERT) {
			mAdd = DPowerOf(p.w, d);
			eAdd = (Catalog::gConvRatio[d] > 0.f) ? -(mAdd / Catalog::gConvRatio[d]) : 0.f;
		} else if ((p.w.kind == WK_ENERGY) || (p.w.kind == WK_GEO)) {
			mAdd = (Catalog::gMakeM[d] > 0.f) ? Catalog::gMakeM[d] : 0.f;
			eAdd = (Catalog::gMakeE[d] > 0.f) ? Catalog::gMakeE[d] : 0.f;
		}
		if ((mAdd <= 0.f) && (eAdd <= 0.f))
			continue;
		const bool open = (p.t !is null) && !p.t.IsDead();
		const float left = open ? (1.f - Requests::Progress(p.t)) : 1.f;
		if (left <= 0.f)
			continue;
		const float hBP = (p.crewP > 1.f) ? p.crewP : bp;
		const float head = ((hBP > 0.f) ? Catalog::BuildSecondsAt(d, hBP) : Catalog::gBuildTime[d] / 100.f) * left;
		const float addM = open ? 0.f : Catalog::gCostM[d];
		const float addE = open ? 0.f : Catalog::gCostE[d];
		const float tM2 = PnFinishS(owM + addM, gPnBuildM, mAdd, head);
		const float tE2 = PnFinishS(owE + addE, gPnBuildE, eAdd, head);
		const float saved = fin - ((tM2 > tE2) ? tM2 : tE2);
		if (saved <= 0.f)
			continue;
		const float others = openSv - (open ? p.sv : 0.f);
		if (others <= 0.f)
			continue;
		const float planS = (gPnEtaMin < ETA_BIG) ? gPnEtaMin : 600.f;
		p.dep = others * saved / ((fin > planS) ? fin : planS);
		p.sv += p.dep;
		if (saved > topSaved) {
			topSaved = saved;
			@top = p;
		}
	}
	if ((top !is null) && (ai.frame >= gPnDepLogAt)) {
		gPnDepLogAt = ai.frame + 15 * SECOND;
		AiLog("apex: pn-dep t=" + ai.teamId + " " + top.w.def.GetName() + " open=" + ((top.t !is null) ? 1 : 0)
			+ " dep=" + formatFloat(top.dep, "", 0, 2) + " sv=" + formatFloat(top.sv, "", 0, 2)
			+ " saved=" + int(topSaved) + " fin=" + int(fin) + " plan=" + int(gPnEtaMin) + " tM=" + int(tM) + " tE=" + int(tE)
			+ " openSv=" + formatFloat(openSv, "", 0, 2) + " owM=" + int(owM) + " owE=" + int(owE)
			+ " feedM=" + formatFloat(gPnBuildM, "", 0, 1) + " feedE=" + formatFloat(gPnBuildE, "", 0, 1));
	}
}

// A GUARD OR A PLANT STARTED NOW INSTEAD OF LATER BUYS NOTHING UNLESS LATER WOULD BE LATE (his 12-14: a lab at six
// seconds, then a radar at half a minute, when no enemy could have walked to us; extractors and energy come first). The
// first enemy arrives once their commander raises a first plant at its own power from the start, then the quickest armed
// unit it makes is built and walks or flies the distance, so a larger map fades in later and anti-air waits for an air
// plant's plane. Their plant is not read off ours: ours waits on this, and the mirror would wait on itself. A guard is on
// time if it starts by contact less the time to get it standing (the queue and its own build); slack beyond that is
// metal idle while the economy could compound, so its need is the share of that standing time the slack does not cover.
int gPnContactLogAt = 0;
bool gPnArmSet = false;
array<array<float>> gPnArmLab = {array<float>(), array<float>()};   // [land, air] per plant-unit pair: the plant's build
array<array<float>> gPnArmUnit = {array<float>(), array<float>()};  // the unit's build in that plant
array<array<float>> gPnArmV = {array<float>(), array<float>()};     // its speed
array<array<float>> gPnArmDps = {array<float>(), array<float>()};   // its damage against ground
int gPnComDef = -1;
// THEIR COMMANDER IS A STARTING ONE: read as the strongest builder nothing builds, it was the level-10 commander at 1,800
// build power, their lab stood in 4 s, their first unit reached us at 37 s, and every guard and radar read late from the
// first minute (his 12-16 watch: a radar on three solars). Ours is the one the game started us with.
int PnStartComDef()
{
	if ((Builder::gComm !is null) && (Builder::gComm.circuitDef !is null))
		return int(Builder::gComm.circuitDef.id);
	int best = -1;
	for (int d = 1; d <= Catalog::gDefCount; ++d)
		if (Catalog::gAvailable[d] && Catalog::gMobile[d] && Catalog::gBuilder[d] && (Catalog::gBuiltBy[d].length() == 0)
				&& (Catalog::gBuildPower[d] > 1.f) && ((best < 0) || (Catalog::gBuildPower[d] < Catalog::gBuildPower[best])))
			best = d;
	return best;
}
void PnArmFill()
{
	if (gPnArmSet)
		return;
	gPnArmSet = true;
	gPnComDef = PnStartComDef();
	const float com = (gPnComDef > 0) ? Catalog::gBuildPower[gPnComDef] : 0.f;
	if (com <= 1.f)
		return;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0)
				|| (PlantTier(d) != 1) || (Catalog::gBuildPower[d] <= 0.f))
			continue;
		const int pc = PlantClass(d);
		if ((pc != PC_LAND) && (pc != PC_AIR))
			continue;
		const int c = (pc == PC_AIR) ? 1 : 0;
		float bestT = -1.f, bestV = 0.f;
		const array<int>@ bo = Catalog::gBuildsList[d];
		for (uint k = 0; k < bo.length(); ++k) {
			const int u = bo[k];
			if (!Catalog::gAvailable[u] || !Catalog::gMobile[u] || Catalog::gBuilder[u] || (Catalog::gMaxRange[u] <= 0.f)
					|| !Catalog::gHitsLand[u] || (Catalog::gSpeed[u] <= 1.f))
				continue;
			gPnArmLab[c].insertLast(Catalog::gBuildTime[d] / com);
			gPnArmUnit[c].insertLast(Catalog::gBuildTime[u] / Catalog::gBuildPower[d]);
			gPnArmV[c].insertLast(Catalog::gSpeed[u]);
			gPnArmDps[c].insertLast(Catalog::gSurfDps[u]);
		}
	}
}
// their side's nearest edge from ours, read for itself: the rush estimate refreshes only when its own switch is on
float gPnFoeDist = -1.f;
int gPnFoeDistAt = -1;
float PnFoeDist()
{
	if ((gPnFoeDistAt >= 0) && (ai.frame < gPnFoeDistAt + 5 * SECOND))
		return gPnFoeDist;
	gPnFoeDistAt = ai.frame;
	gPnFoeDist = -1.f;
	if (!Builder::gHomeSet)
		return gPnFoeDist;
	const AIFloat3 box = aiSetupMgr.GetEnemyBoxCentre();
	if (OnMap(box))
		gPnFoeDist = Military::DgRim(box);
	const AIFloat3 anc = Front::FoeAnchor();
	if (OnMap(anc)) {
		const float da = Military::DgRim(anc);
		if ((gPnFoeDist < 0.f) || (da < gPnFoeDist))
			gPnFoeDist = da;
	}
	if ((gPnFoeDist < 0.f) && OnMap(box))
		gPnFoeDist = 0.f;
	return gPnFoeDist;
}

float PnContactAt(int c, float now, float dist)
{
	float best = -1.f;
	for (uint e = 0; e < gPnArmV[c].length(); ++e) {
		const float t = gPnArmLab[c][e] + gPnArmUnit[c][e] + dist / gPnArmV[c][e];
		if ((best < 0.f) || (t < best))
			best = t;
	}
	return best;
}
// A FIGHTER IS NEEDED ONCE THEIR ARMY CAN OUTWEIGH OUR COMMANDER (his 12-14: Centurions and rocket bots in the first
// minute, worthless until the first fight at minute 9; a light tower guards better). Their army reaches us no sooner
// than the first raider, and outweighs the commander once one plant's output of that raider matches him (strength as
// power squared). Raiders, scouts and builders earn from the start and are not scaled. Seen army at or past the
// commander's worth needs fighters now.
float gPnComRaiderM = -1.f;
float gPnFoeRate = 0.f;
float HeavyNeedShare(int d, float bp)
{
	if (Catalog::gBuilder[d] || (Catalog::gRole[d] == int(Unit::Role::RAIDER.type))
			|| (Catalog::gRole[d] == int(Unit::Role::SCOUT.type)) || Catalog::gFlyer[d])
		return 1.f;
	const float dist = PnFoeDist();
	if (dist < 0.f)
		return 1.f;
	PnArmFill();
	PnComRaiderFill();
	if ((gPnComRaiderM <= 0.f) || (gPnFoeRate <= 0.f))
		return 1.f;
	if (Military::EnemyArmyCost() >= gPnComRaiderM)
		return 1.f;
	const float now = float(ai.frame) / float(SECOND);
	const float land = PnContactAt(0, now, dist);
	if (land < 0.f)
		return 1.f;
	const float need = land + gPnComRaiderM / gPnFoeRate;
	const float ready = Catalog::gBuildTime[d] / ((bp > 1.f) ? bp : 100.f);
	const float slack = need - now - ready;
	if ((ai.frame >= gPnHeavyLogAt) && (now < 900.f)) {
		gPnHeavyLogAt = ai.frame + 60 * SECOND;
		AiLog("apex: heavy-need t=" + ai.teamId + " need=" + int(need) + " comM=" + int(gPnComRaiderM)
				+ " rate=" + formatFloat(gPnFoeRate, "", 0, 2) + " seen=" + int(Military::EnemyArmyCost()));
	}
	if (slack <= 0.f)
		return 1.f;
	return (slack >= ready) ? 0.f : (1.f - slack / ready);
}

// When their army first outweighs our commander at a point `dist` from their start: their first plant's soonest unit
// walked there, plus the time one plant takes to field his worth of it. Seen army already at his worth: now. -1 unknown.
float PnComOutweighedAt(float dist)
{
	PnArmFill();
	PnComRaiderFill();
	if ((gPnComRaiderM <= 0.f) || (gPnFoeRate <= 0.f))
		return -1.f;
	const float now = float(ai.frame) / float(SECOND);
	if (Military::EnemyArmyCost() >= gPnComRaiderM)
		return now;
	const float land = PnContactAt(0, now, dist);
	return (land < 0.f) ? -1.f : (land + gPnComRaiderM / gPnFoeRate);
}

void PnComRaiderFill()
{
	if (gPnComRaiderM < 0.f) {
		gPnComRaiderM = 0.f;
		const int com = PnStartComDef();
		// the soonest one plant outweighs him: N units match him at N = his power over theirs (power is the square root of
		// combat strength, the square law), built at the plant's power
		float bestT = -1.f;
		for (int p = 1; (com > 0) && (Catalog::gPower[com] > 0.f) && (p <= Catalog::gDefCount); ++p) {
			if (!Catalog::gAvailable[p] || Catalog::gMobile[p] || (Catalog::gBuildsList[p].length() == 0) || (PlantTier(p) != 1)
					|| (PlantClass(p) != PC_LAND) || (Catalog::gBuildPower[p] <= 0.f))
				continue;
			const array<int>@ bo = Catalog::gBuildsList[p];
			for (uint k = 0; k < bo.length(); ++k) {
				const int u = bo[k];
				if (!Catalog::gAvailable[u] || !Catalog::gMobile[u] || Catalog::gBuilder[u] || (Catalog::gMaxRange[u] <= 0.f)
						|| !Catalog::gHitsLand[u] || (Catalog::gSpeed[u] <= 1.f) || (Catalog::gPower[u] <= 0.f))
					continue;
				const float n = Catalog::gPower[com] / Catalog::gPower[u];
				const float t = n * Catalog::gBuildTime[u] / Catalog::gBuildPower[p];
				if ((bestT < 0.f) || (t < bestT)) {
					bestT = t;
					gPnComRaiderM = n * Catalog::gCostM[u];
					gPnFoeRate = Catalog::gBuildPower[p] * Catalog::gCostM[u] / Catalog::gBuildTime[u];
				}
			}
		}
	}
}
int gPnHeavyLogAt = 0;

float PnContactShare(PnProj@ p, int g)
{
	return PnContactShareAt(p, g, PnFoeDist());
}
float PnContactShareAt(PnProj@ p, int g, const float dist)
{
	if (dist < 0.f)
		return 1.f;
	PnArmFill();
	const float now = float(ai.frame) / float(SECOND);
	const float land = PnContactAt(0, now, dist);
	const float air = PnContactAt(1, now, dist);
	if ((ai.frame >= gPnContactLogAt) && (now < 300.f)) {
		gPnContactLogAt = ai.frame + 15 * SECOND;
		AiLog("apex: pn-contact t=" + ai.teamId + " land=" + int(land) + " air=" + int(air)
				+ " dist=" + int(dist) + " queue=" + int(gPnQueueS) + " com=" + ((gPnComDef > 0) ? Catalog::Def(gPnComDef).GetName() : "-")
				+ " comBP=" + ((gPnComDef > 0) ? int(Catalog::gBuildPower[gPnComDef]) : 0) + " lab0=" + ((gPnArmLab[0].length() > 0) ? int(gPnArmLab[0][0]) : -1)
				+ " unit0=" + ((gPnArmUnit[0].length() > 0) ? int(gPnArmUnit[0][0]) : -1) + " v0=" + ((gPnArmV[0].length() > 0) ? int(gPnArmV[0][0]) : -1));
	}
	float contact = (g == int(Brain::AIRDEF)) ? air : land;
	if ((p.w.kind == WK_SENSE) && (air >= 0.f) && ((contact < 0.f) || (air < contact)))
		contact = air;
	if (contact < 0.f)
		return 1.f;
	const float bp = (p.crew > 1.f) ? p.crew : 100.f;
	const float ready = gPnQueueS + Catalog::gBuildTime[int(p.w.def.id)] / bp;
	const float slack = contact - now - ready;
	if (slack <= 0.f)
		return 1.f;
	return (slack >= ready) ? 0.f : (1.f - slack / ready);
}

// THE ROW WEIGHT SAYS HOW MUCH DEFENCE IS OWED, NOT THAT THIS ITEM FILLS IT: on the ladder every gun and fort nano is
// 600-2,000 s from the target, so each scored the row weight alone; a nano keeping 0.05 m/s read 0.74 to an open
// extractor's 0.58 and 22.7 defence starts a game beat an open extractor before minute 6 (18 games, 12-28).
float gPnBestGun = 0.f, gPnBestGunN = 0.f;
float PnWorthInRow(PnProj@ p, int g)
{
	// against the best gun that keeps something: a radar, or a wall slot keeping nothing 6,400 away at v12.3, is
	// another scale (it read a home extractor guard at 0.08 and no gun stood by minute 6)
	const float bk = gPnBestGun;
	return ((bk > 0.f) && (p.w.value < bk)) ? (p.w.value / bk) : 1.f;
}

// A SMALL GENERATOR DELAYS THE BETTER ONE. Against a target minutes away every start scores 0.96-0.97, so the nearest won:
// one seat placed 34 advanced solars and no fusion by minute 21, its fusion paying back a third sooner. A generator
// that one of our hands could better on both counts, seconds of our economy per energy and energy per cell, scores the
// share of that time it is worth. A vent is another question, and a larger reactor is not beaten on its ground.
array<int> gGrDef;
array<float> gGrSec, gGrCell;
int gGrAt = -1;
int gGrLogAt = 0;

float GenSecPerE(int d)
{
	return StepSec(d, Catalog::gCostM[d], EcoPowerM(), 0.f, EffBP(0.f), EtaEnergyAvail()) / Catalog::gMakeE[d];
}

void GenRivalFill()
{
	if ((gGrAt >= 0) && (ai.frame < gGrAt + 5 * SECOND))
		return;
	gGrAt = ai.frame;
	gGrDef.resize(0);
	gGrSec.resize(0);
	gGrCell.resize(0);
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int b = own[i];
		if ((gOwnCount[b] <= 0) || !Catalog::gMobile[b] || !Catalog::gBuilder[b])
			continue;
		const array<int>@ mk = Catalog::BuildsOf(b);
		for (uint j = 0; j < mk.length(); ++j) {
			const int d = mk[j];
			if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || (Catalog::gMakeE[d] <= 0.f) || (Catalog::gAreaCells[d] <= 0)
				|| Catalog::gNeedGeo[d] || (gGrDef.find(d) >= 0))
				continue;
			gGrDef.insertLast(d);
			gGrSec.insertLast(GenSecPerE(d));
			gGrCell.insertLast(Catalog::gMakeE[d] / float(Catalog::gAreaCells[d]));
		}
	}
}

float GenRivalShare(PnProj@ p)
{
	if ((p.w.kind != WK_ENERGY) || (p.w.def is null) || ((p.t !is null) && !p.t.IsDead())
		|| (ai.GetTunable("apex_gen_rival", TUNE_GEN_RIVAL) <= 0.f))
		return 1.f;
	GenRivalFill();
	const int at = gGrDef.find(int(p.w.def.id));
	if (at < 0)
		return 1.f;
	float best = gGrSec[at];
	int by = -1;
	for (uint i = 0; i < gGrDef.length(); ++i) {
		if ((gGrCell[i] > gGrCell[at]) && (gGrSec[i] < best)) {
			best = gGrSec[i];
			by = gGrDef[i];
		}
	}
	const float share = (gGrSec[at] > 0.f) ? (best / gGrSec[at]) : 1.f;
	if ((by >= 0) && (ai.frame >= gGrLogAt)) {
		gGrLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: gen-rival t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + Catalog::Def(by).GetName()
			+ " share=" + formatFloat(share, "", 0, 2) + " P=" + int(EcoPowerM()) + " bp=" + int(EffBP(0.f)));
	}
	return share;
}

void PnScaleOne(PnProj@ p)
{
	const int g = PnGroup(p.w.kind, p.w.spotId);
	if (p.w.value > gPnBest[g])
		gPnBest[g] = p.w.value;
	p.rowM = PnRowMultOwn(p, g);
	p.genK = GenRivalShare(p);
	if (g == int(Brain::ARMY)) {
		p.sv = (p.w.kind == WK_PLANT) ? (p.svA * PnContactShare(p, g)) : p.svA;
		if ((p.w.kind == WK_PLANT) && (p.eta < ETA_BIG) && (gPnEtaMin < ETA_BIG) && (p.eta > 0.f))
			p.sv += PnPlantEco(p, PnEtaRef(0.f), gPnEtaBase, p.eta);
	} else if ((p.eta < ETA_BIG) && (gPnEtaMin < ETA_BIG) && (p.eta > 0.f)) {
		// a gun's site ranks by the stream it keeps, which is the time its plan saves (DPowerOf)
		p.sv = ((p.w.kind == WK_TECH) && ((p.t is null) || p.t.IsDead()) && PnTechRunning(p))
				? PnUnlockSv(p, p.eta)
				: ((g == int(Brain::DEFENCE)) ? (p.rowM * PnEtaRef(0.f) / p.eta * PnWorthInRow(p, g))
					: (PnRowTime(p.rowM, PnEtaRef(0.f), gPnEtaBase, p.eta) * p.genK + p.svA));
	}
	// A QUESTION IS READ ON ITS OWN SCALE, BUT NEVER ABOVE WHAT THE ECONOMY'S BEST BUYS PER METAL: the row weight spends the
	// row's share and the value ranks within the question (a radar 59 set the tower's scale at 0.2-0.4 and defence held 8%
	// of spend, Carrot 12-14). Read on its own scale alone, the best tower scored the whole row weight whatever it guarded,
	// 2.00 against an extractor's 1.00, and six light towers and three anti-air stood in the base on 9 income at minute 5
	// while the outer extractors went bare (his Red Comet watch, 12-14).
	else {
		const int pc = PnCat(p.w);
		float bk = (pc >= 0) ? gPnBestK[pc] : gPnBest[g];
		if (gPnBest[int(Brain::ECONOMY)] > bk)
			bk = gPnBest[int(Brain::ECONOMY)];
		const float fade = (((g == int(Brain::DEFENCE)) || (g == int(Brain::AIRDEF))) && (p.askStep != PN_GUARD_STEP))
				? PnContactShare(p, g) : 1.f;
		p.sv = ((bk > 0.f) ? (p.rowM * p.w.value / bk) * fade : 0.f) + p.svA;
	}
}
array<PnProj@> gPn;
int gPnOn = -1;
int gPnLogAt = 0;
int gPnTraceAt = 0;
array<int> gPnUd;          // owned mobile builder types, the commander excluded
array<float> gPnBP;        // their build power
int gPnStart = 0, gPnHelp = 0, gPnHand = 0, gPnRefused = 0, gPnDone = 0, gPnFailed = 0, gPnNone = 0, gPnOrphan = 0;
int gPnRoad = 0;   // pairs refused for a closed or hot road
int gPnEvade = 0;  // elections passed to the market while the hand stood in enemy reach

bool PlannerOn()
{
	if (gPnOn < 0)
		gPnOn = (ai.GetTunable("apex_planner", TUNE_PLANNER) > 0.f) ? 1 : 0;
	return gPnOn > 0;
}

// THE HANDS THE INCOME CAN KEEP BUSY. The constructors' share of income buys the base's work at that work's own rate:
// each frame is a hand's lathe time plus its walk, per metal. More hands than that stand at frames waiting for metal
// (the floor's income guess, scaled by the constructor net to 4-7x, asked 27 hands on 6.6 m/s and 20 stood by
// minute 14 while raiders took them). Hands we hold: constructors, the commander and the nano turrets, each at its
// build power over a constructor's.
int gPnConAt = -1000;
int gPnConVal = 0;
float gPnConNeedH = 0.f, gPnConHaveH = 0.f;
int gPnConDbgAt = 0;
// THE WORK ONLY SOME HANDS CAN BUILD IS OWED TO THOSE HANDS: counted as one pool, 100 basic hands covered a need of
// 46 while 70 extractor upgrades stood open with 4 running on three advanced constructors, the advanced lab's
// constructor priced at zero and the metal bank sat full (plansync24 s1, minutes 14-18)
int gPnConAdvVal = 0;
float gPnConAdvHeld = 0.f, gPnConAdvNeedH = 0.f, gPnConAdvHaveH = 0.f;
array<int> gPnAdvDefs;
bool PnAdvHand(int d)
{
	CCircuitDef@ cd = Catalog::Def(d);
	if (cd is null)
		return false;
	for (uint i = 0; i < gPnAdvDefs.length(); ++i) {
		CCircuitDef@ jd = Catalog::Def(gPnAdvDefs[i]);
		if ((jd !is null) && cd.CanBuild(jd))
			return true;
	}
	return false;
}
int PnConsNeedAdv() { PnConsNeed(); return gPnConAdvVal; }
float PnAdvHeld() { return gPnConAdvHeld; }

// What the plan had for the hands of one type when they asked, halved every status tick.
array<float> gPnAskD, gPnNoneD;
void PnAskNote(int d, bool none)
{
	if (gPnAskD.length() == 0) {
		gPnAskD.resize(Catalog::gDefCount + 1);
		gPnNoneD.resize(Catalog::gDefCount + 1);
		for (uint i = 0; i < gPnAskD.length(); ++i) {
			gPnAskD[i] = 0.f;
			gPnNoneD[i] = 0.f;
		}
	}
	if ((d < 0) || (d >= int(gPnAskD.length())))
		return;
	if (none)
		gPnNoneD[d] += 1.f;
	else
		gPnAskD[d] += 1.f;
}
float PnWorkShare(int d)
{
	if ((d < 0) || (d >= int(gPnAskD.length())) || (gPnAskD[d] < 4.f))
		return 1.f;
	const float w = 1.f - gPnNoneD[d] / gPnAskD[d];
	return (w > 0.f) ? w : 0.f;
}

int PnConsNeed()
{
	if (ai.frame - gPnConAt < 2 * SECOND)
		return gPnConVal;
	gPnConAt = ai.frame;
	gPnConVal = 0;
	gPnConAdvVal = 0;
	int con = -1;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
		for (uint q = 0; q < pr.length(); ++q) {
			const int d = pr[q];
			if (!Catalog::gAvailable[d] || !Catalog::gMobile[d] || !Catalog::gBuilder[d]
				|| (Catalog::gBuildPower[d] <= 0.f) || Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask))
				continue;
			if ((con < 0) || (Catalog::gCostM[d] < Catalog::gCostM[con]))
				con = d;
		}
	}
	if ((con < 0) || !Builder::gHomeSet) {
		gEtaConOwed = -1.f;
		return 0;
	}
	const float bpc = Catalog::gBuildPower[con];
	const float spd = (Catalog::gSpeed[con] > 1.f) ? Catalog::gSpeed[con] : 1.f;
	// THE WORK THE PLAN BUYS BEFORE ITS TARGET, best first: averaged over every open ask, 20,000 m of plants and labs it
	// would not reach for minutes diluted the walks of the extractors it ranked first, two hands read as enough, and
	// the commander took every extractor until minute 10 (Glacier 12-15: 3 extractors to the release's 11)
	const float budget = (gPnEtaMin < ETA_BIG) ? gPnBuildM * gPnEtaMin : -1.f;
	float nanoH = 0.f, bodies = 0.f, bodyBP = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint oi = 0; oi < own.length(); ++oi) {
		const int d = own[oi];
		if ((gOwnCount[d] <= 0) || (Catalog::gBuildPower[d] <= 0.f))
			continue;
		if (Catalog::gMobile[d]) {
			if (!Catalog::gBuilder[d])
				continue;
			bodies += float(gOwnCount[d]);
			bodyBP += float(gOwnCount[d]) * Catalog::gBuildPower[d] / bpc;
		} else if (Catalog::gBuildsList[d].length() == 0) {
			nanoH += float(gOwnCount[d]) * Catalog::gBuildPower[d] / bpc;   // a nano turret: lathe, no walk
		}
	}
	// THE WORK GOES AS FAST AS ITS SLOWER INPUT: metal the energy cannot carry keeps no hand busy. Sized on metal alone,
	// 108 m/s on an energy-bound base asked 72 hands, the lab gave half its output to constructors, and 42 frames
	// stood open on 25 hands while the bank held 3,000 metal (Carrot 12-14, minute 11; his 12-13: metal, energy and
	// build power are worth nothing apart)
	// ...THE ENERGY THE HANDS WOULD HAVE, not what the lab leaves: a hand is made instead of army, so sized on the
	// line's leftover the lab making army read every hand unneeded and made army for three minutes after its
	// first constructor (Carrot 12-14: 3-6 extractors at minute 5 to the release's 8-13). Their share, as metal.
	float eB = gPnBuildE;
	const float eShare = (Eco::EInc() - ConvKeptE() - UpkeepDrainE()) * (1.f - Brain::TargetShare(Brain::ARMY));
	if (eShare > eB)
		eB = eShare;
	// EACH HEAD OF THE PLAN IS DUE WHEN ITS METAL IS: averaged over the whole window, the extractors at its head were
	// spread over 870 s of plants and converters, 0-3 hands read as enough, and each open spot waited minutes for a
	// hand while it pays its own price in 25 s (Great Divide 12-17: 4 extractors at minute 6 to BARb's 7; 2.5 short of
	// v0.5.28 at minute 5 over 18 games). The hands owed are the most any head of the list needs to finish when its
	// metal and energy arrive, and no head finishes sooner than its longest single job.
	float lathe = 0.f, latheN = 0.f, walk = 0.f, m = 0.f, e = 0.f, longest = 0.f;
	float need = 0.f, needL = 0.f, needW = 0.f, rate = gPnBuildM, needAvg = 0.f, genE = 0.f, genM = 0.f, genRaw = 0.f;
	array<AIFloat3> seen;
	CCircuitDef@ conDef = Catalog::Def(con);
	float latheA = 0.f, latheNA = 0.f, walkA = 0.f, needA = 0.f, needWA = 0.f;
	gPnAdvDefs.resize(0);
	for (uint i = 0; i < gPnOrd.length(); ++i) {
		if ((budget > 0.f) && (m >= budget))
			break;
		PnProj@ p = gPnOrd[i];
		if (p.gone)
			continue;
		const int d = int(p.w.def.id);
		float left = 1.f;
		if (p.t !is null) {
			if (p.t.IsDead())
				continue;
			left = 1.f - Requests::Progress(p.t);
		}
		if (left <= 0.f)
			continue;
		const float ours = ((p.w.kind == WK_MEX) && (p.w.spotId >= 0) && (p.t is null)) ? PnOweShare(p.w.spotId, p.w.pos) : 1.f;
		const float li = Catalog::gBuildTime[d] * left * ours / bpc;
		// A HAND OUT AT ONE SITE WALKS TO THE NEXT FROM THERE, not from home again: each of 86 open jobs charged its own
		// walk from the base, the walks read 8,500 hand-seconds against 2,500 of lathe, 31-35 walking hands were owed on
		// 37 m/s, the lab gave 64% of its time to constructors and a second and third lab went up at minute 4 for the
		// army it no longer made; from minute 6 the seats drew 2-3x their income (4v4 Comet 12-25, v0.5.28 at 13 a seat)
		float wd = Builder::gHomePos.distance2D(p.w.pos);
		for (uint si = 0; si < seen.length(); ++si) {
			const float sd = seen[si].distance2D(p.w.pos);
			if (sd < wd)
				wd = sd;
		}
		seen.insertLast(p.w.pos);
		const float wi = ours * wd / spd;
		// A TURRET BUILDS ONLY WHAT STANDS IN ITS REACH: taken off the whole list, 35 hands of turrets at home covered the
		// field extractors and generators across the plate and the plan asked 16 hands to v0.5.28's 60-100 (Full Metal
		// Plate 12-19, minute 9)
		bool inReach = false;
		if (nanoH > 0.f) {
			NanoNear(p.w.pos, NanoMaxReach());
			for (uint q = 0; (q < gNanoGrid.hit.length()) && !inReach; ++q) {
				const uint ni = uint(gNanoGrid.hit[q]);
				inReach = (ni < gOwnNanoPos.length()) && (ni < gOwnNanoReach.length())
						&& (gOwnNanoPos[ni].distance2D(p.w.pos) <= gOwnNanoReach[ni]);
			}
		}
		if (inReach)
			latheN += li;
		lathe += li;
		walk += wi;
		if ((conDef !is null) && !conDef.CanBuild(p.w.def)) {
			if (inReach)
				latheNA += li;
			latheA += li;
			walkA += wi;
			if (gPnAdvDefs.find(d) < 0)
				gPnAdvDefs.insertLast(d);
		}
		m += Catalog::gCostM[d] * left * ours;
		e += Catalog::gCostE[d] * left * ours;
		// ...AND THE GENERATORS AHEAD IN THE LIST FEED THE ONES BEHIND, half their output over the window as each comes up
		// partway through it (the ladder's own rule): held at today's income, 33,000 E owed on 30 E/s read five hands
		// as enough while one wind is up in seconds (Full Metal Plate 12-18: 4-8 constructors to v0.5.28's 10-14)
		if (Catalog::gMakeE[d] > 0.f)
			genE += Catalog::gMakeE[d] * left;
		const float eF = eB + 0.5f * genE;
		// ...THE EXTRACTORS AHEAD FEED THEM TOO: held at today's income, 6.6 m/s read 3-4 hands as enough for 15 open
		// spots at minute 2.6, and the release stood 23 extractors at minute 4 to our 14 (Comet 4v4 12-22)
		// ...AS MUCH OF EACH AS WE EXPECT TO COLLECT: every open spot fed at full, their half's too, the hands were sized
		// on 60-85 m/s a seat against the 35-40 that came in; 69 constructors to v0.5.28's 54 at minute 8, 4,000 more
		// metal in build power, and it banked 5,300 while we stood stalled (Comet 4v4 12-25)
		if (p.w.kind == WK_MEX) {
			const float g = SpotM() * left * ours * (1.f - Brain::TargetShare(Brain::ARMY));
			genRaw += g;
			genM += g * (OnMap(p.w.pos) ? StreamSurvival(p.w.pos) : 1.f);
		}
		// ...AT THE CREW IT HOLDS: one hand's time on the plan's longest job stretched the whole list to 840-900 s while its
		// metal came in 130-150 s, and 9-27 hands read as owed against 47-186 by the metal (Full Metal Plate 12-19)
		const float lc = Catalog::gBuildTime[d] * left / ((p.crew > bpc) ? p.crew : bpc);
		if (lc + wi > longest)
			longest = lc + wi;
		if (m <= 1.f)
			continue;
		float r = gPnBuildM + 0.5f * genM;
		if ((e > 1.f) && (eF * m / e < r))
			r = eF * m / e;
		if (r <= 0.f)
			continue;
		float nl = r * latheN / m - nanoH;
		if (nl < 0.f)
			nl = 0.f;
		needAvg = nl + r * (lathe - latheN + walk) / m;
		float tk = m / r;
		if (longest > tk)
			tk = longest;
		nl = latheN / tk - nanoH;
		if (nl < 0.f)
			nl = 0.f;
		nl += (lathe - latheN) / tk;
		const float nw = walk / tk;
		if (nl + nw > need) {
			need = nl + nw;
			needL = nl;
			needW = nw;
			rate = r;
		}
		float nlA = latheNA / tk - nanoH;
		if (nlA < 0.f)
			nlA = 0.f;
		nlA += (latheA - latheNA) / tk;
		if (nlA + walkA / tk > needA) {
			needA = nlA + walkA / tk;
			needWA = walkA / tk;
		}
	}
	if (m <= 1.f) {
		gEtaConOwed = 0.f;
		return 0;
	}
	gPnConNeedH = need;
	float have = 0.f;
	if ((bodies > 0.f) && (need > 0.f)) {
		const float wf = needW / need;
		have = bodies * wf + bodyBP * (1.f - wf);
	}
	gPnConHaveH = have;
	gEtaConOwed = (need > have) ? ((need - have) * bpc) : 0.f;
	float bodiesA = 0.f, bodyBPA = 0.f;
	if (needA > 0.f) {
		for (uint oi = 0; oi < own.length(); ++oi) {
			const int d = own[oi];
			if ((gOwnCount[d] <= 0) || !Catalog::gMobile[d] || !Catalog::gBuilder[d] || (Catalog::gBuildPower[d] <= 0.f) || !PnAdvHand(d))
				continue;
			bodiesA += float(gOwnCount[d]);
			bodyBPA += float(gOwnCount[d]) * Catalog::gBuildPower[d] / bpc;
		}
	}
	const float wfA = (needA > 0.f) ? (needWA / needA) : 0.f;
	gPnConAdvHeld = bodiesA;
	gPnConAdvNeedH = needA;
	gPnConAdvHaveH = bodiesA * wfA + bodyBPA * (1.f - wfA);
	{
		const int gapA = int(needA - gPnConAdvHaveH + 0.999f);
		gPnConAdvVal = (gapA > 0) ? gapA : 0;
	}
	if (ai.frame >= gPnConDbgAt) {
		gPnConDbgAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: pn-consdbg t=" + ai.teamId + " budget=" + int(budget) + " rate=" + formatFloat(rate, "", 0, 1) + " m=" + int(m) + " e=" + int(e)
				+ " lathe=" + int(lathe) + " latheN=" + int(latheN) + " walk=" + int(walk) + " n=" + gPn.length() + " needL=" + formatFloat(needL, "", 0, 2)
				+ " needW=" + formatFloat(needW, "", 0, 2) + " nanoH=" + formatFloat(nanoH, "", 0, 1) + " bodies=" + int(bodies)
				+ " bodyBP=" + formatFloat(bodyBP, "", 0, 1) + " have=" + formatFloat(have, "", 0, 2) + " avg=" + formatFloat(needAvg, "", 0, 2) + " longest=" + int(longest)
				+ " genM=" + formatFloat(genM, "", 0, 1) + " genRaw=" + formatFloat(genRaw, "", 0, 1) + " buildM=" + formatFloat(gPnBuildM, "", 0, 1)
				+ " advNeed=" + formatFloat(needA, "", 0, 2) + " advHave=" + formatFloat(gPnConAdvHaveH, "", 0, 2) + " advBodies=" + int(bodiesA)
				+ " advGap=" + gPnConAdvVal);
	}
	const int gap = int(need - have + 0.999f);
	gPnConVal = (gap > 0) ? gap : 0;
	return gPnConVal;
}

// A HAND ON A LAB MAKING OWED CONSTRUCTORS brings every one of them forward: with b more lathe on a lab of L, each comes
// b/L of its time sooner and the queue behind it moves up too, so g owed hands gain bpc*(g+1)/2 * b/L hand-seconds for
// each second of b, against b building direct. No plan job offered it, and v0.5.28's first lab made 10-13
// constructors by minute 5 with its commander on it, ours 1-5 (Full Metal Plate 12-18: 798 metal of units from its
// commander, 59 from ours). Returns the lab and that ratio net of the walk; null when none is making an owed hand.
CCircuitUnit@ PnAssistLab(CCircuitUnit@ unit, float &out ratio, float &out durS)
{
	ratio = 0.f;
	durS = 0.f;
	const int g = PnConsNeed();
	if ((g <= 0) || (unit is null))
		return null;
	const float myBP = Catalog::gBuildPower[int(unit.circuitDef.id)];
	const float spd = Catalog::gSpeed[int(unit.circuitDef.id)];
	if ((myBP <= 0.f) || (spd <= 1.f))
		return null;
	const AIFloat3 at = unit.GetPos(ai.frame);
	CCircuitUnit@ best = null;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const int fd = int(f.circuitDef.id);
		const array<int>@ pr = Catalog::BuildsOf(fd);
		int con = -1;
		for (uint q = 0; q < pr.length(); ++q) {
			const int d = pr[q];
			if (Catalog::gMobile[d] && Catalog::gBuilder[d] && (Catalog::gBuildPower[d] > 0.f) && (f.CountQueued(Catalog::Def(d)) > 0)
					&& !Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask)) {
				con = d;
				break;
			}
		}
		if (con < 0)
			continue;
		float lathe = Catalog::gBuildPower[fd];
		for (uint i = 0; i < gGuardBId.length(); ++i) {
			if ((gGuardBId[i] == f.id) && (gGuardUId[i] != unit.id) && (gGuardUnit[i] !is null) && (gGuardUnit[i].circuitDef !is null))
				lathe += Catalog::gBuildPower[int(gGuardUnit[i].circuitDef.id)];
		}
		if (lathe <= 0.f)
			continue;
		const float dur = float(g) * Catalog::gBuildTime[con] / (lathe + myBP);
		const float walk = at.distance2D(f.GetPos(ai.frame)) / spd;
		const float r = Catalog::gBuildPower[con] * float(g + 1) / (2.f * lathe) * dur / (dur + walk) * PnLabFedShare(con, myBP);
		if (r > ratio) {
			ratio = r;
			durS = dur;
			@best = f;
		}
	}
	return best;
}

// A HAND ON A LAB MAKING ARMY MOVES METAL TO THE ARMY: short of metal, the game pays every builder in proportion to
// what it asks, so the army's part of the income is its labs' part of the lathe. With the army's flow under its share
// of income, a hand there is worth the share of the shortfall its lathe draws, on the army row's scale; a start
// elsewhere asks for more of the same metal. (Test mode's army seats: 7 of 56 m/s reached the army at minute 10 on a
// 0.52 share, the constructors asking 53-110 on 27-32.)
CCircuitUnit@ PnAssistArmy(CCircuitUnit@ unit, float &out worth, float &out durS)
{
	worth = 0.f;
	durS = 0.f;
	if ((unit is null) || !TtOnly() || TeamTechIsSeat() || (gPnArmyNeed <= 0.f))
		return null;
	const float shortM = gPnArmyNeed - Brain::ArmyFlow();
	const float myBP = Catalog::gBuildPower[int(unit.circuitDef.id)];
	const float spd = Catalog::gSpeed[int(unit.circuitDef.id)];
	if ((shortM <= 0.f) || (myBP <= 0.f) || (spd <= 1.f))
		return null;
	const float lk = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float dur = (lk > 1.f) ? lk : 30.f;
	const AIFloat3 at = unit.GetPos(ai.frame);
	CCircuitUnit@ best = null;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null) || !LineWorkingArmy(f))
			continue;
		const int d = PnBestFighter(int(f.circuitDef.id));
		if ((d < 0) || (Catalog::gBuildTime[d] <= 1.f))
			continue;
		const float dM = myBP * Catalog::gCostM[d] / Catalog::gBuildTime[d];
		const float walk = at.distance2D(f.GetPos(ai.frame)) / spd;
		const float w = PN_MULT_MAX * ((dM < shortM) ? dM : shortM) / gPnArmyNeed * dur / (dur + walk);
		if (w > worth) {
			worth = w;
			durS = dur;
			@best = f;
		}
	}
	return best;
}

// ...AND ONLY AS FAR AS THE INCOME FEEDS IT: a hand on the lab draws the constructor's metal and energy at its own
// power, and what the slack cannot pay makes nothing sooner, while the commander's own start was charged the same
// shortage as a wait (PnScoreRaw's queue).
float PnLabFedShare(int con, float myBP)
{
	const float bt = Catalog::gBuildTime[con];
	if ((bt <= 0.f) || (myBP <= 0.f))
		return 1.f;
	const float look = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float lk = (look > 1.f) ? look : 30.f;
	float f = 1.f;
	const float dM = myBP * Catalog::gCostM[con] / bt;
	const float dE = myBP * Catalog::gCostE[con] / bt;
	const float slackM = Eco::MInc() + Eco::MCur() / lk - MPullSmooth();
	const float slackE = Eco::EInc() - ConvKeptE() + Eco::ECur() / lk - EPullSmooth();
	if ((dM > 0.f) && (slackM / dM < f))
		f = slackM / dM;
	if ((dE > 0.f) && (slackE / dE < f))
		f = slackE / dE;
	return (f > 0.f) ? f : 0.f;
}

// A TURRET BESIDE A LAB MAKING OWED CONSTRUCTORS lathes every one of them: with b on a lab of L each takes bt/(L+b) for
// bt/L, so the i-th of those still owed when it stands comes i times that sooner. In hand-seconds gained for each one its
// builder spends, as a hand on the lab is read (PnAssistLab). Unpriced, the first turret stood at minute 6.1 to BARb's
// 4.3 with the metal bank 78% full, the lab alone, and 60% of BARb's army on the same metal spent (Comet 4v4, 64 seats).
int gPnNanoHandsLogAt = 0;
float PnNanoHandsRatio(const Want@ w, float myBP, float waitS)
{
	const int g = PnConsNeed();
	const int nd = int(w.def.id);
	const float b = Catalog::gBuildPower[nd];
	if ((g <= 0) || (myBP <= 0.f) || (b <= 0.f))
		return 0.f;
	const float reach = Catalog::gBuildDist[nd];
	float best = 0.f;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null) || (f.GetPos(ai.frame).distance2D(w.pos) > reach + 64.f))
			continue;
		const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
		int con = -1;
		for (uint q = 0; q < pr.length(); ++q) {
			const int d = pr[q];
			if (Catalog::gAvailable[d] && Catalog::gMobile[d] && Catalog::gBuilder[d] && (Catalog::gBuildPower[d] > 0.f)
					&& !Catalog::Def(d).IsRoleAny(Unit::Role::COMM.mask) && ((con < 0) || (Catalog::gCostM[d] < Catalog::gCostM[con])))
				con = d;
		}
		// A LAB STANDING IDLE IS SPED UP BY NOTHING: a bot lab idle for minutes with 12 owed priced a turret at 3.4-10, and
		// the only hand at the advanced lab's fresh frame left it for that
		if ((con < 0) || (Brain::PlantIdleS(f.id) > 0))
			continue;
		float lathe = Brain::LineBuildPower(f);
		for (uint i = 0; i < gGuardBId.length(); ++i) {
			if ((gGuardBId[i] == f.id) && (gGuardUnit[i] !is null) && (gGuardUnit[i].circuitDef !is null))
				lathe += Catalog::gBuildPower[int(gGuardUnit[i].circuitDef.id)];
		}
		const float bt = Catalog::gBuildTime[con];
		if ((lathe <= 0.f) || (bt <= 1.f))
			continue;
		const float gl = float(g) - waitS * lathe / bt;
		if (gl <= 0.f)
			continue;
		const float saved = Catalog::gBuildPower[con] * (bt / lathe - bt / (lathe + b)) * gl * (gl + 1.f) * 0.5f;
		const float spent = Catalog::gBuildTime[nd] + myBP * waitS;
		const float fed = PnLabFedShare(con, b);
		const float r = (spent > 0.f) ? (saved / spent * fed) : 0.f;
		if (r > best)
			best = r;
		if ((r > 0.f) && (ai.frame >= gPnNanoHandsLogAt)) {
			gPnNanoHandsLogAt = ai.frame + 10 * SECOND;
			AiLog(Factory::T() + "apex: pn-nanohands t=" + ai.teamId + " " + f.circuitDef.GetName() + " owed=" + g + " left=" + formatFloat(gl, "", 0, 1)
				+ " lathe=" + int(lathe) + " b=" + int(b) + " wait=" + int(waitS) + " saved=" + int(saved) + " spent=" + int(spent)
				+ " fed=" + formatFloat(fed, "", 0, 2) + " ratio=" + formatFloat(r, "", 0, 2)
				+ " worth=" + formatFloat(r * PnBuildShare() * gPnRunSv, "", 0, 2) + " mCur=" + int(Eco::MCur()) + " eCur=" + int(Eco::ECur()));
		}
	}
	return best;
}

int gPnAssistN = 0, gPnAssistLogAt = 0;
// A HAND MADE SOONER BUILDS ONLY ITS BUILDING SHARE OF THE PLAN'S SECONDS, and that work is worth what the running work
// is worth: read as building all the time against a flat 1, the lab outbid every job the commander had and he stood on
// it from minute 2 to 6 while v0.5.28's claimed forward (4v4 Comet 12-19: 82% of planner hand time was walking).
float gPnWalkS = 0.f, gPnBuildS = 0.f, gPnAssistW = 0.f, gPnAssistS = 0.f;
float PnBuildShare()
{
	const float t = gPnWalkS + gPnBuildS;
	return (t > 1.f) ? (gPnBuildS / t) : 1.f;
}
IUnitTask@ PnGiveAssist(CCircuitUnit@ unit, CCircuitUnit@ lab, float ratio, float durS)
{
	@gAssistTarget = lab;
	gAssistTargetId = lab.id;
	gAssistGuardS = int(durS) + 1;
	Want@ aw = Want();
	aw.kind = WK_ASSIST;
	aw.pos = lab.GetPos(ai.frame);
	aw.spotId = int(lab.id);
	IUnitTask@ t = ExecuteWant(unit, aw);
	if (t !is null) {
		++gPnAssistN;
		if (ai.frame >= gPnAssistLogAt) {
			gPnAssistLogAt = ai.frame + 10 * SECOND;
			AiLog(Factory::T() + "apex: pn-assist t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
				+ " -> " + lab.circuitDef.GetName() + " ratio=" + formatFloat(ratio, "", 0, 2) + " dur=" + int(durS)
				+ " owed=" + gPnConVal + " n=" + gPnAssistN + " worth=" + formatFloat(gPnAssistW, "", 0, 2) + " vs=" + formatFloat(gPnAssistS, "", 0, 2) + " buildShare=" + formatFloat(PnBuildShare(), "", 0, 2));
		}
	}
	return t;
}

// An extractor or upgrade project is found by its spot, not by a walk over the list: every census offers every spot
// again, and the walk was the planner's busiest line (1.4M runs in five minutes of a 14-minute game).
array<array<PnProj@>> gPnBySpot;   // a spot can carry one project per extractor def (plain and armoured)
PnProj@ PnSpotFind(Want@ w)
{
	const int k = PnSpotKey(w);
	if ((k < 0) || (uint(k) >= gPnBySpot.length()))
		return null;
	array<PnProj@>@ l = gPnBySpot[k];
	for (uint j = 0; j < l.length(); ++j) {
		if (!l[j].gone && BlSame(l[j].w, w))
			return l[j];
	}
	return null;
}

int PnSpotKey(Want@ w)
{
	if ((w.spotId < 0) || ((w.kind != WK_MEX) && (w.kind != WK_MEXUP)))
		return -1;
	return w.spotId * 2 + ((w.kind == WK_MEXUP) ? 1 : 0);
}

void PnSpotSet(PnProj@ p)
{
	const int k = PnSpotKey(p.w);
	if (k < 0)
		return;
	if (uint(k) >= gPnBySpot.length())
		gPnBySpot.resize(k + 1);
	array<PnProj@>@ l = gPnBySpot[k];
	for (uint j = 0; j < l.length(); ) {
		if (l[j].gone)
			l.removeAt(j);
		else
			++j;
	}
	l.insertLast(p);
}

void PnDrop(uint i)
{
	gPn[i].gone = true;
	gPn.removeAt(i);
}

int PnFind(Want@ w)
{
	if (PnSpotKey(w) >= 0) {
		PnProj@ p = PnSpotFind(w);
		return (p is null) ? -1 : gPn.findByRef(p);
	}
	for (uint i = 0; i < gPn.length(); ++i) {
		if (BlSame(gPn[i].w, w))
			return int(i);
	}
	return -1;
}

// A GUN KEEPS NOTHING UNTIL SOMETHING CAN REACH IT (his 12-21: solar, extractor, light tower, extractor, light tower,
// then the lab, with their lab not yet up; our team 70 income at minute 4 to their 85). Their first armed unit reaches
// this site once their commander raises a plant, builds the quickest unit and walks it here; a gun started earlier than
// that less its own build holds metal idle that the economy could compound, so it is worth the share of its standing
// time the slack does not cover. Guards were read as income from the moment they stood, and towers came before the lab
// in every game since 12-19. Their plant is taken to start no sooner than ours did, as they start where we do: read as a
// lab at the first second, the first raider was due at 50 s, while our first loss to them came at 2.4-4.0 minutes in
// all of 12 games.
float gPnFirstPlantS = -1.f;
float PnArriveFrom()
{
	const float now = float(ai.frame) / float(SECOND);
	if (gPnFirstPlantS < 0.f) {
		for (uint i = 0; i < gPn.length(); ++i)
			if ((gPn[i].w.kind == WK_PLANT) && (gPn[i].t !is null))
				gPnFirstPlantS = now;
		if (Factory::gFacUnits.length() > 0)
			gPnFirstPlantS = now;
	}
	return (gPnFirstPlantS >= 0.f) ? gPnFirstPlantS : now;
}
// HOW LONG THE COMMANDER HOLDS A SITE: while his work keeps him in reach of it -- the job he is on and the jobs
// queued for him there. 0 when he is out of reach
float PnComStayS(const AIFloat3& in pos)
{
	CCircuitUnit@ com = Builder::gComm;
	if ((gPnComDef <= 0) || (com is null) || (pos.distance2D(com.GetPos(ai.frame)) > Catalog::gMaxRange[gPnComDef]))
		return 0.f;
	const float bpC = (Catalog::gBuildPower[gPnComDef] > 1.f) ? Catalog::gBuildPower[gPnComDef] : 1.f;
	float stayS = 0.f;
	IUnitTask@ ct = com.task;
	CCircuitUnit@ fr = (ct !is null) ? ct.target : null;
	if ((fr !is null) && (fr.circuitDef !is null) && (ct.GetBuildPos().distance2D(pos) <= Catalog::gMaxRange[gPnComDef]))
		stayS += (1.f - Requests::Progress(ct)) * Catalog::gBuildTime[int(fr.circuitDef.id)] / bpC;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		if ((q.t is null) && (q.askUd == gPnComDef) && (q.w.def !is null) && (q.w.kind != WK_PROTECT)
				&& (q.w.pos.distance2D(pos) <= Catalog::gMaxRange[gPnComDef]))
			stayS += Catalog::gBuildTime[int(q.w.def.id)] / bpC;
	}
	return stayS;
}

float PnGuardOnTime(const Want@ w)
{
	PnArmFill();
	const float dM = PnFoeDistAt(w.pos);
	if ((dM < 0.f) || (gPnArmV[0].length() == 0))
		return 1.f;
	const float now = float(ai.frame) / float(SECOND);
	const float from = PnArriveFrom();
	float arrive = -1.f;
	for (uint e = 0; e < gPnArmV[0].length(); ++e) {
		if (gPnArmV[0][e] <= 0.f)
			continue;
		const float t = from + gPnArmLab[0][e] + gPnArmUnit[0][e] + dM / gPnArmV[0][e];
		if ((arrive < 0.f) || (t < arrive))
			arrive = t;
	}
	if (arrive < 0.f)
		return 1.f;
	// ...NOR WHILE THE COMMANDER STANDS THERE (his 12-21): the tower is due when he leaves
	const float stayS = PnComStayS(w.pos);
	if (now + stayS > arrive)
		arrive = now + stayS;
	float hc = 0.f;
	float bp = PnStartBP(int(w.def.id), hc);
	if (bp < 1.f)
		bp = 100.f;
	const float ready = gPnQueueS + Catalog::gBuildTime[int(w.def.id)] / bp;
	const float slack = arrive - now - ready;
	if (slack <= 0.f)
		return 1.f;
	return (slack >= ready) ? 0.f : (1.f - slack / ready);
}

// THE SITE THE MARKET CHOSE GETS THE GUN THAT HOLDS IT: every gun our hands can start, read on the kept-stream measure
// there, the best value kept; taken with the market's type, a light tower stood wherever a site was offered.
Want@ PnBestGunAt(Want@ w)
{
	const int d0 = int(w.def.id);
	w.keptM = PnGunKeptAt(d0, w.pos);
	if ((ProtClassOf(d0) != PROT_DEF) || (Catalog::gSurfT[d0] <= 0.01f))
		return w;
	const array<int>@ guns = PnLineGuns();
	Want@ best = null;
	for (uint gi = 0; gi < guns.length(); ++gi) {
		const int gd = guns[gi];
		float hc = 0.f;
		const float bp = PnStartBP(gd, hc);
		if (bp <= 0.f)
			continue;
		const float kept = (gd == d0) ? w.keptM : PnGunKeptAt(gd, w.pos);
		if (kept <= 0.f)
			continue;
		Want@ cg = WantCopy(w);
		@cg.def = Catalog::Def(gd);
		ValueOf(gd, kept, 0.f, bp, cg, false);
		cg.keptM = kept;
		if ((best is null) || (cg.value > best.value))
			@best = cg;
	}
	return (best is null) ? w : best;
}

// A project offered again keeps its place; an open one takes the newer price.
int gPnUnbuildN = 0;
int gPnUnbuildLogAt = 0;
void PnOffer(Want@ w, int src, int ud, int step)
{
	if ((w.def !is null) && !CanBuildEver(int(w.def.id))) {
		++gPnUnbuildN;
		if (ai.frame >= gPnUnbuildLogAt) {
			gPnUnbuildLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: unbuildable t=" + ai.teamId + " n=" + gPnUnbuildN + " last=" + w.def.GetName() + " src=" + src + " kind=" + w.kind);
		}
	}
	if ((w.kind == WK_PROTECT) && (w.keptM <= 0.f) && (w.def !is null))
		@w = PnBestGunAt(w);
	if ((w.kind == WK_PROTECT) && (w.def !is null)) {
		const float on = PnGuardOnTime(w);
		w.keptM *= on;
		w.gain *= on;
		w.value *= on;
	}
	PnProj@ found = null;
	if (PnSpotKey(w) >= 0) {
		@found = PnSpotFind(w);
	} else {
		const int fi = PnFind(w);
		if (fi >= 0)
			@found = gPn[fi];
	}
	if (found !is null) {
		PnProj@ p = found;
		p.seen = ai.frame;
		p.seenRound = gPnRound;
		if (p.t is null) {
			@p.w = w;
			p.askUd = ud;
			p.askStep = step;
		}
		return;
	}
	PnProj p;
	p.id = ++gPnSerial;
	@p.w = w;
	p.src = src;
	p.seen = ai.frame;
		p.seenRound = gPnRound;
	p.askUd = ud;
	p.askStep = step;
	p.born = gPnRound;
	gPn.insertLast(p);
	PnSpotSet(p);
}

// SPOTS BOUGHT AS A PAIR, extractor and gun: the gun is owed once the pair is under way (its extractor framed or
// standing, or the gun priced to go first) and until a gun covers the spot
array<int> gPairSpot;
array<AIFloat3> gPairPos;
array<bool> gPairGunFirst;
array<int> gPairAt;
void PnPairNote(int si, const AIFloat3& in pos, bool gunFirst)
{
	for (uint i = 0; i < gPairSpot.length(); ++i) {
		if (gPairSpot[i] == si) {
			gPairPos[i] = pos;
			gPairGunFirst[i] = gunFirst;
			gPairAt[i] = ai.frame;
			return;
		}
	}
	gPairSpot.insertLast(si);
	gPairPos.insertLast(pos);
	gPairGunFirst.insertLast(gunFirst);
	gPairAt.insertLast(ai.frame);
}
bool PnSpotHasOurMex(int si, const AIFloat3& in pos)
{
	const array<int>@ rows = MexRows();
	for (uint q = 0; q < rows.length(); ++q)
		if (gLPos[uint(rows[q])].distance2D(pos) < 64.f)
			return true;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ p = gPn[i];
		if ((p.w.kind == WK_MEX) && (p.w.spotId == si) && (p.t !is null) && !p.t.IsDead())
			return true;
	}
	return false;
}
array<AIFloat3> gPairOwed;
int gPairOwedFrame = -1;
int gPairLogAt = 0;
bool PnPairOwed(const AIFloat3& in at)
{
	const float r = Brain::LightTowerRange();
	const float cr = MexCoverR(r);
	if (gPairOwedFrame != ai.frame) {
		gPairOwedFrame = ai.frame;
		gPairOwed.resize(0);
		int nMex = 0, nGun = 0, nDrop = 0;
		for (uint i = 0; i < gPairSpot.length(); ) {
			if (MexHasCover(gPairPos[i], r)) {
				gPairSpot.removeAt(i); gPairPos.removeAt(i); gPairGunFirst.removeAt(i); gPairAt.removeAt(i);
				++nDrop;
				continue;
			}
			const bool mex = PnSpotHasOurMex(gPairSpot[i], gPairPos[i]);
			// a note the pricer stopped renewing with no extractor of ours there: the spot went to someone else or
			// stopped pricing as a pair
			if (!mex && (ai.frame - gPairAt[i] > 30 * SECOND)) {
				gPairSpot.removeAt(i); gPairPos.removeAt(i); gPairGunFirst.removeAt(i); gPairAt.removeAt(i);
				++nDrop;
				continue;
			}
			if (mex || gPairGunFirst[i]) {
				gPairOwed.insertLast(gPairPos[i]);
				if (mex)
					++nMex;
				else
					++nGun;
			}
			++i;
		}
		if (ai.frame >= gPairLogAt) {
			gPairLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: pn-pairowed t=" + ai.teamId + " notes=" + gPairSpot.length() + " owed=" + gPairOwed.length()
				+ " afterMex=" + nMex + " gunFirst=" + nGun + " dropped=" + nDrop);
		}
	}
	for (uint i = 0; i < gPairOwed.length(); ++i)
		if (gPairOwed[i].distance2D(at) < cr)
			return true;
	return false;
}

// THE DEFS THE PLAN STARTED, over the window a rebuy is discounted for: every generator stays on offer all game, and
// read as bought because offered, no wind or solar standing beside a fusion was ever priced to retire (12-18 1v1s:
// 13-22 free to go a minute, 0-2 priced; 70-90 standing past minute 25 against BARb's 21-26)
array<int> gPnStartAt;
void PnStarted(int d)
{
	if (gPnStartAt.length() <= uint(Catalog::gDefCount))
		gPnStartAt.resize(Catalog::gDefCount + 1);
	if ((d > 0) && (uint(d) < gPnStartAt.length()))
		gPnStartAt[d] = ai.frame + 1;
}
bool PnBuysDef(int d)
{
	if ((d <= 0) || (uint(d) >= gPnStartAt.length()) || (gPnStartAt[d] <= 0))
		return false;
	return float(ai.frame - gPnStartAt[d]) < ai.GetTunable("apex_replant_window_s", TUNE_REPLANT_WINDOW_S) * float(SECOND);
}

float gPnHandsBP = 0.f;

// THE CREW THE BASE DEDICATES to a project, decided before it is priced and then sent: as many hands as the metal and
// energy left to it keep busy (bank first, then the build income), never more than our hands, never under the one that
// starts it. Its time in the plan is lathed by this crew, not by what past builds happened to get. Started projects
// are served by their worth on the base's scale, best first, each taking its spend out of what is left (in start order the T2
// lab, opened behind a pile of cheap work, got one hand of a 150-590 crew), so the base never commits
// more hands than its income feeds; an open project is priced on what the started ones leave.
float gCrBankM = 0.f, gCrBankE = 0.f, gCrFeedM = 0.f, gCrFeedE = 0.f, gCrHandsLeft = 0.f;
float PnPlanBP(PnProj@ p, bool take)
{
	const int d = int(p.w.def.id);
	float cm = 0.f;
	const float one = PnStartBP(d, cm);
	if (one <= 0.f)
		return 0.f;
	float left = 1.f;
	if ((p.t !is null) && !p.t.IsDead())
		left = 1.f - Requests::Progress(p.t);
	if (left <= 0.f)
		return 0.f;
	const float bt = Catalog::gBuildTime[d] * left;
	const float cM = Catalog::gCostM[d] * left;
	const float cE = Catalog::gCostE[d] * left;
	const float useM = (gCrBankM < cM) ? gCrBankM : cM;
	const float useE = (gCrBankE < cE) ? gCrBankE : cE;
	float t = 0.f;
	if (cM - useM > 0.f)
		t = (gCrFeedM > 0.01f) ? ((cM - useM) / gCrFeedM) : 1e6f;
	if ((cE - useE > 0.f) && (((gCrFeedE > 0.01f) ? ((cE - useE) / gCrFeedE) : 1e6f) > t))
		t = (gCrFeedE > 0.01f) ? ((cE - useE) / gCrFeedE) : 1e6f;
	float bp = (t > 0.f) ? (bt / t) : gPnHandsBP;
	if (bp > gPnHandsBP)
		bp = gPnHandsBP;
	// NO MORE HANDS THAN ARRIVE BEFORE IT IS DONE: a hand reaches a site a start latency after its order, so lathe past
	// the build time over that latency finishes the work before the hand does (a banked bill read every hand we own as
	// the crew of a 155-metal solar, and twenty constructors walked to a few cheap builds while the bank overflowed).
	const float arrive = Requests::StartLatencyS();
	if ((arrive > 1.f) && (bp > bt / arrive))
		bp = bt / arrive;
	if (bp < one)
		bp = one;
	if (take) {
		// A FRAME DRAWS THROUGH THE HANDS ON IT: the better-ranked frames took theirs first, and what a frame books past
		// its own turrets and the hands still free is drawn by nobody. Booked at every hand we own, 66 open frames
		// spoke for 296,000 E while the engine spilled 2,100 E/s, and the anti-nuke read as unpaid (Carrot 12-17)
		const float ring = PnRingBP(p);
		float lathe = gCrHandsLeft + ring;
		if (lathe > bp)
			lathe = bp;
		if (lathe - ring > 0.f)
			gCrHandsLeft -= lathe - ring;
		const float k = (bp > 0.f) ? (lathe / bp) : 0.f;
		gCrBankM -= useM * k;
		gCrBankE -= useE * k;
		const float sec = (bt > 0.f) ? (bt / bp) : 1.f;
		gCrFeedM -= k * (cM - useM) / sec;
		gCrFeedE -= k * (cE - useE) / sec;
		if (gCrFeedM < 0.f)
			gCrFeedM = 0.f;
		if (gCrFeedE < 0.f)
			gCrFeedE = 0.f;
	}
	return bp;
}

float gPnRunSv = 0.f;
// THE METAL FEED THE RUNNING FRAMES LEAVE, after their crews are served in rank order: a new frame draws on this and
// nothing more. Priced on the whole feed, a start read fully fed where a helper on the open frame was refused as unfed,
// so with metal short a second upgrade went up beside the first and 20 nano frames opened beside two others (his 12-16
// BARb watch)
float gPnFeedLeftM = 0.f, gPnFeedLeftE = 0.f, gPnBankLeftM = 0.f, gPnBankLeftE = 0.f;
float PnFedShare(float cost, float sec, float feed, float bank)
{
	if (cost <= 0.f)
		return 1.f;
	const float have = ((feed > 0.f) ? feed : 0.f) * sec + ((bank > 0.f) ? bank : 0.f);
	return (have >= cost) ? 1.f : (have / cost);
}
// THE ENGINE PAYS A BUILDER'S STEP WHENEVER THE POOL HOLDS IT, so a small draw is fed ahead of the larger ones, not after
// every frame ranked above it: what a start can draw on is the income less the running draws no larger than its own.
// Read on the feed the ranked frames leave, a converter's one metal was unfed (0.00) with 190 E/s spare and scored 0.33
// under an extractor's 0.56; 14 converters stood by minute 10 where the same build with the planner off stood 53 and
// led both opponents (4v4 Comet 12-25).
array<float> gPnRunDrawM;
array<float> gPnRunDrawE;
float gPnRunBP = 0.f, gPnRunESum = 0.f;
int gPnNanoFedLogAt = 0;
float PnFedBySize(float cost, float sec, float income, const array<float>@ draws, float bank)
{
	if (cost <= 0.f)
		return 1.f;
	if (sec <= 0.f)
		return 0.f;
	const float r = cost / sec;
	float left = income;
	int big = 0;
	for (uint k = 0; k < draws.length(); ++k) {
		if (draws[k] <= r)
			left -= draws[k];
		else
			++big;
	}
	// ...AND THE LARGER DRAWS ARE FED BESIDE IT, NOT AFTER IT: what the smaller ones leave is shared with every running
	// draw larger than its own. Read as all its own, an advanced solar was fully fed with 19 frames open on 40 metal a
	// second and 3,000-5,000 owed; each seat ran 13-21 frames through minutes 12-16 and stalled on metal for twice
	// v0.5.29's time, 3 advanced extractors started to 77 solars (4v4 Comet, 12-28)
	float mine = ((left > 0.f) ? left : 0.f) / float(big + 1);
	if (mine > r)
		mine = r;
	const float have = mine * sec + ((bank > 0.f) ? bank : 0.f);
	return (have >= cost) ? 1.f : (have / cost);
}
// A START IS FED AS IT WILL BE SERVED ONCE IT STANDS: crews are served best first, so what an open project can draw
// on is what the running frames ranked above it leave, not what all of them leave.
array<float> gPnLvSv, gPnLvFM, gPnLvFE, gPnLvBM, gPnLvBE;
float gLvFM = 0.f, gLvFE = 0.f, gLvBM = 0.f, gLvBE = 0.f;
void PnLeftAt(float sv)
{
	gLvFM = gPnBuildM; gLvFE = gPnBuildE; gLvBM = Eco::MCur(); gLvBE = Eco::ECur();
	for (uint k = 0; (k < gPnLvSv.length()) && (gPnLvSv[k] >= sv); ++k) {
		gLvFM = gPnLvFM[k]; gLvFE = gPnLvFE[k]; gLvBM = gPnLvBM[k]; gLvBE = gPnLvBE[k];
	}
}
float PnFedM(int d, float sec, float sv)
{
	PnLeftAt(sv);
	const float a = PnFedShare(Catalog::gCostM[d], sec, gLvFM, gLvBM);
	const float s = PnFedBySize(Catalog::gCostM[d], sec, gPnBuildM, gPnRunDrawM, gPnBankLeftM);
	return (a > s) ? a : s;
}
float PnFedE(int d, float sec, float sv)
{
	PnLeftAt(sv);
	const float a = PnFedShare(Catalog::gCostE[d], sec, gLvFE, gLvBE);
	const float s = PnFedBySize(Catalog::gCostE[d], sec, gPnBuildE, gPnRunDrawE, gPnBankLeftE);
	return (a > s) ? a : s;
}
// A start is fed by the share of its bill the left feed and bank cover over its build, metal and energy alike (an
// extractor's 500 E opened beside another on one solar's income, and both stood a minute: his 12-16 BARb watch); the
// rest is worth only what it adds over the running work it takes from, as a helper past the crew the feed carries is
float PnStartFed(PnProj@ p, float myBP, float s)
{
	const int d = int(p.w.def.id);
	if ((s <= 0.f) || (myBP <= 0.f))
		return s;
	// the gun of a pair already bought: its bill was counted when the pair won its start (his 12-16: a tower straight
	// after the extractor; 64% of our unguarded extractors got none within a minute, BARb's 39%)
	if ((p.w.kind == WK_PROTECT) && PnPairOwed(p.w.pos))
		return s;
	const float sec = Catalog::BuildSecondsAt(d, myBP);
	if (sec <= 0.1f)
		return s;
	float fM = PnFedM(d, sec, p.sv);
	float fE = PnFedE(d, sec, p.sv);
	// A GENERATOR'S METAL IS FED PER ENERGY DELIVERED, not per frame: the same energy raised the dearer way is as many
	// small frames, each read fed on its own. Four basic solars (620 metal, 80 E) each read 1.00 where one advanced
	// solar (370 metal, 80 E) read 0.00: 7.7 advanced solars stood at minute 16 to v0.5.29's 19.4 and 20.3 with the
	// planner off, 0.6 to 6.2 at minute 8 (4v4 Comet, 16 games an arm, 12-28; his watch the same day)
	if ((fM < 1.f) && (Catalog::gMakeE[d] > 0.f) && (Catalog::gCostM[d] > 0.f)) {
		const float perE = Catalog::gCostM[d] / Catalog::gMakeE[d];
		for (uint g = 0; g < gBuildGenD.length(); ++g) {
			const int o = gBuildGenD[g];
			if ((o == d) || (Catalog::gMakeE[o] <= 0.f) || (Catalog::gCostM[o] < perE * Catalog::gMakeE[o]))
				continue;
			const float oSec = Catalog::BuildSecondsAt(o, myBP);
			const float oM = (oSec > 0.1f) ? PnFedM(o, oSec, p.sv) : 0.f;
			if (oM > fM)
				fM = oM;
		}
	}
	// THE WAIT THE HAND WOULD BE CHARGED FOR STAYING IS CHARGED FOR STARTING: read on PnFedE alone, the commander started a
	// vehicle lab at 2.40 and left it at 4% seconds later on a stay of 0.35, the frame died and the next lab was another
	// type (Isthmus 12-27, game 7; the advanced labs left at 1-3% on Comet)
	if (Catalog::gCostE[d] > 0.f) {
		const float onS = EnergyShareSec(d, sec, PnENet(), myBP, Catalog::gCostE[d]);
		if ((onS > sec) && (sec / onS < fE))
			fE = sec / onS;
	}
	// A GENERATOR REPAYS ITS OWN ENERGY BILL to the running work it draws from: what it makes over the horizon after
	// it stands covers the bill the left feed does not, as the market prices a generator's bill at the conversion floor
	// and never at the stall premium. Read as unfed, an advanced solar's 5,000 E never started while energy was short
	// and the basic solar, needing none, did: 159 basic to 17 advanced in minutes 8-20 over 20 games; BARb 16% basic
	const float mkE = Catalog::gMakeE[d];
	if ((mkE > 0.f) && (fE < 1.f) && (Catalog::gCostE[d] > 0.f)) {
		const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
		const float h = (hRaw > 1.f) ? hRaw : 900.f;
		const float back = mkE * ((h > sec) ? (h - sec) : 0.f) / Catalog::gCostE[d];
		fE = (fE + back >= 1.f) ? 1.f : (fE + back);
	}
	// A NANO DRAWS FOR AS LONG AS IT STANDS: its lathe spends energy at the running work's rate per build power, and
	// only the feed that work leaves can pay it. Read on its own frame's bill, two nanos started on 131 E/s against a
	// pull of 366 and the guns beside them stopped firing (his 12-28 watch, seat t2)
	if ((p.w.kind == WK_NANO) && (gPnRunBP > 0.f) && (gPnRunESum > 0.f)) {
		const float draw = Catalog::gBuildPower[d] * gPnRunESum / gPnRunBP;
		const float spare = gPnBuildE - gPnRunESum;
		const float fN = (draw <= 0.f) ? 1.f : ((spare <= 0.f) ? 0.f : ((spare < draw) ? (spare / draw) : 1.f));
		if ((fN < 1.f) && (ai.frame >= gPnNanoFedLogAt)) {
			gPnNanoFedLogAt = ai.frame + 20 * SECOND;
			AiLog("apex: pn-nanofed t=" + ai.teamId + " draw=" + int(draw) + " spare=" + int(spare) + " feed=" + int(gPnBuildE)
				+ " run=" + int(gPnRunESum) + " fN=" + formatFloat(fN, "", 0, 2) + " fE=" + formatFloat(fE, "", 0, 2));
		}
		if (fN < fE)
			fE = fN;
	}
	const float f = (fM < fE) ? fM : fE;
	const float over = (p.sv > 0.f) ? (1.f - PnDisplacedSv(myBP) / p.sv) : 0.f;
	return s * (f + (1.f - f) * ((over > 0.f) ? over : 0.f));
}
// WHAT AN UNFED START TAKES FROM IS THE WORK SERVED LAST: crews are fed in rank order, so a new frame's draw comes out
// of the lowest-ranked running work, one hand's lathe of it. Read against the average of all running work, a job
// better than the worst but under the average was worth nothing, and an advanced constructor found all 37 of its
// jobs at zero and reclaimed while the enemy's economy doubled ours (his Great Divide watch, 12-17)
array<float> gPnRunAscSv;
array<float> gPnRunAscL;
float PnDisplacedSv(float bp)
{
	float take = bp, sl = 0.f, l = 0.f;
	for (uint k = 0; (k < gPnRunAscSv.length()) && (take > 0.f); ++k) {
		const float q = (gPnRunAscL[k] < take) ? gPnRunAscL[k] : take;
		sl += gPnRunAscSv[k] * q;
		l += q;
		take -= q;
	}
	return (l > 0.f) ? (sl / l) : gPnRunSv;
}
void PnCrews()
{
	gCrBankM = Eco::MCur(); gCrBankE = Eco::ECur(); gCrFeedM = gPnBuildM; gCrFeedE = gPnBuildE;
	array<int> run;
	for (uint i = 0; i < gPn.length(); ++i) {
		if ((gPn[i].t is null) || gPn[i].t.IsDead()) {
			continue;
		}
		uint k = 0;
		while ((k < run.length()) && (gPn[run[k]].sv >= gPn[i].sv))
			++k;
		run.insertAt(k, int(i));
	}
	// A PROJECT IS PRICED AT THE CREW THE BASE COULD GIVE IT, THEN SERVED IN THE ORDER THAT PRICE RANKS IT: priced at
	// the crew the cheaper work left over, the T2 lab read as a one-hand 305 s job, ranked under that work, got the
	// leftover again, and its lone hand left the fresh frame to decay (57 starts for 3 labs in 24 games).
	const float bankM = gCrBankM, bankE = gCrBankE, feedM = gCrFeedM, feedE = gCrFeedE;
	for (uint i = 0; i < gPn.length(); ++i) {
		gCrBankM = bankM; gCrBankE = bankE; gCrFeedM = feedM; gCrFeedE = feedE;
		gPn[i].crewP = PnPlanBP(gPn[i], false);
	}
	gCrBankM = bankM; gCrBankE = bankE; gCrFeedM = feedM; gCrFeedE = feedE;
	gCrHandsLeft = gPnHandsBP;
	gPnLvSv.resize(0); gPnLvFM.resize(0); gPnLvFE.resize(0); gPnLvBM.resize(0); gPnLvBE.resize(0);
	for (uint k = 0; k < run.length(); ++k) {
		gPn[run[k]].crew = PnPlanBP(gPn[run[k]], true);
		gPnLvSv.insertLast(gPn[run[k]].sv);
		gPnLvFM.insertLast(gCrFeedM); gPnLvFE.insertLast(gCrFeedE);
		gPnLvBM.insertLast((gCrBankM > 0.f) ? gCrBankM : 0.f); gPnLvBE.insertLast((gCrBankE > 0.f) ? gCrBankE : 0.f);
	}
	// the worth of the work running, by the lathe that draws the income
	float sl = 0.f, l = 0.f;
	gPnRunAscSv.resize(0);
	gPnRunAscL.resize(0);
	gPnRunDrawM.resize(0);
	gPnRunDrawE.resize(0);
	for (uint k = 0; k < run.length(); ++k) {
		PnProj@ q = gPn[run[k]];
		const float ql = PnCrewBP(q, null) + PnRingBP(q);
		sl += q.sv * ql;
		l += ql;
		const int qd = int(q.w.def.id);
		if ((ql > 0.f) && (Catalog::gBuildTime[qd] > 0.f)) {
			gPnRunDrawM.insertLast(Catalog::gCostM[qd] * ql / Catalog::gBuildTime[qd]);
			gPnRunDrawE.insertLast(Catalog::gCostE[qd] * ql / Catalog::gBuildTime[qd]);
		}
	}
	// THE RUNNING FRAMES DRAW WHAT THEY PULL, not what their crews and rings could lathe: hands still walking and a ring
	// of nanos on a frame nobody feeds read as full draws, their sum passed the constructors' feed, and 63 of 84 sampled
	// tower jobs read unfed on metal while the lines took the metal those frames were not drawing. The draws are scaled
	// to the constructors' measured pull: everything pulled less what the lines spent.
	if (ai.GetTunable("apex_draw_real", 1.f) > 0.f) {
		float nom = 0.f;
		for (uint k = 0; k < gPnRunDrawM.length(); ++k)
			nom += gPnRunDrawM[k];
		const float real = MPullSmooth() - Brain::ArmyFlow() - Brain::LabBuilderFlow();
		const float rk = (nom > 0.f) ? (((real > 0.f) ? real : 0.f) / nom) : 1.f;
		if (rk < 1.f) {
			for (uint k = 0; k < gPnRunDrawM.length(); ++k)
				gPnRunDrawM[k] *= rk;
		}
		if (ai.frame >= gPnDrawLogAt) {
			gPnDrawLogAt = ai.frame + 30 * SECOND;
			AiLog("apex: pn-draw t=" + ai.teamId + " nominal=" + NnF(nom, 1) + " real=" + NnF(real, 1) + " feed=" + NnF(gPnBuildM, 1)
				+ " frames=" + gPnRunDrawM.length() + " pull=" + NnF(MPullSmooth(), 1) + " lines=" + NnF(Brain::ArmyFlow() + Brain::LabBuilderFlow(), 1));
		}
	}
	gPnRunBP = l;
	gPnRunESum = 0.f;
	for (uint k = 0; k < gPnRunDrawE.length(); ++k)
		gPnRunESum += gPnRunDrawE[k];
	for (int k = int(run.length()) - 1; k >= 0; --k) {
		PnProj@ q = gPn[run[k]];
		const float ql = PnCrewBP(q, null) + PnRingBP(q);
		if (ql <= 0.f)
			continue;
		gPnRunAscSv.insertLast(q.sv);
		gPnRunAscL.insertLast(ql);
	}
	gPnRunSv = (l > 0.f) ? (sl / l) : 0.f;
	gPnFeedLeftM = gCrFeedM; gPnFeedLeftE = gCrFeedE; gPnBankLeftM = gCrBankM; gPnBankLeftE = gCrBankE;
	for (uint i = 0; i < gPn.length(); ++i) {
		if ((gPn[i].t is null) || gPn[i].t.IsDead())
			gPn[i].crew = PnPlanBP(gPn[i], false);
	}
}


void PnBuilders()
{
	gPnUd.resize(0);
	gPnBP.resize(0);
	gPnHandsBP = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int ud = own[i];
		if ((ud <= 0) || (ud > Catalog::gDefCount) || (gOwnCount[ud] <= 0) || !Catalog::gMobile[ud] || !Catalog::gBuilder[ud])
			continue;
		gPnUd.insertLast(ud);
		gPnBP.insertLast(Catalog::gBuildPower[ud]);
		gPnHandsBP += float(gOwnCount[ud]) * Catalog::gBuildPower[ud];
	}
}

// The best build power among our builder types that can start d; 0 when none can.
float PnStartBP(int d, float &out costM)
{
	float bp = 0.f;
	costM = 0.f;
	CCircuitDef@ dd = Catalog::Def(d);
	for (uint i = 0; i < gPnUd.length(); ++i) {
		if (!Catalog::Def(gPnUd[i]).CanBuild(dd))
			continue;
		if (gPnBP[i] > bp) {
			bp = gPnBP[i];
			costM = Catalog::gCostM[gPnUd[i]];
		}
	}
	return bp;
}

// THE HAND AN OPEN SPOT RISKS is the cheapest that can start it: priced on the dearest, every plain extractor carried
// the commander's 2,700 metal on its trip (t 2,004 against the cloaked one's 250, which he cannot build) and 15-29
// cloaked extractors stood by minute 20 against the release's none (Carrot 12-14).
float PnCheapBP(int d, float &out costM)
{
	float bp = 0.f;
	costM = 0.f;
	CCircuitDef@ dd = Catalog::Def(d);
	for (uint i = 0; i < gPnUd.length(); ++i) {
		if ((gPnBP[i] <= 0.f) || !Catalog::Def(gPnUd[i]).CanBuild(dd))
			continue;
		const float c = Catalog::gCostM[gPnUd[i]];
		if ((bp <= 0.f) || (c < costM)) {
			bp = gPnBP[i];
			costM = c;
		}
	}
	return bp;
}

// Every extractor def an owned builder type can start.
// EACH BARE EXTRACTOR OFFERS ITS OWN GUARD (his 12-14: the commander built five extractors and two Ticks took them
// all; a light tower takes him seconds). The guard fill offers one site a round, the best over the whole base, and the
// front's 655 metal outweighed any one extractor, so a guard beside an extractor was never a project at all and every
// tower went to the front. Priced as the fill prices a site: the extractor and its stream over the same horizon, at
// the rate our unguarded extractors at that depth are measured to die, all of it stopped by a gun against the raiders
// that do it. A gun ordered there counts (MexUnguardedInReach), so the offer ends once one is coming.
int gPnGuardDef = -2;
int gPnGuardStamp = -1;
int gPnGuardLogAt = 0;
array<string> gPnGuardPick;
array<int> gPnGuardPickN;
// OUR SIDE'S GUN, not the game's cheapest: Cortex and Legion were offered Armada's tower, which no hand of theirs builds,
// so no guard, front-line gun or extractor pair ever stood for them (Comet 12-19: 0-285 metal of towers by minute 8
// to v0.5.28's 750-945, one spot rebuilt four times)
string PnGuardPicks()
{
	string o = "";
	for (uint i = 0; i < gPnGuardPick.length(); ++i)
		o += ((i > 0) ? "," : "") + gPnGuardPick[i] + ":" + gPnGuardPickN[i];
	return o;
}

int PnGuardDef()
{
	if ((gPnGuardDef != -2) && (gPnGuardStamp == gOwnStamp))
		return gPnGuardDef;
	gPnGuardStamp = gOwnStamp;
	gPnGuardDef = -1;
	float best = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !CanBuildEver(d) || Catalog::gMobile[d] || Catalog::gBuilder[d] || (Catalog::gMaxRange[d] <= 0.f)
				|| !Catalog::gHitsLand[d] || Catalog::gStock[d] || (Catalog::gCostM[d] <= 0.f))
			continue;
		bool t1 = false;
		for (uint k = 0; k < Catalog::gBuiltBy[d].length(); ++k) {
			const int b = Catalog::gBuiltBy[d][k];
			if (!Catalog::gMobile[b] || !Catalog::gBuilder[b] || !Catalog::gAvailable[b])
				continue;
			if (Catalog::gBuiltBy[b].length() == 0)
				t1 = true;
			for (uint j = 0; !t1 && (j < Catalog::gBuiltBy[b].length()); ++j)
				t1 = PlantTier(Catalog::gBuiltBy[b][j]) == 1;
			if (t1)
				break;
		}
		if (!t1)
			continue;
		if ((gPnGuardDef < 0) || (Catalog::gCostM[d] < best)) {
			best = Catalog::gCostM[d];
			gPnGuardDef = d;
		}
	}
	return gPnGuardDef;
}
// A GUARD IS WORTH THE STREAM IT SAVES (his 12-14: an extractor reads worth 1 when planned and about a quarter once it
// stands bare, and the tower near it is worth itself plus what it gives back). A bare extractor keeps its stream only
// until their first raiders can reach it; a guarded one keeps it over the horizon. Priced on a measured loss rate
// alone it was zero until the losses had happened (bestGain 0-5 against an extractor's 6, five extractors lost to two
// Ticks with no tower built, Red Comet 12-14). The stream is priced as an extractor's is: growth premium included.
// Its timing is in its gain, so the contact fade is not laid on it: a guard put off is a walk back to the extractor.
const int PN_GUARD_STEP = 14;
float PnFoeDistAt(const AIFloat3& in at)
{
	float d = -1.f;
	const AIFloat3 box = aiSetupMgr.GetEnemyBoxCentre();
	if (OnMap(box))
		d = at.distance2D(box);
	const AIFloat3 anc = Front::FoeAnchor();
	if (OnMap(anc)) {
		const float da = at.distance2D(anc);
		if ((d < 0.f) || (da < d))
			d = da;
	}
	return d;
}

// A GUN KEEPS ONLY WHAT THE ENEMY MEETS IT BEFORE (his 12-21: five towers inside a base whose extractor and solars
// were the first thing an attacker reached). Coming from their side, an attacker is in the gun's reach before it has a
// building in its own reach only for buildings no further toward them than the gun's reach less theirs; the rest it
// shoots first whatever the gun does. Read over the whole circle, a tower behind the base counted every building in
// front of it as kept, and towers stood inside the base.
AIFloat3 PnFoeAt(const AIFloat3& in at)
{
	AIFloat3 best(-1.f, 0.f, -1.f);
	float d = -1.f;
	const AIFloat3 box = aiSetupMgr.GetEnemyBoxCentre();
	if (OnMap(box)) {
		best = box;
		d = at.distance2D(box);
	}
	const AIFloat3 anc = Front::FoeAnchor();
	if (OnMap(anc) && ((d < 0.f) || (at.distance2D(anc) < d)))
		best = anc;
	return best;
}

int gPnFoeReachAt = -1;
float gPnFoeReachV = 0.f;
float PnFoeReach()
{
	if (gPnFoeReachAt != ai.frame) {
		gPnFoeReachAt = ai.frame;
		gPnFoeReachV = PnFoeReachRead();
	}
	return gPnFoeReachV;
}

float PnFoeReachRead()
{
	float w = 0.f, m = 0.f;
	for (uint d = 1; (gPnOutSeenM > 0.f) && (d < gPnOutSeen.length()); ++d) {
		if (gPnOutSeen[d] <= 0.f)
			continue;
		w += gPnOutSeen[d] * Catalog::gLandRange[d];
		m += gPnOutSeen[d];
	}
	if (m > 0.f)
		return w / m;
	PfFoeRangeBuild();
	return (gPfFoeRange.length() > 0) ? gPfFoeRange[gPfFoeRange.length() / 2] : 0.f;
}

float PnFrontBldStakeAt(const AIFloat3& in pos, float r)
{
	const AIFloat3 foe = PnFoeAt(pos);
	const float fd = OnMap(foe) ? pos.distance2D(foe) : 0.f;
	if (fd <= 1.f)
		return PfBldStakeAt(pos, r);
	const float ux = (foe.x - pos.x) / fd, uz = (foe.z - pos.z) / fd;
	const float lead = r - PnFoeReach();
	PfRebuild();
	float m = 0.f;
	gPfBldHpLast = 0.f;
	if (gPfGNX <= 0)
		return m;
	const int cx0 = PfCellLo(pos.x, r, gPfGX0, gPfGCell, gPfGNX);
	const int cx1 = PfCellHi(pos.x, r, gPfGX0, gPfGCell, gPfGNX);
	const int cz0 = PfCellLo(pos.z, r, gPfGZ0, gPfGCell, gPfGNZ);
	const int cz1 = PfCellHi(pos.z, r, gPfGZ0, gPfGCell, gPfGNZ);
	for (int cz = cz0; cz <= cz1; ++cz) {
		const int row = cz * gPfGNX;
		const int e = gPfGStart[uint(row + cx1 + 1)];
		for (int k = gPfGStart[uint(row + cx0)]; k < e; ++k) {
			const uint i = uint(gPfGItem[uint(k)]);
			if (gPfIsMex[i] || (gPfPos[i].distance2D(pos) >= r))
				continue;
			if ((gPfPos[i].x - pos.x) * ux + (gPfPos[i].z - pos.z) * uz <= lead) {
				m += gPfWorth[i];
				gPfBldHpLast += (i < gPfHp.length()) ? gPfHp[i] : 0.f;
			}
		}
	}
	return m;
}

// WHAT A RAID TAKES FROM THE BUILDINGS IN REACH IS WHAT ITS DAMAGE BUYS: the rate these are lost at is the rate a bare
// extractor dies, and the raid that kills one has dealt that extractor's health. On the buildings beside it the same
// damage takes their metal per health, not all of them. Read as all of them, one light tower at minute 1 kept 6-7
// metal a second on an income of 10 against an enemy that never came, and four seats stood 17 towers by minute 5 to
// v0.5.29's 4, with 34 extractors to its 44 (4v4 Comet, nothing attacking)
float PnBldRaidM(const AIFloat3& in pos, float r, int mexDef)
{
	const float m = PnFrontBldStakeAt(pos, r);
	const float hp = gPfBldHpLast;
	if ((m <= 0.f) || (hp <= 0.f) || (mexDef < 0))
		return m;
	const float take = Catalog::gHealth[mexDef] * m / hp;
	return (take < m) ? take : m;
}

// THE SHARE OF ITS STREAM A BARE EXTRACTOR KEEPS over the horizon: until their first raider can reach it, then its
// measured life exposed (prior: one loss per the exposure the measure starts from). A DEATH COSTS A REBUY, not the
// rest of the horizon: its metal and energy and the yield missed while a hand walks out and lathes it again. Read as
// the stream lost for good, spots at home kept 0.28 of a 3.44 m/s stream where rebuys keep ~2.8, solars and an
// advanced solar outbid them and 4-6 stood at minute 5 to v0.5.28's 12-13 (Comet Catcher vs BARb hard, 12-19). The commander saves it only inside
// his gun's reach of where he stands: he works on and walks to no raid (Altair 12-15: extractors priced covered by his
// walk from home, four lost by minute 5 with him building 1,600 away, decision WORK; the release had five towers up).
// A standing gun of ours in reach keeps all of it.
int gPnKeepLogAt = 0;
float gPnBareLife = 0.f;   // the last PnBareKeep's expected life bare, seconds
float gPnMexHandLostM = 0.f;   // metal of constructors lost whose last job was an extractor
// ...AND THE HANDS IT COSTS: the constructors lost on extractor errands, per extractor lost, measured this game. Priced
// as its metal and walk only, the rebuy sent 66-95 constructors a game to die at raided spots, more than the 55-69
// extractors lost (4v4 vs BARb hard, 12-19)
float PnMexHandLossM()
{
	return gPnMexHandLostM / (gMexDeathN + 1.f);
}
int gBkAt = -1;
float gBkX = -1.f, gBkZ = -1.f, gBkArrive = -1.f, gBkDps = 0.f;
float PnBareKeep(const AIFloat3& in pos, int mexDef, float now, float H, float y)
{
	gPnBareLife = H;
	PnArmFill();
	const float dM = PnFoeDistAt(pos);
	if ((dM < 0.f) || (gPnArmV[0].length() == 0))
		return 1.f;
	float arrive = -1.f, dps = 0.f;
	// the first arrival at a spot is the same for each extractor def and for its gun, asked four times a spot
	if ((gBkAt == ai.frame) && (gBkX == pos.x) && (gBkZ == pos.z)) {
		arrive = gBkArrive;
		dps = gBkDps;
	} else {
		const float from = PnArriveFrom();
		for (uint e = 0; e < gPnArmV[0].length(); ++e) {
			const float t = from + gPnArmLab[0][e] + gPnArmUnit[0][e] + dM / gPnArmV[0][e];
			if ((arrive < 0.f) || (t < arrive)) {
				arrive = t;
				dps = gPnArmDps[0][e];
			}
		}
		gBkAt = ai.frame; gBkX = pos.x; gBkZ = pos.z; gBkArrive = arrive; gBkDps = dps;
	}
	// HIS GUN KEEPS IT ONLY WHILE HE STAYS (his 12-16 watch), and while he stays nothing takes it (12-21: priced only
	// on the job under his feet, the spots around a forward commander read keep=0 and his constructors built towers
	// and solars in minutes 2-4 while neither side lost an extractor before minute 6): exposure starts when he leaves
	const float stayS = PnComStayS(pos);
	const float cov = 0.f;
	if (now + stayS > arrive)
		arrive = now + stayS;
	const float hz = BareMexHzAt(pos);
	const float wait = (arrive > now) ? (arrive - now) : 0.f;
	const float life = wait + ((hz > 0.f) ? (1.f / hz) : H);
	gPnBareLife = life;
	float keep = 1.f;
	if ((hz > 0.f) && (y > 0.f) && (wait < H)) {
		// ...bought again by the hand type it costs least, billed as the first purchase was: its walk out and its lathe
		// (the first hand alone was often the commander, whose lathe-rate over a round trip zeroed every far spot: 4-7
		// extractors at minute 10 to v0.5.28's 12-20, three maps at +0, 12-19)
		const float bodyM = Catalog::gCostM[mexDef] + Catalog::gCostE[mexDef] * ConvRate();
		const float handM = PnMexHandLossM();
		float lostBest = -1.f, downBest = 0.f;
		const uint nu = (gPnUd.length() > 0) ? gPnUd.length() : 1;
		for (uint ui = 0; ui < nu; ++ui) {
			const int ud = (gPnUd.length() > 0) ? gPnUd[ui] : gPnComDef;
			if (ud <= 0)
				continue;
			const float bpU = Catalog::gBuildPower[ud];
			float downS = Catalog::gBuildTime[mexDef] / ((bpU > 1.f) ? bpU : 1.f);
			if (Builder::gHomeSet && (Catalog::gSpeed[ud] > 1.f))
				downS += pos.distance2D(Builder::gHomePos) / Catalog::gSpeed[ud];
			// the walking hand forgoes its lathe only for the share of the plan that waits on hands: charged the fleet's
			// average earnings with more hands than metal, a spot living 124 s at 3.4 m/s (8x its cost) read keep 0, and
			// seats held 30-45 open spots from minute 8 while 16 constructors built towers (4v4 Comet 12-24)
			const float perDeath = downS + (bodyM + handM + downS * WalkRateWith(bpU, Wage()) * gVwWalk * EtaHandsShare()) / y;
			if ((lostBest < 0.f) || (perDeath < lostBest)) {
				lostBest = perDeath;
				downBest = downS;
			}
		}
		if (lostBest < 0.f)
			lostBest = (bodyM + handM) / y;
		const float deaths = (H - wait) / (1.f / hz + downBest);
		const float lostS = deaths * lostBest;
		keep = (lostS >= H) ? 0.f : (1.f - lostS / H);
	}
	if (ai.frame >= gPnKeepLogAt) {
		gPnKeepLogAt = ai.frame + 20 * SECOND;
		AiLog("apex: pn-keep t=" + ai.teamId + " at=" + int(pos.x) + "," + int(pos.z) + " dM=" + int(dM) + " arrive=" + int(arrive)
				+ " dps=" + formatFloat(dps, "", 0, 1) + " hp=" + int(Catalog::gHealth[mexDef]) + " cov=" + formatFloat(cov, "", 0, 2)
				+ " life=" + int(life) + " handM=" + int(PnMexHandLossM()) + " y=" + formatFloat(y, "", 0, 2) + " hz=" + formatFloat(hz * 1000.f, "", 0, 2) + " hs=" + formatFloat(EtaHandsShare(), "", 0, 2) + " keep=" + formatFloat(cov + (1.f - cov) * keep, "", 0, 2));
	}
	return cov + (1.f - cov) * keep;
}

bool PnGunInReach(const AIFloat3& in pos, float r)
{
	for (uint t = 0; t < gProtPos[PROT_DEF].length(); ++t)
		if (gProtPos[PROT_DEF][t].distance2D(pos) < r)
			return true;
	return false;
}

// THE RAID ONE SPOT FACES IS THE PARTY THAT ARRIVES THERE: the mean armed metal arriving at our extractors, once any
// has. Sized on their whole raider fleet (480 metal a seat where 66 arrived), a light tower stopped a tenth of it, the
// start took five guns to hold and 74% of outlying extractors stood bare (4v4 Comet vs BARb hard, 12-25)
float PnSpotWave(float adds)
{
	const float m = DmArriveMean();
	return (m > 0.f) ? m : KnotWave(adds);
}

// A GUARDED SPOT LOSES ONLY WHAT ITS GUNS CANNOT HOLD: guns standing or framed in reach, in metal against the raid
// wave, and what the line in front lets through. Priced bare for every gun it wants, a second tower went up beside the
// first while two extractors stood with none (his 12-16 BARb watch: turrets next to each other, the rest undefended)
float PnHeldAt(const AIFloat3& in at, int lightD, float lightR)
{
	float held = 1.f;
	const float cr = MexCoverR(lightR);
	float coverM = 0.f;
	for (uint t = 0; t < gProtPos[PROT_DEF].length(); ++t) {
		if (gProtPos[PROT_DEF][t].distance2D(at) < cr)
			coverM += Catalog::gCostM[gProtDefId[PROT_DEF][t]];
	}
	for (uint k = 0; k < gPn.length(); ++k) {
		PnProj@ g2 = gPn[k];
		if ((g2.w.kind == WK_PROTECT) && (g2.t !is null) && !g2.t.IsDead() && (g2.t.GetBuildPos().distance2D(at) < cr))
			coverM += g2.w.mCost;
	}
	if (coverM > 0.f) {
		const float wave = PnSpotWave(Catalog::gCostM[lightD]);
		held *= (coverM < wave) ? (1.f - coverM / wave) : 0.f;
	}
	return held * PnLineLets(at);
}

// THE WAVE A GUN FACES OVER ITS LIFE, AND HOW MUCH OF IT OUTRANGES IT (his 12-21): a defence the enemy can kill from
// outside its reach only delays them, so a gun stops only the part of the wave it can fire back at. The wave is their
// armed ground we have seen, by metal, and the advanced line each seen type leads to (the units of the advanced plant
// its plant's constructors can raise: vehicles seen, advanced vehicles to come), weighted by the share of the gun's
// life after their T2: now once one is seen, else when an economy like ours pays for that plant. Read against every
// unit in the catalogue instead, light towers were two thirds of our guns and lost 265 metal a game per 10 minutes to
// longer-ranged killers (4v4 Comet 12-21).
array<float> gPnOutShare;
array<int> gPnOutStamp;
array<float> gPnOutSeen, gPnOutT2;
array<array<int>> gPnT2Of;
array<bool> gPnT2Done;
int gPnOutAt = -999999;
int gPnOutLogAt = 0;
float gPnOutW = 0.f, gPnOutSeenM = 0.f, gPnOutT2M = 0.f, gPnOutT2S = 0.f;

bool PnComPlant(int q)
{
	if ((gPnComDef <= 0) || (uint(gPnComDef) >= Catalog::gBuildsList.length()))
		return false;
	return Catalog::gBuildsList[gPnComDef].find(q) >= 0;
}

const array<int>@ PnT2Line(int u)
{
	const uint n = uint(Catalog::gDefCount + 1);
	if (gPnT2Done.length() < n) {
		gPnT2Done.resize(n);
		gPnT2Of.resize(n);
	}
	if ((u <= 0) || (uint(u) >= n) || gPnT2Done[u] || (gPnComDef <= 0))
		return gPnT2Of[(u > 0) && (uint(u) < n) ? u : 0];
	gPnT2Done[u] = true;
	array<int> line;
	for (uint a = 0; a < Catalog::gBuiltBy[u].length(); ++a) {
		const int pl = Catalog::gBuiltBy[u][a];
		if (Catalog::gMobile[pl] || !PnComPlant(pl))
			continue;
		for (uint b = 0; b < Catalog::gBuildsList[pl].length(); ++b) {
			const int c = Catalog::gBuildsList[pl][b];
			if (!Catalog::gMobile[c] || !Catalog::gBuilder[c])
				continue;
			for (uint e = 0; e < Catalog::gBuildsList[c].length(); ++e) {
				const int q = Catalog::gBuildsList[c][e];
				if (Catalog::gMobile[q] || !Catalog::gBuilder[q] || PnComPlant(q) || !Catalog::gAvailable[q])
					continue;
				for (uint v = 0; v < Catalog::gBuildsList[q].length(); ++v) {
					const int x = Catalog::gBuildsList[q][v];
					if (Military::FmArmedGround(x) && Catalog::gAvailable[x] && !Catalog::gNeedWater[x] && !Catalog::gBuilder[x]
							&& (line.find(x) < 0))
						line.insertLast(x);
				}
			}
		}
	}
	gPnT2Of[u] = line;
	return gPnT2Of[u];
}

void PnOutUpdate()
{
	if (ai.frame - gPnOutAt < 10 * SECOND)
		return;
	gPnOutAt = ai.frame;
	const int n = Catalog::gDefCount + 1;
	array<float> seenM(n, 0.f), t2M(n, 0.f);
	float seenT = 0.f, t2T = 0.f, planM = -1.f;
	bool foeT2 = false;
	for (uint k = 0; k < Military::gFmId.length(); ++k) {
		if (Military::gFmId[k] < 0)
			continue;
		const int d = Military::gFmDef[k];
		if (!Military::FmArmedGround(d) || (Catalog::gBuiltBy[d].length() == 0))
			continue;
		seenM[d] += Catalog::gCostM[d];
		seenT += Catalog::gCostM[d];
		bool t1 = false;
		for (uint a = 0; a < Catalog::gBuiltBy[d].length(); ++a)
			if (PnComPlant(Catalog::gBuiltBy[d][a]))
				t1 = true;
		if (!t1)
			foeT2 = true;
	}
	for (int d = 1; d < n; ++d) {
		if (seenM[d] <= 0.f)
			continue;
		const array<int>@ line = PnT2Line(d);
		if (line.length() == 0)
			continue;
		const float per = seenM[d] / float(line.length());
		for (uint v = 0; v < line.length(); ++v)
			t2M[line[v]] += per;
		t2T += seenM[d];
		for (uint a = 0; a < Catalog::gBuiltBy[line[0]].length(); ++a) {
			const int q = Catalog::gBuiltBy[line[0]][a];
			if (!Catalog::gMobile[q] && ((planM < 0.f) || (Catalog::gCostM[q] < planM)))
				planM = Catalog::gCostM[q];
		}
	}
	const float now = float(ai.frame) / float(SECOND);
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float H = (hRaw > 1.f) ? hRaw : 900.f;
	float tT2 = now;
	if (!foeT2) {
		const float inc = Eco::MInc();
		tT2 = now + (((planM > 0.f) && (inc > 0.f)) ? (planM / inc) : H);
	}
	float w = (t2T > 0.f) ? ((now + H - tT2) / H) : 0.f;
	w = (w < 0.f) ? 0.f : ((w > 1.f) ? 1.f : w);
	gPnOutW = w;
	gPnOutSeenM = seenT;
	gPnOutT2M = t2T;
	gPnOutT2S = tT2 - now;
	gPnOutSeen = seenM;
	gPnOutT2 = t2M;
	if (ai.frame >= gPnOutLogAt) {
		const array<int>@ guns = PnLineGuns();
		string lg = "";
		for (uint gi = 0; gi < guns.length(); ++gi)
			lg += " " + Catalog::Def(guns[gi]).GetName() + "=" + formatFloat(PnOutShare(guns[gi]), "", 0, 2);
		gPnOutLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: pn-outrange t=" + ai.teamId + " w=" + formatFloat(w, "", 0, 2) + " t2In=" + int(gPnOutT2S)
			+ " foeT2=" + (foeT2 ? 1 : 0) + " seenM=" + int(seenT) + " t2M=" + int(t2T) + " |" + lg);
	}
}

float PnOutShare(int g)
{
	PnOutUpdate();
	const int n = Catalog::gDefCount + 1;
	if ((g <= 0) || (g >= n) || (gPnOutSeen.length() < uint(n)))
		return 0.f;
	if (gPnOutShare.length() < uint(n)) {
		gPnOutShare.resize(n);
		gPnOutStamp.resize(n);
	}
	if (gPnOutStamp[g] == gPnOutAt + 1)
		return gPnOutShare[g];
	gPnOutStamp[g] = gPnOutAt + 1;
	const float r = Catalog::gLandRange[g];
	float o1 = 0.f, o2 = 0.f;
	for (int d = 1; d < n; ++d) {
		if (Catalog::gLandRange[d] <= r)
			continue;
		o1 += gPnOutSeen[d];
		o2 += gPnOutT2[d];
	}
	o1 = (gPnOutSeenM > 0.f) ? (o1 / gPnOutSeenM) : 0.f;
	o2 = (gPnOutT2M > 0.f) ? (o2 / gPnOutT2M) : 0.f;
	gPnOutShare[g] = (1.f - gPnOutW) * o1 + gPnOutW * o2;
	return gPnOutShare[g];
}

// A TURRET BEHIND THE GUNS KEEPS THEM STANDING (his 12-21): it heals the gun under fire, so a wave dealing D a second
// fights guns D/(D - h) times as durable, and one that cannot out-damage the healing cannot wear them down at all. Its
// worth is the share of the wave the knot then stops beyond what it stops now, on the stake behind the knot. Priced
// only as lathe for a plant, no turret stood behind a gun: 74% of our gun metal had none in reach, minutes 10-20 (4v4
// Comet 12-21).
int gPnGnLogAt = 0;

float PnFoeDpsPerMetal()
{
	float w = 0.f, m = 0.f;
	for (uint d = 1; (gPnOutSeenM > 0.f) && (d < gPnOutSeen.length()); ++d) {
		if ((gPnOutSeen[d] <= 0.f) || (Catalog::gCostM[d] <= 0.f))
			continue;
		w += gPnOutSeen[d] * Catalog::gSurfDps[d] / Catalog::gCostM[d];
		m += gPnOutSeen[d];
	}
	if (m > 0.f)
		return w / m;
	array<float> r;
	for (int d = 1; d <= Catalog::gDefCount; ++d)
		if (Military::FmArmedGround(d) && !Catalog::gBuilder[d] && (Catalog::gCostM[d] > 1.f) && (Catalog::gSurfDps[d] > 0.f))
			r.insertLast(Catalog::gSurfDps[d] / Catalog::gCostM[d]);
	if (r.length() == 0)
		return 0.f;
	r.sortAsc();
	return r[r.length() / 2];
}

void PnGunNanos()
{
	const int lightD = PnGuardDef();
	if ((lightD < 0) || !Builder::gHomeSet || (Catalog::gCostM[lightD] <= 0.f))
		return;
	const int nd = NanoDefOf(null);
	if (nd <= 0)
		return;
	const float reach = Catalog::gBuildDist[nd];
	const float bpN = Catalog::gBuildPower[nd];
	float hc = 0.f;
	const float bpB = PnStartBP(nd, hc);
	if ((reach <= 1.f) || (bpN <= 0.f) || (bpB <= 0.f))
		return;
	array<int> mexDefs;
	PnExtractors(mexDefs);
	if (mexDefs.length() == 0)
		return;
	PnOutUpdate();
	KnotPrep();
	const float waveM = PnSpotWave(Catalog::gCostM[lightD]);
	const float raidK = waveM * PfTowerKill(lightD) / Catalog::gCostM[lightD];
	const float D = waveM * PnFoeDpsPerMetal();
	if ((D <= 0.f) || (raidK <= 0.f))
		return;
	const float now = float(ai.frame) / float(SECOND);
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float H = (hRaw > 1.f) ? hRaw : 900.f;
	const AIFloat3 home = Builder::gHomePos;
	const uint nGun = (gProtPos[PROT_DEF].length() < gProtDefId[PROT_DEF].length()) ? gProtPos[PROT_DEF].length() : gProtDefId[PROT_DEF].length();
	int n = 0;
	float bK = 0.f, bS0 = 0.f, bS1 = 0.f, bHave = 0.f, bV = 0.f;
	for (uint j = 0; j < gKnX.length(); ++j) {
		int a = -1;
		float ad = 0.f;
		for (uint i = 0; i < nGun; ++i) {
			const int gd = gProtDefId[PROT_DEF][i];
			if ((gd <= 0) || (Catalog::gSurfT[gd] <= 0.01f))
				continue;
			const float dx = gProtPos[PROT_DEF][i].x - gKnX[j], dz = gProtPos[PROT_DEF][i].z - gKnZ[j];
			if ((a < 0) || (dx * dx + dz * dz < ad)) {
				a = int(i);
				ad = dx * dx + dz * dz;
			}
		}
		if (a < 0)
			continue;
		const AIFloat3 g0 = gProtPos[PROT_DEF][a];
		AIFloat3 site = g0;
		const float hd = g0.distance2D(home);
		if (hd > 1.f) {
			const float sh = ((hd < 120.f) ? hd : 120.f) / hd;
			site.x += (home.x - g0.x) * sh;
			site.z += (home.z - g0.z) * sh;
		}
		float K = 0.f, kOut = 0.f, kHp = 0.f, kR = 0.f;
		for (uint i = 0; i < nGun; ++i) {
			const int gd = gProtDefId[PROT_DEF][i];
			if ((gd <= 0) || (gProtPos[PROT_DEF][i].distance2D(site) > reach) || (Catalog::gBuildTime[gd] <= 0.f))
				continue;
			const float k = PfTowerKill(gd);
			if (k <= 0.f)
				continue;
			K += k;
			kOut += k * PnOutShare(gd);
			kHp += k * Catalog::gHealth[gd] / Catalog::gBuildTime[gd];
			kR += k * Catalog::gLandRange[gd];
		}
		if (K <= 0.f)
			continue;
		const float outS = kOut / K, hpBt = kHp / K, rK = kR / K;
		float have = 0.f;
		NanoNear(g0, NanoMaxReach());
		for (uint q = 0; q < gNanoGrid.hit.length(); ++q) {
			const uint ni = uint(gNanoGrid.hit[q]);
			if ((ni < gOwnNanoPos.length()) && (ni < gOwnNanoReach.length()) && (ni < gOwnNanoBP.length())
					&& (gOwnNanoPos[ni].distance2D(g0) <= gOwnNanoReach[ni]))
				have += gOwnNanoBP[ni];
		}
		for (uint k = 0; k < gPn.length(); ++k) {
			PnProj@ q = gPn[k];
			if ((q.w.kind == WK_NANO) && (q.w.spotId == NS_FORT) && (q.t !is null) && !q.t.IsDead()
					&& (q.w.pos.distance2D(g0) <= reach))
				have += Catalog::gBuildPower[int(q.w.def.id)];
		}
		const float h0 = have * hpBt, h1 = (have + bpN) * hpBt;
		const float s0 = K * D / (K * D + raidK * ((D > h0) ? (D - h0) : 0.f));
		const float s1 = K * D / (K * D + raidK * ((D > h1) ? (D - h1) : 0.f));
		if (s1 <= s0)
			continue;
		const float held = PnLineLets(g0);
		const float lost = (1.f - PnBareKeep(g0, mexDefs[0], now, H, SpotM())) * held;
		const float sG = MexStreamM(g0, rK) / MexWorthHorizon();
		const float bldG = PnBldRaidM(g0, rK, mexDefs[0]) * BareMexHzAt(g0) * held;
		const float kept = (sG * lost + bldG) * (1.f - outS) * (s1 - s0);
		if (kept <= 0.f)
			continue;
		Want w;
		w.kind = WK_NANO;
		w.spotId = NS_FORT;
		@w.def = Catalog::Def(nd);
		w.pos = site;
		ValueOf(nd, kept, 0.f, bpB, w, false);
		if (w.value <= 0.f)
			continue;
		w.keptM = kept;
		PnOffer(WantCopy(w), PN_ASK, -1, PN_GUARD_STEP);
		++n;
		if (w.value > bV) {
			bV = w.value;
			bK = kept;
			bS0 = s0;
			bS1 = s1;
			bHave = have;
		}
	}
	if (ai.frame >= gPnGnLogAt) {
		gPnGnLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: pn-gunnano t=" + ai.teamId + " nano=" + Catalog::Def(nd).GetName() + " offers=" + n + "/" + gKnX.length()
			+ " waveM=" + int(waveM) + " D=" + int(D) + " best kept=" + formatFloat(bK, "", 0, 3) + " s0=" + formatFloat(bS0, "", 0, 2)
			+ " s1=" + formatFloat(bS1, "", 0, 2) + " have=" + int(bHave) + " v=" + formatFloat(bV * 1000.f, "", 0, 1));
	}
}

// THE LINE IS HELD BY WHAT STOPS THEM CROSSING IT. A gun on the seat's stretch of the line keeps the share of everything this seat
// extracts behind it that raids take, times the share of the stretch its reach closes and of the raid its fire stops.
// Read on the extractors in its own reach alone, a line site kept nothing and the towers stood in the base.
int gPnLineLogAt = 0;
void PnLineOffers()
{
	const AIFloat3 post = Military::gArcFront;
	const int lightD = PnGuardDef();
	array<int> mexDefs;
	PnExtractors(mexDefs);
	if (!OnMap(post) || (lightD < 0) || (mexDefs.length() == 0) || (Military::gArcLaneW <= 1.f)
			|| (ai.GetTunable("apex_line_guns", 1.f) <= 0.f))
		return;
	const float lightR = Brain::LightTowerRange();
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float H = (hRaw > 1.f) ? hRaw : 900.f;
	const float behind = MexStreamM(Builder::gHomePos, 1000000.f) / MexWorthHorizon();
	const AIFloat3 lat(-Military::gArcAx.z, 0.f, Military::gArcAx.x);
	const array<int>@ guns = PnLineGuns();
	int n = 0;
	float bestK = 0.f;
	for (int k = -1; k <= 1; ++k) {
		const AIFloat3 at(post.x + lat.x * 2.f * lightR * float(k), 0.f, post.z + lat.z * 2.f * lightR * float(k));
		if (!OnMap(at))
			continue;
		const float lost = (1.f - PnBareKeep(at, mexDefs[0], float(ai.frame) / float(SECOND), H, SpotM()))
				* PnHeldAt(at, lightD, lightR);
		if ((behind <= 0.f) || (lost <= 0.f))
			continue;
		Want@ best = null;
		for (uint gi = 0; gi < guns.length(); ++gi) {
			const int gd = guns[gi];
			float hc = 0.f;
			const float bp = PnStartBP(gd, hc);
			const float rG = (Catalog::gLandRange[gd] > 0.f) ? Catalog::gLandRange[gd] : lightR;
			const float close = 2.f * rG / Military::gArcLaneW;
			const float kept = behind * lost * PnGunStop(gd) * ((close < 1.f) ? close : 1.f);
			if ((bp <= 0.f) || (kept <= 0.f))
				continue;
			Want cg;
			cg.kind = WK_PROTECT;
			@cg.def = Catalog::Def(gd);
			cg.pos = at;
			ValueOf(gd, kept, 0.f, bp, cg, false);
			cg.keptM = kept;
			if ((cg.value > 0.f) && ((best is null) || (cg.value > best.value)))
				@best = WantCopy(cg);
		}
		if (best is null)
			continue;
		if (best.keptM > bestK)
			bestK = best.keptM;
		PnOffer(best, PN_ASK, -1, PN_GUARD_STEP);
		++n;
	}
	if (ai.frame >= gPnLineLogAt) {
		gPnLineLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: pn-line t=" + ai.teamId + " post=" + int(post.x) + "," + int(post.z) + " laneW=" + int(Military::gArcLaneW)
			+ " behind=" + formatFloat(behind, "", 0, 2) + " offers=" + n + " bestKept=" + formatFloat(bestK, "", 0, 2));
	}
}

// WHAT A GUN AT A SITE KEEPS STANDING, metal a second, the extractor guards' own measure: the streams and buildings
// inside its reach, at the raid rate there, times the share of the raid its fire stops. Every tower the market offers
// is read on it, so a wall gun and a guard compete on one scale (v0.5.28's Punishers stood on wall slots at 0.55 of
// the way across; here wall guns came in keeping nothing, scored 0.17-0.44 to a guard's 1.09 and none stood).
// GROUND WE CAN CLAIM IS KEPT AS GROUND WE HOLD (his 12-28: take it, hold it, fortify it). The ladder counts every
// claimable spot as income to come; a gun read only the extractors already standing in its reach, so a spot they kept
// killing, or one just cleared of them, was worth nothing to guard: a home light tower kept 0.18 m/s and one on the
// far row 0.08, and 20 of 40 tower starts stood at home.
array<AIFloat3> gPnOpenSpot;
int gPnOpenSpotAt = -100000;
float PnOpenStreamM(const AIFloat3& in at, float reach)
{
	if (ai.frame - gPnOpenSpotAt >= 5 * SECOND) {
		gPnOpenSpotAt = ai.frame;
		gPnOpenSpot.resize(0);
		// only a spot a hand of ours is on its way to or building: every open spot counted, the far rows set the
		// tower scale in the opening and defence by minute 4 fell from 631 to 128 metal with 1,758 lost to 468
		for (uint i = 0; i < gPn.length(); ++i) {
			PnProj@ q = gPn[i];
			if ((q.w.kind == WK_MEX) && (q.t !is null) && !q.t.IsDead())
				gPnOpenSpot.insertLast(q.w.pos);
		}
	}
	float m = 0.f;
	for (uint i = 0; i < gPnOpenSpot.length(); ++i) {
		if (gPnOpenSpot[i].distance2D(at) < reach)
			m += SpotM();
	}
	return m;
}

float PnGunKeptAt(int gd, const AIFloat3& in at)
{
	const int lightD = PnGuardDef();
	if ((gd <= 0) || (lightD < 0) || !OnMap(at) || (Catalog::gCostM[lightD] <= 0.f))
		return 0.f;
	array<int> mexDefs;
	PnExtractors(mexDefs);
	if (mexDefs.length() == 0)
		return 0.f;
	const float lightR = Brain::LightTowerRange();
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float H = (hRaw > 1.f) ? hRaw : 900.f;
	const float held = PnHeldAt(at, lightD, lightR);
	const float lost = (1.f - PnBareKeep(at, mexDefs[0], float(ai.frame) / float(SECOND), H, SpotM())) * held;
	const float rG = (Catalog::gLandRange[gd] > 0.f) ? Catalog::gLandRange[gd] : lightR;
	const float sG = MexStreamM(at, rG) / MexWorthHorizon()
			+ ((ai.GetTunable("apex_open_kept", 1.f) > 0.f) ? PnOpenStreamM(at, rG) : 0.f);
	const float bldG = PnBldRaidM(at, rG, mexDefs[0]) * BareMexHzAt(at) * held;
	return (sG * lost + bldG) * PnGunStop(gd);
}

// the share of the raid wave a gun's fire stops, of the part of it the gun can fire back at
int gGsAt = -1, gGsD = -1;
float gGsV = 0.f;
float PnGunStop(int gd)
{
	// a def's answer does not depend on the spot; the extractor pass asks it for every bare spot
	if ((gGsAt == ai.frame) && (gGsD == gd))
		return gGsV;
	const int lightD = PnGuardDef();
	if ((gd <= 0) || (lightD < 0) || (Catalog::gCostM[lightD] <= 0.f))
		return 0.f;
	const float kG = PfTowerKill(gd);
	const float raidK = PnSpotWave(Catalog::gCostM[lightD]) * PfTowerKill(lightD) / Catalog::gCostM[lightD];
	gGsAt = ai.frame;
	gGsD = gd;
	gGsV = (kG > 0.f) ? ((1.f - PnOutShare(gd)) * kG / (kG + raidK)) : 0.f;
	return gGsV;
}

string gPnGuardTrace = "";
// The extractors and the economy this round's guard offers are priced on, taken once; the pass then prices one
// extractor a step.
int gPmgAltN = 0;   // cheaper guns offered beside the richest, this game
int gPmgD = -1, gPmgN = 0, gPmgCov = 0, gPmgG0 = 0, gPmgV0 = 0;
float gPmgH = 900.f, gPmgGrowK = 0.f, gPmgP = 0.f, gPmgNow = 0.f;
float gPmgBG = 0.f, gPmgBHz = 0.f, gPmgBM = 0.f, gPmgBT = 0.f, gPmgBV = 0.f, gPmgBDs = 0.f, gPmgBDh = 0.f, gPmgBB = 0.f;
string gPmgCovS = "";
array<int> gPmgMexDefs;
array<AIFloat3> gPmgAt;
array<float> gPmgExt, gPmgInc;
bool PnMexGuardsBegin()
{
	gPmgAt.resize(0);
	gPmgExt.resize(0);
	gPmgInc.resize(0);
	gPmgN = 0; gPmgCov = 0; gPmgG0 = 0; gPmgV0 = 0;
	gPmgCovS = "";
	gPmgBG = 0.f; gPmgBHz = 0.f; gPmgBM = 0.f; gPmgBT = 0.f; gPmgBV = 0.f; gPmgBDs = 0.f; gPmgBDh = 0.f; gPmgBB = 0.f;
	gPmgD = PnGuardDef();
	if ((gPmgD < 0) || (gPnUd.length() == 0) || (ai.GetCircuitDef(Id(gPmgD)) is null))
		return false;
	PnArmFill();
	gPmgNow = float(ai.frame) / float(SECOND);
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	gPmgH = (hRaw > 1.f) ? hRaw : 900.f;
	gPmgGrowK = ai.GetTunable("apex_mex_growth", TUNE_MEX_GROWTH);
	gPmgP = EcoPowerM();
	gPmgMexDefs.resize(0);
	PnExtractors(gPmgMexDefs);
	if (gPmgMexDefs.length() == 0)
		return false;
	const array<int>@ rows = MexRows();
	for (uint q = 0; q < rows.length(); ++q) {
		gPmgAt.insertLast(gLPos[uint(rows[q])]);
		gPmgExt.insertLast(gLExtract[uint(rows[q])]);
		gPmgInc.insertLast(gLIncome[uint(rows[q])]);
	}
	return true;
}
void PnMexGuardRow(const uint q0)
{
	const int d = gPmgD;
	if ((d < 0) || (gPnUd.length() == 0))
		return;
	const float r = Brain::LightTowerRange();
	const float bp = Catalog::gBuildPower[gPnUd[0]];
	PnArmFill();
	const float now = gPmgNow, H = gPmgH, growK = gPmgGrowK, P = gPmgP;
	const array<int>@ mexDefs = gPmgMexDefs;
	const bool guardAlts = ai.GetTunable("apex_guard_alts", TUNE_GUARD_ALTS) > 0.f;
	int mexD = -1;
	for (uint q = q0; (q < q0 + 1) && (q < gPmgAt.length()); ++q) {
		const AIFloat3 at = gPmgAt[q];
		// AN EXTRACTOR WITH ITS GUN COUNT IS STILL PRICED, at what its guns cannot hold against the raid wave (below).
		// Skipped once the count was met, one light tower stood for every raid size: from minute 10 BARb's raids took 21
		// extractors a game, 74% with no gun of ours left standing near (12-16 20-minute batch)
		if (!MexUnguardedInReach(at, r) && (++gPmgCov > 0)) {
			float nd = -1.f;
			for (uint t = 0; t < gProtPos[PROT_DEF].length(); ++t) {
				const float dd = gProtPos[PROT_DEF][t].distance2D(at);
				if ((nd < 0.f) || (dd < nd))
					nd = dd;
			}
			gPmgCovS += " " + int(at.x) + "," + int(at.z) + "@" + int(nd);
		}
		const float g = MexStreamM(at, r) / MexWorthHorizon();
		if (g <= 0.f)
			continue;
		float dx = -1.f;
		for (uint k = 0; k < mexDefs.length(); ++k) {
			const float e = abs(Catalog::gExtractsM[mexDefs[k]] - gPmgExt[q]);
			if ((dx < 0.f) || (e < dx) || ((e == dx) && (Catalog::gHealth[mexDefs[k]] < Catalog::gHealth[mexD]))) {
				dx = e;
				mexD = mexDefs[k];
			}
		}
		float lost = 1.f - PnBareKeep(at, mexD, now, H, gPmgInc[q] * IncomeMult() * gPmgExt[q]);
		const float held = PnHeldAt(at, d, r);
		lost *= held;
		const float hz = lost;
		// ...AND THE BUILDINGS IN ITS REACH, lost at the raid rate the extractor is: credited the extractor alone, no seat
		// guarded its base, and BARb's raiders took a lab, plants, 8 solars and nanos by minute 8 (4v4 Comet, 12-19)
		// EVERY GUN WE CAN RAISE HERE, EACH CREDITED WITH WHAT ITS OWN REACH COVERS: offered only the cheapest tower at its
		// range, a Punisher beside an extractor was worth that one extractor though it keeps every stream and building
		// inside 1,245, and light towers were 86% of our guns (114 a game; v0.5.28, pricing reach as area, 51% with 11
		// Punishers and 7.5 heavy lasers; 4v4 Comet 12-20)
		// ...AND WITH THE SHARE OF THE RAID ITS OWN FIRE STOPS: credited with stopping all of it whatever it was, one light
		// tower beat every gun on price and stood alone where the raid killed it (43 finished ones lost a game to v0.5.28's 10)
		const array<int>@ guardGuns = PnLineGuns();
		const float raidK = PnSpotWave(Catalog::gCostM[d]) * PfTowerKill(d) / Catalog::gCostM[d];
		Want c;
		array<Want@> alts;
		float bldKept = 0.f, gain = 0.f;
		string tr = "";
		const uint nGuns = (guardGuns.length() > 0) ? guardGuns.length() : 1;
		const AIFloat3 foeG = PnFoeAt(at);
		const float foeD = OnMap(foeG) ? at.distance2D(foeG) : 0.f;
		for (uint gs = 0; gs < 2 * nGuns; ++gs) {
			const uint gi = gs / 2;
			const int gd = (guardGuns.length() > 0) ? guardGuns[gi] : d;
			const float rG = (Catalog::gLandRange[gd] > 0.f) ? Catalog::gLandRange[gd] : r;
			AIFloat3 site = at;
			if ((gs % 2) == 1) {
				if (foeD <= 1.f)
					continue;
				const float step = ((0.5f * rG) < foeD) ? (0.5f * rG) : foeD;
				site.x += (foeG.x - at.x) * step / foeD;
				site.z += (foeG.z - at.z) * step / foeD;
			}
			const float sG = ((rG > r) || ((gs % 2) == 1)) ? (MexStreamM(site, rG) / MexWorthHorizon()) : g;
			const float bldG = PnBldRaidM(site, rG, mexD) * BareMexHzAt(at) * held;
			const float kG = PfTowerKill(gd);
			const float stopG = (kG > 0.f) ? ((1.f - PnOutShare(gd)) * kG / (kG + raidK)) : 0.f;
			const float gainG = (sG * (1.f + growK * sG / ((P > sG) ? P : sG)) * lost + bldG) * stopG;
			if (gainG <= 0.f)
				continue;
			float hcG = 0.f;
			const float bpG = (gd == d) ? bp : PnStartBP(gd, hcG);
			if (bpG <= 0.f)
				continue;
			Want cg;
			cg.kind = WK_PROTECT;
			@cg.def = Catalog::Def(gd);
			cg.pos = site;
			ValueOf(gd, gainG, 0.f, bpG, cg, false);
			tr += " " + Catalog::Def(gd).GetName() + ":k" + formatFloat(kG, "", 0, 2) + "/s" + formatFloat(stopG, "", 0, 2)
				+ "/g" + formatFloat(gainG, "", 0, 2) + "/m" + int(cg.mCost) + "/t" + int(cg.tCost) + "/v" + formatFloat(cg.value * 1000.f, "", 0, 2);
			if (cg.value > c.value) {
				c = cg;
				gain = gainG;
				bldKept = bldG;
				c.keptM = (sG * lost + bldG) * stopG;
			}
			if (guardAlts && (cg.value > 0.f)) {
				cg.keptM = (sG * lost + bldG) * stopG;
				alts.insertLast(WantCopy(cg));
			}
		}
		if ((gain <= 0.f) && (++gPmgG0 > 0))
			continue;
		if ((c.value <= 0.f) && (++gPmgV0 > 0))
			continue;
		PnOffer(WantCopy(c), PN_ASK, -1, PN_GUARD_STEP);
		// THE GUNS FOR ONE SPOT ARE ALTERNATIVES AT DIFFERENT PRICES: with the dearest alone on the list the spot stood bare
		// for as long as that gun could not be paid for. A cheaper one is offered too when nothing cheaper still beats it.
		for (uint a = 0; a < alts.length(); ++a) {
			if (alts[a].mCost >= c.mCost)
				continue;
			bool beaten = false;
			for (uint b = 0; (b < alts.length()) && !beaten; ++b)
				beaten = (b != a) && (alts[b].mCost <= alts[a].mCost) && ((alts[b].value > alts[a].value)
						|| ((alts[b].value == alts[a].value) && (b < a)));
			if (!beaten) {
				PnOffer(alts[a], PN_ASK, -1, PN_GUARD_STEP);
				++gPmgAltN;
			}
		}
		++gPmgN;
		if (c.def !is null) {
			const int pk = gPnGuardPick.find(c.def.GetName());
			if (pk < 0) { gPnGuardPick.insertLast(c.def.GetName()); gPnGuardPickN.insertLast(1); }
			else ++gPnGuardPickN[pk];
		}
		if (gain > gPmgBG) {
			gPnGuardTrace = "at=" + int(at.x) + "," + int(at.z) + " lost=" + formatFloat(lost, "", 0, 2) + " raidK=" + formatFloat(raidK, "", 0, 2) + " |" + tr;
			gPmgBG = gain;
			gPmgBHz = hz;
			gPmgBB = bldKept;
			gPmgBM = c.mCost;
			gPmgBT = c.tCost;
			gPmgBV = c.value;
			gPmgBDs = gPrLastDispS;
			gPmgBDh = gPrLastDispH;
		}
	}
}
void PnMexGuardsEnd()
{
	if (gPmgD < 0)
		return;
	const float r = Brain::LightTowerRange();
	if (ai.frame >= gPnGuardLogAt) {
		gPnGuardLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: pn-mexguard t=" + ai.teamId + " def=" + Catalog::Def(gPmgD).GetName() + " bare=" + gPmgN + "/" + gPmgAt.length() + " cov=" + gPmgCov + "[r" + int(MexCoverR(r)) + gPmgCovS + "]" + " g0=" + gPmgG0 + " v0=" + gPmgV0
				+ " bestGain=" + formatFloat(gPmgBG, "", 0, 2) + " lost=" + formatFloat(gPmgBHz, "", 0, 2) + " bld=" + formatFloat(gPmgBB, "", 0, 2) + " m=" + int(gPmgBM) + " t=" + int(gPmgBT) + " dispS=" + int(gPmgBDs) + " dispH=" + int(gPmgBDh) + " v=" + formatFloat(gPmgBV * 1000.f, "", 0, 1)
				+ " alts=" + gPmgAltN + " picks=" + PnGuardPicks());
		AiLog("apex: pn-guntrace t=" + ai.teamId + " " + gPnGuardTrace);
		gPnGuardPick.resize(0);
		gPnGuardPickN.resize(0);
	}
}

// A LINE ACROSS THE MIDDLE KEEPS OUR HALF (his 12-16): slots across the map halfway to their start, a light tower's
// reach and a half apart; each keeps its share of every spot on our side, for what the guns already there cannot hold
// against their wave. Spread beside each extractor, our tower metal was a fifth of BARb's and our army bled pushing
// into their defended middle (80 games: 7,140 army metal lost in minutes 10-20 to their 3,910).
int gPnFrontLogAt = 0;
const string TV_FL_HX = "flhx";
const string TV_FL_HZ = "flhz";
const string TV_FL_AT = "flat";
const string TV_FL_IN = "flin";
const string TV_FL_HOLD = "flhold";
array<Id>@ gFlMates = null;
bool gPnFrontOk = false;
array<AIFloat3> gPnFrontSlots;
uint gPnFrontFwdFrom = 0;
int gPnFwdGuns = 0;
bool PnFrontSlotAt(const AIFloat3& in p)
{
	for (uint i = 0; i < gPnFrontSlots.length(); ++i)
		if (gPnFrontSlots[i].distance2D(p) < 128.f)
			return true;
	return false;
}
AIFloat3 gPnFrontMid, gPnFrontAx, gPnFrontBase;
float gPnFrontHold = 0.f;
// The share of an extractor's loss the line lets through: a raid passes at its weakest slot, so what stands behind
// it is held by that slot's chance; in front of the line, or with no line, all of it (his 12-16: covered once the line
// stands, and still some guns behind it as insurance).
float PnLineLets(const AIFloat3& in p)
{
	if (!gPnFrontOk)
		return 1.f;
	const AIFloat3 v = p - gPnFrontMid;
	return (v.x * gPnFrontAx.x + v.z * gPnFrontAx.z < 0.f) ? (1.f - gPnFrontHold) : 1.f;
}
// Every gun of ours a line slot can take: ground-hitting, static, not a superweapon, buildable by a hand we own.
array<int> gPnLineGuns;
int gPnLineGunsStamp = -1;
const array<int>@ PnLineGuns()
{
	if (gPnLineGunsStamp == gOwnStamp)
		return gPnLineGuns;
	gPnLineGunsStamp = gOwnStamp;
	gPnLineGuns.resize(0);
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !CanBuildEver(d) || Catalog::gMobile[d] || Catalog::gBuilder[d] || Catalog::gStock[d]
				|| !Catalog::gHitsLand[d] || (Catalog::gCostM[d] <= 0.f) || (ProtClassOf(d) != PROT_DEF) || IsSuperWeapon(d))
			continue;
		float hc = 0.f;
		if (PnStartBP(d, hc) > 0.f)
			gPnLineGuns.insertLast(d);
	}
	return gPnLineGuns;
}
void PnFrontLine()
{
	gPnFrontOk = false;
	const int d = PnGuardDef();
	if ((d < 0) || (gPnUd.length() == 0) || !Builder::gHomeSet)
		return;
	AIFloat3 foe = aiSetupMgr.GetEnemyBoxCentre();
	if (!OnMap(foe))
		foe = Front::FoeAnchor();
	if (!OnMap(foe))
		return;
	CCircuitDef@ def = ai.GetCircuitDef(Id(d));
	const AIFloat3 home = Builder::gHomePos;
	// ONE LINE FOR THE TEAM (his 8v8 watch, 12-17): drawn by each seat alone, every seat spread its own extractors over a
	// line the width of the map, 18-23 slots at 0.1-1.4 m/s each, and none was built while they took 30 spots on our half.
	// The team's starts set the line, each seat builds the slots nearest its own start, and every slot is worth its share
	// of what the whole team has behind it.
	ai.PublishTeamValue(TV_FL_HX, home.x);
	ai.PublishTeamValue(TV_FL_HZ, home.z);
	ai.PublishTeamValue(TV_FL_AT, float(ai.frame));
	array<float> seatX = {home.x}, seatZ = {home.z};
	array<int> seatT = {ai.teamId};
	if (gFlMates is null)
		@gFlMates = ai.GetTeamIds();
	for (uint m = 0; (gFlMates !is null) && (m < gFlMates.length()); ++m) {
		const int t = int(gFlMates[m]);
		const float at = ai.ReadTeamValue(t, TV_FL_AT, -1.f);
		if ((t == ai.teamId) || (at < 0.f) || (float(ai.frame) - at > 60.f * float(SECOND)))
			continue;
		seatT.insertLast(t);
		seatX.insertLast(ai.ReadTeamValue(t, TV_FL_HX, home.x));
		seatZ.insertLast(ai.ReadTeamValue(t, TV_FL_HZ, home.z));
	}
	AIFloat3 base(0.f, 0.f, 0.f);
	for (uint m = 0; m < seatX.length(); ++m) {
		base.x += seatX[m] / float(seatX.length());
		base.z += seatZ[m] / float(seatX.length());
	}
	AIFloat3 ax = foe - base;
	if ((def is null) || (ax.SqLength2D() < 1.f))
		return;
	ax.SafeNormalize2D();
	const AIFloat3 across(-ax.z, 0.f, ax.x);
	const AIFloat3 mid = (base + foe) * 0.5f;
	const float r = Brain::LightTowerRange();
	const float pitch = 1.5f * ((r > 64.f) ? r : 64.f);
	// what stands behind it, not the ground it could take: valued for every spot on our half, built or not, the line
	// outbid the extractors that make the income it keeps (20 games: metal at minute 20 58 -> 14)
	int nOur = 0;
	float own = 0.f;
	const array<int>@ rows = MexRows();
	for (uint q = 0; q < rows.length(); ++q) {
		const AIFloat3 mp = gLPos[uint(rows[q])];
		if ((mp.x - mid.x) * ax.x + (mp.z - mid.z) * ax.z < 0.f) {
			own += gLIncome[uint(rows[q])] * IncomeMult() * gLExtract[uint(rows[q])];
			++nOur;
		}
	}
	ai.PublishTeamValue(TV_FL_IN, own);
	float behind = own;
	for (uint m = 1; m < seatT.length(); ++m)
		behind += ai.ReadTeamValue(seatT[m], TV_FL_IN, 0.f);
	if (behind <= 0.f)
		return;
	CCircuitDef@ con = Catalog::Def(gPnUd[0]);
	// TWO ROWS (his 12-21: as far forward as it can be built, otherwise closer): the middle, and halfway back to our
	// seats. One row cut into lanes left a seat two slots, the first constructor out took both and the commander built
	// solars at home; the near row is the constructors' walk, the far one his
	array<AIFloat3> slots;
	int nRow0 = 0;
	for (int row = 0; row < 2; ++row) {
		const AIFloat3 c = (row == 0) ? mid : ((base + mid) * 0.5f);
		for (int side = -1; side <= 1; side += 2) {
			for (int k = (side < 0) ? 0 : 1; k < 64; ++k) {
				const AIFloat3 p = c + across * (float(side * k) * pitch);
				if (!OnMap(p))
					break;
				if ((con !is null) && ai.CanDefReach(con, home, p)) {
					slots.insertLast(p);
					if (row == 0)
						++nRow0;
				}
			}
		}
	}
	if ((slots.length() == 0) || (nRow0 == 0))
		return;
	PnArmFill();
	const float now = float(ai.frame) / float(SECOND);
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float H = (hRaw > 1.f) ? hRaw : 900.f;
	const int mexD = (gPnMexDefs.length() > 0) ? gPnMexDefs[0] : d;
	const float share = behind / float(nRow0);
	const float cr = MexCoverR(r);
	// THE LINE FACES THEIR ARMY, AND A GUN IS WORTH WHAT IT STOPS OF IT: every slot was credited with the whole leak
	// whichever gun filled it, so the cheapest light tower won every slot on price and no advanced gun stood in a
	// 35-minute 8v8 with 40 fusions (his 12-19; v0.5.28 put 47% of its gun metal after T2 into advanced guns, we 7%).
	// The wave is their army at our share of the answer, in light-tower kill; each gun is credited the leak it closes.
	RiskFill();
	const float refK = PfTowerKill(d);
	const float refKpm = (Catalog::gCostM[d] > 0.f) ? (refK / Catalog::gCostM[d]) : 0.f;
	// their army as it stands: a floor of two towers' metal priced a wave before they had one, and the commander's first
	// job was a tower 2,600 out at mid-map 6 s in (Tangerine 12-19, 3 extractors at minute 5 to v0.5.28's 11)
	const float waveM = gRkHost;
	const float waveK = waveM * refKpm;
	const array<int>@ guns = PnLineGuns();
	int n = 0;
	float bestG = 0.f, bestCov = 0.f, minHold = -1.f;
	string bestGun = "-", topGun = "-";
	float topV = 0.f;
	int nMine = 0;
	// EACH SEAT HOLDS ITS LANE (his 12-21): a slot belongs to the seat standing nearest it across the axis, so a seat
	// fortifies straight ahead of its own start. Strips of equal width in seat order gave the second of two top seats the
	// upper middle, and its commander walked down to the centre (his 12-21: toward the middle, both ways). By nearest
	// start in the plane two back seats of four had no slot; with every seat pricing every slot all drifted to the middle
	array<float> seatA;
	for (uint m = 0; m < seatX.length(); ++m)
		seatA.insertLast((seatX[m] - mid.x) * across.x + (seatZ[m] - mid.z) * across.z);
	// THE LINE GROWS FORWARD WITH THE ARMY: both rows stop at the middle and a slot is worth only the income behind the
	// middle, so what we hold past it was worth nothing to any row (4v4 Comet 12-29, minutes 16-20: 26-31% of the army
	// and 2-4 extractors past the middle, no gun; 8v8: 3 of 344 guns past it). A third row stands at the depth past the
	// middle where our extractors between the middle and the row, times the share of our army level with the row or
	// ahead of it, come to the most; its slots share that.
	const uint fwdFrom = slots.length();
	float fwdShare = 0.f, fwdInc = 0.f, fwdScr = 0.f, fwdU = 0.f;
	int fwdMine = 0;
	{
		float armyAll = 0.f;
		for (uint i = 0; i < gScrPm.length(); ++i)
			armyAll += gScrPm[i];
		const float span = foe.distance2D(mid);
		array<float> cu, cv, ci, cs;
		for (float u = pitch; (armyAll > 0.f) && (u < span); u += pitch) {
			float inc = 0.f, ahead = 0.f;
			for (uint q = 0; q < rows.length(); ++q) {
				const AIFloat3 mp = gLPos[uint(rows[q])];
				const float dq = (mp.x - mid.x) * ax.x + (mp.z - mid.z) * ax.z;
				if ((dq >= 0.f) && (dq <= u))
					inc += gLIncome[uint(rows[q])] * IncomeMult() * gLExtract[uint(rows[q])];
			}
			if (inc <= 0.f)
				continue;
			for (uint i = 0; i < gScrPm.length(); ++i)
				if ((gScrPx[i] - mid.x) * ax.x + (gScrPz[i] - mid.z) * ax.z >= u - 0.5f * pitch)
					ahead += gScrPm[i];
			if (ahead <= 0.f)
				continue;
			cu.insertLast(u);
			cv.insertLast(inc * ahead / armyAll);
			ci.insertLast(inc);
			cs.insertLast(ahead / armyAll);
		}
		// the best depth that has ground of ours to build on
		while (fwdMine == 0) {
			int bi = -1;
			for (uint i = 0; i < cv.length(); ++i)
				if ((cv[i] > 0.f) && ((bi < 0) || (cv[i] > cv[uint(bi)])))
					bi = int(i);
			if (bi < 0)
				break;
			const AIFloat3 c = mid + ax * cu[uint(bi)];
			for (int side = -1; side <= 1; side += 2) {
				for (int k = (side < 0) ? 0 : 1; k < 64; ++k) {
					const AIFloat3 p = c + across * (float(side * k) * pitch);
					if (!OnMap(p))
						break;
					const float a = (p.x - mid.x) * across.x + (p.z - mid.z) * across.z;
					const float my = abs(a - seatA[0]);
					bool mine = true;
					for (uint m = 1; mine && (m < seatA.length()); ++m) {
						const float om = abs(a - seatA[m]);
						if ((om < my) || ((om == my) && (seatT[m] < ai.teamId)))
							mine = false;
					}
					if (mine && (con !is null) && ai.CanDefReach(con, home, p)) {
						slots.insertLast(p);
						++fwdMine;
					}
				}
			}
			if (fwdMine > 0) {
				fwdU = cu[uint(bi)];
				fwdInc = ci[uint(bi)];
				fwdScr = cs[uint(bi)];
				fwdShare = cv[uint(bi)] / float(fwdMine);
			}
			cv[uint(bi)] = 0.f;
		}
	}
	gPnFrontFwdFrom = fwdFrom;
	for (uint s = 0; s < slots.length(); ++s) {
		const AIFloat3 at = slots[s];
		const float a = (at.x - mid.x) * across.x + (at.z - mid.z) * across.z;
		const float my = abs(a - seatA[0]);
		bool mine = true;
		for (uint m = 1; mine && (m < seatA.length()); ++m) {
			const float om = abs(a - seatA[m]);
			if ((om < my) || ((om == my) && (seatT[m] < ai.teamId)))
				mine = false;
		}
		if (!mine)
			continue;
		++nMine;
		const float lost = 1.f - PnBareKeep(at, mexD, now, H, SpotM());
		float standK = 0.f;
		PfRebuild();
		for (uint t = 0; t < gPfTwPos.length(); ++t)
			if (gPfTwPos[t].distance2D(at) < cr)
				standK += gPfTwKill[t];
		float coverK = standK;
		for (uint k = 0; k < gPn.length(); ++k) {
			PnProj@ g2 = gPn[k];
			if ((g2.w.kind == WK_PROTECT) && (g2.t !is null) && !g2.t.IsDead() && (g2.t.GetBuildPos().distance2D(at) < cr))
				coverK += PfTowerKill(int(g2.w.def.id));
		}
		// a slot holds against their wave by its guns' share of the two: never certain, a bigger push can come
		if (waveK <= 0.f)
			continue;
		const float hold = standK / (standK + waveK);
		if ((s < fwdFrom) && ((minHold < 0.f) || (hold < minHold)))
			minHold = hold;
		const float leak = waveK / (coverK + waveK);
		// THE OPEN GROUND IT HOLDS (his 12-21: territory, cut them off from most of the map): a gun keeps the open spots
		// in its reach for whoever builds there, at their stream and the same leak it takes off; read only as what stands
		// behind it, the line was worth two or three extractors' income at minute 3 and no seat went forward without the
		// spend-share push, which put towers before extractors
		array<float> openD, openY;
		float gunR = 0.f;
		for (uint gi = 0; gi < guns.length(); ++gi)
			gunR = (Catalog::gLandRange[guns[gi]] > gunR) ? Catalog::gLandRange[guns[gi]] : gunR;
		if ((gMsHeld.length() == gAllSpots.length()) && (gAllSpotInc.length() == gAllSpots.length())) {
			for (uint q = 0; q < gAllSpots.length(); ++q) {
				if (gMsHeld[q] != 0)
					continue;
				const float dq = gAllSpots[q].distance2D(at);
				if (dq > gunR)
					continue;
				const float yq = gAllSpotInc[q] * IncomeMult() * Catalog::gExtractsM[mexD];
				const float lq = 1.f - PnBareKeep(gAllSpots[q], mexD, now, H, yq);
				if (yq * lq > 0.f) {
					openD.insertLast(dq);
					openY.insertLast(yq * lq);
				}
			}
		}
		Want best;
		float bestGainHere = 0.f;
		for (uint gi = 0; gi < guns.length(); ++gi) {
			const int g = guns[gi];
			float hc = 0.f;
			const float bpG = PnStartBP(g, hc);
			const float kG = PfTowerKill(g);
			if ((bpG <= 0.f) || (kG <= 0.f))
				continue;
			// ...at the share a basic tower keeps beside an advanced gun we can afford that outranges and outkills it, the
			// market's own discount (0.18 for the heavy laser tower against a Bulwark at minute 25, Supreme Isthmus 12-19)
			// ...over every slot its reach covers: credited the one it stands at, an advanced gun never paid its price and
			// nothing was offered from minute 20 to 25 of a Tangerine 1v1 (12-19) with their wave growing 1.5k -> 4k
			float reachN = 0.f;
			for (uint s2 = 0; s2 < slots.length(); ++s2)
				if (((s2 < fwdFrom) == (s < fwdFrom)) && (slots[s2].distance2D(at) <= Catalog::gLandRange[g]))
					reachN += 1.f;
			float openG = 0.f;
			for (uint q = 0; q < openD.length(); ++q)
				if (openD[q] <= Catalog::gLandRange[g])
					openG += openY[q];
			const float gain = (((s < fwdFrom) ? share : fwdShare) * ((reachN > 1.f) ? reachN : 1.f) * lost + openG) * (leak - waveK / (coverK + kG + waveK))
					* (1.f - PnOutShare(g)) * TeamObsShare(g);
			if (gain <= 0.f)
				continue;
			Want c;
			c.kind = WK_PROTECT;
			@c.def = Catalog::Def(g);
			c.pos = at;
			ValueOf(g, gain, 0.f, bpG, c, false);
			if (c.value > best.value) {
				best = c;
				bestGainHere = gain;
			}
		}
		if ((best.def !is null) && (best.value * 1000.f > topV) && (best.value > 0.f)) { topV = best.value * 1000.f; topGun = best.def.GetName(); }
		if ((best.def is null) || (best.value <= 0.f))
			continue;
		Want@ c = WantCopy(best);
		c.keptM = bestGainHere;
		PnOffer(c, PN_ASK, -1, PN_GUARD_STEP);
		++n;
		if (bestGainHere > bestG) {
			bestG = bestGainHere;
			bestGun = best.def.GetName();
			bestCov = coverK;
		}
	}
	// the line lets through at its weakest slot, whoever owns it; a seat with no slot of its own holds nothing back
	float hold = (nMine > 0) ? ((minHold > 0.f) ? minHold : 0.f) : 1.f;
	ai.PublishTeamValue(TV_FL_HOLD, hold);
	for (uint m = 1; m < seatT.length(); ++m) {
		const float h2 = ai.ReadTeamValue(seatT[m], TV_FL_HOLD, 0.f);
		if (h2 < hold)
			hold = h2;
	}
	gPnFrontOk = true;
	gPnFrontMid = mid;
	gPnFrontBase = base;
	gPnFrontSlots = slots;
	gPnFrontAx = ax;
	gPnFrontHold = hold;
	if (ai.frame >= gPnFrontLogAt) {
		gPnFrontLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: pn-front t=" + ai.teamId + " seats=" + seatX.length() + " slots=" + slots.length() + " mine=" + nMine + " offered=" + n + " our=" + nOur
				+ " behind=" + formatFloat(behind, "", 0, 1) + " share=" + formatFloat(share, "", 0, 2) + " wave=" + int(waveM) + " waveK=" + int(waveK) + " guns=" + guns.length() + " gun=" + bestGun + " top=" + topGun + ":" + formatFloat(topV, "", 0, 3)
				+ " bestGain=" + formatFloat(bestG, "", 0, 2) + " bestCovK=" + int(bestCov) + " hold=" + formatFloat(gPnFrontHold, "", 0, 2) + " mid=" + int(mid.x) + "," + int(mid.z)
				+ " fwd=" + int(fwdU) + " fwdInc=" + formatFloat(fwdInc, "", 0, 1) + " fwdArmy=" + formatFloat(fwdScr, "", 0, 2) + " fwdSlots=" + fwdMine + " fwdShare=" + formatFloat(fwdShare, "", 0, 2));
	}
}

// THE HANDS A STANDING PLANT OF OURS MAKES COUNT AS HANDS THE PLAN CAN HAVE: an upgrade only they can start was no
// project until one of them stood, the plan's need for advanced hands is counted from those projects, so the finished
// advanced lab priced its first constructor at 0 (prodrank armack:cut g0.000 with 413 m/s of upgrades open), ordered
// nothing for 1.7 min and the first upgrade started 3.8 min after the lab (Comet eco game 12-28, bank full 87%).
array<int> gPnMake;
void PnMakeable()
{
	gPnMake.resize(0);
	if (ai.GetTunable("apex_plan_makehands", 1.f) <= 0.f)
		return;
	for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
		CCircuitUnit@ f = Factory::gFacUnits[fi];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
		for (uint q = 0; q < pr.length(); ++q) {
			const int d = pr[q];
			if (!Catalog::gAvailable[d] || !Catalog::gMobile[d] || !Catalog::gBuilder[d] || (Catalog::gBuildPower[d] <= 0.f)
				|| (gOwnCount[d] > 0) || (gPnMake.find(d) >= 0))
				continue;
			gPnMake.insertLast(d);
		}
	}
}

// The best build power among the builder types our plants make and we do not yet own that can start d.
float PnMakeBP(int d, float &out costM)
{
	float bp = 0.f;
	costM = 0.f;
	CCircuitDef@ dd = Catalog::Def(d);
	for (uint i = 0; i < gPnMake.length(); ++i) {
		if (!Catalog::Def(gPnMake[i]).CanBuild(dd))
			continue;
		if (Catalog::gBuildPower[gPnMake[i]] > bp) {
			bp = Catalog::gBuildPower[gPnMake[i]];
			costM = Catalog::gCostM[gPnMake[i]];
		}
	}
	return bp;
}

void PnExtractors(array<int>& out defs)
{
	defs.resize(0);
	for (uint i = 0; i < gPnUd.length(); ++i) {
		const array<int>@ b = Catalog::BuildsOf(gPnUd[i]);
		for (uint k = 0; k < b.length(); ++k) {
			const int d = b[k];
			if (Catalog::gAvailable[d] && (Catalog::gExtractsM[d] > 0.f) && (defs.find(d) < 0))
				defs.insertLast(d);
		}
	}
	PnMakeable();
	for (uint i = 0; i < gPnMake.length(); ++i) {
		const array<int>@ b = Catalog::BuildsOf(gPnMake[i]);
		for (uint k = 0; k < b.length(); ++k) {
			const int d = b[k];
			if (Catalog::gAvailable[d] && (Catalog::gExtractsM[d] > 0.f) && (defs.find(d) < 0))
				defs.insertLast(d);
		}
	}
}

// EVERY OPEN SPOT IS A PROJECT, priced from the base: the walk is the assigned hand's, charged at assignment.
// AN EXTRACTOR DRAWS ENERGY FOR AS LONG AS IT STANDS: its upkeep, and its cloak once the C++ holds it cloaked. Unpriced,
// a cloaked extractor's 15 E/s (half its metal at our spend ratio) read free, and 25 stood by minute 20 (Carrot 12-14)
float ExtractDrainM(int d)
{
	float e = Catalog::gUpkeepE[d] - Catalog::gConvCapacity[d];
	if ((Catalog::gCloakE[d] > 0.f) && (Catalog::gCloakE[d] < 0.1f * Eco::EInc()))
		e += Catalog::gCloakE[d];
	if (e <= 0.f)
		return 0.f;
	const float fl = EPriceFloor();
	return e * ((gPoolMPerE > fl) ? gPoolMPerE : fl);
}

// ON A METAL FIELD AN EXTRACTOR STANDS FLUSH BESIDE HOME, where converters go (execute.as takes spotId -1 there), priced
// as a spot is: the spot table is a sample one point per 400-850 elmos, and offered only those the hands walked 74% of
// minutes 2-6 while v0.5.28 packed 24 extractors 64 elmos apart within 650 of its start (Full Metal Plate 12-18)
int gPnFieldLogAt = 0;
void PnFieldMex(const array<int>@ mexDefs)
{
	CCircuitUnit@ rep = null;
	for (uint i = 0; (i < gPnUd.length()) && (rep is null); ++i)
		@rep = PnRep(gPnUd[i]);
	if (rep is null)
		return;
	const AIFloat3 farm = EcoSiteFor(rep);
	if (!OnMap(farm))
		return;
	AIFloat3 pos = farm;
	int going = 0;
	for (uint i = 0; i < gPn.length(); ++i) {
		if ((gPn[i].w.kind == WK_MEX) && (gPn[i].w.spotId < 0) && (gPn[i].t !is null) && !gPn[i].t.IsDead())
			++going;
	}
	const float inc = ai.MetalFieldIncome() * IncomeMult();
	const float power = EcoPowerM();
	const float growK = ai.GetTunable("apex_mex_growth", TUNE_MEX_GROWTH);
	Want best;
	for (uint k = 0; k < mexDefs.length(); ++k) {
		const int d = mexDefs[k];
		if (!Catalog::StandsAt(d, pos))
			continue;
		float conM = 0.f;
		const float bp = PnCheapBP(d, conM);
		if (bp <= 0.f)
			continue;
		const float bSec = Catalog::BuildSecondsAt(d, EffBP(bp));
		const float raw = inc * Catalog::gExtractsM[d];
		const float net = raw - ExtractDrainM(d);
		if (net <= 0.f)
			continue;
		float gain = net * (1.f + growK * net / ((power > net) ? power : net));
		const float surv = StreamSurvivalOver(pos, bSec);
		gain *= surv;
		const float real = MRealizeShare(raw, bSec);
		gain *= real;
		gain += IncomeAccelM(raw) * surv * real;
		gain *= MapShareMul();
		Want c;
		ValueOf(d, gain, 0.f, bp, c, true, 0.f, EcoReturnOn());
		if (c.value > best.value) {
			best = c;
			best.kind = WK_MEX;
			@best.def = Catalog::Def(d);
			best.pos = pos;
			best.spotId = -1;
		}
	}
	if (ai.frame >= gPnFieldLogAt) {
		gPnFieldLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: pn-fieldmex t=" + ai.teamId + " at=" + int(pos.x) + "," + int(pos.z)
			+ " gain=" + formatFloat(best.gain, "", 0, 2) + " v=" + formatFloat(best.value * 1000.f, "", 0, 2));
	}
	if ((best.def is null) || (best.value <= 0.f) || PlFailed(best))
		return;
	// AS MANY AS THE PLAN'S NEXT BATCH TAKES, each at its own flush cell: offered one at a time the plan held one
	// extractor project and read two constructors as enough, the labs made 33 army to 2 hands by minute 5 and v0.5.28
	// 13 to 12 (Full Metal Plate 12-18)
	int want = EtaBatchN(best.gain, power);
	const int planWant = want;
	{
		const float lk = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
		const float cm = Catalog::gCostM[int(best.def.id)];
		const int paid = (cm > 1.f) ? int((Eco::MCur() + Eco::MInc() * ((lk > 1.f) ? lk : 30.f)) / cm) : 0;
		if (paid > want)
			want = paid;
		const float ce = Catalog::gCostE[int(best.def.id)];
		const int paidE = (ce > 1.f) ? int((Eco::ECur() + Eco::EInc() * ((lk > 1.f) ? lk : 30.f)) / ce) : want;
		if (paidE < planWant)
			Economy::gECutMex += planWant - ((paidE > 1) ? paidE : 1);
		if (paidE < want)
			want = (paidE > 1) ? paidE : 1;
	}
	const int fx = Catalog::gFootX[int(best.def.id)];
	const float step = 16.f * float((fx > 0) ? fx : 3);
	for (int j = 0; j < want; ++j) {
		const int slot = going + j;
		Want@ w = WantCopy(best);
		w.pos = farm;
		w.pos.x += step * float(slot % 4);
		w.pos.z += step * float(slot / 4);
		if (OnMap(w.pos))
			PnOffer(w, PN_MEX, -1, -1);
	}
}

// A SPOT ONLY THE COMMANDER CAN REACH BEFORE THEIRS IS WORTH ITS STREAM TWICE (his 12-21: their commander walked
// to our side and built an extractor and towers beside us while ours helped the lab, 70 income to their 85 at minute
// 4): taken, it is ours and denied to them; left, theirs for the game. Their commander leaves home when ours did (the
// first plant's start, mirrored) and walks; ours walks from where he stands; a constructor of ours comes after the lab,
// its build and its walk. The share of that race only the commander wins is what taking it now adds; spots our
// constructors reach in time, and spots their commander reaches first, gain nothing.
float PnRaceShare(const AIFloat3& in pos)
{
	CCircuitUnit@ com = Builder::gComm;
	if ((gPnComDef <= 0) || (com is null) || !Builder::gHomeSet || (Catalog::gSpeed[gPnComDef] <= 1.f))
		return 0.f;
	const float dFoe = PnFoeDistAt(pos);
	if (dFoe < 0.f)
		return 0.f;
	const float now = float(ai.frame) / float(SECOND);
	const float vC = Catalog::gSpeed[gPnComDef];
	const float tThem = PnArriveFrom() + dFoe / vC;
	const float tCom = now + com.GetPos(ai.frame).distance2D(pos) / vC;
	if (tThem <= tCom)
		return 0.f;
	float tCon = -1.f;
	for (uint i = 0; i < gPnUd.length(); ++i) {
		const int ud = gPnUd[i];
		if ((ud == gPnComDef) || (Catalog::gSpeed[ud] <= 1.f))
			continue;
		const float t = now + Builder::gHomePos.distance2D(pos) / Catalog::gSpeed[ud];
		if ((tCon < 0.f) || (t < tCon))
			tCon = t;
	}
	if (tCon < 0.f) {
		int con = -1;
		for (uint i = 0; i < Factory::gFacUnits.length() && (con < 0); ++i) {
			CCircuitUnit@ f = Factory::gFacUnits[i];
			if ((f is null) || (f.circuitDef is null))
				continue;
			const array<int>@ pr = Catalog::BuildsOf(int(f.circuitDef.id));
			for (uint q = 0; q < pr.length(); ++q)
				if (Catalog::gMobile[pr[q]] && Catalog::gBuilder[pr[q]] && (Catalog::gSpeed[pr[q]] > 1.f) && (pr[q] != gPnComDef)) {
					con = pr[q];
					break;
				}
		}
		const float labS = (gPnArmLab[0].length() > 0) ? gPnArmLab[0][0] : 30.f;
		const float conS = (con > 0) ? (Catalog::gBuildTime[con] / 100.f) : 30.f;
		const float vCon = (con > 0) ? Catalog::gSpeed[con] : vC;
		tCon = PnArriveFrom() + ((Factory::gFacUnits.length() > 0) ? 0.f : labS) + conS + Builder::gHomePos.distance2D(pos) / vCon;
		if (tCon < now)
			tCon = now + Builder::gHomePos.distance2D(pos) / vCon;
	}
	if (tThem >= tCon)
		return 0.f;
	if (tCon <= tCom)
		return 0.f;
	return (tCon - tThem) / (tCon - tCom);
}

int gPnMexDefLogAt = 0;
string gPnMexDefLogS = "";
int gPnPairLogAt = 0;
void PnMex(const array<int>@ mexDefs, uint from, uint to)
{
	// on a metal field the spot table is a sample of the field, not its spots: the field extractor (PnFieldMex) is
	// every one of them, as v0.5.28's ProposeMex has it
	if (FieldMexOn())
		return;
	const array<int>@ lidx = LedgerIdx();
	const int lidxN = int(lidx.length());
	const float power = EcoPowerM();
	const float growK = ai.GetTunable("apex_mex_growth", TUNE_MEX_GROWTH);
	const float incMul = IncomeMult();
	const float guardR = Brain::LightTowerRange();
	const float nowS = float(ai.frame) / float(SECOND);
	const float keepHRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float keepH = (keepHRaw > 1.f) ? keepHRaw : 900.f;
	const float conSpd = ((gPnUd.length() > 0) && (Catalog::gSpeed[gPnUd[0]] > 1.f)) ? Catalog::gSpeed[gPnUd[0]] : 50.f;
	for (uint si = from; (si < to) && (si < gAllSpots.length()) && (si < gPtState.length()); ++si) {
		const int st = gPtState[si];
		if ((st == PT_NONE) || (st == PT_ALLY) || (st == PT_BLOCKED))
			continue;
		if ((int(si) < lidxN) ? (lidx[si] >= 0) : (LedgerFind(int(si)) >= 0))
			continue;
		const AIFloat3 pos = gAllSpots[si];
		const float inc = gAllSpotInc[si] * incMul;
		const bool gun = PnGunInReach(pos, guardR);
		const float team = SpotTeamShare(int(si), Builder::gHomePos.distance2D(pos) / conSpd);
		const float race = PnRaceShare(pos);
		Want best;
		for (uint k = 0; k < mexDefs.length(); ++k) {
			const int d = mexDefs[k];
			if (!Catalog::StandsAt(d, pos))
				continue;
			const float keep = gun ? 1.f : PnBareKeep(pos, d, nowS, keepH, inc * Catalog::gExtractsM[d]);
			const float lifeBare = gun ? keepH : gPnBareLife;
			float conM = 0.f;
			const float bp = PnCheapBP(d, conM);
			if (bp <= 0.f)
				continue;
			const float bSec = Catalog::BuildSecondsAt(d, EffBP(bp));
			const float raw = inc * Catalog::gExtractsM[d];
			const float net = raw - ExtractDrainM(d);
			if (net <= 0.f)
				continue;
			float gain = net * (1.f + growK * net / ((power > net) ? power : net));
			const float surv = StreamSurvivalOver(pos, bSec);
			const float risk = gPtRisk[si];
			gain *= surv * (1.f - risk) * team * (1.f + race);
			const float real = MRealizeShare(raw, bSec);
			gain *= real;
			gain += IncomeAccelM(raw) * surv * (1.f - risk) * real;
			gain *= MapShareMul();
			Want c;
			ValueOf(d, gain, 0.f, bp, c, true, risk * conM, EcoReturnOn());
			// A BARE EXTRACTOR KEEPS ONLY ITS LIFE'S SHARE OF THE STREAM; the full stream is bought with the tower beside it.
			// Priced at the full stream bare, every new spot outbid the tower that would keep the last one standing (Red
			// Comet 12-16: 6 lost a game by minute 10, 87% with no tower near; BARb lost 1). The better of the two buys it.
			const int gd = gun ? -1 : PnGuardDef();
			if (!gun && (keep < 1.f)) {
				Want cb;
				ValueOf(d, gain * keep, 0.f, bp, cb, true, risk * conM, EcoReturnOn());
				// ...and the gun keeps only the share of the raid its fire stops, for as long as it stands there itself:
				// credited the whole stream, a light tower was offered on spots 300 from their base and each commander
				// walked his first minutes there (12-21)
				float stopP = (gd >= 0) ? PnGunStop(gd) : 0.f;
				if (stopP > 0.f) {
					const float bareLife = gPnBareLife;
					stopP *= PnBareKeep(pos, gd, nowS, keepH, net * (1.f - keep) * stopP);
					gPnBareLife = bareLife;
				}
				const float keepP = keep + (1.f - keep) * stopP;
				float pairV = 0.f;
				Want cg;
				if (gd >= 0) {
					ValueOf(gd, gain * keepP, 0.f, bp, cg, false);
					const float pc = c.mCost + c.tCost + cg.mCost + cg.tCost;
					pairV = (pc > 0.f) ? (gain * keepP / pc) : 0.f;
				}
				// WHICH HALF OF THE PAIR GOES FIRST is priced: the extractor first may die while its gun is lathed and be
				// bought again by the hand still standing there, the gun first delays the stream by the gun's build. Per
				// second of the gun's build the first costs that rebuy over the extractor's expected life, the second the
				// stream: where raiders are on the spot the gun goes up first (his 12-16)
				bool gunFirst = false;
				if ((gd >= 0) && (pairV > cb.value)) {
					const float life = lifeBare;
					const float rebuyM = Catalog::gCostM[d] + bSec * c.walkSlope;
					gunFirst = (life <= 0.f) || (rebuyM / life > net);
					PnPairNote(int(si), pos, gunFirst);
				}
				// THE PAIR IS ONE PURCHASE: its gun is offered with it, keeping the stream the extractor alone would lose.
				// Offered only once an extractor stood, the gun lost every start to the extractor's rebuy (12-16 20-minute
				// batch: 21 extractor starts to 3 guns a game in minutes 10-20)
				if ((gd >= 0) && (pairV > cb.value)) {
					CCircuitDef@ gdef = ai.GetCircuitDef(Id(gd));
					if (gdef !is null) {
						Want cgo;
						cgo.kind = WK_PROTECT;
						@cgo.def = gdef;
						cgo.pos = pos;
						ValueOf(gd, net * (1.f - keep) * stopP, 0.f, bp, cgo, false);
						cgo.keptM = net * (1.f - keep) * stopP;
						if (cgo.value > 0.f)
							PnOffer(cgo, PN_ASK, -1, PN_GUARD_STEP);
					}
				}
				if ((gd >= 0) && (pairV > cb.value) && !gunFirst) {
					c.mCost += cg.mCost;
					c.tCost += cg.tCost;
					c.gain = gain * keepP;
					c.value = pairV;
				} else {
					c.gain = cb.gain;
					c.value = cb.value;
					c.mCost = cb.mCost;
					c.tCost = cb.tCost;
				}
				if (ai.frame >= gPnPairLogAt) {
					gPnPairLogAt = ai.frame + 20 * SECOND;
					AiLog(Factory::T() + "apex: pn-mexpair t=" + ai.teamId + " spot=" + si + " keep=" + formatFloat(keep, "", 0, 2)
						+ " bareV=" + formatFloat(cb.value * 1000.f, "", 0, 2) + " pairV=" + formatFloat(pairV * 1000.f, "", 0, 2)
						+ " gm=" + int(cg.mCost) + " gt=" + int(cg.tCost) + " m=" + int(c.mCost) + " t=" + int(c.tCost) + " first=" + (gunFirst ? "gun" : "mex"));
				}
			}
			if ((mexDefs.length() > 1) && (ai.frame >= gPnMexDefLogAt)) {
				gPnMexDefLogS += " " + Catalog::Def(d).GetName() + "(raw" + formatFloat(raw, "", 0, 2) + ",drain"
					+ formatFloat(ExtractDrainM(d), "", 0, 2) + ",cloak" + formatFloat(Catalog::gCloakE[d], "", 0, 1)
					+ ",surv" + formatFloat(surv, "", 0, 2) + ",keep" + formatFloat(keep, "", 0, 2) + ",risk" + formatFloat(risk, "", 0, 2) + ",gain"
					+ formatFloat(c.gain, "", 0, 2) + ",m" + int(c.mCost) + ",t" + int(c.tCost) + ",v" + formatFloat(c.value * 1000.f, "", 0, 2) + ")";
				if (k + 1 == mexDefs.length()) {
					AiLog("apex: pn-mexdef t=" + ai.teamId + " spot=" + si + gPnMexDefLogS);
					gPnMexDefLogS = "";
					gPnMexDefLogAt = ai.frame + 30 * SECOND;
				}
			}
			if (c.value > best.value) {
				best = c;
				best.kind = WK_MEX;
				@best.def = Catalog::Def(d);
				best.pos = pos;
				best.spotId = int(si);
			}
		}
		if ((best.def !is null) && (best.value > 0.f))
			PnOffer(WantCopy(best), PN_MEX, -1, -1);
	}
}

// EVERY EXTRACTOR OF OURS A BUILDER WE OWN CAN UPGRADE IS A PROJECT. Our own only: an ally upgrades its own (his
// 12-12 watch: a hand walked into an ally's base to upgrade there).
void PnUp(const array<int>@ mexDefs, uint from, uint to)
{
	float topExt = 0.f;
	int topDef = -1;
	for (uint k = 0; k < mexDefs.length(); ++k) {
		if (Catalog::gExtractsM[mexDefs[k]] > topExt) {
			topExt = Catalog::gExtractsM[mexDefs[k]];
			topDef = mexDefs[k];
		}
	}
	if (topDef < 0)
		return;
	const bool hzOn = ai.GetTunable("apex_mexup_horizon", TUNE_MEXUP_HORIZON) > 0.f;
	const float growK = ai.GetTunable("apex_mex_growth", TUNE_MEX_GROWTH);
	const float incMul = IncomeMult();
	const float upBoost = ai.GetTunable("apex_mexup_boost", TUNE_MEXUP_BOOST);
	const float power = EcoPowerM();
	for (uint li = from; (li < to) && (li < gLSpot.length()); ++li) {
		if ((gLExtract[li] <= 0.f) || (gLExtract[li] >= topExt))
			continue;
		const AIFloat3 pos = gLPos[li];
		if (UpRefused(pos) || NearBlockedDef(pos, topDef))
			continue;
		float surv = -1.f;
		float standDrain = -1.f;
		for (uint k = 0; k < mexDefs.length(); ++k) {
			if (Catalog::gExtractsM[mexDefs[k]] != gLExtract[li])
				continue;
			const float sd = ExtractDrainM(mexDefs[k]);
			if ((standDrain < 0.f) || (sd < standDrain))
				standDrain = sd;
		}
		if (standDrain < 0.f)
			standDrain = 0.f;
		Want best;
		for (uint k = 0; k < mexDefs.length(); ++k) {
			const int d = mexDefs[k];
			if ((Catalog::gExtractsM[d] <= gLExtract[li]) || !Catalog::StandsAt(d, pos))
				continue;
			float conM = 0.f;
			float bp = PnStartBP(d, conM);
			if (bp <= 0.f)
				bp = PnMakeBP(d, conM);
			if (bp <= 0.f)
				continue;
			const float raw = gLIncome[li] * incMul * (Catalog::gExtractsM[d] - gLExtract[li]);
			const float net = raw - (ExtractDrainM(d) - standDrain);
			if (net <= 0.f)
				continue;
			float delta = net * (1.f + growK * net / ((power > net) ? power : net));
			if (surv < 0.f)
				surv = StreamSurvival(pos);
			delta *= surv * upBoost;
			const float real = MRealizeShare(raw, Catalog::BuildSecondsAt(d, EffBP(bp)));
			delta *= real;
			const float accel = IncomeAccelM(raw) * real;
			delta += accel;
			Want c;
			ValueOf(d, delta, 0.f, bp, c, true, 0.f, hzOn);
			c.accelM = accel;
			if (c.value > best.value) {
				best = c;
				best.kind = WK_MEXUP;
				@best.def = Catalog::Def(d);
				best.pos = pos;
				best.spotId = gLSpot[li];
			}
		}
		if ((best.def !is null) && (best.value > 0.f))
			PnOffer(WantCopy(best), PN_UP, -1, -1);
	}
}

// Every other kind: its proposer's best site, asked with a hand of each builder type we own, the asker's walk taken
// back out so the base price is the same for every hand.
Want@ PnAskOne(int ud, int step, CCircuitUnit@ rep)
{
	Want@ w = ProposeStep(step, rep);
	if ((w is null) || (w.def is null) || !OnMap(w.pos) || (w.value <= 0.f) || BbFree(w.kind) || PlFailed(w))
		return null;
	// plants are priced here against each other by what their lathe buys (PnArmyGain); the production brain's one pick
	// dropped every T1 copy while it named the advanced lab, and a second lab stood top-ranked for 10 min unoffered
	if ((w.kind == WK_MEX) || (w.kind == WK_MEXUP))
		return null;
	Want@ c = WantCopy(w);
	const float tOld = c.tCost;
	c.tCost -= c.walkSec * c.walkSlope;
	if (c.tCost < 0.f)
		c.tCost = 0.f;
	c.walkSec = 0.f;
	// the asker's walk and trip come out; every other term of its price stays
	const float base = ((c.tripM > 0.f) && (c.valueRaw > 0.f)) ? c.valueRaw : c.value;
	c.tripM = 0.f;
	c.value = (c.mCost + c.tCost > 0.f) ? (base * (c.mCost + tOld) / (c.mCost + c.tCost)) : base;
	return (c.value > 0.f) ? c : null;
}

// One (builder type, kind) question of the census.
void PnAskItem(uint k)
{
	const uint ns = PN_STEPS.length();
	if (k / ns >= gPnUd.length())
		return;
	const int ud = gPnUd[k / ns];
	CCircuitUnit@ rep = PnRep(ud);
	if (rep is null)
		return;
	Want@ c = PnAskOne(ud, PN_STEPS[k % ns], rep);
	if ((c is null) || (c.value <= 0.f))
		return;
	// A SITE IS A CELL TO START IN, AND A CELL WHOSE BUILD IS UNDER WAY IS TAKEN: the proposer names its best site again
	// until the frame it holds is seen, so the ask after a start matched the start, offered nothing, and the chain of
	// starts stopped until the next round (9 of 29 fusion starts and 19 of 40 turret starts: his 12-27 economy watch,
	// 390 of 1,170 metal a second spent). The next free cell of the def's own grid is offered in its place.
	const bool cells = (c.kind == WK_ENERGY) || (c.kind == WK_NANO) || (c.kind == WK_CONVERT);
	if (!cells) {
		PnOffer(c, PN_ASK, ud, PN_STEPS[k % ns]);
		return;
	}
	const int d = int(c.def.id);
	// GENERATORS COME IN THE LADDER'S BATCH, as field extractors do: asked one site a round, the plan held one wind beside
	// ten extractors at 500 E each, read the list as energy-starved and five hands as enough (Full Metal Plate 12-18:
	// 3-10 constructors at minute 5 to v0.5.28's 11-19)
	const bool gen = (c.kind == WK_ENERGY) && (Catalog::gMakeE[d] > 0.f);
	const int nWant = gen ? EtaBatchN(Catalog::gMakeE[d] * ConvRate(), EcoPowerM()) : 1;
	const int n = gen ? PnPaidN(d, nWant) : 1;
	const uint had = gPn.length();
	const int fx = Catalog::gFootX[d];
	const int fz = Catalog::gFootZ[d];
	float sx = 16.f * float((fx > 0) ? fx : 2);
	float sz = 16.f * float((fz > 0) ? fz : 2);
	if (sx < 80.f)
		sx = 80.f;
	if (sz < 80.f)
		sz = 80.f;
	int made = 0;
	for (int g = 0; (made < n) && (g < 4 * n + 64); ++g) {
		Want@ w = (g == 0) ? c : WantCopy(c);
		if (g > 0) {
			w.pos.x += sx * float(g % 4);
			w.pos.z += sz * float(g / 4);
			if (!OnMap(w.pos))
				continue;
		}
		const int fi = PnFind(w);
		if ((fi >= 0) && (gPn[fi].t !is null) && !gPn[fi].t.IsDead()) {
			gPn[fi].seen = ai.frame;
			gPn[fi].seenRound = gPnRound;
			continue;
		}
		PnOffer(w, PN_ASK, ud, PN_STEPS[k % ns]);
		++made;
	}
	if (ai.frame >= gPnBatchLogAt) {
		gPnBatchLogAt = ai.frame + 20 * SECOND;
		int open = 0, run = 0;
		for (uint i = 0; i < gPn.length(); ++i) {
			if (!(gPn[i].w.def is c.def))
				continue;
			if ((gPn[i].t is null) || gPn[i].t.IsDead())
				++open;
			else
				++run;
		}
		AiLog(Factory::T() + "apex: pn-batch t=" + ai.teamId + " " + c.def.GetName() + " by=" + Catalog::Def(ud).GetName()
			+ " want=" + nWant + " paid=" + n + " new=" + (gPn.length() - had) + " open=" + open + " running=" + run
			+ " at=" + int(c.pos.x) + "," + int(c.pos.z) + " v=" + formatFloat(c.value * 1000.f, "", 0, 1));
	}
}
int gPnBatchLogAt = 0;

// How many of def d the bank and the lookahead's income pay for, in both metal and energy, up to want.
int PnPaidN(int d, int want)
{
	const float lkR = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float lk = (lkR > 1.f) ? lkR : 30.f;
	int n = want;
	const float cm = Catalog::gCostM[d];
	if (cm > 1.f) {
		const int pm = int((Eco::MCur() + Eco::MInc() * lk) / cm);
		if (pm < n)
			n = pm;
	}
	if (n < want)
		Economy::gMCut += want - ((n < 1) ? 1 : n);
	const int nM = n;
	const float ce = Catalog::gCostE[d];
	if (ce > 1.f) {
		const int pe = int((Eco::ECur() + Eco::EInc() * lk) / ce);
		if (pe < n)
			n = pe;
	}
	if (n < nM)
		Economy::gECutGen += ((nM < 1) ? 1 : nM) - ((n < 1) ? 1 : n);
	return (n < 1) ? 1 : n;
}

// A SITED KIND IS ASKED FROM EVERY HAND, not one per type: its best site is the asker's (towers, radar, anti-air rank
// sites by the walk from where the asker stands), so asked from one hand at home, a constructor out at a far extractor
// never saw the tower beside it (his 12-14: the hands that build outlying extractors should guard them; 0.89 of our
// outlying extractor time had no turret reaching it, the release 0.23).
const array<int> PN_SITED = {14, 16, 17};
void PnAskHand(uint k)
{
	const uint ns = PN_SITED.length();
	if (k / ns >= gWorkers.length())
		return;
	CCircuitUnit@ u = gWorkers[k / ns];
	if (u is null)
		return;
	const int ud = int(u.circuitDef.id);
	if ((gPnUd.find(ud) < 0) || (PnRep(ud) is u))
		return;
	// ONE QUESTION PER KIND OF HAND PER PLACE PER ROUND: hands in one memo cell get the same sited answer, and the round
	// reads its answers as one snapshot. Asked hand by hand, 200 constructors in a few clumps priced the same towers 600
	// times a round, the memo missing on every unit born or lost (pn.ask 6.8 s of a 30-minute game).
	const AIFloat3 hp = u.GetPos(ai.frame);
	const float mcK = MemoCellK();
	const string seenKey = ud + "/" + PN_SITED[k % ns] + "/" + int(hp.x / mcK) + "/" + int(hp.z / mcK);
	if (gPnAskSeen.exists(seenKey)) {
		Perf::Note("pn.askdup");
		return;
	}
	gPnAskSeen.set(seenKey, int64(1));
	Want@ c = PnAskOne(ud, PN_SITED[k % ns], u);
	if ((PN_SITED[k % ns] == 14) && Builder::gHomeSet && (ai.frame >= gPnHandLogAt)) {
		const AIFloat3 up = u.GetPos(ai.frame);
		const float dh = up.distance2D(Builder::gHomePos);
		if (dh > 1500.f) {
			gPnHandLogAt = ai.frame + 15 * SECOND;
			Want@ raw = ProposeStep(14, u);
			AiLog(Factory::T() + "apex: pn-hand-ask t=" + ai.teamId + " " + u.circuitDef.GetName() + " #" + u.id + " dHome=" + int(dh)
				+ " raw=" + ((raw is null) ? "none" : (KindName(raw.kind) + ":" + ((raw.def is null) ? "-" : raw.def.GetName())
					+ " dSite=" + int(raw.pos.distance2D(up)) + " fam=" + DefFamAt(raw.pos) + " v=" + formatFloat(raw.value * 1000.f, "", 0, 1)))
				+ " offer=" + ((c is null) ? "none" : formatFloat(c.value * 1000.f, "", 0, 1))
				+ " unguardedNear=" + (MexUnguardedInReach(up, Brain::LightTowerRange()) ? 1 : 0));
		}
	}
	if ((c !is null) && (c.value > 0.f))
		PnOffer(c, PN_ASK, ud, PN_SITED[k % ns]);
}
int gPnHandLogAt = 0;
dictionary gPnAskSeen;

// Finished projects leave; a dead task with nothing standing is a failure at that spot; an open project the base has
// stopped offering leaves after PN_KEEP.
void PnPrune()
{
	for (uint i = 0; i < gPn.length(); ) {
		PnProj@ p = gPn[i];
		if (p.t !is null) {
			if (!p.t.IsDead() && (p.t.target !is null)) {
				p.framePos = p.t.target.GetPos(ai.frame);
				p.framed = true;
			}
			if (!p.t.IsDead() && !p.movedLog && OnMap(p.t.GetBuildPos()) && (p.t.GetBuildPos().distance2D(p.w.pos) > 300.f)) {
				p.movedLog = true;
				AiLog(Factory::T() + "apex: pn-moved t=" + ai.teamId + " p=" + p.id + " " + p.w.def.GetName() + " asked="
					+ int(p.w.pos.x) + "," + int(p.w.pos.z) + " built=" + int(p.t.GetBuildPos().x) + "," + int(p.t.GetBuildPos().z)
					+ " crew=" + Requests::Workers(p.t) + " task=" + int(p.t.GetBuildType()));
			}
			if (!p.t.IsDead()) {
				// AN ORDER NOBODY CARRIES AND NOTHING STANDS FOR is not a project under way: released, it is open again
				// (up to 87 of these stood on 10 hands, each read as owed metal ahead of every new start)
				if ((p.t.target is null) && (ai.frame - p.started > PN_TICK) && (PnCrewBP(p, null) <= 0.f)) {
					IUnitTask@ t = p.t;
					@p.t = null;
					p.hands.resize(0);
					p.seen = ai.frame;
		p.seenRound = gPnRound;
					Requests::gReleasing = true;
					t.Abort();
					Requests::gReleasing = false;
					++gPnBare;
				}
				++i;
				continue;
			}
			if ((ComNearest(int(p.w.def.id), p.w.pos, 96.f, CS_FINISHED) >= 0)
				|| (p.framed && (ComNearest(int(p.w.def.id), p.framePos, 48.f, CS_FINISHED) >= 0))) {
				++gPnDone;
				PnRealEnd(p, "done");
			} else if (ComNearest(int(p.w.def.id), p.w.pos, 96.f, CS_FRAMED) >= 0) {
				// ITS FRAME STANDS: the project is open again at that spot, and the next start there adopts the frame
				// (ExecuteWant); left off the list it decayed (3 T2 lab frames in 8 games).
				++gPnOrphan;
				PnRealEnd(p, "orphan");
				@p.t = null;
				p.hands.resize(0);
				p.orphan = true;
				p.seen = ai.frame;
		p.seenRound = gPnRound;
				++i;
				continue;
			} else if ((p.leaveAt >= 0) && (p.hands.length() == 0)) {
				// A FRAME WE WALKED AWAY FROM DECAYED: nothing is wrong with its ground. Read as a failed site, the first lab
				// left at 18% for a wind was never offered there again and no lab stood in 5 minutes (Full Metal Plate
				// 12-18, Cortex, twice in 12 games)
				PnRealEnd(p, "left");
			} else {
				PlFailNote(p.w);
				++gPnFailed;
				PnRealEnd(p, "failed");
			}
			PnDrop(i);
			continue;
		}
		if (p.orphan && (ComNearest(int(p.w.def.id), p.w.pos, 96.f, CS_FRAMED) >= 0)) {
			p.seen = ai.frame;
			p.seenRound = gPnRound;
		}
		if (gPnRound - p.seenRound > PN_KEEP / PN_TICK) {
			PnDrop(i);
			continue;
		}
		++i;
	}
}

// THE PLAN IS KEPT, NOT REBUILT EVERY TICK. A round is a census of what could be built, a pricing of each project
// against one snapshot of the economy, then the free hands matched and the working ones asked whether to leave; it is
// taken off a fixed slice of each frame, so its cost is flat and a big base makes the round longer, not the frame (his
// 12-13: the whole plan redone every 2 s in one frame was 80-170 ms spikes). A hand that falls idle is matched at once
// from the plan as it stands (PlannerAssign); the first round runs whole so the opening has a plan.
// a slice every PN_SLICE_EVERY frames: the economy's per-frame totals a price reads are taken once per slice and shared by
// the spots priced in it (one spot a frame paid them for every spot, 0.3 ms each)
const double PN_SLICE_US = 2350.0;
const int PN_SLICE_EVERY = 10;
int gPnRound = 0;
int gPnRoundAt = -100000;
int gPnPhase = 0;
int gPnSub = 0;
uint gPnCur = 0;
array<int> gPnMexDefs;
string PnSrcCount()
{
	int m = 0, u = 0, a = 0, r = 0;
	for (uint i = 0; i < gPn.length(); ++i) {
		if (gPn[i].t !is null) ++r;
		else if (gPn[i].src == PN_MEX) ++m;
		else if (gPn[i].src == PN_UP) ++u;
		else ++a;
	}
	return "mex" + m + "/up" + u + "/ask" + a + "/run" + r;
}
// THE PLAN STANDS WHILE WHAT IT WAS MADE FOR STANDS (his 12-28): hands go on taking its rows between rounds as they
// do during one. Rebuilt back to back, 47-94% of a seat's rounds began with the same buildings and builders as the
// last and the planner alone cost 0.42 ms a frame, the whole budget. PN_STAND bounds how old its prices may get.
const int PN_STAND = 20 * SECOND;
int gPnKey = -1, gPnSameN = 0, gPnKeyN = 0, gPnEndAt = -100000;
int gPnKeptAt = -1;
// a row taken, or a hand that found none, is a plan that needs its next rows (kept until a building changed, extractors
// standing at minute 4 fell 15 to 10 on the PC and 15.8 to 11.0 on the Mac, where 8 of 16 games were then lost)
bool gPnUsed = false;
int PnPlanKey()
{
	int k = 0;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int d = own[i];
		if (!Catalog::gMobile[d] || Catalog::gBuilder[d])
			k += gOwnCount[d] * (d * 31 + 7);
	}
	return k;
}
// Hands standing by for the round are build power it costs: the larger their share of ours, the sooner the same work is
// done. At one slice in ten frames a round took 7-12 s in the opening and the commander stood 4-9 s a minute for it.
array<int> gPnHeldUid;
array<int> gPnHeldAt;
float gPnRoundLenS = 0.f;
int gPnHurryN = 0;
bool PnHurryOn() { return ai.GetTunable("apex_pn_hurry", TUNE_PN_HURRY) > 0.f; }
void PnHoldNote(CCircuitUnit@ unit)
{
	if (!PnHurryOn())
		return;
	// with no round running the hand waits for one to begin, and an unchanged plan begins none for PN_STAND
	if ((gPnPhase == 0) && (gPnSub == 0))
		gPnUsed = true;
	const int i = gPnHeldUid.find(int(unit.id));
	if (i >= 0) {
		gPnHeldAt[i] = ai.frame;
		return;
	}
	gPnHeldUid.insertLast(int(unit.id));
	gPnHeldAt.insertLast(ai.frame);
}
int PnSliceEvery()
{
	if ((gPnHeldUid.length() == 0) || !PnHurryOn())
		return PN_SLICE_EVERY;
	float held = 0.f, all = 0.f;
	for (uint i = 0; i < gPnHeldUid.length(); ) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gPnHeldUid[i]));
		if ((u is null) || (ai.frame - gPnHeldAt[i] > 2 * SECOND) || !PnFree(u)) {
			gPnHeldUid.removeAt(i);
			gPnHeldAt.removeAt(i);
			continue;
		}
		held += Catalog::gBuildPower[int(u.circuitDef.id)];
		++i;
	}
	if (held <= 0.f)
		return PN_SLICE_EVERY;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		if (gWorkers[i] !is null)
			all += Catalog::gBuildPower[int(gWorkers[i].circuitDef.id)];
	}
	const float share = (all > held) ? (held / all) : 1.f;
	++gPnHurryN;
	return 1 + int(float(PN_SLICE_EVERY - 1) * (1.f - share) + 0.5f);
}
// seconds to the end of the round: past its usual length it is as likely to run as long again as it already has
float PnRoundRestS()
{
	if ((gPnPhase == 0) && (gPnSub == 0))
		return gPnRoundLenS;
	const float el = float(ai.frame - gPnRoundAt) / float(SECOND);
	const float r = (gPnRoundLenS > el) ? (gPnRoundLenS - el) : (el - gPnRoundLenS);
	return (r > 0.3f) ? r : 0.3f;
}

void PlannerWork()
{
	// the first round runs whole: spent before the commander and the spots are known, it lists nothing and the next one is sliced
	if ((gPnRound == 0) && (ai.frame < PN_TICK) && ((gWorkers.length() == 0) || (gAllSpots.length() == 0)) && PnHurryOn())
		return;
	if ((gPnRound > 0) && ((ai.frame + ai.skirmishAIId) % PnSliceEvery() != 0))
		return;
	const double end = ai.ClockUs() + PN_SLICE_US;
	while (true) {
		if (((gPnPhase != 0) || (gPnSub != 0)) && (gPnRound > 1) && (ai.ClockUs() > end))
			return;
		if (gPnPhase == 0) {
			if (gPnSub == 0) {
				if (ai.frame - gPnRoundAt < PN_TICK)
					return;
				const int pk = PnPlanKey();
				if ((gPnRound > 1) && (pk == gPnKey) && !gPnUsed && (ai.frame - gPnEndAt < PN_STAND)) {
					if (gPnKeptAt != gPnRound) {
						gPnKeptAt = gPnRound;
						++gPnSameN;
					}
					return;
				}
				gPnRoundAt = ai.frame;
				++gPnRound;
				++gPnKeyN;
				gPnUsed = false;
				gPnKey = pk;
				gPnAskSeen.deleteAll();
			}
			double _p = Perf::T0();
			if (gPnSub == 0) {
				PnPrune();
				gPnSub = 1;
			} else if (gPnSub == 1) {
				PnBuilders();
				PnExtractors(gPnMexDefs);
				gPnSub = PnMexGuardsBegin() ? 2 : 3;
				gPnCur = 0;
			} else if (gPnSub == 2) {
				if (gPnCur < gPmgAt.length()) {
					PnMexGuardRow(gPnCur);
					++gPnCur;
				} else {
					PnMexGuardsEnd();
					gPnSub = 3;
				}
			} else if (gPnSub == 3) {
				PnGunNanos();
				PnLineOffers();
				gPnSub = 4;
			} else if (gPnSub == 4) {
				PnFrontLine();
				gPnSub = 5;
			} else {
				RestStandUpdate();
				SpotTableFill();
				gPnSub = 0;
				gPnPhase = 1;
				gPnCur = 0;
			}
			Perf::Add("pn.prune", _p);
			continue;
		}
		double _p = Perf::T0();
		if (gPnPhase == 1) {
			if (gPnCur < gAllSpots.length()) {
				PnMex(gPnMexDefs, gPnCur, gPnCur + 1);
				++gPnCur;
			} else {
				if (FieldMexOn())
					PnFieldMex(gPnMexDefs);
				gPnPhase = 2;
				gPnCur = 0;
			}
			Perf::Add("pn.mex", _p);
		} else if (gPnPhase == 2) {
			if (gPnCur < gLSpot.length()) {
				PnUp(gPnMexDefs, gPnCur, gPnCur + 1);
				++gPnCur;
			} else {
				gPnPhase = 3;
				gPnCur = 0;
			}
			Perf::Add("pn.mex", _p);
		} else if (gPnPhase == 3) {
			const uint nItem = gPnUd.length() * PN_STEPS.length();
			if (gPnCur < nItem) {
				PnAskItem(gPnCur);
				++gPnCur;
				Perf::Add("pn.askitem", _p);
			} else if (gPnCur < nItem + gWorkers.length() * PN_SITED.length()) {
				PnAskHand(gPnCur - nItem);
				++gPnCur;
				Perf::Add("pn.askhand", _p);
			} else {
				gPnPhase = 4;
				gPnCur = 0;
				PnScaleBegin();
			}
			Perf::Add("pn.ask", _p);
		} else if (gPnPhase == 4) {
			if (gPnCur < gPn.length()) {
				PnPriceOne(gPn[gPnCur]);
				const double _ms = (Perf::T0() - _p) / 1000.0;
				if (_ms > 100.0)
					AiLog("apex: pn-slow price " + gPn[gPnCur].w.def.GetName() + " kind=" + gPn[gPnCur].w.kind
						+ " ms=" + int(_ms) + " n=" + gPn.length());
				++gPnCur;
			} else {
				PnScaleEnd();
				gPnPhase = 5;
				gPnCur = 0;
				gMfStage = 0;
			}
			Perf::Add("pn.scale", _p);
		} else if (gPnPhase == 5) {
			if (gMfStage == 0) {
				PnMatchBegin();
			} else if (!PnMatchStep()) {
				gPnPhase = 6;
				gPnCur = 0;
			}
			const double _ms = (Perf::T0() - _p) / 1000.0;
			if (_ms > 50.0)
				AiLog("apex: pn-slow match stage=" + gMfStage + " ms=" + int(_ms) + " hands=" + gMfId.length() + " n=" + gPn.length());
			Perf::Add("pn.match", _p);
		} else {
			if (gPnCur < gPn.length()) {
				PnReleaseOne(gPnCur);
				++gPnCur;
			} else {
				gPnPhase = 0;
				gPnCur = 0;
				gPnEndAt = ai.frame;
				gPnRoundLenS = float(ai.frame - gPnRoundAt) / float(SECOND);
				if (gPnRound % 15 == 1)
					AiLog("apex: pn-round t=" + ai.teamId + " n=" + gPnRound + " sec=" + formatFloat(float(ai.frame - gPnRoundAt) / float(SECOND), "", 0, 1)
						+ " projects=" + gPn.length() + " src=" + PnSrcCount() + " same=" + gPnSameN + "/" + gPnKeyN + " hurry=" + gPnHurryN + PnWalkLog());
				PnLog();
			}
			Perf::Add("pn.release", _p);
		}
	}
}

// The hands on a project: those the planner sent that still hold its task, walking or building, and any other the
// task lists. The asking hand itself is left out, so its score is what joining adds.
// here: only hands already in reach of the frame, the ones lathing it now
float PnCrewBP(PnProj@ p, CCircuitUnit@ me, bool here = false)
{
	float bp = 0.f;
	for (uint i = 0; i < p.hands.length(); ) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(p.hands[i]));
		if ((u is null) || !(u.task is p.t)) {
			p.hands.removeAt(i);
			continue;
		}
		if ((u !is me) && (!here || PnAtFrame(p, u)))
			bp += Catalog::gBuildPower[int(u.circuitDef.id)];
		++i;
	}
	array<CCircuitUnit@>@ us = p.t.GetUnits();
	for (uint i = 0; (us !is null) && (i < us.length()); ++i) {
		if ((us[i] !is null) && (us[i] !is me) && (p.hands.find(int(us[i].id)) < 0) && (!here || PnAtFrame(p, us[i])))
			bp += Catalog::gBuildPower[int(us[i].circuitDef.id)];
	}
	return bp;
}

bool PnAtFrame(PnProj@ p, CCircuitUnit@ u)
{
	const int ud = int(u.circuitDef.id);
	const int d = int(p.w.def.id);
	const float half = 8.f * float((Catalog::gFootX[d] > Catalog::gFootZ[d]) ? Catalog::gFootX[d] : Catalog::gFootZ[d]);
	return u.GetPos(ai.frame).distance2D(p.w.pos) <= Catalog::gBuildDist[ud] + half + 32.f;
}

// What a hand adds to a project after its walk, on the base's scale: a start is the project at this hand's road; a
// help is the project's worth times the share of its remaining time this hand saves, none of it while the metal feed,
// not the lathe, sets the pace.
int gPnENetAt = -1;
float gPnENet = 0.f;
float PnENet()
{
	if (gPnENetAt != ai.frame) {
		gPnENetAt = ai.frame;
		gPnENet = EtaEnergyNet();
	}
	return gPnENet;
}

// THE HAND IS AT STAKE ON THE TRIP TOO: a site was priced for what the building loses there and never for the builder
// sent to it, so the commander took an extractor 1,000 past his start on their half and died at it (Comet 4v4 12-24).
// His own metal, at the loss rate the site runs, for the walk and the build, is on the job's bill.
// THE LOSS RATE IS WHAT HAS DIED THERE, NOT WHAT STANDS THERE: an extractor 64 from their heavy laser tower, up four
// minutes, read 0.65 per thousand a second and the commander died on the way in (Comet 4v4 12-25). The guns in reach
// of the site take the hand's health for the build, and what is built stands only as long as its own health lasts.
int gPnHandRiskLogAt = 0;
float PnHandRiskM(PnProj@ p, int ud, float secs, float buildS)
{
	if (ai.frame - p.handPsAt >= 3 * SECOND) {
		p.handPsAt = ai.frame;
		const bool on = OnMap(p.w.pos);
		p.handPs = on ? HandLossAt(p.w.pos) : 0.f;
		if (on && (gHandLossPlain >= 0.f) && (gHandLossScr > gHandLossPlain)) {
			gPnHandRiskLogAt = ai.frame + 30 * SECOND;
			AiLog(Factory::T() + "apex: hand-risk t=" + ai.teamId + " " + ((p.w.def !is null) ? p.w.def.GetName() : "-") + " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z)
				+ " scr=" + formatFloat(ArmyScreen(p.w.pos), "", 0, 2) + " plain=" + formatFloat(gHandLossPlain * 1000.f, "", 0, 2) + " screened=" + formatFloat(gHandLossScr * 1000.f, "", 0, 2));
		}
		p.siteDps = on ? ai.GetEnemyStaticDpsAt(p.w.pos, -1) : 0.f;
	}
	float m = p.handPs * Catalog::gCostM[ud] * secs;
	if (p.siteDps > 0.f) {
		const float hp = Catalog::gHealth[ud];
		const float share = (hp > 1.f) ? (p.siteDps * buildS / hp) : 1.f;
		m += Catalog::gCostM[ud] * ((share < 1.f) ? share : 1.f);
	}
	return m;
}

// A START IS WORTH TO A HAND WHAT IT BRINGS FORWARD OF THE HAND THAT WOULD HAVE IT STANDING FIRST: each hand scored
// a job as if no other could take it, so the commander at the line took a solar 2,684 away at 0.55 and a converter
// 1,933 away at 0.17 with constructors standing beside both sites, and was home from minute 6 (Comet 4v4 12-28).
// When another hand's job in hand, walk and lathe end sooner than this hand's walk and lathe, the score falls by how
// much later this hand is, to nothing at twice as late.
float PnOtherDoneS(PnProj@ p, int uid)
{
	if (ai.frame - p.nearAt > 2 * SECOND) {
		p.nearAt = ai.frame;
		p.nearU = -1;
		p.nearS = -1.f;
		p.nearS2 = -1.f;
		const int d = int(p.w.def.id);
		for (uint k = 0; k < gPnHU.length(); ++k) {
			const int hd = gPnHD[k];
			if ((Catalog::gSpeed[hd] <= 1.f) || !Catalog::Def(hd).CanBuild(p.w.def))
				continue;
			const float busy = gPnHE[k] - float(ai.frame - gPnHF[k]) / float(SECOND);
			const float done = ((busy > 0.f) ? busy : 0.f) + gPnHP[k].distance2D(p.w.pos) / Catalog::gSpeed[hd]
				+ Catalog::BuildSecondsAt(d, Catalog::gBuildPower[hd]);
			if ((p.nearS < 0.f) || (done < p.nearS)) {
				p.nearS2 = p.nearS;
				p.nearS = done;
				p.nearU = gPnHU[k];
			} else if ((p.nearS2 < 0.f) || (done < p.nearS2))
				p.nearS2 = done;
		}
	}
	return (uid == p.nearU) ? p.nearS2 : p.nearS;
}

int gPnNearN = 0, gPnNearZero = 0, gPnNearLogAt = 0;
float PnScore(PnProj@ p, CCircuitUnit@ unit, const AIFloat3 &in at, float speed, float myBP, bool &out help, bool asStart = false)
{
	float s = PnScoreRaw(p, unit, at, speed, myBP, help, asStart);
	if ((s > 0.f) && !help && (p.t is null) && (speed > 1.f) && (ai.GetTunable("apex_near_hand", 1.f) > 0.f)) {
		const float other = PnOtherDoneS(p, int(unit.id));
		const float mine = at.distance2D(p.w.pos) / speed + Catalog::BuildSecondsAt(int(p.w.def.id), myBP);
		if ((other > 0.f) && (mine > other)) {
			const float f = 2.f - mine / other;
			++gPnNearN;
			if (f <= 0.f)
				++gPnNearZero;
			if (ai.frame >= gPnNearLogAt) {
				gPnNearLogAt = ai.frame + 30 * SECOND;
				AiLog("apex: pn-nearhand t=" + ai.teamId + " n=" + gPnNearN + " zero=" + gPnNearZero + " by=" + unit.circuitDef.GetName()
					+ " " + p.w.def.GetName() + " mine=" + int(mine) + " other=" + int(other) + " s=" + formatFloat(s, "", 0, 3)
					+ " f=" + formatFloat((f > 0.f) ? f : 0.f, "", 0, 2));
			}
			s *= (f > 0.f) ? f : 0.f;
		}
	}
	if ((s > 0.f) && (PnGroup(p.w.kind, p.w.spotId) == int(Brain::BUILDPOWER)))
		s *= PnBPFedShare(int(p.w.def.id));
	if ((s > 0.f) && (p.siteDps > 0.f)) {
		const float life = Catalog::gHealth[int(p.w.def.id)] / p.siteDps;
		const float baseS = (gPnEtaMin < ETA_BIG) ? gPnEtaMin : 600.f;
		if (life < baseS)
			s *= life / baseS;
	}
	return s;
}

// THE SHARE OF WHAT THE BUILDS ASK FOR THAT IS NOT PAID, metal or energy, whichever is shorter: income plus the bank
// over the lookahead, against the smoothed pull.
int gPnShortAt = -1;
float gPnShort = 0.f;
float PnShortShare()
{
	if (gPnShortAt == ai.frame)
		return gPnShort;
	gPnShortAt = ai.frame;
	const float lkRaw = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float lk = (lkRaw > 1.f) ? lkRaw : 30.f;
	float u = 0.f;
	const float mp = MPullSmooth();
	if (mp > 1.f) {
		const float pay = SustainedMInc() + Eco::MCur() / lk;
		if (pay < mp)
			u = 1.f - pay / mp;
	}
	const float ep = EPullSmooth();
	if (ep > 1.f) {
		const float pay = Eco::EInc() + Eco::ECur() / lk;
		if ((pay < ep) && (1.f - pay / ep > u))
			u = 1.f - pay / ep;
	}
	gPnShort = u;
	return u;
}

// A LINE WITH NO ENERGY TO RUN ON MAKES NO ARMY: the lab was credited a fed line's army at second 6, the commander
// left his first solar for it, the lab took the starting bank and every frame after it waited on 25 E/s. 74% of the
// first four minutes stalled and 6.6 metal a second at minute 4, against 0-30% and 15-28 where a solar or an
// extractor stood first (Mac, 12 six-minute economy games, 12-27). The share of its cheapest unit's draw that is
// free once the plant's own bill has left the bank.
int gPnPlantFedAt = 0;
float PnPlantFedE(int d)
{
	float draw = 0.f;
	return PnPlantFedDraw(d, draw);
}
float PnPlantFedDraw(int d, float &out draw)
{
	const array<int>@ pr = Catalog::BuildsOf(d);
	draw = -1.f;
	for (uint q = 0; q < pr.length(); ++q) {
		const int pd = pr[q];
		if (!Catalog::gMobile[pd] || !Catalog::gAvailable[pd] || (Catalog::gBuildTime[pd] <= 1.f) || (Catalog::gCostE[pd] <= 0.f))
			continue;
		const float e = Catalog::gBuildPower[d] * Catalog::gCostE[pd] / Catalog::gBuildTime[pd];
		if ((draw < 0.f) || (e < draw))
			draw = e;
	}
	if (draw <= 0.f)
		return 1.f;
	const float lkR = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float lk = (lkR > 1.f) ? lkR : 30.f;
	const float bank = Eco::ECur() - gPnOwedE;
	const float own = Catalog::gCostE[d];
	const float taken = (bank > 0.f) ? ((bank < own) ? bank : own) : 0.f;
	const float free = PnENet() - taken / lk;
	float fed = (free <= 0.f) ? 0.f : ((free >= draw) ? 1.f : (free / draw));
	// Everything on a lathe is paid at one pace, so a plant beside other builds runs at the supply over all the draws. Read
	// as what the builds under way leave over, a seat whose lab was shot had no plant to order for 80 s on 1,040 metal.
	if (ai.GetTunable("apex_plant_share", TUNE_PLANT_SHARE) > 0.f) {
		const float supply = Eco::EInc() + EMakeInFlight() - taken / lk;
		const float pull = EPullSmooth();
		const float sh = (supply > 0.f) ? (supply / (((pull > 0.f) ? pull : 0.f) + draw)) : 0.f;
		fed = (sh < 1.f) ? sh : 1.f;
	}
	if ((fed < 1.f) && (ai.frame >= gPnPlantFedAt)) {
		gPnPlantFedAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: pn-plant-fed t=" + ai.teamId + " " + Catalog::Def(d).GetName() + " fed=" + formatFloat(fed, "", 0, 2)
			+ " free=" + formatFloat(free, "", 0, 1) + " draw=" + formatFloat(draw, "", 0, 1) + " bank=" + int(bank) + " own=" + int(own)
			+ " eInc=" + int(Eco::EInc()) + " pull=" + int(EPullSmooth()));
	}
	return fed;
}

// A PLANT IS RANKED ON ITS ARMY AND ON THE CONSTRUCTORS IT ADDS (PnScaleOne), AND A HAND SCORES IT ON BOTH: scored on
// the army row alone, with that row at nothing the lab stood top of the list at 1.00 and no hand ever started it,
// no plant in 25 minutes, three games of three (Mac economy game with no army worth, 12-27)
// ...THE CONSTRUCTORS WHOLE WHEN NO STANDING PLANT MAKES HANDS THAT BUILD THE SAME ECONOMY, AND ON THE TIME THEY SAVE
// WHEN ONE DOES (EtaPlantShare under 1): a plant adds no power, and a far target puts every cheap row within a few
// percent of the best, so a second plant whose constructors the first already makes read 0.9-1.0 and every seat stood
// 3 kinds of plant by minute 10 to BARb's 1.4 (Supreme Isthmus 8v8, 12-28). The first plant is not read on the time
// saved: with no army worth the ladder showed none and no lab was built (Isthmus economy game, 30 metal/s at minute
// 20), and in team games it came 0.6 min later. At the plant's share of the stream instead (one half for a second),
// kinds of plant by minute 10 were 2.22 to the time saved's 1.78 (Mac 8v8 +0, four games each).
float PnPlantEco(const PnProj@ p, float ref, float baseT, float t)
{
	if ((p.w.kind != WK_PLANT) || !(t < ETA_BIG) || (t <= 0.f))
		return 0.f;
	const int ge = int(Brain::ECONOMY);
	const float w = PnRowMultFor(ge, gPnRowC[ge]);
	if ((EtaPlantShare(int(p.w.def.id)) > 0.999f) || !(baseT < ETA_BIG))
		return w * ref / t;
	if ((baseT <= ref) || (t >= baseT))
		return 0.f;
	const float f = (baseT - t) / (baseT - ref);
	return w * ((f < 1.f) ? f : 1.f);
}

// THE SPOT THEY REACH WHILE THIS HAND IS BUSY ELSEWHERE: P(open) was read for the walk to a spot alone, so work taken
// first cost that spot nothing; our extractors stood 12.6 to BARb's 17.4 at minute 4 (18 games, 12-28). In plan seconds.
int gPnGoAt = -1, gPnGoUnit = -1, gPnGoSpot = -1, gPnGoLogAt = 0;
float gPnGoY = 0.f, gPnGoTF = 0.f, gPnGoWalk = 0.f;
float PnSpotGoingS(CCircuitUnit@ unit, const AIFloat3 &in at, float speed, PnProj@ p, float busyS)
{
	if (!ExpandFarOn() || (gPnBuildM <= 0.f) || (busyS <= 0.f) || (speed <= 1.f))
		return 0.f;
	if ((gPnGoAt != ai.frame) || (gPnGoUnit != int(unit.id))) {
		gPnGoAt = ai.frame;
		gPnGoUnit = int(unit.id);
		gPnGoSpot = -1;
		float best = 0.f;
		XfEnsure();
		for (uint i = 0; i < gPn.length(); ++i) {
			PnProj@ q = gPn[i];
			const int s = q.w.spotId;
			if ((q.w.kind != WK_MEX) || (s < 0) || (uint(s) >= gXfTF.length()) || (gXfTF[s] <= 0.f)
					|| ((q.t !is null) && !q.t.IsDead()) || !unit.circuitDef.CanBuild(q.w.def))
				continue;
			const float wq = at.distance2D(q.w.pos) / speed;
			const float y = (((uint(s) < gAllSpotInc.length()) && (gAllSpotInc[s] > 0.f))
					? (gAllSpotInc[s] * IncomeMult() * Catalog::gExtractsM[int(q.w.def.id)]) : SpotM()) * SpotTeamShare(s, wq);
			const float rate = y * gXfTF[s] / ((gXfTF[s] + wq) * (gXfTF[s] + wq));
			if (rate > best) {
				best = rate;
				gPnGoSpot = s;
				gPnGoY = y;
				gPnGoTF = gXfTF[s];
				gPnGoWalk = wq;
			}
		}
	}
	if ((gPnGoSpot < 0) || ((p.w.kind == WK_MEX) && (p.w.spotId == gPnGoSpot)))
		return 0.f;
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float gone = gPnGoTF / (gPnGoTF + gPnGoWalk) - gPnGoTF / (gPnGoTF + gPnGoWalk + busyS);
	return gPnGoY * ((hRaw > 1.f) ? hRaw : 900.f) * gone / gPnBuildM;
}

float PnScoreRaw(PnProj@ p, CCircuitUnit@ unit, const AIFloat3 &in at, float speed, float myBP, bool &out help, bool asStart)
{
	Want@ w = p.w;
	const float walk = ((speed > 1.f) ? (at.distance2D(w.pos) / speed) : 60.f) + PnTripOff(unit, at.distance2D(w.pos));
	const float before = w.mCost + w.tCost;
	help = (p.t !is null) && !asStart;
	// A NEW START WAITS BEHIND THE METAL THE RUNNING FRAMES STILL OWE: they share one income, so a start that finds it
	// spoken for is no sooner for being started (47 frames stood on 6 hands at minute 11). That wait is walked too.
	// (One common factor on the plan's horizon instead, 12-12: metal at 24 min 41.0k -> 32.3k, mohos 3.1 -> 0.9.)
	// a plant not yet started also costs the generators its line will draw on (PlantFeedM), bought at the metal feed
	const float feedM = (!help && ((w.kind == WK_PLANT) || (w.kind == WK_TECH)) && ((p.t is null) || p.t.IsDead())) ? PlantFeedM(int(w.def.id)) : 0.f;
	const float wait = (help ? walk : (walk + gPnQueueS)) + feedM / ((gPnBuildM > 1.f) ? gPnBuildM : 1.f);
	// THE QUEUE DELAYS EVERY START BY THE SAME SECONDS, so it costs every row the same share of the time the plan
	// measures against. Charged as metal at the walk rate on a turret's own small bill, a 100-second queue left a
	// rocket tower at a fifth of its worth while an extractor on the ladder kept two thirds; no hand started anti-air
	// in 14 minutes and bombers made ten passes before one stood (his 12-14 watch). The hand's own walk stays its cost.
	float tc = w.tCost + walk * w.walkSlope + feedM;
	const float buildS = Catalog::gBuildTime[int(w.def.id)] / ((myBP > 1.f) ? myBP : 1.f);
	const float riskM = PnHandRiskM(p, int(unit.circuitDef.id), walk + buildS, buildS);
	const float riskS = riskM / ((gPnBuildM > 1.f) ? gPnBuildM : 1.f);
	tc += riskM;
	const float baseS = (gPnEtaMin < ETA_BIG) ? gPnEtaMin : 600.f;
	// an economy project's walk is seconds added to the ladder's time to target, as the election's ETA pick read it
	const bool onLadder = (p.eta < ETA_BIG) && (gPnEtaMin < ETA_BIG) && (p.eta > 0.f);
	// a plant's weight is the army row's, on its whole time as before: on the time saved its lab came at 1.5 min for 0.55
	// ...and a gun's is the defence row's: both are holdings owed against the economy, not time the plan saves
	const int gW = PnGroup(w.kind, w.spotId);
	const bool armyG = (gW == int(Brain::ARMY)) || (gW == int(Brain::DEFENCE));
	const float armyS = armyG ? 0.f
			: ((before > 0.f) ? (p.svA * before / (w.mCost + tc)) : p.svA);
	const float s0 = onLadder ? ((armyG ? (p.rowM * PnEtaRef(wait) / (p.eta + wait + riskS) + PnPlantEco(p, PnEtaRef(wait), gPnEtaBase + wait, p.eta + wait + riskS))
			: (PnRowTime(p.rowM, PnEtaRef(wait), gPnEtaBase + wait, p.eta + wait + riskS) * p.genK)) + armyS + p.dep)
			: ((before > 0.f) ? (p.sv * before / (w.mCost + tc)) : p.sv);
	if (!help) {
		// A START SLOWS THE WORK ALREADY OPEN by the part of its bill the bank does not cover, over what the
		// constructors' income brings in: a second moho while metal is short holds the first one back. That delay is
		// on its time, and an economy start is worth taking only when the plan still arrives sooner than with no start.
		// With metal to spare nothing is held back and the walk it saves is all gain.
		const int sd = int(w.def.id);
		float spareM = Eco::MCur() - gPnOwedM;
		float spareE = Eco::ECur() - gPnOwedE;
		float hM = Catalog::gCostM[sd] - ((spareM > 0.f) ? spareM : 0.f);
		// the metal owed past the bank is already the queue's wait; energy has no such wait, so a build with an energy
		// bill also waits behind the energy the open frames owe, and one with none does not (a solar finishes in a
		// stall that holds an extractor's 500 E for a minute: his watch game, 12-13)
		// ...but not on the ladder, whose first move already waits for the energy the open frames owe (EtaEnergyNet):
		// charged twice, three solars went before the extractor beside the lab (Red Comet 12-15, 2 extractors to 2.3 min)
		float hE = ((Catalog::gCostE[sd] > 0.f) && !onLadder) ? (Catalog::gCostE[sd] - spareE) : 0.f;
		hM = (hM > 0.f) ? (hM / gPnBuildM) : 0.f;
		hE = (hE > 0.f) ? (hE / gPnBuildE) : 0.f;
		float hold = (hM > hE) ? hM : hE;
		const float goS = (ai.GetTunable("apex_spot_going", 0.f) > 0.f) ? PnSpotGoingS(unit, at, speed, p, walk + buildS) : 0.f;
		hold += goS;
		if ((goS > 0.f) && unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && (ai.frame >= gPnGoLogAt)) {
			gPnGoLogAt = ai.frame + 10 * SECOND;
			AiLog(Factory::T() + "apex: pn-going t=" + ai.teamId + " row=" + w.def.GetName() + " busy=" + int(walk + buildS)
				+ " spot=" + gPnGoSpot + " y=" + formatFloat(gPnGoY, "", 0, 2) + " tF=" + int(gPnGoTF) + " walk=" + int(gPnGoWalk)
				+ " holdS=" + formatFloat(goS, "", 0, 1) + " spill=" + int((gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma)
				+ " eMade=" + int(Eco::EInc()));
		}
		// ...and a hand whose step is larger than the working lines' waits for what they leave, past the shared wait
		// the plan reads (EnergyShareSec): the commander's extractor beside a lab making fleas (Red Comet +0, 12-15)
		if (Catalog::gCostE[sd] > 0.f) {
			const float btH = Catalog::gBuildTime[sd] / ((myBP > 1.f) ? myBP : 1.f);
			const float eNet = PnENet();
			const float xs = EnergyShareSec(sd, btH, eNet, myBP) - EnergyShareSec(sd, btH, eNet);
			if (xs > 0.f)
				hold += xs;
		}
		// (Taken only when sooner than the plan with no start, 12-12: the plan's later rungs cost no walk and no wait,
		// so real starts rarely beat it -- 1-6 frames open, metal at 24 min 39.3k -> 27.3k, mohos to none.)
		// IT DRAWS BESIDE THE OPEN FRAMES, NOT AFTER THEM (his 12-16 watch): the engine shares the energy, so the hands on
		// frames that owe energy stand idle for the part of its bill the bank does not cover, over the energy the builds
		// may spend. Charged only its own wait, a radar on 13 E/s waited 78 s and the commander's third extractor, due in
		// 25 s, took 67. Their idle time is priced as a hand's walk is.
		// A start on the ladder holds the same frames up: charged to towers, radar and AA alone, the advanced lab and
		// converters came minutes earlier and radar after the opening almost never (Red Comet 12-16, 12 games).
		float dOpen = 0.f;
		if ((Catalog::gCostE[sd] > 0.f) && (gPnOwedE > 0.f) && (gPnOwedHands > 0.f)) {
			dOpen = (Catalog::gCostE[sd] - ((spareE > 0.f) ? spareE : 0.f)) / gPnBuildE;
			if (dOpen < 0.f)
				dOpen = 0.f;
		}
		// AN UPGRADE STARTED TEARS ITS EXTRACTOR DOWN: the spot yields nothing until the frame stands, and with metal
		// short it stands until the feed has paid the open frames' bills and its own. That yield is lost metal, at the
		// feed it would have paid. Uncharged, two extractors side by side were upgraded at once by two hands instead of
		// one finished twice as fast (his 12-16 BARb watch)
		if ((w.kind == WK_MEXUP) && ((p.t is null) || p.t.IsDead())) {
			const int li = LedgerFind(w.spotId);
			if ((li >= 0) && (gLExtract[li] > 0.f) && (gPnBuildM > 0.f)) {
				const float y = gLIncome[li] * IncomeMult() * gLExtract[li];
				float standS = (gPnOwedM + Catalog::gCostM[sd] - Eco::MCur()) / gPnBuildM;
				const float btS = Catalog::gBuildTime[sd] / ((myBP > 1.f) ? myBP : 1.f);
				if (standS < btS)
					standS = btS;
				hold += y * standS / gPnBuildM;
			}
		}
		const float nanoH = ((w.kind == WK_NANO) && (w.spotId != NS_FORT))
				? (PnNanoHandsRatio(w, myBP, walk + hold + dOpen) * PnBuildShare() * gPnRunSv) : 0.f;
		if (onLadder)
			return PnStartFed(p, myBP, (armyG ? (p.rowM * PnEtaRef(wait) / (p.eta + wait + hold + dOpen + riskS) + PnPlantEco(p, PnEtaRef(wait), gPnEtaBase + wait, p.eta + wait + hold + dOpen + riskS))
					: (PnRowTime(p.rowM, PnEtaRef(wait), gPnEtaBase + wait, p.eta + wait + hold + dOpen + riskS) * p.genK)) + armyS + p.dep + nanoH);
		tc += dOpen * gPnOwedHands * w.walkSlope;
		// the queue is every start's wait, on the ladder or off it; only what this start holds back is its own
		const float late = (baseS + gPnQueueS) / (baseS + gPnQueueS + hold);
		const float sOut = ((before > 0.f) ? (p.sv * before / (w.mCost + tc)) : p.sv) * late;
		if (!(sOut > 0.01f) && (p.sv > 0.5f) && (ai.frame >= gPnZeroDbgAt)) {
			gPnZeroDbgAt = ai.frame + 10 * SECOND;
			AiLog(Factory::T() + "apex: pn-zerodbg t=" + ai.teamId + " " + w.def.GetName() + " by=" + unit.circuitDef.GetName()
				+ " sv=" + formatFloat(p.sv, "", 0, 2) + " s=" + formatFloat(sOut, "", 0, 4) + " before=" + int(before)
				+ " m=" + int(w.mCost) + " tc=" + int(tc) + " walk=" + int(walk) + " slope=" + formatFloat(w.walkSlope, "", 0, 2)
				+ " hM=" + formatFloat(hM, "", 0, 1) + " hE=" + formatFloat(hE, "", 0, 1) + " hold=" + int(hold)
				+ " q=" + int(gPnQueueS) + " base=" + int(baseS) + " late=" + formatFloat(late, "", 0, 3)
				+ " bM=" + formatFloat(gPnBuildM, "", 0, 2) + " bE=" + formatFloat(gPnBuildE, "", 0, 2));
		}
		return PnStartFed(p, myBP, sOut + nanoH);
	}
	if (p.t.IsDead() || (p.t.GetUnits() is null))
		return 0.f;
	const float left = 1.f - Requests::Progress(p.t);
	if (left <= 0.f)
		return 0.f;
	const int d = int(w.def.id);
	const float crew = PnCrewBP(p, unit);
	const float work = Catalog::gBuildTime[d] * left;
	const float lathe = crew + PnRingBP(p);   // the turrets in reach lathe it too
	if (lathe <= 0.f) {
		const float tWith = work / myBP;
		return (tWith > 0.f) ? (p.sv * tWith / (tWith + walk)) : 0.f;
	}
	// A HELP IS A SHARE OF THE SAME BUILDING: while there it lathes the project at the project's worth, as a start of
	// it would, and it walks the rest; the more hands already on it, the sooner it is done and the less of the trip is
	// lathe (a 38 s upgrade does not draw hands across the map). Priced as the share of the job's time it saved, a
	// help on a fusion read 0.3 against a basic solar's start at 0.6 when a hand's minute on the fusion is twice
	// the energy (12-14 Carrot: T1 constructors raised solars beside a one-hand fusion).
	const float tWithout = work / lathe;
	// SHORT OF METAL OR ENERGY, THE ENGINE PAYS A FRAME BY THE LATHE STANDING AT IT: a hand that joins saves no lathe
	// time but brings the frame its share of what is paid, for as long as it is there. For the unpaid share of the
	// pull the help is worth the frame, over the time the frame takes at the pay it gets (his 12-26: short of metal,
	// the most valuable building generally comes first).
	const float u = PnShortShare();
	const float tPay = tWithout / ((u < 0.95f) ? (1.f - u) : 0.05f);
	const float shortS = ((u > 0.f) && (tPay > walk)) ? (u * p.sv * (tPay - walk) / tPay) : 0.f;
	if (walk >= tWithout)
		return shortS;
	const float tThere = (work - lathe * walk) / (lathe + myBP);
	float there = tThere / (walk + tThere);
	// a hand saves only the time the energy lets it save: on a frame the energy cannot feed it saves none, and helps
	// priced at their lathe sent hands back to a beamer the stay had just released, six times in two minutes (12-15)
	if (Catalog::gCostE[d] > 0.f) {
		const float eNet = PnENet();
		const float bt = Catalog::gBuildTime[d];
		const float selfE = Catalog::gCostE[d] * left;
		const float eWo = left * EnergyShareSec(d, bt / lathe, EnergyNetFor(eNet, selfE));
		const float eW = walk + left * EnergyShareSec(d, bt / (lathe + myBP), eNet, myBP, selfE);
		const float realWo = (eWo > tWithout) ? eWo : tWithout;
		const float realW = (eW > walk + tThere) ? eW : (walk + tThere);
		const float gainL = tWithout - walk - tThere;
		float r = (gainL > 0.f) ? ((realWo - realW) / gainL) : 0.f;
		there *= (r < 0.f) ? 0.f : ((r > 1.f) ? 1.f : r);
	}
	// PAST THE CREW THE INCOME IS SPOKEN FOR: the engine shares it among the frames by their lathe, so the hand moves
	// its share from the work already running to this one, worth what this project is worth over theirs.
	if (crew >= p.crew) {
		const float gain = p.sv - gPnRunSv;
		return shortS + (1.f - u) * ((gain > 0.f) ? (gain * there) : 0.f);
	}
	return shortS + (1.f - u) * p.sv * there;
}

// A hand the planner may (re)assign: idle, waiting, patrolling, or guarding a factory. A hand on one of the planner's
// projects, building, reclaiming, repairing, retreating or fighting is left alone, and so is one mid-election. The
// commander keeps his own decisions.
// THE COMMANDER'S WALK TO A JOB NOT YET STARTED: the spots on his road cost him only their lathe, where a constructor
// sent there later pays the whole walk from home. Left out of the match while he walked, he passed 7 free spots in
// minutes 1-8 on his way to the front (4v4 Comet 12-21). While he walks he is matched again, his own job the bar.
PnProj@ PnWalkJob(CCircuitUnit@ u)
{
	if ((u is null) || !u.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return null;
	IUnitTask@ t = u.task;
	if ((t is null) || (t.GetType() != Task::Type::BUILDER))
		return null;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		if (!(q.t is t))
			continue;
		if (q.framed || (Requests::Progress(t) > 0.f))
			return null;
		const float reach = Catalog::gBuildDist[int(u.circuitDef.id)] + 64.f;
		return (u.GetPos(ai.frame).distance2D(q.w.pos) > reach) ? q : null;
	}
	return null;
}

// ...SO HE TAKES THEM AS HE GOES (his 12-21): an extractor near his road is an insertion, not a new job. It delays the
// job he walks to by the detour and its own lathe, at that job's gain a second; it brings the extractor's income
// forward by the time until the soonest constructor could stand there. Taken when the second outweighs the first.
void ComWalkInsert()
{
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		PnProj@ j = PnWalkJob(u);
		if (j is null)
			continue;
		const int ud = int(u.circuitDef.id);
		const float spd = Catalog::gSpeed[ud];
		const float bp = Catalog::gBuildPower[ud];
		if ((spd <= 1.f) || (bp <= 1.f))
			continue;
		const AIFloat3 here = u.GetPos(ai.frame);
		const float dJ = here.distance2D(j.w.pos);
		const float jRate = (j.w.gain > 0.f) ? j.w.gain : 0.f;
		const float vCon = ((gPnUd.length() > 0) && (Catalog::gSpeed[gPnUd[0]] > 1.f)) ? Catalog::gSpeed[gPnUd[0]] : spd;
		PnProj@ best = null;
		float bestG = 0.f, bestDet = 0.f, bestA = 0.f;
		for (uint k = 0; k < gPn.length(); ++k) {
			PnProj@ m = gPn[k];
			if (m.gone || (m.t !is null) || (m.w.kind != WK_MEX) || (m.w.gain <= 0.f) || !u.circuitDef.CanBuild(m.w.def))
				continue;
			const float d1 = here.distance2D(m.w.pos);
			if (d1 >= dJ)
				continue;
			const float det = (d1 + m.w.pos.distance2D(j.w.pos) - dJ) / spd;
			const float bt = Catalog::gBuildTime[int(m.w.def.id)] / bp;
			float a = PnSoonestOther(m.w, int(u.id));
			if ((a < 0.f) && Builder::gHomeSet)
				a = Builder::gHomePos.distance2D(m.w.pos) / vCon;
			const float g = m.w.gain * (a - det - bt) - jRate * (det + bt);
			if ((g > bestG) && (PnRoad(u, m) > 0.f)) {
				bestG = g;
				@best = m;
				bestDet = det;
				bestA = a;
			}
		}
		if (best is null)
			continue;
		IUnitTask@ t = PnGive(u, best, false, 1.f);
		if ((t is null) || (u.task is t))
			continue;
		const int wi = j.hands.find(int(u.id));
		if (wi >= 0)
			j.hands.removeAt(wi);
		aiBuilderMgr.AssignTask(u, t);
		++gPnWalkSwapN;
		AiLog(Factory::T() + "apex: com-insert t=" + ai.teamId + " mex@" + int(best.w.pos.x) + "," + int(best.w.pos.z) + " on way to "
			+ j.w.def.GetName() + "@" + int(j.w.pos.x) + "," + int(j.w.pos.z) + " detour=" + int(bestDet) + "s other=" + int(bestA)
			+ "s gain=" + formatFloat(bestG, "", 0, 1) + " n=" + gPnWalkSwapN);
	}
}

bool PnFree(CCircuitUnit@ u)
{
	if (u is null)
		return false;
	const int ud = int(u.circuitDef.id);
	if (!Catalog::gMobile[ud] || !Catalog::gBuilder[ud] || ElecPending(u))
		return false;
	IUnitTask@ t = u.task;
	if ((t is null) || (t.GetType() == Task::Type::IDLE) || (t.GetType() == Task::Type::NIL))
		return true;
	if (t.GetType() != Task::Type::BUILDER)
		return false;
	const int bt = int(t.GetBuildType());
	if ((bt != int(Task::BuildType::PATROL)) && (bt != int(Task::BuildType::GUARD)) && (bt != int(Task::BuildType::WAIT)))
		return false;
	if (ComHeld(u))
		return false;
	for (uint i = 0; i < gPn.length(); ++i) {
		if (gPn[i].t is t)
			return false;
	}
	return true;
}

bool PnExcluded(PnProj@ p, int uid)
{
	return (p.exclAt == ai.frame) && (p.excl.find(uid) >= 0);
}

void PnExclude(PnProj@ p, int uid)
{
	if (p.exclAt != ai.frame) {
		p.excl.resize(0);
		p.exclAt = ai.frame;
	}
	p.excl.insertLast(uid);
}

// The road from this hand to the project, as every election prices it: closed (out of reach, or refused for heat a
// moment ago) is 0; otherwise the share of the project's worth left after the trip's expected loss and the walk home.
// A SITE THE SAFETY CODE WILL PULL THE HAND OFF IS WORTH NOTHING TO SEND IT TO: inside the enemy's reach the builder
// manager drops the job and walks it out (UpdateRezGuard), and on a hot site the job maker lets it go (maketask.as),
// unless an escort outguns what is there. Priced as a risk, a 1v1 at +50 started 1,044 extractors for 110 built:
// 386 hands pulled out of reach, 595 let go at hot sites, and each re-sent to the same spot.
bool PnSitePulled(CCircuitUnit@ unit, PnProj@ p)
{
	// Neither pull touches the commander (both exempt him: BuilderManager's guard, maketask's let-go); what a trip
	// risks him is ComTripCharge and PnComChaseKeep. Priced as pulled, one raider in reach of the first lab's site at
	// minute 1.8 sent him 2,300 elmos off to a water plant, no land lab ever stood and he died at 6.6 (12-18)
	if ((unit !is null) && unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return false;
	// AN EXTRACTOR CLAIM IS PRICED, NOT REFUSED (expandfar.as): its road already carries the heat on the walk and the
	// chance the spot is still open, and the walker's hold asks that price again. Refused whenever any enemy could
	// reach the spot that instant, a hand was sent the moment the reach lapsed and taken off it 9 s later, 13% of the
	// walk done: 123 times in a game, extractor projects 11 done to 92 failed in minutes 12-25, and 10 finished past
	// a fifth of the way across after minute 6 to v0.5.29's 51 (4v4 Comet, 12-28)
	if (ExpandFarOn() && (p.w.kind == WK_MEX))
		return false;
	if (p.hotAt != ai.frame) {
		p.hotAt = ai.frame;
		const AIFloat3 at = p.framed ? p.framePos : p.w.pos;
		p.hot = Builder::InEnemyReach(at) ? 2 : (Builder::SiteLiveHot(at) ? 1 : 0);
	}
	const AIFloat3 site = p.framed ? p.framePos : p.w.pos;
	return (p.hot > 0) && !Builder::EscortCovers(unit, site)
		&& ((unit is null) || (p.w.def is null) || Builder::TripLosesDef(unit, int(p.w.def.id), site));
}

// A JOB FAR FROM HIS START IS ONE RAIDERS CHASE THE COMMANDER OFF, and then the walk and the job are lost: on our half
// that, not his death, is what a trip risks (80 games, 12-16: 156 forced retreats there, none fatal; past the middle
// ComTripCharge prices his death). The rate rises with distance from his start, at half of it on average while he walks out.
float PnComChaseKeep(CCircuitUnit@ unit, const AIFloat3& in at, float jobS)
{
	if ((unit is null) || (unit.circuitDef is null) || !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
			|| unit.circuitDef.IsAbleToFly() || !Builder::gHomeSet)
		return 1.f;
	const int cd = int(unit.circuitDef.id);
	const float sp = (Catalog::gSpeed[cd] > 1.f) ? Catalog::gSpeed[cd] : 1.f;
	const float walk = unit.GetPos(ai.frame).distance2D(at) / sp;
	const float p = ai.GetTunable("apex_com_chase", TUNE_COM_CHASE) * at.distance2D(Builder::gHomePos)
			* (0.5f * walk + ((jobS > 0.f) ? jobS : 0.f));
	return (p >= 1.f) ? 0.f : (1.f - p);
}

float PnRoad(CCircuitUnit@ unit, PnProj@ p)
{
	return PnRoadRaw(unit, p) * PnComChaseKeep(unit, p.w.pos, p.w.buildSec);
}

float PnRoadRaw(CCircuitUnit@ unit, PnProj@ p)
{
	if ((ai.GetTunable("apex_hot_road_memo", TUNE_HOT_ROAD_MEMO) > 0.f) && unit.HotRoadTo(p.w.pos))
		return 0.f;
	if (PnSitePulled(unit, p))
		return 0.f;
	if (p.w.kind == WK_MEX) {
		const float rm = PnMexRoad(unit, p);
		const float cm = ComTripCharge(unit, p.w.pos, p.w.buildSec);
		return ((cm > 0.f) && (p.w.gain > 0.f)) ? (rm * ((p.w.gain > cm) ? ((p.w.gain - cm) / p.w.gain) : 0.f)) : rm;
	}
	Want@ c = WantCopy(p.w);
	c.tripM = 0.f;
	// THE TRIP'S LOSS IS SET AGAINST WHAT THE PLAN RANKS THE BUILD ON, the power it adds: against the market's gain, a
	// fusion's with energy to spare, a site at home read 0.02-0.03 of its worth; 43 advanced air constructors started 14
	// builds in a window with 20 fusion sites open and 800 of 1,050 metal a second overflowing (Mac economy game, 12-27)
	if (EtaOn() && EtaRanks(c) && (c.def !is null)) {
		const float pw = PlanPowerOf(c, int(c.def.id));
		if ((pw > c.gain) && (c.mCost + c.tCost > 0.f)) {
			c.gain = pw;
			c.value = pw / (c.mCost + c.tCost);
		}
	}
	const float v0 = c.value;
	if (v0 <= 0.f)
		return 0.f;
	ChargeTrip(c, unit);
	if (c.value > 0.f) {
		if (!(LearnedRiskOn() && ApplyLearnedRisk(c, unit))) {
			const float charge = ExposeCharge(c, c.pos, unit.circuitDef.IsAbleToFly(), Catalog::gCostM[int(unit.circuitDef.id)],
					ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S), ai.GetTunable("apex_frame_risk", TUNE_FRAME_RISK))
					+ ComTripCharge(unit, c.pos, c.buildSec);
			if (charge > 0.f) {
				c.gain -= charge;
				c.value = (c.gain > 0.f) ? (c.gain / (c.mCost + c.tCost)) : 0.f;
			}
		}
	}
	return c.value / v0;
}

// An extractor is priced from the base, at its spot's risk and as if no one walked. This hand's claim is priced as
// ProposeMex prices it: the spot is still ours to take at P(open) for this walk (expandfar.as), the road is the worse
// of the trip risk and the enemy's heat on it, the stream survives at the road's odds and the hand is staked on them.
float PnSeenRisk(const AIFloat3& in pos)
{
	const float sM = Military::JsSuspectM(pos, Military::FoeReach());
	if (sM <= 0.f)
		return 0.f;
	return sM / (sM + ((gRkOurArmy > 0.f) ? gRkOurArmy : 0.f)) * ThreatMul();
}

float PnMexRoad(CCircuitUnit@ unit, PnProj@ p)
{
	const int si = p.w.spotId;
	const AIFloat3 at = unit.GetPos(ai.frame);
	const float sp = Catalog::gSpeed[int(unit.circuitDef.id)];
	const float walk = (sp > 1.f) ? (at.distance2D(p.w.pos) / sp) : 60.f;
	const float pOpen = ((si >= 0) ? ExpandFarPOpen(si, walk) : 1.f) * SpotTeamShare(si, walk);
	float rSpot = ((si >= 0) && (uint(si) < gPtRisk.length())) ? gPtRisk[si] : 0.f;
	float rRoad = ExpandFarOn() ? XfClaimRisk(at, p.w.pos) : TripRiskFrom(at, p.w.pos);
	// A TRIP DONE BEFORE ANY ENEMY ARMY CAN WALK THERE RISKS ONLY WHAT HAS BEEN SEEN: the depth prior is a chance of
	// meeting their army, and none can be on the spot before their first plant's first unit walks to it. Priced at
	// the prior, the commander's stake times 0.13 at 13% depth read every extractor off his doorstep at -5 net from
	// minute 1.4, and on Full Metal Plate he built 5 extractors by minute 4 against v0.5.28's 15 (12-18)
	{
		const float fd = PnFoeDist();
		if (fd >= 0.f) {
			PnArmFill();
			const AIFloat3 box = aiSetupMgr.GetEnemyBoxCentre();
			const float dS = OnMap(box) ? box.distance2D(p.w.pos) : fd;
			// ...and the commander is not lost to what reaches him first, only to what outweighs him (HeavyNeedShare's
			// time): at their first raider's arrival, minute 1.8 on Full Metal Plate, his road read -3 to -6 again
			const float contact = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) ? PnComOutweighedAt(dS) : PnContactAt(0, 0.f, dS);
			const float tEnd = float(ai.frame) / float(SECOND) + walk + p.w.buildSec;
			if ((contact > 0.f) && (tEnd < contact)) {
				const float sR = PnSeenRisk(p.w.pos);
				const float sA = PnSeenRisk(at);
				if (rSpot > sR)
					rSpot = sR;
				if (rRoad > ((sA > sR) ? sA : sR))
					rRoad = (sA > sR) ? sA : sR;
			}
		}
	}
	if (rRoad >= 1.f)
		return 0.f;
	// THE HAND STANDS WHERE THE EXTRACTOR STANDS: the spot's risk was priced on the stream and never on the builder,
	// so a spot hot enough to outweigh the road staked the walker at nothing, and the planner sent the commander,
	// staked at the whole game, to build beside their base at 41% health (Carrot 12-14: all 10 losses of the day
	// were our commander's death)
	// THE HAND'S EXPECTED LOSS IS SUBTRACTED FROM WHAT THE TRIP EARNS, never divided into its cost: as a divisor it only
	// shrank the score, a trip worth 0.002 of a safe one still beat standing still, and the commander walked onto
	// their side under two towers and died (Red Comet 12-14, five extractor trips at s=0.002-0.05 before the death)
	// ...and the commander stakes the game only on what there can beat him (ComRaidF), as ProposeMex prices his claim:
	// staked on meeting anything, an extractor 12% forward read net 0.45 and their commander took the spots beside
	// our base (4v4 Comet 12-19: our commander 0-2% forward in minutes 4-10, v0.5.28's 12%)
	float rHand = (rRoad > rSpot) ? rRoad : rSpot;
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		rHand *= ComRaidF(unit, p.w.pos);
	const float extraM = rHand * HandStakeM(unit);
	const float road = (rRoad > rSpot) ? ((1.f - rRoad) / (1.f - rSpot)) : 1.f;
	const float hRaw = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	const float worthM = p.w.gain * ((hRaw > 1.f) ? hRaw : 900.f);
	const float net = (worthM > 0.f) ? (1.f - extraM / worthM) : 0.f;
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && (ai.frame >= gPnComRoadDbgAt)) {
		gPnComRoadDbgAt = ai.frame + 5 * SECOND;
		AiLog(Factory::T() + "apex: pn-comroad t=" + ai.teamId + " to=" + int(p.w.pos.x) + "," + int(p.w.pos.z)
			+ " fwd=" + formatFloat(Military::ForwardFraction(p.w.pos), "", 0, 2) + " rSpot=" + formatFloat(rSpot, "", 0, 3)
			+ " rRoad=" + formatFloat(rRoad, "", 0, 3) + " share=" + formatFloat(TripShare(), "", 0, 2)
			+ " stake=" + int(HandStakeM(unit)) + " worth=" + int(worthM) + " pOpen=" + formatFloat(pOpen, "", 0, 2)
			+ " net=" + formatFloat(net, "", 0, 2) + " sv=" + formatFloat(p.sv, "", 0, 2));
	}
	return pOpen * road * ((net > 0.f) ? net : 0.f);
}

int gPnComRoadDbgAt = 0;
int gPnZeroDbgAt = 0;

// The project this hand adds most to, before its road is priced. null: none.
int gPnTopSkipAt = 0;
int gPnSenseLogAt = 0;
int gPnSuperLogAt = 0;
int gPnProtLogAt = 0;
int gPnEcoDbgAt = 0;
int gPnTechDbgAt = 0;
PnProj@ PnBest(CCircuitUnit@ unit, float &out bestS, bool &out bestHelp, bool startsOnly = false)
{
	const int ud = int(unit.circuitDef.id);
	const int uid = int(unit.id);
	const float speed = Catalog::gSpeed[ud];
	const float myBP = Catalog::gBuildPower[ud];
	const AIFloat3 at = unit.GetPos(ai.frame);
	PnProj@ best = null;
	bestS = 0.f;
	bestHelp = false;
	// the learned lean (AI option learned_build=2): a start is worth more by the network's chance of it for this hand
	const float leanMax = ai.LearnedBuildMax();
	const bool leanDefOnly = (ai.LearnedBuildMode() == 3);
	PnProj@ rawBest = null;
	float rawS = 0.f;
	const bool esStrict = EcoSeatStrict();
	for (uint i = 0; i < gPnOrd.length(); ++i) {
		PnProj@ p = gPnOrd[i];
		if (p.sv * leanMax <= bestS)
			break;
		if (p.gone || PnExcluded(p, uid))
			continue;
		if (esStrict && (p.t is null) && !EcoSeatKeeps(p.w)) {   // the election asked this, the plan did not
			EcoSeatRefuse(p.w);
			continue;
		}
		const bool can = unit.circuitDef.CanBuild(p.w.def);
		if (p.t !is null) {
			if (startsOnly)
				continue;
			// a help on a task with no frame yet makes the hand start it, which only a hand that can build it can do
			if (p.t.IsDead() || (!can && (p.t.target is null)))
				continue;
		} else if (!can || RecentlyRefused(unit, p.w) || PlFailed(p.w)) {
			if ((i == 0) && (ai.frame >= gPnTopSkipAt)) {
				gPnTopSkipAt = ai.frame + 30 * SECOND;
				AiLog("apex: pn-topskip t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + unit.circuitDef.GetName()
					+ " can=" + (can ? 1 : 0) + " refused=" + (RecentlyRefused(unit, p.w) ? 1 : 0) + " failed=" + (PlFailed(p.w) ? 1 : 0)
					+ " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z));
			}
			continue;
		}
		bool help = false;
		const float s0 = PnScore(p, unit, at, speed, myBP, help);
		const bool leanIt = (leanMax > 1.f) && (p.t is null) && !help && (s0 > 0.f)
			&& (!leanDefOnly || (p.w.kind == WK_PROTECT) || (p.w.kind == WK_AIRDEF) || (p.w.kind == WK_SENSE));
		const float s = leanIt ? (s0 * ai.LearnedBuildBoost(unit, p.w.def)) : s0;
		if (s0 > rawS) {
			rawS = s0;
			@rawBest = p;
		}
		if ((p.w.kind == WK_PROTECT) && (ai.frame >= gPnProtLogAt) && (PnPairOwed(p.w.pos) || PnFrontSlotAt(p.w.pos))) {
			gPnProtLogAt = ai.frame + 3 * SECOND;
			AiLog(Factory::T() + "apex: pn-protdbg t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + unit.circuitDef.GetName()
				+ " i=" + i + " s=" + formatFloat(s, "", 0, 3) + " bestS=" + formatFloat(bestS, "", 0, 3)
				+ " best=" + ((best is null) ? "-" : best.w.def.GetName()) + " sv=" + formatFloat(p.sv, "", 0, 2)
				+ " road=" + formatFloat(PnRoad(unit, p), "", 0, 3) + " pulled=" + (PnSitePulled(unit, p) ? 1 : 0)
				+ " com=" + formatFloat(ComTripCharge(unit, p.w.pos, p.w.buildSec), "", 0, 3) + " gain=" + formatFloat(p.w.gain, "", 0, 3)
				+ " d=" + int(at.distance2D(p.w.pos)) + " started=" + ((p.t is null) ? 0 : 1) + " hands=" + p.hands.length()
				+ " fM=" + formatFloat(PnFedShare(Catalog::gCostM[int(p.w.def.id)], Catalog::BuildSecondsAt(int(p.w.def.id), myBP), gPnFeedLeftM, gPnBankLeftM), "", 0, 2)
				+ " fE=" + formatFloat(PnFedShare(Catalog::gCostE[int(p.w.def.id)], Catalog::BuildSecondsAt(int(p.w.def.id), myBP), gPnFeedLeftE, gPnBankLeftE), "", 0, 2)
				+ " owed=" + (PnPairOwed(p.w.pos) ? 1 : 0) + " runSv=" + formatFloat(gPnRunSv, "", 0, 2) + " eta=" + int(p.eta) + " etaMin=" + int(gPnEtaMin) + " dep=" + formatFloat(p.dep, "", 0, 2) + " kept=" + formatFloat(p.w.keptM, "", 0, 2) + " feedE=" + formatFloat(gPnFeedLeftE, "", 0, 1) + " bankE=" + int(gPnBankLeftE)
				+ " owedE=" + int(gPnOwedE) + " eInc=" + int(Eco::EInc()) + " front=" + (PnFrontSlotAt(p.w.pos) ? 1 : 0));
		}
		const bool techDbg = (p.t is null) && (p.w.kind == WK_TECH) && (ai.frame >= gPnTechDbgAt);
		if (techDbg || ((p.t is null) && ((p.w.kind == WK_CONVERT) || ((p.w.kind == WK_ENERGY) && (Catalog::gMakeE[int(p.w.def.id)] >= 50.f)))
			&& (ai.frame >= gPnEcoDbgAt) && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))) {
			if (techDbg)
				gPnTechDbgAt = ai.frame + 4 * SECOND;
			else
			gPnEcoDbgAt = ai.frame + 4 * SECOND;
			const int dd = int(p.w.def.id);
			const float bsec = Catalog::BuildSecondsAt(dd, myBP);
			AiLog(Factory::T() + "apex: pn-ecodbg t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + unit.circuitDef.GetName()
				+ " i=" + i + " s=" + formatFloat(s, "", 0, 3) + " bestS=" + formatFloat(bestS, "", 0, 3)
				+ " best=" + ((best is null) ? "-" : (best.w.def.GetName() + ((best.t is null) ? "" : "+"))) + " sv=" + formatFloat(p.sv, "", 0, 2)
				+ " rowM=" + formatFloat(p.rowM, "", 0, 2) + " v=" + formatFloat(p.w.value * 1000.f, "", 0, 1)
				+ " d=" + int(at.distance2D(p.w.pos)) + " eta=" + int(p.eta) + " etaMin=" + int(gPnEtaMin) + " q=" + int(gPnQueueS)
				+ " fM=" + formatFloat(PnFedM(dd, bsec, p.sv), "", 0, 2) + " fE=" + formatFloat(PnFedE(dd, bsec, p.sv), "", 0, 2)
				+ " feedM=" + formatFloat(gPnFeedLeftM, "", 0, 1) + " bankM=" + int(gPnBankLeftM) + " feedE=" + formatFloat(gPnFeedLeftE, "", 0, 1)
				+ " bankE=" + int(gPnBankLeftE) + " owedM=" + int(gPnOwedM) + " owedE=" + int(gPnOwedE) + " bM=" + formatFloat(gPnBuildM, "", 0, 1)
				+ " bE=" + formatFloat(gPnBuildE, "", 0, 1) + " runSv=" + formatFloat(gPnRunSv, "", 0, 2) + " disp=" + formatFloat(PnDisplacedSv(myBP), "", 0, 2)
				+ " mInc=" + formatFloat(Eco::MInc(), "", 0, 1) + " eInc=" + int(Eco::EInc()) + " eCur=" + int(Eco::ECur()) + " mCur=" + int(Eco::MCur()));
		}
		if ((p.w.kind == WK_SUPER) && (ai.frame >= gPnSuperLogAt)) {
			gPnSuperLogAt = ai.frame + 20 * SECOND;
			AiLog(Factory::T() + "apex: pn-superdbg t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + unit.circuitDef.GetName()
				+ " i=" + i + " s=" + formatFloat(s, "", 0, 3) + " bestS=" + formatFloat(bestS, "", 0, 3)
				+ " best=" + ((best is null) ? "-" : best.w.def.GetName()) + " sv=" + formatFloat(p.sv, "", 0, 2)
				+ " road=" + formatFloat(PnRoad(unit, p), "", 0, 3) + " d=" + int(at.distance2D(p.w.pos))
				+ " fM=" + formatFloat(PnFedShare(Catalog::gCostM[int(p.w.def.id)], Catalog::BuildSecondsAt(int(p.w.def.id), myBP), gPnFeedLeftM, gPnBankLeftM), "", 0, 2)
				+ " fE=" + formatFloat(PnFedShare(Catalog::gCostE[int(p.w.def.id)], Catalog::BuildSecondsAt(int(p.w.def.id), myBP), gPnFeedLeftE, gPnBankLeftE), "", 0, 2)
				+ " displ=" + formatFloat(PnDisplacedSv(myBP), "", 0, 2) + " feedM=" + int(gPnFeedLeftM) + " bankM=" + int(gPnBankLeftM)
				+ " started=" + ((p.t is null) ? 0 : 1) + " hands=" + p.hands.length());
		}
		if ((p.w.kind == WK_SENSE) && (ai.frame >= gPnSenseLogAt)) {
			gPnSenseLogAt = ai.frame + 20 * SECOND;
			AiLog(Factory::T() + "apex: pn-sense t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + unit.circuitDef.GetName()
				+ " i=" + i + " s=" + formatFloat(s, "", 0, 3) + " bestS=" + formatFloat(bestS, "", 0, 3)
				+ " best=" + ((best is null) ? "-" : best.w.def.GetName()) + " sv=" + formatFloat(p.sv, "", 0, 2)
				+ " m=" + int(p.w.mCost) + " t=" + int(p.w.tCost) + " started=" + ((p.t is null) ? 0 : 1)
				+ " hands=" + p.hands.length() + " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z));
		}
		if ((i == 0) && (s <= 0.f) && (ai.frame >= gPnTopSkipAt)) {
			gPnTopSkipAt = ai.frame + 30 * SECOND;
			AiLog("apex: pn-topskip t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + unit.circuitDef.GetName()
				+ " score=0 sv=" + formatFloat(p.sv, "", 0, 2) + " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z));
		}
		// A SITE THIS HAND CANNOT STAND WITHIN BUILD RANGE OF IS NEVER REACHED, however near it reads: construction ships
		// on Supreme Isthmus took 370-500 land extractors and plants a game, 130-200 of them failing at once (12-18)
		if ((s > bestS) && !FloorCanReach(unit, p.w.pos)) {
			++gPnUnreachN;
			continue;
		}
		// ...nor one the executor refuses it on arrival (its reach-and-threat test, BuilderTask "unreach-safe"): the
		// same ships' extractors that passed the reach test still died the frame they were made, 192 of 202 (12-18)
		// (a gun, an anti-air post or a dome is built as defence, which that test passes on reach alone: the fire
		// on its ground is what it is priced for. Isthmus 8v8 12-29: a dome at sv 11.7 dropped here, thr=462)
		const bool asDefence = (p.w.kind == WK_PROTECT) || (p.w.kind == WK_AIRDEF)
			|| ((p.w.kind == WK_SENSE) && ((p.w.spotId == PROT_SHIELD) || (p.w.spotId == PROT_DEF) || (p.w.spotId == PROT_AA)));
		if ((s > bestS) && (p.t is null) && !asDefence && OnMap(p.w.pos) && !ai.BuildSiteSafe(unit, p.w.pos)) {
			++gPnUnsafeN;
			if (ai.frame >= gPnUnsafeLogAt) {
				gPnUnsafeLogAt = ai.frame + 10 * SECOND;
				AiLog(Factory::T() + "apex: pn-unsafe t=" + ai.teamId + " " + p.w.def.GetName() + " by=" + unit.circuitDef.GetName()
					+ " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z) + " d=" + int(at.distance2D(p.w.pos)) + " sv=" + formatFloat(p.sv, "", 0, 2)
					+ " ourSide=" + (Military::ArcOurSide(p.w.pos) ? 1 : 0) + " foeM=" + int(ai.GetEnemyCostAt(p.w.pos, 900.f))
					+ " thr=" + formatFloat(Builder::ThreatFor(unit, p.w.pos), "", 0, 2));
			}
			continue;
		}
		if (s > bestS) {
			bestS = s;
			@best = p;
			bestHelp = help;
		}
	}
	if ((leanMax > 1.f) && (best !is null)) {
		++gPnLeanPick;
		if ((rawBest !is null) && !(rawBest is best)) {
			++gPnLeanFlip;
			if (ai.frame >= gPnLeanLogAt) {
				gPnLeanLogAt = ai.frame + 5 * SECOND;
				AiLog(Factory::T() + "apex: pn-lean t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
					+ " planner=" + rawBest.w.def.GetName() + (rawBest.t is null ? "" : "(help)") + " s=" + formatFloat(rawS, "", 0, 3)
					+ " -> " + best.w.def.GetName() + " s=" + formatFloat(bestS, "", 0, 3)
					+ " x" + formatFloat(ai.LearnedBuildBoost(unit, best.w.def), "", 0, 2));
			}
		}
	}
	return best;
}
int gPnLeanPick = 0, gPnLeanFlip = 0, gPnLeanLogAt = 0;
int gPnUnreachN = 0;
int gPnUnsafeN = 0;
int gPnUnsafeLogAt = 0;

// The best project after the road: a closed road drops that pair for this frame and the next best is taken.
int gPnRoadDbgAt = 0;
int gPnRoadMexAt = 0;
array<int> gPnRoadWhy(3, 0);
int gPnRoadEAt = 0;
// What a plant brings comes with its first constructor, so its bill and time are part of the job
int PnFirstCon(int plant)
{
	int con = 0;
	const array<int>@ made = Catalog::BuildsOf(plant);
	for (uint i = 0; i < made.length(); ++i) {
		const int d = made[i];
		if (Catalog::gBuilder[d] && Catalog::gMobile[d] && !Catalog::gRezzer[d] && ((con == 0) || (Catalog::gCostM[d] < Catalog::gCostM[con])))
			con = d;
	}
	return con;
}

// Where job q would stand. A plant is asked for at the commander's feet; started in water, a vehicle plant read 0 away
// and went before the shipyard beside him, then he walked 838 to dry ground (Glacial Gap, 12-30)
array<AIFloat3> gPnPlantAt;
array<AIFloat3> gPnPlantAsk;
AIFloat3 PnStandsAt(PnProj@ q)
{
	if (q.w.kind != WK_PLANT)
		return q.w.pos;
	const uint d = uint(q.w.def.id);
	while (gPnPlantAt.length() <= d) {
		gPnPlantAt.insertLast(AIFloat3(-1.f, 0.f, -1.f));
		gPnPlantAsk.insertLast(AIFloat3(-1.f, 0.f, -1.f));
	}
	if (gPnPlantAsk[d].distance2D(q.w.pos) > 1.f) {
		gPnPlantAsk[d] = q.w.pos;
		const AIFloat3 at = ai.FindBuildSiteNear(q.w.def, q.w.pos, 2000.f);
		gPnPlantAt[d] = OnMap(at) ? at : q.w.pos;
	}
	return gPnPlantAt[d];
}

// Seconds until this hand is free of job q, starting from here with bankM / bankE banked; done: until q pays
float PnJobSec(PnProj@ q, const AIFloat3& in from, float speed, float myBP, float bankM, float bankE, float incM, float incE, float &out done)
{
	const int d = int(q.w.def.id);
	const float far = from.distance2D(PnStandsAt(q)) - 145.f;   // his build reach
	float t = ((far > 0.f) ? (far / ((speed > 1.f) ? speed : 1.f)) : 0.f) + Catalog::gBuildTime[d] / ((myBP > 1.f) ? myBP : 1.f);
	const float tM = (Catalog::gCostM[d] - bankM) / ((incM > 0.1f) ? incM : 0.1f);
	const float tE = (Catalog::gCostE[d] - bankE) / ((incE > 0.1f) ? incE : 0.1f);
	if (t < tM)
		t = tM;
	if (t < tE)
		t = tE;
	done = t;
	const int con = (q.w.kind == WK_PLANT) ? PnFirstCon(d) : 0;
	if (con > 0) {
		const float cM = tM + Catalog::gCostM[con] / ((incM > 0.1f) ? incM : 0.1f), cE = tE + Catalog::gCostE[con] / ((incE > 0.1f) ? incE : 0.1f);
		done += Catalog::gBuildTime[con] / ((Catalog::gBuildPower[d] > 1.f) ? Catalog::gBuildPower[d] : 1.f);
		if (done < cM)
			done = cM;
		if (done < cE)
			done = cE;
	}
	return t;
}

// What job q brings once done, metal a second. A generator's own yield is small beside what it lets the next job
// start sooner, which PnJobSec reads. The market's gain carries shortage premiums: one extractor 1,150 away read 22,
// then 73, for its 3 metal/s, and the commander walked to it with no lab begun (Kings Assault, 12-30)
// A plant turns out no more than the metal and the energy coming in: 7.8 metal/s of army read off 5.5 metal and 45 energy
// put the lab before the second extractor in every seat. mix: energy per metal of the first constructor
float PnBrings(PnProj@ q, float incM, float incE, float mix)
{
	const int d = int(q.w.def.id);
	const float fed = (mix > 0.01f) ? (incE / mix) : incM;   // metal the energy income lets us spend
	if (q.w.kind == WK_MEX)
		return SpotM();
	if (q.w.kind == WK_ENERGY) {
		const float conv = Catalog::gMakeE[d] * ConvRate();
		const float frees = (fed < incM) ? AiMin(Catalog::gMakeE[d] / mix, incM - fed) : 0.f;
		return (frees > conv) ? frees : conv;
	}
	return AiMin(q.w.gain, AiMin(fed, incM));
}

// ONE HAND DOES ITS JOBS ONE AFTER THE OTHER, so whichever goes first holds back what the other brings for as long as it
// takes, the walk and the bank it empties included. Scored each on its own, the lab went before the extractor at the
// commander's feet, and an extractor 900 away went before the lab (Comet, 12-30)
PnProj@ PnOneHandFirst(CCircuitUnit@ unit, PnProj@ p)
{
	// what beats the first pick is held against the rest in turn
	for (int k = 0; k < 4; ++k) {
		PnProj@ q = PnOneHandBetter(unit, p);
		if (q is p)
			break;
		@p = q;
	}
	return p;
}

PnProj@ PnOneHandBetter(CCircuitUnit@ unit, PnProj@ p)
{
	if ((ConsOwnedAny() + ConsInFlightAny() > 0) || (Factory::gFactoryCount > 0) || (p.t !is null) || (p.w.def is null))
		return p;
	const int uid = int(unit.id), cd = int(unit.circuitDef.id);
	const float speed = Catalog::gSpeed[cd], myBP = Catalog::gBuildPower[cd];
	const AIFloat3 me = unit.GetPos(ai.frame);
	const float bankM = Eco::MCur(), bankE = Eco::ECur(), incM = Eco::MInc(), incE = Eco::EInc();
	float mix = 0.f;
	for (uint i = 0; (i < gPnOrd.length()) && (mix <= 0.f); ++i) {
		const int con = (!gPnOrd[i].gone && (gPnOrd[i].w.kind == WK_PLANT) && (gPnOrd[i].w.def !is null)) ? PnFirstCon(int(gPnOrd[i].w.def.id)) : 0;
		if (con > 0)
			mix = Catalog::gCostE[con] / AiMax(Catalog::gCostM[con], 1.f);
	}
	const float gP = PnBrings(p, incM, incE, mix);
	const float mexP = (p.w.kind == WK_MEX) ? SpotM() : 0.f;
	float dP = 0.f, dQ = 0.f, dQP = 0.f, dPQ = 0.f;
	const float tP = PnJobSec(p, me, speed, myBP, bankM, bankE, incM, incE, dP);
	const int pd = int(p.w.def.id), pc = (p.w.kind == WK_PLANT) ? PnFirstCon(pd) : 0;
	PnProj@ best = p;
	float bestD = 0.f, bestT = 0.f;
	for (uint i = 0; i < gPnOrd.length(); ++i) {
		PnProj@ q = gPnOrd[i];
		if (q.gone || (q is p) || (q.t !is null) || (q.w.def is null) || !(q.w.gain > 0.f) || !unit.circuitDef.CanBuild(q.w.def)
			|| ((q.w.kind != WK_MEX) && (q.w.kind != WK_ENERGY) && (q.w.kind != WK_PLANT)) || PnExcluded(q, uid)
			|| RecentlyRefused(unit, q.w) || PlFailed(q.w) || !FloorCanReach(unit, q.w.pos) || !ai.BuildSiteSafe(unit, q.w.pos))
			continue;
		if ((q.w.kind == WK_PLANT) && (p.w.kind == WK_PLANT))
			continue;   // one or the other, not both in turn
		const int qd = int(q.w.def.id);
		const int qc = (q.w.kind == WK_PLANT) ? PnFirstCon(qd) : 0;
		const float tQ = PnJobSec(q, me, speed, myBP, bankM, bankE, incM, incE, dQ);
		float mM = bankM + incM * tQ - Catalog::gCostM[qd] - Catalog::gCostM[qc], mE = bankE + incE * tQ - Catalog::gCostE[qd] - Catalog::gCostE[qc];
		PnJobSec(p, PnStandsAt(q), speed, myBP, mM, mE, incM + Catalog::gMakeM[qd] + ((q.w.kind == WK_MEX) ? SpotM() : 0.f), incE + Catalog::gMakeE[qd], dQP);
		mM = bankM + incM * tP - Catalog::gCostM[pd] - Catalog::gCostM[pc];
		mE = bankE + incE * tP - Catalog::gCostE[pd] - Catalog::gCostE[pc];
		PnJobSec(q, PnStandsAt(p), speed, myBP, mM, mE, incM + Catalog::gMakeM[pd] + mexP, incE + Catalog::gMakeE[pd], dPQ);
		const float won = PnBrings(q, incM, incE, mix) * (tP + dPQ - dQ) - gP * (tQ + dQP - dP);
		if (won / tQ > bestD) {
			bestD = won / tQ;
			bestT = tQ;
			@best = q;
		}
	}
	AiLog(Factory::T() + "apex: pn-onehand t=" + ai.teamId + " pick=" + p.w.def.GetName() + " g=" + formatFloat(gP, "", 0, 2)
		+ " t=" + int(dP) + " d=" + int(me.distance2D(p.w.pos)) + " first=" + best.w.def.GetName() + " g=" + formatFloat(PnBrings(best, incM, incE, mix), "", 0, 2)
		+ " t=" + int((best is p) ? tP : bestT) + " d=" + int(me.distance2D(best.w.pos)) + " won=" + formatFloat(bestD, "", 0, 2)
		+ " bank=" + int(bankM) + "/" + int(bankE) + " inc=" + formatFloat(incM, "", 0, 1) + "/" + int(incE));
	return best;
}

PnProj@ PnPick(CCircuitUnit@ unit, float &out s, bool &out help, bool startsOnly = false)
{
	for (int tries = 0; tries < 4; ++tries) {
		PnProj@ p = PnBest(unit, s, help, startsOnly);
		if (p is null)
			return null;
		const float r = PnRoad(unit, p);
		if (((p.w.kind == WK_PLANT) || (p.w.kind == WK_TECH)) && (ai.frame >= gPnRoadDbgAt)) {
			gPnRoadDbgAt = ai.frame + 10 * SECOND;
			Want@ c = WantCopy(p.w);
			c.tripM = 0.f;
			const float v0 = c.value;
			ChargeTrip(c, unit);
			const float v1 = c.value;
			AiLog(Factory::T() + "apex: pn-roaddbg t=" + ai.teamId + " " + unit.circuitDef.GetName() + " " + p.w.def.GetName()
				+ " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z) + " s=" + formatFloat(s, "", 0, 3) + " sv=" + formatFloat(p.sv, "", 0, 2)
				+ " r=" + formatFloat(r, "", 0, 3) + " hot=" + (unit.HotRoadTo(p.w.pos) ? 1 : 0) + " pulled=" + (PnSitePulled(unit, p) ? 1 : 0)
				+ " v0=" + formatFloat(v0 * 1000.f, "", 0, 2) + " trip=" + formatFloat(v1 * 1000.f, "", 0, 2) + " tripM=" + int(c.tripM)
				+ " d=" + int(unit.GetPos(ai.frame).distance2D(p.w.pos)));
		}
		if ((p.w.kind == WK_ENERGY) && (ai.frame >= gPnRoadEAt)) {
			gPnRoadEAt = ai.frame + 10 * SECOND;
			AiLog(Factory::T() + "apex: pn-roade t=" + ai.teamId + " " + unit.circuitDef.GetName() + " " + p.w.def.GetName()
				+ " s=" + formatFloat(s, "", 0, 3) + " r=" + formatFloat(r, "", 0, 3) + " gain=" + formatFloat(p.w.gain, "", 0, 2)
				+ " plan=" + formatFloat(PlanPowerOf(p.w, int(p.w.def.id)), "", 0, 2) + " loss=" + formatFloat(ExpectedLossAt(p.w.pos, p.w.def.costM), "", 0, 3)
				+ " d=" + int(unit.GetPos(ai.frame).distance2D(p.w.pos)));
		}
		if (r > 0.f) {
			s *= r;
			return (help || startsOnly) ? p : PnOneHandFirst(unit, p);
		}
		if (p.w.kind == WK_MEX) {
			const int why = unit.HotRoadTo(p.w.pos) ? 0 : (PnSitePulled(unit, p) ? 1 : 2);
			++gPnRoadWhy[why];
			if (ai.frame >= gPnRoadMexAt) {
				gPnRoadMexAt = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: pn-roadmex t=" + ai.teamId + " hot=" + gPnRoadWhy[0] + " pulled=" + gPnRoadWhy[1]
					+ " priced=" + gPnRoadWhy[2] + " last=" + unit.circuitDef.GetName() + " d=" + int(unit.GetPos(ai.frame).distance2D(p.w.pos))
					+ " mexRoad=" + formatFloat(PnMexRoad(unit, p), "", 0, 3) + " sv=" + formatFloat(p.sv, "", 0, 2));
			}
		}
		PnExclude(p, int(unit.id));
		++gPnRoad;
	}
	s = 0.f;
	return null;
}

// The order for this hand on project p: the started task to help, or a new start. null when the start was refused
// (the project leaves the list and the ground is remembered for this hand).
// The next site of a def just started: the same def reads the same plan, so it takes the started one's price, joins
// the order, and the hands still choosing this round read it.
int gPnNextLogN = 0;
void PnPriceNext(PnProj@ q, PnProj@ from)
{
	if ((from.w.kind == WK_ENERGY) || (from.w.kind == WK_NANO)) {
		if ((gPnNextLogN++ % 4) == 0)
			AiLog(Factory::T() + "apex: pn-next t=" + ai.teamId + " from=" + from.w.def.GetName()
				+ " next=" + ((q is null) ? "none" : q.w.def.GetName()) + " same=" + (((q !is null) && (q.w.def is from.w.def)) ? 1 : 0)
				+ " fromSv=" + formatFloat(from.sv, "", 0, 2) + " live=" + gMfLive.length());
	}
	if ((q is null) || (q.t !is null) || !(q.w.def is from.w.def))
		return;
	q.eta = from.eta;
	q.etaN = from.etaN;
	q.etaAt = from.etaAt;
	q.rowM = from.rowM;
	q.genK = from.genK;
	q.svA = from.svA;
	q.dep = from.dep;
	q.svAN = from.svAN;
	q.crew = from.crew;
	q.crewP = from.crewP;
	PnScaleOne(q);
	uint at = 0;
	while ((at < gPnOrd.length()) && (gPnOrd[at].sv >= q.sv))
		++at;
	gPnOrd.insertAt(at, q);
	for (uint k = 0; k < gMfLive.length(); ++k) {
		if (gMfLive[k])
			gMfStale[k] = true;
	}
}

// The planner priced helping every rising frame against this start before it chose the start; the executor's own
// fold onto a smaller rising generator re-decided it on another measure (12-14 Carrot: a T2 constructor's fusion turned
// into help on a basic solar four times in a row, each fusion project then read failed: 19 in 8 games).
bool gPnExecuting = false;

int gPnAllyGone = 0;
IUnitTask@ PnGive(CCircuitUnit@ unit, PnProj@ p, bool help, float s)
{
	if (help) {
		++gPnHelp;
		if (p.hands.find(int(unit.id)) < 0)
			p.hands.insertLast(int(unit.id));
		PnNote(unit, p, s, true);
		PnExpect(unit, p, true);
		return p.t;
	}
	// A SPOT AN ALLY TOOK SINCE THE CENSUS IS NO PROJECT: the DLL closes the claim on its first look (CBMexTask::
	// Reevaluate), and a plan kept five rounds sent 290-360 hands a 4v4 across the map to die there (Comet 12-19)
	if ((p.w.kind == WK_MEX) && (p.w.spotId >= 0) && ai.MexAllyBlocked(p.w.def, p.w.pos)) {
		++gPnAllyGone;
		const int ai0 = gPn.findByRef(p);
		if (ai0 >= 0)
			PnDrop(ai0);
		return null;
	}
	Want@ w = WantCopy(p.w);
	gPnExecuting = true;
	IUnitTask@ t = ExecuteWant(unit, w);
	gPnExecuting = false;
	if (t is null) {
		NoteRefused(unit, w);
		++gPnRefused;
		const int i = gPn.findByRef(p);
		if (i >= 0)
			PnDrop(i);
		return null;
	}
	@p.t = t;
	p.started = ai.frame;
	p.hands.resize(0);
	p.hands.insertLast(int(unit.id));
	if (OnMap(t.GetBuildPos()))
		p.w.pos = t.GetBuildPos();
	++gPnStart;
	gPnUsed = true;
	if (p.w.kind == WK_PROTECT) {
		for (uint fs = gPnFrontFwdFrom; fs < gPnFrontSlots.length(); ++fs) {
			if (gPnFrontSlots[fs].distance2D(p.w.pos) < 200.f) {
				AiLog(Factory::T() + "apex: fwd-gun t=" + ai.teamId + " " + p.w.def.GetName() + " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z)
					+ " by=" + unit.circuitDef.GetName() + " n=" + (++gPnFwdGuns));
				break;
			}
		}
	}
	ai.LearnedBuildAsk(unit, p.w.def);
	bool shared = false;
	for (uint k = 0; k < gPn.length(); ++k) {
		if ((gPn[k] !is p) && (gPn[k].t is t)) {
			shared = true;
			break;
		}
	}
	if (!shared) {
		gPnOwedM += Catalog::gCostM[int(p.w.def.id)];
		gPnOwedE += Catalog::gCostE[int(p.w.def.id)];
		gPnOwedT += Catalog::gBuildTime[int(p.w.def.id)];
	}
	gPnQueueS = PnQueueSec();
	BoardStarted(w, t);
	MemoEvictKind(w.kind, (w.kind == WK_MEX) ? w.spotId : -1);
	if (p.src == PN_ASK) {
		// the other open offers of this kind and def were priced before this one started
		for (uint i = 0; i < gPn.length(); ) {
			PnProj@ q = gPn[i];
			if ((q !is p) && (q.t is null) && (q.src == PN_ASK) && (q.w.kind == p.w.kind) && (q.w.def is p.w.def)) {
				PnDrop(i);
				continue;
			}
			++i;
		}
		// the start took that kind's site: its next site is asked now, the one question the start changed
		const int ui = gPnUd.find(p.askUd);
		const int si = PN_STEPS.find(p.askStep);
		const uint nBefore = gPn.length();
		if ((ui >= 0) && (si >= 0))
			PnAskItem(uint(ui) * PN_STEPS.length() + uint(si));
		// ...and priced now, not a round later: unpriced, it waited 8-22 s while the round's other hands took far
		// extractors, one generator start per round (12-14 Carrot: advanced solar starts a round apart in 8 of 8 games)
		if (gPn.length() <= nBefore)
			PnPriceNext(null, p);
		for (uint i = nBefore; i < gPn.length(); ++i)
			PnPriceNext(gPn[i], p);
	}
	PnExpect(unit, p, false);
	PnNote(unit, p, s, false);
	return t;
}

// What a hand's own hand work is worth on the same scale: guarding a factory, weighted by the build-power row.
float PnHandV(CCircuitUnit@ unit)
{
	Want@ aw = ProposeStep(13, unit);
	if ((aw is null) || IsAssistEco(aw) || (aw.value <= 0.f))
		return 0.f;
	// ...on the projects' own scale, never above what the economy's best buys per metal (PnScaleOne): read against a nano
	// at 1.7, a lab assist at 39 scored twenty nanos and the commander guarded the lab from minute 1.5 to 4.8 while
	// every extractor and generator went to constructors (Comet 12-15)
	const int g = int(Brain::BUILDPOWER);
	float ref = gPnBest[g];
	if (gPnBest[int(Brain::ECONOMY)] > ref)
		ref = gPnBest[int(Brain::ECONOMY)];
	for (int k = 0; (ref <= 0.f) && (k < PN_GROUPS); ++k)
		ref = (gPnBest[k] > ref) ? gPnBest[k] : ref;
	return (ref > 0.f) ? (gPnMult[g] * aw.value / ref) : 0.f;
}

// Retiring an obsolete building, on the projects' scale the same way.
int gPnReclaimN = 0, gPnReclaimLogAt = 0;
float PnReclaimV(CCircuitUnit@ unit, Want@ &out rw)
{
	@rw = ProposeStep(9, unit);
	if ((rw !is null) && (rw.kind == WK_RECLAIM) && (rw.def !is null) && PnBuysDef(int(rw.def.id)))
		@rw = null;   // retired and bought again
	// ...or the wall that pens a unit of ours (step 11), whichever is worth more: only the election offered it, so
	// under the planner a commander walled in by its own wind turbines never ate one (Isthmus economy game, 12-28)
	Want@ pw = ProposeStep(11, unit);
	if ((pw !is null) && (pw.kind == WK_RECLAIM) && (pw.def !is null)
		&& ((rw is null) || (rw.kind != WK_RECLAIM) || (rw.def is null) || (pw.value > rw.value)))
		@rw = pw;
	if ((rw is null) || (rw.kind != WK_RECLAIM) || (rw.def is null) || (rw.value <= 0.f))
		return 0.f;
	const int g = int(Brain::ECONOMY);
	float ref = gPnBest[g];
	for (int k = 0; (ref <= 0.f) && (k < PN_GROUPS); ++k)
		ref = (gPnBest[k] > ref) ? gPnBest[k] : ref;
	return (ref > 0.f) ? (gPnMult[g] * rw.value / ref) : 0.f;
}

// Anti-air while air is over us goes to the hand the election's own emergency claims.
bool PnAaEmerg()
{
	return AatOn() ? AatPanic() : (!ProtAnyComing(PROT_AA) && (Military::AirSeenEver() > 0.f));
}

// THE PLANNER CHOOSES THE HANDS. Each tick: every free hand's best project; the best pair anywhere is matched first
// (the T2 hand nearest the best upgrade starts it), then only the hands whose pick that changed are scored again, until
// no free hand adds more to a project than its own hand work is worth. Orders go out at once.
int gPnPushN = 0;
int gPnWalkSwapN = 0;
void PlannerPush()
{
	if (!PlannerOn())
		return;
	PlannerWork();
}

// Free hands matched to projects best score first, a step per call so a big base never stalls one frame: the picks
// are taken one hand per step, then one assignment per step. A hand whose pick another took is picked again only
// when it reaches the top, since a pick only loses score when its project is taken.
array<int> gMfId;
array<PnProj@> gMfPick;
array<float> gMfS;
array<bool> gMfH;
array<bool> gMfLive;
array<bool> gMfStale;
array<float> gMfHandV;
int gMfStage = 0;

// THE HANDS COMING FREE: where and when each busy hand will be done with its planner job. A start is worth only the
// arrival it saves over the soonest of them; matched against the free hands alone, the commander was sent 3,152 home
// for a solar a constructor 100 away finished minutes before he could arrive (4v4 Comet 12-21).
array<int> gHfId;
array<float> gHfT, gHfX, gHfZ, gHfSpd;
array<int> gHfUd;
void PnHandsComing()
{
	gHfId.resize(0);
	gHfT.resize(0);
	gHfX.resize(0);
	gHfZ.resize(0);
	gHfSpd.resize(0);
	gHfUd.resize(0);
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || PnFree(u) || (u.task is null))
			continue;
		const int ud = int(u.circuitDef.id);
		const float spd = Catalog::gSpeed[ud];
		if (spd <= 1.f)
			continue;
		for (uint k = 0; k < gPn.length(); ++k) {
			PnProj@ q = gPn[k];
			if (!(q.t is u.task) || q.t.IsDead())
				continue;
			const AIFloat3 at = q.framed ? q.framePos : q.w.pos;
			float crew = PnCrewBP(q, u);
			if (crew < 1.f)
				crew = Catalog::gBuildPower[ud];
			const float bt = Catalog::gBuildTime[int(q.w.def.id)] * (1.f - Requests::Progress(q.t)) / ((crew > 1.f) ? crew : 1.f);
			gHfId.insertLast(int(u.id));
			gHfT.insertLast(u.GetPos(ai.frame).distance2D(at) / spd + bt);
			gHfX.insertLast(at.x);
			gHfZ.insertLast(at.z);
			gHfSpd.insertLast(spd);
			gHfUd.insertLast(ud);
			break;
		}
	}
}

// seconds until a busy hand other than this one could stand at the site; -1 when none can build it
float PnSoonestOther(const Want@ w, int uid)
{
	float best = -1.f;
	for (uint i = 0; i < gHfId.length(); ++i) {
		if ((gHfId[i] == uid) || !Catalog::Def(gHfUd[i]).CanBuild(w.def))
			continue;
		const float t = gHfT[i] + w.pos.distance2D(AIFloat3(gHfX[i], 0.f, gHfZ[i])) / gHfSpd[i];
		if ((best < 0.f) || (t < best))
			best = t;
	}
	return best;
}

void PnMatchBegin()
{
	PnTrips();
	PnHandsComing();
	ComWalkInsert();
	gMfId.resize(0);
	for (uint i = 0; i < gWorkers.length(); ++i) {
		if (PnFree(gWorkers[i]))
			gMfId.insertLast(int(gWorkers[i].id));
	}
	if (PnAaEmerg() && (gMfId.length() > 0))
		gMfId.removeAt(0);
	const uint n = gMfId.length();
	gMfPick.resize(0);
	gMfPick.resize(n);
	gMfS.resize(0);
	gMfS.resize(n);
	gMfH.resize(0);
	gMfH.resize(n);
	gMfLive.resize(0);
	gMfLive.resize(n);
	gMfStale.resize(0);
	gMfStale.resize(n);
	gMfHandV.resize(0);
	gMfHandV.resize(n);
	for (uint k = 0; k < n; ++k) {
		gMfS[k] = 0.f;
		gMfH[k] = false;
		gMfLive[k] = true;
		gMfStale[k] = false;
		gMfHandV[k] = -1.f;
	}
	gMfStage = 1;
}

CCircuitUnit@ PnMatchUnit(uint k)
{
	CCircuitUnit@ u = ai.GetTeamUnit(Id(gMfId[k]));
	if ((u is null) || !PnFree(u)) {
		gMfLive[k] = false;
		return null;
	}
	return u;
}

// false once every hand is placed or out of projects
bool PnMatchStep()
{
	const uint n = gMfId.length();
	if (gMfStage == 1) {
		if (gPnCur < n) {
			CCircuitUnit@ u = PnMatchUnit(gPnCur);
			if (u !is null) {
				float ps = 0.f;
				bool ph = false;
				@gMfPick[gPnCur] = PnPick(u, ps, ph);
				gMfS[gPnCur] = ps;
				gMfH[gPnCur] = ph;
			}
			++gPnCur;
			return true;
		}
		gMfStage = 2;
	}
	int bu = -1;
	float bs = 0.f;
	for (uint k = 0; k < n; ++k) {
		if (gMfLive[k] && (gMfPick[k] !is null) && (gMfS[k] > bs)) {
			bs = gMfS[k];
			bu = int(k);
		}
	}
	if (bu < 0)
		return false;
	CCircuitUnit@ u = PnMatchUnit(uint(bu));
	if (u is null)
		return true;
	if (gMfStale[bu] || (gPn.findByRef(gMfPick[bu]) < 0)) {
		gMfStale[bu] = false;
		float ps = 0.f;
		bool ph = false;
		@gMfPick[bu] = PnPick(u, ps, ph);
		gMfS[bu] = ps;
		gMfH[bu] = ph;
		return true;
	}
	if (gMfHandV[bu] < 0.f)
		gMfHandV[bu] = PnHandV(u);
	if (bs <= gMfHandV[bu]) {
		gMfLive[bu] = false;
		return true;
	}
	PnProj@ taken = gMfPick[bu];
	// a price from before another unlock was framed is read again: the round's prices are a round old
	if (!gMfH[bu] && (taken.w.kind == WK_TECH) && PnTechRunning(taken)) {
		const float bought = PnEtaUnlockBought(taken);
		if ((bought > taken.eta) && (bought < ETA_BIG) && (gPnEtaMin < ETA_BIG)) {
			taken.eta = bought;
			taken.sv = PnUnlockSv(taken, bought);
			for (uint k = 0; k < n; ++k) {
				if (gMfLive[k] && (gMfPick[k] is taken))
					gMfStale[k] = true;
			}
			return true;
		}
	}
	IUnitTask@ t = PnGive(u, taken, gMfH[bu], bs);
	if (t !is null) {
		gMfLive[bu] = false;
		if (!(u.task is t)) {
			aiBuilderMgr.AssignTask(u, t);
			++gPnPushN;
		}
	}
	for (uint k = 0; k < n; ++k) {
		if (gMfLive[k] && (gMfPick[k] is taken))
			gMfStale[k] = true;
	}
	return true;
}

// A HAND ON A STANDING FRAME MAY LEAVE IT FOR A START (his: a few T2 constructors start the T2 buildings, T1 hands
// finish them). Once the frame stands any hand can lathe it, so what keeps a hand there is only what it adds: its share
// of the frame's remaining time. When the best open start it could make is worth more, it goes; the frame it leaves is
// a help every free hand can take. Free hands were matched first, so an open project still open is one none of them
// took.
int gPnLeft = 0;
int gPnBare = 0;

// What this hand adds to its own frame over the crew that stays on it: the frame's worth times the share of its time
// to done that leaving adds (the release that assumed a replacement was free left 11 T2 lab frames and 55 extractor
// frames to decay in 8 games).
float PnStay(PnProj@ p, CCircuitUnit@ u, PnProj@ q)
{
	gStayRelief = 0.f;
	const float left = 1.f - Requests::Progress(p.t);
	if (left <= 0.f)
		return 0.f;
	const int d = int(p.w.def.id);
	const float myBP = Catalog::gBuildPower[int(u.circuitDef.id)];
	const float work = Catalog::gBuildTime[d] * left;
	const float mInc = Eco::MInc();
	// ...paid first from the bank, less what the other open frames owe: waited on income alone, the commander's first lab
	// read 166 s on 964 metal banked and was left for a wind (Full Metal Plate 12-18)
	const float selfM = Catalog::gCostM[d] * left;
	float bankForM = Eco::MCur() - (gPnOwedM - selfM);
	bankForM = (bankForM > 0.f) ? ((bankForM < selfM) ? bankForM : selfM) : 0.f;
	const float feedS = (mInc > 0.1f) ? ((selfM - bankForM) / mInc) : 0.f;
	// WHAT LEAVING COSTS IS HOW MUCH LATER THE FRAME IS DONE. Only the hands at it are lathing; a hand still walking
	// starts when it arrives, and a frame with nobody at it waits for the next hand (counted as lathing, the walkers let
	// the one building leave: 137 leaves a game against 71 finished, 15.8 frames decayed against the release's 8.5).
	// With nobody else coming, no hand is free to send (this one is being offered other work because none is): the
	// next hand at it is this one, back from the job it leaves for (priced as a few seconds of order latency, lone
	// hands left 289 times a game and 106 frames decayed).
	const float ring = PnRingBP(p);   // turrets in reach lathe it whether this hand stays or not
	const float here = PnCrewBP(p, u, true) + ring;
	const float all = PnCrewBP(p, u) + ring;
	const float mySp = Catalog::gSpeed[int(u.circuitDef.id)];
	const AIFloat3 me = u.GetPos(ai.frame);
	// arrive: the first walker; cap: the first walker able to raise the frame again should it decay away
	float arrive = -1.f, cap = -1.f;
	for (uint h = 0; h < p.hands.length(); ++h) {
		CCircuitUnit@ w = ai.GetTeamUnit(Id(p.hands[h]));
		if ((w is null) || (w is u) || PnAtFrame(p, w))
			continue;
		const float sp = Catalog::gSpeed[int(w.circuitDef.id)];
		if (sp <= 1.f)
			continue;
		const float s = w.GetPos(ai.frame).distance2D(p.w.pos) / sp;
		if ((arrive < 0.f) || (s < arrive))
			arrive = s;
		if (w.circuitDef.CanBuild(p.w.def) && ((cap < 0.f) || (s < cap)))
			cap = s;
	}
	const float arriveSent = arrive;   // the first hand already sent, before this one's own return stands in
	float back = -1.f;
	if ((q !is null) && (mySp > 1.f)) {
		const int qd = int(q.w.def.id);
		float qLeft = 1.f;
		if ((q.t !is null) && !q.t.IsDead())
			qLeft = 1.f - Requests::Progress(q.t);
		const float qBP = (q.crew > myBP) ? q.crew : myBP;
		back = me.distance2D(q.w.pos) / mySp + Catalog::gBuildTime[qd] * qLeft / qBP + q.w.pos.distance2D(p.w.pos) / mySp;
	}
	if (arrive < 0.f)
		arrive = back;
	const float capSent = cap;   // a hand already sent that can raise it again
	if ((cap < 0.f) || ((back >= 0.f) && (back < cap)))
		cap = back;
	if (arrive < 0.f)
		arrive = Requests::StartLatencyS();
	if (cap < 0.f)
		cap = arrive;
	float tOff;
	float offWait = 0.f;
	float offFeed = feedS;
	bool lostWhole = false;
	if (here > 0.f)
		tOff = work / here;
	else {
		// A FRAME NOBODY LATHES DOES NOT WAIT: past the game's decay delay it loses progress at a rate inverse to its
		// build time (the metal comes back), so what the next hand finds is that much less built. Priced as waiting,
		// abandoned extractor frames were gone in a median 12-16 s while the planner expected them finished later.
		const float bpNext = (all > 0.f) ? all : myBP;
		float lost = 0.f;
		if (gPnDecayD < -1.5f) {
			gPnDecayD = ai.GetDecayDelayS();
			gPnDecayK = ai.GetDecaySpeed();
		}
		const float bt = Catalog::gBuildTime[d];
		if ((gPnDecayD >= 0.f) && (arrive > gPnDecayD) && (bt * gPnDecayK > 0.f))
			lost = (arrive - gPnDecayD) / (bt * gPnDecayK);
		if (lost < 1.f - left) {
			tOff = arrive + (work + lost * bt) / bpNext;
			offWait = arrive;
			offFeed = (mInc > 0.1f) ? (Catalog::gCostM[d] * (left + lost) / mInc) : 0.f;
		} else {
			// gone before anyone comes: the walkers find nothing to help, and it starts over when a hand that can raise
			// it arrives (failed extractor upgrades: the one T2 hand left a 1-2% frame, T1 helpers still on the road)
			tOff = cap + Requests::StartLatencyS() + bt / bpNext;
			offWait = cap + Requests::StartLatencyS();
			offFeed = (mInc > 0.1f) ? (Catalog::gCostM[d] / mInc) : 0.f;
			// ...BUT ONLY A HAND ALREADY SENT IS COMING. This one's return after the other job is a choice the planner
			// makes again then, with the frame gone and the start to pay again: priced as its return, a lone hand left
			// the advanced lab it had just walked to for an advanced solar, and 80 of 101 failed advanced labs on
			// Carrot Mountains followed such a leave, none of them resumed (frames dropped: a third of the metal we
			// started, the releases 6-7%). With nobody sent, leaving gives up the project.
			lostWhole = capSent < 0.f;
		}
		// The same holds before it is gone: its own return is not a promise either. A lone hand left an advanced lab at
		// 4% for a wind turbine, priced as back in 17 s, and nobody came (Carrot 12-13: no advanced lab in 16 min).
		if (capSent < 0.f)
			lostWhole = true;
	}
	float myWalk = 0.f;
	if (!PnAtFrame(p, u))
		myWalk = (mySp > 1.f) ? (me.distance2D(p.w.pos) / mySp) : 0.f;
	float rest = work - here * myWalk;
	if (rest < 0.f)
		rest = 0.f;
	float tOn = myWalk + rest / (here + myBP);
	// staying does not turn the walkers back: they join when they arrive
	if ((here <= 0.f) && (all > 0.f) && (arrive > myWalk) && (rest > myBP * (arrive - myWalk)))
		tOn = arrive + (rest - myBP * (arrive - myWalk)) / (myBP + all);
	if (tOn > tOff)
		tOn = tOff;
	// metal-bound, a frame left alone still waits: it draws nothing until a hand is back (the commander left a lone
	// first lab three times priced as no later, Carrot 12-13: the lab stood at 4.7 min against the release's 0.8)
	if (tOff < offWait + offFeed)
		tOff = offWait + offFeed;
	if (tOn < feedS)
		tOn = feedS;
	// ...and energy-bound, it rises at the energy it gets, hand or no hand: priced at its lathe the commander stood 158 s
	// on an extractor due in 6 beside a lab drawing the income, while solars it could raise on metal alone waited
	// (Red Comet +0, 12-15)
	const float tLathe = tOn;
	if (Catalog::gCostE[d] > 0.f) {
		const float eNet = PnENet();
		// ...on both sides, with the same hands: the walkers join either way, and a frame left to them still rises only
		// at the energy it gets once they arrive. Floored on staying alone, an advanced lab 73-82% built read 108 s with
		// this hand on it and 29 s left to the walkers, and four such frames a game were left (his Great Divide watch, 12-17)
		const float onS = myWalk + left * EnergyShareSec(d, Catalog::gBuildTime[d] / (all + myBP), eNet, myBP, Catalog::gCostE[d] * left);
		if (tOn < onS)
			tOn = onS;
		const float bpOff = (all > 0.f) ? all : myBP;
		const float offS = ((here > 0.f) ? 0.f : offWait) + left * EnergyShareSec(d, Catalog::gBuildTime[d] / bpOff, eNet);
		if (tOff < offS)
			tOff = offS;
	}
	gStayOffS = tOff;
	gStayOnS = tOn;
	// THE HANDOFF: alone at the frame with a hand on its way, this one can lathe until that hand arrives and then go
	if ((here <= 0.f) && (arriveSent > 0.f) && (all > 0.f) && PnAtFrame(p, u)) {
		gStayRelief = arriveSent;
		float restH = work - myBP * arriveSent;
		if (restH < 0.f)
			restH = 0.f;
		gStayHandS = arriveSent + restH / all;
		if (gStayHandS < feedS)
			gStayHandS = feedS;
	}
	// a start is priced at its whole bill (PnScore), and staying pays only what is left of it: priced at its bare worth
	// the commander left an extractor 16% built for a like one 3 s off, 0.118 against 0.126 (his watch game, 12-13)
	// ...and on the same scale as the start it is weighed against: a running extractor's worth read 0.05 against 0.245
	// for a like one beside it, so staying is this hand's start of this same project, paid only for what is left
	float whole = 0.f;
	if (lostWhole || (here <= 0.f)) {
		bool asHelp = false;
		float s = PnScore(p, u, me, mySp, myBP, asHelp, true);
		if (s < p.sv)
			s = p.sv;
		whole = (left > 0.05f) ? (s / left) : (s / 0.05f);
		// ...DELIVERED WHEN ITS ENERGY LETS IT STAND, not at its lathe: the worth is the project's over its time, and a
		// frame the income cannot feed pays that much later. Priced on time, the commander stood 100-140 s on an
		// extractor at 42-73% beside the lab's first constructor on 30 E/s, 270 s expected against 10 for a solar that
		// needs no energy, stay 1.8 against 1.0 (plansync20, the three most stalled of 12 openings)
		if (tOn > tLathe)
			whole *= ((tLathe > 1.f) ? tLathe : 1.f) / ((tOn > 1.f) ? tOn : 1.f);
	}
	if (lostWhole)
		return whole;
	const float late = (tOn >= tOff) ? 0.f : (p.sv * (tOff - tOn) / tOff);
	if (here > 0.f)
		return late;
	// ...and a hand on its way is a promise kept at the rate sent hands have arrived this game: the rest were sent on
	// to other work, and the frame is given up as if nobody was coming
	const float pArr = (float(gPnTripArr) + 3.f) / (float(gPnTripArr + gPnTripOff) + 4.f);
	return pArr * late + (1.f - pArr) * whole;
}
int gPnTripArr = 0, gPnTripOff = 0;
// WHAT A TRIP TAKES PAST DISTANCE OVER TOP SPEED, per constructor type, from the trips that arrived: a flier lifts, turns
// and settles, and its 4-6 s hops took 11-13 while a ground hand's 18 took 18. Priced at top speed, a quarter of the
// fliers sent to help found the frame already standing (his 12-27 economy watch)
array<float> gTrOff;
float PnTripOff(CCircuitUnit@ u, float dist)
{
	const int ud = int(u.circuitDef.id);
	if ((ud >= int(gTrOff.length())) || (gTrOff[ud] <= 0.f) || (dist <= Catalog::gBuildDist[ud]))
		return 0.f;
	return gTrOff[ud];
}

// EXPECTED AGAINST REAL: every order logs the walk, the metal wait and the lathe the planner priced; the hand's
// arrival, the project's end and a left frame's end log what came of it (matches/pn_expect.py compares them).
float gStayOffS = 0.f, gStayOnS = 0.f;
float gStayRelief = 0.f, gStayHandS = 0.f;   // PnStay: the sent hand's arrival, the frame's time with a handoff then
float gLvTStay = 0.f, gLvTLeave = 0.f;   // PnLeaveGain: the other job's done time staying / leaving now
int gPnHandoff = 0;
// The game's frame decay (CircuitAI binding, read once): delay seconds (< 0 never), seconds per progress per build time.
float gPnDecayD = -2.f, gPnDecayK = 0.f;
int gPnSerial = 0;
array<int> gTrUid;
array<int> gTrAt;
array<float> gTrWalk;
array<PnProj@> gTrProj;

// A SPOT A TEAMMATE'S HAND REACHES FIRST IS THEIRS: every seat priced every open spot as its own, walked to it, and
// the engine closed the claim when the nearer seat's extractor went up (4v4 Comet 12-19: 290-360 hands a game sent to
// spots an ally took). Each claim is posted with its arrival; a later hand keeps only its chance of being first.
const int SC_BOARD = 20000;
const float SC_LATE_S = 45.f;
void SpotClaimPut(int si, float arriveF)
{
	if (si < 0)
		return;
	const float who = ai.GetTeamBoard(SC_BOARD + 2 * si, 0.f);
	const float at = ai.GetTeamBoard(SC_BOARD + 2 * si + 1, 0.f);
	if ((who > 0.f) && (int(who) - 1 != ai.teamId) && (at + SC_LATE_S * SECOND > float(ai.frame)) && (at <= arriveF))
		return;
	ai.SetTeamBoard(SC_BOARD + 2 * si, float(ai.teamId + 1));
	ai.SetTeamBoard(SC_BOARD + 2 * si + 1, arriveF);
}
void SpotClaimClear(int si)
{
	if ((si >= 0) && (int(ai.GetTeamBoard(SC_BOARD + 2 * si, 0.f)) - 1 == ai.teamId))
		ai.SetTeamBoard(SC_BOARD + 2 * si, 0.f);
}
int gScShared = 0;
float SpotTeamShare(int si, float mySec)
{
	if (si < 0)
		return 1.f;
	const float who = ai.GetTeamBoard(SC_BOARD + 2 * si, 0.f);
	if ((who <= 0.f) || (int(who) - 1 == ai.teamId))
		return 1.f;
	const float at = ai.GetTeamBoard(SC_BOARD + 2 * si + 1, 0.f);
	if (at + SC_LATE_S * SECOND <= float(ai.frame))
		return 1.f;
	float tA = (at - float(ai.frame)) / float(SECOND);
	if (tA < 0.f)
		tA = 0.f;
	const float tMe = (mySec > 0.f) ? mySec : 0.f;
	++gScShared;
	return (tA + tMe > 0.f) ? (tA / (tA + tMe)) : 0.5f;
}

// THE HANDS OWED FOR A SPOT ARE OWED UNLESS A TEAMMATE'S HAND GETS THERE FIRST: an open spot is ours to race for
// however near an ally stands (his 12-20: take what you can as soon as you can). Weighted by the nearer seat, a 16-AI
// side made 10.8k metal by minute 10 per seat to v0.5.28's 18.0k on 17 extractors to its 30 (Flats and Forests).
float PnOweShare(int si, const AIFloat3& in pos)
{
	if (!Builder::gHomeSet)
		return 1.f;
	const float conSpd = ((gPnUd.length() > 0) && (Catalog::gSpeed[gPnUd[0]] > 1.f)) ? Catalog::gSpeed[gPnUd[0]] : 50.f;
	return SpotTeamShare(si, Builder::gHomePos.distance2D(pos) / conSpd);
}

void PnExpect(CCircuitUnit@ unit, PnProj@ p, bool help)
{
	const int ud = int(unit.circuitDef.id);
	const float sp = Catalog::gSpeed[ud];
	const float dist = unit.GetPos(ai.frame).distance2D(p.w.pos);
	const float walk = (sp > 1.f) ? (dist / sp) : -1.f;
	const int d = int(p.w.def.id);
	float left = 1.f;
	if (help && (p.t !is null) && !p.t.IsDead())
		left = 1.f - Requests::Progress(p.t);
	const float crew = (p.crew > 1.f) ? p.crew : Catalog::gBuildPower[ud];
	const float ring = PnRingBP(p);
	const float build = Catalog::gBuildTime[d] * left / (((crew > 1.f) ? crew : 1.f) + ring);
	const float queue = help ? 0.f : gPnQueueS;
	if (!help) {
		p.expAt = ai.frame;
		p.expDoneS = ((walk > 0.f) ? walk : 0.f) + queue + build;
		gPnWalkS = gPnWalkS * 0.98f + ((walk > 0.f) ? walk : 0.f);
		gPnBuildS = gPnBuildS * 0.98f + build;
		if ((p.w.kind == WK_MEX) && (p.w.spotId >= 0))
			SpotClaimPut(p.w.spotId, float(ai.frame) + ((walk > 0.f) ? walk : 0.f) * float(SECOND));
	}
	AiLog(Factory::T() + "apex: pn-expect t=" + ai.teamId + " p=" + p.id + " u=" + unit.id + (help ? " help " : " start ")
		+ KindName(p.w.kind) + ":" + p.w.def.GetName() + " dist=" + int(dist) + " walk=" + int(walk)
		+ " queue=" + int(queue) + " build=" + int(build) + " crew=" + int(crew) + " ring=" + int(ring) + " left=" + formatFloat(left, "", 0, 2));
	for (uint i = 0; i < gTrUid.length(); ++i) {
		if (gTrUid[i] == int(unit.id)) {
			gTrUid.removeAt(i);
			gTrAt.removeAt(i);
			gTrWalk.removeAt(i);
			gTrProj.removeAt(i);
			break;
		}
	}
	gTrUid.insertLast(int(unit.id));
	gTrAt.insertLast(ai.frame);
	gTrWalk.insertLast(walk);
	gTrProj.insertLast(p);
}

void PnTrips()
{
	for (uint i = 0; i < gTrUid.length(); ) {
		PnProj@ p = gTrProj[i];
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gTrUid[i]));
		const float s = float(ai.frame - gTrAt[i]) / float(SECOND);
		string how = "";
		if (u is null)
			how = "dead";
		else if ((p.t is null) || p.t.IsDead())
			how = "ended";
		else if (!(u.task is p.t)) {
			how = "diverted";
			IUnitTask@ nt = u.task;
			if (nt is null)
				how += " to=none";
			else {
				how += " to=" + int(nt.GetType()) + "/" + ((nt.GetType() == Task::Type::BUILDER) ? int(nt.GetBuildType()) : -1);
				for (uint k = 0; k < gPn.length(); ++k) {
					if (gPn[k].t is nt) {
						how += ":pn" + gPn[k].id;
						break;
					}
				}
			}
		} else if (PnAtFrame(p, u))
			how = "arrived";
		if (how.isEmpty()) {
			++i;
			continue;
		}
		AiLog(Factory::T() + "apex: pn-real t=" + ai.teamId + " p=" + p.id + " u=" + gTrUid[i] + " " + how
			+ " after=" + int(s) + " expWalk=" + int(gTrWalk[i]));
		if (how == "arrived") {
			++gPnTripArr;
			const int ud = int(u.circuitDef.id);
			if (int(gTrOff.length()) <= ud)
				gTrOff.resize(uint(ud + 1));
			gTrOff[ud] += 0.1f * (s - gTrWalk[i] - gTrOff[ud]);
		}
		else if ((how == "dead") || (how.findFirst("diverted") == 0))
			++gPnTripOff;
		gTrUid.removeAt(i);
		gTrAt.removeAt(i);
		gTrWalk.removeAt(i);
		gTrProj.removeAt(i);
	}
}

void PnRealEnd(PnProj@ p, const string &in how)
{
	if (p.expAt < 0)
		return;
	AiLog(Factory::T() + "apex: pn-end t=" + ai.teamId + " p=" + p.id + " " + p.w.def.GetName() + " " + how
		+ " took=" + int(float(ai.frame - p.expAt) / float(SECOND)) + " exp=" + int(p.expDoneS)
		+ ((p.leaveAt >= 0) ? (" sinceLeave=" + int(float(ai.frame - p.leaveAt) / float(SECOND))
			+ " expOff=" + int(p.leaveOffS)) : ""));
}

// STAYING DELAYS THE OTHER JOB, IT DOES NOT FORFEIT IT: what leaving buys is q done that much sooner than if this hand
// finishes p first and then goes, the same currency as PnStay's delay to p. Priced at q's whole worth, a lone hand left
// a 53% extractor for another (Mithril eco game: 142 of 161 failed extractors followed a leave).
// Seconds until q stands if u stays on p: the soonest any other hand of ours ends its job, walks to q and builds it.
float PnNextHandS(CCircuitUnit@ u, PnProj@ p, PnProj@ q, float qWork)
{
	float best = -1.f;
	const float mInc = Eco::MInc();
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ r = gPn[i];
		if ((r is p) || (r is q) || (r.t is null) || r.t.IsDead() || (r.hands.length() == 0))
			continue;
		const float bp = PnCrewBP(r, null) + PnRingBP(r);
		if (bp <= 0.f)
			continue;
		const int rd = int(r.w.def.id);
		const float left = 1.f - Requests::Progress(r.t);
		float build = Catalog::gBuildTime[rd] * left / bp;
		const float feed = (mInc > 0.1f) ? ((Catalog::gCostM[rd] * left - Eco::MCur()) / mInc) : 0.f;
		if (build < feed)
			build = feed;
		for (uint h = 0; h < r.hands.length(); ++h) {
			CCircuitUnit@ w = ai.GetTeamUnit(Id(r.hands[h]));
			if ((w is null) || (w is u) || !w.circuitDef.CanBuild(q.w.def))
				continue;
			const int wd = int(w.circuitDef.id);
			const float sp = Catalog::gSpeed[wd];
			if ((sp <= 1.f) || (Catalog::gBuildPower[wd] <= 0.f))
				continue;
			const float walk = PnAtFrame(r, w) ? 0.f : (w.GetPos(ai.frame).distance2D(r.w.pos) / sp);
			const float s = walk + build + r.w.pos.distance2D(q.w.pos) / sp + qWork / Catalog::gBuildPower[wd];
			if ((best < 0.f) || (s < best))
				best = s;
		}
	}
	return best;
}

int gPnNextHandN = 0;
float PnLeaveGain(CCircuitUnit@ u, PnProj@ p, PnProj@ q, float alt, float stay)
{
	const int ud = int(u.circuitDef.id);
	const float sp = Catalog::gSpeed[ud];
	const float myBP = Catalog::gBuildPower[ud];
	if ((sp <= 1.f) || (myBP <= 0.f))
		return alt;
	const int qd = int(q.w.def.id);
	float qLeft = 1.f;
	if ((q.t !is null) && !q.t.IsDead())
		qLeft = 1.f - Requests::Progress(q.t);
	float qBuild = Catalog::gBuildTime[qd] * qLeft / myBP;
	// the other job is delivered when its own energy lets it stand, the same as the frame it is weighed against
	if (Catalog::gCostE[qd] > 0.f) {
		const float qFed = qLeft * EnergyShareSec(qd, Catalog::gBuildTime[qd] / myBP, PnENet(), myBP, Catalog::gCostE[qd] * qLeft);
		if (qFed > qBuild) {
			alt *= ((qBuild > 1.f) ? qBuild : 1.f) / ((qFed > 1.f) ? qFed : 1.f);
			qBuild = qFed;
		}
	}
	const float tLeave = u.GetPos(ai.frame).distance2D(q.w.pos) / sp + qBuild;
	float tStay = gStayOnS + p.w.pos.distance2D(q.w.pos) / sp + qBuild;
	// WHAT WAITS FOR THIS HAND WAITS ONLY FOR THE NEXT ONE FREE: priced as waiting until the whole frame stood, a lone
	// hand left an advanced lab at 0-9% for a light tower (15 of 54 advanced labs dropped, v0.5.30 4 of 40)
	if ((tStay > tLeave) && (alt * (tStay - tLeave) / tStay > stay) && (ai.GetTunable("apex_next_hand", TUNE_NEXT_HAND) > 0.f)) {
		const float tNext = PnNextHandS(u, p, q, Catalog::gBuildTime[qd] * qLeft);
		if ((tNext >= 0.f) && (tNext < tStay)) {
			tStay = tNext;
			++gPnNextHandN;
		}
	}
	gLvTStay = tStay;
	gLvTLeave = tLeave;
	if (tStay <= tLeave)
		return 0.f;
	return alt * (tStay - tLeave) / tStay;
}

int gPnStayLogAt = 0;
void PnReleaseOne(uint i)
{
	{
		if (i >= gPn.length())
			return;
		PnProj@ p = gPn[i];
		if ((p.t is null) || p.t.IsDead() || (p.t.target is null))
			return;
		for (uint h = 0; h < p.hands.length(); ++h) {
			CCircuitUnit@ u = ai.GetTeamUnit(Id(p.hands[h]));
			if ((u is null) || !(u.task is p.t))
				continue;
			float alt = 0.f;
			bool ah = false;
			PnProj@ q = PnPick(u, alt, ah, true);
			if (q is null)
				continue;
			const float stay = PnStay(p, u, q);
			const float altFull = alt;
			gLvTStay = 0.f;
			alt = PnLeaveGain(u, p, q, alt, stay);
			// staying keeps the frame the pay this hand's lathe draws to it, as joining it would
			if ((alt <= stay) || (alt <= PnShortShare() * p.sv)) {
				if (ai.frame >= gPnStayLogAt) {
					gPnStayLogAt = ai.frame + 5 * SECOND;
					const int sd = int(p.w.def.id);
					const float hd = Catalog::gCostE[sd] * Catalog::gBuildPower[int(u.circuitDef.id)]
						/ ((Catalog::gBuildTime[sd] > 1.f) ? Catalog::gBuildTime[sd] : 1.f);
					AiLog(Factory::T() + "apex: pn-stayed t=" + ai.teamId + " p=" + p.id + " u=" + u.id + " " + p.w.def.GetName()
						+ " done=" + formatFloat(Requests::Progress(p.t), "", 0, 2) + " stay=" + formatFloat(stay, "", 0, 3)
						+ " alt=" + formatFloat(alt, "", 0, 3) + " altFull=" + formatFloat(altFull, "", 0, 3)
						+ " to=" + q.w.def.GetName() + " expOn=" + int(gStayOnS) + " expOff=" + int(gStayOffS)
						+ " tStay=" + int(gLvTStay) + " tLeave=" + int(gLvTLeave) + " short=" + formatFloat(PnShortShare(), "", 0, 2)
						+ " sv=" + formatFloat(p.sv, "", 0, 2) + " eInc=" + int(Eco::EInc()) + " eCur=" + int(Eco::ECur())
						+ " owedE=" + int(gPnOwedE) + " eNet=" + int(PnENet()) + " handDraw=" + int(hd)
						+ " smaller=" + int(SmallerStepsE(hd)));
				}
				continue;
			}
			if ((gStayRelief > 0.f) && (gLvTStay > 0.f) && (gStayOffS > gStayHandS)) {
				const float tLate = gLvTLeave + gStayRelief;
				const float altLater = (gLvTStay > tLate) ? (altFull * (gLvTStay - tLate) / gLvTStay) : 0.f;
				const float frameLoss = p.sv * (gStayOffS - gStayHandS) / gStayOffS;
				if (alt - altLater <= frameLoss) {
					++gPnHandoff;
					continue;
				}
			}
			const float off = gStayOffS, on = gStayOnS, prog = Requests::Progress(p.t);
			IUnitTask@ t = PnGive(u, q, false, alt);
			if (t is null)
				continue;
			p.leaveAt = ai.frame;
			p.leaveOffS = off;
			AiLog(Factory::T() + "apex: pn-leave t=" + ai.teamId + " p=" + p.id + " u=" + u.id + " " + p.w.def.GetName()
				+ " done=" + formatFloat(prog, "", 0, 2) + " expOff=" + int(off) + " expOn=" + int(on)
				+ " here=" + int(PnCrewBP(p, u, true)) + " all=" + int(PnCrewBP(p, u)) + " ring=" + int(PnRingBP(p))
				+ " stay=" + formatFloat(stay, "", 0, 3) + " svP=" + formatFloat(p.sv, "", 0, 3) + " etaP=" + int(p.eta) + " etaQ=" + int(q.eta) + " alt=" + formatFloat(alt, "", 0, 3)
				+ " altFull=" + formatFloat(altFull, "", 0, 3)
				+ " to=" + q.id + ":" + q.w.def.GetName());
			if (ai.frame < 6 * 60 * SECOND) {
				AiLog("apex: pn-leave-e t=" + ai.teamId + " eInc=" + formatFloat(Eco::EInc(), "", 0, 1)
					+ " ePull=" + formatFloat(Eco::EPull(), "", 0, 1) + " eCur=" + int(Eco::ECur())
					+ " owedE=" + int(gPnOwedE) + " owedM=" + int(gPnOwedM) + " idleLineE=" + formatFloat(LineDrainE(), "", 0, 1)
					+ " conv=" + formatFloat(ConvUseE(), "", 0, 1) + " inflight=" + formatFloat(EMakeInFlight(), "", 0, 1)
					+ " eAvail=" + formatFloat(EtaEnergyAvail(), "", 0, 1) + " rS=" + formatFloat(SpendRatioE(), "", 0, 2)
					+ " mInc=" + formatFloat(Eco::MInc(), "", 0, 1) + " mPull=" + formatFloat(Eco::MPull(), "", 0, 1)
					+ " mCur=" + int(Eco::MCur()) + " P=" + formatFloat(EcoPowerM(), "", 0, 1)
					+ " etaAt=" + p.etaAt + "/" + q.etaAt);
				array<PnProj@> tr = {p, q};
				for (uint ti = 0; ti < tr.length(); ++ti) {
					gLadderTrace = true;
					gLadderTraceS = "";
					if ((tr[ti].t !is null) && !tr[ti].t.IsDead())
						gEtaHeadLeft = 1.f - Requests::Progress(tr[ti].t);
					const float et = EtaOfWant(tr[ti].w, tr[ti].crewP);
					gEtaHeadLeft = 1.f;
					AiLog("apex: pn-leave-path t=" + ai.teamId + " " + tr[ti].w.def.GetName() + " etaNow=" + int(et)
						+ " |" + gLadderTraceS);
					gLadderTrace = false;
					gLadderTraceS = "";
				}
			}
			// the pricing above can let a hand go and shrink the list (Index out of bounds here, 12-19)
			const int hNow = p.hands.find(int(u.id));
			if (hNow >= 0)
				p.hands.removeAt(hNow);
			if (!(u.task is t))
				aiBuilderMgr.AssignTask(u, t);
			++gPnLeft;
			break;   // the list changed under us: one hand per project per tick
		}
	}
}

// A hand asking for work: the order the planner gave it if it still holds it, else the planner matches it now. null:
// the planner has nothing it adds more to than its hand work, and its own hand-work election follows.
// Build power of our nano turrets in reach of the project: they lathe what rises there with or without a hand sent
// (energy and nano jobs at base finished in 0.2-0.3 of the time priced on mobile hands alone; extractors in the field
// came in at 1.0).
float PnRingBP(PnProj@ p)
{
	if (p.ringAt != ai.frame) {
		p.ringAt = ai.frame;
		p.ring = RingFrameBPAt(p.framed ? p.framePos : p.w.pos);
	}
	return p.ring;
}

// A WALKER ON A PLANNER JOB IS CALLED BACK BY THE PLANNER'S OWN PULL TEST: the market's extractor hold let it go on a
// rate the planner never priced, and the planner handed the same spot to the next hand (241 call-backs in one 4v4, one
// spot started 8 times). -1 when the task is not the planner's.
int PnTaskPulled(CCircuitUnit@ unit, IUnitTask@ t)
{
	if ((t is null) || !PlannerOn())
		return -1;
	for (uint i = 0; i < gPn.length(); ++i) {
		// A CLAIM THE PLANNER GAVE IS THE PLANNER'S TO TAKE BACK: its leave test reprices the hand's project against
		// the others every round. Left to the walker's hold as well, which drops a claim the moment its rate reads
		// under the rate it was given at, 751 claims were dropped in four games, 460 of them on spots no enemy could
		// reach, and a dropped claim ends its project failed: 50 done to 360 failed after minute 12 (12-28)
		if (gPn[i].t is t)
			return PnSitePulled(unit, gPn[i]) ? 1 : 0;
	}
	return -1;
}

// A build the planner runs: its crew is the planner's to size and release (PnScore, PnRelease), not the old peel's.
bool PnOwnsTask(IUnitTask@ t)
{
	if ((t is null) || !PlannerOn())
		return false;
	for (uint i = 0; i < gPn.length(); ++i) {
		if (gPn[i].t is t)
			return true;
	}
	return false;
}

// instrument: what a constructor of ours was doing when it died (its task, the last planner job it was sent on)
array<int> gPnHU, gPnHK, gPnHF, gPnHD;
array<float> gPnHE;
array<AIFloat3> gPnHP;
void PnNoteHand(CCircuitUnit@ unit, PnProj@ p)
{
	int k = gPnHU.find(int(unit.id));
	if (k < 0) {
		gPnHU.insertLast(int(unit.id));
		gPnHK.insertLast(0);
		gPnHF.insertLast(0);
		gPnHD.insertLast(int(unit.circuitDef.id));
		gPnHE.insertLast(0.f);
		gPnHP.insertLast(p.w.pos);
		k = int(gPnHU.length()) - 1;
	}
	gPnHK[k] = p.w.kind;
	gPnHD[k] = int(unit.circuitDef.id);
	gPnHF[k] = ai.frame;
	gPnHE[k] = (p.expDoneS > 0.f) ? p.expDoneS : 0.f;
	gPnHP[k] = p.w.pos;
}

void PnDropHand(int k)
{
	gPnHU.removeAt(k);
	gPnHK.removeAt(k);
	gPnHF.removeAt(k);
	gPnHD.removeAt(k);
	gPnHE.removeAt(k);
	gPnHP.removeAt(k);
}

void PnNoteHandDead(CCircuitUnit@ unit)
{
	if (unit is null)
		return;
	const int k = gPnHU.find(int(unit.id));
	if ((unit.circuitDef is null) || !unit.circuitDef.IsBuilder() || !unit.circuitDef.IsMobile()
			|| unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask) || unit.circuitDef.IsAbleToFly() || (Catalog::gSpeed[int(unit.circuitDef.id)] <= 0.f)) {
		if (k >= 0)
			PnDropHand(k);
		return;
	}
	IUnitTask@ t = unit.task;
	const AIFloat3 at = unit.GetPos(ai.frame);
	string task = (t is null) ? "none" : ("" + int(t.GetType()));
	if ((t !is null) && (t.GetType() == Task::Type::BUILDER))
		task += "/" + int(t.GetBuildType());
	AiLog(Factory::T() + "apex: con-dead t=" + ai.teamId + " " + unit.circuitDef.GetName() + " u=" + unit.id
		+ " task=" + task + " hand=" + PnHandOf(int(unit.id))
		+ " last=" + ((k >= 0) ? KindName(gPnHK[k]) : "-") + " ago=" + ((k >= 0) ? int((ai.frame - gPnHF[k]) / SECOND) : -1)
		+ " site=" + ((k >= 0) ? int(gPnHP[k].distance2D(at)) : -1)
		+ " fwd=" + formatFloat(Military::ForwardFraction(at), "", 0, 2) + " at=" + int(at.x) + "," + int(at.z));
	if ((k >= 0) && ((gPnHK[k] == WK_MEX) || (gPnHK[k] == WK_MEXUP)))
		gPnMexHandLostM += Catalog::gCostM[int(unit.circuitDef.id)];
	if (k >= 0)
		PnDropHand(k);
}

// The project this hand was sent to, or -1 (instrument: a planner hand reaching another path of the election).
int PnHandOf(int uid)
{
	for (uint i = 0; i < gPn.length(); ++i) {
		if (gPn[i].hands.find(uid) >= 0)
			return gPn[i].id;
	}
	return -1;
}

int gPnAdvNoneAt = 0;
int gPnHandMiss = 0, gPnHandMissAt = 0;
// A hand taken off the project it stopped on and given its next best; the project keeps its other hands.
IUnitTask@ PnRehand(CCircuitUnit@ unit, IUnitTask@ t)
{
	if ((unit is null) || (t is null))
		return null;
	const int uid = int(unit.id);
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ p = gPn[i];
		if (!(p.t is t))
			continue;
		const int h = p.hands.find(uid);
		if (h >= 0)
			p.hands.removeAt(h);
		PnExclude(p, uid);
	}
	return PlannerAssign(unit);
}
// A ROW THE ROUND HAS LISTED AND NOT YET PRICED IS NOT A ROW TO WALK PAST: until the round's pricing ends a new row
// scores nothing, so a hand asking mid-round chose among the rows left from the round before. The commander, his
// first solar done at second 11, took an extractor 2,000-2,900 away at 0.15-0.35 with the extractors beside him listed
// that round and unpriced, and walked back for the lab (two to three seats of four, Comet 4v4 12-28). The wait is the
// rest of the round.
int gPnWaitPrice = 0, gPnWaitPriceLogAt = 0;
// the hand that waits is held, not handed to the market's election: unheld, each wait ran a whole election (builder
// elections 17,039 -> 28,632 and 8.3 -> 14.9 s in a 20-minute 4v4)
int gPnHoldUid = -1, gPnHoldAt = -1;
bool PnHeld(CCircuitUnit@ unit)
{
	return (gPnHoldAt == ai.frame) && (gPnHoldUid == int(unit.id));
}
// A PLAN PRICED ON AN ECONOMY THAT HAS SINCE CHANGED IS WRONG BY ABOUT THAT CHANGE, and a start made on it costs its
// walk of that error; waiting for the next plan costs the time to it. The commander, his
// first extractor done 9 s before, chose an extractor 1,765 away on a plan priced before it paid (the lab read 1,098 s
// to the extractors' 398; one round later 770 to 1,107) and placed his lab at minute 1.4-1.5 (7 of 12 seats)
float gPnPubP = 0.f, gPnPubLenS = 0.f;
int gPnPubAt = -1;
int gPnWaitStale = 0, gPnWaitStaleLogAt = 0;
int gPnAssistArmyN = 0;
bool PnPlanStale(CCircuitUnit@ unit, PnProj@ pick)
{
	if ((gPnPubLenS <= 0.f) || (gSnAt < 0) || (ai.GetTunable("apex_pick_priced", 1.f) <= 0.f))
		return false;
	// what the next round's reading would be: the same smoothing the plan's own reading takes (EtaSnapTake)
	const float lk = ai.GetTunable("apex_e_lookahead", TUNE_E_LOOKAHEAD);
	const float look = (lk > 1.f) ? lk : 30.f;
	const float ran = float(ai.frame) / float(SECOND);
	float w = float(ai.frame - gSnAt) / float(SECOND) / (((ran > 1.f) && (ran < look)) ? ran : look);
	if (w > 1.f)
		w = 1.f;
	const float now = gSnP + (EcoPowerM() - gSnP) * w;
	if (now <= 0.f)
		return false;
	float off = (now - gPnPubP) / ((now > gPnPubP) ? now : gPnPubP);
	if (off < 0.f)
		off = -off;
	const int ud = int(unit.circuitDef.id);
	const float sp = Catalog::gSpeed[ud];
	// the walk is what a wrong start loses: the lathe it then spends still builds something the plan listed
	const float tripS = (sp > 1.f) ? (unit.GetPos(ai.frame).distance2D(pick.w.pos) / sp) : 0.f;
	// the wait is to the next plan, never less than the hand's own next ask
	float restS = gPnPubLenS - float(ai.frame - gPnPubAt) / float(SECOND);
	if (restS < 2.f)
		restS = 2.f;
	if (PnHurryOn())
		restS = PnRoundRestS();
	if (off * tripS <= restS)
		return false;
	++gPnWaitStale;
	if (ai.frame >= gPnWaitStaleLogAt) {
		gPnWaitStaleLogAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: pn-waitstale t=" + ai.teamId + " n=" + gPnWaitStale + " by=" + unit.circuitDef.GetName()
			+ " pick=" + pick.w.def.GetName() + " off=" + formatFloat(off, "", 0, 2) + " trip=" + int(tripS) + " rest=" + int(restS)
			+ " P=" + formatFloat(now, "", 0, 1) + " pubP=" + formatFloat(gPnPubP, "", 0, 1));
	}
	return true;
}
bool PnUnpricedNearer(CCircuitUnit@ unit, PnProj@ pick)
{
	if (((gPnPhase == 0) && (gPnSub == 0)) || (ai.GetTunable("apex_pick_priced", 1.f) <= 0.f))
		return false;
	const AIFloat3 at = unit.GetPos(ai.frame);
	const float d = at.distance2D(pick.w.pos);
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ q = gPn[i];
		if ((q.born == gPnRound) && (q.t is null) && !q.gone && unit.circuitDef.CanBuild(q.w.def) && OnMap(q.w.pos)
				&& (at.distance2D(q.w.pos) < d)) {
			if (!PnHurryOn())
				return true;
			const float sp = Catalog::gSpeed[int(unit.circuitDef.id)];
			if ((sp > 1.f) && ((d - at.distance2D(q.w.pos)) / sp > PnRoundRestS()))
				return true;
		}
	}
	return false;
}

IUnitTask@ PlannerAssign(CCircuitUnit@ unit)
{
	if (gPnRound == 0)
		PlannerWork();
	const int uid = int(unit.id);
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ p = gPn[i];
		const int h = p.hands.find(uid);
		if (h < 0)
			continue;
		if ((p.t !is null) && !p.t.IsDead() && (unit.task is p.t))
			return p.t;
		// let go of it (a hot site, a failed build): not handed straight back this frame
		IUnitTask@ ct = unit.task;
		const AIFloat3 upos = unit.GetPos(ai.frame);
		AiLog("apex: pn-letgo-foe t=" + ai.teamId + " p=" + p.id + " u=" + uid + " " + p.w.def.GetName()
			+ " foeM300=" + int(ai.GetEnemyCostAt(upos, 300.f)) + " foeM600=" + int(ai.GetEnemyCostAt(upos, 600.f))
			+ " slack=" + int(Builder::ReachSlack(upos)) + " home=" + int(upos.distance2D(aiSetupMgr.GetBasePos()))
			+ " site=" + int(upos.distance2D(p.w.pos)) + " inflE=" + formatFloat(ai.GetEnemyInflAt(upos), "", 0, 1)
			+ " inflA=" + formatFloat(ai.GetAllyInflAt(upos), "", 0, 1) + " hot=" + p.hot + "/" + ((p.hotAt == ai.frame) ? 1 : 0) + " xf=" + (ExpandFarOn() ? 1 : 0) + " same=" + (((p.t !is null) && (ct is p.t)) ? 1 : 0));
		AiLog(Factory::T() + "apex: pn-letgo t=" + ai.teamId + " p=" + p.id + " u=" + uid
			+ " pt=" + ((p.t is null) ? "null" : (p.t.IsDead() ? "dead" : "live"))
			+ " task=" + ((ct is null) ? "none" : (int(ct.GetType()) + "/" + ((ct.GetType() == Task::Type::BUILDER) ? int(ct.GetBuildType()) : -1))));
		p.hands.removeAt(h);
		PnExclude(p, uid);
		if ((p.w.kind == WK_MEX) && (p.hands.length() == 0))
			SpotClaimClear(p.w.spotId);
	}
	// A HAND THE ENEMY CAN REACH IS WALKING OUT, NOT WORKING: the DLL's builder guard drops its job and walks it out of
	// the reach envelope, so a job handed now is gone within frames. One scout in the base cycled a constructor through
	// four jobs a second for a minute and left a solar 79% built (Red Comet 12-16). The market's election, which reads
	// the envelope, has it until it is out.
	if (!unit.IsAttrAny(Unit::Attr::RET_FIGHT.mask) && (Builder::ReachSlack(unit.GetPos(ai.frame)) < 0.f)) {
		++gPnEvade;
		return null;
	}
	for (int tries = 0; tries < 3; ++tries) {
		float s = 0.f;
		bool help = false;
		const double _tPk = Perf::T0();
		PnProj@ p = PnPick(unit, s, help);
		Perf::Add("dp.pick", _tPk);
		float hv = -1.f;   // the hand's own work, read once a try
		if ((tries == 0) && (p !is null) && !help && PnPlanStale(unit, p)) {
			gPnHoldUid = int(unit.id);
			gPnHoldAt = ai.frame;
			PnHoldNote(unit);
			return null;
		}
		if ((tries == 0) && (p !is null) && !help && PnUnpricedNearer(unit, p)) {
			++gPnWaitPrice;
			gPnHoldUid = int(unit.id);
			gPnHoldAt = ai.frame;
			PnHoldNote(unit);
			if (ai.frame >= gPnWaitPriceLogAt) {
				gPnWaitPriceLogAt = ai.frame + 30 * SECOND;
				AiLog("apex: pn-waitprice t=" + ai.teamId + " n=" + gPnWaitPrice + " by=" + unit.circuitDef.GetName()
					+ " pick=" + p.w.def.GetName() + " s=" + formatFloat(s, "", 0, 3) + " d=" + int(unit.GetPos(ai.frame).distance2D(p.w.pos)));
			}
			return null;
		}
		if (tries == 0) {
			float aR = 0.f, aD = 0.f;
			CCircuitUnit@ lab = PnAssistLab(unit, aR, aD);
			const float aW = aR * PnBuildShare() * gPnRunSv;
			if ((lab !is null) && ((p is null) || (aW > s))) {
				gPnAssistW = aW;
				gPnAssistS = (p is null) ? -1.f : s;
				IUnitTask@ at = PnGiveAssist(unit, lab, aR, aD);
				if (at !is null)
					return at;
			}
			float mW = 0.f, mD = 0.f;
			CCircuitUnit@ mLab = PnAssistArmy(unit, mW, mD);
			if ((mLab !is null) && ((p is null) || (mW > s))) {
				gPnAssistW = mW;
				gPnAssistS = (p is null) ? -1.f : s;
				++gPnAssistArmyN;
				IUnitTask@ at = PnGiveAssist(unit, mLab, mW, mD);
				if (at !is null)
					return at;
			}
		}
		if (tries == 0)
			PnAskNote(int(unit.circuitDef.id), false);
		if (p is null) {
			++gPnNone;
			gPnUsed = true;
			PnAskNote(int(unit.circuitDef.id), true);
			if ((Catalog::gBuildPower[int(unit.circuitDef.id)] >= 150.f) && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)
				&& (ai.frame >= gPnAdvNoneAt)) {
				gPnAdvNoneAt = ai.frame + 10 * SECOND;
				int nCan = 0, nGone = 0, nExcl = 0, nRef = 0, nFail = 0, nZero = 0, nPos = 0, nUp = 0;
				string upWhy = "";
				const AIFloat3 at = unit.GetPos(ai.frame);
				const int ud = int(unit.circuitDef.id);
				for (uint i = 0; i < gPnOrd.length(); ++i) {
					PnProj@ q = gPnOrd[i];
					if (!unit.circuitDef.CanBuild(q.w.def) && (q.t is null))
						continue;
					++nCan;
					const bool up = (q.w.kind == WK_MEXUP);
					if (up)
						++nUp;
					string why = "";
					if (q.gone) { ++nGone; why = "gone"; }
					else if (PnExcluded(q, uid)) { ++nExcl; why = "excl"; }
					else if ((q.t is null) && RecentlyRefused(unit, q.w)) { ++nRef; why = "refused"; }
					else if ((q.t is null) && PlFailed(q.w)) { ++nFail; why = "failed"; }
					else {
						bool hh = false;
						const float sc = PnScore(q, unit, at, Catalog::gSpeed[ud], Catalog::gBuildPower[ud], hh);
						if (sc > 0.f) { ++nPos; why = "s=" + formatFloat(sc, "", 0, 3); }
						else { ++nZero; why = "zero"; }
					}
					if (up && (upWhy.length() < 160))
						upWhy += " " + why + "/sv" + formatFloat(q.sv, "", 0, 2) + "/d" + int(at.distance2D(q.w.pos));
				}
				AiLog(Factory::T() + "apex: pn-advnone t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + uid
					+ " can=" + nCan + " gone=" + nGone + " excl=" + nExcl + " refused=" + nRef + " failed=" + nFail
					+ " zero=" + nZero + " pos=" + nPos + " ups=" + nUp + " runSv=" + formatFloat(gPnRunSv, "", 0, 2) + " |" + upWhy);
			}
			return null;
		}
		// RETIRING AN OLD BUILDING IS A JOB THE PLAN'S HANDS WEIGH TOO: it reached a hand only when the plan had nothing
		// for it, so with every hand on a project the old generators stood (first reclaim at minute 15)
		{
			Want@ rw;
			const double _tRv = Perf::T0();
			const float rv = PnReclaimV(unit, rw);
			Perf::Add("dp.reclaim", _tRv);
			if (rv > s)
				hv = PnHandV(unit);
			if ((rv > s) && (rv >= hv)) {
				IUnitTask@ rt = ExecuteWant(unit, rw);
				if (rt !is null) {
					if (rv > 0.f)
						RqForm(unit, rw, ((s > hv) ? s : hv) / rv);
					if (DecideLogOn())
						AiLog("apex: exec t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
							+ " reclaim:" + rw.def.GetName() + " pick=0 at=" + int(rw.pos.x) + "," + int(rw.pos.z) + " pn=1");
					++gPnReclaimN;
					if (ai.frame >= gPnReclaimLogAt) {
						gPnReclaimLogAt = ai.frame + 10 * SECOND;
						AiLog(Factory::T() + "apex: pn-reclaim t=" + ai.teamId + " " + unit.circuitDef.GetName() + " -> "
							+ rw.def.GetName() + " rv=" + formatFloat(rv, "", 0, 3) + " s=" + formatFloat(s, "", 0, 3)
							+ " over=" + p.w.def.GetName() + " n=" + gPnReclaimN);
					}
					return rt;
				}
			}
		}
		const double _tHv = Perf::T0();
		if (hv < 0.f)
			hv = PnHandV(unit);
		Perf::Add("dp.hand", _tHv);
		if (s <= hv) {
			// HAND WORK WINS ONLY WHEN IT IS GIVEN: sent away with nothing, the hand got neither the lab it was priced
			// against nor the project, and stood by or patrolled. 13-22 of 18-26 advanced constructors guarded or
			// patrolled for three minutes beside 62 open extractor upgrades and 7 fusions at 0.9-1.0 with both banks
			// over 90%, 85-93 such refusals a half minute (plansync23 s3: 312 metal/s at minute 20, the batch's others
			// 579-802; plansync19 s5 the same)
			Want@ hw = ProposeStep(13, unit);
			IUnitTask@ ht = ((hw !is null) && !IsAssistEco(hw) && (hw.value > 0.f)) ? ExecuteWant(unit, hw) : null;
			if (ht !is null) {
				++gPnHand;
				return ht;
			}
			++gPnHandMiss;
			if (ai.frame >= gPnHandMissAt) {
				gPnHandMissAt = ai.frame + 10 * SECOND;
				AiLog(Factory::T() + "apex: pn-handmiss t=" + ai.teamId + " " + unit.circuitDef.GetName() + " s=" + formatFloat(s, "", 0, 3)
					+ " handV=" + formatFloat(hv, "", 0, 3) + " to=" + p.w.def.GetName() + " n=" + gPnHandMiss);
			}
		}
		const double _tGv = Perf::T0();
		IUnitTask@ t = PnGive(unit, p, help, s);
		Perf::Add("dp.give", _tGv);
		if (t !is null)
			return t;
	}
	return null;
}

int gPnNoteAt = 0;
void PnNote(CCircuitUnit@ unit, PnProj@ p, float s, bool help)
{
	if (!help && (p.w.def !is null))
		PnStarted(int(p.w.def.id));
	PnNoteHand(unit, p);
	if (unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)) {
		Military::gComJobPos = p.w.pos;
		Military::gComJobAt = ai.frame;
		const AIFloat3 cp = unit.GetPos(ai.frame);
		AiLog(Factory::T() + "apex: com-job t=" + ai.teamId + " " + (help ? "helps " : "starts ") + KindName(p.w.kind) + ":"
			+ p.w.def.GetName() + " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z) + " from=" + int(cp.x) + "," + int(cp.z)
			+ " d=" + int(cp.distance2D(p.w.pos)) + " s=" + formatFloat(s, "", 0, 3) + " step=" + p.askStep + " src=" + p.src
			+ " riskPs=" + formatFloat(p.handPs * 1000.f, "", 0, 2) + " sdps=" + int(p.siteDps));
	}
	// every gun started, with the purpose its site was priced for (his 12-12: guns by a lone extractor, none by an
	// extractor with two solars)
	if (!help && (p.w.kind == WK_PROTECT))
		AiLog(Factory::T() + "apex: pn-def t=" + ai.teamId + " " + p.w.def.GetName()
			+ " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z) + " fam=" + DefFamAt(p.w.pos)
			+ " sv=" + formatFloat(p.sv, "", 0, 2) + " gain=" + formatFloat(p.w.gain, "", 0, 2));
	if (!help && ((p.w.kind == WK_TECH) || ((p.w.kind == WK_PLANT) && (ai.frame > 8 * 60 * SECOND)) || (p.w.kind == WK_MEXUP)
			|| (Factory::gFacUnits.length() == 0))) {
		const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
		const float myBP = Catalog::gBuildPower[int(unit.circuitDef.id)];
		const AIFloat3 at = unit.GetPos(ai.frame);
		string alt = "";
		int n = 0, nMex = 0;
		for (uint i = 0; (i < gPnOrd.length()) && (n < 10); ++i) {
			PnProj@ q = gPnOrd[i];
			if (q.gone || (q is p) || ((q.t is null) && !unit.circuitDef.CanBuild(q.w.def)))
				continue;
			bool hq = false;
			const float sq = PnScore(q, unit, at, speed, myBP, hq);
			if ((sq <= 0.f) && (q.w.kind != WK_PLANT))
				continue;
			if ((q.w.kind == WK_MEX) && (++nMex > 3))
				continue;
			++n;
			alt += " " + KindName(q.w.kind) + ":" + q.w.def.GetName() + (hq ? "+" : "") + "=" + formatFloat(sq, "", 0, 3)
				+ "@" + int(q.w.pos.x) + "," + int(q.w.pos.z) + (PnExcluded(q, int(unit.id)) ? "X" : "")
				+ (((q.t is null) && (RecentlyRefused(unit, q.w) || PlFailed(q.w))) ? "R" : "")
				+ (FloorCanReach(unit, q.w.pos) ? "" : "U") + ((OnMap(q.w.pos) && !ai.BuildSiteSafe(unit, q.w.pos)) ? "S" : "")
				+ "(eta" + int(q.eta) + ",rowM" + formatFloat(q.rowM, "", 0, 2) + ",svA" + formatFloat(q.svA, "", 0, 2) + ")";
		}
		AiLog(Factory::T() + "apex: pn-plantwhy t=" + ai.teamId + " " + unit.circuitDef.GetName() + " starts " + p.w.def.GetName()
			+ " s=" + formatFloat(s, "", 0, 3) + " eta=" + int(p.eta) + " etaMin=" + int(gPnEtaMin) + " base=" + int(EtaBaseThisFrame()) + " pBase=" + int(gPnEtaBase) + " ref=" + int(PnEtaRef(0.f))
			+ " rowM=" + formatFloat(p.rowM, "", 0, 2) + " sv=" + formatFloat(p.sv, "", 0, 2) + " svA=" + formatFloat(p.svA, "", 0, 3)
			+ " armyNeed=" + formatFloat(gPnArmyNeed, "", 0, 1) + " armyCap=" + formatFloat(gPnArmyCap, "", 0, 1)
			+ " spare=" + formatFloat(gPnArmySpare, "", 0, 1) + " mInc=" + formatFloat(Eco::MInc(), "", 0, 1)
			+ " mCur=" + int(Eco::MCur()) + " | alt" + alt);
		if (p.w.kind == WK_TECH) {
			gEtaSnapOn = true;
			gLadderTrace = true;
			gLadderTraceS = "";
			const float et = PnEta(p);
			AiLog("apex: pn-techpath t=" + ai.teamId + " " + p.w.def.GetName() + " eta=" + int(et) + " allyUp=" + gEtaAllyUp + " |" + gLadderTraceS);
			gLadderTraceS = "";
			const float eb = EtaWith(0, 0.f, 0.f, false);
			AiLog("apex: pn-techpath t=" + ai.teamId + " base eta=" + int(eb) + " |" + gLadderTraceS);
			gLadderTraceS = "";
			gLadderTrace = false;
			gEtaSnapOn = false;
		}
	}
	if ((ai.frame < 6 * 60 * SECOND) && !help && (p.w.kind != WK_MEX) && !unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask)) {
		const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
		const float myBP = Catalog::gBuildPower[int(unit.circuitDef.id)];
		const AIFloat3 at = unit.GetPos(ai.frame);
		string mx = "";
		int nAll = 0;
		array<int> near(3, -1);
		for (uint i = 0; i < gPn.length(); ++i) {
			PnProj@ q = gPn[i];
			if (q.gone || (q.w.kind != WK_MEX) || (q.t !is null))
				continue;
			++nAll;
			int c = int(i);
			for (uint k = 0; k < 3; ++k) {
				if ((near[k] < 0) || (gPn[c].w.pos.distance2D(at) < gPn[near[k]].w.pos.distance2D(at))) {
					const int tmp = near[k];
					near[k] = c;
					c = tmp;
					if (c < 0)
						break;
				}
			}
		}
		for (uint k = 0; k < 3; ++k) {
			if (near[k] < 0)
				continue;
			PnProj@ q = gPn[near[k]];
			bool hq = false;
			const float sq = PnScore(q, unit, at, speed, myBP, hq);
			const float wq = ((speed > 1.f) ? (at.distance2D(q.w.pos) / speed) : 60.f) + gPnQueueS;
			const float s0q = PnRowTime(q.rowM, PnEtaRef(wq), gPnEtaBase + wq, q.eta + wq);
			mx += " [" + int(q.w.pos.x) + "," + int(q.w.pos.z) + " s=" + formatFloat(sq, "", 0, 3) + " s0=" + formatFloat(s0q, "", 0, 3)
				+ " wait=" + int(wq) + " q=" + int(gPnQueueS) + " d=" + int(at.distance2D(q.w.pos))
				+ " eta=" + int(q.eta) + " rowM=" + formatFloat(q.rowM, "", 0, 2) + " sv=" + formatFloat(q.sv, "", 0, 2)
				+ " road=" + formatFloat(PnRoad(unit, q), "", 0, 2) + " pull=" + (PnSitePulled(unit, q) ? 1 : 0)
				+ " gain=" + formatFloat(q.w.gain, "", 0, 2) + "]";
		}
		AiLog(Factory::T() + "apex: pn-mexwhy t=" + ai.teamId + " " + unit.circuitDef.GetName() + " starts " + KindName(p.w.kind) + ":"
			+ p.w.def.GetName() + " s=" + formatFloat(s, "", 0, 3) + " eta=" + int(p.eta) + " etaMin=" + int(gPnEtaMin)
			+ " sv=" + formatFloat(p.sv, "", 0, 2) + " rowM=" + formatFloat(p.rowM, "", 0, 2) + " val=" + formatFloat(p.w.value * 1000.f, "", 0, 2)
			+ " svA=" + formatFloat(p.svA, "", 0, 2) + " bkK=" + formatFloat(((PnCat(p.w) >= 0) ? gPnBestK[PnCat(p.w)] : -1.f) * 1000.f, "", 0, 2)
			+ " bkE=" + formatFloat(gPnBest[int(Brain::ECONOMY)] * 1000.f, "", 0, 2) + " grp=" + PnGroup(p.w.kind, p.w.spotId)
			+ " mexOpen=" + nAll + " |" + mx);
	}
	if (ai.frame < gPnNoteAt)
		return;
	gPnNoteAt = ai.frame + 5 * SECOND;
	AiLog(Factory::T() + "apex: pn-assign t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
		+ (help ? " helps " : " starts ") + KindName(p.w.kind) + ":" + p.w.def.GetName()
		+ " at=" + int(p.w.pos.x) + "," + int(p.w.pos.z) + " s=" + formatFloat(s, "", 0, 3)
		+ " sv=" + formatFloat(p.sv, "", 0, 2) + " v=" + formatFloat(p.w.value * 1000.f, "", 0, 2)
		+ (help ? (" done=" + formatFloat(Requests::Progress(p.t), "", 0, 2) + " crew=" + Requests::Workers(p.t)) : ""));
}

void PnLog()
{
	if (ai.frame < gPnLogAt)
		return;
	gPnLogAt = ai.frame + 30 * SECOND;
	int nMex = 0, nUp = 0, nAsk = 0, nRun = 0, nBare = 0, nIdle = 0;
	string tech = "-";
	float techSv = -1.f;
	int techD = 0;
	array<int> order;
	for (uint i = 0; i < gPn.length(); ++i) {
		PnProj@ p = gPn[i];
		if ((p.w.kind == WK_TECH) && (p.sv > techSv)) {
			techSv = p.sv;
			techD = int(p.w.def.id);
			tech = p.w.def.GetName() + ((p.t !is null) ? "*" : "") + " eta=" + int(p.eta) + " v=" + formatFloat(p.w.value, "", 0, 2)
				+ " sv=" + formatFloat(p.sv, "", 0, 2) + " crew=" + int((p.t !is null) ? PnCrewBP(p, null) : 0.f) + "/" + int(p.crew);
		}
		if (p.t !is null) {
			++nRun;
			if (p.t.target is null)
				++nBare;
			if (PnCrewBP(p, null) <= 0.f)
				++nIdle;
		} else if (p.src == PN_MEX)
			++nMex;
		else if (p.src == PN_UP)
			++nUp;
		else
			++nAsk;
		uint k = 0;
		while ((k < order.length()) && (gPn[order[k]].sv >= p.sv))
			++k;
		order.insertAt(k, int(i));
	}
	string top = "";
	for (uint k = 0; (k < order.length()) && (k < 10); ++k) {
		PnProj@ p = gPn[order[k]];
		top += " " + KindName(p.w.kind) + ":" + p.w.def.GetName() + ((p.t !is null) ? "*" : "") + "="
			+ formatFloat(p.sv, "", 0, 2);
	}
	for (uint k = 0; k < order.length(); ++k) {
		PnProj@ p = gPn[order[k]];
		if ((p.t !is null) || (p.src == PN_MEX) || (p.src == PN_UP))
			continue;
		top += " ~" + KindName(p.w.kind) + ":" + p.w.def.GetName() + "=" + formatFloat(p.sv, "", 0, 2)
			+ ((p.svA > 0.f) ? ("[a" + formatFloat(p.svA, "", 0, 2) + "]") : "")
			+ "(v" + formatFloat(p.w.value * 1000.f, "", 0, 1) + "/b" + formatFloat(gPnBest[PnGroup(p.w.kind, p.w.spotId)] * 1000.f, "", 0, 1) + ")";
	}
	string prot = "";
	for (uint k = 0; k < order.length(); ++k) {
		PnProj@ p = gPn[order[k]];
		if (p.w.kind != WK_PROTECT)
			continue;
		prot += " " + p.w.def.GetName() + ((p.t !is null) ? "*" : "") + "@" + DefFamAt(p.w.pos) + ":d"
			+ int(Builder::gHomeSet ? p.w.pos.distance2D(Builder::gHomePos) : -1.f) + "=sv" + formatFloat(p.sv, "", 0, 2)
			+ "/v" + formatFloat(p.w.value * 1000.f, "", 0, 1) + "/r" + formatFloat(p.rowM, "", 0, 2) + "/e" + int(p.eta) + "/k" + formatFloat(p.w.keptM, "", 0, 2) + "/g" + formatFloat(p.w.gain, "", 0, 2);
	}
	if (prot.length() > 0) {
		int bqI = -1;
		for (uint k = 0; k < gPn.length(); ++k) {
			if ((PnCat(gPn[k].w) == CAT_DEFENCE) && ((bqI < 0) || (gPn[k].w.value > gPn[bqI].w.value)))
				bqI = int(k);
		}
		AiLog(Factory::T() + "apex: pn-prot t=" + ai.teamId + " dk=" + formatFloat(gPnDefK, "", 0, 2) + " bq=" + formatFloat(gPnBestK[CAT_DEFENCE] * 1000.f, "", 0, 2)
			+ " ref=" + int(PnEtaRef(0.f)) + " base=" + int(gPnEtaBase) + " rowB=" + formatFloat(gPnBest[int(Brain::DEFENCE)] * 1000.f, "", 0, 1)
			+ " top=" + ((bqI < 0) ? "-" : (KindName(gPn[bqI].w.kind) + ":" + gPn[bqI].w.def.GetName() + ((gPn[bqI].t !is null) ? "*" : "")
				+ "/v" + formatFloat(gPn[bqI].w.value * 1000.f, "", 0, 2) + "/d" + int(Builder::gHomeSet ? gPn[bqI].w.pos.distance2D(Builder::gHomePos) : -1.f)))
			+ prot);
	}
	string types = "";
	for (uint i = 0; i < gPnUd.length(); ++i)
		types += " " + Catalog::Def(gPnUd[i]).GetName() + "x" + gOwnCount[gPnUd[i]];
	AiLog(Factory::T() + "apex: planner t=" + ai.teamId + " open mex=" + nMex + " up=" + nUp + " other=" + nAsk
		+ " running=" + nRun + " unframed=" + nBare + " crewless=" + nIdle + " etaMin=" + int(gPnEtaMin) + " tech=" + tech + " | starts=" + gPnStart + " helps=" + gPnHelp + " hand=" + gPnHand + " short=" + formatFloat(PnShortShare(), "", 0, 2) + " lean=" + gPnLeanFlip + "/" + gPnLeanPick + " none=" + gPnNone
		+ " refused=" + gPnRefused + " nextHand=" + gPnNextHandN + " allyGone=" + gPnAllyGone + " teamShared=" + gScShared + " road=" + gPnRoad + " use=" + formatFloat(gPnArmyUse, "", 0, 2) + " unreach=" + gPnUnreachN + " unsafe=" + gPnUnsafeN + " evade=" + gPnEvade + " done=" + gPnDone + " orphan=" + gPnOrphan + " failed=" + gPnFailed + " pushed=" + gPnPushN + " left=" + gPnLeft + " handoff=" + gPnHandoff + " fallDrop=" + gPnFallDropN + " released=" + gPnBare + " owed=" + int(gPnOwedM) + "m/" + int(gPnQueueS) + "s buildM=" + formatFloat(gPnBuildM, "", 0, 1) + " cons=" + formatFloat(gPnConHaveH, "", 0, 1) + "/" + formatFloat(gPnConNeedH, "", 0, 1) + " | share eco=" + formatFloat(gPnMult[int(Brain::ECONOMY)], "", 0, 2) + " bp=" + formatFloat(gPnMult[int(Brain::BUILDPOWER)], "", 0, 2) + " def=" + formatFloat(gPnMult[int(Brain::DEFENCE)], "", 0, 2) + " aa=" + formatFloat(gPnMult[int(Brain::AIRDEF)], "", 0, 2) + " army=" + formatFloat(gPnMult[int(Brain::ARMY)], "", 0, 2) + "(cap " + formatFloat(gPnArmyCap, "", 0, 1) + "/" + formatFloat(gPnArmyNeed, "", 0, 1) + " spare " + formatFloat(gPnArmySpare, "", 0, 1) + " con " + formatFloat(gPnArmyConShare, "", 0, 2) + ")" + " | income=" + formatFloat(Eco::MInc(), "", 0, 1)
		+ " spendE=" + formatFloat(SpendRatioE(), "", 0, 1) + " locked=" + formatFloat(LockedM(Eco::MInc(), Eco::EInc() - ConvUseE() - UpkeepDrainE(), SpendRatioE()), "", 0, 1)
		+ " |hands" + types + " |top" + top);
	{
		array<string> hk;
		array<int> hn;
		int adv = 0;
		for (uint i = 0; i < gWorkers.length(); ++i) {
			CCircuitUnit@ u = gWorkers[i];
			if ((u is null) || (u.circuitDef is null))
				continue;
			const int ud = int(u.circuitDef.id);
			if (!Catalog::gMobile[ud] || !Catalog::gAdvHand[ud])
				continue;
			++adv;
			IUnitTask@ t = u.task;
			string k;
			if ((t is null) || (t.GetType() == Task::Type::IDLE))
				k = "idle";
			else if (t.GetType() != Task::Type::BUILDER)
				k = "type" + int(t.GetType());
			else if (t.buildDef !is null)
				k = t.buildDef.GetName() + ((t.target is null) ? "(noframe)" : "");
			else
				k = "job" + int(t.GetBuildType());
			int at = -1;
			for (uint j = 0; (j < hk.length()) && (at < 0); ++j) {
				if (hk[j] == k)
					at = int(j);
			}
			if (at < 0) {
				hk.insertLast(k);
				hn.insertLast(1);
			} else
				++hn[at];
		}
		if (adv > 0) {
			string s = "";
			for (uint j = 0; j < hk.length(); ++j)
				s += " " + hk[j] + "=" + hn[j];
			AiLog(Factory::T() + "apex: pn-advhands t=" + ai.teamId + " n=" + adv + s);
		}
	}
	if ((techD > 0) && (ai.frame >= gPnTraceAt)) {
		gPnTraceAt = ai.frame + 60 * SECOND;
		gLadderTrace = true;
		gLadderTraceS = "";
		const float et = EtaWith(techD, 0.f, 0.f, true);
		AiLog("apex: pn-tech-trace t=" + ai.teamId + " " + Catalog::Def(techD).GetName() + " eta=" + int(et)
			+ " head=" + int(gEtaHeadS) + " P=" + formatFloat(EcoPowerM(), "", 0, 1) + " |" + gLadderTraceS);
		gLadderTraceS = "";
		const float eb = EtaWith(0, 0.f, 0.f, false);
		AiLog("apex: pn-tech-trace t=" + ai.teamId + " base eta=" + int(eb) + " |" + gLadderTraceS);
		gLadderTrace = false;
		gLadderTraceS = "";
		for (int mi = 0; mi < 2; ++mi) {
			gEtaTraceMul = (mi == 0) ? 8.f : 16.f;
			const float et2 = EtaWith(techD, 0.f, 0.f, true);
			const float eb2 = EtaWith(0, 0.f, 0.f, false);
			AiLog("apex: pn-tech-far t=" + ai.teamId + " x" + int(gEtaTraceMul) + " " + Catalog::Def(techD).GetName()
				+ " eta=" + int(et2) + " base=" + int(eb2));
		}
		gEtaTraceMul = 0.f;
	}
	if (ai.frame >= gPnEnTraceAt) {
		gPnEnTraceAt = ai.frame + ((ai.frame < 5 * 60 * SECOND) ? 30 : 60) * SECOND;
		PnProj@ be = null;
		PnProj@ bm = null;
		PnProj@ bn = null;
		PnProj@ bu = null;
		PnProj@ bf = null;
		PnProj@ ba = null;
		for (uint i = 0; i < gPn.length(); ++i) {
			PnProj@ p = gPn[i];
			if ((p.w.kind == WK_ENERGY) && ((be is null) || (p.sv > be.sv)))
				@be = p;
			if ((p.w.kind == WK_NANO) && (p.t is null) && ((bn is null) || (p.sv > bn.sv)))
				@bn = p;
			if ((p.w.kind == WK_MEX) && (p.t is null) && ((bm is null) || (p.sv > bm.sv)))
				@bm = p;
			if ((p.w.kind == WK_MEXUP) && (p.t is null) && ((bu is null) || (p.sv > bu.sv)))
				@bu = p;
			if ((p.w.kind == WK_ENERGY) && (Catalog::gMakeE[int(p.w.def.id)] >= 50.f) && (Catalog::gMakeE[int(p.w.def.id)] < 500.f) && ((ba is null) || (p.sv > ba.sv)))
				@ba = p;
			if ((p.w.kind == WK_ENERGY) && (Catalog::gMakeE[int(p.w.def.id)] >= 500.f) && ((bf is null) || (p.sv > bf.sv)))
				@bf = p;
		}
		array<PnProj@> tr = {be, bm, bn, bu, bf, ba};
		for (uint i = 0; i < tr.length(); ++i) {
			if (tr[i] is null)
				continue;
			gLadderTrace = true;
			gLadderTraceS = "";
			const float et = EtaOfWant(tr[i].w, tr[i].crewP);
			AiLog("apex: pn-eco-trace t=" + ai.teamId + " " + tr[i].w.def.GetName() + " sv=" + formatFloat(tr[i].sv, "", 0, 2) + " site=" + int(tr[i].w.siteM)
				+ " pEta=" + int(tr[i].eta) + " svA=" + formatFloat(tr[i].svA, "", 0, 2) + " rowM=" + formatFloat(tr[i].rowM, "", 0, 2) + " etaMin=" + int(gPnEtaMin)
				+ " eta=" + int(et) + " eAvail=" + formatFloat(EtaEnergyAvail(), "", 0, 1) + " owedE=" + int(gPnOwedE)
				+ " lineE=" + formatFloat(LineDrainE(), "", 0, 1) + " eInc=" + formatFloat(Eco::EInc(), "", 0, 1)
				+ " P=" + formatFloat(EcoPowerM(), "", 0, 1) + " rS=" + formatFloat(SpendRatioE(), "", 0, 1)
				+ " lk=" + formatFloat(LockedM(Eco::MInc(), Eco::EInc() - ConvUseE() - UpkeepDrainE(), SpendRatioE()), "", 0, 1)
				+ " |" + gLadderTraceS);
			gLadderTrace = false;
			gLadderTraceS = "";
		}
	}
	for (uint ad = 0; ad < gPnAskD.length(); ++ad) {
		gPnAskD[ad] *= 0.5f;
		gPnNoneD[ad] *= 0.5f;
	}
	gPnStart = 0; gPnHelp = 0; gPnHand = 0; gPnNone = 0; gPnRefused = 0; gPnDone = 0; gPnFailed = 0; gPnOrphan = 0; gPnRoad = 0; gPnPushN = 0; gPnLeft = 0; gPnBare = 0; gPnLeanFlip = 0; gPnLeanPick = 0;
}
int gPnEnTraceAt = 0;

}  // namespace Market
