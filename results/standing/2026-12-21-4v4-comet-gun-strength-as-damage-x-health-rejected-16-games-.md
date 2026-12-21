<!-- meta {"date": "2026-12-21", "topic": "standing", "title": "4v4 Comet: gun strength as damage x health (rejected, 16 games, interleaved with 8 of HEAD)", "games": 16, "W": 0, "L": 0, "w": 0, "l": 16, "inc20": 0.38, "verdict": "HEAD on the new build: income ours/theirs at minute 20 0.57, 1.27, 0.54, 0.43, 0.47, 0.66, 0.14, 0.23 (mean 0.54). Strength, same rounds: 0.47, 0.55, 0.69, 0.37, 0.69, 0.45, 0.09, 0.21 (mean 0.44); earlier 8: mean 0.49. Punishers 6.6-6.9 a game (3.9), light towers 61-64% (67%), finished light towers lost 24-31 (32). Reverted. His 12-21: range and tier are the cost, not health."} -->
# 4v4 Comet: gun strength as damage x health (rejected, 16 games, interleaved with 8 of HEAD)

- **Date:** 2026-12-21
- **Topic:** standing
- **Purpose:** A gun stops what it kills before it dies: the planner's stop share (guards, front line, kept-stream pricing) read damage rate alone, so a Punisher (5.8 light towers of health) stopped 0.16 of a 740-metal wave to the light tower's 0.11. Strength became damage x health in the light tower's units. Also the new-build (32305) baseline: 8 games of 22000cf9 interleaved lane by lane.
- **Result:** 16 games: won 0, lost 0, timeouts ahead 0, behind 16; income at 20 min x0.38 ours/theirs
- **Verdict:** HEAD on the new build: income ours/theirs at minute 20 0.57, 1.27, 0.54, 0.43, 0.47, 0.66, 0.14, 0.23 (mean 0.54). Strength, same rounds: 0.47, 0.55, 0.69, 0.37, 0.69, 0.45, 0.09, 0.21 (mean 0.44); earlier 8: mean 0.49. Punishers 6.6-6.9 a game (3.9), light towers 61-64% (67%), finished light towers lost 24-31 (32). Reverted. His 12-21: range and tier are the cost, not health.
- **Game build tested:** test-32305-b6ea122 (16 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexnano-lane-nano-standard, Apexperf-lane-perf-standard, Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `1e299a7ca8+a678a2a63c44` (3 games); Apexnano-lane-nano-standard = `739a488960+a678a2a63c44` (1 games); Apexperf-lane-perf-standard = `1e299a7ca8+797a109333de` (1 games); Apexperf-lane-perf-standard = `1e299a7ca8+a678a2a63c44` (3 games); Apexplant-lane-plant-standard = `1e299a7ca8+797a109333de` (1 games); Apexplant-lane-plant-standard = `1e299a7ca8+a678a2a63c44` (3 games); Apexunlock-lane-unlock-standard = `1e299a7ca8+a678a2a63c44` (3 games); Apexunlock-lane-unlock-standard = `739a488960+a678a2a63c44` (1 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 20 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.45 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-171516-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.53 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-171524-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.68 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-173100-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.35 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-173052-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.60 | 1e299a7ca8+797a109333de, ? | `matches/20261221-174716-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.44 | 1e299a7ca8+797a109333de, ? | `matches/20261221-174724-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.09 | 739a488960+a678a2a63c44, ? | `matches/20261221-180201-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.18 | 739a488960+a678a2a63c44, ? | `matches/20261221-180152-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.70 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-164117-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.35 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-164053-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.57 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-164100-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 11 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.68 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-164109-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.27 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-165817-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.31 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-165752-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.26 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-165800-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 15 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.34 | 1e299a7ca8+a678a2a63c44, ? | `matches/20261221-165808-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.76 | 7.59 | - | ok |
| t2->4th moho (min) | 6.69 | 7.59 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | - | 0.00 | n/a |
| -income at T2 start | -28.60 | -32.04 | - | worse, within noise (55% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.33 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.44 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 13.33 | - | 0.00 | n/a |
| oldest plant order min | 2.60 | - | - | n/a |
| no t2 by minute 20 | 0.56 | - | - | n/a |
| frozen minutes | 0.22 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.48 | 0.00 | - | ok |
| com lost on their half | 0.05 | 0.00 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.09 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| commander about-turns, minutes 0-10 | 6.11 | 4.70 | - | worse, within noise (84% of resamples) |
| -commander forward share, min 4-10 | 0.02 | 0.08 | - | worse, within noise (76% of resamples) |
| their gun-minutes on our ground by 20 | 57.50 | 13.62 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 1.75 | 1.25 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 34.89 | - | - | n/a |
| mex lost to ticks by 10 min | 0.03 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.23 | 0.16 | - | ok |
| outlying extractors with no turret | 0.42 | 0.23 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 235.57 | - | - | n/a |
| second advanced plant framed before the first stood | 0.02 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.73 | 0.37 | 0.00 | worse, within noise (79% of resamples) |
| ground guns at home by minute 5 | 6.33 | 2.23 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 632.73 | 218.67 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 3.33 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -153.83 | -420.39 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.95 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 204.84 | 226.56 | - | ok |
| extractors short of the opponent at minute 5 | 3.44 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 51.58 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.28 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.74 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.83 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.45 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 1.20 | 0.00 | - | worse, within noise (78% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.36 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.52 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 694.30 | 76.17 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.46 | - | - | n/a |
| fusions short of the opponent at minute 20 | 2.11 | 0.28 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 277.93 | - | - | n/a |
| economy metal with no gun reaching it | 0.06 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.33 | 0.41 | - | ok |
| raider repeat kills /10min | 6.58 | 1.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.43 | -9.20 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.94 | - | - | n/a |
| lost per killed | 3.85 | 0.65 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.53 | -0.06 | - | ok |
| bare-hands minutes | 0.09 | 0.09 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.62 | 0.56 | - | worse, within noise (50% of resamples) |
| army joins fights late | 0.24 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 27.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.28 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.75 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.15 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.84 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.75 | 0.55 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.29 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.23 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.01 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.53 | 0.00 | 0.00 | worse, within noise (60% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.10 | 0.15 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.57 | 3.20 | - | FAIL (worse than release, 94% of resamples) |
| advanced constructor elections to repair or reclaim | 0.81 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.24 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.29 | 0.17 | - | FAIL (worse than release, 99% of resamples) |
| army idle in our base while their army is in it | 0.33 | 0.25 | - | ok |
| planner offers of buildings we cannot build | 0.03 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.10 | - | - | n/a |
| -scouts and radar planes built /10min | -0.41 | -0.89 | - | ok |
| -army share in attack groups, min 10-20 | 0.02 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.16 | - | - | n/a |
| minutes without a land lab | 0.19 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.48 | 12.98 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 74.03 | 108.39 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.50 | -5.58 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -810.00 | -1260.00 | - | worse, within noise (90% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.18 | -8.63 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.33 | 4.31 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.12 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.03 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.19 | 1.02 | - | ok |
| defence under half its target while buildings die | 0.23 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.51 | - | 0.00 | n/a |
| wiped bomber runs | 0.53 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 18.59 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.85 | 0.72 | - | FAIL (worse than release, 98% of resamples) |
| air kills worth less than the plane | 0.70 | 0.90 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.23 | 0.32 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.08 | 0.00 | worse, within noise (80% of resamples) |
| ground given up share | 0.09 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.96 | -1.60 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.61 | - | ok |
| army share (neg) | 0.44 | 0.32 | - | ok |
| share of the game stalled on energy | 0.53 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.11 | 0.05 | - | worse, within noise (82% of resamples) |
| share of the game stalled on metal | 0.42 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -2.29 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.19 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.02 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.11 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.75 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 1.30 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.46 | 0.52 | - | FAIL (worse than release, 90% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.80 | 0.81 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.20 | -7.37 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.33 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 265.56 | 258.33 | 0.00 | ok, short of aim |
| gun metal lost to longer-ranged killers /10min | 354.47 | 51.65 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.71 | 0.68 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (38)** over 16 games (64 of our seats, 64 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
