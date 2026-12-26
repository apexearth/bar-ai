namespace Market {

// EXPAND FAR (apex_expand_far). A claim is worth its spot's income x P(we hold it), against
// the walk and the hand it risks; no threat bar refuses it.
//   P(open)  = tF / (tF + t)     their next hand reaches the spot tF s from now (rank from their
//              box at a mirrored claim rate + their walk, or a con of theirs we see), ours in t;
//              0 on a spot a seen enemy extractor stands on
//   road     = worst heat / (heat + max(THREAT_MIN, our influence)) over the walk
// Under the switch the hot-spot veto, the death-walk refusal and the 120 s claim kept by a dead
// task stand down, the walker's let-go and a frameless orphan's adoption ask the same price; the
// DLL walks a mex task through a hot road instead of aborting it and hands back the asked spot
// when it is open (apex_expand_far, C++).

const float XF_THREAT_MIN = 1.f;   // the engine's THREAT_MIN: the bar the executor held a road to

bool gXfOn = false;
bool gXfOnRead = false;
bool ExpandFarOn()
{
	if (!gXfOnRead) {
		gXfOnRead = true;
		gXfOn = ai.GetTunable("apex_expand_far", TUNE_EXPAND_FAR) > 0.f;
	}
	return gXfOn;
}

array<float> gXfTF;
array<int> gXfZone;
int gXfAt = -999999;
float gXfRate = 0.f;
int gXfFoeKnown = 0;

int gXfHot = 0, gXfBlocked = 0, gXfClaimed = 0, gXfNoOpen = 0, gXfDeath = 0, gXfFoe = 0;
int gXfReleased = 0, gXfDied = 0;
array<int> gXfExec(3, 0);
float gXfPSum = 0.f, gXfRSum = 0.f;
int gXfBuilt = 0, gXfLost = 0;
int gXfLogAt = 1800;

// WHAT OUR OWN TRIPS DID CORRECTS WHAT THE RACE PREDICTS: the race reads when their army could reach a spot, not the
// seats racing us for it nor the raiders already on the road. It read the open ground at 0.5-0.7 a spot while 3 of
// 55 extractor trips stood in minutes 8-12, so the ladder kept 18 claims a seat ahead of the advanced lab and the
// first advanced extractor came at 13.5 min to v0.5.28's 12.8 and the planner-off build's 9.4 (4v4 Comet 12-25).
// Per zone, over the stake horizon: trips that stood over the trips the race said would, one unmeasured trip as said.
array<float> gXfStood(3, 0.f), gXfSaid(3, 0.f), gXfPz(3, 1.f);
int gXfMeasAt = 0;
void XfMeasNote(const AIFloat3& in p, bool stood)
{
	const float dt = float(ai.frame - gXfMeasAt) / float(SECOND);
	const float hRaw = ai.GetTunable("apex_stake_horizon_s", TUNE_STAKE_HORIZON_S);
	const float f = pow(0.5f, dt / ((hRaw > 1.f) ? hRaw : 300.f));
	gXfMeasAt = ai.frame;
	for (uint z = 0; z < 3; ++z) {
		gXfStood[z] *= f;
		gXfSaid[z] *= f;
	}
	if (!OnMap(p))
		return;
	const uint z = uint(XfZoneOf(p));
	gXfSaid[z] += gXfPz[z];
	if (stood)
		gXfStood[z] += 1.f;
}
float XfStandRate(uint z)
{
	return (z < 3) ? ((gXfStood[z] + 1.f) / (gXfSaid[z] + 1.f)) : 1.f;
}

// 0 our side, 1 the middle, 2 their side: the share of the home-to-their-box walk.
int XfZoneOf(const AIFloat3& in p)
{
	if (!Builder::gHomeSet)
		return 0;
	const AIFloat3 box = aiSetupMgr.GetEnemyBoxCentre();
	if (!OnMap(box))
		return 0;
	const float dh = p.distance2D(Builder::gHomePos);
	const float db = p.distance2D(box);
	const float f = (dh + db > 1.f) ? dh / (dh + db) : 0.f;
	return (f < 0.42f) ? 0 : ((f > 0.58f) ? 2 : 1);
}

void XfRefresh()
{
	gXfAt = ai.frame;
	CacheSpots();
	const uint n = gAllSpots.length();
	gXfTF.resize(n);
	gXfZone.resize(n);
	gXfFoeKnown = 0;
	for (uint s = 0; s < n; ++s) {
		gXfTF[s] = -1.f;
		gXfZone[s] = XfZoneOf(gAllSpots[s]);
	}
	const AIFloat3 box = aiSetupMgr.GetEnemyBoxCentre();
	const int mex = ClaimExtractDef(null);
	if ((n == 0) || !OnMap(box) || (mex <= 0))
		return;
	if (gSprSpace < 0.f)
		SprSpacing();
	const float v = Military::NrConSpeed();
	const float vF = (v > 1.f) ? v : 1.f;
	const float bp = (Military::gNrConBP > 0.f) ? Military::gNrConBP : 1.f;
	const float cyc = Catalog::gBuildTime[mex] / bp + gSprSpace / vF;
	int foes = int(ai.GetEnemyTeamSize());
	if (foes < 1)
		foes = 1;
	const float hands = float(foes) * (1.f + float(ConsOwnedAny() + ConsInFlightAny()));
	gXfRate = (cyc > 0.1f) ? hands / cyc : 0.f;
	const bool marks = gMsHeld.length() == n;
	array<int> key;
	for (uint s = 0; s < n; ++s) {
		if (marks && (gMsHeld[s] == 2)) {
			gXfTF[s] = 0.f;
			++gXfFoeKnown;
			continue;
		}
		if ((marks && (gMsHeld[s] == 1)) || !OnMap(gAllSpots[s]))
			continue;
		key.insertLast(int(gAllSpots[s].distance2D(box)) * 4096 + int(s));
	}
	key.sortAsc();
	for (uint r = 0; r < key.length(); ++r) {
		const int s = key[r] % 4096;
		const AIFloat3 p = gAllSpots[s];
		float tF = ((gXfRate > 0.f) ? float(r) / gXfRate : 1e6f) + p.distance2D(box) / vF;
		for (uint i = 0; i < gSprFcP.length(); ++i) {
			const int d = gSprFcD[i];
			if ((Catalog::gSpeed[d] <= 0.f) || (Catalog::gBuildPower[d] <= 0.f))
				continue;
			const float ts = gSprFcP[i].distance2D(p) / Catalog::gSpeed[d] + Catalog::gBuildTime[mex] / Catalog::gBuildPower[d];
			if (ts < tF)
				tF = ts;
		}
		gXfTF[s] = tF;
	}
}

void XfEnsure()
{
	if ((ai.frame - gXfAt >= 5 * SECOND) || (gXfTF.length() != gAllSpots.length()))
		XfRefresh();
}

// The chance the spot is still open when our hand, t seconds out, arrives.
float ExpandFarPOpen(int s, float t)
{
	return ExpandFarOn() ? XfPOpen(s, t) : 1.f;
}

float XfPOpen(int s, float t)
{
	XfEnsure();
	if ((s < 0) || (uint(s) >= gXfTF.length()))
		return 1.f;
	const float tF = gXfTF[s];
	if (tF < 0.f)
		return 1.f;
	if (tF <= 0.f)
		return 0.f;
	const float p = tF / (tF + ((t > 0.f) ? t : 0.f))
			* ((uint(s) < gXfZone.length()) ? XfStandRate(uint(gXfZone[s])) : 1.f);
	return (p < 1.f) ? p : 1.f;
}

float ExpandFarHeatAt(const AIFloat3& in p)
{
	if (!OnMap(p))
		return 0.f;
	const float h = ai.GetThreatAt(p);
	if (h <= 0.f)
		return 0.f;
	const float infl = ai.GetAllyDefendInflAt(p);
	return h / (h + ((infl > XF_THREAT_MIN) ? infl : XF_THREAT_MIN));
}

float ExpandFarRoadRisk(const AIFloat3& in from, const AIFloat3& in to)
{
	float worst = ExpandFarHeatAt(to);
	if (!OnMap(from))
		return worst;
	for (int k = 1; k <= 3; ++k) {
		const AIFloat3 p = from + (to - from) * (float(k) * 0.25f);
		const float r = ExpandFarHeatAt(p);
		if (r > worst)
			worst = r;
	}
	return worst;
}

void ExpandFarNoteExec(const AIFloat3& in pos, float pOpen, float risk)
{
	const int z = XfZoneOf(pos);
	++gXfExec[uint(z)];
	gXfPSum += pOpen;
	gXfRSum += risk;
}

// ProposeMex's risk for a claim walked from `from`.
float XfClaimRisk(const AIFloat3& in from, const AIFloat3& in to)
{
	const float a = TripRiskFrom(from, to);
	const float b = ExpandFarRoadRisk(from, to);
	return (a > b) ? a : b;
}

// PickSpot's score of a claim for this hand: income x P(open) x (1 - risk) per second of walk.
float XfClaimRate(CCircuitUnit@ unit, const AIFloat3& in at)
{
	CacheSpots();
	const int s = MsSpotOf(at);
	if ((s < 0) || (uint(s) >= gAllSpotInc.length()))
		return 0.f;
	const AIFloat3 here = unit.GetPos(ai.frame);
	const float sp = Catalog::gSpeed[int(unit.circuitDef.id)];
	const float walk = (sp > 1.f) ? (here.distance2D(at) / sp) : 60.f;
	return gAllSpotInc[uint(s)] * IncomeMult() * XfPOpen(s, walk)
			* (1.f - XfClaimRisk(here, at)) / (walk + 1.f);
}

// A crewless claim with no frame is another claim, not work to finish: it is taken instead
// of the elected spot only when it scores at least as well for this hand.
int gXfOrphTake = 0, gXfOrphSkip = 0;
bool ExpandFarAdoptOrphan(CCircuitUnit@ unit, Want@ w, IUnitTask@ orph)
{
	if (XfClaimRate(unit, orph.GetBuildPos()) >= XfClaimRate(unit, w.pos)) {
		++gXfOrphTake;
		return true;
	}
	++gXfOrphSkip;
	return false;
}

// The walker's hold asks the price that sent it: a claim is let go when it scores below
// what it was taken at, not when a reach envelope touches the site.
array<float> gXfHoldR(32001, -1.f);
array<int> gXfHoldX(32001, -1);
array<int> gXfHoldZ(32001, -1);
int gXfKeep = 0, gXfKeepHot = 0, gXfLetGo = 0;

void ExpandFarHoldNote(CCircuitUnit@ unit, const AIFloat3& in at)
{
	const int u = int(unit.id);
	if (!ExpandFarOn() || (u < 0) || (u >= int(gXfHoldR.length())) || !OnMap(at))
		return;
	gXfHoldX[u] = int(at.x);
	gXfHoldZ[u] = int(at.z);
	gXfHoldR[u] = XfClaimRate(unit, at);
}

// -1 not this switch's call, 0 keep, 1 let go.
int ExpandFarHold(CCircuitUnit@ unit, IUnitTask@ held, bool liveHot)
{
	if (!ExpandFarOn() || (held.GetBuildType() != Task::BuildType::MEX))
		return -1;
	const int u = int(unit.id);
	if ((u < 0) || (u >= int(gXfHoldR.length())))
		return -1;
	const AIFloat3 at = held.GetBuildPos();
	if ((gXfHoldX[u] != int(at.x)) || (gXfHoldZ[u] != int(at.z)) || (gXfHoldR[u] < 0.f)) {
		ExpandFarHoldNote(unit, at);
		++gXfKeep;
		if (liveHot)
			++gXfKeepHot;
		return 0;
	}
	// the claim as the spot picker scores it from here: the walk done shortens what is left of the road
	if (XfClaimRate(unit, at) < gXfHoldR[u]) {
		gXfHoldR[u] = -1.f;
		++gXfLetGo;
		return 1;
	}
	++gXfKeep;
	if (liveHot)
		++gXfKeepHot;
	return 0;
}

// Constructor job mix, sampled every 5 s: what each non-commander hand's task is, and how
// many of them are still walking to it.
const array<string> XF_JOBN = {"mex", "mexup", "energy", "conv", "nano", "fac", "def", "sense",
		"store", "assist", "reclaim", "repair", "patrol", "idle", "other"};
array<int> gXfJob(15, 0);
array<int> gXfJobWalk(15, 0);
array<int> gXfElect(17, 0);
int gXfJobS = 0;
int gXfJobAt = 0;

int XfJobOf(IUnitTask@ t)
{
	if ((t is null) || (t.GetType() == Task::Type::IDLE) || (t.GetType() == Task::Type::WAIT))
		return 13;
	if (t.GetType() != Task::Type::BUILDER)
		return 14;
	switch (t.GetBuildType()) {
		case Task::BuildType::MEX: return 0;
		case Task::BuildType::MEXUP: return 1;
		case Task::BuildType::ENERGY: case Task::BuildType::GEO: case Task::BuildType::GEOUP: return 2;
		case Task::BuildType::CONVERT: return 3;
		case Task::BuildType::NANO: return 4;
		case Task::BuildType::FACTORY: return 5;
		case Task::BuildType::DEFENCE: case Task::BuildType::BUNKER: case Task::BuildType::BIG_GUN: return 6;
		case Task::BuildType::RADAR: case Task::BuildType::SONAR: return 7;
		case Task::BuildType::STORE: return 8;
		case Task::BuildType::GUARD: return 9;
		case Task::BuildType::RECLAIM: case Task::BuildType::RESURRECT: return 10;
		case Task::BuildType::REPAIR: return 11;
		case Task::BuildType::PATROL: return 12;
	}
	return 14;
}

void XfJobSample()
{
	if (ai.frame < gXfJobAt)
		return;
	gXfJobAt = ai.frame + 5 * SECOND;
	++gXfJobS;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || u.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
			continue;
		IUnitTask@ t = u.task;
		const int j = XfJobOf(t);
		++gXfJob[uint(j)];
		if ((j <= 8) && (t.GetBuildType() < Task::BuildType::_SIZE_)) {
			const AIFloat3 bp = t.GetBuildPos();
			if (OnMap(bp) && (u.GetPos(ai.frame).distance2D(bp)
					> Catalog::gBuildDist[int(u.circuitDef.id)] + 64.f))
				++gXfJobWalk[uint(j)];
		}
	}
}

