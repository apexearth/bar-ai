// A port of tools/examples.py's inputs. Arithmetic follows what numpy does with game_view's float32 arrays: float32
// where numpy stays in float32, float64 then rounded where numpy goes through float64 (noted at each place).
#include "tokens.h"

#include <algorithm>
#include <cmath>
#include <limits>
#include <map>
#include <array>
#include <functional>
#include <set>
#include <numeric>
#include <queue>
#include <tuple>

namespace bl {

namespace {

const float INF = std::numeric_limits<float>::infinity();
const float NaN = std::numeric_limits<float>::quiet_NaN();

// slog(a) / 5 on float32: np.sign(a) * np.log1p(np.abs(a)), then / 5, all in float32.
inline float slog5(float a) {
    if (a != a) return a;
    float l = (float)std::log1p((double)std::fabs(a));
    float s = a > 0 ? 1.0f : a < 0 ? -1.0f : 0.0f;
    return (s * l) / 5.0f;
}

// np.hypot on float32 (the C library's hypotf): computed in double, rounded once.
inline float hypot32(float dx, float dz) { return (float)std::sqrt((double)dx * dx + (double)dz * dz); }

// numpy's float32 pairwise sum (the inner loop of np.sum along a contiguous axis).
float pairwise_sum(const float* a, int64_t n) {
    if (n < 8) {
        float res = 0.0f;
        for (int64_t i = 0; i < n; i++) res += a[i];
        return res;
    }
    if (n <= 128) {
        float r[8];
        for (int j = 0; j < 8; j++) r[j] = a[j];
        int64_t i = 8;
        for (; i < n - (n % 8); i += 8)
            for (int j = 0; j < 8; j++) r[j] += a[i + j];
        float res = ((r[0] + r[1]) + (r[2] + r[3])) + ((r[4] + r[5]) + (r[6] + r[7]));
        for (; i < n; i++) res += a[i];
        return res;
    }
    int64_t n2 = n / 2;
    n2 -= n2 % 8;
    return pairwise_sum(a, n2) + pairwise_sum(a + n2, n - n2);
}

// The `cap` nearest of n points to (sx, sz), ties in index order (np.argsort(np.hypot(x - sx, z - sz),
// kind="stable")[:cap]); NaN last as numpy sorts it.
void nearest(int n, const float* xs, const float* zs, float sx, float sz, int cap, std::vector<float>& d, const char* first,
             const float* cost,
             std::vector<int>& order) {
    d.resize(n);
    for (int i = 0; i < n; i++) d[i] = hypot32(xs[i] - sx, zs[i] - sz);
    order.resize(n);
    std::iota(order.begin(), order.end(), 0);
    auto less = [&](int a, int b) {
        if (first && first[a] != first[b]) return first[a] > first[b];   // those first (12-21), then nearest
        float da = d[a], db = d[b];
        bool na = da != da, nb = db != db;
        if (na != nb) return nb;
        if (!na && da != db) return da < db;
        return a < b;
    };
    if (n > cap && cost) {
        // examples.keep_dearest: past the cap the cheapest are left out, ties by token order; the kept stay in order
        std::sort(order.begin(), order.end(), less);
        std::vector<int> pos(n);
        for (int r = 0; r < n; r++) pos[order[r]] = r;
        std::vector<int> byc(order);
        std::stable_sort(byc.begin(), byc.end(), [&](int a, int b) { return cost[a] > cost[b]; });
        byc.resize(cap);
        std::sort(byc.begin(), byc.end(), [&](int a, int b) { return pos[a] < pos[b]; });
        order.swap(byc);
    } else if (n > cap) {
        std::partial_sort(order.begin(), order.begin() + cap, order.end(), less);
        order.resize(cap);
    } else {
        std::sort(order.begin(), order.end(), less);
    }
}

// One kind's tokens: the nearest CAP[k] of the candidates at (xs, zs), each row's kind and position written here,
// the rest by fill(candidate, row) which returns the token's uid.
template <class Fill>
void emit(Tokens& out, Kind k, const std::vector<float>& xs, const std::vector<float>& zs, float sx, float sz,
          std::vector<float>& d, std::vector<int>& order, Fill fill, const std::vector<char>* first = nullptr,
          const std::vector<float>* cost = nullptr) {
    nearest((int)xs.size(), xs.data(), zs.data(), sx, sz, CAP[k], d, first ? first->data() : nullptr,
            cost ? cost->data() : nullptr, order);
    int m = (int)order.size();
    out.count[k] = m;
    if (!m) return;
    size_t base = (size_t)out.T;
    out.T += m;
    out.tok.resize((size_t)out.T * F, 0.0f);
    out.tuid.resize((size_t)out.T, -1);
    for (int r = 0; r < m; r++) {
        int i = order[r];
        float* t = &out.tok[(base + r) * F];
        t[k] = 1.0f;
        float x = xs[i], z = zs[i];
        t[O_POS + 0] = x / 8192.0f;
        t[O_POS + 1] = z / 8192.0f;
        t[O_POS + 2] = (x - sx) / 4096.0f;
        t[O_POS + 3] = (z - sz) / 4096.0f;
        out.tuid[base + r] = fill(i, t);
    }
}

// First index in idx[lo, hi) whose row's frame (column 0 of table t) is above x (side="right") or at least x.
template <class Get>
int64_t bound(int64_t lo, int64_t hi, Get frame_of, double x, bool right) {
    while (lo < hi) {
        int64_t mid = (lo + hi) / 2;
        double fr = frame_of(mid);
        if (right ? fr <= x : fr < x) lo = mid + 1;
        else hi = mid;
    }
    return lo;
}

}  // namespace

void Tokenizer::init(const View& v) {
    ndef_ = (int)v.stats.rows();
    stat_.assign((size_t)ndef_ * NSTAT, 0.0f);
    is_builder_.assign(ndef_, 0);
    takes_orders_.assign(ndef_, 0);
    seen_for_.assign(ndef_, SEEN_STATIC);
    std::vector<float> own((size_t)ndef_ * RAW);
    for (int d = 0; d < ndef_; d++) {
        for (int j = 0; j < RAW; j++) {
            own[(size_t)d * RAW + j] = slog5(v.stats.at(d, j) * stat_scale(j));
            stat_[(size_t)d * NSTAT + j] = own[(size_t)d * RAW + j];
        }
        is_builder_[d] = v.stats.at(d, STAT_BUILDPOWER) > 0;
        takes_orders_[d] = is_builder_[d] || v.stats.at(d, STAT_SPEED) > 0;
        seen_for_[d] = v.stats.at(d, STAT_SPEED) > 0 ? SEEN_MOBILE : SEEN_STATIC;
    }
    if (ndef_ > 0) seen_for_[0] = SEEN_MOBILE;   // a radar dot of unknown type: sampled and forgotten as a unit
    opts_.assign(ndef_, {});
    for (auto& [b, d] : v.opts)
        if (b >= 0 && b < ndef_) opts_[b].push_back(d);
    // own[ds].mean(0): float32 rows summed in order from 0, then / count in float64; .max(0)
    for (int b = 0; b < ndef_; b++) {
        auto& ds = opts_[b];
        if (ds.empty()) continue;
        float* s = &stat_[(size_t)b * NSTAT];
        for (int j = 0; j < RAW; j++) {
            float acc = 0.0f, mx = -INF;
            for (int d : ds) {
                float x = d >= 0 && d < ndef_ ? own[(size_t)d * RAW + j] : 0.0f;
                acc += x;
                mx = std::max(mx, x);
            }
            s[RAW + j] = (float)((double)acc / (double)ds.size());
            s[2 * RAW + j] = mx;
        }
    }
    goes_out_.assign(ndef_, 0);
    for (int b = 0; b < ndef_; b++)
        if (v.stats.at(b, STAT_FACTORY) > 0)
            for (int d : opts_[b]) goes_out_[b] |= d >= 0 && d < ndef_ && v.stats.at(d, STAT_FLY) <= 0;
    hstep_ = v.hstep ? v.hstep : 64;
    hx_ = v.heights_nx;
    hz_ = v.heights_nz;
    heights_.assign(v.heights.begin(), v.heights.end());
    for (double& h : heights_)
        if (h != h) h = 0;
    climb_.clear();
    areas_.clear();
    share_.clear();
    // cells: heights in 512-elmo blocks (NaN past the edge), nanmean / nanmin / nanmax per block
    int hs = v.hstep ? v.hstep : 64;
    int k = std::max(1, CELL / hs);
    int hz = v.heights_nz, hx = v.heights_nx;
    int nz = (hz + k - 1) / k, nx = (hx + k - 1) / k;
    ncx_ = nx;
    cells_.assign((size_t)nz * nx * 5, 0.0f);
    std::vector<float> blk((size_t)k * k);
    for (int cz = 0; cz < nz; cz++) {
        for (int cx = 0; cx < nx; cx++) {
            int cnt = 0;
            float mn = INF, mx = -INF;
            for (int i = 0; i < k; i++) {
                for (int j = 0; j < k; j++) {
                    int z = cz * k + i, x = cx * k + j;
                    float h = (z < hz && x < hx) ? v.heights[(size_t)z * hx + x] : NaN;
                    if (h == h) {
                        cnt++;
                        mn = std::min(mn, h);
                        mx = std::max(mx, h);
                        blk[(size_t)i * k + j] = h;
                    } else {
                        blk[(size_t)i * k + j] = 0.0f;
                    }
                }
            }
            float* c = &cells_[((size_t)cz * nx + cx) * 5];
            c[0] = (float)((cx + 0.5) * CELL);
            c[1] = (float)((cz + 0.5) * CELL);
            c[2] = cnt ? (float)((double)pairwise_sum(blk.data(), (int64_t)k * k) / cnt) : NaN;
            c[3] = cnt ? mn : NaN;
            c[4] = cnt ? mx : NaN;
        }
    }
    ally_.clear();
    for (auto& [t, info] : v.teams) {
        if (t < 0) continue;
        if (t >= (int)ally_.size()) ally_.resize(t + 1, -1);
        ally_[t] = info.ally;
    }
    allies_ = v.allies;
    max_units_ = v.max_units;
    reset_rows();
}

const std::vector<float>& Tokenizer::climb_to(float sx, float sz) {
    for (auto& c : climb_)
        if (c.first.first == sx && c.first.second == sz) return c.second;
    std::vector<double> b(heights_.size(), std::numeric_limits<double>::infinity());
    if (!b.empty()) {
        const double far = hstep_ * std::sqrt(2.0);
        const int a = std::min(hz_ - 1, std::max(0, (int)std::floor(sz / hstep_))) * hx_ +
                      std::min(hx_ - 1, std::max(0, (int)std::floor(sx / hstep_)));
        typedef std::pair<double, int> P;
        std::priority_queue<P, std::vector<P>, std::greater<P>> todo;
        b[a] = 0;
        todo.push({0.0, a});
        while (!todo.empty()) {
            const P t = todo.top();
            todo.pop();
            if (t.first > b[t.second]) continue;
            const int z = t.second / hx_, x = t.second % hx_;
            for (int dz = -1; dz <= 1; dz++)
                for (int dx = -1; dx <= 1; dx++) {
                    if ((!dz && !dx) || z + dz < 0 || z + dz >= hz_ || x + dx < 0 || x + dx >= hx_) continue;
                    const int j = t.second + dz * hx_ + dx;
                    const double c = std::max(t.first, std::fabs(heights_[j] - heights_[t.second]) / (dz && dx ? far : (double)hstep_));
                    if (c < b[j]) {
                        b[j] = c;
                        todo.push({c, j});
                    }
                }
        }
    }
    std::vector<float> f(b.size());
    for (size_t i = 0; i < b.size(); i++) f[i] = (float)std::min(b[i], 1.0);
    climb_.push_back({{sx, sz}, std::move(f)});
    return climb_.back().second;
}

void Tokenizer::reset_rows() {
    fins_.clear();
    n_fin_ = 0;
    n_units_ = n_dead_ = n_queues_ = n_econ_ = n_orders_ = 0;
    start_.clear();
    has_start_.clear();
    eview_.assign(allies_.size(), {});
    estatic_.assign(allies_.size(), {});
    gone_.assign(allies_.size(), Gone{});
    saw_.assign(allies_.size(), {});
    air_.assign(allies_.size(), Air{});
    deaths_.clear();
    qidx_.clear();
    econ_by_team_.clear();
    lost_.clear();
    built_.clear();
    is_up_.clear();
    com_at_.clear();
    killed_.clear();
    last_row_.clear();
    dealt_.clear();
    hit_by_.clear();
    n_hits_ = 0;
    money_.clear();
    orders_by_team_.clear();
}

void Tokenizer::stamp_grow(int uid) {
    if (uid >= (int)stamp_.size()) {
        stamp_.resize(uid + 1024, 0);
        stamp2_.resize(uid + 1024, 0);
    }
}

void Tokenizer::update(const View& v) {
    int64_t nq = (int64_t)v.queues.size() / 5;
    if (v.units.rows() < n_units_ || v.dead.rows() < n_dead_ || v.hits.rows() < n_hits_ || nq < n_queues_ || v.econ.rows() < n_econ_ ||
        v.orders.rows() < n_orders_ || v.fin.rows() < n_fin_)
        reset_rows();
    int64_t nd = n_dead_;
    for (int64_t i = n_units_; i < v.units.rows(); i++) {
        const float* r = v.units.row(i);
        for (; nd < v.dead.rows() && v.dead.at(nd, 0) <= r[0]; nd++) take_death(v, v.dead.row(nd));
        for (; n_hits_ < v.hits.rows() && v.hits.at(n_hits_, 0) <= r[0]; n_hits_++) take_hit(v, v.hits.row(n_hits_));
        if ((int)r[1] >= 0) {
            if ((int)r[1] >= (int)last_row_.size()) last_row_.resize((int)r[1] + 1024, {-1, -1});
            auto& l = last_row_[(int)r[1]];
            l = {(int)i, l.first};
        }
        int team = (int)r[3];
        if (const int u = (int)r[1], d = (int)r[2]; r[9] >= 1 && r[8] > 0 && u >= 0 && team >= 0 && d >= 0 && d < ndef_) {      // examples.Game.past
            if (u >= (int)is_up_.size()) is_up_.resize(u + 1024, 0);
            if (team >= (int)built_.size()) built_.resize(team + 1), com_at_.resize(team + 1);
            if (!is_up_[u]) built_[team].push_back({r[0], v.stats.at(d, 0), sort_of(v, d)});
            is_up_[u] = 1;
            if (v.stats.at(d, STAT_COMMANDER) > 0) com_at_[team].push_back({r[0], r[4], r[5]});
        }
        if (r[0] == 0.0f && team >= 0) {  // the start position: the team's last frame-0 row
            if (team >= (int)start_.size()) {
                start_.resize(team + 1);
                has_start_.resize(team + 1, 0);
            }
            start_[team] = {r[4], r[5]};
            has_start_[team] = 1;
        }
        int al = ally_of(team);
        if (al >= 0) {
            int64_t sight = (int64_t)r[10];
            for (size_t a = 0; a < allies_.size(); a++)
                if (allies_[a] != al && ((sight >> (2 * a)) & 3) > 0) {
                    eview_[a].push_back((int)i);
                    if (const int k = looks(v, (int)r[2]), u = (int)r[1]; ((sight >> (2 * a)) & 1) > 0 && u >= 0 && k >= 0 && k < ndef_ && v.stats.at(k, STAT_FLY) > 0) {
                        Air& q = air_[a];
                        q.when.push_back(r[0]);
                        if (u >= (int)q.known.size()) q.known.resize(u + 1024, 0);
                        if (!q.known[u]) q.first.push_back({(double)r[0], (q.first.empty() ? 0.0 : q.first.back()[1]) + v.stats.at(k, 0)});
                        q.known[u] = 1;
                    }
                    const int64_t d = (int64_t)r[2];
                    if (!(d >= 0 && d < ndef_) || seen_for_[d] == SEEN_STATIC) estatic_[a].push_back((int)i);
                }
        }
        stamp_grow((int)r[1]);
    }
    for (; nd < v.dead.rows(); nd++) take_death(v, v.dead.row(nd));
    for (; n_hits_ < v.hits.rows(); n_hits_++) take_hit(v, v.hits.row(n_hits_));
    n_units_ = v.units.rows();
    for (int64_t i = n_dead_; i < v.dead.rows(); i++) {
        int uid = (int)v.dead.at(i, 1);
        if (uid < 0) continue;
        if (uid >= (int)deaths_.size()) deaths_.resize(uid + 1);
        auto& d = deaths_[uid];
        d.insert(std::upper_bound(d.begin(), d.end(), (int64_t)v.dead.at(i, 0)), (int64_t)v.dead.at(i, 0));
    }
    n_dead_ = v.dead.rows();
    for (int64_t i = n_queues_; i < nq; i++) {
        int64_t uid = v.queues[i * 5 + 1];
        if (uid < 0) continue;
        if (uid >= (int64_t)qidx_.size()) qidx_.resize(uid + 1);
        qidx_[uid].push_back((int)i);
    }
    n_queues_ = nq;
    auto by_team = [](const Table& t, int64_t from, std::vector<std::vector<int>>& idx) {
        for (int64_t i = from; i < t.rows(); i++) {
            int team = (int)t.at(i, 1);
            if (team < 0) continue;
            if (team >= (int)idx.size()) idx.resize(team + 1);
            idx[team].push_back((int)i);
        }
    };
    by_team(v.econ, n_econ_, econ_by_team_);
    if (money_.size() < econ_by_team_.size()) money_.resize(econ_by_team_.size());
    for (size_t t = 0; t < econ_by_team_.size(); t++)
        for (size_t i = money_[t].size(); i < econ_by_team_[t].size(); i++) {
            const float* e = v.econ.row(econ_by_team_[t][i]);
            std::array<double, 10> s{};
            if (i) s = money_[t][i - 1];
            for (int k = 0; k < 2; k++) {
                const double cur = e[2 + 5 * k], store = e[3 + 5 * k], pull = e[4 + 5 * k], inc = e[5 + 5 * k], exp = e[6 + 5 * k];
                s[5 * k] += inc;
                s[5 * k + 1] += exp;
                if (store > 0 && cur > 0.95 * store) s[5 * k + 2] += std::max(inc - exp, 0.0);
                s[5 * k + 3] += std::max(pull - exp, 0.0);
                s[5 * k + 4] += pull;
            }
            money_[t].push_back(s);
        }
    n_econ_ = v.econ.rows();
    for (int64_t i = n_fin_; i < v.fin.rows(); i++) fins_[(int)v.fin.at(i, 1)].push_back((int64_t)v.fin.at(i, 0));
    n_fin_ = v.fin.rows();
    by_team(v.orders, n_orders_, orders_by_team_);
    n_orders_ = v.orders.rows();
}

// examples.Game.died_between / queue_at: deaths keyed by (uid, frame), so a death ends only the rows before it.
bool Tokenizer::died_between(int uid, int64_t lo, int64_t hi) const {
    if (uid < 0 || uid >= (int)deaths_.size()) return false;
    const auto& d = deaths_[uid];
    auto it = std::lower_bound(d.begin(), d.end(), lo);
    return it != d.end() && *it <= hi;
}

int64_t Tokenizer::last_death_before(int uid, int64_t f) const {
    if (uid < 0 || uid >= (int)deaths_.size()) return -1;
    const auto& d = deaths_[uid];
    auto it = std::lower_bound(d.begin(), d.end(), f);
    return it == d.begin() ? -1 : *(it - 1);
}

static int sq128(double p, int n) { return std::min(std::max((int)std::floor(p / 128), 0), n - 1); }

// examples.Game.cover: the squares of 128 within reach of any (square x, square z, squares)
static std::vector<char> covered(const std::set<std::array<int, 3>>& from, int gx, int gz) {
    const int w = gx + 1;
    std::vector<int> edge((size_t)w * gz, 0);
    for (const auto& s : from)
        for (int dz = -s[2]; dz <= s[2]; dz++) {
            const int z = s[1] + dz;
            if (z < 0 || z >= gz) continue;
            const int half = (int)std::sqrt((double)(s[2] * s[2] - dz * dz));
            edge[(size_t)z * w + std::max(s[0] - half, 0)]++;
            edge[(size_t)z * w + std::min(s[0] + half + 1, gx)]--;
        }
    std::vector<char> on((size_t)gx * gz, 0);
    for (int z = 0; z < gz; z++)
        for (int x = 0, n = 0; x < gx; x++) {
            n += edge[(size_t)z * w + x];
            on[(size_t)z * gx + x] = n > 0;
        }
    return on;
}

// examples.gone_ticks, tick by tick up to f: a building of another ally team whose latest row for this one came
// before the tick, not gone since, with a finished unit of this ally team at the tick within GONE_SIGHT of its
// sight: looked at and not there. Ticks are taken once all of their rows are in (f >= the tick).
void Tokenizer::gone_upto(const View& v, int ai, int64_t f) {
    Gone& G = gone_[ai];
    const std::vector<int>& es = estatic_[ai];
    const int a = allies_[ai];
    auto ufr = [&](int64_t i) { return (double)v.units.at(i, 0); };
    std::vector<double> fx, fz, fr2;
    const int gx = (int)(v.size_x / 128) + 1, gz = (int)(v.size_z / 128) + 1;
    if (saw_[ai].empty()) saw_[ai].assign((size_t)gx * gz, -1);
    for (; G.next <= f; G.next += 300) {
        const int64_t t = G.next;
        for (; G.p < es.size() && (int64_t)v.units.at(es[G.p], 0) <= t; G.p++) {
            const float* r = v.units.row(es[G.p]);
            const int uid = (int)r[1];
            if (uid < 0) continue;
            if (uid >= (int)G.last_fr.size()) {
                const size_t n = (size_t)uid + 1024;
                G.last_fr.resize(n, -1);
                G.lx.resize(n, 0);
                G.lz.resize(n, 0);
                G.done.resize(n, 0);
                G.ticks.resize(n);
            }
            if (G.last_fr[uid] < 0) G.active.push_back(uid);
            G.last_fr[uid] = (int64_t)r[0];
            G.lx[uid] = r[4];
            G.lz[uid] = r[5];
            G.done[uid] = 0;
        }
        const int64_t lo = bound(0, v.units.rows(), ufr, (double)t, false);
        const int64_t hi = bound(lo, v.units.rows(), ufr, (double)t, true);
        fx.clear();
        fz.clear();
        fr2.clear();
        std::set<std::array<int, 3>> eyes;
        for (int64_t i = lo; i < hi; i++) {
            const float* r = v.units.row(i);
            const int64_t d = (int64_t)r[2];
            if (ally_of((int)r[3]) != a || !(r[9] >= 1) || d < 0 || d >= ndef_) continue;
            const double rr = (double)v.stats.at(d, STAT_SIGHT) * GONE_SIGHT;
            fx.push_back(r[4]);
            fz.push_back(r[5]);
            fr2.push_back(rr * rr);
            if (const int far = (int)std::floor((double)v.stats.at(d, STAT_SIGHT) / 128); far > 0) eyes.insert({sq128(r[4], gx), sq128(r[5], gz), far});
        }
        const std::vector<char> on = covered(eyes, gx, gz);
        for (size_t i = 0; i < on.size(); i++)
            if (on[i]) saw_[ai][i] = (int)(t / 300);
        if (fx.empty()) continue;
        for (int uid : G.active) {
            if (G.done[uid] || G.last_fr[uid] >= t) continue;
            for (size_t j = 0; j < fx.size(); j++) {
                const double dx = G.lx[uid] - fx[j], dz = G.lz[uid] - fz[j];
                if (dx * dx + dz * dz < fr2[j]) {
                    G.ticks[uid].push_back(t);
                    G.done[uid] = 1;
                    break;
                }
            }
        }
    }
}

bool Tokenizer::uncovered(int ai, int uid, int64_t since, int64_t f) const {
    const Gone& G = gone_[ai];
    if (uid < 0 || uid >= (int)G.ticks.size()) return true;
    const auto& tk = G.ticks[uid];
    auto it = std::upper_bound(tk.begin(), tk.end(), since);
    return it == tk.end() || *it > f;
}

void Tokenizer::build(const View& v, int team, int frame, int nprev, Tokens& out) {
    update(v);
    out.T = 0;
    out.tok.clear();
    out.tuid.clear();
    out.qitem.clear();
    for (int& c : out.count) c = 0;
    guns_.clear();
    foes_.clear();
    near_foes_.clear();
    const int f = frame;
    hits_on_.clear();
    for (int64_t i = n_hits_ - 1; i >= 0 && v.hits.at(i, 0) > f - 1 - 330; i--)         // examples.HIT_BACK
        if (v.hits.at(i, 0) <= f - 1) hits_on_[(int)v.hits.at(i, 2)].push_back(i);
    float sx, sz;
    if (team >= 0 && team < (int)has_start_.size() && has_start_[team]) {
        sx = start_[team].first;
        sz = start_[team].second;
    } else {  // size / 2, a Python float, used as float32
        sx = (float)(v.size_x / 2.0);
        sz = (float)(v.size_z / 2.0);
    }
    const int a = ally_of(team);
    const float* stat0 = stat_.data();
    auto stat_of = [&](double def) -> const float* {
        int64_t d = (int64_t)def;
        return d >= 0 && d < ndef_ ? stat0 + (size_t)d * NSTAT : nullptr;
    };

    // ---- snapshot(f - 1): every unit's latest row in (f - 301, f - 1], not dead since that row, by uid ----
    const int fs = f - 1;
    auto ufr = [&](int64_t i) { return (double)v.units.at(i, 0); };
    int64_t lo = bound(0, v.units.rows(), ufr, fs - 300, true), hi = bound(lo, v.units.rows(), ufr, fs, true);
    if (++cur_ == 0) {
        std::fill(stamp_.begin(), stamp_.end(), 0);
        std::fill(stamp2_.begin(), stamp2_.end(), 0);
        cur_ = 1;
    }
    snap_.clear();
    for (int64_t i = hi - 1; i >= lo; i--) {
        int uid = (int)v.units.at(i, 1);
        if (uid < 0 || uid >= (int)stamp_.size() || stamp_[uid] == cur_) continue;
        stamp_[uid] = cur_;
        if (v.units.at(i, 8) <= 0 && v.units.at(i, 9) >= 1) continue;      // dead, its death still playing (12-23)
        if (died_between(uid, (int64_t)v.units.at(i, 0), fs)) continue;
        snap_.push_back((int)i);
    }
    std::sort(snap_.begin(), snap_.end(), [&](int x, int y) { return v.units.at(x, 1) < v.units.at(y, 1); });

    // ---- own and allied units ----
    float mine = 0.0f;   // examples: a player sees his own units' fire and move state, not his allies'
    // examples.queue_facts: the last order's units (same frame and command), and per builder its queue's length and end
    std::vector<int> last_order;
    if (team >= 0 && team < (int)orders_by_team_.size()) {
        const auto& his = orders_by_team_[team];
        const int end = std::min<int>(std::max(nprev, 0), (int)his.size());
        for (int i = end - 1; i >= 0; i--) {
            const float *o = v.orders.row(his[i]), *l = v.orders.row(his[end - 1]);
            if (o[0] != l[0]) break;
            if (o[4] == l[4] && !hide_history) last_order.push_back((int)o[2]);
        }
    }
    std::map<int, int> told;      // build orders of the last minute, by unit
    if (!hide_history && team >= 0 && team < (int)orders_by_team_.size()) {
        const auto& his = orders_by_team_[team];
        for (int i = std::min<int>(std::max(nprev, 0), (int)his.size()) - 1; i >= 0 && v.orders.at(his[i], 0) > f - 60 * FPS; i--)
            if (v.orders.at(his[i], 4) < 0) told[(int)v.orders.at(his[i], 2)]++;
    }
    std::map<int, const float*> repeats;       // the last repeat order of each before f
    for (int64_t i = 0; i < v.repeats.rows() && v.repeats.at(i, 0) < f; i++) repeats[(int)v.repeats.at(i, 1)] = v.repeats.row(i);
    auto done_since = [&](const float* r) {      // a building finished since its row
        const int d = (int)r[2];
        if (r[9] < 1 && d >= 0 && d < ndef_ && v.stats.at(d, STAT_SPEED) <= 0)
            if (auto fi = fins_.find((int)r[1]); fi != fins_.end())
                for (int64_t at : fi->second)
                    if (at >= (int64_t)r[0] && at <= fs) return true;
        return false;
    };
    // examples.Game.works: {lab uid: 0.1 + 0.9 x how far the unit it is making is built}
    std::map<int, double> works;
    {
        std::vector<const float*> labs;
        auto stat = [&](const float* r, int c) { const int d = (int)r[2]; return d >= 0 && d < ndef_ ? v.stats.at(d, c) : 0.0f; };
        for (int row : snap_) {
            const float* r = v.units.row(row);
            if ((int)r[3] == team && stat(r, STAT_FACTORY) > 0 && (r[9] >= 1 || done_since(r))) labs.push_back(r);
        }
        for (int row : snap_) {
            const float* r = v.units.row(row);
            if (labs.empty() || (int)r[3] != team || r[9] >= 1 || stat(r, STAT_SPEED) <= 0) continue;
            const float* best = nullptr;
            float least = 0;
            for (const float* l : labs) {
                const float away = std::max(std::fabs(l[4] - r[4]), std::fabs(l[5] - r[5]));
                if (!best || away < least) { best = l; least = away; }
            }
            if (least > 96) continue;     // examples.WORKS_NEAR
            double& w = works[(int)best[1]];
            w = std::max(w, 0.1 + 0.9 * (double)r[9]);
        }
    }
    auto works_of = [&](int uid) { auto it = works.find(uid); return it == works.end() ? 0.0f : (float)it->second; };
    // examples.Game.present: what the side's moving units were ordered since their rows (one a second)
    present_.clear();
    if (team >= 0 && team < (int)orders_by_team_.size()) {
        const auto& his = orders_by_team_[team];
        const int end = std::min<int>(std::max(nprev, 0), (int)his.size());
        int s = end;
        while (s > 0 && v.orders.at(his[s - 1], 0) >= f - 301) s--;
        std::map<int, const float*> rows;
        if (s < end)
            for (int row : snap_) {
                const float* r = v.units.row(row);
                const int d = (int)r[2];
                if ((int)r[3] == team && d >= 0 && d < ndef_ && v.stats.at(d, STAT_SPEED) > 0) rows[(int)r[1]] = r;
            }
        for (int i = s; i < end; i++) {
            const float* o = v.orders.row(his[i]);
            const auto it = rows.find((int)o[2]);
            if (it == rows.end() || o[0] < it->second[0] || o[0] > f) continue;
            const float* r = it->second;
            auto& w = present_[(int)o[2]];
            if (w[1] != r[1] || w[0] != r[0]) std::copy(r, r + 23, w.begin());
            w[18] = o[0];
            const int cmd = (int)o[4], np = (int)o[16], mods = (int)o[5];
            static const std::set<int> PRESENT = {10, 15, 16, 20, 21, 25, 40, 90, 105, 125, 130};
            if ((mods & 12) || !(cmd == 0 || (cmd < 0 && np >= 3) || (PRESENT.count(cmd) && np >= 1)) || ((mods & 1) && w[11] != -1)) continue;
            w[11] = cmd == 0 ? -1.0f : (float)cmd;
            w[12] = np >= 3 ? o[8] : -1.0f;
            w[13] = np >= 3 ? o[10] : -1.0f;
            if (cmd != 0) w[19] = -1;
        }
    }
    auto unit_fill = [&](int row, float* t) -> int64_t {
        const float* r = as_told(v.units.row(row));
        if (const float* s = stat_of(r[2])) std::copy(s, s + NSTAT, t + O_STAT);
        t[O_HP + 0] = r[8];
        t[O_HP + 1] = r[9];
        const int fd = (int)r[2], uid_ = (int)r[1];
        if (done_since(r)) t[O_HP + 0] = t[O_HP + 1] = 1.0f;
        t[O_HP + 2] = r[6] / 5.0f;
        t[O_HP + 3] = r[7] / 5.0f;
        t[O_CMD + cmd_bucket(mine > 0 ? r[11] : -1.0f)] = 1.0f;     // an ally's orders: not told in play, so never shown
        t[O_TX + 0] = mine > 0 && r[12] >= 0 && r[12] < POS_MAX ? (r[12] - sx) / 4096.0f : 0.0f;   // off every map: none
        t[O_TX + 1] = mine > 0 && r[13] >= 0 && r[13] < POS_MAX ? (r[13] - sz) / 4096.0f : 0.0f;
        if (mine > 0) {
            float n = 0, ex = r[4], ez = r[5];
            if (fd >= 0 && fd < ndef_ && is_builder_[fd]) {
                if (auto it = repeats.find(uid_); it != repeats.end())
                    t[O_QUEUE] = it->second[2] > 0 && last_death_before(uid_, f) < (int64_t)it->second[0] ? 1.0f : 0.0f;
                if (auto it = told.find(uid_); it != told.end()) t[O_QUEUE + 3] = slog5((float)it->second);
            }
            if (fd >= 0 && fd < ndef_ && is_builder_[fd] && uid_ >= 0 && uid_ < (int)qidx_.size() && !qidx_[uid_].empty()) {
                const auto& ix = qidx_[uid_];
                auto it = std::partition_point(ix.begin(), ix.end(), [&](int i) { return v.queues[(size_t)i * 5] < f; });
                if (it != ix.begin() && v.queues[(size_t)(*(it - 1)) * 5] > last_death_before(uid_, f)) {
                    const int64_t* qr = &v.queues[(size_t)(*(it - 1)) * 5];
                    n = (float)qr[2];
                    std::set<float> kinds;
                    double way = 0, px = r[4], pz = r[5];
                    for (int64_t w = qr[3]; w < qr[3] + qr[4]; w++) {
                        const float* q = v.qitems.row(w);
                        if (q[0] < 0) kinds.insert(q[0]);
                        if (q[1] == 0 || q[2] == 0 || std::fabs(q[1]) >= POS_MAX || std::fabs(q[2]) >= POS_MAX) continue;
                        way += std::hypot(q[1] - px, q[2] - pz);
                        px = q[1];
                        pz = q[2];
                    }
                    t[O_QUEUE + 1] = std::min((float)kinds.size(), 8.0f) / 8.0f;
                    t[O_QUEUE + 2] = (float)std::min(way / 8192.0, 2.0);
                    for (int64_t w = qr[3] + qr[4] - 1; w >= qr[3]; w--) {
                        const float* q = v.qitems.row(w);
                        if (q[1] != 0 && q[2] != 0 && std::fabs(q[1]) < POS_MAX && std::fabs(q[2]) < POS_MAX) {
                            ex = q[1];
                            ez = q[2];
                            break;
                        }
                    }
                }
            }
            t[O_WORKS] = works_of(uid_);
            t[O_NEW + 7] = slog5(n);
            t[O_NEW + 8] = (ex - sx) / 4096.0f;
            t[O_NEW + 9] = (ez - sz) / 4096.0f;
            t[O_NEW + 10] = std::find(last_order.begin(), last_order.end(), uid_) != last_order.end() ? 1.0f : 0.0f;
        }
        t[O_EXTRA + 0] = r[14] / 2.0f * mine;
        t[O_EXTRA + 1] = r[15] / 2.0f * mine;
        t[O_EXTRA + 2] = r[16];
        if (mine > 0) hurt(v, r, done_since(r) ? 1.0 : (double)r[8], (int)r[2], fs, -1, t + O_HIT)      /* finished since its row: whole */;
        t[O_EXTRA + 3] = mine;
        t[O_FLY] = r[17] * mine;
        // examples.idle_cols, in double: the unit's seconds since its last order (NEVER_ORDERED_S if none), seconds idle
        const double since = r[18] >= 0 ? (f - (double)r[18]) / 30.0 : 600.0;
        const double idle = r[19] >= 0 ? (f - (double)r[19]) / 30.0 : 0.0;
        t[O_IDLE + 0] = (float)(std::log1p(std::max(since, 0.0)) / 5.0) * mine;
        t[O_IDLE + 1] = (float)(std::log1p(std::max(idle, 0.0)) / 5.0) * mine;
        const int ud = (int)r[2];
        if (mine > 0 && ud >= 0 && ud < ndef_ && v.stats.at(ud, STAT_SPEED) > 0)
            for (int k = 0; k < 2; k++) t[O_NEW + k] = r[20 + k] < 0 ? 1.0f : std::min(r[20 + k], 512.0f) / 512.0f;
        if (r[22] >= 0) {
            t[O_NEW + 2] = FACE_DIR[(int)r[22] & 3][0];
            t[O_NEW + 3] = FACE_DIR[(int)r[22] & 3][1];
        }
        return (int64_t)r[1];
    };
    for (Kind k : {K_OWN, K_ALLY}) {
        mine = k == K_OWN ? 1.0f : 0.0f;
        sel_.clear();
        xs_.clear();
        zs_.clear();
        first_.clear();
        cost_.clear();
        for (int row : snap_) {
            int t = (int)v.units.at(row, 3);
            bool in = k == K_OWN ? t == team : (ally_of(t) == a && t != team);
            if (!in) continue;
            sel_.push_back(row);
            xs_.push_back(v.units.at(row, 4));
            zs_.push_back(v.units.at(row, 5));
            const int def = (int)v.units.at(row, 2);
            first_.push_back(def >= 0 && def < ndef_ ? takes_orders_[def] : 0);
            cost_.push_back(def >= 0 && def < ndef_ ? v.stats.at(def, 0) : 0.0f);   // metal
        }
        emit(out, k, xs_, zs_, sx, sz, fx_, order_, [&](int i, float* t) { return unit_fill(sel_[i], t); }, &first_,
             &cost_);
    }

    // ---- enemies(f - 1): five minutes of rows the ally team saw or had on radar, latest per uid ----
    int ai = -1;
    for (size_t i = 0; i < allies_.size(); i++)
        if (allies_[i] == a) ai = (int)i;
    if (ai >= 0) {
        const int bit = 2 * ai;
        const std::vector<int>& ev = eview_[ai];
        auto efr = [&](int64_t i) { return (double)v.units.at(ev[i], 0); };
        int64_t ehi = bound(0, (int64_t)ev.size(), efr, fs, true);
        int64_t elo = bound(0, ehi, efr, (double)fs - 300 * FPS, false);
        if (++cur_ == 0) {
            std::fill(stamp_.begin(), stamp_.end(), 0);
            std::fill(stamp2_.begin(), stamp2_.end(), 0);
            cur_ = 1;
        }
        tmp_.clear();
        for (int64_t i = ehi - 1; i >= elo; i--) {
            const float* r = v.units.row(ev[i]);
            int uid = (int)r[1];
            if (uid < 0 || uid >= (int)stamp_.size()) continue;
            if (stamp_[uid] != cur_) {
                stamp_[uid] = cur_;
                tmp_.push_back(ev[i]);
            }
            if ((((int64_t)r[10] >> bit) & 1) > 0) stamp2_[uid] = cur_;  // in sight once: its type is known
        }
        // buildings seen only before the five minutes: remembered until seen dying or looked at and not there (12-22)
        gone_upto(v, ai, fs);
        {
            const std::vector<int>& es = estatic_[ai];
            auto sfr = [&](int64_t i) { return (double)v.units.at(es[i], 0); };
            const int64_t oend = bound(0, (int64_t)es.size(), sfr, (double)fs - 300 * FPS, false);
            for (int64_t i = oend - 1; i >= 0; i--) {
                const float* r = v.units.row(es[i]);
                int uid = (int)r[1];
                if (uid < 0 || uid >= (int)stamp_.size()) continue;
                if (stamp_[uid] != cur_) {
                    stamp_[uid] = cur_;
                    tmp_.push_back(es[i]);
                }
                if ((((int64_t)r[10] >> bit) & 1) > 0) stamp2_[uid] = cur_;
            }
        }
        std::sort(tmp_.begin(), tmp_.end(), [&](int x, int y) { return v.units.at(x, 1) < v.units.at(y, 1); });
        // seen now: the last row in sight or on radar is the latest sample (per its type's cadence); one that died
        // while seen is gone, one that died out of sight stays remembered
        const float ffs = (float)fs;
        auto per_of = [&](const float* r) {
            int64_t d = (int64_t)r[2];
            return d >= 0 && d < ndef_ ? seen_for_[d] : SEEN_STATIC;
        };
        tmp_.erase(std::remove_if(tmp_.begin(), tmp_.end(), [&](int row) {
                       const float* r = v.units.row(row);
                       const int64_t fr = (int64_t)r[0];
                       return died_between((int)r[1], fr, std::min<int64_t>(fr + per_of(r), fs));
                   }), tmp_.end());
        auto now_of = [&](const float* r) { return (double)r[0] >= (double)fs - per_of(r); };
        tmp_.erase(std::remove_if(tmp_.begin(), tmp_.end(), [&](int row) {
                       const float* r = v.units.row(row);
                       if (per_of(r) != SEEN_STATIC || now_of(r)) return false;
                       return !uncovered(ai, (int)r[1], (int64_t)r[0], fs);
                   }), tmp_.end());
        for (int row : tmp_) {          // examples.record: what is known of the enemy
            const float* r = v.units.row(row);
            near_foes_.push_back({r[4], r[5], now_of(r) ? 0.0 : ((double)fs - r[0]) / FPS});
            const int def = looks(v, (int)r[2]);
            if (stamp2_[(int)r[1]] == cur_ && def >= 0 && def < ndef_)
                foes_.push_back({row, def, now_of(r) ? 0.0 : ((double)fs - r[0]) / FPS});
        }
        for (int row : tmp_) {          // examples.danger: the guns
            const float* r = v.units.row(row);
            const int def = looks(v, (int)r[2]);
            if (stamp2_[(int)r[1]] != cur_ || def < 0 || def >= ndef_) continue;
            const double g = v.stats.at(def, STAT_GROUND_DPS), aa = v.stats.at(def, STAT_AA_DPS), sp = v.stats.at(def, STAT_SPEED);
            if (g <= 0 && aa <= 0) continue;
            if (sp > 0 && !now_of(r) && ((double)fs - r[0]) / 30.0 > 10.0) continue;
            if ((((int64_t)r[10] >> bit) & 1) > 0 && r[9] < 1) continue;
            const double reach = v.stats.at(def, STAT_RANGE), ar = v.stats.at(def, STAT_AA_RANGE);
            guns_.push_back({r[4], r[5], g, reach, aa, ar > 0 ? ar : reach, std::max(sp, 0.0)});
        }
        for (Kind k : {K_ENEMY, K_ENEMY_MEM}) {
            sel_.clear();
            xs_.clear();
            zs_.clear();
            cost_.clear();
            for (int row : tmp_) {
                if (now_of(v.units.row(row)) != (k == K_ENEMY)) continue;
                sel_.push_back(row);
                xs_.push_back(v.units.at(row, 4));
                zs_.push_back(v.units.at(row, 5));
                const int def = looks(v, (int)v.units.at(row, 2));    // a radar dot of unknown type costs 0
                const bool known = stamp2_[(int)v.units.at(row, 1)] == cur_;
                cost_.push_back(known && def >= 0 && def < ndef_ ? v.stats.at(def, 0) : 0.0f);
            }
            emit(out, k, xs_, zs_, sx, sz, fx_, order_, [&](int i, float* t) -> int64_t {
                const float* r = v.units.row(sel_[i]);
                int uid = (int)r[1];
                bool known = stamp2_[uid] == cur_;
                bool now = now_of(r);
                bool insight = now && ((((int64_t)r[10] >> bit) & 1) > 0);
                if (known)
                    if (const float* s = stat_of(looks(v, (int)r[2]))) std::copy(s, s + NSTAT, t + O_STAT);   // a decoy: what it imitates
                if (insight) {           // health and build progress: only in sight now
                    t[O_HP + 0] = r[8];
                    t[O_HP + 1] = r[9];
                }
                if ((((int64_t)r[10] >> bit) & 1) > 0) {   // how it moved when last seen: kept while remembered
                    t[O_HP + 2] = r[6] / 5.0f;
                    t[O_HP + 3] = r[7] / 5.0f;
                }
                if (insight) hurt(v, r, r[8], looks(v, (int)r[2]), fs, team, t + O_HIT);      // what our own fire does to it
                float age = now ? 0.0f : (ffs - r[0]) / 30.0f;
                t[O_AGE] = age / 60.0f;
                t[O_CMD + 0] = 1.0f;  // an enemy's orders are not seen, only where it goes
                t[O_INS + 0] = insight ? 1.0f : 0.0f;
                t[O_INS + 1] = insight ? 0.0f : 1.0f;
                return (int64_t)r[1];
            }, nullptr, &cost_);
        }
    }

    // ---- features alive at f; one that came after the start only if within 500 of an own or allied unit ----
    {
        const Table& fe = v.feats;
        const int64_t nf = fe.rows();
        sel_.clear();
        xs_.clear();
        zs_.clear();
        // friends = the snapshot's own and allied units; a 512 grid over them for the 500-elmo test
        tmp_.clear();
        for (int row : snap_)
            if (ally_of((int)v.units.at(row, 3)) == a) tmp_.push_back(row);
        const bool have_friends = !tmp_.empty();
        int gx = 0, gz = 0;
        std::vector<int> head, next;
        auto cell_of = [](float p, int n) {
            double c = std::floor((double)p / CELL);
            return (int)std::min<double>(std::max<double>(c, 0), n - 1);
        };
        bool grid = false;
        first_.clear();
        cost_.clear();
        for (int64_t i = 0; i < nf; i++) {
            const float* r = fe.row(i);
            bool alive = r[5] <= (float)f && r[6] > (float)f && ((r[3] + r[4]) > 0 || r[5] == 0);     // worth nothing, there from the start: a vent
            if (!alive) continue;
            if (have_friends && r[5] > 0) {
                if (!grid) {
                    gx = std::max(1, (int)std::ceil(v.size_x / CELL));
                    gz = std::max(1, (int)std::ceil(v.size_z / CELL));
                    head.assign((size_t)gx * gz, -1);
                    next.assign(tmp_.size(), -1);
                    for (size_t j = 0; j < tmp_.size(); j++) {
                        int c = cell_of(v.units.at(tmp_[j], 5), gz) * gx + cell_of(v.units.at(tmp_[j], 4), gx);
                        next[j] = head[c];
                        head[c] = (int)j;
                    }
                    grid = true;
                }
                int cx = cell_of(r[1], gx), cz = cell_of(r[2], gz);
                bool near = false;
                for (int z = std::max(0, cz - 1); z <= std::min(gz - 1, cz + 1) && !near; z++)
                    for (int x = std::max(0, cx - 1); x <= std::min(gx - 1, cx + 1) && !near; x++)
                        for (int j = head[(size_t)z * gx + x]; j >= 0 && !near; j = next[j]) {
                            const float* u = v.units.row(tmp_[j]);
                            near = hypot32(r[1] - u[4], r[2] - u[5]) < 500.0f;
                        }
                if (!near) continue;
            }
            sel_.push_back((int)i);
            first_.push_back(r[5] > 0 ? 1 : 0);   // wrecks (made in the game) before map features (12-21)
            cost_.push_back(r[3] + r[4]);   // what reclaiming it gives
            xs_.push_back(r[1]);
            zs_.push_back(r[2]);
        }
        emit(out, K_FEATURE, xs_, zs_, sx, sz, fx_, order_, [&](int i, float* t) -> int64_t {
            const float* r = fe.row(sel_[i]);
            t[O_EXTRA + 0] = slog5(r[3]);
            t[O_EXTRA + 1] = slog5(r[4]);
            t[O_EXTRA + 2] = r[3] + r[4] <= 0 ? 1.0f : 0.0f;
            return (int64_t)(r[0] + (float)max_units_);
        }, &first_, &cost_);
    }

    // ---- metal spots ----
    xs_.clear();
    zs_.clear();
    for (int64_t i = 0; i < v.spots.rows(); i++) {
        xs_.push_back(v.spots.at(i, 0));
        zs_.push_back(v.spots.at(i, 1));
    }
    const std::vector<float>& climb = climb_to(sx, sz);
    emit(out, K_SPOT, xs_, zs_, sx, sz, fx_, order_, [&](int i, float* t) -> int64_t {
        if (!climb.empty())
            t[O_NEW + 4] = climb[(size_t)std::min(hz_ - 1, std::max(0, (int)(v.spots.at(i, 1) / hstep_))) * hx_ +
                                 std::min(hx_ - 1, std::max(0, (int)(v.spots.at(i, 0) / hstep_)))];
        return -1;
    });

    // ---- map cells: heights / 500 (in float64, then float32), below water ----
    xs_.clear();
    zs_.clear();
    for (int i = 0; i < ncells(); i++) {
        xs_.push_back(cells_[(size_t)i * 5]);
        zs_.push_back(cells_[(size_t)i * 5 + 1]);
    }
    emit(out, K_CELL, xs_, zs_, sx, sz, fx_, order_, [&](int i, float* t) -> int64_t {
        const float* c = &cells_[(size_t)i * 5];
        for (int j = 0; j < 3; j++) t[O_EXTRA + j] = c[2 + j] == c[2 + j] ? (float)((double)c[2 + j] / 500.0) : 0.0f;
        t[O_EXTRA + 3] = c[3] < 0 ? 1.0f : 0.0f;
        const int k = std::max(1, CELL / hstep_);
        float least = 1.0f;       // its easiest square's
        for (int z = i / ncx_ * k; z < std::min(hz_, (i / ncx_ + 1) * k); z++)
            for (int x = i % ncx_ * k; x < std::min(hx_, (i % ncx_ + 1) * k); x++) least = std::min(least, climb[(size_t)z * hx_ + x]);
        t[O_NEW + 4] = least;
        return -10 - (int64_t)i;
    });

    // ---- history: the team's last 24 gestures before this order (examples.history_gestures): rows grouped as
    // examples.gesture_key does, consecutive, found in the last HISTORY_ROWS rows; one token each ----
    {
        struct G { int first; float ux, uz, cx, cz, n, diag; };
        std::vector<G> gs;
        xs_.clear();
        zs_.clear();
        if (team >= 0 && team < (int)orders_by_team_.size()) {
            const auto& mine = orders_by_team_[team];
            const int end = hide_history ? 0 : std::min<int>(std::max(nprev, 0), (int)mine.size());
            const int beg = std::max(0, end - HISTORY_ROWS);
            auto keyed = [](const float* r) { return r[16] < 3 || r[4] == 1; };
            auto same = [&](const float* a, const float* b) {
                if (a[0] != b[0] || a[4] != b[4] || a[5] != b[5] || std::min(a[16], 3.f) != std::min(b[16], 3.f))
                    return false;
                const float ka = keyed(a) ? 1.f : 0.f, kb = keyed(b) ? 1.f : 0.f;
                for (int j = 8; j < 16; j++)
                    if (a[j] * ka != b[j] * kb) return false;
                return true;
            };
            std::vector<int> starts;
            for (int i = beg; i < end; i++)
                if (i == beg || !same(v.orders.row(mine[i]), v.orders.row(mine[i - 1]))) starts.push_back(i);
            const size_t keep = std::min<size_t>(starts.size(), (size_t)CAP[K_HISTORY]);
            for (size_t s = starts.size() - keep; s < starts.size(); s++) {
                const int a = starts[s], b = s + 1 < starts.size() ? starts[s + 1] : end;
                double su = 0, sv = 0;
                float x0 = 0, x1 = 0, z0 = 0, z1 = 0;
                for (int i = a; i < b; i++) {
                    const float* r = v.orders.row(mine[i]);
                    su += r[6];
                    sv += r[7];
                    const float px = r[16] >= 3 ? r[8] : r[6], pz = r[16] >= 3 ? r[10] : r[7];
                    if (i == a || px < x0) x0 = px;
                    if (i == a || px > x1) x1 = px;
                    if (i == a || pz < z0) z0 = pz;
                    if (i == a || pz > z1) z1 = pz;
                }
                const int n = b - a;
                G g{mine[a], (float)(su / n), (float)(sv / n), (x0 + x1) / 2, (z0 + z1) / 2, (float)n,
                    std::hypot(x1 - x0, z1 - z0)};
                gs.push_back(g);
                xs_.push_back(g.cx);
                zs_.push_back(g.cz);
            }
        }
        const float ff = (float)f;
        emit(out, K_HISTORY, xs_, zs_, sx, sz, fx_, order_, [&](int i, float* t) -> int64_t {
            const G& g = gs[i];
            const float* r = v.orders.row(g.first);
            if (r[4] < 0)
                if (const float* s = stat_of(-r[4])) std::copy(s, s + NSTAT, t + O_STAT);
            t[O_AGE] = (float)(std::log1p(10.0 * ((double)ff - (double)r[0]) / 30.0) / 5.0);
            t[O_CMD + cmd_bucket(r[4])] = 1.0f;
            t[O_TX + 0] = (g.ux - sx) / 4096.0f;
            t[O_TX + 1] = (g.uz - sz) / 4096.0f;
            double m = r[5];
            t[O_EXTRA + 0] = (float)(m - 2 * std::floor(m / 2));
            double m2 = std::floor(m / 2), m4 = std::floor(m / 4);
            t[O_EXTRA + 1] = (float)(m2 - 2 * std::floor(m2 / 2));
            t[O_EXTRA + 2] = (float)(m4 - 2 * std::floor(m4 / 2));
            double m16 = std::floor(m / 16);     // right-click: on a lab, the order took units out (12-21)
            double m8 = std::floor(m / 8);       // space held: put at the queue's front (examples.front_orders)
            t[O_EXTRA + 3] = (float)(m16 - 2 * std::floor(m16 / 2) + 2 * (m8 - 2 * std::floor(m8 / 2)));
            t[O_INS + 0] = slog5(g.n);           // how many rows (units, buildings) the gesture had
            t[O_INS + 1] = g.diag / 4096.0f;     // how far its points spread
            return -1;
        });
    }

    std::vector<Planned> planned;
    // ---- queues: every step of each own builder's latest queue strictly before f (examples.queue_runs); a building
    // several builders have queued once; then the ways out of factories, standing and planned ----
    {
        struct Q { float cmd, x, z, j, rx, rz; int64_t tuid; int64_t item; float n, many; int face; float share; bool out; float works; };
        std::vector<Q> q;
        typedef std::tuple<int64_t, int64_t, int64_t> Key;
        std::map<Key, int> face_of, at;
        if (team >= 0 && team < (int)orders_by_team_.size()) {
            const auto& mine_ = orders_by_team_[team];
            const int end = std::min<int>(std::max(nprev, 0), (int)mine_.size());
            for (int i = std::max(0, end - 4096); i < end; i++) {      // examples.FACE_ROWS
                const float* o = v.orders.row(mine_[i]);
                if (o[4] < 0 && o[16] >= 4) face_of[Key((int64_t)o[4], (int64_t)o[8], (int64_t)o[10])] = (int)o[11] & 3;
            }
        }
        struct Lab { int def; float x, z; int face; };
        std::vector<Lab> labs;
        for (int row : snap_) {
            const float* r = v.units.row(row);
            if ((int)r[3] != team) continue;
            int def = (int)r[2];
            if (def < 0 || def >= ndef_) continue;
            if (goes_out_[def] && r[22] >= 0) labs.push_back({def, r[4], r[5], (int)r[22] & 3});
            if (!is_builder_[def]) continue;
            int uid = (int)r[1];
            if (uid < 0 || uid >= (int)qidx_.size() || qidx_[uid].empty()) continue;
            const auto& ix = qidx_[uid];
            // queue rows are in frame order: the last with frame < f, if it is after the uid's last death before f
            // (rows from before belong to an earlier unit with the same id)
            auto it = std::partition_point(ix.begin(), ix.end(), [&](int i) { return v.queues[(size_t)i * 5] < f; });
            if (it == ix.begin() || v.queues[(size_t)(*(it - 1)) * 5] <= last_death_before(uid, f)) continue;
            const int64_t* qr = &v.queues[(size_t)(*(it - 1)) * 5];
            const int64_t s = qr[3], cnt = qr[4];
            int64_t j = -1;     // the step; the same unit several times in a row in a lab is one, with its number
            for (int64_t w = 0; w < cnt; w++) {
                if (s + w < 0 || s + w >= v.qitems.rows()) break;
                const float* it2 = v.qitems.row(s + w);
                if (w > 0 && it2[0] < 0 && it2[1] == 0 && it2[2] == 0 && std::equal(it2, it2 + 4, v.qitems.row(s + w - 1))) {
                    q.back().many += 1;
                    continue;
                }
                ++j;
                auto on = [](float p) { return p != 0.0f && std::fabs(p) < POS_MAX; };   // none, or off every map
                int face = -1;
                if (it2[0] < 0 && on(it2[1]) && on(it2[2])) {
                    const Key key((int64_t)it2[0], (int64_t)it2[1], (int64_t)it2[2]);
                    auto had = at.find(key);
                    if (had != at.end()) {
                        Q& e = q[had->second];
                        e.j = std::min(e.j, (float)j);
                        e.share += 1;
                        continue;
                    }
                    at[key] = (int)q.size();
                    auto fc = face_of.find(key);
                    if (fc != face_of.end()) face = fc->second;
                }
                q.push_back({it2[0], on(it2[1]) ? it2[1] : r[4], on(it2[2]) ? it2[2] : r[5], (float)j, r[4], r[5],
                             -(QTOK + (int64_t)uid * QSTEP + j), s + w, (float)qr[2], 1.0f, face, 1.0f, false, j == 0 ? works_of(uid) : 0.0f});
            }
        }
        for (const auto& [key, i] : at) planned.push_back({q[i].tuid, (int)-q[i].cmd, q[i].x, q[i].z, q[i].face});
        for (const Q& e : q)
            if (e.cmd < 0 && e.face >= 0 && (int)-e.cmd < ndef_ && goes_out_[(int)-e.cmd])
                labs.push_back({(int)-e.cmd, e.x, e.z, e.face});
        for (const Lab& l : labs)
            for (float ahead : {32.0f, 96.0f}) {     // examples.OUT_AT
                const float far = v.stats.at(l.def, STAT_FOOT_Z) * 4 + ahead;
                q.push_back({(float)-l.def, l.x + FACE_DIR[l.face][0] * far, l.z + FACE_DIR[l.face][1] * far, 0, l.x, l.z, -1,
                             -1, 0, 0, l.face, 0, true, 0.0f});
            }
        xs_.clear();
        zs_.clear();
        for (auto& e : q) {
            xs_.push_back(e.x);
            zs_.push_back(e.z);
        }
        emit(out, K_QUEUE, xs_, zs_, sx, sz, fx_, order_, [&](int i, float* t) -> int64_t {
            const Q& e = q[i];
            if (e.cmd < 0)
                if (const float* s = stat_of(-e.cmd)) std::copy(s, s + NSTAT, t + O_STAT);
            t[O_CMD + (e.out ? 0 : cmd_bucket(e.cmd))] = 1.0f;
            t[O_TX + 0] = (e.rx - sx) / 4096.0f;
            t[O_TX + 1] = (e.rz - sz) / 4096.0f;
            t[O_EXTRA + 0] = e.j / 8.0f;
            t[O_EXTRA + 1] = slog5(e.n);     // the whole queue's length, as a player sees it on the button (12-21)
            t[O_EXTRA + 2] = slog5(e.many);  // how many of it in a row (12-22)
            if (e.face >= 0) {
                t[O_NEW + 2] = FACE_DIR[e.face][0];
                t[O_NEW + 3] = FACE_DIR[e.face][1];
            }
            t[O_NEW + 5] = e.out ? 1.0f : 0.0f;
            t[O_NEW + 6] = slog5(e.share);
            t[O_WORKS] = e.works;
            if (e.item >= 0) {
                const float* it = v.qitems.row(e.item);
                out.qitem.push_back({e.tuid, std::vector<float>(it, it + 4)});
            }
            return e.tuid;
        });
    }
    danger(v, team, out);
    close(v, team, planned, out);
    glance(v, team, f, out);
    senses(v, team, f, fs, out);
    int own_coms = 0, side_coms = 0, foe_coms = 0;     // commanders alive in the snapshot: the team's, its side's
    for (int row : snap_) {
        const int def = (int)v.units.at(row, 2), t = (int)v.units.at(row, 3);
        if (def < 0 || def >= ndef_ || v.stats.at(def, STAT_COMMANDER) <= 0) continue;
        own_coms += t == team;
        side_coms += ally_of(t) == a;
        foe_coms += ally_of(t) != a && std::find(allies_.begin(), allies_.end(), ally_of(t)) != allies_.end();
    }
    out.glob = glob(v, team, f, own_coms, side_coms);
    out.glob[24] = (float)((v.enemy_coms >= 0 ? v.enemy_coms : foe_coms) / 8.0);
    owned(v, team, f, [&](const float* r) { return r[9] >= 1 || done_since(r); }, &out.glob[25]);
    record(v, team, f, [&](const float* r) { return r[9] >= 1 || done_since(r); }, &out.glob[55]);
    doing(v, team, f, [&](const float* r) { return r[9] >= 1 || done_since(r); }, &out.glob[118]);
    story(v, team, f, &out.glob[133]);
    air(v, team, f, [&](const float* r) { return r[9] >= 1 || done_since(r); }, &out.glob[AIR_AT]);
}

// examples.Game.close: how near the closest other building, standing or planned, is to each own one, and how many touch it
void Tokenizer::close(const View& v, int team, const std::vector<Planned>& planned, Tokens& out) const {
    struct B { double x, z, hx, hz; };
    std::vector<B> all;
    std::unordered_map<int64_t, int> where;
    std::unordered_map<int64_t, std::vector<int>> near;       // by square of 1024 elmos: twice what can count
    auto sq = [](double p) { return (int64_t)std::floor(p / 1024); };
    auto add = [&](int def, double x, double z, int face, int64_t id) {
        if (def < 0 || def >= ndef_) return;
        double hx = v.stats.at(def, STAT_FOOT_Z - 1) * 4.0, hz = v.stats.at(def, STAT_FOOT_Z) * 4.0;       // foot_x comes before it
        if (face == 1 || face == 3) std::swap(hx, hz);
        if (id != -1) where[id] = (int)all.size();
        near[sq(x) * 100003 + sq(z)].push_back((int)all.size());
        all.push_back({x, z, hx, hz});
    };
    const int a = ally_of(team);
    for (int row : snap_) {
        const float* r = v.units.row(row);
        const int def = (int)r[2];
        if (def < 0 || def >= ndef_ || v.stats.at(def, STAT_SPEED) > 0 || ally_of((int)r[3]) != a) continue;
        add(def, r[4], r[5], (int)r[22], (int)r[3] == team ? (int64_t)r[1] : -1);
    }
    for (const Planned& p : planned) add(p.def, p.x, p.z, p.face, p.tuid);
    for (size_t t = 0; t < out.tuid.size(); t++) {
        float* k = &out.tok[t * F];
        if (k[K_OWN] <= 0 && k[K_QUEUE] <= 0) continue;
        auto it = where.find(out.tuid[t]);
        if (it == where.end()) continue;
        const B& me = all[it->second];
        double least = 1e9;
        int touch = 0;
        for (int64_t i = -1; i <= 1; i++)
            for (int64_t j = -1; j <= 1; j++) {
                auto n = near.find((sq(me.x) + i) * 100003 + sq(me.z) + j);
                if (n == near.end()) continue;
                for (int o : n->second) {
                    if (o == it->second) continue;
                    const B& b = all[o];
                    const double gap = std::max(std::fabs(b.x - me.x) - b.hx - me.hx, std::fabs(b.z - me.z) - b.hz - me.hz);
                    if (gap < -8) continue;
                    least = std::min(least, gap);
                    touch += gap < 8;
                }
            }
        k[O_CLOSE] = (float)std::max(0.0, 1 - std::max(least, 0.0) / 512);
        k[O_CLOSE + 1] = (float)(std::min(touch, 8) / 8.0);
    }
}

// examples.Game.danger: enemy fire on each own unit and map cell
void Tokenizer::danger(const View& v, int team, Tokens& out) {
    if (guns_.empty()) return;
    auto fire = [&](double x, double z, bool air, double soon) {
        double sum = 0;
        for (const Gun& g : guns_) {
            const double dps = air ? g.aa : g.ground;
            if (dps <= 0) continue;
            const double r = (air ? g.aa_reach : g.reach) + soon * g.speed, dx = x - g.x, dz = z - g.z;
            if (dx * dx + dz * dz <= r * r) sum += dps;
        }
        return sum;
    };
    std::unordered_map<int, int> row_of;
    for (int row : snap_)
        if ((int)v.units.at(row, 3) == team) row_of[(int)v.units.at(row, 1)] = row;
    const int64_t T = (int64_t)out.tuid.size();
    for (int64_t i = 0; i < T; i++) {
        float* t = &out.tok[(size_t)i * F];
        if (t[K_CELL] > 0) {
            const float* c = &cells_[(size_t)(-10 - out.tuid[i]) * 5];
            t[O_DANGER + 4] = (float)(std::log1p(fire(c[0], c[1], false, 0)) / 5);
        }
        if (t[K_OWN] <= 0) continue;
        const auto it = row_of.find((int)out.tuid[i]);
        if (it == row_of.end()) continue;
        const float* r = as_told(v.units.row(it->second));
        const int d = (int)r[2];
        if (d < 0 || d >= ndef_) continue;
        const bool air = v.stats.at(d, STAT_FLY) > 0;
        const double x = r[4], z = r[5], sp = v.stats.at(d, STAT_SPEED);
        const double hp = std::max((double)v.stats.at(d, STAT_HEALTH) * t[O_HP], 1.0);
        const double now = fire(x, z, air, 0);
        t[O_DANGER + 0] = (float)(std::log1p(now) / 5);
        t[O_DANGER + 1] = (float)(std::log1p(fire(x, z, air, 5.0)) / 5);
        t[O_DANGER + 2] = now > 0 ? (float)std::exp(-hp / now / 10) : 0.0f;
        if (sp > 0 && r[12] >= 0 && r[13] >= 0 && r[12] < POS_MAX && r[13] < POS_MAX && r[11] != -1) {
            const double dx = r[12] - x, dz = r[13] - z;
            double sum = 0;
            for (int k = 1; k <= 8; k++) sum += fire(x + dx * k / 8, z + dz * k / 8, air, 0);
            t[O_DANGER + 3] = (float)(std::min(sum / 8 * std::hypot(dx, dz) / sp / hp, 4.0) / 4);
        }
    }
}

const std::vector<int>& Tokenizer::areas(const View& v, const Limit& l) {
    auto it = areas_.find(l);
    if (it != areas_.end()) return it->second;
    const int nx = v.ground_nx, nz = v.ground_nz;
    std::vector<int> a(v.slope.size(), -1);
    std::vector<char> ok(a.size());
    for (size_t i = 0; i < a.size(); i++) {
        const float deep = -v.ground[i];
        ok[i] = (v.slope[i] <= l[0] || (deep > 0 && l[2] >= 1e5f)) && deep <= l[2] && deep >= l[1];
    }
    std::vector<int> todo;
    for (int i = 0; i < (int)a.size(); i++) {
        if (!ok[i] || a[i] >= 0) continue;
        a[i] = i;
        todo.push_back(i);
        while (!todo.empty()) {
            const int k = todo.back(), z = k / nx, x = k % nx;
            todo.pop_back();
            for (int dz = -1; dz <= 1; dz++)
                for (int dx = -1; dx <= 1; dx++) {
                    if (z + dz < 0 || z + dz >= nz || x + dx < 0 || x + dx >= nx) continue;
                    const int j = k + dz * nx + dx;
                    if (ok[j] && a[j] < 0) {
                        a[j] = i;
                        todo.push_back(j);
                    }
                }
        }
    }
    return areas_[l] = std::move(a);
}

const Tokenizer::Share& Tokenizer::share(const View& v, const Area& k) {
    auto it = share_.find(k);
    if (it != share_.end()) return it->second;
    const std::vector<int>& a = areas(v, k.first);
    const int nx = v.ground_nx, nz = v.ground_nz, w = nx + 1;
    std::vector<int64_t> m((size_t)w * (nz + 1), 0);
    for (int z = 0; z < nz; z++)
        for (int x = 0; x < nx; x++)
            m[(size_t)(z + 1) * w + x + 1] = (a[(size_t)z * nx + x] == k.second) + m[(size_t)z * w + x + 1] + m[(size_t)(z + 1) * w + x] - m[(size_t)z * w + x];
    auto part = [&](int z0, int z1, int x0, int x1) {
        const int64_t n = m[(size_t)z1 * w + x1] - m[(size_t)z0 * w + x1] - m[(size_t)z1 * w + x0] + m[(size_t)z0 * w + x0];
        return (float)((double)n / ((double)(z1 - z0) * (x1 - x0)));
    };
    Share s;
    for (int z = 0; z < nz; z++)
        for (int x = 0; x < nx; x++)
            s.around.push_back(part(std::max(z - REACH_R, 0), std::min(z + REACH_R + 1, nz), std::max(x - REACH_R, 0), std::min(x + REACH_R + 1, nx)));
    for (int z = 0; z < nz; z += CELL / 16)
        for (int x = 0; x < nx; x += CELL / 16) s.cell.push_back(part(z, std::min(z + CELL / 16, nz), x, std::min(x + CELL / 16, nx)));
    return share_[k] = std::move(s);
}

// examples.Game.senses: on wait, minutes of queue, what the side's radar and sight cover
void Tokenizer::senses(const View& v, int team, int f, int64_t fs, Tokens& out) {
    constexpr int SQ = 128, N = 2;       // examples.COVER_N
    const int64_t T = (int64_t)out.tuid.size();
    const int a = ally_of(team), gx = (int)(v.size_x / SQ) + 1, gz = (int)(v.size_z / SQ) + 1, w = gx + 1;
    auto sq = [&](double p, int n) { return std::min(std::max((int)std::floor(p / SQ), 0), n - 1); };
    std::unordered_map<int, const float*> own;
    std::set<std::array<int, 3>> from[2];
    std::vector<std::pair<double, double>> labs;
    const bool st = team >= 0 && team < (int)has_start_.size() && has_start_[team];
    const double sx = st ? start_[team].first : v.size_x / 2.0, sz = st ? start_[team].second : v.size_z / 2.0;
    for (int row : snap_) {
        const float* r = v.units.row(row);
        const int d = (int)r[2];
        if ((int)r[3] == team) own[(int)r[1]] = r;
        if (d < 0 || d >= ndef_ || ally_of((int)r[3]) != a) continue;
        bool up = r[9] >= 1;
        if (!up && v.stats.at(d, STAT_SPEED) <= 0)      // a building finished since its row, as done_since in build()
            if (auto fi = fins_.find((int)r[1]); fi != fins_.end())
                for (int64_t at : fi->second) up |= at >= (int64_t)r[0] && at <= fs;
        if (!up) continue;
        if ((int)r[3] == team && v.stats.at(d, STAT_FACTORY) > 0) labs.push_back({r[4], r[5]});
        for (int k = 0; k < 2; k++)
            if (const int far = (int)std::floor((double)v.stats.at(d, k ? STAT_SIGHT : STAT_RADAR) / SQ); far > 0) from[k].insert({sq(r[4], gx), sq(r[5], gz), far});
    }
    // radar, sight, how long ago seen, enemies there: sums over squares
    std::vector<double> m[4];
    auto fill = [&](int k, const std::function<double(size_t)>& at) {
        m[k].assign((size_t)w * (gz + 1), 0.0);
        for (int z = 1; z <= gz; z++)
            for (int x = 1; x <= gx; x++)
                m[k][(size_t)z * w + x] = at((size_t)(z - 1) * gx + x - 1) + m[k][(size_t)(z - 1) * w + x] + m[k][(size_t)z * w + x - 1] - m[k][(size_t)(z - 1) * w + x - 1];
    };
    for (int k = 0; k < 2; k++) {
        const std::vector<char> on = covered(from[k], gx, gz);
        fill(k, [&](size_t i) { return (double)on[i]; });
    }
    const int ai = (int)(std::find(allies_.begin(), allies_.end(), a) - allies_.begin());
    const std::vector<int>* saw = ai < (int)saw_.size() && !saw_[ai].empty() ? &saw_[ai] : nullptr;
    fill(2, [&](size_t i) { return !saw || (*saw)[i] < 0 ? 1000.0 : (double)(std::min<int64_t>(fs - (int64_t)(*saw)[i] * 300, 27000) * 800 / 27000); });
    std::vector<double> n_at((size_t)gx * gz, 0.0);
    for (const auto& e : near_foes_)
        if (e[2] <= 60) n_at[(size_t)sq(e[1], gz) * gx + sq(e[0], gx)]++;
    fill(3, [&](size_t i) { return n_at[i]; });
    auto near_lab = [&](double x, double z) {
        double far = 1e18;
        for (const auto& l : labs) far = std::min(far, std::sqrt((l.first - x) * (l.first - x) + (l.second - z) * (l.second - z)));
        return labs.empty() ? 0.0f : (float)std::exp(-far / 512);       // examples.LAB_NEAR
    };
    auto sum = [&](int k, int z0, int z1, int x0, int x1) { return m[k][(size_t)z1 * w + x1] - m[k][(size_t)z0 * w + x1] - m[k][(size_t)z1 * w + x0] + m[k][(size_t)z0 * w + x0]; };
    for (int64_t i = 0; i < T; i++) {
        float* t = &out.tok[(size_t)i * F];
        if (t[K_OWN] <= 0 && t[K_CELL] <= 0) continue;
        const double px = (double)t[O_POS] * 8192, pz = (double)t[O_POS + 1] * 8192;
        const int X = sq(px, gx), Z = sq(pz, gz);
        const int z0 = std::max(Z - N, 0), z1 = std::min(Z + N + 1, gz), x0 = std::max(X - N, 0), x1 = std::min(X + N + 1, gx);
        for (int k = 0; k < 2; k++) t[O_SENSE + 2 + k] = (float)(sum(k, z0, z1, x0, x1) / ((z1 - z0) * (x1 - x0)));
        double least = 1e18;
        for (int64_t b = 0; b < v.boxes.rows(); b++) {
            const float* q = v.boxes.row(b);
            if ((int)q[0] == a) continue;
            const double dx = std::max(std::max((double)q[1] - px, px - (double)q[3]), 0.0), dz = std::max(std::max((double)q[2] - pz, pz - (double)q[4]), 0.0);
            least = std::min(least, std::sqrt(dx * dx + dz * dz));
        }
        t[O_SENSE + 4] = least < 1e17 ? (float)std::exp(-least / 2048) : 0.0f;
        t[O_SENSE + 5] = (float)(sum(2, z0, z1, x0, x1) / ((z1 - z0) * (x1 - x0)) / 1000);
        t[O_SENSE + 6] = (float)(std::log1p(sum(3, std::max(Z - 7, 0), std::min(Z + 8, gz), std::max(X - 7, 0), std::min(X + 8, gx))) / 3);
        t[O_SENSE + 9] = near_lab(px, pz);
        if (t[K_OWN] <= 0) continue;
        const auto it = own.find((int)out.tuid[i]);
        if (it == own.end()) continue;
        const float* r = as_told(it->second);
        const int d = (int)r[2], uid = (int)r[1];
        bool wait = (int)r[11] == 5;
        if (d >= 0 && d < ndef_ && is_builder_[d] && uid >= 0 && uid < (int)qidx_.size()) {
            const auto& ix = qidx_[uid];
            auto q = std::partition_point(ix.begin(), ix.end(), [&](int j) { return v.queues[(size_t)j * 5] < f; });
            if (q != ix.begin() && v.queues[(size_t)(*(q - 1)) * 5] > last_death_before(uid, f)) {
                const int64_t* qr = &v.queues[(size_t)(*(q - 1)) * 5];
                wait = qr[4] > 0 && (int)v.qitems.at(qr[3], 0) == 5;
                double sum = 0;
                for (int64_t j = qr[3]; j < qr[3] + qr[4]; j++)
                    if (const int made = -(int)v.qitems.at(j, 0); made > 0 && made < ndef_) sum += (double)v.stats.at(made, STAT_BUILDTIME);
                const double bp = v.stats.at(d, STAT_BUILDPOWER);
                if (qr[4] > 0 && bp > 0) t[O_SENSE + 1] = (float)(std::log1p(sum * ((double)qr[2] / (double)qr[4]) / bp / 60) / 3);
            }
        }
        t[O_SENSE] = wait ? 1.0f : 0.0f;
        if (d >= 0 && d < ndef_ && is_builder_[d]) t[O_SENSE + 10] = near_lab((double)t[O_NEW + 8] * 4096 + sx, (double)t[O_NEW + 9] * 4096 + sz);
        if (d >= 0 && d < ndef_) {
            const double hp = std::max((double)v.stats.at(d, STAT_HEALTH) * (double)t[O_HP], 1.0), soon = std::expm1(5 * (double)t[O_DANGER + 1]);
            t[O_SENSE + 7] = soon > 0 ? (float)std::exp(-hp / soon / 10) : 0.0f;
            t[O_SENSE + 8] = (float)(std::log1p(hp) / 10);
        }
    }
}

// examples.Game.glance: where each unit can get to, armies near, enemies in reach
void Tokenizer::glance(const View& v, int team, int f, Tokens& out) {
    constexpr int SQ = 128, N = 7, MANUAL_RANGE = 39;
    const int64_t T = (int64_t)out.tuid.size();
    const int a = ally_of(team), nx = v.ground_nx, nz = v.ground_nz;
    std::unordered_map<int, const float*> own;
    std::map<Area, std::array<int, 2>> count;
    std::unordered_map<int, Area> in;
    for (int row : snap_) {
        const float* r = v.units.row(row);
        if ((int)r[3] != team) continue;
        own[(int)r[1]] = r;
        const int d = (int)r[2];
        if (d < 0 || d >= ndef_ || nx <= 0 || d >= (int)v.limits.rows() || v.limits.at(d, 0) < 0 || v.stats.at(d, STAT_SPEED) <= 0) continue;
        const Limit l = {v.limits.at(d, 0), v.limits.at(d, 1), v.limits.at(d, 2)};
        const std::vector<int>& ar = areas(v, l);
        const int j = std::min(std::max((int)std::floor(r[4] / 16), 0), nx - 1), i = std::min(std::max((int)std::floor(r[5] / 16), 0), nz - 1);
        int best = 99, at = -1;
        for (int dz = -2; dz <= 2; dz++)
            for (int dx = -2; dx <= 2; dx++) {
                if (i + dz < 0 || i + dz >= nz || j + dx < 0 || j + dx >= nx) continue;
                const int k = ar[(size_t)(i + dz) * nx + j + dx];
                if (k >= 0 && dz * dz + dx * dx < best) best = dz * dz + dx * dx, at = k;
            }
        if (at < 0) continue;
        auto& c = count[{l, at}];
        c[0] += is_builder_[d] ? 1 : 0;
        c[1]++;
        in[(int)r[1]] = {l, at};
    }
    std::vector<std::pair<std::array<int, 2>, Area>> top;
    for (auto& [k, c] : count) top.push_back({{-c[0], -c[1]}, k});
    std::sort(top.begin(), top.end());
    if ((int)top.size() > REACH_N) top.resize(REACH_N);
    std::vector<const Share*> sh;
    for (auto& t : top) sh.push_back(&share(v, t.second));

    auto army = [&](int d) {
        return d >= 0 && d < ndef_ && v.stats.at(d, STAT_SPEED) > 0 && v.stats.at(d, STAT_FLY) <= 0 && v.stats.at(d, STAT_GROUND_DPS) > 0 &&
               v.stats.at(d, STAT_COMMANDER) <= 0 && v.stats.at(d, STAT_BUILDPOWER) <= 0;
    };
    const int gx = (int)(v.size_x / SQ) + 1, gz = (int)(v.size_z / SQ) + 1, w = gx + 1;
    auto sq = [&](double p, int n) { return std::min(std::max((int)std::floor(p / SQ), 0), n - 1); };
    std::vector<double> m[3];
    for (auto& k : m) k.assign((size_t)w * (gz + 1), 0.0);
    auto put = [&](int k, double x, double z, int d) { m[k][(size_t)(sq(z, gz) + 1) * w + sq(x, gx) + 1] += std::nearbyint((double)v.stats.at(d, 0)); };
    for (int row : snap_) {
        const float* r = v.units.row(row);
        if (ally_of((int)r[3]) == a && r[9] >= 1 && army((int)r[2])) put(0, r[4], r[5], (int)r[2]);
    }
    for (const Foe& e : foes_)
        if (army(e.def)) put(1, v.units.at(e.row, 4), v.units.at(e.row, 5), e.def);
    for (int64_t i = v.dead.rows() - 1; i >= 0 && v.dead.at(i, 0) > f - 180 * FPS; i--)
        if (v.dead.at(i, 0) <= f && ally_of((int)v.dead.at(i, 3)) == a && army((int)v.dead.at(i, 2))) put(2, v.dead.at(i, 4), v.dead.at(i, 5), (int)v.dead.at(i, 2));
    for (auto& k : m)
        for (int z = 1; z <= gz; z++)
            for (int x = 1; x <= gx; x++) k[(size_t)z * w + x] += k[(size_t)(z - 1) * w + x] + k[(size_t)z * w + x - 1] - k[(size_t)(z - 1) * w + x - 1];

    for (int64_t i = 0; i < T; i++) {
        float* t = &out.tok[(size_t)i * F];
        const double x = (double)t[O_POS] * 8192, z = (double)t[O_POS + 1] * 8192;
        if (nx > 0) {
            const size_t at = (size_t)std::min(std::max((int)std::floor(z / 16), 0), nz - 1) * nx + std::min(std::max((int)std::floor(x / 16), 0), nx - 1);
            for (size_t g = 0; g < sh.size(); g++)
                t[O_GLANCE + REACH_N + g] = t[K_CELL] > 0 ? sh[g]->cell[(size_t)(-10 - out.tuid[i])] : sh[g]->around[at];
        }
        if (t[K_OWN] <= 0 && t[K_CELL] <= 0) continue;
        const int X = sq(x, gx), Z = sq(z, gz), z0 = std::max(Z - N, 0), z1 = std::min(Z + N + 1, gz), x0 = std::max(X - N, 0), x1 = std::min(X + N + 1, gx);
        float* s = t + O_GLANCE + 2 * REACH_N;
        for (int k = 0; k < 3; k++)
            s[k] = (float)(std::log1p(m[k][(size_t)z1 * w + x1] - m[k][(size_t)z0 * w + x1] - m[k][(size_t)z1 * w + x0] + m[k][(size_t)z0 * w + x0]) / 5);
        if (t[K_OWN] <= 0) continue;
        const auto it = own.find((int)out.tuid[i]);
        if (it == own.end()) continue;
        const float* r = it->second;
        if (auto g = in.find((int)r[1]); g != in.end())
            for (size_t k = 0; k < top.size(); k++)
                if (top[k].second == g->second) t[O_GLANCE + k] = 1.0f;
        const int d = (int)r[2];
        if (d < 0 || d >= ndef_) continue;
        const double man = v.stats.at(d, MANUAL_RANGE), range = v.stats.at(d, STAT_RANGE);
        double in_man = 0, in_range = 0, least = 1e18;
        for (const Foe& e : foes_) {
            if (e.age > 0 || v.stats.at(e.def, STAT_FLY) > 0) continue;
            const double dx = (double)v.units.at(e.row, 4) - r[4], dz = (double)v.units.at(e.row, 5) - r[5], far = std::sqrt(dx * dx + dz * dz);
            const double metal = std::nearbyint((double)v.stats.at(e.def, 0));
            if (far <= man) in_man += metal;
            if (far <= range) in_range += metal;
            least = std::min(least, far);
        }
        s[3] = man > 0 ? (float)(std::log1p(in_man) / 5) : 0.0f;
        s[4] = range > 0 ? (float)(std::log1p(in_range) / 5) : 0.0f;
        s[5] = (float)std::max(0.0, 1 - least / 1024);
    }
}

// examples.Game.fights, one death: its unit's last row before it
void Tokenizer::take_death(const View& v, const float* d) {
    const int uid = (int)d[1], team = (int)d[3], by = (int)d[6];
    if (uid >= 0 && uid < (int)is_up_.size()) is_up_[uid] = 0;
    if (uid < 0 || uid >= (int)last_row_.size()) return;
    int row = last_row_[uid].first;
    if (row >= 0 && v.units.at(row, 0) >= d[0]) row = last_row_[uid].second;
    if (row < 0) return;
    const float* r = v.units.row(row);
    const int def = (int)r[2];
    if ((int)r[3] != team || team < 0 || def < 0 || def >= ndef_) return;
    const bool still = v.stats.at(def, STAT_SPEED) <= 0;
    const Event ev{d[0], v.stats.at(def, 0), still ? 1.0 : 0.0,
                   !still && v.stats.at(def, STAT_BUILDPOWER) > 0 && v.stats.at(def, STAT_COMMANDER) <= 0 ? 1.0 : 0.0,
                   v.stats.at(def, STAT_FACTORY) > 0 ? 1.0 : 0.0, v.stats.at(def, STAT_METAL_EXTRACT) > 0 ? 1.0 : 0.0, sort_of(v, def)};
    const size_t n = (size_t)std::max(team, by) + 1;
    if (lost_.size() < n) {
        lost_.resize(n);
        killed_.resize(n);
    }
    if (r[9] >= 1) lost_[team].push_back(ev);
    const int a = ally_of(by);
    if (a < 0 || a == ally_of(team) || d[0] - r[0] > SEEN_STATIC) return;
    for (size_t i = 0; i < allies_.size(); i++)
        if (allies_[i] == a && (((int64_t)r[10] >> (2 * i)) & 1)) killed_[by].push_back(ev);
}

void Tokenizer::record(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const {
    auto sl = [](double x) { return x < 0 ? -std::log1p(-x) : std::log1p(x); };
    auto lg = [](double x, double y, double k) { return std::log((x + k) / (y + k)) / 3; };
    auto put = [&](double x) { *g++ = (float)x; };
    const double lately = (double)f - 60 * FPS;
    // economy
    std::array<double, 10> now{}, was{};
    int64_t k = 0, k0 = 0;
    if (team >= 0 && team < (int)money_.size()) {
        const auto& ix = econ_by_team_[team];
        auto upto = [&](double at) { return (int64_t)(std::partition_point(ix.begin(), ix.end(), [&](int i) { return v.econ.at(i, 0) < at; }) - ix.begin()); };
        k = upto(f);
        k0 = upto(lately);
        if (k) now = money_[team][k - 1];
        if (k0) was = money_[team][k0 - 1];
    }
    for (int j = 0; j < 10; j += 5)
        for (int span = 0; span < 2; span++) {
            auto d = [&](int c) { return now[j + c] - (span ? 0.0 : was[j + c]); };
            const double n = (double)std::max<int64_t>(k - (span ? 0 : k0), 1);
            for (int c = 0; c < 3; c++) put(sl(d(c) / n) / 5);
            put(d(4) > 0 ? d(3) / d(4) : 0.0);
        }
    // fights
    for (int span = 0; span < 2; span++) {
        const double since = span ? -1 : lately, mins = span ? std::max((double)f / (60 * FPS), 1.0) : 1.0;
        double kv = 0, lv = 0, lb = 0, lc = 0;
        if (team >= 0 && team < (int)lost_.size()) {
            for (const Event& e : lost_[team])
                if (e.frame < f && e.frame >= since) lv += e.value, lb += e.value * e.still, lc += e.con;
            for (const Event& e : killed_[team])
                if (e.frame < f && e.frame >= since) kv += e.value;
        }
        put(sl(kv / mins) / 5);
        put(sl(lv / mins) / 5);
        put(sl(lb / mins) / 5);
        put(sl(lc / mins) / 3);
        put(lg(kv / mins, lv / mins, 100));
    }
    // what stands, and what of it has no work
    struct Is { double cost; bool still, bp, com, gun, fac, mex, army; };
    auto is = [&](int d) {
        auto s = [&](int c) { return (double)v.stats.at(d, c); };
        Is q{s(0), s(STAT_SPEED) <= 0, s(STAT_BUILDPOWER) > 0, s(STAT_COMMANDER) > 0, s(STAT_GROUND_DPS) > 0 || s(STAT_AA_DPS) > 0, s(STAT_FACTORY) > 0, s(STAT_METAL_EXTRACT) > 0, false};
        q.army = !q.still && q.gun && !q.bp && !q.com;
        return q;
    };
    const int nx = (int)v.size_x / 512 + 3, nz = (int)v.size_z / 512 + 3;      // examples.REC_CELL
    auto cell = [&](const float* r) {
        const int x = std::min(std::max((int)std::floor(r[4] / 512) + 1, 0), nx - 1), z = std::min(std::max((int)std::floor(r[5] / 512) + 1, 0), nz - 1);
        return std::pair<int, int>(x, z);
    };
    auto mark = [&](std::vector<char>& m, const float* r) {
        auto [x, z] = cell(r);
        for (int i = std::max(x - 1, 0); i <= std::min(x + 1, nx - 1); i++)
            for (int j = std::max(z - 1, 0); j <= std::min(z + 1, nz - 1); j++) m[(size_t)i * nz + j] = 1;
    };
    auto on = [&](const std::vector<char>& m, const float* r) {
        auto [x, z] = cell(r);
        return m[(size_t)x * nz + z] != 0;
    };
    std::vector<char> home((size_t)nx * nz, 0), threat = home, armed = home;
    const int a = ally_of(team);
    double air = 0, guns = 0, eco = 0, labs = 0, builders = 0, army = 0, all = 0, power = 0, idle = 0, theirs = 0;
    double n_builder = 0, n_con = 0, n_lab = 0, n_nano = 0, n_army = 0, i_con = 0, i_lab = 0, i_nano = 0, i_army = 0, mexes = 0, ally_mex = 0, d_army = 0, d_mex = 0;
    double sx = v.size_x / 2.0, sz = v.size_z / 2.0;
    if (team >= 0 && team < (int)has_start_.size() && has_start_[team]) sx = start_[team].first, sz = start_[team].second;
    for (int row : snap_) {
        const float* r = as_told(v.units.row(row));
        const int d = (int)r[2];
        if (d < 0 || d >= ndef_ || ally_of((int)r[3]) != a) continue;
        const Is q = is(d);
        const bool own = (int)r[3] == team;
        if (own && q.still) mark(home, r);
        if (!done(r)) continue;
        if (q.gun && !q.com) mark(armed, r);
        if (!own) {
            if (q.army) theirs += q.cost;
            ally_mex += q.mex;
            continue;
        }
        const double bp = v.stats.at(d, STAT_BUILDPOWER);
        bool no = (int)r[11] == -1;
        if (q.still && q.bp) {      // their rows never carry an order, their queues do
            int64_t n = 0;
            const int uid = (int)r[1];
            if (uid < (int)qidx_.size()) {
                const int64_t born = last_death_before(uid, f);
                for (int i : qidx_[uid]) {
                    if (v.queues[(size_t)i * 5] >= f) break;
                    if (v.queues[(size_t)i * 5] > born) n = v.queues[(size_t)i * 5 + 2];
                }
            }
            no = n == 0;
        }
        if (!q.com) all += q.cost;
        power += bp;
        if (no) idle += bp;
        auto tell = [&](bool m, double& n, double& i) { n += m, i += m && no; };
        tell(q.bp && !q.still, n_con, i_con);
        n_builder += q.bp && !q.still && !q.com;
        tell(q.fac, n_lab, i_lab);
        tell(q.still && q.bp && !q.fac, n_nano, i_nano);
        tell(q.army, n_army, i_army);
        auto s = [&](int c) { return (double)v.stats.at(d, c); };
        if (q.army && s(STAT_FLY) > 0) air += q.cost;
        if (q.still && q.gun) guns += q.cost;
        if (q.still && !q.bp && !q.fac && (q.mex || s(STAT_ENERGY_MAKE) > 0 || s(STAT_WIND) > 0 || s(STAT_TIDAL) > 0 || s(STAT_CONVERT_E) > 0 || s(STAT_ENERGY_UPKEEP) < 0)) eco += q.cost;
        if (q.fac) labs += q.cost;
        if (q.bp && !q.fac && !q.com) builders += q.cost;
        if (q.army || q.mex) {
            const double far = std::hypot((double)r[4] - sx, (double)r[5] - sz);
            if (q.army) army += q.cost, d_army += far;
            if (q.mex) mexes++, d_mex += far;
        }
    }
    for (double x : {air, guns, eco, labs, builders}) put(sl(x) / 5);
    put(all > 0 ? army / all : 0.0);
    put(power > 0 ? idle / power : 0.0);
    for (auto [n, i] : {std::pair<double, double>{n_con, i_con}, {n_lab, i_lab}, {n_nano, i_nano}, {n_army, i_army}}) put(n > 0 ? i / n : 0.0);
    // the enemy, as far as seen
    double his = 0, his_guns = 0, his_mex = 0, his_lab = 0, since_seen = 1e9, near_v = 0, there = 0, bare = 0;
    for (const Foe& e : foes_) {
        const float* r = v.units.row(e.row);
        const Is q = is(e.def);
        if (q.army) his += q.cost;
        if (q.still && q.gun) his_guns += q.cost;
        his_mex += q.mex;
        if (q.fac) his_lab = std::max(his_lab, q.cost);
        if (q.still) since_seen = std::min(since_seen, e.age);
        if (q.army && e.age <= 30 && on(home, r)) {
            near_v += q.cost;
            mark(threat, r);
        }
    }
    put(sl(his) / 5);
    put(sl(his_guns) / 5);
    put(sl(his_mex) / 3);
    put(sl(his_lab) / 5);
    put(std::min(since_seen / 300, 1.0));
    put(lg(army, his, 100));
    put(lg(mexes, his_mex, 1));
    for (int row : snap_) {
        const float* r = v.units.row(row);
        const int d = (int)r[2];
        if (d < 0 || d >= ndef_ || (int)r[3] != team || !done(r)) continue;
        const Is q = is(d);
        if (q.gun && !q.com && on(threat, r)) there += q.cost;
        bare += q.mex && !on(armed, r);
    }
    put(sl(near_v) / 5);
    put(sl(there) / 5);
    put(sl(bare) / 3);
    put(mexes > 0 ? bare / mexes : 0.0);
    const double spots = (double)std::max<int64_t>(v.spots.rows(), 1);
    for (double x : {mexes, ally_mex, his_mex}) put(x / spots);
    put(n_army > 0 ? d_army / n_army / 8192 : 0.0);
    put(mexes > 0 ? d_mex / mexes / 8192 : 0.0);
    double gone = 0;
    for (size_t t = 0; t < lost_.size(); t++)
        if ((int)t != team && ally_of((int)t) == a)
            for (const Event& e : lost_[t])
                if (e.frame < f && e.frame >= lately) gone += e.value;
    put(sl(theirs) / 5);
    put(sl(gone) / 5);
    put(lg(army + theirs, his, 100));
    double took[2] = {}, gave[2] = {};
    if (team >= 0 && team < (int)dealt_.size() && !dealt_[team].empty()) {
        const auto& x = dealt_[team];
        auto upto = [&](double at) {
            auto it = std::partition_point(x.begin(), x.end(), [&](const Dealt& d) { return d.frame < at; });
            return it == x.begin() ? Dealt{0, 0, 0} : *(it - 1);
        };
        const Dealt k1 = upto(f), k2 = upto(lately);
        const double mins = std::max((double)f / (60 * FPS), 1.0);
        took[0] = k1.took - k2.took, gave[0] = k1.gave - k2.gave;
        took[1] = k1.took / mins, gave[1] = k1.gave / mins;
    }
    for (int i = 0; i < 2; i++) {
        put(sl(took[i]) / 5);
        put(sl(gave[i]) / 5);
    }
    double last[3] = {};
    if (team >= 0 && team < (int)lost_.size())
        for (const Event& e : lost_[team])
            if (e.frame < f) {
                if (e.fac > 0) last[0] = std::max(last[0], e.frame);
                if (e.con > 0) last[1] = std::max(last[1], e.frame);
                if (e.mex > 0) last[2] = std::max(last[2], e.frame);
            }
    const double has[3] = {n_lab, n_builder, mexes};
    for (int i = 0; i < 3; i++) put(has[i] > 0 ? 0.0 : std::min((f - last[i]) / (300.0 * FPS), 1.0));
}

int Tokenizer::team_before(const View& v, int uid, double frame) const {
    if (uid < 0 || uid >= (int)last_row_.size()) return -1;
    int row = last_row_[uid].first;
    if (row >= 0 && v.units.at(row, 0) >= frame) row = last_row_[uid].second;
    return row < 0 ? -1 : (int)v.units.at(row, 3);
}

void Tokenizer::take_hit(const View& v, const float* h) {
    const int by = team_before(v, (int)h[1], h[0]), on = team_before(v, (int)h[2], h[0]);
    hit_by_.push_back(by);
    auto add = [&](int team, double took, double gave) {
        if (team >= (int)dealt_.size()) dealt_.resize(team + 1);
        auto& d = dealt_[team];
        Dealt s = d.empty() ? Dealt{0, 0, 0} : d.back();
        d.push_back({h[0], s.took + took, s.gave + gave});
    };
    if (on >= 0) add(on, h[3], 0);
    const int a = ally_of(by), b = ally_of(on);
    if (by >= 0 && a >= 0 && b >= 0 && a != b && std::find(allies_.begin(), allies_.end(), b) != allies_.end()) add(by, 0, h[3]);
}

// examples.Game.hurt for one unit row: by -1: every hit on it, else that team's; the three columns from t
void Tokenizer::hurt(const View& v, const float* r, double health, int def, int f, int by, float* t) const {
    double one = 0, five = 0, since = 0;
    const auto on = hits_on_.find((int)r[1]);
    if (on == hits_on_.end()) return;
    for (int64_t i : on->second) {
        const float* h = v.hits.row(i);
        if (by >= 0 && hit_by_[i] != by) continue;
        if (h[0] > f - 30) one += h[3];
        if (h[0] > f - 150) five += h[3];
        if (h[0] > r[0]) since += h[3];
    }
    if (five <= 0 || def < 0 || def >= ndef_) return;
    const double full = std::max((double)v.stats.at(def, STAT_HEALTH), 1.0);
    one /= full;
    five /= full;
    const double rate = one > 0 ? one : five / 5, left = std::max(std::min(health, 1.0) - since / full, 0.0);
    t[0] = (float)std::min(one, 1.0);
    t[1] = (float)std::min(five, 1.0);
    t[2] = (float)std::exp(-left / rate / 10);
}

int Tokenizer::sort_of(const View& v, int d) const {
    if (d < 0 || d >= ndef_) return -1;
    auto s = [&](int c) { return v.stats.at(d, c); };
    const bool still = s(STAT_SPEED) <= 0, bp = s(STAT_BUILDPOWER) > 0, gun = s(STAT_GROUND_DPS) > 0 || s(STAT_AA_DPS) > 0;
    if (s(STAT_FACTORY) > 0) return 0;
    if (s(STAT_METAL_EXTRACT) > 0 || (still && (s(14) > 0 || s(STAT_CONVERT_E) > 0))) return 1;       // 14: metal_make
    if (still && (s(STAT_ENERGY_MAKE) > 0 || s(STAT_WIND) > 0 || s(STAT_TIDAL) > 0 || s(STAT_ENERGY_UPKEEP) < 0)) return 2;
    if (!still && bp && s(STAT_COMMANDER) <= 0) return 3;
    if (still && bp) return 4;
    if (!still && gun && !bp) return 5;
    return still && gun ? 6 : -1;
}

// examples.Game.air: the enemy's aircraft, ever and now, and what the side has that hits nothing else
void Tokenizer::air(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const {
    auto sl = [](double x) { return x < 0 ? -std::log1p(-x) : std::log1p(x); };
    const auto it = std::find(allies_.begin(), allies_.end(), ally_of(team));
    if (it == allies_.end()) return;
    const Air& q = air_[it - allies_.begin()];
    const auto k = std::lower_bound(q.when.begin(), q.when.end(), (double)f) - q.when.begin();
    const auto n = std::partition_point(q.first.begin(), q.first.end(), [&](const std::array<double, 2>& x) { return x[0] < f; }) - q.first.begin();
    double now = 0, ours = 0;
    for (const Foe& e : foes_)
        if (v.stats.at(e.def, STAT_FLY) > 0) now += v.stats.at(e.def, 0);
    for (int row : snap_) {
        const float* r = v.units.row(row);
        const int d = (int)r[2];
        if (d < 0 || d >= ndef_ || (int)r[3] != team || !done(r)) continue;
        if (v.stats.at(d, STAT_AA_DPS) > 0 && v.stats.at(d, STAT_GROUND_DPS) <= 0) ours += v.stats.at(d, 0);
    }
    g[0] = (float)(sl(n ? q.first[n - 1][1] : 0.0) / 5);
    g[1] = (float)(sl(now) / 5);
    g[2] = (float)(k ? std::min((f - q.when[k - 1]) / (300.0 * FPS), 1.0) : 1.0);
    g[3] = k ? 1.f : 0.f;
    g[4] = (float)(sl(ours) / 5);
}

// examples.Game.story
void Tokenizer::story(const View& v, int team, int f, float* g) const {
    auto sl = [](double x) { return x < 0 ? -std::log1p(-x) : std::log1p(x); };
    if (team < 0 || team >= (int)built_.size() || ally_of(team) < 0) {
        std::fill(g, g + 68, 0.0f);
        if (team < 0 || ally_of(team) < 0) return;
    }
    const double sx = team < (int)has_start_.size() && has_start_[team] ? start_[team].first : v.size_x / 2.0,
                 sz = team < (int)has_start_.size() && has_start_[team] ? start_[team].second : v.size_z / 2.0;
    for (int s : {30, 120, 300, 600}) {
        const double since = (double)f - s * FPS;
        double up[7] = {}, gone[7] = {}, inc[2] = {}, far = 0;
        if (team < (int)built_.size())
            for (auto e = built_[team].rbegin(); e != built_[team].rend() && e->frame >= since; ++e)
                if (e->frame < f && e->sort >= 0) up[e->sort] += e->value;
        if (team < (int)lost_.size())
            for (const Event& e : lost_[team])
                if (e.frame < f && e.frame >= since && e.sort >= 0) gone[e.sort] += e.value;
        if (team < (int)money_.size()) {
            const auto& ix = econ_by_team_[team];
            auto upto = [&](double at) { return (int64_t)(std::partition_point(ix.begin(), ix.end(), [&](int i) { return v.econ.at(i, 0) < at; }) - ix.begin()); };
            const int64_t k = upto(f), k0 = upto(since);
            for (int j = 0; j < 2; j++)
                inc[j] = ((k ? money_[team][k - 1][5 * j] : 0.0) - (k0 ? money_[team][k0 - 1][5 * j] : 0.0)) / std::max<int64_t>(k - k0, 1);
        }
        if (team < (int)com_at_.size()) {
            const auto& c = com_at_[team];
            int64_t j = std::partition_point(c.begin(), c.end(), [&](const std::array<double, 3>& q) { return q[0] <= since; }) - c.begin();
            int n = 0;
            for (int64_t i = j - 1; i >= 0 && c[i][0] == c[j - 1][0]; i--, n++) far += std::hypot(c[i][1] - sx, c[i][2] - sz);
            if (n) far /= n;
        }
        for (double x : up) *g++ = (float)(sl(x) / 5);
        for (double x : gone) *g++ = (float)(sl(x) / 5);
        for (double x : inc) *g++ = (float)(sl(x) / 5);
        *g++ = (float)(far / 8192);
    }
}

// examples.Game.doing: what its builders and labs are on, by sort, what is queued, the share of enemy players that are AIs
void Tokenizer::doing(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const {
    double power = 0, on[7] = {}, n[7] = {};
    for (int row : snap_) {
        const float* r = v.units.row(row);
        const int d = (int)r[2], uid = (int)r[1];
        if ((int)r[3] != team || d < 0 || d >= ndef_ || !is_builder_[d] || !done(r)) continue;
        const double bp = v.stats.at(d, STAT_BUILDPOWER);
        power += bp;
        if (uid < 0 || uid >= (int)qidx_.size() || qidx_[uid].empty()) continue;
        const auto& ix = qidx_[uid];
        auto it = std::partition_point(ix.begin(), ix.end(), [&](int i) { return v.queues[(size_t)i * 5] < f; });
        if (it == ix.begin() || v.queues[(size_t)(*(it - 1)) * 5] <= last_death_before(uid, f)) continue;
        const int64_t* qr = &v.queues[(size_t)(*(it - 1)) * 5];
        for (int64_t w = qr[3]; w < qr[3] + qr[4]; w++) {
            const float c = v.qitems.at(w, 0);
            const int k = c < 0 ? sort_of(v, (int)-c) : -1;
            if (k < 0) continue;
            n[k]++;
            if (w == qr[3]) on[k] += bp;
        }
    }
    for (double x : on) *g++ = (float)(power > 0 ? x / power : 0.0);
    for (double x : n) *g++ = (float)(std::log1p(x) / 5);
    int foes = 0, ais = 0;
    for (auto& [t, i] : v.teams)
        if (i.ally != ally_of(team) && std::find(v.allies.begin(), v.allies.end(), i.ally) != v.allies.end()) {
            foes++;
            ais += i.ai;
        }
    *g++ = foes ? (float)ais / foes : 0.0f;
}

void Tokenizer::owned(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const {
    double have[12] = {}, going[4] = {}, army_metal = 0, power = 0;
    for (int row : snap_) {
        const float* r = v.units.row(row);
        const int d = (int)r[2];
        if ((int)r[3] != team || d < 0 || d >= ndef_) continue;
        auto s = [&](int c) { return (double)v.stats.at(d, c); };
        const bool still = s(STAT_SPEED) <= 0, bp = s(STAT_BUILDPOWER) > 0, fac = s(STAT_FACTORY) > 0, gun = s(STAT_GROUND_DPS) > 0;
        const bool con = !still && bp && s(STAT_COMMANDER) <= 0 && s(STAT_RESURRECT) <= 0, mex = s(STAT_METAL_EXTRACT) > 0;
        const bool en = still && !mex && (s(STAT_ENERGY_MAKE) > 0 || s(STAT_WIND) > 0 || s(STAT_TIDAL) > 0 || s(STAT_ENERGY_UPKEEP) < 0);
        const bool army = !still && gun && !bp;
        const double cost = s(0);
        if (!done(r)) {
            going[0] += fac;
            going[1] += con;
            going[2] += mex;
            going[3] += en;
            continue;
        }
        if (fac) have[cost < 1800 ? 0 : cost < 5000 ? 1 : 2]++;      // examples.LAB_COST
        if (con) have[cost < 300 ? 3 : 4]++;                         // examples.CON_COST
        have[5] += still && bp && !fac;
        have[6] += mex;
        have[7] += en;
        have[8] += still && s(STAT_CONVERT_E) > 0;
        have[9] += still && gun;
        have[10] += still && s(STAT_AA_DPS) > 0;
        have[11] += army;
        if (army) army_metal += cost;
        power += s(STAT_BUILDPOWER);
    }
    auto sl = [](double x) { return x < 0 ? -std::log1p(-x) : std::log1p(x); };
    for (int i = 0; i < 12; i++) *g++ = (float)(sl(have[i]) / 3);
    for (int i = 0; i < 4; i++) *g++ = (float)(sl(going[i]) / 3);
    for (double n : {have[0] + have[1] + have[2], have[3] + have[4], have[6], have[7]}) *g++ = n == 0 ? 1.0f : 0.0f;
    *g++ = (float)(sl(army_metal) / 5);
    *g++ = (float)(sl(power) / 5);
    double e[10] = {}, was[10] = {};      // metal, then energy: now, storage, pull, income, expense
    if (team >= 0 && team < (int)econ_by_team_.size()) {
        const auto& ix = econ_by_team_[team];
        auto before = [&](int at, double* to) {
            auto it = std::partition_point(ix.begin(), ix.end(), [&](int i) { return v.econ.at(i, 0) < (float)at; });
            if (it == ix.begin()) return false;
            for (int j = 0; j < 10; j++) to[j] = v.econ.row(*(it - 1))[2 + j];
            return true;
        };
        before(f, e);
        if (!before(f - 60 * FPS, was)) std::copy(e, e + 10, was);
    }
    double full[2], over[2];
    for (int k = 0; k < 2; k++) {
        const double* x = e + 5 * k;
        full[k] = x[1] > 0 ? std::min(x[0] / x[1], 1.0) : 0.0;
        over[k] = full[k] > 0.95 ? std::max(x[3] - x[4], 0.0) : 0.0;
    }
    for (double x : full) *g++ = (float)x;
    for (double x : over) *g++ = (float)(sl(x) / 5);
    for (int k = 0; k < 2; k++) *g++ = (float)(sl(e[5 * k + 3] - was[5 * k + 3]) / 5);
    for (int k = 0; k < 2; k++)
        *g++ = (float)(std::min(std::max(std::log((std::max(e[5 * k + 3], 0.0) + 1) / (std::max(was[5 * k + 3], 0.0) + 1)), -2.0), 2.0) / 2);
}

std::vector<float> Tokenizer::glob(const View& v, int team, int f, int own_coms, int side_coms) {
    update(v);
    std::vector<float> g(NGLOB, 0.0f);
    g[0] = (float)((double)f / FPS / 600.0);
    if (team >= 0 && team < (int)econ_by_team_.size()) {  // the team's latest economy row before f
        const auto& ix = econ_by_team_[team];
        auto it = std::partition_point(ix.begin(), ix.end(), [&](int i) { return v.econ.at(i, 0) < (float)f; });
        if (it != ix.begin()) {
            const float* r = v.econ.row(*(it - 1));
            for (int j = 0; j < 10; j++) g[1 + j] = slog5(r[2 + j]);
        }
    }
    int a = ally_of(team);
    const bool has = team >= 0 && team < (int)has_start_.size() && has_start_[team];
    int n_ally = 0, n_enemy = 0;
    for (auto& [t, info] : v.teams) {
        if (info.ally == a) n_ally++;
        else if (std::find(v.allies.begin(), v.allies.end(), info.ally) != v.allies.end()) n_enemy++;
    }
    g[11] = (float)((double)v.wind_min / 30);
    g[12] = (float)((double)v.wind_max / 30);
    g[13] = (float)((double)v.tidal / 30);
    g[14] = (float)((double)v.size_x / 16384);
    g[15] = (float)((double)v.size_z / 16384);
    // a frame-0 row's float32 / 8192 in float32; else the map centre size / 2, a Python float, in float64
    g[16] = has ? start_[team].first / 8192.0f : (float)((double)v.size_x / 2 / 8192);
    g[17] = has ? start_[team].second / 8192.0f : (float)((double)v.size_z / 2 / 8192);
    auto ti = v.teams.find(team);
    g[18] = (float)((double)(ti != v.teams.end() ? ti->second.skill : 0.0f) / 50);
    g[19] = (float)(n_ally / 8.0);
    g[20] = (float)(n_enemy / 8.0);
    g[21] = (float)(own_coms / 2.0);
    g[22] = (float)(side_coms / 8.0);
    g[23] = side_coms ? (float)(1.0 / side_coms) : 0.0f;
    return g;
}

std::vector<int> Tokenizer::options(int bdef) const {
    if (bdef < 0 || bdef >= ndef_) return {};
    const auto& o = opts_[bdef];
    return std::vector<int>(o.begin(), o.begin() + std::min<size_t>(o.size(), MAX_OPT));
}

std::vector<float> Tokenizer::option_stats(int bdef) const {
    std::vector<float> out;
    for (int d : options(bdef)) {
        const float* s = stat(d);
        if (s) out.insert(out.end(), s, s + NSTAT);
        else out.insert(out.end(), NSTAT, 0.0f);
    }
    return out;
}

const float* Tokenizer::stat(int def) const {
    return def >= 0 && def < ndef_ ? &stat_[(size_t)def * NSTAT] : nullptr;
}

}  // namespace bl
