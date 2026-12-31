/*
 * InitScript.cpp
 *
 *  Created on: May 13, 2020
 *      Author: rlcevg
 */

#include "resource/MetalManager.h"
#include "script/InitScript.h"
#include "task/static/ReclaimTask.h"
#include "script/SetupScript.h"
#include "script/ScriptManager.h"
#include "script/RefCounter.h"
#include "map/ThreatMap.h"
#include "map/MapManager.h"
#include "module/EconomyManager.h"
#include "module/BuilderManager.h"
#include "module/FactoryManager.h"
#include "map/InfluenceMap.h"
#include "scheduler/Scheduler.h"
#include "setup/SetupManager.h"
#include "terrain/TerrainManager.h"
#include "task/builder/BuilderTask.h"
#include "task/common/RepairTask.h"
#include "task/fighter/FighterTask.h"
#include "task/fighter/RaidTask.h"
#include "unit/CircuitUnit.h"
#include "unit/ally/AllyUnit.h"
#include "spring/SpringCallback.h"
#include "Mod.h"
#include "unit/action/DGunAction.h"
#include "unit/CircuitWDef.h"
#include "CircuitAI.h"
#include "util/GameAttribute.h"
#include "util/MaskHandler.h"
#include "util/Utils.h"

#include <algorithm>
#include <cstring>
#include <unordered_map>
#include "angelscript/include/angelscript.h"
#include "angelscript/add_on/scriptarray/scriptarray.h"
#include "angelscript/add_on/scriptdictionary/scriptdictionary.h"
// FIXME: MinGW didn't like asbind20
//#include "asbind20/asbind.hpp"
//#include "asbind20/operators.hpp"  // _this, const_this, param<T>, ->return<T>()

#include "spring/SpringMap.h"
#include "Feature.h"
#include "FeatureDef.h"

#include "Log.h"
#include "Drawer.h"
#include "Game.h"
#include "Team.h"
#include "Lua.h"
#include "AISCommands.h"  // UNIT_COMMAND_OPTION_*, used by CmdBuildUnit below
#include "Command.h"       // springai::Command, for reading a unit's own queue
#include "SkirmishAI.h"
#include "Info.h"

#include <chrono>          // apex: script-time accounting in Update()
#include <algorithm>
#include "Sim/Units/CommandAI/Command.h"  // CMD_INSERT

