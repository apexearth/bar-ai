<!-- meta {"date": "2026-12-03", "topic": "armynet", "title": "Order flip-flops: the commit option bundled, split, confirmed; the one-owner air gate", "games": 102, "W": 28, "L": 49, "w": 0, "l": 0, "verdict": "Not shipped; no variant played level on stock; fix moves to the model. Every hold, and the order filter (e), cuts 1-s flips 3-10x; no variant played level on stock Comet (e timer only 1-4-9 over 14 games, trade20 worse in 10 of 14). Held units in contact lost 35% of their orders (about 5.5 s waits). The air gate works. The commit flags stay out of every launch file; the helper code stays, off."} -->
# Order flip-flops: the commit option bundled, split, confirmed; the one-owner air gate

- **Date:** 2026-12-03 (the night after his game ended)
- **Purpose:** the release blocker. The army model's orders flip within seconds (his three patterns: a far order then
  a stay order, an arc then a single spot, a bomber attack then a move home). Measure the source in a traced game, fix
  it with one commitment mechanism in the helper (off by default, byte-identical when off), and ship it only if flips
  drop and play is not worse. Also prove the one-owner gate: the rules script orders no aircraft the model holds.
- **Model:** 1.6M (`release-pkg/armynet/s2-30k`) on both seats of every head-to-head, same flags (`--forces --learned
  --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent`), the native helper as each seat's own server
  (`tools/armynet/native_serve.py`, external mode).
- **Reader memory setting:** fix ON, `BARAI_ABSENT=1`, both seats.
- **Code:** repo `ea68e613` plus uncommitted work: `cpp/armynet/{server.cpp,server.h,helper.cpp,parity.cpp,build.cmd}`
  (the commit flags), the DLL's held gate (`InitScript.cpp` HeldDropUnit, `CircuitAI.cpp` UnitMoveFailed) and the
  trace's unit position (`CircuitUnit.cpp` `at=`), `ai/v0.5.24` and `ai/Unstable` air parts (`Air::Held`,
  `Air::Commanded`, 34 call sites in 11 files). DLLs: f3cc4554 (gate; smoke and air proof), 3887c477 (gate + `at=`;
  every head-to-head). Helpers: `native/armynet.exe` 8599ddb8 (bundled `--commit`; cells 1-2), `native-split` 21b68f88
  (split flags; screens, confirmations, stock cells), 604d9c6e (adds `--commit-filter`; e cells, rc3).
