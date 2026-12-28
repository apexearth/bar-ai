/*
 * TerrainManager.cpp
 *
 *  Created on: Dec 6, 2014
 *      Author: rlcevg
 */

#include "terrain/TerrainManager.h"
#include <unordered_set>
#include <chrono>
#include <set>
#include <tuple>
#include "terrain/BlockRectangle.h"
#include "terrain/BlockCircle.h"
#include "terrain/path/PathFinder.h"
#include "terrain/path/QueryPathWide.h"
#include "map/ThreatMap.h"
#include "map/InfluenceMap.h"
#include "module/EconomyManager.h"
#include "module/BuilderManager.h"  // Only for UpdateAreaUsers
#include "resource/MetalManager.h"
#include "resource/EnergyManager.h"
#include "scheduler/Scheduler.h"
#include "setup/SetupManager.h"
#include "CircuitAI.h"
#include "util/Utils.h"
#include "spring/SpringCallback.h"
#include "util/Profiler.h"
#include "json/json.h"

#include "spring/SpringMap.h"

#include "OOAICallback.h"
#include "WeaponDef.h"
#include "Pathing.h"
#include "MoveData.h"
#include "Log.h"

namespace circuit {

// apex: the team's factory exit paths, one entry per bot (CTerrainManager::PublishBus)
struct SBusShare {
	int version = 0;
	int frame = 0;   // apex: when it was last published
	std::vector<int2> cells;
	std::unordered_set<long long> set;  // apex: cells as z*100000+x
};
static std::map<int, std::map<int, SBusShare>>& TeamBus()
{
	static std::map<int, std::map<int, SBusShare>> bus;
	return bus;
}


using namespace springai;
using namespace terrain;

CTerrainManager::CTerrainManager(CCircuitAI* circuit, CTerrainData* terrainData)
		: circuit(circuit)
		, allyZoneCells(9)
		, terrainData(terrainData)
#ifdef DEBUG_VIS
		, dbgTextureId(-1)
		, sdlWindowId(-1)
		, dbgMap(nullptr)
#endif
{
	ResetBuildFrame();

	CMap* map = circuit->GetMap();
	int mapWidth = map->GetWidth();
	int mapHeight = map->GetHeight();
	blockingMap.columns = mapWidth / 2;  // build-step = 2 * SQUARE_SIZE
	blockingMap.rows = mapHeight / 2;
	SBlockingMap::SBlockCell cell = {0};
	blockingMap.grid.resize(blockingMap.columns * blockingMap.rows, cell);

	blockingMap.columnsLow = mapWidth / (GRID_RATIO_LOW * 2);
	blockingMap.rowsLow = mapHeight / (GRID_RATIO_LOW * 2);
	SBlockingMap::SBlockCellLow cellLow = {0};
	blockingMap.gridLow.resize(blockingMap.columnsLow * blockingMap.rowsLow, cellLow);

	blockingMap.columnsAlly = mapWidth / (GRID_RATIO_ALLY * 2);
	blockingMap.rowsAlly = mapHeight / (GRID_RATIO_ALLY * 2);
	SBlockingMap::SBlockCellAlly cellAlly = {0};
	blockingMap.gridAlly.resize(blockingMap.columnsAlly * blockingMap.rowsAlly, cellAlly);
}

CTerrainManager::~CTerrainManager()
{
	TeamBus()[circuit->GetAllyTeamId()].erase(circuit->GetTeamId());
	for (auto& kv : blockInfos) {
		delete kv.second;
	}

#ifdef DEBUG_VIS
	if (dbgTextureId >= 0) {
		circuit->GetDebugDrawer()->DelOverlayTexture(dbgTextureId);
		circuit->GetDebugDrawer()->DelSDLWindow(sdlWindowId);
		delete[] dbgMap;
	}
#endif
}

void CTerrainManager::InitAnalyzer()
{
	assert(terrainData->IsInitialized());
	terrainData->AnalyzeMap(circuit);

	areaData = terrainData->pAreaData.load();

	ReadConfig();
}

void CTerrainManager::ReadConfig()
{
	/*
	 * Building masks
	 */
	struct SBlockDesc {
		SBlockingMap::StructType structType;
		int structIdx;
		int2 offset;
		int2 yard;
		int radius;
		int radIdx;
		int2 ssize;
		int sizeIdx;
		int ignoreMask;
	};

	const Json::Value& root = circuit->GetSetupManager()->GetConfig();
	const std::string& cfgName = circuit->GetSetupManager()->GetConfigName();
	const Json::Value& block = root["building"];
	SBlockingMap::StructTypes& structTypes = SBlockingMap::GetStructTypes();
	SBlockingMap::StructMasks& structMasks = SBlockingMap::GetStructMasks();
	const std::array<std::string, 2> blockNames = {"rectangle", "circle"};
	enum {RECTANGLE = 0, CIRCLE};
	const std::array<std::string, 2> radNames = {"explosion", "expl_ally"};
	enum {EXPLOSION = 0, EXPL_ALLY};
	minLandPercent = root["select"].get("min_land", 40.0f).asFloat();
	const bool isWaterMap = IsWaterMap();

	const Json::Value& clLand = block["class_land"];
	const Json::Value& clWater = block["class_water"];
	const Json::Value& instance = block["instance"];

	auto readBlockDesc = [this, &cfgName, &structTypes, &structMasks, &blockNames, &radNames]
						 (const char* clName, const Json::Value& cls, SBlockDesc& outDesc)
	{
		const Json::Value& type = cls["type"];
		const std::string& strST = type.get((unsigned)1, "").asString();
		auto it = structTypes.find(strST);
		if (it == structTypes.end()) {
			circuit->LOG("CONFIG %s: '%s' has unknown struct type '%s'", cfgName.c_str(), clName, strST.c_str());
			return false;
		}
		outDesc.structType = it->second;

		outDesc.structIdx = -1;
		const std::string& strBT = type.get((unsigned)0, "").asString();
		for (unsigned i = 0; i < blockNames.size(); ++i) {
			if (strBT == blockNames[i]) {
				outDesc.structIdx = i;
				break;
			}
		}
		if (outDesc.structIdx < 0) {
			circuit->LOG("CONFIG %s: '%s' has unknown block type '%s'", cfgName.c_str(), clName, strBT.c_str());
			return false;
		}

		const Json::Value& offs = cls["offset"];
		outDesc.offset = int2(offs.get((unsigned)0, 0).asInt(), offs.get((unsigned)1, 0).asInt());

		outDesc.radIdx = -1;
		switch (outDesc.structIdx) {
			default:
			case RECTANGLE: {
				const Json::Value& rd = cls["yard"];
				outDesc.yard = int2(rd.get((unsigned)0, 0).asInt(), rd.get((unsigned)1, 0).asInt());
			} break;
			case CIRCLE: {
				const Json::Value& rad = cls["radius"];
				if (rad.empty()) {
					outDesc.radIdx = EXPLOSION;
				} else if (rad.isString()) {
					const std::string& strRad = rad.asString();
					for (unsigned i = 0; i < radNames.size(); ++i) {
						if (strRad == radNames[i]) {
							outDesc.radIdx = i;
							break;
						}
					}
					if (outDesc.radIdx < 0) {
						circuit->LOG("CONFIG %s: '%s' has unknown radius '%s'", cfgName.c_str(), clName, strRad.c_str());
						outDesc.radIdx = EXPLOSION;
					}
				} else {
					outDesc.radius = rad.asInt();
				}
			} break;
		}

		outDesc.sizeIdx = -1;
		const Json::Value& size = cls["size"];
		if (!size.empty()) {
			outDesc.ssize = int2(size.get((unsigned)0, 0).asInt(), size.get((unsigned)1, 0).asInt());
			outDesc.sizeIdx = 0;
		}

		outDesc.ignoreMask = STRUCT_BIT(NONE);
		const Json::Value& ignore = cls["ignore"];
		if (!ignore.empty()) {
			for (const Json::Value& mask : ignore) {
				auto it = structMasks.find(mask.asString());
				if (it == structMasks.end()) {
					circuit->LOG("CONFIG %s: '%s' has unknown ignore type '%s'", cfgName.c_str(), clName, mask.asCString());
				} else {
					outDesc.ignoreMask |= static_cast<SBlockingMap::SM>(it->second);
				}
			}
		} else {
			const Json::Value& notIgnore = cls["not_ignore"];
			if (!notIgnore.empty()) {
				int notIgnoreMask = STRUCT_BIT(NONE);
				for (const Json::Value& mask : notIgnore) {
					auto it = structMasks.find(mask.asString());
					if (it == structMasks.end()) {
						circuit->LOG("CONFIG %s: '%s' has unknown not_ignore type '%s'", cfgName.c_str(), clName, mask.asCString());
					} else {
						notIgnoreMask |= static_cast<SBlockingMap::SM>(it->second);
					}
				}
				outDesc.ignoreMask = STRUCT_BIT(ALL) & ~notIgnoreMask;
			}
		}

		return true;
	};

	auto createBlockInfo = [this](SBlockDesc& blockDesc, UnitDef* def) {
		if (blockDesc.sizeIdx < 0) {
			blockDesc.ssize = int2(def->GetXSize() / 2, def->GetZSize() / 2);
		}

		IBlockMask* blocker;
		switch (blockDesc.structIdx) {
			default:
			case RECTANGLE: {
				int2 bsize = blockDesc.ssize + blockDesc.yard;
				blocker = new CBlockRectangle(blockDesc.offset, bsize, blockDesc.ssize, blockDesc.structType, blockDesc.ignoreMask);
			} break;
			case CIRCLE: {
				switch (blockDesc.radIdx) {
					case EXPLOSION: {
						WeaponDef* wpDef = def->GetDeathExplosion();
						blockDesc.radius = wpDef->GetAreaOfEffect() / (SQUARE_SIZE * 2);
						delete wpDef;
					} break;
					case EXPL_ALLY: {
						WeaponDef* wpDef = def->GetDeathExplosion();
						blockDesc.radius = wpDef->GetAreaOfEffect() / (SQUARE_SIZE * 2);
						// [radius ~ 1 player ; radius/2 ~ 4+ players]
						blockDesc.radius -= blockDesc.radius / 6 * (std::min(circuit->GetAllyTeam()->GetSize(), 4) - 1);
						delete wpDef;
					} break;
					default: break;
				}
				blocker = new CBlockCircle(blockDesc.offset, blockDesc.radius, blockDesc.ssize, blockDesc.structType, blockDesc.ignoreMask);
			} break;
		}
		return blocker;
	};

	for (const std::string& clName : instance.getMemberNames()) {
		Json::Value cls = isWaterMap ? clWater[clName] : Json::Value::nullSingleton();
		if (cls.empty()) {
			cls = clLand[clName];
			if (cls.empty()) {
				circuit->LOG("CONFIG %s: unknown instances of class '%s'", cfgName.c_str(), clName.c_str());
				continue;
			}
		}

		SBlockDesc blockDesc;
		if (!readBlockDesc(clName.c_str(), cls, blockDesc)) {
			continue;
		}

		const Json::Value& defNames = instance[clName];
		for (const Json::Value& def : defNames) {
			CCircuitDef* cdef = circuit->GetCircuitDef(def.asCString());
			if (cdef == nullptr) {
				circuit->LOG("CONFIG %s: has unknown UnitDef '%s'", cfgName.c_str(), def.asCString());
				continue;
			}

			if (blockInfos.find(cdef->GetId()) != blockInfos.end()) {
				circuit->LOG("CONFIG %s: ignored block_map duplicate of '%s'", cfgName.c_str(), def.asCString());
				continue;
			}

			blockInfos[cdef->GetId()] = createBlockInfo(blockDesc, cdef->GetDef());
		}
	}

	SBlockDesc blockDesc;
	const char* defName = "_default_";
	if (readBlockDesc(defName, clLand[defName], blockDesc)) {
		for (CCircuitDef& cdef : circuit->GetCircuitDefs()) {
			if (!cdef.IsMobile() && (blockInfos.find(cdef.GetId()) == blockInfos.end())) {
				blockInfos[cdef.GetId()] = createBlockInfo(blockDesc, cdef.GetDef());
			}
		}
	}
}

void CTerrainManager::Init()
{
	const CMetalData::Metals& mspots = circuit->GetMetalManager()->GetSpots();
	CCircuitDef* cdef = circuit->GetEconomyManager()->GetSideInfo().mexDef;
	int xsize, zsize;
	auto it = blockInfos.find(cdef->GetId());
	if (it != blockInfos.end()) {
		xsize = it->second->GetXSize();
		zsize = it->second->GetZSize();
	} else {
		xsize = cdef->GetDef()->GetXSize() / 2;
		zsize = cdef->GetDef()->GetZSize() / 2;
	}
	int notIgnoreMask = ~STRUCT_BIT(MEX);  // all except mex
	for (auto& spot : mspots) {
		const AIFloat3 pos = Pos2BuildPos(cdef, spot.position, UNIT_FACING_SOUTH);
		const int x1 = int(pos.x / (SQUARE_SIZE << 1)) - (xsize >> 1), x2 = x1 + xsize;
		const int z1 = int(pos.z / (SQUARE_SIZE << 1)) - (zsize >> 1), z2 = z1 + zsize;
		int2 m1(x1, z1);
		int2 m2(x2, z2);
		blockingMap.Bound(m1, m2);
		for (int z = m1.y; z < m2.y; ++z) {
			for (int x = m1.x; x < m2.x; ++x) {
				blockingMap.MarkBlocker(x, z, SBlockingMap::StructType::MEX, notIgnoreMask);
			}
		}
	}

	const CEnergyData::Geos& espots = circuit->GetEnergyManager()->GetSpots();
	cdef = circuit->GetEconomyManager()->GetSideInfo().geoDef;
	it = blockInfos.find(cdef->GetId());
	if (it != blockInfos.end()) {
		xsize = it->second->GetXSize();
		zsize = it->second->GetZSize();
	} else {
		xsize = cdef->GetDef()->GetXSize() / 2;
		zsize = cdef->GetDef()->GetZSize() / 2;
	}
	notIgnoreMask = ~STRUCT_BIT(GEO);  // all except geo
	for (auto& spot : espots) {
		const AIFloat3 pos = Pos2BuildPos(cdef, spot, UNIT_FACING_SOUTH);
		const int x1 = int(pos.x / (SQUARE_SIZE << 1)) - (xsize >> 1), x2 = x1 + xsize;
		const int z1 = int(pos.z / (SQUARE_SIZE << 1)) - (zsize >> 1), z2 = z1 + zsize;
		int2 m1(x1, z1);
		int2 m2(x2, z2);
		blockingMap.Bound(m1, m2);
		for (int z = m1.y; z < m2.y; ++z) {
			for (int x = m1.x; x < m2.x; ++x) {
				blockingMap.MarkBlocker(x, z, SBlockingMap::StructType::GEO, notIgnoreMask);
			}
		}
	}

	// Mark edges of the map
	notIgnoreMask = STRUCT_BIT(NONE);
	for (int j = 0; j < 4; ++j) {
		for (int i = 5; i < blockingMap.columns - 5; ++i) {
			blockingMap.MarkBlocker(i, j, SBlockingMap::StructType::TERRA, notIgnoreMask);
			blockingMap.MarkBlocker(i, blockingMap.rows - j - 1, SBlockingMap::StructType::TERRA, notIgnoreMask);
		}
	}
	for (int j = 5; j < blockingMap.rows - 5; ++j) {
		for (int i = 0; i < 4; ++i) {
			blockingMap.MarkBlocker(i, j, SBlockingMap::StructType::TERRA, notIgnoreMask);
			blockingMap.MarkBlocker(blockingMap.columns - i - 1, j, SBlockingMap::StructType::TERRA, notIgnoreMask);
		}
	}
}

void CTerrainManager::AddBlocker(CCircuitDef* cdef, const AIFloat3& pos, int facing, bool isOffset)
{
	AIFloat3 newPos = pos;
	if (isOffset) {
		newPos += cdef->GetMidPosOffset(facing);
	}

	SStructure building = {-1, cdef, newPos, facing};
	MarkBlocker(building, true);
	NoteExitHit(cdef, newPos, facing, isOffset);   // isOffset: a standing unit's mark (BuilderManager, FactoryManager)

#ifdef DEBUG_VIS
	UpdateVis();
#endif
}

void CTerrainManager::DelBlocker(CCircuitDef* cdef, const AIFloat3& pos, int facing, bool isOffset)
{
	AIFloat3 newPos = pos;
	if (isOffset) {
		newPos += cdef->GetMidPosOffset(facing);
	}

	SStructure building = {-1, cdef, newPos, facing};
	MarkBlocker(building, false);

#ifdef DEBUG_VIS
	UpdateVis();
#endif
}

bool CTerrainManager::IsObstruct(const AIFloat3& pos) const
{
	const int x = int(pos.x + 0.5f) / (SQUARE_SIZE * 2);
	const int z = int(pos.z + 0.5f) / (SQUARE_SIZE * 2);

	return blockingMap.IsStruct(x, z);
}

//AIFloat3 CTerrainManager::CheckObstruct(CCircuitUnit* unit) const
//{
//	/*
//	 * Check 4 directions WRT unit radius and find shortest direction out of struct
//	 */
//	// FIXME: false positives on solars: no way to distinguish between plan and building.
//	//        Short path out of struct isn't towards build-target or in free space -
//	//        may stuck going back and forth between 2 close buildings.
//	if (unit->GetCircuitDef()->GetMobileId() < 0) {
//		return -RgtVector;
//	}
//
//	const AIFloat3& pos = unit->GetPos(circuit->GetLastFrame());
//	const int2 c(int(pos.x + 0.5f) / (SQUARE_SIZE * 2), int(pos.z + 0.5f) / (SQUARE_SIZE * 2));
//	const int radius = unit->GetCircuitDef()->GetRadius() / (SQUARE_SIZE * 2);
//	const std::array<int2, 4> exts = {
//		int2(0, radius),  // UNIT_FACING_SOUTH
//		int2(radius, 0),  // UNIT_FACING_EAST
//		int2(0, -radius),  // UNIT_FACING_NORTH
//		int2(-radius, 0)  // UNIT_FACING_WEST
//	};
//	const std::array<int2, 4> dirs = {
//		int2(0, -1),  // UNIT_FACING_SOUTH
//		int2(-1, 0),  // UNIT_FACING_EAST
//		int2(0, 1),  // UNIT_FACING_NORTH
//		int2(1, 0)  // UNIT_FACING_WEST
//	};
//
//	std::array<int2, 4> cs = {
//		c + exts[UNIT_FACING_SOUTH],
//		c + exts[UNIT_FACING_EAST],
//		c + exts[UNIT_FACING_NORTH],
//		c + exts[UNIT_FACING_WEST]
//	};
//	std::vector<int> facings;
//	facings.reserve(4);
//	for (int facing = 0; facing < 4; ++facing) {
//		const int2 t = cs[facing];
//		if (blockingMap.IsInBounds(t.x, t.y) && blockingMap.IsStruct(t.x, t.y)) {
//			facings.push_back(facing);
//		}
//	}
//	if (facings.empty()) {
//		return -RgtVector;
//	}
//
//	int facing = UNIT_NO_FACING;
//	int numTry = 0;
//	constexpr int NUM_TRIES = 32;
//	do {
//		for (int f : facings) {
//			const int2 t = (cs[f] += dirs[f]);
//			if (blockingMap.IsInBounds(t.x, t.y) && !blockingMap.IsStruct(t.x, t.y)) {
//				facing = f;
//				break;
//			}
//		}
//	} while ((facing == UNIT_NO_FACING) && (++numTry < NUM_TRIES));
//
//	const int2 t = cs[facing] - exts[facing] + dirs[facing];  // +dirs[facing] is slack, engine ignores short move-order
//	if ((numTry >= NUM_TRIES) || !blockingMap.IsInBounds(t.x, t.y)) {
//		return utils::get_radial_pos(pos, 64.f);
//	}
//
//	return AIFloat3(t.x * (SQUARE_SIZE * 2) + SQUARE_SIZE, 0, t.y * (SQUARE_SIZE * 2) + SQUARE_SIZE);
//}

void CTerrainManager::AddBusPath(CCircuitUnit* unit, const AIFloat3& toPos, CCircuitDef* mobileDef)
{
	AIFloat3 startPos = unit->GetPos(circuit->GetLastFrame());
	bool isOK;
	SArea* area;
	std::tie(area, isOK) = GetCurrentMapArea(mobileDef, startPos);
	if (!isOK) {
		return;
	}
	const int iS = GetSectorIndex(toPos);
	// FIXME: altitude works only for armcom (amphibious) move-type;
	//        create additional for land, and for water?
	constexpr int altitude = 4 * 2 * ALTITUDE_SCALE;  // 4 - tiles in sector, side
	SAreaSector* CAS = GetClosestSectorWithAltitude(area, iS, altitude);
	if (CAS == nullptr) {
		return;
	}

	AIFloat3 sectorStep;
	switch (unit->GetUnit()->GetBuildingFacing()) {
		default:
		case UNIT_FACING_SOUTH: {
			// FIXME: startPos is aimpoint, not center
			const int edgeZH = unit->GetCircuitDef()->GetDef()->GetZSize() * (SQUARE_SIZE / 2) + SQUARE_SIZE * 5;
			sectorStep = AIFloat3(0.f, 0.f, GetConvertStoP());
			startPos += AIFloat3(0.f, 0.f, edgeZH);
		} break;
		case UNIT_FACING_EAST: {
			const int edgeXH = unit->GetCircuitDef()->GetDef()->GetXSize() * (SQUARE_SIZE / 2) + SQUARE_SIZE * 5;
			sectorStep = AIFloat3(GetConvertStoP(), 0.f, 0.f);
			startPos += AIFloat3(edgeXH, 0.f, 0.f);
		} break;
		case UNIT_FACING_NORTH: {
			const int edgeZH = unit->GetCircuitDef()->GetDef()->GetZSize() * (SQUARE_SIZE / 2) + SQUARE_SIZE * 5;
			sectorStep = AIFloat3(0.f, 0.f, -GetConvertStoP());
			startPos += AIFloat3(0.f, 0.f, -edgeZH);
		} break;
		case UNIT_FACING_WEST: {
			const int edgeXH = unit->GetCircuitDef()->GetDef()->GetXSize() * (SQUARE_SIZE / 2) + SQUARE_SIZE * 5;
			sectorStep = AIFloat3(-GetConvertStoP(), 0.f, 0.f);
			startPos += AIFloat3(-edgeXH, 0.f, 0.f);
		} break;
	}
	if (!utils::is_in_map(startPos) || !CanMoveToPos(area, startPos)) {
		startPos -= sectorStep;
	}

	const AIFloat3& endPos = CAS->S->position;

	// NOTE: heuristic in micropather may lead not to closest node, but a bit further,
	//       as it tests only single end-node.
	//       Reduce end-nodes in half (interleave) and test manhattan distance to each?
	IndexVec targets;
	for (const auto& kv : busPath) {
		if (kv.second.pPath != nullptr) {
			// targets will have many duplicates, but performance hit shouldn't
			// worth an effort to store additional array of only unique sectors
			// @see FillParentBusNodes
			auto startIt = kv.second.pPath->path.begin();
			const int dist = 1024 / GetConvertStoP();  // 1024 / 32|64|128
			// TODO: Better to advance from closest point, then dist can be halved
			std::advance(startIt, std::min<int>(dist, kv.second.pPath->path.size()));
			targets.insert(targets.end(), startIt, kv.second.pPath->path.end());
		}
	}

	FactoryPathQuery& fpq = busQueries[unit];
	fpq.mobileDef = mobileDef;
	fpq.startPos = startPos;
	fpq.endPos = endPos;
	fpq.targets = std::move(targets);
	busPath[unit] = {nullptr, 0, startPos, endPos, mobileDef};
}

void CTerrainManager::DelBusPath(CCircuitUnit* unit)
{
	auto it = busPath.find(unit);
	if (it == busPath.end()) {
		return;
	}

	if (it->second.pPath != nullptr) {
		// TODO: Path for new factories contains only part that connects to 1st built path.
		//       Hence removing it leaves others with short leftover.
		//       Place it to AllyTeam and count or copy common path nodes.
		CPathFinder* pathfinder = circuit->GetPathfinder();
		const int granularity = pathfinder->GetSquareSize() / (SQUARE_SIZE * 2);
		const int howWide = it->second.howWide;
		const int squares = howWide * granularity;
		for (int index : it->second.pPath->path) {
			int ix, iz;
			pathfinder->PathIndex2PathXY(index, &ix, &iz);

			ix = ix * granularity + granularity / 2;
			iz = iz * granularity + granularity / 2;
			int2 m1 = (howWide & 1) ? int2(ix - squares / 2, iz - squares / 2)
					: int2(ix - (squares - granularity) / 2, iz - (squares - granularity) / 2);
			int2 m2 = (howWide & 1) ? int2(ix + squares / 2, iz + squares / 2)
					: int2(ix + (squares + granularity) / 2, iz + (squares + granularity) / 2);
			blockingMap.Bound(m1, m2);
			for (int z = m1.y; z < m2.y; ++z) {
				for (int x = m1.x; x < m2.x; ++x) {
					blockingMap.DelBlocker(x, z, SBlockingMap::StructType::TERRA);
				}
			}
		}
	}
	busPath.erase(it);
	busQueries.erase(unit);
	PublishBus();
}

AIFloat3 CTerrainManager::GetBusPos(CCircuitDef* facDef, const AIFloat3& pos, int& outFacing)
{
	outFacing = UNIT_NO_FACING;

	CCircuitUnit* unit = nullptr;
	CPathInfo* pathInfo = nullptr;
	const int frame = circuit->GetLastFrame();
	float minSqDist = std::numeric_limits<float>::max();
	for (auto& kv : busPath) {
		const float sqDist = kv.first->GetPos(frame).SqDistance2D(pos);
		if ((minSqDist > sqDist) && (kv.second.pPath != nullptr)) {
			minSqDist = sqDist;
			unit = kv.first;
			pathInfo = kv.second.pPath.get();
		}
	}
	if ((unit == nullptr) || pathInfo->path.empty()) {
		return pos;
	}

	// TODO: make sorted offsets pattern for this specific case, instead of circle.
	// After reclaiming old eco there could be blocked position for T3 in the back.
	// a) use max howWide all the time?
	// b) pre-occupy place for T2 and T3, as current "build along path" moves factory closer to front?
	CPathFinder* pathfinder = circuit->GetPathfinder();
	const int incr = std::max(1, 128 / GetConvertStoP());  // convertStoP ~= 32, 64, 128
	const int maxIdx = std::min<int>(pathInfo->path.size(), 32 * incr);
	AIFloat3 prevPos = pathfinder->PathIndex2Pos(pathInfo->path[0]);
	const int zElmoSize = facDef->GetDef()->GetZSize() * SQUARE_SIZE;
	const float searchRadius = std::max(zElmoSize / 2 + SQUARE_SIZE * 2, GetConvertStoP());
	const std::array<AIFloat3, 4> faceOffs = {
		AIFloat3(0, 0, -(GetConvertStoP() * incr + zElmoSize) / 2),  // UNIT_FACING_SOUTH
		AIFloat3(-(GetConvertStoP() * incr + zElmoSize) / 2, 0, 0),  // UNIT_FACING_EAST
		AIFloat3(0, 0, (GetConvertStoP() * incr + zElmoSize) / 2),  // UNIT_FACING_NORTH
		AIFloat3((GetConvertStoP() * incr + zElmoSize) / 2, 0, 0)  // UNIT_FACING_WEST
	};
	for (int index = incr; index < maxIdx; index += incr) {
		const AIFloat3& pathPos = pathfinder->PathIndex2Pos(pathInfo->path[index]);
		std::array<int, 2> testFaces;
		if (std::fabs(pathPos.x - prevPos.x) > std::fabs(pathPos.z - prevPos.z)) {
			testFaces = {UNIT_FACING_SOUTH, UNIT_FACING_NORTH};
		} else {
			testFaces = {UNIT_FACING_EAST, UNIT_FACING_WEST};
		}
		for (int facing : testFaces) {
			AIFloat3 buildPos = pathPos + faceOffs[facing];
			CTerrainManager::CorrectPosition(buildPos);
			buildPos = FindBuildSite(facDef, buildPos, searchRadius, facing, false, true);
			if (utils::is_valid(buildPos)) {
				outFacing = facing;
				return buildPos;
			}
		}
		prevPos = pathPos;
	}
	return pos;
}

bool CTerrainManager::SiteSafe(CCircuitDef* cdef, const AIFloat3& pos)
{
	if (circuit->GetThreatMap()->GetBuilderThreatAt(pos) > THREAT_MIN) {
		++siteStat.threat;
		return false;
	}
	if (!CanBeBuiltAt(cdef, pos)) {
		++siteStat.ground;
		return false;
	}
	return true;
}

bool CTerrainManager::SiteOpen(CCircuitDef* cdef, UnitDef* unitDef, CMap* map, const AIFloat3& pos, int facing,
		const TerrainPredicate* preTest)
{
	if ((preTest != nullptr) && !(*preTest)(pos)) {
		++siteStat.task;
		return false;
	}
	if (!map->IsPossibleToBuildAt(unitDef, pos, facing)) {
		++siteStat.engine;
		return false;
	}
	if (ZoneRefuses(cdef, pos, facing)) {
		++siteStat.zone;
		return false;
	}
	return true;
}

AIFloat3 CTerrainManager::FindBuildSite(CCircuitDef* cdef, const AIFloat3& pos,
		float searchRadius, int facing, bool isIgnore, bool isHighRes)
{
	TerrainPredicate predicate = [](const AIFloat3& p) {
		return true;
	};
	return FindBuildSite(cdef, pos, searchRadius, facing, predicate, isIgnore, isHighRes);
}

AIFloat3 CTerrainManager::FindBuildSite(CCircuitDef* cdef, const AIFloat3& pos,
		float searchRadius, int facing, TerrainPredicate& predicate, bool isIgnore, bool isHighRes, const TerrainPredicate* preTest)
{
	ZoneScoped;
	CScheduler::STimed timed(circuit->GetScheduler().get(), "c.site");

	if (circuit->IsAllyAware()) {
		MarkAllyBuildings();
	}

	auto search = blockInfos.find(cdef->GetId());
	if (search != blockInfos.end()) {
		IBlockMask* mask = search->second;
		int xmsize = mask->GetXSize();
		int zmsize = mask->GetZSize();
		if (!isHighRes && (searchRadius > SQUARE_SIZE * 2 * 100 || xmsize * zmsize > GRID_RATIO_LOW * GRID_RATIO_LOW * 4)) {
			return FindBuildSiteByMaskLow(cdef, pos, searchRadius, facing, mask, predicate, preTest);
		}
		return FindBuildSiteByMask(cdef, pos, searchRadius, facing, mask, predicate, preTest);
	}

	if (searchRadius > SQUARE_SIZE * 2 * 100) {
		return FindBuildSiteLow(cdef, pos, searchRadius, facing, predicate, preTest);  // isIgnore = false
	}

	/*
	 * Default FindBuildSite
	 */
	UnitDef* unitDef = cdef->GetDef();
	const int xsize = (((facing & 1) == 0) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;
	const int zsize = (((facing & 1) == 1) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;

	const SBlockingMap::SM notIgnore = static_cast<SBlockingMap::SM>(
		isIgnore ? SBlockingMap::StructMask::NONE : SBlockingMap::StructMask::ALL
	);
	auto isOpenSite = [this, notIgnore](const int2& s1, const int2& s2) {
		for (int z = s1.y; z < s2.y; ++z) {
			for (int x = s1.x; x < s2.x; ++x) {
				if (blockingMap.IsBlocked(x, z, notIgnore)) {
					return false;
				}
			}
		}
		return true;
	};

	const int endr = (int)(searchRadius / (SQUARE_SIZE * 2));
	const std::vector<SSearchOffset>& ofs = GetSearchOffsetTable(endr);

	const int cornerX1 = int(pos.x / (SQUARE_SIZE * 2)) - (xsize / 2);
	const int cornerZ1 = int(pos.z / (SQUARE_SIZE * 2)) - (zsize / 2);

	AIFloat3 probePos(ZeroVector);
	CMap* map = circuit->GetMap();

	for (int so = 0; so < endr * endr * 4; so++) {
		int2 s1(cornerX1 + ofs[so].dx, cornerZ1 + ofs[so].dy);
		int2 s2(    s1.x + xsize,          s1.y + zsize);
		if (!blockingMap.IsInBounds(s1, s2) || !isOpenSite(s1, s2)) {
			++siteStat.taken;
			continue;
		}

		probePos.x = (s1.x + s2.x) * SQUARE_SIZE;
		probePos.z = (s1.y + s2.y) * SQUARE_SIZE;
		if (SiteSafe(cdef, probePos) && SiteOpen(cdef, unitDef, map, probePos, facing, preTest)) {
			probePos.y = map->GetElevationAt(probePos.x, probePos.z);
			if (predicate(probePos)) {
				return probePos;
			}
		}
	}

	return -RgtVector;
}

//AIFloat3 CTerrainManager::FindSpringBuildSite(CCircuitDef* cdef, const AIFloat3& pos, float searchRadius, int facing)
//{
//	return circuit->GetMap()->FindClosestBuildSite(cdef->GetDef(), pos, searchRadius, 0, facing);
//}

void CTerrainManager::DoLineOfDef(const AIFloat3& start, const AIFloat3& end, CCircuitDef* buildDef,
		std::function<void (const AIFloat3& pos, CCircuitDef* buildDef)> exec) const
{
	const AIFloat3 delta = end - start;
	float xsize, zsize;

	auto search = blockInfos.find(buildDef->GetId());
	if (search != blockInfos.end()) {
		xsize = search->second->GetXSize() * 2 * SQUARE_SIZE;
		zsize = search->second->GetZSize() * 2 * SQUARE_SIZE;
	} else {
		xsize = buildDef->GetDef()->GetXSize() * SQUARE_SIZE;
		zsize = buildDef->GetDef()->GetZSize() * SQUARE_SIZE;
	}
	// NOTE: Ignore facing for simplicity, hence turn rectangles into squares
	xsize = zsize = std::max(xsize, zsize);

	const int xnum = (int)((math::fabs(delta.x) + xsize * 1.4f) / xsize);
	const int znum = (int)((math::fabs(delta.z) + zsize * 1.4f) / zsize);

	float xstep = (int)((0 < delta.x) ? xsize : -xsize);
	float zstep = (int)((0 < delta.z) ? zsize : -zsize);

	const bool xDominatesZ = (math::fabs(delta.x) > math::fabs(delta.z));

	if (xDominatesZ) {
		zstep = xstep * delta.z / (delta.x ? delta.x : 1);
	} else {
		xstep = zstep * delta.x / (delta.z ? delta.z : 1);
	}

	int n = xDominatesZ ? xnum : znum, x = start.x, z = start.z;
	for (int i = 0; i < n; ++i) {
		exec(AIFloat3(x, 0.f, z), buildDef);

		x += xstep;
		z += zstep;
	}
}

const SBlockingMap& CTerrainManager::GetBlockingMap()
{
	if (circuit->IsAllyAware()) {
		MarkAllyBuildings();
	}
	return blockingMap;
}

bool CTerrainManager::IsZoneAlly(const AIFloat3& pos) const
{
	const int x = int(pos.x) / (GRID_RATIO_ALLY * BUILD_SQUARE_SIZE);
	const int z = int(pos.z) / (GRID_RATIO_ALLY * BUILD_SQUARE_SIZE);
	return blockingMap.IsZoneAlly(x, z);
}

float CTerrainManager::SetAllyZoneRange(float range)
{
	allyZoneCells = circuit->IsAllyBaseAvoid() ? int(range * 2) / (GRID_RATIO_ALLY * BUILD_SQUARE_SIZE) : 0;
	return allyZoneCells * GRID_RATIO_ALLY * BUILD_SQUARE_SIZE / 2;
}

bool CTerrainManager::ResignAllyBuilding(CCircuitUnit* unit)
{
	auto it = markedAllies.cbegin();
	while (it != markedAllies.cend()) {
		if (it->unitId == unit->GetId()) {
			markedAllies.erase(it);
			return true;
		}
		++it;
	}
	return false;
}

void CTerrainManager::ApplyAuthority()
{
	for (SStructure& building : markedAllies) {
		building.cdef = circuit->GetCircuitDef(building.cdef->GetId());
	}
}

// apex: ONE SET OF FACTORY EXIT PATHS FOR THE TEAM (his 10-30 crowd game: a teammate's AA shut a T2 lab's way out;
// 27 anti-air, ~100 converters and ~300 nano turrets went up within 320 of a teammate's plant). Each bot keeps its own
// factories' paths as TERRA blockers; every bot of the same ally team in this process now marks the others' too, so the
// placement rules that refuse a bot's own exit path refuse a teammate's.
void CTerrainManager::BusCells(const CPathInfo* pathInfo, int howWide, std::vector<int2>& out)
{
	if (pathInfo == nullptr) {
		return;
	}
	CPathFinder* pathfinder = circuit->GetPathfinder();
	const int granularity = pathfinder->GetSquareSize() / (SQUARE_SIZE * 2);
	const int squares = howWide * granularity;
	for (int index : pathInfo->path) {
		int ix, iz;
		pathfinder->PathIndex2PathXY(index, &ix, &iz);
		ix = ix * granularity + granularity / 2;
		iz = iz * granularity + granularity / 2;
		int2 m1 = (howWide & 1) ? int2(ix - squares / 2, iz - squares / 2)
				: int2(ix - (squares - granularity) / 2, iz - (squares - granularity) / 2);
		int2 m2 = (howWide & 1) ? int2(ix + squares / 2, iz + squares / 2)
				: int2(ix + (squares + granularity) / 2, iz + (squares + granularity) / 2);
		blockingMap.Bound(m1, m2);
		for (int z = m1.y; z < m2.y; ++z) {
			for (int x = m1.x; x < m2.x; ++x) {
				out.push_back(int2(x, z));
			}
		}
	}
}

void CTerrainManager::PublishBus()
{
	SBusShare& s = TeamBus()[circuit->GetAllyTeamId()][circuit->GetTeamId()];
	s.cells.clear();
	s.set.clear();
	for (const auto& kv : busPath) {
		std::vector<int2> one;
		BusCells(kv.second.pPath.get(), kv.second.howWide, one);
		NotePathOnStructs(kv.first, one);
		s.cells.insert(s.cells.end(), one.begin(), one.end());
	}
	for (const int2& p : s.cells) {
		s.set.insert((long long)p.y * 100000LL + p.x);
	}
	++s.version;
	s.frame = circuit->GetLastFrame();
}

void CTerrainManager::SyncAllyBus()
{
	auto it = TeamBus().find(circuit->GetAllyTeamId());
	const int me = circuit->GetTeamId();
	// a teammate that left: its cells come off
	for (auto ai = busApplied.begin(); ai != busApplied.end(); ) {
		if ((it == TeamBus().end()) || (it->second.find(ai->first) == it->second.end())) {
			for (const int2& p : ai->second.second) {
				blockingMap.DelBlocker(p.x, p.y, SBlockingMap::StructType::TERRA);
			}
			ai = busApplied.erase(ai);
		} else {
			++ai;
		}
	}
	if (it == TeamBus().end()) {
		return;
	}
	for (const auto& kv : it->second) {
		if (kv.first == me) {
			continue;
		}
		auto& applied = busApplied[kv.first];
		if (applied.first == kv.second.version) {
			continue;
		}
		for (const int2& p : applied.second) {
			blockingMap.DelBlocker(p.x, p.y, SBlockingMap::StructType::TERRA);
		}
		for (const int2& p : kv.second.cells) {
			blockingMap.AddBlocker(p.x, p.y, SBlockingMap::StructType::TERRA);
		}
		applied.first = kv.second.version;
		applied.second = kv.second.cells;
	}
}

// apex: A BUILDING ON A FACTORY'S EXIT PATH, OURS OR A TEAMMATE'S (his 10-30: "do proper diagnostic logging so you can
// find these issues without guessing"). Its body cells against every bot's published bus cells; logged once per site.
void CTerrainManager::NoteExitHit(CCircuitDef* cdef, const AIFloat3& pos, int facing, bool standing)
{
	if ((cdef == nullptr) || cdef->IsMobile() || !utils::is_valid(pos)) {
		return;
	}
	auto it = TeamBus().find(circuit->GetAllyTeamId());
	if (it == TeamBus().end()) {
		return;
	}
	static std::set<std::tuple<int, int, int, int>> seen;
	const auto key = std::make_tuple(circuit->GetTeamId() * 2 + (standing ? 1 : 0), cdef->GetId(), int(pos.x) / 16,
			int(pos.z) / 16);
	if (seen.count(key) > 0) {
		return;
	}
	std::vector<std::pair<int2, char>> cells;
	int notIgnore = 0, typeMask = 0;
	MaskCells(cdef, pos, facing, cells, notIgnore, typeMask);
	for (const auto& kv : it->second) {
		int n = 0;
		for (const auto& c : cells) {
			if ((c.second == 2) && (kv.second.set.count((long long)c.first.y * 100000LL + c.first.x) > 0)) {
				++n;
			}
		}
		if (n > 0) {
			seen.insert(key);
			const bool ignoresTerra = (notIgnore & STRUCT_BIT(TERRA)) == 0;
			// when=site: the site search chose it with that path in the map (or the def ignores paths); when=standing:
			// the building was marked as it stood, and pathAge says whether the path is newer than the building
			circuit->LOG("apex: exitblock t=%i %s at=%.0f,%.0f path-of=t%i cells=%i when=%s pathAge=%i ignoresTerra=%i synced=%i",
					circuit->GetTeamId(), cdef->GetDef()->GetName(), pos.x, pos.z, kv.first, n, standing ? "standing" : "site",
					circuit->GetLastFrame() - kv.second.frame, ignoresTerra ? 1 : 0,
					(kv.first == circuit->GetTeamId()) ? 1
						: ((busApplied.count(kv.first) > 0) && (busApplied[kv.first].first == kv.second.version) ? 1 : 0));
		}
	}
}

// apex: a freshly published exit path that runs over structures already standing (ours or allies' in our map): the
// wide path query costs structure sectors high but does not refuse them, so the exit may be shut from the start.
void CTerrainManager::NotePathOnStructs(CCircuitUnit* fac, const std::vector<int2>& cells)
{
	if ((fac == nullptr) || cells.empty()) {
		return;
	}
	static std::set<std::pair<int, int>> said;   // (team, factory id) once per path version is enough
	int n = 0;
	for (const int2& p : cells) {
		if (blockingMap.IsInBounds(p.x, p.y) && blockingMap.IsStruct(p.x, p.y)) {
			++n;
		}
	}
	const auto key = std::make_pair(circuit->GetTeamId(), int(fac->GetId()) * 1000 + int(cells.size() % 1000));
	if ((n == 0) || (said.count(key) > 0)) {
		return;
	}
	said.insert(key);
	circuit->LOG("apex: exitpath-on-structs t=%i %s#%i cells=%i structCells=%i", circuit->GetTeamId(),
			fac->GetCircuitDef()->GetDef()->GetName(), int(fac->GetId()), int(cells.size()), n);
}

float CTerrainManager::ExitGap(CCircuitUnit* fac, const AIFloat3& goal, AIFloat3& outDoor, AIFloat3& outStop)
{
	auto it = busPath.find(fac);
	if ((it == busPath.end()) || (it->second.busDef == nullptr) || !utils::is_valid(it->second.busStart)
		|| !utils::is_valid(goal)) {
		return -1.f;
	}
	outDoor = it->second.busStart;
	// the flood, not the engine path (see FloodStop); its cost, worst per seat per minute
	const auto t0 = std::chrono::steady_clock::now();
	int cells = 0;
	outStop = FloodStop(const_cast<CCircuitDef*>(it->second.busDef), outDoor, goal, &cells);
	struct Cost { int at = 0; double us = 0; int n = 0, cells = 0; };
	static std::map<int, Cost> cost;
	Cost& cc = cost[circuit->GetTeamId()];
	cc.us = std::max(cc.us, std::chrono::duration<double, std::micro>(std::chrono::steady_clock::now() - t0).count());
	cc.cells = std::max(cc.cells, cells);
	++cc.n;
	if (circuit->GetLastFrame() - cc.at >= FRAMES_PER_SEC * 60) {
		circuit->LOG("apex: facexit-cost t=%i calls=%i worstFloodUs=%.0f worstCells=%i", circuit->GetTeamId(), cc.n, cc.us,
				cc.cells);
		cc = Cost();
		cc.at = circuit->GetLastFrame();
	}
	return outStop.distance2D(goal);
}

// apex: THE EXIT PATH IS CLEARED, NOT ONLY RESERVED (crowd8: 5 plants penned per game for ~10 minutes, mostly gantries
// inside nano rings; a factory's path is laid as it rises, and the wide query costs structure sectors high but crosses
// them, so a packed base's path runs over turrets that then stand on it -- 108 such marks from one seat). What stands on
// the cells is named here; the script eats ours and asks for an ally's, and the TERRA mark refuses it being rebuilt.
void CTerrainManager::ExitPathBlockers(std::vector<float>& out)
{
	out.clear();
	auto it = TeamBus().find(circuit->GetAllyTeamId());
	if (it == TeamBus().end()) {
		return;
	}
	auto mine = it->second.find(circuit->GetTeamId());
	if ((mine == it->second.end()) || mine->second.set.empty()) {
		return;
	}
	const std::unordered_set<long long>& set = mine->second.set;
	int x1 = std::numeric_limits<int>::max(), z1 = x1, x2 = -x1, z2 = -x1;
	for (const int2& p : mine->second.cells) {
		x1 = std::min(x1, p.x); x2 = std::max(x2, p.x);
		z1 = std::min(z1, p.y); z2 = std::max(z2, p.y);
	}
	const float cell = SQUARE_SIZE * 2;
	const float bx1 = x1 * cell - 128.f, bx2 = (x2 + 1) * cell + 128.f;
	const float bz1 = z1 * cell - 128.f, bz2 = (z2 + 1) * cell + 128.f;
	const int frame = circuit->GetLastFrame();
	circuit->UpdateFriendlyUnits();
	std::vector<std::pair<int2, char>> cells;
	for (const auto& kv : circuit->GetFriendlyUnits()) {
		CAllyUnit* u = kv.second;
		if ((u == nullptr) || (u->GetCircuitDef() == nullptr) || (u->GetUnit() == nullptr) || u->GetCircuitDef()->IsMobile()) {
			continue;
		}
		const AIFloat3& p = u->GetPos(frame);
		if ((p.x < bx1) || (p.x > bx2) || (p.z < bz1) || (p.z > bz2)) {
			continue;
		}
		const int facing = u->GetUnit()->GetBuildingFacing();
		int notIgnore = 0, typeMask = 0;
		MaskCells(u->GetCircuitDef(), p + u->GetCircuitDef()->GetMidPosOffset(facing), facing, cells, notIgnore, typeMask);
		bool hit = false;
		for (const auto& c : cells) {
			if ((c.second == 2) && (set.count((long long)c.first.y * 100000LL + c.first.x) > 0)) {
				hit = true;
				break;
			}
		}
		if (!hit) {
			continue;
		}
		out.push_back(p.x);
		out.push_back(p.z);
		out.push_back(float(u->GetCircuitDef()->GetId()));
		out.push_back(float(kv.first));
		out.push_back(float(u->GetUnit()->GetTeam()));
	}
}

bool CTerrainManager::OnTeamExitPath(CCircuitDef* cdef, const AIFloat3& pos, int facing)
{
	auto it = TeamBus().find(circuit->GetAllyTeamId());
	if ((cdef == nullptr) || (it == TeamBus().end())) {
		return false;
	}
	std::vector<std::pair<int2, char>> cells;
	int notIgnore = 0, typeMask = 0;
	MaskCells(cdef, pos, facing, cells, notIgnore, typeMask);
	for (const auto& kv : it->second) {
		for (const auto& c : cells) {
			if ((c.second == 2) && (kv.second.set.count((long long)c.first.y * 100000LL + c.first.x) > 0)) {
				return true;
			}
		}
	}
	return false;
}

// apex: NO ENGINE PATH IN PLAY (his 10-30 online game, lane c9: sync errors from frame 6345, after the factory site
// check ran Pathing::InitPath at frames 1146, 5089 and 6838 -- the call the 2026-08-09 desync was traced to: a QTPFS
// search on the host alone, in the same registry as the synced paths). A breadth-first flood over the blocking map,
// which holds our and our allies' structures: a cell is open when no structure body lies under a unit-sized window
// around it and the mobile def's map area reaches it. The stop is the reached cell nearest the goal.
AIFloat3 CTerrainManager::FloodStop(CCircuitDef* mobileDef, const AIFloat3& start, const AIFloat3& goal, int* outCells)
{
	if (outCells != nullptr) {
		*outCells = 0;
	}
	if ((mobileDef == nullptr) || !utils::is_valid(start) || !utils::is_valid(goal)) {
		return start;
	}
	terrain::SArea* area;
	bool isOK;
	std::tie(area, isOK) = GetCurrentMapArea(mobileDef, start);
	if (!isOK) {
		return start;
	}
	const float cs = SQUARE_SIZE * 2;   // one blocking-map cell
	const int cols = blockingMap.columns, rows = blockingMap.rows;
	const int sx = int(start.x / cs), sz = int(start.z / cs);
	const int gx = int(goal.x / cs), gz = int(goal.z / cs);
	if ((sx < 0) || (sz < 0) || (sx >= cols) || (sz >= rows)) {
		return start;
	}
	// a window as wide as the unit's footprint, in cells
	const int foot = std::max(mobileDef->GetDef()->GetXSize(), mobileDef->GetDef()->GetZSize());
	const int half = std::max(0, (foot / 2) / 2);
	const int span = std::max(std::abs(gx - sx), std::abs(gz - sz)) + 2;
	const int x1 = std::max(0, sx - span), x2 = std::min(cols - 1, sx + span);
	const int z1 = std::max(0, sz - span), z2 = std::min(rows - 1, sz + span);
	const int w = x2 - x1 + 1, hgt = z2 - z1 + 1;
	std::vector<char> seen(size_t(w) * size_t(hgt), 0);
	auto open = [&](int x, int z) {
		for (int dz = -half; dz <= half; ++dz) {
			for (int dx = -half; dx <= half; ++dx) {
				const int xx = x + dx, zz = z + dz;
				if ((xx < 0) || (zz < 0) || (xx >= cols) || (zz >= rows)) {
					return false;
				}
				if (blockingMap.IsStruct(xx, zz)) {
					return false;
				}
			}
		}
		return CanMoveToPos(area, AIFloat3(x * cs + cs * 0.5f, 0.f, z * cs + cs * 0.5f));
	};
	std::vector<int> queue;
	queue.reserve(4096);
	queue.push_back((sz - z1) * w + (sx - x1));
	seen[(sz - z1) * w + (sx - x1)] = 1;
	int best = queue[0];
	long long bestD = (long long)(sx - gx) * (sx - gx) + (long long)(sz - gz) * (sz - gz);
	size_t head = 0;
	static const int dirs[4][2] = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};
	while (head < queue.size()) {
		const int cur = queue[head++];
		const int cx = cur % w + x1, cz = cur / w + z1;
		const long long d = (long long)(cx - gx) * (cx - gx) + (long long)(cz - gz) * (cz - gz);
		if (d < bestD) {
			bestD = d;
			best = cur;
			if (d <= 2) {
				break;
			}
		}
		for (const auto& dd : dirs) {
			const int nx = cx + dd[0], nz = cz + dd[1];
			if ((nx < x1) || (nx > x2) || (nz < z1) || (nz > z2)) {
				continue;
			}
			const int k = (nz - z1) * w + (nx - x1);
			if (seen[k]) {
				continue;
			}
			seen[k] = 1;
			if (open(nx, nz)) {
				queue.push_back(k);
			}
		}
	}
	if (outCells != nullptr) {
		*outCells = int(queue.size());
	}
	return AIFloat3((best % w + x1) * cs + cs * 0.5f, start.y, (best / w + z1) * cs + cs * 0.5f);
}

// apex: A FACTORY IS NOT PLACED FACING A DEAD END (crowd8: 5 plants per game penned ~10 minutes, gantries placed into
// nano blocks by design). The engine path, which sees every building already standing, from the door the new plant
// would have toward the front: refused when it stops nearer the door than the front.
bool CTerrainManager::DoorEscapes(CCircuitDef* facDef, CCircuitDef* mobileDef, const AIFloat3& pos, int facing,
		const AIFloat3& goal)
{
	// a plant whose largest unit flies has no ground door (a T3-rolled randomizer game refused every corhaap site
	// as a dead end, 1,088 times, and the commander built nothing for 25 minutes)
	if ((facDef == nullptr) || (mobileDef == nullptr) || mobileDef->IsAbleToFly() || !utils::is_valid(goal)) {
		return true;
	}
	const bool turned = (facing == UNIT_FACING_EAST) || (facing == UNIT_FACING_WEST);
	const float depth = (turned ? facDef->GetDef()->GetXSize() : facDef->GetDef()->GetZSize()) * SQUARE_SIZE * 0.5f
			+ SQUARE_SIZE * 6;
	AIFloat3 door = pos;
	switch (facing) {
		default:
		case UNIT_FACING_SOUTH: door.z += depth; break;
		case UNIT_FACING_EAST:  door.x += depth; break;
		case UNIT_FACING_NORTH: door.z -= depth; break;
		case UNIT_FACING_WEST:  door.x -= depth; break;
	}
	CorrectPosition(door);
	// toward the goal, no further than leaving home takes (as FacExitWatch)
	AIFloat3 g = goal;
	const float dg = door.distance2D(g);
	if (dg > 2000.f) {
		g = door + (g - door) * (2000.f / dg);
	}
	const AIFloat3 stop = FloodStop(mobileDef, door, g);
	if (stop.distance2D(door) >= stop.distance2D(g)) {
		return true;
	}
	// ...unless that unit cannot leave home either: then no door passes and the site is not what traps it (a
	// T3-rolled randomizer game refused every armhalab site in all four facings and built nothing for 25 minutes)
	AIFloat3 home = circuit->GetSetupManager()->GetBasePos();
	if (!utils::is_valid(home)) {
		return false;
	}
	CorrectPosition(home);
	AIFloat3 hg = goal;
	const float dh = home.distance2D(hg);
	if (dh > 2000.f) {
		hg = home + (hg - home) * (2000.f / dh);
	}
	// the home flood does not depend on the site: one per AI, unit and goal cell for 30 s, not one per failing facing
	struct HomeEsc { int frame; int cell; bool trapped; };
	static std::map<std::pair<int, int>, HomeEsc> homeCache;
	const std::pair<int, int> hk(circuit->GetSkirmishAIId(), int(mobileDef->GetId()));
	const int cell = int(hg.z / 512.f) * 4096 + int(hg.x / 512.f);
	const int now = circuit->GetLastFrame();
	auto it = homeCache.find(hk);
	if ((it != homeCache.end()) && (it->second.cell == cell) && (now - it->second.frame < FRAMES_PER_SEC * 30)) {
		return it->second.trapped;
	}
	const AIFloat3 hstop = FloodStop(mobileDef, home, hg);
	const bool trapped = hstop.distance2D(home) < hstop.distance2D(hg);
	homeCache[hk] = HomeEsc{now, cell, trapped};
	return trapped;
}

void CTerrainManager::MarkAllyBuildings()
{
	SyncAllyBus();
	if (markFrame /*+ FRAMES_PER_SEC*/ >= circuit->GetLastFrame()) {
		return;
	}
	markFrame = circuit->GetLastFrame();

	circuit->UpdateFriendlyUnits();
	// apex: the list only changes on a refresh pass; re-merging it every frame
	// walked every allied unit with an engine call per structure.
	const int ver = circuit->GetAllyTeam()->GetFriendlyVersion();
	if (ver == markVersion) {
		return;
	}
	markVersion = ver;
	const CAllyTeam::AllyUnits& friendlies = circuit->GetFriendlyUnits();
	const int teamId = circuit->GetTeamId();
	const int frame = circuit->GetLastFrame();

	decltype(markedAllies) prevUnits = std::move(markedAllies);
	markedAllies.clear();
	auto first1  = friendlies.begin();
	auto last1   = friendlies.end();
	auto first2  = prevUnits.begin();
	auto last2   = prevUnits.end();
	auto d_first = std::back_inserter(markedAllies);
	auto addStructure = [this, &d_first, frame](CAllyUnit* unit) {
		SStructure building;
		building.unitId = unit->GetId();
		building.cdef = unit->GetCircuitDef();
		building.facing = unit->GetUnit()->GetBuildingFacing();
		building.pos = unit->GetPos(frame) + building.cdef->GetMidPosOffset(building.facing);
		*d_first++ = building;
//		if (!building.cdef->IsMex()) {  // mex positions are marked on start and must not change
			MarkBlocker(building, true);
//		}
		if (building.cdef->IsBuilder()) {
			MarkZoneAlly(building.pos, true);
		}
	};
	auto delStructure = [this](const SStructure& building) {
//		if (!building.cdef->IsMex()) {  // mex positions are marked on start and must not change
			MarkBlocker(building, false);
//		}
		if (building.cdef->IsBuilder()) {
			MarkZoneAlly(building.pos, false);
		}
	};

	// @see std::set_symmetric_difference + std::set_intersection
	while (first1 != last1) {
		CAllyUnit* unit = first1->second;
		if (unit->GetCircuitDef()->IsMobile() || (unit->GetUnit()->GetTeam() == teamId)) {
			++first1;
			continue;
		}
		if (first2 == last2) {
			addStructure(unit);  // everything else in first1..last1 is new units
			while (++first1 != last1) {
				CAllyUnit* unit = first1->second;
				if (unit->GetCircuitDef()->IsMobile() || (unit->GetUnit()->GetTeam() == teamId)) {
					continue;
				}
				addStructure(unit);
			}
			break;
		}

		if (first1->first < first2->unitId) {
			addStructure(unit);  // new unit
			++first1;  // advance friendlies
		} else {
			if (first2->unitId < first1->first) {
				delStructure(*first2);  // dead unit
			} else {
				*d_first++ = *first2;  // old unit
				++first1;  // advance friendlies
			}
			++first2;  // advance prevUnits
		}
	}
	while (first2 != last2) {  // everything else in first2..last2 is dead units
		delStructure(*first2++);
	}
}

const CTerrainManager::SearchOffsets& CTerrainManager::GetSearchOffsetTable(int radius)
{
	static std::vector<SSearchOffset> searchOffsets;
	unsigned int size = radius * radius * 4;
	if (size > searchOffsets.size()) {
		searchOffsets.resize(size);

		for (int y = 0; y < radius * 2; y++) {
			for (int x = 0; x < radius * 2; x++) {
				SSearchOffset& i = searchOffsets[y * radius * 2 + x];

				i.dx = x - radius;
				i.dy = y - radius;
				i.qdist = i.dx * i.dx + i.dy * i.dy;
			}
		}

		auto searchOffsetComparator = [](const SSearchOffset& a, const SSearchOffset& b) {
			return a.qdist < b.qdist;
		};
		std::sort(searchOffsets.begin(), searchOffsets.end(), searchOffsetComparator);
	}

	return searchOffsets;
}

const CTerrainManager::SearchOffsetsLow& CTerrainManager::GetSearchOffsetTableLow(int radius)
{
	static SearchOffsetsLow searchOffsetsLow;
	int radiusLow = radius / GRID_RATIO_LOW;
	unsigned int sizeLow = radiusLow * radiusLow * 4;
	if (sizeLow > searchOffsetsLow.size()) {
		searchOffsetsLow.resize(sizeLow);

		SearchOffsets searchOffsets;
		searchOffsets.resize(radius * radius * 4);
		for (int y = 0; y < radius * 2; y++) {
			for (int x = 0; x < radius * 2; x++) {
				SSearchOffset& i = searchOffsets[y * radius * 2 + x];
				i.dx = x - radius + GRID_RATIO_LOW / 2;
				i.dy = y - radius + GRID_RATIO_LOW / 2;
				i.qdist = i.dx * i.dx + i.dy * i.dy;  // from corner low-res cell
//				i.qdist = SQUARE(x - radius) + SQUARE(y - radius);  // from center of low-res cell
			}
		}

		auto searchOffsetComparator = [](const SSearchOffset& a, const SSearchOffset& b) {
			return a.qdist < b.qdist;
		};
		for (int yl = 0; yl < radiusLow * 2; yl++) {
			for (int xl = 0; xl < radiusLow * 2; xl++) {
				SSearchOffsetLow& il = searchOffsetsLow[yl * radiusLow * 2 + xl];
				il.dx = xl - radiusLow;
				il.dy = yl - radiusLow;
				il.qdist = il.dx * il.dx + il.dy * il.dy;

				il.ofs.reserve(GRID_RATIO_LOW * GRID_RATIO_LOW);
				const int xi = xl * GRID_RATIO_LOW;
				for (int y = yl * GRID_RATIO_LOW; y < (yl + 1) * GRID_RATIO_LOW; y++) {
					for (int x = xi; x < xi + GRID_RATIO_LOW; x++) {
						il.ofs.push_back(searchOffsets[y * radius * 2 + x]);
					}
				}

				std::sort(il.ofs.begin(), il.ofs.end(), searchOffsetComparator);
			}
		}

		auto searchOffsetLowComparator = [](const SSearchOffsetLow& a, const SSearchOffsetLow& b) {
			return a.qdist < b.qdist;
		};
		std::sort(searchOffsetsLow.begin(), searchOffsetsLow.end(), searchOffsetLowComparator);
	}

	return searchOffsetsLow;
}

AIFloat3 CTerrainManager::FindBuildSiteLow(CCircuitDef* cdef, const AIFloat3& pos,
		float searchRadius, int facing, TerrainPredicate& predicate, const TerrainPredicate* preTest)
{
	UnitDef* unitDef = cdef->GetDef();
	const int xsize = (((facing & 1) == 0) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;
	const int zsize = (((facing & 1) == 1) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;

	const SBlockingMap::SM notIgnore = static_cast<SBlockingMap::SM>(SBlockingMap::StructMask::ALL);
	auto isOpenSite = [this, notIgnore](const int2& s1, const int2& s2) {
		for (int z = s1.y; z < s2.y; z++) {
			for (int x = s1.x; x < s2.x; x++) {
				if (blockingMap.IsBlocked(x, z, notIgnore)) {
					return false;
				}
			}
		}
		return true;
	};

	const int endr = (int)(searchRadius / (SQUARE_SIZE * 2));
	const SearchOffsetsLow& ofsLow = GetSearchOffsetTableLow(endr);
	const int endrLow = endr / GRID_RATIO_LOW;

	const int centerX = int(pos.x / (SQUARE_SIZE * 2 * GRID_RATIO_LOW));
	const int centerZ = int(pos.z / (SQUARE_SIZE * 2 * GRID_RATIO_LOW));

	const int cornerX1 = int(pos.x / (SQUARE_SIZE * 2)) - (xsize / 2);
	const int cornerZ1 = int(pos.z / (SQUARE_SIZE * 2)) - (zsize / 2);

	AIFloat3 probePos(ZeroVector);
	CMap* map = circuit->GetMap();

	for (int soLow = 0; soLow < endrLow * endrLow * 4; soLow++) {
		int xlow = centerX + ofsLow[soLow].dx;
		int zlow = centerZ + ofsLow[soLow].dy;
		if (!blockingMap.IsInBoundsLow(xlow, zlow) || blockingMap.IsBlockedLow(xlow, zlow, notIgnore)) {
			continue;
		}

		probePos.x = (xlow * 2 + 1) * SQUARE_SIZE * GRID_RATIO_LOW;
		probePos.z = (zlow * 2 + 1) * SQUARE_SIZE * GRID_RATIO_LOW;
		if (!CanBeBuiltAtSafe(cdef, probePos)) {
			continue;
		}

		const SearchOffsets& ofs = ofsLow[soLow].ofs;
		for (int so = 0; so < GRID_RATIO_LOW * GRID_RATIO_LOW; so++) {
			int2 s1(cornerX1 + ofs[so].dx, cornerZ1 + ofs[so].dy);
			int2 s2(    s1.x + xsize,          s1.y + zsize);
			if (!blockingMap.IsInBounds(s1, s2) || !isOpenSite(s1, s2)) {
				++siteStat.taken;
				continue;
			}

			probePos.x = (s1.x + s2.x) * SQUARE_SIZE;
			probePos.z = (s1.y + s2.y) * SQUARE_SIZE;
			if (SiteSafe(cdef, probePos) && SiteOpen(cdef, unitDef, map, probePos, facing, preTest)) {
				probePos.y = map->GetElevationAt(probePos.x, probePos.z);
				if (predicate(probePos)) {
					return probePos;
				}
			}
		}
	}

	return -RgtVector;
}

AIFloat3 CTerrainManager::FindBuildSiteByMask(CCircuitDef* cdef, const AIFloat3& pos,
		float searchRadius, int facing, IBlockMask* mask, TerrainPredicate& predicate, const TerrainPredicate* preTest)
{
	int xmsize = mask->GetXSize();
	int zmsize = mask->GetZSize();

	UnitDef* unitDef = cdef->GetDef();
	int xssize, zssize;
	switch (facing) {
		default:
		case UNIT_FACING_SOUTH:
		case UNIT_FACING_NORTH: {
			xssize = unitDef->GetXSize() / 2;
			zssize = unitDef->GetZSize() / 2;
		} break;
		case UNIT_FACING_EAST:
		case UNIT_FACING_WEST: {
			xmsize = mask->GetZSize();
			zmsize = mask->GetXSize();
			xssize = unitDef->GetZSize() / 2;
			zssize = unitDef->GetXSize() / 2;
		} break;
	}

#define DECLARE_TEST(testName, facingType)																	\
	auto testName = [this, mask, notIgnore, structMask](const int2& m1, const int2& m2, const int2& om) {	\
		for (int z = m1.y, zm = om.y; z < m2.y; z++, zm++) {												\
			for (int x = m1.x, xm = om.x; x < m2.x; x++, xm++) {											\
				switch (mask->facingType(xm, zm)) {															\
					case IBlockMask::BlockType::BLOCK: {													\
						if (blockingMap.IsStructed(x, z, structMask)) {										\
							return false;																	\
						}																					\
					} break;																				\
					case IBlockMask::BlockType::STRUCT: {													\
						if (blockingMap.IsBlocked(x, z, notIgnore)) {										\
							return false;																	\
						}																					\
					} break;																				\
					case IBlockMask::BlockType::OPEN: {														\
					} break;																				\
				}																							\
			}																								\
		}																									\
		return true;																						\
	};

	const int endr = (int)(searchRadius / (SQUARE_SIZE * 2));
	const SearchOffsets& ofs = GetSearchOffsetTable(endr);

	int2 structCorner;
	structCorner.x = int(pos.x / (SQUARE_SIZE * 2)) - (xssize / 2);
	structCorner.y = int(pos.z / (SQUARE_SIZE * 2)) - (zssize / 2);

	const int2& offset = mask->GetStructOffset(facing);
	int2 maskCorner = structCorner - offset;

	const int notIgnore = ~mask->GetIgnoreMask();
	SBlockingMap::StructMask structMask = SBlockingMap::GetStructMask(mask->GetStructType());

	AIFloat3 probePos(ZeroVector);
	CMap* map = circuit->GetMap();

#define DO_TEST(testName)																				\
	for (int so = 0; so < endr * endr * 4; so++) {														\
		int2 s1(structCorner.x + ofs[so].dx, structCorner.y + ofs[so].dy);								\
		int2 s2(          s1.x + xssize,               s1.y + zssize);									\
		if (!blockingMap.IsInBounds(s1, s2)) {															\
			continue;																					\
		}																								\
																										\
		probePos.x = (s1.x + s2.x) * SQUARE_SIZE;														\
		probePos.z = (s1.y + s2.y) * SQUARE_SIZE;														\
		if (!SiteSafe(cdef, probePos)) {														\
			continue;																					\
		}																								\
																										\
		int2 m1(maskCorner.x + ofs[so].dx, maskCorner.y + ofs[so].dy);									\
		int2 m2(        m1.x + xmsize,             m1.y + zmsize);										\
		int2 om = m1;																					\
		blockingMap.Bound(m1, m2);																		\
		om = m1 - om;																					\
		if (!testName(m1, m2, om)) {																	\
			++siteStat.taken;	\
			continue;																					\
		}																								\
																										\
		if (SiteOpen(cdef, unitDef, map, probePos, facing, preTest)) {	\
			probePos.y = map->GetElevationAt(probePos.x, probePos.z);									\
			if (predicate(probePos)) {																	\
				return probePos;																		\
			}																							\
		}																								\
	}

	switch (facing) {
		default:
		case UNIT_FACING_SOUTH: {
			DECLARE_TEST(isOpenSouth, GetTypeSouth);
			DO_TEST(isOpenSouth);
		} break;
		case UNIT_FACING_EAST: {
			DECLARE_TEST(isOpenEast, GetTypeEast);
			DO_TEST(isOpenEast);
		} break;
		case UNIT_FACING_NORTH: {
			DECLARE_TEST(isOpenNorth, GetTypeNorth);
			DO_TEST(isOpenNorth);
		} break;
		case UNIT_FACING_WEST: {
			DECLARE_TEST(isOpenWest, GetTypeWest);
			DO_TEST(isOpenWest);
		} break;
	}
#undef DO_TEST
#undef DECLARE_TEST

	return -RgtVector;
}

AIFloat3 CTerrainManager::FindBuildSiteByMaskLow(CCircuitDef* cdef, const AIFloat3& pos,
		float searchRadius, int facing, IBlockMask* mask, TerrainPredicate& predicate, const TerrainPredicate* preTest)
{
	UnitDef* unitDef = cdef->GetDef();
	int xmsize, zmsize, xssize, zssize;
	switch (facing) {
		default:
		case UNIT_FACING_SOUTH:
		case UNIT_FACING_NORTH: {
			xmsize = mask->GetXSize();
			zmsize = mask->GetZSize();
			xssize = unitDef->GetXSize() / 2;
			zssize = unitDef->GetZSize() / 2;
		} break;
		case UNIT_FACING_EAST:
		case UNIT_FACING_WEST: {
			xmsize = mask->GetZSize();
			zmsize = mask->GetXSize();
			xssize = unitDef->GetZSize() / 2;
			zssize = unitDef->GetXSize() / 2;
		} break;
	}

#define DECLARE_TEST_LOW(testName, facingType)																\
	auto testName = [this, mask, notIgnore, structMask](const int2& m1, const int2& m2, const int2& om) {	\
		for (int z = m1.y, zm = om.y; z < m2.y; z++, zm++) {												\
			for (int x = m1.x, xm = om.x; x < m2.x; x++, xm++) {											\
				switch (mask->facingType(xm, zm)) {															\
					case IBlockMask::BlockType::BLOCK: {													\
						if (blockingMap.IsStructed(x, z, structMask)) {										\
							return false;																	\
						}																					\
						break;																				\
					}																						\
					case IBlockMask::BlockType::STRUCT: {													\
						if (blockingMap.IsBlocked(x, z, notIgnore)) {										\
							return false;																	\
						}																					\
						break;																				\
					}																						\
					case IBlockMask::BlockType::OPEN: {														\
					} break;																				\
				}																							\
			}																								\
		}																									\
		return true;																						\
	};

	const int endr = (int)(searchRadius / (SQUARE_SIZE * 2));
	const SearchOffsetsLow& ofsLow = GetSearchOffsetTableLow(endr);
	const int endrLow = endr / GRID_RATIO_LOW;

	int2 structCorner;
	structCorner.x = int(pos.x / (SQUARE_SIZE * 2)) - (xssize / 2);
	structCorner.y = int(pos.z / (SQUARE_SIZE * 2)) - (zssize / 2);

	const int2& offset = mask->GetStructOffset(facing);
	int2 maskCorner = structCorner - offset;

	int2 structCenter;
	structCenter.x = int(pos.x / (SQUARE_SIZE * 2 * GRID_RATIO_LOW));
	structCenter.y = int(pos.z / (SQUARE_SIZE * 2 * GRID_RATIO_LOW));

	const int notIgnore = ~mask->GetIgnoreMask();
	SBlockingMap::StructMask structMask = SBlockingMap::GetStructMask(mask->GetStructType());

	AIFloat3 probePos(ZeroVector);
	CMap* map = circuit->GetMap();

#define DO_TEST_LOW(testName)																					\
	for (int soLow = 0; soLow < endrLow * endrLow * 4; soLow++) {												\
		int2 low(structCenter.x + ofsLow[soLow].dx, structCenter.y + ofsLow[soLow].dy);							\
		if (!blockingMap.IsInBoundsLow(low.x, low.y) || blockingMap.IsBlockedLow(low.x, low.y, notIgnore)) {	\
			continue;																							\
		}																										\
																												\
		probePos.x = (low.x * 2 + 1) * SQUARE_SIZE * GRID_RATIO_LOW;											\
		probePos.z = (low.y * 2 + 1) * SQUARE_SIZE * GRID_RATIO_LOW;											\
		if (!SiteSafe(cdef, probePos)) {																\
			continue;																							\
		}																										\
																												\
		const SearchOffsets& ofs = ofsLow[soLow].ofs;															\
		for (int so = 0; so < GRID_RATIO_LOW * GRID_RATIO_LOW; so++) {											\
			int2 s1(structCorner.x + ofs[so].dx, structCorner.y + ofs[so].dy);									\
			int2 s2(          s1.x + xssize,               s1.y + zssize);										\
			if (!blockingMap.IsInBounds(s1, s2)) {																\
				continue;																						\
			}																									\
																												\
			probePos.x = (s1.x + s2.x) * SQUARE_SIZE;															\
			probePos.z = (s1.y + s2.y) * SQUARE_SIZE;															\
			if (!SiteSafe(cdef, probePos)) {															\
				continue;																						\
			}																									\
																												\
			int2 m1(maskCorner.x + ofs[so].dx, maskCorner.y + ofs[so].dy);										\
			int2 m2(        m1.x + xmsize,             m1.y + zmsize);											\
			int2 om = m1;																						\
			blockingMap.Bound(m1, m2);																			\
			om = m1 - om;																						\
			if (!testName(m1, m2, om)) {																		\
				++siteStat.taken;	\
				continue;																						\
			}																									\
																												\
			if (SiteOpen(cdef, unitDef, map, probePos, facing, preTest)) {		\
				probePos.y = map->GetElevationAt(probePos.x, probePos.z);										\
				if (predicate(probePos)) {																		\
					return probePos;																			\
				}																								\
			}																									\
		}																										\
	}

	switch (facing) {
		default:
		case UNIT_FACING_SOUTH: {
			DECLARE_TEST_LOW(isOpenSouth, GetTypeSouth);
			DO_TEST_LOW(isOpenSouth);
		} break;
		case UNIT_FACING_EAST: {
			DECLARE_TEST_LOW(isOpenEast, GetTypeEast);
			DO_TEST_LOW(isOpenEast);
		} break;
		case UNIT_FACING_NORTH: {
			DECLARE_TEST_LOW(isOpenNorth, GetTypeNorth);
			DO_TEST_LOW(isOpenNorth);
		} break;
		case UNIT_FACING_WEST: {
			DECLARE_TEST_LOW(isOpenWest, GetTypeWest);
			DO_TEST_LOW(isOpenWest);
		} break;
	}
#undef DO_TEST_LOW
#undef DECLARE_TEST_LOW

	return -RgtVector;
}

void CTerrainManager::MarkBlockerByMask(const SStructure& building, bool block, IBlockMask* mask)
{
	UnitDef* unitDef = building.cdef->GetDef();
	int facing = building.facing;
	const AIFloat3& pos = building.pos;

	int xmsize, zmsize, xssize, zssize;
	switch (facing) {
		default:
		case UNIT_FACING_SOUTH:
		case UNIT_FACING_NORTH: {
			xmsize = mask->GetXSize();
			zmsize = mask->GetZSize();
			xssize = unitDef->GetXSize() / 2;
			zssize = unitDef->GetZSize() / 2;
		} break;
		case UNIT_FACING_EAST:
		case UNIT_FACING_WEST: {
			xmsize = mask->GetZSize();
			zmsize = mask->GetXSize();
			xssize = unitDef->GetZSize() / 2;
			zssize = unitDef->GetXSize() / 2;
		} break;
	}

#define DECLARE_MARKER(typeName, blockerOp, structOp)					\
	for (int z = m1.y, zm = om.y; z < m2.y; z++, zm++) {				\
		for (int x = m1.x, xm = om.x; x < m2.x; x++, xm++) {			\
			switch (mask->typeName(xm, zm)) {							\
				case IBlockMask::BlockType::BLOCK: {					\
					blockingMap.blockerOp(x, z, structType);			\
				} break;												\
				case IBlockMask::BlockType::STRUCT: {					\
					blockingMap.structOp(x, z, structType, notIgnore);	\
				} break;												\
				case IBlockMask::BlockType::OPEN: {						\
				} break;												\
			}															\
		}																\
	}

	int2 corner;
	corner.x = int(pos.x + 0.5f) / (SQUARE_SIZE * 2) - (xssize / 2);
	corner.y = int(pos.z + 0.5f) / (SQUARE_SIZE * 2) - (zssize / 2);

	int2 m1 = corner - mask->GetStructOffset(facing);	// top-left mask corner
	int2 m2(m1.x + xmsize, m1.y + zmsize);				// bottom-right mask corner
	int2 om = m1;										// store original mask corner
	blockingMap.Bound(m1, m2);							// corners bounded by map
	om = m1 - om;										// shift original mask corner

	const int notIgnore = ~mask->GetIgnoreMask();
	SBlockingMap::StructType structType = mask->GetStructType();

#define DO_MARK(facingType)												\
	if (block) {														\
		DECLARE_MARKER(facingType, AddBlocker, AddStruct);				\
	} else {															\
		DECLARE_MARKER(facingType, DelBlocker, DelStruct);				\
	}

	switch (facing) {
		default:
		case UNIT_FACING_SOUTH: {
			DO_MARK(GetTypeSouth);
		} break;
		case UNIT_FACING_EAST: {
			DO_MARK(GetTypeEast);
		} break;
		case UNIT_FACING_NORTH: {
			DO_MARK(GetTypeNorth);
		} break;
		case UNIT_FACING_WEST: {
			DO_MARK(GetTypeWest);
		} break;
	}
#undef DO_MARK
#undef DECLARE_MARKER
}

void CTerrainManager::MaskCells(CCircuitDef* cdef, const AIFloat3& pos, int facing,
		std::vector<std::pair<int2, char>>& out, int& notIgnore, int& typeMask)
{
	out.clear();
	UnitDef* unitDef = cdef->GetDef();
	auto search = blockInfos.find(cdef->GetId());
	if (search == blockInfos.end()) {
		// MarkBlocker's default marker: the footprint as structure, blocking every type
		const int xsize = (((facing & 1) == 0) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;
		const int zsize = (((facing & 1) == 1) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;
		const int x1 = int(pos.x + 0.5f) / (SQUARE_SIZE * 2) - (xsize / 2);
		const int z1 = int(pos.z + 0.5f) / (SQUARE_SIZE * 2) - (zsize / 2);
		for (int x = x1; x < x1 + xsize; ++x) {
			for (int z = z1; z < z1 + zsize; ++z) {
				out.push_back({int2(x, z), 2});
			}
		}
		notIgnore = static_cast<int>(SBlockingMap::StructMask::ALL);
		typeMask = static_cast<int>(SBlockingMap::GetStructMask(SBlockingMap::StructType::UNKNOWN));
		return;
	}
	IBlockMask* mask = search->second;
	const bool turned = (facing == UNIT_FACING_EAST) || (facing == UNIT_FACING_WEST);
	const int xmsize = turned ? mask->GetZSize() : mask->GetXSize();
	const int zmsize = turned ? mask->GetXSize() : mask->GetZSize();
	const int xssize = (turned ? unitDef->GetZSize() : unitDef->GetXSize()) / 2;
	const int zssize = (turned ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;
	int2 corner;
	corner.x = int(pos.x + 0.5f) / (SQUARE_SIZE * 2) - (xssize / 2);
	corner.y = int(pos.z + 0.5f) / (SQUARE_SIZE * 2) - (zssize / 2);
	const int2 m1 = corner - mask->GetStructOffset(facing);
	for (int zm = 0; zm < zmsize; ++zm) {
		for (int xm = 0; xm < xmsize; ++xm) {
			IBlockMask::BlockType t;
			switch (facing) {
				case UNIT_FACING_EAST: t = mask->GetTypeEast(xm, zm); break;
				case UNIT_FACING_NORTH: t = mask->GetTypeNorth(xm, zm); break;
				case UNIT_FACING_WEST: t = mask->GetTypeWest(xm, zm); break;
				default: t = mask->GetTypeSouth(xm, zm); break;
			}
			if (t != IBlockMask::BlockType::OPEN) {
				out.push_back({int2(m1.x + xm, m1.y + zm), (t == IBlockMask::BlockType::STRUCT) ? char(2) : char(1)});
			}
		}
	}
	notIgnore = ~mask->GetIgnoreMask();
	typeMask = static_cast<int>(SBlockingMap::GetStructMask(mask->GetStructType()));
}

// apex: a building of ours refuses cdef where FindBuildSiteByMask's tests would fail on its cells alone: cdef's yard on
// its body when it does not admit cdef's type, cdef's body on its yard when cdef does not ignore its type, or the two
// bodies on one cell (his 10-29 rich games: plots emptied by the turrets that still could not take the gantry).
std::vector<CCircuitUnit*> CTerrainManager::BlockersOf(CCircuitDef* cdef, const AIFloat3& pos, int facing,
		const std::vector<CCircuitUnit*>& nearby, int frame)
{
	std::vector<CCircuitUnit*> out;
	if ((cdef == nullptr) || !utils::is_valid(pos)) {
		return out;
	}
	std::vector<std::pair<int2, char>> mine;
	int dNot = 0, dType = 0;
	MaskCells(cdef, pos, facing, mine, dNot, dType);
	std::unordered_map<long long, char> at;
	for (const auto& c : mine) {
		at[(long long)c.first.y * 100000LL + c.first.x] = c.second;
	}
	std::vector<std::pair<int2, char>> theirs;
	for (CCircuitUnit* u : nearby) {
		if ((u == nullptr) || u->GetCircuitDef()->IsMobile()) {
			continue;
		}
		const AIFloat3 up = u->GetPos(frame) + u->GetCircuitDef()->GetMidPosOffset(u->GetUnit()->GetBuildingFacing());
		int sNot = 0, sType = 0;
		MaskCells(u->GetCircuitDef(), up, u->GetUnit()->GetBuildingFacing(), theirs, sNot, sType);
		bool hit = false;
		for (const auto& c : theirs) {
			auto f = at.find((long long)c.first.y * 100000LL + c.first.x);
			if (f == at.end()) {
				continue;
			}
			const char d = f->second, s = c.second;
			if (((d == 1) && (s == 2) && (sNot & dType))     // our yard on its body, which does not admit us
				|| ((d == 2) && (s == 1) && (sType & dNot))  // our body on its yard, which we do not ignore
				|| ((d == 2) && (s == 2)))                   // body on body
			{
				hit = true;
				break;
			}
		}
		if (hit) {
			out.push_back(u);
		}
	}
	return out;
}

// apex: the ground alone could take cdef at pos: every square dry enough (or wet enough) for it and within
// maxHeightDif of the lowest (rich12: 15 cleared plots with a shore under them, 4 too steep, against a 5x5 sample)
bool CTerrainManager::GroundTakes(CCircuitDef* cdef, const AIFloat3& pos)
{
	if ((cdef == nullptr) || !utils::is_valid(pos)) {
		return false;
	}
	UnitDef* ud = cdef->GetDef();
	const float hx = ud->GetXSize() * SQUARE_SIZE * 0.5f, hz = ud->GetZSize() * SQUARE_SIZE * 0.5f;
	const bool wet = cdef->IsFloater() || (ud->GetMinWaterDepth() > 0.f);
	const float maxDepth = ud->GetMaxWaterDepth();
	float lo = std::numeric_limits<float>::max(), hi = -lo;
	for (float x = pos.x - hx; x <= pos.x + hx; x += SQUARE_SIZE) {
		for (float z = pos.z - hz; z <= pos.z + hz; z += SQUARE_SIZE) {
			if ((x < 0.f) || (z < 0.f) || (x >= GetTerrainWidth()) || (z >= GetTerrainHeight())) {
				return false;
			}
			const float e = circuit->GetMap()->GetElevationAt(x, z);
			if (wet ? (e >= -ud->GetMinWaterDepth()) : (e < -maxDepth)) {
				return false;
			}
			lo = std::min(lo, e);
			hi = std::max(hi, e);
		}
	}
	return wet || (hi - lo <= ud->GetMaxHeightDif());
}

// apex: cdef's body at pos lands on ground the map itself reserves -- a factory's exit path (TERRA), a metal or geo
// spot -- which no reclaim frees (rich17-19: 13 cleared plots refused by b=0x2000 and b=0x2). The blocker bits only:
// IsBlocked also reads any standing structure (rich20: every candidate refused, 6 plots against 54).
bool CTerrainManager::Reserved(CCircuitDef* cdef, const AIFloat3& pos, int facing)
{
	if ((cdef == nullptr) || !utils::is_valid(pos)) {
		return true;
	}
	std::vector<std::pair<int2, char>> cells;
	int notIgnore = 0, typeMask = 0;
	MaskCells(cdef, pos, facing, cells, notIgnore, typeMask);
	const SBlockingMap::SM fixed = notIgnore & (STRUCT_BIT(TERRA) | STRUCT_BIT(MEX) | STRUCT_BIT(GEO));
	for (const auto& c : cells) {
		if ((c.second == 2) && blockingMap.IsInBounds(c.first.x, c.first.y)
			&& (blockingMap.grid[c.first.y * blockingMap.columns + c.first.x].blockerMask & fixed))
		{
			return true;
		}
	}
	return false;
}

// apex: the placement tests FindBuildSite runs, one by one, at exactly this cell (rich8: 26 of 29 cleared plots with
// no structure of ours blocking still refused). "map:" carries the struct and blocker masks of the refusing cells.
std::string CTerrainManager::PlaceWhy(CCircuitDef* cdef, const AIFloat3& pos, int facing)
{
	if ((cdef == nullptr) || !utils::is_valid(pos)) {
		return "invalid";
	}
	if (!circuit->GetMap()->IsPossibleToBuildAt(cdef->GetDef(), pos, facing)) {
		// the engine's own test: features on the footprint, and the height spread under it against maxHeightDif
		UnitDef* ud = cdef->GetDef();
		const float hx = ud->GetXSize() * SQUARE_SIZE * 0.5f, hz = ud->GetZSize() * SQUARE_SIZE * 0.5f;
		auto features = circuit->GetCallback()->GetFeaturesIn(pos, std::max(hx, hz));
		const int nf = (int)features.size();
		utils::free(features);
		float lo = std::numeric_limits<float>::max(), hi = -lo;
		for (float x = pos.x - hx; x <= pos.x + hx; x += SQUARE_SIZE) {
			for (float z = pos.z - hz; z <= pos.z + hz; z += SQUARE_SIZE) {
				const float e = circuit->GetMap()->GetElevationAt(x, z);
				lo = std::min(lo, e);
				hi = std::max(hi, e);
			}
		}
		// what stands ON the footprint, by name: b = being built, m = mobile, a = an ally's (rich21: a move-off for our
		// mobiles moved nothing in 43 waits, so the "units" there were not ours, or not mobile)
		circuit->UpdateFriendlyUnits();
		auto friends = circuit->GetCallback()->GetFriendlyUnitsIn(pos, std::max(hx, hz) * 1.5f);
		const int nu = (int)friends.size();
		std::string on;
		for (springai::Unit* u : friends) {
			if ((u == nullptr) || (on.size() > 90)) {
				continue;
			}
			auto [au, isTeam] = circuit->GetTeamOrAllyUnit(u);
			const AIFloat3 up = u->GetPos();
			CCircuitDef* udef = (au != nullptr) ? au->GetCircuitDef() : nullptr;
			const float ux = (udef != nullptr) ? udef->GetDef()->GetXSize() * SQUARE_SIZE * 0.5f : 8.f;
			const float uz = (udef != nullptr) ? udef->GetDef()->GetZSize() * SQUARE_SIZE * 0.5f : 8.f;
			if ((std::fabs(up.x - pos.x) >= hx + ux) || (std::fabs(up.z - pos.z) >= hz + uz)) {
				continue;
			}
			on += " ";
			on += (udef != nullptr) ? udef->GetDef()->GetName() : "?";
			on += "[";
			if (u->IsBeingBuilt()) on += "b";
			if ((udef != nullptr) && udef->IsMobile()) on += "m";
			if (!isTeam) on += "a";
			on += "]";
		}
		utils::free(friends);
		char buf[256];
		snprintf(buf, sizeof(buf), "engine:feat=%d,rise=%.0f,mhd=%.0f,low=%.0f,units=%d,on=%s", nf, hi - lo, ud->GetMaxHeightDif(), lo, nu, on.c_str());
		return std::string(buf);
	}
	if (circuit->GetThreatMap()->GetBuilderThreatAt(pos) > THREAT_MIN) {
		return "threat";
	}
	if (!CanBeBuiltAt(cdef, pos)) {
		return "area";
	}
	if (ZoneRefuses(cdef, pos, facing)) {
		return "zone";
	}
	std::vector<std::pair<int2, char>> cells;
	int notIgnore = 0, typeMask = 0;
	MaskCells(cdef, pos, facing, cells, notIgnore, typeMask);
	int structs = 0, blockers = 0, n = 0, out = 0;
	for (const auto& c : cells) {
		const int x = c.first.x, z = c.first.y;
		if (!blockingMap.IsInBounds(x, z)) {
			++out;
			continue;
		}
		const SBlockingMap::SBlockCell& cell = blockingMap.grid[z * blockingMap.columns + x];
		if ((c.second == 1) && blockingMap.IsStructed(x, z, static_cast<SBlockingMap::StructMask>(typeMask))) {
			structs |= static_cast<int>(cell.structMask);
			++n;
		} else if ((c.second == 2) && blockingMap.IsBlocked(x, z, static_cast<SBlockingMap::SM>(notIgnore))) {
			structs |= static_cast<int>(cell.structMask);
			blockers |= (cell.blockerMask & notIgnore);
			++n;
		}
	}
	if ((n == 0) && (out == 0)) {
		return "ok";
	}
	char buf[96];
	snprintf(buf, sizeof(buf), "map:s=0x%x,b=0x%x,cells=%d,out=%d", structs, blockers, n, out);
	return std::string(buf);
}

void CTerrainManager::MarkBlocker(const SStructure& building, bool block)
{
	CCircuitDef* cdef = building.cdef;
	auto search = blockInfos.find(cdef->GetId());
	if (search != blockInfos.end()) {
		MarkBlockerByMask(building, block, search->second);
		return;
	}

	/*
	 * Default marker
	 */
	int facing = building.facing;
	const AIFloat3& pos = building.pos;

	UnitDef* unitDef = cdef->GetDef();
	const int xsize = (((facing & 1) == 0) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;
	const int zsize = (((facing & 1) == 1) ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;

	const int x1 = int(pos.x + 0.5f) / (SQUARE_SIZE * 2) - (xsize / 2), x2 = x1 + xsize;
	const int z1 = int(pos.z + 0.5f) / (SQUARE_SIZE * 2) - (zsize / 2), z2 = z1 + zsize;

	int2 m1(x1, z1);
	int2 m2(x2, z2);
	blockingMap.Bound(m1, m2);

	const SBlockingMap::StructType structType = SBlockingMap::StructType::UNKNOWN;
	const SBlockingMap::SM notIgnore = static_cast<SBlockingMap::SM>(SBlockingMap::StructMask::ALL);

	if (block) {
		for (int x = m1.x; x < m2.x; ++x) {
			for (int z = m1.y; z < m2.y; ++z) {
				blockingMap.AddStruct(x, z, structType, notIgnore);
			}
		}
	} else {
		// NOTE: This can mess up things if unit is inside factory :/
		// SOLUTION: Do not mark movable units
		for (int x = m1.x; x < m2.x; ++x) {
			for (int z = m1.y; z < m2.y; ++z) {
				blockingMap.DelStruct(x, z, structType, notIgnore);
			}
		}
	}
}

void CTerrainManager::MarkZoneAlly(const AIFloat3& pos, bool block)
{
	const int xsize = allyZoneCells;
	const int zsize = allyZoneCells;

	const int x1 = int(pos.x + 0.5f) / (GRID_RATIO_ALLY * BUILD_SQUARE_SIZE) - (xsize / 2), x2 = x1 + xsize;
	const int z1 = int(pos.z + 0.5f) / (GRID_RATIO_ALLY * BUILD_SQUARE_SIZE) - (zsize / 2), z2 = z1 + zsize;

	int2 m1(x1, z1);
	int2 m2(x2, z2);
	blockingMap.BoundAlly(m1, m2);

	if (block) {
		for (int x = m1.x; x < m2.x; ++x) {
			for (int z = m1.y; z < m2.y; ++z) {
				blockingMap.AddZoneAlly(x, z);
			}
		}
	} else {
		for (int x = m1.x; x < m2.x; ++x) {
			for (int z = m1.y; z < m2.y; ++z) {
				blockingMap.DelZoneAlly(x, z);
			}
		}
	}
}

void CTerrainManager::MarkZoneOwn(const AIFloat3& pos, bool block)
{
	const int xsize = allyZoneCells;
	const int zsize = allyZoneCells;

	const int x1 = int(pos.x + 0.5f) / (GRID_RATIO_ALLY * BUILD_SQUARE_SIZE) - (xsize / 2), x2 = x1 + xsize;
	const int z1 = int(pos.z + 0.5f) / (GRID_RATIO_ALLY * BUILD_SQUARE_SIZE) - (zsize / 2), z2 = z1 + zsize;

	int2 m1(x1, z1);
	int2 m2(x2, z2);
	blockingMap.BoundAlly(m1, m2);

	if (block) {
		for (int x = m1.x; x < m2.x; ++x) {
			for (int z = m1.y; z < m2.y; ++z) {
				blockingMap.AddZoneOwn(x, z);
			}
		}
	} else {
		for (int x = m1.x; x < m2.x; ++x) {
			for (int z = m1.y; z < m2.y; ++z) {
				blockingMap.DelZoneOwn(x, z);
			}
		}
	}
}

void CTerrainManager::MarkBusPath()
{
	for (auto& kv : busQueries) {
		FactoryPathQuery& fpq = kv.second;
		std::shared_ptr<IPathQuery>& pQuery = fpq.query;
		if (pQuery != nullptr) {
			continue;
		}
		// FIXME: Sometimes creates path through factory structure
		// (structure sectors have high cost but don't block path, for future reclaiming).
		// Also late-game fpq.targets for T3 may contain nodes from T1/T2 thin path (not wide enough).
		pQuery = circuit->GetPathfinder()->CreatePathWideQuery(kv.first, fpq.mobileDef, fpq.startPos, fpq.endPos, fpq.targets);

		circuit->GetPathfinder()->RunQuery(circuit->GetScheduler().get(), pQuery, [this](const IPathQuery* query) {
			auto it = busPath.find(query->GetUnit());
			if (it == busPath.end()) {
				return;
			}
			const CQueryPathWide* q = static_cast<const CQueryPathWide*>(query);
			FillParentBusNodes(q->GetPathInfo().get());
			CPathFinder* pathfinder = circuit->GetPathfinder();
			const int granularity = pathfinder->GetSquareSize() / (SQUARE_SIZE * 2);
			const int howWide = q->GetHowWide();
			const int squares = howWide * granularity;
			for (int index : q->GetPathInfo()->path) {  // path can be empty
				int ix, iz;
				pathfinder->PathIndex2PathXY(index, &ix, &iz);

				ix = ix * granularity + granularity / 2;
				iz = iz * granularity + granularity / 2;
				int2 m1 = (howWide & 1) ? int2(ix - squares / 2, iz - squares / 2)
						: int2(ix - (squares - granularity) / 2, iz - (squares - granularity) / 2);
				int2 m2 = (howWide & 1) ? int2(ix + squares / 2, iz + squares / 2)
						: int2(ix + (squares + granularity) / 2, iz + (squares + granularity) / 2);
				blockingMap.Bound(m1, m2);
				for (int z = m1.y; z < m2.y; ++z) {
					for (int x = m1.x; x < m2.x; ++x) {
						blockingMap.AddBlocker(x, z, SBlockingMap::StructType::TERRA);
					}
				}
			}
			it->second.pPath = q->GetPathInfo();
			it->second.howWide = q->GetHowWide();
			busQueries.erase(query->GetUnit());
			PublishBus();
		});

		/*
		 * Example of engine's Pathing usage.
		 * Alas no threading and missing node extra-cost setters.
		 */
//		MoveData* moveData = fpq.mobileDef->GetDef()->GetMoveData();
//		const int pathType = moveData->GetPathType();
//		delete moveData;
//		Pathing* pathing = circuit->GetPathing();
//		// Error here: pathing->SetPathNodeCost();  For metal points. Doesn't exist!!!
//		const int pathId = pathing->InitPath(fpq.startPos, fpq.endPos, pathType, circuit->GetPathfinder()->GetSquareSize());
//		AIFloat3 point = pathing->GetNextWaypoint(pathId);
//		AIFloat3 prevPoint = -RgtVector;
//		while (point != prevPoint) {
//			circuit->GetDrawer()->AddPoint(point, "");
//			prevPoint = point;
//			point = pathing->GetNextWaypoint(pathId);
//		}
//		pathing->FreePath(pathId);
	}
}

void CTerrainManager::FillParentBusNodes(CPathInfo* pathInfo)
{
	if (pathInfo->path.empty()) {
		return;
	}
	for (const auto& kv : busPath) {
		if (kv.second.pPath == nullptr) {
			continue;
		}
		const IndexVec& path = kv.second.pPath->path;
		auto it = path.begin();
		while ((it != path.end()) && (pathInfo->path.back() != *it)) {
			++it;
		}
		if ((it != path.end()) && (++it != path.end())) {
			pathInfo->path.insert(pathInfo->path.end(), it, path.end());
			return;
		}
	}
}

void CTerrainManager::SnapPosition(AIFloat3& position)
{
	// NOTE: Build-cells have size of (SQURE_SIZE * 2)=16 elmos.
	//       Build-position in engine is footprint's center, and depends on (size/2)'s oddity.
	//       With !(size & 2) => !(size/2 & 1) engine treats [0..8) as cell_0, [8..24) as cell_1.
	//       But CircuitAI treats [0..16) as cell_0, [16..32) as cell_1.
	//       Hence snap source position to multiples of (SQUARE_SIZE * 2) to avoid further oddity hussle.
	// @see rts/Sim/Units/CommandAI/BuilderCAI.cpp:CBuilderCAI::ExecuteBuildCmd()
	// @see rts/Game/GameHelper.cpp:CGameHelper::Pos2BuildPos()
	position.x = int(position.x / (SQUARE_SIZE * 2)) * SQUARE_SIZE * 2;
	position.z = int(position.z / (SQUARE_SIZE * 2)) * SQUARE_SIZE * 2;
}

AIFloat3 CTerrainManager::Pos2BuildPos(CCircuitDef* cdef, const AIFloat3& position, int facing)
{
	AIFloat3 pos;
	int xsize = cdef->GetDef()->GetXSize();
	int zsize = cdef->GetDef()->GetZSize();
	if ((facing & 1) == 1) {
		std::swap(xsize, zsize);
	}

	// snap build-positions to 16-elmo grid
	if (xsize & 2) {
		pos.x = math::floor((position.x              ) / BUILD_SQUARE_SIZE) * BUILD_SQUARE_SIZE + SQUARE_SIZE;
	} else {
		pos.x = math::floor((position.x + SQUARE_SIZE) / BUILD_SQUARE_SIZE) * BUILD_SQUARE_SIZE;
	}

	if (zsize & 2) {
		pos.z = math::floor((position.z              ) / BUILD_SQUARE_SIZE) * BUILD_SQUARE_SIZE + SQUARE_SIZE;
	} else {
		pos.z = math::floor((position.z + SQUARE_SIZE) / BUILD_SQUARE_SIZE) * BUILD_SQUARE_SIZE;
	}

	pos.y = position.y;
	return pos;
}

std::pair<SArea*, bool> CTerrainManager::GetCurrentMapArea(CCircuitDef* cdef, const AIFloat3& position)
{
	SMobileType* mobileType = GetMobileTypeById(cdef->GetMobileId());
	if (mobileType == nullptr) {  // flying units & buildings
		return std::make_pair(nullptr, true);
	}

	// other mobile units & their factories
	AIFloat3 pos = position;
//	CorrectPosition(pos);
	const int iS = GetSectorIndex(pos);

	SArea* area = mobileType->sector[iS].area;
	if (area == nullptr) {
		// Case: 1) unit spawned/pushed/transported outside of valid area
		//       2) factory terraformed height around and became non-valid area
		SAreaSector* sector = GetAlternativeSector(nullptr, iS, mobileType);
		if (sector != nullptr) {
			area = sector->area;
		}
	}
	return std::make_pair(area, area != nullptr);
}

std::pair<SArea*, bool> CTerrainManager::GetCurrentMapArea(CCircuitDef* cdef, const int iS)
{
	SMobileType* mobileType = GetMobileTypeById(cdef->GetMobileId());
	if (mobileType == nullptr) {  // flying units & buildings
		return std::make_pair(nullptr, true);
	}

	// other mobile units & their factories
	SArea* area = mobileType->sector[iS].area;
	if (area == nullptr) {
		// Case: 1) unit spawned/pushed/transported outside of valid area
		//       2) factory terraformed height around and became non-valid area
		SAreaSector* sector = GetAlternativeSector(nullptr, iS, mobileType);
		if (sector != nullptr) {
			area = sector->area;
		}
	}
	return std::make_pair(area, area != nullptr);
}

bool CTerrainManager::IsAreaLive(const SArea* area, const char* where)
{
	// pointer compares only: a dead area must not be read
	for (const SMobileType& mt : areaData->mobileType) {
		if (!mt.area.empty() && (area >= &mt.area.front()) && (area <= &mt.area.back())) {
			return true;
		}
	}
	if ((++staleAreaN <= 5) || (staleAreaN % 100 == 0)) {
		circuit->LOG("apex: stale-area at=%s n=%i frame=%i", where, staleAreaN, circuit->GetLastFrame());
	}
	return false;
}

bool CTerrainManager::CanMoveToPos(SArea* area, const AIFloat3& destination)
{
	const int iS = GetSectorIndex(destination);
	if (!terrainData->IsSectorValid(iS)) {
		return false;
	}
	if (area == nullptr) {  // either a flying unit or a unit was somehow created at an impossible position
		return true;
	}
	if (!IsAreaLive(area, "move")) {
		return false;
	}
	if (area == GetSectorList(area)[iS].area) {
		return true;
	}
	return false;
}

AIFloat3 CTerrainManager::GetBuildPosition(CCircuitDef* cdef, const AIFloat3& position)
{
	AIFloat3 pos = position;
//	CorrectPosition(pos);
	const int iS = GetSectorIndex(pos);

	SMobileType* mobileType = GetMobileTypeById(cdef->GetMobileId());
	SImmobileType* immobileType = GetImmobileTypeById(cdef->GetImmobileId());
	if (mobileType != nullptr) {  // a factory or mobile unit
		SAreaSector* AS = GetAlternativeSector(nullptr, iS, mobileType);
		if (immobileType != nullptr) {  // a factory
			SSector* sector = GetAlternativeSector(AS->area, iS, immobileType);
			return (sector == nullptr) ? -RgtVector : sector->position;
		} else {
			return AS->S->position;
		}
	} else if (immobileType != nullptr) {  // buildings
		return GetClosestSector(immobileType, iS)->position;
	} else {
		return pos;  // flying units
	}
}

AIFloat3 CTerrainManager::GetMovePosition(SArea* sourceArea, const AIFloat3& position)
{
	AIFloat3 pos = position;
//	CorrectPosition(pos);
	const int iS = GetSectorIndex(pos);
	if ((sourceArea == nullptr) || !circuit->IsPosOnMap(pos) || !IsAreaLive(sourceArea, "movepos")) {
		return pos;
	}
	SAreaSector* closest = GetClosestSector(sourceArea, iS);
	return (closest == nullptr) ? pos : closest->S->position;
}

AIFloat3 CTerrainManager::ShiftPos(CCircuitDef* cdef, const AIFloat3& position, float range, bool isOrtho)
{
	int clusterId = circuit->GetMetalManager()->FindNearestCluster(position);
	return ShiftPos(cdef, position, clusterId, range, isOrtho);
}

AIFloat3 CTerrainManager::ShiftPos(CCircuitDef* cdef, const AIFloat3& position, int clusterId, float range, bool isOrtho)
{
	AIFloat3 newPos;
	if (clusterId < 0) {
		newPos = utils::get_radial_pos(position, range);
	} else {
		const CMetalData::Clusters& clusters = circuit->GetMetalManager()->GetClusters();
		const CMetalData::SCluster& cluster = clusters[clusterId];
		if (cluster.idxSpots.size() == 1) {
			newPos = utils::get_radial_pos(position, range);
		} else {
			if (isOrtho) {
				const AIFloat3 shift = (cluster.position - position).Normalize2D();
				const AIFloat3 shifts[2] = {AIFloat3(shift.z, shift.y, -shift.x), AIFloat3(-shift.z, shift.y, shift.x)};
				int index = 0;
				if (shifts[0].dot2D(GetTerrainCenter() - position) < 0.f) {
					index = 1;
				}
				newPos = position + shifts[index] * range;
				CorrectPosition(newPos);
				if (CanBeBuiltAt(cdef, newPos)) {
					return newPos;
				} else {
					newPos = position + shifts[++index & 1] * range;
				}
			} else {
				if (cluster.position.SqDistance2D(position) < SQUARE(SQUARE_SIZE)) {
					newPos = utils::get_radial_pos(position, range);
				} else {
					newPos = position + (cluster.position - position).Normalize2D() * range;
				}
			}
		}
	}
	CorrectPosition(newPos);
	return CanBeBuiltAt(cdef, newPos) ? newPos : GetBuildPosition(cdef, newPos);
}

std::vector<SAreaSector>& CTerrainManager::GetSectorList(SArea* sourceArea)
{
	if ((sourceArea == nullptr) || (sourceArea->mobileType == nullptr)) {  // It flies or it's immobile
		return areaData->sectorAirType;
	}
	return sourceArea->mobileType->sector;
}

SAreaSector* CTerrainManager::GetClosestSectorWithAltitude(SArea* sourceArea, const int destinationSIndex, const int altitude)
{
	std::vector<SAreaSector>& TMSectors = GetSectorList(sourceArea);
	if (sourceArea == TMSectors[destinationSIndex].area) {
		return &TMSectors[destinationSIndex];
	}

	const AIFloat3& destination = TMSectors[destinationSIndex].S->position;
	SAreaSector* SClosest = nullptr;
	float sqDisClosest = std::numeric_limits<float>::max();
	for (auto& iS : sourceArea->sector) {
		float sqDist = iS.second->S->position.SqDistance2D(destination);
		if ((sqDist < sqDisClosest) && (terrainData->GetTASector(iS.first).GetMinAltitude() >= altitude)) {
			SClosest = iS.second;
			sqDisClosest = sqDist;
		}
	}
	return SClosest;
}

SAreaSector* CTerrainManager::GetClosestSector(SArea* sourceArea, const int destinationSIndex)
{
	auto iAS = sourceArea->sectorClosest.find(destinationSIndex);
	if (iAS != sourceArea->sectorClosest.end()) {  // It's already been determined
		return iAS->second;
	}

	std::vector<SAreaSector>& TMSectors = GetSectorList(sourceArea);
	if (sourceArea == TMSectors[destinationSIndex].area) {
		sourceArea->sectorClosest[destinationSIndex] = &TMSectors[destinationSIndex];
		return &TMSectors[destinationSIndex];
	}

	const AIFloat3& destination = TMSectors[destinationSIndex].S->position;
	SAreaSector* SClosest = nullptr;
	float sqDisClosest = std::numeric_limits<float>::max();
	for (auto& iS : sourceArea->sector) {
		float sqDist = iS.second->S->position.SqDistance2D(destination);  // TODO: Consider SqDistance() instead of 2D
		if (sqDist < sqDisClosest) {
			SClosest = iS.second;
			sqDisClosest = sqDist;
		}
	}
	sourceArea->sectorClosest[destinationSIndex] = SClosest;
	return SClosest;
}

SSector* CTerrainManager::GetClosestSector(SImmobileType* sourceIT, const int destinationSIndex)
{
	auto iS = sourceIT->sectorClosest.find(destinationSIndex);
	if (iS != sourceIT->sectorClosest.end()) {  // It's already been determined
		return iS->second;
	}

	if (sourceIT->sector.find(destinationSIndex) != sourceIT->sector.end()) {
		SSector* SClosest = &areaData->sector[destinationSIndex];
		sourceIT->sectorClosest[destinationSIndex] = SClosest;
		return SClosest;
	}

	const AIFloat3& destination = areaData->sector[destinationSIndex].position;
	SSector* SClosest = nullptr;
	float sqDisClosest = std::numeric_limits<float>::max();
	for (auto& iS : sourceIT->sector) {
		float sqDist = iS.second->position.SqDistance2D(destination);  // TODO: Consider SqDistance() instead of 2D
		if (sqDist < sqDisClosest) {
			SClosest = iS.second;
			sqDisClosest = sqDist;
		}
	}
	sourceIT->sectorClosest[destinationSIndex] = SClosest;
	return SClosest;
}

SAreaSector* CTerrainManager::GetAlternativeSector(SArea* sourceArea, const int sourceSIndex, SMobileType* destinationMT)
{
	std::vector<SAreaSector>& TMSectors = GetSectorList(sourceArea);
	auto iMS = TMSectors[sourceSIndex].sectorAlternativeM.find(destinationMT);
	if (iMS != TMSectors[sourceSIndex].sectorAlternativeM.end()) {  // It's already been determined
		return iMS->second;
	}

	if (destinationMT == nullptr) {  // flying unit movetype
		return &TMSectors[sourceSIndex];
	}

	if ((sourceArea != nullptr) && (sourceArea != TMSectors[sourceSIndex].area)) {
		return GetAlternativeSector(sourceArea, GetSectorIndex(GetClosestSector(sourceArea, sourceSIndex)->S->position), destinationMT);
	}

	const AIFloat3& position = TMSectors[sourceSIndex].S->position;
	SAreaSector* bestAS = nullptr;
	SArea* largestArea = destinationMT->areaLargest;
	float bestDistance = -1.0;
	float bestMidDistance = -1.0;
	const std::vector<SArea>& TMAreas = destinationMT->area;
	for (auto& area : TMAreas) {
		if (area.areaUsable || !largestArea->areaUsable) {
			SAreaSector* CAS = GetClosestSector(const_cast<SArea*>(&area), sourceSIndex);
			float midDistance; // how much of a gap exists between the two areas (source & destination)
			if ((sourceArea == nullptr) || (sourceArea == TMSectors[GetSectorIndex(CAS->S->position)].area)) {
				midDistance = 0.0;
			} else {
				midDistance = CAS->S->position.distance2D(GetClosestSector(sourceArea, GetSectorIndex(CAS->S->position))->S->position);
			}
			if ((bestMidDistance < 0) || (midDistance < bestMidDistance)) {
				bestMidDistance = midDistance;
				bestAS = nullptr;
				bestDistance = -1.0;
			}
			if (midDistance == bestMidDistance) {
				float distance = position.distance2D(CAS->S->position);
				if ((bestAS == nullptr) || (distance * area.percentOfMap < bestDistance * bestAS->area->percentOfMap)) {
					bestAS = CAS;
					bestDistance = distance;
				}
			}
		}
	}

	TMSectors[sourceSIndex].sectorAlternativeM[destinationMT] = bestAS;
	return bestAS;
}

SSector* CTerrainManager::GetAlternativeSector(SArea* destinationArea, const int sourceSIndex, SImmobileType* destinationIT)
{
	std::vector<SAreaSector>& TMSectors = GetSectorList(destinationArea);
	auto iMS = TMSectors[sourceSIndex].sectorAlternativeI.find(destinationIT);
	if (iMS != TMSectors[sourceSIndex].sectorAlternativeI.end()) {  // It's already been determined
		return iMS->second;
	}

	SSector* closestS = nullptr;
	if (destinationArea != nullptr) {
		if (destinationArea != TMSectors[sourceSIndex].area) {
			closestS = GetAlternativeSector(destinationArea, GetSectorIndex(GetClosestSector(destinationArea, sourceSIndex)->S->position), destinationIT);
		} else {
			const AIFloat3& position = areaData->sector[sourceSIndex].position;
			float closestDistance = std::numeric_limits<float>::max();
			for (auto& iS : destinationArea->sector) {
				float sqDist = iS.second->S->position.SqDistance2D(position);  // TODO: Consider SqDistance() instead of 2D
				if (sqDist < closestDistance) {
					closestS = iS.second->S;
					closestDistance = sqDist;
				}
			}
		}
	}

	TMSectors[sourceSIndex].sectorAlternativeI[destinationIT] = closestS;
	return closestS;
}

// NOTE: Slow after terra-update with many calls in single frame
bool CTerrainManager::CanBeBuiltAt(CCircuitDef* cdef, const AIFloat3& position, const float range)
{
	const int iS = GetSectorIndex(position);
	SSector* sector;
	SMobileType* mobileType = GetMobileTypeById(cdef->GetMobileId());
	SImmobileType* immobileType = GetImmobileTypeById(cdef->GetImmobileId());
	if (mobileType != nullptr) {  // a factory or mobile unit
		SAreaSector* AS = GetAlternativeSector(nullptr, iS, mobileType);
		if (AS == nullptr) {
			return false;  // FIXME: do not use units with typeUsable=false
		}
		if (immobileType != nullptr) {  // a factory
			sector = GetAlternativeSector(AS->area, iS, immobileType);
			if (sector == nullptr) {
				return false;
			}
		} else {
			sector = AS->S;
		}
	} else if (immobileType != nullptr) {  // buildings
		sector = GetClosestSector(immobileType, iS);
		if (sector == nullptr) {
			return false;  // FIXME: do not use buildings with typeUsable=false
		}
	} else {
		return true;  // flying units
	}

	if (sector == &GetSector(iS)) {  // the current sector is the best sector
		return true;
	}
	return sector->position.distance2D(GetSector(iS).position) < range;
}

bool CTerrainManager::CanBeBuiltAt(CCircuitDef* cdef, const AIFloat3& position)
{
	const int iS = GetSectorIndex(position);
	SMobileType* mobileType = GetMobileTypeById(cdef->GetMobileId());
	SImmobileType* immobileType = GetImmobileTypeById(cdef->GetImmobileId());
	if (mobileType != nullptr) {  // a factory or mobile unit
		if (mobileType->sector[iS].S == nullptr) {
			return false;
		}
		if (immobileType != nullptr) {  // a factory
			if (immobileType->sector.find(iS) == immobileType->sector.end()) {
				return false;
			}
		}
	} else if (immobileType != nullptr) {  // buildings
		if (immobileType->sector.find(iS) == immobileType->sector.end()) {
			return false;
		}
	}
	return true;
}

void CTerrainManager::AddZone(float x1, float z1, float x2, float z2, int allowId)
{
	CCircuitDef* a = (allowId >= 0) ? circuit->GetCircuitDef(allowId) : nullptr;
	const int ax = (a != nullptr) ? a->GetDef()->GetXSize() : -1;
	const int az = (a != nullptr) ? a->GetDef()->GetZSize() : -1;
	zones.push_back({std::min(x1, x2), std::min(z1, z2), std::max(x1, x2), std::max(z1, z2), allowId, ax, az});
}

bool CTerrainManager::ZoneRefuses(CCircuitDef* cdef, const AIFloat3& pos, int facing) const
{
	if (zones.empty() || (cdef == nullptr) || cdef->IsMobile()) {
		return false;
	}
	float hx = cdef->GetDef()->GetXSize() * SQUARE_SIZE * 0.5f;
	float hz = cdef->GetDef()->GetZSize() * SQUARE_SIZE * 0.5f;
	if ((facing & 1) != 0) {
		std::swap(hx, hz);
	}
	// Refused only when no zone it overlaps admits it: one strip is held once per turret it may take.
	bool overlaps = false;
	for (const SZone& z : zones) {
		if (!((pos.x + hx > z.x1 + 1.f) && (pos.x - hx < z.x2 - 1.f) && (pos.z + hz > z.z1 + 1.f) && (pos.z - hz < z.z2 - 1.f))) {
			continue;
		}
		if (cdef->GetId() == z.allowId) {   // the defs the script reserved for, never a building of the same size
			return false;
		}
		overlaps = true;
	}
	return overlaps;
}

bool CTerrainManager::CanBeBuiltAtSafe(CCircuitDef* cdef, const AIFloat3& position)
{
	if (circuit->GetThreatMap()->GetBuilderThreatAt(position) > THREAT_MIN) {
		return false;
	}
	return CanBeBuiltAt(cdef, position);
}

bool CTerrainManager::FootprintOnSpot(CCircuitDef* cdef, const AIFloat3& pos, int facing) const
{
	if ((cdef == nullptr) || !utils::is_valid(pos)) {
		return false;
	}
	// FindBuildSiteByMask's own footprint cells, so both answer for one square.
	UnitDef* unitDef = cdef->GetDef();
	const bool swap = (facing == UNIT_FACING_EAST) || (facing == UNIT_FACING_WEST);
	const int xssize = (swap ? unitDef->GetZSize() : unitDef->GetXSize()) / 2;
	const int zssize = (swap ? unitDef->GetXSize() : unitDef->GetZSize()) / 2;
	const int x1 = int(pos.x / (SQUARE_SIZE * 2)) - (xssize / 2);
	const int z1 = int(pos.z / (SQUARE_SIZE * 2)) - (zssize / 2);
	const SBlockingMap::SM spotMask = STRUCT_BIT(MEX) | STRUCT_BIT(GEO);
	for (int z = z1; z < z1 + zssize; ++z) {
		for (int x = x1; x < x1 + xssize; ++x) {
			if (!blockingMap.IsInBounds(x, z)) {
				continue;
			}
			if (blockingMap.grid[z * blockingMap.columns + x].blockerMask & spotMask) {
				return true;
			}
		}
	}
	return false;
}

bool CTerrainManager::FactoryExitOpen(CCircuitDef* cdef, const AIFloat3& pos, int facing) const
{
	if (cdef == nullptr) {
		return false;
	}
	SMobileType* exitMt = nullptr;
	for (CCircuitDef::Id pid : cdef->GetBuildOptions()) {
		CCircuitDef* pd = circuit->GetCircuitDef(pid);
		if ((pd != nullptr) && pd->IsMobile() && !pd->IsAbleToFly()) {
			exitMt = GetMobileTypeById(pd->GetMobileId());
			if (exitMt != nullptr) {
				break;
			}
		}
	}
	if (exitMt == nullptr) {
		return true;
	}
	const float exitStep = std::max(cdef->GetDef()->GetXSize(), cdef->GetDef()->GetZSize()) * SQUARE_SIZE;
	SArea* seen[2] = {nullptr, nullptr};
	for (int k = 1; k <= 2; ++k) {
		AIFloat3 p = pos;
		switch (facing) {
			default:
			case UNIT_FACING_SOUTH: p.z += exitStep * k; break;
			case UNIT_FACING_EAST:  p.x += exitStep * k; break;
			case UNIT_FACING_NORTH: p.z -= exitStep * k; break;
			case UNIT_FACING_WEST:  p.x -= exitStep * k; break;
		}
		const int iS = GetSectorIndex(p);
		if ((iS < 0) || (iS >= (int)exitMt->sector.size())) {
			return false;
		}
		seen[k - 1] = exitMt->sector[iS].area;
		if (seen[k - 1] == nullptr) {
			return false;
		}
	}
	return seen[0] == seen[1];
}

bool CTerrainManager::CanReachAt(CCircuitUnit* unit, const AIFloat3& destination, const float range)
{
	// Off the map the sector index is outside the grid GetClosestSector indexes.
	if (!circuit->IsPosOnMap(destination)) {
		return false;
	}
	if (unit->GetCircuitDef()->GetImmobileId() != -1) {  // A hub or factory
		return unit->GetPos(circuit->GetLastFrame()).SqDistance2D(destination) < SQUARE(range);
	}
	SArea* area = unit->GetArea();
	if (area == nullptr) {  // A flying unit
		return true;
	}
	if (!IsAreaLive(area, "reachunit")) {
		return false;
	}
	const int iS = GetSectorIndex(destination);
	if (area->sector.find(iS) != area->sector.end()) {
		return true;
	}
	SAreaSector* closest = GetClosestSector(area, iS);
	return (closest != nullptr) && (closest->S->position.SqDistance2D(destination) < SQUARE(range));
}

bool CTerrainManager::CanReachAtSafe(CCircuitUnit* unit, const AIFloat3& destination, const float range, const float threat)
{
	if (!circuit->IsPosOnMap(destination)) {
		return false;
	}
	if (circuit->GetThreatMap()->GetThreatAt(destination) > threat) {
		return false;
	}
	return CanReachAt(unit, destination, range);
}

bool CTerrainManager::CanReachAtSafe2(CCircuitUnit* unit, const AIFloat3& destination, const float range)
{
	if (circuit->GetInflMap()->GetInfluenceAt(destination) < -INFL_EPS) {
		return false;
	}
	return CanReachAt(unit, destination, range);
}

bool CTerrainManager::CanMobileReachAt(SArea* area, const AIFloat3& destination, const float range)
{
	if (area == nullptr) {  // A flying unit
		return true;
	}
	// Off the map the sector index is outside the grid GetClosestSector indexes.
	if (!circuit->IsPosOnMap(destination) || !IsAreaLive(area, "reach")) {
		return false;
	}
	const int iS = GetSectorIndex(destination);
	if (area->sector.find(iS) != area->sector.end()) {
		return true;
	}
	SAreaSector* closest = GetClosestSector(area, iS);  // null for an area with no sectors
	return (closest != nullptr) && (closest->S->position.SqDistance2D(destination) < SQUARE(range));
}

bool CTerrainManager::CanMobileReachAtSafe(SArea* area, const AIFloat3& destination, const float range, const float threat)
{
	if (circuit->GetThreatMap()->GetBuilderThreatAt(destination) > threat) {
		return false;
	}
	return CanMobileReachAt(area, destination, range);
}

const bwem::CArea* CTerrainManager::GetTAArea(const springai::AIFloat3& pos) const
{
	const int iS = terrainData->GetSectorIndex(pos);
	const int id = terrainData->GetTASector(iS).GetAreaId();
	if (id <= 0) {
		return nullptr;
	}
	return const_cast<const CTerrainData*>(terrainData)->GetArea(id);
}

void CTerrainManager::UpdateAreaUsers(int interval)
{
	ZoneScopedN(__PRETTY_FUNCTION__);

	areaData = terrainData->GetNextAreaData();
	const int frame = circuit->GetLastFrame();
	for (auto& kv : circuit->GetTeamUnits()) {
		CCircuitUnit* unit = kv.second;

		// Similar to GetCurrentMapArea
		SArea* area = nullptr;  // flying units & buildings
		SMobileType* mobileType = GetMobileTypeById(unit->GetCircuitDef()->GetMobileId());
		if (mobileType != nullptr) {
			// other mobile units & their factories
			AIFloat3 pos = unit->GetPos(frame);
//			CorrectPosition(pos);
			const int iS = GetSectorIndex(pos);

			area = mobileType->sector[iS].area;
			if (area == nullptr) {  // unit outside of valid area
				// TODO: Rescue operation
				SAreaSector* sector = GetAlternativeSector(nullptr, iS, mobileType);
				if (sector != nullptr) {
					area = sector->area;
				} else {
					circuit->Garbage(unit, "helpless");
				}
			}
		}
		unit->SetArea(area);
	}

	circuit->GetEnemyManager()->UpdateAreaUsers(circuit);  // AllyTeam
	enemyAreas = circuit->GetEnemyManager()->GetEnemyAreas();

	circuit->GetBuilderManager()->UpdateAreaUsers();

	// stagger area update
	circuit->GetScheduler()->RunJobAfter(CScheduler::GameJob([this]() {
		circuit->GetPathfinder()->UpdateAreaUsers(this);
		MarkBusPath();

		OnAreaUsersUpdated();
	}), interval);
}

#ifdef DEBUG_VIS
void CTerrainManager::UpdateVis()
{
	if (isWidgetDrawing) {
		std::ostringstream cmd;
		cmd << "ai_blk_data:";
		for (int z = 0; z < blockingMap.rows; ++z) {
			for (int x = 0; x < blockingMap.columns; ++x) {
				const char value = blockingMap.IsBlocked(x, z, STRUCT_BIT(ALL));
				cmd.write(&value, 1);
			}
		}
		std::string s = cmd.str();
		circuit->GetLua()->CallRules(s.c_str(), s.size());
	}

	if (dbgTextureId < 0) {
		return;
	}

	for (unsigned i = 0; i < blockingMap.gridLow.size(); ++i) {
		dbgMap[i] = (blockingMap.gridLow[i].blockerMask > 0) ? 1.0f : 0.0f;
	}
	circuit->GetDebugDrawer()->UpdateOverlayTexture(dbgTextureId, dbgMap, 0, 0, blockingMap.columnsLow, blockingMap.rowsLow);
	circuit->GetDebugDrawer()->DrawMap(sdlWindowId, dbgMap, {220, 220, 0, 0});
}

void CTerrainManager::ToggleVis()
{
	if (dbgTextureId < 0) {
		// /cheat
		// /debugdrawai
		// /team N
		// /spectator
		// "~block"
		dbgMap = new float [blockingMap.gridLow.size()];
		for (unsigned i = 0; i < blockingMap.gridLow.size(); ++i) {
			dbgMap[i] = (blockingMap.gridLow[i].blockerMask > 0) ? 1.0f : 0.0f;
		}
		dbgTextureId = circuit->GetDebugDrawer()->AddOverlayTexture(dbgMap, blockingMap.columnsLow, blockingMap.rowsLow);
		circuit->GetDebugDrawer()->SetOverlayTexturePos(dbgTextureId, 0.50f, 0.25f);
		circuit->GetDebugDrawer()->SetOverlayTextureSize(dbgTextureId, 0.40f, 0.40f);
		circuit->GetDebugDrawer()->SetOverlayTextureLabel(dbgTextureId, "Blocking Map");

		std::string label = utils::int_to_string(circuit->GetSkirmishAIId(), "Circuit AI [%i] :: Blocking Map (low)");
		sdlWindowId = circuit->GetDebugDrawer()->AddSDLWindow(blockingMap.columnsLow, blockingMap.rowsLow, label.c_str());
		circuit->GetDebugDrawer()->DrawMap(sdlWindowId, dbgMap, {220, 220, 0, 0});
	} else {
		circuit->GetDebugDrawer()->DelOverlayTexture(dbgTextureId);
		circuit->GetDebugDrawer()->DelSDLWindow(sdlWindowId);
		dbgTextureId = sdlWindowId = -1;
		delete[] dbgMap;
	}
}

void CTerrainManager::ToggleWidgetDraw()
{
	std::string cmd("ai_thr_draw:");
	std::string result = circuit->GetLua()->CallRules(cmd.c_str(), cmd.size());

	isWidgetDrawing = (result == "1");
	if (isWidgetDrawing) {
		cmd = utils::int_to_string(16, "ai_thr_size:%i");
		cmd += utils::float_to_string(0, " %f");
		circuit->GetLua()->CallRules(cmd.c_str(), cmd.size());

		UpdateVis();
	}
}
#endif

} // namespace circuit
