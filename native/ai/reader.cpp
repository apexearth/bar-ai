#include "reader.h"
#include "work.h"

#include <algorithm>
#include <cmath>
#include <cstring>
#include <iterator>
#include <map>
#include <functional>
#include <set>
#include <string>

namespace bl {

namespace {

constexpr int CMD_REMOVE = 2;
constexpr int MAX_ITEMS = 40;   // the recorder's MAX_ITEMS: queue items written per Q row

std::string lower(std::string s) {
    for (auto& c : s) c = (char)std::tolower((unsigned char)c);
    return s;
}

// Lua's tonumber() on a customParams string, 0 when it is not a number (the recorder's num()).
double num(const char* s) {
    if (!s) return 0;
    char* end = nullptr;
    double v = std::strtod(s, &end);
    if (end == s) return 0;
    while (*end == ' ' || *end == '\t' || *end == '\n' || *end == '\r') end++;
    return *end ? 0 : v;
}

// The D line's number: clamped at 1e9; the widget asks for "%.4g" but Recoil's Lua prints four decimals.
float stat(double v) {
    if (!(v == v)) v = 0;
    if (v > 1e9) v = 1e9;
    return (float)printed(v, "%.4f");
}

}  // namespace

// ---- what does not change ----

void Reader::read_types(View& v) {
    auto cb = e_.cb;
    const int id = e_.id;
    metal_ = cb->getResourceByName(id, "Metal");
    energy_ = cb->getResourceByName(id, "Energy");
    int n = cb->getUnitDefs(id, nullptr, 0);
    std::vector<int> ids(n > 0 ? n : 0);
    if (n > 0) cb->getUnitDefs(id, ids.data(), n);
    ids.erase(std::remove_if(ids.begin(), ids.end(), [](int d) { return d <= 0; }), ids.end());
    std::sort(ids.begin(), ids.end());
    int maxid = ids.empty() ? 0 : ids.back();
    v.stats = Table(RAW);
    v.stats.zeros(maxid + 1);
    v.limits = Table(3);
    for (int d = 0; d <= maxid; d++) { const float none[3] = {-1, 0, 0}; v.limits.push(none); }
    v.looks.resize((size_t)maxid + 1);     // every type as itself, a decoy as what it imitates (below)
    for (int d = 0; d <= maxid; d++) v.looks[d] = d;
    defs_.assign(maxid + 1, DefInfo{});
    v.opts.clear();
    std::vector<float> dmg(64);
    // the widget's setupKinds: the unit types of each kind of target (land incl. hover, air, ship, submarine), with
    // their category bits, and the armour class most of them have
    enum { K_LAND, K_AIR, K_SHIP, K_SUB, NK };
    std::vector<int> kind_cats[NK];
    std::map<int, int> armor_count[NK];
    std::vector<int> kind_of(maxid + 1, -1);
    for (int d : ids) {
        const bool fly = cb->UnitDef_isAbleToFly(id, d);
        const double sp = cb->UnitDef_getSpeed(id, d);
        const bool imm = !cb->UnitDef_isMoveDataAvailable(id, d) && !fly && sp <= 0;
        const bool bld = imm && cb->UnitDef_getYardMap(id, d, 0, nullptr, 0) > 0;
        int k = -1;
        if (fly) {
            k = K_AIR;
        } else if (sp > 0 && !bld && cb->UnitDef_isMoveDataAvailable(id, d)) {
            if (cb->UnitDef_MoveData_isSubMarine(id, d)) k = K_SUB;
            else if (cb->UnitDef_MoveData_getSpeedModClass(id, d) == 3) k = K_SHIP;
            else k = K_LAND;
        } else if (sp > 0 && !bld) {
            k = K_LAND;
        }
        kind_of[d] = k;
        if (k < 0) continue;
        kind_cats[k].push_back(cb->UnitDef_getCategory(id, d));
        armor_count[k][cb->UnitDef_getArmorType(id, d)]++;
    }
    int kind_armor[NK] = {0, 0, 0, 0};
    for (int k = 0; k < NK; k++) {
        int n = -1;
        for (const auto& [a, c] : armor_count[k])
            if (c > n) kind_armor[k] = a, n = c;    // ascending armour ids: ties go to the lower, as the widget's
    }
    auto share = [&](int k, int only, bool torpedo, bool water) -> float {
        if (k != K_SUB && torpedo && (k == K_LAND || k == K_AIR)) return 0.0f;
        if (k == K_SUB && !water) return 0.0f;
        if (kind_cats[k].empty()) return 0.0f;
        int hit = 0;
        for (int c : kind_cats[k]) hit += (c & only) != 0;
        return (float)hit / (float)kind_cats[k].size();
    };
    auto dmg_vs = [&](int wd, int armor) -> float {
        int nt = cb->WeaponDef_Damage_getTypes(id, wd, dmg.data(), (int)dmg.size());
        if (armor >= 0 && armor < nt) return dmg[armor];
        return nt > 0 ? dmg[0] : 0.0f;
    };
    for (int d : ids) {
        // the unit type as the recorder's Lua UnitDefs shows it (the same engine fields, see results/native/)
        const double speed = cb->UnitDef_getSpeed(id, d);
        const double bspeed = cb->UnitDef_getBuildSpeed(id, d);
        const double bdist = cb->UnitDef_getBuildDistance(id, d);
        const bool canfly = cb->UnitDef_isAbleToFly(id, d);
        const bool immobile = !cb->UnitDef_isMoveDataAvailable(id, d) && !canfly && speed <= 0;
        const bool building = immobile && cb->UnitDef_getYardMap(id, d, 0, nullptr, 0) > 0;  // IsBuildingUnit
        const bool isbuilder = cb->UnitDef_isBuilder(id, d) && bspeed > 0 && bdist > 0;       // IsBuilderUnit
        const bool factory = isbuilder && building;                                            // IsFactoryUnit
        int np = cb->UnitDef_getCustomParams(id, d, nullptr, nullptr);
        std::vector<const char*> keys(np > 0 ? np : 0), vals(np > 0 ? np : 0);
        if (np > 0) cb->UnitDef_getCustomParams(id, d, keys.data(), vals.data());
        bool com = false;
        double conv_e = 0, conv_eff = 0;
        for (int i = 0; i < np; i++) {
            if (!keys[i]) continue;
            if (!std::strcmp(keys[i], "iscommander")) com = true;
            if (!std::strcmp(keys[i], "decoyfor") && vals[i]) {      // an enemy sees it as that type
                const int t = cb->getUnitDefByName(id, vals[i]);
                if (t > 0 && t <= maxid) v.looks[d] = t;
            }
            if (!std::strcmp(keys[i], "energyconv_capacity")) conv_e = num(vals[i]);
            if (!std::strcmp(keys[i], "energyconv_efficiency")) conv_eff = num(vals[i]);
        }
        DefInfo& di = defs_[d];
        di.mobile = com || (speed > 0 && !building);
        di.statik = building || speed <= 0;
        di.lab = factory;
        di.con = !factory && (isbuilder || bspeed > 0);
        di.takes = speed > 0 || bspeed > 0;
        // the widget's weaponStats (stats v5): per kind of target, without manual-fire, stockpiled, interceptor,
        // shield, paralyzer and backup weapons, which have their own stats; in float, in the widget's order (the
        // game's Lua numbers are single precision)
        float range = 0, gdps = 0, aa = 0, aa_range = 0, sea = 0, sub = 0, water_range = 0, emp = 0, man = 0,
              man_range = 0, fire_e = 0, aoe = 0, st_time = 0, st_metal = 0, st_energy = 0, st_dmg = 0, st_range = 0,
              icpt = 0, sh_rad = 0, sh_pow = 0;
        int nw = cb->UnitDef_getWeaponMounts(id, d);
        for (int w = 0; w < nw; w++) {
            int wd = cb->UnitDef_WeaponMount_getWeaponDef(id, d, w);
            if (wd < 0) continue;
            const float shots = (float)cb->WeaponDef_getSalvoSize(id, wd) * (float)cb->WeaponDef_getProjectilesPerShot(id, wd);
            const float reload = std::max(cb->WeaponDef_getReload(id, wd), 0.03f);
            const float wrange = cb->WeaponDef_getRange(id, wd);
            bool backup = false;
            int nwp = cb->WeaponDef_getCustomParams(id, wd, nullptr, nullptr);
            if (nwp > 0) {
                std::vector<const char*> wk(nwp), wv(nwp);
                cb->WeaponDef_getCustomParams(id, wd, wk.data(), wv.data());
                for (int i = 0; i < nwp; i++) backup |= wk[i] && !std::strcmp(wk[i], "smart_backup");
            }
            if (cb->WeaponDef_Shield_getRadius(id, wd) > 0) {
                sh_rad = std::max(sh_rad, cb->WeaponDef_Shield_getRadius(id, wd));
                sh_pow = std::max(sh_pow, cb->WeaponDef_Shield_getPower(id, wd));
            } else if (cb->WeaponDef_getInterceptor(id, wd) > 0) {
                icpt = std::max(icpt, cb->WeaponDef_getCoverageRange(id, wd));
            } else if (cb->WeaponDef_isStockpileable(id, wd)) {
                st_time = std::max(st_time, cb->WeaponDef_getStockpileTime(id, wd));
                st_metal = std::max(st_metal, cb->WeaponDef_getCost(id, wd, metal_));
                st_energy = std::max(st_energy, cb->WeaponDef_getCost(id, wd, energy_));
                st_dmg = std::max(st_dmg, dmg_vs(wd, kind_armor[K_LAND]) * shots);
                st_range = std::max(st_range, wrange);
            } else if (cb->WeaponDef_isManualFire(id, wd)) {
                man = man + dmg_vs(wd, kind_armor[K_LAND]) * shots / reload;
                man_range = std::max(man_range, wrange);
            } else if (!backup) {
                const float per = shots / reload;
                const int only = cb->UnitDef_WeaponMount_getOnlyTargetCategory(id, d, w);
                const char* type = cb->WeaponDef_getType(id, wd);
                const bool torpedo = type && !std::strcmp(type, "TorpedoLauncher");   // Lua has no subMissile
                const bool water = cb->WeaponDef_isWaterWeapon(id, wd);
                if (cb->WeaponDef_isParalyzer(id, wd)) {
                    emp = emp + dmg_vs(wd, kind_armor[K_LAND]) * share(K_LAND, only, torpedo, water) * per;
                } else {
                    const float land = dmg_vs(wd, kind_armor[K_LAND]) * share(K_LAND, only, torpedo, water) * per;
                    const float air = dmg_vs(wd, kind_armor[K_AIR]) * share(K_AIR, only, torpedo, water) * per;
                    const float ship = dmg_vs(wd, kind_armor[K_SHIP]) * share(K_SHIP, only, torpedo, water) * per;
                    const float sb = dmg_vs(wd, kind_armor[K_SUB]) * share(K_SUB, only, torpedo, water) * per;
                    gdps = gdps + land, aa = aa + air, sea = sea + ship, sub = sub + sb;
                    if (land > 0) range = std::max(range, wrange);
                    if (air > 0) aa_range = std::max(aa_range, wrange);
                    if (ship + sb > 0) water_range = std::max(water_range, wrange);
                    if (land + air + ship + sb > 0) {
                        fire_e = fire_e + cb->WeaponDef_getCost(id, wd, energy_) / reload;
                        aoe = std::max(aoe, cb->WeaponDef_getAreaOfEffect(id, wd));
                    }
                }
            }
        }
        float death_dmg = 0, death_aoe = 0;
        const int dwd = cb->UnitDef_getDeathExplosion(id, d);
        if (dwd >= 0) death_dmg = dmg_vs(dwd, 0), death_aoe = cb->WeaponDef_getAreaOfEffect(id, dwd);
        const bool mobile_md = cb->UnitDef_isMoveDataAvailable(id, d);
        const double emake = cb->UnitDef_getResourceMake(id, d, energy_);
        const double eup = cb->UnitDef_getUpkeep(id, d, energy_);
        const double f[RAW] = {
            cb->UnitDef_getCost(id, d, metal_), cb->UnitDef_getCost(id, d, energy_), cb->UnitDef_getBuildTime(id, d),
            cb->UnitDef_getHealth(id, d), speed, bspeed, bdist, range, gdps, aa,
            cb->UnitDef_getLosRadius(id, d), (double)cb->UnitDef_getRadarRadius(id, d),
            (double)cb->UnitDef_getSonarRadius(id, d), (double)cb->UnitDef_getJammerRadius(id, d),
            cb->UnitDef_getResourceMake(id, d, metal_), cb->UnitDef_getExtractsResource(id, d, metal_),
            emake - std::min(eup, 0.0), std::max(eup, 0.0),
            cb->UnitDef_getWindResourceGenerator(id, d, energy_), cb->UnitDef_getTidalResourceGenerator(id, d, energy_),
            conv_e, conv_eff, cb->UnitDef_getStorage(id, d, metal_), cb->UnitDef_getStorage(id, d, energy_),
            (double)cb->UnitDef_getXSize(id, d), (double)cb->UnitDef_getZSize(id, d), factory ? 1.0 : 0.0,
            canfly ? 1.0 : 0.0, cb->UnitDef_getMinWaterDepth(id, d), cb->UnitDef_getMaxWaterDepth(id, d),
            cb->UnitDef_getMaxHeightDif(id, d), cb->UnitDef_isAbleToCloak(id, d) ? 1.0 : 0.0,
            cb->UnitDef_isStealth(id, d) ? 1.0 : 0.0,
            // stats v5
            aa_range, sea, sub, water_range, emp, man, man_range, fire_e, aoe, st_time, st_metal, st_energy, st_dmg,
            st_range, icpt, sh_rad, sh_pow, cb->UnitDef_getArmoredMultiple(id, d), death_dmg, death_aoe,
            (double)cb->UnitDef_getTransportCapacity(id, d), (double)cb->UnitDef_getTransportSize(id, d),
            cb->UnitDef_isNeedGeo(id, d) ? 1.0 : 0.0, cb->UnitDef_isAbleToResurrect(id, d) ? 1.0 : 0.0,
            cb->UnitDef_getCloakCost(id, d), cb->UnitDef_getCloakCostMoving(id, d),
            mobile_md && cb->UnitDef_MoveData_getSpeedModClass(id, d) == 2 ? 1.0 : 0.0,
            kind_of[d] == K_SHIP ? 1.0 : 0.0, kind_of[d] == K_SUB ? 1.0 : 0.0,
            // stats v6
            com ? 1.0 : 0.0};
        for (int i = 0; i < RAW; i++) v.stats.at(d, i) = stat(f[i]);
        // how the engine moves it (examples.move_limits, true_climb): the steepness of its movement class, not the unit file's
        if (mobile_md && !canfly && speed > 0) {
            const int cls = cb->UnitDef_MoveData_getSpeedModClass(id, d);       // 2 hovers, 3 ships
            const float deep = cb->UnitDef_MoveData_getDepth(id, d), steep = cls == 3 ? 1.0f : cb->UnitDef_MoveData_getMaxSlope(id, d);
            v.limits.at(d, 0) = steep;
            v.limits.at(d, 1) = cls == 3 ? deep : -1e6f;
            v.limits.at(d, 2) = cls == 2 || cls == 3 ? 1e6f : deep;
            if (steep < 1) {
                const double c = 1 - (double)steep;
                v.stats.at(d, 30) = (float)(40 * std::sqrt(1 - c * c) / c);     // max_slope
            }
        }
        int no = cb->UnitDef_getBuildOptions(id, d, nullptr, 0);
        if (no > 0) {
            std::vector<int> o(no);
            no = cb->UnitDef_getBuildOptions(id, d, o.data(), no);
            for (int i = 0; i < no; i++)
                if (o[i] > 0) v.opts.emplace_back(d, o[i]);
            di.has_opts = no > 0;
        }
    }
}

void Reader::read_map(View& v) {
    auto cb = e_.cb;
    const int id = e_.id;
    v.size_x = (float)(cb->Map_getWidth(id) * 8);
    v.size_z = (float)(cb->Map_getHeight(id) * 8);
    v.wind_min = (float)printed(cb->Map_getMinWind(id), "%.1f");
    v.wind_max = (float)printed(cb->Map_getMaxWind(id), "%.1f");
    v.tidal = (float)printed(cb->Map_getTidalStrength(id), "%.1f");
    v.max_units = max_units_ = cb->Unit_getMax(id);
    // metal spots as BAR's spot finder publishes them (game rules params)
    v.spots = Table(2);
    int n = (int)cb->Game_getRulesParamFloat(id, "mex_count", 0);
    for (int i = 1; i <= n; i++) {
        std::string k = std::to_string(i);
        float r[2] = {(float)printed(cb->Game_getRulesParamFloat(id, ("mex_x" + k).c_str(), -1), "%.0f"),
                      (float)printed(cb->Game_getRulesParamFloat(id, ("mex_z" + k).c_str(), -1), "%.0f")};
        v.spots.push(r);
    }
    // ground height at cell centres, rows of x
    v.hstep = 64;
    v.heights.clear();
    int nx = 0, nz = 0;
    for (float z = 32; z <= v.size_z; z += 64, nz++) {
        nx = 0;
        for (float x = 32; x <= v.size_x; x += 64, nx++)
            v.heights.push_back((float)printed(cb->Map_getElevationAt(id, x, z), "%.0f"));
    }
    v.heights_nx = nx;
    v.heights_nz = nz;
    // the engine's own steepness of every 16-elmo square, and the height at its middle
    v.ground_nx = (int)(v.size_x / 16);
    v.ground_nz = (int)(v.size_z / 16);
    v.slope.assign((size_t)v.ground_nx * v.ground_nz, 0.0f);
    v.ground.clear();
    if (cb->Map_getSlopeMap(id, v.slope.data(), (int)v.slope.size()) != (int)v.slope.size()) {
        v.ground_nx = v.ground_nz = 0;
        v.slope.clear();
    }
    for (int z = 0; z < v.ground_nz; z++)
        for (int x = 0; x < v.ground_nx; x++) v.ground.push_back(cb->Map_getElevationAt(id, x * 16.0f + 8, z * 16.0f + 8));
}

void Reader::read_teams(View& v, float skill) {
    auto cb = e_.cb;
    const int id = e_.id;
    team_ = e_.team();
    ally_ = e_.ally();
    common_ = common_of(ally_);
    // teams the start script names are players; the engine's extra last team is Gaia (not in `allies`)
    std::string script = lower(cb->Game_getSetupScript(id) ? cb->Game_getSetupScript(id) : "");
    int named = 0;
    for (size_t p = script.find("[team"); p != std::string::npos; p = script.find("[team", p + 5))
        if (p + 5 < script.size() && std::isdigit((unsigned char)script[p + 5])) named++;
    int nt = cb->getNumTeams(id);
    std::set<int> al;
    v.teams.clear();
    enemy_teams_.clear();
    for (int t = 0; t < nt; t++) {
        int a = cb->Game_getTeamAllyTeam(id, t);
        v.teams[t] = TeamInfo{a, t == team_ ? skill : 0.0f};
        if (t < named || named == 0) {
            al.insert(a);
            if (a != ally_) enemy_teams_.push_back(t);
        }
    }
    for (size_t p = script.find("[ai"); p != std::string::npos; p = script.find("[ai", p + 3)) {      // [ai0] { ... team=1; ... }
        if (p + 3 >= script.size() || !std::isdigit((unsigned char)script[p + 3])) continue;
        int deep = 0;
        for (size_t q = script.find('{', p); q != std::string::npos && q < script.size(); q++) {
            deep += script[q] == '{' ? 1 : script[q] == '}' ? -1 : 0;
            if (deep == 0) break;
            if (deep == 1 && script.compare(q, 5, "team=") == 0 && !std::isalnum((unsigned char)script[q - 1])) {
                auto t = v.teams.find(std::atoi(script.c_str() + q + 5));
                if (t != v.teams.end()) t->second.ai = true;
            }
        }
    }
    v.allies.assign(al.begin(), al.end());
    // where each side may start (tools/start_boxes.py): the boxes of the start script, else the places it gives the teams
    auto num = [](const std::string& s, const std::string& k, double& x) {
        for (size_t p = s.find(k); p != std::string::npos; p = s.find(k, p + 1)) {
            if (p > 0 && std::isalnum((unsigned char)s[p - 1])) continue;
            size_t q = p + k.size();
            while (q < s.size() && std::isspace((unsigned char)s[q])) q++;
            if (q >= s.size() || s[q] != '=') continue;
            x = std::atof(s.c_str() + q + 1);
            return true;
        }
        return false;
    };
    auto each = [&](const std::string& name, const std::function<void(int, const std::string&)>& f) {
        for (size_t p = script.find("[" + name); p != std::string::npos; p = script.find("[" + name, p + 1)) {
            const size_t d = p + 1 + name.size(), o = script.find('{', p), c = o == std::string::npos ? o : script.find_first_of("{}", o + 1);
            if (d < script.size() && std::isdigit((unsigned char)script[d]) && c != std::string::npos) f(std::atoi(script.c_str() + d), script.substr(o + 1, c - o - 1));
        }
    };
    const float sx = cb->Map_getWidth(id) * 8.0f, sz = cb->Map_getHeight(id) * 8.0f;
    v.boxes = Table(5);
    each("allyteam", [&](int a, const std::string& s) {
        double l, t, r, b;
        if (num(s, "startrectleft", l) && num(s, "startrecttop", t) && num(s, "startrectright", r) && num(s, "startrectbottom", b)) {
            const float row[5] = {(float)a, (float)(l * sx), (float)(t * sz), (float)(r * sx), (float)(b * sz)};
            v.boxes.push(row);
        }
    });
    if (v.boxes.rows() == 0) {
        std::set<int> had;
        each("team", [&](int, const std::string& s) {
            double a, x, z;
            if (!num(s, "allyteam", a) || !num(s, "startposx", x) || !num(s, "startposz", z) || !had.insert((int)a).second) return;
            const float row[5] = {(float)a, (float)x, (float)z, (float)x, (float)z};
            v.boxes.push(row);
        });
    }
    e_.log("start boxes: %d", (int)v.boxes.rows());
    auto it = std::find(v.allies.begin(), v.allies.end(), ally_);
    sight_shift_ = 2 * (int)(it - v.allies.begin());
}

void Reader::start(View& v, float skill) {
    read_teams(v, skill);
    read_map(v);
    read_types(v);
    started_ = true;
}

// ---- every frame ----

int Reader::def_of(int unit) {
    int d = e_.cb->Unit_getDef(e_.id, unit);
    return (d > 0 && d < (int)defs_.size()) ? d : 0;
}

// O and P lines: features appear and go. Every feature is visible to all in BAR (featureVisibility 3), so these
// are all of them. Map features are born at 0; others at the frame whose sim made them (this update is the next).
void Reader::features(View& v, int frame, bool first) {
    auto cb = e_.cb;
    const int id = e_.id;
    Common& all = *common_;
    if (all.feats_at != frame) {
        all.feats_at = frame;
        std::vector<int> raw = e_.features();
        if (raw != all.feats_raw || !all.feats_change) {
            all.feats = all.feats_raw = std::move(raw);
            std::sort(all.feats.begin(), all.feats.end());
            all.feats_change++;
        }
    }
    if (feats_change_ == all.feats_change && !first) return;
    feats_change_ = all.feats_change;
    const std::vector<int>& now = all.feats;
    std::vector<int> born, gone;
    std::set_difference(now.begin(), now.end(), feats_now_.begin(), feats_now_.end(), std::back_inserter(born));
    std::set_difference(feats_now_.begin(), feats_now_.end(), now.begin(), now.end(), std::back_inserter(gone));
    const float when = first ? 0.0f : (float)(frame - 1);
    for (int f : gone) {
        auto it = feat_row_.find(f);
        if (it != feat_row_.end()) v.feats.at(it->second, 6) = (float)(frame - 1);
    }
    for (int f : born) {
        int fd = cb->Feature_getDef(id, f);
        float p[3] = {-1, 0, -1};
        cb->Feature_getPosition(id, f, p);
        // the recorder logs Lua's current resources at creation; the interface gives the type's, and how much is left
        double left = fd >= 0 ? cb->Feature_getReclaimLeft(id, f) : 0;
        if (left <= 0) left = 1;    // 0 is also "not in sight" (BAR shows every feature, so it should not happen)
        double m = fd >= 0 ? cb->FeatureDef_getContainedResource(id, fd, metal_) * left : 0;
        double en = fd >= 0 ? cb->FeatureDef_getContainedResource(id, fd, energy_) * left : 0;
        float r[7] = {(float)f, (float)printed(p[0], "%.0f"), (float)printed(p[2], "%.0f"), (float)printed(m, "%.0f"),
                      (float)printed(en, "%.0f"), when, 1e9f};
        auto it = feat_row_.find(f);
        if (it != feat_row_.end()) {     // an id used again: game_view keeps one row per id, the newest
            std::copy(r, r + 7, v.feats.row(it->second));
        } else {
            feat_row_[f] = v.feats.rows();
            v.feats.push(r);
        }
    }
    feats_now_ = now;
}

// K lines for own and allied units, and the list of friendly units each frame.
void Reader::side(int frame) {
    Common& all = *common_;
    if (all.frame == frame) return;
    all.before = all.frame;
    all.frame = frame;
    auto cb = e_.cb;
    const int id = e_.id;
    all.born.clear(), all.gone.clear(), all.moved.clear(), all.killed.clear();
    for (int u : all.fallen) all.foes.erase(u);
    all.fallen.clear();
    std::vector<int> now = e_.friendly();
    for (int u : e_.neutral())
        if (cb->Unit_getAllyTeam(id, u) == ally_) now.push_back(u);    // own and allied nanoframes under 5%
    if (now != all.raw) {
        all.raw = now;
        std::sort(now.begin(), now.end());
        now.erase(std::unique(now.begin(), now.end()), now.end());
        std::vector<Body*> order;
        order.reserve(now.size());
        size_t k = 0;
        for (int u : now) {
            for (; k < all.order.size() && all.order[k]->uid < u; k++) all.gone.push_back(*all.order[k]);
            if (k < all.order.size() && all.order[k]->uid == u) {
                order.push_back(all.order[k++]);
                continue;
            }
            Body& b = all.body[u];
            b = Body();
            b.uid = u;
            b.def = def_of(u);
            b.team = cb->Unit_getTeam(id, u);
            float x, z;      // should it go before its first row
            e_.pos(u, x, z);
            b.x = (float)printed(x, "%.0f"), b.z = (float)printed(z, "%.0f");
            all.born.push_back(b);
            order.push_back(&b);
        }
        for (; k < all.order.size(); k++) all.gone.push_back(*all.order[k]);
        for (const Body& b : all.gone) all.body.erase(b.uid);
        all.order.swap(order);
    }
    for (Body* p : all.order) {
        Body& b = *p;
        // a finished building: nothing about it changes unseen (its death takes it out of the list, an own one's comes as an event too), so who has it
        // is asked once a second, and right before its rows are written (12-26, apexearth's idea: late in a big game most of the list is buildings).
        // Of the others, whenever queues are read
        const bool ask = b.stands ? frame % 300 == 0 || (frame + b.uid) % 30 == 0 : frame % 10 == 0;
        if (ask)
            if (const int t = cb->Unit_getTeam(id, b.uid); t >= 0 && t != b.team) {     // given, taken or an ally's who resigned (review 12-24)
                b.team = t;
                all.moved.push_back(b);
            }
        // a killed unit stays in the list through its death animation; the recorder's death row is the kill, so
        // an allied unit is dead from the frame its health first reads 0 or less (the interface sends no event for
        // allied deaths, and so no attacker)
        if (!b.stands && !b.dead && cb->Unit_getHealth(id, b.uid) <= 0) {
            float x, z;
            e_.pos(b.uid, x, z);
            b.dead = true, b.x = (float)printed(x, "%.0f"), b.z = (float)printed(z, "%.0f");
            all.killed.push_back(b);
        }
    }
}

void Reader::joins(int u, int def, int team) {
    if (team == team_ && def && (defs_[def].lab || defs_[def].con)) makers_[u] = def;
    else makers_.erase(u);
}

void Reader::leaves(int u) { makers_.erase(u); }

// K lines for own and allied units, and this seat's list of them.
void Reader::friends(View& v, int frame) {
    side(frame);
    const Common& all = *common_;
    auto dead = [&](Seen& s, const Body& b) {
        if (s.dead) return;
        const float r[7] = {(float)(frame - 1), (float)b.uid, (float)s.def, (float)s.team, b.x, b.z, -1};
        v.dead.push(r);
        s.dead = true;
    };
    auto comes = [&](const Body& b) {
        Seen& s = friends_[b.uid];
        s = Seen{b.def, b.team, false};
        joins(b.uid, b.def, b.team);
        if (trace > 0) {
            trace--;
            e_.log("trace f%d new friend %d def %d team %d bp %.3f", frame, b.uid, b.def, b.team,
                   e_.cb->Unit_getBuildProgress(e_.id, b.uid));
        }
    };
    auto goes = [&](const Body& b) {      // gone without a death row yet: reclaimed, self-destructed, taken by Lua
        auto it = friends_.find(b.uid);
        if (it == friends_.end()) return;
        dead(it->second, b);
        leaves(b.uid);
        friends_.erase(it);
    };
    if (with_ >= 0 && with_ == all.before) {
        for (const Body& b : all.gone) goes(b);
        for (const Body& b : all.born) comes(b);
        for (const Body& b : all.moved)
            if (auto it = friends_.find(b.uid); it != friends_.end() && it->second.team != b.team) {
                it->second.team = b.team;
                joins(b.uid, b.def, b.team);
                on_the_way_.erase(b.uid);
                last_queue_.erase(b.uid);
            }
        for (const Body& b : all.killed)
            if (auto it = friends_.find(b.uid); it != friends_.end()) dead(it->second, b);
    } else {      // the first frame of this seat (or one it missed): all of them
        std::vector<Body> old;
        for (auto& [u, s] : friends_)
            if (!all.body.count(u)) old.emplace_back(), old.back().uid = u;
        for (const Body& b : old) goes(b);
        for (const Body* b : all.order) {
            if (!friends_.count(b->uid)) comes(*b);
            else friends_[b->uid].team = b->team, joins(b->uid, b->def, b->team);
            if (b->dead) dead(friends_[b->uid], *b);
        }
    }
    with_ = frame;
}

// EVENT_UNIT_DESTROYED: an own unit killed now, in this sim frame (the frame the recorder's K line carries).
void Reader::own_destroyed(int frame, int unit, int attacker) {
    float x, z;
    e_.pos(unit, x, z);
    int at = attacker >= 0 ? e_.cb->Unit_getTeam(e_.id, attacker) : -1;
    auto it = friends_.find(unit);
    if (it == friends_.end() || it->second.dead) return;
    it->second.dead = true;
    float r[7] = {(float)frame, (float)unit, (float)it->second.def, (float)it->second.team, (float)printed(x, "%.0f"),
                  (float)printed(z, "%.0f"), (float)at};
    late_.insert(late_.end(), r, r + 7);
}

void Reader::enemy_destroyed(int frame, int unit, int attacker) {
    float x, z;
    e_.pos(unit, x, z);
    auto it = common_->foes.find(unit);
    int d = def_of(unit), t = e_.cb->Unit_getTeam(e_.id, unit);
    if (it != common_->foes.end()) {
        if (!d) d = it->second.def;
        if (t < 0) t = it->second.team;
        common_->fallen.push_back(unit);      // forgotten at the next frame: the other seats ask yet
    }
    int at = attacker >= 0 ? e_.cb->Unit_getTeam(e_.id, attacker) : -1;
    float r[7] = {(float)frame, (float)unit, (float)d, (float)t, (float)printed(x, "%.0f"), (float)printed(z, "%.0f"),
                  (float)at};
    late_.insert(late_.end(), r, r + 7);
}

// The engine's start state of a new unit (Unit.cpp PreInit): move state for movers and builders, the type's own or
// else the builder's; fire state when it can change it (fire control, and weapons, kamikaze or a factory), the type's
// own or else its factory's; otherwise the engine defaults. The recording has these as the orders the engine sends.
void Reader::own_created(int unit, int builder) {
    auto cb = e_.cb;
    const int id = e_.id;
    const int d = def_of(unit);
    State s;
    if (!d) {
        state_[unit] = s;
        return;
    }
    const State b = builder >= 0 && state_.count(builder) ? state_[builder] : State{};
    const bool has_builder = builder >= 0;
    const int bd = has_builder ? def_of(builder) : 0;
    if (cb->UnitDef_isAbleToMove(id, d) || cb->UnitDef_isBuilder(id, d)) {
        int m = cb->UnitDef_getMoveState(id, d);
        if (m >= 0) s.move = (float)m;
        else if (has_builder) s.move = b.move;
    }
    const bool can_fire_state = cb->UnitDef_isAbleToFireControl(id, d) &&
        (cb->UnitDef_isAbleToKamikaze(id, d) || cb->UnitDef_getWeaponMounts(id, d) > 0 || defs_[d].lab);
    if (can_fire_state) {
        int fs = cb->UnitDef_getFireState(id, d);
        if (fs >= 0) s.fire = (float)fs;
        else if (has_builder && bd && defs_[bd].lab) s.fire = b.fire;
    }
    state_[unit] = s;
}

// Every unit row goes through here: examples.unit_rows' four columns. Fire and move state, and flies when idle (fly/land
// orders we gave; the air plant's own land is not counted, as in examples.chosen_orders), for own units (the last
// state order we gave by now, else the start state); health lost: health 0..1 at the uid's last row at least 150
// frames back minus now.
std::shared_ptr<Reader::Common> Reader::common_of(int ally) {
    static std::map<int, std::weak_ptr<Common>> sides;      // the engine calls every seat from its one game thread
    std::shared_ptr<Common> c = sides[ally].lock();
    if (!c) sides[ally] = c = std::make_shared<Common>();
    return c;
}

// The orders given since the last rows: state orders, and each unit's last order.
void Reader::orders_read(View& v) {
    for (int64_t i = orders_seen_; i < v.orders.rows(); i++) {
        const float* o = v.orders.row(i);
        if ((int)o[1] == team_) {          // unit_rows col 18: the unit's last order (every order we gave)
            auto it = state_.find((int)o[2]);
            if (it == state_.end()) {      // made before we listened (the commander): its start state first
                own_created((int)o[2], -1);
                it = state_.find((int)o[2]);
            }
            if (it != state_.end()) it->second.last_order = o[0];
        }
        if (o[4] == 115 && o[16] >= 1) {
            const float q[3] = {o[0], o[2], o[8]};
            v.repeats.push(q);
        }
        if ((o[4] == 45 || o[4] == 50 || o[4] == 145) && o[16] >= 1 && (int)o[1] == team_) {
            State& s = state_[(int)o[2]];
            if (o[4] == 145) { if (o[8] == 0 || o[8] == 1) s.fly = o[8] == 0 ? 1.0f : 0.0f; }   // unit_rows col 17: 0 fly, 1 land
            else (o[4] == 45 ? s.fire : s.move) = std::min(2.0f, std::max(0.0f, o[8]));
        }
    }
    orders_seen_ = v.orders.rows();
}

// The order an own unit is on and where it points (own units only: the interface gives no other queue).
void Reader::own_order(float* r) {
    auto cb = e_.cb;
    const int id = e_.id, u = (int)r[1];
    const int d = (int)r[2];
    std::vector<float> ps(16);
    if (d && defs_[d].mobile && cb->Unit_getCurrentCommands(id, u) > 0) {
        float c = -1, tx = -1, tz = -1;
        // the unit's current order and where it points (own units only: the interface gives no other queue)
        c = (float)cb->Unit_CurrentCommand_getId(id, u, 0);
        int np = cb->Unit_CurrentCommand_getParams(id, u, 0, ps.data(), (int)ps.size());
        if (np >= 3) {
            tx = ps[0];
            tz = ps[2];
        } else if (np == 1) {
            int t = (int)ps[0];
            float px = 0, pz = 0;
            if (t >= 0 && t < max_units_) e_.pos(t, px, pz);
            bool known = t >= 0 && t < max_units_ && (px != 0 || pz != 0);
            tx = known ? px : -1;
            tz = known ? pz : -1;
        }
        tx = (float)printed(tx, "%.0f");
        tz = (float)printed(tz, "%.0f");
        r[11] = c, r[12] = tx, r[13] = tz;
    }
}

// What only its own player sees of a unit: its fire and move state, how long it has stood idle.
void Reader::own_row(float* r) {
    const int frame = (int)r[0], u = (int)r[1];
    auto it = state_.find(u);
    if (it == state_.end()) {      // made before we listened (the commander at the start): its start state now
        own_created(u, -1);
        it = state_.find(u);
    }
    if (it != state_.end()) {
        // unit_rows col 19: idle (takes orders, no current order, an empty queue as of the last queue lines,
        // written after this frame's unit rows) since the first row of this idle run
        const int d = (int)r[2];
        auto q = last_queue_.find(u);
        const bool empty = q == last_queue_.end() || q->second.empty() || q->second[0] == 0;
        const bool idle = d > 0 && d < (int)defs_.size() && defs_[d].takes && r[9] >= 1 && r[11] == -1 && empty;
        if (!idle) it->second.idle_since = -1;
        else if (it->second.idle_since < 0) it->second.idle_since = (float)frame;
        const State& s = it->second;
        r[14] = s.fire, r[15] = s.move, r[17] = s.fly, r[18] = s.last_order, r[19] = s.idle_since;
    }
}

// Columns 16, 20, 21 from the unit's earlier rows, and this row into them.
void Reader::side_past(Row& r) {
    Past& p = common_->past[(int)r[1]];
    const int frame = (int)r[0];
    const float h = std::min(1.0f, std::max(0.0f, r[8]));    // a crashing plane goes below 0
    auto& q = p.hp;
    while (q.size() >= 2 && q[1].first <= frame - 150) q.pop();
    // the earlier row within 60 frames more (examples.HURT_SLACK): an id reused after a death is not compared
    r[16] = q.size() && q[0].first <= frame - 150 && q[0].first >= frame - 210 ? std::max(q[0].second - h, 0.0f) : 0.0f;
    q.push({frame, h});
    // cols 20, 21: elmos from its latest row at least 10 and 30 s back (not more than 60 frames further), -1 without one
    auto& w = p.pos;
    while (w.size() >= 2 && w[1].frame <= frame - 900) w.pop();
    for (int k = 0; k < 2; k++) {
        const int back = k ? 900 : 300;
        r[20 + k] = -1;
        for (size_t i = w.size(); i-- > 0;)
            if (w[i].frame <= frame - back) {
                const float dx = r[4] - w[i].x, dz = r[5] - w[i].z;
                if (w[i].frame >= frame - back - 60) r[20 + k] = std::sqrt(dx * dx + dz * dz);
                break;
            }
    }
    w.push({frame, r[4], r[5]});
}

// N lines: own and allied buildings going up, as unit rows with sight 0 (game_view's conversion). The recording has
// them for every team; the tokenizer reads only friendly ones.
// U lines. Own and allied units: all. Enemies: those in this ally team's sight (sight bits 3) or on radar (2).
void Reader::side_rows(const View& v, int frame, bool statics) {
    Common& all = *common_;
    if (all.rows_at == frame) return;
    all.rows_at = frame;
    all.rows.clear();
    all.fin.clear();
    auto cb = e_.cb;
    const int id = e_.id;
    const State none;
    auto facing = [&](int u, int d) {      // col 22: which way a building faces (own and allied: the engine tells no other)
        return d > 0 && d < (int)defs_.size() && v.stats.at(d, 4) <= 0 ? (float)(cb->Unit_getBuildingFacing(id, u) & 3) : -1.0f;
    };
    auto put = [&](Row& r) {
        side_past(r);
        all.rows.push_back(r);
    };
    for (Body* p : all.order) {
        Body& s = *p;
        if (!s.def || !defs_[s.def].statik || s.stands) continue;
        float x, z;
        e_.pos(s.uid, x, z);
        s.x = (float)printed(x, "%.0f"), s.z = (float)printed(z, "%.0f");      // for its death row, should it fall before its first unit row
        if (!cb->Unit_isBeingBuilt(id, s.uid)) {
            if (s.going_up) all.fin.push_back(s.uid);
            s.going_up = false;
            s.stands = true;
            continue;
        }
        s.going_up = true;
        const float bp = (float)printed(cb->Unit_getBuildProgress(id, s.uid), "%.3f");
        Row r = {(float)frame, (float)s.uid, (float)s.def, (float)s.team, s.x, s.z, 0, 0, bp, bp, 0, -1, -1, -1,
                 none.fire, none.move, 0, none.fly, none.last_order, none.idle_since, -1, -1, facing(s.uid, s.def)};
        put(r);
    }
    all.up = all.rows.size();
    auto row = [&](int u, int d, int team, int bits, bool knows, float face, const Body* fixed = nullptr) {
        float x, z;
        float vel[3] = {0, 0, 0};
        if (fixed) {      // a finished building of the side: it stands where it stood
            x = fixed->x, z = fixed->z;
        } else {
            e_.pos(u, x, z);
            cb->Unit_getVel(id, u, vel);
        }
        double hs = 0, bs = 0;
        if (knows) {
            hs = cb->Unit_getHealth(id, u) / std::max((double)cb->Unit_getMaxHealth(id, u), 1.0);
            bs = cb->Unit_getBuildProgress(id, u);
        }
        Row r = {(float)frame, (float)u, (float)d, (float)team, (float)printed(x, "%.0f"), (float)printed(z, "%.0f"),
                 (float)printed(vel[0] * 30.0, "%.1f"), (float)printed(vel[2] * 30.0, "%.1f"), (float)printed(hs, "%.2f"), (float)printed(bs, "%.2f"),
                 (float)(bits << sight_shift_), -1, -1, -1, none.fire, none.move, 0, none.fly, none.last_order, none.idle_since, -1, -1, face};
        put(r);
    };
    for (Body* p : all.order) {
        Body& s = *p;
        if (!s.def || !(defs_[s.def].mobile || statics)) continue;
        if (s.face == -2) s.face = facing(s.uid, s.def);
        row(s.uid, s.def, s.team, 3, true, s.face, s.fixed ? &s : nullptr);
        s.x = all.rows.back()[4], s.z = all.rows.back()[5];
        s.fixed = s.stands;
    }
    std::vector<int> los = e_.enemies_los();
    // neutral units of other ally teams (their fresh nanoframes, gaia's critters) are in the recording like any
    // other unit; the interface names their ally team only while they are in sight
    std::vector<int> others = e_.enemies_los_radar();
    for (int u : e_.neutral()) {
        int a = cb->Unit_getAllyTeam(id, u);
        if (a == ally_) continue;
        others.push_back(u);
        if (a >= 0) los.push_back(u);
    }
    std::sort(los.begin(), los.end());
    for (int u : others) {
        bool insight = std::binary_search(los.begin(), los.end(), u);
        int d = def_of(u), t = cb->Unit_getTeam(id, u);
        Seen& mem = all.foes[u];
        if (d) mem.def = d;
        if (t >= 0) mem.team = t;
        // a dot never seen: its type stays 0 (row 0 of stats is empty) and its team the first enemy team
        if (!d) d = mem.def;
        if (t < 0) t = mem.team >= 0 ? mem.team : (enemy_teams_.empty() ? -1 : enemy_teams_[0]);
        bool mobile = d ? defs_[d].mobile : true;
        if (!(mobile || statics)) continue;
        row(u, d, t, insight ? 3 : 2, insight, -1);
    }
}

// The side's rows into this seat's View, its own units with what only it knows of them.
void Reader::rows(View& v, int frame, bool statics) {
    orders_read(v);
    side_rows(v, frame, statics);
    const Common& all = *common_;
    for (int u : all.fin) {
        const float fr[2] = {(float)frame, (float)u};
        v.fin.push(fr);
    }
    auto some = [&](size_t from, size_t to) {
        for (size_t i = from; i < to; i++) {
            if ((int)all.rows[i][3] != team_) {
                v.units.push(all.rows[i].data());
                continue;
            }
            Row r = all.rows[i];
            if (i >= all.up) own_order(r.data());
            own_row(r.data());
            v.units.push(r.data());
        }
    };
    some(0, all.up);              // the recorder writes N (writeEco) before U (sample) in a frame
    econ_row(v, frame);
    v.enemy_coms = (int)e_.cb->Team_getRulesParamFloat(e_.id, team_, "enemyComCount", -1.0f);
    some(all.up, all.rows.size());
}

// R line, own team: metal current storage pull income expense, then energy the same.
void Reader::econ_row(View& v, int frame) {
    auto cb = e_.cb;
    const int id = e_.id;
    float r[12] = {(float)frame, (float)team_};
    int i = 2;
    for (int res : {metal_, energy_}) {
        r[i++] = (float)printed(cb->Economy_getCurrent(id, res), "%.1f");
        r[i++] = (float)printed(cb->Economy_getStorage(id, res), "%.0f");
        r[i++] = (float)printed(cb->Economy_getPull(id, res), "%.2f");
        r[i++] = (float)printed(cb->Economy_getIncome(id, res), "%.2f");
        r[i++] = (float)printed(cb->Economy_getUsage(id, res), "%.2f");
    }
    v.econ.push(r);
}

// Q lines: an own builder's or lab's queue when it changed; items as itemStr(): cmd,x,z | cmd,u<uid> | cmd.
void Reader::queue_rows(View& v, int frame) {
    auto cb = e_.cb;
    const int id = e_.id;
    std::vector<float> ps(16);
    std::unordered_map<int, std::vector<float>> seen;
    seen.reserve(last_queue_.size() + 16);
    for (auto& [u, def] : makers_) {
        int n = cb->Unit_getCurrentCommands(id, u);
        std::vector<float> q{(float)n};
        for (int i = 0; i < std::min(n, MAX_ITEMS); i++) {
            int c = cb->Unit_CurrentCommand_getId(id, u, i);
            int np = cb->Unit_CurrentCommand_getParams(id, u, i, ps.data(), (int)ps.size());
            if (np >= 3)
                q.insert(q.end(), {(float)c, (float)printed(ps[0], "%.0f"), (float)printed(ps[2], "%.0f"), -1});
            else if (np == 1 && c != CMD_REMOVE)
                q.insert(q.end(), {(float)c, 0, 0, (float)(int64_t)ps[0]});
            else
                q.insert(q.end(), {(float)c, 0, 0, -1});
        }
        if (auto w = on_the_way_.find(u); w != on_the_way_.end()) {
            auto& way = w->second;
            size_t shown = 0;       // the last one the queue has: those before it arrived too
            for (size_t k = 0; k < way.size(); k++) {
                bool here = frame - way[k].frame > 45;
                for (size_t i = 1; i + 3 < q.size() && !here; i += 4)
                    here = q[i] == way[k].cmd && std::fabs(q[i + 1] - way[k].x) <= 8 && std::fabs(q[i + 2] - way[k].z) <= 8 && q[i + 3] == way[k].target;
                if (here) shown = k + 1;
            }
            way.erase(way.begin(), way.begin() + shown);
            for (const Sent& s : way) {
                if (!s.shift) q.assign(1, 0.0f);
                q[0] += 1;
                if ((q.size() - 1) / 4 < (size_t)MAX_ITEMS) q.insert(q.end(), {s.cmd, s.x, s.z, s.target});
            }
            if (way.empty()) on_the_way_.erase(w);
        }
        n = (int)q[0];
        auto it = last_queue_.find(u);
        if (it == last_queue_.end() || it->second != q) {
            int64_t cnt = (int64_t)(q.size() - 1) / 4;
            v.queues.insert(v.queues.end(), {frame, u, n, v.qitems.rows(), cnt});
            for (size_t i = 1; i + 3 < q.size(); i += 4) v.qitems.push(&q[i]);
        }
        seen[u] = std::move(q);
    }
    last_queue_.swap(seen);
}

void Reader::sent(int unit, int cmd, int mods, const std::vector<float>& p, int frame) {
    const auto f = friends_.find(unit);
    if (f == friends_.end() || !f->second.def || !defs_[f->second.def].con || defs_[f->second.def].lab || (mods & 12)) return;
    const bool place = p.size() >= 3;
    if (!(cmd < 0 && place) && cmd != 10 && cmd != 16 && cmd != 20 && cmd != 25 && cmd != 40 && cmd != 90) return;
    if (!place && p.size() != 1) return;
    if (cmd < 0 && (mods & 1)) {        // onto a queued building: the engine takes that one out and adds nothing (CommandAI::GetCancelQueued; review 12-24)
        auto cb = e_.cb;
        const int id = e_.id, n = std::min(cb->Unit_getCurrentCommands(id, unit), MAX_ITEMS);
        float q[16];
        for (int i = 0; i < n; i++) {
            const int c = cb->Unit_CurrentCommand_getId(id, unit, i);
            if (c >= 0 || cb->Unit_CurrentCommand_getParams(id, unit, i, q, 16) < 3) continue;
            if (std::fabs(q[0] - p[0]) * 2 <= std::max(cb->UnitDef_getXSize(id, -c), cb->UnitDef_getXSize(id, -cmd)) * 8 &&
                std::fabs(q[2] - p[2]) * 2 <= std::max(cb->UnitDef_getZSize(id, -c), cb->UnitDef_getZSize(id, -cmd)) * 8) return;
        }
    }
    on_the_way_[unit].push_back({frame, (mods & 1) != 0, (float)cmd, place ? (float)printed(p[0], "%.0f") : 0.0f,
                                 place ? (float)printed(p[2], "%.0f") : 0.0f, place ? -1.0f : (float)(int64_t)p[0]});
}

void Reader::update(View& v, int frame) {
    for (size_t i = 0; i < late_.size(); i += 7) v.dead.push(&late_[i]);
    late_.clear();
    const double t0 = work_ms();
    features(v, frame, !feats_started_);
    feats_started_ = true;
    const double t1 = work_ms();
    friends(v, frame);
    const double t2 = work_ms();
    if (frame % 10 == 0) {
        for (auto& [k, d] : hits_) {
            const float r[4] = {(float)frame, (float)k.first, (float)k.second, (float)printed(d, "%.0f")};
            v.hits.push(r);
        }
        hits_.clear();
    }
    if (frame % 30 == 0) {
        side_rows(v, frame, frame % 300 == 0);
    }
    const double t3 = work_ms();
    if (frame % 30 == 0) rows(v, frame, frame % 300 == 0);
    const double t4 = work_ms();
    if (frame % 10 == 0) queue_rows(v, frame);
    if (const double t5 = work_ms(); t5 - t0 > 4)
        e_.log("slow read f%d: %.1f ms: wrecks %.1f, units %.1f, the side's rows %.1f, own rows %.1f, queues %.1f; %zu units, %zu rows", frame, t5 - t0,
               t1 - t0, t2 - t1, t3 - t2, t4 - t3, t5 - t4, friends_.size(), common_->rows.size());
}

}  // namespace bl
