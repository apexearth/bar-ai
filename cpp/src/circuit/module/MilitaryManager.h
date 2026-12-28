/*
 * MilitaryManager.h
 *
 *  Created on: Sep 5, 2014
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_MODULE_MILITARYMANAGER_H_
#define SRC_CIRCUIT_MODULE_MILITARYMANAGER_H_

#include "module/TaskModule.h"
#include "setup/DefenceData.h"
#include "task/fighter/FighterTask.h"
#include "unit/CircuitDef.h"
#include "util/AvailList.h"

#include <vector>
#include <set>
#include <map>
#include <unordered_map>

namespace circuit {

class IMainJob;
class CBDefenceTask;
class CFGuardTask;
class CFortCensus;
class CAttackTask;

namespace TaskF {
	struct SFightTask {
		IFighterTask::FightType type;
		IFighterTask::FightType check;
		IFighterTask::FightType promote;
		float power;
		CCircuitUnit* vip;
	};

	static inline SFightTask Common(IFighterTask::FightType type)
	{
		SFightTask ti;
		ti.type = type;

		ti.check = type;
		ti.promote = type;
		ti.power = 0.f;
		ti.vip = nullptr;
		return ti;
	}
	static inline SFightTask Guard(CCircuitUnit* vip)
	{
		SFightTask ti;
		ti.type = IFighterTask::FightType::GUARD;
		ti.vip = vip;
		return ti;
	}
	static inline SFightTask Defend(IFighterTask::FightType promote, float power)
	{
		SFightTask ti;
		ti.type = IFighterTask::FightType::DEFEND;
		ti.check = IFighterTask::FightType::_SIZE_;  // NONE
		ti.promote = promote;
		ti.power = power;
		return ti;
	}
	static inline SFightTask Defend(IFighterTask::FightType check, IFighterTask::FightType promote, float power)
	{
		SFightTask ti;
		ti.type = IFighterTask::FightType::DEFEND;
		ti.check = check;
		ti.promote = promote;
		ti.power = power;
		return ti;
	}
} // namespace TaskF

class CMilitaryManager: public ITaskModule {
public:
	friend class CMilitaryScript;

	using BuildVector = std::vector<std::pair<CCircuitDef*, int>>;  // cdef: frame
	using SuperInfos = std::vector<std::pair<CCircuitDef*, float>>;  // cdef: weight
	struct SSideInfo {
		std::vector<CCircuitDef*> landDefenders;
		std::vector<CCircuitDef*> waterDefenders;
		BuildVector baseDefence;

		std::vector<CCircuitDef*> wallDefs;  // land and water
		std::vector<CCircuitDef*> chokeDefs;  // land and water
		CCircuitDef* defaultPorc;

		SuperInfos superInfos;
	};

	CMilitaryManager(CCircuitAI* circuit);
	virtual ~CMilitaryManager();

	void InitHandlers();
private:
	void ReadConfig();
	void InitEconomyScores(const std::vector<CCircuitDef*>&& builders);
	void Init();

public:
	virtual int UnitCreated(CCircuitUnit* unit, CCircuitUnit* builder) override;
	virtual int UnitFinished(CCircuitUnit* unit) override;
	virtual int UnitIdle(CCircuitUnit* unit) override;
	virtual int UnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker) override;
	virtual int UnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker) override;

	const std::set<IFighterTask*>& GetTasks(IFighterTask::FightType type) const {
		return fightTasks[static_cast<IFighterTask::FT>(type)];
	}

	// apex: the strongest live squad of this type that takes the unit; scans the owning task
	// list, since a fightTasks set may hold a freed task
	IFighterTask* BestSquadToJoin(IFighterTask::FightType type, CCircuitUnit* unit, const IUnitTask* self) const;

	// apex_gather: the join window's gate (read each second) and its counts, `apex: joinwin-stat` a minute
	bool IsJoinGate(bool stockTask) const { return stockTask ? joinGate : ownJoinGate; }  // apex_our_air: air tasks read their own
	enum JoinEv { JW_COMMIT, JW_REOPEN, JW_REFUSED, JW_LATE, JW_ADMIT, JW_N };
	void NoteJoin(IFighterTask::FightType ft, JoinEv e, int n = 1);
	void NoteJoinScript(int ft, int e, int n) {  // a task-less launch the script holds (flights, intercepts)
		if ((e >= 0) && (e < JW_N)) { NoteJoin(static_cast<IFighterTask::FightType>(ft), static_cast<JoinEv>(e), n); }
	}
	virtual void NoteJoinRefused(IUnitTask* task) override;
	virtual IUnitTask* JoinFallback(CCircuitUnit* unit) override;
private:
	void JoinStatTick();
	bool joinGate = false;
	bool ownJoinGate = false;
	int joinLogAt = 0;
	int joinStat[static_cast<int>(IFighterTask::FightType::_SIZE_)][JW_N] = {};
public:

	IFighterTask* Enqueue(const TaskF::SFightTask& ti);
	virtual CRetreatTask* EnqueueRetreat() override;
	// apex: their fortifications and our siege goal; created on first use (unit/enemy/FortCensus.cpp)
	CFortCensus* GetFortCensus();
private:
	virtual void DequeueTask(IUnitTask* task, bool done = false) override;

public:
	void MarkGuardUnit(CCircuitUnit* vip, CFGuardTask* task) {
		guardTasks[vip] = task;
	}

	// Bomb-target memory: last frame any bomb task committed to this enemy.
	// CBombTask::FindTarget discounts recently-committed targets so waves
	// spread instead of every squad re-electing the same argmax winner.
	void NoteBombTarget(int enemyId, int frame) {
		bombTargetFrame[enemyId] = frame;
	}
	int LastBombFrame(int enemyId) const {
		auto it = bombTargetFrame.find(enemyId);
		return (it == bombTargetFrame.end()) ? -1 : it->second;
	}

	void MakeDefence(const springai::AIFloat3& pos);
	void MakeDefence(int cluster);
	void MakeDefence(int cluster, const springai::AIFloat3& pos);
	bool AskJoinFight(const springai::AIFloat3& at, float travelS, float allyPow, float foePow, float ownPow, int leaderId);
	void DefaultMakeDefence(int cluster, const springai::AIFloat3& pos);
	// Sensors only, without any of DefaultMakeDefence's tower placement. The
	// script's AiMakeDefence returns early on clusters it declines to porc, and
	// the sensor block lives at the end of DefaultMakeDefence, so those clusters
	// used to get no radar either.
	void DefaultMakeSensors(int cluster, const springai::AIFloat3& pos);
	void MarkPorc(CCircuitUnit* unit, int defPointId);
	void UnmarkPorc(CCircuitUnit* unit);
	void AbortDefence(const CBDefenceTask* task, int defPointId);
	bool HasDefence(int cluster);
	void ProcessHubDefence(CBDefenceTask* task);
	springai::AIFloat3 GetScoutPosition(CCircuitUnit* unit);
	void ClearScoutPosition(IUnitTask* task);
	bool GetGuardAnchor(springai::AIFloat3& outPos) const;
	// Per-pool anchor. `assigned` is parallel to CCircuitAI::GetHotSpots() and
	// holds the power already sent to each spot this pass, so a spot that is
	// covered stops attracting the next pool; the chosen index comes back in
	// outSpot for the caller to add to.
	bool GetGuardAnchor(const springai::AIFloat3& from, const std::vector<float>& assigned,
			springai::AIFloat3& outPos, int& outSpot) const;
	void FillFrontPos(CCircuitUnit* unit, F3Vec& outPositions, float power = -1.f);
	// apex_shell_answer: whoever is shooting our structures is the defenders' business (his 11-07)
	void NoteStructFire(CCircuitUnit* unit, CEnemyInfo* attacker, int weaponId, const springai::AIFloat3& dir);
	bool IsSheller(int enemyId) const;
	bool ShellPointNear(const springai::AIFloat3& from, springai::AIFloat3& outPos) const;
	bool ShellAnswerOn();
	void NoteShellAnswer(bool seen) { ++(seen ? shellHitSeen : shellHitBlind); }
	// the live shell points for the script's air look (looks.as LOOK_SHELL): position and the dearest structure hit from it
	int GetShellPointCount() const { return (int)shellPoints.size(); }
	springai::AIFloat3 GetShellPointAt(int i) const;
	float GetShellPointStake(int i) const;
	bool GetShellPointSeen(int i) const { return (i >= 0) && (i < (int)shellPoints.size()) && shellPoints[i].seen; }
	void FillDefencePos(CCircuitUnit* unit, F3Vec& outPositions);
	springai::AIFloat3 GetDefenceStand();
	void FillAttackSafePos(CCircuitUnit* unit, F3Vec& outPositions);
	void FillStaticSafePos(CCircuitUnit* unit, F3Vec& outPositions);
	void FillSafePos(CCircuitUnit* unit, F3Vec& outPositions);
	CCircuitUnit* GetClosestLeader(const std::vector<IFighterTask::FightType>& types, const springai::AIFloat3& position);

	IFighterTask* GetGuardTask(CCircuitUnit* unit) const;

	const std::set<CCircuitUnit*>& GetRoleUnits(CCircuitDef::RoleT type) const {
		return roleInfos[type].units;
	}
	float GetRoleCost(CCircuitDef::RoleT type) const { return roleInfos[type].cost; }
	void AddResponse(CCircuitUnit* unit);
	void DelResponse(CCircuitUnit* unit);
	float GetArmyCost() const { return armyCost; }
	float RoleProbability(const CCircuitDef* cdef) const;
	bool IsNeedBigGun(const CCircuitDef* cdef) const;
	springai::AIFloat3 GetBigGunPos(CCircuitDef* bigDef) const;
	void DiceBigGun();
	float ClampMobileCostRatio() const;
	void UpdateDefenceTasks();
	// apex: how often a defend pool is re-aimed at a DIFFERENT hotspot, and how
	// many of those switches were won by a margin too small to be a decision.
	float GuardSpotScore(const springai::AIFloat3& from, int idx) const;
	unsigned guardFlips = 0;
	unsigned guardPicks = 0;   // the DENOMINATOR: a zero flip count means nothing without it
	unsigned guardFlipsMarginal = 0;
	float guardFlipDist = 0.f;
	int guardFlipLogAt = 0;
	int mergeLogAt = 0;
	std::vector<std::pair<springai::AIFloat3, float>> supportSpots;
	std::vector<std::pair<springai::AIFloat3, float>> unlockSpots;  // a counter of theirs and what killing it opens up (unlock.as)
	// 0 = off-cadence, 1 = IsMergeSafe refused, 2 = dispatched pool
	unsigned mergeSkip[3] = {0, 0, 0};
	unsigned mergeRan = 0;
	int guardSumLogAt = 0;
	void UpdateDefence();
	void MakeBaseDefence(const springai::AIFloat3& pos);

	void AddSensorDefs(const std::set<CCircuitDef*>& buildDefs);  // add available sensor defs
	void RemoveSensorDefs(const std::set<CCircuitDef*>& buildDefs);

	const SSideInfo& GetSideInfo() const;
	const std::vector<SSideInfo>& GetSideInfos() const { return sideInfos; }

	CCircuitDef* GetBigGunDef() const { return bigGunDef; }
	CCircuitDef* GetDefaultPorc() const { return GetSideInfo().defaultPorc; }
	CCircuitDef* GetLowSonar(const CCircuitUnit* builder = nullptr) const;

	void SetBaseDefRange(float range) { defence->SetBaseRange(range); }
	float GetBaseDefRange() const { return defence->GetBaseRange(); }
	// Mex spots our builders asked the army to clear, with the metal each is worth.
	void ClearSupportSpots() { supportSpots.clear(); }
	void AddSupportSpot(const springai::AIFloat3& pos, float worth) { supportSpots.emplace_back(pos, worth); }
	const std::vector<std::pair<springai::AIFloat3, float>>& GetSupportSpots() const { return supportSpots; }
	void ClearUnlockSpots() { unlockSpots.clear(); }
	void AddUnlockSpot(const springai::AIFloat3& pos, float worth) { unlockSpots.emplace_back(pos, worth); }
	const std::vector<std::pair<springai::AIFloat3, float>>& GetUnlockSpots() const { return unlockSpots; }
	// apex: the TEAM PUSH -- the breach the allied team masses at, and whether
	// its gathered power has called the go. Set by the script each tick.
	void SetFocus(const springai::AIFloat3& pos, float radius, float teamPower, bool go, int until);
	bool IsFocus(int frame) const { return frame < focusUntil; }
	// apex_gather: the push's join window shuts at its GO -- a squad launched after it is not in the push,
	// is not credited with the team's power and picks its own fight
	bool InFocusPush(const IFighterTask* t) const;
	bool IsFocusFor(int frame, const IFighterTask* t) const { return IsFocus(frame) && InFocusPush(t); }
	const springai::AIFloat3& GetFocusPos() const { return focusPos; }
	float GetFocusR() const { return focusR; }
	float GetFocusPow() const { return focusPow; }
	bool IsFocusGo() const { return focusGo; }
	// apex: the team's home centroid -- every AI's squads stage on the one line from
	// the focus toward it, so a team masses as one army, not one clump per seat
	void SetFocusHome(const springai::AIFloat3& pos) { focusHome = pos; }
	const springai::AIFloat3& GetFocusHome() const { return focusHome; }
	// apex: the odds and mass heads (script military/nnmassodds.as) post their
	// multipliers on the team board; read every UpdateDefenceTasks.
	static constexpr int BOARD_ODDS = 1400, BOARD_MASS = 1500, BOARD_MIL_ACK = 1600, BOARD_FLANK = 1700;
	float GetOddsMul() const { return oddsMul; }
	float GetMassMul() const { return massMul; }
	float GetFlankMul() const { return flankMul; }  // weight on a side approach's gain; 1 = the rule
	// apex: the army heads (script military/nnarmy.as), 1 = the rule. The army slots are published
	// here for the heads' features: ground attack squads, the main army's power, their spread.
	static constexpr int BOARD_SPLIT = 1800, BOARD_COMMIT = 1900, BOARD_STAGE = 2500, BOARD_RETREAT = 2600;
	static constexpr int BOARD_ARMY_N = 2700, BOARD_ARMY_MAIN = 2800, BOARD_ARMY_SPREAD = 2900, BOARD_ARMY_SW = 3000;
	float GetSplitMul() const { return splitMul; }
	float GetCommitMul() const { return commitMul; }
	float GetStageMul() const { return stageMul; }
	float GetRetreatMul() const { return retreatMul; }
	// the strongest ground attack squad: every other one walks to it and fights its target
	CAttackTask* GetMainArmy();
	enum ArmyEv { AE_WALK, AE_SHARE, AE_STAGE, AE_GO, AE_MERGE, AE_SWITCH, AE_N };
	void NoteArmy(ArmyEv e) { ++armyEv[e]; }
	float GetAttackPower() const {
		float p = 0.f;
		for (IFighterTask* t : GetTasks(IFighterTask::FightType::ATTACK)) {
			p += t->GetAttackPower();
		}
		return p;
	}
	float GetAttackPowerNear(const springai::AIFloat3& pos, float radius) const;
	float GetSquadPowerNear(const springai::AIFloat3& pos, float radius) const;  // attack + defend squads
	// raid, attack and defend groups but one, plus every allied armed mobile: the army that fights beside a raid
	float GetRaidSidePowerAt(const springai::AIFloat3& pos, float radius, const IFighterTask* skip);
	float GetSidePowerAt(const springai::AIFloat3& pos, float radius);  // ours + allies', memoised a second
	float GetGatheredPower() const;
	// apex: the attack threat modifier at runtime (quota.thr_mod.attack), so a plan can raise aggression for a strike
	void SetAttackMod(float lo, float hi);
	float GetAttackModMin() const { return attackMod.min; }
	float GetEnemyInflNear(const springai::AIFloat3& pos, float radius) const;
	// apex: where a long gun holds its ring waiting for someone to see its target
	void NoteSpotWanted(const springai::AIFloat3& pos, int frame);
	int GetSpotWantedCount();
	springai::AIFloat3 GetSpotWantedAt(int i) const;
private:
	std::vector<std::pair<springai::AIFloat3, int>> spotWanted;
	struct SSideMemo { springai::AIFloat3 pos; float radius; float power; int frame; };
	std::vector<SSideMemo> sideMemo;
	std::vector<SSideMemo> ownStructMemo;
public:
	float GetOwnStructCostAt(const springai::AIFloat3& pos, float radius);  // our finished buildings' metal, memoised a second
private:
public:
	springai::AIFloat3 focusPos;
	float focusR = 0.f;
	float focusPow = 0.f;
	bool focusGo = false;
	int focusUntil = -1;
	int focusGoFrame = -1;
	springai::AIFloat3 focusHome = -RgtVector;
	float oddsMul = 1.f;
	float massMul = 1.f;
	float flankMul = 1.f;
	float splitMul = 1.f;
	float commitMul = 1.f;
	float stageMul = 1.f;
	float retreatMul = 1.f;
	CAttackTask* mainArmy = nullptr;
	int mainArmyFrame = -1;
	unsigned armyEv[AE_N] = {0};
	unsigned armySwSeen = 0;
	int armyLogAt = 0;
	void UpdateArmyBoard();
	static constexpr int HOME_CLAIM_STALE = 300;  // frames: a claim not renewed in 10 s has lapsed
	struct SHomeClaim { const void* task; float power; float rank; int frame; };
	std::map<int, std::vector<SHomeClaim>> homeClaims;  // enemy group key (its lowest unit id) -> claims
	// Shared cadence and counters for ISquadTask's merge census. They live on
	// the manager because the tasks they measure are created and destroyed
	// constantly, and the question is about the fleet, not one squad.
	int GetMergeLogAt() const { return mergeLogAt; }
	void SetMergeLogAt(int f) { mergeLogAt = f; }
	void NoteMergeSkip(int which) { ++mergeSkip[which]; }
	void NoteMergeRan() { ++mergeRan; }
	unsigned GetMergeSkip(int which) const { return mergeSkip[which]; }
	unsigned GetMergeRan() const { return mergeRan; }
	float GetCommDefRadBegin() const { return defence->GetCommRadBegin(); }
	float GetCommDefRad(float baseDist) const { return defence->GetCommRad(baseDist); }
	unsigned int GetGuardTaskNum() const { return defence->GetGuardTaskNum(); }
	unsigned int ReleaseHoldPools();
	float PoolLeaveBar(float mul);
	int waitLogAt = 0;
	unsigned int HoldPools();
	unsigned int LaunchPools();
	float HoldPoolsUpTo(float needM);
	// apex: RECALL ONLY WHAT HOME NEEDS (his 10-12). An attack squad that turns for a threat to our base
	// claims its power against that enemy group; a squad ranked after the claimants (rank: T3 last, then
	// distance to the threat) treats the group as covered once home plus their claims meet it.
	float HomeCoveredBefore(int key, const void* task, float rank, int frame);
	void HomeClaim(int key, const void* task, float power, float rank, int frame);
	void HomeRelease(const void* task);
	unsigned int GetGuardsNum() const { return defence->GetGuardsNum(); }
	int GetGuardFrame() const { return defence->GetGuardFrame(); }

	void AddPointOfInterest(CEnemyInfo* enemy) { PointOfInterest(enemy, +3, -1); }
	void DelPointOfInterest(CEnemyInfo* enemy) { PointOfInterest(enemy, -3, +1); }

	// TODO: Create CMilitaryManager::CTargetManager and move all FindTarget variations there.
	//       CMilitaryManager must be responsible for target selection.
	CEnemyInfo* FindBCombatTarget(CCircuitUnit* unit, const springai::AIFloat3& pos,
								  float powerMod, bool isTest);

	float GetRangeUnitCountCompensatorScale();

	// apex: super-weapon target de-confliction. CSuperTask::CanAssignTo returns
	// false unconditionally, so every silo owns a separate task and every task
	// runs the same deterministic selection over the same enemy groups -- N silos
	// answer identically and fire N warheads into one crater, and a single silo
	// re-fires the same spot every reload. A warhead is 1000 metal and 125,000
	// energy, so that is the expensive part of owning a silo, not the silo.
	// Kept here rather than on the task because it must be shared BETWEEN tasks.
	void NoteSuperTarget(const springai::AIFloat3& pos, int frame);
	bool IsRecentSuperTarget(const springai::AIFloat3& pos, float sqRadius, int frame) const;
	bool HasRecentShot(const springai::AIFloat3& pos, float sqRadius, int frame) const;

	// The one place that decides whether a commander should be cloaked.
	bool IsCommCloakWanted(CCircuitUnit* unit) const;
	// Consecutive stalling reads, updated by UpdateCommCloak -- the cloak
	// decision needs a SUSTAINED stall, not the boundary flicker of an
	// economy running used==produced (measured 23 flips in 2 minutes).
	int commCloakStallTicks = 0;
	// The script's "comship" team value is fresh: the base is going down.
	bool IsCommShip() const;
	int commShipStallTicks = 0;
	bool commShipCloak = false;
	bool commHoldFire = false;

	// apex_birth_defend: a fighter given a task while armed enemies engage where it stands fights there.
	virtual IUnitTask* MakeTask(CCircuitUnit* unit) override;
	float BirthReach(const CCircuitDef* cdef) const;
	bool IsBirthDefender(CCircuitUnit* unit) const;
	// Metal standing at the structure of ours nearest `unit` within its reach: armed statics there plus
	// what the factories there finish within arriveS. -1 when it stands beside nothing of ours.
	float AssetHold(CCircuitUnit* unit, float arriveS, springai::AIFloat3& at);
	void NoteBirthPulled(bool retreat) { ++(retreat ? birthStat.pulledRet : birthStat.pulled); }
	void NoteBirthReleased(int n) { birthStat.released += n; }
	// 0 a withdraw order skipped, 1 a consolidation skipped, 2 one redirected to the asset, 3 a raid answer skipped
	void NoteBirthScript(int kind);
	// apex_stock_army: our army by the task holding it, and the script orders dropped since the last call
	std::string StockArmyStat();

private:
	std::unordered_map<int, int> shellerUntil;   // enemy -> frame its mark lapses
	struct SShellPoint { springai::AIFloat3 pos; int until; float stake; bool seen; };
	std::vector<SShellPoint> shellPoints;                   // where unseen fire on our structures came from
	bool shellAnswer = false;
	int shellReadFrame = -1;
	int shellFireSeen = 0, shellFireBlind = 0, shellHitSeen = 0, shellHitBlind = 0, shellLogFrame = 0;

	virtual IUnitTask* DefaultMakeTask(CCircuitUnit* unit) override;
	IUnitTask* BirthDefendTask(CCircuitUnit* unit);
	void LogBirthStat();
	// apex_dodge (his 11-06: "dodges shots while fighting"): a fighting ground unit inside the reach of a seen
	// enemy whose shot it can outrun sidesteps across the line of fire, then resumes its orders.
	void DodgeUpdate();
	struct SDodge {
		int nextFrame = 0;
		float side = 1.f;
	};
	std::unordered_map<int, SDodge> dodgeState;
	struct SDodgeStat {
		int passes = 0, units = 0, inReach = 0, dodgeable = 0, ordered = 0, nextLog = 0, slowTurn = 0, jinks = 0, outOfRange = 0;
	} dodgeStat;
	struct SBirthStat {
		int born = 0, retask = 0, joined = 0, created = 0, released = 0, hopeless = 0;
		int pulled = 0, pulledRet = 0, wdSkip = 0, consSkip = 0, consRedir = 0, ansSkip = 0;
	} birthStat;
	std::set<int> birthElected;
	struct SAsset {
		springai::AIFloat3 pos;
		float gunM;
		float prodMps;
		bool factory;
	};
	std::vector<SAsset> assets;
	int assetsFrame = -1;

	void UpdateCommCloak();
	void UpdateCommShipCloak();
	void UpdateCommHoldFire();
	void Watchdog();

	void AddArmyCost(CCircuitUnit* unit);
	void DelArmyCost(CCircuitUnit* unit);
	void PointOfInterest(CEnemyInfo* enemy, int start, int step);
	springai::AIFloat3 GetFrontierPos(const springai::AIFloat3& basePos);

	struct SSuperShot {
		springai::AIFloat3 pos;
		int frame;
	};
	std::vector<SSuperShot> superShots;
	bool IsStrongpoint(const springai::AIFloat3& pos) const;
	CDefenceData::SDefPoint* FindClosestDefPoint(const springai::AIFloat3& pos);
	CDefenceData::SDefPoint* FindClosestDefPoint(int cluster, const springai::AIFloat3& pos,
			std::function<bool (const CDefenceData::SDefPoint&)> predicate = nullptr);
	void MakeSensors(const springai::AIFloat3& backPos, float maxCost, float radiusMod, bool isWater);

	Handlers2 createdHandler;
	Handlers1 finishedHandler;
	Handlers1 idleHandler;
	EHandlers damagedHandler;
	EHandlers destroyedHandler;

	std::vector<std::set<IFighterTask*>> fightTasks;

	CDefenceData* defence;
	unsigned int defenceIdx;
	int splitFrame = 0;                  // cooldown for the breach split; see UpdateDefenceTasks
	int dispatchLogFrame = 0;            // see DispatchRaids
	// Last seen position per enemy, for a velocity the engine does not give
	// on radar-only contacts (GetVel reads zero there). See DispatchRaids.
	struct STrack {
		springai::AIFloat3 pos;
		int frame;
	};
	std::map<int, STrack> raidTrack;   // key: ICoreUnit::Id
	struct SGuardPost {
		springai::AIFloat3 pos;
		float reach;
	};
	std::map<int, SGuardPost> guardPosts;   // key: ICoreUnit::Id, see SetGuardPost
	std::map<CCircuitUnit*, int> porcToPoint;  // unit: defPointId

	// Every FINISHED static defence we own, whoever placed it: the FENCE
	// attribute handlers below fire for build_chain porcupine, DefaultMakeDefence
	// and script-enqueued towers alike. Positions are cached rather than read per
	// query because these units never move.
	std::map<CCircuitUnit*, springai::AIFloat3> fencePos;
	std::map<int, int> bombTargetFrame;  // enemyId: last bomb-commit frame
	springai::AIFloat3 defStand;
	int defStandFrame;

	struct SScoutPoint {
		int spotNum;  // last used spot number in cluster
		int scouted;  // times this point was scouted
		int score;
		int enemyNum;
		IUnitTask* task;
	};
	std::vector<SScoutPoint> scoutPoints;  // list of clusters, index = custerId
	std::map<IUnitTask*, int> scoutTasks;  // task: clusterId
	bool isEnemyFound;

	struct SRoleInfo {
		float cost;
		float maxPerc;
		float factor;
		std::set<CCircuitUnit*> units;
		struct SVsInfo {
			SVsInfo(CCircuitDef::RoleT t, float r, float i) : role(t), ratio(r), importance(i) {}
			CCircuitDef::RoleT role;
			float ratio;
			float importance;
		};
		std::vector<SVsInfo> vs;
	};
	std::vector<SRoleInfo> roleInfos;

	std::set<CCircuitUnit*> stockpilers;
	std::set<CCircuitUnit*> army;
	float armyCost;

	std::map<CCircuitUnit*, CFGuardTask*> guardTasks;

	struct SRaidQuota {
		float min;
		float avg;
	} raid;
	unsigned int maxScouts = 0;
	float minAttackers = 0.f;
public:
	float GetMinAttackers() const { return minAttackers; }  // trial: squad_hold
private:
	struct SThreatQuota {
		float min;
		float len;
	} attackMod, defenceMod;

	struct SThreatRangeScaling {
		int enemyCountPerEnemyTeamToStartScaling = 0;
		int enemyCountPerEnemyTeamToEndScaling = 1;
		float endScaleValue = 1.f;
		float scale = 1.f;  // cache per frame
		int frame = -1;
	} threatRangeScaling;

	unsigned int preventCount = 0;
	float amountFactor = 0.f;
	CCircuitDef* bigGunDef;

	std::vector<SSideInfo> sideInfos;

	struct SSensorExt {
		float radius;
	};
	CAvailList<SSensorExt> radarDefs, sonarDefs;

	std::shared_ptr<IMainJob> defend;
	std::vector<std::pair<springai::AIFloat3, BuildVector>> buildDefence;  // pos: defences

	std::shared_ptr<CFortCensus> fortCensus;
};

} // namespace circuit

#endif // SRC_CIRCUIT_MODULE_MILITARYMANAGER_H_
