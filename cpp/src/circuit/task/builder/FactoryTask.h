/*
 * FactoryTask.h
 *
 *  Created on: Jan 30, 2015
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_TASK_FACTORYTASK_H_
#define SRC_CIRCUIT_TASK_FACTORYTASK_H_

#include "task/builder/BuilderTask.h"

namespace circuit {

class CBFactoryTask: public IBuilderTask {
public:
	CBFactoryTask(ITaskModule* mgr, Priority priority,
				  CCircuitDef* buildDef, CCircuitDef* reprDef, const springai::AIFloat3& position,
				  SResource cost, float shake, bool isPlop, int timeout);
	CBFactoryTask(ITaskModule* mgr);  // Load
	virtual ~CBFactoryTask();

	CCircuitDef* GetReprDef() const { return reprDef; }
	bool IsPlop() const { return isPlop; }
	void SetPosition(const springai::AIFloat3& pos) { position = pos; }

	virtual void Start(CCircuitUnit* unit) override;
	virtual void Update() override;
protected:
	virtual void Cancel() override;

public:
	virtual void Activate() override;

private:
	virtual void FindBuildSite(CCircuitUnit* builder, const springai::AIFloat3& pos, float searchRadius) override;
	// One placement attempt at a given self-clearance; false means no facing
	// could be placed. Run twice, the second time on the ground under the builder.
	struct SStanding {
		static constexpr float BIN = 256.f;
		struct SBody { float x, z, half; };
		struct SDoor { SBody body; float fx, fz; };
		std::vector<std::vector<SBody>> bins;
		std::vector<SDoor> doors;
		float x0 = 0.f, z0 = 0.f, maxHalf = 0.f;
		int dim = 0;
		// 0 unasked, 1 open, 2 refused, by footprint turn: cells the builder reaches off every street, and cells the
		// engine would build on (its answer does not depend on the facing beyond the footprint's turn)
		mutable std::vector<char> ground[2], engine[2];
		int Bin(float v, float from) const { return std::max(0, std::min(dim - 1, int((v - from) / BIN))); }
	};
	SStanding GatherStanding(const springai::AIFloat3& pos, float searchRadius) const;
	bool TryBuildSite(CCircuitUnit* builder, const springai::AIFloat3& pos, float searchRadius,
			float selfClear, bool underfoot, const springai::AIFloat3& builderPos, const SStanding& standing);

	virtual bool Load(std::istream& is) override;
	virtual void Save(std::ostream& os) const override;

	CCircuitDef* reprDef;
	bool isPlop;
};

} // namespace circuit

#endif // SRC_CIRCUIT_TASK_FACTORYTASK_H_
