// The live game as the tables tools/game_view.py makes from a recording (tools/replay_orders_widget.lua's lines),
// filled with only what this AI's ally team could know. Same columns, same rounding, same schedule:
//   units  mobile units every 30 frames, buildings every 300, a building going up every 30 (its N row, sight 0)
//   econ   own team every 30 frames;   queues  own builders and labs every 10 frames when changed
//   feats  when they appear and go;    dead    own and allied units when they go, enemies seen dying
// Reads only; never decides.
#pragma once
#include <array>
#include <map>
#include <memory>
#include <unordered_map>
#include <vector>

#include "../src/view.h"
#include "engine.h"

namespace bl {

struct DefInfo {
    bool mobile = false;    // the recorder's mobileDef: a commander, or speed > 0 and not a building
    bool statik = false;    // its staticDef: a building or speed <= 0 (N rows while being built)
    bool lab = false;       // isFactory: its queue is its build list
    bool con = false;       // builds (buildSpeed > 0): a queue the recorder writes
    bool has_opts = false;  // has build options: orders to it are kept in `orders`
    bool takes = false;     // takes orders (speed or build speed > 0): examples.since_and_idle's idle units
};

class Reader {
public:
    explicit Reader(const Engine& e) : e_(e) {}

    // The tables that do not change: map, unit types, teams. `skill` is this seat's rating setting.
    void start(View& v, float skill);
    // Every sim frame, from EVENT_UPDATE (the same moment a widget's GameFrame sees).
    void update(View& v, int frame);
    // EVENT_UNIT_DESTROYED (own units) and EVENT_ENEMY_DESTROYED, during the frame's sim.
    // The View may be in use then: the rows wait for the next update
    void own_destroyed(int frame, int unit, int attacker);
    void enemy_destroyed(int frame, int unit, int attacker);
    void damaged(int unit, int attacker, float damage) { if (damage > 0) hits_[{attacker, unit}] += damage; }   // the recorder's X lines
    // EVENT_UNIT_CREATED: an own unit begun; its fire and move state as the engine sets them (Unit.cpp)
    void own_created(int unit, int builder);

    // An order just sent to an own builder. A player knows what they clicked; the engine's queue shows it frames later (12-24: 1 to 5
    // at normal speed, up to 28 in a fast game, and queues were read every 10 frames: the opening gave the same spot twice, and a
    // second order on a queued building takes it out). Until the queue shows it the queue rows carry it; at most 45 frames.
    void sent(int unit, int cmd, int mods, const std::vector<float>& params, int frame);
    void queues_now(View& v, int frame) { queue_rows(v, frame); }

    const std::vector<DefInfo>& defs() const { return defs_; }
    bool started() const { return started_; }
    size_t known() const { return friends_.size() + (common_ ? common_->foes.size() : 0); }
    float move_of(int unit) const { auto it = state_.find(unit); return it == state_.end() ? 1.0f : it->second.move; }
    void set_fly(int unit, float v) { state_[unit].fly = v; }       // 1: flies when idle; the type's setting, given again by the client helpers
    void set_move(int unit, float m) { state_[unit].move = m; }     // a move state the client helpers gave (client.h)
    int max_units() const { return max_units_; }
    int trace = 0;    // debug: log this many first sightings of friendly units

private:
    struct Seen { int def = 0, team = -1; bool dead = false; };
    void read_types(View& v);
    void read_map(View& v);
    void read_teams(View& v, float skill);
    void features(View& v, int frame, bool first);
    void friends(View& v, int frame);
    void rows(View& v, int frame, bool statics);
    void econ_row(View& v, int frame);
    void queue_rows(View& v, int frame);
    int def_of(int unit);
    std::vector<float> late_;                          // death rows since the last update, 7 numbers each
    std::map<std::pair<int, int>, double> hits_;       // (attacker, victim) -> damage since the last hits rows

