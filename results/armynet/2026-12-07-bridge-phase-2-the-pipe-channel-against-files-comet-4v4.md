<!-- meta {"date": "2026-12-07", "topic": "armynet", "title": "Bridge phase 2: the pipe channel against files (Comet 4v4)", "games": 3, "W": 0, "L": 0, "w": 2, "l": 1, "inc20": 1.33, "verdict": "Channel states byte-equal to the files: 2,634 per seat, 0 differ. anet.write over 8 seats 0.71 -> 0.57 ms a call (4 seats on the channel); answer latency mean 0.10 -> 0.08 s, max 0.31 -> 0.19 s; 0 timeouts; one game each."} -->
# Bridge phase 2: the pipe channel against files (Comet 4v4)

- **Date:** 2026-12-07
- **Topic:** armynet
- **Purpose:** Bridge phase 2 (Fable L18/L22/L29): states and answers over a named pipe instead of freshly written files. A byte-check game (bot writes both, every channel state kept) and one game each pipe/files with the check off. Model (repo serve.py, GPU) on t0-t3, stub on t4-t7; win/loss is not a result.
- **Result:** 3 games: won 0, lost 0, timeouts ahead 2, behind 1; income at 20 min x1.33 ours/theirs
- **Verdict:** Channel states byte-equal to the files: 2,634 per seat, 0 differ. anet.write over 8 seats 0.71 -> 0.57 ms a call (4 seats on the channel); answer latency mean 0.10 -> 0.08 s, max 0.31 -> 0.19 s; 0 timeouts; one game each.
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apexhist-lane-hist
- **Code:** Apexhist-lane-hist = `ea68e61340+f1ac903d1b2c` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side 4 --map Comet Catcher Remake 1.8 --minutes 15 --seed 1 --speed 2 --handicap 50,50 --sides Armada,Armada --ai-option armynet=external --ai-option-b armynet=external --replay --mem-game-gb 9 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\_engine-p2-pipe-check --out C:\Users\apexe\WebstormProjects\bar-ai\matches\p2-pipe-check`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 15.0 | x0.81 | ea68e61340+f1ac903d1b2c | `matches/p2-pipe-check` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 15.0 | x1.58 | ea68e61340+f1ac903d1b2c | `matches/p2-pipe` |
| 2 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 15.0 | x1.81 | ea68e61340+f1ac903d1b2c | `matches/p2-files` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
