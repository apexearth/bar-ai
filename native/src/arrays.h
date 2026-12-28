// Named arrays in one file, read and written the same by tools/native_view.py: how a View, the network's inputs
// and test cases move between Python and C++.
// File: "BLA1", then per array: u8 name length, name, u8 type (0 float32, 1 int64, 2 int32), u8 ndim, int64 dims,
// raw little-endian data. Ends at end of file.
#pragma once
#include <cstdint>
#include <map>
#include <string>
#include <vector>

#include "view.h"

namespace bl {

struct Array {
    int type = 0;  // 0 float32, 1 int64, 2 int32
    std::vector<int64_t> dims;
    std::vector<uint8_t> data;
    int64_t count() const {
        int64_t n = 1;
        for (auto d : dims) n *= d;
        return n;
    }
    template <class T> const T* as() const { return reinterpret_cast<const T*>(data.data()); }
    template <class T> T* as() { return reinterpret_cast<T*>(data.data()); }
    double get(int64_t i) const;  // element i as a number, whatever the type
};

using Arrays = std::map<std::string, Array>;

bool load_arrays(const std::string& path, Arrays& out, std::string& err);
bool save_arrays(const std::string& path, const Arrays& a, std::string& err);

Array f32(const std::vector<float>& v, std::vector<int64_t> dims);
Array i64(const std::vector<int64_t>& v, std::vector<int64_t> dims);

// A View as arrays, the names tools/native_view.py uses: size, wind (min, max, tidal), max_units, allies,
// teams [n, 3] (team, ally, skill), stats, opts, hstep, heights, spots, feats, units, econ, orders, queues, qitems, dead.
Arrays view_to_arrays(const View& v);
bool view_from_arrays(const Arrays& a, View& v, std::string& err);

}  // namespace bl
