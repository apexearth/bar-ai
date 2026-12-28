#include "net.h"


#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstring>
#include <limits>
#include <mutex>

#include "../third_party/onnxruntime/onnxruntime_c_api.h"

#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#else
#include <dlfcn.h>
#endif

namespace bl {

namespace {

// What each order kind (examples.ORDER_KINDS) carries; NONE_YET: the model cannot give all its parts yet.
// (opening_export.KIND_FORM, in examples.ORDER_KINDS order)
// CIRCLE: a place and a size; SPOT: a place alone, never a line
enum Form { NONE_YET, PLACE, WHAT, POS, TGT, BARE, REMOVE, STATE, CIRCLE, SPOT };
const Form FORM[NET_NK] = {PLACE, WHAT, POS, REMOVE, TGT,  TGT, NONE_YET, TGT, STATE, STATE,
                           BARE,  BARE, POS, POS,    TGT,  STATE, STATE, CIRCLE, CIRCLE, CIRCLE, CIRCLE, CIRCLE,
                           TGT,   TGT,  BARE, TGT, NONE_YET};       // the last but one, the d-gun: at an enemy (12-24), the writer sends its place
const int CMD[NET_NK] = {-1, -1, 10, 2, 40, 25, 1, 90, 50, 45, 0, 5, 15, 16, 20, 115, 145, 90, 125, 40, 20, 34923,
                           34923, 125, 13923, 105, 0};
const int KIND_OWN = 0, KIND_ENEMY = 2, KIND_CELL = 6, OPOS = 9 + NET_NSTAT;  // token columns: kinds, then stats, then x/8192, z/8192
const float CELL = 512.f;

#ifdef _WIN32
std::wstring widen(const std::string& s) {
    int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), nullptr, 0);
    if (n <= 0) return std::wstring(s.begin(), s.end());
    std::wstring w(n, L'\0');
    MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), &w[0], n);
    return w;
}
#endif

double now_ms() {
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
}

}  // namespace

#define ORT_TRY(expr)                              \
    do {                                           \
        OrtStatus* st_ = (expr);                   \
        if (st_) {                                 \
            err = api_->GetErrorMessage(st_);      \
            api_->ReleaseStatus(st_);              \
            return false;                          \
        }                                          \
    } while (0)

// share < 1: only from the likeliest choices that together hold that share of the chance (tools/place_blur.py top())
// least: none with less than this share of the likeliest one's chance
int draw(const float* logits, int n, float u, const std::vector<char>* keep, double share, double least, double temper) {
    double mx = -std::numeric_limits<double>::infinity();
    for (int i = 0; i < n; i++)
        if (!keep || (*keep)[i]) mx = std::max(mx, (double)logits[i]);
    if (!std::isfinite(mx)) return -1;
    std::vector<double> p(n, 0.0);
    double sum = 0;
    for (int i = 0; i < n; i++) {
        if (keep && !(*keep)[i]) continue;
        p[i] = std::exp(((double)logits[i] - mx) / temper);     // the likeliest: 1; temper under 1: the likelier ones more often
        if (p[i] < least) p[i] = 0;
        sum += p[i];
    }
    if (share < 1) {
        std::vector<int> by(n);
        for (int i = 0; i < n; i++) by[i] = i;
        std::stable_sort(by.begin(), by.end(), [&](int a, int b) { return p[a] > p[b]; });
        double held = 0;
        for (int i : by) {
            const double had = held;
            held += p[i] / sum;
            if (had >= share) p[i] = 0;
        }
        sum = 0;
        for (double x : p) sum += x;
    }
    double c = 0;
    for (int i = 0; i < n; i++) {
        c += p[i] / sum;
        if (c > (double)u) return i;
    }
    return n - 1;
}

int Net::Graph::at(const char* name) const {
    for (size_t i = 0; i < out.size(); i++)
        if (out[i] == name) return (int)i;
    return -1;
}

Net::Model::~Model() {
    if (!api_) return;
    for (Graph* g : {&enc_, &heads_, &back_})
        if (g->s) api_->ReleaseSession(g->s);
    for (auto& p : part_)
        if (p.second.s) api_->ReleaseSession(p.second.s);
    if (mem_) api_->ReleaseMemoryInfo(mem_);
    if (so_) api_->ReleaseSessionOptions(so_);
    if (env_) api_->ReleaseEnv(env_);
}

