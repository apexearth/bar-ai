<!-- meta {"date": "2026-12-22", "topic": "pr15-131", "title": "PR #15 131 defence pricing vs v0.5.28, 4v4", "games": 12, "W": 0, "L": 0, "w": 8, "l": 4, "inc20": 1.31, "verdict": "Mechanism works, no measured gain. Our defence metal at 12/20 min: REL 13.1k/24.9k, P1 11.3k/21.0k, P12 11.4k/24.1k; economy metal did not rise (REL 19.4k/50.6k, P1 18.4k/45.9k, P12 19.6k/50.9k). Income at 20 min ours/theirs REL 381/327, P1 404/302, P12 433/348, inside the seed noise. No crash or script error; all games hit the cap."} -->
# PR #15 131 defence pricing vs v0.5.28, 4v4

- **Date:** 2026-12-22
- **Topic:** pr15-131
- **Purpose:** ANikoliouk's 131 on v0.5.28 scripts with v0.5.28's library: P1 = part 1 only (sightings count as attacks at the measured loss share, floor 0.25; apex_t2_spread=1), P12 = parts 1 and 2 (T2 gun spread x0.5). 4v4 Comet Catcher Remake 1.8, Cortex, Apex x4 vs BARb:stable:hard x4, handicap 50, 25 min, seeds 1-6; REL = the v0.5.28 games of results/pr15-cpp.
- **Result:** 12 games: won 0, lost 0, timeouts ahead 8, behind 4; income at 20 min x1.31 ours/theirs
- **Verdict:** Mechanism works, no measured gain. Our defence metal at 12/20 min: REL 13.1k/24.9k, P1 11.3k/21.0k, P12 11.4k/24.1k; economy metal did not rise (REL 19.4k/50.6k, P1 18.4k/45.9k, P12 19.6k/50.9k). Income at 20 min ours/theirs REL 381/327, P1 404/302, P12 433/348, inside the seed noise. No crash or script error; all games hit the cap.
- **Game build tested:** test-32018-ad135b9 (12 games) | **his lobby's build:** test-32018-ad135b9
- **Ours:** Apex-d131-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-d131-standard = `3808f5663a+4be37a1b19f4` (12 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s6, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s6
- **Command (first game):** `run_match.py --a Apex:d131:standard --b BARb:stable:hard --per-side 4 --map Comet Catcher Remake 1.8 --minutes 25 --timeout 3600 --speed 20 --seed 1 --sides Cortex,Cortex --handicap 50 --modoption apex_verbose=1 --replay --ai-option apex_t2_spread=1 --write-dir /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/_wd/P1-s1 --out /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 25.0 | x1.81 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s1` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | l | 25.0 | x0.39 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s2` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 25.0 | x2.74 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s3` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | l | 25.0 | x0.73 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s4` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 5 | 0 | w | 25.0 | x3.10 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s5` |
| 5 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | w | 25.0 | x1.57 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P1-s6` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 25.0 | x1.15 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s1` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | w | 25.0 | x1.31 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s2` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 25.0 | x2.06 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s3` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | l | 25.0 | x0.81 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s4` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 5 | 0 | w | 25.0 | x1.55 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s5` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | l | 25.0 | x0.98 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/P12-s6` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
