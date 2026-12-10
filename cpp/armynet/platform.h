// What the helper needs from the OS, Windows and Linux: the seat lock, the parent watch, the timer resolution, and an
// md5 of the model files (RFC 1321, so both builds give the same digest without an OS crypto library).
#pragma once
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#ifdef _WIN32
#define NOMINMAX
#include <windows.h>
#include <timeapi.h>
#pragma comment(lib, "winmm.lib")
#else
#include <cerrno>
#include <csignal>
#include <fcntl.h>
#include <sys/file.h>
#include <sys/prctl.h>
#include <unistd.h>
#endif

namespace armynet {

// the first server to hold <seat>/serve.lock keeps the seat; the OS drops it when the holder ends, however it ends
struct SeatLock {
#ifdef _WIN32
    HANDLE h = INVALID_HANDLE_VALUE;
    bool take(const std::filesystem::path& p, const std::string& note) {
        h = CreateFileW(p.wstring().c_str(), GENERIC_WRITE, 0, nullptr, OPEN_ALWAYS,
                        FILE_ATTRIBUTE_NORMAL | FILE_FLAG_DELETE_ON_CLOSE, nullptr);
        if (h == INVALID_HANDLE_VALUE) return false;
        DWORD w = 0;
        WriteFile(h, note.data(), static_cast<DWORD>(note.size()), &w, nullptr);
        return true;
    }
#else
    int fd = -1;
    bool take(const std::filesystem::path& p, const std::string& note) {
        fd = open(p.c_str(), O_RDWR | O_CREAT | O_CLOEXEC, 0644);
        if (fd < 0) return false;
        if (flock(fd, LOCK_EX | LOCK_NB) != 0) {
            close(fd);
            fd = -1;
            return false;
        }
        if (ftruncate(fd, 0) == 0 && write(fd, note.data(), note.size()) < 0) {
        }
        return true;
    }
#endif
};

inline long self_pid() {
#ifdef _WIN32
    return static_cast<long>(GetCurrentProcessId());
#else
    return static_cast<long>(getpid());
#endif
}

// the game's engine process: when it is gone the helper ends. On Linux the kernel also kills the helper with its
// parent (PR_SET_PDEATHSIG), the job object's counterpart; the poll covers a helper whose parent is not the engine
struct ParentWatch {
    long pid = 0;
#ifdef _WIN32
    HANDLE h = nullptr;
    bool open(long p) {
        pid = p;
        h = OpenProcess(SYNCHRONIZE, FALSE, static_cast<DWORD>(p));
        return h != nullptr;
    }
    bool gone() const { return h != nullptr && WaitForSingleObject(h, 0) == WAIT_OBJECT_0; }
#else
    bool open(long p) {
        pid = p;
        if (getppid() == static_cast<pid_t>(p)) prctl(PR_SET_PDEATHSIG, SIGKILL);
        return !gone();
    }
    bool gone() const { return pid > 0 && kill(static_cast<pid_t>(pid), 0) != 0 && errno == ESRCH; }
#endif
};

inline void fine_timer() {
#ifdef _WIN32
    timeBeginPeriod(1);
#endif
}

class Md5 {
    uint32_t a0 = 0x67452301, b0 = 0xefcdab89, c0 = 0x98badcfe, d0 = 0x10325476;
    uint64_t len = 0;
    unsigned char buf[64];
    size_t used = 0;
    static uint32_t rol(uint32_t x, int c) { return (x << c) | (x >> (32 - c)); }
    void block(const unsigned char* p) {
        static const uint32_t K[64] = {
            0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, 0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501,
            0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be, 0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821,
            0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa, 0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8,
            0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed, 0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a,
            0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c, 0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70,
            0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05, 0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665,
            0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039, 0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1,
            0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1, 0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391};
        static const int S[64] = {7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22,
                                  5, 9,  14, 20, 5, 9,  14, 20, 5, 9,  14, 20, 5, 9,  14, 20,
                                  4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23,
                                  6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21};
        uint32_t M[16];
        for (int i = 0; i < 16; i++)
            M[i] = uint32_t(p[i * 4]) | (uint32_t(p[i * 4 + 1]) << 8) | (uint32_t(p[i * 4 + 2]) << 16) |
                   (uint32_t(p[i * 4 + 3]) << 24);
        uint32_t A = a0, B = b0, C = c0, D = d0;
        for (int i = 0; i < 64; i++) {
            uint32_t F;
            int g;
            if (i < 16) F = (B & C) | (~B & D), g = i;
            else if (i < 32) F = (D & B) | (~D & C), g = (5 * i + 1) % 16;
            else if (i < 48) F = B ^ C ^ D, g = (3 * i + 5) % 16;
            else F = C ^ (B | ~D), g = (7 * i) % 16;
            F = F + A + K[i] + M[g];
            A = D, D = C, C = B, B = B + rol(F, S[i]);
        }
        a0 += A, b0 += B, c0 += C, d0 += D;
    }

public:
    void update(const unsigned char* p, size_t n) {
        len += n;
        while (n > 0) {
            size_t k = std::min(n, size_t(64) - used);
            std::memcpy(buf + used, p, k);
            used += k, p += k, n -= k;
            if (used == 64) block(buf), used = 0;
        }
    }
    std::string hex() {
        const uint64_t bits = len * 8;
        const unsigned char pad = 0x80, zero = 0;
        update(&pad, 1);
        while (used != 56) update(&zero, 1);
        unsigned char lb[8];
        for (int i = 0; i < 8; i++) lb[i] = static_cast<unsigned char>(bits >> (8 * i));
        update(lb, 8);
        char out[33];
        const uint32_t v[4] = {a0, b0, c0, d0};
        for (int i = 0; i < 16; i++) std::snprintf(out + 2 * i, 3, "%02x", (v[i / 4] >> (8 * (i % 4))) & 0xff);
        return out;
    }
};

}  // namespace armynet
