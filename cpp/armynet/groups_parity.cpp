// groups_at and blocks_at on armies written by tools/armynet/groups_parity.py: reads the case count, then per case
// "n cap limit" and n lines "task x z mclass uid" (x and z as %.17g); prints the group of every unit, the joint id
// and class of every group, then every unit's attention block.
#include <cstdio>
#include <vector>

#include "groups.h"

int main(int argc, char** argv) {
    if (argc < 2) return 2;
    FILE* f = std::fopen(argv[1], "r");
    if (!f) return 2;
    int cases = 0;
    if (std::fscanf(f, "%d", &cases) != 1) return 2;
    for (int k = 0; k < cases; k++) {
        long long n = 0;
        int cap = 0, limit = 0;
        if (std::fscanf(f, "%lld %d %d", &n, &cap, &limit) != 3) return 2;
        std::vector<int64_t> task(n), mc(n), uid(n);
        std::vector<double> x(n), z(n);
        for (long long i = 0; i < n; i++) {
            long long t, m, u;
            if (std::fscanf(f, "%lld %lf %lf %lld %lld", &t, &x[i], &z[i], &m, &u) != 5) return 2;
            task[i] = t, mc[i] = m, uid[i] = u;
        }
        const armynet::Groups g = armynet::groups_at(task, x, z, mc, uid, cap);
        std::vector<int64_t> ju(n);
        for (long long i = 0; i < n; i++) ju[i] = g.joint[g.group[i]];
        const std::vector<int64_t> b = armynet::blocks_at(ju, x, z, uid, limit);
        std::printf("G");
        for (auto v : g.group) std::printf(" %lld", static_cast<long long>(v));
        std::printf("\nJ");
        for (auto v : g.joint) std::printf(" %lld", static_cast<long long>(v));
        std::printf("\nC");
        for (auto v : g.cls) std::printf(" %lld", static_cast<long long>(v));
        std::printf("\nB");
        for (auto v : b) std::printf(" %lld", static_cast<long long>(v));
        std::printf("\n");
    }
    return 0;
}
