// The army model's helper, native: the state the AI writes, the model's inputs, as tools/armynet/serve.py and data.py
// build them (todo/army-model-native-helper.md). No engine types; the helper links it now, the DLL could later.
#pragma once
#include <array>
#include <cstdint>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <deque>
#include <vector>

namespace armynet {

constexpr int G = 64, CH = 31, STAT_F = 35, TOKEN_BASE = 48, TOKEN_F = TOKEN_BASE + STAT_F, E_TOKEN_F = STAT_F + 18;
constexpr int SCAL = 10, MAX_TOKENS = 160, MAX_ETOKENS = 160, NCOL = 14, STEP = 10;
// the helper's first serve.log line; install_gate requires it in both binaries and in every game's log. 2 = rc12: the
// orders file's "C <id> ..." line names own units past MAX_TOKENS
constexpr const char* PROTOCOL_LINE = "armynet helper protocol 2 (C line: units past the token cap)";
constexpr int64_t MEMORY_F = 300 * 30, RECENT_F = 20 * 30;
constexpr double QUIET_F = 120.0 * 30, REACH_S = 60.0;
constexpr float ABSENT_SIGHT = 0.7f;

struct Row {
    float v[NCOL];
};
using Rows = std::vector<Row>;
struct Hit {
    float v[4];  // frame, attacker or -1, victim, damage
};

// (l) serve.track_losses: our side's finished unit that left the state list, where it was last seen
struct Loss {
    double f, ally, x, z, metal;
};

struct UnitTable {
    std::unordered_map<std::string, std::vector<double>> rows;  // eco_match, d_line x9, movement x5, income, stats
    std::vector<double> unknown;
    int air_armor = 0;
    std::string armor_note;
    bool from_static(const std::string& path, std::string& err);  // the live C/E/W lines (livedefs.cpp)
    const std::vector<double>& get(const std::string& name) const;
    bool has(const std::string& name) const { return rows.count(name) > 0; }
};

struct Static {
    std::vector<std::array<float, 18>> defs;  // serve.py's defs rows: id, class, d_line x9, eco, movement x5, income
    std::vector<std::string> names;
    std::vector<std::array<float, 4>> teams;  // team, ally, is AI, skill
    std::vector<int> allies;
    std::vector<std::array<float, 2>> spots;
    std::vector<std::pair<int, int>> holders;
    int mapx = 0, mapz = 0, hy = 0, hx = 0;
    std::vector<float> heights;
    std::vector<double> stat_rows;  // per defs row, STAT_F
    int known = 0;                  // D lines whose type the unit table holds
    bool has_keep = false;          // a K line: the bridge's own list of mobile types it never hands to the model
    std::vector<int64_t> keep_defs;
    std::vector<int64_t> extra_keep;
    std::vector<int64_t> air_defs;  // a Y line: the aircraft that are the model's while air is (chat switch)  // an X line (armynet_air_rules: aircraft), kept on top of K or --keep
};
bool read_static(const std::string& path, const UnitTable& table, Static& s, std::string& err);

struct State {
    int64_t frame = -1;
    Rows units;
    std::vector<Hit> hits;
    std::unordered_set<int> zone_off;
    std::unordered_set<int> air_model;  // J <team> 1: that seat flies its aircraft through the model
    bool has_air = false;               // any J line (a bridge with the chat air switch)  // Z <team> 0: the seat was switched to the per-unit model by chat
};
// false while the file is incomplete (no F first line or no E last line)
bool parse_state(const char* text, size_t len, State& st, bool enemy_hits = false);  // enemy_hits: Y lines (hits on enemies in sight) join st.hits

struct Tables {
    int nd = 0;
    std::vector<int64_t> cls;
    std::vector<float> metal, hp, speed, range, g, a, sight, radar, income;
    std::vector<uint8_t> eco;
    std::vector<std::array<float, 5>> move;
    std::vector<float> stat;  // nd x STAT_F
    std::vector<float> height;  // 3 x G x G
    std::vector<int64_t> static_defs;  // sorted
    std::vector<int64_t> lut;           // absence_ctx: team -> alliance
    std::vector<uint8_t> a_static;
    std::vector<float> a_sight;
    std::unordered_map<int, int> ally_of;
    std::unordered_map<int, float> skill;
};
void build_tables(const Static& s, Tables& t);

struct AbsKey {
    int32_t k;
    int64_t uid, x, z;
    bool operator==(const AbsKey& o) const { return k == o.k && uid == o.uid && x == o.x && z == o.z; }
};
struct AbsHash {
    size_t operator()(const AbsKey& a) const {
        uint64_t h = static_cast<uint64_t>(a.uid) * 0x9E3779B97F4A7C15ull;
        h ^= static_cast<uint64_t>(a.x) + 0x632BE59BD9B4E019ull + (h << 6) + (h >> 2);
        h ^= static_cast<uint64_t>(a.z) * 0xC2B2AE3D27D4EB4Full + static_cast<uint64_t>(a.k);
        return static_cast<size_t>(h);
    }
};
using AbsMarks = std::unordered_map<AbsKey, std::vector<int64_t>, AbsHash>;
using AbsLatest = std::unordered_map<AbsKey, int64_t, AbsHash>;
using Known = std::vector<std::vector<std::array<int64_t, 3>>>;  // per side index: (uid, x, z) remembered buildings

// data.absence_marks
AbsMarks absence_marks(const std::vector<int64_t>& frames, const std::vector<int64_t>& uid, const std::vector<float>& x,
                       const std::vector<float>& z, const std::vector<int64_t>& bits,
                       const std::vector<int64_t>& row_ally, const std::vector<uint8_t>& row_static,
                       const std::vector<float>& row_sight, const std::vector<int>& allies, const Known* known,
                       int64_t own_step = 30);  // own sight counts at frames % own_step == 0 (300: building frames only, M48)

// serve.py's history: recent states kept RECENT_S, older rows folded into the memory store (data.fold_history)
struct History {
    struct Key {
        int8_t type;  // 0 (k, uid) last row seen, 1 ("seen", k, uid) first row in sight
        int32_t k;
        int64_t uid;
        bool operator==(const Key& o) const { return type == o.type && k == o.k && uid == o.uid; }
    };
    struct KeyHash {
        size_t operator()(const Key& a) const {
            return std::hash<int64_t>()(a.uid * 8 + a.k * 2 + a.type);
        }
    };
    std::vector<Rows> chunks;
    std::vector<std::vector<Hit>> hit_log;
    std::vector<std::pair<Key, Row>> store;  // insertion order, as a Python dict keeps it
    std::unordered_map<Key, size_t, KeyHash> where;
    AbsLatest absent;
    int64_t absent_step = 30;
    void push(const State& st, const Tables& t, int n_allies, const std::vector<int>& allies, bool absent_on);
    Rows units(int64_t frame, const Tables& t) const;
    std::vector<Hit> hits() const;

