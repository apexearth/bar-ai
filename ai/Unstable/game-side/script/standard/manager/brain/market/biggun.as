//------------------------------------------------------------------------------
// apex-patch (local) 178: EVERY FIFTH LONG-RANGE CANNON IS A SUPER ONE (user 2026-12-20: "for big bertha type cannons can you
// have it keep scaling them with every 5th being a ragnarock/calamity/skyfall"). Plain cannons (LrPlain) are bought on price
// as before. The team's standing ones are counted over all seats; after each four the richest seat that can pay is elected
// for one super cannon (IsSuperGun: Ragnarok, Calamity, Starfall), and no other seat is offered any. While it rises its
// seat is the first to get teammates' spare metal (military/holdpush.as HopGift).
// Spec docs/superpowers/specs/2026-12-20-apex-every-fifth-cannon-design.md.
//------------------------------------------------------------------------------
namespace Market {

const string TV_RGNP = "rgnp";     // plain cannons of this seat standing
const string TV_RGNS = "rgns";     // its super cannons, standing, rising or ordered
const string TV_RGNR = "rgnr";     // 1 while one of those is not finished
const string TV_RGNOK = "rgnok";   // 1 when it may build one
const string TV_RGNSEAT = "rgnseat";   // 1 when it holds the role
const string TV_RGNRS = "rgnrs";   // apex-patch (local) 266: 1 while a SUPER cannon is not finished (TV_RGNR now counts plain ones too); HopGift reads this
const string TV_RGNK = "rgnk";     // apex-patch (local) 266: the kind of the team's next cannon this seat reads: 0 none, 1 plain, 2 super (for the log)

const int RGN_TRY_S = 240;         // an elected seat that has ordered none steps down after this
const int RGN_REST_S = 600;        // ... for this long

int gRgnAt = 0;
int gRgnLogAt = 0;
int gRgnRestTo = 0;
int gRgnSince = -1;                // frame we got the role
bool gRgnMine = false;             // we are to order the next super cannon, or to take up our own abandoned frame
int gRgnHoldTo = 0;                // just ordered: no second builder orders one before the ledger is read again
int gRgnOrphDef = -1;              // our super cannon's frame that nobody builds, -1 none
AIFloat3 gRgnOrphPos;
int gRgnRise = -1;                 // seat whose super cannon is ordered or rising, -1 none

int RgnEvery()
{
	if (ai.GetTunable("apex_super_gun_auto", TUNE_SUPER_GUN_AUTO) <= 0.f)
		return 0;   // IsSuperGun tells none apart
	const int rgnN = int(ai.GetTunable("apex_super_gun_every", TUNE_SUPER_GUN_EVERY));
	return (rgnN >= 2) ? rgnN : 0;
}

// apex-patch (local) 266: the plain cannon is due too (the team cannon slot has a kind)
bool PlainDueOn()
{
	return ai.GetTunable("apex_plain_gun_due", TUNE_PLAIN_GUN_DUE) > 0.f;
}

bool RgnOn()
{
	return (RgnEvery() > 0) || PlainDueOn();   // apex-patch (local) 266: or the plain cannon is due (then with apex_super_gun_every 0 the slot serves plain cannons only)
}

// apex-patch (local) 266: the kind of the team's next cannon, set by BigGunTick on every seat from the same published counts
const int RGK_NONE = 0;
const int RGK_PLAIN = 1;
const int RGK_SUPER = 2;
int gRgnKind = RGK_NONE;
int gRgnPbKeep = 0;   // apex-patch (local) 276: orders the 178 hoist took (decide.as) for a due cannon the production pick would have dropped, since game start

// apex-patch (local) 266: a def of the kind that is due, for the elected seat. With the switch off it is IsSuperGun, as 178 asked.
// Our own orphaned frame's def is due whatever its kind (the seat takes it up first).
bool RgnDueDef(int pgdD)
{
	if (!PlainDueOn())
		return IsSuperGun(pgdD);
	if (gRgnOrphDef > 0)
		return (pgdD == gRgnOrphDef) && (IsSuperGun(pgdD) || LrPlain(pgdD));
	if (gRgnKind == RGK_SUPER)
		return IsSuperGun(pgdD);
	if (gRgnKind == RGK_PLAIN)
		return LrPlain(pgdD);
	return false;
}

bool RgnMine()
{
	return gRgnMine && (ai.frame >= gRgnHoldTo);
}

int RgnRiseSeat()
{
	return RgnOn() ? gRgnRise : -1;
}

// the cheapest super cannon we can field, or -1
float RgnBill()
{
	float rgnB = -1.f;
	for (int rgnD = 1; rgnD <= Catalog::gDefCount; ++rgnD) {
		if (!Catalog::gAvailable[rgnD] || !IsSuperGun(rgnD))
			continue;
		const float rgnM = SuperBill(rgnD);
		if ((rgnB < 0.f) || (rgnM < rgnB))
			rgnB = rgnM;
	}
	return rgnB;
}

// apex-patch (local) 266: the cheapest plain long-range cannon we can field, or -1
float RgnPlainBill()
{
	float pgdB = -1.f;
	for (int pgdD = 1; pgdD <= Catalog::gDefCount; ++pgdD) {
		if (!Catalog::gAvailable[pgdD] || !LrPlain(pgdD))
			continue;
		const float pgdM = SuperBill(pgdD);
		if ((pgdB < 0.f) || (pgdM < pgdB))
			pgdB = pgdM;
	}
	return pgdB;
}

// a team gantry stands: ours, or an ally's (209)
bool RgnGantStands()
{
	int rgnG = -1;
	return (TgOwnState(rgnG) == 2) || GtrAllyGantStands();
}

// why we may not build one, "" when we may
string RgnWhyNot(float rgnB, bool pgdGantTest = true)
{
	if (ai.frame < gRgnRestTo)
		return "rest";
	if (TgEcoSeat(ai.teamId) || EcoRoleGrowing())
		return "eco";
	if (pgdGantTest && !RgnGantStands())   // apex-patch (local) 209: an ally's finished gantry counts   // 266: only when the due cannon is a super one
		return "nogantry";
	if ((rgnB <= 0.f) || (SuperBudget() <= 0.f))
		return "nodef";
	TrackIncome();
	float rgnM = ((gIncEma > 0.f) ? gIncEma : Eco::MInc()) * ai.GetTunable("apex_super_gun_pay_s", TUNE_SUPER_GUN_PAY_S)
		+ Eco::MCur();
	array<Id>@ rgnMates = ai.GetTeamIds();
	for (uint rgnI = 0; (rgnMates !is null) && (rgnI < rgnMates.length()); ++rgnI) {
		const int rgnT = int(rgnMates[rgnI]);
		if ((rgnT != ai.teamId) && TtAlive(rgnT))
			rgnM += ai.ReadTeamValue(rgnT, Military::TV_HOPSU, 0.f);
	}
	return (rgnM >= rgnB) ? "" : "poor";
}

void BigGunTick()
{
	BgTick();   // apex-patch (local) 203: the crew, the dead orders and the cannon sites' ban (own 2 s clock)
	TgpTick();   // apex-patch (local) 205: the turret groups ranked and served, and D7's shots (a no-op with apex_emp_groups 0, past giving back a held launcher)
	if (ai.frame < gRgnAt)
		return;
	gRgnAt = ai.frame + 5 * SECOND;
	if (!RgnOn()) {
		gRgnMine = false;
		gRgnRise = -1;
		gRgnOrphDef = -1;
		return;
	}
	if (gRgnMine && (gRgnSince >= 0) && (ai.frame - gRgnSince > RGN_TRY_S * SECOND))
		gRgnRestTo = ai.frame + (BgOn() ? BG_REST_S : RGN_REST_S) * SECOND;   // it found no way to order one: the next seat tries   // apex-patch (local) 203: after 120 s, not 600
	int rgnP = 0, rgnS = 0;
	bool rgnUp = false;
	bool pgdUpS = false;   // apex-patch (local) 266: a super cannon rising (what rgnUp was before plain rows joined it)
	const bool pgdOn = PlainDueOn();   // apex-patch (local) 266
	gRgnOrphDef = -1;
	for (uint rgnC = 0; rgnC < ComLen(); ++rgnC) {
		const int rgnD = gComDef[rgnC];
		if (LrPlain(rgnD)) {
			if (gComState[rgnC] == CS_FINISHED) {
				++rgnP;
			} else if (pgdOn && !ComAbandoned(rgnC)) {
				// apex-patch (local) 266: a plain cannon not finished is rising, and an orphaned frame of one is retaken as a super one is
				if (ComIsOrphan(rgnC)) {
					if (ai.frame < gRgnRestTo)
						continue;
					gRgnOrphDef = rgnD;
					gRgnOrphPos = gComPos[rgnC];
				}
				rgnUp = true;
			}
		} else if (IsSuperGun(rgnD) && !ComAbandoned(rgnC)) {
			if (ComIsOrphan(rgnC)) {
				// review 178: only a new request for the same def takes up an abandoned frame, so we ask again; when that
				// fails for RGN_TRY_S it counts for nothing and the team elects anew
				if (ai.frame < gRgnRestTo)
					continue;
				gRgnOrphDef = rgnD;
				gRgnOrphPos = gComPos[rgnC];
			}
			++rgnS;
			if (gComState[rgnC] != CS_FINISHED) {
				rgnUp = true;
				pgdUpS = true;   // apex-patch (local) 266
			}
		}
	}
	ai.PublishTeamValue(TV_RGNP, float(rgnP));
	ai.PublishTeamValue(TV_RGNS, float(rgnS));
	ai.PublishTeamValue(TV_RGNR, rgnUp ? 1.f : 0.f);
	ai.PublishTeamValue(TV_RGNRS, pgdUpS ? 1.f : 0.f);   // apex-patch (local) 266
	int rgnTp = rgnP, rgnTs = rgnS;
	int rgnRiseT = rgnUp ? ai.teamId : -1;
	int pgdRiseS = pgdUpS ? ai.teamId : -1;   // 266: the lowest seat with a super cannon rising
	array<Id>@ rgnMates = ai.GetTeamIds();
	for (uint rgnI = 0; (rgnMates !is null) && (rgnI < rgnMates.length()); ++rgnI) {
		const int rgnT = int(rgnMates[rgnI]);
		if ((rgnT == ai.teamId) || !TtAlive(rgnT))
			continue;
		rgnTp += int(ai.ReadTeamValue(rgnT, TV_RGNP, 0.f));
		rgnTs += int(ai.ReadTeamValue(rgnT, TV_RGNS, 0.f));
		if ((ai.ReadTeamValue(rgnT, TV_RGNR, 0.f) > 0.5f) && ((rgnRiseT < 0) || (rgnT < rgnRiseT)))
			rgnRiseT = rgnT;
		if ((ai.ReadTeamValue(rgnT, TV_RGNRS, 0.f) > 0.5f) && ((pgdRiseS < 0) || (rgnT < pgdRiseS)))
			pgdRiseS = rgnT;
	}
	// apex-patch (local) 266: the kind of the next cannon, from counts every seat reads alike. A super one is due after every
	// (RgnEvery() - 1) plain ones, once a team gantry stands; else a plain one when it is on and one can be had. With the switch off
	// the kind is a super one whenever 178 counts one due, as before (the gantry is then tested in RgnWhyNot).
	const float pgdPlainBill = pgdOn ? RgnPlainBill() : -1.f;
	const bool pgdSuperDue = (RgnEvery() > 0) && (rgnTp / (RgnEvery() - 1) > rgnTs);
	int pgdKind = RGK_NONE;
	if (pgdSuperDue && (!pgdOn || RgnGantStands()))
		pgdKind = RGK_SUPER;
	else if (pgdOn && (pgdPlainBill > 0.f))
		pgdKind = RGK_PLAIN;
	gRgnKind = pgdKind;
	ai.PublishTeamValue(TV_RGNK, float(pgdKind));
	const float rgnB = (pgdKind == RGK_PLAIN) ? pgdPlainBill : RgnBill();   // 266: the due kind's bill
	const string rgnWhy = RgnWhyNot(rgnB, pgdKind != RGK_PLAIN);
	const bool rgnOk = (rgnWhy == "") && (!pgdOn || (pgdKind != RGK_NONE));   // apex-patch (local) 266: no due kind, no candidate
	const float rgnInc = Eco::MInc();
	ai.PublishTeamValue(TV_RGNOK, rgnOk ? (1.f + rgnInc) : 0.f);   // the income rides along, so all compare one reading
	int rgnBest = rgnOk ? ai.teamId : -1;
	float rgnBestM = rgnOk ? (1.f + rgnInc) : 0.f;
	bool rgnBestHeld = rgnOk && gRgnMine;
	for (uint rgnJ = 0; (rgnMates !is null) && (rgnJ < rgnMates.length()); ++rgnJ) {
		const int rgnT = int(rgnMates[rgnJ]);
		if ((rgnT == ai.teamId) || !TtAlive(rgnT))
			continue;
		const float rgnM = ai.ReadTeamValue(rgnT, TV_RGNOK, 0.f);
		if (rgnM < 0.5f)
			continue;
		if (pgdOn && (int(ai.ReadTeamValue(rgnT, TV_RGNK, 0.f)) != pgdKind))
			continue;   // apex-patch (local) 266: a seat that reads another kind is no candidate
		// the seat that holds the role keeps it while it may; else the richest, ties to the lower id
		const bool rgnHeld = ai.ReadTeamValue(rgnT, TV_RGNSEAT, 0.f) > 0.5f;
		bool rgnBetter = (rgnBest < 0) || (rgnHeld && !rgnBestHeld);
		if (!rgnBetter && (rgnHeld == rgnBestHeld))
			rgnBetter = (rgnM > rgnBestM) || ((rgnM == rgnBestM) && (rgnT < rgnBest));
		if (rgnBetter) {
			rgnBest = rgnT;
			rgnBestM = rgnM;
			rgnBestHeld = rgnHeld;
		}
	}
	const bool rgnDue = (rgnRiseT < 0) && (pgdKind != RGK_NONE);   // apex-patch (local) 266: of the due kind (with the switch off, a super one, as 178)
	const bool rgnWas = gRgnMine;
	gRgnRise = pgdRiseS;   // apex-patch (local) 266: a super cannon rising, as 178's gift reads it (the due test above uses rgnRiseT)
	gRgnMine = (rgnDue && (rgnBest == ai.teamId)) || (gRgnOrphDef > 0);
	if (!gRgnMine)
		gRgnSince = -1;
	else if (gRgnSince < 0)
		gRgnSince = ai.frame;
	ai.PublishTeamValue(TV_RGNSEAT, gRgnMine ? 1.f : 0.f);
	if ((gRgnMine != rgnWas) || (ai.frame >= gRgnLogAt)) {
		gRgnLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " seat=" + (rgnDue ? ("t" + rgnBest) : "-")
			+ " mine=" + (gRgnMine ? 1 : 0) + " plain=" + rgnP + "/" + rgnTp + " super=" + rgnS + "/" + rgnTs
			+ " due=" + (rgnDue ? 1 : 0) + " kind=" + ((pgdKind == RGK_PLAIN) ? "plain" : ((pgdKind == RGK_SUPER) ? "super" : "-")) + " rise=" + ((rgnRiseT >= 0) ? ("t" + rgnRiseT) : "-")
			+ " orphan=" + ((gRgnOrphDef > 0) ? 1 : 0)
			+ " bill=" + int(rgnB) + " planBill=" + int(pgdPlainBill) + " why=" + (rgnOk ? "ok" : rgnWhy)
			+ " gant=" + GtrGantKind()   // apex-patch (local) 209
			+ " pbKeep=" + gRgnPbKeep);   // apex-patch (local) 276
	}
}

