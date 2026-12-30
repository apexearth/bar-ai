// The front as the ground both sides have equally far to walk to, for the ordinary land army; for hovercraft where no land
// way joins the sides. Included by CircuitAI.cpp. One field per side of the game, shared by its seats.

namespace circuit {

using namespace springai;

struct SWalkFront {
	std::vector<float> key;
	terrain::CWalkField field;
	std::vector<float> ours, theirs;
	std::vector<int> front;
	AIFloat3 own, foe;
};
static std::map<int, std::weak_ptr<SWalkFront>> gWalkFronts;  // by ally team

static bool WalkKeySame(const std::vector<float>& a, const std::vector<float>& b)
{
	constexpr float MOVED = 1000.f;
	if (a.size() != b.size()) {
		return false;
	}
	for (size_t i = 0; i < a.size(); ++i) {
		if (std::fabs(a[i] - b[i]) > MOVED) {
			return false;
		}
	}
	return true;
}

const SWalkFront* CCircuitAI::WalkFront()
{
	if ((walkFrontAt >= 0) && (lastFrame < walkFrontAt)) {
		return ((walkFront == nullptr) || walkFront->front.empty()) ? nullptr : walkFront.get();
	}
	walkFrontAt = std::max(lastFrame, 0) + FRAMES_PER_SEC * 5;
	const std::vector<utils::SBox>& boxes = GetSetupManager()->GetEnemyBoxes();
	const utils::SBox& own = GetSetupManager()->GetOwnBox();
	if (boxes.empty() || (own.right <= own.left) || (own.bottom <= own.top)) {
		return nullptr;
	}
	std::vector<float> key(own.edge, own.edge + 4);
	for (const utils::SBox& b : boxes) {
		key.insert(key.end(), b.edge, b.edge + 4);
	}
	if ((walkFront == nullptr) || !WalkKeySame(walkFront->key, key)) {
		walkFront = gWalkFronts[allyTeamId].lock();
	}
	if ((walkFront == nullptr) || !WalkKeySame(walkFront->key, key)) {
		walkFront = std::make_shared<SWalkFront>();
		gWalkFronts[allyTeamId] = walkFront;
		SWalkFront& w = *walkFront;
		w.key = key;
		w.own = AIFloat3(0.5f * (own.left + own.right), 0.f, 0.5f * (own.top + own.bottom));
		w.foe = AIFloat3(0.5f * (boxes[0].left + boxes[0].right), 0.f, 0.5f * (boxes[0].top + boxes[0].bottom));
		const auto t0 = std::chrono::steady_clock::now();
		const terrain::CTerrainData* data = GetTerrainManager()->GetTerrainData();
		for (int pass = 0; (pass < 2) && w.front.empty(); ++pass) {
			// the move class most land units share, the steepest climber of the common ones; then the same of the hovercraft
			const terrain::SMobileType* type = nullptr;
			int most = 0;
			auto isKind = [pass](const terrain::SMobileType& mt) {
				return (mt.maxElevation >= 0.f) && ((pass == 0) ? (!mt.canHover && !mt.canFloat && (mt.minElevation > -1000.f)) : mt.canHover);
			};
			for (const terrain::SMobileType& mt : GetTerrainManager()->GetMobileTypes()) {
				most = isKind(mt) ? std::max(most, mt.udCount) : most;
			}
			for (const terrain::SMobileType& mt : GetTerrainManager()->GetMobileTypes()) {
				if (isKind(mt) && (mt.udCount * 2 >= most) && ((type == nullptr) || (mt.maxSlope > type->maxSlope))) {
					type = &mt;
				}
			}
			if (type == nullptr) {
				continue;
			}
			w.field.Init(GetMap()->GetWidth(), GetMap()->GetHeight(), data->GetSlopeMap(), GetTerrainManager()->GetAreaData()->heightMap,
					GetMap()->GetWidth(), type->maxSlope, data->waterIsHarmful ? 0.f : -type->minElevation, type->canHover && !data->waterIsAVoid);
			std::vector<int> from, to;
			w.field.Box(own.left, own.top, own.right, own.bottom, from);
			for (const utils::SBox& b : boxes) {
				w.field.Box(b.left, b.top, b.right, b.bottom, to);
			}
			w.field.Walk(from, w.ours);
			w.field.Walk(to, w.theirs);
			w.field.Front(w.ours, w.theirs, w.front);
			LOG("apex: walk-front t=%i f=%i ally=%i class=%s slope=%.2f depth=%.0f units=%i cells=%i len=%.0f ms=%.1f", teamId, lastFrame, allyTeamId,
					(pass == 0) ? "land" : "hover", type->maxSlope, -type->minElevation, type->udCount, (int)w.front.size(), w.front.size() * w.field.cell,
					std::chrono::duration<float, std::milli>(std::chrono::steady_clock::now() - t0).count());
		}
	}
	return walkFront->front.empty() ? nullptr : walkFront.get();
}

float CCircuitAI::WalkFrontLen()
{
	const SWalkFront* w = WalkFront();
	return (w == nullptr) ? 0.f : w->front.size() * w->field.cell;
}

// The place on the front with this share of its length to one side of it, counted along `across`
AIFloat3 CCircuitAI::WalkFrontAt(float share, const AIFloat3& across)
{
	const SWalkFront* w = WalkFront();
	if (w == nullptr) {
		return AIFloat3(-1.f, 0.f, -1.f);
	}
	std::vector<std::pair<float, int>> row;
	row.reserve(w->front.size());
	for (int i : w->front) {
		row.emplace_back(w->field.X(i) * across.x + w->field.Z(i) * across.z, i);
	}
	const int k = std::min(std::max(int(share * row.size()), 0), (int)row.size() - 1);
	std::nth_element(row.begin(), row.begin() + k, row.end());
	return AIFloat3(w->field.X(row[k].second), 0.f, w->field.Z(row[k].second));
}

// So far along the walk from here to our side's start, or to theirs
AIFloat3 CCircuitAI::WalkTowards(const AIFloat3& from, float dist, bool isTheirs)
{
	const SWalkFront* w = WalkFront();
	if (w == nullptr) {
		return AIFloat3(-1.f, 0.f, -1.f);
	}
	const std::vector<float>& d = isTheirs ? w->theirs : w->ours;
	const int nx = w->field.nx, nz = w->field.nz;
	int at = w->field.CellOf(from.x, from.z);
	if (d[at] >= terrain::CWalkField::FAR_AWAY) {
		return AIFloat3(-1.f, 0.f, -1.f);
	}
	const float goal = std::max(d[at] - dist, 0.f);
	while (d[at] > goal) {
		int next = at;
		for (int z = std::max(at / nx - 1, 0); z <= std::min(at / nx + 1, nz - 1); ++z) {
			for (int x = std::max(at % nx - 1, 0); x <= std::min(at % nx + 1, nx - 1); ++x) {
				next = (d[z * nx + x] < d[next]) ? z * nx + x : next;
			}
		}
		if (next == at) {
			break;
		}
		at = next;
	}
	return AIFloat3(w->field.X(at), 0.f, w->field.Z(at));
}

// Ground our side walks to first. Where neither walks, the nearer start in a straight line
bool CCircuitAI::IsOurGround(const AIFloat3& p)
{
	const SWalkFront* w = WalkFront();
	if (w == nullptr) {
		return p.x * laneWay.x + p.z * laneWay.z < laneFrontU;
	}
	const int i = w->field.CellOf(p.x, p.z);
	if ((w->ours[i] >= terrain::CWalkField::FAR_AWAY) && (w->theirs[i] >= terrain::CWalkField::FAR_AWAY)) {
		return p.SqDistance2D(w->own) < p.SqDistance2D(w->foe);
	}
	return w->ours[i] <= w->theirs[i];
}

}  // namespace circuit