  private:
    void fold(const Rows& old, const Tables& t, int n_allies, const std::vector<int>& allies, bool absent_on);
    void put(const Key& k, const Row& r, bool only_new);
};

struct Order {  // the model's past orders in the decisions layout serve keeps (order_log): frame .. task in column 10
    double v[11];
};
// each unit's latest past order (frame, task), as of the last decision: what the inputs read of order_log
using PastLast = std::unordered_map<int64_t, std::pair<double, int64_t>>;
struct TaskStart {
    double v[5];  // task id, team, frame, x, z
};

struct Inputs {
    int n = 0, ne = 0, ch = CH;  // ch: grid planes, CH + the switches' extra planes (Builder::channels)
    std::vector<float> grid, scal, tok, etok;
    std::vector<int64_t> uid, force, task;
    std::vector<float> ux, uz;
    std::vector<uint8_t> contact;  // data._contact: an enemy army unit in sight within 600
    std::vector<int64_t> over;     // own focus units past MAX_TOKENS: no token, so no order (the bridge releases them)
    // --range-stop: known enemy armed ground units and commanders seen within 60 s, and remembered buildings with a ground
    // weapon (x, z, range)
    std::vector<double> thr_x, thr_z, thr_r, thr_v;  // thr_v: speed, 0 for a building
};

struct Builder {
    const Static* s = nullptr;
    const Tables* t = nullptr;
    bool absent_on = true;
    // the next model's planes after the 31 (data.py, DEFCOV and ECO off): BAL 3 (balance.planes_local), COMMIT 1,
    // LOSSMEM 2 (60 s, 300 s), in that order
    bool bal = false, commit = false, lossmem = false;
    const std::deque<Loss>* losses = nullptr;
    int channels() const { return CH + 3 * bal + commit + 2 * lossmem; }
    // the reach rows are a pure function of their key; Python rebuilds them every decision, this keeps them
    std::unordered_map<int64_t, std::vector<double>> reach_rows;
    void example(const Rows& units_in, const std::vector<Hit>& hits, const AbsLatest& absent_prior,
                 const PastLast& past, const std::vector<TaskStart>& starts, int team, int64_t f, Inputs& out);
};

}  // namespace armynet
