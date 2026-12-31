/*
 * MilitaryManager.cpp
 *
 *  Created on: Sep 5, 2014
 *      Author: rlcevg
 */

#include "module/MilitaryManager.h"
#include "module/BuilderManager.h"
#include "module/EconomyManager.h"
#include "module/FactoryManager.h"
#include "map/InfluenceMap.h"
#include "map/ThreatMap.h"
#include "resource/MetalManager.h"
#include "scheduler/Scheduler.h"
#include "script/MilitaryScript.h"
#include "script/InitScript.h"
#include "setup/SetupManager.h"
#include "setup/DefenceData.h"
#include "task/UnitTask.h"
#include "task/NilTask.h"
#include "task/IdleTask.h"
#include "task/RetreatTask.h"
#include "task/builder/DefenceTask.h"
#include "task/fighter/FighterTask.h"
#include "task/fighter/RallyTask.h"
#include "task/fighter/GuardTask.h"
#include "task/fighter/DefendTask.h"
#include "task/fighter/ScoutTask.h"
#include "task/fighter/RaidTask.h"
#include "task/fighter/AttackTask.h"
#include "task/fighter/SquadTask.h"
#include "unit/enemy/EnemyManager.h"
#include "task/fighter/BombTask.h"
#include "task/fighter/ArtilleryTask.h"
#include "task/fighter/AntiAirTask.h"
#include "task/fighter/AntiHeavyTask.h"
#include "task/fighter/SupportTask.h"
#include "task/fighter/SiegeTask.h"
#include "task/static/SuperTask.h"
#include "terrain/TerrainManager.h"
#include "terrain/path/PathFinder.h"
#include "terrain/path/QueryPathMulti.h"
#include "unit/enemy/EnemyUnit.h"
#include "unit/CircuitWDef.h"
#include "Sim/Units/CommandAI/Command.h"  // CMD_INSERT, CMD_MOVE (DodgeUpdate)
#include <algorithm>
#include <map>
#include <string>
#include "CircuitAI.h"
#include "util/GameAttribute.h"
#include "util/Utils.h"
#include "util/Profiler.h"
#include "json/json.h"

#include "spring/SpringCallback.h"
#include "spring/SpringMap.h"

#include "AISCommands.h"
#include "Drawer.h"
#include "Log.h"

namespace circuit {

using namespace springai;
using namespace terrain;

CMilitaryManager::CMilitaryManager(CCircuitAI* circuit)
		: ITaskModule(circuit, new CMilitaryScript(circuit->GetScriptManager(), this))
		, defenceIdx(0)
		, defStand(-RgtVector)
		, defStandFrame(-1)
		, isEnemyFound(false)
		, armyCost(0.f)
		, bigGunDef(nullptr)
{
	circuit->GetScheduler()->RunOnInit(CScheduler::GameJob(&CMilitaryManager::Init, this));

	defence = circuit->GetAllyTeam()->GetDefenceData().get();

	fightTasks.resize(static_cast<IFighterTask::FT>(IFighterTask::FightType::_SIZE_));
}

CMilitaryManager::~CMilitaryManager()
{
}

#if CIRCUIT_TASK_REGISTRY
namespace {
// True when `task` is not the live task the unit holds (freed, or a recycled address), in which case the caller must
// avoid EVERY dereference of it -- the vtable fetch is the fault. The names come from what the registry recorded.
bool IsTaskStale(CCircuitAI* circuit, CCircuitUnit* unit, const IUnitTask* task,
		const char* at)
{
	if ((task == unit->GetTask()) && unit->IsTaskOwned()) {
		return false;
	}
	const IUnitTask::SLiveness live = IUnitTask::Probe(task);
	static int staleHits = 0;  // AI event path is single-threaded
	const int n = ++staleHits;
	if ((n <= 20) || (n % 100 == 0)) {
		const int frame = circuit->GetLastFrame();
		circuit->LOG("apex STALETASK: at=%s why=%s unit=%s id=%i taskFrame=%i frame=%i"
				" age=%i task=%p lastType=%s/%s known=%i hits=%i",
				at, live.live ? "recycled" : "freed", unit->GetCircuitDef()->GetDef()->GetName(), unit->GetId(),
				unit->GetTaskFrame(), frame, frame - unit->GetTaskFrame(),
				(const void*)task, IUnitTask::TypeName(live.type),
				(live.type == IUnitTask::Type::FIGHTER)
						? IFighterTask::FightTypeName(live.sub) : "-",
				int(live.known), n);
	}
	unit->ForgetTask();
	return true;
}
} // namespace
#endif

void CMilitaryManager::InitHandlers()
{
	/*
	 * Attacker handlers
	 */
	auto attackerCreatedHandler = [this](CCircuitUnit* unit, CCircuitUnit* builder) {
		if (unit->GetTask() == nullptr) {
			unit->SetManager(this);
			nilTask->AssignTo(unit);
			this->circuit->AddActionUnit(unit);
		}
	};
	auto attackerFinishedHandler = [this](CCircuitUnit* unit) {
		if (unit->GetTask() == nullptr) {
			unit->SetManager(this);
			this->circuit->AddActionUnit(unit);
		}
		nilTask->RemoveAssignee(unit);
		idleTask->AssignTo(unit);

		army.insert(unit);
		AddArmyCost(unit);

		TRY_UNIT(this->circuit, unit,
			if (unit->GetCircuitDef()->IsAbleToFly()) {
				if (unit->GetCircuitDef()->IsAttrNoStrafe()) {
					unit->CmdAirStrafe(0);
				}
				if (unit->GetCircuitDef()->IsRoleMine()) {
					unit->GetUnit()->SetIdleMode(1);
				}
			}
			if (unit->GetCircuitDef()->IsAttrStock()) {
				unit->GetUnit()->Stockpile(UNIT_COMMAND_OPTION_SHIFT_KEY | UNIT_COMMAND_OPTION_CONTROL_KEY);
				unit->CmdMiscPriority(2);
				stockpilers.insert(unit);
			}
		)

		UnitAdded(unit, UseAs::COMBAT);
	};
	auto attackerIdleHandler = [this](CCircuitUnit* unit) {
		// NOTE: Avoid instant task reassignment, though it may be not relevant for attackers
		if (this->circuit->GetLastFrame() > unit->GetTaskFrame()/* + FRAMES_PER_SEC*/) {
			IUnitTask* task = unit->GetTask();
#if CIRCUIT_TASK_REGISTRY
			if (IsTaskStale(this->circuit, unit, task, "idle")) {
				idleTask->AssignTo(unit);
				return;
			}
#endif
			task->OnUnitIdle(unit);
		}
	};
	auto attackerDamagedHandler = [this](CCircuitUnit* unit, CEnemyInfo* attacker) {
		IUnitTask* task = unit->GetTask();
#if CIRCUIT_TASK_REGISTRY
		if (IsTaskStale(this->circuit, unit, task, "damaged")) {
			idleTask->AssignTo(unit);
			return;
		}
#endif
		task->OnUnitDamaged(unit, attacker);
	};
	auto attackerDestroyedHandler = [this](CCircuitUnit* unit, CEnemyInfo* attacker) {
		IUnitTask* task = unit->GetTask();
#if CIRCUIT_TASK_REGISTRY
		if (IsTaskStale(this->circuit, unit, task, "destroyed")) {
			// Skip the two task calls and the NIL test -- all three read *task.
			// The accounting below still has to run: attackerCreatedHandler
			// already did AddArmyCost/army.insert for this unit, and the NIL
			// branch only fires when OnUnitDestroyed changed the task, which
			// cannot have happened when it was never called. Returning early
			// instead would leave army cost inflated for the rest of the game.
			DelArmyCost(unit);
			army.erase(unit);
			if (unit->GetCircuitDef()->IsAttrStock()) {
				stockpilers.erase(unit);
			}
			UnitRemoved(unit, UseAs::COMBAT);
			nilTask->AssignTo(unit);
			return;
		}
#endif
		task->OnUnitDestroyed(unit, attacker);  // can change task
		unit->GetTask()->RemoveAssignee(unit);  // Remove unit from IdleTask

		if (task->GetType() == IUnitTask::Type::NIL) {
			return;
		}

		DelArmyCost(unit);
		army.erase(unit);

		if (unit->GetCircuitDef()->IsAttrStock()) {
			stockpilers.erase(unit);
		}

		UnitRemoved(unit, UseAs::COMBAT);
	};

	/*
	 * Regular defence handlers: for units not in STOCK or SUPER but with FENCE attribute
	 */
	auto fenceFinishedHandler = [this](CCircuitUnit* unit) {
		fencePos[unit] = unit->GetPos(this->circuit->GetLastFrame());
		defStandFrame = -1;
		UnitAdded(unit, UseAs::FENCE);
	};
	auto fenceDestroyedHandler = [this](CCircuitUnit* unit, CEnemyInfo* attacker) {
		fencePos.erase(unit);
		defStandFrame = -1;
		UnitRemoved(unit, UseAs::FENCE);
	};

	/*
	 * Stockpile handlers: for units with STOCK attribute but not SUPER
	 */
	auto stockFinishedHandler = [this](CCircuitUnit* unit) {
		TRY_UNIT(this->circuit, unit,
			unit->GetUnit()->Stockpile(UNIT_COMMAND_OPTION_SHIFT_KEY | UNIT_COMMAND_OPTION_CONTROL_KEY);
			stockpilers.insert(unit);
		)

		UnitAdded(unit, UseAs::STOCK);
	};
	auto stockDestroyedHandler = [this](CCircuitUnit* unit, CEnemyInfo* attacker) {
		stockpilers.erase(unit);

		UnitRemoved(unit, UseAs::STOCK);
	};

	/*
	 * Superweapon handlers
	 */
	auto superCreatedHandler = [this](CCircuitUnit* unit, CCircuitUnit* builder) {
		if (unit->GetTask() == nullptr) {
			unit->SetManager(this);
			nilTask->AssignTo(unit);
			this->circuit->AddActionUnit(unit);
		}
	};
	auto superFinishedHandler = [this](CCircuitUnit* unit) {
		if (unit->GetTask() == nullptr) {
			unit->SetManager(this);
			this->circuit->AddActionUnit(unit);
		}
		nilTask->RemoveAssignee(unit);
		idleTask->AssignTo(unit);

		TRY_UNIT(this->circuit, unit,
			unit->GetUnit()->SetTrajectory(1);
			if (unit->GetCircuitDef()->IsAttrStock()) {
				unit->GetUnit()->Stockpile(UNIT_COMMAND_OPTION_SHIFT_KEY | UNIT_COMMAND_OPTION_CONTROL_KEY);
				unit->CmdMiscPriority(2);
				stockpilers.insert(unit);
			}
		)

		UnitAdded(unit, UseAs::SUPER);
	};
	auto superDestroyedHandler = [this](CCircuitUnit* unit, CEnemyInfo* attacker) {
		IUnitTask* task = unit->GetTask();
		task->OnUnitDestroyed(unit, attacker);  // can change task
		unit->GetTask()->RemoveAssignee(unit);  // Remove unit from IdleTask

		if (unit->GetCircuitDef()->IsAttrStock()) {
			stockpilers.erase(unit);
		}

		UnitRemoved(unit, UseAs::SUPER);
	};

	/*
	 * Defend buildings handler
	 */
//	auto structDamagedHandler = [this](CCircuitUnit* unit, CEnemyInfo* attacker) {
//		const std::set<IFighterTask*>& tasks = GetTasks(IFighterTask::FightType::DEFEND);
//		if (tasks.empty()) {
//			return;
//		}
//		int frame = this->circuit->GetLastFrame();
//		const AIFloat3& pos = unit->GetPos(frame);
//		CTerrainManager* terrainMgr = this->circuit->GetTerrainManager();
//		CDefendTask* defendTask = nullptr;
//		float minSqDist = std::numeric_limits<float>::max();
//		for (IFighterTask* task : tasks) {
//			CDefendTask* dt = static_cast<CDefendTask*>(task);
//			const float sqDist = pos.SqDistance2D(dt->GetPosition());
//			if ((minSqDist <= sqDist) || !terrainMgr->CanMoveToPos(dt->GetLeader()->GetArea(), pos)) {
//				continue;
//			}
//			if ((dt->GetTarget() == nullptr) ||
//				(dt->GetTarget()->GetPos().SqDistance2D(dt->GetLeader()->GetPos(frame)) > sqDist))
//			{
//				minSqDist = sqDist;
//				defendTask = dt;
//			}
//		}
//		if (defendTask != nullptr) {
//			defendTask->SetPosition(pos);
//			defendTask->SetWantedTarget(attacker);
//		}
//	};

	// NOTE: IsRole used below
	ReadConfig();

	const Json::Value& root = circuit->GetSetupManager()->GetConfig();
	const Json::Value& retreat = root["retreat"]["fighter"];
	const float minRet = retreat.get((unsigned)0, 0.5f).asFloat();
	const float maxRet = retreat.get((unsigned)1, 0.5f).asFloat();
	const float fighterRet = (float)rand() / RAND_MAX * (maxRet - minRet) + minRet;
	const float retMod = retreat.get((unsigned)2, 1.0f).asFloat();
	const float commMod = root["quota"]["thr_mod"].get("comm", 1.f).asFloat();
	std::vector<CCircuitDef*> builders;

	for (CCircuitDef& cdef : circuit->GetCircuitDefs()) {
		if (cdef.IsBuilder()) {
			builders.push_back(&cdef);
		}

		CCircuitDef::Id unitDefId = cdef.GetId();
		if (cdef.IsRoleComm()) {
			cdef.ModDefThreat(commMod);
			for (CCircuitDef::RoleT role = 0; role < CMaskHandler::GetMaxMasks(); ++role) {
				cdef.ModThreatMod(role, commMod);
			}
			// commMod undoes the D-gun in a commander's numbers; the air threat never held it
			if (commMod > 0.f) {
				cdef.ModAirThreat(1.f / commMod);
			}
			cdef.ModPower(commMod);
		}
		if (cdef.GetDef()->IsBuilder() && (cdef.IsBuilder() || cdef.IsAbleToResurrect())) {
//			damagedHandler[unitDefId] = structDamagedHandler;
			continue;
		}
		const std::map<std::string, std::string>& customParams = cdef.GetDef()->GetCustomParams();
		auto it = customParams.find("is_drone");
		if ((it != customParams.end()) && (utils::string_to_int(it->second) == 1)) {
			continue;
		}
		if (cdef.IsMobile()) {
			createdHandler[unitDefId] = attackerCreatedHandler;
			finishedHandler[unitDefId] = attackerFinishedHandler;
			idleHandler[unitDefId] = attackerIdleHandler;
			damagedHandler[unitDefId] = attackerDamagedHandler;
			destroyedHandler[unitDefId] = attackerDestroyedHandler;

			cdef.SetRetreat((cdef.GetRetreat() < 0.f) ? fighterRet : cdef.GetRetreat() * retMod);
		} else {
//			damagedHandler[unitDefId] = structDamagedHandler;
			// apex: a launcher whose stockpiled shot spawns units (the Pawn Launcher) is aimed like a super weapon;
			// the plain stockpile handler only stockpiled, and nothing chose a target for it.
			if (cdef.IsRoleSuper() || cdef.IsStockSpawner()) {
				// apex: the Juno's warhead does 1 damage, so it is no attacker, but it
				// is a launcher all the same
				if (cdef.IsAttacker() || cdef.IsAttrStock()) {
					createdHandler[unitDefId] = superCreatedHandler;
					finishedHandler[unitDefId] = superFinishedHandler;
					destroyedHandler[unitDefId] = superDestroyedHandler;
				}
			} else if (cdef.IsAttrStock()) {
				finishedHandler[unitDefId] = stockFinishedHandler;
				destroyedHandler[unitDefId] = stockDestroyedHandler;
			} else if (cdef.IsAttrFence()) {
				finishedHandler[unitDefId] = fenceFinishedHandler;
				destroyedHandler[unitDefId] = fenceDestroyedHandler;
			}
			if (cdef.GetDef()->GetRadarRadius() > 1.f) {
				radarDefs.AddDef(&cdef);
				cdef.SetIsRadar(true);
			}
			if (cdef.GetDef()->GetJammerRadius() > 1.f) {
				cdef.SetIsJammer(true);
			}
			if (cdef.GetDef()->GetSonarRadius() > 1.f) {
				sonarDefs.AddDef(&cdef);
				cdef.SetIsSonar(true);
			}
		}
	}

	InitEconomyScores(std::move(builders));
}

void CMilitaryManager::ReadConfig()
{
	const Json::Value& root = circuit->GetSetupManager()->GetConfig();
	const std::string& cfgName = circuit->GetSetupManager()->GetConfigName();
	CCircuitDef::RoleName& roleNames = CCircuitDef::GetRoleNames();

	const Json::Value& responses = root["response"];
	const float reImpMod = responses.get("_importance_mod_", 1.f).asFloat();
	const float teamSize = circuit->GetAllyTeam()->GetSize();
	roleInfos.resize(roleNames.size(), {.0f});
	for (const auto& pair : roleNames) {
		SRoleInfo& info = roleInfos[pair.second.type];
		const Json::Value& response = responses[pair.first];

		if (response.isNull()) {
			info.maxPerc = 1.0f;
			info.factor  = teamSize;
			continue;
		}

		info.maxPerc = response.get("max_percent", 1.0f).asFloat();
		const float step = response.get("eps_step", 1.0f).asFloat();
		info.factor  = (teamSize - 1.0f) * step + 1.0f;

		const Json::Value& vs = response["vs"];
		const Json::Value& ratio = response["ratio"];
		const Json::Value& importance = response["importance"];
		for (unsigned i = 0; i < vs.size(); ++i) {
			const std::string& roleName = vs[i].asString();
			auto it = roleNames.find(roleName);
			if (it == roleNames.end()) {
				circuit->LOG("CONFIG %s: response %s vs unknown role '%s'", cfgName.c_str(), pair.first.c_str(), roleName.c_str());
				continue;
			}
			float rat = ratio.get(i, 1.0f).asFloat();
			float imp = importance.get(i, 1.0f).asFloat() * reImpMod;
			info.vs.push_back(SRoleInfo::SVsInfo(it->second.type, rat, imp));
		}
	}

	const Json::Value& quotas = root["quota"];
	maxScouts = quotas.get("scout", 3).asUInt();
	const Json::Value& qraid = quotas["raid"];
	raid.min = qraid.get((unsigned)0, 3.f).asFloat();
	raid.avg = qraid.get((unsigned)1, 5.f).asFloat();
	minAttackers = quotas.get("attack", 8.f).asFloat();
	const Json::Value& qthrMod = quotas["thr_mod"];
	const Json::Value& qthrAtk = qthrMod["attack"];
	attackMod.min = qthrAtk.get((unsigned)0, 1.f).asFloat();
	attackMod.len = qthrAtk.get((unsigned)1, 1.f).asFloat() - attackMod.min;
	const Json::Value& qthrDef = qthrMod["defence"];
	defenceMod.min = qthrDef.get((unsigned)0, 1.f).asFloat();
	defenceMod.len = qthrDef.get((unsigned)1, 1.f).asFloat() - defenceMod.min;

	const Json::Value& adaptive_threat_range = root["adaptive_threat_range"];
	threatRangeScaling.enemyCountPerEnemyTeamToStartScaling = adaptive_threat_range.get("enemy_count_per_team_to_start_scaling", 50).asInt();
	threatRangeScaling.enemyCountPerEnemyTeamToEndScaling = adaptive_threat_range.get("enemy_count_per_team_to_end_scaling", 300).asInt();
	threatRangeScaling.endScaleValue = adaptive_threat_range.get("end_scale_value", -1.0f).asFloat();

	const Json::Value& porc = root["porcupine"];
	preventCount = porc.get("prevent", 1).asUInt();
	const Json::Value& amount = porc["amount"];
	const Json::Value& amOff = amount["offset"];
	const Json::Value& amFac = amount["factor"];
	const Json::Value& amMap = amount["map"];
	const float minOffset = amOff.get((unsigned)0, -0.2f).asFloat();
	const float maxOffset = amOff.get((unsigned)1, 0.2f).asFloat();
	const float offset = (float)rand() / RAND_MAX * (maxOffset - minOffset) + minOffset;
	const float minFactor = amFac.get((unsigned)0, 2.0f).asFloat();
	const float maxFactor = amFac.get((unsigned)1, 1.0f).asFloat();
	const float minMap = amMap.get((unsigned)0, 8.0f).asFloat();
	const float maxMap = amMap.get((unsigned)1, 24.0f).asFloat();
	const float mapSize = (circuit->GetMap()->GetWidth() / 64) * (circuit->GetMap()->GetHeight() / 64);
	amountFactor = (maxFactor - minFactor) / (SQUARE(maxMap) - SQUARE(minMap)) * (mapSize - SQUARE(minMap)) + minFactor + offset;
//	amountFactor = std::max(amountFactor, 0.f);

	CMaskHandler& sideMasker = circuit->GetGameAttribute()->GetSideMasker();
	sideInfos.resize(sideMasker.GetMasks().size());
	for (const auto& kv : sideMasker.GetMasks()) {
		SSideInfo& sideInfo = sideInfos[kv.second.type];
		const Json::Value& defs = porc["unit"][kv.first];
		std::vector<CCircuitDef*> defenderDefs;
		defenderDefs.reserve(defs.size());
		for (const Json::Value& def : defs) {
			CCircuitDef* cdef = circuit->GetCircuitDef(def.asCString());
			if (cdef == nullptr) {
				circuit->LOG("CONFIG %s: has unknown UnitDef '%s'", cfgName.c_str(), def.asCString());
			} else {
				cdef->AddAttribute(ATTR_TYPE(FENCE));
				defenderDefs.push_back(cdef);
			}
		}
		const Json::Value& land = porc["land"];
		sideInfo.landDefenders.reserve(land.size());
		for (const Json::Value& idx : land) {
			unsigned index = idx.asUInt();
			if (index < defenderDefs.size()) {
				sideInfo.landDefenders.push_back(defenderDefs[index]);
			}
		}
		const Json::Value& watr = porc["water"];
		sideInfo.waterDefenders.reserve(watr.size());
		for (const Json::Value& idx : watr) {
			unsigned index = idx.asUInt();
			if (index < defenderDefs.size()) {
				sideInfo.waterDefenders.push_back(defenderDefs[index]);
			}
		}

		const Json::Value& base = porc["base"];
		sideInfo.baseDefence.reserve(base.size());
		for (const Json::Value& pair : base) {
			unsigned index = pair.get((unsigned)0, -1).asUInt();
			if (index >= defenderDefs.size()) {
				continue;
			}
			int frame = pair.get((unsigned)1, 0).asInt() * FRAMES_PER_SEC;
			sideInfo.baseDefence.emplace_back(defenderDefs[index], frame);
		}
		auto compare = [](const std::pair<CCircuitDef*, int>& d1, const std::pair<CCircuitDef*, int>& d2) {
			return d1.second > d2.second;
		};
		std::sort(sideInfo.baseDefence.begin(), sideInfo.baseDefence.end(), compare);

		const Json::Value& super = porc["superweapon"];
		const Json::Value& items = super["unit"][kv.first];
		const Json::Value& probs = super["weight"];
		sideInfo.superInfos.reserve(items.size());
		for (unsigned i = 0; i < items.size(); ++i) {
			CCircuitDef* cdef = circuit->GetCircuitDef(items[i].asCString());
			if (cdef == nullptr) {
				circuit->LOG("CONFIG %s: has unknown UnitDef '%s'", cfgName.c_str(), items[i].asCString());
				continue;
			}
			cdef->SetMainRole(ROLE_TYPE(SUPER));  // override mainRole
			cdef->AddEnemyRole(ROLE_TYPE(SUPER));
			cdef->AddRole(ROLE_TYPE(SUPER));
			const float weight = probs.get(i, 1.f).asFloat();
			sideInfo.superInfos.emplace_back(cdef, weight);
		}

		const Json::Value& walls = porc["wall"][kv.first];
		sideInfo.wallDefs.reserve(walls.size());
		for (unsigned i = 0; i < walls.size(); ++i) {
			CCircuitDef* cdef = circuit->GetCircuitDef(walls[i].asCString());
			if (cdef == nullptr) {
				circuit->LOG("CONFIG %s: has unknown UnitDef '%s'", cfgName.c_str(), walls[i].asCString());
				continue;
			}
			sideInfo.wallDefs.push_back(cdef);
		}
		const Json::Value& chokes = porc["choke"][kv.first];
		sideInfo.chokeDefs.reserve(chokes.size());
		for (unsigned i = 0; i < chokes.size(); ++i) {
			CCircuitDef* cdef = circuit->GetCircuitDef(chokes[i].asCString());
			if (cdef == nullptr) {
				circuit->LOG("CONFIG %s: has unknown UnitDef '%s'", cfgName.c_str(), chokes[i].asCString());
				continue;
			}
			sideInfo.chokeDefs.push_back(cdef);
		}

		const std::string& defName = porc["default"].get(kv.first, "").asString();
		sideInfo.defaultPorc = circuit->GetCircuitDef(defName.c_str());
		if (sideInfo.defaultPorc == nullptr) {
			sideInfo.defaultPorc = circuit->GetEconomyManager()->GetSideInfos()[kv.second.type].defaultDef;
		}
	}
}

void CMilitaryManager::InitEconomyScores(const std::vector<CCircuitDef*>&& builders)
{
	auto scoreFunc = [](CCircuitDef* cdef, const SSensorExt& data) {
		return M_PI * SQUARE(data.radius) / cdef->GetCostM();  // area / cost
//		return data.radius - cdef->GetCostM() * 0.1f;  // absolutely no physical meaning
	};
	radarDefs.Init(builders, [scoreFunc](CCircuitDef* cdef, SSensorExt& data) {
		data.radius = cdef->GetDef()->GetRadarRadius();
		return scoreFunc(cdef, data);
	});
	sonarDefs.Init(builders, [scoreFunc](CCircuitDef* cdef, SSensorExt& data) {
		data.radius = cdef->GetDef()->GetSonarRadius();
		return scoreFunc(cdef, data);
	});
}

void CMilitaryManager::Init()
{
	CMetalManager* metalMgr = circuit->GetMetalManager();
	const CMetalData::Clusters& clusters = metalMgr->GetClusters();

	scoutPoints.resize(clusters.size(), SScoutPoint{0, 0, 0, 0, nullptr});

	CSetupManager::StartFunc subinit = [this, &clusters](const AIFloat3& pos) {
		std::vector<int> sortedIdxs;
		sortedIdxs.reserve(scoutPoints.size());
		for (unsigned int i = 0; i < scoutPoints.size(); ++i) {
			sortedIdxs.push_back(i);
		}
		std::sort(sortedIdxs.begin(), sortedIdxs.end(), [&pos, &clusters](int a, int b) {
			return pos.SqDistance2D(clusters[a].position) > pos.SqDistance2D(clusters[b].position);
		});
		for (unsigned int i = 0; i < scoutPoints.size(); ++i) {
			scoutPoints[sortedIdxs[i]].scouted = i;  // enforce scouting distant areas first
		}

		DiceBigGun();

		CScheduler* scheduler = circuit->GetScheduler().get();
		const int interval = 4;
		const int offset = circuit->GetSkirmishAIId() % interval;
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::UpdateIdle, this), 1, offset + 0, "milIdle");  // apex: per frame; CIdleTask slices for it
		// apex: squads re-plan every second in contact, every two out of it
		// (TaskModule lodQuiet); firing and damage retreats are engine reflexes.
		updateRate = 30;
		lodQuiet = !circuit->IsStockArmy();
		stockRate = circuit->IsStockArmy();
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::Update, this), 1/*interval / 2*/, offset + 1, "milUpd");
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::UpdateDefenceTasks, this), FRAMES_PER_SEC * 5, offset + 2, "milDef");
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::UpdateCommShipCloak, this), FRAMES_PER_SEC, offset + 3, "comShip");
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::UpdateCommHoldFire, this), FRAMES_PER_SEC, offset + 5, "comHold");
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::LogBirthStat, this), FRAMES_PER_SEC * 60, offset + 6, "birthStat");
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::JoinStatTick, this), FRAMES_PER_SEC, offset + 7, "joinWin");
		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::DodgeUpdate, this), 6, offset + 9, "dodge");

		scheduler->RunJobEvery(CScheduler::GameJob(&CMilitaryManager::Watchdog, this),
								FRAMES_PER_SEC * 60,
								circuit->GetSkirmishAIId() * WATCHDOG_COUNT + 12, "wdog");
	};

	circuit->GetSetupManager()->ExecOnFindStart(subinit);
}

