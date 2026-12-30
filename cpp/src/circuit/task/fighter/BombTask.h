/*
 * BombTask.h
 *
 *  Created on: Jan 6, 2016
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_TASK_FIGHTER_BOMBTASK_H_
#define SRC_CIRCUIT_TASK_FIGHTER_BOMBTASK_H_

#include "task/fighter/SquadTask.h"
#include "unit/CoreUnit.h"

#include <map>
#include <vector>

namespace circuit {

class CCircuitDef;

class CBombTask: public ISquadTask {
public:
	CBombTask(ITaskModule* mgr, float powerMod);
	virtual ~CBombTask();

	virtual bool CanAssignTo(CCircuitUnit* unit) const override;
	virtual void AssignTo(CCircuitUnit* unit) override;
	virtual void RemoveAssignee(CCircuitUnit* unit) override;

	virtual void Start(CCircuitUnit* unit) override;
	virtual void Update() override;

	virtual void OnUnitIdle(CCircuitUnit* unit) override;
	virtual void OnUnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker) override;

private:
	void FindTarget();
	// apex_stock_army (StockFight.inl)
	bool StockCanAssignTo(CCircuitUnit* unit) const;
	void StockUpdate();
	void StockFindTarget();
	void ApplyTargetPath(const CQueryPathSingle* query);
	void FallbackBasePos();
	void ApplyBasePos(const CQueryPathSingle* query);
	void Fallback();
	void CheckCommit(const springai::AIFloat3& pos, const springai::AIFloat3& focusPos, float focusR);
	void AttackSpread(int frame);
	void IssueAims(int frame);
	bool AimLive(ICoreUnit::Id id) const;
	void PlanSpread(int frame);
	float SplashSpacing(int frame);
	void AssignSlots(int frame);
	// apex: drops on the way to the cell while the reload still beats the arrival (his 10-12)
	bool EnRouteDrops(int frame);
	std::map<ICoreUnit::Id, int> dropUntil;  // our bomber -> the latest frame its en-route pass may run
	// our bomber -> the ground it drops on, and the heading it was given
	std::map<ICoreUnit::Id, std::pair<springai::AIFloat3, springai::AIFloat3>> dropAt;
	std::map<ICoreUnit::Id, int> dropClaim;  // their structure -> the frame our pass on it is done
	int nEnRoute = 0;
	int enRouteLogAt = 0;
	int nextEnRouteScan = 0;
	float slotSpacing = 0.f;
	int slotSpacingAt = -1;
	int slotLogAt = -1;

	struct SpreadCand {
		ICoreUnit::Id id;
		springai::AIFloat3 pos;
		float value, health;
		CCircuitDef* edef;
	};
	std::vector<SpreadCand> spreadCands;  // this tick's targets around the primary
	bool spreadable = false;
	std::map<ICoreUnit::Id, ICoreUnit::Id> aims;  // our bomber -> the enemy it drops on
	// The order each bomber is flying: a re-issued attack restarts its run.
	std::map<ICoreUnit::Id, std::pair<ICoreUnit::Id, int>> issued;
	int nRetarget = 0;
	std::map<ICoreUnit::Id, int> dropSeen;  // our bomber -> the reload frame of its last counted salvo
	std::map<std::pair<ICoreUnit::Id, ICoreUnit::Id>, int> dropOn;  // (bomber, their unit) -> salvos on it
	int nGone = 0;   // aims dropped because their entry was hidden (looked at and empty, dead or dying)
	std::map<ICoreUnit::Id, int> flyOn;  // our bomber -> the reload frame it is flying on to, in place of an aim it cannot drop on
	int nFlyOn = 0;
	int flyOnLogAt = 0;

	// Past the point where going home costs more AA than reaching the cell.
	bool committed = false;
	int commitMoveAt = -1;
	bool spent = false;  // committed, and the cell has nothing left to bomb
	springai::AIFloat3 commitPos;
	float commitR = 0.f;
};

} // namespace circuit

#endif // SRC_CIRCUIT_TASK_FIGHTER_BOMBTASK_H_
