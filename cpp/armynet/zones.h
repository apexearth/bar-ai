// The zone model's inputs (M3, runtime/armynet/m3/release/spec-step3.md; tools/armynet/m3_data.py state() on the Mac).
#pragma once
#include <array>
#include <cstdint>
#include <string>
#include <unordered_map>
#include <vector>

#include "armynet.h"

namespace armynet {
namespace zone {

constexpr int ZONE = 512, PAD = 32, CP = 31, GF = 32, MAXG = 128, NCELL = PAD * PAD, NOUT = NCELL + 1;

struct Defs {  // per def id, as data.Game._setup reads them, plus def_kinds.json
    std::vector<int64_t> cls;
    std::vector<float> hp, speed, range, g, a, sight, radar, income;
    std::vector<uint8_t> eco, factory, maker;
    std::vector<uint8_t> ext;  // extractors (planes 30-31); empty for a 31-plane model
    std::vector<std::array<float, 5>> move;
    int64_t nd() const { return static_cast<int64_t>(cls.size()); }
    bool armed(int64_t d) const { return g[d] + a[d] > 0; }
    bool eco_static(int64_t d) const { return cls[d] == 0 && (eco[d] || factory[d] || income[d] > 0); }
    bool extractor(int64_t d) const { return d >= 0 && d < static_cast<int64_t>(ext.size()) && ext[d]; }
    static bool extractor_name(const std::string& n);  // m3_data: name matches mex|moho|uwmme, or is corexp
};

// unit rows (frame uid def team x z vx vz hp build sight cmd tx tz), in frame order, with their columns
struct Rowset {
    Rows U;
    std::vector<int64_t> frames, uid, udef, uteam, ually, ucls;
    void build(Rows u, const Defs& D, const std::unordered_map<int, int>& ally_of, bool sort);
    void at(int64_t f, std::vector<size_t>& o) const;
    int64_t find(int64_t f, int64_t id) const;  // the row of unit id at exactly frame f, or -1
};

// a hit resolved against the rows at its frame (rounded down to 10): the victim's place and sides, the attacker's
struct RHit {
    int64_t f = 0;
    bool vok = false, aok = false;
    double vx = 0, vz = 0, dmg = 0;
    int64_t vteam = -9, vally = -9, vbits = 0, abits = 0;
};
void resolve_hits(const Rowset& R, const std::vector<Hit>& hits, std::vector<RHit>& out);

struct Mem {  // the side's enemy memory (data.Game._memory), in uid order
    std::vector<double> x, z, hp;
    std::vector<int64_t> d;
    std::vector<uint8_t> st;
};
void memory(const Rowset& R, const Defs& D, int k, int64_t ally, int64_t f, bool absent_on, const AbsMarks& marks,
            Mem& m, bool hp_abs = false);  // hp_abs: health as share x max, a remembered foe at its last seen share
// absence_marks over the rows, merged with marks already folded out of the rows (History::absent)
AbsMarks marks_of(const Rowset& R, const Defs& D, const std::vector<int>& allies, const AbsLatest* prior, int64_t own_step = 30);

struct Map {
    int mapx = 0, mapz = 0, nx = 0, nz = 0;
    std::vector<double> water;  // nz x nx
    void setup(int mx, int mz, const std::vector<float>& heights, int hz, int hx);
};

// enemy mobile health per zone, before the log (plane 0 raw; closing reads it 10 s and 60 s back)
std::vector<double> raw_p0(const Mem& m, const Map& M);

struct Seen {  // per seat: every 300-frame sample from frame 0, the zones whose centre a seat unit saw
    std::vector<int64_t> steps;
    std::vector<std::vector<uint8_t>> grid;
};
void seen_sample(const Rowset& R, const Defs& D, const Map& M, int64_t team, int64_t f, Seen& S);

// the median range over distinct armed mobile (army, air) defs among the given def ids
double med_range_of(const Defs& D, const std::vector<int64_t>& defs);
int64_t group_class(const Defs& D, int64_t d, double med_range);
// The close-fight hand-off: `me` at (mx, mz) is in contact with `foe` at (fx, fz) when either can shoot the other, by
// its own range and a weapon that hits that target (air needs anti-air, anything else ground), widened by the distance
// both close in one 10-frame state at their speeds. Being inside its reach counts only when I could leave it within
// `horizon` frames at my speed: a gun no move escapes in that time is not a fight to hand over.
bool in_contact(const Defs& D, int64_t me, float mx, float mz, int64_t foe, float fx, float fz, double horizon);

struct In {
    const Rowset* R = nullptr;
    const Defs* D = nullptr;
    const Map* M = nullptr;
    double med_range = 400;
    int64_t team = 0, ally = 0, f = 0;
    int k = 0;
    bool absent_on = true;
    bool own_static_carry = false;  // own buildings off the 300-frame grid from the last grid sample at or before f (f1 sets)
    const AbsMarks* marks = nullptr;
    const std::vector<double>* p0_10 = nullptr;  // raw plane 0 at f - 300, f - 1800 (null: 0, as at the start)
    const std::vector<double>* p0_60 = nullptr;
    const Seen* seen = nullptr;
    const std::vector<RHit>* hits = nullptr;  // frame order
    const std::unordered_map<int64_t, int64_t>* last_order = nullptr;  // uid -> frame of the seat's last order to it
    int cp = CP;  // the model's plane count; 33 adds 30 known enemy extractors and 31 spots no ally holds, mask last
    const std::vector<std::array<float, 2>>* spots = nullptr;  // the map's metal spots (S lines)
    bool hp_abs = false;  // --hp-abs (live2h, Fable M53): every health input absolute, as training's M3_HPABS
};
struct Out {
    std::vector<float> planes, groups;  // CP x PAD x PAD, MAXG x GF
    std::vector<uint8_t> gmask;
    std::vector<int64_t> gcell;
    int n = 0, n_own = 0;
    std::vector<std::vector<int64_t>> members;
    std::vector<int> gcls, gzz, gxx;
    Mem mem;  // the memory at f, kept for the caller
};
void build(const In& in, Out& o);

}  // namespace zone
}  // namespace armynet
