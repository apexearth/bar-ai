<!-- meta {"date": "2026-12-03", "topic": "armynet", "title": "Air strikes on their army cells (apex_air_army_cells) against economy cells only", "games": 16, "W": 4, "L": 6, "w": 0, "l": 0, "verdict": "Cells side, counted from the seat with apex_air_army_cells=1. First version (army cells priced against economy cells at all times), T1-only 4v4: 0W 2L 2D, both losses turned after the first wings went to their army at 4.6-13 min. ecoReach version (army cells only when no economy cell is reachable): T1-only 4v4 2W 0L 2D on 1-4 bomber army strikes a game (variance, not shown to be the cells); Comet 1v1 2W 4L 2D, fewer economy strikes in 5 of 8 and a longer idle stretch in 5 of 7. Not shown not-worse where air is small; recommended off for v0.5.24, code kept behind the option."} -->
# Air strikes on their army cells against economy cells only

- **Date:** 2026-12-03, 11:52-14:08.
- **Purpose:** Fable's 12-03 change for his go on v0.5.24: a wing that cannot reach their economy strikes their front
  line (`nnair.as` `NaArmyCands` behind `apex_air_army_cells`, `TUNE_AIR_ARMY_CELLS`; team value `strike_army`; the
  DLL's `CBombTask::FindTarget` takes mobile targets inside a focused army cell). The instrument behind it: in the
  air ownership 4v4s, gunship wings priced every economy cell at killF 0 and waited all game.
- **Arms:** one side `--ai-option apex_air_army_cells=1` (every seat), the other `=0`, read per seat by
  `GetOwnTunable` (`apex: tunable-opt` lines confirm). Every seat rules-air (`armynet_air_rules` default 1), army
  model on (`armynet=1`, helper launched by the DLL, 1.6M, `release-pkg-rc5b`).
- **Code:** repo `ea68e613` plus the uncommitted v0.5.24 work. DLL f198ca88 (rules-air default, BombTask army cell).
  Script `ai/v0.5.24` in the engine AI folder and in BAR.sdd `LuaRules/Configs/Apex<lane>/lane-<lane>/` (trap S66,
  checked by diff before each launch). The strike line carries `cell=army|eco` (added 12-03, log only).
  - **First version:** `NaArmyCands` inside `NaCands`, priced against economy cells at all times.
  - **ecoReach version (13:00):** army cells priced only when no economy cell is reachable (`killF > 0` at some
    economy cell, or one with cell + path + fighter AA = 0), and one replaces the best cell only on a higher net.
- **Games:** Carrot Mountains v2.0 4v4, T1-only (`unit_restrictions_notech2=1`), +50, Armada, 40-min cap, speed 2,
  seeds 1-2 both seatings, order trace on. Comet Catcher Remake 1.8 1v1, +50, Armada, 40-min cap, seeds 1-4 both
  seatings (ecoReach version only; the first version's 1v1s were stopped at minute 17-20 and are not counted).
- **Reads:** `tools/armynet/armycells_read.py` (strikes by cell kind, the contract's `air idle late` per seat),
  `tools/armynet/air_arm_read.py` (aircraft built, lost, enemy metal killed by aircraft), `tools/armynet/side_curve.py`
  (metal built and buildings lost every 5 minutes, minute of each army-cell bomber strike), final `nnair-stat`
  armyBest / armyGo per seat (bombers and gunships).

## Results (from the cells side)

| set | game | result | built cells / off | aircraft kills cells / off | bomber strikes army / eco (off eco) |
|---|---|---|---|---|---|
| first, 4v4 | s1 | cap | 428k / 348k | 74k / 47k | 8 / 23 (34) |
| first, 4v4 | s1 swap | cap | 558k / 273k | 86k / 29k | 3 / 52 (23) |
| first, 4v4 | s2 | L 39.7 | 250k / 583k | 15k / 95k | 7 / 16 (58) |
| first, 4v4 | s2 swap | L 29.9 | 138k / 384k | 7k / 84k | 5 / 18 (47) |
| ecoReach, 4v4 | s1 | cap | 582k / 370k | 94k / 7k | 1 / 41 (26) |
| ecoReach, 4v4 | s1 swap | cap | 514k / 463k | 61k / 56k | 4 / 30 (30) |
| ecoReach, 4v4 | s2 | W 32.2 | 445k / 170k | 61k / 15k | 1 / 51 (16) |
| ecoReach, 4v4 | s2 swap | W 27.4 | 323k / 122k | 81k / 11k | 1 / 35 (15) |
| ecoReach, 1v1 | s1 | W 25.9 | | 9.5k / 2.6k | 0 / 15 (4) |
| ecoReach, 1v1 | s1 swap | cap | | 28.3k / 8.0k | 5 / 24 (20) |
| ecoReach, 1v1 | s2 | W 39.3 | | 25.2k / 20.8k | 5 / 20 (27) |
| ecoReach, 1v1 | s2 swap | cap | | 7.1k / 17.5k | 1 / 10 (20) |
| ecoReach, 1v1 | s3 | L 38.6 | | 21.7k / 35.8k | 5 / 18 (23) |
| ecoReach, 1v1 | s3 swap | L 40.0 | | 14.3k / 51.0k | 2 / 10 (28) |
| ecoReach, 1v1 | s4 | L 32.1 | | 22.6k / 10.2k | 3 / 18 (18) |
| ecoReach, 1v1 | s4 swap | L 29.0 | | 4.8k / 18.7k | 0 / 10 (18) |

- **First version:** the first cells-side bomber strikes went to their army at 4.6-13 min with economy cells open
  (e.g. 4.6 min: bombers=2, enemyAA=0, prize=130). Both seed-2 losses turned right after (built at 15 min 109k / 134k
  and 113k / 164k).
- **ecoReach version, bombers:** armyBest stayed 0 on every cells seat until its first army choice. First bomber army
  strikes still came early from one- and two-bomber wings: 4v4 4.2 and 4.6 min, 1v1 8.6 and 10.6 min, enemyAA 0-698.
  A small wing finishes no economy cell, and one tower puts AA on each, so ecoReach is false before their AA stands.
  Five late bomber army strikes launched at a negative net (the policy chose GO over the rule's WAIT): 4v4 s1 swap
  -2,425 to -3,496 at 26-39 min, s2 -643.
- **ecoReach version, gunships:** army GOs are frequent: final armyGo per cells seat 0-10 in the 4v4s, and 4-26 in the
  1v1s (armyBest 10-35).
- **Idle stretch after minute 15:**
  - 4v4: mixed per seat.
  - 1v1, cells / off: 1.6 / 3.8, 6.1 / 7.9, 5.4 / 2.5, 5.1 / 2.0, 5.1 / 2.0, 4.1 / 1.7, 4.7 / 1.5 (longer on the cells
    side in 5 of 7).
- **ecoReach version, 1v1 economy strikes:** fewer on the cells side in 5 of 8.

## Verdict

The first version's draw sent the opening wings at their army and lost both seed-2 games. The ecoReach version led
every 4v4, but on one to four bomber army strikes a game, so that lead is 4v4 variance until shown otherwise. In 1v1,
where air is small, it went 2-4-2: it sent fewer economy strikes and its quietest stretch grew. Not shown to be
not-worse. Recommended to Fable: `TUNE_AIR_ARMY_CELLS = 0` for v0.5.24, the code kept behind the option. The
reachability test should be priced against the wing the demand will buy, not the wing standing now.
