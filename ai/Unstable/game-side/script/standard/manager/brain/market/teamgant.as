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
const string TV_TG_FRAME = "tgframe";   // apex-patch (local) 142: the host's gantry frame (unit id) while it rises, else -1
const string TV_TG_READY = "tgready";   // apex-patch (local) 140: the host can afford the gantry on the team purse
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

//------------------------------------------------------------------------------
// apex-patch (local) 209: AN ALLY'S GANTRY COUNTS FOR SUPER GUNS, AND A GANTRY ORDER THAT DIED IS TRIED AGAIN (user 2026-12-21: "only one
// T3 gantry was built i think due to space constraints, and i didn't see too many big berthas and no ragnarocks/calamities"). Spec
// docs/superpowers/specs/2026-12-21-apex-gantry-retry-design.md. D1 GtrAllyGantStands (biggun.as RgnWhyNot), D2 GtrNoteDead (builder/events.as),
// GtrTick, GtrWindow, GtrBankPays (want_super.as), the opened team-first rule (GantFirstHold, OwnT3Open), D3 ProbedSite (sites.as).
// ACCEPTED: the engine may still move a gantry's site (site-far, C++); a far move ending in a dead order is now retried.
//------------------------------------------------------------------------------
const string TV_GTR_GAVEUP = "gtrgu";   // 1 while this seat has stopped retrying its gantry
array<int> gGtrFailAt;                  // frames our gantry orders died before a frame rose, the last 10 minutes
bool gGtrGaveUp = false;

bool GtrOn()
{
	return ai.GetTunable("apex_gant_retry_s", TUNE_GANT_RETRY_S) > 0.f;
}

// a teammate publishing the ledger has a finished gantry (the seats that do not run the patch publish nothing, and read 0)
bool GtrAllyGantStands()
{
	if (ai.GetTunable("apex_gant_ally_sg", TUNE_GANT_ALLY_SG) <= 0.f)
		return false;
	array<Id>@ gtrMates = ai.GetTeamIds();
	for (uint gtrI = 0; (gtrMates !is null) && (gtrI < gtrMates.length()); ++gtrI) {
		const int gtrT = int(gtrMates[gtrI]);
		if ((gtrT != ai.teamId) && TtAlive(gtrT) && (ai.ReadTeamValue(gtrT, TV_TG_STATE, 0.f) > 1.5f))
			return true;
	}
	return false;
}

// the election line's gant= field
string GtrGantKind()
{
	int gtrD = -1;
	if (TgOwnState(gtrD) == 2)
		return "own";
	return GtrAllyGantStands() ? "ally" : "none";
}

// a teammate (or, with gtrSelf, we) has stopped retrying
int gGtrOthersAt = -999999;
bool gGtrOthers = false;
bool GtrAnyGaveUp(bool gtrSelf)
{
	if (gtrSelf && gGtrGaveUp)
		return true;
	if (!GtrOn())
		return false;
	if (ai.frame - gGtrOthersAt >= SECOND) {   // memoised for a second: OwnT3Open is asked per want
		gGtrOthersAt = ai.frame;
		gGtrOthers = false;
		array<Id>@ gtrMates = ai.GetTeamIds();
		for (uint gtrI = 0; (gtrMates !is null) && (gtrI < gtrMates.length()); ++gtrI) {
			const int gtrT = int(gtrMates[gtrI]);
			if ((gtrT != ai.teamId) && TtAlive(gtrT) && (ai.ReadTeamValue(gtrT, TV_GTR_GAVEUP, 0.f) > 0.5f))
				gGtrOthers = true;
		}
	}
	return gGtrOthers;
}

// our gantry order died before its frame rose and the team has none: the seat may order again, on its bank
bool GtrWindow()
{
	if (!GtrOn())
		return false;
	// the failures age here too: GtrTick runs only while the team gantry feature is on
	while ((gGtrFailAt.length() > 0) && (ai.frame - gGtrFailAt[0] > 10 * MINUTE))
		gGtrFailAt.removeAt(0);
	return !gGtrGaveUp && (gGtrFailAt.length() > 0);
}

bool GtrBankPays(float gtrBill)
{
	if (!GtrWindow() || (Eco::MStor() <= 1.f))
		return false;
	return (Eco::MCur() / Eco::MStor() >= 0.5f) && (Eco::MCur() >= 0.5f * gtrBill);
}