int CMilitaryManager::UnitCreated(CCircuitUnit* unit, CCircuitUnit* builder)
{
	auto search = createdHandler.find(unit->GetCircuitDef()->GetId());
	if (search != createdHandler.end()) {
		search->second(unit, builder);
	}

	return 0; //signaling: OK
}

int CMilitaryManager::UnitFinished(CCircuitUnit* unit)
{
	auto search = finishedHandler.find(unit->GetCircuitDef()->GetId());
	if (search != finishedHandler.end()) {
		search->second(unit);
	}

	return 0; //signaling: OK
}

int CMilitaryManager::UnitIdle(CCircuitUnit* unit)
{
	auto search = idleHandler.find(unit->GetCircuitDef()->GetId());
	if (search != idleHandler.end()) {
		search->second(unit);
	}

	return 0; //signaling: OK
}

int CMilitaryManager::UnitDamaged(CCircuitUnit* unit, CEnemyInfo* attacker)
{
	auto search = damagedHandler.find(unit->GetCircuitDef()->GetId());
	if (search != damagedHandler.end()) {
		search->second(unit, attacker);
	}

	return 0; //signaling: OK
}

int CMilitaryManager::UnitDestroyed(CCircuitUnit* unit, CEnemyInfo* attacker)
{
	if (unit->GetCircuitDef()->IsAttrFence()) {
		UnmarkPorc(unit);
	}

	auto itgt = guardTasks.find(unit);
	if (itgt != guardTasks.end()) {
		// Drop the entry BEFORE aborting: the abort path re-enters DequeueTask,
		// and leaving the mapping live across that gave a second route to the
		// same dangling pointer.
		CFGuardTask* guard = itgt->second;
		guardTasks.erase(itgt);
		AbortTask(guard);
	}

	auto search = destroyedHandler.find(unit->GetCircuitDef()->GetId());
	if (search != destroyedHandler.end()) {
		search->second(unit, attacker);
	}

	return 0; //signaling: OK
}

IFighterTask* CMilitaryManager::BestSquadToJoin(IFighterTask::FightType type, CCircuitUnit* unit, const IUnitTask* self) const
{
	IFighterTask* best = nullptr;
	for (IUnitTask* task : updateTasks) {
		if ((task == self) || task->IsDead() || (task->GetType() != IUnitTask::Type::FIGHTER)) {
			continue;
		}
		IFighterTask* t = static_cast<IFighterTask*>(task);
		if (t->GetFightType() != type) {
			continue;
		}
		ISquadTask* sq = dynamic_cast<ISquadTask*>(t);
		if ((sq == nullptr) || (sq->GetLeader() == nullptr) || t->GetAssignees().empty()
			|| !t->JoinOpen(unit) || t->OtherSide(unit) || !t->CanAssignTo(unit))
		{
			continue;
		}
		if ((best == nullptr) || (t->GetAttackPower() > best->GetAttackPower())) {
			best = t;
		}
	}
	return best;
}

void CMilitaryManager::NoteJoin(IFighterTask::FightType ft, JoinEv e, int n)
{
	const int k = static_cast<int>(ft);
	if ((k >= 0) && (k < static_cast<int>(IFighterTask::FightType::_SIZE_))) {
		joinStat[k][e] += n;
	}
}

void CMilitaryManager::NoteJoinRefused(IUnitTask* task)
{
	if (task->GetType() == IUnitTask::Type::FIGHTER) {
		NoteJoin(static_cast<IFighterTask*>(task)->GetFightType(), JW_REFUSED);
	}
}

// A ground unit refused by a launched squad forms the next one at home; a flier stays held for the next wing.
IUnitTask* CMilitaryManager::JoinFallback(CCircuitUnit* unit)
{
	if (unit->GetCircuitDef()->IsAbleToFly()) {
		return nullptr;
	}
	return DefaultMakeTask(unit);
}

void CMilitaryManager::SetFocus(const AIFloat3& pos, float radius, float teamPower, bool go, int until)
{
	const int frame = circuit->GetLastFrame();
	if (go && (!focusGo || (frame >= focusUntil) || (pos.SqDistance2D(focusPos) > SQUARE(radius)))) {
		focusGoFrame = frame;
	}
	focusPos = pos;
	focusR = radius;
	focusPow = teamPower;
	focusGo = go;
	focusUntil = until;
}

bool CMilitaryManager::InFocusPush(const IFighterTask* t) const
{
	if (!focusGo || !joinGate) {
		return true;
	}
	const int c = t->GetJoinCommitFrame();
	return (c >= 0) && (c <= focusGoFrame);
}

void CMilitaryManager::JoinStatTick()
{
	joinGate = circuit->GetTunable("apex_gather", 0.f) > 0.f;
	ownJoinGate = circuit->GetOwnTunable("apex_gather", 0.f) > 0.f;
	const int frame = circuit->GetLastFrame();
	if (frame < joinLogAt) {
		return;
	}
	joinLogAt = frame + FRAMES_PER_SEC * 60;
	constexpr int nk = static_cast<int>(IFighterTask::FightType::_SIZE_);
	int closed[nk] = {}, open[nk] = {};
	for (IUnitTask* task : updateTasks) {
		if (task->IsDead() || (task->GetType() != IUnitTask::Type::FIGHTER)) {
			continue;
		}
		IFighterTask* t = static_cast<IFighterTask*>(task);
		const int k = static_cast<int>(t->GetFightType());
		if ((k >= 0) && (k < nk)) {
			++(t->IsJoinCommitted() ? closed[k] : open[k]);
		}
	}
	std::string ln;
	char buf[128];
	int lateAll = 0;
	for (int k = 0; k < nk; ++k) {
		const int* s = joinStat[k];
		if ((s[JW_COMMIT] + s[JW_REOPEN] + s[JW_REFUSED] + s[JW_LATE] + s[JW_ADMIT] + closed[k]) == 0) {
			continue;
		}
		lateAll += s[JW_LATE];
		snprintf(buf, sizeof(buf), " %s=commit:%i,reopen:%i,refused:%i,late:%i,admit:%i,closed:%i,open:%i",
				IFighterTask::FightTypeName(k), s[JW_COMMIT], s[JW_REOPEN], s[JW_REFUSED], s[JW_LATE], s[JW_ADMIT],
				closed[k], open[k]);
		ln += buf;
	}
	circuit->LOG("apex: joinwin-stat t=%i gate=%i late=%i%s", circuit->GetTeamId(), joinGate ? 1 : 0, lateAll, ln.c_str());
}

IFighterTask* CMilitaryManager::Enqueue(const TaskF::SFightTask& ti)
{
	IFighterTask* task;

	switch (ti.type) {
		default:
		case IFighterTask::FightType::RALLY: {
//			CEconomyManager* economyMgr = circuit->GetEconomyManager();
//			float power = economyMgr->GetAvgMetalIncome() * economyMgr->GetEcoFactor() * 32.0f;
			task = new CRallyTask(this, /*power*/1);  // TODO: pass enemy's threat
		} break;
		case IFighterTask::FightType::GUARD: {
			auto it = guardTasks.find(ti.vip);
			if (it != guardTasks.end()) {
				return it->second;
			}
			task = new CFGuardTask(this, ti.vip, 1.0f);
		} break;
		case IFighterTask::FightType::DEFEND: {
			// The massing pool waits at this position and CDefendTask::Start sends
			// every new assignee to it. At the base centre that is the whole army
			// standing behind its own buildings; on the tower line it is the army
			// standing with them.
			AIFloat3 pos = circuit->IsStockArmy() ? -RgtVector : GetDefenceStand();
			if (!utils::is_valid(pos)) {
				pos = circuit->GetSetupManager()->GetBasePos();
			}
			if (ti.check == IFighterTask::FightType::_SIZE_) {
				const float mod = (float)rand() / RAND_MAX * defenceMod.len + defenceMod.min;
				task = new CDefendTask(this, pos, ti.promote, ti.promote, ti.power, 1.0f / mod);
			} else {
				task = new CDefendTask(this, pos, ti.check, ti.promote, ti.power, 1.0f);
			}
		} break;
		case IFighterTask::FightType::SCOUT: {
			const float mod = (float)rand() / RAND_MAX * attackMod.len + attackMod.min;
			task = new CScoutTask(this, 0.75f / mod);
		} break;
		case IFighterTask::FightType::RAID: {
			const float mod = (float)rand() / RAND_MAX * attackMod.len + attackMod.min;
			task = new CRaidTask(this, raid.avg, 0.75f / mod);
		} break;
		case IFighterTask::FightType::ATTACK: {
			const float mod = (float)rand() / RAND_MAX * attackMod.len + attackMod.min;
			task = new CAttackTask(this, minAttackers, 0.8f / mod);
		} break;
		case IFighterTask::FightType::BOMB: {
			const float mod = (float)rand() / RAND_MAX * attackMod.len + attackMod.min;
			task = new CBombTask(this, 2.0f / mod);
		} break;
		case IFighterTask::FightType::ARTY: {
			task = new CArtilleryTask(this);
		} break;
		case IFighterTask::FightType::AA: {
			const float mod = (float)rand() / RAND_MAX * attackMod.len + attackMod.min;
			task = new CAntiAirTask(this, 1.0f / mod);
		} break;
		case IFighterTask::FightType::AH: {
			const float mod = (float)rand() / RAND_MAX * attackMod.len + attackMod.min;
			task = new CAntiHeavyTask(this, 2.0f / mod);
		} break;
		case IFighterTask::FightType::SUPPORT: {
			task = new CSupportTask(this);
		} break;
		case IFighterTask::FightType::SUPER: {
			task = new CSuperTask(this);
		} break;
		case IFighterTask::FightType::SIEGE: {
			task = new CSiegeTask(this);
		} break;
	}

	fightTasks[static_cast<IFighterTask::FT>(ti.type)].insert(task);
	PushUpdate(task);
	TaskAdded(task);
	return task;
}

// apex: see the header for why this lives on the manager rather than the task.
// SUPER_MEMORY is a little over one Armageddon reload (120s stockpile), long
// enough that a second silo picks a different target rather than confirming the
// first one's answer.
#define SUPER_MEMORY	(FRAMES_PER_SEC * 150)

