#include "stamp.as"
#include "tunables.as"       // EVERY default, in one file -- edit here
#include "eco.as"             // every economy reading, through one seam a test can pose
#include "manager/trial.as"   // seat-level trials: a coin per seat, its arm and footprint logged (trial_report.py)
#include "../side.as"
#include "../world.as"
#include "perf.as"
#include "manager/grid.as"     // the bucket grid every "what is near here" walk asks
#include "manager/catalog.as"  // def economics + who-builds-what, read once at init
#include "manager/lattice.as"  // the base lattice + its chain-explosion model
#include "targets.as"          // EVERY build ratio, in one file
#include "policy.as"           // ...and every eco THRESHOLD, in this one
#include "manager/brain/budget.as"  // the spend ledger and target split (a sense)
#include "manager/brain/nukes.as"   // the nuke director: volleys, targets, antinuke accounting
#include "manager/brain/lrpc.as"    // the long-range gun battery: one focus cell, switched whole
#include "manager/brain/unlock.as"  // the counter map: their anti-nukes, shields and AA, priced by what killing them unlocks
#include "manager/brain.as"       // the arbiter: Decide is the only spender (empty market)
#include "manager/military.as"
#include "manager/builder.as"
#include "manager/factory.as"
#include "manager/role.as"        // the eco/tech role's POLICY, one place
#include "manager/brain/facqueue.as"  // the production executor: every line held silent
#include "manager/brain/yard.as"      // units that cannot leave their factory
#include "manager/brain/market.as"    // the Want market: proposers + pricing (prototype 1)
#include "manager/military/nnpost.as" // the army's posture as a recorded draw; reads Market's net state
#include "manager/military/groundread.as" // ground and their groups, as the army and commander read them
#include "manager/economy.as"
#include "manager/air.as"
#include "manager/frontline.as"
#include "manager/baseplan.as"
// Watch-game overlays. LAST on purpose: it reads globals from builder, military
// and frontline, and a global must be declared before the line that reads it.
#include "manager/frontline/draw_diag.as"


