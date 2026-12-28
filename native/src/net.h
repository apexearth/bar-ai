// The opening model on ONNX Runtime's CPU (tools/opening_export.py: encode.onnx + heads.onnx), and one decision
// drawn from it exactly as opening_export.decide does. ONNX Runtime is loaded from a given file at run time
// (Windows ships an older onnxruntime.dll in System32 that the normal search would find first).
#pragma once
#include <cstdint>
#include <array>
#include <functional>
#include <string>
#include <map>
#include <memory>
#include <vector>

#include "order.h"

struct OrtApi;
struct OrtEnv;
struct OrtSession;
struct OrtSessionOptions;
struct OrtMemoryInfo;

namespace bl {

constexpr int NET_F = 285, NET_NSTAT = 189, NET_NG = 272, NET_NK = 27;   // + flies column, fly/land kind (12-21 night), + since order and idle (12-22)
constexpr int NET_NUS = 18;               // uniforms per decision (opening_export.NUS): 12-14 the line, 15 a circle's size, 16-17 a grid
constexpr int NET_NDIR = 128;   // examples.NDIR: a line's direction steps round
constexpr int NET_NMODE = 32;   // examples.NMODE: every modifier combination (12-21: right-click and meta added)
constexpr int64_t NET_QTOK = 1000000;     // a queue token's tuid: -(NET_QTOK + builder uid * NET_QSTEP + place in queue)
constexpr int64_t NET_QSTEP = 64;

// The parts drawn; -1 where the order has no such part.
struct Decision {
    bool act = false;
    int aim = -1;               // the course drawn (examples.Game.aim), when asked for
    float p_act = 0;
    int unit_tok = -1, kind = -1, mode = -1, what = -1, cell = -1, fine = -1, finer = -1, face = -1, tgt = -1,
        state = -1, gap = -1, dir = -1, sn = -1, rad = -1, rows = -1, across = -1;   // gap, dir, sn: the gesture's line (docs/gestures.md)
    int64_t unit = -1;
    std::vector<int> with_tok;  // the other own units that get the same order (token indices), in token order
    float x = 0, z = 0;
};

// What a player would have one unit build next, for another AI to read (12-25, bl_advise in ai/export.cpp): the network's own
// chances, nothing drawn, no order. Asked along with a look, so the encoding is paid once.
struct Advice {
    int64_t unit = -1;                 // asked about
    bool ok = false;                   // false: not one of our units in this look, or it can build nothing now
    float p_build = 0;                 // of its orders of every kind, the share that are builds
    std::vector<std::pair<int, float>> what;    // (place among its build options, chance), likeliest first; chances sum to 1
    float x = -1, z = -1, p_place = 0;  // the likeliest 512-elmo square for the likeliest of them (its middle), -1 for a lab
    // where: asked instead where a player would send this unit (12-26, bl_advise_where: another AI's squad, by its leader)
    bool where = false;
    float p_go = 0;                    // of its orders of every kind, the share that are a move, a patrol or a fight to a place
    std::vector<std::array<float, 3>> places;   // x, z (the middle of a 512-elmo square), chance; likeliest first; chances sum to 1
};

class Net {
  public:
    // is this unit's i-th build option switched off by the game (greyed in a player's menu)? Set by the worker before decide()
    std::function<bool(int64_t unit, int i)> closed;
    // may this own unit be given orders? Unset: every one. Set by the worker before decide() (Brain::only)
    std::function<bool(int64_t unit)> may;
    // folder holds encode.onnx and heads.onnx; ort_lib is the onnxruntime library file to load. One loaded copy per process for the
    // same folder, library and threads, shared by every seat and worker (12-25; ONNX Runtime allows runs of one session side by side);
    // freed with the last of them. A Net itself is one worker's
    bool load(const std::string& folder, const std::string& ort_lib, int threads, std::string& err);

    // A context model (its encode graph takes "nq") reads the units, history and queue tokens first and the map
    // context (features, metal spots, cells) after, each part in its own order, as opening_net.ctx_order does.
    // prepare() puts tok and tuid in that order (nothing for other models); call it before decide() and use the
    // same arrays for to_order(), since the decision's token indices are into them.
    bool ctx() const { return m_ && m_->ctx_; }
    void prepare(std::vector<float>& tok, std::vector<int64_t>& tuid) const;

    // tok [T*F], tuid [T], glob [NET_NG]; opts_of(uid) -> option stats [O*NSTAT] of that own unit's type;
    // us: NET_NUS uniforms in [0,1), one per part (act, unit, kind, mode, what, cell, fine, finer, face, target,
    // state, group). A model with the group head (l_with) then lets each other own unit join by its own chance.
    bool decide(const std::vector<float>& tok, const std::vector<int64_t>& tuid, const std::vector<float>& glob,
                const std::function<std::vector<float>(int64_t)>& opts_of, const float us[NET_NUS], Decision& d,
                std::string& err, float aim_u = -1, Advice* adv = nullptr);     // adv: also fill in this advice;
                // the decision is the same with it as without; aim_u from 0 on: also draw an aim with it, whether or not it acts

    // The order a decision stands for. option_defs: the unit types the selected unit can build, in the order its
    // option stats were given; height(x, z): ground height there; qitem(tuid): a queue token's item as the
    // View's qitems row has it (cmd, x, z, target uid), empty if unknown.
    static bool to_order(const Decision& d, const std::vector<int64_t>& tuid, const std::vector<int>& option_defs,
                         const std::function<float(float, float)>& height,
                         const std::function<std::vector<float>(int64_t)>& qitem, Order& o);

    double place_keep = 1;      // places and targets are drawn from the likeliest that together hold this share of the chance (12-23)
    double temper = 1;         // what to build, where and how a row is laid: under 1 the likelier choices more often (12-24)
    double unlikely = 0;        // 1: a kind of order at less than a two-hundredth, a target at less than a twentieth of the likeliest one's chance, a building at less than a
                                // fiftieth, is never drawn (12-23, apexearth's idea; measured in the bug-hunt file); 0: off, 2: twice as strict
    double ms_encode = 0, ms_heads = 0;  // time of the last decision's parts
    int heads_runs = 0;

  private:
    struct Graph {
        OrtSession* s = nullptr;
        std::vector<std::string> in, out;
        int at(const char* name) const;  // an output's index by name, -1 if absent
    };
    // what is loaded, never changed after load(): safe to read from many threads
    struct Model {
    ~Model();
    void* lib_ = nullptr;
    const OrtApi* api_ = nullptr;
    OrtEnv* env_ = nullptr;
    OrtSessionOptions* so_ = nullptr;
    OrtMemoryInfo* mem_ = nullptr;
    Graph enc_, heads_;
    Graph back_;      // encode_back.onnx (tools/onnx_split.py): each thing reads the scene back, for itself alone; enc_ is then encode_read.onnx
    // heads_<output>.onnx, one per output: a part drawn runs only its own graph. All in one graph, each of an order's seven
    // or so draws paid for all sixteen parts (12-22). A model without them runs the whole graph as before.
    std::map<std::string, Graph> part_;
    bool ctx_ = false;
    bool open(const std::string& path, Graph& g, std::string& err);
    bool load(const std::string& folder, const std::string& ort_lib, int threads, std::string& err);
    };
    std::shared_ptr<const Model> m_;
};

// Index drawn from softmax(logits) by the uniform u (first running-sum share above u); entries with keep false are
// never drawn. -1 when nothing can be.
int draw(const float* logits, int n, float u, const std::vector<char>* keep = nullptr, double share = 1, double least = 0, double temper = 1);

}  // namespace bl
