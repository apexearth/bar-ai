// What a player's own game client does for them without being asked, done here for the AI's seat, which has no client.
// (12-22, results/opening/2026-12-22-bug-hunt.md) BAR ships these widgets switched on, so strong players' recordings are
// full of their effects, while their orders are left out of the training as nobody's choice (examples.generated,
// tidy_removes). Without them our nano turrets stood idle, our army was on maneuver instead of hold position, and
// everything queued behind a guard waited for ever. Each is the widget's own rule; the network can overrule any of
// them, as a player can. None is written to the order history, as in training.
//   cmd_fac_holdposition    a new land factory is set to hold position; what it builds takes that over
//   unit_immobile_builder   a new nano turret gets maneuver and a fight order beside it: it helps, repairs, reclaims
//                           and again whenever it has nothing left to do (12-22: one repair job left it idle for good)
//   unit_idle_guard         a builder that has just built a lab and has nothing else to do guards it
//   unit_auto_repair_idle_builders  a builder with nothing to do repairs what is damaged near it, then walks back (12-23)
//   cmd_nanoturrets_assist_priority  nano turrets first help to build a nano turret just started in their reach (12-23)
//   cmd_factory_guard_pref  a new factory's builders guard it when they come out with no orders
//   a player's saved fly/land goes to every new plane of the type; the network's last choice for the type is that (12-25, examples.saved_fly)
//   cmd_guard_remove        an order added with shift takes guards and patrols out of a builder's queue: they never end
//   unit_builder_priority   labs and nano turrets on low build priority: when metal or energy runs out they wait first
//   unit_clean_builder_queue  a finished building is taken out of the other builders' queues
#pragma once
#include <algorithm>
#include <climits>
#include <cmath>
#include <cstring>
#include <unordered_map>
#include <vector>

#include "ExternalAI/Interface/AISCommands.h"
#include "engine.h"
#include "reader.h"

namespace bl {

class Client {
public:
    Client(const Engine& e, Reader& r) : e_(e), r_(r) {}
    bool on = true;
    int repairs = 0, nano_first = 0;  // repairs idle builders took up, nano turrets sent to a new nano turret
    int again = 0, lab_guards = 0;    // nano turrets put back to work, builders set to guard the lab they built
    int flies = 0;                    // new planes given their type's fly/land
    int held = 0, nanos = 0, guards = 0, cleaned = 0, low = 0;    // how often each acted, for the log

    void created(int u) {
        if (!on) return;
        auto cb = e_.cb;
        const int id = e_.id, d = cb->Unit_getDef(id, u);
        if (d <= 0 || d >= (int)r_.defs().size() || cb->Unit_getTeam(id, u) != e_.team()) return;
        if (r_.defs()[d].lab) {
            if (!airfactory(d)) {
                give(u, MOVE_STATE, {0}, 0);
                r_.set_move(u, 0);
                held++;
            }
            give(u, FACTORY_GUARD, {1}, 0);
            give(u, PRIORITY, {0}, 0);
            low++;
        } else if (cb->UnitDef_isBuilder(id, d) && !cb->UnitDef_isAbleToMove(id, d)) {
            give(u, MOVE_STATE, {1}, 0);
            r_.set_move(u, 1);
            help_near(u);
            nanos++;
            give(u, PRIORITY, {0}, 0);
            low++;
            nanos_to(u);
        } else if (auto f = fly_.find(d); f != fly_.end()) {
            give(u, 145, {f->second}, 0);
            r_.set_fly(u, f->second == 0 ? 1.0f : 0.0f);
            flies++;
        }
    }

    // the network set unit u to fly (0) or land (1) when idle: so do the next ones of its type
    void set_fly(int u, float v) {
        const int d = e_.cb->Unit_getDef(e_.id, u);
        if (d > 0 && e_.cb->UnitDef_isAbleToFly(e_.id, d)) fly_[d] = v;
    }

