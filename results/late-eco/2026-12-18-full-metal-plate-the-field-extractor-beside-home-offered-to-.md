<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Full Metal Plate: the field extractor beside home offered to the planner", "games": 3, "W": 0, "L": 3, "w": 0, "l": 0, "inc20": null, "verdict": "Inert, reverted: 0 of 3, extractor walks still 1,000-3,000 elmos. The offer was made but its gain fell 7.7 -> 0.3-0.9 after minute 1 (the field price counts only metal we can spend, and the bank was full), so no hand took it. That path also never checks the ground for metal (his mountain report; issues/v0510-review-deferred.md item 1)"} -->
# Full Metal Plate: the field extractor beside home offered to the planner

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Offer ProposeFieldMex's extractor (converter farm slot near home, no spot) to the planner once per type of hand; the planner only offered the thinned spot table (~855 elmos apart)
- **Result:** 3 games: won 0, lost 3, timeouts ahead 0, behind 0
- **Verdict:** Inert, reverted: 0 of 3, extractor walks still 1,000-3,000 elmos. The offer was made but its gain fell 7.7 -> 0.3-0.9 after minute 1 (the field price counts only metal we can spend, and the bank was full), so no hand took it. That path also never checks the ground for metal (his mountain report; issues/v0510-review-deferred.md item 1)
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexunlock-lane-unlock-standard = `c367a49512+89e9c6071efa` (3 games)
- **Maps:** Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | L | 18.4 | - | 3808f5663a+9d4856ba76ea, c367a49512+89e9c6071efa | `matches/20261218-200809-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 16.34 | - | 3808f5663a+9d4856ba76ea, c367a49512+89e9c6071efa | `matches/20261218-200939-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | L | 14.73 | - | 3808f5663a+9d4856ba76ea, c367a49512+89e9c6071efa | `matches/20261218-201109-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.94 | 2.42 | - | worse, within noise (49% of resamples) |
| t2->4th moho (min) | 6.51 | 5.34 | 3.00 | worse, within noise (48% of resamples) |
| lab-job leaves/job | - | 0.87 | 0.00 | n/a |
| -income at T2 start | -27.89 | -209.94 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 5.10 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.27 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.33 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 0.00 | 0.00 | ok |
| oldest plant order min | 1.51 | 2.43 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.33 | 5.00 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.99 | 0.61 | - | FAIL (worse than release, 99% of resamples) |
| outlying extractors with no turret | 0.99 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.13 | 0.09 | - | ok |
| mean metal banked, minutes 2 to 15 | 1363.49 | 3671.03 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.67 | 0.00 | ok |
| no anti-air standing when enemy air came | 1.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.33 | 0.00 | - | ok |
| metal in ground guns at home by minute 5 | 28.33 | 0.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | 0.00 | -336.67 | - | worse, within noise (84% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.00 | 5.33 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 76.67 | 731.67 | - | ok |
| extractors short of the opponent at minute 5 | 9.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.33 | 10.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 37.00 | 0.33 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 6.67 | 11.67 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.21 | 6.78 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.33 | 0.67 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 42.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.66 | 23.41 | - | ok |
| basic plants framed by minute 6 | 1.67 | 3.33 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.69 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 1.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 3.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 152.33 | 98.50 | - | worse, within noise (76% of resamples) |
| economy metal with no gun reaching it | 0.99 | 0.60 | - | worse, within noise (86% of resamples) |
| gun metal guarding less than its cost | 0.79 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 12.18 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | 0.00 | -24.08 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.80 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 4.89 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.07 | -0.04 | - | ok |
| bare-hands minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -9.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.00 | 0.04 | 0.00 | ok |
| army lost outgunned | 0.77 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.18 | 0.39 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 29.89 | 1.65 | - | FAIL (worse than release, 98% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.33 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| buildings killed with the commander away | 0.64 | - | - | n/a |
| building metal killed beside an idle escort | 0.07 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 0.37 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.19 | 0.39 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 1.00 | 0.85 | 0.00 | worse, within noise (70% of resamples) |
| tower frames started and never finished | 0.83 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 1.00 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.18 | 0.04 | 0.00 | FAIL (worse than release, 98% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.50 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.00 | 15.33 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.50 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.87 | 0.65 | 0.00 | worse, within noise (88% of resamples) |
| minutes until a lost extractor spot is retaken | 2.83 | - | - | n/a |
| advanced constructor elections to repair or reclaim | 0.63 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.14 | - | 0.00 | n/a |
| costly building metal lost with the army away | 0.06 | - | 0.00 | n/a |
| army off the line | 0.23 | 0.13 | - | worse, within noise (78% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.33 | 70.33 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 91.02 | 144.40 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.67 | -15.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1020.00 | -9640.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.68 | -8.37 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.00 | 13.67 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.03 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 9.33 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.33 | 5.00 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 1.33 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes without a converter | 1.04 | 0.00 | 0.00 | worse, within noise (59% of resamples) |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | - | 0.00 | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.97 | 4.57 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | 0.37 | - | n/a |
| air kills worth less than the plane | - | 0.84 | - | n/a |
| strike wing size at first contact (neg) | - | -5.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.00 | 0.00 | n/a |
| ground given up share | 0.38 | 0.85 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.27 | -1.45 | - | worse, within noise (68% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.50 | 0.00 | ok |
| first gantry order minute | 17.00 | 17.00 | - | ok |
| ground cleared then not built on | 0.33 | 0.67 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.80 | 0.82 | - | ok |
| army share (neg) | 0.64 | 0.57 | - | ok |
| share of the game stalled on energy | 0.22 | 0.11 | - | worse, within noise (73% of resamples) |
| share of the first 4 minutes stalled on energy | 0.13 | 0.05 | - | worse, within noise (70% of resamples) |
| share of the game stalled on metal | 0.11 | 0.07 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.67 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 14.89 | - | ok |
| same costly building started again unpaid /10min | 0.37 | 0.19 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.24 | 0.76 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.00 | 0.45 | 0.00 | ok |
| their basic towers killed /10min (neg) | 0.00 | -1.03 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3494.44 | 266.67 | 0.00 | worse, within noise (72% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 3 games (3 of our seats, 3 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