void CMilitaryManager::NoteSuperTarget(const AIFloat3& pos, int frame)
{
	for (SSuperShot& shot : superShots) {
		if (shot.frame + SUPER_MEMORY <= frame) {
			shot.pos = pos;
			shot.frame = frame;
			return;
		}
	}
	superShots.push_back(SSuperShot{pos, frame});
}

bool CMilitaryManager::HasRecentShot(const AIFloat3& pos, float sqRadius, int frame) const
{
	for (const SSuperShot& shot : superShots) {
		if ((shot.frame + SUPER_MEMORY > frame) && (shot.pos.SqDistance2D(pos) < sqRadius)) {
			return true;
		}
	}
	return false;
}

// apex: an ally's shot counts as ours (apexearth 2026-09-30: both seats' Junos
// kept landing on one spot).
bool CMilitaryManager::IsRecentSuperTarget(const AIFloat3& pos, float sqRadius, int frame) const
{
	for (CCircuitAI* ai : circuit->GetGameAttribute()->GetCircuits()) {
		if (ai->IsInitialized() && (ai->GetAllyTeamId() == circuit->GetAllyTeamId())
			&& ai->GetMilitaryManager()->HasRecentShot(pos, sqRadius, frame))
		{
			return true;
		}
	}
	return false;
}

CRetreatTask* CMilitaryManager::EnqueueRetreat()
{
	CRetreatTask* task = new CRetreatTask(this);
	PushUpdate(task);
	TaskAdded(task);
	return task;
}

void CMilitaryManager::DequeueTask(IUnitTask* task, bool done)
{
	switch (task->GetType()) {
		case IUnitTask::Type::FIGHTER: {
			IFighterTask* taskF = static_cast<IFighterTask*>(task);
			fightTasks[static_cast<IFighterTask::FT>(taskF->GetFightType())].erase(taskF);
			if (taskF->GetFightType() == IFighterTask::FightType::GUARD) {
				// Erase by VALUE, not by a unit lookup. GetTeamUnit() returns
				// nullptr once the VIP has been unregistered, so erase(nullptr)
				// removed nothing and left an entry keyed by a freed
				// CCircuitUnit*. When the allocator reused that address for a
				// new unit, UnitDestroyed's guardTasks.find(unit) hit the stale
				// entry and called AbortTask on an already-deleted task --
				// task->Dead() then dispatched through a garbage vtable.
				for (auto it = guardTasks.begin(); it != guardTasks.end(); ) {
					it = (it->second == taskF) ? guardTasks.erase(it) : std::next(it);
				}
			}
		} break;
		default: break;
	}
	ITaskModule::DequeueTask(task, done);
}

void CMilitaryManager::MakeDefence(const AIFloat3& pos)
{
	int index = circuit->GetMetalManager()->FindNearestCluster(pos);
	if (index >= 0) {
		MakeDefence(index, pos);
	}
}

void CMilitaryManager::MakeDefence(int cluster)
{
	MakeDefence(cluster, circuit->GetMetalManager()->GetClusters()[cluster].position);
}

void CMilitaryManager::MakeDefence(int cluster, const AIFloat3& pos)
{
	static_cast<CMilitaryScript*>(script)->MakeDefence(cluster, pos);  // DefaultMakeDefence
}

void CMilitaryManager::NoteSpotWanted(const AIFloat3& pos, int frame)
{
	for (auto& s : spotWanted) {
		if (s.first.SqDistance2D(pos) < SQUARE(500.f)) {
			s.second = frame;
			return;
		}
	}
	if (spotWanted.size() < 16) {
		spotWanted.push_back(std::make_pair(pos, frame));
	}
}

int CMilitaryManager::GetSpotWantedCount()
{
	const int frame = circuit->GetLastFrame();
	spotWanted.erase(std::remove_if(spotWanted.begin(), spotWanted.end(),
			[frame](const std::pair<AIFloat3, int>& s) { return frame - s.second > FRAMES_PER_SEC * 20; }),
			spotWanted.end());
	return (int)spotWanted.size();
}

AIFloat3 CMilitaryManager::GetSpotWantedAt(int i) const
{
	return ((i >= 0) && (i < (int)spotWanted.size())) ? spotWanted[i].first : AIFloat3(-1.f, 0.f, -1.f);
}

bool CMilitaryManager::AskJoinFight(const AIFloat3& at, float travelS, float allyPow, float foePow, float ownPow, int leaderId)
{
	return static_cast<CMilitaryScript*>(script)->JoinFight(at, travelS, allyPow, foePow, ownPow, leaderId);
}

void CMilitaryManager::DefaultMakeDefence(int cluster, const AIFloat3& pos)
{
	// Brain overhaul 2026-08-22: the DLL originates no economy/build decisions; the script Brain does.
	return;
}

void CMilitaryManager::MakeSensors(const AIFloat3& backPos, float maxCost, float radiusMod, bool isWater)
{
	const int frame = circuit->GetLastFrame();
	CBuilderManager* builderMgr = circuit->GetBuilderManager();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();

	auto checkSensor = [this, frame, maxCost, &backPos, builderMgr, terrainMgr](IBuilderTask::BuildType type,
			CCircuitDef* cdef, float range, std::function<bool (CCircuitDef*)> isSensor)
	{
		if (!cdef->IsAvailable(frame) || (cdef->GetCostM() > maxCost) || !terrainMgr->CanBeBuiltAt(cdef, backPos)) {
			return false;
		}
		COOAICallback* clb = circuit->GetCallback();
		const auto& friendlies = clb->GetFriendlyUnitIdsIn(backPos, range);
		for (int auId : friendlies) {
			CCircuitDef::Id defId = clb->Unit_GetDefId(auId);
			if (isSensor(circuit->GetCircuitDef(defId))) {
				return true;
			}
		}
		const float qdist = SQUARE(range);
		for (const IBuilderTask* t : builderMgr->GetTasks(type)) {
			if (backPos.SqDistance2D(t->GetTaskPos()) < qdist) {
				return true;
			}
		}
		builderMgr->Enqueue(TaskB::Common(type, IBuilderTask::Priority::NORMAL, cdef, backPos));
		return true;
	};
	// radar
	if (radarDefs.HasAvail()) {
		radarDefs.GetBestDef([&checkSensor, radiusMod](CCircuitDef* cdef, const SSensorExt& data) {
			return checkSensor(IBuilderTask::BuildType::RADAR, cdef, data.radius * radiusMod,
					[](CCircuitDef* cdef) { return cdef->IsRadar(); });
		});
	}
	// sonar
	if (isWater && sonarDefs.HasAvail()) {
		sonarDefs.GetBestDef([&checkSensor](CCircuitDef* cdef, const SSensorExt& data) {
			return checkSensor(IBuilderTask::BuildType::SONAR, cdef, data.radius,
					[](CCircuitDef* cdef) { return cdef->IsSonar(); });
		});
	}
}

void CMilitaryManager::DefaultMakeSensors(int cluster, const AIFloat3& pos)
{
	// Brain overhaul 2026-08-22: the DLL originates no economy/build decisions; the script Brain does.
	return;
}

void CMilitaryManager::MarkPorc(CCircuitUnit* unit, int defPointId)
{
	porcToPoint[unit] = defPointId;
}

void CMilitaryManager::UnmarkPorc(CCircuitUnit* unit)
{
	auto it = porcToPoint.find(unit);
	if (it == porcToPoint.end()) {
		return;
	}
	defence->GetDefPoint(it->second)->cost -= unit->GetCircuitDef()->GetCostM();
	porcToPoint.erase(it);
}

void CMilitaryManager::AbortDefence(const CBDefenceTask* task, int defPointId)
{
	float defCost = task->GetBuildDef()->GetCostM();
	CDefenceData::SDefPoint* point = (defPointId < 0)
			? defence->GetDefPoint(task->GetPosition(), defCost)
			: defence->GetDefPoint(defPointId);
	if (point == nullptr) {
		return;
	}
	if ((task->GetTarget() == nullptr) && (point->cost >= defCost)) {
		point->cost -= defCost;
	}
	IBuilderTask* next = task->GetNextTask();
	while (next != nullptr) {
		defCost = (next->GetBuildDef() != nullptr) ? next->GetBuildDef()->GetCostM() : next->GetCostM();
		if (point->cost >= defCost) {
			point->cost -= defCost;
		}
		next = next->GetNextTask();
	}
}

bool CMilitaryManager::HasDefence(int cluster)
{
	const CDefenceData::DefPoints& points = defence->GetDefPoints();
	const CDefenceData::DefIndices& indices = defence->GetDefIndices(cluster);
	for (int idx : indices) {
		if (points[idx].cost > .5f) {
			return true;
		}
	}
	return false;
}

void CMilitaryManager::ProcessHubDefence(CBDefenceTask* task)
{
	const AIFloat3& pos = task->GetPosition();
	CDefenceData::SDefPoint* closestPoint = FindClosestDefPoint(pos);
	if ((closestPoint == nullptr) || (closestPoint->position.SqDistance2D(pos) > SQUARE(300.f))) {
		return;
	}
	closestPoint->cost += task->GetCostM();
	task->SetDefPointId(closestPoint->id);
}

AIFloat3 CMilitaryManager::GetScoutPosition(CCircuitUnit* unit)
{
	ClearScoutPosition(unit->GetTask());
	CMetalManager* metalMgr = circuit->GetMetalManager();
	const CMetalData::Clusters& clusters = metalMgr->GetClusters();
	const CMetalData::Metals& spots = metalMgr->GetSpots();
	const AIFloat3& pos = unit->GetPos(circuit->GetLastFrame());
	SArea* area = unit->GetArea();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	CThreatMap* threatMap = circuit->GetThreatMap();
	threatMap->SetThreatType(unit);
	auto canMoveTo = [&](const CMetalData::SCluster& cluster) {
		for (size_t idx : cluster.idxSpots) {
			if (terrainMgr->CanMoveToPos(area, spots[idx].position)
				&& threatMap->GetThreatAt(spots[idx].position) < THREAT_MIN)
			{
				return true;
			}
		}
		return false;
	};
	int bestScore = -1;
	int bestScouted = 0;
	int bestIndex = -1;
	int numToScout = 0;
	for (size_t index = 0; index < scoutPoints.size(); ++index) {
		const SScoutPoint& sp = scoutPoints[index];
		if ((sp.task != nullptr) || metalMgr->IsClusterQueued(index) || metalMgr->IsClusterFinished(index) || !canMoveTo(clusters[index])) {
			continue;
		}
		numToScout++;
		if ((bestScore < sp.score) || ((sp.score == bestScore) && (bestScouted > sp.scouted))) {
			bestScore = sp.score;
			bestIndex = index;
			bestScouted = sp.scouted;
		}
	}
	if ((numToScout <= 1) || (bestIndex == -1)) {
		return -RgtVector;
	}

	SScoutPoint& sp = scoutPoints[bestIndex];
	const CMetalData::SCluster& cluster = clusters[bestIndex];
	while (sp.spotNum < (int)cluster.idxSpots.size()) {
		const CMetalData::SMetal& spot = spots[cluster.idxSpots[sp.spotNum]];
		if (terrainMgr->CanMoveToPos(area, spot.position)
			&& threatMap->GetThreatAt(spot.position) < THREAT_MIN)
		{
			break;
		}
		++sp.spotNum;
	}
	if (sp.spotNum >= (int)cluster.idxSpots.size()) {
		sp.spotNum = 0;
		sp.scouted++;
		return -RgtVector;
	}
	const AIFloat3& spotPos = spots[cluster.idxSpots[sp.spotNum]].position;
	if (pos.SqDistance2D(spotPos) < SQUARE(threatMap->GetSquareSize() * 2)) {  // arrival condition
		++sp.spotNum %= cluster.idxSpots.size();
		if (sp.spotNum == 0) {
			sp.scouted++;
		}
	}
	sp.task = unit->GetTask();
	scoutTasks[unit->GetTask()] = bestIndex;
	return spotPos;
}

void CMilitaryManager::ClearScoutPosition(IUnitTask* task)
{
	auto it = scoutTasks.find(task);
	if (it == scoutTasks.end()) {
		return;
	}
	scoutPoints[it->second].task = nullptr;
	scoutTasks.erase(it);
}

// A lone tower is not somewhere to make a stand, so a position only counts as
// one once it has company. That also keeps the answer near where constructors
// are working, since towers accumulate where they are being built.
#define STAND_RADIUS	700.f
#define STAND_MIN_FENCE	2u
#define STAND_PERIOD	(FRAMES_PER_SEC * 5)

bool CMilitaryManager::IsStrongpoint(const AIFloat3& pos) const
{
	unsigned int count = 0;
	for (const auto& kv : fencePos) {
		if ((pos.SqDistance2D(kv.second) < SQUARE(STAND_RADIUS))
			&& (++count >= STAND_MIN_FENCE))
		{
			return true;
		}
	}
	return false;
}

void CMilitaryManager::FillDefencePos(CCircuitUnit* unit, F3Vec& outPositions)
{
	outPositions.clear();

	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	SArea* area = unit->GetArea();
	for (const auto& kv : fencePos) {
		if (IsStrongpoint(kv.second) && terrainMgr->CanMoveToPos(area, kv.second)) {
			outPositions.push_back(kv.second);
		}
	}
}

// The one place a falling-back squad re-forms: our own static defence closest to
// the lane, i.e. the forward end of the tower line rather than the middle of the
// base. Invalid until two towers stand together somewhere.
AIFloat3 CMilitaryManager::GetDefenceStand()
{
	const int frame = circuit->GetLastFrame();
	if ((defStandFrame >= 0) && (frame < defStandFrame + STAND_PERIOD)) {
		return defStand;
	}
	defStandFrame = frame;
	defStand = -RgtVector;

	CSetupManager* setupMgr = circuit->GetSetupManager();
	const AIFloat3& lanePos = setupMgr->GetLanePos();
	const AIFloat3 ref = utils::is_valid(lanePos) ? lanePos : setupMgr->GetBasePos();
	float minSqDist = std::numeric_limits<float>::max();
	for (const auto& kv : fencePos) {
		const float sqDist = ref.SqDistance2D(kv.second);
		if ((minSqDist > sqDist) && IsStrongpoint(kv.second)) {
			minSqDist = sqDist;
			defStand = kv.second;
		}
	}
	return defStand;
}

// Where a squad with nothing to shoot should be standing: where we are actually
// being hit, else the line, else nothing.
//
// Both are single positions and the priority is STRICT. Handing the pathfinder a
// set of candidates makes it pick the cheapest one to walk to, and our own tower
// cluster is always cheaper to walk to than the front -- which is how a squad
// ends up garrisoning the base while a border base burns.
bool CMilitaryManager::GetGuardAnchor(AIFloat3& outPos) const
{
	// A leak behind the line outranks the line. GetAttackHotspot is the heaviest
	// of OUR OWN decaying loss spots, so it points at the fighting rather than at
	// geometry. That spot can be an army dying on the far side of the map, so it
	// is only followed where we are not the weaker side -- otherwise the garrison
	// marches into the enemy base to defend it.
	AIFloat3 hot;
	float weight;
	if (circuit->GetAttackHotspot(hot, weight) && circuit->IsPosOnMap(hot)
		&& (circuit->GetInflMap()->GetInfluenceAt(hot) > -INFL_EPS))
	{
		outPos = hot;
		return true;
	}
	if (circuit->HasFrontPos()) {
		outPos = circuit->GetFrontPos();
		return true;
	}
	return false;
}

// apex: the same score for a NAMED spot, so a pool can be asked what the place
// it is already walking to is worth right now. GetGuardAnchor answers only
// 'which is best', which is why the re-pick had nothing to compare against.
// apex: the team push -- attack-squad power gathered near a point, and the
// strongest enemy group at the breach, in the units the squads refuse by.
float CMilitaryManager::GetAttackPowerNear(const AIFloat3& pos, float radius) const
{
	const int frame = circuit->GetLastFrame();
	float p = 0.f;
	for (IFighterTask* t : GetTasks(IFighterTask::FightType::ATTACK)) {
		CCircuitUnit* lead = static_cast<ISquadTask*>(t)->GetLeader();
		if ((lead != nullptr) && (lead->GetPos(frame).SqDistance2D(pos) < SQUARE(radius))) {
			p += t->GetAttackPower();
		}
	}
	return p;
}

float CMilitaryManager::GetSquadPowerNear(const AIFloat3& pos, float radius) const
{
	const int frame = circuit->GetLastFrame();
	float p = 0.f;
	for (IFighterTask::FightType ft : {IFighterTask::FightType::ATTACK, IFighterTask::FightType::DEFEND}) {
		for (IFighterTask* t : GetTasks(ft)) {
			CCircuitUnit* lead = static_cast<ISquadTask*>(t)->GetLeader();
			if ((lead != nullptr) && (lead->GetPos(frame).SqDistance2D(pos) < SQUARE(radius))) {
				p += t->GetAttackPower();
			}
		}
	}
	return p;
}

float CMilitaryManager::GetRaidSidePowerAt(const AIFloat3& pos, float radius, const IFighterTask* skip)
{
	const int frame = circuit->GetLastFrame();
	float p = 0.f;
	for (IFighterTask::FightType ft : {IFighterTask::FightType::RAID, IFighterTask::FightType::ATTACK, IFighterTask::FightType::DEFEND}) {
		for (IFighterTask* t : GetTasks(ft)) {
			if (t == skip) {
				continue;
			}
			CCircuitUnit* lead = static_cast<ISquadTask*>(t)->GetLeader();
			if ((lead != nullptr) && !lead->GetCircuitDef()->IsAbleToFly()
				&& (lead->GetPos(frame).SqDistance2D(pos) < SQUARE(radius)))
			{
				p += t->GetAttackPower();
			}
		}
	}
	return p + circuit->GetAllySquadPowerAt(pos, radius);
}

// Every squad weighing the same enemy group asks the same question within a few
// frames; the ally walk behind it is over every allied armed mobile.
float CMilitaryManager::GetSidePowerAt(const AIFloat3& pos, float radius)
{
	const int frame = circuit->GetLastFrame();
	for (const SSideMemo& m : sideMemo) {
		if ((frame < m.frame + FRAMES_PER_SEC) && (m.radius == radius)
			&& (m.pos.SqDistance2D(pos) < SQUARE(SQUARE_SIZE * 2)))
		{
			return m.power;
		}
	}
	sideMemo.erase(std::remove_if(sideMemo.begin(), sideMemo.end(), [frame](const SSideMemo& m) {
		return frame >= m.frame + FRAMES_PER_SEC;
	}), sideMemo.end());
	const float p = GetSquadPowerNear(pos, radius) + circuit->GetAllySquadPowerAt(pos, radius);
	sideMemo.push_back({pos, radius, p, frame});
	return p;
}

