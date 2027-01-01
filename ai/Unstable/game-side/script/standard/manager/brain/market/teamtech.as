namespace Market {

// ONE SEAT TECHS FOR THE TEAM (TUNE_TEAM_TECH, his 10-15). One seat per team is
// elected once and takes its advanced lab at the normal time; its lab keeps
// turning out advanced constructors for the team's uncovered upgrade hands and
// gift.as hands them out. The other seats price their own first advanced lab
// down by the share of their upgrade hands the handouts cover, so they stay T1.
const string TV_TT_SEAT  = "ttseat";
const string TV_TT_WANT  = "ttwant";
const string TV_TT_LAB   = "ttlab";
const string TV_TT_READY = "ttready";
const string TV_TT_RATE  = "ttrate";
// THE TEAM PAYS FOR IT (his 10-29: "they can even pay the team which goes for the advanced lab to get there earlier"):
// while the tech seat's lab, or its constructors for the team, waits on metal, it publishes the shortfall and every
// other seat sends its income share of it out of its bank. The inflow counts in the seat's published rate and ready
// time, so the others see the shared lab as the fast path it is.
const string TV_TT_SHORT = "ttshort";
const string TV_TT_PAID  = "ttpaid";
const string TV_TT_INC   = "ttinc";
const string TV_TT_OWN   = "ttown";   // every seat's own advanced lab: 2 standing, 1 coming, 0 none
const string TV_TT_MADE  = "ttmade";  // advanced constructors the tech seat's lab has turned out
const string TV_TT_GOT   = "ttg";     // + ally id: constructors the tech seat has given that ally
const string TV_TT_ASK    = "ttask";    // constructors this seat has paid the tech seat for
const string TV_TT_ASKTO  = "ttaskto";  // the seat those were paid to
const string TV_TT_SERVED = "tts";      // + ally id: paid constructors the tech seat has handed that ally
int gTtAskPaid = 0;
int gTtAskSeat = -1;
int gTtAskOpen = 0;
int gTtAskOrdered = 0;
array<int> gTtAskServed;
int gTtMade = 0;
int gTtLabSince = -1;
int gTtGot = 0;
int gTtUseWant = 0;
float gTtGiftRate = 0.f;
float gTtPrepaid = 0.f;
int gTtPayOn = -1;
float gTtPaid = 0.f;
float gTtShort = 0.f;
float gTtPayRate = 0.f;
float TeamTechPayRate()
{
	return gTtPayRate;
}
float gTtInflow = 0.f;
float gTtExtraInc = 0.f;
array<float> gTtSeenPaid;

int gTtOn = -1;
int gTtAt = 0;
int gTtSeat = -1;
array<int> gTtRoster;
float gTtCover = 0.f;
float gTtUpShare = 0.f;
float gTtOwed = 0.f;
int gTtOwnAdv = 0;
int gTtLabState = 0;
float gTtTown = 0.f;
float gTtReadyS = 0.f;
float gTtRateA = 0.f;
// stats, reset each minute
int gTtStatAt = 0;
int gTtDiscN = 0;
float gTtDiscSum = 0.f;
int gTtAnyway = 0;
int gTtBuilt = 0;
int gTtGiven = 0;
int gTtLastMine = -1;
int gTtGivenTick = 0;
array<int> gTtGivenTo;
array<int> gTtGivenAt;

bool TeamTechOn()
{
	if (gTtOn < 0)
		gTtOn = (ai.GetTunable("apex_team_tech", TUNE_TEAM_TECH) > 0.f) ? 1 : 0;
	return gTtOn > 0;
}

bool TeamTechActive()
{
	return TeamTechOn() && (gTtSeat >= 0) && (gTtRoster.length() >= 3);
}

// Test mode (apex_team_tech=2): one seat of the team goes up; the others are offered no advanced plant, weigh army
// at 10 where the tech seat weighs it at 3, and get their advanced constructors from it.
bool TtOnly()
{
	return TeamTechActive() && (ai.GetTunable("apex_team_tech", TUNE_TEAM_TECH) >= 2.f);
}

bool TtBarred(int d)
{
	return TtOnly() && (gTtSeat != ai.teamId) && TtAdvPlant(d)
		&& (Military::FoeTierAbove(1) <= 0.f)
		&& ((gTtLabState < 2) || (Brain::ShareOf(Brain::ARMY) < Brain::TargetShare(Brain::ARMY)));
}

bool TeamTechIsSeat()
{
	return TeamTechActive() && (gTtSeat == ai.teamId);
}

int TeamTechSeat()
{
	return TeamTechActive() ? gTtSeat : -1;
}

bool TtAlive(int id)
{
	return (float(ai.frame) - ai.ReadTeamValue(id, Military::TV_GAT, -1000000.f) <= 10 * SECOND)
		&& (ai.ReadTeamValue(id, "seatout", 0.f) <= 0.f);
}

const array<int>@ TeamTechRoster()
{
	return gTtRoster;
}

// Uncovered upgrade hands a seat published: what it wants less what it holds.
// While the tech seat's economy grows, each ally is owed its first advanced constructor and no more, and the seat holds
// two back: seven allies' full upgrade crews were 34 constructors, and its lab made little else from minute 7 to 15
// while its fusions waited (Isthmus 8v8, 12-30)
const string TV_TT_GROW = "ttgrow";
// Its first two reactors and the advanced one stand, read as energy: two of the smallest generator its advanced hands
// build and one of the largest. Let go at the second fusion, ten constructors went out in 72 s while the advanced
// reactor waited (Isthmus 8v8, 12-30)
bool TtFusionsStand()
{
	const int lab = TtCheapLab();
	const int con = (lab >= 0) ? TtConOf(lab) : -1;
	if (con < 0)
		return true;
	const array<int>@ bl = Catalog::gBuildsList[con];
	float least = 0.f, most = 0.f, have = 0.f;
	for (uint q = 0; q < bl.length(); ++q) {
		const int d = bl[q];
		if (Catalog::gMobile[d] || (Catalog::gMakeE[d] <= 0.f) || !Catalog::gAvailable[d])
			continue;
		have += Catalog::gMakeE[d] * float(gOwnCount[d]);
		if ((least <= 0.f) || (Catalog::gMakeE[d] < least))
			least = Catalog::gMakeE[d];
		if (Catalog::gMakeE[d] > most)
			most = Catalog::gMakeE[d];
	}
	return (least <= 0.f) || (have >= 2.f * least + most);
}
bool TtSeatGrowing()
{
	return (gTtSeat >= 0) && (ai.ReadTeamValue(gTtSeat, TV_TT_GROW, 0.f) > 0.5f);
}
int TtSeatKeeps()
{
	return 2;
}

float TtUncovered(int id)
{
	if (TtSeatGrowing())
		return ((ai.ReadTeamValue(id, TV_TT_WANT, 0.f) >= 1.f) && (ai.ReadTeamValue(id, Military::TV_T2CON, 0.f) < 1.f)) ? 1.f : 0.f;
	const float w = ai.ReadTeamValue(id, TV_TT_WANT, 0.f);
	const float h = ai.ReadTeamValue(id, Military::TV_T2CON, 0.f);
	return (w > h) ? (w - h) : 0.f;
}

void TtSlot(int id)
{
	while (int(gTtGivenTo.length()) <= id) {
		gTtGivenTo.insertLast(0);
		gTtGivenAt.insertLast(-1000000);
	}
}

void TtElect()
{
	gTtRoster.resize(0);
	array<Id>@ mates = ai.GetTeamIds();
	if (mates is null)
		return;
	array<float> hx, hz;
	for (uint i = 0; i < mates.length(); ++i) {
		const int id = int(mates[i]);
		if (!TtAlive(id))
			continue;
		const float x = ai.ReadTeamValue(id, "homex", -1.f);
		const float z = ai.ReadTeamValue(id, "homez", -1.f);
		if ((x < 0.f) || (z < 0.f))
			continue;
		gTtRoster.insertLast(id);
		hx.insertLast(x);
		hz.insertLast(z);
	}
	if (gTtRoster.length() < 3)
		return;
	int eco = -1;
	int claim = -1;
	for (uint i = 0; i < gTtRoster.length(); ++i) {
		const int id = gTtRoster[i];
		if ((eco < 0) && (ai.ReadTeamValue(id, Military::TV_ECOSEAT, 0.f) > 0.5f))
			eco = id;
		if ((claim < 0) && (ai.ReadTeamValue(id, TV_TT_SEAT, 0.f) > 0.5f))
			claim = id;
	}
	if ((gTtSeat >= 0) && TtAlive(gTtSeat)) {
		if (ai.ReadTeamValue(gTtSeat, TV_TT_OWN, 0.f) >= 0.5f)
			return;
		// THE FIRST ADVANCED LAB COMMITTED IS THE TEAM'S (10-29 pay test: in 3 of 12 setups the elected seat never
		// ordered one while two others built their own): a seat with one standing or coming takes the role from a
		// seat with none, standing before coming, then the lowest id.
		int lead = -1;
		float leadSt = 0.f;
		for (uint i = 0; i < gTtRoster.length(); ++i) {
			const float s = ai.ReadTeamValue(gTtRoster[i], TV_TT_OWN, 0.f);
			if (s > leadSt + 0.5f) {
				lead = gTtRoster[i];
				leadSt = s;
			}
		}
		// ...but from the eco seat only one that stands: a front seat's fresh frame took the role at minute 3.9 and stood at
		// 8.0, and the eco seat, its own lab dropped for it, waited for its first advanced hand till then (Isthmus 01-01)
		if ((lead >= 0) && ((eco < 0) || (lead == eco) || (leadSt > 1.5f))) {
			gTtSeat = lead;
			return;
		}
		// The eco seat already makes only constructors; it takes the role while no lab is committed.
		if ((eco >= 0) && (eco != gTtSeat))
			gTtSeat = eco;
		return;
	}
	gTtSeat = -1;
	if (claim >= 0) {
		gTtSeat = claim;
		return;
	}
	if (eco >= 0) {
		gTtSeat = eco;
		return;
	}
	if ((gTtRoster.length() < mates.length()) && (ai.frame < 30 * SECOND))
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
	uint best = 0;
	float bestD = -1.f;
	for (uint i = 0; i < hx.length(); ++i) {
		const float d = (hx[i] - ex) * (hx[i] - ex) + (hz[i] - ez) * (hz[i] - ez);
		if ((i == 0) || (sh[i] > sh[best]) || ((sh[i] == sh[best]) && (d > bestD))) {
			best = i;
			bestD = d;
		}
	}
	gTtSeat = gTtRoster[best];
	AiLog(Factory::T() + "apex: teamtech-elect t=" + ai.teamId + " seat=t" + gTtSeat
		+ " seats=" + gTtRoster.length() + " shelter=" + int(sh[best]));
}

bool TtAdvPlant(int d)
{
	return Catalog::ValidId(d) && !Catalog::gMobile[d] && (Catalog::gBuildsList[d].length() > 0)
		&& ((Factory::userData[d].attr & (Factory::Attr::T2 | Factory::Attr::T3)) != 0);
}

// The cheapest advanced constructor a plant turns out, or -1.
int TtConOf(int lab)
{
	int con = -1;
	const array<int>@ bl = Catalog::gBuildsList[lab];
	for (uint q = 0; q < bl.length(); ++q) {
		const int c = bl[q];
		if (!Catalog::gMobile[c] || !Catalog::gBuilder[c] || !ReachesCeiling(c)
				|| Catalog::Def(c).IsRoleAny(Unit::Role::COMM.mask))
			continue;
		if ((con < 0) || (Catalog::gCostM[c] < Catalog::gCostM[con]))
			con = c;
	}
	return con;
}

float TtFeedSec(float costM)
{
	const float inc = Eco::MInc() + gTtExtraInc;
	const float s = (costM - 0.5f * Eco::MCur()) / ((inc > 0.1f) ? inc : 0.1f);
	return (s > 0.f) ? s : 0.f;
}

float TtLabSec(int lab, float prog)
{
	const float left = 1.f - prog;
	const float b = Catalog::BuildSecondsAt(lab, EffBP(0.f)) * left;
	const float f = TtFeedSec(Catalog::gCostM[lab] * left);
	return (b > f) ? b : f;
}

float TeamTechInflow()
{
	return TeamTechIsSeat() ? gTtInflow : 0.f;
}

// The lab's real lathe: its own arm plus the nano ring reaching it (Brain::LineBuildPower), once it stands.
float TtLabBP(int lab)
{
	for (uint i = 0; i < Factory::gFacUnits.length(); ++i) {
		CCircuitUnit@ f = Factory::gFacUnits[i];
		if ((f !is null) && (f.circuitDef !is null) && (int(f.circuitDef.id) == lab))
			return Brain::LineBuildPower(f);
	}
	return Catalog::gBuildPower[lab];
}

float TtConSec(int con, int lab, float bp = -1.f)
{
	const float b = Catalog::BuildSecondsAt(con, (bp > 0.f) ? bp : Catalog::gBuildPower[lab]);
	const float inc = Eco::MInc() + gTtExtraInc;
	const float f = Catalog::gCostM[con] / ((inc > 0.1f) ? inc : 0.1f);
	return (b > f) ? b : f;
}

// Our advanced plants in the ledger: 2 one stands, 1 one is coming, 0 none.
int TtOwnLab(float &out prog, int &out lab)
{
	prog = 0.f;
	lab = -1;
	int st = 0;
	int n = 0;
	for (uint ci = 0; ci < ComLen(); ++ci) {
		const int d = gComDef[ci];
		if (!TtAdvPlant(d) || (TtConOf(d) < 0))
			continue;
		if ((gComState[ci] == CS_ORDERED) && (gComTask[ci] !is null)
				&& (Requests::Workers(gComTask[ci]) == 0))
			continue;
		++n;
		if (gComState[ci] == CS_FINISHED) {
			if (st < 2)
				lab = d;
			st = 2;
		} else if (st < 2) {
			const float p = ComProgress(ci);
			if ((st == 0) || (p > prog)) {
				prog = p;
				lab = d;
			}
			st = 1;
		}
	}
	gTtOwnAdv = n;
	return st;
}

// The cheapest advanced lab we could build that turns out an advanced constructor, or -1.
int gTtCheapAt = -1;
int gTtCheap = -1;
int TtCheapLab()
{
	if (gTtCheapAt == ai.frame)
		return gTtCheap;
	gTtCheapAt = ai.frame;
	int lab = -1;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || !TtAdvPlant(d)
				|| ((Factory::userData[d].attr & Factory::Attr::T2) == 0) || !CanBuildEver(d))
			continue;
		if (((lab < 0) || (Catalog::gCostM[d] < Catalog::gCostM[lab])) && (TtConOf(d) >= 0))
			lab = d;
	}
	gTtCheap = lab;
	return lab;
}