bool Net::Model::open(const std::string& path, Graph& g, std::string& err) {
#ifdef _WIN32
    const std::wstring p = widen(path);
#else
    const std::string& p = path;
#endif
    ORT_TRY(api_->CreateSession(env_, p.c_str(), so_, &g.s));
    OrtAllocator* al = nullptr;
    ORT_TRY(api_->GetAllocatorWithDefaultOptions(&al));
    size_t n = 0;
    ORT_TRY(api_->SessionGetInputCount(g.s, &n));
    for (size_t i = 0; i < n; i++) {
        char* nm = nullptr;
        ORT_TRY(api_->SessionGetInputName(g.s, i, al, &nm));
        g.in.push_back(nm);
        ORT_TRY(api_->AllocatorFree(al, nm));
    }
    ORT_TRY(api_->SessionGetOutputCount(g.s, &n));
    for (size_t i = 0; i < n; i++) {
        char* nm = nullptr;
        ORT_TRY(api_->SessionGetOutputName(g.s, i, al, &nm));
        g.out.push_back(nm);
        ORT_TRY(api_->AllocatorFree(al, nm));
    }
    return true;
}

bool Net::load(const std::string& folder, const std::string& ort_lib, int threads, std::string& err) {
    static std::mutex mu;
    static std::map<std::string, std::weak_ptr<const Model>> loaded;
    const std::string key = folder + "|" + ort_lib + "|" + std::to_string(threads);
    std::lock_guard<std::mutex> l(mu);
    if ((m_ = loaded[key].lock())) return true;
    auto m = std::make_shared<Model>();
    if (!m->load(folder, ort_lib, threads, err)) return false;
    m_ = m;
    loaded[key] = m_;
    return true;
}

bool Net::Model::load(const std::string& folder, const std::string& ort_lib, int threads, std::string& err) {
    typedef const OrtApiBase*(ORT_API_CALL * GetBase)();
    GetBase get = nullptr;
#ifdef _WIN32
    HMODULE h = LoadLibraryExW(widen(ort_lib).c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
    if (h) get = (GetBase)GetProcAddress(h, "OrtGetApiBase");
    lib_ = h;
#else
    void* h = dlopen(ort_lib.c_str(), RTLD_NOW | RTLD_LOCAL);
    if (h) get = (GetBase)dlsym(h, "OrtGetApiBase");
    lib_ = h;
#endif
    if (!get) {
        err = "cannot load ONNX Runtime from " + ort_lib;
        return false;
    }
    api_ = get()->GetApi(ORT_API_VERSION);
    if (!api_) {
        err = "ONNX Runtime at " + ort_lib + " is older than the header (API " + std::to_string(ORT_API_VERSION) + ")";
        return false;
    }
    ORT_TRY(api_->CreateEnv(ORT_LOGGING_LEVEL_WARNING, "barlearned", &env_));
    ORT_TRY(api_->CreateSessionOptions(&so_));
    ORT_TRY(api_->SetIntraOpNumThreads(so_, threads));
    ORT_TRY(api_->SetInterOpNumThreads(so_, 1));
    ORT_TRY(api_->AddSessionConfigEntry(so_, "session.intra_op.allow_spinning", "0"));
    ORT_TRY(api_->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &mem_));
    auto there = [&](const char* f) {
        FILE* h = std::fopen((folder + f).c_str(), "rb");
        if (h) std::fclose(h);
        return h != nullptr;
    };
    if (there("/encode_read.onnx") && there("/encode_back.onnx")) {
        if (!open(folder + "/encode_read.onnx", enc_, err) || !open(folder + "/encode_back.onnx", back_, err)) return false;
        if (enc_.at("g") != 0 || enc_.at("x") != 1 || enc_.at("lat") != 2) {
            err = "encode_read.onnx does not give g, x, lat";
            return false;
        }
    } else if (!open(folder + "/encode.onnx", enc_, err)) return false;
    if (!open(folder + "/heads.onnx", heads_, err)) return false;
    ctx_ = std::find(enc_.in.begin(), enc_.in.end(), "nq") != enc_.in.end();
    for (const char* k : {"l_act", "l_sel", "l_kind", "l_mode", "l_state", "l_what", "l_cell", "l_fine", "l_finer",
                          "l_face", "l_tgt"})
        if (heads_.at(k) < 0) {
            err = std::string("heads.onnx has no output ") + k + " (a model exported before the state part?)";
            return false;
        }
    for (const std::string& o : heads_.out) {
        const std::string p = folder + "/heads_" + o + ".onnx";
        if (FILE* f = std::fopen(p.c_str(), "rb")) {
            std::fclose(f);
            if (!open(p, part_[o], err)) return false;
        }
    }
    return true;
}

namespace {

struct In {
    const char* name;
    ONNXTensorElementDataType type;
    std::vector<int64_t> shape;
    const void* data;
    size_t bytes;
};

}  // namespace

