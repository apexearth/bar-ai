namespace Brain {

//------------------------------------------------------------------------------
// THE NUKE DIRECTOR. The C++ CSuperTask auto-fired each missile at the current
// best enemy cluster with no awareness of antinukes -- "in most of the games I
// watch we waste our nukes" (apexearth). With apex_brain_nuke on (default),
// the DLL cedes stockpile-super targeting to this: save a volley sized
// against the antinuke count covering the target, then spam it all at one
// location until it dies. "We don't just do static #s, we see how many
// anti-nukes the enemy has in that area and configure our attack according
// to that."
//------------------------------------------------------------------------------

array<int> gSiloIds;
int  gNukeNextEval = 0;
int  gNukeNextLog = 0;

// The blast is knowledge: 30s after a volley lands, anything the enemy model
// still REMEMBERS (unsensed) inside the blast ground is forgotten -- the
// missile either killed it or it fled. Fixes the model, not the targeting:
// apexearth rejected a fired-here ledger for exactly that reason ("should
// fix the memory to be updated"). The LOS purge (HostileInLOS) keeps doing
// the same for scouted ground.

// EVERY REPEAT STRIKE HALVES THE GROUND'S WORTH. apexearth, after an
// (amazing) volley turned into ~100 missiles at one spot: "each send should
// diminish that value more and more." Not a cooldown -- a compounding value
// dampener per ground, so the second volley needs a target twice as rich as
// the first did, the fifth needs one 16x richer, and genuinely rebuilt
// bases can still out-bid the skepticism. Persistent for the game; bounded.
array<AIFloat3> gHitPos;
array<int>      gHitN;
array<int>      gHitAt;   // the frame of the last strike on this ground

// NOT AGAIN, BLIND (apex_nuke_blind; his 10-22: "If we landed 2+ nukes there but we haven't rescouted there and don't
// know what's up, then we should stop nuking there"). A target is believed to hold its cost halved per strike since
// the last look, and below apex_nuke_min_value (his 10k) it is not a target: the 30k mirrored base after two strikes
// is 7.5k. A look -- the ground in our LOS a minute or more after the last strike landed -- clears the count, so a
// rebuilt base prices whole again. Defensive strikes never count (each wave is a new army).
bool NukeBlindOn() { return ai.GetTunable("apex_nuke_blind", TUNE_NUKE_BLIND) > 0.f; }
void NukeLookSweep()
{
	if (!NukeBlindOn())
		return;
	for (uint i = 0; (i < gHitPos.length()) && (i < gHitAt.length()); ++i)
		if ((gHitN[i] > 0) && (ai.frame - gHitAt[i] >= 60 * SECOND) && ai.IsPosInLos(gHitPos[i]))
			gHitN[i] = 0;
}
// Still worth a strike after the ones landed blind on it?
bool NukeStillWorth(float cost, int hits, float minValue)
{
	if (!NukeBlindOn())
		return true;
	const float decay = ai.GetTunable("apex_nuke_repeat_decay", TUNE_NUKE_REPEAT_DECAY);
	float believed = cost;
	for (int h = 0; h < hits; ++h)
		believed *= decay;
	return believed >= minValue;
}

// WHAT A LOOK SAW (his 11-04, watching: "the AI keeps nuking places it can clearly see there are no enemies").
// The mirrored base is a guess for ground we have not seen. In our LOS it is worth only what stands there, and
// those buildings rank as sighted base targets on their own; out of LOS again it regrows from nothing at the rate
// a base could be rebuilt -- our own income, the map's measured yield in a mirrored game. A look used to clear the
// strike count instead, so seeing the ground empty priced the guess whole again and it was nuked again.
// THE GUESS STANDS WHERE A BASE CAN (his 11-14, watching: "we try to nuke the top of a mountain where nobody would be
// able to build anything"). Their box centre can be a peak. Ground no walker of ours reaches from home is ground no
// base stands on; the guess moves to the nearest metal spot that is reachable, within 1,500 of it; across water, with
// no reachable spot near, it stays. Cached per guess -- a path query per ranking tick is not free.
AIFloat3 gNkGuessIn(-1.f, 0.f, -1.f), gNkGuessOut(-1.f, 0.f, -1.f);
AIFloat3 NukeGuessOnBaseGround(const AIFloat3 &in guess)
{
	if (!OnMap(guess) || !Builder::gHomeSet || (ai.GetTunable("apex_nuke_on_ground", 1.f) <= 0.f))
		return guess;
	if (gNkGuessIn.SqDistance2D(guess) < 200.f * 200.f)
		return gNkGuessOut;
	CCircuitDef@ walker = (Builder::gComm !is null) ? Catalog::Def(int(Builder::gComm.circuitDef.id)) : null;
	for (uint w = 0; (walker is null) && (w < Market::gWorkers.length()); ++w) {
		CCircuitUnit@ u = Market::gWorkers[w];
		if ((u !is null) && !u.circuitDef.IsAbleToFly())
			@walker = Catalog::Def(int(u.circuitDef.id));
	}
	if (walker is null)
		return guess;
	gNkGuessIn = guess;
	gNkGuessOut = guess;
	if (ai.CanDefReach(walker, Builder::gHomePos, guess))
		return guess;
	array<AIFloat3>@ spotsAll = Market::gAllSpots;
	float bestD = 1500.f;
	AIFloat3 best(-1.f, 0.f, -1.f);
	for (uint i = 0; i < spotsAll.length(); ++i) {
		const float d = spotsAll[i].distance2D(guess);
		if ((d < bestD) && ai.CanDefReach(walker, Builder::gHomePos, spotsAll[i])) {
			bestD = d;
			best = spotsAll[i];
		}
	}
	// no reachable spot near it: their base is across water or cliffs from ours (an island map), not on a peak
	gNkGuessOut = OnMap(best) ? best : guess;
	AiLog("apex: nuke-guess t=" + ai.teamId + " box=" + int(guess.x) + "," + int(guess.z) + " unreachable -> "
		+ (OnMap(best) ? (int(best.x) + "," + int(best.z)) : "kept (no reachable spot near: across water)"));
	return gNkGuessOut;
}

int gNkMirSeenAt = -1;
float NukeMirrorWorth(const AIFloat3 &in mirror, float cost)
{
	if (ai.IsPosInLos(mirror)) {
		gNkMirSeenAt = ai.frame;
		return 0.f;
	}
	if (gNkMirSeenAt < 0)
		return cost;
	const float inc = Eco::MInc();
	const float rebuildS = cost / ((inc > 1.f) ? inc : 1.f);
	const float sinceS = float(ai.frame - gNkMirSeenAt) / float(SECOND);
	return (sinceS >= rebuildS) ? cost : cost * sinceS / rebuildS;
}

int StrikesOn(const AIFloat3 &in p)
{
	for (uint i = 0; i < gHitPos.length(); ++i) {
		if (gHitPos[i].SqDistance2D(p) < 900.f * 900.f)
			return gHitN[i];
	}
	return 0;
}

void NoteStrikeOn(const AIFloat3 &in p)
{
	for (uint i = 0; i < gHitPos.length(); ++i) {
		if (gHitPos[i].SqDistance2D(p) < 900.f * 900.f) {
			++gHitN[i];
			if (i < gHitAt.length())
				gHitAt[i] = ai.frame;
			return;
		}
	}
	gHitPos.insertLast(p);
	gHitN.insertLast(1);
	gHitAt.insertLast(ai.frame);
	if (gHitPos.length() > 32) {
		gHitPos.removeAt(0);
		gHitN.removeAt(0);
		if (gHitAt.length() > 0)
			gHitAt.removeAt(0);
	}
}

// The volley's aim points: a line through the target, perpendicular to our
// approach, stepped at apex_nuke_spread so the blasts tile the base instead
// of stacking in one crater. Silos rotate across it between launches.
// SEVERAL LAUNCHES AT ONCE. apexearth 2026-08-21: "Make sure the AI can
// logistic several separate nuke launches simultaneously. If it can only
// ever think 'I'll nuke here' and then that's the only place that gets it
// -- that is bad." Each volley OWNS the silos assigned to it: targets are
// ranked and funded in priority order, a volley spends only its own size,
// tracks and aborts on its own, and a silo that frees up mid-window can
// immediately fund the next target instead of idling behind one thought.
final class Volley {
	array<AIFloat3> spots;
	array<int> siloIds;   // exclusive: a silo serves one volley at a time
	AIFloat3 at;
	int until = 0;
	bool def = false;
	int need = 0;
	int stock0 = 0;       // summed stockpile of the assigned silos at launch
	uint tick = 0;
}
array<Volley@> gVolleys;

// Post-impact forgets, one entry per launched volley (stragglers seen
// mid-flight get forgotten 30s after launch, volley finished or not).
array<AIFloat3> gForgetAtQ;
array<int> gForgetFrameQ;
array<float> gForgetRQ;

// Every faction's silo: an ally's gift can be another faction's.
bool IsSiloDef(const CCircuitDef@ d)
{
	if (d is null)
		return false;
	const string n = d.GetName();
	return (n == "armsilo") || (n == "corsilo") || (n == "legsilo");
}

void NoteSiloFinished(CCircuitUnit@ unit, bool produced)
{
	if ((unit is null) || !IsSiloDef(unit.circuitDef))
		return;
	gSiloIds.insertLast(int(unit.id));
	if (!produced)
		gNkRecv.insertLast(int(unit.id));
}

// ONE NUKE DECISION PER TEAM (his 10-11): our AIs hand every silo to the
// richest of them, whose director then sizes each volley from the team's whole
// stockpile and pays for the missiles. Human allies never publish, so nothing
// goes to a person; a seat silent for 90 s is gone.
const string TV_NKINC = "nkinc";
const string TV_NKAT = "nkat";
const string TV_NKSILOS = "nksilos";
int gNkShareAt = 0;
int gNkGiven = 0;      // silos we built and handed over
float gNkEcoSeen = 0.f;  // the richest economy cell the last ranking found, for the silo want
int gNkIgnoreGrp = -1;   // the counter-map group the ranking prices as gone (unlock.as)
bool gNkQuiet = false;   // the counter map's re-rankings log nothing
array<int> gNkRecv;    // silos an ally handed us

int LiveSilos()
{
	int n = 0;
	for (uint i = 0; i < gSiloIds.length(); ++i) {
		if (ai.GetTeamUnit(Id(gSiloIds[i])) !is null)
			++n;
	}
	return n;
}

// For the build decision: a silo we handed over still counts as ours (up to
// what the holder still stands), one handed to us does not -- pooling moves
// silos, it does not change how many the team buys.
int SiloCountAdjust()
{
	int recv = 0;
	for (uint i = 0; i < gNkRecv.length(); ++i) {
		if ((gSiloIds.find(gNkRecv[i]) >= 0) && (ai.GetTeamUnit(Id(gNkRecv[i])) !is null))
			++recv;
	}
	int held = 0;
	array<Id>@ mates = ai.GetTeamIds();
	if (mates !is null) {
		for (uint i = 0; i < mates.length(); ++i) {
			const int t = int(mates[i]);
			if (t != ai.teamId) {
				const int h = int(ai.ReadTeamValue(t, TV_NKSILOS, 0.f));
				if (h > held)
					held = h;
			}
		}
	}
	return ((gNkGiven < held) ? gNkGiven : held) - recv;
}

void ShareSilos()
{
	if (ai.frame < gNkShareAt)
		return;
	gNkShareAt = ai.frame + 30 * SECOND;
	const float mine = (Market::gIncEma > 0.f) ? Market::gIncEma : Eco::MInc();
	const int have = LiveSilos();
	ai.PublishTeamValue(TV_NKINC, mine);
	ai.PublishTeamValue(TV_NKAT, float(ai.frame));
	ai.PublishTeamValue(TV_NKSILOS, float(have));
	if (have == 0)
		return;
	array<Id>@ mates = ai.GetTeamIds();
	if (mates is null)
		return;
	int to = -1;
	float best = mine;
	for (uint i = 0; i < mates.length(); ++i) {
		const int t = int(mates[i]);
		if (t == ai.teamId)
			continue;
		const float inc = ai.ReadTeamValue(t, TV_NKINC, -1.f);
		if ((inc < 0.f) || (ai.frame - int(ai.ReadTeamValue(t, TV_NKAT, -1.f)) > 90 * SECOND))
			continue;
		if ((inc > best) || ((inc == best) && (t < ai.teamId) && ((to < 0) || (t < to)))) {
			best = inc;
			to = t;
		}
	}
	if (to < 0)
		return;
	array<CCircuitUnit@> give;
	int own = 0;
	for (uint i = 0; i < gSiloIds.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gSiloIds[i]));
		if (u is null)
			continue;
		bool busy = false;
		for (uint v = 0; v < gVolleys.length(); ++v) {
			if (gVolleys[v].siloIds.find(gSiloIds[i]) >= 0)
				busy = true;
		}
		if (busy)
			continue;
		give.insertLast(u);
		if (gNkRecv.find(gSiloIds[i]) < 0)
			++own;
	}
	if (give.length() == 0)
		return;
	int stock = 0;
	for (uint i = 0; i < give.length(); ++i) {
		stock += give[i].GetStockpile();
		const int k = gSiloIds.find(int(give[i].id));
		if (k >= 0)
			gSiloIds.removeAt(k);
		const int r = gNkRecv.find(int(give[i].id));
		if (r >= 0)
			gNkRecv.removeAt(r);
	}
	// join-arrive: silos handed over where they stand, not a join
	ai.GiveUnits(give, to);
	gNkGiven += own;
	AiLog(Factory::T() + "apex: nuke share " + give.length() + " silo(s) with " + stock
		+ " missiles -> t=" + to + " (income " + int(mine) + " vs " + int(best) + ")");
}