    const Engine& e_;
    bool started_ = false;
    int team_ = -1, ally_ = -1, sight_shift_ = 0, max_units_ = 32000;
    int metal_ = 0, energy_ = 1;
    std::vector<int> enemy_teams_;
    std::vector<DefInfo> defs_;
    std::map<int, Seen> friends_;                    // friendly units at the last frame, by uid: what a death row needs
    std::vector<int> feats_now_;                     // feature ids at the last frame, sorted
    bool feats_started_ = false;
    std::unordered_map<int, int64_t> feat_row_;      // feature id -> row in v.feats
    std::unordered_map<int, std::vector<float>> last_queue_;  // uid -> n, then 4 per item: what was last written
    struct Sent { int frame; bool shift; float cmd, x, z, target; };
    std::unordered_map<int, std::vector<Sent>> on_the_way_;   // own builder -> orders sent that its queue does not show yet
    struct State { float fire = 2, move = 1, fly = 0, last_order = -1, idle_since = -1; };   // examples.FIRE_DEFAULT,
    // MOVE_DEFAULT; fly: flies when idle; last_order, idle_since: unit_rows' columns 18 and 19 (frames, -1: none)
    std::unordered_map<int, State> state_;           // own units: the engine's start state, then our state orders
    int64_t orders_seen_ = 0;                        // rows of v.orders already read for state orders
    // What the seats of one side read alike, read once a frame by the first of them to come: its units, what came and went, the rows of what it sees and
    // knows of each unit's last 30 s. The others take what changed (12-26: with 5,400 units eight seats went through all of them every frame, a sixth of
    // the game's whole time). All seats are called from the engine's one game thread, one after the other. Freed with the side's last seat
    template <class T> struct Ring {       // a queue in one piece of memory
        std::vector<T> v;
        size_t head = 0;
        size_t size() const { return v.size() - head; }
        const T& operator[](size_t i) const { return v[head + i]; }
        void pop() { if (++head >= 32 && head * 2 >= v.size()) v.erase(v.begin(), v.begin() + head), head = 0; }
        void push(const T& x) { v.push_back(x); }
    };
    struct Was { int frame; float x, z; };
    struct Past { Ring<Was> pos; Ring<std::pair<int, float>> hp; };       // where its rows had it, 30 s back; (frame, health 0..1)
    struct Body { int uid = 0, def = 0, team = -1; float x = -1, z = -1; bool dead = false, going_up = false, stands = false; float face = -2; bool fixed = false; };      // stands: a finished building; fixed: x, z, face are its place for good
    typedef std::array<float, 23> Row;
    struct Common {
        int frame = -1, before = -1;                          // the last frame read, and the one read before it
        std::vector<int> raw;                                 // the side's units as the engine listed them, unsorted
        std::unordered_map<int, Body> body;
        std::vector<Body*> order;                             // the same by uid
        std::vector<Body> born, gone, moved, killed;          // this frame's: moved to another team; health gone, its death still playing
        std::unordered_map<int, Past> past;
        std::unordered_map<int, Seen> foes;                   // enemies ever seen in sight: type and team
        std::vector<int> fallen;                              // foes destroyed this frame: every seat still asks what they were
        int rows_at = -1;
        std::vector<Row> rows;                                // buildings going up, then units, then enemies; the state columns as an ally sees them
        size_t up = 0;                                        // how many of them are buildings going up
        std::vector<int> fin;                                 // buildings finished since the last rows
        int feats_at = -1, feats_change = 0;
        std::vector<int> feats_raw, feats;                    // as the engine listed them; sorted
    };
    std::shared_ptr<Common> common_;
    static std::shared_ptr<Common> common_of(int ally);
    void side(int frame);                                 // common_: the units, once a frame
    void side_rows(const View& v, int frame, bool statics);     // common_: the rows, once a second
    void side_past(Row& r);
    void orders_read(View& v);
    void own_order(float* r);
    void own_row(float* r);
    int with_ = -1, feats_change_ = -1;                   // the last frame of common_ this seat took over
    std::map<int, int> makers_;                           // own builders and labs, uid -> type: those whose queues are read
    void joins(int u, int def, int team), leaves(int u);
};

}  // namespace bl
