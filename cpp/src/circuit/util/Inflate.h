/*
 * Inflate.h
 *
 * base64url(zlib(...)) as the lobby packs its map options; the AI links no zlib.
 */

#ifndef SRC_CIRCUIT_UTIL_INFLATE_H_
#define SRC_CIRCUIT_UTIL_INFLATE_H_

#include <string>
#include <vector>

namespace utils {

inline std::string Base64Decode(const std::string& in)
{
	std::string out;
	unsigned int acc = 0;
	int bits = 0;
	for (char c : in) {
		int v;
		if ((c >= 'A') && (c <= 'Z')) v = c - 'A';
		else if ((c >= 'a') && (c <= 'z')) v = c - 'a' + 26;
		else if ((c >= '0') && (c <= '9')) v = c - '0' + 52;
		else if ((c == '-') || (c == '+')) v = 62;
		else if ((c == '_') || (c == '/')) v = 63;
		else continue;
		acc = (acc << 6) | v;
		bits += 6;
		if (bits >= 8) {
			bits -= 8;
			out.push_back(char((acc >> bits) & 0xFF));
		}
	}
	return out;
}

// RFC 1951 behind a zlib header; false on anything malformed. The checksum is not read.
class CInflate {
public:
	static bool Zlib(const std::string& in, std::string& out)
	{
		if ((in.size() < 6) || ((in[0] & 0x0F) != 8) || ((((unsigned char)in[0] << 8) | (unsigned char)in[1]) % 31 != 0)) {
			return false;
		}
		CInflate z(in, 2, out);
		return z.Run();
	}

private:
	static constexpr size_t OUT_MAX = 4u << 20;
	struct STree {
		int count[16];
		std::vector<int> symbol;
	};

	CInflate(const std::string& i, size_t p, std::string& o) : in(i), pos(p), out(o) {}

	int Bits(int n)
	{
		while (have < n) {
			if (pos >= in.size()) {
				bad = true;
				return 0;
			}
			acc |= (unsigned int)(unsigned char)in[pos++] << have;
			have += 8;
		}
		const int v = acc & ((1u << n) - 1);
		acc >>= n;
		have -= n;
		return v;
	}

	static void Build(STree& t, const std::vector<int>& len, int from, int n)
	{
		for (int& c : t.count) c = 0;
		for (int i = 0; i < n; ++i) ++t.count[len[from + i]];
		t.count[0] = 0;
		int offs[16] = {0};
		for (int i = 1; i < 16; ++i) offs[i] = offs[i - 1] + t.count[i - 1];
		t.symbol.assign(n, 0);
		for (int i = 0; i < n; ++i) {
			if (len[from + i] != 0) t.symbol[offs[len[from + i]]++] = i;
		}
	}

	int Decode(const STree& t)
	{
		int code = 0, first = 0, index = 0;
		for (int l = 1; l < 16; ++l) {
			code |= Bits(1);
			if (bad) return -1;
			const int c = t.count[l];
			if (code - c < first) return t.symbol[index + (code - first)];
			index += c;
			first = (first + c) << 1;
			code <<= 1;
		}
		bad = true;
		return -1;
	}

	bool Codes(const STree& lit, const STree& dist)
	{
		static const int lBase[29] = {3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258};
		static const int lExt[29] = {0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0};
		static const int dBase[30] = {1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577};
		static const int dExt[30] = {0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13};
		for (;;) {
			const int s = Decode(lit);
			if (bad || (out.size() > OUT_MAX)) return false;
			if (s < 256) {
				out.push_back(char(s));
				continue;
			}
			if (s == 256) return true;
			if (s > 285) return false;
			const int len = lBase[s - 257] + Bits(lExt[s - 257]);
			const int d = Decode(dist);
			if (bad || (d > 29)) return false;
			const size_t back = dBase[d] + Bits(dExt[d]);
			if (bad || (back > out.size())) return false;
			for (int i = 0; i < len; ++i) out.push_back(out[out.size() - back]);
		}
	}

	bool Run()
	{
		for (;;) {
			const int last = Bits(1), type = Bits(2);
			if (bad) return false;
			if (type == 0) {
				acc = 0;
				have = 0;
				if (pos + 4 > in.size()) return false;
				const size_t n = (unsigned char)in[pos] | ((unsigned char)in[pos + 1] << 8);
				pos += 4;
				if (pos + n > in.size()) return false;
				out.append(in, pos, n);
				pos += n;
			} else if (type == 1) {
				std::vector<int> len(320, 8);
				for (int i = 144; i < 256; ++i) len[i] = 9;
				for (int i = 256; i < 280; ++i) len[i] = 7;
				for (int i = 288; i < 320; ++i) len[i] = 5;
				STree lit, dist;
				Build(lit, len, 0, 288);
				Build(dist, len, 288, 30);
				if (!Codes(lit, dist)) return false;
			} else if (type == 2) {
				static const int order[19] = {16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15};
				const int nl = Bits(5) + 257, nd = Bits(5) + 1, nc = Bits(4) + 4;
				std::vector<int> len(320, 0);
				for (int i = 0; i < nc; ++i) len[order[i]] = Bits(3);
				STree t;
				Build(t, len, 0, 19);
				std::vector<int> l2(320, 0);
				for (int i = 0; i < nl + nd; ) {
					const int s = Decode(t);
					if (bad) return false;
					if (s < 16) {
						l2[i++] = s;
						continue;
					}
					if ((s == 16) && (i == 0)) return false;
					const int v = (s == 16) ? l2[i - 1] : 0;
					int r = (s == 16) ? 3 + Bits(2) : (s == 17) ? 3 + Bits(3) : 11 + Bits(7);
					if (bad || (i + r > nl + nd)) return false;
					while (r-- > 0) l2[i++] = v;
				}
				STree lit, dist;
				Build(lit, l2, 0, nl);
				Build(dist, l2, nl, nd);
				if (!Codes(lit, dist)) return false;
			} else {
				return false;
			}
			if (last != 0) return true;
		}
	}

	const std::string& in;
	size_t pos;
	std::string& out;
	unsigned int acc = 0;
	int have = 0;
	bool bad = false;
};

} // namespace utils

#endif // SRC_CIRCUIT_UTIL_INFLATE_H_