    // the engine says unit u has nothing left to do
    void idle(int u) {
        if (!on) return;
        auto cb = e_.cb;
        const int id = e_.id, d = cb->Unit_getDef(id, u);
        if (d <= 0 || d >= (int)r_.defs().size() || r_.defs()[d].lab || cb->Unit_getTeam(id, u) != e_.team() ||
            !cb->UnitDef_isBuilder(id, d))
            return;
        if (!cb->UnitDef_isAbleToMove(id, d)) {
            if (cb->Unit_isBeingBuilt(id, u)) return;
            help_near(u);
            again++;
            return;
        }
        still(u);
        auto it = built_.find(u);
        if (it == built_.end()) return;
        const auto lab = it->second;
        built_.erase(it);
        if (e_.frame() - lab.second > 60 || cb->Unit_getCurrentCommands(id, u) > 0 || cb->Unit_getDef(id, lab.first) <= 0) return;
        give(u, GUARD, {(float)lab.first}, SHIFT);
        lab_guards++;
    }

    void finished(int u) {
        if (!on) return;
        built_lab(u);
        auto cb = e_.cb;
        const int id = e_.id, d = cb->Unit_getDef(id, u);
        if (d > 0 && cb->Unit_getTeam(id, u) == e_.team() && cb->Unit_getCurrentCommands(id, u) == 0) still(u);
        if (d <= 0 || d >= (int)r_.defs().size() || !r_.defs()[d].statik || cb->Unit_getTeam(id, u) != e_.team()) return;
        float x, z;
        e_.pos(u, x, z);
        for (int b : e_.ids(cb->getTeamUnits)) {
            const int bd = cb->Unit_getDef(id, b);
            if (b == u || bd <= 0 || !cb->UnitDef_isBuilder(id, bd)) continue;
            for (int i = std::min(cb->Unit_getCurrentCommands(id, b), 32) - 1; i >= 0; i--) {
                float p[8];
                if (cb->Unit_CurrentCommand_getId(id, b, i) != -d || cb->Unit_CurrentCommand_getParams(id, b, i, p, 8) < 3)
                    continue;
                if ((p[0] - x) * (p[0] - x) + (p[2] - z) * (p[2] - z) > 25) continue;
                give(b, REMOVE, {(float)cb->Unit_CurrentCommand_getTag(id, b, i)}, 0);
                cleaned++;
                break;
            }
        }
    }

    // the network gives unit u an order (not a state): its automatic repair and walk home are over (releaseBuilder)
    void ordered(int u, int cmd) {
        if (cmd == MOVE_STATE || cmd == 45 || cmd == 115 || cmd == 145 || cmd == REMOVE) return;
        idle_.erase(u);
        auto it = busy_.find(u);
        if (it == busy_.end()) return;
        const float tag = tag_of(u, MOVE, 0, it->second);
        busy_.erase(it);
        if (tag >= 0) give(u, REMOVE, {tag}, 0);
    }

