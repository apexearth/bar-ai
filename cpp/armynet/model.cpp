#include "model.h"

#include <onnxruntime_c_api.h>

#include <cstring>

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#endif

namespace armynet {

#define ORT_TRY(expr)                                          \
    do {                                                       \
        OrtStatus* st_ = (expr);                               \
        if (st_) {                                             \
            err = api->GetErrorMessage(st_);                   \
            api->ReleaseStatus(st_);                           \
            return false;                                      \
        }                                                      \
    } while (0)

#ifdef _WIN32
// the helper runs with the UTF-8 code page (armynet.manifest), so its paths are UTF-8; a path that is not valid
// UTF-8 is read in the system code page
static std::wstring widen(const std::string& s) {
    for (UINT cp : {(UINT)CP_UTF8, (UINT)CP_ACP}) {
        const DWORD fl = cp == CP_UTF8 ? MB_ERR_INVALID_CHARS : 0;
        const int n = MultiByteToWideChar(cp, fl, s.data(), (int)s.size(), nullptr, 0);
        if (n <= 0) continue;
        std::wstring w(n, L'\0');
        MultiByteToWideChar(cp, fl, s.data(), (int)s.size(), &w[0], n);
        return w;
    }
    return std::wstring(s.begin(), s.end());
}
#else
static std::string widen(const std::string& s) { return s; }
#endif

bool Net::open(const std::string& path, G& g, std::string& err) {
    const auto w = widen(path);
    ORT_TRY(api->CreateSession(env, w.c_str(), so, &g.s));
    OrtAllocator* al = nullptr;
    ORT_TRY(api->GetAllocatorWithDefaultOptions(&al));
    size_t n = 0;
    ORT_TRY(api->SessionGetInputCount(g.s, &n));
    for (size_t i = 0; i < n; i++) {
        char* nm = nullptr;
        ORT_TRY(api->SessionGetInputName(g.s, i, al, &nm));
        g.in_names.push_back(nm);
        ORT_TRY(api->AllocatorFree(al, nm));
    }
    ORT_TRY(api->SessionGetOutputCount(g.s, &n));
    for (size_t i = 0; i < n; i++) {
        char* nm = nullptr;
        ORT_TRY(api->SessionGetOutputName(g.s, i, al, &nm));
        g.out_names.push_back(nm);
        ORT_TRY(api->AllocatorFree(al, nm));
    }
    return true;
}

// the last dimension of a graph's input (out = false) or output (out = true) number i
static bool last_dim(const OrtApi* api, OrtSession* s, bool out, size_t i, int64_t& d, std::string& err) {
    OrtTypeInfo* ti = nullptr;
    ORT_TRY(out ? api->SessionGetOutputTypeInfo(s, i, &ti) : api->SessionGetInputTypeInfo(s, i, &ti));
    const OrtTensorTypeAndShapeInfo* tsi = nullptr;
    size_t nd = 0;
    OrtStatus* st = api->CastTypeInfoToTensorInfo(ti, &tsi);
    if (!st) st = api->GetDimensionsCount(tsi, &nd);
    std::vector<int64_t> dims(nd);
    if (!st) st = api->GetDimensions(tsi, dims.data(), nd);
    api->ReleaseTypeInfo(ti);
    if (st) {
        err = api->GetErrorMessage(st);
        api->ReleaseStatus(st);
        return false;
    }
    d = nd ? dims.back() : -1;
    return true;
}

// the head reads the trunk's force embedding (main's first output, h): a head of another width is another trunk's
bool Net::load_stand(const std::string& folder, std::string& err) {
    if (!open(folder + "/stand4.onnx", stand_, err)) return false;
    int64_t want = -1, got = -1;
    if (!last_dim(api, main_.s, true, 0, want, err) || !last_dim(api, stand_.s, false, 0, got, err)) return false;
    if (want != got) {
        err = "stand head " + folder + " reads width " + std::to_string(got) + ", the trunk gives " + std::to_string(want);
        return false;
    }
    return true;
}

bool Net::init(int threads, std::string& err) {
    if (api) return true;
    api = OrtGetApiBase()->GetApi(ORT_API_VERSION);
    if (!api) {
        err = "ONNX Runtime API version mismatch";
        return false;
    }
    ORT_TRY(api->CreateEnv(ORT_LOGGING_LEVEL_WARNING, "armynet", &env));
    ORT_TRY(api->CreateSessionOptions(&so));
    ORT_TRY(api->SetIntraOpNumThreads(so, threads));
    ORT_TRY(api->SetInterOpNumThreads(so, 1));
    ORT_TRY(api->AddSessionConfigEntry(so, "session.intra_op.allow_spinning", "0"));
    ORT_TRY(api->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &mem));
    return true;
}

