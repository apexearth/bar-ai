// What one player could see just before an order, as the network reads it: a port of tools/examples.py (Game.__init__,
// snapshot, enemies, example without its targets, cmd_bucket, glob), checked against it by tools/native_parity.py.
// Every number here must match the Python; change both or neither.
#pragma once
#include <cstdint>
#include <array>
#include <functional>
#include <map>
#include <utility>
#include <unordered_map>
#include <vector>

#include "view.h"

namespace bl {

constexpr int FPS = 30;
constexpr int CELL = 512;  // map cells for "where": 512 elmos, then 8x8 of 64, then 4x4 of 16

// Kinds of token, in examples.KINDS order, and how many of each the nearest to the start position are kept.
enum Kind { K_OWN, K_ALLY, K_ENEMY, K_ENEMY_MEM, K_FEATURE, K_SPOT, K_CELL, K_HISTORY, K_QUEUE, NKIND };
constexpr const char* KIND_NAMES[NKIND] = {"own", "ally", "enemy", "enemy_mem", "feature", "spot", "cell", "history",
                                           "queue"};
// examples.CAP; 12-21 evening sized for big team games, the cheapest left out past a cap (docs/next-model.md)
constexpr int CAP[NKIND] = {2000, 10000, 10000, 5000, 4000, 1000, 1024, 24, 2048};
constexpr int HISTORY_ROWS = 2048;   // examples.HISTORY_ROWS: the history's gestures are found in this many last rows
constexpr int MAX_OPT = 96;

// The recorder's D line, game_view's stat_names: View::stats columns.
constexpr const char* STAT_NAMES[RAW] = {
    "metal", "energy", "buildtime", "health", "speed", "buildpower", "build_range", "range", "ground_dps", "aa_dps",
    "sight", "radar", "sonar", "jam", "metal_make", "metal_extract", "energy_make", "energy_upkeep", "wind", "tidal",
    "convert_e", "convert_eff", "metal_store", "energy_store", "foot_x", "foot_z", "factory", "fly", "min_water",
    "max_water", "max_slope", "cloak", "stealth",
    // v5 (12-21, docs/unit-stats.md)
    "aa_range", "sea_dps", "sub_dps", "water_range", "emp_dps", "manual_dps", "manual_range", "fire_energy", "aoe",
    "stock_time", "stock_metal", "stock_energy", "stock_damage", "stock_range", "intercept_range", "shield_radius",
    "shield_power", "armored", "death_damage", "death_aoe", "transport_cap", "transport_size", "need_geo", "resurrect",
    "cloak_cost", "cloak_cost_moving", "hover", "ship", "sub",
    // v6 (12-21 night): the game's commander flag
    "commander"};
constexpr int STAT_COMMANDER = 62, STAT_RESURRECT = 56, STAT_ENERGY_MAKE = 16, STAT_ENERGY_UPKEEP = 17, STAT_WIND = 18, STAT_TIDAL = 19, STAT_CONVERT_E = 20;
constexpr int STAT_FOOT_Z = 25, STAT_FACTORY = 26, STAT_FLY = 27;
constexpr float FACE_DIR[4][2] = {{0, 1}, {1, 0}, {0, -1}, {-1, 0}};   // examples.FACE_DIR
constexpr int64_t QSTEP = 64;       // examples.QSTEP
constexpr int STAT_HEALTH = 3, STAT_RANGE = 7, STAT_GROUND_DPS = 8, STAT_AA_DPS = 9, STAT_AA_RANGE = 33;
constexpr int STAT_SPEED = 4, STAT_BUILDPOWER = 5, STAT_SIGHT = 10, STAT_BUILDTIME = 2, STAT_RADAR = 11;
constexpr double GONE_SIGHT = 0.6;   // examples.GONE_SIGHT: a remembered building is gone when a unit had it this close
// examples.STAT_SCALE: a stat times this before slog (an extractor's and a converter's small fractions)
constexpr int STAT_METAL_EXTRACT = 15, STAT_CONVERT_EFF = 21;
inline float stat_scale(int j) { return j == STAT_METAL_EXTRACT ? 1000.0f : j == STAT_CONVERT_EFF ? 100.0f : 1.0f; }
// frames a unit's last row counts as seen now: mobile units are sampled every 10 frames, buildings every 300
constexpr int SEEN_MOBILE = 30, SEEN_STATIC = 330;
// a queue token's tuid: -(QTOK + builder uid * 16 + its place in the queue)
constexpr int64_t QTOK = 1000000;

constexpr int NSTAT = 3 * RAW;  // a unit type: its own stats, then the mean and the max over what it can build
constexpr float POS_MAX = 1e5f;  // examples.POS_MAX: a position at or past this is on no map (a resurrect's target, 2^30)

// Token columns: kind one-hot, stats, position (x, z, x and z from the start), hp (health, build, vx, vz),
// age, command bucket one-hot, target (x, z from the start), extra, in sight / not.
constexpr int O_STAT = NKIND;
constexpr int O_POS = O_STAT + NSTAT;
constexpr int O_HP = O_POS + 4;
constexpr int O_AGE = O_HP + 4;
constexpr int O_CMD = O_AGE + 1;
constexpr int O_TX = O_CMD + 8;
constexpr int O_EXTRA = O_TX + 2;
constexpr int O_INS = O_EXTRA + 4;
constexpr int O_FLY = O_INS + 2;   // an own unit flies when idle (12-21 night)
constexpr int O_IDLE = O_FLY + 1;  // an own unit: slog(seconds since its last order) / 5, slog(seconds idle) / 5 (12-22)
// 12-22 night (examples.NEW): moved in 10 and 30 s, facing x z, climb from the start, way out of a factory, builders sharing it
constexpr int O_NEW = O_IDLE + 2;
// then an own unit's queue length, where the queue ends (x, z), whether it was in the last order
// then danger (12-23): fire on an own unit now, within 5 s, nearness of death, cost of its trip; a cell's fire
constexpr int O_DANGER = O_NEW + 11;
constexpr int O_WORKS = O_DANGER + 5;     // examples.Game.works: how far the unit a lab is making has got
constexpr int O_HIT = O_WORKS + 1;        // examples.Game.hurt: health lost in 1 and 5 s, nearness of death at that rate
constexpr int O_QUEUE = O_HIT + 3;        // examples.Game.queue_facts, 20-23: repeat, types queued, way through it, told lately
constexpr int O_CLOSE = O_QUEUE + 4;      // examples.Game.close: nearness of the closest other building, how many touch it
constexpr int REACH_N = 8, REACH_R = 8;     // examples.Game.glance
constexpr int O_GLANCE = O_CLOSE + 2;     // group it is in, share of the ground there each group stands on, armies here (3), enemies in reach (3)
constexpr int O_SENSE = O_GLANCE + 2 * REACH_N + 6;      // examples.Game.senses: on wait, minutes of queue, radar and sight there
// then nearness of the enemy's start box, how long ago that ground was seen, enemies near (blips too), nearness of death by what could reach it, health
// then nearness of the closest own finished lab, and the same from where a builder's queue ends (12-24)
constexpr int F = O_SENSE + 11;
static_assert(F == 285, "token width must match tools/examples.py F");   // 133 before stats v5, 220 before v6, 223 before flies, 224 before idle, 283 before labs near
constexpr int AIM_K = 64, AIM_HOLD = 120, AIM_AT = 25 + 30 + 63 + 15 + 68;   // examples.AIM_K, AIM_HOLD (seconds); the aim's place in the scene, filled by Brain
constexpr int AIR_AT = AIM_AT + AIM_K + 2;      // examples.Game.air
constexpr int NGLOB = AIR_AT + 5;  // clock, 10 economy, wind min max, tidal, size x z, start x z, skill, allies, enemies,
                           // own commanders / 2, side's commanders / 8, 1 / side's commanders (12-21 night)

// examples.ORDER_KINDS: 0 a build at a place, 1 a build in a lab, then these engine commands, then 17 other.
constexpr int ORDER_KIND_CMDS[] = {10, 2, 40, 25, 1, 90, 50, 45, 0, 5, 15, 16, 20, 115, 145,
                                       1000090, 1000125, 1000040, 1000020, 1034923, 34923, 125, 13923, 105};   // 1000000 + c: on a circle
constexpr int NORDER_CMDS = 24;
constexpr int NORDER_KIND = 2 + NORDER_CMDS + 1;
constexpr int MODE_BITS = 1 | 2 | 4;  // shift, ctrl, alt

inline int order_kind(int cmd, int nparams) {
    if (cmd < 0) return nparams >= 3 ? 0 : 1;
    if (nparams >= 4)
        for (int i = 0; i < NORDER_CMDS; i++)
            if (ORDER_KIND_CMDS[i] == 1000000 + cmd) return 2 + i;
    if (cmd == 105 && nparams < 3) return NORDER_KIND - 1;
    if (cmd == 20 && nparams == 3) return order_kind(20, 4);      // at the ground
    for (int i = 0; i < NORDER_CMDS; i++)
        if (ORDER_KIND_CMDS[i] == cmd) return 2 + i;
    return NORDER_KIND - 1;
}

// examples.Game.cmd_bucket: a unit's current command in 8 groups (examples.CMD_BUCKET): 0 none, 1 build, 7 other.
inline int cmd_bucket(float c) {
    int64_t i = (int64_t)c;  // numpy astype(int64): toward zero
    if (i < -1) return 1;
    if (i >= 199) return 7;
    switch (i) {
        case -1: return 0;
        case 10: return 2;
        case 40: case 25: return 3;
        case 90: return 4;
        case 20: return 5;
        case 15: case 16: return 6;
        default: return 7;
    }
}

struct Tokens {
    int T = 0;
    std::vector<float> tok;     // [T][F]
    std::vector<int64_t> tuid;  // [T] unit id, max_units + feature id, -10 - cell, a queue item (QTOK), or -1
    std::vector<float> glob;    // [NGLOB]
    int count[NKIND] = {};      // tokens of each kind, in kind order
    // per queue token, the item as the View's qitems row has it (cmd, x, z, target uid), by tuid
    std::vector<std::pair<int64_t, std::vector<float>>> qitem;
};

class Tokenizer {
  public:
    // Unit-type stats, build options and map cells: once per game (they do not change). Rows added to the View
    // later are picked up by build().
    void init(const View& v);
    // Indexes the rows appended to the View since the last call (build does it too). Rows are only ever appended,
    // in frame order; features may change in place (gone frame). A View that shrank is indexed again from row 0.
    void update(const View& v);
    // examples.Game.example(team, frame, group, nprev)'s inputs (tok, tuid, glob) on the View as it is now.
    // nprev: how many of the team's orders came before this moment (its history is the last 24 of them).
    void build(const View& v, int team, int frame, int nprev, Tokens& out);
    bool hide_history = false;      // no history tokens and no mark of who was last ordered (opening_net.Stream.HIDE)
    Tokens build(const View& v, int team, int frame, int nprev) {
        Tokens t;
        build(v, team, frame, nprev, t);
        return t;
    }
    // own_coms, side_coms: commanders alive, the team's and its side's (build counts them in its snapshot)
    std::vector<float> glob(const View& v, int team, int frame, int own_coms = 0, int side_coms = 0);
    // examples.Game.owned: what the side owns, lacks and overflows, from g[25]; done: is this own unit row finished
    void owned(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const;
    struct Planned { int64_t tuid; int def; float x, z; int face; };
    void close(const View& v, int team, const std::vector<Planned>& planned, Tokens& out) const;
    void doing(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const;
    // examples.Game.story: what it finished, lost, earned in the last spans, from g[133]
    void story(const View& v, int team, int f, float* g) const;
    // examples.Game.record: how the side has been doing, from g[55]
    void record(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const;
    // the type a unit of type def shows as to an enemy (View::looks: a decoy as what it imitates)
    static int looks(const View& v, int def) {
        return def >= 0 && def < (int)v.looks.size() ? v.looks[def] : def;
    }
    std::vector<int> options(int builder_def) const;         // what it can build, the first MAX_OPT
    std::vector<float> option_stats(int builder_def) const;  // [options][NSTAT]
    const float* stat(int def) const;                        // [NSTAT], or null for an unknown type
    int ncells() const { return (int)cells_.size() / 5; }

  private:
    void reset_rows();
    int ally_of(int team) const { return team >= 0 && team < (int)ally_.size() ? ally_[team] : -1; }
    void stamp_grow(int uid);
    // The `cap` nearest of n points to (sx, sz), ties in index order: examples' stable argsort.
    void nearest(int n, const float* xs, const float* zs, float sx, float sz, int cap, std::vector<int>& order);
    float* rows(Tokens& out, Kind k, int n);  // n new zeroed rows of kind k

    int ndef_ = 0;
    std::vector<float> stat_;          // [def][NSTAT]
    std::vector<char> is_builder_;     // [def]
    std::vector<char> takes_orders_;   // [def]: moves or builds (own and ally tokens keep these first)
    std::vector<char> first_;          // per candidate: kept before the rest
    std::vector<float> cost_;          // per candidate: past the cap the cheapest are left out
    std::vector<int> seen_for_;        // [def] SEEN_MOBILE or SEEN_STATIC
    std::vector<std::vector<int>> opts_;  // [def] -> built defs in file order
    // examples.climbs: per height square, the steepest step on the easiest way there from (sx, sz); kept per start
    const std::vector<float>& climb_to(float sx, float sz);
    std::vector<double> heights_;
    int hx_ = 0, hz_ = 0, hstep_ = 64;
    std::vector<std::pair<std::pair<float, float>, std::vector<float>>> climb_;
    std::vector<char> goes_out_;       // [def]: a factory that makes something that does not fly
    std::vector<float> cells_;         // [cell][x, z, mean, min, max height]
    int ncx_ = 0;
    std::vector<int> ally_;            // [team] -> ally team (-1 if none)
    std::vector<int> allies_;
    int max_units_ = 32000;

    // indexes over rows appended to the View, extended by update()
    int64_t n_units_ = 0, n_dead_ = 0, n_queues_ = 0, n_econ_ = 0, n_orders_ = 0, n_fin_ = 0;
    std::unordered_map<int, std::vector<int64_t>> fins_;     // uid -> frames it was finished at
    std::vector<std::pair<float, float>> start_;  // [team] frame-0 position
    std::vector<char> has_start_;
    std::vector<std::vector<int>> eview_;     // [ally index] rows of other ally teams' units it saw or had on radar
    std::vector<std::vector<int>> estatic_;   // [ally index] of those, the buildings' rows: remembered past five minutes
    struct Gone {                             // examples.gone_ticks for one ally team, done up to tick `next` - 300
        int64_t next = 300;
        size_t p = 0;                         // rows of estatic_ taken in
        std::vector<int64_t> last_fr;         // [uid] its latest row's frame, -1 none
        std::vector<double> lx, lz;
        std::vector<char> done;               // gone since that row
        std::vector<int> active;              // uids with a row
        std::vector<std::vector<int64_t>> ticks;   // [uid] its gone ticks, ascending
    };
    std::vector<Gone> gone_;
    std::vector<std::vector<int>> saw_;       // [ally index] per square of 128 the last tick it was in sight / 300, -1 never (examples.Game.saw)
    std::vector<std::array<double, 3>> near_foes_;   // every enemy in view, on radar or remembered: x, z, seconds since
    struct Air {                              // examples.Game.air for one ally team: aircraft of others it had in sight
        std::vector<double> when;             // frames of every such row
        std::vector<std::array<double, 2>> first;      // per aircraft the frame it was first in sight, and the value of all up to it
        std::vector<char> known;              // [uid]
    };
    std::vector<Air> air_;
    void air(const View& v, int team, int f, const std::function<bool(const float*)>& done, float* g) const;
    void gone_upto(const View& v, int ai, int64_t f);
    bool uncovered(int ai, int uid, int64_t since, int64_t f) const;   // no gone tick in (since, f]
    std::vector<std::vector<int64_t>> deaths_;  // [uid] its death frames, sorted (the game reuses ids)
    bool died_between(int uid, int64_t lo, int64_t hi) const;  // a death of uid at a frame in [lo, hi]
    int64_t last_death_before(int uid, int64_t f) const;       // its latest death frame < f, or -1
    std::vector<std::vector<int>> qidx_;      // [uid] queue rows
    std::vector<std::vector<int>> econ_by_team_, orders_by_team_;

    // scratch
    std::vector<uint32_t> stamp_, stamp2_;
    uint32_t cur_ = 0;
    std::vector<int> snap_, sel_, order_, tmp_;
    struct Gun { double x, z, ground, reach, aa, aa_reach, speed; };
    struct Foe { int row, def; double age; };
    std::vector<Foe> foes_;            // enemies seen or remembered whose type is known: def as it shows
    struct Event { double frame, value, still, con, fac, mex; int sort; };                 // examples.Game.fights
    std::vector<std::vector<Event>> lost_, killed_;                    // [team]
    std::vector<std::pair<int, int>> last_row_;                        // [uid] its latest units row and the one before, -1
    std::vector<std::vector<std::array<double, 10>>> money_;           // [team] examples.Game.money: sums up to each econ row
    void take_death(const View& v, const float* d);
    struct Built { double frame, value; int sort; };
    std::vector<std::vector<Built>> built_;                            // [team] examples.Game.past: what it finished
    std::vector<char> is_up_;                                          // [uid] finished in this life
    std::vector<std::vector<std::array<double, 3>>> com_at_;           // [team] frame, x, z of every row of a commander
    int sort_of(const View& v, int d) const;
    std::unordered_map<int, std::array<float, 23>> present_;           // [uid] examples.Game.present: own moving units' rows with what they were ordered since
    const float* as_told(const float* r) const { const auto it = present_.find((int)r[1]); return it == present_.end() ? r : it->second.data(); }
    struct Dealt { double frame, took, gave; };
    std::vector<std::vector<Dealt>> dealt_;                            // [team] examples.Game.dealt, running sums
    std::vector<int> hit_by_;                                          // per hit: the attacker's team, -1
    int64_t n_hits_ = 0;
    std::unordered_map<int, std::vector<int64_t>> hits_on_;            // this look's hits, by victim
    int team_before(const View& v, int uid, double frame) const;       // the team of a unit's last row before a frame
    void take_hit(const View& v, const float* h);
    void hurt(const View& v, const float* r, double health, int def, int f, int by, float* t) const;
    std::vector<Gun> guns_;            // enemies that can shoot, seen or remembered
    void danger(const View& v, int team, Tokens& out);
    // where units can get to (tools/ground.py)
    typedef std::array<float, 3> Limit;
    typedef std::pair<Limit, int> Area;                                // limits, the first square of the connected ground
    std::map<Limit, std::vector<int>> areas_;                          // per square its area's first square, -1 closed
    struct Share { std::vector<float> around, cell; };
    std::map<Area, Share> share_;
    const std::vector<int>& areas(const View& v, const Limit& l);
    const Share& share(const View& v, const Area& a);
    void glance(const View& v, int team, int f, Tokens& out);
    void senses(const View& v, int team, int f, int64_t fs, Tokens& out);
    std::vector<float> xs_, zs_, fx_;
};

}  // namespace bl