// What our own first advanced lab would take to deliver one advanced hand.
// ...and the hands this seat is short of, all of them, from its own lab: the window the shared lab is compared over
// (labtest 10-29: against the first hand alone, 36-91 s in a rich game, the shared lab covered 5-7% and every seat
// built its own).
float TtOwnAllSec(int hands)
{
	const int lab = TtCheapLab();
	if (lab < 0)
		return 0.f;
	return TtLabSec(lab, 0.f) + float((hands > 1) ? hands : 1) * TtConSec(TtConOf(lab), lab);
}

// The constructors the team is owed, as metal per second over the time the team's own labs would take to make
// them: what the tech seat's lab line must be able to absorb, so its turrets are priced for the team.
float TeamTechLineNeed(CCircuitUnit@ f)
{
	if (!TeamTechIsSeat() || (gTtOwed <= 0.f) || (f is null) || (f.circuitDef is null))
		return 0.f;
	const int lab = int(f.circuitDef.id);
	if (!TtAdvPlant(lab))
		return 0.f;
	const int con = TtConOf(lab);
	if (con < 0)
		return 0.f;
	const float horizon = TtOwnAllSec(int(gTtOwed + 0.5f));
	return gTtOwed * Catalog::gCostM[con] / ((horizon > 30.f) ? horizon : 30.f);
}