// builder/events.as: a plant order of ours died before its frame stood
void GtrNoteDead(int gtrDef, const AIFloat3& in gtrAt)
{
	if (!GtrOn() || !IsGantryDef(gtrDef))
		return;
	gGtrFailAt.insertLast(ai.frame);
	const int gtrRest = ai.frame + int(ai.GetTunable("apex_gant_retry_s", TUNE_GANT_RETRY_S)) * SECOND;
	if (gOt3At > gtrRest)
		gOt3At = gtrRest;   // the own-gantry hoist's 2-minute rest ends in time for the retry
	AiLog(Factory::T() + "apex: gant-retry t=" + ai.teamId + " n=" + gGtrFailAt.length() + " at=" + (OnMap(gtrAt) ? ("" + int(gtrAt.x) + "," + int(gtrAt.z)) : "-")
		+ " why=dead");
}

// every 5 s from TeamGantTick: age the failures, and stop after two in 10 minutes
void GtrTick()
{
	if (!GtrOn()) {
		gGtrFailAt.resize(0);
		gGtrGaveUp = false;
		ai.PublishTeamValue(TV_GTR_GAVEUP, 0.f);
		return;
	}
	while ((gGtrFailAt.length() > 0) && (ai.frame - gGtrFailAt[0] > 10 * MINUTE))
		gGtrFailAt.removeAt(0);
	const bool gtrWas = gGtrGaveUp;
	if (TgAnyCommitted()) {   // the team has a gantry standing or rising: nothing to retry
		gGtrFailAt.resize(0);
		gGtrGaveUp = false;
	} else {
		gGtrGaveUp = (gGtrFailAt.length() >= 2);
	}
	if (gGtrGaveUp && !gtrWas)
		AiLog(Factory::T() + "apex: gant-retry t=" + ai.teamId + " n=" + gGtrFailAt.length() + " at=- why=stop");
	ai.PublishTeamValue(TV_GTR_GAVEUP, gGtrGaveUp ? 1.f : 0.f);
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
	const bool ecwSkip = ai.GetTunable("apex_eco_war_s", TUNE_ECO_WAR_S) > 0.f;   // apex-patch (local) 196: an eco seat's own gantry is not the team's
	for (uint i = 0; i < gTgRoster.length(); ++i) {
		if (ecwSkip && TgEcoSeat(gTgRoster[i]))
			continue;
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
	// apex-patch (local) 140: THE RICHEST SEAT HOSTS (user 2026-12-18: "i want the richest bot to be the gantry host";
	// eco seats excluded). 136 kept the first declared host, and on Glitters that was our poorest seat (t7 at 138-267
	// m/s against t3's 513), which priced the gantry under a Big Bertha all game. Every bot reads the same published
	// incomes (TV_TG_INC), so all elect the same seat; a declared host keeps the role until another eligible seat earns
	// apex_tg_rich_margin more. Two declared hosts settle on the richer of them.
	int tgrInc = -1;
	float tgrIncM = 0.f;
	for (uint tgrI = 0; tgrI < gTgRoster.length(); ++tgrI) {
		const int tgrId = gTgRoster[tgrI];
		if ((ai.ReadTeamValue(tgrId, TV_TG_SEAT, 0.f) <= 0.5f) || TgEcoSeat(tgrId))
			continue;
		const float tgrM = ai.ReadTeamValue(tgrId, TV_TG_INC, 0.f);
		if ((tgrInc < 0) || (tgrM > tgrIncM) || ((tgrM == tgrIncM) && (tgrId < tgrInc))) {
			tgrInc = tgrId;
			tgrIncM = tgrM;
		}
	}
	if ((tgrInc < 0) && (gTgRoster.length() < mates.length()) && (ai.frame < 30 * SECOND))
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
	// the richest seat that is not an eco seat; within 1 m/s the most sheltered, then the nearer the team's middle (an
	// early game with every income at 0 elects as before)
	int best = -1;
	float bestD = 0.f;
	float tgrBestM = 0.f;
	for (uint i = 0; i < hx.length(); ++i) {
		if (TgEcoSeat(ids[i]))
			continue;
		const float tgrCm = ai.ReadTeamValue(ids[i], TV_TG_INC, 0.f);
		const float d = (hx[i] - cx) * (hx[i] - cx) + (hz[i] - cz) * (hz[i] - cz);
		bool tgrBetter = (best < 0) || (tgrCm > tgrBestM + 1.f);
		if (!tgrBetter && (tgrCm >= tgrBestM - 1.f))
			tgrBetter = (sh[i] > sh[uint(best)]) || ((sh[i] == sh[uint(best)]) && (d < bestD));
		if (tgrBetter) {
			best = int(i);
			bestD = d;
			tgrBestM = tgrCm;
		}
	}
	if (best < 0) {
		if (tgrInc >= 0)
			gTgSeat = tgrInc;
		return;
	}
	int tgrPick = ids[uint(best)];
	const float tgrMargin = ai.GetTunable("apex_tg_rich_margin", TUNE_TG_RICH_MARGIN);
	if ((tgrInc >= 0) && (tgrBestM <= tgrIncM * (1.f + tgrMargin)))
		tgrPick = tgrInc;
	if (gTgSeat != tgrPick)
		AiLog(Factory::T() + "apex: teamgant-elect t=" + ai.teamId + " seat=t" + tgrPick
			+ " inc=" + int(ai.ReadTeamValue(tgrPick, TV_TG_INC, 0.f))
			+ " was=t" + gTgSeat + " incWas=" + int((gTgSeat >= 0) ? ai.ReadTeamValue(gTgSeat, TV_TG_INC, 0.f) : 0.f)
			+ " seats=" + gTgRoster.length() + " shelter=" + int(sh[uint(best)]) + " fromMid=" + int(sqrt(bestD)));
	gTgSeat = tgrPick;
}

void TeamGantTick()
{
	BaseStatusTick();   // apex-patch (local) 150
	HandsRichLog();   // apex-patch (local) 154
	ESurplusLog();   // apex-patch (local) 155
	if (!TeamGantOn() || (ai.frame < gTgAt))
		return;
	gTgAt = ai.frame + 5 * SECOND;
	ai.PublishTeamValue(TV_TG_INC, Eco::MInc());
	int def = -1;
	gTgState = TgOwnState(def);
	ai.PublishTeamValue(TV_TG_STATE, float(gTgState));
	GtrTick();   // apex-patch (local) 209
	TgElect();
	const bool host = TeamGantIsHost();
	ai.PublishTeamValue(TV_TG_SEAT, host ? 1.f : 0.f);
	ai.PublishTeamValue(TV_TG_READY, (host && TgReadyNow()) ? 1.f : 0.f);   // 140
	{   // apex-patch (local) 142: the host's gantry frame while it rises, for the neighbour seats' crews
		AIFloat3 ggcFrAt;
		Id ggcFrId = Id(-1);
		ai.PublishTeamValue(TV_TG_FRAME, (host && OwnGantryRising(ggcFrAt, ggcFrId)) ? float(int(ggcFrId)) : -1.f);
	}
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

//------------------------------------------------------------------------------
// apex-patch (local) 140: GANTRY FIRST (user 2026-12-18: "why are my bots prioritising second T2 lab over a T3
// gantry"). On Glitters every seat but the host bought its own luxuries -- second T2 labs, Big Berthas, anti-nukes --
// while the host priced the gantry under a Bertha, and the team's first gantry was unordered at 21 min. Once the host
// can afford it on the team's purse it publishes TV_TG_READY, and until a seat orders a gantry every seat holds its
// second advanced plant, its long-range cannons and silos and its insurance anti-nuke, and the host pushes the gantry.
// The hold lapses once a bot has held apex_gantry_first_max_s for that host, until the host changes.
//------------------------------------------------------------------------------
int gGfhOn = -1;
bool GfhOn()
{
	if (gGfhOn < 0)
		gGfhOn = (ai.GetTunable("apex_gantry_first", TUNE_GANTRY_FIRST) > 0.f) ? 1 : 0;
	return gGfhOn > 0;
}

// a seat of the roster (or we) has a gantry ordered, framed or standing
bool TgAnyCommitted()
{
	if (gTgState > 0)
		return true;
	for (uint tacI = 0; tacI < gTgRoster.length(); ++tacI)
		if (ai.ReadTeamValue(gTgRoster[tacI], TV_TG_STATE, 0.f) > 0.5f)
			return true;
	return false;
}

// the cheapest gantry we can field, or -1
float TgGantBill()
{
	float tgbBest = -1.f;
	for (int tgbD = 1; tgbD <= Catalog::gDefCount; ++tgbD) {
		if (!Catalog::gAvailable[tgbD] || !IsGantryDef(tgbD))
			continue;
		const float tgbB = SuperBill(tgbD);
		if ((tgbBest < 0.f) || (tgbB < tgbBest))
			tgbBest = tgbB;
	}
	return tgbBest;
}

// The host's ready test: ProposeSuper's host purse (own income plus the payers') affords the bill inside
// apex_gantry_afford_s, as its own affordability cut does.
bool TgReadyNow()
{
	if (!GfhOn() || TgAnyCommitted() || !Factory::gHaveT2)
		return false;
	// review 140: the host's ProposeSuper offers no gantry on these, so ready would hold the team for nothing
	if ((SuperBudget() <= 0.f) || StrikeBuilding())
		return false;
	const float tgnBill = TgGantBill();
	if (tgnBill <= 0.f)
		return false;
	TrackIncome();
	const float tgnPurse = ((gIncEma > 0.f) ? gIncEma : Eco::MInc()) + TgPayersInc();
	const float tgnSec = ai.GetTunable("apex_gantry_afford_s", TUNE_GANTRY_AFFORD_S);
	return tgnBill < tgnPurse * ((tgnSec > 1.f) ? tgnSec : 100.f) * PlanMul(SC_GANTRY);
}

int gGfhSeat = -1;
int gGfhUsed = 0;   // frames held for gGfhSeat (review 140: held time, not wall time)
int gGfhPrevAt = -1;
int gGfhAt = -1;
bool gGfhHold = false;
bool gGfhWas = false;
int gGfhLogAt = 0;
int gGfhPushAt = 0;
string gGfhHeld = "";
bool GantFirstHold()
{
	if (gGfhAt == ai.frame)
		return gGfhHold;
	gGfhAt = ai.frame;
	string gfhWhy = "";
	bool gfhOn = false;
	if (!GfhOn() || !TeamGantActive())
		gfhWhy = "inactive";
	else if (TgAnyCommitted())
		gfhWhy = "ordered";
	else if (GtrAnyGaveUp(true))   // apex-patch (local) 209: a seat stopped retrying its gantry, the team-first rule opens at once
		gfhWhy = "gaveup";
	else if (ai.ReadTeamValue(gTgSeat, TV_TG_READY, 0.f) <= 0.5f)
		gfhWhy = "notready";
	else {
		if (gGfhSeat != gTgSeat) {
			gGfhSeat = gTgSeat;
			gGfhUsed = 0;
		} else if (gGfhWas && (gGfhPrevAt >= 0))
			gGfhUsed += ai.frame - gGfhPrevAt;
		const float gfhMax = ai.GetTunable("apex_gantry_first_max_s", TUNE_GANTRY_FIRST_MAX_S);
		if (gGfhUsed > int(gfhMax * float(SECOND)))
			gfhWhy = "lapsed";
		else
			gfhOn = true;
	}
	const int gfhAge = gGfhUsed / SECOND;
	if (gfhOn && (!gGfhWas || (ai.frame >= gGfhLogAt))) {
		gGfhLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: gant-first t=" + ai.teamId + " on host=t" + gTgSeat + " age=" + gfhAge
			+ " held=" + ((gGfhHeld.length() > 0) ? gGfhHeld : "none"));
		gGfhHeld = "";
	} else if (!gfhOn && gGfhWas) {
		AiLog(Factory::T() + "apex: gant-first t=" + ai.teamId + " off why=" + gfhWhy + " host=t" + gTgSeat
			+ " age=" + gfhAge + " held=" + ((gGfhHeld.length() > 0) ? gGfhHeld : "none"));
		gGfhHeld = "";
	}
	gGfhWas = gfhOn;
	gGfhPrevAt = ai.frame;
	gGfhHold = gfhOn;
	return gfhOn;
}

void GfhNoteHeld(const string &in what)
{
	if ((gGfhHeld.findFirst(what) < 0) && (gGfhHeld.length() < uint(300)))
		gGfhHeld += ((gGfhHeld.length() > 0) ? "," : "") + what;
}

// an advanced (T2/T3) production plant that is not a gantry
bool GfhAdvPlant(int d)
{
	if (!Catalog::ValidId(d) || Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0) || IsGantryDef(d))
		return false;
	return (Factory::userData[d].attr & (Factory::Attr::T2 | Factory::Attr::T3)) != 0;
}

