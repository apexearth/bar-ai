<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Guard towers from our own side's catalog; v0.5.28 on Comet Catcher", "games": 10, "W": 0, "L": 0, "w": 7, "l": 3, "inc20": 1.11, "verdict": "Normal maps: extractors with no turret 0.39 (control 0.61), outlying 0.49 (0.77), lost to ticks by 10 min 2.25 (4.25); metal at minute 20 mean 132 (nc 122, nd 105). FMP army ratio 1.01/1.03/0.80 (dr 1.53/0.82/0.79). Kept."} -->
# Guard towers from our own side's catalog; v0.5.28 on Comet Catcher

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** Comet Catcher vs BARb hard: v0.5.28 (rc, 12 min) spent 750-945 metal on towers by minute 8 and held 7-9 extractors; we spent 0-285 and one spot was rebuilt four times. PnGuardDef took the game's cheapest T1 gun, Armada's, for every side: Cortex and Legion hands could never build the extractor guards, the middle front line or the extractor pair. Now the cheapest gun we can build (CanBuildEver), re-picked on the owned stamp; NavShipyardDef the same. nf = 4 normal maps (compare nc, nd); gf = FMP vs v0.5.28 (compare dr).
- **Result:** 10 games: won 0, lost 0, timeouts ahead 7, behind 3; income at 20 min x1.11 ours/theirs
- **Verdict:** Normal maps: extractors with no turret 0.39 (control 0.61), outlying 0.49 (0.77), lost to ticks by 10 min 2.25 (4.25); metal at minute 20 mean 132 (nc 122, nd 105). FMP army ratio 1.01/1.03/0.80 (dr 1.53/0.82/0.79). Kept.
- **Game build tested:** test-32279-1d0dc3b (10 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apex-v0.5.28-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexplant-lane-plant-standard = `94c5839f0c+843bc3d2077b` (7 games); BARb-stable-hard = `?` (7 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Full Metal Plate 1.7, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex, Cortex/Armada, Legion; **bonus:** 50; **time cap:** 12, 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apex:v0.5.28:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 12 --handicap 50 --speed 20 --sides Cortex,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | w | 12.0 | x1.76 | 3808f5663a+9d4856ba76ea, ? | `matches/20261219-041800-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | w | 12.0 | x1.01 | 3808f5663a+9d4856ba76ea, ? | `matches/20261219-041930-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 12.0 | x1.00 | 3808f5663a+9d4856ba76ea, ? | `matches/20261219-042100-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | w | 20.0 | x1.30 | 94c5839f0c+843bc3d2077b, ? | `matches/20261219-042938-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | l | 20.0 | x0.97 | 94c5839f0c+843bc3d2077b, ? | `matches/20261219-043147-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.32 | 94c5839f0c+843bc3d2077b, ? | `matches/20261219-043349-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | w | 20.0 | x2.03 | 94c5839f0c+843bc3d2077b, ? | `matches/20261219-043530-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x1.33 | 3808f5663a+9d4856ba76ea, 94c5839f0c+843bc3d2077b | `matches/20261219-042437-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Full Metal Plate 1.7 | Cortex | None | 0 | w | 20.0 | x1.43 | 3808f5663a+9d4856ba76ea, 94c5839f0c+843bc3d2077b | `matches/20261219-042522-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Full Metal Plate 1.7 | Legion | None | 0 | w | 20.0 | x1.00 | 3808f5663a+9d4856ba76ea, 94c5839f0c+843bc3d2077b | `matches/20261219-042607-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.27 | 5.15 | - | ok |
| t2->4th moho (min) | 8.32 | 6.87 | 3.00 | worse, within noise (60% of resamples) |
| lab-job leaves/job | - | 0.42 | 0.00 | n/a |
| -income at T2 start | -63.44 | -61.50 | - | ok |
| adv plant frame x | - | 3.92 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.06 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.29 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 365.00 | 31.67 | 0.00 | ok, short of aim |
| oldest plant order min | 2.56 | 1.76 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.64 | 0.00 | - | worse, within noise (62% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.43 | 4.77 | - | worse, within noise (71% of resamples) |
| mex lost to ticks by 10 min | 1.29 | 1.38 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.53 | 0.27 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.44 | 0.13 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.08 | 0.07 | - | ok |
| mean metal banked, minutes 2 to 15 | 1544.90 | 2071.00 | - | ok |
| second advanced plant framed before the first stood | 0.43 | 0.33 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.43 | 1.62 | - | ok |
| metal in ground guns at home by minute 5 | 38.57 | 173.46 | - | ok |
| radars and ground guns standing by minute 2 | 0.14 | 0.31 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -138.57 | -389.23 | - | FAIL (worse than release, 99% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 1.43 | 2.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 282.86 | 586.54 | - | ok |
| extractors short of the opponent at minute 5 | 3.71 | 0.31 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractor trips dropped by minute 5 | 0.14 | 1.62 | - | ok |
| walkers called back before reaching their site by minute 15 | 24.29 | 7.62 | - | worse, within noise (88% of resamples) |
| radar and construction turrets placed before the fourth generator | 3.14 | 1.77 | - | worse, within noise (75% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.78 | 1.97 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.57 | 0.08 | - | ok |
| nano turrets started beside two open nano frames | 13.57 | 11.54 | - | worse, within noise (54% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 10.13 | 6.39 | - | FAIL (worse than release, 97% of resamples) |
| basic plants framed by minute 6 | 3.00 | 1.31 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.59 | 0.16 | 0.00 | FAIL (worse than release, 99% of resamples) |
| plants of ours sent for reclaim | 0.14 | 0.54 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 185.71 | 0.00 | - | worse, within noise (89% of resamples) |
| constructors owed an escort that hold one (neg) | -0.46 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.57 | 1.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 116.83 | 74.89 | - | worse, within noise (71% of resamples) |
| economy metal with no gun reaching it | 0.46 | 0.28 | - | worse, within noise (72% of resamples) |
| gun metal guarding less than its cost | 0.55 | 0.48 | - | ok |
| raider repeat kills /10min | 7.50 | 3.32 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -4.14 | -9.51 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.66 | 0.57 | - | ok |
| lost per killed | 1.24 | 1.07 | - | worse, within noise (62% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.39 | - | ok |
| army joins fights late | 0.27 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 164.71 | 7.09 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.54 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.14 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.92 | 0.77 | - | worse, within noise (66% of resamples) |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.57 | 0.28 | 0.00 | worse, within noise (66% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.50 | 0.35 | 0.00 | FAIL (worse than release, 98% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.38 | 0.13 | 0.00 | FAIL (worse than release, 94% of resamples) |
| half-built frames left with nobody building | 3.71 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | 2.00 | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.03 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | 2.00 | - | - | n/a |
| minutes with fighters owed and no air plant | - | 0.00 | 0.00 | n/a |
| plant frames started within 90 s of another | 6.43 | 5.15 | 0.00 | worse, within noise (62% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.02 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.80 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.50 | 1.05 | - | worse, within noise (73% of resamples) |
| advanced constructor elections to repair or reclaim | 0.00 | 0.02 | - | ok |
| buildings killed unanswered | 0.07 | 0.06 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.08 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.39 | 0.53 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 17.43 | 29.38 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.58 | 92.88 | - | worse, within noise (51% of resamples) |
| basic extractors standing at minute 4 (neg) | -6.71 | -8.38 | - | worse, within noise (82% of resamples) |
| army when the advanced lab starts (neg) | -1820.00 | -3355.00 | - | worse, within noise (84% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.08 | -9.46 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.43 | 3.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.10 | 0.05 | 0.00 | worse, within noise (73% of resamples) |
| minutes at 200+ metal income with no gantry | 4.29 | 2.31 | 0.00 | worse, within noise (75% of resamples) |
| advanced plants standing before the first gantry | 1.86 | 2.33 | - | ok |
| defence under half its target while buildings die | 0.25 | 0.17 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.29 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.46 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.34 | 0.00 | 0.00 | worse, within noise (86% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.83 | 0.58 | - | worse, within noise (89% of resamples) |
| air kills worth less than the plane | 0.85 | 0.95 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -3.25 | - | worse, within noise (60% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.15 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.11 | 0.52 | 0.00 | ok, short of aim |
| ground given up share | 0.31 | 0.13 | 0.00 | FAIL (worse than release, 98% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.41 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab copies before the gantry | 0.00 | 4.71 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.29 | 0.08 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.78 | - | worse, within noise (51% of resamples) |
| army share (neg) | 0.58 | 0.51 | - | ok |
| share of the game stalled on energy | 0.27 | 0.19 | - | worse, within noise (65% of resamples) |
| share of the first 4 minutes stalled on energy | 0.17 | 0.07 | - | worse, within noise (78% of resamples) |
| share of the game stalled on metal | 0.14 | 0.08 | - | worse, within noise (54% of resamples) |
| -log income at 20 | -5.62 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.50 | 0.42 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.33 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.36 | 6.76 | - | ok |
| same costly building started again unpaid /10min | 1.00 | 0.00 | 0.00 | worse, within noise (81% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.52 | - | worse, within noise (66% of resamples) |
| enemy buildings on our half, min 5-20 | 0.41 | 0.11 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.57 | -1.96 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.33 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1022.00 | 915.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (19)** over 10 games (7 of our seats, 13 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
