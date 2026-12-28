# Why the AI stopped building extractors (12-21 afternoon)

Seen in the snapshot games: extractors are ordered, a few started, almost none finished; one factory held 526
constructors in its queue.

## Measured (tools: scratchpad mex_fate.py, mex_where.py, queue_trace.py, right_click.py, qlen.py)

| model | game | extractor orders in 10 min | extractors finished |
|---|---|---|---|
| players (one Comet Catcher game) | | 129 | ~27 (median over 150 games: 27) |
| v2 (overnight, no group head, full attention) | 20261221-113503 / 113633 | 116 / 126 | 21+11 / 20+10 |
| v4 (opening, map-context layout) | 124422 | 22 | 2 / 4 |
| v5 (whole games, map-context layout) | 142312 / 145719 | 1 / 33 | 1 / 0, 2 |

Orders mostly land within 32 elmos of a metal spot, on free spots: placement is not the problem; the newer models
order extractors a quarter as often and their builders' queues fill with queued moves, radar, winds and towers.

Three faults found, none a rule to add:

1. **Right-click on a lab was lost.** 20% of players' factory build orders carry the right-click bit, which
   takes units out of the queue (10.8% one, 4.5% five, 2.1% twenty, 2.7% a hundred). The mode part kept only
   shift/ctrl/alt (MODE_BITS 1|2|4), so every "take 100 out" was learned as "add 100": the 526-constructor queue.
   Fixed: MODE_BITS 1|2|4|8|16 (32 modes) in the model, C++ draws over the head's real width, history tokens
   carry the right-click bit, removes go to the engine by tag with shift only.
2. **The model could not see a queue's length**, only its first 8 items. A player sees the count on the button.
   Fixed: queue tokens carry slog(length)/5 (Python and C++; parity PASS on 480 whole-game cases).
3. **The map-context layout** (12-21 morning, for speed): map squares and metal spots were read by units but never
   updated, so "where" could not learn which spots are taken or near. The cell part's loss rose from 0.7 (v2) to
   1.9-2.1 in every context run and never came back. I switched to it without comparing it to v2 first. Back to
   full attention (every token updated).

Also: on whole games v5 chose what to build worse in the first 10 minutes than v4 (what loss 0.69 vs 0.50, same
held-out openings): the opening was being diluted. Checks now report the first 10 minutes apart.

## Run v6 (first start about 15:00; restarted twice for the fixes below)

From v5's weights, full attention, whole games, the three fixes; mode head new. Snapshot games are 20 minutes
now, checked against players at 5, 10, 15 and 20 minutes (tools/player_ref.py, 150 games; 152 player sides
reach minute 20).

Reviews (agents): two crash bugs fixed before the run (C++ read 32 mode values from 8-mode models; old checkpoints
no longer loaded in Python). An audit of every kind of player order against the encoding is running.

## Order audit (agent, 150 whole games, 17.8M order rows; tables in G:/bar-ai-archive/audits/2026-12-21-order-audit.md)

Fixed before v6 (restarted about 15:35):
- **Rows the player never chose** (examples.generated, with the tidy removes in examples.not_chosen; 30.6% of
  whole-game rows on 40 games): the factory's orders handed to a unit the frame it finishes, orders to a unit
  still being built, a widget's fight+meta on immobile builders, inserts the game or a widget makes. Dropped from
  labels and history on both sides (C++ check PASS, 480 whole-game cases).
- **The AI's own history held only orders to builders** (a leftover of the opening views); it now records every
  order it sends, as the whole-game views do.
- Views default to the whole-game views.

Open, in order:
1. **Gestures.** A formation move is about 10 rows (each unit its own point); 42% of rows are formation moves,
   3.9% line or grid builds. The AI gives one order per decision every 10 frames, so a 20-unit move takes 7 s
   and a wind line one building per decision. The example should be the gesture.
