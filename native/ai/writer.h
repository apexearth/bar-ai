// Sends an order to the engine exactly as the network gave it, to each of its units, and keeps the order rows
// (as game_view's `orders`: one per unit that can build). It changes nothing; the one check it makes is whether the
// game would refuse the build type (below), which it reports instead of sending.
//
// What the engine says back:
//   send() per unit: 0 taken (it goes out as a network command and runs a frame or more later), -1 bad unit id or
//   command, -2 orders not allowed now, -3 no such unit, -5 not our unit; ours: BLOCKED (-100), a build of a type the
//   game blocks for this team or builder (BAR's api_build_blocking: e.g. wind turbines on a low-wind map);
//   ITEM_GONE (-101), a remove whose queue item is no longer in the queue (finished or removed since);
//   NOT_ITS_QUEUE (-102), a remove sent to a unit other than the one whose queue holds the item.
//   NO_SUCH_MODE (-103), a state order the unit has no button for, or a value its button does not have.
//   A remove names a queue item (Order::item_*); the engine wants that item's tag, read here from the unit's queue.
//   After 0, the order can still be lost with no event: a Lua gadget's AllowCommand can refuse it (that is how
//   BLOCKED builds die, found 12-20), and a command the unit cannot do is dropped. A build on a blocked spot is
//   dropped or fails when the builder arrives (EVENT_UNIT_IDLE / EVENT_UNIT_MOVE_FAILED / EVENT_COMMAND_FINISHED).
//   Code that wants to know beforehand may ask the engine (allowed, it decides nothing): Map_isPossibleToBuildAt for
//   a place, Unit_getSupportedCommands for the commands and build options the unit has now (with isDisabled).
//   The command id passed to handleCommand must be -1: an id >= 0 makes a "tracked" network message that the
//   2026.09.03 server drops (infolog "Unhandled net msg (76)") although send() said 0.
#pragma once
#include <string>
#include <vector>

#include "../src/order.h"
#include "../src/line.h"
#include "../src/view.h"
#include "client.h"
#include "engine.h"
#include "reader.h"

namespace bl {

class Writer {
public:
    Writer(const Engine& e, Reader& r, Client& c) : e_(e), r_(r), client_(c) {}

    // Returns how many units the engine took it for; `codes` gets one result per unit (see above).
    int send(View& v, const Order& drawn, std::vector<int>* codes = nullptr);

    // Our mods bits (shift 1, ctrl 2, alt 4, meta 8, right 16) as the engine's command option bits.
    static int engine_options(int mods);

    int sent() const { return sent_; }
    int refused() const { return refused_; }
    int snapped() const { return snapped_; }   // extractor builds placed on a spot (snap_extractor)
    int spot_taken() const { return spot_taken_; }   // extractors not sent: the spot nearest the drawn place was taken or queued
    static constexpr int BLOCKED = -100, ITEM_GONE = -101, NOT_ITS_QUEUE = -102, NO_SUCH_MODE = -103,
                         NO_SUCH_COMMAND = -104, NO_SITE = -105, NOBODY_THERE = -107, UNIT_GONE = -106, OUT_OF_REACH = -108, SPOT_TAKEN = -109;

    // Whether the game refuses `def` from a builder of type `builder_def` on our team (team rules params).
    bool blocked(int builder_def, int def) const;
    // a state order (fire, move, repeat, fly/land): the unit has that button now and the value is one of its
    // options (Unit_getSupportedCommands; 12-21 night: fly/land to a ground unit, or a third value, does not exist)
    bool mode_ok(int unit, int cmd, float value) const;
    // the unit has this command now (12-22: a solar panel told to move or reclaim said "taken" and did nothing)
    bool has_command(int unit, int cmd) const;
    bool in_reach(int unit, int target) const;      // a nano turret and something it was told to help, repair or reclaim

private:
    const Engine& e_;
    Reader& r_;
    Client& client_;
    int sent_ = 0, refused_ = 0, snapped_ = 0, spot_taken_ = 0;
    // A remove's param: the tag of the item at o.item_place in unit u's queue if it is still o.item, else a code.
    int remove_tag(int u, const Order& o, float& tag) const;
    // where a unit's queue ends (a formation given with shift is laid out from there, as BAR's widget does)
    XZ final_pos(int u) const;
    // An extractor build placed as a player's click is (BAR's cmd_extractor_snap + api_resource_spot_builder): the
    // nearest metal spot it may go on, at the spot's place or the extractor it upgrades. False: no spot (a metal map,
    // or none free), the place is left as drawn. `queued`: extractor places already in the builders' queues (shift).
    // The place is the one nearest the click that covers all the spot's metal (spot_rows), as the finder's are: players
    // mostly build at a spot's near edge, up to 64 elmos off (12-22: the centre was sent whatever the model drew).
    struct Queued { float x, z; int def, facing; };
    struct Row { float z, left, right; };
    // api_resource_spot_finder's strips: per 16-elmo row of the spot's joined metal squares, its first and last
    const std::vector<Row>& spot_rows(const View& v, int64_t spot) const;
    mutable std::vector<short> metal_;
    mutable std::vector<std::vector<Row>> rows_;
    bool snap_extractor(const View& v, int def, int facing, bool shift, const std::vector<Queued>& queued, float& x,
                        float& z, bool& passed) const;
    // the build orders in these units' queues (the widget scans 100 per unit)
    // and the ones sent in the last 45 frames that the engine has not put there yet (12-22: early in a game an
    // order takes up to a second; the next extractor was then put on the same spot, which cancels it)
    std::vector<Queued> queued_builds(const View& v, const std::vector<int>& units) const;
};

}  // namespace bl
