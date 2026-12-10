// data.py Game.live + Game.example + collate's force column, for one side at one frame.
#include <algorithm>
#include <cmath>
#include <map>
#include <numeric>
#include <unordered_map>
#include <unordered_set>

#include "armynet.h"
#include "npmath.h"

#pragma fp_contract(off)

namespace armynet {

namespace {

struct Disk {
    std::vector<int> dy, dx;
};
const std::vector<Disk>& disks() {
    static std::vector<Disk> d = [] {
        std::vector<Disk> v(9);
        for (int r = 0; r < 9; r++)
            for (int y = -r; y <= r; y++)
                for (int x = -r; x <= r; x++)
                    if (x * x + y * y <= r * r + r) v[r].dy.push_back(y), v[r].dx.push_back(x);
        return v;
    }();
    return d;
}

inline int64_t clampi(int64_t v, int64_t lo, int64_t hi) { return v < lo ? lo : v > hi ? hi : v; }

struct Ctx {
    const Tables* t;
    float mapxf, mapzf;   // float32(mapx), as numpy's weak scalar
    double mapx, mapz;
    float* grid;
    void cell(float x, float z, int64_t& cx, int64_t& cz) const {
        float a = x / mapxf;
        a = a * 64.0f;
        float b = z / mapzf;
        b = b * 64.0f;
        cx = clampi(static_cast<int64_t>(a), 0, G - 1);
        cz = clampi(static_cast<int64_t>(b), 0, G - 1);
    }
    void splat(float* g, float x, float z, float v) const {
        int64_t cx, cz;
        cell(x, z, cx, cz);
        g[cz * G + cx] += v;
    }
    // _splat_disk: units grouped by disk radius (ascending), each unit's disk in order
    void splat_disk(int ch, const std::vector<float>& xs, const std::vector<float>& zs, const std::vector<float>& vals,
                    const std::vector<int64_t>& rc) const {
        if (xs.empty()) return;
        float* g = grid + static_cast<size_t>(ch) * G * G;
        std::vector<int64_t> rs(rc);
        std::sort(rs.begin(), rs.end());
        rs.erase(std::unique(rs.begin(), rs.end()), rs.end());
        for (int64_t r : rs) {
            const Disk& dk = disks()[r];
            for (size_t i = 0; i < xs.size(); i++) {
                if (rc[i] != r) continue;
                int64_t cx, cz;
                cell(xs[i], zs[i], cx, cz);
                for (size_t o = 0; o < dk.dy.size(); o++) {
                    int64_t yy = cz + dk.dy[o], xx = cx + dk.dx[o];
                    if (yy >= 0 && yy < G && xx >= 0 && xx < G) g[yy * G + xx] += vals[i];
                }
            }
        }
    }
    std::vector<int64_t> radius_f(const std::vector<float>& r) const {
        const float cs = static_cast<float>(std::max(mapx, mapz) / G);
        std::vector<int64_t> out(r.size());
        for (size_t i = 0; i < r.size(); i++) out[i] = clampi(static_cast<int64_t>(np::rintf(r[i] / cs)), 0, 8);
        return out;
    }
    std::vector<int64_t> radius_d(const std::vector<double>& r) const {
        const double cs = std::max(mapx, mapz) / G;
        std::vector<int64_t> out(r.size());
        for (size_t i = 0; i < r.size(); i++) out[i] = clampi(static_cast<int64_t>(np::rint(r[i] / cs)), 0, 8);
        return out;
    }
    void log1p_ch(int ch) const {
        float* g = grid + static_cast<size_t>(ch) * G * G;
        for (int i = 0; i < G * G; i++) g[i] = np::log1pf(g[i]);
    }
};

}  // namespace

void Builder::example(const Rows& units_in, const std::vector<Hit>& hits_in, const AbsLatest& absent_prior,
                      const PastLast& past, const std::vector<TaskStart>& starts, int team, int64_t f,
                      Inputs& out) {
    const Tables& T = *t;
    const int64_t nd = T.nd;
    Ctx C{&T, static_cast<float>(s->mapx), static_cast<float>(s->mapz), static_cast<double>(s->mapx),
          static_cast<double>(s->mapz), nullptr};
    const double mapx1 = std::max(C.mapx, 1.0), mapz1 = std::max(C.mapz, 1.0);
    const float mapx1f = static_cast<float>(mapx1), mapz1f = static_cast<float>(mapz1);

    // _fill_steps (a no-op unless every mobile row sits on a whole second), then rows in frame order
    Rows U = units_in;
    {
        bool any_mob = false, off_grid = false;
        for (auto& r : U) {
            int64_t c = T.cls[clampi(static_cast<int64_t>(r.v[2]), 0, nd - 1)];
            if (c != 0) {
                any_mob = true;
                if (std::fmod(r.v[0], 30.0f) != 0.0f) off_grid = true;
            }
        }
        if (any_mob && !off_grid) {
            Rows extra;
            for (int k = STEP; k < 30; k += STEP)
                for (auto& r : units_in) {
                    if (T.cls[clampi(static_cast<int64_t>(r.v[2]), 0, nd - 1)] == 0) continue;
                    Row q = r;
                    q.v[0] = q.v[0] + static_cast<float>(k);
                    q.v[4] = q.v[4] + (q.v[6] * static_cast<float>(k)) / 30.0f;
                    q.v[5] = q.v[5] + (q.v[7] * static_cast<float>(k)) / 30.0f;
                    extra.push_back(q);
                }
            U.insert(U.end(), extra.begin(), extra.end());
        }
    }
    std::stable_sort(U.begin(), U.end(), [](const Row& a, const Row& b) { return a.v[0] < b.v[0]; });
    const size_t N = U.size();
    std::vector<int64_t> frames(N), uid(N), udef(N), uteam(N), ually(N), ucls(N);
    int64_t maxteam = 0;
    for (auto& kv : T.ally_of) maxteam = std::max<int64_t>(maxteam, kv.first);
    int64_t umax = 0;
    for (size_t i = 0; i < N; i++) {
        frames[i] = static_cast<int64_t>(U[i].v[0]);
        uid[i] = static_cast<int64_t>(U[i].v[1]);
        udef[i] = clampi(static_cast<int64_t>(U[i].v[2]), 0, nd - 1);
        uteam[i] = static_cast<int64_t>(U[i].v[3]);
        umax = i == 0 ? uteam[i] : std::max(umax, uteam[i]);
    }
    std::vector<int64_t> lut(static_cast<size_t>(std::max(maxteam, N ? umax : 0) + 1), -9);
    for (auto& kv : T.ally_of)
        if (kv.first >= 0) lut[kv.first] = kv.second;
    for (size_t i = 0; i < N; i++) {
        ually[i] = uteam[i] >= 0 ? lut[clampi(uteam[i], 0, static_cast<int64_t>(lut.size()) - 1)] : -9;
        ucls[i] = T.cls[udef[i]];
    }
    auto ally_get = [&](int64_t tm) -> int64_t {
        auto it = T.ally_of.find(static_cast<int>(tm));
        return it == T.ally_of.end() ? -9 : it->second;
    };
    const int64_t ally = T.ally_of.at(team);
    int k = 0;
    while (s->allies[k] != ally) k++;

    auto rows_at = [&](int64_t fr, std::vector<size_t>& o) {
        o.clear();
        auto a = std::lower_bound(frames.begin(), frames.end(), fr) - frames.begin();
        auto b = std::lower_bound(frames.begin(), frames.end(), fr + 1) - frames.begin();
        for (auto i = a; i < b; i++) o.push_back(static_cast<size_t>(i));
    };
    auto rows_near = [&](int64_t fr, std::vector<size_t>& o) {
        o.clear();
        int64_t kk = (std::upper_bound(frames.begin(), frames.end(), fr) - frames.begin()) - 1;
        if (kk < 0 || fr - frames[kk] > 60) return;
        rows_at(frames[kk], o);
    };

    std::vector<size_t> idx;
    rows_at(f, idx);
    const size_t n = idx.size();
    std::vector<uint8_t> mine(n), friend_(n), foe(n), vis(n), radar(n), built(n), marmy(n);
    std::vector<int64_t> cls(n), d(n);
    std::vector<float> metal(n), x(n), z(n);
    for (size_t j = 0; j < n; j++) {
        size_t i = idx[j];
        int64_t bits = (static_cast<int64_t>(U[i].v[10]) >> (2 * k)) & 3;
        mine[j] = uteam[i] == team;
        friend_[j] = ually[i] == ally;
        foe[j] = ually[i] != ally && ually[i] >= 0;
        vis[j] = foe[j] && (bits & 1) > 0;
        radar[j] = foe[j] && (bits & 3) == 2;
        cls[j] = ucls[i];
        d[j] = udef[i];
        metal[j] = T.metal[d[j]];
        x[j] = U[i].v[4], z[j] = U[i].v[5];
        built[j] = U[i].v[9] >= 1.0f;
        marmy[j] = cls[j] == 3 || cls[j] == 4;
    }

    out.ch = channels();
    out.grid.assign(static_cast<size_t>(out.ch) * G * G, 0.0f);
    float* grid = out.grid.data();
    C.grid = grid;
    auto ch = [&](int c) { return grid + static_cast<size_t>(c) * G * G; };
    std::copy(T.height.begin(), T.height.begin() + G * G, ch(0));
    for (auto& sp : s->spots) C.splat(ch(1), sp[0], sp[1], 1.0f);
    for (size_t j = 0; j < n; j++) {
        if (mine[j] && marmy[j] && built[j]) C.splat(ch(2), x[j], z[j], metal[j]);
    }
    for (size_t j = 0; j < n; j++)
        if (mine[j] && cls[j] == 0) C.splat(ch(3), x[j], z[j], metal[j]);
    for (size_t j = 0; j < n; j++)
        if (mine[j] && (cls[j] == 1 || cls[j] == 2)) C.splat(ch(4), x[j], z[j], metal[j]);
    for (size_t j = 0; j < n; j++)
        if (friend_[j] && !mine[j] && cls[j] != 0) C.splat(ch(5), x[j], z[j], metal[j]);
    for (size_t j = 0; j < n; j++)
        if (friend_[j] && !mine[j] && cls[j] == 0) C.splat(ch(6), x[j], z[j], metal[j]);
    for (size_t j = 0; j < n; j++)
        if (vis[j] && cls[j] != 0) C.splat(ch(7), x[j], z[j], metal[j]);
    for (size_t j = 0; j < n; j++)
        if (radar[j]) C.splat(ch(9), x[j], z[j], 1.0f);

    // _memory: the enemy as this side last saw it
    std::vector<float> mx, mz, mage, mvx, mvz, mhp;
    std::vector<int64_t> md, mui;
    std::vector<uint8_t> mstatic, minsight;
    {
        std::unordered_map<int64_t, int64_t> first_seen;
        std::vector<int64_t> bitsall(N);
        std::vector<uint8_t> foeall(N);
        for (size_t i = 0; i < N; i++) {
            bitsall[i] = (static_cast<int64_t>(U[i].v[10]) >> (2 * k)) & 3;
            foeall[i] = ually[i] != ally && ually[i] >= 0;
            if (foeall[i] && (bitsall[i] & 1)) first_seen.emplace(uid[i], frames[i]);
        }
        std::vector<size_t> m;
        for (size_t i = 0; i < N; i++) {
            if (!foeall[i]) continue;
            bool known = false;
            auto it = first_seen.find(uid[i]);
            if (it != first_seen.end()) known = frames[i] >= it->second;
            if ((bitsall[i] & 1) || (bitsall[i] > 0 && known)) m.push_back(i);
        }
        std::vector<int64_t> fr(m.size());
        for (size_t q = 0; q < m.size(); q++) fr[q] = frames[m[q]];
        size_t lo = std::lower_bound(fr.begin(), fr.end(), f - MEMORY_F) - fr.begin();
        size_t hi = std::upper_bound(fr.begin(), fr.end(), f) - fr.begin();
        std::map<int64_t, size_t> last;  // uid -> its last position in sl (sl ascends)
        for (size_t q = 0; q < lo; q++)
            if (ucls[m[q]] == 0) last[uid[m[q]]] = q;
        for (size_t q = lo; q < hi; q++) last[uid[m[q]]] = q;
        std::vector<size_t> keep;
        for (auto& kv : last) keep.push_back(kv.second);
        std::vector<uint8_t> drop(keep.size(), 0);
        if (absent_on) {
            bool any_static = false;
            for (size_t q : keep) any_static |= ucls[m[q]] == 0;
            if (any_static) {
                std::vector<float> ax(N), az(N), asight(N);
                std::vector<int64_t> abits(N);
                std::vector<uint8_t> ast(N);
                for (size_t i = 0; i < N; i++) {
                    ax[i] = U[i].v[4], az[i] = U[i].v[5];
                    abits[i] = static_cast<int64_t>(U[i].v[10]);
                    ast[i] = ucls[i] == 0;
                    asight[i] = T.sight[udef[i]];
                }
                AbsMarks marks = absence_marks(frames, uid, ax, az, abits, ually, ast, asight, s->allies, nullptr);
                for (auto& kv : absent_prior) {
                    auto it = marks.find(kv.first);
                    if (it == marks.end()) {
                        marks[kv.first] = {kv.second};
                    } else {
                        auto& v = it->second;
                        v.push_back(kv.second);
                        std::sort(v.begin(), v.end());
                        v.erase(std::unique(v.begin(), v.end()), v.end());
                    }
                }
                if (!marks.empty())
                    for (size_t q = 0; q < keep.size(); q++) {
                        size_t i = m[keep[q]];
                        if (ucls[i] != 0) continue;
                        auto it = marks.find({k, uid[i], static_cast<int64_t>(U[i].v[4]), static_cast<int64_t>(U[i].v[5])});
                        if (it == marks.end()) continue;
                        auto& a = it->second;
                        size_t jj = std::upper_bound(a.begin(), a.end(), f) - a.begin();
                        drop[q] = jj > 0 && a[jj - 1] > frames[i];
                    }
            }
        }
        for (size_t q = 0; q < keep.size(); q++) {
            if (drop[q]) continue;
            size_t i = m[keep[q]];
            const Row& r = U[i];
            mx.push_back(r.v[4]), mz.push_back(r.v[5]), md.push_back(udef[i]);
            mage.push_back(static_cast<float>(static_cast<double>(f - frames[i]) / 30.0));
            mstatic.push_back(ucls[i] == 0);
            mvx.push_back(r.v[6]), mvz.push_back(r.v[7]);
            bool ins = (bitsall[i] & 1) > 0;
            minsight.push_back(ins);
            mhp.push_back(ins ? r.v[8] : -1.0f);
            mui.push_back(uid[i]);
        }
    }
    const size_t M = mx.size();
    for (size_t q = 0; q < M; q++) {
        const int64_t dq = md[q];
        const bool mob = !mstatic[q] && (T.cls[dq] == 2 || T.cls[dq] == 3) && mage[q] <= 60.0f;
        if (T.g[dq] > 0 && T.range[dq] > 0 && (mob || mstatic[q]))
            out.thr_x.push_back(mx[q]), out.thr_z.push_back(mz[q]), out.thr_r.push_back(T.range[dq]),
                out.thr_v.push_back(mstatic[q] ? 0.0 : static_cast<double>(T.speed[dq]));
    }
    std::vector<float> fade(M), mmetal(M), w(M);
    for (size_t q = 0; q < M; q++) {
        fade[q] = np::expf((-mage[q]) / 60.0f);
        mmetal[q] = T.metal[md[q]];
        w[q] = mstatic[q] ? 1.0f : fade[q];
    }
    for (size_t q = 0; q < M; q++)
        if (mstatic[q]) C.splat(ch(8), mx[q], mz[q], mmetal[q]);
    for (size_t q = 0; q < M; q++)
        if (!mstatic[q] && mage[q] > 0) C.splat(ch(10), mx[q], mz[q], mmetal[q] * fade[q]);
    {
        std::vector<float> v11(M), v12(M), r11(M), r12(M);
        for (size_t q = 0; q < M; q++) {
            v11[q] = T.g[md[q]] * w[q];
            v12[q] = T.a[md[q]] * w[q];
            r11[q] = T.range[md[q]];
            r12[q] = std::max(T.range[md[q]], 500.0f);
        }
        C.splat_disk(11, mx, mz, v11, C.radius_f(r11));
        C.splat_disk(12, mx, mz, v12, C.radius_f(r12));
    }
    auto disk_sel = [&](int c, auto pred, auto val, auto rad) {
        std::vector<float> xs, zs, vs, rs;
        for (size_t j = 0; j < n; j++)
            if (pred(j)) xs.push_back(x[j]), zs.push_back(z[j]), vs.push_back(val(j)), rs.push_back(rad(j));
        C.splat_disk(c, xs, zs, vs, C.radius_f(rs));
    };
    disk_sel(13, [&](size_t j) { return friend_[j] && built[j] && T.g[d[j]] > 0; }, [&](size_t j) { return T.g[d[j]]; },
             [&](size_t j) { return T.range[d[j]]; });
    disk_sel(14, [&](size_t j) { return friend_[j] && built[j]; }, [&](size_t) { return 1.0f; },
             [&](size_t j) { return T.sight[d[j]]; });
    disk_sel(15, [&](size_t j) { return friend_[j] && built[j] && T.radar[d[j]] > 0; }, [&](size_t) { return 1.0f; },
             [&](size_t j) { return T.radar[d[j]]; });
    for (int c = 1; c <= 13; c++) C.log1p_ch(c);
    for (int i = 0; i < G * G; i++) {
        ch(14)[i] = std::min(ch(14)[i], 1.0f);
        ch(15)[i] = std::min(ch(15)[i], 1.0f);
    }
    {
        const double step = 1.0 / 63.0;
        for (int zz = 0; zz < G; zz++)
            for (int xx = 0; xx < G; xx++) {
                ch(16)[zz * G + xx] = static_cast<float>(xx == G - 1 ? 1.0 : xx * step);
                ch(17)[zz * G + xx] = static_cast<float>(zz == G - 1 ? 1.0 : zz * step);
            }
        std::copy(T.height.begin() + G * G, T.height.begin() + 2 * G * G, ch(18));
        std::copy(T.height.begin() + 2 * G * G, T.height.begin() + 3 * G * G, ch(19));
    }
    {
        bool anymob = false;
        for (size_t q = 0; q < M; q++) anymob |= !mstatic[q];
        if (anymob) {
            std::vector<float> tmp(3 * G * G, 0.0f);
            std::vector<float> wm(M);
            for (size_t q = 0; q < M; q++) wm[q] = mmetal[q] * fade[q];
            for (size_t q = 0; q < M; q++)
                if (!mstatic[q]) C.splat(tmp.data(), mx[q], mz[q], wm[q]);
            for (size_t q = 0; q < M; q++)
                if (!mstatic[q]) C.splat(tmp.data() + G * G, mx[q], mz[q], wm[q] * mvx[q]);
            for (size_t q = 0; q < M; q++)
                if (!mstatic[q]) C.splat(tmp.data() + 2 * G * G, mx[q], mz[q], wm[q] * mvz[q]);
            for (int i = 0; i < G * G; i++) {
                float a = tmp[G * G + i] / (tmp[i] + 1.0f) / 100.0f;
                float b = tmp[2 * G * G + i] / (tmp[i] + 1.0f) / 100.0f;
                ch(20)[i] = std::min(std::max(a, -3.0f), 3.0f);
                ch(21)[i] = std::min(std::max(b, -3.0f), 3.0f);
            }
            const float xmax = static_cast<float>(C.mapx - 1), zmax = static_cast<float>(C.mapz - 1);
            for (size_t q = 0; q < M; q++) {
                if (mstatic[q] || !(mage[q] > 0)) continue;
                float ahead = std::min(mage[q], 20.0f);
                float px = std::min(std::max(mx[q] + mvx[q] * ahead, 0.0f), xmax);
                float pz = std::min(std::max(mz[q] + mvz[q] * ahead, 0.0f), zmax);
                C.splat(ch(22), px, pz, wm[q]);
            }
            C.log1p_ch(22);
        }
    }
    for (size_t q = 0; q < M; q++)
        if (mstatic[q] && T.eco[md[q]]) C.splat(ch(23), mx[q], mz[q], 1.0f);
    for (size_t j = 0; j < n; j++)
        if (mine[j] && cls[j] == 0 && T.eco[d[j]]) C.splat(ch(24), x[j], z[j], 1.0f);
    C.log1p_ch(23);
    C.log1p_ch(24);

    // _fire_layers (25, 26)
    {
        std::vector<Hit> H = hits_in;
        std::stable_sort(H.begin(), H.end(), [](const Hit& a, const Hit& b) { return a.v[0] < b.v[0]; });
        if (!H.empty()) {
            auto ub = [&](double key) {
                return std::upper_bound(H.begin(), H.end(), key, [](double v, const Hit& h) { return v < static_cast<double>(h.v[0]); }) - H.begin();
            };
            auto lo = ub(static_cast<double>(f - 300)), hi = ub(static_cast<double>(f));
            if (hi > lo) {
                std::vector<size_t> order(N);
                std::iota(order.begin(), order.end(), 0);
                std::stable_sort(order.begin(), order.end(), [&](size_t a, size_t b) {
                    return uid[a] != uid[b] ? uid[a] < uid[b] : frames[a] < frames[b];
                });
                std::vector<int64_t> suid(N), sfr(N);
                for (size_t i = 0; i < N; i++) suid[i] = uid[order[i]], sfr[i] = frames[order[i]];
                struct P {
                    float x, z;
                    int64_t team, def, bits;
                };
                auto pos = [&](int64_t u_, float frame, P& p) -> bool {
                    auto a = std::lower_bound(suid.begin(), suid.end(), u_) - suid.begin();
                    auto b = std::lower_bound(suid.begin(), suid.end(), u_ + 1) - suid.begin();
                    if (a == b) return false;
                    auto kk = a + (std::upper_bound(sfr.begin() + a, sfr.begin() + b, static_cast<double>(frame),
                                                    [](double v, int64_t e) { return v < static_cast<double>(e); }) - (sfr.begin() + a)) - 1;
                    if (kk < a || static_cast<double>(frame) - static_cast<double>(sfr[kk]) > 300) return false;
                    size_t r = order[kk];
                    p = {U[r].v[4], U[r].v[5], uteam[r], udef[r], static_cast<int64_t>(U[r].v[10])};
                    return true;
                };
                std::vector<float> vx_, vz_, vv, ax_, az_, av;
                for (auto hh = lo; hh < hi; hh++) {
                    const Hit& h = H[hh];
                    P vi, ai;
                    if (!pos(static_cast<int64_t>(h.v[2]), h.v[0], vi) || ally_get(vi.team) != ally) continue;
                    float hp = T.hp[vi.def];
                    float den = (1.0f > hp) ? 1.0f : hp;
                    float ratio = h.v[3] / den;
                    if (1.0f < ratio) ratio = 1.0f;
                    float val = ratio * T.metal[vi.def];
                    vx_.push_back(vi.x), vz_.push_back(vi.z), vv.push_back(val);
                    if (h.v[1] >= 0) {
                        if (pos(static_cast<int64_t>(h.v[1]), h.v[0], ai) && ally_get(ai.team) != ally) {
                            float sx_ = ai.x, sz_ = ai.z;
                            if (!((ai.bits >> (2 * k)) & 3)) {
                                float dx = sx_ - vi.x, dz = sz_ - vi.z;
                                double dn = static_cast<double>(np::hypotf(dx, dz));
                                if (1.0 > dn) dn = 1.0;
                                double mn = dn < 500.0 ? dn : 500.0;
                                if (500.0 < dn) mn = 500.0; else mn = dn;
                                sx_ = vi.x + (dx / static_cast<float>(dn)) * static_cast<float>(mn);
                                sz_ = vi.z + (dz / static_cast<float>(dn)) * static_cast<float>(mn);
                            }
                            ax_.push_back(sx_), az_.push_back(sz_), av.push_back(val);
                        }
                    }
                }
                for (size_t q = 0; q < vv.size(); q++) C.splat(ch(25), vx_[q], vz_[q], vv[q]);
                if (!av.empty()) C.splat_disk(26, ax_, az_, av, C.radius_d(std::vector<double>(av.size(), 300.0)));
                C.log1p_ch(25);
                C.log1p_ch(26);
            }
        }
    }
    for (size_t j = 0; j < n; j++)
        if (vis[j] && cls[j] == 4) C.splat(ch(27), x[j], z[j], metal[j]);
    for (size_t q = 0; q < M; q++)
        if (!mstatic[q] && mage[q] > 0 && T.cls[md[q]] == 4) C.splat(ch(27), mx[q], mz[q], mmetal[q] * fade[q]);
    C.log1p_ch(27);
    disk_sel(28, [&](size_t j) { return friend_[j] && built[j] && T.a[d[j]] > 0; }, [&](size_t j) { return T.a[d[j]]; },
             [&](size_t j) { return std::max(T.range[d[j]], 500.0f); });
    C.log1p_ch(28);

    // _reach (29: theirs as known, 30: ours)
    auto reach = [&](int c, const std::vector<float>& xs, const std::vector<float>& zs, const std::vector<float>& ms,
                     const std::vector<float>& sps) {
        if (xs.empty()) return;
        std::vector<int64_t> key(xs.size());
        for (size_t i = 0; i < xs.size(); i++) {
            int64_t cx, cz;
            C.cell(xs[i], zs[i], cx, cz);
            float sp = np::rintf(sps[i] / 10.0f) * 10.0f;
            sp = std::max(sp, 10.0f);
            key[i] = (cz * G + cx) * 10000 + static_cast<int64_t>(sp);
        }
        std::vector<int64_t> uk(key);
        std::sort(uk.begin(), uk.end());
        uk.erase(std::unique(uk.begin(), uk.end()), uk.end());
        std::vector<double> mm(uk.size(), 0.0);
        for (size_t i = 0; i < key.size(); i++)
            mm[std::lower_bound(uk.begin(), uk.end(), key[i]) - uk.begin()] += static_cast<double>(ms[i]);
        const double sx = C.mapx / G, sz = C.mapz / G;
        std::vector<double> acc(G * G, 0.0);
        for (size_t q = 0; q < uk.size(); q++) {
            auto it = reach_rows.find(uk[q]);
            if (it == reach_rows.end()) {
                if (reach_rows.size() > 6000) reach_rows.clear();
                std::vector<double> row(G * G);
                int64_t cl = uk[q] / 10000;
                double spd = static_cast<double>(uk[q] % 10000);
                double gx = (static_cast<double>(cl % G) + .5) * sx, gz = (static_cast<double>(cl / G) + .5) * sz;
                for (int zz = 0; zz < G; zz++)
                    for (int xx = 0; xx < G; xx++) {
                        double px = (xx + .5) * sx, pz = (zz + .5) * sz;
                        double tt = np::hypot(px - gx, pz - gz) / spd;
                        row[zz * G + xx] = np::exp((-tt) / REACH_S);
                    }
                it = reach_rows.emplace(uk[q], std::move(row)).first;
            }
            const double* row = it->second.data();
            const double mq = mm[q];
            if (q == 0)
                for (int i = 0; i < G * G; i++) acc[i] = 0.0 + mq * row[i];
            else
                for (int i = 0; i < G * G; i++) acc[i] += mq * row[i];
        }
        float* g = ch(c);
        for (int i = 0; i < G * G; i++) g[i] = static_cast<float>(np::log1p(acc[i]));
    };
    {
        std::vector<float> xs, zs, ms, sps;
        for (size_t q = 0; q < M; q++)
            if (!mstatic[q] && T.g[md[q]] > 0)
                xs.push_back(mx[q]), zs.push_back(mz[q]), ms.push_back(mmetal[q] * fade[q]), sps.push_back(T.speed[md[q]]);
        reach(29, xs, zs, ms, sps);
        xs.clear(), zs.clear(), ms.clear(), sps.clear();
        for (size_t j = 0; j < n; j++)
            if (friend_[j] && built[j] && cls[j] != 0 && T.g[d[j]] > 0)
                xs.push_back(x[j]), zs.push_back(z[j]), ms.push_back(metal[j]), sps.push_back(T.speed[d[j]]);
        reach(30, xs, zs, ms, sps);
    }

    // tokens: own focus units, the most valuable first
    std::vector<size_t> ti;
    for (size_t j = 0; j < n; j++)
        if (mine[j] && built[j] && (cls[j] == 3 || cls[j] == 4 || cls[j] == 5 || cls[j] == 6)) ti.push_back(j);
    std::stable_sort(ti.begin(), ti.end(), [&](size_t a, size_t b) { return -metal[a] < -metal[b]; });
    out.over.clear();
    for (size_t k = MAX_TOKENS; k < ti.size(); k++) out.over.push_back(uid[idx[ti[k]]]);
    if (ti.size() > MAX_TOKENS) ti.resize(MAX_TOKENS);
    const size_t nt = ti.size();
    out.n = static_cast<int>(nt);
    out.tok.assign(nt * TOKEN_F, 0.0f);
    out.uid.resize(nt);
    out.ux.resize(nt);
    out.uz.resize(nt);
    auto tk = [&](size_t j, int c) -> float& { return out.tok[j * TOKEN_F + c]; };
    static const int FOCUS[4] = {3, 4, 5, 6};
    for (size_t j = 0; j < nt; j++) {
        size_t jj = ti[j];
        const Row& r = U[idx[jj]];
        int64_t dd = d[jj];
        for (int c = 0; c < 4; c++) tk(j, c) = cls[jj] == FOCUS[c] ? 1.0f : 0.0f;
        tk(j, 4) = np::log1pf(T.metal[dd]);
        tk(j, 5) = np::log1pf(T.hp[dd]);
        tk(j, 6) = T.speed[dd] / 100.0f;
        tk(j, 7) = T.range[dd] / 1000.0f;
        tk(j, 8) = np::log1pf(T.g[dd]);
        tk(j, 9) = np::log1pf(T.a[dd]);
        tk(j, 10) = r.v[4] / mapx1f;
        tk(j, 11) = r.v[5] / mapz1f;
        tk(j, 12) = r.v[6] / 100.0f;
        tk(j, 13) = r.v[7] / 100.0f;
        tk(j, 14) = r.v[8];
        int64_t cmd = static_cast<int64_t>(r.v[11]);
        int slot = cmd == -1 ? 0 : cmd == 10 ? 1 : cmd == 16 ? 2 : cmd == 20 ? 3 : cmd == 15 ? 4 : 5;
        tk(j, 15 + slot) = 1.0f;
        bool has_t = r.v[12] >= 0;
        tk(j, 21) = has_t ? 1.0f : 0.0f;
        tk(j, 22) = has_t ? (r.v[12] - r.v[4]) / 2000.0f : 0.0f;
        tk(j, 23) = has_t ? (r.v[13] - r.v[5]) / 2000.0f : 0.0f;
        tk(j, 24) = T.sight[dd] / 1000.0f;
        tk(j, 25) = T.radar[dd] / 1000.0f;
        tk(j, 26) = (cls[jj] == 3 && T.range[dd] > 700.0f) ? 1.0f : 0.0f;
        tk(j, 27) = 1.0f;
        for (int c = 0; c < 5; c++) tk(j, 42 + c) = T.move[dd][c];
        for (int c = 0; c < STAT_F; c++) tk(j, TOKEN_BASE + c) = T.stat[static_cast<size_t>(dd) * STAT_F + c];
        out.uid[j] = uid[idx[jj]];
        out.ux[j] = r.v[4];
        out.uz[j] = r.v[5];
    }

    // _enemy_tokens
    {
        std::vector<size_t> order(M);
        std::iota(order.begin(), order.end(), 0);
        std::vector<uint8_t> now(M), vis_now(M);
        std::vector<float> efade(M), key(M);
        for (size_t q = 0; q < M; q++) {
            now[q] = mage[q] < 0.5f;
            vis_now[q] = now[q] && minsight[q];
            efade[q] = mstatic[q] ? 1.0f : np::expf((-mage[q]) / 60.0f);
            key[q] = -(mmetal[q] * efade[q]);
        }
        std::stable_sort(order.begin(), order.end(), [&](size_t a, size_t b) {
            uint8_t na = !vis_now[a], nb = !vis_now[b];
            if (na != nb) return na < nb;
            return key[a] < key[b];
        });
        if (order.size() > MAX_ETOKENS) order.resize(MAX_ETOKENS);
        out.ne = static_cast<int>(order.size());
        out.etok.assign(order.size() * E_TOKEN_F, 0.0f);
        for (size_t e = 0; e < order.size(); e++) {
            size_t q = order[e];
            float* r = &out.etok[e * E_TOKEN_F];
            for (int c = 0; c < STAT_F; c++) r[c] = T.stat[static_cast<size_t>(md[q]) * STAT_F + c];
            const int b = STAT_F;
            int64_t c8 = T.cls[md[q]];
            for (int c = 0; c < 8; c++) r[b + c] = c8 == c ? 1.0f : 0.0f;
            r[b + 8] = mx[q] / mapx1f;
            r[b + 9] = mz[q] / mapz1f;
            r[b + 10] = mvx[q] / 100.0f;
            r[b + 11] = mvz[q] / 100.0f;
            r[b + 12] = efade[q];
            r[b + 13] = vis_now[q] ? 1.0f : 0.0f;
            r[b + 14] = (now[q] && !minsight[q]) ? 1.0f : 0.0f;
            r[b + 15] = mstatic[q] ? 1.0f : 0.0f;
            r[b + 16] = vis_now[q] ? mhp[q] : -1.0f;
            r[b + 17] = np::log1pf(mmetal[q]) / 10.0f;
        }
    }

    // _task_features (28-35)
    std::vector<int64_t> task(nt, -1);
    {
        // a unit's last order before f: past holds orders of earlier decisions only, so its entry is that order
        std::vector<float> since(nt, 3.0f);
        for (size_t j = 0; j < nt; j++) {
            auto it = past.find(out.uid[j]);
            if (it == past.end()) continue;
            const double of = it->second.first;
            if (of < static_cast<double>(f) && static_cast<double>(f) - of <= QUIET_F) {
                task[j] = it->second.second;
                since[j] = static_cast<float>(std::min((static_cast<double>(f) - of) / 30.0 / 60.0, 3.0));
            }
        }
        // task ids are given in order and logged once, so a start sits at its id's index
        std::unordered_map<int64_t, const TaskStart*> ts;
        auto start_of = [&](int64_t tid) -> const TaskStart* {
            if (tid >= 0 && tid < static_cast<int64_t>(starts.size()) && static_cast<int64_t>(starts[tid].v[0]) == tid)
                return &starts[tid];
            if (ts.empty())
                for (auto& r : starts) ts[static_cast<int64_t>(r.v[0])] = &r;
            auto it = ts.find(tid);
            return it == ts.end() ? nullptr : it->second;
        };
        for (size_t j = 0; j < nt; j++) tk(j, 35) = since[j];
        std::vector<int64_t> tids;
        for (auto v : task)
            if (v != -1 && std::find(tids.begin(), tids.end(), v) == tids.end()) tids.push_back(v);
        for (int64_t tid : tids) {
            std::vector<float> xs, zs;
            for (size_t j = 0; j < nt; j++)
                if (task[j] == tid) xs.push_back(out.ux[j]), zs.push_back(out.uz[j]);
            const double cx = np::mean_f32(xs.data(), static_cast<int64_t>(xs.size()));
            const double cz = np::mean_f32(zs.data(), static_cast<int64_t>(zs.size()));
            const float cxf = static_cast<float>(cx), czf = static_cast<float>(cz);
            const TaskStart* st = start_of(tid);
            const float lg = static_cast<float>(np::log1p(static_cast<double>(xs.size())));
            for (size_t j = 0; j < nt; j++) {
                if (task[j] != tid) continue;
                tk(j, 28) = 1.0f;
                tk(j, 29) = lg;
                if (st) {
                    const double* sv = st->v;
                    tk(j, 30) = static_cast<float>(std::min((static_cast<double>(f) - sv[2]) / 30.0 / 120.0, 3.0));
                    tk(j, 31) = static_cast<float>((cx - sv[3]) / mapx1);
                    tk(j, 32) = static_cast<float>((cz - sv[4]) / mapz1);
                }
                tk(j, 33) = (cxf - out.ux[j]) / 2000.0f;
                tk(j, 34) = (czf - out.uz[j]) / 2000.0f;
            }
        }
    }
    out.task = task;

    // _fight_features (39-41)
    {
        std::vector<size_t> prev;
        if (f >= 150) rows_near(f - 150, prev);
        std::unordered_map<int64_t, float> hp_then;
        for (size_t kk : prev) hp_then[uid[kk]] = U[kk].v[8];
        for (size_t j = 0; j < nt; j++) {
            const Row& r = U[idx[ti[j]]];
            auto it = hp_then.find(out.uid[j]);
            tk(j, 39) = r.v[8] - (it == hp_then.end() ? r.v[8] : it->second);
        }
        std::vector<float> fx, fz, fm, ox, oz, om;
        for (size_t jj = 0; jj < n; jj++) {
            bool army = marmy[jj] && built[jj];
            if (vis[jj] && army) fx.push_back(x[jj]), fz.push_back(z[jj]), fm.push_back(metal[jj]);
            if (friend_[jj] && army) ox.push_back(x[jj]), oz.push_back(z[jj]), om.push_back(metal[jj]);
        }
        std::vector<float> sel;
        out.contact.assign(nt, 0);
        for (size_t j = 0; j < nt; j++) {
            const float ux = out.ux[j], uz = out.uz[j];
            sel.clear();
            for (size_t q = 0; q < fx.size(); q++) {
                float a = fx[q] - ux, b = fz[q] - uz;
                float d2 = a * a + b * b;
                if (d2 <= 360000.0f) out.contact[j] = 1;
                if (d2 <= 640000.0f) sel.push_back(fm[q]);
            }
            float e = np::sum_f32(sel.data(), static_cast<int64_t>(sel.size()));
            sel.clear();
            for (size_t q = 0; q < ox.size(); q++) {
                float a = ox[q] - ux, b = oz[q] - uz;
                float d2 = a * a + b * b;
                if (d2 <= 640000.0f) sel.push_back(om[q]);
            }
            float o = np::sum_f32(sel.data(), static_cast<int64_t>(sel.size()));
            tk(j, 40) = np::log1pf(e) - np::log1pf(o);
        }
        if (f >= 300) {
            std::vector<size_t> then;
            rows_near(f - 300, then);
            bool anyf = false;
            for (size_t jj = 0; jj < n; jj++) anyf |= friend_[jj] != 0;
            if (anyf) {
                std::unordered_set<int64_t> now_ids;
                for (size_t i : idx) now_ids.insert(uid[i]);
                std::vector<float> gx, gz, gm;
                for (size_t kk : then)
                    if (ually[kk] == ally && !now_ids.count(uid[kk]) && ucls[kk] != 0)
                        gx.push_back(U[kk].v[4]), gz.push_back(U[kk].v[5]), gm.push_back(T.metal[udef[kk]]);
                if (!gx.empty())
                    for (size_t j = 0; j < nt; j++) {
                        sel.clear();
                        for (size_t q = 0; q < gx.size(); q++) {
                            float a = gx[q] - out.ux[j], b = gz[q] - out.uz[j];
                            float d2 = a * a + b * b;
                            if (d2 <= 640000.0f) sel.push_back(gm[q]);
                        }
                        tk(j, 41) = np::log1pf(np::sum_f32(sel.data(), static_cast<int64_t>(sel.size())));
                    }
            }
        }
    }

    // scalars
    {
        std::vector<float> a1, a2, a3, a4;
        for (size_t j = 0; j < n; j++) {
            if (mine[j] && marmy[j]) a1.push_back(metal[j]);
            if (vis[j] && cls[j] != 0) a2.push_back(metal[j]);
            if (mine[j] && cls[j] == 0 && built[j]) a3.push_back(T.income[d[j]]);
        }
        for (size_t q = 0; q < M; q++)
            if (mstatic[q]) a4.push_back(T.income[md[q]]);
        auto sm = [](const std::vector<float>& v) { return static_cast<double>(np::sum_f32(v.data(), static_cast<int64_t>(v.size()))); };
        float sk = -1.0f;
        auto it = T.skill.find(team);
        if (it != T.skill.end()) sk = it->second;
        const double skd = sk;
        double v[SCAL] = {static_cast<double>(f) / 30 / 60 / 30, np::log1p(sm(a1)) / 10, np::log1p(sm(a2)) / 10,
                          C.mapx / 16000, C.mapz / 16000, static_cast<double>(nt) / 100, np::log1p(sm(a3)) / 5,
                          np::log1p(sm(a4)) / 5, skd >= 0.0 ? 1.0 : 0.0, std::max(skd, 0.0) / 50};
        out.scal.resize(SCAL);
        for (int i = 0; i < SCAL; i++) out.scal[i] = static_cast<float>(v[i]);
    }
    int c_next = CH;
    if (bal) {  // balance.planes_local: enemy army known (faded), own army now, own army within ARRIVE_S, within R
        const double R = 1000.0, bcx = C.mapx / G, bcz = C.mapz / G;
        std::vector<double> acc(3 * static_cast<size_t>(G) * G, 0.0);
        auto scatter = [&](double* o, float ux_, float uz_, double w_, double r_) {
            const int64_t kx = static_cast<int64_t>(std::ceil(r_ / bcx)) + 1, kz = static_cast<int64_t>(std::ceil(r_ / bcz)) + 1;
            const int64_t ci = clampi(static_cast<int64_t>(uz_ / static_cast<float>(bcz)), 0, G - 1);
            const int64_t cj = clampi(static_cast<int64_t>(ux_ / static_cast<float>(bcx)), 0, G - 1);
            for (int64_t i = ci - kz; i <= ci + kz; i++)
                for (int64_t j = cj - kx; j <= cj + kx; j++) {
                    if (i < 0 || i >= G || j < 0 || j >= G) continue;
                    const double dx = (static_cast<double>(j) + 0.5) * bcx - static_cast<double>(ux_);
                    const double dz = (static_cast<double>(i) + 0.5) * bcz - static_cast<double>(uz_);
                    if (np::sqrt(dx * dx + dz * dz) <= r_) o[i * G + j] += w_;
                }
        };
        double* e_ = acc.data();
        double* o_ = e_ + G * G;
        double* a_ = o_ + G * G;
        for (size_t q = 0; q < M; q++)
            if (!mstatic[q] && (T.cls[md[q]] == 3 || T.cls[md[q]] == 4))
                scatter(e_, mx[q], mz[q], static_cast<double>(mmetal[q] * fade[q]), R);
        for (size_t j = 0; j < n; j++) {
            if (!(friend_[j] && marmy[j] && built[j])) continue;
            scatter(o_, x[j], z[j], static_cast<double>(metal[j]), R);
            const float ra = 1000.0f + std::max(T.speed[d[j]], 1.0f) * 10.0f;   // float32, as numpy keeps it
            scatter(a_, x[j], z[j], static_cast<double>(metal[j]), static_cast<double>(ra));
        }
        for (int p = 0; p < 3; p++) {
            float* g = ch(c_next + p);
            for (int i = 0; i < G * G; i++) g[i] = static_cast<float>(np::log1p(acc[static_cast<size_t>(p) * G * G + i]));
        }
        c_next += 3;
    }
    if (commit) {  // (k) our team's finished armed mobile metal at its order target
        for (size_t j = 0; j < n; j++) {
            const Row& r = U[idx[j]];
            if (mine[j] && marmy[j] && built[j] && (T.g[d[j]] + T.a[d[j]]) > 0 && r.v[12] >= 0)
                C.splat(ch(c_next), r.v[12], r.v[13], metal[j]);
        }
        C.log1p_ch(c_next);
        c_next += 1;
    }
    if (lossmem && losses) {  // (l) our side's metal lost where it died, last 60 s and 300 s (serve's own rows)
        for (int w = 0; w < 2; w++) {
            const double s_ = w == 0 ? 60.0 : 300.0;
            float* g = ch(c_next + w);
            for (const Loss& L : *losses) {
                if (!(L.f > static_cast<double>(f) - 300.0 * 30 && L.f <= static_cast<double>(f))) continue;
                if (L.ally != static_cast<double>(ally) || !(L.f > static_cast<double>(f) - s_ * 30)) continue;
                const int64_t cx = clampi(static_cast<int64_t>(L.x / mapx1 * G), 0, G - 1);
                const int64_t cz = clampi(static_cast<int64_t>(L.z / mapz1 * G), 0, G - 1);
                g[cz * G + cx] += static_cast<float>(L.metal);
            }
            C.log1p_ch(c_next + w);
        }
        c_next += 2;
    }

    // tasks.forces_at: live tasks first, the rest grouped by where they stand
    out.force.assign(nt, -1);
    {
        std::vector<int64_t> ids;
        for (size_t j = 0; j < nt; j++)
            if (task[j] >= 0) {
                auto p = std::find(ids.begin(), ids.end(), task[j]);
                if (p == ids.end()) {
                    out.force[j] = static_cast<int64_t>(ids.size());
                    ids.push_back(task[j]);
                } else {
                    out.force[j] = p - ids.begin();
                }
            }
        struct Cent {
            double x, z;
            int64_t n;
        };
        std::vector<Cent> cent;
        std::vector<std::vector<size_t>> groups;
        for (size_t j = 0; j < nt; j++) {
            if (task[j] >= 0) continue;
            double px = out.ux[j], pz = out.uz[j];
            bool placed = false;
            for (size_t g = 0; g < cent.size(); g++) {
                double a = cent[g].x - px, b = cent[g].z - pz;
                if (a * a + b * b <= 600.0 * 600.0) {
                    groups[g].push_back(j);
                    double nn = static_cast<double>(cent[g].n);
                    cent[g] = {(cent[g].x * nn + px) / (nn + 1), (cent[g].z * nn + pz) / (nn + 1), cent[g].n + 1};
                    placed = true;
                    break;
                }
            }
            if (!placed) {
                groups.push_back({j});
                cent.push_back({px, pz, 1});
            }
        }
        const int64_t nids = static_cast<int64_t>(ids.size());
        for (size_t g = 0; g < groups.size(); g++)
            for (size_t j : groups[g]) out.force[j] = nids + static_cast<int64_t>(g);
    }
}

}  // namespace armynet
