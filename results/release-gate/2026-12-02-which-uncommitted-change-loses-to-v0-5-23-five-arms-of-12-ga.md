<!-- meta {"date": "2026-12-02", "topic": "release-gate", "title": "Which uncommitted change loses to v0.5.23: five arms of 12 games", "games": 60, "W": 27, "L": 30, "w": 1, "l": 2, "inc20": 0.95, "verdict": "Release script on the development DLL 6-6 (the DLL is not the cause). Plus water and standout 5-6. Plus water and team lab 6-6. Plus team lab and the extractor-upgrade crew 6-5. Plus the pad pricing group alone (facqueue, want_plant, want_assist, execute, the pad block of production) 4-7; with the full copy's 3-9 that group is 7-16 over 24 games and is left out of the candidate. Arms were staged by overlaying files on the lane's deployed script (scratch bisect_arm.py), not by a deploy."} -->
# Which uncommitted change loses to v0.5.23: five arms of 12 games

- **Date:** 2026-12-02
- **Topic:** release-gate
- **Purpose:** The development copy lost the head-to-head 3-9. Each arm is v0.5.23's script on the development DLL plus one group of the uncommitted changes, 12 games on Comet Catcher at +50, Armada and Cortex
- **Result:** 60 games: won 27, lost 30, timeouts ahead 1, behind 2; income at 20 min x0.95 ours/theirs
- **Verdict:** Release script on the development DLL 6-6 (the DLL is not the cause). Plus water and standout 5-6. Plus water and team lab 6-6. Plus team lab and the extractor-upgrade crew 6-5. Plus the pad pricing group alone (facqueue, want_plant, want_assist, execute, the pad block of production) 4-7; with the full copy's 3-9 that group is 7-16 over 24 games and is left out of the candidate. Arms were staged by overlaying files on the lane's deployed script (scratch bisect_arm.py), not by a deploy.
- **Ours:** Apexrel520-lane-rel520
- **Opponents:** Apex-v0.5.23
- **Code:** Apex-v0.5.23 = `d3bfae73d3+48ed861f3b3c` (60 games); Apexrel520-lane-rel520 = `ea68e61340+ae0e8fbf061d` (60 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** tournaments\20261202-025022-bis-none-arm, tournaments\20261202-025557-bis-none-cor, tournaments\20261202-030911-bis-watermin-arm, tournaments\20261202-031753-bis-watermin-cor, tournaments\20261202-032449-bis-team-arm, tournaments\20261202-033351-bis-team-cor, tournaments\20261202-034321-bis-pad-arm, tournaments\20261202-035101-bis-pad-cor, tournaments\20261202-035927-bis-teamgov-arm, tournaments\20261202-040712-bis-teamgov-cor
- **Command (first game):** `run_match.py --a Apexrel520:lane-rel520 --b Apex:v0.5.23 --map Comet Catcher Remake 1.8 --minutes 40 --seed 839815705 --out C:\Users\apexe\WebstormProjects\bar-ai\tournaments\20261202-025022-bis-none-arm\matches\t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\runtime\engine-w0-15564 --per-side 1 --replay --boxes lr --handicap 50 --sides Armada,Armada --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 839815705 | 0 | L | 9.97 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025022-bis-none-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 1 | Comet Catcher Remake 1.8 | Armada | 839815705 | 1 | L | 10.5 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025022-bis-none-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 2 | Comet Catcher Remake 1.8 | Armada | 839815706 | 0 | L | 28.83 | x1.05 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025022-bis-none-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 3 | Comet Catcher Remake 1.8 | Armada | 839815706 | 1 | L | 30.16 | x0.77 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025022-bis-none-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 4 | Comet Catcher Remake 1.8 | Armada | 839815707 | 0 | W | 18.51 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025022-bis-none-arm/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 5 | Comet Catcher Remake 1.8 | Armada | 839815707 | 1 | W | 6.41 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025022-bis-none-arm/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 6 | Comet Catcher Remake 1.8 | Cortex | 1002390996 | 0 | W | 30.92 | x1.54 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025557-bis-none-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 7 | Comet Catcher Remake 1.8 | Cortex | 1002390996 | 1 | W | 8.85 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025557-bis-none-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 1002390997 | 0 | W | 26.52 | x2.10 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025557-bis-none-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 1002390997 | 1 | L | 28.98 | x0.58 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025557-bis-none-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 10 | Comet Catcher Remake 1.8 | Cortex | 1002390998 | 0 | W | 23.16 | x10.88 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025557-bis-none-cor/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 11 | Comet Catcher Remake 1.8 | Cortex | 1002390998 | 1 | L | 19.36 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-025557-bis-none-cor/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 12 | Comet Catcher Remake 1.8 | Armada | 410817247 | 0 | W | 14.01 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-030911-bis-watermin-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 13 | Comet Catcher Remake 1.8 | Armada | 410817247 | 1 | L | 28.94 | x0.45 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-030911-bis-watermin-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 14 | Comet Catcher Remake 1.8 | Armada | 410817248 | 0 | L | 10.52 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-030911-bis-watermin-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 15 | Comet Catcher Remake 1.8 | Armada | 410817248 | 1 | l | 40.0 | x0.99 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-030911-bis-watermin-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 16 | Comet Catcher Remake 1.8 | Armada | 410817249 | 0 | W | 32.21 | x0.75 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-030911-bis-watermin-arm/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 17 | Comet Catcher Remake 1.8 | Armada | 410817249 | 1 | L | 21.97 | x0.02 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-030911-bis-watermin-arm/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 18 | Comet Catcher Remake 1.8 | Cortex | 614509546 | 0 | W | 30.2 | x2.12 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-031753-bis-watermin-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 19 | Comet Catcher Remake 1.8 | Cortex | 614509546 | 1 | L | 28.56 | x0.64 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-031753-bis-watermin-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 20 | Comet Catcher Remake 1.8 | Cortex | 614509547 | 0 | W | 18.31 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-031753-bis-watermin-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 21 | Comet Catcher Remake 1.8 | Cortex | 614509547 | 1 | L | 22.6 | x0.11 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-031753-bis-watermin-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 22 | Comet Catcher Remake 1.8 | Cortex | 614509548 | 0 | W | 22.4 | x9.19 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-031753-bis-watermin-cor/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 23 | Comet Catcher Remake 1.8 | Cortex | 614509548 | 1 | L | 8.62 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-031753-bis-watermin-cor/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 24 | Comet Catcher Remake 1.8 | Armada | 913037416 | 0 | L | 25.31 | x1.71 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-032449-bis-team-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 25 | Comet Catcher Remake 1.8 | Armada | 913037416 | 1 | L | 21.88 | x0.15 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-032449-bis-team-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 26 | Comet Catcher Remake 1.8 | Armada | 913037417 | 0 | W | 28.26 | x2.10 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-032449-bis-team-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 27 | Comet Catcher Remake 1.8 | Armada | 913037417 | 1 | L | 30.24 | x0.53 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-032449-bis-team-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 28 | Comet Catcher Remake 1.8 | Armada | 913037418 | 0 | W | 24.23 | x6.42 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-032449-bis-team-arm/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 29 | Comet Catcher Remake 1.8 | Armada | 913037418 | 1 | L | 24.62 | x0.55 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-032449-bis-team-arm/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 30 | Comet Catcher Remake 1.8 | Cortex | 341629186 | 0 | W | 19.46 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-033351-bis-team-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 31 | Comet Catcher Remake 1.8 | Cortex | 341629186 | 1 | L | 34.84 | x1.26 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-033351-bis-team-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 32 | Comet Catcher Remake 1.8 | Cortex | 341629187 | 0 | W | 33.26 | x0.82 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-033351-bis-team-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 33 | Comet Catcher Remake 1.8 | Cortex | 341629187 | 1 | W | 21.95 | x12.29 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-033351-bis-team-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 34 | Comet Catcher Remake 1.8 | Cortex | 341629188 | 0 | L | 30.29 | x0.91 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-033351-bis-team-cor/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 35 | Comet Catcher Remake 1.8 | Cortex | 341629188 | 1 | W | 27.69 | x8.65 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-033351-bis-team-cor/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 36 | Comet Catcher Remake 1.8 | Armada | 965168455 | 0 | L | 13.83 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-034321-bis-pad-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 37 | Comet Catcher Remake 1.8 | Armada | 965168455 | 1 | W | 18.12 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-034321-bis-pad-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 38 | Comet Catcher Remake 1.8 | Armada | 965168456 | 0 | w | 40.0 | x1.29 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-034321-bis-pad-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 39 | Comet Catcher Remake 1.8 | Armada | 965168456 | 1 | L | 20.44 | x0.05 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-034321-bis-pad-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 40 | Comet Catcher Remake 1.8 | Armada | 965168457 | 0 | L | 13.31 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-034321-bis-pad-arm/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 41 | Comet Catcher Remake 1.8 | Armada | 965168457 | 1 | L | 20.65 | x0.14 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-034321-bis-pad-arm/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 42 | Comet Catcher Remake 1.8 | Cortex | 471033454 | 0 | W | 5.5 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035101-bis-pad-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 43 | Comet Catcher Remake 1.8 | Cortex | 471033454 | 1 | L | 25.6 | x0.41 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035101-bis-pad-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 44 | Comet Catcher Remake 1.8 | Cortex | 471033455 | 0 | W | 25.06 | x1.78 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035101-bis-pad-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 45 | Comet Catcher Remake 1.8 | Cortex | 471033455 | 1 | L | 32.1 | x0.51 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035101-bis-pad-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 46 | Comet Catcher Remake 1.8 | Cortex | 471033456 | 0 | W | 14.36 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035101-bis-pad-cor/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 47 | Comet Catcher Remake 1.8 | Cortex | 471033456 | 1 | L | 34.59 | x0.69 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035101-bis-pad-cor/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 48 | Comet Catcher Remake 1.8 | Armada | 411453160 | 0 | L | 16.97 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035927-bis-teamgov-arm/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 49 | Comet Catcher Remake 1.8 | Armada | 411453160 | 1 | W | 21.2 | x3.01 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035927-bis-teamgov-arm/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 50 | Comet Catcher Remake 1.8 | Armada | 411453161 | 0 | L | 26.5 | x0.91 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035927-bis-teamgov-arm/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 51 | Comet Catcher Remake 1.8 | Armada | 411453161 | 1 | L | 24.95 | x0.43 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035927-bis-teamgov-arm/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 52 | Comet Catcher Remake 1.8 | Armada | 411453162 | 0 | W | 30.48 | x1.58 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035927-bis-teamgov-arm/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 53 | Comet Catcher Remake 1.8 | Armada | 411453162 | 1 | L | 16.38 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-035927-bis-teamgov-arm/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 54 | Comet Catcher Remake 1.8 | Cortex | 936085985 | 0 | W | 4.95 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-040712-bis-teamgov-cor/matches/t000-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 55 | Comet Catcher Remake 1.8 | Cortex | 936085985 | 1 | W | 11.59 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-040712-bis-teamgov-cor/matches/t001-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 56 | Comet Catcher Remake 1.8 | Cortex | 936085986 | 0 | W | 23.86 | x5.47 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-040712-bis-teamgov-cor/matches/t002-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 57 | Comet Catcher Remake 1.8 | Cortex | 936085986 | 1 | L | 22.55 | x0.27 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-040712-bis-teamgov-cor/matches/t003-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |
| 58 | Comet Catcher Remake 1.8 | Cortex | 936085987 | 0 | W | 6.15 | - | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-040712-bis-teamgov-cor/matches/t004-Apexrel520_lane-rel520_vs_Apex_v0.5.23-Comet_Catcher_Remake_1.8` |
| 59 | Comet Catcher Remake 1.8 | Cortex | 936085987 | 1 | l | 40.0 | x1.18 | d3bfae73d3+48ed861f3b3c, ea68e61340+ae0e8fbf061d | `tournaments/20261202-040712-bis-teamgov-cor/matches/t005-Apex_v0.5.23_vs_Apexrel520_lane-rel520-Comet_Catcher_Remake_1.8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.31 | 2.68 | - | worse, within noise (64% of resamples) |
| t2->4th moho (min) | 6.18 | 5.85 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.39 | 0.31 | 0.00 | ok, short of aim |
| adv plant frame x | 2.77 | 2.44 | 1.50 | ok, short of aim |
| near-done /10k built | 0.28 | 0.25 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 2.43 | 2.16 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.14 | 0.23 | 0.00 | ok, short of aim |
| base lost /covered min | 131.45 | 40.00 | 0.00 | ok, short of aim |
| oldest plant order min | 1.72 | 1.72 | - | ok |
| no t2 by minute 20 | 0.08 | 0.03 | - | ok |
| frozen minutes | 0.37 | 0.17 | 0.00 | ok, short of aim |
| com minutes on their half | 1.82 | 1.07 | - | worse, within noise (78% of resamples) |
| com lost on their half | 0.10 | 0.08 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.13 | 0.65 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 13.04 | 11.81 | 0.00 | worse, within noise (64% of resamples) |
| their mex killed /10min (neg) | -15.57 | -15.83 | - | ok |
| their army / ours, 8-12 min | 2.40 | 2.49 | - | ok |
| lost per killed | 1.54 | 0.86 | - | worse, within noise (66% of resamples) |
| reclaimed / killed (neg) | -0.13 | -0.12 | - | ok |
| bare-hands minutes | 0.53 | 0.23 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -5.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.30 | - | ok |
| army joins fights late | 0.27 | 0.28 | - | ok |
| buildings killed with the commander away | 0.74 | 0.72 | - | ok |
| buildings killed unanswered | 0.20 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.21 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.20 | 0.21 | - | ok |
| minutes without a land lab | 0.21 | 0.27 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -890.00 | -910.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.07 | -9.35 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.19 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.03 | 0.00 | ok |
| minutes without a converter | 0.54 | 0.68 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.53 | 0.53 | 0.00 | ok, short of aim |
| runs turned back | 0.08 | 0.10 | 0.00 | ok, short of aim |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.05 | 0.00 | ok |
| army stuck /10min/1k army | 6.89 | 5.96 | 0.00 | ok, short of aim |
| ground given up share | 0.31 | 0.28 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.73 | -1.74 | - | ok |
| army share (neg) | 0.44 | 0.42 | - | ok |
| share of the game stalled on energy | 0.46 | 0.44 | - | ok |
| share of the game stalled on metal | 0.09 | 0.09 | - | ok |
| -log income at 20 | -5.03 | -5.13 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.10 | 0.07 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| long-range cannons after the first (neg) | -0.38 | -0.12 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **PASS** over 6 games (60 of our seats, 60 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