// Runs a graph; outputs in the graph's output order, as float vectors.
static bool run_graph(const OrtApi* api_, OrtMemoryInfo* mem, OrtSession* s, const std::vector<std::string>& outs,
                      const std::vector<In>& in, std::vector<std::vector<float>>& res, std::string& err) {
    std::vector<OrtValue*> vals(in.size(), nullptr);
    std::vector<const char*> names;
    auto release = [&]() {
        for (auto* v : vals)
            if (v) api_->ReleaseValue(v);
    };
    for (size_t i = 0; i < in.size(); i++) {
        names.push_back(in[i].name);
        OrtStatus* st = api_->CreateTensorWithDataAsOrtValue(mem, const_cast<void*>(in[i].data), in[i].bytes,
                                                             in[i].shape.data(), in[i].shape.size(), in[i].type, &vals[i]);
        if (st) {
            err = api_->GetErrorMessage(st);
            api_->ReleaseStatus(st);
            release();
            return false;
        }
    }
    std::vector<const char*> on;
    for (auto& o : outs) on.push_back(o.c_str());
    std::vector<OrtValue*> ov(on.size(), nullptr);
    OrtStatus* st = api_->Run(s, nullptr, names.data(), vals.data(), vals.size(), on.data(), on.size(), ov.data());
    release();
    if (st) {
        err = api_->GetErrorMessage(st);
        api_->ReleaseStatus(st);
        return false;
    }
    res.resize(ov.size());
    bool ok = true;
    for (size_t i = 0; i < ov.size(); i++) {
        OrtTensorTypeAndShapeInfo* info = nullptr;
        size_t n = 0;
        float* p = nullptr;
        OrtStatus* s2 = api_->GetTensorTypeAndShape(ov[i], &info);
        if (!s2) s2 = api_->GetTensorShapeElementCount(info, &n);
        if (info) api_->ReleaseTensorTypeAndShapeInfo(info);
        if (!s2) s2 = api_->GetTensorMutableData(ov[i], (void**)&p);
        if (s2) {
            if (ok) err = api_->GetErrorMessage(s2);
            api_->ReleaseStatus(s2);
            ok = false;
        } else {
            res[i].assign(p, p + n);
        }
        api_->ReleaseValue(ov[i]);
    }
    return ok;
}

constexpr double WITH_TAIL = 0.05;     // opening_export.WITH_TAIL: the group's one draw stays this far from 0 and 1

static bool is_ctx_token(const float* t) { return t[4] > 0 || t[5] > 0 || t[6] > 0; }  // feature, spot, cell

void Net::prepare(std::vector<float>& tok, std::vector<int64_t>& tuid) const {
    if (!ctx()) return;
    const size_t T = tuid.size();
    std::vector<float> t2;
    std::vector<int64_t> u2;
    t2.reserve(tok.size());
    u2.reserve(T);
    for (int pass = 0; pass < 2; pass++)
        for (size_t i = 0; i < T; i++)
            if (is_ctx_token(&tok[i * NET_F]) == (pass == 1)) {
                t2.insert(t2.end(), tok.begin() + i * NET_F, tok.begin() + (i + 1) * NET_F);
                u2.push_back(tuid[i]);
            }
    tok.swap(t2);
    tuid.swap(u2);
}