    // every 30 frames, the widget's own pace
    void tick(int frame) {
        if (!on || frame % 30 != 0) return;
        auto cb = e_.cb;
        const int id = e_.id;
        for (auto it = busy_.begin(); it != busy_.end();) {
            const int u = it->first;
            Job& j = it->second;
            if (cb->Unit_getDef(id, u) <= 0 || cb->Unit_getTeam(id, u) != e_.team()) {
                it = busy_.erase(it);
                continue;
            }
            const float rep = tag_of(u, REPAIR, j.target, j);
            if (rep < 0) {
                if (frame - j.frame >= 75 && tag_of(u, MOVE, 0, j) < 0) {
                    const bool none = cb->Unit_getCurrentCommands(id, u) == 0;
                    it = busy_.erase(it);       // before still(), which takes u out of busy_ too: the other way round it was freed twice (12-25, crashed an online game)
                    if (none) still(u);
                    continue;
                }
            } else if (!j.home_now) {
                const int td = cb->Unit_getDef(id, j.target);
                if (td <= 0 || cb->Unit_getHealth(id, j.target) >= cb->Unit_getMaxHealth(id, j.target) || reclaimed(j.target) ||
                    leaves(j.target, j.x, j.z, leash(u) + cb->UnitDef_getRadius(id, td))) {
                    j.home_now = true;
                    ++it;                       // past it before the order: should the engine answer at once, u may leave busy_
                    give(u, REMOVE, {rep}, 0);
                    continue;
                }
            }
            ++it;
        }
        for (auto it = idle_.begin(); it != idle_.end();) {
            const int u = it->first;
            if (cb->Unit_getDef(id, u) <= 0 || cb->Unit_getTeam(id, u) != e_.team() || cb->Unit_getCurrentCommands(id, u) > 0) {
                it = idle_.erase(it);
                continue;
            }
            if (cb->Unit_isBeingBuilt(id, u) || cb->Unit_isCloaked(id, u)) {
                ++it;
                continue;
            }
            const Job h = it->second;
            const float reach = leash(u);
            float at[3] = {h.x, h.y, h.z}, best = 1e18f;
            int ids[256], pick = -1;
            const int n = cb->getFriendlyUnitsIn(id, at, reach + 200, false, ids, 256);
            for (int k = 0; k < n; k++) {
                const int c = ids[k], cd = cb->Unit_getDef(id, c);
                if (c == u || cd <= 0 || cb->Unit_isBeingBuilt(id, c)) continue;
                const float hp = cb->Unit_getHealth(id, c);
                if (hp <= 0 || hp >= cb->Unit_getMaxHealth(id, c)) continue;
                float x, z;
                e_.pos(c, x, z);
                const float d2 = (x - h.x) * (x - h.x) + (z - h.z) * (z - h.z);
                if (d2 < best && !leaves(c, h.x, h.z, reach + cb->UnitDef_getRadius(id, cd)) && !reclaimed(c)) best = d2, pick = c;
            }
            if (pick < 0) {
                ++it;
                continue;
            }
            Job j = h;
            j.target = pick;
            j.frame = frame;
            it = idle_.erase(it);
            busy_[u] = j;
            repairs++;
            give(u, REPAIR, {(float)pick}, INTERNAL | SHIFT);
            give(u, MOVE, {h.x, h.y, h.z}, INTERNAL | SHIFT);
        }
    }

    // before an order with shift is given to unit u (not a state, stop, insert, remove or wait: those do not queue)
    void queueing(int u, int cmd, const std::vector<float>& params) {
        if (!on || (cmd >= 0 && (cmd <= 6 || cmd == MOVE_STATE || cmd == 45 || cmd == 115 || cmd == 145))) return;
        auto cb = e_.cb;
        const int id = e_.id, d = cb->Unit_getDef(id, u);
        if (d <= 0 || d >= (int)r_.defs().size() || r_.defs()[d].lab || !cb->UnitDef_isBuilder(id, d) ||
            !cb->UnitDef_isAbleToRepair(id, d))
            return;
        std::vector<float> tags;
        bool cancelled = cmd != GUARD && cmd != PATROL, reach = cmd == PATROL;
        for (int i = cb->Unit_getCurrentCommands(id, u) - 1; i >= 0; i--) {
            const int q = cb->Unit_CurrentCommand_getId(id, u, i);
            if (q != GUARD && q != PATROL) continue;
            float p[8];
            const int n = cb->Unit_CurrentCommand_getParams(id, u, i, p, 8);
            if (!cancelled && same(params, p, n)) cancelled = true;      // the engine itself takes this one out
            else if (!reach || q != PATROL) {
                reach = false;
                tags.push_back((float)cb->Unit_CurrentCommand_getTag(id, u, i));
            }
        }
        if (tags.empty()) return;
        guards += (int)tags.size();
        give(u, REMOVE, tags, 0);
    }

private:
    struct Job { float x = 0, y = 0, z = 0; int target = -1, frame = 0; bool home_now = false; };
    std::unordered_map<int, float> fly_;            // plane type -> its fly/land as the network last set it
    std::unordered_map<int, Job> idle_, busy_;      // builders with nothing to do, and on an automatic repair: where they stood

