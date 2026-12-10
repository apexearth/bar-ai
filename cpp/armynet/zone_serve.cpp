// The zone model in play (--zone <onnx>): every 300 frames per seat the macro model picks, per ground group, keep or a
// zone; a drawn zone becomes a fight order to its centre for the group's units, held until they reach it or are given
// another. A unit in contact goes back to the per-unit model's orders while it is (the close control); keep leaves the
// standing zone order in place. Ships, submarines and aircraft are never touched.
#include <algorithm>
#include <functional>
#include <cctype>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <cstdlib>
#include <fstream>
#include <iterator>
#include <map>
#include <sstream>
#include <unordered_set>

#include "half.h"
#include "server.h"

namespace armynet {

// the movement families the zone pass keeps apart: land 0, amphibious and all-terrain 1, air 2 (with --zone-air), -1 not
// ordered by it
static int zone_family(int64_t c, bool air) {
    if (c >= 0 && c <= 1) return 0;
    if (c == 2) return 1;
    if (air && c >= 5 && c <= 7) return 2;
    return -1;
}

static uint64_t mix64(uint64_t x) {
    x += 0x9E3779B97F4A7C15ull;
    x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ull;
    x = (x ^ (x >> 27)) * 0x94D049BB133111EBull;
    return x ^ (x >> 31);
}
static double unit01(uint64_t seed, int64_t a, int64_t b, int64_t c) {
    const uint64_t h = mix64(mix64(mix64(seed ^ static_cast<uint64_t>(a)) ^ static_cast<uint64_t>(b)) ^ static_cast<uint64_t>(c));
    return (h >> 11) * (1.0 / 9007199254740992.0);
}

// def_kinds.json: {"name": [factory, maker], ...}
static bool read_kinds(const std::string& path, std::unordered_map<std::string, std::pair<bool, bool>>& out) {
    std::ifstream f(path);
    if (!f) return false;
    std::stringstream ss;
    ss << f.rdbuf();
    const std::string s = ss.str();
    size_t i = 0;
    while ((i = s.find('"', i)) != std::string::npos) {
        const size_t j = s.find('"', i + 1);
        if (j == std::string::npos) break;
        const std::string name = s.substr(i + 1, j - i - 1);
        const size_t a = s.find('[', j), b = s.find(']', j);
        if (a == std::string::npos || b == std::string::npos) break;
        const std::string body = s.substr(a + 1, b - a - 1);
        const size_t comma = body.find(',');
        auto truth = [](const std::string& t) { return t.find("true") != std::string::npos || t.find('1') != std::string::npos; };
        out[name] = {truth(body.substr(0, comma)), comma == std::string::npos ? false : truth(body.substr(comma + 1))};
        i = b + 1;
    }
    return true;
}

bool Server::zone_init(std::string& err) {
    if (!net.load_zone(opt.zone, opt.threads, err)) return false;
    std::unordered_map<std::string, std::pair<bool, bool>> kinds;
    const std::string dir = opt.zone.substr(0, opt.zone.find_last_of("/\\") + 1);
    if (!read_kinds(dir + "def_kinds.json", kinds)) {
        err = "zone: no def_kinds.json beside " + opt.zone;
        return false;
    }
    const int64_t nd = T.nd;
    ZD.cls = T.cls;
    ZD.hp = T.hp, ZD.speed = T.speed, ZD.range = T.range, ZD.g = T.g, ZD.a = T.a, ZD.sight = T.sight;
    ZD.radar = T.radar, ZD.income = T.income;
    ZD.eco.assign(T.eco.begin(), T.eco.end());
    ZD.factory.assign(nd, 0), ZD.maker.assign(nd, 0);
    ZD.move.assign(nd, {0, 0, 0, 0, 0});
    for (int64_t d = 0; d < nd; d++) ZD.move[d] = T.move[d];
    for (size_t i = 0; i < s.defs.size(); i++) {
        const int64_t d = static_cast<int64_t>(s.defs[i][0]);
        auto it = kinds.find(s.names[i]);
        if (d >= 0 && d < nd && it != kinds.end()) ZD.factory[d] = it->second.first, ZD.maker[d] = it->second.second;
    }
    if (!opt.range_table.empty()) {  // {"name": range, ...}: the def range every zone input reads (training's M3_RANGE_TABLE)
        std::ifstream f(opt.range_table);
        std::stringstream ss;
        ss << f.rdbuf();
        const std::string js = ss.str();
        std::unordered_map<std::string, float> rt;
        size_t i = 0;
        while ((i = js.find('"', i)) != std::string::npos) {
            const size_t j = js.find('"', i + 1);
            const size_t c = j == std::string::npos ? j : js.find(':', j);
            if (c == std::string::npos) break;
            rt[js.substr(i + 1, j - i - 1)] = static_cast<float>(std::strtod(js.c_str() + c + 1, nullptr));
            i = js.find_first_of(",}", c);
        }
        if (rt.empty()) {
            err = "zone: --range-table " + opt.range_table + " has no entries";
            return false;
        }
        int n = 0;
        for (size_t q = 0; q < s.defs.size(); q++) {
            const int64_t d = static_cast<int64_t>(s.defs[q][0]);
            auto it = rt.find(s.names[q]);
            if (d >= 0 && d < nd && it != rt.end()) ZD.range[d] = it->second, n++;
        }
        std::printf("zone: range table %s: %d of %zu defs\n", opt.range_table.c_str(), n, s.defs.size());
    }
    if (net.zone_planes >= 33 || !opt.zone_audit.empty()) {
        ZD.ext.assign(nd, 0);
        for (size_t i = 0; i < s.defs.size(); i++) {
            const int64_t d = static_cast<int64_t>(s.defs[i][0]);
            if (d >= 0 && d < nd) ZD.ext[d] = ZD.cls[d] == 0 && zone::Defs::extractor_name(s.names[i]);
        }
    }
    ZM.setup(s.mapx, s.mapz, s.heights, s.hy, s.hx);
    std::printf("zone: model %s, %lld defs, map %dx%d zones, keep scale %.3f, seed %llu\n", opt.zone.c_str(),
                static_cast<long long>(nd), ZM.nx, ZM.nz, opt.zone_keep_scale, static_cast<unsigned long long>(opt.zone_seed));
    return true;
}

void Server::zone_pre(const State& st, int64_t frame) {
    {
        std::unordered_set<int> own;
        for (auto& hs : s.holders) own.insert(hs.second);
        for (auto& r : st.units) {
            if (static_cast<int64_t>(r.v[0]) != frame || !own.count(static_cast<int>(r.v[3]))) continue;
            const int64_t uid = static_cast<int64_t>(r.v[1]);
            const int cmd = static_cast<int>(r.v[11]);
            auto& p = zone_seen_cmd[uid];
            if (cmd >= 0 && (cmd != p.k || std::hypot(r.v[12] - p.x, r.v[13] - p.z) > 100)) zone_cmd_change[uid] = frame;
            p.k = cmd, p.x = r.v[12], p.z = r.v[13];
        }
    }
    using clk = std::chrono::steady_clock;
    // hits, resolved against the rows they happened on (this state's and the one before)
    if (!st.hits.empty()) {
        Rows both = zone_prev_rows;
        both.insert(both.end(), st.units.begin(), st.units.end());
        zone::Rowset R;
        R.build(std::move(both), ZD, T.ally_of, true);
        std::vector<zone::RHit> got;
        zone::resolve_hits(R, st.hits, got);
        zone_hits.insert(zone_hits.end(), got.begin(), got.end());
    }
    zone_prev_rows = st.units;
    while (!zone_hits.empty() && zone_hits.front().f <= frame - 1800) zone_hits.pop_front();

    // where every unit stands now; the units we hold a zone order for that died or arrived are released
    std::unordered_map<int64_t, std::pair<float, float>> pos;
    std::unordered_map<int64_t, int64_t> def_of;
    for (auto& r : st.units)
        if (static_cast<int64_t>(r.v[0]) == frame) {
            pos[static_cast<int64_t>(r.v[1])] = {r.v[4], r.v[5]};
            def_of[static_cast<int64_t>(r.v[1])] = static_cast<int64_t>(r.v[2]);
        }
    if (!st.zone_off.empty() || !zone_switched_off.empty()) {  // chat switches: release a switched seat's orders at once
        std::unordered_map<int64_t, int> team_of;
        for (auto& r : st.units)
            if (static_cast<int64_t>(r.v[0]) == frame) team_of[static_cast<int64_t>(r.v[1])] = static_cast<int>(r.v[3]);
        for (int t : st.zone_off)
            if (zone_switched_off.insert(t).second) std::printf("zone: t=%d switched off at f=%lld\n", t, static_cast<long long>(frame));
        for (auto it = zone_switched_off.begin(); it != zone_switched_off.end();)
            if (!st.zone_off.count(*it)) {
                std::printf("zone: t=%d switched on at f=%lld\n", *it, static_cast<long long>(frame));
                it = zone_switched_off.erase(it);
            } else {
                ++it;
            }
        long long freed = 0;
        for (auto it = zone_order.begin(); it != zone_order.end();) {
            auto tm = team_of.find(it->first);
            if (tm != team_of.end() && st.zone_off.count(tm->second)) {
                it = zone_order.erase(it), freed++;
            } else {
                ++it;
            }
        }
        if (freed) std::printf("zone: released %lld zone orders of switched seats at f=%lld\n", freed, static_cast<long long>(frame));
    }
    for (auto it = zone_order.begin(); it != zone_order.end();) {
        auto p = pos.find(it->first);
        if (p == pos.end()) {
            zone_gone++;
            it = zone_order.erase(it);
            continue;
        }
        // at its own place in the formation: within what it covers in one 10-frame state at its speed
        const auto dd = def_of.find(it->first);
        if (it->second.air && dd != def_of.end() && keep_ids.count(dd->second)) {  // air went back to the rules
            it = zone_order.erase(it);
            continue;
        }
        const double step = (dd != def_of.end() && dd->second >= 0 && dd->second < T.nd) ? T.speed[dd->second] * (10.0 / 30.0) : 0.0;
        // an aircraft circles its point, so it is there within its turn: two states' travel
        const double near = it->second.air ? 2.0 * step : step;
        if (std::hypot(p->second.first - it->second.x, p->second.second - it->second.z) <= std::max(near, 1.0)) {
            if (it->second.arrived < 0) {
                zone_arrived++;
                zone_arr_at.emplace(it->first, frame);
            }
            if (it->second.air) {  // holds over its point until the next decision for its group
                it->second.arrived = frame;
                ++it;
                continue;
            }
            it = zone_order.erase(it);
            continue;
        }
        if (it->second.air) {
            ++it;
            continue;
        }
        if (frame > it->second.until) {  // not there by its travel time at the group's speed, plus one decision
            zone_expired++;
            it = zone_order.erase(it);
            continue;
        }
        ++it;
    }
    for (auto it = zone_spread.begin(); it != zone_spread.end();) {  // first-to-last arrival at each member's own point
        int alive = 0, got = 0;
        int64_t f1 = -1, f2 = -1;
        for (int64_t uid : it->ids) {
            if (!pos.count(uid)) continue;
            alive++;
            auto a = zone_arr_at.find(uid);
            if (a == zone_arr_at.end() || a->second < it->f0) continue;
            got++;
            f1 = f1 < 0 ? a->second : std::min(f1, a->second);
            f2 = std::max(f2, a->second);
        }
        const bool redirected = [&] {
            for (int64_t uid : it->ids) {
                auto o = zone_order.find(uid);
                if (o != zone_order.end() && o->second.frame != it->f0) return true;
            }
            return false;
        }();
        if (alive == 0 || got == alive || redirected || frame - it->f0 > 3600) {
            std::printf("zone-wave-spread t=%d f0=%lld cell=%d,%d air=%d n=%zu alive=%d arrived=%d first=%.0fs spread=%.0fs end=%s\n",
                        it->holder, static_cast<long long>(it->f0), it->cell % zone::PAD, it->cell / zone::PAD,
                        it->air ? 1 : 0, it->ids.size(), alive, got, f1 < 0 ? -1.0 : (f1 - it->f0) / 30.0,
                        got < 2 ? 0.0 : (f2 - f1) / 30.0,
                        alive == 0 ? "dead" : got == alive ? "all" : redirected ? "redirected" : "timeout");
            for (int64_t uid : it->ids) zone_arr_at.erase(uid);
            it = zone_spread.erase(it);
            continue;
        }
        ++it;
    }
    for (auto it = zone_waves.begin(); it != zone_waves.end();) {
        std::vector<std::pair<float, float>> pts;
        for (int64_t uid : it->ids) {
            auto p = pos.find(uid);
            if (p != pos.end()) pts.push_back(p->second);
        }
        const int alive = static_cast<int>(pts.size());
        if (alive == 0 || frame - it->f0 > 1800) {
            it = zone_waves.erase(it);
            continue;
        }
        double mx = 0, mz = 0;
        for (auto& q : pts) mx += q.first, mz += q.second;
        mx /= alive, mz /= alive;
        const int cz = std::clamp(static_cast<int>(std::floor(mz / zone::ZONE)), 0, ZM.nz - 1);
        const int cx = std::clamp(static_cast<int>(std::floor(mx / zone::ZONE)), 0, ZM.nx - 1);
        if (alive >= 2 && cz * zone::PAD + cx == it->cell) {  // the wave's centroid reached its zone
            double r2 = 0;
            for (auto& q : pts) r2 += (q.first - mx) * (q.first - mx) + (q.second - mz) * (q.second - mz);
            std::printf("zone-wave-arrive t=%d f0=%lld f=%lld cell=%d,%d n=%zu alive=%d rms0=%.0f rms=%.0f\n",
                        it->holder, static_cast<long long>(it->f0), static_cast<long long>(frame), it->cell % zone::PAD,
                        it->cell / zone::PAD, it->ids.size(), alive, it->rms0, std::sqrt(r2 / alive));
            it = zone_waves.erase(it);
            continue;
        }
        ++it;
    }

    // a decision every 300 frames
    const int64_t P = opt.zone_period;
    if (frame / P != zone_last_decision / P || zone_last_decision < 0) {  // on the P-frame grid (trained at 300)
        zone_last_decision = frame;
        zone_took = 0;
        const auto t0 = clk::now();
        for (auto& hs : s.holders) {
            const int holder = hs.first;
            if (st.zone_off.count(hs.second)) continue;
            const auto ait = T.ally_of.find(holder);
            if (ait == T.ally_of.end()) continue;
            const int64_t ally = ait->second;
            int k = 0;
            while (k < static_cast<int>(s.allies.size()) && s.allies[k] != ally) k++;
            if (k >= static_cast<int>(s.allies.size())) continue;
            Rows u = H.units(frame, T);
            for (auto& r : u)
                if (r.v[3] == static_cast<float>(hs.second)) r.v[3] = static_cast<float>(holder);
            zone::Rowset R;
            R.build(std::move(u), ZD, T.ally_of, true);
            const AbsMarks marks = zone::marks_of(R, ZD, s.allies, opt.absent ? &H.absent : nullptr, opt.absent_grid ? 300 : 30);
            zone::Seen& sn = zone_seen[holder];
            if (frame % 300 == 0) zone::seen_sample(R, ZD, ZM, holder, frame, sn);  // sight sampled on the 300 grid, as trained
            auto& ring = zone_p0[holder];
            auto near = [&](int64_t want) -> const std::vector<double>* {
                const std::vector<double>* best = nullptr;
                int64_t bd = 31;
                for (auto& kv : ring)
                    if (std::llabs(kv.first - want) < bd) bd = std::llabs(kv.first - want), best = &kv.second;
                return best;
            };
            std::unordered_map<int64_t, int64_t> last;
            for (auto& kv : past_last) last[kv.first] = static_cast<int64_t>(kv.second.first);
            for (auto& kv : zone_order) last[kv.first] = std::max(last[kv.first], kv.second.frame);
            std::unordered_map<int64_t, int64_t> last_seen = last;  // the other reading, for the shadow run
            for (auto& kv : zone_cmd_change) {
                auto it = last_seen.find(kv.first);
                last_seen[kv.first] = it == last_seen.end() ? kv.second : std::max(it->second, kv.second);
            }
            if (opt.zone_age_seen) std::swap(last, last_seen);
            std::vector<int64_t> defs;
            for (size_t i = 0; i < R.U.size(); i++)
                if (R.ually[i] == ally || ((static_cast<int64_t>(R.U[i].v[10]) >> (2 * k)) & 1)) defs.push_back(R.udef[i]);
            zone::In in;
            in.R = &R, in.D = &ZD, in.M = &ZM, in.med_range = zone::med_range_of(ZD, defs);
            in.team = holder, in.ally = ally, in.k = k, in.f = frame, in.absent_on = opt.absent, in.marks = &marks;
            in.p0_10 = frame - 300 > 0 ? near(frame - 300) : nullptr;
            in.p0_60 = frame - 1800 > 0 ? near(frame - 1800) : nullptr;
            in.seen = &sn;
            in.cp = opt.zone_audit.empty() ? net.zone_planes : 33, in.spots = &s.spots;
            in.hp_abs = opt.hp_abs;
            std::vector<zone::RHit> hits(zone_hits.begin(), zone_hits.end());
            for (auto& h : hits)
                if (h.vteam == hs.second) h.vteam = holder;
            in.hits = &hits;
            in.last_order = &last;
            zone::Out o;
            zone::build(in, o);
            ring[frame] = zone::raw_p0(o.mem, ZM);
            auto& defs_known = zone_foe_static[holder];
            defs_known.clear();
            for (size_t q = 0; q < o.mem.d.size(); q++) {
                const int64_t d = o.mem.d[q];
                if (o.mem.st[q] && d >= 0 && d < ZD.nd() && ZD.armed(d) && ZD.range[d] > 0)
                    defs_known.push_back({static_cast<float>(o.mem.x[q]), static_cast<float>(o.mem.z[q]), d});
            }
            std::unordered_map<int64_t, size_t> row_of;
            for (size_t i = 0; i < R.U.size(); i++)
                if (R.U[i].v[0] == static_cast<float>(frame)) row_of[R.uid[i]] = i;
            for (auto it = ring.begin(); it != ring.end();)
                it = it->first < frame - 1900 ? ring.erase(it) : std::next(it);
            const double ms_b = std::chrono::duration<double>(clk::now() - t0).count() * 1000;
            if (!o.n) continue;
            std::vector<Tensor> tin(4), tout;
            std::vector<float> in_p = o.planes, in_g = o.groups;
            if (opt.zone_f16) round16(in_p), round16(in_g);
            if (!opt.zone_audit.empty()) {
                int on_side = 0;
                for (auto& ta : T.ally_of) on_side += ta.second == ally;
                zone_audit_add(in_p, in_g, o.gmask, holder, on_side > 1, frame);
                if (in.cp != net.zone_planes)  // a 31-plane model reads planes 0-29 and the mask
                    in_p.erase(in_p.begin() + 30 * zone::NCELL, in_p.begin() + 32 * zone::NCELL);
            }
            tin[0] = {"planes", 1, {1, static_cast<int64_t>(in_p.size() / zone::NCELL), zone::PAD, zone::PAD}, {}};
            tin[0].data.resize(in_p.size() * 4), std::memcpy(tin[0].data.data(), in_p.data(), tin[0].data.size());
            tin[1] = {"groups", 1, {1, zone::MAXG, zone::GF}, {}};
            tin[1].data.resize(in_g.size() * 4), std::memcpy(tin[1].data.data(), in_g.data(), tin[1].data.size());
            tin[2] = {"gmask", 9, {1, zone::MAXG}, std::vector<uint8_t>(o.gmask.begin(), o.gmask.end())};
            tin[3] = {"gcell", 7, {1, zone::MAXG}, {}};
            tin[3].data.resize(zone::MAXG * 8), std::memcpy(tin[3].data.data(), o.gcell.data(), tin[3].data.size());
            std::string err;
            const auto t1 = clk::now();
            if (!net.run("zone", tin, tout, err)) {
                std::printf("zone: model failed at f%lld: %s\n", static_cast<long long>(frame), err.c_str());
                continue;
            }
            const double ms_m = std::chrono::duration<double>(clk::now() - t1).count() * 1000;
            if (tout.empty() || tout[0].type != 1 || tout[0].data.size() != static_cast<size_t>(zone::MAXG) * zone::NOUT * 4) {
                std::printf("zone: model output not %dx%d floats at f%lld\n", zone::MAXG, zone::NOUT,
                            static_cast<long long>(frame));
                continue;
            }
            const float* lo = tout[0].as<float>();
            std::vector<float> pk_other(o.n, -1.0f), f12_other(o.n, -1.0f);
            if (std::getenv("ARMYNET_ZONE_SHADOW")) {
                std::vector<float> g2 = o.groups;
                for (int j = 0; j < o.n; j++) {
                    double since = 0;
                    int sn_ = 0;
                    for (int64_t uid : o.members[j]) {
                        auto it = last_seen.find(uid);
                        if (it != last_seen.end()) since += (frame - it->second) / 30.0, sn_++;
                    }
                    f12_other[j] = static_cast<float>(std::log1p(sn_ ? since / sn_ : 600.0));
                    g2[static_cast<size_t>(j) * zone::GF + 12] = f12_other[j];
                }
                std::vector<Tensor> t2 = tin, o2;
                std::memcpy(t2[1].data.data(), g2.data(), t2[1].data.size());
                std::string e2;
                if (net.run("zone", t2, o2, e2) && !o2.empty() && o2[0].data.size() == tout[0].data.size()) {
                    const float* l2 = o2[0].as<float>();
                    for (int j = 0; j < o.n; j++) {
                        const float* l = l2 + static_cast<size_t>(j) * zone::NOUT;
                        float mx = l[0];
                        for (int c = 1; c < zone::NOUT; c++) mx = std::max(mx, l[c]);
                        double sum = 0;
                        for (int c = 0; c < zone::NOUT; c++) sum += std::exp(static_cast<double>(l[c] - mx));
                        pk_other[j] = static_cast<float>(std::exp(static_cast<double>(l[zone::NCELL] - mx)) / sum);
                    }
                }
            }
            int ground = 0, ordered = 0, ground_units = 0;
            double pk_sum = 0;
            std::string detail;
            char b[192];
            // --zone-joint: one draw per seat and decision shared by every group, and the groups that drew an order
            // from one zone go to one destination, the best by their summed log-probabilities over the zones
            const double common = unit01(opt.zone_seed, holder, frame, -1);
            std::vector<int> go;
            std::vector<std::vector<double>> lp(o.n);
            std::vector<char> idle_g(o.n, 0);
            std::vector<double> gm_of(o.n, 0.0), pk_of(o.n, 1.0);
            std::vector<int> decided;
            int n_idle = 0, n_idle_sent = 0, n_standcmd = 0;
            double m_idle = 0;
            std::map<int, std::vector<std::pair<int64_t, size_t>>> wave_of;  // destination cell -> (unit, row)
            struct OrdLog { int j, idle, d, sx, sz, bx, bz; std::string ids; };
            std::vector<OrdLog> ord_log;
            for (int j = 0; j < o.n; j++) {
                if (zone_family(o.gcls[j], opt.zone_air) < 0) continue;
                ground++;
                if (o.gcls[j] <= 2 && o.groups[static_cast<size_t>(j) * zone::GF + 8] > 0) {  // read commanded
                    bool stand = !o.members[j].empty();
                    for (int64_t uid : o.members[j]) {
                        if (zone_contact_now.count(uid)) { stand = false; break; }
                        auto zo = zone_order.find(uid);
                        auto ri = row_of.find(uid);
                        const bool at = zo != zone_order.end()
                                            ? ri != row_of.end() && std::hypot(R.U[ri->second].v[4] - zo->second.x,
                                                                               R.U[ri->second].v[5] - zo->second.z) <= 64.0
                                            : zone_arr_at.count(uid) > 0;
                        if (!at) { stand = false; break; }
                    }
                    n_standcmd += stand;
                }
                ground_units += static_cast<int>(o.members[j].size());
                const float* l = lo + static_cast<size_t>(j) * zone::NOUT;
                float mx = l[0];
                for (int c = 1; c < zone::NOUT; c++) mx = std::max(mx, l[c]);
                double sum = 0;
                for (int c = 0; c < zone::NOUT; c++) sum += std::exp(static_cast<double>(l[c] - mx));
                const double ls = std::log(sum) + mx;
                lp[j].resize(zone::NOUT);
                for (int c = 0; c < zone::NOUT; c++) lp[j][c] = static_cast<double>(l[c]) - ls;
                const double pk = std::exp(lp[j][zone::NCELL]);
                pk_sum += pk;
                if (const char* dd = std::getenv("ARMYNET_ZONE_DUMP")) {
                    if (!zone_dump) {
                        const std::string fn = std::string(dd) + "/zdump-t" + std::to_string(holder) + ".txt";
                        zone_dump = std::fopen(fn.c_str(), "w");
                    }
                    if (zone_dump) {
                        double m = 0, a1 = 0, a2 = 0;
                        int n1 = 0, n2 = 0;
                        for (int64_t uid : o.members[j]) {
                            auto ri = row_of.find(uid);
                            if (ri != row_of.end()) m += T.metal[R.udef[ri->second]];
                            int64_t zf = -1;
                            auto zo = zone_order.find(uid);
                            if (zo != zone_order.end()) zf = zo->second.frame;
                            auto c1 = zone_change_move.find(uid);
                            const int64_t f1 = std::max(zf, c1 == zone_change_move.end() ? int64_t(-1) : c1->second);
                            if (f1 >= 0) a1 += (frame - f1) / 30.0, n1++;
                            auto c2 = zone_change_zone.find(uid);
                            const int64_t f2 = std::max(zf, c2 == zone_change_zone.end() ? int64_t(-1) : c2->second);
                            if (f2 >= 0) a2 += (frame - f2) / 30.0, n2++;
                        }
                        std::fprintf(zone_dump, "%lld %d %d %lld %zu %.1f %.5f %.4f %.4f %.4f %.5f", static_cast<long long>(frame),
                                     holder, j, static_cast<long long>(o.gcls[j]), o.members[j].size(), m, pk,
                                     std::log1p(n1 ? a1 / n1 : 600.0), std::log1p(n2 ? a2 / n2 : 600.0), f12_other[j],
                                     pk_other[j]);
                        for (int k = 0; k < zone::GF; k++)
                            std::fprintf(zone_dump, " %.4f", o.groups[static_cast<size_t>(j) * zone::GF + k]);
                        std::fputc('\n', zone_dump);
                        std::fflush(zone_dump);
                    }
                }
                // keep continues a standing command: a group whose units all have none cannot draw it
                bool idle = !o.members[j].empty();
                double gm = 0;
                for (int64_t uid : o.members[j]) {
                    auto sc_ = zone_seen_cmd.find(uid);
                    if (sc_ == zone_seen_cmd.end() || sc_->second.k >= 0) idle = false;
                    auto ri = row_of.find(uid);
                    if (ri != row_of.end()) gm += T.metal[R.udef[ri->second]];
                }
                idle_g[j] = idle;
                gm_of[j] = gm, pk_of[j] = pk;
                if (idle) n_idle++, m_idle += gm;
                if (opt.zone_joint == 3) {  // the keep draw is per component, below
                    decided.push_back(j);
                    continue;
                }
                const double draw = opt.zone_joint ? common : unit01(opt.zone_seed, holder, frame, j);
                // keep over P frames as often as over the 300 it was trained on: two 150-frame draws hold as one 300
                if (!idle && draw < std::pow(std::min(1.0, pk * opt.zone_keep_scale), P / 300.0)) continue;
                go.push_back(j);
            }
            // --zone-joint 3 (live-cm2): groups linked by the comove head form components; one uniform per component
            // against each member's own p(keep) (rescaled to the period), one destination per component drawn from
            // the going members' metal-weighted cell probabilities
            std::map<int, int> cm_dest;  // group -> cell chosen for its component
            auto on_map_cell = [&](int c) { return c / zone::PAD < ZM.nz && c % zone::PAD < ZM.nx; };
            if (opt.zone_joint == 3) {
                const float* cm = nullptr;
                for (auto& t : tout)
                    if (&t != &tout[0] && t.type == 1 && t.data.size() == static_cast<size_t>(zone::MAXG) * zone::MAXG * 4)
                        cm = t.as<float>();
                std::vector<int> par(o.n);
                for (int j = 0; j < o.n; j++) par[j] = j;
                std::function<int(int)> root = [&](int a) { return par[a] == a ? a : par[a] = root(par[a]); };
                const double lt = std::log(opt.zone_link / (1.0 - opt.zone_link));  // sigmoid(x) > T  <=>  x > logit(T)
                if (cm)
                    for (size_t a = 0; a < decided.size(); a++)
                        for (size_t c = a + 1; c < decided.size(); c++) {
                            const int i = decided[a], k = decided[c];
                            if (zone_family(o.gcls[i], opt.zone_air) != zone_family(o.gcls[k], opt.zone_air)) continue;
                            if (cm[static_cast<size_t>(i) * zone::MAXG + k] > lt) par[root(i)] = root(k);
                        }
                std::map<int, std::vector<int>> comp;
                for (int j : decided) comp[root(j)].push_back(j);
                for (auto& kv : comp) {
                    const double u = unit01(opt.zone_seed, holder, frame, -2 - kv.first);
                    std::vector<int> going;
                    for (int j : kv.second)
                        if (idle_g[j] || u >= std::pow(std::min(1.0, pk_of[j] * opt.zone_keep_scale), P / 300.0))
                            going.push_back(j);
                    if (going.empty()) continue;
                    std::vector<double> w(zone::NCELL, 0.0);
                    for (int j : going) {
                        double tot = 0;
                        for (int c = 0; c < zone::NCELL; c++) tot += std::exp(lp[j][c]);
                        if (tot <= 0) continue;
                        const double mw = std::max(gm_of[j], 1.0) / tot;
                        for (int c = 0; c < zone::NCELL; c++) w[c] += mw * std::exp(lp[j][c]);
                    }
                    auto draw_cell = [&](const std::vector<double>& p, double r) {
                        double tot = 0;
                        for (int c = 0; c < zone::NCELL; c++)
                            if (on_map_cell(c)) tot += p[c];
                        if (tot <= 0) return -1;
                        double acc = 0;
                        for (int c = 0; c < zone::NCELL; c++)
                            if (on_map_cell(c) && (acc += p[c] / tot) >= r) return c;
                        return -1;
                    };
                    const int dest = draw_cell(w, unit01(opt.zone_seed, holder, frame, -100000 - kv.first));
                    for (int j : going) {
                        int bj = dest;
                        if (bj < 0 || lp[j][bj] <= -50.0) {  // masked for this group: its own cells
                            std::vector<double> pj(zone::NCELL);
                            for (int c = 0; c < zone::NCELL; c++) pj[c] = std::exp(lp[j][c]);
                            bj = draw_cell(pj, unit01(opt.zone_seed, holder, frame, -200000 - j));
                        }
                        if (bj < 0) continue;
                        cm_dest[j] = bj;
                        go.push_back(j);
                    }
                    if (going.size() > 1) {
                        std::snprintf(b, sizeof b, " | comp %zu/%zu u=%.2f ->%d,%d", going.size(), kv.second.size(), u,
                                      dest % zone::PAD, dest / zone::PAD);
                        detail += b;
                    }
                }
                if (!cm) detail += " | no comove output";
            }
            std::map<int, std::vector<int>> by_src;
            // pooled per movement class: land (classes 0, 1) apart from amphibious and all-terrain (2)
            const int NC = zone::PAD * zone::PAD;
            for (int j : go)
                by_src[opt.zone_joint && opt.zone_joint != 3 ? zone_family(o.gcls[j], opt.zone_air) * NC + o.gzz[j] * zone::PAD + o.gxx[j] : -1 - j].push_back(j);
            auto on_map = [&](int c) { return c / zone::PAD < ZM.nz && c % zone::PAD < ZM.nx; };
            std::string joint;
            // --zone-joint 2: a source zone's groups take the destination best by the summed log-probabilities of every
            // group that drew an order in that zone and the 8 around it (each zone decides for its own groups, so pools
            // do not chain); a group to which that destination is masked (probability ~0) keeps its own best
            constexpr double MASKED = -50.0;
            auto own_best = [&](int j) {
                int bb = -1;
                for (int c = 0; c < zone::NCELL; c++)
                    if (on_map(c) && std::isfinite(lp[j][c]) && (bb < 0 || lp[j][c] > lp[j][bb])) bb = c;
                return bb;
            };
            for (auto& kv : by_src) {
                std::vector<int> pool = kv.second;
                if (opt.zone_joint == 2) {
                    const int mk = kv.first / NC, kc = kv.first % NC, sz = kc / zone::PAD, sx = kc % zone::PAD;
                    for (auto& kv2 : by_src) {
                        const int c2 = kv2.first % NC;
                        if (kv2.first != kv.first && kv2.first / NC == mk
                            && std::max(std::abs(c2 / zone::PAD - sz), std::abs(c2 % zone::PAD - sx)) == 1)
                            pool.insert(pool.end(), kv2.second.begin(), kv2.second.end());
                    }
                }
                int best = -1;
                double bs = -1e300;
                if (opt.zone_joint == 3) best = cm_dest.at(kv.second[0]), bs = 0;
                for (int c = 0; c < zone::NCELL && opt.zone_joint != 3; c++) {
                    if (!on_map(c)) continue;
                    double sc = 0;
                    for (int j : pool) sc += opt.zone_joint == 2 ? std::max(lp[j][c], MASKED) : lp[j][c];
                    if (std::isfinite(sc) && sc > bs) bs = sc, best = c;
                }
                if (best < 0) continue;
                int n_grp = 0;
                double m_grp = 0;
                for (int j : kv.second) {
                    const int bj = opt.zone_joint == 2 && lp[j][best] <= MASKED ? own_best(j) : best;
                    if (bj < 0) continue;
                    const int bz = bj / zone::PAD, bx = bj % zone::PAD;
                    const double tx = (bx + 0.5) * zone::ZONE, tz = (bz + 0.5) * zone::ZONE;
                    // members of a ground class only (a merged group can carry others), never the bridge's kept types
                    std::vector<std::pair<int64_t, size_t>> take;
                    double cx = 0, cz = 0, vmin = 0;
                    for (int64_t uid : o.members[j]) {
                        auto ri = row_of.find(uid);
                        if (ri == row_of.end()) continue;
                        const int64_t d = R.udef[ri->second];
                        const int64_t c = zone::group_class(ZD, d, in.med_range);
                        const int uf = zone_family(c, opt.zone_air);
                        if (uf < 0 || (uf == 2) != (zone_family(o.gcls[j], opt.zone_air) == 2) || keep_ids.count(d))
                            continue;
                        take.push_back({uid, ri->second});
                        cx += R.U[ri->second].v[4], cz += R.U[ri->second].v[5];
                        vmin = take.size() == 1 ? T.speed[d] : std::min(vmin, static_cast<double>(T.speed[d]));
                    }
                    if (take.empty()) continue;
                    cx /= take.size(), cz /= take.size();
                    const double travel = vmin > 0 ? std::hypot(tx - cx, tz - cz) / vmin * 30.0 : 0.0;
                    const int64_t until = frame + static_cast<int64_t>(travel) + P;
                    for (auto& t : take) {
                        zone_order[t.first] = {bj, tx, tz, frame, until, 0, false, ZD.cls[R.udef[t.second]] == 4, -1};
                        zone_arr_at.erase(t.first);
                        m_grp += T.metal[R.udef[t.second]];
                        wave_of[bj].push_back(t);
                    }
                    n_idle_sent += idle_g[j];
                    {
                        OrdLog ol{j, idle_g[j], std::max(std::abs(bx - o.gxx[j]), std::abs(bz - o.gzz[j])),
                                  static_cast<int>(o.gxx[j]), static_cast<int>(o.gzz[j]), bx, bz, {}};
                        for (auto& t : take) ol.ids += (ol.ids.empty() ? "" : ",") + std::to_string(t.first);
                        ord_log.push_back(std::move(ol));
                    }
                    const size_t took = take.size();
                    zone_took += static_cast<long long>(took);
                    ordered++, n_grp++;
                    std::snprintf(b, sizeof b, " %zu:%d,%d->%d,%d:d%d:p%.3f%s", o.members[j].size(), o.gxx[j], o.gzz[j], bx,
                                  bz, std::max(std::abs(bx - o.gxx[j]), std::abs(bz - o.gzz[j])), std::exp(lp[j][bj]),
                                  idle_g[j] ? ":i" : "");
                    detail += b;
                }
                if (opt.zone_joint && n_grp) {
                    std::snprintf(b, sizeof b, " %d:%.0f/%zu", n_grp, m_grp, pool.size());
                    joint += b;
                }
            }
            std::map<int, int> en_at;  // zone cell -> seen enemy units there
            for (size_t i = 0; i < R.U.size(); i++)
                if (R.ually[i] != ally && ((static_cast<int64_t>(R.U[i].v[10]) >> (2 * k)) & 1)) {
                    const int cz = std::clamp(static_cast<int>(R.U[i].v[5] / zone::ZONE), 0, ZM.nz - 1);
                    const int cx = std::clamp(static_cast<int>(R.U[i].v[4] / zone::ZONE), 0, ZM.nx - 1);
                    en_at[cz * zone::PAD + cx]++;
                }
            for (auto& a : ord_log) {
                bool alone = true;
                for (auto& c : ord_log)
                    if (&c != &a && std::max(std::abs(c.bx - a.bx), std::abs(c.bz - a.bz)) <= 1) alone = false;
                int own = 0;
                for (int g = 0; g < o.n; g++)
                    if (o.gcls[g] >= 0 && o.gcls[g] <= 2 && std::max(std::abs(o.gxx[g] - a.bx), std::abs(o.gzz[g] - a.bz)) <= 1) own++;
                const auto ea = en_at.find(a.bz * zone::PAD + a.bx);
                std::printf("zone-order t=%d f=%lld g=%d idle=%d d=%d src=%d,%d dst=%d,%d alone=%d cls=%lld pk=%.3f f8=%.2f en=%d own=%d ids=%s\n",
                            holder, static_cast<long long>(frame), a.j, a.idle, a.d, a.sx, a.sz, a.bx, a.bz, alone ? 1 : 0,
                            static_cast<long long>(o.gcls[a.j]), std::exp(lp[a.j][zone::NCELL]),
                            o.groups[static_cast<size_t>(a.j) * zone::GF + 8], ea == en_at.end() ? 0 : ea->second, own,
                            a.ids.c_str());
            }
            for (auto& w : wave_of) {
                auto& v = w.second;
                const double n = static_cast<double>(v.size());
                double mx = 0, mz = 0;
                for (auto& p : v) mx += R.U[p.second].v[4], mz += R.U[p.second].v[5];
                mx /= n, mz /= n;
                double r2 = 0, rmax = 0;
                for (auto& p : v) {
                    const double dx = R.U[p.second].v[4] - mx, dz = R.U[p.second].v[5] - mz;
                    r2 += dx * dx + dz * dz, rmax = std::max(rmax, std::hypot(dx, dz));
                }
                const double k = 1.0;  // the formation as it stands (L91): a wide wave arrives over several zones
                ZoneWave zw;
                zw.holder = holder, zw.cell = w.first, zw.f0 = frame, zw.rms0 = std::sqrt(r2 / n);
                zw.air = ZD.cls[R.udef[v.front().second]] == 4;
                std::string ids;
                for (auto& p : v) {
                    auto& zo = zone_order[p.first];
                    zo.x = std::clamp(zo.x + (R.U[p.second].v[4] - mx) * k, 16.0, static_cast<double>(s.mapx) - 16.0);
                    zo.z = std::clamp(zo.z + (R.U[p.second].v[5] - mz) * k, 16.0, static_cast<double>(s.mapz) - 16.0);
                    zw.ids.push_back(p.first);
                    ids += (ids.empty() ? "" : ",") + std::to_string(p.first);
                }
                std::printf("zone-wave t=%d f=%lld cell=%d,%d n=%zu rms0=%.0f scale=%.2f ids=%s\n", holder,
                            static_cast<long long>(frame), w.first % zone::PAD, w.first / zone::PAD, v.size(), zw.rms0, k,
                            ids.c_str());
                zone_spread.push_back(zw);
                zone_waves.push_back(std::move(zw));
            }
            std::snprintf(b, sizeof b, " | idle groups %d metal %.0f sent %d | standcmd %d", n_idle, m_idle, n_idle_sent, n_standcmd);
            detail += b;
            if (opt.zone_joint) detail += " | joint u=" + std::to_string(common).substr(0, 5) + joint;
            zone_decisions++, zone_ordered += ordered;
            std::printf("zone t=%d f=%lld groups=%d ground=%d ordered=%d pkeep=%.3f med=%.0f build=%.1fms model=%.1fms held=%zu sent=%lld arrived=%lld gone=%lld expired=%lld units=%d overcap=%zu |%s\n",
                        holder, static_cast<long long>(frame), o.n, ground, ordered, ground ? pk_sum / ground : 0.0,
                        in.med_range, ms_b, ms_m, zone_order.size(), static_cast<long long>(zone_sent),
                        static_cast<long long>(zone_arrived), static_cast<long long>(zone_gone),
                        static_cast<long long>(zone_expired), ground_units, zone_overcap.size(), detail.c_str());
        }
    }

    // contact, rebuilt every state for every unit we hold a zone order for: zone::in_contact against every seen built
    // armed enemy unit and every enemy armed building this seat knows
    zone_drop.clear();
    zone_now = frame;
    struct StatePrev {
        int64_t& p;
        int64_t f;
        ~StatePrev() { p = f; }
    } state_prev{zone_state_prev, frame};
    struct Held {
        int holder;
        float x, z;
        int64_t def;
    };
    std::unordered_map<int64_t, Held> held_pos;
    std::map<int, std::vector<ZoneFoe>> foes;  // holder -> seen enemy armed units
    std::map<int, std::vector<ZoneFoe>> seen_any, own_ga;  // seen enemy units of any kind; our built ground-attack aircraft
    for (auto& hs : s.holders) {
        const auto ait = T.ally_of.find(hs.first);
        if (ait == T.ally_of.end()) continue;
        int k = 0;
        while (k < static_cast<int>(s.allies.size()) && s.allies[k] != ait->second) k++;
        auto& fv = foes[hs.first];
        for (auto& r : st.units) {
            if (static_cast<int64_t>(r.v[0]) != frame) continue;
            const int64_t uid = static_cast<int64_t>(r.v[1]), d = static_cast<int64_t>(r.v[2]);
            const int team = static_cast<int>(r.v[3]);
            if (team == hs.second) {
                if (zone_order.count(uid)) held_pos[uid] = {hs.first, r.v[4], r.v[5], d};
                if (d >= 0 && d < ZD.nd() && ZD.cls[d] == 4 && ZD.armed(d) && ZD.g[d] > ZD.a[d] && r.v[9] >= 1.0f)
                    own_ga[hs.first].push_back({r.v[4], r.v[5], uid});
                continue;
            }
            const auto ta = T.ally_of.find(team);
            if (ta == T.ally_of.end() || ta->second == ait->second) continue;
            if (!((static_cast<int64_t>(r.v[10]) >> (2 * k)) & 1)) continue;
            if (d < 0 || d >= ZD.nd()) continue;
            seen_any[hs.first].push_back({r.v[4], r.v[5], d});
            if (!ZD.armed(d) || r.v[9] < 1.0f) continue;
            fv.push_back({r.v[4], r.v[5], d});
        }
    }
    // ground-attack aircraft inside seen enemy AA reach (units now, armed buildings remembered) with nothing seen in their
    // own weapon reach, every zone seat, whoever flies them
    const double dt = zone_state_prev >= 0 ? (frame - zone_state_prev) / 30.0 : 0.0;
    for (auto& og : own_ga) {
        auto& acc = zone_air_acc[og.first];
        for (auto& me : og.second) {
            const int64_t uid = me.def, d = def_of.count(uid) ? def_of[uid] : -1;
            if (d < 0) continue;
            bool in_aa = false, target = false;
            for (auto* lst : {&foes[og.first], &zone_foe_static[og.first]})
                for (auto& f : *lst)
                    if (!in_aa && ZD.a[f.def] > 0 && std::hypot(f.x - me.x, f.z - me.z) <= ZD.range[f.def]) in_aa = true;
            for (auto& f : seen_any[og.first])
                if (std::hypot(f.x - me.x, f.z - me.z) <= ZD.range[d]) {
                    target = true;
                    break;
                }
            const bool held = zone_order.count(uid) > 0;
            acc.ga += dt, acc.ga_held += held ? dt : 0.0;
            if (in_aa && !target) acc.ga_aa_dry += dt, acc.ga_held_aa_dry += held ? dt : 0.0;
        }
    }
    long long n_contact = 0;
    zone_contact_now.clear();
    for (auto& kv : zone_order) {
        auto hp = held_pos.find(kv.first);
        bool contact = false;
        if (hp != held_pos.end()) {
            const Held& me = hp->second;
            for (auto& f : foes[me.holder])
                if (zone::in_contact(ZD, me.def, me.x, me.z, f.def, f.x, f.z, static_cast<double>(opt.zone_period))) {
                    contact = true;
                    break;
                }
            if (!contact)
                for (auto& f : zone_foe_static[me.holder])
                    if (zone::in_contact(ZD, me.def, me.x, me.z, f.def, f.x, f.z, static_cast<double>(opt.zone_period))) {
                        contact = true;
                        break;
                    }
        }
        if (kv.second.air && hp != held_pos.end()) {
            auto& acc = zone_air_acc[hp->second.holder];
            (contact ? acc.held_contact : acc.held_out) += dt;
        }
        if (contact) {
            kv.second.sent = false, kv.second.arrived = -1, n_contact++;
            zone_contact_now.insert(kv.first);
            if (zone_state_prev >= 0) kv.second.until += frame - zone_state_prev;
        } else {
            zone_drop.insert(kv.first);
        }
    }
    zone_in_contact = n_contact;
    if (frame / 1800 != zone_air_logged / 1800) {
        zone_air_logged = frame;
        for (auto& kv : zone_air_acc)
            std::printf("zone-air t=%d f=%lld held_contact=%.0fs held_out=%.0fs ga=%.0fs ga_aa_dry=%.0fs ga_held=%.0fs ga_held_aa_dry=%.0fs\n",
                        kv.first, static_cast<long long>(frame), kv.second.held_contact, kv.second.held_out, kv.second.ga,
                        kv.second.ga_aa_dry, kv.second.ga_held, kv.second.ga_held_aa_dry);
    }
}

// the orders: a held unit out of contact takes its zone order (sent once, again after any contact) and is not in the
// per-unit model's lines (zone_drop, skipped where they are written) nor in the C line; a unit in contact keeps the
// per-unit model's line
void Server::zone_post(std::string& out, std::vector<int64_t>& cap_over) {
    char b[96];
    long long sent_now = 0;
    for (auto& kv : zone_order) {
        if (!zone_drop.count(kv.first)) continue;
        if (kv.second.sent) {
            if (kv.second.air && kv.second.arrived >= 0) continue;  // a plane at its point reads idle, as a player's does
            auto sc = zone_seen_cmd.find(kv.first);
            const bool have = sc != zone_seen_cmd.end();
            if (have && sc->second.k == (kv.second.air ? 10 : 16)
                && std::hypot(sc->second.x - kv.second.x, sc->second.z - kv.second.z) < 32)
                continue;
            if (zone_now - kv.second.sent_at < (have && sc->second.k < 0 ? 30 : 150)) continue;
            zone_resent++;
        }
        std::snprintf(b, sizeof b, "%lld,%d,%.0f,%.0f\n", static_cast<long long>(kv.first), kv.second.air ? 10 : 16, kv.second.x,
                      kv.second.z);
        out += b;
        kv.second.sent = true, kv.second.sent_at = zone_now;
        zone_sent++, sent_now++;
    }
    if (zone_took >= 0) {  // the decision's own state: units given an order, lines sent now, orders waiting on contact
        std::printf("zone-post took=%lld sent=%lld contact=%lld held=%zu resent=%lld\n", zone_took, sent_now,
                    zone_in_contact, zone_order.size(), zone_resent);
        zone_took = -1;
    }
    for (int64_t id : cap_over)
        if (zone_drop.count(id)) zone_overcap.insert(id);
    if (!zone_drop.empty())
        cap_over.erase(std::remove_if(cap_over.begin(), cap_over.end(), [&](int64_t id) { return zone_drop.count(id) > 0; }),
                       cap_over.end());
}

// L114 input audit: per plane over on-map cells, per group feature over live groups; sums kept so files merge exactly
void Server::zone_audit_add(const std::vector<float>& p, const std::vector<float>& g, const std::vector<uint8_t>& gm, int holder,
                            bool team, int64_t frame) {
    const int np = static_cast<int>(p.size() / zone::NCELL);
    za_p.resize(np), za_g.resize(zone::GF), za_seats.insert(holder), za_team = team;
    auto add = [](ZAud& a, float v) {
        a.cells++;
        if (v == 0.0f) return false;
        a.nz++, a.s += v, a.ss += static_cast<double>(v) * v, a.mn = std::min(a.mn, static_cast<double>(v)),
            a.mx = std::max(a.mx, static_cast<double>(v));
        return true;
    };
    {  // per decision, the loss planes' sums over the map, to check plane 22 against the recording
        double sum[3] = {0, 0, 0};
        for (int j = 0; j < 3; j++)
            for (int c = 0; c < zone::NCELL; c++) sum[j] += p[static_cast<size_t>(21 + j) * zone::NCELL + c];
        if (FILE* cf = std::fopen((opt.zone_audit + "-t" + std::to_string(holder) + "-loss.csv").c_str(), "a")) {
            std::fprintf(cf, "%lld,%d,%.6g,%.6g,%.6g\n", static_cast<long long>(frame), holder, sum[0], sum[1], sum[2]);
            std::fclose(cf);
        }
    }
    for (int c = 0; c < np; c++) {
        bool any = false;
        for (int iz = 0; iz < ZM.nz; iz++)
            for (int ix = 0; ix < ZM.nx; ix++) any |= add(za_p[c], p[static_cast<size_t>(c) * zone::NCELL + iz * zone::PAD + ix]);
        za_p[c].dec++, za_p[c].zero += !any;
    }
    for (int j = 0; j < zone::GF; j++) {
        bool any = false;
        for (int r = 0; r < zone::MAXG; r++)
            if (gm[r]) any |= add(za_g[j], g[static_cast<size_t>(r) * zone::GF + j]);
        za_g[j].dec++, za_g[j].zero += !any;
    }
    const std::string path = opt.zone_audit + "-t" + std::to_string(*za_seats.begin()) + ".json", tmp = path + ".tmp";
    FILE* f = std::fopen(tmp.c_str(), "w");
    if (!f) return;
    std::fprintf(f, "{\"team\": %s, \"seats\": [", team ? "true" : "false");
    bool first = true;
    for (int sq : za_seats) std::fprintf(f, "%s%d", first ? "" : ", ", sq), first = false;
    std::fprintf(f, "], \"map\": [%d, %d], \"f16\": %s, \"model_planes\": %d,", ZM.nx, ZM.nz, opt.zone_f16 ? "true" : "false",
                 net.zone_planes);
    auto dump = [&](const char* name, const std::vector<ZAud>& v) {
        std::fprintf(f, "\n \"%s\": [", name);
        for (size_t i = 0; i < v.size(); i++)
            std::fprintf(f, "%s\n  {\"dec\": %.0f, \"zero\": %.0f, \"cells\": %.0f, \"nz\": %.0f, \"s\": %.17g, \"ss\": %.17g, \"mn\": %.9g, \"mx\": %.9g}",
                         i ? "," : "", v[i].dec, v[i].zero, v[i].cells, v[i].nz, v[i].s, v[i].ss, v[i].nz ? v[i].mn : 0.0,
                         v[i].nz ? v[i].mx : 0.0);
        std::fprintf(f, "]");
    };
    dump("planes", za_p);
    std::fprintf(f, ",");
    dump("groups", za_g);
    std::fprintf(f, "}\n");
    std::fclose(f);
    std::remove(path.c_str());
    std::rename(tmp.c_str(), path.c_str());
}

}  // namespace armynet
