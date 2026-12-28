#include "ai.h"

#include "../src/work.h"

#include <algorithm>
#include <thread>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <random>
#include <sstream>

#include "../src/arrays.h"
#include "ExternalAI/Interface/AISCommands.h"
#include "ExternalAI/Interface/AISEvents.h"

#ifdef __linux__
#include <unistd.h>
#endif

namespace bl {

namespace {
double ms_since(std::chrono::steady_clock::time_point t) {
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t).count();
}
// The engine without a screen is its own program, spring-headless.
bool no_screen() {
#ifdef _WIN32
    char p[1024] = "";
    GetModuleFileNameA(nullptr, p, sizeof(p) - 1);
    return std::string(p).find("headless") != std::string::npos;
#elif defined(__linux__)
    char p[1024] = "";
    return readlink("/proc/self/exe", p, sizeof(p) - 1) > 0 && std::string(p).find("headless") != std::string::npos;
#else
    return std::getenv("BL_HEADLESS") != nullptr;
#endif
}

}  // namespace

AI::AI(int id, const SSkirmishAICallback* cb) : reader_(e_), client_(e_, reader_), writer_(e_, reader_, client_) {
    e_.cb = cb;
    e_.id = id;
    skill_ = (float)std::atof(e_.option("skill", "55").c_str());
    { std::string n = e_.option("net", "1"); use_net_ = n != "0" && n != "false"; }
    client_.on = e_.option("helpers", "1") != "0";
    sync_ = std::atoi(e_.option("sync", "0").c_str()) != 0;
    pace_ = std::atof(e_.option("pace", "2").c_str());
    seed_ = std::strtoull(e_.option("seed", "0").c_str(), nullptr, 10);
    if (!seed_) seed_ = ((uint64_t)std::random_device{}() << 32) ^ std::random_device{}() ^ (uint64_t)e_.team();
    std::stringstream ss(e_.option("dump_frames"));
    for (std::string s; std::getline(ss, s, ',');)
        if (!s.empty()) dump_frames_.insert(std::atoi(s.c_str()));
    dump_dir_ = e_.option("dump_dir", "G:/bar-ai-archive/native-dumps");
    std::string t = e_.option("test_orders", "0");
    if (t == "1" || t == "true") test_ = std::make_unique<TestOrders>(e_);
    std::string drill = e_.option("drill_list", "");
    if (!drill.empty()) test_ = std::make_unique<TestOrders>(e_, drill);
    reader_.trace = std::atoi(e_.option("trace", "0").c_str());
    e_.log("team %d ally %d: skill %.1f, %zu dump frames to %s%s", e_.team(), e_.ally(), skill_, dump_frames_.size(),
           dump_dir_.c_str(), test_ ? ", TEST ORDERS ON" : "");
}

int AI::handle(int topic, const void* data) {
    switch (topic) {
        case EVENT_UPDATE:
            update(static_cast<const SUpdateEvent*>(data)->frame);
            break;
        case EVENT_UNIT_DAMAGED: {
            auto ev = static_cast<const SUnitDamagedEvent*>(data);
            if (reader_.started() && !ev->paralyzer) reader_.damaged(ev->unit, ev->attacker, ev->damage);
        } break;
        case EVENT_ENEMY_DAMAGED: {
            auto ev = static_cast<const SEnemyDamagedEvent*>(data);
            if (reader_.started() && !ev->paralyzer) reader_.damaged(ev->enemy, ev->attacker, ev->damage);
        } break;
        case EVENT_UNIT_DESTROYED: {
            auto ev = static_cast<const SUnitDestroyedEvent*>(data);
            if (reader_.started()) reader_.own_destroyed(e_.frame(), ev->unit, ev->attacker);
        } break;
        case EVENT_UNIT_CREATED: {
            auto ev = static_cast<const SUnitCreatedEvent*>(data);
            if (reader_.started()) {
                reader_.own_created(ev->unit, ev->builder);
                client_.created(ev->unit);
            }
        } break;
        case EVENT_UNIT_FINISHED:
            if (reader_.started()) client_.finished(static_cast<const SUnitFinishedEvent*>(data)->unit);
            break;
        case EVENT_UNIT_IDLE:
            if (reader_.started()) client_.idle(static_cast<const SUnitIdleEvent*>(data)->unit);
            break;
        case EVENT_UNIT_GIVEN: {
            auto ev = static_cast<const SUnitGivenEvent*>(data);
            if (reader_.started() && ev->newTeamId == e_.team()) client_.created(ev->unitId);
        } break;
        case EVENT_ENEMY_DESTROYED: {
            auto ev = static_cast<const SEnemyDestroyedEvent*>(data);
            if (reader_.started()) reader_.enemy_destroyed(e_.frame(), ev->enemy, ev->attacker);
        } break;
        case EVENT_RELEASE:
            report("release");
            brain_.reset();
            pointer_.reset();
            break;
        default:
            break;
    }
    return 0;
}

