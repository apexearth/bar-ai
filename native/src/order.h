// One order as the network gave it, already in the engine's terms: the writer sends it unchanged to each unit.
#pragma once
#include <vector>

namespace bl {

struct Order {
    std::vector<int> units;     // own unit ids it goes to
    int cmd = 0;                // engine command id; negative: build unit type -cmd
    int mods = 0;               // shift 1 (queue at end), ctrl 2, alt 4 (insert at front), as the player's keys
    std::vector<float> params;  // as a player's order carries them: x, y, z[, facing] for a place; a unit id; ...
    // A remove (cmd 2) names a queue item instead: the unit whose queue it is, its place there, and the item as the
    // network saw it (cmd, x, z, target uid as the View's qitems row). The writer sends the item's tag as the param.
    int item_unit = -1, item_place = -1;
    // A line (docs/gestures.md; native/src/line.h): line_gap > 0. A formation (fold) gives each unit its own spot
    // along the line through params' x, z; a build line queues line_n buildings from params' x, z.
    float line_gap = 0;
    double line_dir = 0;
    int line_n = 0;
    int line_rows = 1;        // a grid (12-23): rows of line_n, and the step to the next row in elmos, signed
    float line_across = 0;
    bool fold = false;
    float item[4] = {0, 0, 0, 0};
};

}  // namespace bl
