<!-- meta {"date": "2026-12-11", "topic": "army-price", "title": "Army priced as defence plus taking ground, vs BARb at +0, small maps", "games": 80, "W": 9, "L": 52, "w": 9, "l": 10, "inc20": 0.48, "verdict": "Turret price alone 2-9-5; plus territory lift on seen spots 3-10-3; plus believed spots (take also on believed) 0-12-4, the take term exploded at minute 1 (need floored at our tiny army); take back on seen spots, 32 games: 4-22-6. All within noise of each other and of v0.5.28; army built by minute 8 barely moved (3,799 vs 3,721 for v0.5.28), losses by minute 8 848 vs 783. Not kept; the switch stays off."} -->
# Army priced as defence plus taking ground, vs BARb at +0, small maps

- **Date:** 2026-12-11
- **Topic:** army-price
- **Purpose:** His 12-11: army priced with defence, plus what only an army does (take ground); army share of income rises when short of territory, faded by whether ground can be won back. Four arms on the same seeds (601), four small maps, both factions, apex_army_price=1 via --a-option. v0.5.28 on these seeds: 1-13-2.
- **Result:** 80 games: won 9, lost 52, timeouts ahead 9, behind 10; income at 20 min x0.48 ours/theirs
- **Verdict:** Turret price alone 2-9-5; plus territory lift on seen spots 3-10-3; plus believed spots (take also on believed) 0-12-4, the take term exploded at minute 1 (need floored at our tiny army); take back on seen spots, 32 games: 4-22-6. All within noise of each other and of v0.5.28; army built by minute 8 barely moved (3,799 vs 3,721 for v0.5.28), losses by minute 8 848 vs 783. Not kept; the switch stays off.
- **Game build tested:** test-32189-2da8472 (80 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7f1d6f0942+2b3a91569435` (32 games); Apexnano-lane-nano-standard = `7f1d6f0942+583abf047c70` (16 games); Apexnano-lane-nano-standard = `7f1d6f0942+782ddcea187b` (16 games); Apexnano-lane-nano-standard = `7f1d6f0942+941ae89e543d` (16 games); BARb-stable-hard = `?` (80 games)
- **Maps:** Geyser Plains BAR v1.2.1, Glacier Pass 1.2, Mithril Mountain v2.0.1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 0; **time cap:** 40 min
- **Runs:** tournaments\20261211-112335-armyprice-barb-plus0-small-Armada, tournaments\20261211-113945-armyprice-barb-plus0-small-Cortex, tournaments\20261211-115754-armyterr-barb-plus0-small-Armada, tournaments\20261211-121302-armyterr-barb-plus0-small-Cortex, tournaments\20261211-123017-armybel-barb-plus0-small-Armada, tournaments\20261211-124506-armybel-barb-plus0-small-Cortex, tournaments\20261211-130320-armybel2-barb-plus0-small-Armada, tournaments\20261211-132329-armybel2-barb-plus0-small-Cortex
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Geyser Plains BAR v1.2.1 --minutes 40 --seed 601 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261211-112335-armyprice-barb-plus0-small-Armada\matches\t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-6564 --per-side 1 --replay --boxes lr --sides Armada,Armada --ai-option apex_army_price=1 --speed 5`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Geyser Plains BAR v1.2.1 | Armada | 601 | 0 | w | 40.0 | x1.26 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 1 | Red Comet Remake 1.8 | Armada | 1601 | 0 | L | 14.61 | - | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 2 | Glacier Pass 1.2 | Armada | 2601 | 0 | W | 37.86 | x2.68 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 3 | Mithril Mountain v2.0.1 | Armada | 3601 | 0 | L | 15.07 | - | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 4 | Geyser Plains BAR v1.2.1 | Armada | 601 | 1 | W | 22.3 | x0.50 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 5 | Red Comet Remake 1.8 | Armada | 1601 | 1 | L | 16.97 | - | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 6 | Glacier Pass 1.2 | Armada | 2601 | 1 | w | 40.0 | x2.15 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 7 | Mithril Mountain v2.0.1 | Armada | 3601 | 1 | L | 18.14 | - | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-112335-armyprice-barb-plus0-small-Armada/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 8 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 0 | L | 36.66 | x0.79 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 9 | Red Comet Remake 1.8 | Cortex | 1601 | 0 | L | 30.89 | x0.60 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 10 | Glacier Pass 1.2 | Cortex | 2601 | 0 | l | 40.0 | x0.59 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 11 | Mithril Mountain v2.0.1 | Cortex | 3601 | 0 | l | 40.0 | x0.76 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 12 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 1 | L | 24.35 | x0.40 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 13 | Red Comet Remake 1.8 | Cortex | 1601 | 1 | L | 12.76 | - | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 14 | Glacier Pass 1.2 | Cortex | 2601 | 1 | w | 40.0 | x1.10 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 15 | Mithril Mountain v2.0.1 | Cortex | 3601 | 1 | L | 28.16 | x0.74 | 7f1d6f0942+782ddcea187b, ? | `tournaments/20261211-113945-armyprice-barb-plus0-small-Cortex/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 16 | Geyser Plains BAR v1.2.1 | Armada | 601 | 0 | l | 40.0 | x0.40 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 17 | Red Comet Remake 1.8 | Armada | 1601 | 0 | W | 32.6 | x1.24 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 18 | Glacier Pass 1.2 | Armada | 2601 | 0 | L | 7.2 | - | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 19 | Mithril Mountain v2.0.1 | Armada | 3601 | 0 | L | 33.56 | x0.57 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 20 | Geyser Plains BAR v1.2.1 | Armada | 601 | 1 | w | 40.0 | x1.45 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 21 | Red Comet Remake 1.8 | Armada | 1601 | 1 | L | 23.9 | x0.31 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 22 | Glacier Pass 1.2 | Armada | 2601 | 1 | W | 30.64 | x3.38 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 23 | Mithril Mountain v2.0.1 | Armada | 3601 | 1 | L | 30.33 | x0.17 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-115754-armyterr-barb-plus0-small-Armada/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 24 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 0 | L | 30.49 | x0.09 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 25 | Red Comet Remake 1.8 | Cortex | 1601 | 0 | L | 12.45 | - | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 26 | Glacier Pass 1.2 | Cortex | 2601 | 0 | w | 40.0 | x2.09 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 27 | Mithril Mountain v2.0.1 | Cortex | 3601 | 0 | L | 33.06 | x0.31 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 28 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 1 | l | 40.0 | x0.57 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 29 | Red Comet Remake 1.8 | Cortex | 1601 | 1 | L | 23.41 | x0.09 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 30 | Glacier Pass 1.2 | Cortex | 2601 | 1 | W | 32.67 | x3.63 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 31 | Mithril Mountain v2.0.1 | Cortex | 3601 | 1 | L | 36.51 | x2.11 | 7f1d6f0942+941ae89e543d, ? | `tournaments/20261211-121302-armyterr-barb-plus0-small-Cortex/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 32 | Geyser Plains BAR v1.2.1 | Armada | 601 | 0 | L | 28.66 | x0.61 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 33 | Red Comet Remake 1.8 | Armada | 1601 | 0 | L | 39.56 | x0.44 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 34 | Glacier Pass 1.2 | Armada | 2601 | 0 | L | 20.58 | x0.56 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 35 | Mithril Mountain v2.0.1 | Armada | 3601 | 0 | L | 20.19 | x0.02 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 36 | Geyser Plains BAR v1.2.1 | Armada | 601 | 1 | L | 39.72 | x0.65 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 37 | Red Comet Remake 1.8 | Armada | 1601 | 1 | l | 40.0 | x0.49 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 38 | Glacier Pass 1.2 | Armada | 2601 | 1 | l | 40.0 | x1.80 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 39 | Mithril Mountain v2.0.1 | Armada | 3601 | 1 | L | 12.52 | - | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-123017-armybel-barb-plus0-small-Armada/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 40 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 0 | L | 18.88 | - | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 41 | Red Comet Remake 1.8 | Cortex | 1601 | 0 | L | 27.56 | x0.18 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 42 | Glacier Pass 1.2 | Cortex | 2601 | 0 | L | 28.01 | x0.12 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 43 | Mithril Mountain v2.0.1 | Cortex | 3601 | 0 | l | 40.0 | x0.91 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 44 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 1 | L | 36.21 | x0.74 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 45 | Red Comet Remake 1.8 | Cortex | 1601 | 1 | L | 27.39 | x0.04 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 46 | Glacier Pass 1.2 | Cortex | 2601 | 1 | L | 11.51 | - | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 47 | Mithril Mountain v2.0.1 | Cortex | 3601 | 1 | w | 40.0 | x1.08 | 7f1d6f0942+583abf047c70, ? | `tournaments/20261211-124506-armybel-barb-plus0-small-Cortex/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 48 | Geyser Plains BAR v1.2.1 | Armada | 601 | 0 | l | 40.0 | x0.39 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 49 | Red Comet Remake 1.8 | Armada | 1601 | 0 | L | 35.03 | x0.51 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 50 | Glacier Pass 1.2 | Armada | 2601 | 0 | L | 39.77 | x0.48 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 51 | Mithril Mountain v2.0.1 | Armada | 3601 | 0 | L | 21.47 | x0.20 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 52 | Geyser Plains BAR v1.2.1 | Armada | 601 | 1 | L | 20.81 | x0.03 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 53 | Red Comet Remake 1.8 | Armada | 1601 | 1 | L | 27.92 | x0.20 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 54 | Glacier Pass 1.2 | Armada | 2601 | 1 | W | 30.69 | x3.75 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 55 | Mithril Mountain v2.0.1 | Armada | 3601 | 1 | L | 16.3 | - | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 56 | Geyser Plains BAR v1.2.1 | Armada | 602 | 0 | L | 23.67 | x0.20 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t008-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 57 | Red Comet Remake 1.8 | Armada | 1602 | 0 | L | 27.04 | x0.12 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t009-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 58 | Glacier Pass 1.2 | Armada | 2602 | 0 | L | 37.05 | x0.16 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t010-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 59 | Mithril Mountain v2.0.1 | Armada | 3602 | 0 | L | 35.83 | x0.35 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t011-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 60 | Geyser Plains BAR v1.2.1 | Armada | 602 | 1 | L | 26.1 | x0.22 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t012-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 61 | Red Comet Remake 1.8 | Armada | 1602 | 1 | l | 40.0 | x0.50 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t013-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 62 | Glacier Pass 1.2 | Armada | 2602 | 1 | l | 40.0 | x0.57 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t014-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 63 | Mithril Mountain v2.0.1 | Armada | 3602 | 1 | L | 25.9 | x0.09 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-130320-armybel2-barb-plus0-small-Armada/matches/t015-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 64 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 0 | L | 18.63 | - | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t000-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 65 | Red Comet Remake 1.8 | Cortex | 1601 | 0 | w | 40.0 | x1.87 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t001-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 66 | Glacier Pass 1.2 | Cortex | 2601 | 0 | w | 40.0 | x0.77 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t002-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 67 | Mithril Mountain v2.0.1 | Cortex | 3601 | 0 | w | 40.0 | x1.16 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t003-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 68 | Geyser Plains BAR v1.2.1 | Cortex | 601 | 1 | L | 16.76 | - | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t004-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 69 | Red Comet Remake 1.8 | Cortex | 1601 | 1 | L | 26.63 | x0.18 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t005-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 70 | Glacier Pass 1.2 | Cortex | 2601 | 1 | L | 9.27 | - | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t006-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 71 | Mithril Mountain v2.0.1 | Cortex | 3601 | 1 | L | 23.65 | x0.15 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t007-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |
| 72 | Geyser Plains BAR v1.2.1 | Cortex | 602 | 0 | W | 4.91 | - | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t008-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Geyser_Plains_BAR_v1.2.1` |
| 73 | Red Comet Remake 1.8 | Cortex | 1602 | 0 | L | 20.9 | x0.11 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t009-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Red_Comet_Remake_1.8` |
| 74 | Glacier Pass 1.2 | Cortex | 2602 | 0 | L | 6.71 | - | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t010-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Glacier_Pass_1.2` |
| 75 | Mithril Mountain v2.0.1 | Cortex | 3602 | 0 | L | 21.48 | x0.66 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t011-Apexnano_lane-nano_standard_vs_BARb_stable_hard-Mithril_Mountain_v2.0.1` |
| 76 | Geyser Plains BAR v1.2.1 | Cortex | 602 | 1 | W | 21.32 | x2.05 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t012-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Geyser_Plains_BAR_v1.2.1` |
| 77 | Red Comet Remake 1.8 | Cortex | 1602 | 1 | L | 35.37 | x0.49 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t013-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Red_Comet_Remake_1.8` |
| 78 | Glacier Pass 1.2 | Cortex | 2602 | 1 | L | 11.08 | - | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t014-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Glacier_Pass_1.2` |
| 79 | Mithril Mountain v2.0.1 | Cortex | 3602 | 1 | W | 34.54 | x4.45 | 7f1d6f0942+2b3a91569435, ? | `tournaments/20261211-132329-armybel2-barb-plus0-small-Cortex/matches/t015-BARb_stable_hard_vs_Apexnano_lane-nano_standard-Mithril_Mountain_v2.0.1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.61 | 13.07 | - | ok |
| t2->4th moho (min) | 9.38 | 13.07 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.60 | - | 0.00 | n/a |
| adv plant frame x | 1.32 | - | 1.50 | n/a |
| near-done /10k built | 0.10 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.14 | 0.00 | 0.00 | ok, short of aim |
| lone t2 con minutes | 1.76 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| base lost /covered min | 228.75 | - | 0.00 | n/a |
| oldest plant order min | 3.15 | - | - | n/a |
| no t2 by minute 20 | 0.35 | 0.24 | - | worse, within noise (54% of resamples) |
| frozen minutes | 0.88 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 2.15 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.07 | 0.00 | 0.00 | worse, within noise (81% of resamples) |
| mex lost to ticks by 10 min | 1.85 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 11.22 | 2.96 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.73 | -10.87 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.91 | - | - | n/a |
| lost per killed | 3.24 | 0.41 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.40 | -0.06 | - | ok |
| bare-hands minutes | 0.85 | 0.03 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.22 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 13.65 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.48 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.61 | - | - | n/a |
| buildings killed unanswered | 0.16 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.13 | 0.27 | - | ok |
| minutes without a land lab | 0.94 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -770.00 | -2280.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.60 | -13.74 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.86 | - | 0.00 | n/a |
| wiped bomber runs | 0.40 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.83 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.33 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.75 | 0.84 | - | ok |
| air kills worth less than the plane | 0.79 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.37 | 0.36 | 0.00 | ok, short of aim |
| ground given up share | 0.19 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.15 | -1.56 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.36 | 0.00 | 0.00 | worse, within noise (88% of resamples) |
| first gantry order minute | 30.00 | 32.00 | - | ok |
| ground cleared then not built on | 0.15 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.70 | - | ok |
| army share (neg) | 0.46 | 0.36 | - | ok |
| share of the game stalled on energy | 0.62 | 0.48 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.54 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -3.14 | -3.96 | - | FAIL (worse than release, 97% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 9.37 | - | - | n/a |
| heaviest units standing idle, longest min | 0.28 | 0.64 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.50 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.30 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | 0.00 | - | - | n/a |
| large sites open, seconds of income | 54.24 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 1.04 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.25 | -7.08 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.31 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 366.67 | 544.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.19 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 16 games (80 of our seats, 80 release seats); 18 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