// apex-patch (local) 99t: THE NUKE WAR (user 2026-12-10: "once the team has more than 10 nuke launchers, bombing
// runs should prioritise ANs and AI should recognise destroyed ANs and nuke in that vicinity").
// T1 team silos: ours plus allied silo buildings, cached 10 s.
int gTsAt = -1;
bool gTsOn = false;
int gTsN = 0;

int TeamSilos()
{
	if ((gTsAt >= 0) && (ai.frame < gTsAt + 10 * SECOND))
		return gTsN;
	gTsAt = ai.frame;
	int tsN = Market::SuperHave(Market::SC_SILO);
	Market::AllyStaticsSync();
	for (uint s = 0; s < Market::gAllyStDef.length(); ++s) {
		const int tsD = Market::gAllyStDef[s];
		if (Catalog::ValidId(tsD) && !Catalog::gMobile[tsD] && (Market::SuperClassOf(tsD) == Market::SC_SILO))
			++tsN;
	}
	gTsN = tsN;
	gTsOn = float(tsN) > ai.GetTunable("apex_anti_hunt_silos", TUNE_ANTI_HUNT_SILOS);
	return gTsN;
}

bool AntiHuntOn()
{
	TeamSilos();
	return gTsOn;
}

// T2 enemy anti-nukes counted here, from the enemy list: every anti-nuke def (static and mobile), dead and gone
// skipped, and a building our sight shows missing skipped (99m's ghost rule). Gathered once a frame.
int gAcAt = -1;
array<AIFloat3> gAcPos;

