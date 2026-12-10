// serve.py's history of states and data.py's fold_history / history_rows / absence_marks.
#include <algorithm>
#include <cmath>
#include <numeric>
#include <set>
#include <tuple>

#include "armynet.h"

#pragma fp_contract(off)

namespace armynet {

AbsMarks absence_marks(const std::vector<int64_t>& frames, const std::vector<int64_t>& uid, const std::vector<float>& x,
                       const std::vector<float>& z, const std::vector<int64_t>& bits,
                       const std::vector<int64_t>& row_ally, const std::vector<uint8_t>& row_static,
                       const std::vector<float>& row_sight, const std::vector<int>& allies, const Known* known,
                       int64_t own_step) {
    AbsMarks out;
    const size_t n = frames.size();
    for (size_t k = 0; k < allies.size(); k++) {
        const int64_t ally = allies[k];
        std::vector<size_t> seen, own;
        for (size_t i = 0; i < n; i++) {
            int64_t b = (bits[i] >> (2 * k)) & 3;
            if (row_static[i] && row_ally[i] != ally && row_ally[i] >= 0 && b > 0) seen.push_back(i);
            if (row_ally[i] == ally && row_sight[i] > 0 && frames[i] % own_step == 0) own.push_back(i);
        }
        std::set<std::array<int64_t, 3>> pos;
        if (known && k < known->size())
            for (auto& p : (*known)[k]) pos.insert(p);
        for (size_t i : seen) pos.insert({uid[i], static_cast<int64_t>(x[i]), static_cast<int64_t>(z[i])});
        if (pos.empty() || own.empty()) continue;
        std::stable_sort(own.begin(), own.end(), [&](size_t a, size_t b) { return x[a] < x[b]; });
        const size_t no = own.size();
        std::vector<int64_t> of(no);
        std::vector<float> ox(no), oz(no), orr(no);
        float maxr_f = -INFINITY;
        for (size_t j = 0; j < no; j++) {
            size_t i = own[j];
            of[j] = frames[i], ox[j] = x[i], oz[j] = z[i], orr[j] = row_sight[i] * ABSENT_SIGHT;
            maxr_f = std::max(maxr_f, orr[j]);
        }
        const double maxr = maxr_f;
        std::stable_sort(seen.begin(), seen.end(), [&](size_t a, size_t b) { return uid[a] < uid[b]; });
        std::vector<int64_t> su(seen.size());
        for (size_t j = 0; j < seen.size(); j++) su[j] = uid[seen[j]];
        std::vector<int64_t> fs;
        for (auto& p : pos) {
            const int64_t B = p[0], bx = p[1], bz = p[2];
            const double klo = static_cast<double>(bx) - maxr, khi = static_cast<double>(bx) + maxr;
            size_t lo = std::lower_bound(ox.begin(), ox.end(), klo, [](float a, double v) { return static_cast<double>(a) < v; }) - ox.begin();
            size_t hi = std::lower_bound(ox.begin(), ox.end(), khi, [](float a, double v) { return static_cast<double>(a) < v; }) - ox.begin();
            if (hi <= lo) continue;
            const float fbx = static_cast<float>(bx), fbz = static_cast<float>(bz);
            fs.clear();
            for (size_t j = lo; j < hi; j++) {
                float dx = ox[j] - fbx, dz = oz[j] - fbz;
                float lhs = dx * dx + dz * dz;
                if (lhs <= orr[j] * orr[j]) fs.push_back(of[j]);
            }
            if (fs.empty()) continue;
            std::sort(fs.begin(), fs.end());
            fs.erase(std::unique(fs.begin(), fs.end()), fs.end());
            auto a = std::lower_bound(su.begin(), su.end(), B) - su.begin();
            auto c = std::lower_bound(su.begin(), su.end(), B + 1) - su.begin();
            if (c > a) {
                std::vector<int64_t> here;
                for (auto j = a; j < c; j++) {
                    size_t i = seen[j];
                    if (static_cast<int64_t>(x[i]) == bx && static_cast<int64_t>(z[i]) == bz) here.push_back(frames[i]);
                }
                fs.erase(std::remove_if(fs.begin(), fs.end(), [&](int64_t v) {
                             return std::find(here.begin(), here.end(), v) != here.end();
                         }), fs.end());
            }
            if (!fs.empty()) out[{static_cast<int32_t>(k), B, bx, bz}] = fs;
        }
    }
    return out;
}

void History::put(const Key& k, const Row& r, bool only_new) {
    auto it = where.find(k);
    if (it == where.end()) {
        where[k] = store.size();
        store.push_back({k, r});
    } else if (!only_new) {
        store[it->second].second = r;
    }
}

void History::fold(const Rows& old, const Tables& t, int n_allies, const std::vector<int>& allies, bool absent_on) {
    const size_t n = old.size();
    std::vector<int64_t> bits(n);
    for (size_t i = 0; i < n; i++) bits[i] = static_cast<int64_t>(old[i].v[10]);
    if (absent_on && n) {
        const int64_t ns = static_cast<int64_t>(t.a_static.size()), nl = static_cast<int64_t>(t.lut.size());
        std::vector<int64_t> frames(n), uid(n), row_ally(n);
        std::vector<float> x(n), z(n), sight(n);
        std::vector<uint8_t> st(n);
        for (size_t i = 0; i < n; i++) {
            const Row& r = old[i];
            int64_t d = std::clamp<int64_t>(static_cast<int64_t>(r.v[2]), 0, ns - 1);
            int64_t tm = static_cast<int64_t>(r.v[3]);
            row_ally[i] = tm >= 0 ? t.lut[std::clamp<int64_t>(tm, 0, nl - 1)] : -9;
            frames[i] = static_cast<int64_t>(r.v[0]);
            uid[i] = static_cast<int64_t>(r.v[1]);
            x[i] = r.v[4], z[i] = r.v[5];
            st[i] = t.a_static[d];
            sight[i] = t.a_sight[d];
        }
        Known known(allies.size());
        for (auto& e : store) {
            if (e.first.type != 0) continue;
            const Row& r = e.second;
            int64_t d = std::min<int64_t>(static_cast<int64_t>(r.v[2]), ns - 1);
            if (t.a_static[d] && e.first.k < static_cast<int32_t>(known.size()))
                known[e.first.k].push_back({static_cast<int64_t>(r.v[1]), static_cast<int64_t>(r.v[4]),
                                            static_cast<int64_t>(r.v[5])});
        }
        AbsMarks marks = absence_marks(frames, uid, x, z, bits, row_ally, st, sight, allies, &known, absent_step);
        for (auto& m : marks) {
            auto it = absent.find(m.first);
            int64_t v = m.second.back();
            if (it == absent.end())
                absent[m.first] = std::max<int64_t>(-1, v);
            else
                it->second = std::max(it->second, v);
        }
    }
    for (int k = 0; k < n_allies; k++) {
        for (size_t i = 0; i < n; i++)
            if (((bits[i] >> (2 * k)) & 3) > 0) put({0, k, static_cast<int64_t>(old[i].v[1])}, old[i], false);
        for (size_t i = 0; i < n; i++)
            if ((((bits[i] >> (2 * k)) & 3) & 1) > 0) put({1, k, static_cast<int64_t>(old[i].v[1])}, old[i], true);
    }
}

void History::push(const State& st, const Tables& t, int n_allies, const std::vector<int>& allies, bool absent_on) {
    const int64_t frame = st.frame;
    if (!st.hits.empty() && (hit_log.empty() || hit_log.back()[0].v[0] != st.hits[0].v[0])) hit_log.push_back(st.hits);
    while (!hit_log.empty() && hit_log.front()[0].v[0] <= static_cast<float>(frame - 300)) hit_log.erase(hit_log.begin());
    chunks.push_back(st.units);
    while (chunks.size() > 1 && (chunks[0].empty() || chunks[0][0].v[0] < static_cast<float>(frame - RECENT_F))) {
        fold(chunks[0], t, n_allies, allies, absent_on);
        chunks.erase(chunks.begin());
    }
}

Rows History::units(int64_t f, const Tables& t) const {
    Rows out;
    const float old_f = static_cast<float>(f - MEMORY_F - 30);
    for (auto& e : store) {
        const Row& r = e.second;
        bool first = e.first.type == 1;
        bool old_mover = r.v[0] < old_f &&
                         !std::binary_search(t.static_defs.begin(), t.static_defs.end(), static_cast<int64_t>(r.v[2]));
        if (first || !old_mover) out.push_back(r);
    }
    for (auto& c : chunks) out.insert(out.end(), c.begin(), c.end());
    return out;
}

std::vector<Hit> History::hits() const {
    std::vector<Hit> out;
    for (auto& h : hit_log) out.insert(out.end(), h.begin(), h.end());
    return out;
}

}  // namespace armynet
