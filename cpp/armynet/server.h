// serve.py's decision with G2's flags (--forces --learned --rally --arc --fbias F --cluster-fight --force-idle --absent):
// the inputs, the main and force graphs, each force's click, place, shape and offset, the rally, the orders file,
// and the task tracker that feeds the next decision's inputs.
#pragma once
#include <cstdio>
#include <list>
#include <map>
#include <set>
#include <string>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "armynet.h"
#include "model.h"
#include "zones.h"

namespace armynet {

// the random draws serve makes, in its order. A tape replays serve's own draws (the parity test); in play the helper
// draws from its own generator and skips the draws serve makes but never uses with these flags
struct Rng {
    virtual ~Rng() = default;
    virtual double random() = 0;
    virtual void random_n(int64_t n, std::vector<double>& out) = 0;
    virtual void unused_random(int64_t n) = 0;
    virtual void unused_integers(int64_t n) = 0;
    virtual double normal(double mu, double sd) = 0;
    std::string error;
};

struct OwnRng : Rng {
    explicit OwnRng(uint64_t seed);
    double random() override;
    void random_n(int64_t n, std::vector<double>& out) override;
    void unused_random(int64_t) override {}
    void unused_integers(int64_t) override {}
    double normal(double mu, double sd) override;

  private:
    uint64_t s[4];
    bool have_spare = false;
    double spare = 0;
    uint64_t next();
};

struct Tracker {
    struct Task {
        int64_t team;
        std::unordered_set<int64_t> units;
    };
    std::unordered_map<int64_t, int64_t> task_of, last_order;
    std::map<int64_t, Task> tasks;  // by id, which is the order Python's dict keeps them in
    int64_t next_id = 0;
    std::vector<TaskStart> starts;
    int64_t group(int64_t frame, int64_t team, const std::vector<int64_t>& units, double x, double z);
};

// CPython's iteration order of set(items) for non-negative ints
std::vector<int64_t> pyset_order(const std::vector<int64_t>& items);

struct ServeOptions {
    bool no_idle = false;  // --no-idle: a force whose units all have no command cannot draw none or keep
    double fbias = 0.0;
    std::vector<std::string> keep;
    int threads = 1;
    bool absent = true, rally = true, arc = true, cluster_fight = true, force_idle = true;
    // --commit S: a unit the model ordered keeps that order for its travel time to the target, at most S seconds,
    // unless it was hit since, its attack target is gone, or a seen enemy is inside its range (0 = off, as serve)
    double commit_s = 0;
    bool commit_fixed = false;  // --commit-fixed: hold every order the full S seconds instead of its travel time
    bool idle_fix = false;      // --idle-fix: force-idle skips members ordered in the last second, without a hold
    bool shape_keep = false;    // --shape-keep: a re-click keeps the last shape and region while its target moved less than --commit-keep
    bool commit_arrive = false; // --commit-arrive: a hold also ends when the unit reaches its order point
    bool commit_filter = false; // --commit-filter: held units stay in the click; only their engine order is dropped
    double commit_floor = 1.0;  // --commit-floor: the shortest derived hold, s
    double commit_keep = 512;   // --commit-keep: a re-click keeps the last shape and region while its target moved less
    std::string stand;          // --stand <dir>: the standing-order head (<dir>/stand4.onnx): none / keep / adjust / new per force
    bool hybrid = false;        // --hybrid: units in contact go back to the AI's own fight logic (serve.HYBRID)
    bool bal = false, commit_plane = false, lossmem = false;  // --bal --commit-plane --lossmem: the next model's planes
    std::string zone;            // --zone <onnx>: the zone model (M3) picks each ground group's zone every 300 frames
    bool zone_air = false;   // --zone-air: the zone pass orders air groups too (stage 1, L100)
    double zone_link = 0.5;  // --zone-link: comove link threshold for --zone-joint 3
    bool zone_f16 = false;   // --zone-f16: planes and groups rounded to float16 before the model, as training stored them
    bool hp_abs = false;       // --hp-abs: health inputs absolute (share x max), for models trained on live2h
    bool enemy_hits = false;   // --enemy-hits: the bridge's Y lines (health enemies in our sight lost) feed plane 22, as trained
    bool absent_grid = false;  // --absent-grid: absence marks only on building frames (frame % 300), the M48 rule f2/r1 trained on
    std::string range_table;  // --range-table <json>: {def name: range} replacing every zone input's range (M56)
    std::string zone_audit;  // --zone-audit <file>: every model input at every zone decision, summed per plane and group feature (33 planes built)
    int zone_joint = 0;  // --zone-joint [1]: one keep/order draw per seat and decision, one target per source zone; 2: pooled over adjacent zones
    bool zone_age_seen = false;
    int64_t zone_period = 300;  // --zone-period: frames between zone decisions  // --zone-order-age seen: f12 counts every change of the unit's command
    double zone_keep_scale = 1;  // --zone-keep-scale: a test dial on the model's p(keep)
    uint64_t zone_seed = 1;      // --seed: the keep/order draw, per seat, frame and group
    bool range_stop = false;    // --range-stop (design (m)): stop short of the first known threat on the path a unit outranges
};

class Server {
  public:
    bool init(const std::string& static_path, const std::string& model_dir,
              const ServeOptions& opt, std::string& err);
    // one state, newer than the last, in; the orders file's text out
    bool decide(const State& st, Rng& rng, std::string& out, std::string& err);

