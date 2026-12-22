namespace Military {

bool IsFodder(const CCircuitDef@ cdef)
{
	// Never a flyer: an air scout (Peeper, 39 metal, SCOUT role) passed the
	// cost+role test and the spam routing claimed it -- but spam is ground
	// fodder (spread, take fire, attack the fog); an air scout on that
	// pattern is just intel thrown away (apexearth: "air scouts -- those
	// don't count as spam"). Air:: owns everything that flies.
	return (cdef !is null) && (cdef.costM < FODDER_COST())
		&& !cdef.IsAbleToFly()
		&& cdef.IsRoleAny(Unit::Role::SCOUT.mask | Unit::Role::RAIDER.mask);
}

// True for the units DefaultMakeTask would route into Defend(ATTACK, ...).
// That is its default branch -- every role absent from its role->fight-type map,
// which is assault, skirmish and the custom roles bound to assault -- plus riot
// when no guard task can take the unit. Everything else keeps stock routing.
//
// Ground AA does NOT want massing. It was pulled in briefly (2026-08-14) to
// dodge CAntiAirTask's `rand() % terrainWidth/Height` blob positioning, but
// every AA-role def here (armjeth/corsent/legaabot, and the static
// armrl/corrl/legrl and armferret/cormadsam/legflak) is `onlytargetcategory
// VTOL` -- it cannot hit a ground unit at all. WantsMassing feeds the
// Defend->ATTACK pool (see below), so that put weapon-less units into an
// offensive ground push, where they died for nothing: apexearth watching
// live, 2026-08-14, "we've sent in those AA units to attack and they've been
// killed... worthless." Losing the blob-position fix costs less than that.
// Aircraft are excluded the same way: fighters keep FightType::AA because
// Air:: owns them, and a fighter parked in a ground squad cannot intercept.
bool WantsMassing(const CCircuitDef@ cdef)
{
	// A rolling bomb carries one explosion to one place; a squad of them dies
	// to one blast and waiting to form up spends the only asset it has.
	if (IsRollingBomb(cdef))
		return false;
	// apex-patch (local) 215 (spec docs/superpowers/specs/2026-12-21-apex-aha-join-army-design.md): THE STARLIGHT AND THE
	// SHARPSHOOTER ARE ARMY. Their role anti_heavy_ass is bound to SUPPORT, so they fell through to the stock support task,
	// which waits by the base until an attack or defence squad is open: seven Starlights stood at home while the team held
	// (user 2026-12-21: "why are there a bunch of starlights idle", "include both shapshooters and starlights").
	// ACCEPTED: their deaths now count in the army's loss figures, and any unit later given this role joins the army too.
	if (cdef.GetMainRole() == RT::AHA)   // not IsRoleAny: a def's role mask holds only the built-in roles
		return ai.GetTunable("apex_aha_mass", TUNE_AHA_MASS) > 0.f;
	if (cdef.IsRoleAny(Unit::Role::SCOUT.mask | Unit::Role::SUPPORT.mask))
		return false;
	const Type role = ai.GetBindedRole(cdef.GetMainRole());
	if (role == RT::RIOT)
		return aiMilitaryMgr.GetGuardTaskNum() == 0;
	if (role == RT::AA)
		return false;
	// RAIDERS RAID FOR THE WHOLE GAME, as stock BARb does (apexearth
	// 2026-08-30: "we need to adapt our raider stance to be more like stable
	// barbs raider usage. I believe we have clearly regressed there").
	//
	// This flipped to the massing pool at gHaveT2, on his earlier read that
	// raiders were "finding a way behind enemy lines... but there is no way
	// around". The measurement says the flip took the whole class: across 11
	// matches the elected-fight-type ledger held ZERO raid tasks and zero
	// attack tasks -- every raider became line army the moment our advanced
	// lab stood. apex_raider_massing restores the old behaviour at 1.
	// Raiders raid, the line holds (his 10-13): a raider is never held back to the body.
	if (role == RT::RAIDER)
		return Factory::gHaveT2
			&& (ai.GetTunable("apex_raider_massing", TUNE_RAIDER_MASSING) > 0.f);
	// Mobile artillery fights as the squads' back row: rows stand each def at
	// its own weapon range, siege attr fears proximity, and the front rows ARE
	// the allied vision a long gun needs (the whole family outranges its own
	// sight -- Hound 650/400, Sharpshooter 900/455). Solo CArtilleryTask can
	// elect only STATIC targets and travels alone, so a Hound crossed the map
	// blind and died acquiring its own los (apexearth 2026-08-29: "we don't
	// want them walking up blind getting into LOS range").
	if (role == RT::ARTY)
		return ai.GetTunable("apex_arty_mass", TUNE_ARTY_MASS) > 0.f;
	return (role != RT::AH) && (role != RT::BOMBER) && (role != RT::MINE)
		&& (role != RT::SUPER) && (role != RT::SCOUT) && (role != RT::SUPPORT);
}

IUnitTask@ AiMakeTask(CCircuitUnit@ unit)
{
	if (!ApexActive())
		return aiMilitaryMgr.DefaultMakeTask(unit);
	// One wrapper so every return below is recorded -- see NoteFightElection.
	const double _mt = Perf::T0();
	IUnitTask@ elected = MakeTaskInner(unit);
	Perf::Add("hk.maketask.military", _mt);
	NoteFightElection(unit, elected);
	return elected;
}

// WHICH BRANCH TOOK THE UNIT. "We hold no raid tasks" cannot say whether the
// raiders were never built, or were built and claimed by escort or cover duty
// on the way past -- and those are opposite fixes. Counted at the election,
// which is the only place the unit and the branch are both known.
array<string> gElectTag;
array<int>    gElectN;
int gNextElectLog = 0;

// Metal standing in cover pools, by unit: added at election, dropped when
// the unit is removed. There is no unit-by-id lookup, so the cost is kept.
array<int> gCoverId;
array<float> gCoverCost;
float gCoverHeldM = 0.f;

void NoteCover(CCircuitUnit@ unit)
{
	gCoverId.insertLast(unit.id);
	gCoverCost.insertLast(Catalog::gCostM[int(unit.circuitDef.id)]);
	gCoverHeldM += Catalog::gCostM[int(unit.circuitDef.id)];
}

void ForgetCover(int id)
{
	for (uint i = 0; i < gCoverId.length(); ++i) {
		if (gCoverId[i] == id) {
			gCoverHeldM -= gCoverCost[i];
			gCoverId.removeAt(i);
			gCoverCost.removeAt(i);
			return;
		}
	}
}

float CoverHeldM()
{
	return (gCoverHeldM > 0.f) ? gCoverHeldM : 0.f;
}

// Our share of the raider metal they have fielded; with the bound off, the
// coverage need alone decides, as before.
float CoverCapM()
{
	if (ai.GetTunable("apex_cover_by_raid", TUNE_COVER_BY_RAID) <= 0.f)
		return 1e9f;
	return EnemyCostOf(Unit::Role::RAIDER.type) * Market::AnswerShare();
}

IUnitTask@ NoteElect(const string tag, IUnitTask@ task)
{
	for (uint i = 0; i < gElectTag.length(); ++i) {
		if (gElectTag[i] == tag) {
			++gElectN[i];
			return task;
		}
	}
	gElectTag.insertLast(tag);
	gElectN.insertLast(1);
	return task;
}

void ElectCensus()
{
	if (ai.frame < gNextElectLog)
		return;
	gNextElectLog = ai.frame + 60 * SECOND;
	string msg = "apex: elect";
	for (uint i = 0; i < gElectTag.length(); ++i)
		msg += " " + gElectTag[i] + "=" + gElectN[i];
	msg += " | coverM=" + int(CoverHeldM()) + "/" + int(CoverCapM())
			+ " need=" + int(CoverNeedM());
	AiLog(Factory::T() + msg);
}

// T3 combat units lead as spearheads in C++ CAttackTask: they never turn back for what lies behind them
// (his 10-12). The tier is script's knowledge; marked once per def, the first time one is tasked.
array<int8> gSpearSeen;

void MarkSpearhead(const CCircuitDef@ cdef)
{
	const int d = int(cdef.id);
	if (int(gSpearSeen.length()) <= d)
		gSpearSeen.resize(d + 1);
	if (gSpearSeen[d] != 0)
		return;
	const bool spear = cdef.IsMobile() && !cdef.IsAbleToFly() && (Catalog::gPower[d] > 1.f)
		&& !Catalog::gBuilder[d] && (Market::DefTier(d) >= 3);
	gSpearSeen[d] = spear ? 1 : -1;
	if (!spear)
		return;
	CCircuitDef@ md = ai.GetCircuitDef(cdef.id);
	if (md !is null)
		md.SetSpearhead(true);
	AiLog(Factory::T() + "apex: spearhead " + cdef.GetName());
}

// SPAM IS SENT, NOT COMMANDED (apex_spam_send; his 10-24, watching a smart BARb: "a factory set up to send units to
// the enemy base... The units never ever get a new move order. Just sent off to be fodder"). Canis River 10-23: the
// other side made 435 Fleas, 880 Goblins and 768 Grunts after minute 20; ours made ~290 Rovers, and every one joined
// the stock army. In the spam phase a fodder unit gets one MOVE order at their nearest start area and is held in the
// idle task after it -- which gives no orders -- so nothing re-tasks it. Its retreat is zeroed with the other fodder.
// A fight order stopped at first contact: half died nearer our own start (4 games, 10-24); a move runs on and shoots.
array<int> gSpamSentAt;
int gSpamSent = 0;
int gSpamLogAt = 0;
bool SpamSendOn()
{
	return ai.GetTunable("apex_spam_send", TUNE_SPAM_SEND) > 0.f;
}
void SpamNoteDeath(CCircuitUnit@ unit)
{
	const int id = int(unit.id);
	if ((id >= 0) && (id < int(gSpamSentAt.length())))
		gSpamSentAt[uint(id)] = 0;
}
// THE SENT, WATCHED: a unit that covers under a quarter of its own speed over a third of apex_stuck_secs (the stuck
// rule's own test) is stuck on a shore or done at a base with nothing left; it takes the next reachable base.
array<int> gSpamWId;
array<AIFloat3> gSpamWAt;
array<int> gSpamWSince;
array<int> gSpamWTry;
array<AIFloat3> gSpamWShell;   // the shell point each sent unit was last sent to
uint gSpamWNext = 0;
int gSpamResent = 0;
void SpamWatchAdd(int id, const AIFloat3& in at)
{
	gSpamWId.insertLast(id);
	gSpamWAt.insertLast(at);
	gSpamWSince.insertLast(ai.frame);
	gSpamWTry.insertLast(0);
	gSpamWShell.insertLast(AIFloat3(-1.f, 0.f, -1.f));
}
// the destination for this unit, the k-th try: the first base it can reach within its own weapon's range
bool SpamPick(CCircuitUnit@ unit, const AIFloat3& in here, int k, AIFloat3& out to)
{
	const int id = int(unit.id);
	CCircuitDef@ d = (unit.circuitDef !is null) ? Catalog::Def(int(unit.circuitDef.id)) : null;
	const float rng = (d !is null) && (Catalog::gLandRange[int(d.id)] > 0.f) ? Catalog::gLandRange[int(d.id)] : 100.f;
	const int n = int(gSpamDest.length());
	for (int t = 0; t < n; ++t) {
		const AIFloat3 c = gSpamDest[uint((id * 7919 + k + t) % n)];
		if (OnMap(c) && ai.CanDefReachAt(d, here, c, rng)) {
			to = c;
			const float a = float((id * 137 + k * 53) % 360) * 0.0174533f;
			const float j = 60.f + float((id * 37 + k * 71) % 240);
			const AIFloat3 c2 = c + AIFloat3(cos(a) * j, 0.f, sin(a) * j);
			if (OnMap(c2) && ai.CanDefReachAt(d, here, c2, rng))
				to = c2;
			return true;
		}
	}
	to = ai.GetNearestEnemyBox(here);
	if (!OnMap(to))
		to = Front::FoeAnchor();
	return OnMap(to);
}
void SpamWatch()
{
	const uint n = gSpamWId.length();
	if (n == 0)
		return;
	const int win = int(ai.GetTunable("apex_stuck_secs", TUNE_STUCK_SECS) / 3.f * float(SECOND));
	// a tenth of the watched per call, one pass in ten calls
	uint steps = n / 10 + 1;
	while ((steps-- > 0) && (gSpamWId.length() > 0)) {
		if (gSpamWNext >= gSpamWId.length())
			gSpamWNext = 0;
		const uint i = gSpamWNext;
		CCircuitUnit@ u = ai.GetTeamUnit(gSpamWId[i]);
		if ((u is null) || (u.circuitDef is null)) {
			gSpamWId.removeAt(i);
			gSpamWAt.removeAt(i);
			gSpamWSince.removeAt(i);
			gSpamWTry.removeAt(i);
			gSpamWShell.removeAt(i);
			continue;
		}
		++gSpamWNext;
		// SPAM ALREADY OUT GOES TOO (his 11-07: "any existing spam we have to just be redirected at whatever artillery
		// might be [shooting] us ... reusing what existing resources you have"): a sent unit within reach of a live
		// shell point moves to it, once per point.
		{
			const AIFloat3 up = u.GetPos(ai.frame);
			AIFloat3 st;
			if (SpamShellPick(u, up, st) && (gSpamWShell[i].distance2D(st) > 300.f)) {
				gSpamWShell[i] = st;
				u.CmdMoveTo(st);
				SpamShellLog(u, st, true);
				gSpamWAt[i] = up;
				gSpamWSince[i] = ai.frame;
				continue;
			}
		}
		if (ai.frame - gSpamWSince[i] < win)
			continue;
		const AIFloat3 p = u.GetPos(ai.frame);
		const float need = 0.25f * Catalog::gSpeed[int(u.circuitDef.id)] * float(ai.frame - gSpamWSince[i]) / float(SECOND);
		const bool moved = p.distance2D(gSpamWAt[i]) >= need;
		gSpamWAt[i] = p;
		gSpamWSince[i] = ai.frame;
		if (moved)
			continue;
		SpamDestBuild(p);
		AIFloat3 to;
		if (!SpamPick(u, p, ++gSpamWTry[i], to))
			continue;
		u.CmdMoveTo(to);
		++gSpamResent;
	}
}
// WHERE SPAM GOES: one start box holds a whole team's bases (an 8v8's eight), so the nearest box sent every unit to
// one point. The destinations are the enemy bases seen -- their buildings in 800-elmo cells, the 12 richest --
// else a 3x3 grid over their start box; each unit takes one by its id and a point of its own within 300 of it,
// so they split over the bases and do not stack where they stop.
array<AIFloat3> gSpamDest;
int gSpamDestAt = -1;
bool gSpamDestSeen = false;
void SpamDestBuild(const AIFloat3& in from)
{
	if (ai.frame < gSpamDestAt)
		return;
	gSpamDestAt = ai.frame + 10 * SECOND;
	gSpamDest.resize(0);
	array<int> key;
	array<float> m;
	array<float> sx;
	array<float> sz;
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if ((d <= 0) || (d > Catalog::gDefCount) || Catalog::gMobile[d])
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
		if (!OnMap(p))
			continue;
		const int k = int(p.x / 800.f) * 1000 + int(p.z / 800.f);
		int j = key.find(k);
		if (j < 0) {
			key.insertLast(k);
			m.insertLast(0.f);
			sx.insertLast(0.f);
			sz.insertLast(0.f);
			j = int(key.length()) - 1;
		}
		const float c = Catalog::gCostM[d];
		m[uint(j)] += c;
		sx[uint(j)] += p.x * c;
		sz[uint(j)] += p.z * c;
	}
	for (uint n = 0; (n < 12) && (key.length() > 0); ++n) {
		uint b = 0;
		for (uint j = 1; j < key.length(); ++j) {
			if (m[j] > m[b])
				b = j;
		}
		if (m[b] <= 0.f)
			break;
		gSpamDest.insertLast(AIFloat3(sx[b] / m[b], 0.f, sz[b] / m[b]));
		m[b] = 0.f;
	}
	gSpamDestSeen = gSpamDest.length() > 0;
	if (gSpamDestSeen)
		return;
	const AIFloat3 lo = ai.GetNearestEnemyBoxMin(from);
	const AIFloat3 hi = ai.GetNearestEnemyBoxMax(from);
	if (OnMap(lo) && OnMap(hi)) {
		for (int a = 1; a <= 3; ++a) {
			for (int b = 1; b <= 3; ++b) {
				const AIFloat3 p(lo.x + (hi.x - lo.x) * 0.25f * float(a), 0.f, lo.z + (hi.z - lo.z) * 0.25f * float(b));
				if (OnMap(p))
					gSpamDest.insertLast(p);
			}
		}
	}
}