float CMilitaryManager::GetOwnStructCostAt(const AIFloat3& pos, float radius)
{
	const int frame = circuit->GetLastFrame();
	for (const SSideMemo& m : ownStructMemo) {
		if ((frame < m.frame + FRAMES_PER_SEC) && (m.radius == radius)
			&& (m.pos.SqDistance2D(pos) < SQUARE(SQUARE_SIZE * 8)))
		{
			return m.power;
		}
	}
	ownStructMemo.erase(std::remove_if(ownStructMemo.begin(), ownStructMemo.end(), [frame](const SSideMemo& m) {
		return frame >= m.frame + FRAMES_PER_SEC;
	}), ownStructMemo.end());
	const float sq = SQUARE(radius);
	float cost = 0.f;
	for (const auto& kv : circuit->GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		const CCircuitDef* d = u->GetCircuitDef();
		if (d->IsMobile() || (u->GetPos(frame).SqDistance2D(pos) > sq)) {
			continue;
		}
		cost += d->GetCostM();
	}
	ownStructMemo.push_back({pos, radius, cost, frame});
	return cost;
}

float CMilitaryManager::GetGatheredPower() const
{
	float p = 0.f;
	for (IFighterTask* t : GetTasks(IFighterTask::FightType::ATTACK)) {
		if (static_cast<CAttackTask*>(t)->IsAtStage()) {
			p += t->GetAttackPower();
		}
	}
	return p;
}

float CMilitaryManager::GetEnemyInflNear(const AIFloat3& pos, float radius) const
{
	float best = 0.f;
	for (const CEnemyManager::SEnemyGroup& g : circuit->GetEnemyManager()->GetEnemyGroups()) {
		if (g.pos.SqDistance2D(pos) < SQUARE(radius)) {
			best = std::max(best, g.influence);
		}
	}
	return best;
}

CAttackTask* CMilitaryManager::GetMainArmy()
{
	const int frame = circuit->GetLastFrame();
	const std::set<IFighterTask*>& tasks = GetTasks(IFighterTask::FightType::ATTACK);
	if ((frame == mainArmyFrame)
		&& ((mainArmy == nullptr) || ((tasks.find(mainArmy) != tasks.end()) && (mainArmy->GetLeader() != nullptr))))
	{
		return mainArmy;
	}
	mainArmyFrame = frame;
	CAttackTask* best = nullptr;
	for (IFighterTask* t : tasks) {
		CAttackTask* at = dynamic_cast<CAttackTask*>(t);
		if ((at == nullptr) || t->IsDead() || (at->GetLeader() == nullptr) || t->GetAssignees().empty()
			|| at->GetLeader()->GetCircuitDef()->IsAbleToFly())
		{
			continue;
		}
		// a tie keeps the army it had: the squads walking to it are not turned round
		if ((best == nullptr) || (t->GetAttackPower() > best->GetAttackPower())
			|| ((t->GetAttackPower() == best->GetAttackPower()) && (at == mainArmy)))
		{
			best = at;
		}
	}
	mainArmy = best;
	return best;
}

void CMilitaryManager::UpdateArmyBoard()
{
	const int frame = circuit->GetLastFrame();
	const int ally = circuit->GetAllyTeamId();
	const int tid = circuit->GetTeamId();
	CAttackTask* army = GetMainArmy();
	const AIFloat3 ap = (army != nullptr) ? army->GetLeader()->GetPos(frame) : ZeroVector;
	int n = 0;
	float all = 0.f, spread = 0.f;
	for (IFighterTask* t : GetTasks(IFighterTask::FightType::ATTACK)) {
		ISquadTask* sq = dynamic_cast<ISquadTask*>(t);
		CCircuitUnit* lead = (sq != nullptr) ? sq->GetLeader() : nullptr;
		if ((lead == nullptr) || lead->GetCircuitDef()->IsAbleToFly()) {
			continue;
		}
		++n;
		all += t->GetAttackPower();
		if (army != nullptr) {
			spread += t->GetAttackPower() * lead->GetPos(frame).distance2D(ap);
		}
	}
	const float mainPow = (army != nullptr) ? army->GetAttackPower() : 0.f;
	spread = (all > 0.f) ? spread / all : 0.f;
	TeamBoardSet(ally, BOARD_ARMY_N + tid, float(n));
	TeamBoardSet(ally, BOARD_ARMY_MAIN + tid, mainPow);
	TeamBoardSet(ally, BOARD_ARMY_SPREAD + tid, spread);
	TeamBoardSet(ally, BOARD_ARMY_SW + tid, float(armySwSeen + armyEv[AE_SWITCH]));
	if (frame < armyLogAt) {
		return;
	}
	armyLogAt = frame + FRAMES_PER_SEC * 60;
	circuit->LOG("apex: army-stat t=%i squads=%i main=%.1f all=%.1f share=%.2f spread=%.0f walk=%u shared=%u"
			" stage=%u go=%u merge=%u sw=%u split=%.2f commit=%.2f stageMul=%.2f retreat=%.2f",
			tid, n, mainPow, all, (all > 0.f) ? mainPow / all : 0.f, spread, armyEv[AE_WALK], armyEv[AE_SHARE],
			armyEv[AE_STAGE], armyEv[AE_GO], armyEv[AE_MERGE], armyEv[AE_SWITCH], splitMul, commitMul, stageMul,
			retreatMul);
	armySwSeen += armyEv[AE_SWITCH];
	for (unsigned& e : armyEv) {
		e = 0;
	}
}

float CMilitaryManager::GuardSpotScore(const AIFloat3& from, int idx) const
{
	const std::vector<CCircuitAI::SHotSpot>& spots = circuit->GetHotSpots();
	if ((idx < 0) || (idx >= int(spots.size())) || !utils::is_valid(from)) {
		return .0f;
	}
	const CCircuitAI::SHotSpot& spot = spots[idx];
	if ((spot.weight < HOT_MIN_WEIGHT) || !circuit->IsPosOnMap(spot.pos)) {
		return .0f;
	}
	if (circuit->GetInflMap()->GetInfluenceAt(spot.pos) <= -INFL_EPS) {
		return .0f;
	}
	CThreatMap* threatMap = circuit->GetThreatMap();
	const float remaining = threatMap->GetThreatAt(spot.pos);
	if (remaining <= .0f) {
		return .0f;
	}
	return remaining / (from.distance2D(spot.pos) + float(threatMap->GetSquareSize()));
}

// The same question asked from ONE pool's position: which unanswered breach is
// worth this pool walking to. Spots are scored by the threat still standing on
// them minus what has already been sent, over the distance to get there, so two
// pools take two breaches instead of both taking the heaviest one.
bool CMilitaryManager::GetGuardAnchor(const AIFloat3& from, const std::vector<float>& assigned,
		AIFloat3& outPos, int& outSpot) const
{
	outSpot = -1;
	if (!utils::is_valid(from)) {
		return false;
	}
	const std::vector<CCircuitAI::SHotSpot>& spots = circuit->GetHotSpots();
	if (spots.empty()) {
		return false;
	}
	CThreatMap* threatMap = circuit->GetThreatMap();
	CInfluenceMap* inflMap = circuit->GetInflMap();
	const float squareSize = float(threatMap->GetSquareSize());

	float bestScore = .0f;
	for (unsigned i = 0; i < spots.size(); ++i) {
		const CCircuitAI::SHotSpot& spot = spots[i];
		if ((spot.weight < HOT_MIN_WEIGHT) || !circuit->IsPosOnMap(spot.pos)) {
			continue;
		}
		// Same gate as the single-anchor version: a spot on ground we do not hold
		// is a fight we are losing elsewhere, not a breach to garrison.
		if (inflMap->GetInfluenceAt(spot.pos) <= -INFL_EPS) {
			continue;
		}
		const float already = (i < assigned.size()) ? assigned[i] : .0f;
		const float remaining = threatMap->GetThreatAt(spot.pos) - already;
		if (remaining <= .0f) {
			continue;
		}
		const float score = remaining / (from.distance2D(spot.pos) + squareSize);
		if (score > bestScore) {
			bestScore = score;
			outSpot = int(i);
		}
	}
	if (outSpot < 0) {
		return false;
	}
	outPos = spots[outSpot].pos;
	return true;
}

// apex_shell_answer (his 11-07: "Humans will often sit under jammer with long-range units and just shell the AI,
// and that's something we should stop them from being able to do"). Measured 11-07 at +50: 63% of what we lost
// inside our own tower cover was killed from outside every covering tower's reach, and 84% of those killers lived
// another minute -- the stock defend search takes only enemies standing in our defend influence, and never a
// hidden one. A shooter of our structures is marked for the defenders; an unseen one leaves the point its shot
// came from (the fake-enemy estimate), which a defend pool with nothing else to fight walks to and so lights up.
bool CMilitaryManager::ShellAnswerOn()
{
	const int frame = circuit->GetLastFrame();
	if (frame != shellReadFrame) {
		shellReadFrame = frame;
		shellAnswer = circuit->GetTunable("apex_shell_answer", 0.f) > 0.f;
	}
	return shellAnswer;
}

void CMilitaryManager::NoteStructFire(CCircuitUnit* unit, CEnemyInfo* attacker, int weaponId, const AIFloat3& dir)
{
	if ((unit == nullptr) || unit->GetCircuitDef()->IsMobile()) {
		return;
	}
	const int frame = circuit->GetLastFrame();
	const int hold = FRAMES_PER_SEC * 20;
	AIFloat3 at;
	const bool seen = (attacker != nullptr);
	if (seen) {
		CCircuitDef* edef = attacker->GetCircuitDef();
		if ((edef != nullptr) && (edef->IsAbleToFly() || !edef->IsMobile())) {
			return;
		}
		shellerUntil[attacker->GetId()] = frame + hold;
		at = attacker->GetPos();
		++shellFireSeen;
	} else {
		CWeaponDef* wdef = circuit->GetWeaponDef(weaponId);
		if ((wdef == nullptr) || (dir == ZeroVector)) {
			return;
		}
		float range = wdef->GetRange();
		at = CTerrainManager::CorrectPosition(unit->GetPos(frame), dir, range);
		++shellFireBlind;
	}
	// every point, seen or not, for the script (spam thrown at what we cannot contest, his 11-07); the defenders'
	// blind walk takes only the unseen ones
	const float stake = unit->GetCircuitDef()->GetCostM();
	bool merged = false;
	for (SShellPoint& sp : shellPoints) {
		if ((sp.seen == seen) && (sp.pos.SqDistance2D(at) < SQUARE(300.f))) {
			sp.pos = at;
			sp.until = frame + hold;
			sp.stake = std::max(sp.stake, stake);
			merged = true;
			break;
		}
	}
	if (!merged) {
		if (shellPoints.size() >= 16) {
			shellPoints.erase(shellPoints.begin());
		}
		shellPoints.push_back({at, frame + hold, stake, seen});
	}
	if (frame >= shellLogFrame) {
		shellLogFrame = frame + FRAMES_PER_SEC * 60;
		int live = 0;
		for (const auto& kv : shellerUntil) {
			live += (kv.second > frame) ? 1 : 0;
		}
		circuit->LOG("apex: shell-stat t=%i fireSeen=%i fireBlind=%i shellers=%i points=%i answeredSeen=%i walkedBlind=%i",
				circuit->GetTeamId(), shellFireSeen, shellFireBlind, live, (int)shellPoints.size(), shellHitSeen,
				shellHitBlind);
	}
}

AIFloat3 CMilitaryManager::GetShellPointAt(int i) const
{
	if ((i < 0) || (i >= (int)shellPoints.size()) || (shellPoints[i].until <= circuit->GetLastFrame())) {
		return -RgtVector;
	}
	return shellPoints[i].pos;
}

float CMilitaryManager::GetShellPointStake(int i) const
{
	if ((i < 0) || (i >= (int)shellPoints.size()) || (shellPoints[i].until <= circuit->GetLastFrame())) {
		return 0.f;
	}
	return shellPoints[i].stake;
}

bool CMilitaryManager::IsSheller(int enemyId) const
{
	auto it = shellerUntil.find(enemyId);
	return (it != shellerUntil.end()) && (it->second > circuit->GetLastFrame());
}

bool CMilitaryManager::ShellPointNear(const AIFloat3& from, AIFloat3& outPos) const
{
	const int frame = circuit->GetLastFrame();
	float best = std::numeric_limits<float>::max();
	for (const SShellPoint& sp : shellPoints) {
		if ((sp.until <= frame) || sp.seen) {
			continue;
		}
		const float d = sp.pos.SqDistance2D(from);
		if (d < best) {
			best = d;
			outPos = sp.pos;
		}
	}
	return best < std::numeric_limits<float>::max();
}

void CMilitaryManager::FillFrontPos(CCircuitUnit* unit, F3Vec& outPositions, float power)
{
	outPositions.clear();

	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	SArea* area = unit->GetArea();
	AIFloat3 anchor;
	// Both callers reach here with no target of their own, so an ATTACK squad
	// rallies on the same per-pool anchor a garrison does. A squad that HAS a
	// target never comes through here.
	int spot = -1;
	const std::vector<float> none;
	// GetThreatAt reads whichever layer was selected last; select this unit's.
	circuit->GetThreatMap()->SetThreatType(unit);
	const bool stock = circuit->IsStockCtl(unit);
	const bool hasAnchor = !stock && (GetGuardAnchor(unit->GetPos(circuit->GetLastFrame()), none, anchor, spot)
			|| GetGuardAnchor(anchor));
	if (hasAnchor && terrainMgr->CanMoveToPos(area, anchor)) {
		outPositions.push_back(anchor);
		return;
	}

	// Then our own towers. Both callers reach here because the squad found no
	// target it could beat, which is exactly the moment it should fall back onto
	// static defence instead of onto whichever metal cluster is nearest the lane.
	if (!stock) {
		FillDefencePos(unit, outPositions);
		if (!outPositions.empty()) {
			return;
		}
	}

	outPositions.clear();

	// trial (squad_gather): where the network would have the army
	AIFloat3 gather;
	if (stock && (area != nullptr) && circuit->SquadNetGather(gather) && terrainMgr->CanMoveToPos(area, gather)) {
		outPositions.push_back(gather);
		return;
	}

	CInfluenceMap* inflMap = circuit->GetInflMap();
	CMetalManager* metalMgr = circuit->GetMetalManager();
	const CMetalData::Clusters& clusters = metalMgr->GetClusters();

	// apex: A WAITING POINT COSTS THE FIRE THAT REACHES IT. The pool waits where it can beat what shoots at it, by the
	// same power-against-threat comparison its targets pass; nearest to the lane alone stood it 250 elmos from their
	// forward towers, and each unit that arrived died there alone (Comet 4v4 12-24: 4,800 metal by minute 10).
	CThreatMap* threatMap = circuit->GetThreatMap();
	const CDefenceData* defData = defence;
	const CDefenceData::DefPoints& points = defence->GetDefPoints();
	int outgunned = 0;
	float worst = 0.f;
	CMetalData::PointPredicate predicate = [inflMap, metalMgr, terrainMgr, area, clusters, threatMap, defData, &points,
			power, &outgunned, &worst](const int index) {
		if (!((inflMap->GetInfluenceAt(clusters[index].position) > -INFL_EPS)
			&& (metalMgr->IsClusterQueued(index) || metalMgr->IsClusterFinished(index))
			&& terrainMgr->CanMoveToPos(area, clusters[index].position)))
		{
			return false;
		}
		if (power < 0.f) {
			return true;
		}
		for (int idx : defData->GetDefIndices(index)) {
			const float thr = threatMap->GetThreatAt(points[idx].position);
			if (thr >= power) {
				++outgunned;
				worst = std::max(worst, thr);
				return false;
			}
		}
		return true;
	};

	CSetupManager* setupMgr = circuit->GetSetupManager();
	// apex: THE SEAT'S OWN POST IS A WAITING POINT. A cluster counts only when every spot in it is this seat's; four
	// seats share clusters, so 69 of 69 searches found none and each pool waited at the base point (Comet 4v4 12-28).
	if (stock && circuit->HasFrontPos() && (circuit->GetTunable("apex_post_wait", 1.f) > 0.f)) {
		// From the post back toward the base, the first ground whose fire this pool can stand in: weighed at the post
		// alone, eight weak pools each went all the way home and nobody stood on the front (Isthmus 8v8 12-30, 64%)
		const AIFloat3& post = circuit->GetFrontPos();
		const AIFloat3& base = setupMgr->GetBasePos();
		const float full = post.distance2D(base);
		const float step = 2.f * threatMap->GetSquareSize();
		const float postThr = threatMap->GetThreatAt(post);
		AIFloat3 at(-1.f, 0.f, -1.f);
		float back = 0.f;
		for (; back < full; back += step) {
			AIFloat3 p = post + (base - post) * (back / full);
			CTerrainManager::CorrectPosition(p);
			if (terrainMgr->CanMoveToPos(area, p) && ((power < 0.f) || (threatMap->GetThreatAt(p) < power))) {
				at = p;
				break;
			}
		}
		const bool ok = at.x >= 0.f;
		if ((power >= 0.f) && (circuit->GetLastFrame() >= waitLogAt)) {
			waitLogAt = circuit->GetLastFrame() + FRAMES_PER_SEC * 20;
			circuit->LOG("apex: wait-post t=%i power=%.1f post=%.0f,%.0f thr=%.1f ok=%i back=%.0f of=%.0f",
					circuit->GetTeamId(), power, post.x, post.z, postThr, ok ? 1 : 0, back, full);
		}
		if (ok) {
			outPositions.push_back(at);
			return;
		}
	}
	int index = metalMgr->FindNearestCluster(setupMgr->GetLanePos(), predicate);

	if (index >= 0) {
		const CDefenceData::DefIndices& indices = defence->GetDefIndices(index);
		for (int idx : indices) {
			outPositions.push_back(points[idx].position);
		}
	}
	if ((power >= 0.f) && (circuit->GetLastFrame() >= waitLogAt)) {
		waitLogAt = circuit->GetLastFrame() + FRAMES_PER_SEC * 20;
		const AIFloat3& lane = setupMgr->GetLanePos();
		const AIFloat3 at = (index >= 0) ? clusters[index].position : AIFloat3(-1.f, 0.f, -1.f);
		circuit->LOG("apex: wait-point t=%i power=%.1f lane=%.0f,%.0f at=%.0f,%.0f d=%.0f outgunned=%i worst=%.1f",
				circuit->GetTeamId(), power, lane.x, lane.z, at.x, at.z,
				(index >= 0) ? at.distance2D(lane) : -1.f, outgunned, worst);
	}
}

void CMilitaryManager::FillAttackSafePos(CCircuitUnit* unit, F3Vec& outPositions)
{
	outPositions.clear();

	// The FRONT first. Every position below comes from GetDefIndices(cluster),
	// i.e. metal-cluster points only, which is why squads orbited bases and mexes
	// and never held a line -- there was no position in the system that meant
	// "the edge of our territory". Script computes one now; it goes in ahead of
	// the clusters so a squad rallies on the line and falls back to clusters only
	// when the front is still unknown.
	if (circuit->HasFrontPos() && !circuit->IsStockCtl(unit)) {
		outPositions.push_back(circuit->GetFrontPos());
	}

	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	const int frame = circuit->GetLastFrame();

	SArea* area = unit->GetArea();

	const std::array<IFighterTask::FightType, 2> types = {IFighterTask::FightType::ATTACK, IFighterTask::FightType::DEFEND};
	for (IFighterTask::FightType type : types) {
		const std::set<IFighterTask*>& atkTasks = GetTasks(type);
		for (IFighterTask* task : atkTasks) {
			const AIFloat3& ourPos = static_cast<ISquadTask*>(task)->GetLeaderPos(frame);
			if (terrainMgr->CanMoveToPos(area, ourPos)) {
				outPositions.push_back(ourPos);
			}
		}
	}
}

