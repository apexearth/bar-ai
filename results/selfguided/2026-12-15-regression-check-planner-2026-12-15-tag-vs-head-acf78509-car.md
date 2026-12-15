<!-- meta {"date": "2026-12-15", "topic": "selfguided", "title": "regression check: planner-2026-12-15 tag vs HEAD acf78509, Carrot vs v0.5.28 and Red Comet vs v0.5.23", "games": 48, "W": 2, "L": 16, "w": 10, "l": 20, "inc20": 0.43, "verdict": "No regression found. Carrot +0 vs v0.5.28: tag 0.27 se 0.07, HEAD 0.20 se 0.07, log2 income@20 -1.21 vs -0.72. Red Comet +0 vs v0.5.23: tag 0.16 se 0.09, HEAD 0.27 se 0.12, log2 income@20 -1.13 vs -0.98. Neither build beats the releases on these scenarios."} -->
# regression check: planner-2026-12-15 tag vs HEAD acf78509, Carrot vs v0.5.28 and Red Comet vs v0.5.23

- **Date:** 2026-12-15
- **Topic:** selfguided
- **Purpose:** Paired check that tonight's commits did not regress the tag build: same seeds, both seats, tag scripts on lane-plant, HEAD on lane-nano, run side by side
- **Result:** 48 games: won 2, lost 16, timeouts ahead 10, behind 20; income at 20 min x0.43 ours/theirs
- **Verdict:** No regression found. Carrot +0 vs v0.5.28: tag 0.27 se 0.07, HEAD 0.20 se 0.07, log2 income@20 -1.21 vs -0.72. Red Comet +0 vs v0.5.23: tag 0.16 se 0.09, HEAD 0.27 se 0.12, log2 income@20 -1.13 vs -0.98. Neither build beats the releases on these scenarios.
- **Game build tested:** test-32189-2da8472 (48 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.23-standard, Apex-v0.5.28-standard
- **Code:** Apex-v0.5.23-standard = `d3bfae73d3+48ed861f3b3c` (24 games); Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (24 games); Apexnano-lane-nano-standard = `f6af61d5ae+16eae5016402` (24 games); Apexplant-lane-plant-standard = `f6af61d5ae+16eae5016402` (24 games)
- **Maps:** Carrot Mountains v2.0, Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Carrot Mountains v2.0 --minutes 25 --handicap 0 --seed 8911 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | 8911 | 0 | w | 25.0 | x1.66 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-175500-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Carrot Mountains v2.0 | Armada | 8911 | 1 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-175818-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 2 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x1.60 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-180127-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.37 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-180438-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 4 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x0.43 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-180746-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.08 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-181111-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 6 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.82 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-181353-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Carrot Mountains v2.0 | Armada | 8914 | 1 | w | 25.0 | x0.52 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-181656-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 8 | Carrot Mountains v2.0 | Armada | 8915 | 0 | l | 25.0 | x0.97 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-182000-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Carrot Mountains v2.0 | Armada | 8915 | 1 | L | 18.86 | - | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-182305-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 10 | Carrot Mountains v2.0 | Armada | 8916 | 0 | L | 21.93 | x0.09 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-182504-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Armada | 8916 | 1 | w | 25.0 | x0.95 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-182745-Apex-v0.5.28-standard_vs_Apexplant-lane-plant-standard` |
| 12 | Red Comet Remake 1.8 | Armada | 8921 | 0 | L | 11.29 | - | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183207-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 13 | Red Comet Remake 1.8 | Armada | 8921 | 1 | L | 24.73 | x0.26 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183317-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 14 | Red Comet Remake 1.8 | Armada | 8922 | 0 | l | 30.0 | x0.73 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183523-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 15 | Red Comet Remake 1.8 | Armada | 8922 | 1 | L | 26.63 | x0.25 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183754-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 16 | Red Comet Remake 1.8 | Armada | 8923 | 0 | W | 20.83 | x23.60 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184002-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 17 | Red Comet Remake 1.8 | Armada | 8923 | 1 | l | 30.0 | x0.11 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184142-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 18 | Red Comet Remake 1.8 | Armada | 8924 | 0 | L | 22.94 | x0.10 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184416-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 19 | Red Comet Remake 1.8 | Armada | 8924 | 1 | w | 30.0 | x1.27 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184609-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 20 | Red Comet Remake 1.8 | Armada | 8925 | 0 | l | 30.0 | x0.44 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184831-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 21 | Red Comet Remake 1.8 | Armada | 8925 | 1 | L | 16.95 | - | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-185103-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 22 | Red Comet Remake 1.8 | Armada | 8926 | 0 | L | 19.9 | - | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-185228-Apexplant-lane-plant-standard_vs_Apex-v0.5.23-standard` |
| 23 | Red Comet Remake 1.8 | Armada | 8926 | 1 | l | 30.0 | x0.38 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-185406-Apex-v0.5.23-standard_vs_Apexplant-lane-plant-standard` |
| 24 | Carrot Mountains v2.0 | Armada | 8911 | 0 | l | 25.0 | x0.65 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-175406-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 25 | Carrot Mountains v2.0 | Armada | 8911 | 1 | w | 25.0 | x0.84 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-175657-Apex-v0.5.28-standard_vs_Apexnano-lane-nano-standard` |
| 26 | Carrot Mountains v2.0 | Armada | 8912 | 0 | w | 25.0 | x0.56 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-175949-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 27 | Carrot Mountains v2.0 | Armada | 8912 | 1 | l | 25.0 | x0.48 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-180321-Apex-v0.5.28-standard_vs_Apexnano-lane-nano-standard` |
| 28 | Carrot Mountains v2.0 | Armada | 8913 | 0 | l | 25.0 | x1.80 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-180627-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 29 | Carrot Mountains v2.0 | Armada | 8913 | 1 | l | 25.0 | x0.27 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-180952-Apex-v0.5.28-standard_vs_Apexnano-lane-nano-standard` |
| 30 | Carrot Mountains v2.0 | Armada | 8914 | 0 | l | 25.0 | x0.50 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-181256-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 31 | Carrot Mountains v2.0 | Armada | 8914 | 1 | L | 21.05 | x0.23 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-181611-Apex-v0.5.28-standard_vs_Apexnano-lane-nano-standard` |
| 32 | Carrot Mountains v2.0 | Armada | 8915 | 0 | l | 25.0 | x0.02 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-181832-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 33 | Carrot Mountains v2.0 | Armada | 8915 | 1 | l | 25.0 | x1.23 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-182111-Apex-v0.5.28-standard_vs_Apexnano-lane-nano-standard` |
| 34 | Carrot Mountains v2.0 | Armada | 8916 | 0 | l | 25.0 | x0.65 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-182426-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 35 | Carrot Mountains v2.0 | Armada | 8916 | 1 | l | 25.0 | x0.26 | 3808f5663a+9d4856ba76ea, f6af61d5ae+16eae5016402 | `matches/20261215-182745-Apex-v0.5.28-standard_vs_Apexnano-lane-nano-standard` |
| 36 | Red Comet Remake 1.8 | Armada | 8921 | 0 | w | 30.0 | x1.00 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183208-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 37 | Red Comet Remake 1.8 | Armada | 8921 | 1 | L | 23.42 | x0.08 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183451-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 38 | Red Comet Remake 1.8 | Armada | 8922 | 0 | w | 30.0 | x2.28 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183649-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 39 | Red Comet Remake 1.8 | Armada | 8922 | 1 | w | 30.0 | x0.79 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-183924-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 40 | Red Comet Remake 1.8 | Armada | 8923 | 0 | W | 16.08 | - | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184157-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 41 | Red Comet Remake 1.8 | Armada | 8923 | 1 | l | 30.0 | x2.50 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184325-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 42 | Red Comet Remake 1.8 | Armada | 8924 | 0 | L | 29.77 | x0.27 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184601-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 43 | Red Comet Remake 1.8 | Armada | 8924 | 1 | L | 27.5 | x0.84 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-184835-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 44 | Red Comet Remake 1.8 | Armada | 8925 | 0 | L | 20.72 | x0.03 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-185049-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 45 | Red Comet Remake 1.8 | Armada | 8925 | 1 | L | 21.29 | x0.05 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-185228-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |
| 46 | Red Comet Remake 1.8 | Armada | 8926 | 0 | L | 16.91 | - | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-185818-Apexnano-lane-nano-standard_vs_Apex-v0.5.23-standard` |
| 47 | Red Comet Remake 1.8 | Armada | 8926 | 1 | L | 29.47 | x0.05 | d3bfae73d3+48ed861f3b3c, f6af61d5ae+16eae5016402 | `matches/20261215-185944-Apex-v0.5.23-standard_vs_Apexnano-lane-nano-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.50 | 3.62 | - | ok |
| t2->4th moho (min) | 5.07 | 6.34 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.41 | 0.00 | worse, within noise (84% of resamples) |
| -income at T2 start | -26.41 | -39.43 | - | FAIL (worse than release, 94% of resamples) |
| adv plant frame x | - | 1.58 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.30 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.80 | 0.00 | ok |
| lone t2 con minutes | 0.31 | 0.18 | 0.00 | ok, short of aim |
| base lost /covered min | 56.50 | 38.52 | 0.00 | ok, short of aim |
| oldest plant order min | 2.43 | 2.18 | - | ok |
| no t2 by minute 20 | 0.40 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 0.17 | 0.04 | 0.00 | ok, short of aim |
| com minutes on their half | 0.84 | 1.26 | - | ok |
| com lost on their half | 0.04 | 0.04 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 1.60 | 2.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.53 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.71 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.08 | 0.05 | - | ok |
| second advanced plant framed before the first stood | 0.32 | 0.13 | 0.00 | worse, within noise (84% of resamples) |
| no anti-air standing when enemy air came | 0.14 | 0.33 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.02 | 2.31 | - | ok |
| metal in ground guns at home by minute 5 | 91.15 | 230.21 | - | ok |
| radars and ground guns standing by minute 2 | 0.46 | 1.17 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -423.75 | -423.85 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.19 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.42 | 0.23 | - | worse, within noise (71% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.18 | 0.07 | 0.00 | worse, within noise (58% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.12 | - | ok |
| constructors owed an escort that hold one (neg) | -0.51 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.79 | 0.09 | 0.00 | FAIL (worse than release, 90% of resamples) |
| seconds a fusion takes to build | 188.36 | 149.51 | - | worse, within noise (60% of resamples) |
| economy metal with no gun reaching it | 0.31 | 0.22 | - | ok |
| gun metal guarding less than its cost | 0.43 | 0.57 | - | ok |
| raider repeat kills /10min | 13.65 | 6.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -9.33 | -15.43 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.48 | 0.79 | - | ok |
| lost per killed | 2.53 | 0.85 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.15 | - | ok |
| bare-hands minutes | 0.38 | 0.25 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.50 | -4.50 | - | worse, within noise (74% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.37 | - | ok |
| army joins fights late | 0.24 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 6.21 | 9.28 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.52 | 3.00 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.73 | 0.85 | - | ok |
| buildings killed unanswered | 0.13 | 0.21 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.03 | - | ok |
| minutes without a land lab | 0.09 | 0.30 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 8.25 | 8.06 | - | ok |
| army when the advanced lab starts (neg) | -1800.00 | -1845.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.14 | -11.10 | - | worse, within noise (56% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.17 | 9.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.25 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.75 | 1.71 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.27 | 1.77 | - | worse, within noise (49% of resamples) |
| defence under half its target while buildings die | 0.42 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.04 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 1.20 | 0.58 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.35 | 0.35 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.07 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.49 | 7.39 | 0.00 | FAIL (worse than release, 95% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 1.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.69 | 0.52 | - | FAIL (worse than release, 95% of resamples) |
| air kills worth less than the plane | 0.70 | 0.61 | - | worse, within noise (76% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.45 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.30 | 0.22 | 0.00 | worse, within noise (56% of resamples) |
| ground given up share | 0.31 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.33 | -1.26 | - | ok |
| advanced lab copies before the gantry | 0.04 | 1.28 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.19 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.71 | - | ok |
| army share (neg) | 0.49 | 0.42 | - | ok |
| share of the game stalled on energy | 0.43 | 0.33 | - | FAIL (worse than release, 93% of resamples) |
| share of the first 4 minutes stalled on energy | 0.44 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.32 | 0.26 | - | worse, within noise (62% of resamples) |
| -log income at 20 | -4.15 | -5.00 | - | FAIL (worse than release, 99% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 10.30 | 5.80 | - | FAIL (worse than release, 96% of resamples) |
| heaviest units standing idle, longest min | - | 1.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.64 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.15 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.08 | 0.58 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.80 | 38.96 | - | ok |
| same costly building started again unpaid /10min | 0.54 | 1.17 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.76 | -4.31 | - | FAIL (worse than release, 99% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 890.00 | 880.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.21 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (22)** over 48 games (48 of our seats, 48 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