// 0 not spam, 1 sent now, 2 sent before (held)
// SPAM AT WHAT SHELLS US (his 11-07: "if you can't directly contest the thing that's shooting at you, ... send spam
// at it ... I have maybe 2000 metal worth of things around here, I can toss a 50 metal unit at it repeatedly and then
// I won't lose those structures"; "its really good for delaying and buying time"). Fodder moves to the
// nearest live point fire on our structures came from (the DLL's shell points, seen shooter or estimated), when the
// structure hit there is worth more than the fodder and it can get there. apex_spam_shell.
// Spam buys time only if it gets there while the fire lasts: a point is taken within this much of the unit's travel.
const float SPAM_SHELL_REACH_S = 30.f;
int gSpamShellN = 0;
int gSpamShellRedirN = 0;
bool SpamShellPick(CCircuitUnit@ unit, const AIFloat3& in here, AIFloat3& out to)
{
	if (ai.GetTunable("apex_spam_shell", TUNE_SPAM_SHELL) <= 0.f)
		return false;
	const int n = aiMilitaryMgr.GetShellPointCount();
	if (n <= 0)
		return false;
	CCircuitDef@ d = Catalog::Def(int(unit.circuitDef.id));
	const float rng = (Catalog::gLandRange[int(d.id)] > 0.f) ? Catalog::gLandRange[int(d.id)] : 100.f;
	const float reach = Catalog::gSpeed[int(d.id)] * SPAM_SHELL_REACH_S;
	float bestD = -1.f;
	for (int i = 0; i < n; ++i) {
		const AIFloat3 p = aiMilitaryMgr.GetShellPointAt(i);
		if (!OnMap(p) || (aiMilitaryMgr.GetShellPointStake(i) <= unit.circuitDef.costM))
			continue;
		const float dd = here.distance2D(p);
		if ((dd > reach) || ((bestD >= 0.f) && (dd >= bestD)) || !ai.CanDefReachAt(d, here, p, rng))
			continue;
		bestD = dd;
		to = p;
	}
	return bestD >= 0.f;
}

int gSpamShellLogAt = 0;
void SpamShellLog(CCircuitUnit@ unit, const AIFloat3& in to, bool redirect)
{
	if (redirect)
		++gSpamShellRedirN;
	else
		++gSpamShellN;
	if (ai.frame < gSpamShellLogAt)
		return;
	gSpamShellLogAt = ai.frame + 30 * SECOND;
	AiLog(Factory::T() + "apex: spam-shell t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
		+ " -> " + int(to.x) + "," + int(to.z) + (redirect ? " redirected" : " new")
		+ " new=" + gSpamShellN + " redirected=" + gSpamShellRedirN);
}

int SpamSend(CCircuitUnit@ unit, const CCircuitDef@ cdef)
{
	// while the T1 lab is still the ground army (no T2 land plant), its Pawns and Grunts are the army, not spam
	// apex-patch (local) 214: a T1 land unit a floating seat finishes goes the same way (Market::FcySends), the fodder cost bar aside.
	if (!SpamSendOn() || !SpamPhase() || (Market::TopOwnLandPlantTier() < 2) || !(IsFodder(cdef) || Market::FcySends(cdef)))
		return 0;
	const int id = int(unit.id);
	if (id < 0)
		return 0;
	if (id >= int(gSpamSentAt.length()))
		gSpamSentAt.resize(uint(id + 1024));
	if (gSpamSentAt[uint(id)] > 0)
		return 2;
	const AIFloat3 here = unit.GetPos(ai.frame);
	AIFloat3 to;
	const bool shell = SpamShellPick(unit, here, to);
	if (!shell) {
		SpamDestBuild(here);
		if (!SpamPick(unit, here, 0, to))
			return 0;
	}
	if (IsFodder(cdef))   // apex-patch (local) 214: a unit sent only because its seat floats does not turn its def into fodder
		NotePostureDef(cdef, true);
	// Under the stock army a combat def's script orders are dropped (StockDropUnit): both first tests sent nothing.
	unit.SetScriptFree(true);
	unit.CmdMoveTo(to);
	if (shell)
		SpamShellLog(unit, to, false);
	gSpamSentAt[uint(id)] = ai.frame + 1;
	SpamWatchAdd(id, here);
	++gSpamSent;
	if (ai.frame >= gSpamLogAt) {
		gSpamLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: spam-send t=" + ai.teamId + " " + cdef.GetName() + " #" + id
			+ " to=" + int(to.x) + "," + int(to.z) + " sent=" + gSpamSent + " resent=" + gSpamResent
			+ " watched=" + gSpamWId.length() + " dests=" + gSpamDest.length()
			+ (gSpamDestSeen ? " (seen bases)" : " (box grid)"));
	}
	return 1;
}

// THE ESCORT DUTY, one test for our layers and the stock army (free: the unit leaves stock control while on it)
IUnitTask@ EscortElect(CCircuitUnit@ unit, const CCircuitDef@ cdef, bool free)
{
	if (!(Market::EscortWorthy(int(cdef.id)) || Market::FighterEscortWorthy(int(cdef.id)))
		|| (ai.GetTunable("apex_con_escort", TUNE_CON_ESCORT) <= 0.f))
		return null;
	// A unit back in the election is no longer guarding anyone (retreat,
	// aborted task); its pairing dropped only on death, so its worker
	// read escorted by nobody for the rest of the game.
	const int was = Market::EscortOf(unit.id);
	if (was >= 0) {
		CCircuitUnit@ w = ai.GetTeamUnit(was);
		IUnitTask@ ot = unit.task;
		AiLog(Factory::T() + "apex: escort-off " + cdef.GetName() + " #" + unit.id
			+ " from #" + was
			+ " task=" + ((ot is null) ? -1 : int(ot.GetType()))
			+ " dist=" + ((w is null) ? -1 : int(unit.GetPos(ai.frame).distance2D(w.GetPos(ai.frame))))
			+ " wTask=" + (((w is null) || (w.task is null)) ? -1 : int(w.task.GetType()))
			+ " wBt=" + (((w is null) || (w.task is null) || (w.task.GetType() != Task::Type::BUILDER)) ? -1 : int(w.task.GetBuildType())));
	}
	Market::EscortGone(unit.id);
	CCircuitUnit@ vip = Market::EscortNeeded(unit);
	if (vip is null)
		return null;
	if (free)
		unit.SetScriptFree(true);
	IUnitTask@ eg = JwJoinable(aiMilitaryMgr.Enqueue(TaskF::Guard(vip)), unit);
	if (eg is null) {
		if (free)
			unit.SetScriptFree(false);
		Market::EscortGone(unit.id);
		return null;
	}
	AiLog(Factory::T() + "apex: " + cdef.GetName() + " #" + unit.id
		+ " escorts " + vip.circuitDef.GetName() + " #" + vip.id);
	return eg;
}