float TtOwnPathSec()
{
	const int lab = TtCheapLab();
	if (lab < 0)
		return 0.f;
	return TtLabSec(lab, 0.f) + TtConSec(TtConOf(lab), lab);
}

// What a seat asks the team lab for: the hands that clear its upgrade backlog by the time its own lab would
// deliver a first one. Its whole upgrade crew read as 70-89 constructors owed in an 8v8 and cover near zero.
int TtUseWant(int want)
{
	if (want <= 1)
		return want;
	const float readyF = ai.ReadTeamValue(gTtSeat, TV_TT_READY, float(ai.frame));
	const float ready = (readyF > float(ai.frame)) ? ((readyF - float(ai.frame)) / float(SECOND)) : 0.f;
	const float win = TtOwnPathSec() - ready;
	if (win <= 0.f)
		return 1;
	const int n = int(ceil(float(gUpHandsB) * gUpHandsT / win));
	return (n < 1) ? 1 : ((n > want) ? want : n);
}

// Every mobile builder's lathe: what can be put on the lab beside its own arm and ring.
float TtHandsBP()
{
	float bp = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int c = own[i];
		if ((gOwnCount[uint(c)] > 0) && Catalog::gMobile[c] && Catalog::gBuilder[c])
			bp += float(gOwnCount[uint(c)]) * Catalog::gBuildPower[c];
	}
	return bp;
}

