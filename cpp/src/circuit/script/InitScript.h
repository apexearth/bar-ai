/*
 * InitScript.h
 *
 *  Created on: May 13, 2020
 *      Author: rlcevg
 */

#ifndef SRC_CIRCUIT_SCRIPT_INITSCRIPT_H_
#define SRC_CIRCUIT_SCRIPT_INITSCRIPT_H_

#include "script/Script.h"
#include "unit/CircuitDef.h"
#include "util/MaskHandler.h"

#include "System/Threading/SpringThreading.h"

#include <string>
#include <map>
#include <random>

namespace springai {
	class AIFloat3;
}

class asIScriptContext;
class asIScriptFunction;
class CScriptArray;
class CScriptDictionary;

namespace circuit {

class CCircuitAI;
class CCircuitUnit;

class CInitScript: public IScript {
public:
	struct SInitInfo {
		SInitInfo() {}
		SInitInfo(const SInitInfo& o);
		~SInitInfo();
		CCircuitDef::SArmorInfo armor;
		struct SCategoryInfo {
			SCategoryInfo() {}
			~SCategoryInfo() {}
			std::string air;
			std::string land;
			std::string water;
			std::string bad;
			std::string good;
		} category;
		CScriptArray* profile = nullptr;  // parts
	};

	CInitScript(CScriptManager* scr, CCircuitAI* circuit);
	virtual ~CInitScript();

	bool InitConfig(const std::string& profile,
			std::vector<std::string>& outCfgParts, CCircuitDef::SArmorInfo& outArmor);

	void RegisterMgr();
	bool Init() override;
	// script hooks
	void Update();
	void Frame();
	void LuaMessage(const char* inData);
	void UnitFinished(CCircuitUnit* unit);
	void UnitGiven(CCircuitUnit* unit);
	void UnitDestroyed(CCircuitUnit* unit);
	void UnitGivenAway(CCircuitUnit* unit);  // a script without AiUnitGivenAway gets AiUnitDestroyed
	void UnitDestroyedBy(CCircuitUnit* unit, CCircuitDef* attackerDef);
	void EnemyDestroyed(CCircuitDef* edef, const springai::AIFloat3& pos, bool byUs);

private:
	CMaskHandler::TypeMask AddRole(const std::string& name, int actAsRole);

	void Log(const std::string& msg) const;
	void AddPoint(const springai::AIFloat3& pos, const std::string& msg) const;
	void DelPoint(const springai::AIFloat3& pos) const;
	void Pause(bool enable, const std::string& msg) const;
	int Dice(const CScriptArray* array) const;
	template<typename T> T Min(T l, T r) const { return std::min(l, r); }
	template<typename T> T Max(T l, T r) const { return std::max(l, r); }
	// rand() % span favoured the low values (MSVC RAND_MAX 32767: a 0.75 chance read 0.77);
	// seeded from rand() so each game still draws its own stream
	int Random(int min, int max) const {
		static thread_local std::mt19937 gen((unsigned)rand() * 32768u + (unsigned)rand());
		return (max <= min) ? min : std::uniform_int_distribution<int>(min, max)(gen);
	}

	void SendMessage(const std::string& msg, int toTeamId = -1);
	void ReceiveMessage(const std::string& msg, int fromTeamId);

	void Run(asIScriptFunction* exec, CScriptDictionary* arg);

	CCircuitAI* circuit;

	// apex: script-time accounting for AiUpdate; see Update().
	uint64_t perfUpdateUs = 0;
	uint64_t perfUpdateMaxUs = 0;
	unsigned perfUpdateCalls = 0;
	int perfNextLog = 0;
	std::string folderName;

	struct SScriptInfo {
		asIScriptFunction* unitFinished = nullptr;
		asIScriptFunction* unitGiven = nullptr;
		asIScriptFunction* unitDestroyed = nullptr;
		// Separate optional callbacks so older scripts keep their unchanged
		// AiUnitDestroyed; both are invoked only with non-null defs.
		asIScriptFunction* unitDestroyedBy = nullptr;
		asIScriptFunction* unitGivenAway = nullptr;
		asIScriptFunction* enemyDestroyed = nullptr;
		asIScriptFunction* update = nullptr;
		// apex: optional, every frame; lets the script spread its slow update over the frames
		// between AiUpdate calls instead of running it all in one
		asIScriptFunction* frame = nullptr;
		asIScriptFunction* luaMessage = nullptr;
		asIScriptFunction* receiveMessage = nullptr;
	} mainInfo;

	mutable spring::mutex mtx;
	std::map<asIScriptContext*, CScriptDictionary*> takenContexts;
};

// The script's team board (SetTeamBoard/GetTeamBoard), for C++ readers.
float TeamBoardGet(int allyTeam, int slot, float def);
void TeamBoardSet(int allyTeam, int slot, float v);

} // namespace circuit

#endif // SRC_CIRCUIT_SCRIPT_INITSCRIPT_H_