- **Lanes:** armynet, gym3, hist, blitz2, all DLL 3887c477. **Script (corrected 12-03 11:50):** the engine AI folders
  held `ai/v0.5.24`, but the lanes load the game-side copy in BAR.sdd `LuaRules/Configs/Apex<lane>/lane-<lane>/`, which
  held 11-28/29 scripts (no `Air::Held`/`Commanded`, none of the review's script fixes); both seats ran it. The air
  proof's held-gate result is the DLL's; the script-side gate was not in these games.
- **Games:** Comet Catcher Remake 1.8, 1v1, both +50, Armada, 40-min cap, trace on (`apex_order_trace=1`). Battle
  Blitz = the lobby's tweaks; stock = plain Comet. Speed 4 (cells 1-2) or 3 (all later); the gap check (frame minus
  last applied orders on the DLL's armynet line) was at most 20 frames in every game at speed 3, none set aside.
- **Reads:** `tools/armynet/commit_cell.py <set>` (h2h_report with arms named, trace flips, aircraft return/aborted),
  `trace_flips.py`, `order_depth.py`, `idle_after.py`, `click_shape.py`, `air_trace.py`, `runtime/armynet/screen_report.sh`,
  loss turns `tools/armynet/loss_turn.py runtime/armynet/mvr-<set>.log runtime/armynet/mvr-<set>swap.log --md`.
- **Results are counted from the variant's seat;** the other seat is the same model with the option off.

## The source (traced 8-seat fixture, 4v4 Carrot, 39 min, option off)

Seat t0: 4,265 model orders; replaced within 1 s 23.9%, within 3 s 31.6%. The replacing order's source within 1 s:
force-idle 601, the act draw 376, cluster-fight 38, rally-join 5. Force-idle loops: a still force at its target is
forced to act, its units have not started moving by the next decision, so it is forced again (1,130 replacements at
the very next decision, 540 to a point within 256 of the last). His patterns: far then stay 138 of 1,948 far orders
(by force-idle 123); arc then spot 138 unit orders in 55 clicks (act draw 94); reversed marches 275 of 1,760 (15.6%).
69% of the engine's own command changes on model-ordered units match no model order; fight and patrol orders pick
their own targets, so this is not counted as an outside source.

## The one-owner air gate (4v4 Carrot, 30 min, model on and off)

| | model on, 1.6M all seats | fixture before the gate |
|---|---|---|
| rules-script orders that reached held aircraft, per seat | 0 on all 8 | 114-763 |
| gate refusals (all unit types) | held.patrol 5,052, held.move 889 | - |

Model off: no unit on a player task in 232 census lines, 0 refusals; `Commanded()` returns the engine list
unchanged when nothing is held, so the air code path is the old one. No script errors in either game. The bombers'
attack-then-home moves come from the model's own orders on every seat (t3: 201 of 202), not the script.

## Head-to-heads

| set | option on the variant's seat | map | games | W-L-D | trade at 20 | their half 5-15 / 15-25 | order depth 15-25 (past middle) | 1-s flips | reversed marches |
|---|---|---|---|---|---|---|---|---|---|
| cell 1 | bundled `--commit 10` | Blitz | 8 | 0-7-1 | 0.70 vs 1.93 | 0.07 / 0.09 vs 0.26 / 0.41 | 0.33 (23%) vs 0.65 (76%) | 2.2% vs 21.8% | 6.3% vs 6.5% |
| cell 2 | bundled `--commit 10` | stock | 8 | 1-1-6 | 0.73 vs 0.78 | 0.14 / 0.08 vs 0.18 / 0.18 | 0.08 (10%) vs 0.48 (45%) | 1.1% vs 28.5% | 14.4% vs 15.0% |
| screen d | `--commit 10 --commit-arrive` | Blitz | 4 | 1-2-1 | 0.98 vs 1.54 | 0.16 / 0.27 vs 0.16 / 0.16 | 0.65 (66%) vs 0.42 (40%) | 5.8% vs 15.9% | 7.5% vs 4.2% |
| screen c | `--shape-keep` | Blitz | 4 | 3-1-0 | 2.34 vs 0.79 | 0.31 / 0.11 vs 0.14 / 0.33 | 0.72 (85%) vs 0.76 (77%) | 8.4% vs 17.2% | 2.3% vs 3.8% |
| screen b | `--idle-fix` | Blitz | 4 | 1-3-0 | 0.60 vs 2.59 | 0.12 / 0.14 vs 0.22 / 0.39 | 0.43 (46%) vs 0.66 (82%) | 13.5% vs 17.8% | 2.8% vs 4.9% |
| screen a | `--commit 10` | Blitz | 4 | 3-1-0 | 0.99 vs 1.55 | 0.15 / 0.33 vs 0.17 / 0.13 | 0.69 (73%) vs 0.40 (34%) | 4.2% vs 16.0% | 7.9% vs 3.7% |
| confirm c | `--shape-keep` | Blitz | 8 | 2-6-0 | 1.07 vs 1.93 | 0.14 / 0.20 vs 0.19 / 0.31 | 0.57 (59%) vs 0.67 (70%) | 7.1% vs 14.0% | 2.8% vs 5.7% |
| confirm a+c | `--commit 10 --shape-keep` | Blitz | 8 | 4-3-1 | 1.37 vs 1.34 | 0.16 / 0.26 vs 0.19 / 0.31 | 0.53 (54%) vs 0.45 (46%) | 2.2% vs 16.2% | 6.4% vs 3.8% |
| confirm d+c | `--commit 10 --commit-arrive --shape-keep` | Blitz | 8 | 4-3-1 | 1.45 vs 1.24 | 0.21 / 0.32 vs 0.14 / 0.12 | 0.44 (44%) vs 0.55 (58%) | 3.3% vs 18.3% | 6.4% vs 7.5% |
| stock a+c | `--commit 10 --shape-keep` | stock | 8 | 2-5-1 | 0.71 vs 1.00 | 0.06 / 0.10 vs 0.20 / 0.27 | 0.14 (19%) vs 0.53 (59%) | 2.4% vs 19.4% | 11.6% vs 11.0% |
| stock d+c | `--commit 10 --commit-arrive --shape-keep` | stock | 8 | 1-5-2 | 0.67 vs 0.85 | 0.11 / 0.06 vs 0.21 / 0.30 | 0.12 (7%) vs 0.57 (69%) | 1.8% vs 20.3% | 12.6% vs 12.6% |

Trade = mobile metal killed / lost; "their half" = share of army units in the enemy's half; order depth = the median
point of model orders on our start (0) to their start (1). The bundled option = hold + the force-idle change + shape
memory together.

**By seat and seed.** Blitz on this setup leans to t1: in confirm c, t1 won 6 of 8 whichever arm held it; c lost all 4
from t0 and went 2-2 from t1. confirm a+c: t0 2-1-1, t1 2-2. confirm d+c: t0 2-2, t1 2-1-1. stock a+c: t0 2-1-1,
t1 0-4. stock d+c: t0 1-2-1, t1 0-3-1. Four-game screens with two games per seat cannot carry a decision here.

**Aircraft (stock games).** Moves home within 5 s of an attack, return vs aborted run (unit short of its attack
point): cell 2 bundled 142 / 156 (52% aborted) vs off 515 / 741 (59%); stock a+c 66 / 168 (72%) vs 231 / 167 (42%);
stock d+c 66 / 274 (81%) vs 106 / 460 (81%). The hold does not cut the aborted share; with a+c it rose.

## When each loss turned (variant's seat)

From `loss_turn.py`: the minute the variant's side fell behind for good on army, income and buildings killed.

- confirm c (Blitz): losses at 11-29 min; army behind from minute 2-20; two losses never ahead on anything.
- confirm a+c (Blitz): losses at 9, 15, 31 min; army behind from 6, 10, 14.
- confirm d+c (Blitz): losses at 26, 32, 34 min; army behind from 4, 16, 20.
- stock a+c: losses at 20-36 min; army behind from 4-20, one loss behind on income only.
- stock d+c: losses at 25-39 min; army behind from 4-30; two never ahead on income.

Full tables: `runtime/armynet/loss-turns-commit.md`.

## The pin

The first cells' army was not idle. After a hold ended, the next order came in median 2.3 s, and 87% of units had
reached their order point by then (`idle_after.py`, cell 1). It was sent to points near home. Click shape on the stock
cells (`click_shape.py`; a click = model orders in one frame to points within 600, the trace has no force id):

| 5-15 min | d+c | a+c | off |
|---|---|---|---|
| mean click size | 1.6 | 1.3 | 2.5-2.6 |
| forward / level / back | 24 / 70 / 6% | 25 / 69 / 6% | 51-55 / 31-38 / 11-14% |

At 15-25 min the variant's forward share is 19-24% against off's 51-53%, level 71-76%. So clicks shrink early and the
model chooses to stay level; it does not pull back. No single part pins on Blitz (a, c, d reach as far as off by 15-25
min); b alone loses the trade 4 of 4; every hold pins on stock.

## Open-loop replays (bundled option, superseded)

600 recorded early states and the late fixture states, seeds 1-3. 1-s flips: early 13-17% off against 0.4-1.5% on.
Late states 29% off against 3-6% on. Cap 30 bought nothing over cap 10. Reversed marches cannot be measured in a replay,
because the units never move.

## Reading

Every hold cuts flips 5-10x, as designed, and none passes the rule that play is not worse. On stock Comet both
confirmed holds pin the army level with home and lose; Blitz hid it. Shape memory alone did not hold up past its
screen (2-6). The force-idle change alone is harmful: force-idle's re-click is part of how this model presses a
fight. The aborted bomber runs are the model's own and are not reduced by any hold.

## Decisions (12-03)

- rc3 is built from `ai/v0.5.24` with no commit flags in the launch file: stripped DLL 73e3cfc7, helpers 604d9c6e
  (Windows) and 29dfddde (Linux); with every flag off they match serve exactly on the 600 states (G2 and S2; Linux in its
  container).
- Variant e is being tested: `--commit-filter`. Held units stay force members and the model decides as with the
  option off; only the engine order to a held unit is dropped unless a breaker fires. It runs on stock Comet first,
  with the arrival end and on the timer only. If it passes, its flags go into the launch file as rc4.
- If e pins too, the cause is the units' steadier movement itself, and the fix moves into training.

## Variant e: the order filter (12-03 morning)

`--commit-filter`: held units stay force members and the model decides as with the option off; only the engine
order to a held unit is dropped unless a breaker fires (a hit, the attack target gone, a NEW enemy in its own
range). Two arms beside each other: e with the arrival end (`--commit 10 --commit-filter --commit-arrive`, set
`confea`) and e on the timer only (`--commit 10 --commit-filter`, set `confet`). Speed 3, 4 engines, every game's
order gap at most 20 frames. Helpers 604d9c6e (stock 1-4), native-split2 (same decisions plus in-contact counters;
stock 5-7 and Blitz). Results from the variant's seat.

| Set | Map | Games | W-L-D | trade20 (var / off; var better) | their half 15-25 | depth 15-25 past middle | flips 1 s / 3 s (var vs off) |
|---|---|---|---|---|---|---|---|
| confea stock 1-4 | Comet | 8 | 2-4-2 | 0.74 / 0.87; 2 of 8 | 0.09 / 0.25 | 29% / 56% | 9.1/14.0 vs 22.1/31.1% |
| confet stock 1-4 | Comet | 8 | 1-3-4 | 0.81 / 0.93; 3 of 8 | 0.18 / 0.19 | 49% / 51% | 6.0/11.3 vs 24.5/33.5% |
| confet stock 5-7 | Comet | 6 | 0-1-5 | 0.74 / 0.93; 1 of 6 | 0.12 / 0.16 | 35% / 39% | 6.0/11.1 vs 26.9/36.5% |
| confet Blitz 1-4 | Blitz | 8 | 3-4-1 | 1.01 / 1.95; 2 of 8 | 0.26 / 0.34 | 50% / 81% | 5.1/8.6 vs 16.8/24.2% |

- The arrival end brings the late pin back (their half 0.09 vs 0.25); the timer alone does not, and still loses
  fights. Pooled stock for the timer arm: 1-4-9 over 14 games, trade20 better in 4 of 14.
- Reversed marches: confea 10.5 vs 9.8%, confet stock 12.5 vs 11.1% and 8.7 vs 13.9%, Blitz 7.7 vs 4.5%.
- Aborted bomber share (stock): confea 40 vs 57%, confet 49 vs 57% and 36 vs 61%.
- Why fights are worse (Blitz, 8 games, the helper's in-contact counters): units with an enemy in their own range
  had 4,996 orders sent and 2,678 dropped by the hold (35%); 1,228 waits from the first dropped order to the next
  one sent, mean 4.2-7.4 s a game. The breaker passes only a NEW foe or a hit, so a unit ordered in a fight sits on
  its order.
- Stopped at 09:05 by decision, not finished: stock seeds 8 (both seatings) and the any-foe breaker's Blitz
  companion (`confew`, a unit with any enemy in range is never held; first two games). Those four games are in
  `matches/aborted-0905/`, not counted.

## Verdict (12-03, 09:05)

Not shipped; no variant played level on stock; the fix moves to the model. A hold refuses an order because one was
given in the last seconds, behind the model's back. The commit flags stay out of every launch file; the helper code
stays in, off, until it is kept or deleted. No more variants. The next step is the model itself: it sees its
standing orders and learns to keep them.
