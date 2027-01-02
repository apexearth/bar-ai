/*
 * Circuit.h
 *
 *  Created on: Aug 9, 2014
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_CIRCUIT_H_
#define SRC_CIRCUIT_CIRCUIT_H_

#include "unit/CircuitDef.h"
#include "unit/CircuitWDef.h"
#include "unit/ally/AllyTeam.h"
#include "util/Defines.h"

#include <memory>
#include <unordered_map>
#include <map>
#include <algorithm>
#include <array>
#include <limits>
#include <set>
#include <vector>
#include <chrono>
#include <mutex>
#include <cstdio>
#include <iosfwd>

struct SSkirmishAICallback;

namespace circuit {

#define ERROR_UNKNOWN			200
#define ERROR_INIT				(ERROR_UNKNOWN + EVENT_INIT)
#define ERROR_RELEASE			(ERROR_UNKNOWN + EVENT_RELEASE)
#define ERROR_UPDATE			(ERROR_UNKNOWN + EVENT_UPDATE)
#define ERROR_UNIT_CREATED		(ERROR_UNKNOWN + EVENT_UNIT_CREATED)
#define ERROR_UNIT_FINISHED		(ERROR_UNKNOWN + EVENT_UNIT_FINISHED)
#define ERROR_UNIT_IDLE			(ERROR_UNKNOWN + EVENT_UNIT_IDLE)
#define ERROR_UNIT_MOVE_FAILED	(ERROR_UNKNOWN + EVENT_UNIT_MOVE_FAILED)
#define ERROR_UNIT_DAMAGED		(ERROR_UNKNOWN + EVENT_UNIT_DAMAGED)
#define ERROR_UNIT_DESTROYED	(ERROR_UNKNOWN + EVENT_UNIT_DESTROYED)
#define ERROR_UNIT_GIVEN		(ERROR_UNKNOWN + EVENT_UNIT_GIVEN)
#define ERROR_UNIT_CAPTURED		(ERROR_UNKNOWN + EVENT_UNIT_CAPTURED)
#define ERROR_ENEMY_ENTER_LOS	(ERROR_UNKNOWN + EVENT_ENEMY_ENTER_LOS)
#define ERROR_ENEMY_LEAVE_LOS	(ERROR_UNKNOWN + EVENT_ENEMY_LEAVE_LOS)
#define ERROR_ENEMY_ENTER_RADAR	(ERROR_UNKNOWN + EVENT_ENEMY_ENTER_RADAR)
#define ERROR_ENEMY_LEAVE_RADAR	(ERROR_UNKNOWN + EVENT_ENEMY_LEAVE_RADAR)
#define ERROR_ENEMY_DAMAGED		(ERROR_UNKNOWN + EVENT_ENEMY_DAMAGED)
#define ERROR_ENEMY_DESTROYED	(ERROR_UNKNOWN + EVENT_ENEMY_DESTROYED)
#define ERROR_LOAD				(ERROR_UNKNOWN + EVENT_LOAD)
#define ERROR_SAVE				(ERROR_UNKNOWN + EVENT_SAVE)
#define ERROR_ENEMY_CREATED		(ERROR_UNKNOWN + EVENT_ENEMY_CREATED)
// apex: the engine's log call feeds the infolog AND the in-game chat widget,
// which keeps every line forever (S31); ordinary lines go to our own file next
// to the infolog and the harness merges them back by frame. LOG_ENGINE is for
// what must be seen without the merge: compile errors, exceptions, the path.
#define LOG(fmt, ...)	LogLine(utils::string_format(std::string(fmt), ##__VA_ARGS__).c_str())
#define LOG_ENGINE(fmt, ...)	GetLog()->DoLog(utils::string_format(std::string(fmt), ##__VA_ARGS__).c_str())

class CGameAttribute;
class CSetupManager;
class CEnemyManager;
class CMapManager;
class CThreatMap;
class CInfluenceMap;
class CPathFinder;
class IPathQuery;
class CTerrainManager;
class CBuilderManager;
class CFactoryManager;
class CEconomyManager;
class CMilitaryManager;
class CScriptManager;
class CInitScript;
class CScheduler;
class IModule;
class CCircuitUnit;
class CEnemyInfo;
class CArmyNetPipe;
class IRefCounter;
class COOAICallback;
class CEngine;
class CMap;
#ifdef DEBUG_VIS
class CDebugDrawer;
#endif

extern const char version[];

class CException: public std::exception {
public:
	CException(const char* r) : std::exception(), reason(r) {}
	virtual const char* what() const throw() {
		return reason;
	}
	const char* reason;
};

class CCircuitAI {
public:
	CCircuitAI(springai::OOAICallback* callback);
	virtual ~CCircuitAI();

// >>> AI Event handler ---- BEGIN
public:
	int HandleEvent(int topic, const void* data);
	void NotifyGameEnd();
	void NotifyResign();
	void Resign(int newTeamId);
	void MobileSlave(int newTeamId);
private:
	typedef int (CCircuitAI::*EventHandlerPtr)(int topic, const void* data);
	int HandleGameEvent(int topic, const void* data);
	int HandleEndEvent(int topic, const void* data);
	int HandleResignEvent(int topic, const void* data);
	EventHandlerPtr eventHandler;

	int ownerTeamId;
	springai::Economy* economy;
	springai::Resource* metalRes;
	springai::Resource* energyRes;
// <<< AI Event handler ---- END

private:
	std::string ValidateMod();
	void CheatPreload();
	int Init(int skirmishAIId, const struct SSkirmishAICallback* sAICallback);
	int Release(int reason);
	int Update(int frame);
	int Message(int playerId, const char* message);
	int UnitCreated(CCircuitUnit* unit, CCircuitUnit* builder);
	int UnitFinished(CCircuitUnit* unit);
	int UnitIdle(CCircuitUnit* unit);
	int UnitMoveFailed(CCircuitUnit* unit);
	int stuckStops = 0;
	int stuckLogAt = 0;
	int UnitDamaged(CCircuitUnit* unit, ICoreUnit::Id attackerId, int weaponId, springai::AIFloat3 dir);
	int UnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker);
	int UnitGiven(ICoreUnit::Id unitId, int oldTeamId, int newTeamId);
	int UnitCaptured(ICoreUnit::Id unitId, int oldTeamId, int newTeamId);
	int EnemyEnterLOS(CEnemyInfo* enemy);
	int EnemyLeaveLOS(CEnemyInfo* enemy);
	int EnemyEnterRadar(CEnemyInfo* enemy);
	int EnemyLeaveRadar(CEnemyInfo* enemy);
	int EnemyDamaged(CEnemyInfo* enemy);
	int EnemyDestroyed(CEnemyInfo* enemy);
	int PlayerCommand(const std::vector<CCircuitUnit*>& units);
//	int CommandFinished(CCircuitUnit* unit, int commandTopicId, springai::Command* cmd);
	int Load(std::istream& is);
	int Save(std::ostream& os);
	int LuaMessage(const char* inData);

	bool InitSide();
public:
	void SetSide(const std::string& name);

// >>> Units ---- BEGIN
public:
	using Units = std::map<ICoreUnit::Id, CCircuitUnit*>;
private:
	CCircuitUnit* GetOrRegTeamUnit(ICoreUnit::Id unitId);
	CCircuitUnit* RegisterTeamUnit(ICoreUnit::Id unitId);
	CCircuitUnit* RegisterTeamUnit(ICoreUnit::Id unitId, springai::Unit* u);
	void UnregisterTeamUnit(CCircuitUnit* unit);
	void DeleteTeamUnit(CCircuitUnit* unit);
public:
	// apex: enrol/release in the set-target holder census. See tgtHeld.
	void TgtHoldAdd(CCircuitUnit* unit) { tgtHeld.insert(unit); }
	void TgtHoldDel(CCircuitUnit* unit) { tgtHeld.erase(unit); }
	void GiveUnits(std::vector<CCircuitUnit*>&& units, int newTeamId);
	bool isGiving = false;  // UnitDestroyed runs for a unit given away: it leaves the books, and is no loss
	// apex: send metal/energy to an allied team. The engine command has always
	// existed (COMMAND_SEND_RESOURCES) and CircuitAI already uses it when
	// resigning, but it was never reachable from AngelScript -- so a team of
	// AIs had no way to pool resources behind one player. Enables "slinging":
	// feed one commander so it reaches T2 far sooner than four independent
	// economies would.
	void SendResources(float metal, float energy, int toTeamId);
	// How full another team's metal storage is, 0..1. Needed so a feeder can
	// tell whether the player it is slinging to actually needs the metal --
	// sending to someone already near cap just wastes it.
	float GetTeamMetalFill(int otherTeamId) const;
	float GetTeamMetalIncome(int otherTeamId) const;

	// --- experiment tunables ---------------------------------------------
	// A combat constant read from a game rules param instead of a #define, so
	// one DLL can serve every arm of an A/B run and the arm is chosen by a
	// modoption on the match command line. Rebuilding to change a constant made
	// each measurement a Docker build; the arena resolves a 2v2 matchup in about
	// a minute, so the build dominated the experiment.
	//
	// The default is returned whenever the publishing gadget is absent, which is
	// every non-harness game, so behaviour off the bench is unchanged. Values
	// are cached on first read: this sits inside the per-unit attack loop.
	float GetTunable(const char* name, float defVal) const { return GetTunable(std::string(name), defVal); }
	float GetTunable(const std::string& name, float defVal) const;
	// never the stock value: fight code on a task or unit our own code runs under apex_our_air
	float GetOwnTunable(const std::string& name, float defVal) const;
	float GetFightTunable(const char* name, float defVal, bool stock) const {
		return stock ? GetTunable(std::string(name), defVal) : GetOwnTunable(std::string(name), defVal);
	}
	// apex_stock_army: every combat unit runs stock BARb's fight code (docs/how-it-works.md, Army control layers)
	bool IsStockArmy() const;
	// trial: attack squads ask the BAR Learned network where to go (SquadNet.inc)
	bool isSquadNet = false;
	// squad_net 3: one map for the whole side, "over here", from the answers for a few of its units of the last 15 s; squads lean on it
	struct SPointer { int frame; float metal; std::vector<float> places; };
	std::vector<SPointer> sidePointers;
	bool isSidePointer = false;
	bool isSmallNet = false;    // squad_net 4: that map comes from the small pointer network, attack and trouble apart
	int pointerAsked = -1, pointerAskedAt = 0, pointerNextAt = 0, pointerLogAt = 0;
	void SidePointerStep(int frame);
	bool isSquadLean = false;   // squad_net 2: the network leans on BARb's own choice; 1: it makes the choice
	float squadLean = 3.f;      // squad_lean: how many times nearer, plus one, the target the network likes best counts
	// squad_hold: a pool leaves to attack only as this share of the side's line army, all pools near it together; a wave worn down to half
	// of that share, and not fighting, goes back to the pool. 0: stock BARb (one attack squad out, and every new unit walks after it alone)
	float squadHold = 0.f;
	float squadHoldFwd = 0.f;   // squad_fwd: and only when the network expects at least this share of a player's army over the middle
	int holdLogAt = 0, holdWaves = 0, holdBacks = 0;
	float SquadNetForward();    // that share, -1 when it has no answer
	// squad_gather: squads with nothing to shoot wait where the small network has the side's army ("go"), not at the metal spot nearest the lane.
	// One place a seat, kept until another is clearly likelier
	bool isSquadGather = false;
	springai::AIFloat3 gatherPos = springai::AIFloat3(-1.f, 0.f, -1.f);
	int gatherSince = 0, gatherLookAt = 0, gatherMoves = 0;
	bool SquadNetGather(springai::AIFloat3& out);
	// The front shared out among the team's seats: a seat's stretch, across the way from the team's bases to the middle of the map.
	// squad_lane: an enemy outside it counts this many times further, plus one; from 90 on attack squads leave it to the seat whose stretch it is in,
	// and defence squads help there only while our own is quiet; from 200 on they never do
	float squadLane = 0.f;
	int laneAt = -1;
	// the front, a line through the middle of the map, in equal parts, one a seat, in the order of their bases; a lane runs from the base to its part
	int laneCount = 0;  // seats share a lane where the front is too narrow for one each
	struct SLaneSeat { int id; float a, u, front, frontU; int lane = 0; };  // a across, u along laneWay: the base; front, frontU: the middle of its part
	std::vector<SLaneSeat> laneSeats;
	int laneMe = -1;
	std::shared_ptr<struct SWalkFront> walkFront;
	int walkFrontAt = -1;
	const SWalkFront* WalkFront();
	float WalkFrontLen();  // 0: the sides are not joined by any way over the ground or water
	springai::AIFloat3 WalkFrontAt(float share, const springai::AIFloat3& across);
	springai::AIFloat3 WalkTowards(const springai::AIFloat3& from, float dist, bool isTheirs);
	bool IsOurGround(const springai::AIFloat3& p);
	float LaneShare(float share);
	float laneFrontU = 0.f;
	float laneFreeU = 1e9f;  // past this depth, most of the way from the front to where their bases are, lanes end: a squad that got there goes at anything there
	std::string laneDrawn;
	int laneStateAt = 0;
	float LaneMid(int i, float u) const;
	bool LaneHas(int i, const springai::AIFloat3& p, float slack) const;
	void LaneEdges(int i, float u, float& lo, float& hi) const;
	springai::AIFloat3 laneAcross = springai::AIFloat3(0.f, 0.f, 0.f);  // zero: no stretch, the whole map is ours
	void SquadLaneUpdate();
	// squad_gather 3: the network says how far forward the army waits, the lane where: straight out from the seat's own base, on our half
	bool isLaneLine = false;
	springai::AIFloat3 laneWay = springai::AIFloat3(0.f, 0.f, 0.f);  // from the team's bases to the middle, length 1
	springai::AIFloat3 laneHome = springai::AIFloat3(-1.f, 0.f, -1.f);
	float laneDeep = 0.f;  // from the seat's base to the middle of the map, along laneWay
	float gatherDeep = -1.f;
	bool SquadLineGather(const float* places, int n, float cell);
	bool IsOwnLane(const springai::AIFloat3& p, float slack = 0.f);
	bool IsLaneFree(const springai::AIFloat3& p) const { return p.x * laneWay.x + p.z * laneWay.z >= laneFreeU; }
	bool IsLaneOpen(const springai::AIFloat3& p, const springai::AIFloat3& from, float slack = 0.f) { return IsOwnLane(p, slack) || (IsLaneFree(p) && IsLaneFree(from)); }
	// squad_lane 200: the main army never leaves its lane. A squad outside goes home, whatever took it there; no script move, press or way round
	// through another lane. Raids, scouts and aircraft are not asked
	bool IsLaneStrict() const { return squadLane >= 200.f; }
	bool IsLanePath(const std::vector<springai::AIFloat3>& path, const springai::AIFloat3& from);
	springai::AIFloat3 LaneStand(const springai::AIFloat3& from);
	int laneRefused[4] = {0, 0, 0, 0};  // script moves, ways round, squads sent home, (free)
	int laneRefusedAt = 0;
	float SquadLaneFactor(const springai::AIFloat3& p, bool isDefend = false, const springai::AIFloat3* from = nullptr);  // for squared distances; negative: not ours to take
	// own lane first, then a team mate's: a defence squad may go to an ally's lane only while no armed enemy unit is known on our side of our own
	int laneQuietAt = -1;
	bool isLaneQuiet = true;
	bool IsLaneQuiet();
	// squad_lend: the lanes even out their strength by handing units over; the seat that has a unit answers for the lane it is in
	bool isSquadLend = false;
	int lendAt = 0, lendNext = 0, lendQuiet = -1, laneOutAt = 0;
	void SquadLendUpdate(int frame);
	void SquadNetInit(const struct SSkirmishAICallback* cb);
	void SquadNetEvent(int topic, const void* data);
	int SquadNetWhere(int unitId, float* places, int cap, int* seenAt, float* pGo, bool isDefend = false);
	// apex: past this the order lag is a network's, not the probe's own ~1 s cadence (local games read 0.8-1.9 s)
	static constexpr float ORDER_LAG_REAL_S = 2.f;
	// apex: how late our orders land, sampled by CMoveAction (sent -> in the unit's queue), smoothed; 0 until measured
	void NoteOrderLag(int frames);
	float GetOrderLagSec() const { return orderLagF / FRAMES_PER_SEC; }
	// frames, 0 under the probe's own cadence
	int GetRealOrderLag() const { return (GetOrderLagSec() > ORDER_LAG_REAL_S) ? int(orderLagF) : 0; }
	int GetOrderLagN() const { return orderLagN; }
	// the script's TUNE_X constants, as the default of apex_x for every C++ read (tunables.as is the one config)
	void SetScriptDefaults(std::unordered_map<std::string, float>&& defs);
	// apex_surf_dps: a def's damage against a domain is that domain's own rate, not the max over all three
	bool IsSurfDps() const;
	float DpsVs(const CCircuitDef* cdef, bool air) const;
	float DmgVs(const CCircuitDef* cdef, bool air) const;
	float RangeVs(const CCircuitDef* cdef, bool air) const;
	// apex_our_air: with apex_stock_army, aircraft stay under our air control
	bool IsOurAir() const;
	bool IsStockFor(const CCircuitDef* cdef) const { return IsStockArmy() && !(IsOurAir() && cdef->IsAbleToFly()); }
	bool IsStockCtl(const CCircuitUnit* unit) const;
	bool IsCombatDef(const CCircuitDef* cdef) const;
	bool IsStockCtlDef(const CCircuitDef* cdef) const;
	// a script call that would have ordered a combat unit under the switch, dropped and counted by kind
	void NoteStockLeak(const char* kind);
	std::string TakeStockLeaks();
	// apex_squads: orders reach a squad-owned unit only while the script's Squad update holds this open
	void SetSquadOrders(bool open) { squadOrders = open; }
	bool IsSquadOrders() const { return squadOrders; }
	const std::string& GetAiOption(const std::string& name) const;
	// the floats in the file a lobby option names: the policy net's weights (tools/neuro.py),
	// thousands of them, which no start script holds. -1 = no such option or file
	int LoadOptionFloats(const std::string& name);
	float OptionFloat(int i) const { return ((i >= 0) && (i < (int)optFloats.size())) ? optFloats[i] : 0.f; }

	// --- in-process team coordination -----------------------------------
	// Every AI the host adds lives in ONE process (AIExport.cpp keeps them in
	// `myAIs`, and CGameAttribute::GetCircuits() hands out the live set), so
	// instances can read each other directly. That matters because the only
	// other channel -- game rules params published by a synced gadget -- cannot
	// ship to a multiplayer game: synced Lua must exist on every client.
	// These replace that channel. Policy stays in AngelScript; C++ supplies only
	// the facts a script cannot otherwise reach.

	// Highest build progress among OUR units of `def`, 0..1, or -1 when we own
	// none. Counts nanoframes, which is the point: the tech lead is whoever has
	// committed to an advanced plant, not whoever has finished one.
	float GetDefBuildProgress(CCircuitDef* def) const;
	// Shared blackboard, keyed (teamId, key), written under our own teamId.
	// Plain floats, and they never leave this process.
	void PublishTeamValue(const std::string& key, float value);
	float ReadTeamValue(int otherTeamId, const std::string& key, float defVal) const;
	springai::AIFloat3 GetBestWreckPos(const springai::AIFloat3& pos, float radius, float minMetal);
	float GetWreckValueAt(const springai::AIFloat3& pos, float radius);
	float GetFieldWorkAt(const springai::AIFloat3& pos, float radius);
	springai::AIFloat3 GetBestRezPos(const springai::AIFloat3& pos, float radius, float minCost);  // resurrectable wreck worth the most as a unit  // rez bot work: a resurrectable wreck at its unit's cost, else its reclaim metal
	// apex: per-featureDef constants, resolved once. See GetFeatDefInfo.
	struct SFeatDefInfo {
		float metal;      // FeatureDef contained metal; < 0 means "not resolved yet"
		float rezCostM;   // the unit this corpse rezzes into, by cost; < 0 if none
	};
	const SFeatDefInfo& GetFeatDefInfo(int featureDefId);
	bool IsCommanderWreckId(int rezDefId);
	// apex: nearest commander corpse inside the circle, -RgtVector if none.
	springai::AIFloat3 GetCommanderWreckPos(const springai::AIFloat3& pos, float radius);
	int GetMetalResId();
	// THE EXCHANGE MATRIX: metal our type A destroyed of their type B over
	// metal of A that B destroyed, read per hit off the damage events (no
	// last-hit guessing, no death needed). Carried across games in the AI's
	// data dir. Fodder and fighters are the script's business; this only
	// measures.
	void RecordDealt(ICoreUnit::Id attacker, ICoreUnit::Id enemy, float damage);
	void RecordTaken(ICoreUnit::Id unit, ICoreUnit::Id attacker, float damage);
	void RecordFold(CCircuitUnit* unit, bool died, CCircuitDef* killer);   // the death log line
	void RecordLateSweep(int frame, bool all);
	// A's exchange against the B's of this tier (0 = unknown B, always
	// counted), or against everything for -1.
	float RecordRatio(CCircuitDef* cdef, int tier) const;
	float YieldDealt(CCircuitDef* cdef, bool game) const;   // metal of enemy destroyed by this type
	float YieldSpent(CCircuitDef* cdef, bool game) const;   // metal of this type finished
	int RecordCount(CCircuitDef* cdef, int tier) const;   // A-equivalents of metal lost
	// One matchup, shrunk toward B's tier when the pair has little history.
	float RecordRatioVs(CCircuitDef* cdef, CCircuitDef* foe) const;
	int RecordCountVs(CCircuitDef* cdef, CCircuitDef* foe) const;
	// The matchups weighted by what the enemy fields now (our own census of
	// known live enemy attackers, refreshed every 10 s); pooled when blind.
	float RecordRatioMix(CCircuitDef* cdef);
	float GetAllyPowerAt(const springai::AIFloat3& pos, float radius);
	float GetAllyArmyMAt(const springai::AIFloat3& pos, float radius);  // allied armed ground metal
	float GetAllyArmyM(bool air) const;  // every ally's mobile armed non-builder metal (not ours), ground or air
	float GetAllySquadPowerAt(const springai::AIFloat3& pos, float radius);  // same, in squad power
	// The same matrix read from their side: their B against our A.
	float RecordFoeRatio(CCircuitDef* edef, CCircuitDef* ours) const;
	void RecordSetTier(CCircuitDef* cdef, int tier) { if (cdef != nullptr) { recTier[cdef->GetId()] = tier; recAggDirty = true; } }
	bool RecordTweaked() const { return recTweaked; }
	// Recent kills/losses by metal value; see NoteTrade in the .cpp.
	void NoteTrade(bool isKill, CCircuitDef* cdef);
	// WHERE we are losing units, cost-weighted and decaying. The AI had no
	// location for incoming attacks at all -- ApproachThreat() is a global
	// scalar -- so defence was placed by geometry alone.
	void NoteLossAt(const springai::AIFloat3& pos, float costM);
	bool GetAttackHotspot(springai::AIFloat3& outPos, float& outWeight);
	// One place we are being hit. Several fights run at once, so the losses are
	// kept as a small set of spots rather than one centroid: two breaches
	// averaged to a point between them that was neither.
	struct SHotSpot {
		springai::AIFloat3 pos = ZeroVector;
		float weight = .0f;
	};
	// Decayed as a side effect, exactly as GetAttackHotspot is.
	const std::vector<SHotSpot>& GetHotSpots();
	// BWEM chokepoints. Computed every game by CGridAnalyzer and, until now,
	// reachable from nowhere: DefenceData pushes them into defPoints but every
	// consumer selects via GetDefIndices(cluster), which only ever indexes the
	// metal-cluster points, and the search-tree path that could reach them is
	// commented out behind a FIXME.
	int GetChokePointCount() const;
	springai::AIFloat3 GetChokePointPos(int idx) const;
	// Width of the gap, i.e. |end1 - end2|. CChokePoint keeps this as a private
	// `size`; only IsSmall() (< 300) is public, so recompute from the ends.
	float GetChokePointWidth(int idx) const;
	bool GetChokePointEnds(int idx, springai::AIFloat3& outEnd1, springai::AIFloat3& outEnd2) const;
	// The two areas this chokepoint joins; -1 if absent.
	int GetChokePointArea(int idx, int which) const;
	// Influence at a position. CInfluenceMap::PosToXZ does NO bounds checking --
	// it indexes enemyInfl[z * width + x] straight from the raw position, the
	// same unchecked pattern that made GetBuilderThreatAt kill the engine at
	// frame 3 on an off-map read. These guard; the raw ones must never be bound.
	bool IsPosOnMap(const springai::AIFloat3& pos) const;
	// Ground height, bounds-guarded. SAreaData::GetElevationAt indexes its
	// heightmap straight from the position with no check, same hazard as above.
	float GetElevationAt(const springai::AIFloat3& pos) const;
	// Read a file from the VFS (game archive, map archive). Empty on failure.
	// The one door onto content the engine does not otherwise hand an AI --
	// used to read a map's lava schedule rather than learn it a crest at a time.
	static const int MAX_VFS_READ = 1 << 20;
	std::string ReadVfsFile(const std::string& name) const;
	// THE LAVA TIDE. BAR's map_lava gadget publishes its current surface height
	// as the public game rules param "lavaLevel" -- the very number it damages
	// against -- and removes itself entirely on a map without lava, so the
	// param never appears and this stays at NO_LAVA. Cached per frame: the site
	// predicate asks it per candidate cell.
	//
	// Script owns the interesting half (how fast it climbs, when it gets here,
	// what that does to a build's price -- manager/lava.as). This is only the
	// hard floor: ground that is under the surface RIGHT NOW takes damage per
	// second, and nothing may be sited there.
	static constexpr float NO_LAVA = -99998.f;
	float GetLavaLevel() const;
	bool HasLava() const { return GetLavaLevel() > NO_LAVA; }
	bool IsUnderLava(const springai::AIFloat3& pos, CCircuitDef* def) const;
	// The tide's proven high-water mark, handed down from script the same way
	// the front line and the base grid are -- the level a climb reached and
	// held, which script learns by watching and C++ has no way to derive.
	// NO_LAVA until a crest has been seen (or the behaviour is switched off).
	// The farm site search prefers ground above it: a solar drowned every
	// seven minutes is a solar bought seven times.
	void SetLavaCrest(float y) { lavaCrest = y; }
	float GetLavaCrest() const { return lavaCrest; }
	bool AboveLavaCrest(const springai::AIFloat3& pos) const {
		return (lavaCrest <= NO_LAVA) || (GetElevationAt(pos) > lavaCrest);
	}
	// The front line, handed down from script. Army positions were selected
	// exclusively from metal-cluster defPoints, so squads had no position that
	// meant "the line" and orbited bases instead of holding ground.
	void SetFrontPos(const springai::AIFloat3& pos) { frontPos = pos; }
	const springai::AIFloat3& GetFrontPos() const { return frontPos; }
	// apex: where wounded units are healed: the medic station behind the army
	void SetHealPos(const springai::AIFloat3& pos) { healPos = pos; }
	const springai::AIFloat3& GetHealPos() const { return healPos; }
	bool HasFrontPos() const { return frontPos.x >= 0.f; }
	// The base layout, handed down from script the same way the front line is.
	//
	// Every structure placement was a position plus a shake radius, and Execute
	// jittered the position anywhere inside that radius before searching. There
	// was no footprint, no rows and no lanes, so the radius could only trade
	// sprawl against self-walling. Script owns the frame; this snaps to it.
	void SetBaseGrid(const springai::AIFloat3& anchor, const springai::AIFloat3& fwd,
			float cell, float lanePitch, float laneHalf, float range);
	bool SnapToBaseGrid(const springai::AIFloat3& pos, springai::AIFloat3& outPos,
			CCircuitDef* def = nullptr, int facing = UNIT_NO_FACING) const;
	// The lattice cell (i across, j deeper) from a snapped position, in the
	// def's own strides; false outside the base. The neighbour of a taken
	// slot is the next slot, never the next build square.
	bool LatticeNeighbour(const springai::AIFloat3& snapped, CCircuitDef* def, int facing,
			int i, int j, springai::AIFloat3& outPos) const;
	// The def's lattice in world axes: pitch and the corner phase from (0,0).
	void LatticeOf(CCircuitDef* def, int facing, float& px, float& pz, float& ox, float& oz) const;
	void LatticeCell(const springai::AIFloat3& pos, CCircuitDef* def, int facing,
			springai::AIFloat3& outPos) const;
	void LatticePoint(const springai::AIFloat3& cell, CCircuitDef* def, int facing,
			springai::AIFloat3& outPos) const;
	// Is this ground one of the published walkways? The snap alone only keeps a
	// street clear while the slot it snapped to is free; a base whose slots are
	// all taken falls back to a 3200-elmo site search that lands wherever it
	// likes, and that base is the one that seals its own units in.
	bool IsInBaseLane(const springai::AIFloat3& pos) const;
	// Cardinal facing along the published axis for a position inside the base,
	// or UNIT_NO_FACING when the grid does not apply. Factories use it so their
	// exit apron opens onto the road to the front instead of the map centre.
	int GetBaseGridFacing(const springai::AIFloat3& pos) const;
	// The facing a build task gives a building at pos: the grid's, else toward
	// the map centre along the longer axis (IBuilderTask::FindFacing).
	int DefaultFacingAt(const springai::AIFloat3& pos) const;
	// The facing a factory at pos would get, when CBFactoryTask would take the
	// site exactly as handed (engine footprint, no metal/geo spot under it, the
	// exit in one area); UNIT_NO_FACING otherwise. The builder's clearance and
	// the lane of statics ahead are the caller's to check.
	int FactorySiteFacing(CCircuitDef* def, const springai::AIFloat3& pos);
	// In-game map markers, for watching what the AI believes. These are ordinary
	// map points/lines: allies and spectators see them, so anything using these
	// must stay off by default outside a debug watch.
	void DrawPoint(const springai::AIFloat3& pos, const std::string& label);
	void DrawLine(const springai::AIFloat3& from, const springai::AIFloat3& to);
	void DrawErase(const springai::AIFloat3& pos);
	// apex: territory (0 nobody, 1 ours, 2 theirs) from the influence map's
	// derived mask, and the versions the script keys its refreshes on.
	int GetTerritoryAt(const springai::AIFloat3& pos) const;
	int GetTerritoryVersion() const;
	int GetWreckFieldVersion() const;
	float GetAllyInflAt(const springai::AIFloat3& pos) const;
	float GetAllyDefendInflAt(const springai::AIFloat3& pos) const;
	float GetEnemyInflAt(const springai::AIFloat3& pos) const;
	float GetNetInflAt(const springai::AIFloat3& pos) const;
	float GetRecentTradeRatio();
	// Multiplier on the engage margin, set from AngelScript. 1.0 = unchanged.
	// Below 1 the AI accepts worse odds; this is how a coordinated team push
	// is expressed, since the margin itself lives in C++.
	void SetEngageBoost(float v) { engageBoost = (v > 0.05f) ? v : 0.05f; }
	float GetEngageBoost() const { return engageBoost; }
	// Committed: the team is punching through a line and units must NOT peel off
	// to heal or regroup. apexearth: "they need to commit AND be successful...
	// if we back off we certainly won't succeed." Read by IFighterTask's retreat
	// check. Kept as a plain strategic flag rather than a per-unit override so
	// script can express "we are all-in now" in one call.
	// A position `def` can ACTUALLY be built on, near `pos`, or -RgtVector.
	// Script defence positions come from raw geometry and 9 of 10 defence tasks
	// died having never resolved a build site; this lets the script ask the
	// engine the same question CBFactoryTask asks, before enqueuing.
	springai::AIFloat3 FindBuildSiteNear(CCircuitDef* def, const springai::AIFloat3& pos, float radius);
	// The commit's own question: does the def's lattice cell at pos hold it
	// right now -- the cell exactly, the engine's footprint test at the
	// facing the task will use, the blocking map with every reservation.
	bool CanPlaceCell(CCircuitDef* def, const springai::AIFloat3& pos, springai::AIFloat3& outCell);
	void SetCommitted(bool v) { isCommitted = v; }
	bool IsCommitted() const { return isCommitted; }
	// A large building could not be placed. Reported, not acted on: what to
	// clear out of the way is a policy question and lives in AngelScript.
	void NoteBuildBlocked(const springai::AIFloat3& pos, const CCircuitDef* def = nullptr);
	// Sites a builder refused as unsafe (CanReachAtSafe), newest last: the
	// ground raids keep us off, for the script's defence pricing.
	void NoteUnsafeSite(const springai::AIFloat3& pos);
	const std::vector<std::pair<springai::AIFloat3, int>>& GetUnsafeSites() const { return unsafeSites; }
	bool GetBlockedBuildPos(springai::AIFloat3& outPos);
	// The def that failed to place there, -1 when the mark carries none.
	int GetBlockedBuildDef() const { return blockedBuildDef; }
	// apex: every mark in order, oldest first; the slot above keeps only the last
	bool PopBlockedBuild(springai::AIFloat3& outPos, int& outDef);
	// apex: a path that failed for this move type into this sector, for a minute
	void NoteNoPath(const CCircuitDef* cdef, const springai::AIFloat3& pos);
	bool IsNoPath(const CCircuitDef* cdef, const springai::AIFloat3& pos) const;
	// Our own units of `def` within radius of pos. The script can see a def's
	// count but has no way to reach the instances.
	std::vector<CCircuitUnit*> GetOwnUnitsOfDef(CCircuitDef* def, const springai::AIFloat3& pos, float radius);
	// Every finished structure of ours near pos, whatever its def. A name list
	// cannot answer "what of ours is standing in the way" -- it only answers it
	// for the factions someone remembered to list.
	std::vector<CCircuitUnit*> GetOwnStructsNear(const springai::AIFloat3& pos, float radius);
	// apex: same sweep, caller-owned buffer -- the by-value form heap-allocates
	// a vector per call and both military callers run it inside a loop.
	void GetOwnStructsNear(const springai::AIFloat3& pos, float radius, std::vector<CCircuitUnit*>& out, bool withFrames = false);
	// apex: the existence question, without building the list to ask it.
	bool HasOwnStructNear(const springai::AIFloat3& pos, float radius);
	// Our own damaged MOBILE units near pos, whatever their def. BuilderManager
	// never registers a damagedHandler for ordinary combat unit defs (only for
	// builders/rez-bots themselves and for static structures), so nothing ever
	// creates a REPAIR task for a hurt tank standing in the field -- the script
	// has to find one itself.
	std::vector<CCircuitUnit*> GetOwnDamagedNear(const springai::AIFloat3& pos, float radius);
	// Engine path length for this unit's move type, or -1 when there is no path.
	// CircuitAI's own areas come from CTerrainData and are terrain-only, so a
	// pocket walled in by BUILDINGS is invisible to CanMoveToPos. The engine's
	// path manager reads the synced blocking map, structures included, which is
	// the only oracle here that can see one.
	float GetPathLength(CCircuitUnit* unit, const springai::AIFloat3& to);
	// Our own pathfinder's walk flood from `from` for cdef's move type, on a worker
	// thread (no engine call, so nothing host-only touches sim state). Returns a
	// handle, -1 when refused; WalkMapCost reads elmos to the nearest of 8 points
	// `radius` around `to`: -2 still running or unknown handle, -1 unreachable.
	int WalkMapStart(CCircuitDef* cdef, const springai::AIFloat3& from);
	float WalkMapCost(int handle, const springai::AIFloat3& to, float radius);
	float GetEnemyCostAt(const springai::AIFloat3& pos, float radius) const;
	// How close the nearest enemy is to being able to shoot this spot: the
	// smallest (distance - its weapon reach - `reactS` seconds of its own
	// walking) over every enemy we can see. Negative means something already
	// covers the spot. `foeOut`, when given, receives that enemy's position.
	float GetEnemyReachSlack(const springai::AIFloat3& pos, float reactS,
			springai::AIFloat3* foeOut = nullptr);
	void RebuildReachCache();
	// Enemies with a D-gun-type weapon, as of the reach cache (at most half a
	// second old; a stale cache is rebuilt).
	const std::vector<circuit::SDGunThreat>& GetDGunThreats();
	float GetBuilderThreatAt(const springai::AIFloat3& pos) const;
	float GetUnitThreatAt(CCircuitUnit* unit, const springai::AIFloat3& pos) const;
	void Garbage(CCircuitUnit* unit, const char* reason);
	void LeaveSquad(CCircuitUnit* unit);
	std::vector<std::pair<ICoreUnit::Id, const void*>> squadLeavers;  // the task only to compare, it may be freed
	CCircuitUnit* GetTeamUnit(ICoreUnit::Id unitId) const;
	const Units& GetTeamUnits() const { return teamUnits; }

	void UpdateFriendlyUnits() { allyTeam->UpdateFriendlyUnits(); }
	CAllyUnit* GetFriendlyUnit(springai::Unit* u) const;
	CAllyUnit* GetFriendlyUnit(ICoreUnit::Id unitId) const { return allyTeam->GetFriendlyUnit(unitId); }
	const CAllyTeam::AllyUnits& GetFriendlyUnits() const { return allyTeam->GetFriendlyUnits(); }
	std::pair<CAllyUnit*, bool> GetTeamOrAllyUnit(springai::Unit* u) const;

	using EnemyInfos = std::map<ICoreUnit::Id, CEnemyInfo*>;
private:
	static constexpr int ORDER_LAG_RING = 31;
	std::array<int, ORDER_LAG_RING> orderLagRing{};
	float orderLagF = 0.f;
	int orderLagN = 0;
	int orderLagLogAt = 0;
	mutable std::unordered_map<std::string, float> tunables;  // see GetTunable
	std::unordered_map<std::string, float> scriptDefaults;  // see SetScriptDefaults
	mutable int stockArmy = -1;
	mutable int surfDpsOn = -1;
	mutable int ourAir = -1;
	std::map<std::string, int> stockLeaks;
	bool squadOrders = false;
	mutable std::map<std::string, std::string> aiOpts;  // this bot's lobby options
	mutable bool aiOptsRead = false;
	void ReadAiOpts() const;
	std::vector<float> optFloats;  // see LoadOptionFloats
	mutable float lavaLevel = NO_LAVA;   // see GetLavaLevel
	mutable int lavaFrame = -1;
	float lavaCrest = NO_LAVA;           // see SetLavaCrest

	std::pair<CEnemyInfo*, bool> RegisterEnemyInfo(ICoreUnit::Id unitId, bool isInLOS = false);
	CEnemyInfo* RegisterEnemyInfo(springai::Unit* e);
	void UnregisterEnemyInfo(CEnemyInfo* enemy);
	void CreateFakeEnemy(int weaponId, const springai::AIFloat3& startPos, const springai::AIFloat3& dir);
	void CheckDecoy(CEnemyInfo* enemy, int weaponId);
public:
	CEnemyInfo* GetEnemyInfo(ICoreUnit::Id unitId) const;
	const EnemyInfos& GetEnemyInfos() const { return enemyInfos; }

	CAllyTeam* GetAllyTeam() const { return allyTeam; }

	bool UnitControl(CCircuitUnit* unit, bool isEnable);
	bool UnitControl(ICoreUnit::Id unitId, bool isEnable) { return UnitControl(GetTeamUnit(unitId), isEnable); }

	// Dedupe: a unit listed twice is reaped twice on death -- double delete,
	// double task->Release, and the heap corruption that took Lua down with
	// it (cushion-trap stack: UpdateActions -> ~CCircuitUnit -> Release).
	void AddActionUnit(CCircuitUnit* unit) {
		if (std::find(actionUnits.begin(), actionUnits.end(), unit) == actionUnits.end()) {
			actionUnits.push_back(unit);
		}
	}

private:
	void UpdateActions();

	Units teamUnits;  // owner
	// Indices over teamUnits, so the "our units near here" helpers stop walking
	// the whole team once per call. INVALIDATION CONTRACT: teamUnits is mutated
	// in exactly three places -- RegisterTeamUnit, UnregisterTeamUnit and the
	// Release() clear -- and all three maintain these. A unit's CCircuitDef is
	// fixed at construction (CCircuitUnit has no SetCircuitDef), so nothing ever
	// migrates buckets. Each vector is kept sorted by unit id, which is the order
	// a std::map walk produced, so callers see the same sequence they always did.
	std::map<int, std::vector<CCircuitUnit*>> unitsByDef;  // def id -> units
	std::vector<CCircuitUnit*> teamStatics;  // !IsMobile(), the only ones GetOwnStructsNear can return
	std::vector<CCircuitUnit*> teamMobiles;  // IsMobile(), likewise for GetOwnDamagedNear
	void IndexTeamUnit(CCircuitUnit* unit, bool isAdd);
	EnemyInfos enemyInfos;  // owner
	std::vector<CEnemyInfo*> enemyById;  // apex: the same map indexed by unit id, for GetEnemyInfo
	void SetEnemyById(int id, CEnemyInfo* e) {
		if (id < 0) {
			return;
		}
		if ((size_t)id >= enemyById.size()) {
			enemyById.resize(id + 1024, nullptr);
		}
		enemyById[id] = e;
	}
	CAllyTeam* allyTeam;
	bool isAllyTeamInit;

	std::vector<CCircuitUnit*> actionUnits;
	unsigned int actionIterator;

	std::set<CCircuitUnit*> garbage;
	// Dead units are parked here instead of freed: task `units` sets can hold
	// stale memberships past UnitDestroyed (observed live: CSRepairTask
	// iterating a freed unit, and SetTask on freed unit memory double-releasing
	// a manager's idleTask to destruction — the Lua-heap-corruption crash
	// family). A zombie unit keeps valid memory: stale touches become inert
	// (TRY_UNIT absorbs dead-engine-unit commands) and refcounts stay honest.
	// Freed in Release(). A set so a double reap cannot park a unit twice.
	std::set<CCircuitUnit*> deadUnits;

public:
	// Deferred reference drops: CCircuitUnit::SetTask parks the old task's
	// Release here instead of running it inline, because the unit's reference
	// can be the task's LAST and inline Release deletes the task while its own
	// RemoveAssignee/Stop is still executing. Drained at the top of Update().
	void DeferRelease(circuit::IRefCounter* obj) { deferredReleases.push_back(obj); }
private:
	void DrainDeferredReleases();
	std::vector<circuit::IRefCounter*> deferredReleases;
// <<< Units ---- END

// >>> AIOptions.lua ---- BEGIN
public:
	bool IsCheating() const { return isCheating; }
	bool IsAllyAware() const { return isAllyAware; }  // mark ally buildings, check taken mexes
	bool IsCommMerge() const { return isCommMerge; }
	bool IsAllyBaseAvoid() const { return isAllyBaseAvoid; }  // avoid building in allied bases
private:
	std::string InitOptions();
	bool isCheating;
	bool isAllyAware;
	bool isCommMerge;
	bool isAllyBaseAvoid;
// <<< AIOptions.lua ---- END

// >>> Unit track record ---- BEGIN
public:
	struct SXch { float dealt = .0f; float taken = .0f; };   // metal, A -> B and B -> A
private:
	std::unordered_map<ICoreUnit::Id, float> recDealt;      // per unit this game, for the death line
	// A unit's hits can land after its death event (a Martyr's bomb drops in its death script, a crawling bomb's
	// blast, shells in flight); the engine still names it as attacker until it is deleted. Kept for this window.
	// killer by id: an enemy's def belongs to the ally team's authority AI, which may be released first
	struct SRecLate { CCircuitDef* cdef; CCircuitDef::Id killer; float dealt; float late; int frame; bool log; };
	std::unordered_map<ICoreUnit::Id, SRecLate> recLate;
	std::unordered_map<long long, SXch> recGame;     // this game, (our def, their def)
	std::unordered_map<long long, SXch> recStored;   // from the file
	// per our type, ANY target (the matrix keeps armed pairs only): dealt = metal destroyed, taken = metal spent
	std::unordered_map<CCircuitDef::Id, SXch> yldGame, yldStored;
	std::unordered_map<CCircuitDef::Id, int> recTier;   // the script's DefTier
	// Each type's totals over both tables, both sides: [0] all, [1+t] against
	// opponent tier t. Read per candidate per enemy def, so never a table walk.
	struct SAggRow { SXch s[5]; SXch col; };   // col: their copies only, as B
	mutable std::unordered_map<CCircuitDef::Id, SAggRow> recAgg;
	mutable bool recAggDirty = true;
	void RecordAggAdd(CCircuitDef::Id a, CCircuitDef::Id b, float dealt, float taken) const;
	const SXch& RecordAggOf(CCircuitDef::Id id, int tier) const;
	static long long RecordKey(CCircuitDef::Id a, CCircuitDef::Id b) { return (long long)a * 65536 + b; }
	int RecordTierOf(CCircuitDef::Id id) const;
	void RecordSum(CCircuitDef::Id a, CCircuitDef::Id b, float& dealt, float& taken) const;
	// A game with tweakunits/tweakdefs set plays altered stats: its record is
	// built fresh from that game alone, and never loaded or saved.
	bool recTweaked = false;
	std::vector<std::pair<CCircuitDef*, float>> recFoe;   // fielded enemy attackers by def
	float recFoeTotal = .0f;
	int recFoeFrame = -1;
	void RecordFoeRefresh();
	std::string recPath;
	std::string recLegacyPath;   // apex: the version's own file, read once while the shared one is empty
	void RecordLoad();
	void RecordSave();
	static bool RecordCounts(CCircuitDef* cdef);
	static float MetalOf(CCircuitDef* cdef, float damage);
// <<< Unit track record ---- END

// >>> Recent trade record ---- BEGIN
private:
	#define TRADE_DECAY_PERIOD	(FRAMES_PER_SEC * 30)
	#define TRADE_DECAY			0.75f   // ~2 min half-life at the period above
	#define TRADE_MIN_SAMPLE	600.f   // metal traded before the ratio means anything
	float tradeKilled = .0f;
	float tradeLost = .0f;
	int tradeDecayFrame = 0;
	// Where a large building last failed to find a site, and when. Expires so
	// the script never acts on a stale report.
	#define BLOCKED_BUILD_TTL	(FRAMES_PER_SEC * 30)
	springai::AIFloat3 blockedBuildPos = -RgtVector;
	int blockedBuildFrame = -1000000;
	int blockedBuildDef = -1;
	struct SBlockMark { springai::AIFloat3 pos; int def; int frame; };
	std::vector<SBlockMark> blockedQueue;
	std::unordered_map<long long, int> noPathMarks;  // (mobile id, sector) -> frame
	int allyPowerFrame = -1;
	std::vector<std::pair<springai::AIFloat3, float>> allyPowerList;
	std::vector<float> allyCostList;   // metal, parallel to allyPowerList
	std::vector<float> allyPwrList;    // CCircuitDef::GetPower, the squads' own scale
	std::vector<std::pair<springai::AIFloat3, int>> unsafeSites;
	// def id -> engine pathType. UnitDef::GetMoveData() allocates a wrapper the
	// caller must delete, so the lookup is done once per def.
	std::map<int, int> pathTypes;
	std::map<int, std::shared_ptr<IPathQuery>> walkMaps;
	int walkMapNext = 0;
	float engageBoost = 1.f;
	springai::AIFloat3 frontPos = -RgtVector;
	springai::AIFloat3 healPos = -RgtVector;
	// Base grid, published by script. cell <= 0 means "no grid yet".
	springai::AIFloat3 gridAnchor = -RgtVector;
	springai::AIFloat3 gridFwd = ZeroVector;
	float gridCell = .0f;
	float gridLanePitch = .0f;
	float gridLaneHalf = .0f;
	// apex_streets 2 (his 11-22): a street only where it serves a ground plant -- forward of it, on its column
	bool StreetNeededAt(float depth, float lat) const;
	mutable std::vector<springai::AIFloat3> groundPlants;
	mutable int groundPlantsFrame = -1;
	float gridRange = .0f;
	#define HOT_DECAY_PERIOD	(FRAMES_PER_SEC * 20)
	#define HOT_DECAY			0.80f   // ~1 min half-life
	#define HOT_MIN_WEIGHT		250.f   // metal lost before the spot means anything
	#define HOT_SPOT_NUM		8
	std::vector<SHotSpot> hotSpots;
	int hotDecayFrame = 0;
	void DecayHotSpots();
	bool isCommitted = false;
// <<< Recent trade record ---- END

// >>> UnitDefs ---- BEGIN
public:
	using CircuitDefs = std::vector<CCircuitDef>;  // UnitDefId=0 is not valid, @see rts/Sim/Units/UnitDefHandler.h
	using NamedDefs = std::map<const char*, CCircuitDef*, cmp_str>;

	/*const */CircuitDefs& GetCircuitDefs() /*const */{ return defsById; }
	CCircuitDef* GetCircuitDef(const char* name);
	bool IsValidUnitDefId(CCircuitDef::Id unitDefId) const {
		return /*(unitDefId > 0) && */((size_t)unitDefId < defsById.size());
	}
	CCircuitDef* GetCircuitDef(CCircuitDef::Id unitDefId) {
		return &defsById[unitDefId - 1];
	}
	CCircuitDef* GetCircuitDefSafe(CCircuitDef::Id unitDefId) {
		return IsValidUnitDefId(unitDefId) ? &defsById[unitDefId - 1] : nullptr;
	}
	int GetDefCount() const { return defsById.size(); }
	void BindRole(CCircuitDef::RoleT role, CCircuitDef::RoleT actAsRole) {
		roleBind[role] = actAsRole;
	}
	CCircuitDef::RoleT GetBindedRole(CCircuitDef::RoleT role) const {
		return roleBind[role];
	}
