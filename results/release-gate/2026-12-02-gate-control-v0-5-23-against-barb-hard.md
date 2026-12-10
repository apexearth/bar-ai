<!-- meta {"date": "2026-12-02", "topic": "release-gate", "title": "Gate control: v0.5.23 against BARb hard", "games": 8, "W": 4, "L": 4, "w": 0, "l": 0, "inc20": 0.92, "verdict": "4-4 over Comet Catcher and Red Comet at +50."} -->
# Gate control: v0.5.23 against BARb hard

- **Date:** 2026-12-02
- **Topic:** release-gate
- **Purpose:** The release's own score against BARb hard on the gate's maps and settings
- **Result:** 8 games: won 4, lost 4, timeouts ahead 0, behind 0; income at 20 min x0.92 ours/theirs
- **Verdict:** 4-4 over Comet Catcher and Red Comet at +50.
- **Ours:** Apex-v0.5.23
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** tournaments\20261202-023837-gate-old-barb
- **Command (first game):** `run_match.py --a Apex:v0.5.23 --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 40 --seed 179069963 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261202-023837-gate-old-barb\matches\t000-Apex_v0.5.23_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-2256 --per-side 1 --replay --boxes lr --handicap 50 --sides Cortex,Cortex --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 179069963 | 0 | W | 19.3 | - | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t000-Apex_v0.5.23_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 1 | Red Comet Remake 1.8 | Cortex | 179070963 | 0 | L | 30.04 | x0.49 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t001-Apex_v0.5.23_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Cortex | 179069963 | 1 | L | 32.68 | x0.49 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t002-BARb_stable_hard_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 3 | Red Comet Remake 1.8 | Cortex | 179070963 | 1 | L | 12.55 | - | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t003-BARb_stable_hard_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Cortex | 179069964 | 0 | W | 37.72 | x2.00 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t004-Apex_v0.5.23_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 5 | Red Comet Remake 1.8 | Cortex | 179070964 | 0 | W | 37.83 | x1.26 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t005-Apex_v0.5.23_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 179069964 | 1 | L | 27.12 | x0.55 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t006-BARb_stable_hard_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 7 | Red Comet Remake 1.8 | Cortex | 179070964 | 1 | W | 38.41 | x1.85 | ?, d3bfae73d3+48ed861f3b3c | `tournaments/20261202-023837-gate-old-barb/matches/t007-BARb_stable_hard_vs_Apex_v0.5.23-Red_Comet_Remake_1.8` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
