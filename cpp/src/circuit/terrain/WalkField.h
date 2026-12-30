/*
 * WalkField.h
 *
 * Walking distance over the ground a move class can cross. The front between two sides is where both have equally far to walk.
 */

#ifndef SRC_CIRCUIT_TERRAIN_WALKFIELD_H_
#define SRC_CIRCUIT_TERRAIN_WALKFIELD_H_

#include <algorithm>
#include <cmath>
#include <functional>
#include <limits>
#include <queue>
#include <utility>
#include <vector>

namespace terrain {

class CWalkField {
public:
	static constexpr float FAR_AWAY = 1e9f;

	int nx = 0, nz = 0;
	float cell = 32.f;
	std::vector<char> open;

	// slope: 16-elmo tiles, height: 8-elmo squares, both of the engine's own maps
	void Init(int squaresX, int squaresZ, const std::vector<float>& slope, const std::vector<float>& height, int heightX,
			float maxSlope, float maxDepth, bool isFloat)
	{
		nx = squaresX / 4;
		nz = squaresZ / 4;
		const int sx = squaresX / 2;
		open.assign(nx * nz, 0);
		for (int z = 0; z < nz; ++z) {
			for (int x = 0; x < nx; ++x) {
				const float h = height[(z * 4 + 2) * heightX + x * 4 + 2];
				if (isFloat ? false : (h < -maxDepth)) {
					continue;
				}
				bool ok = true;
				for (int k = 0; ok && (k < 4); ++k) {
					ok = (isFloat && (h < 0.f)) || (slope[(z * 2 + k / 2) * sx + x * 2 + k % 2] <= maxSlope);
				}
				open[z * nx + x] = ok;
			}
		}
	}

	int CellOf(float x, float z) const
	{
		const int cx = std::min(std::max(int(x / cell), 0), nx - 1), cz = std::min(std::max(int(z / cell), 0), nz - 1);
		return cz * nx + cx;
	}
	float X(int i) const { return (i % nx + 0.5f) * cell; }
	float Z(int i) const { return (i / nx + 0.5f) * cell; }

	void Box(float l, float t, float r, float b, std::vector<int>& out) const
	{
		for (int i = 0; i < nx * nz; ++i) {
			if (open[i] && (X(i) >= l) && (X(i) <= r) && (Z(i) >= t) && (Z(i) <= b)) {
				out.push_back(i);
			}
		}
	}

	// Elmos of walk from the nearest source to every cell; FAR_AWAY where there is no way
	void Walk(const std::vector<int>& from, std::vector<float>& dist) const
	{
		dist.assign(nx * nz, FAR_AWAY);
		using Node = std::pair<float, int>;
		std::priority_queue<Node, std::vector<Node>, std::greater<Node>> q;
		for (int i : from) {
			dist[i] = 0.f;
			q.emplace(0.f, i);
		}
		static const int DX[8] = {1, -1, 0, 0, 1, 1, -1, -1}, DZ[8] = {0, 0, 1, -1, 1, -1, 1, -1};
		while (!q.empty()) {
			const Node n = q.top();
			q.pop();
			if (n.first > dist[n.second]) {
				continue;
			}
			const int x = n.second % nx, z = n.second / nx;
			for (int k = 0; k < 8; ++k) {
				const int ax = x + DX[k], az = z + DZ[k];
				if ((ax < 0) || (az < 0) || (ax >= nx) || (az >= nz) || !open[az * nx + ax]) {
					continue;
				}
				if ((k > 3) && (!open[z * nx + ax] || !open[az * nx + x])) {
					continue;
				}
				const float d = n.first + ((k > 3) ? 1.41421356f : 1.f) * cell;
				if (d < dist[az * nx + ax]) {
					dist[az * nx + ax] = d;
					q.emplace(d, az * nx + ax);
				}
			}
		}
	}

	// Our cells that touch theirs: the last ground we reach first
	void Front(const std::vector<float>& ours, const std::vector<float>& theirs, std::vector<int>& out) const
	{
		for (int z = 0; z < nz; ++z) {
			for (int x = 0; x < nx; ++x) {
				const int i = z * nx + x;
				if ((ours[i] >= FAR_AWAY) || (theirs[i] >= FAR_AWAY) || (ours[i] > theirs[i])) {
					continue;
				}
				const int nb[4] = {(x > 0) ? i - 1 : i, (x + 1 < nx) ? i + 1 : i, (z > 0) ? i - nx : i, (z + 1 < nz) ? i + nx : i};
				for (int j : nb) {
					if ((ours[j] < FAR_AWAY) && (ours[j] > theirs[j])) {
						out.push_back(i);
						break;
					}
				}
			}
		}
	}
};

} // namespace terrain

#endif // SRC_CIRCUIT_TERRAIN_WALKFIELD_H_