namespace Main {

void AiMain()
{
	Catalog::Init();
	Lattice::Init();

	// NOTE: Initialize config params
// 	aiTerrainMgr.SetAllyZoneRange(600);  // returns 576: (multiples of 128) div 2
// 	aiEconomyMgr.reclConvertEff = 2.f;
// 	aiEconomyMgr.reclEnergyEff = 20.f;
// 	for (Id defId = 1, count = ai.GetDefCount(); defId <= count; ++defId) {
// 		CCircuitDef@ cdef = ai.GetCircuitDef(defId);
// 		AiLog(cdef.GetName() + " | threat = " + cdef.threat + " | power = " + cdef.power +
// 			" | air = " + cdef.GetAirThreat() + " | surf = " + cdef.GetSurfThreat() + " | water = " + cdef.GetWaterThreat());
// 		cdef.SetThreatKernel((cdef.costM + cdef.costE * 0.02f) * 0.001f);
// 	}

	for (Id defId = 1, count = ai.GetDefCount(); defId <= count; ++defId) {
		CCircuitDef@ cdef = ai.GetCircuitDef(defId);
		if (cdef.costM >= 200.f && !cdef.IsMobile() && aiEconomyMgr.GetEnergyMake(cdef) > 1.f)
			cdef.AddAttribute(Unit::Attr::BASE.type);  // Build heavy energy at base
	}

	// A plant's tier is its depth in the build tree: a name list left the experimental aircraft plant
	// and the extra-units plants at T1, and a "T1" air plant beside an advanced one builds no armed planes.
	for (Id defId = 1, count = ai.GetDefCount(); defId <= count; ++defId) {
		const int tt = Market::TreeTier(int(defId));
		if (tt == 2)
			Factory::userData[defId].attr |= Factory::Attr::T2;
		else if (tt >= 3)
			Factory::userData[defId].attr |= Factory::Attr::T3;
	}

	// THE BEHEMOTH GETS A WIDE BERTH. Its D-gun one-shots whatever walks into
	// range, which flat DPS-derived threat underprices. Scaling the threat
	// kernel makes the threat map hot around every enemy corjugg: squads demand
	// better odds near one and threat-aware paths detour around it. Calibrated
	// by probe (SetThreatKernel(1), read, rescale) because the kernel itself is
	// write-only. Side effect, accepted: def power scales too, so our OWN
	// Behemoths read stronger -- they are chargers and ignore the margin anyway.
	// AND THE COMMANDER GETS ONE TOO (apexearth 2026-09-23: "some of our units
	// can just shoot at a commander and never ever get killed ... all they have
	// to do is keep their distance. Trouble is, we don't."). Same mechanism,
	// same reason: the D-gun one-shots whatever walks in and DPS-derived threat
	// cannot see it, so the early game is decided by units strolling into a
	// range they never had to enter. A hot kernel makes squads demand better
	// odds near him and makes threat-aware paths bend around him, which is
	// exactly "keep your distance" expressed as the map rather than a rule.
	//
	// SIDE EFFECT, and it is bigger here than for the Behemoth: the kernel is
	// per-def, so OUR commander reads stronger too, and unlike a Behemoth there
	// is always one on the field. Watch StrRatio if this is on.
	{
		const float cmult = ai.GetTunable("apex_com_berth", TUNE_COM_BERTH);
		array<string> coms = {"armcom", "corcom", "legcom"};
		for (uint ci = 0; (cmult > 1.f) && (ci < coms.length()); ++ci) {
			CCircuitDef@ com = ai.GetCircuitDef(coms[ci]);
			if (com is null)
				continue;
			const float c0 = com.threat;
			com.SetThreatKernel(1.f);
			const float cK = com.threat;
			if ((c0 > 0.f) && (cK > 0.0001f)) {
				com.SetThreatKernel(cmult * c0 / cK);
				AiLog("apex: com berth -- " + coms[ci] + " threat "
					+ formatFloat(c0, "", 0, 0) + " -> "
					+ formatFloat(com.threat, "", 0, 0));
			}
		}
	}

	{
		const float mult = ai.GetTunable("apex_behemoth_threat", TUNE_BEHEMOTH_THREAT);
		CCircuitDef@ jugg = ai.GetCircuitDef("corjugg");
		if ((jugg !is null) && (mult > 1.f)) {
			const float t0 = jugg.threat;
			jugg.SetThreatKernel(1.f);
			const float unitK = jugg.threat;
			if ((t0 > 0.f) && (unitK > 0.0001f)) {
				jugg.SetThreatKernel(mult * t0 / unitK);
				AiLog("apex: behemoth berth -- corjugg threat "
					+ formatFloat(t0, "", 0, 0) + " -> "
					+ formatFloat(jugg.threat, "", 0, 0));
			}
		}
	}
}

// PERIODIC JOBS MUST NOT SHARE A PHASE. Every job below re-arms as
// `ai.frame + N * SECOND`, so any two that first fire on the same AiUpdate stay
// locked together for the whole game. Measured 2026-08-31 (Supreme Isthmus
// v2.1, 1v1 cortex, +100%): slow frames landed at frame == 1 (mod 300) -- a
// median gap of 302 frames, exactly 10 seconds, which is what apexearth saw as
// "a noticeable pause in the game" on a 10-second beat. No single job was
// expensive; a dozen 2-5 ms jobs firing on the same frame reached 176 ms.
//
// Their `gNext*` globals are therefore seeded with distinct primes rather than
// 0. That is a phase offset, not a delay: it shifts only the first fire, and
// the separation then persists forever.
// HOW OFTEN EACH PASS IS WORTH RUNNING (2026-10-01). Tactical passes every
// call; operational ones every second call; strategic ones every fourth,
// each on its own phase so no call carries them all.
int gUpTick = 0;
bool UpEvery(int period, int phase)
{
	return (gUpTick % period) == phase;
}

// THE SLOW UPDATE IN SLICES. Run whole, every pass landed on one frame per AI per second.
// With the DLL's per-frame hook each slice runs on its own frame of the 30, in the same order
// and on the same tick; an older DLL calls AiUpdate alone and gets them all at once, as before.
const int UP_CHUNKS = 10;
bool gFrameHook = false;

void AiUpdate()  // SlowUpdate, every 30 frames with initial offset of skirmishAIId
{
	Trial::Tick();
	ReplayLoaded();
	if (gFrameHook)
		return;
	for (int c = 0; c < UP_CHUNKS; ++c)
		UpdateChunk(c);
}

int gCycleN = 0;
bool gCycleRun = true;
void AiFrame()
{
	gFrameHook = true;
	ReplayLoaded();
	// the planner takes its slice of every frame (planner.as PlannerWork)
	if (gCycleRun) { double _t = Perf::T0(); Market::PlannerPush(); Perf::Add("up.plannerpush", _t); }
	const int span = 30 / UP_CHUNKS;
	int ph = (ai.frame - ai.skirmishAIId) % 30;
	if (ph < 0)
		ph += 30;
	if ((ph % span) != 0)
		return;
	const int c = ph / span;
	if (c == 0) {
		++gCycleN;
		gCycleRun = (gCycleN % Perf::Stretch()) == 0;
	}
	if (gCycleRun)
		UpdateChunk(c);
}

void UpdateChunk(int c)
{
	if (c == 0) {
		// Ahead of the ApexActive gate: a unit walled in by our own buildings is
		// broken in a solo game exactly as it is in a team one, and freeing it is a
		// fix rather than a piece of the team machinery that gate exists for.
		{ double _t = Perf::T0(); Military::UpdateUnblock(); Perf::Add("up.unblock", _t); }
		{ double _t = Perf::T0(); Military::UpdateMoveTests(); Perf::Add("up.movetests", _t); }
		{ double _t = Perf::T0(); Military::UpdateUnstick(); Perf::Add("up.unstick", _t); }
		{ double _t = Perf::T0(); Brain::YardWatch(); Perf::Add("up.yard", _t); }
		if (!gFrameHook) { double _t = Perf::T0(); Market::PlannerPush(); Perf::Add("up.plannerpush", _t); }
		{ double _t = Perf::T0(); Brain::FacExitWatch(); Perf::Add("up.facexit", _t); }
		{ double _t = Perf::T0(); Brain::ExitPathClear(); Perf::Add("up.exitclear", _t); }
	}
	if (!ApexActive())
		return;
	{ double _t = Perf::T0(); Market::DefReclaimStep(UP_CHUNKS); Perf::Add("up.defrec", _t); }
	if (c == 0) {
		Market::WantTestTick();
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Builder::SampleWreckField(); Perf::Add("up.wreck", _t); }
		{ double _t = Perf::T0(); Requests::PeelSurplus(); Perf::Add("up.peel", _t); }
		{ double _t = Perf::T0(); Requests::LatencySweep(); Perf::Add("up.latency", _t); }
		{ double _t = Perf::T0(); Requests::StallSweep(); Perf::Add("up.stall", _t); }
		{ double _t = Perf::T0(); Requests::JoinArriveTick(); Perf::Add("up.joinarrive", _t); }
		{ double _t = Perf::T0(); Requests::ConsolidateEnergy(); Perf::Add("up.econsolidate", _t); }
		{ double _t = Perf::T0(); Market::ComSweep(); Perf::Add("up.comsweep", _t); }
	} else if (c == 1) {
		{ double _t = Perf::T0(); Market::CommWatch(); Perf::Add("up.commwatch", _t); }
		{ double _t = Perf::T0(); Market::UpdateStuckBuilds(); Perf::Add("up.stuck", _t); }
		if (UpEvery(4, 1)) { double _t = Perf::T0(); Role::Resolve(); Perf::Add("up.role", _t); }
		{ double _t = Perf::T0(); Brain::UpdateFacQueues(); Perf::Add("up.facqueue", _t); }
		if (UpEvery(4, 3)) { double _t = Perf::T0(); Brain::LogFacQueues(); Perf::Add("up.facqueuelog", _t); }
		if (UpEvery(4, 0)) { double _t = Perf::T0(); Military::UpdateLanePos(); Military::ArcFrontUpdate(); Perf::Add("up.lanepos", _t); }
		if (UpEvery(2, 0)) { double _t = Perf::T0(); Military::UpdateDeathLedger(); Perf::Add("up.deathledger", _t); }
		if (UpEvery(2, 0)) { double _t = Perf::T0(); Market::AatUpdate(); Perf::Add("up.aathreat", _t); }
	} else if (c == 2) {
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Military::UpdateArmyRoll(); Military::AttackModTick(); Military::SpamWatch(); Perf::Add("up.armyroll", _t); }
		{ double _t = Perf::T0(); Military::UpdateComFight(); Perf::Add("up.comfight", _t); }
		{ double _t = Perf::T0(); Military::UpdateSquads(); Perf::Add("up.squads", _t); }
		if (UpEvery(2, 0)) { double _t = Perf::T0(); Market::EscortSweep(); Perf::Add("up.escortsweep", _t); }
		{ double _t = Perf::T0(); Market::EscortCoverSweep(); Perf::Add("up.esccover", _t); }
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Market::EscortRecruit(); Perf::Add("up.escortrecruit", _t); }
	} else if (c == 3) {
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Market::EscNetDecide(); Market::EcoNetDecide(); Market::ArmyNetDecide(); Perf::Add("up.escecontnets", _t); }
	} else if (c == 4) {
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Market::PlanNetDecide(); Market::PlanPriceTick(); Market::StrikeTick(); Market::ThinkTick(); Market::AirPlantNetDecide(); Market::VersionBanner(); Military::AllyAskWatch(); Military::JoinFightWatch(); Perf::Add("up.planpush", _t); }
		if (Market::PersOn()) { double _t = Perf::T0(); Market::PersTick(); Perf::Add("up.persona", _t); }
		if (UpEvery(2, 0)) { double _t = Perf::T0(); Market::UpkeepTick(); Perf::Add("up.upkeep", _t); }
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Market::RushUpdate(); Perf::Add("up.rush", _t); }
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Market::MapShareUpdate(); Market::ExpandFarUpdate(); Market::EcoReturnUpdate(); Market::LiveBanStat(); Perf::Add("up.mapshare", _t); }
		if (UpEvery(2, 0)) { double _t = Perf::T0(); Market::SmallHardUpdate(); Perf::Add("up.smallhard", _t); }
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Market::EarlyBallUpdate(); Market::OpenRaceUpdate(); Perf::Add("up.earlyball", _t); }
		if (UpEvery(2, 0)) { double _t = Perf::T0(); Market::CounterMixUpdate(); Perf::Add("up.countermix", _t); }
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Military::UpdateGifts(); Perf::Add("up.gifts", _t); }
		{ double _t = Perf::T0(); Market::TeamTechTick(); Market::TeamTechStat(); Perf::Add("up.teamtech", _t); }
		{ double _t = Perf::T0(); Market::TeamGantTick(); Market::TeamGantStat(); Perf::Add("up.teamgant", _t); }
	} else if (c == 5) {
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Military::UpdateConGift(); Perf::Add("up.congift", _t); }
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Military::UpdateSeatMerge(); Perf::Add("up.seatmerge", _t); }
		if (UpEvery(2, 0)) { double _t = Perf::T0(); Air::UpdateFighterStations(); Perf::Add("up.airstations", _t); }
		if (UpEvery(4, 3)) { double _t = Perf::T0(); Air::RecycleOldFighters(); Perf::Add("up.airrecycle", _t); }
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Brain::UpdateNukes(); Perf::Add("up.nukes", _t); }
		if (UpEvery(4, 0)) { double _t = Perf::T0(); Brain::UpdateCounters(); Perf::Add("up.unlock", _t); }
		{ double _t = Perf::T0(); Brain::UpdateLrpc(); Perf::Add("up.lrpc", _t); }
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Brain::NukePressureTick(); Perf::Add("up.nukepress", _t); }
		{ double _t = Perf::T0(); Market::NanoReclaimAssist(); Perf::Add("up.nanorec", _t); }
		{ double _t = Perf::T0(); Market::NanoUpgradeAssist(); Perf::Add("up.nanoup", _t); }
		{ double _t = Perf::T0(); Market::ScrapIdleUnits(); Perf::Add("up.scrapidle", _t); }
		{ double _t = Perf::T0(); Market::LiftUpdate(); Perf::Add("up.lift", _t); }
		{ double _t = Perf::T0(); Market::ForecastStep(); Perf::Add("up.forecast", _t); }
		{ double _t = Perf::T0(); Market::LabNanoLog(); Market::T2EcoStat(); Perf::Add("up.labnano", _t); }
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Military::UpdateSpamPosture(); Perf::Add("up.spamposture", _t); }
		{ double _t = Perf::T0(); Military::FoeMemStep(); Military::ArmyEstLog(); Perf::Add("up.foemem", _t); }
	} else if (c == 6) {
		{ double _t = Perf::T0(); Military::JsUpdate(); Perf::Add("up.jamsight", _t); }
		{ double _t = Perf::T0(); Market::DefMeasuredStep(); Perf::Add("up.defmeas", _t); }
		if (UpEvery(4, 1)) { double _t = Perf::T0(); Military::UpdatePosture(); Perf::Add("up.posture", _t); }
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Military::UpdateNnPost(); Perf::Add("up.nnpost", _t); }
	} else if (c == 7) {
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Market::UpdateDefNet(); Perf::Add("up.defnet", _t); }
		{ double _t = Perf::T0(); Market::KeepOutUpdate(); Perf::Add("up.keepout", _t); }
		{ double _t = Perf::T0(); Market::ShelledUpdate(); Perf::Add("up.shelled", _t); }
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Air::Update(); Perf::Add("up.air", _t); }
	} else if (c == 8) {
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Air::ScoutOverflight(); Perf::Add("up.overfly", _t); }
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Front::Update(); Perf::Add("up.front", _t); }
		if (UpEvery(4, 3)) { double _t = Perf::T0(); Market::ChokeUpdate(); Perf::Add("up.choke", _t); }
		if (UpEvery(8, 5)) { double _t = Perf::T0(); Market::RehomeUpdate(); Perf::Add("up.rehome", _t); }
		if (UpEvery(4, 3)) { double _t = Perf::T0(); Market::LogFrontTowers(); Perf::Add("up.fronttowers", _t); }
		if (UpEvery(4, 2)) { double _t = Perf::T0(); Market::RoleCensus(); Perf::Add("up.rolemix", _t); }
		Market::IncomeMultProbe();   // once, ~30s in: is the handicap binding real
		if (UpEvery(4, 0)) { double _t = Perf::T0(); Brain::Think(); Perf::Add("up.think", _t); }
		if (UpEvery(4, 1)) { double _t = Perf::T0(); Base::Update(); Perf::Add("up.base", _t); }
	} else if (c == 9) {
		if (UpEvery(4, 1)) { double _t = Perf::T0(); Lattice::Update(); Perf::Add("up.lattice", _t); }
		// The two instruments: which gates in the request chokepoint are ever
		// reached, and what the live fighter pools actually are. Both self-rate to
		// one line a game-minute, so the last one is the game-end census.
		if (UpEvery(4, 3)) { double _t = Perf::T0(); Requests::GateCensus(); Perf::Add("up.gatecensus", _t); }
		if (UpEvery(2, 1)) { double _t = Perf::T0(); Military::FightCensus(); Military::ElectCensus(); Military::StockArmyStat(); Military::SafetyNetStat(); Perf::Add("up.fightcensus", _t); }
		if (UpEvery(4, 3)) { double _t = Perf::T0(); Military::UpdateGuardPosts(); Perf::Add("up.guardposts", _t); }
		++gUpTick;
		Perf::TickSpeed();
		Perf::Flush();
	}
}

