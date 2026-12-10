// tasks.groups_at and movement.group_class_of (runtime/armynet/group-model-design.md): the group reader's groups, the
// same in training and play; groups_check.py and parity check the two against each other.
#pragma once
#include <cstdint>
#include <vector>

namespace armynet {

enum GroupClass { VEHICLE, BOT, HOVER, AMPHIB, SHIP, SUB, AIR };
constexpr int GROUP_CAP = 96;

// move: movement.py's (land, water, under, slope, wade); -1 for a building
int group_class_of(bool fly, const double* move, bool kbot);

struct Groups {
    std::vector<int64_t> group;  // per unit
    std::vector<int64_t> joint;  // per group: its live task or position cluster
    std::vector<int64_t> cls;    // per group: its movement class
};

Groups groups_at(const std::vector<int64_t>& task, const std::vector<double>& x, const std::vector<double>& z,
                 const std::vector<int64_t>& mclass, const std::vector<int64_t>& uid, int cap = GROUP_CAP);

constexpr int BLOCK = 160;

// tasks.blocks_at: the attention block of every unit; joint is per unit
std::vector<int64_t> blocks_at(const std::vector<int64_t>& joint, const std::vector<double>& x,
                               const std::vector<double>& z, const std::vector<int64_t>& uid, int limit = BLOCK);

}  // namespace armynet
