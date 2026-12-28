// The C++ decision against Python's (tools/opening_export.py cases): same inputs, same uniforms, same parts drawn.
//   net_parity <onnx folder> <onnxruntime library> [n]  reads <onnx folder>/cases.bla; n: that many at once, each on its own thread
//   with its own Net, all on the one loaded network, as the seats of a game are; every one must match
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <map>
#include <thread>
#include <vector>

#include "../src/arrays.h"
#include "../src/line.h"
#include "../src/net.h"

static int check(int argc, char** argv) {
    if (argc < 3) {
        std::printf("net_parity <onnx folder> <onnxruntime library>\n");
        return 2;
    }
    {   // draw(): chances 1, 0.5, 0.04, 0.001 of the best's; a floor of 0.05 leaves the first two, in their own shares
        const float l[4] = {0.f, -0.6931472f, -3.2188758f, -6.9077553f};
        int hit[2][4] = {{0}};
        for (int i = 0; i < 10000; i++)
            for (int w = 0; w < 2; w++) hit[w][bl::draw(l, 4, (i + 0.5f) / 10000, nullptr, 1, w ? 0.05 : 0)]++;
        const bool ok = hit[0][2] > 200 && hit[0][3] > 0 && !hit[1][2] && !hit[1][3] && std::abs(hit[1][0] - 6667) < 3;
        std::printf("draw floor %s: %d %d %d %d -> %d %d %d %d\n", ok ? "ok" : "WRONG", hit[0][0], hit[0][1], hit[0][2], hit[0][3], hit[1][0], hit[1][1], hit[1][2], hit[1][3]);
        if (!ok) return 1;
    }
    std::string err, folder = argv[1];
    bl::Arrays a;
    if (!bl::load_arrays(folder + "/cases.bla", a, err)) {
        std::printf("%s\n", err.c_str());
        return 2;
    }
    bl::Net net;
    if (!net.load(folder, argv[2], 1, err)) {
        std::printf("load: %s\n", err.c_str());
        return 2;
    }
    const bl::Array &tok = a["tok"], &tuid = a["tuid"], &glob = a["glob"], &cs = a["case"], &us = a["us"],
                    &od = a["optdef"], &opt = a["opt"], &ud = a["unitdef"], &want = a["want"];
    const int64_t N = cs.dims[0], NUS = us.dims[1], WN = want.dims[1];  // older cases: 11 uniforms, no group
    int bad = 0, kinds[bl::NET_NK] = {};
    int advised = 0;
    int64_t joined = 0, lines = 0, grids = 0;
    double enc = 0, heads = 0, worst_p = 0;
    for (int64_t c = 0; c < N; c++) {
        const int64_t toff = (int64_t)cs.get(c * 4), T = (int64_t)cs.get(c * 4 + 1), o0 = (int64_t)cs.get(c * 4 + 2),
                      o1 = (int64_t)cs.get(c * 4 + 3);
        std::vector<float> tk(tok.as<float>() + toff * bl::NET_F, tok.as<float>() + (toff + T) * bl::NET_F);
        std::vector<int64_t> tu(tuid.as<int64_t>() + toff, tuid.as<int64_t>() + toff + T);
        std::vector<float> gl(glob.as<float>() + c * bl::NET_NG, glob.as<float>() + (c + 1) * bl::NET_NG);
        std::map<int64_t, int> def_of;
        for (int64_t i = 0; i < ud.dims[0]; i++)
            if ((int64_t)ud.get(i * 3) == c) def_of[(int64_t)ud.get(i * 3 + 1)] = (int)ud.get(i * 3 + 2);
        std::map<int, std::vector<float>> opts;
        for (int64_t i = o0; i < o1; i++) {
            const int d = (int)od.get(i * 4 + 1);
            const int64_t off = (int64_t)od.get(i * 4 + 2), n = (int64_t)od.get(i * 4 + 3);
            opts[d].assign(opt.as<float>() + off * bl::NET_NSTAT, opt.as<float>() + (off + n) * bl::NET_NSTAT);
        }
        auto opts_of = [&](int64_t uid) { return opts[def_of.count(uid) ? def_of[uid] : 0]; };
        bl::Decision d;
        net.prepare(tk, tu);
        float uc[bl::NET_NUS];
        for (int k = 0; k < bl::NET_NUS; k++) uc[k] = k < NUS ? us.as<float>()[c * NUS + k] : 0.5f;
        bl::Advice adv;      // asked in every case: the decision must stay Python's
        for (size_t i = 0; i < tu.size() && adv.unit < 0; i++)
            if (tk[i * bl::NET_F] > 0 && !opts_of(tu[i]).empty()) adv.unit = tu[i];
        if (!net.decide(tk, tu, gl, opts_of, uc, d, err, -1, &adv)) {
            std::printf("case %lld: %s\n", (long long)c, err.c_str());
            return 1;
        }
        if (d.kind >= 0) kinds[d.kind]++;
        if (adv.ok) {
            double sum = 0;
            for (auto& w : adv.what) sum += w.second;
            advised++;
            if (std::fabs(sum - 1) > 1e-4) bad++, std::printf("case %lld advice sums to %.5f\n", (long long)c, sum);
        }
        enc += net.ms_encode;
        heads += net.ms_heads;
        // want: unit, kind, mode, what, cell, fine, finer, face, tgt, state, p_act[, units joined, sum of their
        // token indices + 1] (opening_export.cases)
        const int NW = 10;
        const float* w = want.as<float>() + c * WN;
        const int got[NW] = {d.act || d.unit >= 0 ? (int)d.unit : -1, d.kind, d.mode, d.what, d.cell, d.fine, d.finer,
                             d.face, d.tgt, d.state};
        bool same = true;
        for (int k = 0; k < NW; k++) same &= got[k] == (int)w[k];
        int64_t wsum = 0;
        for (int t : d.with_tok) wsum += t + 1;
        if (WN >= NW + 3) {
            same &= (int64_t)d.with_tok.size() == (int64_t)w[NW + 1] && wsum == (int64_t)w[NW + 2];
            joined += (int64_t)d.with_tok.size();
        }
        if (WN >= NW + 7) {    // the line: gap, dir, sn drawn and the laid-out line's value (opening_export.line_want)
            const float* lw = w + NW + 3;
            same &= d.gap == (int)lw[0] && d.dir == (int)lw[1] && d.sn == (int)lw[2];
            double val = -1;
            if (d.gap > 0 && d.dir >= 0) {
                const int OPOS = 9 + bl::NET_NSTAT;     // token columns x/8192, z/8192 (9 token kinds first)
                const float gap = d.sn < 0 ? (float)(4.0 * std::pow(2.0, (d.gap - 1 + 0.5) / 8)) : (float)(16 * d.gap);
                const double ang = (d.dir + (d.sn >= 0 && d.dir % (bl::NET_NDIR / 4) == 0 ? 0.0 : 0.5)) * 2 * 3.14159265358979323846 / bl::NET_NDIR;
                if (d.sn < 0) {
                    std::vector<bl::XZ> starts;
                    starts.push_back({tk[(size_t)d.unit_tok * bl::NET_F + OPOS] * 8192.f,
                                      tk[(size_t)d.unit_tok * bl::NET_F + OPOS + 1] * 8192.f});
                    for (int t : d.with_tok)
                        starts.push_back({tk[(size_t)t * bl::NET_F + OPOS] * 8192.f, tk[(size_t)t * bl::NET_F + OPOS + 1] * 8192.f});
                    bl::formation({d.x, d.z}, gap, ang, starts, &val, 1 << 30);
                } else {
                    val = 0;
                    const float across = (float)(16 * (d.across / 2 + 1) * (d.across % 2 ? 1 : -1));
                    for (const bl::XZ& p : d.rows > 0 ? bl::build_grid({d.x, d.z}, gap, ang, d.sn + 2, d.rows + 1, across)
                                                      : bl::build_line({d.x, d.z}, gap, ang, d.sn + 2)) val += (double)p.x + p.z;
                    grids += d.rows > 0;
                }
                lines++;
            }
            const double tol = std::max(2.0, std::fabs((double)lw[3]) * 1e-4);
            if (std::fabs(val - lw[3]) > tol) {
                same = false;
                std::printf("case %lld line value got %.1f want %.1f\n", (long long)c, val, (double)lw[3]);
            }
        }
        if (WN >= NW + 8) same &= d.rad == (int)w[NW + 7];     // a circle's size
        if (WN >= NW + 10) same &= d.rows == (int)w[NW + 8] && d.across == (int)w[NW + 9];     // a grid
        worst_p = std::max(worst_p, (double)std::fabs(d.p_act - w[NW]));
        if (!same) {
            bad++;
            std::printf("case %lld T %lld differs: got", (long long)c, (long long)T);
            for (int k = 0; k < NW; k++) std::printf(" %d", got[k]);
            std::printf("  want");
            for (int k = 0; k < NW; k++) std::printf(" %d", (int)w[k]);
            if (WN >= NW + 3) std::printf("  group got %zu/%lld want %d/%d", d.with_tok.size(), (long long)wsum, (int)w[NW + 1], (int)w[NW + 2]);
            std::printf("\n");
        }
    }
    std::printf("advice given in %d cases\n", advised);
    std::printf("kinds drawn:");
    for (int k = 0; k < bl::NET_NK; k++)
        if (kinds[k]) std::printf(" %d:%d", k, kinds[k]);
    std::printf("\nunits joined a group order: %lld; lines laid out: %lld, grids %lld\n", (long long)joined, (long long)lines, (long long)grids);
    std::printf("%lld cases, %d differ; act chance worst difference %.2e; per decision: encode %.1f ms, heads %.1f ms\n",
                (long long)N, bad, worst_p, enc / N, heads / N);
    return bad ? 1 : 0;
}

int main(int argc, char** argv) {
    const int n = argc > 3 ? std::atoi(argv[3]) : 1;
    if (n <= 1) return check(argc, argv);
    std::vector<int> r(n, -1);
    std::vector<std::thread> t;
    bl::Net keep;       // held here, so that every thread's is the same loaded one
    std::string err;
    if (!keep.load(argv[1], argv[2], 1, err)) {
        std::printf("load: %s\n", err.c_str());
        return 2;
    }
    for (int i = 0; i < n; i++) t.emplace_back([&, i] { r[i] = check(argc, argv); });
    int bad = 0;
    for (int i = 0; i < n; i++) t[i].join(), bad += r[i] != 0;
    std::printf("%d at once, %d with a difference\n", n, bad);
    return bad ? 1 : 0;
}