// decide.as has put our super cannon first. The role stays ours, so the step-down keeps its time when the order fails.
void RgnOrdered()
{
	gRgnHoldTo = ai.frame + 10 * SECOND;
}

//------------------------------------------------------------------------------
// apex-patch (local) 203: BIG CANNONS GET FINISHED, SUPER CANNONS ARE A TEAM JOB (user 2026-12-20: "why are so little big
// berthas being made, and no calamities/ragnarocks/skyfalls - ... don't start one if team is already producing one, assist
// that one before starting own"). Seen: ~67 plain cannon orders, 14 of them in the enemy's own cannon ground, 13 in a corner
// many builders cannot reach, orders without a builder kept for minutes; four super cannon orders, none became a frame that
// lasted. Spec docs/superpowers/specs/2026-12-20-apex-big-cannons-design.md. apex_big_guns 0 = 178, 99r and 99v as before.
// D1 sites (BgSiteWhy, BgBuilderWhy, want_super.as, decide.as ChargeTrip), D2 no zero-want skip (decide.as), D3 retry (BgBanSite,
// BgTaskGone, BgScan), D4 crew (ProposeBigGunCrew, BgHelpSent, BgHelpers), D5 dead orders (BgDeadOrders), D6 logs.
// ACCEPTED: two seats filling the last place in the same moment send one or two hands too many; a frame's published hands
// are read up to 5 s late.
//------------------------------------------------------------------------------
const string TV_BG_HANDS = "bgn";    // + frame id: this seat's hands on that frame
const string TV_BG_AT = "bgat";      // + frame id: when that was counted
const int BG_REST_S = 120;           // an elected seat that ordered none rests this long (178's RGN_REST_S is 600)
const int BG_DEAD_S = 60;            // an order with no frame and no builder for this long is released
const int BG_HELP_MIN_S = 30;        // a helper's guard lasts at least this long, and at most BG_HELP_MAX_S
const int BG_HELP_MAX_S = 240;

