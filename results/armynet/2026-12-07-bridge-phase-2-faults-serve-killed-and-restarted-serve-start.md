<!-- meta {"date": "2026-12-07", "topic": "armynet", "title": "Bridge phase 2 faults: serve killed and restarted, serve started early", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 1.43, "verdict": "Both recover: t0 falls back to files 13 frames after the kill and reconnects to the new pid (served again from frame 8,990); t1's serve republishes the name the bot's start deleted and is on the channel from frame 300. 0 wait timeouts, gate 1 clean."} -->
# Bridge phase 2 faults: serve killed and restarted, serve started early

- **Date:** 2026-12-07
- **Topic:** armynet
- **Purpose:** Phase 2 gate after the L32 review fixes: one Comet 4v4 (seed 1, 10 min), model on t0-t3 by --pipe, stub on t4-t7. t0's serve is killed at game minute 4 and restarted under a new pid; t1's serve starts before the engine on the last game's static file.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x1.43 ours/theirs
- **Verdict:** Both recover: t0 falls back to files 13 frames after the kill and reconnects to the new pid (served again from frame 8,990); t1's serve republishes the name the bot's start deleted and is on the channel from frame 300. 0 wait timeouts, gate 1 clean.
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apexhist-lane-hist
- **Code:** Apexhist-lane-hist = `ea68e61340+1d6a31bcf7ba` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 10 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side 4 --map Comet Catcher Remake 1.8 --minutes 10 --seed 1 --speed 2 --handicap 50,50 --sides Armada,Armada --ai-option armynet=external --ai-option-b armynet=external --replay --mem-game-gb 9 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\_engine-p2-faults --out C:\Users\apexe\WebstormProjects\bar-ai\matches\p2-faults`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 10.0 | x1.43 | ea68e61340+1d6a31bcf7ba | `matches/p2-faults` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
