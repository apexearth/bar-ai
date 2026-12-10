<!-- meta {"date": "2026-12-03", "topic": "armynet", "title": "Raider focus fix (Pawns, Grunts, Instigators to the model) against rc4's rule", "games": 16, "W": 6, "L": 5, "w": 0, "l": 0, "verdict": "Not shipped in v0.5.24 (Fable 12-03). Blitz 5-2-1, stock 1-3-4 with less ground taken; Pawns trade 0.93 under the model against 1.65 under the rules' raids. The fix stays in the DLL behind armynet_scout_attr=0 (default 1 = rc4) and goes in with the model work where the model learns to raid."} -->
# Raider focus fix (Pawns, Grunts, Instigators to the model) against rc4's rule

- **Date:** 2026-12-03, 09:06-09:59.
- **Purpose:** rc4's gate failed on a seat whose Pawns sat outside the model. The cause: `behaviour.json` gives armpw,
  corak and corgator the scout attribute, the bridge's focus test excluded `IsRoleScout()`, so the bridge never held
  them while the helper ordered them (training's gadget excludes only an explicit keep list). The other direction too:
  the launch file's `--keep` names nine types the bridge holds and the helper never orders (armsh, corsh, armpt, corpt,
  legsnapper, legnavyaaship, legnavyscout, legscout, legwhisper: hovercraft, patrol boats, Legion lights). The fix
  makes one rule on the DLL side (main role scout, not the attribute) and passes the kept types to the helper in the
  static file's K line. Measured here before it could ship.
- **Arms:** the candidate seat plays the fix (`armynet_scout_attr` unset at the time = main-role rule, K line); the other
  seat `armynet_scout_attr=1` (rc4's rule, no K line, helper keeps the launch file's names). Commit off both seats.
- **Model:** 1.6M (`release-pkg/armynet/s2-30k`), helper `native-rc5` a4ec0162 on both seats, flags `--threads 1
  --forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent --keep <rc4's list>`, external
  mode. Reader memory fix ON (`BARAI_ABSENT=1`).
- **Code:** repo `ea68e613` plus the uncommitted DLL work (`ArmyNetBridge.inc` focus rule, K line, `refused=`;
  `CircuitAI.cpp/.h` option), helper K-line parse (`cpp/armynet/state.cpp`, `server.cpp`). DLL f6d95395 on lanes
  **Script (corrected 12-03 11:50):** the lanes loaded the game-side script from BAR.sdd `LuaRules/Configs/Apex<lane>/
  lane-<lane>/` (that copy wins over the engine AI folder), which held 11-28/29 scripts, not `ai/v0.5.24`: both seats
  ran the pre-review script. The comparison is relative and stands on that script.
  armynet, gym3, hist, blitz2 with the `ai/v0.5.24` script and config.
- **Games:** Comet Catcher Remake 1.8, 1v1, both +50, Armada both seats (so only Pawns of the three types), 40-min cap,
  speed 3, trace on. Seeds 1-4 both seatings; stock = plain Comet, Blitz = the lobby's tweaks. Gap check at most 20
  frames in every game.
- **Reads:** `runtime/armynet/screen_report.sh focus-16M-{stock,blitz}`, `tools/armynet/raider_owner.py`,
  `tools/armynet/loss_turn.py ... --md`, the last `refused=` per seat.

## Results (from the fix seat)

| set | W-L-D | trade20 fix / old | fix ahead | their half 5-15 fix / old | ahead |
|---|---|---|---|---|---|
| Battle Blitz | 5-2-1 | 2.33 / 1.09 | 5/8 | 0.34 / 0.14 | 6/8 |
| stock Comet | 1-3-4 | 0.78 / 0.80 | 4/8 | 0.11 / 0.22 | 2/8 |

Stock their half 15-25: 0.13 / 0.20 (fix ahead in 2 of 7). The fix seat's commander died in all three stock losses.
Flips per arm the same (stock 1 s 26.0 / 26.7%, marches reversed 14.7 / 14.8%; Blitz 18.3 / 17.8%, 4.0 / 4.5%).

Pawns by owner (built, died, kill metal per metal built, median life of the dead):

| set | fix | old (rules raid with them) |
|---|---|---|
| stock | 309, 316, 0.93, 79 s | 217, 209, 1.65, 124 s |
| Blitz | 69, 68, 1.00, 88 s | 51, 50, 3.05, 100 s |

What goes quiet with the fix: the rules side's raid tasks and its stock DEFEND/GUARD/attack pools lose their Pawns
(escorts never used them: none counted as escort-worthy; scouting is done by fleas, 887 built against 288 Pawns).

Orders naming units the bridge does not hold (last `refused=` over refused + applied, per seat): old seats 3.9-41.8%,
median about 17% (the mismatch, confirmed in play); fix seats 1.6-6.7%, three games over 5% (5.0, 6.3, 6.7), the
remainder not yet explained (deaths and retreat releases between the helper's read and its answer are candidates).

Loss turns, stock (fix seat's games; army behind for good / income behind / buildings killed behind, minutes):

| seed | result | min | army | income | buildings |
|---|---|---|---|---|---|
| 1 | L | 29 | 6 | 4 (never ahead) | 20 |
| 1 swap | W | 35 | - | - | - |
| 2 | L | 11 | 6 | 2 (never ahead) | - |
| 2 swap | L | 33 | 10 | 4 | 4 (never ahead) |
| 3, 3 swap, 4, 4 swap | cap | 40 | -, 32, -, 28 | -, 32, -, 24 | -, 36, -, 8 |

Blitz losses: seed 2 swap (13 min; army 4, income 6, buildings 8), seed 4 (18 min; army 4, income 8, buildings 4,
never ahead).

## Verdict

Not shipped in v0.5.24 (Fable, 12-03): correct wiring that plays worse on stock is not a release change. v0.5.24 keeps
rc4's holding rule and rc4's helper behaviour exactly (the `--keep` list as it was). The fix stays built behind its
option, now inverted: `armynet_scout_attr` defaults to 1 (rc4); `=0` is the fix. It goes in with the model work where
the model learns to raid. `refused=` stays on the status line; `seat_check.py` reports it and no longer fails on it.