bool BgOn()
{
	return ai.GetTunable("apex_big_guns", TUNE_BIG_GUNS) > 0.f;
}

array<AIFloat3> gBgBanPos;               // super cannon sites that failed
array<int> gBgBanTo;
array<int> gBgSiteLogAt(ai.GetDefCount() + 1, 0);
array<int> gBgRestTo(ai.GetDefCount() + 1, 0);   // a def with no site is not offered until then (60 s)
int gBgRefLogAt = 0;

bool BgBanned(const AIFloat3& in bgAt)
{
	if (!BgOn() || !OnMap(bgAt))
		return false;
	for (uint bgI = 0; bgI < gBgBanPos.length(); ++bgI) {
		if ((ai.frame < gBgBanTo[bgI]) && (gBgBanPos[bgI].distance2D(bgAt) <= 300.f))
			return true;
	}
	return false;
}

// D3: the site failed. Banned for apex_lrpc_ban_s around 300 elmos; every cached answer of a super cannon site is dropped, so
// the next ask finds another spot.
void BgBanSite(const AIFloat3& in bgAt, const string& in bgWhy, int bgSecs = -1)
{
	if (!BgOn() || !OnMap(bgAt))
		return;
	const int bgFull = int(ai.GetTunable("apex_lrpc_ban_s", TUNE_LRPC_BAN_S)) * SECOND;
	if (bgFull <= 0)
		return;
	const int bgLen = (bgSecs > 0) ? (bgSecs * SECOND) : bgFull;   // a short one is a rest after a first, unexplained failure
	bool bgSet = false;
	for (uint bgI = 0; bgI < gBgBanPos.length(); ++bgI) {
		if (gBgBanPos[bgI].distance2D(bgAt) <= 300.f) {
			if (ai.frame + bgLen > gBgBanTo[bgI])
				gBgBanTo[bgI] = ai.frame + bgLen;
			bgSet = true;
			break;
		}
	}
	if (!bgSet) {
		if (gBgBanPos.length() >= 16) {
			gBgBanPos.removeAt(0);
			gBgBanTo.removeAt(0);
		}
		gBgBanPos.insertLast(bgAt);
		gBgBanTo.insertLast(ai.frame + bgLen);
	}
	for (uint bgJ = 0; bgJ < gSupSiteAt.length(); ++bgJ)
		gSupSiteAt[bgJ] = -1000000;
	for (uint bgK = 0; bgK < gScKey.length(); ++bgK) {
		const int bgM = -gScKey[bgK] - 1;   // the super cannon key of ProposeSuper: -(def * 16 + class + 1)
		if ((bgM >= 0) && ((bgM % 16) == SC_LRPC) && IsSuperGun(bgM / 16))
			gScAt[bgK] = -1000000;
	}
	for (uint bgH = 0; bgH < gHgAt.length(); ++bgH)
		gHgAt[bgH] = -1000000;
	AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " ev=ban why=" + bgWhy + " at=" + int(bgAt.x) + "," + int(bgAt.z)
		+ " s=" + (bgLen / SECOND));
}

// D3: a failure the script cannot tell the cause of (the builder died or retreated hurt, the engine refused the place, ...): the
// first rests the site for 60 s, so the same hand is not sent back at once; a second at the same place within 300 s bans it
array<AIFloat3> gBgFailPos;
array<int> gBgFailAt;
void BgNoteFail(const AIFloat3& in bgAt, const string& in bgWhy)
{
	if (!BgOn() || !OnMap(bgAt))
		return;
	for (uint bgI = 0; bgI < gBgFailPos.length(); ++bgI) {
		if ((gBgFailPos[bgI].distance2D(bgAt) <= 300.f) && (ai.frame - gBgFailAt[bgI] <= 300 * SECOND)) {
			gBgFailPos.removeAt(bgI);
			gBgFailAt.removeAt(bgI);
			BgBanSite(bgAt, bgWhy + "-2");
			return;
		}
	}
	if (gBgFailPos.length() >= 16) {
		gBgFailPos.removeAt(0);
		gBgFailAt.removeAt(0);
	}
	gBgFailPos.insertLast(bgAt);
	gBgFailAt.insertLast(ai.frame);
	BgBanSite(bgAt, bgWhy + "-1", 60);
}