// What all seats of this build take of the game's own thread in one frame: a hitch is the worst frame, and an average hides it (12-26). The engine calls them
// one after the other on one thread.
struct FrameCost {
    struct Minute { double sum = 0, worst = 0, all = 0, all_worst = 0;      // all: the game's own thread from one frame to the next, everything on it
        int frames = 0, worst_at = 0, over[4] = {0, 0, 0, 0}; };      // over: frames of more than 4, 8, 16, 33 ms
    static inline int frame = -1;
    static inline double now = 0, began = 0;
    static inline Minute cur, last;
    const double t = work_ms();
    // one seat's parts of one frame, the worst of each: waiting for the last look to be read, reading the game, the helpers, orders sent, what is switched off
    enum Part { WAIT, READ, HELP, SEND, OFF, PARTS };
    static inline double part[PARTS] = {}, part_last[PARTS] = {};
    static void took(Part p, double& from) {
        part[p] = std::max(part[p], frame > 60 ? work_ms() - from : 0.0);
        from = work_ms();
    }
    static void close() {      // the frame before is complete
        if (frame <= 60) return;      // not the loading before the start
        cur.sum += now, cur.frames++;
        if (now > cur.worst) cur.worst = now, cur.worst_at = frame;
        for (int k = 0; k < 4; k++) cur.over[k] += now > (4 << k) + (k == 3);
    }
    explicit FrameCost(int f) {
        if (f == frame) return;
        if (f < frame) {
            cur = last = Minute();
            for (double& x : part) part_last[&x - part] = x = 0;
        }      // another game in the same process
        else {
            close();
            if (frame > 60) cur.all += t - began, cur.all_worst = std::max(cur.all_worst, t - began);
        }
        began = t;
        if (f / 1800 != frame / 1800) {
            last = cur, cur = Minute();
            for (double& x : part) part_last[&x - part] = x, x = 0;
        }
        frame = f, now = 0;
    }
    ~FrameCost() { now += work_ms() - t; }
};