void TeamTechTick()
{
	if (!TeamTechOn() || (ai.frame < gTtAt))
		return;
	gTtAt = ai.frame + 5 * SECOND;
	const int advBefore = gTtOwnAdv;
	const float coverBefore = gTtCover;
	TtElect();
	const bool me = TeamTechIsSeat();
	const int full = UpgradeHandsWant();
	const int want = (me || !TeamTechActive()) ? full : TtUseWant(full);
	gTtUseWant = want;
	ai.PublishTeamValue(TV_TT_WANT, float(want));
	ai.PublishTeamValue(TV_TT_SEAT, me ? 1.f : 0.f);
	float prog = 0.f;
	int lab = -1;
	const int st = TtOwnLab(prog, lab);
	if (!me && (coverBefore > 0.f) && (gTtOwnAdv > advBefore))
		gTtAnyway += gTtOwnAdv - advBefore;
	ai.PublishTeamValue(TV_TT_INC, Eco::MInc());
	ai.PublishTeamValue(TV_TT_OWN, float(st));
	gTtExtraInc = 0.f;
	gTtShort = 0.f;
	gTtPayRate = 0.f;
	if (gTtPayOn < 0)
		gTtPayOn = (ai.GetTunable("apex_team_pay", TUNE_TEAM_PAY) > 0.f) ? 1 : 0;
	if (gTtPayOn == 0) {
	} else if (me) {
		float got = 0.f;
		for (uint i = 0; i < gTtRoster.length(); ++i) {
			const int id = gTtRoster[i];
			if (id == ai.teamId)
				continue;
			while (int(gTtSeenPaid.length()) <= id)
				gTtSeenPaid.insertLast(0.f);
			const float p = ai.ReadTeamValue(id, TV_TT_PAID, 0.f);
			if (p > gTtSeenPaid[id])
				got += p - gTtSeenPaid[id];
			gTtSeenPaid[id] = p;
		}
		gTtInflow += 0.3f * (got / 5.f - gTtInflow);
		gTtExtraInc = gTtInflow;
		// The lab takes what its arm, its ring and every hand we can put on it lathe; one line's drain left the
		// team paying 20-30 m/s while a single payer banked thousands.
		float drain = 0.f;
		const float hands = TtHandsBP();
		if ((st == 1) && (lab > 0)) {
			const float eff = EffBP(0.f);
			const float bs = Catalog::BuildSecondsAt(lab, (hands > eff) ? hands : eff);
			drain = Catalog::gCostM[lab] / ((bs > 1.f) ? bs : 1.f);
		} else if ((st == 2) && (lab > 0) && (TtConOf(lab) >= 0)) {
			float owed = 0.f;
			for (uint i = 0; i < gTtRoster.length(); ++i)
				if (gTtRoster[i] != ai.teamId)
					owed += TtUncovered(gTtRoster[i]);
			if (owed > 0.5f) {
				const int con = TtConOf(lab);
				const float bs = Catalog::BuildSecondsAt(con, TtLabBP(lab) + hands);
				drain = Catalog::gCostM[con] / ((bs > 1.f) ? bs : 1.f);
			}
		}
		const float gap = Eco::MPull() - Eco::MInc();
		if ((gap > 0.f) && (Eco::MCur() < 5.f * gap))
			gTtShort = (gap < drain) ? gap : drain;
		ai.PublishTeamValue(TV_TT_SHORT, gTtShort);
	} else if (TeamTechActive()) {
		const float short = ai.ReadTeamValue(gTtSeat, TV_TT_SHORT, 0.f);
		if (short > 0.f) {
			float all = 0.f;
			for (uint i = 0; i < gTtRoster.length(); ++i)
				if (gTtRoster[i] != gTtSeat)
					all += ai.ReadTeamValue(gTtRoster[i], TV_TT_INC, 0.f);
			const float mine = Eco::MInc();
			float amt = (all > 0.f) ? (short * 5.f * mine / all) : 0.f;
			gTtPayRate = amt / 5.f;
			if (amt > Eco::MCur())
				amt = Eco::MCur();
			if (amt >= 1.f) {
				ai.SendResources(amt, 0.f, gTtSeat);
				gTtPaid += amt;
			}
		}
		ai.PublishTeamValue(TV_TT_PAID, gTtPaid);
	}
	gTtOwed = 0.f;
	ai.PublishTeamValue(TV_TT_GROW, (TeamTechIsSeat() && !TtFusionsStand()) ? 1.f : 0.f);
	gTtCover = 0.f;
	gTtLabState = 0;
	gTtTown = 0.f;
	gTtReadyS = 0.f;
	gTtRateA = 0.f;
	gTtGiftRate = 0.f;
	gTtPrepaid = 0.f;
	gTtGot = 0;
	gTtAskOpen = 0;
	if (me) {
		gTtLabState = st;
		if (st < 2)
			gTtLabSince = -1;
		else if (gTtLabSince < 0)
			gTtLabSince = ai.frame;
		ai.PublishTeamValue(TV_TT_LAB, float(st));
		float rate = 0.f;
		float ready = float(ai.frame);
		if ((st > 0) && (lab > 0)) {
			const int con = TtConOf(lab);
			const float cs = TtConSec(con, lab, (st == 2) ? TtLabBP(lab) : -1.f);
			rate = (cs > 0.f) ? (1.f / cs) : 0.f;
			if (st == 1)
				ready += float(SECOND) * (TtLabSec(lab, prog) + cs);
		}
		ai.PublishTeamValue(TV_TT_RATE, rate);
		ai.PublishTeamValue(TV_TT_READY, ready);
		int givenAll = 0;
		for (uint i = 0; i < gTtRoster.length(); ++i) {
			const int id = gTtRoster[i];
			if (id == ai.teamId)
				continue;
			gTtOwed += TtUncovered(id);
			TtSlot(id);
			givenAll += gTtGivenTo[id];
			ai.PublishTeamValue(TV_TT_GOT + id, float(gTtGivenTo[id]));
			gTtAskOpen += TtAskOpenOf(id);
			ai.PublishTeamValue(TV_TT_SERVED + id, float(gTtAskServed[id]));
		}
		const int mine = CeilingConsAny();
		if (gTtLastMine >= 0) {
			const int add = mine - gTtLastMine + gTtGivenTick;
			if (add > 0) {
				gTtBuilt += add;
				gTtMade += add;
			}
		}
		gTtLastMine = mine;
		gTtGivenTick = 0;
		ai.PublishTeamValue(TV_TT_MADE, float(gTtMade));
		if ((gTtLabSince >= 0) && (ai.frame > gTtLabSince))
			gTtGiftRate = float(givenAll) * float(SECOND) / float(ai.frame - gTtLabSince);
		return;
	}
	if (!TeamTechActive())
		return;
	gTtLabState = int(ai.ReadTeamValue(gTtSeat, TV_TT_LAB, 0.f) + 0.5f);
	if (gTtLabState < 2)
		gTtLabSince = -1;
	else if (gTtLabSince < 0)
		gTtLabSince = ai.frame;
	// Hands paid for and not yet handed over.
	gTtGot = int(ai.ReadTeamValue(gTtSeat, TV_TT_GOT + ai.teamId, 0.f) + 0.5f);
	const int ownLab = TtCheapLab();
	const int ownCon = (ownLab >= 0) ? TtConOf(ownLab) : -1;
	if (gTtAskSeat != gTtSeat) {
		gTtAskSeat = gTtSeat;
		gTtAskPaid = 0;
	}
	if ((gTtPayOn != 0) && (gTtLabState > 0) && (ownCon >= 0) && (Catalog::gCostM[ownCon] > 1.f)) {
		const int served = int(ai.ReadTeamValue(gTtSeat, TV_TT_SERVED + ai.teamId, 0.f) + 0.5f);
		const float cost = Catalog::gCostM[ownCon];
		if ((gTtAskPaid - served < 1) && (CeilingConsAny() < (TtSeatGrowing() ? AiMin(float(want), 1.f) : float(want))) && (Eco::MCur() >= cost)) {
			ai.SendResources(cost, 0.f, gTtSeat);
			gTtPaid += cost;
			++gTtAskPaid;
			AiLog(Factory::T() + "apex: ttask t=" + ai.teamId + " -> t" + gTtSeat + " paid=" + int(cost)
				+ " asks=" + gTtAskPaid + " served=" + served + " have=" + CeilingConsAny() + " want=" + want
				+ " lab=" + gTtLabState);
		}
	}
	ai.PublishTeamValue(TV_TT_ASK, float(gTtAskPaid));
	ai.PublishTeamValue(TV_TT_ASKTO, float(gTtSeat));
	if ((ownCon >= 0) && (Catalog::gCostM[ownCon] > 1.f)) {
		const float pre = gTtPaid / Catalog::gCostM[ownCon] - float(gTtGot);
		gTtPrepaid = (pre > 0.f) ? pre : 0.f;
	}
	// A standing lab's life in seconds, never under one tick.
	const float stood = (gTtLabSince >= 0) ? (float(ai.frame - gTtLabSince) / float(SECOND) + 5.f) : 0.f;
	if (stood > 0.f)
		gTtGiftRate = float(gTtGot) / stood;
	if ((gTtLabState <= 0) || (want <= 0))
		return;
	{
		const float up = UpDemand();
		const float cv = ConvUpDemand();
		float outclass = 0.f;
		const float theirs = ai.GetEnemyMaxMobileCostM();
		const float ours = OwnedBestMobileCostM();
		if ((ours > 0.f) && (theirs > ours))
			outclass = theirs / ours - 1.f;
		const float all = up + cv + outclass;
		gTtUpShare = (all > 0.f) ? (up / all) : 0.f;
	}
	const int have = CeilingConsAny();
	if (have >= want) {
		gTtCover = 1.f;
		return;
	}
	const float d = float(want - have);
	float dAll = d;
	for (uint i = 0; i < gTtRoster.length(); ++i) {
		const int id = gTtRoster[i];
		if ((id != ai.teamId) && (id != gTtSeat))
			dAll += TtUncovered(id);
	}
	// THE RATE IS WHAT ARRIVED, not what the lab could make: the nominal rate read 2-3x the hands really given
	// (0.21-0.35/s against 0.08-0.12/s) and 0.075/s while none were. Before our first, our share of what the
	// standing lab has made, with one constructor at the nominal time as the prior; no lab standing, nothing.
	if (gTtGot > 0) {
		gTtRateA = gTtGiftRate;
	} else if (stood > 0.f) {
		const float nominal = ai.ReadTeamValue(gTtSeat, TV_TT_RATE, 0.f);
		if (nominal > 0.f) {
			const float made = ai.ReadTeamValue(gTtSeat, TV_TT_MADE, 0.f);
			gTtRateA = (made + 1.f) / (stood + 1.f / nominal) * d / (dAll + TtUncovered(gTtSeat));
		}
	}
	const float readyF = ai.ReadTeamValue(gTtSeat, TV_TT_READY, float(ai.frame));
	gTtReadyS = (readyF > float(ai.frame)) ? ((readyF - float(ai.frame)) / float(SECOND)) : 0.f;
	gTtTown = TtOwnAllSec(int(d + 0.5f));
	const float span = gTtTown - gTtReadyS;
	float served = ((span > 0.f) ? (gTtRateA * span) : 0.f) + gTtPrepaid;
	if (served > d)
		served = d;
	gTtCover = (float(have) + served) / float(want);
}

