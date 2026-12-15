/*
 * BuilderTask.h
 *
 *  Created on: Sep 11, 2014
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_TASK_BUILDER_BUILDERTASK_H_
#define SRC_CIRCUIT_TASK_BUILDER_BUILDERTASK_H_

#include "task/UnitTask.h"
#include "util/Defines.h"
#include "util/math/Geometry.h"

#include <functional>
#include <map>
#include <vector>

namespace circuit {

class CCircuitDef;
class CAllyUnit;

struct SBuildChain;

// How far a build site must stay from the builder that ordered it for the
// building's footprint to clear it. Defined in BuilderTask.cpp.
float SelfClearance(CCircuitUnit* builder, CCircuitDef* buildDef);

struct SResource {
	float metal;
	float energy;
};

class IBuilderTask: public IUnitTask {
public:
	friend class CInitScript;

	enum class BuildType: char {
		FACTORY = 0,
		NANO,
		STORE,
		PYLON,
		ENERGY,
		GEO,
		GEOUP,
		DEFENCE,  // lotus, defender, stardust, stinger
		BUNKER,  // ddm, anni
		BIG_GUN,  // super weapons
		RADAR,
		SONAR,
		CONVERT,
		MEX,
		MEXUP,
		REPAIR,
		RECLAIM,
		RESURRECT,
		RECRUIT,
		TERRAFORM,
		_SIZE_,  // selectable tasks count
		PATROL, GUARD, COMBAT, WAIT,  // builder actions that can't be reassigned
		DEFAULT = BIG_GUN
	};
	using BT = std::underlying_type<BuildType>::type;

	using BuildName = std::map<std::string, BuildType>;
	static BuildName& GetBuildNames() { return buildNames; }
private:
	static BuildName buildNames;

protected:
	IBuilderTask(ITaskModule* mgr, Priority priority,
				 CCircuitDef* buildDef, const springai::AIFloat3& position,
				 Type type, BuildType buildType, SResource cost, float shake = SQUARE_SIZE * 32, int timeout = ASSIGN_TIMEOUT);
	IBuilderTask(ITaskModule* mgr, Type type, BuildType buildType);  // Load
public:
	virtual ~IBuilderTask();

	virtual bool CanAssignTo(CCircuitUnit* unit) const override;
	virtual void AssignTo(CCircuitUnit* unit) override;
	virtual void RemoveAssignee(CCircuitUnit* unit) override;

	virtual void Start(CCircuitUnit* unit) override;
	virtual void Update() override;
	virtual void Stop(bool done) override;
protected:
	virtual void Finish() override;
	virtual void Cancel() override;

	virtual bool Execute(CCircuitUnit* unit);

public:
	virtual void OnUnitIdle(CCircuitUnit* unit) override;
	virtual void OnUnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker) override;
	virtual void OnUnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker) override;

	virtual void OnTravelEnd(CCircuitUnit* unit) override;

	virtual void Activate();
	void Deactivate();

	const springai::AIFloat3& GetTaskPos() const { return position; }
	CCircuitDef* GetBuildDef() const { return buildDef; }
	int GetBuildFails() const { return buildFails; }
	// apex: which code path killed this task; printed by the task-die line.
	const char* GetDeathNote() const { return deathNote; }
	void SetDeathNote(const char* n) { deathNote = n; }

	virtual bool IsGeneric() const { return false; }
	BuildType GetBuildType() const { return buildType; }
	float GetBuildPowerM() const { return buildPower.metal; }
	float GetBuildPowerE() const { return buildPower.energy; }
	float GetCostM() const { return cost.metal; }
	float GetCostE() const { return cost.energy; }

	virtual void SetBuildPos(const springai::AIFloat3& pos);
	const springai::AIFloat3& GetBuildPos() const { return buildPos; }
	const springai::AIFloat3& GetPosition() const { return utils::is_valid(buildPos) ? buildPos : position; }

	virtual void SetTarget(CCircuitUnit* unit);
	CCircuitUnit* GetTarget() const { return target; }
	void UpdateTarget(CCircuitUnit* unit);

	bool IsEqualBuildPos(CCircuitUnit* unit) const;

	void SetFacing(int value) { facing = value; }
	int GetFacing() const { return facing; }

	void SetNextTask(IBuilderTask* task) { nextTask = task; }
	IBuilderTask* GetNextTask() const { return nextTask; }

	float ClampPriority() const { return std::min(static_cast<float>(priority), 1.0f); }  // FIXME: BA

protected:
	void SetTaskPos(const springai::AIFloat3& pos) { position = pos; }
	CCircuitUnit* GetNextAssignee();
	void Update(CCircuitUnit* unit);
	virtual bool Reevaluate(CCircuitUnit* unit);
	void UpdatePath(CCircuitUnit* unit);
	void ApplyPath(const CQueryPathSingle* query);
	void ApplyPathUnbounded(const CQueryPathSingle* query);
	void OnNoPath(CCircuitUnit* unit);
	void HideAssignee(CCircuitUnit* unit);
	void ShowAssignee(CCircuitUnit* unit);
	virtual CAllyUnit* FindSameAlly(CCircuitUnit* builder, const std::vector<springai::Unit*>& friendlies);
	virtual void FindBuildSite(CCircuitUnit* builder, const springai::AIFloat3& pos, float searchRadius);
	std::function<bool (const springai::AIFloat3&)> SitePredicate(CCircuitUnit* builder, float selfBar, bool aboveCrest);
	void FindFacing(const springai::AIFloat3& pos);

	void ExecuteChain(SBuildChain* chain);

	virtual bool Load(std::istream& is) override;
	virtual void Save(std::ostream& os) const override;

	BuildType buildType;
	springai::AIFloat3 position;
	float shake;  // Alter/randomize position by offset
	CCircuitDef* buildDef;

	SResource buildPower;  // task's metal and energy per second expenditure
	SResource cost;
	CCircuitUnit* target;  // FIXME: Replace target with unitId
	springai::AIFloat3 buildPos;
	int facing;
	IBuilderTask* nextTask;  // old list style
	CCircuitUnit* initiator;

	SResource savedIncome;
	int buildFails;
	const char* deathNote = "?";

	// apexearth: "We're totally out of metal and we have three construction
	// turrets helping to build something, but we don't even have the metal to
	// build it. One of those conturrets could have been reclaiming... Ideally
	// would be to insert the reclaim request ahead of their current command so
	// that as soon as it finishes, they all immediately return to what they
	// were doing... if you have <2% metal and reclaim is in your vicinity -
	// reclaim!" Per-task, not per-unit: cheap, and the units on one task are
	// already spatially close, so one check covers all of them well enough.
	int nextMetalEmptyReclaim = 0;

	// Update cursor as a KEY, not a stored iterator: Reevaluate can reassign
	// any unit (erasing it from `units`) while the stagger walks, and a stored
	// iterator dangles. The pointer is only ever an ordering key for
	// upper_bound -- never dereferenced -- so a freed unit cannot hurt it.
	CCircuitUnit* nextCursor;  // update cursor

	std::set<CCircuitUnit*> traveled;
	std::set<CCircuitUnit*> executors;
	static bool sInReelect;  // apex: inside Reevaluate's re-election
	static IBuilderTask* sReelectTask;  // apex: the task Reevaluate is confirming, for the script (ai.ReelectTask)
public:
	static IBuilderTask* ReelectTask() { return sReelectTask; }
	static const char* sRmWhy;  // apex: instrument -- the path removing a hand from a live task
protected:
	std::map<CCircuitUnit*, int> ordSilent;  // apex: frame an executor's queue was first seen empty
	std::map<CCircuitUnit*, int> reexecN;    // apex: orders re-sent to it for this task
	std::map<CCircuitUnit*, int> idleN;      // apex: idles of this hand on this task (the engine can drop one order)

#ifdef DEBUG_VIS
	virtual void Log() override;
#endif
};

} // namespace circuit

#endif // SRC_CIRCUIT_TASK_BUILDER_BUILDERTASK_H_