    void still(int u) {
        auto cb = e_.cb;
        const int id = e_.id, d = cb->Unit_getDef(id, u);
        if (d <= 0 || d >= (int)r_.defs().size() || r_.defs()[d].lab || !cb->UnitDef_isBuilder(id, d) || !cb->UnitDef_isAbleToMove(id, d) ||
            !(cb->UnitDef_isAbleToAssist(id, d) || cb->UnitDef_isAbleToResurrect(id, d)))
            return;
        float p[3] = {0, 0, 0};
        cb->Unit_getPos(id, u, p);
        Job j;
        j.x = p[0], j.y = p[1], j.z = p[2];
        idle_[u] = j;
        busy_.erase(u);
    }
    // its build range and what its move state adds: hold 0, maneuver 110, roam 210
    float leash(int u) const {
        const float m = r_.move_of(u);
        return e_.cb->UnitDef_getBuildDistance(e_.id, e_.cb->Unit_getDef(e_.id, u)) + (m <= 0 ? 0.f : m < 2 ? 110.f : 210.f);
    }
    // out of this circle now or a second from now
    bool leaves(int t, float x, float z, float r) const {
        float p[3] = {0, 0, 0}, v[3] = {0, 0, 0};
        e_.cb->Unit_getPos(e_.id, t, p);
        e_.cb->Unit_getVel(e_.id, t, v);
        const float a = p[0] - x, b = p[2] - z, c = a + v[0] * 30, d = b + v[2] * 30;
        return a * a + b * b > r * r || c * c + d * d > r * r;
    }
    bool reclaimed(int t) const {       // one of ours is taking it apart
        auto cb = e_.cb;
        for (int b : e_.ids(cb->getTeamUnits)) {
            float p[8] = {0};
            if (cb->Unit_getCurrentCommands(e_.id, b) > 0 && cb->Unit_CurrentCommand_getId(e_.id, b, 0) == 90 &&
                cb->Unit_CurrentCommand_getParams(e_.id, b, 0, p, 8) == 1 && (int)p[0] == t)
                return true;
        }
        return false;
    }
    // the tag of u's automatic order `cmd` (a repair of `target`, or the walk to j's place), -1 if it has none
    float tag_of(int u, int cmd, int target, const Job& j) const {
        auto cb = e_.cb;
        const int id = e_.id, n = std::min(cb->Unit_getCurrentCommands(id, u), 64);
        for (int i = 0; i < n; i++) {
            if (cb->Unit_CurrentCommand_getId(id, u, i) != cmd || !(cb->Unit_CurrentCommand_getOptions(id, u, i) & INTERNAL)) continue;
            float p[8] = {0};
            const int k = cb->Unit_CurrentCommand_getParams(id, u, i, p, 8);
            if (cmd == REPAIR ? k == 1 && (int)p[0] == target : k >= 3 && std::abs(p[0] - j.x) < 1 && std::abs(p[2] - j.z) < 1)
                return (float)cb->Unit_CurrentCommand_getTag(id, u, i);
        }
        return -1;
    }
    // nano turrets in reach of a new one: its repair at the front, when they are on their fight order or on a finished nano turret
    void nanos_to(int u) {
        auto cb = e_.cb;
        const int id = e_.id;
        float x, z;
        e_.pos(u, x, z);
        const float rad = cb->UnitDef_getRadius(id, cb->Unit_getDef(id, u));
        for (int b : e_.ids(cb->getTeamUnits)) {
            const int d = cb->Unit_getDef(id, b);
            if (b == u || !nano(d) || cb->Unit_isBeingBuilt(id, b)) continue;
            float bx, bz;
            e_.pos(b, bx, bz);
            const float r = cb->UnitDef_getBuildDistance(id, d) + rad;
            if ((bx - x) * (bx - x) + (bz - z) * (bz - z) > r * r) continue;
            const int n = cb->Unit_getCurrentCommands(id, b), c0 = n > 0 ? cb->Unit_CurrentCommand_getId(id, b, 0) : -1,
                      c1 = n > 1 ? cb->Unit_CurrentCommand_getId(id, b, 1) : -1;
            float place = 0;
            if (n > 0 && c0 != FIGHT && c1 != FIGHT) {
                float p[8] = {0};
                if (c0 != REPAIR || n > 1 || cb->Unit_CurrentCommand_getParams(id, b, 0, p, 8) != 1) continue;
                const int t = (int)p[0], td = cb->Unit_getDef(id, t);
                if (!nano(td) || cb->Unit_isBeingBuilt(id, t) || cb->Unit_getHealth(id, t) < cb->Unit_getMaxHealth(id, t)) continue;
                place = 1;
            }
            give(b, INSERT, {place, (float)REPAIR, 0, (float)u}, ALT);
            nano_first++;
        }
    }
    bool nano(int d) const {
        return d > 0 && d < (int)r_.defs().size() && !r_.defs()[d].lab && e_.cb->UnitDef_isBuilder(e_.id, d) && !e_.cb->UnitDef_isAbleToMove(e_.id, d);
    }