// The price multiplier on a seat's own first advanced lab: the handouts cover
// gTtCover of its upgrade hands, and upgrades are gTtUpShare of what the lab is for.
float TeamTechMul(int d, bool count)
{
	if ((gTtOwnAdv > 0) || !TtAdvPlant(d) || (TtConOf(d) < 0))
		return 1.f;
	// A team lab standing or coming supplies the constructors: a seat asks it for them, and its own lab is then
	// worth only the advanced army it would field (the plant kind's production half).
	if (TeamTechActive() && !TeamTechIsSeat() && (gTtLabState > 0)) {
		if (count) {
			++gTtDiscN;
		}
		return 0.f;
	}
	if (gTtCover <= 0.f)
		return 1.f;
	float m = 1.f - gTtCover * gTtUpShare;
	if (m < 0.f)
		m = 0.f;
	if (count) {
		++gTtDiscN;
		gTtDiscSum += m;
	}
	return m;
}

// The tech seat's extra advanced hands: the allies' uncovered upgrade hands.
float TeamTechOwed()
{
	return TeamTechIsSeat() ? gTtOwed : 0.f;
}

int TtAskOpenOf(int id)
{
	while (int(gTtAskServed.length()) <= id)
		gTtAskServed.insertLast(0);
	if (ai.ReadTeamValue(id, TV_TT_ASKTO, -1.f) != float(ai.teamId))
		return 0;
	const int n = int(ai.ReadTeamValue(id, TV_TT_ASK, 0.f) + 0.5f) - gTtAskServed[id];
	return (n > 0) ? n : 0;
}