void AI::update(int frame) {
    const FrameCost cost(frame);
    const auto held = std::chrono::steady_clock::now();
    if (brain_) brain_->let_go();
    FrameCost::now += ms_since(held);       // the last look has read the View; a wait here counts as the game's time
    auto t0 = std::chrono::steady_clock::now();
    double tp = cost.t;
    FrameCost::part[FrameCost::WAIT] = std::max(FrameCost::part[FrameCost::WAIT], frame > 60 ? ms_since(held) : 0.0);      // by the clock: standing still is no work
    if (!reader_.started()) {
        reader_.start(v_, skill_);
        e_.log("start at frame %d: map %.0fx%.0f, %lld unit types, %zu build options, %lld spots, allies %zu",
               frame, v_.size_x, v_.size_z, (long long)v_.stats.rows(), v_.opts.size(), (long long)v_.spots.rows(),
               v_.allies.size());
        const std::string file = e_.option("pointer");
        if (!file.empty()) {
            std::string dir, err;
            if (const char* d = e_.cb->SkirmishAI_Info_getValueByKey(e_.id, "dataDir")) dir = d;
            auto p = std::make_unique<Pointer>();
            if (p->init(v_, e_.team(), file, e_.option("ort_lib", (dir + "/onnxruntime.dll").c_str()), true, err)) pointer_ = std::move(p);
            e_.log(pointer_ ? "pointer network %s%s: no orders" : "POINTER NOT LOADED %s: %s", file.c_str(), err.c_str());
        } else if (use_net_) start_brain();
    }
    reader_.update(v_, frame);
    read_ms_ += ms_since(t0);
    reads_++;
    FrameCost::took(FrameCost::READ, tp);
    if (pointer_) point(frame);
    if (dump_frames_.count(frame)) dump(frame);
    if (!hello_.empty() && frame >= 150) {
        const std::string key = "ainame_" + std::to_string(e_.team());      // the name the game shows for this player, drawn anew each game
        const char* shown = e_.cb->Game_getRulesParamString(e_.id, key.c_str(), "");
        if (shown && *shown) hello_ += ", shown as " + std::string(shown);
        e_.log("%s", hello_.c_str());
        const std::string say = "/say " + hello_;      // the engine drops an AI's text that is not a console command
        SSendTextMessageCommand c = {say.c_str(), 0};
        e_.cb->Engine_handleCommand(e_.id, COMMAND_TO_ID_ENGINE, -1, COMMAND_SEND_TEXT_MESSAGE, &c);
        hello_.clear();
    }

    if (test_) {   // TEST ONLY
        for (const Order& o : test_->step(v_, reader_, frame)) {
            std::vector<int> codes;
            int took = writer_.send(v_, o, &codes);
            e_.log("test order f%d cmd %d mods %d np %zu -> units %zu taken %d (code %d)", frame, o.cmd, o.mods,
                   o.params.size(), o.units.size(), took, codes.empty() ? 0 : codes[0]);
        }
    }
    tp = work_ms();
    client_.tick(frame);
    FrameCost::took(FrameCost::HELP, tp);
    // the network: an order drawn is sent as drawn as soon as it is ready, and the next look starts at once with it
    // in the history; a look that gave no order is followed by the next 10 frames after it. The same moments the
    // training asks at (opening_net.Stream.asks, 12-22): a player's burst of orders is not cut to one a step
    if (brain_) {
        auto t1 = std::chrono::steady_clock::now();
        std::vector<Order> orders;
        if (sync_) brain_->wait_idle();
        // a game faster than normal left it a tenth of its looks and answers 40 frames late (12-24, a commander shot dead
        // idle): while it thinks, a frame takes at least what it takes at twice normal speed. At 1x (12-24) a 10x game took
        // 3 times as long, answers 3 frames late. Never at normal speed, never longer. Only in a game without a
        // screen (12-26: one being watched, 16 of ours, never got past twice, at 18 pictures a second)
        const bool fast = e_.cb->Game_getSpeedFactor(e_.id) > 1.05f;
        if (pace_ > 0 && fast && headless_ && !brain_->idle()) {
            const auto h0 = std::chrono::steady_clock::now();
            brain_->wait_idle_until(last_update_ + std::chrono::microseconds((int64_t)(33333 / pace_)));
            pace_ms_ += ms_since(h0);
        }
        last_update_ = std::chrono::steady_clock::now();
        const bool idle = brain_->idle();     // before collect: an answer that comes between the two waits a frame
        brain_->collect(orders);
        for (const auto& [f, k] : brain_->take_aims()) e_.log("aim f%d %d", f, k);
        if (!told_failed_)
            if (const Brain::Stats s = brain_->snapshot(); s.failed) {
                told_failed_ = true;
                e_.log("ERROR the network gives no answer (this build and this model do not fit?): %s", s.error.c_str());
            }
        brain_ms_ += ms_since(t1);
        steps_++;
        if (look_frame_ >= 0 && idle) {   // how late the answer came, in game time: a fast game must not
            span_ = std::max(10, frame - look_frame_);
            think_frames_ += frame - look_frame_;   // make the AI slower than a real-time one (about 5 frames)
            think_most_ = std::max(think_most_, frame - look_frame_);
            thinks_++;
            look_frame_ = -1;
            if (orders.empty()) again_ = 0;      // no order came of the look after a refusal: the next is not forced to act (review 12-24)
        }
        tp = work_ms();
        for (const Order& o : orders) {
            std::vector<int> codes;
            int took = writer_.send(v_, o, &codes);
            if (took > 0) fresh_at_ = frame;
            sent_ += took > 0;
            next_ask_ = took > 0 ? frame + 1 : again_ < 4 ? frame : next_ask_;    // the frame after: with the order in the queue
            again_ = took > 0 || again_ >= 4 ? 0 : again_ + 1;
            refused_ += took <= 0;
            // a remove names a queue item (unit #place); a state order's one param is the value
            char what[48] = "";
            if (o.item_unit >= 0) std::snprintf(what, sizeof(what), " item %d#%d", o.item_unit, o.item_place);
            else if (o.params.size() == 1) std::snprintf(what, sizeof(what), " p0 %g", o.params[0]);
            // units: how many got the order (the first drawn, then the ones that joined); taken: by how many
            e_.log("order f%d unit %d units %zu cmd %d mods %d params %zu%s -> %s %d (code %d)", frame,
                   o.units.empty() ? -1 : o.units[0], o.units.size(), o.cmd, o.mods, o.params.size(), what,
                   took > 0 ? "taken" : "refused", took, codes.empty() ? 0 : codes[0]);
        }
        if (fresh_at_ == frame) reader_.queues_now(v_, frame);
        if (const double ms = work_ms() - tp; ms > 4)
            for (const Order& o : orders) e_.log("slow order f%d: %.1f ms, cmd %d to %zu units, line %d, circle %d", frame, ms, o.cmd, o.units.size(), (int)o.line_gap, (int)(o.cmd == 20 && o.params.size() == 4));
        FrameCost::took(FrameCost::SEND, tp);
        const bool fresh = frame - fresh_at_ <= 1;     // an order was just sent
        auto t2 = std::chrono::steady_clock::now();
        if (frame >= next_ask_ && frame > 0 && idle && fresh_at_ != frame && (!brain_->only_asked || brain_->asked())) {
            // right after an order the chance is a burst's (players: 50% in the next 10 frames, 34% in the 10 after):
            // counted once, never multiplied (12-22: it made a commander queue without end); quiet time is multiplied
            // what the build menu greys out: all of it before the first look, then again every 10 s, a part at each look (12-26: all 3,000 pairs at once
            // took 1.5 to 3.4 ms of one frame)
            if (!off_next_ && (!brain_->off || frame - off_at_ >= 300)) off_next_ = std::make_shared<std::set<std::pair<int, int>>>(), off_from_ = 0;
            if (off_next_)
                for (size_t n = 0; off_from_ < v_.opts.size() && (n < 200 || !brain_->off); n++, off_from_++) {
                    const auto& [b, d] = v_.opts[off_from_];
                    if (writer_.blocked(b, d)) off_next_->insert({b, d});
                }
            if (off_next_ && off_from_ >= v_.opts.size()) {
                auto s = std::move(off_next_);
                off_next_.reset();
                std::set<int> types;
                for (const auto& p : *s) types.insert(p.second);
                if (!brain_->off || *brain_->off != *s) e_.log("switched off by the game: %d kinds of unit", (int)types.size());
                brain_->off = s;
                off_at_ = frame;
            }
            FrameCost::took(FrameCost::OFF, tp);
            // with a longer gap a quiet look answers for all the frames since the last one began
            const int since = gap_ > 10 && asked_at_ >= 0 ? std::max(span_, std::min(frame - asked_at_, 2 * gap_)) : span_;
            asked_at_ = frame;
            brain_->start(v_, e_.team(), frame, again_ > 0, fresh ? 10 : since);
            look_frame_ = frame;
            next_ask_ = brain_->only_asked ? frame + 1 : frame + gap_;
        }
        brain_ms_ += ms_since(t2);
    }
    if (frame % 1800 == 0 && frame > 0) report("minute");
}

