// token_parity <dir>: rebuilds every case tools/native_parity.py wrote (NN.view.bla + NN.cases.bla) with the C++
// reader and compares it with what tools/examples.py gave: same token count, same uid order, max difference per
// kind of token (relative above 1), glob, option stats. Twice per game: on the whole recorded View ("full"), and
// on a View grown in frame order as a live game fills it, one Tokenizer, no re-init ("grow"). Exit 0 when all pass.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <string>
#include <vector>

#include "../src/arrays.h"
#include "../src/tokens.h"

using namespace bl;

namespace {

const double TOL = 1e-5;
int print_left = 15;  // detailed lines for the first failures only

double rel(double got, double want) {
    if (got != got || want != want) return (got != got && want != want) ? 0.0 : INFINITY;
    return std::fabs(got - want) / std::max(1.0, std::fabs(want));
}

struct Cases {
    std::vector<int> team, frame, nprev, bdef;
    std::vector<int64_t> tok_off, opt_off;
    const float *tok = nullptr, *glob = nullptr, *opt = nullptr, *py_ms = nullptr;
    const int64_t* tuid = nullptr;
    size_t n() const { return team.size(); }
};

struct Result {
    int cases = 0, bad_T = 0, bad_uid = 0, bad_val = 0;
    int64_t tokens[NKIND] = {};
    double kind[NKIND] = {}, glob = 0, opt = 0;
    std::vector<double> ms, big_ms, update_ms;  // per build; big: 16-player games from minute 7 on
    void merge(const Result& o) {
        cases += o.cases;
        bad_T += o.bad_T;
        bad_uid += o.bad_uid;
        bad_val += o.bad_val;
        for (int k = 0; k < NKIND; k++) kind[k] = std::max(kind[k], o.kind[k]), tokens[k] += o.tokens[k];
        glob = std::max(glob, o.glob);
        opt = std::max(opt, o.opt);
        ms.insert(ms.end(), o.ms.begin(), o.ms.end());
        big_ms.insert(big_ms.end(), o.big_ms.begin(), o.big_ms.end());
        update_ms.insert(update_ms.end(), o.update_ms.begin(), o.update_ms.end());
    }
    int bad() const { return bad_T + bad_uid + bad_val; }
};

std::vector<int> ints(const Array& a) {
    std::vector<int> v((size_t)a.count());
    for (int64_t i = 0; i < a.count(); i++) v[i] = (int)a.get(i);
    return v;
}

// One built case against the expected arrays.
void compare(const Tokens& got, const std::vector<float>& opt, const Cases& cs, size_t i, Result& res,
             const char* tag) {
    res.cases++;
    const int64_t t0 = cs.tok_off[i], T = cs.tok_off[i + 1] - t0;
    auto kind_of = [&](int64_t row) {
        int k = 0;
        while (k < NKIND && cs.tok[row * F + k] <= 0) k++;
        return k < NKIND ? k : 0;
    };
    if (got.T != T) {
        res.bad_T++;
        if (print_left-- > 0) {
            int want[NKIND] = {};
            for (int64_t r = t0; r < t0 + T; r++) want[kind_of(r)]++;
            std::printf("  %s case %zu team %d frame %d: T %d, python %lld; per kind c++/python:", tag, i, cs.team[i],
                        cs.frame[i], got.T, (long long)T);
            for (int k = 0; k < NKIND; k++) std::printf(" %s %d/%d", KIND_NAMES[k], got.count[k], want[k]);
            std::printf("\n");
        }
        return;
    }
    for (int64_t r = 0; r < T; r++) {
        if (got.tuid[r] != cs.tuid[t0 + r]) {
            res.bad_uid++;
            if (print_left-- > 0)
                std::printf("  %s case %zu team %d frame %d: uid order differs at token %lld (%s): %lld, python %lld\n",
                            tag, i, cs.team[i], cs.frame[i], (long long)r, KIND_NAMES[kind_of(t0 + r)],
                            (long long)got.tuid[r], (long long)cs.tuid[t0 + r]);
            return;
        }
    }
    double worst = 0;
    int wcol = 0, wkind = 0;
    int64_t wrow = 0;
    for (int64_t r = 0; r < T; r++) {
        int k = kind_of(t0 + r);
        res.tokens[k]++;
        const float* w = cs.tok + (t0 + r) * F;
        const float* g = got.tok.data() + r * F;
        for (int j = 0; j < F; j++) {
            double d = rel(g[j], w[j]);
            if (d > res.kind[k]) res.kind[k] = d;
            if (d > worst) worst = d, wcol = j, wkind = k, wrow = r;
        }
    }
    double gd = 0;
    int gcol = 0;
    for (int j = 0; j < NGLOB; j++) {
        double d = rel(got.glob[j], cs.glob[i * NGLOB + j]);
        if (d > gd) gd = d, gcol = j;
    }
    res.glob = std::max(res.glob, gd);
    double od = 0;
    const int64_t o0 = cs.opt_off[i], O = cs.opt_off[i + 1] - o0;
    if (cs.bdef[i] >= 0) {
        if ((int64_t)opt.size() != O * NSTAT) od = INFINITY;
        else
            for (int64_t j = 0; j < O * NSTAT; j++) od = std::max(od, rel(opt[j], cs.opt[o0 * NSTAT + j]));
        res.opt = std::max(res.opt, od);
    }
    if (worst > TOL || gd > TOL || od > TOL) {
        res.bad_val++;
        if (print_left-- > 0)
            std::printf("  %s case %zu team %d frame %d: worst token %lld (%s) column %d: %.9g, python %.9g (%.3g);"
                        " glob column %d %.3g; options %.3g\n", tag, i, cs.team[i], cs.frame[i], (long long)wrow,
                        KIND_NAMES[wkind], wcol, got.tok[wrow * F + wcol], cs.tok[(t0 + wrow) * F + wcol], worst, gcol,
                        gd, od);
    }
}

double now_ms() {
    using namespace std::chrono;
    return duration<double, std::milli>(steady_clock::now().time_since_epoch()).count();
}

// The recorded View cut to what a live game would hold just after frame f: rows up to f, features born by f
// (gone only if gone by f), queue items as far as the queues kept.
void grow_to(const View& full, int f, View& v, int64_t pos[9]) {
    auto upto = [&](const Table& src, Table& dst, int64_t& p) {
        while (p < src.rows() && src.at(p, 0) <= (float)f) dst.push(src.row(p++));
    };
    upto(full.units, v.units, pos[0]);
    upto(full.dead, v.dead, pos[1]);
    upto(full.hits, v.hits, pos[7]);
    upto(full.repeats, v.repeats, pos[8]);
    upto(full.econ, v.econ, pos[2]);
    upto(full.fin, v.fin, pos[6]);
    upto(full.orders, v.orders, pos[3]);
    while (pos[4] < (int64_t)full.queues.size() / 5 && full.queues[pos[4] * 5] <= f) {
        const int64_t* q = &full.queues[pos[4] * 5];
        v.queues.insert(v.queues.end(), q, q + 5);
        while (pos[5] < q[3] + q[4] && pos[5] < full.qitems.rows()) v.qitems.push(full.qitems.row(pos[5]++));
        pos[4]++;
    }
    v.feats.clear();
    for (int64_t i = 0; i < full.feats.rows(); i++) {
        const float* r = full.feats.row(i);
        if (r[5] > (float)f) continue;
        v.feats.push(r);
        if (r[6] > (float)f) v.feats.at(v.feats.rows() - 1, 6) = 1e9f;
    }
}

bool run_game(const std::string& dir, int gi, Result& full_res, Result& grow_res) {
    char name[16];
    std::snprintf(name, sizeof name, "%02d", gi);
    Arrays va, ca;
    std::string err;
    if (!load_arrays(dir + "/" + name + ".view.bla", va, err)) return false;
    View view;
    if (!view_from_arrays(va, view, err) || !load_arrays(dir + "/" + name + ".cases.bla", ca, err)) {
        std::printf("%s: %s\n", name, err.c_str());
        return false;
    }
    Cases cs;
    cs.team = ints(ca["team"]);
    cs.frame = ints(ca["frame"]);
    cs.nprev = ints(ca["nprev"]);
    cs.bdef = ints(ca["bdef"]);
    for (int64_t i = 0; i < ca["tok_off"].count(); i++) cs.tok_off.push_back((int64_t)ca["tok_off"].get(i));
    for (int64_t i = 0; i < ca["opt_off"].count(); i++) cs.opt_off.push_back((int64_t)ca["opt_off"].get(i));
    cs.tok = ca["tok"].as<float>();
    cs.glob = ca["glob"].as<float>();
    cs.opt = ca["opt"].as<float>();
    cs.py_ms = ca["py_ms"].as<float>();
    cs.tuid = ca["tuid"].as<int64_t>();
    int players = 0;
    for (auto& [t, info] : view.teams)
        if (std::find(view.allies.begin(), view.allies.end(), info.ally) != view.allies.end()) players++;
    const bool big = players >= 11;

    Result fr, gr;
    Tokenizer tz;
    double t_init = now_ms();
    tz.init(view);
    t_init = now_ms() - t_init;
    Tokens tok;
    std::vector<double> py;
    for (size_t i = 0; i < cs.n(); i++) {
        double best = 1e18;
        for (int rep = 0; rep < 3; rep++) {  // the machine is shared: the least of 3
            double t = now_ms();
            tz.build(view, cs.team[i], cs.frame[i], cs.nprev[i], tok);
            best = std::min(best, now_ms() - t);
        }
        fr.ms.push_back(best);
        if (big && cs.frame[i] >= 7 * 60 * FPS) fr.big_ms.push_back(best);
        py.push_back(cs.py_ms[i]);
        compare(tok, tz.option_stats(cs.bdef[i]), cs, i, fr, "full");
    }

    // grown: the same cases in frame order on one Tokenizer over a View that only ever gains rows
    View v = view;
    v.units.clear();
    v.dead.clear();
    v.hits.clear();
    v.repeats.clear();
    v.fin.clear();
    v.econ.clear();
    v.orders.clear();
    v.queues.clear();
    v.qitems.clear();
    v.feats.clear();
    Tokenizer tg;
    tg.init(v);
    std::vector<size_t> order(cs.n());
    for (size_t i = 0; i < order.size(); i++) order[i] = i;
    std::stable_sort(order.begin(), order.end(), [&](size_t a, size_t b) { return cs.frame[a] < cs.frame[b]; });
    int64_t pos[9] = {};
    for (size_t i : order) {
        grow_to(view, cs.frame[i], v, pos);
        double t = now_ms();
        tg.update(v);  // indexing the new rows is timed apart: live it happens as rows come, not per build
        gr.update_ms.push_back(now_ms() - t);
        t = now_ms();
        tg.build(v, cs.team[i], cs.frame[i], cs.nprev[i], tok);  // once: the first build on fresh rows
        t = now_ms() - t;
        gr.ms.push_back(t);
        if (big && cs.frame[i] >= 7 * 60 * FPS) gr.big_ms.push_back(t);
        compare(tok, tg.option_stats(cs.bdef[i]), cs, i, gr, "grow");
    }
    std::sort(fr.ms.begin(), fr.ms.end());
    std::sort(py.begin(), py.end());
    std::printf("%s %2d players %3d cases  full: %d bad  grow: %d bad  c++ median %.3f ms max %.3f, python median %.2f ms,"
                " init %.1f ms\n", name, players, fr.cases, fr.bad(), gr.bad(), fr.ms[fr.ms.size() / 2], fr.ms.back(),
                py[py.size() / 2], t_init);
    full_res.merge(fr);
    grow_res.merge(gr);
    return true;
}

void stats_line(const char* what, std::vector<double> v) {
    if (v.empty()) return;
    std::sort(v.begin(), v.end());
    std::printf("  %-34s n %5zu  median %.3f ms  p95 %.3f ms  worst %.3f ms\n", what, v.size(), v[v.size() / 2],
                v[std::min(v.size() - 1, v.size() * 95 / 100)], v.back());
}

void report(const char* what, const Result& r) {
    std::printf("%s: %d cases, %d with a different token count, %d with a different uid order, %d off by more than "
                "%g\n  max difference per kind:", what, r.cases, r.bad_T, r.bad_uid, r.bad_val, TOL);
    for (int k = 0; k < NKIND; k++) std::printf(" %s %.2g", KIND_NAMES[k], r.kind[k]);
    std::printf("; glob %.2g; options %.2g\n  tokens compared per kind:", r.glob, r.opt);
    for (int k = 0; k < NKIND; k++) std::printf(" %s %lld", KIND_NAMES[k], (long long)r.tokens[k]);
    std::printf("\n");
}

}  // namespace

int main(int argc, char** argv) {
    if (argc < 2) {
        std::printf("usage: token_parity <dir with NN.view.bla and NN.cases.bla>\n");
        return 2;
    }
    std::string dir = argv[1];
    Result full, grow;
    int games = 0;
    while (run_game(dir, games, full, grow)) games++;
    if (!games) {
        std::printf("no games in %s\n", dir.c_str());
        return 2;
    }
    std::printf("\n%d games\n", games);
    report("full view", full);
    report("grown view", grow);
    std::printf("time per build (one core):\n");
    stats_line("full view, every case (least of 3)", full.ms);
    stats_line("full view, 16 players, minute 7-8", full.big_ms);
    stats_line("grown view, every case", grow.ms);
    stats_line("grown view, 16 players, minute 7-8", grow.big_ms);
    stats_line("grown view, indexing rows between", grow.update_ms);
    bool pass = full.bad() == 0 && grow.bad() == 0;
    std::printf("%s\n", pass ? "PASS" : "FAIL");
    return pass ? 0 : 1;
}