namespace circuit {

using namespace springai;

// apex: THE ARRAY TYPE IS PER ENGINE, AND THIS USED TO BE ONE GLOBAL.
//
// Every CCircuitAI instance builds its own asIScriptEngine and its own
// CInitScript, and the constructor did `gUnitArrayType = engine->
// GetTypeInfoByDecl(...)` -- so in an 8v8 all sixteen instances overwrote one
// pointer and fifteen of them then created arrays using a type that belongs to
// somebody else's engine. Harmless-looking while every engine is alive; fatal
// the moment one is destroyed, because the freed asCTypeInfo is still what the
// survivors reach through.
//
// That is the crash apexearth hit twice on 2026-08-31, and the stack is exact:
//
//   handleEvent -> CCircuitAI::Update -> CInitScript::Update
//     -> asCContext::Execute -> CallSystemFunction -> IUnitTask_GetUnits
//       -> CScriptArray::Create -> Precache -> asCTypeInfo::GetUserData
//         -> asCThreadReadWriteLock::AcquireShared()   [0xc0000005]
//
// It always followed a commander death by 22-29 frames -- one AiUpdate -- for
// the obvious reason: losing the commander is what shuts an AI down and frees
// its engine. It had never fired before because nothing had ever died
// (COMMANDER LOST appears zero times in every earlier run of that session).
//
// Cached per ENGINE in the engine's own user data, so it cannot outlive the
// engine it came from. Slot id is arbitrary but must stay unique.
static const asPWORD UNIT_ARRAY_TYPE_UD = 0x415045;  // 'APE'

static asITypeInfo* UnitArrayType()
{
	asIScriptContext* ctx = asGetActiveContext();
	if (ctx == nullptr) {
		return nullptr;
	}
	asIScriptEngine* engine = ctx->GetEngine();
	if (engine == nullptr) {
		return nullptr;
	}
	asITypeInfo* t = static_cast<asITypeInfo*>(engine->GetUserData(UNIT_ARRAY_TYPE_UD));
	if (t == nullptr) {
		t = engine->GetTypeInfoByDecl("array<CCircuitUnit@>");
		engine->SetUserData(t, UNIT_ARRAY_TYPE_UD);
	}
	return t;
}

CInitScript::SInitInfo::SInitInfo(const SInitInfo& o)
{
	armor = o.armor;
	category = o.category;
	if (profile != nullptr) {
		profile->Release();
	}
	profile = o.profile;
	if (profile != nullptr) {
		profile->AddRef();
	}
}

CInitScript::SInitInfo::~SInitInfo()
{
	if (profile != nullptr) {
		profile->Release();
	}
}

static void AddAirArmor(CCircuitDef::SArmorInfo* mem, int type)
{
	mem->airTypes.push_back(type);
}

static void AddSurfaceArmor(CCircuitDef::SArmorInfo* mem, int type)
{
	mem->surfTypes.push_back(type);
}

static void AddWaterArmor(CCircuitDef::SArmorInfo* mem, int type)
{
	mem->waterTypes.push_back(type);
}

static void ConstructVec3(float3* mem)
{
	new(mem) float3();
}

static void ConstructCopyVec3(AIFloat3* mem, const AIFloat3& o)
{
	new(mem) float3(o);
}

static void ConstructVec3Val1(float3* mem, float a)
{
	new(mem) float3(a);
}

static void ConstructVec3Val3(float3* mem, float x, float y, float z)
{
	new(mem) float3(x, y, z);
}

static std::string ConvertVec3ToStr(const float3& f)
{
	return f.str();  // static_cast<const AIFloat3&>(f).ToString();
}

static void ConstructSArmorInfo(CCircuitDef::SArmorInfo* mem)
{
	new(mem) CCircuitDef::SArmorInfo();
}

static void ConstructCopySArmorInfo(CCircuitDef::SArmorInfo* mem, const CCircuitDef::SArmorInfo& o)
{
	new(mem) CCircuitDef::SArmorInfo(o);
}

static void DestructSArmorInfo(CCircuitDef::SArmorInfo *mem)
{
	mem->~SArmorInfo();
}

static CCircuitDef::SArmorInfo& AssignSArmorInfoToSArmorInfo(CCircuitDef::SArmorInfo& mem, const CCircuitDef::SArmorInfo& o)
{
	mem = o;
	return mem;
}

static void ConstructSCategoryInfo(CInitScript::SInitInfo::SCategoryInfo* mem)
{
	new(mem) CInitScript::SInitInfo::SCategoryInfo();
}

static void ConstructCopySCategoryInfo(CInitScript::SInitInfo::SCategoryInfo* mem, const CInitScript::SInitInfo::SCategoryInfo& o)
{
	new(mem) CInitScript::SInitInfo::SCategoryInfo(o);
}

static void DestructSCategoryInfo(CInitScript::SInitInfo::SCategoryInfo *mem)
{
	mem->~SCategoryInfo();
}

static CInitScript::SInitInfo::SCategoryInfo& AssignSCategoryInfoToSCategoryInfo(CInitScript::SInitInfo::SCategoryInfo& mem, const CInitScript::SInitInfo::SCategoryInfo& o)
{
	mem = o;
	return mem;
}

static void ConstructSInitInfo(CInitScript::SInitInfo* mem)
{
	new(mem) CInitScript::SInitInfo();
}

static void ConstructCopySInitInfo(CInitScript::SInitInfo* mem, const CInitScript::SInitInfo& o)
{
	new(mem) CInitScript::SInitInfo(o);
}

static void DestructSInitInfo(CInitScript::SInitInfo *mem)
{
	mem->~SInitInfo();
}

static CCircuitDef* CCircuitAI_GetCircuitDef(CCircuitAI* circuit, const std::string& name)
{
	return circuit->GetCircuitDef(name.c_str());
}

static std::string CCircuitAI_GetMapName(CCircuitAI* circuit)
{
	return circuit->GetMap()->GetName();
}

// apex: the game's rules for an abandoned frame -- seconds before it starts to decay (< 0: frames never decay), and the
// seconds of decay per unit of progress per unit of build time: the engine takes 1/(buildTime * speed) of progress each
// slow update (16 frames) and refunds the metal as it goes (CUnit::SlowUpdate)
static float CCircuitAI_GetDecayDelayS(CCircuitAI* circuit)
{
	springai::Mod* mod = circuit->GetCallback()->GetMod();
	const bool on = mod->GetConstructionDecay();
	const int frames = mod->GetConstructionDecayTime();
	delete mod;
	return on ? (float(frames) / FRAMES_PER_SEC) : -1.f;
}

static float CCircuitAI_GetDecaySpeed(CCircuitAI* circuit)
{
	springai::Mod* mod = circuit->GetCallback()->GetMod();
	const float sp = mod->GetConstructionDecaySpeed();
	delete mod;
	return sp * 16.f / FRAMES_PER_SEC;
}

static std::string CCircuitAI_GetAiVersion(CCircuitAI* circuit)
{
	return circuit->GetAiVersion();
}

// His 11-16: one line so players know who is who -- every AI of ours in the game by the name the lobby shows, and the
// version this library runs. The first AI of this library to ask gets it; every later ask in the process gets "".
static std::string CCircuitAI_RosterLineOnce(CCircuitAI* circuit)
{
	static bool said = false;
	if (said) {
		return "";
	}
	said = true;
	std::string myShort;
	{
		std::unique_ptr<springai::Info> info(circuit->GetSkirmishAI()->GetInfo());
		const char* s = info->GetValueByKey("shortName");
		myShort = (s != nullptr) ? s : "";
	}
	auto lower = [](std::string v) { for (char& c : v) c = std::tolower((unsigned char)c); return v; };
	auto trim = [](std::string v) {
		const size_t a = v.find_first_not_of(" \t\r");
		const size_t b = v.find_last_not_of(" \t\r;");
		return (a == std::string::npos) ? std::string() : v.substr(a, b - a + 1);
	};
	const std::string script = circuit->GetGame()->GetSetupScript();
	// each host's process speaks once, for the Apex AIs it runs: two players hosting Apex AIs gave two full lists
	std::vector<std::pair<std::string, std::string>> found;
	const std::string myTeam = std::to_string(circuit->GetTeamId());
	std::string myHost;
	std::string name, shortName, version, team, host;
	bool inAi = false;
	int depth = 0;
	size_t pos = 0;
	while (pos <= script.size()) {
		size_t eol = script.find('\n', pos);
		if (eol == std::string::npos) {
			eol = script.size();
		}
		const std::string line = trim(script.substr(pos, eol - pos));
		pos = eol + 1;
		if (!inAi) {
			const std::string l = lower(line);
			if ((l.rfind("[ai", 0) == 0) && (l.find(']') != std::string::npos)) {
				inAi = true;
				depth = 0;
				name.clear(); shortName.clear(); version.clear(); team.clear(); host.clear();
			}
			continue;
		}
		for (char c : line) {
			if (c == '{') ++depth;
			else if (c == '}') --depth;
		}
		if ((depth == 1) && (line.find('=') != std::string::npos)) {
			const size_t eq = line.find('=');
			const std::string k = lower(trim(line.substr(0, eq)));
			const std::string v = trim(line.substr(eq + 1));
			if (k == "name") name = v;
			else if (k == "shortname") shortName = v;
			else if (k == "version") version = v;
			else if (k == "team") team = v;
			else if (k == "host") host = v;
		}
		if ((depth <= 0) && (line.find('}') != std::string::npos)) {
			inAi = false;
			if (team == myTeam) {
				myHost = host;
			}
			// a hosted game names no version and loads the highest one installed: this library
			if ((lower(shortName) == lower(myShort)) && (version.empty() || (version == circuit->GetAiVersion()))
				&& !name.empty()) {
				// the name players see: the game names AIs at random (luarules ai_namer.lua, rules param ainame_<team>)
				const std::string shown = team.empty() ? std::string()
						: circuit->GetGame()->GetRulesParamString(("ainame_" + team).c_str(), "");
				found.emplace_back(host, shown.empty() ? name : shown);
			}
		}
	}
	std::vector<std::string> names;
	for (const auto& f : found) {
		if (myHost.empty() || (f.first == myHost)) {
			names.push_back(f.second);
		}
	}
	const std::string apex = "Apex " + circuit->GetAiVersion();
	if (names.empty()) {
		return apex;
	}
	std::string who;
	for (size_t i = 0; i < names.size(); ++i) {
		who += ((i == 0) ? "" : ((i + 1 == names.size()) ? " and " : ", ")) + names[i];
	}
	return who + ((names.size() == 1) ? " is " : " are ") + apex;
}

// The engine's Pos2BuildPos snap (GameHelper.cpp): every building lands on the
// 16-elmo build grid, with a half-square offset when the footprint size has
// bit 2 set, so EDGES always meet the grid. Script placement math computes
// intent in raw elmos; snapping the intent with the same rule keeps rows and
// walkway gaps exact for every footprint instead of drifting +-8 per def.
// apexearth: "can we try to ensure that we place it on a floored 2 mod grid
// of the map? ... this is for any buildings."
static springai::AIFloat3 CCircuitAI_SnapBuildPos(CCircuitAI* circuit, CCircuitDef* cdef, const springai::AIFloat3& pos)
{
	if (cdef == nullptr) {
		return pos;
	}
	constexpr float BUILD_SQ = SQUARE_SIZE * 2;
	springai::AIFloat3 out = pos;
	if (cdef->GetDef()->GetXSize() & 2) {
		out.x = std::floor(pos.x / BUILD_SQ) * BUILD_SQ + SQUARE_SIZE;
	} else {
		out.x = std::floor((pos.x + SQUARE_SIZE) / BUILD_SQ) * BUILD_SQ;
	}
	if (cdef->GetDef()->GetZSize() & 2) {
		out.z = std::floor(pos.z / BUILD_SQ) * BUILD_SQ + SQUARE_SIZE;
	} else {
		out.z = std::floor((pos.z + SQUARE_SIZE) / BUILD_SQ) * BUILD_SQ;
	}
	return out;
}

// THE UNIT LIMIT, AND WHAT WE HAVE SPENT OF IT.
//
// apexearth, on how a quota should be sized: "Take a look at your unit limit and
// divvy up your quota based on something reasonable. Let's say you have 100
// buildings, 2000 unit limit, you're in T1... then your split is on 1900
// available units."
//
// THE PER-TEAM LIMIT IS Unit_getLimit, AND IT WORKS. The comment that used to
// sit here said it "must not be used" because it indexes AI_TEAM_IDS, "the array
// declared `= {{-1}}` and never assigned". That is false in this engine:
// SSkirmishAICallbackImpl.cpp:5535 assigns
// `AI_TEAM_IDS[ai->GetSkirmishAIID()] = ai->GetTeamId()` for every AI, and
// skirmishAiCallback_Unit_getLimit:3305 is then
// `teamHandler.Team(AI_TEAM_IDS[id])->GetMaxUnits()` -- the real per-team number.
//
// Unit_getMax is the one that is wrong for this job: it returns
// unitHandler.MaxUnits(), the WHOLE MAP's cap, which is
// min(maxUnitsPerTeam * activeTeams, MAX_UNITS). Sizing a quota on it targeted
// twenty thousand raiders per bot lab.
//
// The value comes from `GAME\ModOptions\MaxUnits`. BAR's modoptions.lua declares
// it "Max Units Per Player" with def 2000, min 500, max 32000 -- so it is a real
// per-player budget that a host can change, which is what the quota divides up.
static int CCircuitAI_GetUnitLimit(CCircuitAI* circuit)
{
	// Both callbacks ignore the unit they are asked through, so any unit of ours
	// answers; borrowing one avoids constructing a wrapper for an id that may not
	// exist yet.
	for (const auto& kv : circuit->GetTeamUnits()) {
		if ((kv.second != nullptr) && (kv.second->GetUnit() != nullptr)) {
			return kv.second->GetUnit()->GetLimit();
		}
	}
	return 0;
}

static int CCircuitAI_GetUnitMax(CCircuitAI* circuit)
{
	for (const auto& kv : circuit->GetTeamUnits()) {
		if ((kv.second != nullptr) && (kv.second->GetUnit() != nullptr)) {
			return kv.second->GetUnit()->GetMax();
		}
	}
	return 0;
}

// How many units we hold, and how many of those are buildings. The split is what
// makes "slots left for army" a real number rather than a guess.
static int CCircuitAI_GetTeamUnitCount(CCircuitAI* circuit, bool staticOnly)
{
	int n = 0;
	for (const auto& kv : circuit->GetTeamUnits()) {
		const CCircuitUnit* u = kv.second;
		if ((u == nullptr) || (u->GetCircuitDef() == nullptr)) {
			continue;
		}
		if (!staticOnly || !u->GetCircuitDef()->IsMobile()) {
			++n;
		}
	}
	return n;
}

// Put a build order at the FRONT of a factory's queue without disturbing what is
// already on it -- the same CMD_INSERT the Quota Mode widget uses. CmdBuild can
// only append (SHIFT) or replace (no options), and replacing takes the unit under
// construction with it.
//
// Position 1 rather than 0 leaves whatever is being built alone; the widget does
// the same, and only drops to 0 when nothing is in progress.
static void CCircuitUnit_CmdInsertBuild(CCircuitUnit* unit, CCircuitDef* buildDef,
		bool front)
{
	if (buildDef == nullptr) {
		return;
	}
	std::vector<float> params = {
		front ? 0.f : 1.f,
		float(-buildDef->GetId()),
		float(UNIT_COMMAND_OPTION_ALT_KEY | UNIT_COMMAND_OPTION_INTERNAL_ORDER)
	};
	// TRY_UNIT needs a CCircuitAI to report a dead unit to, and ITaskModule is an
	// incomplete type in this translation unit, so the same guard is inline.
	try {
		unit->GetUnit()->ExecuteCustomCommand(CMD_INSERT, std::move(params),
				UNIT_COMMAND_OPTION_ALT_KEY | UNIT_COMMAND_OPTION_CONTROL_KEY);
	} catch (const std::exception& e) {
	}
}

// The same insert at the END of the queue (position -1, CommandAI::ExecuteInsert): one unit, no SHIFT multiplier, and
// every order waits behind the ones sent before it. At position 1 each later batch jumped the earlier ones, so on a
// line kept fed an order could wait for ever (rc3-rc2-A9504 t1: a T2 con ordered at 12.8 min never built; 18.8 min on).
static void CCircuitUnit_CmdAppendBuild(CCircuitUnit* unit, CCircuitDef* buildDef)
{
	if (buildDef == nullptr) {
		return;
	}
	std::vector<float> params = {
		-1.f,
		float(-buildDef->GetId()),
		float(UNIT_COMMAND_OPTION_ALT_KEY | UNIT_COMMAND_OPTION_INTERNAL_ORDER)
	};
	try {
		unit->GetUnit()->ExecuteCustomCommand(CMD_INSERT, std::move(params),
				UNIT_COMMAND_OPTION_ALT_KEY | UNIT_COMMAND_OPTION_CONTROL_KEY);
	} catch (const std::exception& e) {
	}
}

static int CCircuitAI_GetLeadTeamId(CCircuitAI* circuit)
{
	return circuit->GetAllyTeam()->GetLeaderId();
}

static CScriptArray* CCircuitAI_GetTeamIds(CCircuitAI* circuit)
{
	// The type info MUST come from the calling instance's own engine: a
	// DLL-global cache held whichever engine registered LAST, so every other
	// instance built arrays with a foreign engine's type -- cross-engine heap
	// corruption that crashed at commander-blast allocation storms once a
	// caller ran hot (2026-08-18, seeds 121/123/127/130/131/132).
	asITypeInfo* idArrayType =
			asGetActiveContext()->GetEngine()->GetTypeInfoByDecl("array<Id>");
	CAllyTeam* allyTeam = circuit->GetAllyTeam();
	CScriptArray* arr = CScriptArray::Create(idArrayType, allyTeam->GetSize());
	asUINT i = 0;
	for (CAllyTeam::Id teamId : allyTeam->GetTeamIds()) {
		*(CAllyTeam::Id*)arr->At(i++) = teamId;
	}
	return arr;
}

// one owner per unit: a unit in a player task (the army model's bridge, a player's own order) takes no order from
// the script; a gift still goes through. Counted as held.<kind> in the stock-leak census.
static bool HeldDropUnit(CCircuitUnit* unit, const char* kind)
{
	if ((unit == nullptr) || (unit->GetManager() == nullptr) || (unit->GetTask() == nullptr)
		|| (unit->GetTask()->GetType() != IUnitTask::Type::PLAYER) || (std::strcmp(kind, "give") == 0))
	{
		return false;
	}
	unit->GetManager()->GetCircuit()->NoteStockLeak((std::string("held.") + kind).c_str());
	return true;
}

// apex_stock_army: a script order to a combat unit, or an override of a fight task, is dropped and counted
static bool StockDropUnit(CCircuitUnit* unit, const char* kind)
{
	if ((unit == nullptr) || (unit->GetManager() == nullptr)) {
		return false;
	}
	if (HeldDropUnit(unit, kind)) {
		return true;
	}
	CCircuitAI* circuit = unit->GetManager()->GetCircuit();
	if (unit->IsSquadOwned()) {
		if (circuit->IsSquadOrders()) {
			return false;
		}
		circuit->NoteStockLeak((std::string("squad.") + kind).c_str());
		return true;
	}
	if (!circuit->IsStockCtl(unit)) {
		return false;
	}
	circuit->NoteStockLeak(kind);
	return true;
}

static bool StockDropTask(IUnitTask* task, const char* kind)
{
	if ((task == nullptr) || (task->GetType() != IUnitTask::Type::FIGHTER)) {
		return false;
	}
	CCircuitAI* circuit = task->GetManager()->GetCircuit();
	if (!static_cast<IFighterTask*>(task)->IsStockTask()) {
		return false;
	}
	circuit->NoteStockLeak(kind);
	return true;
}

static void CCircuitAI_GiveUnits(CCircuitAI* circuit, const CScriptArray* array, int newTeamId)
{
	std::vector<CCircuitUnit*> units;
	units.reserve(array->GetSize());
	for (asUINT i = 0; i < array->GetSize(); ++i) {
		CCircuitUnit* u = *static_cast<CCircuitUnit* const*>(array->At(i));
		if (!StockDropUnit(u, "give")) {
			units.push_back(u);
		}
	}
	circuit->GiveUnits(std::move(units), newTeamId);
}

static bool CCircuitAI_UnitControl(CCircuitAI* circuit, CCircuitUnit* unit, bool release)
{
	return !StockDropUnit(unit, "control") && circuit->UnitControl(unit, release);
}

static void IUnitTask_RemoveUnit(IUnitTask* task, CCircuitUnit* unit)
{
	if (HeldDropUnit(unit, "remove")) {
		return;
	}
	if ((task->GetType() != IUnitTask::Type::FIGHTER) || !StockDropUnit(unit, "remove")) {
		IBuilderTask::sRmWhy = "script";
		task->RemoveAssignee(unit);
		IBuilderTask::sRmWhy = nullptr;
	}
}

static void IUnitTask_Abort(IUnitTask* task)
{
	if (!StockDropTask(task, "abort")) {
		task->Abort();
	}
}

static void IUnitTask_Done(IUnitTask* task)
{
	if (!StockDropTask(task, "done")) {
		task->Done();
	}
}

static void CCircuitUnit_SetFireState(CCircuitUnit* unit, int state)
{
	if (!StockDropUnit(unit, "firestate")) {
		unit->TrySetFireState(static_cast<CCircuitDef::FireT>(state));
	}
}

static void CCircuitUnit_SetMoveState(CCircuitUnit* unit, int state)
{
	if (!StockDropUnit(unit, "movestate")) {
		unit->TrySetMoveState(static_cast<CCircuitDef::MoveT>(state));
	}
}

// The script reads a unit's task through here, not the raw field: a stale pointer (CCircuitUnit::IsTaskOwned) reads
// as null instead of handing the script a freed or recycled task.
static IUnitTask* CCircuitUnit_GetTask(CCircuitUnit* unit)
{
	return unit->IsTaskOwned() ? unit->GetTask() : nullptr;
}

static void CCircuitUnit_SelfDestruct(CCircuitUnit* unit, bool state)
{
	if (!StockDropUnit(unit, "selfd")) {
		unit->CmdSelfD(state);
	}
}

// apex: guarded like CmdReclaimUnit below, and for the same reason. Unguarded,
// a unit that died between the script's null-check and this call let the
// springai exception escape into AngelScript, which aborted the whole calling
// function -- so execute.as's condemned-unit branch lost the Reclaim enqueue
// that follows the move (4 aborts in one hour-long run).
static void CCircuitUnit_CmdMoveTo(CCircuitUnit* unit, const AIFloat3& pos)
{
	if (StockDropUnit(unit, "move")) {
		return;
	}
	if ((unit == nullptr) || unit->IsDead()) {
		return;
	}
	try {
		unit->CmdMoveTo(pos, 0, INT_MAX, CCircuitUnit::OrdSrc::SCRIPT);
	} catch (const std::exception&) {
	}
}

// apex: a clearing move (a plant's door or yard, a stuck or penned unit). It passes the held gate, because the army
// model cannot see that its unit blocks a door, and the unblock test would otherwise read a dropped move as penned and
// eat a building; counted as pass.clear.
static void CCircuitUnit_CmdClearMoveTo(CCircuitUnit* unit, const AIFloat3& pos)
{
	if ((unit == nullptr) || unit->IsDead() || (unit->GetManager() == nullptr)) {
		return;
	}
	if ((unit->GetTask() != nullptr) && (unit->GetTask()->GetType() == IUnitTask::Type::PLAYER)) {
		unit->GetManager()->GetCircuit()->NoteStockLeak("pass.clear");
	} else if (StockDropUnit(unit, "move")) {
		return;
	}
	try {
		unit->CmdMoveTo(pos, 0, INT_MAX, CCircuitUnit::OrdSrc::SCRIPT);
	} catch (const std::exception&) {
	}
}

// apex: hold position (true) or the def's own move state (false). A held fighter flying home on "maneuver" broke
// off to chase every plane it met and died in their AA (11-14: 221 idle deaths ~9 s after a fly-home order).
static void CCircuitUnit_CmdHoldPos(CCircuitUnit* unit, bool hold)
{
	if ((unit == nullptr) || unit->IsDead() || HeldDropUnit(unit, "holdpos")) {
		return;
	}
	try {
		unit->CmdSetMoveState(hold ? CCircuitDef::MoveType::HOLD_POS : unit->GetCircuitDef()->GetMoveState());
	} catch (const std::exception&) {
	}
}

static void CCircuitUnit_CmdFightTo(CCircuitUnit* unit, const AIFloat3& pos)
{
	if (StockDropUnit(unit, "fight")) {
		return;
	}
	if ((unit == nullptr) || unit->IsDead()) {
		return;
	}
	try {
		unit->CmdFightTo(pos, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY, INT_MAX, CCircuitUnit::OrdSrc::SCRIPT);
	} catch (const std::exception&) {
	}
}

static void CCircuitUnit_SetSquadOwned(CCircuitUnit* unit, bool own)
{
	if ((unit != nullptr) && !unit->IsDead()) {
		unit->SetSquadOwned(own);
	}
}

// apex: a raw guard order, for aircraft the script drives without a task
// (held fighters covering a look or an overflight).
static void CCircuitUnit_CmdGuard(CCircuitUnit* unit, CCircuitUnit* target)
{
	if (StockDropUnit(unit, "guard")) {
		return;
	}
	if ((unit == nullptr) || unit->IsDead() || (target == nullptr) || target->IsDead()) {
		return;
	}
	try {
		unit->Guard(target, INT_MAX);
	} catch (const std::exception&) {
	}
}

// apex: which way a building faces (UNIT_FACING_SOUTH=0 +z, EAST=1 +x,
// NORTH=2 -z, WEST=3 -x); -1 for a dead unit. A blocked factory is cleared
// by reclaiming what stands in FRONT of it, and only the engine knows front.
static int CCircuitUnit_GetFacing(CCircuitUnit* unit)
{
	if ((unit == nullptr) || unit->IsDead()) {
		return -1;
	}
	try {
		return unit->GetUnit()->GetBuildingFacing();
	} catch (const std::exception&) {
		return -1;
	}
}

// apex: point a lathe (nano or constructor) at ONE unit to reclaim -- the
// targeted half of obsolete-building reclaim; policy stays in script.
static void CCircuitUnit_CmdReclaimUnit(CCircuitUnit* unit, CCircuitUnit* target)
{
	if ((unit == nullptr) || unit->IsDead()
		|| (target == nullptr) || target->IsDead()) {
		return;
	}
	try {
		unit->CmdReclaimUnit(target);
	} catch (const std::exception&) {
		// a unit killed between the script's census and this command
	}
}

static void CCircuitUnit_CmdLoadUnit(CCircuitUnit* unit, CCircuitUnit* cargo)
{
	if ((unit == nullptr) || unit->IsDead() || (cargo == nullptr) || cargo->IsDead()) {
		return;
	}
	try {
		unit->GetUnit()->LoadUnits({cargo->GetUnit()}, 0, INT_MAX);
	} catch (const std::exception&) {
	}
}

static void CCircuitUnit_CmdUnloadAt(CCircuitUnit* unit, const AIFloat3& pos, CCircuitUnit* cargo)
{
	if ((unit == nullptr) || unit->IsDead() || (cargo == nullptr) || cargo->IsDead()) {
		return;
	}
	try {
		unit->GetUnit()->Unload(pos, cargo->GetUnit(), 0, INT_MAX);
	} catch (const std::exception&) {
	}
}

// What this unit is spending right now [per second]; a builder at zero on both
// is doing nothing (repair spends energy only).
static float CCircuitAI_GetResUse(CCircuitAI* circuit, CCircuitUnit* unit, bool energy)
{
	if ((unit == nullptr) || unit->IsDead()) {
		return 0.f;
	}
	CEconomyManager* eco = circuit->GetEconomyManager();
	try {
		return unit->GetUnit()->GetResourceUse(energy ? eco->GetEnergyRes() : eco->GetMetalRes());
	} catch (const std::exception&) {
		return 0.f;
	}
}

// The engine picks the legal spot within `radius`: a drop refused at an exact
// point otherwise leaves the plane holding its cargo.
static void CCircuitUnit_CmdUnloadArea(CCircuitUnit* unit, const AIFloat3& pos, float radius)
{
	if ((unit == nullptr) || unit->IsDead()) {
		return;
	}
	try {
		unit->GetUnit()->UnloadUnitsInArea(pos, radius, 0, INT_MAX);
	} catch (const std::exception&) {
	}
}

// The static half of CUnit::CanTransport (rts/Sim/Units/Unit.cpp); the game's
// own gadgets can still refuse a lift this allows.
static bool CCircuitDef_CanLift(const CCircuitDef* transport, const CCircuitDef* cargo)
{
	if ((transport == nullptr) || (cargo == nullptr)) {
		return false;
	}
	springai::UnitDef* t = transport->GetDef();
	springai::UnitDef* c = cargo->GetDef();
	if ((t->GetTransportCapacity() <= 0) || (t->GetTransportMass() <= 0.f) || c->IsNotTransportable()) {
		return false;
	}
	const int xsize = c->GetXSize();
	if ((xsize > t->GetTransportSize() * 2) || (xsize < t->GetMinTransportSize() * 2)) {
		return false;
	}
	const float mass = c->GetMass();
	return (mass < 100000.f) && (mass >= t->GetMinTransportMass()) && (mass <= t->GetTransportMass());
}

// apex: the Brain's nuke director. Attack-ground is a netted order (safe);
// stockpile is an engine read on the host's own unit (safe).
static void CCircuitUnit_CmdAttackGround(CCircuitUnit* unit, const AIFloat3& pos)
{
	if (StockDropUnit(unit, "attackground")) {
		return;
	}
	unit->CmdAttackGround(pos, UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY);
}

static void CCircuitUnit_CmdStop(CCircuitUnit* unit)
{
	if (StockDropUnit(unit, "stop")) {
		return;
	}
	try {
		unit->CmdStop();
	} catch (const std::exception& e) {
	}
}

// apex: standing patrol for construction turrets -- the engine's builder AI
// then assists/repairs/reclaims in range with no per-frame script election.
static void CCircuitUnit_CmdPatrolTo(CCircuitUnit* unit, const AIFloat3& pos)
{
	if (StockDropUnit(unit, "patrol")) {
		return;
	}
	try {
		unit->CmdPatrolTo(pos);
	} catch (const std::exception& e) {
	}
}

// apex: enemy AIR value near a point, for the team interceptor pool -- each
// player publishes this at home and fighters fly to the worst-hit ally.
// Registry walk, called ~once per second per player.
// apex: THE MAP'S OWN CHOKE POINTS, for the defence line. CircuitAI already
// runs a BWEM-style analysis (map/GridAnalyzer) whose choke points carry a
// centre and two ends -- the width and the orientation of the passage -- and
// DefenceData reads them for its own defence points; nothing exposed them to
// script, which had to guess at passability with build-site probes.
static int CCircuitAI_GetChokeCount(CCircuitAI* circuit)
{
	return (int)circuit->GetTerrainManager()->GetTAChokePoints().size();
}

static AIFloat3 CCircuitAI_GetChokeCenter(CCircuitAI* circuit, int i)
{
	const auto& chokes = circuit->GetTerrainManager()->GetTAChokePoints();
	if ((i < 0) || (i >= (int)chokes.size())) {
		return -RgtVector;
	}
	return chokes[i]->GetCenter();
}

static AIFloat3 CCircuitAI_GetChokeEnd1(CCircuitAI* circuit, int i)
{
	const auto& chokes = circuit->GetTerrainManager()->GetTAChokePoints();
	if ((i < 0) || (i >= (int)chokes.size())) {
		return -RgtVector;
	}
	return chokes[i]->GetEnd1();
}

static AIFloat3 CCircuitAI_GetChokeEnd2(CCircuitAI* circuit, int i)
{
	const auto& chokes = circuit->GetTerrainManager()->GetTAChokePoints();
	if ((i < 0) || (i >= (int)chokes.size())) {
		return -RgtVector;
	}
	return chokes[i]->GetEnd2();
}

static float CCircuitAI_GetEnemyMaxMobileCostM(CCircuitAI* circuit)
{
	return circuit->GetEnemyManager()->GetEnemyMaxMobileCostM();
}

static float CCircuitAI_GetEnemyAirCostNear(CCircuitAI* circuit, const springai::AIFloat3& pos, float radius)
{
	return circuit->GetEnemyManager()->GetEnemyAirCostNear(pos, radius);
}

static float CCircuitAI_GetEnemyArmedCostNear(CCircuitAI* circuit, const springai::AIFloat3& pos, float radius)
{
	return circuit->GetEnemyManager()->GetEnemyArmedCostNear(pos, radius);
}

static int CCircuitUnit_GetStockpile(CCircuitUnit* unit)
{
	// Same inline guard as CCircuitUnit_CmdPriorityBuild above: TRY_UNIT wants
	// a CCircuitAI and this wrapper has no clean path to one.
	try {
		return unit->GetUnit()->GetStockpile();
	} catch (const std::exception& e) {
	}
	return 0;
}

// apex: what we witnessed makes knowledge. Marks every REMEMBERED (currently
// unsensed) enemy within radius as hidden -- the same flag the LOS purge
// (CMapManager::HostileInLOS) sets when scouted ground shows nothing there.
// Used by the nuke director at a confirmed impact; a unit actually in radar
// or LOS is untouched. Host-local bookkeeping only.
static int CCircuitAI_ForgetEnemiesNear(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	int n = 0;
	const float sqR = radius * radius;
	CMapManager* mapMgr = circuit->GetMapManager();
	for (const auto& units : {mapMgr->GetHostileUnits(), mapMgr->GetPeaceUnits()}) {
		for (const auto& kv : units) {
			CEnemyUnit* e = kv.second;
			if ((e == nullptr) || e->IsHidden() || !e->NotInRadarAndLOS()) {
				continue;
			}
			if (e->GetPos().SqDistance2D(pos) < sqR) {
				e->SetHidden();
				++n;
			}
		}
	}
	return n;
}

// apex: can a unit of this def WALK from `from` to `to`? The island question
// ("do not build land army when alone on an island") is exactly this asked
// about the T1 tank def from home to the enemy. Uses the terrain analysis's
// own connected-area model: the area under `from` for this def's move type,
// then CanMoveToPos to `to`. Immobile or flying defs answer true (they are
// not walled by water).
static bool CCircuitAI_CanDefReach(CCircuitAI* circuit, CCircuitDef* cdef,
		const AIFloat3& from, const AIFloat3& to)
{
	if (cdef == nullptr) {
		return false;
	}
	const int mtId = cdef->GetMobileId();
	if (mtId < 0) {
		return true;
	}
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	terrain::SAreaData* areaData = terrainMgr->GetAreaData();
	if ((areaData == nullptr) || (mtId >= (int)areaData->mobileType.size())) {
		return false;
	}
	const int si = terrainMgr->GetSectorIndex(from);
	terrain::SMobileType& mt = areaData->mobileType[mtId];
	if ((si < 0) || (si >= (int)mt.sector.size())) {
		return false;
	}
	terrain::SArea* area = mt.sector[si].area;
	if (area == nullptr) {
		return false;
	}
	return terrainMgr->CanMoveToPos(area, to);
}

// apex: the sector's ground suits this def (land, height, its units' slope)
static bool CCircuitAI_CanBeBuiltAt(CCircuitAI* circuit, CCircuitDef* cdef, const AIFloat3& pos)
{
	if ((cdef == nullptr) || !utils::is_valid(pos)) {
		return false;
	}
	return circuit->GetTerrainManager()->CanBeBuiltAt(cdef, pos);
}

// apex: the builder veto's own question (CanMobileReachAt): can this def stand
// within range of pos anywhere in its own area. CanDefReach is exact and says
// no to every water site for every land con, shore or not.
static bool CCircuitAI_IsNoPath(CCircuitAI* circuit, CCircuitDef* cdef, const AIFloat3& pos)
{
	return circuit->IsNoPath(cdef, pos);
}

// apex: the zone test CBMexTask::Reevaluate closes a claim on, so the script stops offering the spot.
static bool CCircuitAI_IsZoneAlly(CCircuitAI* circuit, const AIFloat3& pos)
{
	return circuit->IsAllyAware() && circuit->GetTerrainManager()->IsZoneAlly(pos);
}

// apex: CBMexTask::Reevaluate's whole test -- an ally's zone, or another team's extractor (frames too)
// within extraction range -- so the script stops offering a spot the task would close on assignment.
static void CCircuitAI_LearnedBuildAsk(CCircuitAI* circuit, CCircuitUnit* unit, CCircuitDef* def)
{
	circuit->LearnedBuildAsk(unit, def);
}

static float CCircuitAI_LearnedBuildBoost(CCircuitAI* circuit, CCircuitUnit* unit, CCircuitDef* def)
{
	return circuit->LearnedBuildBoost(unit, def);
}

static int CCircuitAI_LearnedBuildMode(CCircuitAI* circuit)
{
	return circuit->LearnedBuildMode();
}

static float CCircuitAI_LearnedBuildMax(CCircuitAI* circuit)
{
	return circuit->LearnedBuildMax();
}

static bool CCircuitAI_MexAllyBlocked(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos)
{
	if ((def == nullptr) || !circuit->IsAllyAware()) {
		return false;
	}
	if (circuit->GetTerrainManager()->IsZoneAlly(pos)) {
		return true;
	}
	const auto& ids = circuit->GetCallback()->GetFriendlyUnitIdsIn(pos, def->GetExtrRangeM(), false);
	for (ICoreUnit::Id id : ids) {
		CAllyUnit* au = circuit->GetFriendlyUnit(id);
		if ((au != nullptr) && au->GetCircuitDef()->IsMex() && (au->GetUnit()->GetTeam() != circuit->GetTeamId())) {
			return true;
		}
	}
	return false;
}

// apex: ISensorTask::Update's whole test -- a friendly unit (ours or an ally's, frames too) with the same
// sensor within 500 -- so the script stops pricing a radar the task aborts on its first update: 2,111 such
// aborts in one 16-AI benchmark game, each an election and a walk.
static bool CCircuitAI_SensorRedundantAt(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos)
{
	if ((def == nullptr) || !(def->IsRadar() || def->IsSonar())) {
		return false;
	}
	COOAICallback* clb = circuit->GetCallback();
	const auto& ids = clb->GetFriendlyUnitIdsIn(pos, 500.f);
	for (int auId : ids) {
		CCircuitDef* cd = circuit->GetCircuitDef(clb->Unit_GetDefId(auId));
		if ((cd != nullptr) && ((def->IsRadar() && cd->IsRadar()) || (def->IsSonar() && cd->IsSonar()))) {
			return true;
		}
	}
	return false;
}

// apex: IBuilderTask's reach test for a site that is not a defence (UpdatePath, "unreach-safe"): the threat
// there under the hand's bar -- its power, our guns' influence, THREAT_MIN -- and a path within build range.
// The reclaim market priced wrecks this test refuses: 683 aborts in one 16-AI game.
static bool CCircuitAI_BuildSiteSafe(CCircuitAI* circuit, CCircuitUnit* unit, const AIFloat3& pos)
{
	if ((unit == nullptr) || (unit->GetCircuitDef() == nullptr)) {
		return false;
	}
	CCircuitDef* cdef = unit->GetCircuitDef();
	const float bar = std::max(cdef->GetPower(), std::max(THREAT_MIN, circuit->GetAllyDefendInflAt(pos)));
	return circuit->GetTerrainManager()->CanReachAtSafe(unit, pos, cdef->GetBuildDistance(), bar);
}

static bool CCircuitAI_CanDefReachAt(CCircuitAI* circuit, CCircuitDef* cdef,
		const AIFloat3& from, const AIFloat3& to, float range)
{
	if (cdef == nullptr) {
		return false;
	}
	const int mtId = cdef->GetMobileId();
	if (mtId < 0) {
		return true;
	}
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	terrain::SAreaData* areaData = terrainMgr->GetAreaData();
	if ((areaData == nullptr) || (mtId >= (int)areaData->mobileType.size())) {
		return false;
	}
	const int si = terrainMgr->GetSectorIndex(from);
	terrain::SMobileType& mt = areaData->mobileType[mtId];
	if ((si < 0) || (si >= (int)mt.sector.size())) {
		return false;
	}
	terrain::SArea* area = mt.sector[si].area;
	if (area == nullptr) {
		return false;
	}
	return terrainMgr->CanMobileReachAt(area, to, range);
}

// apex: how many of a given enemy def stand within radius of pos -- the
// "count the antinukes covering this spot" primitive, generic on purpose.
// apex: WHAT SHARE OF THE MAP THIS DEF CAN ACTUALLY TRAVERSE, 0-100.
//
// apexearth 2026-09-01, on choosing the ground line: "It depends on the map,
// some maps are full of hills, others are flat. If we're on a mostly flat map
// then we should be picking tanks... Reach and speed are what matter. Tanks can
// be clunky when turning around, but on open flat ground turning around is
// easy."
//
// This is the REACH half, and the engine has already done the work: CircuitAI
// partitions the map per movement type at startup and records percentOfMap for
// every connected area (terrain::SArea). areaLargest is the biggest region the
// type can move around in, so a tank on broken ground reads far below a bot,
// and on open flat ground the two converge -- which is right, because flatness
// does not make tanks better, it stops making them worse.
//
// Preferred over sampling map heights (his other suggestion): max/min/avg
// elevation is the wrong statistic -- a big smooth ramp has a huge range and
// stops nothing, a field of small ridges has a small range and stops
// everything -- and a slope grid would be us re-deriving, against a bar we
// picked, what the pathfinder has already decided using the unit's own
// movement class.
static float CCircuitAI_DefMapCoverage(CCircuitAI* circuit, CCircuitDef* cdef)
{
	if (cdef == nullptr) {
		return 0.f;
	}
	const int mtId = cdef->GetMobileId();
	if (mtId < 0) {
		return 100.f;   // immobile or flying: the whole map is available
	}
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	terrain::SAreaData* areaData = terrainMgr->GetAreaData();
	if ((areaData == nullptr) || (mtId >= (int)areaData->mobileType.size())) {
		return 0.f;
	}
	const terrain::SArea* a = areaData->mobileType[mtId].areaLargest;
	return (a != nullptr) ? a->percentOfMap : 0.f;
}

static int CCircuitAI_CountEnemyDefNear(CCircuitAI* circuit, int defId,
		const AIFloat3& pos, float radius)
{
	int n = 0;
	const float sqR = radius * radius;
	for (const auto& kv : circuit->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		if ((e == nullptr) || e->IsHidden()) {
			continue;
		}
		CCircuitDef* edef = e->GetCircuitDef();
		if ((edef != nullptr) && (edef->GetId() == defId)
			&& (e->GetPos().SqDistance2D(pos) < sqR))
		{
			++n;
		}
	}
	return n;
}

// apex: what the enemy buildings we know of deal a second to one armour class at a point: every standing gun
// whose surface reach covers it. The enemy groups the script reads hold mobile units only.
static float CCircuitAI_GetEnemyStaticDpsAt(CCircuitAI* circuit, const AIFloat3& pos, int armor)
{
	float dps = 0.f;
	for (const auto& kv : circuit->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		if ((e == nullptr) || e->IsHidden()) {
			continue;
		}
		CCircuitDef* edef = e->GetCircuitDef();
		if ((edef == nullptr) || edef->IsMobile()) {
			continue;
		}
		const float reach = edef->GetAutoRange(CCircuitDef::RangeType::LAND);
		if ((reach > 0.f) && (e->GetPos().SqDistance2D(pos) < reach * reach)) {
			dps += edef->GetDpsVs(armor);
		}
	}
	return dps;
}

// apex: the enemy cluster model, read-only. Index bounds-checked because the
// group vector changes between updates.
static int CEnemyManager_GetEnemyGroupCount(CEnemyManager* mgr)
{
	return (int)mgr->GetEnemyGroups().size();
}

static AIFloat3 CEnemyManager_GetEnemyGroupPos(CEnemyManager* mgr, int i)
{
	const auto& groups = mgr->GetEnemyGroups();
	return ((i >= 0) && (i < (int)groups.size())) ? groups[i].pos : AIFloat3(-RgtVector);
}

static float CEnemyManager_GetEnemyGroupCost(CEnemyManager* mgr, int i)
{
	const auto& groups = mgr->GetEnemyGroups();
	return ((i >= 0) && (i < (int)groups.size())) ? groups[i].cost : 0.f;
}

static float CEnemyManager_GetEnemyGroupRange(CEnemyManager* mgr, int i)
{
	return mgr->GetEnemyGroupRange(i);
}

static int CEnemyManager_GetEnemyGroupUnitCount(CEnemyManager* mgr, int i)
{
	return mgr->GetEnemyGroupUnitCount(i);
}

static int CEnemyManager_GetEnemyGroupUnitDef(CEnemyManager* mgr, int i, int k)
{
	return (int)mgr->GetEnemyGroupUnitDef(i, k);
}

static bool CEnemyManager_GetEnemyGroupUnitSeen(CEnemyManager* mgr, int i, int k)
{
	return mgr->GetEnemyGroupUnitSeen(i, k);
}

static AIFloat3 CEnemyManager_GetEnemyGroupUnitPos(CEnemyManager* mgr, int i, int k)
{
	return mgr->GetEnemyGroupUnitPos(i, k);
}

// apex: one registered enemy by registry index (foemem.as). Los is the raw
// mask: 1 LOS, 2 radar, 4 hidden (its tile seen empty), 8 neutral/ignored,
// 32 dying, 64 dead; -1 when the slot is gone.
static int CEnemyManager_GetEnemyUnitTotal(CEnemyManager* mgr)
{
	return mgr->GetEnemyUnitTotal();
}

static int CEnemyManager_GetEnemyUnitIdAt(CEnemyManager* mgr, int idx)
{
	CEnemyUnit* e = mgr->GetEnemyUnitAt(idx);
	return (e != nullptr) ? (int)e->GetId() : -1;
}

static int CEnemyManager_GetEnemyUnitLosAt(CEnemyManager* mgr, int idx)
{
	CEnemyUnit* e = mgr->GetEnemyUnitAt(idx);
	return (e != nullptr) ? (int)e->GetData().losStatus : -1;
}

// the shield charge last seen (a player sees the dome's bar); its full charge before it was ever seen
static float CEnemyManager_GetEnemyUnitShieldAt(CEnemyManager* mgr, int idx)
{
	CEnemyUnit* e = mgr->GetEnemyUnitAt(idx);
	return (e != nullptr) ? e->GetShieldPower() : -1.f;
}

static int CEnemyManager_GetEnemyUnitDefAt(CEnemyManager* mgr, int idx)
{
	CEnemyUnit* e = mgr->GetEnemyUnitAt(idx);
	return ((e != nullptr) && (e->GetCircuitDef() != nullptr)) ? (int)e->GetCircuitDef()->GetId() : 0;
}

static AIFloat3 CEnemyManager_GetEnemyUnitPosAt(CEnemyManager* mgr, int idx)
{
	CEnemyUnit* e = mgr->GetEnemyUnitAt(idx);
	return (e != nullptr) ? e->GetPos() : AIFloat3(-RgtVector);
}

static AIFloat3 CEnemyManager_GetEnemyUnitVelAt(CEnemyManager* mgr, int idx)
{
	CEnemyUnit* e = mgr->GetEnemyUnitAt(idx);
	return (e != nullptr) ? e->GetVel() * FRAMES_PER_SEC : AIFloat3(0.f, 0.f, 0.f);
}

static int CEnemyManager_GetEnemyUnitSeenAt(CEnemyManager* mgr, int idx)
{
	CEnemyUnit* e = mgr->GetEnemyUnitAt(idx);
	return (e != nullptr) ? e->GetSeenFrame() : -1;
}

static int CEnemyManager_GetEnemyUnitLos(CEnemyManager* mgr, int unitId)
{
	CEnemyUnit* e = mgr->GetEnemyUnit(unitId);
	return (e != nullptr) ? (int)e->GetData().losStatus : -1;
}

static float CEnemyManager_GetEnemyGroupVel(CEnemyManager* mgr, int i)
{
	const auto& groups = mgr->GetEnemyGroups();
	return ((i >= 0) && (i < (int)groups.size())) ? groups[i].vel : 0.f;
}

static AIFloat3 CEnemyManager_GetEnemyGroupVelVec(CEnemyManager* mgr, int i)
{
	const auto& groups = mgr->GetEnemyGroups();
	return ((i >= 0) && (i < (int)groups.size())) ? groups[i].velVec : AIFloat3(0.f, 0.f, 0.f);
}

// apex: for a script-driven D-gun raid (commander cloaks in and D-guns a
// target when energy allows -- apexearth's request). CmdCloak already exists
// on CCircuitUnit (used natively by RetreatTask's own cloak-on-retreat
// logic) but was never exposed to script. PushDGun wraps PushDGunAct +
// CDGunAction -- once pushed, CDGunAction's own Update() handles target
// selection, line-of-sight, and firing every few ticks entirely on its own
// (DGunAction.cpp), including its own energy-affordability check
// (IsDGunReady). Script only needs to get the unit close enough and push
// this once; it does not need to pick or track a target itself.
static void CCircuitUnit_CmdCloak(CCircuitUnit* unit, bool state)
{
	if (StockDropUnit(unit, "cloak")) {
		return;
	}
	unit->CmdCloak(state);
}

static void CCircuitUnit_PushDGun(CCircuitUnit* unit, float range)
{
	unit->PushDGunAct(new CDGunAction(unit, range));
}

// apex: what the commander decision reads of his D-gun. All guarded: a unit
// without one answers "none" (IsDGunReady dereferences the weapon).
static bool CCircuitUnit_DGunReady(CCircuitUnit* unit, int frame, float energy)
{
	return unit->HasDGun() && unit->IsDGunReady(frame, energy);
}

static float CCircuitUnit_DGunCostE(CCircuitUnit* unit)
{
	return unit->HasDGun() ? unit->GetDGunCostE() : 0.f;
}

static float CCircuitUnit_DGunRange(CCircuitUnit* unit)
{
	return unit->HasDGun() ? unit->GetDGunRange() : 0.f;
}

static float CCircuitUnit_DGunAoe(CCircuitUnit* unit)
{
	CWeaponDef* wd = unit->GetCircuitDef()->GetDGunDef();
	return (unit->HasDGun() && (wd != nullptr)) ? wd->GetAoe() : 0.f;
}

// elmos per second
static float CCircuitUnit_DGunSpeed(CCircuitUnit* unit)
{
	CWeaponDef* wd = unit->GetCircuitDef()->GetDGunDef();
	return (unit->HasDGun() && (wd != nullptr)) ? wd->GetDef()->GetProjectileSpeed() * FRAMES_PER_SEC : 0.f;
}

// seconds between shots
static float CCircuitUnit_DGunReload(CCircuitUnit* unit)
{
	CWeaponDef* wd = unit->GetCircuitDef()->GetDGunDef();
	return (unit->HasDGun() && (wd != nullptr)) ? wd->GetDef()->GetReload() : 0.f;
}

static void CCircuitUnit_SetDGunClose(CCircuitUnit* unit, bool v)
{
	unit->SetDGunClose(v);
}

static int CCircuitUnit_DGunOrders(CCircuitUnit* unit)
{
	return unit->GetDGunOrders();
}

static void CCircuitUnit_CmdRepeat(CCircuitUnit* unit, bool repeat)
{
	unit->CmdRepeat(repeat);
}

// apex: BAR's builder priority (unit_builder_priority.lua): 0 = low, a
// builder that only draws what the others leave; 1 = high. The script sets
// it per builder from what the builder is building; CCircuitUnit skips a
// repeat of the same value.
static void CCircuitUnit_CmdBARPriority(CCircuitUnit* unit, float value)
{
	unit->CmdBARPriority(value);
}

// HOW MANY BUILD ORDERS THIS UNIT ALREADY HAS QUEUED, all defs or one.
//
// Without this every script-side view of a factory's queue is a guess. Nothing
// in the bound surface reads it -- CFactoryManager::GetTasks is not registered
// either -- so a quota that must not re-order what is already ordered had no
// way to tell, and each way of inferring it failed differently.
//
// A build order carries the NEGATIVE unitDefId as its command id, which is how a
// queued build is told from a move or a wait.
//
// THIS IS NOT THE WIDGET'S READ, AND THE DIFFERENCE IS THE WHOLE PROBLEM. BAR's
// Quota Mode widget runs inside the game: its Spring.GiveOrderToUnit lands
// before its next Spring.GetFactoryCommands. An AI order does not --
// CAICallback::GiveOrder only does clientNet->Send(SendAICommand(...)), so the
// order is applied when that message is consumed, and at benchmark sim speed
// that is ~45 sim-seconds later. This call answers what the engine has APPLIED,
// never what we have SENT. Anything throttling on it must keep its own count of
// what is outstanding. See docs/traps.md (S45).
// THE WHOLE COMMAND QUEUE, not just the build orders. CountQueued below filters
// to negative cmdIds, which is right for a factory and blind for a builder: a
// constructor walking to a site holds a MOVE, and a positive id is invisible to
// it. "The commander is standing around" is a claim about THIS number being
// zero, and until it was readable the claim could only be inferred from the
// synced gadget, which cannot say what the AI thought it was doing at the time.
static int CCircuitUnit_CmdQueueSize(CCircuitUnit* unit)
{
	int n = 0;
	auto commands = unit->GetUnit()->GetCurrentCommands();
	for (springai::Command* cmd : commands) {
		++n;
		delete cmd;
	}
	return n;
}

static int CCircuitUnit_CountQueued(CCircuitUnit* unit, CCircuitDef* buildDef)
{
	const int wanted = (buildDef == nullptr)
			? 0 : -buildDef->GetId();
	int n = 0;
	auto commands = unit->GetUnit()->GetCurrentCommands();
	for (springai::Command* cmd : commands) {
		const int id = cmd->GetId();
		if ((id < 0) && ((wanted == 0) || (id == wanted))) {
			++n;
		}
		delete cmd;
	}
	return n;
}

// Queue `count` of `buildDef` on a factory directly, the way a player does:
// one standing queue, appended with SHIFT, left alone to run. CRecruitTask is
// the other way -- one task per unit, and its Finish() calls Cancel(), which
// CmdRemoves every build order left on the factory. The two cannot coexist on
// the same factory: whichever unit finishes first wipes the rest of the queue.
// `replace` issues the first order with no options, which REPLACES the
// factory's queue; the rest append. That is how a player lays down a fresh
// queue, and it means no separate clear command is needed.
//
// SHIFT MULTIPLIES BY FIVE, so `count` here is 5x the units asked for.
// CFactoryCAI::GetCountMultiplierFromOptions (rts/Sim/Units/CommandAI/
// FactoryCAI.cpp:146) is `if (opts & SHIFT_KEY) ret *= 5; if (opts &
// CONTROL_KEY) ret *= 20;` and runs on every append. CmdInsertBuild carries
// neither and is the call to use; nothing calls this one.
static void CCircuitUnit_CmdBuildUnit(CCircuitUnit* unit, CCircuitDef* buildDef,
		int count, bool replace)
{
	if ((buildDef == nullptr) || (count <= 0)) {
		return;
	}
	const AIFloat3 pos = unit->GetPos(0);
	for (int i = 0; i < count; ++i) {
		const short opts = ((i == 0) && replace)
				? 0 : UNIT_COMMAND_OPTION_SHIFT_KEY;
		unit->CmdBuild(buildDef, pos, UNIT_NO_FACING, opts);
	}
}

// apex: a SHIFT-appended build order for a MOBILE builder -- the primitive a
// human's shift-queue is made of. FactoryCAI's x5 SHIFT multiplier does not
// apply to mobile CommandAI, so one call is one queued building. The caller
// owns the consequences: a non-shift order from any task Execute() wipes the
// queue, so append only after the current build has started and hold the
// unit from re-election while the queue runs (script/builder chain rule).
static void CCircuitUnit_CmdBuildQueuedAt(CCircuitUnit* unit, CCircuitDef* buildDef,
		const AIFloat3& pos)
{
	if (buildDef == nullptr) {
		return;
	}
	unit->CmdBuild(buildDef, pos, UNIT_NO_FACING, UNIT_COMMAND_OPTION_SHIFT_KEY);
}

// apex: in-game chat from script -- the same call SetupManager's welcome
// message uses. For role announcements a spectator can actually see
// (apexearth could not tell which player held the eco/tech role from
// watching; the infolog line is invisible in-game).
// apex: a message to the unsynced LuaRules (RecvSkirmishAIMessage) -- the dev_ai_thoughts panel reads it
static void CCircuitAI_SendToLua(CCircuitAI* circuit, const std::string& msg)
{
	if (circuit->GetLua() != nullptr) {
		circuit->GetLua()->CallRules(msg.c_str(), msg.size());
	}
}

static void CCircuitAI_SendChat(CCircuitAI* circuit, const std::string& msg)
{
	circuit->GetGame()->SendTextMessage(msg.c_str(), 0);
}

static AIFloat3 CEnemyManager_GetEnemyPos(CEnemyManager* mgr)
{
	return mgr->GetEnemyPos();
}

static AIFloat3 CEnemyManager_GetEnemyStructPos(CEnemyManager* mgr)
{
	return mgr->GetEnemyStructPos();
}

static float CEnemyManager_GetEnemyStructCost(CEnemyManager* mgr)
{
	return mgr->GetEnemyStructCost();
}

static float CEnemyManager_GetEnemyStructCostAt(CEnemyManager* mgr, const AIFloat3& pos, float radius)
{
	return mgr->GetEnemyStructCostAt(pos, radius);
}

static float CCircuitAI_GetUnitThreatAt(CCircuitAI* circuit, CCircuitUnit* unit, const AIFloat3& pos)
{
	return circuit->GetUnitThreatAt(unit, pos);
}

static float CCircuitAI_GetBuilderThreatAt(CCircuitAI* circuit, const AIFloat3& pos)
{
	return circuit->GetBuilderThreatAt(pos);
}

// The threat the builder's safe-reach test refuses a site on (CanReachAtSafe):
// the surface threat, clamped on-map -- the map's assert is compiled out of
// a release build and an off-map read is a wild index.
static float CCircuitAI_GetThreatAt(CCircuitAI* circuit, const AIFloat3& pos)
{
	if ((pos.x < 0.f) || (pos.z < 0.f)
		|| (pos.x >= CTerrainManager::GetTerrainWidth())
		|| (pos.z >= CTerrainManager::GetTerrainHeight()))
	{
		return 0.f;
	}
	CMapManager* mm = circuit->GetMapManager();
	if ((mm == nullptr) || (mm->GetThreatMap() == nullptr)) {
		return 0.f;
	}
	return mm->GetThreatMap()->GetThreatAt(pos);
}

static float CCircuitAI_GetEnemyCostAt(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	return circuit->GetEnemyCostAt(pos, radius);
}

// One ray over the territory mask and the builder threat map: see
// CMapManager::TerritoryRay. edge/safe/metAt are this ray's answers, flags
// 1 = met them, 2 = left the map.
static void CCircuitAI_TerritoryRay(CCircuitAI* circuit, const AIFloat3& from, const AIFloat3& dir,
		float step, int n, float maxD, float bar, bool stopAtOursEnd,
		float* edge, float* safe, float* metAt, int* flags)
{
	float e = 0.f, sf = 0.f, m = 0.f;
	int fl = 0;
	if ((circuit->GetMapManager() != nullptr) && (n > 0)) {
		circuit->GetMapManager()->TerritoryRay(from, dir, step, n, maxD, bar, stopAtOursEnd, e, sf, m, fl);
	}
	if (edge != nullptr) *edge = e;
	if (safe != nullptr) *safe = sf;
	if (metAt != nullptr) *metAt = m;
	if (flags != nullptr) *flags = fl;
}

static int CCircuitAI_GetTerritoryAt(CCircuitAI* circuit, const AIFloat3& pos)
{
	return circuit->GetTerritoryAt(pos);
}

static int CCircuitAI_GetTerritoryVersion(CCircuitAI* circuit)
{
	return circuit->GetTerritoryVersion();
}

static void CCircuitAI_SetTerritoryBars(CCircuitAI* circuit, float allyFrac, float foeFrac)
{
	if (circuit->GetMapManager() != nullptr) {
		circuit->GetInflMap()->SetTerritoryBars(allyFrac, foeFrac);
	}
}

static void CCircuitAI_GetTerritoryBars(CCircuitAI* circuit, float* allyBar, float* foeBar)
{
	const bool has = (circuit->GetMapManager() != nullptr);
	if (allyBar != nullptr) *allyBar = has ? circuit->GetInflMap()->GetTerritoryAllyBar() : 0.f;
	if (foeBar != nullptr) *foeBar = has ? circuit->GetInflMap()->GetTerritoryFoeBar() : 0.f;
}

static int CCircuitAI_GetWreckFieldVersion(CCircuitAI* circuit)
{
	return circuit->GetWreckFieldVersion();
}

// The same envelope the rez-bot guard walks bots out of (BuilderManager's
// UpdateRezGuard), so an election refuses the ground the reflex is leaving.
static float CCircuitAI_EnemyReachSlack(CCircuitAI* circuit, const AIFloat3& pos, float reactS)
{
	return circuit->GetEnemyReachSlack(pos, reactS, nullptr);
}

static float CCircuitAI_GetFieldWorkAt(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	return circuit->GetFieldWorkAt(pos, radius);
}

// Metal of missing hit points over our mobile units: what a repairer has to do.
static float CCircuitAI_GetOwnRepairM(CCircuitAI* circuit)
{
	float m = 0.f;
	for (const auto& kv : circuit->GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		if ((u == nullptr) || (u->GetCircuitDef() == nullptr) || !u->GetCircuitDef()->IsMobile()) {
			continue;
		}
		const float hp = u->GetHealthPercent();
		if (hp < 0.99f) {
			m += (1.f - hp) * u->GetCircuitDef()->GetCostM();
		}
	}
	return m;
}

// our team's and allies' metal within radius, every kind: CSuperTask::AimAtStructure's own-fire guard, for the battery
// director (brain/lrpc.as)
static float CCircuitAI_GetFriendlyCostIn(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	if (!utils::is_valid(pos) || (radius <= 0.f)) {
		return 0.f;
	}
	circuit->UpdateFriendlyUnits();
	auto& units = circuit->GetCallback()->GetFriendlyUnitsIn(pos, radius);
	float cost = 0.f;
	for (springai::Unit* u : units) {
		CAllyUnit* au = (u != nullptr) ? circuit->GetFriendlyUnit(u) : nullptr;
		if ((au != nullptr) && (au->GetCircuitDef() != nullptr)) {
			cost += au->GetCircuitDef()->GetCostM();
		}
	}
	utils::free(units);
	return cost;
}

// allied (other teams', not ours) metal a blast would kill: each unit by its distance from the centre (linear falloff to the
// edge) against its current health, as nukes.as KilledM prices theirs (11-24 scenario: full cost in radius vetoed strikes
// that harmed no one and kept ones that killed the allies)
static float CCircuitAI_GetAllyBlastM(CCircuitAI* circuit, const AIFloat3& pos, float radius, float damage)
{
	if (!utils::is_valid(pos) || (radius <= 0.f) || (damage <= 0.f)) {
		return 0.f;
	}
	circuit->UpdateFriendlyUnits();
	auto& units = circuit->GetCallback()->GetFriendlyUnitsIn(pos, radius);
	float m = 0.f;
	for (springai::Unit* u : units) {
		CAllyUnit* au = (u != nullptr) ? circuit->GetFriendlyUnit(u) : nullptr;
		if ((au == nullptr) || (au->GetCircuitDef() == nullptr) || (u->GetTeam() == circuit->GetTeamId())) {
			continue;
		}
		const float d = au->GetPos(circuit->GetLastFrame()).distance2D(pos);
		if (d >= radius) {
			continue;
		}
		const float dmg = damage * (1.f - d / radius);
		const float hp = std::max(u->GetHealth(), 1.f);
		m += au->GetCircuitDef()->GetCostM() * std::min(1.f, dmg / hp);
	}
	utils::free(units);
	return m;
}

static float CCircuitAI_GetWreckValueAt(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	return circuit->GetWreckValueAt(pos, radius);
}

static AIFloat3 CCircuitAI_GetBestRezPos(CCircuitAI* circuit, const AIFloat3& pos, float radius, float minCost)
{
	return circuit->GetBestRezPos(pos, radius, minCost);
}

static AIFloat3 CCircuitAI_GetBestWreckPos(CCircuitAI* circuit, const AIFloat3& pos, float radius, float minMetal)
{
	return circuit->GetBestWreckPos(pos, radius, minMetal);
}

static AIFloat3 CCircuitAI_FindBuildSiteNear(CCircuitAI* circuit, CCircuitDef* def,
		const AIFloat3& pos, float radius)
{
	return circuit->FindBuildSiteNear(def, pos, radius);
}

static void CCircuitAI_ReserveZone(CCircuitAI* circuit, float x1, float z1, float x2, float z2, CCircuitDef* allow)
{
	circuit->GetTerrainManager()->AddZone(x1, z1, x2, z2, (allow != nullptr) ? allow->GetId() : -1);
}

static void CCircuitAI_ClearZones(CCircuitAI* circuit)
{
	circuit->GetTerrainManager()->ClearZones();
}

static bool CCircuitAI_CanPlaceCell(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos, AIFloat3& outCell)
{
	return circuit->CanPlaceCell(def, pos, outCell);
}

static void CCircuitAI_SetBaseGrid(CCircuitAI* circuit, const AIFloat3& anchor,
		const AIFloat3& fwd, float cell, float lanePitch, float laneHalf, float range)
{
	circuit->SetBaseGrid(anchor, fwd, cell, lanePitch, laneHalf, range);
}

// apex: THE ROAD C++ REFUSED IS STILL HOT (his 10-22 game: one con re-elected the same far T1 lab 74 times in
// five minutes, each refused for a hot road a second later -- the script's own trip risk read that road as safe).
// True while `site` is within 512 of the last refused road's end and its hottest square is still over the bar
// it was refused at: a live read, no clock (his ruling: a hot road is never banned for minutes).
static bool CCircuitUnit_HotRoadTo(CCircuitUnit* unit, const AIFloat3& site)
{
	if ((unit == nullptr) || (unit->hotRoadEnd.x < 0.f) || (unit->hotRoadEnd.SqDistance2D(site) > SQUARE(512.f))) {
		return false;
	}
	ITaskModule* mgr = unit->GetManager();
	if (mgr == nullptr) {
		return false;
	}
	CThreatMap* tm = mgr->GetCircuit()->GetThreatMap();
	tm->SetThreatType(unit);
	if (tm->GetThreatAt(unit, unit->hotRoadAt) > unit->hotRoadBar) {
		return true;
	}
	unit->hotRoadEnd.x = -1.f;
	return false;
}

// ...and another hand's refusal there: 11 armck walked one by one into the same refused road on Isthmus (10-23).
// It holds while the refused road's hot square is over THIS hand's bar and within 600 of its own straight road.
static void CCircuitUnit_SetScriptFree(CCircuitUnit* unit, bool free)
{
	if (unit != nullptr) {
		unit->scriptFree = free;
	}
}

static bool CCircuitUnit_HotRoadToTeam(CCircuitUnit* unit, const AIFloat3& site)
{
	if (CCircuitUnit_HotRoadTo(unit, site)) {
		return true;
	}
	ITaskModule* mgr = (unit != nullptr) ? unit->GetManager() : nullptr;
	if ((mgr == nullptr) || (unit->GetCircuitDef() == nullptr)) {
		return false;
	}
	CCircuitAI* circuit = mgr->GetCircuit();
	const AIFloat3 from = unit->GetPos(circuit->GetLastFrame());
	const float bar = std::max(unit->GetCircuitDef()->GetPower(), std::max(THREAT_MIN, circuit->GetAllyDefendInflAt(site)));
	CThreatMap* tm = circuit->GetThreatMap();
	bool typed = false;
	for (const CCircuitAI::SHotRoad& h : circuit->hotRoads) {
		if ((h.end.x < 0.f) || (h.end.SqDistance2D(site) > SQUARE(512.f))) {
			continue;
		}
		const AIFloat3 d = site - from;
		const float len2 = d.x * d.x + d.z * d.z;
		float t = (len2 > 1.f) ? (((h.at.x - from.x) * d.x + (h.at.z - from.z) * d.z) / len2) : 0.f;
		t = std::min(1.f, std::max(0.f, t));
		const AIFloat3 onRoad(from.x + d.x * t, 0.f, from.z + d.z * t);
		if (onRoad.SqDistance2D(h.at) > SQUARE(600.f)) {
			continue;
		}
		if (!typed) {
			tm->SetThreatType(unit);
			typed = true;
		}
		if (tm->GetThreatAt(unit, h.at) > bar) {
			return true;
		}
	}
	return false;
}

// Our streets or an in-process ally's (CCircuitAI::IsInBaseLane): the lanes the script cannot see.
static bool CCircuitAI_InAnyBaseLane(CCircuitAI* circuit, const AIFloat3& pos)
{
	return circuit->IsInBaseLane(pos);
}

// The def's lattice cell nearest `pos`, exactly as the builder task will snap
// it. Script walks that used their own pitch from an unsnapped origin sat
// half a cell off the cells C++ chose.
static AIFloat3 CCircuitAI_SnapToLattice(CCircuitAI* circuit, CCircuitDef* cdef, const AIFloat3& pos)
{
	AIFloat3 out;
	if (circuit->SnapToBaseGrid(pos, out, cdef, circuit->GetBaseGridFacing(pos))) {
		return out;
	}
	return pos;
}

static AIFloat3 CSetupManager_GetBasePos(CSetupManager* mgr)
{
	return mgr->GetBasePos();
}

static AIFloat3 CSetupManager_GetLanePos(CSetupManager* mgr)
{
	return mgr->GetLanePos();
}

static AIFloat3 CSetupManager_GetEnemyBoxCentre(CSetupManager* mgr)
{
	return mgr->GetEnemyBoxCentre();
}

static void CSetupManager_SetFoeBase(CSetupManager* mgr, const AIFloat3& p)
{
	mgr->SetFoeBase(p);
}

// Where the army HOLDS. CMilitaryManager::FillFrontPos picks the metal cluster
// nearest lanePos and hands back that cluster's defence points, so this is the
// one lever that decides whether the army stands at the front of the base or in
// the middle of it.
static void CSetupManager_SetLanePos(CSetupManager* mgr, const AIFloat3& pos)
{
	mgr->SetLanePos(pos);
}

static AIFloat3 CCircuitAI_GetChokePointPos(CCircuitAI* circuit, int idx)
{
	return circuit->GetChokePointPos(idx);
}

static bool CCircuitAI_GetChokePointEnds(CCircuitAI* circuit, int idx, AIFloat3& outEnd1, AIFloat3& outEnd2)
{
	return circuit->GetChokePointEnds(idx, outEnd1, outEnd2);
}

static bool CCircuitAI_GetAttackHotspot(CCircuitAI* circuit, AIFloat3& outPos, float& outWeight)
{
	return circuit->GetAttackHotspot(outPos, outWeight);
}

static bool CCircuitAI_GetBlockedBuildPos(CCircuitAI* circuit, AIFloat3& outPos)
{
	return circuit->GetBlockedBuildPos(outPos);
}

static bool CCircuitAI_PopBlockedBuild(CCircuitAI* circuit, AIFloat3& outPos, int& outDef)
{
	return circuit->PopBlockedBuild(outPos, outDef);
}

static int CCircuitAI_GetBlockedBuildDef(CCircuitAI* circuit)
{
	return circuit->GetBlockedBuildDef();
}

static CScriptArray* CCircuitAI_GetOwnUnitsOfDef(CCircuitAI* circuit, CCircuitDef* def,
		const AIFloat3& pos, float radius)
{
	const std::vector<CCircuitUnit*> found = circuit->GetOwnUnitsOfDef(def, pos, radius);
	asITypeInfo* at = UnitArrayType();
	if (at == nullptr) {
		return nullptr;   // engine gone or no active context: no array to make
	}
	CScriptArray* arr = CScriptArray::Create(at, found.size());
	asUINT i = 0;
	for (CCircuitUnit* unit : found) {
		arr->SetValue(i++, &unit);
	}
	return arr;
}

// apex: a reclaim the script ordered by hand, so no turret is assigned to
// repair the target while it is being eaten (CFactoryManager::CreateAssistTask).
static void CCircuitAI_MarkReclaim(CCircuitAI* circuit, CCircuitUnit* target, int frames)
{
	if ((target == nullptr) || target->IsDead()) {
		return;
	}
	circuit->GetBuilderManager()->MarkReclaim(target->GetId(), circuit->GetLastFrame() + frames);
}

// apex: every turret of ours that reaches `target` is put on one task eating it,
// so neither its own repair/assist task nor the repair hunt re-commands it.
// `share` is how many targets this pass still has to serve: the free turrets
// are split between them, nearest first, and a turret already eating a live
// target is left on it. Returns how many were sent.
static int CCircuitAI_TurretsReclaim(CCircuitAI* circuit, CCircuitUnit* target, int frames, int share)
{
	if ((target == nullptr) || target->IsDead()) {
		return 0;
	}
	const int frame = circuit->GetLastFrame();
	circuit->GetBuilderManager()->MarkReclaim(target->GetId(), frame + frames);
	CFactoryManager* factoryMgr = circuit->GetFactoryManager();
	const AIFloat3& tp = target->GetPos(frame);
	const float tr = target->GetCircuitDef()->GetDef()->GetRadius();
	IUnitTask* task = nullptr;
	int sent = 0;
	std::vector<CCircuitUnit*> hands;
	for (auto& kv : circuit->GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		if ((u == nullptr) || (u == target) || u->IsDead()) {
			continue;
		}
		CCircuitDef* d = u->GetCircuitDef();
		if (d->IsMobile() || !d->IsAbleToReclaim() || d->IsBuilder() || (d->GetBuildDistance() <= 0.f)) {
			continue;
		}
		IUnitTask* cur = u->GetTask();
		if ((cur == nullptr) || (cur->GetManager() != factoryMgr) || (dynamic_cast<CSReclaimEnemyTask*>(cur) != nullptr)) {
			continue;
		}
		if ((cur->GetType() == IUnitTask::Type::FACTORY)
			&& (static_cast<IBuilderTask*>(cur)->GetBuildType() == IBuilderTask::BuildType::RECLAIM))
		{
			CCircuitUnit* eating = static_cast<IBuilderTask*>(cur)->GetTarget();
			if ((eating != nullptr) && (circuit->GetTeamUnit(eating->GetId()) == eating)) {
				continue;
			}
		}
		if (u->GetPos(frame).distance2D(tp) > d->GetBuildDistance() + tr) {
			continue;
		}
		hands.push_back(u);
	}
	std::sort(hands.begin(), hands.end(), [frame, &tp](CCircuitUnit* a, CCircuitUnit* b) {
		return a->GetPos(frame).SqDistance2D(tp) < b->GetPos(frame).SqDistance2D(tp);
	});
	const size_t take = (hands.size() + size_t(std::max(1, share)) - 1) / size_t(std::max(1, share));
	if (hands.size() > take) {
		hands.resize(take);
	}
	for (CCircuitUnit* u : hands) {
		if (task == nullptr) {
			task = factoryMgr->Enqueue(TaskS::ReclaimUnit(IBuilderTask::Priority::HIGH, target, frames));
		}
		factoryMgr->AssignTask(u, task);
		++sent;
	}
	return sent;
}

// apex: every free turret of ours in reach of a teammate's building eats it (CSReclaimAllyTask), split `share` ways
// as TurretsReclaim is; returns how many were sent
static int CCircuitAI_TurretsReclaimAlly(CCircuitAI* circuit, int allyId, int frames, int share)
{
	circuit->UpdateFriendlyUnits();
	CAllyUnit* target = circuit->GetFriendlyUnit(allyId);
	if ((target == nullptr) || (target->GetUnit() == nullptr) || (circuit->GetTeamUnit(allyId) != nullptr)) {
		static std::map<int, int> nNo;
		if (nNo[circuit->GetTeamId()]++ < 5) {
			circuit->LOG("apex: allyeat-none t=%i id=%i why=%s", circuit->GetTeamId(), allyId,
					(target == nullptr) ? "no-friendly" : ((target->GetUnit() == nullptr) ? "no-unit" : "ours"));
		}
		return 0;
	}
	const int frame = circuit->GetLastFrame();
	circuit->GetBuilderManager()->MarkReclaim(allyId, frame + frames);
	CFactoryManager* factoryMgr = circuit->GetFactoryManager();
	const AIFloat3& tp = target->GetPos(frame);
	const float tr = target->GetCircuitDef()->GetDef()->GetRadius();
	std::vector<CCircuitUnit*> hands;
	for (auto& kv : circuit->GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		if ((u == nullptr) || u->IsDead()) {
			continue;
		}
		CCircuitDef* d = u->GetCircuitDef();
		if (d->IsMobile() || !d->IsAbleToReclaim() || d->IsBuilder() || (d->GetBuildDistance() <= 0.f)) {
			continue;
		}
		IUnitTask* cur = u->GetTask();
		if ((cur == nullptr) || (cur->GetManager() != factoryMgr) || (dynamic_cast<CSReclaimEnemyTask*>(cur) != nullptr)) {
			continue;
		}
		if (dynamic_cast<CSReclaimAllyTask*>(cur) != nullptr) {
			continue;   // already eating a teammate's building
		}
		if ((cur->GetType() == IUnitTask::Type::FACTORY)
			&& (static_cast<IBuilderTask*>(cur)->GetBuildType() == IBuilderTask::BuildType::RECLAIM))
		{
			CCircuitUnit* eating = static_cast<IBuilderTask*>(cur)->GetTarget();
			if ((eating != nullptr) && (circuit->GetTeamUnit(eating->GetId()) == eating)) {
				continue;
			}
		}
		if (u->GetPos(frame).distance2D(tp) > d->GetBuildDistance() + tr) {
			continue;
		}
		hands.push_back(u);
	}
	if (hands.empty()) {
		// why no hand: the nearest of our turrets, its reach, and what it was doing (crowd12: 1 eat against 42 asks)
		static std::map<int, int> nEmpty;
		if (nEmpty[circuit->GetTeamId()]++ < 8) {
			float best = 1e9f, reach = 0.f;
			int tasked = -1;
			for (auto& kv : circuit->GetTeamUnits()) {
				CCircuitUnit* u = kv.second;
				if ((u == nullptr) || u->IsDead() || u->GetCircuitDef()->IsMobile() || u->GetCircuitDef()->IsBuilder()
					|| !u->GetCircuitDef()->IsAbleToReclaim() || (u->GetCircuitDef()->GetBuildDistance() <= 0.f)) {
					continue;
				}
				const float dd = u->GetPos(frame).distance2D(tp);
				if (dd < best) {
					best = dd;
					reach = u->GetCircuitDef()->GetBuildDistance() + tr;
					IUnitTask* cur = u->GetTask();
					tasked = (cur == nullptr) ? 0 : ((cur->GetManager() != factoryMgr) ? 1 : 2);
				}
			}
			circuit->LOG("apex: allyeat-none t=%i id=%i %s why=no-hand nearestTurret=%.0f reach=%.0f task=%i",
					circuit->GetTeamId(), allyId, target->GetCircuitDef()->GetDef()->GetName(), best, reach, tasked);
		}
		return 0;
	}
	std::sort(hands.begin(), hands.end(), [frame, &tp](CCircuitUnit* a, CCircuitUnit* b) {
		return a->GetPos(frame).SqDistance2D(tp) < b->GetPos(frame).SqDistance2D(tp);
	});
	const size_t take = (hands.size() + size_t(std::max(1, share)) - 1) / size_t(std::max(1, share));
	if (hands.size() > take) {
		hands.resize(take);
	}
	IUnitTask* task = nullptr;
	int sent = 0;
	for (CCircuitUnit* u : hands) {
		if (task == nullptr) {
			task = factoryMgr->Enqueue(TaskS::ReclaimAlly(IBuilderTask::Priority::HIGH, allyId, tp, frames));
		}
		factoryMgr->AssignTask(u, task);
		++sent;
	}
	return sent;
}

static asITypeInfo* FloatArrayType();

// apex: a turret held on a reclaim the script handed it by hand (an own unit, a teammate's building, an enemy).
static bool IsHeldEat(CCircuitAI* circuit, IUnitTask* cur)
{
	if ((dynamic_cast<CSReclaimEnemyTask*>(cur) != nullptr) || (dynamic_cast<CSReclaimAllyTask*>(cur) != nullptr)) {
		return true;
	}
	CSReclaimTask* rt = dynamic_cast<CSReclaimTask*>(cur);
	if ((rt == nullptr) || (rt->GetTarget() == nullptr)) {
		return false;
	}
	return circuit->GetTeamUnit(rt->GetTarget()->GetId()) == rt->GetTarget();
}

// apex: enemies in LOS within radius of pos that a lathe could reclaim -- the def allows it and the unit is not
// cloaked. Eight floats each: id, def, x, y, z, health / max health, radius, 1 if a nanoframe.
// apex: the pair loop of splash.as SplashRefresh, in the script's order and arithmetic: every pair of points nearer
// than near.length() * binSize adds 2 to its distance bin and both points' weights to the same bin of nearM.
// 300 points are 45k pairs, a burst every ten seconds that the script ran in milliseconds.
static void CCircuitAI_PairBins(CCircuitAI* circuit, const CScriptArray* p, const CScriptArray* w, float binSize,
		CScriptArray* nearN, CScriptArray* nearM)
{
	if ((p == nullptr) || (w == nullptr) || (nearN == nullptr) || (nearM == nullptr) || (binSize <= 0.f)) {
		return;
	}
	const asUINT n = std::min(p->GetSize(), w->GetSize());
	const asUINT bins = std::min(nearN->GetSize(), nearM->GetSize());
	const float reach = float(bins) * binSize;
	for (asUINT i = 0; i < n; ++i) {
		const AIFloat3& pi = *static_cast<const AIFloat3*>(p->At(i));
		const float wi = *static_cast<const float*>(w->At(i));
		for (asUINT j = i + 1; j < n; ++j) {
			const AIFloat3& pj = *static_cast<const AIFloat3*>(p->At(j));
			const float dd = pi.distance2D(pj);
			if (dd < reach) {
				const asUINT b = asUINT(int(dd / binSize));
				if (b < bins) {
					*static_cast<float*>(nearN->At(b)) += 2.f;
					*static_cast<float*>(nearM->At(b)) += wi + *static_cast<const float*>(w->At(j));
				}
			}
		}
	}
}

static CScriptArray* CCircuitAI_EnemiesToReclaimNear(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	asITypeInfo* at = FloatArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	std::vector<float> out;
	const std::vector<int> ids = circuit->GetCallback()->GetEnemyUnitIdsIn(pos, radius, false);
	for (int id : ids) {
		CEnemyInfo* e = CSReclaimEnemyTask::Reclaimable(circuit, id);
		if (e == nullptr) {
			continue;
		}
		CCircuitDef* d = e->GetCircuitDef();
		const AIFloat3& p = e->GetPos();
		const float maxHp = d->GetHealth();
		out.push_back(float(id));
		out.push_back(float(d->GetId()));
		out.push_back(p.x);
		out.push_back(p.y);
		out.push_back(p.z);
		out.push_back((maxHp > 0.f) ? std::min(1.f, std::max(0.f, e->GetHealth() / maxHp)) : 1.f);
		out.push_back(e->GetData()->GetRadius());
		out.push_back(e->IsBeingBuilt() ? 1.f : 0.f);
	}
	CScriptArray* arr = CScriptArray::Create(at, out.size());
	for (asUINT i = 0; i < out.size(); ++i) {
		arr->SetValue(i, &out[i]);
	}
	return arr;
}

// apex: what a turret's current job delivers besides the metal it spends (GetResUse reads that), metal-equivalent per
// second: a repair is the hit points it restores valued at the target's metal per build time, a wreck the metal it
// makes. -1 for a turret held on a hand-ordered reclaim, which the script must leave on it.
static float CCircuitAI_LatheJobRate(CCircuitAI* circuit, CCircuitUnit* unit)
{
	if ((unit == nullptr) || unit->IsDead()) {
		return -1.f;
	}
	IUnitTask* cur = unit->GetTask();
	if ((cur != nullptr) && IsHeldEat(circuit, cur)) {
		return -1.f;
	}
	CEconomyManager* eco = circuit->GetEconomyManager();
	try {
		IRepairTask* rep = dynamic_cast<IRepairTask*>(cur);
		if (rep != nullptr) {
			CAllyUnit* t = circuit->GetFriendlyUnit(rep->GetTargetId());
			if ((t != nullptr) && (t->GetUnit() != nullptr) && !t->GetUnit()->IsBeingBuilt()) {
				CCircuitDef* td = t->GetCircuitDef();
				const bool hurt = t->GetUnit()->GetHealth() < t->GetUnit()->GetMaxHealth();
				return (hurt && (td != nullptr) && (td->GetBuildTime() > 0.f))
						? unit->GetCircuitDef()->GetWorkerTime() * td->GetCostM() / td->GetBuildTime()
						: 0.f;
			}
		}
		return std::max(0.f, unit->GetUnit()->GetResourceMake(eco->GetMetalRes()));
	} catch (const std::exception&) {
		return 0.f;
	}
}

// apex: the turrets in `hands` that reach enemy `enemyId` are put on one task reclaiming it; a turret held on a
// hand-ordered reclaim, or outside the factory manager, is left alone. Returns how many were sent.
static int CCircuitAI_TurretsReclaimEnemy(CCircuitAI* circuit, int enemyId, const CScriptArray* hands, int frames)
{
	CEnemyInfo* e = CSReclaimEnemyTask::Reclaimable(circuit, enemyId);
	if ((e == nullptr) || (hands == nullptr)) {
		return 0;
	}
	const int frame = circuit->GetLastFrame();
	CFactoryManager* factoryMgr = circuit->GetFactoryManager();
	IUnitTask* task = nullptr;
	int sent = 0;
	for (asUINT i = 0; i < hands->GetSize(); ++i) {
		CCircuitUnit* u = *static_cast<CCircuitUnit* const*>(hands->At(i));
		if ((u == nullptr) || u->IsDead() || (circuit->GetTeamUnit(u->GetId()) != u)) {
			continue;
		}
		CCircuitDef* d = u->GetCircuitDef();
		if (d->IsMobile() || !d->IsAbleToReclaim() || d->IsBuilder() || (d->GetBuildDistance() <= 0.f)) {
			continue;
		}
		IUnitTask* cur = u->GetTask();
		if ((cur == nullptr) || (cur->GetManager() != factoryMgr) || IsHeldEat(circuit, cur)
			|| !CSReclaimEnemyTask::Reaches(u, e, frame))
		{
			continue;
		}
		if (task == nullptr) {
			task = factoryMgr->Enqueue(TaskS::ReclaimEnemy(IBuilderTask::Priority::HIGH, enemyId, e->GetPos(), frames));
		}
		factoryMgr->AssignTask(u, task);
		++sent;
	}
	return sent;
}

static float CCircuitAI_DefReclaimedM(CCircuitAI* circuit)
{
	return CSReclaimEnemyTask::KilledM(circuit->GetTeamId());
}

static int CCircuitAI_DefReclaimedN(CCircuitAI* circuit)
{
	return CSReclaimEnemyTask::KilledN(circuit->GetTeamId());
}

// apex: our structures that refuse `def` at the cell CanPlaceCell would test there (TerrainManager::BlockersOf): what a
// plot must clear for the building to fit, by the blocking map's own rules (his 10-29 mass reclaim).
static CScriptArray* CCircuitAI_PlotBlockers(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos, float radius)
{
	asITypeInfo* at = UnitArrayType();
	if ((at == nullptr) || (def == nullptr) || !utils::is_valid(pos)) {
		return nullptr;
	}
	std::vector<CCircuitUnit*> found;
	const int facing = circuit->GetBaseGridFacing(pos);
	AIFloat3 cell;
	if (circuit->SnapToBaseGrid(pos, cell, def, facing)) {
		// Frames too: a plant rising on the ground is not something a plot clears (12-09 Ancient Vault: the gantry
		// was plotted over an advanced lab frame, its turret cleared, then dropped as cleared-no-fit). Null = skip.
		std::vector<CCircuitUnit*> nearby;
		circuit->GetOwnStructsNear(cell, radius, nearby, true);
		found = circuit->GetTerrainManager()->BlockersOf(def, cell, facing, nearby, circuit->GetLastFrame());
		for (CCircuitUnit* u : found) {
			if (u->GetUnit()->IsBeingBuilt()) {
				return nullptr;
			}
		}
	}
	CScriptArray* arr = CScriptArray::Create(at, found.size());
	asUINT i = 0;
	for (CCircuitUnit* unit : found) {
		arr->SetValue(i++, &unit);
	}
	return arr;
}

// apex: which placement test refuses `def` at the cell CanPlaceCell would test (TerrainManager::PlaceWhy)
// apex: the ground alone could take `def` at the cell CanPlaceCell would test (TerrainManager::GroundTakes)
static bool CCircuitAI_GroundTakes(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos)
{
	if ((def == nullptr) || !utils::is_valid(pos)) {
		return false;
	}
	const int facing = circuit->GetBaseGridFacing(pos);
	AIFloat3 cell;
	return circuit->SnapToBaseGrid(pos, cell, def, facing) && circuit->GetTerrainManager()->GroundTakes(def, cell);
}

// apex: ground no reclaim frees under `def` at the cell CanPlaceCell would test (TerrainManager::Reserved)
static bool CCircuitAI_PlotReserved(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos)
{
	if ((def == nullptr) || !utils::is_valid(pos)) {
		return true;
	}
	const int facing = circuit->GetBaseGridFacing(pos);
	AIFloat3 cell;
	return !circuit->SnapToBaseGrid(pos, cell, def, facing) || circuit->GetTerrainManager()->Reserved(def, cell, facing);
}

// apex: our own ground units standing on `def`'s footprint at the cell CanPlaceCell would test step off it (rich13-19:
// cleared plots refused by the engine with 1-9 units on the ground, the reclaimers among them). Returns how many moved.
static int CCircuitAI_PlotShoo(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos)
{
	if ((def == nullptr) || !utils::is_valid(pos)) {
		return 0;
	}
	const int facing = circuit->GetBaseGridFacing(pos);
	AIFloat3 cell;
	if (!circuit->SnapToBaseGrid(pos, cell, def, facing)) {
		return 0;
	}
	UnitDef* ud = def->GetDef();
	const float hx = ud->GetXSize() * SQUARE_SIZE * 0.5f, hz = ud->GetZSize() * SQUARE_SIZE * 0.5f;
	const float r = std::max(hx, hz);
	const int frame = circuit->GetLastFrame();
	auto units = circuit->GetCallback()->GetFriendlyUnitsIn(cell, r + 32.f);
	int n = 0;
	for (springai::Unit* u : units) {
		CCircuitUnit* cu = (u != nullptr) ? circuit->GetTeamUnit(u->GetUnitId()) : nullptr;
		if ((cu == nullptr) || cu->IsDead() || !cu->GetCircuitDef()->IsMobile() || cu->GetCircuitDef()->IsAbleToFly()) {
			continue;
		}
		const AIFloat3 p = cu->GetPos(frame);
		if ((std::fabs(p.x - cell.x) > hx + 24.f) || (std::fabs(p.z - cell.z) > hz + 24.f)) {
			continue;
		}
		AIFloat3 d = p - cell;
		d.y = 0.f;
		const float len = d.Length2D();
		d = (len > 1.f) ? (d / len) : AIFloat3(1.f, 0.f, 0.f);
		AIFloat3 to = cell + d * (std::sqrt(hx * hx + hz * hz) + 64.f);
		CTerrainManager::CorrectPosition(to);
		try {
			cu->CmdMoveTo(to, 0, frame + FRAMES_PER_SEC * 10, CCircuitUnit::OrdSrc::SCRIPT);
			++n;
		} catch (const std::exception&) {
		}
	}
	utils::free(units);
	return n;
}

// apex: a factory's way out by the engine's pathing: the gap between where a unit leaving its door can get and
// `goal` (TerrainManager::ExitGap); -1 when the factory has no bus path yet
static float CCircuitAI_FacExitGap(CCircuitAI* circuit, CCircuitUnit* fac, const AIFloat3& goal, AIFloat3& door, AIFloat3& stop)
{
	if ((fac == nullptr) || fac->IsDead()) {
		return -1.f;
	}
	return circuit->GetTerrainManager()->ExitGap(fac, goal, door, stop);
}

static asITypeInfo* FloatArrayType();

// apex: friendly structures standing on this bot's own factory exit cells (TerrainManager::ExitPathBlockers)
static CScriptArray* CCircuitAI_ExitPathBlockers(CCircuitAI* circuit)
{
	std::vector<float> out;
	circuit->GetTerrainManager()->ExitPathBlockers(out);
	asITypeInfo* at = FloatArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at, out.size());
	for (asUINT i = 0; i < out.size(); ++i) {
		arr->SetValue(i, &out[i]);
	}
	return arr;
}

