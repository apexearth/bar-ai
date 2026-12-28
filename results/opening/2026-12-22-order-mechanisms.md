# What stands between a player's hand and the unit (2026-12-22)

Read only; nothing in the project, the BAR install or the engine was changed. Game code: BAR.sdd byar test-32305 (paths under
`luaui/widgets` = W, `luarules/gadgets` = G). Engine: bar-ai/vendor/engine plus the public 2026.09.03 files (order code the same
where it matters). Scripts and raw output: this folder (`demo.py` = demo reader and sender tag, `t2`..`t14`).

**Samples.** Isidis: 43 of the narrow list's 1v1s (every 6th), 86 sides, minutes 0-10. Large: 5 games of 8+ players, 82 sides (asked: about 10).
Smaller samples are named. "Label" below = a row kept by `tidy_removes`, `generated`, `fly_orders` and `unseen_states`
(my copy, `demo.keep_mask`; `surrenders` and `front_orders` not applied). V = verified in code or measured, I = inferred.

**How the sender is known.** The demo holds each order's packet: 11 = given to the selection (hand, or a widget's `GiveOrder`), 14 / 15 =
a widget's per-unit orders (also drawn lines), none = the game or engine itself. Matching rows to packets by unit, command, options and
frame: every matched row has offset 0. So sender can be added to the views from the demos, **without a new recording**.

