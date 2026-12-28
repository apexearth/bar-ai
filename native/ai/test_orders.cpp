// TEST ONLY: see test_orders.h. Unit names below are deliberate and limited to this file.
#include "test_orders.h"

#include <algorithm>
#include <cmath>
#include <cstdlib>
#include <sstream>

namespace bl {

int TestOrders::def_named(const std::string& name) const { return e_.cb->getUnitDefByName(e_.id, name.c_str()); }

std::string TestOrders::name_of(int unit) const {
    int d = e_.cb->Unit_getDef(e_.id, unit);
    const char* n = d > 0 ? e_.cb->UnitDef_getName(e_.id, d) : nullptr;
    return n ? n : "";
}

bool TestOrders::finished(int unit) const {
    return e_.cb->Unit_getDef(e_.id, unit) > 0 && !e_.cb->Unit_isBeingBuilt(e_.id, unit);
}

// a buildable place near (x, z), as the engine finds it; params x, y, z, facing
void TestOrders::site(int def, float x, float z, std::vector<float>& out, int facing) const {
    float p[3] = {x, e_.cb->Map_getElevationAt(e_.id, x, z), z}, q[3] = {x, 0, z};
    if (!e_.cb->Map_isPossibleToBuildAt(e_.id, def, p, facing))
        e_.cb->Map_findClosestBuildSite(e_.id, def, p, 600, 2, facing, q);
    else
        q[0] = p[0], q[2] = p[2];
    out = {q[0], e_.cb->Map_getElevationAt(e_.id, q[0], q[2]), q[2], (float)facing};
}

std::vector<Order> TestOrders::given_list(int frame) {
    std::vector<Order> out;
    if (list_.empty() || frame < 95) return out;      // the game's own commander is taken away at 90
    int com = -1;
    for (int u : e_.friendly()) {
        std::string n = name_of(u);
        if (e_.cb->Unit_getTeam(e_.id, u) == e_.team() && n.size() > 3 && n.compare(n.size() - 3, 3, "com") == 0) com = u;
    }
    if (com < 0 || com == listed_) return out;
    if (com != com_) com_ = com, listed_at_ = frame;      // new: its list a second after it came
    if (frame < listed_at_ + 30) return out;
    listed_ = com;
    size_t from = 0;                                      // the lists in turn, '#' between them
    for (int i = 0; i < given_; i++) from = std::min(list_.size(), list_.find('#', from) == std::string::npos ? list_.size() : list_.find('#', from) + 1);
    given_++;
    const std::string mine = list_.substr(from, list_.find('#', from) == std::string::npos ? std::string::npos : list_.find('#', from) - from);
    float x, z;
    e_.pos(com, x, z);
    std::stringstream groups(mine);
    std::string g;
    while (std::getline(groups, g, '|')) {
        std::stringstream s(g);
        std::vector<std::string> f;
        std::string w;
        while (std::getline(s, w, ':')) f.push_back(w);
        if (f.size() < 6) continue;
        const int def = def_named(f[0]), n = std::atoi(f[1].c_str());
        if (def <= 0) continue;
        for (int i = 0; i < n; i++) {
            const float px = x + (float)std::atof(f[2].c_str()) + i * (float)std::atof(f[4].c_str());
            const float pz = z + (float)std::atof(f[3].c_str()) + i * (float)std::atof(f[5].c_str());
            Order o;
            o.units = {com};
            o.cmd = -def;
            o.mods = out.empty() ? 0 : 1;
            site(def, px, pz, o.params);
            out.push_back(o);
        }
    }
    return out;
}

std::vector<Order> TestOrders::step(const View& v, const Reader& r, int frame) {
    std::vector<Order> out;
    if (drill_) return list_.empty() ? out : given_list(frame);
    const int team = e_.team();
    std::vector<int> mine;
    for (int u : e_.friendly())
        if (e_.cb->Unit_getTeam(e_.id, u) == team) mine.push_back(u);
    if (com_ < 0) {
        for (int u : mine) {
            std::string n = name_of(u);
            if (n.size() > 3 && n.compare(n.size() - 3, 3, "com") == 0) {
                com_ = u;
                side_ = n.substr(0, 3);
                e_.pos(u, sx_, sz_);
                dir_ = sx_ < v.size_x / 2 ? 1.0f : -1.0f;
            }
        }
        if (com_ < 0) return out;
    }
    auto order = [&](int unit, int cmd, int mods, std::vector<float> params) {
        Order o;
        o.units = {unit};
        o.cmd = cmd;
        o.mods = mods;
        o.params = std::move(params);
        out.push_back(o);
    };
    std::vector<float> p;
    if (frame == 30) {
        // a build at the nearest metal spot, then two builds queued behind it (shift)
        float bx = sx_, bz = sz_, best = 1e18f;
        for (int64_t i = 0; i < v.spots.rows(); i++) {
            float dx = v.spots.at(i, 0) - sx_, dz = v.spots.at(i, 1) - sz_;
            if (dx * dx + dz * dz < best) best = dx * dx + dz * dz, bx = v.spots.at(i, 0), bz = v.spots.at(i, 1);
        }
        int mex = def_named(side_ + "mex");
        site(mex, bx, bz, p);
        order(com_, -mex, 0, p);
        int solar = def_named(side_ + "solar");
        site(solar, sx_ + 160 * dir_, sz_ - 120, p);
        order(com_, -solar, 1, p);
        int lab = def_named(side_ + "lab");
        site(lab, sx_ + 320 * dir_, sz_, p, dir_ > 0 ? 1 : 3);
        order(com_, -lab, 1, p);
    } else if (frame == 60) {
        // insert an energy storage at the queue's front: CMD_INSERT (1) with alt, [0, -defid, 0, x, y, z, facing]
        int store = def_named(side_ + "estor");
        site(store, sx_ - 120 * dir_, sz_ + 120, p);
        order(com_, 1, 4, {0, (float)-store, 0, p[0], p[1], p[2], p[3]});
        // and the same for a wind turbine: blocked by the game on a low-wind map (the writer should say BLOCKED)
        int win = def_named(side_ + "win");
        site(win, sx_ - 120 * dir_, sz_ + 240, p);
        order(com_, 1, 5, {0, (float)-win, 0, p[0], p[1], p[2], p[3]});
    } else if (frame == 120) {
        int rad = def_named(side_ + "rad");
        site(rad, sx_, sz_ + 200, p);
        order(com_, -rad, 1, p);
    }
    if (!reclaimed_ && frame >= 90 && frame % 30 == 0) {
        // once a feature worth metal exists (some maps have none until a wreck): reclaim the nearest, by the
        // guarding constructor if there is one (else queued on the commander). The target is max_units + feature id.
        float best = 1e18f;
        int fid = -1;
        for (int64_t i = 0; i < v.feats.rows(); i++) {
            const float* f = v.feats.row(i);
            if (f[3] <= 0 || f[6] < 1e9f) continue;
            float d = (f[1] - sx_) * (f[1] - sx_) + (f[2] - sz_) * (f[2] - sz_);
            if (d < best) best = d, fid = (int)f[0];
        }
        if (fid >= 0) {
            order(guard_ >= 0 ? guard_ : com_, 90, guard_ >= 0 ? 0 : 1, {(float)(r.max_units() + fid)});
            reclaimed_ = true;
        }
    }
    // the lab, once built: two constructors (the second queued x5 with shift)
    if (lab_ < 0)
        for (int u : mine)
            if (name_of(u) == side_ + "lab" && finished(u)) lab_ = u;
    if (lab_ >= 0 && !lab_ordered_) {
        lab_ordered_ = true;
        int ck = def_named(side_ + "ck");
        order(lab_, -ck, 0, {});
        order(lab_, -ck, 1, {});
    }
    // the first constructor guards the commander (a unit target); the second walks to the far side of the map, puts
    // a radar tower short of it, then walks on into whatever is there
    for (int u : mine) {
        if (u == guard_ || u == scout_ || name_of(u) != side_ + "ck" || !finished(u)) continue;
        if (guard_ < 0) {
            guard_ = u;
            // a nano turret beside the lab first, for the test below (behind a guard it would never come)
            float lx, lz;
            e_.pos(lab_, lx, lz);
            int nano = def_named(side_ + "nanotc");
            site(nano, lx - 60 * dir_, lz + 140, p);
            order(u, -nano, 0, p);
            site(nano, lx - 60 * dir_, lz + 220, p);      // a second one: the first must turn to it (nanos_to)
            order(u, -nano, 1, p);
            order(u, 25, 1, {(float)com_});
        } else if (scout_ < 0) {
            scout_ = u;
            float fx = v.size_x - sx_, fz = v.size_z - sz_;
            float ax = sx_ + (fx - sx_) * 0.6f, az = sz_ + (fz - sz_) * 0.6f;
            order(u, 10, 0, {ax, e_.cb->Map_getElevationAt(e_.id, ax, az), az});
            int rad = def_named(side_ + "rad");
            site(rad, sx_ + (fx - sx_) * 0.75f, sz_ + (fz - sz_) * 0.75f, p);
            order(u, -rad, 1, p);
            order(u, 10, 1, {fx, e_.cb->Map_getElevationAt(e_.id, fx, fz), fz});
        }
    }
    // the nano turret: a repair it can reach, which is over at once (it must go back to its fight order), then a guard far
    // out of its reach (the writer must refuse it, -108, and the fight order must stay)
    if (nano_ < 0)
        for (int u : mine)
            if (name_of(u) == side_ + "nanotc" && finished(u)) nano_ = u, nano_at_ = frame;
    if (nano_ >= 0) {
        const int t = frame - nano_at_;
        if (t == 90 || t == 400) {
            float nx, nz, best = t == 90 ? 1e18f : -1.0f;
            e_.pos(nano_, nx, nz);
            int who = -1;
            for (int u : mine) {        // the nearest finished building; then whatever of ours is farthest away
                if (u == nano_ || !finished(u) || (t == 90 && e_.cb->UnitDef_isAbleToMove(e_.id, e_.cb->Unit_getDef(e_.id, u)))) continue;
                float x, z;
                e_.pos(u, x, z);
                const float d = std::hypot(x - nx, z - nz);
                if (t == 90 ? d < best : d > best) best = d, who = u;
            }
            if (who >= 0) {
                e_.log("test nano f%d (+%d): %s on %s, %.0f away, reach %.0f", frame, t, t == 90 ? "repair" : "guard", name_of(who).c_str(), best,
                       e_.cb->UnitDef_getBuildDistance(e_.id, e_.cb->Unit_getDef(e_.id, nano_)));
                order(nano_, t == 90 ? 40 : 25, 16, {(float)who});
            }
        }
        if (t == 30 || t == 100 || t == 390 || t == 460) {
            const int n = e_.cb->Unit_getCurrentCommands(e_.id, nano_);
            e_.log("test nano f%d (+%d): %d orders, current %d (16 = its fight order)", frame, t, n, n > 0 ? e_.cb->Unit_CurrentCommand_getId(e_.id, nano_, 0) : -1);
        }
    }
    return out;
}

}  // namespace bl