static const std::string CCircuitAI_PlaceWhy(CCircuitAI* circuit, CCircuitDef* def, const AIFloat3& pos)
{
	if ((def == nullptr) || !utils::is_valid(pos)) {
		return "invalid";
	}
	const int facing = circuit->GetBaseGridFacing(pos);
	AIFloat3 cell;
	if (!circuit->SnapToBaseGrid(pos, cell, def, facing)) {
		return "snap";
	}
	return circuit->GetTerrainManager()->PlaceWhy(def, cell, facing);
}

static CScriptArray* CCircuitAI_GetOwnStructsNear(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	const std::vector<CCircuitUnit*> found = circuit->GetOwnStructsNear(pos, radius);
	asITypeInfo* at = UnitArrayType();
	if (at == nullptr) {
		return nullptr;   // engine gone or no active context: no array to make
	}
	CScriptArray* arr = CScriptArray::Create(at, found.size());
	asUINT i = 0;
	for (CCircuitUnit* unit : found) {
		arr->SetValue(i++, &unit);
	}
	return arr;
}

static const asPWORD FLOAT_ARRAY_TYPE_UD = 0x415046;  // 'APF'

static asITypeInfo* FloatArrayType()
{
	asIScriptContext* ctx = asGetActiveContext();
	if (ctx == nullptr) {
		return nullptr;
	}
	asIScriptEngine* engine = ctx->GetEngine();
	if (engine == nullptr) {
		return nullptr;
	}
	asITypeInfo* t = static_cast<asITypeInfo*>(engine->GetUserData(FLOAT_ARRAY_TYPE_UD));
	if (t == nullptr) {
		t = engine->GetTypeInfoByDecl("array<float>");
		engine->SetUserData(t, FLOAT_ARRAY_TYPE_UD);
	}
	return t;
}

