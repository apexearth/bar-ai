/*
 * FactoryTask.cpp
 *
 *  Created on: Jan 30, 2015
 *      Author: rlcevg
 */

#include "task/builder/FactoryTask.h"
#include "module/BuilderManager.h"
#include "module/FactoryManager.h"
#include "setup/SetupManager.h"
#include "scheduler/Scheduler.h"
#include "terrain/TerrainManager.h"
#include "CircuitAI.h"
#include "util/Utils.h"

#include "spring/SpringCallback.h"
#include "spring/SpringMap.h"

#include "AISCommands.h"

namespace circuit {

using namespace springai;

static int opposite[] = {
	UNIT_FACING_NORTH,
	UNIT_FACING_WEST,
	UNIT_FACING_SOUTH,
	UNIT_FACING_EAST
};

CBFactoryTask::CBFactoryTask(ITaskModule* mgr, Priority priority,
							 CCircuitDef* buildDef, CCircuitDef* reprDef, const AIFloat3& position,
							 SResource cost, float shake, bool isPlop, int timeout)
		: IBuilderTask(mgr, priority, buildDef, position, Type::BUILDER, BuildType::FACTORY, cost, shake, timeout)
		, reprDef(reprDef)
		, isPlop(isPlop)
{
	manager->GetCircuit()->GetFactoryManager()->AddFactory(buildDef);
}

CBFactoryTask::CBFactoryTask(ITaskModule* mgr)
		: IBuilderTask(mgr, Type::BUILDER, BuildType::FACTORY)
		, reprDef(nullptr)
		, isPlop(false)
{
}

CBFactoryTask::~CBFactoryTask()
{
}

void CBFactoryTask::Start(CCircuitUnit* unit)
{
	if (isPlop) {
		Execute(unit);
	} else {
		IBuilderTask::Start(unit);
	}
}

void CBFactoryTask::Update()
{
	if (!isPlop) {
		IBuilderTask::Update();
	}
}

void CBFactoryTask::Cancel()
{
	IBuilderTask::Cancel();

	if (target == nullptr) {
		manager->GetCircuit()->GetFactoryManager()->DelFactory(buildDef);
	}
}

void CBFactoryTask::Activate()
{
	manager->GetCircuit()->GetFactoryManager()->ApplySwitchFrame();
	IBuilderTask::Activate();
}

void CBFactoryTask::FindBuildSite(CCircuitUnit* builder, const AIFloat3& pos, float searchRadius)
{
	CCircuitAI* circuit = manager->GetCircuit();
	// A FACTORY IS THE WORST THING TO PARK ON TOP OF ITS OWN BUILDER: the
	// biggest footprint we place, and nothing can start until whoever ordered
	// it has been pushed off the whole apron. Same rule as
	// IBuilderTask::FindBuildSite, and the same last-resort relaxation below --
	// a factory that can only stand here still stands here.
	const float selfClear = SelfClearance(builder, buildDef);
	const AIFloat3 builderPos = builder->GetPos(circuit->GetLastFrame());
	circuit->GetTerrainManager()->siteStat = {};
	const SStanding standing = GatherStanding(pos, searchRadius);
	if (!TryBuildSite(builder, pos, searchRadius, selfClear, false, builderPos, standing)
		&& (selfClear > 0.f))
	{
		TryBuildSite(builder, pos, searchRadius, selfClear, true, builderPos, standing);
	}
}

// Nothing moves within a frame: the friendly buildings are read once a search, not once a cell.
CBFactoryTask::SStanding CBFactoryTask::GatherStanding(const AIFloat3& pos, float searchRadius) const
{
	CCircuitAI* circuit = manager->GetCircuit();
	const float reach = searchRadius + 1000.f;   // the longest door and lane tested from the outermost cell
	SStanding st;
	st.x0 = pos.x - reach;
	st.z0 = pos.z - reach;
	st.dim = int(reach * 2.f / SStanding::BIN) + 1;
	st.bins.resize(st.dim * st.dim);
	circuit->UpdateFriendlyUnits();
	auto& units = circuit->GetCallback()->GetFriendlyUnitsIn(pos, reach);
	for (springai::Unit* u : units) {
		auto [cand, isTeam] = circuit->GetTeamOrAllyUnit(u);
		CCircuitDef* cd = (cand == nullptr) ? nullptr : cand->GetCircuitDef();
		if ((cd == nullptr) || cd->IsMobile()) {
			continue;
		}
		SStanding::SBody b;
		const AIFloat3& up = cand->GetPos(circuit->GetLastFrame());
		b.x = up.x;
		b.z = up.z;
		b.half = std::max(cd->GetDef()->GetXSize(), cd->GetDef()->GetZSize()) * SQUARE_SIZE * 0.5f;
		st.maxHalf = std::max(st.maxHalf, b.half);
		const int bx = utils::clamp(int((b.x - st.x0) / SStanding::BIN), 0, st.dim - 1);
		const int bz = utils::clamp(int((b.z - st.z0) / SStanding::BIN), 0, st.dim - 1);
		st.bins[bz * st.dim + bx].push_back(b);
		if (cd->IsBuilder()) {
			SStanding::SDoor d{b, 0.f, 0.f};
			switch (u->GetBuildingFacing()) {
				default:
				case UNIT_FACING_SOUTH: d.fz = 1.f; break;
				case UNIT_FACING_EAST:  d.fx = 1.f; break;
				case UNIT_FACING_NORTH: d.fz = -1.f; break;
				case UNIT_FACING_WEST:  d.fx = -1.f; break;
			}
			st.doors.push_back(d);
		}
	}
	utils::free(units);
	return st;
}

// underfoot: only the ground the first attempt left out, within selfClear of the builder.
bool CBFactoryTask::TryBuildSite(CCircuitUnit* builder, const AIFloat3& pos,
		float searchRadius, float selfClear, bool underfoot, const AIFloat3& builderPos, const SStanding& standing)
{
	CCircuitAI* circuit = manager->GetCircuit();
	CMap* map = circuit->GetMap();
	auto clearsBuilder = [selfClear, underfoot, &builderPos](const AIFloat3& p) {
		return (selfClear <= 0.f) || ((p.SqDistance2D(builderPos) >= SQUARE(selfClear)) != underfoot);
	};
	// apex: THE DOOR MUST OPEN ONTO GROUND ITS UNITS CAN DRIVE (his watched game
	// 2026-09-28: a hover lab faced into a mountain and nothing got out). The
	// footprint test below only asks whether the BUILDING could stand ahead.
	// One and two footprints out, the product's own move type must stand in
	// one connected area.
	CTerrainManager* exitTerrain = circuit->GetTerrainManager();
	const float exitStep = std::max(buildDef->GetDef()->GetXSize(), buildDef->GetDef()->GetZSize()) * SQUARE_SIZE;
	// apex: ...AND NO BUILDING OF OURS OR AN ALLY'S STANDS IN IT (his watch
	// 2026-09-28: a gantry placed facing its own two advanced solars, 128
	// elmos out). Two footprints ahead, the factory's width, at the facing
	// the engine will actually build with.
	auto laneClear = [this, &standing, exitStep](const AIFloat3& bp) {
		AIFloat3 fwd(0.f, 0.f, 0.f);
		switch (facing) {
			default:
			case UNIT_FACING_SOUTH: fwd.z = 1.f; break;
			case UNIT_FACING_EAST:  fwd.x = 1.f; break;
			case UNIT_FACING_NORTH: fwd.z = -1.f; break;
			case UNIT_FACING_WEST:  fwd.x = -1.f; break;
		}
		const float half = exitStep * 0.5f;
		const float pad = standing.maxHalf;
		const AIFloat3 a = bp + fwd * half, z = bp + fwd * (2.f * exitStep);
		const float sx = std::fabs(fwd.z) * half + pad, sz = std::fabs(fwd.x) * half + pad;
		const int bx1 = standing.Bin(std::min(a.x, z.x) - sx, standing.x0);
		const int bx2 = standing.Bin(std::max(a.x, z.x) + sx, standing.x0);
		const int bz1 = standing.Bin(std::min(a.z, z.z) - sz, standing.z0);
		const int bz2 = standing.Bin(std::max(a.z, z.z) + sz, standing.z0);
		for (int bz = bz1; bz <= bz2; ++bz) {
			for (int bx = bx1; bx <= bx2; ++bx) {
				for (const SStanding::SBody& b : standing.bins[bz * standing.dim + bx]) {
					const float rx = b.x - bp.x;
					const float rz = b.z - bp.z;
					const float ahead = rx * fwd.x + rz * fwd.z;
					const float side = std::fabs(rx * fwd.z - rz * fwd.x);
					if ((ahead + b.half > half) && (ahead - b.half < 2.f * exitStep) && (side - b.half < half)) {
						return false;
					}
				}
			}
		}
		return true;
	};
	// apex: ...AND IT STANDS IN NOBODY ELSE'S WAY (his 10-22 hosted game: an unused T1 lab in an ally's open lane).
	// The commit exempted factories from the street test every other building passes (IsFixedSite), and laneClear
	// guards only the new lab's own door. Refused: any part of the footprint on our streets or an in-process ally's
	// (IsInBaseLane, centre and corners), and the footprint over another factory's door -- ours or any ally's, two
	// of its footprints ahead at its own facing, its width. apex_fac_lanes 0 is the old commit.
	const bool othersOn = circuit->GetTunable("apex_fac_lanes", 1.f) > 0.f;
	auto onLanes = [this, circuit](const AIFloat3& bp) {
		const bool turned = (facing == UNIT_FACING_EAST) || (facing == UNIT_FACING_WEST);
		const float hx = (turned ? buildDef->GetDef()->GetZSize() : buildDef->GetDef()->GetXSize()) * SQUARE_SIZE * 0.5f;
		const float hz = (turned ? buildDef->GetDef()->GetXSize() : buildDef->GetDef()->GetZSize()) * SQUARE_SIZE * 0.5f;
		const AIFloat3 pts[5] = {bp, AIFloat3(bp.x - hx, bp.y, bp.z - hz), AIFloat3(bp.x + hx, bp.y, bp.z - hz),
				AIFloat3(bp.x - hx, bp.y, bp.z + hz), AIFloat3(bp.x + hx, bp.y, bp.z + hz)};
		for (const AIFloat3& q : pts) {
			if (circuit->IsInBaseLane(q)) {
				++circuit->GetTerrainManager()->siteStat.lane;
				return true;
			}
		}
		return false;
	};
	auto othersClear = [this, &standing, othersOn](const AIFloat3& bp) {
		if (!othersOn) {
			return true;
		}
		const bool turned = (facing == UNIT_FACING_EAST) || (facing == UNIT_FACING_WEST);
		const float hx = (turned ? buildDef->GetDef()->GetZSize() : buildDef->GetDef()->GetXSize()) * SQUARE_SIZE * 0.5f;
		const float hz = (turned ? buildDef->GetDef()->GetXSize() : buildDef->GetDef()->GetZSize()) * SQUARE_SIZE * 0.5f;
		for (const SStanding::SDoor& d : standing.doors) {
			const float rx = bp.x - d.body.x;
			const float rz = bp.z - d.body.z;
			const float ahead = rx * d.fx + rz * d.fz;
			const float side = std::fabs(rx * d.fz - rz * d.fx);
			const float extAhead = (d.fx != 0.f) ? hx : hz;
			const float extSide = (d.fx != 0.f) ? hz : hx;
			const float uh = d.body.half;
			if ((ahead + extAhead > uh) && (ahead - extAhead < uh * 5.f) && (side - extSide < uh)) {
				++manager->GetCircuit()->GetTerrainManager()->siteStat.door;
				return false;
			}
		}
		return true;
	};
	auto exitOpen = [this, exitTerrain, &laneClear, &othersClear](const AIFloat3& bp) {
		return othersClear(bp) && laneClear(bp) && exitTerrain->FactoryExitOpen(buildDef, bp, facing);
	};
	// apex: ...NOR ON A TEAMMATE'S EXIT PATH, AND ITS OWN DOOR LEADS OUT (crowd8: labs and air plants placed on other
	// seats' exit paths by the handed-site branch below, which takes a site the engine accepts without the blocking
	// map; gantries placed into nano blocks with no way out). Asked once per final candidate -- the engine path is
	// dear -- not per spiral step.
	CCircuitDef* exitMobile = circuit->GetFactoryManager()->GetLargestDef(buildDef);
	const AIFloat3 exitGoal = circuit->GetSetupManager()->GetLanePos();
	auto leadsOut = [this, circuit, exitTerrain, exitMobile, &exitGoal](const AIFloat3& bp) {
		if (exitTerrain->OnTeamExitPath(buildDef, bp, facing)) {
			circuit->LOG("apex: fac-site-refused t=%i %s at=%.0f,%.0f why=exit-path", circuit->GetTeamId(),
					buildDef->GetDef()->GetName(), bp.x, bp.z);
			return false;
		}
		if ((exitMobile != nullptr) && !exitTerrain->DoorEscapes(buildDef, exitMobile, bp, facing, exitGoal)) {
			circuit->LOG("apex: fac-site-refused t=%i %s at=%.0f,%.0f why=dead-end facing=%i", circuit->GetTeamId(),
					buildDef->GetDef()->GetName(), bp.x, bp.z, facing);
			return false;
		}
		return true;
	};
	// The handed site as is -- but the engine's test passes an unclaimed metal
	// spot, which the spiral below would refuse (a corlab on its own mex spot).
	if ((facing != UNIT_NO_FACING) && clearsBuilder(pos)
		&& map->IsPossibleToBuildAt(buildDef->GetDef(), pos, facing)
		&& !exitTerrain->ZoneRefuses(buildDef, pos, facing)   // held ground (apex zones)
		&& !exitTerrain->FootprintOnSpot(buildDef, pos, facing) && !(othersOn && onLanes(pos)) && exitOpen(pos) && leadsOut(pos)) {
		circuit->LOG("apex: fac-site-taken t=%i %s asked=%.0f,%.0f fails=%i at=%.0f,%.0f facing=%i",
				circuit->GetTeamId(), buildDef->GetDef()->GetName(), position.x, position.z, buildFails, pos.x, pos.z, facing);
		SetBuildPos(pos);
		return true;
	}
	if ((facing != UNIT_NO_FACING) && (selfClear > 0.f) && !underfoot) {
		circuit->LOG("apex: fac-site-moved t=%i %s asked=%.0f,%.0f fails=%i at=%.0f,%.0f facing=%i clears=%i possible=%i spot=%i lane=%i exit=%i others=%i",
				circuit->GetTeamId(), buildDef->GetDef()->GetName(), position.x, position.z, buildFails, pos.x, pos.z, facing,
				clearsBuilder(pos) ? 1 : 0, map->IsPossibleToBuildAt(buildDef->GetDef(), pos, facing) ? 1 : 0,
				exitTerrain->FootprintOnSpot(buildDef, pos, facing) ? 1 : 0, laneClear(pos) ? 1 : 0,
				exitTerrain->FactoryExitOpen(buildDef, pos, facing) ? 1 : 0, (othersClear(pos) && !(othersOn && onLanes(pos))) ? 1 : 0);
	}

	FindFacing(pos);

	CTerrainManager* terrainMgr = circuit->GetTerrainManager();
	const float reachDist = builder->GetCircuitDef()->GetBuildDistance();
	auto groundOpen = [this, terrainMgr, builder, reachDist, othersOn, &onLanes](const AIFloat3& p) {
		return terrainMgr->CanReachAtSafe(builder, p, reachDist)
				&& ((reprDef == nullptr) || terrainMgr->CanBeBuiltAt(reprDef, p))
				&& !(othersOn && onLanes(p));
	};
	// Asked once a cell for the four facings and both attempts.
	const int side = int(1000.f + searchRadius) * 2 / SQUARE_SIZE + 1;
	auto kept = [this, side, &standing](std::vector<char>* table, const AIFloat3& p, auto&& ask) {
		const bool turned = (facing == UNIT_FACING_EAST) || (facing == UNIT_FACING_WEST);
		std::vector<char>& cells = table[turned && (buildDef->GetDef()->GetXSize() != buildDef->GetDef()->GetZSize()) ? 1 : 0];
		if (cells.empty()) {
			cells.resize(side * side, 0);
		}
		// cells of one footprint are 16 elmo apart, so each has its own 8-elmo entry
		const int ix = int((p.x - standing.x0) / SQUARE_SIZE), iz = int((p.z - standing.z0) / SQUARE_SIZE);
		if ((ix < 0) || (iz < 0) || (ix >= side) || (iz >= side)) {
			return ask();
		}
		char& k = cells[iz * side + ix];
		if (k == 0) {
			k = ask() ? 1 : 2;
		}
		return k == 1;
	};
	CTerrainManager::TerrainPredicate predicate = [this, map, clearsBuilder, &standing, &kept, &groundOpen, &exitOpen](const AIFloat3& p) {
		return clearsBuilder(p)
				&& kept(standing.ground, p, [&] { return groundOpen(p); })
				&& exitOpen(p)
				&& kept(standing.engine, p, [&] { return map->IsPossibleToBuildAt(buildDef->GetDef(), p, facing); });
	};
	// The ground under the builder is all the second attempt has to look at.
	const float radius = !underfoot ? searchRadius
			: std::min(searchRadius, pos.distance2D(builderPos) + selfClear + SQUARE_SIZE * 4);
	// The predicate reads x and z alone, so it is also asked before the engine's own test: a failing lab search asked
	// the engine whether 14,600 cells could take the building and the lane test then refused nearly all of them.
	const float testSize = std::max(buildDef->GetDef()->GetXSize(), buildDef->GetDef()->GetZSize()) * SQUARE_SIZE;
	auto checkFacing = [this, map, terrainMgr, testSize, &predicate, &pos, radius, &exitOpen, &leadsOut]() {
		AIFloat3 bp = terrainMgr->FindBuildSite(buildDef, pos, radius, facing, predicate, false, false, &predicate);
		if (!utils::is_valid(bp)) {
			return false;
		}

		// decides if a factory should face the opposite direction due to bad terrain
		AIFloat3 posOffset = bp;
		switch (facing) {
			default:
			case UNIT_FACING_SOUTH: {  // z++
				posOffset.z += testSize;
			} break;
			case UNIT_FACING_EAST: {  // x++
				posOffset.x += testSize;
			} break;
			case UNIT_FACING_NORTH: {  // z--
				posOffset.z -= testSize;
			} break;
			case UNIT_FACING_WEST: {  // x--
				posOffset.x -= testSize;
			} break;
		}
		if (map->IsPossibleToBuildAt(buildDef->GetDef(), posOffset, facing) && exitOpen(bp) && leadsOut(bp)) {
			SetBuildPos(bp);
			return true;
		}
		return false;
	};

	if (checkFacing()) {
		return true;
	}
	facing = opposite[facing];
	if (checkFacing()) {
		return true;
	}
	++facing %= 4;
	if (checkFacing()) {
		return true;
	}
	facing = opposite[facing];
	if (checkFacing()) {
		return true;
	}

	// All four facings failed: there is genuinely nowhere here to put this.
	// Only reported for LARGE footprints -- an ordinary lab failing to place is
	// usually a bad search origin, whereas a gantry-sized building failing is
	// what a base packed with old T1 clutter looks like. The script decides
	// whether anything nearby is worth clearing; see CCircuitAI::NoteBuildBlocked.
	// Not while we are only holding ground clear for our own builder: that pass
	// falls through to the relaxed one, which reports for it.
	if ((underfoot || (selfClear <= 0.f)) && (testSize >= SQUARE_SIZE * 8)) {
		circuit->NoteBuildBlocked(pos, buildDef);
	}
	return false;
}

#define SERIALIZE(stream, func)	\
	utils::binary_##func(stream, reprDefId);		\
	utils::binary_##func(stream, isPlop);

bool CBFactoryTask::Load(std::istream& is)
{
	CCircuitDef::Id reprDefId;

	IBuilderTask::Load(is);
	SERIALIZE(is, read)

	CCircuitAI* circuit = manager->GetCircuit();
	reprDef = circuit->GetCircuitDefSafe(reprDefId);

	circuit->GetFactoryManager()->AddFactory(buildDef);
	Activate();  // circuit->GetFactoryManager()->ApplySwitchFrame();
#ifdef DEBUG_SAVELOAD
	manager->GetCircuit()->LOG("%s | reprDefId=%i | isPlop=%i | lastTouched=%i", __PRETTY_FUNCTION__, reprDefId, isPlop, lastTouched);
#endif
	return true;
}

void CBFactoryTask::Save(std::ostream& os) const
{
	CCircuitDef::Id reprDefId = (reprDef != nullptr) ? reprDef->GetId() : -1;

	IBuilderTask::Save(os);
	SERIALIZE(os, write)
#ifdef DEBUG_SAVELOAD
	manager->GetCircuit()->LOG("%s | reprDefId=%i | isPlop=%i", __PRETTY_FUNCTION__, reprDefId, isPlop);
#endif
}

} // namespace circuit
