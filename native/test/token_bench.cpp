// Time the tokenizer on live View dumps (the AI's dump_frames files): token_bench <dump.bla> [team] [repeats]
// Builds the tokens at the dump's frame, from a fresh Tokenizer (first build indexes every row) and then again.
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <string>

#include "../src/arrays.h"
#include "../src/tokens.h"

int main(int argc, char** argv) {
    if (argc < 2) {
        std::printf("token_bench <dump.bla> [team] [repeats]\n");
        return 2;
    }
    std::string err;
    bl::Arrays a;
    bl::View v;
    if (!bl::load_arrays(argv[1], a, err) || !bl::view_from_arrays(a, v, err)) {
        std::printf("%s\n", err.c_str());
        return 2;
    }
    const int team = argc > 2 ? std::atoi(argv[2]) : 0, reps = argc > 3 ? std::atoi(argv[3]) : 20;
    int frame = 0;
    for (int64_t i = 0; i < v.units.rows(); i++) frame = std::max(frame, (int)v.units.at(i, 0));
    frame += 10;
    auto ms = [](auto t0) {
        return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    };
    bl::Tokenizer tk;
    auto t0 = std::chrono::steady_clock::now();
    tk.init(v);
    double init = ms(t0);
    t0 = std::chrono::steady_clock::now();
    bl::Tokens t = tk.build(v, team, frame, 0);
    double first = ms(t0);
    double best = 1e9, sum = 0;
    for (int r = 0; r < reps; r++) {
        t0 = std::chrono::steady_clock::now();
        t = tk.build(v, team, frame, 0);
        double x = ms(t0);
        best = std::min(best, x);
        sum += x;
    }
    std::printf("frame %d team %d: rows units %lld dead %lld orders %lld queues %lld; T %d (queue %d enemy %d mem %d)\n",
                frame, team, (long long)v.units.rows(), (long long)v.dead.rows(), (long long)v.orders.rows(),
                (long long)v.queues.size() / 5, t.T, t.count[bl::K_QUEUE], t.count[bl::K_ENEMY],
                t.count[bl::K_ENEMY_MEM]);
    std::printf("init %.2f ms, first build %.2f ms, then best %.3f ms mean %.3f ms\n", init, first, best, sum / reps);
    return 0;
}