// The per-unit FINISHED event, all managers -- unlike Builder::AiUnitAdded,
// which is the ECONOMY module's hook and fires only for economy-tracked units
// (a radar tower never reaches it). Looked up by name, same as AiUnitDestroyed.
// Finished ids, so the death log can say whether a unit ever COMPLETED --
// without this a base assault's nanoframe kills read as full-cost "taskless"
// deaths and drowned the real combat attribution (44-47% of "lost metal" in
// the first audited games). Bounded ring, oldest dropped.
// Per-id flag, NOT a sorted ring: the engine hands unit ids out of a free
// list, so they are not monotonic and a binary-searched append-order ring
// missed nearly every lookup -- measured 2026-08-19, built=0 on 165/173
// mobile combat deaths, which silently starved the whole loss-feedback stack
// (bleed caution, trade ratio, loss-driven army budget). Spring ids are hard-
// capped at 32k, so a flat flag array is exact and O(1). The flag is cleared
// one death-event late (gFinishedClearPending) because AiUnitDestroyedBy
// fires right after AiUnitDestroyed and reads it too.
array<bool> gFinished(32001, false);
int gFinishedClearPending = -1;

bool WasFinished(int id)
{
	return (id >= 0) && (id < int(gFinished.length())) && gFinished[id];
}