bool Net::load_zone(const std::string& path, int threads, std::string& err) {
    if (!init(threads, err) || !open(path, zone_, err)) return false;
    for (size_t i = 0; i < zone_.in_names.size(); i++) {
        if (zone_.in_names[i] != "planes") continue;
        OrtTypeInfo* ti = nullptr;
        ORT_TRY(api->SessionGetInputTypeInfo(zone_.s, i, &ti));
        const OrtTensorTypeAndShapeInfo* tsi = nullptr;
        size_t nd = 0;
        OrtStatus* st = api->CastTypeInfoToTensorInfo(ti, &tsi);
        if (!st) st = api->GetDimensionsCount(tsi, &nd);
        std::vector<int64_t> dims(nd);
        if (!st) st = api->GetDimensions(tsi, dims.data(), nd);
        api->ReleaseTypeInfo(ti);
        if (st) {
            err = api->GetErrorMessage(st);
            api->ReleaseStatus(st);
            return false;
        }
        if (nd >= 2 && dims[1] > 0) zone_planes = static_cast<int>(dims[1]);
    }
    if (zone_planes != 31 && zone_planes != 33) {
        err = "zone model " + path + " reads " + std::to_string(zone_planes) + " planes; the builder makes 31 or 33";
        return false;
    }
    return true;
}

bool Net::load(const std::string& folder, int threads, std::string& err) {
    if (!init(threads, err)) return false;
    if (!open(folder + "/main.onnx", main_, err) || !open(folder + "/forces.onnx", forces_, err) ||
        !open(folder + "/offset.onnx", offset_, err))
        return false;
    OrtTypeInfo* ti = nullptr;
    ORT_TRY(api->SessionGetInputTypeInfo(main_.s, 1, &ti));
    const OrtTensorTypeAndShapeInfo* tsi = nullptr;
    ORT_TRY(api->CastTypeInfoToTensorInfo(ti, &tsi));
    size_t nd = 0;
    ORT_TRY(api->GetDimensionsCount(tsi, &nd));
    std::vector<int64_t> dims(nd);
    ORT_TRY(api->GetDimensions(tsi, dims.data(), nd));
    n_scal = nd ? static_cast<int>(dims.back()) : 0;
    api->ReleaseTypeInfo(ti);
    return true;
}

Net::~Net() {
    if (!api) return;
    for (G* g : {&main_, &forces_, &offset_, &stand_, &zone_})
        if (g->s) api->ReleaseSession(g->s);
    if (mem) api->ReleaseMemoryInfo(mem);
    if (so) api->ReleaseSessionOptions(so);
    if (env) api->ReleaseEnv(env);
}

bool Net::run(const std::string& graph, const std::vector<Tensor>& in, std::vector<Tensor>& out, std::string& err) {
    G& g = graph == "main" ? main_ : graph == "forces" ? forces_ : graph == "stand" ? stand_ : graph == "zone" ? zone_ : offset_;
    std::vector<OrtValue*> vals(in.size(), nullptr);
    std::vector<const char*> names;
    for (size_t i = 0; i < in.size(); i++) {
        const Tensor& t = in[i];
        names.push_back(t.name.c_str());
        ORT_TRY(api->CreateTensorWithDataAsOrtValue(mem, const_cast<uint8_t*>(t.data.data()), t.data.size(),
                                                    t.shape.data(), t.shape.size(),
                                                    static_cast<ONNXTensorElementDataType>(t.type), &vals[i]));
    }
    std::vector<const char*> onames;
    for (auto& s : g.out_names) onames.push_back(s.c_str());
    std::vector<OrtValue*> outs(onames.size(), nullptr);
    OrtStatus* st = api->Run(g.s, nullptr, names.data(), vals.data(), vals.size(), onames.data(), onames.size(),
                             outs.data());
    for (auto* v : vals) api->ReleaseValue(v);
    if (st) {
        err = api->GetErrorMessage(st);
        api->ReleaseStatus(st);
        return false;
    }
    out.clear();
    for (size_t i = 0; i < outs.size(); i++) {
        Tensor t;
        t.name = g.out_names[i];
        OrtTensorTypeAndShapeInfo* info = nullptr;
        ORT_TRY(api->GetTensorTypeAndShape(outs[i], &info));
        ONNXTensorElementDataType ty;
        ORT_TRY(api->GetTensorElementType(info, &ty));
        size_t nd = 0;
        ORT_TRY(api->GetDimensionsCount(info, &nd));
        t.shape.resize(nd);
        ORT_TRY(api->GetDimensions(info, t.shape.data(), nd));
        api->ReleaseTensorTypeAndShapeInfo(info);
        t.type = static_cast<int>(ty);
        size_t isz = ty == ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT ? 4 : ty == ONNX_TENSOR_ELEMENT_DATA_TYPE_BOOL ? 1 : 8;
        void* p = nullptr;
        ORT_TRY(api->GetTensorMutableData(outs[i], &p));
        t.data.resize(static_cast<size_t>(t.count()) * isz);
        if (!t.data.empty()) std::memcpy(t.data.data(), p, t.data.size());
        api->ReleaseValue(outs[i]);
        out.push_back(std::move(t));
    }
    return true;
}

}  // namespace armynet
