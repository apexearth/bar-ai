<!-- meta {"date": "2026-12-11", "topic": "release-gate", "title": "v0.5.28 vs BARb hard at +0, four maps, both factions", "games": 16, "W": 8, "L": 4, "w": 2, "l": 2, "inc20": 1.33, "verdict": "8-4-4 over 16. Altored/Ancient Vault 5-1-2; Supreme Isthmus 3-1; Comet Catcher 0-3-2 (raided at home from minute 4, front stayed in our third, BARb took the middle); at +50 the same maps went 13-0-3."} -->
# v0.5.28 vs BARb hard at +0, four maps, both factions

- **Date:** 2026-12-11
- **Topic:** release-gate
- **Purpose:** Where the release stands with no bonus for either side (his 12-11 ask)
- **Result:** 16 games: won 8, lost 4, timeouts ahead 2, behind 2; income at 20 min x1.33 ours/theirs
- **Verdict:** 8-4-4 over 16. Altored/Ancient Vault 5-1-2; Supreme Isthmus 3-1; Comet Catcher 0-3-2 (raided at home from minute 4, front stayed in our third, BARb took the middle); at +50 the same maps went 13-0-3.
- **Game build tested:** test-32189-2da8472 (16 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apex-v0.5.28-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (16 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Altored Divide Bar Remake 1.6.2, Ancient Vault v1.4, Comet Catcher Remake 1.8, Supreme Isthmus v2.1
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 45 min
- **Runs:** tournaments\20261211-084807-rel28-barb-plus0-Armada, tournaments\20261211-085753-rel28-barb-plus0-Cortex, tournaments\20261211-091634-rel28-barb-plus0-Armada-maps2, tournaments\20261211-093231-rel28-barb-plus0-Cortex-maps2
- **Command (first game):** `run_match.py --a Apex:v0.5.28:standard --b BARb:stable:hard --map Altored --minutes 45 --seed 301 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261211-084807-rel28-barb-plus0-Armada\matches\t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Altored --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-52052 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Altored Divide Bar Remake 1.6.2 | Armada | 301 | 0 | W | 27.52 | x1.90 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-084807-rel28-barb-plus0-Armada/matches/t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Altored` |
| 1 | Ancient Vault v1.4 | Armada | 1301 | 0 | W | 40.82 | x1.26 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-084807-rel28-barb-plus0-Armada/matches/t001-Apex_v0.5.28_standard_vs_BARb_stable_hard-Ancient_Vault` |
| 2 | Altored Divide Bar Remake 1.6.2 | Armada | 301 | 1 | w | 45.0 | x1.51 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-084807-rel28-barb-plus0-Armada/matches/t004-BARb_stable_hard_vs_Apex_v0.5.28_standard-Altored` |
| 3 | Ancient Vault v1.4 | Armada | 1301 | 1 | W | 31.37 | x2.46 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-084807-rel28-barb-plus0-Armada/matches/t005-BARb_stable_hard_vs_Apex_v0.5.28_standard-Ancient_Vault` |
| 4 | Altored Divide Bar Remake 1.6.2 | Cortex | 301 | 0 | L | 43.4 | x2.50 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-085753-rel28-barb-plus0-Cortex/matches/t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Altored` |
| 5 | Ancient Vault v1.4 | Cortex | 1301 | 0 | l | 45.0 | x1.40 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-085753-rel28-barb-plus0-Cortex/matches/t001-Apex_v0.5.28_standard_vs_BARb_stable_hard-Ancient_Vault` |
| 6 | Altored Divide Bar Remake 1.6.2 | Cortex | 301 | 1 | W | 16.61 | - | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-085753-rel28-barb-plus0-Cortex/matches/t004-BARb_stable_hard_vs_Apex_v0.5.28_standard-Altored` |
| 7 | Ancient Vault v1.4 | Cortex | 1301 | 1 | W | 28.28 | x3.70 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-085753-rel28-barb-plus0-Cortex/matches/t005-BARb_stable_hard_vs_Apex_v0.5.28_standard-Ancient_Vault` |
| 8 | Comet Catcher Remake 1.8 | Armada | 301 | 0 | L | 34.06 | x0.68 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-091634-rel28-barb-plus0-Armada-maps2/matches/t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 9 | Supreme Isthmus v2.1 | Armada | 1301 | 0 | W | 44.37 | x1.80 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-091634-rel28-barb-plus0-Armada-maps2/matches/t001-Apex_v0.5.28_standard_vs_BARb_stable_hard-Supreme_Isthmus_v2.1` |
| 10 | Comet Catcher Remake 1.8 | Armada | 301 | 1 | w | 45.0 | x1.02 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-091634-rel28-barb-plus0-Armada-maps2/matches/t002-BARb_stable_hard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 11 | Supreme Isthmus v2.1 | Armada | 1301 | 1 | L | 37.8 | x0.20 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-091634-rel28-barb-plus0-Armada-maps2/matches/t003-BARb_stable_hard_vs_Apex_v0.5.28_standard-Supreme_Isthmus_v2.1` |
| 12 | Comet Catcher Remake 1.8 | Cortex | 301 | 0 | l | 45.0 | x0.93 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-093231-rel28-barb-plus0-Cortex-maps2/matches/t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Comet_Catcher_Remake_1.8` |
| 13 | Supreme Isthmus v2.1 | Cortex | 1301 | 0 | W | 40.57 | x2.43 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-093231-rel28-barb-plus0-Cortex-maps2/matches/t001-Apex_v0.5.28_standard_vs_BARb_stable_hard-Supreme_Isthmus_v2.1` |
| 14 | Comet Catcher Remake 1.8 | Cortex | 301 | 1 | L | 30.43 | x0.45 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-093231-rel28-barb-plus0-Cortex-maps2/matches/t002-BARb_stable_hard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 15 | Supreme Isthmus v2.1 | Cortex | 1301 | 1 | W | 22.53 | x2.51 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-093231-rel28-barb-plus0-Cortex-maps2/matches/t003-BARb_stable_hard_vs_Apex_v0.5.28_standard-Supreme_Isthmus_v2.1` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
