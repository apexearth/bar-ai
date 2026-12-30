/*
 * SetupManager.h
 *
 *  Created on: Dec 9, 2014
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_STATIC_SETUPMANAGER_H_
#define SRC_CIRCUIT_STATIC_SETUPMANAGER_H_

#include "setup/SetupData.h"
#include "unit/CircuitDef.h"
#include "json/json-forwards.h"

#include "AIFloat3.h"

#include <functional>

namespace circuit {

class CCircuitAI;
class CSetupScript;
class CAllyTeam;
class IMainJob;
class CCircuitUnit;

class CSetupManager {
public:
	friend class CInitScript;

	enum class StartPosType: char {METAL_SPOT = 0, RANDOM = 1};
	// TODO: class CCommander;
	struct SCommInfo {
		struct SMorph {
			std::vector<std::vector<float>> modules;
			int frame;
		} morph;
		struct SHide {
			int frame;
			float threat;
			bool isAir;
			float sqPeaceTaskRad;
			float sqDangerTaskRad;
		} hide;
	};
	using StartFunc = std::function<void (const springai::AIFloat3& pos)>;

	CSetupManager(CCircuitAI* circuit, CSetupData* setupData);
	virtual ~CSetupManager();
	void DisabledUnits();

	bool OpenConfig(const std::string& profile, const std::vector<std::string>& parts);
	void CloseConfig();
	const Json::Value& GetConfig() const { return *config; }
	const std::string& GetConfigName() const { return configName; }

	const CSetupData::ModOptions& GetModOptions() const;
	bool HasStartBoxes() const;
	bool CanChooseStartPos() const;
	bool PickOwnStart();

	void PickStartPos(StartPosType type);
	void SetStartPos(const springai::AIFloat3& pos) { startPos = basePos = pos; }
	const springai::AIFloat3& GetStartPos() const { return startPos; }
	void SetBasePos(const springai::AIFloat3& pos);
	const springai::AIFloat3& GetBasePos() const { return basePos; }
	void SetLanePos(const springai::AIFloat3& pos) { lanePos = pos; }
	const springai::AIFloat3& GetLanePos() const { return lanePos; }
	const springai::AIFloat3& GetMetalBase() const { return metalBase; }
	const springai::AIFloat3& GetEnergyBase() const { return energyBase; }
	const springai::AIFloat3& GetEnergyBase2() const { return energyBase2; }
	const springai::AIFloat3& GetSmallEnergyPos() const { return smallEnergyPos; }
	void FindNewBase(CCircuitUnit* unit);
	void ExecOnFindStart(StartFunc& func) { startFuncs.push_back(func); }

	bool PickCommander();
	CCircuitDef* GetCommChoice() const { return commChoice; }
	void SetCommander(CCircuitUnit* unit);
	CCircuitUnit* GetCommander() const { return commander; }

	CAllyTeam* GetAllyTeam() const;
	int FindAllyTeamOf(int teamId) const;

	void ReadConfig();
	bool IsAntiCap() const { return antiCapProb > (float)rand() / RAND_MAX; }
	float GetEmptyShield() const { return emptyShield; }
	float GetFullShield() const { return fullShield; }
	int GetAssistFac() const { return assistFac; }

	bool HasModules(const CCircuitDef* cdef, unsigned level) const;
	const std::vector<float>& GetModules(const CCircuitDef* cdef, unsigned level) const;
	int GetMorphFrame(const CCircuitDef* cdef) const;
	const SCommInfo::SHide* GetHide(const CCircuitDef* cdef) const;

	void Welcome() const;

	// The mean centre of every start box that is not our ally team's;
	// off-map when the script carries no boxes.
	springai::AIFloat3 GetEnemyBoxCentre() const;
	// The enemy sides' start boxes, or our real bases mirrored where the boxes do not describe this game
	const std::vector<utils::SBox>& GetEnemyBoxes() const;
	const utils::SBox& GetOwnBox() const { return ownBox; }  // the same for our side, as of the last GetEnemyBoxes
	// The base this seat faces, set by the script (military/arcfront.as); it stands in for the box centre, which on a
	// half-map box is the middle of their side and drew every seat's army there (his 12-21)
	void SetFoeBase(const springai::AIFloat3& p) { foeBase = p; }
	// ...and the centre of the enemy start box nearest pos (off-map when none)
	springai::AIFloat3 GetNearestEnemyBoxCentre(const springai::AIFloat3& pos) const;
	// ...and its extent: false when there is no enemy box
	bool GetNearestEnemyBox(const springai::AIFloat3& pos, float& left, float& right, float& top, float& bottom) const;
private:
	mutable std::vector<utils::SBox> enemyBoxes;
	mutable utils::SBox ownBox;
	mutable int enemyBoxesAt = -1;
	mutable int enemyBoxesKind = -1;
public:

private:
	springai::AIFloat3 foeBase = springai::AIFloat3(-1.f, 0.f, -1.f);
	void FindStart();
	void CalcStartPos();
	void CalcLanePos();
	springai::AIFloat3 MakeStartPosOffset(const springai::AIFloat3& pos, int clusterId, float range);
	bool LoadConfig(const std::string& profile, const std::vector<std::string>& parts);
	Json::Value* ReadConfig(const std::string& dirName, const std::string& profile,
							const std::vector<std::string>& parts, const bool isVFS);
	Json::Value* ParseConfig(const std::string& cfgStr, const std::string& cfgName, Json::Value* cfg = nullptr);
	void UpdateJson(Json::Value& a, Json::Value& b);
	void OverrideConfig();

	CCircuitAI* circuit;
	CSetupData* setupData;
	CSetupScript* script;
	Json::Value* config;  // owner;
	std::string configName;

	CCircuitUnit* commander;
	springai::AIFloat3 startPos;
	springai::AIFloat3 basePos;
	springai::AIFloat3 lanePos;
	springai::AIFloat3 metalBase;
	springai::AIFloat3 energyBase;
	springai::AIFloat3 energyBase2;
	springai::AIFloat3 smallEnergyPos;
	std::shared_ptr<IMainJob> findStart;
	std::vector<StartFunc> startFuncs;

	float antiCapProb;
	float emptyShield;
	float fullShield;
	int assistFac;

	std::string commPrefix;
	std::string commSuffix;
	CCircuitDef* commChoice;
	std::map<std::string, SCommInfo> commInfos;
	bool isSideSelected;  // FIXME: Random-Side workaround

	std::map<CCircuitDef::Id, std::string> sides;  // comm: side
};

} // namespace circuit

#endif // SRC_CIRCUIT_STATIC_SETUPMANAGER_H_
