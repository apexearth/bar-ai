// The network's turn, every 10 frames: the inputs are built from the View on the game's thread and the decision is
// drawn on one of a few worker threads (each its own copy of the network), so a new look starts every step however
// long one takes (12-21 evening: a bigger model; players act at most ~3 times a second). Its order comes back at a
// later step. Nothing here chooses: the order is what the network drew; one that cannot be sent is dropped.
#pragma once
#include <chrono>
#include <atomic>
#include <condition_variable>
#include <deque>
#include <map>
#include <memory>
#include <cstdint>
#include <mutex>
#include <random>
#include <set>
#include <string>
#include <thread>
#include <utility>
#include <vector>

#include "net.h"
#include "order.h"
#include "tokens.h"
#include "view.h"

static_assert(bl::NET_F == bl::F && bl::NET_NSTAT == bl::NSTAT, "the network's input sizes must be the tokens'");

namespace bl {

class Brain {
  public:
    ~Brain();
    // model: folder with encode.onnx and heads.onnx; ort_lib: the onnxruntime library file; seed: this seat's draws
    // threads: decisions in flight at once; cores: processor threads one decision uses
    bool init(const View& v, const std::string& model, const std::string& ort_lib, uint64_t seed, int threads,
              int cores, std::string& err);
    // Game thread, every 10 frames: collect() the orders drawn since the last step; the AI sends them (the writer
    // adds them to the View's orders); then start() a new decision on the View, when the worker is free, so it sees
    // the orders just sent in its history, as a player's next order does.
    void collect(std::vector<Order>& out);
    // again: the order just drawn was one the game would not let a player give; another is drawn in its place
    // span: game frames this look has to answer for, 10 as trained; more when a fast game makes looks rarer
    void start(const View& v, int team, int frame, bool again = false, int span = 10);
    // The View may be changed again once this returns: the worker has read it. Before anything is written to the View
    void let_go();
    // Blocks until every decision in flight is done (tests: the game waits for the network, so a fast game sees
    // every decision a real-time one would; its order still goes out at the next step, as in real time).
    void wait_idle();
    void wait_idle_until(std::chrono::steady_clock::time_point t);     // the same, but no longer than until t
    bool idle() { std::lock_guard<std::mutex> l(m_); return in_flight_ == 0; }

    // (builder type, built type) pairs the game has switched off (wind on a calm map, 12-23: 10 of 16 energy orders of a game); a new
    // set each time, never changed in place: a worker may be reading the last one
    std::shared_ptr<const std::set<std::pair<int, int>>> off;
    // another AI has the rest of the side (option army_only): only finished units of these types are given orders. Unset: every
    // unit. Set before the first start()
    std::shared_ptr<const std::set<int>> only;
    std::atomic<int> at_once{0};            // looks worked out at the same time over all seats of this build; 0: no limit. Set before the first start()
    float hide_history = 0;     // chance that a look is made without the team's own last orders (12-23: it copies itself)

    void keep_places(double share) { for (auto& n : nets_) n->place_keep = share; }     // Net::place_keep; before the first start()

    void set_temper(double x) { for (auto& n : nets_) n->temper = x; }     // Net::temper; before the first start()
    void drop_unlikely(double x) { for (auto& n : nets_) n->unlikely = x; }     // Net::unlikely; before the first start()

    // Advice on what a unit would build next, worked out along with the next look. ask: false while one is still waited for.
    // advice: the last one finished and the frame it was seen at; unit types, not option places, in `what`
    bool ask_advice(int64_t unit) {
        std::lock_guard<std::mutex> l(m_);
        if (adv_unit_ >= 0 || adv_busy_) return false;
        adv_unit_ = unit;
        return true;
    }
    // Where a player would send this unit (12-26). Answers are kept by unit, the newest for each, so several squads may ask in turn
    bool ask_where(int64_t unit) {
        std::lock_guard<std::mutex> l(m_);
        if (adv_unit_ >= 0 || adv_busy_) return false;
        adv_unit_ = unit;
        adv_where_ = true;
        return true;
    }
    int where(int64_t unit, Advice& a) {       // the frame it was seen at; -1 none
        std::lock_guard<std::mutex> l(m_);
        auto it = where_.find(unit);
        if (it == where_.end()) return -1;
        a = it->second.second;
        return it->second.first;
    }
    bool asked() { std::lock_guard<std::mutex> l(m_); return adv_unit_ >= 0; }
    bool only_asked = false;    // looks are made for questions alone and never draw an order (option advise_only). Set before the first start()
    int advice(Advice& a) { std::lock_guard<std::mutex> l(m_); if (adv_frame_ >= 0) a = adv_; return adv_frame_; }

    // aims drawn since last asked for, (frame, course): for the log
    std::vector<std::pair<int, int>> take_aims() { std::lock_guard<std::mutex> l(m_); return std::exchange(aims_new_, {}); }

    struct Stats {
        int decisions = 0, acted = 0, dropped = 0, busy = 0;
        double ms_tokens = 0, ms_net = 0;  // sums
        double ms_line = 0;                // waiting for its turn (at_once)
        double ms_work = 0;                // the worker's own processor time, both parts (one core a look: threads of the network's are not in it)
        int failed = 0;                    // looks the network could not answer: a model that does not fit this build
        std::string error;                 // the last of them
    } stats;
    Stats snapshot() { std::lock_guard<std::mutex> l(m_); return stats; }

  private:
    struct Job {
        int frame = 0;
        const View* view = nullptr;                     // stands still until read() is done with it
        int team = 0, span = 10, aim = -1, aim_at = 0;
        bool again = false, hide = false;
        std::vector<float> tok, glob;
        std::vector<int64_t> tuid;
        std::vector<std::pair<int64_t, int>> unit_def;  // own unit -> its type
        std::set<int64_t> may;                          // with `only`: the units that may be given orders
        std::vector<std::pair<int64_t, std::vector<float>>> qitem;  // queue token -> its item (Tokens::qitem)
        float us[NET_NUS];
        int64_t adv_unit = -1;            // this look also answers what that unit would build
        bool adv_where = false;           // or where it would be sent
        float aim_u = -1;                 // this look also draws the next aim
        std::shared_ptr<const std::set<std::pair<int, int>>> off;
    };
    Tokenizer tk_;
    std::vector<std::unique_ptr<Net>> nets_;    // one per worker
    std::mt19937_64 rng_;
    std::vector<std::thread> workers_;
    std::mutex m_;
    std::condition_variable cv_, idle_cv_, read_cv_;
    bool quit_ = false;
    std::atomic<bool> leave_{false};      // quit_, for the ones waiting for their turn
    int in_flight_ = 0;           // queued and running
    int reading_ = 0;             // of those, the ones that still read the View
    std::deque<Job> jobs_;
    std::vector<Order> done_;
    int aim_ = -1, aim_at_ = 0;    // the course the network drew last and when: shown to it for AIM_HOLD seconds, then one look is made without and draws the next
    bool aim_asked_ = false;
    int64_t adv_unit_ = -1;        // asked about, not yet in a look
    bool adv_busy_ = false;        // in a look now
    bool adv_where_ = false;
    std::map<int64_t, std::pair<int, Advice>> where_;
    int adv_frame_ = -1;
    Advice adv_;
    std::vector<std::pair<int, int>> aims_new_;
    std::vector<float> heights_;
    int hnx_ = 0, hnz_ = 0, hstep_ = 64;
    void run(int worker);
    void read(Job& j);
    float height(float x, float z) const;
};

}  // namespace bl