void CMilitaryManager::FillStaticSafePos(CCircuitUnit* unit, F3Vec& outPositions)
{
	outPositions.clear();

	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	const int frame = circuit->GetLastFrame();

	const AIFloat3& startPos = unit->GetPos(frame);
	SArea* area = unit->GetArea();

	CDefenceData* defDat = defence;
	const CDefenceData::DefPoints& points = defence->GetDefPoints();
	CMetalData::PointPredicate predicate = [defDat, terrainMgr, area, &points](const int index) {
		const CDefenceData::DefIndices& indices = defDat->GetDefIndices(index);
		for (int idx : indices) {
			if ((points[idx].cost > 100.0f) && terrainMgr->CanMoveToPos(area, points[idx].position)) {
				return true;
			}
		}
		return false;
	};

	CMetalManager* metalMgr = circuit->GetMetalManager();
	int index = metalMgr->FindNearestCluster(startPos, predicate);

	if (index >= 0) {
		const CDefenceData::DefIndices& indices = defence->GetDefIndices(index);
		for (int idx : indices) {
			outPositions.push_back(points[idx].position);
		}
	}
}

void CMilitaryManager::FillSafePos(CCircuitUnit* unit, F3Vec& outPositions)
{
	outPositions.clear();

	// The FRONT first. Every position below comes from GetDefIndices(cluster),
	// i.e. metal-cluster points only, which is why squads orbited bases and mexes
	// and never held a line -- there was no position in the system that meant
	// "the edge of our territory". Script computes one now; it goes in ahead of
	// the clusters so a squad rallies on the line and falls back to clusters only
	// when the front is still unknown.
	if (circuit->HasFrontPos() && !circuit->IsStockCtl(unit)) {
		outPositions.push_back(circuit->GetFrontPos());
	}

	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	const int frame = circuit->GetLastFrame();

	const springai::AIFloat3& pos = unit->GetPos(frame);
	SArea* area = unit->GetArea();

	const std::array<IFighterTask::FightType, 2> types = {IFighterTask::FightType::ATTACK, IFighterTask::FightType::DEFEND};
	for (IFighterTask::FightType type : types) {
		const std::set<IFighterTask*>& atkTasks = GetTasks(type);
		for (IFighterTask* task : atkTasks) {
			const AIFloat3& ourPos = static_cast<ISquadTask*>(task)->GetLeaderPos(frame);
			if (terrainMgr->CanMoveToPos(area, ourPos)) {
				outPositions.push_back(ourPos);
			}
		}
		if (!outPositions.empty()) {
			return;
		}
	}

	CDefenceData* defDat = defence;
	const CDefenceData::DefPoints& points = defence->GetDefPoints();
	CMetalData::PointPredicate predicate = [defDat, terrainMgr, area, &points](const int index) {
		const CDefenceData::DefIndices& indices = defDat->GetDefIndices(index);
		for (int idx : indices) {
			if ((points[idx].cost > 100.0f) && terrainMgr->CanMoveToPos(area, points[idx].position)) {
				return true;
			}
		}
		return false;
	};
	CMetalManager* metalMgr = circuit->GetMetalManager();
	int index = metalMgr->FindNearestCluster(pos, predicate);
	if (index >= 0) {
		const CDefenceData::DefIndices& indices = defence->GetDefIndices(index);
		for (int idx : indices) {
			outPositions.push_back(points[idx].position);
		}
	}

	if (outPositions.empty()) {
		outPositions.push_back(circuit->GetSetupManager()->GetBasePos());
	}
}

CCircuitUnit* CMilitaryManager::GetClosestLeader(const std::vector<IFighterTask::FightType>& types, const AIFloat3& position)
{
	IFighterTask* task = nullptr;
	float sqMinDist = std::numeric_limits<float>::max();
	for (IFighterTask::FightType type : types) {
		const std::set<IFighterTask*>& tasks = GetTasks(type);
		for (IFighterTask* t : tasks) {
			const float sqDist = t->GetPosition().SqDistance2D(position);
			if (sqMinDist > sqDist) {
				sqMinDist = sqDist;
				task = t;
			}
		}
		if (task != nullptr) {
			break;
		}
	}
	if ((task == nullptr) || task->GetAssignees().empty()) {
		return nullptr;
	}
	return (task->GetAssignees().size() > 1)
			? static_cast<ISquadTask*>(task)->GetLeader()
			: *task->GetAssignees().begin();
}

IFighterTask* CMilitaryManager::GetGuardTask(CCircuitUnit* unit) const
{
	auto it = guardTasks.find(unit);
	return (it != guardTasks.end()) ? it->second : nullptr;
}

void CMilitaryManager::AddResponse(CCircuitUnit* unit)
{
	const CCircuitDef* cdef = unit->GetCircuitDef();
	const float cost = cdef->GetCostM();
	const CCircuitDef::RoleT roleSize = CCircuitDef::GetRoleNames().size();
	assert(roleInfos.size() == (size_t)roleSize);
	for (CCircuitDef::RoleT type = 0; type < roleSize; ++type) {
		if (cdef->IsRespRoleAny(CCircuitDef::GetMask(type))) {
			roleInfos[type].cost += cost;
			roleInfos[type].units.insert(unit);
		}
	}
}

void CMilitaryManager::DelResponse(CCircuitUnit* unit)
{
	const CCircuitDef* cdef = unit->GetCircuitDef();
	const float cost = cdef->GetCostM();
	const CCircuitDef::RoleT roleSize = CCircuitDef::GetRoleNames().size();
	assert(roleInfos.size() == (size_t)roleSize);
	for (CCircuitDef::RoleT type = 0; type < roleSize; ++type) {
		if (cdef->IsRespRoleAny(CCircuitDef::GetMask(type))) {
			float& metal = roleInfos[type].cost;
			metal = std::max(metal - cost, .0f);
			roleInfos[type].units.erase(unit);
		}
	}
}

float CMilitaryManager::RoleProbability(const CCircuitDef* cdef) const
{
	CEnemyManager* enemyMgr = circuit->GetEnemyManager();
	const SRoleInfo& info = roleInfos[cdef->GetMainRole()];
	float maxProb = 0.f;
	for (const SRoleInfo::SVsInfo& vs : info.vs) {
		const float enemyMetal = enemyMgr->GetEnemyCost(vs.role);
		const float prob = enemyMetal / (info.cost + 1.f) * vs.importance;
		if ((prob > maxProb) &&
			(enemyMetal * vs.ratio >= info.cost * info.factor) &&
			(info.cost + cdef->GetCostM() <= (armyCost + cdef->GetCostM()) * info.maxPerc))
		{
			maxProb = prob;
		}
	}
	return maxProb;
}

bool CMilitaryManager::IsNeedBigGun(const CCircuitDef* cdef) const
{
	return armyCost * circuit->GetEconomyManager()->GetEcoFactor() > cdef->GetCostM();
}

AIFloat3 CMilitaryManager::GetBigGunPos(CCircuitDef* bigDef) const
{
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	AIFloat3 pos = circuit->GetSetupManager()->GetBasePos();
	if (bigDef->GetMaxRange() < std::max(terrainMgr->GetTerrainWidth(), terrainMgr->GetTerrainHeight())) {
		CMetalManager* metalMgr = circuit->GetMetalManager();
		const CMetalData::Clusters& clusters = metalMgr->GetClusters();
		unsigned size = 1;
		for (unsigned i = 0; i < clusters.size(); ++i) {
			if (metalMgr->IsClusterFinished(i)) {
				pos += clusters[i].position;
				++size;
			}
		}
		pos /= size;
	}
	return pos;
}

void CMilitaryManager::DiceBigGun()
{
	const SuperInfos& superInfos = GetSideInfo().superInfos;
	if (superInfos.empty()) {
		return;
	}

	SuperInfos candidates;
	candidates.reserve(superInfos.size());
	float magnitude = 0.f;
	for (auto& info : superInfos) {
		if (info.first->IsAvailable(circuit->GetLastFrame())) {
			candidates.push_back(info);
			magnitude += info.second;
		}
	}
	if ((magnitude == 0.f) || candidates.empty()) {
		bigGunDef = superInfos[0].first;
		return;
	}

	unsigned choice = 0;
	float dice = (float)rand() / RAND_MAX * magnitude;
	for (unsigned i = 0; i < candidates.size(); ++i) {
		dice -= candidates[i].second;
		if (dice < 0.f) {
			choice = i;
			break;
		}
	}
	bigGunDef = candidates[choice].first;
}

float CMilitaryManager::ClampMobileCostRatio() const
{
	const float enemyMobileCost = circuit->GetEnemyManager()->GetEnemyMobileCost();
	return (enemyMobileCost > armyCost) ? (armyCost / enemyMobileCost) : 1.f;
}

// UpdateDefenceTasks, SetGuardPost, GetGuardPost and DispatchRaids reverted to
// stock 2026-09-08. apexearth ruled per-building guard posts cut entirely --
// they were the largest single source of "go stand somewhere" orders, which
// outnumbered fight orders 10:1 -- and the raid dispatcher was already inert
// (apex_intercept defaulted to 0). The army-split block went with them: it
// held a freshly split pool off promotion, which is fight logic.
// A pool leaves at their largest group or at a share of our own army, whichever is smaller (both in GetPower units).
float CMilitaryManager::PoolLeaveBar(float mul)
{
	float ourPower = 0.f;
	for (IFighterTask::FightType ft : {IFighterTask::FightType::ATTACK, IFighterTask::FightType::DEFEND,
	                                   IFighterTask::FightType::RAID, IFighterTask::FightType::GUARD}) {
		for (IFighterTask* t : GetTasks(ft)) {
			ourPower += t->GetAttackPower();
		}
	}
	const float ourShare = ourPower * circuit->GetTunable("apex_attack_share", 0.34f);
	float power = circuit->GetEnemyManager()->GetPreMaxGroupThreat() * mul;
	if ((ourShare > 0.f) && (ourShare < power)) {
		power = ourShare;
	}
	return std::max(minAttackers, power);
}

unsigned int CMilitaryManager::ReleaseHoldPools()
{
	unsigned int n = 0;
	for (IFighterTask* task : GetTasks(IFighterTask::FightType::DEFEND)) {
		CDefendTask* dt = static_cast<CDefendTask*>(task);
		if (dt->GetPromote() != IFighterTask::FightType::MELEE) {
			continue;
		}
		dt->SetPromote(IFighterTask::FightType::ATTACK);
		++n;
	}
	return n;
}

// THE STRIKE LEAVES TOGETHER (strike.as STRIKE phase, his 11-09: "a rush can decide a game within 5 minutes"): every
// pool (attack, held or raider) and every escort hands its units to ONE attack squad. Under the stock army the strike
// otherwise only moved the threat modifier: the army stood home on DEFEND and GUARD. Once an attack task exists, stock
// pools promote on their own, so what the labs make next follows.
unsigned int CMilitaryManager::LaunchPools()
{
	std::vector<CCircuitUnit*> go;
	int pools = 0, guards = 0;
	for (IFighterTask* task : GetTasks(IFighterTask::FightType::DEFEND)) {
		const IFighterTask::FightType p = static_cast<CDefendTask*>(task)->GetPromote();
		if ((p != IFighterTask::FightType::ATTACK) && (p != IFighterTask::FightType::MELEE)
			&& (p != IFighterTask::FightType::RAID))
		{
			continue;
		}
		pools += task->GetAssignees().empty() ? 0 : 1;
		go.insert(go.end(), task->GetAssignees().begin(), task->GetAssignees().end());
	}
	for (IFighterTask* task : GetTasks(IFighterTask::FightType::GUARD)) {
		guards += task->GetAssignees().empty() ? 0 : 1;
		go.insert(go.end(), task->GetAssignees().begin(), task->GetAssignees().end());
	}
	// ...and the attack squads already out: each weighed only itself against their group at mid, found it too weak
	// and fell back to our front (StockFindTarget/StockPressPos), so 20+ units stood at mid as several squads
	int squads = 0;
	for (IFighterTask* task : GetTasks(IFighterTask::FightType::ATTACK)) {
		squads += task->GetAssignees().empty() ? 0 : 1;
		go.insert(go.end(), task->GetAssignees().begin(), task->GetAssignees().end());
	}
	if (go.empty()) {
		return 0;
	}
	float power = 0.f;
	for (CCircuitUnit* u : go) {
		power += u->GetCircuitDef()->GetPower();
	}
	circuit->LOG("apex: launch t=%i units=%i pools=%i guards=%i squads=%i power=%.1f", circuit->GetTeamId(),
			(int)go.size(), pools, guards, squads, power);
	IFighterTask* attack = Enqueue(TaskF::Common(IFighterTask::FightType::ATTACK));
	for (CCircuitUnit* u : go) {
		AssignTask(u, attack);
	}
	return (unsigned int)go.size();
}

// The inverse: while the script says home cannot answer what is standing on it,
// a pool that would leave on its next promotion tick stays a defence instead.
unsigned int CMilitaryManager::HoldPools()
{
	unsigned int n = 0;
	for (IFighterTask* task : GetTasks(IFighterTask::FightType::DEFEND)) {
		CDefendTask* dt = static_cast<CDefendTask*>(task);
		if (dt->GetPromote() != IFighterTask::FightType::ATTACK) {
			continue;
		}
		dt->SetPromote(IFighterTask::FightType::MELEE);
		++n;
	}
	return n;
}

// HoldPools with a budget (his 2026-10-12: "imagine we beat them 4:1, recall only enough to protect
// home and keep attacking with the rest"). Pools nearest home are held first until the held metal covers
// needM; the rest keep their attack promotion. Returns the metal held after the pass.
float CMilitaryManager::HomeCoveredBefore(int key, const void* task, float rank, int frame)
{
	auto it = homeClaims.find(key);
	if (it == homeClaims.end()) {
		return 0.f;
	}
	float sum = 0.f;
	for (const SHomeClaim& c : it->second) {
		if ((c.task != task) && (c.rank < rank) && (frame - c.frame < HOME_CLAIM_STALE)) {
			sum += c.power;
		}
	}
	return sum;
}

void CMilitaryManager::HomeClaim(int key, const void* task, float power, float rank, int frame)
{
	HomeRelease(task);
	std::vector<SHomeClaim>& v = homeClaims[key];
	v.erase(std::remove_if(v.begin(), v.end(), [frame](const SHomeClaim& c) {
		return frame - c.frame >= HOME_CLAIM_STALE;
	}), v.end());
	v.push_back({task, power, rank, frame});
}

void CMilitaryManager::HomeRelease(const void* task)
{
	for (auto it = homeClaims.begin(); it != homeClaims.end(); ) {
		std::vector<SHomeClaim>& v = it->second;
		v.erase(std::remove_if(v.begin(), v.end(), [task](const SHomeClaim& c) { return c.task == task; }), v.end());
		it = v.empty() ? homeClaims.erase(it) : std::next(it);
	}
}

float CMilitaryManager::HoldPoolsUpTo(float needM)
{
	auto poolM = [](IFighterTask* t) {
		float m = 0.f;
		for (CCircuitUnit* u : t->GetAssignees()) {
			m += u->GetCircuitDef()->GetCostM();
		}
		return m;
	};
	float held = 0.f;
	std::vector<std::pair<float, CDefendTask*>> pools;
	const AIFloat3& base = circuit->GetSetupManager()->GetBasePos();
	for (IFighterTask* task : GetTasks(IFighterTask::FightType::DEFEND)) {
		CDefendTask* dt = static_cast<CDefendTask*>(task);
		if ((dt->GetPromote() == IFighterTask::FightType::MELEE)
			|| (dt->GetPromote() == IFighterTask::FightType::ATTACK))
		{
			pools.emplace_back(base.SqDistance2D(task->GetPosition()), dt);
		}
	}
	std::sort(pools.begin(), pools.end(), [](const auto& a, const auto& b) { return a.first < b.first; });
	// Re-balanced every pass, so a hold left from a drawn HOLD or a bigger need goes back out.
	for (auto& f : pools) {
		if (held < needM) {
			f.second->SetPromote(IFighterTask::FightType::MELEE);
			held += poolM(f.second);
		} else if (f.second->GetPromote() == IFighterTask::FightType::MELEE) {
			f.second->SetPromote(IFighterTask::FightType::ATTACK);
		}
	}
	return held;
}

void CMilitaryManager::UpdateDefenceTasks()
{
	/*
	 * Stockpile
	 */
	for (CCircuitUnit* unit : stockpilers) {
		TRY_UNIT(circuit, unit,
			unit->GetUnit()->Stockpile(UNIT_COMMAND_OPTION_SHIFT_KEY | UNIT_COMMAND_OPTION_CONTROL_KEY);
		)
	}

	{
		const int ally = circuit->GetAllyTeamId();
		const int tid = circuit->GetTeamId();
		const float odds = std::max(0.1f, TeamBoardGet(ally, BOARD_ODDS + tid, 1.f));
		const float mass = std::max(0.1f, TeamBoardGet(ally, BOARD_MASS + tid, 1.f));
		const float flank = std::max(0.f, TeamBoardGet(ally, BOARD_FLANK + tid, 1.f));
		if ((odds != oddsMul) || (mass != massMul) || (flank != flankMul)) {
			circuit->LOG("apex: mil-board t=%i odds=%.2f mass=%.2f flank=%.2f", tid, odds, mass, flank);
		}
		oddsMul = odds;
		massMul = mass;
		flankMul = flank;
		// the script draws a non-rule odds only while this says the DLL reads it
		TeamBoardSet(ally, BOARD_MIL_ACK + tid, float(circuit->GetLastFrame()));
		const float split = std::max(0.f, TeamBoardGet(ally, BOARD_SPLIT + tid, 1.f));
		const float commit = std::max(0.f, TeamBoardGet(ally, BOARD_COMMIT + tid, 1.f));
		const float stage = std::max(0.f, TeamBoardGet(ally, BOARD_STAGE + tid, 1.f));
		const float retreat = std::max(0.05f, TeamBoardGet(ally, BOARD_RETREAT + tid, 1.f));
		if ((split != splitMul) || (commit != commitMul) || (stage != stageMul) || (retreat != retreatMul)) {
			circuit->LOG("apex: army-board t=%i split=%.2f commit=%.2f stage=%.2f retreat=%.2f",
					tid, split, commit, stage, retreat);
		}
		splitMul = split;
		commitMul = commit;
		stageMul = stage;
		retreatMul = retreat;
		if (circuit->IsStockArmy()) {
			oddsMul = massMul = flankMul = splitMul = commitMul = stageMul = retreatMul = 1.f;
		}
		UpdateArmyBoard();
	}

	/*
	 * Defend expansion
	 */
	const std::set<IFighterTask*>& tasks = GetTasks(IFighterTask::FightType::DEFEND);
	CMetalManager* mm = circuit->GetMetalManager();
//	CEconomyManager* em = circuit->GetEconomyManager();
//	CTerrainManager* tm = circuit->GetTerrainManager();
//	const CMetalData::Metals& spots = mm->GetSpots();
	const CMetalData::Clusters& clusters = mm->GetClusters();
//	const std::vector<CEnemyManager::SEnemyGroup>& enemyGroups = circuit->GetEnemyManager()->GetEnemyGroups();
	// The same bar a pool is created with: this reset wrote their largest group alone, undoing the share-of-our-army
	// cap every tick, so in an 8v8 no pool left before minute 24 (his 12-19 game: ATTACK=0 on all eight seats).
	const float leaveBar = PoolLeaveBar(massMul);
	for (IFighterTask* task : tasks) {
		CDefendTask* dt = static_cast<CDefendTask*>(task);
//		if (dt->GetTarget() != nullptr) {
//			continue;
//		}
//		STerrainMapArea* area = dt->GetLeader()->GetArea();
//		CMetalData::PointPredicate predicate = [em, tm, area, &spots, &clusters](const int index) {
//			const CMetalData::MetalIndices& idcs = clusters[index].idxSpots;
//			for (int idx : idcs) {
//				if (!em->IsOpenSpot(idx) && tm->CanMoveToPos(area, spots[idx].position)) {
//					return true;
//				}
//			}
//			return false;
//		};
//		AIFloat3 center = tm->GetTerrainCenter();
//		int index = mm->FindNearestCluster(center, predicate);
//		if (index >= 0) {
//			dt->SetPosition(clusters[index].position);
//		}

		if (dt->GetPromote() != IFighterTask::FightType::ATTACK) {
			continue;
		}
//		int groupIdx = -1;
//		float minSqDist = std::numeric_limits<float>::max();
//		const AIFloat3& position = dt->GetPosition();
//		for (unsigned i = 0; i < enemyGroups.size(); ++i) {
//			const CEnemyManager::SEnemyGroup& group = enemyGroups[i];
//			const float sqDist = position.SqDistance2D(group.pos);
//			if (sqDist < minSqDist) {
//				minSqDist = sqDist;
//				groupIdx = i;
//			}
//		}
//		if (groupIdx >= 0) {
//			dt->SetMaxPower(std::max(minAttackers, enemyGroups[groupIdx].threat));
//		}
		dt->SetMaxPower(leaveBar);
	}

	/*
	 * Porc update
	 */
	decltype(defenceIdx) prevIdx = defenceIdx;
	while (defenceIdx < clusters.size()) {
		int index = defenceIdx++;
		if (mm->IsClusterQueued(index) || mm->IsClusterFinished(index)) {
			MakeDefence(index);
			return;
		}
	}
	defenceIdx = 0;
	while (defenceIdx < prevIdx) {
		int index = defenceIdx++;
		if (mm->IsClusterQueued(index) || mm->IsClusterFinished(index)) {
			MakeDefence(index);
			return;
		}
	}
}

