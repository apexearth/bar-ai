/*
 * EnemyManager.h
 *
 *  Created on: Dec 25, 2019
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_UNIT_ENEMY_ENEMYMANAGER_H_
#define SRC_CIRCUIT_UNIT_ENEMY_ENEMYMANAGER_H_

#include "unit/CoreUnit.h"
#include "unit/CircuitDef.h"
#include "unit/enemy/EnemyUnit.h"
#include "util/MaskHandler.h"

#include <limits>
#include <atomic>
#include <cstdint>

namespace terrain {
	struct SArea;
}

namespace circuit {

class CCircuitAI;
class CQuadField;

class CEnemyManager {
public:
	friend class CInitScript;

	using EnemyUnits = std::unordered_map<ICoreUnit::Id, CEnemyUnit*>;
	using EnemyFakes = std::set<CEnemyFake*>;
	struct SEnemyGroup {
		explicit SEnemyGroup(const springai::AIFloat3& p)
			: pos(p), cost(0.f), influence(0.f), vagueMetric(1.f), vel(0.f), velVec(0.f, 0.f, 0.f)
		{
			roleCosts.fill(0.f);
		}
		std::vector<ICoreUnit::Id> units;
		springai::AIFloat3 pos;
		std::array<float, CMaskHandler::GetMaxMasks()> roleCosts;
		float cost;
		float influence;  // thr_mod applied
		float vagueMetric;
		float vel;  // fastest member, elmos per second
		springai::AIFloat3 velVec;  // that member's velocity, elmos per second
	};

	CEnemyManager(CCircuitAI* circuit);
	virtual ~CEnemyManager();

	void ApplyAuthority(CCircuitAI* authority);

	CEnemyUnit* GetEnemyUnit(ICoreUnit::Id unitId) const;

	const std::set<CEnemyUnit*>& GetDyingEnemies() const { return enemyDying; }

	const std::vector<SEnemyData>& GetHostileDatas() const { return hostileDatas; }
	const std::vector<SEnemyData>& GetPeaceDatas() const { return peaceDatas; }

	void UpdateEnemyDatas(CQuadField& quadField);

	void PrepareUpdate();
	void EnqueueUpdate();
	bool IsUpdating() const { return isUpdating; }

	// apex: KMeansIteration is O(enemies * k) on a worker, k = min(32, 1+sqrt(n)),
	// and nothing measured it. Relaxed atomics: a worker writes, the main thread
	// clears; the counters feed no decision.
	std::atomic<uint64_t> perfKmeansOps{0};
	std::atomic<uint32_t> perfKmeansEnemies{0};
	std::atomic<uint32_t> perfKmeansK{0};

	bool UnitInLOS(CEnemyUnit* data);
	bool UnitInLOS(CEnemyUnit* data, CCircuitDef::Id unitDefId);
	std::pair<CEnemyUnit*, bool> RegisterEnemyUnit(ICoreUnit::Id unitId, bool isInLOS);
	CEnemyUnit* RegisterEnemyUnit(springai::Unit* e);

	CEnemyFake* RegisterEnemyFake(CCircuitDef::Id unitDefId, const springai::AIFloat3& pos, int timeout);
	void UnregisterEnemyFake(CEnemyFake* data);

	void UnregisterEnemyUnit(CEnemyUnit* data);
	void DyingEnemy(CEnemyUnit* enemy, int frame);
	void PurgeStaleGhosts(int frame, int confirmedAgeFrames, int unknownAgeFrames);
	float GetEnemyAirCostNear(const springai::AIFloat3& pos, float radius) const;
	// Metal of armed enemy mobiles near pos. GetEnemyCostAt is a unit COUNT (S28).
	float GetEnemyArmedCostNear(const springai::AIFloat3& pos, float radius);
	// Armed ground mobiles we have seen that reach pos or are within reach of it: each counts when
	// its distance is under reach plus its own threat-map range.
	float GetEnemyEngagingCostNear(const springai::AIFloat3& pos, float reach);
	float GetEnemyMaxMobileCostM() const;
	// apex: longest weapon range in a group -- danger radius depends on it.
	float GetEnemyGroupRange(int idx) const;
	int GetEnemyGroupUnitCount(int i) const;
	CCircuitDef::Id GetEnemyGroupUnitDef(int i, int k) const;  // 0 when unknown
	bool GetEnemyGroupUnitSeen(int i, int k) const;  // in LOS or radar now
	springai::AIFloat3 GetEnemyGroupUnitPos(int i, int k) const;  // last known position, -RgtVector when gone
	// apex: the registry by index, for the script's army memory; the order
	// shifts as units die, so a sweep across frames may skip or repeat one.
	int GetEnemyUnitTotal() const { return (int)enemyUpdates.size(); }
	CEnemyUnit* GetEnemyUnitAt(int idx) const {
		return ((idx >= 0) && (idx < (int)enemyUpdates.size())) ? enemyUpdates[idx] : nullptr;
	}
private:
	void DyingEnemy(CEnemyUnit* enemy);
	void DeleteEnemyUnit(CEnemyUnit* data);

public:
	float GetEnemyCost(CCircuitDef::RoleT type) const {
		return enemyInfos[type].cost;
	}
	float GetEnemyThreat(CCircuitDef::RoleT type) const {
		return enemyInfos[type].threat;
	}
	// Only enemies seen within freshFrames. GetEnemyCost never forgets anything.
	float GetEnemyCostFresh(CCircuitDef::RoleT type) const {
		return freshInfos[type].cost;
	}
	void SetFreshSeconds(float seconds);
	void AddEnemyCost(CEnemyUnit* e);
	void DelEnemyCost(CEnemyUnit* e);
	float GetMobileThreat() const { return mobileThreat; }
	float GetStaticThreat() const { return staticThreat; }
	float GetEnemyThreat() const { return mobileThreat + staticThreat; }
	bool IsAirValid() const { return GetEnemyThreat(ROLE_TYPE(AA)) <= maxAAThreat; }

	const std::vector<SEnemyGroup>& GetEnemyGroups() const { return enemyGroups; }
	const springai::AIFloat3& GetEnemyPos() const { return enemyPos; }
	// Cost-weighted centre of every known enemy STRUCTURE (a raid passing
	// through is not where they live); (-1,-1,-1) when none is known.
	springai::AIFloat3 GetEnemyStructPos() const;
	float GetEnemyStructCost() const;
	float GetEnemyStructCostAt(const springai::AIFloat3& pos, float radius) const;
	float GetMinGroupThreat() const { return enemyGroups[minThreatGroupIdx].influence; }
	float GetPreMaxGroupThreat() const { return enemyGroups[preMaxThreatGroupIdx].influence; }
	float GetMaxGroupThreat() const { return enemyGroups[maxThreatGroupIdx].influence; }
	float GetEnemyMobileCost() const { return enemyMobileCost; }

	void UpdateAreaUsers(CCircuitAI* ai);
	void SetAreaUpdated(bool value) { isAreaUpdated = value; }
	const std::unordered_set<const terrain::SArea*>& GetEnemyAreas() const { return enemyAreas; }

	void ReadConfig();
private:
	struct SEnemyInfo {
		float cost;
		float threat;
	};
	void ModCost(const CEnemyUnit* e, int sign, SEnemyInfo* infos, float& mobCost, float& mobThr);
	void ModStatic(const CEnemyUnit* e, int sign);
	void ModFresh(const CEnemyUnit* e, int sign);

	void KMeansIteration();

	struct SGroupData {
		std::vector<SEnemyGroup> enemyGroups;
		springai::AIFloat3 enemyPos;
		int minThreatGroupIdx;
		int preMaxThreatGroupIdx;
		int maxThreatGroupIdx;
	};

	void Prepare();
	std::shared_ptr<IMainJob> Update();
	void Apply();
	void SwapBuffers();
	SGroupData* GetNextGroupData() {
		return (pGroupData.load() == &groupData0) ? &groupData1 : &groupData0;
	}

	CCircuitAI* circuit;

	EnemyUnits enemyUnits;  // owner
	EnemyFakes enemyFakes;  // owner

	std::vector<CEnemyUnit*> enemyUpdates;
	std::vector<float> armedGrid;   // armed mobile metal per ARMED_CELL square, rebuilt every 15 frames
	std::vector<float> groundGrid;  // the ground share of armedGrid
	std::vector<float> groundReach; // longest threat range among them, per cell
	float groundReachMax = 0.f;
	int armedGridW = 0, armedGridH = 0;
	int armedGridFrame = -1000;
	void FillArmedGrid();
	unsigned int enemyIterator;

	int dyingFrame;
	std::set<CEnemyUnit*> enemyDying;

	// apex: the whole-registry aggregates, read many times a frame from script
	mutable int aggFrame = -1;
	mutable springai::AIFloat3 aggStructPos;
	mutable float aggStructCost = 0.f;
	mutable float aggMaxMobileCostM = 0.f;
	void FillAggregates() const;
	std::vector<SEnemyData> hostileDatas;  // immutable during threaded processing
	std::vector<SEnemyData> peaceDatas;  // immutable during threaded processing

	SGroupData groupData0, groupData1;  // Double-buffer for threading
	std::atomic<SGroupData*> pGroupData;
	std::vector<SEnemyGroup>& enemyGroups;
	springai::AIFloat3 enemyPos;
	int minThreatGroupIdx;
	int preMaxThreatGroupIdx;
	int maxThreatGroupIdx;
	bool isUpdating;

	float enemyMobileCost;
	float mobileThreat;  // thr_mod.mobile applied
	float staticThreat;  // thr_mod.static applied
	struct SInitThreatMod {
		float inMobile;
		float inStatic;
	} initThrMod;
	float maxAAThreat = 0.f;
	std::array<SEnemyInfo, CMaskHandler::GetMaxMasks()> enemyInfos;

	// Parallel bucket holding only enemies seen recently, kept consistent by the
	// same Add/Del pairs as enemyInfos via the IsFresh() flag on the unit.
	std::array<SEnemyInfo, CMaskHandler::GetMaxMasks()> freshInfos;
	float freshMobileCost = 0.f;
	float freshMobileThreat = 0.f;
	int freshFrames = 30 * 60;  // FRAMES_PER_SEC * 60, re-set in the ctor

	bool isAreaUpdated;
	std::unordered_set<const terrain::SArea*> enemyAreas;
};

} // namespace circuit

#endif // SRC_CIRCUIT_UNIT_ENEMY_ENEMYMANAGER_H_
