// The zone builder against tools/armynet/m3_data.py on recorded games (m3_dump.py writes the game and the Mac's states):
//   m3parity <dump.bin> [--model m3-step3.onnx] [--threads 1]
// Builds every state's four inputs from the game's rows as the helper would, compares planes and groups after rounding
// both to float16 (training stored them so), gmask and gcell exactly, then runs the zone model on our inputs and
// compares the real groups' logits.
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <map>
#include <set>
#include <string>

#include "binio.h"
#include "half.h"
#include "model.h"
#include "zones.h"

using namespace armynet;

int main(int argc, char** argv) {
    if (argc < 2) {
        std::fprintf(stderr, "m3parity <dump.bin> [--model m3-step3.onnx] [--threads 1]\n");
        return 2;
    }
    std::string model;
    int threads = 1;
    bool round16 = false;
    for (int i = 2; i < argc; i++)
        if (!std::strcmp(argv[i], "--f16")) round16 = true;
    for (int i = 2; i + 1 < argc; i++) {
        if (!std::strcmp(argv[i], "--model")) model = argv[i + 1];
        if (!std::strcmp(argv[i], "--threads")) threads = std::atoi(argv[i + 1]);
    }
    std::map<std::string, Arr> A;
    for (auto& a : read_bin(argv[1])) A[a.name] = std::move(a);
    auto F = [&](const char* n) { return A.at(n).as<float>(); };
    auto Q = [&](const char* n) { return A.at(n).as<int64_t>(); };
    auto B = [&](const char* n) { return A.at(n).as<uint8_t>(); };

    zone::Defs D;
    const int64_t nd = A.at("d_cls").count();
    for (int64_t d = 0; d < nd; d++) {
        D.cls.push_back(Q("d_cls")[d]);
        D.hp.push_back(F("d_hp")[d]), D.speed.push_back(F("d_speed")[d]), D.range.push_back(F("d_range")[d]);
        D.g.push_back(F("d_g")[d]), D.a.push_back(F("d_a")[d]), D.sight.push_back(F("d_sight")[d]);
        D.radar.push_back(F("d_radar")[d]), D.income.push_back(F("d_income")[d]);
        D.eco.push_back(B("d_eco")[d]), D.factory.push_back(B("d_factory")[d]), D.maker.push_back(B("d_maker")[d]);
        std::array<float, 5> mv;
        for (int j = 0; j < 5; j++) mv[j] = F("d_move")[d * 5 + j];
        D.move.push_back(mv);
    }
    const int cp = static_cast<int>(A.at("ref_planes").shape.at(1));
    if (A.count("d_ext"))
        for (int64_t d = 0; d < nd; d++) D.ext.push_back(B("d_ext")[d]);
    std::vector<std::array<float, 2>> spots;
    if (A.count("spots"))
        for (int64_t i = 0; i + 1 < A.at("spots").count(); i += 2) spots.push_back({F("spots")[i], F("spots")[i + 1]});
    if (cp >= 33 && (D.ext.empty() || spots.empty())) std::printf("warning: %d planes but the file has no d_ext or spots\n", cp);
    std::unordered_map<int, int> ally_of;
    for (int64_t i = 0; i < A.at("team_ids").count(); i++)
        ally_of[static_cast<int>(Q("team_ids")[i])] = static_cast<int>(Q("team_ally")[i]);
    std::vector<int> allies;
    for (int64_t i = 0; i < A.at("allies").count(); i++) allies.push_back(static_cast<int>(Q("allies")[i]));

    const Arr& ua = A.at("units");
    Rows rows(static_cast<size_t>(ua.shape[0]));
    std::memcpy(rows.data(), ua.data.data(), rows.size() * sizeof(Row));
    zone::Rowset R;
    R.build(std::move(rows), D, ally_of, false);
    const Arr& ha = A.at("hits");
    std::vector<Hit> hits(static_cast<size_t>(ha.shape[0]));
    std::memcpy(hits.data(), ha.data.data(), hits.size() * sizeof(Hit));
    std::vector<zone::RHit> rh;
    zone::resolve_hits(R, hits, rh);
    auto has_flag = [&](const char* fl) {
        for (int i = 2; i < argc; i++)
            if (!std::strcmp(argv[i], fl)) return true;
        return false;
    };
    const auto t_marks = std::chrono::steady_clock::now();
    const AbsMarks marks = zone::marks_of(R, D, allies, nullptr, has_flag("--absent-grid") ? 300 : 30);
    const bool hp_abs = has_flag("--hp-abs");  // the live2h health inputs (M3_HPABS=1 on the reference side)
    std::printf("rows %zu hits %zu marks %zu (%.1f s)\n", R.U.size(), rh.size(), marks.size(),
                std::chrono::duration<double>(std::chrono::steady_clock::now() - t_marks).count());

    const Arr& ha2 = A.at("heights");
    std::vector<float> heights(F("heights"), F("heights") + ha2.count());
    zone::Map M;
    M.setup(static_cast<int>(Q("map")[0]), static_cast<int>(Q("map")[1]), heights, static_cast<int>(ha2.shape[0]),
            static_cast<int>(ha2.shape[1]));
    const double med = A.at("med_range").as<double>()[0];
    const Arr& rec = A.at("rec");
    const double* rv = rec.as<double>();

    bool live = false, seen_rd = false, med_live = false, own_carry = false, show_states = false, absent_grid = false;
    std::map<int64_t, std::map<int64_t, double>> medg;  // allyteam -> grid frame -> med_range
    std::string csv;
    for (int i = 2; i < argc; i++) {
        if (!std::strcmp(argv[i], "--live")) live = true;
        if (!std::strcmp(argv[i], "--seen")) seen_rd = true;
        if (!std::strcmp(argv[i], "--medlive")) med_live = true;
        if (!std::strcmp(argv[i], "--own-static-carry")) own_carry = true;
        if (!std::strcmp(argv[i], "--show-states")) show_states = true;
        if (!std::strcmp(argv[i], "--absent-grid")) absent_grid = true;
        if (!std::strcmp(argv[i], "--csv") && i + 1 < argc) csv = argv[i + 1];
    }
    struct Ev {
        int64_t f;
        const char* why;
    };
    struct Prev {
        int k = -1;
        float x = 0, z = 0;
        bool any = false;
    };
    std::unordered_map<int64_t, Prev> sprev;
    std::unordered_map<int64_t, Ev> slast;   // unit -> last seen event
    std::map<int64_t, std::unordered_map<int64_t, Ev>> lastsrc;  // state -> unit -> last event used
    // --live: the game played to the helper's History 10 frames at a time, as states arrive in play; each parity state
    // built from what the helper holds then (folded store, hits resolved on arrival, plane 0 kept from 10 s and 60 s
    // before, sight sampled on the 300-frame grid), as zone_serve.cpp builds it
    std::map<int64_t, zone::Out> live_out;
    std::map<int64_t, std::vector<std::vector<int64_t>>> live_members;
    if (live) {
        Tables T;
        T.nd = nd;
        T.cls = D.cls;
        T.a_static.resize(nd), T.a_sight.resize(nd);
        for (int64_t d = 0; d < nd; d++) {
            T.a_static[d] = D.cls[d] == 0, T.a_sight[d] = D.sight[d];
            if (D.cls[d] == 0) T.static_defs.push_back(d);
        }
        int maxteam = 0;
        for (auto& kv : ally_of) maxteam = std::max(maxteam, kv.first), T.ally_of[kv.first] = kv.second;
        T.lut.assign(maxteam + 1, -9);
        for (auto& kv : ally_of) T.lut[kv.first] = kv.second;
        std::map<int64_t, std::vector<int64_t>> want;  // frame -> parity state indices
        std::set<int64_t> p0_need;
        for (int64_t s = 0; s < A.at("seat").count(); s++) {
            const int64_t f = Q("frame")[s];
            want[f].push_back(s);
            p0_need.insert(f - 300), p0_need.insert(f - 1800);
        }
        const int64_t last_f = want.empty() ? 0 : want.rbegin()->first;
        History H;
        std::map<int64_t, std::map<int64_t, std::vector<double>>> ring;  // team -> frame -> raw plane 0
        std::map<int64_t, zone::Seen> lseen;
        std::vector<zone::RHit> lhits;
        Rows prev;
        size_t hi = 0;
        const auto& RU = R.U;
        for (int64_t fr = 0; fr <= last_f; fr += 10) {
            State st;
            st.frame = fr;
            while (hi < RU.size() && R.frames[hi] < fr) hi++;
            size_t e = hi;
            while (e < RU.size() && R.frames[e] == fr) st.units.push_back(RU[e]), e++;
            for (auto& h : hits)
                if (h.v[0] > fr - 10 && h.v[0] <= fr) st.hits.push_back(h);
            if (st.units.empty()) continue;
            if (seen_rd)
                for (auto& r : st.units) {  // zone_pre's rule
                    const int64_t uid = static_cast<int64_t>(r.v[1]);
                    const int cmd = static_cast<int>(r.v[11]);
                    auto& pv = sprev[uid];
                    if (cmd >= 0 && (cmd != pv.k || std::hypot(r.v[12] - pv.x, r.v[13] - pv.z) > 100))
                        slast[uid] = {fr, !pv.any ? "first sample" : cmd != pv.k ? "id change" : "target move"};
                    pv.k = cmd, pv.x = r.v[12], pv.z = r.v[13], pv.any = true;
                }
            H.absent_step = absent_grid ? 300 : 30;
            H.push(st, T, static_cast<int>(allies.size()), allies, true);
            if (!st.hits.empty()) {
                Rows both = prev;
                both.insert(both.end(), st.units.begin(), st.units.end());
                zone::Rowset RR;
                RR.build(std::move(both), D, ally_of, true);
                zone::resolve_hits(RR, st.hits, lhits);
            }
            prev = st.units;
            const bool grid = fr % 300 == 0, need_p0 = p0_need.count(fr) > 0, need_state = want.count(fr) > 0;
            if (!grid && !need_p0 && !need_state) continue;
            zone::Rowset LR;
            LR.build(H.units(fr, T), D, ally_of, true);
            const AbsMarks lm = zone::marks_of(LR, D, allies, &H.absent, absent_grid ? 300 : 30);
            for (auto& kv : ally_of) {
                const int64_t t = kv.first, ally = kv.second;
                int k = 0;
                while (allies[k] != ally) k++;
                if (grid) zone::seen_sample(LR, D, M, t, fr, lseen[t]);
                if (grid && med_live && !medg[ally].count(fr)) {
                    std::vector<int64_t> defs;
                    for (size_t i = 0; i < LR.U.size(); i++)
                        if (LR.ually[i] == ally || ((static_cast<int64_t>(LR.U[i].v[10]) >> (2 * k)) & 1)) defs.push_back(LR.udef[i]);
                    medg[ally][fr] = zone::med_range_of(D, defs);
                }
                zone::Mem pm;
                if (need_p0) zone::memory(LR, D, k, ally, fr, true, lm, pm, hp_abs), ring[t][fr] = zone::raw_p0(pm, M);
            }
            if (!need_state) continue;
            for (int64_t s : want[fr]) {
                const int64_t t = Q("seat")[s], ally = ally_of.at(static_cast<int>(t));
                int k = 0;
                while (allies[k] != ally) k++;
                std::unordered_map<int64_t, int64_t> last;
                auto& src = lastsrc[s];
                for (int64_t i = 0; i < rec.shape[0]; i++)
                    if (static_cast<int64_t>(rv[i * 3 + 1]) == t && rv[i * 3] <= fr) {
                        last[static_cast<int64_t>(rv[i * 3 + 2])] = static_cast<int64_t>(rv[i * 3]);
                        src[static_cast<int64_t>(rv[i * 3 + 2])] = {static_cast<int64_t>(rv[i * 3]), "decision row"};
                    }
                if (seen_rd)
                    for (size_t i = 0; i < LR.U.size(); i++) {
                        if (static_cast<int64_t>(LR.U[i].v[3]) != t) continue;
                        const int64_t uid = static_cast<int64_t>(LR.U[i].v[1]);
                        auto e = slast.find(uid);
                        if (e == slast.end()) continue;
                        auto it = last.find(uid);
                        if (it == last.end() || e->second.f > it->second) last[uid] = e->second.f, src[uid] = e->second;
                    }
                auto p10 = ring[t].find(fr - 300), p60 = ring[t].find(fr - 1800);
                zone::In in;
                double mr = med;
                if (med_live) {
                    auto g = medg[ally].find(fr / 300 * 300);
                    mr = g == medg[ally].end() ? 400.0 : g->second;
                }
                in.R = &LR, in.D = &D, in.M = &M, in.med_range = mr, in.team = t, in.ally = ally, in.k = k, in.f = fr;
                in.own_static_carry = own_carry;
                in.marks = &lm, in.p0_10 = p10 == ring[t].end() ? nullptr : &p10->second;
                in.p0_60 = p60 == ring[t].end() ? nullptr : &p60->second;
                in.seen = &lseen[t], in.hits = &lhits, in.last_order = &last; in.cp = cp, in.spots = &spots, in.hp_abs = hp_abs;
                zone::build(in, live_out[s]);
            }
        }
        std::printf("live replay to frame %lld: %zu states built from the helper's history\n", (long long)last_f,
                    live_out.size());
    }

    Net net;
    std::string err;
    const bool run_model = !model.empty();
    if (run_model && !net.load_zone(model, threads, err)) {
        std::fprintf(stderr, "model: %s\n", err.c_str());
        return 1;
    }
    const int64_t S = A.at("seat").count();
    int64_t bad_p = 0, bad_g = 0, bad_m = 0, el_p = 0, el_g = 0;
    double max_logit = 0, ms_build = 0, ms_model = 0;
    std::map<int, int64_t> bad_plane;
    std::map<int64_t, std::array<int64_t, 2>> by_phase;  // f % 300 -> states, states with any mismatch
    std::map<int64_t, zone::Seen> seen;
    FILE* gcsv = csv.empty() ? nullptr : std::fopen((csv + "-groups.csv").c_str(), "w");
    if (gcsv) std::fprintf(gcsv, "state,frame,seat,group,f12_ref,f12_mine,gmask_ref,gmask_mine,gcell_ref,gcell_mine\n");
    std::vector<std::pair<double, int64_t>> worst;  // max |f12 diff| per state
    for (int64_t s = 0; s < S; s++) {
        const int64_t t = Q("seat")[s], f = Q("frame")[s];
        const int64_t ally = ally_of.at(static_cast<int>(t));
        int k = 0;
        while (allies[k] != ally) k++;
        const auto t0 = std::chrono::steady_clock::now();
        zone::Seen& sn = seen[t];
        for (int64_t st = sn.steps.empty() ? 0 : sn.steps.back() + 300; st <= f; st += 300)
            zone::seen_sample(R, D, M, t, st, sn);
        std::vector<double> p10, p60;
        zone::Mem pm;
        if (f - 300 > 0) zone::memory(R, D, k, ally, f - 300, true, marks, pm, hp_abs), p10 = zone::raw_p0(pm, M);
        if (f - 1800 > 0) zone::memory(R, D, k, ally, f - 1800, true, marks, pm, hp_abs), p60 = zone::raw_p0(pm, M);
        std::unordered_map<int64_t, int64_t> last;
        for (int64_t i = 0; i < rec.shape[0]; i++)
            if (static_cast<int64_t>(rv[i * 3 + 1]) == t && rv[i * 3] <= f)
                last[static_cast<int64_t>(rv[i * 3 + 2])] = static_cast<int64_t>(rv[i * 3]);
        zone::In in;
        in.R = &R, in.D = &D, in.M = &M, in.med_range = med, in.team = t, in.ally = ally, in.k = k, in.f = f;
        in.own_static_carry = own_carry;
        in.marks = &marks, in.p0_10 = p10.empty() ? nullptr : &p10, in.p0_60 = p60.empty() ? nullptr : &p60;
        in.seen = &sn, in.hits = &rh, in.last_order = &last; in.cp = cp, in.spots = &spots, in.hp_abs = hp_abs;
        zone::Out o;
        if (live) o = live_out[s];
        else zone::build(in, o);
        ms_build += std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count() * 1000;
        const float* rp = F("ref_planes") + s * cp * zone::NCELL;
        int printed = 0;
        const int64_t bad_before = bad_p + bad_g + bad_m;
        for (int64_t e = 0; e < cp * zone::NCELL; e++) {
            el_p++;
            if (f16(o.planes[e]) != f16(rp[e])) {
                bad_p++, bad_plane[static_cast<int>(e / zone::NCELL)]++;
                if (printed++ < 3 && (s < 4 || show_states))
                    std::printf("  s%lld f%lld plane %lld cell %lld: mine %.6g ref %.6g\n", (long long)s, (long long)f,
                                (long long)(e / zone::NCELL), (long long)(e % zone::NCELL), o.planes[e], rp[e]);
            }
        }
        const float* rg = F("ref_groups") + s * zone::MAXG * zone::GF;
        for (int64_t e = 0; e < zone::MAXG * zone::GF; e++) {
            el_g++;
            if (f16(o.groups[e]) != f16(rg[e])) {
                bad_g++;
                if (printed++ < 6 && (s < 4 || show_states))
                    std::printf("  s%lld f%lld group %lld feat %lld: mine %.6g ref %.6g\n", (long long)s, (long long)f,
                                (long long)(e / zone::GF), (long long)(e % zone::GF), o.groups[e], rg[e]);
            }
        }
        for (int j = 0; j < zone::MAXG; j++)
            if (o.gmask[j] != B("ref_gmask")[s * zone::MAXG + j] || o.gcell[j] != Q("ref_gcell")[s * zone::MAXG + j]) bad_m++;
        {
            double wd = 0;
            for (int j = 0; j < zone::MAXG; j++) {
                const bool mr = B("ref_gmask")[s * zone::MAXG + j], mm = o.gmask[j];
                if (!mr && !mm) continue;
                const float a = rg[j * zone::GF + 12], b = o.groups[j * zone::GF + 12];
                if (mr && mm) wd = std::max(wd, static_cast<double>(std::fabs(a - b)));
                if (gcsv)
                    std::fprintf(gcsv, "%lld,%lld,%lld,%d,%.5f,%.5f,%d,%d,%lld,%lld\n", (long long)s, (long long)f, (long long)t, j,
                                 a, b, mr ? 1 : 0, mm ? 1 : 0, (long long)Q("ref_gcell")[s * zone::MAXG + j], (long long)o.gcell[j]);
            }
            worst.push_back({wd, s});
            if (live && gcsv) live_members[s] = o.members;
        }
        by_phase[f % 300][0]++, by_phase[f % 300][1] += (bad_p + bad_g + bad_m) > bad_before;
        if (show_states && (bad_p + bad_g + bad_m) > bad_before) {
            std::printf("  state s%lld f%lld t%lld:", (long long)s, (long long)f, (long long)t);
            for (int p = 0; p < cp; p++) {
                int n = 0;
                for (int64_t c = 0; c < zone::NCELL; c++)
                    n += f16(o.planes[p * zone::NCELL + c]) != f16(rp[p * zone::NCELL + c]);
                if (n) std::printf(" p%d=%d", p, n);
            }
            std::printf("\n");
        }
        if (run_model) {
            if (round16) {  // the reference ran on float16-stored inputs
                for (auto& v : o.planes) v = from16(f16(v));
                for (auto& v : o.groups) v = from16(f16(v));
            }
            std::vector<Tensor> tin(4), tout;
            tin[0] = {"planes", 1, {1, cp, zone::PAD, zone::PAD}, {}};
            tin[0].data.resize(o.planes.size() * 4), std::memcpy(tin[0].data.data(), o.planes.data(), tin[0].data.size());
            tin[1] = {"groups", 1, {1, zone::MAXG, zone::GF}, {}};
            tin[1].data.resize(o.groups.size() * 4), std::memcpy(tin[1].data.data(), o.groups.data(), tin[1].data.size());
            tin[2] = {"gmask", 9, {1, zone::MAXG}, std::vector<uint8_t>(o.gmask.begin(), o.gmask.end())};
            tin[3] = {"gcell", 7, {1, zone::MAXG}, {}};
            tin[3].data.resize(zone::MAXG * 8), std::memcpy(tin[3].data.data(), o.gcell.data(), tin[3].data.size());
            const auto t1 = std::chrono::steady_clock::now();
            if (!net.run("zone", tin, tout, err)) {
                std::fprintf(stderr, "run: %s\n", err.c_str());
                return 1;
            }
            ms_model += std::chrono::duration<double>(std::chrono::steady_clock::now() - t1).count() * 1000;
            const float* mine = tout[0].as<float>();
            const float* ref = F("ref_logits") + s * zone::MAXG * zone::NOUT;
            for (int j = 0; j < o.n; j++)
                for (int c = 0; c < zone::NOUT; c++) {
                    const float a = mine[j * zone::NOUT + c], b = ref[j * zone::NOUT + c];
                    if (b > -1e3f) max_logit = std::max(max_logit, static_cast<double>(std::fabs(a - b)));
                }
        }
    }
    if (gcsv) {
        std::fclose(gcsv);
        std::sort(worst.rbegin(), worst.rend());
        FILE* mc = std::fopen((csv + "-members.csv").c_str(), "w");
        std::fprintf(mc, "state,frame,seat,group,uid,last_frame,rule,f12_diff\n");
        for (size_t w = 0; w < std::min<size_t>(3, worst.size()); w++) {
            const int64_t s = worst[w].second;
            auto& src = lastsrc[s];
            auto& mem = live_members[s];
            for (size_t j = 0; j < mem.size(); j++)
                for (int64_t uid : mem[j]) {
                    auto e = src.find(uid);
                    std::fprintf(mc, "%lld,%lld,%lld,%zu,%lld,%lld,%s,%.4f\n", (long long)s, (long long)Q("frame")[s],
                                 (long long)Q("seat")[s], j, (long long)uid, e == src.end() ? -1LL : (long long)e->second.f,
                                 e == src.end() ? "none" : e->second.why, worst[w].first);
                }
        }
        std::fclose(mc);
    }
    std::printf("states %lld | planes f16 mismatches %lld of %lld | groups f16 mismatches %lld of %lld | gmask/gcell %lld\n",
                (long long)S, (long long)bad_p, (long long)el_p, (long long)bad_g, (long long)el_g, (long long)bad_m);
    for (auto& kv : bad_plane) std::printf("  plane %d: %lld\n", kv.first, (long long)kv.second);
    for (auto& kv : by_phase)
        std::printf("  frame %% 300 = %lld: states %lld, with a mismatch %lld\n", (long long)kv.first,
                    (long long)kv.second[0], (long long)kv.second[1]);
    std::printf("build %.2f ms/state", ms_build / std::max<int64_t>(S, 1));
    if (run_model) std::printf(" | model %.2f ms/state | max |logit diff| %.3g", ms_model / std::max<int64_t>(S, 1), max_logit);
    std::printf("\n");
    return (bad_p || bad_g || bad_m) ? 1 : 0;
}