2. **Token caps.** Team games: the ordered unit is outside the 256 own tokens in about 27% of decisions; the 96
   feature tokens miss 57% of wreck-reclaim targets. Pooled area tokens instead of nearest-to-start.
3. **Ground and area orders** (attack ground 0.48%, area reclaim/resurrect/repair/attack 0.46%): the radius is
   dropped and the AI can only target a unit.
4. **Inserts** (0.66%) decoded as builds at the map corner; **commands the AI cannot send** ("other", 1.5%:
   idle mode, resurrect, on/off, stockpile, d-gun, cloak...).
5. **The recorder should write each order's sender** (player, synced, Lua), so generated rows are dropped by
   source; needs a new recording format and every game recorded again.

## For v7 (built 12-21 16:00, not yet trained)

- **Gestures** (docs/gestures.md): one decision = one gesture; line parts gap/dir/sn; history one token per
  gesture. C++ = Python on 480 token cases and 60 decision cases (51 lines).
- **Which units are seen** (scratchpad cap_rule.py, 16 games): own and ally tokens keep units that move or build
  first, then nearest the start. Ordered units outside the tokens: duels 7.6% -> 0.0%, team games 2.1% -> 0.0%
  (99.3-99.9% of ordered units move or build).
- **Which features are seen** (feat_rule.py, 254 reclaim targets): wrecks before map features. Target kept: duels
  64% -> 76%, team games 56% -> 69%. Still 15-23% of targets are wrecks further than 500 from any friendly unit
  (not candidates at all).

## v6 stopped, v7 started (16:15)

- v6 (right-click, queue length, full attention, generated rows dropped), one check: 30 min held-out 16.71, first
  10 minutes 15.92. Its snapshot game was not played: the AI had moved on to the gesture inputs, which v6 never saw.
- v7 = v6's 30-minute weights + gestures, the token caps above and the review fixes (docs/gestures.md); new parts
  dir, gap, sn, span_g, span_n. Snapshot games 20 minutes, rotated over the four 1v1 maps.

## v7 snapshot 1 game (20261221-164932, Comet Catcher, 16:49)

- Team 1's commander was killed at 2:13 by its own light laser tower: at 1:22 the model ordered that tower (shift)
  to attack its own commander, and a solar collector the same at 1:21. The tower finished at about 1:33 and fired
  until he died; his death explosion took the lab, three solars and two towers, and ended the game.
- Recorder note: X lines' attacker is -1 for every hit (the widget is not told who fired); only the K line names the
  killer. I first read the -1 as damage from the map, which it is not.
- Players (30 games, 13,861 attack-a-unit order rows): 5 on their own units (0.04%), none by a tower. The model's
  target part is the least trained (loss about 2.9 at 30 minutes of v7). Fix by training; the game reports will count
  orders aimed at our own units.
- What team 1 saw at the order (examples at f2470): 6 own units (the commander's token marked own), no enemy in view
  or remembered. The model drew "attack" with nothing to attack, so its only possible targets were its own units.
- **Fix (17:05): the targets an order may take come from players' orders** (examples.TGT_TOKENS; scratchpad
  tgt_kinds.py, 20 whole games, 3,629 target labels): attack enemies 98.5% + remembered enemies 1.5%, never own
  units; repair own 93% ally 7%; guard own 98% ally 2%; reclaim features 58% own 39% enemy 3%. The target part is
  masked to those token kinds (opening_net tgt_ok, in the exported graph); with none in view the order has no target
  and is not sent. Labels outside the table are dropped. C++ = Python on 120 cases from v7's first snapshot. The
  running v7 trainer keeps its old code; its exported snapshots (and so the test games) get the table.
- Game reports now count attacks on own units and units killed by our own side (player_ref COUNTS).

## The real reason for the missing extractors (17:30-17:55)

