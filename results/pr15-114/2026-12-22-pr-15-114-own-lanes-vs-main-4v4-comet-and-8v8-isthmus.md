<!-- meta {"date": "2026-12-22", "topic": "pr15-114", "title": "PR #15 114 own lanes vs main, 4v4 Comet and 8v8 Isthmus", "games": 12, "W": 4, "L": 0, "w": 7, "l": 1, "inc20": 1.64, "verdict": "RISKY, taken in at apexearth's word 12-22 ('seems to be working' from the gameview; not super validated). Lanes formed: ~60 distinct lane points a game, chokes and merges logged. Comet: lo 4W 0L 2 cap vs main1 3W 2L 1 cap; income at 20 min 508/234 vs 412/303; lost 331k vs 434k. Isthmus: all capped; lost 453k vs 514k, killed 275k vs 262k. One lo Isthmus game (s2) crashed at minute 27: SIGSEGV in CBuilderManager::UnitIdle's handler, not explained, the only crash in 33 PR #15 test games."} -->
# PR #15 114 own lanes vs main, 4v4 Comet and 8v8 Isthmus

- **Date:** 2026-12-22
- **Topic:** pr15-114
- **Purpose:** ANikoliouk's 114 (each seat holds the front nearest its own base; chokes shared; close lanes merge; fronts drawn only to massive raids) on main 1ef9a5ea (lo) vs main itself (main1). Comet Catcher Remake 1.8 4v4 40 min and Supreme Isthmus v2.1 8v8 35 min, Cortex, Apex vs BARb:stable:hard, handicap 50, seeds 1-6, pr15c library. Bismuth Valley 8v8 running at merge time.
- **Result:** 12 games: won 4, lost 0, timeouts ahead 7, behind 1; income at 20 min x1.64 ours/theirs
- **Verdict:** RISKY, taken in at apexearth's word 12-22 ('seems to be working' from the gameview; not super validated). Lanes formed: ~60 distinct lane points a game, chokes and merges logged. Comet: lo 4W 0L 2 cap vs main1 3W 2L 1 cap; income at 20 min 508/234 vs 412/303; lost 331k vs 434k. Isthmus: all capped; lost 453k vs 514k, killed 275k vs 262k. One lo Isthmus game (s2) crashed at minute 27: SIGSEGV in CBuilderManager::UnitIdle's handler, not explained, the only crash in 33 PR #15 test games.
- **Game build tested:** test-32018-ad135b9 (12 games) | **his lobby's build:** test-32018-ad135b9
- **Ours:** Apex-lo-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-lo-standard = `3808f5663a+4be37a1b19f4` (12 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Supreme Isthmus v2.1
- **Sides:** Cortex; **bonus:** 50; **time cap:** 35, 40 min
- **Runs:** /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s6, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s6
- **Command (first game):** `run_match.py --a Apex:lo:standard --b BARb:stable:hard --per-side 4 --map Comet Catcher Remake 1.8 --minutes 40 --timeout 7200 --speed 20 --seed 1 --sides Cortex,Cortex --handicap 50 --modoption apex_verbose=1 --write-dir /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/_wd/lo-comet40-s1 --out /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 40.0 | x2.68 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s1` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | l | 40.0 | x0.82 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s2` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | W | 29.83 | x2.37 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s3` |
| 3 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | W | 31.28 | x3.13 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s4` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 5 | 0 | W | 37.92 | x2.72 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s5` |
| 5 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | W | 32.32 | x2.67 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-comet40-s6` |
| 6 | Supreme Isthmus v2.1 | Cortex | 1 | 0 | w | 35.0 | x1.88 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s1` |
| 7 | Supreme Isthmus v2.1 | Cortex | 2 | 0 | w | 26.86 | x0.88 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s2` |
| 8 | Supreme Isthmus v2.1 | Cortex | 3 | 0 | w | 35.0 | x1.06 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s3` |
| 9 | Supreme Isthmus v2.1 | Cortex | 4 | 0 | w | 35.0 | x0.89 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s4` |
| 10 | Supreme Isthmus v2.1 | Cortex | 5 | 0 | w | 35.0 | x1.09 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s5` |
| 11 | Supreme Isthmus v2.1 | Cortex | 6 | 0 | w | 35.0 | x1.85 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/lo-isth35-s6` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