// Every 5 s the units are read into the maps, every 10 s the network looks at them; the seats of a big game some frames apart
void AI::point(int frame) {
    const int S = Pointer::STEP, q = frame - frame % S, late = 1 + e_.team() * 7 % 120;
    if (frame % S < late || q == pointer_at_ || q <= 0) return;
    pointer_at_ = q;
    pointer_->step(v_, q, q % (2 * S) == 0);
    if (q % 1800) return;
    float g[3] = {-1, -1, 0}, a[3] = {-1, -1, 0}, t[3] = {-1, -1, 0};
    int f = -1;
    if (pointer_->places(Pointer::GO, g, 1, &f) < 0) return;
    pointer_->places(Pointer::ATTACK, a, 1, &f), pointer_->places(Pointer::TROUBLE, t, 1, &f);
    const std::vector<float> n = pointer_->answer().nums;
    e_.log("pointer f%d of f%d: go %.0f,%.0f:%.2f attack %.0f,%.0f:%.2f trouble %.0f,%.0f:%.2f forward %.2f trade %.2f fight %.2f hurt %.2f; game thread worst %.2f ms, network %.1f ms a look",
           frame, f, g[0], g[1], g[2], a[0], a[1], a[2], t[0], t[1], t[2], n[0], n[1], n[2], n[3], pointer_->game_most, pointer_->net_ms / std::max(pointer_->looks, 1));
}