void AiUnitFinished(CCircuitUnit@ unit)
{
	const double _t = Perf::T0();
	if (unit !is null) {
		Requests::RingFrameGone(int(unit.id));
	}
	UnitFinishedInner(unit);
	Perf::Add("hk.finished", _t);
}

// A unit given to a team mate leaves the books as a dead one does, and is no loss: no trade, no loss ledger, no danger marked where it stood.
// (ApexLanes: AiUnitDestroyed's bookkeeping lines, without its loss notes. Called by CCircuitAI::GiveUnits.)
void AiUnitGivenAway(CCircuitUnit@ unit)
{
	if (unit is null)
		return;
	const int id = int(unit.id);
	Market::NoteDead(unit);
	Market::LiftNoteDead(unit);
	Market::GiftFlyNoteDead(unit);
	Military::SpamNoteDeath(unit);
	Market::CalibNoteGone(unit, false);
	Market::ComUnitDead(unit);
	Builder::ConSlotRelease(id);
	Requests::RingFrameGone(id);
	Military::PenForget(unit.id);
	Market::DecideIdGone(id);
	if ((id >= 0) && (id < int(Air::gLifeBorn.length()))) {
		const int born = Air::gLifeBorn[id];
		Air::gLifeBorn[id] = -1;
		const int d = (unit.circuitDef is null) ? -1 : int(unit.circuitDef.id);
		if ((born >= 0) && (d >= 0) && (d < int(Air::gLifeAlive.length()))) {
			Air::gLifeAlive[d]--;
			Air::gLifeBornSum[d] -= float(born);
		}
	}
	Builder::TakeHistFor(id);
	Military::TakeFightHistFor(id);
	if ((id >= 0) && (id < int(gFinished.length())))
		gFinished[id] = false;
	if (gFinishedClearPending == id)
		gFinishedClearPending = -1;
}

// A unit an ally (or a gadget) handed us: everything a finish does but credit a
// factory order -- it never came off one of our lines.
void AiUnitGiven(CCircuitUnit@ unit)
{
	if (unit is null)
		return;
	if (gFinishedClearPending == int(unit.id))
		gFinishedClearPending = -1;   // ours before, given away and back
	UnitFinishedInner(unit, false);
	Market::GiftWalkNote(unit);
	AiLog(Factory::T() + "apex: unit-given "
		+ ((unit.circuitDef !is null) ? unit.circuitDef.GetName() : "?") + " #" + unit.id
		+ " t2con=" + Market::CeilingConsAny());
}

void UnitFinishedInner(CCircuitUnit@ unit, bool produced = true)
{
	if (unit is null)
		return;
	if (produced)
		Brain::NoteProduced(unit);
	Air::LifeNoteBorn(unit);
	Market::NoteFinished(unit);
	Market::LiftNoteFinished(unit);
	Market::ComUnitFinished(unit);
	Market::NoteFarm(unit);
	Market::CalibNoteBorn(unit);
	Brain::NoteSiloFinished(unit, produced);
	if ((int(unit.id) >= 0) && (int(unit.id) < int(gFinished.length())))
		gFinished[int(unit.id)] = true;
	// A tower that actually FINISHED on the front line. The defsite counters are
	// auction wins, which a killed builder or a blocked site never turns into a
	// standing gun.
	if ((unit.circuitDef !is null) && !unit.circuitDef.IsMobile()
		&& (Market::ProtClassOf(int(unit.circuitDef.id)) == Market::PROT_DEF))
	{
		Market::NoteTowerBuilt(unit.GetPos(ai.frame), unit.circuitDef.costM);
		Market::RefillNoteBuilt(unit.GetPos(ai.frame));
	}
	// The defense zone follows the BUILT base: every finished rear structure
	// can stretch the ring, forward fences and mex guards never do (a front
	// tower at fwd 0.6 must not turn half the map into fight-at-any-odds
	// ground -- that oversized ring is the streaming-deaths mechanism
	// apexearth identified watching the overlay).
	if ((unit.circuitDef !is null) && !unit.circuitDef.IsMobile()
		&& Builder::gHomeSet)
	{
		const AIFloat3 sp = unit.GetPos(ai.frame);
		if (Military::ForwardFraction(sp) < 0.35f) {
			const float dEx = sp.distance2D(Builder::gHomePos);
			if (dEx > Military::gBaseExtent)
				Military::gBaseExtent = dEx;
		}
	}
}