// The asker served the fewest so far: on a tie the first in the roster took every constructor (t7 got twelve
// while five paid asks waited).
int TtAskPick()
{
	int pick = -1;
	int least = 0;
	for (uint i = 0; i < gTtRoster.length(); ++i) {
		const int id = gTtRoster[i];
		if ((id == ai.teamId) || (TtAskOpenOf(id) <= 0))
			continue;
		if ((pick < 0) || (gTtAskServed[id] < least)) {
			least = gTtAskServed[id];
			pick = id;
		}
	}
	return pick;
}

// A PAID ASK IS BUILT FIRST: the tech seat's lab makes a constructor for each one it cannot serve from the hands it
// holds past its first, ahead of the ranking.
CCircuitDef@ TeamTechAskOrder(CCircuitUnit@ fac)
{
	if ((fac is null) || !TeamTechIsSeat() || (gTtAskOpen <= 0))
		return null;
	const int f = int(fac.circuitDef.id);
	if (!TtAdvPlant(f))
		return null;
	const int con = TtConOf(f);
	if (con < 0)
		return null;
	const int spare = CeilingConsAny() - TtSeatKeeps();
	if (gTtAskOpen <= ((spare > 0) ? spare : 0) + CeilingConsInFlight())
		return null;
	++gTtAskOrdered;
	return Catalog::Def(con);
}