//------------------------------------------------------------------------------
// apex-patch (local) 150: EVERY SEAT ITS OWN GANTRY (user 2026-12-19: "why are the other bots so slow to get t3 they can all
// afford them"). Only the team's host ever ordered one; every other seat's gantry deferred to the host's or priced under its
// own purse. Once the team gantry stands (or no host is elected, or the host's hold lapsed) a seat with a T2 plant and no
// gantry hoists its own, when its bank pays for it (or half of it while the bank is rich). Land seats price land gantries;
// a water gantry is a candidate only for a seat with a standing yard and a wet plant site.
//------------------------------------------------------------------------------
int gOt3At = 0;
int gOt3LogAt = 0;

bool OwnT3On()
{
	return ai.GetTunable("apex_own_t3", TUNE_OWN_T3) > 0.f;
}

// the team gantry stands, or there is no host, or its hold lapsed
bool OwnT3Open()
{
	if (!TeamGantActive())
		return true;
	if (GtrWindow() || GtrAnyGaveUp(false))   // apex-patch (local) 209: our order died and is tried again, or another seat stopped and the team-first rule opens
		return true;
	if (gTgState == 2)
		return true;
	for (uint ot3I = 0; ot3I < gTgRoster.length(); ++ot3I)
		if (ai.ReadTeamValue(gTgRoster[ot3I], TV_TG_STATE, 0.f) > 1.5f)
			return true;
	return (gGfhSeat == gTgSeat) && (gGfhUsed > int(ai.GetTunable("apex_gantry_first_max_s", TUNE_GANTRY_FIRST_MAX_S)
		* float(SECOND)));
}