- Game 20261221-171938 (Isidis Crack, snapshot 13400): the AI sent 113 extractor orders, the engine said yes to all,
  and 21 reached the units. BAR's gadget "Deny Invalid Mex Orders" (luarules/gadgets/cmd_mex_denier.lua) drops, with
  no event, an extractor build whose extractor would not cover the whole metal spot, or that is on a spot with an
  allied extractor. Players never meet it: their interface (cmd_extractor_snap.lua + api_resource_spot_builder.lua)
  moves a click near a spot to the nearest spot the extractor may go on. Our model draws the place on a 16-elmo grid,
  so most draws were refused. That is why every test game had so few extractors.
- Checked first: the live inputs equal the recording's (native_live_check, team 1: units, queues, options, spots,
  features); on players' held-out games the snapshot's build choice matches players (commander, first 3 minutes:
  extractors 20-24% vs 26%, armed buildings 5-11% vs 5%). In its own game it wanted towers (37%): with its extractor
  orders gone, it was in a situation players are not in.
- Fix: the writer places an extractor build as the snap does (Writer::snap_extractor): nearest spot that is free or
  holds an extractor it upgrades; with shift, not one already queued; at the spot's place (or the extractor it
  upgrades). The infolog's release line counts "extractors snapped".
- Note: the views' Isidis Crack games from 2026.07.04 have extractors 64 elmos off the spot centres (that version had
  no denier and big patches held several); the spot list itself is BAR's.

## Before and after the snap: snapshot 19882 on Feast of Hades

| game | extractors finished (blue, red) | other |
|---|---|---|
| 20261221-174811, no snap (the watcher's) | few; red's commander walked into blue's half, a light laser tower (range 430 vs his 300) shot him from 10:38, he got moves and far-off builds and no attack order, fired back only at 10:53, died 10:55 | |
| 20261221-175439, snap (first version) | **33, 36** | 250 extractor builds snapped; blue made 36 bots and fought; red's commander died 16:52 to bots and a tower |

- An agent review of the snap found: enemy extractors taken for upgrades, front-of-queue extractor builds not
  snapped, the spot centre off the build grid, a click on a queued building (a cancel) snapped into a new one, and an
  old queue blocking spots for an order without shift. All fixed in the writer (built 18:05, in the next games). Left:
  the finder's exact building places nearest the click (the spot's metal rows); the centre is sent.
- 20261221-182427 (Canis River, snapshot 25900, reviewed snap): extractor orders now reach the game (32 sent, 35
  recorded rows: one per builder). The model ordered few on this map: blue 6 (2 finished), red 29 (6 finished). Blue
  made 43 units and killed 34 of red's for none lost. The low count here is the model's choice, not the game's.
- Same game, flags: both sides far under players by 20 min (orders red 731 vs p5 3,155; mobile units 43 and 8 vs p5
  90; buildings finished 33 and 37 vs p5 102). On players' Canis River games the snapshot's commander builds match
  theirs (extractors 14-17% vs 14%), and in its own game it drew what it predicts (21% vs 24%): no new defect, a small
  economy that stays small. It acted at 12% and 24% of steps; act is learned from random moments only (the label is
  whether a player ordered in the next 10 frames), so that rate follows the situation.
- Watcher restarted 18:45 so its reports count attacks on own units and own-side kills.

## A depth-charge launcher on dry land (20261221-182427, Canis River)

- Red started a coastal depth-charge launcher at 16:59, at (3696, 6800), ground 85, 2,065 elmos from the nearest
  water. Players (735 whole games sampled, 120 with torpedo/depth-charge launchers, 4,416 build orders on water
  maps): median 25 elmos from water, 95% within 200, none past 1,000. The lesson is in the data.
- The model cannot see it: the recorder's weaponStats counts every weapon that is not anti-air as ground damage, so
  the launcher reads as a 240-metal tower with range 600 and 150 damage a second against land units. An input gap,
  not a training gap. An audit of every property the stats hide is running (18:55).

## 19:40 check-in: v7 snapshot 35322 on Isidis Crack (20261221-192302), and playable snapshots

