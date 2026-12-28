// How long the sharing out of a formation's spots takes (line.h formation), by group size. Prints ms, the least of 5.
#include <chrono>
#include <cstdio>
#include <random>
#include "../src/line.h"
using namespace bl;
int main() {
    std::mt19937 g(7);
    for (int n : {20, 60, 120, 212, 400, 800}) {
        double best = 1e9, cost = 0, worst = 0;
        for (int k = 0; k < 5; k++) {
            std::uniform_real_distribution<float> u(0, 1500);
            std::vector<XZ> s(n);
            for (auto& p : s) p = {u(g), u(g)};
            const auto t = std::chrono::steady_clock::now();
            formation({3000, 3000}, 12, 0.7f, s, &cost);
            const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t).count();
            best = std::min(best, ms);
            double least = 0;
            if (n <= 400) formation({3000, 3000}, 12, 0.7f, s, &least, 1 << 30), worst = std::max(worst, cost / least);
        }
        printf("%d units: %.2f ms, distance against the least at most x%.4f (0: not worked out)\n", n, best, worst);
    }
}
