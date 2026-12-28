// One AI seat: reader -> network -> writer, nothing else.
// Options (start script [AI] OPTIONS, or environment BL_<KEY>):
//   skill        the rating this seat plays as (the network's skill input; default 55)
//   model        folder with encode.onnx and heads.onnx (default <AI folder>/model)
//   ort_lib      the onnxruntime library (default <AI folder>/onnxruntime.dll)
//   seed         this seat's draws (0: a fresh one each game)
//   pointer      a pointer network's file (tools/pointer_net.py): it alone is loaded, for another AI (bl_pointer); no orders
//   net          0: no network (tests of the reader and writer only)
//   helpers      0: without what a player's client does by itself (client.h; tests only)
//   dump_frames  comma list of frames at which to save the View, e.g. 1800,3600,7200
//   dump_dir     folder for those files (team<t>_f<frame>.bla, the arrays format of native/src/arrays.h)
//   test_orders  1: TEST ONLY, send test_orders.cpp's fixed orders (tools/native_smoke.py)
#pragma once
#include <chrono>
#include <memory>
#include <set>
#include <string>

#include "../src/view.h"
#include "../src/brain.h"
#include "../src/pointer.h"
#include "engine.h"
#include "reader.h"
#include "test_orders.h"
#include "writer.h"

namespace bl {

class AI {
public:
    AI(int id, const SSkirmishAICallback* cb);
    int handle(int topic, const void* data);
    Brain* brain() { return brain_.get(); }      // for the advice exports only
    Pointer* pointer() { return pointer_.get(); }

private:
    void update(int frame);
    void dump(int frame);

    Engine e_;
    View v_;
    Reader reader_;
    Client client_;
    Writer writer_;
    std::unique_ptr<Brain> brain_;
    std::unique_ptr<Pointer> pointer_;      // option pointer: a small network that only says "over here" (pointer.h), in place of brain_
    int pointer_at_ = -1;
    void point(int frame);
    int off_at_ = 0;
    std::shared_ptr<std::set<std::pair<int, int>>> off_next_;     // the same being asked again, up to option off_from_
    size_t off_from_ = 0;
    bool told_failed_ = false;
    bool use_net_ = true;
    std::string hello_;      // what it says once in chat
    bool sync_ = false;     // tests: the game waits for each decision (option sync=1)
    double pace_ = 2;       // a sped-up game runs at most this fast while a look is being thought about, 0 off (option pace)
    bool headless_ = false;      // no screen: a test. Only there may a sped-up game wait for the thinking
    double pace_ms_ = 0;    // how long it was held, in all
    std::chrono::steady_clock::time_point last_update_{};
    uint64_t seed_ = 0;
    void start_brain();
    void report(const char* when);
    std::unique_ptr<TestOrders> test_;
    std::set<int> dump_frames_;
    std::string dump_dir_;
    float skill_ = 0;
    double read_ms_ = 0, brain_ms_ = 0;
    int reads_ = 0, steps_ = 0, sent_ = 0, refused_ = 0;
    int gap_ = 10, asked_at_ = -1;      // frames between quiet looks (option look_gap), and when the last one began
    int span_ = 10, look_frame_ = -1;   // the frame of the look being thought about, -1 none
    int fresh_at_ = -100;        // the frame the last order was sent
    double think_frames_ = 0;   // looks answered: game frames from look to answer, summed, the most, and how many
    int think_most_ = 0, thinks_ = 0;
    int again_ = 0;         // orders in a row the game would not take: the next is drawn in their place, 4 at most
    int next_ask_ = 0;      // the frame of the next look: 10 after the last, or at once after an order went out
};

}  // namespace bl
