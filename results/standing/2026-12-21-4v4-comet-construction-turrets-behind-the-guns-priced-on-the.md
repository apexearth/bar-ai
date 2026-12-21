<!-- meta {"date": "2026-12-21", "topic": "standing", "title": "4v4 Comet: construction turrets behind the guns, priced on the wave the healed guns stop (8 games, with range pricing)", "games": 8, "W": 0, "L": 0, "w": 0, "l": 8, "inc20": 0.39, "verdict": "Income ours/theirs at minute 20: 0.30, 0.78, 0.97, 0.51, 0.22, 0.31, 0.33, 0.47 (mean 0.49; range alone 0.49; HEAD 0.54). Minute 10 mean 0.68 (0.86). Gun metal with no turret in reach, minutes 10-20: 0.61 (0.74). Light towers still 69% of guns. The per-gun trace found why: market protect offers arrive with the market's type and the planner never re-chooses it; 116 of 130 towers in one game came that way, while the guards' own pricing scored every T1 gun at 0 by minute 15."} -->
# 4v4 Comet: construction turrets behind the guns, priced on the wave the healed guns stop (8 games, with range pricing)

- **Date:** 2026-12-21
- **Topic:** standing
- **Purpose:** His 12-21: construction turrets behind the guns keep them healed, so an attack must come large to break through. Each gun knot gets a turret offer worth the extra share of the wave its guns stop when healed (a wave dealing D fights guns D/(D-h) as durable) on the stake behind the knot. With the range pricing of zT.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 0, behind 8; income at 20 min x0.39 ours/theirs
- **Verdict:** Income ours/theirs at minute 20: 0.30, 0.78, 0.97, 0.51, 0.22, 0.31, 0.33, 0.47 (mean 0.49; range alone 0.49; HEAD 0.54). Minute 10 mean 0.68 (0.86). Gun metal with no turret in reach, minutes 10-20: 0.61 (0.74). Light towers still 69% of guns. The per-gun trace found why: market protect offers arrive with the market's type and the planner never re-chooses it; 116 of 130 towers in one game came that way, while the guards' own pricing scored every T1 gun at 0 by minute 15.
- **Game build tested:** test-32305-b6ea122 (8 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexnano-lane-nano-standard, Apexperf-lane-perf-standard, Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `7208547038+ea6abfcdcca1` (2 games); Apexperf-lane-perf-standard = `7208547038+ea6abfcdcca1` (2 games); Apexplant-lane-plant-standard = `7208547038+ea6abfcdcca1` (2 games); Apexunlock-lane-unlock-standard = `7208547038+ea6abfcdcca1` (2 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 20 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.28 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-184723-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.68 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-184659-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.93 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-184707-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.45 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-184715-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.20 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-185518-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.28 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-185454-Apexperf-lane-perf-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.27 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-185502-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.44 | 7208547038+ea6abfcdcca1, ? | `matches/20261221-185510-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.38 | 7.43 | - | ok |
| t2->4th moho (min) | 6.90 | 7.43 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -23.66 | -37.43 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.25 | 0.00 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.35 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 21.43 | - | 0.00 | n/a |
| oldest plant order min | 2.34 | - | - | n/a |
| no t2 by minute 20 | 0.38 | - | - | n/a |
| frozen minutes | 0.06 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.39 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| commander about-turns, minutes 0-10 | 5.78 | 4.62 | - | worse, within noise (66% of resamples) |
| -commander forward share, min 4-10 | 0.03 | 0.09 | - | worse, within noise (62% of resamples) |
| their gun-minutes on our ground by 20 | 56.00 | 7.25 | - | FAIL (worse than release, 99% of resamples) |
| their extractors on our ground at minute 10 | 2.38 | 0.50 | 0.00 | worse, within noise (87% of resamples) |
| constructor trips over a minute, min 0-10 | 38.44 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.24 | 0.16 | - | ok |
| outlying extractors with no turret | 0.38 | 0.24 | 0.00 | worse, within noise (86% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 257.99 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.97 | 0.38 | 0.00 | FAIL (worse than release, 95% of resamples) |
| ground guns at home by minute 5 | 6.16 | 2.00 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 596.09 | 186.56 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 3.41 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -99.53 | -510.94 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.62 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 208.44 | 279.06 | - | ok |
| extractors short of the opponent at minute 5 | 2.69 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 53.94 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.34 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.96 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.50 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.58 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.38 | 0.00 | - | worse, within noise (86% of resamples) |
| nano turrets started beside two open nano frames | 0.84 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.52 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.59 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 727.81 | 117.03 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.54 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.72 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 194.75 | - | - | n/a |
| economy metal with no gun reaching it | 0.07 | 0.09 | - | ok |
| gun metal guarding less than its cost | 0.32 | 0.38 | - | ok |
| raider repeat kills /10min | 5.70 | 0.95 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.08 | -9.05 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.15 | - | - | n/a |
| lost per killed | 2.88 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.50 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -2.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.03 | 0.00 | worse, within noise (62% of resamples) |
| army lost outgunned | 0.66 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.24 | 0.20 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 21.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.80 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.71 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.86 | 0.16 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.61 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.73 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.14 | 0.00 | FAIL (worse than release, 93% of resamples) |
| half-built frames left with nobody building | 0.16 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.03 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.62 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.81 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.10 | 0.17 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.75 | 3.18 | - | FAIL (worse than release, 98% of resamples) |
| advanced constructor elections to repair or reclaim | 0.71 | - | - | n/a |
| buildings killed unanswered | 0.12 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.29 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.29 | 0.22 | - | ok |
| planner offers of buildings we cannot build | 0.09 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.13 | - | - | n/a |
| -scouts and radar planes built /10min | -0.15 | -0.82 | - | ok |
| -army share in attack groups, min 10-20 | 0.07 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.09 | - | - | n/a |
| minutes without a land lab | 0.64 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.09 | 18.12 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 72.85 | 104.84 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.56 | -5.72 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -1175.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.59 | -9.13 | - | FAIL (worse than release, 95% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.44 | 3.03 | 0.00 | worse, within noise (78% of resamples) |
| share of started buildings dropped | 0.11 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.24 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.05 | - | 0.00 | n/a |
| wiped bomber runs | 0.56 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 15.20 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.79 | 0.61 | - | FAIL (worse than release, 99% of resamples) |
| air kills worth less than the plane | 0.60 | 0.95 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.24 | 0.14 | 0.00 | worse, within noise (86% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.26 | 0.13 | 0.00 | worse, within noise (83% of resamples) |
| ground given up share | 0.09 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.92 | -1.48 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.06 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.57 | - | ok |
| army share (neg) | 0.44 | 0.35 | - | ok |
| share of the game stalled on energy | 0.56 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.10 | 0.05 | - | worse, within noise (53% of resamples) |
| share of the game stalled on metal | 0.43 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -2.72 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.21 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.03 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.09 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.38 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.63 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.46 | 0.53 | - | FAIL (worse than release, 92% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.63 | 0.48 | 0.00 | worse, within noise (63% of resamples) |
| their basic towers killed /10min (neg) | -1.40 | -6.91 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.32 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 263.89 | 369.44 | 0.00 | ok, short of aim |
| gun metal lost to longer-ranged killers /10min | 269.86 | 62.67 | - | FAIL (worse than release, 91% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.61 | 0.62 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (42)** over 8 games (32 of our seats, 32 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
