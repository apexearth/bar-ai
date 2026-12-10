// Reading the AI's files (serve.py read_static / read_state) and the per-def tables (data.py Game._setup, absence_ctx).
#include <algorithm>
#include <charconv>
#include <cmath>
#include <cstring>
#include <fstream>
#include <sstream>

#include "armynet.h"
#include "npmath.h"

#pragma fp_contract(off)

namespace armynet {

static const char* CLASSES[] = {"static", "builder", "com", "army", "air", "radar", "jammer", "other"};

static double to_d(const std::string& s) {
    double v = 0.0;
    const char* b = s.data();
    const char* e = b + s.size();
    if (*b == '+') b++;
    auto r = std::from_chars(b, e, v);
    if (r.ec != std::errc()) {
        if (s == "nan" || s == "-nan") return NAN;
        if (s == "inf") return INFINITY;
        if (s == "-inf") return -INFINITY;
    }
    return v;
}

static std::vector<std::string> split(const std::string& ln) {
    std::vector<std::string> p;
    std::istringstream is(ln);
    std::string w;
    while (is >> w) p.push_back(w);
    return p;
}

bool read_static(const std::string& path, const UnitTable& table, Static& s, std::string& err) {
    std::ifstream f(path, std::ios::binary);
    if (!f) {
        err = "no static file " + path;
        return false;
    }
    std::string ln;
    while (std::getline(f, ln)) {
        if (!ln.empty() && ln.back() == '\r') ln.pop_back();
        auto p = split(ln);
        if (p.empty()) continue;
        const std::string& k = p[0];
        if (k == "D" && p.size() >= 4) {
            const auto& u = table.get(p[2]);
            std::array<float, 18> r{};
            r[0] = static_cast<float>(to_d(p[1]));
            int c = 7;
            for (int i = 0; i < 8; i++)
                if (p[3] == CLASSES[i]) c = i;
            r[1] = static_cast<float>(c);
            for (int i = 0; i < 9; i++) r[2 + i] = static_cast<float>(p.size() >= 13 ? to_d(p[4 + i]) : u[1 + i]);
            r[11] = (p[3] == "static" && u[0] > 0) ? 1.0f : 0.0f;  // an economy building: static, with income
            s.known += table.has(p[2]) ? 1 : 0;
            for (int i = 0; i < 5; i++) r[12 + i] = static_cast<float>(u[10 + i]);
            r[17] = static_cast<float>(u[15]);
            s.defs.push_back(r);
            s.names.push_back(p[2]);
            s.stat_rows.insert(s.stat_rows.end(), u.begin() + 16, u.end());
        } else if (k == "T" && p.size() >= 4) {
            s.teams.push_back({static_cast<float>(std::stoi(p[1])), static_cast<float>(std::stoi(p[2])),
                               p[3] == "true" ? 1.0f : 0.0f, -1.0f});
        } else if (k == "Y") {
            for (size_t i = 1; i < p.size(); i++) s.air_defs.push_back(static_cast<int64_t>(to_d(p[i])));
        } else if (k == "X") {  // armynet_air_rules: types the bridge never holds, added to whichever keep list applies
            for (size_t i = 1; i < p.size(); i++) s.extra_keep.push_back(static_cast<int64_t>(to_d(p[i])));
        } else if (k == "K") {
            s.has_keep = true;
            for (size_t i = 1; i < p.size(); i++) s.keep_defs.push_back(static_cast<int64_t>(to_d(p[i])));
        } else if (k == "A") {
            s.allies.clear();
            for (size_t i = 1; i < p.size(); i++) s.allies.push_back(std::stoi(p[i]));
        } else if (k == "Q" && p.size() >= 3) {
            s.holders.push_back({std::stoi(p[1]), std::stoi(p[2])});
        } else if (k == "S" && p.size() >= 4) {
            s.spots.push_back({static_cast<float>(to_d(p[2])), static_cast<float>(to_d(p[3]))});
        } else if (k == "V" && p.size() >= 4) {
            s.mapx = std::stoi(p[2]);
            s.mapz = std::stoi(p[3]);
        } else if (k == "H" && p.size() >= 2) {
            int step = std::stoi(p[1]);
            std::vector<float> h;
            for (size_t i = 2; i < p.size(); i++) h.push_back(static_cast<float>(to_d(p[i])));
            int nx = 0;
            for (int x = step / 2; x <= s.mapx; x += step) nx++;
            s.hx = nx;
            s.hy = nx ? static_cast<int>(h.size()) / nx : 0;
            h.resize(static_cast<size_t>(s.hy) * nx);
            s.heights = std::move(h);
        }
    }
    return true;
}

bool parse_state(const char* text, size_t len, State& st, bool enemy_hits) {
    st.units.clear();
    st.hits.clear();
    st.zone_off.clear();
    st.air_model.clear();
    st.has_air = false;
    size_t i = 0;
    bool first = true, ended = false;
    std::string ln;
    while (i < len) {
        size_t j = i;
        while (j < len && text[j] != '\n' && text[j] != '\r') j++;
        ln.assign(text + i, j - i);
        if (j < len && text[j] == '\r' && j + 1 < len && text[j + 1] == '\n') j++;
        i = j + 1;
        ended = ln.rfind("E ", 0) == 0;
        if (first) {
            if (ln.rfind("F ", 0) != 0) return false;
            st.frame = std::stoll(split(ln)[1]);
            first = false;
            continue;
        }
        if (ln.size() > 2 && ln[0] == 'U' && ln[1] == ' ') {
            auto p = split(ln);
            Row r{};
            for (int c = 0; c < NCOL && c + 1 < static_cast<int>(p.size()); c++) r.v[c] = static_cast<float>(to_d(p[c + 1]));
            st.units.push_back(r);
        } else if (ln.size() > 2 && ln[0] == 'J' && ln[1] == ' ') {
            auto p = split(ln);
            st.has_air = true;
            if (p.size() >= 3 && std::stoi(p[2]) == 1) st.air_model.insert(std::stoi(p[1]));
        } else if (ln.size() > 2 && ln[0] == 'Z' && ln[1] == ' ') {
            auto p = split(ln);
            if (p.size() >= 3 && std::stoi(p[2]) == 0) st.zone_off.insert(std::stoi(p[1]));
        } else if (ln.size() > 2 && ln[0] == 'X' && ln[1] == ' ') {
            auto p = split(ln);
            Hit h{};
            for (int c = 0; c < 4 && c + 1 < static_cast<int>(p.size()); c++) h.v[c] = static_cast<float>(to_d(p[c + 1]));
            st.hits.push_back(h);
        } else if (enemy_hits && ln.size() > 2 && ln[0] == 'Y' && ln[1] == ' ') {  // Y frame victim damage: no attacker
            auto p = split(ln);
            if (p.size() < 4) continue;
            Hit h{};
            h.v[0] = static_cast<float>(to_d(p[1])), h.v[1] = -1.0f, h.v[2] = static_cast<float>(to_d(p[2]));
            h.v[3] = static_cast<float>(to_d(p[3]));
            st.hits.push_back(h);
        }
    }
    return !first && ended;
}

static void grid_heights(const Static& s, std::vector<float>& out) {
    out.assign(3 * G * G, 0.0f);
    if (s.heights.empty()) return;
    const int ny = s.hy, nx = s.hx;
    const float* h = s.heights.data();
    std::vector<int64_t> cnt(G * G, 0);
    std::vector<double> sum(G * G, 0.0), water(G * G, 0.0);
    std::vector<float> mx(G * G, 0.0f);
    for (int y = 0; y < ny; y++) {
        int ry = std::min((y * G) / ny, G - 1);
        for (int x = 0; x < nx; x++) {
            int rx = std::min((x * G) / nx, G - 1);
            int c = ry * G + rx;
            float v = h[y * nx + x];
            float gy = std::fabs((y + 1 < ny ? h[(y + 1) * nx + x] : h[y * nx + x]) - v);
            float gx = std::fabs((x + 1 < nx ? h[y * nx + x + 1] : v) - v);
            float steep = std::max(gx, gy) / 64.0f;
            cnt[c]++;
            sum[c] += static_cast<double>(v);
            water[c] += v < 0 ? 1.0 : 0.0;
            if (steep > mx[c] || mx[c] != mx[c]) mx[c] = std::max(mx[c], steep);
        }
    }
    std::vector<double> mean(G * G);
    for (int c = 0; c < G * G; c++) {
        double n = static_cast<double>(std::max<int64_t>(cnt[c], 1));
        mean[c] = sum[c] / n;
        water[c] = water[c] / n;
    }
    double mu = np::mean_f64(mean.data(), G * G);
    std::vector<double> sq(G * G);
    for (int c = 0; c < G * G; c++) {
        double d = mean[c] - mu;
        sq[c] = d * d;
    }
    double sd = np::sqrt(np::mean_f64(sq.data(), G * G));
    for (int c = 0; c < G * G; c++) {
        out[c] = static_cast<float>((mean[c] - mu) / (sd + 1.0));
        out[G * G + c] = static_cast<float>(water[c]);
        out[2 * G * G + c] = std::min(mx[c], 3.0f);
    }
}

void build_tables(const Static& s, Tables& t) {
    int maxid = 0;
    for (auto& r : s.defs) maxid = std::max(maxid, static_cast<int>(r[0]));
    const int nd = t.nd = maxid + 1;
    t.cls.assign(nd, 0);
    for (auto* v : {&t.metal, &t.hp, &t.speed, &t.range, &t.g, &t.a, &t.sight, &t.radar, &t.income}) v->assign(nd, 0.0f);
    t.eco.assign(nd, 0);
    t.move.assign(nd, {0, 0, 0, 0, 0});
    t.stat.assign(static_cast<size_t>(nd) * STAT_F, 0.0f);
    t.a_static.assign(nd, 0);
    t.a_sight.assign(nd, 0.0f);
    for (size_t i = 0; i < s.defs.size(); i++) {
        const auto& r = s.defs[i];
        int d = static_cast<int>(r[0]);
        t.cls[d] = static_cast<int64_t>(r[1]);
        t.metal[d] = r[2], t.hp[d] = r[3], t.speed[d] = r[4], t.range[d] = r[5];
        t.g[d] = r[6], t.a[d] = r[7], t.sight[d] = r[8], t.radar[d] = r[9];
        t.eco[d] = r[11] > 0;
        for (int j = 0; j < 5; j++) t.move[d][j] = r[12 + j];
        t.income[d] = r[17];
        for (int j = 0; j < STAT_F; j++) t.stat[static_cast<size_t>(d) * STAT_F + j] = static_cast<float>(s.stat_rows[i * STAT_F + j]);
        t.a_static[d] = r[1] == 0;
        t.a_sight[d] = r[8];
        if (static_cast<int>(r[1]) == 0) t.static_defs.push_back(d);
    }
    std::sort(t.static_defs.begin(), t.static_defs.end());
    int maxt = 0;
    for (auto& tm : s.teams) maxt = std::max(maxt, static_cast<int>(tm[0]));
    t.lut.assign(s.teams.empty() ? 1 : maxt + 1, -9);
    for (auto& tm : s.teams) {
        if (tm[0] >= 0) t.lut[static_cast<int>(tm[0])] = static_cast<int>(tm[1]);
        t.ally_of[static_cast<int>(tm[0])] = static_cast<int>(tm[1]);
        t.skill[static_cast<int>(tm[0])] = tm[3];
    }
    grid_heights(s, t.height);
}

}  // namespace armynet
