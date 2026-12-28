#include "writer.h"

#include <set>
#include <map>
#include <algorithm>
#include <climits>
#include <cmath>
#include <cstdlib>

#include "ExternalAI/Interface/AISCommands.h"
#include "../src/line.h"

namespace bl {

int Writer::engine_options(int mods) {
    int o = 0;
    if (mods & 1) o |= UNIT_COMMAND_OPTION_SHIFT_KEY;
    if (mods & 2) o |= UNIT_COMMAND_OPTION_CONTROL_KEY;
    if (mods & 4) o |= UNIT_COMMAND_OPTION_ALT_KEY;
    if (mods & 8) o |= 4;    // META_KEY: the engine's bit 2 (not in the C interface's enum)
    if (mods & 16) o |= UNIT_COMMAND_OPTION_RIGHT_MOUSE_KEY;
    return o;
}

// The type a build order (or a build inserted with CMD_INSERT, [pos, -def, opts, ...]) asks for, else 0.
static int build_def(const Order& o) {
    if (o.cmd < 0) return -o.cmd;
    if (o.cmd == 1 && o.params.size() >= 2 && o.params[1] < 0) return -(int)o.params[1];
    return 0;
}

// BAR's api_build_blocking refuses builds of blocked types in Lua (wind turbines on a windless map, water
// buildings on land, modoption bans) after the engine has said 0, and tells the AI nothing. It publishes the blocks
// as team rules params, which the AI may read.
bool Writer::blocked(int builder_def, int def) const {
    auto cb = e_.cb;
    const int id = e_.id, team = e_.team();
    std::string k = "unitdef_blocked_" + std::to_string(def);
    const char* s = cb->Team_getRulesParamString(id, team, k.c_str(), "");
    if (s && *s) return true;
    k = "builder_blocked_" + std::to_string(builder_def) + "_" + std::to_string(def);
    s = cb->Team_getRulesParamString(id, team, k.c_str(), "");
    return s && *s;
}

bool Writer::mode_ok(int unit, int cmd, float value) const {
    auto cb = e_.cb;
    const int id = e_.id;
    const int n = cb->Unit_getSupportedCommands(id, unit);
    for (int c = 0; c < n; c++) {
        if (cb->Unit_SupportedCommand_getId(id, unit, c) != cmd) continue;
        const char* ps[16];
        const int np = cb->Unit_SupportedCommand_getParams(id, unit, c, ps, 16);   // the current option, then the names
        const int v = (int)value;
        return (float)v == value && v >= 0 && v < np - 1;
    }
    return false;
}

bool Writer::has_command(int unit, int cmd) const {
    auto cb = e_.cb;
    const int n = cb->Unit_getSupportedCommands(e_.id, unit);
    for (int c = 0; c < n; c++)
        if (cb->Unit_SupportedCommand_getId(e_.id, unit, c) == cmd) return true;
    return false;
}

// The item as the reader writes it into qitems (Reader::queue_rows): cmd,x,z | cmd,0,0,target | cmd,0,0,-1.
// The queue may have moved on since the network saw it (the front item finished, another was added): the item it
// named is looked for in the whole queue, the copy nearest the place it was seen first.
int Writer::remove_tag(int u, const Order& o, float& tag) const {
    auto cb = e_.cb;
    const int id = e_.id;
    if (u != o.item_unit) return NOT_ITS_QUEUE;
    const int n = cb->Unit_getCurrentCommands(id, u);
    int best = -1;
    for (int i = 0; i < n; i++) {
        float ps[16];
        const int c = cb->Unit_CurrentCommand_getId(id, u, i);
        const int np = cb->Unit_CurrentCommand_getParams(id, u, i, ps, 16);
        float it[4] = {(float)c, 0, 0, -1};
        if (np >= 3) {
            it[1] = (float)printed(ps[0], "%.0f");
            it[2] = (float)printed(ps[2], "%.0f");
        } else if (np == 1 && c != 2) {
            it[3] = (float)(int64_t)ps[0];
        }
        bool same = true;
        for (int k = 0; k < 4; k++) same &= it[k] == o.item[k];
        if (same && (best < 0 || std::abs(i - o.item_place) < std::abs(best - o.item_place))) best = i;
    }
    if (best < 0) return ITEM_GONE;
    tag = (float)cb->Unit_CurrentCommand_getTag(id, u, best);
    return 0;
}

// Where a unit's queue ends (customformations2's GetUnitFinalPosition): the last queued command with a place, or
// the unit or feature it targets; else where the unit stands.
XZ Writer::final_pos(int u) const {
    auto cb = e_.cb;
    const int id = e_.id;
    const int n = cb->Unit_getCurrentCommands(id, u);
    for (int i = n - 1; i >= 0; i--) {
        float ps[16];
        const int np = cb->Unit_CurrentCommand_getParams(id, u, i, ps, 16);
        if (np >= 3) return {ps[0], ps[2]};
        if (np == 1) {
            const int t = (int)ps[0];
            float p[3];
            if (t < r_.max_units()) {
                cb->Unit_getPos(id, t, p);
                if (p[0] != 0 || p[2] != 0) return {p[0], p[2]};
            } else {
                cb->Feature_getPosition(id, t - r_.max_units(), p);
                if (p[0] != 0 || p[2] != 0) return {p[0], p[2]};
            }
        }
    }
    float x, z;
    e_.pos(u, x, z);
    return {x, z};
}

static constexpr int METAL_EXTRACT = 15;   // game_view's stat_names: "metal_extract"

static constexpr int FOOT_X = 24, FOOT_Z = 25;   // footprint in 8-elmo squares (the engine's xsize, zsize)

static bool is_extractor(const View& v, int def) {
    return def > 0 && def < v.stats.rows() && v.stats.at(def, METAL_EXTRACT) > 0;
}

// The engine's Pos2BuildPos on one axis (GameHelper.cpp): a building's place on the build grid for its size.
static float build_axis(float p, int size) {
    return (size & 2) ? std::floor(p / 16) * 16 + 8 : std::floor((p + 8) / 16) * 16;
}

static void foot(const View& v, int def, int facing, int& sx, int& sz) {
    sx = def > 0 && def < v.stats.rows() ? (int)v.stats.at(def, FOOT_X) : 2;
    sz = def > 0 && def < v.stats.rows() ? (int)v.stats.at(def, FOOT_Z) : 2;
    if (facing == 1 || facing == 3) std::swap(sx, sz);
}

std::vector<Writer::Queued> Writer::queued_builds(const View& v, const std::vector<int>& units) const {
    auto cb = e_.cb;
    const int id = e_.id;
    std::vector<Queued> out;
    for (int u : units) {
        const int n = cb->Unit_getCurrentCommands(id, u);
        for (int i = 0; i < n && i < 100; i++) {     // the widget scans 100 orders
            const int c = cb->Unit_CurrentCommand_getId(id, u, i);
            float ps[16];
            const int np = cb->Unit_CurrentCommand_getParams(id, u, i, ps, 16);
            if (c < 0 && np >= 3) out.push_back({ps[0], ps[2], -c, np >= 4 ? (int)ps[3] : 0});
        }
    }
    for (int64_t i = v.orders.rows() - 1; i >= 0 && v.orders.at(i, 0) >= e_.frame() - 45; i--) {
        const float* r = v.orders.row(i);
        if (std::find(units.begin(), units.end(), (int)r[2]) == units.end()) continue;
        if (r[4] < 0 && r[16] >= 3) out.push_back({r[8], r[10], (int)-r[4], r[16] >= 4 ? (int)r[11] : 0});
        if (r[4] == 1 && r[9] < 0 && r[16] >= 6) out.push_back({r[11], r[13], (int)-r[9], r[16] >= 7 ? (int)r[14] : 0});
    }
    return out;
}

const std::vector<Writer::Row>& Writer::spot_rows(const View& v, int64_t spot) const {
    auto cb = e_.cb;
    const int id = e_.id, W = (int)v.size_x / 16, H = (int)v.size_z / 16;
    if (metal_.empty()) {
        metal_.assign((size_t)W * H, 0);
        cb->Map_getResourceMapRaw(id, cb->getResourceByName(id, "Metal"), metal_.data(), (int)metal_.size());
    }
    if (rows_.size() != (size_t)v.spots.rows()) rows_.assign((size_t)v.spots.rows(), {});
    auto& out = rows_[(size_t)spot];
    if (!out.empty()) return out;
    // the metal square nearest the published centre, then all joined to it (corners count, as the finder's strips do)
    const float cx = v.spots.at(spot, 0), cz = v.spots.at(spot, 1);
    int sx = -1, sz = -1;
    float best = 1e18f;
    for (int z = std::max(0, (int)cz / 16 - 12); z < std::min(H, (int)cz / 16 + 13); z++)
        for (int x = std::max(0, (int)cx / 16 - 12); x < std::min(W, (int)cx / 16 + 13); x++) {
            const float dx = x * 16 + 8 - cx, dz = z * 16 + 8 - cz, d = dx * dx + dz * dz;
            if (metal_[(size_t)z * W + x] > 0 && d < best) best = d, sx = x, sz = z;
        }
    if (sx < 0) return out;
    std::map<int, std::pair<int, int>> rows;
    std::vector<std::pair<int, int>> todo{{sx, sz}};
    std::set<std::pair<int, int>> seen{{sx, sz}};
    while (!todo.empty()) {
        auto [x, z] = todo.back();
        todo.pop_back();
        auto it = rows.try_emplace(z, x, x).first;
        it->second.first = std::min(it->second.first, x), it->second.second = std::max(it->second.second, x);
        for (int a = -1; a <= 1; a++)
            for (int b = -1; b <= 1; b++) {
                const int nx = x + a, nz = z + b;
                if (nx < 0 || nz < 0 || nx >= W || nz >= H || metal_[(size_t)nz * W + nx] <= 0) continue;
                if (seen.insert({nx, nz}).second) todo.push_back({nx, nz});
            }
    }
    for (auto& [z, lr] : rows) out.push_back({z * 16.0f + 8, lr.first * 16.0f + 8, lr.second * 16.0f + 8});
    return out;
}

// cmd_extractor_snap.lua: the click goes to FindNearestValidSpotForExtractor (spots in the published list; a spot is
// valid unless it holds an extractor that is being built or that this one cannot upgrade, and, with shift, unless an
// extractor is queued within the extractor radius of it), then PreviewExtractorCommand: on an upgradable extractor its
// place, else the building place on the spot nearest the click (the spot's centre here: the finder's places all
// cover the spot, and its centre is the one that does for any footprint). No snap on metal maps (no spot list).
// `passed`: the spot nearest the drawn place was not free. A player sees the building jump to another spot and does not click;
// the network cannot, so its builder went to a spot it never chose, up to 1,200 away (12-23: 23% of extractor orders).
bool Writer::snap_extractor(const View& v, int def, int facing, bool shift, const std::vector<Queued>& queued,
                            float& x, float& z, bool& passed) const {
    auto cb = e_.cb;
    const int id = e_.id;
    const int64_t n = v.spots.rows();
    if (n <= 0) return false;
    const int metal = cb->getResourceByName(id, "Metal");
    const float rad = cb->Map_getExtractorRadius(id, metal);
    const float mine = v.stats.at(def, METAL_EXTRACT);
    std::vector<std::pair<float, int64_t>> order;
    for (int64_t i = 0; i < n; i++) {
        const float dx = v.spots.at(i, 0) - x, dz = v.spots.at(i, 1) - z;
        order.push_back({dx * dx + dz * dz, i});
    }
    std::sort(order.begin(), order.end());
    const char* why = "";       // why the spot nearest the drawn place was passed over (12-23: orders went to far spots)
    const float x0 = x, z0 = z;
    for (const auto& [d2, i] : order) {
        float p[3] = {v.spots.at(i, 0), 0, v.spots.at(i, 1)};
        p[1] = cb->Map_getElevationAt(id, p[0], p[2]);
        if (shift) {
            bool q = false;
            for (const Queued& w : queued)
                q |= is_extractor(v, w.def) && (w.x - p[0]) * (w.x - p[0]) + (w.z - p[2]) * (w.z - p[2]) < rad * rad;
            if (q) {
                if (!*why) why = "queued";
                continue;
            }
        }
        // what stands on it, as a player's screen shows it: ours, allies', enemies in sight
        int ids[64];
        const int nf = cb->getFriendlyUnitsIn(id, p, rad, false, ids, 32);
        const int k = nf + cb->getEnemyUnitsIn(id, p, rad, false, ids + nf, 64 - nf);
        bool occupied = false, blocked = false;
        float ux = 0, uz = 0;
        for (int j = 0; j < k; j++) {
            const int d = cb->Unit_getDef(id, ids[j]);
            if (!is_extractor(v, d)) continue;
            occupied = true;
            float up[3];
            cb->Unit_getPos(id, ids[j], up);     // its middle: back to its place on the build grid
            int sx, sz;
            foot(v, d, cb->Unit_getBuildingFacing(id, ids[j]), sx, sz);
            ux = build_axis(up[0], sx), uz = build_axis(up[2], sz);
            // the widget's extractorCanBeUpgraded: ours or an ally's, and the new one extracts more
            if (j >= nf || cb->Unit_isBeingBuilt(id, ids[j]) || !(mine > v.stats.at(d, METAL_EXTRACT))) blocked = true;
        }
        if (occupied && blocked) {
            if (!*why) why = "taken";
            continue;
        }
        if (occupied) {
            x = ux, z = uz;
        } else {
            int sx, sz;
            foot(v, def, facing, sx, sz);
            // GetBuildingPositions: places on the 16-elmo grid from which every metal square is in the radius, that can be built on
            const auto& rows = spot_rows(v, i);
            float bx = 0, bz = 0, bd = 1e18f;
            const float xo = std::fmod(sx * 4.0f, 16.0f), zo = std::fmod(sz * 4.0f, 16.0f);
            for (float mz = std::floor((p[2] - rad) / 16) * 16 + zo; mz <= p[2] + rad; mz += 16)
                for (float mx = std::floor((p[0] - rad) / 16) * 16 + xo; mx <= p[0] + rad; mx += 16) {
                    bool all = !rows.empty();
                    for (const Row& w : rows) {
                        const float dz = w.z - mz, l = w.left - mx, r = w.right - mx;
                        all &= std::max(l * l, r * r) + dz * dz < rad * rad;
                    }
                    const float d = (mx - x) * (mx - x) + (mz - z) * (mz - z);
                    float at[3] = {mx, 0, mz};
                    if (!all || d >= bd) continue;
                    at[1] = cb->Map_getElevationAt(id, mx, mz);
                    if (!cb->Map_isPossibleToBuildAt(id, def, at, facing)) continue;
                    bd = d, bx = mx, bz = mz;
                }
            if (bd > 1e17f) return false;
            x = bx, z = bz;
        }
        e_.log("extractor f%d drawn %.0f %.0f, nearest spot %.0f away%s%s, sent %.0f %.0f, moved %.0f", e_.frame(), x0, z0,
               std::sqrt(order[0].first), *why ? " " : "", why, x, z, std::hypot(x - x0, z - z0));
        passed = *why != 0;
        return true;
    }
    passed = *why != 0;
    return false;
}

// False only for a builder that cannot move and is no lab, when the target's edge is beyond its build range.
bool Writer::in_reach(int u, int target) const {
    auto cb = e_.cb;
    const int id = e_.id, d = cb->Unit_getDef(id, u);
    if (d <= 0 || d >= (int)r_.defs().size() || r_.defs()[d].lab || !cb->UnitDef_isBuilder(id, d) || cb->UnitDef_isAbleToMove(id, d))
        return true;
    float a[3] = {0, 0, 0}, b[3] = {0, 0, 0}, rad = 0;
    cb->Unit_getPos(id, u, a);
    if (target < r_.max_units()) {
        const int td = cb->Unit_getDef(id, target);
        if (td <= 0) return true;       // not seen: the client passes it on too
        cb->Unit_getPos(id, target, b);
        rad = cb->UnitDef_getRadius(id, td);
    } else {
        const int f = target - r_.max_units(), fd = cb->Feature_getDef(id, f);
        if (fd <= 0) return true;
        cb->Feature_getPosition(id, f, b);
        rad = 4.0f * std::max(cb->FeatureDef_getXSize(id, fd), cb->FeatureDef_getZSize(id, fd));     // half its footprint
    }
    return std::hypot(a[0] - b[0], a[2] - b[2]) <= cb->UnitDef_getBuildDistance(id, d) + rad;
}

int Writer::send(View& v, const Order& drawn, std::vector<int>* codes) {
    auto cb = e_.cb;
    const int id = e_.id;
    // units that died while the network was thinking: the engine crashes when asked what a unit that is gone can do
    // (12-22: Unit_getSupportedCommands, 20261222-143414)
    Order o = drawn;
    o.units.erase(std::remove_if(o.units.begin(), o.units.end(), [&](int u) {
        return cb->Unit_getDef(id, u) <= 0 || cb->Unit_getTeam(id, u) != e_.team(); }), o.units.end());
    if (o.units.empty()) {
        if (codes) codes->push_back(UNIT_GONE);
        refused_++;
        return 0;
    }
    // a d-gun goes to the place under the cursor, as players' do: where the enemy it was drawn at stands now (examples.dgunned)
    if (o.cmd == 105 && o.params.size() == 1) {
        float x = 0, z = 0;
        const int en = (int)o.params[0];
        if (cb->Unit_getDef(id, en) > 0) e_.pos(en, x, z);
        if (x == 0 && z == 0) {
            if (codes) codes->push_back(NOBODY_THERE);
            refused_++;
            return 0;
        }
        o.params = {x, cb->Map_getElevationAt(id, x, z), z};
    }
    // the least circle is an attack on the spot (bombers, artillery: every recorded 4-value attack is one)
    if (o.cmd == 20 && o.params.size() == 4 && o.params[3] < 33) o.params.resize(3);
    const bool states = o.cmd == 45 || o.cmd == 50 || o.cmd == 115 || o.cmd == 145;
    // space held: the order goes to the front of the queue, as BAR's cmd_commandinsert sends it (examples.front_orders)
    const bool front = (o.mods & 8) && o.cmd != 1 && o.cmd != 2 && !states &&
                       o.cmd != 34923 && o.cmd != 13923;      // the game's scripts read these two only as sent plainly
    if (!front) o.mods &= ~8;
    const int frame = e_.frame();
    const int team = e_.team();
    const int want = build_def(o);
    // what each unit is sent: one order as drawn; on a formation its own spot on the line; on a build line every
    // building, the ones after the first queued behind it (docs/gestures.md, native/src/line.h)
    const size_t N = o.units.size();
    std::vector<std::vector<std::vector<float>>> each(N, {o.params});
    std::vector<int> mods_k;    // per item of a build line
    if (o.line_gap > 0 && o.params.size() >= 3) {
        const XZ at{o.params[0], o.params[2]};
        if (o.fold) {
            std::vector<XZ> starts(N);
            for (size_t i = 0; i < N; i++) {
                if ((o.mods & 1) && !(o.mods & 8)) {
                    starts[i] = final_pos(o.units[i]);
                } else {
                    e_.pos(o.units[i], starts[i].x, starts[i].z);
                }
            }
            std::vector<XZ> spot = formation(at, o.line_gap, o.line_dir, starts);
            for (size_t i = 0; i < N; i++)
                each[i] = {{spot[i].x, cb->Map_getElevationAt(id, spot[i].x, spot[i].z), spot[i].z}};
        } else if (o.line_n > 1) {
            std::vector<XZ> pts = o.line_rows > 1 ? build_grid(at, o.line_gap, o.line_dir, o.line_n, o.line_rows, o.line_across)
                                                  : build_line(at, o.line_gap, o.line_dir, o.line_n);
            std::vector<std::vector<float>> items;
            for (const XZ& p : pts) {
                std::vector<float> ps = {p.x, cb->Map_getElevationAt(id, p.x, p.z), p.z};
                if (o.params.size() >= 4) ps.push_back(o.params[3]);
                items.push_back(ps);
            }
            for (size_t i = 0; i < N; i++) each[i] = items;
            // the items after the first queue behind it: shift, and the other keys as a player's drag has them (12-22: alt was
            // taken off, so the model saw its own shift+alt row as one such click and plain ones, and did not go on)
            for (size_t k = 0; k < items.size(); k++) mods_k.push_back(k == 0 || front ? o.mods : (o.mods | 1));
        }
    }
    // the network names a 16-elmo square; the building's place in it depends on its footprint: the middle, or for
    // sizes whose places are whole multiples of 16 the corner, which is where the player's place was read from
    // (12-22: labs, towers and other such buildings stood 16 elmos off, a fifth of what players build)
    const size_t site = o.cmd == 1 ? 3 : 0;
    if (want && o.params.size() >= site + 3)
        for (auto& items : each)
            for (auto& it : items) {
                int sx, sz;
                foot(v, want, it.size() >= site + 4 ? (int)it[site + 3] : 0, sx, sz);
                it[site] = std::floor(it[site] / 16) * 16 + ((sx & 2) ? 8 : 0);
                it[site + 2] = std::floor(it[site + 2] / 16) * 16 + ((sz & 2) ? 8 : 0);
                it[site + 1] = cb->Map_getElevationAt(id, it[site], it[site + 2]);
            }
    // an extractor goes where a player's click near a spot puts it (BAR's snap); without it the game's mex denier
    // silently drops a build whose extractor does not cover the whole spot: 92 of 113 in 20261221-171938
    // A build inserted at the front of the queue (CMD_INSERT) is [pos, -def, opts, x, y, z, facing].
    const size_t at = o.cmd == 1 ? 3 : 0;
    if (N > 0 && is_extractor(v, want) && o.params.size() >= at + 3) {
        // the builders' queues as the click sees them: an order without shift (and not an insert) replaces them
        std::vector<Queued> queued = (o.cmd == 1 || (o.mods & 9)) ? queued_builds(v, o.units) : std::vector<Queued>{};
        for (size_t k = 0; k < each[0].size(); k++) {
            std::vector<float>& it = each[0][k];
            const int mods = k < mods_k.size() ? mods_k[k] : o.mods;
            const int facing = it.size() >= at + 4 ? (int)it[at + 3] : 0;
            float x = it[at], z = it[at + 2];
            // a click on a queued building is not snapped (cmd_extractor_snap's clashesWithBuildQueue): that is how
            // a player takes it out of the queue
            int sx, sz;
            foot(v, want, facing, sx, sz);
            bool clash = false;
            for (const Queued& w : queued) {
                int wx, wz;
                foot(v, w.def, w.facing, wx, wz);
                clash |= std::abs(w.x - x) < 4.0f * (sx + wx) && std::abs(w.z - z) < 4.0f * (sz + wz);
            }
            bool passed = false;
            const bool snapped = !clash && snap_extractor(v, want, facing, (mods & 9) != 0, queued, x, z, passed);
            if (passed) {       // not sent; the network looks again at once and draws another place
                each[0].erase(each[0].begin() + k);
                if (k + 1 < mods_k.size()) mods_k.erase(mods_k.begin() + k + (k == 0));     // the first keeps its keys
                k--;
                spot_taken_++;
                continue;
            }
            if (snapped) {
                it[at] = x, it[at + 2] = z;
                it[at + 1] = cb->Map_getElevationAt(id, x, z);
                snapped_++;
            }
            queued.push_back({it[at], it[at + 2], want, facing});    // the items after the first queue behind it
        }
        if (each[0].empty()) {
            if (codes) codes->assign(N, SPOT_TAKEN);
            refused_ += (int)N;
            return 0;
        }
        for (size_t ui = 1; ui < N; ui++) each[ui] = each[0];
    }
    int took = 0;
    std::map<std::vector<float>, bool> site_free;      // a place -> can it be built there: every builder of the order asks the same
    std::map<int, bool> shut;       // builder type -> the game has switched this building off for it
    std::map<int, bool> knows;      // unit type -> it has this command: asked once an order, not of each of hundreds of units (12-26)
    const bool ring = o.cmd == 20 && o.params.size() == 4;
    std::vector<std::pair<XZ, int>> inside;      // who is in the circle, asked once for all the units
    if (ring)
        for (int en : e_.enemies_los_radar()) {
            float x, z;
            e_.pos(en, x, z);
            if (std::hypot(x - o.params[0], z - o.params[2]) <= o.params[3]) inside.push_back({{x, z}, en});
        }
    auto closed = [&](int u) {
        const int d = cb->Unit_getDef(id, u);
        const auto [it, fresh] = shut.try_emplace(d, false);
        if (fresh) it->second = blocked(d, want);
        return it->second;
    };
    auto can = [&](int u) {
        const auto [it, fresh] = knows.try_emplace(cb->Unit_getDef(id, u), false);
        if (fresh) it->second = has_command(u, o.cmd);
        return it->second;
    };
    for (size_t ui = 0; ui < N; ui++) {
        const int u = o.units[ui];
        const bool state = states;
        if (state && !each[ui].empty() && !each[ui][0].empty() && !mode_ok(u, o.cmd, each[ui][0][0])) {
            if (codes) codes->push_back(NO_SUCH_MODE);
            refused_++;
            continue;
        }
        if (want && closed(u)) {
            if (codes) codes->push_back(BLOCKED);
            refused_++;
            continue;
        }
        if (!state && !want && o.cmd != 1 && o.cmd != 2 && !can(u)) {
            if (codes) codes->push_back(NO_SUCH_COMMAND);
            refused_++;
            continue;
        }
        // a player's client keeps repair, reclaim and guard on something a nano turret cannot reach from it (BAR's
        // cmd_nanoturrets_assist_range, on for everyone, passed over with ctrl): it would drop its work and sit there
        if ((o.cmd == 40 || o.cmd == 90 || o.cmd == 25) && !(o.mods & 2) && each[ui].size() == 1 && each[ui][0].size() == 1 &&
            !in_reach(u, (int)each[ui][0][0])) {
            if (codes) codes->push_back(OUT_OF_REACH);
            refused_++;
            continue;
        }
        // an attack on a circle: the engine turns a player's into single attacks on what is in it, but not an AI's; here
        // every enemy seen or on radar in it, the nearest to the unit first, the rest queued behind with shift
        if (ring) {
            float ux, uz;
            e_.pos(u, ux, uz);
            std::vector<std::pair<float, int>> in;
            for (const auto& t : inside) in.push_back({(float)std::hypot(t.first.x - ux, t.first.z - uz), t.second});
            std::sort(in.begin(), in.end());
            each[ui].clear();
            for (auto& t : in) each[ui].push_back({(float)t.second});
            if (in.empty()) {
                if (codes) codes->push_back(NOBODY_THERE);
                refused_++;
                continue;
            }
        }
        bool any = false;
        int placed = 0;     // a line at the front goes in one behind the other
        for (size_t k = 0; k < each[ui].size(); k++) {
            std::vector<float> params = each[ui][k];
            if (want && params.size() >= site + 3) {
                // a player's screen does not send a build where the ground or a building is in the way; the engine
                // drops one without a word, after an insert has already stopped the job at hand (12-22: 27% of ours)
                float p[3] = {params[site], params[site + 1], params[site + 2]};
                const auto [it, fresh] = site_free.try_emplace(params, false);
                if (fresh) it->second = cb->Map_isPossibleToBuildAt(id, want, p, params.size() >= site + 4 ? (int)params[site + 3] : 0);
                if (!it->second) {
                    if (codes) codes->push_back(NO_SITE);
                    refused_++;
                    continue;
                }
            }
            const int mods = ring && k > 0 && !front ? (o.mods | 1) : k < mods_k.size() && placed > 0 ? mods_k[k] : o.mods;     // the first that can be built replaces the queue
            bool remove_by_tag = false;
            if (o.cmd == 2 && o.item_unit >= 0) {   // a remove: the param is the named item's tag in this unit's queue
                float tag = 0;
                int why = remove_tag(u, o, tag);
                if (why) {
                    if (codes) codes->push_back(why);
                    refused_++;
                    continue;
                }
                params = {tag};
                remove_by_tag = true;   // the item is named by its tag: alt (by command id) or ctrl (a lab's new-unit queue) would misread it
            }
            SCustomUnitCommand c;
            c.unitId = u;
            c.groupId = -1;
            c.options = (short)(remove_by_tag ? (engine_options(mods) & UNIT_COMMAND_OPTION_SHIFT_KEY) : engine_options(mods));
            c.timeOut = INT_MAX;
            c.cmdId = o.cmd;
            std::vector<float> wrapped;
            if (front) {    // [queue place, the order, its options, its params], alt: the place is a place, not a tag
                wrapped = {(float)placed, (float)o.cmd, (float)engine_options(mods & ~8)};
                wrapped.insert(wrapped.end(), params.begin(), params.end());
                c.cmdId = 1;
                c.options = UNIT_COMMAND_OPTION_ALT_KEY;
            }
            std::vector<float>& sent = front ? wrapped : params;
            c.params = sent.data();
            c.params_size = (int)sent.size();
            if (k == 0) client_.ordered(u, o.cmd);
            if (k == 0 && o.cmd == 145 && !params.empty()) client_.set_fly(u, params[0]);
            if (!front && (mods & 1)) client_.queueing(u, o.cmd, params);
            // command id -1: an id >= 0 makes it a "tracked" AI command (NETMSG_AICOMMAND_TRACKED), which the
            // 2026.09.03 server does not handle and drops ("Unhandled net msg (76)") after we got 0 back
            int ret = cb->Engine_handleCommand(id, COMMAND_TO_ID_ENGINE, -1, COMMAND_UNIT_CUSTOM, &c);
            if (codes) codes->push_back(ret);
            if (ret != 0) {
                refused_++;
                continue;
            }
            any = true;
            placed++;
            sent_++;
            if (!front) r_.sent(u, o.cmd, mods, params, frame);
            // the order row, as the recorder's C line becomes one in game_view (params printed "%.0f", at most 8);
            // every order (12-21: whole-game views keep the army's too)
            int d = cb->Unit_getDef(id, u);
            if (d <= 0 || d >= (int)r_.defs().size()) continue;
            float x, z;
            e_.pos(u, x, z);
            // the row carries the gesture's modifiers, so a line stays one gesture in the history as in training
            float r[17] = {(float)frame, (float)team, (float)u, (float)d, (float)o.cmd, (float)o.mods,
                           (float)printed(x, "%.0f"), (float)printed(z, "%.0f")};
            if (ring) {      // the history has the circle once, as in training (examples.circles)
                if (placed > 1) continue;
                params = o.params;
            }
            int np = std::min((int)params.size(), 8);
            for (int i = 0; i < np; i++) r[8 + i] = (float)printed(params[i], "%.0f");
            r[16] = (float)np;
            v.orders.push(r);
        }
        took += any;
    }
    return took;
}

}  // namespace bl