bool OwnT3Eligible()
{
	if (!OwnT3On() || !Factory::gHaveT2 || !OwnT3Open())
		return false;
	int ot3D = -1;
	return TgOwnState(ot3D) == 0;
}

// a ship yard of ours stands
bool OwnT3SeatYard()
{
	for (uint ot3I = 0; ot3I < Factory::gFacUnits.length(); ++ot3I) {
		CCircuitUnit@ ot3F = Factory::gFacUnits[ot3I];
		if ((ot3F is null) || (ot3F.circuitDef is null))
			continue;
		const int ot3Fd = int(ot3F.circuitDef.id);
		if ((PlantClass(ot3Fd) == PC_WATER) && PlantMakesShips(ot3Fd))
			return true;
	}
	return false;
}

// the own-gantry path only: a water gantry is dropped when the seat can build a land one (unless it has a yard and a wet
// site); a seat with no land gantry needs only a standing ship yard
bool OwnT3WetBlocked(int ot3D, const array<int>@ ot3Builds)
{
	if (!OwnT3Eligible() || (PlantClass(ot3D) != PC_WATER))
		return false;
	bool ot3Land = false;
	for (uint ot3I = 0; (ot3Builds !is null) && (ot3I < ot3Builds.length()); ++ot3I)
		if (IsGantryDef(ot3Builds[ot3I]) && (PlantClass(ot3Builds[ot3I]) != PC_WATER))
			ot3Land = true;
	if (!OwnT3SeatYard())
		return true;
	return ot3Land && !OnMap(gWetPlantSite);
}