    UnitTable table;
    Static s;
    Tables T;
    Net net;
    History H;
    bool has_member = true;
    // what the last decision's first holder saw and produced (the parity test reads these)
    Inputs last_inputs;
    Rows last_units;
    std::vector<Order> last_past;
    std::vector<TaskStart> last_starts;
    std::vector<Tensor> last_main, last_forces;
    std::vector<int64_t> last_fidx;
    double ms_native = 0, ms_model = 0;
    long long over_n = 0;   // own units past the token cap at the last decision (the C line)
    double ms_push = 0, ms_units = 0, ms_example = 0;   // parts of ms_native: history push+fold, history rows, examples
    bool debug = false;
    FILE* reasons = nullptr;  // ARMYNET_ORDER_LOG: per order "frame uid why force p kind shape", the orders unchanged
    FILE* consist = nullptr;  // ARMYNET_CONSIST_LOG: per clicked force with a standing target, the model's answer against it
    int64_t commit_held = 0;  // --commit: unit-decisions a commitment kept out of a click
    int64_t commit_dropped = 0;  // --commit-filter: orders to held units not sent
    // --commit, units with an enemy in their own range: orders sent, orders dropped, and the wait from the first
    // dropped order to the next one sent (frames, summed over waits)
    int64_t contact_sent = 0, contact_dropped = 0, contact_waits = 0, contact_wait_frames = 0;
    std::unordered_map<int64_t, int64_t> contact_first_drop;
    // --stand: force-steps by the head's class (none, keep, adjust, new) free / in contact; adjust without a standing
    // target read as new; forcing rules that overrode none / keep
    int64_t stand_n[2][4] = {{0, 0, 0, 0}, {0, 0, 0, 0}}, stand_nostand = 0, stand_forced = 0, stand_forced_adjust = 0;
    // --range-stop: units checked, no threat on the path, stopped short, the threat outranges them, starting inside a
    // reach; elmos cut; force orders checked, split (some stopped short, others not), split with others walking into a
    // reach that outranges them
    int64_t rs_units = 0, rs_clear = 0, rs_short = 0, rs_outranged = 0, rs_inside = 0, rs_orders = 0, rs_split = 0,
            rs_split_in = 0, rs_owned = 0, rs_took = 0, rs_sent = 0, rs_released = 0, rs_stay_slow = 0,
            rs_into = 0;
    struct RsOwn {
        int64_t last;
        double x, z;
        int64_t holder;
    };
    int64_t hyb_steps = 0, hyb_lines = 0;  // --hybrid: unit-steps released, release lines sent
    std::map<int64_t, RsOwn> rs_own;
    // --lossmem: serve.track_losses' state, alive in insertion order as a Python dict keeps it
    struct Alive {
        int64_t f0, d, t;
        double x, z;
        std::vector<std::pair<int64_t, double>> hps;
    };
    std::list<int64_t> alive_order;
    std::unordered_map<int64_t, std::pair<Alive, std::list<int64_t>::iterator>> alive;
    std::deque<Loss> loss_log;
    void track_losses(const State& st);  // design (m): the units the rule owns, its last order to each
    // --zone (zone_serve.cpp)
    struct ZoneOrder {
        int cell = 0;
        double x = 0, z = 0;
        int64_t frame = 0, until = 0, sent_at = 0;
        bool sent = false;
        bool air = false;
        int64_t arrived = -1;
    };
    struct ZoneFoe {
        float x, z;
        int64_t def;
    };
    bool zone_init(std::string& err);
    void zone_pre(const State& st, int64_t frame);
    void zone_post(std::string& out, std::vector<int64_t>& cap_over);
    zone::Defs ZD;
    zone::Map ZM;
    std::map<int64_t, ZoneOrder> zone_order;
    struct ZoneWave {  // the units one decision sent to one zone, for the arrival log
        int holder = 0, cell = 0;
        int64_t f0 = 0;
        std::vector<int64_t> ids;
        double rms0 = 0;
        bool air = false;
    };
    std::vector<ZoneWave> zone_waves, zone_spread;
    std::unordered_map<int64_t, int64_t> zone_arr_at;  // unit -> frame it first reached its own point
    struct ZoneAirAcc {
        double held_contact = 0, held_out = 0, ga = 0, ga_aa_dry = 0, ga_held = 0, ga_held_aa_dry = 0;
    };
    std::map<int, ZoneAirAcc> zone_air_acc;
    int64_t zone_air_logged = -1;
    std::unordered_set<int64_t> zone_contact_now;
    std::unordered_set<int> zone_switched_off;
    int air_model_now = -1;  // -1 until the first J line: the keep list as built at start
    int64_t stand_unidled = 0;
    std::unordered_set<int64_t> zone_drop, zone_overcap;  // overcap: units past the token cap the zone layer held
    std::map<int, std::vector<ZoneFoe>> zone_foe_static;
    long long zone_in_contact = 0, zone_resent = 0;
    int64_t zone_now = 0, zone_state_prev = -1;
    long long zone_took = -1;  // units given a zone order at this state's decision, -1 when none ran
    FILE* zone_dump = nullptr;
    struct ZoneLine {
        int k = -1;
        double x = 0, z = 0, cx = 0, cz = 0;
    };
    std::unordered_map<int64_t, ZoneLine> zone_last_line;
    std::unordered_map<int64_t, int64_t> zone_change_move, zone_change_zone, zone_cmd_change;
    std::unordered_map<int64_t, ZoneLine> zone_seen_cmd;
    std::map<int, zone::Seen> zone_seen;
    std::map<int, std::map<int64_t, std::vector<double>>> zone_p0;
    std::deque<zone::RHit> zone_hits;
    Rows zone_prev_rows;
    int64_t zone_last_decision = -1, zone_decisions = 0, zone_ordered = 0, zone_sent = 0, zone_arrived = 0, zone_gone = 0, zone_expired = 0;
    struct ZAud {
        double dec = 0, zero = 0, cells = 0, nz = 0, s = 0, ss = 0, mn = 1e300, mx = -1e300;
    };
    std::vector<ZAud> za_p, za_g;
    std::set<int> za_seats;
    bool za_team = false;
    void zone_audit_add(const std::vector<float>& p, const std::vector<float>& g, const std::vector<uint8_t>& gm, int holder, bool team,
                        int64_t frame);
    double rs_cut = 0;

  private:
    Builder B;
    ServeOptions opt;
    std::vector<uint8_t> has_def;
    std::unordered_set<int64_t> keep_ids;
    int64_t last = -1;
    std::vector<Order> order_log;
    PastLast past_last;  // each unit's latest entry in order_log, updated after a decision
    Tracker tracker;
    std::unordered_map<int64_t, int64_t> last_order;
    bool has_rally = false;
    double rally[2] = {0, 0};
    std::unordered_set<int64_t> rallied;
    struct Commit {
        int64_t until, target;
        float hp;
        std::vector<int64_t> foes;  // seen enemies inside its range when the order was given (sorted)
        double tx = 0, tz = 0;      // the order's point
    };
    std::unordered_map<int64_t, Commit> commit_of;  // --commit: each unit's last order, while it holds
    struct Shape {
        int region, spread;
        double tx, tz;
        int64_t frame;
    };
    std::unordered_map<int64_t, Shape> shape_of;  // --commit: the last click each unit took part in
    int cls_of(int64_t d) const;
    double range_of(int64_t d) const;
};

}  // namespace armynet