// Allied (not own) static attackers as [x, z, defId, ...] -- the team's guns,
// so the script's cover field can read an ally's tower the way it reads ours.
// Allied statics as (x, z, defId) triples -- every one when `armedOnly` is
// false, else the guns. An ally's jammer or shield at the team line covers
// it as well as ours does.
static CScriptArray* CCircuitAI_AllyStatics(CCircuitAI* circuit, bool armedOnly)
{
	std::vector<float> out;
	const int frame = circuit->GetLastFrame();
	for (const auto& kv : circuit->GetFriendlyUnits()) {
		CAllyUnit* u = kv.second;
		if ((u == nullptr) || (u->GetCircuitDef() == nullptr)) {
			continue;
		}
		const CCircuitDef* cdef = u->GetCircuitDef();
		if (cdef->IsMobile() || (armedOnly && !cdef->IsAttacker())) {
			continue;
		}
		if (circuit->GetTeamUnit(kv.first) != nullptr) {
			continue;  // ours: the script already holds it
		}
		const AIFloat3& pos = u->GetPos(frame);
		out.push_back(pos.x);
		out.push_back(pos.z);
		out.push_back(float(cdef->GetId()));
	}
	asITypeInfo* at = FloatArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at, out.size());
	for (asUINT i = 0; i < out.size(); ++i) {
		arr->SetValue(i, &out[i]);
	}
	return arr;
}

static CScriptArray* CCircuitAI_GetAllyDefences(CCircuitAI* circuit)
{
	return CCircuitAI_AllyStatics(circuit, true);
}

static CScriptArray* CCircuitAI_GetAllyStatics(CCircuitAI* circuit)
{
	return CCircuitAI_AllyStatics(circuit, false);
}

// Allied (not own) factories as (x, z, defId, facing) -- their doorway is
// where they face, not our base axis (his watch13: an ally's Doomsday stood
// 130 elmo in front of a gantry that faced across our axis).
static CScriptArray* CCircuitAI_GetAllyPlants(CCircuitAI* circuit)
{
	std::vector<float> out;
	const int frame = circuit->GetLastFrame();
	for (const auto& kv : circuit->GetFriendlyUnits()) {
		CAllyUnit* u = kv.second;
		if ((u == nullptr) || (u->GetCircuitDef() == nullptr) || (u->GetUnit() == nullptr)) {
			continue;
		}
		const CCircuitDef* cdef = u->GetCircuitDef();
		if (cdef->IsMobile() || !cdef->IsBuilder()) {
			continue;
		}
		if (circuit->GetTeamUnit(kv.first) != nullptr) {
			continue;
		}
		const AIFloat3& pos = u->GetPos(frame);
		out.push_back(pos.x);
		out.push_back(pos.z);
		out.push_back(float(cdef->GetId()));
		out.push_back(float(u->GetUnit()->GetBuildingFacing()));
	}
	asITypeInfo* at = FloatArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at, out.size());
	for (asUINT i = 0; i < out.size(); ++i) {
		arr->SetValue(i, &out[i]);
	}
	return arr;
}

// Allied (not own) factories and nanoframes as (x, z, defId, unitId, progress),
// so a builder can join an ally's gantry instead of starting its own.
static CScriptArray* CCircuitAI_GetAllyBuilds(CCircuitAI* circuit)
{
	std::vector<float> out;
	const int frame = circuit->GetLastFrame();
	for (const auto& kv : circuit->GetFriendlyUnits()) {
		CAllyUnit* u = kv.second;
		if ((u == nullptr) || (u->GetCircuitDef() == nullptr) || (u->GetUnit() == nullptr)) {
			continue;
		}
		if (circuit->GetTeamUnit(kv.first) != nullptr) {
			continue;
		}
		const CCircuitDef* cdef = u->GetCircuitDef();
		const bool frameNow = u->GetUnit()->IsBeingBuilt();
		if (cdef->IsMobile() || (!frameNow && !cdef->IsBuilder())) {
			continue;
		}
		const AIFloat3& pos = u->GetPos(frame);
		out.push_back(pos.x);
		out.push_back(pos.z);
		out.push_back(float(cdef->GetId()));
		out.push_back(float(kv.first));
		out.push_back(frameNow ? u->GetUnit()->GetBuildProgress() : 1.f);
	}
	asITypeInfo* at = FloatArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at, out.size());
	for (asUINT i = 0; i < out.size(); ++i) {
		arr->SetValue(i, &out[i]);
	}
	return arr;
}

// A team's resource bonus as the engine applies it (Handicap=65 reads 1.65):
// lobby information every player sees.
static float CCircuitAI_GetTeamIncomeMult(CCircuitAI* circuit, int team)
{
	return circuit->GetGame()->GetTeamIncomeMultiplier(team);
}

// The largest bonus on any team not allied to ours (gaia reads 1, so a max).
static float CCircuitAI_GetFoeIncomeMultMax(CCircuitAI* circuit)
{
	springai::Game* game = circuit->GetGame();
	const int n = game->GetTeams();
	float best = 0.f;
	for (int t = 0; t < n; ++t) {
		if (game->IsAllied(game->GetTeamAllyTeam(t), circuit->GetAllyTeamId())) {
			continue;
		}
		best = std::max(best, game->GetTeamIncomeMultiplier(t));
	}
	return best;
}

// Our allies' standing structures near a point, flat [x, z, defId, unitId,
// team]: what blocks a door or pens a unit when nothing of ours does.
// The engine's unload test (MobileCAI::SpotIsClearIgnoreSelf): the cargo's radius rounded up to a square, against
// each grounded solid's own radius. A spot that fails is moved by the engine to a random free one.
static bool CCircuitAI_DropClear(CCircuitAI* circuit, CCircuitDef* cargo, const AIFloat3& at)
{
	if (cargo == nullptr) {
		return false;
	}
	const float q = std::ceil(cargo->GetRadius() / SQUARE_SIZE) * SQUARE_SIZE;
	AIFloat3 p = at;
	p.y = circuit->GetMap()->GetElevationAt(at.x, at.z);
	const float reach = q + 160.f;
	circuit->UpdateFriendlyUnits();
	auto& friends = circuit->GetCallback()->GetFriendlyUnitsIn(p, reach);
	for (springai::Unit* u : friends) {
		if (u == nullptr) {
			continue;
		}
		auto [au, isTeam] = circuit->GetTeamOrAllyUnit(u);
		CCircuitDef* d = (au != nullptr) ? au->GetCircuitDef() : nullptr;
		if ((d == nullptr) || d->IsAbleToFly()) {
			continue;
		}
		const AIFloat3 up = u->GetPos();
		const float rr = q + d->GetRadius();
		const float dx = up.x - p.x, dy = up.y - p.y, dz = up.z - p.z;
		if (dx * dx + dy * dy + dz * dz < rr * rr) {
			return false;
		}
	}
	bool clear = true;
	auto features = circuit->GetCallback()->GetFeaturesIn(p, reach);
	for (springai::Feature* f : features) {
		if (!clear || (f == nullptr)) {
			continue;
		}
		springai::FeatureDef* fd = f->GetDef();
		if (fd == nullptr) {
			continue;
		}
		const bool block = fd->IsBlocking();
		const float fr = std::max(fd->GetXSize(), fd->GetZSize()) * SQUARE_SIZE * 0.5f;
		delete fd;
		if (!block) {
			continue;
		}
		const AIFloat3 fp = f->GetPosition();
		const float rr = q + fr;
		if ((fp.x - p.x) * (fp.x - p.x) + (fp.z - p.z) * (fp.z - p.z) < rr * rr) {
			clear = false;
		}
	}
	utils::free(features);
	return clear;
}

static CScriptArray* CCircuitAI_GetAllyStructsNear(CCircuitAI* circuit, const AIFloat3& at, float r)
{
	std::vector<float> out;
	const int frame = circuit->GetLastFrame();
	const float sq = r * r;
	for (const auto& kv : circuit->GetFriendlyUnits()) {
		CAllyUnit* u = kv.second;
		if ((u == nullptr) || (u->GetCircuitDef() == nullptr) || (u->GetUnit() == nullptr)) {
			continue;
		}
		if (u->GetCircuitDef()->IsMobile() || (circuit->GetTeamUnit(kv.first) != nullptr)) {
			continue;
		}
		const AIFloat3& pos = u->GetPos(frame);
		if (pos.SqDistance2D(at) > sq) {
			continue;
		}
		out.push_back(pos.x);
		out.push_back(pos.z);
		out.push_back(float(u->GetCircuitDef()->GetId()));
		out.push_back(float(kv.first));
		out.push_back(float(u->GetUnit()->GetTeam()));
	}
	asITypeInfo* at2 = FloatArrayType();
	if (at2 == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at2, out.size());
	for (asUINT i = 0; i < out.size(); ++i) {
		arr->SetValue(i, &out[i]);
	}
	return arr;
}

// A board the allied AIs of one process share, keyed by ally team: the team's
// plan and who is raising what. AIs hosted elsewhere simply never see it.
static std::map<std::pair<int, int>, float>& TeamBoard()
{
	static std::map<std::pair<int, int>, float> board;
	return board;
}

static void CCircuitAI_SetTeamBoard(CCircuitAI* circuit, int slot, float v)
{
	TeamBoard()[std::make_pair(circuit->GetAllyTeamId(), slot)] = v;
}

static float CCircuitAI_GetTeamBoard(CCircuitAI* circuit, int slot, float def)
{
	auto it = TeamBoard().find(std::make_pair(circuit->GetAllyTeamId(), slot));
	return (it == TeamBoard().end()) ? def : it->second;
}

float TeamBoardGet(int allyTeam, int slot, float def)
{
	auto it = TeamBoard().find(std::make_pair(allyTeam, slot));
	return (it == TeamBoard().end()) ? def : it->second;
}

void TeamBoardSet(int allyTeam, int slot, float v)
{
	TeamBoard()[std::make_pair(allyTeam, slot)] = v;
}

// The area a point stands in for one move type, or the nearest one within a
// few sectors: a point in the sea or on a cliff face belongs to the ground
// beside it for the question below.
static const terrain::SArea* NearestLandArea(const terrain::SMobileType& mt, CTerrainManager* tm, const AIFloat3& p)
{
	static const int OFF[9][2] = {{0,0},{1,0},{-1,0},{0,1},{0,-1},{1,1},{-1,-1},{1,-1},{-1,1}};
	for (int ring = 0; ring <= 3; ++ring) {
		const float step = 256.f * ring;
		for (int k = 0; k < ((ring == 0) ? 1 : 9); ++k) {
			AIFloat3 q(p.x + OFF[k][0] * step, p.y, p.z + OFF[k][1] * step);
			CTerrainManager::CorrectPosition(q);
			const int idx = tm->GetSectorIndex(q);
			if ((idx < 0) || ((size_t)idx >= mt.sector.size())) {
				continue;
			}
			const terrain::SArea* area = mt.sector[idx].area;
			if (area != nullptr) {
				return area;
			}
		}
	}
	return nullptr;
}

// Can any usable LAND move type walk from a to b -- both points (or the
// ground nearest them) in one of its areas? Hover and floating types are
// left out: the question is whether an approach is open to the ground
// army, not to boats.
static bool CCircuitAI_GroundConnected(CCircuitAI* circuit, const AIFloat3& a, const AIFloat3& b)
{
	CTerrainManager* tm = circuit->GetTerrainManager();
	for (const terrain::SMobileType& mt : tm->GetMobileTypes()) {
		if (!mt.typeUsable || mt.canFloat || mt.canHover) {
			continue;
		}
		const terrain::SArea* aa = NearestLandArea(mt, tm, a);
		if ((aa != nullptr) && (aa == NearestLandArea(mt, tm, b))) {
			return true;
		}
	}
	return false;
}