// While a save loads (IsLoadSave) the DLL sends the script neither "unit added" nor "unit finished" for the units
// that already stand, so the commander, the home, the plants and every own count would start from nothing. Both
// are replayed once, on the first tick of a loaded game; a new game ticks first at frame 0 and switches it off.
// Not replayed: Brain::NoteSpend, a ledger of recent spending, and the farm anchor, which the base plan sets.
const float REPLAY_BASE_R = 1500.f;
int gReplayStage = 0;        // 0 not looked yet, 1 home next, 2 units, 3 over
int gReplayUntil = -1;
uint gReplayAt = 0;
array<int> gReplayIds;       // ids, not handles: a handle is not nulled on death
bool gReplayFarm = false;    // the farm flag as it stood; held up meanwhile
int gReplayPlants = 0;
int gReplayTurrets = 0;
int gReplayMexes = 0;
int gReplayStatics = 0;

// The DLL's own test for a plant: static, and builds something mobile.
bool ReplayPlantDef(int d)
{
	if (Catalog::gMobile[d] || !Catalog::gBuilder[d])
		return false;
	for (uint i = 0; i < Catalog::gBuildsList[d].length(); ++i) {
		if (Catalog::gMobile[Catalog::gBuildsList[d][i]])
			return true;
	}
	return false;
}

void ReplayCollect()
{
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		CCircuitDef@ cdef = Catalog::Def(d);
		if ((cdef is null) || (cdef.count <= 0))
			continue;
		// finished units only: what is still being built reports itself later
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(cdef, AIFloat3(0.f, 0.f, 0.f), 0.f);
		for (uint i = 0; (us !is null) && (i < us.length()); ++i) {
			if ((us[i] !is null) && !WasFinished(int(us[i].id)))
				gReplayIds.insertLast(int(us[i].id));
		}
	}
}

// The home is the start position, or where RehomeUpdate moved it, and nothing in a loaded game tells it. It is
// written at the end of the bot's part of the save; an older save ends there, the mark does not match, and
// ReplayHome guesses.
const int HOME_MARK = 1213156657;
bool gHomeInSave = false;
bool gHomeSavedPlant = false;   // Market::gRhHadPlant: without it a base lost before the save is never left
AIFloat3 gHomeSaved;

void HomeSave(OStream& ostream)
{
	const int isSet = Builder::gHomeSet ? 1 : 0;
	const int hadPlant = Market::gRhHadPlant ? 1 : 0;
	ostream << HOME_MARK << isSet << hadPlant << Builder::gHomePos.x << Builder::gHomePos.y << Builder::gHomePos.z;
	AiLog(Factory::T() + "apex: home-save t=" + ai.teamId + " set=" + isSet + " plant=" + hadPlant
		+ " home=" + int(Builder::gHomePos.x) + "," + int(Builder::gHomePos.z));
}

void HomeLoad(IStream& istream)
{
	int mark = 0;
	istream >> mark;
	if (mark != HOME_MARK)
		return;
	int isSet = 0;
	int hadPlant = 0;
	float x = -1.f;
	float y = 0.f;
	float z = -1.f;
	istream >> isSet >> hadPlant >> x >> y >> z;
	const AIFloat3 p(x, y, z);
	if ((isSet != 1) || !OnMap(p))
		return;
	gHomeSaved = p;
	gHomeSavedPlant = (hadPlant == 1);
	gHomeInSave = true;
}

// After a load the commander may be anywhere, so he does not mark the home. Without one in the save it is the plant
// or turret with the most build power around it.
void ReplayHome()
{
	array<AIFloat3> at;
	array<float> bp;
	for (uint i = 0; i < gReplayIds.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gReplayIds[i]));
		if ((u is null) || (u.circuitDef is null))
			continue;
		const int d = int(u.circuitDef.id);
		if (u.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
			Builder::UnitAddedInner(u, Unit::UseAs::BUILDER);   // the handle; NoteSpend skips a commander
		if (Catalog::gMobile[d] || (Catalog::gBuildPower[d] <= 0.f))
			continue;
		at.insertLast(u.GetPos(ai.frame));
		bp.insertLast(Catalog::gBuildPower[d]);
	}
	if (gHomeInSave) {
		Builder::gHomePos = gHomeSaved;
		Builder::gHomeSet = true;
		if (gHomeSavedPlant)
			Market::gRhHadPlant = true;
		return;
	}
	int best = -1;
	float bestM = 0.f;
	for (uint i = 0; i < at.length(); ++i) {
		float m = 0.f;
		for (uint k = 0; k < at.length(); ++k) {
			if (at[i].distance2D(at[k]) <= REPLAY_BASE_R)
				m += bp[k];
		}
		if (m > bestM) {
			bestM = m;
			best = int(i);
		}
	}
	if (best < 0)
		return;   // nothing that builds stands: the commander's own spot, as in a new game
	Builder::gHomePos = at[uint(best)];
	Builder::gHomeSet = true;
}