private:
	void InitRoles();
	void InitUnitDefs(const CCircuitDef::SArmorInfo& armor, float& outDcr);
	CircuitDefs defsById;  // owner
	NamedDefs defsByName;
	std::array<CCircuitDef::RoleT, CMaskHandler::GetMaxMasks()> roleBind;
// <<< UnitDefs ---- END

// >>> WeaponDefs ---- BEGIN
public:
	using WeaponDefs = std::vector<CWeaponDef>;

	bool IsValidWeaponDefId(CWeaponDef::Id weaponDefId) const {
		return (weaponDefId >= 0) && ((size_t)weaponDefId < weaponDefs.size());
	}
	CWeaponDef* GetWeaponDef(CWeaponDef::Id weaponDefId) {
		return &weaponDefs[weaponDefId];
	}
	CWeaponDef* GetWeaponDefSafe(CWeaponDef::Id weaponDefId) {
		return IsValidWeaponDefId(weaponDefId) ? &weaponDefs[weaponDefId] : nullptr;
	}
	void BindUnitToWeaponDefs(CCircuitDef::Id unitDefId, const std::set<CWeaponDef::Id>& weaponDefs, bool isMobile);
private:
	void InitWeaponDefs();
	WeaponDefs weaponDefs;  // owner
	struct SWeaponToUnitDef {
		std::set<CCircuitDef::Id> ids;
		std::set<CCircuitDef::Id> mobileIds;
		std::set<CCircuitDef::Id> staticIds;
	};
	std::vector<SWeaponToUnitDef> weaponToUnitDefs;  // weapon (id=index) to unit defs