// apex-patch (local) 99q: MOBILE ANTI-NUKES ARE POSTED, NOT ELECTED. By rank (unit id) among ours of the kind:
// land, every other one at the front point (99m's heavy patrol point), the rest round our base and ally bases;
// naval, the nuke share guards our costliest armed ship (the fleet), the rest sit at our shipyards. Held units
// stay idle and re-ask, so each re-ask re-checks the post.
array<int> gMaPostId;
array<string> gMaPostTag;
array<int> gMaOrdId;
array<int> gMaOrdAt;
array<AIFloat3> gMaOrdPos;

bool MobAnMine(CCircuitUnit@ unit)
{
	if ((unit is null) || (unit.circuitDef is null) || !Market::MobAnOn())
		return false;
	const int maU = int(unit.circuitDef.id);
	return Catalog::gMobile[maU] && Catalog::gAntiNuke[maU] && !Catalog::gBuilder[maU];
}

void MobAnNote(CCircuitUnit@ unit, const string& in tag, const AIFloat3& in at)
{
	const int maI = gMaPostId.find(int(unit.id));
	if ((maI >= 0) && (uint(maI) < gMaPostAt.length()))
		gMaPostAt[uint(maI)] = at;   // 99t
	if ((maI >= 0) && (gMaPostTag[uint(maI)] == tag))
		return;
	if (maI < 0) {
		gMaPostId.insertLast(int(unit.id));
		gMaPostTag.insertLast(tag);
		gMaPostAt.insertLast(at);   // 99t
	} else {
		gMaPostTag[uint(maI)] = tag;
	}
	AiLog(Factory::T() + "apex: mobile-an t=" + ai.teamId + " id=" + unit.id + " def=" + unit.circuitDef.GetName()
		+ " post=" + tag + " at=" + int(at.x) + "," + int(at.z));
}

CCircuitUnit@ MobAnFlagship()
{
	CCircuitUnit@ maFs = null;
	float maFsM = 0.f;
	const array<int>@ maOwn = Market::OwnedDefs();
	for (uint oi = 0; oi < maOwn.length(); ++oi) {
		const int od = maOwn[oi];
		if (!Catalog::gMobile[od] || !Market::IsNavyDef(od) || Catalog::gBuilder[od] || Catalog::gAntiNuke[od]
			|| (Catalog::gDps[od] <= 0.f) || (Catalog::gCostM[od] <= maFsM))
			continue;
		array<CCircuitUnit@>@ maUs = ai.GetOwnUnitsOfDef(Catalog::Def(od), Builder::gHomePos, 0.f);
		if (maUs is null)
			continue;
		for (uint j = 0; j < maUs.length(); ++j) {
			if (maUs[j] !is null) {
				@maFs = maUs[j];
				maFsM = Catalog::gCostM[od];
				break;
			}
		}
	}
	return maFs;
}

// apex-patch (local) 99t: THE SPREAD SHARE GOES WHERE THERE IS NO COVER (user 2026-12-10: "used to try to cover AN
// gaps where allied units are without coverage"). Anti-nukes near each point: our static ones, allies' static ones,
// and our other mobile ones at their posts.
array<AIFloat3> gMaPostAt;

int MaCover(const AIFloat3& in at, int selfId)
{
	const float mcR = ai.GetTunable("apex_anti_cover", TUNE_ANTI_COVER);
	int mcN = 0;
	const array<int>@ mcOwn = Market::OwnedDefs();
	for (uint oi = 0; oi < mcOwn.length(); ++oi) {
		const int mcD = mcOwn[oi];
		if (!Catalog::gAntiNuke[mcD] || Catalog::gMobile[mcD])
			continue;
		array<CCircuitUnit@>@ mcUs = ai.GetOwnUnitsOfDef(Catalog::Def(mcD), at, mcR);
		if (mcUs !is null)
			mcN += int(mcUs.length());
	}
	for (uint s = 0; s < Market::gAllyStPos.length(); ++s) {
		const int mcSd = Market::gAllyStDef[s];
		if (Catalog::ValidId(mcSd) && Catalog::gAntiNuke[mcSd] && !Catalog::gMobile[mcSd]
			&& (Market::gAllyStPos[s].distance2D(at) <= mcR))
			++mcN;
	}
	for (uint q = 0; q < gMaPostId.length(); ++q) {
		if ((gMaPostId[q] == selfId) || (q >= gMaPostAt.length()) || (ai.GetTeamUnit(Id(gMaPostId[q])) is null))
			continue;
		if (gMaPostAt[q].distance2D(at) <= mcR)
			++mcN;
	}
	return mcN;
}

// The least-covered point; the unit's own post wins ties (no flapping), then slot order by unit id.
uint MaLeast(const array<AIFloat3>& in mlPts, CCircuitUnit@ unit, int& out mlCov)
{
	Market::AllyStaticsSync();
	const int mlSelf = int(unit.id);
	const int mlI = gMaPostId.find(mlSelf);
	const bool mlHad = (mlI >= 0) && (uint(mlI) < gMaPostAt.length());
	const uint mlN = mlPts.length();
	uint mlBest = uint(mlSelf) % mlN;
	int mlBestC = MaCover(mlPts[mlBest], mlSelf);
	for (uint k = 1; k < mlN; ++k) {
		const uint mlJ = (uint(mlSelf) + k) % mlN;
		const int mlC = MaCover(mlPts[mlJ], mlSelf);
		if (mlC < mlBestC) {
			mlBest = mlJ;
			mlBestC = mlC;
		}
	}
	if (mlHad) {
		for (uint k = 0; k < mlN; ++k) {
			if ((mlPts[k].distance2D(gMaPostAt[uint(mlI)]) < 300.f) && (MaCover(mlPts[k], mlSelf) <= mlBestC)) {
				mlBest = k;
				break;
			}
		}
	}
	mlCov = MaCover(mlPts[mlBest], mlSelf);
	return mlBest;
}

// apex-patch (local) 99zzzzzz: EVERY MOBILE ANTI-NUKE FOLLOWS THE FRONT (his 12-11: "i want them to follow the front
// and creep up"; "All follow the front"). Land ones stand apex_an_front_back behind a ground squad near the front,
// spread over those squads by rank; ships all guard the fleet. ACCEPTED: a base with no static anti-nuke is bare.
bool MobAnFrontOn()
{
	return ai.GetTunable("apex_an_front", TUNE_AN_FRONT) > 0.f;
}

bool MobAnFrontPost(CCircuitUnit@ unit, AIFloat3& out post)
{
	post = Builder::gHomePos;
	if (!Builder::gHomeSet)
		return false;
	AIFloat3 mfFront;
	const float mfFf = Builder::ArmyFront(mfFront);
	if ((mfFf < 0.f) || !OnMap(mfFront))
		return false;
	array<AIFloat3> mfAt;
	array<float> mfFwd;
	for (uint mfI = 0; mfI < gSquads.length(); ++mfI) {
		IUnitTask@ mfT = gSquads[mfI];
		if ((mfT is null) || mfT.IsDead())
			continue;
		const int mfFt = mfT.GetFightType();
		if ((mfFt != Task::FightType::ATTACK) && (mfFt != Task::FightType::RAID) && (mfFt != Task::FightType::DEFEND)
			&& (mfFt != Task::FightType::SIEGE) && (mfFt != Task::FightType::ARTY) && (mfFt != Task::FightType::MELEE))
			continue;
		array<CCircuitUnit@>@ mfUs = mfT.GetUnits();
		if (mfUs is null)
			continue;
		float mfSx = 0.f, mfSz = 0.f;
		int mfN = 0;
		bool mfWet = false;   // review 99zzzzzz: a fleet's centre is water, unreachable for a land anti-nuke
		for (uint mfK = 0; mfK < mfUs.length(); ++mfK) {
			if ((mfUs[mfK] is null) || (mfUs[mfK].circuitDef is null) || Catalog::gFlyer[int(mfUs[mfK].circuitDef.id)])
				continue;
			if (Market::IsNavyDef(int(mfUs[mfK].circuitDef.id))) {
				mfWet = true;
				break;
			}
			const AIFloat3 mfP = mfUs[mfK].GetPos(ai.frame);
			mfSx += mfP.x;
			mfSz += mfP.z;
			++mfN;
		}
		if (mfWet || (mfN < 2))
			continue;
		const AIFloat3 mfCen(mfSx / float(mfN), 0.f, mfSz / float(mfN));
		if (!OnMap(mfCen))
			continue;
		const float mfF = ForwardFraction(mfCen);
		if (mfF < 0.5f * mfFf)
			continue;
		uint mfJ = 0;   // most forward first
		while ((mfJ < mfFwd.length()) && (mfFwd[mfJ] >= mfF))
			++mfJ;
		mfFwd.insertAt(mfJ, mfF);
		mfAt.insertAt(mfJ, mfCen);
	}
	if (mfAt.length() == 0)
		return false;   // review 99zzzzzz: no land squad near the front -- home (the army front may be a fleet)
	AIFloat3 mfC = mfAt[0];
	{
		uint mfRank = 0;   // by id among our living front-posted ones, so a death shifts only those above it
		for (uint mfQ = 0; mfQ < gMaPostId.length(); ++mfQ) {
			if ((gMaPostId[mfQ] < int(unit.id)) && (gMaPostTag[mfQ] == "front")
				&& (ai.GetTeamUnit(Id(gMaPostId[mfQ])) !is null))
				++mfRank;
		}
		mfC = mfAt[mfRank % mfAt.length()];
	}
	const float mfBack = ai.GetTunable("apex_an_front_back", TUNE_AN_FRONT_BACK);
	const float mfD = mfC.distance2D(Builder::gHomePos);
	if (mfD <= mfBack)
		return true;
	const float mfS = mfBack / mfD;
	post.x = mfC.x + mfS * (Builder::gHomePos.x - mfC.x);
	post.z = mfC.z + mfS * (Builder::gHomePos.z - mfC.z);
	return OnMap(post);
}

// apex-patch (local) 121: MOBILE ANTI-NUKES COVER THE DEFENDED FRONT LINE (user 2026-12-18: "post to the defended
// front line, but only enough that their coverage covers the front, so they are not too close and susceptible to
// raids"). 99zzzzzz followed a squad at least half as far out as the army's furthest tenth, which the raiders set:
// most squads failed the bar and the anti-nuke walked home (t0 changed post 54 times). Each land one now takes a
// share of our own sector of the front line (Front: the territory edge facing the enemy, stamped from buildings),
// split by sideways position and rank, and stands as far back from it as its interception radius still covers the
// share, never closer than apex_an_line_min_back; with no line it keeps its last post.
// Spec: docs/superpowers/specs/2026-12-18-apex-an-line-design.md.
// ACCEPTED: static and allied anti-nukes are not counted; more anti-nukes than front cells share a group.
array<int> gAlId;
array<string> gAlWhy;
array<AIFloat3> gAlAt;
array<int> gAlLogAt;

