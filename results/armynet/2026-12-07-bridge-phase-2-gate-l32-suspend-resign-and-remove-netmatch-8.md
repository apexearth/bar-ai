<!-- meta {"date": "2026-12-07", "topic": "armynet", "title": "Bridge phase 2 gate (L32): suspend, resign and remove, netmatch, 8 seats, 2,000 units", "games": 5, "W": 0, "L": 0, "w": 2, "l": 3, "inc20": 1.02, "verdict": "All PASS. Exit after the cap 11.0 s suspended vs 13.5 s not; resign and aikill: AI removed, serves see the pipe close, game runs on; netmatch: no sync errors; 8 seats: anet.write 0.75 -> 0.33 ms a call, latency mean 0.122 -> 0.096 s, max 0.36 -> 0.18 s; a 135 KB / 2,122-row state carried whole."} -->
# Bridge phase 2 gate (L32): suspend, resign and remove, netmatch, 8 seats, 2,000 units

- **Date:** 2026-12-07
- **Topic:** armynet
- **Purpose:** The phase 2 gate Fable's reviewer set before anything hosted: (b) serve suspended to the game's end, (c) a seat resigned and an AI removed mid-game, (d) run_netmatch desync run, (e) all 8 seats on the channel against all 8 on files, (f) 2,000 units spawned. Comet 4v4 seed 1; (a) is the p2-faults page.
- **Result:** 5 games: won 0, lost 0, timeouts ahead 2, behind 3; income at 20 min x1.02 ours/theirs
- **Verdict:** All PASS. Exit after the cap 11.0 s suspended vs 13.5 s not; resign and aikill: AI removed, serves see the pipe close, game runs on; netmatch: no sync errors; 8 seats: anet.write 0.75 -> 0.33 ms a call, latency mean 0.122 -> 0.096 s, max 0.36 -> 0.18 s; a 135 KB / 2,122-row state carried whole.
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apexhist-lane-hist
- **Code:** Apexhist-lane-hist = `ea68e61340+1d6a31bcf7ba` (5 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 15, 6, 8 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side 4 --map Comet Catcher Remake 1.8 --minutes 6 --seed 1 --speed 2 --handicap 50,50 --sides Armada,Armada --ai-option armynet=external --ai-option-b armynet=external --replay --mem-game-gb 9 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\_engine-p2-gate-b --out C:\Users\apexe\WebstormProjects\bar-ai\matches\p2-gate-b`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 6.0 | x1.27 | ea68e61340+1d6a31bcf7ba | `matches/p2-gate-b` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 8.0 | x0.69 | ea68e61340+1d6a31bcf7ba | `matches/p2-gate-c` |
| 2 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 6.0 | x1.54 | ea68e61340+1d6a31bcf7ba | `matches/p2-gate-f` |
| 3 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 15.0 | x0.86 | ea68e61340+1d6a31bcf7ba | `matches/p2-gate-e8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 15.0 | x0.94 | ea68e61340+1d6a31bcf7ba | `matches/p2-gate-e8files` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