// <<< WeaponDefs ---- END

public:
	// The static unit def that fires this weapon, or -1: what shelled us when the
	// shooter was out of sight (UnitDamaged still names the weapon).
	int GetWeaponStaticOwner(int weaponDefId) const {
		if ((weaponDefId < 0) || ((size_t)weaponDefId >= weaponToUnitDefs.size())
			|| weaponToUnitDefs[weaponDefId].staticIds.empty()) return -1;
		return *weaponToUnitDefs[weaponDefId].staticIds.begin();
	}
	bool IsInitialized() const { return isInitialized; }
	bool IsSavegame() const { return isSavegame; }
	bool IsLoadSave() const { return isLoadSave; }
	CGameAttribute* GetGameAttribute() const { return gameAttribute.get(); }
	const std::shared_ptr<CScheduler>& GetScheduler() { return scheduler; }
	int GetLastFrame()    const { return lastFrame; }
	// apex: census of engine orders sent to sniper-class units, by kind,
	// logged every 30s so the move-only rule for that class is measurable.
	void NoteSniperOrder(CCircuitDef::SniperOrder kind);
	// apex: census of every engine order this AI sends, by kind, with the ones
	// that repeat what the same unit was already told. See CCircuitUnit::NoteOrder.
	void NoteOrder(int kind, int bucket, bool suppressed, int src = 0);
	void NoteCmd(const CCircuitUnit* u, int kind);
	void NoteDoorRefused() { ++doorRefused; }
	unsigned doorRefused = 0;   // site probes refused for standing in a friendly factory's doorway (apex_door_clear)
	// apex: the team's last refused roads (IBuilderTask::ApplyPathUnbounded), read by CCircuitUnit HotRoadTo
	struct SHotRoad { springai::AIFloat3 end = springai::AIFloat3(-1.f, 0.f, -1.f); springai::AIFloat3 at; };
	SHotRoad hotRoads[8];
	int hotRoadNext = 0;
	void NoteHotRoad(const springai::AIFloat3& end, const springai::AIFloat3& at) {
		hotRoads[hotRoadNext].end = end;
		hotRoads[hotRoadNext].at = at;
		hotRoadNext = (hotRoadNext + 1) % 8;
	}
	// apex: orders the arbiter refused, per call site -- what a centre TRIED to
	// do while a higher-ranked decision was still running.
	void NoteOrderRefused(int src, int byPrio);
	void NoteOrderUnreach(int src, bool fixed);
	// apex: the arc-side tiebreak that a sticky side would have held. Counted
	// with apex_arc_sticky OFF too, so one run says what turning it on buys.
	void NoteArcFlip(bool held, unsigned units);
	int GetSkirmishAIId() const { return skirmishAIId; }
	int GetTeamId()       const { return teamId; }
	int GetAllyTeamId()   const { return allyTeamId; }
	SideType GetSideId()             const { return sideId; }
	const std::string& GetSideName() const { return sideName; }

	COOAICallback*        GetCallback()   const { return callback.get(); }
	CEngine*              GetEngine()     const { return engine.get(); }
	springai::Cheats*     GetCheats()     const { return cheats.get(); }
	springai::Log*        GetLog()        const { return log.get(); }
	void LogLine(const char* msg);
	void FlushLog();
	springai::Game*       GetGame()       const { return game.get(); }
	CMap*                 GetMap()        const { return map.get(); }
	springai::Lua*        GetLua()        const { return lua.get(); }
	springai::Pathing*    GetPathing()    const { return pathing.get(); }
	springai::Drawer*     GetDrawer()     const { return drawer.get(); }
	springai::SkirmishAI* GetSkirmishAI() const { return skirmishAI.get(); }
	springai::Team*       GetTeam()       const { return team.get(); }
	CScriptManager*   GetScriptManager()   const { return scriptManager.get(); }
	CSetupManager*    GetSetupManager()    const { return setupManager.get(); }
	CEnemyManager*    GetEnemyManager()    const { return enemyManager.get(); }
	CMetalManager*    GetMetalManager()    const { return metalManager.get(); }
	CEnergyManager*   GetEnergyManager()   const { return energyManager.get(); }
	CMapManager*      GetMapManager()      const { return mapManager.get(); }
	CThreatMap*       GetThreatMap()       const;
	CInfluenceMap*    GetInflMap()         const;
	CPathFinder*      GetPathfinder()      const { return pathfinder.get(); }
	CTerrainManager*  GetTerrainManager()  const { return terrainManager.get(); }
	CBuilderManager*  GetBuilderManager()  const { return builderManager.get(); }
	CFactoryManager*  GetFactoryManager()  const { return factoryManager.get(); }
	CEconomyManager*  GetEconomyManager()  const { return economyManager.get(); }
	CMilitaryManager* GetMilitaryManager() const { return militaryManager.get(); }

	int GetAirCategory()    const { return category.air; }
	int GetLandCategory()   const { return category.land; }
	int GetWaterCategory()  const { return category.water; }
	int GetBadCategory()    const { return category.bad; }
	int GetGoodCategory()   const { return category.good; }

	bool IsSlave() const { return isSlave; }

	int GetEnemyTeamSize() const;

