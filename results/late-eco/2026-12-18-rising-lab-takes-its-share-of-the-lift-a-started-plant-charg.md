<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Rising lab takes its share of the lift; a started plant charged to the army share in-round: inert", "games": 16, "W": 6, "L": 4, "w": 3, "l": 3, "inc20": 0.83, "verdict": "Both reverted, inert or worse: plant starts inside 90 s 1.29 -> 1.81, extractor upgrades done at the second advanced plant 9.7 -> 3.3; most pairs are the same plants re-framed after raids (one game restarted a vehicle plant, lab and advanced lab four times in two minutes), which neither change touches. W6 L4 T6 vs old W8 L6 T10; income at 14 min 95 vs 110 m/s, about one standard error"} -->
# Rising lab takes its share of the lift; a started plant charged to the army share in-round: inert

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Stop plants started together: a new plant's quality lift excludes the share a better line already rising will move, and a plant start is charged to the army share at once so the round's other plant offers are re-priced. Carried with the fighter-owed air plant and the measured nuke rate. Old code: eo+go+ho, 24 games
- **Result:** 16 games: won 6, lost 4, timeouts ahead 3, behind 3; income at 20 min x0.83 ours/theirs
- **Verdict:** Both reverted, inert or worse: plant starts inside 90 s 1.29 -> 1.81, extractor upgrades done at the second advanced plant 9.7 -> 3.3; most pairs are the same plants re-framed after raids (one game restarted a vehicle plant, lab and advanced lab four times in two minutes), which neither change touches. W6 L4 T6 vs old W8 L6 T10; income at 14 min 95 vs 110 m/s, about one standard error
- **Game build tested:** test-32279-1d0dc3b (16 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `42efa1a1cb+7209c9f743cd` (8 games); Apexunlock-lane-unlock-standard = `42efa1a1cb+7209c9f743cd` (8 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 19.31 | - | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-082418-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Armada | None | 0 | W | 23.22 | x2.47 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-082620-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 39.8 | x1.03 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-082911-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | W | 34.16 | x2.98 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-083442-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 40.0 | x0.12 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-084036-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 40.0 | x2.49 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-084446-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 40.0 | x1.23 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-085219-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 40.0 | x0.07 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-085837-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Supreme Isthmus v2.1 | Cortex | None | 0 | W | 21.33 | x0.66 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-082418-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Tangerine_Remake 1.0 | Cortex | None | 0 | W | 14.95 | - | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-082652-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 40.0 | x1.69 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-082829-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 29.48 | x1.88 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-083432-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 40.0 | x0.76 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-083908-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 30.35 | x0.68 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-084621-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 27.45 | x0.43 | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-085017-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Armada | None | 0 | W | 18.21 | - | 42efa1a1cb+7209c9f743cd, ? | `matches/20261218-085311-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.34 | 21.01 | - | ok |
| t2->4th moho (min) | 4.31 | 21.01 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -51.58 | -43.57 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.29 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 178.06 | - | 0.00 | n/a |
| oldest plant order min | 2.54 | - | - | n/a |
| no t2 by minute 20 | 0.08 | 0.00 | - | ok |
| frozen minutes | 1.25 | 0.00 | 0.00 | worse, within noise (62% of resamples) |
| com minutes on their half | 0.53 | 0.00 | - | worse, within noise (46% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| commander about-turns, minutes 0-10 | 4.31 | 4.25 | - | ok |
| mex lost to ticks by 10 min | 2.94 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.60 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.66 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.13 | 0.05 | - | worse, within noise (81% of resamples) |
| mean metal banked, minutes 2 to 15 | 913.56 | - | - | n/a |
| second advanced plant framed before the first stood | 0.29 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.00 | 0.10 | 0.00 | ok |
| ground guns at home by minute 5 | 0.56 | 1.19 | - | ok |
| metal in ground guns at home by minute 5 | 47.81 | 103.12 | - | ok |
| radars and ground guns standing by minute 2 | 0.06 | 0.19 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -34.38 | -579.06 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.50 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 7.33 | 0.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 3.38 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 381.25 | 478.12 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 1.25 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.25 | 0.00 | - | worse, within noise (68% of resamples) |
| walkers called back before reaching their site by minute 15 | 40.94 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.62 | 0.00 | - | worse, within noise (61% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.06 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -3.27 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.73 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 12.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 13.81 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.99 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.63 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.75 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| constructors owed an escort that hold one (neg) | -0.26 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.13 | 0.33 | 0.00 | worse, within noise (76% of resamples) |
| seconds a fusion takes to build | 110.09 | - | - | n/a |
| economy metal with no gun reaching it | 0.30 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.46 | 0.44 | - | ok |
| raider repeat kills /10min | 16.07 | 5.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.82 | -18.18 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.74 | - | - | n/a |
| lost per killed | 2.29 | 0.77 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.23 | -0.08 | - | ok |
| bare-hands minutes | 2.25 | 0.12 | 0.00 | worse, within noise (66% of resamples) |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.25 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 60.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 10.07 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.82 | - | - | n/a |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 4.89 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.21 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.27 | 0.06 | 0.00 | FAIL (worse than release, 99% of resamples) |
| half-built frames left with nobody building | 1.31 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 12.00 | 2.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of energy spilled after minute 10 | 0.27 | 0.09 | 0.00 | FAIL (worse than release, 99% of resamples) |
| wind and solars standing past minute 25 beside fusion | 80.40 | 26.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 7.71 | 2.67 | - | FAIL (worse than release, 96% of resamples) |
| minutes with fighters owed and no air plant | 9.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.81 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 1160.00 | 1275.00 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.07 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.66 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 7.06 | 4.15 | - | worse, within noise (90% of resamples) |
| advanced constructor elections to repair or reclaim | 0.31 | - | - | n/a |
| buildings killed unanswered | 0.16 | 0.23 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.24 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.07 | - | worse, within noise (66% of resamples) |
| minutes without a land lab | 1.88 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.31 | 14.44 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 102.14 | 116.43 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.62 | -5.38 | - | ok |
| army when the advanced lab starts (neg) | -2077.50 | -3602.50 | - | FAIL (worse than release, 97% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.67 | -9.26 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 11.19 | 6.56 | 0.00 | FAIL (worse than release, 96% of resamples) |
| share of started buildings dropped | 0.07 | 0.07 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 7.12 | 1.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced plants standing before the first gantry | 2.21 | 1.06 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.42 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.75 | 0.00 | 0.00 | worse, within noise (62% of resamples) |
| minutes without a converter | 0.23 | - | 0.00 | n/a |
| wiped bomber runs | 0.45 | - | 0.00 | n/a |
| runs turned back | 0.20 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 5.90 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.83 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.25 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.25 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.75 | 0.75 | - | ok |
| air kills worth less than the plane | 0.57 | 0.70 | - | ok |
| strike wing size at first contact (neg) | -3.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.17 | 0.03 | 0.00 | FAIL (worse than release, 98% of resamples) |
| ground given up share | 0.36 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.33 | -2.25 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 34.00 | 34.00 | - | ok |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.49 | - | ok |
| army share (neg) | 0.55 | 0.40 | - | ok |
| share of the game stalled on energy | 0.32 | 0.35 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.06 | - | ok |
| share of the game stalled on metal | 0.20 | 0.08 | - | FAIL (worse than release, 93% of resamples) |
| -log income at 20 | -5.33 | -5.23 | - | ok |
| water-only weapons share against a fleet (neg) | 0.00 | 0.02 | - | ok |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 7.17 | 23.00 | - | ok |
| heaviest units standing idle, longest min | 1.61 | 0.63 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.73 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | 0.00 | -3.50 | - | FAIL (worse than release, 100% of resamples) |
| large sites open, seconds of income | 1.68 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.62 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.56 | 0.44 | - | ok |
| enemy buildings on our half, min 5-20 | 1.06 | 2.53 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.16 | -4.05 | - | ok |
| largest unit type, share of army metal | 0.29 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1462.14 | 1778.46 | 0.00 | ok, short of aim |
| games won or ahead | 0.56 | 0.50 | - | ok |

Contract: **FAIL (38)** over 16 games (16 of our seats, 16 release seats); 38 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