bool OwnT3Afford(float ot3Bill)
{
	return (Eco::MCur() >= ot3Bill) || (BankRich() && (Eco::MCur() >= 0.5f * ot3Bill));
}

// 150's hoist rests 2 minutes after each order. It also waited for the base to grow, so a dropped order was not repeated
// (2026-12-20: t0's was dropped at 23.1 min, and at 35 min it had none).
bool OwnT3Hoistable()
{
	return ai.frame >= gOt3At;
}

//------------------------------------------------------------------------------
// apex-patch (local) 177: OUR OWN GANTRY BEFORE BERTHAS AND MORE T2 PLANTS (user 2026-12-20: "why did catraxx decide to build
// 3x T2 labs before a gantry"). t5 could pay for its own from 16 min and ordered it at 24.3: ProposeSuper returned a Big
// Bertha over it every time (want_super.as), and 140's hold on second T2 plants had ended with the team's first gantry.
// Spec docs/superpowers/specs/2026-12-20-apex-own-gantry-first-design.md.
//------------------------------------------------------------------------------
int gOgfAt = -1;
bool gOgfWant = false;   // our own gantry is due: allowed, its hoist free, and we can pay for it
bool gOgfHold = false;   // ... and second advanced plants wait for it
bool gOgfWas = false;
int gOgfPrevAt = -1;
int gOgfUsed = 0;        // frames held
int gOgfLogAt = 0;

bool OwnGantPays()
{
	if ((EcoRoleGrowing() && !EcoSeatT3()) || (SuperBudget() <= 0.f) || StrikeBuilding())
		return false;   // ProposeSuper offers no gantry on these
	if (IsthYardHold())
		return false;   // review 177: decide.as drops the gantry until a sea seat's first yard is ordered
	// the cheapest we may build: a water gantry needs a yard of ours (review 177)
	const bool ogfYard = OwnT3SeatYard();
	float ogfBill = -1.f;
	for (int ogfD = 1; ogfD <= Catalog::gDefCount; ++ogfD) {
		if (!Catalog::gAvailable[ogfD] || !IsGantryDef(ogfD) || (!ogfYard && (PlantClass(ogfD) == PC_WATER)))
			continue;
		const float ogfB = SuperBill(ogfD);
		if ((ogfBill < 0.f) || (ogfB < ogfBill))
			ogfBill = ogfB;
	}
	if (ogfBill <= 0.f)
		return false;
	if (OwnT3Afford(ogfBill))
		return true;
	TrackIncome();
	const float ogfInc = (gIncEma > 0.f) ? gIncEma : Eco::MInc();
	const float ogfSec = ai.GetTunable("apex_gantry_afford_s", TUNE_GANTRY_AFFORD_S);
	return ogfBill < ogfInc * ((ogfSec > 1.f) ? ogfSec : 100.f) * PlanMul(SC_GANTRY);
}