- Held-out loss 25.40 at 180 min (best 24.85 at 150): no progress 1 of 3, step size x0.125.
- The game, 20 minutes, ok: blue 26 extractors, 101 mobile units, 28 kills; red 20 extractors, 19 units, 65 kills.
  The most extractors and the most fighting of any snapshot game so far. Flags: red had no lab by 5 minutes and
  ordered far less than players (1,301 vs p5 3,155); blue left 16 buildings to decay (players p95 11); both sides
  build-heavy (33%, 45% of orders vs p95 20%).
- One side strong and one weak, seen again; across the 7 counted games the strong side is blue in some, red in
  others, so not a side or start bug.
- From now: tools/snap_deploy.py makes every snapshot a version he can pick (BARLearned v7-<step>, newest 12);
  opening_net train --save 10 adds a plain save every 10 minutes from v8 on.

## Stats v5 checks (19:50)

- Input parity (native_parity --redo, 8 games, 480 moments, full and grown views): 0 differ, worst 6e-08. PASS.
- Decision parity on v7 snapshot 31569 widened to v5 inputs (v8-init): torch vs ONNX worst logit 1.2e-3; C++ vs
  Python 60 cases, 0 differ.
- Old views filled from the version tables: 95% of unit types, 92% of types players ordered (42 sampled games). The
  rest were Legion units the tables lacked; `unit_stats.py coverage` adds them (13 of 21 versions done, 8 cut short
  when his game started, retrying). Two radar towers differ in sight between view and table (760/740 vs 800).
- Still to do: a live game with v5 to compare the game's own stats with the C++ ones (native_live_check).

## His watch game 20261222-034040 (Red Comet, BARLearned 0.1 = v7 snapshot 35322): red's exploiter given to blue

Recorded with replay_orders (G:/bar-ai-archive/watch-reads/20261222-034040).
- 1:08 (f4170): red's constructor 586 shift-queues armed extractors (corexp) on spot after spot, 3952,2608 first,
  then ~20 more across the map, some at the far corners, within 16 seconds. The spot was empty then.
- ~3:20: blue's commander builds a plain extractor there (ordered at f911, finished by f6300).
- 5:20 (f9603): red's constructor reaches the spot and starts its queued exploiter over blue's finished extractor.
  The engine allows it (a finished extractor opens its footprint for upgrades); BAR's Mex Upgrade Reclaimer gives the
  new frame at once to the owner of the extractor beneath, blue. Red kept building it to the end.
- 6:00 on: blue's new exploiter kills red's constructors (10802, 11017, 12107), two of red's towers, and red's
  commander at f16645.
- A player's click never does this: BAR's spot builder only offers an upgrade on an allied extractor, and our writer
  copies that for what is in sight when the order is given. A queued order is not checked again when the builder
  arrives; a player would cancel it on seeing the enemy extractor. The model removes queued work far less than
  players (share of remove orders 0-0.5% by 5 minutes, players p5 1.8%).

## His watch game 20261222-035409 (35 minutes): rocket bots on hold fire walk into a commander and a turret

- The AI gave 206 fire-state orders in the game; the value is the model's own draw (0 hold, 1 return, 2 at will),
  passed through unchanged.
- Players (200 sampled games): fire-state orders are 0.3% of orders, 61% of them hold fire, in every game. By type:
  raiders (corgator 1,071, corak 535, corraid), fighters (armfig, corveng, armhawk), light turrets, commanders;
  4,614 of them within a second of the unit's first order (likely interface defaults set per type), 540 set back
  to fire later. A unit on hold fire still obeys an explicit attack order.
- Input gap: no unit's fire or move state is in the recording (U line) or the live view, so the model cannot know
  its units are on hold fire. To add: each own and allied unit's fire and move state, from the last state order
  given (or its factory's, or the type's default), the same in the recorder data and the live AI.
- Also seen: a T2 lab only at ~35 minutes on one side; resurrection bots idle beside a field of reclaim.