// the builder gets there: the test of decide.as's unreach-held (its build distance and the footprint's allowance); a builder
// whose own square reads unreachable is not judged, and flyers pass
bool BgReach(CCircuitUnit@ bgU, int bgD, const AIFloat3& in bgAt)
{
	if ((bgU is null) || (bgU.circuitDef is null) || !OnMap(bgAt))
		return false;
	const int bgUd = int(bgU.circuitDef.id);
	if (Catalog::gFlyer[bgUd])
		return true;
	float bgR = Catalog::gBuildDist[bgUd];
	if (Catalog::ValidId(bgD))
		bgR += 136.f * float((Catalog::gFootX[bgD] > Catalog::gFootZ[bgD]) ? Catalog::gFootX[bgD] : Catalog::gFootZ[bgD]);
	const AIFloat3 bgFrom = bgU.GetPos(ai.frame);
	if (!ai.CanDefReachAt(Catalog::Def(bgUd), bgFrom, bgFrom, bgR))
		return true;
	return ai.CanDefReachAt(Catalog::Def(bgUd), bgFrom, bgAt, bgR);
}

// what this builder alone may refuse at a site: "" when it may build there
string BgBuilderWhy(CCircuitUnit@ bgU, int bgD, const AIFloat3& in bgAt)
{
	if ((bgU is null) || !OnMap(bgAt))
		return "";
	if (!ai.BuildSiteSafe(bgU, bgAt))
		return "unsafe";
	if (!BgReach(bgU, bgD, bgAt))
		return "reach";
	return "";
}

// D1: why a cannon (either kind) may not stand at this site for this builder, "" when it may
string BgSiteWhy(CCircuitUnit@ bgU, int bgD, const AIFloat3& in bgAt)
{
	if (!OnMap(bgAt))
		return "nosite";
	if (Military::ForwardFraction(bgAt) > ai.GetTunable("apex_super_gun_fwd", TUNE_SUPER_GUN_FWD))
		return "fwd";
	if (BgBanned(bgAt) || LrBanned(bgD, bgAt))
		return "ban";
	return BgBuilderWhy(bgU, bgD, bgAt);
}

// D1/adoption: this hand may take up an existing order or frame of a cannon (either kind) only where it may stand; any other def passes
bool BgAdoptOk(CCircuitUnit@ bgU, const CCircuitDef@ bgDef, const AIFloat3& in bgAt)
{
	if ((bgU is null) || (bgDef is null))
		return true;
	const int bgD = int(bgDef.id);
	if (!BgOrderClass(bgD))   // apex-patch (local) 205: and a launcher, while apex_emp_groups is on
		return true;
	return BgBuilderWhy(bgU, bgD, bgAt) == "";
}

// apex-patch (local) 205: the defs whose orders 203's dead-order sweep, hand notes, adoption test and retry work on: both cannon kinds
// while apex_big_guns is on, and the tactical launchers while apex_emp_groups is on (each exactly as before when its switch is 0)
bool BgOrderClass(int bgD)
{
	return (BgOn() && (IsSuperGun(bgD) || LrPlain(bgD))) || TgpClass(bgD);
}

// ... and those whose frames get a crew: a super cannon (apex_big_guns), a launcher (apex_emp_groups)
bool BgFrameClass(int bgD)
{
	return (BgOn() && (IsSuperGun(bgD) || (PlainDueOn() && LrPlain(bgD)))) || TgpClass(bgD);   // apex-patch (local) 266: every plain cannon frame gets the crew too, while the plain cannon is due
}

// D6: one site line per def per 30 s
void BgSiteLog(int bgD, const AIFloat3& in bgAt, const string& in bgWhy)
{
	if (!Catalog::ValidId(bgD) || (uint(bgD) >= gBgSiteLogAt.length()) || (ai.frame < gBgSiteLogAt[uint(bgD)]))
		return;
	gBgSiteLogAt[uint(bgD)] = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " ev=site def=" + Catalog::Def(bgD).GetName() + " at=" + int(bgAt.x) + ","
		+ int(bgAt.z) + " fwd=" + formatFloat(OnMap(bgAt) ? Military::ForwardFraction(bgAt) : 0.f, "", 0, 2)
		+ " why=" + ((bgWhy == "") ? "picked" : bgWhy));
}

// a def that has no site now looks again after 60 s
void BgRestDef(int bgD)
{
	if (Catalog::ValidId(bgD) && (uint(bgD) < gBgRestTo.length()))
		gBgRestTo[uint(bgD)] = ai.frame + 60 * SECOND;
}

// D3: a super cannon's order died with no frame standing (a release is flagged, Requests::gReleasing, and never gets here)
void BgTaskGone(IUnitTask@ bgT, int bgD)
{
	if ((bgT is null) || (bgT.target !is null))
		return;
	if (BgOn() && IsSuperGun(bgD))
		BgNoteFail(bgT.GetBuildPos(), "died");
	else if (TgpClass(bgD))
		TgpNoteFail(bgT.GetBuildPos(), "died");   // apex-patch (local) 205: a launcher's order died with no frame standing
}

// ---- the team's rising super cannon, and our hands on it ----
array<int> gBgFrId, gBgFrDef, gBgFrHands;      // the frames rising now: ours (ledger) and the allies' (GetAllyBuilds)
array<AIFloat3> gBgFrPos;
array<float> gBgFrDone;
array<bool> gBgFrOwn;
array<int> gBgTrId, gBgTrAt;                   // our frames being timed, for the done line
array<AIFloat3> gBgTrPos;
array<int> gBgSupDefs;
bool gBgSupDefsOk = false;
array<int> gBgTrDef;                           // apex-patch (local) 205: the def of each frame being timed
int gBgOwnT2 = 0;                              // our T2 constructors that may help
array<int> gBgHelpU, gBgHelpF;                 // our helpers on a guard (not on the build itself): unit, the frame
array<AIFloat3> gBgHelpP;
int gBgFit = 0;                                // our constructors that may help, of any tier
int gBgBusyT2 = 0, gBgBusyAll = 0;             // of them, those on a rising super cannon (its order or a note)
int gBgBusyLauT2 = 0, gBgBusyLauAll = 0;       // apex-patch (local) 205: and those on a rising launcher, counted apart (a seat keeps one constructor free of both)
int gBgCrewUnit = -1;
int gBgTickAt = -999999;
int gBgDeadAt = 0;
int gBgHelpN = 0;

// a hand that may be sent: mobile, no commander, no resurrection unit, no ship
bool BgHandFit(CCircuitUnit@ bgU)
{
	if ((bgU is null) || (bgU.circuitDef is null) || !bgU.circuitDef.IsMobile())
		return false;
	const int bgD = int(bgU.circuitDef.id);
	return Catalog::gBuilder[bgD] && !bgU.circuitDef.IsRoleAny(Unit::Role::COMM.mask) && !Catalog::gRezzer[bgD]
		&& !Builder::IsRezzer(bgU) && !IsNavyDef(bgD) && !Catalog::gFloater[bgD] && !Catalog::gSub[bgD];
}

