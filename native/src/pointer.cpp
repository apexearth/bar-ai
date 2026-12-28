#include "pointer.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <map>

#include "../third_party/onnxruntime/onnxruntime_c_api.h"
#include "tokens.h"

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#else
#include <dlfcn.h>
#endif

namespace bl {

namespace {
constexpr int MEMORY = 120 * FPS;      // FPS: tokens.h
double ms_since(std::chrono::steady_clock::time_point t) { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t).count(); }
float byte_of(double v) { return (float)(int)std::min(255.0, std::max(0.0, v)) / 255.0f; }      // the lessons are kept in bytes
float lg(double m) { return byte_of(std::log2(1 + m) / 12 * 255); }
float num(double v) { return (float)(std::log2(1 + std::max(v, 0.0)) / 12); }
// the first row of a table in frame order at frame f or later
int64_t from_frame(const Table& t, double f) {
    int64_t a = 0, b = t.rows();
    while (a < b) {
        const int64_t c = (a + b) / 2;
        if (t.at(c, 0) < f) a = c + 1;
        else b = c;
    }
    return a;
}
}  // namespace

// One loaded network for all seats; ONNX Runtime allows runs side by side, `turn` keeps them one at a time.
struct Pointer::Session {
    const OrtApi* api = nullptr;
    OrtEnv* env = nullptr;
    OrtSessionOptions* so = nullptr;
    OrtMemoryInfo* mem = nullptr;
    OrtSession* s = nullptr;
    std::mutex turn;
    ~Session() {
        if (!api) return;
        if (s) api->ReleaseSession(s);
        if (mem) api->ReleaseMemoryInfo(mem);
        if (so) api->ReleaseSessionOptions(so);
        if (env) api->ReleaseEnv(env);
    }
    bool ok(OrtStatus* st, std::string& err) {
        if (!st) return true;
        err = api->GetErrorMessage(st);
        api->ReleaseStatus(st);
        return false;
    }
    bool open(const std::string& onnx, const std::string& lib, std::string& err) {
        typedef const OrtApiBase*(ORT_API_CALL * GetBase)();
        GetBase get = nullptr;
#ifdef _WIN32
        auto wide = [](const std::string& a) {
            std::wstring w(MultiByteToWideChar(CP_UTF8, 0, a.c_str(), -1, nullptr, 0), 0);
            MultiByteToWideChar(CP_UTF8, 0, a.c_str(), -1, &w[0], (int)w.size());
            return w;
        };
        if (HMODULE h = LoadLibraryExW(wide(lib).c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH)) get = (GetBase)GetProcAddress(h, "OrtGetApiBase");
        const std::wstring path = wide(onnx);
#else
        if (void* h = dlopen(lib.c_str(), RTLD_NOW | RTLD_LOCAL)) get = (GetBase)dlsym(h, "OrtGetApiBase");
        const std::string path = onnx;
#endif
        if (!get || !(api = get()->GetApi(ORT_API_VERSION))) {
            err = "no usable ONNX Runtime at " + lib;
            return false;
        }
        return ok(api->CreateEnv(ORT_LOGGING_LEVEL_WARNING, "pointer", &env), err) && ok(api->CreateSessionOptions(&so), err) && ok(api->SetIntraOpNumThreads(so, 1), err) &&
               ok(api->SetInterOpNumThreads(so, 1), err) && ok(api->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &mem), err) &&
               ok(api->CreateSession(env, path.c_str(), so, &s), err);
    }
    bool run(std::vector<float>& x, std::vector<float>& n, std::vector<float>& maps, std::vector<float>& nums, std::string& err) {
        std::lock_guard<std::mutex> l(turn);
        const int64_t dx[4] = {1, CH, N, N}, dn[2] = {1, NS};
        OrtValue *in[2] = {nullptr, nullptr}, *out[2] = {nullptr, nullptr};
        const char *ni[2] = {"x", "s"}, *no[2] = {"maps", "nums"};
        float *a = nullptr, *b = nullptr;
        const bool good = ok(api->CreateTensorWithDataAsOrtValue(mem, x.data(), x.size() * 4, dx, 4, ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, &in[0]), err) &&
                          ok(api->CreateTensorWithDataAsOrtValue(mem, n.data(), n.size() * 4, dn, 2, ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, &in[1]), err) &&
                          ok(api->Run(s, nullptr, ni, in, 2, no, 2, out), err) && ok(api->GetTensorMutableData(out[0], (void**)&a), err) && ok(api->GetTensorMutableData(out[1], (void**)&b), err);
        if (good) maps.assign(a, a + OUTS * N * N), nums.assign(b, b + NUMS);
        for (OrtValue* v : {in[0], in[1], out[0], out[1]})
            if (v) api->ReleaseValue(v);
        return good;
    }
};

