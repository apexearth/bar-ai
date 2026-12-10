// Unit stats from the live game's C/E/W lines in armynet_static.txt (tools/armynet/livedefs.py; the bot's
// ArmyNetWriteDefs). The features are unitstats.py vector and d_line, movement.py and economy.py, computed in double
// in the order Python computes them, so serve and the helper read identical numbers.
#include <algorithm>
#include <charconv>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <map>
#include <set>
#include <sstream>

#include "armynet.h"

#pragma fp_contract(off)

namespace armynet {

namespace {

double num(const std::string& s) {
    double v = 0.0;
    const char* b = s.data();
    if (*b == '+') b++;
    std::from_chars(b, s.data() + s.size(), v);
    return v;
}

std::vector<std::string> split(const std::string& ln) {
    std::vector<std::string> p;
    std::istringstream is(ln);
    std::string w;
    while (is >> w) p.push_back(w);
    return p;
}

// Python's round(x, nd): the exact decimal value of x rounded half-even at nd places (CPython double_round)
double py_round(double x, int nd) {
    if (!std::isfinite(x)) return x;
    char buf[512];
    std::snprintf(buf, sizeof(buf), "%.80f", x);
    std::string s(buf);
    const size_t dot = s.find('.');
    const size_t cut = dot + 1 + nd;
    bool up = false;
    if (s[cut] > '5') {
        up = true;
    } else if (s[cut] == '5') {
        bool rest = false;
        for (size_t i = cut + 1; i < s.size(); i++) rest |= s[i] != '0';
        const char last = nd > 0 ? s[cut - 1] : s[dot - 1];
        up = rest || ((last - '0') % 2 == 1);
    }
    std::string keep = s.substr(0, nd > 0 ? cut : dot);
    if (up) {
        int i = static_cast<int>(keep.size()) - 1;
        for (; i >= 0; i--) {
            if (keep[i] == '.' || keep[i] == '-') continue;
            if (keep[i] == '9') {
                keep[i] = '0';
            } else {
                keep[i]++;
                break;
            }
        }
        if (i < 0 || keep[i] == '-') keep.insert(keep[0] == '-' ? 1 : 0, "1");
    }
    return std::strtod(keep.c_str(), nullptr);
}

double py_round0(double x) { return std::nearbyint(x); }

const double RAD_TO_DEG = 180.0 / 3.14159265358979323846;  // CPython math.degrees

struct Weapon {
    std::string type;
    double range, reload, salvo, projectiles, aoe, speed, high, paralyzer, stockpile, interceptor;
    uint32_t only;
    std::vector<double> damages;
};

struct Def {
    double v[27];  // livedefs.py E_KEYS
    std::vector<Weapon> weapons;
};
enum { METAL, HEALTH, SPEED, TURN, ACCEL, SIGHT, RADAR, JAMMER, CLOAK, STEALTH, SHIELD, FLY, FX, FZ, ARMOR, MCLASS, SUB,
       MAXSLOPE, DEPTH, EXTRACTS, EMAKE, EUPKEEP, WIND, TIDAL, CONV_CAP, CONV_EFF, NWEAP };

std::set<std::string> names_of(const std::map<int, std::string>& cats, uint32_t mask, bool upper) {
    std::set<std::string> o;
    for (auto& [b, n] : cats)
        if (mask & (1u << b)) {
            std::string s = n;
            for (auto& c : s) c = static_cast<char>(upper ? std::toupper(static_cast<unsigned char>(c))
                                                          : std::tolower(static_cast<unsigned char>(c)));
            o.insert(s);
        }
    return o;
}

double pmax(double a, double b) { return b > a ? b : a; }  // Python max(a, b)
double pmin(double a, double b) { return b < a ? b : a; }

// unitstats.UnitStats.vector
void vector_of(const Def& u, const std::map<int, std::string>& cats, int i_def, int i_vtol, double* v) {
    for (int i = 0; i < STAT_F; i++) v[i] = 0.0;
    v[0] = std::log1p(pmax(u.v[HEALTH], 0.0)) / 10;
    v[1] = std::log1p(pmax(u.v[METAL], 0.0)) / 10;
    v[2] = u.v[SPEED] / 100;
    v[3] = u.v[TURN] / 1000;
    v[4] = u.v[ACCEL] / 1;
    v[5] = u.v[SIGHT] / 1000;
    v[6] = u.v[RADAR] / 1000;
    v[7] = u.v[JAMMER] / 1000;
    v[8] = u.v[CLOAK] != 0 ? 1.0 : 0.0;
    v[9] = u.v[STEALTH] != 0 ? 1.0 : 0.0;
    v[10] = std::log1p(pmax(u.v[SHIELD], 0.0)) / 10;
    v[11] = u.v[FLY] != 0 ? 1.0 : 0.0;
    v[12] = std::pow(u.v[FX] * u.v[FZ], 0.5) / 10;
    for (int t = 0; t < 2; t++) {
        const int base = t == 0 ? 13 : 24, idx = t == 0 ? i_def : i_vtol;
        double rng = 0, dps = 0, volley = 0, reload = 0, aoe = 0, spd = 0, high = 0, para = 0, stock = 0, n = 0;
        for (const auto& w : u.weapons) {
            std::string ty = w.type;
            for (auto& c : ty) c = static_cast<char>(std::tolower(static_cast<unsigned char>(c)));
            if (w.interceptor != 0 || ty == "shield") continue;
            const auto o = names_of(cats, w.only, true);
            bool g = true, a = true;
            if (!o.empty()) {
                a = o.count("VTOL") > 0;
                g = o.size() > (a ? 1u : 0u);
            }
            if (!(t == 0 ? g : a)) continue;
            const auto& dm = w.damages;
            const double d = idx < static_cast<int>(dm.size()) ? dm[idx] : (dm.empty() ? 0.0 : dm[0]);
            if (d <= 1.0) continue;
            const double per = d * pmax(w.salvo != 0 ? w.salvo : 1.0, 1.0) * pmax(w.projectiles != 0 ? w.projectiles : 1.0, 1.0);
            const double rl = pmax(w.reload != 0 ? w.reload : 1.0, 0.03);
            n += 1;
            dps += per / rl;
            volley = pmax(volley, per);
            rng = pmax(rng, w.range);
            reload = pmax(reload, rl);
            aoe = pmax(aoe, w.aoe);
            spd = pmax(spd, w.speed);
            high = pmax(high, w.high == 1.0 ? 1.0 : 0.0);
            para = pmax(para, w.paralyzer != 0 ? 1.0 : 0.0);
            stock = pmax(stock, w.stockpile != 0 ? 1.0 : 0.0);
        }
        const double r[11] = {n != 0 ? 1.0 : 0.0, rng / 1000, std::log1p(dps) / 10, std::log1p(volley) / 10,
                              pmin(reload, 30.0) / 10, aoe / 100, spd / 1000, high, para, stock, n / 4};
        for (int i = 0; i < 11; i++) v[base + i] = r[i];
    }
}

// unitstats.UnitStats.d_line
void d_line_of(const Def& u, const std::map<int, std::string>& cats, double* out) {
    double rng = 0, ground = 0, aa = 0;
    for (const auto& w : u.weapons) {
        const double d = w.damages.empty() ? 0.0 : w.damages[0];
        const double per = d * (w.salvo != 0 ? w.salvo : 1.0) * (w.projectiles != 0 ? w.projectiles : 1.0) /
                           pmax(w.reload != 0 ? w.reload : 1.0, 0.03);
        const auto only = names_of(cats, w.only, false);
        if (only.count("vtol") && !(only.count("notair") || only.count("surface") || only.count("ground"))) {
            aa += per;
        } else {
            ground += per;
            rng = pmax(rng, w.range);
        }
    }
    const double r[9] = {py_round0(u.v[METAL]), py_round0(u.v[HEALTH]), py_round(u.v[SPEED], 1), py_round0(rng),
                         py_round(ground, 1), py_round(aa, 1), py_round0(u.v[SIGHT]), py_round0(u.v[RADAR]),
                         py_round0(u.v[JAMMER])};
    for (int i = 0; i < 9; i++) out[i] = r[i];
}

// livedefs.LiveDefs.movement
void movement_of(const Def& u, double* m) {
    const double AMPH = 5000.0;
    auto set = [&](double a, double b, double c, double d, double e) { m[0] = a, m[1] = b, m[2] = c, m[3] = d, m[4] = e; };
    if (u.v[FLY] != 0) return set(1, 1, 0, 1, 1);
    const int mc = static_cast<int>(u.v[MCLASS]);
    if (mc < 0) return set(0, 0, 0, 0, 0);
    if (mc == 3) return set(0, 1, u.v[SUB] > 0 ? 1.0 : 0.0, 1, 1);
    const double deg = std::acos(pmin(pmax(1.0 - u.v[MAXSLOPE], -1.0), 1.0)) * RAD_TO_DEG;  // BAR /1.5, engine x1.5
    const double slope = pmin(deg / 90.0, 1.0);
    if (mc == 2) return set(1, 1, 0, slope, 1);
    const double depth = pmin(u.v[DEPTH], AMPH);
    const double wade = std::log1p(pmax(depth, 0.0)) / std::log1p(AMPH);
    set(1, 0, depth >= AMPH ? 1.0 : 0.0, slope, wade);
}

// livedefs.LiveDefs.income
double income_of(const Def& u) {
    const double e = u.v[EMAKE] + pmax(-u.v[EUPKEEP], 0.0) + u.v[WIND] * 0.5 + u.v[TIDAL] * 18.0;
    const double v = u.v[EXTRACTS] * 2000.0 + e / 60.0 + u.v[CONV_CAP] * u.v[CONV_EFF];
    return v > 0 ? py_round(v, 4) : 0.0;
}

}  // namespace

bool UnitTable::from_static(const std::string& path, std::string& err) {
    std::ifstream f(path, std::ios::binary);
    if (!f) {
        err = "no static file " + path;
        return false;
    }
    std::map<int, std::string> names, cats;
    std::map<int, Def> defs;
    std::vector<int> e_order;
    std::string ln;
    while (std::getline(f, ln)) {
        if (!ln.empty() && ln.back() == '\r') ln.pop_back();
        auto p = split(ln);
        if (p.size() < 2) continue;
        if (p[0] == "D" && p.size() >= 3) {
            names[std::stoi(p[1])] = p[2];
        } else if (p[0] == "C" && p.size() >= 3) {
            cats[std::stoi(p[1])] = p[2];
        } else if (p[0] == "E" && p.size() == 2 + 27) {
            const int id = std::stoi(p[1]);
            if (!defs.count(id)) e_order.push_back(id);
            Def& d = defs[id];
            for (int i = 0; i < 27; i++) d.v[i] = num(p[2 + i]);
        } else if (p[0] == "W" && p.size() >= 2 + 14) {
            Weapon w;
            w.type = p[2];
            double* fs[] = {&w.range, &w.reload, &w.salvo, &w.projectiles, &w.aoe, &w.speed, &w.high, &w.paralyzer,
                            &w.stockpile, &w.interceptor};
            for (int i = 0; i < 10; i++) *fs[i] = num(p[3 + i]);
            w.only = static_cast<uint32_t>(std::strtoull(p[13].c_str(), nullptr, 10));
            for (size_t i = 16; i < p.size(); i++) w.damages.push_back(num(p[i]));
            defs[std::stoi(p[1])].weapons.push_back(std::move(w));
        }
    }
    if (defs.empty()) {
        err = "the static file has no unit stats (E lines): the bot predates live definitions";
        return false;
    }
    std::vector<std::pair<int, int>> flyers;  // armor index, flying types; first seen first (Counter.most_common)
    for (int id : e_order) {
        const Def& d = defs[id];
        if (d.v[FLY] == 0) continue;
        const int a = static_cast<int>(d.v[ARMOR]);
        auto it = std::find_if(flyers.begin(), flyers.end(), [a](const auto& x) { return x.first == a; });
        if (it == flyers.end())
            flyers.push_back({a, 1});
        else
            it->second++;
    }
    std::stable_sort(flyers.begin(), flyers.end(), [](const auto& x, const auto& y) { return x.second > y.second; });
    const int vtol = flyers.empty() ? 0 : flyers[0].first;
    air_armor = vtol;
    for (auto& [a, n] : flyers) armor_note += (armor_note.empty() ? "" : ", ") + std::to_string(a) + ": " +
                                              std::to_string(n) + " flying types";
    const int nrow = 1 + 9 + 5 + 1 + STAT_F;
    unknown.assign(nrow, 0.0);
    unknown[10] = 1.0, unknown[13] = 0.5;  // movement.py's unknown unit: a land unit of middling reach
    for (auto& [id, d] : defs) {
        auto it = names.find(id);
        if (it == names.end()) continue;
        std::vector<double> r(nrow, 0.0);
        const double inc = income_of(d);
        r[0] = inc > 0 ? 1.0 : 0.0;
        d_line_of(d, cats, &r[1]);
        movement_of(d, &r[10]);
        r[15] = inc;
        vector_of(d, cats, 0, vtol, &r[16]);
        rows[it->second] = std::move(r);
    }
    return true;
}

const std::vector<double>& UnitTable::get(const std::string& name) const {
    auto it = rows.find(name);
    return it == rows.end() ? unknown : it->second;
}

}  // namespace armynet
