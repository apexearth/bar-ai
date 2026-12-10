// serve.py's main loop, the G2 path (server.h). Float order and dtypes follow numpy's: float32 where serve's values
// are float32 (a Python float meeting a float32 becomes float32), its pairwise sums, the C library's math.
#pragma fp_contract(off)
#include "server.h"

#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <fstream>
#include <limits>
#include <map>
#include <sstream>

#include "npmath.h"

namespace armynet {

namespace {

constexpr double LINE_GAP = 64.0, GROUP_R = 600.0, CLUSTER_FLOOR = 2000.0, CLUSTER_R = 800.0, RANGE_FRAC = 0.95;
constexpr double PI = 3.141592653589793;
constexpr int ARC_ROWS = 3;
const int KIND_CMD[6] = {0, 10, 16, 20, 16, 15};

double pymod(double a, double b) {
    double m = std::fmod(a, b);
    if (m != 0) {
        if ((b < 0) != (m < 0)) m += b;
    } else {
        m = std::copysign(0.0, b);
    }
    return m;
}

double pymax(double a, double b) { return b > a ? b : a; }
double pymin(double a, double b) { return b < a ? b : a; }

float clipf(float x, float lo, float hi) { return std::min(std::max(x, lo), hi); }

struct Axis {
    double o0 = 0, o1 = 0, ax = 0, az = 0, n2 = 1;
    double operator()(double x, double z) const { return ((x - o0) * ax + (z - o1) * az) / n2; }
};

bool centre(const float* ch, double sx, double sz, double& cx, double& cz) {
    std::vector<float> w(G * G);
    for (int i = 0; i < G * G; i++) w[i] = np::expm1f(clipf(ch[i], 0.0f, 20.0f));
    const float ws = np::sum_f32(w.data(), G * G);
    if (ws <= 0) return false;
    std::vector<double> ax(G * G), az(G * G);
    for (int zz = 0; zz < G; zz++)
        for (int xx = 0; xx < G; xx++) {
            ax[zz * G + xx] = (xx + .5) * static_cast<double>(w[zz * G + xx]);
            az[zz * G + xx] = (zz + .5) * static_cast<double>(w[zz * G + xx]);
        }
    cx = np::sum_f64(ax.data(), G * G) / static_cast<double>(ws) * sx;
    cz = np::sum_f64(az.data(), G * G) / static_cast<double>(ws) * sz;
    return true;
}

Axis base_axis(const float* grid, double sx, double sz, int mapx, int mapz) {
    Axis a;
    double o0, o1, f0, f1;
    if (!centre(grid + 3 * G * G, sx, sz, o0, o1)) o0 = mapx / 2.0, o1 = mapz / 2.0;
    if (!centre(grid + 8 * G * G, sx, sz, f0, f1)) f0 = mapx - o0, f1 = mapz - o1;
    a.o0 = o0, a.o1 = o1, a.ax = f0 - o0, a.az = f1 - o1;
    a.n2 = pymax(a.ax * a.ax + a.az * a.az, 1.0);
    return a;
}

// data.face_dir(point=True): the weighted centre of the enemy the place faces, false on the axis fallback
bool face_point(const float* grid, double x, double z, double sx, double sz, double& px, double& pz) {
    const double reach = 2500.0;
    std::vector<double> wdx, wdz, ws;
    for (int ch : {7, 8, 11}) {
        wdx.clear(), wdz.clear(), ws.clear();
        const float* g = grid + ch * G * G;
        for (int zz = 0; zz < G; zz++)
            for (int xx = 0; xx < G; xx++) {
                const double dx = (xx + .5) * sx - x, dz = (zz + .5) * sz - z;
                const double d2 = dx * dx + dz * dz;
                if (!(d2 < reach * reach && d2 > 1 && g[zz * G + xx] > 0)) continue;
                const double w = static_cast<double>(g[zz * G + xx]) / d2;
                ws.push_back(w), wdx.push_back(w * dx), wdz.push_back(w * dz);
            }
        if (ws.empty()) continue;
        const double vx = np::sum_f64(wdx.data(), wdx.size()), vz = np::sum_f64(wdz.data(), wdz.size());
        const double n = np::pow(vx * vx + vz * vz, 0.5);
        if (n > 0) {
            const double wsum = np::sum_f64(ws.data(), ws.size());
            px = x + vx / wsum, pz = z + vz / wsum;
            return true;
        }
    }
    return false;
}

double cluster_near(const float* grid, double tx, double tz, double reach, double sx, double sz, const Axis& axis) {
    const float* g = grid + 8 * G * G;
    std::vector<float> w(G * G);
    for (int i = 0; i < G * G; i++) w[i] = np::expm1f(clipf(g[i], 0.0f, 20.0f));
    if (np::sum_f32(w.data(), G * G) <= 0) return axis(tx, tz) > 0.8 ? CLUSTER_FLOOR : 0.0;
    std::vector<double> px, pz;
    std::vector<float> wn;
    for (int zz = 0; zz < G; zz++)
        for (int xx = 0; xx < G; xx++)
            if (w[zz * G + xx] > 0) px.push_back((xx + .5) * sx), pz.push_back((zz + .5) * sz), wn.push_back(w[zz * G + xx]);
    double best = 0.0;
    std::vector<float> sel;
    for (size_t i = 0; i < px.size(); i++) {
        const double a = px[i] - tx, b = pz[i] - tz;
        if (!(a * a + b * b <= reach * reach)) continue;
        sel.clear();
        for (size_t q = 0; q < px.size(); q++) {
            const double c = px[q] - px[i], d = pz[q] - pz[i];
            if (c * c + d * d <= CLUSTER_R * CLUSTER_R) sel.push_back(wn[q]);
        }
        best = pymax(best, static_cast<double>(np::sum_f32(sel.data(), sel.size())));
    }
    return best;
}

double sigmoid_d(float x) { return 1.0 / (1.0 + np::exp(-static_cast<double>(x))); }
float sigmoid(float x) { return static_cast<float>(sigmoid_d(x)); }

// netrun.softmax over one row: float64, then float32
void softmax_row(const float* x, int n, float* out) {
    std::vector<double> e(n);
    double mx = x[0];
    for (int i = 1; i < n; i++) mx = std::max(mx, static_cast<double>(x[i]));
    for (int i = 0; i < n; i++) e[i] = np::exp(static_cast<double>(x[i]) - mx);
    const double s = np::sum_f64(e.data(), n);
    for (int i = 0; i < n; i++) out[i] = static_cast<float>(e[i] / s);
}

// ndarray ** python float: numpy's fast paths, else the C library's powf
float pow_gap(float x, double gap) {
    if (gap == 1.0) return x;
    if (gap == 2.0) return x * x;
    if (gap == 0.5) return std::sqrt(x);
    return np::powf(x, static_cast<float>(gap));
}

// serve.stand_ring: the force's cells in the ring 300..2,000 around its standing target, renormalised; standing.renorm's
// disc (or the nearest cell alone) when the ring holds no mass
void stand_ring(const float* p, double sx, double sz, int mapx, int mapz, std::vector<float>& out) {
    const int GG = G * G;
    std::vector<double> d2(GG);
    for (int i = 0; i < GG; i++) {
        const double cx = (i % G + 0.5) / G * mapx, cz = (i / G + 0.5) / G * mapz;
        d2[i] = (cx - sx) * (cx - sx) + (cz - sz) * (cz - sz);
    }
    out.assign(GG, 0.0f);
    for (int i = 0; i < GG; i++)
        if (d2[i] > 300.0 * 300.0 && d2[i] <= 2000.0 * 2000.0) out[i] = p[i];
    float t = np::sum_f32(out.data(), GG);
    if (t > 0) {
        for (auto& v : out) v = v / t;
        return;
    }
    std::vector<uint8_t> in(GG, 0);
    bool any = false;
    for (int i = 0; i < GG; i++) in[i] = d2[i] <= 2000.0 * 2000.0, any |= in[i] != 0;
    if (!any) in[std::min_element(d2.begin(), d2.end()) - d2.begin()] = 1;
    for (int i = 0; i < GG; i++) out[i] = in[i] ? p[i] : 0.0f;
    t = np::sum_f32(out.data(), GG);
    int64_t k = 0;
    for (auto v : in) k += v;
    for (int i = 0; i < GG; i++) out[i] = t > 0 ? out[i] / t : static_cast<float>(in[i] / static_cast<double>(k));
}

template <class T> int64_t argmax(const T* a, int64_t n) {
    int64_t b = 0;
    for (int64_t i = 1; i < n; i++)
        if (a[i] > a[b]) b = i;
    return b;
}

struct Slot {
    int64_t j;
    double x, z;
};

struct Ctx {
    const float* grid;
    double sx, sz;
    Axis axis;
    const std::vector<double>* cell_fwd;
    const std::vector<float>* ux;
    const std::vector<float>* uz;
    const std::vector<double>* rng_of;
    Rng* rng;
    bool arc;
};

float mean_at(const std::vector<float>& v, const std::vector<int64_t>& idx) {
    std::vector<float> t(idx.size());
    for (size_t i = 0; i < idx.size(); i++) t[i] = v[idx[i]];
    return np::mean_f32(t.data(), t.size());
}

constexpr double RS_RESEND_S = 5.0;  // serve.RS_RESEND_S
constexpr int HYB_HOLD = 90;  // serve.HYB_HOLD: frames a released unit stays the AI's
constexpr double RS_PAD = 50.0, RS_SEND_S = 1.0, RS_TOL = 16.0, RS_HULL = 80.0;
constexpr double RS_MARGIN_S = 2.0;  // serve.RS_MARGIN_S
constexpr int RS_TURNS[16] = {0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6, 7, -7, 8};

// serve.range_stop (design (m)): a threat's real reach on the unit is its range + the unit's hull + RS_SEND_S of its
// walk. The first known threat the unit outranges (own > real reach) whose real reach + RS_PAD the straight path
// enters, threats whose reach holds the start passed over; the unit stops on the path at min(real reach + RS_PAD, own)
// from it, where it stands if already that close, at the reach's edge if the path never comes that close. Status 0
// nothing on the path, 1 stopped short, 2 only reaches that outrange it entered, 3 start inside the reach of one it
// outranges, nothing after
int range_stop(double ux, double uz, double& tx, double& tz, double own, double hull, const std::vector<double>& cx,
               const std::vector<double>& cz, const std::vector<double>& cr, const std::vector<double>& cv) {
    const double dx = tx - ux, dz = tz - uz, a = dx * dx + dz * dz;
    double best = std::numeric_limits<double>::infinity();
    int64_t bi = -1;
    bool inside_any = false, outranged_any = false;
    for (size_t i = 0; i < cx.size(); i++) {
        const double rr = cr[i] + hull + cv[i] * RS_SEND_S;
        const double ox = ux - cx[i], oz = uz - cz[i], reach = rr + RS_PAD;
        const double b = 2.0 * (dx * ox + dz * oz), c = ox * ox + oz * oz - reach * reach;
        const bool outr = own > rr + cv[i] * RS_MARGIN_S + RS_PAD;  // threats that outrange the unit are passed over
        if (c <= 0.0) {
            inside_any |= outr;
            continue;
        }
        const double disc = b * b - 4.0 * a * c;
        if (!(a > 1.0) || disc < 0.0) continue;
        const double t1 = (-b - std::sqrt(disc)) / (2.0 * a);
        if (!(t1 >= 0.0 && t1 <= 1.0)) continue;
        if (!outr) {
            outranged_any = true;
            continue;
        }
        if (t1 < best) best = t1, bi = static_cast<int64_t>(i);
    }
    if (bi < 0) return outranged_any ? 2 : inside_any ? 3 : 0;
    const double s = std::min(cr[bi] + hull + cv[bi] * RS_SEND_S + RS_PAD, own);
    const double ox = ux - cx[bi], oz = uz - cz[bi];
    const double b = 2.0 * (dx * ox + dz * oz), c = ox * ox + oz * oz - s * s, d = b * b - 4.0 * a * c;
    double t = c <= 0.0 ? 0.0 : d >= 0.0 ? (-b - std::sqrt(d)) / (2.0 * a) : best;
    t = std::min(std::max(t, 0.0), 1.0);
    if (t >= 1.0) return 0;
    tx = ux + t * dx, tz = uz + t * dz;
    return 1;
}

// serve.range_place (design (m), the rule owns the units it places): see serve.py. Status 0 nothing, 5 in reach of one
// it outranges that is as fast, 7 placed at (px, pz), 8 released; into: no clear bearing, straight away
int range_place(double ux, double uz, double own, double own_v, double hull, bool owned, double tx, double tz,
                const std::vector<double>& cx, const std::vector<double>& cz, const std::vector<double>& cr,
                const std::vector<double>& cv, double& px, double& pz, bool& into) {
    into = false;
    const size_t m = cx.size();
    if (m == 0) return owned ? 8 : 0;
    std::vector<double> rr(m), d(m), ox(m), oz(m);
    std::vector<uint8_t> qual(m);
    bool any_q = false, any_slow = false;
    double best = std::numeric_limits<double>::infinity();
    size_t bi = 0;
    for (size_t i = 0; i < m; i++) {
        rr[i] = cr[i] + hull + cv[i] * RS_SEND_S;
        ox[i] = ux - cx[i], oz[i] = uz - cz[i];
        d[i] = np::hypot(ox[i], oz[i]);
        qual[i] = own > rr[i] + cv[i] * RS_MARGIN_S + RS_PAD;
        const bool fast = own_v > cv[i] || cv[i] <= 0.0;
        if (qual[i] && fast && d[i] <= rr[i] + (owned ? 2.0 * RS_PAD : RS_PAD)) {
            any_q = true;
            if (d[i] - rr[i] < best) best = d[i] - rr[i], bi = i;
        }
        if (qual[i] && !fast && d[i] <= rr[i] + RS_PAD) any_slow = true;
    }
    if (!any_q) return owned ? 8 : any_slow ? 5 : 0;
    const double stand = std::min(rr[bi] + RS_PAD, own), di = d[bi];
    if (std::isfinite(tx) && !owned) {  // Fable 12-06: an owned unit's model order is dropped
        const double sx = tx - ux, sz = tz - uz, a = sx * sx + sz * sz;
        const double t = a > 1.0 ? std::min(std::max(-(ox[bi] * sx + oz[bi] * sz) / a, 0.0), 1.0) : 0.0;
        const bool clear = np::hypot(ox[bi] + t * sx, oz[bi] + t * sz) >= std::min(stand, di) - RS_TOL &&
                           np::hypot(tx - cx[bi], tz - cz[bi]) >= stand - RS_TOL;
        if (clear) return owned ? 8 : 0;
    }
    const double base = di > 1.0 ? np::atan2(oz[bi], ox[bi]) : 0.0;
    for (int k : RS_TURNS) {
        const double ang = base + k * (PI / 8.0);
        const double qx = cx[bi] + stand * np::cos(ang), qz = cz[bi] + stand * np::sin(ang);
        bool ok = true;
        for (size_t i = 0; i < m && ok; i++)
            if (i != bi && !(np::hypot(qx - cx[i], qz - cz[i]) > rr[i] + (qual[i] ? 0.0 : RS_PAD))) ok = false;
        if (ok) {
            px = qx, pz = qz;
            return 7;
        }
    }
    into = true;  // no point outside every other reach: one outside the reaches that outrange it, else let go
    for (int k : RS_TURNS) {
        const double ang = base + k * (PI / 8.0);
        const double qx = cx[bi] + stand * np::cos(ang), qz = cz[bi] + stand * np::sin(ang);
        bool ok = true;
        for (size_t i = 0; i < m && ok; i++)
            if (!qual[i] && !(np::hypot(qx - cx[i], qz - cz[i]) > rr[i] + RS_PAD)) ok = false;
        if (ok) {
            px = qx, pz = qz;
            return 7;
        }
    }
    return owned ? 8 : 0;
}

std::vector<Slot> arc_slots(const Ctx& c, const std::vector<int64_t>& members, double tx, double tz, double px, double pz,
                            double length, const std::vector<double>& rngs, const std::vector<uint8_t>& armed) {
    const size_t n = members.size();
    const double r0 = np::hypot(tx - px, tz - pz);
    const double th0 = np::atan2(tz - pz, tx - px);
    std::vector<double> depth(n, 0.0);
    bool any = false;
    for (auto a : armed) any |= a != 0;
    if (any) {
        double amin = 0;
        bool first = true;
        for (size_t i = 0; i < n; i++)
            if (armed[i] && (first || rngs[i] < amin)) amin = rngs[i], first = false;
        for (size_t i = 0; i < n; i++) depth[i] = armed[i] ? rngs[i] - amin : 0.0;
        for (size_t i = 0; i < n; i++)
            if (armed[i]) depth[i] = std::max(std::min(r0 + depth[i], RANGE_FRAC * rngs[i]) - r0, 0.0);
        double dmax = 0;
        first = true;
        for (size_t i = 0; i < n; i++)
            if (armed[i] && (first || depth[i] > dmax)) dmax = depth[i], first = false;
        for (size_t i = 0; i < n; i++)
            if (!armed[i]) depth[i] = dmax + LINE_GAP;
    }
    std::vector<size_t> order(n);
    for (size_t i = 0; i < n; i++) order[i] = i;
    std::stable_sort(order.begin(), order.end(), [&](size_t a, size_t b) { return depth[a] < depth[b]; });
    std::vector<int64_t> keys;
    for (size_t i = 0; i < n; i++) keys.push_back(static_cast<int64_t>(np::rint(depth[i] / LINE_GAP)));
    std::sort(keys.begin(), keys.end());
    const int distinct = static_cast<int>(std::unique(keys.begin(), keys.end()) - keys.begin());
    const int nrow = std::min(ARC_ROWS, distinct);
    const int per = static_cast<int>(std::ceil(static_cast<double>(n) / std::max(nrow, 1)));
    std::vector<std::vector<std::pair<int64_t, double>>> rows;
    for (size_t qi = 0; qi < n; qi++) {
        const size_t r = qi / per;
        if (rows.size() <= r) rows.resize(r + 1);
        rows[r].push_back({members[order[qi]], depth[order[qi]]});
    }
    size_t widest = 0;
    for (auto& r : rows) widest = std::max(widest, r.size());
    const double gap = pymax(length / std::max(static_cast<int64_t>(widest) - 1, int64_t(1)), 40.0);
    std::vector<Slot> out;
    double prev_rad = 0;
    const float pxf = static_cast<float>(px), pzf = static_cast<float>(pz);
    for (auto& jd : rows) {
        double dmin = jd[0].second;
        for (auto& p : jd) dmin = pymin(dmin, p.second);
        double rad = r0 + dmin;
        if (!out.empty()) rad = pymax(rad, prev_rad + LINE_GAP);
        prev_rad = rad;
        std::vector<std::pair<int64_t, double>> js;
        for (auto& p : jd) {
            const int64_t j = p.first;
            const float a = np::atan2f((*c.uz)[j] - pzf, (*c.ux)[j] - pxf);
            js.push_back({j, pymod(static_cast<double>(a) - th0 + PI, 2 * PI) - PI});
        }
        std::stable_sort(js.begin(), js.end(), [](const auto& a, const auto& b) { return a.second < b.second; });
        const int64_t m = static_cast<int64_t>(js.size());
        const double dphi = pymin(gap / rad, PI / std::max(m - 1, int64_t(1)));
        for (int64_t i = 0; i < m; i++) {
            const double phi = th0 + (i - (m - 1) / 2.0) * dphi;
            out.push_back({js[i].first, px + rad * np::cos(phi), pz + rad * np::sin(phi)});
        }
    }
    return out;
}

// the shape of the last click learned_force_order made (the reason log, --commit's shape memory): 0 point, 1 arc, 2 line
static int g_last_shape = 0;

// --stand: the standing order's shape an adjust keeps (serve.held_shape)
constexpr double HELD_POINT_R = 16.0;  // serve.HELD_POINT_R
struct Held {
    bool spread = false;
    double lx = 1, lz = 0, length = 0;
};

// --commit: a re-click keeps the last region and point-or-spread while the region's best cell is within d of the last target
struct KeepShape {
    int region = -1, spread = 0;
    double tx = 0, tz = 0, d = 0;
};

// serve.learned_force_order with dirfirst, no commit, the model's kind
bool learned_force_order(const Ctx& c, const std::vector<int64_t>& members, double pf, const float* kind_p,
                         const float* cell_p, double spread_p, const float* shape, int& k, int64_t& cell,
                         std::vector<Slot>& slots, const KeepShape* keep, int& region_out, const Held* held = nullptr) {
    Rng& rng = *c.rng;
    if (rng.random() >= pf) return false;
    k = static_cast<int>(argmax(kind_p, 6));
    const double cx = mean_at(*c.ux, members), cz = mean_at(*c.uz, members);
    const double fu = c.axis(cx, cz);
    std::vector<float> reg[3];
    std::vector<uint8_t> which(G * G);
    for (int q = 0; q < G * G; q++) {
        const double cf = (*c.cell_fwd)[q];
        const int r = cf < fu - 0.1 ? 0 : (cf > fu + 0.1 ? 1 : 2);
        which[q] = static_cast<uint8_t>(r);
        reg[r].push_back(cell_p[q]);
    }
    float mass[3];
    for (int r = 0; r < 3; r++) mass[r] = np::sum_f32(reg[r].data(), reg[r].size());
    const float tot = np::sum_f32(mass, 3);
    if (tot <= 0) return false;
    float cum[3];
    cum[0] = mass[0] / tot;
    cum[1] = cum[0] + mass[1] / tot;
    cum[2] = cum[1] + mass[2] / tot;
    auto best_in = [&](int pk) {
        int64_t bq = 0;
        float bv = which[0] == pk ? cell_p[0] : -1.0f;
        for (int q = 1; q < G * G; q++) {
            const float v = which[q] == pk ? cell_p[q] : -1.0f;
            if (v > bv) bv = v, bq = q;
        }
        return bq;
    };
    int pick = -1;
    int64_t best = 0;
    bool keep_shape = false;
    if (keep != nullptr && keep->region >= 0 && mass[keep->region] > 0) {
        best = best_in(keep->region);
        const double kx = (best % G + 0.5) * c.sx, kz = (best / G + 0.5) * c.sz;
        if (np::hypot(kx - keep->tx, kz - keep->tz) <= keep->d) pick = keep->region, keep_shape = true;
    }
    if (!keep_shape) {
        const float rf = static_cast<float>(rng.random());
        pick = std::min((rf > cum[0]) + (rf > cum[1]) + (rf > cum[2]), 2);
        best = best_in(pick);
    }
    region_out = pick;
    cell = best;
    const double tx = (best % G + 0.5) * c.sx, tz = (best / G + 0.5) * c.sz;
    slots.clear();
    g_last_shape = 0;
    auto point = [&]() {
        for (auto j : members) slots.push_back({j, tx, tz});
        return true;
    };
    if (k == 0 || k == 3 || members.size() == 1) return point();
    if (held != nullptr ? !held->spread : keep_shape ? keep->spread == 0 : rng.random() >= spread_p) return point();
    const double h = 64.0;
    double ex = c.axis(tx + h, tz) - c.axis(tx - h, tz), ez = c.axis(tx, tz + h) - c.axis(tx, tz - h);
    const double n = np::pow(ex * ex + ez * ez, 0.5);
    if (n <= 0) return point();
    ex = ex / n, ez = ez / n;
    const double ang = 0.5 * static_cast<double>(np::atan2f(shape[2], shape[1]));
    const double ca = np::cos(ang), sa = np::sin(ang);
    double lx = ex * ca - ez * sa, lz = ex * sa + ez * ca;
    double length = static_cast<double>(np::expm1f(clipf(shape[0], 0.0f, 1.2f) * 7.0f));
    if (held != nullptr) lx = held->lx, lz = held->lz, length = held->length;
    std::vector<double> rngs(members.size());
    std::vector<uint8_t> armed(members.size());
    for (size_t i = 0; i < members.size(); i++) rngs[i] = (*c.rng_of)[members[i]], armed[i] = rngs[i] > 0;
    if (c.arc) {
        double px, pz;
        if (face_point(c.grid, tx, tz, c.sx, c.sz, px, pz) && np::hypot(tx - px, tz - pz) > 100) {
            slots = arc_slots(c, members, tx, tz, px, pz, length, rngs, armed);
            g_last_shape = 1;
            return true;
        }
    }
    g_last_shape = 2;
    const size_t widest = members.size();
    const double gap = pymax(length / std::max(static_cast<int64_t>(widest) - 1, int64_t(1)), 24.0);
    std::vector<std::pair<int64_t, float>> js;
    const float cxf = static_cast<float>(cx), czf = static_cast<float>(cz), lxf = static_cast<float>(lx),
                lzf = static_cast<float>(lz);
    for (auto j : members) {
        const float a = ((*c.ux)[j] - cxf) * lxf, b = ((*c.uz)[j] - czf) * lzf;
        js.push_back({j, a + b});
    }
    std::stable_sort(js.begin(), js.end(), [](const auto& a, const auto& b) { return a.second < b.second; });
    const int64_t m = static_cast<int64_t>(js.size());
    const int r = 0;
    for (int64_t i = 0; i < m; i++) {
        const double s = (i - (m - 1) / 2.0) * gap;
        slots.push_back({js[i].first, tx - ex * r * LINE_GAP + lx * s, tz - ez * r * LINE_GAP + lz * s});
    }
    return true;
}

// the clusters of one moment's orders by target (tasks.cluster_targets); rows hold their x, z at xi, zi
template <class R> std::vector<std::vector<R>> cluster_targets(const std::vector<R>& rows, double R::*xm, double R::*zm) {
    std::vector<std::vector<R>> groups;
    struct C {
        double x, z;
        int64_t n;
    };
    std::vector<C> cent;
    for (auto& r : rows) {
        const double x = r.*xm, z = r.*zm;
        bool put = false;
        for (size_t k = 0; k < cent.size(); k++) {
            const double a = cent[k].x - x, b = cent[k].z - z;
            if (a * a + b * b <= GROUP_R * GROUP_R) {
                groups[k].push_back(r);
                const int64_t n = cent[k].n;
                cent[k] = {(cent[k].x * n + x) / (n + 1), (cent[k].z * n + z) / (n + 1), n + 1};
                put = true;
                break;
            }
        }
        if (!put) groups.push_back({r}), cent.push_back({x, z, 1});
    }
    return groups;
}

struct Issued {
    int64_t uid;
    int k;
    double x, z;
    float ux, uz;
};

void fmt_round(std::string& out, const char* pre, double v) {
    char b[64];
    std::snprintf(b, sizeof b, "%s%.0f", pre, np::rint(v));
    out += b;
}

}  // namespace

// ---- random sources

static uint64_t splitmix(uint64_t& x) {
    uint64_t z = (x += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
}

OwnRng::OwnRng(uint64_t seed) {
    for (auto& v : s) v = splitmix(seed);
}

uint64_t OwnRng::next() {
    auto rotl = [](uint64_t x, int k) { return (x << k) | (x >> (64 - k)); };
    const uint64_t r = rotl(s[1] * 5, 7) * 9, t = s[1] << 17;
    s[2] ^= s[0], s[3] ^= s[1], s[1] ^= s[2], s[0] ^= s[3], s[2] ^= t, s[3] = rotl(s[3], 45);
    return r;
}

double OwnRng::random() { return static_cast<double>(next() >> 11) * (1.0 / 9007199254740992.0); }

void OwnRng::random_n(int64_t n, std::vector<double>& out) {
    out.resize(n);
    for (auto& v : out) v = random();
}

double OwnRng::normal(double mu, double sd) {
    if (have_spare) {
        have_spare = false;
        return mu + sd * spare;
    }
    double u, v, q;
    do {
        u = 2 * random() - 1, v = 2 * random() - 1, q = u * u + v * v;
    } while (q >= 1 || q == 0);
    const double f = std::sqrt(-2 * std::log(q) / q);
    spare = v * f, have_spare = true;
    return mu + sd * u * f;
}

// ---- the task tracker (tasks.Tracker)

std::vector<int64_t> pyset_order(const std::vector<int64_t>& items) {
    static constexpr int LINEAR_PROBES = 9, PERTURB_SHIFT = 5;
    size_t mask = 7, fill = 0, used = 0;
    std::vector<int64_t> table(8, -1);
    auto insert_clean = [](std::vector<int64_t>& tb, size_t mk, int64_t key) {
        uint64_t perturb = static_cast<uint64_t>(key);
        size_t i = static_cast<size_t>(key) & mk;
        while (true) {
            if (tb[i] < 0) return void(tb[i] = key);
            if (i + LINEAR_PROBES <= mk)
                for (int j = 1; j <= LINEAR_PROBES; j++)
                    if (tb[i + j] < 0) return void(tb[i + j] = key);
            perturb >>= PERTURB_SHIFT;
            i = (i * 5 + 1 + perturb) & mk;
        }
    };
    for (int64_t key : items) {
        uint64_t perturb = static_cast<uint64_t>(key);
        size_t i = static_cast<size_t>(key) & mask;
        bool found = false;
        while (!found) {
            int probes = i + LINEAR_PROBES <= mask ? LINEAR_PROBES : 0;
            size_t e = i;
            while (true) {
                if (table[e] < 0) {
                    table[e] = key, fill++, used++, found = true;
                    if (!(fill * 5 < mask * 3)) {
                        const size_t minused = used > 50000 ? used * 2 : used * 4;
                        size_t size = 8;
                        while (size <= minused) size <<= 1;
                        std::vector<int64_t> old;
                        old.swap(table);
                        mask = size - 1;
                        table.assign(size, -1);
                        for (auto k : old)
                            if (k >= 0) insert_clean(table, mask, k);
                        fill = used;
                    }
                    break;
                }
                if (table[e] == key) {
                    found = true;
                    break;
                }
                e++;
                if (probes == 0) break;
                probes--;
            }
            if (!found) {
                perturb >>= PERTURB_SHIFT;
                i = (i * 5 + 1 + perturb) & mask;
            }
        }
    }
    std::vector<int64_t> out;
    for (auto k : table)
        if (k >= 0) out.push_back(k);
    return out;
}

int64_t Tracker::group(int64_t frame, int64_t team, const std::vector<int64_t>& units_in, double x, double z) {
    for (auto it = tasks.begin(); it != tasks.end();) {
        auto& t = it->second;
        for (auto u = t.units.begin(); u != t.units.end();) {
            auto lo = last_order.find(*u);
            const double lf = lo == last_order.end() ? -1e9 : static_cast<double>(lo->second);
            if (frame - lf <= QUIET_F) {
                ++u;
                continue;
            }
            auto to = task_of.find(*u);
            if (to != task_of.end() && to->second == it->first) task_of.erase(to);
            u = t.units.erase(u);
        }
        it = t.units.empty() ? tasks.erase(it) : std::next(it);
    }
    const std::vector<int64_t> units = pyset_order(units_in);
    std::vector<std::pair<int64_t, int64_t>> counts;  // in first-seen order, as collections.Counter keeps them
    for (auto u : units) {
        auto to = task_of.find(u);
        if (to == task_of.end()) continue;
        auto c = std::find_if(counts.begin(), counts.end(), [&](const auto& p) { return p.first == to->second; });
        if (c == counts.end()) counts.push_back({to->second, 1});
        else c->second++;
    }
    int64_t tid = -1;
    if (!counts.empty()) {
        auto best = counts[0];
        for (auto& p : counts)
            if (p.second > best.second) best = p;
        if (best.second * 2 >= static_cast<int64_t>(units.size()) && tasks.at(best.first).team == team) tid = best.first;
    }
    if (tid < 0) {
        tid = next_id++;
        tasks[tid] = Task{team, {}};
        TaskStart s;
        s.v[0] = static_cast<double>(tid), s.v[1] = static_cast<double>(team), s.v[2] = static_cast<double>(frame);
        s.v[3] = x, s.v[4] = z;
        starts.push_back(s);
    }
    for (auto u : units) {
        auto to = task_of.find(u);
        if (to != task_of.end() && to->second != tid) {
            auto ot = tasks.find(to->second);
            if (ot != tasks.end()) ot->second.units.erase(u);
        }
        task_of[u] = tid;
        last_order[u] = frame;
    }
    for (auto u : units) tasks[tid].units.insert(u);
    return tid;
}

// ---- the server

int Server::cls_of(int64_t d) const {
    return d >= 0 && d < static_cast<int64_t>(has_def.size()) && has_def[d] ? static_cast<int>(T.cls[d]) : 7;
}

double Server::range_of(int64_t d) const {
    return d >= 0 && d < static_cast<int64_t>(has_def.size()) && has_def[d] ? static_cast<double>(T.range[d]) : 0.0;
}

bool Server::init(const std::string& static_path, const std::string& model_dir,
                  const ServeOptions& o, std::string& err) {
    opt = o;
    if (!table.from_static(static_path, err)) return false;
    if (!read_static(static_path, table, s, err)) return false;
    build_tables(s, T);
    if (!net.load(model_dir, o.threads, err)) return false;
    if (!o.stand.empty() && !net.load_stand(o.stand, err)) return false;
    {
        std::ifstream f(model_dir + "/meta.json");
        std::stringstream ss;
        ss << f.rdbuf();
        const std::string m = ss.str();
        const auto p = m.find("\"has_member\"");
        has_member = p == std::string::npos || m.find("true", p) < m.find("false", p);
    }
    has_def.assign(T.nd, 0);
    for (auto& r : s.defs) has_def[static_cast<int64_t>(r[0])] = 1;
    if (s.has_keep)  // the bridge's rule; a gadget's static file has no K line and keeps --keep's names
        keep_ids.insert(s.keep_defs.begin(), s.keep_defs.end());
    else
        for (size_t i = 0; i < s.defs.size(); i++)
            for (auto& k : o.keep)
                if (!k.empty() && s.names[i] == k) keep_ids.insert(static_cast<int64_t>(s.defs[i][0]));
    keep_ids.insert(s.extra_keep.begin(), s.extra_keep.end());
    B.s = &s;
    B.t = &T;
    B.absent_on = o.absent;
    B.bal = o.bal, B.commit = o.commit_plane, B.lossmem = o.lossmem, B.losses = &loss_log;
    if (!o.zone.empty()) {
        std::string zerr;
        if (!zone_init(zerr)) {
            std::printf("zone: off, %s\n", zerr.c_str());
            opt.zone.clear();
        }
    }
    return true;
}

bool Server::decide(const State& st, Rng& rng, std::string& out, std::string& err) {
    using clk = std::chrono::steady_clock;
    const auto t_start = clk::now();
    double model_s = 0;
    auto run = [&](const char* g, const std::vector<Tensor>& in, std::vector<Tensor>& o) {
        const auto t0 = clk::now();
        const bool ok = net.run(g, in, o, err);
        model_s += std::chrono::duration<double>(clk::now() - t0).count();
        return ok;
    };
    const int64_t frame = st.frame;
    const double gap = last < 0 ? 1.0 : std::min(std::max((frame - last) / static_cast<double>(STEP), 1.0), 90.0);
    last = frame;
    const auto t_push = clk::now();
    H.absent_step = opt.absent_grid ? 300 : 30;
    H.push(st, T, static_cast<int>(s.allies.size()), s.allies, opt.absent);
    if (opt.lossmem) track_losses(st);
    const auto t_units = clk::now();
    const Rows units = H.units(frame, T);
    const std::vector<Hit> hits = H.hits();
    const auto t_units_end = clk::now();
    ms_push = std::chrono::duration<double>(t_units - t_push).count() * 1000;
    ms_units = std::chrono::duration<double>(t_units_end - t_units).count() * 1000;
    ms_example = 0;
    out = "O " + std::to_string(frame) + "\n";
    struct Fold {  // this decision's orders into past_last on every way out, as order_log keeps them
        Server* sv;
        size_t from;
        ~Fold() {
            for (size_t i = from; i < sv->order_log.size(); i++)
                sv->past_last[static_cast<int64_t>(sv->order_log[i].v[3])] = {sv->order_log[i].v[0],
                                                                              static_cast<int64_t>(sv->order_log[i].v[10])};
        }
    } fold_orders{this, order_log.size()};
    const double sx = s.mapx / static_cast<double>(G), sz = s.mapz / static_cast<double>(G);
    if (st.has_air && !s.holders.empty() && !s.air_defs.empty()) {  // chat air switch: aircraft leave or rejoin the keep list
        const int want = st.air_model.count(s.holders[0].second) ? 1 : 0;
        if (want != air_model_now) {
            for (int64_t d : s.air_defs) {
                if (want) keep_ids.erase(d);
                else keep_ids.insert(d);
            }
            if (air_model_now >= 0 || want)
                std::printf("air: t=%d aircraft %s at f=%lld\n", s.holders[0].second, want ? "to the model" : "kept (rules)",
                            static_cast<long long>(frame));
            air_model_now = want;
        }
    }
    if (!opt.zone.empty()) zone_pre(st, frame);
    bool first_holder = true;
    std::vector<int64_t> cap_over;  // own units past the token cap, every holder: "C <id> ..." before E
    for (auto& hs : s.holders) {
        const int holder = hs.first;
        Rows u = units;
        for (auto& r : u)
            if (r.v[3] == static_cast<float>(hs.second)) r.v[3] = static_cast<float>(holder);
        Inputs in;
        const auto t_ex = clk::now();
        B.example(u, hits, H.absent, past_last, tracker.starts, holder, frame, in);
        ms_example += std::chrono::duration<double>(clk::now() - t_ex).count() * 1000;
        if (debug && first_holder) last_units = u, last_past = order_log, last_starts = tracker.starts;
        const int n = in.n;
        cap_over.insert(cap_over.end(), in.over.begin(), in.over.end());
        if (!n) continue;
        rng.unused_random(n);
        rng.unused_integers(n);
        std::unordered_map<int64_t, int64_t> def_of;
        for (auto& r : u)
            if (static_cast<int64_t>(r.v[0]) == frame) def_of[static_cast<int64_t>(r.v[1])] = static_cast<int64_t>(r.v[2]);
        auto dof = [&](int64_t uid) {
            auto it = def_of.find(uid);
            return it == def_of.end() ? int64_t(-1) : it->second;
        };
        std::vector<uint8_t> kept(n), act(n, 0), held_j(n, 0), in_contact(n, 0);
        std::vector<const char*> why(n, "");  // the reason log only: what gave each unit its order
        std::vector<double> why_p(n, 0);
        std::vector<int> why_s(n, 0);
        std::vector<int> kind(n, 0);
        std::vector<double> X(n, 0), Z(n, 0), rng_of(n);
        std::vector<float> ux(n), uz(n);
        for (int j = 0; j < n; j++) {
            const int64_t d = dof(in.uid[j]);
            kept[j] = keep_ids.count(d) ? 1 : 0;
            rng_of[j] = range_of(d);
            ux[j] = in.tok[j * TOKEN_F + 10] * static_cast<float>(s.mapx);
            uz[j] = in.tok[j * TOKEN_F + 11] * static_cast<float>(s.mapz);
        }
        const Axis axis = base_axis(in.grid.data(), sx, sz, s.mapx, s.mapz);
        std::vector<double> cell_fwd(G * G);
        for (int cz = 0; cz < G; cz++)
            for (int cx = 0; cx < G; cx++) cell_fwd[cz * G + cx] = axis((cx + .5) * sx, (cz + .5) * sz);
        // the main graph
        const int64_t nt = std::max(1, n), ne = std::max(1, in.ne);
        std::vector<Tensor> tin(6);
        tin[0] = {"grid", 1, {1, in.ch, G, G}, {}};
        tin[0].data.assign(reinterpret_cast<uint8_t*>(in.grid.data()), reinterpret_cast<uint8_t*>(in.grid.data() + in.grid.size()));
        const int ns = std::min(SCAL, net.n_scal);
        tin[1] = {"scal", 1, {1, ns}, {}};
        tin[1].data.assign(reinterpret_cast<uint8_t*>(in.scal.data()), reinterpret_cast<uint8_t*>(in.scal.data() + ns));
        tin[2] = {"tok", 1, {1, nt, TOKEN_F}, std::vector<uint8_t>(nt * TOKEN_F * 4, 0)};
        std::memcpy(tin[2].data.data(), in.tok.data(), in.tok.size() * 4);
        tin[3] = {"mask", 9, {1, nt}, std::vector<uint8_t>(nt, 0)};
        for (int i = 0; i < n; i++) tin[3].data[i] = 1;
        tin[4] = {"etok", 1, {1, ne, E_TOKEN_F}, std::vector<uint8_t>(ne * E_TOKEN_F * 4, 0)};
        if (!in.etok.empty()) std::memcpy(tin[4].data.data(), in.etok.data(), in.etok.size() * 4);
        tin[5] = {"emask", 9, {1, ne}, std::vector<uint8_t>(ne, 0)};
        for (int i = 0; i < in.ne; i++) tin[5].data[i] = 1;
        std::vector<Tensor> mo;
        if (!run("main", tin, mo)) return false;
        auto find = [](std::vector<Tensor>& v, const char* k) -> Tensor* {
            for (auto& t : v)
                if (t.name == k) return &t;
            return nullptr;
        };
        Tensor *h = find(mo, "h"), *u64 = find(mo, "u64");
        if (!h || !u64) return err = "main graph has no h or u64", false;
        rng.unused_random(n);  // the per-unit place draws, unused once forces decide
        // the forces, flyers split off by type
        std::vector<int64_t> fidx(in.force.begin(), in.force.begin() + n);
        {
            std::vector<int64_t> dj(n);
            std::vector<uint8_t> air(n);
            for (int j = 0; j < n; j++) dj[j] = dof(in.uid[j]), air[j] = cls_of(dj[j]) == 4;
            int64_t nxt = 0;
            for (auto f : fidx) nxt = std::max(nxt, f + 1);
            const int64_t nf0 = nxt;
            for (int64_t fk0 = 0; fk0 < nf0; fk0++) {
                std::vector<int64_t> air_defs;
                bool ground = false;
                for (int j = 0; j < n; j++)
                    if (fidx[j] == fk0) {
                        if (air[j]) air_defs.push_back(dj[j]);
                        else ground = true;
                    }
                std::sort(air_defs.begin(), air_defs.end());
                air_defs.erase(std::unique(air_defs.begin(), air_defs.end()), air_defs.end());
                bool first = !ground;
                for (auto d : air_defs) {
                    if (first) {
                        first = false;
                        continue;
                    }
                    for (int j = 0; j < n; j++)
                        if (fidx[j] == fk0 && air[j] && dj[j] == d) fidx[j] = nxt;
                    nxt++;
                }
            }
        }
        int64_t nf = 0;
        for (auto f : fidx) nf = std::max(nf, f + 1);
        std::vector<Tensor> fin(4), fo;
        fin[0] = *h;
        fin[0].name = "h";
        fin[1] = *u64;
        fin[1].name = "u64";
        fin[2] = {"force", 7, {1, n}, std::vector<uint8_t>(n * 8)};
        std::memcpy(fin[2].data.data(), fidx.data(), n * 8);
        fin[3] = {"slots", 1, {1, std::max<int64_t>(nf, 1)}, std::vector<uint8_t>(std::max<int64_t>(nf, 1) * 4, 0)};
        if (!run("forces", fin, fo)) return false;
        Tensor *f_act = find(fo, "act"), *f_kind = find(fo, "kind"), *f_cells = find(fo, "cells"),
               *f_spread = find(fo, "spread"), *f_shape = find(fo, "shape"), *f_member = find(fo, "member"),
               *f_fh = find(fo, "fh");
        if (!f_act || !f_kind || !f_cells || !f_spread || !f_shape || !f_fh) return err = "forces graph outputs", false;
        const int64_t F = f_act->shape[1];
        std::vector<float> pf_all(F), kp_all(F * 6), cp_all(F * G * G), sp_all(F), pm_all;
        for (int64_t f = 0; f < F; f++) {
            const float a = f_act->as<float>()[f] + static_cast<float>(opt.fbias);
            pf_all[f] = 1.0f - pow_gap(1.0f - sigmoid(a), gap);
            softmax_row(f_kind->as<float>() + f * 6, 6, &kp_all[f * 6]);
            softmax_row(f_cells->as<float>() + f * G * G, G * G, &cp_all[f * G * G]);
            sp_all[f] = sigmoid(f_spread->as<float>()[f]);
        }
        const bool use_member = has_member && f_member;
        if (use_member) {
            pm_all.resize(n);
            for (int j = 0; j < n; j++) pm_all[j] = sigmoid(f_member->as<float>()[j]);
        }
        const float* sh_all = f_shape->as<float>();
        // --stand (serve.py, standing.block): per force none / keep / adjust / new, compounded over the gap as the act roll
        std::vector<int> st_cls;
        std::vector<uint8_t> st_has, st_con;
        std::vector<double> st_sx, st_sz;
        std::vector<Held> st_held;
        if (net.has_stand() && F > 0) {
            const bool con_ok = in.contact.size() == static_cast<size_t>(n);
            Tensor ex{"ex", 1, {1, F, 14}, std::vector<uint8_t>(F * 14 * 4, 0)};
            st_has.assign(F, 0), st_con.assign(F, 0), st_sx.assign(F, 0), st_sz.assign(F, 0);
            st_held.assign(F, Held{});
            std::vector<float> mx, mz, tx, tz, dd;
            for (int64_t fk = 0; fk < F; fk++) {
                std::vector<int64_t> mem;
                for (int j = 0; j < n; j++)
                    if (fidx[j] == fk) mem.push_back(j);
                if (mem.empty()) continue;
                float* e = ex.as<float>() + fk * 14;
                int64_t nh = 0, lo = -1;
                bool con = false;
                mx.clear(), mz.clear(), tx.clear(), tz.clear();
                float slot[6] = {0, 0, 0, 0, 0, 0};
                for (auto j : mem) {
                    const float* tk = &in.tok[j * TOKEN_F];
                    mx.push_back(ux[j]), mz.push_back(uz[j]);
                    if (con_ok && in.contact[j]) con = true;
                    auto it = last_order.find(in.uid[j]);
                    if (it != last_order.end()) lo = std::max(lo, it->second);
                    if (tk[21] > 0.5f) {
                        nh++;
                        tx.push_back(ux[j] + tk[22] * 2000.0f), tz.push_back(uz[j] + tk[23] * 2000.0f);
                        for (int q = 0; q < 6; q++) slot[q] += tk[15 + q];
                    }
                }
                const double m = static_cast<double>(mem.size());
                e[0] = static_cast<float>(nh / m);
                e[11] = static_cast<float>(lo >= 0 ? std::min((frame - lo) / 30.0, 120.0) / 60.0 : 2.0);
                e[12] = static_cast<float>(np::log1p(m) / 3);
                e[13] = con ? 1.0f : 0.0f;
                st_con[fk] = con;
                if (!nh) continue;
                const float sx_ = np::mean_f32(tx.data(), nh), sz_ = np::mean_f32(tz.data(), nh);
                e[1] = static_cast<float>((static_cast<double>(sx_) - np::mean_f32(mx.data(), mx.size())) / 2000);
                e[2] = static_cast<float>((static_cast<double>(sz_) - np::mean_f32(mz.data(), mz.size())) / 2000);
                dd.resize(nh);
                for (int64_t q = 0; q < nh; q++) {
                    const float a = tx[q] - sx_, b = tz[q] - sz_;
                    dd[q] = a * a + b * b;
                }
                e[3] = static_cast<float>(static_cast<double>(std::sqrt(np::mean_f32(dd.data(), nh))) / 2000);
                for (int q = 0; q < 6; q++) e[4 + q] = slot[q] / static_cast<float>(nh);
                e[10] = 1.0f;
                st_has[fk] = 1, st_sx[fk] = sx_, st_sz[fk] = sz_;
                std::vector<double> hx(nh), hz(nh), hxx(nh), hzz(nh), hxz(nh);
                for (int64_t q = 0; q < nh; q++) {
                    hx[q] = static_cast<double>(tx[q]) - static_cast<double>(sx_);
                    hz[q] = static_cast<double>(tz[q]) - static_cast<double>(sz_);
                    hxx[q] = hx[q] * hx[q], hzz[q] = hz[q] * hz[q], hxz[q] = hx[q] * hz[q];
                }
                const double sxx = np::mean_f64(hxx.data(), nh), szz = np::mean_f64(hzz.data(), nh),
                             sxz = np::mean_f64(hxz.data(), nh);
                const double ang = 0.5 * np::atan2(2.0 * sxz, sxx - szz);
                Held& hd = st_held[fk];
                hd.lx = np::cos(ang), hd.lz = np::sin(ang);
                double lo_p = 0, hi_p = 0;
                for (int64_t q = 0; q < nh; q++) {
                    const double p = hx[q] * hd.lx + hz[q] * hd.lz;
                    if (q == 0 || p < lo_p) lo_p = p;
                    if (q == 0 || p > hi_p) hi_p = p;
                }
                hd.length = hi_p - lo_p;
                hd.spread = nh >= 2 && std::sqrt(sxx + szz) > HELD_POINT_R;
            }
            std::vector<Tensor> sin(2), sout;
            sin[0] = *f_fh;
            sin[0].name = "fh";
            sin[1] = std::move(ex);
            if (!run("stand", sin, sout)) return false;
            const float* lg = sout[0].as<float>();
            std::unordered_set<int64_t> no_cmd;
            if (opt.no_idle)
                for (auto& r : u)
                    if (static_cast<int64_t>(r.v[0]) == frame && static_cast<int>(r.v[3]) == holder && r.v[11] < 0)
                        no_cmd.insert(static_cast<int64_t>(r.v[1]));
            auto all_idle = [&](int64_t fk) {
                bool any = false;
                for (int j = 0; j < n; j++)
                    if (fidx[j] == fk) {
                        if (!no_cmd.count(in.uid[j])) return false;
                        any = true;
                    }
                return any;
            };
            st_cls.resize(F);
            float q4[4];
            for (int64_t fk = 0; fk < F; fk++) {
                softmax_row(lg + fk * 4, 4, q4);
                const double q0 = q4[0], q1 = q4[1], q2 = q4[2], q3 = q4[3], a = q2 + q3;
                if (rng.random() < 1.0 - np::pow(1.0 - a, gap))
                    st_cls[fk] = rng.random() * a < q2 ? 2 : 3;
                else
                    st_cls[fk] = rng.random() * (q0 + q1) < q0 ? 0 : 1;
                if (opt.no_idle && st_cls[fk] <= 1 && all_idle(fk))
                    st_cls[fk] = st_has[fk] && rng.random() * a < q2 ? 2 : 3, stand_unidled++;
            }
        }
        const int my_ally = T.ally_of.count(holder) ? T.ally_of.at(holder) : -1;
        int kk = 0;
        for (size_t i = 0; i < s.allies.size(); i++)
            if (s.allies[i] == my_ally) {
                kk = static_cast<int>(i);
                break;
            }
        // --commit: a unit holds its last order until expiry (fixed S, or its travel time at its speed between the
        // floor and S), unless it was hit since, its attack target is gone, or a seen enemy is inside its weapon range
        // that was not when the order was given
        std::unordered_map<int64_t, std::pair<float, int64_t>> mine_now;  // uid -> hp, def
        struct Foe {
            float x, z;
            int64_t id;
        };
        std::unordered_map<int64_t, std::vector<Foe>> foes;  // 256-elmo cell -> seen enemies
        auto foes_in_range = [&](int j) {
            std::vector<int64_t> ids;
            auto me = mine_now.find(in.uid[j]);
            const float rg = me == mine_now.end() ? 0.0f : T.range[me->second.second];
            if (rg <= 0) return ids;
            const int64_t c0 = static_cast<int64_t>(ux[j]) >> 8, r0 = static_cast<int64_t>(uz[j]) >> 8;
            const int64_t w = (static_cast<int64_t>(rg) >> 8) + 1;
            for (int64_t cx = c0 - w; cx <= c0 + w; cx++)
                for (int64_t cz = r0 - w; cz <= r0 + w; cz++) {
                    auto f = foes.find(cx * 100003 + cz);
                    if (f == foes.end()) continue;
                    for (auto& p : f->second)
                        if (np::hypotf(p.x - ux[j], p.z - uz[j]) <= rg) ids.push_back(p.id);
                }
            std::sort(ids.begin(), ids.end());
            return ids;
        };
        if (opt.commit_s > 0) {
            std::unordered_set<int64_t> present;
            for (auto& r : u) {
                if (static_cast<int64_t>(r.v[0]) != frame) continue;
                present.insert(static_cast<int64_t>(r.v[1]));
                if (static_cast<int>(r.v[3]) == holder)
                    mine_now[static_cast<int64_t>(r.v[1])] = {r.v[8], static_cast<int64_t>(r.v[2])};
                auto a = T.ally_of.find(static_cast<int>(r.v[3]));
                if ((a == T.ally_of.end() ? -9 : a->second) != my_ally &&
                    ((static_cast<int64_t>(r.v[10]) >> (2 * kk)) & 1) > 0)
                    foes[(static_cast<int64_t>(r.v[4]) >> 8) * 100003 + (static_cast<int64_t>(r.v[5]) >> 8)].push_back(
                        {r.v[4], r.v[5], static_cast<int64_t>(r.v[1])});
            }
            for (auto it = commit_of.begin(); it != commit_of.end();)
                it = frame >= it->second.until ? commit_of.erase(it) : std::next(it);
            for (int j = 0; j < n; j++)
                in_contact[j] = !foes_in_range(j).empty();
            for (int j = 0; j < n; j++) {
                auto it = commit_of.find(in.uid[j]);
                if (kept[j] || it == commit_of.end()) continue;
                const Commit& cm = it->second;
                if (opt.commit_arrive &&
                    np::hypot(ux[j] - cm.tx, uz[j] - cm.tz) < 0.5 * std::max(rng_of[j], 200.0)) {  // carried out
                    commit_of.erase(it);
                    continue;
                }
                auto me = mine_now.find(in.uid[j]);
                if (me != mine_now.end() && me->second.first < cm.hp) continue;  // hit since the order
                if (cm.target >= 0 && !present.count(cm.target)) continue;       // its attack target is gone
                bool contact = false;
                for (int64_t id : foes_in_range(j))
                    if (!std::binary_search(cm.foes.begin(), cm.foes.end(), id)) {
                        contact = true;
                        break;
                    }
                if (contact) continue;
                (opt.commit_filter ? held_j[j] : kept[j]) = 1;
                commit_held++;
            }
        }
        // serve --hybrid (his 11-24, the AlphaStar lesson): a ground unit with a visible enemy army unit within 600 goes
        // back to the AI's own fight logic for HYB_HOLD frames, renewed each step it stays in contact
        std::vector<uint8_t> hyb(n, 0);
        if (opt.hybrid && !in.etok.empty()) {
            const size_t ne = in.etok.size() / E_TOKEN_F;
            std::vector<float> hx, hz;
            for (size_t e = 0; e < ne; e++) {
                const float* r = &in.etok[e * E_TOKEN_F];
                if (r[STAT_F + 3] > 0 && r[STAT_F + 13] > 0 && r[STAT_F + 15] <= 0)
                    hx.push_back(r[STAT_F + 8] * static_cast<float>(s.mapx)),
                        hz.push_back(r[STAT_F + 9] * static_cast<float>(s.mapz));
            }
            if (!hx.empty())
                for (int j = 0; j < n; j++) {
                    const int64_t d = dof(in.uid[j]);
                    const bool air = d >= 0 && d < static_cast<int64_t>(has_def.size()) && has_def[d] && cls_of(d) == 4;
                    if ((d >= 0 && keep_ids.count(d)) || air) continue;
                    float m = std::numeric_limits<float>::infinity();
                    for (size_t e = 0; e < hx.size(); e++) {
                        const float a = static_cast<float>(ux[j]) - hx[e], b = static_cast<float>(uz[j]) - hz[e];
                        m = std::min(m, a * a + b * b);
                    }
                    if (m <= 360000.0f) hyb[j] = 1, act[j] = 0, hyb_steps++;
                }
        }
        if (opt.shape_keep)
            for (auto it = shape_of.begin(); it != shape_of.end();)
                it = frame - it->second.frame > 1800 ? shape_of.erase(it) : std::next(it);
        int64_t big = 0;
        {
            std::vector<int64_t> cnt(std::max<int64_t>(nf, 1), 0);
            for (int j = 0; j < n; j++)
                if (!kept[j] && fidx[j] >= 0) big = std::max(big, ++cnt[fidx[j]]);
            big = std::max<int64_t>(big, 1);
        }
        std::vector<uint8_t> rallied_j(n, 0);
        bool any_rallied = false;
        for (int j = 0; j < n; j++)
            if (opt.rally && rallied.count(in.uid[j])) rallied_j[j] = 1, any_rallied = true;
        Ctx c{in.grid.data(), sx, sz, axis, &cell_fwd, &ux, &uz, &rng_of, &rng, opt.arc};
        std::vector<double> draws;
        std::vector<Slot> slots;
        for (int64_t fk = 0; fk < nf; fk++) {
            std::vector<int64_t> members;
            for (int j = 0; j < n; j++)
                if (fidx[j] == fk && !kept[j] && !act[j] && !hyb[j]) members.push_back(j);
            if (members.empty()) continue;
            std::vector<int64_t> near, members_x = members;
            if (any_rallied && members.size() >= 2) {
                const float mx = mean_at(ux, members), mz = mean_at(uz, members);
                for (int j = 0; j < n; j++)
                    if (rallied_j[j] && !kept[j] && !act[j] && !hyb[j] && fidx[j] != fk &&
                        np::hypotf(ux[j] - mx, uz[j] - mz) < static_cast<float>(GROUP_R))
                        near.push_back(j);
                members_x.insert(members_x.end(), near.begin(), near.end());
            }
            if (use_member && members.size() >= 2) {
                rng.random_n(members.size(), draws);
                std::vector<uint8_t> take(members.size());
                bool any = false;
                for (size_t i = 0; i < members.size(); i++)
                    take[i] = draws[i] < static_cast<double>(pm_all[members[i]]), any |= take[i] != 0;
                if (!any) {
                    size_t b = 0;
                    for (size_t i = 1; i < members.size(); i++)
                        if (pm_all[members[i]] > pm_all[members[b]]) b = i;
                    take[b] = 1;
                }
                members_x.clear();
                for (size_t i = 0; i < members.size(); i++)
                    if (take[i]) members_x.push_back(members[i]);
                members_x.insert(members_x.end(), near.begin(), near.end());
            }
            double pf_k = static_cast<double>(pf_all[fk]);
            const float* cp_k = &cp_all[fk * G * G];
            std::vector<float> ring;
            int st_c = -1;
            if (!st_cls.empty()) {
                st_c = st_cls[fk];
                if (st_c == 2 && !st_has[fk]) stand_nostand++, st_c = 3;
                stand_n[st_con[fk] ? 1 : 0][st_c]++;
                pf_k = st_c >= 2 ? 1.0 : 0.0;
                if (st_c == 2) stand_ring(cp_k, st_sx[fk], st_sz[fk], s.mapx, s.mapz, ring), cp_k = ring.data();
            }
            const double pf_drawn = pf_k;
            if (opt.force_idle) {
                std::vector<float> hy(members.size());
                int64_t at = 0;
                for (size_t i = 0; i < members.size(); i++) {
                    const float* tk = &in.tok[members[i] * TOKEN_F];
                    const float to_t = np::hypotf(tk[22], tk[23]) * 2000.0f;
                    hy[i] = np::hypotf(tk[12], tk[13]);
                    if (opt.idle_fix) {  // ordered in the last second: not idle
                        auto lo = last_order.find(in.uid[members[i]]);
                        if (lo != last_order.end() && frame - lo->second < 30) continue;
                    }
                    if (tk[21] <= 0 || static_cast<double>(to_t) < 0.5 * std::max(rng_of[members[i]], 200.0)) at++;
                }
                const bool still = static_cast<double>(np::mean_f32(hy.data(), hy.size())) * 100.0 < 5.0;
                if (still && static_cast<double>(at) / members.size() > 0.5) pf_k = 1.0;
            }
            int k_f = 0;
            int64_t c_f = 0;
            KeepShape ks;
            const KeepShape* keep = nullptr;
            if (opt.shape_keep) {
                const Shape* last = nullptr;
                for (auto j : members_x) {
                    auto m = shape_of.find(in.uid[j]);
                    if (m != shape_of.end() && (last == nullptr || m->second.frame > last->frame)) last = &m->second;
                }
                if (last != nullptr) {
                    ks.region = last->region, ks.spread = last->spread, ks.tx = last->tx, ks.tz = last->tz;
                    ks.d = opt.commit_keep, keep = &ks;
                }
            }
            int region_f = -1;
            if (st_c >= 0 && st_c <= 1 && pf_k >= 1.0) {  // a forcing rule over none / keep: an adjust around S
                stand_forced++;
                if (st_has[fk]) {
                    stand_forced_adjust++, st_c = 2;
                    stand_ring(cp_k, st_sx[fk], st_sz[fk], s.mapx, s.mapz, ring), cp_k = ring.data();
                }
            }
            if (!learned_force_order(c, members_x, pf_k, &kp_all[fk * 6], cp_k,
                                     static_cast<double>(sp_all[fk]), sh_all + fk * 3, k_f, c_f, slots, keep, region_f,
                                     st_c == 2 ? &st_held[fk] : nullptr))
                continue;
            std::vector<double> sxs, szs;
            for (auto& q : slots) sxs.push_back(q.x), szs.push_back(q.z);
            const double tx_ = np::mean_f64(sxs.data(), sxs.size()), tz_ = np::mean_f64(szs.data(), szs.size());
            bool clustered = false;
            if (opt.cluster_fight && k_f == 1) {
                double reach = rng_of[members[0]];
                for (auto j : members) reach = pymax(reach, rng_of[j]);
                if (cluster_near(in.grid.data(), tx_, tz_, reach + 200.0, sx, sz, axis) >= CLUSTER_FLOOR) k_f = 2, clustered = true;
            }
            std::vector<Tensor> oin(3), oo;
            oin[0] = {"h", 1, {1, 1, f_fh->shape[2]}, std::vector<uint8_t>(f_fh->shape[2] * 4)};
            std::memcpy(oin[0].data.data(), f_fh->as<float>() + fk * f_fh->shape[2], f_fh->shape[2] * 4);
            oin[1] = *u64;
            oin[1].name = "u64";
            oin[2] = {"cell", 7, {1, 1}, std::vector<uint8_t>(8)};
            std::memcpy(oin[2].data.data(), &c_f, 8);
            if (!run("offset", oin, oo)) return false;
            const float of0 = oo[0].as<float>()[0], of1 = oo[0].as<float>()[1];
            const float dx = (of0 - 0.5f) * static_cast<float>(sx), dz = (of1 - 0.5f) * static_cast<float>(sz);
            const bool idle_forced = pf_k > pf_drawn;
            for (auto& q : slots) {
                if (reasons) {
                    const bool rallied_in = std::find(near.begin(), near.end(), q.j) != near.end();
                    why[q.j] = rallied_in ? "rally-join" : idle_forced ? "force-idle" : clustered ? "cluster-fight" : "act-draw";
                    why_p[q.j] = pf_drawn;
                    why_s[q.j] = g_last_shape;
                }
                act[q.j] = 1, kind[q.j] = k_f;
                X[q.j] = static_cast<double>(static_cast<float>(q.x) + dx);
                Z[q.j] = static_cast<double>(static_cast<float>(q.z) + dz);
            }
            if (consist && !slots.empty()) {  // every click: the drawn region against the highest-mass one
                const float* cp = &cp_all[fk * G * G];
                const double fu = axis(mean_at(ux, members_x), mean_at(uz, members_x));
                double rm[3] = {0, 0, 0};
                int64_t amax = 0;
                for (int q = 0; q < G * G; q++) {
                    const double cf = cell_fwd[q];
                    rm[cf < fu - 0.1 ? 0 : (cf > fu + 0.1 ? 1 : 2)] += cp[q];
                    if (cp[q] > cp[amax]) amax = q;
                }
                const int top = rm[0] >= rm[1] && rm[0] >= rm[2] ? 0 : (rm[1] >= rm[2] ? 1 : 2);
                double ix = 0, iz = 0;
                for (auto& q : slots) ix += X[q.j], iz += Z[q.j];
                ix /= static_cast<double>(slots.size()), iz /= static_cast<double>(slots.size());
                const double ax = (amax % G + 0.5) * sx, az = (amax / G + 0.5) * sz;
                std::fprintf(consist, "R %lld %lld %s %d %d %d %.3f %.0f %d\n", static_cast<long long>(frame),
                             static_cast<long long>(fk),
                             idle_forced ? "force-idle" : clustered ? "cluster-fight" : "act-draw",
                             static_cast<int>(slots.size()), region_f, top, rm[top], np::hypot(ix - ax, iz - az), k_f);
            }
            if (consist && !slots.empty()) {  // ARMYNET_CONSIST_LOG: the model's answer against the standing order
                double mx = 0, mz = 0, fx = 0, fz = 0, ix = 0, iz = 0;
                int nm = 0, nf = 0, nr = 0;
                for (auto& q : slots) {
                    const float* tk = &in.tok[q.j * TOKEN_F];
                    ix += X[q.j], iz += Z[q.j];
                    if (std::find(near.begin(), near.end(), q.j) != near.end()) nr++;
                    if (tk[21] <= 0) continue;
                    const double gx = ux[q.j] + tk[22] * 2000.0, gz = uz[q.j] + tk[23] * 2000.0;
                    if (tk[16] > 0) mx += gx, mz += gz, nm++;
                    else if (tk[17] > 0) fx += gx, fz += gz, nf++;
                }
                const double ns = static_cast<double>(slots.size());
                const bool mv = nm > 0 && 2 * nm >= static_cast<int>(slots.size());
                const bool fg = !mv && nf > 0 && 2 * nf >= static_cast<int>(slots.size());
                if (mv || fg) {
                    const double stx = mv ? mx / nm : fx / nf, stz = mv ? mz / nm : fz / nf;
                    const float* cp = &cp_all[fk * G * G];
                    double mass = 0;
                    int64_t amax = 0;
                    for (int q = 0; q < G * G; q++) {
                        const double cx = (q % G + 0.5) * sx, cz = (q / G + 0.5) * sz;
                        if (np::hypot(cx - stx, cz - stz) <= 300.0) mass += cp[q];
                        if (cp[q] > cp[amax]) amax = q;
                    }
                    const double ax = (amax % G + 0.5) * sx, az = (amax / G + 0.5) * sz;
                    const double fu = axis(mean_at(ux, members_x), mean_at(uz, members_x));
                    const double cf = cell_fwd[amax];
                    const int areg = cf < fu - 0.1 ? 0 : (cf > fu + 0.1 ? 1 : 2);
                    std::fprintf(consist, "%lld %lld %s %d %s %.4f %.0f %.0f %.0f %d %d %d %d %d %.3f\n",
                                 static_cast<long long>(frame), static_cast<long long>(fk),
                                 nr > 0 ? "rally-join" : idle_forced ? "force-idle" : clustered ? "cluster-fight" : "act-draw",
                                 static_cast<int>(ns), mv ? "move" : "fight", mass, np::hypot(ax - stx, az - stz),
                                 np::hypot(ix / ns - stx, iz / ns - stz),
                                 np::hypot((c_f % G + 0.5) * sx - stx, (c_f / G + 0.5) * sz - stz), region_f, areg,
                                 static_cast<int>(c_f == amax), k_f, g_last_shape, pf_drawn);
                }
            }
            for (auto j : near) rallied.erase(in.uid[j]);
            if (opt.commit_s > 0 && !opt.commit_filter)
                for (auto& q : slots) rallied.erase(in.uid[q.j]);
            if (opt.shape_keep)
                for (auto& q : slots)
                    shape_of[in.uid[q.j]] = {region_f, g_last_shape != 0 ? 1 : 0, (c_f % G + 0.5) * sx,
                                             (c_f / G + 0.5) * sz, frame};
            if (static_cast<double>(members.size()) >= pymax(2.0, 0.5 * big))
                has_rally = true, rally[0] = tx_, rally[1] = tz_;
        }
        if (opt.rally && has_rally)
            for (int j = 0; j < n; j++)
                if (!kept[j] && !act[j] && !hyb[j] && !last_order.count(in.uid[j])) {
                    act[j] = 1, kind[j] = 1;
                    X[j] = rally[0] + rng.normal(0, LINE_GAP);
                    Z[j] = rally[1] + rng.normal(0, LINE_GAP);
                    rallied.insert(in.uid[j]);
                    why[j] = "rally";
                }
        if (!rng.error.empty()) return err = rng.error, false;
        if (opt.range_stop) {
            // design (m): the rule owns the units it places (range_place, every armed ground unit at every reading but
            // the commander); the model's move and fight orders for the rest stop short of the first known threat on
            // the path that they outrange (range_stop); where the army goes stays the model's
            std::map<int64_t, std::pair<int, int>> per_order;  // force -> (stopped short, others; others into a reach)
            std::map<int64_t, int> into;
            std::vector<uint8_t> placed(n, 0);
            auto hull_of = [&](int64_t d) { return static_cast<double>(T.stat[static_cast<size_t>(d) * STAT_F + 12]) * RS_HULL; };
            std::vector<uint8_t> rs_seen(n, 0);
            for (int j = 0; j < n; j++) {
                const int64_t d = dof(in.uid[j]);
                rs_seen[j] = !(d < 0 || d >= static_cast<int64_t>(has_def.size()) || !has_def[d] || cls_of(d) == 4 ||
                               cls_of(d) == 2 || T.g[d] <= 0 || rng_of[j] <= 0 || keep_ids.count(d) || hyb[j]);
            }
            {
                std::unordered_set<int64_t> seen_ids;
                for (int j = 0; j < n; j++)
                    if (rs_seen[j]) seen_ids.insert(in.uid[j]);
                for (auto it = rs_own.begin(); it != rs_own.end();)  // released by hybrid, kept, gone
                    it = it->second.holder == holder && !seen_ids.count(it->first) ? rs_own.erase(it) : std::next(it);
            }
            for (int j = 0; j < n; j++) {
                if (!rs_seen[j]) continue;
                const int64_t d = dof(in.uid[j]);
                const int64_t uid = in.uid[j];
                auto ow = rs_own.find(uid);
                const bool owned = ow != rs_own.end();
                const bool ord = act[j] && !held_j[j] && (kind[j] >= 1 && kind[j] <= 4);
                const double nan = std::numeric_limits<double>::quiet_NaN();
                double px = 0, pz = 0, tx = nan, tz = nan;
                if (ord) {
                    tx = X[j], tz = Z[j];
                } else if (!owned && in.tok[static_cast<size_t>(j) * TOKEN_F + 21] > 0.5f) {  // its standing order
                    tx = static_cast<float>(ux[j] + in.tok[static_cast<size_t>(j) * TOKEN_F + 22] * 2000.0f);
                    tz = static_cast<float>(uz[j] + in.tok[static_cast<size_t>(j) * TOKEN_F + 23] * 2000.0f);
                }
                bool pin = false;
                const int pst = range_place(ux[j], uz[j], rng_of[j], T.speed[d], hull_of(d), owned, tx, tz, in.thr_x,
                                            in.thr_z, in.thr_r, in.thr_v, px, pz, pin);
                if (pin) rs_into++;
                if (pst == 5) {
                    rs_stay_slow++;
                } else if (pst == 8) {
                    if (owned) rs_own.erase(ow);
                    rs_released++;
                } else if (pst == 7) {
                    if (!owned) {
                        ow = rs_own.emplace(uid, RsOwn{-(int64_t(1) << 40), nan, nan, holder}).first;
                        rs_took++;
                    }
                    rs_owned++;
                    placed[j] = 1;
                    act[j] = 0;  // the model's order for a unit the rule owns is not sent
                    RsOwn& o = ow->second;
                    const bool same = std::isfinite(o.x) && np::hypot(px - o.x, pz - o.z) <= RS_TOL;
                    const bool stuck = static_cast<double>(frame - o.last) >= RS_RESEND_S * 30 &&
                                       np::hypot(static_cast<double>(ux[j]) - px, static_cast<double>(uz[j]) - pz) > RS_TOL;
                    if (static_cast<double>(frame - o.last) >= RS_SEND_S * 30 && (!same || stuck)) {
                        act[j] = 1, held_j[j] = 0, kind[j] = 1, X[j] = px, Z[j] = pz, why[j] = "place";
                        o.last = frame, o.x = px, o.z = pz;
                        rs_sent++;
                    }
                }
            }
            for (int j = 0; j < n; j++) {
                if (!act[j] || held_j[j] || placed[j] || !(kind[j] == 1 || kind[j] == 2 || kind[j] == 4)) continue;
                const int64_t d = dof(in.uid[j]);
                if (d < 0 || d >= static_cast<int64_t>(has_def.size()) || !has_def[d] || cls_of(d) == 4 ||
                    cls_of(d) == 2 || T.g[d] <= 0 || rng_of[j] <= 0)
                    continue;
                const double x0 = X[j], z0 = Z[j];
                const int stt = range_stop(ux[j], uz[j], X[j], Z[j], rng_of[j], hull_of(d), in.thr_x, in.thr_z,
                                           in.thr_r, in.thr_v);
                rs_units++;
                (stt == 0 ? rs_clear : stt == 1 ? rs_short : stt == 2 ? rs_outranged : rs_inside)++;
                rs_cut += np::hypot(x0 - X[j], z0 - Z[j]);
                if (stt == 1) kind[j] = 2;  // a stop point is a fight order: it engages from there
                if (std::strcmp(why[j], "rally") != 0 && fidx[j] >= 0) {
                    auto& po = per_order[fidx[j]];
                    (stt == 1 ? po.first : po.second)++;
                    if (stt == 2) into[fidx[j]]++;
                }
            }
            for (auto& kv : per_order) {
                rs_orders++;
                if (kv.second.first > 0 && kv.second.second > 0) rs_split++;
                if (kv.second.first > 0 && into.count(kv.first)) rs_split_in++;
            }
        }
        // the orders
        std::vector<Issued> issued;
        char b[96];
        for (int j = 0; j < n; j++) {
            if (!act[j] || zone_drop.count(in.uid[j])) continue;
            if (held_j[j]) {  // --commit-filter: the unit keeps its order
                commit_dropped++;
                if (in_contact[j]) {
                    contact_dropped++;
                    contact_first_drop.emplace(in.uid[j], frame);
                }
                continue;
            }
            const int k = kind[j];
            const double x = X[j], z = Z[j];
            int cmd = KIND_CMD[k];
            const int64_t uid = in.uid[j];
            if (opt.commit_s > 0) {
                auto fd = contact_first_drop.find(uid);
                if (fd != contact_first_drop.end()) {
                    contact_waits++;
                    contact_wait_frames += frame - fd->second;
                    contact_first_drop.erase(fd);
                }
                if (in_contact[j]) contact_sent++;
            }
            issued.push_back({uid, k, x, z, ux[j], uz[j]});
            if (!opt.zone.empty()) {
                auto& ll = zone_last_line[uid];
                if (ll.k != k || std::hypot(ll.x - x, ll.z - z) > 100) zone_change_move[uid] = frame, ll.x = x, ll.z = z;
                if (ll.k != k || std::floor(ll.cx / 512) != std::floor(x / 512) || std::floor(ll.cz / 512) != std::floor(z / 512))
                    zone_change_zone[uid] = frame, ll.cx = x, ll.cz = z;
                ll.k = k;
            }
            if (reasons)
                std::fprintf(reasons, "%lld %lld %s %lld %.3f %d %s\n", static_cast<long long>(frame), static_cast<long long>(uid),
                             why[j], static_cast<long long>(fidx[j]), why_p[j], k,
                             why_s[j] == 1 ? "arc" : why_s[j] == 2 ? "line" : "point");
            last_order[uid] = frame;
            if (opt.commit_s > 0) {
                auto me = mine_now.find(uid);
                const float spd = me == mine_now.end() ? 0.0f : T.speed[me->second.second];
                const double travel = spd > 0 ? np::hypot(x - ux[j], z - uz[j]) / spd : opt.commit_s;
                const double hold = opt.commit_fixed ? opt.commit_s
                                                     : std::min(opt.commit_s, std::max(opt.commit_floor, travel));
                commit_of[uid] = {frame + static_cast<int64_t>(hold * 30.0), -1,
                                  me == mine_now.end() ? 1.0f : me->second.first, foes_in_range(j), x, z};
            }
            if (cmd == 0) {
                std::snprintf(b, sizeof b, "%lld,0\n", static_cast<long long>(uid));
                out += b;
                continue;
            }
            if (cmd == 20) {
                const float xf = static_cast<float>(x), zf = static_cast<float>(z);
                float bd = 0;
                int64_t bi = -1;
                for (auto& r : units) {
                    if (static_cast<int64_t>(r.v[0]) != frame) continue;
                    if (!(((static_cast<int64_t>(r.v[10]) >> (2 * kk)) & 1) > 0)) continue;
                    auto a = T.ally_of.find(static_cast<int>(r.v[3]));
                    if ((a == T.ally_of.end() ? -9 : a->second) == my_ally) continue;
                    const float p = r.v[4] - xf, q = r.v[5] - zf;
                    const float dd = p * p + q * q;
                    if (bi < 0 || dd < bd) bd = dd, bi = static_cast<int64_t>(r.v[1]);
                }
                if (bi >= 0 && bd < 160000.0f) {
                    std::snprintf(b, sizeof b, "%lld,20,%lld\n", static_cast<long long>(uid), static_cast<long long>(bi));
                    if (opt.commit_s > 0) commit_of[uid].target = bi;
                    out += b;
                    continue;
                }
                cmd = 16;
            }
            std::snprintf(b, sizeof b, "%lld,%d,", static_cast<long long>(uid), cmd);
            out += b;
            fmt_round(out, "", x);
            fmt_round(out, ",", z);
            out += "\n";
        }
        for (int j = 0; j < n; j++)
            if (hyb[j] && !zone_drop.count(in.uid[j])) {
                std::snprintf(b, sizeof b, "%lld,-1,%d\n", static_cast<long long>(in.uid[j]), HYB_HOLD);
                out += b;
                hyb_lines++;
            }
        // this second's orders into groups (kind, then target) and tasks
        std::map<int, std::vector<Issued>> by_kind;
        for (auto& r : issued) by_kind[r.k].push_back(r);
        for (auto& kv : by_kind)
            for (auto& grp : cluster_targets(kv.second, &Issued::x, &Issued::z)) {
                std::vector<float> xs, zs;
                std::vector<int64_t> us;
                for (auto& r : grp) xs.push_back(r.ux), zs.push_back(r.uz), us.push_back(r.uid);
                const int64_t tid = tracker.group(frame, holder, us, np::mean_f32(xs.data(), xs.size()),
                                                  np::mean_f32(zs.data(), zs.size()));
                for (auto& r : grp) {
                    Order o;
                    const double v[11] = {double(frame), double(frame), double(holder), double(r.uid), double(r.k),
                                          r.x, r.z, -1, 1, 0, double(tid)};
                    std::memcpy(o.v, v, sizeof v);
                    order_log.push_back(o);
                }
            }
        if (debug && first_holder) last_inputs = std::move(in), last_main = std::move(mo), last_forces = std::move(fo), last_fidx = fidx;
        first_holder = false;
    }
    if (!opt.zone.empty()) zone_post(out, cap_over);
    // the bridge hands these to the rules army until they fit again; a bridge before rc12 skips the line
    if (!cap_over.empty()) {
        out += "C";
        for (int64_t id : cap_over) out += " " + std::to_string(id);
        out += "\n";
    }
    over_n = static_cast<long long>(cap_over.size());
    out += "E\n";
    const double total = std::chrono::duration<double>(clk::now() - t_start).count();
    ms_model = model_s * 1000, ms_native = (total - model_s) * 1000;
    return true;
}

void Server::track_losses(const State& st) {
    const int64_t frame = st.frame;
    const int own = s.holders.empty() ? -1 : s.holders[0].second;
    auto ally_of = [&](int t, int miss) {
        auto a = T.ally_of.find(t);
        return a == T.ally_of.end() ? miss : a->second;
    };
    const int ally = ally_of(own, -9);
    const bool bld_step = frame % 300 == 0;
    std::unordered_set<int64_t> now;
    for (const Row& r : st.units) {
        if (static_cast<int64_t>(r.v[0]) != frame || ally_of(static_cast<int>(r.v[3]), -8) != ally || !(r.v[9] >= 1.0f))
            continue;
        const int64_t uid = static_cast<int64_t>(r.v[1]);
        now.insert(uid);
        auto it = alive.find(uid);
        std::vector<std::pair<int64_t, double>> hps;
        if (it != alive.end())
            for (auto& q : it->second.first.hps)
                if (q.first >= frame - 300) hps.push_back(q);
        hps.push_back({frame, static_cast<double>(r.v[8])});
        Alive a{frame, static_cast<int64_t>(r.v[2]), static_cast<int64_t>(r.v[3]), static_cast<double>(r.v[4]),
                static_cast<double>(r.v[5]), std::move(hps)};
        if (it == alive.end()) {
            alive_order.push_back(uid);
            alive.emplace(uid, std::make_pair(std::move(a), std::prev(alive_order.end())));
        } else {
            it->second.first = std::move(a);
        }
    }
    std::unordered_set<int64_t> hit;
    for (auto& h : H.hit_log)
        for (auto& x : h)
            if (x.v[0] > static_cast<float>(frame - 300)) hit.insert(static_cast<int64_t>(x.v[2]));
    for (auto o = alive_order.begin(); o != alive_order.end();) {
        const int64_t uid = *o;
        if (now.count(uid)) {
            ++o;
            continue;
        }
        Alive& a = alive.at(uid).first;
        const int64_t c = (a.d >= 0 && a.d < T.nd) ? T.cls[a.d] : 7;
        if (c == 0 && !bld_step) {
            ++o;
            continue;  // a standing building is listed on the 10-s states only
        }
        bool loss = true;
        if (a.t == own && !hit.count(uid)) loss = false;
        if (a.t != own) {
            double mx_ = -std::numeric_limits<double>::infinity();
            for (auto& q : a.hps) mx_ = std::max(mx_, q.second);
            if (!(a.hps.back().second < mx_ - 0.01)) loss = false;
        }
        if (loss)
            loss_log.push_back({static_cast<double>(frame), static_cast<double>(ally), a.x, a.z,
                                (a.d >= 0 && a.d < T.nd) ? static_cast<double>(T.metal[a.d]) : 0.0});
        alive.erase(uid);
        o = alive_order.erase(o);
    }
    while (!loss_log.empty() && loss_log.front().f <= static_cast<double>(frame - 300 * 30)) loss_log.pop_front();
}

}  // namespace armynet
