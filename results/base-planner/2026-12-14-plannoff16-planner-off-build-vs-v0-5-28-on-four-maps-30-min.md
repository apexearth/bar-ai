<!-- meta {"date": "2026-12-14", "topic": "base-planner", "title": "plannoff16: planner-off build vs v0.5.28 on four maps, 30 min", "games": 64, "W": 18, "L": 14, "w": 19, "l": 12, "inc20": 1.19, "verdict": "64 games (16 per map, more than meant): 18-14 decided, 56%, CI 39-72% (noise). Comet 7-1, Glacier 7-5, Altair 4-7, Carrot 0-1 with 15 timeouts."} -->
# plannoff16: planner-off build vs v0.5.28 on four maps, 30 min

- **Date:** 2026-12-14
- **Topic:** base-planner
- **Purpose:** Does the planner-off build's Carrot economy lead hold on other maps
- **Result:** 64 games: won 18, lost 14, timeouts ahead 19, behind 12; income at 20 min x1.19 ours/theirs
- **Verdict:** 64 games (16 per map, more than meant): 18-14 decided, 56%, CI 39-72% (noise). Comet 7-1, Glacier 7-5, Altair 4-7, Carrot 0-1 with 15 timeouts.
- **Game build tested:** test-32189-2da8472 (64 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (64 games); Apexplant-lane-plant-standard = `7f1d6f0942+5092ee250eb5` (64 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2
- **Sides:** Armada; **bonus:** 50; **time cap:** 30 min
- **Runs:** tournaments\20261214-144316-plannoff16
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 30 --seed 9411 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261214-144316-plannoff16\matches\t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-11932 --per-side 1 --replay --handicap 50 --sides Armada,Armada --ai-option apex_planner=0`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 9411 | 0 | w | 30.0 | x2.56 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t000-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 1 | Carrot Mountains v2.0 | Armada | 9411 | 1 | l | 30.0 | x0.76 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t001-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 2 | Carrot Mountains v2.0 | Armada | 9412 | 0 | w | 30.0 | x1.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t002-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 3 | Carrot Mountains v2.0 | Armada | 9412 | 1 | l | 30.0 | x0.90 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t003-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 4 | Carrot Mountains v2.0 | Armada | 9413 | 0 | w | 30.0 | x1.71 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t004-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 5 | Carrot Mountains v2.0 | Armada | 9413 | 1 | w | 30.0 | x1.60 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t005-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 6 | Carrot Mountains v2.0 | Armada | 9414 | 0 | w | 30.0 | x1.42 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t006-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 7 | Carrot Mountains v2.0 | Armada | 9414 | 1 | l | 30.0 | x1.15 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t007-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 8 | Carrot Mountains v2.0 | Armada | 9415 | 0 | w | 30.0 | x1.55 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t008-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 9 | Carrot Mountains v2.0 | Armada | 9415 | 1 | l | 30.0 | x0.75 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t009-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 10 | Carrot Mountains v2.0 | Armada | 9416 | 0 | w | 30.0 | x2.07 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t010-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 11 | Carrot Mountains v2.0 | Armada | 9416 | 1 | L | 10.63 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t011-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 12 | Carrot Mountains v2.0 | Armada | 9417 | 0 | - | 30.0 | x2.68 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t012-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 13 | Carrot Mountains v2.0 | Armada | 9417 | 1 | w | 30.0 | x0.79 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t013-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 14 | Carrot Mountains v2.0 | Armada | 9418 | 0 | w | 30.0 | x2.04 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t014-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Carrot_Mountains_v2.0` |
| 15 | Carrot Mountains v2.0 | Armada | 9418 | 1 | w | 30.0 | x1.12 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t015-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Carrot_Mountains_v2.0` |
| 16 | Comet Catcher Remake 1.8 | Armada | 10411 | 0 | L | 24.68 | x0.26 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t016-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 17 | Comet Catcher Remake 1.8 | Armada | 10411 | 1 | l | 30.0 | x0.55 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t017-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 18 | Comet Catcher Remake 1.8 | Armada | 10412 | 0 | l | 30.0 | x0.92 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t018-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 19 | Comet Catcher Remake 1.8 | Armada | 10412 | 1 | W | 24.38 | x1.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t019-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 20 | Comet Catcher Remake 1.8 | Armada | 10413 | 0 | W | 24.5 | x2.80 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t020-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Armada | 10413 | 1 | W | 27.06 | x2.91 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t021-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Armada | 10414 | 0 | w | 30.0 | x2.70 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t022-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Armada | 10414 | 1 | l | 30.0 | x0.59 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t023-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 24 | Comet Catcher Remake 1.8 | Armada | 10415 | 0 | l | 30.0 | x0.41 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t024-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 25 | Comet Catcher Remake 1.8 | Armada | 10415 | 1 | W | 28.64 | x1.35 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t025-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 26 | Comet Catcher Remake 1.8 | Armada | 10416 | 0 | W | 20.79 | x8.13 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t026-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 27 | Comet Catcher Remake 1.8 | Armada | 10416 | 1 | W | 23.75 | x3.61 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t027-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 28 | Comet Catcher Remake 1.8 | Armada | 10417 | 0 | l | 30.0 | x0.58 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t028-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 29 | Comet Catcher Remake 1.8 | Armada | 10417 | 1 | W | 27.05 | x1.71 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t029-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 30 | Comet Catcher Remake 1.8 | Armada | 10418 | 0 | w | 30.0 | x1.97 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t030-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Comet_Catcher_Remake_1.8` |
| 31 | Comet Catcher Remake 1.8 | Armada | 10418 | 1 | l | 30.0 | x0.89 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t031-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Comet_Catcher_Remake_1.8` |
| 32 | Glacier Pass 1.2 | Armada | 11411 | 0 | l | 30.0 | x0.74 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t032-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 33 | Glacier Pass 1.2 | Armada | 11411 | 1 | L | 18.12 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t033-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 34 | Glacier Pass 1.2 | Armada | 11412 | 0 | w | 30.0 | x1.16 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t034-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 35 | Glacier Pass 1.2 | Armada | 11412 | 1 | W | 23.21 | x3.22 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t035-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 36 | Glacier Pass 1.2 | Armada | 11413 | 0 | L | 24.07 | x0.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t036-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 37 | Glacier Pass 1.2 | Armada | 11413 | 1 | L | 25.7 | x0.35 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t037-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 38 | Glacier Pass 1.2 | Armada | 11414 | 0 | w | 30.0 | x1.66 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t038-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 39 | Glacier Pass 1.2 | Armada | 11414 | 1 | L | 22.78 | x0.57 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t039-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 40 | Glacier Pass 1.2 | Armada | 11415 | 0 | W | 25.68 | x80.96 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t040-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 41 | Glacier Pass 1.2 | Armada | 11415 | 1 | W | 17.17 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t041-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 42 | Glacier Pass 1.2 | Armada | 11416 | 0 | W | 10.35 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t042-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 43 | Glacier Pass 1.2 | Armada | 11416 | 1 | w | 30.0 | x2.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t043-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 44 | Glacier Pass 1.2 | Armada | 11417 | 0 | W | 14.76 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t044-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 45 | Glacier Pass 1.2 | Armada | 11417 | 1 | L | 20.19 | x0.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t045-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 46 | Glacier Pass 1.2 | Armada | 11418 | 0 | W | 26.44 | x6.50 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t046-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Glacier_Pass` |
| 47 | Glacier Pass 1.2 | Armada | 11418 | 1 | W | 22.89 | x3.88 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t047-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Glacier_Pass` |
| 48 | Altair_Crossing_V4.1 | Armada | 12411 | 0 | w | 30.0 | x1.19 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t048-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 49 | Altair_Crossing_V4.1 | Armada | 12411 | 1 | L | 11.59 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t049-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |
| 50 | Altair_Crossing_V4.1 | Armada | 12412 | 0 | L | 13.63 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t050-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 51 | Altair_Crossing_V4.1 | Armada | 12412 | 1 | W | 28.37 | x1.33 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t051-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |
| 52 | Altair_Crossing_V4.1 | Armada | 12413 | 0 | W | 27.42 | x3.39 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t052-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 53 | Altair_Crossing_V4.1 | Armada | 12413 | 1 | W | 23.91 | x3.48 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t053-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |
| 54 | Altair_Crossing_V4.1 | Armada | 12414 | 0 | w | 30.0 | x1.30 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t054-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 55 | Altair_Crossing_V4.1 | Armada | 12414 | 1 | L | 18.43 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t055-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |
| 56 | Altair_Crossing_V4.1 | Armada | 12415 | 0 | l | 30.0 | x0.63 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t056-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 57 | Altair_Crossing_V4.1 | Armada | 12415 | 1 | L | 28.64 | x0.49 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t057-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |
| 58 | Altair_Crossing_V4.1 | Armada | 12416 | 0 | L | 18.89 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t058-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 59 | Altair_Crossing_V4.1 | Armada | 12416 | 1 | L | 17.68 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t059-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |
| 60 | Altair_Crossing_V4.1 | Armada | 12417 | 0 | W | 16.84 | - | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t060-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 61 | Altair_Crossing_V4.1 | Armada | 12417 | 1 | L | 20.7 | x0.02 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t061-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |
| 62 | Altair_Crossing_V4.1 | Armada | 12418 | 0 | w | 30.0 | x1.10 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t062-Apexplant_lane-plant_standard_vs_Apex_v0.5.28_standard-Altair_Crossing` |
| 63 | Altair_Crossing_V4.1 | Armada | 12418 | 1 | w | 30.0 | x0.93 | 3808f5663a+9d4856ba76ea, 7f1d6f0942+5092ee250eb5 | `tournaments/20261214-144316-plannoff16/matches/t063-Apex_v0.5.28_standard_vs_Apexplant_lane-plant_standard-Altair_Crossing` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.65 | 2.95 | - | ok |
| t2->4th moho (min) | 5.55 | 5.94 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.43 | 0.40 | 0.00 | ok, short of aim |
| -income at T2 start | -32.04 | -33.38 | - | ok |
| adv plant frame x | 1.90 | 1.63 | 1.50 | ok, short of aim |
| near-done /10k built | 0.17 | 0.20 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.22 | 0.63 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.34 | 0.37 | 0.00 | ok, short of aim |
| base lost /covered min | 43.47 | 83.57 | 0.00 | ok, short of aim |
| oldest plant order min | 2.65 | 2.52 | - | ok |
| no t2 by minute 20 | 0.02 | 0.04 | - | ok |
| frozen minutes | 0.06 | 0.06 | 0.00 | ok, short of aim |
| com minutes on their half | 0.66 | 0.74 | - | ok |
| com lost on their half | 0.02 | 0.06 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.92 | 0.64 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.17 | 0.13 | - | ok |
| outlying extractors with no turret | 0.23 | 0.20 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.04 | 0.04 | - | ok |
| second advanced plant framed before the first stood | 0.67 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| no anti-air standing when enemy air came | 0.07 | 0.19 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.77 | 1.95 | - | ok |
| anti-nukes short of their volley for a minute | 0.00 | 0.25 | 0.00 | ok |
| extractors short of the opponent at minute 5 | 0.80 | 0.59 | 0.00 | ok, short of aim |
| economy metal with no gun reaching it | 0.11 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.45 | 0.43 | - | ok |
| raider repeat kills /10min | 10.65 | 12.60 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -11.27 | -11.98 | - | ok |
| their army / ours, 8-12 min | 1.07 | 0.87 | - | ok |
| lost per killed | 1.06 | 1.60 | - | ok |
| reclaimed / killed (neg) | -0.12 | -0.14 | - | ok |
| bare-hands minutes | 0.16 | 0.12 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.34 | - | ok |
| army joins fights late | 0.29 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.88 | 14.62 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.30 | 3.88 | 0.00 | worse, within noise (68% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.77 | 0.77 | - | ok |
| buildings killed unanswered | 0.13 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.09 | - | ok |
| minutes without a land lab | 0.03 | 0.12 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -1235.00 | -1670.00 | - | worse, within noise (67% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.12 | -9.60 | - | worse, within noise (88% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 12.38 | 12.06 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.08 | 0.09 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 3.53 | 3.06 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.89 | 2.15 | - | worse, within noise (89% of resamples) |
| defence under half its target while buildings die | 0.21 | 0.14 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.27 | 0.17 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.33 | 0.30 | 0.00 | ok, short of aim |
| runs turned back | 0.04 | 0.00 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.12 | 5.59 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.24 | 0.46 | 0.00 | ok, short of aim |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.44 | 0.54 | - | ok |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.67 | 0.69 | - | ok |
| air kills worth less than the plane | 0.68 | 0.70 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.25 | 0.20 | 0.00 | worse, within noise (56% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.35 | 0.35 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.23 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.37 | -1.26 | - | ok |
| advanced lab copies before the gantry | 3.14 | 1.68 | 0.00 | FAIL (worse than release, 100% of resamples) |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.23 | 0.47 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.67 | - | ok |
| army share (neg) | 0.44 | 0.45 | - | ok |
| share of the game stalled on energy | 0.47 | 0.46 | - | ok |
| share of the first 4 minutes stalled on energy | 0.09 | 0.09 | - | ok |
| share of the game stalled on metal | 0.30 | 0.29 | - | ok |
| -log income at 20 | -5.23 | -4.90 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 6.48 | 5.46 | - | ok |
| heaviest units standing idle, longest min | 1.03 | 0.74 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.59 | 0.33 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 2.97 | 1.42 | 0.00 | FAIL (worse than release, 99% of resamples) |
| long-range cannons after the first (neg) | 0.00 | - | - | n/a |
| large sites open, seconds of income | 46.20 | 40.20 | - | ok |
| same costly building started again unpaid /10min | 1.60 | 1.35 | 0.00 | worse, within noise (47% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -6.40 | -5.53 | - | ok |
| largest unit type, share of army metal | 0.18 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1593.86 | 1600.60 | 0.00 | ok, short of aim |
| games won or ahead | 0.56 | 0.50 | - | ok |

Contract: **FAIL (3)** over 64 games (64 of our seats, 64 release seats); 40 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
