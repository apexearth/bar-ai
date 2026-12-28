#include "brain.h"

#include "work.h"

#include <algorithm>
#include <cmath>
#include <chrono>
#include <map>
#include <stdexcept>

#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

namespace bl {

// The network's work gives way to the game and its drawing (12-26: an online game with five of these kept 2.6 of the host's 8 cores busy at the game's own
// priority). Only while it works out an answer: never while it holds a lock the game may wait for.
struct GiveWay {
#ifdef _WIN32
    GiveWay() { SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_LOWEST); }
    ~GiveWay() { SetThreadPriority(GetCurrentThread(), THREAD_PRIORITY_NORMAL); }
#endif
};

// How many of the seats' looks are worked out at once, over all seats of this build: the host's processor time for thinking has a ceiling however many
// AIs play (12-26: eight of them would take most of 8 cores). In the order they came. A look that waits is answered for a longer span (Brain::start).
struct Turns {
    std::mutex m;
    std::condition_variable cv;
    std::deque<const void*> line;
    int busy = 0;
    bool take(const void* who, int most, const std::atomic<bool>& leave) {
        std::unique_lock<std::mutex> l(m);
        line.push_back(who);
        cv.wait(l, [&] { return leave || (line.front() == who && busy < most); });
        const bool ok = !leave;
        line.erase(std::find(line.begin(), line.end(), who));
        busy += ok;
        l.unlock();
        cv.notify_all();
        return ok;
    }
    void give() {
        { std::lock_guard<std::mutex> l(m); busy--; }
        cv.notify_all();
    }
};
static Turns turns;
struct Turn {
    const bool ok;
    Turn(const void* who, int most, const std::atomic<bool>& leave) : ok(most <= 0 || turns.take(who, most, leave)), held(ok && most > 0) {}
    ~Turn() { if (held) turns.give(); }
  private:
    const bool held;
};

