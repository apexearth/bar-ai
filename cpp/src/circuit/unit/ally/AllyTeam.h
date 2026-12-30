/*
 * AllyTeam.h
 *
 *  Created on: Apr 7, 2015
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_SETUP_ALLYTEAM_H_
#define SRC_CIRCUIT_SETUP_ALLYTEAM_H_

#include "unit/enemy/EnemyManager.h"
#include "util/math/QuadField.h"
#include "util/math/Region.h"

#include <memory>
#include <map>
#include <vector>
#include <unordered_set>
#include <unordered_map>
#include <string>
#include <cstdint>

namespace springai {
	class AIFloat3;
	class Unit;
}

namespace terrain {
	struct SArea;
}

namespace circuit {

class CCircuitAI;
class CAllyUnit;
class CMapManager;
class CMetalManager;
class CEnergyManager;
class CEnergyGrid;
class CDefenceData;
class CPathFinder;
class CFactoryData;

// apex: the enemy reach envelope (CCircuitAI::GetEnemyReachSlack). Kept per ally
// team as well: every allied AI sees the same enemies, and each was rebuilding it.
struct SReachEnemy {
	float x, z, reach, speed, shell;
	uint32_t idx;  // position in the unsorted cache: keeps the tie-break exact
};
// An enemy carrying a D-gun-type weapon, collected with the reach cache. By def
// id: CCircuitDef pointers belong to one AI.
struct SDGunThreat {
	float x, z;
	int defId;
};
struct SReachNode {
	float minx, minz, maxx, maxz;
	float maxReach, maxSpeed;  // envelope bound for everything below
	int32_t first, count;      // count > 0: leaf range; count == 0: inner node
	int32_t right;             // inner: right child; the left child is self + 1
};

class CAllyTeam {
public:
	using Id = int;
	using AllyUnits = std::map<ICoreUnit::Id, CAllyUnit*>;
	using TeamIds = std::unordered_set<Id>;
	struct SClusterTeam {
		SClusterTeam(int tid, unsigned cnt = 0) : teamId(tid), count(cnt) {}
		int teamId;  // cluster leader
		unsigned count;  // number of commanders
	};
	struct SAreaTeam {
		SAreaTeam(int tid) : teamId(tid) {}
		int teamId;  // area leader
	};

public:
	CAllyTeam(const TeamIds& tids, const utils::CRegion& sb);
	~CAllyTeam();

	int GetSize() const { return teamIds.size(); }
	int GetAliveSize() const { return GetSize() - resignSize; }
	const TeamIds& GetTeamIds() const { return teamIds; }
	const Id GetLeaderId() const;
	const CCircuitAI* GetLeader() const { return circuit; }
	const utils::CRegion& GetStartBox() const { return startBox; }

	void Init(CCircuitAI* circuit, float decloakRadius);
	void NonDefaultThreats(std::set<CCircuitDef::RoleT>&& modRoles, CCircuitAI* ai);
	void InitThreatRanges(CCircuitAI* ai);
	void Release();

	void ForceUpdateFriendlyUnits();
	void UpdateFriendlyUnits();
	CAllyUnit* GetFriendlyUnit(ICoreUnit::Id unitId) const;
	const AllyUnits& GetFriendlyUnits() const { return friendlyUnits; }
	// apex: bumped on every refresh pass; a merge over the friendlies at the same version is a no-op
	int GetFriendlyVersion() const { return friendlyVersion; }

	const std::set<CEnemyUnit*>& GetDyingEnemies() const { return enemyManager->GetDyingEnemies(); }
	void DyingEnemy(CEnemyUnit* enemy, int frame) { enemyManager->DyingEnemy(enemy, frame); }
	bool EnemyInLOS(CEnemyUnit* data, CCircuitAI* ai);
	std::pair<CEnemyUnit*, bool> RegisterEnemyUnit(ICoreUnit::Id unitId, bool isInLOS, CCircuitAI* ai);
	CEnemyUnit* RegisterEnemyUnit(springai::Unit* e, CCircuitAI* ai);
	void UnregisterEnemyUnit(CEnemyUnit* data, CCircuitAI* ai);

	void RegisterEnemyFake(CCircuitDef::Id unitDefId, const springai::AIFloat3& pos, int timeout);
	void UnregisterEnemyFake(CEnemyFake* data);

	void EnemyEnterLOS(CEnemyUnit* enemy, CCircuitAI* ai);
	void EnemyLeaveLOS(CEnemyUnit* enemy, CCircuitAI* ai);
	void EnemyEnterRadar(CEnemyUnit* enemy, CCircuitAI* ai);
	void EnemyLeaveRadar(CEnemyUnit* enemy, CCircuitAI* ai);
	void EnemyDestroyed(CEnemyUnit* enemy, CCircuitAI* ai);

	void UpdateInLOS(CEnemyUnit* data, CCircuitDef::Id unitDefId);

	void Update(CCircuitAI* ai);

	// apex: the ThreatMap/InfluenceMap/EnemyManager rebuild is per ALLY TEAM,
	// not per AI -- only the leader enqueues it -- so only the leader may log
	// and clear the counters, or seven AIs print zeros over the eighth.
	void LogMapPerf(CCircuitAI* ai);
	void EnqueueUpdate();

	// apex: the army-model state rows of the ally team, read from the engine once per write frame by the first of our
	// bridge seats to write that frame and reused by the others (one writer per ally team, Fable L14/L23)
	struct SArmyNetMobile {
		size_t row;
		size_t prefix;  // the row up to its command fields
		int team;
		float vx, vz;  // raw velocity, elmos a frame
	};
	struct SArmyNetRows {
		int frame = -1;
		std::vector<std::string> rows;  // ally rows, then enemy rows from enemyStart, up to count (the rest are kept for reuse)
		size_t count = 0;
		size_t enemyStart = 0;
		std::unordered_map<int, SArmyNetMobile> mobile;
		std::unordered_map<int, std::pair<int, float>> hp;  // ally unit -> (team, health) at the write
		std::map<int, int> foeTeam;  // enemy -> its team when last in sight (out of sight the engine says -1)
		int zeroPos = 0;  // enemies the callback gave no position this game minute: their cached position stood in
		int zeroPrev = 0;  // the same over the last full minute (logged)
		int zeroMin = -1;
	};
	SArmyNetRows armyNetRows;

	CEnemyUnit* GetEnemyOrFakeIn(const springai::AIFloat3& startPos, const springai::AIFloat3& dir, float length,
			const springai::AIFloat3& enemyPos, float radius, const std::set<CCircuitDef::Id>& unitDefIds);

	const std::shared_ptr<CMapManager>&    GetMapManager()    const { return mapManager; }
	const std::shared_ptr<CEnemyManager>&  GetEnemyManager()  const { return enemyManager; }
	const std::shared_ptr<CMetalManager>&  GetMetalManager()  const { return metalManager; }
	const std::shared_ptr<CEnergyManager>& GetEnergyManager() const { return energyManager; }
	const std::shared_ptr<CEnergyGrid>&    GetEnergyGrid()    const { return energyGrid; }
	const std::shared_ptr<CDefenceData>&   GetDefenceData()   const { return defence; }
	const std::shared_ptr<CPathFinder>&    GetPathfinder()    const { return pathfinder; }
	const std::shared_ptr<CFactoryData>&   GetFactoryData()   const { return factoryData; }

	void OccupyCluster(int clusterId, int teamId);
	std::vector<std::vector<float>> startWalk;  // apex: the walk from each metal spot, for the start picks
	std::vector<springai::AIFloat3> startPicks;  // apex: starts our seats have chosen, in pick order
	SClusterTeam GetClusterTeam(int clusterId);
	void OccupyArea(terrain::SArea* area, int teamId);
	SAreaTeam GetAreaTeam(terrain::SArea* area);
	void ResetStartOnce();

	CCircuitAI* GetAuthority() const { return circuit; }
	void SetAuthority(CCircuitAI* authority);
	int reachFrame = -1;
	std::vector<SReachEnemy> reachCache;
	std::vector<SReachNode> reachNodes;
	std::vector<SDGunThreat> dgunThreats;

	// apex: the fort (census key) each ally is sieging, so two allies do not siege one fort
	void ClaimSiege(int key, int teamId) { ReleaseSiege(teamId); siegeClaims[key] = teamId; }
	void ReleaseSiege(int teamId) {
		for (auto it = siegeClaims.begin(); it != siegeClaims.end();) {
			it = (it->second == teamId) ? siegeClaims.erase(it) : std::next(it);
		}
	}
	int SiegeClaimant(int key) const {
		auto it = siegeClaims.find(key);
		return (it != siegeClaims.end()) ? it->second : -1;
	}
private:
	std::map<int, int> siegeClaims;

	void DelegateAuthority();
	void ApplyAuthority(CCircuitAI* newOwner);

	CCircuitAI* circuit;  // authority
	// apex: friendly-list rebuild cost -- a delete+new of every ally unit
	// plus an engine call per unit, demanded from task updates up to once
	// a frame; counted here because no other timer can see it.
	uint64_t perfFrUs = 0;
	unsigned perfFrCalls = 0;
	int perfFrNextLog = 0;
	unsigned perfFrAdd = 0;
	unsigned perfFrDel = 0;
	std::vector<int> friendlyIds;  // scratch for the diff, capacity kept
	std::shared_ptr<IMainJob> releaseTask;
	TeamIds teamIds;
	utils::CRegion startBox;

	int initCount;
	int resignSize;
	int lastUpdate;
	int friendlyVersion = 0;
	AllyUnits friendlyUnits;  // owner
	CQuadField quadField;

	std::map<int, SClusterTeam> occupants;  // Cluster owner on start. clusterId: SClusterTeam
	std::map<terrain::SArea*, SAreaTeam> habitants;  // Area habitants on start.
	bool isResetStart;

	std::shared_ptr<CMapManager> mapManager;
	std::shared_ptr<CMetalManager> metalManager;
	std::shared_ptr<CEnergyManager> energyManager;
	std::shared_ptr<CEnergyGrid> energyGrid;
	std::shared_ptr<CDefenceData> defence;
	std::shared_ptr<CPathFinder> pathfinder;
	std::shared_ptr<CFactoryData> factoryData;

	std::shared_ptr<CEnemyManager> enemyManager;

	int uEnemyMark;
};

} // namespace circuit

#endif // SRC_CIRCUIT_SETUP_ALLYTEAM_H_