void AntiGather()
{
	if (gAcAt == ai.frame)
		return;
	gAcAt = ai.frame;
	gAcPos.resize(0);
	const int acTotal = aiEnemyMgr.GetEnemyUnitTotal();
	for (int e = 0; e < acTotal; ++e) {
		const int acD = aiEnemyMgr.GetEnemyUnitDefAt(e);
		if (!Catalog::ValidId(acD) || !Catalog::gAntiNuke[acD])
			continue;
		const int acLos = aiEnemyMgr.GetEnemyUnitLosAt(e);
		if ((acLos < 0) || ((acLos & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 acP = aiEnemyMgr.GetEnemyUnitPosAt(e);
		if (!Catalog::gMobile[acD] && ((acLos & 1) == 0) && ai.IsPosInLos(acP))
			continue;
		gAcPos.insertLast(acP);
	}
}

// T3 gaps: where an enemy anti-nuke died, for apex_anti_gap_s.
array<AIFloat3> gAgPos;
array<int> gAgAt;
int gAgLogAt = 0;

void NukeNoteAntiDeath(CCircuitDef@ edef, const AIFloat3& in pos)
{
	if ((edef is null) || !Catalog::ValidId(int(edef.id)) || !Catalog::gAntiNuke[int(edef.id)] || !OnMap(pos))
		return;
	gAgPos.insertLast(pos);
	gAgAt.insertLast(ai.frame);
	AiLog(Factory::T() + "apex: anti-dead t=" + ai.teamId + " def=" + edef.GetName()
		+ " at=" + int(pos.x) + "," + int(pos.z) + " silos=" + TeamSilos());
}

// The age in seconds of the youngest live gap covering pos, or -1.
int NukeGapAge(const AIFloat3& in pos)
{
	const int agLife = int(ai.GetTunable("apex_anti_gap_s", TUNE_ANTI_GAP_S)) * SECOND;
	for (int g = int(gAgAt.length()) - 1; g >= 0; --g) {
		if (ai.frame - gAgAt[uint(g)] > agLife) {
			gAgAt.removeAt(uint(g));
			gAgPos.removeAt(uint(g));
		}
	}
	const float agR = ai.GetTunable("apex_anti_cover", TUNE_ANTI_COVER);
	int agBest = -1;
	for (uint g = 0; g < gAgPos.length(); ++g) {
		if (gAgPos[g].distance2D(pos) > agR)
			continue;
		const int agAge = (ai.frame - gAgAt[g]) / SECOND;
		if ((agBest < 0) || (agAge < agBest))
			agBest = agAge;
	}
	return agBest;
}

float NukeGapMul(const AIFloat3& in pos)
{
	// review 99t: only where no anti-nuke still covers it, so a boosted target never needs a salvo we cannot fire
	return ((NukeGapAge(pos) >= 0) && (AntisCovering(pos) == 0))
		? ai.GetTunable("apex_anti_gap_mul", TUNE_ANTI_GAP_MUL) : 1.f;
}

// Antinukes covering pos, all three factions' defs. 2500 is the interceptor
// coverage radius in this game tree, close enough for "is this spot shielded".
int AntisCovering(const AIFloat3 &in pos)
{
	const float r = ai.GetTunable("apex_anti_cover", TUNE_ANTI_COVER);
	if (ai.GetTunable("apex_anti_count_script", TUNE_ANTI_COUNT_SCRIPT) > 0.f) {   // apex-patch (local) 99t
		AntiGather();
		int acN = 0;
		for (uint k = 0; k < gAcPos.length(); ++k) {
			if (gAcPos[k].distance2D(pos) <= r)
				++acN;
		}
		if (gNkIgnoreGrp >= 0)   // v0.5.28's counter map: price the ground as if that group were gone
			acN -= GroupAntisNear(gNkIgnoreGrp, pos, r);
		return (acN > 0) ? acN : 0;
	}
	return AntisCoveringEngine(pos);
}

int AntisCoveringEngine(const AIFloat3 &in pos)
{
	const float r = ai.GetTunable("apex_anti_cover", TUNE_ANTI_COVER);
	int n = 0;
	CCircuitDef@ a = ai.GetCircuitDef("armamd");
	CCircuitDef@ c = ai.GetCircuitDef("corfmd");
	CCircuitDef@ l = ai.GetCircuitDef("legabm");
	if (a !is null) n += ai.CountEnemyDefNear(a.id, pos, r);
	if (c !is null) n += ai.CountEnemyDefNear(c.id, pos, r);
	if (l !is null) n += ai.CountEnemyDefNear(l.id, pos, r);
	if (gNkIgnoreGrp >= 0)
		n -= GroupAntisNear(gNkIgnoreGrp, pos, r);
	return (n > 0) ? n : 0;
}

// ENEMY NUKE LAUNCHERS WE HAVE SEEN, whole map, cached. The antinuke want
// matches this count (apexearth 2026-08-19: "match needs based on how many
// nuke launchers the enemy has. Always assume 1 is needed") -- a hidden silo
// is covered by the floor of one, a second seen silo asks for a second anti.
int gFoeSiloN = 0;
int gFoeSiloNext = 167;   // phase offset -- see AiUpdate lockstep note

int EnemyNukeSilos()
{
	if (ai.frame < gFoeSiloNext)
		return gFoeSiloN;
	gFoeSiloNext = ai.frame + 10 * SECOND;
	const float w = float(AiTerrainWidth());
	const float h = float(AiTerrainHeight());
	AIFloat3 mid(w * 0.5f, 0.f, h * 0.5f);
	const float r = sqrt(w * w + h * h) * 0.5f + 1.f;
	int n = 0;
	CCircuitDef@ a = ai.GetCircuitDef("armsilo");
	CCircuitDef@ c = ai.GetCircuitDef("corsilo");
	CCircuitDef@ l = ai.GetCircuitDef("legsilo");
	if (a !is null) n += ai.CountEnemyDefNear(a.id, mid, r);
	if (c !is null) n += ai.CountEnemyDefNear(c.id, mid, r);
	if (l !is null) n += ai.CountEnemyDefNear(l.id, mid, r);
	gFoeSiloN = n;
	return n;
}

bool VolleyServes(const AIFloat3 &in p)
{
	const float r = ai.GetTunable("apex_nuke_resight_r", TUNE_NUKE_RESIGHT_R);
	for (uint v = 0; v < gVolleys.length(); ++v) {
		if (gVolleys[v].at.distance2D(p) <= r)
			return true;
	}
	return false;
}

// A target is worth the metal a warhead DESTROYS, not the metal standing there:
// the centre damage kills a fusion outright and takes a few percent of a T3
// walker, so a clump of T3 is a poor target and the economy a rich one (his 10-11).
float gWarheadD = -1.f;
float gWarheadR = 0.f;

void ReadWarhead(CCircuitUnit@ silo)
{
	if (gWarheadD > 0.f)
		return;
	const CCircuitDef@ d = silo.circuitDef;
	gWarheadD = d.GetRawDmg();
	gWarheadR = d.GetAoe();
	AiLog(Factory::T() + "apex: nuke warhead " + d.GetName() + " dmg=" + formatFloat(gWarheadD, "", 0, 0)
		+ " aoe=" + formatFloat(gWarheadR, "", 0, 0));
}

// Linear falloff to the blast edge; the game's edge effectiveness makes the rim hit harder, so this is the low side.
float KilledM(int d, float dist)
{
	if (!Catalog::ValidId(d) || (gWarheadD <= 0.f) || (dist >= gWarheadR))
		return 0.f;
	const float dmg = gWarheadD * (1.f - dist / gWarheadR);
	const float hp = Catalog::gHealth[d];
	return Catalog::gCostM[d] * ((hp > dmg) ? dmg / hp : 1.f);
}

// Buildings by where they stand; a group's mobile members only when seen or on radar now, each at its own distance
// from the aim: a remembered army has walked on (issue #5)
float GroupKilledM(int g, const AIFloat3 &in at, float memberDist = 0.f)
{
	float m = StructsKilledM(at);
	const int n = aiEnemyMgr.GetEnemyGroupUnitCount(g);
	for (int k = 0; k < n; ++k) {
		const int d = aiEnemyMgr.GetEnemyGroupUnitDef(g, k);
		if (!Catalog::ValidId(d) || !Catalog::gMobile[d] || !aiEnemyMgr.GetEnemyGroupUnitSeen(g, k))
			continue;
		const AIFloat3 q = aiEnemyMgr.GetEnemyGroupUnitPos(g, k);
		m += KilledM(d, OnMap(q) ? q.distance2D(at) : memberDist);
	}
	return m;
}

// the group's centre over what is still there: its buildings and the members seen or on radar now, by metal
AIFloat3 GroupSeenAim(int g, const AIFloat3 &in all)
{
	float w = 0.f, x = 0.f, z = 0.f;
	const int n = aiEnemyMgr.GetEnemyGroupUnitCount(g);
	for (int k = 0; k < n; ++k) {
		const int d = aiEnemyMgr.GetEnemyGroupUnitDef(g, k);
		if (!Catalog::ValidId(d) || (Catalog::gMobile[d] && !aiEnemyMgr.GetEnemyGroupUnitSeen(g, k)))
			continue;
		const AIFloat3 q = aiEnemyMgr.GetEnemyGroupUnitPos(g, k);
		if (!OnMap(q))
			continue;
		const float m = Catalog::gCostM[d];
		w += m;
		x += q.x * m;
		z += q.z * m;
	}
	if (w <= 0.f)
		return all;
	return AIFloat3(x / w, ai.GetElevationAt(AIFloat3(x / w, 0.f, z / w)), z / w);
}

// his 11-24: on allies, fire only when it kills far more of theirs (apex_nuke_ally_ratio times what it kills of our
// side); otherwise the target is out and the missile waits. g: group index, -1 economy, -2 base guess, -3 turret line
bool AllyHold(int g, const AIFloat3 &in at, float theirs)
{
	const float allies = ai.GetAllyBlastM(at, gWarheadR, gWarheadD);
	if ((allies <= 0.f) || (theirs >= ai.GetTunable("apex_nuke_ally_ratio", TUNE_NUKE_ALLY_RATIO) * allies))
		return false;
	if (!gNkQuiet)
		AiLog(Factory::T() + "apex: nuke-ally-hold g=" + g + " at=" + int(at.x) + "," + int(at.z)
		+ " theirs=" + int(theirs) + " allies=" + int(allies));
	return true;
}

// With our side under the blast, slide the aim off the target's centre (a quarter, half and three quarters of the
// radius, eight bearings) to where their kill less ours is best; g >= 0 prices a group's members at the offset, g < 0
// is economy ground (structures by where they stand).
float AimOffAllies(int g, const AIFloat3 &in p, float cost, AIFloat3 &out aim)
{
	aim = p;
	if (ai.GetAllyBlastM(p, gWarheadR, gWarheadD) <= 0.f)
		return cost;
	const float at0 = cost;
	float alliesBest = ai.GetAllyBlastM(p, gWarheadR, gWarheadD);
	for (int s = 1; s <= 3; ++s) {
		const float off = gWarheadR * 0.25f * float(s);
		for (int b = 0; b < 8; ++b) {
			const float ang = float(b) * 0.7853982f;
			const AIFloat3 q(p.x + off * cos(ang), p.y, p.z + off * sin(ang));
			if (!OnMap(q))
				continue;
			// a shift is for sparing our side only (11-24 game gate: kept for any better worth, it lifted targets
			// over the floor and fired 40% more warheads): it must hit fewer of ours, then the best worth among those
			const float aq = ai.GetAllyBlastM(q, gWarheadR, gWarheadD);
			if (aq >= alliesBest)
				continue;
			const float c = ((g >= 0) ? GroupKilledM(g, q, off) : StructsKilledM(q)) - OwnKilledM(q);
			if (c > cost) {
				cost = c;
				aim = q;
				alliesBest = aq;
			}
		}
	}
	if (AllyHold(g, aim, cost + OwnKilledM(aim)))
		return -1.f;
	if (!gNkQuiet && (aim.x != p.x || aim.z != p.z))
		AiLog(Factory::T() + "apex: nuke-aim-shift g=" + g + " from=" + int(p.x) + "," + int(p.z) + " to=" + int(aim.x) + "," + int(aim.z)
			+ " worth=" + int(at0) + "->" + int(cost) + " allies@centre=" + int(ai.GetAllyBlastM(p, gWarheadR, gWarheadD)));
	return cost;
}

// OUR OWN METAL UNDER THE BLAST (units at the warhead's falloff, buildings at their whole stake): a strike is worth
// what it kills of theirs less what it kills of ours
// (11-11 Comet Catcher watch: two defensive warheads on a 4.6k army took ~16k of our own -- AA bots, mohos, towers).
float OwnKilledM(const AIFloat3 &in at)
{
	if (gWarheadR <= 0.f)
		return 0.f;
	float m = Market::StakeAt(at, gWarheadR);
	const array<int>@ own = Market::OwnedDefs();
	for (uint i = 0; i < own.length(); ++i) {
		const int d = own[i];
		if (!Catalog::ValidId(d) || !Catalog::gMobile[d] || (Market::gOwnCount[d] <= 0))
			continue;
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(Catalog::Def(d), at, gWarheadR);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if (us[k] !is null)
				m += KilledM(d, us[k].GetPos(ai.frame).distance2D(at));
		}
	}
	// ...AND OUR SIDE'S (his 11-23 hosted game: a nuke of ours landed on our own air). The team hands every silo to
	// one seat, so the units under the blast are often another seat's or a human ally's, which the firing seat's own
	// count never saw. Priced like theirs: each allied unit by its distance and health.
	m += ai.GetAllyBlastM(at, gWarheadR, gWarheadD);
	return m;
}

// Their economy as we last saw it, sighted or remembered: buildings do not
// move, so out of sight is where the economy most likely still is. Ground a
// volley already spent is hidden until re-sighted and drops out here.
const uint NUKE_ECO_CANDS = 16;
array<AIFloat3> gNkStP;
array<int> gNkStD;
array<int> gNkEco;

void ScanEnemyStructs()
{
	gNkStP.resize(0);
	gNkStD.resize(0);
	gNkEco.resize(0);
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if (!Catalog::ValidId(d) || Catalog::gMobile[d])
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (4 | 8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
		if (!OnMap(p))
			continue;
		gNkStP.insertLast(p);
		gNkStD.insertLast(d);
		if ((Catalog::gExtractsM[d] > 0.f) || (Catalog::gMakeE[d] > 0.f) || (Catalog::gMakeM[d] > 0.f)
			|| (Catalog::gConvCapacity[d] > 0.f))
			gNkEco.insertLast(int(gNkStP.length()) - 1);
	}
	// The centres worth trying: the costliest economy buildings.
	if (gNkEco.length() > NUKE_ECO_CANDS) {
		array<int> top;
		for (uint e = 0; e < gNkEco.length(); ++e) {
			const float c = Catalog::gCostM[gNkStD[gNkEco[e]]];
			uint at = top.length();
			while ((at > 0) && (Catalog::gCostM[gNkStD[top[at - 1]]] < c))
				--at;
			if (at >= NUKE_ECO_CANDS)
				continue;
			top.insertAt(at, gNkEco[e]);
			if (top.length() > NUKE_ECO_CANDS)
				top.removeLast();
		}
		gNkEco = top;
	}
}

float StructsKilledM(const AIFloat3 &in at)
{
	float m = 0.f;
	const float sqR = gWarheadR * gWarheadR;
	for (uint i = 0; i < gNkStP.length(); ++i) {
		const float sq = gNkStP[i].SqDistance2D(at);
		if (sq < sqR)
			m += KilledM(gNkStD[i], sqrt(sq));
	}
	return m;
}

// The ranking, alone: the best target by its own score. ignoreGrp > -1 prices the ground as if that
// interceptor group of the counter map were gone (unlock.as); -1 is the director's own pick.
float NukeRank(int ignoreGrp, AIFloat3 &out bestPos, int &out bestAntis, float &out bestCost, bool &out bestDef,
	bool &out bestBreach, string &out bestKind, float &out ecoBest)
{
	bestPos = AIFloat3(-1.f, 0.f, -1.f);
	bestAntis = 0;
	bestCost = 0.f;
	bestDef = false;
	bestBreach = false;
	bestKind = "";
	ecoBest = 0.f;
	float bestScore = 0.f;
	gNkIgnoreGrp = ignoreGrp;
	// Pick the target: richest enemy cluster per antinuke covering it. Two
	// classes of target, one ranking:
	//  - BASE targets, deep on their ground (fwd >= 0.35): the original case.
	//  - DEFENSIVE targets, an army on OUR side of the midfield (apexearth
	//    2026-08-19: "prioritize nuking armies which are attacking us"). These
	//    outrank base targets by apex_nuke_def_bias, qualify at a lower value
	//    floor (a few missiles' worth, since the alternative is that army
	//    reaching our base), and are refused wherever our own army already
	//    stands -- a warhead must never land on our own fight. The
	//    apex_nuke_def_minfwd floor keeps it off the base itself: inside that
	//    the blast costs us more than the army does.
	const int nGroups = aiEnemyMgr.GetEnemyGroupCount();
	// 10k floor (apexearth: "filter the metal to target areas of 10k metal
	// or more if possible") -- with no qualifying target the missiles KEEP
	// SAVING, which is the point; the stockpile only grows.
	const float minValue = ai.GetTunable("apex_nuke_min_value", TUNE_NUKE_MIN_VALUE);
	// A defensive strike pays once the army is worth several missiles.
	const float missileM = ai.GetTunable("apex_nuke_missile_cost", TUNE_NUKE_MISSILE_COST);
	const float defMin = missileM * ai.GetTunable("apex_nuke_payoff", TUNE_NUKE_PAYOFF);
	const float allyMax = ai.GetTunable("apex_nuke_ally_max", TUNE_NUKE_ALLY_MAX);
	for (int i = 0; i < nGroups; ++i) {
		const AIFloat3 pAll = aiEnemyMgr.GetEnemyGroupPos(i);
		if (!OnMap(pAll))
			continue;
		if (VolleyServes(pAll))
			continue;   // a volley already owns this ground
		const float fwd = Military::ForwardFraction(pAll);
		const bool defensive = (fwd < 0.35f);
		if (defensive && (fwd < ai.GetTunable("apex_nuke_def_minfwd", TUNE_NUKE_DEF_MINFWD)))
			continue;
		const float rawCost = aiEnemyMgr.GetEnemyGroupCost(i);
		if (rawCost < (defensive ? defMin : minValue))
			continue;
		// ...except the army that would end the game (his 08-21, the emergency below): losing ours beats losing the base.
		const bool emergency = defensive && (rawCost >= ai.GetTunable("apex_nuke_emergency", TUNE_NUKE_EMERGENCY));
		const AIFloat3 p = GroupSeenAim(i, pAll);
		AIFloat3 aim = p;
		float cost = GroupKilledM(i, p) - (emergency ? 0.f : OwnKilledM(p));
		if (!emergency)
			cost = AimOffAllies(i, p, cost, aim);
		if (cost < (defensive ? defMin : minValue))
			continue;
		// WHO OWNS THIS GROUND, not "is any of ours near". GetAllyInflAt is
		// positive across our whole territory, so an absolute bar of 0 vetoed
		// every army attacking us -- exactly the case worth nuking. The net
		// crossing (ally minus enemy, the same question BaseContested asks) says
		// the enemy holds it: our units are not standing there, theirs are.
		// ...except an army big enough to end the game: apexearth 2026-08-21,
		// watching catapults close on the base while six warheads hit mex
		// fields: "We nuke the other side of the map instead of the army that
		// is about to kill us." Past this worth, losing some of our own units
		// to the blast beats losing the base.
		if (defensive && (ai.GetNetInflAt(p) >= allyMax)
			&& (rawCost < ai.GetTunable("apex_nuke_emergency", TUNE_NUKE_EMERGENCY)))
		{
			continue;
		}
		// UNSEEN IS NOT ZERO. AntisCovering counts antinukes we have SIGHTED, and
		// their base is the ground we scout least, so a shielded base read as bare
		// and got a single missile. Past apex_nuke_assume_from minutes a base is
		// assumed covered (apexearth's number: by then any enemy has had time to
		// build one), so a base strike saves for a salvo instead.
		//
		// NOT YET the second half of the rule -- "believe otherwise once you have
		// scouted and seen the lack thereof". Nothing here can say whether we ever
		// LOOKED at that ground; the C++ wrapper exposes no LOS query. Until it
		// does, an unscouted base and a scouted-empty one read the same.
		//
		// Field targets keep the sighted count: an army in the open is usually
		// outside any interceptor's radius.
		int antis = AntisCovering(p);
		const int assumeFrom = int(ai.GetTunable("apex_nuke_assume_from", TUNE_NUKE_ASSUME_FROM)
				* 60.f) * SECOND;
		if (!defensive && (ai.frame >= assumeFrom)) {
			const int assume = int(ai.GetTunable("apex_nuke_assume_antis", TUNE_NUKE_ASSUME_ANTIS));
			if (antis < assume)
				antis = assume;
		}
		float score = cost / float(1 + antis);
		if (defensive) {
			score *= ai.GetTunable("apex_nuke_def_bias", TUNE_NUKE_DEF_BIAS);
		} else {
			// The repeat-strike dampener: halved per prior volley on this
			// ground. Base ground only -- each attacking wave through the same
			// lane is a new army, and the intel-spend already stops re-fires
			// until the ground is re-sighted.
			const float decay = ai.GetTunable("apex_nuke_repeat_decay", TUNE_NUKE_REPEAT_DECAY);
			int hits = StrikesOn(p);
			if (!NukeStillWorth(cost, hits, minValue))
				continue;
			if (hits > 6)
				hits = 6;
			for (int h = 0; h < hits; ++h)
				score *= decay;
		}
		score *= NukeGapMul(aim);   // apex-patch (local) 99t: a dead anti's ground ranks first
		if (score > bestScore) {
			bestScore = score;
			bestPos = aim;
			bestAntis = antis;
			bestCost = cost;
			bestKind = defensive ? "army" : "group";
			bestDef = defensive;
		}
	}
	// THEIR ECONOMY, sighted or remembered: each costly economy building is a
	// centre, worth every structure the blast would kill around it.
	{
		const int assumeFromE = int(ai.GetTunable("apex_nuke_assume_from", TUNE_NUKE_ASSUME_FROM)
				* 60.f) * SECOND;
		const float decayE = ai.GetTunable("apex_nuke_repeat_decay", TUNE_NUKE_REPEAT_DECAY);
		for (uint c = 0; c < gNkEco.length(); ++c) {
			const AIFloat3 p = gNkStP[gNkEco[c]];
			if (VolleyServes(p) || (ai.GetNetInflAt(p) >= allyMax))
				continue;
			if (Military::ForwardFraction(p) < ai.GetTunable("apex_nuke_def_minfwd", TUNE_NUKE_DEF_MINFWD))
				continue;
			AIFloat3 aim = p;
			float cost = StructsKilledM(p);
			if (ai.GetAllyBlastM(p, gWarheadR, gWarheadD) > 0.f)
				cost = AimOffAllies(-1, p, cost - OwnKilledM(p), aim);
			if (cost > ecoBest)
				ecoBest = cost;
			if (cost < minValue)
				continue;
			int antis = AntisCovering(p);
			if (ai.frame >= assumeFromE) {
				const int assume = int(ai.GetTunable("apex_nuke_assume_antis", TUNE_NUKE_ASSUME_ANTIS));
				if (antis < assume)
					antis = assume;
			}
			float score = cost / float(1 + antis);
			int hits = StrikesOn(p);
			if (!NukeStillWorth(cost, hits, minValue))
				continue;
			if (hits > 6)
				hits = 6;
			for (int h = 0; h < hits; ++h)
				score *= decayE;
			score *= NukeGapMul(aim);   // apex-patch (local) 99t
			if (score > bestScore) {
				bestScore = score;
				bestPos = aim;
				bestAntis = antis;
				bestCost = cost;
				bestKind = "economy";
				bestDef = false;
			}
		}
	}
	// THE MIRRORED BASE, always a candidate. Group targeting is LOS-slaved
	// (hostileDatas keeps only units currently in LOS), so the enemy MAIN BASE
	// -- the ground we scout least -- can never win the ranking, and every
	// warhead chases whatever mex field our raiders happen to be looking at,
	// and none at all reaches a main base with no antinuke. In a boxed game
	// the enemy production base
	// sits at our own start mirrored across the map; it enters the ranking at
	// a standing value and the same assume/decay rules as any base ground.
	{
		// Where their base is believed to be when nothing of it is in sight. One enemy: the centre of what we have
		// seen of theirs, else their box (Front::FoeAnchor). A team: their start box -- the centroid of every
		// structure seen is the ground between their bases. Not our start mirrored through the centre, the empty far
		// corner on a side-by-side map (his 11-11 Full Metal Plate watch), unless nothing else is known.
		AIFloat3 mirror = (ai.GetEnemyTeamSize() <= 1) ? Front::FoeAnchor() : aiSetupMgr.GetEnemyBoxCentre();
		if (!OnMap(mirror))
			mirror = Front::FoeAnchor();
		if (!OnMap(mirror) && Builder::gHomeSet)
			mirror = AIFloat3(AiTerrainWidth() - Builder::gHomePos.x, 0.f, AiTerrainHeight() - Builder::gHomePos.z);
		mirror = NukeGuessOnBaseGround(mirror);
		if (OnMap(mirror) && !VolleyServes(mirror)) {
			const float theirsM = NukeMirrorWorth(mirror, ai.GetTunable("apex_nuke_base_value", TUNE_NUKE_BASE_VALUE));
			const float cost = AllyHold(-2, mirror, theirsM) ? -1.f : (theirsM - OwnKilledM(mirror));
			int antis = AntisCovering(mirror);
			const int assumeFrom2 = int(ai.GetTunable("apex_nuke_assume_from", TUNE_NUKE_ASSUME_FROM)
					* 60.f) * SECOND;
			if (ai.frame >= assumeFrom2) {
				const int assume = int(ai.GetTunable("apex_nuke_assume_antis", TUNE_NUKE_ASSUME_ANTIS));
				if (antis < assume)
					antis = assume;
			}
			float score = cost / float(1 + antis);
			const float decay = ai.GetTunable("apex_nuke_repeat_decay", TUNE_NUKE_REPEAT_DECAY);
			int hits = StrikesOn(mirror);
			if (hits > 6)
				hits = 6;
			for (int h = 0; h < hits; ++h)
				score *= decay;
			if (!NukeStillWorth(cost, StrikesOn(mirror), minValue))
				score = 0.f;   // two blind strikes on the guessed base: nothing believed left there
			if (score > bestScore) {
				bestScore = score;
				bestPos = mirror;
				bestAntis = antis;
				bestCost = cost;
				bestKind = "base-guess";
				bestDef = false;
			}
		}
	}
	// The turret line the team means to break, under its MISSILE plan.
	if (Market::gPlan == Market::NG_MISSILE) {
		AIFloat3 line;
		float lineR = 0.f, lineM = 0.f;
		if (Military::TurretTarget(line, lineR, lineM) && OnMap(line) && !VolleyServes(line) && !AllyHold(-3, line, lineM)) {
			const int antis = AntisCovering(line);
			const float score = lineM / float(1 + antis) * Market::NG_MUL;
			if (score > bestScore) {
				bestScore = score;
				bestPos = line;
				bestAntis = antis;
				bestCost = lineM;
				bestKind = "line";
				bestDef = false;
				bestBreach = true;
			}
		}
	}
	gNkIgnoreGrp = -1;
	return bestScore;
}

void UpdateNukes()
{
	NukeLookSweep();
	if (ai.GetTunable("apex_brain_nuke", TUNE_BRAIN_NUKE) <= 0.f)
		return;
	ShareSilos();
	if ((gSiloIds.length() == 0) || (ai.frame < gNukeNextEval))
		return;
	gNukeNextEval = ai.frame + 5 * SECOND;

	// Live silos and the pooled stockpile.
	array<CCircuitUnit@> silos;
	int stock = 0;
	for (uint i = 0; i < gSiloIds.length(); ) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gSiloIds[i]));
		if (u is null) {
			gSiloIds.removeAt(i);
			continue;
		}
		silos.insertLast(u);
		stock += u.GetStockpile();
		++i;
	}
	if (silos.length() == 0)
		return;
	ReadWarhead(silos[0]);

	// The scheduled post-impact forgets, volleys in progress or not.
	for (uint i = 0; i < gForgetFrameQ.length(); ) {
		if (ai.frame < gForgetFrameQ[i]) {
			++i;
			continue;
		}
		const int n = ai.ForgetEnemiesNear(gForgetAtQ[i], gForgetRQ[i]);
		AiLog(Factory::T() + "apex: nuke ground confirmed -- forgot "
			+ n + " remembered enemies at the impact");
		gForgetAtQ.removeAt(i);
		gForgetFrameQ.removeAt(i);
		gForgetRQ.removeAt(i);
	}

	// Each volley in progress WALKS its aim across its spread line each tick:
	// a silo's standing order sends every missile to one point, so scatter has
	// to come from re-aiming between launches -- apexearth: "if we're
	// launching 5 give them a little bit of area or line/curve so they don't
	// land all in exactly the same spot."
	for (uint v = 0; v < gVolleys.length(); ) {
		Volley@ vol = gVolleys[v];
		// Resolve this volley's silos; drop the dead.
		array<CCircuitUnit@> mine;
		int vStock = 0;
		for (uint i = 0; i < vol.siloIds.length(); ) {
			CCircuitUnit@ u = ai.GetTeamUnit(Id(vol.siloIds[i]));
			if (u is null) {
				vol.siloIds.removeAt(i);
				continue;
			}
			mine.insertLast(u);
			vStock += u.GetStockpile();
			++i;
		}
		bool done = (ai.frame >= vol.until) || (mine.length() == 0);
		// A DEFENSIVE VOLLEY TRACKS ITS ARMY, and is called off if our own
		// army has since closed to the ground -- missiles already flying are
		// spent, but no more follow into our line.
		if (!done && vol.def) {
			if (ai.GetNetInflAt(vol.at) >= ai.GetTunable("apex_nuke_ally_max", TUNE_NUKE_ALLY_MAX)) {
				for (uint i = 0; i < mine.length(); ++i)
					mine[i].CmdStop();
				AiLog(Factory::T() + "apex: defensive volley aborted -- our army holds the target ground");
				done = true;
			} else {
				const int nG = aiEnemyMgr.GetEnemyGroupCount();
				float bestD = 1500.f * 1500.f;
				AIFloat3 now = vol.at;
				bool found = false;
				for (int i = 0; i < nG; ++i) {
					const AIFloat3 gp = aiEnemyMgr.GetEnemyGroupPos(i);
					if (!OnMap(gp))
						continue;
					const float d = gp.SqDistance2D(vol.at);
					if (d < bestD) {
						bestD = d;
						now = gp;
						found = true;
					}
				}
				if (found && (now.SqDistance2D(vol.at) > 100.f * 100.f)) {
					const AIFloat3 delta = now - vol.at;
					for (uint i = 0; i < vol.spots.length(); ++i) {
						AIFloat3 moved = vol.spots[i] + delta;
						if (OnMap(moved))
							vol.spots[i] = moved;
					}
					vol.at = now;
				}
			}
		}
		// THE VOLLEY SPENDS ITS SIZE, NOT ITS SILOS' WHOLE STOCK: fired =
		// this volley's own stock delta; at the sized count its silos stand
		// down and go back in the pool for the next target.
		if (!done && (vol.stock0 - vStock >= vol.need)) {
			for (uint i = 0; i < mine.length(); ++i)
				mine[i].CmdStop();
			AiLog(Factory::T() + "apex: volley complete -- " + (vol.stock0 - vStock)
				+ " fired, " + vStock + " left in its silos");
			done = true;
		}
		if (done) {
			gVolleys.removeAt(v);
			continue;
		}
		// Defensive volleys re-issue even a single spot: the tracking shift
		// only lands if the standing order is refreshed.
		if ((vol.spots.length() > 1) || (vol.def && vol.spots.length() > 0)) {
			for (uint i = 0; i < mine.length(); ++i) {
				const uint sp = (i + vol.tick) % vol.spots.length();
				mine[i].CmdAttackGround(vol.spots[sp]);
			}
			++vol.tick;
		}
		++v;
	}

	// Silos not serving a volley are free to fund the next target.
	array<CCircuitUnit@> freeSilos;
	int freeStock = 0;
	for (uint i = 0; i < silos.length(); ++i) {
		bool busy = false;
		for (uint v = 0; v < gVolleys.length() && !busy; ++v) {
			if (gVolleys[v].siloIds.find(int(silos[i].id)) >= 0)
				busy = true;
		}
		if (!busy) {
			freeSilos.insertLast(silos[i]);
			freeStock += silos[i].GetStockpile();
		}
	}
	if (freeSilos.length() == 0)
		return;
	silos = freeSilos;
	stock = freeStock;

	const double _t = Perf::T0();
	ScanEnemyStructs();
	AIFloat3 bestPos;
	int bestAntis = 0;
	float bestCost = 0.f;
	float ecoBest = 0.f;
	bool bestDef = false;
	bool bestBreach = false;
	string bestKind = "";
	const float bestScore = NukeRank(-1, bestPos, bestAntis, bestCost, bestDef, bestBreach, bestKind, ecoBest);
	gNkEcoSeen = ecoBest;
	Perf::Add("nuke.rank", _t);

	if (bestScore <= 0.f) {
		if (ai.frame >= gNukeNextLog) {
			gNukeNextLog = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: nukes saving, no target worth a warhead"
				+ " (stock " + stock + ", best economy cell " + formatFloat(ecoBest, "", 0, 0) + " of " + gNkEco.length() + " centres, " + gNkStP.length() + " structures known)");
		}
		return;
	}

	// Volley size scales with the shield, not a flat number: an undefended
	// base eats the first missile; each antinuke costs apex_nuke_per_anti
	// extra missiles to saturate. Fire only when the pool covers it. A
	// defensive volley is additionally sized to the ARMY's worth: one blast
	// covers a clump, and each further missile pays only if there is another
	// apex_nuke_value_per of army spread beyond it -- "an optimum # of nukes",
	// derived from value per missile rather than a flat count. Sized against
	// SIGHTED interceptors only. The assumed anti keeps shaping the RANKING
	// above, but a salvo bar of 1+8 against an anti nobody has ever seen held
	// 7 missiles in their silos for 17 minutes while catapults closed. If an
	// unseen anti eats part of a lean volley, the re-sight rules price the
	// ground correctly next time.
	{   // apex-patch (local) 99t: the target sits in a dead anti's gap; the script and engine counts side by side
		const int ngAge = NukeGapAge(bestPos);
		if ((ngAge >= 0) && (ai.frame >= gAgLogAt)) {
			gAgLogAt = ai.frame + 30 * SECOND;
			AiLog(Factory::T() + "apex: nuke-gap t=" + ai.teamId + " at=" + int(bestPos.x) + "," + int(bestPos.z)
				+ " age=" + ngAge + " kind=" + bestKind + " antis=" + AntisCovering(bestPos)
				+ " engine=" + AntisCoveringEngine(bestPos) + " stock=" + stock);
		}
	}
	int needed = 1 + AntisCovering(bestPos)
			* int(ai.GetTunable("apex_nuke_per_anti", TUNE_NUKE_PER_ANTI));
	if (bestBreach)
		needed += int(bestCost / ai.GetTunable("apex_nuke_value_per", TUNE_NUKE_VALUE_PER));
	if (bestDef) {
		int extra = int(bestCost / ai.GetTunable("apex_nuke_value_per", TUNE_NUKE_VALUE_PER));
		if (extra > 3)
			extra = 3;
		needed += extra;
	}
	// BRUTE FORCE (his 11-05: "25 nuclear missile launchers ... just launch them all at one little area; you'll
	// probably get them"; BARb builds one anti). Base ground assumed covered beyond what we have seen: once the free
	// stockpile already beats the assumed antis, the whole of it goes in one volley. Short of that the lean volley
	// above still fires -- never held for the bar (the 17-minute hold this sizing replaced).
	bool brute = false;
	if (!bestDef && !bestBreach && (bestAntis > AntisCovering(bestPos))) {
		const int bar = 1 + bestAntis * int(ai.GetTunable("apex_nuke_per_anti", TUNE_NUKE_PER_ANTI));
		if (stock >= bar) {
			needed = stock;
			brute = true;
		}
		// a blind strike already went here and the ground is still worth one: the next is sized to the antis assumed
		// there, so a second lone missile does not follow the first into the same anti
		if (!brute && (StrikesOn(bestPos) > 0) && (needed < bar))
			needed = bar;
	}
	if (stock < needed) {
		if (ai.frame >= gNukeNextLog) {
			gNukeNextLog = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: nukes saving " + stock + "/" + needed
				+ " for a target worth " + formatFloat(bestCost, "", 0, 0)
				+ " behind " + bestAntis + " antinukes" + (bestBreach ? " (the line, plan MISSILE)" : "") + " kind=" + bestKind + " ecoBest=" + formatFloat(ecoBest, "", 0, 0));
		}
		return;
	}

	// THE VOLLEY: a subset of the free silos, one location, sized to the
	// target. Silos join until their pooled stockpile covers the need; the
	// rest stay free, so a second target can be funded on the next tick --
	// several separate launches in flight at once.
	Volley vol;
	vol.at = bestPos;
	vol.def = bestDef;
	vol.need = needed;
	vol.until = ai.frame + (bestDef
		? int(ai.GetTunable("apex_nuke_def_window", TUNE_NUKE_DEF_WINDOW)) * SECOND
		: 90 * SECOND);
	int assigned = 0;
	for (uint i = 0; (i < silos.length()) && (assigned < needed); ++i) {
		vol.siloIds.insertLast(int(silos[i].id));
		assigned += silos[i].GetStockpile();
	}
	vol.stock0 = assigned;
	vol.spots.insertLast(bestPos);
	{
		AIFloat3 dir = bestPos - silos[0].GetPos(ai.frame);
		if (dir.SqLength2D() > 1.f) {
			dir.SafeNormalize2D();
			const AIFloat3 perp(-dir.z, 0.f, dir.x);
			const float step = ai.GetTunable("apex_nuke_spread", TUNE_NUKE_SPREAD);
			const int arms = (assigned >= 5) ? 2 : 1;
			for (int a = 1; a <= arms; ++a) {
				AIFloat3 p1 = bestPos + perp * (step * float(a));
				AIFloat3 p2 = bestPos - perp * (step * float(a));
				if (OnMap(p1)) vol.spots.insertLast(p1);
				if (OnMap(p2)) vol.spots.insertLast(p2);
			}
		}
	}
	for (uint i = 0; i < vol.siloIds.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(vol.siloIds[i]));
		if (u !is null)
			u.CmdAttackGround(vol.spots[i % vol.spots.length()]);
	}
	gVolleys.insertLast(vol);
	// The permanent repeat dampener is for ground that gets rebuilt; each
	// attacking wave through the same lane is a new army and must stay
	// targetable, so defensive strikes leave no mark on it.
	if (!bestDef)
		NoteStrikeOn(bestPos);
	// COMMITTING THE VOLLEY SPENDS THE INTEL. Everything remembered in the
	// whole target area is marked unseen NOW, not 30s later: the missiles are
	// paid for, and until a scout or radar actually sights enemies there
	// again (which un-hides them through the engine's own LOS events) the
	// ground cannot re-qualify -- apexearth, after 20 nukes on one spot:
	// "diminish the urge to send nukes to the same place until we sight
	// enemies there again." Lag-proof by construction: no timer, only
	// sighting revives a target.
	const int spent = ai.ForgetEnemiesNear(bestPos,
			ai.GetTunable("apex_nuke_resight_r", TUNE_NUKE_RESIGHT_R));
	AiLog(Factory::T() + "apex: nuke intel spent -- " + spent
		+ " remembered enemies need re-sighting before this ground qualifies again");
	gForgetAtQ.insertLast(bestPos);
	gForgetFrameQ.insertLast(ai.frame + 30 * SECOND);   // stragglers seen mid-flight
	// The forget covers the whole spread line, not just the center blast.
	gForgetRQ.insertLast(960.f + ai.GetTunable("apex_nuke_spread", TUNE_NUKE_SPREAD)
			* float(vol.spots.length() / 2));
	AiLog(Factory::T() + "apex: NUKE VOLLEY " + assigned + " missiles in "
		+ vol.siloIds.length() + " silo(s) (" + needed + " needed, "
		+ gVolleys.length() + " volleys live) at "
		+ int(bestPos.x) + "," + int(bestPos.z)
		+ " worth " + formatFloat(bestCost, "", 0, 0)
		+ " antis=" + bestAntis + (bestDef ? " DEFENSIVE" : "") + " kind=" + bestKind + (brute ? " BRUTE" : "") + " ecoBest=" + formatFloat(ecoBest, "", 0, 0));
}