void ReplayUnit(CCircuitUnit@ u)
{
	CCircuitDef@ cdef = Catalog::Def(int(u.circuitDef.id));
	const int d = int(cdef.id);
	// "added", module by module
	if (ReplayPlantDef(d)) {
		Factory::UnitAddedInner(u, Unit::UseAs::FACTORY);   // NoteSpend skips a plant
		++gReplayPlants;
	} else if (Catalog::gMobile[d]) {
		if (!cdef.IsRoleAny(Unit::Role::COMM.mask))
			Military::NotePenned(u);
		if (!Catalog::gBuilder[d] && Catalog::gRezzer[d]
			&& (uint(d) < Builder::gRezzerDefs.length()) && !Builder::gRezzerDefs[d])
		{
			Builder::gRezzerDefs[d] = true;
			Builder::gRezzerIds.insertLast(d);
		}
	} else if (cdef.IsAttrAny(Unit::Attr::FENCE.mask) && !cdef.IsAttrAny(Unit::Attr::STOCK.mask)
		&& !cdef.IsRoleAny(Unit::Role::SUPER.mask) && !cdef.IsStockSpawner())
	{
		Military::gFenceId.insertLast(u.id);
		Military::gFencePos.insertLast(u.GetPos(ai.frame));
		Military::gFenceDef.insertLast(u.circuitDef);
	}
	if (!Catalog::gMobile[d]) {
		++gReplayStatics;
		if (Market::IsLatheDef(d))
			++gReplayTurrets;
		if (Catalog::gExtractsM[d] > 0.f)
			++gReplayMexes;
	}
	// "finished", all of it
	UnitFinishedInner(u);
	// ...but it is old: 1 is "long ago", 0 would be "never finished"
	const int id = int(u.id);
	if (!Catalog::gMobile[d] && (id >= 0) && (id < int(Market::gBuiltFrame.length())))
		Market::gBuiltFrame[id] = 1;
}

void ReplayLoaded()
{
	if (gReplayStage == 3)
		return;
	if (gReplayStage == 0) {
		if (gReplayUntil < 0)
			gReplayUntil = ai.frame + 10 * SECOND;
		if ((ai.frame < 10 * SECOND) || (ai.frame > gReplayUntil)) {
			gReplayStage = 3;
			return;
		}
		ReplayCollect();
		if (gReplayIds.length() == 0)
			return;   // the units are not registered yet: look again next tick
		gReplayStage = 1;
	}
	// A script exception drops the rest of the call, so every step is ticked off
	// before it runs: a throw costs one unit, and the next tick goes on.
	if (gReplayStage == 1) {
		gReplayStage = 2;
		// an old turret must not anchor the farm: NoteFarm leaves a set one alone
		gReplayFarm = Market::gFarmSet;
		Market::gFarmSet = true;
		ReplayHome();
	}
	while (gReplayAt < gReplayIds.length()) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gReplayIds[gReplayAt++]));
		if ((u is null) || (u.circuitDef is null) || WasFinished(int(u.id)))
			continue;
		ReplayUnit(u);
	}
	gReplayStage = 3;
	Market::gFarmSet = gReplayFarm;
	// The base plan is anchored on the T1 lab: the one at home, not the last one listed.
	float bestD = 1e30f;
	for (uint i = 0; i < Factory::gFacUnits.length(); ++i) {
		CCircuitUnit@ f = Factory::gFacUnits[i];
		if ((f is null) || (f.circuitDef is null)
			|| ((Factory::userData[f.circuitDef.id].attr & (Factory::Attr::T2 | Factory::Attr::T3)) != 0))
			continue;
		const float dd = f.GetPos(ai.frame).distance2D(Builder::gHomePos);
		if (dd < bestD) {
			bestD = dd;
			@Factory::gT1FacUnit = f;
		}
	}
	AiLog(Factory::T() + "apex: load-replay t=" + ai.teamId + " units=" + gReplayIds.length()
		+ " statics=" + gReplayStatics + " plants=" + gReplayPlants + " turrets=" + gReplayTurrets
		+ " mexes=" + gReplayMexes + " home=" + int(Builder::gHomePos.x) + "," + int(Builder::gHomePos.z)
		+ " src=" + (gHomeInSave ? "save" : "guess")
		+ " com=" + ((Builder::gComm !is null) ? 1 : 0));
}

