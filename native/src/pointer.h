// The pointer network in a game (12-26): what tools/pointer_data.py draws from a recording, drawn from a live View, and tools/pointer_net.py's small network
// run on it: "over here" for the next minute, one answer a side every 10 seconds. For another AI (export.cpp, bl_pointer); it gives no orders.
// The maps are kept on the game's thread every 5 seconds (well under a millisecond with a thousand units); the network runs on a thread of its own, one seat at a time.
#pragma once
#include <array>
#include <condition_variable>
#include <deque>
#include <memory>
#include <mutex>
#include <string>
#include <thread>
#include <unordered_map>
#include <vector>

#include "view.h"

namespace bl {

class Pointer {
  public:
    static constexpr int N = 32, CH = 24, NS = 15, OUTS = 4, NUMS = 5, STEP = 150;      // STEP: frames between two readings of the units; every second one is a look
    enum What { GO, ATTACK, TROUBLE, FOE };
    struct Answer {
        int frame = -1;
        float cell = 512;
        std::vector<float> maps, nums;      // [OUTS][N][N], each map a chance over the cells; forward, trade, fight, hurt (0..1), log2(1 + his army) / 12
    };
    ~Pointer();
    // live: a View that holds only what this side could know. There an own unit's killer may be unnamed (it was not seen): counted as the enemy's
    bool init(const View& v, int team, const std::string& onnx, const std::string& ort_lib, bool live, std::string& err);
    // Game thread, once a frame. q: a step's frame; the caller may come some frames after it, never before its rows are in the View
    void step(const View& v, int q, bool look);
    Answer answer() { std::lock_guard<std::mutex> l(m_); return ans_; }
    // places of one map, likeliest first: x, z (the cell's middle), chance; at most cap
    int places(What w, float* out, int cap, int* frame);
    const std::vector<float>& x() const { return x_; }      // the last look's inputs, CH maps in 0..1, and its numbers (tests)
    const std::vector<float>& s() const { return s_; }
    double game_ms = 0, game_most = 0, net_ms = 0;          // the game's thread, all and the worst step; the network's, all
    int looks = 0;

  private:
    struct Unit { int frame = -1, def = 0, team = -1; float x = 0, z = 0; bool done = false, knows = false; int seen = -1; float sx = 0, sz = 0; };      // seen: enemies, last in sight or on radar
    struct Death { int frame; float x, z, m; bool lost; };
    typedef std::array<double, N * N> Map;
    struct Session;
    int cell_at(float x, float z) const;
    void run();
    int players_ = 0, team_ = -1, ally_ = -1, bit_ = 0, cell_ = 512;
    bool live_ = false;
    std::vector<float> metal_, sight_;
    std::vector<char> mob_, army_, guns_, eco_, con_, com_;
    std::vector<float> flat_;               // the first four maps
    std::vector<char> foe_team_;            // [team] an enemy's
    std::unordered_map<int, Unit> units_;
    std::deque<Death> deaths_;
    int64_t dead_at_ = 0;
    std::unordered_map<int, int> fell_;      // unit -> the frame it died: its rows go on while its death plays
    std::vector<int> looked_;               // [cell] the frame one of the side's units last looked at it
    struct Past { int frame; Map army, foe; };
    std::deque<Past> past_;
    int start_ = -1;
    std::vector<float> e_start_, x_, s_;
    std::shared_ptr<Session> net_;
    std::thread th_;
    std::mutex m_;
    std::condition_variable cv_;
    bool quit_ = false, job_ = false;
    int job_frame_ = -1;
    std::vector<float> jx_, js_;
    Answer ans_;
};

}  // namespace bl
