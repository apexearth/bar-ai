// The army model's native helper: serve.py's loop for the G2 path. Started by the bot (ArmyNetLaunch, a line per
// argument in armynet-launch.txt), which adds --dir <bridge folder> --log <file>.
//   armynet --model <onnx dir> --forces --learned [--rally] [--arc] [--cluster-fight] [--force-idle] [--absent]
//           [--fbias F] [--keep a,b] [--threads 1] [--seed 1] (--dir D | --find root) [--log F]
// Reads armynet_state.txt as it changes, answers each newer state with armynet_orders.txt (written whole, then
// renamed); exits 3 when the state file is still for 120 s, its frame goes back (a new game) or the --parent engine
// process is gone; exits 4 when another server holds the seat folder's serve.lock.
#include <algorithm>
#include <cctype>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <set>
#include <sstream>
#include <thread>

#include "platform.h"
#include "server.h"

using namespace armynet;
namespace fs = std::filesystem;
using clk = std::chrono::steady_clock;

static void sleep_ms(int ms) { std::this_thread::sleep_for(std::chrono::milliseconds(ms)); }

// a game paused this long (or over) ends the helper; the bot relaunches one when its seat lock is free
static const int STATE_STILL_S = 120;

static bool slurp(const fs::path& p, std::string& out) {
    std::ifstream f(p, std::ios::binary);
    if (!f) return false;
    std::stringstream ss;
    ss << f.rdbuf();
    out = ss.str();
    return true;
}

// The rules air's ask (--air-ask, Fable L128): "Q dec frame kind ncand held", one "A dec i ..." line per candidate it
// priced (killM token 22, lossM 23), "E". The answer is "S dec i killM lossM" per candidate, "W dec wait", "E". With no
// air model the rule's own numbers go back as they came, so every decision stays the rule's.
struct AirAsk {
    int64_t last_dec = -1, asks = 0, cands = 0;
    fs::file_time_type seen{};
};

static void air_answer(const fs::path& d, AirAsk& aa) {
    const fs::path ask_p = d / "armynet_air_ask.txt";
    std::error_code ec;
    const auto mt = fs::last_write_time(ask_p, ec);
    if (ec || mt == aa.seen) return;
    std::string text;
    if (!slurp(ask_p, text)) return;
    std::istringstream in(text);
    std::string ln, out;
    int64_t dec = -1, n = 0;
    bool done = false;
    while (std::getline(in, ln)) {
        if (!ln.empty() && ln.back() == '\r') ln.pop_back();
        if (ln == "E") {
            done = true;
            break;
        }
        std::istringstream ls(ln);
        std::vector<std::string> t;
        for (std::string w; ls >> w;) t.push_back(w);
        if (t.size() >= 2 && t[0] == "Q") dec = std::atoll(t[1].c_str());
        if (t.size() >= 24 && t[0] == "A") {
            out += "S " + t[1] + " " + t[2] + " " + t[22] + " " + t[23] + "\n";
            n++;
        }
    }
    if (!done) return;   // the bot is still writing it
    aa.seen = mt;
    if (dec <= aa.last_dec) return;
    aa.last_dec = dec, aa.asks++, aa.cands += n;
    out += "W " + std::to_string(dec) + " 0\nE\n";
    const fs::path tmp = d / "armynet_air_reply.tmp", rep = d / "armynet_air_reply.txt";
    {
        std::ofstream f(tmp, std::ios::binary | std::ios::trunc);
        f << out;
    }
    for (int i = 0; i < 200; i++) {
        fs::rename(tmp, rep, ec);
        if (!ec) break;
        sleep_ms(1);
    }
}

static const char* MODEL_FILES[] = {"forces.onnx", "main.onnx", "main.onnx.data", "meta.json", "offset.onnx"};

