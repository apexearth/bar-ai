// The zone model's inputs, as tools/armynet/m3_data.py state() builds them (spec-step3.md).
#include "zones.h"

#include <algorithm>
#include <cmath>
#include <map>

#pragma fp_contract(off)

namespace armynet {
namespace zone {

static int64_t clampi(int64_t v, int64_t lo, int64_t hi) { return v < lo ? lo : (v > hi ? hi : v); }
static double lg(double v) { return std::log1p(std::max(v, 0.0)); }

bool Defs::extractor_name(const std::string& n) {
    return n == "corexp" || n.find("mex") != std::string::npos || n.find("moho") != std::string::npos ||
           n.find("uwmme") != std::string::npos;
}
static double slog(double v) { return (v > 0) - (v < 0) == 0 ? 0.0 : (v > 0 ? 1.0 : -1.0) * std::log1p(std::fabs(v)); }

void Rowset::build(Rows u, const Defs& D, const std::unordered_map<int, int>& ally_of, bool sort) {
    U = std::move(u);
    if (sort) std::stable_sort(U.begin(), U.end(), [](const Row& a, const Row& b) { return a.v[0] < b.v[0]; });
    const size_t N = U.size();
    frames.resize(N), uid.resize(N), udef.resize(N), uteam.resize(N), ually.resize(N), ucls.resize(N);
    for (size_t i = 0; i < N; i++) {
        frames[i] = static_cast<int64_t>(U[i].v[0]);
        uid[i] = static_cast<int64_t>(U[i].v[1]);
        udef[i] = clampi(static_cast<int64_t>(U[i].v[2]), 0, D.nd() - 1);
        uteam[i] = static_cast<int64_t>(U[i].v[3]);
        auto it = uteam[i] >= 0 ? ally_of.find(static_cast<int>(uteam[i])) : ally_of.end();
        ually[i] = it == ally_of.end() ? -9 : it->second;
        ucls[i] = D.cls[udef[i]];
    }
}

void Rowset::at(int64_t f, std::vector<size_t>& o) const {
    o.clear();
    auto a = std::lower_bound(frames.begin(), frames.end(), f) - frames.begin();
    auto b = std::lower_bound(frames.begin(), frames.end(), f + 1) - frames.begin();
    for (auto i = a; i < b; i++) o.push_back(static_cast<size_t>(i));
}

int64_t Rowset::find(int64_t f, int64_t id) const {
    auto a = std::lower_bound(frames.begin(), frames.end(), f) - frames.begin();
    auto b = std::lower_bound(frames.begin(), frames.end(), f + 1) - frames.begin();
    for (auto i = a; i < b; i++)
        if (uid[i] == id) return i;
    return -1;
}

void resolve_hits(const Rowset& R, const std::vector<Hit>& hits, std::vector<RHit>& out) {
    for (auto& h : hits) {
        RHit r;
        const int64_t fi = static_cast<int64_t>(h.v[0]);
        r.f = fi;
        const int64_t fr = fi - fi % 10;
        const int64_t vr = R.find(fr, static_cast<int64_t>(h.v[2]));
        const int64_t ar = h.v[1] >= 0 ? R.find(fr, static_cast<int64_t>(h.v[1])) : -1;
        r.dmg = static_cast<double>(h.v[3]);
        if (vr >= 0) {
            r.vok = true;
            r.vx = R.U[vr].v[4], r.vz = R.U[vr].v[5];
            r.vteam = R.uteam[vr], r.vally = R.ually[vr];
            r.vbits = static_cast<int64_t>(R.U[vr].v[10]);
        }
        if (ar >= 0) r.aok = true, r.abits = static_cast<int64_t>(R.U[ar].v[10]);
        out.push_back(r);
    }
}

AbsMarks marks_of(const Rowset& R, const Defs& D, const std::vector<int>& allies, const AbsLatest* prior, int64_t own_step) {
    const size_t N = R.U.size();
    std::vector<float> x(N), z(N), sight(N);
    std::vector<int64_t> bits(N);
    std::vector<uint8_t> st(N);
    for (size_t i = 0; i < N; i++) {
        x[i] = R.U[i].v[4], z[i] = R.U[i].v[5];
        bits[i] = static_cast<int64_t>(R.U[i].v[10]);
        st[i] = R.ucls[i] == 0;
        sight[i] = D.sight[R.udef[i]];
    }
    AbsMarks marks = absence_marks(R.frames, R.uid, x, z, bits, R.ually, st, sight, allies, nullptr, own_step);
    if (prior)
        for (auto& kv : *prior) {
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
    return marks;
}

void memory(const Rowset& R, const Defs& D, int k, int64_t ally, int64_t f, bool absent_on, const AbsMarks& marks,
            Mem& m, bool hp_abs) {
    m = Mem{};
    const size_t N = R.U.size();
    std::unordered_map<int64_t, int64_t> first_seen;
    std::vector<size_t> rows;
    for (size_t i = 0; i < N; i++) {
        const int64_t b = (static_cast<int64_t>(R.U[i].v[10]) >> (2 * k)) & 3;
        const bool foe = R.ually[i] != ally && R.ually[i] >= 0;
        if (foe && (b & 1)) first_seen.emplace(R.uid[i], R.frames[i]);
    }
    for (size_t i = 0; i < N; i++) {
        const int64_t b = (static_cast<int64_t>(R.U[i].v[10]) >> (2 * k)) & 3;
        if (!(R.ually[i] != ally && R.ually[i] >= 0)) continue;
        auto it = first_seen.find(R.uid[i]);
        const bool known = it != first_seen.end() && R.frames[i] >= it->second;
        if ((b & 1) || (b > 0 && known)) rows.push_back(i);
    }
    std::vector<int64_t> fr(rows.size());
    for (size_t q = 0; q < rows.size(); q++) fr[q] = R.frames[rows[q]];
    const size_t lo = std::lower_bound(fr.begin(), fr.end(), f - MEMORY_F) - fr.begin();
    const size_t hi = std::upper_bound(fr.begin(), fr.end(), f) - fr.begin();
    std::map<int64_t, size_t> last;
    for (size_t q = 0; q < lo; q++)
        if (R.ucls[rows[q]] == 0) last[R.uid[rows[q]]] = q;
    for (size_t q = lo; q < hi; q++) last[R.uid[rows[q]]] = q;
    std::unordered_map<int64_t, double> seen_share;
    if (hp_abs)
        for (size_t q = 0; q < hi; q++)
            if ((static_cast<int64_t>(R.U[rows[q]].v[10]) >> (2 * k)) & 1)
                seen_share[R.uid[rows[q]]] = std::min(std::max(static_cast<double>(R.U[rows[q]].v[8]), 0.0), 1.0);
    for (auto& kv : last) {
        const size_t i = rows[kv.second];
        const Row& r = R.U[i];
        const bool st = R.ucls[i] == 0;
        if (st && absent_on) {
            auto it = marks.find({k, R.uid[i], static_cast<int64_t>(r.v[4]), static_cast<int64_t>(r.v[5])});
            if (it != marks.end()) {
                auto& a = it->second;
                const size_t j = std::upper_bound(a.begin(), a.end(), f) - a.begin();
                if (j > 0 && a[j - 1] > R.frames[i]) continue;
            }
        }
        const bool ins = ((static_cast<int64_t>(r.v[10]) >> (2 * k)) & 1) > 0;
        const double hp = ins ? static_cast<double>(r.v[8]) : -1.0;
        m.x.push_back(r.v[4]), m.z.push_back(r.v[5]), m.d.push_back(R.udef[i]), m.st.push_back(st);
        if (hp_abs) {
            auto s = seen_share.find(R.uid[i]);
            m.hp.push_back((s != seen_share.end() ? s->second : 1.0) * D.hp[R.udef[i]]);
        } else {
            m.hp.push_back(hp >= 0 ? hp : static_cast<double>(D.hp[R.udef[i]]));
        }
    }
}

void Map::setup(int mx, int mz, const std::vector<float>& heights, int hz, int hx) {
    mapx = mx, mapz = mz;
    nx = std::min(static_cast<int>(std::ceil(mx / static_cast<double>(ZONE))), PAD);
    nz = std::min(static_cast<int>(std::ceil(mz / static_cast<double>(ZONE))), PAD);
    water.assign(static_cast<size_t>(nz) * nx, 0.0);
    if (heights.empty() || hz <= 0 || hx <= 0) return;
    const double ox[4] = {-128, 128, -128, 128}, oz[4] = {-128, -128, 128, 128};
    for (int iz = 0; iz < nz; iz++)
        for (int ix = 0; ix < nx; ix++) {
            int wet = 0;
            for (int p = 0; p < 4; p++) {
                const double wx = (ix + 0.5) * ZONE + ox[p], wz = (iz + 0.5) * ZONE + oz[p];
                const int64_t jx = clampi(static_cast<int64_t>(wx / mx * hx), 0, hx - 1);
                const int64_t jz = clampi(static_cast<int64_t>(wz / mz * hz), 0, hz - 1);
                wet += heights[static_cast<size_t>(jz) * hx + jx] < 0;
            }
            water[static_cast<size_t>(iz) * nx + ix] = wet / 4.0;
        }
}

static inline size_t zidx(const Map& M, double x, double z) {
    const int64_t iz = clampi(static_cast<int64_t>(std::floor(z / ZONE)), 0, M.nz - 1);
    const int64_t ix = clampi(static_cast<int64_t>(std::floor(x / ZONE)), 0, M.nx - 1);
    return static_cast<size_t>(iz * M.nx + ix);
}

std::vector<double> raw_p0(const Mem& m, const Map& M) {
    std::vector<double> p(static_cast<size_t>(M.nz) * M.nx, 0.0);
    for (size_t q = 0; q < m.d.size(); q++)
        if (!m.st[q]) p[zidx(M, m.x[q], m.z[q])] += m.hp[q];
    return p;
}

void seen_sample(const Rowset& R, const Defs& D, const Map& M, int64_t team, int64_t f, Seen& S) {
    std::vector<size_t> rows;
    R.at(f - f % 10, rows);
    std::vector<uint8_t> g(static_cast<size_t>(M.nz) * M.nx, 0);
    for (size_t i : rows) {
        if (R.uteam[i] != team) continue;
        const double ux = R.U[i].v[4], uz = R.U[i].v[5], sr = D.sight[R.udef[i]];
        for (int iz = 0; iz < M.nz; iz++)
            for (int ix = 0; ix < M.nx; ix++) {
                uint8_t& c = g[static_cast<size_t>(iz) * M.nx + ix];
                if (c) continue;
                if (std::hypot((ix + 0.5) * ZONE - ux, (iz + 0.5) * ZONE - uz) <= sr) c = 1;
            }
    }
    S.steps.push_back(f);
    S.grid.push_back(std::move(g));
}

double med_range_of(const Defs& D, const std::vector<int64_t>& defs) {
    std::vector<int64_t> u;
    for (int64_t d : defs)
        if (d >= 0 && d < D.nd() && (D.cls[d] == 3 || D.cls[d] == 4) && D.armed(d)) u.push_back(d);
    std::sort(u.begin(), u.end());
    u.erase(std::unique(u.begin(), u.end()), u.end());
    if (u.empty()) return 400.0;
    std::vector<float> r;
    for (int64_t d : u) r.push_back(D.range[d]);
    std::sort(r.begin(), r.end());
    const size_t n = r.size();
    return n % 2 ? static_cast<double>(r[n / 2]) : static_cast<double>((r[n / 2 - 1] + r[n / 2]) / 2.0f);
}

bool in_contact(const Defs& D, int64_t me, float mx, float mz, int64_t foe, float fx, float fz, double horizon) {
    if (me < 0 || me >= D.nd() || foe < 0 || foe >= D.nd()) return false;
    const double dist = std::hypot(static_cast<double>(fx) - mx, static_cast<double>(fz) - mz);
    const double close = (static_cast<double>(D.speed[me]) + D.speed[foe]) * (10.0 / 30.0);
    const bool i_hit = (D.cls[foe] == 4 ? D.a[me] : D.g[me]) > 0 && dist <= D.range[me] + close;
    const bool it_hits = (D.cls[me] == 4 ? D.a[foe] : D.g[foe]) > 0 && dist <= D.range[foe] + close
                         && D.range[foe] + close - dist <= D.speed[me] * horizon / 30.0;
    return i_hit || it_hits;
}

int64_t group_class(const Defs& D, int64_t d, double med_range) {
    if (!D.armed(d) || (D.cls[d] != 3 && D.cls[d] != 4)) return -1;
    const auto& mv = D.move[d];
    const bool land = mv[0] != 0, water = mv[1] != 0, under = mv[2] != 0;
    if (D.cls[d] == 4) return D.a[d] > D.g[d] ? 5 : (D.range[d] >= 1000 ? 6 : 7);
    if (!land && (water || under)) return under ? 4 : 3;
    if ((land && under) || (land && water) || static_cast<double>(mv[3]) >= 60.0 / 90.0) return 2;
    return static_cast<double>(D.range[d]) >= 1.5 * med_range ? 1 : 0;
}

void build(const In& in, Out& o) {
    const Rowset& R = *in.R;
    const Defs& D = *in.D;
    const Map& M = *in.M;
    const int nz = M.nz, nx = M.nx;
    const size_t NZ = static_cast<size_t>(nz) * nx;
    const int64_t f = in.f, t = in.team;
    const int cp = in.cp;
    std::vector<double> P(static_cast<size_t>(cp) * NZ, 0.0);
    auto pl = [&](int c) { return &P[static_cast<size_t>(c) * NZ]; };

    // enemy, known
    memory(R, D, in.k, in.ally, f, in.absent_on, *in.marks, o.mem, in.hp_abs);
    const Mem& m = o.mem;
    double enemy_army = 0;
    for (size_t q = 0; q < m.d.size(); q++) {
        const int64_t d = m.d[q];
        const size_t z = zidx(M, m.x[q], m.z[q]);
        if (!m.st[q]) {
            pl(0)[z] += m.hp[q], pl(1)[z] += D.g[d], pl(2)[z] += D.a[d];
            if (D.armed(d)) enemy_army += m.hp[q];
        }
        if (D.cls[d] == 4) pl(3)[z] += m.hp[q];
        if (m.st[q]) {
            pl(4)[z] += D.g[d], pl(5)[z] += m.hp[q];
            if (D.eco_static(d)) pl(6)[z] += m.hp[q];
            if (cp >= 33 && D.extractor(d)) pl(30)[z] += 1;
        }
    }
    if (cp >= 33 && in.spots) {  // spots with no allied extractor (frames too) within 100 at the last building sample
        std::vector<size_t> grid;
        R.at(f - f % 300, grid);
        std::vector<std::array<double, 2>> held;
        for (size_t i : grid)
            if (R.ually[i] == in.ally && D.cls[R.udef[i]] == 0 && D.extractor(R.udef[i])) held.push_back({R.U[i].v[4], R.U[i].v[5]});
        for (auto& sp : *in.spots) {
            bool h = false;
            for (auto& e : held) h |= std::hypot(sp[0] - e[0], sp[1] - e[1]) <= 100.0;
            if (!h) pl(31)[zidx(M, sp[0], sp[1])] += 1;
        }
    }
    for (int iz = 0; iz < nz; iz++)
        for (int ix = 0; ix < nx; ix++) {
            const double cx = (ix + 0.5) * ZONE, cz = (iz + 0.5) * ZONE;
            double dir = 0, bom = 0;
            for (size_t q = 0; q < m.d.size(); q++) {
                const int64_t d = m.d[q];
                if (!(D.g[d] > 0)) continue;
                const double rr = D.range[d];
                if (std::hypot(cx - m.x[q], cz - m.z[q]) <= rr + ZONE / 2.0) {
                    if (rr >= 4 * in.med_range) bom += D.g[d];
                    else dir += D.g[d];
                }
            }
            pl(14)[iz * nx + ix] = dir, pl(15)[iz * nx + ix] = bom;
        }
    for (int j = 16; j <= 17; j++) {
        const int64_t back = j == 16 ? 300 : 1800;
        if (f - back <= 0) continue;
        const std::vector<double>* prev = j == 16 ? in.p0_10 : in.p0_60;
        for (size_t z = 0; z < NZ; z++) pl(j)[z] = pl(0)[z] - (prev && prev->size() == NZ ? (*prev)[z] : 0.0);
    }

    // own, true
    std::vector<size_t> rows, own, ob;
    R.at(f, rows);
    for (size_t i : rows)
        if (R.uteam[i] == t) own.push_back(i);
    if (in.own_static_carry && f % 300 != 0) {  // buildings are sampled on the 300 grid only
        std::vector<size_t> grid;
        R.at(f - f % 300, grid);
        for (size_t i : grid)
            if (R.uteam[i] == t && D.cls[R.udef[i]] == 0) own.push_back(i);
    }
    for (size_t i : own)
        if (R.U[i].v[9] >= 1.0f) ob.push_back(i);
    double income = 0, army_m = 0;
    int makers = 0;
    for (size_t i : ob) {
        const int64_t d = R.udef[i];
        const int64_t c = D.cls[d];
        const size_t z = zidx(M, R.U[i].v[4], R.U[i].v[5]);
        const double hp = in.hp_abs ? std::min(std::max(static_cast<double>(R.U[i].v[8]), 0.0), 1.0) * D.hp[d]
                                    : R.U[i].v[8];
        if (c == 2 || c == 3 || c == 4) pl(7)[z] += hp, pl(8)[z] += D.g[d], pl(9)[z] += D.a[d];
        if (c == 4) pl(10)[z] += hp;
        if (c == 0) {
            pl(11)[z] += D.g[d], pl(12)[z] += hp;
            if (D.eco_static(d)) pl(13)[z] += hp;
            if (D.maker[d]) makers++;
        }
        income += D.income[d];
        if ((c == 3 || c == 4) && D.armed(d)) army_m += hp;
    }
    // sight and radar now: 5 points a zone, every seat unit, built or not
    if (!own.empty()) {
        const double off[5][2] = {{0, 0}, {-128, -128}, {128, -128}, {-128, 128}, {128, 128}};
        bool any_radar = false;
        for (size_t i : own) any_radar |= D.radar[R.udef[i]] > 0;
        for (int iz = 0; iz < nz; iz++)
            for (int ix = 0; ix < nx; ix++) {
                int s = 0, r = 0;
                for (auto& o5 : off) {
                    const double px = (ix + 0.5) * ZONE + o5[0], pz = (iz + 0.5) * ZONE + o5[1];
                    bool sv = false, rv = false;
                    for (size_t i : own) {
                        const double dd = std::hypot(px - R.U[i].v[4], pz - R.U[i].v[5]);
                        sv |= dd <= D.sight[R.udef[i]];
                        rv |= dd <= D.radar[R.udef[i]];
                        if (sv && rv) break;
                    }
                    s += sv, r += rv;
                }
                pl(18)[iz * nx + ix] = s / 5.0;
                pl(19)[iz * nx + ix] = any_radar ? r / 5.0 : 0.0;
            }
    }
    // seconds since the zone centre was last seen
    for (size_t z = 0; z < NZ; z++) {
        int64_t lastf = -1;
        if (in.seen)
            for (size_t s = 0; s < in.seen->steps.size(); s++)
                if (in.seen->steps[s] <= f && in.seen->grid[s][z]) lastf = in.seen->steps[s];
        pl(20)[z] = lastf >= 0 ? (f - lastf) / 30.0 : 1800.0;
    }
    // losses over 60 s
    if (in.hits)
        for (auto& h : *in.hits) {
            if (!(h.f > f - 1800 && h.f <= f) || !h.vok) continue;
            const size_t z = zidx(M, h.vx, h.vz);
            const bool mine = h.vteam == t;
            if (mine) pl(21)[z] += h.dmg;
            const bool vis_v = ((h.vbits >> (2 * in.k)) & 1) > 0;
            if (h.vally != in.ally && h.vally >= 0 && vis_v) pl(22)[z] += h.dmg;
            if (mine && (!h.aok || ((h.abits >> (2 * in.k)) & 1) == 0)) pl(23)[z] += h.dmg;
        }
    for (size_t z = 0; z < NZ; z++) {
        pl(24)[z] = M.water[z];
        pl(25)[z] = f / 1800.0;
        pl(26)[z] = lg(income);
        pl(27)[z] = lg(makers);
        pl(28)[z] = lg(army_m);
        pl(29)[z] = lg(enemy_army);
        pl(cp - 1)[z] = 1.0;
    }
    for (size_t z = 0; z < NZ; z++) {
        for (int j = 0; j < 16; j++) pl(j)[z] = lg(pl(j)[z]);
        if (cp >= 33) pl(30)[z] = lg(pl(30)[z]), pl(31)[z] = lg(pl(31)[z]);
        for (int j = 21; j <= 23; j++) pl(j)[z] = lg(pl(j)[z]);
        pl(16)[z] = slog(pl(16)[z]), pl(17)[z] = slog(pl(17)[z]);
        pl(20)[z] = lg(pl(20)[z]);
    }
    o.planes.assign(static_cast<size_t>(cp) * NCELL, 0.0f);
    for (int c = 0; c < cp; c++)
        for (int iz = 0; iz < nz; iz++)
            for (int ix = 0; ix < nx; ix++)
                o.planes[static_cast<size_t>(c) * NCELL + iz * PAD + ix] = static_cast<float>(pl(c)[iz * nx + ix]);
    o.n_own = static_cast<int>(own.size());

    // groups: one per (class, zone); past MAXG the weakest join the nearest kept group of their class
    struct Part {
        std::vector<size_t> rows;
        int c, zz, xx;
        double hp;
    };
    std::map<int64_t, Part> by_key;
    for (size_t i : ob) {
        const int64_t d = R.udef[i];
        if (!((D.cls[d] == 3 || D.cls[d] == 4) && D.armed(d))) continue;
        const int64_t c = group_class(D, d, in.med_range);
        if (c < 0) continue;
        const int64_t iz = clampi(static_cast<int64_t>(std::floor(R.U[i].v[5] / static_cast<double>(ZONE))), 0, nz - 1);
        const int64_t ix = clampi(static_cast<int64_t>(std::floor(R.U[i].v[4] / static_cast<double>(ZONE))), 0, nx - 1);
        Part& p = by_key[(c * PAD + iz) * PAD + ix];
        p.c = static_cast<int>(c), p.zz = static_cast<int>(iz), p.xx = static_cast<int>(ix);
        p.rows.push_back(i);
    }
    std::vector<Part> parts;
    for (auto& kv : by_key) {
        Part p = kv.second;
        p.hp = 0;
        for (size_t i : p.rows) p.hp += R.U[i].v[8];
        parts.push_back(std::move(p));
    }
    if (parts.size() > static_cast<size_t>(MAXG)) {
        std::stable_sort(parts.begin(), parts.end(), [](const Part& a, const Part& b) { return a.hp > b.hp; });
        std::vector<Part> kept(parts.begin(), parts.begin() + MAXG);
        for (size_t s = MAXG; s < parts.size(); s++) {
            const Part& p = parts[s];
            bool any_same = false;
            for (auto& q : kept) any_same |= q.c == p.c;
            double best = 0;
            int bi = -1;
            for (size_t j = 0; j < kept.size(); j++) {
                const Part& q = kept[j];
                if (any_same && q.c != p.c) continue;
                const double dz = q.zz - p.zz, dx = q.xx - p.xx;
                const double dd = std::max(std::fabs(dz), std::fabs(dx)) * 100 + std::hypot(dz, dx);
                if (bi < 0 || dd < best) best = dd, bi = static_cast<int>(j);
            }
            kept[bi].rows.insert(kept[bi].rows.end(), p.rows.begin(), p.rows.end());
            kept[bi].hp += p.hp;
        }
        parts = std::move(kept);
    }
    o.groups.assign(static_cast<size_t>(MAXG) * GF, 0.0f);
    o.gmask.assign(MAXG, 0);
    o.gcell.assign(MAXG, 0);
    o.members.clear(), o.gcls.clear(), o.gzz.clear(), o.gxx.clear();
    o.n = static_cast<int>(parts.size());
    for (size_t j = 0; j < parts.size(); j++) {
        const Part& p = parts[j];
        float* v = &o.groups[j * GF];
        double hp = 0, g = 0, a = 0, rsum = 0, rmax = 0, smin = 0, hmax = 0;
        int busy = 0;
        std::map<int64_t, int> modes;
        double since = 0;
        int since_n = 0;
        std::vector<int64_t> mem;
        for (size_t q = 0; q < p.rows.size(); q++) {
            const size_t i = p.rows[q];
            const int64_t d = R.udef[i];
            hp += in.hp_abs ? std::min(std::max(static_cast<double>(R.U[i].v[8]), 0.0), 1.0) * D.hp[d] : R.U[i].v[8];
            g += D.g[d], a += D.a[d], rsum += D.range[d], hmax += D.hp[d];
            rmax = q ? std::max(rmax, static_cast<double>(D.range[d])) : D.range[d];
            smin = q ? std::min(smin, static_cast<double>(D.speed[d])) : D.speed[d];
            if (R.U[i].v[11] >= 0) {
                busy++;
                const int64_t tz = clampi(static_cast<int64_t>(std::floor(R.U[i].v[13] / static_cast<double>(ZONE))), 0, nz - 1);
                const int64_t tx = clampi(static_cast<int64_t>(std::floor(R.U[i].v[12] / static_cast<double>(ZONE))), 0, nx - 1);
                modes[tz * PAD + tx]++;
            }
            if (in.last_order) {
                auto it = in.last_order->find(R.uid[i]);
                if (it != in.last_order->end()) since += (f - it->second) / 30.0, since_n++;
            }
            mem.push_back(R.uid[i]);
        }
        const double n = static_cast<double>(p.rows.size());
        v[0] = static_cast<float>(lg(n));
        v[1] = static_cast<float>(lg(hp));
        v[2] = static_cast<float>(lg(g));
        v[3] = static_cast<float>(lg(a));
        v[4] = static_cast<float>(rsum / n / 1000);
        v[5] = static_cast<float>(rmax / 1000);
        v[6] = static_cast<float>(smin / 100);
        v[7] = static_cast<float>(hp / std::max(hmax, 1.0));
        v[8] = static_cast<float>(busy / n);
        if (busy) {
            int64_t mv = 0;
            int mc = -1;
            for (auto& kv : modes)
                if (kv.second > mc) mc = kv.second, mv = kv.first;
            v[9] = static_cast<float>((mv % PAD - p.xx) / static_cast<double>(PAD));
            v[10] = static_cast<float>((mv / PAD - p.zz) / static_cast<double>(PAD));
            v[11] = mv == p.zz * PAD + p.xx ? 1.0f : 0.0f;
        }
        v[12] = static_cast<float>(since_n ? lg(since / since_n) : lg(600.0));
        v[13] = static_cast<float>(p.xx / static_cast<double>(PAD));
        v[14] = static_cast<float>(p.zz / static_cast<double>(PAD));
        v[15 + p.c] = 1.0f;
        v[23] = static_cast<float>(lg(f / 1800.0));
        o.gmask[j] = 1;
        o.gcell[j] = p.zz * PAD + p.xx;
        o.members.push_back(std::move(mem));
        o.gcls.push_back(p.c), o.gzz.push_back(p.zz), o.gxx.push_back(p.xx);
    }
}

}  // namespace zone
}  // namespace armynet
