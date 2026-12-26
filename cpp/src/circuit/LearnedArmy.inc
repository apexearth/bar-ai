/*
 * apex: the learned army (AI option "learned_army"). The BAR Learned AI's own library is loaded beside ours and given
 * this seat's id, every event and a copy of the engine's callback table; it reads the game for itself and draws
 * orders. Its option army_only keeps its draws to finished mobile armed units that do not build, and the same units
 * are taken off our own control here. The copied table lets through only unit orders for those units.
 * The folder <AI data dir>/learned (or BARAI_LEARNED_DIR) holds its SkirmishAI.dll, onnxruntime.dll and model/ (libSkirmishAI.dylib, libonnxruntime.dylib on a Mac).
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

#include <cstdio>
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
#else
#include <dlfcn.h>
#endif

namespace {

typedef int (*LaInitFn)(int, const struct SSkirmishAICallback*);
typedef int (*LaReleaseFn)(int);
typedef int (*LaEventFn)(int, int, const void*);
typedef int (*LaAdviseFn)(int, int);
typedef int (*LaAdviceFn)(int, int*, int*, float*, int*, float*, int, float*);

struct LaLib {
	bool tried = false;
	LaInitFn init = nullptr;
	LaReleaseFn release = nullptr;
	LaEventFn event = nullptr;
	LaAdviseFn advise = nullptr;
	LaAdviceFn advice = nullptr;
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

#ifdef _WIN32
const char LA_SEP = '\\';
const char* const LA_LIB = "SkirmishAI.dll";
const char* const LA_ORT = "onnxruntime.dll";
#elif defined(__APPLE__)
const char LA_SEP = '/';
const char* const LA_LIB = "libSkirmishAI.dylib";
const char* const LA_ORT = "libonnxruntime.dylib";
#else
const char LA_SEP = '/';
const char* const LA_LIB = "libSkirmishAI.so";
const char* const LA_ORT = "libonnxruntime.so";
#endif

void* LaOpen(const std::string& path, std::string& err)
{
#ifdef _WIN32
	HMODULE h = LoadLibraryExA(path.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
	if (h == nullptr) {
		err = "error " + std::to_string((unsigned long)GetLastError());
	}
	return (void*)h;
#else
	void* h = dlopen(path.c_str(), RTLD_NOW | RTLD_LOCAL);
	if (h == nullptr) {
		const char* e = dlerror();
		err = (e != nullptr) ? e : "dlopen failed";
	}
	return h;
#endif
}

void* LaSym(void* h, const char* name)
{
#ifdef _WIN32
	return (void*)GetProcAddress((HMODULE)h, name);
#else
	return dlsym(h, name);
#endif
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
	if (!isLearnedArmy && (learnedBuild <= 0)) {
		return;
	}
	const bool hold = isLearnedArmy;
	isLearnedArmy = false;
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
		if ((ch == '/') || (ch == '\\')) {
			ch = LA_SEP;
		}
	}
	learnedModel = dir + LA_SEP + "model";
	learnedOrt = dir + LA_SEP + LA_ORT;
	if (!gLaLib.tried) {
		gLaLib.tried = true;
		const std::string path = dir + LA_SEP + LA_LIB;
		std::string err;
		void* h = LaOpen(path, err);
		if (h == nullptr) {
			LOG("apex: learned-army t=%i cannot load %s (%s)", teamId, path.c_str(), err.c_str());
		} else {
			gLaLib.init = (LaInitFn)LaSym(h, "init");
			gLaLib.release = (LaReleaseFn)LaSym(h, "release");
			gLaLib.event = (LaEventFn)LaSym(h, "handleEvent");
			gLaLib.advise = (LaAdviseFn)LaSym(h, "bl_advise");
			gLaLib.advice = (LaAdviceFn)LaSym(h, "bl_advice");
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
	isLearnedLib = true;
	isLearnedArmy = hold;
	if ((gLaLib.advise == nullptr) || (gLaLib.advice == nullptr)) {
		learnedBuild = 0;
	}
	LOG("apex: learned-army t=%i on: army=%i build=%i model=%s", teamId, hold ? 1 : 0, learnedBuild, learnedModel.c_str());
}

void CCircuitAI::LearnedArmyEvent(int topic, const void* data)
{
	if (!isLearnedLib) {
		return;
	}
	gLaLib.event(skirmishAIId, topic, data);
	if (topic == EVENT_RELEASE) {
		gLaLib.release(skirmishAIId);
		gLaSeats.erase(skirmishAIId);
		isLearnedArmy = false;
		isLearnedLib = false;
	}
}

// The planner has just started planDef with this builder: ask what the network would have that builder build,
// one ask at a time and a few seconds apart, and log the answer beside the planner's choice.
void CCircuitAI::LearnedBuildAsk(CCircuitUnit* unit, CCircuitDef* planDef)
{
	if (!isLearnedLib || (learnedBuild <= 0) || (unit == nullptr) || (planDef == nullptr) || (learnedAskUnit >= 0)
		|| (lastFrame < learnedAskNext))
	{
		return;
	}
	if (gLaLib.advise(skirmishAIId, unit->GetId()) != 1) {
		return;
	}
	learnedAskUnit = unit->GetId();
	learnedAskDef = planDef->GetId();
	learnedAskFrame = lastFrame;
	learnedAskNext = lastFrame + FRAMES_PER_SEC * 3;
}

// What the planner multiplies a start by: 1 + boost x the network's chance that this builder is given this building
// (its chance of a build order at all times its chance of this type). The builder's own answer while it is under
// 30 s old, else the last answer for a builder of its type under 15 s old, else no lean.
float CCircuitAI::LearnedBuildBoost(CCircuitUnit* unit, CCircuitDef* def)
{
	if (!isLearnedLib || (learnedBuild < 2) || (unit == nullptr) || (def == nullptr)) {
		return 1.f;
	}
	const LearnedAdvice* a = nullptr;
	auto iu = learnedByUnit.find(unit->GetId());
	if ((iu != learnedByUnit.end()) && (lastFrame - iu->second.frame < FRAMES_PER_SEC * 30)) {
		a = &iu->second;
	} else {
		auto it = learnedByType.find(unit->GetCircuitDef()->GetId());
		if ((it != learnedByType.end()) && (lastFrame - it->second.frame < FRAMES_PER_SEC * 15)) {
			a = &it->second;
		}
	}
	if (a == nullptr) {
		++learnedLeanBlind;
		return 1.f;
	}
	++learnedLeanSeen;
	for (int i = 0; i < a->n; ++i) {
		if (a->defs[i] == def->GetId()) {
			return 1.f + learnedBoost * a->chances[i];
		}
	}
	return 1.f;
}

void CCircuitAI::LearnedBuildPoll(int frame)
{
	if (!isLearnedLib || (learnedAskUnit < 0)) {
		return;
	}
	if (frame - learnedAskFrame > FRAMES_PER_SEC * 20) {
		learnedAskUnit = -1;
		return;
	}
	int unit = -1, madeAt = -1;
	float pBuild = 0.f;
	int defs[8];
	float chances[8];
	float place[3] = {-1.f, -1.f, 0.f};
	const int n = gLaLib.advice(skirmishAIId, &unit, &madeAt, &pBuild, defs, chances, 8, place);
	if ((n < 0) || (unit != learnedAskUnit) || (madeAt < learnedAskFrame - FRAMES_PER_SEC)) {
		return;
	}
	CCircuitUnit* u = GetTeamUnit(learnedAskUnit);
	if (u != nullptr) {
		LearnedAdvice a;
		a.frame = frame;
		a.n = std::min(n, 8);
		for (int i = 0; i < a.n; ++i) {
			a.defs[i] = defs[i];
			a.chances[i] = chances[i] * pBuild;
		}
		if (learnedByUnit.size() > 400) {
			learnedByUnit.clear();
		}
		learnedByUnit[learnedAskUnit] = a;
		learnedByType[u->GetCircuitDef()->GetId()] = a;
	}
	CCircuitDef* plan = GetCircuitDefSafe(learnedAskDef);
	learnedAskUnit = -1;
	std::string top;
	int rank = -1;
	float planP = 0.f;
	for (int i = 0; i < std::min(n, 8); ++i) {
		CCircuitDef* d = GetCircuitDefSafe(defs[i]);
		if (defs[i] == learnedAskDef) {
			rank = i + 1;
			planP = chances[i];
		}
		if (i < 5) {
			char buf[96];
			std::snprintf(buf, sizeof(buf), "%s%s:%.2f", (i > 0) ? "," : "", (d != nullptr) ? d->GetDef()->GetName() : "?", chances[i]);
			top += buf;
		}
	}
	LOG("apex: learned-build t=%i f=%i asked=%i unit=%i %s planner=%s rank=%i planP=%.2f pBuild=%.2f n=%i top=%s place=%i,%i,%.2f",
		teamId, madeAt, learnedAskFrame, unit, (u != nullptr) ? u->GetCircuitDef()->GetDef()->GetName() : "gone",
		(plan != nullptr) ? plan->GetDef()->GetName() : "?", rank, planP, pBuild, n, top.c_str(), (int)place[0], (int)place[1], place[2]);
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
	LearnedBuildPoll(frame);
	if (isLearnedLib && !isLearnedArmy && (frame % (FRAMES_PER_SEC * 30) == 7)) {
		LOG("apex: learned-army t=%i f=%i held=0 army=off lean=%i boost=%.2f leanSeen=%i leanBlind=%i", teamId, frame,
			(learnedBuild >= 2) ? 1 : 0, learnedBoost, learnedLeanSeen, learnedLeanBlind);
	}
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
		LOG("apex: learned-army t=%i f=%i held=%i sent=%i dropped=%i lean=%i boost=%.2f leanSeen=%i leanBlind=%i", teamId, frame,
			(int)learnedHeld.size(), learnedSent, learnedDropped, (learnedBuild >= 2) ? 1 : 0, learnedBoost, learnedLeanSeen, learnedLeanBlind);
	}
}

} // namespace circuit
