// printed() against printed_slow(): every number must come out the same to the last bit.
#include "../ai/engine.h"

#include <cstdio>
#include <random>

int main() {
    std::mt19937_64 r(7);
    const char* fmts[5] = {"%.0f", "%.1f", "%.2f", "%.3f", "%.4f"};
    long long bad = 0, n = 0;
    auto one = [&](double v) {
        for (const char* f : fmts) {
            const double a = bl::printed(v, f), b = bl::printed_slow(v, f);
            n++;
            if (std::memcmp(&a, &b, 8) != 0 && !(std::isnan(a) && std::isnan(b)) && ++bad < 20) std::printf("%s of %.9g: %.17g, was %.17g\n", f, v, a, b);
        }
    };
    for (int i = 0; i < 400000; i++) one(i / 32.0 - 6000), one(i / 1000.0), one(std::nextafter((float)(i / 200.0), 1e9f)), one(-i / 200.0);
    for (double s : {1.0, 100.0, 20000.0, 1e6, 1e8, 1e10}) {
        std::uniform_real_distribution<double> u(-s, s);
        for (int i = 0; i < 600000; i++) one(u(r));
    }
    for (double v : {0.0, -0.0, -0.3, 0.05, 0.995, 0.99999, 1e9, 3e9, 1e30}) one(v);
    std::printf("%lld compared, %lld differ\n", n, bad);
    return bad != 0;
}