// the helper's note still holds: it guards something where its frame stands
bool BgNoteLive(uint bgI)
{
	CCircuitUnit@ bgU = ai.GetTeamUnit(Id(gBgHelpU[bgI]));
	if ((bgU is null) || (bgU.task is null) || (bgU.task.GetType() != Task::Type::BUILDER)
		|| (int(bgU.task.GetBuildType()) != int(Task::BuildType::GUARD)))
		return false;
	return bgU.task.GetBuildPos().distance2D(gBgHelpP[bgI]) <= 100.f;
}

// Is this unit helping a super cannon on a guard? (172's stay rule asks, holdpush.as)
bool BgHelps(CCircuitUnit@ bgU)
{
	if ((bgU is null) || (!BgOn() && !TgpOn()))   // apex-patch (local) 205: or the launchers' crew
		return false;
	const int bgI = gBgHelpU.find(int(bgU.id));
	return (bgI >= 0) && BgNoteLive(uint(bgI));
}

void BgUnnote(int bgUid)
{
	const int bgI = gBgHelpU.find(bgUid);
	if (bgI < 0)
		return;
	gBgHelpU.removeAt(uint(bgI));
	gBgHelpF.removeAt(uint(bgI));
	gBgHelpP.removeAt(uint(bgI));
}

void BgFrameRow(int bgF, int bgD, const AIFloat3& in bgP, float bgDn, bool bgOwn)
{
	gBgFrId.insertLast(bgF);
	gBgFrDef.insertLast(bgD);
	gBgFrPos.insertLast(bgP);
	gBgFrDone.insertLast((bgDn < 0.f) ? 0.f : ((bgDn > 1.f) ? 1.f : bgDn));   // a fresh frame's health reads below 0
	gBgFrOwn.insertLast(bgOwn);
}

// every 2 s: the frames of a super cannon, ours and the allies', our hands on each, our T2 constructors, and the timing of our frames
void BgScan()
{
	if (!gBgSupDefsOk) {
		gBgSupDefsOk = true;
		for (int bgD = 1; bgD <= Catalog::gDefCount; ++bgD) {
			if (IsSuperGun(bgD) || (PlainDueOn() && LrPlain(bgD)))   // apex-patch (local) 266: and the plain cannons' frames, scanned and crewed too
				gBgSupDefs.insertLast(bgD);
		}
	}
	gBgFrId.resize(0);
	gBgFrDef.resize(0);
	gBgFrHands.resize(0);
	gBgFrPos.resize(0);
	gBgFrDone.resize(0);
	gBgFrOwn.resize(0);
	TgpLauInit();   // apex-patch (local) 205: the launcher defs, after the cannon defs, are scanned too while apex_emp_groups is on
	const uint bgSupN = gBgSupDefs.length();
	for (uint bgQ = 0; bgQ < bgSupN + gTgpLauDefs.length(); ++bgQ) {
		const int bgSd = (bgQ < bgSupN) ? gBgSupDefs[bgQ] : gTgpLauDefs[bgQ - bgSupN];
		if (!BgFrameClass(bgSd) || !ComRowsOk(bgSd))
			continue;
		const array<int>@ bgRows = ComRows(bgSd);
		for (uint bgK = 0; (bgRows !is null) && (bgK < bgRows.length()); ++bgK) {
			const uint bgR = uint(bgRows[bgK]);
			if (bgR >= gComDef.length())
				continue;
			int bgF = -1;
			if (gComState[bgR] == CS_FRAMED) {
				bgF = int(gComId[bgR]);
			} else if ((gComState[bgR] == CS_ORDERED) && (gComTask[bgR] !is null) && !gComTask[bgR].IsDead()) {
				CCircuitUnit@ bgT = gComTask[bgR].target;   // the ledger binds the frame a few seconds late
				if (bgT !is null)
					bgF = int(bgT.id);
			}
			if (bgF < 0)
				continue;
			CCircuitUnit@ bgFu = ai.GetTeamUnit(Id(bgF));
			if (bgFu is null)
				continue;
			BgFrameRow(bgF, bgSd, bgFu.GetPos(ai.frame), bgFu.GetHealthPercent(), true);
		}
	}
	const array<float>@ bgAb = ai.GetAllyBuilds();
	for (uint bgA = 0; (bgAb !is null) && (bgA + 4 < bgAb.length()); bgA += 5) {
		const int bgAd = int(bgAb[bgA + 2]);
		if (!BgFrameClass(bgAd) || (bgAb[bgA + 4] >= 1.f))
			continue;
		AIFloat3 bgAp(bgAb[bgA], 0.f, bgAb[bgA + 1]);
		bgAp.y = ai.GetElevationAt(bgAp);
		BgFrameRow(int(bgAb[bgA + 3]), bgAd, bgAp, bgAb[bgA + 4], false);
	}
	for (uint bgI = 0; bgI < gBgFrId.length(); ++bgI)
		gBgFrHands.insertLast(0);
	gBgOwnT2 = 0;
	gBgFit = 0;
	gBgBusyT2 = 0;
	gBgBusyAll = 0;
	gBgBusyLauT2 = 0;
	gBgBusyLauAll = 0;
	for (uint bgW = 0; bgW < gWorkers.length(); ++bgW) {
		CCircuitUnit@ bgU = gWorkers[bgW];
		if ((bgU !is null) && (bgU.task !is null) && !bgU.task.IsDead() && (bgU.task.GetType() == Task::Type::BUILDER)
			&& (bgU.task.buildDef !is null) && BgOrderClass(int(bgU.task.buildDef.id)))
			BgNoteHand(bgU.task, ai.frame);   // D5: a builder is on this order
		if (!BgHandFit(bgU))
			continue;
		const bool bgT2 = (DefTier(int(bgU.circuitDef.id)) >= 2);
		++gBgFit;
		if (bgT2)
			++gBgOwnT2;
		if (gBgFrId.length() == 0)
			continue;
		if ((bgU.task is null) || (bgU.task.GetType() != Task::Type::BUILDER) || (bgU.task.buildDef is null))
			continue;
		CCircuitUnit@ bgOn = bgU.task.target;
		if (bgOn is null)
			continue;
		const int bgFi = gBgFrId.find(int(bgOn.id));
		if (bgFi >= 0) {
			++gBgFrHands[uint(bgFi)];
			if (TgpClass(gBgFrDef[uint(bgFi)])) {   // apex-patch (local) 205: a launcher's hand is counted apart
				++gBgBusyLauAll;
				if (bgT2)
					++gBgBusyLauT2;
			} else {
				++gBgBusyAll;
				if (bgT2)
					++gBgBusyT2;
			}
		}
	}
	for (uint bgN = 0; bgN < gBgHelpU.length(); ++bgN) {
		const int bgFj = gBgFrId.find(gBgHelpF[bgN]);
		if ((bgFj >= 0) && BgNoteLive(bgN)) {
			++gBgFrHands[uint(bgFj)];
			CCircuitUnit@ bgNu = ai.GetTeamUnit(Id(gBgHelpU[bgN]));
			if (bgNu !is null) {
				const bool bgNl = TgpClass(gBgFrDef[uint(bgFj)]);
				if (bgNl)
					++gBgBusyLauAll;
				else
					++gBgBusyAll;
				if (DefTier(int(bgNu.circuitDef.id)) >= 2) {
					if (bgNl)
						++gBgBusyLauT2;
					else
						++gBgBusyT2;
				}
			}
		}
	}
	// D6: our frames timed from first seen to finished; one that is gone from the map unfinished is a lost frame (D3)
	for (uint bgJ = 0; bgJ < gBgFrId.length(); ++bgJ) {
		if (gBgFrOwn[bgJ] && (gBgTrId.find(gBgFrId[bgJ]) < 0)) {
			gBgTrId.insertLast(gBgFrId[bgJ]);
			gBgTrAt.insertLast(ai.frame);
			gBgTrPos.insertLast(gBgFrPos[bgJ]);
			gBgTrDef.insertLast(gBgFrDef[bgJ]);
		}
	}
	for (int bgT2 = int(gBgTrId.length()) - 1; bgT2 >= 0; --bgT2) {
		const uint bgTu = uint(bgT2);
		if (gBgFrId.find(gBgTrId[bgTu]) >= 0)
			continue;
		if (ai.GetTeamUnit(Id(gBgTrId[bgTu])) is null) {
			if (TgpClass(gBgTrDef[bgTu]))
				TgpBanSite(gBgTrPos[bgTu], "lost");   // apex-patch (local) 205: a launcher's frame lost
			else
				BgBanSite(gBgTrPos[bgTu], "lost");
		} else {
			AiLog(Factory::T() + "apex: " + TgpTag(gBgTrDef[bgTu]) + " t=" + ai.teamId + " ev=done frame=#" + gBgTrId[bgTu] + " s="
				+ ((ai.frame - gBgTrAt[bgTu]) / SECOND));
		}
		gBgTrId.removeAt(bgTu);
		gBgTrAt.removeAt(bgTu);
		gBgTrPos.removeAt(bgTu);
		gBgTrDef.removeAt(bgTu);
	}
}