//------------------------------------------------------------------------------
// NUKE PRESSURE (his 10-19: "we need to be more responsive about building enough anti nuke when enemy is
// launching a lot of nukes"). Every enemy missile a player could see counts: one our antis shot down (an anti's
// stockpile dropped) or one that landed on us (a unit killed by a silo). An anti stops one missile per restock,
// so the antis wanted are the missiles seen within one restock, measured on our own antis; until one has
// restocked, every missile seen so far. Read by Market::SuperTarget.
//------------------------------------------------------------------------------
array<int> gNpShotAt;
array<int> gNpAntiId;
array<int> gNpAntiStock;
array<int> gNpAntiUpAt;
array<AIFloat3> gNpAntiPos;
float gNpRefillS = -1.f;
int gNpNext = 0;
int gNpHitAt = -1000000;
AIFloat3 gNpHitPos;
int gNpLogAt = 0;

void NukeShotNote(const string &in how)
{
	gNpShotAt.insertLast(ai.frame);
	gNpLastShotAt = ai.frame;
	if (ai.frame >= gNpLogAt) {
		gNpLogAt = ai.frame + 10 * SECOND;
		AiLog(Factory::T() + "apex: nukepress t=" + ai.teamId + " " + how + " recent=" + NukeShotsRecent()
			+ " seen=" + gNpShotAt.length() + " refill=" + int(gNpRefillS) + "s silos=" + EnemyNukeSilos());
	}
}

