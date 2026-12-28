#include "line.h"

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>

namespace bl {

// Hungarian method with potentials (O(n^3)), rows 1..n against columns 1..n.
std::vector<int> assign_min(const std::vector<double>& a, int n) {
    const double INF = std::numeric_limits<double>::infinity();
    std::vector<double> u(n + 1, 0), v(n + 1, 0);
    std::vector<int> p(n + 1, 0), way(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        p[0] = i;
        int j0 = 0;
        std::vector<double> minv(n + 1, INF);
        std::vector<char> used(n + 1, 0);
        do {
            used[j0] = 1;
            const int i0 = p[j0];
            double delta = INF;
            int j1 = 0;
            for (int j = 1; j <= n; j++)
                if (!used[j]) {
                    const double cur = a[(size_t)(i0 - 1) * n + (j - 1)] - u[i0] - v[j];
                    if (cur < minv[j]) {
                        minv[j] = cur;
                        way[j] = j0;
                    }
                    if (minv[j] < delta) {
                        delta = minv[j];
                        j1 = j;
                    }
                }
            for (int j = 0; j <= n; j++)
                if (used[j]) {
                    u[p[j]] += delta;
                    v[j] -= delta;
                } else {
                    minv[j] -= delta;
                }
            j0 = j1;
        } while (p[j0] != 0);
        do {
            const int j1 = way[j0];
            p[j0] = p[j1];
            j0 = j1;
        } while (j0);
    }
    std::vector<int> col(n, -1);
    for (int j = 1; j <= n; j++)
        if (p[j]) col[p[j] - 1] = j - 1;
    return col;
}

std::vector<int> no_cross(const std::vector<XZ>& units, const std::vector<XZ>& spots) {
    const int n = (int)units.size();
    std::vector<int> us(n), ns(n);
    for (int i = 0; i < n; i++) us[i] = ns[i] = i;
    if (n < 2) return ns;
    double far = -1, dx = 1, dz = 0;      // the longest stretch between two units, or the line itself
    auto pair = [&](XZ a, XZ b) {
        const double x = (double)a.x - b.x, z = (double)a.z - b.z;
        if (x * x + z * z > far) far = x * x + z * z, dx = x, dz = z;
    };
    for (int i = 0; i < n; i++)
        for (int k = i - 1; k >= 0; k--) pair(units[k], units[i]);
    pair(spots[n - 1], spots[0]);
    // the widget sorts by z + x * dx / dz: the place along the stretch, turned round when dz < 0 (for both alike)
    auto key = [&](XZ p) { return p.x * dx + p.z * dz; };
    std::stable_sort(us.begin(), us.end(), [&](int a, int b) { return key(units[a]) < key(units[b]); });
    std::stable_sort(ns.begin(), ns.end(), [&](int a, int b) { return key(spots[a]) < key(spots[b]); });
    std::vector<int> to(n);
    for (int i = 0; i < n; i++) to[us[i]] = ns[i];
    std::vector<double> M(n), C(n);
    std::vector<int> fin, chk(us);
    fin.reserve(n);
    for (int64_t left = 300000; !chk.empty() && left > 0;) {
        const int u = chk.back();
        const double ux = units[u].x, uz = units[u].z, nx = spots[to[u]].x, nz = spots[to[u]].z;
        const double m = (nz - uz) / (nx - ux), c = uz - m * ux;
        bool clash = false;
        left--;
        for (size_t i = 0; i < fin.size(); i++) {
            const int f = fin[i];
            const XZ a = units[f], b = spots[to[f]];
            const double ix = (C[f] - c) / (m - M[f]), iz = m * ix + c;
            left--;
            if ((ux - ix) * (ix - nx) >= 0 && (uz - iz) * (iz - nz) >= 0 && (a.x - ix) * (ix - b.x) >= 0 && (a.z - iz) * (iz - b.z) >= 0) {
                std::swap(to[u], to[f]);
                fin[i] = fin.back();
                fin.pop_back();
                chk.push_back(f);
                clash = true;
                break;
            }
        }
        if (clash) continue;
        fin.push_back(u);
        chk.pop_back();
        M[u] = m, C[u] = c;
    }
    return to;
}

std::vector<XZ> formation(XZ c, float gap, float ang, const std::vector<XZ>& starts, double* cost, int least) {
    const int n = (int)starts.size();
    std::vector<XZ> spots(n), out(n);
    const double ux = std::cos((double)ang), uz = std::sin((double)ang), half = (double)gap * (n - 1) / 2;
    for (int k = 0; k < n; k++) {
        const double t = n > 1 ? -half + 2 * half * k / (n - 1) : 0.0;
        spots[k] = {(float)(c.x + t * ux), (float)(c.z + t * uz)};
    }
    if (n > least) {
        const std::vector<int> to = no_cross(starts, spots);
        double sum = 0;
        for (int i = 0; i < n; i++) {
            out[i] = spots[to[i]];
            sum += std::floor(std::hypot((double)out[i].x - starts[i].x, (double)out[i].z - starts[i].z) + 0.5);
        }
        if (cost) *cost = sum;
        return out;
    }
    std::vector<double> d((size_t)n * n);
    for (int i = 0; i < n; i++)
        for (int k = 0; k < n; k++) {
            const double dx = (double)spots[k].x - starts[i].x, dz = (double)spots[k].z - starts[i].z;
            d[(size_t)i * n + k] = std::floor(std::sqrt(dx * dx + dz * dz) + 0.5);
        }
    std::vector<int> col = assign_min(d, n);
    double total = 0;
    for (int i = 0; i < n; i++) {
        out[i] = spots[col[i]];
        total += d[(size_t)i * n + col[i]];
    }
    if (cost) *cost = total;
    return out;
}

std::vector<XZ> build_line(XZ first, float step, double ang, int n) {
    std::vector<XZ> out(n);
    const double c = std::cos(ang), s = std::sin(ang);
    const bool xmajor = std::fabs(c) >= std::fabs(s);
    const double sgn = (xmajor ? c : s) < 0 ? -1.0 : ((xmajor ? c : s) > 0 ? 1.0 : 0.0);
    const double slope = xmajor ? s / c : c / s;
    for (int k = 0; k < n; k++) {
        const double m = (double)k * step * sgn;
        const double minor = std::floor(m * slope / 16 + 0.5) * 16;
        if (xmajor) out[k] = {(float)(first.x + m), (float)(first.z + minor)};
        else out[k] = {(float)(first.x + minor), (float)(first.z + m)};
    }
    return out;
}

std::vector<XZ> build_grid(XZ first, float step, double ang, int n, int rows, float across) {
    std::vector<XZ> out((size_t)n * rows);
    const double c = std::cos(ang), s = std::sin(ang);
    const bool x = std::fabs(c) >= std::fabs(s);
    const float sgn = (x ? c : s) >= 0 ? 1.0f : -1.0f;
    for (int i = 0; i < n * rows; i++) {
        const int r = i / n, k = i % n;
        const float a = sgn * step * (r % 2 ? n - 1 - k : k), b = across * r;
        out[i] = x ? XZ{first.x + a, first.z + b} : XZ{first.x + b, first.z + a};
    }
    return out;
}

}  // namespace bl