// our hands counted on a frame by the last scan, less the asker's own (a hand already helping is counted)
int BgSeatHands(uint bgFi, CCircuitUnit@ bgU)
{
	int bgN = gBgFrHands[bgFi];
	if (bgU.task !is null) {
		CCircuitUnit@ bgTg = bgU.task.target;
		if ((bgU.task.GetType() == Task::Type::BUILDER) && (bgU.task.buildDef !is null) && (bgTg !is null) && (int(bgTg.id) == gBgFrId[bgFi]))
			--bgN;
	}
	const int bgNi = gBgHelpU.find(int(bgU.id));
	if ((bgNi >= 0) && (gBgHelpF[uint(bgNi)] == gBgFrId[bgFi]) && BgNoteLive(uint(bgNi)))
		--bgN;
	return (bgN < 0) ? 0 : bgN;
}

// the other seats' hands on a frame, as they last published them
int BgMateHands(int bgF)
{
	int bgN = 0;
	array<Id>@ bgMates = ai.GetTeamIds();
	for (uint bgI = 0; (bgMates !is null) && (bgI < bgMates.length()); ++bgI) {
		const int bgM = int(bgMates[bgI]);
		if ((bgM == ai.teamId)
			|| (float(ai.frame) - ai.ReadTeamValue(bgM, TV_BG_AT + bgF, -999999.f) > 5.f * float(SECOND)))
			continue;
		bgN += int(ai.ReadTeamValue(bgM, TV_BG_HANDS + bgF, 0.f));
	}
	return bgN;
}

void BgPublish(uint bgFi)
{
	ai.PublishTeamValue(TV_BG_HANDS + gBgFrId[bgFi], float(gBgFrHands[bgFi]));
	ai.PublishTeamValue(TV_BG_AT + gBgFrId[bgFi], float(ai.frame));
}

// D4, asked by decide.as for a builder with an ordinary draw ahead of it: a want to help the team's rising super cannon, or an
// empty want. The want's fields are the ones Execute's assist branch reads (as 142's gantry crew): our own frame is joined on its
// build order (JoinSpot, which takes up an order that has lost its builder) or guarded; an ally's is guarded (GuardAlly).
Want@ ProposeBigGunCrew(CCircuitUnit@ bgU)
{
	Want@ bgW = Want();
	if ((!BgOn() && !TgpOn()) || (gBgFrId.length() == 0) || !BgHandFit(bgU))
		return bgW;
	const int bgUd = int(bgU.circuitDef.id);
	if ((gBgOwnT2 > 0) && (DefTier(bgUd) < 2))
		return bgW;   // T2 constructors only, unless the seat has none
	// only a hand that asks for work, never one off a job of its own that is under way (the keep-job test then never has a crew
	// want to weigh); and the seat always keeps one constructor of the class that is not on the cannon: a seat with one sends none
	if ((int(bgU.id) >= 0) && (int(bgU.id) < int(gIncTask.length())) && (gIncTask[uint(int(bgU.id))] !is null)
		&& !gIncTask[uint(int(bgU.id))].IsDead())
		return bgW;
	if ((gBgOwnT2 > 0) ? (gBgOwnT2 - gBgBusyT2 - gBgBusyLauT2 < 2) : (gBgFit - gBgBusyAll - gBgBusyLauAll < 2))   // 205: free of both kinds
		return bgW;
	const int bgSeatMax = int(ai.GetTunable("apex_big_gun_crew", TUNE_BIG_GUN_CREW));
	const int bgTeamMax = int(ai.GetTunable("apex_big_gun_crew_team", TUNE_BIG_GUN_CREW_TEAM));
	const int bgEmpMax = int(ai.GetTunable("apex_emp_crew", TUNE_EMP_CREW));   // apex-patch (local) 205: a launcher's frame, seat and team alike
	const AIFloat3 bgHere = bgU.GetPos(ai.frame);
	const float bgSp = (Catalog::gSpeed[bgUd] > 1.f) ? Catalog::gSpeed[bgUd] : 1.f;
	const float bgBp = (Catalog::gBuildPower[bgUd] > 1.f) ? Catalog::gBuildPower[bgUd] : 1.f;
	int bgBest = -1;
	bool bgBestLau = false;
	float bgBestD = 0.f;
	int bgBestN = 0;
	for (uint bgI = 0; bgI < gBgFrId.length(); ++bgI) {
		const AIFloat3 bgP = gBgFrPos[bgI];
		const bool bgLau = TgpClass(gBgFrDef[bgI]);
		// the cheap counts first, the reach and threat tests (engine calls) last
		const int bgSeat = BgSeatHands(bgI, bgU);
		if (bgSeat >= (bgLau ? bgEmpMax : bgSeatMax))
			continue;
		const int bgN = bgSeat + BgMateHands(gBgFrId[bgI]);
		if (bgN >= (bgLau ? bgEmpMax : bgTeamMax))
			continue;
		const float bgDist = bgHere.distance2D(bgP);
		// the hands on it are done before this one arrives
		if ((bgN > 0) && (bgDist / bgSp > Catalog::gBuildTime[gBgFrDef[bgI]] * (1.f - gBgFrDone[bgI]) / (bgBp * float(bgN))))
			continue;
		if ((bgBest >= 0) && (bgLau == bgBestLau) && (bgDist >= bgBestD))
			continue;   // not nearer than the one found: no tests for it
		if ((bgBest >= 0) && bgLau && !bgBestLau)
			continue;   // apex-patch (local) 205: a super cannon's frame outranks a launcher's, near or far
		if (!BgReach(bgU, gBgFrDef[bgI], bgP) || (Builder::ThreatFor(bgU, bgP) > Builder::CON_THREAT_VETO))
			continue;
		if ((bgBest < 0) || (bgBestLau && !bgLau) || (bgDist < bgBestD)) {
			bgBest = int(bgI);
			bgBestLau = bgLau;
			bgBestD = bgDist;
			bgBestN = bgN;
		}
	}
	if (bgBest < 0)
		return bgW;
	const uint bgB = uint(bgBest);
	const int bgF = gBgFrId[bgB];
	const int bgDef = gBgFrDef[bgB];
	CCircuitUnit@ bgFr = null;
	if (gBgFrOwn[bgB]) {
		@bgFr = ai.GetTeamUnit(Id(bgF));
		if (bgFr is null)
			return bgW;
	}
	// held for the walk and the rest of the build at this one pair of hands, as 173
	float bgS = bgBestD / bgSp + Catalog::gBuildTime[bgDef] * (1.f - gBgFrDone[bgB]) / (bgBp * float(bgBestN + 1)) + 10.f;
	if (bgS < float(BG_HELP_MIN_S))
		bgS = float(BG_HELP_MIN_S);
	else if (bgS > float(BG_HELP_MAX_S))
		bgS = float(BG_HELP_MAX_S);
	bgW.kind = WK_ASSIST;
	bgW.pos = gBgFrPos[bgB];
	bgW.spotId = bgF;
	bgW.gain = 1.f;
	bgW.mCost = 1.f;
	bgW.tCost = 1.f;
	bgW.value = 1.f;
	@bgW.def = Catalog::Def(bgDef);
	if (bgFr !is null) {
		@gAssistTarget = bgFr;
		gAssistTargetId = bgFr.id;
	} else {
		@gAssistTarget = null;
		gAssistTargetId = -1;
		gAssistAllyId = bgF;
	}
	gAssistGuardS = int(bgS);
	gBgCrewUnit = int(bgU.id);
	return bgW;
}

