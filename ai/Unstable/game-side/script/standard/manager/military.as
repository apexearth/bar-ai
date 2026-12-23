#include "../../define.as"
#include "../../unit.as"

// namespace Military, split across military/. THE ORDER BELOW IS LOAD-BEARING
// -- see builder.as for why.
#include "military/state.as"        // posture flags and the constants behind them
#include "military/stockarmy.as"    // apex_stock_army: our army layers stand down, stock BARb fights
#include "military/roles.as"        // rush/eco roles, quotas, metal slinging
#include "military/deathledger.as"  // where our metal dies, fed back into caution
#include "military/massing.as"      // how much army to hold back and mass
#include "military/basedefence.as"  // approach threat, porcupines, line jammers
#include "military/danger.as"       // their army against how soon it reaches our base
#include "military/foemem.as"       // their army remembered out of sight, by unit
#include "military/armyest.as"      // one army count for both sides (ours + allies, their believed)
#include "military/stance.as"       // the enemy's stance; budget answer + scout demand
#include "military/looks.as"        // wanted looks: what a decision would pay to see, and the scouts sent for it
#include "military/jamsight.as"     // apex_jam_sight: the force we suspect where radar goes dark, and what seeing it is worth
#include "military/posture.as"      // raid caution, team push, corridors
#include "military/superguard.as"   // T3 heavies hold the defence line
#include "military/unblock.as"      // units walled in by our own buildings
#include "military/exitclear.as"    // apex-patch (local) 194: our building in a factory's exit is cleared by a hand held on it
#include "military/unstick.as"      // units with an order that do not move: nudge, pen test, priced self-d
#include "military/joinfight.as"    // march to a fight already on only if we arrive in time
#include "military/bombs.as"       // rolling bombs: never squadded, never massed
#include "military/joinwin.as"     // a squad takes members while it forms, none once it launches
#include "military/hooks.as"        // AiMakeTask, task/unit hooks, save/load
#include "military/fightcensus.as"  // live fighter pools by fight type, once a game-minute
#include "military/guardposts.as"   // idle home units posted where building cover is missing
#include "military/raid.as"        // ask for a raid and pull the units to make one
#include "military/gantguard.as"  // apex-patch (local) 142: the host's army stands at its rising gantry
#include "military/raidsquad.as"  // apex-patch (local) 171: new units answer a raid, counted across the team
#include "military/holdpush.as"  // apex-patch (local) 172: the army holds at the turrets or pushes together
#include "military/frontalarm.as"  // apex-patch (local) 191: an enemy army at the front ends the push and calls the army back
#include "military/fronts.as"  // apex-patch (local) 204: local breakthroughs, one decision per front beside the team's
#include "military/breakthrough.as"  // apex-patch (local) 184: the T3 heavies walk into their base during a push
#include "military/fleet.as"  // apex-patch (local) 189: each bot's fleet fights with its allies in the same sea
#include "military/fleetbomb.as"  // apex-patch (local) 189: a won sea shells the land
#include "military/fleetrez.as"  // apex-patch (local) 189: resurrection subs work for the fleet
#include "military/nnraid.as"      // the raid priced and decided: GO at the best target or WAIT
#include "military/flankguard.as"  // groups stand at the economy's untowered approaches
#include "military/withdraw.as"   // pull a losing squad back under our guns
#include "military/comfight.as"   // one fight estimate per group: engage what it beats, else fall back and pool
#include "military/army/assess.as"  // apex_squads: the one assessment, on comfight's calibrated paper
#include "military/army/squad.as"   // a squad's state machine and the one order path to an owned unit
#include "military/army/army.as"    // owns the ground army, hands squads their intent
#include "military/gather.as"     // raid packs launch whole from the gathered raiders and keep their members
#include "military/territory.as"    // what we hold, where the border and front are
#include "military/defenceline.as"  // the front gun and AiMakeDefence
#include "military/airthreat.as"    // enemy air scaling and heavy AA caps
#include "military/intel.as"        // what we believe the enemy has, on a clock
#include "military/gift.as"          // back players ship ground army to the front
#include "military/safetynet.as"     // instrument: the net over our ground, its open bearings and breaches