// The exec line's " task=x,z" when the hand was given another site than the want's (an adopted orphan).
string ExecTaskAt(IUnitTask@ t, Want@ w)
{
	if ((t is null) || (t.GetType() != Task::Type::BUILDER) || (t.GetBuildType() >= Task::BuildType::_SIZE_))
		return "";
	const AIFloat3 p = t.GetBuildPos();
	if (!OnMap(p) || !OnMap(w.pos) || (p.distance2D(w.pos) <= 64.f))
		return "";
	return " task=" + int(p.x) + "," + int(p.z);
}

// " kind=hands(walking)" per kind with any, summed over the minute's samples.
string XfJobStr()
{
	string s = "";
	for (uint j = 0; j < gXfJob.length(); ++j)
		if (gXfJob[j] > 0)
			s += " " + XF_JOBN[j] + "=" + gXfJob[j] + "(" + gXfJobWalk[j] + ")";
	return s;
}

string XfElectStr()
{
	string s = "";
	for (uint k = 1; k < gXfElect.length(); ++k)
		if (gXfElect[k] > 0)
			s += " " + KindName(int(k)) + "=" + gXfElect[k];
	return s;
}

void ExpandFarNoteElect(int kind)
{
	if ((kind >= 0) && (kind < int(gXfElect.length())))
		++gXfElect[uint(kind)];
}