static double now_ms() {
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

Brain::~Brain() {
    {
        std::lock_guard<std::mutex> l(m_);
        quit_ = true;
    }
    leave_ = true;
    { std::lock_guard<std::mutex> l(turns.m); }      // one about to wait has seen it, or waits already
    turns.cv.notify_all();
    cv_.notify_all();
    for (auto& w : workers_)
        if (w.joinable()) w.join();
}

bool Brain::init(const View& v, const std::string& model, const std::string& ort_lib, uint64_t seed, int threads,
                 int cores, std::string& err) {
    threads = std::max(1, threads);
    for (int i = 0; i < threads; i++) {
        nets_.push_back(std::make_unique<Net>());
        if (!nets_.back()->load(model, ort_lib, cores, err)) return false;
    }
    tk_.init(v);
    rng_.seed(seed);
    heights_ = v.heights;
    hnx_ = v.heights_nx;
    hnz_ = v.heights_nz;
    hstep_ = v.hstep > 0 ? v.hstep : 64;
    for (int i = 0; i < threads; i++) workers_.emplace_back([this, i] { run(i); });
    return true;
}

float Brain::height(float x, float z) const {
    if (hnx_ <= 0 || hnz_ <= 0) return 0.f;
    const int i = std::clamp((int)(x / hstep_), 0, hnx_ - 1), j = std::clamp((int)(z / hstep_), 0, hnz_ - 1);
    return heights_[(size_t)j * hnx_ + i];
}

void Brain::collect(std::vector<Order>& out) {
    std::lock_guard<std::mutex> l(m_);
    for (auto& o : done_) out.push_back(std::move(o));
    done_.clear();
}

void Brain::start(const View& v, int team, int frame, bool again, int span) {
    {
        std::lock_guard<std::mutex> l(m_);
        if (in_flight_ >= (int)workers_.size()) {    // every worker thinking: this step is skipped
            stats.busy++;
            return;
        }
    }
    // What the game shows is put into the network's words by the worker (12-26: on the game's own thread it was a hitch at every look). Until
    // that is done the View must stand still: the AI calls let_go() before it changes it. Everything drawn or read from here is taken now
    Job j;
    j.view = &v;
    j.team = team;
    j.span = span;
    j.again = again;
    j.frame = frame;
    j.off = off;
    std::uniform_real_distribution<float> U(0.f, 1.f);
    j.hide = hide_history > 0 && U(rng_) < hide_history;
    for (float& u : j.us) u = U(rng_);
    {
        std::lock_guard<std::mutex> l(m_);
        if (aim_ >= 0 && frame - aim_at_ < AIM_HOLD * FPS) {
            j.aim = aim_;
            j.aim_at = aim_at_;
        } else if (!aim_asked_) {
            aim_asked_ = true;
            j.aim_u = U(rng_);
        }
        if (adv_unit_ >= 0) j.adv_unit = adv_unit_, j.adv_where = adv_where_, adv_unit_ = -1, adv_where_ = false, adv_busy_ = true;
        jobs_.push_back(std::move(j));
        in_flight_++;
        reading_++;
    }
    cv_.notify_one();
}

void Brain::let_go() {
    std::unique_lock<std::mutex> l(m_);
    read_cv_.wait(l, [this] { return reading_ == 0 || quit_; });
}

// The worker's first part, with the View standing still.
void Brain::read(Job& j) {
    const View& v = *j.view;
    const int team = j.team, frame = j.frame;
    int nprev = 0;  // the team's orders so far, the ones sent this frame included: its history
    for (int64_t i = 0; i < v.orders.rows(); i++) nprev += (int)v.orders.at(i, 1) == team && v.orders.at(i, 0) <= frame;
    tk_.hide_history = j.hide;
    Tokens t = tk_.build(v, team, frame, nprev);
    j.tok = std::move(t.tok);
    j.tuid = std::move(t.tuid);
    j.glob = std::move(t.glob);
    j.qitem = std::move(t.qitem);
    std::map<int64_t, int> last;  // own units' types, from the rows of the last 20 s (buildings come every 10 s)
    for (int64_t i = v.units.rows() - 1; i >= 0 && v.units.at(i, 0) >= frame - 600; i--)
        if ((int)v.units.at(i, 3) == team && last.emplace((int64_t)v.units.at(i, 1), (int)v.units.at(i, 2)).second &&
            only && only->count((int)v.units.at(i, 2)) && v.units.at(i, 9) >= 1.f)      // its newest row: finished
            j.may.insert((int64_t)v.units.at(i, 1));
    j.unit_def.assign(last.begin(), last.end());
    if (j.aim >= 0) {
        j.glob[AIM_AT + j.aim] = 1.f;
        j.glob[AIM_AT + AIM_K] = (float)((frame - j.aim_at) / (double)FPS / AIM_HOLD);
        j.glob[AIM_AT + AIM_K + 1] = 1.f;
    }
    // "an order in the next 10 frames?" is what the chance to act means. A look that comes once in 60 frames stands for
    // six such questions: 1 - (1 - p)^6. The same draw, turned round (12-22: at 10x the AI stood still for a minute)
    if (j.span > 10) j.us[0] = (float)(1.0 - std::pow(1.0 - (double)j.us[0], 10.0 / j.span));
    if (j.again) j.us[0] = 0.f;    // whether to act was already drawn: yes
    if (only_asked) j.us[0] = 2.f;  // above every chance: no order
}

void Brain::run(int worker) {
    Net& net = *nets_[worker];
    for (;;) {
        Job j;
        {
            std::unique_lock<std::mutex> l(m_);
            cv_.wait(l, [this] { return !jobs_.empty() || quit_; });
            if (quit_) return;
            j = std::move(jobs_.front());
            jobs_.pop_front();
        }
        std::string err;
        const double r0 = now_ms(), w0 = work_ms();
        try {
            read(j);
        } catch (const std::exception& e) {
            err = e.what();
        }
        {
            std::lock_guard<std::mutex> l(m_);
            stats.ms_tokens += now_ms() - r0;
            reading_--;
        }
        read_cv_.notify_all();
        const double q0 = now_ms();
        auto turn = std::make_unique<Turn>(&net, at_once, leave_);
        const double t0 = now_ms();
        Decision d;
        Advice adv;
        adv.unit = j.adv_unit;
        adv.where = j.adv_where;
        Order o;
        bool ok = false, sent = false;
        try {       // short of memory: this look is lost, not the game (review 12-24)
        if (!turn->ok) throw std::runtime_error("the game is over");
        if (!err.empty()) throw std::runtime_error(err);
        const GiveWay low;
        std::map<int64_t, int> def_of(j.unit_def.begin(), j.unit_def.end());
        auto def = [&](int64_t uid) { auto it = def_of.find(uid); return it == def_of.end() ? 0 : it->second; };
        auto opts_of = [&](int64_t uid) { return tk_.option_stats(def(uid)); };
        auto qitem = [&](int64_t tu) {
            for (auto& [k, it] : j.qitem)
                if (k == tu) return it;
            return std::vector<float>();
        };
        net.closed = [&](int64_t uid, int i) {
            const int b = def(uid);
            const std::vector<int> o = tk_.options(b);
            return j.off && i < (int)o.size() && j.off->count({b, o[i]}) > 0;
        };
        if (only) net.may = [&](int64_t uid) { return j.may.count(uid) > 0; };
        net.prepare(j.tok, j.tuid);
        ok = net.decide(j.tok, j.tuid, j.glob, opts_of, j.us, d, err, j.aim_u, j.adv_unit >= 0 ? &adv : nullptr);
        if (adv.ok) {
            const std::vector<int> o = tk_.options(def(adv.unit));
            for (auto& w : adv.what) w.first = o[w.first];
        }
        sent = ok && d.act &&
                    Net::to_order(d, j.tuid, tk_.options(def(d.unit)), [this](float x, float z) { return height(x, z); },
                                  qitem, o);
        } catch (const std::exception& e) {
            ok = sent = false;
            err = e.what();
        }
        turn.reset();
        net.closed = nullptr;
        net.may = nullptr;
        std::lock_guard<std::mutex> l(m_);
        stats.decisions++;
        if (j.adv_unit >= 0) {
            adv.ok = adv.ok && ok;
            adv_busy_ = false;
            if (adv.where) {
                if (where_.size() > 500) where_.clear();
                where_[adv.unit] = {j.frame, std::move(adv)};
            } else {
                adv_ = std::move(adv), adv_frame_ = j.frame;
            }
        }
        if (j.aim_u >= 0) {
            aim_asked_ = false;
            if (ok && d.aim >= 0 && d.aim < AIM_K) aim_ = d.aim, aim_at_ = j.frame, aims_new_.push_back({j.frame, d.aim});
        }
        if (!ok) stats.failed++, stats.error = err;
        stats.ms_net += now_ms() - t0;
        stats.ms_line += t0 - q0;
        stats.ms_work += work_ms() - w0;
        if (d.act) stats.acted++;
        if (d.act && !sent) stats.dropped++;
        if (sent) done_.push_back(std::move(o));
        in_flight_--;
        idle_cv_.notify_all();
    }
}

void Brain::wait_idle() {
    std::unique_lock<std::mutex> l(m_);
    idle_cv_.wait(l, [this] { return in_flight_ == 0 || quit_; });
}

void Brain::wait_idle_until(std::chrono::steady_clock::time_point t) {
    std::unique_lock<std::mutex> l(m_);
    idle_cv_.wait_until(l, t, [this] { return in_flight_ == 0 || quit_; });
}

}  // namespace bl