// One missile kills many units at once: a kill near the last within a few seconds is the same missile.
void NukeHitNote(CCircuitUnit@ unit, CCircuitDef@ attackerDef)
{
	if ((unit is null) || (attackerDef is null)
		|| (Market::SuperClassOf(int(attackerDef.id)) != Market::SC_SILO))
		return;
	const AIFloat3 p = unit.GetPos(ai.frame);
	if ((ai.frame - gNpHitAt < 3 * SECOND) && (p.distance2D(gNpHitPos) < 1500.f))
		return;
	gNpHitAt = ai.frame;
	gNpHitPos = p;
	NukeShotNote("landed");
}

// THE WORST SALVO (his 10-19: "antis can defend against about 6 nukes at once, but if enemy makes ~10 nukes and
// launches all on your base you WILL die... ensure you can survive enemy volleys, you can get it all through
// math"). Every silo we have seen is assumed full -- its stock limit, read from its weapon -- because they fire
// together; missiles already seen in one restock floor it for silos nobody has seen. Restock speed (his 10-19)
// enters AntisForSalvo twice: our refill keeping pace with theirs, and the race to full stock.
int gNpSalvoAt = -1;
int gNpTeamSalvo = 0;   // apex-patch (local): the largest such volley any teammate published
int gNpSalvo = 0;
int gNpVolleyMax = 0;     // the most missiles seen within one restock, all game
int gNpHidden = 0;        // silos nobody has seen that the biggest volley implies
int gNpLastShotAt = 0;
float gNpFullInS = 0.f;   // seconds until every seen silo could be full (0: it could be now)
float gNpFoeRate = 0.f;   // missiles per second their seen silos restock
array<int> gNpSiloDef;    // a seen silo type, and the frame each of its seen copies was first counted
array<array<int>@> gNpSiloSeen;