private:
	bool isInitialized : 1;
	bool isSavegame : 1;
	bool isLoadSave : 1;
	bool isResigned : 1;
	bool isSlave : 1;
	int lastFrame;
	bool firstLabLogged = false;   // apex: the firstlab line, once
	// apex: whole-AI frame cost (scheduler jobs, threat/infl maps, task
	// reevaluation, actions) as one bucket beside the script-only timers.
	uint64_t perfFrameUs = 0;
	uint64_t perfFrameMaxUs = 0;
	unsigned perfFrameCalls = 0;
	int perfFrameNextLog = 0;
	// apex: the frame's cost split into its four top-level calls, so the
	// non-script remainder stops being one opaque bucket.
	uint64_t perfAllyUs = 0;
	uint64_t perfJobsUs = 0;
	uint64_t perfActUs = 0;
	uint64_t perfScrUs = 0;   // script->Update(): AngelScript, not unattributed C++
	// apex: the engine events, which run OUTSIDE AiFrame -- not part of the
	// split's total, and until now counted as engine time. See HandleGameEvent.
	uint64_t perfEvtNs = 0;
	uint64_t perfEvtTopicNs[64] = {};
	unsigned perfEvtTopicN[64] = {};
	unsigned perfEvtCalls = 0;
	// apex: a census, not a clock -- how many elements the O(n) helpers walked
	// this minute. Increments only, so measuring costs nothing; a helper whose
	// visited count grows faster than the unit count is the quadratic one.
	uint64_t perfFeatSweep = 0;   // features visited by the four wreck sweeps
	unsigned perfFeatCalls = 0;
	uint64_t perfReachSweep = 0;  // enemies visited by GetEnemyReachSlack
	unsigned perfReachCalls = 0;
	// ...and what it ANSWERED, because a wrong envelope costs nothing to walk.
	float perfReachWorst = std::numeric_limits<float>::max();
	float perfReachMax = 0.f;
	uint64_t perfReachRebuildNs = 0;
	unsigned perfReachRebuilds = 0;
	int perfReachMaxDef = -1;  // def id
	uint64_t perfOwnSweep = 0;    // own units visited by GetOwn*Near/OfDef
	unsigned perfOwnCalls = 0;
	// ...split four ways, because "own" named a helper family, not a helper, and
	// the next session needs to know which of them is the one that costs.
	uint64_t perfOwnDefSweep = 0;    unsigned perfOwnDefCalls = 0;
	uint64_t perfOwnStrSweep = 0;    unsigned perfOwnStrCalls = 0;
	uint64_t perfOwnDmgSweep = 0;    unsigned perfOwnDmgCalls = 0;
	mutable uint64_t perfEcostSweep = 0;  // enemies visited by GetEnemyCostAt
	mutable unsigned perfEcostCalls = 0;
	// apex: orders sent, orders dropped as provable no-ops, and the repeats
	// bucketed by how far the commanded point moved: [0] bit-identical,
	// [1] < SQUARE_SIZE (the goal radius our move orders carry), [2] < 4,
	// [3] < 16 squares, [4] further. Everything past [0] re-paths.
	unsigned ordSent[5] = {0, 0, 0, 0, 0};
	unsigned cmdCount[4][10] = {};   // [turret, constructor, factory, army][build repair reclaim guard move fight attack stop patrol other]
	unsigned ordSup[5] = {0, 0, 0, 0, 0};
	unsigned ordRep[5][5] = {{0}};
	// apex: the same census split by CALL SITE (CCircuitUnit::OrdSrc), because
	// the kind/distance one cannot say which loop is generating the churn.
	// [0] sent, [1] re-sends within 3s, [2] the far ones among those.
	static constexpr int ORD_SRC_N = 22;
	unsigned ordRefused[ORD_SRC_N] = {0};
	unsigned ordUnreach[ORD_SRC_N] = {0};   // apex: orders whose point the unit's movement area cannot reach
	unsigned ordUnreachFixed = 0;           // ...of those, moved to the nearest reachable point (apex_reach_orders)
	unsigned ordSrc[ORD_SRC_N][3] = {{0}};
	unsigned arcFlip[2] = {0, 0};   // [0] side changed, [1] a sticky side held it
	unsigned arcFlipU[2] = {0, 0};  // units re-slotted by those
	// apex: SET-TARGET HOLDER CENSUS. unit_target_on_the_move.lua blocks
	// CMD_UNIT_SET_TARGET in AllowCommand, so the order looks free -- but it
	// enrols the unit, and the gadget's GameFrame then re-applies every
	// holder's target every 5 frames (weapon TryTarget per weapon under
	// CallAsTeam, SetUnitTarget, four SetUnitRulesParam). That cost scales
	// with HOLDERS, not with our send rate, and it is billed to the engine.
	// Two independent counts, because either alone can be doubted. `tgtHeld` is
	// ours: every unit we sent a set-target to and have not stopped, so it is an
	// UPPER bound -- the gadget also drops a holder by itself when the target
	// dies (n%5 checkTarget) or leaves radar+los (n%15 removeUnseenTarget), and
	// we do not see those. The sampled half reads the gadget's own
	// unitRulesParam "targetID", one unit per frame with the cursor walked by
	// id, and is the lower-side check on it.
	std::set<CCircuitUnit*> tgtHeld;
	ICoreUnit::Id tgtCursor = -1;
	unsigned tgtSamp = 0;   // units probed this minute
	unsigned tgtHold = 0;   // ...of which the gadget still holds a target for
	unsigned tgtRel = 0;    // ...of which it holds none but once did (param == -1)
	bool tgtRawLogged = false;  // S7: prove the callback is not silently dead
	// apex: featureDef -> its constants, filled on first sight. See GetFeatDefInfo.
	std::vector<SFeatDefInfo> featDefInfo;
	int metalResId = -1;
	// apex: GetEnemyReachSlack's input, flattened once per frame. See its .cpp comment.
	using SReachEnemy = circuit::SReachEnemy;
	std::vector<SReachEnemy> reachCache;
	std::vector<circuit::SDGunThreat> dgunThreats;
	// apex: bounding-volume tree over reachCache, rebuilt with it. See BuildReachTree.
	using SReachNode = circuit::SReachNode;
	std::vector<SReachNode> reachNodes;
	int32_t BuildReachTree(int32_t first, int32_t count);
	float ReachNodeMinDist(int32_t ni, float px, float pz) const;
	void ReachQuery(int32_t ni, float px, float pz, float reactS, float minDist,
			float& worst, uint32_t& bestIdx, const SReachEnemy*& best);
	static float ReachIn(const SReachEnemy& e, float reactS);
	int reachCacheFrame = -1;
	int squadDiagNextLog = 0;
	int ghostPurgeNext = 0;
	std::array<int, static_cast<int>(CCircuitDef::SniperOrder::_SIZE_)> sniperOrders{};
	int sniperOrderNextLog = 0;
	int handsOffTotal = 0;
	int handsOffNextLog = 0;
	std::set<ICoreUnit::Id> handsOffIds;  // units the gadget's mark took; its mark cleared, they come back
	int handsOffBack = 0;
	// apex: the army model bridge inside the AI (ArmyNetBridge.cpp; AI option "armynet"): the dev gadget's job done
	// host-side, so it runs in a hosted multiplayer game. Writes this side's view, reads the model's orders, and
	// holds the army off the AI's own control.
	bool isArmyNet = false;  // apex: v0.5.26 is rules only (12-09); the lobby option "armynet" turns the model on
	// who serves the seat (12-02, approved): 1 model = the bot launches the packaged helper; 2 external = it waits for
	// a server the host runs; 0 off = the rules army. Any mode: no orders for 20 s and the rules army has the units
	int armyNetMode = 0;
	std::string armyNetVerDir;       // where armynet-launch.txt is looked for, kept for a relaunch
	std::string armyNetInstallDir;   // the folder this library was installed in (AIInfo.lua beside it): a package ships its launch file there
	void* armyNetHelper = nullptr;   // the launched helper's process handle (Windows)
	CArmyNetPipe* armyNetPipe = nullptr;  // the serve's channel when it named one (armynet_pipe.txt); files otherwise
	int armyNetPipeNext = 0;
	int armyNetPipeOpens = 0;
	bool armyNetPipeCheck = false;
	int armyNetPipeFileUntil = 0;   // the file is read as well until then (the answer in flight at connect)
	std::string armyNetPipeStash;   // an answer taken from a channel as it closed
	void* armyNetJob = nullptr;      // its job object: closing it (or the engine dying) ends the helper
	int armyNetLaunches = 0;
	std::string armyNetSize;         // the lobby's model size, passed as --size; empty = the package default
	bool ArmyNetSeatTaken() const;
	void ArmyNetStopHelper();
	int HostPlayer();
	void ArmyNetChat(int playerId, const char* message);
	void ArmyNetChatCmd(int playerId, const std::string& m);
	void ArmyNetAirSync();
	bool armyNetZoneLaunch = false;  // the helper's launch line has --zone
	std::string armyNetDir;
	std::set<ICoreUnit::Id> armyNetHeld;
	std::map<ICoreUnit::Id, int> armyNetNeverOrdered;  // held unit -> frame it was held, until the model's first order to it
	std::set<CCircuitDef::Id> armyNetOrderedDefs;  // types the model has ordered on this seat
	std::map<ICoreUnit::Id, int> armyNetCapOut;  // own unit past the helper's token cap -> frame last listed (its C line)
	std::map<ICoreUnit::Id, int> armyNetCapSince;  // own unit on every C line since this frame (released after 5 s)
	int armyNetCapOver = 0;      // held units in the last C line
	int armyNetCapOverKept = 0;  // units in the last C line the bridge does not hold (kept types, rules air, released)
	int armyNetAirToGround = 0;  // aircraft given a ground attack task on release, this game (must stay 0)
	int armyNetAirBack = 0;      // aircraft handed back to the air layer on release, this game
	int armyNetCapReleased = 0;  // held units handed to the rules army for the cap, this game
	std::unordered_map<ICoreUnit::Id, float> armyNetHp;            // own unit health at the last state write
	std::map<ICoreUnit::Id, ICoreUnit::Id> armyNetHitBy;  // own unit -> last attacker since then
	bool armyNetEnemyHits = false;  // --enemy-hits in armynet-launch.txt: Y lines, health enemies in our sight lost (plane 22)
	std::unordered_map<ICoreUnit::Id, float> armyNetEnemyHp;  // enemy in sight -> its health at the last state write
	int armyNetEnemyHpFrame = -1;
	bool armyNetAirAsk = false;    // --air-ask in armynet-launch.txt: the rules air asks the helper to score its candidates
	int armyNetAirAsks = 0, armyNetAirTimeouts = 0, armyNetAirNoHelper = 0;
	double armyNetAirMs = 0., armyNetAirMaxMs = 0.;
	std::vector<ICoreUnit::Id> armyNetEnemyKilled;  // died in our sight since the last state write
	int armyNetLastOrders = -1;
	int armyNetOrdersAt = -1;  // game frame the last new orders file was read: no model running, no units held
	bool armyNetParity = false;  // BARAI_ARMYNET_PARITY=1: also keep each 60th-frame state with the cached enemy rows
	int armyNetEnemyTeam = -1;  // a team of an enemy ally team, for a blip never seen
	int armyNetApplied = 0;
	int armyNetRefused = 0;  // orders that named a unit the bridge does not hold
	bool armyNetScoutAttr = false;  // AI option armynet_scout_attr (default off since 12-08): 1 = IsRoleScout keeps raiders from the army model
	bool armyNetAirRules = true;    // AI option armynet_air_rules (default on, rc5): aircraft are never held, the rules air layer owns them; 0 = the model holds them (model work)
	std::map<ICoreUnit::Id, int> armyNetReleasedUntil;  // serve --hybrid: units handed to the AI's fight logic, until frame
	// AI option armynet_movestate (Fable 12-06): hold position while the model holds a ground unit, so nothing walks or
	// chases between its orders; the def's own state back on release. 0 off, 1 reach (range above the ground field's
	// mean, from the live defs), 2 all
	int armyNetMoveMode = 0;
	float armyNetMeanRange = -1.f;
	std::set<ICoreUnit::Id> armyNetMoveHeld;
	int armyNetMsSet = 0;
	int armyNetMsRestored = 0;
	int armyNetReleased = 0;
	bool armyNetStaticDone = false;
	// apex: the economy line (Fable 11-29, roadmap 11): one sample a second, the last ARMYNET_ECO_N kept; each is
	// {frame, metal income, metal pull, energy income, energy pull, army metal put in so far}
	static constexpr int ARMYNET_ECO_N = 11;
	std::array<std::array<float, 6>, ARMYNET_ECO_N> armyNetEco{};
	int armyNetEcoCount = 0;
	int armyNetEcoAt = -1;
	float armyNetArmyDone = 0.f;                  // metal of our armed mobile units finished so far
	std::set<ICoreUnit::Id> armyNetArmyDoneIds;   // the ones counted in armyNetArmyDone
	float armyNetMinLab = -1.f;                   // our cheapest factory def's metal, for the "gantry" tag
	double armyNetEcoUs = 0.;                     // time the economy lines took, and the writes they were in
	int armyNetEcoWrites = 0;
	std::string armyNetEcoText;                   // the lines as last computed, written with every state
	// apex: the K line (Fable 11-30, the history inputs): metal totals since the start, and enemies seen to die
	float armyNetLostMob = 0.f;                   // our armed mobile units lost (finished ones)
	float armyNetLostBld = 0.f;                   // our buildings lost (finished ones)
	float armyNetKillMob = 0.f;                   // enemy mobile units seen to die (in our LOS, finished)
	float armyNetKillBld = 0.f;                   // enemy buildings seen to die
	float armyNetDmgTaken = 0.f;                  // damage our units took, as metal (damage / health x cost)
	std::vector<std::pair<int, ICoreUnit::Id>> armyNetSeenDead;  // (frame, id) of those enemies, the last 60 s
	// apex: wait mode (Fable 11-30, test games only): the read 5 frames after a state blocks, at most 2 s, until the
	// server's orders for that state are on disk, so test games keep the model in step under any load. Set by the
	// environment (BARAI_ARMYNET_WAIT=1, test runners only), never by a lobby option
	bool armyNetWait = false;
	int armyNetStateFrame = -1;     // the frame of the last state written
	int armyNetWaits = 0;           // reads that had to wait, and how long in all
	double armyNetWaitMs = 0.;
	int armyNetWaitTimeouts = 0;
	void ArmyNetWaitOrders(int stateFrame);
	void ArmyNetUnitDestroyed(CCircuitUnit* unit);
	void ArmyNetEnemyDestroyed(CEnemyInfo* enemy, int frame);
	void ArmyNetWriteEconomy(int frame, std::ostringstream& out);
	void ArmyNetUpdate(int frame);
	bool isLearnedArmy = false;  // off unless the option says 1; without the learned folder the rules army keeps the units
	struct SSkirmishAICallback* learnedCb = nullptr;
	std::string learnedModel, learnedOrt;
	std::set<ICoreUnit::Id> learnedHeld;
	std::map<int, bool> learnedDef;
	int learnedSent = 0, learnedDropped = 0;
	void LearnedArmyInit(const struct SSkirmishAICallback* sAICallback);
	void LearnedArmyEvent(int topic, const void* data);
	void LearnedArmyHold(int frame);
	bool isLearnedLib = false;
	int learnedBuild = 0;  // AI option learned_build: 1 = log the network's building choice beside the planner's
	int learnedAskUnit = -1, learnedAskDef = -1, learnedAskFrame = 0, learnedAskNext = 0;
	void LearnedBuildPoll(int frame);
	struct LearnedAdvice {
		int frame = 0, n = 0;
		int defs[8];
		float chances[8];
	};
	std::map<int, LearnedAdvice> learnedByUnit, learnedByType;
	float learnedBoost = 0.5f;  // AI option learned_boost, percent: the lean at a chance of 1
	int learnedLeanSeen = 0, learnedLeanBlind = 0;
	void ArmyNetLaunch(const std::string& verDir);
	void ArmyNetWriteStatic();
	void ArmyNetWriteDefs(std::ofstream& fh);
	void ArmyNetWriteState(int frame, bool served);
	void ArmyNetPipeTry(int frame);
	void ArmyNetBuildRows(int frame, long long shift, bool bldStep, CAllyTeam::SArmyNetRows& block);
	void ArmyNetEnemyRows(int frame, long long shift, bool bldStep, bool live, CAllyTeam::SArmyNetRows& block);
	void ArmyNetReadOrders();