bool MobAnLineOn()
{
	return ai.GetTunable("apex_an_line", TUNE_AN_LINE) > 0.f;
}

// The post for this unit's share of the line; false when there is no usable line, radius or post.
bool MobAnLinePost(CCircuitUnit@ unit, AIFloat3& out post, string& out why, string& out info)
{
	post = Builder::gHomePos;
	why = "home";
	info = "";
	if (!Builder::gHomeSet)
		return false;
	const float alR = Catalog::gAntiR[int(unit.circuitDef.id)];
	if (alR <= 0.f)
		return false;
	array<AIFloat3> alCells;
	AIFloat3 alFwd = Front::gFoeMid - Front::gOurMid;
	alFwd.y = 0.f;
	if (Front::gFoeKnown && (alFwd.SqLength2D() >= 1.f)) {
		const uint alN = Front::gPerim.length();
		for (uint alK = 0; (alK < alN) && (alK < Front::gEdge.length()) && (alK < Front::gMine.length()); ++alK)
			if ((Front::gEdge[alK] == int(Front::Edge::FRONT)) && Front::gMine[alK])
				alCells.insertLast(Front::gPerim[alK]);
	}
	bool alLane = false;
	if (alCells.length() == 0) {
		AIFloat3 alL;
		if (!Front::LaneFront(alL))
			return false;
		alCells.insertLast(alL);
		alLane = true;
		alFwd = alL - Builder::gHomePos;
		alFwd.y = 0.f;
		if (alFwd.SqLength2D() < 1.f)
			return false;
	}
	alFwd.SafeNormalize2D();
	const AIFloat3 alSide(-alFwd.z, 0.f, alFwd.x);
	// rank by id among our living land mobile anti-nukes (navy ones are posted fleet or yard)
	uint alRank = 0, alCount = 1;
	for (uint alQ = 0; alQ < gMaPostId.length(); ++alQ) {
		if (gMaPostId[alQ] == int(unit.id))
			continue;
		CCircuitUnit@ alO = ai.GetTeamUnit(Id(gMaPostId[alQ]));
		if ((alO is null) || (alO.circuitDef is null) || Market::IsNavyDef(int(alO.circuitDef.id)))
			continue;   // review 121: by def, not tag (a ship with no yard is posted "base")
		++alCount;
		if (gMaPostId[alQ] < int(unit.id))
			++alRank;
	}
	// the cells in sideways order, cut into contiguous groups, one per anti-nuke
	array<float> alKey;
	array<AIFloat3> alSorted;
	for (uint alK = 0; alK < alCells.length(); ++alK) {
		const float alS = alCells[alK].x * alSide.x + alCells[alK].z * alSide.z;
		uint alJ = 0;
		while ((alJ < alKey.length()) && (alKey[alJ] <= alS))
			++alJ;
		alKey.insertAt(alJ, alS);
		alSorted.insertAt(alJ, alCells[alK]);
	}
	const uint alCellN = alSorted.length();
	const uint alGroups = (alCount < alCellN) ? alCount : alCellN;
	const uint alG = alRank % alGroups;
	const uint alFrom = (alG * alCellN) / alGroups;
	const uint alTo = ((alG + 1) * alCellN) / alGroups;
	float alCx = 0.f, alCz = 0.f;
	for (uint alK = alFrom; alK < alTo; ++alK) {
		alCx += alSorted[alK].x;
		alCz += alSorted[alK].z;
	}
	const float alGn = float(alTo - alFrom);
	const AIFloat3 alC(alCx / alGn, 0.f, alCz / alGn);
	float alW = 0.f;
	for (uint alK = alFrom; alK < alTo; ++alK) {
		const float alD = alSorted[alK].distance2D(alC);
		if (alD > alW)
			alW = alD;
	}
	const float alRc = alR * ai.GetTunable("apex_an_line_cover", TUNE_AN_LINE_COVER);
	const float alMin = ai.GetTunable("apex_an_line_min_back", TUNE_AN_LINE_MIN_BACK);
	// home already covers the share: stay home
	bool alHomeCov = true;
	for (uint alK = alFrom; (alK < alTo) && alHomeCov; ++alK)
		alHomeCov = alSorted[alK].distance2D(Builder::gHomePos) <= alRc;
	// review 121: how far the share's centre stands ahead of home along the forward axis; no post goes behind home
	const AIFloat3 alAhead = alC - Builder::gHomePos;
	const float alHomeBack = alAhead.x * alFwd.x + alAhead.z * alFwd.z;
	float alBack = alMin;
	if (alHomeCov) {
		post = Builder::gHomePos;
		why = "homecov";
		alBack = (alHomeBack > 0.f) ? alHomeBack : 0.f;
	} else {
		why = alLane ? "lane" : "line";
		if (alW < alRc)
			alBack = sqrt(alRc * alRc - alW * alW);
		else
			why = "part";
		if (alBack < alMin)
			alBack = alMin;
		if ((alHomeBack > alMin) && (alBack > alHomeBack))
			alBack = alHomeBack;
		post = alC - alFwd * alBack;
		post.y = 0.f;
		if (!OnMap(post))
			return false;
	}
	int alCov = 0;
	for (uint alK = alFrom; alK < alTo; ++alK)
		if (alSorted[alK].distance2D(post) <= alR)
			++alCov;
	info = " rank=" + alRank + "/" + alCount + " cells=" + (alTo - alFrom) + "/" + alCellN + " w=" + int(alW)
		+ " R=" + int(alR) + " back=" + int(alBack) + " cov=" + alCov + "/" + (alTo - alFrom);
	return true;
}

// apex-patch (local) 137: LAND MOBILE ANTI-NUKES FOLLOW THE ARMY (user 2026-12-18, asked what they protect: "Follow
// the army"). 121 posted them ~1000 behind our own territory edge, which sits by the base: t0 and t15 stood at home,
// t3's stood ~2600 to the side of its army, and the ones inside the base were walled in by nanos and wind. Each now
// stands on the line from home to the army's standing point (gLaneAt, 114), half its interception radius behind it;
// stepped forward out of our base footprint, then back out of enemy reach (safety wins); a bot's anti-nukes spread
// sideways. Spec docs/superpowers/specs/2026-12-18-apex-an-army-design.md.
// ACCEPTED: where the army itself stands inside our base, so do they, and they may still be penned there.
int gAaOn = -1;
float gAaBack = 0.5f, gAaSpread = 250.f;
int gAaNext = 0;
AIFloat3 gAaP;
AIFloat3 gAaSide(1.f, 0.f, 0.f);
float gAaS = 0.f, gAaD = 0.f, gAaRad = -1.f;
string gAaWhy = "army";
bool MobAnArmyPost(CCircuitUnit@ unit, AIFloat3& out post, string& out why, string& out info)
{
	post = Builder::gHomePos;
	why = "";
	info = "";
	if (gAaOn < 0) {
		gAaOn = (ai.GetTunable("apex_an_army", TUNE_AN_ARMY) > 0.f) ? 1 : 0;
		gAaBack = ai.GetTunable("apex_an_army_back", TUNE_AN_ARMY_BACK);
		gAaSpread = ai.GetTunable("apex_an_army_spread", TUNE_AN_ARMY_SPREAD);
	}
	if ((gAaOn == 0) || !Builder::gHomeSet || !OnMap(gLaneAt))
		return false;
	const float aaRad = Catalog::gAntiR[int(unit.circuitDef.id)];
	if (aaRad <= 0.f)
		return false;
	if ((ai.frame >= gAaNext) || (aaRad != gAaRad)) {   // once per 10 s per bot (the lane moves no faster), or per radius
		gAaNext = ai.frame + 10 * SECOND;
		gAaRad = aaRad;
		const AIFloat3 aaHome = Builder::gHomePos;
		gAaD = gLaneAt.distance2D(aaHome);
		gAaS = aaRad * gAaBack;
		AIFloat3 aaU(1.f, 0.f, 0.f);
		if (gAaD >= 1.f) {
			aaU = gLaneAt - aaHome;
			aaU.y = 0.f;
			aaU = aaU * (1.f / gAaD);
		}
		gAaSide = AIFloat3(-aaU.z, 0.f, aaU.x);
		if (gAaD <= gAaS) {
			gAaP = aaHome;   // home already covers the army
			gAaWhy = "army-home";
		} else {
			float aaAlong = gAaD - gAaS;
			gAaWhy = "army";
			AIFloat3 aaP = aaHome + aaU * aaAlong;
			for (int aaI = 0; (aaI < 40) && (aaAlong < gAaD) && Base::Inside(aaP); ++aaI) {
				aaAlong += 100.f;
				if (aaAlong > gAaD)
					aaAlong = gAaD;
				aaP = aaHome + aaU * aaAlong;
				gAaWhy = "inbase";
			}
			for (int aaI = 0; (aaI < 40) && (aaAlong > 0.f) && (Builder::ReachSlack(aaP) < 0.f); ++aaI) {
				aaAlong -= 200.f;
				if (aaAlong < 0.f)
					aaAlong = 0.f;
				aaP = aaHome + aaU * aaAlong;
				gAaWhy = "reach";
			}
			aaP.y = 0.f;
			gAaP = aaP;
		}
	}
	uint aaRank = 0, aaCount = 1;   // by id among our living land anti-nukes, as 121
	for (uint aaQ = 0; aaQ < gMaPostId.length(); ++aaQ) {
		if (gMaPostId[aaQ] == int(unit.id))
			continue;
		CCircuitUnit@ aaO = ai.GetTeamUnit(Id(gMaPostId[aaQ]));
		if ((aaO is null) || (aaO.circuitDef is null) || Market::IsNavyDef(int(aaO.circuitDef.id)))
			continue;
		++aaCount;
		if (gMaPostId[aaQ] < int(unit.id))
			++aaRank;
	}
	// review 137: the spread is held to the same safety as the post; halved toward it until on the map and out of reach
	float aaOff = (float(aaRank) - 0.5f * float(aaCount - 1)) * gAaSpread;
	post = gAaP + gAaSide * aaOff;
	for (int aaH = 0; (aaH < 4) && (!OnMap(post) || (Builder::ReachSlack(post) < 0.f)); ++aaH) {
		aaOff *= 0.5f;
		post = gAaP + gAaSide * aaOff;
	}
	post.y = 0.f;
	if (!OnMap(post) || (Builder::ReachSlack(post) < 0.f))
		post = gAaP;
	why = gAaWhy;
	info = " lane=" + int(gLaneAt.x) + "," + int(gLaneAt.z) + " d=" + int(gAaD) + " back=" + int(gAaS)
		+ " rank=" + aaRank + "/" + aaCount;
	return true;
}

// 121: one line per unit when its post moves over 300 or its reason changes, at most every 20 s
void MobAnLineLog(CCircuitUnit@ unit, const string& in why, const AIFloat3& in at, const string& in info)
{
	int alI = gAlId.find(int(unit.id));
	if (alI < 0) {
		gAlId.insertLast(int(unit.id));
		gAlWhy.insertLast("");
		gAlAt.insertLast(AIFloat3(-1.f, 0.f, -1.f));
		gAlLogAt.insertLast(0);
		alI = int(gAlId.length()) - 1;
	}
	const uint alU = uint(alI);
	if ((ai.frame < gAlLogAt[alU]) || ((gAlWhy[alU] == why) && (gAlAt[alU].distance2D(at) <= 300.f)))
		return;
	gAlWhy[alU] = why;
	gAlAt[alU] = at;
	gAlLogAt[alU] = ai.frame + 20 * SECOND;
	AiLog(Factory::T() + "apex: an-line t=" + ai.teamId + " id=" + unit.id + info + " at=" + int(at.x) + ","
		+ int(at.z) + " why=" + why);
}