void CMilitaryManager::UpdateDefence()
{
	ZoneScoped;

	const int frame = circuit->GetLastFrame();
	decltype(buildDefence)::iterator ibd = buildDefence.begin();
	while (ibd != buildDefence.end()) {
		const auto& defElem = ibd->second.back();
		if (frame >= defElem.second) {
			CCircuitDef* buildDef = defElem.first;
			if (buildDef->IsAvailable(frame)) {
				// A gun placed at the base is a gun that never shoots. Anything that
				// shoots ground goes to the forward edge of held territory instead;
				// AA, anti-nuke and the sensor towers stay where the value is.
				const AIFloat3 pos = (buildDef->IsAttacker() && !buildDef->IsRoleAA() && !buildDef->IsRoleSuper())
						? GetFrontierPos(ibd->first) : ibd->first;
				circuit->GetBuilderManager()->Enqueue(TaskB::Common(IBuilderTask::BuildType::DEFENCE,
						IBuilderTask::Priority::NORMAL, buildDef, pos, 0.f, true, 0));
			}
			ibd->second.pop_back();
		}
		if (ibd->second.empty()) {
			ibd = buildDefence.erase(ibd);
		} else {
			++ibd;
		}
	}
	if (buildDefence.empty()) {
		circuit->GetScheduler()->RemoveJob(defend);
		defend = nullptr;
	}
}

// The forward edge of the territory this side holds: of the metal clusters our
// side has taken, the one nearest the enemy that is not inside an ally's zone.
// Never further from the enemy than the position handed in, so it can only ever
// move a structure forward.
AIFloat3 CMilitaryManager::GetFrontierPos(const AIFloat3& basePos)
{
	CMetalManager* mm = circuit->GetMetalManager();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	const CMetalData::Clusters& clusters = mm->GetClusters();
	const AIFloat3 enemyPos = circuit->GetEnemyManager()->GetEnemyPos();

	const AIFloat3* best = nullptr;
	float bestDist = basePos.SqDistance2D(enemyPos);
	for (unsigned i = 0; i < clusters.size(); ++i) {
		const int index = (int)i;
		if (!mm->IsClusterFinished(index) && !mm->IsClusterQueued(index)) {
			continue;
		}
		const AIFloat3& pos = clusters[i].position;
		if (terrainMgr->IsZoneAlly(pos)) {
			continue;  // an ally's ground; DefaultMakeDefence declines these too
		}
		const float dist = pos.SqDistance2D(enemyPos);
		if (dist < bestDist) {
			bestDist = dist;
			best = &pos;
		}
	}
	return (best == nullptr) ? basePos : *best;
}

void CMilitaryManager::MakeBaseDefence(const AIFloat3& pos)
{
	// Brain overhaul 2026-08-22: the DLL originates no economy/build decisions; the script Brain does.
	// buildDefence stays empty, so UpdateDefence() enqueues nothing.
	return;
}

void CMilitaryManager::AddSensorDefs(const std::set<CCircuitDef*>& buildDefs)
{
	radarDefs.AddDefs(buildDefs);
	sonarDefs.AddDefs(buildDefs);

	// DEBUG
//	std::vector<std::pair<std::string, CAvailList<SSensorExt>*>> vec = {{"Radar", &radarDefs}, {"Sonar", &sonarDefs}};
//	for (const auto& kv : vec) {
//		circuit->LOG("----%s Sensor----", kv.first.c_str());
//		for (const auto& si : kv.second->GetInfos()) {
//			circuit->LOG("%s | costM=%f | costE=%f | radius=%f | efficiency=%f", si.cdef->GetDef()->GetName(),
//					si.cdef->GetCostM(), si.cdef->GetCostE(), si.data.radius, si.score);
//		}
//	}
}

void CMilitaryManager::RemoveSensorDefs(const std::set<CCircuitDef*>& buildDefs)
{
	radarDefs.RemoveDefs(buildDefs);
	sonarDefs.RemoveDefs(buildDefs);

	// DEBUG
//	std::vector<std::pair<std::string, CAvailList<SSensorExt>*>> vec = {{"Radar", &radarDefs}, {"Sonar", &sonarDefs}};
//	for (const auto& kv : vec) {
//		circuit->LOG("----Remove %s Sensor----", kv.first.c_str());
//		for (const auto& si : kv.second->GetInfos()) {
//			circuit->LOG("%s | costM=%f | costE=%f | radius=%f | efficiency=%f", si.cdef->GetDef()->GetName(),
//					si.cdef->GetCostM(), si.cdef->GetCostE(), si.data.radius, si.score);
//		}
//	}
}

const CMilitaryManager::SSideInfo& CMilitaryManager::GetSideInfo() const
{
	return sideInfos[circuit->GetSideId()];
}

CCircuitDef* CMilitaryManager::GetLowSonar(const CCircuitUnit* builder) const
{
	const int frame = circuit->GetLastFrame();
	return sonarDefs.GetWorstDef([frame, builder](CCircuitDef* cdef, const SSensorExt& data) {
		return cdef->IsAvailable(frame) && ((builder == nullptr) || builder->GetCircuitDef()->CanBuild(cdef));
	});
}

CEnemyInfo* CMilitaryManager::FindBCombatTarget(CCircuitUnit* unit, const AIFloat3& pos,
		float powerMod, bool isTest)
{
	const AIFloat3& basePos = circuit->GetSetupManager()->GetBasePos();
	if (pos.SqDistance2D(basePos) > SQUARE(GetBaseDefRange())) {
		return nullptr;
	}

	CMap* map = circuit->GetMap();
	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	CThreatMap* threatMap = circuit->GetThreatMap();
	CInfluenceMap* inflMap = circuit->GetInflMap();
	SArea* area = unit->GetArea();
	CCircuitDef* cdef = unit->GetCircuitDef();
	const float maxSpeed = SQUARE(cdef->GetSpeed() / FRAMES_PER_SEC);
	const float maxPower = threatMap->GetUnitPower(unit) * powerMod;
	const float weaponRange = cdef->GetMaxRange() * 0.9f;
	const int canTargetCat = cdef->GetTargetCategory();
	const int noChaseCat = cdef->GetNoChaseCategory();
	const float sqCommRadBegin = SQUARE(GetCommDefRadBegin());
	float minSqDist = SQUARE(GetCommDefRad(pos.distance2D(basePos)));

	CEnemyInfo* bestTarget = nullptr;
	CEnemyInfo* worstTarget = nullptr;
	threatMap->SetThreatType(unit);
	const CCircuitAI::EnemyInfos& enemies = circuit->GetEnemyInfos();
	for (auto& kv : enemies) {
		CEnemyInfo* enemy = kv.second;
		// TODO: check how close is another task, and its movement vector
		if (enemy->IsHidden() || (enemy->GetTasks().size() > 1)) {
			continue;
		}

		const AIFloat3& ePos = enemy->GetPos();
		const float sqDist = pos.SqDistance2D(ePos);
		if ((basePos.SqDistance2D(ePos) > sqCommRadBegin) && (sqDist > minSqDist)) {
			continue;
		}

		const float power = threatMap->GetThreatAt(ePos);
		if ((maxPower <= power)
			|| (inflMap->GetAllyDefendInflAt(ePos) < INFL_EPS)
			|| !terrainMgr->CanMoveToPos(area, ePos))
		{
			continue;
		}

		const AIFloat3& eVel = enemy->GetVel();
		if (eVel.SqLength2D() >= maxSpeed) {  // speed
			const AIFloat3 uVec = pos - ePos;
			const float dotProduct = eVel.dot2D(uVec);
//			if (dotProduct < 0) {  // direction (angle > 90 deg)
//				continue;
//			}
			if (dotProduct < SQRT_3_2 * sqrtf(eVel.SqLength2D() * uVec.SqLength2D())) {  // direction (angle > 30 deg)
				continue;
			}
		}

		int targetCat;
		const float elevation = map->GetElevationAt(ePos.x, ePos.z);
		const bool IsInWater = cdef->IsPredictInWater(elevation);
		CCircuitDef* edef = enemy->GetCircuitDef();
		if (edef != nullptr) {
			targetCat = edef->GetCategory();
			if (((targetCat & canTargetCat) == 0)
				|| circuit->GetCircuitDef(edef->GetId())->IsIgnore()
				|| (edef->IsAbleToFly() && !cdef->IsAirHunter(IsInWater)))  // notAA
			{
				continue;
			}
			// apex: a builder never chases what outruns it. A scout outside
			// our range that is faster than we are is not a target -- the
			// commander walked after light scouts it could never catch
			// (apexearth 2026-09-19: "he should just make a turret where he
			// is"). Inside range the guns answer without a step.
			if ((edef->GetSpeed() > cdef->GetSpeed())
				&& (ePos.SqDistance2D(pos) > SQUARE(cdef->GetMaxRange())))
			{
				continue;
			}
			// apex: the commander fights what is nearly in his reach and walks
			// to nothing (apexearth: "the commander is still being frontline
			// rambo"; died 1,200 elmos out chasing Warriors at 6.8 min).
			if (cdef->IsRoleComm()
				&& (ePos.SqDistance2D(pos) > SQUARE(cdef->GetMaxRange() * 1.5f)))
			{
				continue;
			}
			float elevation = map->GetElevationAt(ePos.x, ePos.z);
			if (edef->IsInWater(elevation, ePos.y)) {
				if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater())) {  // notAW
					continue;
				}
			} else {
				if (!(IsInWater ? cdef->HasSubToLand() : cdef->HasSurfToLand())) {  // notAL
					continue;
				}
			}
			if (ePos.y - elevation > weaponRange) {
				continue;
			}
		} else {
			if (!(IsInWater ? cdef->HasSubToWater() : cdef->HasSurfToWater()) && (ePos.y < -SQUARE_SIZE * 5)) {  // notAW
				continue;
			}
			targetCat = UNKNOWN_CATEGORY;
		}

		if (enemy->IsInRadarOrLOS()) {
			if (isTest) {
				return enemy;
			}
			if ((targetCat & noChaseCat) == 0) {
				bestTarget = enemy;
				minSqDist = sqDist;
			} else if (bestTarget == nullptr) {
				worstTarget = enemy;
			}
		}
	}
	if (bestTarget == nullptr) {
		bestTarget = worstTarget;
	}

	return bestTarget;
}

float CMilitaryManager::GetRangeUnitCountCompensatorScale()
{
	if (threatRangeScaling.frame < circuit->GetLastFrame()) {
		threatRangeScaling.frame = circuit->GetLastFrame() + TEAM_SLOWUPDATE_RATE - 1;
		const int enemyTeamSize = circuit->GetEnemyTeamSize();
		const int totalEnemies = circuit->GetEnemyInfos().size();
		const int enemyCountMinToStartScaling = threatRangeScaling.enemyCountPerEnemyTeamToStartScaling * enemyTeamSize;
		const int enemyCountForMaxScale = threatRangeScaling.enemyCountPerEnemyTeamToEndScaling * enemyTeamSize;
		const float rateAdjPerUnit = 1.0f / (float)(enemyCountForMaxScale - enemyCountMinToStartScaling);
		threatRangeScaling.scale = std::min(1.0f, std::max(threatRangeScaling.endScaleValue, 1.0f - (totalEnemies - enemyCountMinToStartScaling) * rateAdjPerUnit));
//		circuit->LOG("getRangeUnitCountCompensatorScale: %f, totalEnemies %i, minEnemyCountBeforeScaling %i, rateAdjPerUnit %f",
//				threatRangeScaling.scale, totalEnemies, enemyCountMinToStartScaling, rateAdjPerUnit);
	}
	return threatRangeScaling.scale;
}

IUnitTask* CMilitaryManager::DefaultMakeTask(CCircuitUnit* unit)
{
	// FIXME: Make central task assignment system.
	//        MilitaryManager should decide what tasks to merge.
	static const std::map<CCircuitDef::RoleT, IFighterTask::FightType> types = {
		{ROLE_TYPE(SCOUT),   IFighterTask::FightType::SCOUT},
		{ROLE_TYPE(RAIDER),  IFighterTask::FightType::RAID},
		{ROLE_TYPE(RIOT),    IFighterTask::FightType::DEFEND},
		{ROLE_TYPE(ARTY),    IFighterTask::FightType::ARTY},
		{ROLE_TYPE(AA),      IFighterTask::FightType::AA},
		{ROLE_TYPE(AH),      IFighterTask::FightType::AH},
		{ROLE_TYPE(BOMBER),  IFighterTask::FightType::BOMB},
		{ROLE_TYPE(SUPPORT), IFighterTask::FightType::SUPPORT},
		{ROLE_TYPE(MINE),    IFighterTask::FightType::SCOUT},  // FIXME
		{ROLE_TYPE(SUPER),   IFighterTask::FightType::SUPER},
	};
	CEnemyManager* enemyMgr = circuit->GetEnemyManager();
	IFighterTask* task = nullptr;
	CCircuitDef* cdef = unit->GetCircuitDef();
	if (cdef->IsRoleScout() && (GetTasks(IFighterTask::FightType::SCOUT).size() < maxScouts)) {
		task = Enqueue(TaskF::Common(IFighterTask::FightType::SCOUT));
	} else if (cdef->IsRoleSupport()) {
		if (/*cdef->IsAttacker() && */GetTasks(IFighterTask::FightType::ATTACK).empty() && GetTasks(IFighterTask::FightType::DEFEND).empty()) {
			task = Enqueue(TaskF::Defend(IFighterTask::FightType::ATTACK, IFighterTask::FightType::SUPPORT, minAttackers));
		} else {
			task = Enqueue(TaskF::Common(IFighterTask::FightType::SUPPORT));
		}
	} else {
		auto it = types.find(circuit->GetBindedRole(cdef->GetMainRole()));
		if (it != types.end()) {
			switch (it->second) {
				case IFighterTask::FightType::RAID: {
					// apex: A RAIDER'S FIRST JOB IS TO RAID. This scanned GUARD
					// tasks FIRST and joined any that would take the unit, so
					// with guard duty available a raid pool never formed at
					// all: measured 2026-09-01, guard peaked at 19 tasks while
					// raid peaked at ONE task holding 260 metal, in a game
					// apexearth watched us take none of the openings the enemy
					// took every time ("We 100% have opportunities. The enemy
					// takes the opportunities - we never do").
					//
					// The raid pool is offered the unit first; guard duty still
					// gets it when no raid can be formed, which is the case the
					// original order was protecting.
					const bool raidFirst = circuit->GetTunable("apex_raid_first", 1.f) > 0.f;
					if (raidFirst) {
						task = Enqueue(TaskF::Defend(IFighterTask::FightType::RAID, raid.min));
					}
					if (task == nullptr) {
						const std::set<IFighterTask*>& guards = GetTasks(IFighterTask::FightType::GUARD);
						for (IFighterTask* t : guards) {
							if (t->JoinOpen(unit) && !t->OtherSide(unit) && t->CanAssignTo(unit)) {
								task = t;
								break;
							}
						}
					}
					if (task == nullptr) {
//						if (GetTasks(IFighterTask::FightType::RAID).empty()
//							|| enemyMgr->IsEnemyNear(unit->GetPos(circuit->GetLastFrame())))
//						{
							task = Enqueue(TaskF::Defend(IFighterTask::FightType::RAID, raid.min));
//						}
					}
				} break;
				case IFighterTask::FightType::AH: {
					if (!cdef->IsRoleMine() && (enemyMgr->GetEnemyCost(ROLE_TYPE(HEAVY)) < 1.f)) {
						task = Enqueue(TaskF::Common(IFighterTask::FightType::ATTACK));
					}
				} break;
				case IFighterTask::FightType::DEFEND: {
					const std::set<IFighterTask*>& guards = GetTasks(IFighterTask::FightType::GUARD);
					for (IFighterTask* t : guards) {
						if (t->JoinOpen(unit) && !t->OtherSide(unit) && t->CanAssignTo(unit)) {
							task = t;
							break;
						}
					}
					if (task == nullptr) {
						// apex: A BAR WE CANNOT REACH IS NOT CAUTION, IT IS
						// PARALYSIS. This was max(minAttackers,
						// GetPreMaxGroupThreat()) -- the influence of the
						// enemy's single LARGEST group -- so a defence pool
						// could only ever promote to ATTACK by matching their
						// biggest blob. Measured 2026-09-01 (4v4 vs BARb hard,
						// Comet Catcher): their largest group reached 48 units
						// and 39,257 army against our whole army of 1,786, and
						// the AI created ZERO attack tasks in twenty minutes
						// while building 60,547 metal of army. It is also
						// self-locking: the mayReinforce escape in DefendTask
						// needs an ATTACK task to already exist, and none can
						// exist until someone clears the full bar.
						//
						// apexearth: "If we see a large enemy army at one
						// place, then we know where their army is. we can
						// defend against that army at home, and take 1/3rd of
						// our army to kill the enemy base." That is the right
						// question -- is there something we can beat -- and it
						// is not answered by their largest concentration. So
						// the bar is also capped by a share of OUR OWN army: a
						// pool holding that share is a real force and goes,
						// whatever they have massed elsewhere.
						// IN THE SAME CURRENCY. The first version of this cap
						// used GetArmyCost(), which is METAL, against
						// GetPreMaxGroupThreat(), which is INFLUENCE -- so the
						// cap never bit and attack stayed at 0 tasks on the
						// re-run. attackPower on a fighter task is summed from
						// GetPower(), the same quantity the enemy groups are
						// measured in, so our own army's power is the sum over
						// our fighter pools.
						task = Enqueue(TaskF::Defend(IFighterTask::FightType::ATTACK, PoolLeaveBar(1.f)));
					}
				} break;
				case IFighterTask::FightType::SUPER: {
					task = Enqueue(TaskF::Common(cdef->IsMobile() ? IFighterTask::FightType::ATTACK : it->second));
				} break;
				default: break;
			}
			if (task == nullptr) {
				task = Enqueue(TaskF::Common(it->second));
			}
		} else {
//			const bool isDefend = GetTasks(IFighterTask::FightType::ATTACK).empty() || enemyMgr->IsEnemyNear(unit->GetPos(circuit->GetLastFrame()));
			const float power = std::max(minAttackers, enemyMgr->GetPreMaxGroupThreat());
			task = /*isDefend ? */Enqueue(TaskF::Defend(IFighterTask::FightType::ATTACK, power))
							/*: EnqueueTask(IFighterTask::FightType::ATTACK)*/;
		}
	}

	return task;
}

