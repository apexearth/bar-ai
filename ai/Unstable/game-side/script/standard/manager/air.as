#include "../../define.as"
#include "../../unit.as"
#include "../../task.as"

// namespace Air, split across air/. THE ORDER BELOW IS LOAD-BEARING -- see
// builder.as for why.
#include "air/life.as"      // how long our units of a def live, from our losses (apex_unit_life)
#include "air/state.as"     // the assassination plan and everything it counts
#include "air/election.as"  // resolve the faction's air defs, elect the air player
#include "air/wing.as"      // wing strength, whether we are armed and massed
#include "air/wave.as"      // the roster one strike owns, and what stays home
#include "air/cover.as"     // fighters that fly with a look, a post or a strike

#include "air/update.as"    // holding units back, releasing them, re-arming
#include "air/flight.as"    // the massed scout flight into enemy territory
#include "air/share.as"     // pool held bombers on the ally holding the most
#include "air/station.as"     // spread the wing, spend obsolete fighters
#include "air/atomic.as"      // the atomic bomber: a strike by itself
#include "air/volley.as"      // apex-patch (local) 185: a fifth of the advanced bombers are atomic; they stage and open an attack together
#include "air/raidfly.as"     // apex-patch (local) 187: a big raid launches, flies together and presses the attack
#include "air/spare.as"       // apex-patch (local) 188: fighters with no enemy air to fight fly with the raids
#include "air/heavywing.as"   // apex-patch (local) 199: Tyrannus and Dragons fly as one wing: at the front, defending, raiding
#include "air/nnair.as"       // the strike as a priced WAIT/GO decision (bombers, gunships)
#include "air/teamair.as"     // the team air plan: priced, gathered at one rally, launched together
#include "air/every.as"       // apex_air_every: every seat's plant priced, the wing flies what it has, fighters answer their air