// CInitScript::UnitDestroyed (InitScript.cpp:1224) looks this exact signature
// up and calls it for every one of OUR units destroyed, across all managers --
// it was simply never implemented, which is the "AiUnitDestroyed ... not
// found!" warning at every match start. Task history is builder-crew only;
// see Builder::SampleTaskHist/TakeHistFor in manager/builder/events.as.
void AiUnitDestroyed(CCircuitUnit@ unit)
{
	if ((unit !is null) && (unit.circuitDef !is null))
		Trial::NoteLoss(unit.circuitDef.costM);
	Market::NoteDead(unit);
	Market::LiftNoteDead(unit);
	Market::GiftFlyNoteDead(unit);
	if (unit is null)
		return;
	Military::DropCombatUnit(int(unit.id));
	Military::SpamNoteDeath(unit);
	Market::CalibNoteGone(unit, false);
	Market::PnNoteHandDead(unit);
	Market::ComUnitDead(unit);
	Builder::RezDeathLog(unit);
	Builder::ConSlotRelease(int(unit.id));
	Requests::RingFrameGone(int(unit.id));
	Military::PenForget(unit.id);
	Market::DecideIdGone(int(unit.id));
	Market::EarlyBallNoteLoss(unit);
	Air::TairNoteDeath(unit);
	Air::LifeNoteDead(unit);
	// The PREVIOUS death's flag is cleared now, so this id can be reused
	// cleanly, while AiUnitDestroyedBy (which follows this call) still read it.
	if ((gFinishedClearPending >= 0)
		&& (gFinishedClearPending < int(gFinished.length()))
		&& (gFinishedClearPending != int(unit.id)))
	{
		gFinished[gFinishedClearPending] = false;
	}
	gFinishedClearPending = int(unit.id);
	double hkT = Perf::T0();
	const CCircuitDef@ cdef = unit.circuitDef;
	const AIFloat3 at = unit.GetPos(ai.frame);
	if (cdef !is null)
		Military::JsNoteOwnBlast(int(unit.id), at, int(cdef.id));
	// A yard sunk where it stood is not rebuilt there while the mark lives.
	if ((cdef !is null) && !cdef.IsMobile()
		&& (Market::PlantClass(int(cdef.id)) == Market::PC_WATER)
		&& (Catalog::gBuildsList[int(cdef.id)].length() > 0))
	{
		Market::BlockAdd(at, int(cdef.id));
		Market::gYardLostAt = ai.frame;
	}
	IUnitTask@ t = unit.task;
	const int tt = (t is null) ? -1 : t.GetType();
	const int bt = ((t !is null) && (tt == Task::Type::BUILDER)) ? t.GetBuildType() : -1;
	// The fight type IS "the last major action" for a combat unit -- attack,
	// defend, raid, retreat all leave a distinct value here -- and the forward
	// fraction says WHERE it died (0 home, 1 at the enemy). tools/deaths.py
	// aggregates these lines into metal-lost-by-last-action.
	const int ft = ((t !is null) && (tt == Task::Type::FIGHTER)) ? t.GetFightType() : -1;
	// Finished mobile combat only: nanoframes and builders are not evidence
	// about whether FIGHTING forward is paying.
	if ((cdef !is null) && cdef.IsMobile() && WasFinished(int(unit.id))
		&& (Military::WantsMassing(cdef) || Military::IsFodder(cdef)))
	{
		Military::NoteCombatLoss(cdef.costM, Military::ForwardFraction(at),
				ai.GetElevationAt(at) < 0.f);
		if (Market::PersOn())
			Market::PersNoteLoss(int(cdef.id), cdef.costM);
		Builder::NoteWreckField(at, cdef.costM);
	}
	// OUR COMMANDER'S CORPSE IS A RESURRECTION JOB, not food (apexearth:
	// "make sure we resurrect our commanders instead of reclaiming them").
	// Publish where it fell so every ally's rez bots can race to it -- the
	// ReclaimTask filter refuses to eat *com_dead either way, and an active
	// resurrect marks the area so area reclaims steer off it.
	if ((cdef !is null) && cdef.IsRoleAny(Unit::Role::COMM.mask) && OnMap(at)) {
		ai.PublishTeamValue("comwx", at.x);
		ai.PublishTeamValue("comwz", at.z);
		ai.PublishTeamValue("comwf", float(ai.frame));
		AiLog("apex: commander fell t=" + ai.teamId
			+ " at=" + int(at.x) + "," + int(at.z)
			+ " -- corpse published for resurrection");
	}
	// A BUILDING OF OURS DYING ON OUR OWN GROUND IS THE INVASION SIGNAL.
	// Filtered out of the combat ledger above (mobile only) and read by nothing
	// else, so an enemy could level the base without any defence rule noticing.
	// (The structure-loss, eco-loss and tower-grave notes live in
	// UnitDestroyedByInner: only a death an enemy dealt counts.)
	// A CONSTRUCTOR'S DEATH IS THE GROUND'S VERDICT. The risk model reads
	// only enemies it can see, so a spot where a con just died prices as
	// safe as home and the next con walks the same road. The claim, the
	// wreck trip and a hand's own site read it for the mark's life.
	// (a rez bot has no build list, so it is no builder to the engine: its deaths were read as lost scouts and its
	// own loss rate stayed 0, pricing every rez bot at the full 15-minute life while ~13 a game died, 12-12)
	const bool rezzer = (cdef !is null) && cdef.IsMobile() && Catalog::gRezzer[int(cdef.id)];
	if ((cdef !is null) && cdef.IsMobile() && !cdef.IsBuilder() && !rezzer
		&& (Catalog::gPower[int(cdef.id)] <= 1.01f) && WasFinished(int(unit.id)))
		Military::NoteScreenLoss(cdef.costM);
	if (rezzer)
		Military::NoteRezLoss(cdef.costM);
	if ((cdef !is null) && cdef.IsMobile() && cdef.IsBuilder()
		&& !cdef.IsRoleAny(Unit::Role::COMM.mask) && OnMap(at))
		Market::NoteConDeath(at);
	const string hist = Builder::TakeHistFor(int(unit.id));
	// WHAT THE SAFETY SENSOR SAID WHERE THE UNIT ACTUALLY DIED. Every "is this
	// position safe" test in the AI reads the threat map, and nothing has ever
	// checked it against ground truth. A death spot reading 0 means the test
	// that should have refused the move could not have refused it.
	// OnMap first: GetUnitThreatAt off-map is the crash in docs/traps.md S9.
	const float deathThr = (OnMap(at) && (cdef !is null))
			? ai.GetUnitThreatAt(unit, at) : -1.f;
	AiLog(Factory::T() + "apex: unit-destroyed " + ((cdef !is null) ? cdef.GetName() : "?")
		+ " acts=" + unit.GetActTrace()
		+ " id=" + unit.id + " frame=" + ai.frame
		+ " at=" + int(at.x) + "," + int(at.z)
		+ " curTask=t" + tt + "b" + bt + "f" + ft
		+ " cost=" + int((cdef !is null) ? cdef.costM : 0.f)
		+ " fwd=" + formatFloat(Military::ForwardFraction(at), "", 0, 2)
		+ " thr=" + formatFloat(deathThr, "", 0, 2)
		+ " scr=" + (OnMap(at) ? formatFloat(Market::ArmyScreen(at), "", 0, 2) : "-")
		+ " blast=" + (((cdef !is null) && Catalog::ValidId(int(cdef.id))) ? (int(Catalog::gBlastD[int(cdef.id)]) + "x" + int(Catalog::gBlastR[int(cdef.id)])) : "-")
		+ " built=" + (WasFinished(int(unit.id)) ? 1 : 0)
		+ " mob=" + (((cdef !is null) && cdef.IsMobile()) ? 1 : 0)
		+ " hist=[" + hist + "]"
		+ " fhist=[" + Military::TakeFightHistFor(int(unit.id)) + "]");
	Perf::Add("hk.destroyed", hkT);
}

// Attribution arrives on a separate optional callback (the DLL fires it right
// after AiUnitDestroyed, only when the attacker's def is known), so the frozen
// variants' scripts keep their unchanged AiUnitDestroyed. Same combat filter
// as the loss ledger: nanoframes and builders say nothing about the army.
void AiUnitDestroyedBy(CCircuitUnit@ unit, CCircuitDef@ attackerDef)
{
	const double _t = Perf::T0();
	UnitDestroyedByInner(unit, attackerDef);
	Perf::Add("hk.destroyedby", _t);
}