bool Net::decide(const std::vector<float>& tok, const std::vector<int64_t>& tuid, const std::vector<float>& glob,
                 const std::function<std::vector<float>(int64_t)>& opts_of, const float us[NET_NUS], Decision& d,
                 std::string& err, float aim_u, Advice* adv) {
    d = Decision();
    heads_runs = 0;
    if (!m_) {
        err = "no network loaded";
        return false;
    }
    const OrtApi* const api_ = m_->api_;
    OrtMemoryInfo* const mem_ = m_->mem_;
    const Graph &enc_ = m_->enc_, &heads_ = m_->heads_;
    const auto& part_ = m_->part_;
    const bool ctx_ = m_->ctx_;
    const int64_t T = (int64_t)tuid.size();
    const auto F32 = ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, I64 = ONNX_TENSOR_ELEMENT_DATA_TYPE_INT64,
               BOOL = ONNX_TENSOR_ELEMENT_DATA_TYPE_BOOL;
    std::vector<uint8_t> pad((size_t)T, 0);
    double t0 = now_ms();
    std::vector<std::vector<float>> gh;
    std::vector<In> enc_in = {{"tok", F32, {1, T, NET_F}, tok.data(), tok.size() * 4},
                              {"pad", BOOL, {1, T}, pad.data(), pad.size()},
                              {"glob", F32, {1, NET_NG}, glob.data(), glob.size() * 4}};
    int64_t nq = 0;  // context models: the tokens before the map context (prepare() put them first)
    if (ctx_) {
        while (nq < T && !is_ctx_token(&tok[(size_t)nq * NET_F])) nq++;
        enc_in.push_back({"nq", I64, {}, &nq, 8});
    }
    if (!run_graph(api_, mem_, enc_.s, enc_.out, enc_in, gh, err)) return false;
    // Split model: h row by row, as it is needed. Whether to order at all takes only the enemies' rows, and most looks end there (12-26)
    std::vector<float> xs, lat;
    std::vector<char> have;
    if (m_->back_.s) {
        xs = std::move(gh[1]);
        lat = std::move(gh[2]);
        gh.resize(2);
        gh[1].assign(xs.size(), 0.f);
        have.assign((size_t)T, 0);
    }
    auto rows = [&](bool all) {
        std::vector<int64_t> want;
        for (int64_t i = 0; i < (int64_t)have.size(); i++)
            if (!have[i] && (all || tok[i * NET_F + KIND_ENEMY] > 0 || tok[i * NET_F + KIND_ENEMY + 1] > 0)) want.push_back(i);
        if (want.empty()) return true;
        const size_t W = xs.size() / (size_t)T, n = want.size();
        std::vector<float> some(n * W);
        for (size_t k = 0; k < n; k++) std::copy_n(&xs[want[k] * W], W, &some[k * W]);
        std::vector<std::vector<float>> h;
        const std::vector<In> in = {{"x", F32, {1, (int64_t)n, (int64_t)W}, some.data(), some.size() * 4},
                                    {"lat", F32, {1, (int64_t)(lat.size() / W), (int64_t)W}, lat.data(), lat.size() * 4}};
        if (!run_graph(api_, mem_, m_->back_.s, m_->back_.out, in, h, err)) return false;
        for (size_t k = 0; k < n; k++) std::copy_n(&h[0][k * W], W, &gh[1][want[k] * W]), have[want[k]] = 1;
        return true;
    };
    if (!rows(false)) return false;
    double t1 = now_ms();
    ms_encode = t1 - t0;

    std::vector<float> sel((size_t)T, 0.f), opt(NET_NSTAT, 0.f);
    std::vector<uint8_t> opad(1, 1);
    int64_t parts[5] = {-1, -1, -1, -1, -1};  // kind, mode, what, cell, fine
    int64_t line_parts[4] = {-1, -1, -1, -1};          // gap, dir, sn, rows
    int64_t finer = -1;
    const bool sees = std::find(heads_.in.begin(), heads_.in.end(), std::string("finer")) != heads_.in.end();   // the facing is chosen after the place
    const bool span = std::find(heads_.in.begin(), heads_.in.end(), std::string("grp")) != heads_.in.end();
    std::vector<float> grp((size_t)T, 0.f);
    std::vector<std::vector<float>> out;       // the heads graph's outputs, found by name below
    const int L_ACT = heads_.at("l_act"), L_SEL = heads_.at("l_sel"), L_KIND = heads_.at("l_kind"),
              L_MODE = heads_.at("l_mode"), L_STATE = heads_.at("l_state"), L_WHAT = heads_.at("l_what"),
              L_CELL = heads_.at("l_cell"), L_FINE = heads_.at("l_fine"), L_FINER = heads_.at("l_finer"),
              L_FACE = heads_.at("l_face"), L_TGT = heads_.at("l_tgt"), L_RAD = heads_.at("l_rad");
    out.resize(heads_.out.size());
    std::vector<char> old(out.size(), 1);      // outputs not worked out since the parts drawn last changed
    auto run = [&]() {
        std::fill(old.begin(), old.end(), 1);
        return true;
    };
    auto need = [&](int L) {
        if (L < 0 || !old[L]) return true;
        if (const std::string& n = heads_.out[L]; n != "l_act" && n != "l_aim" && !rows(true)) return false;      // all things' rows, for anything past "an order now?"
        heads_runs++;
        const int64_t O = (int64_t)opad.size();
        const int64_t Dw = (int64_t)gh[0].size();     // the model's width: g is [1, D]
        std::vector<In> in = {{"g", F32, {1, Dw}, gh[0].data(), gh[0].size() * 4},
                              {"h", F32, {1, T, Dw}, gh[1].data(), gh[1].size() * 4},
                              {"tok", F32, {1, T, NET_F}, tok.data(), tok.size() * 4},
                              {"pad", BOOL, {1, T}, pad.data(), pad.size()},
                              {"opt", F32, {1, O, NET_NSTAT}, opt.data(), opt.size() * 4},
                              {"opad", BOOL, {1, O}, opad.data(), opad.size()},
                              {"sel", F32, {1, T}, sel.data(), sel.size() * 4}};
        const char* pn[5] = {"kind", "mode", "what", "cell", "fine"};
        for (int i = 0; i < 5; i++) in.push_back({pn[i], I64, {1}, &parts[i], 8});
        if (span) {   // models with the line parts: the units the order goes to, the gap and direction drawn
            in.push_back({"grp", F32, {1, T}, grp.data(), grp.size() * 4});
            in.push_back({"gap", I64, {1}, &line_parts[0], 8});
            in.push_back({"dir", I64, {1}, &line_parts[1], 8});
            in.push_back({"sn", I64, {1}, &line_parts[2], 8});
            in.push_back({"rows", I64, {1}, &line_parts[3], 8});
        }
        if (sees) in.push_back({"finer", I64, {1}, &finer, 8});
        auto pg = part_.find(heads_.out[L]);
        if (pg == part_.end()) {
            if (!rows(true)) return false;
            std::fill(old.begin(), old.end(), 0);
            return run_graph(api_, mem_, heads_.s, heads_.out, in, out, err);
        }
        const auto& takes = pg->second.in;
        in.erase(std::remove_if(in.begin(), in.end(), [&](const In& i) {
            return std::find(takes.begin(), takes.end(), std::string(i.name)) == takes.end();
        }), in.end());
        std::vector<std::vector<float>> one;
        if (!run_graph(api_, mem_, pg->second.s, pg->second.out, in, one, err)) return false;
        out[L] = std::move(one[0]);
        old[L] = 0;
        return true;
    };
    auto finish = [&]() {
        ms_heads = now_ms() - t1;
        return true;
    };
    if (!run()) return false;
    if (adv) {
        int64_t a = -1;
        for (int64_t i = 0; i < T && a < 0; i++)
            if (tok[i * NET_F + KIND_OWN] > 0 && tuid[i] == adv->unit) a = i;
        std::vector<float> ao = a >= 0 ? opts_of(adv->unit) : std::vector<float>();
        const int AO = adv->where ? 0 : (int)(ao.size() / NET_NSTAT);
        std::vector<char> can(AO, 1);
        for (int i = 0; i < AO && closed; i++) can[i] = !closed(adv->unit, i);
        const bool build = std::find(can.begin(), can.end(), (char)1) != can.end();
        if (build || (adv->where && a >= 0)) {
            auto chances = [](const std::vector<float>& l, const std::vector<char>& k) {
                double mx = -std::numeric_limits<double>::infinity(), sum = 0;
                std::vector<double> p(k.size(), 0.0);
                for (size_t i = 0; i < k.size(); i++) if (k[i]) mx = std::max(mx, (double)l[i]);
                for (size_t i = 0; i < k.size(); i++) if (k[i]) sum += p[i] = std::exp((double)l[i] - mx);
                for (double& x : p) x /= sum;
                return p;
            };
            sel[a] = 1.f;
            if (build) {
                opt = ao;
                opad.assign(AO, 0);
                for (int i = 0; i < AO; i++) opad[i] = !can[i];
            }
            if (!run() || !need(L_KIND)) return false;
            const std::vector<double> pk = chances(out[L_KIND], std::vector<char>(NET_NK, 1));
            if (adv->where) {
                // the places of every kind of order that goes to one, each kind by its own chance
                std::vector<double> sum((size_t)T, 0.0);
                std::vector<char> cells((size_t)T);
                for (int64_t i = 0; i < T; i++) cells[i] = tok[i * NET_F + KIND_CELL] > 0;
                double go = 0;
                for (int k = 0; k < NET_NK; k++) if (FORM[k] == POS) go += pk[k];
                for (int k = 0; k < NET_NK; k++) {
                    if (FORM[k] != POS || pk[k] < 0.05 * go) continue;
                    parts[0] = k;
                    parts[1] = 0;
                    if (!run() || !need(L_CELL)) return false;
                    const std::vector<double> pc = chances(out[L_CELL], cells);
                    for (int64_t i = 0; i < T; i++) sum[i] += pk[k] * pc[i];
                }
                double all = 0;
                for (double x : sum) all += x;
                for (int64_t i = 0; i < T && all > 0; i++)
                    if (sum[i] > 0) adv->places.push_back({tok[i * NET_F + OPOS] * 8192.f, tok[i * NET_F + OPOS + 1] * 8192.f, (float)(sum[i] / all)});
                std::stable_sort(adv->places.begin(), adv->places.end(), [](const auto& x, const auto& y) { return x[2] > y[2]; });
                adv->p_go = (float)go;
            } else {
            adv->p_build = (float)(pk[0] + pk[1]);
            parts[0] = pk[1] > pk[0] ? 1 : 0;      // a lab's build or one with a place, whichever this unit gives
            parts[1] = 0;                           // no key held
            if (!run() || !need(L_WHAT)) return false;
            const std::vector<double> pw = chances(out[L_WHAT], can);
            for (int i = 0; i < AO; i++) if (can[i]) adv->what.push_back({i, (float)pw[i]});
            std::stable_sort(adv->what.begin(), adv->what.end(), [](const auto& x, const auto& y) { return x.second > y.second; });
            if (parts[0] == 0) {
                parts[2] = adv->what[0].first;
                if (!run() || !need(L_CELL)) return false;
                std::vector<char> cells((size_t)T);
                for (int64_t i = 0; i < T; i++) cells[i] = tok[i * NET_F + KIND_CELL] > 0;
                const std::vector<double> pc = chances(out[L_CELL], cells);
                const size_t best = std::max_element(pc.begin(), pc.end()) - pc.begin();
                adv->x = tok[best * NET_F + OPOS] * 8192.f;
                adv->z = tok[best * NET_F + OPOS + 1] * 8192.f;
                adv->p_place = (float)pc[best];
            }
            }
            adv->ok = true;
            sel[a] = 0.f;                           // everything as it was: the look's own decision comes next
            opt.assign(NET_NSTAT, 0.f);
            opad.assign(1, 1);
            for (int64_t& x : parts) x = -1;
            if (!run()) return false;
        }
    }
    if (const int L_AIM = heads_.at("l_aim"); L_AIM >= 0 && aim_u >= 0) {
        if (!need(L_AIM)) return false;
        d.aim = draw(out[L_AIM].data(), (int)out[L_AIM].size(), aim_u);
    }
    if (!need(L_ACT)) return false;
    d.p_act = 1.f / (1.f + std::exp(-out[L_ACT][0]));
    if (us[0] >= d.p_act) return finish();

    std::vector<char> keep((size_t)T);
    for (int64_t i = 0; i < T; i++) keep[i] = tok[i * NET_F + KIND_OWN] > 0 && (!may || may(tuid[i]));
    if (!need(L_SEL)) return false;
    int u = draw(out[L_SEL].data(), (int)T, us[1], &keep);
    if (u < 0) return finish();
    d.unit_tok = u;
    d.unit = tuid[u];
    sel[u] = 1.f;
    std::vector<float> o = opts_of(d.unit);
    const int O = (int)(o.size() / NET_NSTAT);
    if (O > 0) {
        opt = o;
        opad.assign(O, 0);
        for (int i = 0; i < O && closed; i++) opad[i] = closed(d.unit, i);
    }
    const bool can_build = O > 0 && std::find(opad.begin(), opad.end(), (uint8_t)0) != opad.end();
    if (!run()) return false;
    // a queue token of this unit's own queue: the game removes items only from the ordered unit's queue
    auto own_queue = [&](int64_t t) { return tuid[t] <= -NET_QTOK && (-tuid[t] - NET_QTOK) / NET_QSTEP == d.unit; };
    bool has_q = false;
    for (int64_t t = 0; t < T && !has_q; t++) has_q = own_queue(t);
    // land or keep flying: only a plane and a lab that makes planes have the button (12-25: 252 of 469 orders went to ground units, all refused)
    const float* st = &tok[(int64_t)u * NET_F + 9];
    // columns: tokens.h O_STAT 9, STAT_FACTORY 26, STAT_FLY 27; the third block is the most among what it builds
    const bool wings = st[27] > 0 || (st[26] > 0 && st[2 * (NET_NSTAT / 3) + 27] > 0);
    std::vector<char> kk(NET_NK);
    for (int k = 0; k < NET_NK; k++)
        kk[k] = FORM[k] != NONE_YET && ((FORM[k] != PLACE && FORM[k] != WHAT) || can_build) && (FORM[k] != REMOVE || has_q) &&
                (FORM[k] != CIRCLE || L_RAD >= 0) && (CMD[k] != 145 || wings);
    if (!need(L_KIND)) return false;
    d.kind = draw(out[L_KIND].data(), NET_NK, us[2], &kk, 1, 0.005 * unlikely);     // 12-25: at 0.05 fight orders fell from 0.9% to 0.1% where none was given lately, so none ever began
    if (d.kind < 0) return finish();
    d.act = true;
    parts[0] = d.kind;
    const Form form = FORM[d.kind];
    if (!run()) return false;
    if (!need(L_MODE)) return false;
    d.mode = draw(out[L_MODE].data(), (int)out[L_MODE].size(), us[3]);   // modifier bits: shift ctrl alt meta right-click
    parts[1] = d.mode;
    if (!run()) return false;
    if (form == WHAT || form == PLACE) {
        std::vector<char> ko(opad.size());
        for (size_t i = 0; i < opad.size(); i++) ko[i] = !opad[i];
        if (!need(L_WHAT)) return false;
        d.what = draw(out[L_WHAT].data(), (int)opad.size(), us[4], &ko, 1, 0.02 * unlikely, temper);
        parts[2] = d.what;
        if (!run()) return false;
    }
    if (form == PLACE || form == POS || form == CIRCLE || form == SPOT) {
        for (int64_t i = 0; i < T; i++) keep[i] = tok[i * NET_F + KIND_CELL] > 0;
        if (!need(L_CELL)) return false;
        d.cell = draw(out[L_CELL].data(), (int)T, us[5], &keep, place_keep, 0, temper);
        parts[3] = d.cell;
        if (!run()) return false;
        if (!need(L_FINE)) return false;
        d.fine = draw(out[L_FINE].data(), 64, us[6], nullptr, place_keep, 0, temper);
        parts[4] = d.fine;
        if (!run()) return false;
        if (!need(L_FINER)) return false;
        d.finer = draw(out[L_FINER].data(), 16, us[7], nullptr, place_keep, 0, temper);
        finer = d.finer;
        if (sees && !run()) return false;
        if (!need(L_FACE)) return false;
        if (form == CIRCLE && !need(L_RAD)) return false;
        d.face = draw(out[L_FACE].data(), 4, us[8], nullptr, 1, 0, temper);
        if (form == CIRCLE) d.rad = draw(out[L_RAD].data(), (int)out[L_RAD].size(), us[15]);
        const float cx = tok[d.cell * NET_F + OPOS] * 8192.f - CELL / 2, cz = tok[d.cell * NET_F + OPOS + 1] * 8192.f - CELL / 2;
        d.x = cx + (d.fine % 8) * 64 + (d.finer % 4) * 16 + 8;
        d.z = cz + (d.fine / 8) * 64 + (d.finer / 4) * 16 + 8;
    }
    if (form == TGT || form == REMOVE) {  // a unit or feature; for a remove, an item of a queue
        // a target among the token kinds players target with this order (the graph masks the rest, examples.TGT_TOKENS)
        if (!need(L_TGT)) return false;
        for (int64_t i = 0; i < T; i++) keep[i] = form == TGT ? (tuid[i] >= 0 && out[L_TGT][i] > -1e8f) : own_queue(i);
        d.tgt = draw(out[L_TGT].data(), (int)T, us[9], &keep, place_keep, 0.05 * unlikely);     // a hundred targets at a hundredth each are one order in two (12-23: the commander reclaimed an extractor)
        if (d.tgt < 0) d.act = false;
    }
    if (form == STATE && !need(L_STATE)) return false;
    if (form == STATE) d.state = draw(out[L_STATE].data(), 3, us[10]);
    const int L_WITH = heads_.at("l_with");
    if (d.act && L_WITH >= 0) {  // the other own units given the same order, from the last parts' run
        if (!need(L_WITH)) return false;
        // one draw for the whole group (12-23): with one for each unit a group lost a few at every order and never came together again (the same
        // group kept: players 88%, ours 74%). Each unit's chance stays what it was, but for WITH_TAIL at both ends, where everyone or no one would go.
        const double one = WITH_TAIL + (1.0 - 2.0 * WITH_TAIL) * (double)us[11];
        for (int64_t t = 0; t < T; t++)
            if (t != u && tok[t * NET_F + KIND_OWN] > 0 && (!may || may(tuid[t])) && one < 1.0 / (1.0 + std::exp(-(double)out[L_WITH][t])))
                d.with_tok.push_back((int)t);
    }
    const int L_GAP = heads_.at("l_gap"), L_DIR = heads_.at("l_dir"), L_SN = heads_.at("l_sn");
    if (d.act && span && L_GAP >= 0 && (form == POS || (form == PLACE && CMD[d.kind] != 1))) {
        grp[u] = 1.f;    // the gesture's line, given the units that take it (opening_export.decide)
        for (int t : d.with_tok) grp[t] = 1.f;
        if (!run()) return false;
        if (!need(L_GAP)) return false;
        d.gap = draw(out[L_GAP].data(), (int)out[L_GAP].size(), us[12], nullptr, 1, 0, temper);
        line_parts[0] = d.gap;
        if (d.gap > 0) {
            if (!run()) return false;
            if (!need(L_DIR)) return false;
            d.dir = draw(out[L_DIR].data(), (int)out[L_DIR].size(), us[13], nullptr, 1, 0, temper);
            line_parts[1] = d.dir;
            if (form == PLACE) {
                if (!run()) return false;
                if (!need(L_SN)) return false;
                d.sn = draw(out[L_SN].data(), (int)out[L_SN].size(), us[14], nullptr, 1, 0, temper);
                line_parts[2] = d.sn;
                const int L_ROWS = heads_.at("l_rows"), L_ACROSS = heads_.at("l_across");
                if (L_ROWS >= 0) {      // a grid (12-23)
                    if (!run()) return false;
                    if (!need(L_ROWS)) return false;
                    d.rows = draw(out[L_ROWS].data(), (int)out[L_ROWS].size(), us[16], nullptr, 1, 0, temper);
                    line_parts[3] = d.rows;
                    if (d.rows > 0) {
                        if (!run()) return false;
                        if (!need(L_ACROSS)) return false;
                        d.across = draw(out[L_ACROSS].data(), (int)out[L_ACROSS].size(), us[17], nullptr, 1, 0, temper);
                    }
                }
            }
        }
    }
    return finish();
}

