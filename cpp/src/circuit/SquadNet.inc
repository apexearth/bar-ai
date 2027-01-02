/*
 * Trial (bar-learned, 12-26): where an attack squad goes is asked of the BAR Learned network; BARb's own code still walks and fights.
 * Option squad_net 1. The library is loaded from <AI data dir>/learned, reads the game for itself and may give no order.
 * Included at the end of CircuitAI.cpp.
 */
#include "SSkirmishAICallback.h"
#include <algorithm>
#include <map>
#include <random>
#include <string>

namespace {
struct SqLib {
	bool tried = false;
	int (*init)(int, const struct SSkirmishAICallback*) = nullptr;
	int (*release)(int) = nullptr;
	int (*event)(int, int, const void*) = nullptr;
	int (*ask)(int, int) = nullptr;
	int (*where)(int, int, int*, float*, float*, int) = nullptr;
	int (*pointer)(int, int, int*, float*, float*, float*, int) = nullptr;
};
SqLib gSq;
std::string gSqModel, gSqOrt, gSqPointer;
std::map<int, bool> gLanes;  // squad_gather 2: a seat waits only on its own stretch of the front

int SqNoCommand(int, int, int, int, void*) { return -1; }

const char* SqOption(int, const char* key)
{
	const std::string k = (key != nullptr) ? key : "";
	if (k == "model") return gSqModel.c_str();
	if ((k == "pointer") && !gSqPointer.empty()) return gSqPointer.c_str();
	if (k == "ort_lib") return gSqOrt.c_str();
	if (k == "helpers") return "0";
	if (k == "advise_only") return "1";
	return nullptr;
}
} // namespace

