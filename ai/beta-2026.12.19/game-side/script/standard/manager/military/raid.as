namespace Military {

// Raid ground and power: what the army layer and pricing read about raiding.

float TaskPower(IUnitTask@ t)
{
	if ((t is null) || t.IsDead())
		return 0.f;
	array<CCircuitUnit@>@ on = t.GetUnits();
	if (on is null)
		return 0.f;
	float p = 0.f;
	for (uint i = 0; i < on.length(); ++i) {
		if ((on[i] !is null) && (on[i].circuitDef !is null))
			p += on[i].circuitDef.power;
	}
	return p;
}

// GROUND OF THEIRS THAT NOTHING IS HOLDING.
//
// Candidates are the map's own metal spots -- the only per-place list the
// script layer has, and the thing raids are for. A spot counts as theirs when
// it is nearer their anchor than ours, which needs no threshold and no
// scouting. `prize` is enemy metal standing on it, `guard` is the influence
// that would shoot at us there; the best spot is the most metal per unit of
// guard. Returns false when nothing of theirs has been seen at any of them,
// which is the honest reading before contact.
bool gRaidPrizeLogged = false;
bool gRaidBlindLogged = false;
// HOW MUCH GROUND WE HAVE NOT LOOKED AT: the spots on their half that hold
// nothing we remember. A refusal for want of intel is demand for intel (his
// 2026-09-22 rule: "if we lack intel then we need scouts"), so the count is
// published for the scout role's target rather than thrown away.
int gIntelGapSpots = 0;
int IntelGapSpots() { return gIntelGapSpots; }

bool RaidTarget(AIFloat3& out at, float& out guard)
{
	// NEVER CacheSpots() from here. It latches on first call, and calling it
	// from this pass -- which runs from frame 1, before want_mex first asks --
	// moved when the whole map's spot list is taken. Measured 2026-09-05: metal
	// built 8,775 -> 3,150 on the same seed with this director doing nothing
	// else. Read the list its owner has already built, or wait.
	if (!Builder::gHomeSet)
		return false;
	if (Market::gAllSpots.length() == 0)
		return false;
	AIFloat3 foe = Front::FoeAnchor();
	if (!OnMap(foe)) {
		foe = aiEnemyMgr.GetEnemyPos();
		if (!OnMap(foe))
			return false;
	}
	const float r = ai.GetTunable("apex_threat_r", TUNE_THREAT_R);
	float best = 0.f;
	bool have = false;
	for (uint i = 0; i < Market::gAllSpots.length(); ++i) {
		const AIFloat3 sp = Market::gAllSpots[i];
		if (!OnMap(sp))
			continue;
		if (sp.distance2D(foe) >= sp.distance2D(Builder::gHomePos))
			continue;   // our half: not a raid
		// REMEMBERED METAL, NOT WHAT WE CAN SEE RIGHT NOW. This read
		// GetEnemyCostAt, which despite the comment above returns a COUNT OF
		// VISIBLE ENEMY UNITS -- so a spot only scored while two of their units
		// happened to be standing on it in our line of sight. We ran zero scout
		// tasks in the measured game, so it was zero everywhere and all 58 asks
		// refused ("no enemy ground seen") while their base sat in our own
		// registry at 57,777 metal. Structures are also the right prize: a raid
		// is for their economy, not for meeting their army on their ground.
		const float prize = aiEnemyMgr.GetEnemyStructCostAt(sp, r);
		// S7 -- log the first call that could POSSIBLY be informative, not the
		// first call full stop: at frame 150 nothing of theirs has been seen,
		// so a raw 0 there proves only that the binding is callable. Waits for
		// the registry to hold enemy structures at all, then reports what this
		// spot read against the whole-map total.
		if (!gRaidPrizeLogged) {
			const float tot = aiEnemyMgr.GetEnemyStructCost();
			if (tot > 0.f) {
				gRaidPrizeLogged = true;
				AiLog("apex: raid-prize S7 raw GetEnemyStructCostAt=" + prize
					+ " structTotal=" + tot + " r=" + r);
			}
		}
		if (prize <= 1.f)
			continue;
		const float g = ai.GetEnemyInflAt(sp);
		const float score = prize / (1.f + g);
		if (score > best) {
			best = score;
			at = sp;
			guard = g;
			have = true;
		}
	}
	if (have)
		gIntelGapSpots = 0;   // something of theirs is known; the eyes did their job
	// THE SPOTS ARE THE TARGET EVEN WHEN NOTHING HAS BEEN SEEN. The prize
	// above is REMEMBERED structure metal, and in the first six minutes we
	// have scouted nothing, so it reads zero at every spot and the whole
	// director refuses -- 128 asks in eight games, two of them answered
	// (2026-09-22). A spot on their half is where their extractor and its
	// engineer are, whether or not we have looked: his directive is to
	// harass their engineers and mexes with cheap raiders, and the nearest
	// one is also the shortest walk. Only while we have seen nothing at
	// all; the moment a structure is remembered the scoring above owns it.
	if (!have && (aiEnemyMgr.GetEnemyStructCost() <= 1.f)) {
		float near = 0.f;
		gIntelGapSpots = 0;
		for (uint i = 0; i < Market::gAllSpots.length(); ++i) {
			const AIFloat3 sp = Market::gAllSpots[i];
			if (!OnMap(sp))
				continue;
			const float dHome = sp.distance2D(Builder::gHomePos);
			if (sp.distance2D(foe) >= dHome)
				continue;   // our half: not a raid
			++gIntelGapSpots;
			if (!have || (dHome < near)) {
				near = dHome;
				at = sp;
				guard = ai.GetEnemyInflAt(sp);
				have = true;
			}
		}
		if (have && !gRaidBlindLogged) {
			gRaidBlindLogged = true;
			AiLog("apex: raid blind-target at=" + int(at.x) + "," + int(at.z)
				+ " (nothing of theirs seen yet; nearest spot on their half)");
		}
	}
	return have;
}

// SIZE THE PACK AGAINST WHAT HOLDS THE GROUND, never a flat number: one
// Incisor cannot take an LLT and two can. The local defence is converted at
// the same Grunt-class power-per-metal the massing code uses, and beaten by
// apex_local_edge -- the margin already calibrated for "do we locally out-power
// them". Floored at quota.raid.min, which is the smallest pack the raid task
// itself is willing to be.
float RaidPackNeed(const AIFloat3& in at)
{
	const float r = ai.GetTunable("apex_threat_r", TUNE_THREAT_R);
	const float foeM = ArmedNearM(at, r);
	float need = foeM * 0.017f * ai.GetTunable("apex_local_edge", TUNE_LOCAL_EDGE);
	const float floorNow = aiMilitaryMgr.quota.raid.min;
	return (need > floorNow) ? need : floorNow;
}

// Power standing in every live RAID task, whoever assembled it.
float RaidPowerLive()
{
	float p = 0.f;
	for (uint i = 0; i < gSquads.length(); ++i) {
		IUnitTask@ t = gSquads[i];
		if ((t is null) || t.IsDead())
			continue;
		if (t.GetFightType() == int(Task::FightType::RAID))
			p += TaskPower(t);
	}
	return p;
}

}  // namespace Military