int gShotUnseen = 0;
void UnitDestroyedByInner(CCircuitUnit@ unit, CCircuitDef@ attackerDef)
{
	if (unit is null)
		return;
	const bool atkSeen = (attackerDef !is null);
	// A shooter out of sight comes with no attacker, but the shell that hit us
	// names its weapon -- a static gun's is enough to know what shelled us.
	if ((attackerDef is null) && (ai.frame - unit.GetDamagedFrame() < 3 * SECOND)) {
		const int own = ai.GetWeaponStaticOwner(unit.GetDamagedWeapon());
		if (Catalog::ValidId(own)) {
			@attackerDef = Catalog::Def(own);
			++gShotUnseen;
			if ((gShotUnseen % 20) == 1)
				AiLog(Factory::T() + "apex: shot-unseen t=" + ai.teamId + " " + unit.circuitDef.GetName()
					+ " by " + attackerDef.GetName() + " n=" + gShotUnseen);
		} else if ((unit.circuitDef !is null) && WasFinished(int(unit.id))) {
			Military::JsNoteUnseenLoss(unit, unit.circuitDef.costM);
		}
	}
	if (WasFinished(int(unit.id))) {
		Market::ShelledNoteDeath(unit, attackerDef, atkSeen);
		Military::CfNoteDeath(unit, attackerDef);
	}
	// an extractor killed by a raider out of sight comes with no attacker; a reclaim takes no damage (12-19, 4v4 vs
	// BARb hard: 16-20 lost a seat by minute 20, 2-7 counted, and a guard read one loss in ten minutes)
	if ((unit.circuitDef !is null) && (Catalog::gExtractsM[int(unit.circuitDef.id)] > 0.f) && WasFinished(int(unit.id))
			&& ((attackerDef !is null) || (ai.frame - unit.GetDamagedFrame() < 3 * SECOND))) {
		Market::NoteMexKilled();
		Market::BmNoteMexLoss(unit.GetPos(ai.frame));
	}
	if (attackerDef is null)
		return;
	Brain::NukeHitNote(unit, attackerDef);
	if (WasFinished(int(unit.id)) && (unit.circuitDef !is null))
		Market::TierTradeNoteKill(attackerDef, unit.circuitDef.costM);
	// The tier census FIRST: it is about what THEY field, so it must not sit
	// behind the filters that ask what WE lost.
	Military::NoteFoeDef(attackerDef.costM, attackerDef);
	Military::NrNoteOwnLoss(unit, attackerDef);
	const CCircuitDef@ cdef = unit.circuitDef;
	if (cdef is null)
		return;
	if (WasFinished(int(unit.id))) {
		Market::AatNoteLoss(unit.GetPos(ai.frame), cdef, attackerDef);
	}
	// A BUILDING OF OURS AN ENEMY KILLED ON OUR GROUND IS THE INVASION SIGNAL --
	// enemy only: our reclaims and the T1 mex BAR removes under a finished moho
	// read as raids, and held a 430k-metal army home for nine minutes (his game,
	// Carrot Mountains, 51-60 min) and priced our own upgraded spots as unsafe.
	if (!cdef.IsMobile() && WasFinished(int(unit.id))) {
		const AIFloat3 at = unit.GetPos(ai.frame);
		Military::NoteStructureLoss(at, cdef.costM);
		// the same death kept by PLACE, with no home-ground filter: outlying mexes
		Market::NoteEcoLoss(at, cdef.costM);
		Market::CalibNoteGone(unit, true);
		if (Market::ProtClassOf(int(cdef.id)) == Market::PROT_DEF) {
			Market::NoteTowerLost(at);
			Market::NoteTowerGrave(at, cdef.costM, int(attackerDef.id));
			Market::RefillNoteDeath(int(cdef.id), at);
		}
		if (Catalog::ValidId(int(attackerDef.id)) && Catalog::gMobile[int(attackerDef.id)]
			&& !Catalog::gFlyer[int(attackerDef.id)]) {
			Market::DefNoteLeak(at, int(cdef.id), attackerDef);
		}
	}
	// BOMBARDMENT LOSSES BEFORE THE ARMY FILTER. An LRPC exists to kill
	// BUILDINGS, and the mobile-only filter below threw away precisely its
	// victims -- so the one signal that says "we are being shelled" was
	// unreachable and shields could not be told to fade or to hold.
	if (WasFinished(int(unit.id)))
		Military::NotePlasmaLoss(cdef.costM, attackerDef);
	if (!cdef.IsMobile() || !WasFinished(int(unit.id)))
		return;
	if (!Military::WantsMassing(cdef) && !Military::IsFodder(cdef))
		return;
	Military::NoteDeathSource(cdef.costM, attackerDef, unit.GetPos(ai.frame));
}

// An enemy death we witnessed. byUs is true only when the killer was one of
// OUR OWN units (the event's attacker contract: non-(-1) means allied).
void AiEnemyDestroyed(CCircuitDef@ edef, const AIFloat3& in pos, bool byUs)
{
	if (edef is null)
		return;
	if (byUs) {
		Trial::NoteKill(edef.costM);
		Market::StrikeNoteKill(edef.costM);
		Brain::NukeNoteKill(pos, edef.costM);
	}
	Military::NoteFoeDef(edef.costM, edef);
	Military::FoeMemNoteDeath(int(edef.id), pos);
	Market::TierTradeNoteLoss(edef);
	double hkT = Perf::T0();
	Military::NoteEnemyKill(edef.costM, Military::ForwardFraction(pos), byUs,
			ai.GetElevationAt(pos) < 0.f);
	if (edef.IsMobile())
		Builder::NoteWreckField(pos, edef.costM);
	Air::NoteEnemyDeath(edef, pos, byUs);
	Market::AatNoteEnemyDeath(edef, byUs);
	Air::TairNoteKill(edef, pos);
	Military::NrNoteEnemyDeath(edef, pos, byUs);
	Military::CfNoteEnemyDeath(edef, pos, byUs);
	Military::SqNoteEnemyDeath(edef, pos, byUs);
	if (edef.IsMobile() && Catalog::ValidId(int(edef.id)) && !Catalog::gFlyer[int(edef.id)])
		Market::DefSiteNoteKill(pos, edef.costM);
	if (byUs)
		Market::LossNote(int(edef.id));   // their wreck is rez work too
	Perf::Add("hk.enemydead", hkT);
}

}  // namespace Main