Labels other than moves and patrols, per side in 10 minutes: selection 219, widgets per unit 112 (many are players' split builds), game 36.

## Table 1. Mechanisms

| # | mechanism (source) | what it does | (a) our labels and history | (b) our seat | evidence |
|---|---|---|---|---|---|
| 1 | Builder priority: W/unit_builder_priority, G/unit_builder_priority | client sets labs and nanos to LOW; low ones stop building while the side stalls, others get the resources first | not recorded (gadget eats 34571) | **missing**: labs and nanos stay HIGH, compete with commander and constructors | V: demos of 33 games: labs 299 low / 6 high; nanos 477 / 0; constructors 107 low / 917 high; commander only by hand. 97% of 86 sides |
| 2 | Right click on what a builder is already building: W/cmd_no_duplicate_orders | keeps the job, re-sends every other queue item with shift, which **cancels** each | **wrong**: read as shift builds on things already queued | same result cannot be asked for as one choice | V: 76 runs, 418 items, 33 of 66 sides. In 68 of 76 runs all items were queued before and none after |
| 3 | Single-unit drawn path: W/cmd_customformations2:505-590 | dragging the right button with one unit gives a move, then shift moves every 50+ elmos | **wrong**: each waypoint a decision; several in a frame merge into one "line" of one unit | cannot draw; a merged one is played as one place (I) | V: 57.6 continuation decisions a side (10% of decisions in min 0-5); 20.0 merged gestures a side holding 62 waypoints. Rows have 6 params (x,y,z + a second point at y=0) |
| 4 | Stop production: G/cmd_factory_stop_production | 13923 becomes one right-click dequeue per type (ctrl / shift) and two WAITs | **wrong**: dequeues and WAITs are labels; 13923 is "other" | not given | V: 129 uses (27% of sides), 255 dequeue rows, 258 WAIT rows = 87% of all lab WAIT labels |
| 5 | Resurrected unit: G/unit_resurrected | gives WAIT {0} and fire / move states | **wrong**: labels | engine does it for us too | V: 328 of 385 army WAIT labels; 176 army fire states (45) |
| 6 | Dying unit: G/unit_death_animations:50 | STOP {0} as it dies | **wrong**: a STOP label | same for us | V: 179 rows, 2.1 a side, nearly all constructors |
| 7 | On / off by unit scripts: engine UnitScript.cpp:1554, Unit.cpp:1648 | solars open and close, stun | **wrong**: 'other' labels | same for us | V: 583 rows, all without a packet; no on/off by hand reached 0.03 a side |
| 8 | Area attack: engine SelectAttackNet (SelectedUnitsAI.cpp:104) | 4 or 6 params: one attack per enemy in it, per unit, sorted, shift | partly: long runs of single shift attacks | **missing**: AI orders skip this code | V: 1,242 rows from 72 gestures by hand |
| 9 | Saved default states: W/unit_stateprefs | sends the player's preferred states 2 to 15 frames after finish | **partly wrong**: `generated` drops frames 0-1 only | partly (hold position helper) | V: 497 labels, 5.8 a side: 276 army move state, 94 fire state, 70 air state |
| 10 | Idle builders repair and walk home: W/unit_auto_repair_idle_builders | REPAIR + MOVE home, internal bit set, each 30 frames | **wrong**: 254 repairs + 231 moves as labels; 41% of mobile builders' repairs | missing | V: 5.6 a side. Recorder drops the internal bit; the demo has it |
| 11 | Nano turns to a new nano: W/cmd_nanoturrets_assist_priority | INSERT repair at the front of nearby nanos | **wrong**: label "repair" | missing (record lists it) | V: 91 in labels, 1.1 a side |
| 12 | Nano range filter: W/cmd_nanoturrets_assist_range | re-sends a hand order per nano in reach | right | writer should check reach | V: 205 lua nano repairs carry the right-click bit, so they are hand orders passed on (I). Another ~285 have no option and no source I could name: probably 11 again, for older turrets |
| 13 | Queue clean-up: W/cmd_guard_remove, unit_immobile_builder | REMOVE of guard, repair, move when shift is used | **wrong**: kept, `tidy_removes` looks at builds only; `client.h` header says they are left out | done by client.h | V: 197 removes in labels, 2.3 a side, nearly all from widgets: move 61, guard 61, repair 30, fight 18 |
| 14 | Idle guard: W/unit_idle_guard | guard a factory just helped build | in labels | not done | V: 79 labels; 51 of the 847 commander guards |
| 15 | Stall assist for dgun: W/unit_dgun_stall_assist | WAIT to labs, constructors, nanos while dgun is chosen and energy is short | wrong: 'wait' | missing | V: 117 lua WAITs on builders and labs, 1.4 a side (I: this widget) |
| 16 | Start queue: W/gui_pregame_build | whole opening with shift as the game starts | right | done by the model | V: 423 rows in the first 90 frames |
| 17 | Put first / between: W/cmd_commandinsert | space = place 0; space + shift = place by least detour | place 0 right; later place read as 0 | place 0 only | V: by hand 11.4 a side at place 0, 0.58 further back |
| 18 | Snap, area extractor, blueprint, split: api_resource_spot_builder, api_build_orders, W/cmd_area_mex, cmd_blueprint | become plain builds; those who cannot build guard one who can | right | snap done in the writer | V code; no separate count |
| 19 | Smart and filtered areas: W/unit_smart_area_reclaim, cmd_area_commands_filter, cmd_exclude_walls | a circle on a wreck becomes a list of single targets | partly: each target its own decision | missing | V: Isidis 11 lists of 5+ in one frame; large games 103 lists holding 91% of single-reclaim rows |
| 20 | Labs: engine FactoryCAI; W/gui_gridmenu | shift x5, ctrl x20, right = remove; menu may repeat an order in a frame | mods right; **repeats merged into one**, count lost | right | V: 62 of 2,739 distinct lab orders (2.3%) |
| 21 | Group moves with ctrl / alt: engine GiveCommandNet | keep shape and speed, or box | ctrl: no line label | missing | V: rare: ctrl 24, alt 8 by hand in 86 sides. Not worth work now |
| 22 | Orders to a unit that cannot carry them | engine drops them after recording | label kept | writer refuses | V: 74 build rows (35 nano, 29 army, 10 buildings) |
| 23 | Factory guard: G/unit_factory_guard | new constructor guards its lab | dropped, right | done (13921) | V: 98% of sides send 13921 {1} |
| 24 | Set target gadgets: G/unit_target_on_the_move | eats 34922-34925 | **not recorded** | missing | table 2 |
| 25 | Build blocker: G/cmd_build_bugger_off | moves units off a site, removes the move | internal moves; a few removes kept | same for us | V code; no instance isolated |
| 26 | Extractor deny: G/cmd_mex_denier | tests against the *issuing player's* allies | n/a | test uses the host's team | V code; no instance (I: matters only when an opponent hosts) |
| 27 | Assist limits: G/game_disable_assist_ally | refuses help to allies' sites, roam for builders | refused ones not recorded | same | V code |
| 28 | Duplicate build and overlap rules: engine CommandAI / BuilderCAI | shift on a queued site cancels it; partial overlap dropped | recorded as given | same; writer checks ground | V code |
| 29 | Give and share: G/unit_cancel_orders_on_share | STOP, dequeues, on/off on given units | labels of the new owner (I) | same | no instance looked for; 1v1 has none |
| 30 | Auto cloak, bombers hold, fighters fly, hold fire fix: W/unit_auto_cloak, unit_bombers_default_hold_fire, unit_set_fighters_fly, cmd_holdfire_fix | states on finish | mostly dropped; cloak 'other' 16 | not done | V: 16 cloak rows |
| 31 | One player's own widget | STOP to idle units every 60 frames | wrong | n/a | V: 379 of 387 lua STOP labels are one side of 86 |

## Table 2. What a player can order and the model cannot

"By hand" = selection packets per side, minutes 0-10: Isidis (86 sides) / large (82 sides). "New recording" = is one needed.

| order | id, params, options | by hand | in recordings | labels and network | writer |
|---|---|---|---|---|---|
| Set target on a unit | 34923 {uid}; 34922 same, not ground | 3.8 + 0.3 / 1.3 + 0.1 (70% of Isidis sides); reaches 15.4 + 1.8 units | **no**; the demo has it: no new recording | new kind using the unit pointer | send 34923 {uid} per unit |
| Set target, circle | 34923 {x,y,z,r} | 1.3 / 0.4 | no; demo has it | place + radius | send as is; the gadget expands it |
| Cancel target | 34924 | 0.01 | no; demo has it | skip | |
| Area resurrect (also reclaims) | 125 {x,y,z,r} | 3.2 / 0.4 | yes, as 'other' | new kind; place + radius | {x,y,z,r} per unit |
| Resurrect one wreck | 125 {maxUnits+fid} | 0.6 / 0.5 | yes | same kind, wreck pointer | |
| Area reclaim | 90 {x,y,z,r}; ctrl / alt / meta change what is taken | 1.8 / 4.7 | yes | today first point only, played as one target: place + radius | {x,y,z,r}, with the shift bit |
| Single reclaim lists | 90 {id}, then shift | 91% of single rows in large games | yes | collapse a list into one circle | as area reclaim |
| Area attack | 20 {x,y,z,r} | 0.8 / 1.1 | as expanded single attacks; demo has the circle | place + radius | **must expand itself**: engine does it only for players |
| Attack ground | 20 {x,y,z} | 0.06 / 0.22 | yes | place without a target | 3 params |
| Area repair | 40 {x,y,z,r} | 0.3 / 1.3 | yes | place + radius | {x,y,z,r} |
| Put at a later place | 1 {n, cmd, opts, ...} alt | 0.6 / under 0.03 | yes (n = param 0) | a place number, or least detour | pass n |
| Stop production | 13923 | 1.5 / 0.45 (27% of sides) | yes | lab kind, no parts | 13923 to the lab |
| Drawn path | 10, then 10 + shift | 57.6 waypoints a side | yes | one choice with its end and middle, or drop the joins | several shift moves |
| Dgun | 105 {x,y,z} or {uid} | 0.4 / 0.6 | yes, 'other' | new kind | 105 |
| Self-destruct | 65 | 0.35 / 0.16 | yes, 'other' | later | |
| Builder priority by hand | 34571 {0 or 1} | 0.9 / 0.4 | no; demo has it | default first (table 1, 1) | |
| Wait | 5; variants 155-158 | 0.2 / 0.2 (variants under 0.1) | yes | clean the labels (4, 5, 15) before trusting this kind | |
| Unit quotas | 23000 | 0.2 / 0.04 | no; the numbers go by Lua message, not looked at | skip | |
| Load / unload | 75, 76 / 80, 81 | 0.04 + 0.04 / 0.3 + 0.3 | yes, 'other' | team games | |
| Cloak | 37382 {0/1} | 0.01 / 0.28 | no; demo has it | later | |
| Plant's air land / fly | 34569 | 0.02 / 0.06 | no | skip | |
| Capture 130, restore 110, trajectory 120, stockpile 100, on/off 85 | | 0 to 0.05 | yes | skip for now | |

Lua-sent set targets (18.6 a side) come from 13% of sides: automatic targeting, not a common habit.

## What in our record needs correcting
- "Set target ... needed by a new recording": the demos already on disk hold every one; merge them into the views. The count of 122 in
  12 demos saw hand orders only.
- "On/off" listed among what players do and play does not give: in the first 10 minutes it is the game.
- Click speed (median gap 7, 40% under 6 frames) includes drawn paths. Mine: 7 and 36.8% with them, 9 and 31.8% without.
- "Shift onto one's own queued extractor: players 4.7%": mechanism 2 makes such rows; the share due to it was not computed.
- `client.h`'s header: guard and fight removes are not left out of training (13).
- "The idle builders' own repairs are in the labels, so the model learns them": it learns a timer as a choice. Better out of the labels
  and done by client.h.

## Not covered
- Large games: 5, not about 10. Minutes after 10: not measured.
- No test in a game of what priority is worth; how often our seat stalls was not measured.
- Not read closely: transport, tractor, quota, manual launch, no-rush, quick start, stockpile limit, alt set target; engine repeat queues.
- Widget names in 12, 15 and part of 9 are matched by signature, not proven: a demo tells that a widget sent it, not which.
- Whether players' own settings differ by game version was not looked at.
