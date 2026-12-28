// What one AI seat knows, as the same tables tools/game_view.py writes (one row layout, one column order), so the
// reader (tokens.cpp, a port of tools/examples.py) runs identically on a recorded game and in a live one.
// In a recording the tables hold every side; live, the AI fills them with only what its ally team could see.
#pragma once
#include <cstdint>
#include <map>
#include <string>
#include <vector>

namespace bl {

// A row-major float table: rows of `cols` numbers (game_view stores these as float32).
// In pieces of PIECE rows: in one vector the whole history was copied each time it outgrew itself, on the game's thread and late in a game the
// longest frame of all (12-26). One row lies together; the next row may be elsewhere.
struct Table {
    static constexpr int BITS = 12;
    static constexpr int64_t PIECE = 1 << BITS;
    int cols = 0;
    explicit Table(int c = 0) : cols(c) {}
    int64_t rows() const { return n_; }
    float* row(int64_t i) { return p_[(size_t)(i >> BITS)].data() + (i & (PIECE - 1)) * cols; }
    const float* row(int64_t i) const { return p_[(size_t)(i >> BITS)].data() + (i & (PIECE - 1)) * cols; }
    float& at(int64_t i, int c) { return row(i)[c]; }
    float at(int64_t i, int c) const { return row(i)[c]; }
    void push(const float* r) {
        if ((n_ & (PIECE - 1)) == 0) {
            p_.emplace_back();
            if (n_) p_.back().reserve((size_t)PIECE * cols);      // the first piece grows as it must: most tables stay small
        }
        p_.back().insert(p_.back().end(), r, r + cols);
        n_++;
    }
    void clear() { p_.clear(), n_ = 0; }
    void zeros(int64_t rows) {
        clear();
        const std::vector<float> none((size_t)cols, 0.0f);
        for (int64_t i = 0; i < rows; i++) push(none.data());
    }
    std::vector<float> flat() const {
        std::vector<float> all;
        all.reserve((size_t)(n_ * cols));
        for (auto& q : p_) all.insert(all.end(), q.begin(), q.end());
        return all;
    }

  private:
    std::vector<std::vector<float>> p_;
    int64_t n_ = 0;
};

struct TeamInfo {
    int ally = -1;
    float skill = 0;  // the player's rating (OpenSkill); in play, the setting the AI is given
    bool ai = false;  // an AI's seat, as the player list shows
};

constexpr int RAW = 63;  // stats per unit type (v5, 12-21: 33 + 29; v6: + commander), in game_view's stat_names order

struct View {
    // meta
    float size_x = 0, size_z = 0;     // map size in elmos
    float wind_min = 0, wind_max = 0, tidal = 0;
    int max_units = 32000;            // an order aimed at a feature names it as max_units + feature id
    std::vector<int> allies;          // ally teams in play (not Gaia), in order: bit 2*i of `sight` is allies[i]
    std::map<int, TeamInfo> teams;    // team id -> ally team, skill

    // unit types
    Table stats{RAW};                 // [defid] raw stats (row 0 unused)
    std::vector<std::pair<int, int>> opts;  // (builder defid, built defid): what each builder can build, in order
    std::vector<int> looks;           // [defid] the type it shows as to an enemy: a decoy's imitated type, else itself

    // map
    std::vector<float> heights;       // [z][x] ground height at cell centres hstep/2, 3*hstep/2, ...
    int heights_nx = 0, heights_nz = 0, hstep = 64;
    Table spots{2};                   // metal spots (x, z)
    // tools/ground.py: steepness (1 - cos) and height at the middle of 16-elmo squares; [defid] steepest, least and most depth it
    // moves on (-1 first: flies or stands)
    std::vector<float> slope, ground;
    int ground_nx = 0, ground_nz = 0;
    Table boxes{5};                // ally team, left, top, right, bottom (elmos): where each may start (examples.Game.boxes)
    Table limits{3};

    // rows in frame order
    Table feats{7};    // fid, x, z, metal, energy, born frame, gone frame (1e9 while there)
    // frame, uid, defid, team, x, z, vx, vz, health share, build share, sight, cmd, tx, tz, then (12-21) fire state,
    // move state, health lost over the last 5 s: examples.unit_rows (the reader keeps them live)
    Table units{23};   // + fire, move, health lost, flies when idle, last order, idle since, moved in 10 s, in 30 s, facing (examples.UNIT_COLS)
    Table econ{12};    // frame, team, metal cur storage pull income expense, energy the same
    Table orders{17};  // frame, team, uid, defid, cmd, mods, ux, uz, p0..p7, np
    std::vector<int64_t> queues;   // 5 per row: frame, uid, n, first item, item count
    Table qitems{4};               // cmd, x, z, target uid
    Table fin{2};                  // frame, uid: buildings finished (their rows come every 10 s)
    int enemy_coms = -1;           // enemy commanders left, as BAR's top bar shows; -1: counted from the rows
    Table hits{4};                 // frame, attacker uid (-1), victim uid, damage: summed over the 10 frames before
    Table repeats{3};              // frame, uid, value: every repeat order (examples.Game.repeats)
    Table dead{7};                 // frame, uid, defid, team, x, z, attacker team
};

}  // namespace bl
