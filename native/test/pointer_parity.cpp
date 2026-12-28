// The pointer network's maps from a View file, for tools/pointer_parity.py: pointer_parity <view.bla> <team> <out.bin> <frame>...
// Out: per frame CH*N*N floats, then NS floats. Prints the time a step took.
#include <cstdio>
#include <cstdlib>
#include <set>

#include "../src/arrays.h"
#include "../src/pointer.h"

int main(int argc, char** argv) {
    bl::Arrays a;
    bl::View v;
    std::string err;
    if (argc < 5 || !bl::load_arrays(argv[1], a, err) || !bl::view_from_arrays(a, v, err)) return std::printf("failed: %s\n", err.c_str()), 1;
    bl::Pointer p;
    if (!p.init(v, std::atoi(argv[2]), "", "", false, err)) return std::printf("failed: %s\n", err.c_str()), 1;
    std::set<int> at;
    for (int i = 4; i < argc; i++) at.insert(std::atoi(argv[i]));
    FILE* f = std::fopen(argv[3], "wb");
    int n = 0;
    for (int q = 0; q <= *at.rbegin(); q += bl::Pointer::STEP, n++) {
        p.step(v, q, at.count(q) > 0);
        if (at.count(q)) std::fwrite(p.x().data(), 4, p.x().size(), f), std::fwrite(p.s().data(), 4, p.s().size(), f);
    }
    std::fclose(f);
    std::printf("%d steps, %.2f ms each, the worst %.2f\n", n, p.game_ms / n, p.game_most);
}
