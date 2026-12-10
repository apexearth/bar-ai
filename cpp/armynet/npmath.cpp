#include "npmath.h"
#ifdef _MSC_VER
#define NP_NOINLINE __declspec(noinline)
#else
#define NP_NOINLINE __attribute__((noinline))
#endif

#include <cmath>
#include <cstring>

#pragma fp_contract(off)

namespace np {

template <class T> static T pairwise(const T* a, int64_t n) {
    if (n < 8) {
        T res = -0.0;
        for (int64_t i = 0; i < n; i++) res += a[i];
        return res;
    }
    if (n <= 128) {
        T r[8];
        for (int j = 0; j < 8; j++) r[j] = a[j];
        int64_t i = 8;
        for (; i < n - (n % 8); i += 8)
            for (int j = 0; j < 8; j++) r[j] += a[i + j];
        T res = ((r[0] + r[1]) + (r[2] + r[3])) + ((r[4] + r[5]) + (r[6] + r[7]));
        for (; i < n; i++) res += a[i];
        return res;
    }
    int64_t n2 = n / 2;
    n2 -= n2 % 8;
    return pairwise(a, n2) + pairwise(a + n2, n - n2);
}

NP_NOINLINE float sum_f32(const float* a, int64_t n) { return 0.0f + pairwise(a, n); }
NP_NOINLINE double sum_f64(const double* a, int64_t n) { return 0.0 + pairwise(a, n); }
NP_NOINLINE float mean_f32(const float* a, int64_t n) { return sum_f32(a, n) / static_cast<float>(n); }
NP_NOINLINE double mean_f64(const double* a, int64_t n) { return sum_f64(a, n) / static_cast<double>(n); }

NP_NOINLINE float fmaf(float a, float b, float c) { return std::fmaf(a, b, c); }

// numpy/_core/src/umath/loops_exponent_log.dispatch.c.src simd_exp_FLOAT with fma_scalef_ps, one lane
NP_NOINLINE float expf(float x) {
    const float xmax = 88.72283935546875f, xmin = -103.97208404541015625f;
    if (x != x) return x;
    bool big = x >= xmax, small = x <= xmin;
    if (big || small) x = 0.0f;
    const float c1 = -6.93145752e-1f, c2 = -1.42860677e-6f;
    const float p0 = 9.999999999980870924916e-01f, p1 = 7.257664613233124478488e-01f,
                p2 = 2.473615434895520810817e-01f, p3 = 5.114512081637298353406e-02f,
                p4 = 6.757896990527504603057e-03f, p5 = 5.082762527590693718096e-04f;
    const float q0 = 1.0f, q1 = -2.742335390411667452936e-01f, q2 = 2.159509375685829852307e-02f;
    const float magic = 0x1.800000p+23f, log2e = 1.442695040888963407359924681001892137f;
    float quad = x * log2e;
    quad = quad + magic;
    quad = quad - magic;
    float r = std::fmaf(quad, c1, x);
    r = std::fmaf(quad, c2, r);
    r = std::fmaf(quad, 0.0f, r);
    float num = std::fmaf(p5, r, p4);
    num = std::fmaf(num, r, p3);
    num = std::fmaf(num, r, p2);
    num = std::fmaf(num, r, p1);
    num = std::fmaf(num, r, p0);
    float den = std::fmaf(q2, r, q1);
    den = std::fmaf(den, r, q0);
    float poly = num / den;
    int32_t q = static_cast<int32_t>(std::nearbyintf(quad));
    float out;
    if (quad <= -125.0f) {
        float diff = -(quad - (-125.0f));
        int32_t two = 1 << static_cast<int32_t>(std::nearbyintf(diff));
        int32_t qq = static_cast<int32_t>(std::nearbyintf(quad > -125.0f ? quad : -125.0f));
        int32_t bits;
        std::memcpy(&bits, &poly, 4);
        bits += qq << 23;
        std::memcpy(&poly, &bits, 4);
        out = poly / static_cast<float>(two);
    } else {
        int32_t bits;
        std::memcpy(&bits, &poly, 4);
        bits += static_cast<int32_t>(static_cast<uint32_t>(q) << 23);
        std::memcpy(&out, &bits, 4);
    }
    if (big) return INFINITY;
    if (small) return 0.0f;
    return out;
}

NP_NOINLINE float log1pf(float x) { return ::log1pf(x); }
NP_NOINLINE float expm1f(float x) { return ::expm1f(x); }
NP_NOINLINE float hypotf(float x, float y) { return ::hypotf(x, y); }
NP_NOINLINE double exp(double x) { return std::exp(x); }
NP_NOINLINE double log1p(double x) { return std::log1p(x); }
NP_NOINLINE double hypot(double x, double y) { return std::hypot(x, y); }
NP_NOINLINE double sqrt(double x) { return std::sqrt(x); }
NP_NOINLINE float rintf(float x) { return std::nearbyintf(x); }
NP_NOINLINE double rint(double x) { return std::nearbyint(x); }
NP_NOINLINE float powf(float x, float y) { return ::powf(x, y); }
NP_NOINLINE float atan2f(float y, float x) { return ::atan2f(y, x); }
NP_NOINLINE double pow(double x, double y) { return std::pow(x, y); }
NP_NOINLINE double atan2(double y, double x) { return std::atan2(y, x); }
NP_NOINLINE double cos(double x) { return std::cos(x); }
NP_NOINLINE double sin(double x) { return std::sin(x); }

}  // namespace np