void OgfRead()
{
	if (gOgfAt == ai.frame)
		return;
	gOgfAt = ai.frame;
	string ogfWhy = "";
	if ((ai.GetTunable("apex_own_gant_first", TUNE_OWN_GANT_FIRST) <= 0.f) || !OwnT3Eligible())
		ogfWhy = "closed";
	else if (!OwnT3Hoistable())
		ogfWhy = "rest";
	else if (!OwnGantPays())
		ogfWhy = "poor";
	gOgfWant = (ogfWhy == "");
	if (gTgState > 0)
		gOgfUsed = 0;   // one is ordered or stands: a later one gets its own time
	if (gOgfWant && gOgfWas && (gOgfPrevAt >= 0))
		gOgfUsed += ai.frame - gOgfPrevAt;
	if (gOgfWant && (gOgfUsed > int(ai.GetTunable("apex_gantry_first_max_s", TUNE_GANTRY_FIRST_MAX_S) * float(SECOND))))
		ogfWhy = "lapsed";
	if ((ogfWhy == "") && EcoRoleGrowing())   // apex-patch (local) 196: a growing eco seat's second advanced plants do not wait for it
		ogfWhy = "eco";
	gOgfHold = (ogfWhy == "");
	gOgfPrevAt = ai.frame;
	if (((gOgfHold != gOgfWas) || gOgfHold) && (ai.frame >= gOgfLogAt)) {
		gOgfLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: own-gant t=" + ai.teamId + (gOgfHold ? " on" : (" off why=" + ogfWhy))
			+ " age=" + (gOgfUsed / SECOND) + " held=" + ((gGfhHeld.length() > 0) ? gGfhHeld : "none"));
		gGfhHeld = "";
	}
	gOgfWas = gOgfHold;
}

bool OwnGantWanted()
{
	OgfRead();
	return gOgfWant;
}

// no second advanced plant: the team waits for its first gantry (140), or we for our own (177)
bool AdvPlantHold()
{
	if (GantFirstHold())
		return true;
	OgfRead();
	return gOgfHold;
}

// our advanced plants: standing, framed or ordered (a released order aside); at least 1 once we own one
int gGfhOwnAt = -1;
int gGfhOwn = 0;
int GfhOwnAdv()
{
	if (gGfhOwnAt == ai.frame)
		return gGfhOwn;
	gGfhOwnAt = ai.frame;
	gGfhOwn = 0;
	for (uint gfoI = 0; gfoI < ComLen(); ++gfoI)
		if (GfhAdvPlant(gComDef[gfoI]) && !ComAbandoned(gfoI))
			++gGfhOwn;
	if ((gGfhOwn == 0) && Factory::gHaveT2)
		gGfhOwn = 1;
	return gGfhOwn;
}

//------------------------------------------------------------------------------
// apex-patch (local) 142: THE TEAM GANTRY IS BUILT AT HOME, GUARDED AND CREWED (user 2026-12-19: "it needs to be a bit
// more protected, as it's being contested by enemy now"; spec docs/superpowers/specs/2026-12-19-apex-gantry-guard-crew-design.md). On Isthmus the
// host's frame went 1,400 toward the enemy of its army (lathe site 5408,6608, the C++ mover to 5472,6816, then the
// frame at 5856,7024) and nothing stood by it. Here: the site is bounded to the builder's own base (GgcGantSite,
// GgcMoveBound), the host's army and towers stand at the frame (military/gantguard.as, GgcTowerWant), the
// neighbour seats' constructors and the host's commander help build it (want_assist.as).
// ACCEPTED: the C++ factory-site mover and the engine's last placement move the frame after the script has asked, with
// no script step to bound; the ask is bounded and the guard covers the rest.
//------------------------------------------------------------------------------
// Our own gantry frame while it rises: framed in the ledger, not finished, the unit alive. Memoised for a second:
// the ledger runs to thousands of rows and the guard, the crew and every host election ask.
int gGgcRiseAt = -999999;
bool gGgcRise = false;
AIFloat3 gGgcRiseP;
int gGgcRiseId = -1;
bool OwnGantryRising(AIFloat3 &out ggcAt, Id &out ggcFrame)
{
	if (ai.frame - gGgcRiseAt >= SECOND) {
		gGgcRiseAt = ai.frame;
		gGgcRise = false;
		for (uint ggcI = 0; ggcI < ComLen(); ++ggcI) {
			if ((gComState[ggcI] != CS_FRAMED) || (int(gComId[ggcI]) < 0) || (SuperClassOf(gComDef[ggcI]) != SC_GANTRY))
				continue;
			CCircuitUnit@ ggcU = ai.GetTeamUnit(gComId[ggcI]);
			if (ggcU is null)
				continue;
			gGgcRise = true;
			gGgcRiseP = ggcU.GetPos(ai.frame);
			gGgcRiseId = int(gComId[ggcI]);
			break;
		}
	}
	if (!gGgcRise)
		return false;
	ggcAt = gGgcRiseP;
	ggcFrame = Id(gGgcRiseId);
	return true;
}

