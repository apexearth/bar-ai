<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Normal maps: both lab changes", "games": 12, "W": 0, "L": 1, "w": 4, "l": 7, "inc20": 0.8, "verdict": "Neutral: Cortex strong (minute 20 154-323, median x2.06); the Armada collapses were early raids (extra four games 30-67 at minute 8)"} -->
# Normal maps: both lab changes

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** 1v1 vs BARb hard +50, 20 min, Tangerine, Comet, Carrot, Isthmus; tech saving share and feed charge. Four extra Armada games after three early collapses
- **Result:** 12 games: won 0, lost 1, timeouts ahead 4, behind 7; income at 20 min x0.80 ours/theirs
- **Verdict:** Neutral: Cortex strong (minute 20 154-323, median x2.06); the Armada collapses were early raids (extra four games 30-67 at minute 8)
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `49705811eb+686ca6d5097c` (12 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | l | 20.0 | x0.40 | 49705811eb+686ca6d5097c, ? | `matches/20261218-225211-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.18 | 49705811eb+686ca6d5097c, ? | `matches/20261218-225400-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | l | 20.0 | x0.58 | 49705811eb+686ca6d5097c, ? | `matches/20261218-225531-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 20.0 | x0.73 | 49705811eb+686ca6d5097c, ? | `matches/20261218-225729-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.98 | 49705811eb+686ca6d5097c, ? | `matches/20261218-225931-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.65 | 49705811eb+686ca6d5097c, ? | `matches/20261218-230125-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 20.0 | x2.02 | 49705811eb+686ca6d5097c, ? | `matches/20261218-230314-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 20.0 | x0.65 | 49705811eb+686ca6d5097c, ? | `matches/20261218-230529-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 12.52 | - | 49705811eb+686ca6d5097c, ? | `matches/20261218-230754-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.81 | 49705811eb+686ca6d5097c, ? | `matches/20261218-230906-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x1.57 | 49705811eb+686ca6d5097c, ? | `matches/20261218-231102-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Supreme Isthmus v2.1 | Armada | None | 0 | w | 20.0 | x1.06 | 49705811eb+686ca6d5097c, ? | `matches/20261218-231315-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.60 | 6.53 | - | ok |
| t2->4th moho (min) | 5.49 | 6.53 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -59.77 | -42.41 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.11 | - | - | n/a |
| no t2 by minute 20 | 0.09 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.21 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.08 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| commander about-turns, minutes 0-10 | 4.42 | 3.33 | - | worse, within noise (55% of resamples) |
| mex lost to ticks by 10 min | 3.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.41 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.50 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.09 | 0.02 | - | worse, within noise (66% of resamples) |
| mean metal banked, minutes 2 to 15 | 881.98 | - | - | n/a |
| second advanced plant framed before the first stood | 0.25 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.50 | 0.83 | - | ok |
| metal in ground guns at home by minute 5 | 128.75 | 72.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.75 | 0.17 | 0.00 | worse, within noise (50% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -57.08 | -467.08 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.08 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 241.67 | 580.83 | - | ok |
| extractors short of the opponent at minute 5 | 1.25 | 0.83 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.58 | 0.00 | - | worse, within noise (61% of resamples) |
| walkers called back before reaching their site by minute 15 | 38.17 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.42 | 0.00 | - | worse, within noise (72% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.46 | 0.00 | - | FAIL (worse than release, 91% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.60 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.70 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 3.33 | 0.00 | - | FAIL (worse than release, 90% of resamples) |
| nano turrets started beside two open nano frames | 4.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 6.02 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.42 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.65 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.58 | 0.00 | - | worse, within noise (70% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 232.08 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| constructors owed an escort that hold one (neg) | -0.30 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.91 | 0.09 | 0.00 | worse, within noise (86% of resamples) |
| seconds a fusion takes to build | 122.75 | - | - | n/a |
| economy metal with no gun reaching it | 0.26 | 0.10 | - | worse, within noise (84% of resamples) |
| gun metal guarding less than its cost | 0.55 | 0.45 | - | ok |
| raider repeat kills /10min | 9.86 | 2.45 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.35 | -13.01 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.81 | - | - | n/a |
| lost per killed | 2.18 | 0.76 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.29 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.36 | - | ok |
| army joins fights late | 0.23 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 210.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.87 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.73 | - | - | n/a |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.83 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.20 | 0.12 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.75 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.09 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.03 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.78 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.45 | 1.61 | - | FAIL (worse than release, 97% of resamples) |
| advanced constructor elections to repair or reclaim | 0.00 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.03 | - | ok |
| minutes without a land lab | 0.35 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.08 | 15.17 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 103.56 | 136.57 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.58 | -6.00 | - | ok |
| army when the advanced lab starts (neg) | -2690.00 | -4267.50 | - | worse, within noise (88% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.08 | -9.29 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.50 | 1.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.09 | 0.01 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 0.17 | 0.00 | worse, within noise (80% of resamples) |
| advanced plants standing before the first gantry | 2.20 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.41 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.17 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.23 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| commander withdraws from 4,000+ away | 0.08 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.66 | - | - | n/a |
| air kills worth less than the plane | 0.79 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.00 | - | 0.00 | n/a |
| ground given up share | 0.24 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.95 | -1.97 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.58 | 0.00 | 0.00 | worse, within noise (84% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.64 | - | ok |
| army share (neg) | 0.44 | 0.32 | - | ok |
| share of the game stalled on energy | 0.31 | 0.33 | - | ok |
| share of the first 4 minutes stalled on energy | 0.09 | 0.06 | - | ok |
| share of the game stalled on metal | 0.21 | 0.18 | - | ok |
| -log income at 20 | -5.25 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.83 | 0.00 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.70 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.71 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 0.32 | 1.27 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.08 | -4.56 | - | FAIL (worse than release, 94% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 703.50 | 2062.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.58 | 0.50 | - | ok |

Contract: **FAIL (28)** over 12 games (12 of our seats, 12 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