void AI::start_brain() {
    std::string dir;
    if (const char* d = e_.cb->SkirmishAI_Info_getValueByKey(e_.id, "dataDir")) dir = d;
    std::string model = e_.option("model", (dir + "/model").c_str());
    std::string ort = e_.option("ort_lib", (dir + "/onnxruntime.dll").c_str());
    auto b = std::make_unique<Brain>();
    std::string err;
    // decisions in flight at once. 1: each look sees the order before it, as every training moment does (12-21 review:
    // overlapping looks cannot see each other's orders and may give the same one twice); more only once measured
    const int threads = std::max(1, std::atoi(e_.option("think_threads", "1").c_str()));
    // processor threads per decision, by how many players share the machine unless the option says: 4 in a 1v1 on 16
    // threads, 1 from a 4v4 up (12-22: at 10x a 1v1 looked every 63 frames with 1, every 35 with 4)
    const int players = std::max(2, e_.cb->Game_getTeams(e_.id) - 1);    // the last team is Gaia
    int cores = std::atoi(e_.option("think_cores", "0").c_str());
    // quiet looks (three of four end in no order) come every 10 frames, as trained; with many players on the machine every 20, each answering for both
    // (12-26: five of ours took 4.4 of the host's 8 cores). After an order the next look comes at once either way
    gap_ = std::clamp(std::atoi(e_.option("look_gap", "0").c_str()), 0, 60);
    if (gap_ < 10) gap_ = players > 4 ? 20 : 10;
    if (cores <= 0) cores = std::clamp((int)std::thread::hardware_concurrency() / (2 * players), 1, 4);
    if (!b->init(v_, model, ort, seed_, threads, cores, err)) {
        e_.log("NETWORK NOT LOADED (%s): model %s, onnxruntime %s; this seat gives no orders", err.c_str(),
               model.c_str(), ort.c_str());
        return;
    }
    // with more than 4 players: a fifth of the host's processor threads think at once, for all seats together (3 on 8 cores of 2)
    b->at_once = std::clamp(std::atoi(e_.option("think_at_once", "0").c_str()), 0, 64);
    // Never more in a sped-up game either: each look reads the whole network, 45 MB, and ten at once push the game's own data out of the processor's
    // memory: the same replay ran 12.6 times slower beside them, 1.3 beside three, and not at all beside ten that only counted (12-26, tools/crowd.py)
    if (b->at_once == 0 && players > 4) b->at_once = std::clamp((int)std::thread::hardware_concurrency() / 5, 1, 8);
    headless_ = no_screen();
    e_.log("%s", headless_ ? "no screen: a sped-up game waits for the thinking (option pace)" : "on a screen: the game never waits for the thinking");
    b->hide_history = (float)std::atof(e_.option("hide_history", "0").c_str());
    if (b->hide_history > 0) e_.log("%.0f%% of looks without its own last orders", 100 * b->hide_history);
    const double share = std::atof(e_.option("place_keep", "0.95").c_str());
    if (share > 0 && share < 1) {
        b->keep_places(share);
        e_.log("places drawn from the likeliest %.0f%% of the chance", 100 * share);
    }
    const double temper = std::min(4.0, std::max(0.1, std::atof(e_.option("temper", "1").c_str())));
    if (temper != 1) {
        b->set_temper(temper);
        e_.log("what and where at temperature %.2f", temper);
    }
    const double unlikely = std::atof(e_.option("unlikely", "1").c_str());
    if (unlikely > 0) {
        b->drop_unlikely(unlikely);
        e_.log("choices far less likely than the best one left out (%.1f)", unlikely);
    }
    // another AI runs the base and this one the army (12-25, for a watch game): orders go only to finished units that move, carry a
    // weapon and build nothing (so not the commander). By stats, never by name
    if (std::atoi(e_.option("army_only", "0").c_str()) != 0) {
        auto s = std::make_shared<std::set<int>>();
        for (int d = 1; d < (int)reader_.defs().size(); d++)
            if (e_.cb->UnitDef_getSpeed(e_.id, d) > 0 && reader_.defs()[d].mobile && !reader_.defs()[d].lab && !e_.cb->UnitDef_isBuilder(e_.id, d) &&
                e_.cb->UnitDef_getBuildSpeed(e_.id, d) <= 0 && e_.cb->UnitDef_getWeaponMounts(e_.id, d) > 0)
                s->insert(d);
        e_.log("ARMY ONLY: orders to %zu unit types, the rest is another AI's", s->size());
        b->only = s;
    }
    b->only_asked = std::atoi(e_.option("advise_only", "0").c_str()) != 0;
    if (b->only_asked) e_.log("ADVICE ONLY: it answers another AI's questions and gives no orders");
    brain_ = std::move(b);
    // which one it is, for a game with many AIs: the lane, and the run and save its model came from (source.txt, by native_deploy)
    std::string from;
    std::ifstream(model + "/source.txt") >> from;
    std::vector<std::string> at;
    for (size_t i = 0, j; i < from.size(); i = j + 1) {
        j = std::min(from.find_first_of("/\\", i), from.size());
        at.push_back(from.substr(i, j - i));
    }
    const char* lane = e_.cb->SkirmishAI_Info_getValueByKey(e_.id, "version");
    hello_ = std::string("I am BARLearned ") + (lane ? lane : "?") + (at.size() >= 3 ? ", " + at[at.size() - 3] + " " + at.back() : "") + ", team " + std::to_string(e_.team());
    e_.log("network loaded: model %s, seed %llu, %d thinking threads, %d cores each", model.c_str(), (unsigned long long)seed_, threads, cores);
}