// Sites a builder refused as unsafe in the last ten minutes: [x, z, frame, ...].
// apex: registry entries [start, start + count) in one call (foemem.as walks a fifth of the registry a
// tick, five bindings an entry): seven floats each -- id, def (0 unknown), los mask (-1 gone), x, z,
// vx, vz (per second). Ids and defs are far below 2^24, so a float holds them exactly.
static CScriptArray* CEnemyManager_GetEnemyUnitsSlice(CEnemyManager* mgr, int start, int count)
{
	const int total = mgr->GetEnemyUnitTotal();
	const int s = std::max(0, start);
	const int e = std::min(total, s + std::max(0, count));
	asITypeInfo* at = FloatArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at, (asUINT)(std::max(0, e - s) * 7));
	asUINT k = 0;
	for (int i = s; i < e; ++i) {
		CEnemyUnit* u = mgr->GetEnemyUnitAt(i);
		float v[7] = {-1.f, 0.f, -1.f, -1.f, -1.f, 0.f, 0.f};
		if (u != nullptr) {
			const AIFloat3& p = u->GetPos();
			const AIFloat3 vel = u->GetVel() * FRAMES_PER_SEC;
			v[0] = float(u->GetId());
			v[1] = (u->GetCircuitDef() != nullptr) ? float(u->GetCircuitDef()->GetId()) : 0.f;
			v[2] = float((int)u->GetData().losStatus);
			v[3] = p.x;
			v[4] = p.z;
			v[5] = vel.x;
			v[6] = vel.z;
		}
		for (int j = 0; j < 7; ++j) {
			arr->SetValue(k++, &v[j]);
		}
	}
	return arr;
}

static CScriptArray* CCircuitAI_GetUnsafeSites(CCircuitAI* circuit)
{
	std::vector<float> out;
	for (const auto& e : circuit->GetUnsafeSites()) {
		out.push_back(e.first.x);
		out.push_back(e.first.z);
		out.push_back(float(e.second));
	}
	asITypeInfo* at = FloatArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at, out.size());
	for (asUINT i = 0; i < out.size(); ++i) {
		arr->SetValue(i, &out[i]);
	}
	return arr;
}

static CScriptArray* CCircuitAI_GetOwnDamagedNear(CCircuitAI* circuit, const AIFloat3& pos, float radius)
{
	const std::vector<CCircuitUnit*> found = circuit->GetOwnDamagedNear(pos, radius);
	asITypeInfo* at = UnitArrayType();
	if (at == nullptr) {
		return nullptr;   // engine gone or no active context: no array to make
	}
	CScriptArray* arr = CScriptArray::Create(at, found.size());
	asUINT i = 0;
	for (CCircuitUnit* unit : found) {
		arr->SetValue(i++, &unit);
	}
	return arr;
}

static float CCircuitAI_GetPathLength(CCircuitAI* circuit, CCircuitUnit* unit, const AIFloat3& to)
{
	return circuit->GetPathLength(unit, to);
}

static int CCircuitAI_WalkMapStart(CCircuitAI* circuit, CCircuitDef* cdef, const AIFloat3& from)
{
	return circuit->WalkMapStart(cdef, from);
}

static float CCircuitAI_WalkMapCost(CCircuitAI* circuit, int handle, const AIFloat3& to, float radius)
{
	return circuit->WalkMapCost(handle, to, radius);
}

static float CCircuitAI_GetTeamMetalIncome(CCircuitAI* circuit, int otherTeamId)
{
	return circuit->GetTeamMetalIncome(otherTeamId);
}

static float CCircuitAI_GetTeamMetalFill(CCircuitAI* circuit, int otherTeamId)
{
	return circuit->GetTeamMetalFill(otherTeamId);
}

static float CCircuitAI_GetTunable(CCircuitAI* circuit, const std::string& name, float defVal)
{
	return circuit->GetTunable(name, defVal);
}

static float CCircuitAI_GetOwnTunable(CCircuitAI* circuit, const std::string& name, float defVal)
{
	return circuit->GetOwnTunable(name, defVal);
}

static int CCircuitAI_LoadOptionFloats(CCircuitAI* circuit, const std::string& name)
{
	return circuit->LoadOptionFloats(name);
}

static float CCircuitAI_OptionFloat(CCircuitAI* circuit, int i)
{
	return circuit->OptionFloat(i);
}

// apex: the game speed the host has set (1 = realtime); the script's lag
// detector measures the sim against this, not against realtime.
static float CCircuitAI_GetSpeedFactor(CCircuitAI* circuit)
{
	return circuit->GetGame()->GetSpeedFactor();
}

// apex: how late our orders land, seconds, smoothed (CMoveAction's probe); 0 until measured
static float CCircuitAI_GetOrderLagSec(CCircuitAI* circuit)
{
	return circuit->GetOrderLagSec();
}

// apex: monotonic microsecond clock so the script can profile its own sections.
// Host-local wall time — the AI runs only on the host, so reading it cannot
// desync; still, use it for logging only, never for a gameplay decision.
static double CCircuitAI_ClockUs(CCircuitAI* circuit)
{
	return double(std::chrono::duration_cast<std::chrono::microseconds>(
			std::chrono::steady_clock::now().time_since_epoch()).count());
}

static bool CCircuitAI_IsMetalField(CCircuitAI* circuit)
{
	return circuit->GetMetalManager()->IsMetalField();
}
static float CCircuitAI_MetalFieldIncome(CCircuitAI* circuit)
{
	return circuit->GetMetalManager()->GetMetalFieldIncome();
}

static float CCircuitAI_GetDefBuildProgress(CCircuitAI* circuit, CCircuitDef* def)
{
	return circuit->GetDefBuildProgress(def);
}

static void CCircuitAI_PublishTeamValue(CCircuitAI* circuit, const std::string& key, float value)
{
	circuit->PublishTeamValue(key, value);
}

static float CCircuitAI_ReadTeamValue(CCircuitAI* circuit, int otherTeamId, const std::string& key, float defVal)
{
	return circuit->ReadTeamValue(otherTeamId, key, defVal);
}

static void CCircuitAI_SendResources(CCircuitAI* circuit, float metal, float energy, int toTeamId)
{
	circuit->SendResources(metal, energy, toTeamId);
}

static std::string CCircuitAI_CallRules(CCircuitAI* circuit, const std::string& data)
{
	return circuit->GetLua()->CallRules(data.c_str(), data.size());
}

static std::string CCircuitAI_ArmyNetAirAsk(CCircuitAI* circuit, const std::string& ask)
{
	return circuit->ArmyNetAirAsk(ask);
}

static std::string CCircuitAI_CallUI(CCircuitAI* circuit, const std::string& data)
{
	return circuit->GetLua()->CallUI(data.c_str(), data.size());
}

// Ground height under a position. Nothing else exposes the height map to the
// script, and an AIFloat3 that came out of the base grid or a lattice walk
// carries a computed y, not the terrain's -- so "how high is this ground"
// cannot be answered by reading pos.y there. Off-map returns 0.
static std::string CCircuitAI_ReadVfsFile(CCircuitAI* circuit, const std::string& name)
{
	return circuit->ReadVfsFile(name);
}

static float CCircuitAI_GetElevationAt(CCircuitAI* circuit, const springai::AIFloat3& pos)
{
	return circuit->GetElevationAt(pos);
}

// apex: do we have eyes on this spot right now (LOS; sonar below the
// waterline) -- the scouting half of "do we control the water".
static bool CCircuitAI_IsPosInLos(CCircuitAI* circuit, const springai::AIFloat3& pos)
{
	CMapManager* mm = circuit->GetMapManager();
	if ((mm == nullptr) || (pos.x < 0.f) || (pos.z < 0.f)
		|| (pos.x >= circuit->GetTerrainManager()->GetTerrainWidth())
		|| (pos.z >= circuit->GetTerrainManager()->GetTerrainHeight())) {
		return false;
	}
	return mm->IsInLOS(pos);
}

static float CCircuitAI_GetGameRulesParamFloat(CCircuitAI* circuit, const std::string& key, float defVal)
{
	return circuit->GetGame()->GetRulesParamFloat(key.c_str(), defVal);
}

static std::string CCircuitAI_GetGameRulesParamString(CCircuitAI* circuit, const std::string& key, const std::string& defVal)
{
	return circuit->GetGame()->GetRulesParamString(key.c_str(), defVal.c_str());
}

static float CCircuitAI_GetTeamRulesParamFloat(CCircuitAI* circuit, const std::string& key, float defVal)
{
	return circuit->GetTeam()->GetRulesParamFloat(key.c_str(), defVal);
}

static std::string CCircuitAI_GetTeamRulesParamString(CCircuitAI* circuit, const std::string& key, const std::string& defVal)
{
	return circuit->GetTeam()->GetRulesParamString(key.c_str(), defVal.c_str());
}

static const std::string CCircuitDef_GetName(CCircuitDef* cdef)
{
	return cdef->GetDef()->GetName();
}

// a unit def's customParams entry, "" when absent (the commander's spawnpad_unit names the build turret a lobby
// option gives it at start)
static const std::string CCircuitDef_GetCustomParam(CCircuitDef* cdef, const std::string& key)
{
	const std::map<std::string, std::string>& cp = cdef->GetDef()->GetCustomParams();
	auto it = cp.find(key);
	return (it != cp.end()) ? it->second : std::string();
}

static float CCircuitUnit_GetRulesParamFloat(CCircuitUnit* unit, const std::string& key, float defVal)
{
	return unit->GetUnit()->GetRulesParamFloat(key.c_str(), defVal);
}

static std::string CCircuitUnit_GetRulesParamString(CCircuitUnit* unit, const std::string& key, const std::string& defVal)
{
	return unit->GetUnit()->GetRulesParamString(key.c_str(), defVal.c_str());
}

// Which kind of fight a task is. The script keeps its own register of fighter
// tasks (Military::gSquads) but could not tell an attack squad from a raid,
// scout, guard or support task, so anything counting "squads" counted all of
// them. Returns FightType::_SIZE_ for a task that is not a fighter task at all,
// rather than downcasting blind the way the GetBuildType binding below does.
static int IUnitTask_GetFightType(IUnitTask* task)
{
	return (task->GetType() == IUnitTask::Type::FIGHTER)
			? int(static_cast<IFighterTask*>(task)->GetFightType())
			: int(IFighterTask::FightType::_SIZE_);
}

// apex: a RAID fight task is always a CRaidTask (MilitaryManager::Enqueue).
// apex: attack one enemy by id (the LRPC battery, brain/lrpc.as); out of sight, the ground where it was last known
static bool CCircuitUnit_CmdAttackEnemy(CCircuitUnit* unit, int id)
{
	if ((unit == nullptr) || (unit->GetManager() == nullptr) || HeldDropUnit(unit, "attackenemy")) {
		return false;
	}
	CEnemyInfo* e = unit->GetManager()->GetCircuit()->GetEnemyInfo(id);
	if (e == nullptr) {
		return false;
	}
	if (e->IsInRadarOrLOS()) {
		unit->CmdAttack(e);
	} else {
		unit->CmdAttackGround(e->GetPos());
	}
	return true;
}

// apex-patch (local) 202: keep a unit's guns on one enemy while it keeps walking (CMD_UNIT_SET_TARGET through CmdSetTarget).
// False for a dead or foreign unit, an enemy we do not know, a unit under stock control, or an enemy beyond the unit's longest range.
// A negative id cancels the unit's set target instead (CMD_UNIT_CANCEL_TARGET with no params: unit_target_on_the_move.lua
// processCommand, nParams == 0 -> removeUnit -> setTargetPassive; it does not touch the move queue; the id is customcommands.lua
// UNIT_CANCEL_TARGET = 34924; CircuitAI.cpp uses the same call for hands-off units). Guarded like CmdMoveTo above: a springai
// exception for a unit that just died must not escape into the script.
static bool CCircuitUnit_CmdAimAt(CCircuitUnit* unit, int id)
{
	if ((unit == nullptr) || unit->IsDead() || (unit->GetManager() == nullptr) || StockDropUnit(unit, "aimat")) {
		return false;
	}
	CCircuitAI* circuit = unit->GetManager()->GetCircuit();
	try {
		if (id < 0) {
			unit->GetUnit()->ExecuteCustomCommand(CMD_UNIT_CANCEL_TARGET, {});
			unit->SetTgtHeldId(-1);
			circuit->TgtHoldDel(unit);
			return true;
		}
		CEnemyInfo* e = circuit->GetEnemyInfo(id);
		if (e == nullptr) {
			return false;
		}
		const CCircuitDef* cdef = unit->GetCircuitDef();
		if ((cdef != nullptr) && (cdef->GetMaxRange() > 0.f)
			&& (e->GetPos().SqDistance2D(unit->GetPos(circuit->GetLastFrame())) > SQUARE(cdef->GetMaxRange())))
		{
			return false;
		}
		unit->CmdSetTarget(e);
		return true;
	} catch (const std::exception&) {
		return false;
	}
}

// apex: a committed air raid found nothing it would take at its goal (CRaidTask::IsGoalRefused)
static bool IUnitTask_IsRaidRefused(IUnitTask* task)
{
	return (task != nullptr) && (task->GetType() == IUnitTask::Type::FIGHTER)
		&& (static_cast<IFighterTask*>(task)->GetFightType() == IFighterTask::FightType::RAID)
		&& static_cast<CRaidTask*>(task)->IsGoalRefused();
}

// apex: the centre of the enemy start box nearest pos, (-1,0,-1) with none -- every player sees the boxes
static AIFloat3 CCircuitAI_GetNearestEnemyBox(CCircuitAI* circuit, const AIFloat3& pos)
{
	return circuit->GetSetupManager()->GetNearestEnemyBoxCentre(pos);
}

// apex: the nearest enemy start box's corners -- (left, 0, top) and (right, 0, bottom); off-map (-1) when none.
static AIFloat3 CCircuitAI_GetNearestEnemyBoxMin(CCircuitAI* circuit, const AIFloat3& pos)
{
	float l, r, t, b;
	if (!circuit->GetSetupManager()->GetNearestEnemyBox(pos, l, r, t, b)) {
		return AIFloat3(-1.f, 0.f, -1.f);
	}
	return AIFloat3(l, 0.f, t);
}

static AIFloat3 CCircuitAI_GetNearestEnemyBoxMax(CCircuitAI* circuit, const AIFloat3& pos)
{
	float l, r, t, b;
	if (!circuit->GetSetupManager()->GetNearestEnemyBox(pos, l, r, t, b)) {
		return AIFloat3(-1.f, 0.f, -1.f);
	}
	return AIFloat3(r, 0.f, b);
}

static void IUnitTask_SetRaidGoal(IUnitTask* task, const AIFloat3& pos, float r)
{
	if (StockDropTask(task, "raidgoal")) {
		return;
	}
	if ((task->GetType() == IUnitTask::Type::FIGHTER)
		&& (static_cast<IFighterTask*>(task)->GetFightType() == IFighterTask::FightType::RAID))
	{
		static_cast<CRaidTask*>(task)->SetGoal(pos, r);
	}
}

// apex: safetynet.as -- the same order with no stock drop: a stock DEFEND or ATTACK pool sent to a gap or a breach.
static void IUnitTask_SetNetMove(IUnitTask* task, const AIFloat3& pos, int until, bool fight)
{
	if ((task != nullptr) && (task->GetType() == IUnitTask::Type::FIGHTER)) {
		static_cast<IFighterTask*>(task)->SetScriptMove(pos, until, fight);
	}
}

// apex: comfight.as -- read by RAID, ATTACK and DEFEND tasks (FighterTask.cpp ScriptMoveUpdate).
static void IUnitTask_SetScriptMove(IUnitTask* task, const AIFloat3& pos, int until, bool fight)
{
	if (StockDropTask(task, "scriptmove")) {
		return;
	}
	if (task->GetType() == IUnitTask::Type::FIGHTER) {
		static_cast<IFighterTask*>(task)->SetScriptMove(pos, until, fight);
	}
}

// apex_focus_fire: the squad is in contact and its fire is focused (SquadTask.cpp FocusTick)
static bool IUnitTask_IsFocusFight(IUnitTask* task)
{
	ISquadTask* sq = (task->GetType() == IUnitTask::Type::FIGHTER) ? dynamic_cast<ISquadTask*>(task) : nullptr;
	return (sq != nullptr) && sq->IsFocusFight();
}

static void IUnitTask_SetKeepOut(IUnitTask* task, const AIFloat3& pos, float r, int until)
{
	if (StockDropTask(task, "keepout")) {
		return;
	}
	if (task->GetType() == IUnitTask::Type::FIGHTER) {
		static_cast<IFighterTask*>(task)->SetKeepOut(pos, r, until);
	}
}

// apex: the join window (FighterTask.h); a non-fighter task is always open
static bool IUnitTask_JoinOpen(IUnitTask* task, CCircuitUnit* unit)
{
	return (unit == nullptr) || task->JoinOpen(unit);
}

static bool IUnitTask_IsJoinCommitted(IUnitTask* task)
{
	return (task->GetType() == IUnitTask::Type::FIGHTER) && static_cast<IFighterTask*>(task)->IsJoinCommitted();
}

static void IUnitTask_JoinAdmit(IUnitTask* task, int unitId)
{
	if (StockDropTask(task, "joinadmit")) {
		return;
	}
	if (task->GetType() == IUnitTask::Type::FIGHTER) {
		static_cast<IFighterTask*>(task)->JoinAdmit(unitId);
	}
}

static void IUnitTask_JoinCommit(IUnitTask* task, int admitFrames)
{
	if (StockDropTask(task, "joincommit")) {
		return;
	}
	if (task->GetType() == IUnitTask::Type::FIGHTER) {
		static_cast<IFighterTask*>(task)->JoinCommit(admitFrames);
	}
}

static void IUnitTask_JoinReopen(IUnitTask* task)
{
	if (StockDropTask(task, "joinreopen")) {
		return;
	}
	if (task->GetType() == IUnitTask::Type::FIGHTER) {
		static_cast<IFighterTask*>(task)->JoinReopen();
	}
}

// hp per second (the engine stores it per slow update, UnitDef.cpp)
static float CCircuitDef_GetAutoHealPerSec(CCircuitDef* cdef)
{
	return cdef->GetDef()->GetAutoHeal() * (FRAMES_PER_SEC / 16.f);
}

// apex: a building that must stand in water (an underwater fusion is neither a floater nor a submarine)
static float CCircuitDef_GetMinWaterDepth(CCircuitDef* cdef)
{
	return cdef->GetDef()->GetMinWaterDepth();
}

static float CCircuitDef_GetMaxWaterDepth(CCircuitDef* cdef)
{
	return cdef->GetDef()->GetMaxWaterDepth();
}

// apex: how far the ground under a footprint may rise from its build height (the engine's flatness test)
static float CCircuitDef_GetMaxHeightDif(CCircuitDef* cdef)
{
	return cdef->GetDef()->GetMaxHeightDif();
}

// apex: the builder-only members (buildDef, target, GetBuildType, GetBuildPos)
// were registered on the base IUnitTask type as raw IBuilderTask field
// offsets and THISCALLs -- so a script read on a FIGHTER, WAIT or IDLE task
// landed in unrelated memory of that object: a garbage pointer for the two
// handles (the 8v8 crash at 10.6m -- AV in GetHealthPercent via a garbage
// unit read through exactly this route), and a garbage reference for
// GetBuildPos. Every IBuilderTask-derived class carries Type BUILDER or
// FACTORY (verified: FactoryTask/Reclaim/Repair/Recruit), so the guard is
// exact -- any other type answers null / NONE / off-map, which is what the
// script's own guards already treat as "not a build task".
static IBuilderTask* AsBuilderTask(IUnitTask* task)
{
	const IUnitTask::Type t = task->GetType();
	return ((t == IUnitTask::Type::BUILDER) || (t == IUnitTask::Type::FACTORY))
			? static_cast<IBuilderTask*>(task) : nullptr;
}

static CCircuitDef* Task_GetBuildDef(IUnitTask* task)
{
	IBuilderTask* bt = AsBuilderTask(task);
	return (bt != nullptr) ? bt->GetBuildDef() : nullptr;
}

static CCircuitUnit* Task_GetTarget(IUnitTask* task)
{
	IBuilderTask* bt = AsBuilderTask(task);
	return (bt != nullptr) ? bt->GetTarget() : nullptr;
}

static IBuilderTask::BuildType Task_GetBuildType(IUnitTask* task)
{
	IBuilderTask* bt = AsBuilderTask(task);
	return (bt != nullptr) ? bt->GetBuildType() : IBuilderTask::BuildType::_SIZE_;
}

static const springai::AIFloat3& Task_GetBuildPos(IUnitTask* task)
{
	static const springai::AIFloat3 offMap(-1.f, 0.f, -1.f);
	IBuilderTask* bt = AsBuilderTask(task);
	return (bt != nullptr) ? bt->GetPosition() : offMap;
}

// THE SCRIPT'S CELL, EXACTLY (his 10-20: rows of one kind). A row layout lays each building on a cell it
// computed; the lattice snap moved it onto the def's own map-corner phase, which is what leaves strips where two
// footprints meet. When the request's position is buildable at its facing it becomes the build position; a cell
// taken by the time a hand arrives falls back to the lattice search as before.
static bool IUnitTask_SetExactSite(IUnitTask* task)
{
	IBuilderTask* bt = AsBuilderTask(task);
	if ((bt == nullptr) || (bt->GetBuildDef() == nullptr)) {
		return false;
	}
	const springai::AIFloat3& p = bt->GetTaskPos();   // the asked cell, not a cell the constructor already snapped
	if (!utils::is_valid(p)) {
		return false;
	}
	CCircuitAI* circuit = bt->GetManager()->GetCircuit();
	if (!circuit->GetMap()->IsPossibleToBuildAt(bt->GetBuildDef()->GetDef(), p, bt->GetFacing())
		|| circuit->GetTerrainManager()->ZoneRefuses(bt->GetBuildDef(), p, bt->GetFacing()))   // held ground (apex zones)
	{
		return false;
	}
	bt->SetBuildPos(p);
	return true;
}

static CScriptArray* IUnitTask_GetUnits(IUnitTask* task)
{
	// Without caching arrayType can be extracted by:
//	asIScriptEngine* engine = asGetActiveContext()->GetEngine(); // Get engine from active context
//	asITypeInfo* arrayType = engine->GetTypeInfoByDecl("array<CCircuitUnit@>");
	asITypeInfo* at = UnitArrayType();
	if (at == nullptr) {
		return nullptr;
	}
	CScriptArray* arr = CScriptArray::Create(at, task->GetAssignees().size());
	asUINT i = 0;
	for (CCircuitUnit* unit : task->GetAssignees()) {
		arr->SetValue(i++, &unit);
	}
	return arr;
}