public:
	std::string ArmyNetAirAsk(const std::string& ask);
private:
	void ArmyNetHold();
	void ArmyNetMoveHold(CCircuitUnit* unit);
	void ArmyNetMoveRestore(CCircuitUnit* unit);
	void ArmyNetFightHere(std::vector<CCircuitUnit*>& units);
	bool ArmyNetFocus(CCircuitUnit* unit) const;
public:
	void ArmyNetDamaged(CCircuitUnit* unit, ICoreUnit::Id attackerId);
	bool IsArmyNet() const { return isArmyNet; }
	// apex: the learned army (LearnedArmy.inc; AI option "learned_army")
	bool LearnedArmyHolds(int unitId) const { return learnedHeld.find(unitId) != learnedHeld.end(); }
	void LearnedArmySent() { ++learnedSent; }
	void LearnedArmyDropped() { ++learnedDropped; }
	const char* LearnedArmyOption(const char* key) const;
	void LearnedBuildAsk(CCircuitUnit* unit, CCircuitDef* planDef);
	float LearnedBuildBoost(CCircuitUnit* unit, CCircuitDef* def);
	int LearnedBuildMode() const { return isLearnedLib ? learnedBuild : 0; }
	float LearnedBuildMax() const { return (isLearnedLib && (learnedBuild >= 2)) ? (1.f + learnedBoost) : 1.f; }
