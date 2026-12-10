// The native helper against serve.py on captured states (todo/army-model-native-helper.md, layer by layer):
//   parity --states <capture dir> --dump <serve_dump dir> --orders <serve_replay out dir>
//          --model <onnx dir> [--threads 1] [--fbias -0.19] [--keep a,b,...]
// Runs every state through the native server with serve's own random draws (the dump's tape), and compares the
// units array, the model's inputs bit for bit, its outputs, the past orders and task starts fed back in, and the
// orders file byte for byte. Times the native part and the model per decision.
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <map>
#include <sstream>

#include "binio.h"
#include "server.h"

using namespace armynet;
namespace fs = std::filesystem;

struct Tally {
    int64_t decisions = 0, bad = 0, elems = 0, bad_elems = 0;
    double maxdiff = 0;
};
static std::map<std::string, Tally> tally;
static int verbose_left = 8;

static void compare(const std::string& name, const Arr* ref, const void* mine, char dt, const std::vector<int64_t>& shape,
                    int64_t frame) {
    Tally& t = tally[name];
    t.decisions++;
    if (!ref) {
        t.bad++;
        if (verbose_left > 0) std::printf("  f%lld %s: missing from the dump\n", (long long)frame, name.c_str()), verbose_left--;
        return;
    }
    if (ref->shape != shape) {
        t.bad++;
        if (verbose_left > 0) {
            std::printf("  f%lld %s: shape dump(", (long long)frame, name.c_str());
            for (auto s : ref->shape) std::printf("%lld,", (long long)s);
            std::printf(") mine(");
            for (auto s : shape) std::printf("%lld,", (long long)s);
            std::printf(")\n");
            verbose_left--;
        }
        return;
    }
    int64_t n = ref->count(), bad = 0, first = -1;
    double md = 0;
    for (int64_t i = 0; i < n; i++) {
        bool same;
        double diff = 0;
        if (dt == 'f') {
            float a = ref->as<float>()[i], b = static_cast<const float*>(mine)[i];
            same = std::memcmp(&a, &b, 4) == 0;
            diff = std::fabs(static_cast<double>(a) - b);
        } else if (dt == 'd') {
            double a = ref->as<double>()[i], b = static_cast<const double*>(mine)[i];
            same = std::memcmp(&a, &b, 8) == 0;
            diff = std::fabs(a - b);
        } else if (dt == 'q') {
            same = ref->as<int64_t>()[i] == static_cast<const int64_t*>(mine)[i];
            diff = same ? 0 : 1;
        } else {
            same = (ref->as<uint8_t>()[i] != 0) == (static_cast<const uint8_t*>(mine)[i] != 0);
            diff = same ? 0 : 1;
        }
        if (!same) {
            bad++;
            if (first < 0) first = i;
            if (diff == diff) md = std::max(md, diff);
        }
    }
    t.elems += n;
    t.bad_elems += bad;
    t.maxdiff = std::max(t.maxdiff, md);
    if (bad) {
        t.bad++;
        if (verbose_left > 0) {
            std::printf("  f%lld %s: %lld of %lld differ, max %.3g, first at %lld", (long long)frame, name.c_str(),
                        (long long)bad, (long long)n, md, (long long)first);
            if (dt == 'f')
                std::printf(" (dump %.9g mine %.9g)", ref->as<float>()[first], static_cast<const float*>(mine)[first]);
            if (dt == 'd')
                std::printf(" (dump %.17g mine %.17g)", ref->as<double>()[first], static_cast<const double*>(mine)[first]);
            std::printf("\n");
            verbose_left--;
        }
    }
}

// serve's draws for one decision, replayed in order
struct TapeRng : Rng {
    std::vector<const Arr*> tape;
    size_t at = 0;
    const Arr* take(const char* kind, int64_t n) {
        if (!error.empty()) return nullptr;
        if (at >= tape.size()) {
            error = std::string("tape ran out at a ") + kind + " draw";
            return nullptr;
        }
        const Arr* a = tape[at++];
        if (a->name != std::string("draw:") + kind || a->count() != n) {
            char b[160];
            std::snprintf(b, sizeof b, "tape entry %zu is %s x%lld, wanted %s x%lld", at - 1, a->name.c_str(),
                          (long long)a->count(), kind, (long long)n);
            error = b;
            return nullptr;
        }
        return a;
    }
    double random() override {
        auto* a = take("random", 1);
        return a ? a->as<double>()[0] : 0.5;
    }
    void random_n(int64_t n, std::vector<double>& out) override {
        out.assign(n, 0.5);
        if (auto* a = take("random", n)) std::memcpy(out.data(), a->data.data(), n * 8);
    }
    void unused_random(int64_t n) override { take("random", n); }
    void unused_integers(int64_t n) override { take("integers", n); }
    double normal(double, double) override {
        auto* a = take("normal", 1);
        return a ? a->as<double>()[0] : 0.0;
    }
};