void TeamTechNoteGift(int to)
{
	if (TtAskOpenOf(to) > 0)
		++gTtAskServed[to];
	TtSlot(to);
	++gTtGivenTo[to];
	gTtGivenAt[to] = ai.frame;
	++gTtGiven;
	++gTtGivenTick;
}

void TeamTechStat()
{
	if (!TeamTechOn() || (ai.frame < gTtStatAt))
		return;
	gTtStatAt = ai.frame + 60 * SECOND;
	string allies = "";
	for (uint i = 0; i < gTtRoster.length(); ++i) {
		const int id = gTtRoster[i];
		if (id == gTtSeat)
			continue;
		TtSlot(id);
		allies += " t" + id + "=" + int(ai.ReadTeamValue(id, TV_TT_WANT, 0.f))
			+ "/" + int(ai.ReadTeamValue(id, Military::TV_T2CON, 0.f))
			+ "/" + gTtGivenTo[id];
	}
	AiLog(Factory::T() + "apex: teamtech-stat t=" + ai.teamId + " active=" + (TeamTechActive() ? 1 : 0)
		+ " seats=" + gTtRoster.length() + " seat=t" + gTtSeat + " me=" + (TeamTechIsSeat() ? 1 : 0)
		+ " lab=" + gTtLabState
		+ " | built=" + gTtBuilt + " given=" + gTtGiven + " owed=" + int(gTtOwed)
		+ " | want/have/got" + (allies.isEmpty() ? " -" : allies)
		+ " | own want=" + UpgradeHandsWant() + " have=" + CeilingConsAny()
		+ " cover=" + formatFloat(gTtCover, "", 0, 2) + " upShare=" + formatFloat(gTtUpShare, "", 0, 2)
		+ " ready=" + int(gTtReadyS) + "s ownPath=" + int(gTtTown) + "s rate=" + formatFloat(gTtRateA, "", 0, 3)
		+ " disc=" + gTtDiscN + " mul=" + formatFloat((gTtDiscN > 0) ? (gTtDiscSum / float(gTtDiscN)) : 1.f, "", 0, 2)
		+ " ownAdv=" + gTtOwnAdv + " anyway=" + gTtAnyway
		+ " | pay short=" + formatFloat(gTtShort, "", 0, 1) + " inflow=" + formatFloat(gTtInflow, "", 0, 1)
		+ " paid=" + int(gTtPaid)
		+ " | useWant=" + gTtUseWant + " got=" + gTtGot + " giftRate=" + formatFloat(gTtGiftRate, "", 0, 3)
		+ " prepaid=" + formatFloat(gTtPrepaid, "", 0, 2) + " made=" + gTtMade
		+ " | ask paid=" + gTtAskPaid + " open=" + gTtAskOpen + " ordered=" + gTtAskOrdered);
	gTtDiscN = 0;
	gTtDiscSum = 0.f;
	gTtAnyway = 0;
	gTtBuilt = 0;
	gTtGiven = 0;
}