int Pointer::cell_at(float x, float z) const {
    return std::clamp((int)(z / cell_), 0, N - 1) * N + std::clamp((int)(x / cell_), 0, N - 1);
}

bool Pointer::init(const View& v, int team, const std::string& onnx, const std::string& ort_lib, bool live, std::string& err) {
    team_ = team, live_ = live;
    ally_ = v.teams.count(team) ? v.teams.at(team).ally : -1;
    for (size_t i = 0; i < v.allies.size(); i++)
        if (v.allies[i] == ally_) bit_ = (int)i;
    foe_team_.assign(256, 0);
    for (const auto& t : v.teams)
        if (t.first >= 0 && t.first < 256) {
            foe_team_[t.first] = t.second.ally != ally_;
            players_ += std::count(v.allies.begin(), v.allies.end(), t.second.ally) > 0;      // not Gaia
        }
    cell_ = std::max(512, (int)std::ceil(std::max(v.size_x, v.size_z) / N / 64) * 64);
    auto col = [](const char* k) { for (int j = 0; j < RAW; j++) if (std::string(STAT_NAMES[j]) == k) return j; return 0; };
    const int make = col("metal_make"), D = (int)v.stats.rows();
    for (int d = 0; d < D; d++) {
        const bool mob = v.stats.at(d, STAT_SPEED) > 0, bld = v.stats.at(d, STAT_BUILDPOWER) > 0, armed = v.stats.at(d, STAT_GROUND_DPS) > 0 || v.stats.at(d, STAT_AA_DPS) > 0;
        const bool con = mob && bld && v.stats.at(d, STAT_FACTORY) == 0, com = con && armed && v.stats.at(d, make) > 0;
        metal_.push_back(std::min(v.stats.at(d, 0), 1e5f)), sight_.push_back(std::max(v.stats.at(d, STAT_SIGHT), 0.0f));
        mob_.push_back(mob), army_.push_back(mob && armed && !bld), guns_.push_back(!mob && armed), eco_.push_back(!mob && !armed), con_.push_back(con && !com), com_.push_back(com);
    }
    // ground: which cells are on the map, height against the middle one, steepness; metal spots
    const int nx = v.heights_nx, nz = v.heights_nz, hs = v.hstep;
    if (nx < 2 || nz < 2 || D == 0) {
        err = "no heights or unit types";
        return false;
    }
    std::vector<double> n(N * N), sum(N * N), steep(N * N), spot(N * N);
    auto h = [&](int z, int x) { return (double)v.heights[(size_t)z * nx + x]; };
    for (int z = 0; z < nz; z++)
        for (int x = 0; x < nx; x++) {
            const int c = std::min((z * hs + hs / 2) / cell_, N - 1) * N + std::min((x * hs + hs / 2) / cell_, N - 1);
            const int z0 = std::max(z - 1, 0), z1 = std::min(z + 1, nz - 1), x0 = std::max(x - 1, 0), x1 = std::min(x + 1, nx - 1);
            n[c]++, sum[c] += h(z, x), steep[c] += std::hypot((h(z1, x) - h(z0, x)) / ((z1 - z0) * hs), (h(z, x1) - h(z, x0)) / ((x1 - x0) * hs));
        }
    std::vector<float> all = v.heights;
    std::sort(all.begin(), all.end());
    const double mid = (all[(all.size() - 1) / 2] + (double)all[all.size() / 2]) / 2;
    for (int64_t i = 0; i < v.spots.rows(); i++) spot[cell_at(v.spots.at(i, 0), v.spots.at(i, 1))]++;
    flat_.assign(4 * N * N, 0);
    for (int c = 0; c < N * N; c++) {
        flat_[3 * N * N + c] = byte_of(spot[c] * 60);
        if (n[c] == 0) continue;
        flat_[c] = 1, flat_[N * N + c] = byte_of((sum[c] / n[c] - mid) / 400 * 64 + 128), flat_[2 * N * N + c] = byte_of(steep[c] / n[c] * 200);
    }
    looked_.assign(N * N, -(1 << 29));
    // the sixteenth of the map the middle of the enemy's starts lies in
    double ex = 0, ez = 0, k = 0;
    for (int64_t i = 0; i < v.boxes.rows(); i++)
        if ((int)v.boxes.at(i, 0) != ally_) ex += (v.boxes.at(i, 1) + v.boxes.at(i, 3)) / 2, ez += (v.boxes.at(i, 2) + v.boxes.at(i, 4)) / 2, k++;
    e_start_.assign(N * N, 0);
    if (k > 0) {
        const int qx = (int)(ex / k / v.size_x * 3.999), qz = (int)(ez / k / v.size_z * 3.999);
        for (int z = 0; z < N; z++)
            for (int x = 0; x < N; x++) e_start_[z * N + x] = (int)((z + .5) * cell_ / v.size_z * 4) == qz && (int)((x + .5) * cell_ / v.size_x * 4) == qx;
    }
    if (onnx.empty()) return true;      // tests of the maps alone
    static std::mutex mu;
    static std::map<std::string, std::weak_ptr<Session>> open;
    std::lock_guard<std::mutex> l(mu);
    if (!(net_ = open[onnx].lock())) {
        net_ = std::make_shared<Session>();
        if (!net_->open(onnx, ort_lib, err)) {
            net_.reset();
            return false;
        }
        open[onnx] = net_;
    }
    th_ = std::thread([this] { run(); });
    return true;
}

