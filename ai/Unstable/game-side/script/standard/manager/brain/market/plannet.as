namespace Market {

// THE TEAM'S WAY TO WIN (his 2026-10-07, after six of us probed a 37k-metal
// tower line one 4k squad at a time: mass T3, missiles and banked nukes, many
// LRPCs -- and allies who know what each other build). One plan per ally
// team on the shared board, held NG_HOLD_S; whoever decides logs an nnplan
// row. A strategy explorer (apex_nn_plan_explore of discovery games) leads its
// team with one strategy, re-drawn only when our tech tier rises; any other
// explorer mixes the head flat into each draw (docs/how-it-works.md). The rule is
// NORMAL; the net learns which plan ends which game soonest. His 2026-10-07:
// the spontaneity he wants is strategies -- mass air, an early all-in, greed
// against a passive enemy, defences against one that is massing -- so those
// are plans too, drawn by the net, never rolled behind its back.
const string NNG_PLAN = "foeStaticM,foeArmyM,ourArmyM,breachM,mInc,eInc,gantries,silos,lrpcs,tacticals,bankFill,minute,stance,raidPressure,foeFreshM";
const int NG_NORMAL = 0, NG_T3 = 1, NG_MISSILE = 2, NG_ARTY = 3, NG_MASS = 4;
const int NG_AIR = 5, NG_RUSH = 6, NG_GREED = 7, NG_TURTLE = 8, NG_GREED_DEEP = 9, NG_N = 10;
const array<string> NG_NAMES = {"NORMAL", "T3", "MISSILE", "ARTY", "MASS", "AIR", "RUSH", "GREED", "TURTLE", "GREED_DEEP"};
const float NG_MUL = 4.f;
const int NG_HOLD_S = 480;   // a gantry or a battery takes longer than 4 min to pay off
const int BOARD_PLAN = 1, BOARD_PLAN_UNTIL = 2, BOARD_PLAN_LEAD = 7;   // LEAD: explorer's engine team + 1, 0 none
// A trusted net's own odds, half flat so a rare plan is still tried.
const float NG_EX_FLAT = 0.5f;
int gPlan = NG_NORMAL;
int gPlanNextAt = 0;
int gPlanMineUntil = 0;
int gPlanExAt = -1;     // when the explorer last drew its strategy
int gPlanExTier = 1;    // our top tier then
bool gPlanHeader = false;

string NgName(int o)
{
	return ((o >= 0) && (o < NG_N)) ? NG_NAMES[o] : "NORMAL";
}

// GREED and TURTLE stay home; every other plan pushes as a team.
bool PlanPushes()
{
	return (gPlan != NG_NORMAL) && !PlanGreedy() && (gPlan != NG_TURTLE);
}

// SAY / THINK: what this seat is thinking, on his screen through dev_ai_thoughts.lua, only with apex_verbose (his
// local watch games; never in a hosted game -- his ruling: no plan announced in chat). Every 3 s the seat sends its
// state and its last events as "ai_think:<team>" lines to the unsynced LuaRules (ai.SendToLua).
int gSayOn = -1;
bool SayOn()
{
	if (gSayOn < 0)
		gSayOn = (ai.GetTunable("apex_verbose", TUNE_VERBOSE) > 0.f) ? 1 : 0;
	return gSayOn > 0;
}
array<string> gSayEv;
string gThinkPlans = "";
int gThinkAt = 0;
int gThinkSent = 0;
void Say(const string &in msg)
{
	if (!SayOn())
		return;
	gSayEv.insertLast("[" + Market::NnF(float(ai.frame) / 1800.f, 1) + "m] " + msg);
	if (gSayEv.length() > 8)
		gSayEv.removeAt(0);
	gThinkAt = 0;   // an event is shown at once
}
void ThinkTick()
{
	if (!SayOn() || (ai.frame < gThinkAt))
		return;
	gThinkAt = ai.frame + 3 * SECOND;
	const int ph = StrikePhase();
	const float army = Military::OurArmyM();
	string s = "ai_think:" + ai.teamId + "\n";
	s += "plan " + NgName(gPlan) + " | phase " + SK_NAMES[uint(ph)] + " | threat mod "
		+ Market::NnF(aiMilitaryMgr.GetAttackModMin(), 2) + "\n";
	s += "our ground army " + int(army) + " | theirs believed " + int(Military::FoeArmyM()) + " | eta "
		+ int(StrikeEta()) + "s | income " + int(Eco::MInc()) + " m/s | army share "
		+ Market::NnF(Brain::TargetShare(Brain::ARMY), 2) + "\n";
	if (gThinkPlans != "")
		s += gThinkPlans + "\n";
	for (uint i = 0; i < gSayEv.length(); ++i)
		s += gSayEv[i] + "\n";
	if (gThinkSent++ == 0)
		AiLog("apex: think-send t=" + ai.teamId + " first panel, " + s.length() + " chars");
	ai.SendToLua(s);
}

bool PlanGreedy()
{
	return (gPlan == NG_GREED) || (gPlan == NG_GREED_DEEP);
}

// The army we mean to hold. Greed may go below their army, and holds only
// while we SEE them passive -- blind or under attack, the full army returns.
float PlanArmyMult()
{
	if (gPlan == NG_RUSH)
		return 2.f;
	if (!PlanGreedy() || (Military::Stance() != int(Military::S_PASSIVE)))
		return 1.f;
	return (gPlan == NG_GREED_DEEP) ? 0.25f : 0.5f;
}

// The budget rows (Brain::Cat: 0 ARMY, 1 DEFENCE, 2 AIRDEF, 3 ECONOMY), on the
// contract budget.as's shares use: normalisation pays for a raise out of the rest.
float PlanShareMult(int c)
{
	if ((gPlan == NG_RUSH) && (c == 0))
		return StrikeArmyRaise() ? NG_MUL : 1.f;
	if ((gPlan == NG_TURTLE) && ((c == 1) || (c == 2)))
		return NG_MUL;
	if (PlanGreedy() && (c == 3))
		return NG_MUL;
	return 1.f;
}

float PlanAirMult()
{
	return (gPlan == NG_AIR) ? NG_MUL : 1.f;
}

float PlanMul(int sc)
{
	if ((gPlan == NG_T3) && (sc == SC_GANTRY))
		return NG_MUL;
	if ((gPlan == NG_MISSILE) && ((sc == SC_SILO) || (sc == SC_TACTICAL) || (sc == SC_JUNO)))
		return NG_MUL;
	if ((gPlan == NG_ARTY) && (sc == SC_LRPC))
		return NG_MUL;
	if ((gPlan == NG_AIR) && (sc == SC_AIRPLANT))
		return NG_MUL;
	return 1.f;
}

void PlanBoardWrite(bool leads)
{
	ai.SetTeamBoard(BOARD_PLAN, float(gPlan));
	ai.SetTeamBoard(BOARD_PLAN_UNTIL, float(gPlanMineUntil));
	ai.SetTeamBoard(BOARD_PLAN_LEAD, leads ? float(ai.teamId + 1) : 0.f);
}

// The team-air leader's ruling (Air::TairPlanEval): the plan and a fresh lease for every seat.
void PlanSet(int plan, const string why)
{
	const int was = gPlan;
	gPlan = plan;
	gPlanMineUntil = ai.frame + NG_HOLD_S * SECOND;
	PlanBoardWrite(false);
	if (was != plan)
		AiLog("apex: plan t=" + ai.teamId + " sets " + NgName(plan) + " (" + why + ")");
	if (was != plan)
		Say("plan -> " + NgName(plan) + " (" + why + ")");
}

// Greed, deep greed and turtle are played only when a player sets them (his 11-08: never in a 1v1, "probably never
// unless specifically chosen by a player"); a player's 1v1 against a greeding bot was "boring".
bool PlanPassive(int p)
{
	return (p == NG_GREED) || (p == NG_GREED_DEEP) || (p == NG_TURTLE);
}

void PlanNetDecide()
{
	if (ai.frame < gPlanNextAt)
		return;
	gPlanNextAt = ai.frame + 30 * SECOND;
	// ONE TEAM CHOICE (his 11-02): with personalities on, the team style IS the strategy and its plan stands for as long
	// as the style is held; the plan's own lease and net no longer re-pick under it (an ARTY plan ran under SCOUT).
	if (PersOn() && (ai.GetTunable("apex_plan_force", TUNE_PLAN_FORCE) < 0.f)) {
		const int s = int(ai.GetTeamBoard(PB_STYLE, 0.f)) - 1;
		if ((s >= 0) && (s < ST_N)) {
			const int p = (ST_PLAN[s] >= 0) ? ST_PLAN[s] : NG_NORMAL;
			if (p != gPlan)
				AiLog("apex: plan t=" + ai.teamId + " follows style " + StName(s) + " -> " + NgName(p));
			gPlan = p;
			return;
		}
	}
	NnExploreRoll();
	// step 2: every seat plays the pricer leader's choice (planprice.as PpChoose), no lease
	if (PlanFromPriceOn() && (ai.GetTunable("apex_plan_force", TUNE_PLAN_FORCE) < 0.f)) {
		int c = int(ai.GetTeamBoard(PP_CHOICE, -1.f));
		if (PlanPassive(c))
			c = NG_NORMAL;
		if (c >= 0) {
			if (c != gPlan)
				AiLog("apex: plan t=" + ai.teamId + " priced " + NgName(c));
			gPlan = c;
			return;
		}
	}
	// A strategy explorer, or a bot set to try strategies (a lobby option for
	// his multiplayer games), draws ONE strategy and leads its team with it;
	// a second explorer on the team follows the first.
	const bool explore = gNnPlanExplore || (ai.GetTunable("apex_plan_explore", TUNE_PLAN_EXPLORE) > 0.f);
	const bool live = ai.GetTeamBoard(BOARD_PLAN_UNTIL, -1.f) > float(ai.frame);
	const int lead = int(ai.GetTeamBoard(BOARD_PLAN_LEAD, 0.f)) - 1;
	const bool leads = explore && (!live || (lead < 0) || (lead == ai.teamId));
	if (live && !leads) {
		const int was = gPlan;
		gPlan = int(ai.GetTeamBoard(BOARD_PLAN, 0.f));
		if (gPlan != was)
			AiLog("apex: plan t=" + ai.teamId + " follows " + NgName(gPlan));
		if (explore)
			NnExploreSay(NgName(gPlan), "led by explorer team " + lead);
		return;
	}
	gPlanMineUntil = ai.frame + NG_HOLD_S * SECOND;
	// The explorer's strategy stands until our top tier rises, and at least one
	// hold; renewing the lease keeps allies on it, and it lapses if we die.
	const int tier = (OwnTopTier() > 1) ? OwnTopTier() : 1;
	if (leads && (gPlanExAt >= 0)
		&& ((tier <= gPlanExTier) || (ai.frame < gPlanExAt + NG_HOLD_S * SECOND))) {
		PlanBoardWrite(true);
		return;
	}
	const string why = !leads ? "clock" : ((gPlanExAt < 0) ? "first" : "tier");
	if (leads) {
		gPlanExAt = ai.frame;
		gPlanExTier = tier;
	}
	if (!gPlanHeader) {
		gPlanHeader = true;
		AiLog("apex: nnplan-schema v4 state=" + NN_STATE + " plan=" + NNG_PLAN + " opt=name,w,p opts=NORMAL,T3,MISSILE,ARTY,MASS,AIR,RUSH,GREED,TURTLE,GREED_DEEP");
	}
	array<float> st;
	NnState(null, st);
	AIFloat3 bp;
	float bR = 0.f, bM = 0.f;
	if (!Military::TurretTarget(bp, bR, bM))
		bM = 0.f;
	array<float> f;
	f.insertLast(aiEnemyMgr.GetEnemyCost(RT::STATIC));
	f.insertLast(Military::EnemyMassingThreat());
	f.insertLast(ArmyValue());
	f.insertLast(bM);
	f.insertLast(Eco::MInc());
	f.insertLast(Eco::EInc());
	f.insertLast(float(SuperHave(SC_GANTRY)));
	f.insertLast(float(SuperHave(SC_SILO)));
	f.insertLast(float(SuperHave(SC_LRPC)));
	f.insertLast(float(SuperHave(SC_TACTICAL) + SuperHave(SC_JUNO)));
	f.insertLast((Eco::MStor() > 1.f) ? (Eco::MCur() / Eco::MStor()) : 0.f);
	f.insertLast(float(ai.frame) / 1800.f);
	f.insertLast(float(Military::Stance()));
	f.insertLast(Military::RaidPressure());
	f.insertLast(Military::FreshMassingThreat());
	array<float> w(NG_N, NE2_EPS);
	const int ruleO = Air::TairRulePlan();
	w[ruleO] = 1.f;
	const float trust = NnHeadScore(NNG_ON, NNG_STATE, NNG_PLAN, NNG_S, NNG_O, NNG_H, NNG_XM, NNG_XS,
		NNG_W1, NNG_B1, NNG_W2, NNG_B2, NNG_WO, NNG_BO, NNG_TRUST, st, f, w);
	// An untrusted net's odds are only the NORMAL prior: the explorer then draws evenly.
	// a whole-team plan is strategy exploration: only its own roll draws one (his 10-09)
	const float flat = leads ? ((trust > 0.f) ? NG_EX_FLAT : 1.f) : 0.f;
	array<float> p(NG_N);
	gPlan = EcoDraw(ruleO, trust, w, p, flat);
	if (PlanPassive(gPlan)) {
		int best = NG_NORMAL;
		for (int o = 0; o < NG_N; ++o) {
			if (!PlanPassive(o) && (p[o] > p[best]))
				best = o;
		}
		AiLog("apex: plan-passive t=" + ai.teamId + " drew " + NgName(gPlan) + " -> " + NgName(best));
		for (int o = 0; o < NG_N; ++o) {
			if (PlanPassive(o))
				p[o] = 0.f;
		}
		gPlan = best;
	}
	if (PersOn() && (gStyle >= 0) && (ST_PLAN[gStyle] >= 0))
		gPlan = ST_PLAN[gStyle];
	const int force = int(ai.GetTunable("apex_plan_force", TUNE_PLAN_FORCE));
	const bool forced = (force >= 0) && (force < NG_N);
	if (forced) {
		gPlan = force;
		for (int o = 0; o < NG_N; ++o)
			p[o] = (o == force) ? 1.f : 0.f;
	}
	if ((gPlan == NG_RUSH) && RushQuit())
		gPlan = NG_NORMAL;
	PlanBoardWrite(leads);
	AiLog(EcoLine("nnplan", NgName(ruleO), (flat > 0.f) && !forced, trust, st, f, NG_NAMES, w, p, gPlan, why));
	if (!leads)
		return;
	AiLog("apex: nn-explore-plan t=" + ai.teamId + " plan=" + NgName(gPlan) + " p=" + NnF(p[gPlan], 3)
		+ " why=" + why + " tier=" + tier + " trust=" + NnF(trust, 2) + " flat=" + NnF(flat, 2)
		+ " discovery=" + (gNnPlanExplore ? 1 : 0));
	if (!gNnPlanExplore)
		return;
	if (why == "first")
		NnExploreSay(NgName(gPlan), "drawn at " + int(100.f * p[gPlan] + 0.5f) + "% odds, held until our tech tier rises");
	else
		AiLog("apex: plan-explorer t=" + ai.teamId + " tier " + tier + " reached, strategy now " + NgName(gPlan));
}

// HOW MANY AIR PLANTS while the plan is AIR: a continuous head, an absolute count
// (the rule's is 1), taken up to the next whole plant where it is used.
const string NNL_PLANT = "airPlants,mInc,eInc,bankFill,foeAirM,foeFighterM,foeAAM,ourBombers,ourFighters,minute";
const float NL_LO = 1.f, NL_HI = 3.f;   // his 10-11: 8 let an 8v8 bot stand up 5-8 basic air plants
float gAirPlantMax = 1.f;
int gAirPlantNextAt = 0;

void AirPlantNetDecide()
{
	if ((gPlan != NG_AIR) || (ai.frame < gAirPlantNextAt))
		return;
	gAirPlantNextAt = ai.frame + 30 * SECOND;
	array<float> st;
	NnState(null, st);
	array<float> f;
	f.insertLast(float(Air::Have(Air::gPlant1) + Air::Have(Air::gPlant2)));
	f.insertLast(Eco::MInc());
	f.insertLast(Eco::EInc());
	f.insertLast((Eco::MStor() > 1.f) ? (Eco::MCur() / Eco::MStor()) : 0.f);
	f.insertLast(aiEnemyMgr.GetEnemyCostFresh(RT::AIR));
	f.insertLast(Air::FoeFighterM());
	f.insertLast(Air::StrikeAACost());
	f.insertLast(float(Air::Bombers()));
	f.insertLast(float(Air::Fighters()));
	f.insertLast(float(ai.frame) / 1800.f);
	gAirPlantMax = NnValDecide("aplant", NNL_PLANT, NL_LO, NL_HI, 1.f, NNL_ON, NNL_STATE, NNL_S, NNL_O, NNL_H,
		NNL_XM, NNL_XS, NNL_W1, NNL_B1, NNL_W2, NNL_B2, NNL_WO, NNL_BO, NNL_TRUST, NNL_LO, NNL_HI, st, f);
}

// Another basic air plant is owed: the plan is AIR and we stand short of the net's count.
bool AirPlantOwed(int d)
{
	return (gPlan == NG_AIR) && AirPlant(d) && (PlantTier(d) == 1)
		&& (ComCountOf(d, CS_FINISHED) + ComCountManned(d, CS_FRAMED | CS_ORDERED) < int(ceil(gAirPlantMax)));
}

// WHICH AI IS PLAYING, said once a game in chat and by every bot in its log.
bool gVersionLogged = false;
void VersionBanner()
{
	if (!gVersionLogged) {
		gVersionLogged = true;
		AiLog("apex: version t=" + ai.teamId + " " + ai.GetAiVersion() + " nets=" + NNW_GAMES + " script=" + APEX_SCRIPT);
	}
	if ((ai.frame < 3 * SECOND) || gRosterAsked)
		return;
	gRosterAsked = true;
	// his 11-16: one line naming every AI of ours and its version, once a game; plain text from an AI is dropped,
	// /say reaches everyone
	const string s = ai.RosterLineOnce();
	if (s != "")
		ai.SendChat("/say " + s);
}
bool gRosterAsked = false;

// THE TEAM ARMY (his 10-11: mass at the front, then all attack together -- and it
// must not be able to flip-flop). One operation on the shared board, written only
// by the leader (lowest live team id), read by every seat. It only moves forward,
// MASS -> GO -> END; a new target or a re-mass is a NEW operation id, cancelling
// the old one. MASS: squads stage on one line toward the team's home centroid,
// out of the threat; GO when the gathered beat what stands there. GO ends only on
// an outcome held two reads: CLEARED (next goes straight on if still stronger) or
// SPENT (under half of them; next re-masses). The leader's hunt/strike picks the
// target; while an operation stands no seat's hunt or strike takes the focus.
const int BOARD_GATHER = 100, BOARD_GATHER_AT = 200;
const int BOARD_TA_OP = 2000, BOARD_TA_PHASE = 2001, BOARD_TA_X = 2002, BOARD_TA_Z = 2003, BOARD_TA_R = 2004;
const int BOARD_TA_HX = 2005, BOARD_TA_HZ = 2006, BOARD_TA_SINCE = 2007, BOARD_TA_KIND = 2008, BOARD_TA_STRIKES = 2009, BOARD_TA_SPENT = 2010, BOARD_TA_SEEN = 2011, BOARD_TA_NEED = 2012, BOARD_TA_ARRIVED = 2013;
const int BOARD_TA_HOMEX = 2100, BOARD_TA_HOMEZ = 2200, BOARD_TA_ATK = 2300, BOARD_TA_NEAR = 2400;
const int TA_NONE = 0, TA_MASS = 1, TA_GO = 2;
const array<string> TA_PHASES = {"NONE", "MASS", "GO"};
const array<string> TA_KINDS = {"-", "hunt", "strike", "line", "front", "expand"};
const float PUSH_STAND = 256.f;

bool TaFresh(int t)
{
	return float(ai.frame) - ai.GetTeamBoard(BOARD_GATHER_AT + t, -1e9f) < float(15 * SECOND);
}

int TaLeader()
{
	for (int t = 0; t < 64; ++t) {
		if (TaFresh(t))
			return t;
	}
	return ai.teamId;
}

int TaPhase() { return int(ai.GetTeamBoard(BOARD_TA_PHASE, 0.f)); }
int TaOp()    { return int(ai.GetTeamBoard(BOARD_TA_OP, 0.f)); }
bool TeamOpOn() { return TaPhase() != TA_NONE; }

AIFloat3 TaTarget(float &out r)
{
	r = ai.GetTeamBoard(BOARD_TA_R, 0.f);
	AIFloat3 fp(ai.GetTeamBoard(BOARD_TA_X, 0.f), 0.f, ai.GetTeamBoard(BOARD_TA_Z, 0.f));
	fp.y = ai.GetElevationAt(fp);
	return fp;
}

float TaSum(int base)
{
	float s = 0.f;
	for (int t = 0; t < 64; ++t) {
		if (TaFresh(t))
			s += ai.GetTeamBoard(base + t, 0.f);
	}
	return s;
}

// Where the team army is going in, while its operation is in GO.
bool PushGoAt(AIFloat3 &out at, float &out r)
{
	if (TaPhase() != TA_GO)
		return false;
	at = TaTarget(r);
	return r > 0.f;
}

// The id of the operation in GO, or -1: the air strikes with the land army (his 10-11).
int TeamGoOp()
{
	return (TaPhase() == TA_GO) ? TaOp() : -1;
}

// ALLIES BUILD ONE GANTRY TOGETHER (his 2026-10-07: "why make 8 gantries in an
// 8v8 when you can notice one of your allies is making one and if it isn't far
// away you can help them make it and then support what they build"). "Not far"
// is the walk against the time our whole build power would take to raise one.
array<float> gAllyGant;   // x, z, defId, unitId, progress: ally gantries, and every strategic frame still rising
int gAllyGantAt = -1;
int gAllyKeyAsks = 0;      // hands sent to an ally's important frame since the last log
int gAllyKeyLogAt = 0;
float gOwnBpRaw = 0.f;

void AllyGantScan()
{
	if ((gAllyGantAt >= 0) && (ai.frame < gAllyGantAt + 5 * SECOND))
		return;
	gAllyGantAt = ai.frame;
	gAllyGant.resize(0);
	const array<float>@ ab = ai.GetAllyBuilds();
	for (uint i = 0; (ab !is null) && (i + 4 < ab.length()); i += 5) {
		const int ad = int(ab[i + 2]);
		// the gantry (its frame and its production), and since his 11-12 every strategic frame: "allies help each
		// other with important buildings" -- silos, anti-nukes, guns, launchers, Junos, advanced air plants
		if (!IsGantryDef(ad) && !((SuperClassOf(ad) >= 0) && (ab[i + 4] < 1.f)))
			continue;
		for (uint k = 0; k < 5; ++k)
			gAllyGant.insertLast(ab[i + k]);
	}
	if (ai.frame >= gAllyKeyLogAt) {
		gAllyKeyLogAt = ai.frame + 60 * SECOND;
		if ((gAllyGant.length() > 0) || (gAllyKeyAsks > 0))
			AiLog("apex: ally-key t=" + ai.teamId + " frames=" + (gAllyGant.length() / 5) + " asks=" + gAllyKeyAsks);
		gAllyKeyAsks = 0;
	}
	gOwnBpRaw = 0.f;
	const array<int>@ own = OwnedDefs();
	for (uint oi = 0; oi < own.length(); ++oi) {
		const int d = own[oi];
		if (gOwnCount[d] > 0)
			gOwnBpRaw += float(gOwnCount[d]) * Catalog::gBuildPower[d];
	}
}

// Our hands on an ally's unit (the guard ledger holds our own bosses only).
array<Id> gAllyGuardU;
array<int> gAllyGuardB;
int gAssistAllyId = -1;

void AllyGuardNote(CCircuitUnit@ u, int allyId)
{
	gAllyGuardU.insertLast(u.id);
	gAllyGuardB.insertLast(allyId);
}

int AllyGuardsOn(int allyId)
{
	int n = 0;
	for (uint i = 0; i < gAllyGuardU.length(); ) {
		CCircuitUnit@ u = ai.GetTeamUnit(gAllyGuardU[i]);
		if ((u is null) || (u.task is null) || (int(u.task.GetBuildType()) != int(Task::BuildType::GUARD))) {
			gAllyGuardU.removeAt(i);
			gAllyGuardB.removeAt(i);
			continue;
		}
		if (gAllyGuardB[i] == allyId)
			++n;
		++i;
	}
	return n;
}

// The ally gantry this hand should serve, or -1 (gantry); else the nearest other important ally frame (his 11-12).
int AllyGantryFor(CCircuitUnit@ unit, AIFloat3 &out at, int &out def, float &out progress, bool gantry = true)
{
	if ((unit is null) || (unit.circuitDef is null))
		return -1;
	AllyGantScan();
	const int ud = int(unit.circuitDef.id);
	const AIFloat3 here = unit.GetPos(ai.frame);
	const float speed = Catalog::gSpeed[ud];
	int best = -1;
	float bestD = 0.f;
	for (uint i = 0; i + 4 < gAllyGant.length(); i += 5) {
		AIFloat3 p(gAllyGant[i], 0.f, gAllyGant[i + 1]);
		p.y = ai.GetElevationAt(p);
		const int gd = int(gAllyGant[i + 2]);
		if (IsGantryDef(gd) != gantry)
			continue;
		const float d = here.distance2D(p);
		const float ownS = (gOwnBpRaw > 0.f) ? (Catalog::gBuildTime[gd] / gOwnBpRaw) : 1e9f;
		if ((speed <= 0.f) || (d / speed > ownS))
			continue;
		if (!ai.CanDefReach(Catalog::Def(ud), here, p))
			continue;
		if ((best < 0) || (d < bestD)) {
			best = int(gAllyGant[i + 3]);
			bestD = d;
			at = p;
			def = gd;
			progress = gAllyGant[i + 4];
		}
	}
	return best;
}

}  // namespace Market
