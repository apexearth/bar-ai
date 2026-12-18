<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Release gate b9ef02ff: v0.5.28 vs BARb hard, Comet Catcher +50 (control)", "games": 6, "W": 0, "L": 0, "w": 5, "l": 1, "inc20": 1.4, "verdict": "control: v0.5.28 5/6 ahead vs BARb on Comet Catcher at +50"} -->
# Release gate b9ef02ff: v0.5.28 vs BARb hard, Comet Catcher +50 (control)

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Release gate for b9ef02ff as v0.6.0, at +50.
- **Result:** 6 games: won 0, lost 0, timeouts ahead 5, behind 1; income at 20 min x1.40 ours/theirs
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apex-v0.5.28-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); BARb-stable-hard = `?` (6 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apex:v0.5.28:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x2.35 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-034533-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-035035-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x2.49 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-035535-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.70 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-040103-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.90 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-040526-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x0.85 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-041121-Apex-v0.5.28-standard_vs_BARb-stable-hard` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