// Our anti's real restock: never faster than its weapon says, slower when we measure it slower (an energy
// stall slows every stockpile).
float AntiRestockS()
{
	float t = 0.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gAntiNuke[d] && !Catalog::gMobile[d] && Catalog::gAvailable[d]) {
			CCircuitDef@ cd = Catalog::Def(d);
			if ((cd !is null) && (cd.GetStockTime() > t))
				t = cd.GetStockTime();
		}
	}
	if (gNpRefillS > t)
		t = gNpRefillS;
	return (t > 1.f) ? t : 90.f;
}

int NukeSalvoMax()
{
	if (ai.frame - gNpSalvoAt < 5 * SECOND)
		return gNpSalvo;
	gNpSalvoAt = ai.frame;
	const float w = float(AiTerrainWidth());
	const float h = float(AiTerrainHeight());
	const AIFloat3 mid(w * 0.5f, 0.f, h * 0.5f);
	const float r = sqrt(w * w + h * h) * 0.5f + 1.f;
	int s = 0;
	float fullIn = 0.f;
	float rate = 0.f;
	int hidLim = 0;
	float hidPer = 120.f;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Market::SuperClassOf(d) != Market::SC_SILO)
			continue;
		CCircuitDef@ cd = Catalog::Def(d);
		if (cd is null)
			continue;
		if (cd.GetStockLimit() > hidLim) {
			hidLim = cd.GetStockLimit();
			hidPer = (cd.GetStockTime() > 1.f) ? cd.GetStockTime() : 120.f;
		}
		const int n = ai.CountEnemyDefNear(cd.id, mid, r);
		int at = gNpSiloDef.find(d);
		if ((at < 0) && (n > 0)) {
			gNpSiloDef.insertLast(d);
			array<int> a;
			gNpSiloSeen.insertLast(a);
			at = int(gNpSiloDef.length()) - 1;
		}
		if (at < 0)
			continue;
		// A copy first counted now has been stocking at least since now; one that vanished is dropped from the
		// newest end, so the oldest (fullest) estimate stays.
		array<int>@ seen = gNpSiloSeen[uint(at)];
		while (int(seen.length()) < n)
			seen.insertLast(ai.frame);
		while (int(seen.length()) > n)
			seen.removeLast();
		const int lim = (cd.GetStockLimit() > 0) ? cd.GetStockLimit() : 1;
		const float per = (cd.GetStockTime() > 1.f) ? cd.GetStockTime() : 120.f;
		s += n * lim;
		rate += float(n) / per;
		for (uint i = 0; i < seen.length(); ++i) {
			const float have = 1.f + float(ai.frame - seen[i]) / float(SECOND) / per;
			const float left = (have >= float(lim)) ? 0.f : (float(lim) - have) * per;
			if (left > fullIn)
				fullIn = left;
		}
	}
	const int shots = NukeShotsRecent();
	// SILOS NOBODY HAS SEEN (GitHub #6): the biggest volley that reached us was fired by silos, seen or not.
	// What the seen ones cannot account for is laid to unseen ones, held to the same assumption as a seen
	// silo: full when they fire, restocking since their last missile.
	// a volley is the missiles within one restock; before ours is measured the weapon's own time is the window
	const int vol = (gNpRefillS > 0.f) ? shots : NukeShotsWithin(AntiRestockS());
	if (vol > gNpVolleyMax)
		gNpVolleyMax = vol;
	gNpHidden = 0;
	if ((gNpVolleyMax > s) && (hidLim > 0)) {
		gNpHidden = int(ceil(float(gNpVolleyMax - s) / float(hidLim)));
		s += gNpHidden * hidLim;
		rate += float(gNpHidden) / hidPer;
		const float left = float(hidLim) * hidPer - float(ai.frame - gNpLastShotAt) / float(SECOND);
		if (left > fullIn)
			fullIn = left;
	}
	gNpSalvo = (shots > s) ? shots : s;
	gNpFullInS = (shots > s) ? 0.f : fullIn;
	gNpFoeRate = rate;
	// apex-patch (local): THE WORST VOLLEY ANYONE ON OUR SIDE TOOK. v0.5.28 keeps our own biggest volley
	// (gNpVolleyMax) for the game; a teammate's volley still never counted, so a side that never saw their silos kept
	// one anti a base and lost base after base to the same salvo. Ours is shared through a team value.
	// ACCEPTED: one unusually large volley keeps the anti count high for the rest of the game.
	if (ai.GetTunable("apex_nuke_salvo_keep", TUNE_NUKE_SALVO_KEEP) > 0.f) {
		int npBest = 0;
		gNpTeamSalvo = 0;
		array<Id>@ npMates = ai.GetTeamIds();
		for (uint npI = 0; (npMates !is null) && (npI < npMates.length()); ++npI) {
			const int npT = int(npMates[npI]);
			if (npT == ai.teamId)
				continue;
			const int npV = int(ai.ReadTeamValue(npT, "npsalvo", 0.f));
			if (npV > gNpTeamSalvo)
				gNpTeamSalvo = npV;
		}
		if (gNpTeamSalvo > npBest)
			npBest = gNpTeamSalvo;
		// A remembered or teammate volley is a count, not silos full right now: their fill time is left far off, so the
		// restock race in AntisForSalvo does not raise the count past the one-per-3 ruling.
		if (npBest > gNpSalvo) {
			gNpSalvo = npBest;
			if (shots <= s)
				gNpFullInS = 86400.f;
		}
	}
	return gNpSalvo;
}