namespace circuit {

struct SLanePush { float unseen = 1.f; int seen[6] = {-1, -1, -1, -1, -1, -1}; bool isOn = false; bool hasLane = false; bool isGo = false; int at = 0; int since = 0; int logAt = 0; int n = 0; };
static std::map<int, SLanePush> gPush;  // by AI id
// units given and not yet seen to be gone: a game may refuse a gift, and then they must be ours again
struct SGiveState { bool isOff = false; std::map<int, int> sent; };
static std::map<int, SGiveState> gGive;  // by AI id
static const struct SSkirmishAICallback* gGiveCb = nullptr;  // the engine's calls, set by every seat's init

void CCircuitAI::SquadNetInit(const struct SSkirmishAICallback* cb)
{
	// AI option "lanes" = 1 turns the lanes on with their settings as tried; without it only what a test names is on, so
	// a game that sends none of our settings plays without them
	const char* lanesOpt = cb->SkirmishAI_OptionValues_getValueByKey(skirmishAIId, "lanes");
	const bool isPlain = (lanesOpt != nullptr) && (std::atoi(lanesOpt) > 0);
	auto opt = [&](const char* key) -> const char* {
		if (isPlain) {
			static const std::map<std::string, const char*> all = {{"squad_gather", "3"}, {"squad_lane", "200"}, {"squad_lend", "1"}, {"squad_push", "1"}};
			auto it = all.find(key);
			return (it != all.end()) ? it->second : nullptr;
		}
		return cb->SkirmishAI_OptionValues_getValueByKey(skirmishAIId, key);
	};
	{
		// the lobby's "Disable Unit Sharing"
		std::string setup = GetGame()->GetSetupScript();
		std::transform(setup.begin(), setup.end(), setup.begin(), [](unsigned char c) { return (char)std::tolower(c); });
		setup.erase(std::remove_if(setup.begin(), setup.end(), [](unsigned char c) { return std::isspace(c); }), setup.end());
		gGiveCb = cb;
		gGive[skirmishAIId] = SGiveState();
		gGive[skirmishAIId].isOff = (setup.find("disable_unit_sharing=1") != std::string::npos) || (setup.find("disable_unit_sharing=true") != std::string::npos);
		LOG("apex: lane-mode t=%i %s sharing %s", teamId, isPlain ? "lanes on" : "as named", gGive[skirmishAIId].isOff ? "OFF" : "on");
	}
	if (const char* h = opt("squad_hold")) {
		squadHold = std::min(std::max(0.f, (float)std::atof(h)), 1.f);
	}
	if (const char* h = opt("squad_fwd")) {
		squadHoldFwd = std::max(0.f, (float)std::atof(h));
	}
	if (const char* h = opt("squad_gather")) {
		isSquadGather = (std::atoi(h) != 0);
		gLanes[skirmishAIId] = (std::atoi(h) >= 2);
		isLaneLine = (std::atoi(h) == 3);
	}
	LOG("apex: squad-gather t=%i %s", teamId, isSquadGather ? "on" : "off");
	if (const char* h = opt("squad_lane")) {
		squadLane = std::max(0.f, (float)std::atof(h));
	}
	LOG("apex: squad-lane t=%i %.1f", teamId, squadLane);
	if (const char* h = opt("squad_lend")) {
		isSquadLend = std::atof(h) > 0.;
	}
	LOG("apex: squad-lend t=%i %s", teamId, isSquadLend ? "on" : "off");
	if (const char* h = opt("squad_push")) {
		gPush[skirmishAIId].isOn = std::atof(h) > 0.;
		gPush[skirmishAIId].unseen = std::max(float(std::atof(h)) - 1.f, 0.f);  // 1: ground not seen is empty, 2: it holds as much as a seat of ours
	}
	LOG("apex: squad-push t=%i %s", teamId, gPush[skirmishAIId].isOn ? "on" : "off");
	LOG("apex: squad-hold t=%i share %.2f forward %.2f", teamId, squadHold, squadHoldFwd);
	const char* on = opt("squad_net");
	if ((on == nullptr) || (std::atoi(on) == 0)) {
		LOG("apex: squad-net t=%i off", teamId);
		return;
	}
	isSmallNet = (std::atoi(on) == 4);
	isSidePointer = (std::atoi(on) == 3) || isSmallNet;
	isSquadLean = (std::atoi(on) == 2) || isSidePointer;
	if (const char* w = opt("squad_lean")) {
		squadLean = std::max(0.f, (float)std::atof(w));
	}
	if (!gSq.tried) {
		gSq.tried = true;
		const char* cfg = cb->DataDirs_getConfigDir(skirmishAIId);
		std::string dir = (cfg != nullptr) ? cfg : "";
		while (!dir.empty() && ((dir.back() == '/') || (dir.back() == '\\'))) dir.pop_back();
		dir += "/learned";
		for (char& c : dir) if ((c == '/') || (c == '\\')) c = LA_SEP;
		gSqModel = dir + LA_SEP + "model";
		gSqOrt = dir + LA_SEP + LA_ORT;
		if (isSmallNet) gSqPointer = dir + LA_SEP + "pointer.onnx";  // one mode for all seats of a game
		std::string err;
		void* h = LaOpen(dir + LA_SEP + LA_LIB, err);
		if (h == nullptr) {
			LOG("apex: squad-net t=%i cannot load %s: %s", teamId, dir.c_str(), err.c_str());
		} else {
			gSq.init = (decltype(gSq.init))LaSym(h, "init");
			gSq.release = (decltype(gSq.release))LaSym(h, "release");
			gSq.event = (decltype(gSq.event))LaSym(h, "handleEvent");
			gSq.ask = (decltype(gSq.ask))LaSym(h, "bl_advise_where");
			gSq.where = (decltype(gSq.where))LaSym(h, "bl_where");
			gSq.pointer = (decltype(gSq.pointer))LaSym(h, "bl_pointer");
		}
	}
	if (!gSq.init || !gSq.release || !gSq.event || !gSq.ask || !gSq.where || (isSmallNet && !gSq.pointer)) {
		LOG("apex: squad-net t=%i FAILED: library not usable", teamId);
		return;
	}
	auto* copy = new SSkirmishAICallback(*cb);  // as long as the game
	copy->Engine_handleCommand = &SqNoCommand;
	copy->SkirmishAI_OptionValues_getValueByKey = &SqOption;
	const int ret = gSq.init(skirmishAIId, copy);
	isSquadNet = (ret == 0);
	LOG("apex: squad-net t=%i %s: init %i lean %.1f model %s", teamId, isSquadNet ? "ON" : "FAILED", ret, isSquadLean ? squadLean : -1.f, isSmallNet ? gSqPointer.c_str() : gSqModel.c_str());
}

float CCircuitAI::SquadNetForward()
{
	if (!isSquadNet || !isSmallNet) {
		return -1.f;
	}
	int seenAt = 0;
	float cell = 0.f;
	float nums[5];
	float place[3];
	return (gSq.pointer(skirmishAIId, 1, &seenAt, &cell, nums, place, 1) >= 0) ? nums[0] : -1.f;
}

// A base is where a seat's things are, not where its commander landed: the 1500 square with the most metal in finished buildings that do not shoot, its middle
// by metal. It moves when another square holds a quarter more than what stands around the old middle. Before the first building: the landing place
struct SLaneBase { AIFloat3 pos = AIFloat3(-1.f, 0.f, -1.f); int at = 0; int moves = 0; };
static std::map<int, SLaneBase> gBase;  // by AI id

static AIFloat3 LaneBase(const CCircuitAI* ai, int t)
{
	return AIFloat3(ai->ReadTeamValue(t, "lnbx", ai->ReadTeamValue(t, "homex", -1.f)), 0.f, ai->ReadTeamValue(t, "lnbz", ai->ReadTeamValue(t, "homez", -1.f)));
}

static void UpdateLaneBase(CCircuitAI* ai, int frame, SLaneBase& b)
{
	if (frame < b.at) {
		return;
	}
	b.at = frame + FRAMES_PER_SEC * 6;
	constexpr float CELL = 500.f;
	std::map<std::pair<int, int>, float> cells;
	std::vector<std::pair<AIFloat3, float>> all;
	for (const auto& kv : ai->GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		if ((u == nullptr) || u->IsDead() || u->GetCircuitDef()->IsMobile() || u->GetCircuitDef()->IsAttacker() || u->GetUnit()->IsBeingBuilt()) {
			continue;
		}
		const AIFloat3 q = u->GetPos(frame);
		const float m = u->GetCircuitDef()->GetCostM();
		all.emplace_back(q, m);
		cells[{int(q.x / CELL), int(q.z / CELL)}] += m;
	}
	std::pair<int, int> best(-1, -1);
	float most = 0.f;
	for (const auto& kv : cells) {
		float sum = 0.f;
		for (int dx = -1; dx <= 1; ++dx) {
			for (int dz = -1; dz <= 1; ++dz) {
				auto it = cells.find({kv.first.first + dx, kv.first.second + dz});
				sum += (it != cells.end()) ? it->second : 0.f;
			}
		}
		if (sum > most) {
			most = sum;
			best = kv.first;
		}
	}
	if (most <= 0.f) {
		return;
	}
	auto middle = [&](const AIFloat3& c, float& sum) {
		AIFloat3 mid(0.f, 0.f, 0.f);
		sum = 0.f;
		for (const auto& kv : all) {
			if ((std::fabs(kv.first.x - c.x) <= CELL * 1.5f) && (std::fabs(kv.first.z - c.z) <= CELL * 1.5f)) {
				mid += kv.first * kv.second;
				sum += kv.second;
			}
		}
		return (sum > 0.f) ? AIFloat3(mid / sum) : c;
	};
	float there = 0.f, here = 0.f;
	AIFloat3 to = middle(AIFloat3((best.first + 0.5f) * CELL, 0.f, (best.second + 0.5f) * CELL), there);
	if (b.pos.x >= 0.f) {
		const AIFloat3 stay = middle(b.pos, here);
		if (there <= here * 1.25f) {
			to = stay;  // the same base, its middle as it grew
		}
		if (to.SqDistance2D(b.pos) < SQUARE(200.f)) {
			return;
		}
	}
	to.y = ai->GetMap()->GetElevationAt(to.x, to.z);
	++b.moves;
	ai->LOG("apex: lane-base t=%i f=%i at=%.0f,%.0f from=%.0f,%.0f metal=%.0f old=%.0f moves=%i", ai->GetTeamId(), frame, to.x, to.z, b.pos.x, b.pos.z, there, here, b.moves);
	b.pos = to;
	ai->PublishTeamValue("lnbx", to.x);
	ai->PublishTeamValue("lnbz", to.z);
	ai->GetSetupManager()->SetBasePos(to);  // what the army defends and falls back on
}

// Who holds a lane: seats that make a ground army. Not the economy seat, and not one whose army and plants are mostly for the air
static std::map<int, bool> gAirSeat;  // by AI id: held until ground is worth more again

static bool HasLane(const CCircuitAI* ai, int t)
{
	return (ai->ReadTeamValue(t, "ecoseat", 0.f) <= 0.5f) && (ai->ReadTeamValue(t, "lnair", 0.f) <= 0.5f);
}

// Dead or gone: it told its army's strength before and has stopped. One that never told is only starting
static bool IsGone(const CCircuitAI* ai, int t, int frame)
{
	const float at = ai->ReadTeamValue(t, "lnat", -1.f);
	return (t != ai->GetTeamId()) && (at >= 0.f) && (float(frame) - at > FRAMES_PER_SEC * 6);
}

// The middle of a seat's lane at a depth: from its base to the middle of its part of the front by half way, on from there unchanged
static float LaneOut(const CCircuitAI::SLaneSeat& s, float u)
{
	return std::min(std::max(2.f * (u - s.u) / std::max(s.frontU - s.u, 1.f), 0.f), 1.f);
}

float CCircuitAI::LaneMid(int i, float u) const
{
	const SLaneSeat& s = laneSeats[i];
	return s.a + (s.front - s.a) * LaneOut(s, u);
}

// Up to half way to the next lane; the outer lanes reach the map's edge. Around its own base a seat has room whoever else is there, and from
// half way to the front the lanes do not overlap: with a least width kept all the way, neighbours shared 40-85% of their front (8v8s, 01-01)
void CCircuitAI::LaneEdges(int i, float u, float& lo, float& hi) const
{
	constexpr float HOME_ROOM = 900.f;
	const int n = laneSeats.size();
	const float me = LaneMid(i, u);
	const float room = HOME_ROOM * (1.f - LaneOut(laneSeats[i], u));
	int l = i, r = i;
	while ((l >= 0) && (laneSeats[l].lane == laneSeats[i].lane)) {
		--l;
	}
	while ((r < n) && (laneSeats[r].lane == laneSeats[i].lane)) {
		++r;
	}
	lo = (l < 0) ? -1e6f : std::min((LaneMid(l, u) + me) * 0.5f, me - room);
	hi = (r >= n) ? 1e6f : std::max((LaneMid(r, u) + me) * 0.5f, me + room);
}

bool CCircuitAI::LaneHas(int i, const AIFloat3& p, float slack) const
{
	float lo, hi;
	LaneEdges(i, p.x * laneWay.x + p.z * laneWay.z, lo, hi);
	const float at = p.x * laneAcross.x + p.z * laneAcross.z;
	return (at >= lo - slack) && (at <= hi + slack);
}

// Who is beside whom, by ally team. Two bases one behind the other are as good as level across the front, and each step of either one's middle
// changed the lanes over (6 times in 5 minutes, 8v8 01-01): both armies walk a lane's width for it, so it takes a base that much further over
static std::map<int, std::vector<int>> gLaneOrder;

static void LaneOrder(std::vector<CCircuitAI::SLaneSeat>& seats, std::vector<int>& order, float width)
{
	std::sort(seats.begin(), seats.end(), [](const CCircuitAI::SLaneSeat& a, const CCircuitAI::SLaneSeat& b) { return (a.a != b.a) ? (a.a < b.a) : (a.id < b.id); });
	std::vector<CCircuitAI::SLaneSeat> out;
	for (int id : order) {
		for (const auto& s : seats) {
			if (s.id == id) {
				out.push_back(s);
			}
		}
	}
	for (const auto& s : seats) {
		if (std::find(order.begin(), order.end(), s.id) != order.end()) {
			continue;
		}
		auto it = out.begin();
		while ((it != out.end()) && (it->a < s.a)) {
			++it;
		}
		out.insert(it, s);
	}
	const int n = out.size();
	for (int pass = 0; pass < n; ++pass) {
		for (int i = 0; i + 1 < n; ++i) {
			if (out[i].a > out[i + 1].a + width) {
				std::swap(out[i], out[i + 1]);
			}
		}
	}
	seats = out;
	order.clear();
	for (const auto& s : seats) {
		order.push_back(s.id);
	}
}

void CCircuitAI::SquadLaneUpdate()
{
	if ((laneAt >= 0) && (lastFrame < laneAt)) {
		return;
	}
	laneAt = lastFrame + FRAMES_PER_SEC * 5;
	laneAcross = AIFloat3(0.f, 0.f, 0.f);
	laneSeats.clear();
	laneMe = -1;
	std::vector<std::pair<int, AIFloat3>> homes;
	AIFloat3 mid(0.f, 0.f, 0.f);
	for (int t : allyTeam->GetTeamIds()) {
		const AIFloat3 h = LaneBase(this, t);
		// who makes no ground army, or is dead, holds no lane: the others share the whole front
		if ((h.x < 0.f) || !HasLane(this, t) || IsGone(this, t, lastFrame)) {
			continue;
		}
		mid += h;
		homes.emplace_back(t, h);
	}
	if (!HasLane(this, teamId) && !laneDrawn.empty()) {
		laneDrawn.clear();
		LOG("apex: lane t=%i f=%i part=0 of=%i pts=", teamId, lastFrame, (int)homes.size());
	}
	if (homes.size() < 2) {
		return;
	}
	mid /= float(homes.size());
	const float W = CTerrainManager::GetTerrainWidth(), H = CTerrainManager::GetTerrainHeight();
	const AIFloat3 way = AIFloat3(W * 0.5f, 0.f, H * 0.5f) - mid;
	const float len = std::max(1.f, std::sqrt(way.x * way.x + way.z * way.z));
	laneAcross = AIFloat3(-way.z / len, 0.f, way.x / len);
	laneWay = AIFloat3(way.x / len, 0.f, way.z / len);
	laneFrontU = W * 0.5f * laneWay.x + H * 0.5f * laneWay.z;
	for (const auto& kv : homes) {
		const AIFloat3& h = kv.second;
		laneSeats.push_back({kv.first, h.x * laneAcross.x + h.z * laneAcross.z, h.x * laneWay.x + h.z * laneWay.z, 0.f, laneFrontU});
	}
	// the front line within the map, to either side of the middle
	const float half = std::min(W * 0.5f / std::max(std::fabs(laneAcross.x), 1e-3f), H * 0.5f / std::max(std::fabs(laneAcross.z), 1e-3f));
	const float ctr = W * 0.5f * laneAcross.x + H * 0.5f * laneAcross.z;
	const int n = laneSeats.size();
	// a front too narrow for a lane each is held together: seats next to each other share one
	constexpr float LANE_WIDTH_MIN = 900.f;
	const float front = (WalkFrontLen() > 0.f) ? WalkFrontLen() : 2.f * half;
	laneCount = std::min(n, std::max(1, int(front / LANE_WIDTH_MIN + 0.5f)));
	LaneOrder(laneSeats, gLaneOrder[allyTeamId], 2.f * half / n);
	for (int i = 0; i < n; ++i) {
		const int lane = laneSeats[i].lane = i * laneCount / n;
		laneSeats[i].front = ctr - half + 2.f * half * (lane + 0.5f) / laneCount;
		const AIFloat3 f = WalkFrontAt((lane + 0.5f) / laneCount, laneAcross);
		if (f.x >= 0.f) {
			laneSeats[i].front = f.x * laneAcross.x + f.z * laneAcross.z;
			laneSeats[i].frontU = f.x * laneWay.x + f.z * laneWay.z;
		}
		if (laneSeats[i].id == teamId) {
			laneMe = i;
		}
	}
	if (laneMe < 0) {  // our own base is not known yet
		laneAcross = AIFloat3(0.f, 0.f, 0.f);
		return;
	}
	laneFrontU = 0.f;
	for (const SLaneSeat& s : laneSeats) {
		laneFrontU += s.frontU / n;
	}
	const SLaneSeat& me = laneSeats[laneMe];
	laneHome = laneAcross * me.a + laneWay * me.u;
	laneDeep = me.frontU - me.u;
	float baseU = 0.f;
	for (const SLaneSeat& s : laneSeats) {
		baseU += s.u / laneSeats.size();
	}
	laneFreeU = laneFrontU + 0.85f * std::max(laneFrontU - baseU, 0.f);
	// for the replay site: down one side, back up the other
	std::string left, right;
	for (int k = 0; k <= 6; ++k) {
		const float u = me.u - 900.f + (laneDeep + 900.f) * k / 6;
		float lo, hi;
		LaneEdges(laneMe, u, lo, hi);
		const AIFloat3 a = laneAcross * std::max(lo, ctr - W - H) + laneWay * u, b = laneAcross * std::min(hi, ctr + W + H) + laneWay * u;
		left += std::to_string((int)a.x) + "," + std::to_string((int)a.z) + ";";
		right = std::to_string((int)b.x) + "," + std::to_string((int)b.z) + ";" + right;
	}
	if (left + right != laneDrawn) {
		laneDrawn = left + right;
		LOG("apex: lane t=%i f=%i part=%i of=%i pts=%s", teamId, lastFrame, me.lane + 1, laneCount, laneDrawn.c_str());
		const AIFloat3 a = laneAcross * (ctr - W - H) + laneWay * laneFreeU, b = laneAcross * (ctr + W + H) + laneWay * laneFreeU;
		LOG("apex: lane-free t=%i f=%i from=%i,%i to=%i,%i", teamId, lastFrame, (int)a.x, (int)a.z, (int)b.x, (int)b.z);
	}
}

// A place on the front, as a share of its length along laneAcross, brought into this seat's own part of it
float CCircuitAI::LaneShare(float share)
{
	SquadLaneUpdate();
	const float n = std::max(laneCount, 1);
	const float i = (laneMe < 0) ? 0.f : laneSeats[laneMe].lane;
	return (laneMe < 0) ? share : std::min(std::max(share, (i + 0.25f) / n), (i + 0.75f) / n);
}

bool CCircuitAI::IsOwnLane(const AIFloat3& p, float slack)
{
	SquadLaneUpdate();
	return (laneMe < 0) || LaneHas(laneMe, p, slack);
}

// A way there that leaves the lane is no way there; on the way back in it is
bool CCircuitAI::IsLanePath(const std::vector<AIFloat3>& path, const AIFloat3& from)
{
	if (!IsLaneStrict() || !IsOwnLane(from)) {
		return true;
	}
	for (const AIFloat3& p : path) {
		if (!IsLaneOpen(p, from, 300.f)) {
			++laneRefused[1];
			return false;
		}
	}
	return true;
}

// Where a squad outside its lane goes: where the army waits, or the seat's own base
AIFloat3 CCircuitAI::LaneStand(const AIFloat3& from)
{
	AIFloat3 to;
	if (!SquadNetGather(to) || !IsOwnLane(to)) {
		SquadLaneUpdate();
		to = (laneHome.x >= 0.f) ? laneHome : GetSetupManager()->GetBasePos();
		to.y = GetMap()->GetElevationAt(to.x, to.z);
	}
	return to;
}

bool CCircuitAI::IsLaneQuiet()
{
	if ((laneQuietAt >= 0) && (lastFrame < laneQuietAt)) {
		return isLaneQuiet;
	}
	laneQuietAt = lastFrame + FRAMES_PER_SEC;
	isLaneQuiet = true;
	const AIFloat3& base = GetSetupManager()->GetBasePos();
	const AIFloat3 mid(CTerrainManager::GetTerrainWidth() * 0.5f, 0.f, CTerrainManager::GetTerrainHeight() * 0.5f);
	const AIFloat3 theirs = mid * 2.f - base;  // across the middle from us
	for (const auto& kv : GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		if (e->IsHidden() || (e->GetCircuitDef() == nullptr) || !e->GetCircuitDef()->IsMobile() || !e->GetCircuitDef()->IsAttacker()
			|| e->GetCircuitDef()->IsAbleToFly()) {
			continue;
		}
		const AIFloat3& p = e->GetPos();
		if ((p.SqDistance2D(base) < p.SqDistance2D(theirs)) && IsOwnLane(p)) {
			isLaneQuiet = false;
			break;
		}
	}
	return isLaneQuiet;
}

float CCircuitAI::SquadLaneFactor(const AIFloat3& p, bool isDefend, const AIFloat3* from)
{
	if ((squadLane <= 0.f) || IsOwnLane(p) || ((from != nullptr) && IsLaneOpen(p, *from))) {
		return 1.f;
	}
	if (squadLane < 90.f) {
		return SQUARE(1.f + squadLane);
	}
	// their units on our side of the middle hold ground the whole team loses: another seat's squad may take one there
	// at twice the distance. Refused outright, 220-340 of them were passed over at every pick while two seats lost
	// 64 and 111 buildings (hosted 8-seat game, 12-30).
	if ((GetTunable("apex_lane_home_lend", 1.f) > 0.f) && IsOurGround(p)) {
		return 4.f;
	}
	return (isDefend && (squadLane < 200.f) && IsLaneQuiet()) ? 16.f : -1.f;
}

// How far forward: the depth with the most of the network's chance around it, over the whole stretch. Held 20 s and until another has half as much again;
// where that ground is the enemy's, back toward the base until it is not.
bool CCircuitAI::SquadLineGather(const float* places, int n, float cell)
{
	std::vector<std::pair<float, float>> deep;
	for (int j = 0; j < n; ++j) {
		const AIFloat3 p(places[3 * j], 0.f, places[3 * j + 1]);
		const float d = (p.x - laneHome.x) * laneWay.x + (p.z - laneHome.z) * laneWay.z;
		if (IsOwnLane(p) && (d <= laneDeep)) {
			deep.emplace_back(std::max(d, 0.f), places[3 * j + 2]);
		}
	}
	auto around = [&](float at) {
		float sum = 0.f;
		for (const auto& kv : deep) {
			sum += (std::fabs(kv.first - at) < cell * 1.5f) ? kv.second : 0.f;
		}
		return sum;
	};
	float best = -1.f, most = 0.f;
	for (const auto& kv : deep) {
		const float s = around(kv.first);
		if (s > most) {
			most = s;
			best = kv.first;
		}
	}
	if ((best >= 0.f) && ((gatherDeep < 0.f) || ((lastFrame - gatherSince > FRAMES_PER_SEC * 20) && (most > 1.5f * around(gatherDeep))))) {
		gatherDeep = best;
		gatherSince = lastFrame;
	}
	if (gatherDeep < 0.f) {
		gatherPos = AIFloat3(-1.f, 0.f, -1.f);
		return false;
	}
	for (float d = std::min(gatherDeep, laneDeep); ; d -= 256.f) {
		const float u = laneSeats[laneMe].u + std::max(d, 0.f);
		AIFloat3 p = laneAcross * LaneMid(laneMe, u) + laneWay * u;
		CTerrainManager::CorrectPosition(p);
		if ((d > 0.f) && (GetInflMap()->GetInfluenceAt(p) < -INFL_EPS)) {
			continue;
		}
		p.y = GetMap()->GetElevationAt(p.x, p.z);
		if ((gatherPos.x < 0.f) || (p.SqDistance2D(gatherPos) > SQUARE(200.f))) {
			++gatherMoves;
			LOG("apex: squad-gather t=%i f=%i at=%.0f,%.0f p=%.2f moves=%i deep=%.0f of %.0f", teamId, lastFrame, p.x, p.z, most, gatherMoves, d, laneDeep);
		}
		gatherPos = p;
		return true;
	}
}

// A place counts by all the chance within a square and a half of it; another must beat the kept one by half, and not within 20 s.
bool CCircuitAI::SquadNetGather(AIFloat3& out)
{
	if (!isSquadGather || !isSquadNet || !isSmallNet) {
		return false;
	}
	if (lastFrame >= gatherLookAt) {
		gatherLookAt = lastFrame + FRAMES_PER_SEC * 2;
		float places[3 * 128];
		float nums[5];
		float cell = 0.f;
		int seenAt = 0;
		const int n = gSq.pointer(skirmishAIId, 0, &seenAt, &cell, nums, places, 128);
		if ((n <= 0) || (lastFrame - seenAt > FRAMES_PER_SEC * 30)) {
			gatherPos = AIFloat3(-1.f, 0.f, -1.f);
			return false;
		}
		auto around = [&](float x, float z) {
			float sum = 0.f;
			for (int j = 0; j < n; ++j) {
				if (SQUARE(places[3 * j] - x) + SQUARE(places[3 * j + 1] - z) < SQUARE(cell * 1.5f)) {
					sum += places[3 * j + 2];
				}
			}
			return sum;
		};
		if (isLaneLine) {
			SquadLaneUpdate();
			if ((laneAcross.x != 0.f) || (laneAcross.z != 0.f)) {
				return SquadLineGather(places, n, cell) && ((out = gatherPos), true);
			}
		}
		const bool isLanes = gLanes[skirmishAIId];
		auto isOwn = [&](const AIFloat3& p) { return !isLanes || IsOwnLane(p); };
		int best = -1;
		float most = 0.f;
		for (int i = 0; i < n; ++i) {
			const AIFloat3 p(places[3 * i], 0.f, places[3 * i + 1]);
			if (!isOwn(p)) {
				continue;
			}
			// ours or nobody's: gathering in their ground is an attack, and BARb decides those
			if (GetInflMap()->GetInfluenceAt(p) < -INFL_EPS) {
				continue;
			}
			const float s = around(p.x, p.z);
			if (s > most) {
				most = s;
				best = i;
			}
		}
		if (best < 0) {
			gatherPos = AIFloat3(-1.f, 0.f, -1.f);
			return false;
		}
		const bool isKept = gatherPos.x >= 0.f;
		const bool isLost = isKept && ((GetInflMap()->GetInfluenceAt(gatherPos) < -INFL_EPS) || !isOwn(gatherPos));
		if (!isKept || isLost || ((lastFrame - gatherSince > FRAMES_PER_SEC * 20) && (most > 1.5f * around(gatherPos.x, gatherPos.z)))) {
			gatherPos = AIFloat3(places[3 * best], 0.f, places[3 * best + 1]);
			gatherPos.y = GetMap()->GetElevationAt(gatherPos.x, gatherPos.z);
			gatherSince = lastFrame;
			++gatherMoves;
			LOG("apex: squad-gather t=%i f=%i at=%.0f,%.0f p=%.2f moves=%i", teamId, lastFrame, gatherPos.x, gatherPos.z, most, gatherMoves);
		}
	}
	if (gatherPos.x < 0.f) {
		return false;
	}
	out = gatherPos;
	return true;
}

constexpr float LEND_MARGIN = 1.25f;
constexpr float PUSH_ON = 1.5f, PUSH_OFF = 0.9f;

// apex_lane_attack: one lane attacks with what every other can spare. Each lane keeps what it needs to hold; for each the army it would then
// have is set against what stands before it, and the lane where the most of theirs dies for what we lose, soonest, is the one: what is sent is
// out of use while it walks, from where it stands. What falls behind a beaten lane counts with the army in it: on the army alone a lane was
// worth less the nearer it was to broken, and the attack left for another just then (34-51 changes in 24 minutes). Lanes only evened out meet
// an even enemy evenly, and none is ever strong enough to go
struct SLaneAttack { int seat = -1; int at = 0; int since = 0; int logAt = 0; };
static std::map<int, SLaneAttack> gLaneAttack;  // by ally team

static int LaneAttackSeat(CCircuitAI* ai, int frame)
{
	if (ai->GetTunable("apex_lane_attack", 0.f) <= 0.f) {
		return -1;
	}
	SLaneAttack& a = gLaneAttack[ai->GetAllyTeamId()];
	if (frame < a.at) {
		return a.seat;
	}
	a.at = frame + FRAMES_PER_SEC * 4;
	struct SSide { int id; float have, free, foe, against, spare; bool isLane; AIFloat3 home; float prize, out; };
	std::vector<SSide> sides;
	float all = 0.f, prizes = 0.f;
	int nLanes = 0;
	for (int t : ai->GetAllyTeam()->GetTeamIds()) {
		if (float(frame) - ai->ReadTeamValue(t, "lnat", -1e6f) > FRAMES_PER_SEC * 6) {
			continue;
		}
		sides.push_back({t, ai->ReadTeamValue(t, "lnhave", 0.f), ai->ReadTeamValue(t, "lnfree", 0.f), ai->ReadTeamValue(t, "lnfoe", 0.f),
				ai->ReadTeamValue(t, "lnagn", 0.f), 0.f, HasLane(ai, t), LaneBase(ai, t), ai->ReadTeamValue(t, "lnprize", 0.f), ai->ReadTeamValue(t, "lnout", 0.f)});
		all += sides.back().have;
		nLanes += sides.back().isLane ? 1 : 0;
		prizes += sides.back().isLane ? sides.back().prize : 0.f;
	}
	float spare = 0.f;
	for (SSide& s : sides) {
		s.spare = s.isLane ? std::max(0.f, s.have - std::max(LEND_MARGIN * s.foe, 0.5f * all / sides.size())) : s.have;
		spare += s.spare;
	}
	int best = -1;
	float bestNet = 0.f, bestPot = 0.f, bestFoe = 0.f, bestWalk = 0.f;
	const float across = std::max(1.f, float(std::min(CTerrainManager::GetTerrainWidth(), CTerrainManager::GetTerrainHeight())) * 0.5f);
	for (const SSide& s : sides) {
		if (!s.isLane || (s.against <= 0.f)) {
			continue;
		}
		const bool isNow = s.id == a.seat;
		const float pot = s.free + spare - s.spare;
		if ((pot < 1000.f) || (pot < s.against * (isNow ? PUSH_OFF : PUSH_ON))) {
			continue;
		}
		// the square law: what is left of the stronger side
		const float r = s.against / pot;
		const float left = (r < 1.f) ? std::sqrt(1.f - r * r) : 0.f;
		// the way the average unit has to go: to this lane from its own, then up it
		float walk = 0.f;
		for (const SSide& o : sides) {
			walk += ((o.id == s.id) || (o.home.x < 0.f) || (s.home.x < 0.f)) ? 0.f : o.spare * (o.home.distance2D(s.home) + o.out);
		}
		walk = std::max(0.25f * across, 2.f * across + (walk - s.free * s.out) / pot);
		// a lane not looked at hides as much as the others show
		const float prize = std::max(s.prize, prizes / std::max(nLanes, 1));
		const float net = (s.against + prize - pot * (1.f - left)) * across / walk;
		if ((best < 0) || (net > bestNet)) {
			best = s.id;
			bestNet = net;
			bestPot = pot;
			bestFoe = s.against;
			bestWalk = walk;
		}
	}
	if ((best != a.seat) || (frame >= a.logAt)) {
		a.logAt = frame + FRAMES_PER_SEC * 20;
		ai->LOG("apex: lane-attack f=%i seat=%i was=%i held=%i net=%.0f pot=%.0f against=%.0f spare=%.0f all=%.0f walk=%.0f", frame, best, a.seat,
				(a.seat >= 0) ? (frame - a.since) / FRAMES_PER_SEC : 0, bestNet, bestPot, bestFoe, spare, all, bestWalk);
	}
	if (best != a.seat) {
		a.seat = best;
		a.since = frame;
	}
	return a.seat;
}

// unit -> {the seat that lent it, its def}; one table for every seat of this process
static std::map<int, std::pair<int, int>> gLent;

// Every 2 s a seat says how much army it has and how much of theirs is known on our side of its lane (metal, both).
// A lane that has less than LEND_MARGIN of what is coming asks for the difference, and no more. Seats give nearest first, each only what it has beyond
// its own needs: LEND_MARGIN of what is in its own lane, and never below half of an average seat's army. If all of it together would still be well short, nobody
// gives. When the borrower's lane has been quiet for 10 s and it is the stronger of the two, what was lent goes back until they are even.
void CCircuitAI::SquadLendUpdate(int frame)
{
	if (!isSquadLend || !isInitialized || (frame < lendAt)) {
		return;
	}
	lendAt = frame + FRAMES_PER_SEC * 2;
	UpdateLaneBase(this, frame, gBase[skirmishAIId]);
	SGiveState& giving = gGive[skirmishAIId];
	int nBack = 0;
	for (auto it = giving.sent.begin(); it != giving.sent.end();) {
		if (frame < it->second + FRAMES_PER_SEC * 4) {
			++it;
			continue;
		}
		const int id = it->first;
		it = giving.sent.erase(it);
		if ((gGiveCb->Unit_getTeam(skirmishAIId, id) == teamId) && (GetTeamUnit(id) == nullptr) && (gGiveCb->Unit_getHealth(skirmishAIId, id) > 0.f)) {
			gLent.erase(id);
			UnitGiven(id, teamId, teamId);
			++nBack;
		}
	}
	if (nBack > 0) {
		giving.isOff = true;  // this game lets nobody give units
		LOG("apex: squad-lend t=%i f=%i refused by the game, %i units ours again, no more loans", teamId, frame, nBack);
	}
	std::vector<CCircuitUnit*> army;
	float have = 0.f;
	float ground = 0.f, air = 0.f;  // army and plants, metal
	for (const auto& kv : GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		if ((u == nullptr) || u->IsDead()) {
			continue;
		}
		CCircuitDef* d = u->GetCircuitDef();
		if (d->IsMobile()) {
			if (d->IsAttacker() && !d->IsBuilder() && !d->IsRoleComm()) {
				(d->IsAbleToFly() ? air : ground) += d->GetCostM();
			}
			continue;
		}
		bool isAir = false, isGround = false;
		for (CCircuitDef::Id o : d->GetBuildOptions()) {
			CCircuitDef* b = GetCircuitDef(o);
			if ((b != nullptr) && b->IsMobile() && b->IsAttacker()) {
				(b->IsAbleToFly() ? isAir : isGround) = true;
			}
		}
		if (isAir != isGround) {
			(isAir ? air : ground) += d->GetCostM();
		}
	}
	bool& isAirSeat = gAirSeat[skirmishAIId];
	const bool wasAirSeat = isAirSeat;
	isAirSeat = isAirSeat ? (air > ground) : (air > 2.f * ground);
	PublishTeamValue("lnair", isAirSeat ? 1.f : 0.f);
	if (isAirSeat != wasAirSeat) {
		laneAt = -1;
		LOG("apex: lane-air t=%i f=%i %s air=%.0f ground=%.0f", teamId, frame, isAirSeat ? "no lane" : "lane", air, ground);
	}
	const bool isLaneless = !HasLane(this, teamId);
	for (const auto& kv : GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		if ((u == nullptr) || u->IsDead()) {
			continue;
		}
		CCircuitDef* d = u->GetCircuitDef();
		if (!d->IsMobile() || !d->IsAttacker() || d->IsAbleToFly() || d->IsRoleComm() || d->IsBuilder() || u->GetUnit()->IsBeingBuilt()) {
			continue;
		}
		// nor do units that would join a raid wherever they are sent
		if (d->IsRoleRaider() || d->IsRoleScout()) {
			continue;
		}
		// a raid knows no lanes: who is out on one holds nothing here and is not ours to lend
		if ((u->GetTask() != nullptr) && (u->GetTask()->GetType() == IUnitTask::Type::FIGHTER)
			&& (static_cast<IFighterTask*>(u->GetTask())->GetFightType() == IFighterTask::FightType::RAID))
		{
			continue;
		}
		have += d->GetCostM();
		if ((u->GetTask() != nullptr) && (u->GetTask()->GetType() != IUnitTask::Type::PLAYER)) {
			army.push_back(u);
		}
	}
	const AIFloat3 base = GetSetupManager()->GetBasePos();
	const AIFloat3 theirs(CTerrainManager::GetTerrainWidth() - base.x, 0.f, CTerrainManager::GetTerrainHeight() - base.z);
	std::vector<AIFloat3> foes;
	float foe = 0.f;
	// where lanes lie over each other an enemy is shared between them, or each would ask for the whole of it
	SquadLaneUpdate();
	for (const auto& kv : GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		CCircuitDef* d = e->GetCircuitDef();
		if (e->IsHidden() || (d == nullptr) || !d->IsMobile() || !d->IsAttacker() || d->IsAbleToFly() || d->IsRoleComm() || d->IsBuilder()) {  // as our own army is counted
			continue;
		}
		const AIFloat3& p = e->GetPos();
		foes.push_back(p);
		if (!isLaneless && (p.SqDistance2D(base) < p.SqDistance2D(theirs)) && IsOwnLane(p)) {
			int n = 0;
			for (int i = 0; i < (int)laneSeats.size(); ++i) {
				n += LaneHas(i, p, 0.f) ? 1 : 0;
			}
			n = std::max(n, 1);
			foe += d->GetCostM() / n;
		}
	}
	// tests: which squads stand in another lane, and what sent them there
	if (frame >= laneOutAt) {
		laneOutAt = frame + FRAMES_PER_SEC * 10;
		LOG("apex: lane-kept t=%i f=%i script=%i round=%i home=%i retreats=%i", teamId, frame, laneRefused[0], laneRefused[1], laneRefused[2], laneRefused[3]);
		std::map<IUnitTask*, std::pair<int, float>> gone;
		std::map<IUnitTask*, CCircuitUnit*> one;
		for (const auto& kv : GetTeamUnits()) {
			CCircuitUnit* u = kv.second;
			if ((u == nullptr) || u->IsDead() || !IsCombatDef(u->GetCircuitDef()) || u->GetCircuitDef()->IsAbleToFly() || IsOwnLane(u->GetPos(frame))) {
				continue;
			}
			gone[u->GetTask()].first += 1;
			gone[u->GetTask()].second += u->GetCircuitDef()->GetCostM();
			one[u->GetTask()] = u;
		}
		for (const auto& kv : gone) {
			IFighterTask* t = ((kv.first != nullptr) && (kv.first->GetType() == IUnitTask::Type::FIGHTER)) ? static_cast<IFighterTask*>(kv.first) : nullptr;
			const int kind = (t != nullptr) ? (int)t->GetFightType() : (kv.first != nullptr) ? -10 - (int)kv.first->GetType() : -1;  // -10 and under: no fight, the task's type
			const bool isPool = (t != nullptr) && (t->GetFightType() == IFighterTask::FightType::DEFEND);
			const AIFloat3 p = one[kv.first]->GetPos(frame);
			const AIFloat3 to = (t != nullptr) ? t->GetPosition() : p;
			LOG("apex: lane-out t=%i f=%i kind=%i pool=%i n=%i metal=%.0f lead=%s at=%.0f,%.0f to=%.0f,%.0f target=%i script=%i lent=%i", teamId, frame, kind,
					isPool ? (int)static_cast<CDefendTask*>(t)->GetPromote() : -1, kv.second.first, kv.second.second,
					one[kv.first]->GetCircuitDef()->GetDef()->GetName(), p.x, p.z, to.x, to.z,
					((t != nullptr) && (t->GetTarget() != nullptr)) ? 1 : 0, ((t != nullptr) && t->IsScriptMoved(frame)) ? 1 : 0,
					(int)gLent.count(one[kv.first]->GetId()));
		}
	}
	if ((foe > 0.f) || (lendQuiet < 0)) {
		lendQuiet = frame;
	}
	if (frame >= laneStateAt) {
		laneStateAt = frame + FRAMES_PER_SEC * 5;
		LOG("apex: lane-state t=%i f=%i have=%.0f foe=%.0f", teamId, frame, have, foe);
	}
	PublishTeamValue("lnhave", have);
	PublishTeamValue("lnfoe", foe);
	PublishTeamValue("lnat", float(frame));
	if (frame < lendNext) {
		return;
	}
	struct SSeat { int id; float have, foe; AIFloat3 home; bool isLane; };
	std::vector<SSeat> seats;
	float all = have;
	for (int t : allyTeam->GetTeamIds()) {
		if ((t == teamId) || (float(frame) - ReadTeamValue(t, "lnat", -1e6f) > FRAMES_PER_SEC * 6)) {
			continue;
		}
		const AIFloat3 h = LaneBase(this, t);
		if (h.x < 0.f) {
			continue;
		}
		seats.push_back({t, ReadTeamValue(t, "lnhave", 0.f), ReadTeamValue(t, "lnfoe", 0.f), h, HasLane(this, t)});
		all += seats.back().have;
	}
	if (seats.empty()) {
		return;
	}
	const float floor = 0.5f * all / (seats.size() + 1);
	auto spareOf = [&](float h, float f) { return std::max(0.f, h - std::max(LEND_MARGIN * f, floor)); };
	const int attackId = LaneAttackSeat(this, frame);
	const SSeat* attack = nullptr;
	for (const SSeat& s : seats) {
		if ((s.id == attackId) && s.isLane) {
			attack = &s;
		}
	}
	// the nearest of these to a place, up to an amount; none that has an enemy close by
	auto hand = [&](std::vector<CCircuitUnit*> from, const SSeat& to, float amount, const char* why) {
		std::sort(from.begin(), from.end(), [&](CCircuitUnit* a, CCircuitUnit* b) {
			return a->GetPos(frame).SqDistance2D(to.home) < b->GetPos(frame).SqDistance2D(to.home);
		});
		std::vector<CCircuitUnit*> give;
		float gave = 0.f;
		for (CCircuitUnit* u : from) {
			const float c = u->GetCircuitDef()->GetCostM();
			if (gave + c * 0.5f > amount) {
				continue;
			}
			const AIFloat3 p = u->GetPos(frame);
			bool isBusy = false;
			for (const AIFloat3& e : foes) {
				if (e.SqDistance2D(p) < SQUARE(900.f)) {
					isBusy = true;
					break;
				}
			}
			if (isBusy || !GetTerrainManager()->CanMobileReachAt(u->GetArea(), to.home, 500.f)) {
				continue;
			}
			give.push_back(u);
			gave += c;
		}
		if (give.empty() || giving.isOff) {
			return false;
		}
		for (CCircuitUnit* u : give) {
			giving.sent[u->GetId()] = frame;
			auto it = gLent.find(u->GetId());
			if (it == gLent.end()) {
				gLent[u->GetId()] = {teamId, u->GetCircuitDef()->GetId()};
			} else if (it->second.first == to.id) {
				gLent.erase(it);  // home again
			}
		}
		LOG("apex: squad-lend t=%i f=%i to=%i why=%s n=%i metal=%.0f of=%.0f have=%.0f foe=%.0f theirhave=%.0f theirfoe=%.0f",
				teamId, frame, to.id, why, (int)give.size(), gave, amount, have, foe, to.have, to.foe);
		lendNext = frame + FRAMES_PER_SEC * 5;
		GiveUnits(std::move(give), to.id);
		return true;
	};

	// a seat without a lane has no use for a ground army: all of it goes to the lane that is weakest against what it has before it
	if (isLaneless) {
		const SSeat* weak = nullptr;
		for (const SSeat& s : seats) {
			if (s.isLane && ((weak == nullptr) || (s.have - s.foe < weak->have - weak->foe))) {
				weak = &s;
			}
		}
		if ((attack != nullptr) && (weak != nullptr) && (weak->have >= weak->foe)) {
			weak = attack;
		}
		if ((weak != nullptr) && !army.empty()) {
			hand(army, *weak, have * 2.f, "nolane");
		}
		return;
	}

	if (attackId == teamId) {
		return;  // it attacks with what it was given
	}
	// back to whoever lent it
	if (frame - lendQuiet >= FRAMES_PER_SEC * 10) {
		for (const SSeat& s : seats) {
			const float over = (have - s.have) * 0.5f;
			if (!s.isLane || (over <= 0.f)) {
				continue;
			}
			std::vector<CCircuitUnit*> lent;
			for (CCircuitUnit* u : army) {
				auto it = gLent.find(u->GetId());
				if ((it != gLent.end()) && (it->second.first == s.id) && (it->second.second == u->GetCircuitDef()->GetId())) {
					lent.push_back(u);
				}
			}
			if (!lent.empty() && hand(lent, s, over, "back")) {
				return;
			}
		}
	}

	// the lane that is shortest of what it needs
	const SSeat* to = nullptr;
	float need = std::max(0.f, LEND_MARGIN * foe - have);
	for (const SSeat& s : seats) {
		const float n = LEND_MARGIN * s.foe - s.have;
		if (n > need) {
			need = n;
			to = &s;
		}
	}
	const float mine = spareOf(have, foe);
	if ((to == nullptr) && (attack != nullptr)) {
		if (mine > 0.f) {
			hand(army, *attack, mine, "attack");
		}
		return;
	}
	if ((to == nullptr) || (mine <= 0.f)) {
		return;
	}
	const AIFloat3 own = LaneBase(this, teamId);
	const float myDist = own.SqDistance2D(to->home);
	float total = mine, nearer = 0.f;
	for (const SSeat& s : seats) {
		if ((s.id == to->id) || (s.id == attackId)) {
			continue;
		}
		const float sp = spareOf(s.have, s.foe);
		total += sp;
		const float d = s.home.SqDistance2D(to->home);
		if ((d < myDist) || ((d == myDist) && (s.id < teamId))) {
			nearer += sp;
		}
	}
	const float part = std::min(mine, need - nearer);
	if ((part <= 0.f) || (to->have + total < to->foe * 0.8f)) {
		return;
	}
	hand(army, *to, part, "help");
}

// squad_push: a lane goes forward with all it has, or stands. Its army as one against what is known of theirs in the lane, at any depth (never less than an even
// share of all of their army we know of), towers up to 1500 past the front counted; on at PUSH_ON times that while no team mate is short, off at PUSH_OFF

static void UpdateLanePush(CCircuitAI* ai, int frame, SLanePush& p)
{
	if (ai->GetTunable("apex_attack_now", 0.f) > 0.f) {
		p.isGo = true;  // all out: no lane stands
		return;
	}
	p.hasLane = ai->laneMe >= 0;
	if (!p.hasLane) {
		p.isGo = false;  // a lane drawn later starts as standing
	}
	if (!p.isOn || !p.hasLane || (frame < p.at)) {
		return;
	}
	p.at = frame + FRAMES_PER_SEC * 4;
	CMilitaryManager* mil = ai->GetMilitaryManager();
	// the army that is free to go: waiting pools and attack squads on the ground
	std::vector<std::pair<IFighterTask*, float>> squads;
	float have = 0.f, there = 0.f, out = 0.f;  // there: what of it stands in the lane already; out: how far from home
	const AIFloat3 home = LaneBase(ai, ai->GetTeamId());
	auto count = [&](IFighterTask* t) {
		if (t->GetAssignees().empty() || !t->IsLaneBound()) {
			return;
		}
		float m = 0.f;
		for (CCircuitUnit* u : t->GetAssignees()) {
			m += u->GetCircuitDef()->GetCostM();
			out += (home.x >= 0.f) ? u->GetCircuitDef()->GetCostM() * home.distance2D(u->GetPos(frame)) : 0.f;
			there += ai->LaneHas(ai->laneMe, u->GetPos(frame), 0.f) ? u->GetCircuitDef()->GetCostM() : 0.f;
		}
		squads.emplace_back(t, m);
		have += m;
	};
	for (IFighterTask* t : mil->GetTasks(IFighterTask::FightType::ATTACK)) {
		count(t);
	}
	for (IFighterTask* t : mil->GetTasks(IFighterTask::FightType::DEFEND)) {
		if (static_cast<CDefendTask*>(t)->GetPromote() == IFighterTask::FightType::ATTACK) {
			count(t);
		}
	}
	const int lanes = ai->laneSeats.size();
	float inLane = 0.f, all = 0.f, prize = 0.f;
	for (const auto& kv : ai->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		CCircuitDef* d = e->GetCircuitDef();
		if (!e->IsHidden() && (d != nullptr) && !d->IsMobile() && ai->LaneHas(ai->laneMe, e->GetPos(), 0.f)) {
			int n = 0;
			for (int i = 0; i < lanes; ++i) {
				n += ai->LaneHas(i, e->GetPos(), 0.f) ? 1 : 0;
			}
			prize += d->GetCostM() / std::max(n, 1);
		}
		if (e->IsHidden() || (d == nullptr) || !d->IsAttacker() || d->IsAbleToFly() || d->IsRoleComm() || d->IsBuilder()) {
			continue;
		}
		const AIFloat3& q = e->GetPos();
		const float m = d->GetCostM();
		if (d->IsMobile()) {
			all += m;
		} else if (q.x * ai->laneWay.x + q.z * ai->laneWay.z > ai->laneSeats[ai->laneMe].frontU + 1500.f) {
			continue;
		}
		int n = 0;
		for (int i = 0; i < lanes; ++i) {
			n += ai->LaneHas(i, q, 0.f) ? 1 : 0;
		}
		inLane += ai->LaneHas(ai->laneMe, q, 0.f) ? m / std::max(n, 1) : 0.f;
	}
	// ground not looked at is not empty ground: the share of the lane from the front to their base out of sight for 90 s holds as much as a seat of ours has
	const float depth = ai->laneSeats[ai->laneMe].frontU - ai->laneSeats[ai->laneMe].u;
	int nSeen = 0;
	for (int k = 0; k < 6; ++k) {
		const float u = ai->laneSeats[ai->laneMe].frontU + depth * (k + 0.5f) / 6;
		AIFloat3 q = ai->laneAcross * ai->LaneMid(ai->laneMe, u) + ai->laneWay * u;
		CTerrainManager::CorrectPosition(q);
		if (ai->GetMapManager()->IsInLOS(q)) {
			p.seen[k] = frame;
		}
		nSeen += ((p.seen[k] >= 0) && (frame - p.seen[k] < FRAMES_PER_SEC * 90)) ? 1 : 0;
	}
	float ours = 0.f;
	for (const auto& s : ai->laneSeats) {
		ours += ai->ReadTeamValue(s.id, "lnhave", 0.f) / std::max(lanes, 1);
	}
	const float known = std::max(inLane, all / std::max(lanes, 1));
	const float against = std::max(known, inLane + p.unseen * ours * (6 - nSeen) / 6);
	ai->PublishTeamValue("lnfree", have);
	ai->PublishTeamValue("lnagn", against);
	ai->PublishTeamValue("lnprize", prize);
	ai->PublishTeamValue("lnout", (have > 0.f) ? out / have : 0.f);
	const int attackId = LaneAttackSeat(ai, frame);
	const bool isAttack = attackId == ai->GetTeamId();
	bool isShort = false;
	for (int i = std::max(ai->laneMe - 1, 0); i <= std::min(ai->laneMe + 1, lanes - 1); ++i) {  // of the lanes beside it: with eight seats someone always is
		const auto& s = ai->laneSeats[i];
		isShort |= (i != ai->laneMe) && (ai->ReadTeamValue(s.id, "lnfoe", 0.f) * 1.25f > ai->ReadTeamValue(s.id, "lnhave", 0.f));
	}
	const bool was = p.isGo;
	// the lane all give to goes once it is there, not while it is on its way; what the lanes beside it need was kept back already
	p.isGo = was ? ((have >= against * PUSH_OFF) && (have > 0.f))
			: ((isAttack || !isShort) && (have >= 1000.f) && ((isAttack ? there : have) >= against * PUSH_ON));
	if ((p.isGo != was) || (frame >= p.logAt)) {
		p.logAt = frame + FRAMES_PER_SEC * 20;
		p.n += (p.isGo && !was) ? 1 : 0;
		ai->LOG("apex: lane-push t=%i f=%i go=%i have=%.0f against=%.0f inlane=%.0f short=%i squads=%i n=%i seen=%i there=%.0f attack=%i", ai->GetTeamId(), frame, p.isGo ? 1 : 0, have, against, inLane,
				isShort ? 1 : 0, (int)squads.size(), p.n, nSeen, there, attackId);
	}
	if (p.isGo != was) {
		p.since = frame;
	}
	if (squads.empty() || (!p.isGo && !was)) {
		return;
	}
	IFighterTask* into = nullptr;
	float most = 0.f;
	if (p.isGo) {
		// one squad of it: the biggest attack squad takes the rest in. Once under way only what is near it or a real part of it, so nobody walks after it alone
		for (const auto& kv : squads) {
			if ((kv.first->GetFightType() == IFighterTask::FightType::ATTACK) && (kv.second > most)) {
				most = kv.second;
				into = kv.first;
			}
		}
	}
	const bool isStart = p.isGo && !was;
	AIFloat3 at(0.f, 0.f, 0.f);
	if ((into != nullptr) && !into->GetAssignees().empty()) {
		at = (*into->GetAssignees().begin())->GetPos(frame);
	}
	std::vector<CCircuitUnit*> units;
	for (const auto& kv : squads) {
		if (kv.first == into) {
			continue;
		}
		const bool isPool = kv.first->GetFightType() == IFighterTask::FightType::DEFEND;
		if (!p.isGo && isPool) {
			continue;  // called off: attack squads go back to waiting
		}
		if (p.isGo && !isStart && (into != nullptr) && (kv.second < 0.3f * most)
			&& ((*kv.first->GetAssignees().begin())->GetPos(frame).SqDistance2D(at) > SQUARE(1200.f)))
		{
			continue;
		}
		units.insert(units.end(), kv.first->GetAssignees().begin(), kv.first->GetAssignees().end());
	}
	if (units.empty()) {
		return;
	}
	if (into == nullptr) {
		into = p.isGo ? mil->Enqueue(TaskF::Common(IFighterTask::FightType::ATTACK))
				: mil->Enqueue(TaskF::Defend(IFighterTask::FightType::ATTACK, 1e6f));
	}
	for (CCircuitUnit* u : units) {
		mil->AssignTask(u, into);
	}
}

// While a lane stands, its pools do not leave in small parties (StockFight.inl). A seat with no lane has none to hold:
// lanes need two seats, and in a 1v1 no pool ever left (14 Centurions stood 900 from a base of two light towers)
bool IsLaneStanding(int aiId)
{
	auto it = gPush.find(aiId);
	return (it != gPush.end()) && it->second.isOn && it->second.hasLane && !it->second.isGo;
}

void CCircuitAI::SquadNetEvent(int topic, const void* data)
{
	if ((topic == EVENT_UPDATE) && isInitialized) {
		UpdateLanePush(this, static_cast<const struct SUpdateEvent*>(data)->frame, gPush[skirmishAIId]);
	}
	if (topic == EVENT_UPDATE) {
		SquadLendUpdate(static_cast<const struct SUpdateEvent*>(data)->frame);
	} else if (topic == EVENT_UNIT_DESTROYED) {
		gLent.erase(static_cast<const struct SUnitDestroyedEvent*>(data)->unit);
	} else if (topic == EVENT_RELEASE) {
		isSquadLend = false;
		for (auto it = gLent.begin(); it != gLent.end();) it = (it->second.first == teamId) ? gLent.erase(it) : std::next(it);  // this seat's; the others play on
		gAirSeat.erase(skirmishAIId);
		gPush.erase(skirmishAIId);
		gLaneAttack.erase(allyTeamId);
		std::vector<int>& order = gLaneOrder[allyTeamId];
		order.erase(std::remove(order.begin(), order.end(), teamId), order.end());
		gGive.erase(skirmishAIId);
		gBase.erase(skirmishAIId);
	}
	if (!isSquadNet) {
		return;
	}
	gSq.event(skirmishAIId, topic, data);
	if (isSidePointer && !isSmallNet && (topic == EVENT_UPDATE)) {
		SidePointerStep(static_cast<const struct SUpdateEvent*>(data)->frame);
	}
	if (topic == EVENT_RELEASE) {
		gSq.release(skirmishAIId);
		isSquadNet = false;
	}
}

// One unit a second is asked about, drawn by metal from the side's army; its answer counts for 15 s.
void CCircuitAI::SidePointerStep(int frame)
{
	if (pointerAsked >= 0) {
		float buf[3 * 128];
		int seenAt = -1;
		float pGo = 0.f;
		const int n = gSq.where(skirmishAIId, pointerAsked, &seenAt, &pGo, buf, 128);
		if ((n >= 0) && (seenAt >= pointerAskedAt)) {
			CCircuitUnit* u = GetTeamUnit(pointerAsked);
			if ((n > 0) && (u != nullptr)) {
				sidePointers.push_back({frame, u->GetCircuitDef()->GetCostM(), std::vector<float>(buf, buf + 3 * n)});
			}
			pointerAsked = -1;
		} else if (frame - pointerAskedAt > FRAMES_PER_SEC * 10) {
			pointerAsked = -1;
		}
	}
	if ((pointerAsked >= 0) || (frame < pointerNextAt)) {
		return;
	}
	pointerNextAt = frame + FRAMES_PER_SEC;
	static std::mt19937 rng(std::random_device{}());
	std::vector<int> ids;
	std::vector<float> w;
	for (const auto& kv : GetTeamUnits()) {
		CCircuitUnit* u = kv.second;
		if ((u != nullptr) && IsCombatDef(u->GetCircuitDef()) && !u->GetCircuitDef()->IsAbleToFly()) {
			ids.push_back(u->GetId());
			w.push_back(std::max(u->GetCircuitDef()->GetCostM(), 1.f));
		}
	}
	if (ids.empty()) {
		return;
	}
	const int id = ids[std::discrete_distribution<int>(w.begin(), w.end())(rng)];
	if (gSq.ask(skirmishAIId, id) == 1) {
		pointerAsked = id;
		pointerAskedAt = frame;
	}
}

// Asks again once the answer is 5 s old; an answer serves for 20 s.
int CCircuitAI::SquadNetWhere(int unitId, float* places, int cap, int* seenAt, float* pGo, bool isDefend)
{
	if (!isSquadNet) {
		return -1;
	}
	if (isSmallNet) {
		float cell = 0.f;
		float nums[5];
		const int n = gSq.pointer(skirmishAIId, isDefend ? 2 : 1, seenAt, &cell, nums, places, cap);
		*pGo = 0.f;
		if ((n > 0) && (lastFrame >= pointerLogAt)) {
			pointerLogAt = lastFrame + FRAMES_PER_SEC * 10;
			LOG("apex: side-pointer t=%i f=%i seen=%i %s squares=%i top=%.0f,%.0f:%.2f forward %.2f trade %.2f fight %.2f hurt %.2f", teamId, lastFrame, *seenAt,
				isDefend ? "trouble" : "attack", n, places[0], places[1], places[2], nums[0], nums[1], nums[2], nums[3]);
		}
		return ((n > 0) && (lastFrame - *seenAt <= FRAMES_PER_SEC * 30)) ? n : -1;
	}
	if (isSidePointer) {
		// the side's map: every answer of the last 15 s, by its unit's metal
		while (!sidePointers.empty() && (lastFrame - sidePointers.front().frame > FRAMES_PER_SEC * 15)) {
			sidePointers.erase(sidePointers.begin());
		}
		std::map<std::pair<int, int>, float> sum;
		float all = 0.f;
		for (const SPointer& s : sidePointers) {
			all += s.metal;
			for (size_t i = 0; i + 2 < s.places.size(); i += 3) {
				sum[{int(s.places[i]), int(s.places[i + 1])}] += s.metal * s.places[i + 2];
			}
		}
		std::vector<std::pair<float, std::pair<int, int>>> v;
		for (const auto& kv : sum) {
			v.push_back({kv.second / all, kv.first});
		}
		std::sort(v.rbegin(), v.rend());
		int n = 0;
		for (; (n < cap) && (n < (int)v.size()); ++n) {
			places[3 * n] = v[n].second.first;
			places[3 * n + 1] = v[n].second.second;
			places[3 * n + 2] = v[n].first;
		}
		*seenAt = sidePointers.empty() ? 0 : sidePointers.back().frame;
		*pGo = 0.f;
		if ((n > 0) && (lastFrame >= pointerLogAt)) {
			pointerLogAt = lastFrame + FRAMES_PER_SEC * 10;
			LOG("apex: side-pointer t=%i f=%i answers=%i squares=%i top=%.0f,%.0f:%.2f %.0f,%.0f:%.2f", teamId, lastFrame, (int)sidePointers.size(), (int)v.size(),
				places[0], places[1], places[2], (n > 1) ? places[3] : -1.f, (n > 1) ? places[4] : -1.f, (n > 1) ? places[5] : 0.f);
		}
		return (n > 0) ? n : -1;
	}
	const int n = gSq.where(skirmishAIId, unitId, seenAt, pGo, places, cap);
	if ((n < 0) || (lastFrame - *seenAt > FRAMES_PER_SEC * 5)) {
		gSq.ask(skirmishAIId, unitId);
	}
	return ((n > 0) && (lastFrame - *seenAt <= FRAMES_PER_SEC * 20)) ? n : -1;
}

} // namespace circuit
