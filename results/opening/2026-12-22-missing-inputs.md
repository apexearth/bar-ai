# What a player sees and the network does not (2026-12-22, code on disk as of 18:36)

V = verified in code or measured. I = inferred. Paths are in bar-learned unless said. Line numbers are left out where a file is
being edited; the function is named instead. Rec = in the recordings on disk; Live = the AI interface gives it.

Method for "gain": isidis7 snapshot 0013993 with its frozen code, held-out Isidis 1v1s, minutes 0-10. The fact is put beside each option
and a weight fitted on top of the network's own log-chance, 5 folds by game. Gain = held-out nats per order; negative = no use.
It only finds simple (additive) effects, on ONE map, on the OLD input. It says nothing about team games or maps it has not learned.

## A. Missing, ranked by probable cost

1. **Far part of big maps does not exist for the network.** CAP["cell"] = 400, nearest the own start kept (examples.CAP, keep_dearest with no cost;
   native/src/tokens.h:21). 48% of 60 sampled team games (12% of 90 from all) have more than 400 cells: Supreme Isthmus 576, Pinch Point 640, most 784.
   In the 18 of 40 sampled team games over the cap, 65 to 73% of enemy start places are in a dropped cell (83 to 94 of 128 pairs a game).
   Players' place orders in dropped cells: 1.8% in minutes 0-10, 4.0 to 4.3% after (590,256 orders); moves 4.3%, fights 1.2%, builds 0.5%.
   Those have no place label and in play can never be given: the AI cannot send anything there. V.
   Fix: cap 1,024 in both (InCell's grid is 64 x 64, enough). Rec yes, Live yes.
2. **Allied units' orders are in training, never in play.** examples.unit_cols gives allied units their current order and its target; Reader::unit_rows reads
   it for own units only, and the engine refuses other teams (AICallback.cpp:383, GetMyTeamUnit). Allied movers with an order in training: 62% of 155,445
   (8 team games); in play all look orderless. Worth to players: which open spot an extractor goes to, 9 team games, 511 orders:
   +0.015 +- 0.006 nats over distances; open spots an ally is walking to: chosen 3 of 152. Later items in allied queues: +0.004 +- 0.004, nothing.
   Fix now: zero both columns for allies in examples.py. Real fix (players can see it: gui_commands_fx, gui_show_orders): our own seats share it inside the DLL;
   for human allies I found no way through the interface. native_live_check compares these columns, so a team-game run of it would show this.
3. **Enemy commanders left.** The top bar shows it whenever there are more than two teams (gui_top_bar.lua:2757; game_com_counter.lua sets
   team rule enemyComCount). The scene has only the number of enemy teams at the start (glob n_enemy, constant). 25 team games: commanders alive a side
   8.0 at the start, 5.4 at minute 10, 4.2 at 20, 3.8 at 30 (middle 80%: 1 to 6). It decides when to go for the end. V; effect on choices not tested.
   Fix: one more scene number. Rec yes (count from unit rows). Live yes: Team_getRulesParamFloat(own team, "enemyComCount").
4. **Buildings are looked at every 10 s.**
   a. Own finished building shown as unfinished for 5.0 s on average (4,310 on Isidis, 4.9 s for 23,499 in team games). At 47% of 600 order moments on Isidis (32% of
      960 in team games) at least one own building is done but shown as going up; a factory at 1.2%.
      Fix: a unit row at each F line; Live the same in Reader (frame the build ends). Rec yes.
   b. "Health lost" never works for finished buildings: it needs a row 150 to 210 frames back, theirs are 300 apart. 20 of 204,153 rows are
      non-zero, while 1,156 lost over 2% between rows (team: 51 of 1.9 M, 5,906). Rec yes: X lines (damage every 10 frames) are recorded and
      game_view drops them. Live yes. But no gain found: see C.
   c. Enemy buildings are noticed only on a 10 s tick. Buildings within 85% of a unit's sight (flat distance, hills ignored): 57 of 712 (8%) never recorded as seen, the rest
      a median 5 s late (team 30 of 276, 4 s). A scout's quick pass is what is lost. Rec no: needs a new recording (sight of buildings every 10 frames).
      Live could do it at once, but must match training.
5. **Geothermal vents.** Known gap (docs/unit-stats.md:57), still open. Features without metal or energy are dropped; every such map feature in 27 recordings is a
   vent. 5 of 6 sampled team games have them; 98 of 64,139 builds need one and all 98 stand on one. The network is offered the building and cannot see where it can go.
   Fix: keep features with metal + energy = 0 born at frame 0, with a flag. Rec yes, already in the views. Live yes: FeatureDef_isGeoThermal.
6. **What a metal spot is worth.** The spot token has a place and a climb only. From the map files: spots differ (5th or 95th percentile 30% off the median) on
   maps holding 663 of 1,561 games, among them Supreme Isthmus (6 spots at 1.87x), All That Glitters, Feast of Hades, Eternal Consequences.
   Not on Isidis (all equal), so no test there can show it. Rec no, but computable from the map file for all but maps that set metal by script.
   Live yes: rule mex_metal<i>, beside mex_x that Reader::read_map reads. Add it to the recorder's S line.
7. **A builder that shares its queue disappears.** New code in example(): a planned building several builders have is one token, with the first builder's place and the
   first builder's queue length. The others' queue is nowhere. Of 2,079 team-game builders with buildings queued 221 have some hidden and 194 their whole
   queue (9%); Isidis 83 and 25 of 2,114. Fix: queue length and where the queue ends on the unit's own token (see B1). Rec yes, Live yes.
8. **Enemy start area.** Players see the enemy's start box (map_startbox.lua:1534). docs/opening-model.md says the model sees where enemies start; it does not (glob has the own start
   only). On one map it is learned by heart; on many it must be guessed from map size. Rec: from the replay's start script. Live: Game_getSetupScript. Untested.