// Execute sent the hand (decide.as): its note, the frame's count and the line
void BgHelpSent(CCircuitUnit@ bgU, Want@ bgW, IUnitTask@ bgT)
{
	if ((bgU is null) || (bgW is null) || (bgT is null) || (gBgCrewUnit != int(bgU.id)))
		return;
	gBgCrewUnit = -1;
	const int bgF = bgW.spotId;
	BgUnnote(int(bgU.id));
	if (bgT.buildDef is null) {
		gBgHelpU.insertLast(int(bgU.id));
		gBgHelpF.insertLast(bgF);
		gBgHelpP.insertLast(bgW.pos);
	}
	++gBgHelpN;
	const bool bgLauHand = TgpClass((bgW.def is null) ? -1 : int(bgW.def.id));   // apex-patch (local) 205: a launcher's hand is counted apart
	if (bgLauHand)
		++gBgBusyLauAll;   // till the next scan: a second hand asking within 2 s must not be the seat's last free one
	else
		++gBgBusyAll;
	if (DefTier(int(bgU.circuitDef.id)) >= 2) {
		if (bgLauHand)
			++gBgBusyLauT2;
		else
			++gBgBusyT2;
	}
	int bgN = 1;
	bool bgOwn = false;
	const int bgFi = gBgFrId.find(bgF);
	if (bgFi >= 0) {
		const uint bgU2 = uint(bgFi);
		++gBgFrHands[bgU2];
		bgN = gBgFrHands[bgU2];
		bgOwn = gBgFrOwn[bgU2];
		BgPublish(bgU2);   // this hand is on it from the next tick; the others must not count the place as free till then
	}
	AiLog(Factory::T() + "apex: " + TgpTag((bgW.def is null) ? -1 : int(bgW.def.id)) + " t=" + ai.teamId + " ev=help " + bgU.circuitDef.GetName() + " #" + bgU.id + " frame=#" + bgF
		+ (bgOwn ? (" owner=t" + ai.teamId) : " owner=ally") + " hands=" + bgN + " team=" + (bgN + BgMateHands(bgF))
		+ " d=" + int(bgU.GetPos(ai.frame).distance2D(bgW.pos)) + " via=" + ((bgT.buildDef is null) ? "guard" : "build"));
}

// every 2 s: a helper whose guard lapsed, whose frame is finished or gone, or whose place turned hot, is let go
void BgHelpers()
{
	for (int bgI = int(gBgHelpU.length()) - 1; bgI >= 0; --bgI) {
		const uint bgJ = uint(bgI);
		const int bgUid = gBgHelpU[bgJ];
		CCircuitUnit@ bgU = ai.GetTeamUnit(Id(bgUid));
		string bgEnd = "";
		if ((bgU is null) || !BgNoteLive(bgJ))
			bgEnd = "lapsed";
		else if (gBgFrId.find(gBgHelpF[bgJ]) < 0)
			bgEnd = "frame";
		else if (Builder::ThreatFor(bgU, gBgHelpP[bgJ]) > Builder::CON_THREAT_VETO)
			bgEnd = "hot";
		if (bgEnd == "")
			continue;
		BgUnnote(bgUid);
		if ((bgEnd == "lapsed") || (bgU is null))
			continue;
		IUnitTask@ bgK = bgU.task;
		if ((bgK is null) || bgK.IsDead() || (bgK.GetType() != Task::Type::BUILDER)
			|| (int(bgK.GetBuildType()) != int(Task::BuildType::GUARD)))
			continue;
		DrsOffJob(bgUid);   // apex-patch (local) 201: let go on purpose, never handed back
		bgK.Abort();
		AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " ev=release " + bgU.circuitDef.GetName() + " #" + bgUid + " why=" + bgEnd);
	}
}

// ---- orders of either cannon kind: who was given each, and when it last had a hand (D5) ----
array<IUnitTask@> gBgOrdTask;
array<int> gBgOrdHand;      // the frame the order last had a builder, or was made if it never had one
array<int> gBgOrdUnit;      // the builder it was given to (-1 when the script did not give it)
array<bool> gBgOrdEver;     // a builder was seen on it

int BgOrdFind(IUnitTask@ bgT)
{
	for (uint bgI = 0; bgI < gBgOrdTask.length(); ++bgI) {
		if (gBgOrdTask[bgI] is bgT)
			return int(bgI);
	}
	return -1;
}