CInitScript::CInitScript(CScriptManager* scr, CCircuitAI* ai)
		: IScript(scr)
		, circuit(ai)
{
	asIScriptEngine* engine = script->GetEngine();

	// RegisterSpringai
	static_assert(std::is_base_of<float3, AIFloat3>::value, "AIFloat3 must be a subclass of float3!");
	static_assert(sizeof(AIFloat3) == sizeof(float3), "Memory layout of AIFloat3 must be same as float3");
	// FIXME: MinGW didn't like asbind20
//	asbind20::value_class<float3>(
//		engine,
//		"AIFloat3",
//		// value_class is asOBJ_VALUE. Other flags will be automatically set using asGetTypeTraits<T>()
//		asOBJ_POD | asOBJ_APP_CLASS_ALLFLOATS | asOBJ_APP_CLASS_MORE_CONSTRUCTORS
//	)
//		.behaviours_by_traits()
//		.constructor<float>("float", asbind20::use_explicit)
//		.constructor_function("float, float, float", &ConstructVec3Val)
//		.property("float x", &float3::x)
//		.property("float y", &float3::y)
//		.property("float z", &float3::z)
//		.opAdd()                                             // float3 operator+ (const float3& f) const
//		.use(asbind20::const_this + asbind20::param<float>)  // float3 operator+ (const float f) const
//		.opAddAssign()                                       // float3& operator+= (const float3& f)
//		.opSub()                                             // float3 operator- (const float3& f) const
//		.use(asbind20::const_this - asbind20::param<float>)  // float3 operator- (const float f) const
//		.method("void opSubAssign(const AIFloat3& in)", &float3::operator-=)  // bad opSubAssign in float3
//		.opNeg()                                             // constexpr float3 operator- () const
//		.opMul()                                             // float3 operator* (const float3& f) const
//		.use(asbind20::const_this * asbind20::param<float>)  // float3 operator* (const float f) const
////		.use(asbind20::param<float> * asbind20::const_this)  // inline float3 operator*(float f, const float3& v)
//		.method("void opMulAssign(const AIFloat3& in)", asbind20::overload_cast<float>(&float3::operator*=))  // bad opMulAssign in float3
//		.use(asbind20::_this *= asbind20::param<float>)      // float3& operator*= (float f)
//		.opDiv()                                             // float3 operator/ (const float3& f) const
//		.use(asbind20::const_this / asbind20::param<float>)  // float3 operator/ (const float f) const
//		.method("void opDivAssign(const AIFloat3& in)", asbind20::overload_cast<const float3&>(&float3::operator/=))  // bad opDivAssign in float3
//		.method("void opDivAssign(const float)", asbind20::overload_cast<float>(&float3::operator/=))  // void operator/= (const float f)
//		.opEquals()                                          // bool operator== (const float3& f) const
//		.use(asbind20::_this[asbind20::param<int>])          // float& operator[] (const int t)
//		.use(asbind20::const_this[asbind20::param<int>])     // const float& operator[] (const int t) const
//		.method("bool equals(const AIFloat3& in, const AIFloat3& in) const", &float3::equals)
//		.method("bool same(const AIFloat3& in) const", &float3::same)
//		.method("bool binarySame(const AIFloat3& in) const", &float3::binarySame)
//		.method("float dot(const AIFloat3& in) const", &float3::dot)
//		.method("float dot2D(const AIFloat3& in) const", &float3::dot2D)
//		.method("AIFloat3 cross(const AIFloat3& in) const", &float3::cross)
//		.method("AIFloat3 rotate(float, const AIFloat3& in) const", &float3::rotate<false>)
//		.method("AIFloat3 rotateByUpVector(const AIFloat3& in, const AIFloat3& in) const", &float3::rotateByUpVector)
//		.method("AIFloat3 rotate2D(const AIFloat3& in) const", &float3::rotate2D)
//		.method("AIFloat3 snapToAxis() const", &float3::snapToAxis)
//		.method("float distance(const AIFloat3& in) const", &float3::distance)
//		.method("float distance2D(const AIFloat3& in) const", asbind20::overload_cast<const float3&>(&float3::distance2D, asbind20::const_))
//		.method("float SqDistance(const AIFloat3& in) const", &float3::SqDistance)
//		.method("float SqDistance2D(const AIFloat3& in) const", asbind20::overload_cast<const float3&>(&float3::SqDistance2D, asbind20::const_))
//		.method("float Length() const", &float3::Length)
//		.method("float Length2D() const", &float3::Length2D)
//		.method("float SqLength() const", &float3::SqLength)
//		.method("float SqLength2D() const", &float3::SqLength2D)
//		.method("float LengthNormalize()", &float3::LengthNormalize)
//		.method("float LengthNormalize2D()", &float3::LengthNormalize2D)
//		.method("AIFloat3& Normalize()", &float3::Normalize)
//		.method("AIFloat3& Normalize2D()", &float3::Normalize2D)
//		.method("AIFloat3& SafeNormalize()", &float3::SafeNormalize)
//		.method("AIFloat3& SafeNormalize2D()", &float3::SafeNormalize2D)
//		.method("AIFloat3 PickNonParallel() const", &float3::PickNonParallel)
//		.method("bool Normalized() const", &float3::Normalized)
//		.method("bool CheckNaNs() const", &float3::CheckNaNs)
//		.method("bool IsInMap() const", &float3::IsInMap)
//		.method("void ClampInMap()", &float3::ClampInMap)
//		.method("string str() const", &float3::str)
//		.method("string ToString() const", &AIFloat3::ToString)  // HAX
//		.method("string opImplConv() const", [](const float3& f) {
//			return f.str();  // static_cast<const AIFloat3&>(f).ToString();
//		});
//	// NOTE: ".use(asbind20::param<float> * asbind20::const_this)" makes IDE go "Syntax error" (but compiles)
//	int r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opMul_r(float) const", asFUNCTIONPR(operator*, (float, const float3&), float3), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
//	asbind20::global(engine)
//		.function("AIFloat3 AiMin(const AIFloat3, const AIFloat3)", &float3::min)
//		.function("AIFloat3 AiMax(const AIFloat3, const AIFloat3)", &float3::max)
//		.function("AIFloat3 AiFabs(const AIFloat3)", &float3::fabs)
//		.function("AIFloat3 AiSign(const AIFloat3)", &float3::sign);
	int r = engine->RegisterObjectType("AIFloat3", sizeof(float3),
			asOBJ_VALUE | asOBJ_POD | asOBJ_APP_CLASS_ALLFLOATS | asOBJ_APP_CLASS_MORE_CONSTRUCTORS | asGetTypeTraits<float3>()); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("AIFloat3", asBEHAVE_CONSTRUCT, "void f()", asFUNCTION(ConstructVec3), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("AIFloat3", asBEHAVE_CONSTRUCT, "void f(const AIFloat3& in)", asFUNCTION(ConstructCopyVec3), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("AIFloat3", asBEHAVE_CONSTRUCT, "void f(float)", asFUNCTION(ConstructVec3Val1), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("AIFloat3", asBEHAVE_CONSTRUCT, "void f(float, float, float)", asFUNCTION(ConstructVec3Val3), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("AIFloat3", "float x", asOFFSET(float3, x)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("AIFloat3", "float y", asOFFSET(float3, y)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("AIFloat3", "float z", asOFFSET(float3, z)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opAdd(const AIFloat3& in) const", asMETHODPR(float3, operator+, (const float3&) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opAdd(float) const", asMETHODPR(float3, operator+, (const float) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3& opAddAssign(const AIFloat3& in)", asMETHOD(float3, operator+=), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opSub(const AIFloat3& in) const", asMETHODPR(float3, operator-, (const float3&) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opSub(float) const", asMETHODPR(float3, operator-, (const float) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "void opSubAssign(const AIFloat3& in)", asMETHOD(float3, operator-=), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opNeg() const", asMETHODPR(float3, operator-, () const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opMul(const AIFloat3& in) const", asMETHODPR(float3, operator*, (const float3&) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opMul(float) const", asMETHODPR(float3, operator*, (const float) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opMul_r(float) const", asFUNCTIONPR(operator*, (float, const float3&), float3), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "void opMulAssign(const AIFloat3& in)", asMETHODPR(float3, operator*=, (const float3&), void), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3& opMulAssign(float)", asMETHODPR(float3, operator*=, (float), float3&), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opDiv(const AIFloat3& in) const", asMETHODPR(float3, operator/, (const float3&) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 opDiv(float) const", asMETHODPR(float3, operator/, (const float) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "void opDivAssign(const AIFloat3& in)", asMETHODPR(float3, operator/=, (const float3&), void), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "void opDivAssign(float)", asMETHODPR(float3, operator/=, (const float), void), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "bool opEquals(const AIFloat3& in) const", asMETHOD(float3, operator==), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float& opIndex(int)", asMETHODPR(float3, operator[], (const int), float&), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "const float& opIndex(int) const", asMETHODPR(float3, operator[], (const int) const, const float&), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "bool equals(const AIFloat3& in, const AIFloat3& in) const", asMETHOD(float3, equals), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "bool same(const AIFloat3& in) const", asMETHOD(float3, same), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "bool binarySame(const AIFloat3& in) const", asMETHOD(float3, binarySame), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float dot(const AIFloat3& in) const", asMETHOD(float3, dot), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float dot2D(const AIFloat3& in) const", asMETHOD(float3, dot2D), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 cross(const AIFloat3& in) const", asMETHOD(float3, cross), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 rotate(float, const AIFloat3& in) const", asMETHODPR(float3, rotate<false>, (float angle, const float3& axis) const, float3), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 rotateByUpVector(const AIFloat3& in, const AIFloat3& in) const", asMETHOD(float3, rotateByUpVector), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 rotate2D(const AIFloat3& in) const", asMETHOD(float3, rotate2D), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 snapToAxis() const", asMETHOD(float3, snapToAxis), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float distance(const AIFloat3& in) const", asMETHOD(float3, distance), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float distance2D(const AIFloat3& in) const", asMETHODPR(float3, distance2D, (const float3&) const, float), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float SqDistance(const AIFloat3& in) const", asMETHOD(float3, SqDistance), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float SqDistance2D(const AIFloat3& in) const", asMETHODPR(float3, SqDistance2D, (const float3&) const, float), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float Length() const", asMETHOD(float3, Length), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float Length2D() const", asMETHOD(float3, Length2D), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float SqLength() const", asMETHOD(float3, SqLength), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float SqLength2D() const", asMETHOD(float3, SqLength2D), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float LengthNormalize()", asMETHOD(float3, LengthNormalize), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "float LengthNormalize2D()", asMETHOD(float3, LengthNormalize2D), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3& Normalize()", asMETHOD(float3, Normalize), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3& Normalize2D()", asMETHOD(float3, Normalize2D), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3& SafeNormalize()", asMETHOD(float3, SafeNormalize), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3& SafeNormalize2D()", asMETHOD(float3, SafeNormalize2D), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "AIFloat3 PickNonParallel() const", asMETHOD(float3, PickNonParallel), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "bool Normalized() const", asMETHOD(float3, Normalized), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "bool CheckNaNs() const", asMETHOD(float3, CheckNaNs), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "bool IsInMap() const", asMETHOD(float3, IsInMap), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "void ClampInMap()", asMETHOD(float3, ClampInMap), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "string str() const", asMETHOD(float3, str), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("AIFloat3", "string ToString() const", asMETHOD(AIFloat3, ToString), asCALL_THISCALL); ASSERT(r >= 0);  // HAX
	r = engine->RegisterObjectMethod("AIFloat3", "string opImplConv() const", asFUNCTION(ConvertVec3ToStr), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("AIFloat3 AiMin(const AIFloat3, const AIFloat3)", asFUNCTION(float3::min), asCALL_CDECL); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("AIFloat3 AiMax(const AIFloat3, const AIFloat3)", asFUNCTION(float3::max), asCALL_CDECL); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("AIFloat3 AiFabs(const AIFloat3)", asFUNCTION(float3::fabs), asCALL_CDECL); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("AIFloat3 AiSign(const AIFloat3)", asFUNCTION(float3::sign), asCALL_CDECL); ASSERT(r >= 0);

	// RegisterUtils
//	asbind20::global(engine)
//		.function("void AiLog(const string& in)", &CInitScript::Log, asbind20::auxiliary(this));
	r = engine->RegisterGlobalFunction("void AiLog(const string& in)", asMETHOD(CInitScript, Log), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("void AiAddPoint(const AIFloat3& in, const string& in)", asMETHOD(CInitScript, AddPoint), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("void AiDelPoint(const AIFloat3& in)", asMETHOD(CInitScript, DelPoint), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("void AiPause(bool, const string& in)", asMETHOD(CInitScript, Pause), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("int AiDice(const array<float>@+)", asMETHOD(CInitScript, Dice), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("int AiMin(int, int)", asMETHODPR(CInitScript, Min<int>, (int, int) const, int), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("float AiMin(float, float)", asMETHODPR(CInitScript, Min<float>, (float, float) const, float), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("int AiMax(int, int)", asMETHODPR(CInitScript, Max<int>, (int, int) const, int), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("float AiMax(float, float)", asMETHODPR(CInitScript, Max<float>, (float, float) const, float), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("int AiRandom(int, int)", asMETHOD(CInitScript, Random), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("void AiSendMessage(const string& in, int = -1)", asMETHOD(CInitScript, SendMessage), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterFuncdef("void AiOnFinish(dictionary@+)"); ASSERT(r >= 0);
	r = engine->RegisterFuncdef("AiOnFinish@+ AiExec(dictionary@+)"); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("void AiRun(AiExec@+, dictionary@)", asMETHOD(CInitScript, Run), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("void AiSleep(uint64)", asFUNCTION(utils::sleep), asCALL_CDECL); ASSERT(r >= 0);

	r = engine->RegisterObjectType("IStream", sizeof(std::istream), asOBJ_REF | asOBJ_NOCOUNT); ASSERT(r >= 0);
	r = engine->RegisterObjectType("OStream", sizeof(std::ostream), asOBJ_REF | asOBJ_NOCOUNT); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(bool& out)", asFUNCTION(utils::binary_read<bool>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(int8& out)", asFUNCTION(utils::binary_read<int8_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(int16& out)", asFUNCTION(utils::binary_read<int16_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(int& out)", asFUNCTION(utils::binary_read<int32_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(int64& out)", asFUNCTION(utils::binary_read<int64_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(uint8& out)", asFUNCTION(utils::binary_read<uint8_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(uint16& out)", asFUNCTION(utils::binary_read<uint16_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(uint& out)", asFUNCTION(utils::binary_read<uint32_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(uint64& out)", asFUNCTION(utils::binary_read<uint64_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(float& out)", asFUNCTION(utils::binary_read<float>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IStream", "IStream& opShr(double& out)", asFUNCTION(utils::binary_read<double>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const bool& in)", asFUNCTION(utils::binary_write<bool>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const int8& in)", asFUNCTION(utils::binary_write<int8_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const int16& in)", asFUNCTION(utils::binary_write<int16_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const int& in)", asFUNCTION(utils::binary_write<int32_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const int64& in)", asFUNCTION(utils::binary_write<int64_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const uint8& in)", asFUNCTION(utils::binary_write<uint8_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const uint16& in)", asFUNCTION(utils::binary_write<uint16_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const uint& in)", asFUNCTION(utils::binary_write<uint32_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const uint64& in)", asFUNCTION(utils::binary_write<uint64_t>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const float& in)", asFUNCTION(utils::binary_write<float>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("OStream", "OStream& opShl(const double& in)", asFUNCTION(utils::binary_write<double>), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);

	r = engine->RegisterObjectMethod("string", "string toLower() const", asFUNCTION(utils::StringToLower), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("string", "string toUpper() const", asFUNCTION(utils::StringToUpper), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);

	// RegisterCircuitAI
	r = engine->RegisterTypedef("Id", "int"); ASSERT(r >= 0);

	r = engine->RegisterObjectType("TypeMask", sizeof(CMaskHandler::TypeMask), asOBJ_VALUE | asOBJ_POD | asGetTypeTraits<CMaskHandler::TypeMask>()); ASSERT(r >= 0);
	r = engine->RegisterTypedef("Type", "int"); ASSERT(r >= 0);
	r = engine->RegisterTypedef("Mask", "uint"); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("TypeMask", "Type type", asOFFSET(CMaskHandler::TypeMask, type)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("TypeMask", "Mask mask", asOFFSET(CMaskHandler::TypeMask, mask)); ASSERT(r >= 0);

//	r = engine->SetDefaultNamespace("Task"); ASSERT(r >= 0);
//	r = engine->RegisterEnum("RecruitType"); ASSERT(r >= 0);
//	r = engine->RegisterEnumValue("RecruitType", "BUILDPOWER", static_cast<int>(CRecruitTask::RecruitType::BUILDPOWER)); ASSERT(r >= 0);
//	r = engine->RegisterEnumValue("RecruitType", "FIREPOWER", static_cast<int>(CRecruitTask::RecruitType::FIREPOWER)); ASSERT(r >= 0);
//	r = engine->SetDefaultNamespace(""); ASSERT(r >= 0);

	r = engine->RegisterObjectType("CCircuitAI", 0, asOBJ_REF | asOBJ_NOHANDLE); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CCircuitAI ai", circuit); ASSERT(r >= 0);

	r = engine->RegisterObjectType("CCircuitDef", 0, asOBJ_REF | asOBJ_NOCOUNT); ASSERT(r >= 0);
	r = engine->RegisterObjectType("CCircuitUnit", 0, asOBJ_REF | asOBJ_NOCOUNT); ASSERT(r >= 0);
	r = engine->RegisterObjectType("IUnitTask", 0, asOBJ_REF); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("IUnitTask", asBEHAVE_ADDREF, "void f()", asMETHODPR(IRefCounter, AddRef, (), int), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("IUnitTask", asBEHAVE_RELEASE, "void f()", asMETHODPR(IRefCounter, Release, (), int), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "int GetRefCount() const", asMETHODPR(IRefCounter, GetRefCount, () const, int), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "Type GetType() const", asMETHODPR(IUnitTask, GetType, () const, IUnitTask::Type), asCALL_THISCALL); ASSERT(r >= 0);
	// Script ledgers remember tasks across frames; without this they cannot
	// drop dead ones, and a remembered dead task returned from AiMakeTask is
	// refused by AssignTask -- the unit idles forever on a stale handle.
	r = engine->RegisterObjectMethod("IUnitTask", "bool IsDead() const", asMETHODPR(IUnitTask, IsDead, () const, bool), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "Type GetBuildType() const", asFUNCTION(Task_GetBuildType), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "const AIFloat3& GetBuildPos() const", asFUNCTION(Task_GetBuildPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "bool SetExactSite()", asFUNCTION(IUnitTask_SetExactSite), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "CCircuitDef@ get_buildDef() const property", asFUNCTION(Task_GetBuildDef), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "CCircuitUnit@ get_target() const property", asFUNCTION(Task_GetTarget), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// apex: primed here so the first call is not the one that pays for the
	// lookup; UnitArrayType() is what the bindings read (see above).
	engine->SetUserData(engine->GetTypeInfoByDecl("array<CCircuitUnit@>"),
			UNIT_ARRAY_TYPE_UD);
	r = engine->RegisterObjectMethod("IUnitTask", "array<CCircuitUnit@>@ GetUnits() const", asFUNCTION(IUnitTask_GetUnits), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void RemoveUnit(CCircuitUnit@)", asFUNCTION(IUnitTask_RemoveUnit), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "int GetFightType() const", asFUNCTION(IUnitTask_GetFightType), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void SetRaidGoal(const AIFloat3& in, float)", asFUNCTION(IUnitTask_SetRaidGoal), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "bool IsRaidRefused() const", asFUNCTION(IUnitTask_IsRaidRefused), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void SetScriptMove(const AIFloat3& in, int, bool)", asFUNCTION(IUnitTask_SetScriptMove), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void SetNetMove(const AIFloat3& in, int, bool)", asFUNCTION(IUnitTask_SetNetMove), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void SetKeepOut(const AIFloat3& in, float, int)", asFUNCTION(IUnitTask_SetKeepOut), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "bool IsFocusFight() const", asFUNCTION(IUnitTask_IsFocusFight), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "bool JoinOpen(CCircuitUnit@) const", asFUNCTION(IUnitTask_JoinOpen), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "bool IsJoinCommitted() const", asFUNCTION(IUnitTask_IsJoinCommitted), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void JoinAdmit(int)", asFUNCTION(IUnitTask_JoinAdmit), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void JoinCommit(int)", asFUNCTION(IUnitTask_JoinCommit), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void JoinReopen()", asFUNCTION(IUnitTask_JoinReopen), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void Abort()", asFUNCTION(IUnitTask_Abort), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("IUnitTask", "void Done()", asFUNCTION(IUnitTask_Done), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);

	r = engine->RegisterObjectProperty("CCircuitAI", "const int frame", asOFFSET(CCircuitAI, lastFrame)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitAI", "const int skirmishAIId", asOFFSET(CCircuitAI, skirmishAIId)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitAI", "const int teamId", asOFFSET(CCircuitAI, teamId)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitAI", "const int allyTeamId", asOFFSET(CCircuitAI, allyTeamId)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "CCircuitDef@ GetCircuitDef(const string& in)", asFUNCTION(CCircuitAI_GetCircuitDef), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "CCircuitDef@ GetCircuitDef(Id)", asMETHODPR(CCircuitAI, GetCircuitDef, (CCircuitDef::Id), CCircuitDef*), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetDefCount() const", asMETHOD(CCircuitAI, GetDefCount), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "CCircuitUnit@ GetTeamUnit(Id)", asMETHOD(CCircuitAI, GetTeamUnit), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string GetMapName() const", asFUNCTION(CCircuitAI_GetMapName), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetDecayDelayS() const", asFUNCTION(CCircuitAI_GetDecayDelayS), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetDecaySpeed() const", asFUNCTION(CCircuitAI_GetDecaySpeed), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string GetAiVersion() const", asFUNCTION(CCircuitAI_GetAiVersion), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string RosterLineOnce()", asFUNCTION(CCircuitAI_RosterLineOnce), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 SnapBuildPos(CCircuitDef@, const AIFloat3& in) const", asFUNCTION(CCircuitAI_SnapBuildPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetEnemyTeamSize() const", asMETHOD(CCircuitAI, GetEnemyTeamSize), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int CountEnemyDefNear(int, const AIFloat3& in, float)", asFUNCTION(CCircuitAI_CountEnemyDefNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetEnemyStaticDpsAt(const AIFloat3& in, int)", asFUNCTION(CCircuitAI_GetEnemyStaticDpsAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool CanDefReach(CCircuitDef@, const AIFloat3& in, const AIFloat3& in)", asFUNCTION(CCircuitAI_CanDefReach), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float DefMapCoverage(CCircuitDef@)", asFUNCTION(CCircuitAI_DefMapCoverage), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool CanDefReachAt(CCircuitDef@, const AIFloat3& in, const AIFloat3& in, float)", asFUNCTION(CCircuitAI_CanDefReachAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool IsZoneAlly(const AIFloat3& in)", asFUNCTION(CCircuitAI_IsZoneAlly), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void LearnedBuildAsk(CCircuitUnit@, CCircuitDef@)", asFUNCTION(CCircuitAI_LearnedBuildAsk), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float LearnedBuildBoost(CCircuitUnit@, CCircuitDef@)", asFUNCTION(CCircuitAI_LearnedBuildBoost), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int LearnedBuildMode()", asFUNCTION(CCircuitAI_LearnedBuildMode), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float LearnedBuildMax()", asFUNCTION(CCircuitAI_LearnedBuildMax), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool MexAllyBlocked(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_MexAllyBlocked), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool SensorRedundantAt(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_SensorRedundantAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool BuildSiteSafe(CCircuitUnit@, const AIFloat3& in)", asFUNCTION(CCircuitAI_BuildSiteSafe), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool IsNoPath(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_IsNoPath), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool CanBeBuiltAt(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_CanBeBuiltAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int ForgetEnemiesNear(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_ForgetEnemiesNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool IsLoadSave() const", asMETHOD(CCircuitAI, IsLoadSave), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "Type GetBindedRole(Type) const", asMETHOD(CCircuitAI, GetBindedRole), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetLeadTeamId() const", asFUNCTION(CCircuitAI_GetLeadTeamId), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// Sizing a quota: the unit limit, and what we are already holding of it.
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetUnitLimit() const", asFUNCTION(CCircuitAI_GetUnitLimit), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetUnitMax() const", asFUNCTION(CCircuitAI_GetUnitMax), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetTeamUnitCount(bool) const", asFUNCTION(CCircuitAI_GetTeamUnitCount), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "Type GetSideId() const", asMETHOD(CCircuitAI, GetSideId), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "const string& GetSideName() const", asMETHOD(CCircuitAI, GetSideName), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<Id>@ GetTeamIds() const", asFUNCTION(CCircuitAI_GetTeamIds), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void GiveUnits(const array<CCircuitUnit@>@+, int)", asFUNCTION(CCircuitAI_GiveUnits), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SendResources(float, float, int)", asFUNCTION(CCircuitAI_SendResources), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SendChat(const string& in)", asFUNCTION(CCircuitAI_SendChat), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SendToLua(const string& in)", asFUNCTION(CCircuitAI_SendToLua), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetTeamMetalFill(int) const", asFUNCTION(CCircuitAI_GetTeamMetalFill), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetTeamMetalIncome(int) const", asFUNCTION(CCircuitAI_GetTeamMetalIncome), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// In-process team coordination, replacing the synced-gadget rules params.
	// A hosted multiplayer game cannot carry synced Lua, but every AI the host
	// adds shares this process, so they can simply read each other.
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetDefBuildProgress(CCircuitDef@) const", asFUNCTION(CCircuitAI_GetDefBuildProgress), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool IsMetalField() const", asFUNCTION(CCircuitAI_IsMetalField), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float MetalFieldIncome() const", asFUNCTION(CCircuitAI_MetalFieldIncome), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetTunable(const string &in, float) const", asFUNCTION(CCircuitAI_GetTunable), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetOwnTunable(const string &in, float) const", asFUNCTION(CCircuitAI_GetOwnTunable), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int LoadOptionFloats(const string &in)", asFUNCTION(CCircuitAI_LoadOptionFloats), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float OptionFloat(int) const", asFUNCTION(CCircuitAI_OptionFloat), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetSpeedFactor() const", asFUNCTION(CCircuitAI_GetSpeedFactor), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetOrderLagSec() const", asFUNCTION(CCircuitAI_GetOrderLagSec), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float RecordRatio(const CCircuitDef@, int) const", asMETHOD(CCircuitAI, RecordRatio), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float YieldDealt(const CCircuitDef@, bool) const", asMETHOD(CCircuitAI, YieldDealt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float YieldSpent(const CCircuitDef@, bool) const", asMETHOD(CCircuitAI, YieldSpent), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int RecordCount(const CCircuitDef@, int) const", asMETHOD(CCircuitAI, RecordCount), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void RecordSetTier(const CCircuitDef@, int)", asMETHOD(CCircuitAI, RecordSetTier), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float RecordRatioVs(const CCircuitDef@, const CCircuitDef@) const", asMETHOD(CCircuitAI, RecordRatioVs), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float RecordRatioMix(const CCircuitDef@)", asMETHOD(CCircuitAI, RecordRatioMix), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetAllyPowerAt(const AIFloat3& in, float)", asMETHOD(CCircuitAI, GetAllyPowerAt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetAllyArmyMAt(const AIFloat3& in, float)", asMETHOD(CCircuitAI, GetAllyArmyMAt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetAllyArmyM(bool) const", asMETHOD(CCircuitAI, GetAllyArmyM), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float RecordFoeRatio(const CCircuitDef@, const CCircuitDef@) const", asMETHOD(CCircuitAI, RecordFoeRatio), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool RecordTweaked() const", asMETHOD(CCircuitAI, RecordTweaked), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "double ClockUs() const", asFUNCTION(CCircuitAI_ClockUs), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void PublishTeamValue(const string& in, float)", asFUNCTION(CCircuitAI_PublishTeamValue), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetSquadOrders(bool)", asMETHOD(CCircuitAI, SetSquadOrders), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float ReadTeamValue(int, const string& in, float) const", asFUNCTION(CCircuitAI_ReadTeamValue), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetBestWreckPos(const AIFloat3& in, float, float) const", asFUNCTION(CCircuitAI_GetBestWreckPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetBestRezPos(const AIFloat3& in, float, float) const", asFUNCTION(CCircuitAI_GetBestRezPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetWreckValueAt(const AIFloat3& in, float) const", asFUNCTION(CCircuitAI_GetWreckValueAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetFriendlyCostIn(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_GetFriendlyCostIn), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetAllyBlastM(const AIFloat3& in, float, float)", asFUNCTION(CCircuitAI_GetAllyBlastM), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetFieldWorkAt(const AIFloat3& in, float) const", asFUNCTION(CCircuitAI_GetFieldWorkAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetOwnRepairM() const", asFUNCTION(CCircuitAI_GetOwnRepairM), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetWeaponStaticOwner(int) const", asMETHOD(CCircuitAI, GetWeaponStaticOwner), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool GetBlockedBuildPos(AIFloat3& out)", asFUNCTION(CCircuitAI_GetBlockedBuildPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetBlockedBuildDef()", asFUNCTION(CCircuitAI_GetBlockedBuildDef), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool PopBlockedBuild(AIFloat3& out, int& out)", asFUNCTION(CCircuitAI_PopBlockedBuild), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetEngageBoost(float)", asMETHOD(CCircuitAI, SetEngageBoost), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetCommitted(bool)", asMETHOD(CCircuitAI, SetCommitted), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool GetAttackHotspot(AIFloat3& out, float& out)", asFUNCTION(CCircuitAI_GetAttackHotspot), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetChokePointCount() const", asMETHOD(CCircuitAI, GetChokePointCount), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetChokePointPos(int) const", asFUNCTION(CCircuitAI_GetChokePointPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetChokePointWidth(int) const", asMETHOD(CCircuitAI, GetChokePointWidth), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool GetChokePointEnds(int, AIFloat3& out, AIFloat3& out)", asFUNCTION(CCircuitAI_GetChokePointEnds), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetChokePointArea(int, int) const", asMETHOD(CCircuitAI, GetChokePointArea), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetFrontPos(const AIFloat3& in)", asMETHOD(CCircuitAI, SetFrontPos), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetHealPos(const AIFloat3& in)", asMETHOD(CCircuitAI, SetHealPos), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetBaseGrid(const AIFloat3& in, const AIFloat3& in, float, float, float, float)", asFUNCTION(CCircuitAI_SetBaseGrid), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 SnapToLattice(CCircuitDef@, const AIFloat3& in) const", asFUNCTION(CCircuitAI_SnapToLattice), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool InAnyBaseLane(const AIFloat3& in) const", asFUNCTION(CCircuitAI_InAnyBaseLane), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetNearestEnemyBox(const AIFloat3& in) const", asFUNCTION(CCircuitAI_GetNearestEnemyBox), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetNearestEnemyBoxMin(const AIFloat3& in) const", asFUNCTION(CCircuitAI_GetNearestEnemyBoxMin), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetNearestEnemyBoxMax(const AIFloat3& in) const", asFUNCTION(CCircuitAI_GetNearestEnemyBoxMax), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float WalkFrontLen()", asMETHOD(CCircuitAI, WalkFrontLen), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 WalkFrontAt(float, const AIFloat3& in)", asMETHOD(CCircuitAI, WalkFrontAt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 WalkTowards(const AIFloat3& in, float, bool)", asMETHOD(CCircuitAI, WalkTowards), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float LaneShare(float)", asMETHOD(CCircuitAI, LaneShare), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool IsOurGround(const AIFloat3& in)", asMETHOD(CCircuitAI, IsOurGround), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool IsPosOnMap(const AIFloat3& in) const",asMETHOD(CCircuitAI, IsPosOnMap), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetAllyInflAt(const AIFloat3& in) const", asMETHOD(CCircuitAI, GetAllyInflAt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetAllyDefendInflAt(const AIFloat3& in) const", asMETHOD(CCircuitAI, GetAllyDefendInflAt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetEnemyInflAt(const AIFloat3& in) const", asMETHOD(CCircuitAI, GetEnemyInflAt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetNetInflAt(const AIFloat3& in) const", asMETHOD(CCircuitAI, GetNetInflAt), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void DrawPoint(const AIFloat3& in, const string& in)", asMETHOD(CCircuitAI, DrawPoint), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void DrawLine(const AIFloat3& in, const AIFloat3& in)", asMETHOD(CCircuitAI, DrawLine), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void DrawErase(const AIFloat3& in)", asMETHOD(CCircuitAI, DrawErase), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 FindBuildSiteNear(CCircuitDef@, const AIFloat3& in, float)", asFUNCTION(CCircuitAI_FindBuildSiteNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool CanPlaceCell(CCircuitDef@, const AIFloat3& in, AIFloat3& out)", asFUNCTION(CCircuitAI_CanPlaceCell), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void ReserveZone(float, float, float, float, CCircuitDef@)", asFUNCTION(CCircuitAI_ReserveZone), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void ClearZones()", asFUNCTION(CCircuitAI_ClearZones), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int FactorySiteFacing(CCircuitDef@, const AIFloat3& in)", asMETHOD(CCircuitAI, FactorySiteFacing), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetEngageBoost() const", asMETHOD(CCircuitAI, GetEngageBoost), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<CCircuitUnit@>@ GetOwnUnitsOfDef(CCircuitDef@, const AIFloat3& in, float)", asFUNCTION(CCircuitAI_GetOwnUnitsOfDef), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<CCircuitUnit@>@ GetOwnStructsNear(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_GetOwnStructsNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<CCircuitUnit@>@ PlotBlockers(CCircuitDef@, const AIFloat3& in, float)", asFUNCTION(CCircuitAI_PlotBlockers), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "const string PlaceWhy(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_PlaceWhy), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool GroundTakes(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_GroundTakes), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool PlotReserved(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_PlotReserved), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int PlotShoo(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_PlotShoo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ ExitPathBlockers()", asFUNCTION(CCircuitAI_ExitPathBlockers), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float FacExitGap(CCircuitUnit@, const AIFloat3& in, AIFloat3& out, AIFloat3& out)", asFUNCTION(CCircuitAI_FacExitGap), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void MarkReclaim(CCircuitUnit@, int)", asFUNCTION(CCircuitAI_MarkReclaim), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int TurretsReclaim(CCircuitUnit@, int, int)", asFUNCTION(CCircuitAI_TurretsReclaim), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int TurretsReclaimAlly(int, int, int)", asFUNCTION(CCircuitAI_TurretsReclaimAlly), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ EnemiesToReclaimNear(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_EnemiesToReclaimNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void PairBins(const array<AIFloat3>@+, const array<float>@+, float, array<float>@+, array<float>@+)", asFUNCTION(CCircuitAI_PairBins), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float LatheJobRate(CCircuitUnit@)", asFUNCTION(CCircuitAI_LatheJobRate), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int TurretsReclaimEnemy(int, const array<CCircuitUnit@>@+, int)", asFUNCTION(CCircuitAI_TurretsReclaimEnemy), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float DefReclaimedM()", asFUNCTION(CCircuitAI_DefReclaimedM), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int DefReclaimedN()", asFUNCTION(CCircuitAI_DefReclaimedN), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ GetAllyDefences()", asFUNCTION(CCircuitAI_GetAllyDefences), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ GetAllyStatics()", asFUNCTION(CCircuitAI_GetAllyStatics), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ GetAllyPlants()", asFUNCTION(CCircuitAI_GetAllyPlants), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ GetAllyBuilds()", asFUNCTION(CCircuitAI_GetAllyBuilds), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ GetAllyStructsNear(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_GetAllyStructsNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool DropClear(const CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_DropClear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetTeamIncomeMult(int)", asFUNCTION(CCircuitAI_GetTeamIncomeMult), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetFoeIncomeMultMax()", asFUNCTION(CCircuitAI_GetFoeIncomeMultMax), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetTeamBoard(int, float)", asFUNCTION(CCircuitAI_SetTeamBoard), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetTeamBoard(int, float)", asFUNCTION(CCircuitAI_GetTeamBoard), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<float>@ GetUnsafeSites()", asFUNCTION(CCircuitAI_GetUnsafeSites), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool GroundConnected(const AIFloat3& in, const AIFloat3& in)", asFUNCTION(CCircuitAI_GroundConnected), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "array<CCircuitUnit@>@ GetOwnDamagedNear(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_GetOwnDamagedNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetPathLength(CCircuitUnit@, const AIFloat3& in)", asFUNCTION(CCircuitAI_GetPathLength), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int WalkMapStart(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitAI_WalkMapStart), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float WalkMapCost(int, const AIFloat3& in, float)", asFUNCTION(CCircuitAI_WalkMapCost), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetEnemyCostAt(const AIFloat3& in, float) const", asFUNCTION(CCircuitAI_GetEnemyCostAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float EnemyReachSlack(const AIFloat3& in, float) const", asFUNCTION(CCircuitAI_EnemyReachSlack), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetBuilderThreatAt(const AIFloat3& in) const", asFUNCTION(CCircuitAI_GetBuilderThreatAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetThreatAt(const AIFloat3& in) const", asFUNCTION(CCircuitAI_GetThreatAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void TerritoryRay(const AIFloat3& in, const AIFloat3& in, float, int, float, float, bool, float &out, float &out, float &out, int &out)", asFUNCTION(CCircuitAI_TerritoryRay), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetTerritoryAt(const AIFloat3& in)", asFUNCTION(CCircuitAI_GetTerritoryAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetTerritoryVersion()", asFUNCTION(CCircuitAI_GetTerritoryVersion), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetTerritoryBars(float, float)", asFUNCTION(CCircuitAI_SetTerritoryBars), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void GetTerritoryBars(float &out, float &out)", asFUNCTION(CCircuitAI_GetTerritoryBars), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetWreckFieldVersion()", asFUNCTION(CCircuitAI_GetWreckFieldVersion), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetUnitThreatAt(CCircuitUnit@, const AIFloat3& in) const", asFUNCTION(CCircuitAI_GetUnitThreatAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool UnitControl(CCircuitUnit@, bool)", asFUNCTION(CCircuitAI_UnitControl), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool UnitControl(Id, bool)", asMETHODPR(CCircuitAI, UnitControl, (ICoreUnit::Id, bool), bool), asCALL_THISCALL); ASSERT(r >= 0);
	// Lua<-->AI communications [in Spring 0.83+]
	r = engine->RegisterObjectMethod("CCircuitAI", "string CallRules(const string& in)", asFUNCTION(CCircuitAI_CallRules), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string CallUI(const string& in)", asFUNCTION(CCircuitAI_CallUI), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string ArmyNetAirAsk(const string& in)", asFUNCTION(CCircuitAI_ArmyNetAirAsk), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// RulesParams accessors on AI (game/team)
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetElevationAt(const AIFloat3& in) const", asFUNCTION(CCircuitAI_GetElevationAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "bool IsPosInLos(const AIFloat3& in) const", asFUNCTION(CCircuitAI_IsPosInLos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string ReadVfsFile(const string& in) const", asFUNCTION(CCircuitAI_ReadVfsFile), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "void SetLavaCrest(float)", asMETHOD(CCircuitAI, SetLavaCrest), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetGameRulesParam(const string& in, float) const", asFUNCTION(CCircuitAI_GetGameRulesParamFloat), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string GetGameRulesParam(const string& in, const string& in) const", asFUNCTION(CCircuitAI_GetGameRulesParamString), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetTeamRulesParam(const string& in, float) const", asFUNCTION(CCircuitAI_GetTeamRulesParamFloat), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "string GetTeamRulesParam(const string& in, const string& in) const", asFUNCTION(CCircuitAI_GetTeamRulesParamString), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);

	CMaskHandler* sideMasker = &circuit->GetGameAttribute()->GetSideMasker();
	CMaskHandler* roleMasker = &circuit->GetGameAttribute()->GetRoleMasker();
	CMaskHandler* attrMasker = &circuit->GetGameAttribute()->GetAttrMasker();
	r = engine->RegisterObjectType("CMaskHandler", 0, asOBJ_REF | asOBJ_NOHANDLE); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CMaskHandler aiSideMasker", sideMasker); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CMaskHandler aiRoleMasker", roleMasker); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CMaskHandler aiAttrMasker", attrMasker); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CMaskHandler", "TypeMask GetTypeMask(const string& in)", asMETHOD(CMaskHandler, GetTypeMask), asCALL_THISCALL); ASSERT(r >= 0);

	r = engine->RegisterGlobalFunction("TypeMask AiAddRole(const string& in, Type)", asMETHOD(CInitScript, AddRole), asCALL_THISCALL_ASGLOBAL, this); ASSERT(r >= 0);

	r = engine->RegisterObjectMethod("CCircuitDef", "void SetMainRole(Type)", asMETHOD(CCircuitDef, SetMainRole), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "Type GetMainRole() const", asMETHOD(CCircuitDef, GetMainRole), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsRespRoleAny(Mask) const", asMETHOD(CCircuitDef, IsRespRoleAny), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsRoleAny(Mask) const", asMETHOD(CCircuitDef, IsRoleAny), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void AddAttribute(Type)", asMETHOD(CCircuitDef, AddAttribute), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void DelAttribute(Type)", asMETHOD(CCircuitDef, DelAttribute), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void TglAttribute(Type)", asMETHOD(CCircuitDef, TglAttribute), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsAttrAny(Mask) const", asMETHOD(CCircuitDef, IsAttrAny), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "const string GetName() const", asFUNCTION(CCircuitDef_GetName), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "const string GetCustomParam(const string&in) const", asFUNCTION(CCircuitDef_GetCustomParam), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const Id id", asOFFSET(CCircuitDef, id)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsAvailable(int)", asMETHODPR(CCircuitDef, IsAvailable, (int) const, bool), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const int count", asOFFSET(CCircuitDef, count)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float health", asOFFSET(CCircuitDef, health)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float speed", asOFFSET(CCircuitDef, speed)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float losRadius", asOFFSET(CCircuitDef, losRadius)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float sonarRadius", asOFFSET(CCircuitDef, sonarRadius)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float costM", asOFFSET(CCircuitDef, costM)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float costE", asOFFSET(CCircuitDef, costE)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float threat", asOFFSET(CCircuitDef, defThreat)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float power", asOFFSET(CCircuitDef, power)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float defDmg", asOFFSET(CCircuitDef, defThrDmg)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float pwrDmg", asOFFSET(CCircuitDef, pwrDmg)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float airThrDmg", asOFFSET(CCircuitDef, airThrDmg)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float surfThrDmg", asOFFSET(CCircuitDef, surfThrDmg)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float waterThrDmg", asOFFSET(CCircuitDef, waterThrDmg)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "const float minRange", asOFFSET(CCircuitDef, minRange)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMaxRange(Type) const", asMETHODPR(CCircuitDef, GetMaxRange, (CCircuitDef::RangeType) const, float), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMaxRange() const", asMETHODPR(CCircuitDef, GetMaxRange, () const, float), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetLandRange() const", asMETHOD(CCircuitDef, GetLandRange), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetAirRange() const", asMETHOD(CCircuitDef, GetAirRange), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetWaterRange() const", asMETHOD(CCircuitDef, GetWaterRange), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetRange(Type, float)", asMETHODPR(CCircuitDef, SetRange, (CCircuitDef::RangeType, float), void), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetRange(float)", asMETHODPR(CCircuitDef, SetRange, (float), void), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetAirThreat() const", asMETHOD(CCircuitDef, GetAirThreat), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetSurfThreat() const", asMETHOD(CCircuitDef, GetSurfThreat), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetWaterThreat() const", asMETHOD(CCircuitDef, GetWaterThreat), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsAbleToFly() const", asMETHOD(CCircuitDef, IsAbleToFly), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsRoleByStats() const", asMETHOD(CCircuitDef, IsRoleByStats), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsMobile() const", asMETHOD(CCircuitDef, IsMobile), asCALL_THISCALL); ASSERT(r >= 0);
	// BUILD RANGE IS NOT A CONSTANT. apexearth: "players can tweak game settings
	// which increase build range." Reading the def's own value is the only way a
	// placement rule can stay correct under a modoption that changes it.
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetBuildDistance() const", asMETHOD(CCircuitDef, GetBuildDistance), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsMex() const", asMETHOD(CCircuitDef, IsMex), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsBuilder() const", asMETHOD(CCircuitDef, IsBuilder), asCALL_THISCALL); ASSERT(r >= 0);
	// Def-property senses for the Catalog (docs/how-it-works.md).
	// costM/costE/health/speed/power are already object properties above.
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetBuildTime() const", asMETHOD(CCircuitDef, GetBuildTime), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetBuildSpeed() const", asMETHOD(CCircuitDef, GetBuildSpeed), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetWorkerTime() const", asMETHOD(CCircuitDef, GetWorkerTime), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetExtractsM() const", asMETHOD(CCircuitDef, GetExtractsM), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetUpkeepM() const", asMETHOD(CCircuitDef, GetUpkeepM), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetUpkeepE() const", asMETHOD(CCircuitDef, GetUpkeepE), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetCloakCost() const", asMETHOD(CCircuitDef, GetCloakCost), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetReloadTime() const", asMETHOD(CCircuitDef, GetReloadTime), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsWind() const", asMETHOD(CCircuitDef, IsWind), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMakeM() const", asMETHOD(CCircuitDef, GetMakeM), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMakeE() const", asMETHOD(CCircuitDef, GetMakeE), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsNeedGeo() const", asMETHOD(CCircuitDef, IsNeedGeo), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetAreaCells() const", asMETHOD(CCircuitDef, GetAreaCells), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetFootX() const", asMETHOD(CCircuitDef, GetFootX), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetFootZ() const", asMETHOD(CCircuitDef, GetFootZ), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetHealth() const", asMETHOD(CCircuitDef, GetHealth), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetAutoHealPerSec() const", asFUNCTION(CCircuitDef_GetAutoHealPerSec), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMinWaterDepth() const", asFUNCTION(CCircuitDef_GetMinWaterDepth), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMaxWaterDepth() const", asFUNCTION(CCircuitDef_GetMaxWaterDepth), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMaxHeightDif() const", asFUNCTION(CCircuitDef_GetMaxHeightDif), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetAoe() const", asMETHOD(CCircuitDef, GetAoe), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsAlwaysHitDef() const", asMETHOD(CCircuitDef, IsAlwaysHit), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsDumbFireDef() const", asMETHOD(CCircuitDef, IsDumbFire), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawDps() const", asMETHOD(CCircuitDef, GetRawDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetDpsVs(int) const", asMETHOD(CCircuitDef, GetDpsVs), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetShieldDps() const", asMETHOD(CCircuitDef, GetShieldDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetArmorType() const", asMETHOD(CCircuitDef, GetArmorType), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawDmg() const", asMETHOD(CCircuitDef, GetRawDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawSurfDps() const", asMETHOD(CCircuitDef, GetRawSurfDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawAirDps() const", asMETHOD(CCircuitDef, GetRawAirDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawWaterDps() const", asMETHOD(CCircuitDef, GetRawWaterDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawSurfDmg() const", asMETHOD(CCircuitDef, GetRawSurfDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetVolleyDmg() const", asMETHOD(CCircuitDef, GetVolleyDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetVolleySurfDmg() const", asMETHOD(CCircuitDef, GetVolleySurfDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetVolleyAirDmg() const", asMETHOD(CCircuitDef, GetVolleyAirDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetScoreDps() const", asMETHOD(CCircuitDef, GetScoreDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetScoreSurfDps() const", asMETHOD(CCircuitDef, GetScoreSurfDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetScoreAirDps() const", asMETHOD(CCircuitDef, GetScoreAirDps), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetLandRangeDmg() const", asMETHOD(CCircuitDef, GetLandRangeDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetAirRangeDmg() const", asMETHOD(CCircuitDef, GetAirRangeDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMaxRangeDmg() const", asMETHOD(CCircuitDef, GetMaxRangeDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawAirDmg() const", asMETHOD(CCircuitDef, GetRawAirDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRawWaterDmg() const", asMETHOD(CCircuitDef, GetRawWaterDmg), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetBlastRadius() const", asMETHOD(CCircuitDef, GetBlastRadius), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetBlastDamage() const", asMETHOD(CCircuitDef, GetBlastDamage), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetBlastEdge() const", asMETHOD(CCircuitDef, GetBlastEdge), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetSelfDRadius() const", asMETHOD(CCircuitDef, GetSelfDRadius), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetSelfDDamage() const", asMETHOD(CCircuitDef, GetSelfDDamage), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetSelfDEdge() const", asMETHOD(CCircuitDef, GetSelfDEdge), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetLatticeStride(float, float)", asMETHOD(CCircuitDef, SetLatticeStride), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsRadarDef() const", asMETHOD(CCircuitDef, IsRadar), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsJammerDef() const", asMETHOD(CCircuitDef, IsJammer), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRadarRadius() const", asMETHOD(CCircuitDef, GetRadarRadius), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetJammerRadius() const", asMETHOD(CCircuitDef, GetJammerRadius), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsAntiNukeW() const", asMETHOD(CCircuitDef, IsAntiNukeW), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsStockSpawner() const", asMETHOD(CCircuitDef, IsStockSpawner), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetStockLimit() const", asMETHOD(CCircuitDef, GetStockLimit), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetStockTime() const", asMETHOD(CCircuitDef, GetStockTime), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsTargFac() const", asMETHOD(CCircuitDef, IsTargFac), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsKamikazeDef() const", asMETHOD(CCircuitDef, IsKamikazeDef), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsShieldDef() const", asMETHOD(CCircuitDef, IsShieldDef), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetShieldRadius() const", asMETHOD(CCircuitDef, GetShieldRadius), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetMaxShield() const", asMETHOD(CCircuitDef, GetMaxShield), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetShieldRegen() const", asMETHOD(CCircuitDef, GetShieldRegen), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetShieldIntercept() const", asMETHOD(CCircuitDef, GetShieldIntercept), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetShotShieldMask() const", asMETHOD(CCircuitDef, GetShotShieldMask), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetAntiCover() const", asMETHOD(CCircuitDef, GetAntiCover), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "string GetActTrace() const", asMETHOD(CCircuitUnit, GetActTrace), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "int GetDamagedWeapon() const", asMETHOD(CCircuitUnit, GetDamagedWeapon), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "int GetDamagedFrame() const", asMETHOD(CCircuitUnit, GetDamagedFrame), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "bool HotRoadTo(const AIFloat3& in)", asFUNCTION(CCircuitUnit_HotRoadToTeam), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void SetScriptFree(bool)", asFUNCTION(CCircuitUnit_SetScriptFree), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "bool CmdAttackEnemy(int)", asFUNCTION(CCircuitUnit_CmdAttackEnemy), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "bool CmdAimAt(int)", asFUNCTION(CCircuitUnit_CmdAimAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsRezAble() const", asMETHOD(CCircuitDef, IsRezAble), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetStoreM() const", asMETHOD(CCircuitDef, GetStoreM), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetStoreE() const", asMETHOD(CCircuitDef, GetStoreE), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetConvertCapacity() const", asMETHOD(CCircuitDef, GetConvertCapacity), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetConvertRatio() const", asMETHOD(CCircuitDef, GetConvertRatio), asCALL_THISCALL); ASSERT(r >= 0);
	// Native buildOptions lookup (an unordered_set::find), already computed for
	// CircuitAI's own task assignment -- exposing it lets script guard a task
	// against the "no constructor of ours can build this" silent no-op instead
	// of approximating capability from cost or name (see IsAdvConDef).
	r = engine->RegisterObjectMethod("CCircuitDef", "bool CanBuild(CCircuitDef@) const", asMETHODPR(CCircuitDef, CanBuild, (const CCircuitDef*) const, bool), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "int maxThisUnit", asOFFSET(CCircuitDef, maxThisUnit)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "int sinceFrame", asOFFSET(CCircuitDef, sinceFrame)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitDef", "int cooldown", asOFFSET(CCircuitDef, cooldown)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetIgnore(bool)", asMETHOD(CCircuitDef, SetIgnore), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsIgnore() const", asMETHOD(CCircuitDef, IsIgnore), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetThreatKernel(float)", asMETHOD(CCircuitDef, SetThreatKernel), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetFireState(int)", asMETHOD(CCircuitDef, SetFireState), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetFireState() const", asMETHOD(CCircuitDef, GetFireState), asCALL_THISCALL); ASSERT(r >= 0);
	// CCircuitDef is owned per CCircuitAI, so this scopes to one instance --
	// unlike behaviour.json's retreat, which applies to every player.
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetRetreat(float)", asMETHOD(CCircuitDef, SetRetreat), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "float GetRetreat() const", asMETHOD(CCircuitDef, GetRetreat), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetSpearhead(bool)", asMETHOD(CCircuitDef, SetSpearhead), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsSpearhead() const", asMETHOD(CCircuitDef, IsSpearhead), asCALL_THISCALL); ASSERT(r >= 0);
	// Rule a def out entirely. IsAvailable() is maxThisUnit > count, so zero makes
	// every availability check fail wherever it is asked -- factory weights, build
	// chains, role lookups -- rather than needing each of them taught a new rule.
	r = engine->RegisterObjectMethod("CCircuitDef", "void SetMaxThisUnit(int)", asMETHOD(CCircuitDef, SetMaxThisUnit), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "int GetMaxThisUnit() const", asMETHOD(CCircuitDef, GetMaxThisUnit), asCALL_THISCALL); ASSERT(r >= 0);
	// Surface class, so script can ask what a unit needs water FOR. Hover is
	// isSurfer, not isAmphibious -- CircuitDef::fillSurface carries a standing
	// FIXME that it cannot filter hover out, and classifies it by elevation range
	// instead: below water and high above it.
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsAmphibious() const", asMETHOD(CCircuitDef, IsAmphibious), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsFloater() const", asMETHOD(CCircuitDef, IsFloater), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsSurfer() const", asMETHOD(CCircuitDef, IsSurfer), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool IsSubmarine() const", asMETHOD(CCircuitDef, IsSubmarine), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool HasSurfToLand() const", asMETHOD(CCircuitDef, HasSurfToLand), asCALL_THISCALL); ASSERT(r >= 0);

	r = engine->RegisterObjectProperty("CCircuitUnit", "const Id id", asOFFSET(CCircuitUnit, id)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CCircuitUnit", "const CCircuitDef@ circuitDef", asOFFSET(CCircuitUnit, circuitDef)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "const AIFloat3& GetPos(int)", asMETHODPR(CCircuitUnit, GetPos, (int), const AIFloat3&), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void AddAttribute(Type)", asMETHOD(CCircuitUnit, AddAttribute), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void DelAttribute(Type)", asMETHOD(CCircuitUnit, DelAttribute), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void TglAttribute(Type)", asMETHOD(CCircuitUnit, TglAttribute), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "bool IsAttrAny(Mask) const", asMETHOD(CCircuitUnit, IsAttrAny), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void SetFireState(int)", asFUNCTION(CCircuitUnit_SetFireState), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// Issue a move order DIRECTLY, bypassing the task system. Expressing commander
	// retreat as a task returned from AiMakeTask lost 0-20 with metal at 6,631:
	// AiMakeTask is the only place the commander gets work, so substituting a
	// retreat task substitutes for everything it would otherwise build. A raw
	// command moves the unit without consuming its task slot.
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdMoveTo(const AIFloat3& in)", asFUNCTION(CCircuitUnit_CmdMoveTo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdClearMoveTo(const AIFloat3& in)", asFUNCTION(CCircuitUnit_CmdClearMoveTo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdGuard(CCircuitUnit@)", asFUNCTION(CCircuitUnit_CmdGuard), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdHoldPos(bool)", asFUNCTION(CCircuitUnit_CmdHoldPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdFightTo(const AIFloat3& in)", asFUNCTION(CCircuitUnit_CmdFightTo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void SetSquadOwned(bool)", asFUNCTION(CCircuitUnit_SetSquadOwned), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "bool IsSquadOwned() const", asMETHOD(CCircuitUnit, IsSquadOwned), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdReclaimUnit(CCircuitUnit@)", asFUNCTION(CCircuitUnit_CmdReclaimUnit), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdLoadUnit(CCircuitUnit@)", asFUNCTION(CCircuitUnit_CmdLoadUnit), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdUnloadAt(const AIFloat3& in, CCircuitUnit@)", asFUNCTION(CCircuitUnit_CmdUnloadAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitDef", "bool CanLift(const CCircuitDef@) const", asFUNCTION(CCircuitDef_CanLift), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdUnloadArea(const AIFloat3& in, float)", asFUNCTION(CCircuitUnit_CmdUnloadArea), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetResUse(CCircuitUnit@, bool)", asFUNCTION(CCircuitAI_GetResUse), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "int GetFacing()", asFUNCTION(CCircuitUnit_GetFacing), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdAttackGround(const AIFloat3& in)", asFUNCTION(CCircuitUnit_CmdAttackGround), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "int GetStockpile()", asFUNCTION(CCircuitUnit_GetStockpile), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdStop()", asFUNCTION(CCircuitUnit_CmdStop), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdPatrolTo(const AIFloat3& in)", asFUNCTION(CCircuitUnit_CmdPatrolTo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetEnemyAirCostNear(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_GetEnemyAirCostNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetEnemyArmedCostNear(const AIFloat3& in, float)", asFUNCTION(CCircuitAI_GetEnemyArmedCostNear), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "float GetEnemyMaxMobileCostM() const", asFUNCTION(CCircuitAI_GetEnemyMaxMobileCostM), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "int GetChokeCount() const", asFUNCTION(CCircuitAI_GetChokeCount), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetChokeCenter(int) const", asFUNCTION(CCircuitAI_GetChokeCenter), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetChokeEnd1(int) const", asFUNCTION(CCircuitAI_GetChokeEnd1), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitAI", "AIFloat3 GetChokeEnd2(int) const", asFUNCTION(CCircuitAI_GetChokeEnd2), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// apex: for the commander D-gun raid want -- see CCircuitUnit_PushDGun's
	// own comment for why script only needs to get close and push once.
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdCloak(bool)", asFUNCTION(CCircuitUnit_CmdCloak), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void PushDGun(float)", asFUNCTION(CCircuitUnit_PushDGun), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "bool DGunReady(int, float)", asFUNCTION(CCircuitUnit_DGunReady), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "float DGunCostE()", asFUNCTION(CCircuitUnit_DGunCostE), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "float DGunRange()", asFUNCTION(CCircuitUnit_DGunRange), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "float DGunAoe()", asFUNCTION(CCircuitUnit_DGunAoe), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "float DGunSpeed()", asFUNCTION(CCircuitUnit_DGunSpeed), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "float DGunReload()", asFUNCTION(CCircuitUnit_DGunReload), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void SetDGunClose(bool)", asFUNCTION(CCircuitUnit_SetDGunClose), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "int DGunOrders()", asFUNCTION(CCircuitUnit_DGunOrders), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// A factory told to repeat re-queues what it finishes, so a spam lab keeps
	// producing instead of waiting to be handed each unit as a separate task.
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdRepeat(bool)", asFUNCTION(CCircuitUnit_CmdRepeat), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdBARPriority(float)", asFUNCTION(CCircuitUnit_CmdBARPriority), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// Build orders straight to a factory, bypassing CRecruitTask entirely. The
	// two schemes cannot share a factory: CRecruitTask::Finish() calls Cancel(),
	// which CmdRemoves every build order still queued, so the first completion
	// under the task scheme wipes a standing queue.
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdBuildUnit(CCircuitDef@, int, bool)", asFUNCTION(CCircuitUnit_CmdBuildUnit), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdBuildQueuedAt(CCircuitDef@, const AIFloat3& in)", asFUNCTION(CCircuitUnit_CmdBuildQueuedAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// Reading the factory's own queue. Pass null to count every build order on it.
	r = engine->RegisterObjectMethod("CCircuitUnit", "int CmdQueueSize()", asFUNCTION(CCircuitUnit_CmdQueueSize), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "int CountQueued(CCircuitDef@)", asFUNCTION(CCircuitUnit_CountQueued), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// Jump the queue without clearing it -- how an advanced constructor gets built
	// first when the tier changes.
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdInsertBuild(CCircuitDef@, bool)", asFUNCTION(CCircuitUnit_CmdInsertBuild), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void CmdAppendBuild(CCircuitDef@)", asFUNCTION(CCircuitUnit_CmdAppendBuild), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// Health is the missing half of "is this risky". Threat alone said commanders
	// die where the map reads ZERO, because the killer is often at range -- the
	// last plasma shots landing on a commander already running. Health loss is
	// unambiguous and fires whether the shooter is adjacent or far away.
	r = engine->RegisterObjectMethod("CCircuitUnit", "float GetHealthPercent()", asMETHOD(CCircuitUnit, GetHealthPercent), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void SetMoveState(int)", asFUNCTION(CCircuitUnit_SetMoveState), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "void SelfDestruct(bool)", asFUNCTION(CCircuitUnit_SelfDestruct), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "IUnitTask@+ get_task() const property", asFUNCTION(CCircuitUnit_GetTask), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	// RulesParams accessor on Unit
	r = engine->RegisterObjectMethod("CCircuitUnit", "float GetRulesParam(const string& in, float) const", asFUNCTION(CCircuitUnit_GetRulesParamFloat), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CCircuitUnit", "string GetRulesParam(const string& in, const string& in) const", asFUNCTION(CCircuitUnit_GetRulesParamString), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);

	CSetupManager* setupMgr = circuit->GetSetupManager();
	r = engine->RegisterObjectType("CSetupManager", 0, asOBJ_REF | asOBJ_NOHANDLE); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CSetupManager aiSetupMgr", setupMgr); ASSERT(r >= 0);
	// AS docs / "Registering object methods" / "Composite members"
	r = engine->RegisterObjectMethod("CSetupManager", "dictionary@ GetModOptions()", asMETHOD(CSetupScript, GetModOptions), asCALL_THISCALL, 0, asOFFSET(CSetupManager, script), true); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CSetupManager", "AIFloat3 GetBasePos() const", asFUNCTION(CSetupManager_GetBasePos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CSetupManager", "void SetBasePos(const AIFloat3& in)", asMETHOD(CSetupManager, SetBasePos), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CSetupManager", "void SetLanePos(const AIFloat3& in)", asFUNCTION(CSetupManager_SetLanePos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CSetupManager", "AIFloat3 GetLanePos() const", asFUNCTION(CSetupManager_GetLanePos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CSetupManager", "AIFloat3 GetEnemyBoxCentre() const", asFUNCTION(CSetupManager_GetEnemyBoxCentre), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CSetupManager", "void SetFoeBase(const AIFloat3& in)", asFUNCTION(CSetupManager_SetFoeBase), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
}

CInitScript::~CInitScript()
{
	for (auto& kv : takenContexts) {
		if (kv.second) {
			kv.second->Release();  // dictionary param
		}
		script->ReleaseContext(kv.first);
	}
}

bool CInitScript::InitConfig(const std::string& profile,
		std::vector<std::string>& outCfgParts, CCircuitDef::SArmorInfo& outArmor)
{
	asIScriptEngine* engine = script->GetEngine();
	// FIXME: asASSERT( refCount == 0 ); at lib/angelscript/source/as_configgroup.cpp:157
	//        on exit
//	int r = engine->BeginConfigGroup(CScriptManager::initName.c_str()); ASSERT(r >= 0);
	int r = engine->RegisterObjectType("SArmorInfo", sizeof(CCircuitDef::SArmorInfo), asOBJ_VALUE | asGetTypeTraits<CCircuitDef::SArmorInfo>()); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SArmorInfo", asBEHAVE_CONSTRUCT, "void f()", asFUNCTION(ConstructSArmorInfo), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SArmorInfo", asBEHAVE_CONSTRUCT, "void f(const SArmorInfo& in)", asFUNCTION(ConstructCopySArmorInfo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SArmorInfo", asBEHAVE_DESTRUCT, "void f()", asFUNCTION(DestructSArmorInfo), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("SArmorInfo", "SArmorInfo &opAssign(const SArmorInfo &in)", asFUNCTION(AssignSArmorInfoToSArmorInfo), asCALL_CDECL_OBJFIRST); assert( r >= 0 );
	r = engine->RegisterObjectMethod("SArmorInfo", "void AddAir(int)", asFUNCTION(AddAirArmor), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("SArmorInfo", "void AddSurface(int)", asFUNCTION(AddSurfaceArmor), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("SArmorInfo", "void AddWater(int)", asFUNCTION(AddWaterArmor), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectType("SCategoryInfo", sizeof(SInitInfo::SCategoryInfo), asOBJ_VALUE | asGetTypeTraits<SInitInfo::SCategoryInfo>()); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SCategoryInfo", asBEHAVE_CONSTRUCT, "void f()", asFUNCTION(ConstructSCategoryInfo), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SCategoryInfo", asBEHAVE_CONSTRUCT, "void f(const SCategoryInfo& in)", asFUNCTION(ConstructCopySCategoryInfo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SCategoryInfo", asBEHAVE_DESTRUCT, "void f()", asFUNCTION(DestructSCategoryInfo), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("SCategoryInfo", "SCategoryInfo &opAssign(const SCategoryInfo &in)", asFUNCTION(AssignSCategoryInfoToSCategoryInfo), asCALL_CDECL_OBJFIRST); assert( r >= 0 );
	r = engine->RegisterObjectProperty("SCategoryInfo", "string air", asOFFSET(SInitInfo::SCategoryInfo, air)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("SCategoryInfo", "string land", asOFFSET(SInitInfo::SCategoryInfo, land)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("SCategoryInfo", "string water", asOFFSET(SInitInfo::SCategoryInfo, water)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("SCategoryInfo", "string bad", asOFFSET(SInitInfo::SCategoryInfo, bad)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("SCategoryInfo", "string good", asOFFSET(SInitInfo::SCategoryInfo, good)); ASSERT(r >= 0);
	r = engine->RegisterObjectType("SInitInfo", sizeof(SInitInfo), asOBJ_VALUE | asGetTypeTraits<SInitInfo>()); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SInitInfo", asBEHAVE_CONSTRUCT, "void f()", asFUNCTION(ConstructSInitInfo), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SInitInfo", asBEHAVE_CONSTRUCT, "void f(const SInitInfo& in)", asFUNCTION(ConstructCopySInitInfo), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectBehaviour("SInitInfo", asBEHAVE_DESTRUCT, "void f()", asFUNCTION(DestructSInitInfo), asCALL_CDECL_OBJLAST); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("SInitInfo", "SArmorInfo armor", asOFFSET(SInitInfo, armor)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("SInitInfo", "SCategoryInfo category", asOFFSET(SInitInfo, category)); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("SInitInfo", "array<string>@ profile", asOFFSET(SInitInfo, profile)); ASSERT(r >= 0);
//	r = engine->EndConfigGroup(); ASSERT(r >= 0);

	folderName = profile;
	if (!script->Load(CScriptManager::initName.c_str(), folderName, CScriptManager::initName + ".as")) {
		return false;
	}
	asIScriptModule* mod = script->GetEngine()->GetModule(CScriptManager::initName.c_str());
	r = mod->SetDefaultNamespace("Init"); ASSERT(r >= 0);
	asIScriptFunction* init = script->GetFunc(mod, "SInitInfo AiInit()");

	if (init != nullptr) {
		asIScriptContext* ctx = script->PrepareContext(init);
		SInitInfo* result = script->Exec(ctx) ? (SInitInfo*)ctx->GetReturnObject() : nullptr;
		if (result != nullptr) {
			outArmor = result->armor;
			if (outArmor.airTypes.empty()) {
				outArmor.airTypes.push_back(0);  // default
			}
			if (outArmor.surfTypes.empty()) {
				outArmor.surfTypes.push_back(0);  // default
			}
			if (outArmor.waterTypes.empty()) {
				outArmor.waterTypes.push_back(0);  // default
			}

			Game* game = circuit->GetGame();
			circuit->category.air = game->GetCategoriesFlag(result->category.air.c_str());
			circuit->category.land = game->GetCategoriesFlag(result->category.land.c_str());
			circuit->category.water = game->GetCategoriesFlag(result->category.water.c_str());
			circuit->category.bad = game->GetCategoriesFlag(result->category.bad.c_str());
			circuit->category.good = game->GetCategoriesFlag(result->category.good.c_str());

			if (result->profile != nullptr) {
				for (unsigned j = 0; j < result->profile->GetSize(); ++j) {
					outCfgParts.push_back(*(std::string*)result->profile->At(j));
				}
			}
		}
		// NOTE: Init context shouldn't be used again, hence release;
		//       assuming it contains references to unused types.
		script->ReleaseContext(ctx);
	}

	mod->Discard();
	// NOTE: destroys "array<T>". "main" should be registered and loaded first,
	//       then "array<T>" will be in defaultGroup. But main-first is not a viable option.
	//       And re-creating CScriptManager is not worth the effort.
//	r = script->GetEngine()->RemoveConfigGroup(CScriptManager::initName.c_str()); ASSERT(r >= 0);
	return true;
}

void CInitScript::RegisterMgr()
{
	asIScriptEngine* engine = script->GetEngine();

	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	int r = engine->RegisterObjectType("CTerrainManager", 0, asOBJ_REF | asOBJ_NOHANDLE); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CTerrainManager aiTerrainMgr", terrainMgr); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("int AiTerrainWidth()", asFUNCTION(CTerrainManager::GetTerrainWidth), asCALL_CDECL); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("int AiTerrainHeight()", asFUNCTION(CTerrainManager::GetTerrainHeight), asCALL_CDECL); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("float AiTerrainDiagonal()", asFUNCTION(CTerrainManager::GetTerrainDiagonal), asCALL_CDECL); ASSERT(r >= 0);
	r = engine->RegisterGlobalFunction("AIFloat3 AITerrainCenter()", asFUNCTION(CTerrainManager::GetTerrainCenter), asCALL_CDECL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CTerrainManager", "bool IsWaterAVoid() const", asMETHOD(CTerrainManager, IsWaterAVoid), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CTerrainManager", "float GetLandPercent() const", asMETHOD(CTerrainManager, GetLandPercent), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CTerrainManager", "float SetAllyZoneRange(float)", asMETHOD(CTerrainManager, SetAllyZoneRange), asCALL_THISCALL); ASSERT(r >= 0);

	r = engine->RegisterObjectProperty("CSetupManager", "const CCircuitDef@ commChoice", asOFFSET(CSetupManager, commChoice)); ASSERT(r >= 0);

	CEnemyManager* enemyMgr = circuit->GetEnemyManager();
	r = engine->RegisterObjectType("CEnemyManager", 0, asOBJ_REF | asOBJ_NOHANDLE); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CEnemyManager aiEnemyMgr", enemyMgr); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyThreat(Type) const", asMETHODPR(CEnemyManager, GetEnemyThreat, (CCircuitDef::RoleT) const, float), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CEnemyManager", "const float mobileThreat", asOFFSET(CEnemyManager, mobileThreat)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyCost(Type) const", asMETHOD(CEnemyManager, GetEnemyCost), asCALL_THISCALL); ASSERT(r >= 0);
	// GetEnemyCost never forgets: a raider seen once still counts an hour later.
	// The Fresh variants count only what was seen within SetFreshSeconds().
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyCostFresh(Type) const", asMETHOD(CEnemyManager, GetEnemyCostFresh), asCALL_THISCALL); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CEnemyManager", "const float freshMobileThreat", asOFFSET(CEnemyManager, freshMobileThreat)); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "void SetFreshSeconds(float)", asMETHOD(CEnemyManager, SetFreshSeconds), asCALL_THISCALL); ASSERT(r >= 0);
	// Centroid of the enemy groups we can see. Noisy by nature -- raiders in our
	// own base pull it backwards -- so it suits a rally point, not a facing.
	r = engine->RegisterObjectMethod("CEnemyManager", "AIFloat3 GetEnemyPos() const", asFUNCTION(CEnemyManager_GetEnemyPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "AIFloat3 GetEnemyStructPos() const", asFUNCTION(CEnemyManager_GetEnemyStructPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyStructCost() const", asFUNCTION(CEnemyManager_GetEnemyStructCost), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyStructCostAt(const AIFloat3 &in, float) const", asFUNCTION(CEnemyManager_GetEnemyStructCostAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyGroupCount() const", asFUNCTION(CEnemyManager_GetEnemyGroupCount), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "AIFloat3 GetEnemyGroupPos(int) const", asFUNCTION(CEnemyManager_GetEnemyGroupPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyGroupCost(int) const", asFUNCTION(CEnemyManager_GetEnemyGroupCost), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyGroupRange(int) const", asFUNCTION(CEnemyManager_GetEnemyGroupRange), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyGroupVel(int) const", asFUNCTION(CEnemyManager_GetEnemyGroupVel), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "AIFloat3 GetEnemyGroupVelVec(int) const", asFUNCTION(CEnemyManager_GetEnemyGroupVelVec), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyGroupUnitCount(int) const", asFUNCTION(CEnemyManager_GetEnemyGroupUnitCount), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyGroupUnitDef(int, int) const", asFUNCTION(CEnemyManager_GetEnemyGroupUnitDef), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "bool GetEnemyGroupUnitSeen(int, int) const", asFUNCTION(CEnemyManager_GetEnemyGroupUnitSeen), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "AIFloat3 GetEnemyGroupUnitPos(int, int) const", asFUNCTION(CEnemyManager_GetEnemyGroupUnitPos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyUnitTotal() const", asFUNCTION(CEnemyManager_GetEnemyUnitTotal), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyUnitIdAt(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitIdAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyUnitLosAt(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitLosAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "float GetEnemyUnitShieldAt(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitShieldAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyUnitDefAt(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitDefAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "AIFloat3 GetEnemyUnitPosAt(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitPosAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "AIFloat3 GetEnemyUnitVelAt(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitVelAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyUnitSeenAt(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitSeenAt), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "array<float>@ GetEnemyUnitsSlice(int, int) const", asFUNCTION(CEnemyManager_GetEnemyUnitsSlice), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CEnemyManager", "int GetEnemyUnitLos(int) const", asFUNCTION(CEnemyManager_GetEnemyUnitLos), asCALL_CDECL_OBJFIRST); ASSERT(r >= 0);
	r = engine->RegisterObjectProperty("CEnemyManager", "float maxAAThreat", asOFFSET(CEnemyManager, maxAAThreat)); ASSERT(r >= 0);

	CThreatMap* thrMap = circuit->GetThreatMap();
	r = engine->RegisterObjectType("CThreatMap", 0, asOBJ_REF | asOBJ_NOHANDLE); ASSERT(r >= 0);
	r = engine->RegisterGlobalProperty("CThreatMap aiThreat", thrMap); ASSERT(r >= 0);
	r = engine->RegisterObjectMethod("CThreatMap", "void ApplyRange(CCircuitDef@)", asMETHOD(CThreatMap, ApplyRange), asCALL_THISCALL); ASSERT(r >= 0);
}

bool CInitScript::Init()
{
	if (!script->Load(CScriptManager::mainName.c_str(), folderName, CScriptManager::mainName + ".as")) {
		return false;
	}

	asIScriptModule* mod = script->GetEngine()->GetModule(CScriptManager::mainName.c_str());
	{
		// apex: every TUNE_X float constant is the default of apex_x, for C++ reads too
		std::unordered_map<std::string, float> defs;
		const asUINT n = mod->GetGlobalVarCount();
		for (asUINT i = 0; i < n; ++i) {
			const char* name = nullptr;
			const char* ns = nullptr;
			int typeId = 0;
			if ((mod->GetGlobalVar(i, &name, &ns, &typeId) < 0) || (name == nullptr)
				|| (typeId != asTYPEID_FLOAT) || (strncmp(name, "TUNE_", 5) != 0))
			{
				continue;
			}
			const float* v = static_cast<const float*>(mod->GetAddressOfGlobalVar(i));
			if (v == nullptr) {
				continue;
			}
			std::string key = std::string("apex_") + (name + 5);
			std::transform(key.begin(), key.end(), key.begin(), [](unsigned char c) { return std::tolower(c); });
			defs[key] = *v;
		}
		circuit->SetScriptDefaults(std::move(defs));
	}
	int r = mod->SetDefaultNamespace("Main"); ASSERT(r >= 0);
	mainInfo.update = script->GetFunc(mod, "void AiUpdate()");
	mainInfo.frame = mod->GetFunctionByDecl("void AiFrame()");   // optional: no "not found" line for older scripts
	mainInfo.luaMessage = script->GetFunc(mod, "void AiLuaMessage(const string& in)");
	mainInfo.receiveMessage = script->GetFunc(mod, "void AiMessage(const string& in, int)");
	mainInfo.unitFinished = script->GetFunc(mod, "void AiUnitFinished(CCircuitUnit@)");
	mainInfo.unitGiven = script->GetFunc(mod, "void AiUnitGiven(CCircuitUnit@)");
	mainInfo.unitDestroyed = script->GetFunc(mod, "void AiUnitDestroyed(CCircuitUnit@)");
	mainInfo.unitGivenAway = script->GetFunc(mod, "void AiUnitGivenAway(CCircuitUnit@)");
	mainInfo.unitDestroyedBy = script->GetFunc(mod, "void AiUnitDestroyedBy(CCircuitUnit@, CCircuitDef@)");
	mainInfo.enemyDestroyed = script->GetFunc(mod, "void AiEnemyDestroyed(CCircuitDef@, const AIFloat3& in, bool)");
	asIScriptFunction* main = script->GetFunc(mod, "void AiMain()");
	if (main == nullptr) {
		return false;
	}

	asIScriptContext* ctx = script->PrepareContext(main);
	script->Exec(ctx);
	script->ReturnContext(ctx);
	return true;
}

void CInitScript::Update()
{
	if (mainInfo.update == nullptr) {
		return;
	}
	// apex: the host runs every AI's script -- "it makes me lag" gets a number
	// before it gets an optimization. One line per game-minute per player.
	const auto t0 = std::chrono::steady_clock::now();
	asIScriptContext* ctx = script->PrepareContext(mainInfo.update);
	script->Exec(ctx);
	script->ReturnContext(ctx);
	const uint64_t us = std::chrono::duration_cast<std::chrono::microseconds>(
			std::chrono::steady_clock::now() - t0).count();
	perfUpdateUs += us;
	perfUpdateMaxUs = std::max(perfUpdateMaxUs, us);
	++perfUpdateCalls;
	const int frame = circuit->GetLastFrame();
	if (frame >= perfNextLog) {
		perfNextLog = frame + 1800;   // one game-minute at 30 fps
		circuit->LOG("apex: perf AiUpdate calls=%u totalMs=%.1f avgUs=%.0f maxMs=%.1f",
				perfUpdateCalls, perfUpdateUs / 1000.f,
				(perfUpdateCalls > 0) ? float(perfUpdateUs) / float(perfUpdateCalls) : 0.f,
				perfUpdateMaxUs / 1000.f);
		perfUpdateUs = 0;
		perfUpdateMaxUs = 0;
		perfUpdateCalls = 0;
	}
}

void CInitScript::Frame()
{
	if (mainInfo.frame == nullptr) {
		return;
	}
	const auto t0 = std::chrono::steady_clock::now();
	asIScriptContext* ctx = script->PrepareContext(mainInfo.frame);
	script->Exec(ctx);
	script->ReturnContext(ctx);
	const uint64_t us = std::chrono::duration_cast<std::chrono::microseconds>(
			std::chrono::steady_clock::now() - t0).count();
	perfUpdateUs += us;
	perfUpdateMaxUs = std::max(perfUpdateMaxUs, us);
}

void CInitScript::LuaMessage(const char* inData)
{
	if (mainInfo.luaMessage == nullptr) {
		return;
	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.luaMessage);
	std::string data(inData);
	ctx->SetArgAddress(0, &data);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

void CInitScript::UnitFinished(CCircuitUnit* unit)
{
	if (mainInfo.unitFinished == nullptr) {
		return;
	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.unitFinished);
	ctx->SetArgObject(0, unit);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

void CInitScript::UnitGiven(CCircuitUnit* unit)
{
	if (mainInfo.unitGiven == nullptr) {
		return;
	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.unitGiven);
	ctx->SetArgObject(0, unit);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

void CInitScript::UnitDestroyed(CCircuitUnit* unit)
{
	if (mainInfo.unitDestroyed == nullptr) {
		return;
	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.unitDestroyed);
	ctx->SetArgObject(0, unit);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

void CInitScript::UnitGivenAway(CCircuitUnit* unit)
{
	if (mainInfo.unitGivenAway == nullptr) {
		UnitDestroyed(unit);
		return;
	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.unitGivenAway);
	ctx->SetArgObject(0, unit);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

void CInitScript::UnitDestroyedBy(CCircuitUnit* unit, CCircuitDef* attackerDef)
{
	// attackerDef may be null: a shooter out of sight; the script names it from
	// the weapon that last hit the unit.
	if ((mainInfo.unitDestroyedBy == nullptr) || (unit == nullptr)) {
		return;
	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.unitDestroyedBy);
	ctx->SetArgObject(0, unit);
	ctx->SetArgObject(1, attackerDef);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

void CInitScript::EnemyDestroyed(CCircuitDef* edef, const springai::AIFloat3& pos, bool byUs)
{
	if ((mainInfo.enemyDestroyed == nullptr) || (edef == nullptr)) {
		return;
	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.enemyDestroyed);
	ctx->SetArgObject(0, edef);
	ctx->SetArgAddress(1, &const_cast<springai::AIFloat3&>(pos));
	ctx->SetArgByte(2, byUs ? 1 : 0);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

CMaskHandler::TypeMask CInitScript::AddRole(const std::string& name, int actAsRole)
{
	CMaskHandler::TypeMask result = circuit->GetGameAttribute()->GetRoleMasker().GetTypeMask(name);
	if (result.type < 0) {
		return result;
	}
	circuit->BindRole(result.type, actAsRole);
	return result;
}

void CInitScript::Log(const std::string& msg) const
{
	std::lock_guard<spring::mutex> mlock(mtx);
	circuit->LOG("%s", msg.c_str());
}

void CInitScript::AddPoint(const AIFloat3& pos, const std::string& msg) const
{
	circuit->GetDrawer()->AddPoint(pos, msg.c_str());
}

void CInitScript::DelPoint(const AIFloat3& pos) const
{
	circuit->GetDrawer()->DeletePointsAndLines(pos);
}

void CInitScript::Pause(bool enable, const std::string& msg) const
{
	circuit->GetGame()->SetPause(enable, msg.c_str());
}

int CInitScript::Dice(const CScriptArray* array) const
{
	float magnitude = 0.f;
	for (asUINT i = 0; i < array->GetSize(); ++i) {
		magnitude += *static_cast<const float*>(array->At(i));
	}
	float dice = (float)rand() / RAND_MAX * magnitude;
	for (asUINT i = 0; i < array->GetSize(); ++i) {
		dice -= *static_cast<const float*>(array->At(i));
		if (dice < 0.f) {
			return i;
		}
	}
	return -1;
}

void CInitScript::SendMessage(const std::string& msg, int toTeamId)
{
	// NOTE: Can access ai->script because of "friend class CInitScript;"
	if (toTeamId < 0) {
		for (CCircuitAI* ai : circuit->GetGameAttribute()->GetCircuits()) {
			if (ai->IsInitialized()
				&& (ai->GetTeamId() != circuit->GetTeamId())
				&& (ai->GetAllyTeamId() == circuit->GetAllyTeamId())
				&& ai->script->mainInfo.receiveMessage != nullptr)
			{
				int fromTeamId = circuit->GetTeamId();
				ai->GetScheduler()->RunJobAfter(CScheduler::GameJob([ai, msg, fromTeamId]() {
					ai->script->ReceiveMessage(msg, fromTeamId);
				}));
			}
		}
	} else {
		for (CCircuitAI* ai : circuit->GetGameAttribute()->GetCircuits()) {
			if (ai->IsInitialized()
				&& (ai->GetTeamId() == toTeamId)
				&& (ai->GetAllyTeamId() == circuit->GetAllyTeamId())
				&& ai->script->mainInfo.receiveMessage != nullptr)
			{
				int fromTeamId = circuit->GetTeamId();
				ai->GetScheduler()->RunJobAfter(CScheduler::GameJob([ai, msg, fromTeamId]() {
					ai->script->ReceiveMessage(msg, fromTeamId);
				}));
				return;
			}
		}
	}
}

void CInitScript::ReceiveMessage(const std::string& msg, int fromTeamId)
{
	// NOTE: Check done in CInitScript::SendMessage
//	if (mainInfo.receiveMessage == nullptr) {
//		return;
//	}
	asIScriptContext* ctx = script->PrepareContext(mainInfo.receiveMessage);
	ctx->SetArgAddress(0, &const_cast<std::string&>(msg));
	ctx->SetArgDWord(1, fromTeamId);
	script->Exec(ctx);
	script->ReturnContext(ctx);
}

void CInitScript::Run(asIScriptFunction* exec, CScriptDictionary* arg)
{
	// NOTE: If engines created in threads:
	// asPrepareMultithread, asUnprepareMultithread, asThreadCleanup, asGetThreadManager;
	// asAtomicInc, asAtomicDec, asAcquireExclusiveLock, asReleaseExclusiveLock, asAcquireSharedLock, asReleaseSharedLock;
	// ensure garbage collection behaviours are thread safe.
	if (exec == nullptr) {
		return;
	}
	asIScriptContext* ctx = script->RequestContext();  // in main thread to avoid mutexes
	takenContexts[ctx] = arg;
	circuit->GetScheduler()->RunParallelJob(CScheduler::WorkJob([this, ctx, exec, arg]() {
		int r = ctx->Prepare(exec); ASSERT(r >= 0);
		ctx->SetArgObject(0, arg);
		script->Exec(ctx);
		asIScriptFunction* finish = (asIScriptFunction*)ctx->GetReturnObject();
		if (finish != nullptr) {
			r = ctx->Prepare(finish); ASSERT(r >= 0);
			ctx->SetArgObject(0, arg);
		}
		return CScheduler::GameJob([this, ctx, finish, arg]() {
			takenContexts.erase(ctx);
			if (finish != nullptr) {
				script->Exec(ctx);
			}
			if (arg) {
				arg->Release();
			}
			script->ReturnContext(ctx);
		});
	}), "asExec");
}

} // namespace circuit
