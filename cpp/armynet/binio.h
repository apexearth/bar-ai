// The ARR1 record format of tools/armynet/serve_dump.py: named arrays, one after another.
#pragma once
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <stdexcept>
#include <string>
#include <vector>

namespace armynet {

struct Arr {
    std::string name;
    char dt = 'f';  // f float32, d float64, q int64, b bool
    std::vector<int64_t> shape;
    std::vector<uint8_t> data;
    int64_t count() const {
        int64_t n = 1;
        for (auto s : shape) n *= s;
        return n;
    }
    template <class T> const T* as() const { return reinterpret_cast<const T*>(data.data()); }
};

inline std::vector<Arr> read_bin(const std::string& path) {
    std::vector<Arr> out;
    FILE* f = std::fopen(path.c_str(), "rb");
    if (!f) throw std::runtime_error("cannot open " + path);
    std::vector<uint8_t> b;
    uint8_t buf[1 << 16];
    size_t n;
    while ((n = std::fread(buf, 1, sizeof buf, f)) > 0) b.insert(b.end(), buf, buf + n);
    std::fclose(f);
    if (b.size() < 4 || std::memcmp(b.data(), "ARR1", 4)) throw std::runtime_error("not ARR1: " + path);
    size_t i = 4;
    auto u32 = [&](size_t at) { uint32_t v; std::memcpy(&v, &b[at], 4); return v; };
    while (i < b.size()) {
        Arr a;
        uint32_t ln = u32(i);
        i += 4;
        a.name.assign(reinterpret_cast<char*>(&b[i]), ln);
        i += ln;
        a.dt = static_cast<char>(b[i]);
        uint32_t nd = u32(i + 1);
        i += 5;
        a.shape.resize(nd);
        std::memcpy(a.shape.data(), &b[i], 8 * nd);
        i += 8 * nd;
        size_t isz = a.dt == 'f' ? 4 : a.dt == 'b' ? 1 : 8;
        size_t bytes = static_cast<size_t>(a.count()) * isz;
        a.data.assign(b.begin() + i, b.begin() + i + bytes);
        i += bytes;
        out.push_back(std::move(a));
    }
    return out;
}

}  // namespace armynet