// null holds the unit (idle, moved to its post); a task when it guards the fleet.
IUnitTask@ MobAnElect(CCircuitUnit@ unit)
{
	const bool maNavy = Market::IsNavyDef(int(unit.circuitDef.id));
	// THE POST STICKS (review 99q): a unit keeps its class (front or spread, fleet or yard); a new one takes the
	// class that is short among the living. Slots within a class go by unit id, so a death moves no one else.
	const int maMine = gMaPostId.find(int(unit.id));
	const string maWas = (maMine >= 0) ? gMaPostTag[uint(maMine)] : "";
	int maFront = 0;
	int maSpread = 0;
	int maFleet = 0;
	for (uint q = 0; q < gMaPostId.length(); ++q) {
		if ((gMaPostId[q] == int(unit.id)) || (ai.GetTeamUnit(Id(gMaPostId[q])) is null))
			continue;
		if (gMaPostTag[q] == "front")
			++maFront;
		else if ((gMaPostTag[q] == "base") || (gMaPostTag[q] == "ally") || (gMaPostTag[q] == "gap"))
			++maSpread;
		else if (gMaPostTag[q] == "fleet")
			++maFleet;
	}
	const uint maSlotId = uint(unit.id);
	AIFloat3 maAt = Builder::gHomePos;
	string maTag = "base";
	if (maNavy) {
		// the navy_max lowest-id ones alive guard the fleet; the rest wait at our yards   // apex-patch (local) 138
		const int maFleetN = (Market::NavyValue() > 0.f)
			? int(ai.GetTunable("apex_mobile_an_navy_max", TUNE_MOBILE_AN_NAVY_MAX)) : 0;
		int maNavRank = 0;
		for (uint maQ = 0; maQ < gMaPostId.length(); ++maQ) {
			if (gMaPostId[maQ] >= int(unit.id))
				continue;
			CCircuitUnit@ maNv = ai.GetTeamUnit(Id(gMaPostId[maQ]));
			if ((maNv !is null) && (maNv.circuitDef !is null) && Market::IsNavyDef(int(maNv.circuitDef.id)))
				++maNavRank;
		}
		if (maNavRank < maFleetN) {
			CCircuitUnit@ maVip = MobAnFlagship();
			if (maVip !is null) {
				IUnitTask@ maG = JwJoinable(aiMilitaryMgr.Enqueue(TaskF::Guard(maVip)), unit);
				if (maG !is null) {
					MobAnNote(unit, "fleet", maVip.GetPos(ai.frame));
					return maG;
				}
			}
		}
		array<AIFloat3> maYards;
		for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
			CCircuitUnit@ maF = Factory::gFacUnits[fi];
			if ((maF is null) || (maF.circuitDef is null))
				continue;
			const int maFd = int(maF.circuitDef.id);
			if (Market::IsNavyDef(maFd) || Catalog::gNeedWater[maFd])
				maYards.insertLast(maF.GetPos(ai.frame));
		}
		if (maYards.length() > 0) {
			int maYc = 0;
			maAt = maYards[MaLeast(maYards, unit, maYc)];   // 99t: the least-covered yard
			maTag = "yard";
		}
	} else if (MobAnLineOn()) {   // apex-patch (local) 121: the line; else the last post; else 99zzzzzz's squad
		AIFloat3 maPt;
		string maWhy, maInfo;
		if (MobAnArmyPost(unit, maPt, maWhy, maInfo)) {   // apex-patch (local) 137: behind the army first
			maAt = maPt;
			maTag = "front";
		} else if (MobAnLinePost(unit, maPt, maWhy, maInfo)) {
			maAt = maPt;
			maTag = "front";
		} else if ((maWas == "front") && (maMine >= 0) && (uint(maMine) < gMaPostAt.length())) {
			maAt = gMaPostAt[uint(maMine)];
			maTag = "front";
			maWhy = "keep";
		} else if (MobAnFrontPost(unit, maPt)) {
			maAt = maPt;
			maTag = "front";
			maWhy = "squad";
		} else {
			maWhy = "home";
		}
		MobAnLineLog(unit, maWhy, maAt, maInfo);
	} else if (MobAnFrontOn()) {   // apex-patch (local) 99zzzzzz
		AIFloat3 maPt;
		if (MobAnFrontPost(unit, maPt)) {
			maAt = maPt;
			maTag = "front";
		}
	} else if ((maWas == "front") || ((maWas == "") && (maFront <= maSpread))) {
		AIFloat3 maPt;
		if (Air::HeavyPatrolPoint(maPt)) {
			maAt = maPt;
			maTag = "front";
		}
	} else {
		array<AIFloat3> maBases;
		maBases.insertLast(Builder::gHomePos);
		Market::AllyStaticsSync();
		for (uint s = 0; s < Market::gAllyStPos.length(); ++s) {
			const int maSd = Market::gAllyStDef[s];
			if (Catalog::gMobile[maSd] || (Catalog::gBuildsList[maSd].length() == 0))
				continue;
			bool maNear = false;
			for (uint b = 0; b < maBases.length(); ++b) {
				if (maBases[b].distance2D(Market::gAllyStPos[s]) < 2000.f) {
					maNear = true;
					break;
				}
			}
			if (!maNear)
				maBases.insertLast(Market::gAllyStPos[s]);
		}
		int maCov = 0;
		const uint maSlot = MaLeast(maBases, unit, maCov);   // 99t: the least-covered base
		maAt = maBases[maSlot];
		maTag = (maCov == 0) ? "gap" : ((maSlot == 0) ? "base" : "ally");
	}
	MobAnNote(unit, maTag, maAt);
	// One order per post: re-sent only when the post moved (300) or 10 s passed (review 99q: an unreachable post
	// re-ordered on every idle ask).
	if (unit.GetPos(ai.frame).distance2D(maAt) > 400.f) {
		const int maO = gMaOrdId.find(int(unit.id));
		if ((maO < 0) || (gMaOrdPos[uint(maO)].distance2D(maAt) > 300.f)
			|| (ai.frame - gMaOrdAt[uint(maO)] >= 10 * SECOND)) {
			unit.CmdMoveTo(maAt);
			if (maO < 0) {
				gMaOrdId.insertLast(int(unit.id));
				gMaOrdAt.insertLast(ai.frame);
				gMaOrdPos.insertLast(maAt);
			} else {
				gMaOrdAt[uint(maO)] = ai.frame;
				gMaOrdPos[uint(maO)] = maAt;
			}
		}
	}
	return null;
}

// apex-patch (local) 218: UNITS MADE AT AN OUTPOST GO FORWARD, NOT HOME. A ground combat unit whose first ask is inside an outpost's area
// (Market::OPO_WORK_R of its centre) is sent to the army's gathering point (SqRally), or the nearest local front's hold point (204 fronts),
// and elected as any other unit once it is within 500 of it, 90 s have passed, or it leaves the area. It is posted at null meanwhile, as the
// mobile anti-nuke's post is. Units that an earlier rule claims (214 float cycle and spam, raids, fleet, sub packs) never get here.
// ACCEPTED: the engine's pool tasks and rally point are the DLL's and stay home-based, so the unit is walked to the post first and handed to
// them from there; a unit whose id was used by an earlier unit within 5 minutes inherits that unit's state.
array<int> gOguAt(32001, 0);     // 0 not asked, -1 not sent or done, else the frame it was sent
array<int> gOguLast(32001, 0);   // the frame it last asked
array<int> gOguSent(32001, 0);   // the frame its move order was last sent
array<int> gOguLogAt(Market::OPO_SLOTS, 0);
array<int> gOguN(Market::OPO_SLOTS, 0);

bool OguGo(CCircuitUnit@ unit)
{
	if (!Market::OgrOn() || (unit.circuitDef is null))
		return false;
	const int oguId = int(unit.id);
	const int oguD = int(unit.circuitDef.id);
	if ((oguId < 0) || (oguId >= int(gOguAt.length())) || !Catalog::ValidId(oguD))
		return false;
	if (!Catalog::gMobile[oguD] || Catalog::gBuilder[oguD] || unit.circuitDef.IsAbleToFly()
		|| Market::IsNavyDef(oguD) || !StockDef(unit.circuitDef))
		return false;
	if ((gOguAt[oguId] != 0) && (ai.frame - gOguLast[oguId] > 5 * MINUTE))
		gOguAt[oguId] = 0;   // a new unit on an old id
	gOguLast[oguId] = ai.frame;
	if (gOguAt[oguId] < 0)
		return false;
	if (Market::gOpoAny <= 0) {
		gOguAt[oguId] = -1;   // 218 review: a unit asking before any outpost stands is never an outpost's unit (an idle army re-asking later is not sent back)
		return false;
	}
	const AIFloat3 oguP = unit.GetPos(ai.frame);
	int oguS = -1;
	for (int oguK = 0; oguK < Market::OPO_SLOTS; ++oguK) {
		if (Market::gOpoLive[oguK] && (oguP.distance2D(Market::OpoPos(oguK)) <= Market::OPO_WORK_R)) {
			oguS = oguK;
			break;
		}
	}
	if (oguS < 0) {
		gOguAt[oguId] = -1;   // not made in an outpost's area, or already out of it
		return false;
	}
	float oguX = 0.f;
	float oguZ = 0.f;
	SqRally(oguX, oguZ);
	if (FrOn() && (gFrRx.length() > 0) && (gFrRx.length() == gFrRz.length())) {
		float oguBest = 1e30f;
		for (uint oguF = 0; oguF < gFrRx.length(); ++oguF) {
			const float oguDist = AIFloat3(gFrRx[oguF], 0.f, gFrRz[oguF]).distance2D(oguP);
			if (oguDist < oguBest) {
				oguBest = oguDist;
				oguX = gFrRx[oguF];
				oguZ = gFrRz[oguF];
			}
		}
	}
	const AIFloat3 oguTo(oguX, 0.f, oguZ);
	if (!OnMap(oguTo) || (oguP.distance2D(oguTo) <= 500.f)) {
		gOguAt[oguId] = -1;
		return false;
	}
	if (gOguAt[oguId] == 0) {
		gOguAt[oguId] = ai.frame;
		++gOguN[oguS];
		if (ai.frame >= gOguLogAt[oguS]) {
			gOguLogAt[oguS] = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: outpost-unit t=" + ai.teamId + " id=" + Market::gOpoId[oguS] + " n=" + gOguN[oguS]
				+ " to=" + int(oguX) + "," + int(oguZ));
			gOguN[oguS] = 0;
		}
	} else if (ai.frame - gOguAt[oguId] > 90 * SECOND) {
		gOguAt[oguId] = -1;
		return false;
	}
	if ((gOguSent[oguId] == 0) || (ai.frame - gOguSent[oguId] >= 10 * SECOND)) {
		gOguSent[oguId] = ai.frame;
		unit.CmdMoveTo(oguTo);
	}
	return true;
}

