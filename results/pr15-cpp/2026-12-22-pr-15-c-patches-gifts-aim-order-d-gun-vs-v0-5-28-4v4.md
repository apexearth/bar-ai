<!-- meta {"date": "2026-12-22", "topic": "pr15-cpp", "title": "PR #15 C++ patches (gifts, aim order, D-gun) vs v0.5.28, 4v4", "games": 12, "W": 0, "L": 0, "w": 9, "l": 3, "inc20": 1.31, "verdict": "Both mechanisms work and nothing got worse; 6 seeds cannot show strength. Gifts: about 7,000 metal asked per game, about 6,700 counted sent by the engine (CTeam::resPrevSent); v0.5.28 sends none. D-gun holds for a friendly 0.7 to 0 per game; own commanders lost unchanged at 0.3. Metal income at 20 min ours/theirs REL 381/327, CPP 431/294. All 12 games hit the cap; no crash or script error."} -->
# PR #15 C++ patches (gifts, aim order, D-gun) vs v0.5.28, 4v4

- **Date:** 2026-12-22
- **Topic:** pr15-cpp
- **Purpose:** Mechanism check of ANikoliouk's three CircuitAI patches on v0.5.28, built from source on the Mac (arm64): REL = v0.5.28, CPP = v0.5.28 + patches 1-3 with test-only sendres logs. 4v4 Comet Catcher Remake 1.8, Cortex, Apex x4 vs BARb:stable:hard x4, handicap 50, 25 min, seeds 1-6 per arm.
- **Result:** 12 games: won 0, lost 0, timeouts ahead 9, behind 3; income at 20 min x1.31 ours/theirs
- **Verdict:** Both mechanisms work and nothing got worse; 6 seeds cannot show strength. Gifts: about 7,000 metal asked per game, about 6,700 counted sent by the engine (CTeam::resPrevSent); v0.5.28 sends none. D-gun holds for a friendly 0.7 to 0 per game; own commanders lost unchanged at 0.3. Metal income at 20 min ours/theirs REL 381/327, CPP 431/294. All 12 games hit the cap; no crash or script error.
- **Game build tested:** test-32018-ad135b9 (12 games) | **his lobby's build:** test-32018-ad135b9
- **Ours:** Apex-pr15c-standard, Apex-v0.5.28-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-pr15c-standard = `3808f5663a+4be37a1b19f4` (6 games); Apex-v0.5.28-standard = `3808f5663a+4be37a1b19f4` (6 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s6, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s6
- **Command (first game):** `run_match.py --a Apex:v0.5.28:standard --b BARb:stable:hard --per-side 4 --map Comet Catcher Remake 1.8 --minutes 25 --timeout 3600 --speed 20 --seed 1 --sides Cortex,Cortex --handicap 50 --modoption apex_verbose=1 --replay --write-dir /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/_wd/REL-s1 --out /Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 25.0 | x0.83 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s1` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | w | 25.0 | x1.66 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s2` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 25.0 | x1.12 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s3` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | w | 25.0 | x1.69 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s4` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 5 | 0 | l | 25.0 | x0.76 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s5` |
| 5 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | w | 25.0 | x1.31 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/REL-s6` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 25.0 | x2.74 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s1` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | w | 25.0 | x2.02 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s2` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | w | 25.0 | x1.22 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s3` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | l | 25.0 | x0.77 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s4` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 5 | 0 | l | 25.0 | x1.16 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s5` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | w | 25.0 | x1.69 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-4v4/games/CPP-s6` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