// Antis one target needs, from three things the game's numbers settle: their worst salvo held at once
// (~TUNE_ANTI_AT_ONCE each, never above an anti's own limit), our restock keeping pace with theirs, and the
// race to full stock -- the antis over the target, k, holding `stock` now, refill (salvo - stock) at k per
// restock and must get there before their silos can be full. k <= 0 asks the count alone.
int AntisForSalvo(int k = -1, int stock = 0)
{
	const int s = NukeSalvoMax();
	if (s <= 0)
		return 0;
	float per = ai.GetTunable("apex_anti_at_once", TUNE_ANTI_AT_ONCE);
	int lim = 0;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gAntiNuke[d] && !Catalog::gMobile[d] && Catalog::gAvailable[d]) {
			CCircuitDef@ cd = Catalog::Def(d);
			if ((cd !is null) && (cd.GetStockLimit() > lim))
				lim = cd.GetStockLimit();
		}
	}
	if ((lim > 0) && (float(lim) < per))
		per = float(lim);
	if (per < 1.f)
		per = 1.f;
	int need = int(ceil(float(s) / per));
	// apex-patch (local): the user's ruling (2026-12-10), one anti per 3 missiles of the volley, rounded down; a volley
	// of 1-2 gives 0 here and the count's other rules keep one. 0 = the stock ceil(s / per).
	const float perN = ai.GetTunable("apex_anti_per_nukes", TUNE_ANTI_PER_NUKES);
	if (perN >= 1.f)
		need = int(floor(float(s) / perN));
	const float tA = AntiRestockS();
	const int pace = int(ceil(gNpFoeRate * tA));
	if (pace > need)
		need = pace;
	if (k > 0) {
		const float missing = float(s - stock);
		if (missing > 0.f) {
			// at k antis the stock is full in missing / k restocks; that must not be later than their silos
			// already full on their side, it is one restock away: each anti then has one to gain
			const float tThem = (gNpFullInS > tA) ? gNpFullInS : tA;
			const int race = int(ceil(missing * tA / tThem));
			if (race > need)
				need = race;
		}
	}
	return need;
}

