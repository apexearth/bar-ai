// numpy's arithmetic where it is not plain IEEE: its sums (pairwise, from +0), its float32 exp (its own AVX2
// polynomial), and the C library calls it makes elsewhere. Every function here is out of line in npmath.cpp so the
// compiler cannot vectorise a caller's loop with its own math library.
#pragma once
#include <cstdint>

namespace np {

float sum_f32(const float* a, int64_t n);
double sum_f64(const double* a, int64_t n);
float mean_f32(const float* a, int64_t n);
double mean_f64(const double* a, int64_t n);

float expf(float x);  // np.exp on float32 (AVX2/FMA3 build)
float log1pf(float x);
float expm1f(float x);
float hypotf(float x, float y);
double exp(double x);
double log1p(double x);
double hypot(double x, double y);
double sqrt(double x);
float rintf(float x);
double rint(double x);
float fmaf(float a, float b, float c);
float powf(float x, float y);
float atan2f(float y, float x);
double pow(double x, double y);
double atan2(double y, double x);
double cos(double x);
double sin(double x);

}  // namespace np
