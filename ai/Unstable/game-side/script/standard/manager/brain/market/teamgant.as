namespace Market {

// THE TEAM'S FIRST GANTRY IS A MIDDLE SEAT'S, AND THE TEAM PAYS FOR IT (his 10-31: "a middle seat is often fine.
// Somewhere not too far, but also safe"). Each seat priced the gantry on its own purse, so the front seats (50-100
// m/s) never could and the eco seats may not while they grow: our first T3 lab stood at 22-26 min against BARb's
// 14-18. One seat that is neither an eco seat nor exposed hosts it; its purse is the team's income, and the other
// seats send their share of what it is short while it builds, as the shared T2 lab's payers do. TUNE_TEAM_GANTRY.
const string TV_TG_SEAT  = "tgseat";
const string TV_TG_STATE = "tgstate";   // 0 none, 1 committed, 2 standing
const string TV_TG_SHORT = "tgshort";
const string TV_TG_PAID  = "tgpaid";
const string TV_TG_INC   = "tginc";
int gTgOn = -1;
int gTgAt = 0;
int gTgSeat = -1;
float gTgPaid = 0.f;
float gTgInflow = 0.f;
float gTgShort = 0.f;
int gTgState = 0;
array<int> gTgRoster;
array<float> gTgSeenPaid;

bool TeamGantOn()
{
	if (gTgOn < 0)
		gTgOn = (ai.GetTunable("apex_team_gantry", TUNE_TEAM_GANTRY) > 0.f) ? 1 : 0;
	return gTgOn > 0;
}

// apex-patch (local) 133: the fewest seats, apex_team_gantry_min (5; was a literal 6)
int gTgMinSeats = -1;
uint TgMinSeats()
{
	if (gTgMinSeats < 0) {
		const int tmsV = int(ai.GetTunable("apex_team_gantry_min", TUNE_TEAM_GANTRY_MIN));
		gTgMinSeats = (tmsV > 2) ? tmsV : 2;
	}
	return uint(gTgMinSeats);
}
// Once a seat has committed the team's gantry the feature stays on down to 2 seats: at 5 of 5 one dead ally would
// otherwise stop the payers mid-build and price the host on its own purse again (review 133).
bool gTgLatched = false;
uint TgNeedSeats()
{
	if (gTgLatched)
		return 2;
	return TgMinSeats();
}
// a big team only: in a small one every seat is the front
bool TeamGantActive()
{
	return TeamGantOn() && (gTgSeat >= 0) && (gTgRoster.length() >= TgNeedSeats());
}

bool TeamGantIsHost()
{
	return TeamGantActive() && (gTgSeat == ai.teamId);
}

bool TgEcoSeat(int id)
{
	// apex-patch (local) 136: the seat's own published claim only; each bot's private latches differed, so bots
	// disagreed on who was an eco seat and two hosts were elected (2026-12-18: t3 and t0)
	return ai.ReadTeamValue(id, Military::TV_ECOSEAT, 0.f) > 0.5f;
}

// Our own gantry, as the commitment ledger has it: 0 none, 1 committed (ordered or framed), 2 standing.
int TgOwnState(int &out def)
{
	def = -1;
	int st = 0;
	for (uint ci = 0; ci < ComLen(); ++ci) {
		if (SuperClassOf(gComDef[ci]) != SC_GANTRY)
			continue;
		const int s = (gComState[ci] == CS_FINISHED) ? 2 : 1;
		if (s > st) {
			st = s;
			def = gComDef[ci];
		}
	}
	return st;
}

// The other seats' income: the host prices the gantry on its own purse plus theirs.
float TgPayersInc()
{
	float all = 0.f;
	for (uint i = 0; i < gTgRoster.length(); ++i)
		if (gTgRoster[i] != ai.teamId)
			all += ai.ReadTeamValue(gTgRoster[i], TV_TG_INC, 0.f);
	return all;
}

void TgElect()
{
	gTgRoster.resize(0);
	array<Id>@ mates = ai.GetTeamIds();
	if (mates is null)
		return;
	array<float> hx, hz;
	array<int> ids;
	for (uint i = 0; i < mates.length(); ++i) {
		const int id = int(mates[i]);
		if (!TtAlive(id))
			continue;
		const float x = ai.ReadTeamValue(id, "homex", -1.f);
		const float z = ai.ReadTeamValue(id, "homez", -1.f);
		if ((x < 0.f) || (z < 0.f))
			continue;
		gTgRoster.insertLast(id);
		ids.insertLast(id);
		hx.insertLast(x);
		hz.insertLast(z);
	}
	if (gTgRoster.length() < TgNeedSeats())
		return;
	// THE FIRST GANTRY COMMITTED IS THE TEAM'S: a seat already building or holding one takes the role
	int lead = -1;
	float leadSt = 0.f;
	for (uint i = 0; i < gTgRoster.length(); ++i) {
		const float s = ai.ReadTeamValue(gTgRoster[i], TV_TG_STATE, 0.f);
		if (s > leadSt + 0.5f) {
			lead = gTgRoster[i];
			leadSt = s;
		}
	}
	if (lead >= 0) {
		gTgSeat = lead;
		gTgLatched = true;   // 133
		return;
	}
	// apex-patch (local) 136: A HOST ONCE DECLARED STAYS. Every bot follows the lowest-numbered live roster seat that
	// publishes itself host (TV_TG_SEAT) and is not an eco seat, so two self-elected hosts settle on one within a tick.
	int tsDecl = -1;
	for (uint tsI = 0; tsI < gTgRoster.length(); ++tsI) {
		if ((ai.ReadTeamValue(gTgRoster[tsI], TV_TG_SEAT, 0.f) > 0.5f) && !TgEcoSeat(gTgRoster[tsI])
			&& ((tsDecl < 0) || (gTgRoster[tsI] < tsDecl)))
			tsDecl = gTgRoster[tsI];
	}
	if (tsDecl >= 0) {
		gTgSeat = tsDecl;
		return;
	}
	// Undeclared: only the seat itself keeps it (it declares on its next publish); everyone else re-elects, which is
	// deterministic over the same roster, so a chain of bots each holding another never leaves the team with no host.
	if ((gTgSeat == ai.teamId) && TtAlive(gTgSeat) && !TgEcoSeat(gTgSeat))
		return;
	if ((gTgRoster.length() < mates.length()) && (ai.frame < 30 * SECOND))
		return;
	float cx = 0.f, cz = 0.f;
	for (uint i = 0; i < hx.length(); ++i) {
		cx += hx[i];
		cz += hz[i];
	}
	cx /= float(hx.length());
	cz /= float(hx.length());
	const float ex = float(AiTerrainWidth()) - cx;
	const float ez = float(AiTerrainHeight()) - cz;
	array<float>@ sh = EcoShelter(hx, hz, ex, ez);
	// the most sheltered seat that is not an eco seat, the nearer the team's middle the better on a tie (every ally
	// reads the same roster in the same order, so all elect the same seat)
	int best = -1;
	float bestD = 0.f;
	for (uint i = 0; i < hx.length(); ++i) {
		if (TgEcoSeat(ids[i]))
			continue;
		const float d = (hx[i] - cx) * (hx[i] - cx) + (hz[i] - cz) * (hz[i] - cz);
		if ((best < 0) || (sh[i] > sh[uint(best)]) || ((sh[i] == sh[uint(best)]) && (d < bestD))) {
			best = int(i);
			bestD = d;
		}
	}
	if (best < 0)
		return;
	if (gTgSeat != ids[uint(best)])
		AiLog(Factory::T() + "apex: teamgant-elect t=" + ai.teamId + " seat=t" + ids[uint(best)]
			+ " seats=" + gTgRoster.length() + " shelter=" + int(sh[uint(best)]) + " fromMid=" + int(sqrt(bestD)));
	gTgSeat = ids[uint(best)];
}

void TeamGantTick()
{
	if (!TeamGantOn() || (ai.frame < gTgAt))
		return;
	gTgAt = ai.frame + 5 * SECOND;
	ai.PublishTeamValue(TV_TG_INC, Eco::MInc());
	int def = -1;
	gTgState = TgOwnState(def);
	ai.PublishTeamValue(TV_TG_STATE, float(gTgState));
	TgElect();
	const bool host = TeamGantIsHost();
	ai.PublishTeamValue(TV_TG_SEAT, host ? 1.f : 0.f);
	gTgShort = 0.f;
	if (host) {
		float got = 0.f;
		for (uint i = 0; i < gTgRoster.length(); ++i) {
			const int id = gTgRoster[i];
			if (id == ai.teamId)
				continue;
			while (int(gTgSeenPaid.length()) <= id)
				gTgSeenPaid.insertLast(0.f);
			const float p = ai.ReadTeamValue(id, TV_TG_PAID, 0.f);
			if (p > gTgSeenPaid[id])
				got += p - gTgSeenPaid[id];
			gTgSeenPaid[id] = p;
		}
		gTgInflow += 0.3f * (got / 5.f - gTgInflow);
		// short while the gantry builds and the bank cannot carry the pull
		if ((gTgState == 1) && Catalog::ValidId(def)) {
			const float bs = Catalog::BuildSecondsAt(def, EffBP(0.f));
			const float drain = Catalog::gCostM[def] / ((bs > 1.f) ? bs : 1.f);
			const float gap = Eco::MPull() - Eco::MInc();
			if ((gap > 0.f) && (Eco::MCur() < 5.f * gap))
				gTgShort = (gap < drain) ? gap : drain;
		}
		ai.PublishTeamValue(TV_TG_SHORT, gTgShort);
		return;
	}
	if (!TeamGantActive())
		return;
	const float short = ai.ReadTeamValue(gTgSeat, TV_TG_SHORT, 0.f);
	if (short <= 0.f)
		return;
	float all = 0.f;
	for (uint i = 0; i < gTgRoster.length(); ++i)
		if (gTgRoster[i] != gTgSeat)
			all += ai.ReadTeamValue(gTgRoster[i], TV_TG_INC, 0.f);
	const float mine = Eco::MInc();
	float amt = (all > 0.f) ? (short * 5.f * mine / all) : 0.f;
	if (amt > Eco::MCur())
		amt = Eco::MCur();
	if (amt >= 1.f) {
		ai.SendResources(amt, 0.f, gTgSeat);
		gTgPaid += amt;
		ai.PublishTeamValue(TV_TG_PAID, gTgPaid);
	}
}

int gTgStatAt = 0;
void TeamGantStat()
{
	if (!TeamGantOn() || (ai.frame < gTgStatAt))
		return;
	gTgStatAt = ai.frame + 60 * SECOND;
	AiLog(Factory::T() + "apex: teamgant-stat t=" + ai.teamId + " seat=t" + gTgSeat + " host=" + (TeamGantIsHost() ? 1 : 0)
		+ " seats=" + gTgRoster.length() + " min=" + TgNeedSeats() + " state=" + gTgState + " purse=" + int(Eco::MInc() + (TeamGantIsHost() ? TgPayersInc() : 0.f))
		+ " short=" + formatFloat(gTgShort, "", 0, 1) + " inflow=" + formatFloat(gTgInflow, "", 0, 1)
		+ " paid=" + int(gTgPaid));
}

}  // namespace Market
