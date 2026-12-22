<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "v0.5.28 baseline, 4v4 Comet vs BARb hard +50, 15 min", "games": 3, "W": 0, "L": 0, "w": 3, "l": 0, "inc20": 1.26, "verdict": "m14 income 191/196, 233/200, 346/188; defence 14-19k at m14 (more than BARb), 5-7k at m8; m4 income 77-94. Our arc build: defence 5-10k at m14, m4 income 57-77."} -->
# v0.5.28 baseline, 4v4 Comet vs BARb hard +50, 15 min

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** The goal's yardstick beside tonight's arc-front build, same setting and hour
- **Result:** 3 games: won 0, lost 0, timeouts ahead 3, behind 0; income at 20 min x1.26 ours/theirs
- **Verdict:** m14 income 191/196, 233/200, 346/188; defence 14-19k at m14 (more than BARb), 5-7k at m8; m4 income 77-94. Our arc build: defence 5-10k at m14, m4 income 57-77.
- **Game build tested:** test-32305-b6ea122 (3 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apex-v0.5.28-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apex:v0.5.28:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 15 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 15.0 | x1.06 | 3808f5663a+9d4856ba76ea, ? | `matches/20261222-011130-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 15.0 | x1.24 | 3808f5663a+9d4856ba76ea, ? | `matches/20261222-011149-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 15.0 | x1.53 | 3808f5663a+9d4856ba76ea, ? | `matches/20261222-011209-Apex-v0.5.28-standard_vs_BARb-stable-hard` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