// md5 over a model folder's files in MODEL_FILES order (tools/armynet/model_manifest.py computes the same)
static std::string folder_md5(const fs::path& dir, std::string& err) {
    Md5 h;
    std::vector<char> buf(1 << 20);
    for (const char* name : MODEL_FILES) {
        std::ifstream f(dir / name, std::ios::binary);
        if (!f) return err = "missing " + (dir / name).string(), "";
        while (f) {
            f.read(buf.data(), buf.size());
            if (f.gcount() > 0) h.update(reinterpret_cast<const unsigned char*>(buf.data()), size_t(f.gcount()));
        }
    }
    return h.hex();
}

// A stand head reads its own trunk's force embedding: the head folder's trunk.txt names the md5 of the model folder it
// was trained on, and a head for another trunk is never loaded. `--stand per-size` takes <model folder>/stand; a model
// with no head of its own plays the release read-out (force-idle). Returns the line the serve log gets.
static std::string pick_stand(ServeOptions& so, const fs::path& model_dir) {
    if (so.stand.empty()) return "";
    const fs::path head = so.stand == "per-size" ? model_dir / "stand" : fs::path(so.stand);
    std::string why, tag, err;
    const std::string trunk = folder_md5(model_dir, err);
    if (!fs::exists(head / "stand4.onnx")) why = "no stand head for this model";
    else if (!slurp(head / "trunk.txt", tag)) why = "no trunk.txt beside the stand head";
    else {
        tag.erase(tag.find_last_not_of(" \r\n\t") + 1);
        if (trunk.empty() || tag != trunk) why = "stand head trained on trunk " + tag + ", this model is " + trunk;
    }
    if (why.empty()) {
        so.stand = head.string();
        return "stand head " + so.stand + " (trunk " + trunk + ")";
    }
    so.stand.clear();
    so.force_idle = true;
    return why + ": release read-out (force-idle), no stand head";
}

// models.txt beside the models: "<weights> <model> <folder> <md5>", one a line, the first the default. The lobby names a
// model by its weight count (1.6M, 4M, 8M). One the
// manifest lists ships; one it does not is refused, so sizes are added or dropped without a rebuild
static bool pick_model(const fs::path& manifest, const std::string& size, fs::path& dir, std::string& name,
                       std::string& err) {
    std::ifstream f(manifest);
    if (!f) return err = "no model list at " + manifest.string(), false;
    std::string ln, have;
    while (std::getline(f, ln)) {
        std::stringstream ss(ln);
        std::string n, model, folder, md5;
        if (!(ss >> n >> model >> folder >> md5) || n[0] == '#') continue;
        have += (have.empty() ? "" : ", ") + n;
        auto lower = [](std::string s) {
            for (auto& ch : s) ch = static_cast<char>(std::tolower(static_cast<unsigned char>(ch)));
            return s;
        };
        if (!size.empty() && lower(n) != lower(size)) continue;
        dir = manifest.parent_path() / folder;
        name = n + " (" + model + ")";
        const std::string got = folder_md5(dir, err);
        if (got.empty()) return false;
        if (got != md5) return err = "model " + n + " files do not match the list (md5 " + got + ")", false;
        return true;
    }
    return err = "no model named " + size + " (this package has: " + have + ")", false;
}

static double age_s(const fs::path& p) {
    std::error_code ec;
    const auto t = fs::last_write_time(p, ec);
    if (ec) return 0;
    return std::chrono::duration<double>(fs::file_time_type::clock::now() - t).count();
}