private:
	int skirmishAIId;
	int teamId;
	int allyTeamId;
	SideType sideId;
	std::string sideName;
	std::shared_ptr<IMainJob> mergeTask;

	std::unique_ptr<COOAICallback>        callback;
	std::unique_ptr<CEngine>              engine;
	std::unique_ptr<springai::Cheats>     cheats;
	std::unique_ptr<springai::Log>        log;
	std::unique_ptr<springai::Game>       game;
	std::unique_ptr<CMap>                 map;
	std::unique_ptr<springai::Lua>        lua;
	std::unique_ptr<springai::Pathing>    pathing;
	std::unique_ptr<springai::Drawer>     drawer;
	std::unique_ptr<springai::SkirmishAI> skirmishAI;
	FILE* logFile;
	std::string logTag;
	std::string aiVersion;
	int64_t logEpochNs;   // process age when logSteady0 was taken
	std::chrono::steady_clock::time_point logSteady0;
	std::mutex logMutex;
	std::unique_ptr<springai::Team>       team;
public:
	const std::string& GetAiVersion() const { return aiVersion; }
private:

	static std::unique_ptr<CGameAttribute> gameAttribute;
	static unsigned int gaCounter;
	void CreateGameAttribute();
	void DestroyGameAttribute();
	std::shared_ptr<CScheduler> scheduler;
	std::shared_ptr<CScriptManager> scriptManager;
	std::shared_ptr<CSetupManager> setupManager;
	std::shared_ptr<CEnemyManager> enemyManager;
	std::shared_ptr<CMetalManager> metalManager;
	std::shared_ptr<CEnergyManager> energyManager;
	std::shared_ptr<CMapManager> mapManager;
	std::shared_ptr<CPathFinder> pathfinder;
	std::shared_ptr<CTerrainManager> terrainManager;
	std::shared_ptr<CBuilderManager> builderManager;
	std::shared_ptr<CFactoryManager> factoryManager;
	std::shared_ptr<CEconomyManager> economyManager;
	std::shared_ptr<CMilitaryManager> militaryManager;
	std::vector<std::shared_ptr<IModule>> modules;

	friend class CInitScript;
	CInitScript* script;  // owner
	struct SCategoryInfo {
		int air;  // over surface
		int land;  // on surface
		int water;  // under surface
		int bad;
		int good;
	} category;  // TODO: Move into GameAttribute? Or use locally

public:
	void PrepareAreaUpdate();

#ifdef DEBUG_VIS
private:
	std::shared_ptr<CDebugDrawer> debugDrawer;
public:
	std::shared_ptr<CDebugDrawer>& GetDebugDrawer() { return debugDrawer; }
#endif
};

} // namespace circuit

#endif // SRC_CIRCUIT_CIRCUIT_H_