IUnitTask@ MakeTaskInner(CCircuitUnit@ unit)
{

	// A unit built off a standing queue finishes with no owning task and lands in
	// CIdleTask, so this hook is the only thing that can give it a role. An idle
	// unit re-asks every idle update, so requests far above units registered is
	// what "the army came out unassigned and stood still" looks like from a log.
	Brain::NoteMilRequest();

	if (Air::HvyHolds(unit))   // apex-patch (local) 199: a Tyrannus or Dragon is the heavy wing's, flown by the script (air/heavywing.as)
		return null;
	if (SrHolds(unit))   // apex-patch (local) 105 review: a held sub is never re-elected, whatever else runs first
		return null;
	if (RsqHolds(int(unit.id)))   // apex-patch (local) 171: on its way to a raid
		return null;
	if (FalHolds(int(unit.id)))   // apex-patch (local) 191: called to a threatened front
		return null;
	if (BtHolds(int(unit.id)))   // apex-patch (local) 184: a heavy waiting for its group or walking into their base
		return null;
	if (FlHolds(int(unit.id)))   // apex-patch (local) 189: a ship of the bot's fleet is never re-elected; the fleet orders it
		return null;
	if (HrTake(unit))   // apex-patch (local) 127 (review: first, as SrHolds): the Isthmus island hover raids hold
		return null;   // a held hover is never re-elected, and stock control never takes one first
	if (FhrTake(unit))   // apex-patch (local) 214: a seat with a hover plant holds its armed hovers for raid packs on any map (raid.as)
		return null;
	if (GgcTake(unit))   // apex-patch (local) 142: a guard of the host's rising gantry keeps its post, and one is taken while short
		return null;
	if (MobAnMine(unit))   // apex-patch (local) 99q: posted, never elected into squads or support
		return NoteElect("mobile-an", MobAnElect(unit));
	if (FlTake(unit))   // apex-patch (local) 189: an armed ship or sub in the bot's sea joins its fleet, above stock control
		return null;
	if (SqClaim(unit))
		return NoteElect("squad", null);
	{
		const int sp = (unit.circuitDef !is null) ? SpamSend(unit, unit.circuitDef) : 0;
		if (sp > 0)
			return NoteElect((sp == 1) ? "spam.sent" : "spam.held", null);
	}
	if (OguGo(unit))   // apex-patch (local) 218: a unit made at an outpost goes to the army's post first
		return NoteElect("outpost.rally", null);
	HeavyStandMark(unit.circuitDef);   // apex-patch (local) 99zzzzzzz: before stock takes it
	if (StockCtl(unit)) {
		// apex-patch (local) 215: under the stock army the role decides in C++ (DefaultMakeTask: IsRoleSupport -> the
		// support task), before WantsMassing is asked. The first test match elected 264 units here and 5 through the
		// massing pool, and eleven Starlights stood at home on the support task. They get the pool the stock code
		// gives a line unit: a defence that joins or becomes the attack (the call of MassPoolTask's attack branch).
		if ((unit.circuitDef !is null) && (unit.circuitDef.GetMainRole() == RT::AHA)
			&& (ai.GetTunable("apex_aha_mass", TUNE_AHA_MASS) > 0.f))
			return NoteElect("stock.aha", aiMilitaryMgr.Enqueue(TaskF::Defend(Task::FightType::ATTACK,
					Task::FightType::ATTACK, aiMilitaryMgr.quota.attack)));
		return NoteElect("stock.army", aiMilitaryMgr.DefaultMakeTask(unit));
	}
	const CCircuitDef@ cdef = unit.circuitDef;
	MarkSpearhead(cdef);
	// Returning null leaves the unit in the idle task -- ITaskModule::AssignTask
	// does nothing when MakeTask gives it nothing, and CIdleTask::Start is a
	// no-op. The unit keeps no orders and stays where it was built. That is how
	// the air force is held at home until Air::Release().
	if (Air::Hunts(unit))
		return NoteElect("air.hunt", aiMilitaryMgr.DefaultMakeTask(unit));
	if (Air::NaClaimed(unit)) {
		IUnitTask@ gw = JwJoinable(Air::NaTask(unit), unit);
		if (gw !is null)
			return NoteElect("air.gunraid", gw);
	}
	if (Air::HoldsUnit(unit))
		return null;
	if (SrTake(unit))   // apex-patch (local) 105: our subs' guard and raiding packs
		return null;
	if (LookHolds(unit))
		return null;
	if (Factory::HoldsLateFighter(unit))
		return null;
	if (Market::AatOn() && Market::AatGroundAADef(int(cdef.id))) {
		CCircuitUnit@ vip = Market::AatGuardVip(unit);
		if (vip !is null) {
			IUnitTask@ ag = JwJoinable(aiMilitaryMgr.Enqueue(TaskF::Guard(vip)), unit);
			if (ag !is null)
				return NoteElect("aa.guard", ag);
		}
	}
	// A RELEASED BOMBER BOMBS -- whatever its config role says. The heavy tier
	// the strike holds and releases (armblade, corcrw, legfort) carries role
	// "heavy", not "bomber": DefaultMakeTask has no BOMB entry for that role
	// and WantsMassing does not exclude it, so every one we released joined the
	// GROUND massing pool and traded with armies. ANTI_STAT and the eco-value
	// target scoring live in CBombTask::FindTarget, which those never reached.
	if (Air::IsBomberDef(int(cdef.id))) {
		IUnitTask@ st = JwJoinable(Air::StrikeTask(unit), unit);
		if (st !is null)
			return NoteElect("air.strike", st);
		if (Air::StrikeHolds(unit)) {
			Air::HoldHome(unit);
			return null;   // it left its wave: held for the next one
		}
		return NoteElect("air.bomb",
				aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::BOMB)));
	}
	// A WAVE FIGHTER FLIES WITH A BOMBER (apexearth 2026-09-16: "when we send
	// bombers ... have fighters to guard them"). Stock's AA task hunts on its
	// own; the guard task follows the bomber and engages only air.
	if (Air::InWave(unit.id) && Air::IsFighterDef(int(cdef.id))
		&& (ai.GetTunable("apex_air_cover", TUNE_AIR_COVER) > 0.f)) {
		CCircuitUnit@ b = Air::WaveBomberFor(unit);
		if (b !is null) {
			IUnitTask@ cg = JwJoinable(Air::WaveCoverTask(b, unit), unit);
			if (cg !is null)
				return NoteElect("air.cover", cg);
		}
		// ...with no bomber left to guard it comes home for the next wave: left to stock tasks or a hold where it stood,
		// the escort hovered over their base until their AA found it (11-13: of 4,543 fighters lost in 48 games, ~2,900
		// died idle or retreating, mostly deep on their side; ~120 died fighting).
		if ((AirGthOn() || (ai.GetTunable("apex_air_hold_home", TUNE_AIR_HOLD_HOME) > 0.f)) && Air::gStrike) {
			Air::HoldHome(unit);
			return null;   // it left its wave's cover: held for the next one
		}
	}
	// A ROLLING BOMB IS NEVER PACKED. It is roled `raider`, so the director
	// would pull it into a pack and the pack would walk it in formation: one
	// blast then takes the whole group, and the walk spends the surprise that
	// is the only thing it carries. It keeps stock raider routing, alone.
	if (IsRollingBomb(cdef)) {
		DropRaidClaim(int(unit.id));
		return NoteElect("bomb.solo", aiMilitaryMgr.DefaultMakeTask(unit));
	}
	// split off a group by a threat that counters it: round it, to their economy (comfight.as)
	if (CfClaimed(int(unit.id))) {
		IUnitTask@ ct = JwJoinable(CfEcoTaskFor(int(unit.id)), unit);
		if (ct !is null)
			return NoteElect("comfight.eco", ct);
	}
	IUnitTask@ flank = JwJoinable(FlankTaskFor(unit), unit);
	if (flank !is null)
		return NoteElect("flank", flank);
	// A UNIT THE RAID DIRECTOR PULLED goes to the pack, ahead of every duty
	// below -- it was taken off one of them on purpose. See raid.as.
	if (RaidClaimed(int(unit.id))) {
		DropRaidClaim(int(unit.id));
		IUnitTask@ pack = JwJoinable(RaidTaskFor(unit), unit);
		if (pack !is null)
			return NoteElect("raid.pull", pack);
	}
	// A unit the siege claimed or still lacks goes to the squad that exists for that fortification.
	IUnitTask@ sg = JwJoinable(SiegeTaskForUnit(unit), unit);
	if (sg !is null)
		return NoteElect("siege", sg);
	// ESCORT DUTY outranks the pools for cheap ground army: an exposed
	// constructor without an escort claims one guard (Market keeps the
	// one-per-worker registry).
	// ESCORTS FIGHT CLOSE, and must be fast enough to catch a raider or tough
	// enough to outlast one -- Market::EscortWorthy is the single test, shared
	// with the production floor that ORDERS them, so nothing is built for the
	// duty that would then refuse it.
	{
		IUnitTask@ eg = JwJoinable(EscortElect(unit, cdef, false), unit);
		if (eg !is null)
			return NoteElect("escort", eg);
	}
	// COVER UNITS: what the base buys against raiders (guardposts.as), spread
	// over the buildings (apexearth: "keep our units spread out enough to
	// react quickly"). Two bounds, his 2026-09-12 ruling after a 40-minute
	// game held 427 units here against 13-27k of enemy army: the pool
	// promotes to ATTACK like stock's, so a full pool leaves and home keeps
	// whatever is still filling; and no more metal is posted than the
	// raider metal they have fielded -- our share of it, the same answer law
	// the AA counter uses -- so a base facing nothing keeps a small guard.
	// The need itself is not the bound: it counts sites, and a pool never
	// stands on the posts, so at scale it never closed.
	if ((Military::CoverNeedM() > 0.f) && !cdef.IsAbleToFly()
		&& Market::LineCombat(int(cdef.id))
		&& (Market::CoverPerMetal(int(cdef.id)) >= 1.f)
		&& (CoverHeldM() < CoverCapM()))
	{
		NotePostureDef(cdef, false);
		NoteCover(unit);
		const bool leaves = ai.GetTunable("apex_cover_leaves", TUNE_COVER_LEAVES) > 0.f;
		return NoteElect("cover", aiMilitaryMgr.Enqueue(TaskF::Defend(
				leaves ? Task::FightType::ATTACK : Task::FightType::MELEE,
				leaves ? Task::FightType::ATTACK : Task::FightType::MELEE,
				aiMilitaryMgr.quota.attack)));
	}
	if (IsFodder(cdef)) {
		// The set of defs the spam posture applies to, discovered rather than
		// listed. See NoteFodderDef.
		NoteFodderDef(cdef);
		// FODDER WALKS WITH THE ARMY (apexearth 2026-10-01): sent out alone, a
		// Pawn dies alone and levels up whatever killed it -- a third of our
		// army losses in his 8v8 were Pawns fed in one at a time. In the pool
		// it soaks the shots it is for (his 09-23 ruling). Scout chaff still
		// spreads to scout.
		if (!cdef.IsRoleAny(Unit::Role::SCOUT.mask))
			return MassPoolTask(unit, cdef);
		// In spam phase they do not form squads: CScoutTask is the only fighter
		// task in CircuitAI that cannot become a group (derives from IFighterTask,
		// not ISquadTask, so no CheckMergeTask), and it is used here regardless of
		// role -- ITaskModule::AssignTask calls AssignTo directly on whatever
		// MakeTask returns, bypassing CanAssignTo's role check. Each task's
		// destination (CMilitaryManager::GetScoutPosition) claims its own
		// unscouted metal cluster, so N of them spread over N clusters instead of
		// walking the same lane. This also drops the quota.scout ceiling, since it
		// does not route through DefaultMakeTask.
		// SPOTTING IS FOR SCOUTS, NOT FOR RAIDERS. CScoutTask cannot group
		// (it derives from IFighterTask, not ISquadTask, so nothing merges
		// it) and each task claims its own unscouted metal cluster, which is
		// map coverage rather than pressure. Routing the raider role through
		// it after T2 is the second half of why we hold no raid tasks at all;
		// stock never does this. Scout-role chaff still spreads out.
		// LATE SCOUTS ATTACK WITH THE ARMY (his ruling 2026-09-29): not map
		// coverage but bodies in front, taking fire while the army attacks;
		// with no target the attack task marches on the enemy box, and finds
		// their buildings on the way.
		// apex_gather: with the army means in its pool -- one alone walks out to a squad already gone
		if (SpamPhase() && Market::IsLateScout(int(cdef.id)))
			return GthOn() ? MassPoolTask(unit, cdef)
				: NoteElect("spamattack", aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::ATTACK)));
		if (SpamPhase()
			&& (!cdef.IsRoleAny(Unit::Role::RAIDER.mask)
				|| (ai.GetTunable("apex_spam_raiders", TUNE_SPAM_RAIDERS) > 0.f)))
			return NoteElect("spamscout", aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::SCOUT)));
		// Before spam phase, raiders group before they go: routing straight to a
		// RAID task per unit bypassed the pool (Defend(RAID, quota.raid.min)) that
		// holds them until they add up to that power and promotes them together,
		// so they trickled out alone instead of massing into a raid pack.
		return NoteElect("fodder.stock", aiMilitaryMgr.DefaultMakeTask(unit));
	}
	// T3 CHARGERS GO FOR THE BASE. In the massing pool they inherited the
	// group's target logic and spent the game trading with army -- apexearth
	// 2026-08-19: stock "walks their T3s straight into the center of our base.
	// We don't... we get distracted and just fight army." A solo ATTACK task is
	// stock's own shape for a mobile super, and the C++ charge pair (no engage
	// margin, straight-line path -- see IsChargerDef) makes it the beeline.
	// While home is being hit they defend it instead, same gate as the pool.
	if (IsChargerDef(cdef) && (ai.GetTunable("apex_charger_strike", TUNE_CHARGER_STRIKE) > 0.f)) {
		NotePostureDef(cdef, false);
		// The pool's own gate, need-capped and registered: the raw
		// under-attack test parked every Titan born while shells landed.
		if (HoldHome()) {
			AiLog(Factory::T() + "apex: " + cdef.GetName() + " holds home heldM="
				+ int(gHoldHeldM) + " needM=" + int(HoldNeedM()));
			NoteHold(unit);
			return NoteElect("charger.hold", aiMilitaryMgr.Enqueue(TaskF::Defend(Task::FightType::MELEE,
					Task::FightType::MELEE, aiMilitaryMgr.quota.attack)));
		}
		// RAM THE BASE (his 10-12, again: a Juggernaut poked the outskirts, took damage and went home to be
		// repaired; walked up the side of their base it would have blown up everything). The C++ charge this
		// once keyed went with the fight layer's revert to stock (09-07), so a solo ATTACK fought the nearest
		// thing. A committed raid is the charge: economy targets only, walks past guns, no retreat.
		AIFloat3 ram;
		float ramM = 0.f;
		IUnitTask@ rt = StrikeTarget(ram, ramM) ? aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::RAID)) : null;
		if (rt !is null) {
			rt.SetRaidGoal(ram, STRIKE_R);
			AiLog(Factory::T() + "apex: " + cdef.GetName() + " rams the enemy base at " + int(ram.x) + "," + int(ram.z)
				+ " ecoM=" + int(ramM));
			return NoteElect("charger", rt);
		}
		AiLog(Factory::T() + "apex: " + cdef.GetName() + " charges the enemy base");
		return NoteElect("charger", aiMilitaryMgr.Enqueue(TaskF::Common(Task::FightType::ATTACK)));
	}
	// Before the massing pool: a super that reaches WantsMassing is excluded
	// there by role and falls through to DefaultMakeTask, which sends it out
	// alone. See superguard.as.
	if (WantsSuperGuard(cdef) && !SuperReleased())
		return NoteElect("superguard", SuperGuardTask(unit));
	if (WantsMassing(cdef))
		return MassPoolTask(unit, cdef);
	return NoteElect("stock", aiMilitaryMgr.DefaultMakeTask(unit));
}