int main(int argc, char** argv) {
    std::vector<std::string> a(argv + 1, argv + argc);
    auto has = [&](const char* k) { return std::find(a.begin(), a.end(), k) != a.end(); };
    auto opt = [&](const char* k, const std::string& def) {
        for (size_t i = 0; i + 1 < a.size(); i++)
            if (a[i] == k) return a[i + 1];
        return def;
    };
    if (a.size() == 3 && a[0] == "--dump-defs") {  // --dump-defs <armynet_static.txt> <out.json>: name -> live d_line
        armynet::UnitTable tb;
        armynet::Static s;
        std::string err;
        if (!tb.from_static(a[1], err) || !armynet::read_static(a[1], tb, s, err)) {
            std::fprintf(stderr, "%s\n", err.c_str());
            return 1;
        }
        std::ofstream o(a[2]);
        o << "{";
        for (size_t i = 0; i < s.defs.size(); i++) {
            const auto& r = s.defs[i];
            o << (i ? ",\n" : "\n") << "\"" << s.names[i] << "\": {\"range\": " << r[5] << ", \"metal\": " << r[2]
              << ", \"hp\": " << r[3] << ", \"speed\": " << r[4] << ", \"g\": " << r[6] << ", \"a\": " << r[7]
              << ", \"class\": " << r[1] << "}";
        }
        o << "\n}\n";
        std::printf("%zu defs\n", s.defs.size());
        return 0;
    }
    if (has("--log")) {
        std::freopen(opt("--log", "").c_str(), "w", stdout);
        std::setvbuf(stdout, nullptr, _IOLBF, 4096);
    }
    std::printf("%s\n", armynet::PROTOCOL_LINE);
    const std::set<std::string> flags = {"--forces", "--learned", "--rally", "--arc", "--cluster-fight", "--force-idle",
                                         "--absent", "--cpu", "--commit-fixed", "--idle-fix", "--shape-keep", "--commit-arrive", "--commit-filter",
                                         "--range-stop", "--zone-joint", "--no-idle", "--hybrid", "--bal", "--commit-plane", "--lossmem",
                                         "--zone-air", "--zone-f16", "--absent-grid", "--enemy-hits", "--hp-abs", "--air-ask"};
    const std::set<std::string> valued = {"--dir", "--find", "--log", "--model", "--models", "--size", "--threads", "--seed", "--keep",
                                          "--fbias", "--parent", "--commit", "--commit-floor", "--commit-keep", "--stand", "--zone-audit", "--range-table",
                                          "--zone", "--zone-keep-scale", "--zone-order-age", "--zone-period", "--zone-link"};
    for (size_t i = 0; i < a.size(); i++) {
        if (valued.count(a[i])) {
            i++;
            continue;
        }
        if (a[i] == "--zone-joint" && i + 1 < a.size() && (a[i + 1] == "1" || a[i + 1] == "2" || a[i + 1] == "3")) {
            i++;
            continue;
        }
        if (!flags.count(a[i])) {
            std::printf("unsupported argument %s: the native helper plays serve's G2 path only\n", a[i].c_str());
            return 2;
        }
    }
    if (!has("--forces") || !has("--learned")) {
        std::printf("the native helper needs --forces --learned\n");
        return 2;
    }
    ServeOptions so;
    so.threads = std::atoi(opt("--threads", "2").c_str());
    so.fbias = std::atof(opt("--fbias", "0").c_str());
    so.rally = has("--rally"), so.arc = has("--arc"), so.cluster_fight = has("--cluster-fight");
    so.force_idle = has("--force-idle");
    so.no_idle = has("--no-idle");
    so.commit_s = std::atof(opt("--commit", "0").c_str());
    so.commit_fixed = has("--commit-fixed");
    so.idle_fix = has("--idle-fix");
    so.shape_keep = has("--shape-keep");
    so.commit_arrive = has("--commit-arrive");
    so.commit_filter = has("--commit-filter");
    so.range_stop = has("--range-stop");
    so.hybrid = has("--hybrid");
    so.bal = has("--bal"), so.commit_plane = has("--commit-plane"), so.lossmem = has("--lossmem");
    so.commit_floor = std::atof(opt("--commit-floor", "1").c_str());
    so.commit_keep = std::atof(opt("--commit-keep", "512").c_str());
    so.stand = opt("--stand", "");
    so.zone = opt("--zone", "");
    so.zone_joint = has("--zone-joint") ? std::max(1, std::atoi(opt("--zone-joint", "1").c_str())) : 0;
    so.zone_link = std::atof(opt("--zone-link", "0.5").c_str());
    so.zone_air = has("--zone-air");
    so.zone_f16 = has("--zone-f16");
    so.zone_audit = opt("--zone-audit", "");
    so.range_table = opt("--range-table", "");
    so.absent_grid = has("--absent-grid");
    so.enemy_hits = has("--enemy-hits");
    so.hp_abs = has("--hp-abs");
    so.zone_age_seen = opt("--zone-order-age", "lines") == "seen";
    so.zone_period = std::max<int64_t>(10, std::atoll(opt("--zone-period", "300").c_str()) / 10 * 10);
    so.zone_keep_scale = std::atof(opt("--zone-keep-scale", "1").c_str());
    so.zone_seed = static_cast<uint64_t>(std::atoll(opt("--seed", "1").c_str()));
    const char* env = std::getenv("BARAI_ABSENT");
    so.absent = has("--absent") || (env && std::strcmp(env, "1") == 0);
    {
        std::stringstream ks(opt("--keep", ""));
        std::string k;
        while (std::getline(ks, k, ',')) so.keep.push_back(k);
    }
    fs::path d = opt("--dir", ".");
    if (has("--find")) {
        const fs::path root = opt("--find", ".");
        const auto t0 = fs::file_time_type::clock::now() - std::chrono::seconds(5);
        std::printf("waiting for an armynet-t* folder under %s\n", root.string().c_str());
        for (bool found = false; !found; sleep_ms(1000)) {
            std::error_code ec;
            fs::file_time_type best{};
            for (fs::recursive_directory_iterator it(root, ec), end; !ec && it != end; it.increment(ec)) {
                const fs::path p = it->path();
                if (p.filename() != "armynet_state.txt" || p.parent_path().filename().string().rfind("armynet-t", 0) != 0)
                    continue;
                const auto t = fs::last_write_time(p, ec);
                if (ec || t < t0 || !fs::exists(p.parent_path() / "armynet_static.txt")) continue;
                if (!found || t > best) best = t, d = p.parent_path(), found = true;
            }
            if (found) break;
        }
        std::printf("bridge folder %s\n", d.string().c_str());
    }
    // one writer per seat: the first server to hold the folder's lock keeps the seat for the game; the OS drops the
    // lock (and the file) when this process ends, however it ends
    const fs::path lock_p = d / "serve.lock";
    SeatLock lock;
    if (!lock.take(lock_p, std::to_string(self_pid()) + " armynet\n")) {
        std::printf("seat %s is already served by another model server; this one exits (set the bot's army option to "
                    "own server to use your own)\n", d.filename().string().c_str());
        return 4;
    }
    ParentWatch parent;
    if (has("--parent") && !parent.open(std::atol(opt("--parent", "0").c_str()))) {
        std::printf("parent process %s is gone: exiting\n", opt("--parent", "").c_str());
        return 3;
    }
    auto parent_gone = [&]() { return parent.gone(); };
    while (!fs::exists(d / "armynet_static.txt")) {
        if (parent_gone()) return std::printf("parent process ended before the game began: exiting\n"), 3;
        sleep_ms(1000);
    }
    sleep_ms(1000);
    Server sv;
    std::string err;
    fs::path model_dir = opt("--model", "");
    if (has("--models")) {
        std::string size_name;
        if (!pick_model(opt("--models", ""), opt("--size", ""), model_dir, size_name, err)) {
            std::printf("refusing to start, the seat plays the rules army: %s\n", err.c_str());
            return 2;
        }
        std::printf("model %s from %s\n", size_name.c_str(), model_dir.string().c_str());
    }
    if (!so.stand.empty()) std::printf("%s\n", pick_stand(so, model_dir).c_str());
    if (!sv.init((d / "armynet_static.txt").string(), model_dir.string(), so, err)) {
        std::printf("refusing to start, the seat plays the rules army: %s\n", err.c_str());
        return 2;
    }
    std::printf("device onnx cpu x%d (native)\nmember head: %s\n", so.threads,
                sv.has_member ? "picks the click's members" : "absent, a click takes every member");
    std::printf("map (%d, %d), holders %zu, %zu unit types, fbias %.2f rally %d arc %d cluster-fight %d force-idle %d "
                "absent %d keep %zu commit %.1f s%s%s%s%s%s\n",
                sv.s.mapx, sv.s.mapz, sv.s.holders.size(), sv.s.defs.size(), so.fbias, so.rally, so.arc,
                so.cluster_fight, so.force_idle, so.absent, so.keep.size(), so.commit_s, so.commit_fixed ? " fixed" : "", so.idle_fix ? " idle-fix" : "", so.shape_keep ? " shape-keep" : "", so.commit_arrive ? " arrive" : "", so.commit_filter ? " filter" : "");
    std::printf("unit stats for %d of %zu unit types from the live definitions; air armor index %d (%s)\n", sv.s.known,
                sv.s.defs.size(), sv.table.air_armor, sv.table.armor_note.c_str());
    if (sv.s.holders.empty()) {
        std::printf("no holder seat in the game\n");
        return 2;
    }
    OwnRng rng(static_cast<uint64_t>(std::atoll(opt("--seed", "1").c_str())));
    const fs::path state_p = d / "armynet_state.txt", tmp = d / "armynet_orders.tmp", out_p = d / "armynet_orders.txt";
    if (const char* ol = std::getenv("ARMYNET_ORDER_LOG"); ol && std::strcmp(ol, "1") == 0)
        sv.reasons = std::fopen((d / "order-reasons.txt").string().c_str(), "w");
    int64_t last = -1, minute = -1, n = 0, lines = 0, retries = 0;
    long long max_over = 0;
    double sum_native = 0, max_native = 0, sum_model = 0, max_model = 0, sum_push = 0, sum_units = 0, sum_ex = 0;
    std::string text, orders;
    fine_timer();
    fs::file_time_type seen{};
    auto checked = clk::now();
    const bool air_ask = has("--air-ask");
    AirAsk aa;
    while (true) {
        if (air_ask) air_answer(d, aa);
        if (clk::now() - checked > std::chrono::milliseconds(250)) {
            checked = clk::now();
            if (parent_gone()) {
                std::printf("the game's engine process ended: exiting\n");
                return 3;
            }
            if (last >= 0 && age_s(state_p) > STATE_STILL_S) {
                std::printf("state file still for %d s: the game ended or is paused; exiting (the bot starts a new "
                            "helper when it needs one)\n", STATE_STILL_S);
                return 3;
            }
        }
        std::error_code ec;
        const auto mt = fs::last_write_time(state_p, ec);
        if (ec || mt == seen) {
            sleep_ms(1);
            continue;
        }
        State st;
        if (!slurp(state_p, text) || !parse_state(text.data(), text.size(), st, so.enemy_hits)) {
            sleep_ms(1);
            continue;
        }
        seen = mt;
        if (last >= 0 && st.frame + 900 < last) {
            std::printf("new game (frame %lld after %lld): exiting for a restart\n", (long long)st.frame, (long long)last);
            return 3;
        }
        if (st.frame <= last) {
            sleep_ms(1);
            continue;
        }
        last = st.frame;
        if (!sv.decide(st, rng, orders, err)) {
            std::printf("frame %lld: %s\n", (long long)st.frame, err.c_str());
            err.clear();
            continue;
        }
        {
            std::ofstream f(tmp, std::ios::binary | std::ios::trunc);
            f << orders;
        }
        for (int i = 0; i < 500; i++, retries++) {
            std::error_code ec;
            fs::rename(tmp, out_p, ec);
            if (!ec) break;
            sleep_ms(1);
        }
        n++;
        for (char c : orders) lines += c == '\n';
        lines -= sv.over_n > 0;   // the C line is not an order
        max_over = std::max(max_over, sv.over_n);
        sum_native += sv.ms_native, sum_model += sv.ms_model;
        sum_push += sv.ms_push, sum_units += sv.ms_units, sum_ex += sv.ms_example;
        max_native = std::max(max_native, sv.ms_native), max_model = std::max(max_model, sv.ms_model);
        if (st.frame / 1800 != minute) {
            if (minute >= 0)
                std::printf("minute %lld: %lld decisions, native %.2f ms mean (max %.2f), model %.2f ms mean (max %.2f), "
                            "order lines %lld, orders rename retries %lld; native parts history %.2f rows %.2f "
                            "examples %.2f\n",
                            (long long)minute, (long long)n, sum_native / n, max_native, sum_model / n, max_model,
                            (long long)(lines - 2 * n), (long long)retries, sum_push / n, sum_units / n, sum_ex / n);
            if (minute >= 0 && so.commit_s > 0)
                std::printf("minute %lld commit: %lld unit-decisions held so far, %lld orders dropped; in contact: %lld "
                            "sent, %lld dropped, %lld waits %.2f s mean\n", (long long)minute,
                            (long long)sv.commit_held, (long long)sv.commit_dropped, (long long)sv.contact_sent,
                            (long long)sv.contact_dropped, (long long)sv.contact_waits,
                            sv.contact_waits > 0 ? sv.contact_wait_frames / 30.0 / sv.contact_waits : 0.0);
            if (minute >= 0 && !so.stand.empty())
                std::printf("minute %lld stand: free none %lld keep %lld adjust %lld new %lld | contact none %lld keep "
                            "%lld adjust %lld new %lld | adjust without a target %lld, forced over none/keep %lld (read as adjust %lld), idle forces given an order %lld\n",
                            (long long)minute, (long long)sv.stand_n[0][0], (long long)sv.stand_n[0][1],
                            (long long)sv.stand_n[0][2], (long long)sv.stand_n[0][3], (long long)sv.stand_n[1][0],
                            (long long)sv.stand_n[1][1], (long long)sv.stand_n[1][2], (long long)sv.stand_n[1][3],
                            (long long)sv.stand_nostand, (long long)sv.stand_forced, (long long)sv.stand_forced_adjust,
                            (long long)sv.stand_unidled);
            if (minute >= 0 && so.range_stop)
                std::printf("minute %lld range-stop: units %lld clear %lld short %lld outranged %lld inside %lld cut %.0f "
                            "orders %lld split %lld split-in %lld owned %lld took %lld sent %lld released %lld stay-slow %lld "
                            "into %lld\n", (long long)minute,
                            (long long)sv.rs_units,
                            (long long)sv.rs_clear, (long long)sv.rs_short, (long long)sv.rs_outranged,
                            (long long)sv.rs_inside, sv.rs_cut, (long long)sv.rs_orders, (long long)sv.rs_split,
                            (long long)sv.rs_split_in, (long long)sv.rs_owned, (long long)sv.rs_took,
                            (long long)sv.rs_sent, (long long)sv.rs_released, (long long)sv.rs_stay_slow,
                            (long long)sv.rs_into);
            if (minute >= 0 && so.hybrid)
                std::printf("minute %lld hybrid: %lld unit-steps released to the AI's fight logic, %lld release lines\n",
                            (long long)minute, (long long)sv.hyb_steps, (long long)sv.hyb_lines);
            if (minute >= 0 && air_ask)
                std::printf("minute %lld air-ask: %lld asks answered so far, %lld candidates, last %lld (rule's numbers "
                            "returned)\n", (long long)minute, (long long)aa.asks, (long long)aa.cands,
                            (long long)aa.last_dec);
            if (minute >= 0 && max_over > 0)
                std::printf("minute %lld cap: up to %lld own units past the %d-token cap, handed to the rules army\n",
                            (long long)minute, max_over, MAX_TOKENS);
            max_over = 0;
            minute = st.frame / 1800;
            n = lines = retries = 0, sum_native = max_native = sum_model = max_model = 0;
            sum_push = sum_units = sum_ex = 0;
        }
        std::fflush(stdout);
        if (sv.reasons) std::fflush(sv.reasons);
    }
}