bool Net::to_order(const Decision& d, const std::vector<int64_t>& tuid, const std::vector<int>& option_defs,
                   const std::function<float(float, float)>& height,
                   const std::function<std::vector<float>(int64_t)>& qitem, Order& o) {
    if (!d.act || d.kind < 0) return false;
    o = Order();
    o.units = {(int)d.unit};
    for (int t : d.with_tok) o.units.push_back((int)tuid[t]);
    o.mods = d.mode;
    if (d.gap > 0 && d.dir >= 0) {  // examples.gap_of, dir_of
        o.line_gap = FORM[d.kind] == POS ? (float)(4.0 * std::pow(2.0, (d.gap - 1 + 0.5) / 8))   // gap_of
                                         : (float)(16 * d.gap);                                    // build_gap_of
        o.line_dir = (d.dir + (FORM[d.kind] != POS && d.dir % (NET_NDIR / 4) == 0 ? 0.0 : 0.5)) * 2 * 3.14159265358979323846 / NET_NDIR;     // dir_of, row_dir
        o.fold = FORM[d.kind] == POS;
        o.line_n = d.sn >= 0 ? d.sn + 2 : 0;
        if (d.rows > 0 && d.across >= 0) {      // gesture.across_of
            o.line_rows = d.rows + 1;
            o.line_across = (float)(16 * (d.across / 2 + 1) * (d.across % 2 ? 1 : -1));
        }
    }
    const Form form = FORM[d.kind];
    const int built = d.what >= 0 && d.what < (int)option_defs.size() ? option_defs[d.what] : 0;
    switch (form) {
        case WHAT:
            if (!built) return false;
            o.cmd = -built;
            return true;
        case PLACE:
            if (!built) return false;
            o.cmd = -built;      // at the queue's front when mods has 8 (space held): the writer inserts it
            o.params = {d.x, height(d.x, d.z), d.z, (float)d.face};
            return true;
        case POS:
            o.cmd = CMD[d.kind];
            o.params = {d.x, height(d.x, d.z), d.z};
            return true;
        case SPOT:
            o.cmd = CMD[d.kind];
            o.params = {d.x, height(d.x, d.z), d.z};
            return true;
        case CIRCLE:    // examples.rad_of
            if (d.rad < 0) return false;
            o.cmd = CMD[d.kind];
            o.params = {d.x, height(d.x, d.z), d.z, (float)(32 * std::pow(2.0, d.rad / 3.0))};
            return true;
        case TGT:
            if (d.tgt < 0) return false;
            o.cmd = CMD[d.kind];
            o.params = {(float)tuid[d.tgt]};
            return true;
        case BARE:
            o.cmd = CMD[d.kind];
            return true;
        case REMOVE: {  // the item the token stands for; the writer finds its tag in the unit's queue when it sends
            if (d.tgt < 0) return false;
            const int64_t code = -tuid[d.tgt] - NET_QTOK;
            std::vector<float> it = qitem(tuid[d.tgt]);
            if (code < 0 || it.size() != 4) return false;
            o.cmd = CMD[d.kind];
            o.item_unit = (int)(code / NET_QSTEP);
            o.item_place = (int)(code % NET_QSTEP);
            for (int i = 0; i < 4; i++) o.item[i] = it[i];
            return true;
        }
        case STATE:
            if (d.state < 0) return false;
            o.cmd = CMD[d.kind];
            o.params = {(float)d.state};
            return true;
        default:
            return false;
    }
}

}  // namespace bl