// Execute took this order for this builder (decide.as)
void BgNoteOrder(IUnitTask@ bgT, CCircuitUnit@ bgU)
{
	if ((!BgOn() && !TgpOn()) || (bgT is null) || (bgU is null) || (BgOrdFind(bgT) >= 0))   // apex-patch (local) 205: or the launchers'
		return;
	gBgOrdTask.insertLast(bgT);
	gBgOrdHand.insertLast(ai.frame);
	gBgOrdUnit.insertLast(int(bgU.id));
	gBgOrdEver.insertLast(false);
	if ((bgT.buildDef !is null) && TgpClass(int(bgT.buildDef.id)))
		TgpNoteOrdered(bgT.GetBuildPos(), int(bgT.buildDef.id));   // apex-patch (local) 205: counted as served and rising at once, and published
}

// a builder is on the order now (the 2 s scan and the 5 s sweep)
void BgNoteHand(IUnitTask@ bgT, int bgSince)
{
	int bgI = BgOrdFind(bgT);
	if (bgI < 0) {
		gBgOrdTask.insertLast(bgT);
		gBgOrdHand.insertLast(bgSince);
		gBgOrdUnit.insertLast(-1);
		gBgOrdEver.insertLast(false);
		bgI = int(gBgOrdTask.length()) - 1;
	}
	gBgOrdHand[uint(bgI)] = ai.frame;
	gBgOrdEver[uint(bgI)] = true;
}

// a builder has just been given this order by its election and is not on its roster yet. A builder that was moved to other work
// does not hold it, and none holds it past two minutes.
bool BgTaken(IUnitTask@ bgT, int bgAge)
{
	if (bgAge >= 120 * SECOND)
		return false;
	for (uint bgI = 0; bgI < gWorkers.length(); ++bgI) {
		CCircuitUnit@ bgU = gWorkers[bgI];
		if ((bgU is null) || (int(bgU.id) < 0) || (int(bgU.id) >= int(gIncTask.length())))
			continue;
		if ((gIncTask[uint(int(bgU.id))] is bgT) && ((bgU.task is null) || (bgU.task is bgT)))
			return true;
	}
	return false;
}

// D5, every 5 s: an order for a cannon of either kind with no frame and no builder for 60 s (from when it last had one, or was
// made) is released. It is no failed site (gReleasing, restored as it was), and bans its site only when it never had a builder
// and the builder it was given to cannot reach it.
void BgDeadOrders()
{
	for (int bgS = int(gBgOrdTask.length()) - 1; bgS >= 0; --bgS) {
		const uint bgSu = uint(bgS);
		if ((gBgOrdTask[bgSu] is null) || gBgOrdTask[bgSu].IsDead()) {
			gBgOrdTask.removeAt(bgSu);
			gBgOrdHand.removeAt(bgSu);
			gBgOrdUnit.removeAt(bgSu);
			gBgOrdEver.removeAt(bgSu);
		}
	}
	array<IUnitTask@> bgDrop;
	for (uint bgI = 0; bgI < Requests::gLive.length(); ++bgI) {
		IUnitTask@ bgK = Requests::gLive[bgI];
		if ((bgK is null) || bgK.IsDead() || (bgK.GetType() != Task::Type::BUILDER) || (bgK.buildDef is null))
			continue;
		const int bgD = int(bgK.buildDef.id);
		if (!BgOrderClass(bgD))
			continue;
		const int bgMade = (bgI < Requests::gLiveAt.length()) ? Requests::gLiveAt[bgI] : ai.frame;
		if ((Requests::Workers(bgK) > 0) || (bgK.target !is null)) {
			BgNoteHand(bgK, bgMade);
			continue;
		}
		const int bgOi = BgOrdFind(bgK);
		if (bgOi < 0) {
			BgNoteHand(bgK, bgMade);   // first seen here: its 60 s start now
			gBgOrdHand[gBgOrdHand.length() - 1] = (bgMade > ai.frame - 60 * SECOND) ? bgMade : ai.frame;
			gBgOrdEver[gBgOrdEver.length() - 1] = false;
			continue;
		}
		const uint bgOu = uint(bgOi);
		if (ai.frame - gBgOrdHand[bgOu] < BG_DEAD_S * SECOND)
			continue;
		if (BgTaken(bgK, ai.frame - gBgOrdHand[bgOu]))
			continue;
		bgDrop.insertLast(bgK);
	}
	for (uint bgJ = 0; bgJ < bgDrop.length(); ++bgJ) {
		IUnitTask@ bgQ = bgDrop[bgJ];
		if (bgQ.IsDead())
			continue;
		const int bgOj = BgOrdFind(bgQ);
		const bool bgEver = (bgOj >= 0) && gBgOrdEver[uint(bgOj)];
		const int bgGiven = (bgOj >= 0) ? gBgOrdUnit[uint(bgOj)] : -1;
		const AIFloat3 bgAt = bgQ.GetBuildPos();
		const int bgDef = int(bgQ.buildDef.id);
		AiLog(Factory::T() + "apex: " + TgpTag(int(bgQ.buildDef.id)) + " t=" + ai.teamId + " ev=drop def=" + bgQ.buildDef.GetName() + " at=" + int(bgAt.x) + ","
			+ int(bgAt.z) + " s=" + BG_DEAD_S + " staffed=" + (bgEver ? 1 : 0));
		const bool bgPrevRel = Requests::gReleasing;
		Requests::gReleasing = true;   // a release, not a failed site
		bgQ.Abort();
		Requests::gReleasing = bgPrevRel;
		if (!bgEver && (IsSuperGun(bgDef) || TgpClass(bgDef)) && (bgGiven >= 0)) {
			CCircuitUnit@ bgBu = ai.GetTeamUnit(Id(bgGiven));
			if ((bgBu !is null) && !BgReach(bgBu, bgDef, bgAt)) {
				if (TgpClass(bgDef))
					TgpBanSite(bgAt, "unreached");   // apex-patch (local) 205: the same for a launcher
				else
					BgBanSite(bgAt, "unreached");   // the builder it was given to cannot reach it: a real verdict, at once
			}
		}
	}
}
void BgTick()
{
	if (ai.frame - gBgTickAt < 2 * SECOND)
		return;
	gBgTickAt = ai.frame;
	if (!BgOn() && !TgpOn()) {   // apex-patch (local) 205: the scan also serves the launchers' crew
		if (gBgHelpU.length() > 0) {
			gBgHelpU.resize(0);
			gBgHelpF.resize(0);
			gBgHelpP.resize(0);
		}
		return;
	}
	BgScan();
	BgHelpers();
	for (uint bgI = 0; bgI < gBgFrId.length(); ++bgI)
		BgPublish(bgI);
	if (ai.frame >= gBgDeadAt) {
		gBgDeadAt = ai.frame + 5 * SECOND;
		BgDeadOrders();
	}
}

// D6: the order was refused after the hoist (decide.as); one line per 10 s
void BgRefusedLog(CCircuitUnit@ bgU, Want@ bgW, const string& in bgVia)
{
	if (ai.frame < gBgRefLogAt)
		return;
	gBgRefLogAt = ai.frame + 10 * SECOND;
	AiLog(Factory::T() + "apex: big-gun t=" + ai.teamId + " ev=refused by=" + bgU.circuitDef.GetName() + " #" + bgU.id + " def="
		+ ((bgW.def is null) ? "-" : bgW.def.GetName()) + " at=" + int(bgW.pos.x) + "," + int(bgW.pos.z)
		+ " via=" + bgVia);
}

}  // namespace Market