9. **Allies' metal and energy** (player list, eco bars). Rec yes (econ has every team). Live yes: Game_getTeamResource*. Untested; matters for sharing, which is not learned yet.
10. **Later games, needs a new recording:** missiles in stock (Unit_getStockpile), stunned units (Unit_isParalyzed), wind now (Map_getCurWind),
    allies' map marks (Map_getPoints; the replay files hold them). None tested. Reload, experience, nuke impact circles: small, I.
11. **Radar dots are exact in training.** The recorder writes true places, the player and the live AI get them with the radar's error
    (AICallback.cpp:628 GetErrorPos). Training sees slightly more than allowed. Size not measured. Fix: add that error to radar-only rows in training.

## B. In the input, not at the step that needs it

1. **Place: where the unit's queue ends.** Builds: +0.032 +- 0.009 nats (area step 1.279), the largest single gain; distance to the unit +0.017 +- 0.006. The area step compares
   a cell with the choice so far by a product of two vectors, never a distance. Fix: in InCell, each cell's offset to the drawn unit and to its queue's end.
2. **Target: distance from the unit.** +0.039 +- 0.016 (262 orders, step 1.480). Same fix on tgt.
3. **Which unit.** Builds +0.044 +- 0.011 for six facts together (852 orders, step 0.711): given the last order (still selected) +0.019, nearest enemy +0.016, queue length +0.013.
   Other orders: a builder with nothing queued +0.017 +- 0.008. Fix: those numbers on each own unit's token.
4. **Area reclaim.** InCell pools units, history and queue but not features; `rad` sees the cell's centre row, not what lies in the circle nor the exact place. Players' 349 circles:
   the chosen area holds more metal than 96% of areas within 2,000 elmos. Whether the shared slots carry it cannot be tested with isidis7 (it has no circles). Fix: "feature" in InCell.kinds,
   metal per cell on the cell token.
5. Still open from the bug hunt, not new: facing does not see the place (heads: face(c)); who joins does not see the target.

## C. Tested and found not to matter (or not shown)

- What to build: how many of each option he has, has going up, has queued, ordered last, can afford: none helps (851 orders, all together -0.009 +- 0.005).
- Building being hit (5 s) and buildings lost: act -0.001, unit -0.004, place -0.002 for moves, -0.006 for builds (141 to 990 moments). So 4b is a real fault with no measured cost.
- Extractor spot lost before: +0.013 +- 0.017 (62 orders), not shown. Players rebuild on it within 60 s in 365 of 1,430 cases; nearest never-held spot 127 of 929.
- Slope, height and water of the 64-elmo squares: +0.006 +- 0.004, not shown. On maps not learned by heart it may differ.
- How long since each area was seen, as place for moves: -0.001 +- 0.003 (285 orders). Not shown; scouts not looked at apart.
- Nearest enemy to each area; reclaim metal in it for all orders: none.
- Build options (49 at most, cap 96), spots (160 at most, cap 1,000; InCell 384): no cut.
- Economy: store, storage, pull, income, use of both, each second: complete for the own side. Build progress: there. Climb and facing: there, both sides.
- History: 24 gestures span a median 15 to 32 s (10th percentile 7 to 10 s), 17 to 27% builds. Short in a fight, but the queues hold the plan. Cost not tested.

## D. Not covered
- No network test on team games or on maps outside training; every gain above is Isidis.
- Retreat, attack and defend were tested only through the kinds of order and targets (85 attacks: too few to say). 2,048-row caps not tested in the largest games.
- Not looked at: with, gap, dir, sn and state steps; self-destruct, transports, cloak; control groups.
- 1 to 3, 5, 6 and 8 are shown to be missing; how much play improves is a judgement, not a measurement.

## Scripts (this folder)
t1 caps; t2 dropped cells; t3 vents by name; t4 building looks, vents; t5 hidden queues, allied orders, history; t6 spot metal; t7 rebuilt buildings; t8 claims, reclaim circles; t9 claims with
distances; t10 and t11 commanders (t10 counts deaths and overstates; use t11); p1 and p2 network test; p3 and p4 hurt and lost buildings.
