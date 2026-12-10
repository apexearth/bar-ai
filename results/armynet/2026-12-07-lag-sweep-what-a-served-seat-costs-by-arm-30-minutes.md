<!-- meta {"date": "2026-12-07", "topic": "armynet", "title": "Lag sweep: what a served seat costs, by arm, 30 minutes", "games": 13, "W": 0, "L": 1, "w": 2, "l": 10, "inc20": 0.82, "verdict": "Both costs are real and both grow with army size. (1) Model processes: gpu8 78 -> 445 CPU s per sim minute (7.4 cores late on 8), cpu8 91 -> 357, one8 flat ~106 but saturated (.23 -> .85 s a decision, a seat answered every 2.55 states); 4/8 replay loops slow a top-speed engine 40-50%. (2) Bridge, no model at all: stub8 worst per-AI frame 1.118 ms vs base .486, C++ part ~1.3 ms a frame early and ~3.3 late for 8 seats on the sim thread. Headless sim speed held 1.00 in every speed-1 arm, so acceptance needs a watched game with FPS. Arm B FAILED: state_capture --orders kept few answers (rep8 t0 replayed 206 lines all game, 157 for units not in that game), so B tested nothing beyond A'. Caveat: stub/rep armies are held, so their late rows (1,230 a seat at 28 min vs ~370 under gpu4) overstate the bridge's late cost; an unheld stub8 rerun sizes it."} -->
# Lag sweep: what a served seat costs, by arm, 30 minutes

- **Date:** 2026-12-07
- **Topic:** armynet
- **Purpose:** Fable L5/L7: split his online lag into engine-side bridge cost and model-process cost. Thirteen 30-minute 4v4 Comet games (Armada mirror, +50, seed 1, lane rsoff = ea68e61340+31b6b3804dd9 with the v0.5.24 DLL cb4ffed266, as he hosts it): base/basemax (rules army, speed 1 / top speed), stub4/stub8 (served seats answered empty, no model), rep4/rep8 (recorded answers replayed), gpu4/gpu8/cpu4/cpu8 (separate serves), one8 (serve_multi), e4/e8 (top-speed engine beside 4/8 late-state replay loops). Tables: runtime/armynet/arms/lagsweep_read.md; tools/armynet/lag_sweep.py --read; matches/lagsweep-<arm>-frametime.out.
- **Result:** 13 games: won 0, lost 1, timeouts ahead 2, behind 10; income at 20 min x0.82 ours/theirs
- **Verdict:** Both costs are real and both grow with army size. (1) Model processes: gpu8 78 -> 445 CPU s per sim minute (7.4 cores late on 8), cpu8 91 -> 357, one8 flat ~106 but saturated (.23 -> .85 s a decision, a seat answered every 2.55 states); 4/8 replay loops slow a top-speed engine 40-50%. (2) Bridge, no model at all: stub8 worst per-AI frame 1.118 ms vs base .486, C++ part ~1.3 ms a frame early and ~3.3 late for 8 seats on the sim thread. Headless sim speed held 1.00 in every speed-1 arm, so acceptance needs a watched game with FPS. Arm B FAILED: state_capture --orders kept few answers (rep8 t0 replayed 206 lines all game, 157 for units not in that game), so B tested nothing beyond A'. Caveat: stub/rep armies are held, so their late rows (1,230 a seat at 28 min vs ~370 under gpu4) overstate the bridge's late cost; an unheld stub8 rerun sizes it.
- **Ours:** Apexrsoff-lane-rsoff
- **Opponents:** Apexrsoff-lane-rsoff
- **Code:** Apexrsoff-lane-rsoff = `ea68e61340+31b6b3804dd9` (13 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrsoff:lane-rsoff --b Apexrsoff:lane-rsoff --per-side 4 --map Comet Catcher Remake 1.8 --minutes 30 --seed 1 --speed 1 --handicap 50,50 --sides Armada,Armada --ai-option armynet=barb --ai-option-b armynet=barb --mem-game-gb 9 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\_engine-lagsweep-base --out C:\Users\apexe\WebstormProjects\bar-ai\matches\lagsweep-base`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 29.3 | x0.86 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-base` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 30.0 | x1.19 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-basemax` |
| 2 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 29.28 | x0.60 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-stub4` |
| 3 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 29.28 | x1.74 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-stub8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | L | 27.46 | x0.39 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-rep4` |
| 5 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 29.29 | x1.05 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-rep8` |
| 6 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 28.91 | x0.61 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-gpu4` |
| 7 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 29.27 | x0.70 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-gpu8` |
| 8 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 29.29 | x1.07 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-cpu4` |
| 9 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 29.27 | x0.71 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-cpu8` |
| 10 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 29.3 | x0.66 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-one8` |
| 11 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 30.0 | x1.06 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-e4` |
| 12 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 30.0 | x0.80 | ea68e61340+31b6b3804dd9 | `matches/lagsweep-e8` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