// A mex task that died before its frame stood: its claim stops hiding the spot.
void ExpandFarTaskGone(IUnitTask@ task, bool done)
{
	if (done || (task is null) || (task.GetBuildType() != Task::BuildType::MEX) || (task.target !is null))
		return;
	++gXfDied;
	if (!ExpandFarOn())
		return;
	const AIFloat3 at = task.GetBuildPos();
	XfMeasNote(at, false);
	if (!OnMap(at))
		return;
	const int i = LedgerNearest(at);
	if ((i < 0) || (gLExtract[uint(i)] > 0.f))
		return;
	gLSpot.removeAt(uint(i));
	gLPos.removeAt(uint(i));
	gLIncome.removeAt(uint(i));
	gLExtract.removeAt(uint(i));
	gLClaimAt.removeAt(uint(i));
	++gLStamp;
	++gLFreeStamp;
	++gXfReleased;
}

void ExpandFarNoteBuilt(const AIFloat3& in p)
{
	++gXfBuilt;
	XfMeasNote(p, true);
}
void ExpandFarNoteLost() { ++gXfLost; }

void ExpandFarUpdate()
{
	XfJobSample();
	if (ai.frame < gXfLogAt)
		return;
	gXfLogAt = ai.frame + 60 * SECOND;
	XfRefresh();
	const uint n = gAllSpots.length();
	array<int> ours(3, 0);
	array<int> team(3, 0);
	array<int> foe(3, 0);
	array<int> open(3, 0);
	array<float> pz(3, 0.f);
	const array<int>@ lidx = LedgerIdx();
	const array<bool>@ allyHeld = AllyHeldSpots();
	const float tRef = (Military::NrConSpeed() > 1.f) ? 1.f / Military::NrConSpeed() : 0.f;
	for (uint s = 0; s < n; ++s) {
		const uint z = uint(gXfZone[s]);
		const int row = (int(s) < int(lidx.length())) ? lidx[s] : -1;
		if ((row >= 0) && (gLExtract[uint(row)] > 0.f))
			++ours[z];
		else if ((s < allyHeld.length()) && allyHeld[s])
			++team[z];
		else if (gXfTF[s] == 0.f)
			++foe[z];
		else {
			++open[z];
			const float t = Builder::gHomeSet ? gAllSpots[s].distance2D(Builder::gHomePos) * tRef : 0.f;
			pz[z] += (gXfTF[s] > 0.f) ? gXfTF[s] / (gXfTF[s] + t) : 1.f;
		}
	}
	array<int> cons(3, 0);
	int hands = 0;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if ((u is null) || u.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
			continue;
		++hands;
		if ((u.task is null) || (u.task.GetType() != Task::Type::BUILDER)
				|| (u.task.GetBuildType() != Task::BuildType::MEX))
			continue;
		const AIFloat3 bp = u.task.GetBuildPos();
		if (OnMap(bp))
			++cons[uint(XfZoneOf(bp))];
	}
	const int ex = gXfExec[0] + gXfExec[1] + gXfExec[2];
	string zs = "";
	const array<string> zn = {"own", "mid", "far"};
	for (uint z = 0; z < 3; ++z) {
		if (open[z] > 0)
			gXfPz[z] = pz[z] / float(open[z]);
		zs += " " + zn[z] + "=" + ours[z] + "/" + team[z] + "/" + foe[z] + "/" + open[z]
			+ "@" + NnF((open[z] > 0) ? pz[z] / float(open[z]) : 0.f, 2) + "x" + NnF(XfStandRate(z), 2);
	}
	AiLog(Factory::T() + "apex: expand-stat t=" + ai.teamId + " on=" + (ExpandFarOn() ? 1 : 0)
		+ " spots(ours/ally/foe/open@P)" + zs
		+ " rateF=" + NnF(gXfRate * 60.f, 1) + "/m"
		+ " cons=" + cons[0] + "/" + cons[1] + "/" + cons[2] + " of " + hands
		+ " claims=" + gXfExec[0] + "/" + gXfExec[1] + "/" + gXfExec[2]
		+ " P=" + NnF((ex > 0) ? gXfPSum / float(ex) : 0.f, 2) + " risk=" + NnF((ex > 0) ? gXfRSum / float(ex) : 0.f, 2)
		+ (ExpandFarOn() ? " hotPriced=" : " hotRefused=") + gXfHot
		+ " blocked=" + gXfBlocked + " claimed=" + gXfClaimed + " noOpen=" + gXfNoOpen
		+ " deathWalk=" + gXfDeath + " foeHeld=" + gXfFoe
		+ " died=" + gXfDied + " released=" + gXfReleased
		+ " built=" + gXfBuilt + " lost=" + gXfLost
		+ " hold keep=" + gXfKeep + "(hot " + gXfKeepHot + ") letgo=" + gXfLetGo
		+ " orphan take=" + gXfOrphTake + " skip=" + gXfOrphSkip
		+ " jobs/" + gXfJobS + "s" + XfJobStr()
		+ " elect" + XfElectStr());
	gXfHot = 0; gXfBlocked = 0; gXfClaimed = 0; gXfNoOpen = 0; gXfDeath = 0; gXfFoe = 0;
	gXfReleased = 0; gXfDied = 0;
	gXfKeep = 0; gXfKeepHot = 0; gXfLetGo = 0; gXfOrphTake = 0; gXfOrphSkip = 0;
	gXfJobS = 0;
	for (uint j = 0; j < gXfJob.length(); ++j) {
		gXfJob[j] = 0;
		gXfJobWalk[j] = 0;
	}
	for (uint k = 0; k < gXfElect.length(); ++k)
		gXfElect[k] = 0;
	gXfExec[0] = 0; gXfExec[1] = 0; gXfExec[2] = 0;
	gXfPSum = 0.f; gXfRSum = 0.f;
	gXfBuilt = 0; gXfLost = 0;
}

}  // namespace Market
