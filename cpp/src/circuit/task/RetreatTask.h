/*
 * RetreatTask.h
 *
 *  Created on: Jan 18, 2015
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_TASK_RETREATTASK_H_
#define SRC_CIRCUIT_TASK_RETREATTASK_H_

#include "task/UnitTask.h"
#include "util/Defines.h"

#include <map>

namespace circuit {

class CQueryCostMap;
class CCircuitAI;

class CRetreatTask: public IUnitTask {
public:
	CRetreatTask(ITaskModule* mgr, int timeout = ASSIGN_TIMEOUT);
	virtual ~CRetreatTask();

	virtual void ClearRelease() override;

	virtual void AssignTo(CCircuitUnit* unit) override;
	virtual void RemoveAssignee(CCircuitUnit* unit) override;

	virtual void Start(CCircuitUnit* unit) override;
	virtual void Update() override;
protected:
	virtual void Finish() override;
	virtual void Cancel() override;

public:
	virtual void OnUnitIdle(CCircuitUnit* unit) override;
	virtual void OnUnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker) override;
	virtual void OnUnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker) override;

	void CheckRepairer(CCircuitUnit* newRep);
	void SetRepairer(CCircuitUnit* unit) { repairer = unit; }
	CCircuitUnit* GetRepairer() const { return repairer; }

	virtual void Dead();

private:
	springai::AIFloat3 GetRearHaven(CCircuitUnit* unit, const springai::AIFloat3& haven) const;
	springai::AIFloat3 GetRallyPos(CCircuitUnit* unit) const;
	void Recovered(CCircuitUnit* unit);

	void ApplyPath(const CQueryPathSingle* query);
	CCircuitUnit* ValidateNewRepairer(const IPathQuery* query, int newRepId) const;
	void ApplyCostMap(const CQueryCostMap* query, CCircuitUnit* newRep);

	CCircuitUnit* repairer;
	int comHoldLogAt = -999999;
	int comEvadeAt = -999999;
	std::shared_ptr<IPathQuery> costQuery;  // owner
	// apex_stock_heal: the heal spot each unit chose, kept until it is repaired (the station moves with the front)
	std::map<CCircuitUnit*, springai::AIFloat3> healSpot;
	// where Start() last sent each unit and how near counts as there: the idle handler goes to the same place
	std::map<CCircuitUnit*, std::pair<springai::AIFloat3, float>> retreatDest;
	// 1 = sent to a post short of home (heal spot, the step behind the front); 2 = hit while standing at it
	std::map<CCircuitUnit*, int> postState;
	// for the death line: when the unit joined, how often its walk was planned, how often by the lane's middle
	struct SWalkLog { int since = 0, starts = 0, paths = 0, lane = 0, hits = 0; float hp0 = 0.f; };
public:
	// The share of the metal that turned back and was repaired, by this seat's own record; half before there is one
	static float SavedShare(const CCircuitAI* circuit);
private:
	static void WalkStat(CCircuitAI* circuit, int what, float metal);  // 0 joined, 1 recovered, 2 died, 3 died within 3 s of joining
	std::map<CCircuitUnit*, SWalkLog> walkLog;
};

} // namespace circuit

#endif // SRC_CIRCUIT_TASK_RETREATTASK_H_
