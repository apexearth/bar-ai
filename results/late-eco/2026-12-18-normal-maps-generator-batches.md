<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Normal maps: generator batches", "games": 8, "W": 0, "L": 0, "w": 3, "l": 5, "inc20": 0.86, "verdict": "Minute 14 106 vs control 101, minute 20 169 vs 195; median x1.2 vs x1.6. Within noise, not settled"} -->
# Normal maps: generator batches

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** 1v1 vs BARb hard +50, 20 min, Tangerine, Comet, Carrot, Isthmus; lab changes plus generator batches
- **Result:** 8 games: won 0, lost 0, timeouts ahead 3, behind 5; income at 20 min x0.86 ours/theirs
- **Verdict:** Minute 14 106 vs control 101, minute 20 169 vs 195; median x1.2 vs x1.6. Within noise, not settled
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `49705811eb+24df98697e2c` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | l | 20.0 | x0.77 | 49705811eb+24df98697e2c, ? | `matches/20261218-230030-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | 49705811eb+24df98697e2c, ? | `matches/20261218-230231-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x3.34 | 49705811eb+24df98697e2c, ? | `matches/20261218-230414-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 20.0 | x0.55 | 49705811eb+24df98697e2c, ? | `matches/20261218-230634-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.92 | 49705811eb+24df98697e2c, ? | `matches/20261218-230829-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.12 | 49705811eb+24df98697e2c, ? | `matches/20261218-231035-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 20.0 | x1.25 | 49705811eb+24df98697e2c, ? | `matches/20261218-231221-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 20.0 | x0.72 | 49705811eb+24df98697e2c, ? | `matches/20261218-231417-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.58 | 7.98 | - | ok |
| t2->4th moho (min) | 5.97 | 7.98 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -74.40 | -56.44 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.03 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 58.75 | - | 0.00 | n/a |
| oldest plant order min | 1.98 | - | - | n/a |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.06 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.50 | 3.38 | - | worse, within noise (56% of resamples) |
| mex lost to ticks by 10 min | 1.12 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| extractors with no turret reaching them | 0.51 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.61 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.05 | 0.05 | - | ok |
| mean metal banked, minutes 2 to 15 | 912.93 | - | - | n/a |
| second advanced plant framed before the first stood | 0.25 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.12 | 1.62 | - | ok |
| metal in ground guns at home by minute 5 | 96.88 | 141.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.38 | 0.12 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -132.50 | -725.62 | - | FAIL (worse than release, 98% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.62 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 420.00 | 492.50 | - | ok |
| extractors short of the opponent at minute 5 | 0.38 | 0.75 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.38 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 36.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.88 | 0.00 | - | worse, within noise (86% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.12 | 0.00 | - | worse, within noise (61% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.17 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 4.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 3.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 5.63 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.40 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.25 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 44.38 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.33 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.88 | 0.38 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 132.32 | - | - | n/a |
| economy metal with no gun reaching it | 0.25 | 0.07 | - | FAIL (worse than release, 90% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.42 | - | ok |
| raider repeat kills /10min | 11.25 | 4.10 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -5.00 | -14.79 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 0.69 | - | - | n/a |
| lost per killed | 1.60 | 0.77 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.05 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.44 | - | ok |
| army joins fights late | 0.29 | 0.24 | - | worse, within noise (52% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 144.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.83 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.83 | - | - | n/a |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.50 | 0.00 | 0.00 | worse, within noise (86% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.94 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.14 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.12 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.06 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.81 | 1.57 | - | FAIL (worse than release, 99% of resamples) |
| advanced constructor elections to repair or reclaim | 0.65 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.24 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.05 | - | worse, within noise (51% of resamples) |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.38 | 10.62 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 106.79 | 121.54 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.12 | -5.75 | - | ok |
| army when the advanced lab starts (neg) | -2307.50 | -2392.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.51 | -8.70 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.25 | 1.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.05 | 0.01 | 0.00 | worse, within noise (80% of resamples) |
| minutes at 200+ metal income with no gantry | 0.75 | 0.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.00 | 1.12 | - | FAIL (worse than release, 93% of resamples) |
| defence under half its target while buildings die | 0.34 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 6.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.59 | - | - | n/a |
| air kills worth less than the plane | 0.83 | - | - | n/a |
| strike wing size at first contact (neg) | -1.75 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.00 | - | 0.00 | n/a |
| ground given up share | 0.23 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.93 | -1.80 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.51 | - | ok |
| army share (neg) | 0.41 | 0.30 | - | ok |
| share of the game stalled on energy | 0.35 | 0.28 | - | worse, within noise (72% of resamples) |
| share of the first 4 minutes stalled on energy | 0.06 | 0.09 | - | ok |
| share of the game stalled on metal | 0.25 | 0.16 | - | worse, within noise (84% of resamples) |
| -log income at 20 | -5.15 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.03 | 0.01 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.34 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 1.19 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.55 | 0.45 | - | ok |
| enemy buildings on our half, min 5-20 | 0.34 | 1.07 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.62 | -3.89 | - | worse, within noise (61% of resamples) |
| largest unit type, share of army metal | 0.31 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 581.25 | 1697.22 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (23)** over 8 games (8 of our seats, 8 release seats); 26 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