int gGgcSiteLogAt = 0;
int gGgcRefuseLogAt = 0;
void GgcSiteLog(const AIFloat3& in ggcAsked, const AIFloat3& in ggcChose, const string &in ggcWhy, bool ggcForce)
{
	if (!ggcForce && (ai.frame < gGgcSiteLogAt))
		return;
	gGgcSiteLogAt = ai.frame + 20 * SECOND;
	AiLog(Factory::T() + "apex: gant-site t=" + ai.teamId + " asked=" + int(ggcAsked.x) + "," + int(ggcAsked.z)
		+ " chose=" + int(ggcChose.x) + "," + int(ggcChose.z)
		+ " fwd=" + formatFloat(Military::ForwardFraction(ggcChose), "", 0, 2)
		+ " anchor=" + formatFloat(Base::gAnchorSet ? Military::ForwardFraction(Base::gAnchor) : -9.f, "", 0, 2)
		+ " why=" + ggcWhy);
}

// A gantry stands no further toward the enemy than its builder's own anchor: the lathe site when it does, else the
// rearward flank of the base. Before the anchor is set today's site stands (no gantry is affordable that early).
AIFloat3 GgcGantSite(CCircuitUnit@ ggcU, CCircuitDef@ ggcDef, const AIFloat3& in ggcAsk)
{
	if ((ai.GetTunable("apex_gant_site", TUNE_GANT_SITE) <= 0.f) || !Base::gAnchorSet || (ggcDef is null))
		return ggcAsk;
	AIFloat3 ggcChose = ggcAsk;
	string ggcWhy = "lathe";
	// apex-patch (local) 240: the forward limit is the anchor's, capped at the builder's home + apex_gant_home_fwd, so a
	// base that has grown forward does not carry its gantry with it (104450: t4's sites went from 1760,1710 to 3296,2400,
	// where frames were killed). Without a home position, or with the switch off, the limit is the anchor's alone.
	float ghLim = Military::ForwardFraction(Base::gAnchor);
	if (Builder::gHomeSet && (ai.GetTunable("apex_gant_home", TUNE_GANT_HOME) > 0.f)) {
		const float ghCap = Military::ForwardFraction(Builder::gHomePos) + ai.GetTunable("apex_gant_home_fwd", TUNE_GANT_HOME_FWD);
		if (ghCap < ghLim)
			ghLim = ghCap;
	}
	if (Military::ForwardFraction(ggcAsk) > ghLim) {
		CCircuitDef@ ggcMover = Catalog::Def(int(ggcU.circuitDef.id));
		AIFloat3 ggcHome = ProbedSite(ggcDef, ggcMover, InteriorSite(ggcU.GetPos(ai.frame), ggcMover));
		// 142 fixup: the builder may itself stand forward; recheck, and fall back to the base's own interior
		if (!OnMap(ggcHome) || (Military::ForwardFraction(ggcHome) > ghLim))   // apex-patch (local) 240: ghLim
			ggcHome = ProbedSite(ggcDef, ggcMover, InteriorSite(Builder::gHomePos, ggcMover));
		if (OnMap(ggcHome)) {
			ggcChose = ggcHome;
			ggcWhy = "interior";
		}
	}
	GgcSiteLog(ggcAsk, ggcChose, ggcWhy, false);
	return ggcChose;
}

// The script's own nudges (spots, live factories) may move the ask at most 200 toward the enemy.
AIFloat3 GgcMoveBound(const AIFloat3& in ggcAsked, const AIFloat3& in ggcMoved)
{
	if ((ai.GetTunable("apex_gant_site", TUNE_GANT_SITE) <= 0.f) || !Builder::gHomeSet)
		return ggcMoved;
	const AIFloat3 ggcFoe = Front::FoeAnchor();
	const float ggcL = OnMap(ggcFoe) ? ggcFoe.distance2D(Builder::gHomePos) : 0.f;
	if (ggcL < 1.f)
		return ggcMoved;
	const float ggcAhead = ((ggcMoved.x - ggcAsked.x) * (ggcFoe.x - Builder::gHomePos.x)
		+ (ggcMoved.z - ggcAsked.z) * (ggcFoe.z - Builder::gHomePos.z)) / ggcL;
	if (ggcAhead <= 200.f)
		return ggcMoved;
	if (ai.frame >= gGgcRefuseLogAt) {   // 142 fixup: its own 20 s gate, so a re-ask each election cannot flood the log
		gGgcRefuseLogAt = ai.frame + 20 * SECOND;
		GgcSiteLog(ggcAsked, ggcMoved, "move-refused", true);
	}
	return ggcAsked;
}