IUnitTask* CMilitaryManager::MakeTask(CCircuitUnit* unit)
{
	if (circuit->GetTunable("apex_birth_defend", 0.f) > 0.f) {
		IUnitTask* task = BirthDefendTask(unit);
		if (task != nullptr) {
			return task;
		}
	}
	return ITaskModule::MakeTask(unit);
}

// Its own longest ground range plus the threat map's slack for it.
float CMilitaryManager::BirthReach(const CCircuitDef* cdef) const
{
	return (float)cdef->GetThreatRange(CCircuitDef::ThreatType::SURF) * circuit->GetThreatMap()->GetSquareSize();
}

IUnitTask* CMilitaryManager::BirthDefendTask(CCircuitUnit* unit)
{
	CCircuitDef* cdef = unit->GetCircuitDef();
	if (!cdef->IsMobile() || !cdef->IsAttacker() || cdef->IsRoleBuilder() || cdef->IsAbleToFly()
		|| cdef->IsRoleScout() || cdef->IsRoleSupport() || cdef->IsRoleMine() || !cdef->HasSurfToLand())
	{
		return nullptr;
	}
	const float reach = BirthReach(cdef);
	if (reach <= 0.f) {
		return nullptr;
	}
	const int frame = circuit->GetLastFrame();
	const AIFloat3& pos = unit->GetPos(frame);
	if (!utils::is_valid(pos) || (circuit->GetEnemyManager()->GetEnemyEngagingCostNear(pos, reach) <= 0.f)) {
		return nullptr;
	}
	const bool first = birthElected.insert(unit->GetId()).second;
	++(first ? birthStat.born : birthStat.retask);

	// the withdraw pass's own odds, on the influence map: friendly armed power (allies and guns
	// included) plus this unit, against the enemy's
	CInfluenceMap* inflMap = circuit->GetInflMap();
	const float foe = inflMap->GetEnemyInflAt(pos);
	const float ours = inflMap->GetAllyInflAt(pos) + cdef->GetPower();
	if (foe > ours * circuit->GetTunable("apex_withdraw_odds", 1.5f)) {
		++birthStat.hopeless;
		return nullptr;
	}

	CDefendTask* best = nullptr;
	float bestSq = std::numeric_limits<float>::max();
	for (IFighterTask* t : GetTasks(IFighterTask::FightType::DEFEND)) {
		CDefendTask* dt = static_cast<CDefendTask*>(t);
		if (!dt->IsBirth() || dt->IsDead()) {
			continue;
		}
		const float sq = dt->GetAnchor().SqDistance2D(pos);
		if ((sq < SQUARE(std::max(reach, dt->GetBirthReach()))) && (sq < bestSq)) {
			bestSq = sq;
			best = dt;
		}
	}
	if (best == nullptr) {
		best = static_cast<CDefendTask*>(Enqueue(TaskF::Defend(IFighterTask::FightType::ATTACK, cdef->GetPower())));
		best->SetBirth(pos, reach);
		++birthStat.created;
	} else {
		++birthStat.joined;
	}
	best->AddBirthUnit(unit, reach);
	return best;
}

bool CMilitaryManager::IsBirthDefender(CCircuitUnit* unit) const
{
	IUnitTask* t = (unit != nullptr) ? unit->GetTask() : nullptr;
	if ((t == nullptr) || (t->GetType() != IUnitTask::Type::FIGHTER)
		|| (static_cast<IFighterTask*>(t)->GetFightType() != IFighterTask::FightType::DEFEND))
	{
		return false;
	}
	return static_cast<CDefendTask*>(t)->IsBirth();
}

float CMilitaryManager::AssetHold(CCircuitUnit* unit, float arriveS, AIFloat3& at)
{
	if ((unit == nullptr) || unit->IsDead()) {
		return -1.f;
	}
	const int frame = circuit->GetLastFrame();
	if (assetsFrame != frame) {
		assetsFrame = frame;
		assets.clear();
		const CFactoryManager::FactoryDefs& facDefs = circuit->GetFactoryManager()->GetFactoryDefs();
		for (auto& kv : circuit->GetTeamUnits()) {
			CCircuitUnit* u = kv.second;
			if ((u == nullptr) || u->IsDead() || !u->IsFinished() || u->GetCircuitDef()->IsMobile()) {
				continue;
			}
			CCircuitDef* d = u->GetCircuitDef();
			SAsset a;
			a.pos = u->GetPos(frame);
			a.gunM = (d->IsAttacker() && d->HasSurfToLand()) ? d->GetCostM() : 0.f;
			a.factory = facDefs.find(d->GetId()) != facDefs.end();
			a.prodMps = 0.f;
			IUnitTask* t = u->GetTask();
			if (a.factory && (t != nullptr) && (t->GetType() == IUnitTask::Type::FACTORY)
				&& (static_cast<IBuilderTask*>(t)->GetBuildType() == IBuilderTask::BuildType::RECRUIT))
			{
				CCircuitDef* bd = static_cast<IBuilderTask*>(t)->GetBuildDef();
				if ((bd != nullptr) && bd->IsAttacker() && !bd->IsRoleBuilder() && (bd->GetBuildTime() > 0.f)) {
					a.prodMps = d->GetBuildSpeed() * bd->GetCostM() / bd->GetBuildTime();
				}
			}
			assets.push_back(a);
		}
	}
	const AIFloat3& p = unit->GetPos(frame);
	const float sqR = SQUARE(BirthReach(unit->GetCircuitDef()));
	// stand at its nearest gun there, else its nearest factory, else the nearest structure
	const float none = std::numeric_limits<float>::max();
	float hold = -1.f;
	float bestSq[3] = {none, none, none};
	AIFloat3 bestAt[3];
	for (const SAsset& a : assets) {
		const float sq = a.pos.SqDistance2D(p);
		if (sq > sqR) {
			continue;
		}
		hold = std::max(hold, 0.f) + a.gunM + a.prodMps * std::max(arriveS, 0.f);
		const int k = (a.gunM > 0.f) ? 0 : (a.factory ? 1 : 2);
		if (sq < bestSq[k]) {
			bestSq[k] = sq;
			bestAt[k] = a.pos;
		}
	}
	for (int k = 0; k < 3; ++k) {
		if (bestSq[k] < none) {
			at = bestAt[k];
			break;
		}
	}
	return hold;
}

void CMilitaryManager::NoteBirthScript(int kind)
{
	switch (kind) {
		case 0: ++birthStat.wdSkip; break;
		case 1: ++birthStat.consSkip; break;
		case 2: ++birthStat.consRedir; break;
		case 3: ++birthStat.ansSkip; break;
		default: break;
	}
}

std::string CMilitaryManager::StockArmyStat()
{
	std::map<std::string, int> by, air;
	int combat = 0, fliers = 0;
	const bool ourAir = circuit->IsOurAir();
	for (CCircuitUnit* unit : army) {
		if (!circuit->IsCombatDef(unit->GetCircuitDef())) {
			continue;
		}
		const bool ours = ourAir && unit->GetCircuitDef()->IsAbleToFly();
		++(ours ? fliers : combat);
		IUnitTask* task = unit->GetTask();
		std::string key;
		if (task == nullptr) {
			key = "none";
		} else if (unit->IsSquadOwned()) {
			key = (task->GetType() == IUnitTask::Type::IDLE) ? "SQUAD" : "SQUAD_LEAK";
		} else if (task->GetType() == IUnitTask::Type::FIGHTER) {
			key = IFighterTask::FightTypeName(static_cast<int>(static_cast<IFighterTask*>(task)->GetFightType()));
		} else if (task->GetType() == IUnitTask::Type::RETREAT) {
			key = "RETREAT";
		} else if (task->GetType() == IUnitTask::Type::IDLE) {
			key = "IDLE";
		} else {
			key = "t" + utils::int_to_string(static_cast<int>(task->GetType()));
		}
		++(ours ? air : by)[key];
	}
	auto list = [](const std::map<std::string, int>& m) {
		std::string l;
		for (const auto& kv : m) {
			l += (l.empty() ? "" : " ") + kv.first + "=" + utils::int_to_string(kv.second);
		}
		return l;
	};
	std::string s = "units=" + utils::int_to_string(combat) + " tasks=[" + list(by) + "]";
	if (ourAir) {
		s += " our_air=on fliers=" + utils::int_to_string(fliers) + " air_tasks=[" + list(air) + "]";
	}
	return s + " " + circuit->TakeStockLeaks();
}

// DODGING (his 11-06: a friend's bully AI "dodges shots while fighting"). The AI interface shows no projectile,
// so the shot is predicted, not seen: an enemy in LOS whose main weapon reaches us fires a shell that takes
// distance / speed seconds to land, and a unit that can walk its own radius plus half the splash in that time
// steps across the line of fire. The step goes in FRONT of the unit's orders (CMD_INSERT at 0), so the attack
// resumes once it lands; the side alternates so the unit weaves about its spot instead of drifting off it.
// Beams, lightning, rifles and homing missiles are never dodged; a unit gets one step per its own step time.
void CMilitaryManager::DodgeUpdate()
{
	if (circuit->GetTunable("apex_dodge", 0.f) <= 0.f) {
		return;
	}
	const int frame = circuit->GetLastFrame();
	++dodgeStat.passes;
	const std::vector<SEnemyData>& foes = circuit->GetEnemyManager()->GetHostileDatas();
	for (auto& kv : circuit->GetTeamUnits()) {
		CCircuitUnit* unit = kv.second;
		if ((unit == nullptr) || !unit->IsFinished() || !circuit->IsStockCtl(unit)) {
			continue;
		}
		CCircuitDef* cdef = unit->GetCircuitDef();
		if ((cdef == nullptr) || !cdef->IsMobile() || cdef->IsAbleToFly() || cdef->IsBuilder()) {
			continue;
		}
		IUnitTask* task = unit->GetTask();
		const bool jinkOn = circuit->GetTunable("apex_dodge", 0.f) >= 3.f;
		const bool retreating = (task != nullptr) && (task->GetType() == IUnitTask::Type::RETREAT);
		if ((task == nullptr) || ((task->GetType() != IUnitTask::Type::FIGHTER) && !(jinkOn && retreating))) {
			continue;   // an idle unit is not in a fight; a retreat jinks only under mode 3
		}
		SDodge& st = dodgeState[unit->GetId()];
		if (frame < st.nextFrame) {
			continue;
		}
		++dodgeStat.units;
		const AIFloat3& pos = unit->GetPos(frame);
		const float speed = cdef->GetSpeed();   // elmos per second
		const float radius = cdef->GetRadius();
		// mode 2 (his 11-06: "if we are shooting at the enemy we can try moving side to side a little to throw off
		// their shots, since they try to lead targets"): a unit with an enemy inside its own reach weaves against
		// any projectile shooter that reaches it, whether or not it could walk clear of the shell -- the shooter
		// leads our motion, so a turn while the shell flies is a miss. A step of about its own width, one shell's
		// flight long.
		const bool weave = circuit->GetTunable("apex_dodge", 0.f) >= 2.f;
		const float myReach = cdef->GetMaxRange(CCircuitDef::RangeType::LAND) + radius;
		bool shooting = false;
		AIFloat3 tgtPos;
		float tgtD2 = -1.f;
		const SEnemyData* best = nullptr;
		float bestCost = 0.f, bestNeed = 0.f, bestTof = 0.f;
		bool reached = false;
		for (const SEnemyData& e : foes) {
			if (((e.losStatus & SEnemyData::LOS) == 0) || (e.cdef == nullptr) || e.cdef->IsAbleToFly()) {
				continue;
			}
			const float d2 = pos.SqDistance2D(e.pos);
			if (weave && (d2 <= myReach * myReach)) {
				shooting = true;
				if ((tgtD2 < 0.f) || (d2 < tgtD2)) {
					tgtD2 = d2;
					tgtPos = e.pos;
				}
			}
			CWeaponDef* wd = e.cdef->GetWeaponDef();
			if ((wd == nullptr) || !e.cdef->HasSurfToLand()) {
				continue;
			}
			const float reach = wd->GetRange() + radius;
			if (d2 > reach * reach) {
				continue;
			}
			reached = true;
			if (!wd->IsDodgeable()) {
				continue;
			}
			const float tof = std::sqrt(d2) / wd->GetProjSpeed();
			const float need = weave ? std::max(12.f, std::min(radius, 40.f))
					: (radius + 0.5f * wd->GetAoe() + 8.f);
			if (!weave && (speed * tof < need)) {
				continue;
			}
			if (e.cost > bestCost) {
				bestCost = e.cost;
				best = &e;
				bestNeed = need;
				bestTof = tof;
			}
		}
		if (reached) {
			++dodgeStat.inReach;
		}
		if (best == nullptr) {
			continue;
		}
		// MODE 3, A UNIT ON THE MOVE BENDS ITS HEADING (his 11-06: "say we are moving at 270deg we can alter to
		// 290deg and avoid a shot"): the shooter leads our velocity, so a turn of a few degrees while the shell flies
		// moves the impact off us, costs a tank no more than a bot (a 20 degree turn), and keeps the unit going
		// where it was going -- the bend is a short waypoint ahead, then the queue resumes. Walking in and walking
		// home (a retreat) alike.
		if (jinkOn) {
			springai::AIFloat3 vel;
			try {
				vel = unit->GetUnit()->GetVel();   // elmos / frame
			} catch (const std::exception& e) {
				continue;
			}
			const float vNow = std::sqrt(vel.x * vel.x + vel.z * vel.z);
			const float vTopF = std::max(speed, 1.f) / FRAMES_PER_SEC;
			if (vNow > 0.33f * vTopF) {
				const float tof = std::max(0.4f, std::min(bestTof, 1.0f));
				const float turnF = 3641.f / std::max(cdef->GetTurnRate(), 1.f);   // 20 degrees
				if (turnF > tof * FRAMES_PER_SEC * 0.5f) {
					++dodgeStat.slowTurn;
					st.nextFrame = frame + int(FRAMES_PER_SEC * tof);
					continue;
				}
				const float h = std::atan2(vel.z, vel.x) + st.side * 0.35f;
				const float ahead = vNow * FRAMES_PER_SEC * tof + 16.f;
				AIFloat3 to(pos.x + std::cos(h) * ahead, pos.y, pos.z + std::sin(h) * ahead);
				to.x = std::max(16.f, std::min(to.x, float(AIFloat3::maxxpos) - 16.f));
				to.z = std::max(16.f, std::min(to.z, float(AIFloat3::maxzpos) - 16.f));
				st.side = -st.side;
				st.nextFrame = frame + int(FRAMES_PER_SEC * tof) + 3;
				std::vector<float> params = {0.f, float(CMD_MOVE), 0.f, to.x, to.y, to.z};
				try {
					unit->CountCmd(9);
					unit->GetUnit()->ExecuteCustomCommand(CMD_INSERT, std::move(params), UNIT_COMMAND_OPTION_ALT_KEY);
					++dodgeStat.ordered;
					++dodgeStat.jinks;
				} catch (const std::exception& e) {
				}
				continue;
			}
			// a unit standing to shoot is left alone: our own weapons lose accuracy on the move, and the standing
			// weave (mode 2) cost more than it saved (24 pairs: damage efficiency 0.94-1.03 -> 0.83-0.89, kills
			// -2.4k, t -2.2)
			continue;
		}
		if (weave && !shooting) {
			continue;
		}
		++dodgeStat.dodgeable;
		AIFloat3 dir = pos - best->pos;
		dir.y = 0.f;
		const float len = std::sqrt(dir.x * dir.x + dir.z * dir.z);
		if (len < 1.f) {
			continue;
		}
		float step = weave ? bestNeed : (1.6f * bestNeed);
		if (weave) {
			bestTof = std::max(0.4f, std::min(bestTof, 1.0f));
		} else {
			step = std::max(32.f, std::min(step, 120.f));
		}
		// A hull that turns slowly cannot step aside in time (his 11-06: "tracked units cant easily dodge, bots can
		// do it way better"): a unit weaves only if it turns a quarter circle within one step. Bots turn 885-1540
		// a frame (0.35-0.6 s), vehicles 270-650 (0.8-2 s).
		// ...and gets moving (his 11-06: "unit acceleration rate also matters"): from rest it covers the step at its
		// max acceleration until top speed. A gun fixed to the hull ("turret aim speed") must face its target to
		// fire, so a sideways step stops it shooting: such a unit does not weave.
		{
			CWeaponDef* myW = cdef->GetWeaponDef();
			if ((myW != nullptr) && !myW->IsTurret()) {
				++dodgeStat.slowTurn;
				st.nextFrame = frame + FRAMES_PER_SEC * 5;
				continue;
			}
			const float turn90S = 16384.f / std::max(cdef->GetTurnRate(), 1.f) / FRAMES_PER_SEC;
			const float acc = std::max(cdef->GetMaxAcc(), 0.01f);       // elmos / frame^2
			const float vTop = std::max(speed, 1.f) / FRAMES_PER_SEC;    // elmos / frame
			const float dAcc = vTop * vTop / (2.f * acc);
			const float moveF = (step <= dAcc) ? std::sqrt(2.f * step / acc) : (vTop / acc + (step - dAcc) / vTop);
			const float stepS = weave ? bestTof : std::max(step / std::max(speed, 1.f), std::min(bestTof, 1.5f));
			// a weave need not finish its step before the shell lands: the shooter led our old motion, so how far
			// we drift aside in the flight left after turning is the miss; half our width throws it off
			bool slow;
			if (weave) {
				const float leftF = (stepS - turn90S) * FRAMES_PER_SEC;
				const float driftE = (leftF <= 0.f) ? 0.f
						: ((leftF * vTop <= 2.f * dAcc) && (leftF <= vTop / acc)) ? 0.5f * acc * leftF * leftF
						: (dAcc + (leftF - vTop / acc) * vTop);
				slow = driftE < 0.5f * radius;
			} else {
				slow = turn90S + moveF / FRAMES_PER_SEC > stepS;
			}
			if (slow) {
				++dodgeStat.slowTurn;
				st.nextFrame = frame + FRAMES_PER_SEC;
				continue;
			}
		}
		AIFloat3 to(pos.x - dir.z / len * step * st.side, pos.y, pos.z + dir.x / len * step * st.side);
		if (weave && (tgtD2 >= 0.f)) {
			// a step that would leave our range of the nearest enemy we can shoot goes the other way, or not at all
			const float keep = myReach - radius - 8.f;
			if (to.SqDistance2D(tgtPos) > keep * keep) {
				st.side = -st.side;
				to = AIFloat3(pos.x - dir.z / len * step * st.side, pos.y, pos.z + dir.x / len * step * st.side);
				if (to.SqDistance2D(tgtPos) > keep * keep) {
					++dodgeStat.outOfRange;
					st.nextFrame = frame + int(FRAMES_PER_SEC * bestTof);
					continue;
				}
			}
		}
		to.x = std::max(16.f, std::min(to.x, float(AIFloat3::maxxpos) - 16.f));
		to.z = std::max(16.f, std::min(to.z, float(AIFloat3::maxzpos) - 16.f));
		st.side = -st.side;
		// the next step once this one has landed: the walk, never quicker than the shot it answers
		const float walkS = step / std::max(speed, 1.f);
		st.nextFrame = frame + int(FRAMES_PER_SEC * std::max(walkS, std::min(bestTof, 1.5f))) + 3;
		std::vector<float> params = {0.f, float(CMD_MOVE), 0.f, to.x, to.y, to.z};
		try {
			unit->CountCmd(9);
			unit->GetUnit()->ExecuteCustomCommand(CMD_INSERT, std::move(params), UNIT_COMMAND_OPTION_ALT_KEY);
			++dodgeStat.ordered;
		} catch (const std::exception& e) {
		}
	}
	if (frame >= dodgeStat.nextLog) {
		dodgeStat.nextLog = frame + FRAMES_PER_SEC * 60;
		circuit->LOG("apex: dodge-stat t=%i passes=%i checked=%i inReach=%i dodgeable=%i slowTurn=%i ordered=%i jinks=%i outOfRange=%i",
				circuit->GetTeamId(), dodgeStat.passes, dodgeStat.units, dodgeStat.inReach, dodgeStat.dodgeable, dodgeStat.slowTurn,
				dodgeStat.ordered, dodgeStat.jinks, dodgeStat.outOfRange);
		dodgeStat = SDodgeStat{0, 0, 0, 0, 0, dodgeStat.nextLog, 0, 0, 0};
	}
}

