// TEST ONLY (AI option test_orders=1). A short fixed list of orders to check that the writer's orders land as
// given: a build, queued builds, an insert at the queue's front, a reclaim of a feature, lab builds, a guard of a
// unit, and a constructor sent across the map so enemies come into sight and radar. It names units (armada/cortex
// names) and picks places itself, which the real AI must never do; it exists only for tools/native_smoke.py.
#pragma once
#include <string>
#include <vector>

#include "../src/order.h"
#include "../src/view.h"
#include "engine.h"
#include "reader.h"

namespace bl {

class TestOrders {
public:
    explicit TestOrders(const Engine& e) : e_(e) {}
    // DRILLS ONLY (AI option drill_list, tools/drill.py): the situation a drill starts in, a commander with a build list already given:
    // "name:n:dx:dz:stepx:stepz|..." (one list a round, # between) n buildings from (dx, dz) off the commander. From then on the network alone gives orders.
    TestOrders(const Engine& e, const std::string& list) : e_(e), list_(list), drill_(true) {}
    std::vector<Order> step(const View& v, const Reader& r, int frame);

private:
    int def_named(const std::string& name) const;
    std::string name_of(int unit) const;
    void site(int def, float x, float z, std::vector<float>& out, int facing = 0) const;
    bool finished(int unit) const;

    std::vector<Order> given_list(int frame);

    const Engine& e_;
    std::string list_;
    bool drill_ = false;
    int listed_ = -1, listed_at_ = 0, given_ = 0;
    int com_ = -1, lab_ = -1, nano_ = -1, nano_at_ = 0, guard_ = -1, scout_ = -1;
    bool lab_ordered_ = false, reclaimed_ = false;
    std::string side_;
    float sx_ = 0, sz_ = 0, dir_ = 1;
};

}  // namespace bl