void AI::report(const char* when) {
    const Brain::Stats s = brain_ ? brain_->snapshot() : Brain::Stats{};
    e_.log("%s f%d: reader %.3f ms/frame, brain step %.3f ms on the game thread; decisions %d (acted %d, dropped %d, "
           "busy %d), net %.1f ms each, work %.1f ms, in line %.1f ms; orders taken %d, refused %d; writer sent %d refused %d, extractors snapped %d, not sent (spot taken) %d; "
           "look to answer %.1f frames, most %d, game held back %.0f s",
           when, e_.frame(), reads_ ? read_ms_ / reads_ : 0.0, steps_ ? brain_ms_ / steps_ : 0.0, s.decisions, s.acted,
           s.dropped, s.busy, s.decisions ? s.ms_net / s.decisions : 0.0, s.decisions ? s.ms_work / s.decisions : 0.0, s.decisions ? s.ms_line / s.decisions : 0.0, sent_, refused_, writer_.sent(),
           writer_.refused(), writer_.snapped(), writer_.spot_taken(), thinks_ ? think_frames_ / thinks_ : 0.0, think_most_, pace_ms_ / 1000);
    const FrameCost::Minute& m = FrameCost::last;
    e_.log("%s game thread, all seats of this build together, the last whole minute: worst frame %.1f ms (f%d), average %.2f ms, frames over 4 / 8 / 16 / 33 ms: %d / %d / %d / %d of %d; the whole game thread: average %.2f ms, worst %.1f; %d units known", when,
           m.worst, m.worst_at, m.frames ? m.sum / m.frames : 0.0, m.over[0], m.over[1], m.over[2], m.over[3], m.frames, m.frames ? m.all / m.frames : 0.0, m.all_worst, (int)reader_.known());
    const double* w = FrameCost::part_last;
    e_.log("%s the worst of one seat in one frame, by part: waiting %.1f ms, reading the game %.1f, helpers %.1f, sending orders %.1f, what is switched off %.1f", when,
           w[FrameCost::WAIT], w[FrameCost::READ], w[FrameCost::HELP], w[FrameCost::SEND], w[FrameCost::OFF]);
    e_.log("%s helpers: %d factories on hold position, %d nano turrets set to work, %d guards taken out of queues, %d "
           "finished buildings taken out, %d labs and nanos on low priority, %d times a nano turret put back to work, %d builders guard the lab they built, %d repairs by idle builders, %d nano turrets sent to a new one",
           when, client_.held, client_.nanos, client_.guards, client_.cleaned, client_.low, client_.again, client_.lab_guards, client_.repairs, client_.nano_first);
}

void AI::dump(int frame) {
    std::string path = dump_dir_ + "/team" + std::to_string(e_.team()) + "_f" + std::to_string(frame) + ".bla";
    std::string err;
    if (save_arrays(path, view_to_arrays(v_), err))
        e_.log("dump %s: %lld unit rows, reader %.3f ms/frame", path.c_str(), (long long)v_.units.rows(),
               reads_ ? read_ms_ / reads_ : 0.0);
    else
        e_.log("dump failed: %s", err.c_str());
}

}  // namespace bl
