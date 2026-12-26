/*
 * apex: the learned army (AI option "learned_army"). The BAR Learned AI's own library is loaded beside ours and given
 * this seat's id, every event and a copy of the engine's callback table; it reads the game for itself and draws
 * orders. Its option army_only keeps its draws to finished mobile armed units that do not build, and the same units
 * are taken off our own control here. The copied table lets through only unit orders for those units.
 * The folder <AI data dir>/learned (or BARAI_LEARNED_DIR) holds its SkirmishAI.dll, onnxruntime.dll and model/.
 */

// included at the end of CircuitAI.cpp (a new .cpp is not picked up without a CMake reconfigure)
#include "CircuitAI.h"
#include "unit/CircuitUnit.h"
#include "unit/CircuitDef.h"
#include "task/UnitTask.h"
#include "util/Utils.h"

#include "Unit.h"
#include "UnitDef.h"
#include "WeaponMount.h"

#include "SSkirmishAICallback.h"

#include <cstdlib>
#include <cstring>
#include <map>
#include <string>
#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#include <windows.h>
#endif

namespace {

typedef int (*LaInitFn)(int, const struct SSkirmishAICallback*);
typedef int (*LaReleaseFn)(int);
typedef int (*LaEventFn)(int, int, const void*);

struct LaLib {
	bool tried = false;
	LaInitFn init = nullptr;
	LaReleaseFn release = nullptr;
	LaEventFn event = nullptr;
};
LaLib gLaLib;
std::map<int, circuit::CCircuitAI*> gLaSeats;
int (*gLaEngineCommand)(int, int, int, int, void*) = nullptr;
const char* (*gLaEngineOption)(int, const char*) = nullptr;

int LaHandleCommand(int skirmishAIId, int toId, int commandId, int commandTopic, void* commandData)
{
	auto it = gLaSeats.find(skirmishAIId);
	if ((it == gLaSeats.end()) || (commandTopic != COMMAND_UNIT_CUSTOM) || (commandData == nullptr)
		|| !it->second->LearnedArmyHolds(static_cast<const SCustomUnitCommand*>(commandData)->unitId))
	{
		if (it != gLaSeats.end()) {
			it->second->LearnedArmyDropped();
		}
		return -1;
	}
	it->second->LearnedArmySent();
	return gLaEngineCommand(skirmishAIId, toId, commandId, commandTopic, commandData);
}

const char* LaOption(int skirmishAIId, const char* key)
{
	auto it = gLaSeats.find(skirmishAIId);
	if ((it == gLaSeats.end()) || (key == nullptr)) {
		return nullptr;
	}
	return it->second->LearnedArmyOption(key);
}

} // namespace