// The host's forced guard towers: up to apex_gant_guard_towers of the seat's best ground defence within 400 of the rising
// frame, on the enemy side, priced near 0 and posted (decide.as hoists it, why gantguard).
array<AIFloat3> gGgcTowAt;
array<int> gGgcTowFrame;
int gGgcTowTryAt = -999999;
const int GGC_TOW_PEND = 180 * SECOND;
Want@ GgcTowerWant(CCircuitUnit@ ggcU)
{
	Want@ ggcW = Want();
	if (!TeamGantIsHost() || (ai.GetTunable("apex_gant_guard", TUNE_GANT_GUARD) <= 0.f)
		|| (ai.frame - gGgcTowTryAt < 15 * SECOND) || ggcU.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return ggcW;
	gGgcTowTryAt = ai.frame;   // 142 fixup: every evaluation counts, so the cap-met steady state is throttled too
	const int ggcCap = int(ai.GetTunable("apex_gant_guard_towers", TUNE_GANT_GUARD_TOWERS));
	AIFloat3 ggcAt;
	Id ggcFr = Id(-1);
	if ((ggcCap <= 0) || !OwnGantryRising(ggcAt, ggcFr))
		return ggcW;
	CCircuitDef@ ggcDef = LwPick(ggcU);
	if (ggcDef is null)
		return ggcW;
	LwIds();
	array<AIFloat3> ggcStand;
	HfStanding(gLwAllId, ggcAt, 400.f, ggcStand);
	// an order counts for GGC_TOW_PEND, or until a tower stands near it
	for (int ggcI = int(gGgcTowAt.length()) - 1; ggcI >= 0; --ggcI) {
		bool ggcDrop = (ai.frame - gGgcTowFrame[uint(ggcI)] >= GGC_TOW_PEND);
		for (uint ggcK = 0; !ggcDrop && (ggcK < ggcStand.length()); ++ggcK)
			ggcDrop = (ggcStand[ggcK].distance2D(gGgcTowAt[uint(ggcI)]) <= 300.f);
		if (ggcDrop) {
			gGgcTowAt.removeAt(uint(ggcI));
			gGgcTowFrame.removeAt(uint(ggcI));
		}
	}
	int ggcPend = 0;
	for (uint ggcI = 0; ggcI < gGgcTowAt.length(); ++ggcI)
		if (gGgcTowAt[ggcI].distance2D(ggcAt) <= 400.f)
			++ggcPend;
	const int ggcHave = int(ggcStand.length()) + ggcPend;
	if (ggcHave >= ggcCap)
		return ggcW;
	AIFloat3 ggcDir(1.f, 0.f, 0.f);
	const AIFloat3 ggcFoe = Front::FoeAnchor();
	const float ggcL = OnMap(ggcFoe) ? ggcFoe.distance2D(ggcAt) : 0.f;
	if (ggcL >= 1.f) {
		ggcDir = ggcFoe - ggcAt;
		ggcDir.y = 0.f;
		ggcDir = ggcDir * (1.f / ggcL);
	}
	const AIFloat3 ggcSide(-ggcDir.z, 0.f, ggcDir.x);
	AIFloat3 ggcSite = ggcAt + ggcDir * 220.f + ggcSide * (((ggcHave % 2) == 0) ? 130.f : -130.f);
	ggcSite.y = 0.f;
	if (!OnMap(ggcSite))
		ggcSite = ggcAt;
	ggcW.kind = WK_PROTECT;
	ggcW.spotId = PROT_DEF;
	@ggcW.def = ggcDef;
	ggcW.pos = ggcSite;
	ggcW.posted = true;
	const int ggcUd = int(ggcU.circuitDef.id);
	const float ggcSpd = Catalog::gSpeed[ggcUd];
	ValueOf(int(ggcDef.id), 1.f, (ggcSpd > 1.f) ? (ggcU.GetPos(ai.frame).distance2D(ggcSite) / ggcSpd) : 30.f,
		Catalog::gBuildPower[ggcUd], ggcW, true);
	return ggcW;
}

// 142 fixup: Decide calls this when Execute has issued the guard tower, and only then does it count as pending.
void GgcTowerIssued(const AIFloat3& in ggcP, const CCircuitDef@ ggcDef)
{
	gGgcTowAt.insertLast(ggcP);
	gGgcTowFrame.insertLast(ai.frame);
	AiLog(Factory::T() + "apex: gant-guard t=" + ai.teamId + " tower def=" + ((ggcDef is null) ? "-" : ggcDef.GetName())
		+ " at=" + int(ggcP.x) + "," + int(ggcP.z) + " pending=" + gGgcTowAt.length());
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