static std::string opt(int argc, char** argv, const char* k, const char* def) {
    for (int i = 1; i + 1 < argc; i++)
        if (!std::strcmp(argv[i], k)) return argv[i + 1];
    return def;
}

static std::string slurp(const fs::path& p) {
    std::ifstream f(p, std::ios::binary);
    std::stringstream ss;
    ss << f.rdbuf();
    return ss.str();
}

int main(int argc, char** argv) {
    const std::string states = opt(argc, argv, "--states", ""), dump = opt(argc, argv, "--dump", ""),
                      orders = opt(argc, argv, "--orders", ""),
                      model_dir = opt(argc, argv, "--model", "");
    ServeOptions so;
    so.threads = std::stoi(opt(argc, argv, "--threads", "1"));
    so.fbias = std::stod(opt(argc, argv, "--fbias", "-0.19"));
    so.commit_s = std::stod(opt(argc, argv, "--commit", "0"));
    so.commit_floor = std::stod(opt(argc, argv, "--commit-floor", "1"));
    so.commit_keep = std::stod(opt(argc, argv, "--commit-keep", "512"));
    so.stand = opt(argc, argv, "--stand", "");
    for (int i = 1; i < argc; i++) so.commit_fixed |= std::strcmp(argv[i], "--commit-fixed") == 0;
    for (int i = 1; i < argc; i++) so.idle_fix |= std::strcmp(argv[i], "--idle-fix") == 0;
    for (int i = 1; i < argc; i++) so.shape_keep |= std::strcmp(argv[i], "--shape-keep") == 0;
    for (int i = 1; i < argc; i++) so.commit_arrive |= std::strcmp(argv[i], "--commit-arrive") == 0;
    for (int i = 1; i < argc; i++) so.commit_filter |= std::strcmp(argv[i], "--commit-filter") == 0;
    for (int i = 1; i < argc; i++) so.range_stop |= std::strcmp(argv[i], "--range-stop") == 0;
    for (int i = 1; i < argc; i++) so.hybrid |= std::strcmp(argv[i], "--hybrid") == 0;
    for (int i = 1; i < argc; i++) {
        so.bal |= std::strcmp(argv[i], "--bal") == 0;
        so.commit_plane |= std::strcmp(argv[i], "--commit-plane") == 0;
        so.lossmem |= std::strcmp(argv[i], "--lossmem") == 0;
    }
    for (int i = 1; i < argc; i++) so.force_idle &= std::strcmp(argv[i], "--no-force-idle") != 0;
    {
        std::stringstream ks(opt(argc, argv, "--keep", ""));
        std::string k;
        while (std::getline(ks, k, ',')) so.keep.push_back(k);
    }
    std::string err;
    Server sv;
    sv.debug = true;
    const std::string reasons_p = opt(argc, argv, "--reasons", "");
    if (!reasons_p.empty()) sv.reasons = std::fopen(reasons_p.c_str(), "w");
    const std::string consist_p = opt(argc, argv, "--consist", "");
    if (!consist_p.empty()) sv.consist = std::fopen(consist_p.c_str(), "w");
    if (!sv.init(states + "/armynet_static.txt", model_dir, so, err)) return std::printf("%s\n", err.c_str()), 2;
    std::vector<fs::path> files;
    for (auto& e : fs::directory_iterator(states))
        if (e.path().filename().string().rfind("state-", 0) == 0) files.push_back(e.path());
    std::sort(files.begin(), files.end());
    std::printf("%zu states, %zu defs, %zu holders, map %dx%d, member head %d\n", files.size(), sv.s.defs.size(),
                sv.s.holders.size(), sv.s.mapx, sv.s.mapz, int(sv.has_member));
    std::vector<double> per_native, per_model;
    // per decision: frame native push units example model rows past starts (ms; the parts of native, then sizes)
    const std::string times_p = opt(argc, argv, "--times", "");
    FILE* times = times_p.empty() ? nullptr : std::fopen(times_p.c_str(), "w");
    int64_t n_orders = 0, bad_orders = 0, order_lines = 0, last = -1, n_full = 0;
    for (auto& p : files) {
        const std::string text = slurp(p);
        State st;
        if (!parse_state(text.data(), text.size(), st) || st.frame <= last) continue;
        last = st.frame;
        char nm[64];
        std::snprintf(nm, sizeof nm, "/dec-%07lld.bin", (long long)st.frame);
        std::vector<Arr> dec;
        if (fs::exists(dump + nm)) dec = read_bin(dump + nm);
        auto find = [&](const std::string& k) -> const Arr* {
            for (auto& a : dec)
                if (a.name == k) return &a;
            return nullptr;
        };
        TapeRng tape;
        for (auto& a : dec)
            if (a.name.rfind("draw:", 0) == 0) tape.tape.push_back(&a);
        std::string out;
        sv.last_inputs = Inputs();
        if (!sv.decide(st, tape, out, err)) {
            std::printf("  f%lld: %s\n", (long long)st.frame, err.c_str());
            err.clear();
            tally["tape"].bad++;
        } else if (tape.at != tape.tape.size()) {
            tally["tape"].bad++;
            if (verbose_left-- > 0)
                std::printf("  f%lld: %zu of %zu draws used\n", (long long)st.frame, tape.at, tape.tape.size());
        }
        tally["tape"].decisions++;
        per_native.push_back(sv.ms_native);
        if (times)
            std::fprintf(times, "%lld %.3f %.3f %.3f %.3f %.3f %zu %zu %zu\n", (long long)st.frame, sv.ms_native,
                         sv.ms_push, sv.ms_units, sv.ms_example, sv.ms_model, sv.last_units.size(),
                         sv.last_past.size(), sv.last_starts.size());
        if (sv.ms_model > 0) per_model.push_back(sv.ms_model);
        const int64_t f = st.frame;
        // a long fixture dumps the arrays every Nth decision only (serve_dump --every); the orders are checked always
        const bool full = find("live:units") != nullptr;
        if (full) n_full++;
        if (full) compare("units", find("live:units"), sv.last_units.data(), 'f', {static_cast<int64_t>(sv.last_units.size()), NCOL}, f);
        if (full) compare("past", find("live:orders"), sv.last_past.data(), 'd', {static_cast<int64_t>(sv.last_past.size()), 11}, f);
        if (full) compare("starts", find("live:starts"), sv.last_starts.data(), 'd', {static_cast<int64_t>(sv.last_starts.size()), 5}, f);
        const Inputs& in = sv.last_inputs;
        if (full && in.n) {
            compare("in:tok", find("step:in:tok"), in.tok.data(), 'f', {1, in.n, TOKEN_F}, f);
            compare("in:grid", find("step:in:grid"), in.grid.data(), 'f', {1, in.ch, G, G}, f);
            compare("force", find("forces:in:force"), sv.last_fidx.data(), 'q', {1, static_cast<int64_t>(sv.last_fidx.size())}, f);
            for (auto& t : sv.last_main)
                compare("out:" + t.name, find("step:out:" + t.name), t.data.data(), t.type == 1 ? 'f' : t.type == 9 ? 'b' : 'q', t.shape, f);
            for (auto& t : sv.last_forces)
                compare("fo:" + t.name, find("forces:out:" + t.name), t.data.data(), t.type == 1 ? 'f' : t.type == 9 ? 'b' : 'q', t.shape, f);
        }
        std::snprintf(nm, sizeof nm, "/orders-%07lld.txt", (long long)st.frame);
        if (!orders.empty()) {
            n_orders++;
            std::string ref = fs::exists(orders + nm) ? slurp(orders + nm) : std::string("(missing)");
            ref.erase(std::remove(ref.begin(), ref.end(), '\r'), ref.end());
            for (char ch : out) order_lines += ch == '\n';
            if (ref != out) {
                bad_orders++;
                if (verbose_left-- > 0)
                    std::printf("  f%lld orders differ:\n--- serve\n%s--- native\n%s", (long long)f, ref.c_str(), out.c_str());
            }
        }
    }
    std::printf("\n%-14s %9s %9s %12s %12s %10s\n", "array", "decisions", "differ", "elements", "differ", "max diff");
    for (auto& kv : tally)
        std::printf("%-14s %9lld %9lld %12lld %12lld %10.3g\n", kv.first.c_str(), (long long)kv.second.decisions,
                    (long long)kv.second.bad, (long long)kv.second.elems, (long long)kv.second.bad_elems, kv.second.maxdiff);
    std::printf("arrays checked on %lld decisions\n", (long long)n_full);
    std::printf("orders files: %lld of %lld differ (%lld lines)\n", (long long)bad_orders, (long long)n_orders,
                (long long)order_lines);
    auto q = [](std::vector<double> v, double p) { std::sort(v.begin(), v.end()); return v.empty() ? 0.0 : v[std::min(v.size() - 1, size_t(v.size() * p))]; };
    std::printf("native part median %.2f ms, 95th %.2f, max %.2f; model (main+forces+offset) median %.2f ms, 95th %.2f\n",
                q(per_native, 0.5), q(per_native, 0.95), q(per_native, 1.0), q(per_model, 0.5), q(per_model, 0.95));
    if (times) std::fclose(times);
    if (sv.reasons) std::fclose(sv.reasons);
    return bad_orders ? 1 : 0;
}