namespace circuit {

using namespace springai;

const char* CCircuitAI::LearnedArmyOption(const char* key) const
{
	if (std::strcmp(key, "model") == 0) {
		return learnedModel.c_str();
	}
	if (std::strcmp(key, "ort_lib") == 0) {
		return learnedOrt.c_str();
	}
	if (std::strcmp(key, "helpers") == 0) {
		return "0";
	}
	if (std::strcmp(key, "army_only") == 0) {
		return "1";
	}
	return nullptr;  // the rest from its BL_<KEY> variables or its defaults
}

void CCircuitAI::LearnedArmyInit(const struct SSkirmishAICallback* sAICallback)
{
	if (!isLearnedArmy) {
		return;
	}
	isLearnedArmy = false;
#ifdef _WIN32
	std::string dir;
	if (const char* env = std::getenv("BARAI_LEARNED_DIR")) {
		dir = env;
	} else {
		const char* cfg = sAICallback->DataDirs_getConfigDir(skirmishAIId);
		dir = (cfg != nullptr) ? cfg : "";
		if (!dir.empty() && (dir.back() != '/') && (dir.back() != '\\')) {
			dir += '/';
		}
		dir += "learned";
	}
	while (!dir.empty() && ((dir.back() == '/') || (dir.back() == '\\'))) {
		dir.pop_back();
	}
	for (char& ch : dir) {
		if (ch == '/') {
			ch = '\\';
		}
	}
	learnedModel = dir + "\\model";
	learnedOrt = dir + "\\onnxruntime.dll";
	if (!gLaLib.tried) {
		gLaLib.tried = true;
		const std::string path = dir + "\\SkirmishAI.dll";
		HMODULE h = LoadLibraryExA(path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
		if (h == nullptr) {
			LOG("apex: learned-army t=%i cannot load %s (error %lu)", teamId, path.c_str(), (unsigned long)GetLastError());
		} else {
			gLaLib.init = (LaInitFn)GetProcAddress(h, "init");
			gLaLib.release = (LaReleaseFn)GetProcAddress(h, "release");
			gLaLib.event = (LaEventFn)GetProcAddress(h, "handleEvent");
		}
	}
	if ((gLaLib.init == nullptr) || (gLaLib.release == nullptr) || (gLaLib.event == nullptr)) {
		LOG("apex: learned-army t=%i off: library not usable; the rules army keeps the units", teamId);
		return;
	}
	gLaEngineCommand = sAICallback->Engine_handleCommand;
	gLaEngineOption = sAICallback->SkirmishAI_OptionValues_getValueByKey;
	learnedCb = new SSkirmishAICallback(*sAICallback);
	learnedCb->Engine_handleCommand = &LaHandleCommand;
	learnedCb->SkirmishAI_OptionValues_getValueByKey = &LaOption;
	gLaSeats[skirmishAIId] = this;
	const int ret = gLaLib.init(skirmishAIId, learnedCb);
	if (ret != 0) {
		gLaSeats.erase(skirmishAIId);
		LOG("apex: learned-army t=%i off: its init returned %i; the rules army keeps the units", teamId, ret);
		return;
	}
	isLearnedArmy = true;
	LOG("apex: learned-army t=%i on: model=%s", teamId, learnedModel.c_str());
#else
	LOG("apex: learned-army t=%i off: this build loads the library on Windows only", teamId);
#endif
}

void CCircuitAI::LearnedArmyEvent(int topic, const void* data)
{
	if (!isLearnedArmy) {
		return;
	}
	gLaLib.event(skirmishAIId, topic, data);
	if (topic == EVENT_RELEASE) {
		gLaLib.release(skirmishAIId);
		gLaSeats.erase(skirmishAIId);
		isLearnedArmy = false;
	}
}

// the BAR Learned option army_only draws among exactly these, by the same engine calls
static bool LearnedArmyDef(CCircuitDef* d)
{
	UnitDef* ud = (d != nullptr) ? d->GetDef() : nullptr;
	if ((ud == nullptr) || !d->IsMobile() || (ud->GetSpeed() <= 0.f) || ud->IsBuilder() || (ud->GetBuildSpeed() > 0.f)) {
		return false;
	}
	auto mounts = ud->GetWeaponMounts();
	const bool armed = !mounts.empty();
	utils::free_clear(mounts);
	return armed;
}

void CCircuitAI::LearnedArmyHold(int frame)
{
	if (!isLearnedArmy || (frame % FRAMES_PER_SEC != 7)) {
		return;
	}
	for (auto it = learnedHeld.begin(); it != learnedHeld.end(); ) {
		CCircuitUnit* unit = GetTeamUnit(*it);
		it = ((unit == nullptr) || unit->IsDead()) ? learnedHeld.erase(it) : std::next(it);
	}
	for (auto& kv : teamUnits) {
		CCircuitUnit* unit = kv.second;
		if ((unit == nullptr) || unit->IsDead() || (learnedHeld.find(kv.first) != learnedHeld.end())
			|| unit->GetUnit()->IsBeingBuilt())
		{
			continue;
		}
		auto known = learnedDef.find(unit->GetCircuitDef()->GetId());
		if (known == learnedDef.end()) {
			known = learnedDef.emplace(unit->GetCircuitDef()->GetId(), LearnedArmyDef(unit->GetCircuitDef())).first;
		}
		if (!known->second) {
			continue;
		}
		if ((unit->GetTask() != nullptr) && (unit->GetTask()->GetType() != IUnitTask::Type::PLAYER)) {
			UnitControl(unit, false);
		}
		unit->GetUnit()->ExecuteCustomCommand(CMD_UNIT_CANCEL_TARGET, {});
		learnedHeld.insert(kv.first);
	}
	if (frame % (FRAMES_PER_SEC * 30) == 7) {
		LOG("apex: learned-army t=%i f=%i held=%i sent=%i dropped=%i", teamId, frame, (int)learnedHeld.size(),
			learnedSent, learnedDropped);
	}
}

} // namespace circuit