// A HANDED-OVER CONSTRUCTOR WALKS HOME FIRST. Elected where it was handed over, three seats' constructors chased
// the same four extractors beside the giver's base, and four of seven seats held no advanced extractor at minute 10.
array<int> gGiftWalkTill(32001, -1);
int gGiftWalkN = 0;
int gGiftWalkDone = 0;

void GiftWalkNote(CCircuitUnit@ u)
{
	if ((u is null) || !Builder::gHomeSet || !u.circuitDef.IsMobile() || !u.circuitDef.IsBuilder())
		return;
	const int id = int(u.id);
	if ((id < 0) || (id >= int(gGiftWalkTill.length())))
		return;
	array<Id>@ mates = ai.GetTeamIds();
	if (mates is null)
		return;
	for (uint i = 0; i < mates.length(); ++i) {
		const int from = int(mates[i]);
		if ((from == ai.teamId) || (int(ai.ReadTeamValue(from, "cgift", -1.f) + 0.5f) != id))
			continue;
		const int d = int(u.circuitDef.id);
		const float spd = (Catalog::gSpeed[d] > 1.f) ? Catalog::gSpeed[d] : 1.f;
		const float walk = u.GetPos(ai.frame).distance2D(Builder::gHomePos) / spd;
		gGiftWalkTill[id] = ai.frame + int((2.f * walk + 10.f) * SECOND);
		++gGiftWalkN;
		AiLog(Factory::T() + "apex: giftwalk start " + u.circuitDef.GetName() + " #" + id + " from=t" + from
			+ " walk=" + int(walk) + "s");
		return;
	}
}

IUnitTask@ GiftWalk(CCircuitUnit@ u)
{
	const int id = int(u.id);
	if ((id < 0) || (id >= int(gGiftWalkTill.length())) || (gGiftWalkTill[id] < 0))
		return null;
	const AIFloat3 here = u.GetPos(ai.frame);
	const float dd = here.distance2D(Builder::gHomePos);
	const float reach = 600.f;   // the election's own near-a-site distance
	if ((dd <= reach) || (ai.frame >= gGiftWalkTill[id])) {
		AiLog(Factory::T() + "apex: giftwalk end #" + id + " dist=" + int(dd)
			+ ((dd <= reach) ? " home" : " late") + " (" + (gGiftWalkDone + 1) + "/" + gGiftWalkN + ")");
		gGiftWalkTill[id] = -1;
		++gGiftWalkDone;
		return null;
	}
	const int d = int(u.circuitDef.id);
	const float spd = (Catalog::gSpeed[d] > 1.f) ? Catalog::gSpeed[d] : 1.f;
	return aiBuilderMgr.Enqueue(TaskB::Move(Task::Priority::HIGH, Builder::gHomePos, int((dd / spd + 10.f) * SECOND)));
}

}  // namespace Market