IUnitTask@ MassPoolTask(CCircuitUnit@ unit, const CCircuitDef@ cdef)
{
	{
		// Registered so ApplyRetreatPosture can weigh its cost against income.
		NotePostureDef(cdef, false);
		// WHILE OUR BASE IS BEING HIT, THE POOL DOES NOT LEAVE.
		//
		// quota.attack (the third argument) is a PROMOTION TRIGGER: at that much
		// power the DEFEND task converts to ATTACK and marches on the enemy, so
		// the moment we have enough army to defend ourselves is the moment it
		// leaves, whether or not home is under attack. Promoting to MELEE instead
		// holds it: nothing in CircuitAI ever enqueues a MELEE task, and
		// UpdateDefenceTasks only rewrites maxPower for tasks that promote to
		// ATTACK, so a MELEE-promoting task keeps the power we gave it and never
		// converts -- the pool stays a defence and CDefendTask sends it at
		// whatever is threatening us. It reverts by itself: this only decides the
		// task a unit is joining now, so once the attack is over, new units pool
		// into ordinary attack-promoting tasks again.
		// An ally being overrun is answered by gift.as (army given to it), not
		// here: gating the pool on "any ally losing metal" kept the army
		// permanently defensive in a 4v4.
		// A MELEE-promoting pool never leaves (see above). Three reasons to be
		// in one: our own base is being hit, buildings of ours are dying on our
		// own ground, or we are not the aggressor in this game and they are --
		// ConservativeStance, apexearth's own doctrine: if we chose economy and
		// they chose offence, the army we bought is for holding, not for
		// trading. Every one of these reverts by itself; it only decides the
		// task a unit joins now.
		if (HoldHome()) {
			NoteHold(unit);
			return NoteElect("mass.hold", aiMilitaryMgr.Enqueue(TaskF::Defend(Task::FightType::MELEE,
					Task::FightType::MELEE, aiMilitaryMgr.quota.attack)));
		}
		// A drawn RAID: the pool masses to the attack bar, then leaves as one raid.
		// check=MELEE (never enqueued) so a live raider pack cannot pull it out early.
		if (PostOverride() == POST_RAID)
			return NoteElect("mass.raid", aiMilitaryMgr.Enqueue(TaskF::Defend(Task::FightType::MELEE,
					Task::FightType::RAID, aiMilitaryMgr.quota.attack)));
		// `check` IS THE REINFORCE HATCH, AND MELEE NAILED IT SHUT.
		//
		// TaskF::Defend's three-argument form is Defend(check, promote, power).
		// CDefendTask::Update tests `!GetTasks(check).empty()` to decide whether
		// this pool may join an attack that already exists -- and NOTHING in this
		// codebase ever enqueues a MELEE task. The hold branch above relies on
		// exactly that fact deliberately (see its comment); copying the same
		// MELEE into the ATTACK branch's `check` slot made the clause
		// permanently false, so the only remaining way out of defence was a
		// single pool, alone, reaching its whole power bar.
		//
		// Stock passes the TWO-argument form, which sets check = promote =
		// ATTACK: the instant one pool promotes, every other pool sees an attack
		// exists and merges into it, and one pool bootstraps the army. That is
		// how BARb arrives at our base while we hold 2,000 metal of DEFEND at
		// home with attack=0/0/0 (fightcensus, 20260907-202519, final samples).
		//
		// Under its bar the pool joins a live squad near it (C++ BestSquadToJoin), never a target
		// of its own: the apex_reinforce_frac guard this once named no longer existed, and every
		// pool, one Tzar included, left alone the moment any attack existed (10-13).
		return NoteElect("mass.attack", aiMilitaryMgr.Enqueue(TaskF::Defend(Task::FightType::ATTACK,
				Task::FightType::ATTACK, aiMilitaryMgr.quota.attack)));
	}
}

// WHAT A COMBAT UNIT WAS DOING BEFORE IT RETREATED.
//
// apexearth 2026-08-19, on a death report where 35% of lost metal read simply
// "retreat": "you should be looking at what the last action was just before
// retreat." A retreat is never the decision that killed the unit -- it is the
// consequence of one, and the death log could not name it.
//
// Builder::SampleTaskHist cannot serve: it walks Crew::gId, which combat units
// never join, and nothing enumerates our own units. AiMakeTask is where a
// fighter is ELECTED, so it is the one place unit and new task are both known;
// a retreat enqueued in C++ never passes through here, which is exactly why the
// last election is still the answer to "doing what".
array<int>    gFHistId;
array<string> gFHistBuf;
const uint FIGHT_HIST_MAX = 6;

// The state a unit carried INTO a transition -- hp and map depth -- appended
// to every fight-hist entry so a death reads as a story instead of a terminal
// task. apexearth 2026-08-21: "no 'retreat' is not a valid answer. You need
// to be recording something like 'attack-retreat'... I still see units doing
// stupid things and we need to answer why."
string FightCtx(CCircuitUnit@ u)
{
	if (u is null)
		return "";
	return ":h" + int(u.GetHealthPercent() * 100.f)
		+ ":w" + formatFloat(Military::ForwardFraction(u.GetPos(ai.frame)), "", 0, 2);
}

int FightHistSlot(int id)
{
	for (uint i = 0; i < gFHistId.length(); ++i) {
		if (gFHistId[i] == id)
			return int(i);
	}
	return -1;
}

void NoteFightElection(CCircuitUnit@ unit, IUnitTask@ task)
{
	if ((unit is null) || (task is null))
		return;
	if (task.GetType() != Task::Type::FIGHTER)
		return;
	// The same election is the only place our own combat units can be
	// registered -- nothing enumerates them. See withdraw.as.
	NoteCombatUnit(int(unit.id));
	AppendFightHist(int(unit.id), "f" + task.GetFightType(), FightCtx(unit));
}

// Shared with withdraw.as, which marks a pull-back order as "W" so the
// unit-destroyed line shows whether we ever told the dead unit to leave.
void AppendFightHist(int id, const string tag, const string ctx = "")
{
	int s = FightHistSlot(id);
	if (s < 0) {
		// Bounded: drop the oldest slot rather than growing for every unit
		// built across a whole match.
		if (gFHistId.length() >= 512) {
			gFHistId.removeAt(0);
			gFHistBuf.removeAt(0);
		}
		gFHistId.insertLast(id);
		gFHistBuf.insertLast("");
		s = int(gFHistId.length()) - 1;
	}
	array<string>@ parts = gFHistBuf[s].split(";");
	if ((parts.length() == 1) && (parts[0] == ""))
		parts.removeLast();
	// Transitions only, or one long attack fills the ring with itself.
	if ((parts.length() > 0) && (parts[parts.length() - 1].findFirst(tag) == 0))
		return;
	parts.insertLast(tag + "@" + ai.frame + ctx);
	while (parts.length() > FIGHT_HIST_MAX)
		parts.removeAt(0);
	string joined = "";
	for (uint j = 0; j < parts.length(); ++j) {
		if (j > 0)
			joined += ";";
		joined += parts[j];
	}
	gFHistBuf[s] = joined;
}