Pointer::~Pointer() {
    { std::lock_guard<std::mutex> l(m_); quit_ = true; }
    cv_.notify_all();
    if (th_.joinable()) th_.join();
}

void Pointer::run() {
#ifdef _WIN32
    SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_BELOW_NORMAL);
#endif
    std::unique_lock<std::mutex> l(m_);
    while (true) {
        cv_.wait(l, [&] { return quit_ || job_; });
        if (quit_) return;
        job_ = false;
        std::vector<float> x = jx_, s = js_;
        Answer a;
        a.frame = job_frame_, a.cell = (float)cell_;
        std::string err;
        l.unlock();
        const auto t = std::chrono::steady_clock::now();
        const bool ok = net_->run(x, s, a.maps, a.nums, err);
        const double ms = ms_since(t);
        l.lock();
        if (ok) ans_ = std::move(a);
        net_ms += ms, looks++;
    }
}

void Pointer::step(const View& v, int q, bool look) {
    const auto t0 = std::chrono::steady_clock::now();
    const int D = (int)metal_.size();
    auto def = [&](int d) { return d >= 0 && d < D ? d : 0; };
    for (; dead_at_ < v.dead.rows() && v.dead.at(dead_at_, 0) <= q; dead_at_++) {
        const float* r = v.dead.row(dead_at_);
        const int t = (int)r[3], by = (int)r[6];
        const bool foe = t >= 0 && t < 256 && foe_team_[t], by_foe = by >= 0 && by < 256 && foe_team_[by];
        if (t == team_ && (by_foe || (live_ && by < 0))) deaths_.push_back({(int)r[0], r[4], r[5], metal_[def((int)r[2])], true});
        else if (foe && by == team_) deaths_.push_back({(int)r[0], r[4], r[5], metal_[def((int)r[2])], false});
        fell_[(int)r[1]] = (int)r[0];
        auto it = units_.find((int)r[1]);
        if (it != units_.end() && it->second.frame <= r[0] && (!foe || live_ || it->second.seen >= r[0] - (mob_[def((int)r[2])] ? 5 : 11) * FPS)) units_.erase(it);      // an enemy's death that was not seen is not known
    }
    for (auto it = fell_.begin(); it != fell_.end();) it = q - it->second > 10 * FPS ? fell_.erase(it) : std::next(it);
    while (!deaths_.empty() && deaths_.front().frame <= q - 60 * FPS) deaths_.pop_front();
    // this moment's rows
    std::vector<std::array<float, 3>> eyes;      // the side's own units: place and half their sight
    for (int64_t i = from_frame(v.units, q); i < v.units.rows() && v.units.at(i, 0) == q; i++) {
        const float* r = v.units.row(i);
        const int t = (int)r[3], d = def((int)r[2]);
        const bool foe = t < 0 || t >= 256 || foe_team_[t];
        const int b = ((int)r[10] >> (2 * bit_)) & 3;
        if (foe && !b) continue;
        if (!fell_.empty())
            if (auto f = fell_.find((int)r[1]); f != fell_.end() && q >= f->second && q - f->second <= 3 * FPS) continue;
        Unit& u = units_[(int)r[1]];
        if (d && u.def && d != u.def) u = Unit();       // the number of a dead unit used again
        if (d || !u.def) u.def = d;
        u.frame = q, u.team = t, u.x = r[4], u.z = r[5], u.done = r[9] >= 1;
        if (foe) {
            u.seen = q, u.sx = r[4], u.sz = r[5], u.knows |= (b & 1) != 0;
            continue;
        }
        const float R = sight_[d];
        eyes.push_back({r[4], r[5], .5f * R});
        static const float o[5][2] = {{0, 0}, {.6f, 0}, {-.6f, 0}, {0, .6f}, {0, -.6f}};
        for (auto& p : o) looked_[cell_at(r[4] + p[0] * R, r[5] + p[1] * R)] = q;
        if (t == team_ && start_ < 0) start_ = cell_at(r[4], r[5]);
    }
    enum { ARMY, GUNS, ECO, CON, COM, A_ARMY, A_GUNS, A_ECO, E_NOW, E_GUNS, E_ECO, MEM, LO, KI, MAPS };
    static thread_local std::array<Map, MAPS> m;
    for (Map& a : m) a.fill(0);
    std::vector<float> age(N * N, 0);
    for (auto it = units_.begin(); it != units_.end();) {
        Unit& u = it->second;
        const int d = u.def;
        const bool foe = u.team < 0 || u.team >= 256 || foe_team_[u.team];
        if (!foe) {
            if (q - u.frame > (mob_[d] ? 2 : 25 * FPS)) {
                it = q - u.frame > 60 * FPS ? units_.erase(it) : std::next(it);
                continue;
            }
            if (u.done) {
                const int c = cell_at(u.x, u.z);
                const double w = metal_[d];
                if (u.team == team_) {
                    if (army_[d]) m[ARMY][c] += w;
                    else if (guns_[d]) m[GUNS][c] += w;
                    else if (eco_[d]) m[ECO][c] += w;
                    else if (con_[d]) m[CON][c] += w;
                    else if (com_[d]) m[COM][c] += w;
                } else {
                    if (army_[d]) m[A_ARMY][c] += w;
                    else if (guns_[d]) m[A_GUNS][c] += w;
                    else if (eco_[d]) m[A_ECO][c] += w;
                }
            }
            ++it;
            continue;
        }
        const int c = cell_at(u.sx, u.sz), old = q - u.seen;
        const bool building = u.knows && !mob_[d];
        bool gone = !building && old >= MEMORY;
        // a building is written every 10 s while it is in sight: looked at from near since and not there, it is gone
        if (building && old > 11 * FPS && looked_[c] == q)
            for (const auto& e : eyes)
                if ((e[0] - u.sx) * (e[0] - u.sx) + (e[1] - u.sz) * (e[1] - u.sz) < e[2] * e[2]) {
                    gone = true;
                    break;
                }
        if (gone) {
            it = units_.erase(it);
            continue;
        }
        const double w = u.knows ? metal_[d] : 100.0;
        if (!u.knows || army_[d]) {
            if (old <= 2) m[E_NOW][c] += w;
            else m[MEM][c] += w, age[c] = std::max(age[c], 1 - (float)old / MEMORY);
        } else if (guns_[d]) m[E_GUNS][c] += w;
        else if (eco_[d]) m[E_ECO][c] += w;
        ++it;
    }
    past_.push_back({q, m[ARMY], m[E_NOW]});
    while (q - past_.front().frame > 20 * FPS) past_.pop_front();
    if (look) {
        const Past* was = &past_.front();
        for (const Past& p : past_)
            if (std::abs(q - 15 * FPS - p.frame) < std::abs(q - 15 * FPS - was->frame)) was = &p;
        for (const Death& d : deaths_)
            if (d.frame <= q) m[d.lost ? LO : KI][cell_at(d.x, d.z)] += d.m;
        x_ = flat_;
        x_.reserve(CH * N * N);
        auto put = [&](const Map& a) { for (double w : a) x_.push_back(lg(w)); };
        for (int k = ARMY; k <= MEM; k++) put(m[k]);
        for (float a : age) x_.push_back((float)(int)(a * 255) / 255.0f);
        for (int f : looked_) x_.push_back(byte_of(255 * std::exp(-(double)(q - f) / (60 * FPS))));
        put(was->army), put(was->foe), put(m[LO]), put(m[KI]);
        for (int c = 0; c < N * N; c++) x_.push_back(c == start_ ? 1.0f : 0.0f);
        x_.insert(x_.end(), e_start_.begin(), e_start_.end());
        double tot[MAPS], e[3] = {0, 0, 0};
        for (int k = 0; k < MAPS; k++) {
            tot[k] = 0;
            for (double w : m[k]) tot[k] += w;
        }
        for (int64_t i = from_frame(v.econ, q + 1) - 1, n = 0; i >= 0 && n < 64; i--, n++)
            if ((int)v.econ.at(i, 1) == team_) {
                e[0] = v.econ.at(i, 5), e[1] = v.econ.at(i, 2), e[2] = v.econ.at(i, 10);
                break;
            }
        s_ = {q / (float)FPS / 60 / 30, cell_ / 1024.0f, num(e[0]), num(e[1]), num(e[2]), num(tot[ARMY]), num(tot[A_ARMY]), num(tot[E_NOW] + tot[MEM]), num(tot[GUNS]),
              num(tot[E_GUNS]), num(tot[ECO]), num(tot[E_ECO]), players_ / 16.0f, num(tot[LO]), num(tot[KI])};
        if (net_) {
            { std::lock_guard<std::mutex> l(m_); jx_ = x_, js_ = s_, job_frame_ = q, job_ = true; }
            cv_.notify_one();
        }
    }
    const double ms = ms_since(t0);
    game_ms += ms, game_most = std::max(game_most, ms);
}

int Pointer::places(What w, float* out, int cap, int* frame) {
    std::lock_guard<std::mutex> l(m_);
    if (ans_.frame < 0) return -1;
    if (frame) *frame = ans_.frame;
    const float* p = ans_.maps.data() + (size_t)w * N * N;
    std::vector<int> ix;
    for (int c = 0; c < N * N; c++)
        if (p[c] >= .002f) ix.push_back(c);
    std::sort(ix.begin(), ix.end(), [&](int a, int b) { return p[a] != p[b] ? p[a] > p[b] : a < b; });
    int n = 0;
    for (; n < cap && n < (int)ix.size(); n++) out[3 * n] = (ix[n] % N + .5f) * ans_.cell, out[3 * n + 1] = (ix[n] / N + .5f) * ans_.cell, out[3 * n + 2] = p[ix[n]];
    return n;
}

}  // namespace bl
