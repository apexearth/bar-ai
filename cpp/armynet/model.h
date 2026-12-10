// The army model's graphs (export_onnx.py: main, forces, offset) on ONNX Runtime's C API, set up as netrun.OnnxNet.
#pragma once
#include <cstdint>
#include <string>
#include <vector>

struct OrtApi;
struct OrtEnv;
struct OrtSession;
struct OrtSessionOptions;
struct OrtMemoryInfo;

namespace armynet {

struct Tensor {
    std::string name;
    int type = 1;  // ONNX element type: 1 float, 7 int64, 9 bool
    std::vector<int64_t> shape;
    std::vector<uint8_t> data;
    int64_t count() const {
        int64_t n = 1;
        for (auto s : shape) n *= s;
        return n;
    }
    template <class T> T* as() { return reinterpret_cast<T*>(data.data()); }
    template <class T> const T* as() const { return reinterpret_cast<const T*>(data.data()); }
};

class Net {
  public:
    bool load(const std::string& folder, int threads, std::string& err);
    ~Net();
    // runs one graph ("main", "forces", "offset") on the given inputs; outputs in the graph's order
    bool run(const std::string& graph, const std::vector<Tensor>& in, std::vector<Tensor>& out, std::string& err);
    // --stand <dir>: the standing-order head (stand4.onnx), run as "stand"
    bool load_stand(const std::string& folder, std::string& err);
    bool has_stand() const { return stand_.s != nullptr; }
    // the zone model (M3): one graph, run as "zone"; loads with or without the per-unit model
    bool load_zone(const std::string& path, int threads, std::string& err);
    bool has_zone() const { return zone_.s != nullptr; }
    int n_scal = 0;
    int zone_planes = 31;  // the zone model's planes input, dimension 1

  private:
    struct G {
        OrtSession* s = nullptr;
        std::vector<std::string> in_names, out_names;
    };
    const OrtApi* api = nullptr;
    OrtEnv* env = nullptr;
    OrtSessionOptions* so = nullptr;
    OrtMemoryInfo* mem = nullptr;
    G main_, forces_, offset_, stand_, zone_;
    bool open(const std::string& path, G& g, std::string& err);
    bool init(int threads, std::string& err);
};

}  // namespace armynet
