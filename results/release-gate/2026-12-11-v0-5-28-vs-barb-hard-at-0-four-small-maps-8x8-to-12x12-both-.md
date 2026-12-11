<!-- meta {"date": "2026-12-11", "topic": "release-gate", "title": "v0.5.28 vs BARb hard at +0, four small maps (8x8 to 12x12), both factions", "games": 16, "W": 1, "L": 13, "w": 0, "l": 2, "inc20": 0.27, "verdict": "1-13-2. BARb's army 2.6x ours by end, 27-43% vehicles plus T3; ours 84-90% T1 bots plus bombers. Red Comet loss: incomes level to minute 10 but BARb's army 2x ours; our single lab made 17 units in 7 min (9 constructors), the lab-assist turret lost all 27 elections to towers (value 1-5 vs 150-240), a T2 lab at minute 12 while out-armied, income fell 29 -> 14 by minute 18."} -->
# v0.5.28 vs BARb hard at +0, four small maps (8x8 to 12x12), both factions

- **Date:** 2026-12-11
- **Topic:** release-gate
- **Purpose:** His 12-11 point: small maps are where we are weaker than BARb at equal resources; check before believing the +50 bench
- **Result:** 16 games: won 1, lost 13, timeouts ahead 0, behind 2; income at 20 min x0.27 ours/theirs
- **Verdict:** 1-13-2. BARb's army 2.6x ours by end, 27-43% vehicles plus T3; ours 84-90% T1 bots plus bombers. Red Comet loss: incomes level to minute 10 but BARb's army 2x ours; our single lab made 17 units in 7 min (9 constructors), the lab-assist turret lost all 27 elections to towers (value 1-5 vs 150-240), a T2 lab at minute 12 while out-armied, income fell 29 -> 14 by minute 18.
- **Game build tested:** test-32189-2da8472 (16 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apex-v0.5.28-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (16 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Geyser Plains BAR v1.2.1, Glacier Pass 1.2, Mithril Mountain v2.0.1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 40 min
- **Runs:** tournaments\20261211-100652-rel28-barb-plus0-small-Armada, tournaments\20261211-102218-rel28-barb-plus0-small-Cortex
- **Command (first game):** `run_match.py --a Apex:v0.5.28:standard --b BARb:stable:hard --map Geyser Plains BAR v1.2.1 --minutes 40 --seed 601 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261211-100652-rel28-barb-plus0-small-Armada\matches\t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-6072 --per-side 1 --replay --boxes lr --sides Armada,Armada --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Geyser Plains BAR v1.2.1 | Armada | 601 | 0 | W | 28.95 | x1.19 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 1 | Red Comet Remake 1.8 | Armada | 1601 | 0 | L | 33.83 | x0.26 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t001-Apex_v0.5.28_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 2 | Glacier Pass 1.2 | Armada | 2601 | 0 | L | 22.09 | x0.72 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t002-Apex_v0.5.28_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Armada | 3601 | 0 | L | 14.3 | - | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t003-Apex_v0.5.28_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 4 | Geyser Plains BAR v1.2.1 | Armada | 601 | 1 | L | 25.4 | x0.04 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t004-BARb_stable_hard_vs_Apex_v0.5.28_standard-Geyser_Plains_BAR_v1.2.1` |
| 5 | Red Comet Remake 1.8 | Armada | 1601 | 1 | L | 32.47 | x0.43 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t005-BARb_stable_hard_vs_Apex_v0.5.28_standard-Red_Comet_Remake_1.8` |
| 6 | Glacier Pass 1.2 | Armada | 2601 | 1 | l | 40.0 | x0.90 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t006-BARb_stable_hard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Armada | 3601 | 1 | L | 27.15 | x0.07 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-100652-rel28-barb-plus0-small-Armada/matches/t007-BARb_stable_hard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |
| 8 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 0 | L | 35.14 | x0.40 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t000-Apex_v0.5.28_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 9 | Red Comet Remake 1.8 | Cortex | 1601 | 0 | L | 34.33 | x0.37 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t001-Apex_v0.5.28_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 10 | Glacier Pass 1.2 | Cortex | 2601 | 0 | L | 25.84 | x0.18 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t002-Apex_v0.5.28_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Cortex | 3601 | 0 | L | 14.89 | - | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t003-Apex_v0.5.28_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 12 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 1 | L | 21.3 | x0.11 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t004-BARb_stable_hard_vs_Apex_v0.5.28_standard-Geyser_Plains_BAR_v1.2.1` |
| 13 | Red Comet Remake 1.8 | Cortex | 1601 | 1 | L | 31.18 | x0.20 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t005-BARb_stable_hard_vs_Apex_v0.5.28_standard-Red_Comet_Remake_1.8` |
| 14 | Glacier Pass 1.2 | Cortex | 2601 | 1 | l | 40.0 | x0.36 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t006-BARb_stable_hard_vs_Apex_v0.5.28_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Cortex | 3601 | 1 | L | 28.28 | x0.26 | 3808f5663a+9d4856ba76ea, ? | `tournaments/20261211-102218-rel28-barb-plus0-small-Cortex/matches/t007-BARb_stable_hard_vs_Apex_v0.5.28_standard-Mithril_Mountain_v2.0.1` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
