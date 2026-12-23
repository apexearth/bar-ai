<!-- meta {"date": "2026-12-22", "topic": "pr15-110", "title": "PR #15 110 gun-guard vs main, 8v8 Isthmus and 4v4 Comet", "games": 12, "W": 3, "L": 0, "w": 6, "l": 3, "inc20": 1.35, "verdict": "Does what it says. Isthmus: gun-guard moved the gunships ~15 times a game (9 to the front, 5 to a unit); metal killed by our gunships 7k -> 13k a game, gunship metal built 64k -> 100k, none lost in either arm (they rarely fight at all, a separate problem). Comet: few gunships built, 0.2 moves a game; gg 3W 0L 3 cap, main1 3W 2L 1 cap. No crash or script error in 12 gg games. Merged at apexearth's word 12-22."} -->
# PR #15 110 gun-guard vs main, 8v8 Isthmus and 4v4 Comet

- **Date:** 2026-12-22
- **Topic:** pr15-110
- **Purpose:** ANikoliouk's 110 (waiting gunships guard behind the front) with 102's AA-checked patrol point, ported onto main 1ef9a5ea (gg) vs main itself (main1). Supreme Isthmus v2.1 8v8 35 min and Comet Catcher Remake 1.8 4v4 40 min, Cortex, Apex vs BARb:stable:hard, handicap 50, seeds 1-6, pr15c library.
- **Result:** 12 games: won 3, lost 0, timeouts ahead 6, behind 3; income at 20 min x1.35 ours/theirs
- **Verdict:** Does what it says. Isthmus: gun-guard moved the gunships ~15 times a game (9 to the front, 5 to a unit); metal killed by our gunships 7k -> 13k a game, gunship metal built 64k -> 100k, none lost in either arm (they rarely fight at all, a separate problem). Comet: few gunships built, 0.2 moves a game; gg 3W 0L 3 cap, main1 3W 2L 1 cap. No crash or script error in 12 gg games. Merged at apexearth's word 12-22.
- **Game build tested:** test-32018-ad135b9 (12 games) | **his lobby's build:** test-32018-ad135b9
- **Ours:** Apex-gg-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-gg-standard = `3808f5663a+4be37a1b19f4` (12 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Comet Catcher Remake 1.8, Supreme Isthmus v2.1
- **Sides:** Cortex; **bonus:** 50; **time cap:** 35, 40 min
- **Runs:** /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s6, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s1, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s2, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s3, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s4, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s5, /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s6
- **Command (first game):** `run_match.py --a Apex:gg:standard --b BARb:stable:hard --per-side 8 --map Supreme Isthmus v2.1 --minutes 35 --timeout 7200 --speed 20 --seed 1 --sides Cortex,Cortex --handicap 50 --modoption apex_verbose=1 --write-dir /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/_wd/gg-isth35-s1 --out /Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Cortex | 1 | 0 | w | 35.0 | x1.08 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s1` |
| 1 | Supreme Isthmus v2.1 | Cortex | 2 | 0 | w | 35.0 | x1.20 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s2` |
| 2 | Supreme Isthmus v2.1 | Cortex | 3 | 0 | w | 35.0 | x1.58 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s3` |
| 3 | Supreme Isthmus v2.1 | Cortex | 4 | 0 | w | 35.0 | x1.37 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s4` |
| 4 | Supreme Isthmus v2.1 | Cortex | 5 | 0 | w | 35.0 | x1.12 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s5` |
| 5 | Supreme Isthmus v2.1 | Cortex | 6 | 0 | w | 35.0 | x1.28 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-isth35-s6` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | W | 37.56 | x1.58 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s1` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 2 | 0 | l | 40.0 | x0.92 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s2` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 3 | 0 | W | 37.39 | x3.96 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s3` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 4 | 0 | l | 40.0 | x1.02 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s4` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 5 | 0 | l | 40.0 | x0.65 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s5` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 6 | 0 | W | 30.67 | x2.40 | 3808f5663a+4be37a1b19f4, ? | `/Users/apexearth/code/bar-ai-rel28/matches/pr15-b2/games/gg-comet40-s6` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
