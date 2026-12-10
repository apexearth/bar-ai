// tasks.groups_at, step for step: the same visiting order (unit id), the same float operations (numpy's pairwise mean),
// the same merge and tie rule (distance, then the smaller pair, then the lower indices), the same row-minimum update.
#include "groups.h"

#include <algorithm>
#include <limits>
#include <map>
#include <numeric>
#include <tuple>
#include <unordered_map>

#include "npmath.h"

namespace armynet {

int group_class_of(bool fly, const double* move, bool kbot) {
    const bool land = move[0] != 0, water = move[1] != 0, under = move[2] != 0;
    if (fly) return AIR;
    if (!land && !water) return -1;
    if (!land) return under ? SUB : SHIP;
    if (water) return HOVER;
    if (under) return AMPHIB;
    return kbot ? BOT : VEHICLE;
}

namespace {

double mean_of(const std::vector<double>& v, const std::vector<size_t>& idx) {
    std::vector<double> a(idx.size());
    for (size_t i = 0; i < idx.size(); i++) a[i] = v[idx[i]];
    return np::mean_f64(a.data(), static_cast<int64_t>(a.size()));
}

}  // namespace

Groups groups_at(const std::vector<int64_t>& task, const std::vector<double>& x, const std::vector<double>& z,
                 const std::vector<int64_t>& mclass, const std::vector<int64_t>& uid, int cap) {
    const size_t n = task.size();
    std::vector<size_t> order(n);
    std::iota(order.begin(), order.end(), size_t(0));
    std::stable_sort(order.begin(), order.end(), [&](size_t a, size_t b) { return uid[a] < uid[b]; });
    std::vector<int64_t> joint(n, -1);
    std::unordered_map<int64_t, int64_t> ids;
    for (size_t j : order)
        if (task[j] >= 0) {
            auto it = ids.find(task[j]);
            if (it == ids.end()) it = ids.emplace(task[j], static_cast<int64_t>(ids.size())).first;
            joint[j] = it->second;
        }
    // tasks.cluster_targets over the free units, in unit-id order
    struct Cent {
        double x, z;
        int64_t n;
    };
    std::vector<Cent> cent;
    std::vector<std::vector<size_t>> clusters;
    for (size_t j : order) {
        if (task[j] >= 0) continue;
        bool placed = false;
        for (size_t g = 0; g < cent.size(); g++) {
            const double a = cent[g].x - x[j], b = cent[g].z - z[j];
            if (a * a + b * b <= 600.0 * 600.0) {
                clusters[g].push_back(j);
                const double nn = static_cast<double>(cent[g].n);
                cent[g] = {(cent[g].x * nn + x[j]) / (nn + 1), (cent[g].z * nn + z[j]) / (nn + 1), cent[g].n + 1};
                placed = true;
                break;
            }
        }
        if (!placed) {
            clusters.push_back({j});
            cent.push_back({x[j], z[j], 1});
        }
    }
    const int64_t nj = static_cast<int64_t>(ids.size());
    for (size_t g = 0; g < clusters.size(); g++)
        for (size_t j : clusters[g]) joint[j] = nj + static_cast<int64_t>(g);
    // one group per (joint, class), members in unit-id order; groups in the order of their lowest unit id
    struct G {
        int64_t joint, cls;
        std::vector<size_t> mem;
    };
    std::map<std::pair<int64_t, int64_t>, size_t> at;
    std::vector<G> groups;
    for (size_t j : order) {
        const auto key = std::make_pair(joint[j], mclass[j]);
        auto it = at.find(key);
        if (it == at.end()) {
            it = at.emplace(key, groups.size()).first;
            groups.push_back({joint[j], mclass[j], {}});
        }
        groups[it->second].mem.push_back(j);
    }
    // (visiting in unit-id order already sorts the groups by their lowest unit id, as the Python sort does)
    const size_t ng = groups.size();
    std::vector<bool> alive(ng, true);
    if (static_cast<int>(ng) > cap) {
        const double INF = std::numeric_limits<double>::infinity();
        std::vector<double> cx(ng), cz(ng), size(ng);
        for (size_t g = 0; g < ng; g++)
            cx[g] = mean_of(x, groups[g].mem), cz[g] = mean_of(z, groups[g].mem),
            size[g] = static_cast<double>(groups[g].mem.size());
        std::vector<double> dist(ng * ng, INF);
        auto D = [&](size_t r, size_t c) -> double& { return dist[r * ng + c]; };
        for (size_t r = 0; r < ng; r++)
            for (size_t c = r + 1; c < ng; c++)
                if (groups[r].cls == groups[c].cls) {
                    const double a = cx[r] - cx[c], b = cz[r] - cz[c];
                    D(r, c) = a * a + b * b;
                }
        std::vector<double> rowmin(ng, INF);
        for (size_t r = 0; r < ng; r++)
            for (size_t c = 0; c < ng; c++) rowmin[r] = std::min(rowmin[r], D(r, c));
        int64_t left = static_cast<int64_t>(ng);
        std::vector<double> old_a(ng), old_b(ng);
        while (left > cap) {
            double m = INF;
            for (double v : rowmin) m = std::min(m, v);
            if (!(m < INF)) break;
            std::tuple<double, size_t, size_t> pick{INF, 0, 0};
            bool any = false;
            for (size_t r = 0; r < ng; r++) {
                if (rowmin[r] != m) continue;
                for (size_t c = 0; c < ng; c++)
                    if (D(r, c) == m) {
                        const std::tuple<double, size_t, size_t> k{size[r] + size[c], r, c};
                        if (!any || k < pick) pick = k, any = true;
                    }
            }
            const size_t a = std::get<1>(pick), b = std::get<2>(pick);
            for (size_t r = 0; r < ng; r++) old_a[r] = D(r, a), old_b[r] = D(r, b);
            const size_t big = size[a] >= size[b] ? a : b;
            std::vector<size_t> mem = groups[a].mem;
            mem.insert(mem.end(), groups[b].mem.begin(), groups[b].mem.end());
            std::stable_sort(mem.begin(), mem.end(), [&](size_t p, size_t q) { return uid[p] < uid[q]; });
            groups[a] = {groups[big].joint, groups[a].cls, std::move(mem)};
            alive[b] = false;
            size[a] += size[b];
            cx[a] = mean_of(x, groups[a].mem), cz[a] = mean_of(z, groups[a].mem);
            for (size_t r = 0; r < ng; r++) D(b, r) = INF, D(r, b) = INF;
            for (size_t r = 0; r < ng; r++) {
                const bool ok = alive[r] && groups[r].cls == groups[a].cls && r != a;
                const double p = cx[a] - cx[r], q = cz[a] - cz[r];
                const double row = p * p + q * q;
                D(a, r) = (ok && r > a) ? row : INF;
                D(r, a) = (ok && r < a) ? row : INF;
            }
            left--;
            for (size_t r = 0; r < ng; r++) {
                const bool stale = r == a || ((rowmin[r] == old_a[r] || rowmin[r] == old_b[r]) && rowmin[r] < INF);
                rowmin[r] = std::min(rowmin[r], D(r, a));
                if (stale) {
                    double v = INF;
                    for (size_t c = 0; c < ng; c++) v = std::min(v, D(r, c));
                    rowmin[r] = v;
                }
            }
            rowmin[b] = INF;
        }
    }
    Groups out;
    out.group.assign(n, -1);
    for (size_t g = 0; g < ng; g++) {
        if (!alive[g]) continue;
        const int64_t gi = static_cast<int64_t>(out.joint.size());
        for (size_t j : groups[g].mem) out.group[j] = gi;
        out.joint.push_back(groups[g].joint);
        out.cls.push_back(groups[g].cls);
    }
    return out;
}

std::vector<int64_t> blocks_at(const std::vector<int64_t>& joint, const std::vector<double>& x,
                               const std::vector<double>& z, const std::vector<int64_t>& uid, int limit) {
    const size_t n = joint.size();
    std::vector<int64_t> out(n, -1);
    if (n == 0) return out;
    std::vector<size_t> order(n);
    std::iota(order.begin(), order.end(), size_t(0));
    std::stable_sort(order.begin(), order.end(), [&](size_t a, size_t b) { return uid[a] < uid[b]; });
    std::unordered_map<int64_t, size_t> at;
    std::vector<std::vector<size_t>> members;
    for (size_t j : order) {
        auto it = at.find(joint[j]);
        if (it == at.end()) {
            it = at.emplace(joint[j], members.size()).first;
            members.emplace_back();
        }
        members[it->second].push_back(j);
    }
    const size_t L = static_cast<size_t>(limit);
    std::vector<std::vector<size_t>> items;
    for (auto mem : members) {
        while (mem.size() > L) {
            const double mx = mean_of(x, mem), mz = mean_of(z, mem);
            size_t s = 0;
            double best = -1.0;
            for (size_t k = 0; k < mem.size(); k++) {
                const double a = x[mem[k]] - mx, b = z[mem[k]] - mz;
                const double d = a * a + b * b;
                if (d > best) best = d, s = k;
            }
            const size_t sj = mem[s];
            std::vector<double> ds(mem.size());
            for (size_t k = 0; k < mem.size(); k++) {
                const double a = x[mem[k]] - x[sj], b = z[mem[k]] - z[sj];
                ds[k] = a * a + b * b;
            }
            std::vector<size_t> idx(mem.size());
            std::iota(idx.begin(), idx.end(), size_t(0));
            std::stable_sort(idx.begin(), idx.end(), [&](size_t p, size_t q) { return ds[p] < ds[q]; });
            std::vector<bool> take(mem.size(), false);
            for (size_t k = 0; k < L; k++) take[idx[k]] = true;
            std::vector<size_t> chunk, rest;
            for (size_t k = 0; k < mem.size(); k++) (take[k] ? chunk : rest).push_back(mem[k]);
            items.push_back(std::move(chunk));
            mem = std::move(rest);
        }
        items.push_back(mem);
    }
    const size_t ni = items.size();
    std::vector<int64_t> size(ni);
    std::vector<double> ix(ni), iz(ni);
    for (size_t k = 0; k < ni; k++)
        size[k] = static_cast<int64_t>(items[k].size()), ix[k] = mean_of(x, items[k]), iz[k] = mean_of(z, items[k]);
    std::vector<bool> fr(ni, true);
    size_t left = ni;
    int64_t nb = 0;
    while (left > 0) {
        size_t seed = 0;
        int64_t bs = -1;
        for (size_t k = 0; k < ni; k++)
            if (fr[k] && size[k] > bs) bs = size[k], seed = k;
        fr[seed] = false, left--;
        std::vector<size_t> blk = items[seed];
        int64_t room = static_cast<int64_t>(L) - size[seed];
        while (true) {
            bool any = false;
            for (size_t k = 0; k < ni; k++)
                if (fr[k] && size[k] <= room) {
                    any = true;
                    break;
                }
            if (!any) break;
            std::stable_sort(blk.begin(), blk.end(), [&](size_t p, size_t q) { return uid[p] < uid[q]; });
            const double bx = mean_of(x, blk), bz = mean_of(z, blk);
            size_t pick = 0;
            double best = std::numeric_limits<double>::infinity();
            bool got = false;
            for (size_t k = 0; k < ni; k++) {
                if (!(fr[k] && size[k] <= room)) continue;
                const double a = ix[k] - bx, b = iz[k] - bz;
                const double d = a * a + b * b;
                if (!got || d < best) best = d, pick = k, got = true;
            }
            fr[pick] = false, left--;
            blk.insert(blk.end(), items[pick].begin(), items[pick].end());
            room -= size[pick];
        }
        for (size_t j : blk) out[j] = nb;
        nb++;
    }
    return out;
}

}  // namespace armynet
