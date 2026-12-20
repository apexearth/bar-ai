<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "4v4 Comet: one of ours among three BARb hard teammates", "games": 4, "W": 0, "L": 0, "w": 2, "l": 2, "inc20": 1.35, "verdict": "Lone seat income at 20 min: current 104, 86 (BARb mates 45, 31); v0.5.28 132, 223 (mates 53, 112). The current commander stays home alone too (forward 0 to -0.07 in minutes 0-5; v0.5.28 0.10-0.30 from minute 2). The planner owed 9 constructors at minute 1, 13 at 3, 28 at 5, and put the commander and its constructors on the lab: every open spot on the map (73) was counted as this seat's work. Not teammates' interference; the planner's count."} -->
# 4v4 Comet: one of ours among three BARb hard teammates

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Tell our seats tripping over each other from the planner's own play in a big game: one Apex seat (team 6) with three BARb hard teammates against four BARb hard, all +50; two games of the current build, two of v0.5.28.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 2, behind 2; income at 20 min x1.35 ours/theirs
- **Verdict:** Lone seat income at 20 min: current 104, 86 (BARb mates 45, 31); v0.5.28 132, 223 (mates 53, 112). The current commander stays home alone too (forward 0 to -0.07 in minutes 0-5; v0.5.28 0.10-0.30 from minute 2). The planner owed 9 constructors at minute 1, 13 at 3, 28 at 5, and put the commander and its constructors on the lab: every open spot on the map (73) was counted as this seat's work. Not teammates' interference; the planner's count.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** BARb-stable-hard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (2 games); Apexperf-lane-perf-standard = `c2d17c8a00+f649021801ba` (1 games); Apexplant-lane-plant-standard = `c2d17c8a00+f649021801ba` (1 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a BARb:stable:hard --b BARb:stable:hard --extra-ai Apexperf:lane-perf:standard@0 --extra-ai BARb:stable:hard@1 --map Comet Catcher Remake 1.8 --per-side 3 --sides Cortex,Cortex --handicap 50 --minutes 20 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.75 | ?, c2d17c8a00+f649021801ba | `matches/20261220-062044-BARb-stable-hard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.54 | ?, c2d17c8a00+f649021801ba | `matches/20261220-062052-BARb-stable-hard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.59 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-062100-BARb-stable-hard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x5.17 | 3808f5663a+9d4856ba76ea, ? | `matches/20261220-062108-BARb-stable-hard_vs_BARb-stable-hard` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