// What the antis over a point can stop right now: each its stock, up to what one stops at once.
int AntiStockNear(const AIFloat3& in p, float r)
{
	const int per = int(ai.GetTunable("apex_anti_at_once", TUNE_ANTI_AT_ONCE));
	int s = 0;
	for (uint i = 0; (i < gNpAntiPos.length()) && (i < gNpAntiStock.length()); ++i) {
		if (gNpAntiPos[i].distance2D(p) <= r)
			s += (gNpAntiStock[i] < per) ? gNpAntiStock[i] : per;
	}
	return s;
}

int NukeShotsWithin(float sec)
{
	const int from = ai.frame - int(sec * float(SECOND));
	int n = 0;
	for (uint i = 0; i < gNpShotAt.length(); ++i) {
		if (gNpShotAt[i] >= from)
			++n;
	}
	return n;
}

int NukeShotsRecent()
{
	if (gNpShotAt.length() == 0)
		return 0;
	if (gNpRefillS <= 0.f)
		return int(gNpShotAt.length());
	const int from = ai.frame - int(gNpRefillS * float(SECOND));
	int n = 0;
	for (uint i = 0; i < gNpShotAt.length(); ++i) {
		if (gNpShotAt[i] >= from)
			++n;
	}
	return n;
}

bool gNpFactsLogged = false;
int gNpMathLogAt = 0;
void NukePressureTick()
{
	if (ai.frame < gNpNext)
		return;
	gNpNext = ai.frame + 5 * SECOND;
	if (ai.GetTunable("apex_nuke_salvo_keep", TUNE_NUKE_SALVO_KEEP) > 0.f)   // apex-patch (local)
		ai.PublishTeamValue("npsalvo", float(gNpVolleyMax));
	if (!gNpFactsLogged) {
		gNpFactsLogged = true;
		string ln = "apex: nukemath facts";
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (!(Catalog::gAntiNuke[d] && !Catalog::gMobile[d]) && (Market::SuperClassOf(d) != Market::SC_SILO))
				continue;
			CCircuitDef@ cd = Catalog::Def(d);
			if (cd !is null)
				ln += " " + cd.GetName() + "=" + cd.GetStockLimit() + "/" + int(cd.GetStockTime()) + "s";
		}
		AiLog(ln + " atOnce=" + int(ai.GetTunable("apex_anti_at_once", TUNE_ANTI_AT_ONCE)));
	}
	if ((ai.frame >= gNpMathLogAt) && (NukeSalvoMax() > 0)) {
		gNpMathLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: nukemath t=" + ai.teamId + " salvo=" + gNpSalvo + " fullIn=" + int(gNpFullInS)
			+ "s foeRate=" + formatFloat(gNpFoeRate * 60.f, "", 0, 2) + "/min restock=" + int(AntiRestockS())
			+ "s antis=" + gNpAntiId.length() + " countNeed=" + AntisForSalvo()
			+ " volleyMax=" + gNpVolleyMax + " hidden=" + gNpHidden
			+ " team=" + gNpTeamSalvo);   // apex-patch (local)
	}
	array<int> seenId;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAntiNuke[d] || Catalog::gMobile[d])
			continue;
		CCircuitDef@ cdef = Catalog::Def(d);
		if ((cdef is null) || (cdef.count <= 0))
			continue;
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(cdef, AIFloat3(0.f, 0.f, 0.f), 0.f);
		for (uint i = 0; (us !is null) && (i < us.length()); ++i) {
			CCircuitUnit@ u = us[i];
			if (u is null)
				continue;
			const int id = int(u.id);
			const int stock = u.GetStockpile();
			seenId.insertLast(id);
			const int at = gNpAntiId.find(id);
			if (at < 0) {
				gNpAntiId.insertLast(id);
				gNpAntiStock.insertLast(stock);
				gNpAntiUpAt.insertLast(-1);
				gNpAntiPos.insertLast(u.GetPos(ai.frame));
				continue;
			}
			const int was = gNpAntiStock[uint(at)];
			for (int k = stock; k < was; ++k)
				NukeShotNote("intercepted");
			if (stock > was) {
				if (gNpAntiUpAt[uint(at)] >= 0) {
					const float dt = float(ai.frame - gNpAntiUpAt[uint(at)]) / float(SECOND) / float(stock - was);
					gNpRefillS = (gNpRefillS > 0.f) ? (0.8f * gNpRefillS + 0.2f * dt) : dt;
				}
				gNpAntiUpAt[uint(at)] = ai.frame;
			}
			gNpAntiStock[uint(at)] = stock;
			gNpAntiPos[uint(at)] = u.GetPos(ai.frame);
		}
	}
	// A dead anti leaves the ledger; missiles older than four restocks leave the count.
	for (uint i = 0; i < gNpAntiId.length(); ) {
		if (seenId.find(gNpAntiId[i]) < 0) {
			gNpAntiId.removeAt(i);
			gNpAntiStock.removeAt(i);
			gNpAntiUpAt.removeAt(i);
			gNpAntiPos.removeAt(i);
			continue;
		}
		++i;
	}
	if (gNpRefillS > 0.f) {
		const int keep = ai.frame - int(4.f * gNpRefillS * float(SECOND));
		while ((gNpShotAt.length() > 0) && (gNpShotAt[0] < keep))
			gNpShotAt.removeAt(0);
	}
}

}  // namespace Brain
