// The engine's plain C AI interface, wrapped just enough to read it: one callback table and this AI's id.
// Nothing here decides anything; it reads the game and sends commands.
#pragma once
#include <algorithm>
#include <climits>
#include <cmath>
#include <cstdarg>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <vector>

#include "ExternalAI/Interface/SSkirmishAICallback.h"

namespace bl {

struct Engine {
    const SSkirmishAICallback* cb = nullptr;
    int id = -1;

    void log(const char* fmt, ...) const {
        char buf[2048];
        va_list a;
        va_start(a, fmt);
        int n = std::snprintf(buf, sizeof(buf), "[BARLearned] ");
        std::vsnprintf(buf + n, sizeof(buf) - n, fmt, a);
        va_end(a);
        cb->Log_log(id, buf);
    }

    // An AI option from the start script ([AI] OPTIONS), else the environment variable BL_<KEY upper>, else def.
    std::string option(const char* key, const char* def = "") const {
        const char* v = cb->SkirmishAI_OptionValues_getValueByKey(id, key);
        if (v && *v) return v;
        std::string env = "BL_";
        for (const char* p = key; *p; p++) env += (char)((*p >= 'a' && *p <= 'z') ? *p - 32 : *p);
        const char* e = std::getenv(env.c_str());
        return (e && *e) ? e : def;
    }

    int frame() const { return cb->Game_getCurrentFrame(id); }
    int team() const { return cb->Game_getMyTeam(id); }
    int ally() const { return cb->Game_getMyAllyTeam(id); }

    // The id list from one of the engine's FETCHER calls (fn(id, buf, max) -> count). A null buffer does not give
    // the count for unit lists (FilterUnitsVector stops at max 0), so the buffer grows until the list fits.
    template <class F> std::vector<int> ids(F fn) const {
        std::vector<int> v(4096);
        for (;;) {
            int n = fn(id, v.data(), (int)v.size());
            if (n < (int)v.size()) {
                v.resize(n > 0 ? n : 0);
                return v;
            }
            v.resize(v.size() * 2);
        }
    }
    std::vector<int> friendly() const { return ids(cb->getFriendlyUnits); }
    std::vector<int> enemies_los() const { return ids(cb->getEnemyUnits); }
    std::vector<int> enemies_los_radar() const { return ids(cb->getEnemyUnitsInRadarAndLos); }
    std::vector<int> features() const { return ids(cb->getFeatures); }
    // neutral units in sight or on radar, allied ones always: BAR makes every new nanoframe neutral until 5% built
    // (unit_prevent_nanoframe_blocking_hax.lua), and the friendly and enemy lists skip neutral units
    std::vector<int> neutral() const { return ids(cb->getNeutralUnits); }

    void pos(int unit, float& x, float& z) const {
        float p[3] = {0, 0, 0};
        cb->Unit_getPos(id, unit, p);
        x = p[0];
        z = p[2];
    }
};

// Recoil's Lua formats every %f/%g/%e number with its own routine, in single precision: spring_lua_ftoa in
// rts/lib/lua/include/LuaUser.cpp (Spring engine, GPL v2 or later), which this follows for a given precision. It
// prints the precision as fixed decimals whatever the letter ("%.4g" gives 2291.6016) and rounds ties away from
// zero (C's printf rounds 1000.5 to 1000, Lua to 1001).
inline std::string lua_format(float f, int precision) {
    char buf[64];
    if (std::isnan(f) || std::isinf(f)) {
        std::snprintf(buf, sizeof(buf), "%f", (double)f);
        return buf;
    }
    std::string out;
    int x = (int)f;
    if ((float)x == f) {
        out = std::to_string(x);
        if (precision > 0) out += "." + std::string(precision, '0');
        return out;
    }
    if (std::signbit(f)) {
        f = -f;
        out = "-";
    }
    float trunc_f;
    float fract_f = std::modf(f, &trunc_f);
    // HandleRounding: a fraction that rounds up to 1 carries into the integer part
    const float round_limit = (float)(1.0f - 0.5f * std::pow(0.1f, precision));    // pow(float, int) is a double
    bool carry = false;
    if (fract_f >= round_limit) {
        fract_f = 0.0f;
        carry = true;
    }
    // PrintIntPart (the Windows branch first, as the engine BAR ships is built for Windows)
    if (trunc_f < (float)(INT_MAX - (int)carry))
        std::snprintf(buf, sizeof(buf), "%d", (int)trunc_f + (int)carry);
    else
        std::snprintf(buf, sizeof(buf), "%lld", (long long)trunc_f + (long long)carry);
    out += buf;
    if (precision > 0) {
        // PrintFractPart: digits rounded half up on the fraction as a double, zero-padded, trailing zeros trimmed
        // down to the precision
        static const double pow10[11] = {1, 1e1, 1e2, 1e3, 1e4, 1e5, 1e6, 1e7, 1e8, 1e9, 1e10};
        const double p = precision < 11 ? pow10[precision] : std::pow(10.0, precision);
        const long long i = (long long)((double)fract_f * p + 0.5);
        std::string s = std::to_string(i);
        if ((int)s.size() < precision) s = std::string(precision - s.size(), '0') + s;
        while (s.size() > (size_t)std::max(1, precision) && s.back() == '0') s.pop_back();
        out += "." + s;
    }
    return out;
}

// A number as the recorder's text has it, read back: what training saw. `fmt` is the widget's "%.<n>f" or "%.<n>g".
inline double printed_slow(double v, const char* fmt) {
    const char* dot = std::strchr(fmt, '.');
    int precision = dot ? std::atoi(dot + 1) : 6;
    if (precision > 15) precision = 15;
    return std::strtod(lua_format((float)v, precision).c_str(), nullptr);
}

// The same number without writing and reading text (12-26: every field of every unit went through it once a second, on the game's thread). lua_format's own
// steps; whole and fraction together stay under 2^53, so one division rounds as strtod does. Whatever is unusual takes the old way.
// native/test/printed_check.cpp compares the two.
inline double printed(double v, const char* fmt) {
    static const double pow10[5] = {1, 1e1, 1e2, 1e3, 1e4};
    static const float limit[5] = {(float)(1.0f - 0.5f * std::pow(0.1f, 0)), (float)(1.0f - 0.5f * std::pow(0.1f, 1)), (float)(1.0f - 0.5f * std::pow(0.1f, 2)),
                                   (float)(1.0f - 0.5f * std::pow(0.1f, 3)), (float)(1.0f - 0.5f * std::pow(0.1f, 4))};
    float f = (float)v;
    const int n = fmt[0] == '%' && fmt[1] == '.' && fmt[2] >= '0' && fmt[2] <= '4' && !(fmt[3] >= '0' && fmt[3] <= '9') ? fmt[2] - '0' : -1;
    if (n < 0 || !(std::fabs(f) < 1e9f)) return printed_slow(v, fmt);
    if ((float)(int)f == f) return (double)(int)f;
    const bool minus = std::signbit(f);
    if (minus) f = -f;
    float whole;
    const float part = std::modf(f, &whole);
    const bool carry = part >= limit[n];
    const long long i = carry ? 0 : (long long)((double)part * pow10[n] + 0.5);
    if (n > 0 && i >= (long long)pow10[n]) return printed_slow(v, fmt);
    const double r = n == 0 ? (double)((long long)whole + carry) : ((double)((long long)whole + carry) * pow10[n] + (double)i) / pow10[n];
    return minus ? -r : r;
}

}  // namespace bl