    std::unordered_map<int, std::pair<int, int>> built_;     // builder -> the lab it was building when that was done, and when

    void help_near(int u) {
        auto cb = e_.cb;
        const int id = e_.id;
        float p[3] = {0, 0, 0};
        cb->Unit_getPos(id, u, p);
        const float hx = cb->Map_getWidth(id) * 4.0f, hz = cb->Map_getHeight(id) * 4.0f;     // half the map, elmos
        give(u, FIGHT, {p[0] + (p[0] > hx ? -50 : 50), p[1], p[2] + (p[2] > hz ? -50 : 50)}, META);
    }
    // who was building or helping to build this lab: its order ends a moment from now, and idle() follows
    void built_lab(int u) {
        auto cb = e_.cb;
        const int id = e_.id, d = cb->Unit_getDef(id, u);
        if (d <= 0 || d >= (int)r_.defs().size() || !r_.defs()[d].lab || cb->Unit_getTeam(id, u) != e_.team()) return;
        float x, z;
        e_.pos(u, x, z);
        for (int b : e_.ids(cb->getTeamUnits)) {
            const int bd = cb->Unit_getDef(id, b);
            if (bd <= 0 || bd >= (int)r_.defs().size() || r_.defs()[bd].lab || !cb->UnitDef_isBuilder(id, bd) ||
                !cb->UnitDef_isAbleToMove(id, bd) || !cb->UnitDef_isAbleToAssist(id, bd) || cb->Unit_getCurrentCommands(id, b) < 1)
                continue;
            float p[8] = {0};
            const int c = cb->Unit_CurrentCommand_getId(id, b, 0), n = cb->Unit_CurrentCommand_getParams(id, b, 0, p, 8);
            if ((c == -d && n >= 3 && (p[0] - x) * (p[0] - x) + (p[2] - z) * (p[2] - z) <= 2500) || (c == 40 && n == 1 && (int)p[0] == u))
                built_[b] = {u, e_.frame()};
        }
    }

    static constexpr int REMOVE = 2, PATROL = 15, FIGHT = 16, GUARD = 25, MOVE_STATE = 50, FACTORY_GUARD = 13921, PRIORITY = 34571;
    static constexpr int INSERT = 1, MOVE = 10, REPAIR = 40;
    static constexpr int META = 4, INTERNAL = 8, SHIFT = 32, ALT = 128;
    const Engine& e_;
    Reader& r_;

    static bool same(const std::vector<float>& a, const float* b, int n) {
        if (a.size() >= 3 && n >= 3) {
            const float x = a[0] - b[0], y = a[1] - b[1], z = a[2] - b[2];
            return x * x + y * y + z * z < 17.0f * 17.0f;       // CommandAI.cpp's cancel distance
        }
        return a.size() == 1 && n == 1 && a[0] == b[0];
    }
    bool airfactory(int d) const {
        auto cb = e_.cb;
        const int n = cb->UnitDef_getCustomParams(e_.id, d, nullptr, nullptr);
        if (n <= 0) return false;
        std::vector<const char*> k(n), v(n);
        cb->UnitDef_getCustomParams(e_.id, d, k.data(), v.data());
        for (int i = 0; i < n; i++)
            if (k[i] && !std::strcmp(k[i], "airfactory")) return true;
        return false;
    }
    void give(int u, int cmd, std::vector<float> params, int options) {
        SCustomUnitCommand c;
        c.unitId = u;
        c.groupId = -1;
        c.options = (short)options;
        c.timeOut = INT_MAX;
        c.cmdId = cmd;
        c.params = params.data();
        c.params_size = (int)params.size();
        e_.cb->Engine_handleCommand(e_.id, COMMAND_TO_ID_ENGINE, -1, COMMAND_UNIT_CUSTOM, &c);
    }
};

}  // namespace bl