string TakeFightHistFor(int id)
{
	const int s = FightHistSlot(id);
	if (s < 0)
		return "";
	const string h = gFHistBuf[s];
	gFHistId.removeAt(uint(s));
	gFHistBuf.removeAt(uint(s));
	return h;
}

// OUR SQUADS, mirrored from the task hooks. Nothing in the bound surface
// enumerates fighter tasks, so this register is the only way to ask how many
// groups we are fielding or how big they are.
array<IUnitTask@> gSquads;

void AiTaskAdded(IUnitTask@ task)
{
	const double _t = Perf::T0();
	TaskAddedInner(task);
	Perf::Add("hk.taskadd.mil", _t);
}

// S7: THIS CALLBACK MAY BE DEAD. The fight census built on gSquads reports
// live=0 for a whole game -- every type zero, every count zero -- which is
// either an army that fields no squads or a hook nobody calls. Those look
// identical in the census, so count the raw arrivals and what type they were.
int gTaskAddCalls = 0;
int gTaskAddFighter = 0;
int gTaskAddNull = 0;
array<int> gTaskAddByType(8, 0);

void TaskAddedInner(IUnitTask@ task)
{
	++gTaskAddCalls;
	if (task is null) {
		++gTaskAddNull;
		return;
	}
	const int ty = int(task.GetType());
	if ((ty >= 0) && (ty < int(gTaskAddByType.length())))
		++gTaskAddByType[ty];
	if (task.GetType() != Task::Type::FIGHTER)
		return;
	++gTaskAddFighter;
	gSquads.insertLast(task);
}

void AiTaskRemoved(IUnitTask@ task, bool done)
{
	const double _t = Perf::T0();
	TaskRemovedInner(task, done);
	Perf::Add("hk.taskdel.mil", _t);
}

// 292 fighter tasks were inserted and the register still reads length 0, so
// either every one of them is removed as fast as it arrives or something else
// empties it. Count the removals that MATCH against the ones that do not.
int gTaskDelCalls = 0;
int gTaskDelHit = 0;
int gTaskDelMiss = 0;
int gSquadsPeak = 0;

void TaskRemovedInner(IUnitTask@ task, bool done)
{
	++gTaskDelCalls;
	if (int(gSquads.length()) > gSquadsPeak)
		gSquadsPeak = int(gSquads.length());
	for (uint i = 0; i < gSquads.length(); ++i) {
		if (gSquads[i] is task) {
			gSquads.removeAt(i);
			++gTaskDelHit;
			return;
		}
	}
	++gTaskDelMiss;
}

// Groups with units actually in them. An empty fighter task is a request nobody
// has been elected onto, not a squad on the field.
uint SquadCount()
{
	uint n = 0;
	for (uint i = 0; i < gSquads.length(); ++i) {
		array<CCircuitUnit@>@ on = gSquads[i].GetUnits();
		if ((on !is null) && (on.length() > 0))
			++n;
	}
	return n;
}

// Squads an ESCORT can attach to.
//
// SquadCount above counts EVERY fighter task -- rally, guard, defend, scout,
// raid, attack, bomb, arty, AA, AH, support, super -- because until
// GetFightType was bound nothing could tell them apart. CSupportTask only ever
// joins an ATTACK task, or a DEFEND task when there is no attack at all, so
// those two are the only ones that can take a radar or a jammer.
uint EscortSquadCount()
{
	// Only squads worth a real army's metal are owed sensors. Attack-else-
	// defend mirrors CSupportTask's own candidate list: counting squads the
	// attacher will never pick buys escorts that stand at home waiting.
	const float bar = ai.GetTunable("apex_escort_squad_value", TUNE_ESCORT_SQUAD_VALUE);
	uint attack = 0;
	uint defend = 0;
	for (uint i = 0; i < gSquads.length(); ++i) {
		array<CCircuitUnit@>@ on = gSquads[i].GetUnits();
		if ((on is null) || (on.length() == 0))
			continue;
		float value = 0.f;
		for (uint j = 0; j < on.length(); ++j)
			value += on[j].circuitDef.costM;
		if (value <= bar)
			continue;
		const int ft = gSquads[i].GetFightType();
		if (ft == int(Task::FightType::ATTACK))
			++attack;
		else if (ft == int(Task::FightType::DEFEND))
			++defend;
	}
	return (attack > 0) ? attack : defend;
}

// Where our own defences stand.
//
// Nothing in the ~405 bindings enumerates friendly units or asks "what is
// defended here", so the only way to answer that is to accumulate it from the
// events. MilitaryManager's fenceFinished/fenceDestroyed handlers call
// UnitAdded/UnitRemoved with UseAs::FENCE for every defence structure we own,
// whatever placed it -- build_chain porcupine clusters, DefaultMakeDefence, or
// Builder::Fortify -- so this register sees all of them, not just ours.
//
// FENCE fires on FINISHED, not on placement. A tower under construction is
// therefore invisible here; Builder::Fortify counts its own outstanding orders
// separately for that reason.
array<int>      gFenceId;
array<AIFloat3> gFencePos;
// Parallel to the two above and maintained with them: what each one IS. Nothing
// else records it -- gFencePos is positions only -- so "is the thing we are about
// to place better than what already stands here" had no way to be asked.
array<const CCircuitDef@> gFenceDef;

// WHERE A TOWER OF OURS DIED. AiUnitRemoved dropped the position and kept
// nothing, so ground that had just proved it needs defending read identical to
// ground nobody has ever contested. Nothing else in the AI records this: the
// FENCE removal event is the only notice we get.
array<AIFloat3> gFenceLostPos;
array<int>      gFenceLostAt;

uint FenceCountNear(const AIFloat3& in pos, float radius)
{
	uint n = 0;
	for (uint i = 0; i < gFencePos.length(); ++i) {
		if (gFencePos[i].distance2D(pos) <= radius)
			++n;
	}
	return n;
}

// The guns already covering this ground, and the dearest of them.
//
// Only a fence with a SURFACE gun counts. An anti-air turret, a jammer or a line
// of dragon teeth does not shoot at something walking in, so counting one as
// cover would refuse a ground tower on ground that has none.
uint FenceGunsNear(const AIFloat3& in pos, float radius, float& out topCost)
{
	topCost = 0.f;
	uint n = 0;
	for (uint i = 0; i < gFencePos.length(); ++i) {
		if (gFencePos[i].distance2D(pos) > radius)
			continue;
		if (i >= gFenceDef.length())
			continue;
		const CCircuitDef@ d = gFenceDef[i];
		if ((d is null) || (d.GetSurfThreat() <= 0.f))
			continue;
		++n;
		if (d.costM > topCost)
			topCost = d.costM;
	}
	return n;
}

// The METAL of surface guns covering this ground. A count reads one LLT as
// cover against a heavy push; metal does not.
float FenceGunMetalNear(const AIFloat3& in pos, float radius)
{
	float m = 0.f;
	for (uint i = 0; i < gFencePos.length(); ++i) {
		if (gFencePos[i].distance2D(pos) > radius)
			continue;
		if (i >= gFenceDef.length())
			continue;
		const CCircuitDef@ d = gFenceDef[i];
		if ((d !is null) && (d.GetSurfThreat() > 0.f))
			m += d.costM;
	}
	return m;
}

// Distance to the nearest of our own defences: the fence ring is the measured
// extent of the base, so this is "how far from our edge". Function rather than
// a gFencePos read because basedefence.as compiles before this file.
// Every defence we hold, at cost. What the base can hold with when the army is
// away or still being built -- read by the T2 army floor.
float OwnDefenceMetal()
{
	float m = 0.f;
	for (uint i = 0; i < gFenceDef.length(); ++i) {
		const CCircuitDef@ d = gFenceDef[i];
		if (d !is null)
			m += d.costM;
	}
	return m;
}

float NearestFenceDist(const AIFloat3& in pos)
{
	float best = 1.0e9f;
	for (uint i = 0; i < gFencePos.length(); ++i) {
		const float d = gFencePos[i].distance2D(pos);
		if (d < best)
			best = d;
	}
	return best;
}

// How recently, and how repeatedly, we have lost a tower near here. Zero is
// "never"; each loss contributes its remaining freshness, so a position that has
// eaten several towers scores above one that has eaten one. Expired entries are
// dropped as they are walked, which is the only place this list shrinks.
float FenceLostNear(const AIFloat3& in pos, float radius)
{
	const float life = ai.GetTunable("apex_fence_loss_memory", TUNE_FENCE_LOSS_MEMORY) * float(SECOND);
	if (life <= 0.f)
		return 0.f;
	float w = 0.f;
	for (int i = int(gFenceLostAt.length()) - 1; i >= 0; --i) {
		const float age = float(ai.frame - gFenceLostAt[i]);
		if (age > life) {
			gFenceLostPos.removeAt(i);
			gFenceLostAt.removeAt(i);
			continue;
		}
		if (gFenceLostPos[i].distance2D(pos) <= radius)
			w += 1.f - (age / life);
	}
	return w;
}

void AiUnitAdded(CCircuitUnit@ unit, Unit::UseAs usage)
{
	const double _t = Perf::T0();
	UnitAddedInner(unit, usage);
	Perf::Add("hk.unitadd.mil", _t);
}

void UnitAddedInner(CCircuitUnit@ unit, Unit::UseAs usage)
{
	Brain::NoteSpend(unit, usage);
	// A Karganeth arrives as SUPER, not COMBAT, so the walled-in detector never
	// saw the units most likely to be walled in unless SUPER is registered too.
	if ((usage == Unit::UseAs::COMBAT) || (usage == Unit::UseAs::SUPER))
		NotePenned(unit);
	if (usage != Unit::UseAs::FENCE)
		return;
	gFenceId.insertLast(unit.id);
	gFencePos.insertLast(unit.GetPos(ai.frame));
	gFenceDef.insertLast(unit.circuitDef);
}

void AiUnitRemoved(CCircuitUnit@ unit, Unit::UseAs usage)
{
	const double _t = Perf::T0();
	UnitRemovedInner(unit, usage);
	Perf::Add("hk.unitdel.mil", _t);
}

void UnitRemovedInner(CCircuitUnit@ unit, Unit::UseAs usage)
{
	// SUPER is registered by UnitAddedInner, so it has to be forgotten here too
	// or the register keeps an id that only the null sweep will ever clear.
	if ((usage == Unit::UseAs::COMBAT) || (usage == Unit::UseAs::SUPER)) {
		if (unit.IsSquadOwned())
			SqForget(unit);
		ForgetPenned(unit.id);
		ForgetCover(unit.id);
		ForgetHold(unit.id);
	}
	if (usage != Unit::UseAs::FENCE)
		return;
	const int id = unit.id;
	for (uint i = 0; i < gFenceId.length(); ++i) {
		if (gFenceId[i] == id) {
			if (OnMap(gFencePos[i])) {
				gFenceLostPos.insertLast(gFencePos[i]);
				gFenceLostAt.insertLast(ai.frame);
			}
			gFenceId.removeAt(i);
			gFencePos.removeAt(i);
			if (i < gFenceDef.length())
				gFenceDef.removeAt(i);
			return;
		}
	}
}

void AiLoad(IStream& istream)
{
}

void AiSave(OStream& ostream)
{
}

}  // namespace Military
