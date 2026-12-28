#include "arrays.h"

#include <cstdio>
#include <cstring>

namespace bl {

static int elem_size(int type) { return type == 2 ? 4 : type == 1 ? 8 : 4; }

double Array::get(int64_t i) const {
    if (type == 1) return (double)as<int64_t>()[i];
    if (type == 2) return (double)as<int32_t>()[i];
    return (double)as<float>()[i];
}

bool load_arrays(const std::string& path, Arrays& out, std::string& err) {
    FILE* f = std::fopen(path.c_str(), "rb");
    if (!f) { err = "cannot open " + path; return false; }
    char magic[4];
    if (std::fread(magic, 1, 4, f) != 4 || std::memcmp(magic, "BLA1", 4) != 0) {
        std::fclose(f);
        err = "not an arrays file: " + path;
        return false;
    }
    for (;;) {
        uint8_t nlen;
        if (std::fread(&nlen, 1, 1, f) != 1) break;  // end of file
        std::string name(nlen, '\0');
        uint8_t type = 0, ndim = 0;
        bool ok = std::fread(&name[0], 1, nlen, f) == nlen && std::fread(&type, 1, 1, f) == 1 &&
                  std::fread(&ndim, 1, 1, f) == 1;
        Array a;
        a.type = type;
        a.dims.resize(ndim);
        ok = ok && (ndim == 0 || std::fread(a.dims.data(), 8, ndim, f) == ndim);
        if (!ok || type > 2) { std::fclose(f); err = "bad header in " + path; return false; }
        a.data.resize((size_t)(a.count() * elem_size(type)));
        if (!a.data.empty() && std::fread(a.data.data(), 1, a.data.size(), f) != a.data.size()) {
            std::fclose(f);
            err = "short data for " + name + " in " + path;
            return false;
        }
        out[name] = std::move(a);
    }
    std::fclose(f);
    return true;
}

bool save_arrays(const std::string& path, const Arrays& arrays, std::string& err) {
    std::string tmp = path + ".part";
    FILE* f = std::fopen(tmp.c_str(), "wb");
    if (!f) { err = "cannot write " + tmp; return false; }
    std::fwrite("BLA1", 1, 4, f);
    for (auto& [name, a] : arrays) {
        uint8_t nlen = (uint8_t)name.size(), type = (uint8_t)a.type, ndim = (uint8_t)a.dims.size();
        std::fwrite(&nlen, 1, 1, f);
        std::fwrite(name.data(), 1, nlen, f);
        std::fwrite(&type, 1, 1, f);
        std::fwrite(&ndim, 1, 1, f);
        if (ndim) std::fwrite(a.dims.data(), 8, ndim, f);
        if (!a.data.empty()) std::fwrite(a.data.data(), 1, a.data.size(), f);
    }
    std::fclose(f);
    std::remove(path.c_str());
    if (std::rename(tmp.c_str(), path.c_str()) != 0) { err = "cannot rename " + tmp; return false; }
    return true;
}

Array f32(const std::vector<float>& v, std::vector<int64_t> dims) {
    Array a;
    a.type = 0;
    a.dims = std::move(dims);
    a.data.resize(v.size() * 4);
    if (!v.empty()) std::memcpy(a.data.data(), v.data(), a.data.size());
    return a;
}

Array i64(const std::vector<int64_t>& v, std::vector<int64_t> dims) {
    Array a;
    a.type = 1;
    a.dims = std::move(dims);
    a.data.resize(v.size() * 8);
    if (!v.empty()) std::memcpy(a.data.data(), v.data(), a.data.size());
    return a;
}

static Array table(const Table& t) { return f32(t.flat(), {t.rows(), (int64_t)t.cols}); }

static bool get_table(const Arrays& a, const char* name, Table& t, std::string& err) {
    auto it = a.find(name);
    if (it == a.end()) { err = std::string("missing ") + name; return false; }
    const Array& x = it->second;
    int64_t rows = x.dims.empty() ? 0 : x.dims[0];
    int64_t cols = x.dims.size() > 1 ? x.dims[1] : 1;
    if (rows > 0 && cols != t.cols) { err = std::string("wrong width for ") + name; return false; }
    t.zeros(rows);
    for (int64_t i = 0; i < rows * t.cols; i++) t.at(i / t.cols, (int)(i % t.cols)) = (float)x.get(i);
    return true;
}

Arrays view_to_arrays(const View& v) {
    Arrays a;
    a["size"] = f32({v.size_x, v.size_z}, {2});
    a["wind"] = f32({v.wind_min, v.wind_max, v.tidal}, {3});
    a["max_units"] = i64({v.max_units}, {1});
    std::vector<int64_t> al(v.allies.begin(), v.allies.end());
    a["allies"] = i64(al, {(int64_t)al.size()});
    std::vector<float> tm;
    for (auto& [t, i] : v.teams) tm.insert(tm.end(), {(float)t, (float)i.ally, i.skill});
    a["teams"] = f32(tm, {(int64_t)v.teams.size(), 3});
    a["stats"] = table(v.stats);
    std::vector<int64_t> op;
    for (auto& [b, d] : v.opts) op.insert(op.end(), {b, d});
    a["opts"] = i64(op, {(int64_t)v.opts.size(), 2});
    std::vector<int64_t> lk(v.looks.begin(), v.looks.end());
    a["looks"] = i64(lk, {(int64_t)lk.size()});
    a["hstep"] = i64({v.hstep}, {1});
    a["heights"] = f32(v.heights, {v.heights_nz, v.heights_nx});
    a["spots"] = table(v.spots);
    a["slope"] = f32(v.slope, {v.ground_nz, v.ground_nx});
    a["ground"] = f32(v.ground, {v.ground_nz, v.ground_nx});
    a["limits"] = table(v.limits);
    a["boxes"] = table(v.boxes);
    a["feats"] = table(v.feats);
    a["units"] = table(v.units);
    a["econ"] = table(v.econ);
    a["orders"] = table(v.orders);
    a["queues"] = i64(v.queues, {(int64_t)v.queues.size() / 5, 5});
    a["qitems"] = table(v.qitems);
    a["dead"] = table(v.dead);
    a["hits"] = table(v.hits);
    a["fin"] = table(v.fin);
    a["repeats"] = table(v.repeats);
    std::vector<int64_t> ais;
    for (auto& [t, i] : v.teams) if (i.ai) ais.push_back(t);
    a["ais"] = i64(ais, {(int64_t)ais.size()});
    a["enemy_coms"] = i64({v.enemy_coms}, {1});
    return a;
}

bool view_from_arrays(const Arrays& a, View& v, std::string& err) {
    auto need = [&](const char* n) -> const Array* {
        auto it = a.find(n);
        if (it == a.end()) { err = std::string("missing ") + n; return nullptr; }
        return &it->second;
    };
    const Array *size = need("size"), *wind = need("wind"), *mu = need("max_units"), *al = need("allies"),
                *tm = need("teams"), *op = need("opts"), *hs = need("hstep"), *h = need("heights"), *q = need("queues");
    if (!size || !wind || !mu || !al || !tm || !op || !hs || !h || !q) return false;
    v.size_x = (float)size->get(0);
    v.size_z = (float)size->get(1);
    v.wind_min = (float)wind->get(0);
    v.wind_max = (float)wind->get(1);
    v.tidal = (float)wind->get(2);
    v.max_units = (int)mu->get(0);
    v.allies.clear();
    for (int64_t i = 0; i < al->count(); i++) v.allies.push_back((int)al->get(i));
    v.teams.clear();
    for (int64_t i = 0; i + 2 < tm->count(); i += 3) v.teams[(int)tm->get(i)] = {(int)tm->get(i + 1), (float)tm->get(i + 2)};
    if (auto it = a.find("ais"); it != a.end())
        for (int64_t i = 0; i < it->second.count(); i++) v.teams[(int)it->second.get(i)].ai = true;
    v.looks.clear();      // views from before 12-21 night have none: every type as itself (Tokenizer)
    if (auto it = a.find("looks"); it != a.end())
        for (int64_t i = 0; i < it->second.count(); i++) v.looks.push_back((int)it->second.get(i));
    if (auto it = a.find("enemy_coms"); it != a.end()) v.enemy_coms = (int)it->second.get(0);
    v.opts.clear();
    for (int64_t i = 0; i + 1 < op->count(); i += 2) v.opts.emplace_back((int)op->get(i), (int)op->get(i + 1));
    v.hstep = (int)hs->get(0);
    v.heights_nz = h->dims.size() > 0 ? (int)h->dims[0] : 0;
    v.heights_nx = h->dims.size() > 1 ? (int)h->dims[1] : 0;
    v.heights.resize((size_t)h->count());
    for (int64_t i = 0; i < h->count(); i++) v.heights[i] = (float)h->get(i);
    v.slope.clear();
    v.ground.clear();
    v.ground_nx = v.ground_nz = 0;
    if (auto it = a.find("slope"), g = a.find("ground"); it != a.end() && g != a.end() && it->second.dims.size() == 2) {
        v.ground_nz = (int)it->second.dims[0];
        v.ground_nx = (int)it->second.dims[1];
        for (int64_t i = 0; i < it->second.count(); i++) {
            v.slope.push_back((float)it->second.get(i));
            v.ground.push_back((float)g->second.get(i));
        }
    }
    v.queues.resize((size_t)q->count());
    for (int64_t i = 0; i < q->count(); i++) v.queues[i] = (int64_t)q->get(i);
    return get_table(a, "stats", v.stats, err) && get_table(a, "spots", v.spots, err) &&
           get_table(a, "feats", v.feats, err) && get_table(a, "units", v.units, err) &&
           get_table(a, "econ", v.econ, err) && get_table(a, "orders", v.orders, err) &&
           get_table(a, "qitems", v.qitems, err) && get_table(a, "dead", v.dead, err) &&
           (!a.count("hits") || get_table(a, "hits", v.hits, err)) &&
           (!a.count("boxes") || get_table(a, "boxes", v.boxes, err)) &&
           (!a.count("limits") || get_table(a, "limits", v.limits, err)) &&
           (!a.count("repeats") || get_table(a, "repeats", v.repeats, err)) &&
           (!a.count("fin") || get_table(a, "fin", v.fin, err));
}

}  // namespace bl