void CMilitaryManager::LogBirthStat()
{
	if (circuit->GetTunable("apex_birth_defend", 0.f) <= 0.f) {
		return;
	}
	const SBirthStat& s = birthStat;
	circuit->LOG("apex: birth-defend-stat t=%i born=%i retask=%i hopeless=%i assigned=%i (new=%i joined=%i)"
			" released=%i pulled10s=%i (retreat=%i) wdSkip=%i consolSkip=%i consolRedirect=%i answerSkip=%i",
			circuit->GetTeamId(), s.born, s.retask, s.hopeless, s.created + s.joined, s.created, s.joined,
			s.released, s.pulled + s.pulledRet, s.pulledRet, s.wdSkip, s.consSkip, s.consRedir, s.ansSkip);
}

// Share of energy income the commander's cloak may consume.
#define COMM_CLOAK_SHARE_DEF	0.5f

// The moving cost is what bites: corcom is 100 e/s standing and 1000 e/s moving,
// and CCircuitDef takes the max of the two, so cloak is affordable only above
// 10,000 e/s of income. Below that the commander must show itself; above it,
// the energy is not worth thinking about and it stays hidden all the time --
// a visible commander is the first thing an enemy aims at.
// apexearth: "one of our commanders is just walking back and forth while trying
// to stay cloaked. 1000 energy to move while cloaked... He has no energy now and
// still cloaked." / "when it is late game and we are very rich our commanders
// should always stay cloaked."
bool CMilitaryManager::IsCommCloakWanted(CCircuitUnit* unit) const
{
	CCircuitDef* cdef = unit->GetCircuitDef();
	if (!cdef->IsAbleToCloak()) {
		return false;
	}
	CEconomyManager* economyMgr = circuit->GetEconomyManager();
	// apex: the base going down with its defence beaten (script comship.as):
	// cloaked whenever the energy surplus pays the moving cost, so the drain
	// never eats the bank the D-gun fires from.
	if (IsCommShip()) {
		const bool cloakedNow = unit->GetUnit()->IsCloaked();
		// He stands in a trap (comdecide.as), so the cost is the standing one -- 100 e/s for a
		// commander, against the 1,000 moving that kept him visible (his 10-12).
		// ...but stepping in he walks, and a walking cloak bills the moving cost (1,000 e/s): priced at the
		// standing 100 he cloaked into an energy stall, flipped, and the base starved (radar on: 30 s cloaked by
		// minute 14 per seat against 1 s, most of it walking).
		bool walking = false;
		try {
			const springai::AIFloat3 vel = unit->GetUnit()->GetVel();   // elmos / frame
			walking = (vel.x * vel.x + vel.z * vel.z) > 0.01f;
		} catch (const std::exception& e) {
			walking = true;
		}
		const float cost = walking ? cdef->GetCloakCost() : cdef->GetCloakCostStill();
		const float surplus = economyMgr->GetAvgEnergyIncome() - economyMgr->GetEnergyPull()
				+ (cloakedNow ? cost : 0.f);
		const bool stalledNow = cloakedNow ? (commShipStallTicks >= 3) : economyMgr->IsEnergyStalling();
		return !stalledNow && (surplus >= cost);
	}
	// apex: the share is the whole rule, and 0.1 against the MOVING cost put
	// the bar at 10,000 e/s -- an income most games never reach, so "always
	// cloaked when rich" never happened and commanders stayed visible.
	// Half our energy income is the bar instead: at 2,000 e/s a corcom's
	// 1,000 e/s moving cloak is affordable, which is the state apexearth means
	// by late game. The stall guard above is what stops a poor commander
	// walking around cloaked on an empty bank -- that half still holds.
	const float share = circuit->GetTunable("apex_comm_cloak_share",
			COMM_CLOAK_SHARE_DEF);
	// apex: NOT WITH A FIGHT HE CAN TAKE IN REACH. Cloaked he holds fire (UpdateCommHoldFire), so the
	// rich cloak kept a late commander out of every fight beside him (his 11-11 evocom game: a levelled
	// commander, one of our strongest units, cloaked and silent). Enemies engaging near him drop it --
	// only while our side holds the ground there (the withdraw pass's own odds), so a commander whose
	// death ends the game stays hidden from an army he cannot beat. Once uncloaked he keeps fighting
	// out to a quarter past his reach, so the answer does not flap at the range edge. The comm-ship
	// trap above keeps its own rule, and a retreating commander keeps the hiding a retreat is for.
	const AIFloat3& cpos = unit->GetPos(circuit->GetLastFrame());
	IUnitTask* ctask = unit->GetTask();
	const bool fleeing = (ctask != nullptr) && (ctask->GetType() == IUnitTask::Type::RETREAT);
	if (!fleeing && utils::is_valid(cpos)) {
		const float reach = cdef->GetMaxRange() * (unit->GetUnit()->IsCloaked() ? 1.f : 1.25f);
		if (circuit->GetEnemyManager()->GetEnemyEngagingCostNear(cpos, reach) > 0.f) {
			CInfluenceMap* inflMap = circuit->GetInflMap();
			const float foe = inflMap->GetEnemyInflAt(cpos);
			const float ours = inflMap->GetAllyInflAt(cpos);   // already holds him
			if (foe <= ours * circuit->GetTunable("apex_withdraw_odds", 1.5f)) {
				return false;
			}
		}
	}
	// apex: HYSTERESIS ON BOTH TERMS. An economy running used==produced sits
	// exactly on the stall boundary and flapped this answer 23 times in two
	// minutes (commCloakFlips 6->29, watched live) -- each flap re-issued by
	// the watchdog and the retreat task in good faith. Dropping the cloak
	// needs a SUSTAINED stall (ticks counted in UpdateCommCloak); the cost
	// bar keeps a margin band keyed on the current state so the affordable
	// edge cannot flicker either.
	const bool cloaked = unit->GetUnit()->IsCloaked();
	const float mult = cloaked ? 1.25f : 0.75f;
	const bool stalled = cloaked ? (commCloakStallTicks >= 3)
	                             : economyMgr->IsEnergyStalling();
	return !stalled
			&& (cdef->GetCloakCost() < economyMgr->GetAvgEnergyIncome() * share * mult);
}

// Cloak is switched on once when a unit finishes and nothing outside a retreat
// task ever reconsiders it, so without this the state drifts in both directions:
// a poor commander walks around cloaked with an empty bank, and a rich one that
// was uncloaked once stays visible for the rest of the game.
void CMilitaryManager::UpdateCommCloak()
{
	CCircuitUnit* comm = circuit->GetSetupManager()->GetCommander();
	if ((comm == nullptr) || comm->IsDead() || !comm->GetCircuitDef()->IsAbleToCloak()) {
		return;
	}
	commCloakStallTicks = circuit->GetEconomyManager()->IsEnergyStalling()
			? (commCloakStallTicks + 1) : 0;
	const bool wantCloak = IsCommCloakWanted(comm);
	if (wantCloak != comm->GetUnit()->IsCloaked()) {
		TRY_UNIT(circuit, comm,
			comm->CmdCloak(wantCloak);
		)
	}
}

bool CMilitaryManager::IsCommShip() const
{
	const float at = circuit->ReadTeamValue(circuit->GetTeamId(), "comship", -1.f);
	return (at >= 0.f) && (circuit->GetLastFrame() - (int)at <= FRAMES_PER_SEC * 2);
}

// Each second while the script says the base is going down, and once after,
// handing the cloak back to the standing rule.
void CMilitaryManager::UpdateCommShipCloak()
{
	const bool ship = IsCommShip();
	if (!ship && !commShipCloak) {
		return;
	}
	commShipCloak = ship;
	CCircuitUnit* comm = circuit->GetSetupManager()->GetCommander();
	if ((comm == nullptr) || comm->IsDead() || !comm->GetCircuitDef()->IsAbleToCloak()) {
		return;
	}
	CEconomyManager* economyMgr = circuit->GetEconomyManager();
	commShipStallTicks = economyMgr->IsEnergyStalling() ? (commShipStallTicks + 1) : 0;
	const bool wantCloak = IsCommCloakWanted(comm);
	if (wantCloak != comm->GetUnit()->IsCloaked()) {
		TRY_UNIT(circuit, comm,
			comm->CmdCloak(wantCloak);
		)
		circuit->LOG("apex: com-ship-cloak t=%i on=%d ship=%d e=%.0f inc=%.0f pull=%.0f cost=%.0f",
				circuit->GetTeamId(), wantCloak ? 1 : 0, ship ? 1 : 0, economyMgr->GetEnergyCur(),
				economyMgr->GetAvgEnergyIncome(), economyMgr->GetEnergyPull(),
				comm->GetCircuitDef()->GetCloakCost());
	}
}

// A cloaked commander holds fire (his 10-11: the laser uncloaked him walking in to D-gun);
// the D-gun is a manual-fire order and ignores the fire state. Re-sent each second while
// cloaked because the retreat task sets RETURN on entry.
void CMilitaryManager::UpdateCommHoldFire()
{
	CCircuitUnit* comm = circuit->GetSetupManager()->GetCommander();
	if ((comm == nullptr) || comm->IsDead() || !comm->GetCircuitDef()->IsAbleToCloak()) {
		return;
	}
	const bool cloaked = comm->GetUnit()->IsCloaked();
	if (!cloaked && !commHoldFire) {
		return;
	}
	const bool retreating = (comm->GetTask()->GetType() == IUnitTask::Type::RETREAT);
	TRY_UNIT(circuit, comm,
		comm->CmdSetFireState(cloaked ? CCircuitDef::FireType::HOLD
				: (retreating ? CCircuitDef::FireType::RETURN : comm->GetCircuitDef()->GetFireState()));
	)
	if (cloaked != commHoldFire) {
		circuit->LOG("apex: com-hold-fire t=%i on=%d", circuit->GetTeamId(), cloaked ? 1 : 0);
	}
	commHoldFire = cloaked;
}

void CMilitaryManager::Watchdog()
{
	ZoneScopedN(__PRETTY_FUNCTION__);

	UpdateCommCloak();

	// Where the army stands and on what task: a big army parked at home was watched (his 10-11) and
	// no line said which task held it.
	const AIFloat3& base = circuit->GetSetupManager()->GetBasePos();
	const int frame = circuit->GetLastFrame();
	std::map<std::string, std::pair<int, float>> home;
	float homeM = 0.f, awayM = 0.f;
	for (CCircuitUnit* unit : army) {
		const float m = unit->GetCircuitDef()->GetCostM();
		IUnitTask* task = unit->GetTask();
		if (unit->GetPos(frame).SqDistance2D(base) > SQUARE(2000.f)) {
			awayM += m;
		} else {
			homeM += m;
			std::string key = "t" + std::to_string(static_cast<int>(task->GetType()));
			if (task->GetType() == IUnitTask::Type::FIGHTER) {
				key += "f" + std::to_string(static_cast<int>(static_cast<IFighterTask*>(task)->GetFightType()));
			}
			key += ":" + std::string(unit->GetCircuitDef()->GetDef()->GetName());
			auto& e = home[key];
			e.first += 1;
			e.second += m;
		}
		if (task->GetType() == IUnitTask::Type::PLAYER) {
			continue;
		}
		if (!circuit->GetCallback()->Unit_HasCommands(unit->GetId())) {
			UnitIdle(unit);
		}
	}
	std::vector<std::pair<float, std::string>> top;
	for (auto& kv : home) {
		top.push_back({kv.second.second, kv.first + "x" + std::to_string(kv.second.first)});
	}
	std::sort(top.begin(), top.end(), [](const auto& a, const auto& b) { return a.first > b.first; });
	std::string s;
	for (size_t i = 0; (i < top.size()) && (i < 8); ++i) {
		s += " " + top[i].second;
	}
	circuit->LOG("apex: home-army t=%i home=%.0f away=%.0f |%s", circuit->GetTeamId(), homeM, awayM, s.c_str());
}

void CMilitaryManager::AddArmyCost(CCircuitUnit* unit)
{
	AddResponse(unit);
	armyCost += unit->GetCircuitDef()->GetCostM();
}

void CMilitaryManager::DelArmyCost(CCircuitUnit* unit)
{
	DelResponse(unit);
	armyCost = std::max(armyCost - unit->GetCircuitDef()->GetCostM(), .0f);
}

void CMilitaryManager::PointOfInterest(CEnemyInfo* enemy, int start, int step)
{
	if ((enemy->GetCircuitDef() == nullptr)
		|| (!enemy->GetCircuitDef()->IsMex() && (isEnemyFound || enemy->GetCircuitDef()->IsMobile())))
	{
		return;
	}

	CMetalManager* metalMgr = circuit->GetMetalManager();
	int clusterId = metalMgr->FindNearestCluster(enemy->GetPos());
	if (clusterId < 0) {
		return;
	}

	SScoutPoint& sp = scoutPoints[clusterId];
	sp.scouted = 0;
	if (!isEnemyFound) {
		isEnemyFound = true;
		sp.score++;
		if (!enemy->GetCircuitDef()->IsMex()) {
			return;
		}
	}
	sp.enemyNum += (start > 0) ? 1 : -1;
	if ((sp.enemyNum != ((start > 0) ? 1 : 0))) {
		return;
	}

	std::set<int> visited{clusterId};
	std::vector<std::pair<int, int>> toVisit{std::make_pair(clusterId, start)};  // clusterId, level
	const CMetalData::ClusterGraph& clusterGraph = metalMgr->GetClusterGraph();

	while (!toVisit.empty()) {
		std::pair<int, int> q = toVisit.back();
		toVisit.pop_back();

		SScoutPoint& sp = scoutPoints[q.first];
		sp.scouted = 0;
		sp.score += q.second;

		if (q.second + step == 0) {
			continue;
		}
		CMetalData::ClusterGraph::Node node = clusterGraph.nodeFromId(q.first);
		CMetalData::ClusterGraph::IncEdgeIt edgeIt(clusterGraph, node);
		for (; edgeIt != lemon::INVALID; ++edgeIt) {
			const int childId = clusterGraph.id(clusterGraph.oppositeNode(node, edgeIt));
			if (visited.find(childId) == visited.end()) {
				visited.insert(childId);
				toVisit.emplace_back(childId, q.second + step);
			}
		}
	}
#if 0
	if (circuit->GetTeamId() == 0) {
		for (size_t index = 0; index < scoutPoints.size(); ++index) {
			circuit->GetDrawer()->DeletePointsAndLines(metalMgr->GetClusters()[index].position);
		}
		circuit->GetScheduler()->RunJobAfter(CScheduler::GameJob([this]() {
			for (size_t index = 0; index < scoutPoints.size(); ++index) {
				const SScoutPoint& sp = scoutPoints[index];
				if (sp.score > 0) {
					circuit->GetDrawer()->AddPoint(circuit->GetMetalManager()->GetClusters()[index].position, utils::int_to_string(sp.score).c_str());
				}
			}
		}), FRAMES_PER_SEC);
	}
#endif
}

CDefenceData::SDefPoint* CMilitaryManager::FindClosestDefPoint(const AIFloat3& pos)
{
	int cluster = circuit->GetMetalManager()->FindNearestCluster(pos);
	return (cluster < 0) ? nullptr : FindClosestDefPoint(cluster, pos);
}

CDefenceData::SDefPoint* CMilitaryManager::FindClosestDefPoint(int cluster, const AIFloat3& pos,
		std::function<bool (const CDefenceData::SDefPoint& pnt)> predicate)
{
	if (predicate == nullptr) {
		predicate = [](const CDefenceData::SDefPoint&) { return true; };
	}
	CDefenceData::SDefPoint* closestPoint = nullptr;
	float minDist = std::numeric_limits<float>::max();
	const CDefenceData::DefPoints& points = defence->GetDefPoints();
	const CDefenceData::DefIndices& indices = defence->GetDefIndices(cluster);
	for (int idx : indices) {
		if (!predicate(points[idx])) {
			continue;
		}
		float dist = points[idx].position.SqDistance2D(pos);
		if ((closestPoint == nullptr) || (dist < minDist)) {
			closestPoint = const_cast<CDefenceData::SDefPoint*>(&points[idx]);
			minDist = dist;
		}
	}
	return closestPoint;
}


// apex: the attack threat modifier at runtime, applied to the attack and raid tasks already running too (their margin
// was fixed at creation: an attack task's is 0.8 / mod, a raid's 0.75 / mod), so a plan's switch takes effect at once.
void CMilitaryManager::SetAttackMod(float lo, float hi)
{
	attackMod.min = lo;
	attackMod.len = (hi > lo) ? (hi - lo) : 0.f;
	const float m = (lo > 0.01f) ? lo : 0.01f;
	for (IFighterTask* t : GetTasks(IFighterTask::FightType::ATTACK)) {
		t->SetPowerMod(0.8f / m);
	}
	for (IFighterTask* t : GetTasks(IFighterTask::FightType::RAID)) {
		t->SetPowerMod(0.75f / m);
	}
}

} // namespace circuit
