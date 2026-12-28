#pragma once
#include <chrono>
#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <intrin.h>
#endif

namespace bl {

// This thread's own work so far in ms: not the time it stood still because Windows ran something else (12-26: a test game's worst frames were mostly that)
inline double work_ms() {
#ifdef _WIN32
    static double per_ms = 0;
    if (per_ms == 0) {
        const auto t0 = std::chrono::steady_clock::now();
        const unsigned long long c0 = __rdtsc();
        while (std::chrono::steady_clock::now() - t0 < std::chrono::milliseconds(5)) {}
        per_ms = (double)(__rdtsc() - c0) / std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
    }
    ULONG64 c = 0;
    QueryThreadCycleTime(GetCurrentThread(), &c);
    return (double)c / per_ms;
#else
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count();
#endif
}

}  // namespace bl
