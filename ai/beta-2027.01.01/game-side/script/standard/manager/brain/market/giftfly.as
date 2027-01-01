namespace Market {

// A GIVEN CONSTRUCTOR FLIES. On foot an advanced constructor took a median 101-107 s to its new owner, up to 174 s
// (Isthmus 8v8, 12-30). The tech seat's transport carries it and it is handed over where it lands; a seat with an
// air plant and no other use for the plane builds it one.
const string TV_GF_HAS = "gfhas";
const string TV_GF_MAKE = "gfmake";

CCircuitUnit@ gGfCon;
int gGfTo = -1;
AIFloat3 gGfDrop;
int gGfFlown = 0, gGfFailed = 0, gGfMade = 0;
int gGfTickAt = 0;

AIFloat3 GfHome(int id)
{
	return AIFloat3(ai.ReadTeamValue(id, "homex", -1.f), 0.f, ai.ReadTeamValue(id, "homez", -1.f));
}

float GfSavedSec(int con, int plane, float planeOff, float dist)
{
	if ((Catalog::gSpeed[con] <= 1.f) || (Catalog::gSpeed[plane] <= 1.f))
		return 0.f;
	return dist / Catalog::gSpeed[con] - (planeOff + dist) / Catalog::gSpeed[plane] - LIFT_HAND_OVERHEAD_S;
}

// [metal/s] What a plane of def d saves the walks still owed, at the constructors' own lathe.
float GiftFlyGainFor(int d, float fillSec)
{
	if (!TeamTechActive() || (gTtSeat < 0) || (Brain::PendAnyOf(d) > 0)
			|| (ai.ReadTeamValue(gTtSeat, TV_GF_HAS, 0.f) > 0.5f))
		return 0.f;
	for (uint i = 0; i < gTtRoster.length(); ++i) {
		if ((gTtRoster[i] != ai.teamId) && (ai.ReadTeamValue(gTtRoster[i], TV_GF_MAKE, 0.f) > 0.5f))
			return 0.f;
	}
	const int lab = TtCheapLab();
	const int con = (lab >= 0) ? TtConOf(lab) : -1;
	const AIFloat3 from = GfHome(gTtSeat);
	if ((con < 0) || !LiftFits(d, con) || !OnMap(from))
		return 0.f;
	float saved = 0.f;
	for (uint i = 0; i < gTtRoster.length(); ++i) {
		const int id = gTtRoster[i];
		const AIFloat3 h = GfHome(id);
		if ((id == gTtSeat) || !OnMap(h))
			continue;
		const float dist = from.distance2D(h);
		const float s = GfSavedSec(con, d, dist, dist);
		if (s > 0.f)
			saved += s * TtUncovered(id);
	}
	return saved * BuilderRate(Catalog::gBuildPower[con]) / ((fillSec > 1.f) ? fillSec : 180.f);
}

LiftJob@ GfJobOf(CCircuitUnit@ con)
{
	for (uint j = 0; j < gLift.length(); ++j) {
		if ((gLift[j].stage > 0) && (gLift[j].cargo is con))
			return gLift[j];
	}
	return null;
}

bool GiftFlies(CCircuitUnit@ u)
{
	return (gGfCon !is null) && (gGfCon is u);
}

// Starts the flight; false when no plane is free, or the walk is as quick or the air on the way costs more.
bool GiftFlyStart(CCircuitUnit@ con, int to)
{
	const int cd = int(con.circuitDef.id);
	const AIFloat3 at = con.GetPos(ai.frame);
	const AIFloat3 home = GfHome(to);
	if ((gGfCon !is null) || Catalog::gFlyer[cd] || !OnMap(home))
		return false;
	LiftJob@ best = null;
	float bestV = 0.f;
	for (uint j = 0; j < gLift.length(); ++j) {
		LiftJob@ jb = gLift[j];
		if ((jb.stage != 0) || (jb.plane is null) || !LiftFits(int(jb.plane.circuitDef.id), cd))
			continue;
		const int pd = int(jb.plane.circuitDef.id);
		const float s = GfSavedSec(cd, pd, jb.plane.GetPos(ai.frame).distance2D(at), at.distance2D(home));
		const float v = s * WageOf(con)
			- LiftRouteLossP(jb.plane, at, home) * (Catalog::gCostM[cd] + Catalog::gCostM[pd]);
		if (v > bestV) {
			bestV = v;
			@best = jb;
		}
	}
	if (best is null)
		return false;
	AIFloat3 drop(-1.f, 0.f, -1.f);
	for (float r = 200.f; (r <= 800.f) && !OnMap(drop); r += 100.f) {
		for (int k = 0; k < 8; ++k) {
			AIFloat3 p = home;
			p.x += r * cos(0.7854f * float(k));
			p.z += r * sin(0.7854f * float(k));
			if (OnMap(p) && ai.CanDefReachAt(Catalog::Def(cd), p, home, 200.f) && ai.DropClear(con.circuitDef, p)) {
				drop = p;
				break;
			}
		}
	}
	if (!OnMap(drop))
		return false;
	@best.cargo = con;
	best.src = at;
	best.to = drop;
	best.stage = 1;
	best.retried = false;
	best.drops = 0;
	best.overAt = -1;
	best.homeSent = false;
	best.deadline = ai.frame + int((best.plane.GetPos(ai.frame).distance2D(at) / LiftSpeed(best.plane) * 3.f + 30.f)
		* float(SECOND));
	// join-arrive: carried to its new owner, not sent into work under way
	con.CmdStop();
	best.plane.CmdLoadUnit(con);
	@gGfCon = con;
	gGfTo = to;
	gGfDrop = drop;
	AiLog(Factory::T() + "apex: giftfly go " + con.circuitDef.GetName() + " #" + con.id + " -> t=" + to
		+ " dist=" + int(at.distance2D(home)) + " v=" + int(bestV));
	return true;
}

// The one that has landed (or was never lifted) and its owner; null while it flies.
CCircuitUnit@ GiftFlyLanded(int& out to)
{
	to = gGfTo;
	if ((gGfCon is null) || (GfJobOf(gGfCon) !is null))
		return null;
	CCircuitUnit@ u = gGfCon;
	const bool there = u.GetPos(ai.frame).distance2D(gGfDrop) < 600.f;
	if (there)
		++gGfFlown;
	else
		++gGfFailed;
	AiLog(Factory::T() + "apex: giftfly " + (there ? "landed" : "failed") + " #" + u.id + " -> t=" + to
		+ " flown=" + gGfFlown + " failed=" + gGfFailed);
	@gGfCon = null;
	return u;
}

void GiftFlyNoteDead(CCircuitUnit@ u)
{
	if ((gGfCon !is null) && (gGfCon is u))
		@gGfCon = null;
}

// Every seat, from the gift tick: what it holds is published, and a plane made for the tech seat goes to it.
void GiftFlyTick()
{
	if (!TeamTechActive() || (ai.frame < gGfTickAt))
		return;
	gGfTickAt = ai.frame + 5 * SECOND;
	const int lab = TtCheapLab();
	const int con = (lab >= 0) ? TtConOf(lab) : -1;
	if (con < 0)
		return;
	CCircuitUnit@ free = null;
	bool has = false;
	for (uint j = 0; j < gLift.length(); ++j) {
		if ((gLift[j].plane is null) || !LiftFits(int(gLift[j].plane.circuitDef.id), con))
			continue;
		has = true;
		if (gLift[j].stage == 0)
			@free = gLift[j].plane;
	}
	if (TeamTechIsSeat()) {
		ai.PublishTeamValue(TV_GF_HAS, has ? 1.f : 0.f);
		ai.PublishTeamValue(TV_GF_MAKE, 0.f);
		return;
	}
	ai.PublishTeamValue(TV_GF_HAS, 0.f);
	LiftDefsList();
	bool coming = has;
	for (uint q = 0; q < gLiftDefs.length(); ++q)
		coming = coming || (Brain::PendAnyOf(gLiftDefs[q]) > 0);
	ai.PublishTeamValue(TV_GF_MAKE, coming ? 1.f : 0.f);
	if ((free is null) || (gTtSeat < 0) || (ai.ReadTeamValue(gTtSeat, TV_GF_HAS, 0.f) > 0.5f))
		return;
	float owed = 0.f;
	for (uint i = 0; i < gTtRoster.length(); ++i) {
		if (gTtRoster[i] != gTtSeat)
			owed += TtUncovered(gTtRoster[i]);
	}
	if (owed <= 0.f)
		return;
	array<CCircuitUnit@> give = {free};
	// join-arrive: a plane handed over, not sent into work under way
	ai.GiveUnits(give, gTtSeat);
	++gGfMade;
	AiLog(Factory::T() + "apex: giftfly plane " + free.circuitDef.GetName() + " #" + free.id + " -> t=" + gTtSeat
		+ " owed=" + int(owed));
}

}  // namespace Market
